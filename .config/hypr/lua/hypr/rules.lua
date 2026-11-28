-- Window, workspace and layer rules (was config/windowrules.conf).

local c = require("hypr.colors")

-- Ignore client maximize requests. Hyprland 0.55+ honours them for tiled
-- windows, and kitty/ghostty ask on map, so every new window opened
-- maximized over the existing ones. (0.54 effectively ignored them; this rule
-- is also in Hyprland's own example config.)
hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

local function float(name, match)
    hl.window_rule({ name = name, match = match, float = true })
end

-- Float necessary windows
float("float-pavucontrol",   { class = "^(org.pulseaudio.pavucontrol)" })
float("float-pip",           { class = "^()$", title = "^(Picture in picture)$" })
float("float-save-file",     { class = "^()$", title = "^(Save File)$" })
float("float-open-file",     { class = "^()$", title = "^(Open File)$" })
float("float-librewolf-pip", { class = "^(LibreWolf)$", title = "^(Picture-in-Picture)$" })
float("float-blueman",       { class = "^(blueman-manager)$" })
float("float-xdg-portal",    { class = "^(xdg-desktop-portal-gtk|xdg-desktop-portal-kde|xdg-desktop-portal-hyprland)(.*)$" })
float("float-polkit",        { class = "^(polkit-gnome-authentication-agent-1|hyprpolkitagent|org.org.kde.polkit-kde-authentication-agent-1)(.*)$" })
float("float-cachyos-hello", { class = "^(CachyOSHello)$" })
float("float-zenity",        { class = "^(zenity)$" })
float("float-steam-updater", { class = "^()$", title = "^(Steam - Self Updater)$" })

-- Opacity
hl.window_rule({ name = "opacity-filemanager", match = { class = "^(thunar|nemo)$" },                opacity = 0.92 })
hl.window_rule({ name = "opacity-discord",     match = { class = "^(discord|armcord|webcord)$" },    opacity = 0.96 })
hl.window_rule({ name = "opacity-messaging",   match = { title = "^(QQ|Telegram)$" },                opacity = 0.95 })
hl.window_rule({ name = "opacity-netease",     match = { title = "^(NetEase Cloud Music Gtk4)$" },   opacity = 0.95 })

-- General
hl.window_rule({
    name  = "pip-window",
    match = { title = "^(Picture-in-Picture)$" },
    float = true,
    size  = "960 540",
    -- was `move = 25%-`, which the 0.55+ rule parser rejects
    center = true,
})
-- Notes scratchpad (Super+N): small centered float. It used to get its inset
-- from dwindle.special_scale_factor, which 0.57 no longer applies.
hl.window_rule({
    name   = "notes-scratchpad",
    match  = { class = "^(com\\.fipso\\.notes)$" },
    float  = true,
    size   = "monitor_w*0.4 monitor_h*0.6",
    center = true,
})
hl.window_rule({
    name  = "media-float",
    match = { title = "^(imv|mpv|danmufloat|termfloat|nemo|ncmpcpp)$" },
    float = true,
    size  = "960 540",
    -- was `move = 25%-`, which the 0.55+ rule parser rejects
    center = true,
})
hl.window_rule({ name = "danmu-pin",          match = { title = "^(danmufloat)$" },          pin = true })
hl.window_rule({ name = "float-rounding",     match = { title = "^(danmufloat|termfloat)$" }, rounding = 5 })
hl.window_rule({ name = "terminal-animation", match = { class = "^(kitty|Alacritty)$" },      animation = "slide right" })
hl.window_rule({ name = "firefox-noblur",     match = { class = "^(org.mozilla.firefox)$" },  no_blur = true })

-- Decorations for floating / tiling windows on workspaces 1 to 10
hl.window_rule({
    name         = "floating-decorations",
    match        = { float = true, workspace = "w[fv1-10]" },
    border_size  = 2,
    border_color = c.lblue,
    rounding     = 8,
})
hl.window_rule({
    name        = "tiling-decorations",
    match       = { float = false, workspace = "f[1-10]" },
    border_size = 3,
    rounding    = 4,
})

-- Workspace rules: smart gaps
hl.workspace_rule({ workspace = "w[tv1-10]", gaps_out = 5, gaps_in = 3 })
hl.workspace_rule({ workspace = "f[1]",      gaps_out = 5, gaps_in = 3 })

-- Layer rules
hl.layer_rule({ name = "logout-animation",     match = { namespace = "logout_dialog" },        animation = "slide top" })
hl.layer_rule({ name = "bar-animation",        match = { namespace = "quickshell:bar" },       animation = "slide down" })
hl.layer_rule({ name = "overview-blur",        match = { namespace = "quickshell:overview" },  blur = true })
hl.layer_rule({ name = "overview-ignorealpha", match = { namespace = "quickshell:overview" },  ignore_alpha = 0.2 })
hl.layer_rule({ name = "wallpaper-animation",  match = { namespace = "wallpaper" },            animation = "fade 50%" })
