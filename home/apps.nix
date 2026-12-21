# GUI apps and dev tools
{ lib, pkgs, ... }:

{
  home.packages = with pkgs; [
    # files / utils
    kdePackages.dolphin
    kdePackages.ark
    kdePackages.kio-extras
    kdePackages.ffmpegthumbs
    meld
    gnome-text-editor
    gnome-calculator
    pavucontrol
    qview

    # internet / chat
    thunderbird
    discord
    whatsapp-electron
    qbittorrent
    bitwarden-desktop

    # office / school
    onlyoffice-desktopeditors
    xournalpp
    geogebra6
    typst
    simple-scan

    # media
    vlc

    # dev
    intellij-idea # unified IntelliJ, free tier = old Community (idea-oss is marked insecure)
    python3
    gcc
    gnumake
    (lib.hiPrio kubectl) # minikube also ships a bin/kubectl
    minikube
    terraform
    azure-cli
    claude-code

    # gaming
    prismlauncher
  ];

  services.nextcloud-client = {
    enable = true;
    startInBackground = true;
  };

  # Typst lecture-notes template (HEIA-FR / HES-SO), usable from any document:
  #   #import "@local/lesson-template:0.1.0": *
  xdg.dataFile."typst/packages/local/lesson-template/0.1.0".source =
    ../assets/typst/lesson-template;

  # `fetch` spins the plasbeach logo (assets/logo/plasbeach-logo.txt) in 3D
  # instead of the distro logo: only the logo's strips are solid, coloured by
  # part (blue frame, magenta diamond band, pink squares, white steps).
  # This file also picks which info lines show, in order.
  xdg.configFile."fetch/logo.txt".source = ../assets/logo/plasbeach-logo.txt;
  xdg.configFile."fetch/config".text = ''
    os
    host
    kernel
    uptime
    packages
    shell
    wm
    terminal
    font
    ---
    cpu
    gpu
    memory
    disk
    battery
    ip
    ---
    colors
    label_color=38;2;157;92;255
    logo_outer=38;2;106;43;255
    logo_inner=38;2;217;54;255
    spin=y
    shading_mode=ascii
    solid_edges=1
  '';
}
