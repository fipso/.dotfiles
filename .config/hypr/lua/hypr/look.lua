-- General, decoration, animations, layouts, misc
-- (was config/variables.conf, config/decorations.conf, config/animations.conf).

local c = require("hypr.colors")

hl.config({
    general = {
        gaps_in     = 3,
        gaps_out    = 5,
        border_size = 3,
        col = {
            active_border   = c.lgreen,
            inactive_border = c.mblue,
        },
        layout = "dwindle", -- master|dwindle
        snap = {
            enabled = true,
        },
    },

    decoration = {
        active_opacity = 1,
        -- No dimming behind special workspaces: the overlay (Super+T) sits on
        -- top of the game, which should stay fully visible.
        dim_special    = 0,
        rounding       = 4,
        blur = {
            enabled = false,
        },
        shadow = {
            enabled = true,
        },
    },

    group = {
        col = {
            border_active          = c.dgreen,
            border_inactive        = c.lgreen,
            border_locked_active   = c.mgreen,
            border_locked_inactive = c.dblue,
        },
        groupbar = {
            font_family = "Fira Sans",
            text_color  = c.dblue,
            col = {
                active          = c.dgreen,
                inactive        = c.lgreen,
                locked_active   = c.mgreen,
                locked_inactive = c.dblue,
            },
        },
    },

    misc = {
        font_family           = "Fira Sans",
        splash_font_family    = "Fira Sans",
        disable_hyprland_logo = true,
        col = {
            splash = c.lgreen,
        },
        background_color  = c.dblue,
        enable_swallow    = true,
        swallow_regex     = "^(cachy-browser|firefox|nautilus|nemo|thunar|btrfs-assistant.)$",
        focus_on_activate = true,
        vrr               = 2,
    },

    render = {
        direct_scanout = true,
    },

    dwindle = {
        special_scale_factor = 0.8,
        preserve_split       = true,
    },

    master = {
        new_status           = "master",
        special_scale_factor = 0.8,
    },

    animations = {
        enabled = true,
    },
})

hl.curve("overshot", { type = "bezier", points = { { 0.13, 0.99 }, { 0.29, 1.1 } } })

hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4, bezier = "overshot", style = "slide" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 5, bezier = "default",  style = "popin 80%" })
hl.animation({ leaf = "border",        enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 6, bezier = "overshot", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 6, bezier = "overshot", style = "slidefade 80%" })
