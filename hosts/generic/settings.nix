# Settings of the generic host. The installer writes local.nix next to this
# file with your answers; these defaults only let the flake evaluate without it.
{
  user = "user";
  hostName = "nixos";
  timeZone = "Europe/Zurich";
  features = { }; # all on unless turned off here
}
// (if builtins.pathExists ./local.nix then import ./local.nix else { })
