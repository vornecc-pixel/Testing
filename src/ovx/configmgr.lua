--[[
	OVX configuration manager — profiles with drag-to-reorder, unsaved change
	tracking, restore defaults, autosave and rename/delete with confirmation.
]]

local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

return function(ctx)
	local library = ctx.library
	local flags = ctx.flags
	local OVX = ctx.ovx

	local ACCENT = OVX.colors.accent

	local function font()
		return library.font or Enum.Font.Gotham
	end

	local directory = (library.directory or "inactivity") .. "/configs/"

	local state = {
		order = {},
		baseline = nil,
		dirty = false,
		current = nil,
		autosaveTimer = 0,
	}

	------------------------------------------------------------------ helpers
	local function listFiles()
		local names = {}
		if not listfiles then
			return names
		end
		local ok, files = pcall(listfiles, directory)
		if not ok or type(files) ~= "table" then
			return names
		end
		for _, file in ipairs(files) do
			local name = string.match(file, "([^/\\]+)%.cfg$")
			if name then
				table.insert(names, name)
			end
		end
		table.sort(names)
		return names
	end

	local function profilePath(name)
		return directory .. name .. ".cfg"
	end

	local function currentConfig()
		local ok, json = pcall(library.get_config, library)
		if ok then
			return json
		end
		return nil
	end

	local function markClean()
		state.baseline = currentConfig()
		state.dirty = false
		OVX.emit("config:dirty", false)
	end

	local function refreshOrder()
		local names = listFiles()
		local ordered = {}
		for _, name in ipairs(state.order) do
			if table.find(names, name) then
				table.insert(ordered, name)
			end
		end
		for _, name in ipairs(names) do
			if not table.find(ordered, name) then
				table.insert(ordered, name)
			end
		end
		state.order = ordered
		return ordered
	end

	------------------------------------------------------------------- api
	function OVX.saveProfile(name)
		name = name or state.current
		if not name or name == "" then
			OVX.notify("warning", "no profile selected", "type a name first")
			return false
		end
		local json = currentConfig()
		if not json then
			return false
		end
		pcall(writefile, profilePath(name), json)
		state.current = name
		refreshOrder()
		markClean()
		OVX.notify("success", "profile saved", name)
		OVX.emit("config:profiles")
		return true
	end

	function OVX.loadProfile(name)
		name = name or state.current
		if not name then
			return false
		end
		local ok, body = pcall(readfile, profilePath(name))
		if not ok or type(body) ~= "string" then
			OVX.notify("error", "profile missing", tostring(name))
			return false
		end
		OVX.applying = true
		pcall(library.load_config, library, body)
		task.defer(function()
			OVX.applying = false
		end)
		state.current = name
		markClean()
		OVX.notify("success", "profile loaded", name)
		OVX.emit("config:profiles")
		return true
	end

	function OVX.renameProfile(from, to)
		if not from or not to or to == "" then
			return false
		end
		local ok, body = pcall(readfile, profilePath(from))
		if not ok then
			OVX.notify("error", "rename failed", "profile not found")
			return false
		end
		pcall(writefile, profilePath(to), body)
		pcall(delfile, profilePath(from))
		if state.current == from then
			state.current = to
		end
		refreshOrder()
		OVX.notify("success", "profile renamed", from .. " -> " .. to)
		OVX.emit("config:profiles")
		return true
	end

	function OVX.deleteProfile(name)
		if not name then
			return false
		end
		pcall(delfile, profilePath(name))
		if state.current == name then
			state.current = nil
		end
		refreshOrder()
		OVX.notify("info", "profile deleted", name)
		OVX.emit("config:profiles")
		return true
	end

	function OVX.restoreDefaults()
		local count = 0
		for _, entry in ipairs(OVX.elements) do
			if entry.default ~= nil and entry.restore then
				OVX.applying = true
				entry.restore(entry.default)
				count = count + 1
			end
		end
		task.defer(function()
			OVX.applying = false
		end)
		OVX.notify("success", "defaults restored", count .. " settings reset")
		OVX.emit("config:dirty", true)
		return count
	end

	function OVX.profiles()
		return refreshOrder()
	end

	-------------------------------------------------------- dirty tracking
	local function updateDirty()
		local json = currentConfig()
		if not json then
			return
		end
		if json ~= state.baseline then
			if not state.dirty then
				state.dirty = true
				OVX.emit("config:dirty", true)
			end
		elseif state.dirty then
			state.dirty = false
			OVX.emit("config:dirty", false)
		end
	end

	task.spawn(function()
		while OVX.running() do
			task.wait(0.6)
			updateDirty()

			if OVX.settings.autosave and state.dirty then
				local name = state.current or "autosave"
				pcall(writefile, profilePath(name), currentConfig() or "")
				state.baseline = currentConfig()
				state.dirty = false
				OVX.emit("config:dirty", false)
			end
		end
	end)

	------------------------------------------------------- profile list UI
	local listHolder
	local dirtyLabel

	local function renderProfiles()
		if not listHolder then
			return
		end

		for _, child in ipairs(listHolder:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end

		local names = refreshOrder()

		if #names == 0 then
			local empty = OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				Text = "no profiles yet",
				TextColor3 = OVX.colors.muted,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				Size = UDim2.new(1, -8, 0, 18),
				LayoutOrder = 0,
				Parent = listHolder,
			})
			return
		end

		for index, name in ipairs(names) do
			local row = OVX.make("TextButton", {
				BackgroundColor3 = Color3.fromRGB(22, 22, 30),
				BorderSizePixel = 0,
				FontFace = font(),
				Text = "",
				AutoButtonColor = false,
				Size = UDim2.new(1, -8, 0, 20),
				LayoutOrder = index,
				Parent = listHolder,
			})

			local nameLabel = OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				Text = name,
				TextColor3 = name == state.current and ACCENT or OVX.colors.text,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.new(0, 10, 0, 2),
				Size = UDim2.new(1, -60, 0, 16),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = row,
			})

			local actions = OVX.make("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = font(),
				Text = "load",
				TextColor3 = OVX.colors.muted,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Right,
				Size = UDim2.new(0, 44, 0, 16),
				Position = UDim2.new(1, -54, 0, 2),
				Parent = row,
			})

			OVX.connect(row.MouseEnter, function()
				OVX.tween(row, { BackgroundColor3 = Color3.fromRGB(32, 32, 42) }, 0.14)
				actions.TextColor3 = ACCENT
			end)
			OVX.connect(row.MouseLeave, function()
				OVX.tween(row, { BackgroundColor3 = Color3.fromRGB(22, 22, 30) }, 0.14)
				actions.TextColor3 = OVX.colors.muted
			end)

			OVX.connect(row.MouseButton1Click, function()
				OVX.loadProfile(name)
			end)

			-- drag to reorder
			OVX.connect(row.InputBegan, function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					OVX.dragProfile(name, index)
				end
			end)

			-- right click opens the profile menu
			OVX.connect(row.InputBegan, function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton2 then
					OVX.showProfileMenu(name, UserInputService:GetMouseLocation())
				end
			end)
		end
	end

	-- The menu shown when a profile row is right clicked.
	function OVX.buildProfileMenu(name)
		return {
			title = name,
			actions = {
				{ "load", function()
					OVX.loadProfile(name)
				end },
				{ "save over", function()
					OVX.saveProfile(name)
				end },
				{ "rename…", function()
					OVX.requestRename(name)
				end },
				{ "delete", function()
					OVX.requestDelete(name)
				end },
			},
		}
	end

	function OVX.showProfileMenu(name, screenPosition)
		local menu = OVX.buildProfileMenu(name)
		local items = {}
		for _, action in ipairs(menu.actions) do
			table.insert(items, action)
		end
		return OVX.openMenu(menu.title, items, screenPosition)
	end

	-- Renaming asks for the new name through the profile name field of the
	-- config tab, so the user is not forced into a tiny inline text box.
	function OVX.requestRename(name)
		local typed = flags["ovx_profile_name"]
		if typed and typed ~= "" then
			OVX.renameProfile(name, typed)
			return
		end

		OVX.notify("warning", "rename failed", "type the new name in the profile field first")
	end

	function OVX.requestDelete(name)
		OVX.confirm(
			"delete profile '" .. name .. "'?",
			"The profile is removed from disk. This cannot be undone.",
			function()
				OVX.deleteProfile(name)
			end
		)
	end

	--- drag to reorder profiles
	local draggingProfile = nil

	function OVX.dragProfile(name, index)
		draggingProfile = { name = name, index = index }
	end

	OVX.connect(RunService.RenderStepped, function()
		if not draggingProfile or not listHolder then
			return
		end
		local mouse = UserInputService:GetMouseLocation()
		local target = 1
		for index, row in ipairs(listHolder:GetChildren()) do
			if row:IsA("GuiObject") then
				if mouse.Y < row.AbsolutePosition.Y + row.AbsoluteSize.Y * 0.5 then
					target = index
					break
				end
				target = index
			end
		end
		if target ~= draggingProfile.index then
			-- move in the order list and re-render
			local list = state.order
			local from = table.find(list, draggingProfile.name)
			if from then
				table.remove(list, from)
				table.insert(list, target, draggingProfile.name)
				draggingProfile.index = target
				renderProfiles()
			end
		end
	end)

	------------------------------------------------------------------ mount
	function OVX.mountConfigManager(section)
		-- The profile rows live in their own frame so re-rendering the list
		-- never removes the controls the library placed in the section.
		listHolder = OVX.make("Frame", {
			Name = "OVXProfileHolder",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 100,
			Parent = section.holder,
		})

		OVX.make("UIListLayout", {
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = listHolder,
		})

		dirtyLabel = OVX.make("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = font(),
			Text = "",
			TextColor3 = OVX.colors.warning,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, -8, 0, 16),
			LayoutOrder = 101,
			Parent = section.holder,
		})

		OVX.on("config:dirty", function(dirty)
			if dirtyLabel then
				dirtyLabel.Text = dirty and "● unsaved changes" or ""
				dirtyLabel.TextColor3 = dirty and OVX.colors.warning or OVX.colors.muted
			end
		end)

		OVX.on("config:profiles", renderProfiles)

		task.defer(renderProfiles)
		markClean()
	end

	OVX.configState = state
	return OVX
end
