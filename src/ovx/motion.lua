--[[
	OVX motion and layout — UI scaling, reduced motion and a compact layout.

	Reduced motion shortens every tween to a single frame. UI scale re-parents
	the window into a scaled wrapper so the whole menu grows (or shrinks)
	without touching the library's own layout code. Compact mode tightens the
	spacing between settings.
]]

local RunService = game:GetService("RunService")

return function(ctx)
	local library = ctx.library
	local window = ctx.window
	local OVX = ctx.ovx

	local wrapper
	local uiScale
	local baseSize
	local compactApplied = false

	local function windowFrame()
		-- the library publishes the frame of the window, `library.main_frame`
		-- holds the player list first
		if window and window.frame then
			return window.frame
		end
		if library.main_frame then
			return library.main_frame[#library.main_frame]
		end
		return nil
	end

	------------------------------------------------------------------ scaling
	function OVX.setUiScale(scale)
		scale = OVX.clamp(scale, 0.75, 1.35)
		OVX.settings.ui_scale = scale

		local frame = windowFrame()
		if not frame then
			return
		end

		if not wrapper then
			baseSize = frame.Size

			wrapper = OVX.make("Frame", {
				Name = "OVXScaleWrapper",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = baseSize,
				Position = UDim2.new(0.5, -baseSize.X.Offset / 2, 0.5, -baseSize.Y.Offset / 2),
				ZIndex = 1,
				Parent = library.gui,
			})

			uiScale = OVX.make("UIScale", {
				Scale = 1,
				Parent = wrapper,
			})

			frame.Parent = wrapper
			frame.Position = UDim2.fromOffset(0, 0)
		end

		local scaled = UDim2.fromOffset(baseSize.X.Offset * scale, baseSize.Y.Offset * scale)
		wrapper.Size = scaled
		wrapper.Position = UDim2.new(0.5, -scaled.X.Offset / 2, 0.5, -scaled.Y.Offset / 2)
		uiScale.Scale = scale

		OVX.save()
		OVX.emit("scale:changed", scale)
	end

	----------------------------------------------------------- compact layout
	local function layoutPadding()
		for _, section in ipairs(OVX.sections) do
			local holder = section.cfg and section.cfg.holder
			if holder then
				for _, child in ipairs(holder:GetChildren()) do
					if child:IsA("UIListLayout") then
						child.Padding = UDim.new(0, compactApplied and 1 or 3)
					end
				end
			end
		end
	end

	function OVX.setCompact(compact)
		OVX.settings.compact = compact and true or false
		compactApplied = OVX.settings.compact
		layoutPadding()
		OVX.save()
		OVX.emit("compact:changed", compactApplied)
	end

	--------------------------------------------------------- reduced motion
	function OVX.setReducedMotion(reduced)
		OVX.settings.reduced_motion = reduced and true or false

		-- The vaderpaste library creates its own tweens; the patched library
		-- honours this flag so those animations are shortened as well.
		library.reduced_motion = OVX.settings.reduced_motion

		OVX.save()
		OVX.emit("motion:changed", OVX.settings.reduced_motion)
		if OVX.settings.reduced_motion then
			OVX.notify("info", "reduced motion", "animations shortened to a single frame")
		end
	end

	------------------------------------------------------------------ apply
	function OVX.applyPreferences()
		OVX.setReducedMotion(OVX.settings.reduced_motion)
		OVX.setCompact(OVX.settings.compact)
		OVX.setUiScale(OVX.settings.ui_scale)
		OVX.setCursorEnabled(OVX.settings.custom_cursor)
	end

	OVX.on("element:added", function()
		if compactApplied then
			OVX.setCompact(true)
		end
	end)

	return OVX
end
