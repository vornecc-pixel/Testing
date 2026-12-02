--[[
    OverTonight  |  Intro + System Check + Key System  (v3)

    1. Logo flies in spinning from the side and slams into center
    2. Gothic 3D title drops in letter by letter
    3. Background checks run: executor, environment, network, place, key
    4. Key box appears (skipped if a saved key is still valid)
    5. Access granted -> outro -> onFinished() runs your main script

    Edit CONFIG below, and put your real script inside onFinished().
]]

local CONFIG = {
	LOGO_ID = "rbxassetid://117814803293702",
	NAME = "OverTonight",

	KEYS = { "OVERTONIGHT-FREE" },       -- valid keys (change these)
	KEY_ENDPOINT = nil,                  -- optional: "https://yourapi.com/check?key="  (must return the word: valid)
	GET_KEY_LINK = "https://discord.gg/yourlink",
	SAVE_KEY = true,
	KEY_FILE = "OverTonight_Key.txt",
	MAX_ATTEMPTS = 5,

	WHITELIST_PLACES = nil,              -- e.g. { 1234567, 7654321 } or nil for any game
	TITLE_FONT = Enum.Font.Fantasy,      -- gothic look. Try: Antique, Fondamento, Creepster
}

local function onFinished()
	-- loadstring(game:HttpGet("YOUR_SCRIPT_URL"))()
end

---------------------------------------------------------------- services / helpers
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local PURPLE = Color3.fromRGB(150, 70, 255)
local LIGHT = Color3.fromRGB(205, 165, 255)

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function clamp01(x) return math.clamp(x, 0, 1) end
local function lerp(a, b, t) return a + (b - a) * t end
local function easeOutCubic(x) return 1 - (1 - x) ^ 3 end
local function easeOutQuart(x) return 1 - (1 - x) ^ 4 end
local function easeInCubic(x) return x ^ 3 end
local function easeOutBack(x)
	local c1 = 1.70158
	local c3 = c1 + 1
	return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

local function getParent()
	local ok, ui = pcall(function() return (gethui and gethui()) or CoreGui end)
	return ok and ui or Players.LocalPlayer:WaitForChild("PlayerGui")
end

local root = getParent()
if root:FindFirstChild("OverTonightIntro") then root.OverTonightIntro:Destroy() end

local cam = workspace.CurrentCamera
local VP = cam and cam.ViewportSize or Vector2.new(1280, 720)
local H = VP.Y

---------------------------------------------------------------- gui base
local gui = new("ScreenGui", {
	Name = "OverTonightIntro", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 999999,
}, root)

local bg = new("Frame", {
	Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(5, 3, 10),
}, gui)
new("UIGradient", {
	Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(24, 8, 44), Color3.fromRGB(3, 2, 7)),
}, bg)

local stage = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, bg)
local interactive = {
	effectsEnabled = true, soundEnabled = false, skipRequested = false,
	parallax = Vector2.zero, nebulae = {}, eyes = {}, connections = {},
}

-- Slow-moving violet nebulae add depth without obscuring the UI.
for i = 1, 4 do
	local orb = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(360 + i * 90, 360 + i * 90),
		BackgroundColor3 = (i % 2 == 0) and PURPLE or Color3.fromRGB(74, 34, 150),
		BackgroundTransparency = 0.91, BorderSizePixel = 0, ZIndex = 0,
	}, stage)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, orb)
	local gradient = new("UIGradient", {
		Rotation = i * 37,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.55, 0.42),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, orb)
	interactive.nebulae[i] = {
		frame = orb, gradient = gradient,
		x = ((i - 1) % 2 == 0) and 0.18 or 0.82,
		y = i <= 2 and 0.25 or 0.78,
		phase = i * 1.7, speed = (i % 2 == 0) and -1 or 1,
	}
end

local rng = Random.new()

