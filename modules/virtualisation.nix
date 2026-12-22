# Docker, libvirt/QEMU (virt-manager), quickemu, wine.
{
  config,
  lib,
  pkgs,
  user,
  ...
}:

lib.mkIf config.features.virtualisation {
  users.users.${user}.extraGroups = [
    "docker"
    "libvirtd"
    "kvm"
  ];

  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
  };

  virtualisation.libvirtd = {
    enable = true;
    qemu.swtpm.enable = true; # TPM for Windows 11 guests
  };
  programs.virt-manager.enable = true;
  virtualisation.spiceUSBRedirection.enable = true;

  environment.systemPackages = with pkgs; [
    docker-compose
    docker-buildx
    qemu
    quickemu
    swtpm
    wineWow64Packages.waylandFull
    winetricks
  ];

  # Note: multipass was removed from nixpkgs (unmaintained), so it is not
  # here. quickemu or libvirt cover most of the same use.
}
