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

function M.load_file(path)
    local fh = io.open(path, "r")
    if not fh then
        return false
    end
    for line in fh:lines() do
        local rule = line:match("^%s*monitor%s*=%s*(.-)%s*$")
        if rule and rule ~= "" then
            local t = M.parse_rule(rule)
            if t then
                hl.monitor(t)
            end
        end
    end
    fh:close()
    return true
end

-- Catch-all for anything not listed (and for machines without monitors.conf).
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

M.load_file((os.getenv("HOME") or "") .. "/.config/hypr/monitors.conf")

return M
