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
  plasbeach = pkgs.callPackage ../assets { };
  wallpaperDir = "${plasbeach}/share/wallpapers";

  # Used until you drop your own config.toml in home/noctalia/.
  # If you do, carry these over too (font, wallpaper, plasbeach theme).
  defaults = {
    shell.font_family = "Gothic Terminal";
    # plasbeach palette (assets/plasbeach-palette.json, from plasbea.ch's theme.css),
    # pushed to GTK, Qt/KDE, kitty, alacritty and btop by noctalia's templates
    theme = {
      mode = "dark";
      source = "custom";
      custom_palette = "plasbeach";
      templates = {
        enable_builtin_templates = true;
        builtin_ids = [
          "gtk3"
          "gtk4"
          "qt"
          "kcolorscheme"
          "kitty"
          "alacritty"
          "btop"
        ];
      };
    };
    wallpaper = {
      directory = "~/Pictures/Wallpapers";
      default.path = "${wallpaperDir}/postiers.webp";
    };
  };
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
    settings = if builtins.pathExists configFile then configFile else defaults;
    customPalettes = palettes // {
      plasbeach = ../assets/plasbeach-palette.json;
    };
  };

  # so it shows up in noctalia's wallpaper panel next to your own
  home.file."Pictures/Wallpapers/postiers.webp".source = "${wallpaperDir}/postiers.webp";

  # Tools noctalia calls (screenshot annotation, bitwarden plugin)
  home.packages = with pkgs; [
    satty
    grim
    slurp
    wl-clipboard
    bitwarden-cli
  ];
}
