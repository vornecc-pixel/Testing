--[[
	OVX keybinds — keybind editor, mouse side buttons (4 / 5) and conflict
	detection.

	vaderpaste already accepts any UserInputType, so mouse buttons work out of
	the box; this module adds an editor that lists every binding, shows the
	assigned key, lets the user rebind or clear it, and warns when two
	settings want the same key.
]]

local UserInputService = game:GetService("UserInputService")

return function(ctx)
	local library = ctx.library
	local flags = ctx.flags
	local OVX = ctx.ovx

	local ACCENT = OVX.colors.accent

	local function font()
		return library.font or Enum.Font.Gotham
	end

	local function keyLabel(key)
		if key == nil then
			return "none"
		end
		local name = tostring(key):gsub("Enum%.", "")
		name = name:gsub("UserInputType%.", "")
		name = name:gsub("KeyCode%.", "")
		if name == "Unbind" then
			return "none"
		end
		return name
	end

	---------------------------------------------------------------- conflicts
	local function bindings()
		local list = {}
		for _, entry in ipairs(OVX.elements) do
			if entry.kind == "keybind" then
				local key = flags[entry.flag]
				local keyValue = nil
				if type(key) == "table" then
					keyValue = key.key
				else
					keyValue = key
				end
				if keyValue ~= nil and keyValue ~= "Unbind" and keyValue ~= "..." then
					table.insert(list, { entry = entry, key = keyValue })
				end
			end
		end
		return list
	end

	function OVX.bindingConflicts()
		local list = bindings()
		local conflicts = {}
		for index = 1, #list do
			for other = index + 1, #list do
				if list[index].key == list[other].key then
					table.insert(conflicts, {
						key = list[index].key,
						a = list[index].entry,
						b = list[other].entry,
					})
				end
			end
		end
		return conflicts
	end

	--------------------------------------------------------------- rebinding
	local capturing = nil

	function OVX.beginCapture(entry)
		capturing = entry
		OVX.notify("info", "press a key", "click again or press esc to cancel")
		OVX.emit("keybind:capturing", entry)
	end

	OVX.connect(UserInputService.InputBegan, function(input, processed)
		if not capturing then
			return
		end
		if processed and input.UserInputType ~= Enum.UserInputType.MouseButton4
			and input.UserInputType ~= Enum.UserInputType.MouseButton5 then
			return
		end

		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.Escape then
			capturing = nil
			OVX.emit("keybind:captured", nil)
			return
		end

		local key
		if input.UserInputType == Enum.UserInputType.Keyboard then
			key = input.KeyCode
		elseif input.UserInputType == Enum.UserInputType.MouseButton4 then
			key = Enum.UserInputType.MouseButton4
		elseif input.UserInputType == Enum.UserInputType.MouseButton5 then
			key = Enum.UserInputType.MouseButton5
		end

		if not key then
			return
		end

		local entry = capturing
		capturing = nil

		-- conflict check
		for _, binding in ipairs(bindings()) do
			if binding.key == key and binding.entry ~= entry then
				OVX.notify(
					"warning",
					"key already in use",
					keyLabel(key) .. " is bound to " .. binding.entry.name
				)
			end
		end

		OVX.applying = true
		entry.restore({ key = key, mode = "toggle" })
		task.defer(function()
			OVX.applying = false
		end)

		OVX.notify("success", "keybind updated", entry.name .. " -> " .. keyLabel(key))
		OVX.emit("keybind:captured", entry)
	end)

	-------------------------------------------------------------- editor UI
	local holder

	local function render()
		if not holder then
			return
		end

		for _, child in ipairs(holder:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end

		local list = bindings()

		if #list == 0 then
			OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				Text = "no keybinds yet",
				TextColor3 = OVX.colors.muted,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				Size = UDim2.new(1, -8, 0, 18),
				Parent = holder,
			})
			return
		end

		local conflicts = OVX.bindingConflicts()
		local conflictKeys = {}
		for _, conflict in ipairs(conflicts) do
			conflictKeys[conflict.key] = true
		end

		for index, binding in ipairs(list) do
			local row = OVX.make("TextButton", {
				BackgroundColor3 = Color3.fromRGB(22, 22, 30),
				BorderSizePixel = 0,
				FontFace = font(),
				Text = "",
				AutoButtonColor = false,
				Size = UDim2.new(1, -8, 0, 20),
				LayoutOrder = index,
				Parent = holder,
			})

			local nameLabel = OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				Text = binding.entry.name,
				TextColor3 = OVX.colors.text,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.new(0, 10, 0, 2),
				Size = UDim2.new(1, -110, 0, 16),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = row,
			})

			local keyText = keyLabel(binding.key)
			local keyLabelInstance = OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				Text = keyText,
				TextColor3 = conflictKeys[binding.key] and OVX.colors.error or ACCENT,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Right,
				Size = UDim2.new(0, 90, 0, 16),
				Position = UDim2.new(1, -100, 0, 2),
				Parent = row,
			})

			OVX.connect(row.MouseEnter, function()
				OVX.tween(row, { BackgroundColor3 = Color3.fromRGB(32, 32, 42) }, 0.14)
			end)
			OVX.connect(row.MouseLeave, function()
				OVX.tween(row, { BackgroundColor3 = Color3.fromRGB(22, 22, 30) }, 0.14)
			end)

			OVX.connect(row.MouseButton1Click, function()
				if capturing == binding.entry then
					capturing = nil
					keyLabelInstance.Text = keyLabel(binding.key)
					return
				end
				keyLabelInstance.Text = "press…"
				keyLabelInstance.TextColor3 = OVX.colors.warning
				OVX.beginCapture(binding.entry)
			end)

			OVX.connect(row.InputBegan, function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton2 then
					OVX.applying = true
					binding.entry.restore({ key = "...", mode = "toggle" })
					task.defer(function()
						OVX.applying = false
					end)
					OVX.notify("info", "keybind cleared", binding.entry.name)
				end
			end)
		end
	end

	function OVX.mountKeybindEditor(section)
		-- The rows get their own frame so re-rendering the list never removes
		-- the controls the library placed in the same section.
		holder = OVX.make("Frame", {
			Name = "OVXKeybindHolder",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 100,
			Parent = section.holder,
		})

		OVX.make("UIListLayout", {
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = holder,
		})

		OVX.on("keybind:captured", render)
		OVX.on("keybind:capturing", render)
		task.defer(render)
	end

	OVX.refreshKeybinds = render

	---------------------------------------------------------- side buttons
	local function runSideAction(action)
		if action == "previous tab" then
			OVX.cycleTab(-1)
		elseif action == "next tab" then
			OVX.cycleTab(1)
		elseif action == "command palette" then
			OVX.openOverlay("palette")
		end
	end

	OVX.connect(UserInputService.InputBegan, function(input, processed)
		if processed then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseButton4 then
			runSideAction(OVX.settings.side_button_4)
		elseif input.UserInputType == Enum.UserInputType.MouseButton5 then
			runSideAction(OVX.settings.side_button_5)
		end
	end)

	function OVX.cycleTab(direction)
		local tabs = OVX.tabs
		if not tabs or #tabs == 0 then
			return
		end
		local current = 0
		for index, tab in ipairs(tabs) do
			if tab == OVX.currentTab then
				current = index
			end
		end
		local nextIndex = ((current - 1 + direction) % #tabs) + 1
		OVX.openTab(tabs[nextIndex])
	end

	return OVX
end
