-------------------------------------------------
-- Mute
-------------------------------------------------
term.Add('AdminMutedPlayer', '# дал мут # на #. Причина: #')
term.Add('AdminMutedYou', '# дал вам мут на #. Причина: #')
term.Add('AdminUnmutedYou', '# с вас был снят мут. Причина: #')
term.Add('AdminUnmutedPlayer', '# снял мут с #. Причина: #')
term.Add('YouAreUnmuted', 'С вас сняли мут.')
term.Add('PlayerAlreadyMuted', '# на нем уже есть мут!')
term.Add('PlayerNotMuted', '# не имеет мута!')

-- Mute: сразу мут чата И голоса (если что-то из этого уже замучено - добавится недостающее)
ba.cmd.Create('Mute', function(pl, args)
	local target = args.target
	local muteChat, muteVoice = (not target:IsChatMuted()), (not target:IsVoiceMuted())

	if (not muteChat) and (not muteVoice) then
		return ba.notify_err(pl, term.Get('PlayerAlreadyMuted'), target)
	end

	if muteChat then
		target:ChatMute(args.time, function()
			ba.notify(target, term.Get('YouAreUnmutedChat'))
		end)
		hook.Call('BA_PlayerChatMuted', nil, pl, target, args.raw.time, args.reason)
	end
	if muteVoice then
		target:VoiceMute(args.time, function()
			ba.notify(target, term.Get('YouAreUnmutedVoice'))
		end)
		hook.Call('BA_PlayerVoiceMuted', nil, pl, target, args.raw.time, args.reason)
	end

	if muteChat and muteVoice then
		ba.notify(target, term.Get('AdminMutedYou'), pl, args.raw.time, args.reason)
		return ba.notify_staff(term.Get('AdminMutedPlayer'), pl, target, args.raw.time, args.reason)
	elseif muteChat then
		ba.notify(target, term.Get('AdminMutedYouChat'), pl, args.raw.time, args.reason)
		return ba.notify_staff(term.Get('AdminMutedPlayerChat'), pl, target, args.raw.time, args.reason)
	end
	ba.notify(target, term.Get('AdminMutedYouVoice'), pl, args.raw.time, args.reason)
	return ba.notify_staff(term.Get('AdminMutedPlayerVoice'), pl, target, args.raw.time, args.reason)
end)
:AddParam('player_entity', 'target')
:AddParam('time', 'time')
:AddParam('string', 'reason')
:SetFlag 'cmd_mute'
:SetHelp 'Замутить чат и голос'

ba.cmd.Create('UnMute', function(pl, args)
	if (args.target:IsChatMuted() or args.target:IsVoiceMuted()) then
		local wasChat, wasVoice = args.target:IsChatMuted(), args.target:IsVoiceMuted()
		local reason = args.reason or 'не указана'
		args.target:UnChatMute()
		args.target:UnVoiceMute()
		if wasChat then hook.Call('BA_PlayerChatUnmuted', nil, pl, args.target, args.reason) end
		if wasVoice then hook.Call('BA_PlayerVoiceUnmuted', nil, pl, args.target, args.reason) end
		ba.notify(args.target, term.Get('AdminUnmutedYou'), pl, reason)
		return ba.notify_staff(term.Get('AdminUnmutedPlayer'), pl, args.target, reason)
	end
	return ba.notify_err(pl, term.Get('PlayerNotMuted'), args.target)
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'reason', 'optional')
:SetFlag 'cmd_unmute'
:SetHelp 'Размутить чат/голос'

-------------------------------------------------
-- Mute Chat
-------------------------------------------------
term.Add('AdminUnmutedPlayerChat', '# снял мут чата с #. Причина: #')
term.Add('AdminUnmutedYouChat', '# снял с вас мут чата. Причина: #')
term.Add('YouAreUnmutedChat', 'С вас сняли мут чата.')
term.Add('AdminMutedPlayerChat', '# дал мут чата # на # по причине #.')
term.Add('AdminMutedYouChat', '# дал вам мут чата на # по причине #.')

