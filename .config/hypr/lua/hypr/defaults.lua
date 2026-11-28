-- Programs used by autostart and keybinds (was config/defaults.conf).
return {
    applauncher = "walker",
    terminal    = "ghostty",
    idlehandler = "swayidle -w timeout 300 'swaylock -f -c 000000' before-sleep 'swaylock -f -c 000000'",
    capturing   = 'grim -g "$(slurp)" - | wl-copy',
}
