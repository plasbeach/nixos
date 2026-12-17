# Cursor, GTK/Qt themes and icons. Colours come from Noctalia's templates
# (GTK3/4, KDE colour scheme, qt6ct, kitty, alacritty, btop), so the
# GTK/Qt config files are left writable on purpose.
{ pkgs, ... }:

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
