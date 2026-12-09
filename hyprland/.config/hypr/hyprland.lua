-- ============================================================
-- Hyprland 0.57 Lua Config — cristopher@cachyos-pc
-- Converted from hyprland.conf + improvements
-- ============================================================

-- ==================
-- VARIABLES
-- ==================

-- Add these at the top of your hyprland.lua file
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
-- Force proper pointer constraints and environment mapping for XWayland apps
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("SDL_VIDEODRIVER", "wayland,x11")

local mainMod = "SUPER"
local secondMod = "SHIFT + SUPER"
local thirdMod = "ALT + SUPER"
local fourthMod = "CTRL + SUPER"
local fifthMod = "SHIFT + CTRL"
local terminal = "kitty"
local appLauncher = "walker --provider desktopapplications"
local menu = "walker"
local fileManager = "yazi"

-- ==================
-- MONITORS
-- ==================

-- MSI MPG321UX (DP-1, principal) — 4K @ 240Hz
hl.monitor({
	output = "DP-1",
	mode = "3840x2160@240",
	position = "0x0",
	scale = 1.5,
	bitdepth = 10,
	sdrbrightness = 1.5,
	sdrsaturation = 1.0,
	cm = "hdr",
	vrr = true,
})

-- Samsung QCQ90S (HDMI-A-1, TV) — 4K @ 120Hz
hl.monitor({
	output = "HDMI-A-1",
	mode = "3840x2160@119.88",
	position = "2560x0",
	scale = 2,
	bitdepth = 10,
	sdrbrightness = 1.2,
	sdrsaturation = 1.0,
	cm = "hdr",
	vrr = true,
})

-- ==================
-- AUTOSTART
-- ==================

hl.on("hyprland.start", function()
	hl.exec_cmd("hyprctl setcursor catppuccin-mocha-dark-cursors 28")

	-- XWayland reports monitors to X11 in connector order (HDMI-A-1 = ID 0), so
	-- X11 apps (Steam, etc.) treat the TV as their primary screen. Force DP-1
	-- (MSI) as the X11 primary monitor. Retry briefly in case XWayland is not up yet.
	hl.exec_cmd(
		"for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do xrandr --output DP-1 --primary 2>/dev/null && break; sleep 1; done"
	)

	-- NOTE: hypridle is intentionally NOT here — it is managed by the systemd
	-- user service (~/.config/systemd/user/gamepad-watch.service sibling,
	-- enabled at graphical-session.target). Starting it here too would run two
	-- hypridle instances and fire every idle action twice.
	local apps = {
		"waybar",
		"swaync",
		"hyprpaper",
		"walker --gapplication-service",
		"/usr/lib/hyprpolkitagent/hyprpolkitagent",
		"env LD_PRELOAD=/usr/lib/libextest.so:/usr/lib32/libextest.so steam",
	}
	for _, app in ipairs(apps) do
		hl.exec_cmd(app)
	end
end)

-- ==================
-- XWAYLAND
-- ==================

hl.config({
	xwayland = {
		force_zero_scaling = true,
	},
})

-- ==================
-- INPUT
-- ==================

hl.config({
	input = {
		kb_layout = "us",
		kb_variant = "alt-intl",
		kb_model = "",
		kb_options = "ctrl:nocaps",
		kb_rules = "",

		follow_mouse = 1,
		sensitivity = -0.5,
		accel_profile = "flat",
		force_no_accel = true,

		touchpad = {
			natural_scroll = true,
		},
	},
})

-- ==================
-- LOOK AND FEEL
-- ==================

-- Load Catppuccin Mocha colors
-- (mocha.conf equivalente — define as variáveis de cor)

