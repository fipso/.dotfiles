-- Per-monitor workspaces. Replaces the hyprsplit plugin with the same layout:
--
--     monitor with Hyprland id N owns workspaces  N*per_monitor + 1 .. N*per_monitor + per_monitor
--
-- so Super+3 means "the 3rd workspace of the focused monitor". The quickshell
-- bar (services/MonitorWorkspaces.qml) and the overview's workspaceMap in
-- ~/nix/nixos/home.nix use the same formula; per_monitor reaches the bar via
-- $HYPR_WS_PER_MONITOR (hypr/environment.lua), the overview's copy has to be
-- kept in sync by hand.
--
-- Every function here returns a closure, so it can be passed straight to
-- hl.bind().

local M = {}

M.per_monitor = 6

local function current_monitor()
    return hl.get_active_monitor() or hl.get_monitor_at_cursor()
end

local function base(mon)
    return mon.id * M.per_monitor
end

-- 1-based slot of the monitor's active workspace inside its block, or nil if
-- it is showing something outside the block (e.g. one inherited on unplug).
local function current_slot(mon)
    local ws = mon.active_workspace
    local id = ws and ws.id
    if not id then
        return nil
    end
    local slot = id - base(mon)
    if slot >= 1 and slot <= M.per_monitor then
        return slot
    end
    return nil
end

-- Resolve a slot spec to an absolute workspace id on `mon`:
--   "3"           slot 3
--   "r+1" "r-1"   next/prev slot, wrapping 6 -> 1 (empty slots included)
--   "+1"  "-1"    next/prev slot, clamped at the ends
function M.resolve(mon, spec)
    spec = tostring(spec)
    local n = M.per_monitor

    local rel, wrap = spec:match("^r([+-]%d+)$"), true
    if not rel then
        rel, wrap = spec:match("^([+-]%d+)$"), false
    end

    local slot
    if rel then
        slot = (current_slot(mon) or 1) + tonumber(rel)
        if wrap then
            slot = (slot - 1) % n + 1
        else
            slot = math.max(1, math.min(n, slot))
        end
    else
        slot = tonumber(spec)
        if not slot then
            return nil
        end
        slot = math.max(1, math.min(n, math.floor(slot)))
    end

    return base(mon) + slot
end

-- Switch the focused monitor to one of its own workspaces. If that workspace
-- currently lives on another monitor (left over from a hotplug), pull it over
-- first instead of jumping to the other screen.
function M.focus(spec)
    return function()
        local mon = current_monitor()
        if not mon then
            return
        end
        local id = M.resolve(mon, spec)
        if not id then
            return
        end
        local name = tostring(id)

        local ws = hl.get_workspace(name)
        if ws and ws.monitor and ws.monitor.id ~= mon.id then
            hl.dispatch(hl.dsp.workspace.move({ workspace = name, monitor = mon.name }))
        end
        hl.dispatch(hl.dsp.focus({ workspace = name }))
    end
end

-- Move the active window to one of the focused monitor's workspaces.
-- follow = false is the old movetoworkspacesilent.
function M.move(spec, follow)
    return function()
        local mon = current_monitor()
        if not mon then
            return
        end
        local id = M.resolve(mon, spec)
        if not id then
            return
        end
        hl.dispatch(hl.dsp.window.move({ workspace = tostring(id), follow = follow ~= false }))
    end
end

-- Hyprland itself knows nothing about the blocks: at startup (and on hotplug)
-- it hands out the lowest free workspace ids, so monitor 1 boots on
-- workspace 2 instead of 7. Windows opened there end up outside every block
-- and become unreachable once you switch away. Put every monitor that is
-- showing a workspace outside its block onto the first slot of its block.
function M.claim_blocks()
    local prev = hl.get_active_monitor()
    for _, mon in ipairs(hl.get_monitors()) do
        if mon.enabled ~= false and not current_slot(mon) then
            local name = tostring(base(mon) + 1)
            local ws = hl.get_workspace(name)
            if ws and ws.monitor and ws.monitor.id ~= mon.id then
                hl.dispatch(hl.dsp.workspace.move({ workspace = name, monitor = mon.name }))
            end
            hl.dispatch(hl.dsp.focus({ monitor = mon.name }))
            hl.dispatch(hl.dsp.focus({ workspace = name }))
        end
    end
    if prev then
        hl.dispatch(hl.dsp.focus({ monitor = prev.name }))
    end
end

hl.on("hyprland.start", M.claim_blocks)
hl.on("monitor.added", M.claim_blocks)
hl.on("config.reloaded", M.claim_blocks)

return M
