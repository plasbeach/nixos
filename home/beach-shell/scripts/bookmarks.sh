#!/usr/bin/env bash
# Prints every Firefox bookmark as one JSON object per line. $1: cache folder
set -eu
cache=${1:?cache folder}
mkdir -p "$cache"

query="
SELECT json_object('title', b.title, 'url', p.url, 'folder',
  -- top-level folders (Bookmarks Menu, Toolbar, Other) aren't worth showing
  CASE WHEN f.parent = 0 OR f.parent IN (SELECT id FROM moz_bookmarks WHERE parent = 0)
    THEN '' ELSE COALESCE(f.title, '') END)
FROM moz_bookmarks b
JOIN moz_places p ON p.id = b.fk
LEFT JOIN moz_bookmarks f ON f.id = b.parent
WHERE b.type = 1 AND p.url NOT LIKE 'place:%'
ORDER BY b.lastModified DESC;"

shopt -s nullglob
for db in "$HOME"/.mozilla/firefox/*/places.sqlite \
          "${XDG_CONFIG_HOME:-$HOME/.config}"/mozilla/firefox/*/places.sqlite; do
  name=$(printf %s "$db" | tr -c 'A-Za-z0-9._-' _)
  out=$cache/$name.json
  if [ ! -e "$out" ] || [ "$db" -nt "$out" ] || [ "$db-wal" -nt "$out" ]; then
    cp -f "$db" "$cache/$name"
    # the write-ahead log holds Firefox's latest changes
    rm -f "${cache:?}/${name:?}-wal" "${cache:?}/${name:?}-shm"
    if [ -f "$db-wal" ]; then cp -f "$db-wal" "$cache/$name-wal"; fi
    sqlite3 "$cache/$name" "$query" > "$out.tmp" && mv -f "$out.tmp" "$out"
  fi
  cat "$out"
done
