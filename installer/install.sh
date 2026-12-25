# One-shot installer. Runs from the custom ISO (or any NixOS live USB through
# `nix run`). Built once per host: install-beach sets up plasbeach's laptop,
# install-generic asks for your own user and a pick of the optional parts in
# features.nix. Then it wipes the chosen disk, or only one partition of it, lays
# out Btrfs with disko, and installs the flake.

REPO_URL="https://github.com/plasbeach/nixos"
HOST="@host@" # beach or generic, set when the installer is built
BUNDLED="@bundled@" # copy of the repo baked into the ISO
FEATURES="@features@" # lines of "name<TAB>description", from features.nix

bold() { printf '\n\033[1m%s\033[0m\n' "$*"; }
die() { printf '\033[31merror:\033[0m %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || die "run me as root: sudo install-$HOST"
[ -d /sys/firmware/efi ] || die "not booted in UEFI mode; systemd-boot needs UEFI. Turn off legacy/CSM boot."

bold "1/7 Network"
until curl -sfI --max-time 5 https://cache.nixos.org >/dev/null; do
  echo "No internet. Connect first (wifi: nmtui), then press Enter."
  read -r _
done
echo "ok"

bold "2/7 Setup"
ask_yes() { # ask_yes "question" -> 0 for yes (the default), 1 for no
  local a
  read -rp "$1 [Y/n] " a
  case "$a" in [nN]*) return 1 ;; *) return 0 ;; esac
}

feature_lines=""
if [ "$HOST" = beach ]; then
  USER_NAME="plastic"
  echo "plasbeach's laptop (user $USER_NAME)"
else
  until [[ "${USER_NAME:-}" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]] && [ "$USER_NAME" != root ]; do
    read -rp "User name (lowercase, e.g. alex): " USER_NAME
  done
  until [[ "${host_name:-}" =~ ^[a-zA-Z0-9-]{1,63}$ ]]; do
    read -rp "Computer name [nixos]: " host_name
    host_name="${host_name:-nixos}"
  done
  until [ -n "${time_zone:-}" ] && [ -f "@zoneinfo@/$time_zone" ]; do
    read -rp "Time zone [Europe/Zurich]: " time_zone
    time_zone="${time_zone:-Europe/Zurich}"
  done
  echo
  echo "What should be installed?"
  while IFS=$'\t' read -r name desc; do
    [ -n "$name" ] || continue
    if ask_yes "  $desc?" </dev/tty; then v=true; else v=false; fi
    feature_lines+="    $name = $v;"$'\n'
  done <<<"$FEATURES"
fi
TARGET_DIR="/mnt/home/$USER_NAME/nixos"

bold "3/7 Disk"
echo "Where should it go?"
echo "  1) A whole disk: everything on it is erased"
echo "  2) One partition: only that one is erased, other systems on the disk stay"
until [[ "${where:-}" = [12] ]]; do read -rp "1 or 2: " where; done
echo

# The installed system finds its partitions by these GPT names, so no other
# partition may have them.
ESP_LABEL="disk-main-ESP"
ROOT_LABEL="disk-main-root"
part_with() { # part_with label [disk] -> partitions with that GPT name
  lsblk -nrpo PATH,PARTLABEL ${2:+"$2"} | awk -v l="$1" '$2 == l { print $1 }'
}
in_use() { # mounted, swap, or under LUKS/LVM/RAID
  [ -n "$(lsblk -nro MOUNTPOINTS "$1" | tr -d '[:space:]')" ] \
    || [ "$(lsblk -nro NAME "$1" | wc -l)" -gt 1 ]
}

if [ "$where" = 1 ]; then
  lsblk -dpno NAME,SIZE,MODEL | grep -Ev '/dev/(loop|sr|zram)' || true
  default=""
  [ -b /dev/nvme0n1 ] && default="/dev/nvme0n1"
  read -rp "Disk to install on [${default}]: " disk
  target="${disk:-$default}"
  [ -b "$target" ] || die "$target is not a block device"
  [ "$(lsblk -dnro TYPE "$target")" != part ] || die "$target is a partition, not a disk. Start again and pick 2."
  disk="$(realpath "$target")"
  erased="$(lsblk -nrpo PATH "$disk")"

  echo
  echo "!!! EVERYTHING on $target will be ERASED (any existing OS included). !!!"
