# Cursor, GTK/Qt themes and icons. Colours come from Noctalia's templates
# (GTK3/4, KDE colour scheme, kitty, alacritty, btop), so the
# GTK/Qt config files are left writable on purpose.
{ lib, pkgs, ... }:

let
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
    nwg-look
  ];

  # Qt / KDE apps (Dolphin, Ark...): KDE platform theme (modules/desktop.nix)
  # reading kdeglobals, where noctalia merges the plasbeach colour scheme.
  # kdeglobals stays writable for noctalia, so we only set a few keys.
  home.activation.qtKdeTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${kwrite} --file kdeglobals --group Icons --key Theme breeze-dark
    run ${kwrite} --file kdeglobals --group KDE --key widgetStyle Breeze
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
