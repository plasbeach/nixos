-- Border colours follow the Noctalia colour profile you pick.
-- Noctalia's hyprland template writes ~/.config/hypr/noctalia.lua whenever the
-- theme changes; until it exists, fall back to the default plasbeach profile
-- (assets/palettes/plasbeach.json).
local ok, noctalia = pcall(function() return require("noctalia") end)
local c = (ok and type(noctalia) == "table" and noctalia.colors) or {}

return {
    accent  = c.secondary or "rgb(7c4dff)",
    link    = c.primary   or "rgb(b08cff)",
    border  = "rgb(3d2f63)",
}
