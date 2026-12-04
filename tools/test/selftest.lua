--[[
	tools/test/selftest.lua — headless exercise of the OVX layer.

	The mock library and the mock engine are loaded first, then the real OVX
	modules are booted and every interactive part of the interface is driven
	by hand: toggles, sliders, dropdowns, the command palette, the context
	menu, the confirmation dialog, the profile manager, the keybind editor,
	the sidebar and the 3D preview.

	Any error that the real script would hit shows up here as a failure.
]]

local mock = mockRoblox
local makeLibrary = makeMockLibrary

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

-- Run a function and report the error instead of aborting the whole run.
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
local library = makeLibrary()
local flags = library.flags

local window = library:window({
	name = "OverTonight - Private",
	size = UDim2.fromOffset(500, 650),
})

local ctx = {
	library = library,
	window = window,
	flags = flags,
	logo = "data:image/png;base64,QUFB",
	title = "OverTonight - Private",
	ovx = {},
	modules = {},
}

for _, entry in ipairs(OVX_MODULES) do
	local chunk = assert(load(entry[2], entry[1]))
	ctx.modules[entry[1]] = chunk()
end

print("\x1b[1mOVX self test\x1b[0m")

for _, name in ipairs({ "core", "ui", "tools", "nav", "statusbar", "configmgr", "keybinds", "motion", "preview3d" }) do
	assert(ctx.modules[name], "missing module " .. name)
end

-- init loads every module and wires them together
attempt("init", function()
	ctx.modules.init(ctx)
end)

local OVX = ctx.ovx
check(type(OVX) == "table", "OVX table missing")
check(type(OVX.notify) == "function", "OVX.notify missing")
check(type(OVX.openOverlay) == "function", "OVX.openOverlay missing")
check(type(OVX.openTab) == "function", "OVX.openTab missing")
check(type(OVX.confirm) == "function", "OVX.confirm missing")
check(type(OVX.openMenu) == "function", "OVX.openMenu missing")

if #mock.warnings > 0 then
	failures = failures + 1
	for _, warning in ipairs(mock.warnings) do
		print("  \x1b[31mFAIL\x1b[0m " .. warning)
	end
end

