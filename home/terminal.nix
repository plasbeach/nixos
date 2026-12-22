# kitty (main) + alacritty
{ lib, osConfig, ... }:

{
  programs.kitty = {
    enable = true;
    font = {
      # pixel font on an 8x16 grid: 12 pt = 16 px, its sharpest size
      name = "Gothic Terminal";
      size = 12;
    };
    settings = {
      symbol_map = "U+E000-U+F8FF,U+2500-U+259F MesloLGS Nerd Font"; # icons + box drawing
      background_opacity = "0.6";
      cursor_trail = 1;
      window_padding_width = 25;
      confirm_os_window_close = 0;
      enable_audio_bell = false;
    };
    # The desktop shell writes the colours of the active profile here
    extraConfig = ''
      include themes/${osConfig.desktop.shell}.conf
    '';
  };
  # A theme hook may rewrite kitty.conf; let home-manager take it back
  # on every switch instead of failing.
  xdg.configFile."kitty/kitty.conf".force = lib.mkForce true;

  programs.alacritty.enable = true;
}
