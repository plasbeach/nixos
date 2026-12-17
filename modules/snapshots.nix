# Snapper snapshots, like on CachyOS. Only turns on when / is Btrfs,
# so the config still builds on the current ext4 test install.
{ config, lib, pkgs, user, ... }:

let
  rootIsBtrfs = (config.fileSystems."/".fsType or "") == "btrfs";
in
lib.mkIf rootIsBtrfs {
  services.btrfs.autoScrub.enable = true;

  services.snapper = {
    snapshotRootOnBoot = true;
    configs.root = {
      SUBVOLUME = "/";
      ALLOW_USERS = [ user ];
      TIMELINE_CREATE = true;
      TIMELINE_CLEANUP = true;
      TIMELINE_LIMIT_HOURLY = 5;
      TIMELINE_LIMIT_DAILY = 7;
      TIMELINE_LIMIT_WEEKLY = 2;
      TIMELINE_LIMIT_MONTHLY = 1;
      TIMELINE_LIMIT_YEARLY = 0;
    };
  };

  environment.systemPackages = [ pkgs.btrfs-assistant ];
}
