# Cursor, GTK/Qt themes and icons. Colours come from the desktop shell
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
  # reading kdeglobals, where the desktop shell merges the plasbeach colours.
  # kdeglobals stays writable for that, so we only set a few keys.
  home.activation.qtKdeTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${kwrite} --file kdeglobals --group Icons --key Theme breeze-dark
    run ${kwrite} --file kdeglobals --group KDE --key widgetStyle Breeze
    # shades of near-black windows stay dark (the default, 7, makes them almost
    # white: Nextcloud's panels)
    run ${kwrite} --file kdeglobals --group KDE --key contrast 0
    run ${kwrite} --file kdeglobals --group General --key TerminalApplication kitty
  '';

  # Firefox profiles may still link chrome/userContent.css to the old website
  # themes (~/.config/plasbeach/userContent.css): drop that link and put back
  # a userContent.css.bak that was moved aside for it.
  home.activation.firefoxRemoveWebThemes = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for root in "$HOME/.mozilla/firefox" "''${XDG_CONFIG_HOME:-$HOME/.config}/mozilla/firefox"; do
      [ -d "$root" ] || continue
      for target in "$root"/*/chrome/userContent.css; do
        [ -L "$target" ] || continue
        case "$(readlink "$target")" in
          */plasbeach/userContent.css)
            run rm "$target"
            if [ -e "$target.bak" ]; then run mv "$target.bak" "$target"; fi
            ;;
        esac
      done
    done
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
