{ config, pkgs, lib, inputs, spicetify-nix, ... }:

let
  spicePkgs = spicetify-nix.legacyPackages.${pkgs.system};
in
{
  home.username = "plastic";
  home.homeDirectory = "/home/plastic";

  # Allow unfree packages at user level too
  nixpkgs.config.allowUnfree = true;

  # ============================================================
  # SHELL – ZSH
  # ============================================================
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    history = {
      path = "${config.home.homeDirectory}/.bash_history"; # shared with bash like on Arch
      size = 10000;
      save = 10000;
    };
    initExtra = ''
      if [[ $(tty) == *"pts"* ]]; then
        fastfetch --logo-type small
      else
        echo
        if command -v Hyprland &>/dev/null; then
          echo "Start Hyprland with command: uwsm start hyprland.desktop"
        fi
      fi
    '';
    shellAliases = {
      # General
      c        = "clear";
      q        = "exit";
      nf       = "fastfetch";
      ff       = "fastfetch";
      ls       = "eza -a --icons";
      ll       = "eza -al --icons";
      lt       = "eza -a --tree --level=1 --icons";
      shutdown = "systemctl poweroff";
      v        = "nvim";
      vim      = "nvim";
      n        = "nvim";
      wifi     = "nmtui";
      h        = "htop";
      b        = "btop";
      e        = "yazi";
      # NixOS-specific replacements for Arch helpers
      update   = "sudo nixos-rebuild switch --flake ~/nixos#nixos";
      updatepkgs = "sudo nixos-rebuild switch --flake ~/nixos#nixos";
      cleanup  = "sudo nix-collect-garbage -d";
    };
    oh-my-zsh = {
      enable = true;
      # Add plugins you used on Arch here (e.g. git, z, sudo)
      plugins = [ "git" "sudo" "z" ];
    };
  };

  # ============================================================
  # STARSHIP PROMPT
  # ============================================================
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  # ============================================================
  # KITTY TERMINAL
  # ============================================================
  programs.kitty = {
    enable = true;
    font = {
      name = "FiraCode Nerd Font";
      size = 12;
    };
    settings = {
      background_opacity         = "0.7";
      dynamic_background_opacity = "yes";
      confirm_os_window_close    = 0;
      enable_audio_bell          = "no";
      shell                      = "zsh";
    };
    # Colors will be set by pywal; kitty reads ~/.cache/wal/colors-kitty.conf
    extraConfig = ''
      include ~/.cache/wal/colors-kitty.conf
    '';
  };

  # ============================================================
  # GIT
  # ============================================================
  programs.git = {
    enable = true;
    # Fill in your details (or let them stay from your existing ~/.gitconfig)
    userName  = "plastic";
    userEmail = "arnaud@nager.dev";
    extraConfig = {
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
    };
  };

  # ============================================================
  # SPICETIFY (Spotify theming)
  # ============================================================
  programs.spicetify = {
    enable = true;
    # Pick a theme from spicePkgs.themes:
    # Dribbblish, Comfy, Onepunch, Sleek, Bloom, …
    theme  = spicePkgs.themes.Dribbblish;
    colorScheme = "base";
    enabledExtensions = with spicePkgs.extensions; [
      fullAppDisplayMod
      shuffle        # proper shuffle
      hidePodcasts
    ];
  };

  # ============================================================
  # NEXTCLOUD CLIENT (autostart via systemd user service)
  # ============================================================
  services.nextcloud-client = {
    enable       = true;
    startInBackground = true;
  };

  # ============================================================
  # HOME PACKAGES (user-only installs)
  # ============================================================
  home.packages = with pkgs; [
    rofi-emoji       # emoji picker for rofi
    wlr-randr
    geeqie
    loupe
    imv
  ];

  # ============================================================
  # SESSION VARIABLES (mirrors Hyprland envvars.conf)
  # ============================================================
  home.sessionVariables = {
    EDITOR                     = "nvim";
    XCURSOR_SIZE               = "24";
    QT_QPA_PLATFORMTHEME       = "qt6ct";
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
  };

  # ============================================================
  # XDG
  # ============================================================
  xdg = {
    enable = true;
    userDirs = {
      enable   = true;
      createDirectories = true;
      # Mirror your symlinks: Documents / Music / Pictures → Nextcloud
      documents = "${config.home.homeDirectory}/Nextcloud/Documents";
      music     = "${config.home.homeDirectory}/Nextcloud/Music";
      pictures  = "${config.home.homeDirectory}/Nextcloud/Pictures";
    };
  };

  # ============================================================
  # DCONF (GTK settings, GNOME schema values)
  # ============================================================
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme     = "prefer-dark";
      gtk-theme        = "adw-gtk3-dark";
      icon-theme       = "Papirus-Dark";
      cursor-theme     = "Bibata-Modern-Classic";
      cursor-size      = 24;
      font-name        = "Noto Sans 10";
      monospace-font-name = "FiraCode Nerd Font Mono 12";
    };
  };

  home.stateVersion = "25.05";
}