local mocha = {
	rosewater = "rgba(f5e0dcff)",
	flamingo = "rgba(f2cdcdff)",
	pink = "rgba(f5c2e7ff)",
	mauve = "rgba(cba6f7ff)",
	red = "rgba(f38ba8ff)",
	maroon = "rgba(eba0acff)",
	peach = "rgba(fab387ff)",
	yellow = "rgba(f9e2afff)",
	green = "rgba(a6e3a1ff)",
	teal = "rgba(94e2d5ff)",
	sky = "rgba(89dcebff)",
	sapphire = "rgba(74c7ecff)",
	blue = "rgba(89b4faff)",
	lavender = "rgba(b4befeff)",
	text = "rgba(cdd6f4ff)",
	subtext1 = "rgba(bac2deff)",
	subtext0 = "rgba(a6adc8ff)",
	overlay2 = "rgba(9399b2ff)",
	overlay1 = "rgba(7f849cff)",
	overlay0 = "rgba(6c7086ff)",
	surface2 = "rgba(585b70ff)",
	surface1 = "rgba(45475aff)",
	surface0 = "rgba(313244ff)",
	base = "rgba(1e1e2eff)",
	mantle = "rgba(181825ff)",
	crust = "rgba(11111bff)",
}

hl.config({
	general = {
		border_size = 3,
		resize_on_border = true,
		gaps_in = 4,
		gaps_out = 8,
		layout = "dwindle",
		allow_tearing = false,

		snap = {
			enabled = true,
		},

		col = {
			active_border = { colors = { mocha.mauve, mocha.flamingo }, angle = 90 },
			inactive_border = mocha.subtext0,
		},
	},

	cursor = {
		default_monitor = "DP-1",
	},

	decoration = {
		rounding = 4,

		blur = {
			enabled = true,
			size = 8,
			passes = 2,
			new_optimizations = true,
		},
	},

	group = {
		col = {
			border_active = { colors = { mocha.mauve, mocha.flamingo }, angle = 90 },
			border_inactive = mocha.subtext0,
			border_locked_active = { colors = { mocha.red, mocha.maroon }, angle = 90 },
		},

		groupbar = {
			font_family = "JetBrainsMono Nerd Font",
			font_size = 14,
			gradients = true,
			col = {
				active = mocha.mauve,
				inactive = mocha.surface1,
			},
		},
	},

	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
		-- Wake the displays on any key/mouse activity after DPMS off. Hyprland's
		-- default is false for both, which leaves the screens black after a
		-- manual `dpms off` until you can run `dpms on` (or restart Hyprland).
		key_press_enables_dpms = true,
		mouse_move_enables_dpms = true,
	},

	dwindle = {
		preserve_split = true,
	},
})

-- ==================
-- ANIMATIONS
-- ==================

hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("fluent", { type = "bezier", points = { { 0.1, 1.0 }, { 0.0, 1.0 } } })
-- "linear" is a Hyprland built-in bezier, no need to redefine it

hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "myBezier", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 5, bezier = "myBezier", style = "popin 80%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "myBezier" })
hl.animation({ leaf = "fade", enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 5, bezier = "default" })

hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "fluent", style = "slide" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 30, bezier = "linear", style = "loop" })

-- ==================
-- KEYBINDINGS
-- ==================

-- Apps
hl.bind(mainMod .. " + return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd(appLauncher))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("~/.config/bin/audio-input.sh"))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + C", hl.dsp.window.kill())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + E", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + X", hl.dsp.exec_cmd("wlogout -b 2 -L 900 -R 900"))
hl.bind(mainMod .. " + Y", hl.dsp.exec_cmd(terminal .. " -e " .. fileManager))
hl.bind(mainMod .. " + M", hl.dsp.exit())

-- Session
hl.bind(secondMod .. " + l", hl.dsp.exec_cmd("hyprlock"))
hl.bind(secondMod .. " + R", hl.dsp.exec_cmd("hyprctl reload"))

