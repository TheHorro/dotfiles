local utils = require("hyprland.utils")
local uname = utils.uname()

if uname == "Horro-arch" then
	hl.monitor({
		output = "DP-1",
		mode = "3440x1440@165.0",
		position = "0x1440",
		scale = 1,
		bitdepth = 10,
		cm = "srgb",
		vrr = 0,
		supports_hdr = -1,
	})

	hl.monitor({
		output = "DP-3",
		-- disabled = true,
		mode = "2560x1440@165.0",
		position = "440x0",
		scale = 1,
		bitdepth = 10,
		cm = "srgb",
		transform = 2,
		vrr = 1,
		supports_hdr = -1,
	})
	for i = 1, 10 do
		hl.workspace_rule({ workspace = tostring(i), monitor = "DP-1" })
		hl.workspace_rule({ workspace = tostring(i + 10), monitor = "DP-3" })
	end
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
	for i = 1, 10 do
		hl.workspace_rule({ workspace = tostring(i), monitor = "eDP-1" })
		hl.workspace_rule({ workspace = tostring(i + 10), monitor = "HDMI-A-1" })
	end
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

hl.env("XCOMPOSEFILE", "~/.XCompose")
hl.env("HYPRCURSOR_SIZE", "24")

hl.on("hyprland.start", function()
	hl.exec_cmd("systemctl --user start hyprland-session.target")
	hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY ")
	hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
	hl.exec_cmd("systemctl --user start hyprpolkitagent")
	hl.exec_cmd("awww-daemon")
	hl.exec_cmd("sleep 0.5 && awww img " .. utils.wallpaper .. " --resize crop --transition-type none")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("qs")
	hl.exec_cmd("xwaylandvideobridge --autostart")
	hl.exec_cmd("nextcloud --background")
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	if uname == "Horro-arch" then
		hl.exec_cmd("vesktop --start-minimzed")
		hl.exec_cmd("steam -silent")
		hl.exec_cmd("tidal-hifi")
		hl.exec_cmd("signal-desktop --start-in-tray --no-sandbox")
	end
end)

hl.on("hyprland.shutdown", function()
	os.execute("kill -9 $(pidof hypridle awww-daemon qs xwaylandvideobridge nextcloud) && sleep 0.1")
	os.execute("systemctl --user stop hyprland-session.target && sleep 0.1")
	-- uses a blocking exec function and sleeps a bit to give things time to close
	-- you might also want to kill troublesome/crashing non-systemd background services here:
	if uname == "Horro-arch" then
		os.execute("kill -9 $pidof(vesktop steam tidal-hifi signal-desktop) && sleep 0.1")
	end
	os.execute("systemctl --user stop hyprland-session.target && sleep 0.1")
end)
