# Host: generic — the same desktop on any x86_64 PC, for anyone.
# User name, host name, time zone and the optional parts (features.nix) come
# from settings.nix / local.nix, written by the installer.
{ inputs, lib, ... }:

let
  settings = import ./settings.nix;
in
{
  imports = [
    ./hardware-configuration.nix
    inputs.disko.nixosModules.disko
    (import ../../modules/disk.nix { })
    ../../modules/features.nix
    ../../modules/system.nix
    ../../modules/hardware.nix
    ../../modules/networking.nix
    ../../modules/desktop.nix
    ../../modules/packages.nix
    ../../modules/firefox-theme.nix
    ../../modules/virtualisation.nix
    ../../modules/fractals.nix
    ../../modules/snapshots.nix
  ];

  networking.hostName = settings.hostName;
  time.timeZone = lib.mkForce settings.timeZone;
  features = settings.features;

  # AMD and Intel CPUs alike
  hardware.cpu.amd.updateMicrocode = true;

  # Leave this at the release of the first install of this machine.
  system.stateVersion = "26.11";
}
