-- ============================================================
--  Флаги команд: у каждой команды свой уникальный флаг  cmd_<имя команды>.
--  У КАЖДОГО ранга свой полный самостоятельный список cmds_<ранг> (без наследования от другого ранга).
--  Порядок рангов по иммунитету. Наборы всех рангов разные.
--  Полная таблица (команда -> флаг -> кто имеет доступ): addons/badmin/COMMAND_FLAGS.md
--  У каждого ранга есть также свой флаг rank_<имя ранга>, поэтому наборы флагов у всех рангов разные.
--  Root имеет доступ ко всему сам по себе. Команды, не включённые ни в один список, - только для Root.
-- ============================================================
-- User (6)
local cmds_user = {
	'cmd_discord', -- привязка Discord (!discord)
	'cmd_toprating', 'cmd_menu', 'cmd_playerpunishments_logs', 'cmd_superignite',
	'cmd_help', 'cmd_viewstaff',
}

-- VIP (7)
local cmds_vip = {
	'cmd_discord', -- привязка Discord (!discord)
	'cmd_toprating', 'cmd_menu', 'cmd_playerpunishments_logs', 'cmd_superignite',
	'cmd_info', 'cmd_help', 'cmd_viewstaff',
}

-- dmoderator (29)
local cmds_dmoderator = {
	'cmd_mute', -- Mute: мут чата и голоса сразу
	'cmd_discord', -- привязка Discord (!discord)
	'cmd_unown', 'cmd_denyvote', 'cmd_denyteamvote', 'cmd_toprating',
	'cmd_menu', 'cmd_logs', 'cmd_playerevents', 'cmd_playerpunishments_logs',
	'cmd_superignite', 'cmd_info', 'cmd_adminmode', 'cmd_help',
	'cmd_unrank', 'cmd_unmute', 'cmd_mutechat', 'cmd_unmutechat',
	'cmd_mutevoice', 'cmd_unmutevoice', 'cmd_tele', 'cmd_goto',
	'cmd_sit', 'cmd_return', 'cmd_spawn', 'cmd_freeze',
	'cmd_unfreeze', 'cmd_kick', 'cmd_ban', 'cmd_playerpunishments',
	'cmd_viewstaff',
}

-- dadmin (36)
local cmds_dadmin = {
	'cmd_mute', -- Mute: мут чата и голоса сразу
	'cmd_discord', -- привязка Discord (!discord)
	'cmd_unown', 'cmd_setjob', 'cmd_unwant', 'cmd_unarrest',
	'cmd_unwarrant', 'cmd_freezeprops', 'cmd_denyvote', 'cmd_denyteamvote',
	'cmd_toprating', 'cmd_menu', 'cmd_logs', 'cmd_playerevents',
	'cmd_playerpunishments_logs', 'cmd_superignite', 'cmd_info', 'cmd_setgroup',
	'cmd_adminmode', 'cmd_help', 'cmd_unrank', 'cmd_unmute',
	'cmd_mutechat', 'cmd_unmutechat', 'cmd_mutevoice', 'cmd_unmutevoice',
	'cmd_spectate', 'cmd_tele', 'cmd_goto', 'cmd_sit',
	'cmd_return', 'cmd_spawn', 'cmd_freeze', 'cmd_unfreeze',
	'cmd_kick', 'cmd_ban', 'cmd_playerpunishments', 'cmd_viewstaff',
}

-- sadmind (37)
local cmds_sadmind = {
	'cmd_mute', -- Mute: мут чата и голоса сразу
	'cmd_discord', -- привязка Discord (!discord)
	'cmd_unown', 'cmd_setjob', 'cmd_unwant', 'cmd_unarrest',
	'cmd_unwarrant', 'cmd_freezeprops', 'cmd_denyvote', 'cmd_denyteamvote',
	'cmd_toprating', 'cmd_menu', 'cmd_logs', 'cmd_playerevents',
	'cmd_playerpunishments_logs', 'cmd_superignite', 'cmd_info', 'cmd_setgroup',
	'cmd_adminmode', 'cmd_help', 'cmd_unrank', 'cmd_unmute',
	'cmd_mutechat', 'cmd_unmutechat', 'cmd_mutevoice', 'cmd_unmutevoice',
	'cmd_spectate', 'cmd_tele', 'cmd_goto', 'cmd_sit',
	'cmd_return', 'cmd_spawn', 'cmd_freeze', 'cmd_unfreeze',
	'cmd_kick', 'cmd_ban', 'cmd_playerpunishments', 'cmd_viewstaff',
	'cmd_report', -- добавлено, чтобы наборы рангов не совпадали
}

