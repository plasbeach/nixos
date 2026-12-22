# Hyprland itself comes from modules/desktop.nix (programs.hyprland + UWSM).
# Here we only ship the Lua config files and the UWSM environment.
{
  lib,
  pkgs,
  osConfig,
  ...
}:

let
  # default cursor, see home/theming.nix
  cursor = (lib.importJSON ./beach-shell/config.json).cursor;

  # Starts an app through Hyprland (and UWSM) instead of directly, so Hyprland
  # remembers the workspace it was launched from and opens the window there,
  # even if you switched workspace while it was loading. Used by the launcher.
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
    # which desktop shell the keybinds and border colours belong to
    "hypr/shell.lua".text = ''
      return "${osConfig.desktop.shell}"
    '';

    # Session environment, read by UWSM
    "uwsm/env".text = ''
      export QT_QPA_PLATFORM="wayland;xcb"
      export QT_QPA_PLATFORMTHEME=kde # Dolphin & co. follow kdeglobals (see modules/desktop.nix)
      export ELECTRON_OZONE_PLATFORM_HINT=auto
      export BROWSER=firefox
      export TERMINAL=kitty
      export XCURSOR_THEME=${cursor.theme} HYPRCURSOR_THEME=${cursor.theme}
      export XCURSOR_SIZE=${toString cursor.size} HYPRCURSOR_SIZE=${toString cursor.size}
    ''
    + lib.optionalString (osConfig.desktop.shell == "beach") ''
      # the cursor picked in the settings (written by beach-cursor)
      cursor_env="''${XDG_STATE_HOME:-$HOME/.local/state}/beach-shell/cursor.env"
      if [ -r "$cursor_env" ]; then . "$cursor_env"; fi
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
