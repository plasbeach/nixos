hl.config({ animations = { enabled = true } })

hl.curve("quick", { type = "bezier", points = { {0.15, 0}, {0.1, 1} } })
hl.curve("easy",  { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global",            enabled = true, speed = 10,   bezier = "quick" })
hl.animation({ leaf = "windows",           enabled = true, speed = 4.79, spring = "easy", style = "slide" })
hl.animation({ leaf = "windowsOut",        enabled = true, speed = 2,    bezier = "quick", style = "slide" })
hl.animation({ leaf = "fade",              enabled = true, speed = 3,    bezier = "quick" })
hl.animation({ leaf = "workspaces",        enabled = true, speed = 5,    bezier = "quick", style = "slide" })
hl.animation({ leaf = "specialWorkspace",  enabled = true, speed = 5,    bezier = "quick", style = "slidevert" })

-- The desktop shell animates its own surfaces; Hyprland's layer animations on top
-- of them cause glitches.
local shell_surfaces = "^(beach-(bar|notification|panel|osd)|noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher))$"
hl.layer_rule({
    name  = "shell-no-anim",
    match = { namespace = shell_surfaces },
    no_anim = true,
})

hl.layer_rule({
    name  = "shell-blur",
    -- not beach-bar: it is opaque, and with the moving fractal behind it the whole
    -- screen would be blurred again on every frame
    match = { namespace = shell_surfaces:gsub("%(bar|", "(", 1) },
    ignore_alpha = 0.5,
    blur         = true,
    blur_popups  = true,
})