-- sponsor (45)
local cmds_sponsor = {
	'cmd_mute', -- Mute: мут чата и голоса сразу
	'cmd_discord', -- привязка Discord (!discord)
	'cmd_unown', 'cmd_setjob', 'cmd_unwant', 'cmd_unarrest',
	'cmd_unwarrant', 'cmd_freezeprops', 'cmd_denyvote', 'cmd_denyteamvote',
	'cmd_sethealth', 'cmd_setarmor', 'cmd_sethunger', 'cmd_toprating',
	'cmd_menu', 'cmd_logs', 'cmd_playerevents', 'cmd_playerpunishments_logs',
	'cmd_slay', 'cmd_superignite', 'cmd_massignitekill', 'cmd_info',
	'cmd_setgroup', 'cmd_tiho', 'cmd_adminmode', 'cmd_help',
	'cmd_promote', 'cmd_unrank', 'cmd_unmute', 'cmd_mutechat',
	'cmd_unmutechat', 'cmd_mutevoice', 'cmd_unmutevoice', 'cmd_spectate',
	'cmd_tele', 'cmd_goto', 'cmd_sit', 'cmd_return',
	'cmd_spawn', 'cmd_freeze', 'cmd_unfreeze', 'cmd_kick',
	'cmd_ban', 'cmd_unban', 'cmd_playerpunishments', 'cmd_viewstaff',
	'cmd_report', -- добавлено, чтобы наборы рангов не совпадали
}

-- helper (47)
local cmds_helper = {
	'cmd_mute', -- Mute: мут чата и голоса сразу
	'cmd_discord', -- привязка Discord (!discord)
	'cmd_event', 'cmd_unown', 'cmd_setjob', 'cmd_unwant',
	'cmd_unarrest', 'cmd_unwarrant', 'cmd_freezeprops', 'cmd_denyvote',
	'cmd_denyteamvote', 'cmd_sethealth', 'cmd_setarmor', 'cmd_sethunger',
	'cmd_toprating', 'cmd_menu', 'cmd_logs', 'cmd_playerevents',
	'cmd_playerpunishments_logs', 'cmd_slay', 'cmd_superignite', 'cmd_massignitekill',
	'cmd_info', 'cmd_setgroup', 'cmd_tiho', 'cmd_adminmode',
	'cmd_help', 'cmd_promote', 'cmd_unrank', 'cmd_unmute',
	'cmd_mutechat', 'cmd_unmutechat', 'cmd_mutevoice', 'cmd_unmutevoice',
	'cmd_spectate', 'cmd_tele', 'cmd_goto', 'cmd_sit',
	'cmd_return', 'cmd_spawn', 'cmd_freeze', 'cmd_unfreeze',
	'cmd_kick', 'cmd_ban', 'cmd_unban', 'cmd_playerpunishments',
	'cmd_cloak', 'cmd_viewstaff',
	'cmd_report', -- добавлено, чтобы наборы рангов не совпадали
}

-- moderator (48)
local cmds_moderator = {
	'cmd_mute', -- Mute: мут чата и голоса сразу
	'cmd_discord', -- привязка Discord (!discord)
	'cmd_event', 'cmd_unown', 'cmd_setjob', 'cmd_unwant',
	'cmd_unarrest', 'cmd_unwarrant', 'cmd_freezeprops', 'cmd_denyvote',
	'cmd_denyteamvote', 'cmd_sethealth', 'cmd_setarmor', 'cmd_sethunger',
	'cmd_toprating', 'cmd_menu', 'cmd_logs', 'cmd_playerevents',
	'cmd_playerpunishments_logs', 'cmd_slay', 'cmd_superignite', 'cmd_massignitekill',
	'cmd_info', 'cmd_setgroup', 'cmd_tiho', 'cmd_adminmode',
	'cmd_help', 'cmd_promote', 'cmd_unrank', 'cmd_unmute',
	'cmd_mutechat', 'cmd_unmutechat', 'cmd_mutevoice', 'cmd_unmutevoice',
	'cmd_spectate', 'cmd_tele', 'cmd_goto', 'cmd_sit',
	'cmd_return', 'cmd_spawn', 'cmd_freeze', 'cmd_unfreeze',
	'cmd_kick', 'cmd_ban', 'cmd_unban', 'cmd_playerpunishments',
	'cmd_cloak', 'cmd_viewstaff',
	'cmd_report', -- добавлено, чтобы наборы рангов не совпадали
	'cmd_cancelreport', -- добавлено, чтобы наборы рангов не совпадали
}

