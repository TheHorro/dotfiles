local M = {}

M.wallpaper = os.getenv("HOME") .. "/.config/hypr/wallpapers/Lake.jpg"

M.get_branch_name = function()
	local handle = io.popen("git -C " .. os.getenv("HOME") .. "/dotfiles" .. " branch --show-current 2>/dev/null")
	if handle then
		local branch = handle:read("*l")
		handle:close()
		return branch
	end
	return nil
end

M.uname = function()
	local utsname = require("posix.sys.utsname")

	local info, err, errno = utsname.uname()
	if not info then
		error(err .. " (" .. tostring(errno) .. ")")
	end

	local hostname = info.nodename
	return hostname
end

local restart_app = function(app)
	-- hl.exec_cmd("kill -9 $(pidof " .. app .. "); " .. app .. " &")
	hl.exec_cmd("pkill " .. app .. "; " .. app .. " &")
end

M.reload_config = function()
	restart_app("qs")
end

M.workspace_keys = { "code:10", "code:11", "code:12", "code:13", "code:14" }

-- Workspaces per monitor in blocks of 5: offset 0 -> 1-5, 10 -> 11-15, 20 -> 21-25 ...
--   * known monitors (from startup.lua) get their fixed block as soon as the config loads,
--     so they already open on the right workspace at boot
--   * any other monitor gets the next free block (20, 30, ...) when it is connected
M.layout = {} -- known monitors: { monitor = "desc:..." or "eDP-1", offset = 0, persistent = true }
M.assigned = {} -- connected monitor name -> { selector, offset, persistent }

local function matches(selector, mon)
	if selector:sub(1, 5) == "desc:" then
		return mon.description == selector:sub(6)
	end
	return mon.name == selector
end

local function apply(selector, offset, persistent)
	for i = 1, #M.workspace_keys do
		hl.workspace_rule({
			workspace = tostring(offset + i),
			monitor = selector,
			persistent = persistent,
			default = i == 1,
		})
	end
end

local function freeOffset()
	local used = {}
	for _, e in ipairs(M.layout) do
		used[e.offset] = true
	end
	for _, a in pairs(M.assigned) do
		used[a.offset] = true
	end
	local offset = 20
	while used[offset] do
		offset = offset + 10
	end
	return offset
end

M.monitorAdded = function(mon, alreadyThere)
	for _, e in ipairs(M.layout) do
		if matches(e.monitor, mon) then
			M.assigned[mon.name] = { selector = e.monitor, offset = e.offset, persistent = e.persistent ~= false }
			apply(e.monitor, e.offset, e.persistent ~= false)
			return
		end
	end

	-- unknown monitor: next free block
	local offset = freeOffset()
	M.assigned[mon.name] = { selector = mon.name, offset = offset, persistent = true }
	apply(mon.name, offset, true)
	-- it was already given some free workspace (e.g. 6) before this ran; switch it to its own block
	if not alreadyThere then
		hl.dispatch(hl.dsp.focus({ workspace = tostring(offset + 1) }))
	end
end

M.monitorRemoved = function(mon)
	local a = M.assigned[mon.name]
	if a then
		-- not persistent while unplugged, so the workspaces don't pile up on the other monitors
		apply(a.selector, a.offset, false)
		M.assigned[mon.name] = nil
	end
end

M.setupWorkspaces = function(layout)
	M.layout = layout
	for _, e in ipairs(layout) do
		apply(e.monitor, e.offset, e.persistent ~= false)
	end

	hl.on("monitor.added", function(mon)
		M.monitorAdded(mon, false)
	end)
	hl.on("monitor.removed", M.monitorRemoved)

	-- on a config reload the monitors already exist
	for _, mon in ipairs(hl.get_monitors()) do
		M.monitorAdded(mon, true)
	end
end

return M
