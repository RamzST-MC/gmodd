-- ============================================================
--  dbschema: автоматическое создание таблиц и колонок в MySQL
--  Запускается при старте сервера (см. ba/core/data_sv.lua и gamemodes/darkrp/gamemode/db.lua).
--    * нет таблицы  -> создаётся (CREATE TABLE IF NOT EXISTS)
--    * нет колонки  -> добавляется (ALTER TABLE ... ADD COLUMN)
--  Существующие таблицы, колонки и данные НЕ удаляются и НЕ изменяются.
--  Чтобы добавить новую таблицу или колонку - допишите её в dbschema.Tables ниже.
-- ============================================================
require 'tmysql4'

dbschema = dbschema or {}

dbschema.Timeout = 15 -- сколько секунд ждать ответ на один запрос
dbschema.Tables = {
	{
		name    = 'ba_admins',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = nil,
		pk      = {'SteamID'},
		cols    = {
			{'Name', [[varchar(50) NOT NULL]]},
			{'SteamID', [[bigint(20) NOT NULL]]},
			{'Pass', [[int(11) NOT NULL]]},
		},
	},
	{
		name    = 'ba_alt_whitelist',
		engine  = 'InnoDB',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = nil,
		pk      = {'steamid'},
		cols    = {
			{'steamid', [[bigint(20) NOT NULL]]},
			{'name', [[varchar(64) DEFAULT NULL]]},
			{'a_name', [[varchar(64) DEFAULT NULL]]},
			{'added', [[int(11) DEFAULT NULL]]},
		},
	},
	{
		name    = 'ba_bans',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = 'newid',
		pk      = {'newid'},
		cols    = {
			{'newid', [[int(10) UNSIGNED NOT NULL]]},
			{'steamid', [[bigint(20) NOT NULL]]},
			{'ip', [[varchar(39) CHARACTER SET latin1 COLLATE latin1_swedish_ci NOT NULL]]},
			{'name', [[varchar(255) CHARACTER SET latin1 COLLATE latin1_swedish_ci NOT NULL]]},
			{'reason', [[varchar(255) CHARACTER SET latin1 COLLATE latin1_swedish_ci NOT NULL]]},
			{'a_steamid', [[bigint(20) NOT NULL]]},
			{'a_name', [[varchar(255) CHARACTER SET latin1 COLLATE latin1_swedish_ci NOT NULL]]},
			{'ban_time', [[bigint(20) DEFAULT NULL]]},
			{'ban_len', [[int(11) DEFAULT NULL]]},
			{'unban_time', [[bigint(20) DEFAULT NULL]]},
			{'unban_reason', [[text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL]]},
		},
	},
	{
		name    = 'ba_blacklist',
		engine  = 'InnoDB',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = nil,
		pk      = {'steamid'},
		cols    = {
			{'steamid', [[bigint(20) NOT NULL]]},
			{'name', [[varchar(64) DEFAULT NULL]]},
			{'reason', [[text DEFAULT NULL]]},
			{'a_steamid', [[bigint(20) DEFAULT NULL]]},
			{'a_name', [[varchar(64) DEFAULT NULL]]},
			{'added', [[int(11) DEFAULT NULL]]},
			{'expire', [[int(11) DEFAULT 0]]},
		},
	},
	{
		name    = 'ba_hashlog',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = nil,
		pk      = {'steamid', 'hashid'},
		cols    = {
			{'steamid', [[bigint(20) NOT NULL]]},
			{'lastseen', [[int(11) NOT NULL]]},
			{'hashid', [[char(64) NOT NULL]]},
		},
	},
	{
		name    = 'ba_iplog',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = nil,
		pk      = {'steamid', 'ip'},
		cols    = {
			{'steamid', [[bigint(20) NOT NULL]]},
			{'lastseen', [[int(11) NOT NULL]]},
			{'ip', [[varchar(30) NOT NULL]]},
		},
	},
	{
		name    = 'ba_keys',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = nil,
		pk      = {'Date', 'Key'},
		cols    = {
			{'Date', [[int(11) NOT NULL]]},
			{'Key', [[varchar(64) NOT NULL]]},
		},
	},
	{
		name    = 'ba_ranks',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = 'newid',
		pk      = {'newid'},
		cols    = {
			{'newid', [[int(10) UNSIGNED NOT NULL]]},
			{'steamid', [[bigint(20) NOT NULL]]},
			{'sv_id', [[varchar(50) NOT NULL]]},
			{'rank', [[tinyint(4) NOT NULL]]},
			{'expire_rank', [[tinyint(4) NOT NULL]]},
			{'expire_time', [[int(11) NOT NULL]]},
		},
	},
	{
		name    = 'ba_rating',
		engine  = 'InnoDB',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = nil,
		pk      = {'steamid'},
		cols    = {
			{'steamid', [[bigint(50) NOT NULL]]},
			{'nameid', [[text NOT NULL]]},
			{'rate', [[bigint(50) NOT NULL DEFAULT 0]]},
		},
	},
	{
		name    = 'ba_ratinglogs',
		engine  = 'InnoDB',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = nil,
		pk      = nil,
		cols    = {
			{'a_steamid', [[bigint(50) NOT NULL]]},
			{'rate', [[tinyint(1) NOT NULL]]},
			{'data', [[bigint(50) NOT NULL]]},
			{'p_steamid', [[bigint(50) NOT NULL]]},
		},
	},
	{
		name    = 'ba_server_vars',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = 'newid',
		pk      = {'newid'},
		cols    = {
			{'newid', [[int(10) UNSIGNED NOT NULL]]},
			{'sv_uid', [[bigint(20) NOT NULL]]},
			{'var', [[varchar(50) NOT NULL]]},
			{'data', [[text NOT NULL]]},
		},
	},
	{
		name    = 'ba_users',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = 'newid',
		pk      = {'newid'},
		cols    = {
			{'newid', [[int(10) UNSIGNED NOT NULL]]},
			{'steamid', [[bigint(20) NOT NULL]]},
			{'name', [[varchar(255) NOT NULL]]},
			{'firstjoined', [[int(11) DEFAULT NULL]]},
			{'lastseen', [[int(11) NOT NULL]]},
			{'playtime', [[int(11) DEFAULT NULL]]},
		},
	},
	{
		name    = 'ba_warns',
		engine  = 'InnoDB',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = nil,
		pk      = nil,
		cols    = {
			{'steamid', [[bigint(50) NOT NULL]]},
			{'warns', [[int(1) NOT NULL]]},
		},
	},
	{
		name    = 'discord_users',
		engine  = 'MyISAM',
		charset = 'utf8mb4',
		collate = 'utf8mb4_unicode_ci',
		ai      = nil,
		pk      = {'steamid'},
		cols    = {
			{'steamid', [[bigint(20) NOT NULL]]},
			{'id', [[varchar(255) NOT NULL]]},
		},
	},
	{
		name    = 'orgs',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = 'newid',
		pk      = {'newid'},
		cols    = {
			{'newid', [[int(10) UNSIGNED NOT NULL]]},
			{'Owner', [[bigint(20) NOT NULL]]},
			{'Name', [[text NOT NULL]]},
			{'Color', [[char(9) NOT NULL]]},
			{'MoTD', [[text NOT NULL]]},
			{'Banner', [[varchar(255) DEFAULT 'default_banner.png']]},
			{'Flag', [[varchar(64) DEFAULT NULL]]},
		},
	},
	{
		name    = 'org_player',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = 'newid',
		pk      = {'newid'},
		cols    = {
			{'newid', [[int(10) UNSIGNED NOT NULL]]},
			{'SteamID', [[bigint(20) NOT NULL]]},
			{'Org', [[text NOT NULL]]},
			{'Rank', [[text NOT NULL]]},
		},
	},
	{
		name    = 'org_rank',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = 'newid',
		pk      = {'newid'},
		cols    = {
			{'newid', [[int(10) UNSIGNED NOT NULL]]},
			{'Org', [[text NOT NULL]]},
			{'RankName', [[text NOT NULL]]},
			{'Weight', [[int(11) NOT NULL]]},
			{'Invite', [[tinyint(1) NOT NULL]]},
			{'Kick', [[tinyint(1) NOT NULL]]},
			{'Rank', [[tinyint(1) NOT NULL]]},
			{'MoTD', [[tinyint(1) NOT NULL]]},
		},
	},
	{
		name    = 'player_data',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = 'newid',
		pk      = {'newid'},
		cols    = {
			{'newid', [[int(10) UNSIGNED NOT NULL]]},
			{'SteamID', [[bigint(20) NOT NULL]]},
			{'Name', [[varchar(50) NOT NULL]]},
			{'Money', [[int(11) NOT NULL]]},
			{'Achs', [[text NOT NULL]]},
			{'Pocket', [[text NOT NULL]]},
		},
	},
	{
		name    = 'player_hats',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = nil,
		pk      = {'SteamID', 'Model'},
		cols    = {
			{'SteamID', [[bigint(20) NOT NULL]]},
			{'Model', [[varchar(255) NOT NULL]]},
			{'Donate', [[int(11) NOT NULL]]},
			{'Active', [[tinyint(4) NOT NULL]]},
		},
	},
	{
		name    = 'player_inventory',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = 'newid',
		pk      = {'newid'},
		cols    = {
			{'newid', [[int(10) UNSIGNED NOT NULL]]},
			{'SteamID', [[bigint(20) DEFAULT NULL]]},
			{'inventory', [[text DEFAULT NULL]]},
		},
	},
	{
		name    = 'pp_blockedtools',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = nil,
		pk      = {'Tool'},
		cols    = {
			{'Tool', [[varchar(50) NOT NULL]]},
			{'Rank', [[int(11) NOT NULL]]},
		},
	},
	{
		name    = 'pp_whitelist',
		engine  = 'MyISAM',
		charset = 'utf8mb3',
		collate = 'utf8mb3_general_ci',
		ai      = nil,
		pk      = {'Model'},
		cols    = {
			{'Model', [[varchar(255) NOT NULL]]},
		},
	},
	{
		name    = 'ba_discord_events',
		engine  = 'InnoDB',
		charset = 'utf8mb4',
		collate = 'utf8mb4_unicode_ci',
		ai      = 'id',
		pk      = {'id'},
		cols    = {
			{'id', [[int(10) UNSIGNED NOT NULL]]},
			{'type', [[varchar(32) NOT NULL]]},
			{'steamid', [[varchar(32) NOT NULL]]},
			{'name', [[varchar(255) DEFAULT NULL]]},
			{'a_steamid', [[varchar(32) DEFAULT NULL]]},
			{'a_name', [[varchar(255) DEFAULT NULL]]},
			{'reason', [[text DEFAULT NULL]]},
			{'length', [[int(11) NOT NULL DEFAULT 0]]},
			{'raw_time', [[varchar(32) DEFAULT NULL]]},
			{'server', [[varchar(128) DEFAULT NULL]]},
			{'created', [[int(11) NOT NULL]]},
			{'sent', [[tinyint(4) NOT NULL DEFAULT 0]]},
			{'attempts', [[tinyint(4) NOT NULL DEFAULT 0]]},
		},
	},
	{
		name    = 'ba_discord_links',
		engine  = 'InnoDB',
		charset = 'utf8mb4',
		collate = 'utf8mb4_unicode_ci',
		ai      = nil,
		pk      = {'code'},
		cols    = {
			{'code', [[varchar(16) NOT NULL]]},
			{'steamid', [[varchar(32) NOT NULL]]},
			{'name', [[varchar(255) DEFAULT NULL]]},
			{'expires', [[int(11) NOT NULL]]},
		},
	},
}

