require("modules.binds")
require("modules.autostart")
require("modules.monitors")
require("modules.env")
require("modules.decorations")

hl.config({
    input = {
        kb_options = "ctrl:nocaps",

        touchpad = {
            natural_scroll       = true,
            clickfinger_behavior = true,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    name = "fix-xwayland-drags",
    match = { class = ".*", title = ".*", xwayland = true },
    float = true,
    -- Steam games need keyboard focus even when this drag rule matches.
    no_focus = false,
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

hl.window_rule({
    name         = "ulauncher-border",
    match        = { class = "ulauncher" },

    border_size  = 0,
    border_color = { colors = { "#8a5a2bee" }, angle = 45 },
})
