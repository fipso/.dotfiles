-- Monitors.
--
-- ~/.config/hypr/monitors.conf stays in hyprlang `monitor=` syntax because it
-- is per-machine state, not dotfiles: nwg-displays writes it, and the
-- quickshell Displays widget reads its `# on: NAME,...` lines to know how to
-- re-enable an output that is off by default (the LG TV on x570). This module
-- parses those lines into hl.monitor() calls.
--
-- Accepted line forms (same as hyprlang):
--   monitor=NAME,disable
--   monitor=NAME,MODE,POSITION,SCALE[,key,value ...]   e.g. ,transform,1 ,vrr,1
--
-- Unlike the old `source =`, edits to monitors.conf are not picked up live;
-- run `hyprctl reload` after changing it.

local M = {}

local function trim(s)
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Turn "NAME,MODE,POS,SCALE[,k,v...]" into an hl.monitor() table.
function M.parse_rule(rule)
    local f = {}
    for part in (rule .. ","):gmatch("([^,]*),") do
        f[#f + 1] = trim(part)
    end
    if #f == 0 then
        return nil
    end

    local t = { output = f[1] }
    if f[2] == "disable" or f[2] == "disabled" then
        t.disabled = true
        return t
    end

    t.mode     = (f[2] ~= nil and f[2] ~= "") and f[2] or "preferred"
    t.position = (f[3] ~= nil and f[3] ~= "") and f[3] or "auto"
    t.scale    = (f[4] ~= nil and f[4] ~= "") and f[4] or "auto"

    local i = 5
    while f[i] ~= nil and f[i + 1] ~= nil do
        t[f[i]] = tonumber(f[i + 1]) or f[i + 1]
        i = i + 2
    end
    return t
end

-- Runtime on/off overrides from the quickshell Displays widget, one
-- "NAME on|off" per line. Lives in $XDG_RUNTIME_DIR, so it survives
-- `hyprctl reload` (e.g. the auto-reload after a nixos-rebuild switch, which
-- used to switch the TV back off under you) but not a new login.
function M.read_state()
    local state = {}
    local dir = os.getenv("XDG_RUNTIME_DIR")
    if not dir then
        return state
    end
    local fh = io.open(dir .. "/hypr-monitor-state", "r")
    if not fh then
        return state
    end
    for line in fh:lines() do
        local name, v = line:match("^%s*(%S+)%s+(%S+)%s*$")
        if name then
            state[name] = v
        end
    end
    fh:close()
    return state
end

function M.load_file(path)
    local fh = io.open(path, "r")
    if not fh then
        return false
    end
    local rules, on_rules, order = {}, {}, {}
    for line in fh:lines() do
        local on = line:match("^%s*#%s*on:%s*(.-)%s*$")
        local rule = on or line:match("^%s*monitor%s*=%s*(.-)%s*$")
        if rule and rule ~= "" then
            local name = trim(rule:match("^([^,]*)") or "")
            if on then
                on_rules[name] = rule
            else
                if rules[name] == nil then
                    order[#order + 1] = name
                end
                rules[name] = rule
            end
        end
    end
    fh:close()

    local state = M.read_state()
    for _, name in ipairs(order) do
        local t = M.parse_rule(rules[name])
        if t then
            if state[name] == "off" then
                t = { output = name, disabled = true }
            elseif state[name] == "on" and t.disabled and on_rules[name] then
                t = M.parse_rule(on_rules[name])
            end
            hl.monitor(t)
        end
    end
    return true
end

-- Catch-all for anything not listed (and for machines without monitors.conf).
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

M.load_file((os.getenv("HOME") or "") .. "/.config/hypr/monitors.conf")

return M
