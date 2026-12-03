--[[
	OVX tools — command palette, global setting search, favourites, recently
	used, pinned settings and undo/redo history.

	The palette and the search share one overlay: Ctrl+K opens the palette
	(commands + settings), Ctrl+F opens search (settings only).
]]

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

return function(ctx)
	local library = ctx.library
	local flags = ctx.flags
	local OVX = ctx.ovx

	local ACCENT = OVX.colors.accent

	local function font()
		return library.font or Enum.Font.Gotham
	end

	------------------------------------------------------------------ overlay
	local overlay
	local overlayBox
	local queryBox
	local resultList
	local resultLayout
	local footer
	local overlayMode = "palette"
	local overlayEntries = {}
	local overlayIndex = 1

	local function closeOverlay()
		if overlay then
			overlay.Visible = false
		end
		overlayMode = "palette"
		overlayEntries = {}
	end

	local function highlight(text, query)
		if not query or query == "" then
			return text
		end
		local lower = string.lower(text)
		local needle = string.lower(query)
		local start = string.find(lower, needle, 1, true)
		if not start then
			return text
		end
		local before = string.sub(text, 1, start - 1)
		local match = string.sub(text, start, start + #needle - 1)
		local after = string.sub(text, start + #needle)
		return string.format("%s[color=#8B5CF6][b]%s[/b][/color]%s", before, match, after)
	end

	local function runEntry(entry)
		if entry.action then
			entry.action()
			closeOverlay()
			return
		end
		if entry.element then
			OVX.focus(entry.element)
			closeOverlay()
		end
	end

	local function updateSelection()
		for _, child in ipairs(resultList:GetChildren()) do
			if child:IsA("TextButton") and child.__ovxIndex then
				child.BackgroundColor3 = child.__ovxIndex == overlayIndex
					and Color3.fromRGB(38, 38, 50)
					or Color3.fromRGB(24, 24, 32)
			end
		end
	end

	local function renderResults()
		for _, child in ipairs(resultList:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end

		overlayIndex = OVX.clamp(overlayIndex, 1, math.max(1, #overlayEntries))

		if #overlayEntries == 0 then
			local empty = OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				Text = "no matches",
				TextColor3 = OVX.colors.muted,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Size = UDim2.new(1, -20, 0, 22),
				Position = UDim2.new(0, 10, 0, 6),
				ZIndex = 951,
				Parent = resultList,
			})
			return
		end

		for index, entry in ipairs(overlayEntries) do
			local row = OVX.make("TextButton", {
				BackgroundColor3 = index == overlayIndex and Color3.fromRGB(38, 38, 50) or Color3.fromRGB(24, 24, 32),
				BorderSizePixel = 0,
				FontFace = font(),
				RichText = true,
				Text = "",
				TextSize = 12,
				AutoButtonColor = false,
				Size = UDim2.new(1, -12, 0, 24),
				LayoutOrder = index,
				ZIndex = 951,
				Parent = resultList,
			})

			row.__ovxIndex = index

			local label = OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				RichText = true,
				Text = highlight(entry.title, entry.query),
				TextColor3 = OVX.colors.text,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Size = UDim2.new(1, -150, 1, 0),
				Position = UDim2.new(0, 10, 0, 0),
				ZIndex = 952,
				Parent = row,
			})

			local hint = OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				Text = entry.hint or "",
				TextColor3 = OVX.colors.muted,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Right,
				Size = UDim2.new(0, 130, 1, 0),
				Position = UDim2.new(1, -140, 0, 0),
				ZIndex = 952,
				Parent = row,
			})

			OVX.connect(row.MouseEnter, function()
				if overlayIndex ~= index then
					overlayIndex = index
					updateSelection()
				end
			end)

			OVX.connect(row.MouseButton1Click, function()
				runEntry(entry)
			end)
		end
	end

	local function collectCommands(query)
		local commands = OVX.commands or {}
		local list = {}
		local needle = string.lower(query or "")

		for _, command in ipairs(commands) do
			if needle == "" or string.find(string.lower(command.title), needle, 1, true) then
				table.insert(list, {
					title = command.title,
					hint = command.hint or "command",
					action = command.action,
					query = query,
				})
			end
		end

		return list
	end

	local function collectSettings(query)
		local needle = string.lower(query or "")
		local list = {}

		for _, entry in ipairs(OVX.elements) do
			if entry.flag == nil then
				continue
			end
			local haystack = string.lower(entry.name .. " " .. entry.section .. " " .. entry.tab)
			if needle == "" or string.find(haystack, needle, 1, true) then
				local value = flags[entry.flag]
				table.insert(list, {
					title = entry.name,
					hint = entry.section .. "  ·  " .. OVX.valueToString(entry.kind, value),
					element = entry,
					query = query,
				})
			end
		end

		return list
	end

	local function refresh(resetIndex)
		local query = queryBox and queryBox.Text or ""
		local entries = {}

		if overlayMode == "palette" then
			local commands = collectCommands(query)
			local settings = collectSettings(query)
			for _, item in ipairs(commands) do
				entries[#entries + 1] = item
			end
			for _, item in ipairs(settings) do
				entries[#entries + 1] = item
			end
		else
			entries = collectSettings(query)
		end

		overlayEntries = entries
		if resetIndex then
			overlayIndex = 1
		end
		renderResults()
	end

	local function ensureOverlay()
		if overlay then
			return overlay
		end

		overlay = OVX.make("Frame", {
			Name = "OVXOverlay",
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			Visible = false,
			Active = true,
			ZIndex = 940,
			Parent = library.gui,
		})

		overlayBox = OVX.make("Frame", {
			BackgroundColor3 = Color3.fromRGB(16, 16, 22),
			BorderColor3 = Color3.fromRGB(48, 48, 62),
			BorderSizePixel = 1,
			Size = UDim2.fromOffset(560, 380),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.42),
			Visible = true,
			Active = true,
			ZIndex = 945,
			Parent = overlay,
		})

		local glow = OVX.make("ImageLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = "http://www.roblox.com/asset/?id=18245826428",
			ImageColor3 = ACCENT,
			ImageTransparency = 0.8,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79)),
			Size = UDim2.new(1, 40, 1, 40),
			Position = UDim2.new(0, -20, 0, -20),
			ZIndex = 944,
			Parent = overlayBox,
		})

		local head = OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = ">",
			TextColor3 = ACCENT,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.new(0, 14, 0, 10),
			Size = UDim2.new(0, 20, 0, 22),
			ZIndex = 946,
			Parent = overlayBox,
		})

		queryBox = OVX.make("TextBox", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = "",
			PlaceholderText = "search settings…",
			PlaceholderColor3 = OVX.colors.muted,
			TextColor3 = OVX.colors.text,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			Position = UDim2.new(0, 34, 0, 8),
			Size = UDim2.new(1, -50, 0, 26),
			ZIndex = 946,
			Parent = overlayBox,
		})

		local divider = OVX.make("Frame", {
			BackgroundColor3 = Color3.fromRGB(42, 42, 54),
			BorderSizePixel = 0,
			Size = UDim2.new(1, -20, 0, 1),
			Position = UDim2.new(0, 10, 0, 38),
			ZIndex = 946,
			Parent = overlayBox,
		})

		resultList = OVX.make("ScrollingFrame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Color3.fromRGB(70, 70, 90),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			Position = UDim2.new(0, 6, 0, 44),
			Size = UDim2.new(1, -12, 1, -74),
			ZIndex = 945,
			Parent = overlayBox,
		})

		resultLayout = OVX.make("UIListLayout", {
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = resultList,
		})

		footer = OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = "↑↓ select    enter open    esc close",
			TextColor3 = OVX.colors.muted,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.new(0, 14, 1, -22),
			Size = UDim2.new(1, -28, 0, 16),
			ZIndex = 946,
			Parent = overlayBox,
		})

		OVX.connect(queryBox:GetPropertyChangedSignal("Text"), function()
			refresh(true)
		end)

		OVX.connect(overlay.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				local point = Vector2.new(input.Position.X, input.Position.Y)
				if not (point.X >= overlayBox.AbsolutePosition.X
					and point.X <= overlayBox.AbsolutePosition.X + overlayBox.AbsoluteSize.X
					and point.Y >= overlayBox.AbsolutePosition.Y
					and point.Y <= overlayBox.AbsolutePosition.Y + overlayBox.AbsoluteSize.Y) then
					closeOverlay()
				end
			end
		end)

		return overlay
	end

	function OVX.openOverlay(mode)
		ensureOverlay()
		overlayMode = mode or "palette"
		overlay.Visible = true
		queryBox.Text = ""
		if overlayMode == "palette" then
			queryBox.PlaceholderText = "run a command or search settings…"
		else
			queryBox.PlaceholderText = "search settings…"
		end
		refresh(true)
		task.defer(function()
			pcall(function()
				queryBox:CaptureFocus()
			end)
		end)
	end

	OVX.closeOverlay = closeOverlay

	------------------------------------------------------------------ history
	local undoStack = {}
	local redoStack = {}

	OVX.on("element:changed", function(entry, previous, current)
		if OVX.applying then
			return
		end

		-- A textbox reports every keystroke, so consecutive edits of the same
		-- field are folded into a single undo step.
		local last = undoStack[#undoStack]
		if entry.kind == "textbox" and last and last.element == entry then
			last.current = current
			redoStack = {}
			return
		end

		undoStack[#undoStack + 1] = {
			element = entry,
			previous = previous,
			current = current,
		}
		if #undoStack > 100 then
			table.remove(undoStack, 1)
		end
		redoStack = {}
	end)

	local function applyValue(element, value)
		OVX.applying = true
		element.restore(value)
		task.defer(function()
			OVX.applying = false
		end)
	end

	function OVX.undo()
		local action = undoStack[#undoStack]
		if not action then
			OVX.notify("info", "nothing to undo")
			return
		end
		table.remove(undoStack)
		redoStack[#redoStack + 1] = action
		applyValue(action.element, action.previous)
		OVX.notify("info", "undo", action.element.name)
	end

	function OVX.redo()
		local action = redoStack[#redoStack]
		if not action then
			OVX.notify("info", "nothing to redo")
			return
		end
		table.remove(redoStack)
		undoStack[#undoStack + 1] = action
		applyValue(action.element, action.current)
		OVX.notify("info", "redo", action.element.name)
	end

	------------------------------------------------------- favourites / pins
	function OVX.toggleFavourite(flag)
		local list = OVX.data.favourites
		local index = table.find(list, flag)
		if index then
			table.remove(list, index)
			OVX.notify("info", "removed from favourites")
		else
			table.insert(list, flag)
			OVX.notify("success", "added to favourites")
		end
		OVX.save()
		OVX.emit("favourites:changed")
	end

	function OVX.togglePinned(flag)
		local list = OVX.data.pinned
		local index = table.find(list, flag)
		if index then
			table.remove(list, index)
			OVX.notify("info", "unpinned")
		else
			table.insert(list, flag)
			OVX.notify("success", "pinned")
		end
		OVX.save()
		OVX.emit("pinned:changed")
	end

	function OVX.favouriteEntries()
		local list = {}
		for _, flag in ipairs(OVX.data.favourites) do
			local entry = OVX.elementByFlag[flag]
			if entry then
				table.insert(list, entry)
			end
		end
		return list
	end

	function OVX.recentEntries()
		local list = {}
		for _, flag in ipairs(OVX.data.recent) do
			local entry = OVX.elementByFlag[flag]
			if entry then
				table.insert(list, entry)
			end
		end
		return list
	end

	function OVX.pinnedEntries()
		local list = {}
		for _, flag in ipairs(OVX.data.pinned) do
			local entry = OVX.elementByFlag[flag]
			if entry then
				table.insert(list, entry)
			end
		end
		return list
	end

	------------------------------------------------------- dynamic list UI
	-- Renders a list of entries (favourites / recent / pinned) inside a
	-- section, rebuilt whenever the underlying data changes.
	--
	-- The rows live in their own frame inside the section so re-rendering
	-- never removes the controls the library put there.
	local dynamicLists = {}

	local function clearHolder(holder)
		for _, child in ipairs(holder:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
	end

	local function renderDynamicList(spec)
		local holder = spec.holder
		if not holder then
			return
		end

		clearHolder(holder)

		local entries = spec.provider()
		if #entries == 0 then
			OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				Text = spec.empty or "nothing here yet",
				TextColor3 = OVX.colors.muted,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				Size = UDim2.new(1, -8, 0, 18),
				Parent = holder,
			})
			return
		end

		for index, entry in ipairs(entries) do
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

			OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				Text = entry.name,
				TextColor3 = OVX.colors.text,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.new(0, 10, 0, 2),
				Size = UDim2.new(1, -110, 0, 16),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = row,
			})

			local hint = OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				Text = entry.section,
				TextColor3 = OVX.colors.muted,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Right,
				Size = UDim2.new(0, 92, 0, 16),
				Position = UDim2.new(1, -102, 0, 3),
				Parent = row,
			})

			OVX.connect(row.MouseEnter, function()
				OVX.tween(row, { BackgroundColor3 = Color3.fromRGB(32, 32, 42) }, 0.14)
				hint.TextColor3 = ACCENT
			end)
			OVX.connect(row.MouseLeave, function()
				OVX.tween(row, { BackgroundColor3 = Color3.fromRGB(22, 22, 30) }, 0.14)
				hint.TextColor3 = OVX.colors.muted
			end)

			OVX.connect(row.MouseButton1Click, function()
				OVX.focus(entry)
			end)
		end
	end

	function OVX.mountDynamicList(section, provider, emptyText)
		local holder = OVX.make("Frame", {
			Name = "OVXListHolder",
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

		local spec = {
			holder = holder,
			provider = provider,
			empty = emptyText,
		}
		table.insert(dynamicLists, spec)
		renderDynamicList(spec)
		return spec
	end

	OVX.on("favourites:changed", function()
		for _, spec in ipairs(dynamicLists) do
			renderDynamicList(spec)
		end
	end)

	OVX.on("element:changed", function()
		for _, spec in ipairs(dynamicLists) do
			renderDynamicList(spec)
		end
	end)

	---------------------------------------------------------- keyboard hooks
	OVX.connect(UserInputService.InputBegan, function(input, processed)
		if processed then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end

		local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
			or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
		local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
			or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)

		if ctrl and input.KeyCode == Enum.KeyCode.K then
			if overlay and overlay.Visible then
				closeOverlay()
			else
				OVX.openOverlay("palette")
			end
			return
		end

		if ctrl and input.KeyCode == Enum.KeyCode.F then
			if overlay and overlay.Visible then
				closeOverlay()
			else
				OVX.openOverlay("search")
			end
			return
		end

		-- Ctrl+Shift+Z has to be tested before plain Ctrl+Z, otherwise the
		-- redo shortcut would be swallowed by the undo branch.
		if ctrl and shift and input.KeyCode == Enum.KeyCode.Z then
			OVX.redo()
			return
		end

		if ctrl and input.KeyCode == Enum.KeyCode.Z then
			OVX.undo()
			return
		end

		if ctrl and input.KeyCode == Enum.KeyCode.Y then
			OVX.redo()
			return
		end

		if overlay and overlay.Visible then
			if input.KeyCode == Enum.KeyCode.Escape then
				closeOverlay()
			elseif input.KeyCode == Enum.KeyCode.Down then
				overlayIndex = math.min(#overlayEntries, overlayIndex + 1)
				renderResults()
			elseif input.KeyCode == Enum.KeyCode.Up then
				overlayIndex = math.max(1, overlayIndex - 1)
				renderResults()
			elseif input.KeyCode == Enum.KeyCode.Return then
				local entry = overlayEntries[overlayIndex]
				if entry then
					runEntry(entry)
				end
			end
		end
	end)

	return OVX
end
