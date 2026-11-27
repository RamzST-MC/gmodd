-- ============================================================
--  Discord: события для бота (сервер)
--  Складывает в таблицу ba_discord_events события:
--    бан / изменение бана / разбан / кик / мут чата / мут голоса / снятие мутов / смена ранга
--  Бот (папка discord-bot) читает таблицу и пишет уведомления в Discord.
--  Ник и SteamID сохраняются ВСЕГДА, даже если игрок сейчас офлайн:
--  ник берётся из игрока, кэша, ba_users, ba_bans или player_data.
-- ============================================================
ba.discord = ba.discord or {}

local db = ba.data.GetDB()

-- ---------- вспомогательное ----------
local function SID64(info)
	if isplayer(info) then return info:SteamID64() end
	info = tostring(info or '')
	if info:match('^7656%d+$') then return info end
	if info:match('^STEAM_%d:%d:%d+$') then return util.SteamIDTo64(info) end
	return nil
end
ba.discord.SID64 = SID64

local function AdminInfo(admin)
	if isplayer(admin) and IsValid(admin) then
		return admin:SteamID64(), admin:Name()
	end
	return '0', 'Console'
end

local function ParseTime(raw)
	if isnumber(raw) then return raw end
	local s = 0
	for k, t in string.gmatch(tostring(raw or ''):lower(), '(%d+)(%a+)') do
		s = s + k * ((ba.NumberUntits and ba.NumberUntits[t]) or 0)
	end
	return s
end

local function GoodName(n)
	return isstring(n) and n ~= '' and n ~= 'Unknown'
end

-- ник по SteamID64, даже если игрок офлайн
local function ResolveName(sid64, pl, cback)
	if isplayer(pl) and IsValid(pl) then return cback(pl:Name()) end

	local online = player.GetBySteamID64 and player.GetBySteamID64(sid64)
	if IsValid(online) then return cback(online:Name()) end

	local cached = ba.data.Names and ba.data.Names[sid64]
	if GoodName(cached) then return cback(cached) end

	db:query_ex('SELECT name FROM ba_users WHERE steamid="?" LIMIT 1;', {sid64}, function(d)
		if d and d[1] and GoodName(d[1].name) then return cback(d[1].name) end

		db:query_ex('SELECT name FROM ba_bans WHERE steamid="?" ORDER BY newid DESC LIMIT 1;', {sid64}, function(d2)
			if d2 and d2[1] and GoodName(d2[1].name) then return cback(d2[1].name) end

			db:query_ex('SELECT Name AS name FROM player_data WHERE SteamID="?" LIMIT 1;', {sid64}, function(d3)
				if d3 and d3[1] and GoodName(d3[1].name) then return cback(d3[1].name) end
				cback('Unknown')
			end)
		end)
	end)
end
ba.discord.ResolveName = ResolveName

-- ---------- очередь событий ----------
function ba.discord.Push(ev)
	db:query_ex('INSERT INTO ba_discord_events(`type`, `steamid`, `name`, `a_steamid`, `a_name`, `reason`, `length`, `raw_time`, `server`, `created`, `sent`, `attempts`) VALUES("?","?","?","?","?","?","?","?","?","?",0,0);',
		{ev.type, ev.steamid or '0', ev.name or 'Unknown', ev.a_steamid or '0', ev.a_name or 'Console',
		ev.reason or '', ev.length or 0, ev.raw_time or '', GetHostName(), os.time()})
end

local function Emit(kind, target, admin, reason, length, raw)
	local sid = SID64(target)
	if not sid then return end

	local a_sid, a_name
	if istable(admin) and (not isplayer(admin)) then
		a_sid, a_name = admin.sid, admin.name
	else
		a_sid, a_name = AdminInfo(admin)
	end

	ResolveName(sid, target, function(name)
		ba.discord.Push({
			type = kind, steamid = sid, name = name,
			a_steamid = a_sid, a_name = a_name,
			reason = reason, length = length, raw_time = raw,
		})
	end)
