--[[
OVX gameplay menu — multi-tab layout helper.

The 283 gameplay rows are split cleanly across the four dedicated gameplay
tabs (Combat, ESP, World Visuals, Misc/Exploits), alongside Settings as the
fifth tab. Both the left and right columns of every tab stay visible at all
times so neither side of the window is ever left blank.

This module decorates each gameplay section header with the accent mark,
applies compact row density, and ensures search/palette focus switches
straight to the tab that owns a focused setting.
]]

return function(ctx)
	local OVX = ctx.ovx

	local ACCENT = OVX.colors.accent
	local TEXT = OVX.colors.text

	------------------------------------------------------------------ state
	local order = {}
	local groups = {}
	local groupByFlag = {}
	local activeId = nil
	local mounted = false

	--------------------------------------------------------------- helpers
	local function sectionRoot(cfg)
		local body = cfg and cfg.body
		local inline = body and body.Parent
		local outer = inline and inline.Parent
		return outer, inline
	end

	local function listLayoutOf(holder)
		if not holder then
			return nil
		end
		for _, child in ipairs(holder:GetChildren()) do
			if child:IsA("UIListLayout") then
				return child
			end
		end
		return nil
	end

	local function decorateHeader(group)
		local cfg = group.section
		local header = cfg and cfg.instance
		if not header then
			return
		end

		header.TextColor3 = TEXT
		header.TextSize = 11

		local inline = header.Parent
		if not inline then
			return
		end

		header.Position = UDim2.new(0, 22, 0, 0)

		local mark = OVX.make("Frame", {
			BackgroundColor3 = ACCENT,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(8, 8),
			Position = UDim2.fromOffset(6, -3),
			Rotation = 45,
			ZIndex = 5,
			Parent = inline,
		})

		group.mark = mark
	end

	local function applyDensity()
		local dense = OVX.settings.compact and true or false
		for _, group in pairs(groups) do
			local holder = group.section and group.section.holder
			local layout = listLayoutOf(holder)
			if layout then
				layout.Padding = UDim.new(0, dense and 1 or 2)
			end
			if holder then
				holder.Position = UDim2.new(0, 12, 0, dense and 6 or 9)
			end
		end
	end

	local function ensureAllSectionsVisible()
		for _, group in pairs(groups) do
			local outer = sectionRoot(group.section)
			if outer then
				outer.Visible = true
			end
		end
	end

	local function selectGroup(id)
		local group = groups[id]
		if not group then
			return false
		end
		activeId = id
		ensureAllSectionsVisible()
		if group.tab and type(OVX.openTab) == "function" then
			OVX.openTab(group.tab)
		end
		OVX.settings.gameplay_group = activeId
		OVX.save()
		OVX.emit("gameplay:group", activeId)
		return true
	end

	----------------------------------------------------------------- mount
	function OVX.mountGameplayMenu(tabs, list)
		if mounted then
			return false
		end
		if not list then
			return false
		end

		mounted = true

		for _, group in ipairs(list) do
			groups[group.id] = group
			order[#order + 1] = group.id
			for _, flag in ipairs(group.flags or {}) do
				groupByFlag[flag] = group.id
			end
			decorateHeader(group)
		end

		ensureAllSectionsVisible()
		activeId = order[1]

		applyDensity()

		OVX.on("compact:changed", function()
			applyDensity()
		end)

		local originalFocus = OVX.focus
		OVX.focus = function(entry, flash)
			local groupId = groupByFlag[entry and entry.flag or ""]
			if groupId and groups[groupId] and groups[groupId].tab then
				activeId = groupId
				OVX.openTab(groups[groupId].tab)
			end
			return originalFocus(entry, flash)
		end

		OVX.gameplayMenu = {
			groups = groups,
			order = order,
			tabs = tabs,
			select = selectGroup,
			active = function()
				return activeId
			end,
		}

		return true
	end

	return {
		select = selectGroup,
		active = function()
			return activeId
		end,
	}
end
