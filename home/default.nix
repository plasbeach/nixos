# home-manager entry point for the user
{ user, ... }:

{
  imports = [
    ./shell.nix
    ./terminal.nix
    ./hyprland.nix
    ./noctalia.nix
    ./theming.nix
    ./apps.nix
    ./spicetify.nix
    ./web-themes.nix
    ./git.nix
  ];

  home.username = user;
  home.homeDirectory = "/home/${user}";

  programs.home-manager.enable = true;

  home.stateVersion = "25.11";
}
