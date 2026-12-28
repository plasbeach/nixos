<div align="center">

<img src="assets/logo/plasbeach-avatar.png" width="96" alt="">

# plastic beach

**A NixOS desktop: Hyprland, a desktop shell written from scratch, a wallpaper you can fall into, and purple everywhere.**

[Tour](#tour) · [Shortcuts](#shortcuts) · [Install](#install) · [Make it yours](#make-it-yours) · [How it works](#how-it-works)

*Vibecoded with [Claude](https://claude.com/claude-code).*

</div>

![The desktop: three terminals over a fractal wallpaper](docs/desktop.webp)

One repo holds the whole system: the desktop, the apps and their themes, the login screen, and a
USB key that installs all of it, on a whole disk or on one partition.

## Tour

### A wallpaper you can fall into

Hold click on the empty desktop and it dives in where you point, for as long as you hold. Right click
comes back out. There are eight fractals, in the colours of the desktop, and an automatic zoom that goes on
behind your windows. Turn it on with *Fractal* in the settings (`Super+Z`). It is its own project too:
[fractal-desktop](https://github.com/plasbeach/fractal-desktop).

[![Zooming into the fractal wallpaper](docs/zoom.webp)](docs/zoom.mp4)

<sub>Faster here than on the desktop. Click it for the video.</sub>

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
| `Super+R` | record the screen | `Super+Shift+P` or `Print` | screenshot |
| `Super+O` | copy text from the screen | `Super+H` | hide the bar |

On the touchpad with three fingers: left and right change desktop, up is fullscreen, down is the desktop menu. All of them are in
[`binds.lua`](home/hypr/config/binds.lua), and `beach tutorial` teaches the main ones.

## Install

> [!WARNING]
> The installer erases what you pick: a whole disk, or one partition of it.

It works on any x86_64 PC that boots in UEFI mode. You choose your user name, the computer's name, the time zone
and the [optional parts](features.nix) you want.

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
sudo install-generic    # your name, the parts you want, the disk or partition -> installs
```

**3. Reboot and log in.** The config is in `~/nixos`.

No ISO at hand? Any NixOS live USB works too:

```sh
sudo nix --extra-experimental-features 'nix-command flakes' run github:plasbeach/nixos#install-generic
```

<details>
<summary>Next to another system (one partition)</summary>

Pick *One partition* when the installer asks. The disk must be GPT, and the partition at least 30 GB (60 or more
is comfortable). To make one, shrink the other system from its own tools, then add a partition in the free space
with `sudo cfdisk /dev/<disk>` on the USB key.

Only that partition is erased. It becomes two: 1 GiB to boot from and the rest for the system, so the boot files
of the other system are never written to. This one starts first afterwards. For the other one, open the boot
menu of the firmware while the computer starts (often F12, F9 or Esc).

Shut the other system down fully before installing, no hibernation or Windows fast startup. To install again
over an earlier try, pick its big partition (`disk-main-root`): both are used again. Only one install of this config
can be on a computer at a time.

</details>

<details>
<summary>What the installer does</summary>

It first fetches the latest version of this repo from GitHub (public, no login; falls back to the copy on
the key when offline), so an old USB key still installs the current config. It then partitions the disk, or splits
the partition you picked, with the layout of `modules/disk.nix` (disko: 1 GiB EFI + Btrfs with
`@ @home @nix @log @cache @snapshots`, zstd), puts the repo in `~/nixos`, generates `hardware-configuration.nix`,
runs `nixos-install`, and asks for your password.
Commit the new `hardware-configuration.nix` and `flake.lock` from `~/nixos` afterwards.

</details>

<details>
<summary>On a NixOS that is already installed</summary>

```sh
git clone https://github.com/plasbeach/nixos ~/nixos
cd ~/nixos
sudo nixos-generate-config --no-filesystems --show-hardware-config > hosts/generic/hardware-configuration.nix
$EDITOR hosts/generic/local.nix    # your names and time zone, see settings.nix next to it
git add hosts/generic
nix flake lock
sudo nixos-rebuild switch --flake .#generic
```

</details>

## Make it yours

- **Without code:** `Super+Z`. Everything there applies as you change it.
- **The desktop shell:** `beach dev` runs it from `~/nixos` and reloads each time you save a file. All of it is
  explained in [home/beach-shell/README.md](home/beach-shell/README.md).
- **Hyprland:** edit `home/hypr/config/*.lua` and rebuild. Check a change
  with `Hyprland --verify-config -c ~/.config/hypr/hyprland.lua`.
- **Optional parts:** they are in `hosts/generic/local.nix`; flip one and rebuild. To add a
  new one: an entry in `features.nix` (the installer then asks for it), and `lib.mkIf config.features.<name>`
  (or `osConfig.features.<name>` in home/) where it is set up.
- **Another desktop shell:** `desktop.shell = "noctalia";` in `hosts/generic/default.nix` goes to Noctalia. Its bar,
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
hosts/generic/            the PC: settings.nix + local.nix (written by the installer)
installer/                USB installer ISO + install script
modules/
  features.nix            turns features.nix into NixOS options
  disk.nix                disko Btrfs layout
  system.nix              boot (systemd-boot, plymouth, latest kernel), nix, locale, user
  hardware.nix            Intel GPU, bluetooth, power (ppd, intel-lpmd, ananicy-cpp), pipewire, printing/scanning
  networking.nix          NetworkManager (iwd backend, OpenVPN), firewall, resolved
  hefr-vpn.nix            the school VPN (openconnect), `hefr-vpn` command, only on beach
  desktop.nix             Hyprland + UWSM, noctalia-greeter (greetd), portals, keyring, fonts
  packages.nix            system CLI tools
  virtualisation.nix      docker, libvirt/virt-manager, quickemu, wine
  fractals.nix            Mandelbulb3D and Wine
  leds.nix                OpenRGB: fan and case lights in the profile's colours, only on beach
  nvidia.nix              the NVIDIA driver, only on beach-desktop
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
```

### Wallpaper and font

The wallpaper is a picture or a live fractal (*Fractal* in the settings): hold click on
the empty desktop to zoom in where you point, right click to zoom out. `Super+F` has
its options: eight fractals, start over, automatic zoom, one large fractal across all
screens. It follows the colour
profile. `Super+Shift+W` puts a picture instead. It comes from
[fractal-desktop](https://github.com/plasbeach/fractal-desktop).

`assets/` holds the *Home of the Postiers* wallpaper
(3840×2400 webp, made from the 6400×4000 original) and the **Gothic Terminal** pixel font. They are the defaults for:

- the desktop shell: font + default wallpaper (also linked into `~/Pictures/Wallpapers`)
- noctalia-greeter: font + login background
- kitty and the system monospace font (Meslo Nerd Font fills in icons and box drawing)

#### Logo

The logo (`assets/logo/plasbeach-logo.svg`) is on the lock screen, and its simplified
version (`plasbeach-logo-small.svg`) is the control center button of the bar. Both take the colours
of the active profile. To put your own image on the bar: *Logo* in the settings (`Super+Z`), or
`beach logo picture.png`. After 5 idle minutes the screen locks; it turns off after 30 minutes (Settings, or
`idle` in `home/beach-shell/config.json`).
The simplified one is also at the bottom of the login screen (noctalia-greeter). Your user picture, in the
control center and on the login screen: *Your picture* in the settings, or `beach picture me.jpg`.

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

### Fan and case lights

On `beach` only, the LEDs [OpenRGB](https://openrgb.org) can control (fans, motherboard, memory, graphics
card, keyboard) take the colours of the profile, and change with it. *Fan and case lights* in the settings:
a gradient, one colour, off, or leave them to the OpenRGB app.

A fan header can't tell how many LEDs are plugged into it, so 80 are lit. If the end of a longer chain stays
dark, set the real number in the OpenRGB app (*Edit zone* on the header). To have this on another host, add
`../../modules/leds.nix` to its imports.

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

### Endotitre in Firefox

On `beach` only, Firefox starts on [Endotitre](https://www.plasbea.ch/endotitre/) and opens it in every
new tab, already loaded in the background. Private windows keep Firefox's own page. To go back to the
Firefox page, remove `firefox-endotitre.nix` from `hosts/beach/default.nix`.

### NVIDIA cards

`beach-desktop` is `beach` for a PC with an NVIDIA card: the same setup plus `modules/nvidia.nix`, NVIDIA's own
driver, which Windows games on Steam need. Switch to it once and reboot, `rebuild` and `update` then stay on it:

```sh
sudo nixos-rebuild boot --flake ~/nixos#beach-desktop
```

To have the driver on another host, add `../../modules/nvidia.nix` to its imports (RTX and GTX 16 cards or newer).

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

### Notes

- Kernel: `linuxPackages_latest`; switch to `linuxPackages` (LTS) if something breaks.
- File systems are declared in `modules/disk.nix` (disko), so
  `hardware-configuration.nix` must be generated with `--no-filesystems`.
- Firewall denies incoming by default; `nix-ld` is on for prebuilt binaries.
- IntelliJ and VS Code have the plasbeach themes (`assets/editor-themes`, one per colour
  profile, generated from `assets/palettes`). VS Code uses `plasbeach` by default. In
  IntelliJ pick it once: `Ctrl+backtick` > Theme, or Settings > Appearance. To install them
  on another machine, `nix build .#editor-themes` gives a `.vsix` and a `.jar`.
