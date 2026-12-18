# Cursor, GTK/Qt themes and icons. Colours come from Noctalia's templates
# (GTK3/4, KDE colour scheme, qt6ct, kitty, alacritty, btop), so the
# GTK/Qt config files are left writable on purpose.
{ config, lib, pkgs, ... }:

let
  cfgHome = config.xdg.configHome;
  kwrite = "${pkgs.kdePackages.kconfig}/bin/kwriteconfig6";
in

{
  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
    hyprcursor.enable = true;
  };

  home.packages = with pkgs; [
    adw-gtk3
    kdePackages.breeze-icons
    kdePackages.breeze # Breeze/Fusion style bits for KDE apps
    kdePackages.qt6ct
    libsForQt5.qt5ct
    nwg-look
  ];

  # Qt / KDE apps (Dolphin, Ark...): Fusion style, breeze icons and the
  # plasbeach colours that noctalia writes to qt6ct/colors/noctalia.conf and
  # to the KDE colour scheme in kdeglobals. These files stay writable so
  # noctalia and the qt6ct GUI can still change them; we only seed defaults.
  home.activation.qtKdeTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for v in 5 6; do
      f="${cfgHome}/qt''${v}ct/qt''${v}ct.conf"
      if [ ! -e "$f" ]; then
        run mkdir -p "$(dirname "$f")"
        run tee "$f" >/dev/null <<EOF
    [Appearance]
    color_scheme_path=${cfgHome}/qt''${v}ct/colors/noctalia.conf
    custom_palette=true
    icon_theme=breeze-dark
    standard_dialogs=default
    style=Fusion

    [Fonts]
    fixed="MesloLGS Nerd Font,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
    general="Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
    EOF
      fi
    done
    run ${kwrite} --file kdeglobals --group Icons --key Theme breeze-dark
    run ${kwrite} --file kdeglobals --group KDE --key widgetStyle Fusion
    run ${kwrite} --file kdeglobals --group General --key TerminalApplication kitty
  '';

  dconf.settings."org/gnome/desktop/interface" = {
    gtk-theme = "adw-gtk3-dark";
    color-scheme = "prefer-dark";
    icon-theme = "breeze-dark";
    cursor-theme = "Bibata-Modern-Ice";
    cursor-size = 24;
    font-name = "Noto Sans 10";
    monospace-font-name = "MesloLGS Nerd Font 10";
  };
}
