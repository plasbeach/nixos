local v    = require("config.variables")
local mod  = v.mod
local sh   = v.shell

local function bind(keys, dispatcher, opts)
    hl.bind(keys, dispatcher, opts)
end
local function exec(cmd) return hl.dsp.exec_cmd(cmd) end

-- ── Apps ────────────────────────────────────────────────────────────────────
bind(mod .. " + Return", exec(v.terminal))
bind(mod .. " + E",      exec(v.files))
bind(mod .. " + W",      exec(v.browser))
bind(mod .. " + B",      exec(v.app("firefox")))
bind(mod .. " + T",      exec(v.editor))
bind(mod .. " + C",      exec(v.calculator))
bind("CTRL + SHIFT + Escape", exec(v.sysmon))

-- ── Desktop shell (commands in variables.lua) ───────────────────────────────────
bind(mod .. " + Space",       exec(sh.launcher))
bind(mod .. " + period",      exec(sh.emoji))
bind(mod .. " + Tab",         exec(sh.windows))
bind(mod .. " + V",           exec(sh.clipboard))
bind(mod .. " + A",           exec(sh.control_center))   -- notifications
bind(mod .. " + X",           exec(sh.system))
bind(mod .. " + Z",           exec(sh.settings))
bind(mod .. " + H",           exec(sh.bar))              -- hide / show the bar
bind(mod .. " + L",           exec(sh.lock))
bind(mod .. " + ALT + C",     exec(sh.session))
bind(mod .. " + SHIFT + W",   exec(sh.wallpaper))
bind(mod .. " + F",           exec(sh.fractal))          -- its options
bind("Print",                 exec(sh.screenshot))      -- annotate in satty
bind(mod .. " + SHIFT + P",   exec(sh.screenshot))      -- same, for keyboards without Print
bind(mod .. " + Print",       exec(sh.screenshot_full))
bind(mod .. " + P",           exec(sh.color_pick))
bind(mod .. " + R",           exec(sh.record))          -- pick an area; again to stop
bind(mod .. " + SHIFT + R",   exec(sh.record_full))
bind(mod .. " + O",           exec(sh.ocr))             -- copy text from the screen

-- ── Windows ─────────────────────────────────────────────────────────────────
bind(mod .. " + Q",           hl.dsp.window.close())
bind(mod .. " + Escape",      hl.dsp.window.kill())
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
-- previous / next workspace, always on the screen you are on: r skips the ones of
-- the other screens, and r+1 goes on to a fresh empty one instead of wrapping around
bind(mod .. " + CTRL + left",  hl.dsp.focus({ workspace = "r-1" }))
bind(mod .. " + CTRL + right", hl.dsp.focus({ workspace = "r+1" }))
bind(mod .. " + CTRL + down",  hl.dsp.focus({ workspace = "emptym", on_current_monitor = true }))
-- take the active window along
bind(mod .. " + CTRL + SHIFT + left",  hl.dsp.window.move({ workspace = "r-1", follow = true }))
bind(mod .. " + CTRL + SHIFT + right", hl.dsp.window.move({ workspace = "r+1", follow = true }))
bind(mod .. " + mouse_down",   hl.dsp.focus({ workspace = "r+1" }))
bind(mod .. " + mouse_up",     hl.dsp.focus({ workspace = "r-1" }))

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

-- ── Media / brightness keys (the shell shows the OSD) ────────────────────────
local held = { locked = true, repeating = true }
bind("XF86AudioRaiseVolume",  exec(sh.volume_up),       held)
bind("XF86AudioLowerVolume",  exec(sh.volume_down),     held)
bind("XF86AudioMute",         exec(sh.volume_mute),     { locked = true })
bind("XF86AudioMicMute",      exec(sh.mic_mute),        { locked = true })
bind("XF86MonBrightnessUp",   exec(sh.brightness_up),   held)
bind("XF86MonBrightnessDown", exec(sh.brightness_down), held)
bind("XF86AudioNext",  exec("playerctl next"),       { locked = true })
bind("XF86AudioPrev",  exec("playerctl previous"),   { locked = true })
bind("XF86AudioPlay",  exec("playerctl play-pause"), { locked = true })
bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