-- Layered, gaze-tracking eyes: offset sockets, luminous irises, and highlights
-- create a small parallax / 3D illusion while keeping them behind the logo.
local eyeLayer = new("Frame", {
	Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1,
}, stage)
local eyeSpecs = {
	{ x = 0.13, y = 0.34, w = 116, h = 52, rot = -14, depth = 0.72, phase = 0.2 },
	{ x = 0.87, y = 0.35, w = 108, h = 49, rot = 13, depth = 0.60, phase = 1.4 },
	{ x = 0.14, y = 0.76, w = 94, h = 43, rot = 12, depth = 0.48, phase = 2.1 },
	{ x = 0.86, y = 0.77, w = 126, h = 56, rot = -11, depth = 0.82, phase = 2.8 },
	{ x = 0.50, y = 0.13, w = 74, h = 34, rot = 2, depth = 0.35, phase = 3.7 },
}
for i, spec in ipairs(eyeSpecs) do
	local eye = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(spec.x, spec.y),
		Size = UDim2.fromOffset(spec.w, spec.h),
		Rotation = spec.rot, BackgroundTransparency = 1, ZIndex = 1,
	}, eyeLayer)

	local aura = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 18, 1, 16), BackgroundColor3 = PURPLE,
		BackgroundTransparency = 0.90, BorderSizePixel = 0, ZIndex = 1,
	}, eye)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, aura)
	local auraStroke = new("UIStroke", { Color = LIGHT, Thickness = 2, Transparency = 0.64 }, aura)

	local shadow = new("Frame", {
		Position = UDim2.fromOffset(3, 5), Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(8, 3, 18), BorderSizePixel = 0, ZIndex = 1,
	}, eye)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, shadow)

	local white = new("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(224, 201, 255),
		BorderSizePixel = 0, ZIndex = 1,
	}, eye)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, white)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromRGB(248, 238, 255), Color3.fromRGB(112, 68, 176)),
	}, white)
	local eyeStroke = new("UIStroke", { Color = Color3.fromRGB(210, 165, 255), Thickness = 1.5, Transparency = 0.22 }, white)

	local iris = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.39, 0.76), BackgroundColor3 = Color3.fromRGB(115, 34, 255),
		BorderSizePixel = 0, ZIndex = 1,
	}, white)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, iris)
	new("UIStroke", { Color = Color3.fromRGB(231, 192, 255), Thickness = 1, Transparency = 0.12 }, iris)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromRGB(226, 118, 255), Color3.fromRGB(58, 19, 161)),
	}, iris)

	local pupil = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromScale(0.34, 0.72), BackgroundColor3 = Color3.fromRGB(9, 3, 18),
		BorderSizePixel = 0, ZIndex = 1,
	}, iris)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, pupil)
	local glint = new("Frame", {
		Position = UDim2.fromScale(0.24, 0.18), Size = UDim2.fromScale(0.18, 0.22),
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.12,
		BorderSizePixel = 0, ZIndex = 1,
	}, iris)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, glint)

	interactive.eyes[i] = {
		frame = eye, iris = iris, aura = aura, auraStroke = auraStroke,
		eyeStroke = eyeStroke, x = spec.x, y = spec.y, depth = spec.depth,
		w = spec.w, h = spec.h, rotation = spec.rot, phase = spec.phase,
	}
end

-- stars
local stars = {}
for i = 1, 90 do
	local size = rng:NextInteger(1, 3)
	local f = new("Frame", {
		Size = UDim2.fromOffset(size, size), ZIndex = 0, BorderSizePixel = 0,
		Position = UDim2.fromScale(rng:NextNumber(), rng:NextNumber()),
		BackgroundColor3 = LIGHT, BackgroundTransparency = rng:NextNumber(0.25, 0.85),
	}, stage)
	stars[i] = { f = f, size = size, spd = 0.01 + size * 0.008 }
end

---------------------------------------------------------------- layout numbers
local LOGO_SIZE = math.clamp(H * 0.36, 160, 320)
local CY = 0.30
local TITLE_Y = 0.60
local TITLE_SIZE = math.clamp(math.floor(H * 0.085), 38, 66)

---------------------------------------------------------------- light rays (behind logo)
local rayGroup = new("CanvasGroup", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, CY),
	Size = UDim2.fromOffset(1500, 1500), BackgroundTransparency = 1,
	GroupTransparency = 1, ZIndex = 1,
}, stage)
for i = 1, 8 do
	local len = rng:NextNumber(0.55, 1)
	local ray = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(1500 * len, rng:NextInteger(3, 11)),
		Rotation = (i - 1) * (180 / 8) + rng:NextNumber(-6, 6),
		BackgroundColor3 = LIGHT, BorderSizePixel = 0,
	}, rayGroup)
	new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.3),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, ray)
end

---------------------------------------------------------------- logo layers
local function card(color, z, transp)
	return new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1,
		Image = CONFIG.LOGO_ID, ImageColor3 = color, ImageTransparency = transp or 0,
		ZIndex = z, Size = UDim2.fromOffset(0, 0),
	}, stage)
end

local ghosts = {}
for k = 1, 5 do ghosts[k] = card(PURPLE, 1, 1) end
local bloomBig = card(PURPLE, 2, 1) -- start completely hidden; reveal only after landing
local bloomSoft = card(PURPLE, 2, 1)

-- Expanding aura rings; they stay invisible while the logo is in flight.
local auraRings = {}
for i = 1, 3 do
	local ring = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, CY),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, stage)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
	local stroke = new("UIStroke", {
		Color = (i % 2 == 0) and PURPLE or LIGHT,
		Thickness = 1,
		Transparency = 1,
	}, ring)
	auraRings[i] = { frame = ring, stroke = stroke, phase = (i - 1) / 3 }
end

local DEPTH = 9
local backs = {}
for i = 1, DEPTH do
	local a = i / DEPTH
	backs[i] = card(Color3.fromRGB(lerp(95, 28, a), lerp(40, 8, a), lerp(190, 70, a)), 3 + (DEPTH - i) * 0.01)
end
local front = card(Color3.new(1, 1, 1), 10)

local function place(label, cx, cy, w, h, ox)
	label.Position = UDim2.new(cx, ox or 0, cy, 0)
	label.Size = UDim2.fromOffset(math.max(w, 2), h)
end

---------------------------------------------------------------- landing fx: flare + sparks
local flare = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, CY),
	Size = UDim2.fromOffset(0, 3), BackgroundColor3 = Color3.fromRGB(235, 215, 255),
	BorderSizePixel = 0, ZIndex = 12, BackgroundTransparency = 1,
}, stage)
new("UIGradient", {
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
	}),
}, flare)