-- Monitor toggle (HDMI-A-1 = Samsung QCQ90S TV, couch gaming)
-- Audio sinks are referenced by name; the NVIDIA HDA PCMs are mapped per connector:
--   pro-output-7 -> HDMI-A-1 (QCQ90S)
--   pro-output-3 -> DP-1 (MPG321UX)
--   HiFi__SPDIF__sink -> USB S/PDIF (desk)
-- Verify with `wpctl status` after plugging/unplugging displays.
hl.bind(
	secondMod .. " + T",
	hl.dsp.exec_cmd(
		'hyprctl keyword monitor "HDMI-A-1, 3840x2160@119.88, 2560x0, 2, bitdepth, 10, cm, hdr, vrr, 1" && wpctl set-default alsa_output.pci-0000_01_00.1.pro-output-7'
	)
)
hl.bind(
	secondMod .. " + D",
	hl.dsp.exec_cmd(
		'hyprctl keyword monitor "HDMI-A-1, disable" && wpctl set-default alsa_output.usb-Generic_USB_Audio-00.HiFi__SPDIF__sink'
	)
)

-- Screenshots
hl.bind("SUPER + CTRL + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m window"))
hl.bind("CTRL + SHIFT + S", hl.dsp.exec_cmd('grim -g "$(slurp -d)" - | swappy -f -'))

-- Audio (pactl)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ +10%"), { locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ -10%"), { locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle"), { locked = true })

-- Focus
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Move windows
hl.bind(secondMod .. " + left", hl.dsp.window.move({ direction = "left" }))
hl.bind(secondMod .. " + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(secondMod .. " + up", hl.dsp.window.move({ direction = "up" }))
hl.bind(secondMod .. " + down", hl.dsp.window.move({ direction = "down" }))

-- Move workspace
hl.bind(thirdMod .. " + left", hl.dsp.focus({ workspace = "-1" }))
hl.bind(thirdMod .. " + right", hl.dsp.focus({ workspace = "+1" }))

--- Move windows workspace
hl.bind(fourthMod .. " + left", hl.dsp.window.move({ workspace = "-1" }))
hl.bind(fourthMod .. " + right", hl.dsp.window.move({ workspace = "+1" }))

-- Move monitor (layout: DP-1 at 0x0 on the left, HDMI-A-1 at 2560x0 on the right)
hl.bind(fifthMod .. " + right ", hl.dsp.focus({ monitor = "DP-1" }))
hl.bind(fifthMod .. " + left ", hl.dsp.focus({ monitor = "HDMI-A-1" }))

-- Resize submap
-- Switch to a submap called `resize`.
hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))

-- Start a submap called "resize".
hl.define_submap("resize", function()
	-- Set repeating binds for resizing the active window.
	hl.bind("right", hl.dsp.window.resize({ x = 20, y = 0, relative = true }), { repeating = true })
	hl.bind("left", hl.dsp.window.resize({ x = -20, y = 0, relative = true }), { repeating = true })
	hl.bind("up", hl.dsp.window.resize({ x = 0, y = -20, relative = true }), { repeating = true })
	hl.bind("down", hl.dsp.window.resize({ x = 0, y = 20, relative = true }), { repeating = true })

	-- Use `reset` to go back to the global submap
	hl.bind("escape", hl.dsp.submap("reset"))
	hl.bind("return", hl.dsp.submap("reset"))
end)

-- Workspaces 1-9 (MSI, principal)
for i = 1, 9 do
	local key = tostring(i)
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(secondMod .. " + " .. key, hl.dsp.window.move({ workspace = i }))
end
-- Workspace 0 → focus workspace 1; SHIFT variant moves the window to workspace 10
hl.bind(mainMod .. " + 0", hl.dsp.focus({ workspace = 1 }))
hl.bind(secondMod .. " + 0", hl.dsp.window.move({ workspace = 10 }))

-- Workspaces 10-12 (TV, F1-F3)
hl.bind(mainMod .. " + F1", hl.dsp.focus({ workspace = 10 }))
hl.bind(mainMod .. " + F2", hl.dsp.focus({ workspace = 11 }))
hl.bind(mainMod .. " + F3", hl.dsp.focus({ workspace = 12 }))
hl.bind(secondMod .. " + F1", hl.dsp.window.move({ workspace = 10 }))
hl.bind(secondMod .. " + F2", hl.dsp.window.move({ workspace = 11 }))
hl.bind(secondMod .. " + F3", hl.dsp.window.move({ workspace = 12 }))

