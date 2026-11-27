-- ============================================================
--  Discord: привязка игрового аккаунта к Discord (общий файл)
--  В игре:   !discord   -> выдаёт код (действует 10 минут)
--  В Discord: отправьте этот код боту в личные сообщения (или в канал привязки)
--  Дальше бот сам выдаёт роль по рангу и ставит ник из игры.
--  Серверная часть (события банов/киков/мутов) - discord_sv.lua
-- ============================================================
term.Add('DiscordLinkCode', 'Ваш код привязки Discord: # (действует 10 минут). Отправьте его боту в личные сообщения (или в канал привязки) в Discord.')
term.Add('DiscordLinkWait', 'Подождите несколько секунд перед новым кодом.')

ba.cmd.Create('Discord', function(pl, args)
	if (not isplayer(pl)) or (not ba.discord) then return end

	if ((pl._discordCodeTime or 0) + 10) > CurTime() then
		return ba.notify_err(pl, term.Get('DiscordLinkWait'))
	end
	pl._discordCodeTime = CurTime()

	ba.discord.CreateLinkCode(pl, function(code)
		if IsValid(pl) then
			ba.notify(pl, term.Get('DiscordLinkCode'), code)
		end
	end)
end)
:SetHelp 'Привязать Discord (получить код)'
