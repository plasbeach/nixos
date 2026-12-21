# Hyprland itself comes from modules/desktop.nix (programs.hyprland + UWSM).
# Here we only ship the Lua config files and the UWSM environment.
{ pkgs, ... }:

let
  # Starts an app through Hyprland (and UWSM) instead of directly, so Hyprland
  # remembers the workspace it was launched from and opens the window there,
  # even if you switched workspace while it was loading. Used by Noctalia's
  # launcher (shell.launch_apps_custom_command in home/noctalia.nix).
  hypr-launch = pkgs.writeShellScriptBin "hypr-launch" ''
    [ $# -gt 0 ] || { echo "usage: hypr-launch <command> [args...]" >&2; exit 1; }
    cmd="uwsm app --$(printf ' %q' "$@")"
    exec hyprctl dispatch "hl.dsp.exec_cmd([==[$cmd]==])"
  '';
in
{
  xdg.configFile = {
    "hypr/hyprland.lua".source = ./hypr/hyprland.lua;
    "hypr/config".source = ./hypr/config;

    # Session environment, read by UWSM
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
    hypr-launch
    hyprpicker
    satty
    playerctl
    wl-clipboard
  ];
}
