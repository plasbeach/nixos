hl.config({
    input = {
        -- us + Swiss French, switch with Ctrl+Space
        kb_layout  = "us,ch",
        kb_variant = ",fr",
        kb_options = "grp:ctrl_space_toggle",

        follow_mouse  = 1,
        accel_profile = "flat",
        sensitivity   = 0,

        touchpad = {
            natural_scroll = false, -- classic direction, same as a mouse wheel
            tap_to_click   = true,
            disable_while_typing = true,
        },
    },
})

-- 3 fingers: left/right = workspace, up = fullscreen on, down = fullscreen off
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "up", action = function()
    hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen", action = "set" }))
end })
hl.gesture({ fingers = 3, direction = "down", action = function()
    hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen", action = "unset" }))
end })
