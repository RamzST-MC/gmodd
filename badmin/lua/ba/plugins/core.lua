-- ==========================================
-- Конфигурация админ-мода
-- ==========================================
-- Использование словарей (true) вместо таблиц для мгновенного поиска O(1)
local AdminmodeInRpJob = {
	["STEAM_0:0:579509691"] = true,
}

local AdminmodeCurators = {
	["root"]       = true,
	["superadmin"] = true,
	["stadmin"]    = true,
	["admin"]      = true,
	["moderator"]  = true,
	["sponsor"]    = true,
	["helper"]     = true,
}

local allowedDo = {
	["STEAM_0:0:0"] = true
}

-- ==========================================
-- Команда: Info (Информация об игроке)
-- ==========================================
ba.cmd.Create('Info', function(pl, args)
	local target = args.target
	local cmdName = '!info'
	
	pl:ChatPrint('Имя: ' .. target:Name())
	pl:ChatPrint('SteamID: ' .. target:SteamID())
	pl:ChatPrint('Ранг: ' .. target:GetUserGroup())
	pl:ChatPrint('Отыграно: ' .. ba.str.FormatTime(target:GetPlayTime()))
	
	target:ChatPrint('Какой-то человек использовал на вас команду: ' .. cmdName)
end)
:AddParam('player_entity', 'target')
:SetFlag('cmd_info')
:SetHelp('Информация')

-- ==========================================
-- Команда: SetRank (Изменение ранга)
-- ==========================================
term.Add('SetRank', '# установил # ранг # # #')

ba.cmd.Create('SetRank', function(pl, args)
	if args.exp_time and not args.exp_rank then
		return -- ba.notify_err(pl, term.Get('MissingArg'), 'exp_rank')
	end
	
	if pl:IsPlayer() and args.rank == "root" then 
		return ba.notify(pl, "?")
	end
	
	ba.data.SetRank(
		args.target, 
		args.rank, 
		(args.exp_rank or args.rank), 
		(args.exp_time and os.time() + args.exp_time or 0), 
		function(data)
			local expRankStr = args.exp_rank and ('с истеком до ' .. args.exp_rank) or ''
			local expTimeStr = args.exp_time and ('на ' .. args.raw.exp_time) or ''
			ba.notify_all(term.Get('SetRank'), pl, args.target, args.rank, expRankStr, expTimeStr)
		end
	)
	
	if IsValid(args.target) then 
		args.target:ConCommand('spawnmenu_reload') 
	end
end)
:AddParam('player_steamid', 'target')
:AddParam('rank', 'rank')
:AddParam('time', 'exp_time', 'optional')
:AddParam('rank', 'exp_rank', 'optional')
:SetFlag('cmd_setgroup')
:SetHelp('Изменяет ранг игрока. Пример: /setgroup (ник) (ранг)')
:SetIcon('icon16/group.png')

-- ==========================================
-- Команда: tiho (Разбан)
-- ==========================================
ba.cmd.Create('tiho', function(pl, args)
	if pl:IsPlayer() and not pl:IsRoot() and pl == args.steamid then 
		return 
	end
	
	ba.Unban(ba.InfoTo64(args.steamid), args.reason .. ' [' .. (IsValid(pl) and pl:SteamID() or 'Консоль') .. ']', function()
		hook.Call('ba.SendUnBanInfo', nil, pl, args)
	end)
end)
:AddParam('player_steamid', 'steamid')
:AddParam('string', 'reason')
:SetFlag('cmd_tiho')
:SetHelp('Разбанить')

-- ==========================================
-- Команда: SetModel (Смена модели)
-- ==========================================
ba.cmd.Create('SetModel', function(pl, args)
	args.target:SetModel(args.model)
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'model')
:SetFlag('cmd_setmodel')
:SetHelp('Меняет модель')
:SetIcon('icon16/heart.png')

-- ==========================================
-- Команда: AdminMode (Админ-мод)
-- ==========================================
term.Add('EnterAdminmode', '# включил админ-мод.')
term.Add('ExitAdminmode', '# выключил админ-мод.')

ba.cmd.Create('AdminMode', function(pl, args)
	local isSuperAdmin = pl:IsSuperAdmin()
	local isInRpJob = AdminmodeInRpJob[pl:SteamID()]
	local isCurator = AdminmodeCurators[pl:GetUserGroup()]
	local isRestricted = not isSuperAdmin and not isInRpJob and not isCurator

	if pl:GetBVar('adminmode') then
		-- Выход из админ-мода
		if isRestricted then
			pl:ChangeTeam(TEAM_CITIZEN)
		else
			ba.notify_staff(term.Get('ExitAdminmode'), pl)
			pl:SetBVar('adminmode', false)
			pl:GodDisable()
			
			if pl:GetNoDraw() then
				pl:SetNoDraw(false)
				for _, weapon in pairs(pl:GetWeapons()) do
					weapon:SetNoDraw(false)
				end
			end
		end
	else
		-- Вход в админ-мод
		if isRestricted then
			pl:ChangeTeam(TEAM_ADMIN)
		else
			ba.notify_staff(term.Get('EnterAdminmode'), pl)
			pl:SetBVar('adminmode', true)
		end
	end
end)
:SetFlag('cmd_adminmode')
:SetHelp('Включить/выключить админ-мод')

-- Синхронизация админ-мода со сменой команды
hook.Add("OnPlayerChangedTeam", "ba_adminmode_team_sync", function(pl, beforeTeam, afterTeam)
	if afterTeam == TEAM_ADMIN then
		pl:SetBVar('adminmode', true)
	elseif beforeTeam == TEAM_ADMIN then
		pl:SetBVar('adminmode', false)
	end
end)

