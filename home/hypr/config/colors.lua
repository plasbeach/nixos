-- Border colours follow the colour profile you pick. The desktop shell writes
-- them to ~/.config/hypr/<shell>.lua; until that exists, fall back to the
-- default plasbeach profile (assets/palettes/plasbeach.json).
local shell  = require("config.variables").shell_name
local ok, theme = pcall(function() return require(shell) end)
local c = (ok and type(theme) == "table" and theme.colors) or {}

return {
    accent  = c.secondary or "rgb(6a2bff)",
    link    = c.primary   or "rgb(9d5cff)",
    border  = c.outline_variant or "rgb(3d2f63)",
}
