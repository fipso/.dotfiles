-- Environment (was config/environment.conf). The third argument `true` is the
-- old `envd`: also export the variable to systemd/D-Bus activation.

hl.env("HYPRCURSOR_SIZE", "24", true)
hl.env("XCURSOR_SIZE", "24", true)
hl.env("QT_CURSOR_SIZE", "24", true)
-- Cursor theme name -- needed for Chrome to show the pointer (hand) cursor on
-- links. Installed via home.pointerCursor in nix/nixos/home.nix.
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic", true)
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic", true)
-- NOTE: still deliberately no *global* GDK_SCALE. It is a single number, but
-- the machines run monitors at different scales and XWayland exposes one X
-- screen to every client, so there is no value that is right everywhere.
-- Scale is set per app instead, on the XWayland clients that need it (see
-- orca-slicer in nix/nixos/home.nix).
hl.env("QT_SCALE_FACTOR", "1", true)

-- Workspaces per monitor, for the quickshell bar (inherited by everything
-- Hyprland spawns). Single source of truth is hypr/workspaces.lua.
hl.env("HYPR_WS_PER_MONITOR", tostring(require("hypr.workspaces").per_monitor))

hl.config({
    xwayland = {
        -- Hyprland stops rendering XWayland clients at logical size and
        -- upscaling them (that upscale made Orca Slicer's text blurry on the
        -- scaled monitors). An app carries its own scale exactly once.
        -- Trade-off: XWayland apps without their own GDK_SCALE render 1:1 and
        -- look small on scaled monitors -- wrap them like orca-slicer.
        force_zero_scaling = true,
    },
})
