# Boot, nix, locale, users — the base of the system.
{ config, pkgs, user, host, profile, ... }:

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
    flake = "/home/${user}/nixos#${host}";
    operation = "boot";
    dates = "daily";
    randomizedDelaySec = "30min";
    persistent = true; # catch up at boot if the laptop was off
    allowReboot = false;
    upgrade = false; # inputs are updated by the preStart below, not channels
  };
  systemd.services.nixos-upgrade.preStart = ''
    # right after waking up the wifi is not back yet: give it 5 minutes
    for _ in $(seq 60); do
      ${pkgs.curl}/bin/curl -sf --max-time 5 -o /dev/null https://cache.nixos.org/nix-cache-info && break
      sleep 5
    done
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
    description = if profile == "plasbeach" then "plasbeach" else user;
    shell = pkgs.fish;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
      "input"
      "scanner"
      "lp"
    ];
  };

  security.sudo.wheelNeedsPassword = true;
}
