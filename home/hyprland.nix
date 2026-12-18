# Hyprland itself comes from modules/desktop.nix (programs.hyprland + UWSM).
# Here we only ship the Lua config files and the UWSM environment.
{ pkgs, ... }:

{
  xdg.configFile = {
    "hypr/hyprland.lua".source = ./hypr/hyprland.lua;
    "hypr/config".source = ./hypr/config;

    # Same as ~/.config/uwsm/env on CachyOS
    "uwsm/env".text = ''
      export QT_QPA_PLATFORM="wayland;xcb"
      export QT_QPA_PLATFORMTHEME=kde # Dolphin & co. follow kdeglobals (see modules/desktop.nix)
      export ELECTRON_OZONE_PLATFORM_HINT=auto
      export BROWSER=firefox
      export TERMINAL=kitty
      export XCURSOR_THEME=Bibata-Modern-Ice
      export XCURSOR_SIZE=24
    '';
  };

  home.packages = with pkgs; [
    hyprpicker
    satty
    playerctl
    wl-clipboard
  ];
}
