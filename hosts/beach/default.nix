# Host: beach — Intel i5-1334U laptop (Raptor Lake-P, Intel UHD, 32 GB, 1 TB NVMe)
{ inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    inputs.disko.nixosModules.disko
    (import ./disk.nix { })
    ../../modules/system.nix
    ../../modules/hardware.nix
    ../../modules/networking.nix
    ../../modules/desktop.nix
    ../../modules/packages.nix
    ../../modules/firefox-theme.nix
    ../../modules/virtualisation.nix
    ../../modules/snapshots.nix
  ];

  networking.hostName = "beach";

  # Leave this at the release of the first install of this machine.
  system.stateVersion = "25.11";
}
