# NixOS Configuration
# Edit this configuration file to define what should be installed on your system.
# Help is available in the configuration.nix(5) man page and in the NixOS manual.

{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # =============================================================================
  # BOOT CONFIGURATION
  # =============================================================================
  
  boot.loader = {
    grub.enable = false;
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  # =============================================================================
  # NETWORK CONFIGURATION
  # =============================================================================
  
  networking = {
    hostName = "nixos";
    networkmanager.enable = true;
  };

  # =============================================================================
  # LOCALIZATION
  # =============================================================================
  
  time.timeZone = "Europe/Zurich";
  i18n.defaultLocale = "en_US.UTF-8";

  # =============================================================================
  # HARDWARE & GRAPHICS
  # =============================================================================
  
  hardware.graphics.enable = true;

  # =============================================================================
  # DISPLAY & DESKTOP ENVIRONMENT
  # =============================================================================
  
  # X11 windowing system
  services.xserver = {
    enable = true;
    xkb = {
      layout = "us";
      variant = "";
    };
  };

  # KDE Plasma Desktop Environment
  services.displayManager.sddm = {
    enable = true;
    theme = "where_is_my_sddm_theme";
  };
  services.desktopManager.plasma6.enable = true;
  environment.plasma6.excludePackages = [ pkgs.kdePackages.oxygen ];

  # Niri compositor
  programs.niri.enable = true;

  # =============================================================================
  # AUDIO CONFIGURATION
  # =============================================================================
  
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # =============================================================================
  # SECURITY & AUTHENTICATION
  # =============================================================================
  
  # KDE Wallet integration
  security.pam.services = {
    sddm.enableKwallet = true;
    login.enableKwallet = true;
  };

  # =============================================================================
  # TERMINAL CONFIGURATION
  # =============================================================================
  
  # Set Alacritty as default terminal
  environment.sessionVariables = {
    TERMINAL = "alacritty";
  };
  
  # Configure Super+Enter shortcut for terminal
  environment.etc."xdg/kglobalshortcutsrc".text = ''
    [kwin]
    Window Close=Alt+F4,Alt+F4,Close Window
    
    [org.kde.kglobalaccel]
    halt=none,none,Halt
    
    [Custom Shortcuts 1]
    Comment=Launch Alacritty
    Enabled=true
    Name=Launch Terminal
    Type=COMMAND_URL
    
    [Custom Shortcuts 1][1]
    Comment=Launch Alacritty terminal
    Enabled=true
    Name=Launch Terminal
    Type=COMMAND_URL
    
    [Custom Shortcuts 1][1][Triggers]
    Comment=Simple_action
    Gestures=
    Keys=Meta+Return
    
    [Custom Shortcuts 1][1][Actions]
    ActionsCount=1
    
    [Custom Shortcuts 1][1][Actions][1]
    CommandURL=alacritty
    Type=COMMAND_URL
  '';

  # =============================================================================
  # USER ACCOUNTS
  # =============================================================================
  
  users.users.plastic = {
    isNormalUser = true;
    description = "plasbeach";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
      kdePackages.kate
    ];
  };

  # =============================================================================
  # SYSTEM PACKAGES
  # =============================================================================
  
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    # Core system tools
    vim
    neovim
    git
    wget
    curl
    rsync
    unzip
    zip

    # Terminal & Shell
    alacritty
    starship
    bat
    tree
    btop
    fastfetch
    fzf
    zsh

    # KDE components & themes
    kdePackages.kwallet
    kdePackages.kwalletmanager
    kdePackages.kwallet-pam
    nordic
    where-is-my-sddm-theme

    # Media & Entertainment
    spotify

    # Communication & Productivity
    thunderbird
    discord
    nextcloud-client
    bitwarden-desktop
    libreoffice-fresh

    # Graphics & Design
    gimp3
    inkscape
    xournalpp

    # Utilities
    gnome-calculator
    resources

    # Development tools
    jetbrains.idea-ultimate
    claude-code
    github-cli

    # Virtualization & Containers
    docker-compose
    docker-buildx
    qemu_kvm
    spice-vdagent
    swtpm

    # Windows compatibility
    wine
    winetricks
    freerdp

    # Network tools
    bind
    dnsmasq
    bridge-utils

    # Fun
    cowsay
  ];

  # =============================================================================
  # SERVICES
  # =============================================================================
  
  # Printing support
  services.printing.enable = true;
  
  # Firefox browser
  programs.firefox.enable = true;

  # =============================================================================
  # SYSTEM VERSION
  # =============================================================================
  
  # This value determines the NixOS release from which the default settings
  # for stateful data were taken. Leave this value at the release version
  # of the first install of this system.
  system.stateVersion = "25.11";
}