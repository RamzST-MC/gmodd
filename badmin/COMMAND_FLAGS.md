# Флаги команд badmin

У **каждой команды свой уникальный флаг** `cmd_<имя команды>` (маленькими буквами, без пробелов): команд **83**, флагов **83**, повторов нет.
У **каждого ранга свой полный самостоятельный список команд** `cmds_<ранг>` в `lua/ba/core/ranks/setup_sh.lua` (без наследования от других рангов), и наборы всех рангов разные. Кроме того, у каждого ранга есть собственный флаг `rank_<ранг>`. Root имеет доступ ко всему сам по себе.

## Ранги (по возрастанию иммунитета)

Колонка «Новых» показывает, сколько команд у ранга больше, чем у ранга ниже (в коде списки независимые). Права из исходного архива сохранены; единственное добавление — 5 команд тикетов, они отмечены ★ (см. ниже).

| Ранг | Иммунитет | Свой флаг | Команд всего | Новых к рангу ниже |
|---|---|---|---|---|
| User | 0 | `rank_user` | 7 | +7 |
| VIP | 1000 | `rank_vip` | 8 | +1 |
| dmoderator | 2000 | `rank_dmoderator` | 31 | +23 |
| dadmin | 3000 | `rank_dadmin` | 38 | +7 |
| sadmind | 4000 | `rank_sadmind` | 39 | +1 |
| sponsor | 4500 | `rank_sponsor` | 47 | +8 |
| helper | 5000 | `rank_helper` | 49 | +2 |
| moderator | 5500 | `rank_moderator` | 50 | +1 |
| admin | 6000 | `rank_admin` | 51 | +1 |
| stadmin | 7000 | `rank_stadmin` | 52 | +1 |
| Operator | 13000 | `rank_operator` | 55 | +3 |
| Sudo Root | 14000 | `rank_sudoroot` | 56 | +1 |
| Super Admin | 15000 | `rank_superadmin` | 57 | +1 |
| Root | 16000 | `rank_root` | все | — |

## Все команды

«Было» — старый одно-буквенный флаг из исходного архива (до замены букв). «Доступ» — минимальный ранг, с которого команда доступна (всем рангам выше она тоже выдана). ★ — выдано дополнительно.

