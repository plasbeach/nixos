# Custom installer ISO: boots the NixOS live system with this repo on board
# and an `install-beach` command that does the whole install.
#   nix build .#iso   ->  result/iso/*.iso, flash with dd / Ventoy / Impression
{
  self,
  lib,
  pkgs,
  modulesPath,
  inputs,
  ...
}:

let
  install-beach = pkgs.writeShellApplication {
    name = "install-beach";
    runtimeInputs = with pkgs; [
      inputs.disko.packages.${pkgs.stdenv.hostPlatform.system}.disko
      git
      curl
      util-linux
      coreutils
      gnugrep
      nixos-install-tools
    ];
    text = builtins.replaceStrings [ "@bundled@" ] [ "${self}" ] (builtins.readFile ./install-beach.sh);
  };
in
{
  imports = [ (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix") ];

  image.baseName = lib.mkForce "nixos-beach-installer";

  # same kernel as the installed system, so the laptop's wifi/GPU work
  boot.kernelPackages = pkgs.linuxPackages_latest;
  hardware.enableRedistributableFirmware = true;

  # NetworkManager (nmtui) with iwd, same as the installed system.
  # wpa_supplicant has to stay off (the ISO turns it on by default), but then
  # NetworkManager needs iwd or the wifi card shows as "unavailable".
  networking.wireless.enable = lib.mkForce false;
  networking.networkmanager = {
    enable = true;
    wifi.backend = "iwd";
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  console.keyMap = "us";

  environment.systemPackages = [
    install-beach
    pkgs.git
  ];

  services.getty.helpLine = lib.mkForce ''

    ── beach installer ──────────────────────────────────────────
    Wifi:     nmtui
    Install:  sudo install-beach   (ERASES the disk you pick)
    ─────────────────────────────────────────────────────────────
  '';
}
