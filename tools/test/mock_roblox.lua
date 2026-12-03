--[[
	tools/test/mock_roblox.lua — a tiny Roblox stand-in.

	It implements just enough of the engine for the OVX layer to run outside
	of Roblox: instances with parenting and signals, the handful of datatypes
	the menu uses and the services that drive it.

	The mock is deliberately forgiving — unknown properties are stored and
	returned as-is — so the tests exercise the real code paths instead of
	being blocked by an incomplete engine.
]]

local mock = { warnings = {}, files = {}, clipboard = nil, httpResponses = {}, created = {} }

------------------------------------------------------------------ datatypes
-- Lua functions cannot carry fields, so the datatypes are tables with a
-- __call metamethod: they can be used both as `UDim2.new(...)` and as
-- `UDim2(...)`, just like in Roblox.
local function negateNumbers(value)
	local copy = {}
	for key, item in pairs(value) do
		if type(item) == "number" then
			copy[key] = -item
		else
			copy[key] = item
		end
	end
	return copy
end

-- the metatable below builds new vectors, so the constructor is announced
-- before the table is written
local vec2

local VEC2_META = {
	__unm = function(value)
		return negateNumbers(value)
	end,
	__add = function(a, b)
		if type(b) ~= "table" then
			error("attempt to add a number to a vector")
		end
		return vec2(a.x + b.x, a.y + b.y)
	end,
	__sub = function(a, b)
		if type(b) ~= "table" then
			error("attempt to subtract a number from a vector")
		end
		return vec2(a.x - b.x, a.y - b.y)
	end,
	__mul = function(a, b)
		if type(b) == "number" then
			return vec2(a.x * b, a.y * b)
		end
		return vec2(a.x, a.y)
	end,
}

-- the metatable below builds new vectors, so the constructor is announced
-- before the table is written
local vec3

local VEC3_META = {
	__unm = function(value)
		return negateNumbers(value)
	end,
	__add = function(a, b)
		if type(b) ~= "table" then
			error("attempt to add a number to a vector")
		end
		return vec3(a.x + b.x, a.y + b.y, a.z + b.z)
	end,
	__sub = function(a, b)
		if type(b) ~= "table" then
			error("attempt to subtract a number from a vector")
		end
		return vec3(a.x - b.x, a.y - b.y, a.z - b.z)
	end,
	__div = function(a, b)
		if type(b) ~= "number" then
			error("attempt to divide a vector by a non number")
		end
		return vec3(a.x / b, a.y / b, a.z / b)
	end,
	-- `Vector3 * CFrame` rotates the vector; the identity is close enough
	__mul = function(a, b)
		if type(b) == "number" then
			return vec3(a.x * b, a.y * b, a.z * b)
		end
		return {
			x = a.x,
			y = a.y,
			z = a.z,
			X = a.x,
			Y = a.y,
			Z = a.z,
		}
	end,
	-- `Unit` is a property in Roblox, it is computed on demand here
	__index = function(value, key)
		if key == "Unit" then
			local length = math.sqrt(value.x * value.x + value.y * value.y + value.z * value.z)
			if length == 0 then
				return vec3(0, 0, 0)
			end
			return vec3(value.x / length, value.y / length, value.z / length)
		end
		return nil
	end,
}

local cframe

local CFrame_META = {
	__unm = function(value)
		return negateNumbers(value)
	end,
	__mul = function(a, b)
		return cframe(0, 0, 0)
	end,
	__add = function(a, b)
		return cframe(0, 0, 0)
	end,
}

vec2 = function(x, y)
	local px = x or 0
	local py = y or 0
	return setmetatable({
		x = px,
		y = py,
		X = px,
		Y = py,
		Magnitude = math.sqrt(px * px + py * py),
	}, VEC2_META)
end

vec3 = function(px, py, pz)
	local x = px or 0
	local y = py or 0
	local z = pz or 0
	return setmetatable({
		x = x,
		y = y,
		z = z,
		X = x,
		Y = y,
		Z = z,
		Magnitude = math.sqrt(x * x + y * y + z * z),
	}, VEC3_META)
end

local function color3(r, g, b)
	r, g, b = r or 0, g or 0, b or 0
	return {
		r = r,
		g = g,
		b = b,
		R = r,
		G = g,
		B = b,
		ToHex = function(self)
			return string.format(
				"%02X%02X%02X",
				math.floor((self.r or 0) * 255 + 0.5),
				math.floor((self.g or 0) * 255 + 0.5),
				math.floor((self.b or 0) * 255 + 0.5)
			)
		end,
		-- Roblox exposes the conversion as a method
		Lerp = function(self, target, alpha)
			return color3(
				self.r + (target.r - self.r) * alpha,
				self.g + (target.g - self.g) * alpha,
				self.b + (target.b - self.b) * alpha
			)
		end,
		ToHSV = function(self)
			local max = math.max(self.r, self.g, self.b)
			local min = math.min(self.r, self.g, self.b)
			local delta = max - min
			local h = 0
			if delta > 0 then
				if max == self.r then
					h = ((self.g - self.b) / delta) % 6
				elseif max == self.g then
					h = (self.b - self.r) / delta + 2
				else
					h = (self.r - self.g) / delta + 4
				end
				h = h * 60
			end
			local sat = max > 0 and delta / max or 0
			return h, sat, max
		end,
	}
