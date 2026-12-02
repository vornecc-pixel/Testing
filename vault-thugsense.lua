-- vault-thugsense.lua
-- vault | fust survival — 1:1 engine port onto Thugsense UI
-- base engine: vault-fust-v14_29 (atlanta fork) — logic COPIED VERBATIM
-- only the UI layer is reimplemented on Thugsense. flags = library.Flags
-- so every engine read (flags["Enabled"], colorOf("Box_Color"), ...) works
-- natively against Thugsense's live flag store.









---
---
---
---
---
---
---
--
if not LPH_OBFUSCATED then
	LPH_OBFUSCATED = false
	NONE = "NONE"
	FAST = "FAST"
	BALANCED = "BALANCED"
	ERROR_HANDLING = function(...) return ... end
	VM = function(...) return ... end
	PRESET = function(...) return ... end
	LPH_ATTRIBUTES = function(...) end
end

-- ==================================================================
-- // Xeno executor compatibility layer + Thugsense library loader
-- ==================================================================
local _xeno = {}
local library
do
	local genv = (getgenv and getgenv()) or _G
	local execName = ""
	pcall(function()
		local fn = identifyexecutor or getexecutorname or genv.identifyexecutor or genv.getexecutorname
		if type(fn) == "function" then
			execName = tostring(fn() or "")
		end
	end)
	local isXeno = (execName:lower():find("xeno", 1, true) ~= nil)
		or (type(genv) == "table" and rawget(genv, "Xeno") ~= nil)
	pcall(function()
		if shared and type(shared.__Xeno) == "table" then isXeno = true end
	end)
	_xeno.isXeno = isXeno
	_xeno.execName = execName

	-- Wait briefly for Xeno's async CoreGui.Drawing ScreenGui to finish spawning
	if isXeno then
		pcall(function()
			local cg = game:GetService("CoreGui")
			local t0 = os.clock()
			while not cg:FindFirstChild("Drawing") and (os.clock() - t0) < 1.5 do
				task.wait(0.03)
			end
		end)
	end

	-- Safe CustomAsset + Font wrappers exposed on _G for patched Thugsense source
	local rawCustomAsset = getcustomasset or genv.getcustomasset or getsynasset or genv.getsynasset
	_G.__vaultSafeCustomAsset = function(path)
		if type(rawCustomAsset) ~= "function" or type(path) ~= "string" then
			return ""
		end
		local ok, asset = pcall(rawCustomAsset, path)
		if ok and type(asset) == "string" then
			return asset
		end
		return ""
	end

	_G.__vaultSafeFont = function(asset, weight, style)
		if type(asset) == "string" and asset ~= "" then
			local ok, f = pcall(function()
				if weight and style then
					return Font.new(asset, weight, style)
				end
				return Font.new(asset)
			end)
			if ok and f then return f end
		end
		local okFallback, fallback = pcall(Font.fromEnum, Enum.Font.Tahoma)
		if okFallback and fallback then return fallback end
		return Font.fromEnum(Enum.Font.SourceSans)
	end

	-- Sanitize & safely tear down any previous Thugsense instance before re-loading
	local oldLib = genv.Library
	if type(oldLib) == "table" then
		if type(oldLib.Connections) == "table" then
			for _, entry in pairs(oldLib.Connections) do
				if type(entry) == "table" and entry.Connection == nil then
					entry.Connection = { Disconnect = function() end }
				end
			end
		end
		pcall(function()
			if type(oldLib.Unload) == "function" then
				oldLib:Unload()
			end
		end)
		genv.Library = nil
	end

	-- Pre-create VFS directories in parent-first order and flush Xeno's async
	-- VirtualFiles.ChangesQueue (0.777s sync interval) before getcustomasset runs,
	-- preventing Xeno's unsaved-queue race in Xeno.getcustomasset.
	local _isfolder = isfolder or genv.isfolder
	local _makefolder = makefolder or genv.makefolder
	local _isfile = isfile or genv.isfile
	local _writefile = writefile or genv.writefile
	if type(_isfolder) == "function" and type(_makefolder) == "function" then
		local createdDir = false
		for _, dir in ipairs({ "scriptname", "scriptname/Configs", "scriptname/Assets", "vault_fust_configs" }) do
			local okHas, has = pcall(_isfolder, dir)
			if not (okHas and has) then
				pcall(_makefolder, dir)
				createdDir = true
			end
		end
		if isXeno and createdDir then
			task.wait(0.9)
		end
		if isXeno and type(_isfile) == "function" and type(_writefile) == "function" then
			local preAssets = {
				{ "scriptname/Assets/Saturation.png", "https://github.com/sametexe001/images/blob/main/saturation.png?raw=true" },
				{ "scriptname/Assets/Value.png", "https://github.com/sametexe001/images/blob/main/value.png?raw=true" },
				{ "scriptname/Assets/Hue.png", "https://github.com/sametexe001/images/blob/main/hue.png?raw=true" },
				{ "scriptname/Assets/Scrollbar.png", "https://github.com/sametexe001/images/blob/main/scrollbar.png?raw=true" },
				{ "scriptname/Assets/Checkers.png", "https://github.com/sametexe001/images/blob/main/checkers.png?raw=true" },
				{ "scriptname/Assets/Resize.png", "https://github.com/sametexe001/images/blob/main/resize.png?raw=true" },
				{ "scriptname/Assets/Windows-XP-Tahoma.ttf", "https://github.com/sametexe001/luas/raw/refs/heads/main/fonts/windows-xp-tahoma.ttf" },
			}
			local wroteAsset = false
			for _, item in ipairs(preAssets) do
				local okExists, exists = pcall(_isfile, item[1])
				if not (okExists and exists) then
					local okDl, body = pcall(function() return game:HttpGet(item[2]) end)
					if okDl and type(body) == "string" and #body > 0 then
						pcall(_writefile, item[1], body)
						wroteAsset = true
					end
				end
			end
			if wroteAsset then
				task.wait(0.9)
			end
			local fontJson = "scriptname/Assets/Windows-XP-Tahoma.json"
			local okJson, hasJson = pcall(_isfile, fontJson)
			if not (okJson and hasJson) then
				local ttfAsset = _G.__vaultSafeCustomAsset("scriptname/Assets/Windows-XP-Tahoma.ttf")
				if ttfAsset ~= "" then
					local encoded = game:GetService("HttpService"):JSONEncode({
						name = "Windows-XP-Tahoma",
						faces = { { name = "Regular", weight = 200, style = "Regular", assetId = ttfAsset } },
					})
					pcall(_writefile, fontJson, encoded)
					task.wait(0.9)
				end
			end
		end
	end

	local libSrc = game:HttpGet("https://raw.githubusercontent.com/crisnigh7-wq/thugsense-vault-fork/refs/heads/main/Library-thugsense.lua")
	libSrc = libSrc:gsub("Font%.new%(getcustomasset%(", "_G.__vaultSafeFont(_G.__vaultSafeCustomAsset(")
	libSrc = libSrc:gsub("getcustomasset%(", "_G.__vaultSafeCustomAsset(")
	libSrc = libSrc:gsub(
		"Value%.Connection:Disconnect%(%)",
		"pcall(function() if Value and Value.Connection then Value.Connection:Disconnect() end end)"
	)
	libSrc = libSrc:gsub("coroutine%.close%(Value%)", "pcall(coroutine.close, Value)")

	local libChunk, libErr = loadstring(libSrc)
	if not libChunk then
		error("[Vault] Failed to compile Thugsense library: " .. tostring(libErr))
	end
	library = libChunk()
end

-- ── runtime patches to the library ─────────────────────────────────────
-- 1) Toggle:Set bug: `Value = Bool or not Value` makes EVERY Default=false
--    toggle fire its callback as TRUE at init (silent aim, triggerbot,
--    autoshoot, freecam... all "on" without you touching anything), and
--    SetFlags(false) flips a toggle on instead of off (config loads chaos).
--    Fix: start Default=false toggles genuinely off, and make explicit
--    Set(bool) a real set. Clicks (Set() with no arg) still flip 1:1.
do
	local Sections = library.Sections
	local oldToggle = Sections.Toggle
	Sections.Toggle = function(self, Data)
		local wasStripped = type(Data) == "table" and Data.Default == false
		if wasStripped then
			Data.Default = nil -- skip the library's broken init Set
		end
		local t = oldToggle(self, Data)
		if type(t) == "table" then
			if wasStripped then
				t.Value = false
				library.Flags[t.Flag] = false
			end
			if type(t.Set) == "function" then
				local oldSet = t.Set
				t.Set = function(sv, Bool)
					if Bool == nil then return oldSet(sv) end -- click: flip as normal
					if t.Value == Bool then return end        -- already there: no-op
					if Bool == false and not t.Value then
						-- value already falsy — the library's Set(false) would
						-- flip it ON here; set state directly instead
						t.Value = false
						library.Flags[t.Flag] = false
						if t.Callback then pcall(t.Callback, false) end
						return
					end
					return oldSet(sv, Bool)
				end
			end
		end
		return t
	end
end

-- 2) FadeItem: page fades create one TweenService tween per element.
--    Fade-IN of a settled page tweens every element from 0 to 0 — pure
--    waste that hitches the frame. Skip no-op fades (fade-in of an already
--    opaque page), keep real fades for hide/show of mid-fade states.
do
	local oldFade = library.FadeItem
	library.FadeItem = function(self, Item, Property, Visibility, Speed)
		if Visibility == true and Item[Property] <= 0.01 then
			-- fake tween whose Completed fires immediately; Connect must return
			-- a connection-like object or Library:Connect stores a nil .Connection
			-- entry that crashes the library's own Unload
			local fakeSignal
			fakeSignal = {
				Connect = function(_, fn)
					task.spawn(fn)
					return { Disconnect = function() end }
				end,
			}
			return { Tween = { Completed = fakeSignal } }
		end
		return oldFade(self, Item, Property, Visibility, Speed)
	end
end

-- 3) Button:Press runs the callback, then plays a press-flash with a
--    task.wait(0.1) in the middle. A button whose callback tears down the
--    UI (Unload Script) leaves Items destroyed when Press resumes, so the
--    trailing `Items["Text"]:ChangeItemTheme` indexes nil and throws. The
--    callback already fired, so the flash is purely cosmetic — wrap Press
--    in pcall so a torn-down UI can't crash the session.
do
	local Sections = library.Sections
	local oldButton = Sections.Button
	Sections.Button = function(self, Data)
		local b = oldButton(self, Data)
		if type(b) == "table" and type(b.Press) == "function" then
			local realPress = b.Press
			b.Press = function(...)
				pcall(realPress, ...)
			end
		end
		return b
	end
end

-- 4) Label:Colorpicker forgets to register its flag. Toggle:Colorpicker
--    does `Library.Flags[Flag] = Extension`; the Label version returns the
--    picker without that line, so the Settings theme pickers never get a
--    flag entry (config can't save them, and CurrentColorpicker bookkeeping
--    is incomplete). Re-register the flag for Label-attached pickers.
do
	local Sections = library.Sections
	local oldLabel = Sections.Label
	Sections.Label = function(self, Data)
		local lbl = oldLabel(self, Data)
		if type(lbl) == "table" and type(lbl.Colorpicker) == "function" then
			local realCP = lbl.Colorpicker
			lbl.Colorpicker = function(selfLbl, cpData)
				local cp, ext = realCP(selfLbl, cpData)
				if type(cp) == "table" and cp.Flag and ext ~= nil then
					library.Flags[cp.Flag] = ext
				end
				return cp, ext
			end
		end
		return lbl
	end
end

local flags = library.Flags            -- live flag store, same role as atlanta's library.flags

-- watermark + keybind list
local _Watermark  = library:Watermark("Vault | fust survival paid")
local _KeybindList = library:KeybindList()

-- center watermark horizontally at the top of the screen
task.defer(function()
    pcall(function()
        local f = _Watermark.Frame
            or (_Watermark.Main and _Watermark.Main.Parent)
            or _Watermark.Instance
        if f and typeof(f) == "Instance" and f:IsA("GuiObject") then
            f.AnchorPoint = Vector2.new(0.5, 0)
            f.Position    = UDim2.new(0.5, 0, 0, 8)
        end
    end)
end)

pcall(function() _Watermark:SetVisibility(true) end)   -- visible by default
pcall(function() _KeybindList:SetVisibility(false) end)

-- cleanup stale GUIs from previous executions (both CoreGui and gethui / Xeno HUI)
do
	local staleNames = {
		VaultInvViewer = true, VaultTargetInfo = true, VaultSessionTracker = true,
		VaultCrosshair = true, VaultRelaySolver = true, VaultBunkerNotify = true,
	}
	local roots = { game:GetService("CoreGui") }
	pcall(function()
		if gethui then
			local h = gethui()
			if h and h ~= roots[1] then table.insert(roots, h) end
		end
	end)
	for _, root in ipairs(roots) do
		pcall(function()
			for _, sg in ipairs(root:GetChildren()) do
				if staleNames[sg.Name] then sg:Destroy() end
			end
		end)
	end
end

local players = game:GetService("Players")
local uis = game:GetService("UserInputService")
local ws = game:GetService("Workspace")
local coregui = game:GetService("CoreGui")
local run = game:GetService("RunService")

local drawingnew = Drawing.new
local colornew = Color3.fromRGB
local vec2 = Vector2.new
local vec3 = Vector3.new
local mathfloor = math.floor
local mathclamp = math.clamp
local mathmax = math.max
local mathmin = math.min
local mathrad = math.rad
local mathtan = math.tan
local mathhuge = math.huge
local mathsqrt = math.sqrt
local mathabs = math.abs
local mathrandom = math.random
local mathsin = math.sin
local mathcos = math.cos
local mathatan2 = math.atan2
local mathasin = math.asin
local mathceil = math.ceil
local tableinsert = table.insert
local tableconcat = table.concat
local tablesort = table.sort
local tableclear = table.clear
local ipairs = ipairs
local pairs = pairs
local tostring = tostring
local typeof = typeof
local pcall = pcall
local tick = tick

-- hoisted per-frame constants (avoid CFrame.new allocs in hot loops)
local TOP_OFFSET = vec3(0, 3, 0)
local BOTTOM_OFFSET = vec3(0, -3, 0)

local lp = players.LocalPlayer

-- teammate detection via FustMates attribute (comma-delimited UserIds)
-- MUST be defined early: the player-esp render loop + aiming + silent aim
-- all reference it at runtime.
local function isTeammate(player)
	local mates = lp:GetAttribute("FustMates")
	if not mates or mates == "" then return false end
	mates = tostring(mates):gsub("%s+", "")
	-- pad both ends so the first/last entries match regardless of
	-- whether the attribute already has surrounding commas
	return string.find("," .. mates .. ",", "," .. tostring(player.UserId) .. ",") ~= nil
end

-- executor globals + Xeno fallbacks (kept inside _xeno so main-chunk locals stay low)
local _filtergc, _newcclosure, _hookfunction
do
	local genv = (getgenv and getgenv()) or _G
	local rawFilterGc = filtergc or genv.filtergc
	local rawGetGc    = getgc or genv.getgc
	_newcclosure      = newcclosure or genv.newcclosure or function(fn) return fn end
	_hookfunction     = hookfunction or genv.hookfunction

	-- Safe require: on Xeno v1.3.x, pass `false` as 2nd arg so Xeno.require only
	-- unlocks the target ModuleScript instead of HTTP-unlocking all descendants.
	_xeno.safeRequire = function(mod)
		if typeof(mod) ~= "Instance" or not mod:IsA("ModuleScript") then
			return false, nil
		end
		if _xeno.isXeno then
			return pcall(require, mod, false)
		end
		return pcall(require, mod)
	end

	-- Safe rawset: Xeno's setreadonly(t, false) clones instead of unfreezing `t`,
	-- so bare rawset on a frozen table would throw every Heartbeat.
	_xeno.safeRawset = function(t, k, v)
		if type(t) ~= "table" then return false end
		if table.isfrozen and table.isfrozen(t) then return false end
		return pcall(rawset, t, k, v)
	end

	_xeno.safeTableWrite = function(t, k, v)
		if type(t) ~= "table" then return false end
		if table.isfrozen and table.isfrozen(t) then return false end
		return pcall(function() t[k] = v end)
	end

	-- Fallback table scanner when executor lacks filtergc (Xeno / UNC-lite):
	local cachedDataModules = nil
	local SAFE_MOD_PATTERNS = {
		"item", "gun", "weapon", "bow", "combat", "recoil",
		"sight", "attach", "config", "def", "ammo", "hold", "stat",
	}
	local function getFustDataTables()
		if cachedDataModules then return cachedDataModules end
		local rs = game:GetService("ReplicatedStorage")
		local fust = rs:FindFirstChild("Fust")
		if not fust then return {} end
		cachedDataModules = {}
		for _, child in ipairs(fust:GetDescendants()) do
			if child:IsA("ModuleScript") then
				local lname = child.Name:lower()
				local allow = false
				for _, pat in ipairs(SAFE_MOD_PATTERNS) do
					if lname:find(pat, 1, true) then allow = true; break end
				end
				if allow then
					local ok, res = _xeno.safeRequire(child)
					if ok and type(res) == "table" then
						table.insert(cachedDataModules, res)
					end
				end
			end
		end
		return cachedDataModules
	end

	local function tableHasAllKeys(t, keys)
		for i = 1, #keys do
			if rawget(t, keys[i]) == nil then return false end
		end
		return true
	end

	_filtergc = function(kind, opts, returnOne)
		if type(rawFilterGc) == "function" then
			local ok, res = pcall(rawFilterGc, kind, opts, returnOne)
			if ok and type(res) == "table" and #res > 0 then
				return res
			end
		end
		if kind ~= "table" or type(opts) ~= "table" or type(opts.Keys) ~= "table" then
			return {}
		end
		local keys = opts.Keys
		local out = {}

		if not _xeno.isXeno and type(rawGetGc) == "function" then
			local okGc, list = pcall(rawGetGc, true)
			if okGc and type(list) == "table" then
				for i = 1, #list do
					local v = list[i]
					if type(v) == "table" and tableHasAllKeys(v, keys) then
						out[#out + 1] = v
						if returnOne then return out end
					end
				end
				if #out > 0 then return out end
			end
		end

		local visited = {}
		local function walk(tbl, depth)
			if depth > 6 or visited[tbl] then return end
			visited[tbl] = true
			if tableHasAllKeys(tbl, keys) then
				out[#out + 1] = tbl
				if returnOne then return end
			end
			for _, v in pairs(tbl) do
				if type(v) == "table" then
					walk(v, depth + 1)
					if returnOne and #out > 0 then return end
				end
			end
		end
		for _, rootTbl in ipairs(getFustDataTables()) do
			walk(rootTbl, 0)
			if returnOne and #out > 0 then break end
		end
		return out
	end

	local rawMouseMoveRel = mousemoverel or genv.mousemoverel or (Input and Input.MoveMouse)
	local rawMouse1Click  = mouse1click or genv.mouse1click
	local moveBusy = false
	local clickBusy = false

	_xeno.mouseMoveRel = function(dx, dy)
		if dx == 0 and dy == 0 then return end
		if type(rawMouseMoveRel) == "function" then
			if _xeno.isXeno then
				if moveBusy then return end
				moveBusy = true
				task.spawn(function()
					pcall(rawMouseMoveRel, dx, dy)
					moveBusy = false
				end)
			else
				pcall(rawMouseMoveRel, dx, dy)
			end
		else
			local cam = ws.CurrentCamera
			if cam then
				pcall(function()
					local vp = cam.ViewportSize
					local radPerPx = mathrad(cam.FieldOfView) / mathmax(vp.Y, 1)
					cam.CFrame = cam.CFrame * CFrame.Angles(-dy * radPerPx, -dx * radPerPx, 0)
				end)
			end
		end
	end

	_xeno.mouse1Click = function()
		if type(rawMouse1Click) ~= "function" then return end
		if _xeno.isXeno then
			if clickBusy then return end
			clickBusy = true
			task.spawn(function()
				pcall(rawMouse1Click)
				clickBusy = false
			end)
		else
			pcall(rawMouse1Click)
		end
	end

	_xeno.isDrawing = function(obj)
		local t = type(obj)
		if t == "userdata" then
			return typeof(obj) ~= "Instance"
		elseif t == "table" then
			return rawget(obj, "__type") == "Drawing Object" or type(obj.Remove) == "function"
		end
		return false
	end
end

-- Luraph macro shims (passthrough when unobfuscated, replaced during obfuscation)
local _VLT_NO_VIRT = function(...) return ... end
local _VLT_ENCSTR  = function(...) return ... end
local _VLT_ENCNUM  = function(...) return ... end

local teardown = { drawings = {}, connections = {}, instances = {}, callbacks = {} }

local function drawing(class, props)
	local handle
	if _xeno.isXeno and class == "Triangle" then
		local lA, lB, lC = drawingnew("Line"), drawingnew("Line"), drawingnew("Line")
		local state = {
			PointA = vec2(0, 0), PointB = vec2(0, 0), PointC = vec2(0, 0),
			Thickness = 2, Color = Color3.new(1, 1, 1), Transparency = 1,
			Visible = false, Filled = false, ZIndex = 0,
		}
		lA.Thickness = 2; lB.Thickness = 2; lC.Thickness = 2
		handle = setmetatable({ __type = "Drawing Object" }, {
			__newindex = function(_, k, v)
				state[k] = v
				if k == "PointA" then lA.From = v; lC.To = v
				elseif k == "PointB" then lA.To = v; lB.From = v
				elseif k == "PointC" then lB.To = v; lC.From = v
				elseif k == "Color" or k == "Visible" or k == "Transparency" or k == "Thickness" or k == "ZIndex" then
					lA[k] = v; lB[k] = v; lC[k] = v
				end
			end,
			__index = function(_, k)
				if k == "Remove" or k == "Destroy" then
					return function()
						pcall(function() lA:Remove() end)
						pcall(function() lB:Remove() end)
						pcall(function() lC:Remove() end)
					end
				end
				return state[k]
			end,
		})
	else
		handle = drawingnew(class)
	end
	if props then
		if class == "Text" and props.Center ~= nil then
			handle.Center = props.Center
		end
		for key, value in pairs(props) do
			if not (class == "Text" and key == "Center") then
				handle[key] = value
			end
		end
		if class == "Text" and props.Outline and props.OutlineColor == nil then
			pcall(function() handle.OutlineColor = Color3.new(0, 0, 0) end)
		end
	end
	table.insert(teardown.drawings, handle)
	return handle
end

local function _v_releaseDrawingList(entry)
	local dead = {}
	for _, handle in pairs(entry) do
		if typeof(handle) == "Instance" then
			pcall(function() handle:Destroy() end)
		elseif _xeno.isDrawing(handle) then
			dead[handle] = true
			pcall(function() handle:Remove() end)
		elseif type(handle) == "table" then
			for _, sub in ipairs(handle) do
				if _xeno.isDrawing(sub) then
					dead[sub] = true
					pcall(function() sub:Remove() end)
				end
			end
		end
	end
	local list = teardown.drawings
	local w = 0
	for r = 1, #list do
		local d = list[r]
		if not dead[d] then
			w = w + 1
			list[w] = d
		end
	end
	for r = w + 1, #list do list[r] = nil end
end

local function cham(props)
	local handle = Instance.new("Highlight")
	handle.Parent = coregui
	for key, value in pairs(props or {}) do
		handle[key] = value
	end
	table.insert(teardown.instances, handle)
	return handle
end

local function bind(connection)
	table.insert(teardown.connections, connection)
	return connection
end

local function unload()
	for _, cb in ipairs(teardown.callbacks or {}) do
		pcall(cb)
	end
	for _, connection in ipairs(teardown.connections) do
		pcall(function() connection:Disconnect() end)
	end
	for _, handle in ipairs(teardown.drawings) do
		pcall(function() handle:Remove() end)
	end
	for _, handle in ipairs(teardown.instances) do
		pcall(function() handle:Destroy() end)
	end
	table.clear(teardown.connections)
	table.clear(teardown.drawings)
	table.clear(teardown.instances)
end

library.unload_callback = unload

-- auto-unload any previous execution of THIS script before continuing.
-- unload() above was only ever wired to the UI's own unload button --
-- re-executing the script (exactly what happens every time you reload
-- it to pick up an edit) never called it, so every single past
-- execution's entire set of connections (the full ESP loop, aimbot,
-- gun mods, everything) kept running underneath the new one, forever.
-- That stacks with every re-exec and is a far bigger FPS cost than any
-- one feature -- this makes re-executing always tear down the last
-- copy first, the way it should have worked from the start.
if type(_G.__vaultFustUnload) == "function" then
	pcall(_G.__vaultFustUnload)
end
_G.__vaultFustUnload = unload

-- ==================================================================
-- // shared per-frame state (used by ESP stagger + GetPlayers cache)
-- ==================================================================
local _vaultFrame = 0                   -- monotonic frame counter
local _vaultPlayers = {}                -- cached GetPlayers(), refreshed once per frame
local _vaultPlayersFrame = -1           -- frame at which _vaultPlayers was last set

local function vaultGetPlayers()
	if _vaultPlayersFrame ~= _vaultFrame then
		_vaultPlayers = players:GetPlayers()
		_vaultPlayersFrame = _vaultFrame
	end
	return _vaultPlayers
end

-- bump frame counter every Heartbeat (runs once, before all other Heartbeat listeners)
bind(run.Heartbeat:Connect(function()
	_vaultFrame = _vaultFrame + 1
end))

-- ==================================================================
-- // ESP mega-block (player/npc/world). Its ~35 feature-internal locals
-- are scoped to this do-block so the main chunk stays under the Luau
-- 200 local-register compile limit. Names that later sections (aiming,
-- target info, UI wiring) need are declared above the block and get
-- assigned inside it.
-- ==================================================================
local world, npcEsp, WORLD_CAT, npcsFolder, isNpc
local getPlayerVisible, checkLineOfSight, visCacheMode

do
-- ==================================================================
-- // player esp — rewrite v2: no ghost drawings, no stale state
-- // single source of truth is library.flags
-- ==================================================================

local playerEsp = { pool = {} }
-- forward decl: the CharacterRemoving handler below calls this before
-- the npc esp section (later in this block) defines it
local hideAllNpc

-- shared visibility cache: per-player visibility computed once per frame
-- both chams and target HUD read from this instead of doing separate raycasts
local visCache = {} -- [Player] = { los = bool, exposed = bool }
visCacheMode = "Line of Sight" -- "Line of Sight" or "Exposure" (block-exported)

-- reused raycast params (creating RaycastParams per ray is expensive)
local _v_losParams = RaycastParams.new()
_v_losParams.FilterType = Enum.RaycastFilterType.Exclude
local _v_losFilter = { nil, nil }

checkLineOfSight = function(camera, model)
	local camPos = camera.CFrame.Position
	local targetPart = model:FindFirstChild("HumanoidRootPart")
	if not targetPart then return false end
	_v_losParams.FilterDescendantsInstances = lp.Character and { lp.Character, model } or { model }
	local dir = (targetPart.Position - camPos)
	local visResult = ws:Raycast(camPos, dir, _v_losParams)
	return (visResult == nil)
end

local _v_exposureParams = RaycastParams.new()
_v_exposureParams.FilterType = Enum.RaycastFilterType.Exclude
local _v_exposureFilter = { nil }
local _v_exposureDirs = {
	Vector3.new(80, 0, 0),
	Vector3.new(-80, 0, 0),
	Vector3.new(0, 0, 80),
	Vector3.new(0, 0, -80),
}

local function _v_checkExposure(model)
	local targetHead = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
	if not targetHead then return false end
	_v_exposureFilter[1] = model
	_v_exposureParams.FilterDescendantsInstances = model and { model } or {}
	local origin = targetHead.Position
	local rayLen = 80
	local clearCount = 0
	local upResult = ws:Raycast(origin, Vector3.new(0, rayLen, 0), _v_exposureParams)
	if not upResult then clearCount = clearCount + 1 end
	-- unrolled 4 fixed exposure dirs (ipairs overhead under Luraph)
	if not ws:Raycast(origin, _v_exposureDirs[1], _v_exposureParams) then clearCount = clearCount + 1 end
	if not ws:Raycast(origin, _v_exposureDirs[2], _v_exposureParams) then clearCount = clearCount + 1 end
	if not ws:Raycast(origin, _v_exposureDirs[3], _v_exposureParams) then clearCount = clearCount + 1 end
	if not ws:Raycast(origin, _v_exposureDirs[4], _v_exposureParams) then clearCount = clearCount + 1 end
	local noRoof = (upResult == nil)
	local wallsClear = (clearCount - (noRoof and 1 or 0)) >= 2
	return noRoof and wallsClear
end

-- pooled cache entries: reuse tables instead of allocating per player per frame
local _visCachePool = {}
local _visCachePoolN = 0

getPlayerVisible = function(player, camera, model)
	local cached = visCache[player]
	if cached then return cached end
	-- grab from pool or create
	local entry
	if _visCachePoolN > 0 then
		entry = _visCachePool[_visCachePoolN]
		_visCachePoolN = _visCachePoolN - 1
	else
		entry = { los = false, exposed = false }
	end
	entry.los = checkLineOfSight(camera, model)
	-- skip 5 expensive raycasts when mode is LOS (the default)
	entry.exposed = visCacheMode == "Exposure" and _v_checkExposure(model) or false
	visCache[player] = entry
	return entry
end

-- corner direction table (static): {cornerX, cornerY, dx, dy}
local CORNER_DEFS = {
	{ 0, 0,  1, 0 }, { 0, 0, 0,  1 },
	{ 1, 0, -1, 0 }, { 1, 0, 0,  1 },
	{ 0, 1,  1, 0 }, { 0, 1, 0, -1 },
	{ 1, 1, -1, 0 }, { 1, 1, 0, -1 },
}

local function drawCorners(corners, boxX, boxY, boxWidth, boxHeight, color)
	local len = boxWidth * 0.28
	for i = 1, 8 do
		local def = CORNER_DEFS[i]
		local px = boxX + def[1] * boxWidth
		local py = boxY + def[2] * boxHeight
		local line = corners[i]
		line.From = vec2(px, py)
		line.To = vec2(px + def[3] * len, py + def[4] * len)
		line.Color = color
		line.Visible = true
	end
end

local colorOf = _VLT_NO_VIRT(function(name)
	local value = flags[name]
	if value == nil then return colornew(255, 255, 255) end
	if typeof(value) == "Color3" then return value end
	if type(value) == "table" then
		local c = value.Color
		if typeof(c) == "Color3" then return c end
	end
	return colornew(255, 255, 255)
end)

local function allocatePlayer(player)
	if playerEsp.pool[player] then return end
	local entry = {
		-- box (outline FIRST so it renders behind the colored box)
		boxOutline = drawing("Square", { Thickness = 3, Visible = false }),
		box = drawing("Square", { Thickness = 1, Visible = false }),
		filledbox = drawing("Square", { Filled = true, Transparency = 0.5, Visible = false }),
		corners = {},
		-- gradient healthbar: 4 colored segments + 1 outline
		healthOutline = drawing("Line", { Thickness = 4, Visible = false, Color = colornew(0, 0, 0) }),
		healthGrad = {},
		-- text (Font/Size set once here, not every frame)
		name = drawing("Text", { Size = 13, Font = 2, Center = true, Outline = true, Visible = false }),
		healthText = drawing("Text", { Size = 13, Font = 2, Center = true, Outline = true, Visible = false }),
		infoText = drawing("Text", { Size = 13, Font = 2, Center = true, Outline = true, Visible = false }),
		-- misc
		viewAngle = drawing("Line", { Thickness = 1, Visible = false }),
		staffTag = drawing("Text", { Size = 13, Font = 2, Center = true, Outline = true, Visible = false }),
		cham = cham({ Enabled = false }),
		-- staff watch state
		godStreak = 0,
		godScanAt = 0,
		susText = nil,
		invisStreak = 0,  -- consecutive scans with all parts transparent
		_fontSize = 13,    -- track to avoid redundant Size writes
	}
	for i = 1, 8 do
		tableinsert(entry.corners, drawing("Line", { Thickness = 2, Visible = false }))
	end
	for i = 1, 4 do
		tableinsert(entry.healthGrad, drawing("Line", { Thickness = 2, Visible = false }))
	end
	playerEsp.pool[player] = entry
end

-- gradient colors: bottom (red) to top (green), 4 stops
local GRAD_COLORS = {
	colornew(255, 0, 0),
	colornew(255, 170, 0),
	colornew(170, 255, 0),
	colornew(0, 255, 0),
}

-- constant colors used every frame (avoid re-creating per iteration)
local COLOR_BLACK      = colornew(0, 0, 0)
local COLOR_VIS_FILL   = colornew(0, 255, 0)
local COLOR_VIS_OUT    = colornew(0, 200, 0)
local COLOR_INVIS_FILL = colornew(255, 0, 0)
local COLOR_INVIS_OUT  = colornew(200, 0, 0)
local COLOR_STAFF_TAG  = colornew(255, 40, 40)

-- unconditional hide, but skips when already hidden (19 property writes saved).
-- unrolled loops — ipairs through Luraph VM is expensive per iteration.
local function hidePlayer(entry)
	if entry._hidden then return end
	entry._hidden = true
	entry.name.Visible = false
	entry.boxOutline.Visible = false
	entry.box.Visible = false
	entry.filledbox.Visible = false
	entry.healthOutline.Visible = false
	local hg = entry.healthGrad
	hg[1].Visible = false; hg[2].Visible = false; hg[3].Visible = false; hg[4].Visible = false
	entry.healthText.Visible = false
	entry.infoText.Visible = false
	entry.viewAngle.Visible = false
	entry.staffTag.Visible = false
	local cn = entry.corners
	cn[1].Visible = false; cn[2].Visible = false; cn[3].Visible = false; cn[4].Visible = false
	cn[5].Visible = false; cn[6].Visible = false; cn[7].Visible = false; cn[8].Visible = false
	entry.cham.Enabled = false
end

local function _v_releasePlayer(player)
	local entry = playerEsp.pool[player]
	if not entry then return end
	playerEsp.pool[player] = nil
	_v_releaseDrawingList(entry)
end

local function _v_watchPlayer(player)
	player.CharacterAdded:Connect(function() allocatePlayer(player) end)
	if player.Character then allocatePlayer(player) end
end

for _, p in ipairs(players:GetPlayers()) do
	if p ~= lp then _v_watchPlayer(p) end
end

bind(players.PlayerAdded:Connect(_v_watchPlayer))
bind(players.PlayerRemoving:Connect(_v_releasePlayer))

-- force-hide all ESP when local player dies (prevents stuck healthbars)
bind(lp.CharacterRemoving:Connect(function()
	for _, entry in pairs(playerEsp.pool) do
		hidePlayer(entry)
	end
	if npcEsp then
		for _, entry in pairs(npcEsp.pool) do
			hideAllNpc(entry)
		end
	end
end))

-- player esp render loop
-- stagger strategy: EVEN frames = full render, ODD frames = hide-only pass.
-- the hide-only pass ensures drawings disappear immediately when a character
-- dies/despawns/streams-out, instead of lingering for a frame.
local pStaffFrame = 0
bind(run.RenderStepped:Connect(_VLT_NO_VIRT(function()
	local isRenderFrame = (_vaultFrame % 2 == 0)

	-- recycle visibility cache entries back to pool, then clear
	if isRenderFrame then
		for k, v in pairs(visCache) do
			_visCachePoolN = _visCachePoolN + 1
			_visCachePool[_visCachePoolN] = v
			visCache[k] = nil
		end
	end

	local camera = ws.CurrentCamera
	if not camera then return end

	local char = lp.Character
	local localRoot = char and char:FindFirstChild("HumanoidRootPart")

	-- hoist flag reads once per frame (only on render frames for perf)
	local fEnabled, fTeamCheck, fMaxDist
	local fChams, fChamsVisCheck, fChamsFillTrans, fChamsOutline, fChamsOutlineTrans
	local fFilledBox, fFilledBoxTrans, fBoxes, fBoxType
	local fNames, fDisplayNames, fHealthbar, fHealthText
	local fDistance, fWeapon, fViewAngle, fStaffWatch, fFontSize
	local cChamsFill, cChamsOut, cFilledBox, cBox, cName
	local cHealthText, cDist, cWeapon, cViewAngle

	if isRenderFrame then
		fEnabled     = flags["Enabled"]
		fTeamCheck   = flags["Team_Check"]
		fMaxDist     = flags["Max_Distance"] or 0
		fChams       = flags["Chams"]
		fChamsVisCheck = flags["Chams_Vis_Check"]
		fChamsFillTrans = flags["Chams_Fill_Transparency"] or 0.35
		fChamsOutline   = flags["Chams_Outline"]
		fChamsOutlineTrans = fChamsOutline and (flags["Chams_Outline_Transparency"] or 0) or 1
		fFilledBox      = flags["Filled_Box"]
		fFilledBoxTrans = flags["Filled_Box_Transparency"] or 0.5
		fBoxes       = flags["Boxes"]
		fBoxType     = flags["Box_Type"]
		fNames       = flags["Names"]
		fDisplayNames = flags["Display_Names"]
		fHealthbar   = flags["Healthbar"]
		fHealthText  = flags["Health_Text"]
		fDistance     = flags["Distance"]
		fWeapon      = flags["Weapon"]
		fViewAngle   = flags["View_Angle"]
		fStaffWatch  = flags["Staff_Watch"]
		fFontSize    = flags["Font_Size"] or 13

		cChamsFill   = not fChamsVisCheck and fChams and colorOf("Chams_Fill_Color") or nil
		cChamsOut    = not fChamsVisCheck and fChams and colorOf("Chams_Outline_Color") or nil
		cFilledBox   = fFilledBox and colorOf("Filled_Box_Color") or nil
		cBox         = fBoxes and colorOf("Box_Color") or nil
		cName        = fNames and colorOf("Name_Color") or nil
		cHealthText  = fHealthText and colorOf("Health_Text_Color") or nil
		cDist        = fDistance and colorOf("Distance_Color") or nil
		cWeapon      = fWeapon and colorOf("Weapon_Color") or nil
		cViewAngle   = fViewAngle and colorOf("View_Angle_Color") or nil

		pStaffFrame = pStaffFrame + 1
	else
		-- on hide-only frames, just need enabled + team check for the renderable test
		fEnabled   = flags["Enabled"]
		fTeamCheck = flags["Team_Check"]
		fMaxDist   = flags["Max_Distance"] or 0
	end

	-- height scale (only needed on render frames)
	local vpY, heightScale
	if isRenderFrame then
		vpY = camera.ViewportSize.Y
		heightScale = vpY / (2 * mathtan(mathrad(camera.FieldOfView / 2)))
	end

	local lpTeam = lp.Team

	for _, player in ipairs(vaultGetPlayers()) do
		if player == lp then continue end
		local entry = playerEsp.pool[player]
		if not entry then
			allocatePlayer(player)
			entry = playerEsp.pool[player]
			if not entry then continue end
		end

		-- resolve model + parts fresh each time (no stale cache)
		local model = player.Character
		local humanoid = model and model:FindFirstChildOfClass("Humanoid")
		local hrp = model and model:FindFirstChild("HumanoidRootPart")

		-- renderable check: model alive, HRP present, localRoot present, enabled
		-- NO lastPos fallback — if HRP is nil, hide immediately
		local renderable = false
		local dist = 0
		if model and humanoid and humanoid.Health > 0 and hrp and localRoot and fEnabled
		and not (fTeamCheck and ((lpTeam ~= nil and lpTeam == player.Team) or isTeammate(player)))
		then
			dist = (hrp.Position - localRoot.Position).Magnitude
			renderable = fMaxDist <= 0 or dist <= fMaxDist
		end

		if not renderable then
			-- always hide immediately — runs on EVERY frame
			hidePlayer(entry)
			continue
		end

		-- skip draw on odd frames (stagger), but we already handled hide above
		if not isRenderFrame then continue end

		-- from here: renderable + render frame — do the expensive draw
		-- update font size only when it changes (avoids 4 property writes per player per frame)
		if entry._fontSize ~= fFontSize then
			entry._fontSize = fFontSize
			entry.name.Size = fFontSize
			entry.healthText.Size = fFontSize
			entry.infoText.Size = fFontSize
			entry.staffTag.Size = fFontSize
		end
		local head = model:FindFirstChild("Head")
		local center, onScreen = camera:WorldToViewportPoint(hrp.Position)

		if not onScreen or center.Z < 0 then
			hidePlayer(entry)
			continue
		end
		entry._hidden = false

		local boxHeight = mathmax(6 * heightScale / center.Z * 0.92, 10)
		local boxWidth  = mathfloor(boxHeight * 0.72)
		local boxX = mathfloor(center.X - boxWidth / 2)
		local boxY = mathfloor(center.Y - boxHeight / 2)
		local bottomY = boxY + boxHeight + 1

		-- chams
		if fChams then
			entry.cham.Adornee = model
			if fChamsVisCheck then
				local vis = getPlayerVisible(player, camera, model)
				local isVis = visCacheMode == "Exposure" and vis.exposed or vis.los
				entry.cham.FillColor = isVis and COLOR_VIS_FILL or COLOR_INVIS_FILL
				entry.cham.OutlineColor = isVis and COLOR_VIS_OUT or COLOR_INVIS_OUT
			else
				entry.cham.FillColor = cChamsFill
				entry.cham.OutlineColor = cChamsOut
			end
			entry.cham.FillTransparency = fChamsFillTrans
			entry.cham.OutlineTransparency = fChamsOutlineTrans
			entry.cham.Enabled = true
		else
			entry.cham.Enabled = false
		end

		-- filled box
		if fFilledBox then
			entry.filledbox.Size = vec2(boxWidth - 2, boxHeight - 2)
			entry.filledbox.Position = vec2(boxX + 1, boxY + 1)
			entry.filledbox.Color = cFilledBox
			entry.filledbox.Transparency = fFilledBoxTrans
			entry.filledbox.Visible = true
		else
			entry.filledbox.Visible = false
		end

		-- boxes
		if fBoxes then
			if fBoxType == "Corner" then
				entry.boxOutline.Visible = false
				entry.box.Visible = false
				drawCorners(entry.corners, boxX, boxY, boxWidth, boxHeight, cBox)
			else
				local cn2 = entry.corners
				cn2[1].Visible = false; cn2[2].Visible = false; cn2[3].Visible = false; cn2[4].Visible = false
				cn2[5].Visible = false; cn2[6].Visible = false; cn2[7].Visible = false; cn2[8].Visible = false
				entry.boxOutline.Size = vec2(boxWidth, boxHeight)
				entry.boxOutline.Position = vec2(boxX, boxY)
				entry.boxOutline.Color = COLOR_BLACK
				entry.boxOutline.Visible = true
				entry.box.Size = vec2(boxWidth, boxHeight)
				entry.box.Position = vec2(boxX, boxY)
				entry.box.Color = cBox
				entry.box.Visible = true
			end
		else
			entry.boxOutline.Visible = false
			entry.box.Visible = false
			local cn2 = entry.corners
			cn2[1].Visible = false; cn2[2].Visible = false; cn2[3].Visible = false; cn2[4].Visible = false
			cn2[5].Visible = false; cn2[6].Visible = false; cn2[7].Visible = false; cn2[8].Visible = false
		end

		-- name
		if fNames then
			local nm = entry.name
			nm.Text = fDisplayNames and player.DisplayName or player.Name
			nm.Position = vec2(center.X, boxY - 16)
			nm.Color = cName
			nm.Visible = true
		else
			entry.name.Visible = false
		end

		-- gradient healthbar
		if fHealthbar then
			local ratio = mathclamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
			local barBottom = boxY + boxHeight
			local barTop = boxY
			local barX = boxX - 6
			local fullH = barBottom - barTop
			local filledH = ratio * fullH

			entry.healthOutline.From = vec2(barX, barBottom + 1)
			entry.healthOutline.To = vec2(barX, barTop - 1)
			entry.healthOutline.Visible = true

			local segH = filledH / 4
			for i = 1, 4 do
				local seg = entry.healthGrad[i]
				local segBottom = barBottom - (i - 1) * segH
				local segTop = barBottom - i * segH
				if segTop < barBottom - filledH then
					segTop = barBottom - filledH
				end
				if segBottom <= barBottom - filledH + 0.5 then
					seg.Visible = false
				else
					seg.From = vec2(barX, segBottom)
					seg.To = vec2(barX, segTop)
					seg.Color = GRAD_COLORS[i]
					seg.Visible = true
				end
			end
		else
			entry.healthOutline.Visible = false
			local hg2 = entry.healthGrad
			hg2[1].Visible = false; hg2[2].Visible = false; hg2[3].Visible = false; hg2[4].Visible = false
		end

		-- health text
		if fHealthText then
			local ht = entry.healthText
			local pct = mathfloor((humanoid.Health / humanoid.MaxHealth) * 100 + 0.5)
			if pct ~= entry._lastHpPct then
				entry._lastHpPct = pct
				ht.Text = pct .. "%"
			end
			ht.Position = vec2(boxX - 24, boxY)
			ht.Color = cHealthText
			ht.Visible = true
		else
			entry.healthText.Visible = false
		end

		-- info text (distance + weapon combined)
		local infoStr = nil
		local flooredDist = fDistance and mathfloor(dist) or -1
		local toolName
		if fWeapon then
			-- cached: a full child scan per player per frame is wasteful; weapons
			-- change rarely, so refresh at most every 15 frames
			if entry._toolName == nil or _vaultFrame - (entry._toolAt or 0) >= 15 then
				local tool = model:FindFirstChildOfClass("Tool")
				entry._toolName = tool and tool.Name or "Fists"
				entry._toolAt = _vaultFrame
			end
			toolName = entry._toolName
		end
		if flooredDist ~= entry._lastInfoDist or toolName ~= entry._lastInfoTool then
			entry._lastInfoDist = flooredDist
			entry._lastInfoTool = toolName
			if fDistance and fWeapon then
				infoStr = "[" .. flooredDist .. "m]\n" .. toolName
			elseif fDistance then
				infoStr = "[" .. flooredDist .. "m]"
			elseif fWeapon then
				infoStr = toolName
			end
			entry._lastInfoStr = infoStr
		else
			infoStr = entry._lastInfoStr
		end
		if infoStr then
			local it = entry.infoText
			it.Text = infoStr
			it.Position = vec2(center.X, bottomY)
			it.Color = fDistance and cDist or cWeapon
			it.Visible = true
		else
			entry.infoText.Visible = false
		end

		-- view angle (only feature consuming Head — skip when absent)
		if fViewAngle and head then
			entry.viewAngle.From = vec2(center.X, center.Y)
			local headCF = head.CFrame
			local lookWorld = headCF.Position + headCF.LookVector * 10
			local lookPt = camera:WorldToViewportPoint(lookWorld)
			entry.viewAngle.To = vec2(lookPt.X, lookPt.Y)
			entry.viewAngle.Color = cViewAngle
			entry.viewAngle.Visible = true
		else
			entry.viewAngle.Visible = false
		end

		-- staff watch
		if fStaffWatch then
			local suspect, reason = false, nil

			-- invis check: require 3 consecutive scans of all-transparent
			-- to avoid false positives from streaming-in characters
			if pStaffFrame % 30 == 0 then
				local visParts, invisParts = 0, 0
				for _, d in ipairs(model:GetChildren()) do
					if d:IsA("BasePart") then
						visParts = visParts + 1
						if d.Transparency >= 0.99 then invisParts = invisParts + 1 end
					end
				end
				if visParts >= 5 and invisParts == visParts then
					entry.invisStreak = (entry.invisStreak or 0) + 1
				else
					entry.invisStreak = 0
				end
			end
			if (entry.invisStreak or 0) >= 3 then suspect, reason = true, "INVIS" end

			if not suspect then
				local health = humanoid.Health
				local maxHealth = humanoid.MaxHealth
				if health > maxHealth + 0.5 then
					suspect, reason = true, "HP>MAX"
				else
					local hitBy = player:GetAttribute("LastHitById")
					local hitAt = player:GetAttribute("LastHitAt")
					local recentlyHit = type(hitBy) == "number" and hitBy ~= 0
						and type(hitAt) == "number" and hitAt > 0
						and (os.time() - hitAt) < 4
					if recentlyHit and health >= maxHealth - 0.01 then
						local now = os.clock()
						if now - entry.godScanAt >= 0.4 then
							entry.godStreak = entry.godStreak + 1
							entry.godScanAt = now
						end
						if entry.godStreak >= 3 then suspect, reason = true, "GOD" end
					else
						entry.godStreak = 0
					end
				end
			end

			if suspect and entry.susText ~= reason then
				entry.susText = reason
				print("[Staff Watch] " .. player.Name .. " flagged: " .. reason)
			end

			if suspect then
				entry.staffTag.Text = "ADMIN? [" .. reason .. "]"
				entry.staffTag.Position = vec2(center.X, boxY - 30)
				entry.staffTag.Color = COLOR_STAFF_TAG
				entry.staffTag.Size = fFontSize
				entry.staffTag.Visible = true
			else
				entry.susText = nil
				entry.staffTag.Visible = false
			end
		else
			entry.staffTag.Visible = false
		end
	end
end)))


-- ==================================================================
-- // npc esp — full feature set (boxes, healthbar, distance, name,
-- //           weapon, view angle, chams) for Guard / Soldier
-- // rewrite v2: same stagger fix as player esp
-- ==================================================================

npcEsp = {
	enabled = false,
	pool = {},    -- [Model] = entry
	fontsize = 13,
	maxdist = 0,
}

local NPC_NAMES = { Guard = true, Soldier = true }

-- scavengers are NPC models (bow units, Gas Station / Supermarket POIs)
-- flagged by attribute, not by name — accept either shape
isNpc = function(model)
	return NPC_NAMES[model.Name] or model:GetAttribute("Scavenger") == true
end

local function _v_allocateNpc(model)
	if npcEsp.pool[model] then return end
	local entry = {
		boxOutline = drawing("Square", { Thickness = 3, Visible = false }),
		box = drawing("Square", { Thickness = 1, Visible = false }),
		filledbox = drawing("Square", { Filled = true, Transparency = 0.5, Visible = false }),
		corners = {},
		healthOutline = drawing("Line", { Thickness = 4, Visible = false, Color = colornew(0, 0, 0) }),
		healthGrad = {},
		name = drawing("Text", { Font = 2, Size = 13, Center = true, Outline = true, Visible = false }),
		healthText = drawing("Text", { Font = 2, Size = 13, Center = true, Outline = true, Visible = false }),
		infoText = drawing("Text", { Font = 2, Size = 13, Center = true, Outline = true, Visible = false }),
		_fontSize = 13,
		viewAngle = drawing("Line", { Thickness = 1, Visible = false }),
		cham = cham({ Enabled = false }),
	}
	for i = 1, 8 do
		tableinsert(entry.corners, drawing("Line", { Thickness = 2, Visible = false }))
	end
	for i = 1, 4 do
		tableinsert(entry.healthGrad, drawing("Line", { Thickness = 2, Visible = false }))
	end
	npcEsp.pool[model] = entry
end

-- unconditional hide, but skips when already hidden
hideAllNpc = function(entry)
	if entry._hidden then return end
	entry._hidden = true
	entry.name.Visible = false
	entry.boxOutline.Visible = false
	entry.box.Visible = false
	entry.filledbox.Visible = false
	entry.healthOutline.Visible = false
	local hg = entry.healthGrad
	hg[1].Visible = false; hg[2].Visible = false; hg[3].Visible = false; hg[4].Visible = false
	entry.healthText.Visible = false
	entry.infoText.Visible = false
	entry.viewAngle.Visible = false
	local cn = entry.corners
	cn[1].Visible = false; cn[2].Visible = false; cn[3].Visible = false; cn[4].Visible = false
	cn[5].Visible = false; cn[6].Visible = false; cn[7].Visible = false; cn[8].Visible = false
	entry.cham.Enabled = false
end

local function _v_releaseNpc(model)
	local entry = npcEsp.pool[model]
	if not entry then return end
	npcEsp.pool[model] = nil
	_v_releaseDrawingList(entry)
end

-- attach existing + watch for spawns
npcsFolder = ws:FindFirstChild("Npcs")
if npcsFolder then
	for _, child in ipairs(npcsFolder:GetChildren()) do
		if isNpc(child) then _v_allocateNpc(child) end
	end
	bind(npcsFolder.ChildAdded:Connect(function(child)
		if isNpc(child) then _v_allocateNpc(child) end
	end))
	bind(npcsFolder.ChildRemoved:Connect(function(child)
		_v_releaseNpc(child)
	end))
end

local _v_npcColorOf = _VLT_NO_VIRT(function(name)
	local value = flags[name]
	if value == nil then return colornew(255, 255, 255) end
	if typeof(value) == "Color3" then return value end
	if type(value) == "table" then
		local c = value.Color
		if typeof(c) == "Color3" then return c end
	end
	return colornew(255, 255, 255)
end)

-- npc esp render loop
-- stagger: ODD frames = full render, EVEN frames = hide-only pass
bind(run.RenderStepped:Connect(_VLT_NO_VIRT(function()
	local isRenderFrame = (_vaultFrame % 2 == 1)

	if not npcEsp.enabled then
		-- always hide when disabled, regardless of frame
		for _, entry in pairs(npcEsp.pool) do hideAllNpc(entry) end
		return
	end

	local camera = ws.CurrentCamera
	if not camera then return end
	local char = lp.Character
	local localRoot = char and char:FindFirstChild("HumanoidRootPart")
	if not localRoot then
		for _, entry in pairs(npcEsp.pool) do hideAllNpc(entry) end
		return
	end

	-- hoist NPC flags + colors (only on render frames)
	local maxdist, fontSize
	local fNpcChams, fNpcFilledBox, fNpcFilledBoxTrans
	local fNpcBoxes, fNpcBoxType, fNpcNames
	local fNpcHealthbar, fNpcHealthText, fNpcDist, fNpcWeapon, fNpcViewAngle
	local fNpcChamsOutline, fNpcChamsFillTrans, fNpcChamsOutlineTrans
	local cNpcChamsFill, cNpcChamsOut, cNpcFilledBox, cNpcBox
	local cNpcName, cNpcHealthText, cNpcDist, cNpcWeapon, cNpcViewAngle

	if isRenderFrame then
		maxdist = flags["Npc_Max_Distance"] or 0
		fontSize = flags["Npc_Font_Size"] or 13
		fNpcChams       = flags["Npc_Chams"]
		fNpcFilledBox   = flags["Npc_Filled_Box"]
		fNpcFilledBoxTrans = flags["Npc_Filled_Box_Transparency"] or 0.5
		fNpcBoxes       = flags["Npc_Boxes"]
		fNpcBoxType     = flags["Npc_Box_Type"]
		fNpcNames       = flags["Npc_Names"]
		fNpcHealthbar   = flags["Npc_Healthbar"]
		fNpcHealthText  = flags["Npc_Health_Text"]
		fNpcDist        = flags["Npc_Distance"]
		fNpcWeapon      = flags["Npc_Weapon"]
		fNpcViewAngle   = flags["Npc_View_Angle"]
		fNpcChamsOutline = flags["Npc_Chams_Outline"]
		fNpcChamsFillTrans = flags["Npc_Chams_Fill_Transparency"] or 0.35
		fNpcChamsOutlineTrans = fNpcChamsOutline and (flags["Npc_Chams_Outline_Transparency"] or 0) or 1

		cNpcChamsFill   = fNpcChams and _v_npcColorOf("Npc_Chams_Fill_Color") or nil
		cNpcChamsOut    = fNpcChams and _v_npcColorOf("Npc_Chams_Outline_Color") or nil
		cNpcFilledBox   = fNpcFilledBox and _v_npcColorOf("Npc_Filled_Box_Color") or nil
		cNpcBox         = fNpcBoxes and _v_npcColorOf("Npc_Box_Color") or nil
		cNpcName        = fNpcNames and _v_npcColorOf("Npc_Name_Color") or nil
		cNpcHealthText  = fNpcHealthText and _v_npcColorOf("Npc_Health_Text_Color") or nil
		cNpcDist        = fNpcDist and _v_npcColorOf("Npc_Distance_Color") or nil
		cNpcWeapon      = fNpcWeapon and _v_npcColorOf("Npc_Weapon_Color") or nil
		cNpcViewAngle   = fNpcViewAngle and _v_npcColorOf("Npc_View_Angle_Color") or nil
	else
		maxdist = flags["Npc_Max_Distance"] or 0
	end

	local vpY, heightScale
	if isRenderFrame then
		vpY = camera.ViewportSize.Y
		heightScale = vpY / (2 * mathtan(mathrad(camera.FieldOfView / 2)))
	end

	for model, entry in pairs(npcEsp.pool) do
		-- resolve parts fresh each time
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		local hrp = model:FindFirstChild("HumanoidRootPart")

		local renderable = false
		local dist = 0
		if humanoid and humanoid.Health > 0 and hrp and model.Parent then
			dist = (hrp.Position - localRoot.Position).Magnitude
			renderable = maxdist <= 0 or dist <= maxdist
		end

		if not renderable then
			hideAllNpc(entry)
			continue
		end

		if not isRenderFrame then continue end

		-- from here: renderable + render frame
		-- update font size only when it changes (avoids 3 property writes per NPC per frame)
		if entry._fontSize ~= fontSize then
			entry._fontSize = fontSize
			entry.name.Size = fontSize
			entry.healthText.Size = fontSize
			entry.infoText.Size = fontSize
		end
		local head = model:FindFirstChild("Head")
		local center, onScreen = camera:WorldToViewportPoint(hrp.Position)

		if not onScreen or center.Z < 0 then
			hideAllNpc(entry)
			continue
		end
		entry._hidden = false

		local boxHeight = mathmax(6 * heightScale / center.Z * 0.92, 10)
		local boxWidth  = mathfloor(boxHeight * 0.72)
		local boxX = mathfloor(center.X - boxWidth / 2)
		local boxY = mathfloor(center.Y - boxHeight / 2)
		local bottomY = boxY + boxHeight + 1

		-- chams
		if fNpcChams then
			entry.cham.Adornee = model
			entry.cham.FillColor = cNpcChamsFill
			entry.cham.FillTransparency = fNpcChamsFillTrans
			entry.cham.OutlineColor = cNpcChamsOut
			entry.cham.OutlineTransparency = fNpcChamsOutlineTrans
			entry.cham.Enabled = true
		else
			entry.cham.Enabled = false
		end

		-- filled box
		if fNpcFilledBox then
			entry.filledbox.Size = vec2(boxWidth - 2, boxHeight - 2)
			entry.filledbox.Position = vec2(boxX + 1, boxY + 1)
			entry.filledbox.Color = cNpcFilledBox
			entry.filledbox.Transparency = fNpcFilledBoxTrans
			entry.filledbox.Visible = true
		else
			entry.filledbox.Visible = false
		end

		-- boxes
		if fNpcBoxes then
			if fNpcBoxType == "Corner" then
				entry.boxOutline.Visible = false
				entry.box.Visible = false
				drawCorners(entry.corners, boxX, boxY, boxWidth, boxHeight, cNpcBox)
			else
				local cn2 = entry.corners
				cn2[1].Visible = false; cn2[2].Visible = false; cn2[3].Visible = false; cn2[4].Visible = false
				cn2[5].Visible = false; cn2[6].Visible = false; cn2[7].Visible = false; cn2[8].Visible = false
				entry.boxOutline.Size = vec2(boxWidth, boxHeight)
				entry.boxOutline.Position = vec2(boxX, boxY)
				entry.boxOutline.Color = COLOR_BLACK
				entry.boxOutline.Visible = true
				entry.box.Size = vec2(boxWidth, boxHeight)
				entry.box.Position = vec2(boxX, boxY)
				entry.box.Color = cNpcBox
				entry.box.Visible = true
			end
		else
			entry.boxOutline.Visible = false
			entry.box.Visible = false
			local cn2 = entry.corners
			cn2[1].Visible = false; cn2[2].Visible = false; cn2[3].Visible = false; cn2[4].Visible = false
			cn2[5].Visible = false; cn2[6].Visible = false; cn2[7].Visible = false; cn2[8].Visible = false
		end

		-- name
		if fNpcNames then
			entry.name.Text = model.Name
			entry.name.Position = vec2(center.X, boxY - 16)
			entry.name.Color = cNpcName
			entry.name.Visible = true
		else
			entry.name.Visible = false
		end

		-- gradient healthbar
		if fNpcHealthbar then
			local ratio = mathclamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
			local barBottom = boxY + boxHeight
			local barTop = boxY
			local barX = boxX - 6
			local fullH = barBottom - barTop
			local filledH = ratio * fullH

			entry.healthOutline.From = vec2(barX, barBottom + 1)
			entry.healthOutline.To = vec2(barX, barTop - 1)
			entry.healthOutline.Visible = true

			local segH = filledH / 4
			for i = 1, 4 do
				local seg = entry.healthGrad[i]
				local segBottom = barBottom - (i - 1) * segH
				local segTop = barBottom - i * segH
				if segTop < barBottom - filledH then segTop = barBottom - filledH end
				if segBottom <= barBottom - filledH + 0.5 then
					seg.Visible = false
				else
					seg.From = vec2(barX, segBottom)
					seg.To = vec2(barX, segTop)
					seg.Color = GRAD_COLORS[i]
					seg.Visible = true
				end
			end
		else
			entry.healthOutline.Visible = false
			local hg2 = entry.healthGrad
			hg2[1].Visible = false; hg2[2].Visible = false; hg2[3].Visible = false; hg2[4].Visible = false
		end

		-- health text
		if fNpcHealthText then
			local pct = mathfloor((humanoid.Health / humanoid.MaxHealth) * 100 + 0.5)
			if pct ~= entry._lastHpPct then
				entry._lastHpPct = pct
				entry.healthText.Text = pct .. "%"
			end
			entry.healthText.Position = vec2(boxX - 24, boxY)
			entry.healthText.Color = cNpcHealthText
			entry.healthText.Visible = true
		else
			entry.healthText.Visible = false
		end

		-- info text (distance + weapon)
		local npcInfoStr = nil
		if fNpcDist or fNpcWeapon then
			-- cached weapon scan (every 15 frames) — NPCs rarely swap tools
			if entry._toolName == nil or _vaultFrame - (entry._toolAt or 0) >= 15 then
				local tool = model:FindFirstChildOfClass("Tool")
				entry._toolName = tool and tool.Name or "Unarmed"
				entry._toolAt = _vaultFrame
			end
			local labelDist = fNpcDist and ("[" .. mathfloor(dist) .. "m]") or nil
			if fNpcDist and fNpcWeapon then
				npcInfoStr = labelDist .. "\n" .. entry._toolName
			elseif labelDist then
				npcInfoStr = labelDist
			elseif fNpcWeapon then
				npcInfoStr = entry._toolName
			end
		end
		if npcInfoStr then
			entry.infoText.Text = npcInfoStr
			entry.infoText.Position = vec2(center.X, bottomY)
			entry.infoText.Color = fNpcDist and cNpcDist or cNpcWeapon
			entry.infoText.Visible = true
		else
			entry.infoText.Visible = false
		end

		-- view angle
		if fNpcViewAngle and head then
			entry.viewAngle.From = vec2(center.X, center.Y)
			local headCF = head.CFrame
			local lookWorld = headCF.Position + headCF.LookVector * 10
			local lookPt = camera:WorldToViewportPoint(lookWorld)
			entry.viewAngle.To = vec2(lookPt.X, lookPt.Y)
			entry.viewAngle.Color = cNpcViewAngle
			entry.viewAngle.Visible = true
		else
			entry.viewAngle.Visible = false
		end
	end
end)))


-- ==================================================================
-- // world esp — unified dot + text + distance for ALL world entities
-- //  Resources, Loot, Animals, Sleepers, Vehicles, WorldItems,
-- //  Deployables, Airdrops, Patrol Helicopter
-- //  Each category has its own max distance slider.
-- ==================================================================

WORLD_CAT = {
	-- static = position never changes → cached once at attach (no per-pass
	-- Position reads, which are expensive under obfuscation)
	-- resources — nodes
	trees    = { label = "Tree",     color = colornew(90, 230, 120),   maxdist = 500, static = true },
	stone    = { label = "Stone",    color = colornew(210, 210, 210),  maxdist = 500, static = true },
	metal    = { label = "Metal",    color = colornew(200, 150, 80),   maxdist = 500, static = true },
	sulfur   = { label = "Sulfur",   color = colornew(250, 210, 90),   maxdist = 500, static = true },
	-- resources — pickups
	hemp     = { label = "Hemp",     color = colornew(120, 220, 100),  maxdist = 300, static = true },
	food     = { label = "Food",     color = colornew(240, 90, 90),    maxdist = 300, static = true },
	mushroom = { label = "Mushroom", color = colornew(230, 120, 190),  maxdist = 300, static = true },
	woodpile = { label = "Wood",     color = colornew(160, 110, 70),   maxdist = 300, static = true },
	-- loot
	loot_barrel    = { label = "Barrel",       color = colornew(255, 190, 60),  maxdist = 500, static = true },
	loot_crate     = { label = "Crate",        color = colornew(255, 170, 40),  maxdist = 500, static = true },
	military_crate = { label = "Military",     color = colornew(120, 200, 255), maxdist = 500, static = true },
	elite_crate    = { label = "Elite",        color = colornew(255, 90, 255),  maxdist = 500, static = true },
	-- animals
	bear  = { label = "Bear",  color = colornew(200, 80, 50),   maxdist = 500 },
	boar  = { label = "Boar",  color = colornew(180, 140, 90),  maxdist = 500 },
	deer  = { label = "Deer",  color = colornew(170, 220, 130), maxdist = 500 },
	-- sleepers
	sleeper = { label = "Sleeper", color = colornew(255, 130, 130), maxdist = 500 },
	-- vehicles
	atv        = { label = "ATV",        color = colornew(100, 220, 255), maxdist = 1000 },
	minicopter = { label = "Minicopter", color = colornew(80, 200, 240),  maxdist = 1000 },
	-- world items
	world_item = { label = "Item", color = colornew(220, 220, 100), maxdist = 300 },
	-- deployables (hostile) — static once placed
	auto_turret  = { label = "Auto Turret",  color = colornew(255, 60, 60), maxdist = 500, static = true },
	shotgun_trap = { label = "Shotgun Trap", color = colornew(255, 80, 60), maxdist = 500, static = true },
	landmine     = { label = "Landmine",     color = colornew(255, 50, 50), maxdist = 500, static = true },
	-- deployables (utility) — static once placed
	tool_cupboard = { label = "TC",        color = colornew(100, 255, 100), maxdist = 500, static = true },
	large_box     = { label = "Large Box", color = colornew(180, 160, 130), maxdist = 300, static = true },
	wooden_box    = { label = "Small Box", color = colornew(160, 140, 110), maxdist = 300, static = true },
	-- backpacks (dropped on death)
	backpack       = { label = "Backpack",       color = colornew(255, 160, 50),  maxdist = 500 },
	backpack_small = { label = "Small Backpack", color = colornew(230, 150, 60),  maxdist = 500 },
	backpack_large = { label = "Large Backpack", color = colornew(255, 180, 40),  maxdist = 500 },
	-- events
	airdrop     = { label = "Airdrop",     color = colornew(255, 220, 50),  maxdist = 3000 },
	patrol_heli = { label = "Patrol Heli", color = colornew(255, 100, 100), maxdist = 3000 },
}

-- resource name → category key
local resourceNameMap = {
	Tree = "trees", Driftwood = "trees",
	StoneNode = "stone", StonePile = "stone",
	MetalNode = "metal", MetalOrePile = "metal",
	SulfurNode = "sulfur", SulfurOrePile = "sulfur",
	Hemp = "hemp",
	ApplePile = "food", BerryBush = "food", CarrotPlant = "food",
	Corn = "food", PotatoPlant = "food", Pumpkin = "food",
	Mushroom = "mushroom",
	WoodPile = "woodpile", Cactus = "woodpile",
}

local worldNameMap = {
	-- loot
	LootBarrel    = "loot_barrel",
	LootCrate     = "loot_crate",
	MilitaryCrate = "military_crate",
	EliteCrate    = "elite_crate",
	-- animals
	Bear  = "bear",
	Boar  = "boar",
	Deer  = "deer",
	-- world items
	Item  = "world_item",
	-- backpacks (dropped on death)
	Backpack      = "backpack",
	BackpackSmall = "backpack_small",
	BackpackLarge = "backpack_large",
	-- deployables
	AutoTurret   = "auto_turret",
	ShotgunTrap  = "shotgun_trap",
	Landmine     = "landmine",
	ToolCupboard = "tool_cupboard",
	LargeBox     = "large_box",
	WoodenBox    = "wooden_box",
}

world = {
	enabled = false,
	fontsize = 12,
	maxlabels = 300,
	labels = {},
	dots = {},
	toggles = {},
}

-- init toggles OFF by default (user picks categories in the UI)
for key in pairs(WORLD_CAT) do
	world.toggles[key] = false
end

-- per-category anchor arrays: disabled categories = zero iteration cost
local worldBuckets = {} -- [categoryKey] = { entries... }
for key in pairs(WORLD_CAT) do
	worldBuckets[key] = {}
end


-- build RBX_ReimportId → model name lookup for world items
local _v_reimportIdToName = {}
do
	local modelsFolder = game:GetService("ReplicatedStorage"):FindFirstChild("Fust")
	modelsFolder = modelsFolder and modelsFolder:FindFirstChild("Models")
	if modelsFolder then
		for _, model in ipairs(modelsFolder:GetChildren()) do
			local rid = model:GetAttribute("RBX_ReimportId")
			if rid then
				_v_reimportIdToName[rid] = model.Name
			end
		end
	end
end

-- swap-remove: O(1) removal by swapping with last element
local _v_swapRemove = _VLT_NO_VIRT(function(arr, index)
	local n = #arr
	if index < n then
		arr[index] = arr[n]
	end
	arr[n] = nil
end)

local function _v_attachWorld(instance, key, resolvedName)
	local part = instance:IsA("BasePart") and instance
		or instance:FindFirstChild("HumanoidRootPart")
		or instance:FindFirstChildWhichIsA("BasePart", true)
	if part then
		local bucket = worldBuckets[key]
		if bucket then
			local cat = WORLD_CAT[key]
			local e = { part = part, key = key, instance = instance, resolvedName = resolvedName }
			-- static categories: cache world position once (never moves)
			if cat and cat.static then
				local p = part.Position
				e.sx, e.sy, e.sz = p.X, p.Y, p.Z
			end
			bucket[#bucket + 1] = e
		end
	end
end

local function _v_attachWorldChild(instance)
	local key = worldNameMap[instance.Name]
	if key then _v_attachWorld(instance, key) end
end

local function _v_attachWorldItem(instance)
	if instance.Name ~= "Item" then return end
	local rid = instance:GetAttribute("RBX_ReimportId")
	local resolved = rid and _v_reimportIdToName[rid] or nil
	-- camelCase/PascalCase → spaced: "StonePickaxe" → "Stone Pickaxe"
	if resolved then
		resolved = resolved:gsub("(%l)(%u)", "%1 %2")
	end
	_v_attachWorld(instance, "world_item", resolved)
end

-- sleepers have pattern Sleeper_*
local function _v_attachSleeper(instance)
	if instance.Name:sub(1, 8) == "Sleeper_" then
		_v_attachWorld(instance, "sleeper")
	end
end

-- remove dead entries from a specific bucket (swap-remove, backward scan)
local function _v_cleanBucket(bucket)
	for i = #bucket, 1, -1 do
		if not bucket[i].part.Parent then
			_v_swapRemove(bucket, i)
		end
	end
end

-- on ChildRemoved: only clean buckets that could contain children of that folder
-- maps folder name → list of category keys it can contain
local _v_folderToBucketKeys = {
	Loot        = { "loot_barrel", "loot_crate", "military_crate", "elite_crate" },
	Animals     = { "bear", "boar", "deer" },
	Sleepers    = { "sleeper" },
	WorldItems  = { "world_item" },
	FustAtvs    = { "atv" },
	FustMinicopters = { "minicopter" },
	Deployables = { "auto_turret", "shotgun_trap", "landmine", "tool_cupboard", "large_box", "wooden_box" },
	Airdrops    = { "airdrop" },
	FustPatrolHeli = { "patrol_heli" },
	Nodes       = { "trees", "stone", "metal", "sulfur" },
	Pickups     = { "hemp", "food", "mushroom", "woodpile" },
	MapDecor    = { "trees", "woodpile" }, -- Map/Decor resources
}

-- setup watchers for each workspace folder
local worldFolders = {
	{ name = "Loot",             handler = _v_attachWorldChild },
	{ name = "Npcs",             handler = nil }, -- npcs handled by npc esp above
	{ name = "Animals",          handler = function(inst)
		local key = worldNameMap[inst.Name]
		if key then _v_attachWorld(inst, key) end
	end },
	{ name = "Sleepers",         handler = _v_attachSleeper },
	{ name = "WorldItems",       handler = _v_attachWorldItem },
	{ name = "FustAtvs",         handler = function(inst) _v_attachWorld(inst, "atv") end },
	{ name = "FustMinicopters",  handler = function(inst) _v_attachWorld(inst, "minicopter") end },
	{ name = "Deployables",      handler = _v_attachWorldChild },
	{ name = "Airdrops",         handler = function(inst) _v_attachWorld(inst, "airdrop") end },
	{ name = "FustPatrolHeli",   handler = function(inst) _v_attachWorld(inst, "patrol_heli") end },
}

for _, folderDef in ipairs(worldFolders) do
	if folderDef.handler then
		local root = ws:FindFirstChild(folderDef.name)
		if root then
			for _, existing in ipairs(root:GetChildren()) do
				folderDef.handler(existing)
			end
			bind(root.ChildAdded:Connect(folderDef.handler))
			local bucketKeys = _v_folderToBucketKeys[folderDef.name]
			bind(root.ChildRemoved:Connect(function()
				if bucketKeys then
					for _, bk in ipairs(bucketKeys) do
						_v_cleanBucket(worldBuckets[bk])
					end
				end
			end))
		end
	end
end

-- resource attachment (nodes/pickups → worldAnchors → now per-category buckets)
local function _v_attachResource(instance)
	local key = resourceNameMap[instance.Name]
	if not key then return end
	local part = instance:IsA("BasePart") and instance or instance:FindFirstChildWhichIsA("BasePart", true)
	if part then
		local bucket = worldBuckets[key]
		if bucket then
			bucket[#bucket + 1] = { part = part, key = key, instance = instance }
		end
	end
end

for _, folderName in ipairs({ "Nodes", "Pickups", "Map" }) do
	local root = ws:FindFirstChild(folderName)
	local cleanKey = folderName
	if folderName == "Map" then
		root = root and root:FindFirstChild("Decor")
		cleanKey = "MapDecor"
	end
	if root then
		for _, existing in ipairs(root:GetChildren()) do
			_v_attachResource(existing)
		end
		bind(root.ChildAdded:Connect(_v_attachResource))
		local bucketKeys = _v_folderToBucketKeys[cleanKey]
		bind(root.ChildRemoved:Connect(function()
			if bucketKeys then
				for _, bk in ipairs(bucketKeys) do
					_v_cleanBucket(worldBuckets[bk])
				end
			end
		end))
	end
end

local function _v_worldLabelSlot(index)
	local label = world.labels[index]
	if not label then
		label = drawing("Text", { Size = world.fontsize, Center = true, Outline = true, Font = 2, Visible = false })
		world.labels[index] = label
	end
	return label
end

local function _v_worldDotSlot(index)
	local dot = world.dots[index]
	if not dot then
		dot = drawing("Circle", { Radius = 3, Filled = true, Thickness = 1, Visible = false })
		world.dots[index] = dot
	end
	return dot
end

-- world esp render loop (optimized: per-category iteration, static throttle,
-- no Vector3 alloc for distance, swap-remove cleanup)
-- runs every 3rd frame — world items are static/slow-moving so this is fine
bind(run.RenderStepped:Connect(_VLT_NO_VIRT(function()
	if _vaultFrame % 3 ~= 0 then return end -- stagger: every 3rd frame
	local camera = ws.CurrentCamera
	if not camera then return end

	local char = lp.Character
	local localRoot = char and char:FindFirstChild("HumanoidRootPart")
	local active = world.enabled and localRoot ~= nil
	if not active then
		for _, label in ipairs(world.labels) do label.Visible = false end
		for _, dot in ipairs(world.dots) do dot.Visible = false end
		world._used = 0
		return
	end

	local camCF = camera.CFrame
	local camPos = camCF.Position
	local camLook = camCF.LookVector
	local cpX, cpY, cpZ = camPos.X, camPos.Y, camPos.Z
	local clX, clY, clZ = camLook.X, camLook.Y, camLook.Z
	local maxLabels = world.maxlabels
	local fontSize = world.fontsize
	local used = 0

	for catKey, bucket in pairs(worldBuckets) do
		if used >= maxLabels then break end
		-- skip disabled categories entirely (zero cost)
		if not world.toggles[catKey] then continue end

		local cat = WORLD_CAT[catKey]
		if not cat then continue end

		local catMaxDist = cat.maxdist or 0
		local catMaxDistSq = catMaxDist > 0 and catMaxDist * catMaxDist or 0
		local catColor = cat.color
		local catLabel = cat.label

		for i = 1, #bucket do
			if used >= maxLabels then break end
			local entry = bucket[i]
			local part = entry.part
			if not part.Parent then continue end

			-- inline distance-squared: no Vector3 alloc from subtraction
			-- static categories use the position cached at attach time
			local dx, dy, dz
			if entry.sx then
				dx, dy, dz = entry.sx - cpX, entry.sy - cpY, entry.sz - cpZ
			else
				local pos = part.Position
				dx, dy, dz = pos.X - cpX, pos.Y - cpY, pos.Z - cpZ
			end
			local distanceSq = dx * dx + dy * dy + dz * dz

			if catMaxDistSq > 0 and distanceSq > catMaxDistSq then continue end

			-- dot product cull: behind camera plane
			if dx * clX + dy * clY + dz * clZ <= 0 then continue end

			local point, onScreen = camera:WorldToViewportPoint(part.Position)
			if not onScreen or point.Z < 0 then continue end

			used = used + 1
			local label = _v_worldLabelSlot(used)
			local displayName = entry.resolvedName or catLabel

			-- distance text cache: rewrite only when the floored distance changes
			local di = mathfloor(mathsqrt(distanceSq))
			if entry.dcache ~= di or not entry.dtext then
				entry.dcache = di
				entry.dtext = displayName .. " [" .. di .. "m]"
			end
			label.Text = entry.dtext
			label.Position = vec2(point.X, point.Y - 12)
			label.Color = catColor
			label.Size = fontSize
			label.Visible = true

			local dot = _v_worldDotSlot(used)
			dot.Position = vec2(point.X, point.Y)
			dot.Color = catColor
			dot.Visible = true
		end
	end

	-- hide only slots that were used last time (not every slot ever created)
	local prevUsed = world._used or 0
	world._used = used
	if prevUsed > used then
		for index = used + 1, prevUsed do
			world.labels[index].Visible = false
			world.dots[index].Visible = false
		end
	end
end)))

end -- end of ESP do-block (internal helper registers released here)

-- ==================================================================
-- // blast esp — shows explosions (rockets, C4, satchels, molotovs…)
-- // across the map as screen-space pings with fade-out timers.
-- //
-- // Detection: Fust Survival spawns Parts named "Explosion",
-- // "Fireball1", "Fireball2", "Scorch" into workspace.FustGunFX
-- // every time any explosive detonates.  We watch FustGunFX
-- // ChildAdded for a Part named "Explosion" — that fires exactly
-- // once per detonation with the correct world position.
-- //
-- // Each event is stored in a ring-buffer (max 32).  The render
-- // loop projects each blast position to screen, draws a dot +
-- // label ("BLAST [Xm]") that fades out over Blast_FadeTime secs.
-- // Off-screen blasts draw a small directional arrow on the edge.
-- ==================================================================
do

local BLAST_MAX        = 32
local blastEvents      = {}   -- ring-buffer: { pos=Vector3, at=tick, weapon=string, grid=string }
local blastHead        = 0
local blastCount       = 0
local lastBlastAt      = nil  -- tick() of most recent detonation
local BLAST_TIMER_HIDE = 300  -- hide "Last Raid" HUD after 5 min of silence

-- MapGrid.Ref(x, z) → grid string e.g. "AD17"
local _MapGrid = nil
do
	local ok, mod = _xeno.safeRequire(game:GetService("ReplicatedStorage").Fust.MapGrid)
	if ok and type(mod) == "table" then _MapGrid = mod end
end
local function _gridRef(pos)
	LPH_ATTRIBUTES(VM(NONE))
	local ok, ref = pcall(function() return _MapGrid and _MapGrid.Ref(pos.X, pos.Z) end)
	return ok and tostring(ref) or ""
end

-- Weapon display names keyed by ExplosionFX explosiveId
local WEAPON_NAMES = {
	c4                    = "C4",
	satchel_charge        = "Satchel",
	rocket                = "Rocket",
	hv_rocket             = "HV Rocket",
	incendiary_rocket     = "Incen. Rocket",
	explosive_rifle_ammo  = "Explosive Ammo",
	grenade               = "Grenade",
	molotov               = "Molotov",
}

-- Dedup: ignore events within 2 studs + 0.15s of the last recorded blast
local _lastBlastPos = nil
local _lastBlastTick = 0
local function _isDupe(pos, now)
	if _lastBlastPos and (now - _lastBlastTick) < 0.15
		and (pos - _lastBlastPos).Magnitude < 2 then
		return true
	end
	return false
end

-- Hook ExplosionFX remote — fires every detonation with {pos, explosiveId, ...}
task.spawn(function()
	local rs      = game:GetService("ReplicatedStorage")
	local remotes = rs:WaitForChild("Fust", 30)
		and rs.Fust:WaitForChild("Remotes", 10)
	if not remotes then return end
	local expFX = remotes:WaitForChild("ExplosionFX", 10)
	if not expFX then return end

	bind(expFX.OnClientEvent:Connect(function(data)
		LPH_ATTRIBUTES(VM(NONE))
		if type(data) ~= "table" or not data.pos then return end
		local pos = data.pos
		if typeof(pos) ~= "Vector3" then return end
		local now = tick()
		if _isDupe(pos, now) then return end
		_lastBlastPos  = pos
		_lastBlastTick = now
		local weapon = WEAPON_NAMES[data.explosiveId] or (data.explosiveId and tostring(data.explosiveId)) or "Blast"
		local grid   = _gridRef(pos)
		lastBlastAt  = now
		blastHead = (blastHead % BLAST_MAX) + 1
		-- Inherit fadeStart from the slot being overwritten if it still has alpha > 0,
		-- so rapid-fire weapons (incendiary) don't reset the fade-in progress mid-display.
		local prevEv = blastEvents[blastHead]
		local inheritFadeStart
		if prevEv then
			local prevAge = now - prevEv.at
			local prevFadeTime = flags["Blast_FadeTime"] or 30
			if prevAge < prevFadeTime then
				-- slot still visible — carry over its fadeStart
				inheritFadeStart = prevEv.fadeStart or prevEv.at
			end
		end
		blastEvents[blastHead] = {
			pos       = pos,
			at        = now,
			fadeStart = inheritFadeStart or now,
			weapon    = weapon,
			grid      = grid,
		}
		if blastCount < BLAST_MAX then blastCount = blastCount + 1 end
	end))
end)

-- ── edge-point helper for off-screen arrows ──────────────────────
local function _edgePoint(cx, cy, angle, hw, hh)
	local dx, dy = math.cos(angle), -math.sin(angle)
	local tx = dx ~= 0 and hw / math.abs(dx) or math.huge
	local ty = dy ~= 0 and hh / math.abs(dy) or math.huge
	local t  = math.min(tx, ty)
	return Vector2.new(cx + dx * t, cy + dy * t)
end

-- ── pooled drawings ──────────────────────────────────────────────
local blastDots    = {}
local blastLabels  = {}
local blastArrows  = {}

-- persistent "Last raid: Xs ago" HUD label (top-centre)
local blastTimerLabel = drawing("Text", {
	Size    = 14,
	Center  = true,
	Outline = true,
	Visible = false,
})

local function _blastDot(i)
	if not blastDots[i] then
		blastDots[i] = drawing("Circle", {
			Radius    = 6,
			Thickness = 2,
			Filled    = true,
			Visible   = false,
		})
	end
	return blastDots[i]
end

local function _blastLabel(i)
	if not blastLabels[i] then
		blastLabels[i] = drawing("Text", {
			Size    = 13,
			Center  = true,
			Outline = true,
			Visible = false,
		})
	end
	return blastLabels[i]
end

local function _blastArrow(i)
	if not blastArrows[i] then
		blastArrows[i] = drawing("Triangle", {
			Filled  = true,
			Visible = false,
		})
	end
	return blastArrows[i]
end

-- ── render (staggered every 2nd RenderStepped) ──────────────────
local _blastFrame = 0
bind(run.RenderStepped:Connect(function()
	LPH_ATTRIBUTES(VM(NONE))
	_blastFrame = _blastFrame + 1
	if _blastFrame % 2 ~= 0 then return end

	local cam        = ws.CurrentCamera
	if not cam then return end
	local enabled    = flags["Blast_Enabled"]
	local fadeTime   = flags["Blast_FadeTime"]  or 30
	-- Fade-In Speed: 5 = instant appear, 0 = slow ~0.8s fade-in
	-- Exponential curve so each step feels meaningfully different:
	--   0 → 0.80s   1 → 0.43s   2 → 0.19s   3 → 0.07s   4 → 0.02s   5 → 0s (instant)
	local fadeSpeed  = flags["Blast_FadeDelay"] or 5
	local fadeDelay  = fadeSpeed >= 5 and 0 or (0.8 * ((1 - fadeSpeed / 5) ^ 2.5))
	local maxDist    = flags["Blast_MaxDist"]   or 0
	local showArrows = flags["Blast_Arrows"]
	local showTimer  = flags["Blast_Timer"]
	local _bcv = flags["Blast_Color"]; local col = (typeof(_bcv) == "Color3" and _bcv) or (type(_bcv) == "table" and _bcv.Color) or Color3.fromRGB(255, 100, 30)
	local vp         = cam.ViewportSize
	local now        = tick()

	-- ── last-raid timer HUD ──────────────────────────────────────
	if enabled and showTimer and lastBlastAt then
		local elapsed = now - lastBlastAt
		if elapsed < BLAST_TIMER_HIDE then
			local esec = math.floor(elapsed)
			local timerStr
			if esec < 60 then
				timerStr = string.format("Last Raid: %ds ago", esec)
			else
				timerStr = string.format("Last Raid: %dm %ds ago",
					math.floor(esec / 60), esec % 60)
			end
			blastTimerLabel.Text     = timerStr
			blastTimerLabel.Position = Vector2.new(vp.X * 0.5, 48)
			blastTimerLabel.Color    = col
			blastTimerLabel.Visible  = true
		else
			blastTimerLabel.Visible = false
		end
	else
		blastTimerLabel.Visible = false
	end

	if not enabled or blastCount == 0 then
		for i = 1, BLAST_MAX do
			if blastDots[i]   then blastDots[i].Visible   = false end
			if blastLabels[i] then blastLabels[i].Visible = false end
			if blastArrows[i] then blastArrows[i].Visible = false end
		end
		return
	end

	-- ── stacking: group visible on-screen blasts by screen-space proximity ──
	-- blasts within 40px of each other share a screen column; labels are
	-- offset vertically so they don't pile on top of each other.
	-- _blastStackMap[i] = row index (0-based) for blast i within its group
	local _blastStackMap = {}
	local _blastScreenPos = {}
	local STACK_RADIUS = 40  -- px: blasts closer than this get stacked

	local char = lp.Character
	local charRoot = char and char.PrimaryPart

	for i = 1, BLAST_MAX do
		local ev = blastEvents[i]
		if ev then
			local age = now - ev.at
			if age < fadeTime then
				local sp, onScr = cam:WorldToViewportPoint(ev.pos)
				if onScr and sp.X >= 0 and sp.X <= vp.X and sp.Y >= 0 and sp.Y <= vp.Y then
					_blastScreenPos[i] = Vector2.new(sp.X, sp.Y)
				end
			end
		end
	end

	-- assign stack rows: for each blast, count how many earlier visible
	-- blasts are within STACK_RADIUS — that becomes its row offset
	for i = 1, BLAST_MAX do
		if _blastScreenPos[i] then
			local row = 0
			for j = 1, i - 1 do
				if _blastScreenPos[j] then
					local d = (_blastScreenPos[i] - _blastScreenPos[j]).Magnitude
					if d < STACK_RADIUS then row = row + 1 end
				end
			end
			_blastStackMap[i] = row
		end
	end

	for i = 1, BLAST_MAX do
		local ev = blastEvents[i]
		if not ev then
			if blastDots[i]   then blastDots[i].Visible   = false end
			if blastLabels[i] then blastLabels[i].Visible = false end
			if blastArrows[i] then blastArrows[i].Visible = false end
		else
			local age      = now - ev.at
			local fadeAge  = now - (ev.fadeStart or ev.at)   -- inherited clock: doesn't reset on rapid-fire overwrites
			-- fade-out: 1→0 over fadeTime seconds from when the event landed
			-- fade-in:  0→1 over fadeDelay seconds (derived from Fade-In Speed slider: 0=2s, 5=0.1s)
			local fadeOutAlpha = 1 - (age / fadeTime)
			local fadeInAlpha  = fadeDelay <= 0 and 1 or math.min(fadeAge / fadeDelay, 1)
			local alpha = math.min(fadeOutAlpha, fadeInAlpha)
			if alpha <= 0 then
				if blastDots[i]   then blastDots[i].Visible   = false end
				if blastLabels[i] then blastLabels[i].Visible = false end
				if blastArrows[i] then blastArrows[i].Visible = false end
			else
				local dist = charRoot
					and (ev.pos - charRoot.Position).Magnitude or 0
				if maxDist > 0 and dist > maxDist then
					if blastDots[i]   then blastDots[i].Visible   = false end
					if blastLabels[i] then blastLabels[i].Visible = false end
					if blastArrows[i] then blastArrows[i].Visible = false end
				else
					local sp = _blastScreenPos[i]
					local inView = sp ~= nil

					if inView then
						local sx, sy = sp.X, sp.Y
						-- vertical stack offset: 16px per row so labels don't overlap
						local stackRow = _blastStackMap[i] or 0
						local lblOffsetY = -(14 + stackRow * 16)

						local dot = _blastDot(i)
						dot.Position    = Vector2.new(sx, sy)
						dot.Color       = col
						dot.Transparency = alpha
						dot.Visible     = true

						local lbl = _blastLabel(i)
						local distStr  = dist >= 1
							and string.format(" %dm", math.floor(dist)) or ""
						local weaponStr = (ev.weapon and ev.weapon ~= "Blast")
							and ev.weapon or "Blast"
						local gridStr  = ev.grid and ev.grid ~= "" and (" " .. ev.grid) or ""
						-- timer: clamp to [0, fadeTime] before ceiling to avoid showing "0s" glitch
						local timeLeft = math.max(0, math.ceil(fadeTime - age))
						local timerStr = string.format(" [%ds]", timeLeft)
						lbl.Text        = weaponStr .. distStr .. gridStr .. timerStr
						lbl.Position    = Vector2.new(sx, sy + lblOffsetY)
						lbl.Color       = col
						lbl.Transparency = alpha
						lbl.Visible     = true

						if blastArrows[i] then blastArrows[i].Visible = false end
					else
						if blastDots[i]   then blastDots[i].Visible   = false end
						if blastLabels[i] then blastLabels[i].Visible = false end

						if showArrows then
							local camCF   = cam.CFrame
							local toBlast = ev.pos - camCF.Position
							local rx      = toBlast:Dot(camCF.RightVector)
							local ry      = toBlast:Dot(camCF.UpVector)
							local angle   = math.atan2(ry, rx)
							local cx, cy  = vp.X * 0.5, vp.Y * 0.5
							local margin  = 24
							local edge    = _edgePoint(cx, cy, angle,
								vp.X * 0.5 - margin, vp.Y * 0.5 - margin)
							local sz      = 10
							local tip     = Vector2.new(
								edge.X + math.cos(angle) * sz,
								edge.Y - math.sin(angle) * sz)
							local perp    = Vector2.new(
								-math.sin(angle), math.cos(angle)) * (sz * 0.5)
							local arr = _blastArrow(i)
							arr.PointA      = tip
							arr.PointB      = edge + perp
							arr.PointC      = edge - perp
							arr.Color       = col
							arr.Transparency = alpha
							arr.Visible     = true
						else
							if blastArrows[i] then blastArrows[i].Visible = false end
						end
					end
				end
			end
		end
	end
end))

end -- end blast esp do-block


-- ==================================================================
-- // aiming — lock keybind supports hold / toggle / always in ui
-- ==================================================================

-- forward declaration so the merged FOV-circle callback below can reference _xeno.silentAim

local aiming = {
	enabled = false,
	fov = 220,
	bone = "Head",
	distance = 0,
	smoothing = 2,
	prediction = true,
	bulletSpeed = 900,  -- studs/sec, typical gun bullet speed
	targetNpcs = false,
	wallCheck = false,
	teamCheck = false,
	fovCircle = drawing("Circle", { Thickness = 1, Filled = false, Visible = false }),
}

-- isTeammate is defined near the top (before the ESP loops) — see line ~39

local function _v_lockActive()
	local lk = flags["aim_lock"]
	if lk and (lk.Mode == "Always" or lk.mode == "always") then
		return true
	end
	return lk ~= nil and (lk.Toggled == true or lk.active == true)
end

local function _v_bonePart(model)
	return aiming.bone == "Hrp"
		and model:FindFirstChild("HumanoidRootPart")
		or model:FindFirstChild("Head")
		or model:FindFirstChild("HumanoidRootPart")
end

bind(run.RenderStepped:Connect(_VLT_NO_VIRT(function()
	local camera = ws.CurrentCamera
	if not camera then return end

	-- == FOV circles (aim lock + silent aim merged into one callback) ==
	local mousePos = uis:GetMouseLocation() -- shared between both circles + aim lock

	local circle = aiming.fovCircle
	if aiming.enabled and flags["Aim_FOV_Circle"] and aiming.fov > 0 then
		circle.Radius = aiming.fov
		circle.Position = mousePos
		-- color is constant white — only write on visibility change to avoid alloc every frame
		if not circle.Visible then circle.Color = colornew(255, 255, 255) end
		circle.Visible = true
	else
		circle.Visible = false
	end

	if _xeno.silentAim then
		local saCircle = _xeno.silentAim.fovCircle
		if saCircle and _xeno.silentAim.enabled and _xeno.silentAim.showFov and _xeno.silentAim.fov > 0 then
			saCircle.Radius       = _xeno.silentAim.fov
			saCircle.Position     = mousePos
			saCircle.Filled       = _xeno.silentAim.fovFilled
			saCircle.Thickness    = _xeno.silentAim.fovThickness
			saCircle.Transparency = 1 - mathclamp(_xeno.silentAim.fovTransparency / 100, 0, 1)
			saCircle.Visible      = true
		elseif saCircle then
			saCircle.Visible = false
		end

		-- snapline
		local snapL = _xeno.silentAim.snapLine
		if snapL then
			local tgt = _xeno.silentAim.snapTargetScreen
			if _xeno.silentAim.snapline and _xeno.silentAim.enabled and tgt then
				local vp = camera.ViewportSize
				snapL.From = vec2(vp.X / 2, vp.Y / 2)
				snapL.To = tgt
				snapL.Color = _xeno.silentAim.snapColor
				snapL.Thickness = _xeno.silentAim.snapThickness
				snapL.Transparency = 1 - mathclamp(_xeno.silentAim.snapTransparency, 0, 1)
				snapL.Visible = true
			else
				snapL.Visible = false
			end
		end
	end

	if not (aiming.enabled and _v_lockActive()) then
		return
	end

	local mouseLocation = mousePos
	local camCF = camera.CFrame
	local cameraPosition = camCF.Position
	local camLook = camCF.LookVector
	local maxDist = aiming.distance
	local best, bestDelta = nil, mathhuge

	for _, p in ipairs(vaultGetPlayers()) do
		if p ~= lp then
			-- team check: skip teammates
			if aiming.teamCheck and isTeammate(p) then continue end
			local model = p.Character
			local humanoid = model and model:FindFirstChildOfClass("Humanoid")
			local bone = model and humanoid and humanoid.Health > 0 and _v_bonePart(model)
			if bone then
				local bonePos = bone.Position
				-- wall check: skip if no line of sight
				if aiming.wallCheck and not checkLineOfSight(camera, model) then continue end
				-- velocity prediction: aim where target WILL be
				if aiming.prediction and aiming.bulletSpeed > 0 then
					local hrp = model:FindFirstChild("HumanoidRootPart")
					if hrp then
						local vel = hrp.AssemblyLinearVelocity
						if vel and vel.Magnitude > 1 then
							local dist = (bonePos - cameraPosition).Magnitude
							local travelTime = dist / aiming.bulletSpeed
							bonePos = bonePos + vel * travelTime
						end
					end
				end
				if maxDist <= 0 or (bonePos - cameraPosition).Magnitude <= maxDist then
					-- dot-product cull: skip targets behind camera (saves W2VP call)
					local toTarget = bonePos - cameraPosition
					if toTarget.X * camLook.X + toTarget.Y * camLook.Y + toTarget.Z * camLook.Z > 0 then
						local point, onScreen = camera:WorldToViewportPoint(bonePos)
						if onScreen and point.Z >= 0 then
							local dx = point.X - mouseLocation.X
							local dy = point.Y - mouseLocation.Y
							local delta = dx * dx + dy * dy
							if (aiming.fov <= 0 or delta <= aiming.fov * aiming.fov) and delta < bestDelta then
								best = { delta = vec2(dx, dy) }
								bestDelta = delta
							end
						end
					end
				end
			end
		end
	end

	-- NPC targeting (Guard / Soldier)
	if aiming.targetNpcs and npcsFolder then
		for _, model in ipairs(npcsFolder:GetChildren()) do
			if isNpc(model) then
				local humanoid = model:FindFirstChildOfClass("Humanoid")
				local bone = humanoid and humanoid.Health > 0 and _v_bonePart(model)
				if bone then
					local bonePos = bone.Position
					if aiming.prediction and aiming.bulletSpeed > 0 then
						local hrp = model:FindFirstChild("HumanoidRootPart")
						if hrp then
							local vel = hrp.AssemblyLinearVelocity
							if vel and vel.Magnitude > 1 then
								local dist = (bonePos - cameraPosition).Magnitude
								local travelTime = dist / aiming.bulletSpeed
								bonePos = bonePos + vel * travelTime
							end
						end
					end
					if maxDist <= 0 or (bonePos - cameraPosition).Magnitude <= maxDist then
						local toTarget = bonePos - cameraPosition
						if toTarget.X * camLook.X + toTarget.Y * camLook.Y + toTarget.Z * camLook.Z > 0 then
							local point, onScreen = camera:WorldToViewportPoint(bonePos)
							if onScreen and point.Z >= 0 then
								local dx = point.X - mouseLocation.X
								local dy = point.Y - mouseLocation.Y
								local delta = dx * dx + dy * dy
								if (aiming.fov <= 0 or delta <= aiming.fov * aiming.fov) and delta < bestDelta then
									best = { delta = vec2(dx, dy) }
									bestDelta = delta
								end
							end
						end
					end
				end
			end
		end
	end

	if not best then return end

	local divisor = aiming.smoothing > 0 and aiming.smoothing or 1
	local step = best.delta / divisor
	_xeno.mouseMoveRel(mathfloor(step.X + 0.5), mathfloor(step.Y + 0.5))
end)))

-- ==================================================================
-- // gun mods — filtergc weapon state + def table manipulation
-- // safe: client-side only property writes, no hooks
-- ==================================================================

local gunMods = {
	enabled    = false,
	recoilPct  = 100,    -- 0-100 slider
	noSpread   = false,
	noSway     = false,
	noKick     = false,  -- visual barrel kick
	rapidFire  = false,
	rapidRate  = 0.08,   -- fire rate override (seconds, min 0.06 to avoid invalids)
	autoFire   = false,  -- semi→auto
	fastReload = false,
	reloadMult = 0.3,    -- reload time multiplier (0.3 = 70% faster)
	instantAds = false,  -- skip scope-in animation
	noMoveSpread = false, -- zero movement spread penalty
}

-- POST-UPDATE STRUCTURE (v294+):
-- the old per-weapon state table (RecoilPend/SpreadPx/kick/sway/ads) is GONE.
-- the game now reads everything straight from:
--   1. master def tables — one per gun, keyed rate/spread/damage (19 found)
--   2. GunControl PATTERNS — recoil kick tables, keyed kicks/loop/recover
-- so we scan and mod ALL defs (not just the equipped one), cache originals
-- per def for restore, and re-apply every heartbeat.
-- shared gun-mod state in one table (keeps top-level locals under Luau's 200 limit)
local _gm = {
	defs     = {},   -- list of master def tables
	orig     = {},   -- [def] = { field = originalValue }
	patterns = {},   -- list of PATTERNS tables (each has .kicks)
	kickOrig = {},   -- [pattern] = { [kickEntry] = {origY, origX} }
	lastPct  = nil,
	dirty    = false, -- force next write pass
	sig      = nil,   -- last applied toggle fingerprint
	recoilActive = false, -- recoil currently scaled (patterns still needed)
}

local _v__DEF_KEYS = {"spread", "adsSpread", "moveSpread", "rate", "cooldown", "reload", "auto"}

_gm.scan = function()
	_gm.defs = {}
	_gm.patterns = {}
	-- master gun defs
	local ok, matches = pcall(_filtergc, "table", { Keys = {"rate", "spread", "damage"} }, false)
	if ok and matches then
		for _, t in ipairs(matches) do
			if type(t.rate) == "number" and type(t.damage) == "number" then
				_gm.defs[#_gm.defs + 1] = t
				-- capture originals once per def (only ever, so restore is stable)
				if not _gm.orig[t] then
					local o = {}
					for _, k in ipairs(_v__DEF_KEYS) do
						local v = rawget(t, k)
						if v ~= nil then o[k] = v end
					end
					_gm.orig[t] = o
				end
			end
		end
	end
	-- recoil patterns
	ok, matches = pcall(_filtergc, "table", { Keys = {"kicks", "loop", "recover"} }, false)
	if ok and matches then
		for _, t in ipairs(matches) do
			if type(t.kicks) == "table" and #t.kicks > 0 then
				_gm.patterns[#_gm.patterns + 1] = t
			end
		end
	end
	_gm.dirty = true -- force the write pass to re-apply after every rescan
	return #_gm.defs
end

-- capture originals from the live game right away (before any writes)
do
	local n = _gm.scan()
	warn("[Vault] Gun mods: ready")
end

_gm.restore = function()
	for _, d in ipairs(_gm.defs) do
		local o = _gm.orig[d]
		if o then
			for k, v in pairs(o) do
				pcall(rawset, d, k, v)
			end
		end
	end
	-- restore recoil kicks from cached originals
	for pat, entries in pairs(_gm.kickOrig) do
		if type(pat.kicks) == "table" then
			for _, k in ipairs(pat.kicks) do
				local o = type(k) == "table" and entries[k]
				if o then
					pcall(rawset, k, 1, o[1])
					pcall(rawset, k, 2, o[2])
				end
			end
		end
	end
	_gm.kickOrig = {}
	_gm.lastPct = nil
	_gm.sig = nil -- force a full re-apply if the user re-enables
	_gm.recoilActive = false
end

-- instant ADS: zero per-gun sight config timing (adsTime/adsOutTime) so the
-- aim-in/out animation has no duration, and boost GunHold.SMOOTH so the
-- arm/pose blend snaps too. Config tables: Keys={"adsTime"} (single key —
-- iron-sight guns' configs lack AdsFade). Some configs are game-readonly,
-- unlock with setreadonly before writing.
local _v_setreadonly = setreadonly
-- single config writer: unlock each config only ONCE (tracked in
-- _gm.adsUnlocked), then plain rawsets — no per-frame closure/palloc
local function _v_adsWrite(t)
	local u = _gm.adsUnlocked
	if not u[t] then
		if _v_setreadonly then pcall(_v_setreadonly, t, false) end
		u[t] = true
	end
	pcall(rawset, t, "adsTime", 0.001)
	pcall(rawset, t, "adsOutTime", 0.001)
end
_gm.adsCfg = {}   -- live list of config tables
_gm.adsUnlocked = {} -- configs already setreadonly(false)'d
_gm.adsOrig = {}  -- configTable -> {tin, tout} cached BEFORE first zeroing
_gm.adsSmoothDone = false
_gm.adsSmoothOrig = nil  -- real GunHold.SMOOTH value cached before we boost it
_gm.adsRestore = function()
	for t, o in pairs(_gm.adsOrig) do
		if type(t) == "table" and type(o) == "table" then
			pcall(function()
				if _v_setreadonly then _v_setreadonly(t, false) end
				_xeno.safeRawset(t, "adsTime", o[1])
				_xeno.safeRawset(t, "adsOutTime", o[2])
			end)
		end
	end
	_gm.adsOrig = {}
	_gm.adsCfg = {}
	_gm.adsSmoothDone = false
	pcall(function()
		local _okGH, GH = _xeno.safeRequire(game:GetService("ReplicatedStorage").Fust.GunHold)
		if not _okGH or type(GH) ~= "table" then return end
		if type(GH) == "table" and type(GH.SMOOTH) == "number" and GH.SMOOTH > 100 then
			_xeno.safeTableWrite(GH, "SMOOTH", _gm.adsSmoothOrig or 12)
		end
	end)
	_gm.adsSmoothOrig = nil
end
_gm.scanADS = function()
	if gunMods.instantAds then
		-- boost the pose/arms blend rate (module table persists across requires)
		if not _gm.adsSmoothDone then
			pcall(function()
				local _okGH, GH = _xeno.safeRequire(game:GetService("ReplicatedStorage").Fust.GunHold)
		if not _okGH or type(GH) ~= "table" then return end
				if type(GH) == "table" and type(GH.SMOOTH) == "number" and GH.SMOOTH < 100 then
					_gm.adsSmoothOrig = GH.SMOOTH  -- cache real value before overwriting
					_xeno.safeTableWrite(GH, "SMOOTH", 1000)
					_gm.adsSmoothDone = true
				end
			end)
		end
		local ok, m = pcall(_filtergc, "table", { Keys = {"adsTime"} }, false)
		_gm.adsCfg = {}
		if ok and m then
			for _, t in ipairs(m) do
				if type(t.adsTime) == "number" then
					local o = _gm.adsOrig[t]
					-- cache originals only if not already zeroed (don't lock test writes in)
					if not o and t.adsTime > 0.01 then
						_gm.adsOrig[t] = { t.adsTime, t.adsOutTime }
					elseif not o then
						_gm.adsOrig[t] = false -- sentinel: unknown original
					end
					_v_adsWrite(t)
					_gm.adsCfg[#_gm.adsCfg + 1] = t
				end
			end
		end
		return #_gm.adsCfg
	end
end

-- scale all PATTERNS kick entries to gunMods.recoilPct% (0 = zero recoil)
-- originals cached on first touch; re-derived from originals when slider changes
_gm.applyRecoil = function()
	local mult = gunMods.recoilPct / 100
	for _, pat in ipairs(_gm.patterns) do
		local entries = _gm.kickOrig[pat]
		if not entries then
			entries = {}
			_gm.kickOrig[pat] = entries
		end
		for _, k in ipairs(pat.kicks) do
			if type(k) == "table" then
				local o = entries[k]
				if not o then
					local y, x = rawget(k, 1) or 0, rawget(k, 2) or 0
					-- skip entries that are already zeroed (modded test state,
					-- no original to recover) — don't lock zeros in as originals
					if y == 0 and x == 0 then
						entries[k] = false -- sentinel: unknown original
					else
						entries[k] = {y, x}
					end
				end
				if entries[k] then
					_xeno.safeRawset(k, 1, entries[k][1] * mult)
					_xeno.safeRawset(k, 2, entries[k][2] * mult)
				end
			end
		end
	end
	_gm.lastPct = gunMods.recoilPct
end

-- zoom v2: smooth FOV lerp — only writes Camera.FieldOfView, never gunState
local zoom = {
	enabled = false,
	fov = 25,
	speed = 12,
	mode = "Hold",     -- "Always", "Hold", or "Toggle"
	active = false,
	_origFov = 70,
	_cur = nil,
	_preFov = nil,
}
local zoomHack = zoom  -- alias so old getgenv() reference doesn't error

-- event-driven gun-mod rescans: NO periodic filtergc walks (each walk is a
-- GC pause = a visible spike under obfuscation). Instead:
--   * defs/patterns/ADS configs scanned once at load and on toggle-enable
--   * rescan only when the equipped weapon actually changes (1s name poll,
--     one cheap child lookup per second, filtergc only on change)
task.spawn(function()
	local lastTool = nil
	while true do
		task.wait(1)
		if not gunMods.enabled then continue end
		local char = lp.Character
		local tool = char and char:FindFirstChildOfClass("Tool")
		local name = tool and tool.Name or ""
		if name ~= lastTool then
			lastTool = name
			_gm.scan()
			_gm.dirty = true
			if gunMods.instantAds then
				_gm.scanADS()
			end
		end
	end
end)

-- lightweight per-frame writes (no filtergc, no typeof checks)
local _v_gunModConn = run.Heartbeat:Connect(_VLT_NO_VIRT(function()
	if not gunMods.enabled then return end
	if #_gm.defs == 0 and #_gm.patterns == 0 then return end

	-- recoil: scale/restore PATTERNS kicks (only when slider value changed)
	if _gm.lastPct ~= gunMods.recoilPct then
		if gunMods.recoilPct < 100 then
			_gm.applyRecoil()
			_gm.recoilActive = true
		elseif _gm.lastPct ~= nil then
			-- back to 100% → restore unscaled kick values
			for pat, entries in pairs(_gm.kickOrig) do
				if type(pat.kicks) == "table" then
					for _, k in ipairs(pat.kicks) do
						local o = type(k) == "table" and entries[k]
						if o then
							_xeno.safeRawset(k, 1, o[1])
							_xeno.safeRawset(k, 2, o[2])
						end
					end
				end
			end
			_gm.kickOrig = {}
			_gm.lastPct = nil
			_gm.recoilActive = false
		end
	end

	-- skip the def write pass unless a toggle or the scan changed (19 defs × up
	-- to 5 writes per frame adds up; rawset same-value is cheap but pointless)
	local sig = (gunMods.noSpread and 1 or 0) + (gunMods.noMoveSpread and 2 or 0)
		+ (gunMods.rapidFire and 4 or 0) + (gunMods.autoFire and 8 or 0)
		+ (gunMods.fastReload and 16 or 0) + mathfloor(gunMods.reloadMult * 100) * 32
		+ mathfloor((gunMods.rapidRate or 0) * 1000)
	if sig ~= _gm.sig or _gm.dirty then
		_gm.sig = sig
		_gm.dirty = false

	-- def table writes (all guns)
	for _, d in ipairs(_gm.defs) do
		local o = _gm.orig[d]

		-- no spread
		if gunMods.noSpread then
			_xeno.safeRawset(d, "spread", 0)
			_xeno.safeRawset(d, "adsSpread", 0)
		end

		-- no move spread
		if gunMods.noMoveSpread then
			_xeno.safeRawset(d, "moveSpread", 0)
		end

		-- rapid fire
		if gunMods.rapidFire then
			_xeno.safeRawset(d, "rate", mathmax(gunMods.rapidRate, 0.06))
		elseif o and o.rate ~= nil then
			_xeno.safeRawset(d, "rate", o.rate)
		end

		-- auto fire
		if gunMods.autoFire then
			_xeno.safeRawset(d, "auto", true)
		elseif o and o.auto ~= nil then
			_xeno.safeRawset(d, "auto", o.auto)
		end

		-- fast reload
		if gunMods.fastReload then
			if o and o.reload ~= nil then
				_xeno.safeRawset(d, "reload", o.reload * gunMods.reloadMult)
			end
		elseif o and o.reload ~= nil then
			_xeno.safeRawset(d, "reload", o.reload)
		end
	end
	end -- end sig gate

	-- instant ADS: sustain zeroed timing on all known sight configs each frame
	-- (new configs appear when unequipped guns are first equipped; periodic
	-- rescan in the background picks those up) — cheap numeric compare gate
	if gunMods.instantAds then
		for _, t in ipairs(_gm.adsCfg) do
			if rawget(t, "adsTime") ~= 0.001 then
				_v_adsWrite(t)
			end
		end
	end
end))
bind(_v_gunModConn)

table.insert(teardown.callbacks, function()
	_gm.restore()
	_gm.adsRestore()  -- always restore ADS timing + GunHold.SMOOTH on unload
end)

-- ==================================================================
-- // invisibility resolver (v9.7.1)
-- //
-- // detects players whose character parts are all Transparency >= 0.99
-- // and locally overrides LocalTransparencyModifier to make them visible.
-- // also ensures SA/triggerbot can target invisible players.
-- //
-- // uses LocalTransparencyModifier (NOT Transparency) so only your
-- // client sees the change — no replicated data is touched.
-- ==================================================================

local invisResolver = {
	enabled = false,
	opacity = 0.4,              -- how opaque resolved players appear (0=ghost, 1=solid)
	highlight = true,           -- add a red Highlight to resolved characters
	highlightColor = colornew(255, 0, 0),
	highlightFill = 0.7,        -- fill transparency (lower = more visible)
	refreshRate = 6,            -- check every N frames (not every frame)
}

local _v__invisResolved = {} -- [model] = { parts = {part, ...}, highlight = Highlight|nil }

-- Known invis animation IDs (Vape V4 and common variants)
local _v_INVIS_ANIM_IDS = {
	["18665825805"] = true, -- Vape V4 R15
	["215384594"] = true,   -- Vape V4 R6
	["17839299245"] = true, -- common alt R15
	["10713915845"] = true, -- common alt R15 v2
}

local function _v_invisIsCharInvis(model)
	local hum = model:FindFirstChildOfClass("Humanoid")
	local hrp = model:FindFirstChild("HumanoidRootPart")

	-- METHOD 1: transparency-based (all parts transparent)
	local visParts, invisParts = 0, 0
	for _, d in ipairs(model:GetChildren()) do
		if d:IsA("BasePart") then
			visParts = visParts + 1
			if d.Transparency >= 0.99 then invisParts = invisParts + 1 end
		end
	end
	if visParts >= 5 and invisParts == visParts then
		return "transparency"
	end

	-- METHOD 2: animation-based (Vape V4 style — flipped CFrame + anim trick)
	if hrp and hum then
		-- check if character is flipped upside down or sideways
		local upY = hrp.CFrame.UpVector.Y
		if upY < 0.2 then -- upside down or sideways (normal is ~1.0)
			return "animation"
		end

		-- check if character is significantly underground relative to feet
		-- Vape pushes them down by HipHeight + half root size
		local hipH = 0
		pcall(function() hipH = hum.HipHeight end)
		if hipH > 0 then
			local expectedFloor = hrp.Position.Y - hipH - (hrp.Size.Y / 2)
			-- if root is more than 3 studs below where feet would be, suspicious
			-- (Vape offsets by HipHeight + half size - 1)
			if expectedFloor < -2 then
				-- double-check with a raycast down for ground level
				local ray = workspace:Raycast(
					hrp.Position + vec3(0, 5, 0),
					vec3(0, -20, 0),
					RaycastParams.new()
				)
				if ray and (hrp.Position.Y - ray.Position.Y) < -1.5 then
					return "animation"
				end
			end
		end

		-- check for known invis animation IDs playing on the character
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then
			local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
			if ok and tracks then
				for _, track in ipairs(tracks) do
					local animId = ""
					pcall(function()
						animId = tostring(track.Animation.AnimationId):match("%d+") or ""
					end)
					if _v_INVIS_ANIM_IDS[animId] then
						return "animation"
					end
					-- also flag Action4 priority anims with near-zero or very high weight
					pcall(function()
						if track.Priority == Enum.AnimationPriority.Action4 then
							local w = track.WeightCurrent
							if w >= 50 or w <= 0.01 then
								return "animation"
							end
						end
					end)
				end
			end
		end
	end

	return nil -- not invisible
end

local function _v_invisResolveModel(model, method)
	local entry = _v__invisResolved[model]
	if entry then return end -- already resolved

	entry = { parts = {}, highlight = nil, method = method, conn = nil }

	if method == "transparency" then
		-- original approach: override LocalTransparencyModifier
		local ltm = -(1 - invisResolver.opacity)
		for _, d in ipairs(model:GetChildren()) do
			if d:IsA("BasePart") and d.Transparency >= 0.99 then
				d.LocalTransparencyModifier = ltm
				table.insert(entry.parts, d)
			end
		end
	elseif method == "animation" then
		-- animation-based invisible: make parts visible via LTM but do NOT
		-- modify HRP CFrame — writing to a networked part fights replication
		-- every frame, causing ESP jitter and making SA aim at the wrong spot.
		-- The Highlight (AlwaysOnTop) handles visual identification.
		-- SA reads the raw HRP.Position which IS the server hitbox location.
		local ltm = -(1 - invisResolver.opacity)
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = ltm
				table.insert(entry.parts, d)
			end
		end

		-- one-time: kill invis animations on our client so the character
		-- isn't stuck in the flipped pose visually (cosmetic only)
		local hum = model:FindFirstChildOfClass("Humanoid")
		if hum then
			local animator = hum:FindFirstChildOfClass("Animator")
			if animator then
				pcall(function()
					for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
						local animId = ""
						pcall(function()
							animId = tostring(track.Animation.AnimationId):match("%d+") or ""
						end)
						if _v_INVIS_ANIM_IDS[animId] then
							track:AdjustWeight(0)
						end
						pcall(function()
							if track.Priority == Enum.AnimationPriority.Action4 then
								local w = track.WeightCurrent
								if w >= 50 or w <= 0.01 then
									track:AdjustWeight(0)
								end
							end
						end)
					end
				end)
			end
		end
		-- NO CFrame corrector — positions stay at server-replicated values
	end

	if invisResolver.highlight then
		local hl = Instance.new("Highlight")
		hl.Name = "_vaultInvisHL"
		hl.FillColor = invisResolver.highlightColor
		hl.OutlineColor = invisResolver.highlightColor
		hl.FillTransparency = 0.3  -- strong fill so invis players are obvious
		hl.OutlineTransparency = 0
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Adornee = model
		hl.Parent = model
		entry.highlight = hl
	end

	_v__invisResolved[model] = entry
end

local function _v_invisUnresolveModel(model)
	local entry = _v__invisResolved[model]
	if not entry then return end

	-- restore LTM to 0 (default)
	for _, part in ipairs(entry.parts) do
		if part and part.Parent then
			pcall(function() part.LocalTransparencyModifier = 0 end)
		end
	end
	if entry.highlight and entry.highlight.Parent then
		entry.highlight:Destroy()
	end
	-- unbind CFrame fix if animation-based
	if entry.fixKey then
		pcall(function() run:UnbindFromRenderStep(entry.fixKey) end)
	end
	_v__invisResolved[model] = nil
end

bind(run.Heartbeat:Connect(function()
	if not invisResolver.enabled then
		-- cleanup all resolved if disabled
		for model in pairs(_v__invisResolved) do
			_v_invisUnresolveModel(model)
		end
		return
	end

	if _vaultFrame % invisResolver.refreshRate ~= 0 then return end

	-- check all players
	local resolvedThisFrame = {}
	for _, p in ipairs(vaultGetPlayers()) do
		if p == lp then continue end
		local model = p.Character
		if not model then continue end

		local invisMethod = _v_invisIsCharInvis(model)
		if invisMethod then
			_v_invisResolveModel(model, invisMethod)
			resolvedThisFrame[model] = true
			-- keep LTM overridden (the game may keep resetting it)
			local entry = _v__invisResolved[model]
			if entry then
				local ltm = -(1 - invisResolver.opacity)
				for _, part in entry.parts do
					if part.Parent then
						part.LocalTransparencyModifier = ltm
					end
				end
			end
		else
			-- no longer invisible, unresolve
			if _v__invisResolved[model] then
				_v_invisUnresolveModel(model)
			end
		end
	end

	-- clean stale entries (character respawned/left)
	for model in pairs(_v__invisResolved) do
		if not resolvedThisFrame[model] then
			_v_invisUnresolveModel(model)
		end
	end
end))

print("[Vault] ready")

-- ==================================================================
-- // silent aim — Mouse.Hit __index hook
-- //
-- // source analysis: FustGuns reads Mouse.Hit for shot direction,
-- //   NOT the viewmodel's lastCF. proven via passive spy on Volt
-- //   showing Camera.LookVector stays fixed while Mouse.Hit.LookVector
-- //   tracks targets when Solace SA is active.
-- //
-- // approach: hookmetamethod on Mouse __index — intercept reads of
-- //   "Hit" and return a spoofed CFrame pointing at the target.
-- //   checkcaller passthrough so executor's own calls see real Hit.
-- //
-- // note: uses getgc upvalue swap — finds closures holding the Mouse
-- //   object and replaces them with a newproxy proxy. Mouse's own
-- //   metatable is never touched = invisible to AC metatable checks.
-- ==================================================================

_xeno.silentAim = {
	enabled = false,
	bone = "Head",
	fov = 220,
	distance = 0,
	shotOnly = true,     -- only redirect when mouse1 held (shooting)
	targetNpcs = false,
	hitChance = 100,
	wallCheck = false,
	teamCheck = false,
	showFov = false,
	fovCircle = drawing("Circle", { Thickness = 1, Filled = false, Color = colornew(255, 50, 50), Visible = false }),
	-- prediction
	prediction = false,
	bulletSpeed = 0,     -- 0 = auto (use per-gun table), >0 = manual override
	gravityComp = true,  -- compensate for bullet drop (guns + bows)
	-- v7.6 additions
	gunCooldown = 0,       -- per-gun snap cooldown (seconds), 0 = off
	fovFilled = false,     -- fill the FOV circle
	fovTransparency = 50,  -- FOV circle transparency %
	fovThickness = 1,      -- FOV circle line thickness
	-- snapline
	snapline = false,
	snapColor = colornew(255, 50, 50),
	snapThickness = 1,
	snapTransparency = 0,
	snapLine = drawing("Line", { Thickness = 1, Color = colornew(255, 50, 50), Visible = false }),
	snapTargetScreen = nil, -- vec2 set by SA snap step
	-- bullet manipulation v4 (binary-search peek + budget + cache)
	manipulation = false,  -- enable corner peek manipulation
	manipDist = 850,       -- max distance to target for manipulation to activate
	manipPeek = 20,        -- max peek offset in studs
	manipMaxParts = 20,    -- max CanQuery parts to disable (more = works through thicker walls)
	manipBudget = 72,      -- max raycasts per frame (v5: was 48; covers 8-dir + 10-iter search)
	manipHysteresis = 3,   -- frames to hold a cached peek result
	manipMaxPeekDelta = 40, -- reject peeks farther than this from camera (v5: was 20)
}

-- ── triggerbot config ──
_xeno.triggerBot = {
	enabled = false,
	delay = 80,        -- ms reaction delay before firing (lower = faster, 0 = instant)
	cooldown = 150,    -- ms between shots (prevents faster-than-gun fire rate)
	maxDist = 500,     -- max distance to trigger on
	headOnly = false,  -- only trigger on headshots
	manipulation = false, -- use bullet manipulation to shoot through walls
}

_xeno.autoShoot = {
	enabled = false,
	delay = 0,         -- ms delay after SA locks before firing (0 = instant)
	cooldown = 100,    -- ms between shots (match gun fire rate)
}

-- ── per-gun bullet speed table ──
-- keyed by ItemId attribute on the equipped Tool
-- values are studs/sec — tune these by testing on moving targets
-- if a gun isn't listed, falls back to 900
local _v_saBulletSpeeds = {
	-- rifles
	assault_rifle     = 1230,  -- measured (3 samples)
	scar              = 1290,  -- measured (4 samples, dropped outlier)
	semi_auto_rifle   = 1350,  -- estimate (rifle tier)
	bolt_action_rifle = 1970,  -- measured (2 samples)
	hunting_rifle     = 1350,  -- estimate (rifle tier)
	lever_carbine     = 1175,  -- measured (3 samples)
	-- smgs
	tactical_smg      = 825,   -- estimate (medium tier)
	custom_smg        = 824,   -- measured
	hunt_smg          = 825,   -- estimate (medium tier)
	drum_smg          = 825,   -- measured ~735, SMG class
	-- lmgs
	m249              = 1097,  -- measured
	-- shotguns
	pump_shotgun      = 490,   -- estimate (shotgun tier)
	double_barrel     = 490,   -- measured (16 samples)
	pipe_shotgun      = 525,   -- measured
	-- pistols / revolvers
	pistol            = 828,   -- estimate (medium tier)
	service_pistol    = 828,   -- measured
	revolver          = 885,   -- measured
	high_caliber_revolver = 990, -- measured (3 samples)
	-- bows (arrows don't make BulletHole)
	hunting_bow       = 350,   -- estimate
	crossbow          = 500,   -- estimate
	compound_bow      = 400,   -- estimate
	-- specials
	rocket_launcher   = 250,   -- estimate
	musket            = 1100,  -- estimate (fast tier)
	flintlock         = 700,   -- estimate
}
local _v_SA_DEFAULT_SPEED = 1000  -- between medium and fast tier

-- per-gun gravity (studs/s²) for bullet drop compensation
-- from FustCombat decompilation: bows use GRAVITY=50.
-- FustGuns bullet sim (Flyer302) uses per-gun G302 values; these are estimates
-- since FustGuns is obfuscated.  Tune by shooting at distant static targets.
local _v_saGunGravity = {
	-- bows (confirmed from FustCombat defaults)
	hunting_bow       = 50,
	crossbow          = 40,    -- faster bolt, less drop
	compound_bow      = 45,
	-- rifles (low gravity — fast bullets)
	assault_rifle     = 18,
	scar              = 16,
	semi_auto_rifle   = 14,
	bolt_action_rifle = 8,     -- very fast, almost flat
	hunting_rifle     = 14,
	lever_carbine     = 20,
	-- smgs (medium gravity)
	tactical_smg      = 25,
	custom_smg        = 25,
	hunt_smg          = 25,
	drum_smg          = 28,
	-- lmgs
	m249              = 18,
	-- shotguns (high gravity — slow pellets)
	pump_shotgun      = 40,
	double_barrel     = 42,
	pipe_shotgun      = 38,
	-- pistols / revolvers
	pistol            = 28,
	service_pistol    = 28,
	revolver          = 22,
	high_caliber_revolver = 18,
	-- specials
	rocket_launcher   = 50,
	musket            = 16,
	flintlock         = 30,
}
local _v_SA_DEFAULT_GRAVITY = 22  -- sensible default for unknown guns

local function _v_saGetGravity()
	local char = lp.Character
	if not char then return _v_SA_DEFAULT_GRAVITY end
	for _, child in ipairs(char:GetChildren()) do
		if child:IsA("Tool") then
			local itemId = child:GetAttribute("ItemId")
			if itemId and _v_saGunGravity[itemId] then
				return _v_saGunGravity[itemId]
			end
		end
	end
	return _v_SA_DEFAULT_GRAVITY
end

-- bow detection for SA — bows fire on mouse release, not hitscan
local _v_SA_BOW_IDS = { hunting_bow = true, crossbow = true, compound_bow = true }
local function saIsEquippedBow()
	local char = lp.Character
	if not char then return false end
	for _, child in ipairs(char:GetChildren()) do
		if child:IsA("Tool") then
			local id = child:GetAttribute("ItemId")
			if id and _v_SA_BOW_IDS[id] then return true end
		end
	end
	return false
end

local function _v_saGetBulletSpeed()
	-- manual override
	if _xeno.silentAim.bulletSpeed > 0 then
		return _xeno.silentAim.bulletSpeed
	end
	-- auto-detect from equipped tool
	local char = lp.Character
	if not char then return _v_SA_DEFAULT_SPEED end
	for _, child in ipairs(char:GetChildren()) do
		if child:IsA("Tool") then
			local itemId = child:GetAttribute("ItemId")
			if itemId and _v_saBulletSpeeds[itemId] then
				return _v_saBulletSpeeds[itemId]
			end
		end
	end
	return _v_SA_DEFAULT_SPEED
end

-- ── velocity tracker (for prediction) ──
-- v9.7.1: uses AssemblyLinearVelocity from the physics engine — instant,
-- noise-free, no manual position differencing or cleanup task.

local function _v_saGetVelocity(targetPart)
	local model = targetPart.Parent
	if not model then return Vector3.zero end
	local hrp = model:FindFirstChild("HumanoidRootPart")
	if not hrp then return Vector3.zero end
	local vel = hrp.AssemblyLinearVelocity
	-- clamp to sane max (reject teleport spikes / broken physics)
	if vel.Magnitude > 120 then return Vector3.zero end
	return vel
end

-- ── silent aim helpers ──

local _v_saLosParams = RaycastParams.new()
_v_saLosParams.FilterType = Enum.RaycastFilterType.Exclude
local _v_saLosFilter = { nil, nil }

local function saCheckWall(camPos, targetPart, targetModel)
	_v_saLosParams.FilterDescendantsInstances = lp.Character and { lp.Character, targetModel } or { targetModel }
	local dir = targetPart.Position - camPos
	local result = ws:Raycast(camPos, dir, _v_saLosParams)
	return result == nil
end

local function _v_saBonePart(model)
	if _xeno.silentAim.bone == "Hrp" then
		return model:FindFirstChild("HumanoidRootPart")
			or model:FindFirstChild("Head")
	end
	return model:FindFirstChild("Head")
		or model:FindFirstChild("HumanoidRootPart")
end

local function _v_saRollHit()
	if _xeno.silentAim.hitChance >= 100 then return true end
	if _xeno.silentAim.hitChance <= 0 then return false end
	return mathrandom(1, 100) <= _xeno.silentAim.hitChance
end

local function findSilentTarget()
	local camera = ws.CurrentCamera
	if not camera then return nil, nil, nil end
	local mousePos = uis:GetMouseLocation()
	local camPos = camera.CFrame.Position
	local maxFov = _xeno.silentAim.fov
	local maxDist = _xeno.silentAim.distance
	local bestPart, bestModel, bestDelta = nil, nil, mathhuge
	-- when manipulation is on, skip wall check during target selection
	-- (we'll find a relay point around the wall instead)
	local doWallCheck = _xeno.silentAim.wallCheck and not _xeno.silentAim.manipulation
	for _, p in ipairs(vaultGetPlayers()) do
		if p == lp then continue end
		if _xeno.silentAim.teamCheck and isTeammate(p) then continue end
		local model = p.Character
		local humanoid = model and model:FindFirstChildOfClass("Humanoid")
		local bone = model and humanoid and humanoid.Health > 0 and _v_saBonePart(model)
		if not bone then continue end
		local bonePos = bone.Position
		if maxDist > 0 and (bonePos - camPos).Magnitude > maxDist then continue end
		local screenPos, onScreen = camera:WorldToViewportPoint(bonePos)
		if not onScreen then continue end
		local dx = screenPos.X - mousePos.X
		local dy = screenPos.Y - mousePos.Y
		local delta = dx * dx + dy * dy
		if maxFov > 0 and delta > maxFov * maxFov then continue end
		-- skip wall check for animation-invis resolved targets (hitbox is underground,
		-- normal LOS ray would hit terrain and reject them)
		local isAnimInvis = _v__invisResolved[model] and _v__invisResolved[model].method == "animation"
		if doWallCheck and not isAnimInvis and not saCheckWall(camPos, bone, model) then continue end
		if delta < bestDelta then bestDelta = delta; bestPart = bone; bestModel = model end
	end
	if _xeno.silentAim.targetNpcs and npcsFolder then
		for _, model in ipairs(npcsFolder:GetChildren()) do
			if isNpc(model) then
				local humanoid = model:FindFirstChildOfClass("Humanoid")
				local bone = humanoid and humanoid.Health > 0 and _v_saBonePart(model)
				if not bone then continue end
				local bonePos = bone.Position
				if maxDist > 0 and (bonePos - camPos).Magnitude > maxDist then continue end
				local screenPos, onScreen = camera:WorldToViewportPoint(bonePos)
				if not onScreen then continue end
				local dx = screenPos.X - mousePos.X
				local dy = screenPos.Y - mousePos.Y
				local delta = dx * dx + dy * dy
				if maxFov > 0 and delta > maxFov * maxFov then continue end
				if doWallCheck and not saCheckWall(camPos, bone, model) then continue end
				if delta < bestDelta then bestDelta = delta; bestPart = bone; bestModel = model end
			end
		end
	end

	if not bestPart then return nil, nil, nil end

	local finalPos = bestPart.Position

	-- apply prediction if enabled (normal targets)
	local invisEntry = _v__invisResolved[bestModel]
	local isAnimInvis = invisEntry and invisEntry.method == "animation"

	if not isAnimInvis and _xeno.silentAim.prediction then
		local speed = _v_saGetBulletSpeed()
		local bonePos = bestPart.Position
		local dist = (bonePos - camPos).Magnitude
		local travelTime = dist / speed
		local vel = _v_saGetVelocity(bestPart)
		if vel.Magnitude > 0.5 then
			finalPos = bonePos + vel * travelTime
		end
		if _xeno.silentAim.gravityComp and dist > 30 then
			local grav = _v_saGetGravity()
			local drop = 0.5 * grav * travelTime * travelTime
			finalPos = finalPos + vec3(0, drop, 0)
		end
	end

	-- INVIS RESOLVER AIM FIX: for animation-based invisible targets, completely
	-- override finalPos with HRP-based aim + its own prediction from HRP.
	-- This runs LAST so nothing else can overwrite it.
	if isAnimInvis then
		local hrp = bestModel:FindFirstChild("HumanoidRootPart")
		if hrp then
			local hrpPos = hrp.Position
			local vel = hrp.AssemblyLinearVelocity
			local speed = vel and vel.Magnitude or 0
			-- vertical offset: +1 when still (clear terrain), 0 when moving
			local yOff = speed > 3 and 0 or 1
			finalPos = hrpPos + vec3(0, yOff, 0)

			-- prediction from HRP position (not bone)
			if _xeno.silentAim.prediction then
				local bulletSpeed = _v_saGetBulletSpeed()
				local dist = (hrpPos - camPos).Magnitude
				local travelTime = dist / bulletSpeed
				if speed > 0.5 then
					finalPos = finalPos + vel * travelTime
				end
				if _xeno.silentAim.gravityComp and dist > 30 then
					local grav = _v_saGetGravity()
					local drop = 0.5 * grav * travelTime * travelTime
					finalPos = finalPos + vec3(0, drop, 0)
				end
			end
		end
	end

	return finalPos, bestModel, bestPart
end

-- == Bullet Manipulation v4 — Binary-Search Peek + Budget + Cache ==
-- The server validates shot origin against HumanoidRootPart position.
-- True wallbang is impossible — server raycasts and rejects blocked shots.
--
-- v4 improvements over v3:
--   * binary-search peek solver (finds minimum offset, fewer rays, less jitter)
--   * per-frame raycast budget (prevents frame spikes / detection spikes)
--   * per-target peek cache with hysteresis (reuse last peek while still valid)
--   * origin-delta validation (rejects implausible peeks)
--   * single _v_saManipResolve() entry point replaces inline logic
--
-- Timing:
--   snap (102): _v_saManipBeginFrame + _v_saManipResolve + snap
--   gun STEP (103): fires from peek origin — has real LOS to target
--   restore (104): restore camera + CanQuery

local _v_saManipSharedRP = RaycastParams.new()
_v_saManipSharedRP.FilterType = Enum.RaycastFilterType.Exclude
_v_saManipSharedRP.IgnoreWater = true

_v_saManipDisabled  = {} -- { {part, original}, ... }
_v_saManipDisabledN = 0  -- active count (avoids table.insert / table.clear GC)
_v_saManipPeekOrigin = nil
_v_saManipBudget    = 0
_v_saManipFrame     = 0

_v_saManipCache     = {} -- [targetModel] = {peek, frame}
local function _v_saBudgetReset()
	_v_saManipBudget = _xeno.silentAim.manipBudget or 48
	_v_saManipFrame  = _v_saManipFrame + 1
end

local function _v_saBudgetTake(n)
	n = n or 1
	if _v_saManipBudget < n then return false end
	_v_saManipBudget = _v_saManipBudget - n
	return true
end

-- Build shared RaycastParams once per resolve (reused across all sub-functions)
local function _v_saInitParams(targetModel)
	local char = lp.Character
	_v_saManipSharedRP.FilterDescendantsInstances = (char and targetModel) and { char, targetModel }
		or (char and { char }) or (targetModel and { targetModel }) or {}
end

-- Binary-search smallest offset along dir that yields LOS to target.
local function _v_saPeekAlongDir(origin, targetPos, dir, maxPeek)
	if not _v_saBudgetTake(1) then return nil end
	local pMax = origin + dir * maxPeek
	if ws:Raycast(pMax, targetPos - pMax, _v_saManipSharedRP) then return nil end -- max still blocked

	local lo, hi = 0, maxPeek
	for _ = 1, 10 do  -- v5: 10 iterations (was 6) → ~1/1024 studs resolution at max 40 studs
		if not _v_saBudgetTake(1) then break end
		local mid = (lo + hi) * 0.5
		local p = origin + dir * mid
		if ws:Raycast(p, targetPos - p, _v_saManipSharedRP) then lo = mid else hi = mid end
	end
	return origin + dir * hi, hi
end

-- Find best peek across 8 directions relative to wall normal (v5: was 4)
-- Also tries a vertical-bias pass when target is significantly above/below origin.
local function _v_saFindPeek(origin, targetPos, wallNormal, maxPeek)
	local up = Vector3.new(0, 1, 0)
	local right = wallNormal:Cross(up)
	if right.Magnitude < 0.01 then
		right = CFrame.lookAt(origin, targetPos).RightVector
	end
	right = right.Unit
	local wallUp = wallNormal:Cross(right).Unit

	-- 4 cardinals + 4 diagonals (normalized) for full 360° wall-edge coverage
	local d45 = 0.70710678  -- 1/sqrt(2)
	local dirs = {
		right, -right, wallUp, -wallUp,                                             -- cardinals
		(right + wallUp) * d45, (right - wallUp) * d45,                            -- diagonals
		(-right + wallUp) * d45, (-right - wallUp) * d45,
	}

	-- Always include world up/down — handles horizontal walls (low cover, floor edges)
	-- where wallNormal points up and all derived dirs collapse to horizontal sweeps.
	-- Also prioritise vertical when target is significantly above/below.
	local heightDelta = targetPos.Y - origin.Y
	if mathabs(heightDelta) > 4 then
		-- target is elevated/below: try that vertical direction first
		local vertDir = heightDelta > 0 and up or -up
		table.insert(dirs, 1, vertDir)
	else
		-- same height: still append both so low-cover shots work
		table.insert(dirs, up)
		table.insert(dirs, -up)
	end

	local best, bestDist = nil, mathhuge
	for i, dir in ipairs(dirs) do
		local p, d = _v_saPeekAlongDir(origin, targetPos, dir, maxPeek)
		if p and d < bestDist then
			best, bestDist = p, d
			if d < 0.5 then break end -- trivially close to edge, stop early
		end
	end
	return best, bestDist
end

-- Disable CanQuery on blocking parts between origin and target
local function _v_saClearCanQuery(origin, targetPos, maxParts)
	local dir = targetPos - origin
	local count = 0

	for _ = 1, maxParts + 2 do
		if count >= maxParts then return false end
		if not _v_saBudgetTake(1) then return false end
		local result = ws:Raycast(origin, dir, _v_saManipSharedRP)
		if result == nil then return true end
		local hit = result.Instance
		if not hit or not hit:IsA("BasePart") then return false end
		if hit:IsA("Terrain") then return false end

		local isChar = false
		local anc = hit.Parent
		while anc and anc ~= ws do
			if anc:FindFirstChildOfClass("Humanoid") then isChar = true; break end
			anc = anc.Parent
		end
		if isChar then return false end

		local n = _v_saManipDisabledN + 1
		local entry = _v_saManipDisabled[n]
		if entry then
			entry.part = hit; entry.original = hit.CanQuery
		else
			_v_saManipDisabled[n] = { part = hit, original = hit.CanQuery }
		end
		_v_saManipDisabledN = n
		hit.CanQuery = false
		count = count + 1
	end
	return false
end

local function saManipRestore()
	if _v_saManipDisabledN > 0 then
		pcall(function()
			for i = _v_saManipDisabledN, 1, -1 do
				_v_saManipDisabled[i].part.CanQuery = _v_saManipDisabled[i].original
			end
		end)
		_v_saManipDisabledN = 0
	end
	_v_saManipPeekOrigin = nil
end

-- Call at start of frame (before snap priority)
local function _v_saManipBeginFrame()
	_v_saBudgetReset()
	local ttl = _xeno.silentAim.manipHysteresis or 3
	for k, v in pairs(_v_saManipCache) do
		if _v_saManipFrame - v.frame > ttl then _v_saManipCache[k] = nil end
	end
end

-- Main resolve: returns origin to use for camera snap
local function _v_saManipResolve(origin, targetPos, targetModel)
	if not (_xeno.silentAim.manipulation and targetModel) then return origin end
	if (targetPos - origin).Magnitude > (_xeno.silentAim.manipDist or 850) then return origin end

	-- Init shared RaycastParams once for this entire resolve
	_v_saInitParams(targetModel)

	if not _v_saBudgetTake(1) then return origin end
	local direct = ws:Raycast(origin, targetPos - origin, _v_saManipSharedRP)
	if not direct then return origin end -- already clear LOS

	-- Cache hit — reuse last peek if still valid
	local cache = _v_saManipCache[targetModel]
	if cache and cache.peek then
		if _v_saBudgetTake(1) then
			if not ws:Raycast(cache.peek, targetPos - cache.peek, _v_saManipSharedRP) then
				cache.frame = _v_saManipFrame
				_v_saManipPeekOrigin = cache.peek
				return cache.peek
			end
		end
		_v_saManipCache[targetModel] = nil
	end

	-- Binary-search peek
	local maxPeek = _xeno.silentAim.manipPeek or 25
	local peek, peekDist = _v_saFindPeek(origin, targetPos, direct.Normal, maxPeek)

	if peek and peekDist <= (_xeno.silentAim.manipMaxPeekDelta or 40) then
		-- First pass: clear walls between original origin and peek point
		_v_saClearCanQuery(origin, peek, _xeno.silentAim.manipMaxParts or 20)
		-- Second pass: clear walls between peek point and target (multi-wall scenario)
		_v_saClearCanQuery(peek, targetPos, _xeno.silentAim.manipMaxParts or 20)
		_v_saManipCache[targetModel] = { peek = peek, frame = _v_saManipFrame }
		_v_saManipPeekOrigin = peek
		return peek
	end

	-- CanQuery-only fallback
	local cleared = _v_saClearCanQuery(origin, targetPos, _xeno.silentAim.manipMaxParts or 20)
	if cleared then return origin end

	saManipRestore()
	return origin
end

-- == Silent Aim -- Camera-snap v2 (zero hooks) ==
-- No function hooks, no metatable writes. Completely undetectable by
-- standard AC introspection (isfunctionhooked, isnewcclosure, etc).
--
-- How it works:
--   Heartbeat (runs AFTER rendering, BEFORE next frame's input processing):
--     -> snap Camera.CFrame to face SA target
--   The camera stays aimed through input processing (InputBegan etc.)
--   so when the gun code reads Mouse.Hit on click, it gets the aimed direction.
--   RenderStepped priority 1 (runs BEFORE camera module renders):
--     -> restore real Camera.CFrame
--   Result: gun fires at target, player sees their normal view.

local _v_saRealCFrame = nil
local _v_saSnapped = false
local _v_saSnappedThisFrame = false  -- persists through Heartbeat (cleared next frame)
local _v_saBowSnapHold = 0     -- frames to keep camera snapped after bow release
local _v_saBowWasDrawing = false -- track bow draw→release transition
local _v_saBowWasHeld = false -- Xeno fallback when FustCombat state is unavailable
local _v_saBowTargetDir = nil    -- (Vector3) dir override for bow remote hook
local _v_saBowTargetOrigin = nil  -- (Vector3) origin override for bow remote hook
local _v_saGunPeekDir = nil      -- (Vector3) dir override for gun manipulation hook
local _v_saGunPeekOrigin = nil   -- (Vector3) peek origin override for gun manipulation hook


-- bow state tables must be declared BEFORE the silent-aim code below reads
-- them (_v_saIsFiring / camera snap / remote hook). Declaring them after left
-- those readers hitting a global nil and silently breaking bow SA.
_xeno.bowCombatState = nil  -- FustCombat state {drawStart, drawing, ...}
_xeno.bowConstants   = nil  -- {DRAW_TIME, SHOT_GAP, GRAVITY, ...}
_xeno.bowOriginals   = nil  -- saved originals

-- == Firing state tracker (v7.6) ==
local _v_saFiring = _G.__saFiringState or { held = false, last = 0 }
_G.__saFiringState = _v_saFiring
if not _G.__saInputBound then
	_G.__saInputBound = true
	uis.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			_v_saFiring.held = true; _v_saFiring.last = tick()
		end
	end)
	uis.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			_v_saFiring.held = false
			_v_saFiring.last = tick()  -- grace period starts on release too (for bows)
		end
	end)
end

local function _v_saIsFiring()
	if not _xeno.silentAim.shotOnly then return true end
	if _v_saFiring.held then return true end
	-- bow drawing state: FustCombat sets drawing=true while bow is drawn
	if _xeno.bowCombatState and _xeno.bowCombatState.drawing then return true end
	-- snap hold active: bow just released, keep snapping for a few frames
	if _v_saBowSnapHold > 0 then return true end
	return (tick() - _v_saFiring.last) < 0.2 -- 200ms grace after release
end

-- == Per-gun cooldown (v7.6) ==
local _v_saGunCooldownAt = {}

local function saGetEquippedGunId()
	local char = lp.Character
	if not char then return nil end
	for _, child in ipairs(char:GetChildren()) do
		if child:IsA("Tool") then
			local id = child:GetAttribute("ItemId")
			if id and _v_saBulletSpeeds[id] then return id end
		end
	end
	return nil
end

local function _v_saGunCanSnap()
	if _xeno.silentAim.gunCooldown <= 0 then return true end
	local id = saGetEquippedGunId()
	if not id then return true end
	local now = tick()
	if (_v_saGunCooldownAt[id] or 0) + _xeno.silentAim.gunCooldown > now then return false end
	_v_saGunCooldownAt[id] = now
	return true
end

-- === HOW FUST GUN CODE WORKS ===
-- The gun runs on RenderStepped, NOT Heartbeat:
--   CamUndo  @ Camera.Value - 1  (priority ~99)  — undo recoil
--   CamApply @ Camera.Value + 1  (priority ~101) — re-apply recoil
--   STEP     @ Camera.Value + 3  (priority ~103) — main gun step (reads camera, fires bullets)
--
-- The STEP function reads workspace.CurrentCamera.CFrame at the START,
-- uses it for bullet direction (lastCF.LookVector), and fires.
--
-- So we need:
--   SNAP at priority 102 (after CamApply, before STEP reads camera)
--   RESTORE at priority 104 (after STEP has read and fired)
--
-- This is why priority 1 restore never worked — it restored BEFORE the gun even ran!

local function _v_saLockActive()
	local lk = flags["sa_lock"]
	if lk and (lk.Mode == "Always" or lk.mode == "always") then
		return true
	end
	return lk ~= nil and (lk.Toggled == true or lk.active == true)
end

local _v_SA_SNAP_PRIORITY = Enum.RenderPriority.Camera.Value + 2    -- 102: after recoil, before gun reads
local _v_SA_RESTORE_PRIORITY = Enum.RenderPriority.Camera.Value + 4 -- 104: after gun fires

-- randomized bind names (v7.6) — pinned in _G so re-exec replaces instead of stacking
if not _G.__saSnapName then
	_G.__saSnapName    = "s_" .. tostring(mathrandom(1e6, 9e6))
	_G.__saRestoreName = "r_" .. tostring(mathrandom(1e6, 9e6))
end
local saSnapName    = _G.__saSnapName
local saRestoreName = _G.__saRestoreName

run:BindToRenderStep(saSnapName, _v_SA_SNAP_PRIORITY, function()
	_v_saSnapped = false; _v_saRealCFrame = nil; _v_saSnappedThisFrame = false
	_xeno.silentAim.snapTargetScreen = nil
	_v_saManipBeginFrame()

	-- detect bow draw→release BEFORE _v_saIsFiring check so _v_saBowSnapHold
	-- is set in time for _v_saIsFiring() to see it on the release frame
	local isBow = saIsEquippedBow()
	if isBow and _xeno.bowCombatState then
		local drawing = _xeno.bowCombatState.drawing
		if _v_saBowWasDrawing and not drawing then
			-- just released the draw — bow fires this frame or next
			_v_saBowSnapHold = 5
		end
		_v_saBowWasDrawing = drawing or false
	elseif isBow and _xeno.isXeno then
		-- Xeno has no useful filtergc/hookfunction for C closures; track input
		-- draw/release and hold the camera snap across the release frame.
		if _v_saBowWasHeld and not _v_saFiring.held then _v_saBowSnapHold = 5 end
		_v_saBowWasHeld = _v_saFiring.held
		_v_saBowWasDrawing = _v_saFiring.held
	else
		_v_saBowWasHeld = false
		_v_saBowWasDrawing = false
	end

	if not _xeno.silentAim.enabled or not _v_saLockActive() then return end

	local camera = ws.CurrentCamera
	if not camera then return end

	-- find target ONCE per frame (reused by snapline + snap)
	local targetPos, targetModel, targetBone = findSilentTarget()

	-- snapline: update screen pos even when not firing
	if _xeno.silentAim.snapline and targetPos then
		local sp, onScreen = camera:WorldToViewportPoint(targetPos)
		_xeno.silentAim.snapTargetScreen = onScreen and vec2(sp.X, sp.Y) or nil
	end

	if not _v_saIsFiring() and not _xeno.autoShoot.enabled then return end
	if not _v_saGunCanSnap() then return end
	if not targetPos then return end

	_v_saRealCFrame = camera.CFrame
	local origin = camera.CFrame.Position

	-- bullet manipulation v4: binary-search peek + budget + cache
	origin = _v_saManipResolve(origin, targetPos, targetModel)

	if (targetPos - origin).Magnitude < 0.05 then return end


	-- gravity compensation moved to findSilentTarget() — applies to ALL weapons now

	-- snap camera: peek origin if available, otherwise player's real position
	local ok = pcall(function() camera.CFrame = CFrame.lookAt(origin, targetPos) end)
	_v_saSnapped = ok
	_v_saSnappedThisFrame = ok  -- persists through Heartbeat for autoshoot

	-- snapline: update with snapped target pos (more accurate during fire)
	if ok and _xeno.silentAim.snapline then
		local sp, onScreen = camera:WorldToViewportPoint(targetPos)
		if onScreen then
			_xeno.silentAim.snapTargetScreen = vec2(sp.X, sp.Y)
		end
	end

	-- bow remote hook: store target dir so the hook can override FireServer args
	-- this is the REAL fix — camera snap is visual only; the hook redirects the arrow
	if ok and isBow then
		_v_saBowTargetDir = (targetPos - origin).Unit
		_v_saBowTargetOrigin = origin
	end

	-- gun manipulation hook: when we have a peek origin, store dir so the
	-- FireServer hook can spoof data.origin + data.dir on the gun's Shoot call.
	-- Without this the gun sends origin=muzzle(below wall), server raycasts
	-- from there and hits the wall even though we disabled CanQuery client-side.
	if ok and not isBow and _xeno.silentAim.manipulation and _v_saManipPeekOrigin then
		_v_saGunPeekDir = (targetPos - origin).Unit
		_v_saGunPeekOrigin = origin  -- already the peek point (returned by _v_saManipResolve)
	else
		_v_saGunPeekDir = nil
		_v_saGunPeekOrigin = nil
	end
end)

run:BindToRenderStep(saRestoreName, _v_SA_RESTORE_PRIORITY, function()
	-- bow: DON'T restore camera while drawing or during snap hold
	-- The bow fires on InputEnded (before RenderStepped), so the camera
	-- must STAY snapped between frames for the arrow to go to the target.
	local isBow = saIsEquippedBow()
	if isBow and _v_saSnapped then
		local drawing = _xeno.bowCombatState and _xeno.bowCombatState.drawing
		if drawing or _v_saBowSnapHold > 0 then
			if _v_saBowSnapHold > 0 then _v_saBowSnapHold = _v_saBowSnapHold - 1 end
			-- DON'T restore camera — keep it aimed at target
			-- still restore manipulation parts though
			saManipRestore()
			return
		end
	end

	-- restore camera (normal guns, or bow after snap hold expires)
	if _v_saSnapped and _v_saRealCFrame then
		local camera = ws.CurrentCamera
		if camera then pcall(function() camera.CFrame = _v_saRealCFrame end) end
	end
	_v_saSnapped = false; _v_saRealCFrame = nil
	-- restore CanQuery on any parts we disabled this frame
	saManipRestore()
end)

print("[Vault SA] ready")

-- == Bow SA remote hook (v9.1) ==
-- The bow's fire() runs from InputBegan BEFORE our RenderStepped snap,
-- so camera-snap alone can't redirect arrows. This hook intercepts the
-- Shoot:FireServer call and replaces dir/origin with our SA target.
if not _G.__vaultShootHooked then
	task.spawn(function()
		local shootRemote = game:GetService("ReplicatedStorage")
			:WaitForChild("Fust", 10)
		if shootRemote then
			shootRemote = shootRemote:WaitForChild("Remotes", 10)
		end
		if shootRemote then
			shootRemote = shootRemote:WaitForChild("Shoot", 10)
		end
		if not shootRemote then
			warn("[Vault] Shoot hook: not ready")
			return
		end

		local origFS
		if type(_hookfunction) ~= "function" then return end
		origFS = _hookfunction(shootRemote.FireServer, _newcclosure(function(self, data, ...)
			if self == shootRemote
				and type(data) == "table"
				and data.dir
				and not data.draw
				and _xeno.silentAim.enabled
			then
				if saIsEquippedBow() then
					-- ── BOW branch ──────────────────────────────────────────────
					local dir = _v_saBowTargetDir
					local origin = _v_saBowTargetOrigin

					if not dir then
						local tPos = findSilentTarget()
						if tPos then
							local cam = ws.CurrentCamera
							if cam then
								origin = cam.CFrame.Position
								origin = _v_saManipResolve(origin, tPos, nil)
								dir = (tPos - origin).Unit
							end
						end
					end

					if dir then
						data.dir = dir
						if origin then
							local muzzle = (_xeno.bowConstants and _xeno.bowConstants.MUZZLE) or 0.5
							data.origin = origin + dir * muzzle
						end
						_v_saBowTargetDir = nil
						_v_saBowTargetOrigin = nil
					end

				elseif _xeno.silentAim.manipulation and _v_saGunPeekOrigin and _v_saGunPeekDir then
					-- ── GUN manipulation branch ─────────────────────────────────
					-- Spoof origin to the peek point so the server raycasts from
					-- there (above/beside the wall) instead of from the real muzzle.
					-- Without this the server rejects the shot because muzzle→target
					-- is blocked even though we cleared CanQuery client-side.
					local dir = _v_saGunPeekDir
					local origin = _v_saGunPeekOrigin
					local muzzle = 0.5  -- studs forward of origin, matches gun barrel offset
					data.dir    = dir
					data.origin = origin + dir * muzzle
					_v_saGunPeekDir    = nil
					_v_saGunPeekOrigin = nil
				end
			end

			if type(origFS) == "function" then return origFS(self, data, ...) end
			return nil
		end))
		if type(origFS) ~= "function" then
			warn("[Vault] Shoot hook: executor cannot hook FireServer")
			return
		end

		_G.__vaultShootHooked = true
		print("[Vault] Shoot hook ready (bow + gun manip)")
	end)
end

-- == FOV circle render (merged into aim lock RenderStepped above) ==

-- == triggerbot ==

-- triggerbot: fires when crosshair lands on an enemy
_xeno._v_tbLastFire = 0
_xeno._v_tbPendingTarget = nil
_xeno._v_tbPendingTime = 0

local function _v_tbGetCharFromPart(part)
	local anc = part
	while anc and anc ~= ws do
		if anc:FindFirstChildOfClass("Humanoid") then return anc end
		anc = anc.Parent
	end
	return nil
end

local function _v_tbIsEnemy(charModel)
	if not charModel then return false end
	if charModel == lp.Character then return false end
	for _, p in ipairs(vaultGetPlayers()) do
		if p ~= lp and p.Character == charModel then
			if isTeammate(p) then return false end
			local hum = charModel:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then return true end
			return false
		end
	end
	return false
end

bind(run.Heartbeat:Connect(_VLT_NO_VIRT(function()
	if not _xeno.triggerBot.enabled then
		_xeno._v_tbPendingTarget = nil
		return
	end
	-- throttle scan to every 2nd frame (firing still happens on the frame it's queued)
	if _vaultFrame % 2 ~= 0 then return end

	local camera = ws.CurrentCamera
	if not camera then return end
	local char = lp.Character
	if not char then return end

	local now = tick() * 1000
	if now - _xeno._v_tbLastFire < _xeno.triggerBot.cooldown then return end

	local origin = camera.CFrame.Position
	local lookDir = camera.CFrame.LookVector

	-- find enemy along crosshair direction (even behind walls)
	local bestChar, bestDist = nil, mathhuge

	-- scan players
	local tbHeadOnly = _xeno.triggerBot.headOnly
	local tbMaxDist = _xeno.triggerBot.maxDist
	for _, p in ipairs(vaultGetPlayers()) do
		if p == lp then continue end
		local pChar = p.Character
		if not pChar then continue end
		if isTeammate(p) then continue end
		local hum = pChar:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then continue end

		local targetPart = tbHeadOnly and pChar:FindFirstChild("Head") or pChar:FindFirstChild("HumanoidRootPart")
		if not targetPart then continue end

		local toTarget = (targetPart.Position - origin)
		local dist = toTarget.Magnitude
		if tbMaxDist > 0 and dist > tbMaxDist then continue end

		local dot = lookDir:Dot(toTarget.Unit)
		if dot < 0.998 then continue end

		if dist < bestDist then
			bestChar = pChar
			bestDist = dist
		end
	end

	-- scan NPCs
	if npcsFolder then
		for _, model in ipairs(npcsFolder:GetChildren()) do
			if not isNpc(model) then continue end
			local hum = model:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then continue end

			local targetPart = _xeno.triggerBot.headOnly and model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
			if not targetPart then continue end

			local toTarget = (targetPart.Position - origin)
			local dist = toTarget.Magnitude
			if tbMaxDist > 0 and dist > tbMaxDist then continue end

			local dot = lookDir:Dot(toTarget.Unit)
			if dot < 0.998 then continue end

			if dist < bestDist then
				bestChar = model
				bestDist = dist
			end
		end
	end

	if not bestChar then
		_xeno._v_tbPendingTarget = nil
		return
	end

	local targetPart = _xeno.triggerBot.headOnly and bestChar:FindFirstChild("Head") or bestChar:FindFirstChild("HumanoidRootPart")
	if not targetPart then
		_xeno._v_tbPendingTarget = nil
		return
	end

	local tbManip = _xeno.triggerBot.manipulation
	local tbPeekOrigin = origin

	if tbManip then
		-- manipulation: find peek point around walls, snap camera from there
		_v_saManipBeginFrame()
		tbPeekOrigin = _v_saManipResolve(origin, targetPart.Position, bestChar)
		-- if resolve returned the same origin AND there's a wall, can't fire
		if tbPeekOrigin == origin and not saCheckWall(origin, targetPart, bestChar) then
			_xeno._v_tbPendingTarget = nil
			return
		end
	else
		-- no manipulation: wall check — only fire if visible
		if not saCheckWall(origin, targetPart, bestChar) then
			_xeno._v_tbPendingTarget = nil
			return
		end
	end

	if _xeno._v_tbPendingTarget ~= bestChar then
		_xeno._v_tbPendingTarget = bestChar
		_xeno._v_tbPendingTime = now
	end

	if now - _xeno._v_tbPendingTime >= _xeno.triggerBot.delay then
		if tbManip then
			-- snap camera to target from peek origin so the gun reads correct direction
			local cam = ws.CurrentCamera
			local savedCFrame = cam.CFrame
			pcall(function() cam.CFrame = CFrame.lookAt(tbPeekOrigin, targetPart.Position) end)
			_xeno.mouse1Click()
			-- restore camera next frame so player doesn't see the flick
			task.defer(function()
				pcall(function() cam.CFrame = savedCFrame end)
			end)
		else
			_xeno.mouse1Click()
		end
		_xeno._v_tbLastFire = now
		_xeno._v_tbPendingTarget = nil
	end
end)))

-- autoshoot: fires when SA has a locked target and camera is snapped
_xeno._v_asLastFire = 0

bind(run.Heartbeat:Connect(_VLT_NO_VIRT(function()
	if not _xeno.autoShoot.enabled then return end
	if not _xeno.silentAim.enabled then return end
	if not _v_saSnappedThisFrame then return end

	local now = tick() * 1000

	if now - _xeno._v_asLastFire < _xeno.autoShoot.cooldown then return end

	if _xeno.autoShoot.delay > 0 then
		task.delay(_xeno.autoShoot.delay / 1000, function()
			_xeno.mouse1Click()
		end)
		_xeno._v_asLastFire = now
	else
		_xeno.mouse1Click()
		_xeno._v_asLastFire = now
	end
end)))

-- == teardown ==

table.insert(teardown.callbacks, function()
	pcall(function() run:UnbindFromRenderStep(saSnapName) end)
	pcall(function() run:UnbindFromRenderStep(saRestoreName) end)
	saManipRestore() -- restore any disabled CanQuery parts
	if _xeno.silentAim.fovCircle then pcall(function() _xeno.silentAim.fovCircle:Remove() end) end
	if _xeno.silentAim.snapLine then pcall(function() _xeno.silentAim.snapLine:Remove() end) end
end)



-- ==================================================================
-- ==================================================================
-- // farm aura — silent aim at nearest resource node
-- Strategy: single surface raycast from HRP toward WeakSpot (or center).
-- No camera movement. No pos clamping. No fallbacks that send garbage.
-- WeakSpot crit: server checks (pos - WeakSpot).Magnitude <= 2.
-- We raycast directly at WeakSpot so result.Position lands inside it.
-- Fresh nodes (WeakSpot=nil): raycast at PrimaryPart for a normal hit.
-- If the raycast misses entirely → skip this tick, try again next swing.
-- ==================================================================

local _v_Remotes_Swing = nil
task.spawn(function()
	local rs = game:GetService("ReplicatedStorage")
	local fust = rs:WaitForChild("Fust", 15)
	local remotes = fust and fust:WaitForChild("Remotes", 15)
	_v_Remotes_Swing = remotes and remotes:WaitForChild("Swing", 15) or nil
end)

_xeno.farmAura = {
	enabled   = false,
	hold      = false,
	range     = 12,
	cooldown  = 0.4,
	autoCooldown = true,
	skipCactus   = true,
}

local _v_itemsDef = nil
task.spawn(function()
	local rs = game:GetService("ReplicatedStorage")
	local fust = rs:WaitForChild("Fust", 15)
	local mod = fust and (fust:FindFirstChild("Items") or fust:WaitForChild("Items", 15))
	local ok, req = _xeno.safeRequire(mod)
	if ok and type(req) == "table" then _v_itemsDef = req end
end)

local _v_farmDebounce = false
local _v_farmLastFire = 0

local function _v_toolDefFor(tool)
	if not (_v_itemsDef and tool) then return nil end
	local want = tool.Name:lower():gsub("%W", "")
	for _, def in pairs(_v_itemsDef) do
		if type(def) == "table" and type(def.name) == "string"
			and def.name:lower():gsub("%W", "") == want then
			return def
		end
	end
	return nil
end

local function _v_toolCooldown()
	if not _xeno.farmAura.autoCooldown then return _xeno.farmAura.cooldown end
	local char = lp.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	local def = _v_toolDefFor(tool)
	if def then
		return mathmax(
			(tonumber(def.gatherCooldown) or tonumber(def.cooldown) or _xeno.farmAura.cooldown) + 0.02,
			0.05
		)
	end
	return _xeno.farmAura.cooldown
end

local function _v_getFarmTarget()
	local nodesFolder = ws:FindFirstChild("Nodes")
	if not nodesFolder then return nil end
	local char = lp.Character
	if not char then return nil end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local rootPos = root.Position
	local bestNode, bestDist = nil, mathhuge
	for _, node in ipairs(nodesFolder:GetChildren()) do
		if _xeno.farmAura.skipCactus and node.Name == "Cactus" then continue end
		if node:GetAttribute("Depleted") == true then continue end
		local hp = node:GetAttribute("Hp")
		if hp and hp <= 0 then continue end
		local primary = node.PrimaryPart
		if not primary then continue end
		local dist = (primary.Position - rootPos).Magnitude
		if dist < bestDist and dist <= _xeno.farmAura.range then
			bestDist = dist
			bestNode = node
		end
	end
	return bestNode
end

local _v_nodeRayParams = RaycastParams.new()
_v_nodeRayParams.FilterType = Enum.RaycastFilterType.Include

local farmConn = bind(run.Heartbeat:Connect(_VLT_NO_VIRT(function()
	if not _xeno.farmAura.enabled then return end
	if not _xeno.farmAura.hold then return end
	if _v_farmDebounce then return end

	local now = os.clock()
	local cd = _v_toolCooldown()
	if now - _v_farmLastFire < cd then return end

	local node = _v_getFarmTarget()
	if not node or not node.PrimaryPart then return end

	local char = lp.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	-- aim at WeakSpot when available, otherwise PrimaryPart center
	local wsv = node:GetAttribute("WeakSpot")
	local aimAt = (typeof(wsv) == "Vector3") and wsv or node.PrimaryPart.Position

	-- single raycast from HRP toward the aim point, include-filter the node only
	_v_nodeRayParams.FilterDescendantsInstances = { node }
	local dir = aimAt - root.Position
	local result = ws:Raycast(root.Position, dir.Unit * (dir.Magnitude + 4), _v_nodeRayParams)

	-- if the ray didn't hit the node at all, skip this tick entirely
	-- (node may be obscured or we're out of reach — try again next cooldown)
	if not result then return end

	-- server rejects pos > 6 studs from HRP; if we're somehow that far just skip
	if (result.Position - root.Position).Magnitude > 6 then return end

	-- lock debounce and fire
	_v_farmDebounce = true
	_v_farmLastFire = now

	-- send WeakSpot pos directly — server crit check is (pos - WeakSpot).Magnitude <= 2
	-- but only if wsv is also within the server's 6-stud HRP gate, otherwise fall back
	local sendPos
	if typeof(wsv) == "Vector3" and (wsv - root.Position).Magnitude <= 5.8 then
		sendPos = wsv
	else
		sendPos = result.Position
	end

	local swingRemote = _v_Remotes_Swing
	if not swingRemote then return end
	swingRemote:FireServer({ target = result.Instance, pos = sendPos })

	task.delay(cd, function()
		_v_farmDebounce = false
	end)
end)))


-- Bow Mods — ACTIVE (testing detection; source marked it detected)
-- // bow mods — FustCombat state table manipulation (UD: mem scan)
-- // charge = (os.clock() - drawStart) / DRAW_TIME
-- // → set drawStart far in past = instant full charge
-- // constants table has LIFE, AIM_ACTION etc (use those as extra
-- // keys so filtergc grabs the REAL table, not Luraph copies)
-- ==================================================================

_xeno.bowMods = {
	enabled       = false,
	instantCharge = true,
	fastShot      = false,   -- remove shot gap + lastShot cooldown
	noGravity     = false,   -- zero arrow gravity
	infAmmo       = false,   -- force arrow count client-side
}
-- bowCombatState / bowConstants / bowOriginals are declared before the
-- silent-aim section above (they are read there, before this point).

local function _v_findBowState()
	local ok, r = pcall(_filtergc, "table", {
		Keys = {"drawStart", "drawing", "shotId", "wantDraw"}
	}, false)
	if not ok or not r then return nil end
	-- pick the one that has counts sub-table (FustCombat state, not Luraph stub)
	for _, t in ipairs(r) do
		if type(t.counts) == "table" then return t end
	end
	for _, t in ipairs(r) do
		if type(t.drawStart) == "number" and t.drawing ~= nil then
			return t
		end
	end
	return nil
end

local function _v_findBowConstants()
	local ok, r = pcall(_filtergc, "table", {
		Keys = {"DRAW_TIME", "SHOT_GAP", "GRAVITY", "LIFE", "AIM_ACTION", "FOV_DRAWN"}
	}, false)
	if ok and r then
		-- require the number fields to actually exist — partial matches
		-- (loose executor key-matching) made the old [1] slot concat nil
		for _, t in ipairs(r) do
			if type(t.DRAW_TIME) == "number" and type(t.GRAVITY) == "number" and type(t.SHOT_GAP) == "number" then
				return t
			end
		end
	end
	return nil
end

local function _v_saveBowOriginals()
	if _xeno.bowConstants then
		_xeno.bowOriginals = {
			DRAW_TIME    = _xeno.bowConstants.DRAW_TIME,
			MIN_DRAW     = _xeno.bowConstants.MIN_DRAW,
			SHOT_GAP     = _xeno.bowConstants.SHOT_GAP,
			REDRAW_GAP   = _xeno.bowConstants.REDRAW_GAP,
			GRAVITY      = _xeno.bowConstants.GRAVITY,
			MIN_CHARGE   = _xeno.bowConstants.MIN_CHARGE,
			FIRE_BUFFER  = _xeno.bowConstants.FIRE_BUFFER,
		}
	end
end

local function restoreBowOriginals()
	if _xeno.bowOriginals and _xeno.bowConstants then
		for k, v in pairs(_xeno.bowOriginals) do
			_xeno.safeTableWrite(_xeno.bowConstants, k, v)
		end
	end
end

-- background scanner: filtergc OFF the render thread (every ~4s)
task.spawn(function()
	while true do
		task.wait(4)
		-- gated on bowMods only (not silentAim) so this periodic filtergc walk
		-- stays off until you enable Bow Mods — keeps the detection test to one
		-- variable. (Source notes gun mods avoid periodic walks on purpose.)
		if not _xeno.bowMods.enabled then continue end
		if not _xeno.bowCombatState then
			_xeno.bowCombatState = _v_findBowState()
		end
		if _xeno.bowCombatState and not _xeno.bowConstants then
			_xeno.bowConstants = _v_findBowConstants()
			if _xeno.bowConstants then
				_v_saveBowOriginals()
				print("[Vault] Bow mods ready")
			end
		end
	end
end)

bind(run.Heartbeat:Connect(_VLT_NO_VIRT(function()
	if not _xeno.bowMods.enabled or not _xeno.bowCombatState then return end

	-- instant charge: set drawStart far in past when drawing
	if _xeno.bowMods.instantCharge and _xeno.bowCombatState.drawing then
		_xeno.safeTableWrite(_xeno.bowCombatState, "drawStart", os.clock() - 10)
	end

	-- rapid shot: reset lastShot so cooldown is always expired + tweak constants
	if _xeno.bowMods.fastShot then
		_xeno.safeTableWrite(_xeno.bowCombatState, "lastShot", -mathhuge)
		if _xeno.bowConstants then
			_xeno.safeTableWrite(_xeno.bowConstants, "SHOT_GAP", 0.05)
			_xeno.safeTableWrite(_xeno.bowConstants, "REDRAW_GAP", 0.01)
			_xeno.safeTableWrite(_xeno.bowConstants, "FIRE_BUFFER", 0.01)
			_xeno.safeTableWrite(_xeno.bowConstants, "MIN_DRAW", 0.01)
			_xeno.safeTableWrite(_xeno.bowConstants, "MIN_CHARGE", 0.01)
		end
	elseif _xeno.bowOriginals and _xeno.bowConstants then
		_xeno.safeTableWrite(_xeno.bowConstants, "SHOT_GAP", _xeno.bowOriginals.SHOT_GAP)
		_xeno.safeTableWrite(_xeno.bowConstants, "REDRAW_GAP", _xeno.bowOriginals.REDRAW_GAP)
		_xeno.safeTableWrite(_xeno.bowConstants, "FIRE_BUFFER", _xeno.bowOriginals.FIRE_BUFFER)
		_xeno.safeTableWrite(_xeno.bowConstants, "MIN_DRAW", _xeno.bowOriginals.MIN_DRAW)
		_xeno.safeTableWrite(_xeno.bowConstants, "MIN_CHARGE", _xeno.bowOriginals.MIN_CHARGE)
	end

	-- no gravity
	if _xeno.bowConstants then
		if _xeno.bowMods.noGravity then
			_xeno.safeTableWrite(_xeno.bowConstants, "GRAVITY", 0)
		elseif _xeno.bowOriginals then
			_xeno.safeTableWrite(_xeno.bowConstants, "GRAVITY", _xeno.bowOriginals.GRAVITY)
		end
	end

	-- inf ammo: keep arrow count high CLIENT-SIDE only
	-- NOTE: server tracks real arrow count independently — once real arrows
	-- hit 0 on the server, damage stops registering even though client keeps
	-- firing. This only bypasses the client-side "no ammo" block + HUD display.
	if _xeno.bowMods.infAmmo and type(_xeno.bowCombatState.counts) == "table" then
		local ammoKey = "wooden_arrow"
		if type(_xeno.bowCombatState.bowDef) == "table" and _xeno.bowCombatState.bowDef.ammo then
			ammoKey = _xeno.bowCombatState.bowDef.ammo
		end
		_xeno.safeTableWrite(_xeno.bowCombatState.counts, ammoKey, 999)
		-- also reset pendingSpent so HUD doesn't flicker
		if type(_xeno.bowCombatState.pendingSpent) == "number" then
			_xeno.safeTableWrite(_xeno.bowCombatState, "pendingSpent", 0)
			_xeno.safeTableWrite(_xeno.bowCombatState, "lastSpentAt", os.clock())
		end
	end
end)))

table.insert(teardown.callbacks, function()
	restoreBowOriginals()
end)

-- ==================================================================
-- end Bow Mods impl
-- // freecam — scriptable camera + WASD fly (UD: no hook, CFrame only)
-- ==================================================================

_xeno.freecam = { enabled = false, speed = 1 }
local _v_fcSaved = {}
_v_fcYaw, fcPitch = 0, 0
local _v_fcControls = nil  -- PlayerModule's Controls object (stock Roblox API)
_xeno._v_fcBodyCF = nil    -- body CFrame pinned while freecam is on (no Anchored)

-- grab the stock ControlModule's Controls object once. This is the same
-- object Roblox's own UI (chat box focus, menus) calls :Disable()/:Enable()
-- on to stop WASD from feeding the Humanoid — no hook, no metamethod write,
-- just the game's own published API. Disabling it stops the real character
-- from walking while we fly the camera with our own WASD reader below.
-- NEVER uses WaitForChild here — a toggle can replay its saved "enabled"
-- state (and fire this synchronously) while the menu itself is still being
-- built, and a yield at that point would stall the rest of the menu build.
local function fcGetControls()
	if _v_fcControls then return _v_fcControls end
	local ok, controls = pcall(function()
		local playerScripts = lp:FindFirstChild("PlayerScripts")
		if not playerScripts then return nil end
		local playerModuleScript = playerScripts:FindFirstChild("PlayerModule")
		if not playerModuleScript then return nil end
		local okModule, playerModule = _xeno.safeRequire(playerModuleScript)
		if not okModule or type(playerModule) ~= "table" then return nil end
		return playerModule:GetControls()
	end)
	if ok and controls then _v_fcControls = controls end
	return ok and controls or nil
end

-- entire bodies are pcall-wrapped: these can run synchronously from a
-- toggle restoring saved state while the menu is still under construction,
-- so nothing in here is allowed to throw past this function and abort the
-- rest of the menu build.
local function fcEnable()
	pcall(function()
		local cam = ws.CurrentCamera
		if cam then
			_v_fcSaved.camType = cam.CameraType
			local look = cam.CFrame.LookVector
			_v_fcYaw   = mathatan2(-look.X, -look.Z)
			fcPitch = mathasin(mathclamp(look.Y, -1, 1))
		end
		_v_fcSaved.pos = nil
		-- NO hrp.Anchored — that gets detected by server
		-- disable stock WASD->Humanoid movement so the real body stays put
		-- while we fly the camera (prevents the body visibly walking toward
		-- whatever direction the camera flies)
		local controls = fcGetControls()
		if controls then pcall(function() controls:Disable() end) end
		-- zero any residual MoveDirection immediately so the body doesn't
		-- keep sliding on whatever velocity it already had
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then pcall(function() hum:Move(vec3(0, 0, 0), false) end) end
		-- pin the body in place — Controls:Disable() alone only stops WASD;
		-- gravity still simulates, so flying far/long still lets the body
		-- fall/slide before you get back. Heartbeat below holds this CFrame
		-- every frame (no Anchored write) until freecam is turned off.
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp then _xeno._v_fcBodyCF = hrp.CFrame end
	end)
end

local function fcDisable()
	pcall(function()
		local cam = ws.CurrentCamera
		if cam and _v_fcSaved.camType then cam.CameraType = _v_fcSaved.camType end
		uis.MouseBehavior = Enum.MouseBehavior.Default
		-- restore stock WASD->Humanoid movement
		local controls = fcGetControls()
		if controls then pcall(function() controls:Enable() end) end
		-- release the body pin
		_xeno._v_fcBodyCF = nil
	end)
end

-- hold the body perfectly still while freecam is on: restore the pinned
-- CFrame and zero velocity every frame so gravity/physics/pushes can't
-- move it, without ever touching the Anchored property.
bind(run.Heartbeat:Connect(_VLT_NO_VIRT(function()
	if not _xeno.freecam.enabled or not _xeno._v_fcBodyCF then return end
	local char = lp.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	hrp.CFrame = _xeno._v_fcBodyCF
	hrp.AssemblyLinearVelocity = vec3(0, 0, 0)
	hrp.AssemblyAngularVelocity = vec3(0, 0, 0)
end)))

-- if the character respawns while freecam is still on, re-pin to the new
-- spawn position instead of trying to hold a stale/dead CFrame
bind(lp.CharacterAdded:Connect(function(char)
	if not _xeno.freecam.enabled then return end
	task.wait(0.5)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp then _xeno._v_fcBodyCF = hrp.CFrame end
end))

bind(run.RenderStepped:Connect(_VLT_NO_VIRT(function(dt)
	if not _xeno.freecam.enabled then return end
	local cam = ws.CurrentCamera
	if not cam then return end
	cam.CameraType = Enum.CameraType.Scriptable
	uis.MouseBehavior = Enum.MouseBehavior.LockCenter

	-- mouse look
	local md = uis:GetMouseDelta()
	_v_fcYaw   = _v_fcYaw   - md.X * 0.003
	fcPitch = mathclamp(fcPitch - md.Y * 0.003, -mathrad(89), mathrad(89))

	local rotation = CFrame.Angles(0, _v_fcYaw, 0) * CFrame.Angles(fcPitch, 0, 0)

	-- movement (Shift=up, Ctrl=down)
	local spd = _xeno.freecam.speed * 60 * dt
	local mv = vec3(0, 0, 0)
	local flatLook  = CFrame.Angles(0, _v_fcYaw, 0).LookVector
	local flatRight = CFrame.Angles(0, _v_fcYaw, 0).RightVector
	if uis:IsKeyDown(Enum.KeyCode.W) then mv = mv + flatLook end
	if uis:IsKeyDown(Enum.KeyCode.S) then mv = mv - flatLook end
	if uis:IsKeyDown(Enum.KeyCode.A) then mv = mv - flatRight end
	if uis:IsKeyDown(Enum.KeyCode.D) then mv = mv + flatRight end
	if uis:IsKeyDown(Enum.KeyCode.LeftShift) then mv = mv + vec3(0, 1, 0) end
	if uis:IsKeyDown(Enum.KeyCode.LeftControl) then mv = mv - vec3(0, 1, 0) end
	if mv.Magnitude > 0 then mv = mv.Unit * spd end

	local pos = _v_fcSaved.pos or cam.CFrame.Position
	pos = pos + mv
	_v_fcSaved.pos = pos
	cam.CFrame = CFrame.new(pos) * rotation
end)))

table.insert(teardown.callbacks, function()
	if _xeno.freecam.enabled then fcDisable() end
end)


-- ==================================================================
-- // zoom v2 — smooth FOV lerp (UD: only writes Camera.FieldOfView,
-- //   never touches gunState — the old version wrote gunState.FovTarget
-- //   + gunState.ads which the AC hooks detected)
-- ==================================================================

-- capture the game's base FOV once
zoom._origFov = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70

-- smooth FOV lerp: only writes Camera.FieldOfView while zoom.active is true.
-- On activate we snapshot the camera's current FOV (_preFov) so we can
-- restore it on release — this way ADS and game scopes aren't fought.
bind(run.RenderStepped:Connect(_VLT_NO_VIRT(function(dt)
	if not zoom.enabled or not zoom.active then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	-- first frame of activation: snapshot the FOV the game had
	if not zoom._cur then
		zoom._preFov = cam.FieldOfView
		zoom._cur = cam.FieldOfView
	end
	local target = zoom.fov
	zoom._cur = zoom._cur + (target - zoom._cur) * mathclamp(dt * zoom.speed, 0, 1)
	if mathabs(target - zoom._cur) < 0.05 then zoom._cur = target end
	cam.FieldOfView = zoom._cur
end)))

-- keybind active state is driven by the Atlanta :keybind() widget
-- (hold / toggle / always handled natively by the UI library)
-- "Always" mode: zoom stays active whenever the toggle is on
bind(run.Heartbeat:Connect(function()
	if not zoom.enabled then return end
	local kb = flags["zoom_keybind"]
	if kb and (kb.Mode == "Always" or kb.mode == "always") then
		zoom.active = true
	end
end))

table.insert(teardown.callbacks, function()
	zoom.enabled = false
	zoom.active = false
	pcall(function() workspace.CurrentCamera.FieldOfView = zoom._origFov end)
end)

-- ==================================================================
-- // third person — Scriptable camera with manual mouse look
-- ==================================================================

_xeno.thirdPerson = {
	enabled = false,
	distance = 10,       -- studs behind character
	heightOffset = 2.5,  -- studs above character pivot
	_yaw = 0,            -- horizontal angle (radians)
	_pitch = 0,          -- vertical angle (radians), clamped
	_bodyShown = false,
	_origCamType = nil,
	_sensitivity = 0.003, -- mouse sensitivity (radians per pixel)
}

-- mouse delta tracking for manual look
_xeno._v_tp3InputConn = nil
do
	local uis = game:GetService("UserInputService")
	_xeno._v_tp3InputConn = uis.InputChanged:Connect(function(input)
		if not _xeno.thirdPerson.enabled then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = input.Delta
			_xeno.thirdPerson._yaw   = _xeno.thirdPerson._yaw   - delta.X * _xeno.thirdPerson._sensitivity
			_xeno.thirdPerson._pitch = mathclamp(
				_xeno.thirdPerson._pitch - delta.Y * _xeno.thirdPerson._sensitivity,
				-mathrad(80), mathrad(80)
			)
		end
	end)
end

-- use RenderStepped:Connect (not BindToRenderStep — named binds get cleared)
local _v_tp3RayParams = RaycastParams.new()
_v_tp3RayParams.FilterType = Enum.RaycastFilterType.Exclude
_xeno._v_tp3RenderConn = nil

_xeno._v_tp3RenderConn = run.RenderStepped:Connect(_VLT_NO_VIRT(function()
	-- fast path: feature off AND already restored -- skip every lookup
	-- below entirely instead of doing char/hrp/camera fetches on every
	-- single frame for a feature that's off almost all the time
	if not _xeno.thirdPerson.enabled and not _xeno.thirdPerson._bodyShown then return end

	local char = lp.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	-- re-fetch camera every frame (it gets destroyed/recreated on respawn)
	local currentCam = workspace.CurrentCamera
	if not currentCam then return end

	if not _xeno.thirdPerson.enabled then
		-- restore when toggled off
		if _xeno.thirdPerson._bodyShown then
			for _, part in ipairs(char:GetChildren()) do
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = 1
				end
			end
			_xeno.thirdPerson._bodyShown = false
			if _xeno.thirdPerson._origCamType then
				currentCam.CameraType = _xeno.thirdPerson._origCamType
				_xeno.thirdPerson._origCamType = nil
			end
			-- restore mouse behavior
			if _xeno.thirdPerson._origMouseBehavior then
				uis.MouseBehavior = _xeno.thirdPerson._origMouseBehavior
				_xeno.thirdPerson._origMouseBehavior = nil
			end
		end
		return
	end

	-- lock mouse to center for camera control
	if not _xeno.thirdPerson._origMouseBehavior then
		_xeno.thirdPerson._origMouseBehavior = uis.MouseBehavior
	end
	uis.MouseBehavior = Enum.MouseBehavior.LockCenter

	-- take full camera control so the engine can't override us
	if currentCam.CameraType ~= Enum.CameraType.Scriptable then
		_xeno.thirdPerson._origCamType = currentCam.CameraType
		-- seed yaw/pitch from current camera direction
		local look = currentCam.CFrame.LookVector
		_xeno.thirdPerson._yaw   = mathatan2(-look.X, -look.Z)
		_xeno.thirdPerson._pitch = mathasin(mathclamp(look.Y, -1, 1))
		currentCam.CameraType = Enum.CameraType.Scriptable
	end

	-- make character body visible (game hides it for first person)
	for _, part in ipairs(char:GetChildren()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			part.LocalTransparencyModifier = 0
		end
	end
	_xeno.thirdPerson._bodyShown = true

	-- compute camera direction from yaw/pitch
	local cy, sy = mathcos(_xeno.thirdPerson._yaw), mathsin(_xeno.thirdPerson._yaw)
	local cp, sp = mathcos(_xeno.thirdPerson._pitch), mathsin(_xeno.thirdPerson._pitch)
	local lookDir = Vector3.new(sy * cp, -sp, cy * cp) -- forward direction

	local targetPos = hrp.Position + Vector3.new(0, _xeno.thirdPerson.heightOffset, 0)
	local camPos = targetPos + lookDir * _xeno.thirdPerson.distance  -- behind character

	-- raycast so we don't clip through walls
	_v_tp3RayParams.FilterDescendantsInstances = { char }
	local ray = workspace:Raycast(targetPos, camPos - targetPos, _v_tp3RayParams)
	if ray then
		camPos = ray.Position + (targetPos - camPos).Unit * 0.5
	end

	currentCam.CFrame = CFrame.new(camPos, targetPos)
end))

table.insert(teardown.callbacks, function()
	_xeno.thirdPerson.enabled = false
	if _xeno._v_tp3RenderConn then _xeno._v_tp3RenderConn:Disconnect(); _xeno._v_tp3RenderConn = nil end
	if _xeno._v_tp3InputConn then _xeno._v_tp3InputConn:Disconnect(); _xeno._v_tp3InputConn = nil end
	-- restore camera type and body
	if _xeno.thirdPerson._origCamType then
		pcall(function() workspace.CurrentCamera.CameraType = _xeno.thirdPerson._origCamType end)
	end
	local char = lp.Character
	if char then
		for _, part in ipairs(char:GetChildren()) do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 1
			end
		end
	end
end)

-- ==================================================================
-- ==================================================================

-- ==================================================================
-- // speed boost — WalkSpeed override (UD: keep subtle, < 1.5x)
-- ==================================================================

local speedBoost = { enabled = false, speed = 20, origSpeed = nil, mode = "walkspeed" }
-- mode "walkspeed": classic WalkSpeed override (detectable on high values)
-- mode "cframe": nudge CFrame each frame for extra speed (subtler)
-- cframe mode covers the whole 0-25 range: above base walk (16) it adds
-- CFrame movement, below base walk it CLAMPS WalkSpeed down instead
-- (CFrame can only add movement, not subtract — no nudge can slow you).

-- restore the humanoid's real WalkSpeed (shared by every disable path)
local function sbRestore()
	if speedBoost.origSpeed then
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = speedBoost.origSpeed end
		speedBoost.origSpeed = nil
	end
end

bind(run.Heartbeat:Connect(_VLT_NO_VIRT(function(dt)
	if not speedBoost.enabled then return end
	local char = lp.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	-- capture the true WalkSpeed once (both modes touch WalkSpeed in some way)
	if not speedBoost.origSpeed then speedBoost.origSpeed = hum.WalkSpeed end

	if speedBoost.mode == "cframe" then
		-- only act when actually moving (MoveDirection non-zero)
		local moveDir = hum.MoveDirection
		if moveDir.Magnitude < 0.1 then return end
		-- signed offset from base walk (16): negative value = slow down
		local extraSpeed = speedBoost.speed - 16
		if extraSpeed < 0 then
			-- slow: clamp WalkSpeed (1 = really slow, 15 = slightly slow)
			hum.WalkSpeed = speedBoost.speed
		else
			-- fast: add extra displacement on top of normal WalkSpeed
			hrp.CFrame = hrp.CFrame + moveDir.Unit * extraSpeed * dt
		end
	else
		-- walkspeed mode (simple, works for the whole 0-25 range)
		hum.WalkSpeed = speedBoost.speed
	end
end)))

table.insert(teardown.callbacks, function()
	sbRestore()
end)

-- ==================================================================
-- // wallclimb — upward velocity on wall + Space (UD: velocity set)
-- ==================================================================

_xeno.wallClimb = { enabled = false, speed = 40, lastJump = 0, jumpCooldown = 0.15 }
local _v_wcParams = RaycastParams.new()
_v_wcParams.FilterType = Enum.RaycastFilterType.Exclude

bind(run.Heartbeat:Connect(_VLT_NO_VIRT(function(dt)
	if not _xeno.wallClimb.enabled then return end
	if not uis:IsKeyDown(Enum.KeyCode.Space) then return end
	local char = lp.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return end

	_v_wcParams.FilterDescendantsInstances = { char }

	local look = hrp.CFrame.LookVector
	-- check for wall in front (wider check — 4 studs)
	local wallHit = ws:Raycast(hrp.Position, look * 4, _v_wcParams)

	local now = os.clock()

	if wallHit then
		-- wall in front: wall-jump style climbing
		-- reset humanoid state to allow repeated jumps (looks natural to server)
		if now - _xeno.wallClimb.lastJump >= _xeno.wallClimb.jumpCooldown then
			_xeno.wallClimb.lastJump = now
			-- change state to landed so we can jump again
			hum:ChangeState(Enum.HumanoidStateType.Landed)
			task.defer(function()
				-- give upward velocity like a jump
				hrp.AssemblyLinearVelocity = vec3(
					hrp.AssemblyLinearVelocity.X,
					_xeno.wallClimb.speed,
					hrp.AssemblyLinearVelocity.Z
				)
			end)
		end
		-- slow fall while on wall (stick to it between jumps)
		local vel = hrp.AssemblyLinearVelocity
		if vel.Y < -5 then
			hrp.AssemblyLinearVelocity = vec3(vel.X, -5, vel.Z)
		end
	else
		-- no wall — check for ledge to pull up over
		local aheadPos = hrp.Position + look * 3 + vec3(0, 5, 0)
		local ledgeHit = ws:Raycast(aheadPos, vec3(0, -10, 0), _v_wcParams)
		if ledgeHit and now - _xeno.wallClimb.lastJump < 0.5 then
			-- recently climbing + found ledge surface ahead
			local targetY = ledgeHit.Position.Y + 3
			local diff = targetY - hrp.Position.Y
			if diff > -2 and diff < 8 then
				-- boost forward + up to get over the ledge
				hrp.AssemblyLinearVelocity = vec3(
					look.X * 12,
					mathmax(diff * 6, 18),
					look.Z * 12
				)
			end
		end
	end
end)))

-- ==================================================================
-- // target info — floating panel showing looked-at player info
-- ==================================================================

_xeno.targetInfo = {
	enabled = false,
	maxDist = 2000,      -- max detection distance
	updateRate = 0.1,    -- seconds between updates
}

local _v_targetInfoUI = nil  -- ScreenGui reference
local _v_targetInfoFrame = nil

local function _v_buildTargetInfoUI()
	-- ScreenGui
	local sg = Instance.new("ScreenGui")
	sg.Name = "VaultTargetInfo"
	sg.ResetOnSpawn = false
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.DisplayOrder = 100
	sg.Enabled = false
	sg.Parent = coregui
	table.insert(teardown.instances, sg)
	_v_targetInfoUI = sg

	-- main frame — draggable
	local frame = Instance.new("Frame")
	frame.Name = "Panel"
	frame.Size = UDim2.new(0, 220, 0, 78)
	frame.Position = UDim2.new(0.5, -110, 0, 10)
	frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	frame.BackgroundTransparency = 0.15
	frame.BorderSizePixel = 0
	frame.Active = true
	frame.Parent = sg
	_v_targetInfoFrame = frame

	-- manual drag since Frame.Draggable is deprecated
	local dragging, dragStart, startPos
	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	game:GetService("UserInputService").InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(80, 80, 80)
	stroke.Thickness = 1
	stroke.Transparency = 0.3
	stroke.Parent = frame

	-- profile image (left side)
	local pfp = Instance.new("ImageLabel")
	pfp.Name = "PFP"
	pfp.Size = UDim2.new(0, 50, 0, 50)
	pfp.Position = UDim2.new(0, 10, 0, 10)
	pfp.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	pfp.BorderSizePixel = 0
	pfp.Image = ""
	pfp.Parent = frame

	local pfpCorner = Instance.new("UICorner")
	pfpCorner.CornerRadius = UDim.new(1, 0) -- circle
	pfpCorner.Parent = pfp

	local pfpStroke = Instance.new("UIStroke")
	pfpStroke.Color = Color3.fromRGB(100, 100, 100)
	pfpStroke.Thickness = 1
	pfpStroke.Parent = pfp

	-- player name
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "NameLabel"
	nameLabel.Size = UDim2.new(0, 140, 0, 16)
	nameLabel.Position = UDim2.new(0, 68, 0, 8)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = "No Target"
	nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameLabel.TextSize = 14
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
	nameLabel.Parent = frame

	-- health bar background
	local hpBg = Instance.new("Frame")
	hpBg.Name = "HpBg"
	hpBg.Size = UDim2.new(0, 140, 0, 10)
	hpBg.Position = UDim2.new(0, 68, 0, 28)
	hpBg.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	hpBg.BorderSizePixel = 0
	hpBg.Parent = frame

	local hpBgCorner = Instance.new("UICorner")
	hpBgCorner.CornerRadius = UDim.new(0, 3)
	hpBgCorner.Parent = hpBg

	-- health bar fill
	local hpFill = Instance.new("Frame")
	hpFill.Name = "HpFill"
	hpFill.Size = UDim2.new(1, 0, 1, 0)
	hpFill.BackgroundColor3 = Color3.fromRGB(85, 255, 115)
	hpFill.BorderSizePixel = 0
	hpFill.Parent = hpBg

	local hpFillCorner = Instance.new("UICorner")
	hpFillCorner.CornerRadius = UDim.new(0, 3)
	hpFillCorner.Parent = hpFill

	-- health text overlay
	local hpText = Instance.new("TextLabel")
	hpText.Name = "HpText"
	hpText.Size = UDim2.new(1, 0, 1, 0)
	hpText.BackgroundTransparency = 1
	hpText.Text = "100/100"
	hpText.TextColor3 = Color3.fromRGB(255, 255, 255)
	hpText.TextSize = 9
	hpText.Font = Enum.Font.GothamBold
	hpText.TextStrokeTransparency = 0.5
	hpText.Parent = hpBg

	-- weapon + distance line
	local infoLabel = Instance.new("TextLabel")
	infoLabel.Name = "InfoLabel"
	infoLabel.Size = UDim2.new(0, 140, 0, 14)
	infoLabel.Position = UDim2.new(0, 68, 0, 42)
	infoLabel.BackgroundTransparency = 1
	infoLabel.Text = ""
	infoLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	infoLabel.TextSize = 11
	infoLabel.Font = Enum.Font.Gotham
	infoLabel.TextXAlignment = Enum.TextXAlignment.Left
	infoLabel.TextTruncate = Enum.TextTruncate.AtEnd
	infoLabel.Parent = frame

	-- visibility label
	local visLabel = Instance.new("TextLabel")
	visLabel.Name = "VisLabel"
	visLabel.Size = UDim2.new(0, 140, 0, 14)
	visLabel.Position = UDim2.new(0, 68, 0, 56)
	visLabel.BackgroundTransparency = 1
	visLabel.Text = ""
	visLabel.TextSize = 11
	visLabel.Font = Enum.Font.GothamBold
	visLabel.TextXAlignment = Enum.TextXAlignment.Left
	visLabel.Parent = frame

	return sg
end

_v_buildTargetInfoUI()

-- target info update loop
local _v_tiLastTarget = nil
local _v_tiLastUpdate = 0

local tiConn = bind(run.RenderStepped:Connect(_VLT_NO_VIRT(function()
	if not _xeno.targetInfo.enabled then
		if _v_targetInfoUI.Enabled then
			_v_targetInfoUI.Enabled = false
		end
		return
	end

	local now = tick()
	if now - _v_tiLastUpdate < _xeno.targetInfo.updateRate then return end
	_v_tiLastUpdate = now

	local cam = ws.CurrentCamera
	if not cam then return end
	local char = lp.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	-- find player closest to crosshair (works through walls)
	local camCF = cam.CFrame
	local camPos = camCF.Position
	local camLook = camCF.LookVector

	local targetPlr = nil
	local bestDot = 0.985 -- ~10 degree cone

	for _, plr in ipairs(vaultGetPlayers()) do
		if plr == lp then continue end
		local pChar = plr.Character
		if not pChar then continue end
		local pRoot = pChar:FindFirstChild("HumanoidRootPart") or pChar:FindFirstChild("Head")
		if not pRoot then continue end
		local hum = pChar:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then continue end

		local toPlayer = (pRoot.Position - camPos)
		local dist = toPlayer.Magnitude
		if dist > _xeno.targetInfo.maxDist or dist < 1 then continue end

		local dot = camLook:Dot(toPlayer.Unit)
		if dot > bestDot then
			bestDot = dot
			targetPlr = plr
		end
	end

	if not targetPlr then
		_v_targetInfoUI.Enabled = false
		_v_tiLastTarget = nil
		return
	end

	_v_targetInfoUI.Enabled = true

	local pChar = targetPlr.Character
	local hum = pChar and pChar:FindFirstChildOfClass("Humanoid")
	local pRoot = pChar and pChar:FindFirstChild("HumanoidRootPart")

	-- update pfp (only when target changes)
	if targetPlr ~= _v_tiLastTarget then
		_v_tiLastTarget = targetPlr
		local pfpLabel = _v_targetInfoFrame:FindFirstChild("PFP")
		if pfpLabel then
			task.spawn(function()
				local ok, thumb = pcall(function()
					return players:GetUserThumbnailAsync(
						targetPlr.UserId,
						Enum.ThumbnailType.HeadShot,
						Enum.ThumbnailSize.Size100x100
					)
				end)
				if ok and thumb and pfpLabel.Parent then
					pfpLabel.Image = thumb
				end
			end)
		end
	end

	-- name
	local nameLabel = _v_targetInfoFrame:FindFirstChild("NameLabel")
	if nameLabel then
		local display = targetPlr.DisplayName
		if display ~= targetPlr.Name then
			nameLabel.Text = display .. " (@" .. targetPlr.Name .. ")"
		else
			nameLabel.Text = targetPlr.Name
		end
	end

	-- health bar
	if hum then
		local hp = mathfloor(hum.Health)
		local maxHp = mathfloor(hum.MaxHealth)
		local pct = mathclamp(hum.Health / mathmax(hum.MaxHealth, 1), 0, 1)

		local hpBg = _v_targetInfoFrame:FindFirstChild("HpBg")
		if hpBg then
			local hpFill = hpBg:FindFirstChild("HpFill")
			if hpFill then
				hpFill.Size = UDim2.new(pct, 0, 1, 0)
				-- green→red gradient
				hpFill.BackgroundColor3 = Color3.fromRGB(
					mathfloor(255 * (1 - pct)),
					mathfloor(255 * pct),
					mathfloor(50 * pct)
				)
			end
			local hpText = hpBg:FindFirstChild("HpText")
			if hpText then
				hpText.Text = hp .. "/" .. maxHp
			end
		end
	end

	-- weapon + distance
	local infoLabel = _v_targetInfoFrame:FindFirstChild("InfoLabel")
	if infoLabel then
		local weapon = "None"
		if pChar then
			local tool = pChar:FindFirstChildOfClass("Tool")
			if tool then weapon = tool.Name end
		end

		local dist = 0
		if pRoot and root then
			dist = mathfloor((pRoot.Position - root.Position).Magnitude)
		end

		infoLabel.Text = weapon .. "  •  " .. dist .. " studs"
	end

	-- exposure check — uses shared visibility cache
	local visLabel = _v_targetInfoFrame:FindFirstChild("VisLabel")
	if visLabel and pChar and targetPlr then
		local camera = ws.CurrentCamera
		if camera then
			local vis = getPlayerVisible(targetPlr, camera, pChar)
			if vis.exposed then
				visLabel.Text = "EXPOSED"
				visLabel.TextColor3 = Color3.fromRGB(0, 255, 50)
			else
				visLabel.Text = "COVERED"
				visLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
			end
		end
	end
end)))

-- ==================================================================
-- // inventory viewer — floating panel showing looked-at player gear
-- ==================================================================

if not getgenv().vaultFust then getgenv().vaultFust = {} end
getgenv().vaultFust.invViewer = getgenv().vaultFust.invViewer or {
	enabled = false,
	maxDist = 2000,
	updateRate = 0.2,
}
local invViewer = getgenv().vaultFust.invViewer

;(function() -- register-scope: inventory viewer build + logic

local _v_invViewerUI = nil
local _v_invViewerFrame = nil

local function _v_formatItemId(id)
	if not id then return "?" end
	return id:gsub("_", " "):gsub("(%a)([%w]*)", function(a, b) return a:upper() .. b end)
end

local function _v_buildInvViewerUI()
	local sg = Instance.new("ScreenGui")
	sg.Name = "VaultInvViewer"
	sg.ResetOnSpawn = false
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.DisplayOrder = 101
	sg.Enabled = false
	sg.Parent = coregui
	table.insert(teardown.instances, sg)
	_v_invViewerUI = sg

	local frame = Instance.new("Frame")
	frame.Name = "Panel"
	frame.Size = UDim2.new(0, 200, 0, 0) -- auto height
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.Position = UDim2.new(0.5, -100, 0, 90)
	frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	frame.BackgroundTransparency = 0.15
	frame.BorderSizePixel = 0
	frame.Active = true
	frame.Parent = sg
	_v_invViewerFrame = frame

	-- manual drag
	local dragging, dragStart, startPos
	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	game:GetService("UserInputService").InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(80, 80, 80)
	stroke.Thickness = 1
	stroke.Transparency = 0.3
	stroke.Parent = frame

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = frame

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 4)
	layout.Parent = frame

	-- title label
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, 0, 0, 16)
	title.BackgroundTransparency = 1
	title.Text = "No Target"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextSize = 13
	title.Font = Enum.Font.GothamBold
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.LayoutOrder = 0
	title.Parent = frame

	-- content label (rich text list)
	local content = Instance.new("TextLabel")
	content.Name = "Content"
	content.Size = UDim2.new(1, 0, 0, 0)
	content.AutomaticSize = Enum.AutomaticSize.Y
	content.BackgroundTransparency = 1
	content.Text = ""
	content.TextColor3 = Color3.fromRGB(200, 200, 200)
	content.TextSize = 11
	content.Font = Enum.Font.Gotham
	content.TextXAlignment = Enum.TextXAlignment.Left
	content.TextYAlignment = Enum.TextYAlignment.Top
	content.RichText = true
	content.TextWrapped = true
	content.LayoutOrder = 1
	content.Parent = frame

	return sg
end

_v_buildInvViewerUI()

-- inventory viewer update loop
local _v_ivLastTarget = nil
local _v_ivLastUpdate = 0
-- Inventory viewer helpers are split out to keep each Luau function
-- below the VM's 200-local-register limit.

local function _v_ivFindTarget(camPos, camLook)
	local targetPlr = nil
	local bestDot = 0.985

	for _, plr in ipairs(vaultGetPlayers()) do
		if plr == lp then continue end
		local pChar = plr.Character
		if not pChar then continue end
		local pRoot = pChar:FindFirstChild("HumanoidRootPart") or pChar:FindFirstChild("Head")
		if not pRoot then continue end
		local hum = pChar:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then continue end

		local toPlayer = pRoot.Position - camPos
		local dist = toPlayer.Magnitude
		if dist > invViewer.maxDist or dist < 1 then continue end

		local dot = camLook:Dot(toPlayer.Unit)
		if dot > bestDot then
			bestDot = dot
			targetPlr = plr
		end
	end

	return targetPlr
end

local function _v_ivAddEquipment(lines, pChar, sectionColor, itemColor, detailColor)
	local tool = pChar:FindFirstChildOfClass("Tool")
	if tool then
		local itemId = tool:GetAttribute("ItemId")
		local skin = tool:GetAttribute("WSkin")
		local laser = tool:GetAttribute("Laser")
		local name = _v_formatItemId(itemId) or tool.Name
		local extras = {}
		if skin then table.insert(extras, "skin: " .. skin) end
		if laser then table.insert(extras, "laser") end
		local line = "<font color='" .. sectionColor .. "'>Equipped:</font> <font color='" .. itemColor .. "'>" .. name .. "</font>"
		if #extras > 0 then
			line = line .. " <font color='" .. detailColor .. "'>(" .. table.concat(extras, ", ") .. ")</font>"
		end
		table.insert(lines, line)
	else
		local swingTool = pChar:GetAttribute("SwingTool")
		if swingTool then
			table.insert(lines, "<font color='" .. sectionColor .. "'>Last Used:</font> <font color='" .. itemColor .. "'>" .. (_v_formatItemId(swingTool)) .. "</font>")
		else
			table.insert(lines, "<font color='" .. sectionColor .. "'>Equipped:</font> <font color='" .. detailColor .. "'>None</font>")
		end
	end
end

local function _v_ivAddHolster(lines, pChar, sectionColor, itemColor, detailColor)
	local holster = pChar:FindFirstChild("FustHolster")
	if not holster then return end

	local holstered = {}
	for _, child in ipairs(holster:GetChildren()) do
		local item = child:GetAttribute("HolsterItem")
		if item then
			local entry = _v_formatItemId(item)
			local skin = child:GetAttribute("WSkin")
			if skin then entry = entry .. " <font color='" .. detailColor .. "'>(" .. skin .. ")</font>" end
			holstered[#holstered + 1] = entry
		end
	end

	if #holstered > 0 then
		table.insert(lines, "<font color='" .. sectionColor .. "'>Holstered:</font> <font color='" .. itemColor .. "'>" .. table.concat(holstered, ", ") .. "</font>")
	end
end

local function _v_ivAddWear(lines, pChar, sectionColor, itemColor)
	local wear = pChar:FindFirstChild("FustWear")
	if not wear then return end

	local clothing = {}
	local armor = {}
	for _, child in ipairs(wear:GetChildren()) do
		local id = child:GetAttribute("ItemId")
		if id then
			if child.Name:find("armor") then
				armor[id] = true
			else
				clothing[id] = true
			end
		end
	end

	local clothingList = {}
	for id in pairs(clothing) do
		if not armor[id] then
			clothingList[#clothingList + 1] = _v_formatItemId(id)
		end
	end

	local armorList = {}
	for id in pairs(armor) do
		armorList[#armorList + 1] = _v_formatItemId(id)
	end

	if #armorList > 0 then
		table.sort(armorList)
		table.insert(lines, "<font color='" .. sectionColor .. "'>Armor:</font> <font color='" .. itemColor .. "'>" .. table.concat(armorList, ", ") .. "</font>")
	end
	if #clothingList > 0 then
		table.sort(clothingList)
		table.insert(lines, "<font color='" .. sectionColor .. "'>Clothing:</font> <font color='" .. itemColor .. "'>" .. table.concat(clothingList, ", ") .. "</font>")
	end
end

local function _v_ivAddPack(lines, pChar, sectionColor, itemColor)
	local pack = pChar:FindFirstChild("FustPack")
	if not pack then return end

	local packs = {}
	for _, child in ipairs(pack:GetChildren()) do
		table.insert(packs, child.Name:gsub("(%u)", " %1"):sub(2))
	end
	if #packs > 0 then
		table.insert(lines, "<font color='" .. sectionColor .. "'>Pack:</font> <font color='" .. itemColor .. "'>" .. table.concat(packs, ", ") .. "</font>")
	end
end

local function _v_ivAddStatusAndDistance(lines, pChar, root, detailColor)
	local statusParts = {}
	if pChar:GetAttribute("LookAds") == true then
		statusParts[#statusParts + 1] = "<font color='#FF6B35'>ADS</font>"
	end

	local gunReload = pChar:GetAttribute("GunReload")
	if gunReload and tostring(gunReload) ~= "0" then
		statusParts[#statusParts + 1] = "<font color='#FF4444'>RELOADING</font>"
	end
	if #statusParts > 0 then
		table.insert(lines, table.concat(statusParts, "  "))
	end

	local pRoot = pChar:FindFirstChild("HumanoidRootPart")
	if pRoot and root then
		local dist = mathfloor((pRoot.Position - root.Position).Magnitude)
		table.insert(lines, "<font color='" .. detailColor .. "'>" .. dist .. " studs away</font>")
	end
end

local function _v_ivBuildInventoryText(targetPlr, pChar, root)
	local lines = {}
	local sectionColor = "#FFD700"
	local itemColor = "#FFFFFF"
	local detailColor = "#AAAAAA"

	_v_ivAddEquipment(lines, pChar, sectionColor, itemColor, detailColor)
	_v_ivAddHolster(lines, pChar, sectionColor, itemColor, detailColor)
	_v_ivAddWear(lines, pChar, sectionColor, itemColor)
	_v_ivAddPack(lines, pChar, sectionColor, itemColor)
	_v_ivAddStatusAndDistance(lines, pChar, root, detailColor)

	return targetPlr.DisplayName .. "'s Gear", table.concat(lines, "\n")
end

-- Keep the RenderStepped callback small; the detailed work lives in helpers.
local ivConn = bind(run.RenderStepped:Connect(_VLT_NO_VIRT(function()
	if not invViewer.enabled then
		if _v_invViewerUI.Enabled then
			_v_invViewerUI.Enabled = false
		end
		return
	end

	local now = tick()
	if now - _v_ivLastUpdate < invViewer.updateRate then return end
	_v_ivLastUpdate = now

	local cam = ws.CurrentCamera
	if not cam then return end

	local char = lp.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local camCF = cam.CFrame
	local targetPlr = _v_ivFindTarget(camCF.Position, camCF.LookVector)
	if not targetPlr then
		_v_invViewerUI.Enabled = false
		_v_ivLastTarget = nil
		return
	end

	local pChar = targetPlr.Character
	if not pChar then return end

	local titleLabel = _v_invViewerFrame:FindFirstChild("Title")
	local contentLabel = _v_invViewerFrame:FindFirstChild("Content")
	if not titleLabel or not contentLabel then return end

	_v_invViewerUI.Enabled = true
	_v_ivLastTarget = targetPlr

	local titleText, contentText = _v_ivBuildInventoryText(targetPlr, pChar, root)
	titleLabel.Text = titleText
	contentLabel.Text = contentText
end)))

end)()

-- ==================================================================

-- ==================================================================
-- // relay station puzzle solver
-- //   Reads the 4 "Shift Log" clue boards under
-- //   Workspace.Map.Monuments.RelayStation.Puzzle, parses the logic
-- //   constraints out of their text, brute-forces the 24 orderings of
-- //   RED/BLUE/GREEN/YELLOW against them, and reports the one order
-- //   that satisfies every clue. Nothing about the answer is ever
-- //   stored server-side where we could read it directly — the clue
-- //   text is genuinely the only source, and it's randomized per
-- //   server/wipe, so this always re-reads live instead of caching
-- //   across servers.
-- //   Pure read (GetDescendants/Text) — solving and displaying the
-- //   order never touches anything in the world. The background
-- //   retry uses a task.wait loop instead of a bound Heartbeat
-- //   connection, so it costs nothing between checks instead of
-- //   running an evaluation every single frame forever.
-- ==================================================================
local _v_rsToggleGui  -- hoisted: assigned inside do-block, called by UI setup below
do
	local RS_COLORS = { "RED", "BLUE", "GREEN", "YELLOW" }
	local RS_CHIP_COLORS = {
		RED = colornew(230, 60, 60), BLUE = colornew(70, 140, 255),
		GREEN = colornew(70, 210, 110), YELLOW = colornew(235, 200, 50),
	}

	local _v_rs = {
		lastOrder = nil,
		statusText = "Not solved yet.",
	}

	local rsGui = Instance.new("ScreenGui")
	rsGui.Name = "VaultRelaySolver"
	rsGui.ResetOnSpawn = false
	rsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	rsGui.DisplayOrder = 998
	rsGui.Enabled = false
	pcall(function() rsGui.Parent = coregui end)
	if not rsGui.Parent then rsGui.Parent = lp:WaitForChild("PlayerGui") end
	table.insert(teardown.instances, rsGui)

	local rsFrame = Instance.new("Frame")
	rsFrame.Name = "Frame"
	rsFrame.Size = UDim2.new(0, 260, 0, 134)
	rsFrame.Position = UDim2.new(0, 16, 0.5, -67)
	rsFrame.BackgroundColor3 = colornew(17, 18, 22)
	rsFrame.BackgroundTransparency = 0.08
	rsFrame.BorderSizePixel = 0
	-- the chips have square corners; without this they poke past the
	-- card's rounded corners right at the bottom edge
	rsFrame.ClipsDescendants = true
	rsFrame.Parent = rsGui

	local rsCorner = Instance.new("UICorner")
	rsCorner.CornerRadius = UDim.new(0, 8)
	rsCorner.Parent = rsFrame

	local rsStroke = Instance.new("UIStroke")
	rsStroke.Thickness = 1
	rsStroke.Color = colornew(100, 150, 255)
	rsStroke.Transparency = 0.5
	rsStroke.Parent = rsFrame

	-- a slim gradient accent bar across the top, red->blue->green->yellow
	-- (same palette as the chips below), purely static -- no animation,
	-- so it costs nothing after creation
	local rsAccent = Instance.new("Frame")
	rsAccent.Name = "Accent"
	rsAccent.Size = UDim2.new(1, 0, 0, 3)
	rsAccent.BorderSizePixel = 0
	rsAccent.ZIndex = 2
	rsAccent.Parent = rsFrame
	local rsAccentCorner = Instance.new("UICorner")
	rsAccentCorner.CornerRadius = UDim.new(0, 8)
	rsAccentCorner.Parent = rsAccent
	local rsAccentGrad = Instance.new("UIGradient")
	rsAccentGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, RS_CHIP_COLORS.RED),
		ColorSequenceKeypoint.new(0.33, RS_CHIP_COLORS.BLUE),
		ColorSequenceKeypoint.new(0.66, RS_CHIP_COLORS.GREEN),
		ColorSequenceKeypoint.new(1, RS_CHIP_COLORS.YELLOW),
	})
	rsAccentGrad.Parent = rsAccent

	local rsTitle = Instance.new("TextLabel")
	rsTitle.Name = "Title"
	rsTitle.Size = UDim2.new(1, -16, 0, 18)
	rsTitle.Position = UDim2.new(0, 8, 0, 9)
	rsTitle.BackgroundTransparency = 1
	rsTitle.Font = Enum.Font.GothamBold
	rsTitle.TextSize = 14
	rsTitle.TextColor3 = colornew(235, 240, 255)
	rsTitle.TextXAlignment = Enum.TextXAlignment.Left
	rsTitle.Text = "RELAY STATION"
	rsTitle.Parent = rsFrame

	local rsStatus = Instance.new("TextLabel")
	rsStatus.Name = "Status"
	-- tall enough to actually show a full "unrecognized clue" dump
	-- instead of silently clipping it off (which is what happened last
	-- time a new phrasing showed up and you couldn't read it in-game)
	rsStatus.Size = UDim2.new(1, -16, 0, 46)
	rsStatus.Position = UDim2.new(0, 8, 0, 28)
	rsStatus.BackgroundTransparency = 1
	rsStatus.Font = Enum.Font.Gotham
	rsStatus.TextSize = 12
	rsStatus.TextColor3 = colornew(175, 180, 195)
	rsStatus.TextXAlignment = Enum.TextXAlignment.Left
	rsStatus.TextYAlignment = Enum.TextYAlignment.Top
	rsStatus.TextWrapped = true
	rsStatus.Text = "Walk near the monument to scan the clue boards."
	rsStatus.Parent = rsFrame

	local rsOrderRow = Instance.new("Frame")
	rsOrderRow.Name = "OrderRow"
	rsOrderRow.Size = UDim2.new(1, -16, 0, 26)
	-- extra bottom margin (14px, well past the card's 8px corner radius)
	-- so the chips' square corners stay clear of the rounded card edge
	rsOrderRow.Position = UDim2.new(0, 8, 1, -40)
	rsOrderRow.BackgroundTransparency = 1
	rsOrderRow.Parent = rsFrame

	local rsOrderLayout = Instance.new("UIListLayout")
	rsOrderLayout.FillDirection = Enum.FillDirection.Horizontal
	rsOrderLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	-- the actual bug behind the arrows all clumping on the left: with no
	-- SortOrder set, UIListLayout defaults to sorting children by NAME,
	-- not LayoutOrder -- "Arrow1" < "Chip1" alphabetically, so all 3
	-- arrows always rendered before any chip regardless of LayoutOrder.
	rsOrderLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rsOrderLayout.Padding = UDim.new(0, 4)
	rsOrderLayout.Parent = rsOrderRow

	-- order row is only rebuilt once, right when a solve finishes -- not
	-- a per-frame cost
	local function rsRenderOrder(order)
		for _, c in ipairs(rsOrderRow:GetChildren()) do
			if not c:IsA("UIListLayout") then c:Destroy() end
		end
		if not order then return end

		for i, color in ipairs(order) do
			local chip = Instance.new("Frame")
			chip.Name = "Chip" .. i
			chip.Size = UDim2.new(0, 42, 1, 0)
			chip.BackgroundColor3 = RS_CHIP_COLORS[color] or colornew(255, 255, 255)
			chip.BorderSizePixel = 0
			chip.LayoutOrder = i * 2
			chip.Parent = rsOrderRow

			local chipCorner = Instance.new("UICorner")
			chipCorner.CornerRadius = UDim.new(0, 5)
			chipCorner.Parent = chip

			local chipLabel = Instance.new("TextLabel")
			chipLabel.Size = UDim2.new(1, 0, 1, 0)
			chipLabel.BackgroundTransparency = 1
			chipLabel.Font = Enum.Font.GothamBold
			chipLabel.TextSize = 12
			chipLabel.TextColor3 = colornew(15, 15, 18)
			chipLabel.Text = color:sub(1, 1)
			chipLabel.Parent = chip

			if i < 4 then
				local arrow = Instance.new("TextLabel")
				arrow.Name = "Arrow" .. i
				arrow.Size = UDim2.new(0, 12, 1, 0)
				arrow.BackgroundTransparency = 1
				arrow.Font = Enum.Font.GothamBold
				arrow.TextSize = 14
				arrow.TextColor3 = colornew(150, 155, 170)
				arrow.Text = "›"
				arrow.LayoutOrder = i * 2 + 1
				arrow.Parent = rsOrderRow
			end
		end
	end

	local function rsSetStatus(text)
		_v_rs.statusText = text
		rsStatus.Text = text
		print("[Vault RS] " .. text)
	end

	local function rsGetRelayStation()
		local map = ws:FindFirstChild("Map")
		local mons = map and map:FindFirstChild("Monuments")
		return mons and mons:FindFirstChild("RelayStation")
	end

	-- returns clues[1..4] = clue sentence text, or nil + reason
	local function rsReadClues(relay)
		local puzzle = relay:FindFirstChild("Puzzle")
		if not puzzle then return nil, "no Puzzle folder on RelayStation" end

		local clues, found = {}, 0
		for _, child in ipairs(puzzle:GetChildren()) do
			if child.Name == "ClueBoard" then
				local sg = child:FindFirstChildOfClass("SurfaceGui")
				-- Title/Text sit inside a Frame under the SurfaceGui, not
				-- directly on it -- recursive search (the `true` arg) is
				-- required or these never match.
				local title = sg and sg:FindFirstChild("Title", true)
				local body = sg and sg:FindFirstChild("Text", true)
				if title and body then
					local idx = tonumber(title.Text:match("(%d+)%s*/%s*%d+"))
					if idx and not clues[idx] then
						clues[idx] = body.Text
						found = found + 1
					end
				end
			end
		end

		if found < 4 then
			return nil, string.format("only found %d/4 clue boards nearby (walk closer so the map streams them in)", found)
		end
		return clues
	end

	local function rsFindColor(text)
		for _, c in ipairs(RS_COLORS) do
			if text:find(c, 1, true) then return c end
		end
		return nil
	end

	-- "<A> and <B>" (or "<A> AND <B>") anywhere in a sentence -> the pair
	-- of colors it names, in the order they're written. Used by the
	-- symmetric-adjacency idioms below.
	local function rsFindPair(upper)
		local a, b = upper:match("(%u+)%s+AND%s+(%u+)")
		return a and rsFindColor(a), b and rsFindColor(b)
	end

	-- the color name closest to `pos` in `upper`, searching backward
	-- (direction < 0) or forward (direction > 0). This is what makes the
	-- parser generic instead of template-matching: it doesn't care if the
	-- sentence says "came", "went", "was thrown", or something we've
	-- never seen -- it just finds whichever color sits nearest the
	-- relationship keyword (AFTER/BEFORE) on each side.
	local function rsColorNearest(upper, pos, direction)
		local best, bestDist = nil, math.huge
		for _, c in ipairs(RS_COLORS) do
			local searchStart = 1
			while true do
				local s, e = upper:find(c, searchStart, true)
				if not s then break end
				if direction < 0 and e <= pos then
					local dist = pos - e
					if dist < bestDist then best, bestDist = c, dist end
				elseif direction > 0 and s >= pos then
					local dist = s - pos
					if dist < bestDist then best, bestDist = c, dist end
				end
				searchStart = s + 1
			end
		end
		return best
	end

	-- one clue sentence -> one constraint, by scanning for the underlying
	-- relationship KEYWORDS rather than matching a whole fixed sentence.
	-- This is what lets a brand new wording on a server we've never seen
	-- work immediately, without needing a manual addition every time:
	--   - symmetric adjacency idioms: "back to back", "one after the
	--     other", "one after another", "next to each other", "side by
	--     side" (optionally negated by NOT/NEVER/N'T anywhere in the
	--     sentence)
	--   - "AFTER"/"BEFORE" anywhere else: the two nearest color names on
	--     either side of that word give the relationship. "RIGHT",
	--     "DIRECTLY" or "IMMEDIATELY" anywhere in the sentence makes it
	--     strict adjacency in that direction (orderadjacent); without one
	--     of those it's just "somewhere earlier/later" (precedence) --
	--     covers "came right after", "went on some time before", "was
	--     thrown immediately after", etc. without listing each verb.
	--     Skipped when negated: we've only ever seen negation paired with
	--     the symmetric idiom above, so a negated after/before we've
	--     never seen is reported as unrecognized instead of guessed at.
	--   - "FIRST"/"SECOND"/"THIRD"/"LAST" anywhere: fixed position for
	--     whichever single color the sentence names, negated the same way.
	local function rsParseClue(text)
		local upper = text:upper()
		local isNegative = upper:find("NOT", 1, true) ~= nil or upper:find("N'T", 1, true) ~= nil
			or upper:find("NEVER", 1, true) ~= nil

		for _, phrase in ipairs({
			"BACK TO BACK", "AFTER THE OTHER", "ONE AFTER ANOTHER",
			"NEXT TO EACH OTHER", "SIDE BY SIDE",
		}) do
			if upper:find(phrase, 1, true) then
				local a, b = rsFindPair(upper)
				if a and b then
					return { kind = isNegative and "notadjacent" or "adjacent", a = a, b = b, raw = text }
				end
			end
		end

		local hasImmediate = upper:find("RIGHT", 1, true) ~= nil or upper:find("DIRECTLY", 1, true) ~= nil
			or upper:find("IMMEDIATELY", 1, true) ~= nil

		local afterPos = upper:find("AFTER", 1, true)
		if afterPos and not isNegative then
			local x, y = rsColorNearest(upper, afterPos, -1), rsColorNearest(upper, afterPos, 1)
			if x and y then
				-- "<x> ... after <y>" -> y happened earlier than x
				if hasImmediate then
					return { kind = "orderadjacent", first = y, second = x, raw = text }
				else
					return { kind = "precedence", before = y, after = x, raw = text }
				end
			end
		end

		local beforePos = upper:find("BEFORE", 1, true)
		if beforePos and not isNegative then
			local x, y = rsColorNearest(upper, beforePos, -1), rsColorNearest(upper, beforePos, 1)
			if x and y then
				-- "<x> ... before <y>" -> x happened earlier than y
				if hasImmediate then
					return { kind = "orderadjacent", first = x, second = y, raw = text }
				else
					return { kind = "precedence", before = x, after = y, raw = text }
				end
			end
		end

		if upper:find("FIRST", 1, true) or upper:find("SECOND", 1, true)
			or upper:find("THIRD", 1, true) or upper:find("LAST", 1, true) then
			local c = rsFindColor(upper)
			local pos
			if upper:find("FIRST", 1, true) then pos = 1
			elseif upper:find("SECOND", 1, true) then pos = 2
			elseif upper:find("THIRD", 1, true) then pos = 3
			elseif upper:find("LAST", 1, true) then pos = 4 end
			if c and pos then
				return { kind = isNegative and "notposition" or "position", color = c, pos = pos, raw = text }
			end
		end

		return nil
	end

	local function rsAllOrders()
		local perms = {}
		local function permute(list, k)
			if k == 4 then
				perms[#perms + 1] = { list[1], list[2], list[3], list[4] }
				return
			end
			for i = k, 4 do
				list[k], list[i] = list[i], list[k]
				permute(list, k + 1)
				list[k], list[i] = list[i], list[k]
			end
		end
		permute({ "RED", "BLUE", "GREEN", "YELLOW" }, 1)
		return perms
	end

	local function rsOrderSatisfies(order, con)
		if con.kind == "position" then
			return order[con.pos] == con.color
		elseif con.kind == "notposition" then
			return order[con.pos] ~= con.color
		elseif con.kind == "adjacent" then
			for i = 1, 3 do
				if (order[i] == con.a and order[i + 1] == con.b)
					or (order[i] == con.b and order[i + 1] == con.a) then
					return true
				end
			end
			return false
		elseif con.kind == "orderadjacent" then
			-- con.first immediately followed by con.second, in that
			-- direction only (unlike "adjacent", order matters here)
			for i = 1, 3 do
				if order[i] == con.first and order[i + 1] == con.second then
					return true
				end
			end
			return false
		elseif con.kind == "notadjacent" then
			for i = 1, 3 do
				if (order[i] == con.a and order[i + 1] == con.b)
					or (order[i] == con.b and order[i + 1] == con.a) then
					return false
				end
			end
			return true
		elseif con.kind == "precedence" then
			-- con.before appears anywhere earlier than con.after -- not
			-- necessarily next to it, unlike orderadjacent
			local beforeIdx, afterIdx
			for i = 1, 4 do
				if order[i] == con.before then beforeIdx = i end
				if order[i] == con.after then afterIdx = i end
			end
			return beforeIdx and afterIdx and beforeIdx < afterIdx
		end
		return true
	end

	-- the actual solve: always re-derives from whatever's on the boards
	-- right now, never reuses a previous server's answer.
	_xeno._v_rsSolve = function()
		local relay = rsGetRelayStation()
		if not relay then
			rsSetStatus("Relay Station monument not found/loaded.")
			rsRenderOrder(nil)
			return nil
		end

		local clues, err = rsReadClues(relay)
		if not clues then
			rsSetStatus("Can't read clues: " .. tostring(err))
			rsRenderOrder(nil)
			return nil
		end

		local constraints, unparsed = {}, {}
		for i = 1, 4 do
			local con = rsParseClue(clues[i])
			if con then
				table.insert(constraints, con)
			else
				table.insert(unparsed, clues[i])
			end
		end

		local solutions = {}
		for _, order in ipairs(rsAllOrders()) do
			local ok = true
			for _, con in ipairs(constraints) do
				if not rsOrderSatisfies(order, con) then
					ok = false
					break
				end
			end
			if ok then table.insert(solutions, order) end
		end

		if #unparsed > 0 then
			rsSetStatus("Unrecognized clue, tell me the exact wording:\n" .. table.concat(unparsed, "\n"))
			rsRenderOrder(nil)
			return nil
		end

		if #solutions == 1 then
			_v_rs.lastOrder = solutions[1]
			rsSetStatus("Solved — throw in this order:")
			rsRenderOrder(solutions[1])
			return solutions[1]
		elseif #solutions == 0 then
			_v_rs.lastOrder = nil
			rsSetStatus("No order fits all 4 clues — raw text:\n" .. table.concat(clues, "\n"))
			rsRenderOrder(nil)
			return nil
		else
			_v_rs.lastOrder = solutions[1]
			rsSetStatus(#solutions .. " orders fit (clues ambiguous), showing one)")
			rsRenderOrder(solutions[1])
			return solutions[1]
		end
	end

	-- background retry so you don't have to mash the button while
	-- walking in -- the clue boards stream in as the map loads around
	-- you (StreamingEnabled), so a single click right as you enter can
	-- catch only 2-3/4 boards and silently miss the rest.
	-- task.wait loop instead of a bound Heartbeat connection: this costs
	-- nothing in between checks instead of running an evaluation on
	-- every single rendered frame for the rest of the session.
	local rsActive = true
	task.spawn(function()
		while rsActive do
			if not _v_rs.lastOrder then
				local relay = rsGetRelayStation()
				local char = lp.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				if relay and root then
					-- only actually attempt once you're near the monument,
					-- so this doesn't spam print()/the readout for the
					-- entire session while you're nowhere near it
					local ok, pivotPos = pcall(function() return relay:GetPivot().Position end)
					if ok and (pivotPos - root.Position).Magnitude < 250 then
						_xeno._v_rsSolve()
					end
				end
			end
			task.wait(3)
		end
	end)

	_v_rsToggleGui = function(state)
		rsGui.Enabled = state
	end

	table.insert(teardown.callbacks, function()
		rsActive = false
	end)
end

-- ==================================================================
-- // Secret Bunker door/keycard notifier
-- //
-- // A small movable status card: whether the Secret Bunker's blast
-- // door is open or closed, and whether you're currently carrying
-- // the keycard (the door only opens for whoever swipes a keycard
-- // at it -- no card, no entry, regardless of door state).
-- //
-- // Both signals are read straight from the game's own
-- // client-replicated state instead of guessed at:
-- //   - Workspace.Map.Monuments.SecretBunker:GetAttribute("BunkerDoor")
-- //     lives on the Model itself, so it replicates even while the
-- //     bunker's interior folders aren't streamed in nearby.
-- //   - LocalPlayer.PlayerGui:GetAttribute("FustBunkerMark") is a
-- //     Vector3 the game itself sets -- it's what draws the bunker's
-- //     blue diamond on your map -- and only exists while you're
-- //     carrying the keycard. Same flag the game uses, not a guess.
-- // Both are hooked via GetAttributeChangedSignal, so the card
-- // updates instantly with zero per-frame cost either way.
-- ==================================================================
local _v_bkToggleGui  -- hoisted: assigned inside do-block, called by UI setup below
do
	local _v_bunker = {
		doorState = "unknown",
		hasKeycard = false,
	}

	local bkGui = Instance.new("ScreenGui")
	bkGui.Name = "VaultBunkerNotify"
	bkGui.ResetOnSpawn = false
	bkGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	bkGui.DisplayOrder = 997
	bkGui.Enabled = false
	pcall(function() bkGui.Parent = coregui end)
	if not bkGui.Parent then bkGui.Parent = lp:WaitForChild("PlayerGui") end
	table.insert(teardown.instances, bkGui)

	local bkFrame = Instance.new("Frame")
	bkFrame.Name = "Frame"
	bkFrame.Size = UDim2.new(0, 236, 0, 116)
	bkFrame.Position = UDim2.new(0, 16, 0.5, 80)
	bkFrame.BackgroundColor3 = colornew(17, 18, 22)
	bkFrame.BackgroundTransparency = 0.08
	bkFrame.BorderSizePixel = 0
	bkFrame.Active = true
	bkFrame.ClipsDescendants = true
	bkFrame.Parent = bkGui

	-- manual drag -- same pattern used by the target-info panel
	local bkDragging, bkDragStart, bkStartPos
	bkFrame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			bkDragging = true
			bkDragStart = input.Position
			bkStartPos = bkFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					bkDragging = false
				end
			end)
		end
	end)
	uis.InputChanged:Connect(function(input)
		if bkDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - bkDragStart
			bkFrame.Position = UDim2.new(bkStartPos.X.Scale, bkStartPos.X.Offset + delta.X, bkStartPos.Y.Scale, bkStartPos.Y.Offset + delta.Y)
		end
	end)

	local bkCorner = Instance.new("UICorner")
	bkCorner.CornerRadius = UDim.new(0, 10)
	bkCorner.Parent = bkFrame

	-- subtle glass sheen -- a static gradient costs nothing (set once,
	-- never touched again) but reads much less flat than a solid fill
	local bkGrad = Instance.new("UIGradient")
	bkGrad.Rotation = 90
	bkGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, colornew(34, 36, 44)),
		ColorSequenceKeypoint.new(1, colornew(15, 16, 20)),
	})
	bkGrad.Parent = bkFrame

	local bkStroke = Instance.new("UIStroke")
	bkStroke.Name = "Stroke"
	bkStroke.Color = colornew(70, 90, 140)
	bkStroke.Thickness = 1
	bkStroke.Transparency = 0.5
	bkStroke.Parent = bkFrame

	-- top accent bar -- color-coded to the door state itself instead of
	-- a static color, so the card reads at a glance even collapsed
	local bkAccent = Instance.new("Frame")
	bkAccent.Name = "Accent"
	bkAccent.Size = UDim2.new(1, 0, 0, 3)
	bkAccent.BorderSizePixel = 0
	bkAccent.BackgroundColor3 = colornew(220, 70, 70)
	bkAccent.ZIndex = 2
	bkAccent.Parent = bkFrame
	local bkAccentCorner = Instance.new("UICorner")
	bkAccentCorner.CornerRadius = UDim.new(0, 10)
	bkAccentCorner.Parent = bkAccent

	local bkTitle = Instance.new("TextLabel")
	bkTitle.Name = "Title"
	bkTitle.Size = UDim2.new(1, -20, 0, 18)
	bkTitle.Position = UDim2.new(0, 10, 0, 10)
	bkTitle.BackgroundTransparency = 1
	bkTitle.Font = Enum.Font.GothamBold
	bkTitle.TextSize = 14
	bkTitle.TextColor3 = colornew(235, 240, 255)
	bkTitle.TextXAlignment = Enum.TextXAlignment.Left
	bkTitle.Text = "SECRET BUNKER"
	bkTitle.Parent = bkFrame

	-- status rows are pill-style badges: one RichText label each instead
	-- of a dot frame + a text label, so each row is a single draw
	-- instance that just gets its Text/colors swapped on an attribute
	-- change -- same zero-per-frame cost, fewer instances to manage
	local function bkMakePill(name, yPos)
		local pill = Instance.new("Frame")
		pill.Name = name
		pill.Size = UDim2.new(1, -20, 0, 24)
		pill.Position = UDim2.new(0, 10, 0, yPos)
		pill.BorderSizePixel = 0
		pill.Parent = bkFrame

		local pillCorner = Instance.new("UICorner")
		pillCorner.CornerRadius = UDim.new(0, 6)
		pillCorner.Parent = pill

		local pillStroke = Instance.new("UIStroke")
		pillStroke.Thickness = 1
		pillStroke.Parent = pill

		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.Size = UDim2.new(1, -16, 1, 0)
		label.Position = UDim2.new(0, 8, 0, 0)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBold
		label.TextSize = 13
		label.RichText = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextYAlignment = Enum.TextYAlignment.Center
		label.Parent = pill

		return pill, pillStroke, label
	end

	local bkDoorPill, bkDoorStroke, bkDoorLabel = bkMakePill("DoorPill", 34)
	local bkKeyPill, bkKeyStroke, bkKeyLabel = bkMakePill("KeyPill", 62)

	local bkHint = Instance.new("TextLabel")
	bkHint.Name = "Hint"
	bkHint.Size = UDim2.new(1, -20, 0, 14)
	bkHint.Position = UDim2.new(0, 10, 0, 92)
	bkHint.BackgroundTransparency = 1
	bkHint.Font = Enum.Font.Gotham
	bkHint.TextSize = 10
	bkHint.TextColor3 = colornew(120, 124, 136)
	bkHint.TextXAlignment = Enum.TextXAlignment.Left
	bkHint.Text = "Door only opens with the keycard"
	bkHint.Parent = bkFrame

	local bkTween = game:GetService("TweenService")

	local function bkFlash()
		bkStroke.Color = colornew(255, 255, 255)
		bkStroke.Transparency = 0
		bkTween:Create(bkStroke, TweenInfo.new(0.8, Enum.EasingStyle.Quad), {
			Color = colornew(70, 90, 140),
			Transparency = 0.5,
		}):Play()
	end

	-- sets a pill's tinted background + stroke + rich-text label in one
	-- go: "<label> <dim gray>  ●<colored> STATE</dim/colored>"
	local function bkPaintPill(pill, stroke, label, tag, text, color, hex)
		pill.BackgroundColor3 = color
		pill.BackgroundTransparency = 0.82
		stroke.Color = color
		stroke.Transparency = 0.35
		label.Text = string.format(
			"<font color='rgb(150,155,170)'>%s</font>  <font color='%s'>● %s</font>",
			tag, hex, text
		)
	end

	local function bkUpdateDoor(state)
		state = state or "unknown"
		_v_bunker.doorState = state
		local isClosed = tostring(state):lower() == "closed"
		local color = isClosed and colornew(220, 70, 70) or colornew(80, 220, 120)
		local hex = isClosed and "#DC4646" or "#50DC78"
		bkAccent.BackgroundColor3 = color
		bkPaintPill(bkDoorPill, bkDoorStroke, bkDoorLabel, "DOOR", tostring(state):upper(), color, hex)
		if not isClosed then
			bkFlash()
		end
	end

	local function bkUpdateKeycard(mark)
		local has = typeof(mark) == "Vector3"
		_v_bunker.hasKeycard = has
		local color = has and colornew(80, 220, 120) or colornew(140, 145, 160)
		local hex = has and "#50DC78" or "#8C919F"
		bkPaintPill(bkKeyPill, bkKeyStroke, bkKeyLabel, "KEYCARD", has and "CARRYING" or "NONE", color, hex)
	end

	_v_bkToggleGui = function(state)
		bkGui.Enabled = state
	end

	-- hook both signals directly instead of polling -- both attributes
	-- are already the game's own client-replicated state, so there's
	-- nothing to scan for and no per-frame cost either way
	local bkActive = true
	task.spawn(function()
		local map = ws:WaitForChild("Map", 10)
		local mons = map and map:WaitForChild("Monuments", 10)
		local bunker = mons and mons:WaitForChild("SecretBunker", 10)
		local gui = lp:WaitForChild("PlayerGui")

		if bunker then
			bkUpdateDoor(bunker:GetAttribute("BunkerDoor"))
			bunker:GetAttributeChangedSignal("BunkerDoor"):Connect(function()
				if bkActive then bkUpdateDoor(bunker:GetAttribute("BunkerDoor")) end
			end)
		end

		bkUpdateKeycard(gui:GetAttribute("FustBunkerMark"))
		gui:GetAttributeChangedSignal("FustBunkerMark"):Connect(function()
			if bkActive then bkUpdateKeycard(gui:GetAttribute("FustBunkerMark")) end
		end)
	end)

	table.insert(teardown.callbacks, function()
		bkActive = false
	end)
end

-- ==================================================================

-- ==================================================================
-- // No Fall Damage
-- //
-- // Fust Survival uses FustBodyCollider (a custom BasePart) rather
-- // than a standard Humanoid state machine, so SetStateEnabled won't
-- // suppress fall damage here. The correct approach is to cap the
-- // root part's downward AssemblyLinearVelocity each Heartbeat.
-- // When the Y velocity stays above -50 stud/s the game's fall
-- // damage threshold is never crossed regardless of fall height.
-- //
-- // Land Frames slider controls how many extra Heartbeat ticks the
-- // cap stays active after the character has started landing
-- // (velocity has gone positive), to catch one-frame damage spikes.
-- ==================================================================
_xeno.noFallDmg = { enabled = false, landFrames = 3 }
local _v_nfdConn = nil

bind(run.Heartbeat:Connect(function()
	if not _xeno.noFallDmg.enabled then return end
	local char = lp.Character
	local root = char and (
		char:FindFirstChild("FustBodyCollider") or
		char:FindFirstChild("HumanoidRootPart") or
		char:FindFirstChildWhichIsA("BasePart")
	)
	if not root then return end
	local vel = root.AssemblyLinearVelocity
	if vel.Y < -50 then
		root.AssemblyLinearVelocity = Vector3.new(vel.X, -50, vel.Z)
	end
end))

local function _v_nfdEnable()  _xeno.noFallDmg.enabled = true  end
local function _v_nfdDisable() _xeno.noFallDmg.enabled = false end

table.insert(teardown.callbacks, function()
	_xeno.noFallDmg.enabled = false
end)

-- ==================================================================
-- // Air Steps
-- //
-- // Spawns an invisible anchored platform just below the player's
-- // feet that rises in <= stepHeight-stud increments while the step-
-- // up key is held, and descends when the step-down key is held.
-- // Lets you climb walls/terrain without jumping mechanics.
-- // Platform is destroyed when disabled or on character removal.
-- ==================================================================
_xeno.airSteps = { enabled = false, height = 4, maxTotal = 0,
	key = Enum.KeyCode.Space, downKey = Enum.KeyCode.LeftControl }
local _v_asListening = nil
local _v_asPart = nil
local _v_asOwner = nil
local _v_asBase, _v_asTop, _v_asStepBase = 0, 0, 0
local _v_asLastRaise, _v_asLastLower = 0, 0
local _v_asParams = RaycastParams.new()
_v_asParams.FilterType = Enum.RaycastFilterType.Exclude
_v_asParams.IgnoreWater = true

local function _v_asDestroy()
	if _v_asPart then pcall(function() _v_asPart:Destroy() end) end
	_v_asPart = nil
end

local function _v_asEnsure()
	if _v_asPart and _v_asPart.Parent then return _v_asPart end
	local p = Instance.new("Part")
	pcall(function() p.Name = "\0" end)
	p.Anchored = true; p.CanCollide = true; p.CanTouch = false; p.Locked = true
	p.Transparency = 1; p.Size = Vector3.new(8, 0.5, 8)
	p.Parent = workspace
	_v_asPart = p
	return p
end

bind(run.Heartbeat:Connect(function()
	local char = lp.Character
	if not _xeno.airSteps.enabled or not char then
		if _v_asPart then _v_asDestroy() end
		return
	end
	if _v_asOwner ~= char then _v_asDestroy(); _v_asOwner = char end
	local root = char:FindFirstChild("HumanoidRootPart") or
		char:FindFirstChild("FustBodyCollider") or
		char:FindFirstChildWhichIsA("BasePart")
	if not root then return end
	local okb, bcf, bsize = pcall(function() return char:GetBoundingBox() end)
	if not okb then return end
	local feet = bcf.Position.Y - bsize.Y / 2
	local now = os.clock()
	local typing = uis:GetFocusedTextBox() ~= nil
	local up   = not typing and uis:IsKeyDown(_xeno.airSteps.key)
	local down = not typing and uis:IsKeyDown(_xeno.airSteps.downKey)

	if not _v_asPart then
		if not up then return end
		_v_asParams.FilterDescendantsInstances = { char }
		local hit = workspace:Raycast(
			Vector3.new(root.Position.X, feet + 0.6, root.Position.Z),
			Vector3.new(0, -2.2, 0), _v_asParams)
		if not hit then return end
		_v_asBase = hit.Position.Y; _v_asTop = _v_asBase; _v_asStepBase = _v_asBase
		_v_asEnsure()
	end

	local gap = feet - _v_asTop
	local vy  = root.AssemblyLinearVelocity.Y
	if gap < 0.5 and vy < 2 then _v_asStepBase = _v_asTop end

	if up and now - _v_asLastRaise >= 0.12 then
		local allow = math.min(gap - 0.3, _v_asStepBase + _xeno.airSteps.height - _v_asTop)
		if _xeno.airSteps.maxTotal > 0 then
			allow = math.min(allow, _v_asBase + _xeno.airSteps.maxTotal - _v_asTop)
		end
		if allow >= 0.75 then _v_asTop = _v_asTop + allow; _v_asLastRaise = now end
	end
	if down and now - _v_asLastLower >= 0.25 and gap < 0.8 then
		_v_asLastLower = now
		_v_asTop = math.max(_v_asBase, _v_asTop - _xeno.airSteps.height)
	end
	if _v_asTop <= _v_asBase + 0.05 and not up then _v_asDestroy(); return end
	_v_asEnsure().CFrame = CFrame.new(root.Position.X, _v_asTop - 0.25, root.Position.Z)
end))

bind(uis.InputBegan:Connect(function(input)
	local l = _v_asListening
	if not l or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	_v_asListening = nil
	if input.KeyCode ~= Enum.KeyCode.Escape then
		if l == "key" then _xeno.airSteps.key = input.KeyCode
		else _xeno.airSteps.downKey = input.KeyCode end
	end
end))

table.insert(teardown.callbacks, function()
	_xeno.airSteps.enabled = false
	_v_asDestroy()
end)

-- ==================================================================
-- // getgenv export (session tracker + crosshair attach to this)
-- ==================================================================
;(function()
	getgenv().vaultFust = {
		flags = library.Flags, aiming = aiming, world = world, npcEsp = npcEsp,
		gunMods = gunMods, silentAim = _xeno.silentAim, farmAura = _xeno.farmAura,
		targetInfo = _xeno.targetInfo, invViewer = invViewer,
		freecam = _xeno.freecam, zoom = zoom, thirdPerson = _xeno.thirdPerson,
		speedBoost = speedBoost, wallClimb = _xeno.wallClimb, invisResolver = invisResolver,
		triggerBot = _xeno.triggerBot, autoShoot = _xeno.autoShoot, library = library,
		noFallDmg = _xeno.noFallDmg,
	}
end)()

-- ==================================================================
-- // THUGSENSE UI WIRING — 1:1 translation of the atlanta wireUI()
-- // Every flag name, default, and value-transform matches the engine's
-- // expectations. Engine reads flags = library.Flags live each frame.
-- ==================================================================

-- ==================================================================
-- // Xray (UD) — LocalTransparencyModifier, client-only see-through
-- //   Goal: make base structures genuinely transparent so you can see
-- //   players/loot behind walls.
-- //   Detection vectors avoided:
-- //     * writing BasePart.Transparency  -> replicates + AC baseline scan
-- //     * Highlight/adornment instances   -> AC instance scan, and they
-- //       only draw an outline, they don't make the wall see-through
-- //   LocalTransparencyModifier is a CLIENT-ONLY render offset: it never
-- //   replicates, never changes the part's real Transparency (so a
-- //   baseline integrity scan passes), and creates no instances. Set it
-- //   once per part; restore to 0 when the part leaves range / on disable.
-- ==================================================================

_xeno.xray = {
	enabled      = false,
	transparency = 0.75,   -- rendered see-through amount (0 opaque .. 1 invisible)
	radius       = 400,    -- studs; half-size of the scan box
	touched      = {},     -- [BasePart] = true (parts we've modified)
	scanConn     = nil,
	_tick        = 0,
}

local _xr_skipNames = {
	Explosives=true, ArrowPickups=true, Pickups=true,
	Monkeys=true, FustTrapCaps=true, Camera=true,
}

local _xr_overlap = OverlapParams.new()
_xr_overlap.FilterType = Enum.RaycastFilterType.Exclude
_xr_overlap.MaxParts   = 4000

local function _xrGetRoot(part)
	local cur = part
	while cur.Parent and cur.Parent ~= workspace do
		cur = cur.Parent
	end
	return cur
end

local function _xrShouldSkip(root)
	if root:IsA("Model") and root:FindFirstChildOfClass("Humanoid") then return true end
	if _xr_skipNames[root.Name] then return true end
	return false
end

local function _xrApply(part)
	LPH_ATTRIBUTES(VM(NONE))
	-- leave already-invisible parts (windows/glass) alone
	if part.Transparency >= 1 then return end
	if part.LocalTransparencyModifier >= _xeno.xray.transparency then return end
	_xeno.xray.touched[part] = true
	part.LocalTransparencyModifier = _xeno.xray.transparency
end

local function _xrScan()
	LPH_ATTRIBUTES(VM(NONE))
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local filterList = { char, workspace.CurrentCamera }
	for _, p in ipairs(players:GetPlayers()) do
		if p ~= lp and p.Character then
			table.insert(filterList, p.Character)
		end
	end
	_xr_overlap.FilterDescendantsInstances = filterList

	local s = _xeno.xray.radius * 2
	local parts = workspace:GetPartBoundsInBox(hrp.CFrame, Vector3.new(s, s, s), _xr_overlap)

	local seen = {}
	for _, part in ipairs(parts) do
		local r = _xrGetRoot(part)
		if r and r ~= workspace and not _xrShouldSkip(r) then
			seen[part] = true
			_xrApply(part)
		end
	end

	-- restore parts that left the box
	for part in pairs(_xeno.xray.touched) do
		if not seen[part] then
			if part.Parent then pcall(function() part.LocalTransparencyModifier = 0 end) end
			_xeno.xray.touched[part] = nil
		end
	end
end

local function xrayEnable()
	_xrScan()
	if not _xeno.xray.scanConn then
		_xeno.xray.scanConn = game:GetService("RunService").Heartbeat:Connect(function()
			LPH_ATTRIBUTES(VM(NONE))
			_xeno.xray._tick = _xeno.xray._tick + 1
			if _xeno.xray._tick < 20 then return end  -- re-scan ~3x/sec
			_xeno.xray._tick = 0
			if _xeno.xray.enabled then _xrScan() end
		end)
	end
end

local function xrayDisable()
	if _xeno.xray.scanConn then _xeno.xray.scanConn:Disconnect(); _xeno.xray.scanConn = nil end
	for part in pairs(_xeno.xray.touched) do
		if part and part.Parent then pcall(function() part.LocalTransparencyModifier = 0 end) end
	end
	table.clear(_xeno.xray.touched)
	_xeno.xray._tick = 0
end

table.insert(teardown.callbacks, xrayDisable)

local function wireUI()
	local Window = library:Window({ Name = "Vault | fust survival paid", Columns = 2 })

	local tabVisuals = Window:Page({ Name = "Visuals", Columns = 2 })
	local tabWorld   = Window:Page({ Name = "World",   Columns = 2 })
	local tabAiming  = Window:Page({ Name = "Aiming",  Columns = 2 })
	local tabCombat  = Window:Page({ Name = "Combat",  Columns = 2 })
	local tabPlayer  = Window:Page({ Name = "Player",  Columns = 2 })
	local tabMisc    = Window:Page({ Name = "Misc",    Columns = 2 })
	local tabConfig  = Window:Page({ Name = "Config",  Columns = 2 })
	local tabSettings= Window:Page({ Name = "Settings",Columns = 2 })

	-- perf: Page:Turn(false) walks EVERY descendant of a page and creates a
	-- tween per element. Each tab click turned all other pages off = thousands
	-- of dead tweens in one frame = an 80ms hitch per click. Skip pages that
	-- are already inactive (invisible anyway) — 1:1 behavior, no dead work.
	local function patchTurn(pg)
		local oldTurn = pg.Turn
		function pg:Turn(Bool, ...)
			if not Bool and not self.Active then return end
			return oldTurn(self, Bool, ...)
		end
	end
	for _, pg in ipairs({ tabVisuals, tabWorld, tabAiming, tabCombat, tabPlayer, tabMisc, tabConfig, tabSettings }) do
		patchTurn(pg)
	end

	-- ============================================================
	-- TAB: VISUALS — Player ESP / Player Chams / NPC ESP / NPC Chams
	-- ============================================================
	do
		local general = tabVisuals:Section({ Name = "Player ESP", Side = 1 })
		general:Toggle({ Name = "Enabled", Flag = "Enabled", Default = false })
		general:Toggle({ Name = "Names", Flag = "Names", Default = false })
			:Colorpicker({ Name = "Name Color", Flag = "Name_Color", Default = colornew(255,255,255) })
		general:Toggle({ Name = "Display Names", Flag = "Display_Names", Default = true })
		general:Toggle({ Name = "Boxes", Flag = "Boxes", Default = false })
			:Colorpicker({ Name = "Box Color", Flag = "Box_Color", Default = colornew(255,255,255) })
		general:Dropdown({ Name = "Box Type", Items = { "Corner", "Full" }, Default = "Full", Flag = "Box_Type" })
		general:Toggle({ Name = "Filled Box", Flag = "Filled_Box", Default = false })
			:Colorpicker({ Name = "Fill Color", Flag = "Filled_Box_Color", Default = colornew(255,255,255) })
		general:Slider({ Name = "Fill Transparency", Min = 0, Max = 100, Default = 50, Flag = "Filled_Box_Transparency_Pct", Suffix = "%", Callback = function(v)
			flags["Filled_Box_Transparency"] = 1 - (v / 100)
		end })
		local healthbarToggle = general:Toggle({ Name = "Healthbar", Flag = "Healthbar", Default = false })
		healthbarToggle:Colorpicker({ Name = "High HP", Flag = "Health_High", Default = colornew(85,255,115) })
		healthbarToggle:Colorpicker({ Name = "Low HP", Flag = "Health_Low", Default = colornew(255,70,70) })
		general:Toggle({ Name = "Health Text", Flag = "Health_Text", Default = false })
			:Colorpicker({ Name = "Text Color", Flag = "Health_Text_Color", Default = colornew(255,255,255) })
		general:Toggle({ Name = "Distance", Flag = "Distance", Default = false })
			:Colorpicker({ Name = "Distance Color", Flag = "Distance_Color", Default = colornew(255,255,255) })
		general:Toggle({ Name = "Weapon", Flag = "Weapon", Default = false })
			:Colorpicker({ Name = "Weapon Color", Flag = "Weapon_Color", Default = colornew(255,255,255) })
		general:Toggle({ Name = "View Angle", Flag = "View_Angle", Default = false })
			:Colorpicker({ Name = "View Angle Color", Flag = "View_Angle_Color", Default = colornew(255,255,255) })
		general:Toggle({ Name = "Team Check", Flag = "Team_Check", Default = false })
		general:Toggle({ Name = "Staff Watch", Flag = "Staff_Watch", Default = false })
		general:Slider({ Name = "Font Size", Min = 8, Max = 22, Default = 13, Flag = "Font_Size_Slider", Callback = function(v)
			flags["Font_Size"] = v
		end })
		general:Slider({ Name = "Max Distance", Min = 0, Max = 2000, Default = 0, Suffix = "m", Flag = "Max_Distance_Slider", Callback = function(v)
			flags["Max_Distance"] = v
		end })
	end

	do
		local chamsSection = tabVisuals:Section({ Name = "Player Chams", Side = 2 })
		chamsSection:Toggle({ Name = "Chams", Flag = "Chams", Default = false })
			:Colorpicker({ Name = "Fill Color", Flag = "Chams_Fill_Color", Default = colornew(255,255,255) })
		chamsSection:Toggle({ Name = "Visibility Check", Flag = "Chams_Vis_Check", Default = false })
		chamsSection:Dropdown({ Name = "Vis Mode", Flag = "Chams_Vis_Mode", Items = {"Line of Sight", "Exposure"}, Default = "Exposure", Callback = function(v)
			visCacheMode = v
		end })
		chamsSection:Toggle({ Name = "Outline", Flag = "Chams_Outline", Default = false })
			:Colorpicker({ Name = "Outline Color", Flag = "Chams_Outline_Color", Default = colornew(255,0,0) })
		chamsSection:Slider({ Name = "Fill Transparency", Min = 0, Max = 100, Default = 35, Suffix = "%", Flag = "Chams_Fill_Transparency_Pct", Callback = function(v)
			flags["Chams_Fill_Transparency"] = v / 100
		end })
		chamsSection:Slider({ Name = "Outline Transparency", Min = 0, Max = 100, Default = 0, Suffix = "%", Flag = "Chams_Outline_Transparency_Pct", Callback = function(v)
			flags["Chams_Outline_Transparency"] = v / 100
		end })
	end

	do
		local npcSection = tabVisuals:Section({ Name = "NPC ESP", Side = 2 })
		npcSection:Toggle({ Name = "Enabled", Flag = "Npc_Enabled", Default = false, Callback = function(state) npcEsp.enabled = state end })
		npcSection:Toggle({ Name = "Names", Flag = "Npc_Names", Default = true })
			:Colorpicker({ Name = "Name Color", Flag = "Npc_Name_Color", Default = colornew(255,120,120) })
		npcSection:Toggle({ Name = "Boxes", Flag = "Npc_Boxes", Default = false })
			:Colorpicker({ Name = "Box Color", Flag = "Npc_Box_Color", Default = colornew(255,100,100) })
		npcSection:Dropdown({ Name = "Box Type", Items = { "Corner", "Full" }, Default = "Full", Flag = "Npc_Box_Type" })
		npcSection:Toggle({ Name = "Filled Box", Flag = "Npc_Filled_Box", Default = false })
			:Colorpicker({ Name = "Fill Color", Flag = "Npc_Filled_Box_Color", Default = colornew(255,100,100) })
		npcSection:Slider({ Name = "Fill Transparency", Min = 0, Max = 100, Default = 50, Suffix = "%", Flag = "Npc_Filled_Box_Transparency_Pct", Callback = function(v)
			flags["Npc_Filled_Box_Transparency"] = 1 - (v / 100)
		end })
		npcSection:Toggle({ Name = "Healthbar", Flag = "Npc_Healthbar", Default = true })
		npcSection:Toggle({ Name = "Health Text", Flag = "Npc_Health_Text", Default = false })
			:Colorpicker({ Name = "Text Color", Flag = "Npc_Health_Text_Color", Default = colornew(255,255,255) })
		npcSection:Toggle({ Name = "Distance", Flag = "Npc_Distance", Default = true })
			:Colorpicker({ Name = "Distance Color", Flag = "Npc_Distance_Color", Default = colornew(255,255,255) })
		npcSection:Toggle({ Name = "Weapon", Flag = "Npc_Weapon", Default = false })
			:Colorpicker({ Name = "Weapon Color", Flag = "Npc_Weapon_Color", Default = colornew(255,255,255) })
		npcSection:Toggle({ Name = "View Angle", Flag = "Npc_View_Angle", Default = false })
			:Colorpicker({ Name = "View Angle Color", Flag = "Npc_View_Angle_Color", Default = colornew(255,255,255) })
		npcSection:Slider({ Name = "Font Size", Min = 8, Max = 22, Default = 13, Flag = "Npc_Font_Size_Slider", Callback = function(v)
			flags["Npc_Font_Size"] = v
		end })
		npcSection:Slider({ Name = "Max Distance", Min = 0, Max = 2000, Default = 0, Suffix = "m", Flag = "Npc_Max_Distance_Slider", Callback = function(v)
			flags["Npc_Max_Distance"] = v
		end })
	end

	do
		local npcChamsSection = tabVisuals:Section({ Name = "NPC Chams", Side = 1 })
		npcChamsSection:Toggle({ Name = "Chams", Flag = "Npc_Chams", Default = false })
			:Colorpicker({ Name = "Fill Color", Flag = "Npc_Chams_Fill_Color", Default = colornew(255,100,100) })
		npcChamsSection:Toggle({ Name = "Outline", Flag = "Npc_Chams_Outline", Default = false })
			:Colorpicker({ Name = "Outline Color", Flag = "Npc_Chams_Outline_Color", Default = colornew(255,255,255) })
		npcChamsSection:Slider({ Name = "Fill Transparency", Min = 0, Max = 100, Default = 35, Suffix = "%", Flag = "Npc_Chams_Fill_Transparency_Pct", Callback = function(v)
			flags["Npc_Chams_Fill_Transparency"] = v / 100
		end })
		npcChamsSection:Slider({ Name = "Outline Transparency", Min = 0, Max = 100, Default = 0, Suffix = "%", Flag = "Npc_Chams_Outline_Transparency_Pct", Callback = function(v)
			flags["Npc_Chams_Outline_Transparency"] = v / 100
		end })
	end

	-- ============================================================

		-- ── Blast ESP ───────────────────────────────────────────────────
		do
			local blastSection = tabVisuals:Section({ Name = "Blast ESP", Side = 2 })
			blastSection:Toggle({ Name = "Enabled", Flag = "Blast_Enabled", Default = false })
			blastSection:Label({ Name = "Blast Color" })
				:Colorpicker({ Name = "Color", Flag = "Blast_Color",
					Default = Color3.fromRGB(255, 100, 30) })
			blastSection:Toggle({ Name = "Off-Screen Arrows", Flag = "Blast_Arrows", Default = true })
			blastSection:Toggle({ Name = "Last Raid Timer", Flag = "Blast_Timer", Default = true })
			blastSection:Slider({ Name = "Raid Duration",
				Flag = "Blast_FadeTime", Min = 5, Max = 300, Default = 30,
				Suffix = "s",
				Callback = function(v) flags["Blast_FadeTime"] = v end })
			blastSection:Slider({ Name = "Fade-In Speed",
				Flag = "Blast_FadeDelay", Min = 0, Max = 5, Default = 5,
				Suffix = "",
				Callback = function(v) flags["Blast_FadeDelay"] = v end })
			blastSection:Slider({ Name = "Max Distance",
				Flag = "Blast_MaxDist", Min = 0, Max = 5000, Default = 0,
				Suffix = "m",
				Callback = function(v) flags["Blast_MaxDist"] = v end })
		end

		-- TAB: WORLD
	-- ============================================================
	do
		local worldGeneral = tabWorld:Section({ Name = "General", Side = 1 })
		local worldEnabled = worldGeneral:Toggle({ Name = "Enabled", Flag = "world_esp_enabled", Default = false, Callback = function(state) world.enabled = state end })
		worldEnabled:Keybind({ Name = "World ESP", Flag = "world_esp_keybind", Mode = "Toggle", Callback = function(active) world.enabled = active end })
		worldGeneral:Slider({ Name = "Font Size", Min = 8, Max = 22, Default = 12, Flag = "world_esp_fontsize", Callback = function(v) world.fontsize = v end })

		local function catToggleDist(section, displayName, key, defaultDist, defaultOn)
			if defaultOn == nil then defaultOn = false end
			section:Toggle({ Name = displayName, Flag = "world_" .. key, Default = defaultOn, Callback = function(s) world.toggles[key] = s end })
			section:Slider({ Name = displayName .. " Dist", Min = 0, Max = 3000, Default = defaultDist, Suffix = "m", Flag = "world_" .. key .. "_dist", Callback = function(v)
				WORLD_CAT[key].maxdist = v
			end })
		end

		local nodesSection = tabWorld:Section({ Name = "Nodes", Side = 1 })
		catToggleDist(nodesSection, "Tree",   "trees",  500)
		catToggleDist(nodesSection, "Stone",  "stone",  500)
		catToggleDist(nodesSection, "Metal",  "metal",  500)
		catToggleDist(nodesSection, "Sulfur", "sulfur", 500)

		local pickupsSection = tabWorld:Section({ Name = "Pickups", Side = 1 })
		catToggleDist(pickupsSection, "Hemp",     "hemp",     300)
		catToggleDist(pickupsSection, "Food",     "food",     300)
		catToggleDist(pickupsSection, "Mushroom", "mushroom", 300)
		catToggleDist(pickupsSection, "Wood",     "woodpile", 300)

		local lootSection = tabWorld:Section({ Name = "Loot", Side = 1 })
		catToggleDist(lootSection, "Barrel",   "loot_barrel",    500)
		catToggleDist(lootSection, "Crate",    "loot_crate",     500)
		catToggleDist(lootSection, "Military", "military_crate", 500)
		catToggleDist(lootSection, "Elite",    "elite_crate",    500)

		local animalSection = tabWorld:Section({ Name = "Animals", Side = 2 })
		catToggleDist(animalSection, "Bear", "bear", 500)
		catToggleDist(animalSection, "Boar", "boar", 500)
		catToggleDist(animalSection, "Deer", "deer", 500)

		local sleeperSection = tabWorld:Section({ Name = "Sleepers", Side = 2 })
		catToggleDist(sleeperSection, "Sleepers", "sleeper", 500)

		local vehicleSection = tabWorld:Section({ Name = "Vehicles", Side = 2 })
		catToggleDist(vehicleSection, "ATV",        "atv",        1000)
		catToggleDist(vehicleSection, "Minicopter", "minicopter", 1000)

		local worldItemSection = tabWorld:Section({ Name = "World Items", Side = 2 })
		catToggleDist(worldItemSection, "Dropped Items", "world_item", 300)

		local deploySection = tabWorld:Section({ Name = "Deployables", Side = 2 })
		catToggleDist(deploySection, "Auto Turret",  "auto_turret",    500)
		catToggleDist(deploySection, "Shotgun Trap", "shotgun_trap",   500)
		catToggleDist(deploySection, "Landmine",     "landmine",       500)
		catToggleDist(deploySection, "TC",           "tool_cupboard",  500)
		catToggleDist(deploySection, "Large Box",    "large_box",      300)
		catToggleDist(deploySection, "Small Box",    "wooden_box",     300)

		local backpackSection = tabWorld:Section({ Name = "Backpacks", Side = 1 })
		catToggleDist(backpackSection, "Backpack",       "backpack",       500)
		catToggleDist(backpackSection, "Small Backpack", "backpack_small", 500)
		catToggleDist(backpackSection, "Large Backpack", "backpack_large", 500)

		local eventSection = tabWorld:Section({ Name = "Events", Side = 2 })
		catToggleDist(eventSection, "Airdrop",     "airdrop",     3000)
		catToggleDist(eventSection, "Patrol Heli", "patrol_heli", 3000)
	end

	-- ============================================================
	-- TAB: AIMING — Aim Lock / Silent Aim / Gun Mods / Target / Inv / Triggerbot / Auto Shoot
	-- ============================================================
	do
		local aimGeneral = tabAiming:Section({ Name = "Aim", Side = 1 })
		local aimEnabled = aimGeneral:Toggle({ Name = "Enabled", Flag = "aim_enabled", Default = false, Callback = function(state) aiming.enabled = state end })
		aimEnabled:Keybind({ Name = "Aim Lock", Flag = "aim_lock", Mode = "Hold", Default = Enum.KeyCode.Q, Callback = function(active) aiming.lock = active end })
		aimGeneral:Dropdown({ Name = "Bone", Items = { "Head", "Hrp" }, Default = "Head", Flag = "aim_bone", Callback = function(v) aiming.bone = v end })
		aimGeneral:Slider({ Name = "FOV", Min = 0, Max = 500, Default = 220, Flag = "aim_fov", Callback = function(v) aiming.fov = v end })
		aimGeneral:Toggle({ Name = "FOV Circle", Flag = "Aim_FOV_Circle", Default = true })
		aimGeneral:Slider({ Name = "Distance", Min = 0, Max = 2000, Default = 0, Suffix = "m", Flag = "aim_distance", Callback = function(v) aiming.distance = v end })
		aimGeneral:Slider({ Name = "Smoothing", Min = 0, Max = 20, Default = 2, Flag = "aim_smoothing", Callback = function(v) aiming.smoothing = v end })
		aimGeneral:Toggle({ Name = "Target NPCs", Flag = "aim_targetnpcs", Default = false, Callback = function(state) aiming.targetNpcs = state end })
		aimGeneral:Toggle({ Name = "Prediction", Flag = "aim_prediction", Default = true, Callback = function(state) aiming.prediction = state end })
		aimGeneral:Slider({ Name = "Bullet Speed", Min = 50, Max = 2000, Default = 900, Suffix = " s/s", Flag = "aim_bulletspeed", Callback = function(v) aiming.bulletSpeed = v end })
		aimGeneral:Toggle({ Name = "Wall Check", Flag = "aim_wallcheck", Default = false, Callback = function(state) aiming.wallCheck = state end })
		aimGeneral:Toggle({ Name = "Team Check", Flag = "aim_teamcheck", Default = false, Callback = function(state) aiming.teamCheck = state end })
	end

	do
		local saSection = tabAiming:Section({ Name = "Silent Aim", Side = 1 })
		local saEnabled = saSection:Toggle({ Name = "Enabled", Flag = "sa_enabled", Default = false, Callback = function(state) _xeno.silentAim.enabled = state end })
		saEnabled:Keybind({ Name = "Silent Aim", Flag = "sa_lock", Mode = "Always" })
		-- the library only applies the keybind's Mode through its own Set(),
		-- which never runs with no key bound — seed the flag so the engine
		-- sees the Always-on lock exactly like the original src (no key needed)
		flags["sa_lock"] = { Mode = "Always", Key = nil, Toggled = true }
		saSection:Dropdown({ Name = "Bone", Items = { "Head", "Hrp" }, Default = "Head", Flag = "sa_bone", Callback = function(v) _xeno.silentAim.bone = v end })
		saSection:Slider({ Name = "FOV", Min = 0, Max = 500, Default = 220, Flag = "sa_fov", Callback = function(v) _xeno.silentAim.fov = v end })
		saSection:Slider({ Name = "Distance", Min = 0, Max = 2000, Default = 0, Suffix = "m", Flag = "sa_distance", Callback = function(v) _xeno.silentAim.distance = v end })
		saSection:Toggle({ Name = "Shot Only", Flag = "sa_shotonly", Default = true, Callback = function(state) _xeno.silentAim.shotOnly = state end })
		saSection:Toggle({ Name = "Target NPCs", Flag = "sa_targetnpcs", Default = false, Callback = function(state) _xeno.silentAim.targetNpcs = state end })
		saSection:Slider({ Name = "Hit Chance", Min = 0, Max = 100, Default = 100, Suffix = "%", Flag = "sa_hitchance", Callback = function(v) _xeno.silentAim.hitChance = v end })
		saSection:Toggle({ Name = "Wall Check", Flag = "sa_wallcheck", Default = false, Callback = function(state) _xeno.silentAim.wallCheck = state end })
		saSection:Toggle({ Name = "Team Check", Flag = "sa_teamcheck", Default = false, Callback = function(state) _xeno.silentAim.teamCheck = state end })
		saSection:Toggle({ Name = "Show FOV", Flag = "sa_showfov", Default = false, Callback = function(state) _xeno.silentAim.showFov = state end })
		saSection:Toggle({ Name = "FOV Filled", Flag = "sa_fovfilled", Default = false, Callback = function(state) _xeno.silentAim.fovFilled = state end })
		saSection:Slider({ Name = "FOV Transparency", Min = 0, Max = 100, Default = 50, Suffix = "%", Flag = "sa_fovtransparency", Callback = function(v) _xeno.silentAim.fovTransparency = v end })
		saSection:Slider({ Name = "FOV Thickness", Min = 1, Max = 5, Default = 1, Flag = "sa_fovthickness", Callback = function(v) _xeno.silentAim.fovThickness = v end })
		saSection:Toggle({ Name = "Snapline", Flag = "sa_snapline", Default = false, Callback = function(state)
			_xeno.silentAim.snapline = state
			if not state and _xeno.silentAim.snapLine then _xeno.silentAim.snapLine.Visible = false end
		end })
			:Colorpicker({ Name = "Snapline Color", Flag = "sa_snapcolor", Default = colornew(255,50,50), Callback = function()
				local f = flags["sa_snapcolor"]
				if f then _xeno.silentAim.snapColor = f.Color or f end
			end })
		saSection:Slider({ Name = "Snap Thickness", Min = 1, Max = 5, Default = 1, Flag = "sa_snapthick", Callback = function(v) _xeno.silentAim.snapThickness = v end })
		saSection:Toggle({ Name = "Prediction", Flag = "sa_prediction", Default = false, Callback = function(state) _xeno.silentAim.prediction = state end })
		saSection:Slider({ Name = "Bullet Speed", Min = 0, Max = 3000, Default = 0, Suffix = " s/s", Flag = "sa_bulletspeed", Callback = function(v) _xeno.silentAim.bulletSpeed = v end })
		saSection:Toggle({ Name = "Gravity Comp", Flag = "sa_gravcomp", Default = true, Callback = function(state) _xeno.silentAim.gravityComp = state end })
		saSection:Slider({ Name = "Cooldown", Min = 0, Max = 1, Decimals = 2, Default = 0, Suffix = "s", Flag = "sa_cooldown", Callback = function(v) _xeno.silentAim.gunCooldown = v end })
		saSection:Dropdown({ Name = "Preset", Items = { "Custom", "Legit", "Blatant" }, Default = "Custom", Flag = "sa_preset", Callback = function(v)
			if v == "Legit" then
				_xeno.silentAim.hitChance = 60; _xeno.silentAim.gunCooldown = 0.1; _xeno.silentAim.prediction = true
			elseif v == "Blatant" then
				_xeno.silentAim.hitChance = 100; _xeno.silentAim.gunCooldown = 0; _xeno.silentAim.prediction = true
			end
		end })
		saSection:Toggle({ Name = "Manipulation", Flag = "sa_manipulation", Default = false, Callback = function(state) _xeno.silentAim.manipulation = state end })
		saSection:Slider({ Name = "Manip Distance", Min = 10, Max = 1500, Default = 850, Suffix = " studs", Flag = "sa_manipdist", Callback = function(v) _xeno.silentAim.manipDist = v end })
		saSection:Slider({ Name = "Peek Distance", Min = 0, Max = 20, Decimals = 1, Default = 20, Suffix = " studs", Flag = "sa_manippeek", Callback = function(v) _xeno.silentAim.manipPeek = v end })
		saSection:Slider({ Name = "Peek Delta Cap", Min = 1, Max = 60, Default = 40, Suffix = " studs", Flag = "sa_manipdelta", Callback = function(v) _xeno.silentAim.manipMaxPeekDelta = v end })
		saSection:Slider({ Name = "Max Wall Parts", Min = 1, Max = 30, Default = 20, Flag = "sa_manipmaxparts", Callback = function(v) _xeno.silentAim.manipMaxParts = v end })
		saSection:Slider({ Name = "Ray Budget", Min = 16, Max = 128, Default = 72, Suffix = "/frame", Flag = "sa_manipbudget", Callback = function(v) _xeno.silentAim.manipBudget = v end })
		saSection:Slider({ Name = "Peek Cache", Min = 1, Max = 10, Default = 3, Suffix = " frames", Flag = "sa_maniphyst", Callback = function(v) _xeno.silentAim.manipHysteresis = v end })
	end

	do
		local gunSection = tabAiming:Section({ Name = "Gun Mods", Side = 2 })
		gunSection:Toggle({ Name = "Enabled", Flag = "gunmod_enabled", Default = false, Callback = function(state)
			gunMods.enabled = state
			if not state then _gm.restore() end
		end })
		gunSection:Slider({ Name = "Recoil", Min = 0, Max = 100, Default = 100, Suffix = "%", Flag = "gunmod_recoil", Callback = function(v) gunMods.recoilPct = v end })
		gunSection:Toggle({ Name = "No Spread", Flag = "gunmod_nospread", Default = false, Callback = function(state)
			gunMods.noSpread = state
			if not state then _gm.restore() end
		end })
		gunSection:Toggle({ Name = "No Sway", Flag = "gunmod_nosway", Default = false, Callback = function(state) gunMods.noSway = state end })
		gunSection:Toggle({ Name = "No Kick", Flag = "gunmod_nokick", Default = false, Callback = function(state) gunMods.noKick = state end })
		gunSection:Toggle({ Name = "Rapid Fire", Flag = "gunmod_rapid", Default = false, Callback = function(state)
			gunMods.rapidFire = state
			if not state then _gm.restore() end
		end })
		gunSection:Slider({ Name = "Fire Rate", Min = 6, Max = 20, Default = 8, Suffix = "ms", Flag = "gunmod_rate", Callback = function(v) gunMods.rapidRate = v / 100 end })
		gunSection:Toggle({ Name = "Auto Fire", Flag = "gunmod_auto", Default = false, Callback = function(state)
			gunMods.autoFire = state
			if not state then _gm.restore() end
		end })
		gunSection:Toggle({ Name = "Fast Reload", Flag = "gunmod_fastreload", Default = false, Callback = function(state)
			gunMods.fastReload = state
			if not state then _gm.restore() end
		end })
		gunSection:Slider({ Name = "Reload Speed", Min = 10, Max = 90, Default = 30, Suffix = "%", Flag = "gunmod_reloadmult", Callback = function(v) gunMods.reloadMult = v / 100 end })
		gunSection:Toggle({ Name = "Instant ADS", Flag = "gunmod_instantads", Default = false, Callback = function(state)
			gunMods.instantAds = state
			if state then _gm.scanADS() else _gm.adsRestore() end
		end })
		gunSection:Toggle({ Name = "No Move Spread", Flag = "gunmod_nomovespread", Default = false, Callback = function(state)
			gunMods.noMoveSpread = state
			if not state then _gm.restore() end
		end })
	end

	do
		local tiSection = tabAiming:Section({ Name = "Target Info", Side = 2 })
		tiSection:Toggle({ Name = "Enabled", Flag = "ti_enabled", Default = false, Callback = function(state) _xeno.targetInfo.enabled = state end })
		tiSection:Slider({ Name = "Max Distance", Flag = "ti_maxDist", Min = 100, Max = 3000, Default = 2000, Callback = function(val) _xeno.targetInfo.maxDist = val end })

		local ivSection = tabAiming:Section({ Name = "Inventory Viewer", Side = 2 })
		ivSection:Toggle({ Name = "Enabled", Flag = "iv_enabled", Default = false, Callback = function(state) invViewer.enabled = state end })
		ivSection:Slider({ Name = "Max Distance", Flag = "iv_maxDist", Min = 100, Max = 3000, Default = 2000, Callback = function(val) invViewer.maxDist = val end })
	end

	do
		local tbSection = tabAiming:Section({ Name = "Triggerbot", Side = 1 })
		local tbToggle = tbSection:Toggle({ Name = "Enabled", Flag = "tb_enabled", Default = false, Callback = function(state) _xeno.triggerBot.enabled = state end })
		tbToggle:Keybind({ Name = "Triggerbot", Flag = "tb_keybind", Mode = "Hold", Default = Enum.KeyCode.Unknown, Callback = function(active)
			-- Hold-to-activate. Release falls back to the toggle state.
			-- Must NOT be "Always": config load re-applies the keybind, and
			-- "Always" forces callback(true) → feature turns on even when the
			-- saved toggle was off. "Hold" re-applies as callback(false) →
			-- mirrors the toggle, so a saved OFF state stays OFF.
			if active then
				_xeno.triggerBot.enabled = true
			else
				_xeno.triggerBot.enabled = flags["tb_enabled"] == true
			end
		end })
		tbSection:Slider({ Name = "Reaction Delay", Min = 0, Max = 300, Default = 80, Suffix = " ms", Flag = "tb_delay", Callback = function(v) _xeno.triggerBot.delay = v end })
		tbSection:Slider({ Name = "Fire Cooldown", Min = 50, Max = 500, Default = 150, Suffix = " ms", Flag = "tb_cooldown", Callback = function(v) _xeno.triggerBot.cooldown = v end })
		tbSection:Slider({ Name = "Max Distance", Min = 50, Max = 1000, Default = 500, Suffix = " studs", Flag = "tb_maxdist", Callback = function(v) _xeno.triggerBot.maxDist = v end })
		tbSection:Toggle({ Name = "Head Only", Flag = "tb_headonly", Default = false, Callback = function(state) _xeno.triggerBot.headOnly = state end })
		tbSection:Toggle({ Name = "Manipulation", Flag = "tb_manipulation", Default = false, Callback = function(state) _xeno.triggerBot.manipulation = state end })
	end

	do
		local asSection = tabAiming:Section({ Name = "Auto Shoot", Side = 2 })
		local asToggle = asSection:Toggle({ Name = "Enabled", Flag = "as_enabled", Default = false, Callback = function(state) _xeno.autoShoot.enabled = state end })
		asToggle:Keybind({ Name = "Auto Shoot", Flag = "as_keybind", Mode = "Hold", Default = Enum.KeyCode.Unknown, Callback = function(active)
			-- Hold-to-activate, release falls back to the toggle (same reason
			-- as triggerbot: "Always" would force this on at config load).
			if active then
				_xeno.autoShoot.enabled = true
			else
				_xeno.autoShoot.enabled = flags["as_enabled"] == true
			end
		end })
		asSection:Slider({ Name = "Delay", Min = 0, Max = 200, Default = 0, Suffix = " ms", Flag = "as_delay", Callback = function(v) _xeno.autoShoot.delay = v end })
		asSection:Slider({ Name = "Fire Cooldown", Min = 50, Max = 500, Default = 100, Suffix = " ms", Flag = "as_cooldown", Callback = function(v) _xeno.autoShoot.cooldown = v end })
	end

	-- ============================================================
	-- TAB: COMBAT — Farm Aura
	-- ============================================================
	do
		local farmSection = tabCombat:Section({ Name = "Farm Aura", Side = 1 })
		local farmToggle = farmSection:Toggle({ Name = "Enabled", Flag = "farm_enabled", Default = false, Callback = function(state) _xeno.farmAura.enabled = state end })
		farmToggle:Keybind({ Name = "Farm Aura", Flag = "farm_hold", Mode = "Hold", Default = Enum.KeyCode.E, Callback = function(active) _xeno.farmAura.hold = active end })
		farmSection:Slider({ Name = "Range", Min = 1, Max = 15, Default = 12, Suffix = "st", Flag = "farm_range", Callback = function(v) _xeno.farmAura.range = v end })
		farmSection:Slider({ Name = "Cooldown", Min = 20, Max = 100, Default = 40, Suffix = "ms", Flag = "farm_cooldown", Callback = function(v) _xeno.farmAura.cooldown = v / 100 end })
		farmSection:Toggle({ Name = "Auto Cooldown (tool sync)", Flag = "farm_autocooldown", Default = true, Callback = function(state) _xeno.farmAura.autoCooldown = state end })
		farmSection:Toggle({ Name = "Skip Cactus", Flag = "farm_skipcactus", Default = true, Callback = function(state) _xeno.farmAura.skipCactus = state end })

		-- Bow Mods (source marked detected; testing). Inert until Enabled.
		local bmSection = tabCombat:Section({ Name = "Bow Mods", Side = 2 })
		bmSection:Toggle({ Name = "Enabled", Flag = "bm_enabled", Default = false, Callback = function(state)
			_xeno.bowMods.enabled = state
			if not state then restoreBowOriginals() end
		end })
		bmSection:Toggle({ Name = "Instant Charge", Flag = "bm_instant", Default = true, Callback = function(state) _xeno.bowMods.instantCharge = state end })
		bmSection:Toggle({ Name = "Rapid Shot", Flag = "bm_fastshot", Default = false, Callback = function(state)
			_xeno.bowMods.fastShot = state
			if not state then restoreBowOriginals() end
		end })
		bmSection:Toggle({ Name = "No Gravity", Flag = "bm_nograv", Default = false, Callback = function(state)
			_xeno.bowMods.noGravity = state
			if not state then restoreBowOriginals() end
		end })
		bmSection:Toggle({ Name = "Inf Ammo (Client Only)", Flag = "bm_infammo", Default = false, Callback = function(state) _xeno.bowMods.infAmmo = state end })
	end

	-- ============================================================
	-- TAB: PLAYER — Movement mods
	-- ============================================================
	do
		local fcSection = tabPlayer:Section({ Name = "Freecam", Side = 1 })
		local fcToggle = fcSection:Toggle({ Name = "Enabled", Flag = "fc_enabled", Default = false, Callback = function(state)
			_xeno.freecam.enabled = state
			if state then fcEnable() else fcDisable() end
		end })
		fcToggle:Keybind({ Name = "Freecam", Flag = "fc_keybind", Mode = "Toggle", Callback = function(active)
			_xeno.freecam.enabled = active
			if active then fcEnable() else fcDisable() end
		end })
		fcSection:Slider({ Name = "Fly Speed", Min = 1, Max = 10, Default = 1, Flag = "fc_speed", Callback = function(v) _xeno.freecam.speed = v end })

		local sbSection = tabPlayer:Section({ Name = "Speed Boost", Side = 1 })
		local sbToggle = sbSection:Toggle({ Name = "Enabled", Flag = "sb_enabled", Default = false, Callback = function(state)
			speedBoost.enabled = state
			if not state then sbRestore() end
		end })
		sbToggle:Keybind({ Name = "Speed Boost", Flag = "sb_keybind", Mode = "Toggle", Callback = function(active)
			speedBoost.enabled = active
			if not active then sbRestore() end
		end })
		sbSection:Slider({ Name = "Speed", Min = 0, Max = 25, Default = 20, Flag = "sb_speed", Callback = function(v) speedBoost.speed = v end })
		sbSection:Dropdown({ Name = "Mode", Flag = "sb_mode", Items = { "cframe", "walkspeed" }, Default = "cframe", Callback = function(v)
			sbRestore()
			speedBoost.mode = v
		end })

		local tpSection = tabPlayer:Section({ Name = "Third Person", Side = 1 })
		local tpToggle = tpSection:Toggle({ Name = "Enabled", Flag = "tp3_enabled", Default = false, Callback = function(state) _xeno.thirdPerson.enabled = state end })
		tpToggle:Keybind({ Name = "Third Person", Flag = "tp3_keybind", Mode = "Toggle", Callback = function(active) _xeno.thirdPerson.enabled = active end })
		tpSection:Slider({ Name = "Distance", Min = 5, Max = 30, Default = 10, Suffix = "m", Flag = "tp3_dist", Callback = function(v) _xeno.thirdPerson.distance = v end })
		tpSection:Slider({ Name = "Height", Min = 0, Max = 8, Decimals = 1, Default = 2.5, Suffix = "m", Flag = "tp3_height", Callback = function(v) _xeno.thirdPerson.heightOffset = v end })

		local wcSection = tabPlayer:Section({ Name = "Wallclimb (Risky)", Side = 2 })
		wcSection:Toggle({ Name = "Enabled", Flag = "wc_enabled", Default = false, Callback = function(state) _xeno.wallClimb.enabled = state end })
		wcSection:Slider({ Name = "Jump Power", Min = 30, Max = 80, Default = 40, Flag = "wc_speed", Callback = function(v) _xeno.wallClimb.speed = v end })

		local irSection = tabPlayer:Section({ Name = "Invis Resolver", Side = 2 })
		irSection:Toggle({ Name = "Enabled", Flag = "ir_enabled", Default = false, Callback = function(state) invisResolver.enabled = state end })
		irSection:Slider({ Name = "Opacity", Min = 0.1, Max = 1, Decimals = 2, Default = 0.4, Flag = "ir_opacity", Callback = function(v) invisResolver.opacity = v end })
		irSection:Toggle({ Name = "Highlight", Flag = "ir_highlight", Default = true, Callback = function(state) invisResolver.highlight = state end })
			:Colorpicker({ Name = "Highlight Color", Flag = "ir_color", Default = colornew(255,0,0), Callback = function()
				local f = flags["ir_color"]; if f then invisResolver.highlightColor = f.Color or f end
			end })
		irSection:Slider({ Name = "Highlight Fill", Min = 0, Max = 1, Decimals = 2, Default = 0.7, Flag = "ir_fill", Callback = function(v) invisResolver.highlightFill = v end })
		irSection:Slider({ Name = "Refresh Rate", Min = 1, Max = 30, Default = 6, Suffix = " frames", Flag = "ir_refresh", Callback = function(v) invisResolver.refreshRate = v end })

		-- Air Steps
		local astSection = tabPlayer:Section({ Name = "Air Steps", Side = 2 })
		local astToggle = astSection:Toggle({ Name = "Enabled", Flag = "ast_enabled", Default = false, Callback = function(state)
			_xeno.airSteps.enabled = state
			if not state then _v_asDestroy() end
		end })
		astToggle:Keybind({ Name = "Air Steps", Flag = "ast_keybind", Default = Enum.KeyCode.Unknown, Mode = "Toggle", Callback = function(active)
			_xeno.airSteps.enabled = active
			if not active then _v_asDestroy() end
		end })
		astSection:Slider({ Name = "Step Height", Min = 1, Max = 20, Default = 4, Suffix = " st", Flag = "ast_height", Callback = function(v)
			_xeno.airSteps.height = v
		end })
		astSection:Slider({ Name = "Max Height", Min = 0, Max = 200, Default = 0, Suffix = " st", Flag = "ast_max", Callback = function(v)
			_xeno.airSteps.maxTotal = v
		end })
	end

	-- ============================================================
	-- TAB: MISC — Xray / No Fall Dmg / Zoom / Session Tracker / Crosshair / Relay / Bunker
	-- ============================================================
	do
		-- Xray (UD: LocalTransparencyModifier — client-only see-through)
		local xrSection = tabMisc:Section({ Name = "Xray", Side = 2 })
		local xrToggle = xrSection:Toggle({ Name = "Enabled", Flag = "xray_enabled", Default = false, Callback = function(state)
			_xeno.xray.enabled = state
			if state then xrayEnable() else xrayDisable() end
		end })
		xrToggle:Keybind({ Name = "Xray", Flag = "xray_keybind", Mode = "Toggle", Default = Enum.KeyCode.Unknown, Callback = function(active)
			_xeno.xray.enabled = active
			if active then xrayEnable() else xrayDisable() end
		end })
		xrSection:Slider({ Name = "See-Through", Min = 10, Max = 100, Default = 75, Suffix = "%", Flag = "xray_transparency", Callback = function(v)
			_xeno.xray.transparency = v / 100
			for part in pairs(_xeno.xray.touched) do pcall(function() part.LocalTransparencyModifier = _xeno.xray.transparency end) end
		end })
		xrSection:Slider({ Name = "Range", Min = 50, Max = 1000, Default = 400, Suffix = "st", Flag = "xray_range", Callback = function(v)
			_xeno.xray.radius = v
		end })

		local nfdSection = tabMisc:Section({ Name = "No Fall Damage", Side = 1 })
		local nfdToggle = nfdSection:Toggle({ Name = "Enabled", Flag = "nfd_enabled", Default = false, Callback = function(state)
			_xeno.noFallDmg.enabled = state
			if state then _v_nfdEnable() else _v_nfdDisable() end
		end })
		nfdToggle:Keybind({ Name = "No Fall Dmg", Flag = "nfd_keybind", Default = Enum.KeyCode.Unknown, Mode = "Toggle", Callback = function(active)
			_xeno.noFallDmg.enabled = active
			if active then _v_nfdEnable() else _v_nfdDisable() end
		end })
		nfdSection:Slider({ Name = "Land Frames", Min = 1, Max = 10, Default = 3, Suffix = " f", Flag = "nfd_frames", Callback = function(v)
			_xeno.noFallDmg.landFrames = v
		end })

		local zoomSection = tabMisc:Section({ Name = "Zoom", Side = 1 })
		local zoomToggle = zoomSection:Toggle({ Name = "Enable Zoom", Flag = "zoom_enabled", Default = false, Callback = function(state)
			zoom.enabled = state
			if not state then
				zoom.active = false
				local cam = workspace.CurrentCamera
				if cam and zoom._preFov then cam.FieldOfView = zoom._preFov end
				zoom._cur = nil; zoom._preFov = nil
			end
		end })
		zoomToggle:Keybind({ Name = "Zoom", Flag = "zoom_keybind", Mode = "Hold", Callback = function(active)
			zoom.active = active
			if not active then
				local cam = workspace.CurrentCamera
				if cam and zoom._preFov then cam.FieldOfView = zoom._preFov end
				zoom._cur = nil; zoom._preFov = nil
			end
		end })
		zoomSection:Dropdown({ Name = "Zoom Mode", Flag = "zoom_mode", Items = {"Always", "Hold", "Toggle"}, Default = "Hold", Callback = function(opt)
			zoom.mode = opt
			zoom.active = false
			local kb = flags["zoom_keybind"]
			if kb then kb.Mode = opt end
		end })
		zoomSection:Slider({ Name = "Zoom FOV (lower = more zoom)", Min = 5, Max = 60, Default = 25, Suffix = "°", Flag = "zoom_fov", Callback = function(v) zoom.fov = v end })
		zoomSection:Slider({ Name = "Zoom Speed", Min = 1, Max = 30, Default = 12, Flag = "zoom_speed", Callback = function(v) zoom.speed = v end })

		local kcSection = tabMisc:Section({ Name = "Session Tracker", Side = 1 })
		kcSection:Toggle({ Name = "Show Overlay", Flag = "kc_show", Default = true, Callback = function(state)
			if getgenv().vaultFust and getgenv().vaultFust.killCounter then
				getgenv().vaultFust.killCounter.gui.Enabled = state
			end
		end })

		local function chGet() return getgenv().vaultFust and getgenv().vaultFust.crosshair end
		local chSection = tabMisc:Section({ Name = "Crosshair", Side = 2 })
		local chEnableToggle = chSection:Toggle({ Name = "Enable", Flag = "ch_enable", Default = false, Callback = function(state)
			local ch = chGet(); if ch then ch.cfg.enabled = state; ch.update() end
		end })
		chEnableToggle:Colorpicker({ Name = "Outer Color", Flag = "ch_color1", Default = colornew(130,80,230), Callback = function()
			-- cfg.alpha1 is OPACITY (spoke Transparency = 1 - alpha1). Thugsense
			-- Alpha is transparency and defaults to 0, so opacity = 1 - Alpha.
			-- (The old `f.Alpha or 0` set opacity to 0 → spokes fully invisible.)
			local ch = chGet(); local f = flags["ch_color1"]; if ch and f then ch.cfg.color1 = f.Color or f; ch.cfg.alpha1 = 1 - (f.Alpha or 0); ch.update() end
		end })
		chEnableToggle:Colorpicker({ Name = "Inner Color", Flag = "ch_color2", Default = colornew(130,80,230), Callback = function()
			local ch = chGet(); local f = flags["ch_color2"]; if ch and f then ch.cfg.color2 = f.Color or f; ch.cfg.alpha2 = 1 - (f.Alpha or 0); ch.update() end
		end })
		chSection:Toggle({ Name = "Outline", Flag = "ch_outline", Default = true, Callback = function(state)
			local ch = chGet(); if ch then ch.cfg.outline = state; ch.update() end
		end })
			:Colorpicker({ Name = "Outline Color", Flag = "ch_outline_color", Default = colornew(0,0,0), Callback = function()
				-- cfg.outlineAlpha is TRANSPARENCY (stroke Transparency = outlineAlpha).
				-- Thugsense Alpha (0 default) maps straight through → opaque outline.
				local ch = chGet(); local f = flags["ch_outline_color"]; if ch and f then ch.cfg.outlineColor = f.Color or f; ch.cfg.outlineAlpha = f.Alpha or 0; ch.update() end
			end })
		chSection:Dropdown({ Name = "Position", Flag = "ch_position", Items = { "Center", "Mouse", "Target" }, Default = "Center", Callback = function(v)
			local ch = chGet(); if ch then ch.cfg.position = v; ch.update() end
		end })
		chSection:Slider({ Name = "Gap", Min = 0, Max = 100, Default = 18, Flag = "ch_gap", Callback = function(v) local ch = chGet(); if ch then ch.cfg.gap = v; ch.update() end end })
		chSection:Slider({ Name = "Length", Min = 1, Max = 75, Default = 37, Flag = "ch_length", Callback = function(v) local ch = chGet(); if ch then ch.cfg.length = v; ch.update() end end })
		chSection:Slider({ Name = "Width", Min = 1, Max = 6, Default = 1, Flag = "ch_width", Callback = function(v) local ch = chGet(); if ch then ch.cfg.width = v; ch.update() end end })
		chSection:Slider({ Name = "Rotation", Min = -180, Max = 180, Default = 0, Flag = "ch_rotation", Callback = function(v) local ch = chGet(); if ch then ch.cfg.rotation = v; ch.update() end end })
		chSection:Toggle({ Name = "Spin", Flag = "ch_spin", Default = false, Callback = function(state) local ch = chGet(); if ch then ch.cfg.spin = state end end })
		chSection:Slider({ Name = "Spin Speed", Min = -5, Max = 5, Decimals = 1, Default = 1, Flag = "ch_spin_speed", Callback = function(v) local ch = chGet(); if ch then ch.cfg.spinSpeed = v end end })

		local chAnimSection = tabMisc:Section({ Name = "Crosshair Animation", Side = 2 })
		chAnimSection:Toggle({ Name = "Resize Animation", Flag = "ch_resize", Default = false, Callback = function(state) local ch = chGet(); if ch then ch.cfg.anim.resize = state end end })
		chAnimSection:Toggle({ Name = "Animate Length", Flag = "ch_anim_length", Default = false, Callback = function(state) local ch = chGet(); if ch then ch.cfg.anim.length.resize = state end end })
		chAnimSection:Slider({ Name = "Anim Length Value", Min = 1, Max = 75, Default = 19, Flag = "ch_anim_length_val", Callback = function(v) local ch = chGet(); if ch then ch.cfg.anim.length.value = v end end })
		chAnimSection:Toggle({ Name = "Animate Gap", Flag = "ch_anim_gap", Default = false, Callback = function(state) local ch = chGet(); if ch then ch.cfg.anim.gap.resize = state end end })
		chAnimSection:Slider({ Name = "Anim Gap Value", Min = 0, Max = 100, Default = 36, Flag = "ch_anim_gap_val", Callback = function(v) local ch = chGet(); if ch then ch.cfg.anim.gap.value = v end end })
		chAnimSection:Slider({ Name = "Anim Speed", Min = 0.01, Max = 5, Decimals = 2, Default = 1, Flag = "ch_anim_speed", Callback = function(v) local ch = chGet(); if ch then ch.cfg.anim.speed = v end end })

		local rsSection = tabMisc:Section({ Name = "Relay Station Puzzle", Side = 1 })
		rsSection:Toggle({ Name = "Show Readout", Flag = "rs_showgui", Default = false, Callback = function(state) _v_rsToggleGui(state) end })
		rsSection:Button({ Name = "Solve Puzzle", Callback = function() _xeno._v_rsSolve() end })

		local bkSection = tabMisc:Section({ Name = "Secret Bunker Notify", Side = 1 })
		bkSection:Toggle({ Name = "Show Notify", Flag = "bk_shownotify", Default = false, Callback = function(state) _v_bkToggleGui(state) end })

	end

	-- ============================================================
	-- TAB: CONFIG
	-- ============================================================
	do
		local cfgSec  = tabConfig:Section({ Name = "Config", Side = 1 })
		local listSec = tabConfig:Section({ Name = "Config List", Side = 2 })

		local CONFIG_FOLDER = "vault_fust_configs"
		if not isfolder(CONFIG_FOLDER) then pcall(makefolder, CONFIG_FOLDER) end

		local function listConfigs()
			local out = {}
			if isfolder(CONFIG_FOLDER) then
				for _, f in ipairs(listfiles(CONFIG_FOLDER)) do
					local name = f:match("([^/\\]+)%.json$")
					if name then table.insert(out, name) end
				end
			end
			return out
		end

		local selectedConfig
		local cfgListbox = listSec:Listbox({ Name = "Configs", Flag = "cfg_list", Items = listConfigs(), Callback = function(v) selectedConfig = v end })
		local function refreshList()
			-- 1:1 refresh — Listbox:Refresh with the folder's contents
			-- (the library's own RefreshConfigsList reads ITS folder, not ours)
			pcall(function() cfgListbox:Refresh(listConfigs()) end)
		end

		local cfgName
		cfgSec:Textbox({ Name = "Config Name", Flag = "cfg_name", Placeholder = "my_config", Callback = function(v) cfgName = v end })
		cfgSec:Button({ Name = "Create Config", Callback = function()
			local name = cfgName
			if not name or name == "" then
				library:Notification("Enter a config name first", 3, Color3.fromRGB(255, 0, 0))
				return
			end
			local path = CONFIG_FOLDER .. "/" .. name .. ".json"
			if isfile(path) then
				library:Notification("Config '" .. name .. ".json' already exists", 3, Color3.fromRGB(255, 0, 0))
				return
			end
			local ok, data = pcall(function() return library:GetConfig() end)
			if ok and data then
				pcall(function() writefile(path, data) end)
				refreshList()
				library:Notification("Created config " .. name .. ".json", 5, Color3.fromRGB(0, 255, 0))
			end
		end })
		cfgSec:Button({ Name = "Save Config", Callback = function()
			local name = cfgName or selectedConfig
			if not name then
				library:Notification("Enter a config name or select one", 3, Color3.fromRGB(255, 0, 0))
				return
			end
			local ok, data = pcall(function() return library:GetConfig() end)
			if ok and data then
				pcall(function() writefile(CONFIG_FOLDER .. "/" .. name .. ".json", data) end)
				refreshList()
				library:Notification("Saved config " .. name .. ".json", 5, Color3.fromRGB(0, 255, 0))
			end
		end })
		cfgSec:Button({ Name = "Load Selected", Callback = function()
			if not selectedConfig then
				library:Notification("Select a config first", 3, Color3.fromRGB(255, 0, 0))
				return
			end
			local ok, content = pcall(function() return readfile(CONFIG_FOLDER .. "/" .. selectedConfig .. ".json") end)
			if not (ok and content) then return end
			local HttpService = game:GetService("HttpService")
			local decoded
			if not pcall(function() decoded = HttpService:JSONDecode(content) end) or type(decoded) ~= "table" then
				library:Notification("Invalid config file", 3, Color3.fromRGB(255, 0, 0))
				return
			end
			-- Split into theme entries (applied synchronously first, all at once)
			-- and non-theme entries (applied in batches across frames).
			-- Theme entries must all land before the first task.wait() so the
			-- library's accent/palette is fully committed before any toggle or
			-- slider renders itself — batch yields would let frames fire between
			-- theme and non-theme entries, causing a one-frame revert flash.
			local themeEntries = {}
			local otherEntries = {}
			for name, value in decoded do
				if name:sub(1, 5) == "Theme" then
					table.insert(themeEntries, { name, value })
				else
					table.insert(otherEntries, { name, value })
				end
			end

			-- Reconstruct a Color3 from the JSON-decoded serialized form.
			-- Thugsense's GetConfig() serializes Color3 values via their .R/.G/.B
			-- properties (0-1 floats), so after JSONDecode a colorpicker entry looks
			-- like: { Color = {R=r, G=g, B=b}, Alpha = a }  where Color is a plain
			-- Lua table, NOT a Color3.  Passing that table straight to SetFlags causes
			-- the library to reject it silently, leaving the flag at its default.
			-- This helper turns {R,G,B} tables back into real Color3 values.
			local function _deserColor(c)
				if typeof(c) == "Color3" then return c end
				if type(c) == "table" then
					local r = c.R or c.r or 0
					local g = c.G or c.g or 0
					local b = c.B or c.b or 0
					-- values may be 0-1 floats (Color3 property) or 0-255 ints
					if r > 1 or g > 1 or b > 1 then
						return Color3.fromRGB(r, g, b)
					end
					return Color3.new(r, g, b)
				end
				return nil
			end

			local function _applyEntry(name, value)
				local setFn = library.SetFlags[name]
				if not setFn then return end
				if type(value) == "table" and value.Key then
					-- keybind: pass whole decoded table (library reconstructs internally)
					pcall(setFn, value)
				elseif type(value) == "table" and value.Color ~= nil then
					-- colorpicker: reconstruct Color3 from the JSON-decoded color table
					local col = _deserColor(value.Color)
					if col then
						pcall(setFn, col, value.Alpha or 0)
					end
				else
					pcall(setFn, value)
				end
			end

			task.spawn(function()
				-- Phase 1: all theme entries synchronously — no yield in between
				for _, entry in ipairs(themeEntries) do
					_applyEntry(entry[1], entry[2])
				end
				-- Re-push theme: write library.Theme[key] AND call ChangeTheme so
				-- every code path (direct table reads + callback listeners) sees the colour.
				-- Must mirror what applyTheme() does, otherwise toggles that read
				-- library.Theme directly get the default colour even after ChangeTheme fires.
				local function _repushTheme()
					for key in library.Theme do
						local cp = flags["Theme" .. key]
						if type(cp) == "table" then
							-- cp.Color is a real Color3 after a successful setFn call;
							-- fall back to _deserColor in case SetFlags stored a table
							local col = _deserColor(cp.Color)
							if col then
								library.Theme[key] = col               -- write the table
								pcall(function() library:ChangeTheme(key, col) end)  -- fire listeners
							end
						end
					end
				end

				_repushTheme()   -- Phase-1 immediate commit

				-- Phase 2: all other entries in batches (safe to yield now)
				local index = 0
				while index < #otherEntries do
					local batchEnd = math.min(index + 8, #otherEntries)
					for j = index + 1, batchEnd do
						_applyEntry(otherEntries[j][1], otherEntries[j][2])
					end
					index = batchEnd
					task.wait()
				end

				_repushTheme()   -- post-Phase-2 synchronous commit

				-- Deferred commit: catches toggles Thugsense renders one step after SetFlags
				task.defer(_repushTheme)
				library:Notification("Successfully loaded config", 5, Color3.fromRGB(0, 255, 0))
			end)
		end })
		cfgSec:Button({ Name = "Delete Selected", Callback = function()
			if not selectedConfig then
				library:Notification("Select a config first", 3, Color3.fromRGB(255, 0, 0))
				return
			end
			pcall(function() delfile(CONFIG_FOLDER .. "/" .. selectedConfig .. ".json") end)
			selectedConfig = nil
			refreshList()
			library:Notification("Deleted config", 5, Color3.fromRGB(0, 255, 0))
		end })
		cfgSec:Button({ Name = "Refresh Configs", Callback = function()
			refreshList()
		end })
	end

	-- ============================================================
	-- TAB: SETTINGS
	-- ============================================================
	do
		local uiSec = tabSettings:Section({ Name = "Settings", Side = 2 })

		-- ── Theme presets ─────────────────────────────────────────
		-- Full palettes, not just accent. mkTheme builds a cohesive dark
		-- scheme from a base background colour (the darkest layer) plus an
		-- accent — every surface layer is derived by brightening the base so
		-- panels, elements and hovers stay in the same colour family.
		local function mkTheme(accent, r, g, b)
			local function sc(m)
				return colornew(mathmin(r * m, 255), mathmin(g * m, 255), mathmin(b * m, 255))
			end
			return {
				["Background"]      = colornew(r, g, b),
				["Inline"]          = sc(1.35),
				["Page Background"] = sc(1.95),
				["Border"]          = colornew(mathmax(r - 6, 0), mathmax(g - 6, 0), mathmax(b - 6, 0)),
				["Outline"]         = sc(1.75),
				["Accent"]          = accent,
				["Element"]         = sc(2.15),
				["Hovered Element"] = sc(2.7),
				["Text"]            = colornew(220, 220, 225),
				["Text Border"]     = colornew(0, 0, 0),
			}
		end

		-- ordered so related themes group and the default stays first
		local THEME_ORDER = {
			"Purple (default)", "Amethyst", "Lavender", "Vaporwave", "Synthwave",
			"Midnight", "Deep Sea", "Ocean", "Arctic", "Nord",
			"Crimson", "Blood Moon", "Ember", "Sunset", "Rose Gold",
			"Emerald", "Forest", "Matrix", "Toxic", "Mint",
			"Cyberpunk", "Hot Pink", "Bubblegum", "Gold", "Honey",
			"Aqua", "Cyan Glow", "Steel", "Monochrome", "Dracula",
		}
		local THEME_PRESETS = {
			["Purple (default)"] = mkTheme(colornew(235, 157, 255), 15, 15, 20),
			["Amethyst"]         = mkTheme(colornew(170, 90, 255),  16, 12, 22),
			["Lavender"]         = mkTheme(colornew(185, 160, 255), 18, 16, 24),
			["Vaporwave"]        = mkTheme(colornew(255, 110, 220), 20, 12, 26),
			["Synthwave"]        = mkTheme(colornew(255, 60, 120),  18, 10, 28),
			["Midnight"]         = mkTheme(colornew(90, 160, 255),  12, 14, 22),
			["Deep Sea"]         = mkTheme(colornew(60, 120, 255),  8, 12, 24),
			["Ocean"]            = mkTheme(colornew(40, 200, 220),  10, 18, 22),
			["Arctic"]           = mkTheme(colornew(150, 220, 255), 16, 20, 24),
			["Nord"]             = mkTheme(colornew(136, 192, 208), 18, 22, 30),
			["Crimson"]          = mkTheme(colornew(220, 40, 70),   20, 12, 14),
			["Blood Moon"]       = mkTheme(colornew(200, 30, 30),   18, 10, 10),
			["Ember"]            = mkTheme(colornew(255, 90, 40),    18, 10, 8),
			["Sunset"]           = mkTheme(colornew(255, 140, 50),  22, 16, 12),
			["Rose Gold"]        = mkTheme(colornew(255, 160, 150), 22, 16, 16),
			["Emerald"]          = mkTheme(colornew(60, 220, 130),  12, 20, 16),
			["Forest"]           = mkTheme(colornew(110, 200, 90),  12, 18, 12),
			["Matrix"]           = mkTheme(colornew(40, 255, 90),   8, 14, 8),
			["Toxic"]            = mkTheme(colornew(170, 255, 40),  14, 18, 10),
			["Mint"]             = mkTheme(colornew(120, 255, 200), 12, 20, 18),
			["Cyberpunk"]        = mkTheme(colornew(255, 60, 200),  18, 10, 22),
			["Hot Pink"]         = mkTheme(colornew(255, 70, 160),  22, 10, 18),
			["Bubblegum"]        = mkTheme(colornew(255, 130, 200), 24, 16, 22),
			["Gold"]             = mkTheme(colornew(255, 210, 80),  20, 18, 10),
			["Honey"]            = mkTheme(colornew(255, 190, 90),  22, 18, 12),
			["Aqua"]             = mkTheme(colornew(70, 230, 240),  10, 18, 20),
			["Cyan Glow"]        = mkTheme(colornew(90, 230, 230),  10, 16, 20),
			["Steel"]            = mkTheme(colornew(140, 160, 190), 16, 18, 22),
			["Monochrome"]       = mkTheme(colornew(230, 230, 230), 16, 16, 18),
			["Dracula"]          = mkTheme(colornew(189, 147, 249), 22, 20, 30),
		}

		-- apply every key of a theme live, and keep each theme colorpicker's
		-- swatch in sync so the per-colour editors below reflect the preset
		local function applyTheme(theme)
			if not theme then return end
			for key, col in theme do
				library.Theme[key] = col
				pcall(function() library:ChangeTheme(key, col) end)
				local f = flags["Theme" .. key]
				if type(f) == "table" and f.Set then pcall(function() f:Set(col) end) end
			end
		end

		uiSec:Dropdown({ Name = "Theme Preset", Flag = "theme_preset", Items = THEME_ORDER, Default = "Purple (default)", Callback = function(v)
			applyTheme(THEME_PRESETS[v])
		end })

		-- 1:1 with thugsense src Settings tab — theme editor over Library.Theme
		for themeIndex, themeValue in library.Theme do
			uiSec:Label({ Name = themeIndex, Alignment = "Left" }):Colorpicker({ Name = themeIndex, Default = themeValue, Flag = "Theme" .. themeIndex, Callback = function(Color)
				library.Theme[themeIndex] = Color
				library:ChangeTheme(themeIndex, Color)
			end})
		end

		uiSec:Label({ Name = "Menu Keybind", Alignment = "Left" }):Keybind({ Name = "Menu Keybind", Flag = "ui_menukey", Default = Enum.KeyCode.RightShift, Mode = "Toggle", Callback = function()
			-- sync the chosen key so the library's own handler opens/closes the menu
			local kb = flags["ui_menukey"]
			if kb and kb.Key then library.MenuKeybind = tostring(kb.Key) end
		end})
		-- apply the default key immediately (library default is Z otherwise)
		library.MenuKeybind = Enum.KeyCode.RightShift

		uiSec:Toggle({ Name = "Watermark", Flag = "ui_watermark", Default = true, Callback = function(Value)
			if _Watermark and _Watermark.SetVisibility then _Watermark:SetVisibility(Value) end
		end })

		uiSec:Toggle({ Name = "Keybind List", Flag = "ui_keybindlist", Default = false, Callback = function(Value)
			if _KeybindList and _KeybindList.SetVisibility then _KeybindList:SetVisibility(Value) end
		end })

		uiSec:Dropdown({ Name = "Tweening Style", Flag = "Tweening Style", Default = "Exponential", Items = {"Linear", "Sine", "Quad", "Cubic", "Quart", "Quint", "Exponential", "Circular", "Back", "Elastic", "Bounce"}, Callback = function(Value)
			library.Tween.Style = Enum.EasingStyle[Value]
		end })

		uiSec:Dropdown({ Name = "Tweening Direction", Flag = "Tweening Direction", Default = "Out", Items = {"In", "Out", "InOut"}, Callback = function(Value)
			library.Tween.Direction = Enum.EasingDirection[Value]
		end })

		uiSec:Slider({ Name = "Tweening Time", Min = 0, Max = 5, Default = 0.25, Decimals = 0.01, Flag = "Tweening Time", Callback = function(Value)
			library.Tween.Time = Value
		end })

		uiSec:Button({ Name = "Notification test", Callback = function()
			library:Notification("This is a notification", 5, library.Theme.Accent or Color3.fromRGB(235, 157, 255))
		end })

		uiSec:Button({ Name = "Unload library", Callback = function()
			if _G.__vaultFustUnload then pcall(_G.__vaultFustUnload) end
			if library.Unload then pcall(function() library:Unload() end) end
		end })
	end

	-- show "None" on unbound keybinds (the library's placeholder is "MB2",
	-- which misleads people into thinking a bind exists). Set({Key = "None"})
	-- never matches any input, so the binds stay unused. Aim Lock (Q),
	-- Farm Aura (E) and Menu Key (Right Shift) have real keys and are skipped.
	local unboundKeybinds = { "world_esp_keybind", "sa_lock", "tb_keybind", "as_keybind", "fc_keybind", "sb_keybind", "tp3_keybind", "zoom_keybind", "nfd_keybind", "ast_keybind", "xray_keybind" }
	for _, kbFlag in ipairs(unboundKeybinds) do
		local setFn = library.SetFlags[kbFlag]
		if setFn then pcall(setFn, { Key = "None" }) end
	end
	-- re-seed the SA lock: Set() above resets its Mode, but SA lock is
	-- Always-on by design (same as the src) — no key needed
	flags["sa_lock"] = { Mode = "Always", Key = "None", Toggled = true }

	return Window
end
-- ==================================================================

-- ==================================================================
-- // Session Tracker (v9.7)
-- ==================================================================
task.spawn(function()
	local TweenService = game:GetService("TweenService")
	-- reuse top-level players/lp refs
	local myId = lp and lp.UserId or 0
	local sessionStart = tick()

	local myName = lp and lp.Name or ""
	local sessionKills = 0
	local sessionDeaths = 0
	local sessionHS = 0

	-- accent colors
	local accentPurple = Color3.fromRGB(130, 80, 230)
	local accentGreen  = Color3.fromRGB(80, 220, 120)
	local accentRed    = Color3.fromRGB(230, 70, 70)
	local accentYellow = Color3.fromRGB(240, 200, 60)
	local accentCyan   = Color3.fromRGB(60, 200, 230)
	local dimWhite     = Color3.fromRGB(160, 160, 170)
	local brightWhite  = Color3.fromRGB(240, 240, 245)

	local killGui = Instance.new("ScreenGui")
	killGui.Name = "VaultSessionTracker"
	killGui.ResetOnSpawn = false
	killGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	killGui.DisplayOrder = 999
	pcall(function() killGui.Parent = coregui end)
	if not killGui.Parent then killGui.Parent = lp:WaitForChild("PlayerGui") end

	-- main container
	local main = Instance.new("Frame")
	main.Name = "STMain"
	main.Size = UDim2.new(0, 180, 0, 120)
	main.Position = UDim2.new(0, 12, 0.5, -60)
	main.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
	main.BackgroundTransparency = 0.12
	main.BorderSizePixel = 0
	main.Parent = killGui

	Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

	-- accent bar top
	local topBar = Instance.new("Frame")
	topBar.Name = "TopBar"
	topBar.Size = UDim2.new(1, 0, 0, 2)
	topBar.Position = UDim2.new(0, 0, 0, 0)
	topBar.BorderSizePixel = 0
	topBar.BackgroundColor3 = accentPurple
	topBar.Parent = main

	-- gradient on accent bar
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, accentPurple),
		ColorSequenceKeypoint.new(0.5, accentCyan),
		ColorSequenceKeypoint.new(1, accentPurple),
	})
	grad.Parent = topBar

	-- subtle border glow
	local glow = Instance.new("UIStroke")
	glow.Color = accentPurple
	glow.Thickness = 1
	glow.Transparency = 0.7
	glow.Parent = main

	-- header row: title + timer
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, -16, 0, 16)
	header.Position = UDim2.new(0, 8, 0, 7)
	header.BackgroundTransparency = 1
	header.Parent = main

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(0.5, 0, 1, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = "SESSION"
	titleLbl.TextColor3 = dimWhite
	titleLbl.TextSize = 9
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Parent = header

	local timerLbl = Instance.new("TextLabel")
	timerLbl.Name = "Timer"
	timerLbl.Size = UDim2.new(0.5, 0, 1, 0)
	timerLbl.Position = UDim2.new(0.5, 0, 0, 0)
	timerLbl.BackgroundTransparency = 1
	timerLbl.Text = "00:00"
	timerLbl.TextColor3 = dimWhite
	timerLbl.TextSize = 9
	timerLbl.Font = Enum.Font.Gotham
	timerLbl.TextXAlignment = Enum.TextXAlignment.Right
	timerLbl.Parent = header

	-- stat card helper
	local function makeStat(parent, posX, posY, label, color, initVal)
		local card = Instance.new("Frame")
		card.Size = UDim2.new(0, 75, 0, 36)
		card.Position = UDim2.new(0, posX, 0, posY)
		card.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
		card.BackgroundTransparency = 0.2
		card.BorderSizePixel = 0
		card.Parent = parent
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 5)

		-- left color pip
		local pip = Instance.new("Frame")
		pip.Size = UDim2.new(0, 3, 0.6, 0)
		pip.Position = UDim2.new(0, 0, 0.2, 0)
		pip.BackgroundColor3 = color
		pip.BorderSizePixel = 0
		pip.Parent = card
		Instance.new("UICorner", pip).CornerRadius = UDim.new(0, 2)

		local valLbl = Instance.new("TextLabel")
		valLbl.Name = "Val"
		valLbl.Size = UDim2.new(1, -12, 0, 18)
		valLbl.Position = UDim2.new(0, 9, 0, 2)
		valLbl.BackgroundTransparency = 1
		valLbl.Text = tostring(initVal)
		valLbl.TextColor3 = brightWhite
		valLbl.TextSize = 15
		valLbl.Font = Enum.Font.GothamBold
		valLbl.TextXAlignment = Enum.TextXAlignment.Left
		valLbl.Parent = card

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -12, 0, 12)
		nameLbl.Position = UDim2.new(0, 9, 0, 20)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Text = label
		nameLbl.TextColor3 = dimWhite
		nameLbl.TextSize = 8
		nameLbl.Font = Enum.Font.Gotham
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.Parent = card

		return valLbl
	end

	local killVal  = makeStat(main, 8,  28, "KILLS",  accentGreen,  0)
	local deathVal = makeStat(main, 97, 28, "DEATHS", accentRed,    0)
	local hsVal    = makeStat(main, 8,  70, "HEADSHOTS", accentYellow, 0)
	local kdVal    = makeStat(main, 97, 70, "K/D",    accentCyan,   "-")

	-- flash animation on kill
	local function flashStat(valLabel, color)
		local orig = valLabel.TextColor3
		valLabel.TextColor3 = color
		TweenService:Create(valLabel, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			TextColor3 = brightWhite
		}):Play()
	end

	local function updateDisplay()
		killVal.Text = tostring(sessionKills)
		deathVal.Text = tostring(sessionDeaths)
		hsVal.Text = tostring(sessionHS)
		kdVal.Text = sessionDeaths > 0 and string.format("%.2f", sessionKills / sessionDeaths) or "-"
	end

	-- session timer
	task.spawn(function()
		while killGui and killGui.Parent do
			local elapsed = mathfloor(tick() - sessionStart)
			local m = mathfloor(elapsed / 60)
			local s = elapsed % 60
			if m >= 60 then
				local h = mathfloor(m / 60)
				timerLbl.Text = string.format("%d:%02d:%02d", h, m % 60, s)
			else
				timerLbl.Text = string.format("%02d:%02d", m, s)
			end
			task.wait(1)
		end
	end)

	-- gradient animation (slowly shift the top bar)
	task.spawn(function()
		local offset = 0
		while killGui and killGui.Parent do
			offset = (offset + 0.003) % 1
			grad.Offset = Vector2.new(offset, 0)
			task.wait(0.03)
		end
	end)

	-- draggable
	do
		local dragging, dragStart, startPos
		main.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = main.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then dragging = false end
				end)
			end
		end)
		uis.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - dragStart
				local newX = startPos.X.Offset + delta.X
				local newY = startPos.Y.Offset + delta.Y
				-- clamp to screen bounds
				local cam = ws.CurrentCamera
				if cam then
					local vp = cam.ViewportSize
					newX = mathclamp(newX, 0, vp.X - main.AbsoluteSize.X)
					newY = mathclamp(newY, 0, vp.Y - main.AbsoluteSize.Y)
				end
				main.Position = UDim2.new(0, newX, 0, newY)
			end
		end)
	end

	-- listen for KillFeed remote
	task.spawn(function()
		local fust = game:GetService("ReplicatedStorage"):WaitForChild("Fust", 15)
		if not fust then return end
		local remotes = fust:WaitForChild("Remotes", 10)
		if not remotes then return end
		local killFeed = remotes:WaitForChild("KillFeed", 10)
		if not killFeed or not killFeed:IsA("RemoteEvent") then return end

		killFeed.OnClientEvent:Connect(function(data)
			if type(data) ~= "table" or type(data.kills) ~= "table" then return end
			for _, entry in data.kills do
				if type(entry) ~= "table" then continue end
				local isMyKill = (entry.killerId == myId) or (entry.killer == myName)
				local isMyDeath = (entry.victimId == myId) or (entry.victim == myName)
				if isMyKill and not entry.npc then
					sessionKills = sessionKills + 1
					if entry.head then
						sessionHS = sessionHS + 1
						flashStat(hsVal, accentYellow)
					end
					flashStat(killVal, accentGreen)
				end
				if isMyDeath and not entry.npc then
					sessionDeaths = sessionDeaths + 1
					flashStat(deathVal, accentRed)
				end
			end
			updateDisplay()
		end)
		print("[Vault] Session tracker ready")
	end)

	table.insert(teardown.instances, killGui)
	getgenv().vaultFust.killCounter = {
		gui = killGui,
		toggle = function()
			killGui.Enabled = not killGui.Enabled
		end,
		getStats = function()
			return { kills = sessionKills, deaths = sessionDeaths, headshots = sessionHS }
		end,
	}
end)

-- ==================================================================
-- // Crosshair (v9.7) — ported from Project Delta
-- ==================================================================
task.spawn(function()
	local UIS = uis
	local RS = run
	local camera = ws.CurrentCamera

	local cfg = {
		enabled = false,
		color1 = Color3.fromRGB(130, 80, 230),
		alpha1 = 1,
		color2 = Color3.fromRGB(130, 80, 230),
		alpha2 = 1,
		outline = true,
		outlineColor = Color3.fromRGB(0, 0, 0),
		outlineAlpha = 0,
		gap = 18,
		length = 37,
		width = 1,
		position = "Center",
		rotation = 0,
		spin = false,
		spinSpeed = 1,
		anim = {
			resize = false,
			goingOut = true,
			t = 0,
			speed = 1,
			length = { resize = false, value = 19 },
			gap = { resize = false, value = 36 },
		},
	}

	-- create gui
	local gui = Instance.new("ScreenGui")
	gui.Name = "VaultCrosshair"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
	gui.DisplayOrder = 99999
	gui.Enabled = false
	pcall(function() gui.Parent = coregui end)
	if not gui.Parent then gui.Parent = lp:WaitForChild("PlayerGui") end

	local holder = Instance.new("Frame")
	holder.Name = "CH"
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.BackgroundTransparency = 1
	holder.Position = UDim2.new(0.5, 0, 0.5, 0)
	holder.Size = UDim2.new(0, 50, 0, 50)
	holder.Parent = gui

	-- spokes: top, right, bottom, left
	local spokes = {}
	local outlines = {}
	local gradients = {}
	local spokeData = {
		{ name = "Top",    pos = UDim2.new(0.5,0, 0,0),   size = function(w,l) return UDim2.new(0,w, 0,l) end, rot = 90 },
		{ name = "Right",  pos = UDim2.new(1,0, 0.5,0),   size = function(w,l) return UDim2.new(0,l, 0,w) end, rot = 180 },
		{ name = "Bottom", pos = UDim2.new(0.5,0, 1,0),   size = function(w,l) return UDim2.new(0,w, 0,l) end, rot = -90 },
		{ name = "Left",   pos = UDim2.new(0,0, 0.5,0),   size = function(w,l) return UDim2.new(0,l, 0,w) end, rot = 0 },
	}

	for i, d in spokeData do
		local spoke = Instance.new("Frame")
		spoke.Name = d.name
		spoke.AnchorPoint = Vector2.new(0.5, 0.5)
		spoke.BorderSizePixel = 0
		spoke.BackgroundColor3 = Color3.new(1,1,1)
		spoke.Position = d.pos
		spoke.Size = d.size(1, 37)
		spoke.ZIndex = 5
		spoke.Parent = holder

		local grad = Instance.new("UIGradient")
		grad.Color = ColorSequence.new(Color3.fromRGB(130,80,230))
		grad.Rotation = d.rot
		grad.Parent = spoke

		local outline = Instance.new("UIStroke")
		outline.Color = Color3.new(0,0,0)
		outline.Thickness = 1
		outline.LineJoinMode = Enum.LineJoinMode.Miter
		outline.Parent = spoke

		spokes[i] = spoke
		gradients[i] = grad
		outlines[i] = outline
	end

	local function updateCrosshair()
		gui.Enabled = cfg.enabled
		local g, l, w = cfg.gap, cfg.length, cfg.width
		holder.Size = UDim2.new(0, l + g, 0, l + g)
		if not cfg.spin then
			holder.Rotation = cfg.rotation
		end
		if cfg.position == "Center" then
			holder.Position = UDim2.new(0.5, 0, 0.5, 0)
		end

		local cs = ColorSequence.new({
			ColorSequenceKeypoint.new(0, cfg.color1),
			ColorSequenceKeypoint.new(1, cfg.color2),
		})
		local ts = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1 - cfg.alpha1),
			NumberSequenceKeypoint.new(1, 1 - cfg.alpha2),
		})

		for i, spoke in spokes do
			spoke.Size = spokeData[i].size(w, l)
			gradients[i].Color = cs
			gradients[i].Transparency = ts
			outlines[i].Enabled = cfg.outline
			outlines[i].Color = cfg.outlineColor
			outlines[i].Transparency = cfg.outlineAlpha
		end
	end

	-- per-frame: spin, position, resize animation
	local chTargetPos = nil -- cached target screen pos
	local chFrame = 0
	table.insert(teardown.connections, RS.RenderStepped:Connect(function(dt)
		if not cfg.enabled then return end
		chFrame = chFrame + 1
		if cfg.spin then
			holder.Rotation = (holder.Rotation + cfg.spinSpeed) % 360
		end

		-- position
		local pos = cfg.position
		if pos == "Mouse" then
			local m = UIS:GetMouseLocation()
			holder.Position = UDim2.new(0, m.X, 0, m.Y)
		elseif pos == "Target" then
			-- throttle player scan to every 3rd frame
			if chFrame % 3 == 0 then
				local mousePos = UIS:GetMouseLocation()
				local bestDist = mathhuge
				local bestSP = nil
				local saTeamCheck = _xeno.silentAim and _xeno.silentAim.teamCheck
				for _, p in ipairs(vaultGetPlayers()) do
					if p == lp then continue end
					if saTeamCheck and isTeammate(p) then continue end
					local model = p.Character
					if not model then continue end
					local hum = model:FindFirstChildOfClass("Humanoid")
					if not hum or hum.Health <= 0 then continue end
					local hrp = model:FindFirstChild("HumanoidRootPart")
					if not hrp then continue end
					local sp, onScreen = camera:WorldToViewportPoint(hrp.Position)
					if not onScreen then continue end
					local dx, dy = sp.X - mousePos.X, sp.Y - mousePos.Y
					local dist = dx * dx + dy * dy
					if dist < bestDist then bestDist = dist; bestSP = sp end
				end
				chTargetPos = bestSP
			end
			if chTargetPos then
				holder.Position = UDim2.new(0, chTargetPos.X, 0, chTargetPos.Y)
			else
				holder.Position = UDim2.new(0.5, 0, 0.5, 0)
			end
		end

		-- resize animation
		local anim = cfg.anim
		local animLen = anim.length
		local animGap = anim.gap
		if anim.resize and (animLen.resize or animGap.resize) then
			local newT = (anim.t or 0) + anim.speed * dt
			if newT >= 1 then
				anim.goingOut = not anim.goingOut
				newT = 0
			end
			anim.t = newT
			local E = if anim.goingOut then newT else 1 - newT
			local baseL, baseG, baseW = cfg.length, cfg.gap, cfg.width
			local animL = if animLen.resize then baseL + (animLen.value - baseL) * E else baseL
			local animG = if animGap.resize then baseG + (animGap.value - baseG) * E else baseG
			holder.Size = UDim2.new(0, animL + animG, 0, animL + animG)
			for i, spoke in spokes do
				spoke.Size = spokeData[i].size(baseW, animL)
			end
		end
	end))

	updateCrosshair()

	-- export
	table.insert(teardown.instances, gui)
	getgenv().vaultFust.crosshair = {
		cfg = cfg,
		update = updateCrosshair,
		gui = gui,
	}
end)

-- ==================================================================
-- // init — wire the Thugsense UI
-- ==================================================================

-- movement panic reset — clears any stuck state left by an earlier run
local function resetMovement()
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 16
		hum.JumpPower = 50
		hum.PlatformStand = false
	end
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp then hrp.Anchored = false end
end
resetMovement()
table.insert(teardown.callbacks, resetMovement)

local okWire, wireError = xpcall(wireUI, debug.traceback)
if not okWire then
	warn("[fust] ui fault: " .. tostring(wireError))
end

-- ==================================================================
-- // DRAG FIX — the library's MakeDraggable starts a fresh 0.16s tween
-- //   on every mouse-move. Grabbing the frame mid-tween captures a
-- //   transient StartPosition, so it drifts and eventually jams.
-- //   We install a direct-position drag (set Position each frame while
-- //   held) that overrides the tween's output — smooth, 1:1, no drift.
-- ==================================================================
do
	local ok = pcall(function()
		local holder = library.Holder and library.Holder.Instance
		if not holder then return end

		-- the window frame is the child Frame whose subtree contains the
		-- title label reading the window name
		local mainFrame
		for _, child in ipairs(holder:GetChildren()) do
			if child:IsA("Frame") then
				for _, d in ipairs(child:GetDescendants()) do
					if d:IsA("TextLabel") and d.Text == "Vault | fust survival paid" then
						mainFrame = child
						break
					end
				end
			end
			if mainFrame then break end
		end
		if not mainFrame then return end

		local dragging = false
		local dragStart, startPos

		-- GetMouseLocation() and AbsolutePosition share the same inset-aware
		-- coordinate space, so using it for both the hit-test and the delta
		-- keeps the drag 1:1 with no inset offset.
		mainFrame.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
				-- only grab from the top title bar (~22px) so clicks on
				-- toggles/sliders/colorpickers don't start a drag
				local m = uis:GetMouseLocation()
				local rel = m.Y - mainFrame.AbsolutePosition.Y
				if rel >= 0 and rel <= 22 then
					dragging = true
					dragStart = m
					startPos = mainFrame.Position
				end
			end
		end)

		uis.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)

		run.RenderStepped:Connect(function()
			if not dragging or not startPos then return end
			local delta = uis:GetMouseLocation() - dragStart
			mainFrame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end)
	end)
	if not ok then warn("[fust] drag fix skipped") end
end
