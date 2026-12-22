# beach-shell: the desktop shell made for this repo, written in QML for
# Quickshell (bar, launcher, control center, notifications, lock screen,
# wallpaper, clipboard, colour profiles). Its files are in home/beach-shell/,
# see the README there to change it.
#
# Used when desktop.shell = "beach" (hosts/<name>/default.nix).
{
  lib,
  pkgs,
  inputs,
  osConfig,
  profile,
  ...
}:

let
  plasbeach = pkgs.callPackage ../assets { };
  wallpapers = "${plasbeach}/share/wallpapers";
  fractal-desktop = inputs.fractal-desktop.packages.${pkgs.stdenv.hostPlatform.system}.default;

  beach-theme = pkgs.writeShellApplication {
    name = "beach-theme";
    runtimeInputs = with pkgs; [
      python3
      glib # gsettings
      dbus
      procps
    ];
    text = ''
      export XDG_DATA_DIRS="${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}:''${XDG_DATA_DIRS:-}"
      exec python3 ${./beach-shell/scripts/theme.py} "$@"
    '';
  };

  beach-cursor = pkgs.writeShellApplication {
    name = "beach-cursor";
    runtimeInputs = with pkgs; [
      (python3.withPackages (ps: [ ps.pillow ]))
      glib # gsettings
      kdePackages.kconfig # kwriteconfig6
      resvg
      systemd
    ];
    text = ''
      export XDG_DATA_DIRS="${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}:''${XDG_DATA_DIRS:-}"
      export PYTHONPATH="${../assets/cursors}" PYTHONDONTWRITEBYTECODE=1
      exec python3 ${./beach-shell/scripts/cursor.py} "$@"
    '';
  };

  # Python with what scripts/agenda.py needs (calendars and to-dos)
  beach-agenda = pkgs.writeShellApplication {
    name = "beach-agenda";
    runtimeInputs = [
      pkgs.libsecret # secret-tool: passwords in the keyring
      (pkgs.python3.withPackages (p: [
        p.caldav
        p.icalendar
        p.recurring-ical-events
      ]))
    ];
    text = ''
      exec python3 "$@"
    '';
  };

  beach = pkgs.writeShellApplication {
    name = "beach";
    runtimeInputs = with pkgs; [
      beach-cursor
      beach-agenda
      beach-theme
      brightnessctl
      cliphist
      coreutils
      grim
      hyprpicker
      imagemagick
      jq
      quickshell
      satty
      slurp
      sqlite
      systemd
      wl-clipboard
      zenity
    ];
    text = ''
      export BEACH_LOGO="${plasbeach}/share/plasbeach/logo.svg"
      export BEACH_LOGO_SMALL="${plasbeach}/share/plasbeach/logo-small.svg"
      export BEACH_AVATAR="${
        lib.optionalString (profile == "plasbeach") "${plasbeach}/share/plasbeach/logo-small.svg"
      }"
      export BEACH_LOGIN_PICTURE="${
        lib.optionalString (profile == "plasbeach") "${plasbeach}/share/plasbeach/avatar.png"
      }"
      # plasbeach's calendar + to-do app, offered in the calendar accounts
      export BEACH_ENDOTITRE="${lib.optionalString (profile == "plasbeach") "https://www.plasbea.ch"}"
      export BEACH_WALLPAPER="${lib.optionalString osConfig.features.wallpaper "${wallpapers}/postiers.webp"}"
      # The fractal wallpaper, and whether it is the one to start with
      export QML2_IMPORT_PATH="${fractal-desktop}/lib/qt-6/qml''${QML2_IMPORT_PATH:+:$QML2_IMPORT_PATH}"
      export BEACH_FRACTAL="${lib.optionalString (profile == "plasbeach") "1"}"
      export BEACH_PALETTES="${../assets/palettes}"
      export BEACH_EMOJI="${pkgs.unicode-emoji}/share/unicode/emoji/emoji-test.txt"
      # Keybind tutorial on the first login, for people new to this setup
      export BEACH_TUTORIAL="${lib.optionalString (profile == "generic") "1"}"
      # The shell draws everything itself: no KDE platform theme needed
      export QT_QPA_PLATFORMTHEME="" QT_STYLE_OVERRIDE=""
      export QS_ICON_THEME=breeze-dark
      # webp / avif wallpapers
      export QT_PLUGIN_PATH="${pkgs.kdePackages.qtimageformats}/lib/qt-6/plugins:${pkgs.kdePackages.kimageformats}/lib/qt-6/plugins''${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"

      ui="''${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/beach"
      dev="$XDG_RUNTIME_DIR/beach-dev" # holds the folder `beach dev` runs from
      if [ -s "$dev" ]; then ui=$(cat "$dev"); fi

      usage() {
        cat <<'EOF'
      beach toggle <panel> [page]   launcher, control-center, windows, clipboard,
                                    wallpaper, settings, session, calendar,
                                    desktops, fractal
      beach lock                    lock the screen
      beach volume <+0.05|-0.05>    also: mute, mic, brightness <+0.05|-0.05>
      beach screenshot [region|full]
      beach color                   pick a colour, copied as #rrggbb
      beach profile <name>          colour profile (assets/palettes, custom, wallpaper)
      beach wallpaper <file|fractal>
      beach fractal <name|home|auto>  choose one, start over, automatic zoom on/off
      beach logo [file|default]     your own image on the bar, no file: choose it
      beach picture [file|default]  your user picture, the same way
      beach cursor [theme] [size]   mouse cursor, no theme: list them
      beach dnd | awake             toggle do not disturb / keep awake
      beach screen <on|off>
      beach tutorial                learn the keybinds (first login of generic)
      beach restart | log
      beach dev [folder]            run from ~/nixos and reload on every save
      EOF
      }

      call() { exec qs -p "$ui" ipc call shell "$@"; }

      case "''${1:-help}" in
        run) exec qs -p "$ui" ;;
        lock-run) exec qs -p "$ui/lock.qml" ;;
        lock)
          systemctl --user is-active -q beach-lock.service && exit 0
          rm -f "''${XDG_RUNTIME_DIR:?}/beach-locked"
          systemctl --user start beach-lock.service
          # come back once the screen is covered (sleep waits for this)
          for _ in $(seq 60); do
            [ -e "$XDG_RUNTIME_DIR/beach-locked" ] && exit 0
            sleep 0.05
          done
          echo "beach: the lock screen did not come up" >&2
          exit 1
          ;;
        screen)
          [ "''${2:-on}" = off ] && action=disable || action=enable
          exec hyprctl dispatch "hl.dsp.dpms({ action = \"$action\" })"
          ;;
        screenshot)
          if [ "''${2:-region}" = full ]; then
            grim - | satty --filename -
          else
            area=$(slurp) || exit 0
            grim -g "$area" - | satty --filename -
          fi
          ;;
        color) exec hyprpicker -a ;;
        toggle) call toggle "''${2:?panel name}" "''${3:-}" ;;
        volume | brightness | profile | fractal) call "$1" "''${2:?value}" ;;
        wallpaper)
          case "''${2:?file or fractal}" in
            fractal) call wallpaper fractal ;;
            *) call wallpaper "$(realpath "$2")" ;;
          esac
          ;;
        logo | picture)
          [ "$1" = logo ] && title="Image for the bar" || title="Your picture"
          case "''${2:-}" in
            "") file=$(zenity --file-selection --title="$title" \
              --file-filter="Images | *.svg *.png *.jpg *.jpeg *.webp *.avif *.gif" \
              --file-filter="All files | *") || exit 0 ;;
            default) file=default ;;
            *) file=$(realpath "$2") ;;
          esac
          call "$1" "$file"
          ;;
        login-picture) # run by the shell: AccountsService keeps it for the greeter
          file="$BEACH_LOGIN_PICTURE"
          own=$(mktemp --suffix=.png)
          trap 'rm -f "$own"' EXIT
          # small and square, it refuses files over 1 MB
          if [ -f "''${2:-}" ] && magick "''${2}[0]" -auto-orient -background none \
            -thumbnail 512x512^ -gravity center -extent 512x512 "$own"; then
            file="$own"
          fi
          accounts() { busctl call --system org.freedesktop.Accounts "$@"; }
          user=$(accounts /org/freedesktop/Accounts org.freedesktop.Accounts FindUserById x "$(id -u)" \
            | cut -d'"' -f2)
          accounts "$user" org.freedesktop.Accounts.User SetIconFile s "$file"
          ;;
        cursor)
          case "''${2:-}" in
            "") beach-cursor list | jq -r '.[].name' ;;
            *[!0-9]*) call cursor "$2" "''${3:-0}" ;;
            *) call cursor "" "$2" ;; # only a size
          esac
          ;;
        close | mute | mic | dnd | awake | tutorial) call "$1" ;;
        restart) exec systemctl --user restart beach-shell.service ;;
        log) exec journalctl --user -u beach-shell.service -e "''${@:2}" ;;
        dev)
          folder=$(realpath "''${2:-$HOME/nixos/home/beach-shell}")
          [ -f "$folder/shell.qml" ] || { echo "no shell.qml in $folder" >&2; exit 1; }
          systemctl --user stop beach-shell.service
          printf %s "$folder" > "$dev"
          trap ': > "$dev"; systemctl --user start beach-shell.service' EXIT
          echo "Running from $folder, Ctrl+C goes back to the installed version"
          qs -p "$folder" || true
          ;;
        help | -h | --help) usage ;;
        *) usage >&2; exit 1 ;;
      esac
    '';
  };

  service = description: {
    Unit = {
      Description = description;
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
  };
in
{
  home.packages = [
    beach
    beach-cursor
    beach-theme
    pkgs.material-symbols # the icons
    pkgs.networkmanagerapplet # nm-connection-editor: eduroam, VPN...
  ];

  xdg.configFile."quickshell/beach".source = ./beach-shell;

  systemd.user.services = {
    beach-shell = lib.recursiveUpdate (service "beach-shell desktop shell") {
      Unit = {
        X-Restart-Triggers = [ "${./beach-shell}" ];
        StartLimitIntervalSec = 0;
      };
      Service = {
        ExecStart = "${lib.getExe beach} run";
        # whatever happens, the bar and wallpaper come back
        Restart = "always";
        RestartSec = 1;
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };

    # Its own process: a crash is restarted, still locked
    beach-lock = lib.recursiveUpdate (service "beach-shell lock screen") {
      Unit = {
        X-SwitchMethod = "keep-old"; # a rebuild must not touch a locked screen
        StartLimitIntervalSec = 0;
      };
      Service = {
        ExecStart = "${lib.getExe beach} lock-run";
        Restart = "on-failure";
        RestartSec = "200ms";
      };
    };

    # Lock before the laptop sleeps and on `loginctl lock-session`
    beach-sleep = lib.recursiveUpdate (service "Lock the screen before sleep") {
      Service = {
        ExecStart = lib.concatStringsSep " " [
          (lib.getExe pkgs.swayidle)
          "-w"
          "before-sleep '${lib.getExe beach} lock'"
          "after-resume '${lib.getExe beach} screen on'"
          "lock '${lib.getExe beach} lock'"
        ];
        Restart = "on-failure";
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };

  # Shown in the wallpaper panel next to your own
  home.file."Pictures/Wallpapers/postiers.webp" = lib.mkIf osConfig.features.wallpaper {
    source = "${wallpapers}/postiers.webp";
  };
}
