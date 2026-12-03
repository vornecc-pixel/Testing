--[[
	tools/test/mock_library.lua — a stand-in for the vaderpaste UI library.

	It mirrors the parts of the real library that the OVX layer depends on:
	the constructor signatures, the shape of every returned config table, the
	way flags are stored and the fact that callbacks fire while the control is
	being built.
]]

return function()
	local library = {
		flags = {},
		config_flags = {},
		connections = {},
		notifications = {},
		instances = {},
		main_frame = {},
		current_tab = nil,
		current_element_open = nil,
		directory = "inactivity",
		font = Enum.Font.Gotham,
		reduced_motion = false,
	}

	library.__index = library

	local flags = library.flags
	local http_service = game:GetService("HttpService")

	------------------------------------------------------------------ theme
	local themes = {
		preset = {
			accent = Color3.fromRGB(100, 100, 255),
			text = Color3.fromRGB(255, 255, 255),
			unselected_text = Color3.fromRGB(170, 170, 170),
			background = Color3.fromRGB(26, 26, 26),
		},
		utility = {
			accent = {
				ImageColor3 = {},
				BackgroundColor3 = {},
			},
		},
	}

	function library:apply_theme(instance, theme, property)
		table.insert(themes.utility[theme][property], instance)
	end

	function library:update_theme(theme, color)
		for _, property in pairs(themes.utility[theme]) do
			for _, object in pairs(property) do
				object[property] = color
			end
		end
		themes.preset[theme] = color
	end

	function library:create(className, options)
		local instance = Instance.new(className)
		for key, value in pairs(options or {}) do
			instance[key] = value
		end
		return instance
	end

	function library:animation(text)
		local pattern = {}
		for index = 1, #text do
			pattern[index] = string.sub(text, 1, index)
		end
		return pattern
	end

	function library:connection(signal, callback)
		local connection = signal:Connect(callback)
		table.insert(library.connections, connection)
		return connection
	end

	------------------------------------------------------------------ window
	library.gui = library:create("ScreenGui", {
		Enabled = true,
		DisplayOrder = 2,
		ZIndexBehavior = 1,
		Parent = game:GetService("CoreGui"),
	})

	function library:window(properties)
		local cfg = {
			name = properties.name or "window",
			size = properties.size or UDim2.fromOffset(500, 650),
			logo = properties.logo,
		}

		-- every window of the real library creates a floating watermark
		cfg.watermark_holder = library:create("Frame", {
			Parent = library.gui,
			Size = UDim2.fromOffset(120, 40),
			BackgroundTransparency = 1,
		})
		cfg.watermark_label = library:create("TextLabel", {
			Parent = cfg.watermark_holder,
			Text = cfg.name,
			Size = UDim2.fromOffset(120, 16),
			BackgroundTransparency = 1,
		})

		local frame = library:create("Frame", {
			Parent = library.gui,
			Active = true,
			Draggable = true,
			Size = cfg.size,
			BackgroundColor3 = Color3.fromRGB(40, 40, 40),
		})
		table.insert(library.main_frame, frame)

		local inline = library:create("Frame", {
			Parent = frame,
			Size = UDim2.new(1, -4, 1, -4),
			BackgroundColor3 = Color3.fromRGB(26, 26, 26),
		})

		local main = library:create("Frame", {
			Parent = inline,
			Size = UDim2.new(1, -4, 1, -4),
			BackgroundColor3 = Color3.fromRGB(26, 26, 26),
		})

		cfg.tab_holder = library:create("Frame", {
			Parent = main,
			Size = UDim2.new(1, -32, 0, 0),
			BackgroundTransparency = 1,
		})
		library:create("UIListLayout", {
			Parent = cfg.tab_holder,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
		})

		cfg.tab_instance_holder = library:create("Frame", {
			Parent = main,
			Size = UDim2.new(1, -30, 1, -48),
			BackgroundColor3 = Color3.fromRGB(22, 22, 22),
		})

		cfg.title = library:create("TextLabel", {
			Parent = frame,
			Text = cfg.name,
			Size = UDim2.fromOffset(200, 16),
			BackgroundTransparency = 1,
		})

		-- the parts of the window are published, the OVX layer uses them
		cfg.frame = frame
		cfg.inner = inline
		cfg.main = main

		function cfg.set_menu_visibility(visible)
			frame.Visible = visible and true or false
		end

		return setmetatable(cfg, library)
	end

	--------------------------------------------------------------------- tab
	function library:tab(properties)
		local cfg = {
			name = properties.name or "tab",
			enabled = false,
		}

		local button = library:create("TextButton", {
			Parent = self.tab_holder,
			Text = cfg.name,
			Size = UDim2.new(0.333, -4, 0, 22),
			BackgroundTransparency = 1,
		})

		local tab = library:create("Frame", {
			Parent = self.tab_instance_holder,
			Visible = false,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
		})

		local columns = library:create("Frame", {
			Parent = tab,
			Size = UDim2.new(1, -12, 1, -12),
			BackgroundTransparency = 1,
		})
		library:create("UIListLayout", {
			Parent = columns,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
		})

		local function column(side)
			local frame = library:create("ScrollingFrame", {
				Parent = columns,
				Size = UDim2.new(0.5, -64, 1, 0),
				BackgroundTransparency = 1,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
			})
			library:create("UIListLayout", {
				Parent = frame,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			})
			library:create("UIPadding", {
				Parent = frame,
				PaddingBottom = UDim.new(0, 15),
			})
			return frame
		end

		cfg.left = column("left")
		cfg.right = column("right")
		cfg.column_holder = tab

		function cfg.open_tab()
			if library.current_tab and library.current_tab[1] ~= button then
				library.current_tab[2].Visible = false
			end
			library.current_tab = { button, tab }
			tab.Visible = true
		end

		button.MouseButton1Click:Connect(cfg.open_tab)

		cfg.instance = button

		return setmetatable(cfg, library)
	end

	----------------------------------------------------------------- section
	function library:section(properties)
		local cfg = {
			name = properties.name or "section",
			side = properties.side or "left",
		}

		local section = library:create("Frame", {
			Parent = self[cfg.side],
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		})

		local inline = library:create("Frame", {
			Parent = section,
			Position = UDim2.new(0, 0, 0, 4),
			Size = UDim2.new(1, 0, 1, -4),
			BackgroundColor3 = Color3.fromRGB(8, 8, 8),
		})

		local name = library:create("TextLabel", {
			Parent = inline,
			Text = cfg.name,
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundTransparency = 1,
		})

		local body = library:create("Frame", {
			Parent = inline,
			Position = UDim2.new(0, 2, 0, 2),
			Size = UDim2.new(1, -4, 1, -4),
			BackgroundColor3 = Color3.fromRGB(22, 22, 22),
		})

		local elements = library:create("Frame", {
			Parent = body,
			Position = UDim2.new(0, 12, 0, 12),
			Size = UDim2.new(1, -24, 0, 0),
			BackgroundTransparency = 1,
		})

		library:create("UIListLayout", {
			Parent = elements,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 3),
		})

		cfg.holder = elements
		cfg.instance = name
		cfg.body = body

		return setmetatable(cfg, library)
	end

	---------------------------------------------------------------- controls
	local function row(self)
		local inline = library:create("Frame", {
			Parent = self.holder,
			Size = UDim2.new(1, -26, 0, 16),
			BackgroundColor3 = Color3.fromRGB(8, 8, 8),
		})
		return inline
	end

	function library:toggle(properties)
		local cfg = {
			flag = properties.flag or tostring(math.random(1, 9999999)),
			name = properties.name or "Toggle",
			callback = properties.callback or function() end,
			default = properties.default or false,
		}

		local object = library:create("TextButton", {
			Parent = self.holder,
			Text = cfg.name,
			Size = UDim2.new(1, -26, 0, 12),
			BackgroundTransparency = 1,
		})

		function cfg.set(value)
			flags[cfg.flag] = value
			cfg.callback(value)
		end

		cfg.set(cfg.default)

		cfg.instance = object

		return setmetatable(cfg, library)
	end

	function library:slider(properties)
		local cfg = {
			flag = properties.flag or tostring(math.random(1, 9999999)),
			name = properties.name or "Slider",
			callback = properties.callback or function() end,
			min = properties.min or 0,
			max = properties.max or 100,
			intervals = properties.interval or 1,
			default = properties.default or 10,
		}

		local inline = row(self)
		local object = library:create("TextLabel", {
			Parent = self.holder,
			Text = cfg.name or "",
			Size = UDim2.new(1, -26, 0, 12),
			BackgroundTransparency = 1,
		})

		function cfg.set(value)
			if type(value) ~= "number" then
				return
			end
			cfg.value = math.max(cfg.min, math.min(cfg.max, value))
			flags[cfg.flag] = cfg.value
			cfg.callback(cfg.value)
		end

		cfg.set(cfg.default)

		cfg.instance = object or inline

		return setmetatable(cfg, library)
	end

	function library:dropdown(properties)
		local cfg = {
			flag = properties.flag or tostring(math.random(1, 9999999)),
			name = properties.name or "Dropdown",
			callback = properties.callback or function() end,
			items = properties.items or { "1", "2", "3" },
			multi = properties.multi or false,
		}
		cfg.default = properties.default or cfg.items[1]

		local inline = row(self)
		local object = library:create("TextLabel", {
			Parent = self.holder,
			Text = cfg.name or "",
			Size = UDim2.new(1, -26, 0, 12),
			BackgroundTransparency = 1,
		})

		function cfg.set(value)
			flags[cfg.flag] = value
			cfg.callback(value)
		end

		function cfg:refresh_options(list)
			self._options = list
		end

		cfg.set(cfg.default)

		cfg.instance = object or inline

		return setmetatable(cfg, library)
	end

	function library:colorpicker(properties)
		local cfg = {
			flag = properties.flag or tostring(math.random(1, 9999999)),
			name = properties.name or "Colour",
			callback = properties.callback or function() end,
			color = properties.color or Color3.fromRGB(255, 255, 255),
			alpha = properties.alpha or 1,
		}

		local icon = library:create("Frame", {
			Parent = self.holder,
			Size = UDim2.new(0, 10, 0, 10),
			BackgroundColor3 = Color3.fromRGB(8, 8, 8),
		})

		function cfg.set(color, alpha)
			cfg.color = color
			cfg.alpha = alpha
			flags[cfg.flag] = { Color = color, Transparency = alpha }
			cfg.callback(color, alpha)
		end

		cfg.set(cfg.color, cfg.alpha)

		cfg.instance = icon

		return setmetatable(cfg, library)
	end

	function library:keybind(properties)
		local cfg = {
			flag = properties.flag or tostring(math.random(1, 9999999)),
			name = properties.name,
			callback = properties.callback or function() end,
			key = properties.default or properties.key or nil,
			mode = properties.mode or "toggle",
			active = properties.default or false,
		}

		flags[cfg.flag] = {}

		local keybind = library:create("TextButton", {
			Parent = self.holder,
			Text = "[...]",
			Size = UDim2.new(0, 16, 1, 0),
			BackgroundTransparency = 1,
		})

		function cfg.set(input)
			if type(input) == "boolean" then
				cfg.active = input
				flags[cfg.flag] = { mode = cfg.mode, key = cfg.key, active = cfg.active }
				cfg.callback(input)
			elseif type(input) == "table" then
				cfg.key = input.key or "..."
				cfg.mode = input.mode or cfg.mode
				cfg.active = input.active or cfg.active
				if input.active then
					cfg.active = input.active
				end
				flags[cfg.flag] = { mode = cfg.mode, key = cfg.key, active = cfg.active }
			end
		end

		cfg.set({ mode = cfg.mode, active = cfg.active, key = cfg.key })

		cfg.instance = keybind

		return setmetatable(cfg, library)
	end

	function library:button(properties)
		local cfg = {
			name = properties.text or properties.name or "Button",
			callback = properties.callback or function() end,
		}

		local button = library:create("TextButton", {
			Parent = self.holder,
			Text = cfg.name,
			Size = UDim2.new(1, -26, 0, 16),
		})

		button.MouseButton1Click:Connect(function()
			cfg.callback()
		end)

		cfg.instance = button

		return setmetatable(cfg, library)
	end

	function library:textbox(properties)
		local cfg = {
			placeholder = properties.placeholder or "type here...",
			default = properties.default,
			flag = properties.flag or "...",
			callback = properties.callback or function() end,
		}

		local textbox = library:create("TextBox", {
			Parent = self.holder,
			Text = "",
			Size = UDim2.new(1, -26, 0, 16),
		})

		function cfg.set(text)
			flags[cfg.flag] = text
			textbox.Text = text
			cfg.callback(text)
		end

		cfg.instance = textbox

		return setmetatable(cfg, library)
	end

	------------------------------------------------------------------ config
	function library:get_config()
		local config = {}
		for key, value in pairs(flags) do
			config[key] = value
		end
		return http_service:JSONEncode(config)
	end

	function library:load_config(json)
		local config = http_service:JSONDecode(json)
		for key, value in pairs(config) do
			local setter = library.config_flags[key]
			if setter then
				setter(value)
			end
		end
	end

	function library:config_list_update() end

	-- the real library hands the game back like this
	function library:unload()
		if library.gui then
			library.gui:Destroy()
		end

		for _, connection in ipairs(library.connections) do
			if connection and connection.Connected then
				connection:Disconnect()
			end
		end
		library.connections = {}

		for _, item in ipairs(library.instances) do
			if item and item.Parent then
				item:Destroy()
			end
		end
		library.instances = {}

		getgenv().library = nil
	end

	function library:panel(properties)
		local cfg = {
			name = properties.name or "Are you sure?",
			options = properties.options or { "Confirm", "Discard" },
			callback = properties.callback or function() end,
		}
		return cfg
	end

	return library
end
