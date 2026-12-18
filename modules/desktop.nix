# Hyprland (via UWSM) + noctalia-greeter on greetd, portals, keyring, fonts.
{ pkgs, user, ... }:

let
  plasbeach = pkgs.callPackage ../assets { };
  wallpaper = "${plasbeach}/share/wallpapers/postiers.webp";
in

{
  # ── Compositor ────────────────────────────────────────────────────────────
  programs.hyprland = {
    enable = true;
    withUWSM = true; # same as CachyOS: Hyprland is started through UWSM
    xwayland.enable = true;
  };

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # ── Login: greetd + noctalia-greeter ──────────────────────────────────────
  services.displayManager.noctalia-greeter = {
    enable = true;
    # lets noctalia push its look to the greeter without a password prompt
    passwordlessSyncUsers = [ user ];
    cursorTheme = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
    };
    settings = {
      cursor = {
        theme = "Bibata-Modern-Ice";
        size = 24;
      };
      keyboard.layout = "us";
      appearance = {
        font_family = "Gothic Terminal";
        theme_mode = "dark";
        # plasbeach palette, same as the shell (assets/plasbeach-palette.json)
        scheme = "Synced";
        palette = {
          primary = "#b9a0ff";
          on_primary = "#121019";
          secondary = "#7c4dff";
          on_secondary = "#ffffff";
          tertiary = "#2dd4bf";
          on_tertiary = "#121019";
          error = "#f87171";
          on_error = "#121019";
          surface = "#121019";
          on_surface = "#ece8f4";
          surface_variant = "#1c1826";
          on_surface_variant = "#a49db5";
          outline = "#3d3552";
          shadow = "#000000";
          hover = "#2e2150";
          on_hover = "#d4c2ff";
        };
        wallpaper = {
          path = wallpaper;
          fill_mode = "crop";
        };
      };
    };
  };

  # ── Session services ──────────────────────────────────────────────────────
  security.polkit.enable = true; # noctalia has its own polkit agent
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  programs.seahorse.enable = true;
  programs.dconf.enable = true;
  services.gvfs.enable = true; # trash, mtp, network shares in Dolphin
  services.udisks2.enable = true;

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
