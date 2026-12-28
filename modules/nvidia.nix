# NVIDIA's own driver, for RTX and GTX 16 cards or newer. Without it the card
# runs on nouveau, which is not enough for most Windows games on Steam.
{
  services.xserver.videoDrivers = [ "nvidia" ]; # Wayland too, despite the name

  hardware.nvidia = {
    open = true; # NVIDIA's open kernel modules, the ones it recommends for these cards
    # Keeps the video memory over sleep, or the desktop comes back garbled
    powerManagement.enable = true;
  };

  # Load the display part early in the boot, so that it is there before the
  # login screen (NixOS only lists these when the X server is enabled).
  boot.kernelModules = [
    "nvidia"
    "nvidia_modeset"
    "nvidia_drm"
  ];

  # Shader cache: 10 GB instead of 1, and never emptied by the driver. Past the
  # limit it deletes the shaders Steam has prepared, and Steam starts over at
  # the next launch. Set for the whole session, as Steam's launch options are
  # not enough. To empty it by hand: rm -r ~/.cache/nvidia/GLCache
  environment.sessionVariables = {
    __GL_SHADER_DISK_CACHE_SIZE = "10737418240";
    __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
  };
}
