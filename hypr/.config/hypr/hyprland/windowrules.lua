local utils = require("hyprland.utils")

hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize", opacity = "0.97 0.9" })

-- Privacy & Media: force full opacity
hl.window_rule({
	match = {
		class = "^(zoom|vlc|mpv|org.kde.kdenlive|com.obsproject.Studio|com.github.PintaProject.Pinta|imv|org.gnome.NautilusPreviewer)$",
	},
	opacity = "1.0 override 1.0 override",
})

hl.window_rule({
	match = { class = "^(org.remmina.Remmina)$" },
	opacity = "1.0 override 1.0 override",
})

-- Video sites (title-based)
hl.window_rule({
	match = { title = ".*(YouTube|Zoom|Twitch).*" },
	opacity = "1.0 override 1.0 override",
})

-- Force chromium-based browsers into a tile (workaround for --app)
hl.window_rule({
	match = { class = "^([cC]hrom(e|ium)|[bB]rave-browser|Microsoft-edge|Vivaldi-stable|[fF]irefox|zen|librewolf)$" },
	tile = true,
	opacity = "1.0 override 0.97 override",
})

-- Terminals
hl.window_rule({
	match = { class = "^(Alacritty|kitty|com.mitchellh.ghostty)$" },
	opacity = "1.0 override 1.0 override",
})

-- Floating windows
hl.window_rule({
	match = {
		class = "^(xdg-desktop-portal-gtk|"
			.. "sublime_text|DesktopEditors|"
			.. "org.gnome.Nautilus|blueberry.py|"
			.. "Impala|Wiremix|org.gnome.NautilusPreviewer|"
			.. "com.gabm.satty|Omarchy|About|TUI.float)$",
		title = "^(Open.*Files?|Open [Ff]older.*|Save.*Files?|Save.*As|Save|All Files)$",
	},
	float = true,
	center = true,
	size = { 800, 600 },
})

-- termfilechooser (yazi in ghostty): download / open / save dialogs
hl.window_rule({
	name = "File chooser",
	match = { class = "^(com.user.filechooser)$" },
	float = true,
	center = true,
	size = { 1200, 750 },
	opacity = "1.0 override 1.0 override",
})

hl.window_rule({
	match = { class = "qalculate-gtk" },
	float = true,
	center = true,
})

hl.window_rule({
	match = { class = "org.pwmt.zathura" },
	opacity = "1.0 override",
})

-- Fullscreen screensaver
hl.window_rule({ match = { class = "^Screensaver$" }, fullscreen = true })

-- xwaylandvideobridge: hide completely
hl.window_rule({
	match = { class = "^xwaylandvideobridge$" },
	no_initial_focus = true,
	no_focus = true,
	no_anim = true,
	no_blur = true,
	opacity = 0.0,
	max_size = { 1, 1 },
	move = { 99999, 99999 },
})

if utils.uname() == "Horro-arch" then
	hl.window_rule({
		match = { class = "^([vV]esktop|[tT]idal-hifi)$" },
		tile = true,
		workspace = 11,
		no_initial_focus = true,
	})

	-- Steam
	hl.window_rule({
		match = { class = "^([sS]team)$" },
		workspace = 11,
		opacity = "1.0 override 1.0 override",
		no_initial_focus = true,
	})
	hl.window_rule({
		match = { class = "^([sS]team)$", title = "negative:^([sS]team|notificationtoasts.*)" },
		float = true,
		size = { 600, 800 },
	})
	hl.window_rule({
		match = { class = "^steam$", title = "^Friends List$" },
		float = true,
		size = { 460, 800 },
		workspace = 11,
	})

	hl.window_rule({
		match = { title = "OpenCv.*" },
		workspace = 12,
	})

	hl.window_rule({
		match = { class = "pdfpc" },
		workspace = 13,
	})

	hl.window_rule({
		match = {
			class = "^(cs2|Minecraft.*)",
		},
		tag = "+gaming",
	})
	hl.window_rule({
		match = {
			initial_class = "^(steam_app_[0-9].+)",
		},
		tag = "+gaming",
	})

	hl.window_rule({
		match = {
			tag = "gaming",
		},
		content = "game",
		float = false,
		fullscreen_state = "3",
		fullscreen = true,
		immediate = true,
		maximize = true,
		monitor = "DP-1",
		workspace = 3,
		-- dynamic effects
		focus_on_activate = true,
		idle_inhibit = "focus",
		no_anim = true,
		no_blur = true,
		no_dim = true,
		no_shadow = true,
		no_wobble = true,
		opacity = "1.0 override 1.0 override",
		render_unfocused = true,
	})
end

-- No VRR for browsers: fullscreen videos run at 24-60 fps and make the panels flicker
hl.window_rule({
	name = "Browsers without VRR",
	match = { class = "^(brave-browser|firefox|chromium|vlc|mpv)$" },
	no_vrr = true,
})

-- Layer rule: no animation for hyprshot selection
hl.layer_rule({ match = { namespace = "selection" }, no_anim = true })

hl.window_rule({
	name = "Bitwarden/Paypal",
	match = {
		title = ".*([Bb]itwarden|Paypal).*",
	},
	float = true,
	center = true,
	size = { 500, 800 },
})

hl.on("window.open", function(w)
	if not w.class:match("[Bb]rave.*") then
		return
	elseif not w.initial_title:match("^(_crx_nn.*)") and not w.initial_title:match("^(Untitled - Brave)") then
		return
	end

	hl.dispatch(hl.dsp.window.float({ action = "set", window = w }))

	local sub
	sub = hl.on("window.title", function(tw)
		if tw.address ~= w.address then
			return
		end
		sub:remove()
		if tw.class:lower():match("^(brave-.*)") or tw.title:lower():match("Mit PayPal zahlen.*") then
			hl.dispatch(hl.dsp.window.resize({ x = 500, y = 800, window = tw }))
			hl.dispatch(hl.dsp.window.center({ window = tw }))
			hl.dispatch(hl.dsp.focus({ window = tw }))
		else
			hl.dispatch(hl.dsp.window.float({ action = "unset", window = tw }))
		end
	end)
end)
