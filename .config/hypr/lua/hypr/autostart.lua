-- Autostart (was config/autostart.conf). hyprland.start fires once per
-- session, i.e. the old exec-once; it does not re-run on config reload.

local d = require("hypr.defaults")

hl.on("hyprland.start", function()
    hl.exec_cmd("swaybg -o '*' -i /home/fipso/pics/win11_bg.jpg -m fill")
    -- quickshell replaces waybar: `bar` is the top bar (config in
    -- ~/nix/nixos/quickshell/bar), `overview` is the Super+Tab overview.
    -- qs-bar restarts the bar if it dies (monitor hotplug can SIGSEGV qs).
    hl.exec_cmd("/home/fipso/dotfiles/.config/hypr/scripts/qs-bar")
    hl.exec_cmd("qs -c overview")
    hl.exec_cmd("fcitx5 -d")
    hl.exec_cmd("mako")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd([[bash -c 'mkfifo /tmp/$HYPRLAND_INSTANCE_SIGNATURE.wob && tail -f /tmp/$HYPRLAND_INSTANCE_SIGNATURE.wob | wob -c ~/.config/hypr/wob.ini']])
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    -- Notes scratchpad on the default special workspace (Super+N).
    -- Own class so rules.lua can float/size it (and so it stays out of the
    -- gtk-single-instance ghostty process).
    hl.exec_cmd("ghostty --class=com.fipso.notes -e nvim ~/notes", { workspace = "special silent" })
    hl.exec_cmd("walker --gapplication-service")

    -- Slow app launch fix
    hl.exec_cmd("systemctl --user import-environment")
    hl.exec_cmd("dbus-update-activation-environment --systemd")

    -- Idle
    hl.exec_cmd(d.idlehandler)
end)