else
  lsblk -po NAME,SIZE,FSTYPE,LABEL,PARTLABEL,MODEL | grep -Ev '/dev/(loop|sr|zram)' || true
  echo
  echo "No partition for it yet? Stop with Ctrl+C, make one in free space with"
  echo "'sudo cfdisk /dev/<disk>' (60 GB or more is comfortable), and start again."
  read -rp "Partition to install on (e.g. /dev/nvme0n1p5): " target
  [ -b "$target" ] || die "$target is not a block device"
  [ "$(lsblk -dnro TYPE "$target")" = part ] || die "$target is not a partition"
  part="$(realpath "$target")"
  disk="$(lsblk -dnrpo PKNAME "$part")"
  [ "$(lsblk -dnro PTTYPE "$disk")" = gpt ] || die "$disk has no GPT partition table, which UEFI needs. Only a whole disk install works there."
  in_use "$part" && die "$target is in use (mounted, swap, or part of an encrypted/LVM/RAID volume)"
  [ "$(blockdev --getsize64 "$part")" -ge $((30 * 1024 ** 3)) ] || die "$target is too small, it takes at least 30 GiB"
  erased="$part"

  # Installing over an earlier install: take its two partitions again as they are.
  old_esp=""
  if [ "$(lsblk -dnro PARTLABEL "$part")" = "$ROOT_LABEL" ]; then
    old_esp="$(part_with "$ESP_LABEL" "$disk")"
  fi

  echo
  lsblk -po NAME,SIZE,FSTYPE,LABEL,PARTLABEL "$part"
  echo
  if [ -n "$old_esp" ]; then
    in_use "$old_esp" && die "$old_esp is in use"
    erased+=$'\n'"$old_esp"
    echo "This is an earlier install of this config, with its boot partition $old_esp."
    echo "!!! Both $target and $old_esp will be ERASED. !!!"
  else
    echo "!!! EVERYTHING on $target will be ERASED. !!!"
    echo "It is split in two: 1 GiB to boot from, the rest for the system."
  fi
  echo "The other partitions of $disk are not touched."
fi

for label in "$ESP_LABEL" "$ROOT_LABEL"; do
  while read -r other; do
    [ -z "$other" ] || grep -qxF "$other" <<<"$erased" \
      || die "$other is from another install of this config, and two can't be told apart at boot. Install over that one, or rename or delete it first."
  done <<<"$(part_with "$label")"
done

read -rp "Type the name again to confirm ($target): " confirm
[ "$confirm" = "$target" ] || die "confirmation did not match, nothing touched"

bold "4/7 Getting the latest config"
# The repo is public: plain https, never ask for a GitHub login.
export GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=true SSH_ASKPASS=true
work="$(mktemp -d)/nixos"
if git -c credential.helper= clone --quiet "$REPO_URL" "$work" 2>/dev/null; then
  echo "cloned latest $REPO_URL ($(git -C "$work" log -1 --format='%h %s'))"
elif mkdir -p "$work" && curl -sfL --max-time 120 "$REPO_URL/archive/refs/heads/main.tar.gz" \
    | tar -xz --strip-components=1 -C "$work"; then
  echo "downloaded latest $REPO_URL (tarball)"
  fresh_git=1
else
  echo "could not reach GitHub, using the copy on the USB key"
  rm -rf "$work" && mkdir -p "$work"
  cp -r --no-preserve=mode "$BUNDLED/." "$work/"
  fresh_git=1
fi
# drop nix-build `result` links and any other dangling symlinks
find "$work" -type l ! -exec test -e {} \; -delete
if [ -n "${fresh_git:-}" ]; then
  git -C "$work" init -q -b main
  git -C "$work" remote add origin "$REPO_URL"
  git -C "$work" add -A
fi

