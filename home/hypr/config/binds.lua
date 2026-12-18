local v    = require("config.variables")
local mod  = v.mod
local ipc  = v.ipc

local function bind(keys, dispatcher, opts)
    hl.bind(keys, dispatcher, opts)
end
local function exec(cmd) return hl.dsp.exec_cmd(cmd) end
local function noct(cmd) return hl.dsp.exec_cmd(ipc .. cmd) end

-- ── Apps ────────────────────────────────────────────────────────────────────
bind(mod .. " + Return", exec(v.terminal))
bind(mod .. " + E",      exec(v.files))
bind(mod .. " + W",      exec(v.browser))
bind(mod .. " + B",      exec(v.app("firefox")))
bind(mod .. " + T",      exec(v.editor))
bind(mod .. " + C",      exec(v.calculator))
bind("CTRL + SHIFT + Escape", exec(v.sysmon))

-- ── Noctalia ────────────────────────────────────────────────────────────────
bind(mod .. " + Space",       noct("panel-toggle launcher"))
bind(mod .. " + period",      noct("panel-toggle launcher /emo "))
bind(mod .. " + Tab",         noct("window-switcher"))
bind(mod .. " + V",           noct("panel-toggle clipboard"))
bind(mod .. " + A",           noct("panel-toggle control-center"))   -- notifications
bind(mod .. " + X",           noct("panel-toggle control-center system"))
bind(mod .. " + Z",           noct("settings-toggle"))
bind(mod .. " + L",           noct("session lock"))
bind(mod .. " + ALT + C",     noct("panel-toggle session"))
bind(mod .. " + SHIFT + W",   noct("panel-toggle wallpaper"))
bind("Print",                 noct("screenshot-region"))      -- annotate in satty
bind(mod .. " + Print",       noct("screenshot-fullscreen"))
bind(mod .. " + P",           noct("color-pick"))

-- ── Windows ─────────────────────────────────────────────────────────────────
bind(mod .. " + Q",           hl.dsp.window.close())
bind(mod .. " + Escape",      hl.dsp.window.kill())
bind(mod .. " + F",           hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind(mod .. " + D",           hl.dsp.window.fullscreen({ mode = "maximized" }))
bind(mod .. " + ALT + Space", hl.dsp.window.float({ action = "toggle" }))
bind(mod .. " + J",           hl.dsp.layout("togglesplit"))
bind("ALT + Tab",             hl.dsp.window.cycle_next())

for _, dir in ipairs({ "left", "right", "up", "down" }) do
    bind(mod .. " + " .. dir,           hl.dsp.focus({ direction = dir }))
    bind(mod .. " + SHIFT + " .. dir,   hl.dsp.window.move({ direction = dir }))
end

-- Mouse: drag / resize
bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- ── Workspaces ──────────────────────────────────────────────────────────────
for i = 1, 3 do
    bind(mod .. " + ALT + " .. i,   hl.dsp.focus({ workspace = i }))
    bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end
bind(mod .. " + CTRL + left",  hl.dsp.focus({ workspace = "e-1" }))
bind(mod .. " + CTRL + right", hl.dsp.focus({ workspace = "e+1" }))
bind(mod .. " + CTRL + down",  hl.dsp.focus({ workspace = "empty" }))
-- take the active window along to the previous / next workspace
-- (r+1 goes on to a fresh empty workspace instead of wrapping around)
bind(mod .. " + CTRL + SHIFT + left",  hl.dsp.window.move({ workspace = "r-1", follow = true }))
bind(mod .. " + CTRL + SHIFT + right", hl.dsp.window.move({ workspace = "r+1", follow = true }))
bind(mod .. " + mouse_down",   hl.dsp.focus({ workspace = "e+1" }))
bind(mod .. " + mouse_up",     hl.dsp.focus({ workspace = "e-1" }))

-- Scratchpad
bind(mod .. " + S",         hl.dsp.workspace.toggle_special("scratchpad"))
bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:scratchpad" }))

-- ── Screen zoom ─────────────────────────────────────────────────────────────
local function zoom(offset)
    local z = hl.get_config("cursor.zoom_factor") + offset
    if z < 1 then z = 1 end
    if z > 4 then z = 4 end
    hl.config({ cursor = { zoom_factor = z } })
end
bind(mod .. " + equal",  function() zoom(0.5) end)
bind(mod .. " + KP_Add", function() zoom(0.5) end)
bind(mod .. " + minus",  function() zoom(-0.5) end)
bind(mod .. " + KP_Subtract", function() zoom(-0.5) end)

-- ── Media / brightness keys (Noctalia shows the OSD) ────────────────────────
local held = { locked = true, repeating = true }
bind("XF86AudioRaiseVolume",  noct("volume-up"),       held)
bind("XF86AudioLowerVolume",  noct("volume-down"),     held)
bind("XF86AudioMute",         noct("volume-mute"),     { locked = true })
bind("XF86AudioMicMute",      noct("mic-mute"),        { locked = true })
bind("XF86MonBrightnessUp",   noct("brightness-up"),   held)
bind("XF86MonBrightnessDown", noct("brightness-down"), held)
bind("XF86AudioNext",  exec("playerctl next"),       { locked = true })
bind("XF86AudioPrev",  exec("playerctl previous"),   { locked = true })
bind("XF86AudioPlay",  exec("playerctl play-pause"), { locked = true })
bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
