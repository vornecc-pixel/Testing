--[[
	OverTonight - Private
	Built on the vaderpaste UI (https://github.com/i77lhm/vaderpaste).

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
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = Workspace.CurrentCamera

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
		local ok, lib = pcall(loadstring(body))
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

------------------------------------------------------------------- the menu
local combat = window:tab({ name = "combat" })
local visuals = window:tab({ name = "visuals" })
local misc = window:tab({ name = "misc" })
local config = window:tab({ name = "config" })

combat.open_tab()

------------------------------------------------------------------ helpers
-- vaderpaste fires every callback immediately with the default value, so all
-- state has to exist before the element that writes to it is created.
local function state(default)
	local box = { value = default }
	return box
end

local function get(flag)
	local v = flags[flag]
	return v
end

----------------------------------------------------------------- config tab
do
	local theming = config:section({ name = "theming", side = "left" })
	theming:colorpicker({
		flag = "theme_accent",
		color = Color3.fromRGB(139, 92, 246),
		alpha = 1,
		callback = function(color)
			library:update_theme("accent", color)
		end,
	})

	local interface = config:section({ name = "interface", side = "left" })
	interface:toggle({
		name = "keybind list",
		flag = "ui_keybind_list",
		default = true,
		callback = function(value)
			window.toggle_list(value)
		end,
	})
	interface:toggle({
		name = "player list",
		flag = "ui_player_list",
		default = false,
		callback = function(value)
			window.toggle_playerlist(value)
		end,
	})
	interface:toggle({
		name = "watermark",
		flag = "ui_watermark",
		default = true,
		callback = function(value)
			window.toggle_watermark(value)
		end,
	})
	interface:keybind({
		name = "menu",
		flag = "ui_bind",
		default = Enum.KeyCode.End,
		display = "menu",
	})

	local configs = config:section({ name = "configuration system", side = "right" })
	library.config_holder = configs:dropdown({
		name = "configs",
		flag = "cfg_list",
		items = {},
	})
	configs:textbox({
		flag = "cfg_name",
		placeholder = "config name",
	})
	configs:button({
		name = "create",
		callback = function()
			local name = flags["cfg_name"]
			if name and name ~= "" then
				writefile(library.directory .. "/configs/" .. name .. ".cfg", library:get_config())
				library:config_list_update()
			end
		end,
	})
	configs:button({
		name = "load",
		callback = function()
			local name = flags["cfg_list"]
			if name then
				library:load_config(readfile(library.directory .. "/configs/" .. name .. ".cfg"))
			end
		end,
	})
	configs:button({
		name = "delete",
		callback = function()
			local name = flags["cfg_list"]
			if name then
				delfile(library.directory .. "/configs/" .. name .. ".cfg")
				library:config_list_update()
			end
		end,
	})
	configs:button({
		name = "unload menu",
		callback = function()
			library:unload()
		end,
	})
end

------------------------------------------------------------------- features
-- Feature bodies are merged in here once the main script / donor scripts /
-- feature list are confirmed.

--------------------------------------------------------------------- finish
library:config_list_update()

return {
	library = library,
	window = window,
	flags = flags,
	name = NAME,
	logo = LOGO_IMAGE,
}
