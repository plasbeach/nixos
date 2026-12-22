# Mandelbulb3D (3D fractals) and the Wine it runs on.
{
  config,
  lib,
  pkgs,
  ...
}:

lib.mkIf config.features.fractals {
  environment.systemPackages = with pkgs; [
    (callPackage ../pkgs/mandelbulb3d.nix { })
    wineWow64Packages.waylandFull # also for any other Windows program
    winetricks
  ];
}
