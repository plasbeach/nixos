# System-wide CLI tools. GUI apps live in home/apps.nix.
{ pkgs, ... }:

{
  programs.firefox = {
    enable = true;
    # plasbeach website themes (home/web-themes.nix) live in userContent.css,
    # which Firefox only reads with this pref. Sites are asked for their dark theme.
    preferences = {
      "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
      "layout.css.prefers-color-scheme.content-override" = 0;
    };
    preferencesStatus = "default"; # still changeable in about:config
  };
  programs.git.enable = true;

  services.locate = {
    enable = true; # plocate
    package = pkgs.plocate;
  };

  environment.systemPackages = with pkgs; [
    # editors
    vim
    micro
    nano

    # basics
    wget
    curl
    rsync
    unzip
    zip
    file
    tree
    ripgrep
    fd
    jq

    # monitoring
    btop
    glances
    duf
    fastfetch
    fetch # spinning 3D distro logo + system info
    pciutils
    usbutils
    lm_sensors

    # power / hardware
    brightnessctl
    playerctl
    wl-clipboard
    libnotify

    # network / security
    nmap
    openssh
    dig
  ];
}
