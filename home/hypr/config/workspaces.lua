-- 3 persistent workspaces (shown as pills in the Noctalia bar)
for i = 1, 3 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "eDP-1", persistent = true })
end

-- Gaming workspace: Steam and gamescope go here, fullscreen
hl.window_rule({
    name  = "gaming-steam",
    match = { class = "^(steam|steam_app_.*|gamescope)$" },
    workspace = "name:gaming",
})
hl.window_rule({
    name  = "gaming-fullscreen",
    match = { class = "^(steam_app_.*|gamescope)$" },
    fullscreen = true,
})