end

local function udim(scale, offset)
	return { Scale = scale or 0, Offset = offset or 0 }
end

local function udim2(xs, xo, ys, yo)
	return {
		X = udim(xs, xo),
		Y = udim(ys, yo),
	}
end

local function direction(from, to)
	local dx = to.x - from.x
	local dy = to.y - from.y
	local dz = to.z - from.z
	local length = math.sqrt(dx * dx + dy * dy + dz * dz)
	if length == 0 then
		return vec3(0, 0, -1)
	end
	return vec3(dx / length, dy / length, dz / length)
end

cframe = function(x, y, z)
	local lookAt = nil
	-- `CFrame.new(Vector3)` and `CFrame.new(Vector3, Vector3)` are both
	-- valid in Roblox
	if type(x) == "table" then
		local vector = x
		if type(y) == "table" then
			lookAt = vec3(y.x, y.y, y.z)
		end
		x, y, z = vector.x, vector.y, vector.z
	end
	local frame = setmetatable({
		Position = vec3(x, y, z),
		x = x or 0,
		y = y or 0,
		z = z or 0,
		LookVector = vec3(0, 0, -1),
		RightVector = vec3(1, 0, 0),
		UpVector = vec3(0, 1, 0),
	}, CFrame_META)
	if lookAt then
		frame.LookVector = direction(vec3(x, y, z), lookAt)
	end
	return frame
end

local function callable(fn, extra)
	-- the extra fields live on the table itself so `Type.new` keeps working
	local object = {}
	for key, value in pairs(extra or {}) do
		rawset(object, key, value)
	end
	return setmetatable(object, {
		__call = function(_, ...)
			return fn(...)
		end,
	})
end

vec2 = callable(vec2, VEC2_META)
vec3 = callable(vec3, VEC3_META)
color3 = callable(color3)
udim = callable(udim)
udim2 = callable(udim2)
cframe = callable(cframe, CFrame_META)

function vec2.new(x, y)
	return vec2(x, y)
end

function vec3.new(x, y, z)
	return vec3(x, y, z)
end

function color3.fromRGB(r, g, b)
	return color3(r / 255, g / 255, b / 255)
end

function color3.new(r, g, b)
	return color3(r, g, b)
end

function color3.fromHSV(h, s, v)
	h = (h or 0) / 360
	s = s or 0
	v = v or 0
	local i = math.floor(h * 6)
	local f = h * 6 - i
	local p = v * (1 - s)
	local q = v * (1 - f * s)
	local t = v * (1 - (1 - f) * s)
	local r, g, b = v, t, p
	if i == 1 then
		r, g, b = q, v, p
	elseif i == 2 then
		r, g, b = p, v, t
	elseif i == 3 then
		r, g, b = p, q, v
	elseif i == 4 then
		r, g, b = t, p, v
	elseif i == 5 then
		r, g, b = v, p, q
	end
	return color3(r, g, b)
end

function color3.fromHex(hex)
	hex = tostring(hex):gsub("#", "")
	local r = tonumber(hex:sub(1, 2), 16) or 0
	local g = tonumber(hex:sub(3, 4), 16) or 0
	local b = tonumber(hex:sub(5, 6), 16) or 0
	return color3(r / 255, g / 255, b / 255)
end

function udim.new(scale, offset)
	return udim(scale, offset)
end

function udim2.new(xs, xo, ys, yo)
	return udim2(xs, xo, ys, yo)
end

function udim2.fromOffset(x, y)
	return udim2(0, x, 0, y)
end

function udim2.fromScale(x, y)
	return udim2(x, 0, y, 0)
end

function cframe.new(x, y, z)
	return cframe(x, y, z)
end

function cframe.Angles(rx, ry, rz)
	return cframe(0, 0, 0)
end

function cframe.identity()
	return cframe(0, 0, 0)
end

function cframe.lookAt(from, to)
	local origin = from and from.Position or vec3(0, 0, 0)
	local target = to and (to.Position or to) or vec3(0, 0, -1)
	local frame = cframe(origin.x, origin.y, origin.z)
	frame.LookVector = direction(origin, target)
	return frame
end

local function makeRaycastParams()
	return {
		FilterType = Enum.RaycastFilterType.Exclude,
		FilterDescendantsInstances = {},
	}
end

local RaycastParams = callable(makeRaycastParams, {
	new = makeRaycastParams,
})

local Rect = callable(function(x, y, w, h)
	return { X = x, Y = y, Width = w, Height = h }
end)

function Rect.new(x, y, w, h)
	return { X = x, Y = y, Width = w, Height = h }
end

mock.Rect = Rect
mock.RaycastParams = RaycastParams

-------------------------------------------------------------------- enums
local function enumItem(value)
	return {
		Name = value,
		Value = value,
	}
end

local function makeEnum(names)
	local e = {}
	for index, name in ipairs(names) do
		e[name] = enumItem(index)
		e[name].name = name
	end
	return e
end

local Enum = {
	UserInputType = makeEnum({
		"MouseButton1", "MouseButton2", "MouseButton3", "MouseButton4",
		"MouseButton5", "MouseMovement", "Keyboard", "Touch", "Focus",
		"Accelerometer", "Gyro", "TextInput",
	}),
	KeyCode = makeEnum({
		"Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven",
		"Eight", "Nine", "A", "B", "C", "D", "E", "F", "G", "H", "I", "J",
		"K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X",
		"Y", "Z", "Space", "Return", "Escape", "Backspace", "Tab", "LeftShift",
		"RightShift", "LeftControl", "RightControl", "LeftAlt", "RightAlt",
		"Insert", "Delete", "Home", "End", "PageUp", "PageDown", "F1", "F2",
		"F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12",
		"Minus", "Equals", "Tilde", "LeftBracket", "RightBracket",
		"Backslash", "BackSlash", "Semicolon", "Quote", "Comma", "Period",
		"Slash", "Asterisk", "Plus", "Backquote", "CapsLock", "Up", "Down",
		"Left", "Right", "LeftParenthesis", "RightParenthesis",
		"KeypadZero", "KeypadOne", "KeypadTwo", "KeypadThree", "KeypadFour",
		"KeypadFive", "KeypadSix", "KeypadSeven", "KeypadEight",
		"KeypadNine", "KeypadDecimal", "KeypadDivide", "KeypadMultiply",
		"KeypadSubtract", "KeypadAdd", "KeypadEnter",
	}),
	Font = makeEnum({
		"Legacy", "Arial", "ArialBold", "SourceSans", "SourceSansBold",
		"SourceSansSemibold", "SourceSansItalic", "SourceSansBoldItalic",
		"Gotham", "GothamBold", "GothamSemibold", "GothamBlack",
		"Code", "CodeBold", "SciFi", "SciFiBold", "Cartoon", "CartoonBold",
	}),
	-- some enums carry nested enums in Roblox
	LineJoinMode = makeEnum({ "Round", "Bevel", "Miter" }),
	ApplyStrokeMode = makeEnum({ "Contextual", "Border" }),
	LineCapStyle = makeEnum({ "Butt", "Round", "Square" }),
	FontLineJoinMode = makeEnum({ "Round", "Bevel", "Miter" }),
	FontLineCapStyle = makeEnum({ "Butt", "Round", "Square" }),
	FontWeight = makeEnum({ "Thin", "ExtraLight", "Light", "Regular", "Medium", "SemiBold", "Bold", "ExtraBold", "Heavy" }),
	EasingStyle = makeEnum({ "Linear", "Sine", "Back", "Quad", "Cubic", "Bounce", "Elastic", "Exponential", "Circ", "Quint" }),
	EasingDirection = makeEnum({ "In", "Out", "InOut" }),
	SortOrder = makeEnum({ "Name", "Custom", "LayoutOrder" }),
	FillDirection = makeEnum({ "Horizontal", "Vertical" }),
	HorizontalAlignment = makeEnum({ "Center", "Left", "Right" }),
	VerticalAlignment = makeEnum({ "Center", "Top", "Bottom" }),
	UIFlexAlignment = makeEnum({ "Fill", "Fit", "Center" }),
	AutomaticSize = makeEnum({ "None", "X", "Y", "XY" }),
	ScaleType = makeEnum({ "Stretch", "Tile", "Fit", "Crop", "Slice" }),
	TextXAlignment = makeEnum({ "Left", "Center", "Right" }),
	TextTruncate = makeEnum({ "None", "AtEnd", "AtStart" }),
	TextYAlignment = makeEnum({ "Top", "Center", "Bottom" }),
	TextTruncate = makeEnum({ "None", "AtEnd", "AtStart" }),
	TextXAlignmentMode = makeEnum({ "Left", "Right" }),
	HumanoidRigType = makeEnum({ "R6", "R15" }),
	PartType = makeEnum({ "Block", "Cylinder", "Wedge", "Sphere" }),
	Material = makeEnum({ "Plastic", "SmoothPlastic", "Slate", "Neon", "Wood" }),
	ZIndexBehavior = makeEnum({ "Global", "Sibling" }),
	HealthDisplayType = makeEnum({ "AlwaysOff", "DisplayWhenDamaged", "AlwaysOn" }),
	HumanoidDisplayDistanceType = makeEnum({ "Viewer", "Subject", "None" }),
	HumanoidHealthDisplayType = makeEnum({ "AlwaysOff", "DisplayWhenDamaged", "AlwaysOn" }),
	HumanoidCollisionType = makeEnum({ "Box", "Sphere", "Capsule" }),
	HumanoidStateType = makeEnum({
		"Running", "Jumping", "Landed", "FallingDown", "Freefall", "Seated",
		"PlatformStanding", "GettingUp", "Swimming", "Dead", "Physics",
	}),
	BodyPartScaleType = makeEnum({ "Proportion", "Absolute" }),
	PlayerRigType = makeEnum({ "R6", "R15" }),
	ThrottledInput = makeEnum({ "Disabled" }),
	MouseBehavior = makeEnum({ "Default", "LockCurrentPosition", "LockCenter" }),
	Index = makeEnum({ "X", "Y", "Z" }),
	RaycastFilterType = makeEnum({ "Blacklist", "Whitelist", "Exclude", "Include" }),
	CollisionType = makeEnum({ "OuterBox", "InnerBox" }),
}

