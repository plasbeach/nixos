# beach-shell

The desktop shell of this config: bar, launcher, control center, notifications,
lock screen, wallpaper, clipboard, window switcher. It is a set of small QML
files run by [Quickshell](https://quickshell.org/docs/), so every pixel of it
can be changed here.

## Change it

**Without code**, with changes applied live:

- `Super+Z` opens the settings: colours, sizes, bar position and style, which
  widgets are on the bar and in which order.
- They are saved in `~/.config/beach-shell/config.json`, which you can edit too
  (*Edit file*). It only holds what differs from [`config.json`](config.json),
  the defaults, which lists every option. To make your changes part of the
  repo, copy them into that one.

**With code:**

```sh
beach dev      # runs the shell from ~/nixos/home/beach-shell
```

Every time you save a file the shell reloads. `Ctrl+C` goes back to the installed
version; `rebuild` installs your changes (`git add` new files first).

| I want to | Do this |
|---|---|
| add a button to the bar | an entry under `custom` in config.json (icon, text or command, onClick), then `"custom:name"` in `bar.left`, `center` or `right` |
| group widgets in a capsule | put them in a list inside the list: `["cpu-temp", "ram"]` |
| put my own image on the bar | *Logo* in the settings, `beach logo picture.png`, or `widgets.control-center.image` in config.json (svg, png, jpg, webp...); `beach logo default` goes back. The plasbeach logo follows the colours, your image keeps its own |
| add my calendar or to-do list | click the clock, then *Accounts*: a link or .ics file, or a CalDAV account (Nextcloud, iCloud, Infomaniak...) |
| add a real widget | `Bar/MyThing.qml` starting from `BarItem { }`, then `"my-thing"` in the bar |
| add a panel | `Panels/MyPanel.qml` starting from `Panel { }`, opened by `beach toggle my-panel` |
| use my own colours | *Your own* in the settings, or `"profile": "custom"` and `"colors": { "primary", "secondary", "tertiary", "background", "text" }` in config.json; the rest is worked out from these 5 (`Services/Colours.qml`) |
| zoom into the wallpaper | hold click on the empty desktop. Right click zooms out, middle click starts over |
| change the fractal | `Super+F`: which one, start over, automatic zoom and the speeds. Or `beach fractal star`, `beach fractal home`, `beach fractal auto`, `beach fractal span`, and `wallpaper.fractal...` in config.json. The automatic zoom goes on behind windows unless *Behind windows* is on *Pause*, and always waits while one is fullscreen. With several screens, *One across all* shows one large fractal over all of them, placed as in `monitors`; zooming on one moves them all. The wallpaper is its own project, [fractal-desktop](https://github.com/plasbeach/fractal-desktop), updated with `nix flake update fractal-desktop` |
| keep the apps' own colours in the tray | *App icons* in the settings, or `widgets.tray.themed` in config.json |
| take the colours from the wallpaper | *From the wallpaper* in the settings, or `beach profile wallpaper` |
| change the font | *Font* in the settings, `beach font "Fira Code"` (any installed font), or `font.family` in config.json. The terminals follow it unless *Terminal* is on *Keep its own*; they need a monospaced one. To add one to the list: its package in `fonts.packages` (`modules/desktop.nix`) and its name in `font.choices`. The login screen keeps Gothic Terminal |
| change the mouse cursor | *Mouse cursor* in the settings, `beach cursor plasbeach-crystal 32`, or `cursor` in config.json. The four plasbeach ones (neon, crystal, diamond, pixel) follow the colours; any other theme put in `~/.local/share/icons` shows up too |
| redraw the plasbeach cursors | `assets/cursors/plasbeach_cursors.py`: polygons, styles and the pixel pictures |
| add a colour profile | a `.json` in `assets/palettes/` |
| give another app the colours | a function in `scripts/theme.py` |
| hide the bar | `Super+H`, again to bring it back (or `beach bar`). It is back at the next login |
| record the screen | `Super+R` picks an area, `Super+Shift+R` takes the whole screen, `Super+R` again or a click on the red timer stops. With the computer's sound, in `~/Videos/Recordings` |
| copy text from a picture or a video | `Super+O`, then select it (English, French, German; the list is `enableLanguages` in `home/beach-shell.nix`) |
| change the night light | *Night light* in the settings, or `nightLight` in config.json: hours and warmth. The button in the control center turns it on or off until the next change |
| change the fan and case lights | *Fan and case lights* in the settings, `beach leds solid`, or `leds` in config.json. *OpenRGB app* leaves them alone, to set them in that app. Only on hosts with `modules/leds.nix` |
| see the music move | *Music visualizer* in the settings: on the bar (the `visualizer` widget), on the wallpaper. `cava.conf` has the finer settings |
| change the battery messages and the sleep | `battery` (low and critical, in %) and `idle.sleep` (seconds without input, on battery only) in config.json. It doesn't sleep while music plays or the screen is recorded |
| change a shortcut | `home/hypr/config/binds.lua` (and `Tutorial.qml` if it is in there) |

Bar widgets: launcher, wallpaper, clock, agenda (next event), todo
(open to-dos), workspaces, window-title, media (the song title, click for the player), visualizer (moves with the music), cpu, cpu-temp, gpu-temp, ram, tray, notifications, network, bluetooth, volume,
brightness, battery, keyboard, control-center, settings, session, spacer.
Icon names: <https://fonts.google.com/icons> (Sharp style).

## Files

```
shell.qml         what is on screen, and the functions `beach` can call
lock.qml          the lock screen, a separate process (LockSurface.qml is its look)
config.json       default settings
Tutorial.qml      the keybind tutorial (Tutorial in the settings, or `beach tutorial`)
Common/           Config (settings), Theme (colours), Ui (which panel is open)
Services/         data: audio, network, stats, notifications, search...
Widgets/          building blocks: Label, Icon, Btn, Slide, ListRow, Card...
Bar/  Panels/     one file per bar widget / panel
scripts/          app colours, fan lights, mouse cursor, Firefox bookmarks reader, calendars
                  and to-dos
```

## Calendars and to-dos

Nothing about your accounts is in this repo: the list is in
`~/.local/share/beach-shell/accounts.json`, passwords and calendar links are in
the keyring.

- **Link or file**: read-only. Google Calendar: *Settings > your calendar >
  Secret address in iCal format*. Outlook: *Settings > Shared calendars >
  Publish*. School timetables usually have such a link too.
- **CalDAV**: also brings the account's task lists. Use an app password when the
  account has two-factor login.
- **Endotitre** (plasbeach setup only): the calendars and to-dos of plasbea.ch.
- With no account that has to-dos, they are kept on this computer.

`beach help` lists the commands, `beach log` shows what went wrong.
