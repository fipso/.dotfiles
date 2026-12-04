-- Overlay workspace: special:overlay, shown on top of a monitor's regular
-- workspace (e.g. WoW fullscreen) with translucent floating windows.
--
--   Super+T        show/hide. Shown on the monitor WoW is on if it runs,
--                  else on the focused monitor; hidden wherever it is shown.
--                  It stays on that monitor (switching workspaces or focusing
--                  another monitor does not move it) until hidden again.
--   Super+Shift+T  send the focused window onto the overlay (floating), or,
--                  if it is on the overlay, back to the focused monitor's
--                  workspace, tiled.
--
-- Floating and translucency are set from window.open / the move bind, not
-- window rules: rules with a workspace match never fire for windows on a
-- special workspace.

local M = {}

local NAME = "overlay"
local WS   = "special:" .. NAME
-- Game windows the overlay follows, by (initial) class.
local GAME_CLASS = "^wow%.exe$"

local function shown_on()
    for _, mon in ipairs(hl.get_monitors()) do
        local sp = mon.active_special_workspace
        if sp and sp.name == WS then
            return mon
        end
    end
end

local function game_monitor()
    for _, w in ipairs(hl.get_windows()) do
        if (w.class or ""):lower():match(GAME_CLASS) and w.monitor then
            return w.monitor
        end
    end
end

-- toggle_special acts on the focused monitor: focus `mon` first, then go
-- back to where focus was unless the overlay was just shown (then it keeps
-- focus, so you can type into it right away).
local function toggle_on(mon, keep_focus)
    local prev = hl.get_active_monitor()
    if prev and prev.name ~= mon.name then
        hl.dispatch(hl.dsp.focus({ monitor = mon.name }))
    end
    hl.dispatch(hl.dsp.workspace.toggle_special(NAME))
    if not keep_focus and prev and prev.name ~= mon.name then
        hl.dispatch(hl.dsp.focus({ monitor = prev.name }))
    end
end

function M.toggle()
    local mon = shown_on()
    if mon then
        toggle_on(mon, false)
    else
        toggle_on(game_monitor() or hl.get_active_monitor(), true)
    end
end

-- Opacity (focused, unfocused) of windows on the overlay.
local OPACITY, OPACITY_INACTIVE = "0.85", "0.7"

local function set_opacity(sel, active, inactive)
    hl.dispatch(hl.dsp.window.set_prop({ prop = "opacity", value = active, window = sel }))
    hl.dispatch(hl.dsp.window.set_prop({ prop = "opacity_inactive", value = inactive, window = sel }))
end

-- A window arriving on the overlay: floating, centred, translucent.
local function adopt(w)
    local sel = "address:" .. w.address
    if not w.floating then
        hl.dispatch(hl.dsp.window.float({ action = "enable", window = sel }))
        pcall(function() hl.dispatch(hl.dsp.window.center({ window = sel })) end)
    end
    pcall(set_opacity, sel, OPACITY, OPACITY_INACTIVE)
end

function M.move()
    local w = hl.get_active_window()
    if not w then
        return
    end
    local sel = "address:" .. w.address
    if w.workspace and w.workspace.name == WS then
        local mon = hl.get_active_monitor()
        hl.dispatch(hl.dsp.window.move({ workspace = mon.active_workspace.name, follow = false, window = sel }))
        hl.dispatch(hl.dsp.window.float({ action = "disable", window = sel }))
        pcall(set_opacity, sel, "1", "1")
    else
        adopt(w)
        hl.dispatch(hl.dsp.window.move({ workspace = WS, follow = false, window = sel }))
    end
end

hl.on("window.open", function(w)
    if w and w.workspace and w.workspace.name == WS then
        adopt(w)
    end
end)

return M
