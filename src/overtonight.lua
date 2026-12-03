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

--------------------------------------------------------------------- shared
-- The handle of the running script is kept in the executor's global
-- environment. A second run unloads the first one, and the user can also
-- call `getgenv().OverTonight.unload()` by hand.
local shared = type(getgenv) == "function" and getgenv() or _G

if shared.OverTonight and type(shared.OverTonight.unload) == "function" then
	pcall(function()
		shared.OverTonight.unload()
	end)
end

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
	size = UDim2.fromOffset(500, 600),
	logo = LOGO_IMAGE,
	watermark = NAME,
})

-- Fallback for the unpatched library: drop the logo into the header band
-- ourselves. The patched library already does this.
do
	if not window.logo_label then
		local frame = window.frame or (library.main_frame and library.main_frame[#library.main_frame])
		if frame then
			local logo = OVX.track(Instance.new("ImageLabel"))
			logo.Name = "OverTonightLogo"
			logo.ImageTransparency = 0
			logo.BackgroundTransparency = 1
			logo.BorderSizePixel = 0
			logo.Position = UDim2.new(0, 14, 0, 4)
			logo.Size = UDim2.new(0, 72, 0, 24)
			logo.ScaleType = Enum.ScaleType.Fit
			logo.ZIndex = 4
			logo.Parent = frame

			-- the Content API is the reliable way to show an embedded image
			local content = rawget(_G, "Content")
			local base64 = LOGO_IMAGE:match("base64,(.+)$")
			local shown = false
			if content and base64 and type(content.fromBase64) == "function" then
				local ok, decoded = pcall(content.fromBase64, base64)
				if ok and decoded then
					shown = pcall(function()
						logo.ImageContent = decoded
					end)
				end
			end
			if not shown then
				logo.Image = LOGO_IMAGE
			end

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
	logo = LOGO_IMAGE,
	title = NAME,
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
local gameplay = window:tab({ name = "gameplay" })
local visuals = window:tab({ name = "visuals" })
local misc = window:tab({ name = "misc" })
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
		name = "player list",
		flag = "ovx_player_list",
		default = false,
		tooltip = "Shows the floating list of players next to the menu.",
		callback = function(value)
			OVX.settings.player_list = value
			OVX.save()
			if window.toggle_playerlist then
				window.toggle_playerlist(value)
			end
		end,
	})
	interface:toggle({
		name = "floating keybind list",
		flag = "ovx_keybind_list",
		default = false,
		tooltip = "Shows the floating list of keybinds in the corner of the screen.",
		callback = function(value)
			OVX.settings.keybind_list = value
			OVX.save()
			if window.toggle_list then
				window.toggle_list(value)
			end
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
		name = "unload everything",
		tooltip = "Removes the menu, the status bar and the character preview from the game.",
		callback = function()
			OVX.unloadWithConfirmation()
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
		-- Insert does not fight with the ctrl shortcuts of the palette,
		-- the search and the sidebar
		default = Enum.KeyCode.Insert,
		tooltip = "Shows or hides the whole window. The status bar keeps working while it is hidden.",
		callback = function(active)
			-- the callback is the only thing that has to change the window,
			-- the status bar keeps working while the menu is hidden
			OVX.setMenuVisible(active and true or false)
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

-------------------------------------------------------------- gameplay tab
-- The merged gameplay layer: the best of backtrack.tech v1.7c, Pin.Reta
-- and Tomboy Hook. Every row is built by the gameplay module, so the
-- settings live in one place and are saved with the rest of the profile.
do
	OVX.mountGameplay(gameplay)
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

	local tools = misc:section({ name = "tools", side = "right" })
	tools:button({
		name = "character preview",
		tooltip = "Opens the character inspector in its own window.",
		callback = function()
			if OVX.preview then
				OVX.preview.open()
			end
		end,
	})
	tools:button({
		name = "toggle status bar",
		tooltip = "Shows or hides the watermark with the fps, ping, place and user.",
		callback = function()
			OVX.toggleStatusBar()
		end,
	})
	tools:button({
		name = "hide the menu",
		tooltip = "Hides the window. The status bar brings it back.",
		callback = function()
			OVX.setMenuVisible(false)
		end,
	})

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
		name = "unload everything",
		tooltip = "Removes the menu, the status bar and the character preview from the game.",
		callback = function()
			OVX.unloadWithConfirmation()
		end,
	})
end

--------------------------------------------------------------------- finish
library:config_list_update()

-- the handle is public, so the script can be unloaded from the console
shared.OverTonight = OVX

return {
	library = library,
	window = window,
	flags = flags,
	ovx = OVX,
	name = NAME,
	logo = LOGO_IMAGE,
}
