-- ==========================================
-- Система повышения и понижения (Кураторы)
-- ==========================================

-- Список рангов, которые могут выдавать/снимать кураторы
local CURATOR_GRANT = {
	['curator']    = { 'probation', 'helper', 'naboradmin' },
	['subcurator'] = { 'probation', 'helper', 'naboradmin' },
}

-- ==========================================
-- Вспомогательные функции
-- ==========================================

-- Получение списка разрешенных рангов для игрока
local function getAllowedRanks(pl)
	if not isplayer(pl) then return nil end
	
	local currentRank = pl:GetRankTable()
	return currentRank and CURATOR_GRANT[currentRank:GetName()]
end

-- Получение текущего ранга цели (онлайн или оффлайн)
local function getCurrentRank(target)
	if isplayer(target) then
		return target:GetRankTable()
	end
	
	local rankId = ba.data.GetRank(ba.InfoTo64(target))
	return ba.ranks.Get(tonumber(rankId) or rankId)
end

-- Локализация
term.Add('UnRank', '# снял ранг # у #. Причина: #')

-- Универсальная функция смены ранга с перезагрузкой спавн-меню
local function applyRankChange(pl, target, rankName, notifyCallback)
	local callback = notifyCallback or function()
		ba.notify_all(term.Get('SetRank'), pl, target, rankName, '', '')
	end
	
	ba.data.SetRank(target, rankName, rankName, 0, callback)
	
	if IsValid(target) then
		target:ConCommand('spawnmenu_reload')
	end
end

-- ==========================================
-- Команда: Promote (Повышение)
-- ==========================================
ba.cmd.Create('Promote', function(pl, args)
	if not isplayer(pl) then return end
	
	local allowedRanks = getAllowedRanks(pl)
	if not allowedRanks then
		return ba.notify_err(pl, 'Эта команда доступна только кураторам!')
	end
	
	local targetRank = ba.ranks.Get(args.rank)
	if not targetRank or not table.HasValue(allowedRanks, targetRank:GetName()) then
		local allowedList = table.concat(allowedRanks, ', ')
		return ba.notify_err(pl, 'Вы можете выдавать только группы: ' .. allowedList)
	end
	
	local currentRank = getCurrentRank(args.target)
	if currentRank and currentRank:GetImmunity() >= targetRank:GetImmunity() then
		return ba.notify_err(pl, 'Это не повышение: у игрока уже группа ' .. currentRank:GetNiceName() .. ' или выше!')
	end
	
	applyRankChange(pl, args.target, targetRank:GetName())
end)
:AddParam('player_steamid', 'target')
:AddParam('rank', 'rank')
:SetFlag('cmd_promote')
:SetHelp('Куратор: повысить игрока до разрешённой группы. Пример: /promote (ник) (группа)')
:SetIcon('icon16/user_add.png')

-- ==========================================
-- Команда: UnRank (Понижение / Снятие ранга)
-- ==========================================
ba.cmd.Create('UnRank', function(pl, args)
	if not isplayer(pl) then return end
	
	local allowedRanks = getAllowedRanks(pl)
	if not allowedRanks then
		return ba.notify_err(pl, 'Эта команда доступна только кураторам!')
	end
	
	local currentRank = getCurrentRank(args.target)
	if not currentRank or currentRank:GetName() == 'user' then
		return ba.notify_err(pl, 'У игрока нет ранга, который можно снять!')
	end
	
	if not table.HasValue(allowedRanks, currentRank:GetName()) then
		local allowedList = table.concat(allowedRanks, ', ')
		return ba.notify_err(pl, 'Вы можете снимать только группы: ' .. allowedList)
	end
	
	local reason = string.Trim(args.reason or '')
	if reason == '' then
		return ba.notify_err(pl, 'Укажите причину снятия ранга!')
	end
	
	local previousRankName = currentRank:GetNiceName()
	
	applyRankChange(pl, args.target, 'user', function()
		ba.notify_all(term.Get('UnRank'), pl, previousRankName, args.target, reason)
	end)
end)
:AddParam('player_steamid', 'target')
:AddParam('string', 'reason')
:SetFlag('cmd_unrank')
:SetHelp('Куратор: снять разрешённую группу (игрок станет user). Пример: /unrank (ник) (причина)')
:SetIcon('icon16/user_delete.png')