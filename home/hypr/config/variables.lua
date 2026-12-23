-- Shared values, used by the other modules via require("config.variables").
-- Apps are launched through UWSM so they get their own systemd scope.
local function app(cmd)
    return "uwsm app -- " .. cmd
end

-- What the keybinds ask the desktop shell to do. ~/.config/hypr/shell.lua says
-- which one is installed (desktop.shell in hosts/<name>/default.nix).
local shells = {
    beach = {
        launcher        = "beach toggle launcher",
        emoji           = "beach toggle launcher '/emo '",
        windows         = "beach toggle windows",
        desktops        = "beach toggle desktops",
        clipboard       = "beach toggle clipboard",
        control_center  = "beach toggle control-center",
        system          = "beach toggle control-center system",
        settings        = "beach toggle settings",
        session         = "beach toggle session",
        wallpaper       = "beach toggle wallpaper",
        fractal         = "beach toggle fractal",
        bar             = "beach bar",
        lock            = "beach lock",
        screenshot      = "beach screenshot region",
        screenshot_full = "beach screenshot full",
        color_pick      = "beach color",
        record          = "beach record region",
        record_full     = "beach record full",
        ocr             = "beach ocr",
        volume_up       = "beach volume +0.05",
        volume_down     = "beach volume -0.05",
        volume_mute     = "beach mute",
        mic_mute        = "beach mic",
        brightness_up   = "beach brightness +0.05",
        brightness_down = "beach brightness -0.05",
    },
    noctalia = {
        launcher        = "noctalia msg panel-toggle launcher",
        emoji           = "noctalia msg panel-toggle launcher /emo ",
        windows         = "noctalia msg window-switcher",
        desktops        = "noctalia msg window-switcher", -- it has no desktop menu
        clipboard       = "noctalia msg panel-toggle clipboard",
        control_center  = "noctalia msg panel-toggle control-center",
        system          = "noctalia msg panel-toggle control-center system",
        settings        = "noctalia msg settings-toggle",
        session         = "noctalia msg panel-toggle session",
        wallpaper       = "noctalia msg panel-toggle wallpaper",
        fractal         = "noctalia msg panel-toggle wallpaper", -- it has no fractal
        bar             = "noctalia msg bar-toggle",
        lock            = "noctalia msg session lock",
        screenshot      = "noctalia msg screenshot-region",
        screenshot_full = "noctalia msg screenshot-fullscreen",
        color_pick      = "noctalia msg color-pick",
        record          = "noctalia msg screenshot-region", -- it can't record or read text
        record_full     = "noctalia msg screenshot-fullscreen",
        ocr             = "noctalia msg screenshot-region",
        volume_up       = "noctalia msg volume-up",
        volume_down     = "noctalia msg volume-down",
        volume_mute     = "noctalia msg volume-mute",
        mic_mute        = "noctalia msg mic-mute",
        brightness_up   = "noctalia msg brightness-up",
        brightness_down = "noctalia msg brightness-down",
    },
}
local ok, shell_name = pcall(function() return require("shell") end)
if not ok or not shells[shell_name] then shell_name = "beach" end

return {
    mod        = "SUPER",
    app        = app,
    terminal   = app("kitty"),
    files      = app("dolphin"),
    browser    = app("firefox"),
    editor     = app("gnome-text-editor"),
    calculator = app("gnome-calculator"),
    sysmon     = app("kitty -e btop"),
    shell_name = shell_name,
    shell      = shells[shell_name],
}