local sparks = {}
for i = 1, 40 do
	local sz = rng:NextInteger(2, 5)
	local f = new("Frame", {
		Size = UDim2.fromOffset(sz, sz), BackgroundColor3 = (i % 3 == 0) and Color3.new(1, 1, 1) or LIGHT,
		BorderSizePixel = 0, ZIndex = 11, BackgroundTransparency = 1,
	}, stage)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
	sparks[i] = { f = f, sz = sz, on = false, x = 0, y = 0, vx = 0, vy = 0, life = 0, max = 1 }
end

local function burstSparks()
	for _, s in ipairs(sparks) do
		local a = rng:NextNumber(0, math.pi * 2)
		local sp = rng:NextNumber(220, 950)
		s.x, s.y = 0, 0
		s.vx, s.vy = math.cos(a) * sp, math.sin(a) * sp
		s.life, s.max, s.on = 0, rng:NextNumber(0.7, 1.7), true
	end
end

---------------------------------------------------------------- 3D gothic title
local DEPTH_T = 6
local PAD = DEPTH_T * 1.4 + 8
local letters = {}
local totalW = 0
for i = 1, #CONFIG.NAME do
	local ch = CONFIG.NAME:sub(i, i)
	local sz = TextService:GetTextSize(ch, TITLE_SIZE, CONFIG.TITLE_FONT, Vector2.new(500, 500))
	letters[i] = { ch = ch, w = sz.X, h = sz.Y, x = totalW }
	totalW += sz.X + 2
end
local textH = letters[1].h

local titleRoot = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, TITLE_Y),
	Size = UDim2.fromOffset(totalW + PAD, textH + PAD), BackgroundTransparency = 1,
}, bg)

for i, L in ipairs(letters) do
	local g = new("CanvasGroup", {
		Position = UDim2.new(0, L.x, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(L.w + PAD, L.h + PAD), BackgroundTransparency = 1,
		GroupTransparency = 1,
	}, titleRoot)

	-- extrusion layers (back to front)
	for d = DEPTH_T, 1, -1 do
		local k = d / DEPTH_T
		new("TextLabel", {
			Size = UDim2.fromOffset(L.w, L.h), BackgroundTransparency = 1,
			Position = UDim2.fromOffset(PAD / 2 + d * 1.4, PAD / 2 + d * 1.4),
			Font = CONFIG.TITLE_FONT, TextSize = TITLE_SIZE, Text = L.ch,
			TextColor3 = Color3.fromRGB(lerp(95, 22, k), lerp(40, 6, k), lerp(185, 48, k)),
			ZIndex = DEPTH_T - d + 1,
		}, g)
	end

	local fr = new("TextLabel", {
		Size = UDim2.fromOffset(L.w, L.h), BackgroundTransparency = 1,
		Position = UDim2.fromOffset(PAD / 2, PAD / 2), ZIndex = 20,
		Font = CONFIG.TITLE_FONT, TextSize = TITLE_SIZE, Text = L.ch, TextColor3 = Color3.new(1, 1, 1),
	}, g)
	new("UIStroke", { Color = Color3.fromRGB(40, 12, 80), Thickness = 2 }, fr)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(250, 238, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(190, 140, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 55, 215)),
		}),
	}, fr)

	-- shine layer
	local sh = new("TextLabel", {
		Size = UDim2.fromOffset(L.w, L.h), BackgroundTransparency = 1,
		Position = UDim2.fromOffset(PAD / 2, PAD / 2), ZIndex = 21,
		Font = CONFIG.TITLE_FONT, TextSize = TITLE_SIZE, Text = L.ch, TextColor3 = Color3.new(1, 1, 1),
	}, g)
	local shg = new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1),
			NumberSequenceKeypoint.new(0.5, 0.05), NumberSequenceKeypoint.new(0.6, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 20,
	}, sh)

	L.g, L.shine = g, shg
	L.tilt = (i % 2 == 0) and 1 or -1
end

local accent = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, TITLE_Y + 0.062),
	Size = UDim2.fromOffset(0, 2), BackgroundColor3 = PURPLE, BorderSizePixel = 0,
}, bg)
new("UIGradient", {
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
	}),
}, accent)

---------------------------------------------------------------- check lines
local lineBox = new("CanvasGroup", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.69),
	Size = UDim2.fromOffset(420, 100), BackgroundTransparency = 1, GroupTransparency = 1,
}, bg)
new("UIListLayout", { Padding = UDim.new(0, 2) }, lineBox)

local COL = { ok = "#b98cff", warn = "#ffcf6b", fail = "#ff5c7a", wait = "#7d6aa0" }
local function addLine(label)
	local l = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.Code,
		TextSize = 14, RichText = true, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
	}, lineBox)
	local obj = {}
	function obj.set(state, tag, detail)
		l.Text = string.format('<font color="%s">[%s]</font> <font color="#e6d6ff">%s</font>  <font color="#8f7bb5">%s</font>',
			COL[state], tag, label, detail or "")
	end
	obj.set("wait", " .. ", "")
	return obj
end

---------------------------------------------------------------- key panel
local keyPanel = new("CanvasGroup", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.69),
	Size = UDim2.fromOffset(400, 100), BackgroundTransparency = 1, GroupTransparency = 1, Visible = false,
}, bg)

