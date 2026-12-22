# One on/off switch per entry of features.nix: config.features.<name>, and
# which desktop shell to use: config.desktop.shell
{ lib, ... }:

{
  options.features = lib.listToAttrs (
    map (
      f:
      lib.nameValuePair f.name (
        lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Install ${f.description}.";
        }
      )
    ) (import ../features.nix)
  );

  options.desktop.shell = lib.mkOption {
    type = lib.types.enum [
      "beach"
      "noctalia"
    ];
    default = "beach";
    description = ''
      Bar, launcher, notifications, lock screen, wallpaper...:
      "beach" (home/beach-shell, made for this repo) or "noctalia".
    '';
  };
}