-------------------------------------------------------------------- classes
local CLASS_PARENT = {
	Instance = nil,
	UIObject = "Instance",
	GuiObject = "UIObject",
	LayerCollector = "GuiObject",
	ScreenGui = "LayerCollector",
	Frame = "GuiObject",
	ViewportFrame = "GuiObject",
	ScrollingFrame = "GuiObject",
	TextLabel = "GuiObject",
	TextButton = "GuiObject",
	TextBox = "GuiObject",
	ImageLabel = "GuiObject",
	UIPadding = "UIObject",
	UIListLayout = "UIObject",
	UIGridLayout = "UIObject",
	UISizeConstraint = "UIObject",
	UIGradient = "UIObject",
	UIStroke = "UIObject",
	UIScale = "UIObject",
	UIAspectRatioConstraint = "UIObject",
	UICorner = "UIObject",
	WorldModel = "Instance",
	Camera = "Instance",
	Part = "Instance",
	Model = "Instance",
	Humanoid = "Instance",
	Accessory = "Instance",
	Tool = "Instance",
	Sound = "Instance",
	Script = "Instance",
	LocalScript = "Instance",
	ModuleScript = "Instance",
	RemoteEvent = "Instance",
	BindableEvent = "Instance",
}

------------------------------------------------------------------ signals
local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({ _handlers = {}, _destroyed = false }, Signal)
end

function Signal:Connect(callback)
	local handler = {
		callback = callback,
		Connected = true,
		Disconnect = function(self)
			self.Connected = false
		end,
	}
	table.insert(self._handlers, handler)
	return handler
end

function Signal:Fire(...)
	for _, handler in ipairs(self._handlers) do
		if handler.Connected then
			handler.callback(...)
		end
	end
end

function Signal:Disconnect()
	self._destroyed = true
end

local function newSignal()
	return Signal.new()
end

---------------------------------------------------------------- instances
-- The events every instance exposes. They are created lazily and cached, so
-- `instance.MouseButton1Click:Connect(...)` always returns the same signal.
local EVENT_NAMES = {
	"MouseEnter", "MouseLeave", "MouseButton1Click", "MouseButton1Down",
	"MouseButton1Up", "MouseButton2Click", "MouseButton2Down", "InputBegan",
	"InputEnded", "InputChanged", "Activated", "FocusLost", "FocusGained",
	"SelectionGained", "SelectionLost", "RenderStepped", "Heartbeat",
	"Stepped", "CharacterAdded", "CharacterRemoving", "Ended", "ChildAdded",
	"AncestryChanged", "Changed", "Touched", "MouseButton1Move",
}

local EVENT_LOOKUP = {}
for _, name in ipairs(EVENT_NAMES) do
	EVENT_LOOKUP[name] = true
end

local Instance = {}

local function fireChanged(self, key)
	local handlers = self._signals[key]
	if handlers then
		for _, handler in ipairs(handlers) do
			if handler.Connected then
				handler.callback(self)
			end
		end
	end
	local changed = self._signals["Changed"]
	if changed and key ~= "Changed" then
		for _, handler in ipairs(changed) do
			if handler.Connected then
				handler.callback(self)
			end
		end
	end
end