local keyBox = new("TextBox", {
	Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Color3.fromRGB(20, 10, 38),
	PlaceholderText = "ENTER YOUR KEY", PlaceholderColor3 = Color3.fromRGB(120, 95, 165),
	Text = "", ClearTextOnFocus = false, Font = Enum.Font.Code, TextSize = 16,
	TextColor3 = Color3.fromRGB(235, 220, 255), BorderSizePixel = 0,
}, keyPanel)
new("UICorner", { CornerRadius = UDim.new(0, 6) }, keyBox)
local keyStroke = new("UIStroke", { Color = PURPLE, Thickness = 1.5, Transparency = 0.3 }, keyBox)

local function mkButton(text, x, w)
	local b = new("TextButton", {
		Position = UDim2.new(x, 0, 0, 52), Size = UDim2.new(w, -4, 0, 36),
		BackgroundColor3 = Color3.fromRGB(70, 28, 140), BorderSizePixel = 0, AutoButtonColor = true,
		Font = Enum.Font.GothamBold, TextSize = 13, Text = text, TextColor3 = Color3.fromRGB(240, 228, 255),
	}, keyPanel)
	new("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	new("UIStroke", { Color = LIGHT, Thickness = 1, Transparency = 0.6 }, b)
	return b
end
local verifyBtn = mkButton("VERIFY", 0, 0.6)
local getKeyBtn = mkButton("GET KEY", 0.6, 0.4)

---------------------------------------------------------------- status + bar
local status = new("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.855),
	Size = UDim2.fromOffset(420, 20), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium,
	TextSize = 13, TextColor3 = Color3.fromRGB(165, 125, 225), Text = "", TextTransparency = 1,
}, bg)

local barBack = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.9),
	Size = UDim2.fromOffset(380, 4), BackgroundColor3 = Color3.fromRGB(35, 18, 62),
	BorderSizePixel = 0, BackgroundTransparency = 1,
}, bg)
local barFill = new("Frame", {
	Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
	BackgroundTransparency = 1,
}, barBack)
new("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(105, 35, 215), Color3.fromRGB(220, 165, 255)),
}, barFill)
local tip = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(10, 10),
	BackgroundColor3 = Color3.fromRGB(235, 205, 255), BackgroundTransparency = 1, BorderSizePixel = 0,
}, barFill)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, tip)

local flash = new("Frame", {
	Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(200, 150, 255),
	BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 20,
}, gui)
local cover = new("Frame", {
	Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 50,
}, gui)

---------------------------------------------------------------- timeline
local FLY_START, FLY_TIME = 0.5, 1.9
local LAND_T = FLY_START + FLY_TIME
local TITLE_START = LAND_T + 0.1

local function pose(tt)
	local p = clamp01((tt - FLY_START) / FLY_TIME)
	local x = lerp(-0.75, 0.5, easeOutCubic(p))
	local y = CY - 0.16 * (1 - easeOutCubic(p))
	local a = (1 - easeOutQuart(p)) * math.pi * 10
	if tt > LAND_T then
		local k = clamp01((tt - LAND_T) / 1.2)
		a += math.sin((tt - LAND_T) * 0.9) * 0.32 * k
		y += math.sin(tt * 1.5) * 0.006 * k
	end
	if tt < FLY_START then x = -0.75 end
	return x, y, a, p
end

local t0 = os.clock()
local function now() return os.clock() - t0 end
local function waitUntil(sec) while now() < sec do task.wait() end end

local landed, shaking, shakeT = false, false, 0
local outroT, runMain = nil, false
local progress, progressTarget = 0, 0
local barShown = false

