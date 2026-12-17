# Spotify + spicetify. On CachyOS the theme was "TUI" with the TokyoNight
# scheme; TUI isn't packaged in spicetify-nix, so this uses a built-in theme
# for now (see README for how to add TUI as a custom theme).
{ inputs, pkgs, ... }:

let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [ inputs.spicetify-nix.homeManagerModules.default ];

  programs.spicetify = {
    enable = true;
    theme = spicePkgs.themes.sleek;
    colorScheme = "Nord";
    enabledExtensions = with spicePkgs.extensions; [
      shuffle
      hidePodcasts
    ];
  };

  home.packages = [ pkgs.spotify-player ];
}
