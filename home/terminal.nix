# kitty (main) + alacritty
{ lib, ... }:

{
  programs.kitty = {
    enable = true;
    font = {
      name = "MesloLGS Nerd Font";
      size = 10;
    };
    settings = {
      background_opacity = "0.6";
      cursor_trail = 1;
      window_padding_width = 25;
      confirm_os_window_close = 0;
      enable_audio_bell = false;
    };
    # Noctalia writes the colours here
    extraConfig = ''
      include themes/noctalia.conf
    '';
  };
  # Noctalia's kitty hook rewrites kitty.conf; let home-manager take it back
  # on every switch instead of failing.
  xdg.configFile."kitty/kitty.conf".force = lib.mkForce true;

  programs.alacritty.enable = true;
}
