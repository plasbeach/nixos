# Boot, nix, locale, users — the base of the system.
{ pkgs, user, ... }:

{
  # ── Boot ──────────────────────────────────────────────────────────────────
  # CachyOS used GRUB + grub-btrfs; on NixOS every rebuild is a boot entry,
  # so systemd-boot is enough to roll back.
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

    # Closest thing to linux-cachyos in plain nixpkgs.
    # Switch to pkgs.linuxPackages (LTS) if something breaks, like the
    # linux-cachyos-lts fallback.
    kernelPackages = pkgs.linuxPackages_latest;

    # Plymouth splash, quiet boot
    plymouth.enable = true;
    consoleLogLevel = 3;
    kernelParams = [ "quiet" "splash" "udev.log_priority=3" ];
  };

  # CachyOS ships zram by default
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