# An older disk.nix would ignore the partition and take its default disk.
if [ "$where" = 2 ] && ! grep -q '^  root ? null,$' "$work/modules/disk.nix"; then
  die "this copy of the config can't install on one partition yet, nothing touched"
fi

bold "5/7 Partitioning + Btrfs subvolumes (disko)"
if [ "$where" = 1 ]; then
  disko --mode destroy,format,mount --yes-wipe-all-disks \
    "$work/modules/disk.nix" --argstr device "$disk"
else
  if [ -n "$old_esp" ]; then
    esp="$old_esp"
    root="$part"
  else
    # Replace the partition by two in the same place. Its own EFI partition
    # means the boot files of the other systems are never written to.
    num="$(cat "/sys/class/block/${part##*/}/partition")"
    root_num=1
    while [ -e "/sys/class/block/${disk##*/}/${disk##*/}$root_num" ] \
      || [ -e "/sys/class/block/${disk##*/}/${disk##*/}p$root_num" ]; do
      root_num=$((root_num + 1))
    done
    # sysfs counts in 512 bytes, sgdisk in sectors of the disk
    per_sector=$(($(blockdev --getss "$disk") / 512))
    start=$(($(cat "/sys/class/block/${part##*/}/start") / per_sector))
    size=$(($(cat "/sys/class/block/${part##*/}/size") / per_sector))
    root_start=$((start + 1024 ** 3 / 512 / per_sector))
    wipefs -aq "$part"
    sgdisk \
      -d "$num" \
      -n "$num:$start:$((root_start - 1))" -t "$num:EF00" -c "$num:$ESP_LABEL" \
      -n "$root_num:$root_start:$((start + size - 1))" -t "$root_num:8300" -c "$root_num:$ROOT_LABEL" \
      "$disk"
    partx -u "$disk"
    udevadm settle
    p=""
    [[ "$disk" = *[0-9] ]] && p=p
    esp="$disk$p$num"
    root="$disk$p$root_num"
  fi
  # never format anything but the two partitions named above
  [ "$(blkid -p -s PART_ENTRY_NAME -o value "$esp")" = "$ESP_LABEL" ] || die "$esp is not the new boot partition"
  [ "$(blkid -p -s PART_ENTRY_NAME -o value "$root")" = "$ROOT_LABEL" ] || die "$root is not the new system partition"
  wipefs -aq "$esp"
  wipefs -aq "$root"
  disko --mode format,mount \
    "$work/modules/disk.nix" --argstr esp "$esp" --argstr root "$root"
fi
mkdir -p "$(dirname "$TARGET_DIR")"
cp -a "$work" "$TARGET_DIR"

if [ "$HOST" = generic ]; then
  cat >"$TARGET_DIR/hosts/generic/local.nix" <<EOF
# Written by the installer. Change it, then: sudo nixos-rebuild switch --flake ~/nixos#generic
{
  user = "$USER_NAME";
  hostName = "$host_name";
  timeZone = "$time_zone";
  features = {
$feature_lines  };
}
EOF
  cat "$TARGET_DIR/hosts/generic/local.nix"
fi

nixos-generate-config --no-filesystems --root /mnt --show-hardware-config \
  > "$TARGET_DIR/hosts/$HOST/hardware-configuration.nix"
git -C "$TARGET_DIR" add -A

bold "6/7 Installing (this downloads a few GB)"
nixos-install --root /mnt --flake "$TARGET_DIR#$HOST" --no-root-passwd

bold "7/7 Password for $USER_NAME"
until nixos-enter --root /mnt -c "passwd $USER_NAME"; do
  echo "try again"
done
nixos-enter --root /mnt -c "chown -R $USER_NAME:users /home/$USER_NAME"

bold "Done. Remove the USB key and reboot."
echo "Your config is in ~/nixos on the new system (check 'git status' there:"
echo "hardware-configuration.nix and flake.lock are new, commit them)."
if [ "$where" = 2 ]; then
  echo
  echo "This computer now starts this system first. For the other one, open the boot menu"
  echo "of the firmware while it starts (often F12, F9 or Esc) and pick it there."
fi
