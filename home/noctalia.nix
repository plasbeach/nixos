# Noctalia shell (bar, launcher, lockscreen, notifications, clipboard, OSD...)
#
# By default noctalia keeps its config editable from its own Settings window.
# To make it declarative, copy your CachyOS files into this repo:
#   ~/.config/noctalia/config.toml   ->  home/noctalia/config.toml
#   ~/.config/noctalia/palettes/*.json -> home/noctalia/palettes/
# and they will be picked up automatically on the next rebuild.
{ lib, pkgs, ... }:

let
  configFile = ./noctalia/config.toml;
  palettesDir = ./noctalia/palettes;
  palettes =
    if builtins.pathExists palettesDir then
      lib.mapAttrs' (name: _: lib.nameValuePair (lib.removeSuffix ".json" name) (palettesDir + "/${name}")) (
        lib.filterAttrs (name: type: type == "regular" && lib.hasSuffix ".json" name) (
          builtins.readDir palettesDir
        )
      )
    else
      { };
in
{
  programs.noctalia = {
    enable = true;
    # Starts with graphical-session.target, which UWSM brings up
    systemd.enable = true;
    settings = lib.mkIf (builtins.pathExists configFile) configFile;
    customPalettes = palettes;
  };

  # Tools noctalia calls (screenshot annotation, bitwarden plugin)
  home.packages = with pkgs; [
    satty
    grim
    slurp
    wl-clipboard
    bitwarden-cli
  ];
}
