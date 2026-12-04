-- Input (was config/input.conf, plus the binds {} block from keybinds.conf).

hl.config({
    input = {
        follow_mouse                = 1, -- 0|1|2|3
        -- A special workspace holding only floating windows (the overlay,
        -- overlay.lua; the notes scratchpad) doesn't block clicking/focusing
        -- the regular workspace underneath.
        special_fallthrough         = true,
        float_switch_override_focus = 2,
        kb_layout                   = "eu,us",
        force_no_accel              = 0,
        accel_profile               = "adaptive",
        scroll_factor               = 0.3,
        touchpad = {
            scroll_factor = 0.5,
        },
    },

    binds = {
        allow_workspace_cycles            = 1,
        workspace_back_and_forth          = 1,
        workspace_center_on               = 1,
        movefocus_cycles_fullscreen       = true,
        window_direction_monitor_fallback = true,
    },
})

hl.device({
    name        = "tpps/2-elan-trackpoint",
    sensitivity = -0.35,
})
