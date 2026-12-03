--[[
	OVX interface layer — tooltips, notifications, context menus, HUD and the
	custom cursor.

	Everything here is built on top of the existing vaderpaste library: the
	overlays live in the library's own ScreenGui, use its font and accent
	colour, and every control is wired to a real action.
]]

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")

return function(ctx)
	local library = ctx.library
	local OVX = ctx.ovx
	local flags = ctx.flags

	local ACCENT = OVX.colors.accent

	local function font()
		return library.font or Enum.Font.Gotham
	end

	------------------------------------------------------------------ tooltip
	local tooltip
	local tooltipTitle
	local tooltipBody
	local tooltipValue
	local tooltipToken = 0

	local function ensureTooltip()
		if tooltip then
			return tooltip
		end

		tooltip = OVX.make("Frame", {
			Name = "OVXTooltip",
			BackgroundColor3 = Color3.fromRGB(14, 14, 20),
			BorderColor3 = Color3.fromRGB(40, 40, 52),
			BorderSizePixel = 1,
			Size = UDim2.fromOffset(220, 40),
			AutomaticSize = Enum.AutomaticSize.Y,
			Visible = false,
			Active = false,
			ZIndex = 900,
			Parent = library.gui,
		})

		local accent = OVX.make("Frame", {
			BackgroundColor3 = ACCENT,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 2, 1, 0),
			ZIndex = 901,
			Parent = tooltip,
		})

		local padding = OVX.make("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 7),
			PaddingBottom = UDim.new(0, 7),
			Parent = tooltip,
		})

		local column = OVX.make("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 28)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 18)),
			}),
			Rotation = 90,
			Parent = tooltip,
		})

		tooltipTitle = OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = "",
			TextColor3 = OVX.colors.text,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, -2, 0, 15),
			TextWrapped = true,
			ZIndex = 901,
			Parent = tooltip,
		})

		tooltipBody = OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = "",
			TextColor3 = OVX.colors.muted,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Size = UDim2.new(1, -2, 0, 12),
			TextWrapped = true,
			Visible = false,
			ZIndex = 901,
			Parent = tooltip,
		})

		tooltipValue = OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = "",
			TextColor3 = ACCENT,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, -2, 0, 13),
			TextWrapped = true,
			Visible = false,
			ZIndex = 901,
			Parent = tooltip,
		})

		return tooltip
	end

	local function hideTooltip()
		tooltipToken = tooltipToken + 1
		if tooltip then
			tooltip.Visible = false
		end
	end

	local function showTooltip(entry, instance)
		ensureTooltip()

		local text = entry.tooltip
		if not text or text == "" then
			text = entry.name
		end

		tooltipTitle.Text = entry.name
		tooltipTitle.Visible = true

		if text ~= entry.name then
			tooltipBody.Text = text
			tooltipBody.Visible = true
		else
			tooltipBody.Visible = false
		end

		if OVX.settings.tooltip_values and entry.flag then
			local value = flags[entry.flag]
			if value ~= nil then
				tooltipValue.Text = "value: " .. OVX.valueToString(entry.kind, value)
				tooltipValue.Visible = true
			else
				tooltipValue.Visible = false
			end
		else
			tooltipValue.Visible = false
		end

		tooltip.Visible = true

		local screen = UserInputService:GetMouseLocation()
		local guiPoint = library.gui:GetGuiObjectAtPosition(screen)
		local position = Vector2.new(0, 0)

		if instance and instance.Parent and instance:IsA("GuiObject") then
			local absolute = instance.AbsolutePosition
			local size = instance.AbsoluteSize
			position = Vector2.new(absolute.X, absolute.Y + size.Y + 6)
		elseif guiPoint then
			position = Vector2.new(guiPoint.AbsolutePosition.X, guiPoint.AbsolutePosition.Y + 20)
		else
			position = Vector2.new(screen.X + 14, screen.Y + 14)
		end

		local camera = workspace.CurrentCamera
		local view = camera and camera.ViewportSize or Vector2.new(1920, 1080)
		local width = tooltip.AbsoluteSize.X
		local height = tooltip.AbsoluteSize.Y

		if position.X + width > view.X - 8 then
			position = Vector2.new(view.X - width - 8, position.Y)
		end
		if position.Y + height > view.Y - 8 then
			position = Vector2.new(position.X, math.max(8, view.Y - height - 8))
		end

		tooltip.Position = UDim2.fromOffset(math.max(8, position.X), math.max(8, position.Y))
	end

	OVX.attachTooltip = function(entry)
		local instance = entry.instance
		if not instance or not instance:IsA("GuiObject") then
			return
		end

		OVX.connect(instance.MouseEnter, function()
			local token = tooltipToken + 1
			tooltipToken = token
			task.delay(OVX.settings.tooltip_delay, function()
				if tooltipToken == token and not OVX.tooltipSuppressed then
					showTooltip(entry, instance)
				end
			end)
		end)

		OVX.connect(instance.MouseLeave, function()
			hideTooltip()
		end)
	end

	------------------------------------------------------------- notifications
	local notificationStack = {}

	local SOUNDS = {
		success = "rbxasset://sounds/electronicpingshort.wav",
		warning = "rbxasset://sounds/impact_water.mp3",
		error = "rbxasset://sounds/uuhhh.mp3",
		info = "rbxasset://sounds/switch.wav",
	}

	local function playNotificationSound(kind)
		if not OVX.settings.notification_sound then
			return
		end
		local id = SOUNDS[kind]
		if not id then
			return
		end
		pcall(function()
			local sound = OVX.track(Instance.new("Sound"))
			sound.SoundId = id
			sound.Volume = 0.35
			sound.Parent = SoundService
			sound:Play()
			OVX.connect(sound.Ended, function()
				sound:Destroy()
			end)
		end)
	end

	local function layoutNotifications()
		local offset = 0
		for _, item in ipairs(notificationStack) do
			OVX.tween(item.frame, {
				Position = UDim2.new(1, -20, 0, 20 + offset),
			}, 0.25)
			offset = offset + item.frame.AbsoluteSize.Y + 8
		end
	end

	function OVX.notify(kind, title, body, duration)
		if OVX.settings.notifications == false then
			return nil
		end

		kind = kind or "info"
		local color = OVX.colors[kind] or OVX.colors.info

		local frame = OVX.make("Frame", {
			Name = "OVXNotification",
			BackgroundColor3 = Color3.fromRGB(18, 18, 25),
			BorderColor3 = Color3.fromRGB(44, 44, 56),
			BorderSizePixel = 1,
			Size = UDim2.fromOffset(268, 54),
			Position = UDim2.new(1, 40, 0, 20),
			AnchorPoint = Vector2.new(1, 0),
			Visible = false,
			ZIndex = 800,
			Parent = library.gui,
		})

		local bar = OVX.make("Frame", {
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 3, 1, 0),
			ZIndex = 801,
			Parent = frame,
		})

		local titleLabel = OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = tostring(title or kind),
			TextColor3 = color,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.new(0, 14, 0, 8),
			Size = UDim2.new(1, -26, 0, 15),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 801,
			Parent = frame,
		})

		local bodyLabel = OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = tostring(body or ""),
			TextColor3 = OVX.colors.muted,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			Position = UDim2.new(0, 14, 0, 25),
			Size = UDim2.new(1, -26, 1, -30),
			ZIndex = 801,
			Parent = frame,
		})

		local glow = OVX.make("ImageLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = "http://www.roblox.com/asset/?id=18245826428",
			ImageColor3 = color,
			ImageTransparency = 0.85,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79)),
			Size = UDim2.new(1, 30, 1, 30),
			Position = UDim2.new(0, -15, 0, -15),
			ZIndex = 799,
			Parent = frame,
		})

		table.insert(notificationStack, { frame = frame })

		frame.Visible = true
		OVX.tween(frame, {
			Position = UDim2.new(1, -20, 0, 20),
		}, 0.25)
		layoutNotifications()

		local item = notificationStack[#notificationStack]

		local function dismiss()
			if not frame.Parent then
				return
			end
			OVX.tween(frame, {
				Position = UDim2.new(1, 40, 0, frame.Position.Y.Offset),
				BackgroundTransparency = 1,
			}, 0.2)
			task.delay(0.22, function()
				for index, entry in ipairs(notificationStack) do
					if entry.frame == frame then
						table.remove(notificationStack, index)
						break
					end
				end
				frame:Destroy()
				layoutNotifications()
			end)
		end

		item.dismiss = dismiss

		playNotificationSound(kind)

		local life = duration or OVX.settings.notification_duration
		task.delay(life, dismiss)

		OVX.emit("notification", kind, title, body)
		return frame
	end

	------------------------------------------------------------ context menu
	local contextMenu

	local function closeContextMenu()
		if contextMenu then
			contextMenu:Destroy()
			contextMenu = nil
		end
	end

	local function menuRow(parent, label, callback, accent)
		local row = OVX.make("TextButton", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = label,
			TextColor3 = accent and ACCENT or OVX.colors.text,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, -12, 0, 20),
			Position = UDim2.new(0, 6, 0, 4),
			AutoButtonColor = false,
			Parent = parent,
		})

		OVX.connect(row.MouseEnter, function()
			OVX.tween(row, { BackgroundColor3 = Color3.fromRGB(38, 38, 50) }, 0.12)
		end)
		OVX.connect(row.MouseLeave, function()
			OVX.tween(row, { BackgroundColor3 = Color3.fromRGB(28, 28, 38) }, 0.12)
		end)
		OVX.connect(row.MouseButton1Click, function()
			closeContextMenu()
			callback()
		end)

		return row
	end

	-- Generic popup menu. `items` is a list of
	--   { "label", callback, accent? }
	-- and the optional title is rendered as a dimmed header row.
	local function buildMenu(title, items, screenPosition)
		closeContextMenu()

		screenPosition = screenPosition or UserInputService:GetMouseLocation()

		contextMenu = OVX.make("Frame", {
			Name = "OVXContextMenu",
			BackgroundColor3 = Color3.fromRGB(18, 18, 25),
			BorderColor3 = Color3.fromRGB(46, 46, 58),
			BorderSizePixel = 1,
			Size = UDim2.fromOffset(196, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = UDim2.fromOffset(screenPosition.X + 4, screenPosition.Y + 4),
			Visible = true,
			Active = true,
			ZIndex = 950,
			Parent = library.gui,
		})

		local layout = OVX.make("UIListLayout", {
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = contextMenu,
		})

		local padding = OVX.make("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 4),
			Parent = contextMenu,
		})

		local order = 0

		if title and title ~= "" then
			order = order + 1
			local header = OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				Text = tostring(title),
				TextColor3 = OVX.colors.muted,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				Size = UDim2.new(1, -12, 0, 18),
				Position = UDim2.new(0, 6, 0, 3),
				LayoutOrder = order,
				ZIndex = 951,
				Parent = contextMenu,
			})

			local underline = OVX.make("Frame", {
				BackgroundColor3 = Color3.fromRGB(42, 42, 54),
				BorderSizePixel = 0,
				Size = UDim2.new(1, -16, 0, 1),
				Position = UDim2.new(0, 8, 0, 21),
				LayoutOrder = order,
				ZIndex = 951,
				Parent = contextMenu,
			})
		end

		for _, item in ipairs(items or {}) do
			local label = item[1]
			local callback = item[2]
			local accent = item[3]
			if label and callback then
				order = order + 1
				local row = menuRow(contextMenu, label, callback, accent)
				row.LayoutOrder = order
			end
		end

		-- keep it on screen
		task.defer(function()
			local camera = workspace.CurrentCamera
			local view = camera and camera.ViewportSize or Vector2.new(1920, 1080)
			if contextMenu then
				if contextMenu.AbsolutePosition.X + contextMenu.AbsoluteSize.X > view.X - 6 then
					contextMenu.Position = UDim2.fromOffset(
						math.max(6, screenPosition.X - contextMenu.AbsoluteSize.X - 8),
						screenPosition.Y + 4
					)
				end
				if contextMenu.AbsolutePosition.Y + contextMenu.AbsoluteSize.Y > view.Y - 6 then
					contextMenu.Position = UDim2.fromOffset(
						contextMenu.Position.X.Offset,
						math.max(6, view.Y - contextMenu.AbsoluteSize.Y - 8)
					)
				end
			end
		end)

		return contextMenu
	end

	OVX.openMenu = buildMenu

	function OVX.openContextMenu(entry, screenPosition)
		local items = {}
		local function copy(text)
			pcall(function()
				setclipboard(tostring(text))
			end)
			OVX.notify("info", "copied", tostring(text))
		end

		table.insert(items, { "copy setting name", function()
			copy(entry.name)
		end })

		if entry.flag then
			table.insert(items, { "copy current value", function()
				copy(OVX.valueToString(entry.kind, flags[entry.flag]))
			end })

			table.insert(items, { "reset to default", function()
				OVX.applying = true
				entry.restore(entry.default)
				task.defer(function()
					OVX.applying = false
				end)
				OVX.notify("success", "reset", entry.name .. " restored to default")
			end })

			local isFavourite = table.find(OVX.data.favourites, entry.flag) ~= nil
			table.insert(items, { isFavourite and "remove from favourites" or "add to favourites", function()
				OVX.toggleFavourite(entry.flag)
			end, isFavourite })

			local isPinned = table.find(OVX.data.pinned, entry.flag) ~= nil
			table.insert(items, { isPinned and "unpin setting" or "pin setting", function()
				OVX.togglePinned(entry.flag)
			end, isPinned })

			if entry.kind == "keybind" then
				table.insert(items, { "clear keybind", function()
					OVX.applying = true
					entry.restore({ key = "...", mode = "toggle" })
					task.defer(function()
						OVX.applying = false
					end)
					OVX.notify("info", "keybind cleared", entry.name)
				end })
			end

			table.insert(items, { "copy flag", function()
				copy(entry.flag)
			end })
		end

		return buildMenu(entry.name, items, screenPosition)
	end

	---------------------------------------------------------------- confirm
	-- A small modal that asks before anything destructive happens.
	local confirmDialog

	function OVX.confirm(title, message, onConfirm, onCancel)
		if confirmDialog then
			confirmDialog:Destroy()
			confirmDialog = nil
		end

		local backdrop = OVX.make("Frame", {
			Name = "OVXConfirm",
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			Visible = true,
			Active = true,
			ZIndex = 960,
			Parent = library.gui,
		})

		local panel = OVX.make("Frame", {
			BackgroundColor3 = Color3.fromRGB(20, 20, 27),
			BorderColor3 = Color3.fromRGB(48, 48, 62),
			BorderSizePixel = 1,
			Size = UDim2.fromOffset(320, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Active = true,
			ZIndex = 961,
			Parent = backdrop,
		})

		local layout = OVX.make("UIListLayout", {
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = panel,
		})

		local padding = OVX.make("UIPadding", {
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 12),
			Parent = panel,
		})

		OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = tostring(title or "are you sure?"),
			TextColor3 = ACCENT,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, 0, 0, 18),
			LayoutOrder = 0,
			ZIndex = 962,
			Parent = panel,
		})

		OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = tostring(message or ""),
			TextColor3 = OVX.colors.text,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, 0, 0, 34),
			LayoutOrder = 1,
			ZIndex = 962,
			Parent = panel,
		})

		local function finish(callback)
			backdrop:Destroy()
			if confirmDialog == backdrop then
				confirmDialog = nil
			end
			if callback then
				callback()
			end
		end

		local function confirmButton(label, callback, order)
			local button = OVX.make("TextButton", {
				BackgroundColor3 = Color3.fromRGB(38, 38, 50),
				BorderSizePixel = 0,
				FontFace = font(),
				Text = label,
				TextColor3 = OVX.colors.text,
				TextSize = 12,
				Size = UDim2.new(1, 0, 0, 24),
				LayoutOrder = order,
				ZIndex = 962,
				Parent = panel,
			})

			OVX.connect(button.MouseButton1Click, function()
				finish(callback)
			end)
		end

		confirmButton("cancel", onCancel, 2)
		confirmButton("confirm", onConfirm, 3)

		confirmDialog = backdrop
		return backdrop
	end

	OVX.closeConfirm = function()
		if confirmDialog then
			confirmDialog:Destroy()
			confirmDialog = nil
		end
	end

	-------------------------------------------------------------------- HUD
	local hud
	local hudFps
	local hudTimer
	local hudStatus

	local function buildHud()
		if hud then
			return hud
		end

		hud = OVX.make("Frame", {
			Name = "OVXHud",
			BackgroundColor3 = Color3.fromRGB(16, 16, 22),
			BorderColor3 = Color3.fromRGB(42, 42, 54),
			BorderSizePixel = 1,
			Size = UDim2.fromOffset(188, 54),
			Position = UDim2.new(0, 20, 1, -20),
			AnchorPoint = Vector2.new(0, 1),
			Visible = false,
			ZIndex = 700,
			Parent = library.gui,
		})

		hudFps = OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = "0 fps",
			TextColor3 = OVX.colors.text,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.new(0, 10, 0, 6),
			Size = UDim2.new(1, -20, 0, 14),
			ZIndex = 701,
			Parent = hud,
		})

		hudTimer = OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = "00:00:00",
			TextColor3 = OVX.colors.muted,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.new(0, 10, 0, 22),
			Size = UDim2.new(1, -20, 0, 14),
			ZIndex = 701,
			Parent = hud,
		})

		hudStatus = OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = "ready",
			TextColor3 = ACCENT,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.new(0, 10, 0, 38),
			Size = UDim2.new(1, -20, 0, 14),
			ZIndex = 701,
			Parent = hud,
		})

		local dot = OVX.make("Frame", {
			BackgroundColor3 = ACCENT,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(6, 6),
			Position = UDim2.new(1, -16, 0, 9),
			ZIndex = 701,
			Parent = hud,
		})

		OVX.hudDot = dot
		return hud
	end

	local frames = 0
	local fpsTimer = 0
	local sessionStart = tick()

	OVX.connect(RunService.Heartbeat, function(delta)
		frames = frames + 1
		fpsTimer = fpsTimer + delta
		if fpsTimer >= 0.5 then
			if hud and hud.Visible then
				local fps = math.floor(frames / fpsTimer)
				hudFps.Text = string.format("%d fps", fps)
				hudFps.TextColor3 = fps >= 50 and OVX.colors.success
					or (fps >= 30 and OVX.colors.warning or OVX.colors.error)
				frames = 0
				fpsTimer = 0
			else
				frames = 0
				fpsTimer = 0
			end
		end
	end)

	function OVX.setHudVisible(visible)
		buildHud()
		OVX.hudVisible = visible and true or false
		hud.Visible = OVX.hudVisible
	end

	function OVX.setHudStatus(text)
		buildHud()
		hudStatus.Text = tostring(text)
	end

	function OVX.updateSessionTimer()
		buildHud()
		local elapsed = math.floor(tick() - sessionStart)
		local hours = math.floor(elapsed / 3600)
		local minutes = math.floor((elapsed % 3600) / 60)
		local seconds = elapsed % 60
		hudTimer.Text = string.format("%02d:%02d:%02d", hours, minutes, seconds)
	end

	task.spawn(function()
		while OVX.running() do
			task.wait(1)
			if hud and hud.Visible then
				OVX.updateSessionTimer()
			end
		end
	end)

	----------------------------------------------------------- custom cursor
	local cursor
	local cursorCore
	local cursorRing
	local cursorHover = false
	local cursorDown = false

	local function buildCursor()
		if cursor then
			return cursor
		end

		cursor = OVX.make("Frame", {
			Name = "OVXCursor",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(22, 22),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Visible = false,
			ZIndex = 1000,
			Parent = library.gui,
		})

		cursorCore = OVX.make("Frame", {
			BackgroundColor3 = Color3.fromRGB(235, 235, 245),
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(5, 5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ZIndex = 1001,
			Parent = cursor,
		})

		cursorRing = OVX.make("Frame", {
			BackgroundTransparency = 1,
			BorderColor3 = ACCENT,
			BorderSizePixel = 1,
			Size = UDim2.fromOffset(16, 16),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ZIndex = 1000,
			Parent = cursor,
		})

		return cursor
	end

	local function isOverUI()
		local mouse = UserInputService:GetMouseLocation()
		local objects = GuiService:GetGuiObjectsAtLocation(mouse)
		for _, object in ipairs(objects) do
			if object:IsA("GuiButton") or object:IsA("TextBox") then
				return true
			end
		end
		return false
	end

	OVX.connect(RunService.RenderStepped, function()
		if not OVX.settings.custom_cursor then
			if cursor then
				cursor.Visible = false
			end
			return
		end

		buildCursor()
		cursor.Visible = true

		local mouse = UserInputService:GetMouseLocation()
		cursor.Position = UDim2.fromOffset(mouse.X, mouse.Y)

		local hovering = isOverUI()
		if hovering ~= cursorHover then
			cursorHover = hovering
			OVX.tween(cursorRing, {
				Size = UDim2.fromOffset(hovering and 24 or 16, hovering and 24 or 16),
				BorderTransparency = hovering and 0.1 or 0.55,
			}, 0.16)
			OVX.tween(cursorCore, {
				BackgroundColor3 = hovering and ACCENT or Color3.fromRGB(235, 235, 245),
			}, 0.16)
		end

		local scale = cursorDown and 0.7 or 1
		cursorCore.Size = UDim2.fromOffset(5 * scale, 5 * scale)
	end)

	OVX.connect(UserInputService.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			cursorDown = true
		end
	end)

	OVX.connect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			cursorDown = false
		end
	end)

	OVX.setCursorEnabled = function(enabled)
		UserInputService.MouseIconEnabled = not enabled
		if cursor then
			cursor.Visible = enabled
		end
	end

	------------------------------------------------------------------- wiring
	OVX.on("element:added", function(entry)
		OVX.attachTooltip(entry)

		local instance = entry.instance
		if instance and instance:IsA("GuiObject") then
			instance.Active = true
			OVX.connect(instance.InputBegan, function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton2 then
					local screen = UserInputService:GetMouseLocation()
					OVX.openContextMenu(entry, screen)
				end
			end)
		end
	end)

	OVX.on("focus", function()
		hideTooltip()
	end)

	return OVX
end