-- admin (49)
local cmds_admin = {
	'cmd_mute', -- Mute: мут чата и голоса сразу
	'cmd_discord', -- привязка Discord (!discord)
	'cmd_event', 'cmd_unown', 'cmd_setjob', 'cmd_unwant',
	'cmd_unarrest', 'cmd_unwarrant', 'cmd_freezeprops', 'cmd_denyvote',
	'cmd_denyteamvote', 'cmd_sethealth', 'cmd_setarmor', 'cmd_sethunger',
	'cmd_toprating', 'cmd_menu', 'cmd_logs', 'cmd_playerevents',
	'cmd_playerpunishments_logs', 'cmd_slay', 'cmd_superignite', 'cmd_massignitekill',
	'cmd_info', 'cmd_setgroup', 'cmd_tiho', 'cmd_adminmode',
	'cmd_help', 'cmd_promote', 'cmd_unrank', 'cmd_unmute',
	'cmd_mutechat', 'cmd_unmutechat', 'cmd_mutevoice', 'cmd_unmutevoice',
	'cmd_spectate', 'cmd_tele', 'cmd_goto', 'cmd_sit',
	'cmd_return', 'cmd_spawn', 'cmd_freeze', 'cmd_unfreeze',
	'cmd_kick', 'cmd_ban', 'cmd_unban', 'cmd_playerpunishments',
	'cmd_screengrab', 'cmd_cloak', 'cmd_viewstaff',
	'cmd_report', -- добавлено, чтобы наборы рангов не совпадали
	'cmd_cancelreport', -- добавлено, чтобы наборы рангов не совпадали
}

-- stadmin (50)
local cmds_stadmin = {
	'cmd_mute', -- Mute: мут чата и голоса сразу
	'cmd_discord', -- привязка Discord (!discord)
	'cmd_event', 'cmd_unown', 'cmd_setjob', 'cmd_unwant',
	'cmd_unarrest', 'cmd_unwarrant', 'cmd_freezeprops', 'cmd_denyvote',
	'cmd_denyteamvote', 'cmd_sethealth', 'cmd_setarmor', 'cmd_sethunger',
	'cmd_toprating', 'cmd_menu', 'cmd_logs', 'cmd_playerevents',
	'cmd_playerpunishments_logs', 'cmd_slay', 'cmd_superignite', 'cmd_massignitekill',
	'cmd_info', 'cmd_setgroup', 'cmd_tiho', 'cmd_adminmode',
	'cmd_help', 'cmd_promote', 'cmd_unrank', 'cmd_unmute',
	'cmd_mutechat', 'cmd_unmutechat', 'cmd_mutevoice', 'cmd_unmutevoice',
	'cmd_spectate', 'cmd_tele', 'cmd_goto', 'cmd_sit',
	'cmd_return', 'cmd_spawn', 'cmd_freeze', 'cmd_unfreeze',
	'cmd_kick', 'cmd_ban', 'cmd_unban', 'cmd_playerpunishments',
	'cmd_screengrab', 'cmd_cloak', 'cmd_viewstaff',
	'cmd_report', -- добавлено, чтобы наборы рангов не совпадали
	'cmd_treq', -- добавлено, чтобы наборы рангов не совпадали
	'cmd_cancelreport', -- добавлено, чтобы наборы рангов не совпадали
}

-- Operator (53)
local cmds_operator = {
	'cmd_mute', -- Mute: мут чата и голоса сразу
	'cmd_discord', -- привязка Discord (!discord)
	'cmd_event', 'cmd_unown', 'cmd_setjob', 'cmd_unwant',
	'cmd_unarrest', 'cmd_unwarrant', 'cmd_freezeprops', 'cmd_denyvote',
	'cmd_denyteamvote', 'cmd_sethealth', 'cmd_setarmor', 'cmd_sethunger',
	'cmd_toprating', 'cmd_viewratinglogs', 'cmd_menu', 'cmd_logs',
	'cmd_playerevents', 'cmd_playerpunishments_logs', 'cmd_slay', 'cmd_superignite',
	'cmd_massignitekill', 'cmd_blacklist', 'cmd_info', 'cmd_setgroup',
	'cmd_tiho', 'cmd_adminmode', 'cmd_help', 'cmd_promote',
	'cmd_unrank', 'cmd_unmute', 'cmd_mutechat', 'cmd_unmutechat',
	'cmd_mutevoice', 'cmd_unmutevoice', 'cmd_spectate', 'cmd_tele',
	'cmd_goto', 'cmd_sit', 'cmd_return', 'cmd_spawn',
	'cmd_freeze', 'cmd_unfreeze', 'cmd_kick', 'cmd_ban',
	'cmd_unban', 'cmd_playerpunishments', 'cmd_screengrab', 'cmd_cloak',
	'cmd_god', 'cmd_viewstaff',
	'cmd_report', -- добавлено, чтобы наборы рангов не совпадали
	'cmd_treq', -- добавлено, чтобы наборы рангов не совпадали
	'cmd_cancelreport', -- добавлено, чтобы наборы рангов не совпадали
}

