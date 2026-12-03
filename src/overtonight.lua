--[[
	OverTonight - Private
	Built on the vaderpaste UI (https://github.com/i77lhm/vaderpaste) with the
	OVX enhancement layer (3D character preview, command palette, search,
	tooltips, notifications, keybind editor, configuration manager, ...).

	This file is generated: edit src/overtonight.lua and run `python3 tools/build.py`.
	The logo is embedded as a base64 PNG data URI (see assets/logo.lua).
]]

--!strict-off

local NAME = "OverTonight - Private"

--!native
--!optimize 2
--!nocheck

--------------------------------------------------------------------- services
local Players = game:GetService("Players")

------------------------------------------------------------------ ui library
local LIB_URLS = {
	"https://raw.githubusercontent.com/vornecc-pixel/Testing/arena/d1ab5f7d-testing/library.lua",
	"https://raw.githubusercontent.com/i77lhm/vaderpaste/refs/heads/main/library.lua",
}

local function httpGet(url)
	-- executors expose different names for the same thing
	local candidates = { request, http_request, syn and syn.request }
	for _, fn in ipairs(candidates) do
		if type(fn) == "function" then
			local ok, res = pcall(fn, {
				Url = url,
				Method = "GET",
			})
			if ok and type(res) == "table" then
				if not res.StatusCode or res.StatusCode == 200 then
					return res.Body
				end
			end
		end
	end
	-- last resort: Roblox's own HTTP (works on most executors)
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(body) == "string" and #body > 0 then
		return body
	end
	return nil
end

local library
for _, url in ipairs(LIB_URLS) do
	local body = httpGet(url)
	if body then
		-- compile inside the protected call, the chunk is only run once it
		-- turned out to be a function
		local ok, lib = pcall(loadstring, body)
		if ok and type(lib) == "function" then
			local ok2, result = pcall(lib)
			if ok2 and type(result) == "table" then
				library = result
				break
			end
		end
	end
end

if not library then
	warn("[OverTonight] failed to load the vaderpaste UI library")
	return
end

local flags = library.flags

---------------------------------------------------------------------- logo
-- Logo embedded at build time (base64 PNG, 480x160).
local LOGO_CHUNKS = {
--[[{{LOGO_CHUNKS}}]]
}

local LOGO_IMAGE = "data:image/png;base64," .. table.concat(LOGO_CHUNKS)

-- The stock vaderpaste library hardcodes "<name> | private" as the watermark.
-- Swap the typewriter animation for our own text instead of patching the library.
do
	local rawAnimation = library.animation
	library.animation = function(self, _text)
		return rawAnimation(self, NAME)
	end
end

--------------------------------------------------------------------- window
local window = library:window({
	name = NAME,
	size = UDim2.fromOffset(500, 650),
	logo = LOGO_IMAGE,
	watermark = NAME,
})

-- Fallback for the unpatched library: drop the logo into the title bar ourselves.
do
	if not window.logo_label then
		local frame = library.main_frame and library.main_frame[1]
		if frame then
			local logo = Instance.new("ImageLabel")
			logo.Name = "OverTonightLogo"
			logo.Image = LOGO_IMAGE
			logo.ImageTransparency = 0
			logo.BackgroundTransparency = 1
			logo.BorderSizePixel = 0
			logo.Position = UDim2.new(0, 14, 0, 6)
			logo.Size = UDim2.new(0, 112, 0, 28)
			logo.ScaleType = Enum.ScaleType.Fit
			logo.ZIndex = 4
			logo.Parent = frame
			window.logo_label = logo
		end
	end
end

-- Accent colour matched to the logo.
library:update_theme("accent", Color3.fromRGB(139, 92, 246))

---------------------------------------------------------------------- OVX
-- The enhancement layer. The modules are loaded before the menu is built so
-- every control is registered (search, favourites, tooltips, history, ...)
-- by the time it is created.
local OVX_MODULES = {
--[[{{OVX_MODULES}}]]
}

local ovxContext = {
	library = library,
	window = window,
	flags = flags,
	ovx = {},
	modules = {},
}

for _, module in ipairs(OVX_MODULES) do
	local name = module[1]
	local source = module[2]
	local chunk, err = loadstring(source)
	if chunk then
		local ok, loaded = pcall(chunk)
		if ok and type(loaded) == "function" then
			ovxContext.modules[name] = loaded
		else
			warn("[OverTonight] OVX module '" .. name .. "' failed: " .. tostring(loaded))
		end
	else
		warn("[OverTonight] could not load OVX module '" .. name .. "': " .. tostring(err))
	end
end

if ovxContext.modules.init then
	ovxContext.modules.init(ovxContext)
end

local OVX = ovxContext.ovx

if not OVX or not OVX.settings then
	warn("[OverTonight] the OVX layer failed to start")
	return
end

------------------------------------------------------------------- the menu
local combat = window:tab({ name = "combat" })
local visuals = window:tab({ name = "visuals" })
local misc = window:tab({ name = "misc" })
local preview = window:tab({ name = "preview" })
local config = window:tab({ name = "config" })

combat.open_tab()

------------------------------------------------------------------ config tab
do
	local theming = config:section({ name = "theming", side = "left" })
	theming:colorpicker({
		flag = "theme_accent",
		color = Color3.fromRGB(139, 92, 246),
		alpha = 1,
		tooltip = "Accent colour used across the interface, glows and highlights.",
		callback = function(color)
			library:update_theme("accent", color)
		end,
	})
	theming:slider({
		name = "ui scale",
		flag = "ovx_ui_scale",
		default = 100,
		min = 75,
		max = 135,
		interval = 1,
		suffix = "%",
		tooltip = "Scales the whole menu. Larger values make every control bigger.",
		callback = function(value)
			OVX.setUiScale(value / 100)
		end,
	})
	theming:toggle({
		name = "reduced motion",
		flag = "ovx_reduced_motion",
		default = false,
		tooltip = "Removes transitions and shortens animations to a single frame.",
		callback = function(value)
			OVX.setReducedMotion(value)
		end,
	})
	theming:toggle({
		name = "compact layout",
		flag = "ovx_compact",
		default = false,
		tooltip = "Tightens the spacing between settings for smaller screens.",
		callback = function(value)
			OVX.setCompact(value)
		end,
	})

	local interface = config:section({ name = "interface", side = "left" })
	interface:toggle({
		name = "sidebar navigation",
		flag = "ovx_sidebar",
		default = false,
		tooltip = "Shows an animated navigation rail. Ctrl+B toggles it.",
		callback = function(value)
			OVX.setSidebar(value)
		end,
	})
	interface:toggle({
		name = "compact sidebar",
		flag = "ovx_sidebar_compact",
		default = false,
		tooltip = "Shrinks the navigation rail to icons only.",
		callback = function(value)
			OVX.collapseSidebar(value)
		end,
	})
	interface:toggle({
		name = "performance hud",
		flag = "ovx_hud",
		default = false,
		tooltip = "Shows live fps, session time and status in the corner.",
		callback = function(value)
			OVX.setHudVisible(value)
		end,
	})
	interface:toggle({
		name = "custom cursor",
		flag = "ovx_cursor",
		default = true,
		tooltip = "Replaces the system cursor with a small accent dot that reacts to hover.",
		callback = function(value)
			OVX.settings.custom_cursor = value
			OVX.setCursorEnabled(value)
			OVX.save()
		end,
	})
	interface:slider({
		name = "tooltip delay",
		flag = "ovx_tooltip_delay",
		default = 35,
		min = 0,
		max = 200,
		interval = 5,
		suffix = "ms",
		tooltip = "How long the pointer must rest on a setting before its tooltip appears.",
		callback = function(value)
			OVX.settings.tooltip_delay = value / 100
			OVX.save()
		end,
	})
	interface:slider({
		name = "notification time",
		flag = "ovx_notification_duration",
		default = 4,
		min = 1,
		max = 15,
		interval = 1,
		suffix = "s",
		tooltip = "How long notifications stay on screen before they fade out.",
		callback = function(value)
			OVX.settings.notification_duration = value
			OVX.save()
		end,
	})
	interface:toggle({
		name = "notification sounds",
		flag = "ovx_notification_sound",
		default = true,
		tooltip = "Plays a short tone with each notification.",
		callback = function(value)
			OVX.settings.notification_sound = value
			OVX.save()
		end,
	})
	interface:dropdown({
		name = "mouse button 4",
		flag = "ovx_side_button_4",
		items = { "previous tab", "next tab", "command palette", "disabled" },
		default = "previous tab",
		tooltip = "What the first side mouse button does.",
		callback = function(value)
			OVX.settings.side_button_4 = value
			OVX.save()
		end,
	})
	interface:dropdown({
		name = "mouse button 5",
		flag = "ovx_side_button_5",
		items = { "next tab", "previous tab", "command palette", "disabled" },
		default = "next tab",
		tooltip = "What the second side mouse button does.",
		callback = function(value)
			OVX.settings.side_button_5 = value
			OVX.save()
		end,
	})

	local actions = config:section({ name = "quick actions", side = "right" })
	actions:button({
		name = "command palette",
		callback = function()
			OVX.openOverlay("palette")
		end,
	})
	actions:button({
		name = "search settings",
		callback = function()
			OVX.openOverlay("search")
		end,
	})
	actions:button({
		name = "undo",
		callback = function()
			OVX.undo()
		end,
	})
	actions:button({
		name = "redo",
		callback = function()
			OVX.redo()
		end,
	})
	actions:button({
		name = "restore defaults",
		callback = function()
			OVX.restoreDefaults()
		end,
	})
	actions:button({
		name = "save profile",
		callback = function()
			OVX.saveProfile()
		end,
	})
	actions:button({
		name = "load profile",
		callback = function()
			OVX.loadProfile()
		end,
	})

	local profiles = config:section({ name = "profiles", side = "right" })
	profiles:textbox({
		name = "profile name",
		flag = "ovx_profile_name",
		placeholder = "profile name",
	})
	profiles:button({
		name = "create / save",
		callback = function()
			local name = flags["ovx_profile_name"]
			if name and name ~= "" then
				OVX.saveProfile(name)
			else
				OVX.saveProfile()
			end
		end,
	})
	profiles:button({
		name = "rename current",
		callback = function()
			local name = flags["ovx_profile_name"]
			local current = OVX.configState and OVX.configState.current
			if name and name ~= "" and current then
				OVX.renameProfile(current, name)
			else
				OVX.notify("warning", "rename failed", "type a new name first")
			end
		end,
	})
	profiles:button({
		name = "delete current",
		callback = function()
			local current = OVX.configState and OVX.configState.current
			if current then
				OVX.requestDelete(current)
			else
				OVX.notify("warning", "no profile selected")
			end
		end,
	})
	profiles:toggle({
		name = "autosave",
		flag = "ovx_autosave",
		default = false,
		tooltip = "Writes the current settings to disk whenever they change.",
		callback = function(value)
			OVX.settings.autosave = value
			OVX.save()
		end,
	})

	-- The profile list with its load / rename / delete rows lives inside the
	-- same section, below the controls above.
	OVX.mountConfigManager(profiles)

	local keybinds = config:section({ name = "keybinds", side = "right" })
	keybinds:button({
		name = "open keybind editor",
		callback = function()
			OVX.openTab(combat)
			OVX.refreshKeybinds()
			OVX.notify("info", "keybind editor", "rows can be rebound in the combat tab")
		end,
	})
end

---------------------------------------------------------------- combat tab
do
	local binds = combat:section({ name = "keybinds", side = "left" })

	-- The rows below are the actual bindings; the editor that is mounted
	-- underneath lets them be rebound without leaving the menu.
	binds:keybind({
		name = "toggle menu",
		flag = "ovx_bind_menu",
		keybind_name = "Toggle menu",
		mode = "toggle",
		default = Enum.KeyCode.LeftControl,
		tooltip = "Shows or hides the whole window.",
		callback = function(active)
			OVX.setHudStatus(active and "menu visible" or "menu hidden")
		end,
	})
	binds:keybind({
		name = "command palette",
		flag = "ovx_bind_palette",
		keybind_name = "Command palette",
		mode = "toggle",
		default = Enum.KeyCode.K,
		tooltip = "Opens the palette with every action in the menu.",
		callback = function(active)
			if active then
				OVX.openOverlay("palette")
			end
		end,
	})
	binds:keybind({
		name = "search settings",
		flag = "ovx_bind_search",
		keybind_name = "Search",
		mode = "toggle",
		default = Enum.KeyCode.F,
		tooltip = "Opens the search overlay.",
		callback = function(active)
			if active then
				OVX.openOverlay("search")
			end
		end,
	})
	binds:keybind({
		name = "sidebar",
		flag = "ovx_bind_sidebar",
		keybind_name = "Sidebar",
		mode = "toggle",
		default = Enum.KeyCode.B,
		tooltip = "Shows or hides the navigation rail.",
		callback = function(active)
			OVX.setSidebar(active)
		end,
	})

	OVX.mountKeybindEditor(binds)
end

--------------------------------------------------------------- visuals tab
do
	local favourites = visuals:section({ name = "favourites", side = "left" })
	OVX.mountDynamicList(favourites, OVX.favouriteEntries, "no favourites yet")

	local tips = visuals:section({ name = "tips", side = "right" })
	tips:toggle({
		name = "show tooltips",
		flag = "ovx_tooltips",
		default = true,
		tooltip = "Hover any setting to read what it does.",
		callback = function(value)
			OVX.settings.tooltip_values = value
			OVX.save()
		end,
	})
	tips:toggle({
		name = "show notifications",
		flag = "ovx_notifications",
		default = true,
		tooltip = "Turns the corner notifications off.",
		callback = function(value)
			OVX.settings.notifications = value
			OVX.save()
		end,
	})
end

------------------------------------------------------------------ misc tab
do
	local recent = misc:section({ name = "recently used", side = "left" })
	OVX.mountDynamicList(recent, OVX.recentEntries, "nothing used yet")

	local about = misc:section({ name = "about", side = "right" })
	about:button({
		name = "copy the discord invite",
		callback = function()
			pcall(function()
				setclipboard("https://discord.gg/overt")
			end)
			OVX.notify("info", "copied", "the invite is on your clipboard")
		end,
	})
	about:button({
		name = "reload the menu",
		callback = function()
			OVX.notify("info", "reload", "run the script again in your executor")
		end,
	})
end

---------------------------------------------------------------- 3D preview
do
	if OVX.preview then
		OVX.preview.mount(preview)

		local controls = preview:section({ name = "character preview", side = "right" })

		local function playerItems()
			local items = { "self" }
			for _, player in ipairs(Players:GetPlayers()) do
				if player ~= Players.LocalPlayer then
					table.insert(items, player.Name)
				end
			end
			return items
		end

		local target = controls:dropdown({
			name = "preview target",
			flag = "ovx_preview_target",
			items = playerItems(),
			default = "self",
			tooltip = "Whose character is shown in the viewport.",
			callback = function(value)
				OVX.preview.setTarget(value)
			end,
		})

		controls:button({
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
		controls:toggle({
			name = "auto rotate",
			flag = "ovx_preview_spin",
			default = true,
			tooltip = "Slowly turns the character like a turntable.",
			callback = function(value)
				OVX.preview.setSpin(value)
			end,
		})
		controls:toggle({
			name = "pause rotation",
			flag = "ovx_preview_pause",
			default = false,
			tooltip = "Stops the automatic rotation without losing the current angle.",
			callback = function(value)
				OVX.preview.setPaused(value)
			end,
		})
		controls:toggle({
			name = "idle animation",
			flag = "ovx_preview_animate",
			default = true,
			tooltip = "Adds a subtle idle sway so the model never looks frozen.",
			callback = function(value)
				OVX.preview.setAnimate(value)
			end,
		})
		controls:toggle({
			name = "show platform",
			flag = "ovx_preview_platform",
			default = true,
			tooltip = "Shows the rotating stage under the character.",
			callback = function(value)
				OVX.preview.setPlatform(value)
			end,
		})
		controls:slider({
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
		controls:slider({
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
		controls:slider({
			name = "camera pitch",
			flag = "ovx_preview_pitch",
			default = -8,
			min = -60,
			max = 40,
			interval = 1,
			suffix = "°",
			tooltip = "Tilts the camera. Dragging the model vertically does the same.",
			callback = function(value)
				OVX.preview.setPitch(value)
			end,
		})
		controls:slider({
			name = "rotation speed",
			flag = "ovx_preview_spin_speed",
			default = 28,
			min = 0,
			max = 120,
			interval = 1,
			suffix = "°/s",
			tooltip = "How quickly the turntable spins.",
			callback = function(value)
				OVX.preview.setSpinSpeed(value)
			end,
		})
		controls:button({
			name = "reset camera",
			callback = function()
				OVX.preview.resetCamera()
			end,
		})
		controls:button({
			name = "refresh character",
			callback = function()
				OVX.preview.refresh()
			end,
		})
	end
end

--------------------------------------------------------------------- finish
library:config_list_update()

return {
	library = library,
	window = window,
	flags = flags,
	ovx = OVX,
	name = NAME,
	logo = LOGO_IMAGE,
}
