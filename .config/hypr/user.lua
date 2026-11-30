-- Ported from the old hyprlang config (startup/inputs/keybinds/windowrules .conf)
-- Loaded from hyprland.lua via require("user")

local scripts = os.getenv("HOME") .. "/.config/hypr/Scripts"

---------------------
---- AUTOSTART ------
---------------------
hl.on("hyprland.start", function ()
  hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 || /usr/libexec/polkit-gnome-authentication-agent-1")
  hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
  hl.exec_cmd("hypridle")
end)

---------------------
---- ENVIRONMENT ----
---------------------
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")

---------------------
---- INPUT / MISC ---
---------------------
hl.config({
  input = {
    kb_layout = "us,ru,tm",
    kb_options = "grp:win_space_toggle",
    numlock_by_default = true,
    repeat_delay = 250,
    repeat_rate = 35,
    accel_profile = "flat",
    special_fallthrough = true,
    follow_mouse = 1,
    touchpad = {
      natural_scroll = true,
      disable_while_typing = true,
      clickfinger_behavior = true,
      scroll_factor = 0.5,
    },
  },
  misc = {
    vrr = 0,
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    force_default_wallpaper = 0,
    anr_missed_pings = 5,
    allow_session_lock_restore = true,
  },
  xwayland = { force_zero_scaling = true },
  general = { snap = { enabled = true } },
})

---------------------
---- KEYBINDS -------
---------------------
local M = "SUPER"

-- bind with a description (shown by the cheatsheet: SUPER+H)
local function bind(keys, dispatcher, desc, opts)
  opts = opts or {}
  opts.description = desc
  return hl.bind(keys, dispatcher, opts)
end

-- Applications (SUPER+RETURN and SUPER+E come from the defaults in hyprland.lua)
bind(M .. " + C", hl.dsp.exec_cmd("code"), "VS Code")
bind(M .. " + B", hl.dsp.exec_cmd(scripts .. "/browser-launcher.sh"), "Browser")
bind(M .. " + H", hl.dsp.exec_cmd(scripts .. "/keybinds-cheatsheet.sh"), "Keybind cheatsheet")
-- Handy's own global shortcut can't grab keys on Wayland, so Hyprland forwards it.
-- Push-to-talk: pressing Ctrl+Space toggles on, releasing Space toggles off.
-- The release bind ignores mods (works if Ctrl is let go first), doesn't eat the key,
-- and only acts while dictating, so normal typing is untouched.
local handy_rec = false
bind("CTRL + space", function ()
  if handy_rec then return end
  handy_rec = true
  hl.exec_cmd("handy --toggle-transcription")
end, "Handy: hold to dictate")
local function handy_stop()
  if not handy_rec then return end
  handy_rec = false
  hl.exec_cmd("handy --toggle-transcription")
end
bind("CTRL + space", handy_stop, "Handy: stop dictation (release)", { release = true, non_consuming = true })
bind("space", handy_stop, "Handy: stop dictation (release)", { release = true, ignore_mods = true, non_consuming = true })

-- Window management (SUPER+Q, arrows focus, mouse drag/resize are in the defaults)
bind(M .. " + W", hl.dsp.exec_cmd(scripts .. "/toggle-floating-safe.sh"), "Float / tile window")
bind(M .. " + F", hl.dsp.window.fullscreen(), "Toggle fullscreen")
bind("ALT + Tab", hl.dsp.window.cycle_next(), "Focus next window")
bind(M .. " + Tab", hl.dsp.focus({ workspace = "m+1" }), "Next workspace on this screen")
bind(M .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "m-1" }), "Previous workspace on this screen")

bind(M .. " + SHIFT + right", hl.dsp.window.resize({ x = 30,  y = 0,   relative = true }), "Resize right", { repeating = true })
bind(M .. " + SHIFT + left",  hl.dsp.window.resize({ x = -30, y = 0,   relative = true }), "Resize left",  { repeating = true })
bind(M .. " + SHIFT + up",    hl.dsp.window.resize({ x = 0,   y = -30, relative = true }), "Resize up",    { repeating = true })
bind(M .. " + SHIFT + down",  hl.dsp.window.resize({ x = 0,   y = 30,  relative = true }), "Resize down",  { repeating = true })

-- Move window: nudge if floating, otherwise move in the tiling layout
local function move_window(dir, dx, dy)
  return function ()
    local w = hl.get_active_window()
    if w and w.floating then
      hl.dispatch(hl.dsp.window.move({ x = dx, y = dy, relative = true }))
    else
      hl.dispatch(hl.dsp.window.move({ direction = dir }))
    end
  end
end
bind(M .. " + SHIFT + CTRL + left",  move_window("left",  -30, 0),  "Move window left")
bind(M .. " + SHIFT + CTRL + right", move_window("right",  30, 0),  "Move window right")
bind(M .. " + SHIFT + CTRL + up",    move_window("up",     0, -30), "Move window up")
bind(M .. " + SHIFT + CTRL + down",  move_window("down",   0,  30), "Move window down")

-- Move/resize with keys + mouse
bind(M .. " + Z", hl.dsp.window.drag(),   "Move window (hold + mouse)",   { mouse = true })
bind(M .. " + X", hl.dsp.window.resize(), "Resize window (hold + mouse)", { mouse = true })

