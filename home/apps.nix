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

  # IntelliJ with the plasbeach themes built in (assets/editor-themes): as a
  # normal user plugin it would ask where to get updates on every start.
  editor-themes = pkgs.callPackage ../assets/editor-themes { };
  intellij = pkgs.intellij-idea.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      cp ${editor-themes}/plasbeach-intellij.jar $out/intellij-idea/plugins/
      rm -f $out/intellij-idea/plugins/plugin-classpath.txt # cached list of the plugins
    '';
  });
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
      intellij # unified IntelliJ, free tier = old Community (idea-oss is marked insecure)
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
