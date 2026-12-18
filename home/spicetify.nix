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
    # plasbeach palette (dark)
    customColorScheme = {
      text = "ece8f4";
      subtext = "a49db5";
      main = "121019";
      sidebar = "18151f";
      player = "1c1826";
      card = "1c1826";
      shadow = "000000";
      selected-row = "b9a0ff";
      button = "b9a0ff";
      button-active = "d4c2ff";
      button-disabled = "4a4260";
      tab-active = "2e2150";
      notification = "7c4dff";
      notification-error = "f87171";
      misc = "3d3552";
    };
    enabledExtensions = with spicePkgs.extensions; [
      shuffle
      hidePodcasts
    ];
  };

  home.packages = [ pkgs.spotify-player ];
}
