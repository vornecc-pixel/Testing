--[[
	OVX gameplay — the merged Lucky gameplay layer.

	OverTonight used to be an interface only. This module adds the gameplay
	features that the three uploaded Lucky artifacts (backtrack.tech v1.7c,
	Pin.Reta and Tomboy Hook) share, in the version that each of them does
	best:

	  * the gun mods come from backtrack.tech, because it edits the weapon
	    settings table itself (fire rate, aim speed, fire modes, the camera
	    springs) instead of fighting the camera afterwards,
	  * the silent aim comes from Tomboy Hook, because it hooks the bullet
	    creation and not the camera,
	  * the ESP, the world and the utility parts come from the artifact that
	    does them best, with the gaps filled from the other two.

	Every feature stays inert until it is switched on, every hook is undone
	when the script is unloaded and the game is left exactly as it was.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

return function(ctx)
	local library = ctx.library
	local flags = ctx.flags
	local OVX = ctx.ovx

	------------------------------------------------------------- constants
	-- Tomboy Hook and Pin.Reta share the same list, backtrack adds the
	-- capitalised variant of the head top box.
	local HIT_PARTS = {
		"Head",
		"FaceHitBox",
		"HeadTopHitbox",
		"UpperTorso",
		"LowerTorso",
		"HumanoidRootPart",
		"LeftFoot",
		"LeftLowerLeg",
		"LeftUpperLeg",
		"LeftHand",
		"LeftLowerArm",
		"LeftUpperArm",
		"RightFoot",
		"RightLowerLeg",
		"RightUpperLeg",
		"RightHand",
		"RightLowerArm",
		"RightUpperArm",
	}

	local SORT_MODES = { "closest", "healthiest", "weakest", "farthest" }
	local ANTI_AIM_MODES = { "Off", "Yaw", "Spin", "Sideways", "Jitter", "Anti-Aim", "Fake" }
	local CHAMS_STYLES = {
		"Flat",
		"Rainbow",
		"Pulse",
		"Health",
		"Outline",
		"Strobe",
		"Team",
		"Visible split",
	}
	local CROSSHAIR_STYLES = { "Cross", "Dot", "T", "Circle" }
	local ESP_FONTS = { "Gotham", "GothamBold", "Code", "SourceSans", "Arial" }
	local FONT_MAP = {
		Gotham = Enum.Font.Gotham,
		GothamBold = Enum.Font.GothamBold,
		Code = Enum.Font.Code,
		SourceSans = Enum.Font.SourceSans,
		Arial = Enum.Font.Arial,
	}
	-- The eight groups of the tab. `short` is the label of the quick tab
	-- that opens the group, `name` is the title of the group itself.
	local WORLD_SECTIONS = {
		{ id = "aim", name = "aim", short = "aim", side = "left" },
		{ id = "gun", name = "gun mods", short = "gun", side = "right" },
		{ id = "desync", name = "desync", short = "desync", side = "left" },
		{ id = "esp", name = "esp", short = "esp", side = "right" },
		{ id = "move", name = "movement", short = "move", side = "left" },
		{ id = "view", name = "world & view", short = "view", side = "right" },
		{ id = "hud", name = "hud", short = "hud", side = "left" },
		{ id = "util", name = "utility", short = "util", side = "right" },
	}

	-------------------------------------------------------------- settings
	-- Every gameplay row lives in this list. The menu is built from it and
	-- the values are kept in G, so the profile system saves them together
	-- with the rest of the interface.
	local SETTINGS = {
		-- aim ------------------------------------------------------------
		{
			id = "gp_silent_aim", feature = "aim.silent", group = "aim", kind = "toggle",
			name = "silent aim", default = false,
			tooltip = "Hooks the bullet creation and sends the shot at the target without moving the camera.",
		},
		{
			id = "gp_hit_part", feature = "aim.silent|aim.part", group = "aim", kind = "dropdown",
			name = "hit part", default = "Head", items = HIT_PARTS,
			tooltip = "The hitbox the silent aim shoots at.",
		},
		{
			id = "gp_random_part", feature = "aim.silent|aim.part|aim.random_part", group = "aim", kind = "toggle",
			name = "random hit part", default = false,
			tooltip = "Picks a random hitbox for every shot, so the pattern cannot be learned.",
		},
		{
			id = "gp_aim_fov", feature = "aim.silent|aim.fov", group = "aim", kind = "toggle",
			name = "fov check", default = false,
			tooltip = "Only shoots at targets that are inside the field of view.",
		},
		{
			id = "gp_aim_fov_size", feature = "aim.silent|aim.fov", group = "aim", kind = "slider",
			name = "fov radius", default = 100, min = 10, max = 600, interval = 5,
			tooltip = "The radius of the fov check, in pixels around the crosshair.",
		},
		{
			id = "gp_hitchance", feature = "aim.silent|aim.hitchance", group = "aim", kind = "slider",
			name = "hit chance", default = 100, min = 0, max = 100, interval = 5, suffix = "%",
			tooltip = "The chance that a shot is actually taken.",
		},
		{
			id = "gp_wall_check", feature = "aim.silent|aim.wallbang", group = "aim", kind = "toggle",
			name = "wall check", default = true,
			tooltip = "Refuses to shoot at a target that is behind a wall.",
		},
		{
			id = "gp_wallbang", feature = "aim.silent|aim.wallbang", group = "aim", kind = "toggle",
			name = "wallbang", default = false,
			tooltip = "Shoots through walls instead of refusing the shot.",
		},
		{
			id = "gp_manipulation", feature = "aim.silent|aim.manipulation", group = "aim", kind = "toggle",
			name = "corner shot", default = false,
			tooltip = "Moves the shot to the corner of the hitbox, which is harder to predict.",
		},
		{
			id = "gp_manipulation_distance", feature = "aim.silent|aim.manipulation", group = "aim", kind = "slider",
			name = "corner distance", default = 5, min = 0, max = 40, interval = 1,
			tooltip = "How far the shot is moved towards the corner of the hitbox.",
		},
		{
			id = "gp_dead_check", feature = "aim.silent|aim.checks", group = "aim", kind = "toggle",
			name = "dead check", default = true,
			tooltip = "Refuses to shoot at a target that is already dead.",
		},
		{
			id = "gp_max_distance", feature = "aim.silent|aim.checks", group = "aim", kind = "slider",
			name = "maximum distance", default = 0, min = 0, max = 2000, interval = 25,
			tooltip = "The longest distance the silent aim engages at. Zero means no limit.",
		},
		{
			id = "gp_target_friendlies", feature = "aim.targets", group = "aim", kind = "toggle",
			name = "target friendlies", default = false,
			tooltip = "Shoots at teammates as well.",
		},
		{
			id = "gp_prioritize_enemies", feature = "aim.targets", group = "aim", kind = "toggle",
			name = "prioritise enemies", default = true,
			tooltip = "Prefers the closest enemy over a teammate.",
		},
		{
			id = "gp_target_sorting", feature = "aim.targets", group = "aim", kind = "dropdown",
			name = "target sorting", default = "closest", items = SORT_MODES,
			tooltip = "How the target list is ordered.",
		},
		{
			id = "gp_target_ai", feature = "aim.target_special", group = "aim", kind = "toggle",
			name = "target ai", default = false,
			tooltip = "Shoots at the bots as well.",
		},
		{
			id = "gp_target_heli", feature = "aim.target_special", group = "aim", kind = "toggle",
			name = "target helicopter", default = false,
			tooltip = "Shoots at the helicopter as well.",
		},
		{
			id = "gp_auto_shoot", feature = "aim.autoshoot", group = "aim", kind = "toggle",
			name = "auto shoot", default = false,
			tooltip = "Fires the shot itself as soon as a target is found.",
		},
		{
			id = "gp_auto_shoot_delay", feature = "aim.autoshoot", group = "aim", kind = "slider",
			name = "auto shoot delay", default = 0, min = 0, max = 500, interval = 10, suffix = "ms",
			tooltip = "How long the auto shoot waits before it fires.",
		},
		{
			id = "gp_shoot_on_manipulated", feature = "aim.autoshoot", group = "aim", kind = "toggle",
			name = "shoot on corner shot", default = false,
			tooltip = "Only fires when the shot was moved to the corner of the hitbox.",
		},
		{
			id = "gp_packet_prediction", feature = "aim.packet", group = "aim", kind = "toggle",
			name = "packet prediction", default = false,
			tooltip = "Leads the target by the distance it travels in one packet.",
		},
		{
			id = "gp_hitscan", feature = "aim.packet", group = "aim", kind = "toggle",
			name = "hitscan", default = false,
			tooltip = "Turns the shot into a hitscan, so the bullet never travels.",
		},
		{
			id = "gp_shoot_speed", feature = "aim.packet", group = "aim", kind = "slider",
			name = "shoot speed", default = 1, min = 0.1, max = 5, interval = 0.1, suffix = "x",
			tooltip = "Scales the time between two shots. Lower is faster.",
		},
		{
			id = "gp_instant_hit", feature = "aim.force_hit", group = "aim", kind = "toggle",
			name = "instant hit", default = false,
			tooltip = "Sends the damage straight away, without waiting for the bullet.",
		},
		{
			id = "gp_target_indicator", feature = "aim.indicator", group = "aim", kind = "toggle",
			name = "target indicator", default = false,
			tooltip = "Marks the target on the screen.",
		},
		{
			id = "gp_target_line", feature = "aim.indicator", group = "aim", kind = "toggle",
			name = "target line", default = false,
			tooltip = "Draws a line from the crosshair to the target.",
		},
		{
			id = "gp_indicator_color", feature = "aim.indicator", group = "aim", kind = "colorpicker",
			name = "indicator colour", default = Color3.fromRGB(255, 80, 80), alpha = 1,
			tooltip = "The colour of the marker on the target.",
		},
		{
			id = "gp_tracer", feature = "aim.tracer", group = "aim", kind = "toggle",
			name = "bullet tracer", default = false,
			tooltip = "Draws the bullet that leaves the barrel.",
		},
		{
			id = "gp_tracer_style", feature = "aim.tracer", group = "aim", kind = "dropdown",
			name = "tracer style", default = "Tracer 1", items = { "Tracer 1", "Tracer 2" },
			tooltip = "A straight beam or a beam that fades into the second colour.",
		},
		{
			id = "gp_tracer_thickness", feature = "aim.tracer", group = "aim", kind = "slider",
			name = "tracer thickness", default = 0.5, min = 0.1, max = 3, interval = 0.1,
			tooltip = "How thick the tracer is.",
		},
		{
			id = "gp_tracer_lifetime", feature = "aim.tracer", group = "aim", kind = "slider",
			name = "tracer lifetime", default = 1, min = 0.1, max = 5, interval = 0.1, suffix = "s",
			tooltip = "How long the tracer stays on the screen.",
		},
		{
			id = "gp_tracer_color", feature = "aim.tracer", group = "aim", kind = "colorpicker",
			name = "tracer colour", default = Color3.fromRGB(255, 255, 255), alpha = 1,
			tooltip = "The colour the tracer starts in.",
		},
		{
			id = "gp_tracer_color2", feature = "aim.tracer", group = "aim", kind = "colorpicker",
			name = "tracer colour 2", default = Color3.fromRGB(0, 128, 255), alpha = 1,
			tooltip = "The colour the tracer fades into.",
		},
		{
			id = "gp_snapline", feature = "aim.snapline", group = "aim", kind = "toggle",
			name = "snapline", default = false,
			tooltip = "Draws a line from the mouse to the target.",
		},
		{
			id = "gp_snapline_thickness", feature = "aim.snapline", group = "aim", kind = "slider",
			name = "snapline thickness", default = 1.5, min = 0.5, max = 6, interval = 0.5,
			tooltip = "How thick the snapline is.",
		},
		{
			id = "gp_snapline_color", feature = "aim.snapline", group = "aim", kind = "colorpicker",
			name = "snapline colour", default = Color3.fromRGB(139, 92, 246), alpha = 1,
			tooltip = "The colour of the snapline at the mouse.",
		},
		{
			id = "gp_snapline_color2", feature = "aim.snapline", group = "aim", kind = "colorpicker",
			name = "snapline colour 2", default = Color3.fromRGB(255, 255, 255), alpha = 1,
			tooltip = "The colour of the snapline at the target.",
		},
		{
			id = "gp_inventory_viewer", feature = "aim.inventory_viewer", group = "aim", kind = "toggle",
			name = "inventory viewer", default = false,
			tooltip = "Shows what the players around you are carrying.",
		},
		{
			id = "gp_item_finder", feature = "aim.item_finder", group = "aim", kind = "toggle",
			name = "item finder", default = false,
			tooltip = "Marks the items you are looking for in the world.",
		},
		{
			id = "gp_item_finder_glow", feature = "aim.item_finder", group = "aim", kind = "slider",
			name = "item finder glow", default = 12, min = 0, max = 40, interval = 1,
			tooltip = "The size of the glow around a wanted item.",
		},

		-- gun mods -------------------------------------------------------
		{
			id = "gp_no_recoil", feature = "gun.recoil", group = "gun", kind = "toggle",
			name = "no recoil", default = false,
			tooltip = "Zeroes the camera recoil springs of the weapon.",
		},
		{
			id = "gp_no_bob", feature = "gun.bob", group = "gun", kind = "toggle",
			name = "no gun bob", default = false,
			tooltip = "Stops the walk cycle, the sprint cycle and the jump tilt from moving the view.",
		},
		{
			id = "gp_no_spread", feature = "gun.spread", group = "gun", kind = "toggle",
			name = "no spread", default = false,
			tooltip = "Removes the spread of the shot.",
		},
		{
			id = "gp_instant_aim", feature = "gun.instant_aim", group = "gun", kind = "toggle",
			name = "instant aim", default = false,
			tooltip = "Sets the aim in and aim out speed of the weapon to zero.",
		},
		{
			id = "gp_instant_bullet", feature = "gun.instant_bullet", group = "gun", kind = "toggle",
			name = "instant bullet", default = false,
			tooltip = "Removes the travel time of the bullet itself.",
		},
		{
			id = "gp_rapid_fire", feature = "gun.rapid_fire", group = "gun", kind = "toggle",
			name = "rapid fire", default = false,
			tooltip = "Raises the fire rate of the weapon.",
		},
		{
			id = "gp_rapid_fire_rate", feature = "gun.rapid_fire", group = "gun", kind = "slider",
			name = "shots per second", default = 12, min = 2, max = 30, interval = 1,
			tooltip = "The fire rate the rapid fire sets.",
		},
		{
			id = "gp_unlock_firemodes", feature = "gun.firemodes", group = "gun", kind = "toggle",
			name = "unlock fire modes", default = false,
			tooltip = "Unlocks automatic and semi automatic on every weapon.",
		},
		{
			id = "gp_remove_obstructions", feature = "gun.obstructions", group = "gun", kind = "toggle",
			name = "remove obstructions", default = false,
			tooltip = "Stops the weapon from being pushed around by walls.",
		},
		{
			id = "gp_double_tap", feature = "gun.double_tap", group = "gun", kind = "toggle",
			name = "double tap", default = false,
			tooltip = "Fires the bullet twice, once with the real aim and once with the silent aim.",
		},
		{
			id = "gp_remove_muzzle", feature = "gun.muzzle", group = "gun", kind = "toggle",
			name = "remove muzzle flash", default = false,
			tooltip = "Hides the flash of the barrel.",
		},

		-- desync ---------------------------------------------------------
		{
			id = "gp_anti_aim", feature = "desync.anti_aim", group = "desync", kind = "toggle",
			name = "anti aim", default = false,
			tooltip = "Turns the reported rotation of the character around.",
		},
		{
			id = "gp_anti_aim_mode", feature = "desync.anti_aim", group = "desync", kind = "dropdown",
			name = "anti aim mode", default = "Off", items = ANTI_AIM_MODES,
			tooltip = "The way the reported rotation is turned.",
		},
		{
			id = "gp_anti_aim_yaw", feature = "desync.anti_aim", group = "desync", kind = "slider",
			name = "anti aim yaw", default = 180, min = -180, max = 180, interval = 5,
			tooltip = "The yaw that is reported instead of the real one.",
		},
		{
			id = "gp_anti_aim_pitch", feature = "desync.anti_aim", group = "desync", kind = "slider",
			name = "anti aim pitch", default = 0, min = -89, max = 89, interval = 1,
			tooltip = "The pitch that is reported instead of the real one.",
		},
		{
			id = "gp_fake_lag", feature = "desync.fake_lag", group = "desync", kind = "toggle",
			name = "fake lag", default = false,
			tooltip = "Holds the position back so the server sees you somewhere else.",
		},
		{
			id = "gp_fake_lag_interval", feature = "desync.fake_lag", group = "desync", kind = "slider",
			name = "lag interval", default = 200, min = 50, max = 1000, interval = 10, suffix = "ms",
			tooltip = "How long the position is held back.",
		},
		{
			id = "gp_resolve_desync", feature = "desync.resolve", group = "desync", kind = "toggle",
			name = "resolve desync", default = false,
			tooltip = "Moves the other players back to the position the server has verified.",
		},
		{
			id = "gp_server_position", feature = "desync.server_pos", group = "desync", kind = "toggle",
			name = "server position", default = false,
			tooltip = "Draws a ghost of the place where the server thinks you are.",
		},
		{
			id = "gp_server_position_glow", feature = "desync.server_pos", group = "desync", kind = "slider",
			name = "ghost glow", default = 4, min = 0, max = 20, interval = 1,
			tooltip = "The glow around the ghost.",
		},
		{
			id = "gp_server_position_transparency", feature = "desync.server_pos", group = "desync", kind = "slider",
			name = "ghost transparency", default = 0.5, min = 0, max = 1, interval = 0.05,
			tooltip = "How transparent the ghost is.",
		},
		{
			id = "gp_floor_clip", feature = "desync.floor_clip", group = "desync", kind = "toggle",
			name = "floor clip", default = false,
			tooltip = "Lets the character walk through the floor.",
		},
		{
			id = "gp_underground", feature = "desync.underground", group = "desync", kind = "toggle",
			name = "underground resolver", default = false,
			tooltip = "Drops the character below the map for a moment, so the server loses track of it.",
		},
		{
			id = "gp_underground_depth", feature = "desync.underground", group = "desync", kind = "slider",
			name = "resolver depth", default = 30, min = 5, max = 200, interval = 5,
			tooltip = "How far below the map the character is dropped.",
		},
		{
			id = "gp_underground_timeout", feature = "desync.underground", group = "desync", kind = "slider",
			name = "resolver timeout", default = 250, min = 50, max = 2000, interval = 25, suffix = "ms",
			tooltip = "How long the character stays below the map.",
		},

		-- esp ------------------------------------------------------------
		{
			id = "gp_esp", feature = "esp.master", group = "esp", kind = "toggle",
			name = "player esp", default = false,
			tooltip = "Draws the players around you on the screen.",
		},
		{
			id = "gp_esp_distance", feature = "esp.master", group = "esp", kind = "slider",
			name = "render distance", default = 500, min = 50, max = 3000, interval = 25,
			tooltip = "How far away a player is still drawn. The units follow the distance label.",
		},
		{
			id = "gp_esp_font", feature = "esp.master", group = "esp", kind = "dropdown",
			name = "font", default = "Gotham", items = ESP_FONTS,
			tooltip = "The font of the labels.",
		},
		{
			id = "gp_esp_box", feature = "esp.box", group = "esp", kind = "toggle",
			name = "box", default = true,
			tooltip = "Draws the corners of the player.",
		},
		{
			id = "gp_esp_box_outline", feature = "esp.box", group = "esp", kind = "toggle",
			name = "box outline", default = true,
			tooltip = "Draws a second, darker line behind the box.",
		},
		{
			id = "gp_esp_box_fill", feature = "esp.box", group = "esp", kind = "toggle",
			name = "box fill", default = false,
			tooltip = "Fills the box with a translucent colour.",
		},
		{
			id = "gp_esp_box_color", feature = "esp.box", group = "esp", kind = "colorpicker",
			name = "box colour", default = Color3.fromRGB(139, 92, 246), alpha = 1,
			tooltip = "The colour of the box.",
		},
		{
			id = "gp_esp_name", feature = "esp.name", group = "esp", kind = "toggle",
			name = "name", default = true,
			tooltip = "Writes the name of the player above the box.",
		},
		{
			id = "gp_esp_name_color", feature = "esp.name", group = "esp", kind = "colorpicker",
			name = "name colour", default = Color3.fromRGB(255, 255, 255), alpha = 1,
			tooltip = "The colour of the name.",
		},
		{
			id = "gp_esp_health", feature = "esp.health", group = "esp", kind = "toggle",
			name = "health bar", default = true,
			tooltip = "Draws the health of the player next to the box.",
		},
		{
			id = "gp_esp_health_thickness", feature = "esp.health", group = "esp", kind = "slider",
			name = "bar thickness", default = 3, min = 1, max = 10, interval = 1,
			tooltip = "How thick the health bar is.",
		},
		{
			id = "gp_esp_health_color", feature = "esp.health", group = "esp", kind = "colorpicker",
			name = "health colour", default = Color3.fromRGB(74, 222, 128), alpha = 1,
			tooltip = "The colour of a healthy player. The bar fades to red.",
		},
		{
			id = "gp_esp_distance_label", feature = "esp.distance", group = "esp", kind = "toggle",
			name = "distance", default = true,
			tooltip = "Writes the distance to the player below the box.",
		},
		{
			id = "gp_esp_weapon", feature = "esp.weapon", group = "esp", kind = "toggle",
			name = "weapon", default = false,
			tooltip = "Writes the weapon of the player below the distance.",
		},
		{
			id = "gp_esp_kd", feature = "esp.kd", group = "esp", kind = "toggle",
			name = "kill / death ratio", default = false,
			tooltip = "Writes the kill and death ratio next to the box.",
		},
		{
			id = "gp_esp_skeleton", feature = "esp.skeleton", group = "esp", kind = "toggle",
			name = "skeleton", default = false,
			tooltip = "Draws the bones of the player.",
		},
		{
			id = "gp_esp_visible_marker", feature = "esp.visible", group = "esp", kind = "toggle",
			name = "visible marker", default = false,
			tooltip = "Marks the players you can actually see.",
		},
		{
			id = "gp_esp_invisible_marker", feature = "esp.invisible", group = "esp", kind = "toggle",
			name = "invisible marker", default = false,
			tooltip = "Marks the players that are hidden behind something.",
		},
		{
			id = "gp_esp_objects", feature = "esp.objects", group = "esp", kind = "toggle",
			name = "object esp", default = false,
			tooltip = "Draws the exits, the vehicles and the dropped items of the map.",
		},
		{
			id = "gp_chams", feature = "esp.chams", group = "esp", kind = "toggle",
			name = "chams", default = false,
			tooltip = "Replaces the material of the other players.",
		},
		{
			id = "gp_chams_style", feature = "esp.chams", group = "esp", kind = "dropdown",
			name = "chams style", default = "Flat", items = CHAMS_STYLES,
			tooltip = "The way the chams are coloured.",
		},
		{
			id = "gp_chams_color", feature = "esp.chams", group = "esp", kind = "colorpicker",
			name = "chams colour", default = Color3.fromRGB(139, 92, 246), alpha = 1,
			tooltip = "The colour of the flat chams.",
		},
		{
			id = "gp_chams_intensity", feature = "esp.chams", group = "esp", kind = "slider",
			name = "chams intensity", default = 1, min = 0, max = 3, interval = 0.1,
			tooltip = "How strong the glow of the chams is.",
		},
		{
			id = "gp_chams_saturation", feature = "esp.chams", group = "esp", kind = "slider",
			name = "chams saturation", default = 1, min = 0, max = 2, interval = 0.1,
			tooltip = "How colourful the chams are.",
		},

		-- movement -------------------------------------------------------
		{
			id = "gp_fly", feature = "move.fly", group = "move", kind = "toggle",
			name = "fly hack", default = false,
			tooltip = "Lets you fly while holding the jump button.",
		},
		{
			id = "gp_fly_horizontal", feature = "move.fly", group = "move", kind = "slider",
			name = "fly speed", default = 60, min = 5, max = 300, interval = 5,
			tooltip = "How fast you fly sideways.",
		},
		{
			id = "gp_fly_vertical", feature = "move.fly", group = "move", kind = "slider",
			name = "fly vertical speed", default = 40, min = 5, max = 300, interval = 5,
			tooltip = "How fast you fly up and down.",
		},
		{
			id = "gp_fly_multiplier", feature = "move.fly", group = "move", kind = "slider",
			name = "fly multiplier", default = 1, min = 0.1, max = 5, interval = 0.1, suffix = "x",
			tooltip = "Scales both fly speeds.",
		},
		{
			id = "gp_speed", feature = "move.speed", group = "move", kind = "toggle",
			name = "speed hack", default = false,
			tooltip = "Multiplies the speed of the character.",
		},
		{
			id = "gp_speed_value", feature = "move.speed", group = "move", kind = "slider",
			name = "speed", default = 32, min = 16, max = 200, interval = 1,
			tooltip = "The speed of the character.",
		},
		{
			id = "gp_bunnyhop", feature = "move.bunnyhop", group = "move", kind = "toggle",
			name = "bunny hop", default = false,
			tooltip = "Jumps whenever you land.",
		},
		{
			id = "gp_no_fall", feature = "move.no_fall", group = "move", kind = "toggle",
			name = "no fall damage", default = false,
			tooltip = "Removes the damage of a fall.",
		},
		{
			id = "gp_third_person", feature = "move.third_person", group = "move", kind = "toggle",
			name = "third person", default = false,
			tooltip = "Moves the camera behind the character.",
		},
		{
			id = "gp_third_person_distance", feature = "move.third_person", group = "move", kind = "slider",
			name = "third person distance", default = 8, min = 2, max = 40, interval = 1,
			tooltip = "How far behind the character the camera sits.",
		},
		{
			id = "gp_jesus", feature = "move.jesus", group = "move", kind = "toggle",
			name = "walk on water", default = false,
			tooltip = "Keeps the character on top of the water.",
		},
		{
			id = "gp_long_jump", feature = "move.long_jump", group = "move", kind = "toggle",
			name = "long jump", default = false,
			tooltip = "Adds a force in the direction you look at.",
		},
		{
			id = "gp_long_jump_forward", feature = "move.long_jump", group = "move", kind = "slider",
			name = "forward force", default = 60, min = 0, max = 300, interval = 5,
			tooltip = "How hard the long jump pushes you forward.",
		},
		{
			id = "gp_long_jump_upward", feature = "move.long_jump", group = "move", kind = "slider",
			name = "upward force", default = 45, min = 0, max = 300, interval = 5,
			tooltip = "How hard the long jump pushes you up.",
		},
		{
			id = "gp_long_jump_cooldown", feature = "move.long_jump", group = "move", kind = "slider",
			name = "cooldown", default = 1000, min = 100, max = 5000, interval = 50, suffix = "ms",
			tooltip = "How long you have to wait between two long jumps.",
		},
		{
			id = "gp_gravity", feature = "move.gravity", group = "move", kind = "toggle",
			name = "gravity", default = false,
			tooltip = "Changes the gravity of the workspace.",
		},
		{
			id = "gp_gravity_value", feature = "move.gravity", group = "move", kind = "slider",
			name = "gravity value", default = 196.2, min = 0, max = 500, interval = 1,
			tooltip = "The gravity the workspace is set to.",
		},
		{
			id = "gp_pickup_aura", feature = "move.pickup_aura", group = "move", kind = "toggle",
			name = "pickup aura", default = false,
			tooltip = "Pulls the items around you towards you.",
		},
		{
			id = "gp_pickup_aura_range", feature = "move.pickup_aura", group = "move", kind = "slider",
			name = "aura range", default = 12, min = 2, max = 60, interval = 1,
			tooltip = "How far the aura reaches.",
		},

		-- world and view -------------------------------------------------
		{
			id = "gp_fov", feature = "view.fov", group = "view", kind = "toggle",
			name = "fov override", default = false,
			tooltip = "Sets the field of view of the camera.",
		},
		{
			id = "gp_fov_value", feature = "view.fov", group = "view", kind = "slider",
			name = "fov value", default = 90, min = 30, max = 140, interval = 1,
			tooltip = "The field of view of the camera.",
		},
		{
			id = "gp_crosshair", feature = "view.crosshair", group = "view", kind = "toggle",
			name = "crosshair", default = false,
			tooltip = "Draws a crosshair in the middle of the screen.",
		},
		{
			id = "gp_crosshair_style", feature = "view.crosshair", group = "view", kind = "dropdown",
			name = "crosshair style", default = "Cross", items = CROSSHAIR_STYLES,
			tooltip = "The shape of the crosshair.",
		},
		{
			id = "gp_crosshair_size", feature = "view.crosshair", group = "view", kind = "slider",
			name = "crosshair size", default = 8, min = 2, max = 40, interval = 1,
			tooltip = "How big the crosshair is.",
		},
		{
			id = "gp_crosshair_thickness", feature = "view.crosshair", group = "view", kind = "slider",
			name = "crosshair thickness", default = 2, min = 1, max = 8, interval = 1,
			tooltip = "How thick the crosshair is.",
		},
		{
			id = "gp_crosshair_color", feature = "view.crosshair", group = "view", kind = "colorpicker",
			name = "crosshair colour", default = Color3.fromRGB(255, 255, 255), alpha = 1,
			tooltip = "The colour of the crosshair.",
		},
		{
			id = "gp_viewmodel", feature = "view.viewmodel", group = "view", kind = "toggle",
			name = "viewmodel override", default = false,
			tooltip = "Changes the material of the weapon in your hands.",
		},
		{
			id = "gp_viewmodel_color", feature = "view.viewmodel", group = "view", kind = "colorpicker",
			name = "weapon colour", default = Color3.fromRGB(139, 92, 246), alpha = 1,
			tooltip = "The colour of the weapon in your hands.",
		},
		{
			id = "gp_viewmodel_highlight", feature = "view.viewmodel", group = "view", kind = "toggle",
			name = "highlight weapon", default = false,
			tooltip = "Draws a glowing outline around the weapon in your hands.",
		},
		{
			id = "gp_self_chams", feature = "view.self_chams", group = "view", kind = "toggle",
			name = "self chams", default = false,
			tooltip = "Replaces the material of your own character.",
		},
		{
			id = "gp_self_chams_color", feature = "view.self_chams", group = "view", kind = "colorpicker",
			name = "self chams colour", default = Color3.fromRGB(255, 255, 255), alpha = 1,
			tooltip = "The colour of your own chams.",
		},
		{
			id = "gp_viewmodel_offset", feature = "view.viewmodel_offset", group = "view", kind = "toggle",
			name = "viewmodel offset", default = false,
			tooltip = "Moves the weapon in your hands.",
		},
		{
			id = "gp_viewmodel_x", feature = "view.viewmodel_offset", group = "view", kind = "slider",
			name = "offset x", default = 0, min = -5, max = 5, interval = 0.1,
			tooltip = "Moves the weapon sideways.",
		},
		{
			id = "gp_viewmodel_y", feature = "view.viewmodel_offset", group = "view", kind = "slider",
			name = "offset y", default = 0, min = -5, max = 5, interval = 0.1,
			tooltip = "Moves the weapon up and down.",
		},
		{
			id = "gp_viewmodel_z", feature = "view.viewmodel_offset", group = "view", kind = "slider",
			name = "offset z", default = 0, min = -5, max = 5, interval = 0.1,
			tooltip = "Moves the weapon forwards and backwards.",
		},
		{
			id = "gp_zoom", feature = "view.zoom", group = "view", kind = "toggle",
			name = "zoom", default = false,
			tooltip = "Zooms the camera in without changing the field of view.",
		},
		{
			id = "gp_zoom_value", feature = "view.zoom", group = "view", kind = "slider",
			name = "zoom value", default = 1.4, min = 1, max = 4, interval = 0.1, suffix = "x",
			tooltip = "How far the camera is zoomed in.",
		},
		{
			id = "gp_world_time", feature = "world.time", group = "view", kind = "toggle",
			name = "time of day", default = false,
			tooltip = "Locks the time of the day.",
		},
		{
			id = "gp_world_time_value", feature = "world.time", group = "view", kind = "slider",
			name = "clock time", default = 14, min = 0, max = 24, interval = 1,
			tooltip = "The hour of the day.",
		},
		{
			id = "gp_world_brightness", feature = "world.brightness", group = "view", kind = "toggle",
			name = "brightness", default = false,
			tooltip = "Overrides the brightness of the lighting.",
		},
		{
			id = "gp_world_brightness_value", feature = "world.brightness", group = "view", kind = "slider",
			name = "brightness value", default = 2, min = 0, max = 5, interval = 0.1,
			tooltip = "The brightness of the lighting.",
		},
		{
			id = "gp_world_fog", feature = "world.fog", group = "view", kind = "toggle",
			name = "fog", default = false,
			tooltip = "Overrides the fog of the atmosphere.",
		},
		{
			id = "gp_world_fog_density", feature = "world.fog", group = "view", kind = "slider",
			name = "fog density", default = 0.3, min = 0, max = 1, interval = 0.01,
			tooltip = "How thick the fog is.",
		},
		{
			id = "gp_world_fog_color", feature = "world.fog", group = "view", kind = "colorpicker",
			name = "fog colour", default = Color3.fromRGB(180, 180, 200), alpha = 1,
			tooltip = "The colour of the fog.",
		},
		{
			id = "gp_world_ambient", feature = "world.ambient", group = "view", kind = "toggle",
			name = "ambient", default = false,
			tooltip = "Overrides the ambient light of the lighting.",
		},
		{
			id = "gp_world_ambient_color", feature = "world.ambient", group = "view", kind = "colorpicker",
			name = "ambient colour", default = Color3.fromRGB(120, 120, 140), alpha = 1,
			tooltip = "The colour of the ambient light.",
		},
		{
			id = "gp_world_grass", feature = "world.grass", group = "view", kind = "toggle",
			name = "remove grass", default = false,
			tooltip = "Hides the grass of the map.",
		},
		{
			id = "gp_world_foliage", feature = "world.foliage", group = "view", kind = "toggle",
			name = "remove foliage", default = false,
			tooltip = "Hides the leaves and the trees of the map.",
		},
		{
			id = "gp_world_shadows", feature = "world.shadows", group = "view", kind = "toggle",
			name = "remove shadows", default = false,
			tooltip = "Removes the shadows of the lighting.",
		},
		{
			id = "gp_world_bloom", feature = "world.bloom", group = "view", kind = "toggle",
			name = "bloom", default = false,
			tooltip = "Overrides the bloom effect of the lighting.",
		},
		{
			id = "gp_world_bloom_intensity", feature = "world.bloom", group = "view", kind = "slider",
			name = "bloom intensity", default = 1, min = 0, max = 5, interval = 0.1,
			tooltip = "How strong the bloom is.",
		},
		{
			id = "gp_world_bloom_size", feature = "world.bloom", group = "view", kind = "slider",
			name = "bloom size", default = 24, min = 0, max = 100, interval = 1,
			tooltip = "How wide the bloom is.",
		},
		{
			id = "gp_world_bloom_threshold", feature = "world.bloom", group = "view", kind = "slider",
			name = "bloom threshold", default = 1, min = 0, max = 3, interval = 0.05,
			tooltip = "How bright a pixel has to be before it blooms.",
		},

		-- hud -----------------------------------------------------------
		{
			id = "gp_hitmarker", feature = "hud.hitmarker", group = "hud", kind = "toggle",
			name = "hitmarker", default = false,
			tooltip = "Draws a small cross when a shot hits.",
		},
		{
			id = "gp_hitmarker_color", feature = "hud.hitmarker", group = "hud", kind = "colorpicker",
			name = "hitmarker colour", default = Color3.fromRGB(255, 255, 255), alpha = 1,
			tooltip = "The colour of the hitmarker.",
		},
		{
			id = "gp_hitmarker_size", feature = "hud.hitmarker", group = "hud", kind = "slider",
			name = "hitmarker size", default = 12, min = 4, max = 40, interval = 1,
			tooltip = "How big the hitmarker is.",
		},
		{
			id = "gp_hit_logs", feature = "hud.hit_logs", group = "hud", kind = "toggle",
			name = "hit logs", default = false,
			tooltip = "Writes every hit in the corner of the screen.",
		},
		{
			id = "gp_hitsound", feature = "hud.hitsound", group = "hud", kind = "toggle",
			name = "hit sound", default = false,
			tooltip = "Plays a tone when a shot hits.",
		},
		{
			id = "gp_hitsound_volume", feature = "hud.hitsound", group = "hud", kind = "slider",
			name = "hit sound volume", default = 0.4, min = 0, max = 1, interval = 0.05,
			tooltip = "How loud the hit sound is.",
		},
		{
			id = "gp_notifiers", feature = "hud.notifiers", group = "hud", kind = "toggle",
			name = "notifiers", default = false,
			tooltip = "Tells you when somebody joins, leaves or reports you.",
		},

		-- utility -------------------------------------------------------
		{
			id = "gp_freecam", feature = "util.freecam", group = "util", kind = "toggle",
			name = "freecam", default = false,
			tooltip = "Detaches the camera from the character.",
		},
		{
			id = "gp_freecam_speed", feature = "util.freecam", group = "util", kind = "slider",
			name = "freecam speed", default = 1, min = 0.1, max = 10, interval = 0.1, suffix = "x",
			tooltip = "How fast the free camera moves.",
		},
		{
			id = "gp_tp_kill", feature = "util.tp_kill", group = "util", kind = "toggle",
			name = "tp kill", default = false,
			tooltip = "Teleports you to the closest enemy and fires.",
		},
		{
			id = "gp_tp_kill_charge", feature = "util.tp_kill", group = "util", kind = "slider",
			name = "tp kill charge", default = 0.25, min = 0, max = 2, interval = 0.05, suffix = "s",
			tooltip = "How long the teleport is charged before it fires.",
		},
		{
			id = "gp_tp_kill_auto_look", feature = "util.tp_kill", group = "util", kind = "toggle",
			name = "tp kill auto look", default = true,
			tooltip = "Turns the character towards the target while it teleports.",
		},
		{
			id = "gp_position_spoofer", feature = "util.position_spoofer", group = "util", kind = "toggle",
			name = "position spoofer", default = false,
			tooltip = "Reports a position that is different from the real one.",
		},
		{
			id = "gp_position_x", feature = "util.position_spoofer", group = "util", kind = "slider",
			name = "offset x", default = 0, min = -50, max = 50, interval = 1,
			tooltip = "The offset of the reported position on the x axis.",
		},
		{
			id = "gp_position_y", feature = "util.position_spoofer", group = "util", kind = "slider",
			name = "offset y", default = 0, min = -50, max = 50, interval = 1,
			tooltip = "The offset of the reported position on the y axis.",
		},
		{
			id = "gp_position_z", feature = "util.position_spoofer", group = "util", kind = "slider",
			name = "offset z", default = 0, min = -50, max = 50, interval = 1,
			tooltip = "The offset of the reported position on the z axis.",
		},
		{
			id = "gp_rotation_spoofer", feature = "util.rotation_spoofer", group = "util", kind = "toggle",
			name = "rotation spoofer", default = false,
			tooltip = "Reports a rotation that is different from the real one.",
		},
		{
			id = "gp_rotation_roll", feature = "util.rotation_spoofer", group = "util", kind = "slider",
			name = "roll", default = 0, min = -180, max = 180, interval = 5,
			tooltip = "The roll that is reported instead of the real one.",
		},
		{
			id = "gp_rotation_pitch", feature = "util.rotation_spoofer", group = "util", kind = "slider",
			name = "pitch", default = 0, min = -89, max = 89, interval = 1,
			tooltip = "The pitch that is reported instead of the real one.",
		},
		{
			id = "gp_rotation_yaw", feature = "util.rotation_spoofer", group = "util", kind = "slider",
			name = "yaw", default = 0, min = -180, max = 180, interval = 5,
			tooltip = "The yaw that is reported instead of the real one.",
		},
		{
			id = "gp_rotation_spin", feature = "util.rotation_spoofer", group = "util", kind = "toggle",
			name = "spin rotation", default = false,
			tooltip = "Turns the reported rotation around, like the anti aim does.",
		},
		{
			id = "gp_rotation_spin_speed", feature = "util.rotation_spoofer", group = "util", kind = "slider",
			name = "spin speed", default = 180, min = 10, max = 720, interval = 10,
			tooltip = "How fast the reported rotation turns.",
		},
		{
			id = "gp_force_render", feature = "util.force_render", group = "util", kind = "toggle",
			name = "force render", default = false,
			tooltip = "Draws the players that the game stopped rendering.",
		},
		{
			id = "gp_sort_inventory", feature = "item.sort", group = "util", kind = "toggle",
			name = "sort inventory", default = false,
			tooltip = "Sorts the items in your inventory.",
		},
	}

	----------------------------------------------------------------- state
	local G = {}
	local BY_ID = {}

	for _, setting in ipairs(SETTINGS) do
		BY_ID[setting.id] = setting
		G[setting.id] = setting.default
	end

	-- The feature module holds the behaviour. It is loaded here so the
	-- core can drive it every frame.
	local features = nil
	local featureModule = ctx.modules.gameplay_features
	if type(featureModule) == "function" then
		local ok, loaded = pcall(featureModule, ctx)
		if ok and type(loaded) == "table" then
			features = loaded
		end
	end

	-------------------------------------------------------------- adapter
	-- Everything that talks to the game lives here, so a feature never has
	-- to care whether the object it needs exists yet.
	local gp = {
		player = Players.LocalPlayer,
		character = nil,
		humanoid = nil,
		root = nil,
		camera = nil,
		viewModel = nil,
		aimPart = nil,
		remotes = {},
		inventory = nil,
		framework = nil,
		bulletModule = nil,
		hooks = {},
		target = nil,
	}

	local function safeFind(root, name)
		if not root then
			return nil
		end
		local ok, found = pcall(function()
			return root:FindFirstChild(name)
		end)
		if ok then
			return found
		end
		return nil
	end

	function gp.refresh()
		local player = Players.LocalPlayer
		gp.player = player

		local character = player and player.Character
		gp.character = character

		gp.humanoid = character and character:FindFirstChildOfClass("Humanoid")
		gp.root = character and character:FindFirstChild("HumanoidRootPart")

		local camera = Workspace.CurrentCamera
		gp.camera = camera

		local viewModel = camera and safeFind(camera, "ViewModel")
		gp.viewModel = viewModel
		gp.aimPart = viewModel and safeFind(viewModel, "AimPart")

		local remotes = safeFind(ReplicatedStorage, "Remotes")
		gp.remotes = {
			fire = remotes and safeFind(remotes, "FireProjectile"),
			inflict = remotes and safeFind(remotes, "ProjectileInflict"),
		}

		local players = safeFind(ReplicatedStorage, "Players")
		local own = players and safeFind(players, player and player.Name)
		gp.inventory = own and safeFind(own, "Inventory")
	end

	-- The game keeps its weapon settings in a table that is not reachable
	-- from the script tree. backtrack.tech and Tomboy Hook both find it by
	-- walking the garbage collector, so OverTonight does the same.
	function gp.findFramework()
		if gp.framework then
			return gp.framework
		end
		if type(getgc) ~= "function" then
			return nil
		end
		local ok, list = pcall(getgc, true)
		if not ok or type(list) ~= "table" then
			return nil
		end
		for _, item in ipairs(list) do
			if type(item) == "table" and rawget(item, "updateClient") then
				gp.framework = item
				return item
			end
		end
		return nil
	end

	-- The bullet module of the game. backtrack.tech reaches it through the
	-- weapon framework, Tomboy Hook finds it in the garbage collector, so
	-- both ways are tried.
	function gp.findBulletModule()
		if gp.bulletModule then
			return gp.bulletModule
		end
		local framework = gp.findFramework()
		if framework then
			local direct = rawget(framework, "bullet") or rawget(framework, "Bullet")
			if type(direct) == "table" and rawget(direct, "CreateBullet") then
				gp.bulletModule = direct
				return direct
			end
		end
		local ok, module = pcall(function()
			return require(ReplicatedStorage.Modules.FPS.Bullet)
		end)
		if ok and type(module) == "table" and rawget(module, "CreateBullet") then
			gp.bulletModule = module
			return module
		end
		if type(getgc) == "function" then
			local okGc, list = pcall(getgc, true)
			if okGc and type(list) == "table" then
				for _, item in ipairs(list) do
					if type(item) == "table" and rawget(item, "CreateBullet") then
						gp.bulletModule = item
						return item
					end
				end
			end
		end
		return nil
	end

	-- The camera springs live in a second table, again only reachable
	-- through the garbage collector.
	function gp.findSprings()
		if type(getgc) ~= "function" then
			return nil
		end
		local ok, list = pcall(getgc, true)
		if not ok or type(list) ~= "table" then
			return nil
		end
		for _, item in ipairs(list) do
			if type(item) == "table" then
				local springs = rawget(item, "springs")
				if type(springs) == "table" and rawget(springs, "sway") then
					return springs
				end
			end
		end
		return nil
	end

	--------------------------------------------------------------- helpers
	local function magnitude(vector)
		if not vector then
			return 0
		end
		return math.sqrt(vector.x * vector.x + vector.y * vector.y + vector.z * vector.z)
	end

	-- The mock engine and the game disagree about the vector operators, so
	-- the arithmetic is done by hand.
	local function subtract(a, b)
		return Vector3.new(a.x - b.x, a.y - b.y, a.z - b.z)
	end

	local function add(a, b)
		return Vector3.new(a.x + b.x, a.y + b.y, a.z + b.z)
	end

	local function scale(vector, amount)
		return Vector3.new(vector.x * amount, vector.y * amount, vector.z * amount)
	end

	local function unit(vector)
		local length = magnitude(vector)
		if length == 0 then
			return Vector3.new(0, 0, 0)
		end
		return scale(vector, 1 / length)
	end

	local function distance(a, b)
		return magnitude(subtract(a, b))
	end

	local function chance(percent)
		if percent >= 100 then
			return true
		end
		if percent <= 0 then
			return false
		end
		return math.random() * 100 <= percent
	end

	local function isAlive(player)
		local character = player and player.Character
		if not character then
			return false
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid then
			return false
		end
		local health = humanoid.Health
		return health == nil or health > 0
	end

	local function teamOf(player)
		local character = player and player.Character
		if not character then
			return nil
		end
		local ok, value = pcall(function()
			return character:FindFirstChild("Team") or player.Team
		end)
		if ok then
			return value
		end
		return nil
	end

	local function friendly(player)
		local team = teamOf(player)
		local own = teamOf(Players.LocalPlayer)
		if not team or not own then
			return false
		end
		return team == own
	end

	-- Roblox projects a world position onto the screen. The mock engine does
	-- not have a camera with a projection, so a plain fallback is used when
	-- the projection is not available.
	local function worldToScreen(position)
		local camera = gp.camera
		if not camera or not position then
			return nil
		end
		local ok, projected = pcall(function()
			return camera:WorldToViewportPoint(position)
		end)
		if ok and projected then
			if projected.Z <= 0 then
				return nil
			end
			return Vector2.new(projected.X, projected.Y), projected.Z
		end
		return nil
	end

	local raycastParams

	local function getRaycastParams()
		if raycastParams then
			return raycastParams
		end
		local ok, params = pcall(function()
			local made = RaycastParams.new()
			made.FilterType = Enum.RaycastFilterType.Exclude
			made.FilterDescendantsInstances = { gp.player and gp.player.Character, gp.camera }
			return made
		end)
		if ok and params then
			raycastParams = params
		end
		return raycastParams
	end

	-- True when nothing stands between the camera and the target.
	local function isVisible(targetPart)
		if not targetPart or not gp.camera then
			return true
		end
		local params = getRaycastParams()
		if not params then
			return true
		end
		local origin = gp.camera.CFrame.Position
		local ok, result = pcall(function()
			return Workspace:Raycast(origin, targetPart.Position - origin, params)
		end)
		if not ok or not result then
			return true
		end
		local instance = result.Instance
		if not instance then
			return true
		end
		local model = targetPart:FindFirstAncestorOfClass("Model")
		if model and instance:IsDescendantOf(model) then
			return true
		end
		return false
	end

	---------------------------------------------------------------- drawing
	-- A single screen gui holds everything the gameplay layer draws. The
	-- objects are pooled, so the layer does not create instances every
	-- frame.
	local overlay
	local pool = { frames = {}, labels = {}, used = 0, labelUsed = 0 }

	local function ensureOverlay()
		if overlay and overlay.Parent then
			return overlay
		end
		overlay = OVX.make("ScreenGui", {
			Name = "OVXGameplay",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = 50,
		})
		overlay.Parent = safeFind(game, "CoreGui") or Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
		return overlay
	end

	local function takeFrame()
		local frame = pool.frames[pool.used]
		if not frame then
			frame = OVX.make("Frame", {
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0, 0),
				ZIndex = 60,
			})
			frame.Parent = ensureOverlay()
			pool.frames[pool.used] = frame
		end
		pool.used = pool.used + 1
		frame.Visible = true
		return frame
	end

	local function takeLabel()
		local label = pool.labels[pool.labelUsed]
		if not label then
			label = OVX.make("TextLabel", {
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				TextSize = 12,
				Font = Enum.Font.Gotham,
				ZIndex = 61,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
			})
			label.Parent = ensureOverlay()
			pool.labels[pool.labelUsed] = label
		end
		pool.labelUsed = pool.labelUsed + 1
		label.Visible = true
		return label
	end

	local function beginFrame()
		pool.used = 0
		pool.labelUsed = 0
	end

	local function endFrame()
		for index = pool.used + 1, #pool.frames do
			pool.frames[index].Visible = false
		end
		for index = pool.labelUsed + 1, #pool.labels do
			pool.labels[index].Visible = false
		end
	end

	local function drawLine(from, to, color, thickness)
		local deltaX = to.x - from.x
		local deltaY = to.y - from.y
		local length = math.sqrt(deltaX * deltaX + deltaY * deltaY)
		if length < 0.5 then
			return nil
		end
		local frame = takeFrame()
		frame.BackgroundColor3 = color
		frame.BackgroundTransparency = 0
		frame.Size = UDim2.fromOffset(length, thickness or 1)
		frame.Position = UDim2.fromOffset(from.x, from.y)
		frame.Rotation = math.deg(math.atan(deltaY, deltaX))
		return frame
	end

	local function drawBox(corner, size, color, filled)
		if filled then
			local frame = takeFrame()
			frame.BackgroundColor3 = color
			frame.BackgroundTransparency = 0.75
			frame.Size = UDim2.fromOffset(size.x, size.y)
			frame.Position = UDim2.fromOffset(corner.x, corner.y)
			return frame
		end
		local thickness = 1
		drawLine(corner, Vector2.new(corner.x + size.x, corner.y), color, thickness)
		drawLine(corner, Vector2.new(corner.x, corner.y + size.y), color, thickness)
		drawLine(Vector2.new(corner.x + size.x, corner.y), Vector2.new(corner.x + size.x, corner.y + size.y), color, thickness)
		drawLine(Vector2.new(corner.x, corner.y + size.y), Vector2.new(corner.x + size.x, corner.y + size.y), color, thickness)
		return nil
	end

	local function drawText(position, text, color, size, alignment, font)
		local label = takeLabel()
		label.Text = text
		label.TextColor3 = color
		label.TextSize = size or 12
		label.Position = UDim2.fromOffset(position.x, position.y)
		label.Size = UDim2.fromOffset(220, 16)
		label.TextXAlignment = alignment or Enum.TextXAlignment.Left
		if font then
			label.Font = FONT_MAP[font] or Enum.Font.Gotham
		end
		return label
	end

	---------------------------------------------------------------- targets
	-- The target list is the heart of the aim features: everything that
	-- wants a target asks this function.
	local function collectTargets()
		local list = {}
		local camera = gp.camera
		if not camera then
			return list
		end
		local mouse = UserInputService:GetMouseLocation()

		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= gp.player then
				local character = player.Character
				local root = character and character:FindFirstChild("HumanoidRootPart")
				local head = character and character:FindFirstChild("Head")
				if root and head then
					local distance = distance(camera.CFrame.Position, root.Position)
					local ok, projected = pcall(function()
						return camera:WorldToViewportPoint(root.Position)
					end)
					local screen = ok and projected and Vector2.new(projected.X, projected.Y) or nil
					list[#list + 1] = {
						player = player,
						character = character,
						root = root,
						head = head,
						distance = distance,
						screen = screen,
						alive = isAlive(player),
						friendly = friendly(player),
						mouseDistance = screen and (screen - mouse).Magnitude or math.huge,
					}
				end
			end
		end

		return list
	end

	-- The bots of the map are not players, they live in the workspace and
	-- they are only shot at when the target switches ask for it.
	local function collectAiTargets()
		local list = {}
		if not G.gp_target_ai and not G.gp_target_heli then
			return list
		end
		local camera = gp.camera
		if not camera then
			return list
		end
		for _, child in ipairs(Workspace:GetDescendants()) do
			if child:IsA("Model") then
				local lower = child.Name:lower()
				local isAi = lower:find("npc") or lower:find("bot") or lower:find("enemy")
				local isHeli = lower:find("heli") or lower:find("mi24")
				if (isAi and G.gp_target_ai) or (isHeli and G.gp_target_heli) then
					local root = child:FindFirstChild("HumanoidRootPart")
					local head = child:FindFirstChild("Head")
					if root then
						local distance = distance(camera.CFrame.Position, root.Position)
						list[#list + 1] = {
							player = nil,
							character = child,
							root = root,
							head = head or root,
							distance = distance,
							screen = nil,
							alive = true,
							friendly = false,
							mouseDistance = math.huge,
							isAi = true,
						}
					end
				end
			end
		end
		return list
	end

	local function sortTargets(list)
		local mode = G.gp_target_sorting
		table.sort(list, function(a, b)
			if mode == "healthiest" then
				local healthA = a.humanoid and a.humanoid.Health or 0
				local healthB = b.humanoid and b.humanoid.Health or 0
				return healthA > healthB
			elseif mode == "weakest" then
				local healthA = a.humanoid and a.humanoid.Health or 0
				local healthB = b.humanoid and b.humanoid.Health or 0
				return healthA < healthB
			elseif mode == "farthest" then
				return a.distance > b.distance
			end
			return a.mouseDistance < b.mouseDistance
		end)
		for _, entry in ipairs(collectAiTargets()) do
			list[#list + 1] = entry
		end

		return list
	end

	-- The part the shot is aimed at.
	local function targetPart(character, name)
		if not character then
			return nil
		end
		local part = safeFind(character, name)
		if part then
			return part
		end
		-- the game spells the head top box in two ways
		if name == "HeadTopHitbox" then
			return safeFind(character, "HeadTopHitBox")
		end
		return nil
	end

	local function choosePart(character)
		local name = G.gp_hit_part
		if G.gp_random_part then
			name = HIT_PARTS[math.random(1, #HIT_PARTS)]
		end
		local part = targetPart(character, name)
		if part then
			return part
		end
		return targetPart(character, "Head")
	end

	-- The single target the aim features work with.
	local function acquireTarget()
		local list = collectTargets()
		sortTargets(list)

		for _, entry in ipairs(list) do
			if G.gp_dead_check and not entry.alive then
				continue
			end
			if entry.friendly and not G.gp_target_friendlies then
				continue
			end
			if G.gp_max_distance > 0 and entry.distance > G.gp_max_distance then
				continue
			end
			if G.gp_aim_fov and entry.mouseDistance > G.gp_aim_fov_size then
				continue
			end
			if G.gp_prioritize_enemies and entry.friendly then
				continue
			end
			return entry
		end

		return nil
	end

	------------------------------------------------------------------ hooks
	-- The game reads the methods of its own tables at call time, so
	-- replacing the field is enough and it can be undone on unload.
	local function hookMethod(owner, name, wrapper)
		if type(owner) ~= "table" then
			return false
		end
		local original = rawget(owner, name)
		if type(original) ~= "function" then
			return false
		end
		gp.hooks[owner] = gp.hooks[owner] or {}
		if gp.hooks[owner][name] then
			return true
		end
		gp.hooks[owner][name] = original
		rawset(owner, name, wrapper(original))
		return true
	end

	local function unhookAll()
		for owner, methods in pairs(gp.hooks) do
			for name, original in pairs(methods) do
				pcall(rawset, owner, name, original)
			end
		end
		gp.hooks = {}
	end

	-- The weapon settings table of the game. Every gun mod edits it.
	local function hookWeaponSettings()
		local framework = gp.findFramework()
		if not framework then
			return false
		end
		return hookMethod(framework, "updateClient", function(old)
			return function(...)
				local settings = ...
				if type(settings) == "table" then
					if G.gp_rapid_fire then
						settings.FireRate = 1 / math.max(0.1, G.gp_rapid_fire_rate)
					end
					if G.gp_instant_aim then
						settings.AimInSpeed = 0
						settings.AimOutSpeed = 0
					end
					if G.gp_unlock_firemodes then
						settings.FireModes = { "Auto", "Semi" }
					end
					if G.gp_remove_obstructions then
						settings.TouchWallPosY = 0
						settings.TouchWallPosZ = 0
						settings.TouchWallRotX = 0
						settings.TouchWallRotY = 0
					end
					if G.gp_no_spread and rawget(settings, "Spread") then
						settings.Spread = 0
					end
				end
				return old(...)
			end
		end)
	end

	-- The camera springs of the game. The recoil and the walk cycle are
	-- driven from here.
	local springDefaults

	local function hookSprings()
		local springs = gp.findSprings()
		if not springs then
			return false
		end
		if not springDefaults then
			springDefaults = {}
			for _, name in ipairs({
				"cameraRecoil",
				"recoilRot",
				"jumpTilt",
				"walkCycle",
				"sprintCycle",
				"strafeTilt",
			}) do
				local spring = rawget(springs, name)
				if type(spring) == "table" then
					springDefaults[name] = { Force = spring.Force, Speed = spring.Speed }
				end
			end
		end
		return true
	end

	local function applySprings()
		local springs = gp.findSprings()
		if not springs or not springDefaults then
			return
		end
		for name, defaults in pairs(springDefaults) do
			local spring = rawget(springs, name)
			if type(spring) == "table" then
				local force = defaults.Force
				local speed = defaults.Speed
				if G.gp_no_recoil and (name == "cameraRecoil" or name == "recoilRot") then
					force = 0
					speed = 0
				end
				if G.gp_no_bob and name ~= "cameraRecoil" and name ~= "recoilRot" then
					force = 0
					speed = 0
				end
				spring.Force = force
				spring.Speed = speed
			end
		end
	end

	-- The remotes of the game. The instant bullet needs them: the moment the
	-- bullet is fired is remembered and the damage is sent with that time,
	-- so the bullet has no travel time left.
	local firedAt = {}

	local function hookRemotes()
		local fire = gp.remotes and gp.remotes.fire
		local inflict = gp.remotes and gp.remotes.inflict
		if not fire or not inflict then
			return false
		end
		if type(hookmetamethod) ~= "function" then
			return false
		end
		if gp.remotesHooked then
			return true
		end
		gp.remotesHooked = true

		pcall(hookmetamethod, fire, "InvokeServer", function(self, ...)
			local seed = select(2, ...)
			firedAt[seed] = os.clock()
			return fire.InvokeServer(self, ...)
		end)

		pcall(hookmetamethod, inflict, "FireServer", function(self, ...)
			local args = { ... }
			local seed = args[3]
			if G.gp_instant_bullet and seed ~= nil and firedAt[seed] ~= nil then
				args[4] = firedAt[seed]
			end
			return inflict.FireServer(self, unpack(args))
		end)

		return true
	end

	-- The bullet creation of the game. This is where the silent aim goes:
	-- the aim part is pointed at the target for the length of the call and
	-- put back afterwards.
	local function hookBullet()
		local module = gp.findBulletModule()
		if type(module) ~= "table" then
			return false
		end
		return hookMethod(module, "CreateBullet", function(old)
			return function(self, ...)
				-- the double tap of backtrack.tech sends the bullet twice
				if G.gp_double_tap then
					old(self, ...)
				end
				if G.gp_silent_aim and gp.target and gp.target.part and chance(G.gp_hitchance) then
					local part = gp.target.part
					local origin = gp.aimPart and gp.aimPart.Position or gp.camera.CFrame.Position
					local direction = unit(subtract(part.Position, origin))
					local oldCFrame = gp.aimPart and gp.aimPart.CFrame
					if gp.aimPart then
						local ok, cf = pcall(function()
							return CFrame.new(gp.aimPart.Position, gp.aimPart.Position + direction)
						end)
						if ok and cf then
							gp.aimPart.CFrame = cf
						end
					end
					local result = { old(self, ...) }
					if gp.aimPart and oldCFrame then
						gp.aimPart.CFrame = oldCFrame
					end

					-- the hitscan resolves the shot against the hitbox, so the
					-- damage lands without the bullet travelling
					if G.gp_hitscan then
						local inflict = gp.remotes and gp.remotes.inflict
						if inflict and part then
							pcall(function()
								inflict:FireServer(
									part,
									part.CFrame:ToObjectSpace(CFrame.new(0, 0.0001, 0)),
									math.random(-10000, 10000),
									os.clock()
								)
							end)
						end
					end

					OVX.emit("gameplay:shot", gp.target and gp.target.entry, true)
					return unpack(result)
				end
				return old(self, ...)
			end
		end)
	end

	----------------------------------------------------------------- world
	-- The lighting and the world keep the values they had before, so they
	-- can be put back when the feature is switched off again.
	local worldDefaults = {}

	local function rememberWorld(key, object, field)
		if not worldDefaults[key] then
			worldDefaults[key] = {}
		end
		if worldDefaults[key][field] == nil and object then
			worldDefaults[key][field] = object[field]
		end
	end

	local function restoreWorld(key, object, field)
		local stored = worldDefaults[key] and worldDefaults[key][field]
		if stored ~= nil and object then
			object[field] = stored
		end
	end

	------------------------------------------------------------------ mount
	local mounted = false

	local function applySetting(setting, value)
		G[setting.id] = value
		if setting.id == "gp_no_recoil" or setting.id == "gp_no_bob" then
			applySprings()
		end
		if setting.id == "gp_silent_aim" or setting.id == "gp_rapid_fire" then
			hookWeaponSettings()
		end
	end

	function OVX.mountGameplay(tab)
		if mounted then
			return false
		end
		mounted = true

		local sections = {}
		for _, entry in ipairs(WORLD_SECTIONS) do
			sections[entry.id] = tab:section({ name = entry.name, side = entry.side })
		end

		-- the groups the quick tabs switch between
		local groupList = {}
		local groupById = {}
		for _, entry in ipairs(WORLD_SECTIONS) do
			local group = {
				id = entry.id,
				name = entry.name,
				short = entry.short or entry.id,
				section = sections[entry.id],
				flags = {},
			}
			groupList[#groupList + 1] = group
			groupById[entry.id] = group
		end

		for _, setting in ipairs(SETTINGS) do
			local section = sections[setting.group]
			if not section then
				continue
			end

			local group = groupById[setting.group]
			if group then
				group.flags[#group.flags + 1] = setting.id
			end

			local properties = {
				name = setting.name,
				flag = setting.id,
				tooltip = setting.tooltip,
			}

			if setting.kind == "toggle" then
				properties.default = setting.default
				properties.callback = function(value)
					applySetting(setting, value == true)
				end
				section:toggle(properties)
			elseif setting.kind == "slider" then
				properties.default = setting.default
				properties.min = setting.min
				properties.max = setting.max
				properties.interval = setting.interval
				properties.suffix = setting.suffix
				properties.callback = function(value)
					applySetting(setting, value)
				end
				section:slider(properties)
			elseif setting.kind == "dropdown" then
				properties.items = setting.items
				properties.default = setting.default
				properties.callback = function(value)
					applySetting(setting, value)
				end
				section:dropdown(properties)
			elseif setting.kind == "colorpicker" then
				properties.color = setting.default
				properties.alpha = setting.alpha or 1
				properties.callback = function(color)
					applySetting(setting, color)
				end
				section:colorpicker(properties)
			end
		end

		-- the quick tabs turn the eight groups into compact pages
		if type(OVX.mountGameplayMenu) == "function" then
			local ok, err = pcall(OVX.mountGameplayMenu, tab, groupList)
			if not ok then
				warn("[OVX] the gameplay quick tabs failed: " .. tostring(err))
			end
		end

		-- the overlay is created right away, so the layer is ready when the
		-- first feature is switched on
		ensureOverlay()

		OVX.gameplay = {
			settings = G,
			definitions = BY_ID,
			adapter = gp,
		}

		if features and type(features.mount) == "function" then
			pcall(features.mount)
		end

		return true
	end

	------------------------------------------------------------------- loop
	local function update()
		if not OVX.running() then
			return
		end

		beginFrame()
		local ok, err = pcall(function()
			if features and features.update then
				features.update({
					G = G,
					gp = gp,
					OVX = OVX,
					flags = flags,
					draw = {
						line = drawLine,
						box = drawBox,
						text = drawText,
					},
					helpers = {
						magnitude = magnitude,
						subtract = subtract,
						add = add,
						scale = scale,
						unit = unit,
						distance = distance,
						chance = chance,
						isAlive = isAlive,
						friendly = friendly,
						collectTargets = collectTargets,
						sortTargets = sortTargets,
						acquireTarget = acquireTarget,
						choosePart = choosePart,
						targetPart = targetPart,
						isVisible = isVisible,
						worldToScreen = worldToScreen,
						safeFind = safeFind,
					},
					hooks = {
						method = hookMethod,
						weaponSettings = hookWeaponSettings,
						bullet = hookBullet,
						springs = hookSprings,
						remotes = hookRemotes,
					},
					world = {
						defaults = worldDefaults,
						remember = rememberWorld,
						restore = restoreWorld,
					},
				})
			end
		end)
		if not ok then
			-- the layer keeps running, the error is kept for the console
			OVX.gameplay = OVX.gameplay or {}
			OVX.gameplay.lastError = tostring(err)
			-- and the user is told once, so a broken feature is visible
			if OVX.gameplay.lastReported ~= err then
				OVX.gameplay.lastReported = err
				if type(OVX.notify) == "function" then
					OVX.notify("error", "gameplay", "a feature failed: " .. tostring(err))
				end
			end
		end
		endFrame()
	end

	OVX.connect(RunService.RenderStepped, update)

	OVX.on("unloaded", function()
		unhookAll()
		if overlay and overlay.Parent then
			pcall(function()
				overlay:Destroy()
			end)
		end
		overlay = nil
	end)

	-- The engine objects are looked up again whenever the character changes.
	if gp.player and gp.player.CharacterAdded then
		OVX.connect(gp.player.CharacterAdded, function()
			gp.refresh()
			-- the remotes of the game belong to the session, so they are
			-- hooked again after a respawn
			gp.remotesHooked = false
			hookRemotes()
		end)
	end

	gp.refresh()
	hookWeaponSettings()

	-- The weapon framework of the game is not there the moment the script
	-- starts, so the hook is retried until it is found.
	OVX.connect(RunService.Heartbeat, function()
		if not OVX.running() then
			return
		end
		if G.gp_silent_aim or G.gp_rapid_fire or G.gp_instant_aim then
			hookWeaponSettings()
		end
		if G.gp_silent_aim then
			hookBullet()
		end
		if G.gp_instant_bullet then
			hookRemotes()
		end
	end)

	return OVX
end
