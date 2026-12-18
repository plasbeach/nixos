# plastic beach — NixOS config

Flake for the `beach` laptop (Intel i5-1334U, Intel UHD, 32 GB), ported from
the CachyOS setup: **Hyprland (Lua config) via UWSM + Noctalia shell +
noctalia-greeter**, fish, kitty, and the same app list.

## Layout

```
flake.nix                 inputs: nixpkgs-unstable, home-manager, spicetify-nix
hosts/beach/              host entry, hardware-configuration.nix, disk.nix (disko Btrfs layout)
installer/                USB installer ISO + install-beach script
modules/
  system.nix              boot (systemd-boot, plymouth, latest kernel), nix, locale, user
  hardware.nix            Intel GPU, bluetooth, power (ppd, intel-lpmd, ananicy-cpp + CachyOS rules), pipewire, printing/scanning
  networking.nix          NetworkManager (iwd backend, OpenVPN), firewall, resolved
  desktop.nix             Hyprland + UWSM, noctalia-greeter (greetd), portals, keyring, fonts
  packages.nix            system CLI tools
  virtualisation.nix      docker, libvirt/virt-manager, quickemu, wine
  snapshots.nix           snapper (only when / is Btrfs)
home/
  default.nix             home-manager entry
  hyprland.nix            links home/hypr/** to ~/.config/hypr, writes ~/.config/uwsm/env
  hypr/                   hyprland.lua + config/*.lua (same module split as on CachyOS)
  noctalia.nix            noctalia as a systemd user service
  noctalia/               drop config.toml and palettes/*.json here to make them declarative
  theming.nix             Bibata cursor, adw-gtk3, breeze icons, qt6ct
  shell.nix terminal.nix apps.nix spicetify.nix git.nix
```

## Bootable USB installer

The flake builds its own installer ISO with this repo on it and an
`install-beach` command:

```sh
nix build .#iso                      # on any machine with Nix
sudo dd if=result/iso/nixos-beach-installer.iso of=/dev/sdX bs=4M status=progress oflag=sync
# (or copy the .iso to a Ventoy stick)
```

Boot the laptop from the key (UEFI), then:

```sh
nmtui                 # connect to wifi
sudo install-beach    # pick the disk -> ERASES it -> installs
```

The script partitions the disk with disko (`hosts/beach/disk.nix`: 1 GiB EFI +
Btrfs with `@ @home @nix @log @cache @snapshots`, zstd), clones this repo to
`~/nixos` (falls back to the copy on the key), generates
`hardware-configuration.nix`, runs `nixos-install`, and asks for your
password. Reboot, log in, done. Commit the new `hardware-configuration.nix`
and `flake.lock` from `~/nixos` afterwards.

## Wallpaper and font

`assets/` holds the personal look: the *Home of the Postiers* wallpaper
(3840×2400 webp, made from the 6400×4000 original) and the **Gothic Terminal** pixel font from the
plasbeach repo. They are the defaults for:

- Noctalia: shell font + default wallpaper (also linked into `~/Pictures/Wallpapers`)
- noctalia-greeter: font + login background
- kitty and the system monospace font (Meslo Nerd Font fills in icons and box drawing)

If you drop your own `home/noctalia/config.toml` in, add `shell.font_family = "Gothic Terminal"`
and `[wallpaper.default] path = "~/Pictures/Wallpapers/postiers.webp"` to it.

## Colours

Colour profiles live in `assets/palettes/` as Noctalia palettes. Pick one in
Noctalia's **Settings > Appearance > custom palette**:

| profile | look |
|---|---|
| `plasbeach` (default) | the plasbeach Firefox theme: near-black violet `#0b0616`, `#b08cff` / `#7c4dff` accents |
| `plasbeach-midnight` | darkest, almost black `#06030c`, indigo-violet accents |
| `plasbeach-postiers` | saturated purple `#1a0e3a` sampled from the wallpaper |
| `plasbeach-mauve` | dark plum `#100815`, mauve / pink accents |

Terminal colours stay in blues, purples, mauve and pink in every profile.
Noctalia pushes the profile to GTK 3/4, Qt/KDE (Dolphin & co., through kdeglobals),
kitty, alacritty, btop, Hyprland's borders (`~/.config/hypr/noctalia.lua`, read by
`home/hypr/config/colors.lua`) and the login screen (Synced). Spotify keeps the
default profile's colours (`home/spicetify.nix`). Drop another `.json` in
`assets/palettes/` to add a profile.

## Firefox bookmarks in the launcher

`home/noctalia/plugins/firefox-bookmarks` is a small Noctalia plugin. Type in
the launcher as usual and matching Firefox bookmarks appear under the apps;
`/bm something` searches only bookmarks. It reads a copy of each profile's
`places.sqlite`, so it works with Firefox open or closed, and refreshes when
the bookmarks change.

## Install / switch

```sh
# first time (on the installed NixOS):
git clone https://github.com/plasbeach/nixos ~/nixos
cd ~/nixos
sudo nixos-generate-config --no-filesystems --show-hardware-config > hosts/beach/hardware-configuration.nix
nix flake lock
sudo nixos-rebuild switch --flake .#beach

# after that, the fish aliases do it:
rebuild   # switch to the current config
update    # update flake inputs + switch
cleanup   # delete generations older than 14 days
```

New files must be `git add`-ed before a rebuild, flakes ignore untracked files.

## Bring your CachyOS dotfiles over

The Hyprland Lua files here were rebuilt from the summary and checked with
`Hyprland --verify-config` (0.57.2). Your real files are better: copy
`~/.config/hypr/config/*.lua` from CachyOS into `home/hypr/config/`, keeping
`variables.lua` / `colors.lua` or adjusting the `require`s.

For Noctalia, copy `~/.config/noctalia/config.toml` to `home/noctalia/config.toml`
and `~/.config/noctalia/palettes/*.json` (e.g. `dainbramage-home-of-the-postiers-sft.json`)
to `home/noctalia/palettes/`. Without them noctalia starts with defaults and
stays editable from its Settings window.

## Differences from CachyOS

| CachyOS | Here |
|---|---|
| linux-cachyos kernel | `linuxPackages_latest` (no CachyOS kernel in nixpkgs) |
| manual Btrfs layout | disko-managed Btrfs subvolumes (file systems are declared in `disk.nix`) |
| GRUB + grub-btrfs | systemd-boot; every rebuild is a boot entry to roll back to |
| ufw | NixOS firewall (deny incoming by default) |
| pacman / paru / yay / snap | nix; `nix-ld` for random binaries |
| multipass (snap) | not available (removed from nixpkgs); use quickemu or virt-manager |
| intellij-idea-oss | `intellij-idea` (unified build; idea-oss is marked insecure in nixpkgs) |
| whatsapp-linux-desktop | `whatsapp-electron` |
| spicetify theme TUI | `sleek` for now; TUI isn't in spicetify-nix, add it as a custom theme |
| Steam | not installed (wasn't in the package list); add `programs.steam.enable = true;` if you want it |
