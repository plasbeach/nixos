# Disk layout for beach, used by disko both to partition the disk at
# install time and to generate fileSystems for the running system.
#
# GPT: 1 GiB EFI partition + one Btrfs partition with CachyOS-style
# subvolumes (@, @home, @nix, @log, @cache, @snapshots).
#
# Called as a function so the installer can pass another disk:
#   disko --mode destroy,format,mount hosts/beach/disk.nix --argstr device /dev/sda
{
  device ? "/dev/nvme0n1",
  ...
}:

let
  opts = [
    "compress=zstd:1"
    "noatime"
  ];
in
{
  disko.devices.disk.main = {
    type = "disk";
    inherit device;
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          priority = 1;
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        root = {
          size = "100%";
          content = {
            type = "btrfs";
            extraArgs = [
              "-f"
              "-L"
              "nixos"
            ];
            subvolumes = {
              "/@" = {
                mountpoint = "/";
                mountOptions = opts;
              };
              "/@home" = {
                mountpoint = "/home";
                mountOptions = opts;
              };
              "/@nix" = {
                mountpoint = "/nix";
                mountOptions = opts;
              };
              "/@log" = {
                mountpoint = "/var/log";
                mountOptions = opts;
              };
              "/@cache" = {
                mountpoint = "/var/cache";
                mountOptions = opts;
              };
              # snapper keeps its snapshots of / here
              "/@snapshots" = {
                mountpoint = "/.snapshots";
                mountOptions = opts;
              };
            };
          };
        };
      };
    };
  };
}
