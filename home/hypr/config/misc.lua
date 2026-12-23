hl.config({
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        enable_swallow          = true,
        swallow_regex           = "^(kitty|Alacritty)$",
        vrr                     = 3,
        -- Apps open on the workspace they were launched from, even if you
        -- switched away while they loaded (first window only, up to 60 s).
        initial_workspace_tracking      = 1,
        initial_workspace_token_timeout = 60,
        -- If the lock screen crashes, a new one may take over (it restarts
        -- by itself, the screen stays locked meanwhile).
        allow_session_lock_restore = true,
    },

    -- Software cursor: with the Intel GPU the hardware cursor stays invisible
    -- after the screen is turned back on (idle screen-off / DPMS).
    cursor = {
        no_hardware_cursors = 1,
    },

    render = {
        direct_scanout = true,
        -- When a window shrinks, the app redraws at its new size before the
        -- animation is over. Scale that picture over the space still left,
        -- instead of smearing the pixels of its edges.
        expand_undersized_textures = false,
    },

    xwayland = {
        force_zero_scaling = true,
    },

    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },
})
