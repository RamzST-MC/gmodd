ba.bans = ba.bans or {
	Cache = {},
}

local db = ba.data.GetDB()

function ba.bans.SyncAll(cback)
	db:query('SELECT * FROM `ba_bans` WHERE unban_time > ' .. os.time() .. ' OR unban_time = 0', function(data)
		ba.bans.Cache = {}
		if data then
			for k, v in ipairs(data) do
				-- из БД числа приходят строками — приводим к числам
				v.ban_time 	= tonumber(v.ban_time) or 0
				v.ban_len 	= tonumber(v.ban_len) or 0
				v.unban_time = tonumber(v.unban_time) or 0
				ba.bans.Cache[v.steamid] = v
			end
		end
		if cback then cback(data) end
	end)
end
timer.Create('ba.SyncBans', 60, 0, ba.bans.SyncAll)
ba.bans.SyncAll()

function ba.bans.Sync(steamid64, cback)
	db:query_ex('SELECT * FROM `ba_bans` WHERE steamid=? AND (unban_time>' .. os.time() .. ' OR unban_time=0)', {steamid64}, function(data)
		if data and data[1] then
			ba.bans.Cache[steamid64] = {
				['a_steamid'] 	= data[1]['a_steamid'],
				['a_name'] 		= data[1]['a_name'],
				['unban_time'] 	= tonumber(data[1]['unban_time']) or 0,
				['reason'] 		= data[1]['reason'],
				['ip'] 			= data[1]['ip'],
				['name'] 		= data[1]['name'],
				['ban_time'] 	= tonumber(data[1]['ban_time']) or 0,
				['steamid'] 	= data[1]['steamid'],
			}
			if cback then cback(data[1]) end
		end
	end)
end

function ba.bans.IsBanned(steamid64)
	local entry = ba.bans.Cache[steamid64]
	if entry ~= nil then
		local unban = tonumber(entry.unban_time) or 0
		if (unban == 0) or (unban > os.time()) then
			return true, entry
		end
	end
	return false
end
ba.IsBanned = ba.bans.IsBanned

function ba.bans.Ban(pl, reason, ban_len, admin, cback)
	local p_steamid
	if isplayer(pl) then
		p_steamid = pl:SteamID64()
	else
		p_steamid = ba.InfoTo64(pl)
	end
	
	if not p_steamid or p_steamid == '' or p_steamid == '0' then
		if cback then cback(nil, "Invalid SteamID") end
		return
	end
	
	local p_ip = (isplayer(pl) and pl:IPAddress() or '0')
	
	local p_name
	if isplayer(pl) then
		p_name = pl:Name()
		if ba.data and ba.data.Names then
			ba.data.Names[p_steamid] = p_name
		end
	else
		if ba.data and ba.data.Names and ba.data.Names[p_steamid] then
			p_name = ba.data.Names[p_steamid]
		else
			p_name = 'Unknown'
		end
	end
	
	print('[bAdmin Ban] Target:', p_name, '| SteamID:', p_steamid, '| IP:', p_ip)
	
	local a_steamid = (isplayer(admin) and admin:SteamID64() or 0)
	local a_name = (isplayer(admin) and admin:Name() or 'Console')
	local ban_time = os.time()
	local unban_time = ((ban_len == 0) and 0 or (ban_time + ban_len))
	
	db:query_ex('INSERT INTO ba_bans(steamid, ip, name, reason, a_steamid, a_name, ban_time, ban_len, unban_time) VALUES("?", "?", "?", "?", "?", "?", "?", "?", "?");', 
	{p_steamid, p_ip, p_name, reason, a_steamid, a_name, ban_time, ban_len, unban_time}, function(data)
		ba.bans.Cache[p_steamid] = {
			['a_steamid'] 	= a_steamid,
			['a_name'] 		= a_name,
			['unban_time'] 	= unban_time,
			['reason'] 		= reason,
			['ip'] 			= p_ip,
			['name'] 		= p_name,
			['ban_time'] 	= ban_time,
			['steamid'] 	= p_steamid,
		}
		
		print('[bAdmin] Ban saved to DB:', p_name, p_steamid)
		
		hook.Call('OnPlayerBan', ba, pl, reason, a_name, a_steamid, ban_time, ban_len)

		if (hook.Call('KickOnPlayerBan', ba, pl, reason, ban_len, admin) ~= false) and isplayer(pl) then 
			pl:Kick(reason) 
		end

		if IsValid(pl) then
			pl:SetNWInt('BannedTime', unban_time)
			pl:SetNetVar('TimeBanned', unban_time)
			pl:SetNetVar('AdminBan', a_name)
			pl:SetNetVar('ReasonBan', reason)
			pl:SetNetVar('AdminSteamID', a_steamid)
		end

		if cback then cback(data) end
	end)
