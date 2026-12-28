# Host: beach-desktop — the beach setup on the desktop PC (ASUS PRIME Z490-P,
# NVIDIA RTX 3070). Everything comes from ../beach, its
# hardware-configuration.nix included; only what differs is here.
{ lib, ... }:

{
  imports = [
    ../beach
    ../../modules/nvidia.nix
  ];

  networking.hostName = lib.mkForce "beach-desktop";

  # ../beach asks for the Intel video decoder, the screen is on the NVIDIA card
  environment.sessionVariables.LIBVA_DRIVER_NAME = lib.mkForce "nvidia";
}
