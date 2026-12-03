--[[
	OverTonight - Private — loader

	Paste this whole block into your executor. It downloads the script from
	GitHub and runs it.

	The loader is deliberately defensive: executors expose the http request
	under different names and some of them disable game:HttpGet, so every
	known way of downloading the file is tried in turn.

	The script itself is a single file with the logo and the OVX modules
	baked in, so this is the only download that is needed.
]]

local URL = "https://raw.githubusercontent.com/vornecc-pixel/Testing/arena/d1ab5f7d-testing/overtonight.lua"

local function fetch(url)
	local candidates = {
		request,
		http_request,
		syn and syn.request,
		fluxus and fluxus.request,
	}

	for _, fn in ipairs(candidates) do
		if type(fn) == "function" then
			local ok, res = pcall(fn, {
				Url = url,
				Method = "GET",
			})
			if ok then
				if type(res) == "string" and #res > 0 then
					return res
				end
				if type(res) == "table" then
					local status = res.StatusCode or res.status_code
					if not status or status == 200 then
						local body = res.Body or res.body
						if type(body) == "string" and #body > 0 then
							return body
						end
					end
				end
			end
		end
	end

	-- Roblox's own http, works on most executors
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(body) == "string" and #body > 0 then
		return body
	end

	return nil
end

local body = fetch(URL)
if not body then
	warn("[OverTonight] could not download the script")
	return
end

local loader = loadstring or load
if not loader then
	warn("[OverTonight] this executor has no loadstring")
	return
end

local chunk, err = loader(body, "overtonight")
if not chunk then
	warn("[OverTonight] the script did not compile: " .. tostring(err))
	return
end

local ok, result = pcall(chunk)
if not ok then
	warn("[OverTonight] the script failed: " .. tostring(result))
	return
end

print("[OverTonight] loaded")
return result
