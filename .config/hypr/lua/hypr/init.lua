-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃           CachyOS Hyprland Configuration (Lua, 0.55+)       ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
--
-- Loaded from the Home Manager generated ~/.config/hypr/hyprland.lua, which
-- puts this directory on package.path and calls require("hypr"). Every
-- module below is require()d, so Hyprland tracks the files and live-reloads
-- on save, same as the old `source =` lines did.
--
-- The hyprlang files one directory up (hyprland.conf, config/*.conf) are the
-- pre-0.55 config. They are kept only so booting an older NixOS generation
-- (Hyprland 0.54) still finds its config; nothing here reads them.

require("hypr.environment")
require("hypr.monitors")
require("hypr.look")
require("hypr.input")
require("hypr.autostart")
require("hypr.overlay")
require("hypr.keybinds")
require("hypr.rules")
