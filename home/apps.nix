# GUI apps and dev tools (the CachyOS package list, mapped to nixpkgs)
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
}