end
ba.discord.Emit = Emit

-- ---------- баны ----------
-- ba.bans.Ban вызывает этот хук для всех банов (и онлайн, и офлайн по SteamID)
hook.Add('OnPlayerBan', 'ba.Discord.Ban', function(pl, reason, a_name, a_steamid, ban_time, ban_len)
	Emit('ban', pl, {sid = tostring(a_steamid or '0'), name = a_name or 'Console'}, reason, tonumber(ban_len) or 0)
end)

-- перебан (изменение срока/причины)
if ba.bans and ba.bans.UpdateBan and (not ba.bans._discordWrapped) then
	local orig = ba.bans.UpdateBan
	ba.bans.UpdateBan = function(steamid, reason, time, admin, cback)
		return orig(steamid, reason, time, admin, function(...)
			Emit('banupdate', steamid, admin, reason, tonumber(time) or 0)
			if cback then return cback(...) end
		end)
	end
	ba.UpdateBan = ba.bans.UpdateBan
	ba.bans._discordWrapped = true
end

hook.Add('BA_PlayerUnbanned', 'ba.Discord.Unban', function(admin, steamid, reason)
	Emit('unban', steamid, admin, reason)
end)

-- ---------- кик ----------
hook.Add('BA_PlayerKicked', 'ba.Discord.Kick', function(admin, target, reason)
	Emit('kick', target, admin, reason)
end)

-- ---------- муты ----------
hook.Add('BA_PlayerChatMuted', 'ba.Discord.MuteChat', function(admin, target, rawtime, reason)
	Emit('mutechat', target, admin, reason, ParseTime(rawtime), tostring(rawtime or ''))
end)
hook.Add('BA_PlayerVoiceMuted', 'ba.Discord.MuteVoice', function(admin, target, rawtime, reason)
	Emit('mutevoice', target, admin, reason, ParseTime(rawtime), tostring(rawtime or ''))
end)
hook.Add('BA_PlayerChatUnmuted', 'ba.Discord.UnmuteChat', function(admin, target, reason)
	Emit('unmutechat', target, admin, reason)
end)
hook.Add('BA_PlayerVoiceUnmuted', 'ba.Discord.UnmuteVoice', function(admin, target, reason)
	Emit('unmutevoice', target, admin, reason)
end)

-- ---------- смена ранга (бот сразу обновляет роль в Discord) ----------
hook.Add('playerSetRank', 'ba.Discord.Rank', function(pl, rank)
	local name = tostring(rank)
	pcall(function()
		local r = ba.ranks.Get(rank)
		name = (r.GetNiceName and r:GetNiceName()) or r:GetName()
	end)
	Emit('rank', pl, nil, name)
end)

-- ---------- привязка аккаунта ----------
local CODE_CHARS = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'

function ba.discord.CreateLinkCode(pl, cback)
	local sid = pl:SteamID64()
	local code = ''
	for i = 1, 6 do
		local n = math.random(#CODE_CHARS)
		code = code .. CODE_CHARS:sub(n, n)
	end

	db:query_ex('DELETE FROM ba_discord_links WHERE steamid="?";', {sid}, function()
		-- срок считает сама база (UNIX_TIMESTAMP): бот сравнивает по тем же часам,
		-- поэтому разница времени между сервером игры и машиной бота не влияет
		db:query_ex('INSERT INTO ba_discord_links(`code`, `steamid`, `name`, `expires`) VALUES("?","?","?",UNIX_TIMESTAMP() + 600);',
			{code, sid, pl:Name()}, function()
			cback(code)
		end)
	end)
end

-- ---------- уборка старых записей ----------
db:query_ex('DELETE FROM ba_discord_links WHERE expires<UNIX_TIMESTAMP();')
db:query_ex('DELETE FROM ba_discord_events WHERE sent<>0 AND created<"?";', {os.time() - 7 * 86400})
