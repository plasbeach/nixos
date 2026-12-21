# Placeholder: the installer replaces this file with the one generated for
# your machine. To refresh it by hand, keep it filesystem-free (disko does
# the file systems):
#   sudo nixos-generate-config --no-filesystems --show-hardware-config > hosts/generic/hardware-configuration.nix
{ lib, modulesPath, ... }:

{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];
  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "nvme"
    "usb_storage"
    "sd_mod"
  ];
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
