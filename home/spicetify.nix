# Spotify + spicetify with the plasbeach theme (assets/spicetify/plasbeach, same as
# themes/spicetify in the plasbeach repo): Gothic Terminal on headings and the
# now-playing title (embedded in user.css), glow, CRT scanlines.
{
  inputs,
  lib,
  pkgs,
  osConfig,
  ...
}:

let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [ inputs.spicetify-nix.homeManagerModules.default ];

  programs.spicetify = lib.mkIf osConfig.features.spotify {
    enable = true;
    theme = {
      name = "plasbeach";
      src = ../assets/spicetify/plasbeach;
      injectCss = true;
      replaceColors = true;
      overwriteAssets = false;
    };
    # Native Wayland. Without it Spotify falls back to X11 and only starts
    # from a terminal (which has DISPLAY), not from the launcher.
    wayland = true;
    # plasbeach default profile (assets/palettes/plasbeach.json)
    customColorScheme = {
      text = "ece8f4";
      subtext = "a99cc9";
      main = "0b0616";
      main-elevated = "1a1230";
      highlight = "2a1d4a";
      highlight-elevated = "3d2f63";
      sidebar = "120b22";
      player = "1a1230";
      card = "1a1230";
      shadow = "000000";
      selected-row = "9d5cff";
      button = "6a2bff";
      button-active = "9d5cff";
      button-disabled = "3d2f63";
      tab-active = "2a1d4a";
      notification = "6a2bff";
      notification-error = "ff2e7e";
      misc = "3d2f63";
      scanline = "06030c";
    };
    enabledExtensions = with spicePkgs.extensions; [
      shuffle
      hidePodcasts
    ];
  };

  home.packages = lib.optional osConfig.features.spotify pkgs.spotify-player;
}
