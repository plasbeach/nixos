-- Firefox bookmarks launcher provider.
--
-- Firefox keeps places.sqlite locked while it runs, so each profile's database
-- (plus its WAL, which holds the latest changes) is copied into the plugin's
-- data dir and read from there. The copy is refreshed only when Firefox's
-- files change, so typing in the launcher stays cheap.

local PROFILE_ROOTS = {
  "~/.mozilla/firefox",
  "~/.config/mozilla/firefox", -- newer Firefox builds follow XDG
}

local QUERY = [[
SELECT b.title AS title, p.url AS url,
  -- top-level folders (Bookmarks Menu, Toolbar, Other) aren't worth showing
  CASE WHEN f.parent = 0 OR f.parent IN (SELECT id FROM moz_bookmarks WHERE parent = 0)
    THEN '' ELSE COALESCE(f.title, '') END AS folder
FROM moz_bookmarks b
JOIN moz_places p ON p.id = b.fk
LEFT JOIN moz_bookmarks f ON f.id = b.parent
WHERE b.type = 1 AND p.url NOT LIKE 'place:%'
ORDER BY b.lastModified DESC;
]]

-- sh -c script; $1 profile dir, $2 cache dir, $3 sqlite3, $4 query, $5 output
local REFRESH = [[
set -e
mkdir -p "$2"
cp -f "$1/places.sqlite" "$2/places.sqlite"
if [ -f "$1/places.sqlite-wal" ]; then
  cp -f "$1/places.sqlite-wal" "$2/places.sqlite-wal"
else
  rm -f "$2/places.sqlite-wal"
fi
rm -f "$2/places.sqlite-shm"
"$3" -json "$2/places.sqlite" "$4" > "$5.tmp"
mv -f "$5.tmp" "$5"
]]

local bookmarks = {} -- { title, url, folder, titleLower, urlLower }
local stamps = {} -- profile dir -> "mtime:size" of its db + wal when last read
local refreshing = false
local lastQuery = nil

local function profiles()
  local found = {}
  for _, root in PROFILE_ROOTS do
    local dir = noctalia.expandPath(root)
    local names = noctalia.listDir(dir)
    if names then
      for _, name in names do
        local p = dir .. "/" .. name
        if noctalia.fileExists(p .. "/places.sqlite") then
          table.insert(found, p)
        end
      end
    end
  end
  return found
end

local function stamp(profile)
  local parts = {}
  for _, f in { "/places.sqlite", "/places.sqlite-wal" } do
    local info = noctalia.fileInfo(profile .. f)
    if info then
      table.insert(parts, tostring(info.mtime) .. ":" .. tostring(info.size))
    else
      table.insert(parts, "-")
    end
  end
  return table.concat(parts, "/")
end

local function cacheName(profile)
  return (string.gsub(profile, "[^%w%._-]", "_"))
end

local function rebuild(outputs)
  local seen = {}
  local list = {}
  for _, path in outputs do
    local raw = noctalia.readFile(path)
    local rows = raw and raw ~= "" and noctalia.json.decode(raw) or nil
    if type(rows) == "table" then
      for _, row in rows do
        local url = row.url
        if type(url) == "string" and not seen[url] then
          seen[url] = true
          local title = row.title
          if type(title) ~= "string" or title == "" then
            title = url
          end
          table.insert(list, {
            title = title,
            url = url,
            folder = row.folder or "",
            titleLower = string.lower(title),
            urlLower = string.lower(url),
          })
        end
      end
    end
  end
  bookmarks = list
end

local search -- forward declaration

local function refreshIfChanged()
  if refreshing then
    return
  end
  local all = profiles()
  local stale = {}
  local outputs = {}
  local dataDir = noctalia.pluginDataDir()
  if not dataDir then
    return
  end
  for _, p in all do
    local out = dataDir .. "/" .. cacheName(p) .. ".json"
    table.insert(outputs, out)
    local s = stamp(p)
    if stamps[p] ~= s or not noctalia.fileExists(out) then
      table.insert(stale, { profile = p, stamp = s, out = out })
    end
  end
  if #stale == 0 then
    return
  end

  refreshing = true
  local pending = #stale
  local sqlite = noctalia.getConfig("sqlite3") or "sqlite3"
  for _, job in stale do
    local cacheDir = dataDir .. "/" .. cacheName(job.profile)
    noctalia.runAsync(
      { "sh", "-c", REFRESH, "sh", job.profile, cacheDir, sqlite, QUERY, job.out },
      function(result)
        if result.exitCode == 0 then
          stamps[job.profile] = job.stamp
        else
          noctalia.log("firefox-bookmarks: reading " .. job.profile .. " failed: " .. (result.stderr or ""))
        end
        pending -= 1
        if pending == 0 then
          refreshing = false
          rebuild(outputs)
          if lastQuery then
            search(lastQuery)
          end
        end
      end,
      15000
    )
  end
end

local function bestScore(pattern, b)
  local t = noctalia.fuzzyScore(pattern, b.titleLower)
  -- a match on the address counts for less than one on the name
  local u = noctalia.fuzzyScore(pattern, b.urlLower)
  if u then
    u *= 0.6
  end
  if t and u then
    return math.max(t, u)
  end
  return t or u
end

local function host(url)
  return string.match(url, "^%a[%w+.-]*://([^/]+)") or url
end

search = function(text)
  local pattern = string.lower(noctalia.string.trim(text))
  if pattern == "" then
    launcher.setResults(text, {})
    return
  end
  local limit = noctalia.getConfig("max_results") or 6
  local scored = {}
  for _, b in bookmarks do
    local s = bestScore(pattern, b)
    if s then
      table.insert(scored, { b = b, s = s })
    end
  end
  table.sort(scored, function(a, c)
    return a.s > c.s
  end)
  local results = {}
  for i = 1, math.min(limit, #scored) do
    local b = scored[i].b
    local sub = host(b.url)
    if b.folder ~= "" then
      sub = b.folder .. "  ·  " .. sub
    end
    table.insert(results, {
      id = b.url,
      title = b.title,
      subtitle = sub,
      glyph = "bookmark",
      score = scored[i].s,
    })
  end
  launcher.setResults(text, results)
end

function onQuery(text)
  lastQuery = text
  search(text)
  refreshIfChanged()
end

function onActivate(id)
  local cmd = noctalia.getConfig("open_command") or "xdg-open"
  noctalia.runAsync({ cmd, id })
end

function onConfigChanged()
  stamps = {}
  refreshIfChanged()
end

refreshIfChanged()