-- Compact control deck: fast-forward affects only the intro animation, never the checks/key gate.
do
	local UIS = game:GetService("UserInputService")
	local hud = new("CanvasGroup", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 80,
	}, gui)
	interactive.hud = hud
	interactive.inputService = UIS

	local badge = new("Frame", {
		Position = UDim2.fromOffset(22, 20), Size = UDim2.fromOffset(250, 44),
		BackgroundColor3 = Color3.fromRGB(13, 8, 24), BackgroundTransparency = 0.18,
		BorderSizePixel = 0, ZIndex = 81,
	}, hud)
	new("UICorner", { CornerRadius = UDim.new(0, 10) }, badge)
	new("UIStroke", { Color = PURPLE, Thickness = 1, Transparency = 0.45 }, badge)
	new("Frame", {
		Position = UDim2.fromOffset(10, 12), Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = LIGHT, BorderSizePixel = 0, ZIndex = 82,
	}, badge)
	local badgeText = new("TextLabel", {
		Position = UDim2.fromOffset(26, 5), Size = UDim2.new(1, -34, 0, 16),
		BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = LIGHT,
		Text = "OVERTONIGHT  /  BOOT SEQUENCE", TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 82,
	}, badge)
	local badgeSub = new("TextLabel", {
		Position = UDim2.fromOffset(26, 22), Size = UDim2.new(1, -34, 0, 14),
		BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(143, 116, 185),
		Text = "INITIALIZING VISUAL SYSTEMS", TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 82,
	}, badge)
	interactive.bootLabel = badgeSub

	local controls = new("Frame", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 20),
		Size = UDim2.fromOffset(306, 42), BackgroundTransparency = 1, ZIndex = 81,
	}, hud)
	local clickSound = Instance.new("Sound")
	clickSound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
	clickSound.Volume = 0.22
	clickSound.Parent = game:GetService("SoundService")
	interactive.clickSound = clickSound

	local function ping()
		if interactive.soundEnabled then pcall(function() clickSound:Play() end) end
	end
	local function makeButton(text, x, width, callback)
		local b = new("TextButton", {
			Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(width, 38),
			BackgroundColor3 = Color3.fromRGB(25, 14, 43), BackgroundTransparency = 0.08,
			BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.GothamBold,
			Text = text, TextSize = 10, TextColor3 = Color3.fromRGB(221, 202, 255),
			ZIndex = 82,
		}, controls)
		new("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
		local outline = new("UIStroke", { Color = PURPLE, Thickness = 1, Transparency = 0.48 }, b)
		local scale = new("UIScale", { Scale = 1 }, b)
		b.MouseEnter:Connect(function()
			TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(58, 29, 92) }):Play()
			TweenService:Create(outline, TweenInfo.new(0.12), { Transparency = 0.05, Color = LIGHT }):Play()
			TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1.045 }):Play()
		end)
		b.MouseLeave:Connect(function()
			TweenService:Create(b, TweenInfo.new(0.16), { BackgroundColor3 = Color3.fromRGB(25, 14, 43) }):Play()
			TweenService:Create(outline, TweenInfo.new(0.16), { Transparency = 0.48, Color = PURPLE }):Play()
			TweenService:Create(scale, TweenInfo.new(0.16), { Scale = 1 }):Play()
		end)
		b.Activated:Connect(function()
			ping()
			TweenService:Create(scale, TweenInfo.new(0.08), { Scale = 0.95 }):Play()
			task.delay(0.09, function() if scale.Parent then TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play() end end)
			callback(b)
		end)
		return b
	end

	interactive.skipButton = makeButton(">>  SKIP INTRO", 0, 112, function(button)
		interactive.skipRequested = true
		button.Text = ">>  FAST-FORWARDING"
	end)
	interactive.fxButton = makeButton("FX  /  ON", 118, 82, function(button)
		interactive.effectsEnabled = not interactive.effectsEnabled
		button.Text = interactive.effectsEnabled and "FX  /  ON" or "FX  /  OFF"
		button.TextColor3 = interactive.effectsEnabled and LIGHT or Color3.fromRGB(150, 135, 165)
	end)
	interactive.soundButton = makeButton("SOUND  /  OFF", 206, 100, function(button)
		interactive.soundEnabled = not interactive.soundEnabled
		button.Text = interactive.soundEnabled and "SOUND  /  ON" or "SOUND  /  OFF"
		button.TextColor3 = interactive.soundEnabled and LIGHT or Color3.fromRGB(150, 135, 165)
		if interactive.soundEnabled then ping() end
	end)

	local hint = new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.fromOffset(420, 18), BackgroundTransparency = 1,
		Font = Enum.Font.Code, TextSize = 10, TextColor3 = Color3.fromRGB(123, 102, 153),
		Text = "SPACE  SKIP ANIMATION     F  TOGGLE FX     M  TOGGLE SOUND",
		ZIndex = 82,
	}, hud)

	table.insert(interactive.connections, UIS.InputBegan:Connect(function(input, processed)
		if processed or UIS:GetFocusedTextBox() then return end
		if input.KeyCode == Enum.KeyCode.Space then interactive.skipButton:Activate()
		elseif input.KeyCode == Enum.KeyCode.F then interactive.fxButton:Activate()
		elseif input.KeyCode == Enum.KeyCode.M then interactive.soundButton:Activate() end
	end))
end

