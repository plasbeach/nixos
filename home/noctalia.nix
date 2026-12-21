# Noctalia shell (bar, launcher, lockscreen, notifications, clipboard, OSD...)
#
# By default noctalia keeps its config editable from its own Settings window.
# To pin settings you changed there, copy them into this repo:
#   ~/.config/noctalia/config.toml   ->  home/noctalia/config.toml
#   ~/.config/noctalia/palettes/*.json -> home/noctalia/palettes/
# and they will be picked up automatically on the next rebuild.
# Keep the [plugins] / [plugin_settings] bits from the defaults below if you do.
{
  lib,
  pkgs,
  osConfig,
  profile,
  ...
}:

let
  configFile = ./noctalia/config.toml;
  plasbeach = pkgs.callPackage ../assets { };
  wallpaperDir = "${plasbeach}/share/wallpapers";

  # Used until you drop your own config.toml in home/noctalia/.
  # If you do, carry these over too (font, wallpaper, plasbeach theme).
  defaults = {
    shell = {
      font_family = "Gothic Terminal";
      # Launch through Hyprland so apps open on the workspace they were started
      # from (see hypr-launch in home/hyprland.nix).
      launch_apps_custom_command = "hypr-launch $CMD";
    }
    // lib.optionalAttrs (profile == "plasbeach") {
      # plasbeach logo as your avatar: lock screen, Control Center, and the
      # greeter's user picture (through AccountsService)
      avatar_path = "${plasbeach}/share/plasbeach/avatar.png";
    };
    # plasbeach colour profile (assets/palettes/plasbeach.json, from the plasbeach
    # Firefox theme), pushed to GTK, Qt/KDE, kitty, alacritty, btop and Hyprland's
    # borders by noctalia's templates. Other profiles: Settings > Appearance >
    # custom palette (plasbeach-midnight, plasbeach-postiers, plasbeach-mauve).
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
          "hyprland"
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
      # purple text and icons instead of white (follows the active colour profile)
      color = "primary";
      capsule_foreground = "primary";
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
          foreground = "primary";
        }
        {
          id = "ws";
          members = [ "workspaces" ];
          fill = "surface_container";
          foreground = "primary";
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
    # Firefox bookmarks in the launcher (home/noctalia/plugins/firefox-bookmarks):
    # they show up under the apps when you type, "/bm ..." searches only them
    plugins.enabled = [ "plastic/firefox-bookmarks" ];
    plugin_settings."plastic/firefox-bookmarks" = {
      sqlite3 = lib.getExe pkgs.sqlite;
      open_command = "xdg-open";
    };
    # plasbeach logo above the password box on the lock screen
    lockscreen_widgets = {
      enabled = true;
      schema_version = 2;
      widget_order = [ "plasbeach-logo" ];
      widget.plasbeach-logo = {
        type = "sticker";
        cx = 960.0;
        cy = 470.0;
        box_width = 420.0;
        box_height = 420.0;
        settings = {
          image_path = "${plasbeach}/share/plasbeach/logo.png";
          background = false;
        };
      };
    };
    # Idle: fade out and lock (the lock screen with the logo) after 5 min,
    # screen off only after 30 min, so the logo lock screen stays up meanwhile
    idle = {
      pre_action_fade_seconds = 2.0;
      behavior = {
        lock = {
          action = "lock";
          timeout = 300;
          enabled = true;
        };
        screen-off = {
          action = "screen_off";
          timeout = 1800;
          enabled = true;
        };
      };
    };
    wallpaper = {
      directory = "~/Pictures/Wallpapers";
    }
    // lib.optionalAttrs osConfig.features.wallpaper {
      default.path = "${wallpaperDir}/postiers.webp";
    };
  };
  plasbeachProfiles = lib.mapAttrs' (
    name: _: lib.nameValuePair (lib.removeSuffix ".json" name) (../assets/palettes + "/${name}")
  ) (builtins.readDir ../assets/palettes);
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
    # every file in assets/palettes/ becomes a selectable colour profile
    customPalettes = plasbeachProfiles // palettes;
  };

  # If noctalia ever quits (crash, or a stray Ctrl+C/SIGINT, which systemd
  # counts as a clean exit), bring the bar and wallpaper straight back instead
  # of leaving bare windows on a black screen.
  systemd.user.services.noctalia.Service = {
    Restart = lib.mkForce "always";
    RestartSec = 1;
  };
  systemd.user.services.noctalia.Unit.StartLimitIntervalSec = 0;

  # noctalia picks up plugins dropped in ~/.local/share/noctalia/plugins
  xdg.dataFile."noctalia/plugins/firefox-bookmarks".source = ./noctalia/plugins/firefox-bookmarks;

  # so it shows up in noctalia's wallpaper panel next to your own
  home.file."Pictures/Wallpapers/postiers.webp" = lib.mkIf osConfig.features.wallpaper {
    source = "${wallpaperDir}/postiers.webp";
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
