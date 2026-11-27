-- punishment_menu.lua
-- Положить в: lua/autorun/punishment_menu.lua (или туда, где лежал раньше)
--
-- РЕЖИМ ОТЛАДКИ (по умолчанию выключен):
--   сервер:  ba_punish_debug 1|0       (консоль сервера / rcon)
--   клиент:  ba_punish_debug_cl 1|0    (консоль или галочка: Утилиты -> Admin -> История наказаний)
-- Ошибки (pcall) выводятся всегда, независимо от режима отладки.

if SERVER then
	AddCSLuaFile()
end

-- Отладочный вывод: печатает только если convar включён
local function MakeDebug(cvar)
	return function(...)
		if not cvar:GetBool() then return end

		local parts = {}
		for i = 1, select('#', ...) do
			parts[#parts + 1] = tostring((select(i, ...)))
		end

		MsgC(Color(255, 200, 80), '[Наказания][DEBUG] ', color_white, table.concat(parts, ' ') .. '\n')
	end
end

-- ==================== СЕРВЕРНАЯ ЧАСТЬ ====================
if SERVER then
	util.AddNetworkString('ba.OpenPunishmentsMenu')
	util.AddNetworkString('ba.RequestPlayersList')
	util.AddNetworkString('ba.SendPlayersList')
	util.AddNetworkString('ba.OpenPlayerSelectMenu')

	local cv_debug = CreateConVar('ba_punish_debug', '0', FCVAR_ARCHIVE, 'Режим отладки меню наказаний (сервер): 1 - вкл, 0 - выкл')
	local dbg = MakeDebug(cv_debug)

	dbg('punishment_menu.lua загружен (СЕРВЕР)')

	local function NotifyPlayer(pl, text)
		if IsValid(pl) and pl.ChatPrint then
			pl:ChatPrint('[Наказания] ' .. text)
		end
	end

	local PUNISH_TABLES = {
		{type = 'ban', tbl = 'ba_bans', time = 'ban_time'},
		{type = 'mute', tbl = 'ba_mute_chat', time = 'mute_time'},
		{type = 'voice_mute', tbl = 'ba_mute_voice', time = 'mute_time'},
	}

	local function GetPunishmentsFromDB(steamid, punish_type, cback)
		local db = ba.data.GetDB()
		local sid = tostring(steamid)
		local steamid64 = string.match(sid, '^7656') and sid or util.SteamIDTo64(sid)

		local sources = {}
		for _, src in ipairs(PUNISH_TABLES) do
			if punish_type == 'all' or punish_type == src.type then
				sources[#sources + 1] = src
			end
		end

		if not db or #sources == 0 or not steamid64 or steamid64 == '0' then
			cback({})
			return
		end

		local results, pending, finished = {}, #sources, false

		local function finish()
			if finished then return end
			finished = true

			table.sort(results, function(a, b)
				return (tonumber(a.ban_time or a.mute_time) or 0) > (tonumber(b.ban_time or b.mute_time) or 0)
			end)

			cback(results)
		end

		for _, src in ipairs(sources) do
			db:query_ex('SELECT * FROM `' .. src.tbl .. '` WHERE steamid="?" ORDER BY `' .. src.time .. '` DESC', {steamid64}, function(data)
				if istable(data) then
					for _, row in ipairs(data) do
						row.punish_type = src.type
						results[#results + 1] = row
					end
				end

				pending = pending - 1
				if pending <= 0 then finish() end
			end)
		end

		timer.Simple(5, finish)
	end

	function ba.logs.OpenPlayerPunishments(pl, steamid, punish_type)
		if not IsValid(pl) then return end

		punish_type = punish_type or 'all'

		GetPunishmentsFromDB(steamid, punish_type, function(data)
			if not IsValid(pl) then return end

			if #data == 0 then
				local type_names = {all = 'наказаний', ban = 'банов', mute = 'мутов чата', voice_mute = 'голосовых мутов'}
				NotifyPlayer(pl, 'У игрока нет ' .. (type_names[punish_type] or 'наказаний') .. '.')
				return
			end

			net.Start('ba.OpenPunishmentsMenu')
				net.WriteString(steamid)
				net.WriteString(punish_type)
				net.WriteTable(data)
			net.Send(pl)
		end)
	end

	local function FindPlayerByNick(query)
		query = string.lower(query)

		for _, ply in ipairs(player.GetAll()) do
			if string.lower(ply:Nick()) == query then return ply end
		end

		for _, ply in ipairs(player.GetAll()) do
			if string.find(string.lower(ply:Nick()), query, 1, true) then return ply end
		end

		return nil
	end

	local function GetPlayersList()
		local list = {}

		for _, ply in ipairs(player.GetAll()) do
			list[#list + 1] = {
				name = ply:Nick(),
				steamid = ply:SteamID(),
				userid = ply:UserID(),
				admin = ply:IsAdmin() or ply:IsSuperAdmin()
			}
		end

		return list
	end

	net.Receive('ba.RequestPlayersList', function(len, pl)
		if not IsValid(pl) then return end
		if not pl:IsAdmin() and not pl:IsSuperAdmin() then return end

		net.Start('ba.SendPlayersList')
			net.WriteTable(GetPlayersList())
		net.Send(pl)
	end)

	local function ProcessCommand(pl, query, isAdmin, punish_type)
		if isAdmin and not pl:IsAdmin() and not pl:IsSuperAdmin() then
			NotifyPlayer(pl, 'Только для администраторов!')
			return
		end

		if not query or tostring(query) == '' then
			net.Start('ba.OpenPlayerSelectMenu')
			net.Send(pl)
			return
		end

		query = tostring(query)
		query = string.gsub(query, '"', '')
		query = string.Trim(query)

		local target = FindPlayerByNick(query)
		if target then
			query = target:SteamID()
		end

		-- SteamID32 (STEAM_...) или SteamID64 (7656...)
		if not string.find(query, 'STEAM_', 1, true) and not string.match(query, '^7656') then
			NotifyPlayer(pl, 'Неверный SteamID или игрок не найден: ' .. query)
			return
		end

		ba.logs.OpenPlayerPunishments(pl, query, punish_type)
	end

	if ba and ba.cmd then
		ba.cmd.Create('punishhistory', function(pl, args)
			local success, err = pcall(function()
				local query = args.target or ''
				ProcessCommand(pl, query, true, 'all')
			end)

			if not success then
				print('[punishhistory ERROR]', err)
			end

			return true
		end)
			:AddParam('string', 'target', true)
			:SetFlag('cmd_punishhistory')
			:SetIcon('icon16/application_view_list.png')
			:SetHelp('Открыть историю наказаний игрока')
			:AddAlias('ph')

		ba.cmd.Create('punishhistory_type', function(pl, args)
			local success, err = pcall(function()
				dbg('punishhistory_type вызвана, args:', type(args))

				local query = ''
				local punish_type = 'all'

				if type(args) == 'table' then
					query = args[1] or args.target or ''
					punish_type = args[2] or args.type or 'all'
				elseif type(args) == 'string' then
					local parts = string.Split(args, ' ')
					query = parts[1] or ''
					punish_type = parts[2] or 'all'
				end

				dbg('query:', query, 'punish_type:', punish_type)

				if punish_type ~= 'all' and punish_type ~= 'ban' and punish_type ~= 'mute' and punish_type ~= 'voice_mute' then
					punish_type = 'all'
				end

				ProcessCommand(pl, query, true, punish_type)
			end)

			if not success then
				print('[punishhistory_type ERROR]', err)
			end

			return true
		end)
			:AddParam('string', 'target', true)
			:AddParam('string', 'type', true)
			:SetFlag('cmd_punishhistory_type')
			:SetHelp('Открыть историю наказаний определённого типа')

		ba.cmd.Create('playerpunishments', function(pl, args)
			return true
		end)
			:SetFlag('cmd_playerpunishments')
			:SetHelp('История наказаний (требует флаг M)')
	end

	concommand.Add('ba_mypunish', function(pl, cmd, args)
		if not IsValid(pl) then return end

		local success, err = pcall(function()
			ba.logs.OpenPlayerPunishments(pl, pl:SteamID(), 'all')
		end)

		if not success then
			print('[mypunish ERROR]', err)
		end
	end)
end

-- ==================== КЛИЕНТСКАЯ ЧАСТЬ ====================
if CLIENT then
	local cv_debug = CreateClientConVar('ba_punish_debug_cl', '0', true, false, 'Режим отладки меню наказаний (клиент): 1 - вкл, 0 - выкл')
	local dbg = MakeDebug(cv_debug)

	dbg('punishment_menu.lua загружен (КЛИЕНТ)')

	-- ---------- шрифты ----------
	surface.CreateFont('PunMenu.Text',  {font = 'Montserrat', size = 17, weight = 500, extended = true})
	surface.CreateFont('PunMenu.Bold',  {font = 'Montserrat', size = 17, weight = 700, extended = true})
	surface.CreateFont('PunMenu.Label', {font = 'Montserrat', size = 16, weight = 500, extended = true})
	surface.CreateFont('PunMenu.Logo',  {font = 'Montserrat', size = 34, weight = 500, extended = true})

	-- ---------- палитра (как у скорборда) ----------
	local COL_PANEL_BG 		= Color(58, 58, 58, 195)
	local COL_LIST_BG 		= Color(24, 24, 24, 120)
	local COL_LABEL_BG 		= Color(24, 24, 24, 150)
	local COL_LABEL_TEXT 	= Color(205, 205, 210, 220)
	local COL_BTN 			= Color(0, 0, 0, 215)
	local COL_BTN_HOVER 	= Color(32, 32, 38, 240)
	local COL_ROW_1 		= Color(30, 32, 36, 190)
	local COL_ROW_2 		= Color(36, 38, 43, 190)
	local COL_ROW_HOVER 	= Color(70, 80, 100, 215)
	local COL_ROW_SELECTED 	= Color(137, 155, 190, 235)

	local COL_WHITE 		= Color(255, 255, 255)
	local COL_TEXT 			= Color(225, 228, 232)
	local COL_TEXT_DIM 		= Color(150, 158, 168)
	local COL_ADMIN 		= Color(255, 210, 80)
	local COL_STEAMID 		= Color(130, 170, 255)
	local COL_STATUS_ACTIVE = Color(255, 90, 90)
	local COL_STATUS_EXPIRED = Color(255, 180, 60)
	local COL_STATUS_REMOVED = Color(100, 220, 120)
	local COL_UNBAN_TEXT 	= Color(220, 200, 240)

	local COL_RED 			= Color(235, 45, 55)
	local COL_EMBLEM_DARK 	= Color(16, 16, 22, 245)
	local COL_SHADOW 		= Color(0, 0, 0, 170)

	local HEADER_H = 64

	-- ---------- утилиты ----------
	local function IsEmptyValue(val)
		if val == nil then return true end
		if val == 0 then return true end
		if val == '0' then return true end
		if val == 'NULL' then return true end
		if val == 'null' then return true end
		if type(val) == 'string' and string.Trim(val) == '' then return true end
		return false
	end

	local function NormalizeSteamID(steamid)
		if not steamid or steamid == 'Неизвестно' or steamid == '0' then return 'Неизвестно' end

		local sid = tostring(steamid)

		if string.match(sid, '^STEAM_0:%d+:%d+$') then return sid end

		if string.match(sid, '^7656') then
			local id64 = tonumber(sid)
			if id64 then
				local x = (id64 - 76561197960265728) % 2
				local y = math.floor((id64 - 76561197960265728 - x) / 2)
				return string.format('STEAM_0:%d:%d', x, y)
			end
		end

		return sid
	end

	local function ParseDurationClient(duration)
		if not duration then return 0 end

		local dur = tostring(duration)

		local minutes = string.match(dur, '^(%d+)mi$')
		if minutes then return tonumber(minutes) * 60 end

		local hours = string.match(dur, '^(%d+)h$')
		if hours then return tonumber(hours) * 3600 end

		local days = string.match(dur, '^(%d+)d$')
		if days then return tonumber(days) * 86400 end

		local seconds = string.match(dur, '^(%d+)s$')
		if seconds then return tonumber(seconds) end

		local num = tonumber(dur)
		if num then return num end

		return 0
	end

	local function FormatDurationShort(seconds)
		if seconds <= 0 then return 'Перм' end

		if seconds >= 3600 * 24 then
			return math.floor(seconds / (3600 * 24)) .. 'д'
		elseif seconds >= 3600 then
			return math.floor(seconds / 3600) .. 'ч'
		elseif seconds >= 60 then
			return math.floor(seconds / 60) .. 'м'
		end

		return seconds .. 'с'
	end

	-- ---------- логотип Majester Project (как в скорборде) ----------
	local function poly(points, col)
		surface.SetDrawColor(col)
		draw.NoTexture()
		surface.DrawPoly(points)
	end

	local function circlePoints(cx, cy, r, steps)
		local pts = {}
		for i = 0, steps - 1 do
			local a = math.rad(i * 360 / steps)
			pts[#pts + 1] = {x = cx + math.cos(a) * r, y = cy + math.sin(a) * r}
		end
		return pts
	end

	local function drawEmblem(cx, cy, size)
		local k = size / 64

		poly(circlePoints(cx, cy, 32 * k, 44), COL_RED)
		poly(circlePoints(cx, cy, 28.5 * k, 44), COL_EMBLEM_DARK)

		local function P(px, py) return {x = cx + px * k, y = cy + (py + 1) * k} end

		poly({P(-18, 5), P(18, 5), P(18, 13), P(-18, 13)}, COL_WHITE)
		poly({P(-18, 5), P(-18, -9), P(-7, 5)}, COL_WHITE)
		poly({P(-9, 5), P(0, -13), P(9, 5)}, COL_WHITE)
		poly({P(7, 5), P(18, -9), P(18, 5)}, COL_WHITE)

		poly({P(-18, 8), P(18, 8), P(18, 10.5), P(-18, 10.5)}, COL_RED)
		poly(circlePoints(cx - 18 * k, cy + (-9 + 1) * k, 2.6 * k, 14), COL_RED)
		poly(circlePoints(cx, cy + (-13 + 1) * k, 3.2 * k, 14), COL_RED)
		poly(circlePoints(cx + 18 * k, cy + (-9 + 1) * k, 2.6 * k, 14), COL_RED)
	end

	local function drawLogo(w, cy, size)
		surface.SetFont('PunMenu.Logo')
		local wMaj 		= surface.GetTextSize('Majester')
		local wSpace 	= surface.GetTextSize(' ')
		local wProj 	= surface.GetTextSize('Project')

		local gap 	= 12
		local total = size + gap + wMaj + wSpace + wProj
		local x 	= (w - total) * 0.5

		drawEmblem(x + size * 0.5, cy, size)

		local tx = x + size + gap
		draw.SimpleText('Majester', 'PunMenu.Logo', tx + 2, cy + 2, COL_SHADOW, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText('Majester', 'PunMenu.Logo', tx, cy, COL_RED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText('Project', 'PunMenu.Logo', tx + wMaj + wSpace + 2, cy + 2, COL_SHADOW, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText('Project', 'PunMenu.Logo', tx + wMaj + wSpace, cy, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	-- ---------- общие элементы интерфейса ----------
	local function drawBlurBG(panel, w, h)
		local x, y = panel:LocalToScreen(0, 0)

		if draw.DrawBlur then
			draw.DrawBlur(5, x, y, w, h, nil, COL_PANEL_BG)
		else
			draw.RoundedBox(6, 0, 0, w, h, Color(COL_PANEL_BG.r, COL_PANEL_BG.g, COL_PANEL_BG.b, 235))
		end
	end

	-- чёрная кнопка как в скорборде
	local function paintButton(label)
		return function(self, w, h)
			draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and COL_BTN_HOVER or COL_BTN)
			draw.SimpleText(label, 'PunMenu.Bold', w * 0.5, h * 0.5, COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	-- окно в стиле скорборда: размытый фон, логотип по центру, заголовок слева, кнопка «Закрыть» справа
	local function MakeFrame(w, h, title)
		local frame = vgui.Create('DFrame')
		frame:SetSize(w, h)
		frame:SetTitle('')
		frame:Center()
		frame:MakePopup()
		frame:SetDeleteOnClose(true)
		frame:SetDraggable(true)
		frame:ShowCloseButton(false)
		frame:DockPadding(0, HEADER_H, 0, 0)
		frame.Title = title or ''

		frame.Paint = function(self, pw, ph)
			drawBlurBG(self, pw, ph)
			drawLogo(pw, HEADER_H * 0.5, 50)
			draw.SimpleText(self.Title, 'PunMenu.Bold', 20, HEADER_H * 0.5, COL_LABEL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		local close = vgui.Create('DButton', frame)
		close:SetText('')
		close:SetSize(100, 35)
		close:SetPos(w - 100 - 14, math.floor((HEADER_H - 35) * 0.5))
		close.Paint = paintButton('Закрыть')
		close.DoClick = function() frame:Close() end

		return frame
	end

	-- таблица в стиле скорборда
	local function StyleList(list)
		list:SetMultiSelect(false)
		list:SetHeaderHeight(28)
		list:SetDataHeight(30)

		list.Paint = function(self, w, h)
			draw.RoundedBox(5, 0, 0, w, h, COL_LIST_BG)
		end

		if IsValid(list.pnlCanvas) then
			list.pnlCanvas.Paint = function() end
		end

		local vbar = list.VBar
		if IsValid(vbar) then
			vbar:SetWide(10)
			vbar.Paint = function() end
			if IsValid(vbar.btnUp) then vbar.btnUp.Paint = function() end end
			if IsValid(vbar.btnDown) then vbar.btnDown.Paint = function() end end
			if IsValid(vbar.btnGrip) then
				vbar.btnGrip.Paint = function(self, w, h)
					draw.RoundedBox(4, 2, 0, w - 4, h, Color(110, 120, 138, 200))
				end
			end
		end
	end

	-- заголовки колонок как строка подписей скорборда
	local function StyleColumns(list)
		for _, col in ipairs(list.Columns or {}) do
			if IsValid(col) and IsValid(col.Header) then
				col.Header:SetText('')
				local text = col.Header.ColumnText or ''
				col.Header.Paint = function(self, w, h)
					draw.RoundedBox(0, 0, 0, w, h, COL_LABEL_BG)
					draw.SimpleText(self.ColumnText or text, 'PunMenu.Label', 10, h * 0.5, COL_LABEL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
			end
		end
	end

	local function AddColumn(list, name, width)
		local col = list:AddColumn(name)
		col:SetWidth(width)
		if IsValid(col.Header) then
			col.Header.ColumnText = name
		end
		return col
	end

	-- строка таблицы: чередующийся фон, подсветка наведения/выбора
	local function StyleLine(line, idx, colorFn)
		line.Paint = function(self, w, h)
			local bg = (idx % 2 == 0) and COL_ROW_2 or COL_ROW_1

			if self:IsSelected() then
				bg = COL_ROW_SELECTED
			elseif self:IsHovered() or self:IsChildHovered() then
				bg = COL_ROW_HOVER
			end

			draw.RoundedBox(4, 0, 1, w, h - 2, bg)
		end

		for col, label in ipairs(line.Columns or {}) do
			if IsValid(label) then
				label:SetFont('PunMenu.Text')
				label:SetContentAlignment(4)
				label:SetTextInset(10, 0)
				label:SetTextColor(colorFn and colorFn(col) or COL_TEXT)
			end
		end
	end

	-- всплывающее уведомление «Скопировано»
	local function ShowCopyNotification(text)
		local msg = 'Скопировано: ' .. tostring(text)

		surface.SetFont('PunMenu.Bold')
		local tw = surface.GetTextSize(msg)

		local notif = vgui.Create('DPanel')
		notif:SetSize(math.min(tw + 40, ScrW() - 40), 38)
		notif:SetPos(ScrW() * 0.5 - notif:GetWide() * 0.5, ScrH() - 110)
		notif:SetMouseInputEnabled(false)
		notif:SetKeyboardInputEnabled(false)
		notif:SetZPos(32767)
		notif.Paint = function(self, w, h)
			draw.RoundedBox(6, 0, 0, w, h, COL_BTN)
			draw.SimpleText(msg, 'PunMenu.Bold', w * 0.5, h * 0.5, COL_STATUS_REMOVED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		timer.Simple(2, function()
			if IsValid(notif) then
				notif:AlphaTo(0, 0.5, 0, function()
					if IsValid(notif) then notif:Remove() end
				end)
			end
		end)
	end

	-- ====================================================================
	-- МЕНЮ ВЫБОРА ИГРОКА
	-- ====================================================================
	local onPlayersList -- приёмник списка игроков (один net.Receive на всю сессию)

	net.Receive('ba.SendPlayersList', function()
		local players = net.ReadTable()
		if onPlayersList then onPlayersList(players) end
	end)

	local function CreatePlayerSelectMenu()
		if IsValid(_G.PlayerSelectMenuFrame) then
			_G.PlayerSelectMenuFrame:Remove()
		end

		local frame = MakeFrame(780, 520, 'Выберите игрока')
		_G.PlayerSelectMenuFrame = frame

		-- панель поиска
		local searchPanel = vgui.Create('DPanel', frame)
		searchPanel:Dock(TOP)
		searchPanel:SetTall(44)
		searchPanel:DockMargin(5, 4, 5, 4)
		searchPanel.Paint = function() end

		local searchEntry = vgui.Create('DTextEntry', searchPanel)
		searchEntry:Dock(FILL)
		searchEntry:DockMargin(0, 4, 0, 4)
		searchEntry:SetFont('PunMenu.Text')
		searchEntry:SetUpdateOnType(true)
		searchEntry.Paint = function(self, w, h)
			draw.RoundedBox(6, 0, 0, w, h, COL_BTN)

			if self:GetValue() == '' then
				draw.SimpleText('Поиск по нику...', 'PunMenu.Text', 10, h * 0.5, Color(150, 150, 155, 160), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end

			self:DrawTextEntryText(COL_WHITE, COL_ROW_SELECTED, COL_WHITE)
		end

		-- таблица
		local list = vgui.Create('DListView', frame)
		list:Dock(FILL)
		list:DockMargin(5, 0, 5, 6)
		StyleList(list)

		AddColumn(list, 'Имя', 300)
		AddColumn(list, 'SteamID', 230)
		AddColumn(list, 'Статус', 150)
		StyleColumns(list)

		local allPlayers = {}

		local function Populate(filter)
			list:Clear()
			filter = string.lower(filter or '')

			local idx = 0
			for _, ply in ipairs(allPlayers) do
				if filter == '' or string.find(string.lower(ply.name), filter, 1, true) then
					idx = idx + 1

					local steamid32 = NormalizeSteamID(ply.steamid)
					local line = list:AddLine(ply.name, steamid32, ply.admin and 'Админ' or 'Игрок')
					line.PlayerData = ply
					line.SteamID32 = steamid32

					StyleLine(line, idx, function(col)
						if col == 2 then return COL_STEAMID end
						if col == 3 then return ply.admin and COL_ADMIN or COL_TEXT_DIM end
						return COL_TEXT
					end)
				end
			end
		end

		onPlayersList = function(players)
			if not IsValid(list) then return end
			allPlayers = players or {}
			Populate(searchEntry:GetValue())
		end

		searchEntry.OnValueChange = function(self, val)
			Populate(val)
		end

		-- ЛКМ — открыть историю, ПКМ — скопировать SteamID
		list.OnRowSelected = function(self, rowIdx, line)
			if not line.PlayerData then return end
			RunConsoleCommand('ba', 'punishhistory', line.PlayerData.steamid)
			frame:Close()
		end

		list.OnRowRightClick = function(self, rowIdx, line)
			if not line.SteamID32 then return end
			SetClipboardText(line.SteamID32)
			ShowCopyNotification('SteamID: ' .. line.SteamID32)
		end

		net.Start('ba.RequestPlayersList')
		net.SendToServer()

		return frame
	end

	-- ====================================================================
	-- МЕНЮ НАКАЗАНИЙ ИГРОКА
	-- ====================================================================
	local _allPunishments = {}
	local _currentSteamID = ''
	local _currentPunishType = 'all'

	-- пропорции колонок (сумма = 1)
	local PUNISH_COLUMNS = {
		{'Дата', 0.095},
		{'Игрок', 0.105},
		{'SteamID игрока', 0.105},
		{'Причина', 0.17},
		{'Админ', 0.095},
		{'SteamID админа', 0.105},
		{'Срок', 0.045},
		{'Окончание', 0.095},
		{'Причина снятия', 0.115},
		{'Статус', 0.07},
	}

	local filterTypes = {
		{id = 'all', name = 'Все наказания'},
		{id = 'ban', name = 'Баны'},
		{id = 'mute', name = 'Муты чата'},
		{id = 'voice_mute', name = 'Муты голоса'}
	}

	local function GetFilterName(ftype)
		for _, ft in ipairs(filterTypes) do
			if ft.id == ftype then return ft.name end
		end
		return 'Все наказания'
	end

	local function GetFilteredCount(ftype)
		if ftype == 'all' then return #_allPunishments end

		local count = 0
		for _, pun in ipairs(_allPunishments) do
			local ptype = pun.punish_type or pun.type or 'ban'
			if ptype == ftype then count = count + 1 end
		end

		return count
	end

	-- значок фильтра (три ползунка), рисуется кодом
	local function drawFilterIcon(x, y)
		surface.SetDrawColor(255, 255, 255, 220)
		for i = 0, 2 do
			local ly = y + 3 + i * 5
			surface.DrawRect(x, ly, 16, 1)
			surface.DrawRect(x + (i == 1 and 9 or (i == 0 and 4 or 11)), ly - 2, 3, 5)
		end
	end

	local function CreatePunishmentsMenu(steamid, punishments, punish_type)
		if IsValid(_G.PunishmentsMenuFrame) then
			_G.PunishmentsMenuFrame:Remove()
		end

		if not punish_type or punish_type == '' then
			punish_type = 'all'
		end

		punishments = punishments or {}

		_allPunishments = punishments
		_currentSteamID = steamid
		_currentPunishType = punish_type

		dbg('Создание меню: steamid =', steamid, 'type =', punish_type, 'count =', #_allPunishments)

		local frameW = math.min(math.floor(ScrW() * 0.8), 1800)
		local frameH = math.min(math.floor(ScrH() * 0.75), 800)

		local frame = MakeFrame(frameW, frameH, 'Наказания: ' .. NormalizeSteamID(steamid) .. ' (0)')
		_G.PunishmentsMenuFrame = frame

		local currentFilter = _currentPunishType

		-- панель с кнопкой фильтра
		local toolbar = vgui.Create('DPanel', frame)
		toolbar:Dock(TOP)
		toolbar:SetTall(44)
		toolbar:DockMargin(5, 4, 5, 4)
		toolbar.Paint = function() end

		local filterBtn = vgui.Create('DButton', toolbar)
		filterBtn:SetText('')
		filterBtn:SetSize(260, 36)
		filterBtn:SetPos(0, 4)
		filterBtn.Paint = function(self, w, h)
			draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and COL_BTN_HOVER or COL_BTN)
			drawFilterIcon(12, h * 0.5 - 8)

			local text = GetFilterName(currentFilter) .. ' (' .. GetFilteredCount(currentFilter) .. ')'
			draw.SimpleText(text, 'PunMenu.Bold', 40, h * 0.5, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		-- выпадающий список фильтра
		local dropdownPanel

		local function CloseDropdown()
			if IsValid(dropdownPanel) then
				dropdownPanel:Remove()
			end
			dropdownPanel = nil
		end

		filterBtn.DoClick = function()
			if IsValid(dropdownPanel) then
				CloseDropdown()
				return
			end

			dropdownPanel = vgui.Create('DPanel', frame)
			dropdownPanel:SetSize(260, #filterTypes * 32 + 8)

			local sx, sy = filterBtn:LocalToScreen(0, filterBtn:GetTall() + 2)
			local fx, fy = frame:ScreenToLocal(sx, sy)
			dropdownPanel:SetPos(fx, fy)
			dropdownPanel:MoveToFront()

			dropdownPanel.Paint = function(self, w, h)
				draw.RoundedBox(6, 0, 0, w, h, Color(0, 0, 0, 240))
			end

			-- закрыть при клике вне списка
			dropdownPanel.Think = function(self)
				if input.IsMouseDown(MOUSE_LEFT) and not self:IsHovered() and not self:IsChildHovered() and not filterBtn:IsHovered() then
					CloseDropdown()
				end
			end

			for _, ft in ipairs(filterTypes) do
				local item = vgui.Create('DButton', dropdownPanel)
				item:Dock(TOP)
				item:DockMargin(4, 4, 4, 0)
				item:SetTall(28)
				item:SetText('')

				local isActive = currentFilter == ft.id
				item.Paint = function(self, w, h)
					if isActive then
						draw.RoundedBox(4, 0, 0, w, h, COL_ROW_SELECTED)
					elseif self:IsHovered() then
						draw.RoundedBox(4, 0, 0, w, h, COL_ROW_HOVER)
					end

					draw.SimpleText(ft.name .. ' (' .. GetFilteredCount(ft.id) .. ')', 'PunMenu.Text', 10, h * 0.5, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end

				item.DoClick = function()
					currentFilter = ft.id
					CloseDropdown()

					if IsValid(frame) then frame:Close() end

					RunConsoleCommand('ba', 'punishhistory_type', steamid, ft.id)
				end
			end
		end

		-- таблица
		local list = vgui.Create('DListView', frame)
		list:Dock(FILL)
		list:DockMargin(5, 0, 5, 6)
		StyleList(list)

		local listW = frameW - 10 - 10 -- минус отступы и полоса прокрутки
		for _, c in ipairs(PUNISH_COLUMNS) do
			AddColumn(list, c[1], math.floor(listW * c[2]))
		end
		StyleColumns(list)

		-- фильтрация записей
		local filteredPunishments = {}
		for _, pun in ipairs(punishments) do
			local ptype = pun.punish_type or pun.type or 'ban'
			if currentFilter == 'all' or ptype == currentFilter then
				table.insert(filteredPunishments, pun)
			end
		end

		dbg('Отфильтровано записей:', #filteredPunishments, 'из', #punishments)

		local currentTime = os.time()
		local playerSteamID = NormalizeSteamID(steamid)

		for i, pun in ipairs(filteredPunishments) do
			-- Дата
			local date = 'Неизвестно'
			local time_val = pun.ban_time or pun.mute_time or pun.timestamp or pun.created
			if time_val and tonumber(time_val) then
				date = os.date('%d.%m.%Y %H:%M', tonumber(time_val))
			end

			-- Игрок: ник из записи, если он там есть
			local playerName = pun.name or pun.player_name
			if IsEmptyValue(playerName) then playerName = playerSteamID end

			-- Причина
			local reason = pun.reason or 'Не указана'
			if reason == '<reason>' then reason = 'Не указана' end

			-- Админ
			local admin = pun.a_name or pun.admin_name or 'Неизвестно'

			local adminSteamID = 'Неизвестно'
			if pun.a_steamid or pun.admin_steamid then
				adminSteamID = NormalizeSteamID(pun.a_steamid or pun.admin_steamid)
			end

			-- Срок
			local durationText = 'Перм'
			local length_seconds = 0
			local length_val = pun.ban_len or pun.mute_len or pun.length or pun.duration
			if length_val then
				length_seconds = ParseDurationClient(length_val)
				if length_seconds > 0 then
					durationText = FormatDurationShort(length_seconds)
				end
			end

			-- Окончание
			local endTimeText = '—'
			local end_time = nil
			if length_seconds > 0 and time_val and tonumber(time_val) then
				end_time = tonumber(time_val) + length_seconds
				endTimeText = os.date('%d.%m.%Y %H:%M', end_time)
			end

			-- Причина снятия
			local unbanReasonText = '—'
			local unban_time_val = pun.unban_time or pun.unmute_time
			local unban_reason_val = pun.unban_reason or pun.unmute_reason
			local unban_time_num = tonumber(unban_time_val)
			local has_unban_reason = not IsEmptyValue(unban_reason_val)

			if unban_time_num and unban_time_num > 0 and has_unban_reason then
				local raw_reason = unban_reason_val

				if isnumber(raw_reason) then
					unbanReasonText = 'Администратор (ID: ' .. raw_reason .. ')'
				elseif isstring(raw_reason) then
					raw_reason = string.Trim(raw_reason)
					raw_reason = string.gsub(raw_reason, '"', '')

					if raw_reason == '' or raw_reason == '0' then
						unbanReasonText = 'Истёк срок'
					else
						local admin_id, admin_info = string.match(raw_reason, '^(%d+)%s+%[(.+)%]$')

						if admin_id and admin_info then
							if string.find(admin_info, 'STEAM_', 1, true) then
								unbanReasonText = NormalizeSteamID(admin_info)
							else
								unbanReasonText = admin_info
							end
						else
							local lower_reason = string.lower(raw_reason)
							if string.find(lower_reason, 'замен', 1, true) then
								unbanReasonText = 'Заменён'
							else
								unbanReasonText = raw_reason
							end
						end
					end
				end
			end

			-- Статус
			local statusText, statusColor = 'Активен', COL_STATUS_ACTIVE

			if unban_time_num and unban_time_num > 0 and has_unban_reason then
				statusText, statusColor = 'Снят', COL_STATUS_REMOVED
			elseif end_time and currentTime > end_time then
				statusText, statusColor = 'Истёк срок', COL_STATUS_EXPIRED
			end

			local line = list:AddLine(date, playerName, playerSteamID, reason, admin, adminSteamID, durationText, endTimeText, unbanReasonText, statusText)

			line.CopyText = string.format('Дата: %s | Игрок: %s | Причина: %s | Админ: %s | Срок: %s | Окончание: %s | Причина снятия: %s | Статус: %s',
				date, playerSteamID, reason, admin, durationText, endTimeText, unbanReasonText, statusText)
			line.Reason = reason

			StyleLine(line, i, function(col)
				if col == 1 then return COL_TEXT_DIM end
				if col == 2 or col == 3 or col == 6 then return COL_STEAMID end
				if col == 4 then return COL_WHITE end
				if col == 5 then return COL_ADMIN end
				if col == 9 then return COL_UNBAN_TEXT end
				if col == 10 then return statusColor end
				return COL_TEXT
			end)

			-- жирным: причина и статус
			if IsValid(line.Columns[4]) then line.Columns[4]:SetFont('PunMenu.Bold') end
			if IsValid(line.Columns[10]) then line.Columns[10]:SetFont('PunMenu.Bold') end
		end

		-- клик — скопировать строку целиком, двойной клик — SteamID
		list.OnRowSelected = function(self, rowIdx, line)
			if not line.CopyText then return end
			SetClipboardText(line.CopyText)
			ShowCopyNotification(line.Reason or '')
		end

		list.DoDoubleClick = function(self, rowIdx, line)
			SetClipboardText(steamid)
			ShowCopyNotification('SteamID: ' .. NormalizeSteamID(steamid))
		end

		frame.Title = 'Наказания: ' .. NormalizeSteamID(steamid) .. ' (' .. #filteredPunishments .. ')'

		return frame
	end

	net.Receive('ba.OpenPunishmentsMenu', function(len)
		local steamid = net.ReadString()
		local punish_type = net.ReadString()
		local punishments = net.ReadTable()

		dbg('Получено меню: steamid =', steamid, 'type =', punish_type, 'count =', #punishments)

		CreatePunishmentsMenu(steamid, punishments, punish_type)
	end)

	net.Receive('ba.OpenPlayerSelectMenu', function(len)
		CreatePlayerSelectMenu()
	end)

	properties.Add('view_punishments_history', {
		MenuLabel = 'История наказаний',
		Order = 999,
		MenuIcon = 'icon16/application_view_list.png',
		Filter = function(self, ent, pl)
			if not IsValid(ent) or not ent:IsPlayer() then return false end
			if ent == pl then return true end
			return pl:IsAdmin() or pl:IsSuperAdmin()
		end,
		Action = function(self, ent)
			if not IsValid(ent) then return end
			RunConsoleCommand('ba', 'punishhistory', ent:SteamID())
		end
	})

	hook.Add('PopulateToolMenu', 'PunishmentsMenuTool', function()
		spawnmenu.AddToolMenuOption('Utilities', 'Admin', 'PunishmentsHistory', 'История наказаний', '', '', function(panel)
			panel:ClearControls()
			panel:SetName('История наказаний')

			local btn1 = vgui.Create('DButton', panel)
			btn1:SetText('Открыть список игроков')
			btn1:Dock(TOP)
			btn1:DockMargin(0, 5, 0, 5)
			btn1.DoClick = function()
				RunConsoleCommand('ba', 'punishhistory')
			end
			panel:AddItem(btn1)

			panel:Help('Или введите SteamID/ник:')
			local textEntry = panel:TextEntry('SteamID / Ник')
			textEntry:SetValue('')

			local btn2 = vgui.Create('DButton', panel)
			btn2:SetText('Открыть историю')
			btn2:Dock(TOP)
			btn2:DockMargin(0, 5, 0, 5)
			btn2.DoClick = function()
				local val = textEntry:GetValue()
				if val and val ~= '' then
					RunConsoleCommand('ba', 'punishhistory', val)
				else
					RunConsoleCommand('ba', 'punishhistory')
				end
			end
			panel:AddItem(btn2)

			panel:Help('')
			panel:CheckBox('Режим отладки (клиент)', 'ba_punish_debug_cl')
			panel:Help('Серверная отладка: ba_punish_debug 1|0 в консоли сервера')

			panel:Help('')
			panel:Help('Команды:')
			panel:Help('• ba punishhistory <ник/steamid> (только админы)')
			panel:Help('• ba ph <ник/steamid> (только админы)')
			panel:Help('• ba_mypunish (все игроки - свои наказания)')
			panel:Help('• ПКМ по игроку → История наказаний (только админы)')
		end)
	end)
end