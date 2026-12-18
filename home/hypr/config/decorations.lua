local colors = require("config.colors")

hl.config({
    general = {
        gaps_in     = 3,
        gaps_out    = 8,
        border_size = 2,
        col = {
            active_border   = { colors = { colors.link, colors.accent }, angle = 45 },
            inactive_border = colors.border,
        },
        resize_on_border = true,
        layout = "dwindle",
    },

    decoration = {
        rounding         = 10,
        rounding_power   = 2,
        active_opacity   = 0.95,
        inactive_opacity = 0.85,
        dim_special      = 0.3,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled  = true,
            size     = 5,
            passes   = 4,
            xray     = true,
            vibrancy = 0.1696,
        },
    },

    dwindle = {
        preserve_split = true,
    },
})
