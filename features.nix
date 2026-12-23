# Optional parts of the system. The beach host gets all of them
# but the ones turned off in hosts/beach/default.nix; the generic
# host gets the ones picked in the installer (saved in hosts/generic/local.nix,
# change them there and rebuild).
#
# To add one: an entry here (the installer asks for it automatically), then
# `lib.mkIf config.features.<name>` (NixOS) or `osConfig.features.<name>`
# (home-manager) where it is set up.
[
  {
    name = "wallpaper";
    description = "the Home of the Postiers wallpaper";
  }
  {
    name = "firefoxTheme";
    description = "the plasbeach Firefox theme + purple DuckDuckGo";
  }
  {
    name = "spotify";
    description = "Spotify with the plasbeach theme";
  }
  {
    name = "nextcloud";
    description = "the Nextcloud desktop client";
  }
  {
    name = "office";
    description = "office apps (OnlyOffice, Xournal++, Thunderbird)";
  }
  {
    name = "chat";
    description = "Discord and WhatsApp";
  }
  {
    name = "extras";
    description = "Bitwarden, qBittorrent and Meld";
  }
  {
    name = "dev";
    description = "developer tools (IntelliJ, VS Code, Python, gcc, kubectl, minikube, Terraform, Azure CLI, Claude Code)";
  }
  {
    name = "virtualisation";
    description = "Docker, virt-manager/QEMU, quickemu and Wine";
  }
  {
    name = "gaming";
    description = "Prism Launcher (Minecraft)";
  }
  {
    name = "steam";
    description = "Steam";
  }
  {
    name = "obs";
    description = "OBS Studio (streaming and recording)";
  }
  {
    name = "blender";
    description = "Blender (3D)";
  }
  {
    name = "gimp";
    description = "GIMP (pictures)";
  }
  {
    name = "phone";
    description = "the phone link (KDE Connect, for iPhone and Android)";
  }
  {
    name = "fractals";
    description = "Mandelbulb3D (3D fractals) and Wine to run it";
  }
]
