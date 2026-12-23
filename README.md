# plastic beach — NixOS config

**Hyprland (Lua config) via UWSM + beach-shell (its own desktop shell) + noctalia-greeter**, fish,
kitty, a purple plasbeach look, and a USB key that installs all of it.

Two setups:

| | `beach` (plasbeach) | `generic` (anyone) |
|---|---|---|
| machine | plasbeach's laptop (Intel i5-1334U, Intel UHD, 32 GB) | any x86_64 PC |
| user | `plastic`, git identity, plasbeach avatar | your own user name, host name, time zone |
| optional parts (`features.nix`) | all but OBS and Blender | the ones you pick in the installer |
| school stuff (Typst template, GeoGebra) | yes | no |

The optional parts: the Postiers wallpaper, the plasbeach Firefox theme +
purple DuckDuckGo, Spotify (spicetify theme), Nextcloud client, office apps,
chat apps, extras (Bitwarden, qBittorrent, Meld), developer tools,
virtualisation (Docker, virt-manager, Wine), gaming, fractals (Mandelbulb3D,
runs on Wine), Steam, OBS, Blender, GIMP, and the phone link (KDE Connect). On the generic setup they are saved in
`hosts/generic/local.nix`; flip one there and rebuild. To add a new
one: an entry in `features.nix` (the installer then asks for it), and
`lib.mkIf config.features.<name>` (or `osConfig.features.<name>` in home/)
where it is set up.

## Layout

```
flake.nix                 inputs: nixpkgs 26.11 (stable), nixpkgs-unstable (Noctalia +
                          greeter only), home-manager 26.11, disko, spicetify-nix,
                          fractal-desktop (the zoomable wallpaper)
assets/                   wallpaper, Gothic Terminal font, palettes/ (colour profiles), cursors/
features.nix              optional parts, one switch each (config.features.<name>)
hosts/beach/              plasbeach's laptop: host entry, Intel bits, hardware-configuration.nix
hosts/generic/            any PC: settings.nix + local.nix (written by the installer)
installer/                USB installer ISO + install-beach script
modules/
  features.nix            turns features.nix into NixOS options
  disk.nix                disko Btrfs layout (both hosts)
  system.nix              boot (systemd-boot, plymouth, latest kernel), nix, locale, user
  hardware.nix            Intel GPU, bluetooth, power (ppd, intel-lpmd, ananicy-cpp), pipewire, printing/scanning
  networking.nix          NetworkManager (iwd backend, OpenVPN), firewall, resolved
  desktop.nix             Hyprland + UWSM, noctalia-greeter (greetd), portals, keyring, fonts
  packages.nix            system CLI tools
  virtualisation.nix      docker, libvirt/virt-manager, quickemu, wine
  fractals.nix            Mandelbulb3D and Wine
  snapshots.nix           snapper (only when / is Btrfs)
pkgs/mandelbulb3d.nix     Mandelbulb3D wrapped with Wine (files in ~/.local/share/mandelbulb3d)
home/
  default.nix             home-manager entry
  hyprland.nix            links home/hypr/** to ~/.config/hypr, writes ~/.config/uwsm/env
  hypr/                   hyprland.lua + config/*.lua, one file per topic
  beach-shell.nix         the desktop shell: `beach` command, services
  beach-shell/            its QML files and settings, see beach-shell/README.md
  noctalia.nix            the other desktop shell, used when desktop.shell = "noctalia"
  noctalia/               drop config.toml and palettes/*.json here to make them declarative
  theming.nix             mouse cursor, adw-gtk3, breeze icons, KDE theme for Qt apps
  shell.nix terminal.nix apps.nix spicetify.nix git.nix
  plasbeach.nix           beach only: git identity, Typst template, GeoGebra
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
sudo install-beach    # plasbeach or generic -> pick the disk -> ERASES it -> installs
```

No custom ISO at hand? Any NixOS live USB works too:

```sh
sudo nix --extra-experimental-features 'nix-command flakes' run github:plasbeach/nixos#install-beach
```

