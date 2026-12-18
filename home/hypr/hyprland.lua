-- Hyprland config (Lua, Hyprland >= 0.55), ported from the CachyOS setup.
-- Managed by home-manager: edit the files in the nixos repo under home/hypr/.
-- Each require() runs in its own scope, so an error in one module doesn't
-- stop the others from loading.

require("config.environment")
require("config.monitors")
-- config.colors picks up require("noctalia") (border colours from the Noctalia theme)
require("config.colors")
require("config.decorations")
require("config.animations")
require("config.inputs")
require("config.misc")
require("config.workspaces")
require("config.windowrules")
require("config.binds")
require("config.autostart")
