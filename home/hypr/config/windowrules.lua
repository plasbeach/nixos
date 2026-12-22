-- Ignore maximize requests from apps
hl.window_rule({
    name  = "suppress-maximize",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Picture-in-Picture: float and pin
hl.window_rule({
    name  = "pip",
    match = { title = "^(Picture-in-Picture|Picture in picture)$" },
    float = true,
    pin   = true,
})

-- Always fully opaque: browser, terminals (they have their own opacity), video
hl.window_rule({
    name  = "opaque-apps",
    match = { class = "^(firefox|kitty|Alacritty|vlc|mpv|org.qview.qView)$" },
    opacity = "1.0 override 1.0 override",
})

-- Small tools and dialogs float
hl.window_rule({
    name  = "float-tools",
    match = { class = "^(org.gnome.Calculator|gnome-calculator|org.pulseaudio.pavucontrol|pavucontrol|qt5ct|qt6ct|nwg-look|nm-connection-editor|xdg-desktop-portal-gtk|org.kde.ark)$" },
    float = true,
})
hl.window_rule({
    name  = "float-dialogs",
    match = { title = "^(Open File|Open Folder|Save As|Save File|File Upload|Choose Files|Select a File|Confirm.*|Authentication Required)(.*)$" },
    float = true,
})
-- Mandelbulb3D: one program made of many small tool windows
hl.window_rule({
    name  = "float-mandelbulb3d",
    match = { class = "^(mandelbulb3d.exe)$" },
    float = true,
})
hl.window_rule({
    name  = "float-modal",
    match = { modal = true },
    float = true,
})

-- Noctalia settings window: floating, 70% of the screen
hl.window_rule({
    name  = "noctalia-settings",
    match = { class = "^dev.noctalia.Noctalia$" },
    float = true,
    size  = "monitor_w*0.7 monitor_h*0.7",
    center = true,
})

-- Fix XWayland drag issues
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
