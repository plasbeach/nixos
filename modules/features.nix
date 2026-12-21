# One on/off switch per entry of features.nix: config.features.<name>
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
}
