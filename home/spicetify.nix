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
    # plasbeach palette (dark, wallpaper-tuned)
    customColorScheme = {
      text = "ece6ff";
      subtext = "a99cc9";
      main = "120a24";
      sidebar = "170d2e";
      player = "1d1238";
      card = "1d1238";
      shadow = "000000";
      selected-row = "9b87ff";
      button = "9b87ff";
      button-active = "e2d6ff";
      button-disabled = "4a3a78";
      tab-active = "2f1a7b";
      notification = "6445e8";
      notification-error = "f87171";
      misc = "3a2766";
    };
    enabledExtensions = with spicePkgs.extensions; [
      shuffle
      hidePodcasts
    ];
  };

  home.packages = [ pkgs.spotify-player ];
}