-- Screenshots
local shots = "HYPRSHOT_DIR=~/Pictures/Screenshots hyprshot -m "
bind(M .. " + Print",         hl.dsp.exec_cmd(shots .. "window"), "Screenshot window")
bind("ALT + Print",           hl.dsp.exec_cmd(shots .. "output"), "Screenshot screen")
bind(M .. " + SHIFT + Print", hl.dsp.exec_cmd(shots .. "region"), "Screenshot region")
bind(M .. " + A", hl.dsp.exec_cmd([[grim -g "$(slurp)" - | satty --filename - --output-filename ~/Pictures/Screenshots/Screenshot-$(date '+%Y%m%d-%H:%M:%S').png]]), "Screenshot region + editor")
hl.unbind("SUPER + SHIFT + S") -- default "move to special workspace"
bind(M .. " + SHIFT + S", hl.dsp.exec_cmd("flameshot gui"), "Screenshot (Flameshot)")
bind("Print",                 hl.dsp.exec_cmd("flameshot gui"), "Screenshot (Flameshot)")
bind(M .. " + SHIFT + M", hl.dsp.exec_cmd("kitty --class rmpc -e rmpc"), "Music (rmpc)")
bind(M .. " + SHIFT + C", hl.dsp.exec_cmd(scripts .. "/clock-cava.sh"), "Toggle clock + visualizer")

-- Workspaces (SUPER+0-9, SUPER+SHIFT+0-9 and scrolling are in the defaults)
bind(M .. " + CTRL + right", hl.dsp.focus({ workspace = "r+1" }), "Next workspace")
bind(M .. " + CTRL + left",  hl.dsp.focus({ workspace = "r-1" }), "Previous workspace")
bind(M .. " + CTRL + down",  hl.dsp.focus({ workspace = "empty" }), "Nearest empty workspace")
bind(M .. " + CTRL + ALT + right", hl.dsp.window.move({ workspace = "r+1" }), "Move to next workspace")
bind(M .. " + CTRL + ALT + left",  hl.dsp.window.move({ workspace = "r-1" }), "Move to previous workspace")

---------------------
---- WINDOW RULES ---
---------------------
local function rule(classes, effects)
  for _, c in ipairs(classes) do
    local r = { match = { class = c } }
    for k, v in pairs(effects) do r[k] = v end
    hl.window_rule(r)
  end
end

-- Floating
rule({
  "^org\\.pulseaudio\\.pavucontrol$",
  "^de\\.haeckerfelix\\.Shortwave$",
  "^com\\.github\\.iwalton3\\.jellyfin-media-player$",
  "^Signal$",
  "^com\\.github\\.rafostar\\.Clapper$",
  "^app\\.drey\\.Warp$",
  "^net\\.davidotek\\.pupgui2$",
  "^yad$",
  "^eog$",
  "^io\\.github\\.alainm23\\.planify$",
  "^io\\.gitlab\\.theevilskeleton\\.Upscaler$",
  "^com\\.github\\.unrud\\.VideoDownloader$",
  "^io\\.gitlab\\.adhami3310\\.Impression$",
  "^io\\.missioncenter\\.MissionCenter$",
}, { float = true })

-- Idle inhibit while fullscreen
rule({
  "^(.*celluloid.*|.*mpv.*|.*vlc.*)$",
  "^.*[Ss]potify.*$",
  "^(.*LibreWolf.*|.*floorp.*|.*brave-browser.*|.*firefox.*|.*chromium.*|.*zen.*|.*vivaldi.*)$",
}, { idle_inhibit = "fullscreen" })

-- YAD cheat sheet
hl.window_rule({ match = { class = "^yad$" }, center = true, size = "1200 900" })

-- Picture-in-Picture
hl.window_rule({ match = { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture).*$" }, tag = "picture-in-picture" })
hl.window_rule({
  match = { tag = "picture-in-picture" },
  float = true, pin = true, keep_aspect_ratio = true,
  move = "monitor_w*0.73 monitor_h*0.72",
  size = "monitor_w*0.25 monitor_h*0.25",
})

-- JetBrains popup fix
hl.window_rule({ match = { class = "^.*jetbrains.*$", title = "^win[0-9]+$" }, no_initial_focus = true })

-- Terminals: see-through background via kitty.conf; other windows stay solid.
-- (terminal transparency is set by kitty background_opacity in kitty.conf)

-- Wallpaper (hyprpaper) — Scripts/wallpaper.sh
bind(M .. " + ALT + right", hl.dsp.exec_cmd(scripts .. "/wallpaper.sh next"),   "Next wallpaper")
bind(M .. " + ALT + left",  hl.dsp.exec_cmd(scripts .. "/wallpaper.sh prev"),   "Previous wallpaper")
bind(M .. " + ALT + up",    hl.dsp.exec_cmd(scripts .. "/wallpaper.sh random"), "Random wallpaper")
bind(M .. " + ALT + W",     hl.dsp.exec_cmd(scripts .. "/wallpaper.sh pick"),   "Pick wallpaper (fuzzel)")