ba.cmd.Create('MuteChat', function(pl, args)
	if (not args.target:IsChatMuted()) then
		args.target:ChatMute(args.time, function()
			ba.notify(args.target, term.Get('YouAreUnmutedChat'))
		end)

		ba.notify(args.target, term.Get('AdminMutedYouChat'), pl, args.raw.time, args.reason)
		hook.Call('BA_PlayerChatMuted', nil, pl, args.target, args.raw.time, args.reason)
		return ba.notify_staff(term.Get('AdminMutedPlayerChat'), pl, args.target, args.raw.time, args.reason)
	end
	return ba.notify_err(pl, term.Get('PlayerAlreadyMuted'), args.target)
end)
:AddParam('player_entity', 'target')
:AddParam('time', 'time')
:AddParam('string', 'reason')
:SetFlag 'cmd_mutechat'
:SetHelp 'Замутить чат'

ba.cmd.Create('UnMuteChat', function(pl, args)
	if args.target:IsChatMuted() and not CustomCheck then
		local reason = args.reason or 'не указана'
		args.target:UnChatMute()
		hook.Call('BA_PlayerChatUnmuted', nil, pl, args.target, args.reason)
		ba.notify(args.target, term.Get('AdminUnmutedYouChat'), pl, reason)
		return ba.notify_staff(term.Get('AdminUnmutedPlayerChat'), pl, args.target, reason)
	end
	return ba.notify_err(pl, term.Get('PlayerNotMuted'), args.target)
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'reason', 'optional')
:SetFlag 'cmd_unmutechat'
:SetHelp 'Размутить чат'

-------------------------------------------------
-- Mute Voice
-------------------------------------------------
term.Add('AdminUnmutedPlayerVoice', '# снял мут голосового чата с #. Причина: #')
term.Add('AdminUnmutedYouVoice', '# снял с вас мут голосового чата. Причина: #')
term.Add('YouAreUnmutedVoice', 'С вас сняли мут голосового чата.')
term.Add('AdminMutedPlayerVoice', '# дал мут голосового чата # на # по причине #.')
term.Add('AdminMutedYouVoice', '# дал вам мут голосового чата на # по причине #.')

ba.cmd.Create('MuteVoice', function(pl, args)
	if (not args.target:IsVoiceMuted()) then
		args.target:VoiceMute(args.time, function()
			ba.notify(args.target, term.Get('YouAreUnmutedVoice'))
		end)
		ba.notify(args.target, term.Get('AdminMutedYouVoice'), pl, args.raw.time, args.reason)
		hook.Call('BA_PlayerVoiceMuted', nil, pl, args.target, args.raw.time, args.reason)
		return ba.notify_staff(term.Get('AdminMutedPlayerVoice'), pl, args.target, args.raw.time, args.reason)
	end
	return ba.notify_err(pl, term.Get('PlayerAlreadyMuted'), args.target)
end)
:AddParam('player_entity', 'target')
:AddParam('time', 'time')
:AddParam('string', 'reason')
:SetFlag 'cmd_mutevoice'
:SetHelp 'Замутить голосовой'

ba.cmd.Create('UnMuteVoice', function(pl, args)
	if args.target:IsVoiceMuted() then
		local reason = args.reason or 'не указана'
		args.target:UnVoiceMute()
		hook.Call('BA_PlayerVoiceUnmuted', nil, pl, args.target, args.reason)
		ba.notify(args.target, term.Get('AdminUnmutedYouVoice'), pl, reason)
		return ba.notify_staff(term.Get('AdminUnmutedPlayerVoice'), pl, args.target, reason)
	end
	return ba.notify_err(pl, term.Get('PlayerNotMuted'), args.target)
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'reason', 'optional')
:SetFlag 'cmd_unmutevoice'
:SetHelp 'Размутить голосовой'

ba.cmd.Create('zatichka', function(pl, args)
	local daun = pl:GetEyeTrace().Entity
	if !IsValid(daun) or not daun:IsPlayer() then return end
	daun:VoiceMute('1mi')
	ba.notify(daun, 'Вы были замучены на 1 минуту затычкой')
end)
:SetFlag 'cmd_zatichka'
:SetHelp 'Замутить голосовой'

