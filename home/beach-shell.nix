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

  # The LEDs of the computer, when modules/leds.nix is there
  leds = osConfig.services.hardware.openrgb.enable;
  beach-leds = pkgs.writeShellApplication {
    name = "beach-leds";
    runtimeInputs = [ (pkgs.python3.withPackages (p: [ p.openrgb-python ])) ];
    text = ''
      exec python3 ${./beach-shell/scripts/leds.py} "$@"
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
      cava
      cliphist
      coreutils
      fontconfig
      gnugrep
      gpu-screen-recorder # its helper that reads the screen: modules/desktop.nix
      grim
      hyprpicker
      hyprsunset
      imagemagick
      jq
      libnotify
      quickshell
      satty
      slurp
      sqlite
      systemd
      (tesseract.override {
        enableLanguages = [
          "eng"
          "fra"
          "deu"
        ];
      })
      wl-clipboard
      zenity
    ]
    ++ lib.optional leds beach-leds;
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
      export BEACH_LEDS="${lib.optionalString leds "1"}"
      export BEACH_PHONE="${lib.optionalString osConfig.features.phone "1"}"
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
                                    desktops, fractal, music-player
      beach lock                    lock the screen
      beach volume <+0.05|-0.05>    also: mute, mic, brightness <+0.05|-0.05>
      beach screenshot [region|full]
      beach record [region|full]    record the screen with its sound, again to stop
      beach ocr                     copy the text in an area of the screen
      beach nightlight              warmer screen on/off
      beach leds [style]            fan lights: gradient, solid, off, manual
                                    (the OpenRGB app), no style: set them again
      beach color                   pick a colour, copied as #rrggbb
      beach profile <name>          colour profile (assets/palettes, custom, wallpaper)
      beach wallpaper <file|fractal>
      beach fractal <name|home|auto|span>  choose one, start over, automatic zoom on/off,
                              one across all screens on/off
      beach logo [file|default]     your own image on the bar, no file: choose it
      beach picture [file|default]  your user picture, the same way
      beach cursor [theme] [size]   mouse cursor, no theme: list them
      beach font [name|default]     any installed font, no name: the ones to choose from
      beach dnd | awake             toggle do not disturb / keep awake
      beach bar                     hide or show the bar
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
        record) call record "''${2:-region}" ;;
        record-run) # run by the shell (Services/Recorder.qml), which stops it with SIGINT
          if [ "''${2:-region}" = full ]; then
            where=(-w "''${3:?screen name}")
          else
            area=$(slurp -f "%wx%h+%x+%y") || exit 0
            where=(-w region -region "$area")
          fi
          folder="''${XDG_VIDEOS_DIR:-$HOME/Videos}/Recordings"
          mkdir -p "$folder"
          file="$folder/$(date +%Y-%m-%d_%H-%M-%S).mp4"
          echo "beach-recording:$file"
          # H.264 and AAC play everywhere, phones included
          exec gpu-screen-recorder "''${where[@]}" -o "$file" -a default_output \
            -k h264 -ac aac -fallback-cpu-encoding yes -v no \
            2> "''${XDG_RUNTIME_DIR:?}/beach-record.log"
          ;;
        record-done) # run by the shell: the file, and how the recorder ended
          if [ "''${3:-0}" != 0 ] || [ ! -s "$2" ]; then
            log="$XDG_RUNTIME_DIR/beach-record.log"
            why=$(grep -m 1 error "$log" || tail -n 1 "$log") || why=""
            exec notify-send -a "Screen recorder" -i dialog-error "The recording failed" \
              "$(printf %s "''${why:-No reason given}" | sed 's/&/\&amp;/g; s/</\&lt;/g')"
          fi
          case "$(notify-send -a "Screen recorder" -i video-x-generic -A open=Watch -A folder="Open folder" \
            "Recording saved" "$(basename "$2")")" in
            open) hypr-launch xdg-open "$2" ;;
            folder) hypr-launch xdg-open "$(dirname "$2")" ;;
          esac
          ;;
        ocr)
          area=$(slurp) || exit 0
          # bigger and grey reads better
          text=$(grim -g "$area" - | magick - -colorspace Gray -resize 300% png:- \
            | tesseract - - -l eng+fra+deu --psm 6 2>/dev/null | sed '/^[[:space:]]*$/d')
          if [ -n "$text" ]; then
            printf %s "$text" | wl-copy
            notify-send -a "Copy text" -i edit-copy "Text copied" "$(printf %s "''${text:0:200}" | sed 's/&/\&amp;/g; s/</\&lt;/g')"
          else
            notify-send -a "Copy text" -i dialog-error "No text found there"
          fi
          ;;
        phone-status) # run by the shell: "name<TAB>battery" of the phones in reach
          kdeconnect-cli --list-available --id-name-only 2>/dev/null | while read -r id name; do
            charge=$(busctl --user get-property org.kde.kdeconnect "/modules/kdeconnect/devices/$id/battery" \
              org.kde.kdeconnect.device.battery charge 2>/dev/null | cut -d' ' -f2) || charge=""
            printf '%s\t%s\n' "$name" "''${charge#-1}"
          done
          ;;
        update-check) # run by the shell: says once when an update is ready, or failed
          seen="''${XDG_STATE_HOME:-$HOME/.local/state}/beach-shell/updates-seen"
          mkdir -p "$(dirname "$seen")"
          touch "$seen"
          first_time() {
            grep -qxF "$1" "$seen" && return 1
            printf '%s\n' "$(tail -n 20 "$seen")" "$1" > "$seen.new"
            mv "$seen.new" "$seen"
          }
          upgrade() { systemctl show nixos-upgrade.service --value -p "$1"; }
          state=$(upgrade ActiveState)
          if [ "$state" = activating ]; then exit 0; fi # still at it

          if [ "$state" = failed ] && first_time "failed $(upgrade InvocationID)"; then
            answer=$(notify-send -a "System update" -i dialog-error -A log="What happened" \
              "The update failed" "Nothing changed on your system. It tries again tomorrow.")
            if [ "$answer" = log ]; then hypr-launch kitty journalctl -u nixos-upgrade.service -e; fi
          fi

          new=$(readlink -f /nix/var/nix/profiles/system)
          now=$(readlink -f /run/current-system)
          if [ "$new" != "$now" ] && first_time "ready $new"; then
            changes=$(nix store diff-closures "$now" "$new" | wc -l) || changes=0
            [ "$changes" -gt 0 ] && what="$changes packages changed. " || what=""
            answer=$(notify-send -a "System update" -i system-reboot \
              -A reboot="Reboot now" -A news="What changed" \
              "Update ready" "''${what}Reboot when you like to use it.")
            case "$answer" in
              reboot) systemctl reboot ;;
              news) hypr-launch kitty sh -c "nix store diff-closures $now $new | less -R" ;;
            esac
          fi
          ;;
        leds)
          case "''${2:-}" in
            "" | gradient | solid | off | manual) call leds "''${2:-}" ;;
            *) usage >&2; exit 1 ;;
          esac
          ;;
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
        font)
          case "''${2:-}" in
            "") jq -r '.font.choices[]' "$ui/config.json" ;;
            default) call font default ;;
            *)
              name=$(fc-list --format '%{family}\n' | tr ',' '\n' | grep -ixF -- "$2" | head -n 1) || {
                echo "no font called \"$2\", see fc-list : family" >&2
                exit 1
              }
              call font "$name"
              ;;
          esac
          ;;
        close | mute | mic | dnd | awake | bar | nightlight | tutorial) call "$1" ;;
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
          "after-resume '${lib.getExe beach} screen on${
            lib.optionalString leds "; ${lib.getExe beach} leds" # some forget their colour
          }'"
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
