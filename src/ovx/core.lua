--[[
	OVX core — element registry, settings store, shared utilities.

	The vaderpaste library does not expose the instances it creates, so the
	library is patched (see library.lua) to hang `cfg.instance` / `cfg.body` off
	every element. This module wraps the library constructors once, and from
	then on every element in the menu is known to OVX: name, category, flag,
	default value, tooltip text and the GuiObject behind it.

	That registry is what powers search, the command palette, favourites,
	recently used, history, context menus and "jump to setting".
]]

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

return function(ctx)
	local library = ctx.library
	local flags = ctx.flags
	local OVX = ctx.ovx

	------------------------------------------------------------------ palette
	OVX.colors = {
		accent = Color3.fromRGB(139, 92, 246),
		success = Color3.fromRGB(74, 222, 128),
		warning = Color3.fromRGB(250, 204, 21),
		error = Color3.fromRGB(248, 113, 113),
		info = Color3.fromRGB(96, 165, 250),
		text = Color3.fromRGB(170, 170, 170),
		muted = Color3.fromRGB(105, 105, 120),
		panel = Color3.fromRGB(16, 16, 22),
		panel2 = Color3.fromRGB(22, 22, 30),
		border = Color3.fromRGB(46, 46, 58),
		row = Color3.fromRGB(8, 8, 8),
		row2 = Color3.fromRGB(22, 22, 22),
	}

	OVX.fonts = {
		library.font,
		Enum.Font.Gotham,
		Enum.Font.Code,
		Enum.Font.SourceSans,
	}

	----------------------------------------------------------------- settings
	OVX.settings = {
		ui_scale = 1,
		reduced_motion = false,
		compact = false,
		sidebar = false,
		sidebar_collapsed = false,
		tooltip_delay = 0.35,
		tooltip_values = true,
		notifications = true,
		notification_duration = 4,
		notification_sound = true,
		custom_cursor = true,
		autosave = false,
		last_tab = "Combat",
		side_button_4 = "previous tab",
		side_button_5 = "next tab",
		player_list = false,
		keybind_list = false,
	}

	OVX.data = {
		favourites = {},
		recent = {},
		pinned = {},
	}

	local SETTINGS_FILE = (library.directory or "inactivity") .. "/ovx.json"

	--------------------------------------------------------------- utilities
	-- Everything the OVX layer creates is tracked, so the whole script can
	-- be unloaded again without leaving anything behind in the game.
	OVX.connections = {}
	OVX.instances = {}

	function OVX.track(instance)
		table.insert(OVX.instances, instance)
		return instance
	end

	-- A connection to a service outlives the window, every one of them is
	-- tracked so it can be closed again.
	function OVX.connect(signal, callback)
		if not signal or type(signal.Connect) ~= "function" then
			return nil
		end

		local connection = signal:Connect(callback)
		table.insert(OVX.connections, connection)
		return connection
	end

	function OVX.make(class, properties, parent)
		local instance = Instance.new(class)
		for key, value in pairs(properties or {}) do
			instance[key] = value
		end
		if parent then
			instance.Parent = parent
		end
		OVX.track(instance)
		return instance
	end

	function OVX.tween(object, properties, duration, style, direction)
		local time = duration or 0.2
		if OVX.settings.reduced_motion then
			time = 0.01
		end
		local info = TweenInfo.new(
			time,
			style or Enum.EasingStyle.Quint,
			direction or Enum.EasingDirection.Out
		)
		local tween = TweenService:Create(object, info, properties)
		tween:Play()
		return tween
	end

	function OVX.clamp(value, minimum, maximum)
		if value < minimum then
			return minimum
		end
		if value > maximum then
			return maximum
		end
		return value
	end

	function OVX.round(value, decimals)
		local mult = 10 ^ (decimals or 0)
		return math.floor(value * mult + 0.5) / mult
	end

	function OVX.isDark()
		return true
	end

	-- Human readable value for tooltips / copy actions.
	function OVX.valueToString(kind, value)
		if type(value) == "boolean" then
			return value and "on" or "off"
		end
		if type(value) == "number" then
			return tostring(OVX.round(value, 3))
		end
		if type(value) == "string" then
			return value
		end
		if type(value) == "table" then
			if value.Color then
				-- the components are floats, the format needs whole numbers
				local function channel(amount)
					return math.floor((amount or 0) * 255 + 0.5)
				end
				return string.format(
					"#%02X%02X%02X",
					channel(value.Color.R),
					channel(value.Color.G),
					channel(value.Color.B)
				)
			end
			if value.color then
				return OVX.valueToString("colorpicker", value.color)
			end
			if value.key then
				return tostring(value.key):gsub("Enum%.", "")
			end
			local parts = {}
			for _, item in ipairs(value) do
				parts[#parts + 1] = tostring(item)
			end
			if #parts > 0 then
				return table.concat(parts, ", ")
			end
			return "{}"
		end
		return tostring(value)
	end

	function OVX.keyToString(key)
		if key == nil then
			return "none"
		end
		if type(key) == "string" then
			return key:gsub("Enum%.", "")
		end
		local name = tostring(key):gsub("Enum%.", "")
		if name:find("MouseButton") then
			return name:gsub("UserInputType%.", "")
		end
		return name
	end

	------------------------------------------------------------- event bus
	OVX.listeners = {}

	function OVX.on(event, callback)
		OVX.listeners[event] = OVX.listeners[event] or {}
		table.insert(OVX.listeners[event], callback)
	end

	function OVX.emit(event, ...)
		local callbacks = OVX.listeners[event]
		if not callbacks then
			return
		end
		for _, callback in ipairs(callbacks) do
			local ok, err = pcall(callback, ...)
			if not ok then
				warn("[OVX] listener error on '" .. tostring(event) .. "': " .. tostring(err))
			end
		end
	end

	---------------------------------------------------------------- registry
	OVX.elements = {}
	OVX.tabs = {}
	-- Tabs that live in their own window. They are not part of the
	-- navigation of the menu, but the settings they hold are searchable.
	OVX.extraTabs = {}
	OVX.sections = {}
	OVX.elementByFlag = {}
	OVX.tabByCfg = {}

	function OVX.tabName(node)
		local current = node
		while current do
			if OVX.tabByCfg[current] then
				return OVX.tabByCfg[current]
			end
			current = current.__ovxParent
		end
		return "general"
	end

	-- vaderpaste only understands real enum values (or the literal "..." for
	-- "no key"). Anything else would blow up inside the library, so keys are
	-- normalised before they are handed back to it.
	local function sanitizeKey(key)
		if key == nil then
			return "..."
		end
		if type(key) == "string" then
			if key == "..." then
				return "..."
			end
			if string.find(key, "Enum", 1, true) then
				return key
			end
			return "..."
		end
		return key
	end

	OVX.sanitizeKey = sanitizeKey

	-- Capture the factory value of an element so "reset" can restore it.
	local function captureDefault(kind, cfg)
		if kind == "toggle" then
			return cfg.default == true
		elseif kind == "slider" then
			return cfg.default
		elseif kind == "dropdown" then
			if type(cfg.default) == "table" then
				local copy = {}
				for i, v in ipairs(cfg.default) do
					copy[i] = v
				end
				return copy
			end
			return cfg.default
		elseif kind == "colorpicker" then
			return { color = cfg.color, alpha = cfg.alpha }
		elseif kind == "keybind" then
			return { key = sanitizeKey(cfg.key), mode = cfg.mode }
		elseif kind == "textbox" then
			return cfg.default
		elseif kind == "hitpart_picker" then
			if type(cfg.default) == "table" then
				local copy = {}
				for i, v in ipairs(cfg.default) do
					copy[i] = v
				end
				return copy
			end
			return cfg.default
		end
		return nil
	end

	local function restoreFunction(kind, cfg)
		if kind == "colorpicker" then
			return function(value)
				cfg.set(value.color, value.alpha)
			end
		elseif kind == "keybind" then
			return function(value)
				cfg.set({
					key = sanitizeKey(value.key),
					mode = value.mode or cfg.mode,
					active = cfg.active,
				})
			end
		elseif kind == "dropdown" then
			return function(value)
				cfg.set(value)
			end
		elseif kind == "hitpart_picker" then
			return function(value)
				cfg.set(value)
			end
		elseif kind == "button" then
			-- a button has no value, it runs an action instead
			return function()
				return false
			end
		end
		return function(value)
			cfg.set(value)
		end
	end

	-- Restoring a value has to refresh the cached state as well: the library
	-- does not call back when a keybind is set through a table, so the entry
	-- would otherwise keep the old key.
	local function makeRestore(kind, cfg, entry)
		local restore = restoreFunction(kind, cfg)

		return function(value)
			restore(value)

			if kind == "keybind" then
				entry.current = { key = sanitizeKey(cfg.key), mode = cfg.mode }
			elseif kind == "colorpicker" then
				entry.current = { color = cfg.color, alpha = cfg.alpha }
			elseif value ~= nil then
				entry.current = value
			end
		end
	end

	---------------------------------------------------- library constructor wrap
	local KINDS = { "toggle", "slider", "dropdown", "colorpicker", "keybind", "button", "textbox", "hitpart_picker" }

	for _, kind in ipairs(KINDS) do
		local original = library[kind]
		library[kind] = function(self, props)
			props = props or {}

			-- placeholder entry: the library fires the callback during construction
			local entry = {
				kind = kind,
				flag = props.flag,
				name = props.name or kind,
				section = self and self.name or "general",
				tab = OVX.tabName(self),
				tooltip = props.tooltip,
				initialising = true,
				current = nil,
			}

			local userCallback = props.callback
			props.callback = function(value, second, ...)
				local previous = entry.current
				local changed = false

				if kind == "keybind" then
					local cfg = entry.cfg
					local key = sanitizeKey(cfg and cfg.key or (previous and previous.key))
					local mode = (cfg and cfg.mode) or (previous and previous.mode)
					changed = not previous or previous.key ~= key or previous.mode ~= mode
					entry.current = { key = key, mode = mode }
				elseif kind == "colorpicker" then
					local color = value or (previous and previous.color)
					local alpha = second or (previous and previous.alpha)
					changed = not previous or previous.color ~= color or previous.alpha ~= alpha
					entry.current = { color = color, alpha = alpha }
				else
					changed = previous ~= value
					entry.current = value
				end

				if changed and not entry.initialising and not OVX.applying then
					OVX.emit("element:changed", entry, previous, entry.current)
				end

				if userCallback then
					userCallback(value, second, ...)
				end
			end

			local cfg = original(self, props)

			entry.cfg = cfg
			-- a button has no flag of its own, it keeps the one it was
			-- given, so it can be found like every other row
			entry.flag = cfg.flag or props.flag
			entry.name = props.name or cfg.name or kind
			entry.instance = cfg.instance
			entry.default = captureDefault(kind, cfg)
			entry.restore = makeRestore(kind, cfg, entry)

			if kind == "keybind" then
				entry.current = { key = sanitizeKey(cfg.key), mode = cfg.mode }
			elseif kind == "colorpicker" then
				entry.current = { color = cfg.color, alpha = cfg.alpha }
			elseif entry.current == nil then
				entry.current = entry.default
			end

			entry.initialising = false

			OVX.elements[#OVX.elements + 1] = entry
			if entry.flag then
				OVX.elementByFlag[entry.flag] = entry
			end

			OVX.emit("element:added", entry)
			return cfg
		end
	end

	local originalSection = library.section
	library.section = function(self, props)
		props = props or {}
		local cfg = originalSection(self, props)
		cfg.__ovxTab = self
		cfg.__ovxParent = self
		OVX.sections[#OVX.sections + 1] = { name = cfg.name, tab = self.name, cfg = cfg }
		OVX.emit("section:added", cfg, self)
		return cfg
	end

	local originalTab = library.tab
	library.tab = function(self, props)
		props = props or {}
		local cfg = originalTab(self, props)
		cfg.__ovxParent = self

		-- The library opens tabs through its own button; wrap `open_tab` so
		-- OVX always learns which tab is active, no matter how it was opened.
		local originalOpen = cfg.open_tab
		cfg.open_tab = function(...)
			originalOpen(...)
			OVX.emit("tab:opened", cfg)
		end

		if OVX.suppressTabRegistration then
			OVX.extraTabs[#OVX.extraTabs + 1] = cfg
			OVX.tabByCfg[cfg] = cfg.name
		else
			OVX.tabs[#OVX.tabs + 1] = cfg
			OVX.tabByCfg[cfg] = cfg.name
			OVX.emit("tab:added", cfg)
		end
		return cfg
	end

	--------------------------------------------------------------- unloading
	-- The background loops ask this before they do any more work.
	function OVX.running()
		return not OVX.unloaded
	end

	-- Close every connection, destroy every instance and hand the library
	-- back. The game is left exactly as it was before the script ran.
	function OVX.unload()
		if OVX.unloaded then
			return false
		end
		OVX.unloaded = true

		-- the settings are worth keeping
		pcall(OVX.save)

		-- the preview holds a viewport and a render loop of its own
		if OVX.preview and type(OVX.preview.destroy) == "function" then
			pcall(OVX.preview.destroy)
		end

		for _, connection in ipairs(OVX.connections) do
			if connection and connection.Connected then
				pcall(function()
					connection:Disconnect()
				end)
			end
		end
		OVX.connections = {}

		for _, instance in ipairs(OVX.instances) do
			if instance and instance.Parent then
				pcall(function()
					instance:Destroy()
				end)
			end
		end
		OVX.instances = {}

		-- give the pointer and the mouse behaviour back to the game
		pcall(function()
			UserInputService.MouseIconEnabled = true
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end)

		if library and type(library.unload) == "function" then
			pcall(function()
				library:unload()
			end)
		end

		-- let the modules know before their state is gone
		OVX.emit("unloaded")

		-- drop the event bus and the element registry, they hold on to
		-- every instance and callback of the script
		OVX.listeners = {}
		OVX.elements = {}
		OVX.tabs = {}
		OVX.extraTabs = {}
		OVX.sections = {}
		OVX.elementByFlag = {}
		OVX.tabByCfg = {}
		OVX.commands = {}
		OVX.actions = {}
		OVX.keybinds = nil
		OVX.preview = nil

		-- the public handle in the executor goes away as well
		local shared = type(getgenv) == "function" and getgenv() or _G
		if shared.OverTonight == OVX then
			shared.OverTonight = nil
		end

		return true
	end

	-- The unload takes everything with it, so it asks first.
	function OVX.unloadWithConfirmation()
		if OVX.unloaded then
			return false
		end

		if type(OVX.confirm) == "function" then
			OVX.confirm(
				"unload OverTonight?",
				"The menu, the status bar and the character preview are removed and the game is left exactly as it was.",
				function()
					OVX.unload()
				end
			)
			return true
		end

		return OVX.unload()
	end

	------------------------------------------------------------------- focus
	function OVX.scrollerOf(instance)
		local node = instance
		while node and node ~= library.gui do
			if node:IsA("ScrollingFrame") then
				return node
			end
			node = node.Parent
		end
		return nil
	end

	function OVX.tabOfEntry(entry)
		for _, tab in ipairs(OVX.tabs) do
			if tab.name == entry.tab then
				return tab
			end
		end
		for _, tab in ipairs(OVX.extraTabs) do
			if tab.name == entry.tab then
				return tab
			end
		end
		return nil
	end

	function OVX.focus(entry, flash)
		local tab = OVX.tabOfEntry(entry)
		if tab then
			-- a tab in its own window has to be opened first
			if type(tab.open_window) == "function" then
				tab.open_window()
			end
			if tab.open_tab then
				tab.open_tab()
			end
		end

		local instance = entry.instance
		if instance and instance.Parent then
			local scroller = OVX.scrollerOf(instance)
			if scroller then
				local y = instance.AbsolutePosition.Y - scroller.AbsolutePosition.Y + scroller.CanvasPosition.Y
				scroller.CanvasPosition = Vector2.new(
					scroller.CanvasPosition.X,
					math.max(0, y - scroller.AbsoluteSize.Y * 0.35)
				)
			end
			if flash ~= false then
				OVX.flash(instance)
			end
		end
		OVX.emit("focus", entry)
	end

	function OVX.flash(instance)
		if not instance or not instance:IsA("GuiObject") then
			return
		end
		local original = instance.BackgroundColor3
		local transparency = instance.BackgroundTransparency
		instance.BackgroundColor3 = OVX.colors.accent
		instance.BackgroundTransparency = 0.45
		task.delay(0.12, function()
			if instance.Parent then
				instance.BackgroundColor3 = original
				instance.BackgroundTransparency = transparency
			end
		end)
	end

	---------------------------------------------------------------- persistence
	local function saveStore()
		local payload = {
			settings = OVX.settings,
			data = OVX.data,
		}
		pcall(writefile, SETTINGS_FILE, HttpService:JSONEncode(payload))
	end

	local function loadStore()
		if not isfile or not isfile(SETTINGS_FILE) then
			return
		end
		local ok, body = pcall(readfile, SETTINGS_FILE)
		if not ok or type(body) ~= "string" then
			return
		end
		local ok2, decoded = pcall(HttpService.JSONDecode, HttpService, body)
		if not ok2 or type(decoded) ~= "table" then
			return
		end
		if type(decoded.settings) == "table" then
			for key, value in pairs(decoded.settings) do
				if OVX.settings[key] ~= nil then
					OVX.settings[key] = value
				end
			end
		end
		if type(decoded.data) == "table" then
			for key, value in pairs(decoded.data) do
				if OVX.data[key] ~= nil and type(value) == "table" then
					OVX.data[key] = value
				end
			end
		end
	end

	OVX.save = saveStore
	OVX.load = loadStore

	loadStore()

	OVX.on("settings:changed", saveStore)

	------------------------------------------------------------------- recent
	function OVX.touchRecent(entry)
		if not entry or not entry.flag then
			return
		end
		local list = OVX.data.recent
		for index = #list, 1, -1 do
			if list[index] == entry.flag then
				table.remove(list, index)
			end
		end
		table.insert(list, 1, entry.flag)
		while #list > 12 do
			table.remove(list)
		end
		saveStore()
	end

	OVX.on("element:changed", function(entry)
		OVX.touchRecent(entry)
	end)

	OVX.flagValue = function(flag)
		return flags[flag]
	end

	return OVX
end
