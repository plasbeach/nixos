# One-shot installer. Runs from the custom ISO (or any NixOS live USB through
# `nix run`). Asks plasbeach (the beach host) or generic (your own user and a
# pick of the optional parts in features.nix), wipes the chosen disk, lays out
# Btrfs with disko, and installs the flake.

REPO_URL="https://github.com/plasbeach/nixos"
BUNDLED="@bundled@" # copy of the repo baked into the ISO
FEATURES="@features@" # lines of "name<TAB>description", from features.nix

bold() { printf '\n\033[1m%s\033[0m\n' "$*"; }
die() { printf '\033[31merror:\033[0m %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || die "run me as root: sudo install-beach"
[ -d /sys/firmware/efi ] || die "not booted in UEFI mode; systemd-boot needs UEFI. Turn off legacy/CSM boot."

bold "1/7 Network"
until curl -sfI --max-time 5 https://cache.nixos.org >/dev/null; do
  echo "No internet. Connect first (wifi: nmtui), then press Enter."
  read -r _
done
echo "ok"

bold "2/7 Setup"
echo "  1) plasbeach  plasbeach's own laptop (user plastic, everything installed)"
echo "  2) generic    your own user name, and you pick what gets installed"
until [ "${choice:-}" = 1 ] || [ "${choice:-}" = 2 ]; do
  read -rp "Which one? [1/2]: " choice
done

ask_yes() { # ask_yes "question" -> 0 for yes (the default), 1 for no
  local a
  read -rp "$1 [Y/n] " a
  case "$a" in [nN]*) return 1 ;; *) return 0 ;; esac
}

feature_lines=""
if [ "$choice" = 1 ]; then
  HOST="beach"
  USER_NAME="plastic"
else
  HOST="generic"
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
lsblk -dpno NAME,SIZE,MODEL | grep -Ev '/dev/(loop|sr|zram)' || true
default=""
[ -b /dev/nvme0n1 ] && default="/dev/nvme0n1"
read -rp "Disk to install on [${default}]: " disk
disk="${disk:-$default}"
[ -b "$disk" ] || die "$disk is not a block device"

echo
echo "!!! EVERYTHING on $disk will be ERASED (any existing OS included). !!!"
read -rp "Type the disk name again to confirm ($disk): " confirm
[ "$confirm" = "$disk" ] || die "confirmation did not match, nothing touched"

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

bold "5/7 Partitioning + Btrfs subvolumes (disko)"
disko --mode destroy,format,mount --yes-wipe-all-disks \
  "$work/modules/disk.nix" --argstr device "$disk"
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
