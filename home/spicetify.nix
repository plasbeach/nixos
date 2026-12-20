# Spotify + spicetify, Sleek theme recoloured with the plasbeach palette.
{ inputs, pkgs, ... }:

let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [ inputs.spicetify-nix.homeManagerModules.default ];

  programs.spicetify = {
    enable = true;
    theme = spicePkgs.themes.sleek;
    # Native Wayland. Without it Spotify falls back to X11 and only starts
    # from a terminal (which has DISPLAY), not from the launcher.
    wayland = true;
    # plasbeach palette (dark, matches the plasbeach Firefox theme)
    customColorScheme = {
      text = "ece8f4";
      subtext = "a99cc9";
      main = "0b0616";
      sidebar = "120b22";
      player = "1a1230";
      card = "1a1230";
      shadow = "000000";
      selected-row = "9d5cff";
      button = "9d5cff";
      button-active = "d4c2ff";
      button-disabled = "3d2f63";
      tab-active = "2a1d4a";
      notification = "6a2bff";
      notification-error = "f87171";
      misc = "3d2f63";
    };
    enabledExtensions = with spicePkgs.extensions; [
      shuffle
      hidePodcasts
    ];
  };

  home.packages = [ pkgs.spotify-player ];
}