-- ==========================================
-- Система помощи (Help Menu)
-- ==========================================
if CLIENT then
	local HelpPanel = {}
	
	function HelpPanel:Init()
		self.SearchBar = ui.Create('DTextEntry', self)
		self.SearchBar:RequestFocus()
		
		self.SearchBar.Paint = function(panel, w, h)
			draw.RoundedBox(6, 0, 0, w, h, Color(0, 0, 0, 215))
			if panel:GetValue() == '' then
				draw.SimpleText('Поиск команды...', panel:GetFont(), 6, h * 0.5, Color(150, 150, 155, 170), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			panel:DrawTextEntryText(color_white, Color(137, 155, 190), color_white)
		end
		
		self.SearchBar.OnChange = function(panel)
			self.CommandList:RefreshCommands(panel:GetValue())
		end
		
		self.CommandList = ui.Create('ui_listview', self)
		
		self.CommandList.RefreshCommands = function(list, searchText)
			list:Reset()
			
			if ba.HelpAvailable == nil then
				list:AddSpacer('Загрузка команд...')
				return
			end
			
			searchText = searchText and searchText:Trim()
			if searchText == '' then searchText = nil end
			
			local foundCount = 0
			
			for cmdName, cmdData in pairs(ba.cmd.GetTable()) do
				if cmdName ~= cmdData:GetName() and not searchText then continue end
				
				local isAvailable = (not istable(ba.HelpAvailable)) or ba.HelpAvailable[cmdData:GetName()]
				if not isAvailable then continue end
				
				local hasFlag = not cmdData:GetFlag() or LocalPlayer():HasFlag(cmdData:GetFlag())
				local matchesSearch = not searchText or 
									  string.find(cmdName, searchText:lower(), 1, true) or 
									  (cmdData:GetHelp() and string.find(cmdData:GetHelp():lower(), searchText:lower(), 1, true))
				
				if hasFlag and matchesSearch then
					local displayName = (cmdName ~= cmdData:GetName() and '' or '') .. cmdData:GetNiceName()
					local helpText = cmdData:GetHelp() and ('\n' .. cmdData:GetHelp()) or ''
					
					local row = list:AddRow(displayName .. helpText)
					local rowHeight = cmdData:GetHelp() and 70 or 45
					
					row:SetTall(rowHeight)
					row:SetContentAlignment(4)
					row:SetTextInset(5, 0)
					foundCount = foundCount + 1
				end
			end
			
			if foundCount <= 0 then
				list:AddSpacer('Команды не найдены!')
			end
		end
		
		ba.HelpPanel = self
		self.CommandList:RefreshCommands()
		
		net.Start('ba.HelpAvailable')
		net.SendToServer()
		
		timer.Simple(2, function()
			if IsValid(self) and ba.HelpAvailable == nil then
				ba.HelpAvailable = false
				self.CommandList:RefreshCommands(self.SearchBar:GetValue())
			end
		end)
	end
	
	function HelpPanel:PerformLayout()
		self.SearchBar:SetPos(0, 0)
		self.SearchBar:SetSize(self:GetWide(), 25)
		self.CommandList:SetPos(0, 30)
		self.CommandList:SetSize(self:GetWide(), self:GetTall() - 30)
	end
	
	function HelpPanel:DockToFrame()
		local parent = self:GetParent()
		local x, y = parent:GetDockPos()
		self:SetPos(x, y)
		self:SetSize(parent:GetWide() - 10, parent:GetTall() - (y + 5))
	end
	
	vgui.Register('ba_help_panel', HelpPanel, 'Panel')
end

if SERVER then
	util.AddNetworkString('ba.HelpAvailable')
	
	net.Receive('ba.HelpAvailable', function(len, pl)
		if not IsValid(pl) then return end
		if (pl._NextHelpAvailable or 0) > CurTime() then return end
		
		pl._NextHelpAvailable = CurTime() + 0.5
		
		local availableCommands = {}
		for cmdName, cmdData in pairs(ba.cmd.GetTable()) do
			if cmdName == cmdData:GetName() then 
				local canUse = false
				if ba.cmd.CanUse then
					canUse = ba.cmd.CanUse(pl, cmdName)
				else
					canUse = pl:HasFlag(cmdData:GetFlag()) 
				end
				
				if canUse then 
					availableCommands[#availableCommands + 1] = cmdName 
				end
			end
		end
		
		net.Start('ba.HelpAvailable')
			net.WriteTable(availableCommands)
		net.Send(pl)
	end)
end

if CLIENT then
	net.Receive('ba.HelpAvailable', function()
		local availableSet = {}
		for _, cmdName in ipairs(net.ReadTable()) do
			availableSet[cmdName] = true
		end
		
		ba.HelpAvailable = availableSet
		
		if IsValid(ba.HelpPanel) then
			ba.HelpPanel.CommandList:RefreshCommands(ba.HelpPanel.SearchBar:GetValue())
		end
	end)
end

ba.cmd.Create('Help')
:RunOnClient(function()
	local frame = ui.Create('ui_frame', function(self)
		self:SetSize(600, ScrH() * 0.5)
		self:SetTitle('Справка по командам')
		self:Center()
		self:MakePopup()
	end)
	
	ui.Create('ba_help_panel', function(self, parent)
		self:DockToFrame() 
	end, frame)
end)
:SetHelp('Показывает полезную информацию о доступных командах')