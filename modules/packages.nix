# System-wide CLI tools. GUI apps live in home/apps.nix.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  # DuckDuckGo's own appearance settings (duckduckgo.com/params), filled from
  # the default colour profile, so only the search pages get the plasbeach look.
  palette = (builtins.fromJSON (builtins.readFile ../assets/palettes/plasbeach.json)).dark;
  hex = c: lib.removePrefix "#" c;
  # Kept simple: DuckDuckGo's own dark theme, the palette's background and
  # purple result titles. Font, URLs and snippets stay DuckDuckGo's defaults.
  ddgParams = {
    kae = "d"; # dark theme
    k7 = hex palette.surface; # page background
    kj = hex palette.surface; # header, same as the page
    k9 = hex palette.primary; # result titles
  };
  ddgQuery = lib.concatStringsSep "&" (
    lib.mapAttrsToList (k: v: "${k}=${lib.escapeURL v}") ddgParams
  );
in
{
  programs.firefox = {
    enable = true;
    # autoconfig (firefox-theme.nix, firefox-endotitre.nix) needs to reach
    # Firefox internals
    package = lib.mkIf (config.programs.firefox.autoConfig != "") (
      pkgs.firefox.override {
        extraAutoConfig = ''pref("general.config.sandbox_enabled", false);'';
      }
    );
    policies.SearchEngines = lib.mkIf config.features.firefoxTheme {
      Add = [
        {
          Name = "DuckDuckGo plasbeach";
          URLTemplate = "https://duckduckgo.com/?q={searchTerms}&${ddgQuery}";
          SuggestURLTemplate = "https://duckduckgo.com/ac/?q={searchTerms}&type=list";
          IconURL = "https://duckduckgo.com/favicon.ico";
          Alias = "@ddg";
        }
      ];
      Default = "DuckDuckGo plasbeach";
      Remove = [ "DuckDuckGo" ]; # the stock one, without the colours
    };
  };
  programs.git.enable = true;
  programs.steam.enable = config.features.steam;

  # Phone link. This opens its ports (1714-1764), the daemon is in home/apps.nix.
  programs.kdeconnect.enable = config.features.phone;
  # iPhone over the cable: its photos in Dolphin
  services.usbmuxd.enable = config.features.phone;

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
    openvpn # also in NetworkManager, see networking.nix
    openssh
    dig
  ];
}
