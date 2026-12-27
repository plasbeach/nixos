# Custom installer ISO: boots the NixOS live system with this repo on board
# and an `install-<host>` command that does the whole install.
#   nix build .#iso           plasbeach's laptop, `install-beach`
#   nix build .#iso-generic   any other PC, `install-generic`
#   ->  result/iso/*.iso, flash with dd / Ventoy / Impression
{
  self,
  lib,
  pkgs,
  modulesPath,
  inputs,
  host,
  ...
}:

let
  installer = import ./package.nix {
    inherit
      self
      pkgs
      inputs
      host
      ;
  };
in
{
  imports = [ (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix") ];

  image.baseName = lib.mkForce "nixos-${host}-installer";

  # same kernel as the installed system, so the laptop's wifi/GPU work
  boot.kernelPackages = pkgs.linuxPackages_latest;
  # The live system turns ZFS on by default, but its module often doesn't support
  # the newest kernel yet and then the ISO doesn't build. The install is Btrfs.
  boot.supportedFilesystems.zfs = lib.mkForce false;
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
    installer
    pkgs.git
  ];

  services.getty.helpLine = lib.mkForce ''

    ── ${host} installer ──────────────────────────────────────────
    Wifi:     nmtui
    Install:  sudo install-${host}   (on a whole disk or one partition, which it ERASES)
    ─────────────────────────────────────────────────────────────
  '';
}