-------------------------------------------------
-- Spectate
-------------------------------------------------
term.Add('AdminIsSpectating', '# в настоящее время наблюдает за кем-то!')
term.Add('SpectateTargInvalid', 'Необходимо выбрать действительную цель!')

local specPlayers = {}
local handleSpectate;

ba.cmd.Create('Spectate', function(pl, args)
	if (not pl:Alive()) then
		pl:Spawn()
	end

	if pl:InVehicle() then
		pl:ExitVehicle()
	end

	if pl == args.target then return end

	if (args.target ~= nil) and args.target:GetBVar('Spectating') then
		ba.notify_err(pl, term.Get('AdminIsSpectating'), args.target)
	elseif (args.target ~= nil) then
		if (!pl:GetBVar('Spectating')) then
			pl:SetBVar('PreSpectatePos', pl:GetPos())
			local preSpecWeapons = {}

			for _, wep in ipairs(pl:GetWeapons()) do
				preSpecWeapons[#preSpecWeapons + 1] = wep:GetClass()
			end
			pl:SetBVar('PreSpectateWeapons', preSpecWeapons)

			pl:StripWeapons()
			pl:Flashlight(false)
			pl:Spectate(OBS_MODE_IN_EYE)
			
			pl:SetBVar('Spectating', true)
			pl:SetNetVar('Spectating', true)
			
			specPlayers[#specPlayers + 1] = {pl = pl, targ = args.target}
		else
			local patchedtable = false
			for k, v in ipairs(specPlayers) do
				if (v.pl == pl) then
					v.targ = args.target
					patchedtable = true
					break
				end
			end
			
			if (!patchedtable) then
				ErrorNoHalt("Couldn't find the admin's spectate table. This SHOULD NOT HAPPEN.")
				ba.notify_err(pl, "Случилось что-то необычное. Попробуй еще раз.")
				pl:SetBVar('Spectating', nil)
				return
			end
		end
		
		pl:SpectateEntity(args.target)
	elseif pl:GetBVar('Spectating') then
		pl:SetBVar('Spectating', nil)
	else
		ba.notify_err(pl, term.Get('SpectateTargInvalid'))
	end
end)
:AddParam('player_entity', 'target', 'optional')
:SetFlag('cmd_spectate')
:SetHelp('Следить')
:AddAlias('spec')

hook.Add('PlayerDeath', 'UnSpectateAdmin', function(pl)
	if pl:GetBVar('Spectating') then
		pl:SetBVar('Spectating', nil)
	end
end)

if (CLIENT) then
	hook.Add('HUDShouldDraw', 'ba.HUDShouldDraw', function(name, pl)
		if (name == 'PlayerDisplay') and IsValid(pl) and pl:GetNetVar('Spectating') then return false end -- Use this for your gamemode or whatever.
	end)
else
	handleSpectate = function()
		for i=#specPlayers, 1, -1 do
			local v = specPlayers[i]
			if not v.pl:IsValid() or not v.targ:IsValid() or not v.pl:GetBVar('Spectating') then
				table.remove(specPlayers, i)
				if not v.pl:IsValid() then return end

				local pos = util.FindEmptyPos(v.pl:GetBVar('PreSpectatePos'))
				
				v.pl:SetNetVar('Spectating', nil)
				v.pl:SetBVar('Spectating', nil)
				v.pl:UnSpectate()
				v.pl:Spawn()
				v.pl:SetPos(pos)

				for _, wep in ipairs(v.pl:GetBVar('PreSpectateWeps') or {}) do
					v.pl:Give(wep)
				end
				continue
			end
			v.pl:SetPos(v.targ:EyePos())
		end
	end
	hook.Add('Think', 'ba.HandleSpectate', handleSpectate)
	hook.Add("canChangeJob","ba.Spectate", function( ply )
		if ply:GetBVar('Spectating') then
			return false
		end
	end)
end

nw.Register 'Spectating'
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetPlayer()