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

  # Login screen: the logo as big as on the lock screen. The greeter only has a
  # small one at the bottom, so it is drawn on the wallpaper, above the panel,
  # on a soft dark spot. Sizes are for 3840x2400, twice the laptop's screen.
  bigLogo = config.desktop.shell == "beach" && config.features.wallpaper;
  loginWallpaper = pkgs.runCommandLocal "login-wallpaper.webp" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
    magick ${wallpaper} \
      \( -size 3840x2400 xc:none -fill '${palette.dark.surface}cc' -draw 'circle 1920,550 1920,130' \
        -resize 25% -blur 0x40 -resize 400% \) -composite \
      \( ${plasbeach}/share/plasbeach/logo.png -resize 660x660 \) \
      -gravity north -geometry +0+210 -composite -quality 92 $out
  '';

  # noctalia-greeter with the plasbeach logo in place of the Noctalia logo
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
        cp ${../assets/logo/plasbeach-logo.svg} $out/share/noctalia-greeter/assets/noctalia.svg
      '';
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
          path = if bigLogo then loginWallpaper else wallpaper;
          fill_mode = "crop";
        };
        hide_logo = bigLogo;
      };
      clock.position = if bigLogo then "bottom-center" else "above-panel";
    };
  };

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
