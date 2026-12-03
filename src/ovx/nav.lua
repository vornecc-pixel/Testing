--[[
	OVX navigation — optional sidebar with animated active indicator, smooth
	tab transitions, collapsible sections, last-tab memory and quick switching.

	The sidebar is additive: the library's original tab bar stays exactly where
	it is and keeps working. The rail can be collapsed to icons only.
]]

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

return function(ctx)
	local library = ctx.library
	local window = ctx.window
	local OVX = ctx.ovx

	local ACCENT = OVX.colors.accent
	local SIDEBAR_WIDTH = 172
	local COMPACT_WIDTH = 46

	local function font()
		return library.font or Enum.Font.Gotham
	end

	------------------------------------------------------------------ helpers
	local function childFrames(parent)
		local list = {}
		if not parent then
			return list
		end
		for _, child in ipairs(parent:GetChildren()) do
			if child:IsA("Frame") then
				table.insert(list, child)
			end
		end
		return list
	end

	local function windowParts()
		-- the library publishes the frame of the window, `library.main_frame`
		-- holds the player list first
		local frame = window and window.frame
		if not frame and library.main_frame then
			frame = library.main_frame[#library.main_frame]
		end
		if not frame then
			return nil, nil
		end
		local inner = (window and window.inner) or childFrames(frame)[1]
		local main = (window and window.main) or (inner and childFrames(inner)[1])
		return inner, main
	end

	------------------------------------------------------------------ sidebar
	local sidebar
	local buttonsHolder
	local indicator
	local buttons = {}
	local order = {}
	local dragging = nil

	local function iconFor(index)
		-- simple geometric marks so no icon font is required
		local holder = OVX.make("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(12, 12),
			Parent = nil,
		})

		if index % 4 == 1 then
			local shape = OVX.make("Frame", {
				BackgroundColor3 = Color3.fromRGB(190, 190, 205),
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(9, 9),
				Position = UDim2.fromOffset(1, 1),
				Rotation = 45,
				Parent = holder,
			})
			return holder
		elseif index % 4 == 2 then
			local shape = OVX.make("Frame", {
				BackgroundColor3 = Color3.fromRGB(190, 190, 205),
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(9, 9),
				Position = UDim2.fromOffset(1, 1),
				Parent = holder,
			})
			return holder
		elseif index % 4 == 3 then
			local shape = OVX.make("Frame", {
				BackgroundColor3 = Color3.fromRGB(190, 190, 205),
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(9, 9),
				Position = UDim2.fromOffset(1, 1),
				Parent = holder,
			})
			OVX.make("Frame", {
				BackgroundColor3 = Color3.fromRGB(24, 24, 32),
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(4, 4),
				Position = UDim2.fromOffset(2, 2),
				Parent = shape,
			})
			return holder
		end

		local shape = OVX.make("Frame", {
			BackgroundColor3 = Color3.fromRGB(190, 190, 205),
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(9, 9),
			Position = UDim2.fromOffset(1, 1),
			Parent = holder,
		})
		OVX.make("Frame", {
			BackgroundColor3 = Color3.fromRGB(24, 24, 32),
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(5, 2),
			Position = UDim2.fromOffset(1, 3),
			Parent = shape,
		})
		return holder
	end

	local function buildSidebar()
		if sidebar then
			return sidebar
		end

		local inner, main = windowParts()
		if not inner or not main then
			return nil
		end

		sidebar = OVX.make("Frame", {
			Name = "OVXSidebar",
			BackgroundColor3 = Color3.fromRGB(11, 11, 16),
			BorderColor3 = Color3.fromRGB(30, 30, 40),
			BorderSizePixel = 0,
			Size = UDim2.new(0, 0, 1, -4),
			Position = UDim2.new(0, 0, 0, 2),
			Visible = false,
			ClipsDescendants = true,
			ZIndex = 3,
			Parent = inner,
		})

		-- The buttons live in their own frame: the active indicator has to be
		-- positioned by hand, so it must stay outside of the list layout.
		buttonsHolder = OVX.make("Frame", {
			Name = "OVXSidebarButtons",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ClipsDescendants = true,
			ZIndex = 4,
			Parent = sidebar,
		})

		local layout = OVX.make("UIListLayout", {
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = buttonsHolder,
		})

		local padding = OVX.make("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
			Parent = buttonsHolder,
		})

		indicator = OVX.make("Frame", {
			BackgroundColor3 = ACCENT,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 2, 0, 22),
			Position = UDim2.new(0, 2, 0, 4),
			Visible = false,
			ZIndex = 6,
			Parent = sidebar,
		})

		local glow = OVX.make("ImageLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = "http://www.roblox.com/asset/?id=18245826428",
			ImageColor3 = ACCENT,
			ImageTransparency = 0.75,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79)),
			Size = UDim2.new(0, 40, 0, 40),
			Position = UDim2.new(0, -19, 0, -9),
			ZIndex = 5,
			Parent = indicator,
		})

		OVX.sidebarGlow = glow

		OVX.sidebarMain = main
		OVX.sidebarInner = inner
		return sidebar
	end

	local function sidebarButton(tab, index)
		local button = OVX.make("TextButton", {
			BackgroundColor3 = Color3.fromRGB(20, 20, 28),
			BorderSizePixel = 0,
			FontFace = font(),
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.new(1, -4, 0, 26),
			LayoutOrder = index,
			ZIndex = 4,
			Parent = buttonsHolder,
		})

		local icon = iconFor(index)
		icon.Position = UDim2.new(0, 10, 0, 7)
		icon.ZIndex = 5
		icon.Parent = button

		local label = OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = string.upper(tostring(tab.name)),
			TextColor3 = OVX.colors.muted,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.new(0, 30, 0, 5),
			Size = UDim2.new(1, -36, 0, 16),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
			Parent = button,
		})

		OVX.connect(button.MouseEnter, function()
			OVX.tween(button, { BackgroundColor3 = Color3.fromRGB(30, 30, 42) }, 0.15)
			OVX.tween(label, { TextColor3 = OVX.colors.text }, 0.15)
			OVX.setSidebarTooltip(tab.name)
		end)

		OVX.connect(button.MouseLeave, function()
			OVX.tween(button, { BackgroundColor3 = Color3.fromRGB(20, 20, 28) }, 0.15)
			OVX.tween(label, { TextColor3 = OVX.colors.muted }, 0.15)
		end)

		OVX.connect(button.MouseButton1Click, function()
			if dragging and dragging.moved then
				-- the pointer was used to reorder the rail, not to switch tabs
				return
			end
			OVX.openTab(tab)
		end)

		OVX.connect(button.MouseButton1Down, function()
			OVX.startSidebarDrag(tab, button)
		end)

		button.__ovxTab = tab
		button.__ovxLabel = label
		button.__ovxIcon = icon

		table.insert(buttons, button)
		return button
	end

	local function layoutSidebar()
		local inner, main = windowParts()
		if not sidebar or not main then
			return
		end

		local target = OVX.settings.sidebar_collapsed and COMPACT_WIDTH or SIDEBAR_WIDTH
		local visible = OVX.settings.sidebar

		OVX.tween(sidebar, {
			Size = UDim2.new(0, visible and target or 0, 1, -4),
		}, 0.25)

		OVX.tween(main, {
			Position = UDim2.new(0, visible and target or 0, 0, 2),
			Size = UDim2.new(1, visible and -(target + 2) or -4, 1, -4),
		}, 0.25)

		for _, button in ipairs(buttons) do
			local label = button.__ovxLabel
			local icon = button.__ovxIcon
			local compact = OVX.settings.sidebar_collapsed
			OVX.tween(label, { Position = UDim2.new(0, compact and 24 or 30, 0, 5) }, 0.2)
			OVX.tween(icon, { Position = UDim2.new(0, compact and 6 or 10, 0, 7) }, 0.2)
			label.TextTransparency = compact and 1 or 0
		end
	end

	local function moveIndicator(button)
		if not indicator or not button or not sidebar then
			return
		end

		local offset = button.AbsolutePosition.Y - sidebar.AbsolutePosition.Y
		if offset < 0 then
			offset = button.Position.Y.Offset
		end

		indicator.Visible = true
		indicator.Size = UDim2.new(0, 2, 0, math.max(14, button.AbsoluteSize.Y - 4))
		OVX.tween(indicator, {
			Position = UDim2.new(0, 2, 0, offset),
		}, 0.22)
	end

	function OVX.openTab(tab)
		if not tab then
			return
		end

		-- `open_tab` is wrapped by the core module, so opening a tab always
		-- emits "tab:opened" no matter who triggered it.
		if tab.open_tab then
			tab.open_tab()
		end

		OVX.settings.last_tab = tab.name
		OVX.save()

		for _, button in ipairs(buttons) do
			if button.__ovxTab == tab then
				moveIndicator(button)
				OVX.tween(button.__ovxLabel, { TextColor3 = OVX.colors.text }, 0.15)
			else
				OVX.tween(button.__ovxLabel, { TextColor3 = OVX.colors.muted }, 0.15)
			end
		end
	end

	function OVX.setSidebar(visible)
		OVX.settings.sidebar = visible and true or false
		OVX.save()
		layoutSidebar()
	end

	function OVX.toggleSidebar()
		OVX.setSidebar(not OVX.settings.sidebar)
	end

	-- `force` sets the collapsed state explicitly, otherwise it is toggled.
	function OVX.collapseSidebar(force)
		if force == nil then
			OVX.settings.sidebar_collapsed = not OVX.settings.sidebar_collapsed
		else
			OVX.settings.sidebar_collapsed = force and true or false
		end
		OVX.save()
		layoutSidebar()
	end

	-- drag to reorder the rail
	function OVX.startSidebarDrag(tab, button)
		local mouse = UserInputService:GetMouseLocation()
		dragging = {
			tab = tab,
			button = button,
			moved = false,
			startX = mouse.X,
			startY = mouse.Y,
			index = nil,
		}
	end

	local function applySidebarOrder()
		for index, button in ipairs(buttons) do
			button.LayoutOrder = index
		end
	end

	OVX.connect(RunService.RenderStepped, function()
		if not dragging or not sidebar then
			return
		end

		local mouse = UserInputService:GetMouseLocation()
		if not dragging.moved then
			if math.abs(mouse.X - dragging.startX) > 6 or math.abs(mouse.Y - dragging.startY) > 6 then
				dragging.moved = true
			else
				return
			end
		end

		local target = #buttons
		for index, button in ipairs(buttons) do
			if mouse.Y < button.AbsolutePosition.Y + button.AbsoluteSize.Y * 0.5 then
				target = index - 1
				break
			end
		end

		if target < 1 then
			target = 1
		end
		if target > #buttons then
			target = #buttons
		end

		local current = table.find(buttons, dragging.button)
		if current == target then
			return
		end

		table.remove(buttons, current)
		table.insert(buttons, target, dragging.button)

		local tabIndex = table.find(order, dragging.tab)
		if tabIndex then
			table.remove(order, tabIndex)
			table.insert(order, target, dragging.tab)
		end

		applySidebarOrder()
		moveIndicator(dragging.button)
	end)

	OVX.connect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and dragging then
			dragging = nil
		end
	end)

	------------------------------------------------------------------ sections
	local collapsed = {}

	local function toggleSection(sectionCfg)
		if not sectionCfg then
			return
		end
		local key = sectionCfg
		local body = sectionCfg.body
		local holder = sectionCfg.holder
		local header = sectionCfg.instance
		if not body or not holder then
			return
		end

		local inline = header and header.Parent
		local isCollapsed = collapsed[key]

		if not isCollapsed then
			-- remember the laid-out height before collapsing
			sectionCfg.__size = inline and inline.Size or nil
			sectionCfg.__height = inline and inline.AbsoluteSize.Y or 30
		end

		collapsed[key] = not isCollapsed

		if collapsed[key] then
			if inline then
				OVX.tween(inline, { Size = UDim2.new(1, 0, 0, 22) }, 0.2)
			end
			OVX.tween(body, { BackgroundTransparency = 1 }, 0.15)
			task.delay(0.12, function()
				if holder then
					holder.Visible = false
				end
			end)
		else
			if holder then
				holder.Visible = true
			end
			if inline then
				OVX.tween(inline, { Size = sectionCfg.__size or UDim2.new(1, 0, 1, -4) }, 0.22)
			end
			OVX.tween(body, { BackgroundTransparency = 0 }, 0.15)
		end

		OVX.emit("section:collapsed", sectionCfg, collapsed[key])
	end

	OVX.toggleSection = toggleSection

	OVX.on("section:added", function(sectionCfg)
		local header = sectionCfg.instance
		if not header then
			return
		end

		-- the header is a plain label, it has to be made interactive first
		header.Active = true

		local chevron = OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = "-",
			TextColor3 = OVX.colors.muted,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Right,
			Size = UDim2.new(0, 14, 0, 14),
			Position = UDim2.new(1, -18, 0, -1),
			ZIndex = 6,
			Parent = header.Parent,
		})

		sectionCfg.__ovxChevron = chevron

		OVX.connect(header.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				toggleSection(sectionCfg)
			end
		end)

		OVX.connect(header.MouseEnter, function()
			OVX.tween(chevron, { TextColor3 = OVX.colors.text }, 0.15)
		end)
		OVX.connect(header.MouseLeave, function()
			OVX.tween(chevron, { TextColor3 = OVX.colors.muted }, 0.15)
		end)
	end)

	---------------------------------------------------------- keyboard hooks
	OVX.connect(UserInputService.InputBegan, function(input, processed)
		if processed or input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end

		local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
			or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)

		-- Enum items cannot be compared directly, their numeric value is used
		local keyValue = input.KeyCode.Value
		if ctrl and keyValue >= Enum.KeyCode.One.Value and keyValue <= Enum.KeyCode.Five.Value then
			local index = keyValue - Enum.KeyCode.One.Value + 1
			local tab = OVX.tabs[index]
			if tab then
				OVX.openTab(tab)
			end
			return
		end

		if ctrl and input.KeyCode == Enum.KeyCode.B then
			OVX.toggleSidebar()
			return
		end

		if input.KeyCode == Enum.KeyCode.F5 then
			OVX.notify("info", "reload", "use the executor to re-run the script")
		end
	end)

	------------------------------------------------------------------- build
	OVX.on("tab:added", function(tab)
		if not sidebar then
			buildSidebar()
		end
		if not sidebar then
			return
		end
		table.insert(order, tab)
		sidebarButton(tab, #order)
	end)

	OVX.on("tab:opened", function(tab)
		for _, button in ipairs(buttons) do
			if button.__ovxTab == tab then
				moveIndicator(button)
				OVX.tween(button.__ovxLabel, { TextColor3 = OVX.colors.text }, 0.15)
			else
				OVX.tween(button.__ovxLabel, { TextColor3 = OVX.colors.muted }, 0.15)
			end
		end
	end)

	-- sidebar tooltip
	local sidebarTip

	function OVX.setSidebarTooltip(text)
		if not sidebarTip then
			sidebarTip = OVX.make("Frame", {
				BackgroundColor3 = Color3.fromRGB(14, 14, 20),
				BorderColor3 = Color3.fromRGB(44, 44, 56),
				BorderSizePixel = 1,
				Size = UDim2.fromOffset(120, 24),
				Visible = false,
				ZIndex = 950,
				Parent = library.gui,
			})

			local label = OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				Text = "",
				TextColor3 = OVX.colors.text,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.new(0, 8, 0, 4),
				Size = UDim2.new(1, -16, 0, 16),
				ZIndex = 951,
				Parent = sidebarTip,
			})

			sidebarTip.__label = label
		end

		if not text then
			sidebarTip.Visible = false
			return
		end

		sidebarTip.__label.Text = string.upper(text)

		if OVX.settings.sidebar_collapsed ~= true then
			sidebarTip.Visible = false
			return
		end

		local mouse = UserInputService:GetMouseLocation()
		sidebarTip.Position = UDim2.fromOffset(mouse.X + 14, mouse.Y - 12)
		sidebarTip.Visible = true
	end

	return OVX
end
