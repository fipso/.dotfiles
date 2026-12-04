-- Keybinds (was config/keybinds.conf).

local d   = require("hypr.defaults")
local ws  = require("hypr.workspaces")
local dsp = hl.dsp

local mod = "SUPER"

local function bind(keys, action, description, opts)
    opts = opts or {}
    opts.description = description
    hl.bind(keys, action, opts)
end

local function k(...)
    return table.concat({ ... }, " + ")
end

bind(k(mod, "RETURN"),     dsp.exec_cmd(d.terminal), "Opens your preferred terminal emulator")
bind(k(mod, "A"),          dsp.exec_cmd(d.capturing), "Screen capture selection")
bind(k(mod, "SHIFT", "A"), dsp.exec_cmd("/home/fipso/dotfiles/.config/hypr/scripts/record gif"), "Screen record (gif to clipboard)")
bind(k(mod, "Q"),          dsp.window.close(), "Closes (not kill) current window")
bind(k(mod, "SHIFT", "M"), dsp.exec_cmd([[loginctl terminate-user ""]]), "Exits Hyprland by terminating the user sessions")
bind(k(mod, "V"),          dsp.window.float({ action = "toggle" }), "Switches current window between floating and tiling mode")
bind(k(mod, "E"),          dsp.exec_cmd(d.applauncher), "Runs your application launcher")
bind(k(mod, "F"),          dsp.window.fullscreen(), "Toggles current window fullscreen mode")
bind(k(mod, "Y"),          dsp.window.pin(), "Pin current window (shows on all workspaces)")
-- Super+J is also "focus down" below; as in the old config, both fire.
bind(k(mod, "J"),          dsp.layout("togglesplit"), "Toggles current window split mode")

-- ======= Workspace Overview =======
bind(k(mod, "Tab"), dsp.exec_cmd("qs ipc -c overview call overview toggle"), "Toggle the workspace overview")

-- ======= Grouping Windows =======
-- Moved off Super+Tab to make room for the overview.
bind(k(mod, "ALT", "Tab"), dsp.group.next(), "Switches to the next window in the group")

-- ======= Toggle Gaps =======
bind(k(mod, "SHIFT", "G"), function()
    hl.config({ general = { gaps_out = 5, gaps_in = 3 } })
end, "Set CachyOS default gaps")
bind(k(mod, "G"), function()
    hl.config({ general = { gaps_out = 0, gaps_in = 0 } })
end, "Remove gaps between window")

-- ======= Volume Control =======
local repeat_locked = function() return { locked = true, repeating = true } end

bind("XF86AudioRaiseVolume",
    dsp.exec_cmd([[pactl set-sink-volume @DEFAULT_SINK@ +5% && pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\d+(?=%)' | awk '{if($1>100) system("pactl set-sink-volume @DEFAULT_SINK@ 100%")}']]),
    "Raise volume", repeat_locked())
bind("XF86AudioLowerVolume", dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ -5%"), "Lower volume", repeat_locked())
bind("XF86AudioMute",
    dsp.exec_cmd([[amixer sset Master toggle | sed -En '/\[on\]/ s/.*\[([0-9]+)%\].*/\1/ p; /\[off\]/ s/.*/0/p' | head -1 > /tmp/$HYPRLAND_INSTANCE_SIGNATURE.wob]]),
    "Mute audio", repeat_locked())

-- ======= Playback Control =======
bind("XF86AudioPlay", dsp.exec_cmd("playerctl play-pause"), "Toggles play/pause")
bind("XF86AudioNext", dsp.exec_cmd("playerctl next"), "Next track")
bind("XF86AudioPrev", dsp.exec_cmd("playerctl previous"), "Previous track")

-- ======= Screen Brightness =======
bind("XF86MonBrightnessUp",   dsp.exec_cmd("brightnessctl s +5%"), "Increase brightness 5%", repeat_locked())
bind("XF86MonBrightnessDown", dsp.exec_cmd("brightnessctl s 5%-"), "Decrease brightness 5%", repeat_locked())
bind(k(mod, "SHIFT", "P"), dsp.exec_cmd("gnome-calculator"), "Runs the calculator application")
-- qs-bar watchdog restarts it; killing is enough. qs can die on monitor hotplug.
bind(k(mod, "O"), dsp.exec_cmd("qs kill -c bar"), "Restart the bar")

-- ======= Window Actions =======
local dirs = { H = "left", L = "right", K = "up", J = "down" }
for key, dir in pairs(dirs) do
    bind(k(mod, "SHIFT", key), dsp.window.move({ direction = dir }), "Move active window " .. dir)
    bind(k(mod, key), dsp.focus({ direction = dir }), "Move focus " .. dir)
end

-- Drag / resize with mouse
bind(k(mod, "mouse:272"), dsp.window.drag(),   "Drag window",   { mouse = true })
bind(k(mod, "mouse:273"), dsp.window.resize(), "Resize window", { mouse = true })

-- Keyboard resize mode
bind(k(mod, "R"), dsp.submap("resize"), "Activates window resizing mode")
hl.define_submap("resize", function()
    local steps = {
        right = { 15, 0 }, left = { -15, 0 }, up = { 0, -15 }, down = { 0, 15 },
        l     = { 15, 0 }, h    = { -15, 0 }, k  = { 0, -15 }, j    = { 0, 15 },
    }
    for key, s in pairs(steps) do
        hl.bind(key, dsp.window.resize({ x = s[1], y = s[2], relative = true }),
            { description = "Resize (resizing mode)", repeating = true })
    end
    hl.bind("escape", dsp.submap("reset"), { description = "Ends window resizing mode" })
end)

-- ======= Per-monitor workspaces (hypr/workspaces.lua) =======
for i = 1, ws.per_monitor do
    local n = tostring(i)
    bind(k(mod, n),          ws.focus(n),       "Switch to workspace " .. n)
    bind(k(mod, "CTRL", n),  ws.move(n, true),  "Move window and switch to workspace " .. n)
    bind(k(mod, "SHIFT", n), ws.move(n, false), "Move window silently to workspace " .. n)
end
bind(k(mod, "CTRL", "left"),  ws.move("-1", true), "Move window and switch to the previous workspace")
bind(k(mod, "CTRL", "right"), ws.move("+1", true), "Move window and switch to the next workspace")
-- Scroll through this monitor's workspaces, empty ones included, wrapping.
bind(k(mod, "CTRL", "l"), ws.focus("r+1"), "Next workspace on this monitor")
bind(k(mod, "CTRL", "h"), ws.focus("r-1"), "Previous workspace on this monitor")

bind(k(mod, "n"), dsp.workspace.toggle_special(), "Open notes scratchpad")

-- Overlay workspace on top of the game (overlay.lua).
local overlay = require("hypr.overlay")
bind(k(mod, "T"),          overlay.toggle, "Toggle overlay workspace (on WoW's monitor)")
bind(k(mod, "SHIFT", "T"), overlay.move,   "Move window to/from the overlay workspace")
