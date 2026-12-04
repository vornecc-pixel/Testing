--[[
	tools/test/e2e.lua — boot the generated script end to end.

	Unlike selftest.lua, which drives the OVX modules directly, this test
	runs the finished overtonight.lua exactly like an executor would: the
	library is fetched over http (the mock answers with the local
	library.lua), the modules are compiled at runtime and the whole menu is
	built.

	Everything the user sees has to survive that trip.
]]

local mock = mockRoblox

-------------------------------------------------------------------- helpers
local failures = 0
local checks = 0

local function check(condition, message)
	checks = checks + 1
	if not condition then
		failures = failures + 1
		print("  \x1b[31mFAIL\x1b[0m " .. message)
	end
end

local function step(name)
	print("  · " .. name)
end

local function attempt(label, fn)
	local ok, err = pcall(fn)
	if not ok then
		failures = failures + 1
		print("  \x1b[31mFAIL\x1b[0m " .. label .. ": " .. tostring(err))
		return false
	end
	return true
end

--------------------------------------------------------------------- setup
-- The generated script downloads the UI library. The mock hands out the
-- local copy instead.
mock.httpFallback = function()
	return LIBRARY_SOURCE
end

print("\x1b[1mOVX end-to-end test\x1b[0m")

local chunk, err = load(GENERATED_SOURCE, "overtonight")
if not chunk then
	failures = failures + 1
	print("  \x1b[31mFAIL\x1b[0m the generated script does not compile: " .. tostring(err))
	return failures
end

local ok, result = pcall(chunk)
if not ok then
	failures = failures + 1
	print("  \x1b[31mFAIL\x1b[0m the generated script failed: " .. tostring(result))
	return failures
end

check(type(result) == "table", "the script did not return its table")
if type(result) ~= "table" then
	return failures
end

check(result.name == "OverTonight - Private", "the product name is wrong")
check(result.library ~= nil, "the UI library was not loaded")
check(result.window ~= nil, "no window was created")
check(result.flags ~= nil, "the flag table is missing")
check(result.ovx ~= nil, "the OVX layer did not start")
check(result.logo ~= nil and result.logo:find("data:image/png;base64,") == 1, "the logo is missing")

if #mock.warnings > 0 then
	failures = failures + 1
	for _, warning in ipairs(mock.warnings) do
		print("  \x1b[31mFAIL\x1b[0m " .. warning)
	end
end

local OVX = result.ovx
local library = result.library
local window = result.window