--- workspaces next ;;

-- ==================
-- WORKSPACES
-- ==================

-- MSI (principal) — workspaces 1-9
for i = 1, 9 do
	hl.workspace_rule({
		workspace = tostring(i),
		monitor = "DP-1",
		default = (i == 1),
	})
end

-- Samsung QCQ90S (couch/TV) — workspaces 10-12
for i = 10, 12 do
	hl.workspace_rule({
		workspace = tostring(i),
		monitor = "HDMI-A-1",
	})
end

-- Scroll workspaces
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Mouse move/resize
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(secondMod .. " + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- ==================
-- GROUPS
-- ==================

-- Toggle current window in/out of a group
hl.bind(mainMod .. " + G", hl.dsp.group.toggle())

-- Cycle through group tabs (Forward / Backward)
hl.bind(mainMod .. " + tab", hl.dsp.group.next())
hl.bind(secondMod .. " + tab", hl.dsp.group.prev())

-- Lock a group to prevent other windows from accidentally merging into it
hl.bind(mainMod .. " + L", hl.dsp.group.lock({ action = "toggle" }))

-- Start a submap called "groupManager".
hl.bind(fourthMod .. " + G", hl.dsp.submap("group"))

hl.define_submap("group", function()
	-- Move a window INTO a group in a specific direction, OR merge two groups
	hl.bind("left", hl.dsp.window.move({ into_group = "l" }))
	hl.bind("right", hl.dsp.window.move({ into_group = "r" }))
	hl.bind("up", hl.dsp.window.move({ into_group = "u" }))
	hl.bind("down", hl.dsp.window.move({ into_group = "d" }))

	-- Move an active tab OUT of the group into a specific tiled direction
	hl.bind(mainMod .. " + left", hl.dsp.window.move({ out_of_group = "l" }))
	hl.bind(mainMod .. " + right", hl.dsp.window.move({ out_of_group = "r" }))
	hl.bind(mainMod .. " + up", hl.dsp.window.move({ out_of_group = "u" }))
	hl.bind(mainMod .. " + down", hl.dsp.window.move({ out_of_group = "d" }))

	-- Use `reset` to go back to the global submap
	hl.bind("escape", hl.dsp.submap("reset"))
end)

-- ==================
-- WINDOW RULES
-- ==================

-- Steam is XWayland and would otherwise open on the X11 primary (TV) when the
-- TV is enumerated as monitor ID 0. Pin it to the MSI monitor (DP-1).
hl.window_rule({
	name = "steam-on-main",
	match = { class = "steam" },
	monitor = "DP-1",
})

hl.window_rule({
	-- Ignore maximize requests from all apps. You'll probably like this.
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	-- Fix some dragging issues with XWayland
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},

	no_focus = true,
})

-- Hyprland-run windowrule
hl.window_rule({
	name = "move-hyprland-run",
	match = { class = "hyprland-run" },
	move = "20 monitor_h-120",
	float = true,
})

-- Inhibit idle while any *real* fullscreen window is visible (covers games
-- and video players running in exclusive/borderless-fullscreen).
-- hl.window_rule({
-- 	name = "inhibit-idle-fullscreen",
-- 	match = { fullscreen = true },
-- 	idle_inhibit = "fullscreen",
-- })

-- Borderless/windowed games do NOT match `fullscreen = true`, so add a
-- per-game `idle_inhibit = "focus"` rule for anything you play in windowed
-- mode (inhibits idle only while that window is focused). Replace the class
-- regex with the game's `hyprctl clients` class value. Keep the gamepad
-- watcher (gamepad-watch.service) as the generic safety net.
-- hl.window_rule({
-- 	name = "idle-inhibit-game-focus",
-- 	match = { class = "^(eldenring|cs2|some-game-class)$" },
-- 	idle_inhibit = "focus",
-- })

-- Kitty: delegate opacity to Hyprland so compositor blur applies
hl.window_rule({
	name = "kitty-opacity",
	match = { class = "kitty" },
	opacity = "0.9 override 0.7 override",
})
