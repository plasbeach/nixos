<div align="center">

<img src="assets/logo/plasbeach-avatar.png" width="96" alt="">

# plastic beach

**My NixOS desktop: Hyprland, a desktop shell written from scratch, a wallpaper you can fall into, and purple everywhere.**

[Tour](#tour) · [Shortcuts](#shortcuts) · [Install](#install) · [Make it yours](#make-it-yours) · [How it works](#how-it-works)

*Vibecoded with [Claude](https://claude.com/claude-code).*

</div>

![The desktop: three terminals over a fractal wallpaper](docs/desktop.webp)

One repo holds the whole system: the desktop, the apps and their themes, the login screen, and a
USB key that installs all of it on an empty disk.

## Tour

![A tour of the desktop: launcher, music player, control center, fractal wallpaper](docs/tour.webp)

<sub>[The same as a video](docs/tour.mp4), sharper.</sub>

### A wallpaper you can fall into

Hold click on the empty desktop and it dives in where you point, for as long as you hold. Right click
comes back out. There are eight fractals, in the colours of the desktop, and an automatic zoom that goes on
behind your windows. It is its own project too:
[fractal-desktop](https://github.com/plasbeach/fractal-desktop).

![The fractal options: eight fractals, automatic zoom, speeds](docs/fractals.webp)

### Its own desktop shell

The bar, launcher, notifications, lock screen and everything else on screen are
[beach-shell](home/beach-shell/README.md), a set of small QML files made for this config with
[Quickshell](https://quickshell.org).

| | |
|---|---|
| ![Launcher](docs/launcher.webp) | ![Music player](docs/player.webp) |
| **Launcher.** Apps, Firefox bookmarks, emoji, sums, commands and web search in one field. | **Music.** The song title on the bar opens the player, and a small visualizer moves with the sound. |
| ![Control center](docs/control-center.webp) | ![Settings](docs/settings.webp) |
| **Control center.** Wifi, bluetooth, night light, screen recording, copying text from the screen, your phone, and the notifications. | **Settings.** Colours, fonts, sizes, the bar and its widgets, all applied live. |
| ![Desktop menu](docs/desktops.webp) | ![Lock screen](docs/lock.webp) |
| **Desktop menu.** Three fingers down shows what is open where. | **Lock screen.** With the time, the logo and what is playing. |

It also has a calendar with to-dos, a clipboard history, a window switcher, battery alerts and a
keybind tutorial.

### One palette for everything

Four colour profiles, your own five colours, or colours taken from the wallpaper. GTK and KDE apps, the
terminals and the window borders follow.

![The four profiles: plasbeach, midnight, postiers and mauve](docs/profiles.webp)

Firefox, Spotify, VS Code, IntelliJ, the mouse cursor and the login screen have plasbeach themes too, and the
pixel font is **Gothic Terminal**.

### And underneath

- **NixOS 26.11**, declared from the disk layout to the mouse cursor, on Btrfs with snapshots
- **Updates itself** every day, for the next boot: the running session is never touched
- **fish, kitty**, and a terminal with only purples and pinks in it
- **Ready for work**: developer tools, Docker, virtual machines, office apps, and Steam for after

## Shortcuts

| | | | |
|---|---|---|---|
| `Super+Space` | launcher | `Super+Return` | terminal |
| `Super+A` | control center | `Super+W` | Firefox |
| `Super+Z` | settings | `Super+E` | files |
| `Super+F` | fractal options | `Super+Q` | close the window |
| `Super+Tab` | windows | `Super+S` | scratchpad |
| `Super+V` | clipboard | `Super+L` | lock |
| `Super+R` | record the screen | `Print` | screenshot |
| `Super+O` | copy text from the screen | `Super+H` | hide the bar |

On the touchpad with three fingers: left and right change desktop, up is fullscreen, down is the desktop menu. All of them are in
[`binds.lua`](home/hypr/config/binds.lua), and `beach tutorial` teaches the main ones.

## Install

> [!WARNING]
> The installer erases the whole disk you pick.

There is one installer per setup:

| | `beach` | `generic` |
|---|---|---|
| for | plasbeach's laptop (Intel i5-1334U, Intel UHD, 32 GB) | **any other x86_64 PC, so probably yours** |
| user | `plastic`, git identity, plasbeach avatar | your own user name, computer name, time zone |
| [optional parts](features.nix) | all but OBS and Blender | the ones you pick in the installer |
| starts with | the fractal wallpaper | a picture, and the keybind tutorial |
| school things (Typst template, GeoGebra) | yes | no |
| build the USB key | `nix build .#iso` | `nix build .#iso-generic` |
| then, once booted | `sudo install-beach` | `sudo install-generic` |

**1. Make the USB key**, on any machine with Nix:

```sh
git clone https://github.com/plasbeach/nixos && cd nixos
nix build .#iso-generic
sudo dd if=result/iso/nixos-generic-installer.iso of=/dev/sdX bs=4M status=progress oflag=sync
# (or copy the .iso to a Ventoy stick)
```

**2. Boot from it** (UEFI), then:

```sh
nmtui                   # connect to wifi
sudo install-generic    # your name, the parts you want, the disk -> installs
```

**3. Reboot and log in.** The config is in `~/nixos`.

No ISO at hand? Any NixOS live USB works too:

```sh
sudo nix --extra-experimental-features 'nix-command flakes' run github:plasbeach/nixos#install-generic
```

(`#install-beach` for the other setup.)

<details>
<summary>What the installer does</summary>

It first fetches the latest version of this repo from GitHub (public, no login; falls back to the copy on
the key when offline), so an old USB key still installs the current config. It then partitions the disk
with disko (`modules/disk.nix`: 1 GiB EFI + Btrfs with `@ @home @nix @log @cache @snapshots`, zstd), puts the
repo in `~/nixos`, generates `hardware-configuration.nix`, runs `nixos-install`, and asks for your password.
Commit the new `hardware-configuration.nix` and `flake.lock` from `~/nixos` afterwards.

</details>

<details>
<summary>On a NixOS that is already installed</summary>

```sh
git clone https://github.com/plasbeach/nixos ~/nixos
cd ~/nixos
sudo nixos-generate-config --no-filesystems --show-hardware-config > hosts/beach/hardware-configuration.nix
nix flake lock
sudo nixos-rebuild switch --flake .#beach
# (generic: write hosts/generic/local.nix like the installer does, use hosts/generic and .#generic)
```

</details>

## Make it yours

- **Without code:** `Super+Z`. Everything there applies as you change it.
- **The desktop shell:** `beach dev` runs it from `~/nixos` and reloads each time you save a file. All of it is
  explained in [home/beach-shell/README.md](home/beach-shell/README.md).
- **Hyprland:** edit `home/hypr/config/*.lua` and rebuild. Check a change
  with `Hyprland --verify-config -c ~/.config/hypr/hyprland.lua`.
- **Optional parts:** on the generic setup they are in `hosts/generic/local.nix`; flip one and rebuild. To add a
  new one: an entry in `features.nix` (the installer then asks for it), and `lib.mkIf config.features.<name>`
  (or `osConfig.features.<name>` in home/) where it is set up.
- **Another desktop shell:** `desktop.shell = "noctalia";` in `hosts/beach/default.nix` goes to Noctalia. Its bar,
  plugin and settings are in `home/noctalia.nix`.

The fish aliases for the everyday things:

```sh
rebuild   # switch to the current config
update    # update flake inputs + switch
cleanup   # delete generations older than 14 days
```

New files must be `git add`-ed before a rebuild, flakes ignore untracked files.

## How it works

### Layout

```
flake.nix                 inputs: nixpkgs 26.11 (stable), nixpkgs-unstable (Noctalia +
                          greeter only), home-manager 26.11, disko, spicetify-nix,
                          fractal-desktop (the zoomable wallpaper)
assets/                   wallpaper, Gothic Terminal font, palettes/ (colour profiles), cursors/
docs/                     pictures of this README
features.nix              optional parts, one switch each (config.features.<name>)
hosts/beach/              plasbeach's laptop: host entry, Intel bits, hardware-configuration.nix
hosts/generic/            any PC: settings.nix + local.nix (written by the installer)
installer/                USB installer ISOs (one per host) + install script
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

### Wallpaper and font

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

#### Logo

The plasbeach logo (`assets/logo/plasbeach-logo.svg`) is on the lock screen, and its simplified
version (`plasbeach-logo-small.svg`) is the control center button of the bar. Both take the colours
of the active profile. To put your own image on the bar: *Logo* in the settings (`Super+Z`), or
`beach logo picture.png`. After 5 idle minutes the screen locks; it turns off after 30 minutes (Settings, or
`idle` in `home/beach-shell/config.json`).
The simplified one is also at the bottom of the login screen (noctalia-greeter), and it is your user
picture: in the control center with the colours of the profile, and
`plasbeach-avatar.png` on the login screen. Your own image of the bar replaces it in both places; for a
different one: *Your picture* in the settings, or `beach picture me.jpg`.

### Colours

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

### Phone

Install KDE Connect on the phone, open it on the same wifi, and pair it from the *Phone* button of
the control center (`Super+A`).

| | iPhone | Android |
|---|---|---|
| send files and the clipboard | yes, with the app open on the phone | yes |
| phone notifications on the laptop | no, iOS doesn't let apps read them | yes |
| works in the background | no, iOS stops it | yes |
| photos over the cable, in Dolphin | yes, after *Trust* on the phone | yes, in file transfer mode |

It opens ports 1714-1764 in the firewall. `phone = false;` under `features` removes it all.

### Firefox bookmarks in the launcher

Type in the launcher as usual and matching Firefox bookmarks appear under the apps;
`/bm something` searches only bookmarks. It reads a copy of each profile's
`places.sqlite`, so it works with Firefox open or closed, and refreshes when
the bookmarks change.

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

### Typst lesson template (beach only)

`assets/typst/lesson-template` (HEIA-FR / HES-SO lecture notes) is installed as a
local Typst package on the `beach` setup, so any document can use it:

```typst
#import "@local/lesson-template:0.1.0": *
#show: lesson.with(title: "...", course: "...", date: datetime.today())
```

### Notes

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
