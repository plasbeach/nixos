# System-wide CLI tools. GUI apps live in home/apps.nix.
{ pkgs, ... }:

{
  programs.firefox.enable = true;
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
    fetch # spinning 3D distro logo + system info (fetch-git on the AUR)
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