-- Sudo Root (54)
local cmds_sudoroot = {
	'cmd_mute', -- Mute: мут чата и голоса сразу
	'cmd_discord', -- привязка Discord (!discord)
	'cmd_event', 'cmd_unown', 'cmd_setjob', 'cmd_unwant',
	'cmd_unarrest', 'cmd_unwarrant', 'cmd_freezeprops', 'cmd_denyvote',
	'cmd_denyteamvote', 'cmd_sethealth', 'cmd_setarmor', 'cmd_sethunger',
	'cmd_toprating', 'cmd_viewratinglogs', 'cmd_menu', 'cmd_logs',
	'cmd_playerevents', 'cmd_playerpunishments_logs', 'cmd_slay', 'cmd_superignite',
	'cmd_massignitekill', 'cmd_blacklist', 'cmd_info', 'cmd_setgroup',
	'cmd_tiho', 'cmd_adminmode', 'cmd_help', 'cmd_promote',
	'cmd_unrank', 'cmd_unmute', 'cmd_mutechat', 'cmd_unmutechat',
	'cmd_mutevoice', 'cmd_unmutevoice', 'cmd_spectate', 'cmd_tele',
	'cmd_goto', 'cmd_sit', 'cmd_return', 'cmd_spawn',
	'cmd_freeze', 'cmd_unfreeze', 'cmd_kick', 'cmd_ban',
	'cmd_unban', 'cmd_playerpunishments', 'cmd_screengrab', 'cmd_cloak',
	'cmd_god', 'cmd_viewstaff',
	'cmd_report', -- добавлено, чтобы наборы рангов не совпадали
	'cmd_treq', -- добавлено, чтобы наборы рангов не совпадали
	'cmd_creq', -- добавлено, чтобы наборы рангов не совпадали
	'cmd_cancelreport', -- добавлено, чтобы наборы рангов не совпадали
}

-- Super Admin (55)
local cmds_superadmin = {
	'cmd_mute', -- Mute: мут чата и голоса сразу
	'cmd_discord', -- привязка Discord (!discord)
	'cmd_event', 'cmd_unown', 'cmd_setjob', 'cmd_unwant',
	'cmd_unarrest', 'cmd_unwarrant', 'cmd_freezeprops', 'cmd_denyvote',
	'cmd_denyteamvote', 'cmd_sethealth', 'cmd_setarmor', 'cmd_sethunger',
	'cmd_toprating', 'cmd_viewratinglogs', 'cmd_menu', 'cmd_logs',
	'cmd_playerevents', 'cmd_playerpunishments_logs', 'cmd_slay', 'cmd_superignite',
	'cmd_massignitekill', 'cmd_blacklist', 'cmd_info', 'cmd_setgroup',
	'cmd_tiho', 'cmd_adminmode', 'cmd_help', 'cmd_promote',
	'cmd_unrank', 'cmd_unmute', 'cmd_mutechat', 'cmd_unmutechat',
	'cmd_mutevoice', 'cmd_unmutevoice', 'cmd_spectate', 'cmd_tele',
	'cmd_goto', 'cmd_sit', 'cmd_return', 'cmd_spawn',
	'cmd_freeze', 'cmd_unfreeze', 'cmd_kick', 'cmd_ban',
	'cmd_unban', 'cmd_playerpunishments', 'cmd_screengrab', 'cmd_cloak',
	'cmd_god', 'cmd_viewstaff',
	'cmd_report', -- добавлено, чтобы наборы рангов не совпадали
	'cmd_treq', -- добавлено, чтобы наборы рангов не совпадали
	'cmd_creq', -- добавлено, чтобы наборы рангов не совпадали
	'cmd_rreq', -- добавлено, чтобы наборы рангов не совпадали
	'cmd_cancelreport', -- добавлено, чтобы наборы рангов не совпадали
}