end
ba.Ban = ba.bans.Ban

function ba.bans.Unban(steamid, reason, cback)
	db:query_ex('UPDATE ba_bans SET unban_time="?", unban_reason="?" WHERE steamid="?" AND unban_time>? OR steamid="?" AND unban_time=0;', 
	{os.time(), reason, steamid, os.time(), steamid}, function(data)
		ba.bans.Cache[steamid] = nil
		hook.Call('OnPlayerUnban', ba, steamid)
		if cback then cback(data) end
	end)
end
ba.Unban = ba.bans.Unban

timer.Create("ba.CheckBans", 15, 0, function()
    for k,v in ipairs(player.GetAll()) do
    	local banned, data = ba.bans.IsBanned(v:SteamID64())
		if v:IsBanned() and !banned and (v:Team() == TEAM_BANNED) then
        	hook.Call('OnPlayerUnban', ba, v:SteamID64())
        end
    end
end)

function ba.bans.UpdateBan(steamid, reason, time, admin, cback)
	local a_steamid = (isplayer(admin) and admin:SteamID64() or 0)
	local a_name = (isplayer(admin) and admin:Name() or 'Console')
	local ban_time = os.time()
	local ban_len = time
	local unban_time = ((ban_len == 0) and 0 or (ban_time + ban_len))
	
	db:query_ex('UPDATE ba_bans SET reason="?", a_steamid="?", a_name="?", ban_time="?", ban_len="?", unban_time="?" WHERE steamid="?" AND unban_time>? OR steamid="?" AND unban_time=0;', 
	{reason, a_steamid, a_name, ban_time, ban_len, unban_time, steamid, os.time(), steamid}, function(data)
		ba.bans.Sync(steamid, function()
			if ba.bans.Cache[steamid] then
				ba.bans.Cache[steamid]['a_steamid'] 	= a_steamid
				ba.bans.Cache[steamid]['a_name'] 		= a_name
				ba.bans.Cache[steamid]['unban_time'] 	= unban_time
				ba.bans.Cache[steamid]['reason'] 		= reason
				ba.bans.Cache[steamid]['ban_time'] 		= ban_time
			end
			if cback then cback(data) end
		end)
	end)
end
ba.UpdateBan = ba.bans.UpdateBan

local msg = [[
Вы забанены!
-------------------------------------
ID бана: {id}
Дата бана: {ban_date}
Дата разбана: {unban_date}
Админ: {admin}
Причина: {reason}
-------------------------------------
Написать амнистию/купить разбан: 
https://discord.gg/CGH6ax4n
]]

-- Подстановка по именам полей ({id}, {ban_date}, ...) — порядок строк можно менять свободно
local function buildBanMessage(tpl, fields)
	return (tpl:gsub('{([%w_]+)}', function(k) return tostring(fields[k] or '') end))
end

function ba.bans.CheckPassword(steamid, ip, pass, cl_pass, name)
	local banned, data = ba.bans.IsBanned(steamid)
	if banned then
		local banDate = os.date('%m/%d/%y - %H:%M', data.ban_time)
		local unbanDate = ((data.unban_time == 0) and 'Never' or os.date('%m/%d/%y - %H:%M', data.unban_time))
		local admin = data.a_name .. '(' .. util.SteamIDFrom64(data.a_steamid) .. ')'
		local banID = (rp and rp.accounts and rp.accounts.BanIDs[steamid]) or data.ban_id or '—'

		print('В пермаче ', steamid)
		return false, buildBanMessage(msg, {id = banID, ban_date = banDate, unban_date = unbanDate, admin = admin, reason = data.reason}) 
	end
end
hook.Add('CheckPassword', 'ba.Bans.CheckPassword', ba.bans.CheckPassword)

hook.Add("PlayerInitialSpawn", "Sync", function(ply)
	local sid = ply:SteamID64()
	local banned, data = ba.bans.IsBanned(sid)
	if !banned then return end
	nw.WaitForPlayer(ply, function()
		ply:SetNetVar('TimeBanned', data.unban_time)
		ply:SetNetVar('AdminBan', data.a_name)
		ply:SetNetVar('ReasonBan', data.reason)
		ply:SetNetVar('AdminSteamID', data.a_steamid)
	end)
end)