local function setParent(self, parent)
	if self._parent == parent then
		return
	end

	if self._parent then
		for index, child in ipairs(self._parent._children) do
			if child == self then
				table.remove(self._parent._children, index)
				break
			end
		end
	end

	self._parent = parent

	if parent then
		parent._children[#parent._children + 1] = self
	end
end

function Instance.new(className)
	local self = setmetatable({}, {
		__index = function(obj, key)
			if key == "Parent" then
				return rawget(obj, "_parent")
			end
			-- own properties win over the shared methods, so a service can
			-- carry its own signals (Heartbeat, InputBegan, ...)
			local props = rawget(obj, "_props")
			if props ~= nil then
				local value = props[key]
				if value ~= nil then
					return value
				end
				if EVENT_LOOKUP[key] then
					local signal = newSignal()
					props[key] = signal
					return signal
				end
			end
			return Instance[key]
		end,
		__newindex = function(obj, key, value)
			if key == "Parent" then
				setParent(obj, value)
				return
			end
			-- the mock keeps its own state in underscore fields
			if key:sub(1, 1) == "_" then
				rawset(obj, key, value)
				return
			end
			local props = rawget(obj, "_props")
			props[key] = value
			fireChanged(obj, key)
		end,
	})

	rawset(self, "_children", {})
	rawset(self, "_parent", nil)
	rawset(self, "_signals", {})
	rawset(self, "_destroyed", false)
	rawset(self, "_props", {
		ClassName = className,
		Name = "",
		AbsoluteSize = vec2(200, 24),
		AbsolutePosition = vec2(0, 0),
		Visible = true,
	})

	if className == "TextLabel" or className == "TextButton" or className == "TextBox" then
		self._props.Text = ""
		self._props.FontFace = Enum.Font.Gotham
		self._props.TextSize = 12
		self._props.TextColor3 = color3(1, 1, 1)
	end

	if className == "ScrollingFrame" then
		-- a scroller is asked for its canvas when a row is focused
		self._props.CanvasPosition = vec2(0, 0)
		self._props.CanvasSize = vec2(0, 0)
	end

	if className == "Part" or className == "MeshPart" then
		self._props.Position = vec3(0, 0, 0)
		self._props.CFrame = cframe(0, 0, 0)
		self._props.Size = vec3(2, 2, 1)
		self._props.Color = color3(1, 1, 1)
		self._props.Material = Enum.Material.Plastic
		self._props.Transparency = 0
		self._props.CanCollide = true
		self._props.Anchored = false
		self._props.AssemblyLinearVelocity = vec3(0, 0, 0)
	end

	if className == "Sound" then
		self._props.Volume = 1
		self._props.SoundId = ""
		self._props.Playing = false
	end

	if className == "Humanoid" then
		self._props.Health = 100
		self._props.MaxHealth = 100
		self._props.WalkSpeed = 16
		self._props.JumpPower = 50
		self._props.FloorMaterial = Enum.Material.Plastic
		self._props.State = Enum.HumanoidStateType.Running
		self._props.StateChanged = newSignal()
	end

	return self
end

function Instance:GetChildren()
	local copy = {}
	for index, child in ipairs(self._children) do
		copy[index] = child
	end
	return copy
end

function Instance:FindFirstChild(name, recursive)
	for _, child in ipairs(self._children) do
		if child.Name == name then
			return child
		end
	end
	return nil
end

function Instance:FindFirstChildOfClass(className)
	for _, child in ipairs(self._children) do
		if child.ClassName == className then
			return child
		end
	end
	return nil
end

function Instance:WaitForChild(name)
	return self:FindFirstChild(name)
end

function Instance:GetAttribute(name)
	local attributes = rawget(self, "_attributes")
	if not attributes then
		return nil
	end
	return attributes[name]
end

function Instance:SetAttribute(name, value)
	local attributes = rawget(self, "_attributes")
	if not attributes then
		attributes = {}
		rawset(self, "_attributes", attributes)
	end
	attributes[name] = value
	return true
end

function Instance:IsA(className)
	local current = self.ClassName
	while current do
		if current == className then
			return true
		end
		current = CLASS_PARENT[current]
	end
	return false
end

function Instance:Connect(callback)
	return newSignal():Connect(callback)
end

-- the sound of a hit
function Instance:Play()
	self._props.Playing = true
end

function Instance:Stop()
	self._props.Playing = false
end

-- the humanoid needs a state machine, the gameplay layer reads it
function Instance:GetState()
	return self._props.State
end

function Instance:ChangeState(state)
	self._props.State = state
	if self._props.StateChanged then
		self._props.StateChanged:Fire(state)
	end
end

function Instance:GetPropertyChangedSignal(property)
	local handlers = self._signals[property]
	if not handlers then
		handlers = {}
		self._signals[property] = handlers
	end
	-- Roblox hands back a signal, not a plain function
	return {
		Connect = function(_, callback)
			local handler = {
				callback = callback,
				Connected = true,
				Disconnect = function(self)
					self.Connected = false
				end,
			}
			table.insert(handlers, handler)
			return handler
		end,
	}
end

function Instance:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	setParent(self, nil)
	-- Roblox takes the children with it
	for _, child in ipairs(self._children) do
		child:Destroy()
	end
end

function Instance:Clone()
	local copy = Instance.new(self.ClassName)
	for key, value in pairs(self._props) do
		copy._props[key] = value
	end
	copy.Name = self.Name
	for _, child in ipairs(self._children) do
		local cloned = child:Clone()
		cloned.Parent = copy
	end
	return copy
end

function Instance:PivotTo(target)
	self._pivot = target
end

function Instance:GetPivot()
	return self._pivot or cframe(0, 0, 0)
end

function Instance:GetBoundingBox()
	return cframe(0, 0, 0), vec3(4, 6, 2)
end

function Instance:GetDescendants()
	local list = {}
	local function walk(node)
		for _, child in ipairs(node._children) do
			table.insert(list, child)
			walk(child)
		end
	end
	walk(self)
	return list
end


------------------------------------------------------------------ services
local function makeService(name)
	return Instance.new("Folder")
end

local RunService = Instance.new("Folder")
RunService.RenderStepped = newSignal()
RunService.Heartbeat = newSignal()
RunService.Stepped = newSignal()

local UserInputService = Instance.new("Folder")
UserInputService.InputBegan = newSignal()
UserInputService.InputEnded = newSignal()
UserInputService.InputChanged = newSignal()
UserInputService.MouseIconEnabled = true
UserInputService.MouseBehavior = Enum.MouseBehavior.Default
UserInputService._keys = {}
function UserInputService:GetMouseLocation()
	return vec2(120, 140)
end
function UserInputService:IsKeyDown(key)
	return self._keys[key] == true
end
function UserInputService:GetFocusedTextBox()
	return nil
end

local TweenService = Instance.new("Folder")
function TweenService:Create(object, info, properties)
	local tween = {
		Play = function()
			for key, value in pairs(properties or {}) do
				object[key] = value
			end
		end,
		Cancel = function() end,
	}
	return tween
end

local TweenInfo = {
	new = function(duration, style, direction)
		return {
			Time = duration or 0.2,
			EasingStyle = style,
			EasingDirection = direction,
		}
	end,
}

local Players = Instance.new("Folder")
Players.PlayerAdded = newSignal()
Players.PlayerRemoving = newSignal()
local LocalPlayer = Instance.new("Player")
local Mouse = Instance.new("Mouse")
Mouse.X = 120
Mouse.Y = 140
Mouse.Position = vec2(120, 140)
Mouse.Delta = vec2(0, 0)
Mouse.WheelDelta = 0
Mouse.Hit = nil
function Mouse:GetLocation()
	return self.Position
end
function LocalPlayer:GetMouse()
	return Mouse
end
LocalPlayer.Name = "Tester"
LocalPlayer.DisplayName = "Tester"
LocalPlayer.UserId = 1
function LocalPlayer:GetNetworkPing()
	return 42
end
LocalPlayer.CharacterAdded = newSignal()
LocalPlayer.CharacterRemoving = newSignal()

local function makeCharacter()
	local model = Instance.new("Model")
	model.Name = "Character"
	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.Parent = model
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = vec3(2, 2, 1)
	root.Parent = model
	return model
end

LocalPlayer.Character = makeCharacter()
Players.LocalPlayer = LocalPlayer
Players._players = { LocalPlayer }
function Players:GetPlayers()
	return self._players
end
function Players:GetCharacterAppearanceInfo()
	return {
		ApplyDescription = function() end,
	}
end
function Players:FindFirstChild(name)
	if name == LocalPlayer.Name then
		return LocalPlayer
	end
	return nil
end

local HttpService = Instance.new("Folder")

local function jsonEncode(value)
	local valueType = type(value)
	if valueType == "number" or valueType == "boolean" then
		return tostring(value)
	end
	if valueType == "string" then
		return '"' .. value:gsub('"', '\\"') .. '"'
	end
	if valueType == "table" then
		local parts = {}
		local isArray = #value > 0
		for index, item in ipairs(value) do
			parts[#parts + 1] = jsonEncode(item)
		end
		if isArray then
			return "[" .. table.concat(parts, ",") .. "]"
		end
		for key, item in pairs(value) do
			if type(item) ~= "function" then
				parts[#parts + 1] = '"' .. tostring(key) .. '":' .. jsonEncode(item)
			end
		end
		return "{" .. table.concat(parts, ",") .. "}"
	end
	return "null"
end

-- A small but real JSON parser, so the settings store and the profile
-- manager can be round-tripped through the mock.
local function jsonDecode(text)
	local pos = 1

	local function skip()
		while pos <= #text do
			local c = text:sub(pos, pos)
			if c == " " or c == "\t" or c == "\n" or c == "\r" then
				pos = pos + 1
			else
				break
			end
		end
	end

	local parseValue

	local function parseString()
		pos = pos + 1
		local out = {}
		while pos <= #text do
			local c = text:sub(pos, pos)
			if c == '"' then
				pos = pos + 1
				return table.concat(out)
			elseif c == "\\" then
				local nxt = text:sub(pos + 1, pos + 1)
				if nxt == "n" then
					out[#out + 1] = "\n"
				elseif nxt == "t" then
					out[#out + 1] = "\t"
				else
					out[#out + 1] = nxt
				end
				pos = pos + 2
			else
				out[#out + 1] = c
				pos = pos + 1
			end
		end
		return table.concat(out)
	end

	local function parseArray()
		local out = {}
		pos = pos + 1
		skip()
		if text:sub(pos, pos) == "]" then
			pos = pos + 1
			return out
		end
		while pos <= #text do
			out[#out + 1] = parseValue()
			skip()
			local c = text:sub(pos, pos)
			if c == "," then
				pos = pos + 1
				skip()
			elseif c == "]" then
				pos = pos + 1
				return out
			else
				return out
			end
		end
		return out
	end

	local function parseObject()
		local out = {}
		pos = pos + 1
		skip()
		if text:sub(pos, pos) == "}" then
			pos = pos + 1
			return out
		end
		while pos <= #text do
			skip()
			local key = parseString()
			skip()
			if text:sub(pos, pos) == ":" then
				pos = pos + 1
				skip()
			end
			out[key] = parseValue()
			skip()
			local c = text:sub(pos, pos)
			if c == "," then
				pos = pos + 1
				skip()
			elseif c == "}" then
				pos = pos + 1
				return out
			else
				return out
			end
		end
		return out
	end

	parseValue = function()
		skip()
		local c = text:sub(pos, pos)
		if c == '"' then
			return parseString()
		elseif c == "{" then
			return parseObject()
		elseif c == "[" then
			return parseArray()
		elseif text:sub(pos, pos + 3) == "true" then
			pos = pos + 4
			return true
		elseif text:sub(pos, pos + 4) == "false" then
			pos = pos + 5
			return false
		elseif text:sub(pos, pos + 3) == "null" then
			pos = pos + 4
			return nil
		end
		local number = text:match("^-?%d+%.?%d*[eE]?[-+]?%d*", pos)
		if number and number ~= "" then
			pos = pos + #number
			return tonumber(number)
		end
		pos = pos + 1
		return nil
	end

	if type(text) ~= "string" then
		return {}
	end

	local ok, value = pcall(parseValue)
	if not ok then
		return {}
	end
	return value
end

HttpService.JSONEncode = function(_, value)
	return jsonEncode(value)
end
HttpService.JSONDecode = function(_, text)
	return jsonDecode(text)
end

local GuiService = Instance.new("Folder")
function GuiService:GetGuiObjectsAtLocation()
	return {}
end
function GuiService:GetGuiInset()
	return vec2(0, 0)
end

local TextService = Instance.new("Folder")
function TextService:GetTextSize(text, size)
	-- a rough estimate is enough, the layout only needs a relative size
	local width = 0
	for _ in string.gmatch(tostring(text), ".") do
		width = width + (size or 12) * 0.62
	end
	return vec2(width, size or 12)
end

local Stats = Instance.new("Folder")
function Stats:GetPropertyChangedSignal()
	return { Connect = function() return { Connected = true } end }
end

local CoreGui = Instance.new("Folder")
local Debris = Instance.new("Folder")
function Debris:AddItem()
	return nil
end
local ReplicatedStorage = Instance.new("Folder")

local SoundService = Instance.new("Folder")
local Lighting = Instance.new("Folder")
local Workspace = Instance.new("Folder")
Workspace.CurrentCamera = Instance.new("Camera")
Workspace.CurrentCamera.ViewportSize = vec2(1920, 1080)
Workspace.CurrentCamera.CFrame = cframe(0, 0, 10)
Workspace.CurrentCamera.FieldOfView = 70

-- A simple pin hole projection, enough for the overlay of the gameplay
-- layer. The mock camera looks down the negative z axis.
function Workspace.CurrentCamera:WorldToViewportPoint(position)
	local origin = self.CFrame.Position
	local deltaX = position.x - origin.x
	local deltaY = position.y - origin.y
	local deltaZ = position.z - origin.z
	local depth = -deltaZ
	if depth <= 0.1 then
		return { X = 0, Y = 0, Z = depth, OnScreen = false }
	end
	local viewport = self.ViewportSize
	local fov = self.FieldOfView or 70
	local scale = viewport.Y / (2 * math.tan(math.rad(fov / 2)))
	return {
		X = viewport.X / 2 + (deltaX * scale) / depth,
		Y = viewport.Y / 2 - (deltaY * scale) / depth,
		Z = depth,
		OnScreen = true,
	}
end

-- The raycast answers whatever the test prepared, by default nothing is
-- in the way.
function Workspace:Raycast(origin, direction, params)
	return mock.raycastResult
end

local services = {
	Players = Players,
	TextService = TextService,
	Stats = Stats,
	CoreGui = CoreGui,
	Debris = Debris,
	ReplicatedStorage = ReplicatedStorage,
	RunService = RunService,
	UserInputService = UserInputService,
	TweenService = TweenService,
	HttpService = HttpService,
	GuiService = GuiService,
	SoundService = SoundService,
	Lighting = Lighting,
	Workspace = Workspace,
}

local game = {
	PlaceId = 123456789,
	GameId = 987654321,
	GetService = function(_, name)
		return services[name]
	end,
	HttpGet = function(_, url)
		local body = mock.httpResponses and mock.httpResponses[url]
		if body == nil and mock.httpFallback then
			body = mock.httpFallback(url)
		end
		if body == nil then
			error("404: " .. tostring(url), 2)
		end
		return body
	end,
	GetFullName = function()
		return "Place"
	end,
	FindFirstChild = function(_, name)
		return services[name]
	end,
}
game.Players = Players
game.Workspace = Workspace

-------------------------------------------------------------------- enums
Enum.Font.LineJoinMode = Enum.FontLineJoinMode
Enum.Font.LineCapStyle = Enum.FontLineCapStyle

-- Luau extends the math library with a few helpers
if not math.clamp then
	function math.clamp(value, minimum, maximum)
		if value < minimum then
			return minimum
		end
		if value > maximum then
			return maximum
		end
		return value
	end
end

if not math.round then
	function math.round(value)
		if value >= 0 then
			return math.floor(value + 0.5)
		end
		return math.ceil(value - 0.5)
	end
end

if not math.sign then
	function math.sign(value)
		if value > 0 then
			return 1
		elseif value < 0 then
			return -1
		end
		return 0
	end
end

if not math.lerp then
	function math.lerp(alpha, from, to)
		return from + (to - from) * alpha
	end
end

local globals = {
	Instance = Instance,
	Enum = Enum,
	Vector2 = vec2,
	Vector3 = vec3,
	Color3 = color3,
	UDim = udim,
	UDim2 = udim2,
	CFrame = cframe,
	Rect = mock.Rect,
	RaycastParams = mock.RaycastParams,
	TweenInfo = TweenInfo,
	ColorSequence = callable(function(keypoints)
		return { Keypoints = keypoints }
	end, {
		new = function(keypoints)
			return { Keypoints = keypoints }
		end,
	}),
	ColorSequenceKeypoint = callable(function(time, color)
		return { Time = time, Value = color }
	end, {
		new = function(time, color)
			return { Time = time, Value = color }
		end,
	}),
	NumberSequence = callable(function(keypoints)
		return { Keypoints = keypoints }
	end, {
		new = function(keypoints)
			return { Keypoints = keypoints }
		end,
	}),
	NumberSequenceKeypoint = callable(function(time, value)
		return { Time = time, Value = value }
	end, {
		new = function(time, value)
			return { Time = time, Value = value }
		end,
	}),
	Font = {
		new = function()
			return { Name = "mock" }
		end,
	},
	game = game,
	workspace = Workspace,
	task = {
		wait = function() end,
		-- `spawn` and `delay` are used for background loops and timeouts.
		-- Running them here would never terminate, so they are no-ops.
		spawn = function() end,
		delay = function() end,
		defer = function(fn)
			fn()
		end,
	},
	wait = function() end,
	spawn = function(fn)
		fn()
	end,
	delay = function(_, fn)
		fn()
	end,
	tick = function()
		return 0
	end,
	warn = function(...)
		local parts = {}
		for _, part in ipairs({ ... }) do
			parts[#parts + 1] = tostring(part)
		end
		local message = "[warn] " .. table.concat(parts, " ")
		mock.warnings[#mock.warnings + 1] = message
		print(message)
	end,
	print = print,
	-- The generated script fetches the UI library over http. The mock answers
	-- with whatever the test put into `mock.httpResponses` / `mock.httpFallback`.
	request = function(options)
		local url = options and options.Url
		local body = mock.httpResponses and mock.httpResponses[url]
		if body == nil and mock.httpFallback then
			body = mock.httpFallback(url)
		end
		if body == nil then
			return { StatusCode = 404, Body = "", Success = false }
		end
		return { StatusCode = 200, Body = body, Success = true }
	end,
	setclipboard = function(text)
		mock.clipboard = text
	end,
	-- an in-memory filesystem so the profile manager can be exercised
	writefile = function(path, contents)
		mock.files[path] = tostring(contents)
		return true
	end,
	readfile = function(path)
		local body = mock.files[path]
		if body == nil then
			error("file does not exist: " .. tostring(path), 2)
		end
		return body
	end,
	isfile = function(path)
		return mock.files[path] ~= nil
	end,
	makefolder = function() end,
	listfiles = function(directory)
		local names = {}
		for path in pairs(mock.files) do
			if directory == nil or path:sub(1, #directory) == directory then
				names[#names + 1] = path
			end
		end
		table.sort(names)
		return names
	end,
	delfile = function(path)
		mock.files[path] = nil
		return true
	end,
	getgenv = function()
		return _G
	end,
	getcustomasset = function(path)
		return "rbxassetid://font/" .. tostring(path)
	end,
	loadstring = load,
	load = load,
	math = math,
	string = string,
	table = table,
	os = os,
}

for key, value in pairs(globals) do
	_G[key] = value
end

-- Roblox ships a few extra table helpers
if not table.find then
	table.find = function(list, wanted)
		for index, item in ipairs(list) do
			if item == wanted then
				return index
			end
		end
		return nil
	end
end

if not table.clone then
	table.clone = function(list)
		local copy = {}
		for index, item in ipairs(list) do
			copy[index] = item
		end
		return copy
	end
end

-- `Instance.new` needs to be callable both as a function and a method
local rawNew = Instance.new
function Instance.new(className, parent)
	local instance = rawNew(className)
	table.insert(mock.created, instance)
	if parent then
		instance.Parent = parent
	end
	return instance
end

-- Every instance the script creates is remembered, so a test can prove
-- that nothing is left behind after an unload.
function mock.liveInstances()
	local alive = {}
	for _, instance in ipairs(mock.created) do
		if not instance._destroyed and instance._parent then
			alive[#alive + 1] = instance
		end
	end
	return alive
end

function mock.liveOfClass(className)
	local alive = {}
	for _, instance in ipairs(mock.liveInstances()) do
		if instance.ClassName == className then
			alive[#alive + 1] = instance
		end
	end
	return alive
end

-- the library writes its font and config files on the first run
mock.files["inactivity/fonts/main.ttf"] = "font"
mock.files["inactivity/fonts/main_encoded.ttf"] = "{}"

mock.services = services
mock.Enum = Enum
mock.Signals = Signal
mock.newSignal = newSignal
mock.game = game

return mock
