# home-manager entry point for the user
{ lib, user, profile, ... }:

{
  imports = [
    ./shell.nix
    ./terminal.nix
    ./hyprland.nix
    ./noctalia.nix
    ./theming.nix
    ./apps.nix
    ./spicetify.nix
    ./git.nix
  ]
  ++ lib.optional (profile == "plasbeach") ./plasbeach.nix;

  home.username = user;
  home.homeDirectory = "/home/${user}";

  programs.home-manager.enable = true;

  home.stateVersion = "25.11";
}
