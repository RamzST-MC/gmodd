if (SERVER) then
	util.AddNetworkString('ba.ViewStaff')
end

-- Создаём команду и сохраняем ссылку на неё
local cmd = ba.cmd.Create('View Staff', function(pl)
	-- Проверка доступа к команде
	if not pl:HasAccess("u") then
		pl:ChatPrint("У вас нет доступа к этой команде!")
		return
	end

	local showRank = pl:HasAccess("u")
	local showDetails = pl:HasAccess("i")

	local columns = {}
	columns[1] = {
		Header = 'Имя',
		Data = {}
	}
	if (showRank) then
		columns[2] = {
			Header = 'Ранг',
			Data = {}
		}
		if (showDetails) then
			columns[3] = {
				Header = 'Статус',
				Data = {}
			}
			columns[4] = {
				Header = 'Флаги',
				Data = {}
			}
		end
	end

	for k, v in ipairs(player.GetAll()) do
		if (v:IsAdmin()) then
			if (showRank) then
				table.insert(columns[1].Data, {v:Name(), v:SteamID()})
				table.insert(columns[2].Data, v:GetRank())

				if (showDetails) then
					local status = (v:IsAFK() and 'АФК ' or 'Бездействует ') .. ba.str.FormatTime(v:AFKTime())

					if (v:GetNetVar('Spectating')) then
						local targ = v:GetObserverTarget()

						status = status .. ', Следит за ' .. (IsValid(targ) and targ:NameID() or 'NULL')
					end

					table.insert(columns[3].Data, status)

					-- Получаем флаги игрока
					local playerFlags = ''
					if v.GetFlags then
						local flags = v:GetFlags()
						if istable(flags) then
							playerFlags = table.concat(flags, ', ')
						elseif isstring(flags) then
							playerFlags = flags
						end
					elseif v.GetAccess then
						playerFlags = tostring(v:GetAccess() or '')
					end
					table.insert(columns[4].Data, playerFlags ~= '' and playerFlags or '—')
				end
			else
				if (!v:IsAFK()) then
					table.insert(columns[1].Data, {v:Name(), v:SteamID()})
				end
			end
		end
	end

	local data = util.Compress(pon.encode(columns))
	local size = data:len()

	net.Start('ba.ViewStaff')
		net.WriteUInt(size, 16)
		net.WriteData(data, size)
	net.Send(pl)
end)
:SetHelp 'Посмотреть табло администраторов'

-- ===== ВАРИАНТЫ СКРЫТИЯ КОМАНДЫ ИЗ МЕНЮ СПРАВКИ =====
-- Попробуйте их по очереди, закомментировав лишние:

-- Вариант 1: Прямое присваивание поля Access
cmd.Access = 'M'

-- Вариант 2: Прямое присваивание поля Flags
-- cmd.Flags = 'M'

-- Вариант 3: Прямое присваивание поля RequiredAccess
-- cmd.RequiredAccess = 'M'

-- Вариант 4: Если badmin использует таблицу для хранения команд
-- local cmdTable = ba.cmd.Get('View Staff')
-- if cmdTable then cmdTable.Access = 'M' end

if (SERVER) then return end

local fr
net.Receive('ba.ViewStaff', function(len)
	local size = net.ReadUInt(16)
	local columns = pon.decode(util.Decompress(net.ReadData(size)))

	if (IsValid(fr)) then fr:Remove() end

	fr = ui.Create('ui_frame', function(self)
		self:SetSize(800, 600)
		self:SetTitle("Список администрации")
		self:Center()
		self:MakePopup()
	end)

	local list = ui.Create('DListView', function(self, p)
		self:Dock(FILL)
		self:SetSize(p:GetWide(), p:GetTall() - 35)
		self:SetMultiSelect(false)
		self:AddColumn('Имя')
		if (columns[2]) then
			self:AddColumn('Ранг'):SetFixedWidth(115)
			if (columns[3]) then
				self:AddColumn("Статус")
				if (columns[4]) then
					self:AddColumn("Флаги"):SetFixedWidth(120)
				end
			end
		end
		self:SetHeaderHeight(25)
	end, fr)

	list.OnRowSelected = function(parent, line)
		local row = list:GetLine(line)

		-- Универсальный сбор текста из всех колонок
		local logParts = {}
		for i = 1, list:NumColumns() do
			table.insert(logParts, row:GetColumnText(i))
		end
		local log = table.concat(logParts, ' | ')

		local menu = ui.DermaMenu()

		menu:AddOption('Скопировать строку', function()
			SetClipboardText(log)
			chat.AddText(color_white, 'Строка скопирована: ' .. log)
		end)

		for k, v in SortedPairs(row.Copy or {}) do
			menu:AddOption('Скопировать ' .. k, function()
				SetClipboardText(v)
				LocalPlayer():ChatPrint(k .. ' скопирован')
			end)
		end
		menu:Open()
	end

	for k, v in ipairs(columns[1].Data) do
		local line = {v[1] .. ' (' .. v[2] .. ')'}

		if (columns[2]) then
			line[2] = columns[2].Data[k]
			if (columns[3]) then
				line[3] = columns[3].Data[k]
				if (columns[4]) then
					line[4] = columns[4].Data[k]
				end
			end
		end

		list:AddLine(unpack(line)).Copy = {SteamID = v[2]}
	end

	if (!columns[1].Data[1]) then
		list:AddLine("Нет активных администраторов!")
	end
end)