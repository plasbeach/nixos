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
      subtext = "b3a6dd";
      main = "1a0e3a";
      sidebar = "211247";
      player = "27164f";
      card = "27164f";
      shadow = "000000";
      selected-row = "9b87ff";
      button = "9b87ff";
      button-active = "e2d6ff";
      button-disabled = "4a3a78";
      tab-active = "3a2296";
      notification = "6445e8";
      notification-error = "f87171";
      misc = "4a3390";
    };
    enabledExtensions = with spicePkgs.extensions; [
      shuffle
      hidePodcasts
    ];
  };

  home.packages = [ pkgs.spotify-player ];
}
