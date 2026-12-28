local utils = require("hyprland.utils")
local uname = utils.uname()

if uname == "Horro-arch" then
	-- DP-1
	hl.monitor({
		output = "desc:AOC U34G3G3R3 QFIMBJA001070",
		mode = "3440x1440@165.0",
		position = "0x1440",
		scale = 1,
		bitdepth = 10,
		cm = "srgb",
		-- vrr = 0,
		supports_hdr = -1,
	})

	-- DP-3
	hl.monitor({
		output = "desc:AOC Q27G2G3R3B RTEN3HA013836",
		-- disabled = true,
		mode = "2560x1440@165.0",
		position = "440x0",
		scale = 1,
		bitdepth = 10,
		cm = "srgb",
		transform = 2,
		-- vrr = 1,
		supports_hdr = -1,
	})
elseif uname == "TH-Laptop" then
	hl.monitor({
		output = "eDP-1",
		mode = "2560x1600@60.0",
		position = "0x0",
		scale = "1.0",
		bitdepth = 10,
		cm = "srgb",
		vrr = 0,
	})
end

-- on initial loading, the monitors aren't added yet
hl.on("monitor.added", function(monitor)
	utils.setupMonitor(monitor)
end)

-- on reloading, the monitors are already added
utils.setupMonitors(hl.get_monitors())

hl.on("monitor.removed", function(monitor)
	utils.teardownMonitor(monitor)
end)

-- Toolkit Backend
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("SDL_VIDEODRIVER", "wayland,x11,windows")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("GTK_USE_PORTAL", "1")

-- XDG Specifications
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Qt
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_QUICK_CONTROLS_STYLE", "org.hyprland.style")
hl.env("QT_STYLE_OVERRIDE", "kvantum")

hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("OZONE_PLATFORM", "wayland")

hl.env("XCOMPOSEFILE", os.getenv("HOME") .. "/.XCompose")
hl.env("HYPRCURSOR_SIZE", "24")

hl.on("hyprland.start", function()
	local vars =
		"WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_DESKTOP HYPRLAND_INSTANCE_SIGNATURE"
	hl.exec_cmd(
		"dbus-update-activation-environment --systemd " .. vars .. " && systemctl --user start hyprland-session.target"
	)

	hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
	-- awww-daemon keeps running, so wait until it answers instead of chaining with &&
	hl.exec_cmd(
		"awww-daemon & until awww query >/dev/null 2>&1; do sleep 0.1; done; awww img "
			.. utils.wallpaper
			.. " --resize crop --transition-type none"
	)
	hl.exec_cmd("qs")
	hl.exec_cmd("xwaylandvideobridge --autostart")
	hl.exec_cmd("nextcloud --background")
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	if uname == "Horro-arch" then
		hl.exec_cmd("vesktop --start-minimized")
		hl.exec_cmd("steam -silent")
		hl.exec_cmd("tidal-hifi")
		hl.exec_cmd("signal-desktop --start-in-tray --no-sandbox")
	end
end)

hl.on("hyprland.shutdown", function()
	-- blocking calls; SIGTERM so the apps can save, then a short pause before Hyprland exits
	local apps = "awww-daemon qs xwaylandvideobridge nextcloud"
	if uname == "Horro-arch" then
		apps = apps .. " vesktop steam tidal-hifi signal-desktop"
	end
	os.execute("kill $(pidof " .. apps .. ") 2>/dev/null; sleep 0.3")
	os.execute("systemctl --user stop hyprland-session.target")
end)
