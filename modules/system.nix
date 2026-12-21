# Boot, nix, locale, users — the base of the system.
{ config, pkgs, user, ... }:

{
  # ── Boot ──────────────────────────────────────────────────────────────────
  # systemd-boot: every rebuild is a boot entry, so rolling back is just
  # picking an older generation.
  boot = {
    loader = {
      systemd-boot.enable = true;
      systemd-boot.configurationLimit = 15;
      efi.canTouchEfiVariables = true;
      # Boot the newest generation straight away; hold Space while the laptop
      # starts to get the menu (older generations / rollback).
      timeout = 0;
      systemd-boot.editor = false;
    };

    # Load the Intel GPU driver in the initrd so the screen switches to its
    # native 1920x1200 once, right at the start, instead of again later.
    initrd.kernelModules = [ "i915" ];

    # Latest stable kernel; switch to pkgs.linuxPackages (LTS) if
    # something breaks.
    kernelPackages = pkgs.linuxPackages_latest;

    # Plymouth splash, quiet boot
    plymouth.enable = true;
    consoleLogLevel = 3;
    kernelParams = [ "quiet" "splash" "udev.log_priority=3" ];
  };

  # Compressed swap in RAM
  zramSwap.enable = true;

  # ── Nix ───────────────────────────────────────────────────────────────────
  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
      trusted-users = [ "root" "@wheel" ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };
  nixpkgs.config.allowUnfree = true;

  # Automatic updates, every day: pull the latest stable/unstable/home-manager
  # revisions into ~/nixos/flake.lock (as you, so the file stays yours), then
  # build the new system and make it the default for the next boot. Nothing
  # changes under a running session; reboot to get it. `git diff flake.lock`
  # shows what moved; commit it when you like. Logs: journalctl -u nixos-upgrade
  system.autoUpgrade = {
    enable = true;
    flake = "/home/${user}/nixos#beach";
    operation = "boot";
    dates = "daily";
    randomizedDelaySec = "30min";
    persistent = true; # catch up at boot if the laptop was off
    allowReboot = false;
    upgrade = false; # inputs are updated by the preStart below, not channels
  };
  systemd.services.nixos-upgrade.preStart = ''
    ${pkgs.util-linux}/bin/runuser -u ${user} -- env HOME=/home/${user} \
      ${config.nix.package}/bin/nix flake update --flake /home/${user}/nixos
  '';

  # Run unpatched binaries (IntelliJ plugins, downloaded tools, ...)
  programs.nix-ld.enable = true;

  # ── Locale ────────────────────────────────────────────────────────────────
  time.timeZone = "Europe/Zurich";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  # ── User ──────────────────────────────────────────────────────────────────
  programs.fish.enable = true;
  programs.zsh.enable = true;

  users.users.${user} = {
    isNormalUser = true;
    description = "plasbeach";
    shell = pkgs.fish;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
      "input"
      "docker"
      "libvirtd"
      "kvm"
      "scanner"
      "lp"
    ];
  };

  security.sudo.wheelNeedsPassword = true;
}
