--[[
	OVX 3D character preview.

	A ViewportFrame based inspector: the live character (or a dummy rig built
	from the account's HumanoidDescription) is rendered on a dark studio stage
	with a turntable platform.

	Supports R6 and R15, clothing, accessories and body parts, automatic
	rotation, drag-to-rotate, wheel zoom, and camera framing that never crops
	the model. Rebuilds itself when the character respawns.

	The preview lives in its own window, not in a tab of the main menu: it
	is opened with the command palette, the button in the misc tab or the
	quick action in the status bar. The window is only built the first time
	it is opened and it stops rendering while it is closed.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

return function(ctx)
	local library = ctx.library
	local window = ctx.window
	local OVX = ctx.ovx
	local LocalPlayer = Players.LocalPlayer

	local ACCENT = Color3.fromRGB(139, 92, 246)

	-------------------------------------------------------------------- rig
	-- Classic (R6) blocky rig, relative to the feet.
	local R6_PARTS = {
		{ "Head", Vector3.new(1, 1, 1), Vector3.new(0, 1.5, 0) },
		{ "Torso", Vector3.new(2, 2, 1), Vector3.new(0, 3, 0) },
		{ "Left Arm", Vector3.new(1, 2, 1), Vector3.new(-1.5, 3, 0) },
		{ "Right Arm", Vector3.new(1, 2, 1), Vector3.new(1.5, 3, 0) },
		{ "Left Leg", Vector3.new(1, 2, 1), Vector3.new(-0.5, 1, 0) },
		{ "Right Leg", Vector3.new(1, 2, 1), Vector3.new(0.5, 1, 0) },
	}

	-- Modern (R15) rig, relative to the feet.
	local R15_PARTS = {
		{ "HumanoidRootPart", Vector3.new(2, 2, 1), Vector3.new(0, 3, 0) },
		{ "Head", Vector3.new(1.2, 1.2, 1.2), Vector3.new(0, 5.6, 0) },
		{ "UpperTorso", Vector3.new(2, 1.2, 1), Vector3.new(0, 4.4, 0) },
		{ "LowerTorso", Vector3.new(2, 1, 1), Vector3.new(0, 3.3, 0) },
		{ "Left Upper Arm", Vector3.new(1, 1.2, 1), Vector3.new(-1.5, 4.4, 0) },
		{ "Left Lower Arm", Vector3.new(1, 1.2, 1), Vector3.new(-1.5, 3.3, 0) },
		{ "Left Hand", Vector3.new(1, 1, 1), Vector3.new(-1.5, 2.3, 0) },
		{ "Right Upper Arm", Vector3.new(1, 1.2, 1), Vector3.new(1.5, 4.4, 0) },
		{ "Right Lower Arm", Vector3.new(1, 1.2, 1), Vector3.new(1.5, 3.3, 0) },
		{ "Right Hand", Vector3.new(1, 1, 1), Vector3.new(1.5, 2.3, 0) },
		{ "Left Upper Leg", Vector3.new(1, 1.2, 1), Vector3.new(-0.5, 2.6, 0) },
		{ "Left Lower Leg", Vector3.new(1, 1.2, 1), Vector3.new(-0.5, 1.4, 0) },
		{ "Left Foot", Vector3.new(1, 1, 1), Vector3.new(-0.5, 0.4, 0) },
		{ "Right Upper Leg", Vector3.new(1, 1.2, 1), Vector3.new(0.5, 2.6, 0) },
		{ "Right Lower Leg", Vector3.new(1, 1.2, 1), Vector3.new(0.5, 1.4, 0) },
		{ "Right Foot", Vector3.new(1, 1, 1), Vector3.new(0.5, 0.4, 0) },
	}

	local function buildRig(rigType)
		local model = OVX.track(Instance.new("Model"))
		model.Name = "OVXPreviewRig"

		local humanoid = OVX.track(Instance.new("Humanoid"))
		humanoid.RigType = rigType
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoid.Parent = model

		local parts = rigType == Enum.HumanoidRigType.R6 and R6_PARTS or R15_PARTS
		for _, entry in ipairs(parts) do
			local part = OVX.track(Instance.new("Part"))
			part.Name = entry[1]
			part.Size = entry[2]
			part.CFrame = CFrame.new(entry[3])
			part.Material = Enum.Material.SmoothPlastic
			part.Color = Color3.fromRGB(196, 196, 196)
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.Transparency = 0
			part.Parent = model
		end

		local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso")
		if root then
			model.PrimaryPart = root
		end

		return model
	end

	local function appearanceDescription(player)
		-- Only the local account's appearance is available through the API, so
		-- other players are rendered from a clone of their character instead.
		if not player or player ~= LocalPlayer then
			return nil
		end

		local ok, description = pcall(function()
			return Players:GetCharacterAppearanceInfo()
		end)
		if ok and description then
			return description
		end
		return nil
	end

	-- Build a dummy that wears the account's clothing and accessories.
	local function buildDummy(rigType, player)
		local model = buildRig(rigType)
		local description = appearanceDescription(player)
		if description then
			pcall(function()
				description:ApplyDescription(model)
			end)
		end
		return model
	end

	-- Clone the live character so clothing, accessories and meshes are exact.
	local function cloneCharacter(player)
		local character = player and player.Character
		if not character then
			return nil
		end

		local ok, clone = pcall(function()
			return character:Clone()
		end)
		if not ok or not clone then
			return nil
		end

		-- Strip anything that would fight with the viewport.
		for _, child in ipairs(clone:GetChildren()) do
			if child:IsA("Script") or child:IsA("LocalScript") or child:IsA("ModuleScript") then
				child:Destroy()
			elseif child:IsA("Humanoid") then
				child.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				child.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
				child.BreakJointsOnDeath = false
			elseif child:IsA("Tool") then
				child:Destroy()
			end
		end

		for _, descendant in ipairs(clone:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.CanCollide = false
				descendant.CanTouch = false
				descendant.CanQuery = false
				descendant.Massless = true
			elseif descendant:IsA("Accessory") then
				descendant.CanCollide = false
			end
		end

		clone.Name = "OVXPreviewCharacter"
		return clone
	end

	------------------------------------------------------------------- state
	local state = {
		yaw = 0,
		pitch = -8,
		distance = 7,
		height = 0,
		spin = true,
		spinSpeed = 28,
		paused = false,
		animate = false,
		platform = true,
		target = "self",
		dragging = false,
		needsFrame = true,
	}

	local viewport
	local camera
	local world
	local platform
	local platformRing
	local model
	local anchor
	local renderConnection
	local characterConnection
	local connections = {}

	local function disconnectAll()
		for _, connection in ipairs(connections) do
			if connection and connection.Connected then
				connection:Disconnect()
			end
		end
		connections = {}
	end

	-- The player whose character is shown in the viewport.
	local function targetPlayer()
		if not state.target or state.target == "self" then
			return LocalPlayer
		end
		return Players:FindFirstChild(state.target) or LocalPlayer
	end

	--------------------------------------------------------------- platform
	local function buildPlatform()
		if platform then
			platform:Destroy()
			platform = nil
		end
		if platformRing then
			platformRing:Destroy()
			platformRing = nil
		end
		if not world then
			return
		end

		platform = OVX.track(Instance.new("Part"))
		platform.Name = "Stage"
		platform.Shape = Enum.PartType.Cylinder
		platform.Size = Vector3.new(0.5, 5.4, 5.4)
		platform.CFrame = CFrame.new(0, -0.25, 0) * CFrame.Angles(0, 0, math.rad(90))
		platform.Material = Enum.Material.Slate
		platform.Color = Color3.fromRGB(26, 26, 34)
		platform.Anchored = true
		platform.CanCollide = false
		platform.CanTouch = false
		platform.CanQuery = false
		platform.Parent = world

		platformRing = OVX.track(Instance.new("Part"))
		platformRing.Name = "StageRing"
		platformRing.Shape = Enum.PartType.Cylinder
		platformRing.Size = Vector3.new(0.12, 5.6, 5.6)
		platformRing.CFrame = CFrame.new(0, 0.02, 0) * CFrame.Angles(0, 0, math.rad(90))
		platformRing.Material = Enum.Material.Neon
		platformRing.Color = ACCENT
		platformRing.Anchored = true
		platformRing.CanCollide = false
		platformRing.CanTouch = false
		platformRing.CanQuery = false
		platformRing.Transparency = 0.35
		platformRing.Parent = world
	end

	---------------------------------------------------------------- framing
	local function frameModel()
		if not model or not viewport or not camera then
			return
		end

		local ok, cf, size = pcall(function()
			return model:GetBoundingBox()
		end)
		if not ok or not cf then
			return
		end

		local radius = size.Magnitude * 0.5
		if radius < 0.5 then
			radius = 0.5
		end

		-- Centre the model on the stage.
		model:PivotTo(CFrame.new(-cf.Position) * model:GetPivot())

		local aspect = 1
		if viewport.AbsoluteSize.X > 0 then
			aspect = viewport.AbsoluteSize.X / math.max(1, viewport.AbsoluteSize.Y)
		end

		local vertical = math.rad(camera.FieldOfView)
		local horizontal = 2 * math.atan(math.tan(vertical * 0.5) * aspect)
		local limiting = math.min(vertical, horizontal)
		local fitted = radius / math.sin(limiting * 0.5) * 1.15

		anchor = fitted
		state.needsFrame = false
	end

	------------------------------------------------------------------ camera
	local function updateCamera()
		if not camera or not viewport then
			return
		end

		local distance = state.distance
		if anchor then
			-- keep the model fully inside the frame whatever the user zooms to
			distance = math.max(distance, anchor * 0.55)
		end

		local pitch = math.rad(state.pitch)
		local offset = Vector3.new(0, 0, distance)
		local rotated = offset * CFrame.Angles(pitch, 0, 0)

		camera.CFrame = CFrame.new(rotated.X, rotated.Y + state.height + 0.6, rotated.Z)
			* CFrame.Angles(pitch, 0, 0)
	end

	------------------------------------------------------------------ model
	local function clearModel()
		if model then
			model:Destroy()
			model = nil
		end
	end

	-- Rebuild the model whenever the previewed player respawns.
	local buildModel

	local function watchCharacter()
		if characterConnection then
			characterConnection:Disconnect()
			characterConnection = nil
		end

		local player = targetPlayer()
		if not player then
			return
		end

		characterConnection = OVX.connect(player.CharacterAdded, function()
			task.wait(0.6)
			if targetPlayer() == player then
				buildModel()
			end
		end)
	end

	buildModel = function()
		clearModel()
		if not world then
			return
		end

		local player = targetPlayer()
		local character = player and player.Character
		local clone = cloneCharacter(player)

		if clone then
			model = clone
		else
			local rigType = Enum.HumanoidRigType.R15
			if character then
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				if humanoid then
					rigType = humanoid.RigType
				end
			end
			model = buildDummy(rigType, player)
		end

		model.Parent = world
		frameModel()
		updateCamera()
		watchCharacter()
		OVX.emit("preview:model", model)
	end

	------------------------------------------------------------------ input
	local function attachInput()
		table.insert(connections, OVX.connect(viewport.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				state.dragging = true
				state.lastMouse = nil
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
			end
		end))

		table.insert(connections, OVX.connect(viewport.InputEnded, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				state.dragging = false
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end
		end))

		table.insert(connections, OVX.connect(viewport.InputChanged, function(input)
			if input.UserInputType == Enum.UserInputType.MouseWheel then
				state.distance = OVX.clamp(state.distance - input.Position.Z * 0.6, 1.5, 40)
				updateCamera()
			end
		end))
	end

	local function applyDrag(delta)
		if not state.dragging then
			return
		end
		state.yaw = state.yaw + delta.X * 0.35
		state.pitch = OVX.clamp(state.pitch + delta.Y * 0.2, -80, 80)
	end

	----------------------------------------------------------------- render
	local function startRender()
		if renderConnection then
			renderConnection:Disconnect()
		end

		local last = tick()
		renderConnection = OVX.connect(RunService.RenderStepped, function()
			local now = tick()
			local delta = now - last
			last = now

			if state.dragging then
				local mouse = UserInputService:GetMouseLocation()
				local position = Vector2.new(mouse.X, mouse.Y)
				if state.lastMouse then
					applyDrag(position - state.lastMouse)
				end
				state.lastMouse = position
			else
				state.lastMouse = nil
			end

			if state.spin and not state.paused and not state.dragging then
				state.yaw = state.yaw + state.spinSpeed * delta
			end

			if model and model.Parent then
				-- The turntable and the idle sway are applied in one step, so
				-- the idle animation never cancels the rotation.
				local pivot = model:GetPivot()
				local target = CFrame.Angles(0, math.rad(state.yaw), 0) * pivot

				if state.animate then
					local sway = math.sin(now * 1.6) * 0.02
					local bob = math.sin(now * 1.6 + 0.6) * 0.04
					target = target * CFrame.Angles(0, sway, 0) + Vector3.new(0, bob, 0)
				end

				model:PivotTo(target)
			end

			if platform and platformRing and platform.Parent then
				local base = CFrame.new(0, -0.25, 0) * CFrame.Angles(0, 0, math.rad(90))
				platform.CFrame = CFrame.Angles(0, math.rad(state.yaw), 0) * base
				platformRing.CFrame = CFrame.Angles(0, math.rad(state.yaw), 0)
					* (CFrame.new(0, 0.02, 0) * CFrame.Angles(0, 0, math.rad(90)))
			end

			updateCamera()
		end)
	end

	------------------------------------------------------------- the window
	local previewWindow
	local previewTab
	local controlsSection
	local built = false

	-- The library publishes the parts of a window, the frame is the window
	-- itself.
	local function windowFrame()
		if previewWindow and previewWindow.frame then
			return previewWindow.frame
		end
		return nil
	end

	local function placeWindow()
		local frame = windowFrame()
		if not frame then
			return
		end

		local screen = nil
		pcall(function()
			local workspaceService = game:GetService("Workspace")
			if workspaceService and workspaceService.CurrentCamera then
				screen = workspaceService.CurrentCamera.ViewportSize
			end
		end)

		if not screen then
			return
		end

		local size = frame.Size
		local x = nil
		local y = nil

		-- next to the menu when there is room for it, centred otherwise
		local mainFrame = window and window.frame
		if mainFrame and mainFrame.AbsoluteSize and mainFrame.AbsoluteSize.X > 0 then
			local right = mainFrame.AbsolutePosition.X + mainFrame.AbsoluteSize.X + 12
			if right + size.X.Offset <= screen.X - 8 then
				x = right
				y = mainFrame.AbsolutePosition.Y
			end
		end

		if not x then
			x = (screen.X - size.X.Offset) / 2
			y = (screen.Y - size.Y.Offset) / 2
		end

		-- the window is never pushed off the screen
		x = math.max(8, math.min(x, math.max(8, screen.X - size.X.Offset - 8)))
		y = math.max(8, math.min(y, math.max(8, screen.Y - size.Y.Offset - 8)))

		frame.Position = UDim2.fromOffset(x, y)
	end

	-- The controls of the preview. They live in the preview window, so the
	-- main menu stays free of them.
	local function buildControls()
		if controlsSection or not previewTab then
			return
		end

		controlsSection = previewTab:section({ name = "character", side = "right" })

		local function playerItems()
			local items = { "self" }
			for _, player in ipairs(Players:GetPlayers()) do
				if player ~= LocalPlayer then
					table.insert(items, player.Name)
				end
			end
			return items
		end

		local target = controlsSection:dropdown({
			name = "preview target",
			flag = "ovx_preview_target",
			items = playerItems(),
			default = "self",
			tooltip = "Whose character is shown in the viewport.",
			callback = function(value)
				OVX.preview.setTarget(value)
			end,
		})

		controlsSection:button({
			name = "refresh targets",
			callback = function()
				local items = playerItems()
				if target and target.refresh_options then
					target:refresh_options(items)
					target.set(items[1])
				end
				OVX.notify("info", "targets refreshed", #items .. " characters available")
			end,
		})

		controlsSection:toggle({
			name = "auto rotate",
			flag = "ovx_preview_spin",
			default = true,
			tooltip = "Slowly turns the character like a turntable.",
			callback = function(value)
				OVX.preview.setSpin(value)
			end,
		})

		controlsSection:toggle({
			name = "pause rotation",
			flag = "ovx_preview_pause",
			default = false,
			tooltip = "Stops the automatic rotation without losing the current angle.",
			callback = function(value)
				OVX.preview.setPaused(value)
			end,
		})

		controlsSection:toggle({
			name = "idle animation",
			flag = "ovx_preview_animate",
			default = true,
			tooltip = "Adds a subtle idle sway so the model never looks frozen.",
			callback = function(value)
				OVX.preview.setAnimate(value)
			end,
		})

		controlsSection:toggle({
			name = "show platform",
			flag = "ovx_preview_platform",
			default = true,
			tooltip = "Shows the rotating stage under the character.",
			callback = function(value)
				OVX.preview.setPlatform(value)
			end,
		})

		controlsSection:slider({
			name = "camera distance",
			flag = "ovx_preview_distance",
			default = 70,
			min = 15,
			max = 200,
			interval = 1,
			suffix = "%",
			tooltip = "How far the camera sits from the character. The mouse wheel also works.",
			callback = function(value)
				OVX.preview.setDistance(value / 10)
			end,
		})

		controlsSection:slider({
			name = "camera height",
			flag = "ovx_preview_height",
			default = 0,
			min = -40,
			max = 60,
			interval = 1,
			tooltip = "Moves the camera up or down relative to the stage.",
			callback = function(value)
				OVX.preview.setHeight(value / 10)
			end,
		})

		controlsSection:slider({
			name = "camera pitch",
			flag = "ovx_preview_pitch",
			default = -8,
			min = -60,
			max = 40,
			interval = 1,
			suffix = "\u{00B0}",
			tooltip = "Tilts the camera. Dragging the model vertically does the same.",
			callback = function(value)
				OVX.preview.setPitch(value)
			end,
		})

		controlsSection:slider({
			name = "rotation speed",
			flag = "ovx_preview_spin_speed",
			default = 28,
			min = 0,
			max = 120,
			interval = 1,
			suffix = "\u{00B0}/s",
			tooltip = "How quickly the turntable spins.",
			callback = function(value)
				OVX.preview.setSpinSpeed(value)
			end,
		})

		controlsSection:button({
			name = "reset camera",
			callback = function()
				OVX.preview.resetCamera()
			end,
		})

		controlsSection:button({
			name = "refresh character",
			callback = function()
				OVX.preview.refresh()
			end,
		})
	end

	-- Build the window the first time the preview is opened.
	local function ensureWindow()
		if previewWindow then
			return previewWindow
		end

		-- a tab in its own window is not part of the navigation of the menu
		local previous = OVX.suppressTabRegistration
		OVX.suppressTabRegistration = true

		local ok, created = pcall(function()
			local window = library:window({
				name = "character preview",
				size = UDim2.fromOffset(620, 540),
			})

			previewWindow = window
			previewTab = window:tab({ name = "character" })

			return window
		end)

		OVX.suppressTabRegistration = previous

		if not ok or not created then
			warn("[OVX] the preview window could not be created: " .. tostring(created))
			previewWindow = nil
			previewTab = nil
			return nil
		end

		-- every window of the library creates a floating watermark, the
		-- status bar is the only watermark of OverTonight
		if previewWindow.watermark_holder then
			previewWindow.watermark_holder.Visible = false
		end
		if previewWindow.watermark_label then
			previewWindow.watermark_label.Visible = false
		end

		local frame = previewWindow.frame
		if frame then
			frame.Visible = false
		end

		if previewTab and previewTab.open_tab then
			previewTab.open_tab()
		end

		-- focusing a control of the preview opens its window
		if previewTab then
			previewTab.open_window = function()
				OVX.preview.open()
			end
		end

		buildControls()
		placeWindow()

		return previewWindow
	end

	------------------------------------------------------------------ mount
	local function mount()
		-- The viewport lives inside its own frame: the column of the tab is
		-- laid out by a UIListLayout, which would otherwise stretch it.
		local column = previewTab and previewTab.left
		if not column then
			return nil
		end

		local holder = OVX.track(Instance.new("Frame"))
		holder.Name = "OVXPreviewHolder"
		holder.BackgroundTransparency = 1
		holder.BorderSizePixel = 0
		holder.Size = UDim2.new(1, 0, 0, 340)
		holder.LayoutOrder = 0
		holder.Parent = column

		viewport = OVX.track(Instance.new("ViewportFrame"))
		viewport.Name = "OVXPreview"
		viewport.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
		viewport.BorderSizePixel = 0
		viewport.Active = true
		viewport.Size = UDim2.new(1, -12, 0, 336)
		viewport.Position = UDim2.new(0, 6, 0, 2)
		viewport.ZIndex = 2
		viewport.Ambient = Color3.fromRGB(70, 70, 90)
		viewport.LightColor = Color3.fromRGB(225, 225, 240)
		viewport.LightDirection = Vector3.new(-1, -1, -0.5)
		viewport.Parent = holder

		world = OVX.track(Instance.new("WorldModel"))
		world.Name = "World"
		world.Parent = viewport

		camera = OVX.track(Instance.new("Camera"))
		camera.Name = "Camera"
		camera.FieldOfView = 32
		camera.Parent = viewport
		viewport.CurrentCamera = camera

		-- studio backdrop: soft vertical gradient over the dark viewport
		local backdrop = OVX.track(Instance.new("Frame"))
		backdrop.Name = "Backdrop"
		backdrop.BackgroundTransparency = 1
		backdrop.BorderSizePixel = 0
		backdrop.Size = UDim2.fromScale(1, 1)
		backdrop.ZIndex = 3
		backdrop.Parent = viewport

		local gradient = OVX.track(Instance.new("UIGradient"))
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 26, 48)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(12, 12, 18)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(6, 6, 9)),
		})
		gradient.Rotation = 90
		gradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(1, 0.9),
		})
		gradient.Parent = backdrop

		buildPlatform()
		attachInput()

		-- rebuild when the character changes
		table.insert(connections, OVX.connect(LocalPlayer.CharacterRemoving, function()
			clearModel()
		end))

		-- keep the framing correct when the window is resized
		table.insert(connections, OVX.connect(viewport:GetPropertyChangedSignal("AbsoluteSize"), function()
			state.needsFrame = true
			frameModel()
			updateCamera()
		end))

		return viewport
	end

	-- Stop the turntable while the window is closed, it costs nothing.
	local function stopRender()
		if renderConnection then
			renderConnection:Disconnect()
			renderConnection = nil
		end
	end

	------------------------------------------------------------------ api
	local api = {
		mount = mount,
		state = state,
		open = function()
			local window = ensureWindow()
			if not window then
				OVX.notify("error", "preview", "the window could not be created")
				return false
			end

			if not built then
				built = true
				mount()
			end

			local frame = windowFrame()
			if frame then
				frame.Visible = true
			end
			placeWindow()

			-- the palette closes, the window takes over
			if OVX.closeOverlay then
				OVX.closeOverlay()
			end

			if not model then
				buildModel()
			end
			startRender()

			OVX.emit("preview:opened")
			return true
		end,
		close = function()
			local frame = windowFrame()
			if frame then
				frame.Visible = false
			end
			stopRender()
			OVX.emit("preview:closed")
		end,
		toggle = function()
			if api.isOpen() then
				api.close()
				return false
			end
			api.open()
			return true
		end,
		isOpen = function()
			local frame = windowFrame()
			if not frame then
				return false
			end
			return frame.Visible == true
		end,
		window = function()
			return previewWindow
		end,
		resetCamera = function()
			state.yaw = 0
			state.pitch = -8
			state.distance = 7
			state.height = 0
			state.needsFrame = true
			frameModel()
			updateCamera()
			OVX.emit("preview:camera")
		end,
		refresh = function()
			buildModel()
		end,
		setTarget = function(target)
			state.target = target
			buildModel()
			OVX.notify("info", "preview target", tostring(target))
		end,
		setSpin = function(enabled)
			state.spin = enabled
		end,
		setPaused = function(paused)
			state.paused = paused
		end,
		setAnimate = function(enabled)
			state.animate = enabled
		end,
		setPlatform = function(enabled)
			state.platform = enabled
			if platform then
				platform.Visible = enabled
			end
			if platformRing then
				platformRing.Visible = enabled
			end
		end,
		setDistance = function(value)
			state.distance = value
			updateCamera()
		end,
		setHeight = function(value)
			state.height = value
			updateCamera()
		end,
		setPitch = function(value)
			state.pitch = value
			updateCamera()
		end,
		setSpinSpeed = function(value)
			state.spinSpeed = value
		end,
		destroy = function()
			disconnectAll()
			if characterConnection then
				characterConnection:Disconnect()
				characterConnection = nil
			end
			if renderConnection then
				renderConnection:Disconnect()
				renderConnection = nil
			end
			clearModel()
			if viewport then
				viewport:Destroy()
				viewport = nil
			end
		end,
	}

	OVX.preview = api
	return api
end
