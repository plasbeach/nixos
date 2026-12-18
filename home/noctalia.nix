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
    # Top bar: launcher, wallpaper, clock, stats capsule | workspace dots | tray ... noctalia, power
    bar.main = {
      position = "top";
      thickness = 34;
      scale = 1.2;
      margin_ends = 0;
      margin_edge = 0;
      radius = 0;
      padding = 10;
      widget_spacing = 8;
      background_opacity = 1.0;
      start = [
        "launcher"
        "wallpaper"
        "clock"
        "group:stats"
      ];
      center = [ "group:ws" ];
      end = [
        "tray"
        "notifications"
        "network"
        "volume"
        "battery"
        "control-center" # the Noctalia logo button
        "session"
      ];
      capsule_group = [
        {
          id = "stats";
          members = [
            "cpu-temp"
            "gpu-temp"
            "ram"
          ];
          fill = "surface_container";
        }
        {
          id = "ws";
          members = [ "workspaces" ];
          fill = "surface_container";
        }
      ];
    };
    widget = {
      clock.format = "{:%H:%M %A %m/%d/%y}";
      cpu-temp = {
        type = "sysmon";
        stat = "cpu_temp";
        show_value = false;
      };
      gpu-temp = {
        type = "sysmon";
        stat = "gpu_temp";
        show_value = false;
      };
      ram = {
        type = "sysmon";
        stat = "ram_used";
        visualization = "none";
      };
      workspaces = {
        style = "regular";
        show_labels = false;
      };
      network.show_label = true;
      battery = {
        display_mode = "graphic";
        show_label = true;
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