ba.ranks.Create('Root', 14)
	:AddFlags({'rank_root'}) -- свой уникальный флаг ранга
	:SetImmunity(16000)
	:SetRoot(true)

ba.ranks.Create('Super Admin', 13)
	:AddFlags({'rank_superadmin'}) -- свой уникальный флаг ранга
	:SetImmunity(15000)
	:SetFlags('ulif') -- старые буквенные флаги для проверок не для команд
	:AddFlags(cmds_superadmin)
	:SetSuperAdmin(true)

ba.ranks.Create('Sudo Root', 12)
	:AddFlags({'rank_sudoroot'}) -- свой уникальный флаг ранга
	:SetImmunity(14000)
	:SetFlags('ulif') -- старые буквенные флаги для проверок не для команд
	:AddFlags(cmds_sudoroot)
	:SetSuperAdmin(true)

ba.ranks.Create('Operator', 11)
	:AddFlags({'rank_operator'}) -- свой уникальный флаг ранга
	:SetImmunity(13000)
	:SetFlags('ulif') -- старые буквенные флаги для проверок не для команд
	:AddFlags(cmds_operator)
	:SetSuperAdmin(true)

ba.ranks.Create('sponsor', 10)
	:AddFlags({'rank_sponsor'}) -- свой уникальный флаг ранга
	:SetImmunity(4500)
	:SetFlags('uli') -- старые буквенные флаги для проверок не для команд
	:AddFlags(cmds_sponsor)
	:SetAdmin(true)
	:SetMaxBan( 30 * 86400, "1mo" )

ba.ranks.Create('stadmin', 9)
	:AddFlags({'rank_stadmin'}) -- свой уникальный флаг ранга
	:SetImmunity(7000)
	:SetFlags('uli') -- старые буквенные флаги для проверок не для команд
	:AddFlags(cmds_stadmin)
	:SetAdmin(true)

ba.ranks.Create('admin', 8)
	:AddFlags({'rank_admin'}) -- свой уникальный флаг ранга
	:SetImmunity(6000)
	:SetFlags('uli') -- старые буквенные флаги для проверок не для команд
	:AddFlags(cmds_admin)
	:SetAdmin(true)
	:SetMaxBan( 30 * 86400, "30d" )

ba.ranks.Create('moderator', 7)
	:AddFlags({'rank_moderator'}) -- свой уникальный флаг ранга
	:SetImmunity(5500)
	:SetFlags('uli') -- старые буквенные флаги для проверок не для команд
	:AddFlags(cmds_moderator)
	:SetAdmin(true)
	:SetMaxBan( 7 * 86400, "7d" )
	
ba.ranks.Create('helper', 6)
	:AddFlags({'rank_helper'}) -- свой уникальный флаг ранга
	:SetImmunity(5000)
	:SetFlags('uli') -- старые буквенные флаги для проверок не для команд
	:AddFlags(cmds_helper)
	:SetAdmin(true)
	:SetMaxBan( 30 * 86400, "1mo" )

ba.ranks.Create('sadmind', 5)
	:AddFlags({'rank_sadmind'}) -- свой уникальный флаг ранга
	:SetImmunity(4000)
	:SetFlags('ul') -- старые буквенные флаги для проверок не для команд
	:AddFlags(cmds_sadmind)
	:SetAdmin(true)
	:SetMaxBan( 3 * 86400, "3d" )

ba.ranks.Create('dadmin', 4)
	:AddFlags({'rank_dadmin'}) -- свой уникальный флаг ранга
	:SetImmunity(3000)
	:SetFlags('ul') -- старые буквенные флаги для проверок не для команд
	:AddFlags(cmds_dadmin)
	:SetAdmin(true)
	:SetMaxBan( 1 * 86400, "1d")

ba.ranks.Create('dmoderator', 3)
	:AddFlags({'rank_dmoderator'}) -- свой уникальный флаг ранга
	:SetImmunity(2000)
	:SetFlags('u') -- старые буквенные флаги для проверок не для команд
	:AddFlags(cmds_dmoderator)
	:SetAdmin(true)
	:SetMaxBan( 1 * 3600, "1h" )
	
ba.ranks.Create('VIP', 2)
	:AddFlags({'rank_vip'}) -- свой уникальный флаг ранга
	:SetImmunity(1000)
	:AddFlags(cmds_vip)
	:SetVIP(true)

ba.ranks.Create('User', 1)
	:AddFlags({'rank_user'}) -- свой уникальный флаг ранга
	:SetImmunity(0)
	:AddFlags(cmds_user)