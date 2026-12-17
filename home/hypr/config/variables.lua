-- Shared values, used by the other modules via require("config.variables").
-- Apps are launched through UWSM so they get their own systemd scope.
local function app(cmd)
    return "uwsm app -- " .. cmd
end

return {
    mod        = "SUPER",
    app        = app,
    terminal   = app("kitty"),
    files      = app("dolphin"),
    browser    = app("firefox"),
    editor     = app("gnome-text-editor"),
    calculator = app("gnome-calculator"),
    sysmon     = app("kitty -e btop"),
    ipc        = "noctalia msg ",
}
