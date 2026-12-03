--[[
	OVX 3D character preview.

	A ViewportFrame based inspector: the live character (or a dummy rig built
	from the account's HumanoidDescription) is rendered on a dark studio stage
	with a turntable platform.

	Supports R6 and R15, clothing, accessories and body parts, automatic
	rotation, drag-to-rotate, wheel zoom, and camera framing that never crops
	the model. Rebuilds itself when the character respawns.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

return function(ctx)
	local library = ctx.library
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
		local model = Instance.new("Model")
		model.Name = "OVXPreviewRig"

		local humanoid = Instance.new("Humanoid")
		humanoid.RigType = rigType
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoid.Parent = model

		local parts = rigType == Enum.HumanoidRigType.R6 and R6_PARTS or R15_PARTS
		for _, entry in ipairs(parts) do
			local part = Instance.new("Part")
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

		platform = Instance.new("Part")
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

		platformRing = Instance.new("Part")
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

		characterConnection = player.CharacterAdded:Connect(function()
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
		table.insert(connections, viewport.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				state.dragging = true
				state.lastMouse = nil
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
			end
		end))

		table.insert(connections, viewport.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				state.dragging = false
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end
		end))

		table.insert(connections, viewport.InputChanged:Connect(function(input)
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
		renderConnection = RunService.RenderStepped:Connect(function()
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

	------------------------------------------------------------------ mount
	local function mount(tab)
		-- The viewport lives inside its own frame: the column of the tab is
		-- laid out by a UIListLayout, which would otherwise stretch it.
		local holder = Instance.new("Frame")
		holder.Name = "OVXPreviewHolder"
		holder.BackgroundTransparency = 1
		holder.BorderSizePixel = 0
		holder.Size = UDim2.new(1, 0, 0, 324)
		holder.LayoutOrder = 0
		holder.Parent = tab.left

		viewport = Instance.new("ViewportFrame")
		viewport.Name = "OVXPreview"
		viewport.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
		viewport.BorderSizePixel = 0
		viewport.Active = true
		viewport.Size = UDim2.new(1, -12, 0, 320)
		viewport.Position = UDim2.new(0, 6, 0, 2)
		viewport.ZIndex = 2
		viewport.Ambient = Color3.fromRGB(70, 70, 90)
		viewport.LightColor = Color3.fromRGB(225, 225, 240)
		viewport.LightDirection = Vector3.new(-1, -1, -0.5)
		viewport.Parent = holder

		world = Instance.new("WorldModel")
		world.Name = "World"
		world.Parent = viewport

		camera = Instance.new("Camera")
		camera.Name = "Camera"
		camera.FieldOfView = 32
		camera.Parent = viewport
		viewport.CurrentCamera = camera

		-- studio backdrop: soft vertical gradient over the dark viewport
		local backdrop = Instance.new("Frame")
		backdrop.Name = "Backdrop"
		backdrop.BackgroundTransparency = 1
		backdrop.BorderSizePixel = 0
		backdrop.Size = UDim2.fromScale(1, 1)
		backdrop.ZIndex = 3
		backdrop.Parent = viewport

		local gradient = Instance.new("UIGradient")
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
		buildModel()
		attachInput()
		startRender()

		-- rebuild when the character changes
		table.insert(connections, LocalPlayer.CharacterRemoving:Connect(function()
			clearModel()
		end))

		-- keep the framing correct when the window is resized
		table.insert(connections, viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			state.needsFrame = true
			frameModel()
			updateCamera()
		end))

		return viewport
	end

	------------------------------------------------------------------ api
	local api = {
		mount = mount,
		state = state,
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
