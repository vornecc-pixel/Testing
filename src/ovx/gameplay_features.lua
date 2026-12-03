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
			updateGun(api)
			updateDesync(api)
			updateEsp(api)
			updateServerPosition(api)
			updateChams(api)
			updateObjectEsp(api)
			updateMovement(api)
			updateCamera(api)
			updateView(api)
			updateWorld(api)
			updateHud(api)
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
		end,
		mount = function()
			return OVX.mountGameplayFeatures()
		end,
		state = state,
	}
end
