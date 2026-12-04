hl.config({
    general = {
        gaps_out    = { top = 8, right = 12, bottom = 12, left = 12 },
        border_size = 2,

        col = {
            active_border   = { colors = { "#cbb79eaa" } },
            inactive_border = "#45403a70",
        },

        layout = "master",
    },

    decoration = {
        rounding = 10,

        shadow = {
            range = 6,
            color = 0x6610130f,
        },

        blur = {
            size   = 4,
            passes = 2,
        },
    },
})

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.curve("easy", { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

hl.animation({ leaf = "global", enabled = false, speed = 0.5, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 0.5, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 0.5, spring = "easy" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 0.5, spring = "easy", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 0.5, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = false, speed = 0.5, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = false, speed = 0.5, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 0.5, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 0.5, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 0.5, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 0.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 0.5, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 0.5, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 0.5, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 0.5, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 0.5, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 0.5, bezier = "quick" })
