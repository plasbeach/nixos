hl.config({
    input = {
        -- us + Swiss French, switch with Ctrl+Space
        kb_layout  = "us,ch",
        kb_variant = ",fr",
        kb_options = "grp:ctrl_space_toggle",

        follow_mouse  = 1,
        accel_profile = "flat",
        sensitivity   = 0,
        -- "natural" scrolling everywhere: content follows your fingers / wheel,
        -- like the touchpad on CachyOS. Set both to false for classic scrolling.
        natural_scroll = true,

        touchpad = {
            natural_scroll = true,
            tap_to_click   = true,
            disable_while_typing = true,
        },
    },
})

-- 3 fingers: left/right = workspace, up/down = fullscreen
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "vertical",   action = "fullscreen" })
