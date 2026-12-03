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
check(library.main_frame ~= nil and library.main_frame[1] ~= nil, "the window frame is missing")

local tabNames = {}
for _, tab in ipairs(OVX.tabs) do
	tabNames[tab.name] = true
end
for _, name in ipairs({ "combat", "visuals", "misc", "preview", "config" }) do
	check(tabNames[name] == true, "the " .. name .. " tab is missing")
end

step("tabs: " .. tostring(#OVX.tabs) .. ", elements: " .. tostring(#OVX.elements))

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

attempt("mount the preview", function()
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

------------------------------------------------------------- the loader
-- The snippet the user pastes into the executor has to work as well: it
-- downloads the script over http and runs it.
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

	-- the library must be reachable as well, the script downloads it too
	mock.httpFallback = function()
		return LIBRARY_SOURCE
	end
end)

------------------------------------------------------------------- report
print("")
if failures == 0 then
	print(string.format("\x1b[32m✓ %d checks passed\x1b[0m", checks))
else
	print(string.format("\x1b[31m✗ %d of %d checks failed\x1b[0m", failures, checks))
end

return failures
