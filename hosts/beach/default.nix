# Host: beach — Intel i5-1334U laptop (Raptor Lake-P, Intel UHD, 32 GB, 1 TB NVMe)
{ inputs, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    inputs.disko.nixosModules.disko
    (import ../../modules/disk.nix { })
    ../../modules/features.nix
    ../../modules/system.nix
    ../../modules/hardware.nix
    ../../modules/networking.nix
    ../../modules/hefr-vpn.nix
    ../../modules/desktop.nix
    ../../modules/packages.nix
    ../../modules/firefox-theme.nix
    ../../modules/firefox-endotitre.nix
    ../../modules/virtualisation.nix
    ../../modules/fractals.nix
    ../../modules/leds.nix
    ../../modules/snapshots.nix
  ];

  networking.hostName = "beach";

  # Everything in features.nix but these
  features = {
    obs = false;
    blender = false;
  };

  # Desktop shell: "beach" (home/beach-shell) or "noctalia"
  desktop.shell = "beach";

  # Intel UHD (Raptor Lake-P): GPU driver in the initrd so the screen switches
  # to its native 1920x1200 once, right at the start, instead of again later.
  boot.initrd.kernelModules = [ "i915" ];
  hardware.graphics.extraPackages = with pkgs; [
    intel-media-driver # iHD VA-API
    vpl-gpu-rt # QSV
  ];
  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";
  services.intel-lpmd.enable = true; # Intel low power mode daemon

  # Greeter: same mode and scale as Hyprland (home/hypr/config/monitors.lua),
  # no resolution switch at login and no auto-scaling that made it huge.
  services.displayManager.noctalia-greeter.settings.output = {
    width = 1920;
    height = 1200;
    scale = 1.0;
    use_synced_settings = false;
  };

  # Leave this at the release of the first install of this machine.
  system.stateVersion = "25.11";
}