The script first fetches the latest version of this repo from GitHub (public,
no login; falls back to the copy on the key when offline), so an old USB key
still installs the current config. It then partitions the disk with disko
(`modules/disk.nix`: 1 GiB EFI + Btrfs with
`@ @home @nix @log @cache @snapshots`, zstd), puts the repo in `~/nixos`, generates
`hardware-configuration.nix`, runs `nixos-install`, and asks for your
password. Reboot, log in, done. Commit the new `hardware-configuration.nix`
and `flake.lock` from `~/nixos` afterwards.

## Wallpaper and font

The `beach` desktop starts with a live fractal instead of a picture: hold click on
the empty desktop to zoom in where you point, right click to zoom out. `Super+F` has
its options: eight fractals, start over, automatic zoom. It follows the colour
profile. `Super+Shift+W` puts a picture instead. It comes from
[fractal-desktop](https://github.com/plasbeach/fractal-desktop).

`assets/` holds the personal look: the *Home of the Postiers* wallpaper
(3840×2400 webp, made from the 6400×4000 original) and the **Gothic Terminal** pixel font from the
plasbeach repo. They are the defaults for:

- the desktop shell: font + default wallpaper (also linked into `~/Pictures/Wallpapers`)
- noctalia-greeter: font + login background
- kitty and the system monospace font (Meslo Nerd Font fills in icons and box drawing)

### Logo

The plasbeach logo (`assets/logo/plasbeach-logo.svg`) is on the lock screen, and its simplified
version (`plasbeach-logo-small.svg`) is the control center button of the bar. Both take the colours
of the active profile. To put your own image on the bar: *Logo* in the settings (`Super+Z`), or
`beach logo picture.png`. After 5 idle minutes the screen locks; it turns off after 30 minutes (Settings, or
`idle` in `home/beach-shell/config.json`).
The same logo replaces the Noctalia logo at the bottom of the login screen (noctalia-greeter), and
your user picture is the simplified one: in the control center with the colours of the profile, and
`plasbeach-avatar.png` on the login screen. Your own image of the bar replaces it in both places; for a
different one: *Your picture* in the settings, or `beach picture me.jpg`.

## Colours

Colour profiles live in `assets/palettes/`. Pick one in the settings (`Super+Z`) or with
`beach profile <name>`:

| profile | look |
|---|---|
| `plasbeach` (default) | the plasbeach Firefox theme: near-black violet `#0b0616`, `#9d5cff` / `#6a2bff` accents |
| `plasbeach-midnight` | darkest, almost black `#06030c`, indigo-violet accents |
| `plasbeach-postiers` | saturated purple `#1a0e3a` sampled from the wallpaper |
| `plasbeach-mauve` | dark plum `#100815`, mauve / pink accents |
| `custom` | your own: 5 colours picked in the settings, the rest is worked out from them |
| `wallpaper` | taken from the wallpaper, and again each time it changes |

Terminal colours stay in purples, mauve and pink in the first four: "blue" is a purplish pink
and "cyan" a light mauve.
The shell pushes the profile to GTK 3/4, Qt/KDE (Dolphin & co., through kdeglobals),
kitty, alacritty, btop and Hyprland's borders (`~/.config/hypr/beach.lua`, read by
`home/hypr/config/colors.lua`). Spotify and the login screen keep the default profile's
colours (`home/spicetify.nix`, `modules/desktop.nix`). Drop another `.json` in
`assets/palettes/` to add a profile.

## Phone

Install KDE Connect on the phone, open it on the same wifi, and pair it from the *Phone* button of
the control center (`Super+A`).

| | iPhone | Android |
|---|---|---|
| send files and the clipboard | yes, with the app open on the phone | yes |
| phone notifications on the laptop | no, iOS doesn't let apps read them | yes |
| works in the background | no, iOS stops it | yes |
| photos over the cable, in Dolphin | yes, after *Trust* on the phone | yes, in file transfer mode |

It opens ports 1714-1764 in the firewall. `phone = false;` under `features` removes it all.

## Firefox bookmarks in the launcher

