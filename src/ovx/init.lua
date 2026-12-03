--[[
	OVX — the enhancement layer for the vaderpaste based menu.

	Loads every module in order and wires the command palette, the search
	overlay and the quick actions together.
]]

local UserInputService = game:GetService("UserInputService")

return function(ctx)
	local library = ctx.library
	local flags = ctx.flags
	local OVX = ctx.ovx

	------------------------------------------------------------------ modules
	-- The order matters: `core` has to run first so the library
	-- constructors are wrapped before any control is created.
	local MODULES = {
		"core",
		"ui",
		"gameplay_menu",
		"gameplay",
		"tools",
		"nav",
		"statusbar",
		"configmgr",
		"keybinds",
		"motion",
		"preview3d",
	}

	for _, name in ipairs(MODULES) do
		local module = ctx.modules[name]
		if module then
			local ok, err = pcall(module, ctx)
			if not ok then
				warn("[OVX] failed to load module '" .. name .. "': " .. tostring(err))
			end
		end
	end

	------------------------------------------------------------- quick actions
	OVX.actions = {}

	function OVX.addAction(title, hint, action)
		table.insert(OVX.actions, { title = title, hint = hint, action = action })
	end

	OVX.addAction("reset all settings", "restore defaults", function()
		OVX.restoreDefaults()
	end)

	OVX.addAction("save profile", "write the current config", function()
		OVX.saveProfile()
	end)

	OVX.addAction("load profile", "read a saved config", function()
		OVX.loadProfile()
	end)

	OVX.addAction("open command palette", "ctrl + k", function()
		OVX.openOverlay("palette")
	end)

	OVX.addAction("search settings", "ctrl + f", function()
		OVX.openOverlay("search")
	end)

	OVX.addAction("toggle sidebar", "ctrl + b", function()
		OVX.toggleSidebar()
	end)

	OVX.addAction("toggle menu", "show or hide the window", function()
		OVX.toggleMenu()
	end)

	OVX.addAction("toggle status bar", "fps, ping, place and user", function()
		OVX.toggleStatusBar()
	end)

	OVX.addAction("toggle hud", "fps and session timer", function()
		OVX.setHudVisible(not OVX.hudVisible)
	end)

	OVX.addAction("undo", "ctrl + z", function()
		OVX.undo()
	end)

	OVX.addAction("redo", "ctrl + shift + z", function()
		OVX.redo()
	end)

	OVX.addAction("open character preview", "separate window", function()
		if OVX.preview then
			OVX.preview.open()
		end
	end)

	OVX.addAction("close character preview", "separate window", function()
		if OVX.preview then
			OVX.preview.close()
		end
	end)

	OVX.addAction("unload everything", "remove the script from the game", function()
		OVX.unloadWithConfirmation()
	end)

	OVX.addAction("reset 3d camera", "character preview", function()
		if OVX.preview then
			OVX.preview.resetCamera()
		end
	end)

	OVX.addAction("refresh character preview", "rebuild the model", function()
		if OVX.preview then
			OVX.preview.refresh()
		end
	end)

	----------------------------------------------------------------- commands
	OVX.commands = {}

	for _, action in ipairs(OVX.actions) do
		table.insert(OVX.commands, {
			title = action.title,
			hint = action.hint or "action",
			action = action.action,
		})
	end

	OVX.on("tab:added", function(tab)
		table.insert(OVX.commands, {
			title = "open tab: " .. tab.name,
			hint = "navigation",
			action = function()
				OVX.openTab(tab)
			end,
		})
	end)

	------------------------------------------------------------------- finish
	OVX.applyPreferences()

	OVX.on("tab:opened", function(tab)
		OVX.currentTab = tab
	end)

	-- restore the last tab the user was on
	task.defer(function()
		for _, tab in ipairs(OVX.tabs) do
			if tab.name == OVX.settings.last_tab then
				OVX.openTab(tab)
				return
			end
		end
		-- the tab that was open last does not exist any more
		if OVX.tabs[1] then
			OVX.openTab(OVX.tabs[1])
		end
	end)

	OVX.notify("info", "OverTonight", "private build loaded — ctrl+k for the command palette")

	return OVX
end