| Команда | Новый флаг | Было | Доступ | Где определена |
|---|---|---|---|---|
| Help | `cmd_help` | `u` (по умолч.) | User и выше | плагин · plugins/core.lua |
| Menu | `cmd_menu` | `u` (по умолч.) | User и выше | ядро · core/ui/main_sh.lua |
| PlayerPunishments ⚠ перекрыта | `cmd_playerpunishments_logs` | `u` | User и выше | ядро · core/logging/logs_sh.lua |
| superignite | `cmd_superignite` | `u` | User и выше | плагин · plugins/abuse.lua |
| toprating | `cmd_toprating` | `u` (по умолч.) | User и выше | модуль · modules/reports/workspace_sh.lua |
| View Staff | `cmd_viewstaff` | `u` (по умолч.) | User и выше | плагин · plugins/viewstaff.lua |
| Info | `cmd_info` | `v` | VIP и выше | плагин · plugins/core.lua |
| AdminMode | `cmd_adminmode` | `M` | dmoderator и выше | плагин · plugins/core.lua |
| Ban | `cmd_ban` | `M` | dmoderator и выше | плагин · plugins/punishment.lua |
| Deny Team Vote | `cmd_denyteamvote` | `M` | dmoderator и выше | модуль · modules/darkrp/commands_sh.lua |
| Deny Vote | `cmd_denyvote` | `M` | dmoderator и выше | модуль · modules/darkrp/commands_sh.lua |
| Freeze | `cmd_freeze` | `M` | dmoderator и выше | плагин · plugins/movement.lua |
| Goto | `cmd_goto` | `M` | dmoderator и выше | плагин · plugins/movement.lua |
| Kick | `cmd_kick` | `M` | dmoderator и выше | плагин · plugins/punishment.lua |
| Logs | `cmd_logs` | `M` | dmoderator и выше | ядро · core/logging/logs_sh.lua |
| MuteChat | `cmd_mutechat` | `M` | dmoderator и выше | плагин · plugins/managment.lua |
| MuteVoice | `cmd_mutevoice` | `M` | dmoderator и выше | плагин · plugins/managment.lua |
| PlayerEvents | `cmd_playerevents` | `M` | dmoderator и выше | ядро · core/logging/logs_sh.lua |
| playerpunishments | `cmd_playerpunishments` | `M` | dmoderator и выше | плагин · plugins/punishment_menu.lua |
| Return | `cmd_return` | `M` | dmoderator и выше | плагин · plugins/movement.lua |
| Sit | `cmd_sit` | `M` | dmoderator и выше | плагин · plugins/movement.lua |
| Spawn | `cmd_spawn` | `M` | dmoderator и выше | плагин · plugins/movement.lua |
| Tele | `cmd_tele` | `M` | dmoderator и выше | плагин · plugins/movement.lua |
| UnFreeze | `cmd_unfreeze` | `M` | dmoderator и выше | плагин · plugins/movement.lua |
| UnMute | `cmd_unmute` | `M` | dmoderator и выше | плагин · plugins/managment.lua |
| UnMuteChat | `cmd_unmutechat` | `M` | dmoderator и выше | плагин · plugins/managment.lua |
| UnMuteVoice | `cmd_unmutevoice` | `M` | dmoderator и выше | плагин · plugins/managment.lua |
| Unown | `cmd_unown` | `M` | dmoderator и выше | модуль · modules/darkrp/commands_sh.lua |
| UnRank | `cmd_unrank` | `p` | dmoderator и выше | плагин · plugins/curator_promote.lua |
| Freeze Props | `cmd_freezeprops` | `A` | dadmin и выше | модуль · modules/darkrp/commands_sh.lua |
| SetGroup | `cmd_setgroup` | `a` | dadmin и выше | плагин · plugins/core.lua |
| Setjob | `cmd_setjob` | `A` | dadmin и выше | модуль · modules/darkrp/commands_sh.lua |
| Spectate | `cmd_spectate` | `A` | dadmin и выше | плагин · plugins/managment.lua |
| Unarrest | `cmd_unarrest` | `A` | dadmin и выше | модуль · modules/darkrp/commands_sh.lua |
| Unwant | `cmd_unwant` | `A` | dadmin и выше | модуль · modules/darkrp/commands_sh.lua |
| UnWarrant | `cmd_unwarrant` | `A` | dadmin и выше | модуль · modules/darkrp/commands_sh.lua |
| Report | `cmd_report` | `r` | sadmind и выше ★ | плагин · plugins/adminchat.lua |
| massignitekill | `cmd_massignitekill` | `k` | sponsor и выше | плагин · plugins/abuse.lua |
| Promote | `cmd_promote` | `q` | sponsor и выше | плагин · plugins/curator_promote.lua |
| Set Armor | `cmd_setarmor` | `S` | sponsor и выше | модуль · modules/darkrp/commands_sh.lua |
| Set Health | `cmd_sethealth` | `S` | sponsor и выше | модуль · modules/darkrp/commands_sh.lua |
| Set Hunger | `cmd_sethunger` | `S` | sponsor и выше | модуль · modules/darkrp/commands_sh.lua |
| Slay | `cmd_slay` | `s` | sponsor и выше | плагин · plugins/abuse.lua |
| tiho | `cmd_tiho` | `l` | sponsor и выше | плагин · plugins/core.lua |
| Unban | `cmd_unban` | `l` | sponsor и выше | плагин · plugins/punishment.lua |
| Cloak | `cmd_cloak` | `h` | helper и выше | плагин · plugins/util.lua |
| event | `cmd_event` | `h` | helper и выше | модуль · modules/events/event_sh.lua |
| Cancel Report | `cmd_cancelreport` | `x` | moderator и выше ★ | плагин · plugins/adminchat.lua |
| Screengrab | `cmd_screengrab` | `o` | admin и выше | плагин · plugins/sg.lua |
| Treq | `cmd_treq` | `t` | stadmin и выше ★ | плагин · plugins/adminchat.lua |
| BlackList | `cmd_blacklist` | `w` | Operator и выше | плагин · plugins/blacklist.lua |
| God | `cmd_god` | `w` | Operator и выше | плагин · plugins/util.lua |
| View Rating Logs | `cmd_viewratinglogs` | `w` | Operator и выше | модуль · modules/reports/workspace_sh.lua |
| Creq | `cmd_creq` | `c` | Sudo Root и выше ★ | плагин · plugins/adminchat.lua |
| Rreq | `cmd_rreq` | `j` | Super Admin и выше ★ | плагин · plugins/adminchat.lua |
| Add Credits | `cmd_addcredits` | `*` | только Root | модуль · modules/darkrp/commands_sh.lua |
| Alts | `cmd_alts` | `i` | только Root | плагин · plugins/multiaccount.lua |
| AltWhitelist | `cmd_altwhitelist` | `t` | только Root | плагин · plugins/multiaccount.lua |
| BanAlts | `cmd_banalts` | `y` | только Root | плагин · plugins/multiaccount.lua |
| BlackListMenu | `cmd_blacklistmenu` | `z` | только Root | плагин · plugins/blacklist.lua |
| Bots | `cmd_bots` | `*` | только Root | плагин · plugins/util.lua |
| clearchat | `cmd_clearchat` | `*` | только Root | модуль · modules/chatbox/init_sh.lua |
| FS | `cmd_fs` | `T` | только Root | плагин · plugins/fs.lua |
| Go | `cmd_go` | `y` | только Root | модуль · modules/darkrp/commands_sh.lua |
| ignite | `cmd_ignite` | `i` | только Root | плагин · plugins/abuse.lua |
| KickBots | `cmd_kickbots` | `*` | только Root | плагин · plugins/util.lua |
| lookup | `cmd_lookup` | `c` | только Root | плагин · plugins/util.lua |
| Mute | `cmd_mute` | `*` | dmoderator и выше (мут чата и голоса сразу) | плагин · plugins/managment.lua |
| Perma | `cmd_perma` | `*` | только Root | плагин · plugins/punishment.lua |
| punishhistory | `cmd_punishhistory` | `ac` | только Root | плагин · plugins/punishment_menu.lua |
| punishhistory_type | `cmd_punishhistory_type` | `ac` | только Root | плагин · plugins/punishment_menu.lua |
| Set Scale | `cmd_setscale` | `*` | только Root | плагин · plugins/util.lua |
| SetAdminRoom | `cmd_setadminroom` | `*` | только Root | плагин · plugins/movement.lua |
| SetModel | `cmd_setmodel` | `b` | только Root | плагин · plugins/core.lua |
| SetMoTD | `cmd_setmotd` | `''` (пусто) | только Root | плагин · plugins/motd.lua.lua |
| SetSMoTD | `cmd_setsmotd` | `''` (пусто) | только Root | плагин · plugins/motd.lua.lua |
| Start Event | `cmd_startevent` | `*` | только Root | модуль · modules/darkrp/commands_sh.lua |
| Strip | `cmd_strip` | `*` | только Root | плагин · plugins/util.lua |
| StripLook | `cmd_striplook` | `*` | только Root | плагин · plugins/util.lua |
| TBlackList | `cmd_tblacklist` | `y` | только Root | плагин · plugins/blacklist.lua |
| TellAll | `cmd_tellall` | `*` | только Root | плагин · plugins/tellall.lua |
| UnBlackList | `cmd_unblacklist` | `e` | только Root | плагин · plugins/blacklist.lua |
| zatichka | `cmd_zatichka` | `*` | только Root | плагин · plugins/managment.lua |

