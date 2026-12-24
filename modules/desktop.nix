# Hyprland (via UWSM) + noctalia-greeter on greetd, portals, keyring, fonts.
{
  config,
  lib,
  pkgs,
  user,
  profile,
  ...
}:

let
  plasbeach = pkgs.callPackage ../assets { };
  wallpaper = "${plasbeach}/share/wallpapers/postiers.webp";
  palette = builtins.fromJSON (builtins.readFile ../assets/palettes/plasbeach.json);
  cursor = (lib.importJSON ../home/beach-shell/config.json).cursor;

  # noctalia-greeter with the simplified plasbeach logo in place of the Noctalia logo
  # (bottom of the login screen). A plain copy of the package with one asset
  # swapped, so nothing is rebuilt; store paths pointing at the original are
  # rewritten so the polkit sync action still matches.
  noctalia-greeter-plasbeach =
    pkgs.runCommandLocal "noctalia-greeter-plasbeach-${pkgs.noctalia-greeter.version}"
      { inherit (pkgs.noctalia-greeter) meta; }
      ''
        cp -r ${pkgs.noctalia-greeter} $out
        chmod -R u+w $out
        grep -rlIF ${pkgs.noctalia-greeter} $out | while read -r f; do
          substituteInPlace "$f" --replace-quiet ${pkgs.noctalia-greeter} $out
        done
        cp ${../assets/logo/plasbeach-logo-small.svg} $out/share/noctalia-greeter/assets/noctalia.svg
      '';

  # The sessions of the login screen, without any text on the bare console: it
  # would flash by at login and again when the session ends or at shutdown.
  # - "Hyprland (uwsm-managed)" sends its start-up messages to the journal
  #   (journalctl -t hyprland-session). Only the output moves: everything still
  #   runs as the same command.
  # - plain "Hyprland" is hidden from the list: it logs to the console and starts
  #   without the desktop shell. The file stays, uwsm reads the command from it.
  quietSession = pkgs.writeShellScript "quiet-session" ''
    printf '\033[?25l' # no blinking text cursor either
    exec ${config.systemd.package}/bin/systemd-cat --identifier=hyprland-session -- \
      ${pkgs.coreutils}/bin/env -u JOURNAL_STREAM "$@"
  '';
  quietSessions = lib.hiPrio (
    pkgs.runCommandLocal "hyprland-quiet-sessions"
      { passthru.providedSessions = [ "hyprland" "hyprland-uwsm" ]; }
      ''
        from=${config.programs.hyprland.package}/share/wayland-sessions
        to=$out/share/wayland-sessions
        mkdir -p $to
        sed 's|^Exec=|Exec=${quietSession} |' $from/hyprland-uwsm.desktop > $to/hyprland-uwsm.desktop
        grep -q '^Exec=${quietSession} .*uwsm start' $to/hyprland-uwsm.desktop
        sed '/^\[Desktop Entry\]/a NoDisplay=true' $from/hyprland.desktop > $to/hyprland.desktop
        grep -q '^NoDisplay=true' $to/hyprland.desktop
      ''
  );
in

{
  # User avatars for the greeter. Yours is the simplified plasbeach logo, for
  # the first login: after that the desktop shell sets the picture you chose.
  services.accounts-daemon.enable = true;
  systemd.tmpfiles.settings = lib.mkIf (profile == "plasbeach" && config.desktop.shell == "beach") {
    "10-avatar"."/var/lib/AccountsService/icons/${user}".C.argument =
      "${plasbeach}/share/plasbeach/avatar.png";
    "10-avatar"."/var/lib/AccountsService/users/${user}".C.argument =
      "${pkgs.writeText "accountsservice-${user}" ''
        [User]
        Icon=/var/lib/AccountsService/icons/${user}
      ''}";
  };

  # Password check of beach-shell's lock screen
  security.pam.services.beach-lock = { };

  # ── Compositor ────────────────────────────────────────────────────────────
  programs.hyprland = {
    enable = true;
    withUWSM = true; # Hyprland is started through UWSM (systemd session)
    xwayland.enable = true;
  };
  # In place of Hyprland's own entries, in both places the login screen looks
  environment.systemPackages = [ quietSessions ];
  services.displayManager.sessionPackages = lib.mkForce [ quietSessions ];

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # ── Login: greetd + noctalia-greeter ──────────────────────────────────────
  services.displayManager.noctalia-greeter = {
    enable = true;
    package = noctalia-greeter-plasbeach;
    # lets noctalia push its look to the greeter without a password prompt
    passwordlessSyncUsers = [ user ];
    cursorTheme = {
      package = pkgs.callPackage ../assets/cursors { };
      name = cursor.theme;
    };
    settings = {
      cursor = {
        inherit (cursor) theme size;
      };
      keyboard.layout = "us";
      appearance = {
        font_family = "Gothic Terminal";
        theme_mode = "dark";
        # plasbeach palette, default profile (assets/palettes/plasbeach.json);
        # "Synced" follows Noctalia's profile when that is the desktop shell
        scheme = "Synced";
        palette =
          let
            p = palette.dark;
          in
          {
            inherit (p)
              primary on_primary secondary on_secondary tertiary on_tertiary
              error on_error surface on_surface on_surface_variant hover on_hover
              ;
            surface_variant = p.surface_container;
            outline = p.outline_variant;
            shadow = "#000000";
          };
        wallpaper = lib.mkIf config.features.wallpaper {
          path = wallpaper;
          fill_mode = "crop";
        };
      };
    };
  };

  # Screen recording (Super+R): a helper with the right to read the screen from
  # the graphics card, so it doesn't depend on what Hyprland lets apps capture
  programs.gpu-screen-recorder.enable = config.desktop.shell == "beach";

  # ── Session services ──────────────────────────────────────────────────────
  security.polkit.enable = true; # the desktop shell is the polkit agent
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  programs.seahorse.enable = true;
  programs.dconf.enable = true;
  services.gvfs.enable = true; # trash, mtp, network shares in Dolphin
  services.udisks2.enable = true;

  # Qt/KDE apps (Dolphin, Ark...) use KDE's own platform theme, which reads the
  # colour scheme the desktop shell writes into ~/.config/kdeglobals. This also puts the
  # Qt plugin dirs on QT_PLUGIN_PATH; without that, Nix-built Qt apps never
  # load a user-installed platform theme and stay unthemed.
  qt = {
    enable = true;
    platformTheme = "kde";
    style = "breeze";
  };

  # Dolphin outside Plasma: without a menu file its "Open with" list is empty
  environment.etc."xdg/menus/applications.menu".source =
    "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1"; # Electron/Chromium apps on Wayland
  };

  # ── Fonts ─────────────────────────────────────────────────────────────────
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      plasbeach # Gothic Terminal
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      nerd-fonts.meslo-lg
      dejavu_fonts
      liberation_ttf
      open-sans
      cantarell-fonts
      # to choose from in the settings (font.choices in home/beach-shell/config.json)
      departure-mono
      fantasque-sans-mono
      fira-code
      hack-font
      jetbrains-mono
      miracode
      monocraft
      nerd-fonts.space-mono
      terminus_font_ttf
      victor-mono
    ];
    fontconfig.defaultFonts = {
      sansSerif = [ "Noto Sans" ];
      serif = [ "Noto Serif" ];
      # Gothic Terminal only covers ASCII + accents; Meslo fills in the rest
      monospace = [
        "Gothic Terminal"
        "MesloLGS Nerd Font"
      ];
      emoji = [ "Noto Color Emoji" ];
    };
  };
}
