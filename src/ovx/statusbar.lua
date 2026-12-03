--[[
	OVX status bar — the watermark.

	The stock vaderpaste watermark is a small chip in the corner of the
	screen: a two pixel accent line on top, a couple of nested frames that
	give it the inset look and the name of the script in the middle. The
	box is exactly as wide as the text needs it to be.

	This module builds the same chip, only it also carries the live numbers
	of the session:

		_______________________________
		| OverTonight - Private    [HIDE] |
		| 60 fps · ping 24ms · id · name  |
		‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾

	Everything is measured before it is drawn, so no two labels can ever
	overlap, the chip is draggable and it keeps the menu reachable with a
	single click when the window was closed.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

return function(ctx)
	local library = ctx.library
	local window = ctx.window
	local OVX = ctx.ovx

	local ACCENT = OVX.colors.accent
	local TITLE = ctx.title or (window and window.name) or "OverTonight"

	-- The chip is built like the one of the library: an accent line on top,
	-- a shadow under it and two nested frames. The text sits in the inner
	-- frame, the menu button on the right.
	local BAR_HEIGHT = 40
	local FRAME_INSET = 2
	local ROW_INSET = 4
	local PAD_LEFT = 8
	local PAD_RIGHT = 8
	local LOGO_WIDTH = 30
	local LOGO_HEIGHT = 10
	local TOGGLE_WIDTH = 34
	local TOGGLE_HEIGHT = 16
	local TITLE_SIZE = 11
	local STATS_SIZE = 9

	local function font()
		return library.font or Enum.Font.Gotham
	end

	------------------------------------------------------------------ helpers
	local function round(value)
		return math.floor(value + 0.5)
	end

	-- Measure a string so the layout can be built around it.
	local function measure(text, size)
		local ok, measured = pcall(function()
			return TextService:GetTextSize(text, size, font())
		end)
		if ok and measured and measured.X then
			return measured.X
		end
		return #text * (size * 0.62)
	end

	-- The ping is only available on newer engines, fall back to a dash.
	local function ping()
		local player = Players.LocalPlayer
		if player and type(player.GetNetworkPing) == "function" then
			local ok, value = pcall(function()
				return player:GetNetworkPing()
			end)
			if ok and type(value) == "number" then
				return round(value)
			end
		end
		return nil
	end

	local function placeId()
		if game and game.PlaceId then
			return tostring(game.PlaceId)
		end
		return "?"
	end

	local function userName()
		local player = Players.LocalPlayer
		if not player then
			return "?"
		end
		if player.DisplayName and player.DisplayName ~= "" then
			return player.DisplayName
		end
		return player.Name or "?"
	end

	-- The embedded logo is a data uri. The Content API is the reliable way
	-- to show it, the plain data uri is only the fallback.
	local function applyImage(imageLabel, dataUri)
		if not imageLabel or type(dataUri) ~= "string" then
			return false
		end

		local content = rawget(_G, "Content")
		local base64 = dataUri:match("base64,(.+)$")
		if content and base64 and type(content.fromBase64) == "function" then
			local ok, decoded = pcall(content.fromBase64, base64)
			if ok and decoded then
				imageLabel.ImageContent = decoded
				return true
			end
		end

		imageLabel.Image = dataUri
		return false
	end

	------------------------------------------------------------------ layout
	local bar
	local titleLabel
	local statsLabel
	local logoLabel
	local toggleButton
	local toggleLabel

	-- The frame counter of the fps sampler.
	local frames = 0
	local fpsTimer = os.clock()
	local lastUpdate = 0
	local fps = 0

	local function statText()
		local p = ping()
		local parts = {
			tostring(fps) .. " fps",
			p and ("ping " .. tostring(p) .. "ms") or "ping --ms",
			placeId(),
			userName(),
		}
		return table.concat(parts, " · ")
	end

	-- The width of the chip is measured with the longest text it can show.
	-- If it was measured with the current numbers the chip would change its
	-- size every second.
	local function widthReference()
		return "120 fps · ping 999ms · " .. placeId() .. " · " .. userName()
	end

	-- How much room the text needs. The chip is exactly that wide.
	local function textWidth()
		return math.max(measure(TITLE, TITLE_SIZE), measure(widthReference(), STATS_SIZE))
	end

	local function layoutBar()
		if not bar then
			return
		end

		local width = math.ceil(textWidth())
			+ PAD_LEFT
			+ LOGO_WIDTH
			+ PAD_LEFT
			+ PAD_RIGHT
			+ TOGGLE_WIDTH
			+ PAD_RIGHT

		bar.Size = UDim2.fromOffset(math.max(120, width), BAR_HEIGHT)

		local inset = PAD_LEFT + LOGO_WIDTH + PAD_LEFT + PAD_RIGHT + TOGGLE_WIDTH + PAD_RIGHT
		titleLabel.Size = UDim2.new(1, -inset, 0, 15)
		statsLabel.Size = UDim2.new(1, -inset, 0, 12)
	end

	local function buildBar()
		if bar then
			return bar
		end

		-- The chip is built exactly like the watermark of the library: an
		-- accent line on top, a shadow under it and two nested frames that
		-- give it the inset look.
		bar = OVX.make("Frame", {
			Name = "OVXStatusBar",
			BackgroundColor3 = Color3.fromRGB(40, 40, 40),
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(268, BAR_HEIGHT),
			Position = UDim2.fromOffset(20, 20),
			Active = true,
			Draggable = true,
			Visible = false,
			ZIndex = 900,
			Parent = library.gui,
		})

		OVX.make("Frame", {
			Name = "Accent",
			BackgroundColor3 = ACCENT,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 2),
			Position = UDim2.fromOffset(0, 0),
			ZIndex = 901,
			Parent = bar,
		})

		OVX.make("Frame", {
			Name = "Depth",
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.fromOffset(0, 1),
			ZIndex = 901,
			Parent = bar,
		})

		OVX.make("Frame", {
			Name = "Well",
			BackgroundColor3 = Color3.fromRGB(19, 19, 19),
			BorderSizePixel = 0,
			Size = UDim2.new(1, -FRAME_INSET * 2, 1, -FRAME_INSET * 2),
			Position = UDim2.fromOffset(FRAME_INSET, FRAME_INSET),
			ZIndex = 901,
			Parent = bar,
		})

		OVX.make("Frame", {
			Name = "Row",
			BackgroundColor3 = Color3.fromRGB(22, 22, 22),
			BorderSizePixel = 0,
			Size = UDim2.new(1, -ROW_INSET * 2, 1, -ROW_INSET * 2),
			Position = UDim2.fromOffset(ROW_INSET, ROW_INSET),
			ZIndex = 902,
			Parent = bar,
		})

		-- the logo
		logoLabel = OVX.make("ImageLabel", {
			Name = "Logo",
			ImageTransparency = 0,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(LOGO_WIDTH, LOGO_HEIGHT),
			Position = UDim2.fromOffset(PAD_LEFT, 15),
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 903,
			Parent = bar,
		})
		applyImage(logoLabel, ctx.logo)

		titleLabel = OVX.make("TextLabel", {
			Name = "Title",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = TITLE,
			TextColor3 = OVX.colors.text,
			TextSize = TITLE_SIZE,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			Size = UDim2.new(1, -96, 0, 15),
			Position = UDim2.fromOffset(PAD_LEFT + LOGO_WIDTH + PAD_LEFT, 6),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 903,
			Parent = bar,
		})

		statsLabel = OVX.make("TextLabel", {
			Name = "Stats",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = "",
			TextColor3 = OVX.colors.muted,
			TextSize = STATS_SIZE,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			Size = UDim2.new(1, -96, 0, 12),
			Position = UDim2.fromOffset(PAD_LEFT + LOGO_WIDTH + PAD_LEFT, 21),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 903,
			Parent = bar,
		})

		-- the button that brings the menu back
		toggleButton = OVX.make("TextButton", {
			Name = "MenuToggle",
			BackgroundColor3 = Color3.fromRGB(38, 38, 50),
			BorderSizePixel = 0,
			AutoButtonColor = false,
			FontFace = font(),
			Text = "",
			Position = UDim2.new(1, -(PAD_RIGHT + TOGGLE_WIDTH), 0, 12),
			Size = UDim2.fromOffset(TOGGLE_WIDTH, TOGGLE_HEIGHT),
			ZIndex = 904,
			Parent = bar,
		})

		toggleLabel = OVX.make("TextLabel", {
			Name = "Label",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = "HIDE",
			TextColor3 = OVX.colors.text,
			TextSize = 9,
			Position = UDim2.fromOffset(0, 2),
			Size = UDim2.fromOffset(TOGGLE_WIDTH, 14),
			ZIndex = 905,
			Parent = toggleButton,
		})

		OVX.connect(toggleButton.MouseButton1Click, function()
			OVX.toggleMenu()
		end)

		OVX.connect(toggleButton.MouseEnter, function()
			toggleButton.BackgroundColor3 = Color3.fromRGB(38, 38, 50)
			toggleLabel.TextColor3 = Color3.fromRGB(245, 245, 255)
		end)

		OVX.connect(toggleButton.MouseLeave, function()
			toggleButton.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
			toggleLabel.TextColor3 = OVX.colors.text
		end)

		return bar
	end

	------------------------------------------------------------------ update
	local function updateStats(force)
		local now = os.clock()
		if not force and (now - lastUpdate) < 0.5 then
			return
		end
		lastUpdate = now

		if not statsLabel then
			return
		end

		statsLabel.Text = statText()
		layoutBar()
	end

	OVX.connect(RunService.RenderStepped, function()
		frames = frames + 1

		local now = os.clock()
		local elapsed = now - fpsTimer
		if elapsed >= 1 then
			fps = round(frames / elapsed)
			frames = 0
			fpsTimer = now
			updateStats(true)
		end
	end)

	------------------------------------------------------------------- api
	local function refreshToggle()
		if not toggleLabel then
			return
		end
		local visible = OVX.menuIsVisible()
		toggleLabel.Text = visible and "HIDE" or "SHOW"
		toggleLabel.TextColor3 = visible and OVX.colors.text or ACCENT
	end

	function OVX.setStatusBarVisible(visible)
		buildBar()

		-- the bar is the way back to the menu, it may not disappear while
		-- the menu itself is hidden
		if not visible and not OVX.menuIsVisible() then
			OVX.notify("info", "status bar", "the bar stays until the menu is open again")
			return
		end

		bar.Visible = visible and true or false
		if visible then
			updateStats(true)
			refreshToggle()
		end
	end

	function OVX.toggleStatusBar()
		buildBar()
		OVX.setStatusBarVisible(not bar.Visible)
	end

	-- The menu can be hidden completely, the status bar stays so the user
	-- can bring it back with the keybind or with the button.
	function OVX.setMenuVisible(visible)
		visible = visible and true or false
		OVX.menuVisible = visible

		if window and type(window.set_menu_visibility) == "function" then
			window.set_menu_visibility(visible)
		elseif window and window.frame then
			window.frame.Visible = visible
		elseif library.main_frame and library.main_frame[#library.main_frame] then
			library.main_frame[#library.main_frame].Visible = visible
		end

		-- the library hides the player list together with the window, the
		-- setting of the OVX layer is the one that counts
		if visible and OVX.settings.player_list and window
			and type(window.toggle_playerlist) == "function" then
			window.toggle_playerlist(true)
		end

		refreshToggle()
		OVX.emit("menu:visibility", visible)
	end

	function OVX.toggleMenu()
		OVX.setMenuVisible(not OVX.menuIsVisible())
		OVX.setStatusBarVisible(true)
		return OVX.menuVisible
	end

	function OVX.menuIsVisible()
		return OVX.menuVisible ~= false
	end

	------------------------------------------------------------------ mount
	OVX.menuVisible = true

	task.defer(function()
		-- the stock watermark is replaced by the status bar
		if window and window.watermark_holder then
			window.watermark_holder.Visible = false
		end
		if window and window.watermark_label then
			window.watermark_label.Visible = false
		end

		buildBar()
		updateStats(true)
		refreshToggle()

		-- the status bar is the watermark, it is visible from the start
		OVX.setStatusBarVisible(true)
	end)

	OVX.on("menu:visibility", refreshToggle)

	return OVX
end
