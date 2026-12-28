# LEDs of the fans, motherboard, memory, graphics card, keyboard...: the
# OpenRGB app and its background service. beach-shell gives them the colours of
# the profile through it (home/beach-shell/scripts/leds.py).
{
  # Only reachable from this computer (127.0.0.1:6742)
  services.hardware.openrgb = {
    enable = true;
    motherboard = "intel";
  };
}
