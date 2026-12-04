--[[
	OVX gameplay features — the behaviour behind the rows of the gameplay tab.

	The core module (gameplay.lua) owns the settings, the engine adapter and
	the drawing pool. This module owns what each feature actually does:

	  * aim    — the target list, the silent aim, the auto shoot, the tracer,
	             the snapline, the inventory viewer and the item finder,
	  * gun    — the hooks on the weapon settings and the camera springs,
	  * desync — the anti aim, the fake lag, the resolvers and the ghost,
	  * esp    — the boxes, the labels, the health bars, the chams and the
	             object markers,
	  * move   — the fly hack, the speed, the long jump and the rest,
	  * view   — the field of view, the crosshair, the viewmodel and the
	             lighting of the world,
	  * hud    — the hitmarker, the hit logs and the notifiers,
	  * util   — the freecam, the tp kill and the spoofers.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

return function(ctx)
	local OVX = ctx.ovx

	-- The state that has to survive between frames.
	local state = {
		target = nil,
		lastShot = 0,
		lastJump = 0,
		longJumpAt = 0,
		freecamCFrame = nil,
		freecamActive = false,
		lagPosition = nil,
		lagAt = 0,
		undergroundUntil = 0,
		ghost = nil,
		chamsApplied = {},
		chamsOriginal = {},
		viewmodelOriginal = {},
		selfChamsOriginal = {},
		muzzleOriginal = {},
		walkSpeed = nil,
		gravity = nil,
		instantHitAt = 0,
		tracer = nil,
		highlights = {},
		fallHooked = nil,
		fallHealth = nil,
		viewmodelApplied = false,
		selfChamsApplied = false,
		hits = {},
		hitmarkerUntil = 0,
		reportHooked = false,
		-- the state of the features that came in with the last round
		equipCamera = nil,
		recoilOriginal = {},
		ugBase = nil,
		skyPeek = nil,
		tpPeek = nil,
		resolverSitting = false,
		streamRequested = {},
		streamAt = 0,
		detectorAt = 0,
		modWarned = {},
		cheatWarned = {},
		animationId = nil,
		animationTrack = nil,
		animationObject = nil,
		waistPart = nil,
		waistOriginal = nil,
		trashTalking = false,
		trashLast = nil,
		terrainOriginal = {},
		skybox = nil,
		skyCreated = nil,
		potatoParts = {},
		mines = {},
		jumpHeight = nil,
		waterPhysicsDisabled = false,
		drownHooked = false,
		multiUseHooked = false,
		multiUseBusy = false,
		screenRemovalsApplied = false,
		whizOriginal = {},
		uiHidden = {},
		spoofApplied = false,
		hitVfxTexture = nil,
		lastHealth = nil,
	}

	-- A few helpers are used before they are written, so they are
	-- announced first.
	local fireShot
	local weaponOf
	local drawSkeleton
	local updateFoliage
	local applyHighlight
	local removeHighlight

	local function now()
		return os.clock()
	end

	-- The target list and the parts of the map are expensive to walk, so
	-- they are only rebuilt when something changed.
	local cache = {
		targets = nil,
		targetsAt = 0,
		targetCount = 0,
		parts = nil,
		partsAt = 0,
		foliage = nil,
		foliageAt = 0,
	}

	local function targets(api)
		local stamp = now()
		local players = Players:GetPlayers()
		local count = #players
		-- the list is rebuilt when somebody joins or leaves, otherwise it
		-- is good enough for a tenth of a second
		if not cache.targets or cache.targetCount ~= count or (stamp - cache.targetsAt) > 0.1 then
			cache.targets = api.helpers.collectTargets()
			cache.targetCount = count
			cache.targetsAt = stamp
		end
		return cache.targets
	end

	local function workspaceParts()
		local stamp = now()
		if not cache.parts or (stamp - cache.partsAt) > 1 then
			local list = {}
			for _, child in ipairs(Workspace:GetDescendants()) do
				if child:IsA("BasePart") then
					list[#list + 1] = child
				end
			end
			cache.parts = list
			cache.partsAt = stamp
		end
		return cache.parts
	end

	-------------------------------------------------------------------- aim
	local function updateAim(api)
		local G = api.G
		local gp = api.gp
		local helpers = api.helpers

		local wanted = G.gp_silent_aim
			or G.gp_auto_shoot
			or G.gp_target_indicator
			or G.gp_target_line
			or G.gp_snapline
			or G.gp_tp_kill

		if not wanted then
			state.target = nil
			gp.target = nil
			return
		end

		local entry = helpers.acquireTarget()
		if not entry then
			state.target = nil
			gp.target = nil
			return
		end

		local part = helpers.choosePart(entry.character)
		if not part then
			state.target = nil
			gp.target = nil
			return
		end

		-- the corner shot moves the aim towards the edge of the hitbox
		if G.gp_manipulation and G.gp_manipulation_distance > 0 then
			local origin = gp.camera.CFrame.Position
			local direction = helpers.unit(helpers.subtract(part.Position, origin))
			local side = Vector3.new(direction.z, 0, -direction.x)
			if side.Magnitude == 0 then
				side = Vector3.new(1, 0, 0)
			end
			local moved = helpers.add(part.Position, helpers.scale(helpers.unit(side), G.gp_manipulation_distance))
			entry.shotPosition = moved
		else
			entry.shotPosition = part.Position
		end

		-- the packet prediction leads the target by one packet
		if G.gp_packet_prediction and entry.root then
			local velocity = entry.root.AssemblyLinearVelocity
			if velocity then
				entry.shotPosition = helpers.add(entry.shotPosition, helpers.scale(velocity, 0.05))
			end
		end

		entry.part = part

		-- the wall check refuses a target that cannot be seen, and a refused
		-- target is never handed to the bullet hook
		if G.gp_wall_check and not G.gp_wallbang and not helpers.isVisible(part) then
			state.target = nil
			gp.target = nil
			return
		end

		state.target = entry
		gp.target = { part = part, entry = entry, position = entry.shotPosition }

		-- the auto shoot fires the shot itself
		if G.gp_auto_shoot then
			if G.gp_shoot_on_manipulated and not G.gp_manipulation then
				return
			end
			local elapsed = (now() - state.lastShot) * 1000
			-- the shoot speed scales the delay between two shots
			local delay = G.gp_auto_shoot_delay / math.max(0.1, G.gp_shoot_speed)
			if elapsed >= delay then
				fireShot(api)
			end
		end
	end

	-- The shot itself. The game fires it through a remote, the same way
	-- Tomboy Hook does it, so the camera never moves.
	fireShot = function(api)
		local G = api.G
		local gp = api.gp
		local helpers = api.helpers

		local target = state.target
		if not target or not target.part then
			return false
		end

		if not G.gp_hitchance or G.gp_hitchance >= 100 then
			-- always fire
		elseif not helpers.chance(G.gp_hitchance) then
			return false
		end

		local origin = gp.camera.CFrame.Position
		local direction = helpers.unit(helpers.subtract(target.shotPosition or target.part.Position, origin))

		state.lastShot = now()

		local fired = false
		local fire = gp.remotes and gp.remotes.fire
		local inflict = gp.remotes and gp.remotes.inflict
		if G.gp_instant_hit and inflict then
			-- the instant hit sends the damage straight away, the bullet is
			-- never created
			local seed = math.random(-10000, 10000)
			local ok = pcall(function()
				inflict:FireServer(
					target.part,
					target.part.CFrame:ToObjectSpace(CFrame.new(0, 0.0001, 0)),
					seed,
					now()
				)
			end)
			fired = ok
		elseif fire and inflict then
			local seed = math.random(-10000, 10000)
			local delay = (target.distance or 0) / 1000
			local ok = pcall(function()
				local accepted = fire:InvokeServer(direction, seed, delay)
				if accepted then
					inflict:FireServer(target.part, target.part.CFrame:ToObjectSpace(CFrame.new(0, 0.0001, 0)), seed, now())
				end
			end)
			fired = ok
		end

		if not fired and type(mouse1click) == "function" then
			pcall(mouse1click)
			fired = true
		end

		OVX.emit("gameplay:shot", target, fired)
		return fired
	end

	-- The tracer of the bullet that just left the barrel.
	local function updateTracer(api)
		local G = api.G
		local helpers = api.helpers

		-- the tracer is drawn once, right after the shot, and fades away
		local tracer = state.tracer
		if not tracer then
			return
		end
		local age = now() - tracer.at
		if age > G.gp_tracer_lifetime then
			state.tracer = nil
			return
		end
		if not G.gp_tracer then
			return
		end

		local from = helpers.worldToScreen(tracer.from)
		local to = helpers.worldToScreen(tracer.to)
		if not from or not to then
			return
		end

		local fade = 1 - (age / math.max(0.1, G.gp_tracer_lifetime))
		local first = G.gp_tracer_color:Lerp(G.gp_tracer_color2, 1 - fade)
		if G.gp_tracer_style == "Tracer 2" then
			local middle = Vector2.new((from.x + to.x) / 2, (from.y + to.y) / 2)
			api.draw.line(from, middle, first, G.gp_tracer_thickness)
			api.draw.line(middle, to, G.gp_tracer_color2:Lerp(G.gp_tracer_color, 1 - fade),
				G.gp_tracer_thickness)
		else
			api.draw.line(from, to, first, G.gp_tracer_thickness)
		end
	end

	-- The snapline of backtrack.tech: a line from the mouse to the target
	-- that fades from one colour into the other.
	local function updateSnapline(api)
		local G = api.G
		local helpers = api.helpers

		if not G.gp_snapline or not state.target then
			return
		end

		local mouse = UserInputService:GetMouseLocation()
		local target = state.target.screen
		if not target then
			return
		end

		-- the line fades from the colour at the mouse into the colour at the
		-- target
		local middle = Vector2.new((mouse.x + target.x) / 2, (mouse.y + target.y) / 2)
		api.draw.line(mouse, middle, G.gp_snapline_color, G.gp_snapline_thickness)
		api.draw.line(middle, target, G.gp_snapline_color2, G.gp_snapline_thickness)
	end

	-- The marker on the target and the line from the crosshair.
	local function updateIndicator(api)
		local G = api.G
		local helpers = api.helpers

		if not state.target then
			return
		end

		local screen = state.target.screen
		if not screen then
			return
		end

		if G.gp_target_indicator then
			local size = 10
			api.draw.line(
				Vector2.new(screen.x - size, screen.y - size),
				Vector2.new(screen.x + size, screen.y + size),
				G.gp_indicator_color,
				2
			)
			api.draw.line(
				Vector2.new(screen.x - size, screen.y + size),
				Vector2.new(screen.x + size, screen.y - size),
				G.gp_indicator_color,
				2
			)
		end

		if G.gp_target_line then
			local mouse = UserInputService:GetMouseLocation()
			api.draw.line(mouse, screen, G.gp_snapline_color, 1)
		end
	end

	-- The inventory viewer of Pin.Reta: it lists what the players around
	-- you are carrying.
	local function updateInventory(api)
		local G = api.G
		local gp = api.gp
		local helpers = api.helpers

		if not G.gp_inventory_viewer then
			return
		end

		local players = ReplicatedStorage:FindFirstChild("Players")
		if not players then
			return
		end

		for _, entry in ipairs(targets(api)) do
			local holder = players:FindFirstChild(entry.player.Name)
			local inventory = holder and holder:FindFirstChild("Inventory")
			if inventory then
				local screen = helpers.worldToScreen(entry.root.Position)
				if screen then
					local names = {}
					for _, slot in ipairs(inventory:GetChildren()) do
						local properties = slot:FindFirstChild("ItemProperties")
						local itemType = properties and properties:GetAttribute("ItemType")
						if itemType then
							names[#names + 1] = tostring(itemType)
						end
					end
					if #names > 0 then
						api.draw.text(
							Vector2.new(screen.x + 14, screen.y - 8),
							table.concat(names, ", "),
							G.gp_esp_name_color,
							11,
							nil,
							G.gp_esp_font
						)
					end
				end
			end
		end
	end

	-- The item finder: it marks the items you are looking for.
	local function updateItemFinder(api)
		local G = api.G
		local helpers = api.helpers

		if not G.gp_item_finder then
			return
		end

		for _, child in ipairs(workspaceParts()) do
			if child:FindFirstChild("ItemProperties") then
				local screen = helpers.worldToScreen(child.Position)
				if screen then
					local size = G.gp_item_finder_glow
					api.draw.box(Vector2.new(screen.x - size / 2, screen.y - size / 2),
						Vector2.new(size, size), G.gp_chams_color, false)
				end
			end
		end
	end

	-------------------------------------------------------------------- gun
	local function updateGun(api)
		local G = api.G
		local gp = api.gp

		-- the muzzle flash is a part of the view model
		if G.gp_remove_muzzle and gp.viewModel then
			for _, child in ipairs(gp.viewModel:GetDescendants()) do
				if child:IsA("BasePart") and child.Name:lower():find("muzzle") then
					if state.muzzleOriginal[child] == nil then
						state.muzzleOriginal[child] = child.Transparency
					end
					child.Transparency = 1
					child.CanCollide = false
				end
			end
		else
			for child, transparency in pairs(state.muzzleOriginal) do
				child.Transparency = transparency
			end
			state.muzzleOriginal = {}
		end
	end

	---------------------------------------------------------------- desync
	local function updateDesync(api)
		local G = api.G
		local gp = api.gp
		local helpers = api.helpers

		local root = gp.root
		if not root then
			return
		end

		-- the anti aim turns the reported rotation around
		if G.gp_anti_aim and G.gp_anti_aim_mode ~= "Off" then
			local real = state.realCFrame or root.CFrame
			state.realCFrame = real
			local yaw = G.gp_anti_aim_yaw
			local pitch = G.gp_anti_aim_pitch
			if G.gp_anti_aim_mode == "Spin" then
				yaw = yaw + (now() * 180) % 360
			elseif G.gp_anti_aim_mode == "Jitter" then
				yaw = yaw + (math.random() > 0.5 and 25 or -25)
			elseif G.gp_anti_aim_mode == "Sideways" then
				yaw = 90
			elseif G.gp_anti_aim_mode == "Fake" then
				yaw = 0
			end
			local ok, cf = pcall(function()
				return CFrame.new(real.Position) * CFrame.Angles(math.rad(pitch), math.rad(yaw), 0)
			end)
			if ok and cf then
				root.CFrame = cf
			end
		else
			state.realCFrame = nil
		end

		-- the fake lag holds the reported position back
		if G.gp_fake_lag then
			if not state.lagPosition or (now() - state.lagAt) * 1000 >= G.gp_fake_lag_interval then
				state.lagPosition = root.CFrame.Position
				state.lagAt = now()
			end
			if state.lagPosition then
				local ok, cf = pcall(function()
					return CFrame.new(state.lagPosition) * root.CFrame.Rotation
				end)
				if ok and cf then
					root.CFrame = cf
				end
			end
		end

		-- the underground resolver drops the character below the map
		if G.gp_underground then
			if state.undergroundUntil == 0 then
				state.undergroundUntil = now() + G.gp_underground_timeout / 1000
			end
			if now() < state.undergroundUntil then
				local ok, cf = pcall(function()
					return CFrame.new(root.Position - Vector3.new(0, G.gp_underground_depth, 0))
				end)
				if ok and cf then
					root.CFrame = cf
				end
			else
				state.undergroundUntil = 0
			end
		else
			state.undergroundUntil = 0
		end

		-- the resolve desync moves the other players back to the position
		-- the server has verified
		if G.gp_resolve_desync then
			local players = ReplicatedStorage:FindFirstChild("Players")
			if players then
				for _, player in ipairs(Players:GetPlayers()) do
					if player ~= gp.player then
						local holder = players:FindFirstChild(player.Name)
						local status = holder and holder:FindFirstChild("Status")
						local uac = status and status:FindFirstChild("UAC")
						local verified = uac and uac:GetAttribute("LastVerifiedPos")
						local character = player.Character
						local otherRoot = character and character:FindFirstChild("HumanoidRootPart")
						if verified and otherRoot then
							local ok, cf = pcall(function()
								return CFrame.new(verified) * otherRoot.CFrame.Rotation
							end)
							if ok and cf then
								otherRoot.CFrame = cf
							end
						end
					end
				end
			end
		end
	end

	------------------------------------------------------------------- esp
	local function boundingBox(entry, helpers)
		local head = helpers.worldToScreen(entry.head.Position)
		local root = helpers.worldToScreen(entry.root.Position)
		if not head or not root then
			return nil
		end
		local top = Vector2.new(math.min(head.x, root.x), math.min(head.y, root.y))
		local bottom = Vector2.new(math.max(head.x, root.x), math.max(head.y, root.y))
		local size = Vector2.new(
			math.max(20, math.abs(bottom.x - top.x) + 24),
			math.max(40, math.abs(bottom.y - top.y) + 12)
		)
		return Vector2.new(top.x - size.x / 2, top.y), size
	end

	local function updateEsp(api)
		local G = api.G
		local gp = api.gp
		local helpers = api.helpers

		if not G.gp_esp then
			return
		end

		for _, entry in ipairs(targets(api)) do
			if G.gp_esp_distance <= 0 or entry.distance <= G.gp_esp_distance then
				local corner, size = boundingBox(entry, helpers)
				if corner then
					if G.gp_esp_box_outline then
						api.draw.box(corner + Vector2.new(-1, -1), size + Vector2.new(2, 2),
							Color3.new(0, 0, 0), false)
					end
					if G.gp_esp_box_fill then
						api.draw.box(corner, size, G.gp_esp_box_color, true)
					end
					if G.gp_esp_box then
						api.draw.box(corner, size, G.gp_esp_box_color, false)
					end

					if G.gp_esp_name then
						api.draw.text(
							Vector2.new(corner.x, corner.y - 16),
							entry.player.DisplayName or entry.player.Name,
							G.gp_esp_name_color,
							12,
							nil,
							G.gp_esp_font
						)
					end

					if G.gp_esp_distance_label then
						api.draw.text(
							Vector2.new(corner.x, corner.y + size.y + 2),
							string.format("%d m", math.floor(entry.distance / 3)),
							G.gp_esp_name_color,
							11,
							nil,
							G.gp_esp_font
						)
					end

					if G.gp_esp_weapon then
						api.draw.text(
							Vector2.new(corner.x, corner.y + size.y + 16),
							weaponOf(entry),
							G.gp_esp_name_color,
							11,
							nil,
							G.gp_esp_font
						)
					end

					if G.gp_esp_health then
						local humanoid = entry.character and entry.character:FindFirstChildOfClass("Humanoid")
						local health = humanoid and humanoid.Health or 100
						local maximum = humanoid and humanoid.MaxHealth or 100
						local ratio = math.clamp(health / math.max(1, maximum), 0, 1)
						local barColor = G.gp_esp_health_color:Lerp(Color3.new(248, 113, 113), 1 - ratio)
						local bar = Vector2.new(corner.x - 6, corner.y)
						api.draw.box(bar, Vector2.new(G.gp_esp_health_thickness, size.y), Color3.new(0, 0, 0), true)
						api.draw.box(bar, Vector2.new(G.gp_esp_health_thickness, size.y * ratio), barColor, true)
					end

					if G.gp_esp_kd then
						local stats = entry.player:FindFirstChild("leaderstats")
						local kills = stats and stats:FindFirstChild("Kills")
						local deaths = stats and stats:FindFirstChild("Deaths")
						if kills and deaths then
							api.draw.text(
								Vector2.new(corner.x + size.x + 4, corner.y),
								string.format("%s / %s", tostring(kills.Value), tostring(deaths.Value)),
								G.gp_esp_name_color,
								11,
								nil,
								G.gp_esp_font
							)
						end
					end

					if G.gp_esp_visible_marker or G.gp_esp_invisible_marker then
						local visible = helpers.isVisible(entry.head)
						if (visible and G.gp_esp_visible_marker) or (not visible and G.gp_esp_invisible_marker) then
							api.draw.text(
								Vector2.new(corner.x + size.x + 4, corner.y + 14),
								visible and "visible" or "invisible",
								visible and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113),
								11,
								nil,
								G.gp_esp_font
							)
						end
					end

					if G.gp_esp_skeleton then
						drawSkeleton(api, entry, G.gp_esp_box_color)
					end
				end
			end
		end
	end

	weaponOf = function(entry)
		local character = entry.character
		if not character then
			return ""
		end
		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("Tool") then
				return child.Name
			end
		end
		return ""
	end

	drawSkeleton = function(api, entry, color)
		local helpers = api.helpers
		local joints = {
			{ "Head", "UpperTorso" },
			{ "UpperTorso", "LowerTorso" },
			{ "LowerTorso", "LeftUpperLeg" },
			{ "LowerTorso", "RightUpperLeg" },
			{ "LeftUpperLeg", "LeftLowerLeg" },
			{ "RightUpperLeg", "RightLowerLeg" },
			{ "UpperTorso", "LeftUpperArm" },
			{ "UpperTorso", "RightUpperArm" },
			{ "LeftUpperArm", "LeftLowerArm" },
			{ "RightUpperArm", "RightLowerArm" },
		}
		for _, joint in ipairs(joints) do
			local from = helpers.targetPart(entry.character, joint[1])
			local to = helpers.targetPart(entry.character, joint[2])
			if from and to then
				local a = helpers.worldToScreen(from.Position)
				local b = helpers.worldToScreen(to.Position)
				if a and b then
					api.draw.line(a, b, color, 1)
				end
			end
		end
	end

	-- The chams of Tomboy Hook: the material of the other players is
	-- replaced, the colour depends on the style.
	local function updateChams(api)
		local G = api.G
		local helpers = api.helpers

		if G.gp_chams then
			for _, entry in ipairs(targets(api)) do
				local color = G.gp_chams_color
				if G.gp_chams_style == "Rainbow" then
					color = Color3.fromHSV((now() * 0.2) % 1, G.gp_chams_saturation, 1)
				elseif G.gp_chams_style == "Health" then
					local humanoid = entry.character and entry.character:FindFirstChildOfClass("Humanoid")
					local health = humanoid and humanoid.Health or 100
					color = Color3.fromHSV(health / 200, G.gp_chams_saturation, 1)
				elseif G.gp_chams_style == "Team" then
					color = entry.friendly and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(255, 80, 80)
				elseif G.gp_chams_style == "Pulse" then
					color = G.gp_chams_color:Lerp(Color3.new(1, 1, 1), (math.sin(now() * 5) + 1) / 2)
				elseif G.gp_chams_style == "Strobe" then
					color = (math.floor(now() * 10) % 2 == 0) and Color3.new(1, 1, 1) or Color3.new(0, 0, 0)
				elseif G.gp_chams_style == "Visible split" then
					color = helpers.isVisible(entry.head) and G.gp_chams_color or Color3.new(0, 0, 0)
				end

				applyHighlight(entry.character, color, Color3.new(1, 1, 1), G.gp_chams_intensity)

				for _, child in ipairs(entry.character:GetDescendants()) do
					if child:IsA("BasePart") then
						-- the material is only written when it is wrong, the
						-- colour changes with the style
						if state.chamsOriginal[child] == nil then
							state.chamsOriginal[child] = {
								material = child.Material,
								color = child.Color,
							}
						end
						if child.Material ~= Enum.Material.SmoothPlastic then
							child.Material = Enum.Material.SmoothPlastic
						end
						child.Color = color
						state.chamsApplied[child] = true
					end
				end
			end
		else
			-- the chams are removed again when the feature is switched off
			for child, original in pairs(state.chamsOriginal) do
				if original.material then
					child.Material = original.material
				end
				if original.color then
					child.Color = original.color
				end
			end
			state.chamsOriginal = {}
			state.chamsApplied = {}
			for adornee in pairs(state.highlights) do
				removeHighlight(adornee)
			end
		end
	end

	-- The ghost of the place where the server thinks you are. The position
	-- comes from the verified position of the game.
	local function updateServerPosition(api)
		local G = api.G
		local gp = api.gp
		local helpers = api.helpers

		if not G.gp_server_position then
			return
		end

		local players = ReplicatedStorage:FindFirstChild("Players")
		local holder = players and players:FindFirstChild(gp.player and gp.player.Name)
		local status = holder and holder:FindFirstChild("Status")
		local uac = status and status:FindFirstChild("UAC")
		local verified = uac and uac:GetAttribute("LastVerifiedPos")
		if not verified then
			return
		end

		local screen = helpers.worldToScreen(verified)
		if not screen then
			return
		end

		local glow = G.gp_server_position_glow
		local transparency = G.gp_server_position_transparency
		for ring = glow, 1, -1 do
			local size = ring * 2
			api.draw.box(
				Vector2.new(screen.x - size / 2, screen.y - size / 2),
				Vector2.new(size, size),
				G.gp_esp_box_color,
				true
			)
		end
		api.draw.text(
			Vector2.new(screen.x - 20, screen.y - 8),
			"server",
			G.gp_esp_name_color,
			11,
			nil,
			G.gp_esp_font
		)
		state.ghostTransparency = transparency
	end

	-- The glow around the chams. Roblox draws it with a highlight, so it
	-- does not cost a single script call.
	applyHighlight = function(adornee, fill, outline, intensity)
		if not adornee then
			return nil
		end
		local highlight = state.highlights[adornee]
		if not highlight then
			highlight = Instance.new("Highlight")
			highlight.Name = "OVXGlow"
			highlight.Adornee = adornee
			-- a highlight is only drawn when it is in the tree
			pcall(function()
				highlight.Parent = adornee
			end)
			state.highlights[adornee] = highlight
		end
		highlight.FillColor = fill
		highlight.OutlineColor = outline
		highlight.FillTransparency = math.clamp(1 - intensity * 0.6, 0, 1)
		highlight.OutlineTransparency = math.clamp(1 - intensity, 0, 1)
		return highlight
	end

	removeHighlight = function(adornee)
		local highlight = state.highlights[adornee]
		if highlight then
			pcall(function()
				highlight:Destroy()
			end)
			state.highlights[adornee] = nil
		end
	end

	-- The object esp: the exits and the vehicles of the map.
	local function updateObjectEsp(api)
		local G = api.G
		local helpers = api.helpers

		if not G.gp_esp_objects then
			return
		end

		for _, child in ipairs(workspaceParts()) do
			local name = child.Name:lower()
			if name:find("exit") or name:find("extract") or name:find("vehicle") then
				local screen = helpers.worldToScreen(child.Position)
				if screen then
					api.draw.text(screen, child.Name, G.gp_esp_name_color, 11, nil, G.gp_esp_font)
				end
			end
		end
	end

	-------------------------------------------------------------- movement
	local function updateMovement(api)
		local G = api.G
		local gp = api.gp
		local helpers = api.helpers

		local root = gp.root
		local humanoid = gp.humanoid
		if not root or not humanoid then
			return
		end

		-- the speed hack writes the speed of the humanoid
		if G.gp_speed then
			if state.walkSpeed == nil then
				state.walkSpeed = humanoid.WalkSpeed
			end
			humanoid.WalkSpeed = G.gp_speed_value
		elseif state.walkSpeed ~= nil then
			humanoid.WalkSpeed = state.walkSpeed
			state.walkSpeed = nil
		end

		-- the fly hack lifts the character while the jump button is held
		if G.gp_fly then
			local jumping = UserInputService:IsKeyDown(Enum.KeyCode.Space)
			if jumping then
				local camera = gp.camera
				local direction = camera.CFrame.LookVector
				local horizontal = Vector3.new(direction.x, 0, direction.z)
				local speed = G.gp_fly_horizontal * G.gp_fly_multiplier
				local vertical = G.gp_fly_vertical * G.gp_fly_multiplier
				local offset = helpers.add(
					helpers.scale(helpers.unit(horizontal), speed * (1 / 60)),
					Vector3.new(0, vertical * (1 / 60), 0)
				)
				local ok, cf = pcall(function()
					return root.CFrame + offset
				end)
				if ok and cf then
					root.CFrame = cf
				end
			end
		end

		-- the bunny hop jumps again as soon as you land
		if G.gp_bunnyhop then
			local grounded = humanoid:GetState() == Enum.HumanoidStateType.Landed
				or humanoid:GetState() == Enum.HumanoidStateType.Running
			if grounded and (now() - state.lastJump) > 0.25 then
				state.lastJump = now()
				humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end

		-- the long jump pushes the character in the direction it looks at
		if G.gp_long_jump and (now() - state.longJumpAt) * 1000 >= G.gp_long_jump_cooldown then
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) and humanoid:GetState() == Enum.HumanoidStateType.Jumping then
				state.longJumpAt = now()
				local direction = gp.camera.CFrame.LookVector
				local offset = helpers.add(
					helpers.scale(Vector3.new(direction.x, 0, direction.z), G.gp_long_jump_forward),
					Vector3.new(0, G.gp_long_jump_upward, 0)
				)
				local ok, cf = pcall(function()
					return root.CFrame + offset
				end)
				if ok and cf then
					root.CFrame = cf
				end
			end
		end

		-- the gravity of the workspace
		if G.gp_gravity then
			if state.gravity == nil then
				state.gravity = Workspace.Gravity
			end
			Workspace.Gravity = G.gp_gravity_value
		elseif state.gravity ~= nil then
			Workspace.Gravity = state.gravity
			state.gravity = nil
		end

		-- walking on water keeps the character on the surface
		if G.gp_jesus then
			local position = root.Position
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = { gp.player.Character }
			local ok, result = pcall(function()
				return Workspace:Raycast(position + Vector3.new(0, 5, 0), Vector3.new(0, -50, 0), raycastParams)
			end)
			if ok and result then
				local surface = result.Position
				if math.abs(position.Y - surface.Y) < 6 then
					local ok2, cf = pcall(function()
						return CFrame.new(position.X, surface.Y + 3, position.Z) * root.CFrame.Rotation
					end)
					if ok2 and cf then
						root.CFrame = cf
					end
				end
			end
		end

		-- the pickup aura pulls the items towards the player
		if G.gp_pickup_aura then
			for _, child in ipairs(Workspace:GetChildren()) do
				if child:IsA("BasePart") and child:FindFirstChild("ItemProperties") then
					local offset = helpers.subtract(root.Position, child.Position)
					if helpers.magnitude(offset) <= G.gp_pickup_aura_range then
						local ok, cf = pcall(function()
							return child.CFrame + helpers.scale(offset, 0.1)
						end)
						if ok and cf then
							child.CFrame = cf
						end
					end
				end
			end
		end
	end

	-- The third person camera and the freecam.
	local function updateCamera(api)
		local G = api.G
		local gp = api.gp

		local camera = gp.camera
		local root = gp.root
		if not camera then
			return
		end

		-- the freecam detaches the camera from the character
		if G.gp_freecam then
			if not state.freecamActive then
				state.freecamActive = true
				state.freecamCFrame = camera.CFrame
			end
			local speed = 24 * G.gp_freecam_speed
			local offset = Vector3.new(0, 0, 0)
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then
				offset = offset + camera.CFrame.LookVector * speed
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then
				offset = offset - camera.CFrame.LookVector * speed
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then
				offset = offset - camera.CFrame.RightVector * speed
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then
				offset = offset + camera.CFrame.RightVector * speed
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
				offset = offset + Vector3.new(0, speed, 0)
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
				offset = offset - Vector3.new(0, speed, 0)
			end
			local ok, cf = pcall(function()
				return camera.CFrame + offset
			end)
			if ok and cf then
				camera.CFrame = cf
			end
		elseif state.freecamActive then
			state.freecamActive = false
			state.freecamCFrame = nil
		end

		-- the third person camera moves behind the character
		if G.gp_third_person and root then
			local ok, cf = pcall(function()
				return CFrame.new(root.Position) * CFrame.Angles(0, math.rad(180), 0)
					+ Vector3.new(0, 2, G.gp_third_person_distance)
			end)
			if ok and cf then
				camera.CFrame = cf
			end
		end
	end

	------------------------------------------------------------------ view
	local function updateView(api)
		local G = api.G
		local gp = api.gp

		local camera = gp.camera
		if camera then
			-- the field of view
			if G.gp_fov then
				camera.FieldOfView = G.gp_fov_value
			elseif G.gp_zoom then
				-- the zoom keeps the field of view of the game and narrows it
				-- down instead of taking the camera over
				if not state.baseFov then
					state.baseFov = camera.FieldOfView or 70
				end
				camera.FieldOfView = state.baseFov / G.gp_zoom_value
			else
				state.baseFov = nil
			end
		end

		-- the crosshair in the middle of the screen
		if G.gp_crosshair then
			local size = G.gp_crosshair_size
			local thickness = G.gp_crosshair_thickness
			local centre = UserInputService:GetMouseLocation()
			local color = G.gp_crosshair_color
			local style = G.gp_crosshair_style
			if style == "Dot" then
				api.draw.box(Vector2.new(centre.x - thickness, centre.y - thickness),
					Vector2.new(thickness * 2, thickness * 2), color, true)
			elseif style == "T" then
				api.draw.line(Vector2.new(centre.x - size, centre.y), Vector2.new(centre.x + size, centre.y), color, thickness)
				api.draw.line(Vector2.new(centre.x, centre.y), Vector2.new(centre.x, centre.y + size), color, thickness)
			elseif style == "Circle" then
				api.draw.box(Vector2.new(centre.x - size, centre.y - size),
					Vector2.new(size * 2, size * 2), color, false)
			else
				api.draw.line(Vector2.new(centre.x - size, centre.y), Vector2.new(centre.x + size, centre.y), color, thickness)
				api.draw.line(Vector2.new(centre.x, centre.y - size), Vector2.new(centre.x, centre.y + size), color, thickness)
			end
		end

		-- the view model override
		if G.gp_viewmodel and gp.viewModel then
			for _, child in ipairs(gp.viewModel:GetDescendants()) do
				if child:IsA("BasePart") then
					if state.viewmodelOriginal[child] == nil then
						state.viewmodelOriginal[child] = {
							material = child.Material,
							color = child.Color,
						}
					end
					child.Material = Enum.Material.SmoothPlastic
					child.Color = G.gp_viewmodel_color
					state.viewmodelApplied = true
				end
			end
		elseif next(state.viewmodelOriginal) ~= nil then
			for child, original in pairs(state.viewmodelOriginal) do
				if original.material then
					child.Material = original.material
				end
				if original.color then
					child.Color = original.color
				end
			end
			state.viewmodelOriginal = {}
		end

		-- the self chams
		if G.gp_self_chams and gp.character then
			for _, child in ipairs(gp.character:GetDescendants()) do
				if child:IsA("BasePart") then
					if state.selfChamsOriginal[child] == nil then
						state.selfChamsOriginal[child] = {
							material = child.Material,
							color = child.Color,
						}
					end
					child.Material = Enum.Material.SmoothPlastic
					child.Color = G.gp_self_chams_color
					state.selfChamsApplied = true
				end
			end
		elseif next(state.selfChamsOriginal) ~= nil then
			for child, original in pairs(state.selfChamsOriginal) do
				if original.material then
					child.Material = original.material
				end
				if original.color then
					child.Color = original.color
				end
			end
			state.selfChamsOriginal = {}
		end

		-- the highlight around the weapon in your hands
		if G.gp_viewmodel_highlight and gp.viewModel then
			applyHighlight(gp.viewModel, G.gp_viewmodel_color, Color3.new(1, 1, 1), 1)
		else
			removeHighlight(gp.viewModel)
		end

		-- the view model offset
		if G.gp_viewmodel_offset and gp.viewModel then
			local offset = Vector3.new(G.gp_viewmodel_x, G.gp_viewmodel_y, G.gp_viewmodel_z)
			local ok, cf = pcall(function()
				return gp.viewModel.CFrame + offset
			end)
			if ok and cf then
				gp.viewModel.CFrame = cf
			end
		end
	end

	-- The lighting and the world of the map.
	local function updateWorld(api)
		local G = api.G
		local world = api.world

		-- the time of the day
		if G.gp_world_time then
			world.remember("clock", Lighting, "ClockTime")
			Lighting.ClockTime = G.gp_world_time_value
		else
			world.restore("clock", Lighting, "ClockTime")
		end

		-- the brightness
		if G.gp_world_brightness then
			world.remember("brightness", Lighting, "Brightness")
			Lighting.Brightness = G.gp_world_brightness_value
		else
			world.restore("brightness", Lighting, "Brightness")
		end

		-- the shadows
		if G.gp_world_shadows then
			world.remember("shadows", Lighting, "GlobalShadows")
			Lighting.GlobalShadows = false
		else
			world.restore("shadows", Lighting, "GlobalShadows")
		end

		-- the ambient light
		if G.gp_world_ambient then
			world.remember("ambient", Lighting, "Ambient")
			Lighting.Ambient = G.gp_world_ambient_color
		else
			world.restore("ambient", Lighting, "Ambient")
		end

		-- the fog
		local atmosphere = Lighting:FindFirstChild("Atmosphere")
		if atmosphere then
			if G.gp_world_fog then
				world.remember("fog", atmosphere, "Density")
				world.remember("fogcolor", atmosphere, "Color")
				atmosphere.Density = G.gp_world_fog_density
				atmosphere.Color = G.gp_world_fog_color
			else
				world.restore("fog", atmosphere, "Density")
				world.restore("fogcolor", atmosphere, "Color")
			end
		end

		-- the bloom
		local bloom = Lighting:FindFirstChild("BloomEffect")
		if bloom then
			if G.gp_world_bloom then
				world.remember("bloom", bloom, "Intensity")
				world.remember("bloomsize", bloom, "Size")
				world.remember("bloomthreshold", bloom, "Threshold")
				bloom.Intensity = G.gp_world_bloom_intensity
				bloom.Size = G.gp_world_bloom_size
				bloom.Threshold = G.gp_world_bloom_threshold
			else
				world.restore("bloom", bloom, "Intensity")
				world.restore("bloomsize", bloom, "Size")
				world.restore("bloomthreshold", bloom, "Threshold")
			end
		end

		-- the grass and the foliage of the map
		updateFoliage(api, G, world)
	end

	updateFoliage = function(api, G, world)
		if not cache.foliage or (now() - cache.foliageAt) > 1 then
			cache.foliage = { grass = nil, foliage = nil }
			for _, child in ipairs(Workspace:GetDescendants()) do
				if child.Name == "Grass" then
					cache.foliage.grass = cache.foliage.grass or child
				elseif child.Name == "Foliage" or child.Name == "Leaves" then
					cache.foliage.foliage = cache.foliage.foliage or child
				end
			end
			cache.foliageAt = now()
		end
		local grass = cache.foliage.grass
		local foliage = cache.foliage.foliage

		if grass then
			if G.gp_world_grass then
				world.remember("grass", grass, "Transparency")
				grass.Transparency = 1
			else
				world.restore("grass", grass, "Transparency")
			end
		end

		if foliage then
			if G.gp_world_foliage then
				world.remember("foliage", foliage, "Transparency")
				foliage.Transparency = 1
			else
				world.restore("foliage", foliage, "Transparency")
			end
		end
	end

	-------------------------------------------------------------------- hud
	local function updateHud(api)
		local G = api.G
		local gp = api.gp

		-- the hitmarker
		if state.hitmarkerUntil > now() then
			local centre = UserInputService:GetMouseLocation()
			local size = G.gp_hitmarker_size
			api.draw.line(
				Vector2.new(centre.x - size, centre.y - size),
				Vector2.new(centre.x + size, centre.y + size),
				G.gp_hitmarker_color,
				2
			)
			api.draw.line(
				Vector2.new(centre.x - size, centre.y + size),
				Vector2.new(centre.x + size, centre.y - size),
				G.gp_hitmarker_color,
				2
			)
		end

		-- the hit logs
		if G.gp_hit_logs then
			local y = 120
			for index = #state.hits, 1, -1 do
				local hit = state.hits[index]
				if now() - hit.at > 5 then
					table.remove(state.hits, index)
				else
					api.draw.text(Vector2.new(20, y), hit.text, G.gp_esp_name_color, 12)
					y = y + 16
				end
			end
		end
	end

	-- The sound of a hit. Roblox needs an asset, so the sound is only
	-- played when the game already ships one.
	local function playHitSound(api)
		local G = api.G
		local SoundService = game:GetService("SoundService")
		if not SoundService then
			return
		end
		for _, child in ipairs(SoundService:GetChildren()) do
			if child:IsA("Sound") then
				child.Volume = G.gp_hitsound_volume
				child:Play()
				return
			end
		end
	end

	-- The tp kill: it teleports you to the closest enemy and fires.
	local function updateTpKill(api)
		local G = api.G
		local gp = api.gp

		if not G.gp_tp_kill or not state.target then
			return
		end

		local charge = G.gp_tp_kill_charge / math.max(0.1, G.gp_shoot_speed)
		if state.tpKillAt and (now() - state.tpKillAt) < charge then
			return
		end
		state.tpKillAt = now()

		local root = gp.root
		if root and state.target.root then
			local destination = state.target.root.Position - state.target.root.CFrame.LookVector * 8
			local ok, cf = pcall(function()
				return CFrame.new(destination)
			end)
			if ok and cf then
				root.CFrame = cf
			end
		end

		if G.gp_tp_kill_auto_look and gp.camera and state.target.root then
			local ok, cf = pcall(function()
				return CFrame.lookAt(gp.camera.CFrame.Position, state.target.root.Position)
			end)
			if ok and cf then
				gp.camera.CFrame = cf
			end
		end

		fireShot(api)
	end

	------------------------------------------------------------------ util
	-- The force render shows the players the game stopped drawing.
	local function updateForceRender(api)
		local G = api.G

		if not G.gp_force_render then
			return
		end

		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			if character then
				for _, child in ipairs(character:GetDescendants()) do
					if child:IsA("BasePart") then
						child.LocalTransparencyModifier = 0
					end
				end
			end
		end
	end

	-- The position and the rotation spoofer report a different transform
	-- than the one the character really has.
	local function updateSpoofers(api)
		local G = api.G
		local gp = api.gp

		local root = gp.root
		if not root then
			return
		end

		if G.gp_position_spoofer then
			local real = state.spoofReal or root.CFrame
			state.spoofReal = real
			local offset = Vector3.new(G.gp_position_x, G.gp_position_y, G.gp_position_z)
			local ok, cf = pcall(function()
				return CFrame.new(real.Position + offset) * real.Rotation
			end)
			if ok and cf then
				root.CFrame = cf
			end
		else
			state.spoofReal = nil
		end

		if G.gp_rotation_spoofer then
			local real = state.spoofRotationReal or root.CFrame
			state.spoofRotationReal = real
			local yaw = G.gp_rotation_yaw
			if G.gp_rotation_spin then
				yaw = yaw + (now() * G.gp_rotation_spin_speed) % 360
			end
			local ok, cf = pcall(function()
				return real * CFrame.Angles(
					math.rad(G.gp_rotation_roll),
					math.rad(yaw),
					math.rad(G.gp_rotation_pitch)
				)
			end)
			if ok and cf then
				root.CFrame = cf
			end
		else
			state.spoofRotationReal = nil
		end

		-- The custom offset reports the character at another place than it
		-- really is. The offset turns around the character, so the server
		-- never sees the same position twice.
		if G.gp_custom_offset then
			local real = state.offsetReal or root.CFrame
			state.offsetReal = real
			local radius = G.gp_custom_offset_radius or 10
			local angle = (now() * 0.7) % (math.pi * 2)
			local offset = Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
			local ok, cf = pcall(function()
				return CFrame.new(real.Position + offset) * real.Rotation
			end)
			if ok and cf then
				root.CFrame = cf
			end
		else
			state.offsetReal = nil
		end
	end

	-- The fall damage is taken away by putting the health back after a fall.
	local function updateNoFall(api)
		local G = api.G
		local gp = api.gp

		local humanoid = gp.humanoid
		if not humanoid then
			return
		end

		if state.fallHooked ~= humanoid then
			state.fallHooked = humanoid
			state.fallHealth = humanoid.Health
			local signal = humanoid.StateChanged
			if signal and type(signal.Connect) == "function" then
				OVX.connect(signal, function(...)
					local newState = select(2, ...)
					if newState == Enum.HumanoidStateType.Landed then
						if api.G.gp_no_fall and state.fallHealth then
							if humanoid.Health < state.fallHealth then
								humanoid.Health = state.fallHealth
							end
						else
							state.fallHealth = humanoid.Health
						end
					elseif newState ~= Enum.HumanoidStateType.Landed then
						state.fallHealth = humanoid.Health
					end
				end)
			end
		end
	end

	-- The inventory is sorted by the price of the items.
	local function updateSortInventory(api)
		local G = api.G
		local gp = api.gp

		if not G.gp_sort_inventory then
			return
		end

		local inventory = gp.inventory
		if not inventory then
			return
		end

		local slots = {}
		for _, slot in ipairs(inventory:GetChildren()) do
			local properties = slot:FindFirstChild("ItemProperties")
			local price = properties and properties:GetAttribute("Price") or 0
			slots[#slots + 1] = { slot = slot, price = price }
		end
		table.sort(slots, function(a, b)
			if a.price == b.price then
				return tostring(a.slot.Name) < tostring(b.slot.Name)
			end
			return a.price > b.price
		end)
		for index, entry in ipairs(slots) do
			pcall(function()
				entry.slot.Parent = nil
				entry.slot.Parent = inventory
			end)
		end
	end

	-- The floor clip: the humanoid stops walking on the floor.
	local function updateFloorClip(api)
		local G = api.G
		local gp = api.gp

		local humanoid = gp.humanoid
		if not humanoid then
			return
		end

		if G.gp_floor_clip then
			if state.floorMaterial == nil then
				state.floorMaterial = humanoid.FloorMaterial
			end
			humanoid.FloorMaterial = Enum.Material.Air
		elseif state.floorMaterial ~= nil then
			humanoid.FloorMaterial = state.floorMaterial
			state.floorMaterial = nil
		end
	end

	-- The notifiers: they tell you when somebody joins or leaves.
	local function hookNotifiers()
		if state.reportHooked then
			return
		end
		state.reportHooked = true

		OVX.connect(Players.PlayerAdded, function(player)
			OVX.notify("info", "player joined", player.Name)
		end)

		OVX.connect(Players.PlayerRemoving, function(player)
			OVX.notify("warning", "player left", player.Name)
		end)
	end

	--------------------------------------------------- the features of the gaps
	-- Everything the three artifacts did that the first round of the
	-- gameplay layer did not have yet. The rows of the menu carry the
	-- canonical feature they belong to, so every one of them is written
	-- the same way: a row switches a part of the game on, and the part is
	-- put back when the row is switched off again.

	-- The names of the folders the map keeps its bodies in.
	local CORPSE_FOLDERS = { "Bodies", "DeadBodies", "Corpses", "DroppedItems", "dropped_items" }

	-- The skyboxes of Tomboy Hook, the only artifact that ships them.
	local SKYBOXES = {
		Default = {
			SkyboxLf = "rbxassetid://148943339",
			SkyboxBk = "rbxassetid://148943390",
			SkyboxDn = "rbxassetid://148943362",
			SkyboxFt = "rbxassetid://148943404",
			SkyboxRt = "rbxassetid://148943379",
			SkyboxUp = "rbxassetid://148943410",
		},
		Nebula = {
			SkyboxLf = "rbxassetid://159454286",
			SkyboxBk = "rbxassetid://159454299",
			SkyboxDn = "rbxassetid://159454296",
			SkyboxFt = "rbxassetid://159454293",
			SkyboxRt = "rbxassetid://159454300",
			SkyboxUp = "rbxassetid://159454288",
		},
		["Blue Nebula"] = {
			SkyboxBk = "rbxassetid://79187608916257",
			SkyboxDn = "rbxassetid://79187608916257",
			SkyboxFt = "rbxassetid://135345543970829",
			SkyboxLf = "rbxassetid://130684897818024",
			SkyboxRt = "rbxassetid://134117814265945",
			SkyboxUp = "rbxassetid://128019898265074",
		},
		["Setting Hills"] = {
			SkyboxLf = "rbxassetid://264909758",
			SkyboxBk = "rbxassetid://264908339",
			SkyboxDn = "rbxassetid://264907909",
			SkyboxFt = "rbxassetid://264909420",
			SkyboxRt = "rbxassetid://264908886",
			SkyboxUp = "rbxassetid://264907379",
		},
		["Blue Aurora"] = {
			SkyboxBk = "rbxassetid://12064107",
			SkyboxDn = "rbxassetid://12064152",
			SkyboxFt = "rbxassetid://12064121",
			SkyboxLf = "rbxassetid://12063984",
			SkyboxRt = "rbxassetid://12064115",
			SkyboxUp = "rbxassetid://12064131",
		},
		["Red Aurora"] = {
			SkyboxBk = "rbxassetid://401664839",
			SkyboxDn = "rbxassetid://401664862",
			SkyboxFt = "rbxassetid://401664960",
			SkyboxLf = "rbxassetid://401664901",
			SkyboxRt = "rbxassetid://401664936",
			SkyboxUp = "rbxassetid://401664960",
		},
		["Pink Vision"] = {
			SkyboxBk = "rbxassetid://6593929026",
			SkyboxDn = "rbxassetid://6593930140",
			SkyboxFt = "rbxassetid://6593931249",
			SkyboxLf = "rbxassetid://6593932587",
			SkyboxRt = "rbxassetid://6593933789",
			SkyboxUp = "rbxassetid://6593935319",
		},
		Twilight = {
			SkyboxBk = "rbxassetid://570557514",
			SkyboxDn = "rbxassetid://570557775",
			SkyboxFt = "rbxassetid://570557559",
			SkyboxLf = "rbxassetid://570557620",
			SkyboxRt = "rbxassetid://570557672",
			SkyboxUp = "rbxassetid://570557727",
		},
		Distopia = {
			SkyboxBk = "rbxassetid://2240134413",
			SkyboxDn = "rbxassetid://2240136039",
			SkyboxFt = "rbxassetid://2240130790",
			SkyboxLf = "rbxassetid://2240133550",
			SkyboxRt = "rbxassetid://2240132643",
			SkyboxUp = "rbxassetid://2240135222",
		},
		Peaceful = {
			SkyboxBk = "rbxassetid://73252679982122",
			SkyboxDn = "rbxassetid://101074061181553",
			SkyboxFt = "rbxassetid://112572775732134",
			SkyboxLf = "rbxassetid://126931573973019",
			SkyboxRt = "rbxassetid://135908172504233",
			SkyboxUp = "rbxassetid://124514468649717",
		},
	}

	-- The lines of the trash talk, one list per kind.
	local TRASH_TALK = {
		Backtrack = {
			"Forgot to set ur delay to 200ms? Nice backtrack bud.",
			"ur backtrack isnt delayed enough for me",
			"not even csgo gamesense backtrack is saving you",
			"Imagine still being backtrack-less in 2025.",
			"No backtrack, No talk",
			"all that backtrack, still cant top frag",
		},
		Casual = {
			"backtrack is just like that.",
			"oops, missed me again",
			"chasing shadows is my cardio",
			"you tried!",
			"my fake angles are a lifestyle",
			"just vibin here, dont mind me",
		},
		Exploit = {
			"u cant hit my fake angles",
			"keep dumping my fakes",
			"youre chasing shadows again",
			"that shot was for decoration",
			"fake angles too strong",
			"try hitting the real server now",
		},
		Passive = {
			"oh wow, you actually hit that? good for you",
			"must be nice having all that time to practice.",
			"wow, that was definitely a strategy.",
			"huh, interesting choice, bold even.",
			"well, at least you tried, right?",
			"that is certainly one way to do it.",
		},
	}

	-- The parts of the body the mod detector looks at.
	local BODY_PARTS = {
		Head = true,
		UpperTorso = true,
		LowerTorso = true,
		LeftFoot = true,
		LeftHand = true,
		LeftLowerArm = true,
		LeftLowerLeg = true,
		LeftUpperArm = true,
		LeftUpperLeg = true,
		RightFoot = true,
		RightHand = true,
		RightLowerArm = true,
		RightLowerLeg = true,
		RightUpperArm = true,
		RightUpperLeg = true,
	}

	-- The material of the mark a bullet leaves, the game only knows a few.
	local function materialOf(name)
		local material = Enum.Material and Enum.Material[name]
		return material or Enum.Material.SmoothPlastic
	end

	-- The status of a player of the map, the folder the game keeps it in.
	local function statusOf(player)
		local players = ReplicatedStorage:FindFirstChild("Players")
		local holder = players and player and players:FindFirstChild(player.Name)
		return holder and holder:FindFirstChild("Status")
	end

	-- The position the server has verified for a player.
	local function verifiedPos(player)
		local status = statusOf(player)
		local uac = status and status:FindFirstChild("UAC")
		local verified = uac and uac:GetAttribute("LastVerifiedPos")
		if type(verified) == "Vector3" then
			return verified
		end
		return nil
	end

	-- The kills and the deaths of a player, the game keeps them in the
	-- journey of the player.
	local function statisticsOf(player)
		local status = statusOf(player)
		local journey = status and status:FindFirstChild("Journey")
		local wipe = journey and journey:FindFirstChild("WipeStatistics")
		if wipe then
			return wipe:GetAttribute("Kills") or 0, wipe:GetAttribute("Deaths") or 0
		end
		local leaderstats = player and player:FindFirstChild("leaderstats")
		local kills = leaderstats and leaderstats:FindFirstChild("Kills")
		local deaths = leaderstats and leaderstats:FindFirstChild("Deaths")
		return (kills and kills.Value) or 0, (deaths and deaths.Value) or 0
	end

	------------------------------------------------------------------- aim
	-- The aim assist pulls the aim towards the closest enemy. The camera
	-- is moved itself or the mouse is pushed over the screen.
	local function updateAimAssist(api)
		local G = api.G
		local gp = api.gp
		local helpers = api.helpers

		if not G.gp_aim_assist then
			return
		end
		if not helpers.bindReady("gp_aim_assist_bind") then
			return
		end

		local camera = gp.camera
		if not camera then
			return
		end

		local entry = gp.target and gp.target.entry or helpers.acquireTarget()
		if not entry or not entry.root then
			return
		end

		local smoothing = math.max(0.01, math.min(1, (G.gp_aim_assist_smoothing or 20) / 100))

		if G.gp_aim_assist_method == "Mouse" then
			local screen = helpers.worldToScreen(entry.root.Position)
			if not screen then
				return
			end
			local mouse = UserInputService:GetMouseLocation()
			local dx = screen.x - mouse.x
			local dy = screen.y - mouse.y
			if type(mousemoverel) == "function" then
				pcall(mousemoverel, dx * smoothing, dy * smoothing)
			end
		else
			local position = camera.CFrame.Position
			local ok, wanted = pcall(function()
				return CFrame.new(position, entry.root.Position)
			end)
			if not ok or not wanted then
				return
			end
			local ok2, blended = pcall(function()
				return camera.CFrame:Lerp(wanted, smoothing)
			end)
			if ok2 and blended then
				camera.CFrame = blended
			end
		end
	end

	-- The bar below the crosshair that shows how good the shot is.
	local function updateCrosshairStatus(api)
		local G = api.G
		local gp = api.gp
		local helpers = api.helpers

		if not G.gp_crosshair_status then
			return
		end

		local entry = gp.target and gp.target.entry
		if not entry or not entry.part then
			return
		end

		local camera = gp.camera
		local viewport = camera and camera.ViewportSize
		local centre
		if viewport and viewport.X and viewport.Y then
			centre = Vector2.new(viewport.X / 2, viewport.Y / 2)
		else
			local mouse = UserInputService:GetMouseLocation()
			centre = Vector2.new(mouse.x, mouse.y)
		end

		local width = G.gp_status_width or 100
		local height = G.gp_status_height or 6
		local offset = G.gp_status_offset or 32

		local color = Color3.new(0, 0, 0)
		local ratio = 1

		if helpers.isVisible(entry.part) then
			color = Color3.new(0, 1, 0)
		elseif G.gp_manipulation and entry.shotPosition then
			local manipulated = helpers.distance(entry.shotPosition, camera.CFrame.Position)
			if manipulated <= 5 then
				color = Color3.new(0, 1, 0)
			else
				local blend = math.max(0, math.min(1, (manipulated - 5) / 10))
				ratio = 1 - blend
				color = Color3.new(blend, 1, 0)
			end
		end

		-- the bar sits below the kill bar of the game
		local corner = Vector2.new(centre.x - width / 2, centre.y + 20 + 6 + offset)
		api.draw.box(corner, Vector2.new(width * ratio, height), color, true)
	end

	-- The instant equip skips the animation of the weapon that is drawn.
	local function updateInstantEquip(api)
		local G = api.G
		local gp = api.gp

		local camera = gp.camera
		if not camera then
			return
		end

		if state.equipCamera ~= camera then
			state.equipCamera = camera
			if camera.ChildAdded then
				OVX.connect(camera.ChildAdded, function(child)
					if not api.G.gp_instant_equip then
						return
					end
					if not child:IsA("Model") then
						return
					end
					local humanoid = child:FindFirstChildOfClass("Humanoid")
					local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
					if not animator or type(animator.GetPlayingAnimationTracks) ~= "function" then
						return
					end
					for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
						local animation = track.Animation
						if animation and animation.Name == "Equip" then
							pcall(function()
								track:AdjustSpeed(15)
								track.TimePosition = track.Length - 0.01
							end)
						end
					end
				end)
			end
		end
	end

	------------------------------------------------------------------- gun
	-- The sprint animation of the weapon is switched off.
	local function updateSprintAnimation(api)
		local G = api.G

		if not G.gp_remove_sprint_anim then
			return
		end

		local player = Players.LocalPlayer
		local status = statusOf(player)
		local variables = status and status:FindFirstChild("GameplayVariables")
		local sprinting = variables and variables:FindFirstChild("Sprinting")
		if sprinting then
			pcall(function()
				sprinting.Value = false
			end)
		end
	end

	-- The stab animation of the knife plays faster.
	local function updateRapidKnife(api)
		local G = api.G
		local gp = api.gp

		if not G.gp_rapid_knife then
			return
		end

		local character = gp.character
		if not character then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
		if not animator or type(animator.GetPlayingAnimationTracks) ~= "function" then
			return
		end
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			local animation = track.Animation
			local name = animation and animation.Name
			if name == "Use" or name == "UseAlt" or name == "Stab" then
				pcall(function()
					track:AdjustSpeed(G.gp_swing_rate or 1)
				end)
			end
		end
	end

	-- The recoil of every rifle of the game is taken away.
	local function updateInstantMosin(api)
		local G = api.G

		local ammoTypes = ReplicatedStorage:FindFirstChild("AmmoTypes")
		if not ammoTypes then
			return
		end

		if not G.gp_instant_mosin then
			for ammo, value in pairs(state.recoilOriginal) do
				pcall(function()
					ammo:SetAttribute("RecoilStrength", value)
				end)
			end
			state.recoilOriginal = {}
			return
		end

		for _, ammo in ipairs(ammoTypes:GetChildren()) do
			if state.recoilOriginal[ammo] == nil then
				state.recoilOriginal[ammo] = ammo:GetAttribute("RecoilStrength")
			end
			pcall(function()
				ammo:SetAttribute("RecoilStrength", 1)
			end)
		end
	end

	---------------------------------------------------------------- desync
	-- The character sits down while a resolver moves it.
	local function setSit(api, sitting)
		local humanoid = api.gp.humanoid
		if not humanoid then
			return
		end
		pcall(function()
			humanoid.Sit = sitting
		end)
	end

	-- The resolvers: the underground bind, the sky peek and the tp peek.
	local function updateResolvers(api)
		local G = api.G
		local gp = api.gp
		local helpers = api.helpers

		local root = gp.root
		if not root then
			return
		end

		-- the character is held under the map while the bind is held
		local underground = G.gp_ug_resolver and helpers.bindReady("gp_ug_resolver_bind")
		if underground then
			if not state.ugBase then
				state.ugBase = root.CFrame
			end
			local depth = G.gp_ug_resolver_depth or 30
			local base = state.ugBase
			local position = Vector3.new(root.Position.X, base.Position.Y - depth, root.Position.Z)
			local ok, cf = pcall(function()
				return CFrame.new(position)
			end)
			if ok and cf then
				root.CFrame = cf
			end
		else
			state.ugBase = nil
		end

		-- the sky peek lifts the character into the air
		local shouldSit = false
		if G.gp_sky_peek then
			if not state.skyPeek then
				state.skyPeek = {
					expires = now() + (G.gp_sky_peek_timeout or 5),
					base = root.CFrame,
				}
			end
			if now() < state.skyPeek.expires then
				local height = G.gp_sky_peek_height or 20
				local base = state.skyPeek.base
				local position = Vector3.new(base.Position.X, base.Position.Y + height, base.Position.Z)
				local ok, cf = pcall(function()
					return CFrame.new(position)
				end)
				if ok and cf then
					root.CFrame = cf
				end
				if G.gp_sit_resolve then
					shouldSit = true
				end
			else
				state.skyPeek = nil
			end
		else
			state.skyPeek = nil
		end

		-- the tp peek puts the character onto the target
		if G.gp_tp_peek then
			local entry = gp.target and gp.target.entry or helpers.acquireTarget()
			if not state.tpPeek then
				state.tpPeek = {
					expires = now() + (G.gp_tp_peek_timeout or 5),
					base = root.CFrame,
				}
			end
			if entry and entry.root and now() < state.tpPeek.expires then
				local height = G.gp_tp_peek_height or 5
				local position = Vector3.new(
					entry.root.Position.X,
					entry.root.Position.Y + height,
					entry.root.Position.Z
				)
				local ok, cf = pcall(function()
					return CFrame.new(position, entry.root.Position)
				end)
				if ok and cf then
					root.CFrame = cf
				end
				if G.gp_sit_resolve then
					shouldSit = true
				end
			else
				state.tpPeek = nil
			end
		else
			state.tpPeek = nil
		end

		if shouldSit then
			setSit(api, true)
			state.resolverSitting = true
		elseif state.resolverSitting then
			setSit(api, false)
			state.resolverSitting = false
		end

		-- the server resolver puts the character where the server has it
		if G.gp_server_resolver then
			local verified = verifiedPos(Players.LocalPlayer)
			if verified then
				local ok, cf = pcall(function()
					return CFrame.new(verified)
				end)
				if ok and cf then
					root.CFrame = cf
				end
			end
		end
	end

	-- The stream sync asks the game to stream the area around the players
	-- that are hidden from the client.
	local function updateStreamSync(api)
		local G = api.G
		local gp = api.gp
		local helpers = api.helpers

		if not G.gp_stream_sync then
			state.streamRequested = {}
			state.streamAt = 0
			return
		end

		local stamp = now()
		if state.streamAt and (stamp - state.streamAt) < 0.5 then
			return
		end
		state.streamAt = stamp

		local root = gp.root
		if not root then
			return
		end

		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= gp.player then
				local verified = verifiedPos(player)
				if verified then
					local far = helpers.distance(root.Position, verified)
					if far <= 12000 then
						local last = state.streamRequested[player]
						if not last or (stamp - last) > 1.5 then
							state.streamRequested[player] = stamp
							pcall(function()
								gp.player:RequestStreamAroundAsync(verified, 0.5)
							end)
						end
					end
				end
			end
		end
	end

	------------------------------------------------------------------- esp
	-- The desyncing marker: the players that are further away from the
	-- server than they look.
	local function updateDesyncingEsp(api)
		local G = api.G
		local helpers = api.helpers

		if not G.gp_desyncing then
			return
		end

		local threshold = G.gp_desyncing_threshold or 3

		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= Players.LocalPlayer then
				local character = player.Character
				local root = character and character:FindFirstChild("HumanoidRootPart")
				local verified = verifiedPos(player)
				if root and verified then
					local off = helpers.distance(root.Position, verified)
					if off >= threshold then
						local screen = helpers.worldToScreen(root.Position)
						if screen then
							api.draw.text(
								screen,
								string.format("Desyncing (%.1f)", off),
								G.gp_desyncing_color,
								11,
								nil,
								nil,
								G.gp_desyncing_outline_color
							)
						end
					end
				end
			end
		end
	end

	-- The bodies of the map.
	local function corpseList(api)
		local list = {}
		local seen = {}

		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			if character and character ~= api.gp.character then
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				if humanoid and humanoid.Health <= 0 and not seen[character] then
					seen[character] = true
					list[#list + 1] = { model = character, player = player, own = false }
				end
			end
		end

		for _, name in ipairs(CORPSE_FOLDERS) do
			local folder = api.helpers.safeFind(Workspace, name)
			if folder then
				for _, child in ipairs(folder:GetChildren()) do
					if child:IsA("Model") and not seen[child] then
						local humanoid = child:FindFirstChildOfClass("Humanoid")
						if humanoid then
							seen[child] = true
							list[#list + 1] = { model = child, player = nil, own = false }
						end
					end
				end
			end
		end

		return list
	end

	-- The corpse marker of the bodies that are lying on the map.
	local function updateCorpseEsp(api)
		local G = api.G
		local helpers = api.helpers

		if not G.gp_corpse then
			return
		end

		for _, corpse in ipairs(corpseList(api)) do
			local root = corpse.model:FindFirstChild("HumanoidRootPart")
			local head = corpse.model:FindFirstChild("Head")
			local anchor = root or head
			if anchor then
				local screen = helpers.worldToScreen(anchor.Position)
				if screen then
					local color = G.gp_corpse_color
					if corpse.own and G.gp_corpse_local then
						color = G.gp_corpse_local_color
					end
					local text = ""
					if G.gp_corpse_name then
						text = corpse.player and (corpse.player.DisplayName or corpse.player.Name)
							or corpse.model.Name
					end
					if G.gp_corpse_distance and helpers.distance(anchor.Position, api.gp.camera.CFrame.Position) > 0 then
						local metres = math.floor(helpers.distance(anchor.Position, api.gp.camera.CFrame.Position) * 0.333)
						text = text ~= "" and (text .. " " .. metres .. "m") or (metres .. "m")
					end
					if text ~= "" then
						local outline = G.gp_corpse_outline and G.gp_corpse_outline_color or nil
						api.draw.text(screen, text, color, 11, nil, nil, outline)
					end
				end
			end
		end
	end

	-- The players with a kill and death ratio that is too good.
	local function updateHighKd(api)
		local G = api.G
		local helpers = api.helpers

		if not G.gp_high_kd then
			return
		end

		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= Players.LocalPlayer then
				local kills, deaths = statisticsOf(player)
				if kills >= 15 and deaths > 0 then
					local ratio = kills / deaths
					if ratio > 5 then
						local character = player.Character
						local head = character and character:FindFirstChild("Head")
						if head then
							local screen = helpers.worldToScreen(head.Position)
							if screen then
								api.draw.text(screen, string.format("KD %.1f", ratio), G.gp_desyncing_color, 11)
							end
						end
					end
				end
			end
		end
	end

	-- A small marker on every player that is around you.
	local function updateOtherEsp(api)
		local G = api.G
		local helpers = api.helpers

		if not G.gp_other_esp then
			return
		end

		local camera = api.gp.camera
		if not camera then
			return
		end

		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= Players.LocalPlayer then
				local character = player.Character
				local root = character and character:FindFirstChild("HumanoidRootPart")
				if root then
					local far = helpers.distance(camera.CFrame.Position, root.Position)
					if far <= (G.gp_other_esp_distance or 1300) then
						local screen = helpers.worldToScreen(root.Position)
						if screen then
							api.draw.box(
								Vector2.new(screen.x - 2, screen.y - 2),
								Vector2.new(4, 4),
								G.gp_esp_name_color,
								true
							)
						end
					end
				end
			end
		end
	end

	----------------------------------------------------------------- world
	-- The clouds, the sky, the potato mode, the glare and the haze.
	local function updateWorldExtras(api)
		local G = api.G
		local world = api.world

		-- the clouds over the map
		local terrain = Workspace:FindFirstChild("Terrain")
		local clouds = terrain and terrain:FindFirstChildOfClass("Clouds")
		if clouds then
			if G.gp_no_clouds then
				world.remember("clouds", clouds, "Enabled")
				clouds.Enabled = false
			else
				world.restore("clouds", clouds, "Enabled")
			end
		end

		-- the sky of the map
		if G.gp_skybox and G.gp_skybox ~= "None" and state.skybox ~= G.gp_skybox then
			state.skybox = G.gp_skybox
			local assets = SKYBOXES[G.gp_skybox]
			if assets then
				local sky = Lighting:FindFirstChildOfClass("Sky")
				if not sky then
					sky = Instance.new("Sky")
					sky.Parent = Lighting
					state.skyCreated = sky
				end
				for property, id in pairs(assets) do
					pcall(function()
						sky[property] = id
					end)
				end
			end
		elseif (not G.gp_skybox or G.gp_skybox == "None") and state.skyCreated then
			pcall(function()
				state.skyCreated:Destroy()
			end)
			state.skyCreated = nil
			state.skybox = nil
		end

		-- the extreme potato mode
		if G.gp_potato then
			if terrain then
				world.remember("potatoDecoration", terrain, "Decoration")
				terrain.Decoration = false
				world.remember("potatoWaveSize", terrain, "WaterWaveSize")
				terrain.WaterWaveSize = 0
				world.remember("potatoWaveSpeed", terrain, "WaterWaveSpeed")
				terrain.WaterWaveSpeed = 0
				world.remember("potatoReflectance", terrain, "WaterReflectance")
				terrain.WaterReflectance = 0
				world.remember("potatoTransparency", terrain, "WaterTransparency")
				terrain.WaterTransparency = 0
			end
			world.remember("potatoShadows", Lighting, "GlobalShadows")
			Lighting.GlobalShadows = false
			world.remember("potatoFog", Lighting, "FogEnd")
			Lighting.FogEnd = 9e9
			for _, child in ipairs(Lighting:GetChildren()) do
				if child:IsA("PostEffect") or child:IsA("Atmosphere") or child:IsA("Sky") or child:IsA("Clouds") then
					world.remember("potato_" .. child.Name, child, "Enabled")
					child.Enabled = false
				end
			end
			for _, part in ipairs(workspaceParts()) do
				if state.potatoParts[part] == nil then
					state.potatoParts[part] = {
						material = part.Material,
						reflectance = part.Reflectance,
						shadow = part.CastShadow,
					}
				end
				part.Material = materialOf("SmoothPlastic")
				part.Reflectance = 0
				part.CastShadow = false
			end
		else
			for part, original in pairs(state.potatoParts) do
				pcall(function()
					part.Material = original.material
					part.Reflectance = original.reflectance
					part.CastShadow = original.shadow
				end)
			end
			state.potatoParts = {}
			world.restore("potatoDecoration", terrain, "Decoration")
			world.restore("potatoWaveSize", terrain, "WaterWaveSize")
			world.restore("potatoWaveSpeed", terrain, "WaterWaveSpeed")
			world.restore("potatoReflectance", terrain, "WaterReflectance")
			world.restore("potatoTransparency", terrain, "WaterTransparency")
			world.restore("potatoShadows", Lighting, "GlobalShadows")
			world.restore("potatoFog", Lighting, "FogEnd")
			for _, child in ipairs(Lighting:GetChildren()) do
				if child:IsA("PostEffect") or child:IsA("Atmosphere") or child:IsA("Sky") or child:IsA("Clouds") then
					world.restore("potato_" .. child.Name, child, "Enabled")
				end
			end
		end

		-- the glare and the haze of the lighting
		local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
		local glareTarget = atmosphere or Lighting
		local hazeTarget = atmosphere or Lighting
		if G.gp_override_glare then
			world.remember("glare", glareTarget, "Glare")
			glareTarget.Glare = G.gp_glare or 0
		else
			world.restore("glare", glareTarget, "Glare")
		end
		if G.gp_override_haze then
			world.remember("haze", hazeTarget, "Haze")
			hazeTarget.Haze = G.gp_haze or 0
		else
			world.restore("haze", hazeTarget, "Haze")
		end

		-- the colours of the ground
		if terrain and terrain.SetMaterialColor then
			local colours = {
				Grass = G.gp_terrain_grass,
				Ground = G.gp_terrain_ground,
				LeafyGrass = G.gp_terrain_leafy,
				Rock = G.gp_terrain_rock,
				Sand = G.gp_terrain_sand,
			}
			if G.gp_terrain_colours then
				if next(state.terrainOriginal) == nil then
					for name in pairs(colours) do
						local material = Enum.Material and Enum.Material[name]
						if material and terrain.GetMaterialColor then
							local ok, colour = pcall(function()
								return terrain:GetMaterialColor(material)
							end)
							if ok and colour then
								state.terrainOriginal[name] = colour
							end
						end
					end
				end
				for name, colour in pairs(colours) do
					local material = Enum.Material and Enum.Material[name]
					if material and colour then
						pcall(function()
							terrain:SetMaterialColor(material, colour)
						end)
					end
				end
			elseif next(state.terrainOriginal) ~= nil then
				for name, original in pairs(state.terrainOriginal) do
					local material = Enum.Material and Enum.Material[name]
					if material and original then
						pcall(function()
							terrain:SetMaterialColor(material, original)
						end)
					end
				end
				state.terrainOriginal = {}
			end
		end
	end

	-- The extractions and the cars of the map.
	local function updateWorldObjects(api)
		local G = api.G
		local helpers = api.helpers

		if not G.gp_show_extractions and not G.gp_show_cars then
			return
		end

		for _, part in ipairs(workspaceParts()) do
			local name = part.Name:lower()
			local isExtraction = name:find("exit") or name:find("extract")
			local isCar = name:find("car") or name:find("vehicle") or name:find("uaz")
			if (G.gp_show_extractions and isExtraction) or (G.gp_show_cars and isCar) then
				applyHighlight(part, Color3.fromRGB(0, 255, 80), Color3.fromRGB(0, 255, 80), 0.6)
			end
		end
	end

	-------------------------------------------------------------- movement
	-- The jump hack, the drowning, the water and the items.
	local function updateMovementExtras(api)
		local G = api.G
		local gp = api.gp

		local humanoid = gp.humanoid
		if humanoid then
			-- the jump height of the character
			if G.gp_jump_hack then
				if state.jumpHeight == nil then
					state.jumpHeight = humanoid.JumpHeight
				end
				humanoid.JumpHeight = G.gp_jump_height or 3
			elseif state.jumpHeight ~= nil then
				humanoid.JumpHeight = state.jumpHeight
				state.jumpHeight = nil
			end

			-- the character does not swim
			if G.gp_no_water_physics then
				state.waterPhysicsDisabled = true
				pcall(function()
					humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
				end)
			elseif state.waterPhysicsDisabled then
				state.waterPhysicsDisabled = false
				pcall(function()
					humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming, true)
				end)
			end
		end

		-- the drowning is switched off
		if G.gp_no_drown then
			local remotes = gp.remotes or {}
			local drown = remotes.drown
			if not state.drownHooked and drown and type(hookmetamethod) == "function" then
				state.drownHooked = true
				local originalDrown
				local ok, returned = pcall(hookmetamethod, drown, "FireServer", function(self, ...)
					if api.G.gp_no_drown then
						return nil
					end
					local invoke = type(originalDrown) == "function" and originalDrown or drown.FireServer
					return invoke(self, ...)
				end)
				if ok and type(returned) == "function" then
					originalDrown = returned
				end
			end
			-- the water blur of the interface is taken away as well
			local blur = api.helpers.safeFind(api.gp.player and api.gp.player.PlayerGui, "WaterBlur")
			if blur then
				api.world.remember("waterBlur", blur, "Size")
				blur.Size = UDim2.new(0, 0, 0, 0)
			end
		else
			local blur = api.helpers.safeFind(api.gp.player and api.gp.player.PlayerGui, "WaterBlur")
			if blur then
				api.world.restore("waterBlur", blur, "Size")
			end
		end

		-- the landmines of the map are taken away
		if G.gp_remove_mines then
			for _, part in ipairs(workspaceParts()) do
				local name = part.Name:lower()
				if name:find("landmine") or name:find("mine") then
					if state.mines[part] == nil then
						state.mines[part] = {
							transparency = part.Transparency,
							collide = part.CanCollide,
						}
					end
					if part.Parent then
						part.Transparency = 1
						part.CanCollide = false
					end
				end
			end
		elseif next(state.mines) ~= nil then
			for part, original in pairs(state.mines) do
				pcall(function()
					part.Transparency = original.transparency
					part.CanCollide = original.collide
				end)
			end
			state.mines = {}
		end
	end

	-- The multi use sends the consume remote more than once.
	local function hookMultiUse(api)
		if state.multiUseHooked then
			return
		end

		local remotes = api.gp.remotes or {}
		local consume = remotes.consume
		if not consume or type(hookmetamethod) ~= "function" then
			return
		end

		state.multiUseHooked = true
		local originalConsume
		local ok, returned = pcall(hookmetamethod, consume, "FireServer", function(self, ...)
			local invoke = type(originalConsume) == "function" and originalConsume or consume.FireServer
			if state.multiUseBusy then
				return invoke(self, ...)
			end
			state.multiUseBusy = true
			local args = { ... }
			local okCall, result = pcall(invoke, self, unpack(args))
			if api.G.gp_multi_use then
				local times = math.max(1, api.G.gp_multi_use_times or 2)
				for _ = 2, times do
					pcall(invoke, self, unpack(args))
				end
			end
			state.multiUseBusy = false
			if okCall then
				return result
			end
			return nil
		end)
		if ok and type(returned) == "function" then
			originalConsume = returned
		end
	end

	------------------------------------------------------------------ view
	-- The picture of the camera is stretched.
	local function updateAspectRatio(api)
		local G = api.G
		local gp = api.gp

		local camera = gp.camera
		if not camera or not G.gp_aspect_ratio then
			return
		end

		local horizontal = (G.gp_ratio_horizontal or 100) / 100
		local vertical = (G.gp_ratio_vertical or 100) / 100

		local ok, cf = pcall(function()
			local parts = camera.CFrame:GetComponents()
			return CFrame.new(
				parts[1] * horizontal,
				parts[2] * vertical,
				parts[3] * horizontal,
				parts[4], parts[5], parts[6] * vertical,
				parts[7], parts[8], parts[9] * vertical,
				parts[10] * horizontal, parts[11], parts[12] * vertical
			)
		end)
		if ok and cf then
			camera.CFrame = cf
		end
	end

	-- The effects the game draws over the picture are taken away.
	local function updateScreenRemovals(api)
		local G = api.G
		local helpers = api.helpers

		if not G.gp_screen_removals and not state.screenRemovalsApplied then
			return
		end

		local selected = {}
		if G.gp_screen_removals then
			state.screenRemovalsApplied = true
			for _, name in ipairs(G.gp_remove_elements or {}) do
				selected[name] = true
			end
		else
			state.screenRemovalsApplied = false
		end

		local player = Players.LocalPlayer
		local gui = player and player:FindFirstChildOfClass("PlayerGui")
		if not gui then
			return
		end

		local main = gui:FindFirstChild("MainGui")
		local frame = main and main:FindFirstChild("MainFrame")
		local backpack = frame and frame:FindFirstChild("BackpackFrame")

		if backpack then
			for _, child in ipairs(backpack:GetChildren()) do
				if child:IsA("Frame") then
					local background = selected["Inventory Background"]
					pcall(function()
						child.BackgroundTransparency = background and 1 or 0.05
					end)
					local decor = child:FindFirstChild("Decor")
					if decor then
						local decoration = selected["Inventory Decoration"]
						pcall(function()
							decor.Visible = not decoration
						end)
					end
				end
			end
		end

		local noInset = gui:FindFirstChild("NoInsetGui")
		local mainFrame = noInset and noInset:FindFirstChild("MainFrame")
		local effects = mainFrame and mainFrame:FindFirstChild("ScreenEffects")
		if effects then
			local helmet = effects:FindFirstChild("HelmetMask")
			local visor = effects:FindFirstChild("Visor")
			local mask = effects:FindFirstChild("Mask")
			local parallax = effects:FindFirstChild("Parallax")
			local flashbang = effects:FindFirstChild("Flashbang")

			local hideVisor = selected["Visor"]
			for _, node in ipairs({ helmet, visor, mask }) do
				if node then
					pcall(function()
						node.Visible = not hideVisor
					end)
				end
			end

			if parallax then
				local inner = parallax:FindFirstChild("Parallax") or parallax
				pcall(function()
					inner.Visible = not selected["Parallax"]
				end)
			end

			if flashbang then
				local image = flashbang:FindFirstChild("ImageLabel") or flashbang
				pcall(function()
					image.Visible = not selected["Flashbang"]
				end)
			end

			if mask then
				local gp5 = mask:FindFirstChild("GP5")
				local gasMask = gp5 and gp5:FindFirstChild("GasMask")
				if gasMask then
					if selected["Gas Mask"] then
						pcall(function()
							if gasMask.IsPlaying then
								gasMask:Stop()
							end
						end)
					end
				end
			end
		end

		local blur = helpers.safeFind(gui, "InventoryBlur") or helpers.safeFind(Lighting, "InventoryBlur")
		if blur then
			pcall(function()
				blur.Enabled = not selected["Inventory Blur"]
			end)
		end
	end

	-- The whiz of the game is turned down.
	local function updateWhiz(api)
		local G = api.G

		if not G.gp_override_whiz then
			if next(state.whizOriginal) ~= nil then
				for sound, original in pairs(state.whizOriginal) do
					pcall(function()
						sound.Volume = original
					end)
				end
				state.whizOriginal = {}
			end
			return
		end

		local volume = G.gp_whiz_volume or 0.5
		local player = Players.LocalPlayer
		local gui = player and player:FindFirstChildOfClass("PlayerGui")
		local sfx = api.helpers.safeFind(Workspace, "SFX") or (gui and api.helpers.safeFind(gui, "SFX"))
		local whiz = sfx and sfx:FindFirstChild("Whiz")
		if not whiz then
			return
		end

		for _, child in ipairs(whiz:GetChildren()) do
			if child:IsA("Sound") then
				if state.whizOriginal[child] == nil then
					state.whizOriginal[child] = child.Volume
				end
				pcall(function()
					child.Volume = volume
				end)
			end
		end
	end

	-- The look indicator lists the players that look at you.
	local function updateLookIndicator(api)
		local G = api.G
		local gp = api.gp
		local helpers = api.helpers

		if not G.gp_look_indicator then
			return
		end

		local character = gp.character
		local head = character and character:FindFirstChild("Head")
		if not head then
			return
		end

		local threshold = G.gp_look_threshold or 85
		local list = {}

		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= Players.LocalPlayer then
				local other = player.Character
				local otherHead = other and other:FindFirstChild("Head")
				local otherRoot = other and other:FindFirstChild("HumanoidRootPart")
				if otherHead and otherRoot then
					local delta = helpers.subtract(otherHead.Position, head.Position)
					local length = helpers.magnitude(delta)
					if length > 1 and length < 2000 then
						local flat = Vector3.new(delta.x, 0, delta.z)
						local look = otherRoot.CFrame.LookVector
						local flatLook = Vector3.new(look.x, 0, look.z)
						local flatLength = helpers.magnitude(flatLook)
						local ownFlat = helpers.magnitude(flat)
						if flatLength > 0 and ownFlat > 0 then
							local alignment = helpers.unit(flatLook)
							local own = helpers.unit(flat)
							local percent = math.max(0, math.min(100,
								(alignment.x * own.x + alignment.z * own.z) * 100
							))
							if percent >= threshold then
								list[#list + 1] = {
									player = player,
									percent = percent,
									metres = length * 0.333,
								}
							end
						end
					end
				end
			end
		end

		table.sort(list, function(a, b)
			return a.percent > b.percent
		end)

		for index, entry in ipairs(list) do
			local name = entry.player.DisplayName or entry.player.Name
			api.draw.text(
				Vector2.new(20, 40 + (index - 1) * 16),
				string.format("%s  %d%%  %dm", name, math.floor(entry.percent), math.floor(entry.metres)),
				G.gp_look_text_color,
				11,
				nil,
				nil,
				G.gp_look_outline_color
			)
		end
	end

	-- The pitch of the character is drawn on the screen.
	local function updatePitchVisualizer(api)
		local G = api.G
		local gp = api.gp

		if not G.gp_visualize_pitch then
			return
		end

		local pitch = G.gp_custom_pitch and (G.gp_pitch_value or 0) or 0
		local attribute = gp.root and gp.root:GetAttribute("UpAngle")
		if type(attribute) == "number" then
			pitch = attribute
		end

		api.draw.text(
			Vector2.new(20, 20),
			string.format("pitch %.2f", pitch),
			G.gp_look_text_color,
			11
		)
	end

	-- The sparkles that burst where a shot hit.
	local function spawnHitEffect(position, amount)
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.Transparency = 1
		part.Size = Vector3.new(1, 1, 1)
		part.Position = position
		part.Parent = Workspace

		local emitter = Instance.new("ParticleEmitter")
		emitter.Rate = 0
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Parent = part

		pcall(function()
			emitter.Lifetime = NumberRange.new(1, 2)
			emitter.Speed = NumberRange.new(15, 40)
			emitter.SpreadAngle = Vector2.new(360, 360)
			emitter.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1.5),
				NumberSequenceKeypoint.new(1, 0),
			})
			emitter.Color = ColorSequence.new(Color3.new(1, 1, 1))
			emitter:Emit(amount or 100)
		end)

		Debris:AddItem(part, 3)
	end

	-- The mark a bullet leaves where it hit.
	local function spawnBulletImpact(api, position)
		local G = api.G

		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(0.6, 0.6, 0.6)
		part.Material = materialOf(G.gp_bullet_material or "ForceField")
		part.Color = G.gp_bullet_color or Color3.fromRGB(255, 98, 127)
		part.Transparency = 0.35
		part.Position = position
		part.Parent = Workspace

		Debris:AddItem(part, G.gp_bullet_lifetime or 1.5)
	end

	-- The bullets of the game are watched, so the mark of a hit can be
	-- put where the bullet ended.
	local function updateBulletImpacts(api)
		local G = api.G
		local gp = api.gp

		if not G.gp_bullet_impacts then
			gp.bullets = {}
			return
		end

		local bullets = gp.bullets or {}
		local alive = {}

		for _, entry in ipairs(bullets) do
			local bullet = entry.bullet
			local position = entry.position
			if bullet and bullet.Parent then
				pcall(function()
					if bullet.Position then
						position = bullet.Position
					elseif bullet.PrimaryPart and bullet.PrimaryPart.Position then
						position = bullet.PrimaryPart.Position
					end
				end)
				alive[#alive + 1] = { bullet = bullet, position = position }
			elseif position then
				spawnBulletImpact(api, position)
			end
		end

		gp.bullets = alive
	end

	------------------------------------------------------------------- hud
	-- The burst of particles where your own shot hit.
	local function updateHitVfx(api)
		local G = api.G

		if not G.gp_hit_vfx then
			return
		end

		local particles = G.gp_hit_vfx_particles or { "Shards" }
		local selected = {}
		for _, name in ipairs(particles) do
			selected[name] = true
		end

		local textures = {
			Glow = "rbxasset://textures/particles/smoke_main.dds",
			Shards = "rbxasset://textures/particles/sparkles_main.dds",
			Shine = "rbxasset://textures/particles/sparkles_main.dds",
			Star = "rbxasset://textures/particles/smoke_main.dds",
		}

		for name, texture in pairs(textures) do
			if selected[name] then
				state.hitVfxTexture = texture
				break
			end
		end
	end

	-- The numbers of the session are drawn on the screen.
	local function updateSessionData(api)
		local G = api.G

		local player = Players.LocalPlayer
		local gui = player and player:FindFirstChildOfClass("PlayerGui")

		-- the interface of the game is hidden when hide ui is active
		if gui then
			local map = { ["Main Gui"] = "MainGui", ["Server Info"] = "ServerInfo" }
			local hideWanted = {}
			if G.gp_hide_ui then
				for _, label in ipairs(G.gp_hide_elements or {}) do
					local target = map[label] or label
					hideWanted[target] = true
				end
			end
			for _, target in pairs(map) do
				local node = gui:FindFirstChild(target)
				if node then
					if hideWanted[target] then
						state.uiHidden[target] = true
						pcall(function()
							if node:IsA("LayerCollector") then
								node.Enabled = false
							else
								node.Visible = false
							end
						end)
					elseif state.uiHidden[target] then
						state.uiHidden[target] = nil
						pcall(function()
							if node:IsA("LayerCollector") then
								node.Enabled = true
							else
								node.Visible = true
							end
						end)
					end
				end
			end
		end

		-- the server info bar is spoofed and trimmed when spoof client data is on
		local serverInfo = gui and gui:FindFirstChild("ServerInfo")
		if serverInfo then
			local frame = serverInfo:FindFirstChild("Frame") or serverInfo
			local originalLabel = frame:FindFirstChild("serverInfo")
			local cloneLabel = frame:FindFirstChild("_serverInfo")

			local spoofSelected = {}
			for _, item in ipairs(G.gp_client_info or {}) do
				spoofSelected[item] = true
			end
			local removalSelected = {}
			for _, item in ipairs(G.gp_client_removals or {}) do
				removalSelected[item] = true
			end

			local removalNodes = {
				["Network Data"] = frame:FindFirstChild("DataLabel") or serverInfo:FindFirstChild("Network Data", true),
				["Client FPS"] = frame:FindFirstChild("clientFPS") or serverInfo:FindFirstChild("Client FPS", true),
				["Server FPS"] = frame:FindFirstChild("serverFPS") or serverInfo:FindFirstChild("Server FPS", true),
			}

			if G.gp_spoof_client_data then
				state.spoofApplied = true
				if originalLabel then
					if not cloneLabel then
						local ok, cloned = pcall(function()
							local c = originalLabel:Clone()
							c.Name = "_serverInfo"
							c.Parent = frame
							return c
						end)
						if ok then
							cloneLabel = cloned
						end
					end
					if cloneLabel then
						local text = tostring(originalLabel.Text or "")
						if spoofSelected["Version"] then
							text = text:gsub("^[^|]+%s*|", "1.0 |")
						end
						if spoofSelected["User ID"] then
							text = text:gsub("|%s*#%d+", "| #1989")
						end
						if spoofSelected["Location"] then
							text = text:gsub("Server Location:%s*[^|]+", "Server Location: OVX ")
						end
						if spoofSelected["Job ID"] then
							text = text:gsub("|%s*[^|]+%s*$", "| overtonight")
						end
						pcall(function()
							originalLabel.Visible = false
							cloneLabel.Text = text
							cloneLabel.Visible = true
						end)
					end
				end
				for label, node in pairs(removalNodes) do
					if node then
						pcall(function()
							node.Visible = not removalSelected[label]
						end)
					end
				end
			elseif state.spoofApplied then
				state.spoofApplied = false
				if originalLabel then
					pcall(function()
						originalLabel.Visible = true
					end)
				end
				if cloneLabel then
					pcall(function()
						cloneLabel.Visible = false
					end)
				end
				for _, node in pairs(removalNodes) do
					if node then
						pcall(function()
							node.Visible = true
						end)
					end
				end
			end
		end

		if not G.gp_session_data then
			return
		end

		local wanted = {}
		for _, name in ipairs(G.gp_data_elements or {}) do
			wanted[name] = true
		end

		local values = {}
		if wanted["Player Count"] then
			values[#values + 1] = "players " .. tostring(#Players:GetPlayers())
		end
		if wanted["Server Time"] then
			values[#values + 1] = "time " .. tostring(math.floor(now() * 10) % 100)
		end
		if wanted["Weather"] then
			values[#values + 1] = "weather clear"
		end

		local kills, deaths = 0, 0
		local status = statusOf(player)
		local journey = status and status:FindFirstChild("Journey")
		local wipe = journey and journey:FindFirstChild("WipeStatistics")
		if wipe then
			kills = wipe:GetAttribute("Kills") or 0
			deaths = wipe:GetAttribute("Deaths") or 0
		end
		if wanted["KD"] then
			values[#values + 1] = "kd " .. string.format("%.2f", deaths > 0 and (kills / deaths) or 0)
		end
		if wanted["Kills"] then
			values[#values + 1] = "kills " .. tostring(kills)
		end
		if wanted["Deaths"] then
			values[#values + 1] = "deaths " .. tostring(deaths)
		end

		if #values == 0 then
			return
		end

		local text = table.concat(values, "   ")
		api.draw.text(Vector2.new(20, 4), text, G.gp_look_text_color, 11, nil, nil, G.gp_look_outline_color)
	end

	------------------------------------------------------------------ util
	-- The detector looks for the players that do not play fair.
	local function scanPlayers(api)
		local G = api.G

		for _, player in ipairs(Players:GetPlayers()) do
			if G.gp_mod_detector and player ~= Players.LocalPlayer and not state.modWarned[player] then
				local found = false

				-- a premium or an admin account
				local status = statusOf(player)
				local variables = status and status:FindFirstChild("GameplayVariables")
				local premium = variables and variables:GetAttribute("PremiumLevel")
				if type(premium) == "number" and premium >= 4 then
					found = true
				end

				-- a body that cannot be seen
				local character = player.Character
				if character then
					for _, child in ipairs(character:GetChildren()) do
						if BODY_PARTS[child.Name] and child:IsA("BasePart") and child.Transparency >= 1 then
							found = true
							break
						end
					end
				end

				if found then
					state.modWarned[player] = true
					OVX.notify("warning", "mod detector", player.Name .. " looks like a mod")
				end
			end

			if G.gp_cheat_detector and player ~= Players.LocalPlayer and not state.cheatWarned[player] then
				local kills, deaths = statisticsOf(player)
				if deaths <= 0 then
					deaths = 1
				end
				if kills <= 0 then
					kills = 1
				end
				local ratio = kills / deaths
				if kills >= 15 and ratio >= 5 then
					state.cheatWarned[player] = true
					OVX.notify("warning", "cheater detector", player.Name .. " has a kd of " .. string.format("%.1f", ratio))
				end
			end
		end
	end

	-- The detector runs every three seconds.
	local function updateDetector(api)
		local G = api.G

		if not G.gp_mod_detector then
			state.modWarned = {}
		end
		if not G.gp_cheat_detector then
			state.cheatWarned = {}
		end
		if not G.gp_mod_detector and not G.gp_cheat_detector then
			state.detectorAt = 0
			return
		end

		if state.detectorAt == 0 or (now() - state.detectorAt) >= 3 then
			state.detectorAt = now()
			pcall(scanPlayers, api)
		end
	end

	-- The animation of the game is played on your own character.
	local function stopAnimation()
		if state.animationTrack then
			pcall(function()
				state.animationTrack:Stop()
				state.animationTrack:Destroy()
			end)
		end
		if state.animationObject then
			pcall(function()
				state.animationObject:Destroy()
			end)
		end
		state.animationTrack = nil
		state.animationObject = nil
		state.animationId = nil
	end

	local function updateAnimation(api)
		local G = api.G
		local gp = api.gp

		if not G.gp_play_animation then
			stopAnimation()
			return
		end

		local raw = tostring(G.gp_animation_id or "")
		local digits = raw:match("^%d+$") or raw:match("rbxassetid://(%d+)")
		if not digits then
			stopAnimation()
			return
		end

		local character = gp.character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
		if not animator or type(animator.LoadAnimation) ~= "function" then
			return
		end

		if state.animationId ~= digits or not state.animationTrack then
			stopAnimation()
			local ok, animation = pcall(function()
				local made = Instance.new("Animation")
				made.AnimationId = "rbxassetid://" .. digits
				return made
			end)
			if not ok or not animation then
				return
			end
			local ok2, track = pcall(function()
				return animator:LoadAnimation(animation)
			end)
			if not ok2 or not track then
				return
			end
			pcall(function()
				track.Looped = true
			end)
			state.animationObject = animation
			state.animationTrack = track
			state.animationId = digits
		end

		local track = state.animationTrack
		if not track then
			return
		end
		pcall(function()
			if not track.IsPlaying then
				track:Play()
			end
		end)
		pcall(function()
			track.TimePosition = G.gp_animation_time or 0
		end)
		if (G.gp_animation_speed or 0) > 0 then
			pcall(function()
				track:AdjustSpeed(G.gp_animation_speed)
			end)
		end
	end

	-- The pitch of the character is reported to the server.
	local function updateCustomPitch(api)
		local G = api.G
		local gp = api.gp

		local character = gp.character
		local upperTorso = character and character:FindFirstChild("UpperTorso")
		local waist = upperTorso and upperTorso:FindFirstChild("Waist")
		if not waist then
			return
		end

		if not G.gp_custom_pitch then
			if state.waistPart == waist and state.waistOriginal ~= nil then
				pcall(function()
					waist.C0 = state.waistOriginal
				end)
				state.waistPart = nil
				state.waistOriginal = nil
			end
			return
		end

		if state.waistPart ~= waist then
			state.waistPart = waist
			state.waistOriginal = waist.C0
		end

		pcall(function()
			waist.C0 = CFrame.Angles(G.gp_pitch_value or 0, 0, 0)
		end)
	end

	-- The trash talk says a line in the chat.
	local function updateTrashTalk(api)
		local G = api.G
		local helpers = api.helpers

		if not G.gp_trash_talk then
			state.trashTalking = false
			return
		end

		if not helpers.bindReady("gp_trash_talk_bind") then
			state.trashTalking = false
			return
		end
		if state.trashTalking then
			return
		end
		state.trashTalking = true

		local list = TRASH_TALK[G.gp_trash_talk_type or "Backtrack"]
		if not list or #list == 0 then
			return
		end

		local line = list[math.random(1, #list)]
		if line == state.trashLast and #list > 1 then
			line = list[math.random(1, #list)]
		end
		state.trashLast = line

		local chat = game:GetService("TextChatService")
		local channels = chat and chat:FindFirstChild("TextChannels")
		local general = channels and channels:FindFirstChild("RBXGeneral")
		if general and type(general.SendAsync) == "function" then
			pcall(function()
				general:SendAsync(line)
			end)
			return
		end

		local legacy = game:GetService("Chat")
		if legacy and type(legacy.SendMessage) == "function" then
			pcall(function()
				legacy:SendMessage(line)
			end)
		end
	end

	-- The skins of the game are unlocked on the client.
	local function updateSkins(api)
		local G = api.G

		if not G.gp_unlock_skins then
			return
		end

		local own = ReplicatedStorage:FindFirstChild("Players")
		local holder = own and Players.LocalPlayer and own:FindFirstChild(Players.LocalPlayer.Name)
		if not holder then
			return
		end

		for _, child in ipairs(holder:GetDescendants()) do
			if child:IsA("Folder") and child.Name:lower():find("skin") then
				for _, item in ipairs(child:GetChildren()) do
					pcall(function()
						item:SetAttribute("Unlocked", true)
					end)
				end
			end
		end
	end

	--------------------------------------------------------------- actions
	-- The buttons of the utility group. They run once, when they are
	-- pressed, and they always tell the user what they did.
	local function actionResetCharacter(api)
		local gp = api.gp
		local character = gp.character
		if not character then
			return
		end
		local drowning = character:FindFirstChild("Drowning")
		if drowning and type(drowning.FireServer) == "function" then
			pcall(function()
				drowning:FireServer(250)
			end)
		end
		OVX.notify("info", "reset character", "the character was reset")
	end

	local function actionExplodeMines(api)
		local G = api.G
		local helpers = api.helpers

		local mines = {}
		for _, part in ipairs(workspaceParts()) do
			local name = part.Name:lower()
			if name:find("landmine") or name:find("mine") then
				mines[#mines + 1] = part
			end
		end

		if G.gp_detonation_mode == "One" then
			local root = api.gp.root
			local closest = nil
			local best = math.huge
			for _, mine in ipairs(mines) do
				if root then
					local far = helpers.distance(root.Position, mine.Position)
					if far < best then
						best = far
						closest = mine
					end
				end
			end
			mines = closest and { closest } or {}
		end

		for _, mine in ipairs(mines) do
			pcall(function()
				local explode = mine:FindFirstChild("Explosion")
				if not explode then
					explode = Instance.new("Explosion")
					explode.Parent = mine
				end
				explode:Explode()
			end)
		end

		OVX.notify("info", "landmines", tostring(#mines) .. " mines were detonated")
	end

	local function actionSpawnUaz(api)
		local G = api.G
		local helpers = api.helpers

		local root = api.gp.root
		if not root then
			return
		end

		local cars = {}
		for _, part in ipairs(workspaceParts()) do
			local name = part.Name:lower()
			if name:find("uaz") or name:find("car") or name:find("vehicle") then
				cars[#cars + 1] = part
			end
		end

		if #cars == 0 then
			OVX.notify("warning", "spawn uaz", "there is no car on the map")
			return
		end

		table.sort(cars, function(a, b)
			return helpers.distance(root.Position, a.Position) < helpers.distance(root.Position, b.Position)
		end)

		local wanted = cars[1]
		if G.gp_uaz_spawn_type == "Farthest" then
			wanted = cars[#cars]
		elseif G.gp_uaz_spawn_type == "Random" then
			wanted = cars[math.random(1, #cars)]
		end

		pcall(function()
			wanted.CFrame = CFrame.new(root.Position + Vector3.new(0, 3, 0))
		end)

		OVX.notify("info", "spawn uaz", "the car was moved to you")
	end

	local function traderModels(api)
		local G = api.G
		local wanted = {}
		for _, name in ipairs(G.gp_traders or {}) do
			wanted[name:lower()] = true
		end

		local list = {}
		for _, child in ipairs(Workspace:GetDescendants()) do
			if child:IsA("Model") then
				local lower = child.Name:lower()
				for name in pairs(wanted) do
					if lower:find(name) then
						list[#list + 1] = child
						break
					end
				end
			end
		end
		return list
	end

	local function actionTeleportTraders(api)
		local root = api.gp.root
		if not root then
			return
		end

		local list = traderModels(api)
		local count = 0
		for index, model in ipairs(list) do
			local angle = (index / math.max(1, #list)) * math.pi * 2
			local position = root.Position + Vector3.new(math.cos(angle) * 8, 0, math.sin(angle) * 8)
			pcall(function()
				model:PivotTo(CFrame.new(position))
			end)
			count = count + 1
		end

		OVX.notify("info", "traders", tostring(count) .. " traders were brought to you")
	end

	local function actionUnlockTraders(api)
		local count = 0
		for _, model in ipairs(traderModels(api)) do
			pcall(function()
				model:SetAttribute("Unlocked", true)
				model:SetAttribute("Locked", false)
			end)
			count = count + 1
		end

		OVX.notify("info", "traders", tostring(count) .. " traders were unlocked")
	end

	-- The actions the buttons of the menu run.
	local ACTIONS = {
		gp_reset_character = actionResetCharacter,
		gp_explode_mines = actionExplodeMines,
		gp_spawn_uaz = actionSpawnUaz,
		gp_teleport_traders = actionTeleportTraders,
		gp_unlock_traders = actionUnlockTraders,
	}

	----------------------------------------------------------------- events
	OVX.on("gameplay:shot", function(target, fired)
		local G = ctx.ovx.gameplay and ctx.ovx.gameplay.settings or {}
		local api = state.api
		if api and target and target.part then
			local gp = api.gp
			local origin = (gp.aimPart and gp.aimPart.Position) or gp.camera.CFrame.Position
			state.tracer = {
				at = now(),
				from = origin,
				to = target.shotPosition or target.part.Position,
			}
		end
		if G.gp_hitmarker then
			state.hitmarkerUntil = now() + 0.2
		end
		if G.gp_hit_logs then
			state.hits[#state.hits + 1] = {
				at = now(),
				text = string.format("%s %d m", target.player.DisplayName or target.player.Name,
					math.floor((target.distance or 0) / 3)),
			}
		end
		if G.gp_hitsound then
			playHitSound({ G = G })
		end
		-- the sparkles of the hit and the particles of the hit burst
		if target and target.part then
			local position = target.shotPosition or target.part.Position
			if G.gp_hit_effect then
				pcall(spawnHitEffect, position, G.gp_hit_effect_amount or 100)
			end
			if G.gp_hit_vfx then
				pcall(function()
					local part = Instance.new("Part")
					part.Anchored = true
					part.CanCollide = false
					part.CanTouch = false
					part.Transparency = 1
					part.Size = Vector3.new(1, 1, 1)
					part.Position = position
					part.Parent = Workspace

					local emitter = Instance.new("ParticleEmitter")
					emitter.Rate = 0
					emitter.Texture = state.hitVfxTexture
						or "rbxasset://textures/particles/sparkles_main.dds"
					emitter.Color = ColorSequence.new(G.gp_hit_vfx_color or Color3.fromRGB(255, 98, 127))
					emitter.LightEmission = 1
					emitter.LightInfluence = 0
					emitter.Parent = part

					pcall(function()
						emitter.Lifetime = NumberRange.new(0.1, G.gp_hit_vfx_lifetime or 0.3)
						emitter.Speed = NumberRange.new(5, 15)
						emitter.Size = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(1, 0),
						})
						emitter:Emit(G.gp_hit_vfx_rate or 40)
					end)

					Debris:AddItem(part, (G.gp_hit_vfx_lifetime or 0.3) + 1)
				end)
			end
		end
	end)

	------------------------------------------------------------------ mount
	local mounted = false

	function OVX.mountGameplayFeatures()
		if mounted then
			return false
		end
		mounted = true
		hookNotifiers()
		return true
	end

	-- The feature module is called by the core with the api every frame.
	return {
		update = function(api)
			local G = api.G
			state.api = api

			if G.gp_notifiers then
				hookNotifiers()
			end

			updateAim(api)
			updateAimAssist(api)
			updateCrosshairStatus(api)
			updateInstantEquip(api)
			updateGun(api)
			updateSprintAnimation(api)
			updateRapidKnife(api)
			updateInstantMosin(api)
			updateDesync(api)
			updateResolvers(api)
			updateStreamSync(api)
			updateEsp(api)
			updateDesyncingEsp(api)
			updateCorpseEsp(api)
			updateHighKd(api)
			updateOtherEsp(api)
			updateServerPosition(api)
			updateChams(api)
			updateObjectEsp(api)
			updateMovement(api)
			updateMovementExtras(api)
			hookMultiUse(api)
			updateCamera(api)
			updateView(api)
			updateAspectRatio(api)
			updateScreenRemovals(api)
			updateWhiz(api)
			updateLookIndicator(api)
			updatePitchVisualizer(api)
			updateWorld(api)
			updateWorldExtras(api)
			updateWorldObjects(api)
			updateHud(api)
			updateBulletImpacts(api)
			updateHitVfx(api)
			updateSessionData(api)
			updateTracer(api)
			updateSnapline(api)
			updateIndicator(api)
			updateInventory(api)
			updateItemFinder(api)
			updateTpKill(api)
			updateSpoofers(api)
			updateFloorClip(api)
			updateNoFall(api)
			updateForceRender(api)
			updateSortInventory(api)
			updateDetector(api)
			updateAnimation(api)
			updateCustomPitch(api)
			updateTrashTalk(api)
			updateSkins(api)
		end,
		mount = function()
			return OVX.mountGameplayFeatures()
		end,
		actions = ACTIONS,
		state = state,
	}
end