local done = {}

local function Log(msg)
	MsgC(Color(0, 200, 255), '[DBSchema] ', Color(255, 255, 255), msg .. '\n')
end

-- синхронный запрос (на старте сервера порядок важен: таблицы должны быть до первых запросов игры)
local function Run(handle, sql)
	local result, finished
	handle:Query(sql, function(res)
		result, finished = res, true
	end, QUERY_FLAG_ASSOC)

	local stop = SysTime() + dbschema.Timeout
	while (not finished) and (SysTime() < stop) do
		handle:Poll()
	end

	if (not finished) then return nil, 'timeout' end
	local r = result and result[1]
	if (not r) then return nil, 'empty result' end
	if r.error then return nil, r.error end
	return r.data or {}
end

local function ColSQL(t, col)
	local def = col[2]
	if (t.ai == col[1]) then def = def .. ' AUTO_INCREMENT' end
	return '`' .. col[1] .. '` ' .. def
end

local function CreateSQL(t)
	local parts = {}
	for _, col in ipairs(t.cols) do
		parts[#parts + 1] = ColSQL(t, col)
	end
	if t.pk then
		local keys = {}
		for _, k in ipairs(t.pk) do keys[#keys + 1] = '`' .. k .. '`' end
		parts[#parts + 1] = 'PRIMARY KEY (' .. table.concat(keys, ',') .. ')'
	end
	return 'CREATE TABLE IF NOT EXISTS `' .. t.name .. '` (' .. table.concat(parts, ', ') .. ') ENGINE=' .. t.engine
		.. ' DEFAULT CHARSET=' .. t.charset .. (t.collate and (' COLLATE=' .. t.collate) or '')
end

-- handle  - соединение tmysql4 (у ptmysql это obj._db, у mysql() это obj.Handle)
-- key     - любой уникальный текст базы (host:port/db), чтобы не проверять одну и ту же базу дважды
function dbschema.Ensure(handle, key)
	if (not handle) then
		Log('Нет соединения с базой - таблицы не проверены.')
		return false
	end
	key = key or tostring(handle)
	if done[key] then return true end

	local created, added, failed = 0, 0, 0

	-- 1. какие колонки уже есть
	local rows, err = Run(handle, 'SELECT TABLE_NAME, COLUMN_NAME FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE()')
	if (not rows) then
		Log('Не удалось прочитать структуру базы: ' .. tostring(err))
		return false
	end

	local have = {}
	for _, row in ipairs(rows) do
		local tn = tostring(row.TABLE_NAME or row.table_name or ''):lower()
		local cn = tostring(row.COLUMN_NAME or row.column_name or ''):lower()
		have[tn] = have[tn] or {}
		have[tn][cn] = true
	end

	for _, t in ipairs(dbschema.Tables) do
		local tn = t.name:lower()

		-- 2. таблицы
		if (not have[tn]) then
			local _, e = Run(handle, CreateSQL(t))
			if e then
				failed = failed + 1
				Log('Ошибка создания таблицы ' .. t.name .. ': ' .. e)
			else
				created = created + 1
				have[tn] = {}
				for _, col in ipairs(t.cols) do have[tn][col[1]:lower()] = true end
				Log('Создана таблица ' .. t.name)
			end
		else
			-- 3. недостающие колонки
			for i, col in ipairs(t.cols) do
				if (not have[tn][col[1]:lower()]) then
					local sql = 'ALTER TABLE `' .. t.name .. '` ADD COLUMN ' .. ColSQL(t, col)
					if (t.ai == col[1]) then
						sql = sql .. ' PRIMARY KEY'
					end
					sql = sql .. ((i == 1) and ' FIRST' or (' AFTER `' .. t.cols[i - 1][1] .. '`'))

					local _, e = Run(handle, sql)
					if e then
						failed = failed + 1
						Log('Ошибка добавления колонки ' .. t.name .. '.' .. col[1] .. ': ' .. e)
					else
						added = added + 1
						have[tn][col[1]:lower()] = true
						Log('Добавлена колонка ' .. t.name .. '.' .. col[1])
					end
				end
			end
		end
	end

	done[key] = true
	Log(string.format('Проверка базы завершена: создано таблиц - %d, добавлено колонок - %d, ошибок - %d.', created, added, failed))
	return failed == 0
end