## Выдано дополнительно ★

Чтобы наборы рангов с одинаковыми правами перестали совпадать, пяти старшим рангам выдано по одной безобидной команде тикетов, которая раньше была только у Root. Остальные права не менялись, никто ничего не потерял.

| Команда | Флаг | С какого ранга | Было |
|---|---|---|---|
| Report | `cmd_report` | sadmind и выше | только Root |
| Cancel Report | `cmd_cancelreport` | moderator и выше | только Root |
| Treq | `cmd_treq` | stadmin и выше | только Root |
| Creq | `cmd_creq` | Sudo Root и выше | только Root |
| Rreq | `cmd_rreq` | Super Admin и выше | только Root |

Чтобы убрать выдачу — удалите строки с комментарием «добавлено» в списках рангов в `setup_sh.lua`.

## Только для Root (27)

Этим командам не выдан доступ ни одному рангу, кроме Root (в исходном архиве их флаги ни у кого не были выданы).

`cmd_clearchat`, `cmd_go`, `cmd_addcredits`, `cmd_startevent`, `cmd_ignite`, `cmd_tblacklist`, `cmd_unblacklist`, `cmd_blacklistmenu`, `cmd_setmodel`, `cmd_fs`, `cmd_zatichka`, `cmd_setmotd`, `cmd_setsmotd`, `cmd_setadminroom`, `cmd_alts`, `cmd_banalts`, `cmd_altwhitelist`, `cmd_perma`, `cmd_punishhistory`, `cmd_punishhistory_type`, `cmd_tellall`, `cmd_lookup`, `cmd_strip`, `cmd_bots`, `cmd_kickbots`, `cmd_striplook`, `cmd_setscale`

## Как выдать или забрать команду

В `setup_sh.lua` найдите список нужного ранга и добавьте или удалите флаг. Списки независимые: чтобы команда была и у рангов выше, добавьте её и в их списки.

```lua
local cmds_helper = {
	'cmd_event', 'cmd_cloak',
	'cmd_mute',   -- выдали Mute рангу helper (остальным рангам добавляйте отдельно)
	-- ... остальные команды
}
```

Отдельному рангу, минуя списки: `ba.ranks.Get('helper'):AddFlags({'cmd_mute'})`.

## На что обратить внимание

- **`playerpunishments` определена дважды** (`core/logging/logs_sh.lua` и `plugins/punishment_menu.lua`). Работает та, что грузится позже, то есть из плагина. Версия из логов перекрыта и получила флаг `cmd_playerpunishments_logs`.
- **`punishhistory` и `punishhistory_type`** в исходнике имели двухбуквенный флаг `ac`, его нельзя было выдать рангу, поэтому они доступны только Root.
- **`superignite`, `menu`, `help`, `viewstaff`, `toprating`** доступны всем, как и раньше.
- **Старые буквенные флаги** остались у рангов только для проверок не-команд (`HasAccess('...')` в `punishment.lua`, `viewstaff.lua`, `movement.lua`, DarkRP): `u`, `i`, `l`, `f`.

## Добавлено позже

- `cmd_discord` — команда `!discord` (код привязки Discord). Добавлена в списки **всех** рангов в `setup_sh.lua`.
- `cmd_mute` — теперь реально работающая команда `Mute` (мут чата и голоса сразу). Выдана всем рангам, у которых уже были и `cmd_mutechat`, и `cmd_mutevoice` (dmoderator и выше).
- Команды `UnMute`, `UnMuteChat`, `UnMuteVoice` принимают необязательную причину: `!unmutechat Вася ошибка`.
