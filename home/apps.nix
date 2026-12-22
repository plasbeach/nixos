# GUI apps and dev tools. Groups other than the base one follow the switches
# in features.nix.
{
  lib,
  pkgs,
  osConfig,
  ...
}:

let
  on = osConfig.features;
in
{
  home.packages =
    with pkgs;
    [
      # files / utils
      kdePackages.dolphin
      kdePackages.ark
      kdePackages.kio-extras
      kdePackages.ffmpegthumbs
      gnome-text-editor
      gnome-calculator
      pavucontrol
      qview
      simple-scan

      # media
      vlc
    ]
    ++ lib.optionals on.office [
      onlyoffice-desktopeditors
      xournalpp
      thunderbird
    ]
    ++ lib.optionals on.chat [
      discord
      whatsapp-electron
    ]
    ++ lib.optionals on.extras [
      bitwarden-desktop
      qbittorrent
      meld
    ]
    ++ lib.optionals on.dev [
      intellij-idea # unified IntelliJ, free tier = old Community (idea-oss is marked insecure)
      python3
      gcc
      gnumake
      (lib.hiPrio kubectl) # minikube also ships a bin/kubectl
      minikube
      terraform
      azure-cli
      claude-code
    ]
    ++ lib.optionals on.gaming [
      prismlauncher
    ];

  services.nextcloud-client = lib.mkIf on.nextcloud {
    enable = true;
    startInBackground = true;
  };
}
