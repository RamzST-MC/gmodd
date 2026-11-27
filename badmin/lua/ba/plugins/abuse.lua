-- Локализация
term.Add('AbusePlayerNotAlive', '# мертв!')
term.Add('AbuseAdminSlainPlayer', '# убил #.')

-- ==========================================
-- Команда: Slay (Убить с эффектом взрыва)
-- ==========================================
ba.cmd.Create('Slay', function(pl, args)
	if not args.target:Alive() then
		ba.notify_err(pl, term.Get('AbusePlayerNotAlive'), args.target)
		return
	end

	args.target:SetVelocity(Vector(0, 0, 2048))

	timer.Simple(0.2, function()	
		-- Проверка на случай, если игрок выйдет из игры за эти 0.2 сек
		if not IsValid(args.target) then return end

		local effect = EffectData()
		effect:SetOrigin(args.target:GetPos())
		effect:SetMagnitude(512)
		effect:SetScale(128)
		util.Effect('Explosion', effect)
		
		args.target:Kill()
	end)

	ba.notify_staff(term.Get('AbuseAdminSlainPlayer'), pl, args.target)
end)
:AddParam('player_entity', 'target')
:SetFlag('cmd_slay')
:SetHelp('Убить')

-- ==========================================
-- Команда: ignite (Поджечь)
-- ==========================================
ba.cmd.Create('ignite', function(pl, args)
	if IsValid(args.target) and args.target:Alive() then
		args.target:Extinguish()
		-- time передается как строка, поэтому используем tonumber
		args.target:Ignite(tonumber(args.time) or 5) 
	end
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'time')
:SetFlag('cmd_ignite')
:SetHelp('Поджечь')

-- ==========================================
-- Команда: superignite (Поджечь с убийством)
-- ==========================================
ba.cmd.Create('superignite', function(pl, args)
	if IsValid(args.target) and args.target:Alive() then
		args.target:Ignite(4)
		
		timer.Simple(3, function()
			if IsValid(args.target) and args.target:Alive() then
				args.target:Kill()
			end
		end)
	end
end)
:AddParam('player_entity', 'target')
:SetFlag('cmd_superignite')
:SetHelp('Поджечь (с убийством)')

-- ==========================================
-- Команда: massignitekill (Поджечь всех)
-- ==========================================
ba.cmd.Create('massignitekill', function(pl, args)
	for _, p in ipairs(player.GetAll()) do
		-- player.GetAll() и так возвращает только игроков, проверка IsPlayer() лишняя
		if p:Alive() then
			p:Ignite(4)
			
			timer.Simple(3, function()
				if IsValid(p) and p:Alive() then
					p:Kill()
				end
			end)
		end
	end
end)
:SetFlag('cmd_massignitekill')
:SetHelp('Поджечь всех')