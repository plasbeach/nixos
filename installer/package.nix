# The `install-beach` command. Built into the ISO, and also runnable from any
# NixOS live USB: nix run github:plasbeach/nixos#install-beach
{
  self,
  pkgs,
  inputs,
}:

let
  # one "name<TAB>description" line per optional part, asked in this order
  features = pkgs.lib.concatMapStrings (f: "${f.name}\t${f.description}\n") (
    import ../features.nix
  );
in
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
  text = builtins.replaceStrings [ "@bundled@" "@features@" "@zoneinfo@" ]
    [ "${self}" features "${pkgs.tzdata}/share/zoneinfo" ] (
    builtins.readFile ./install-beach.sh
  );
}