local function onLand()
	landed, shaking, shakeT = true, interactive.effectsEnabled, 0
	if interactive.effectsEnabled then
		burstSparks()
		flash.BackgroundTransparency = 0.5
		TweenService:Create(flash, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
	end
	task.delay(0.9, function()
		TweenService:Create(accent, TweenInfo.new(0.8, Enum.EasingStyle.Quart), { Size = UDim2.fromOffset(math.min(totalW + 40, 420), 2) }):Play()
	end)
end

local conn = RunService.RenderStepped:Connect(function(dt)
	if interactive.skipRequested and not landed then t0 = os.clock() - LAND_T - 0.01 end
	local t = now()
	local px, py, ang, p = pose(t)
	if t >= LAND_T and not landed then onLand() end
	local sinceLand = math.max(0, t - LAND_T)

	-- mouse parallax and slow nebula drift
	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or VP
	local pointer = interactive.inputService:GetMouseLocation()
	local targetParallax = interactive.effectsEnabled and Vector2.new(
		math.clamp((pointer.X / math.max(viewport.X, 1) - 0.5) * -18, -10, 10),
		math.clamp((pointer.Y / math.max(viewport.Y, 1) - 0.5) * -12, -7, 7)
	) or Vector2.zero
	interactive.parallax = interactive.parallax:Lerp(targetParallax, math.min(dt * 3.5, 1))
	if not shaking then stage.Position = UDim2.fromOffset(interactive.parallax.X, interactive.parallax.Y) end
	eyeLayer.Visible = interactive.effectsEnabled
	local gazeX = math.clamp((pointer.X / math.max(viewport.X, 1) - 0.5) * 2, -1, 1)
	local gazeY = math.clamp((pointer.Y / math.max(viewport.Y, 1) - 0.5) * 2, -1, 1)
	for _, eye in ipairs(interactive.eyes) do
		local pulse = 0.5 + 0.5 * math.sin(t * 2.1 + eye.phase)
		eye.frame.Position = UDim2.new(eye.x, interactive.parallax.X * eye.depth * 0.7, eye.y, interactive.parallax.Y * eye.depth * 0.7)
		eye.frame.Rotation = eye.rotation + math.sin(t * 0.65 + eye.phase) * 2.4
		eye.frame.Size = UDim2.fromOffset(eye.w * (1 + pulse * 0.018), eye.h * (1 + pulse * 0.025))
		eye.iris.Position = UDim2.new(0.5, gazeX * 7, 0.5, gazeY * 3.5)
		eye.aura.BackgroundTransparency = 0.94 - pulse * 0.06
		eye.auraStroke.Transparency = 0.78 - pulse * 0.28
		eye.eyeStroke.Transparency = 0.38 - pulse * 0.16
	end
	local drift = interactive.effectsEnabled and 1 or 0
	for _, orb in ipairs(interactive.nebulae) do
		orb.frame.Position = UDim2.new(orb.x, math.sin(t * 0.18 * orb.speed + orb.phase) * 24 * drift, orb.y, math.cos(t * 0.14 + orb.phase) * 18 * drift)
		orb.frame.Rotation = math.sin(t * 0.12 + orb.phase) * 18 * drift
		orb.gradient.Offset = Vector2.new(math.sin(t * 0.08 + orb.phase) * 0.18 * drift, 0)
	end

	-- outro
	local mul, fadeOut = 1, 0
	if outroT then
		local o = clamp01((os.clock() - outroT) / 1.0)
		mul = 1 + 0.7 * easeInCubic(o)
		fadeOut = o
		cover.BackgroundTransparency = 1 - easeInCubic(o)
	end
	if interactive.hud then interactive.hud.GroupTransparency = fadeOut end

	-- logo
	local c, s = math.abs(math.cos(ang)), math.sin(ang)
	local h = LOGO_SIZE * mul
	local w = h * c
	place(front, px, py, w, h, 0)
	front.ImageTransparency = fadeOut * 0.6
	for i, b in ipairs(backs) do
		place(b, px, py, w, h, s * i * 2.4)
		b.ImageTransparency = fadeOut * 0.6
	end

	local pulse = 0.5 + 0.5 * math.sin(t * 2.2)
	local boost = landed and math.exp(-sinceLand * 2.6) or 0
	-- The halo fades in after the logo has reached center; it is fully off during flight.
	local glowIn = landed and clamp01(sinceLand / 0.65) or 0
	local glowFade = glowIn * (1 - fadeOut) * (interactive.effectsEnabled and 1 or 0)

	place(bloomSoft, px, py, w * (1.18 + boost * 0.25), h * (1.18 + boost * 0.25), 0)
	bloomSoft.ImageTransparency = 1 - glowFade * (0.20 + pulse * 0.10 + boost * 0.28)
	place(bloomBig, px, py, w * (1.55 + boost * 0.5), h * (1.55 + boost * 0.5), 0)
	bloomBig.ImageTransparency = 1 - glowFade * (0.08 + pulse * 0.07 + boost * 0.18)

	-- Repeating expanding rings add a soft magical pulse around the settled logo.
	for i, ring in ipairs(auraRings) do
		ring.frame.Visible = landed
		ring.frame.Position = UDim2.fromScale(px, py)
		if glowFade > 0 then
			local phase = (sinceLand * 0.35 + ring.phase) % 1
			local diameter = LOGO_SIZE * (1.25 + phase * 0.95)
			local opacity = glowFade * (1 - phase) * 0.72
			ring.frame.Size = UDim2.fromOffset(diameter, diameter)
			ring.frame.Rotation = sinceLand * (i % 2 == 0 and 10 or -10)
			ring.stroke.Thickness = 1 + opacity * 2
			ring.stroke.Transparency = 1 - opacity
		else
			ring.stroke.Transparency = 1
		end
	end

	-- motion trail
	local flightFade = 1 - clamp01((t - LAND_T) / 0.25)
	for k, g in ipairs(ghosts) do
		local gx, gy, ga = pose(t - k * 0.04)
		place(g, gx, gy, h * math.abs(math.cos(ga)), h, 0)
		g.ImageTransparency = 1 - (0.5 - k * 0.08) * flightFade * (1 - p) ^ 0.4
	end

	-- rotating light rays
	local rayAmt = glowFade
	rayGroup.Rotation = t * 5
	rayGroup.GroupTransparency = 1 - rayAmt * (0.5 + 0.12 * pulse + boost * 0.3)

	-- anamorphic flare
	if landed and interactive.effectsEnabled then
		local fw = 1600 * easeOutCubic(clamp01(sinceLand / 0.45))
		flare.Size = UDim2.fromOffset(fw, 2 + boost * 6)
		flare.BackgroundTransparency = clamp01(1 - (0.12 + boost * 0.88)) * (1 - fadeOut) + fadeOut
	else
		flare.BackgroundTransparency = 1
	end

	-- sparks
	for _, sp in ipairs(sparks) do
		if not interactive.effectsEnabled then
			sp.on = false
			sp.f.BackgroundTransparency = 1
		elseif sp.on then
			sp.life += dt
			local k = sp.life / sp.max
			if k >= 1 then
				sp.on = false
				sp.f.BackgroundTransparency = 1
			else
				local drag = 0.9 ^ (dt * 60)
				sp.vx *= drag; sp.vy = sp.vy * drag + 140 * dt
				sp.x += sp.vx * dt; sp.y += sp.vy * dt
				sp.f.Position = UDim2.fromOffset(VP.X * 0.5 + sp.x, H * CY + sp.y)
				sp.f.BackgroundTransparency = k ^ 2
				local sz = sp.sz * (1 - k * 0.6)
				sp.f.Size = UDim2.fromOffset(sz, sz)
			end
		end
	end

	-- stars
	local warp = clamp01(t / 0.5) * (1 - p)
	for _, st in ipairs(stars) do
		local pos = st.f.Position
		local x = pos.X.Scale - (st.spd + warp * 0.9 * st.size / 3) * dt
		if x < -0.1 then
			st.f.Position = UDim2.fromScale(1.02, rng:NextNumber())
		else
			st.f.Position = UDim2.fromScale(x, pos.Y.Scale)
		end
		st.f.Size = UDim2.fromOffset(st.size + warp * st.size * 35, st.size)
	end

	-- 3D title letters
	local sweep = ((t * 0.5) % 3) * 1.0 -- global band position 0..3 (only 0..1.2 visible)
	for i, L in ipairs(letters) do
		local lt = (t - TITLE_START - (i - 1) * 0.07) / 0.6
		local base = 1 - clamp01(lt * 2.5)
		if lt <= 0 then
			L.g.GroupTransparency = 1
		else
			local e = easeOutBack(clamp01(lt))
			local bob = lt > 1 and math.sin(t * 1.8 + i * 0.55) * 2.5 or 0
			L.g.Position = UDim2.new(0, L.x, 0.5, (1 - e) * -90 + bob)
			L.g.Rotation = (1 - e) * 28 * L.tilt
			L.g.GroupTransparency = math.max(base, fadeOut)
			local band = (sweep - (L.x / totalW) * 1.0) * (totalW / L.w) * 0.35
			L.shine.Offset = Vector2.new(math.clamp(band - 1, -1, 1), 0)
		end
	end

	-- shake
	if shaking and interactive.effectsEnabled then
		shakeT += dt
		local k = clamp01(1 - shakeT / 0.4)
		stage.Position = UDim2.fromOffset(rng:NextNumber(-1, 1) * 9 * k, rng:NextNumber(-1, 1) * 9 * k)
		if shakeT > 0.4 then shaking = false; stage.Position = UDim2.fromOffset(interactive.parallax.X, interactive.parallax.Y) end
	elseif shaking then
		shaking = false
		stage.Position = UDim2.fromOffset(interactive.parallax.X, interactive.parallax.Y)
	end

	-- progress bar
	progress += (progressTarget - progress) * math.min(dt * 4, 1)
	barFill.Size = UDim2.fromScale(clamp01(progress), 1)

	if outroT and os.clock() - outroT > 1.05 then
		conn:Disconnect()
		for _, connection in ipairs(interactive.connections) do pcall(function() connection:Disconnect() end) end
		if interactive.clickSound then pcall(function() interactive.clickSound:Destroy() end) end
		gui:Destroy()
		if runMain then onFinished() end
	end
end)

---------------------------------------------------------------- background checks
local function hasFn(name)
	local ok, v = pcall(function() return getfenv()[name] end)
	return ok and type(v) == "function"
end

local function detectExecutor()
	local ok, name, ver = pcall(function()
		if hasFn("identifyexecutor") then return identifyexecutor() end
		if hasFn("getexecutorname") then return getexecutorname() end
	end)
	if ok and name then return tostring(name) .. (ver and (" " .. tostring(ver)) or "") end
end

local function validateKey(key)
	key = (tostring(key):gsub("%s", ""))
	if key == "" then return false end
	if CONFIG.KEY_ENDPOINT then
		local ok, res = pcall(function()
			return game:HttpGet(CONFIG.KEY_ENDPOINT .. HttpService:UrlEncode(key))
		end)
		return ok and ((res:gsub("%s", "")):lower() == "valid")
	end
	for _, k in ipairs(CONFIG.KEYS) do
		if k == key then return true end
	end
	return false
end

local function setStatus(text, color)
	status.Text = text
	status.TextColor3 = color or Color3.fromRGB(165, 125, 225)
	if interactive.bootLabel then interactive.bootLabel.Text = string.upper(tostring(text)) end
end

local function endIntro(allow, delay)
	task.wait(delay or 0.8)
	runMain = allow
	outroT = os.clock()
end

task.spawn(function()
	waitUntil(LAND_T + 1.6)
	TweenService:Create(lineBox, TweenInfo.new(0.4), { GroupTransparency = 0 }):Play()
	TweenService:Create(status, TweenInfo.new(0.4), { TextTransparency = 0 }):Play()
	TweenService:Create(barBack, TweenInfo.new(0.4), { BackgroundTransparency = 0.2 }):Play()
	TweenService:Create(barFill, TweenInfo.new(0.4), { BackgroundTransparency = 0 }):Play()
	TweenService:Create(tip, TweenInfo.new(0.4), { BackgroundTransparency = 0 }):Play()

	local FAIL = Color3.fromRGB(255, 92, 122)

	-- 1) executor
	setStatus("Detecting executor...")
	local l1 = addLine("EXECUTOR")
	task.wait(0.6)
	local exName = detectExecutor()
	if exName then l1.set("ok", " OK ", exName) else l1.set("warn", "WARN", "unknown executor") end
	progressTarget = 0.15

	-- 2) environment
	setStatus("Checking environment...")
	local l2 = addLine("ENVIRONMENT")
	task.wait(0.6)
	local missingReq, missingOpt = {}, {}
	if not hasFn("loadstring") then table.insert(missingReq, "loadstring") end
	local okHttp = pcall(function() return game.HttpGet end)
	if not okHttp then table.insert(missingReq, "HttpGet") end
	for _, n in ipairs({ "setclipboard", "writefile", "readfile", "isfile" }) do
		if not hasFn(n) then table.insert(missingOpt, n) end
	end
	if #missingReq > 0 then
		l2.set("fail", "FAIL", "missing " .. table.concat(missingReq, ", "))
		setStatus("UNSUPPORTED EXECUTOR", FAIL)
		progressTarget = progress
		return endIntro(false, 3.5)
	elseif #missingOpt > 0 then
		l2.set("warn", "WARN", "limited: " .. table.concat(missingOpt, ", "))
	else
		l2.set("ok", " OK ", "all functions present")
	end
	progressTarget = 0.35

	-- 3) network
	setStatus("Testing connection...")
	local l3 = addLine("NETWORK")
	task.wait(0.5)
	local netOk = pcall(function() return game:HttpGet("https://www.roblox.com", true) end)
	if netOk then l3.set("ok", " OK ", "online") else l3.set("warn", "WARN", "http blocked or offline") end
	progressTarget = 0.55

	-- 4) game / place
	setStatus("Verifying game...")
	local l4 = addLine("GAME")
	local waited = 0
	while not game:IsLoaded() and waited < 10 do task.wait(0.2); waited += 0.2 end
	task.wait(0.4)
	if CONFIG.WHITELIST_PLACES and not table.find(CONFIG.WHITELIST_PLACES, game.PlaceId) then
		l4.set("fail", "FAIL", "game not supported (" .. game.PlaceId .. ")")
		setStatus("GAME NOT SUPPORTED", FAIL)
		progressTarget = progress
		return endIntro(false, 3.5)
	end
	l4.set("ok", " OK ", tostring(game.PlaceId))
	progressTarget = 0.7

	-- 5) key
	setStatus("Validating key...")
	local l5 = addLine("KEY")
	task.wait(0.5)
	local keyOk = false

	if CONFIG.SAVE_KEY and hasFn("isfile") and hasFn("readfile") then
		local ok, saved = pcall(function()
			if isfile(CONFIG.KEY_FILE) then return readfile(CONFIG.KEY_FILE) end
		end)
		if ok and saved and validateKey(saved) then
			keyOk = true
			l5.set("ok", " OK ", "saved key accepted")
		end
	end

	if not keyOk then
		l5.set("wait", " .. ", "waiting for key")
		task.wait(0.5)
		TweenService:Create(lineBox, TweenInfo.new(0.3), { GroupTransparency = 1 }):Play()
		task.wait(0.3)
		lineBox.Visible = false
		keyPanel.Visible = true
		TweenService:Create(keyPanel, TweenInfo.new(0.4), { GroupTransparency = 0 }):Play()
		setStatus("Enter your key to continue")

		local attempts, busy = 0, false
		local function shakePanel()
			for i = 1, 8 do
				keyPanel.Position = UDim2.new(0.5, (i % 2 == 0 and 1 or -1) * (10 - i), 0.69, 0)
				task.wait(0.03)
			end
			keyPanel.Position = UDim2.fromScale(0.5, 0.69)
		end
		local function submit()
			if busy or keyOk then return end
			local k = (keyBox.Text:gsub("%s", ""))
			if k == "" then return end
			busy = true
			verifyBtn.Text = "..."
			task.wait(0.4)
			if validateKey(k) then
				keyOk = true
				keyStroke.Color = Color3.fromRGB(120, 255, 170)
				if CONFIG.SAVE_KEY and hasFn("writefile") then pcall(writefile, CONFIG.KEY_FILE, k) end
			else
				attempts += 1
				keyStroke.Color = FAIL
				setStatus(string.format("Invalid key  (%d/%d)", attempts, CONFIG.MAX_ATTEMPTS), FAIL)
				task.spawn(shakePanel)
				task.delay(0.8, function() keyStroke.Color = PURPLE end)
			end
			verifyBtn.Text = "VERIFY"
			busy = false
		end
		verifyBtn.MouseButton1Click:Connect(submit)
		keyBox.FocusLost:Connect(function(enter) if enter then submit() end end)
		getKeyBtn.MouseButton1Click:Connect(function()
			if hasFn("setclipboard") then
				setclipboard(CONFIG.GET_KEY_LINK)
				setStatus("Key link copied to clipboard")
			else
				setStatus(CONFIG.GET_KEY_LINK)
			end
		end)

		while not keyOk do
			if attempts >= CONFIG.MAX_ATTEMPTS then
				setStatus("TOO MANY ATTEMPTS", FAIL)
				progressTarget = progress
				return endIntro(false, 2.5)
			end
			task.wait(0.1)
		end
		TweenService:Create(keyPanel, TweenInfo.new(0.4), { GroupTransparency = 1 }):Play()
	end

	progressTarget = 1
	setStatus("ACCESS GRANTED", Color3.fromRGB(190, 150, 255))
	task.wait(1.0)
	setStatus("LAUNCHING...")
	endIntro(true, 0.9)
end)
