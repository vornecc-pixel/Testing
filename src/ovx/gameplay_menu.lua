--[[
OVX gameplay menu — the compact quick tabs.

The gameplay layer carries 283 rows spread over eight groups. Left in a
plain two column layout they read as one long, undifferentiated list, so
the tab gets a strip of compact buttons on top: every button shows one
group and hides the others. The strip is drawn with the same geometry the
navigation rail uses, so it looks like the compact reference menus.

The strip also gives every group a shortcut. The number is shown in the
group header the same way the reference shows an empty key slot, and the
number keys switch between the groups while the gameplay tab is open.

Nothing here changes the rows themselves: the library keeps ownership of
every control, the flags stay the same and the behaviour module never
sees any of this.
]]

local UserInputService = game:GetService("UserInputService")

return function(ctx)
	local library = ctx.library
	local OVX = ctx.ovx

	local ACCENT = OVX.colors.accent
	local TEXT = OVX.colors.text
	local MUTED = OVX.colors.muted
	local PANEL = OVX.colors.panel
	local PANEL2 = OVX.colors.panel2

	------------------------------------------------------------------ state
	local strip = nil
	local buttons = {}
	local order = {}
	local groups = {}
	local groupByFlag = {}
	local sectionOf = {}
	local activeId = nil
	local mounted = false

	--------------------------------------------------------------- helpers
	local function font()
		return library and library.font or Enum.Font.Gotham
	end

	-- the library wraps every section in three frames: the outer frame in
	-- the column, the inline frame that carries the header and the body
	-- with the rows. Hiding the outer frame is what removes the group.
	local function sectionRoot(cfg)
		local body = cfg and cfg.body
		local inline = body and body.Parent
		local outer = inline and inline.Parent
		return outer, inline
	end

	local function listLayoutOf(holder)
		if not holder then
			return nil
		end
		for _, child in ipairs(holder:GetChildren()) do
			if child:IsA("UIListLayout") then
				return child
			end
		end
		return nil
	end

	local function keyLabel(index)
		if not index then
			return nil
		end
		return "[" .. tostring(index) .. "]"
	end

	---------------------------------------------------------- quick tabs
	local function paintButtons()
		for id, entry in pairs(buttons) do
			local isActive = (id == activeId)
			-- the square stays in place, it is only filled while its group
			-- is the open one
			entry.indicator.Visible = true
			entry.indicator.BackgroundColor3 = isActive and ACCENT or OVX.colors.border
			entry.label.TextColor3 = isActive and TEXT or MUTED
			entry.button.BackgroundColor3 = isActive and PANEL2 or PANEL
		end
	end

	local function showGroup(id)
		if id ~= "all" and not sectionOf[id] then
			return false
		end
		if activeId == id then
			return true
		end

		activeId = id

		for groupId, cfg in pairs(sectionOf) do
			local outer = sectionRoot(cfg)
			if outer then
				outer.Visible = (id == "all" or id == groupId)
			end
		end

		paintButtons()

		OVX.settings.gameplay_group = activeId
		OVX.save()

		OVX.emit("gameplay:group", activeId)
		return true
	end

	local function buildButton(id, label, index)
		local button = OVX.make("TextButton", {
			Name = "OVXGameplayTab",
			BackgroundColor3 = PANEL,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			FontFace = font(),
			Text = "",
			TextSize = 10,
			TextColor3 = MUTED,
			Size = UDim2.new(1, 0, 0, 20),
			LayoutOrder = index,
			ZIndex = 4,
			Parent = strip,
		})

		-- the small square on the left is the mark of the reference menus:
		-- it is filled while the group is the active one
		local indicator = OVX.make("Frame", {
			BackgroundColor3 = ACCENT,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(7, 7),
			Position = UDim2.fromOffset(5, 6),
			ZIndex = 5,
			Parent = button,
		})

		local labelNode = OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = label,
			TextColor3 = MUTED,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Size = UDim2.new(1, -19, 1, 0),
			Position = UDim2.fromOffset(15, 0),
			ZIndex = 5,
			Parent = button,
		})

		local entry = { button = button, indicator = indicator, label = labelNode }
		buttons[id] = entry

		OVX.connect(button.MouseButton1Click, function()
			showGroup(id)
		end)

		OVX.connect(button.MouseEnter, function()
			if activeId ~= id then
				labelNode.TextColor3 = TEXT
			end
		end)

		OVX.connect(button.MouseLeave, function()
			if activeId ~= id then
				labelNode.TextColor3 = MUTED
			end
		end)

		return entry
	end

	------------------------------------------------------------- the group
	-- The group header gets a small mark in front of the name and the
	-- shortcut of the group behind it, the same place the reference shows
	-- its key slot.
	local function decorateHeader(group, index)
		local cfg = group.section
		local header = cfg.instance
		if not header then
			return
		end

		header.TextColor3 = TEXT
		header.TextSize = 11

		local inline = header.Parent
		if not inline then
			return
		end

		header.Position = UDim2.new(0, 22, 0, 0)

		local mark = OVX.make("Frame", {
			BackgroundColor3 = ACCENT,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(8, 8),
			Position = UDim2.fromOffset(6, -3),
			Rotation = 45,
			ZIndex = 5,
			Parent = inline,
		})

		local shortcut = keyLabel(index)
		if shortcut then
			local badge = OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				Text = shortcut,
				TextColor3 = MUTED,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Right,
				Size = UDim2.fromOffset(24, 12),
				Position = UDim2.new(1, -40, 0, -5),
				ZIndex = 5,
				Parent = inline,
			})
			group.badge = badge
		end

		group.mark = mark
	end

	-- The rows of a group are packed tighter than the rest of the menu,
	-- the way the compact reference groups are.
	local function applyDensity()
		local dense = OVX.settings.compact and true or false
		for _, group in pairs(groups) do
			local holder = group.section.holder
			local layout = listLayoutOf(holder)
			if layout then
				layout.Padding = UDim.new(0, dense and 1 or 2)
			end
			if holder then
				holder.Position = UDim2.new(0, 12, 0, dense and 6 or 9)
			end
		end
	end

	------------------------------------------------------------- keyboard
	local function gameplayTabOpen()
		local tab = OVX.currentTab
		return tab ~= nil and tab.name == "gameplay"
	end

	local function onKey(input, processed)
		if processed or input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		if not gameplayTabOpen() then
			return
		end

		-- the number keys are free, but the combinations with ctrl and
		-- shift belong to the menu itself
		local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
			or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
		local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
			or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
		if ctrl or shift then
			return
		end

		local value = input.KeyCode.Value
		local first = Enum.KeyCode.One.Value
		local last = Enum.KeyCode.Eight.Value

		if value >= first and value <= last then
			local index = value - first + 1
			local id = order[index]
			if id then
				showGroup(id)
			end
			return
		end

		if input.KeyCode == Enum.KeyCode.Zero then
			showGroup("all")
		end
	end

	--------------------------------------------------------------- mount
	function OVX.mountGameplayMenu(tab, list)
		if mounted then
			return false
		end
		if not tab or not list then
			return false
		end

		mounted = true

		for _, group in ipairs(list) do
			groups[group.id] = group
			sectionOf[group.id] = group.section
			order[#order + 1] = group.id
			for _, flag in ipairs(group.flags or {}) do
				groupByFlag[flag] = group.id
			end
		end

		-- the strip sits above the two columns, so the columns have to
		-- move down a little
		local columns = tab.left and tab.left.Parent or tab.column_holder
		if columns then
			columns.Position = UDim2.new(0, 6, 0, 56)
			columns.Size = UDim2.new(1, -12, 1, -62)
		end

		strip = OVX.make("Frame", {
			Name = "OVXGameplayTabs",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -12, 0, 43),
			Position = UDim2.new(0, 6, 0, 8),
			ClipsDescendants = true,
			ZIndex = 3,
			Parent = tab.column_holder,
		})

		-- five buttons per row: the strip keeps every group on screen,
		-- even when the navigation rail takes half of the window
		OVX.make("UIGridLayout", {
			CellSize = UDim2.new(0.2, -4, 0, 20),
			CellPadding = UDim2.new(0, 3, 0, 3),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = strip,
		})

		for index, group in ipairs(list) do
			buildButton(group.id, group.short or group.id, index)
			decorateHeader(group, index)
		end

		buildButton("all", "all", #list + 1)

		-- the last group is remembered, so the tab opens the way it was
		-- left. An unknown name falls back to the first group.
		local stored = OVX.settings.gameplay_group
		local wanted = "all"
		for _, id in ipairs(order) do
			if id == stored then
				wanted = stored
				break
			end
		end
		if stored ~= "all" and wanted == "all" then
			wanted = order[1]
		end

		activeId = nil
		showGroup(wanted)

		applyDensity()

		-- the compact layout of the whole menu changes the row spacing,
		-- so the groups have to be packed again
		OVX.on("compact:changed", function()
			applyDensity()
		end)

		OVX.connect(UserInputService.InputBegan, onKey)

		-- a search result that belongs to a hidden group is useless, so
		-- the group is opened before the row is scrolled to
		local originalFocus = OVX.focus
		OVX.focus = function(entry, flash)
			local groupId = groupByFlag[entry and entry.flag or ""]
			if groupId then
				showGroup(groupId)
			end
			return originalFocus(entry, flash)
		end

		OVX.gameplayMenu = {
			groups = groups,
			order = order,
			select = showGroup,
			active = function()
				return activeId
			end,
			strip = strip,
		}

		return true
	end

	return {
		select = showGroup,
		active = function()
			return activeId
		end,
	}
end
