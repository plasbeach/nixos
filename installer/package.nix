# The `install-beach` and `install-generic` commands. Each is built into its own
# ISO, and also runnable from any NixOS live USB:
#   nix run github:plasbeach/nixos#install-beach (or #install-generic)
{
  self,
  pkgs,
  inputs,
  host, # the host it installs: "beach" or "generic"
}:

let
  # one "name<TAB>description" line per optional part, asked in this order
  features = pkgs.lib.concatMapStrings (f: "${f.name}\t${f.description}\n") (
    import ../features.nix
  );
in
pkgs.writeShellApplication {
  name = "install-${host}";
  runtimeInputs = with pkgs; [
    inputs.disko.packages.${pkgs.stdenv.hostPlatform.system}.disko
    git
    curl
    gnutar
    gzip
    util-linux
    gptfdisk
    systemd # udevadm
    gawk
    coreutils
    findutils
    gnugrep
    nixos-install-tools
  ];
  text = builtins.replaceStrings [ "@host@" "@bundled@" "@features@" "@zoneinfo@" ]
    [ host "${self}" features "${pkgs.tzdata}/share/zoneinfo" ] (
    builtins.readFile ./install.sh
  );
}