check(type(OVX) == "table" and OVX.settings ~= nil, "the OVX settings are missing")
check(#OVX.tabs == 5, "expected 5 tabs, got " .. tostring(#OVX.tabs))
check(#OVX.elements > 0, "no elements were registered")
check(window.frame ~= nil, "the window frame is missing")

local tabNames = {}
for _, tab in ipairs(OVX.tabs) do
	tabNames[tab.name] = true
end
for _, name in ipairs({ "Combat", "ESP", "World Visuals", "Misc/Exploits", "Settings" }) do
	check(tabNames[name] == true, "the " .. name .. " tab is missing")
end
check(tabNames["preview"] == nil, "the preview is still a tab of the main menu")

-- Every single one of the 5 tabs must populate BOTH its left and right columns
for _, tab in ipairs(OVX.tabs) do
	local leftFrames = 0
	local rightFrames = 0
	if tab.left then
		for _, child in ipairs(tab.left:GetChildren()) do
			if child:IsA("Frame") and child.Visible then
				leftFrames = leftFrames + 1
			end
		end
	end
	if tab.right then
		for _, child in ipairs(tab.right:GetChildren()) do
			if child:IsA("Frame") and child.Visible then
				rightFrames = rightFrames + 1
			end
		end
	end
	check(leftFrames > 0 and rightFrames > 0,
		"tab '" .. tostring(tab.name) .. "' has an empty column (left=" .. leftFrames .. ", right=" .. rightFrames .. ")")
end

step("tabs: " .. tostring(#OVX.tabs) .. ", elements: " .. tostring(#OVX.elements))

--------------------------------------------------------------- gameplay
-- The gameplay layer is the biggest part of the script, so it has to come
-- up with the menu and it has to survive a frame.
check(OVX.gameplay ~= nil, "the gameplay layer did not start")
check(OVX.gameplay and type(OVX.gameplay.settings) == "table", "the gameplay settings are missing")

local gameplayRows = 0
for _, entry in ipairs(OVX.elements) do
	if entry.flag and entry.flag:sub(1, 3) == "gp_" then
		gameplayRows = gameplayRows + 1
	end
end
check(gameplayRows == 283, "expected 283 gameplay rows, got " .. tostring(gameplayRows))

attempt("open each of the 5 tabs", function()
	for _, tab in ipairs(OVX.tabs) do
		OVX.openTab(tab)
	end
end)

attempt("run the gameplay layer", function()
	for _ = 1, 3 do
		mock.services.RunService.RenderStepped:Fire()
	end
end)

------------------------------------------------------ gameplay sections
local menu = OVX.gameplayMenu
check(menu ~= nil, "the gameplay menu helper was not built")
if menu then
	check(#menu.order == 17, "expected 17 gameplay sections across 4 tabs, got " .. tostring(#menu.order))
	check(menu.active() ~= nil, "no active gameplay section")

	local visibleCount = 0
	for _, id in ipairs(menu.order) do
		local body = menu.groups[id].section.body
		local outer = body and body.Parent and body.Parent.Parent
		if outer and outer.Visible then
			visibleCount = visibleCount + 1
		end
	end
	check(visibleCount == 17, "all 17 gameplay sections must stay visible across both columns, got " .. tostring(visibleCount))

	attempt("select the hud section", function()
		menu.select("hud")
	end)
	check(menu.active() == "hud", "the hud section did not become active")
	check(OVX.currentTab and OVX.currentTab.name == "World Visuals", "selecting hud did not switch to World Visuals")
end

------------------------------------------------------------- interaction
attempt("toggle the sidebar", function()
	OVX.setSidebar(true)
end)
check(OVX.settings.sidebar == true, "the sidebar did not turn on")

attempt("open the command palette", function()
	OVX.openOverlay("palette")
end)
local overlay = library.gui:FindFirstChild("OVXOverlay")
check(overlay ~= nil and overlay.Visible == true, "the palette did not open")
OVX.closeOverlay()

attempt("open the search", function()
	OVX.openOverlay("search")
end)
OVX.closeOverlay()

attempt("open the context menu", function()
	OVX.openContextMenu(OVX.elementByFlag["ovx_ui_scale"], Vector2.new(80, 80))
end)

attempt("send a notification", function()
	OVX.notify("success", "hello", "world")
end)

attempt("change the theme", function()
	library:update_theme("accent", Color3.fromRGB(139, 92, 246))
end)

attempt("save a profile", function()
	OVX.saveProfile("e2e")
end)
check(OVX.configState.current == "e2e", "the profile was not saved")
check(mock.files["inactivity/configs/e2e.cfg"] ~= nil, "the profile was not written")

attempt("open every tab", function()
	for _, tab in ipairs(OVX.tabs) do
		OVX.openTab(tab)
		check(OVX.currentTab == tab, "the current tab was not updated")
	end
end)

attempt("run a few frames", function()
	for _ = 1, 3 do
		mock.services.RunService.RenderStepped:Fire()
		mock.services.RunService.Heartbeat:Fire(0.016)
	end
end)

-------------------------------------------------------------- status bar
local bar = library.gui:FindFirstChild("OVXStatusBar")
check(bar ~= nil, "the status bar was not created")
check(bar ~= nil and bar.Visible == true, "the status bar is not visible")

if bar then
	local logo = bar:FindFirstChild("Logo")
	local title = bar:FindFirstChild("Title")
	local stats = bar:FindFirstChild("Stats")

	check(logo ~= nil, "the status bar has no logo")
	check(logo ~= nil and logo.Image ~= nil and logo.Image ~= "", "the logo has no image")
	check(title ~= nil and title.Text == "OverTonight - Private", "the status bar has no title")

	if stats then
		check(stats.Text:find("fps") ~= nil, "the status bar does not show the fps")
		check(stats.Text:find("ping") ~= nil, "the status bar does not show the ping")
		check(stats.Text:find("123456789") ~= nil, "the status bar does not show the place id")
		check(stats.Text:find("Tester") ~= nil, "the status bar does not show the user name")

		-- every value appears exactly once, nothing is printed twice
		local function occurrences(needle)
			local count = 0
			local at = 1
			while true do
				local found = stats.Text:find(needle, at, true)
				if not found then
					break
				end
				count = count + 1
				at = found + 1
			end
			return count
		end
		check(occurrences("fps") == 1, "the fps is printed more than once")
		check(occurrences("ping") == 1, "the ping is printed more than once")
		check(occurrences("123456789") == 1, "the place id is printed more than once")
		check(occurrences("Tester") == 1, "the user is printed more than once")
	end
end

-- the chip has to stay as small as the content needs it to be
check(bar.Size.Y.Offset <= 42, "the status bar is too tall: " .. tostring(bar.Size.Y.Offset))
check(bar.Size.X.Offset <= 380, "the status bar is too wide: " .. tostring(bar.Size.X.Offset))

-- the floating watermark of the library is replaced by the status bar
check(window.watermark_holder == nil or window.watermark_holder.Visible == false,
	"the old watermark is still visible")
check(window.watermark_label == nil or window.watermark_label.Visible == false,
	"the old watermark text is still visible")

-- the title of the window may not sit on the accent line
if window.title and window.accent_line then
	check(window.title.Position.Y.Offset >= 2,
		"the title of the window is drawn through the accent line")
	check(window.title.Size.Y.Offset >= 12, "the title of the window has no room")
end

-------------------------------------------------------------- menu toggle
check(OVX.menuIsVisible() == true, "the menu should start visible")

attempt("hide the menu", function()
	OVX.setMenuVisible(false)
end)
check(window.frame ~= nil and window.frame.Visible == false, "the window did not hide")

attempt("toggle the menu", function()
	OVX.toggleMenu()
end)
check(window.frame ~= nil and window.frame.Visible == true, "the window did not come back")
OVX.setMenuVisible(true)

------------------------------------------------------------ the preview
attempt("open the preview", function()
	OVX.preview.open()
end)
check(OVX.preview.isOpen() == true, "the preview window did not open")

local previewWindow = OVX.preview.window()
check(previewWindow ~= nil, "the preview has no window")
check(previewWindow ~= nil and previewWindow.frame ~= nil, "the preview window has no frame")
check(previewWindow ~= nil and previewWindow.frame ~= window.frame,
	"the preview still lives inside the main menu")
check(#OVX.extraTabs == 1, "the preview tab is not registered as an extra tab")

attempt("close the preview", function()
	OVX.preview.close()
end)
check(OVX.preview.isOpen() == false, "the preview window did not close")

attempt("refresh the preview", function()
	if OVX.preview then
		OVX.preview.refresh()
	end
end)

attempt("destroy the preview", function()
	if OVX.preview then
		OVX.preview.destroy()
	end
end)

--------------------------------------------------------------- keybinds
local keybindEntry = nil
for _, entry in ipairs(OVX.elements) do
	if entry.kind == "keybind" then
		keybindEntry = entry
		break
	end
end
check(keybindEntry ~= nil, "no keybind element was registered")

if keybindEntry then
	attempt("capture a key", function()
		OVX.beginCapture(keybindEntry)
	end)
	attempt("bind a key", function()
		keybindEntry.restore({ key = Enum.KeyCode.LeftControl, mode = "toggle" })
	end)
	check(keybindEntry.current.key == Enum.KeyCode.LeftControl, "the key was not stored")
	attempt("clear the keybind", function()
		keybindEntry.restore({ key = "...", mode = "toggle" })
	end)
	check(keybindEntry.current.key == "...", "the keybind was not cleared")
end

------------------------------------------------------- search and history
attempt("search for a setting", function()
	OVX.openOverlay("search")
	local function findTextBox(root)
		if not root then
			return nil
		end
		for _, child in ipairs(root:GetChildren()) do
			if child.ClassName == "TextBox" then
				return child
			end
			local found = findTextBox(child)
			if found then
				return found
			end
		end
		return nil
	end
	local query = findTextBox(overlay)
	check(query ~= nil, "the search box was not created")
	if query then
		query.Text = "scale"
		query.Text = ""
	end
	OVX.closeOverlay()
end)

attempt("favourite a setting", function()
	OVX.toggleFavourite("ovx_ui_scale")
end)
check(#OVX.data.favourites == 1, "the favourite was not stored")

attempt("undo the change", function()
	OVX.undo()
end)
attempt("redo the change", function()
	OVX.redo()
end)

attempt("list the keybind conflicts", function()
	local conflicts = OVX.bindingConflicts()
	check(type(conflicts) == "table", "the conflicts are not a table")
end)

--------------------------------------------------------------- profiles
attempt("list the profiles", function()
	local names = OVX.profiles()
	check(table.find(names, "e2e") ~= nil, "the saved profile is not listed")
end)

attempt("rename the profile", function()
	OVX.renameProfile("e2e", "e2e-2")
end)
check(mock.files["inactivity/configs/e2e-2.cfg"] ~= nil, "the renamed profile was not written")

attempt("delete the profile", function()
	OVX.requestDelete("e2e-2")
	OVX.closeConfirm()
	OVX.deleteProfile("e2e-2")
end)
check(mock.files["inactivity/configs/e2e-2.cfg"] == nil, "the profile was not deleted")

if #mock.warnings > 0 then
	failures = failures + 1
	for _, warning in ipairs(mock.warnings) do
		print("  \x1b[31mFAIL\x1b[0m " .. warning)
	end
end

------------------------------------------------------------- the unload
step("unload everything")

-- the menu has to offer the unload
local unloadEntries = 0
for _, entry in ipairs(OVX.elements) do
	if entry.name == "unload everything" then
		unloadEntries = unloadEntries + 1
	end
end
check(unloadEntries >= 1, "the menu has no unload entry")

-- the command palette has to offer it as well
local hasUnloadCommand = false
for _, command in ipairs(OVX.commands or {}) do
	if command.title == "unload everything" then
		hasUnloadCommand = true
	end
end
check(hasUnloadCommand, "the command palette has no unload entry")

-- the unload has to be reachable from the public handle as well
check(getgenv().OverTonight == OVX, "the script does not publish its handle")

------------------------------------------------------------- the loader
-- The snippet the user pastes into the executor has to work as well: it
-- downloads the script over http and runs it.
local second = nil
attempt("run the loader", function()
	-- the loader downloads the script, the script downloads the library
	mock.httpResponses["https://raw.githubusercontent.com/vornecc-pixel/Testing/arena/d1ab5f7d-testing/overtonight.lua"] =
		GENERATED_SOURCE
	mock.httpResponses["https://raw.githubusercontent.com/vornecc-pixel/Testing/arena/d1ab5f7d-testing/library.lua"] =
		LIBRARY_SOURCE
	mock.httpResponses["https://raw.githubusercontent.com/i77lhm/vaderpaste/refs/heads/main/library.lua"] =
		LIBRARY_SOURCE
	mock.httpFallback = nil

	local chunk = assert(load(LOADER_SOURCE, "loader"))
	local loaded = chunk()
	check(type(loaded) == "table", "the loader did not return the script")
	check(loaded ~= nil and loaded.ovx ~= nil, "the loader did not start the OVX layer")
	check(loaded ~= nil and loaded.window ~= nil, "the loader did not create a window")
	second = loaded

	-- the library must be reachable as well, the script downloads it too
	mock.httpFallback = function()
		return LIBRARY_SOURCE
	end
end)

-- the second run has to take the first one with it
check(OVX.unloaded == true, "the first run was not unloaded by the second one")
check(getgenv().OverTonight == second.ovx, "the handle does not point at the running script")

if second then
	local secondOVX = second.ovx
	local secondLibrary = second.library

	attempt("open the preview of the second run", function()
		secondOVX.preview.open()
	end)
	attempt("show the status bar of the second run", function()
		secondOVX.setStatusBarVisible(true)
	end)

	-- the unload asks first
	attempt("ask for the unload", function()
		local asked = secondOVX.unloadWithConfirmation()
		check(asked == true, "the unload did not ask for a confirmation")
		check(secondOVX.unloaded ~= true, "the script was unloaded without a confirmation")
	end)

	local dialog = secondLibrary.gui:FindFirstChild("OVXConfirm")
	check(dialog ~= nil, "the confirmation dialog did not open")

	if dialog then
		local confirmButton = nil
		for _, child in ipairs(dialog:GetDescendants()) do
			if child.ClassName == "TextButton" and child.Text == "confirm" then
				confirmButton = child
			end
		end
		check(confirmButton ~= nil, "the confirmation dialog has no confirm button")

		if confirmButton then
			attempt("confirm the unload", function()
				confirmButton.MouseButton1Click:Fire()
			end)
		end
	end

	check(secondOVX.unloaded == true, "the script was not unloaded")
	check(#secondOVX.connections == 0, "the connections were not released")
	check(#secondOVX.instances == 0, "the instance list was not cleared")
	check(getgenv().OverTonight == nil, "the handle was not released")

	-- nothing of the script may be left in the game
	local leftovers = 0
	for _, instance in ipairs(mock.liveInstances()) do
		local name = instance.Name or ""
		if name:find("OVX") or name:find("OverTonight") then
			leftovers = leftovers + 1
		end
	end
	check(leftovers == 0, leftovers .. " OVX instances are still alive")

	-- and the script has to run again afterwards
	attempt("run the script a third time", function()
		mock.httpFallback = function()
			return LIBRARY_SOURCE
		end

		local chunk = assert(load(GENERATED_SOURCE, "overtonight"))
		local third = chunk()
		check(type(third) == "table", "the script did not start again")
		check(third ~= nil and third.ovx ~= nil, "the OVX layer did not start again")
		check(third ~= nil and third.ovx.unloaded ~= true, "the script started in the unloaded state")

		if third and third.ovx then
			third.ovx.unload()
		end
	end)
end

------------------------------------------------------------------- report
print("")
if failures == 0 then
	print(string.format("\x1b[32m✓ %d checks passed\x1b[0m", checks))
else
	print(string.format("\x1b[31m✗ %d of %d checks failed\x1b[0m", failures, checks))
end

return failures
