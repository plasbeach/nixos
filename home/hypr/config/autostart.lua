-- The desktop shell runs as a systemd user service (home/beach-shell.nix), and
-- nextcloud / gnome-keyring are also started by systemd, so there is little
-- to start here.
hl.on("hyprland.start", function()
    hl.exec_cmd("uwsm finalize")
end)