Type in the launcher as usual and matching Firefox bookmarks appear under the apps;
`/bm something` searches only bookmarks. It reads a copy of each profile's
`places.sqlite`, so it works with Firefox open or closed, and refreshes when
the bookmarks change.

## Typst lesson template

`assets/typst/lesson-template` (HEIA-FR / HES-SO lecture notes) is installed as a
local Typst package, so any document can use it:

```typst
#import "@local/lesson-template:0.1.0": *
#show: lesson.with(title: "...", course: "...", date: datetime.today())
```

## Install / switch

```sh
# first time (on the installed NixOS):
git clone https://github.com/plasbeach/nixos ~/nixos
cd ~/nixos
sudo nixos-generate-config --no-filesystems --show-hardware-config > hosts/beach/hardware-configuration.nix
nix flake lock
sudo nixos-rebuild switch --flake .#beach
# (generic: write hosts/generic/local.nix like the installer does, use hosts/generic and .#generic)

# after that, the fish aliases do it:
rebuild   # switch to the current config
update    # update flake inputs + switch
cleanup   # delete generations older than 14 days
```

New files must be `git add`-ed before a rebuild, flakes ignore untracked files.

### Automatic updates

Every day (or at the next boot if the laptop was off), `nixos-upgrade.service` runs
`nix flake update` in `~/nixos` as you, then builds the new system and sets it as the
default for the **next boot**: the running session is never touched. `git diff flake.lock`
shows what was updated; commit it whenever. Logs: `journalctl -u nixos-upgrade`. Run it
now with `sudo systemctl start nixos-upgrade`. The desktop shell tells you when an update
is ready to reboot into, or failed.

The base is the stable release (nixos-26.11 + home-manager release-26.11). Noctalia
and noctalia-greeter come from nixos-unstable (overlay in `flake.nix`), because the config
uses features newer than the stable versions. When the next stable release is out (27.05),
bump the two `26.11` in `flake.nix`.

## Customising

- **Hyprland:** edit `home/hypr/config/*.lua` and rebuild. Check a change
  with `Hyprland --verify-config -c ~/.config/hypr/hyprland.lua`.
- **Desktop shell:** `Super+Z` for the settings, `beach dev` to edit its files with live
  reload. Everything is explained in [home/beach-shell/README.md](home/beach-shell/README.md).
- **Touchpad, 3 fingers:** left / right changes desktop, up is fullscreen on / off, down opens a menu
  to pick a desktop (`home/hypr/config/inputs.lua`).
- **Keybind tutorial:** opens on the first login of the generic setup, and any time from
  *Tutorial* in the settings (`Super+Z`) or with `beach tutorial`. Its steps are in `home/beach-shell/Tutorial.qml`.
- **Back to Noctalia:** set `desktop.shell = "noctalia";` in `hosts/beach/default.nix`
  and rebuild. Its bar, plugin and settings are still in `home/noctalia.nix`.

## Notes

- Kernel: `linuxPackages_latest`; switch to `linuxPackages` (LTS) if something breaks.
- File systems are declared in `modules/disk.nix` (disko), so
  `hardware-configuration.nix` must be generated with `--no-filesystems`.
- Firewall denies incoming by default; `nix-ld` is on for prebuilt binaries.
- IntelliJ and VS Code have the plasbeach themes (`assets/editor-themes`, one per colour
  profile, generated from `assets/palettes`). VS Code uses `plasbeach` by default. In
  IntelliJ pick it once: `Ctrl+backtick` > Theme, or Settings > Appearance. To install them
  on another machine, `nix build .#editor-themes` gives a `.vsix` and a `.jar`.
- `intellij-idea` is the unified build (`idea-oss` is marked insecure in nixpkgs).
- Spotify uses the plasbeach spicetify theme (`assets/spicetify/plasbeach`): Gothic Terminal headings, glow, scanlines.
- Multipass isn't packaged in nixpkgs; use quickemu or virt-manager.
- OBS and Blender are turned off on `beach`, in `hosts/beach/default.nix`.
