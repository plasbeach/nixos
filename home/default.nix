# home-manager entry point for the user
{
  lib,
  osConfig,
  user,
  profile,
  ...
}:

{
  imports = [
    ./shell.nix
    ./terminal.nix
    ./hyprland.nix
    ./theming.nix
    ./apps.nix
    ./spicetify.nix
    ./git.nix
    # desktop.shell in hosts/<name>/default.nix
    (if osConfig.desktop.shell == "noctalia" then ./noctalia.nix else ./beach-shell.nix)
  ]
  ++ lib.optional (profile == "plasbeach") ./plasbeach.nix;

  home.username = user;
  home.homeDirectory = "/home/${user}";

  programs.home-manager.enable = true;

  home.stateVersion = "25.11";
}