check(#OVX.elements == 0, "no elements should exist yet")

------------------------------------------------------------------- the menu
local combat = window:tab({ name = "combat" })
local visuals = window:tab({ name = "visuals" })
local misc = window:tab({ name = "misc" })
local config = window:tab({ name = "config" })

check(#OVX.tabs == 4, "expected 4 tabs, got " .. tostring(#OVX.tabs))

combat.open_tab()

local theming = config:section({ name = "theming", side = "left" })
local accent = theming:colorpicker({
	flag = "theme_accent",
	color = Color3.fromRGB(139, 92, 246),
	alpha = 1,
	tooltip = "Accent colour.",
	callback = function(color)
		library:update_theme("accent", color)
	end,
})

local scale = theming:slider({
	name = "ui scale",
	flag = "ovx_ui_scale",
	default = 100,
	min = 75,
	max = 135,
	callback = function(value)
		OVX.setUiScale(value / 100)
	end,
})

local motion = theming:toggle({
	name = "reduced motion",
	flag = "ovx_reduced_motion",
	default = false,
	tooltip = "Shortens animations.",
	callback = function(value)
		OVX.setReducedMotion(value)
	end,
})

local compact = theming:toggle({
	name = "compact layout",
	flag = "ovx_compact",
	default = false,
	callback = function(value)
		OVX.setCompact(value)
	end,
})

local sidebar = config:section({ name = "interface", side = "left" })
local sidebarToggle = sidebar:toggle({
	name = "sidebar navigation",
	flag = "ovx_sidebar",
	default = false,
	callback = function(value)
		OVX.setSidebar(value)
	end,
})

local hudToggle = sidebar:toggle({
	name = "performance hud",
	flag = "ovx_hud",
	default = false,
	callback = function(value)
		OVX.setHudVisible(value)
	end,
})

local sideButton = sidebar:dropdown({
	name = "mouse button 4",
	flag = "ovx_side_button_4",
	items = { "previous tab", "next tab", "command palette", "disabled" },
	default = "previous tab",
	callback = function(value)
		OVX.settings.side_button_4 = value
	end,
})

local actions = config:section({ name = "quick actions", side = "right" })
actions:button({
	name = "command palette",
	callback = function()
		OVX.openOverlay("palette")
	end,
})
actions:button({
	name = "undo",
	callback = function()
		OVX.undo()
	end,
})
actions:button({
	name = "redo",
	callback = function()
		OVX.redo()
	end,
})
actions:button({
	name = "restore defaults",
	callback = function()
		OVX.restoreDefaults()
	end,
})

local profiles = config:section({ name = "profiles", side = "right" })
local profileName = profiles:textbox({
	name = "profile name",
	flag = "ovx_profile_name",
	placeholder = "profile name",
})
profiles:button({
	name = "create / save",
	callback = function()
		OVX.saveProfile(flags["ovx_profile_name"])
	end,
})
profiles:button({
	name = "delete current",
	callback = function()
		OVX.requestDelete(OVX.configState.current)
	end,
})
OVX.mountConfigManager(profiles)

local binds = combat:section({ name = "keybinds", side = "left" })
local toggleBind = binds:keybind({
	name = "toggle bind",
	flag = "ovx_test_bind",
	mode = "toggle",
	callback = function(active)
		OVX.setHudStatus("bind " .. tostring(active))
	end,
})
-- the same binding the real menu uses, it has to show and hide the window
local menuBind = binds:keybind({
	name = "toggle menu",
	flag = "ovx_bind_menu",
	keybind_name = "Toggle menu",
	mode = "toggle",
	default = Enum.KeyCode.Insert,
	callback = function(active)
		OVX.setMenuVisible(active and true or false)
	end,
})
OVX.mountKeybindEditor(binds)

local favourites = visuals:section({ name = "favourites", side = "left" })
OVX.mountDynamicList(favourites, OVX.favouriteEntries, "no favourites yet")

local recent = misc:section({ name = "recently used", side = "left" })
OVX.mountDynamicList(recent, OVX.recentEntries, "nothing used yet")

check(#OVX.elements > 0, "no elements registered")
check(OVX.elementByFlag["ovx_ui_scale"] ~= nil, "slider was not registered")
check(OVX.elementByFlag["theme_accent"] ~= nil, "colorpicker was not registered")

step("elements registered: " .. tostring(#OVX.elements))

------------------------------------------------------- element behaviour
attempt("toggle the sidebar", function()
	sidebarToggle.set(true)
end)
check(OVX.settings.sidebar == true, "sidebar did not turn on")
check(OVX.settings.sidebar == true and library.main_frame[1] ~= nil, "window frame missing")

attempt("collapse the sidebar", function()
	OVX.collapseSidebar(true)
end)
check(OVX.settings.sidebar_collapsed == true, "sidebar did not collapse")
attempt("expand the sidebar", function()
	OVX.collapseSidebar(false)
end)

attempt("toggle reduced motion", function()
	motion.set(true)
end)
check(OVX.settings.reduced_motion == true, "reduced motion did not turn on")
check(library.reduced_motion == true, "the library was not told about reduced motion")
attempt("toggle reduced motion off", function()
	motion.set(false)
end)

attempt("toggle compact layout", function()
	compact.set(true)
end)
check(OVX.settings.compact == true, "compact layout did not turn on")

attempt("move the ui scale", function()
	scale.set(120)
end)
check(OVX.settings.ui_scale == 1.2, "ui scale was not applied")

attempt("change the accent", function()
	accent.set(Color3.fromRGB(10, 20, 30), 1)
end)

attempt("pick a dropdown value", function()
	sideButton.set("command palette")
end)
check(OVX.settings.side_button_4 == "command palette", "dropdown value was not stored")

attempt("toggle the hud", function()
	hudToggle.set(true)
end)
check(OVX.hudVisible == true, "hud did not turn on")
attempt("hide the hud", function()
	hudToggle.set(false)
end)

-------------------------------------------------------------- status bar
local bar = library.gui:FindFirstChild("OVXStatusBar")
check(bar ~= nil, "the status bar was not created")
check(bar ~= nil and bar.Visible == true, "the status bar is not visible")

if bar then
	local logo = bar:FindFirstChild("Logo")
	local title = bar:FindFirstChild("Title")
	local stats = bar:FindFirstChild("Stats")
	local toggle = bar:FindFirstChild("MenuToggle")

	check(logo ~= nil, "the status bar has no logo")
	check(logo ~= nil and logo.Image ~= nil and logo.Image ~= "", "the logo has no image")
	check(title ~= nil and title.Text == "OverTonight - Private", "the status bar has no title")
	check(stats ~= nil, "the status bar has no stats")

	if stats then
		check(stats.Text:find("fps") ~= nil, "the status bar does not show the fps")
		check(stats.Text:find("ping") ~= nil, "the status bar does not show the ping")
		check(stats.Text:find("123456789") ~= nil, "the status bar does not show the place id")
		check(stats.Text:find("Tester") ~= nil, "the status bar does not show the user name")
	end

	check(toggle ~= nil, "the status bar has no menu button")

	-- the title and the stats must not sit on top of each other
	if title and stats then
		check(title.Position.Y.Offset + title.Size.Y.Offset <= stats.Position.Y.Offset,
			"the status bar title overlaps the stats")
		check(title.Position.X.Offset == stats.Position.X.Offset,
			"the status bar title is not aligned with the stats")
	end

	-- the labels have to end before the menu button starts
	if title and toggle then
		check(-title.Size.X.Offset > -toggle.Position.X.Offset,
			"the status bar labels overlap the menu button")
	end

	-- the chip is only as big as its content, like the watermark of the
	-- library it replaces
	check(bar.Size.X.Offset >= 220, "the status bar is too narrow for its text")
	check(bar.Size.X.Offset <= 380, "the status bar is too wide: " .. tostring(bar.Size.X.Offset))
	check(bar.Size.Y.Offset <= 42, "the status bar is too tall: " .. tostring(bar.Size.Y.Offset))

	-- the accent line sits on top of the chip, like the library does it
	local accent = bar:FindFirstChild("Accent")
	check(accent ~= nil, "the status bar has no accent line")
	if accent then
		check(accent.Size.Y.Offset <= 2, "the accent line of the status bar is too thick")
		check(accent.Position.Y.Offset == 0, "the accent line is not on top of the chip")
	end
end

-- the floating watermark of the library is replaced by the status bar
check(window.watermark_holder == nil or window.watermark_holder.Visible == false,
	"the old watermark is still visible")

-------------------------------------------------------------- menu toggle
check(OVX.menuIsVisible() == true, "the menu should start visible")

attempt("hide the menu", function()
	OVX.setMenuVisible(false)
end)
check(OVX.menuIsVisible() == false, "the menu did not hide")
check(window.frame ~= nil and window.frame.Visible == false, "the window is still visible")

attempt("toggle the menu", function()
	OVX.toggleMenu()
end)
check(OVX.menuIsVisible() == true, "the menu did not come back")
check(window.frame ~= nil and window.frame.Visible == true, "the window did not come back")

attempt("toggle the menu again", function()
	OVX.toggleMenu()
end)
check(OVX.menuIsVisible() == false, "the menu did not hide again")
OVX.setMenuVisible(true)

-- the keybind of the menu has to change the window as well
local menuBind = OVX.elementByFlag["ovx_bind_menu"]
check(menuBind ~= nil, "the menu keybind was not registered")

if menuBind then
	local cfg = menuBind.cfg
	attempt("press the menu keybind", function()
		cfg.set(true)
	end)
	check(window.frame ~= nil and window.frame.Visible == true, "the keybind did not show the window")
	attempt("press the menu keybind again", function()
		cfg.set(false)
	end)
	check(window.frame ~= nil and window.frame.Visible == false, "the keybind did not hide the window")
	OVX.setMenuVisible(true)
end

------------------------------------------------------------ the preview
check(type(OVX.preview) == "table", "the preview module is missing")
check(type(OVX.preview.open) == "function", "the preview cannot be opened")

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

for _, tab in ipairs(OVX.tabs) do
	check(tab.name ~= "preview", "the preview is still a tab of the main menu")
end

attempt("close the preview", function()
	OVX.preview.close()
end)
check(OVX.preview.isOpen() == false, "the preview window did not close")

-------------------------------------------------------------- undo / redo
attempt("undo a change", function()
	OVX.undo()
end)
attempt("redo a change", function()
	OVX.redo()
end)

------------------------------------------------------------ command palette
attempt("open the palette", function()
	OVX.openOverlay("palette")
end)

local overlay = library.gui:FindFirstChild("OVXOverlay")
check(overlay ~= nil, "the overlay was not created")
if overlay then
	check(overlay.Visible == true, "the overlay is not visible")

	local query = overlay:FindFirstChild("OVXOverlayBox")
	local function findQuery(root)
		for _, child in ipairs(root:GetChildren()) do
			if child.ClassName == "TextBox" then
				return child
			end
			local found = findQuery(child)
			if found then
				return found
			end
		end
		return nil
	end

	local box = overlay:GetChildren()[1]
	local search = box and findQuery(box)
	check(search ~= nil, "the search box was not created")

	if search then
		attempt("type in the search box", function()
			search.Text = "scale"
		end)
		attempt("type a nonsense query", function()
			search.Text = "zzzzz-not-a-setting"
		end)
		attempt("clear the search box", function()
			search.Text = ""
		end)
	end

	attempt("close the palette", function()
		OVX.closeOverlay()
	end)
end

attempt("open the search overlay", function()
	OVX.openOverlay("search")
end)
attempt("close the search overlay", function()
	OVX.closeOverlay()
end)

-------------------------------------------------------------- context menu
local sliderEntry = OVX.elementByFlag["ovx_ui_scale"]
attempt("open the context menu", function()
	OVX.openContextMenu(sliderEntry, Vector2.new(100, 100))
end)

attempt("favourite a setting", function()
	OVX.toggleFavourite("ovx_ui_scale")
end)
check(#OVX.data.favourites == 1, "the favourite was not stored")

attempt("pin a setting", function()
	OVX.togglePinned("ovx_ui_scale")
end)
check(#OVX.data.pinned == 1, "the pin was not stored")

------------------------------------------------------------ confirm dialog
attempt("ask for confirmation", function()
	OVX.confirm("delete?", "really?", function()
		print("  (confirmed)")
	end)
end)
OVX.closeConfirm()

------------------------------------------------------------- profile menu
attempt("build the profile menu", function()
	local menu = OVX.buildProfileMenu("demo")
	check(menu ~= nil and #menu.actions == 4, "the profile menu is incomplete")
	OVX.showProfileMenu("demo", Vector2.new(50, 50))
end)

attempt("rename without a name", function()
	OVX.requestRename("demo")
end)

------------------------------------------------------------ keybind editor
local keybindEntry = nil
for _, entry in ipairs(OVX.elements) do
	if entry.kind == "keybind" then
		keybindEntry = entry
		break
	end
end

if keybindEntry then
	attempt("capture a key", function()
		OVX.beginCapture(keybindEntry)
	end)
	attempt("clear a keybind", function()
		keybindEntry.restore({ key = "...", mode = "toggle" })
	end)
	check(keybindEntry.current.key == "...", "the keybind was not cleared")
else
	step("no keybind element in the menu, skipping the editor")
end

attempt("list the binding conflicts", function()
	local conflicts = OVX.bindingConflicts()
	check(type(conflicts) == "table", "conflicts are not a table")
end)

------------------------------------------------------------------ sections
local sections = OVX.sections
check(#sections > 0, "no sections registered")
attempt("collapse a section", function()
	local section = sections[1]
	OVX.toggleSection(section.cfg)
end)
attempt("expand a section", function()
	local section = sections[1]
	OVX.toggleSection(section.cfg)
end)

------------------------------------------------------------- notifications
attempt("send a notification", function()
	OVX.notify("success", "hello", "world")
end)
attempt("send a warning", function()
	OVX.notify("warning", "careful", "now")
end)

------------------------------------------------------------------ preview
attempt("spin the preview", function()
	OVX.preview.setSpin(false)
	OVX.preview.setSpin(true)
	OVX.preview.setPaused(false)
	OVX.preview.setAnimate(true)
	OVX.preview.setPlatform(true)
	OVX.preview.setDistance(9)
	OVX.preview.setHeight(1)
	OVX.preview.setPitch(-12)
	OVX.preview.setSpinSpeed(40)
end)
attempt("reset the preview camera", function()
	OVX.preview.resetCamera()
end)
attempt("switch the preview target", function()
	OVX.preview.setTarget("Tester")
end)
attempt("refresh the preview", function()
	OVX.preview.refresh()
end)

--------------------------------------------------------------- navigation
attempt("open every tab", function()
	for _, tab in ipairs(OVX.tabs) do
		OVX.openTab(tab)
		check(OVX.currentTab == tab, "the current tab was not updated")
	end
end)

attempt("cycle through the tabs", function()
	OVX.cycleTab(1)
	OVX.cycleTab(-1)
end)

attempt("toggle the sidebar from the keyboard", function()
	OVX.toggleSidebar()
	OVX.toggleSidebar()
end)

------------------------------------------------------ keyboard shortcuts
local function pressKey(keyCode, ctrl, shift)
	local keys = mock.services.UserInputService._keys
	keys[Enum.KeyCode.LeftControl] = ctrl == true
	keys[Enum.KeyCode.LeftShift] = shift == true
	mock.services.UserInputService.InputBegan:Fire({
		UserInputType = Enum.UserInputType.Keyboard,
		KeyCode = keyCode,
	})
	keys[Enum.KeyCode.LeftControl] = false
	keys[Enum.KeyCode.LeftShift] = false
end

attempt("press ctrl+k", function()
	pressKey(Enum.KeyCode.K, true, false)
end)
check(overlay ~= nil and overlay.Visible == true, "ctrl+k did not open the palette")

attempt("press escape", function()
	pressKey(Enum.KeyCode.Escape, false, false)
end)
check(overlay ~= nil and overlay.Visible == false, "escape did not close the palette")

attempt("press ctrl+f", function()
	pressKey(Enum.KeyCode.F, true, false)
end)
check(overlay ~= nil and overlay.Visible == true, "ctrl+f did not open the search")

attempt("press ctrl+z and ctrl+shift+z", function()
	pressKey(Enum.KeyCode.Z, true, false)
	pressKey(Enum.KeyCode.Z, true, true)
	pressKey(Enum.KeyCode.Y, true, false)
end)

attempt("press ctrl+b", function()
	pressKey(Enum.KeyCode.B, true, false)
end)

attempt("press ctrl+1", function()
	pressKey(Enum.KeyCode.One, true, false)
end)

------------------------------------------------------------- side buttons
attempt("use the mouse side buttons", function()
	mock.services.UserInputService.InputBegan:Fire({
		UserInputType = Enum.UserInputType.MouseButton4,
	})
	mock.services.UserInputService.InputBegan:Fire({
		UserInputType = Enum.UserInputType.MouseButton5,
	})
end)

------------------------------------------------------------- render loop
attempt("run a few frames", function()
	for _ = 1, 3 do
		mock.services.RunService.RenderStepped:Fire()
		mock.services.RunService.Heartbeat:Fire(0.016)
	end
end)

attempt("simulate the mouse wheel over the preview", function()
	mock.services.RunService.RenderStepped:Fire()
end)

------------------------------------------------------------ keybind editor
check(keybindEntry ~= nil, "the keybind element was not registered")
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
	check(keybindEntry.current.key ~= "Unbind", "the keybind uses an invalid key")
end

------------------------------------------------------------- gameplay
-- The gameplay tab is mounted from the module, so the test drives it the
-- same way the user would.
local gameplayTab = window:tab({ name = "gameplay" })
attempt("mount the gameplay tab", function()
	OVX.mountGameplay(gameplayTab)
end)

check(OVX.gameplay ~= nil, "the gameplay layer did not start")
check(type(OVX.gameplay.settings) == "table", "the gameplay settings are missing")

local gameplayEntries = {}
for _, entry in ipairs(OVX.elements) do
	if entry.flag and entry.flag:sub(1, 3) == "gp_" then
		gameplayEntries[entry.flag] = entry
	end
end

check(next(gameplayEntries) ~= nil, "no gameplay row was registered")
check(gameplayEntries["gp_silent_aim"] ~= nil, "the silent aim row is missing")
check(gameplayEntries["gp_hit_part"] ~= nil, "the hit part row is missing")
check(gameplayEntries["gp_no_recoil"] ~= nil, "the no recoil row is missing")
check(gameplayEntries["gp_esp"] ~= nil, "the player esp row is missing")
check(gameplayEntries["gp_freecam"] ~= nil, "the freecam row is missing")

local gameplayCount = 0
for _ in pairs(gameplayEntries) do
	gameplayCount = gameplayCount + 1
end
check(gameplayCount == 283, "expected 283 gameplay rows, registered " .. gameplayCount)
check(gameplayEntries["gp_aim_assist_bind"] ~= nil, "the aim assist keybind row is missing")
check(gameplayEntries["gp_remove_elements"] ~= nil, "the screen removals multi-dropdown row is missing")
check(gameplayEntries["gp_animation_id"] ~= nil, "the animation id textbox row is missing")
check(gameplayEntries["gp_reset_character"] ~= nil, "the reset character button row is missing")

-- the defaults of the menu have to reach the state of the layer
check(OVX.gameplay.settings.gp_silent_aim == false, "the silent aim is on by default")
check(OVX.gameplay.settings.gp_hit_part == "Head", "the hit part is wrong")
check(OVX.gameplay.settings.gp_hitchance == 100, "the hit chance is wrong")

attempt("switch the silent aim on", function()
	gameplayEntries["gp_silent_aim"].restore(true)
end)
check(OVX.gameplay.settings.gp_silent_aim == true, "the silent aim was not switched on")
check(flags["gp_silent_aim"] == true, "the silent aim was not written to the flags")

attempt("pick another hit part", function()
	gameplayEntries["gp_hit_part"].restore("UpperTorso")
end)
check(OVX.gameplay.settings.gp_hit_part == "UpperTorso", "the hit part was not stored")

attempt("change the hit chance", function()
	gameplayEntries["gp_hitchance"].restore(50)
end)
check(OVX.gameplay.settings.gp_hitchance == 50, "the hit chance was not stored")

attempt("switch the esp on", function()
	gameplayEntries["gp_esp"].restore(true)
end)
attempt("switch the chams on", function()
	gameplayEntries["gp_chams"].restore(true)
end)
attempt("switch the fly hack on", function()
	gameplayEntries["gp_fly"].restore(true)
end)
attempt("switch the freecam on", function()
	gameplayEntries["gp_freecam"].restore(true)
end)
attempt("switch the freecam off again", function()
	gameplayEntries["gp_freecam"].restore(false)
end)

attempt("run the gameplay layer", function()
	for _ = 1, 3 do
		mock.services.RunService.RenderStepped:Fire()
	end
end)

local overlay = nil
for _, instance in ipairs(mock.liveInstances()) do
	if instance.Name == "OVXGameplay" then
		overlay = instance
	end
end
check(overlay ~= nil, "the gameplay overlay was not created")

-- A second player is put into the world so the esp and the target list
-- have something to work with.
local enemy = Instance.new("Player")
enemy.Name = "Enemy"
enemy.DisplayName = "Enemy"
local enemyCharacter = Instance.new("Model")
enemyCharacter.Name = "Character"
local enemyRoot = Instance.new("Part")
enemyRoot.Name = "HumanoidRootPart"
enemyRoot.Position = Vector3.new(0, 0, 0)
enemyRoot.Parent = enemyCharacter
local enemyHead = Instance.new("Part")
enemyHead.Name = "Head"
enemyHead.Position = Vector3.new(0, 3, 0)
enemyHead.Parent = enemyCharacter
local enemyHumanoid = Instance.new("Humanoid")
enemyHumanoid.Parent = enemyCharacter
enemyCharacter.Parent = enemy
enemy.Character = enemyCharacter
table.insert(mock.services.Players._players, enemy)

attempt("run the gameplay layer with a target", function()
	for _ = 1, 3 do
		mock.services.RunService.RenderStepped:Fire()
	end
end)

check(
	OVX.gameplay.adapter.target ~= nil,
	"the silent aim did not find the player in front of the camera"
)
check(
	OVX.gameplay.lastError == nil,
	"the gameplay layer raised an error: " .. tostring(OVX.gameplay.lastError)
)

if overlay then
	local drawn = 0
	for _, child in ipairs(overlay:GetChildren()) do
		if child.Visible == true then
			drawn = drawn + 1
		end
	end
	check(drawn > 0, "the esp did not draw anything")
end

-- the target has to disappear when the feature is switched off
attempt("switch the silent aim off", function()
	gameplayEntries["gp_silent_aim"].restore(false)
end)
attempt("run the gameplay layer again", function()
	mock.services.RunService.RenderStepped:Fire()
end)
check(OVX.gameplay.adapter.target == nil, "the target survived the silent aim")

-- Every single row is switched on and driven to its extreme, so a broken
-- feature cannot hide behind a default that happens to work.
attempt("switch every gameplay row on", function()
	for _, entry in ipairs(OVX.elements) do
		if entry.flag and entry.flag:sub(1, 3) == "gp_" then
			if entry.kind == "toggle" then
				entry.restore(true)
			elseif entry.kind == "slider" then
				entry.restore(entry.cfg and entry.cfg.max or 0)
			elseif entry.kind == "dropdown" then
				local items = entry.cfg and entry.cfg.items or {}
				if type(items) == "table" and items[#items] then
					if entry.cfg and entry.cfg.multi then
						entry.restore({ items[1], items[#items] })
					else
						entry.restore(items[#items])
					end
				end
			elseif entry.kind == "textbox" then
				entry.restore("12345678")
			elseif entry.kind == "button" and entry.cfg and type(entry.cfg.callback) == "function" then
				entry.cfg.callback()
			end
		end
	end
end)

attempt("run every feature", function()
	for _ = 1, 5 do
		mock.services.RunService.RenderStepped:Fire()
	end
end)

check(
	OVX.gameplay.lastError == nil,
	"a gameplay feature raised an error: " .. tostring(OVX.gameplay.lastError)
)

-- and everything is switched off again
attempt("switch every gameplay row off", function()
	for _, entry in ipairs(OVX.elements) do
		if entry.flag and entry.flag:sub(1, 3) == "gp_" and entry.kind == "toggle" then
			entry.restore(false)
		end
	end
end)

attempt("run the layer with everything off", function()
	for _ = 1, 3 do
		mock.services.RunService.RenderStepped:Fire()
	end
end)

check(
	OVX.gameplay.lastError == nil,
	"a gameplay feature raised an error while it was switched off: "
		.. tostring(OVX.gameplay.lastError)
)

-- the gameplay rows have to be part of the profile as well
attempt("save a profile with the gameplay rows", function()
	OVX.saveProfile("gameplay")
end)
check(mock.files["inactivity/configs/gameplay.cfg"] ~= nil, "the profile was not written")
check(
	mock.files["inactivity/configs/gameplay.cfg"]:find("gp_silent_aim") ~= nil,
	"the gameplay rows are not part of the profile"
)

------------------------------------------------------------- quick tabs
-- The gameplay tab is organised with compact quick tabs: one button per
-- group and an "all" button that shows every group again.
local menu = OVX.gameplayMenu
check(menu ~= nil, "the quick tabs were not built")

if menu then
	local function groupVisible(id)
		local group = menu.groups[id]
		local body = group and group.section.body
		local outer = body and body.Parent and body.Parent.Parent
		return outer ~= nil and outer.Visible == true
	end

	local function visibleGroups()
		local count = 0
		for _, id in ipairs(menu.order) do
			if groupVisible(id) then
				count = count + 1
			end
		end
		return count
	end

	check(#menu.order == 8, "the quick tabs hold " .. #menu.order .. " groups, expected 8")
	check(menu.active() == "aim", "the first group is not open, found " .. tostring(menu.active()))
	check(visibleGroups() == 1, "one group has to be open, " .. visibleGroups() .. " are")

	attempt("open the esp group", function()
		menu.select("esp")
	end)
	check(menu.active() == "esp", "the esp group did not open")
	check(groupVisible("esp"), "the esp group is not visible")
	check(not groupVisible("aim"), "the aim group is still visible")
	check(visibleGroups() == 1, "only one group may be visible at a time")
	check(OVX.settings.gameplay_group == "esp", "the group was not remembered")

	attempt("open every group again", function()
		menu.select("all")
	end)
	check(menu.active() == "all", "the all button did not open")
	check(visibleGroups() == 8, "every group has to be visible, " .. visibleGroups() .. " are")

	-- the number keys switch between the groups
	attempt("open the gameplay tab", function()
		OVX.openTab(gameplayTab)
	end)
	attempt("press 3", function()
		pressKey(Enum.KeyCode.Three, false, false)
	end)
	check(
		menu.active() == "desync",
		"the third quick tab did not open, found " .. tostring(menu.active())
	)

	attempt("press 0", function()
		pressKey(Enum.KeyCode.Zero, false, false)
	end)
	check(menu.active() == "all", "the zero key did not open every group")

	-- a search result opens the group it belongs to
	attempt("focus a gameplay row", function()
		OVX.focus(gameplayEntries["gp_chams"])
	end)
	check(menu.active() == "esp", "focusing a row did not open its group")

	-- the combinations with ctrl belong to the menu, not to the quick tabs
	menu.select("all")
	attempt("press ctrl+2", function()
		pressKey(Enum.KeyCode.Two, true, false)
	end)
	check(menu.active() == "all", "ctrl+2 changed the quick tab")

	-- the strip carries one button per group and the all button
	local buttons = 0
	for _, child in ipairs(menu.strip:GetChildren()) do
		if child:IsA("TextButton") then
			buttons = buttons + 1
		end
	end
	check(buttons == 9, "the strip carries " .. buttons .. " buttons, expected 9")

	-- every group header carries its mark and its shortcut
	local missingMark = 0
	local missingBadge = 0
	for _, id in ipairs(menu.order) do
		local group = menu.groups[id]
		if not group.mark or not group.mark.Parent then
			missingMark = missingMark + 1
		end
		if not group.badge or not group.badge.Parent then
			missingBadge = missingBadge + 1
		end
	end
	check(missingMark == 0, missingMark .. " group headers are missing their mark")
	check(missingBadge == 0, missingBadge .. " group headers are missing their shortcut")
end

--------------------------------------------------------------- profiles
check(OVX.profiles() ~= nil, "the profile list is not a table")

attempt("save a profile", function()
	OVX.saveProfile("demo")
end)
check(OVX.configState.current == "demo", "the profile was not selected")
check(mock.files["inactivity/configs/demo.cfg"] ~= nil, "the profile was not written to disk")

attempt("list the profiles", function()
	local names = OVX.profiles()
	check(table.find(names, "demo") ~= nil, "the saved profile is not listed")
end)

attempt("rename the profile", function()
	OVX.renameProfile("demo", "demo-2")
end)
check(mock.files["inactivity/configs/demo.cfg"] == nil, "the old profile was not removed")
check(mock.files["inactivity/configs/demo-2.cfg"] ~= nil, "the renamed profile was not written")
check(OVX.configState.current == "demo-2", "the current profile was not updated")

attempt("load the profile", function()
	OVX.loadProfile("demo-2")
end)
check(OVX.configState.current == "demo-2", "the profile was not loaded")

attempt("request a delete", function()
	OVX.requestDelete("demo-2")
end)
OVX.closeConfirm()

attempt("delete the profile", function()
	OVX.deleteProfile("demo-2")
end)
check(mock.files["inactivity/configs/demo-2.cfg"] == nil, "the profile was not deleted")
check(OVX.configState.current == nil, "the deleted profile is still selected")

-- the profile list has to be mounted and empty again
local profileHolder = profiles.holder:FindFirstChild("OVXProfileHolder")
check(profileHolder ~= nil, "the profile list was not mounted")

------------------------------------------------------------ persistence
attempt("change a setting", function()
	OVX.settings.ui_scale = 1.25
	OVX.save()
end)
check(mock.files["inactivity/ovx.json"] ~= nil, "the settings were not written")

attempt("reload the settings", function()
	OVX.settings.ui_scale = 1
	OVX.load()
end)
check(OVX.settings.ui_scale == 1.25, "the settings were not restored")

attempt("store a favourite", function()
	OVX.data.favourites = {}
	OVX.toggleFavourite("ovx_compact")
	OVX.save()
end)
attempt("reload the favourites", function()
	OVX.data.favourites = {}
	OVX.load()
end)
check(#OVX.data.favourites == 1, "the favourites were not restored")
check(OVX.data.favourites[1] == "ovx_compact", "the wrong favourite was restored")

--------------------------------------------------------------- teardown
attempt("destroy the preview", function()
	OVX.preview.destroy()
end)

------------------------------------------------------------- the unload
step("unload everything")

local UserInputService = game:GetService("UserInputService")

-- the menu entry and the palette entry have to exist
local hasUnloadCommand = false
for _, command in ipairs(OVX.commands or {}) do
	if command.title == "unload everything" then
		hasUnloadCommand = true
	end
end
check(hasUnloadCommand, "the unload command is missing from the palette")

-- open everything that has to disappear again
attempt("open the preview", function()
	OVX.preview.open()
end)
attempt("show the status bar", function()
	OVX.setStatusBarVisible(true)
end)
attempt("show the hud", function()
	OVX.setHudVisible(true)
end)

-- remember what has to be gone afterwards
local trackedInstances = {}
for _, instance in ipairs(OVX.instances or {}) do
	trackedInstances[#trackedInstances + 1] = instance
end
local trackedConnections = {}
for _, connection in ipairs(OVX.connections or {}) do
	trackedConnections[#trackedConnections + 1] = connection
end
check(#trackedInstances > 0, "the script did not track a single instance")
check(#trackedConnections > 0, "the script did not track a single connection")

local libraryGui = library.gui

-- the unload asks first
attempt("ask for the unload", function()
	local asked = OVX.unloadWithConfirmation()
	check(asked == true, "the unload did not ask for a confirmation")
	check(OVX.unloaded ~= true, "the script was unloaded without a confirmation")
end)

local dialog = library.gui:FindFirstChild("OVXConfirm")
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

check(OVX.unloaded == true, "the script was not marked as unloaded")
check(#OVX.connections == 0, "the connections were not released")
check(#OVX.instances == 0, "the instance list was not cleared")
check(OVX.elements == nil or #OVX.elements == 0, "the element registry is still filled")
check(OVX.preview == nil, "the preview is still registered")

local survivors = 0
for _, instance in ipairs(trackedInstances) do
	if instance._destroyed ~= true then
		survivors = survivors + 1
	end
end
check(survivors == 0, survivors .. " tracked instances survived the unload")

local stillConnected = 0
for _, connection in ipairs(trackedConnections) do
	if connection.Connected then
		stillConnected = stillConnected + 1
	end
end
check(stillConnected == 0, stillConnected .. " connections survived the unload")

check(libraryGui._destroyed == true, "the menu of the library was not destroyed")

-- no OVX frame may be left anywhere in the game
local leftovers = 0
for _, instance in ipairs(mock.liveInstances()) do
	local name = instance.Name or ""
	if name:find("OVX") or name:find("OverTonight") then
		leftovers = leftovers + 1
	end
end
check(leftovers == 0, leftovers .. " OVX instances are still alive")

-- the mouse has to belong to the game again
check(UserInputService.MouseIconEnabled ~= false, "the mouse cursor was left hidden")
check(
	UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCurrentPosition,
	"the mouse was left locked in place"
)

-- a second unload does nothing
local secondUnload = OVX.unload()
check(secondUnload == false, "the script was unloaded twice")

------------------------------------------------------------------- report
print("")
if failures == 0 then
	print(string.format("\x1b[32m✓ %d checks passed\x1b[0m", checks))
else
	print(string.format("\x1b[31m✗ %d of %d checks failed\x1b[0m", failures, checks))
end

return failures
