# Disk layout for every host, used by disko both to partition the disk at
# install time and to generate fileSystems for the running system.
#
# GPT: 1 GiB EFI partition + one Btrfs partition with the usual
# subvolumes (@, @home, @nix, @log, @cache, @snapshots).
#
# Called as a function so the installer can pass another disk:
#   disko --mode destroy,format,mount modules/disk.nix --argstr device /dev/sda
# or two partitions that exist already, the rest of their disk is left alone:
#   disko --mode format,mount modules/disk.nix --argstr esp /dev/sda5 --argstr root /dev/sda6
# The installed system finds its partitions by their GPT names (disk-main-ESP and
# disk-main-root, set by disko or by the installer), so it is the same config both ways.
{
  device ? "/dev/nvme0n1",
  esp ? null,
  root ? null,
  ...
}:

let
  opts = [
    "compress=zstd:1"
    "noatime"
  ];

  espContent = {
    type = "filesystem";
    format = "vfat";
    mountpoint = "/boot";
    mountOptions = [ "umask=0077" ];
  };

  rootContent = {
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
in
{
  disko.devices.disk =
    if root != null then
      {
        esp = {
          type = "disk";
          device = esp;
          content = espContent;
        };
        root = {
          type = "disk";
          device = root;
          content = rootContent;
        };
      }
    else
      {
        main = {
          type = "disk";
          inherit device;
          content = {
            type = "gpt";
            partitions = {
              ESP = {
                priority = 1;
                size = "1G";
                type = "EF00";
                content = espContent;
              };
              root = {
                size = "100%";
                content = rootContent;
              };
            };
          };
        };
      };
}
