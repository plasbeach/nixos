# Laptop hardware: Intel graphics, power, audio, bluetooth.
{ pkgs, ... }:

{
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;

  # Intel UHD (Raptor Lake-P): VA-API + Vulkan
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver # iHD VA-API
      vpl-gpu-rt # QSV
    ];
  };
  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Power (power-profiles-daemon + Intel low power mode daemon), battery info
  services.power-profiles-daemon.enable = true;
  services.intel-lpmd.enable = true;
  services.upower.enable = true;
  services.thermald.enable = true;
  services.fwupd.enable = true;
  services.fstrim.enable = true;

  # ananicy-cpp: automatic process priorities, with the large community rule set
  services.ananicy = {
    enable = true;
    package = pkgs.ananicy-cpp;
    rulesProvider = pkgs.ananicy-rules-cachyos;
  };

  # Audio: PipeWire + WirePlumber
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # Printing + scanning (cups, avahi, simple-scan)
  services.printing.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
  hardware.sane.enable = true;
}
