# The `install-beach` command. Built into the ISO, and also runnable from any
# NixOS live USB: nix run github:plasbeach/nixos#install-beach
{
  self,
  pkgs,
  inputs,
}:

pkgs.writeShellApplication {
  name = "install-beach";
  runtimeInputs = with pkgs; [
    inputs.disko.packages.${pkgs.stdenv.hostPlatform.system}.disko
    git
    curl
    gnutar
    gzip
    util-linux
    coreutils
    findutils
    gnugrep
    nixos-install-tools
  ];
  text = builtins.replaceStrings [ "@bundled@" ] [ "${self}" ] (builtins.readFile ./install-beach.sh);
}
