# rot

Quickshell desktop shell for Hyprland, replacing noctalia.

## Basics
- Lives in `~/.config/quickshell/rot/`, run with `qs -c rot`. Versioned in the chezmoi dots repo (`~/dots`, public), one commit per slice.
- Noctalia stays the daily driver until rot covers everything. `SUPER+CTRL+R` swaps rot <-> noctalia while testing.
- Packages from pacman only (no aur, hyprpm, flatpak, npm, go). Needed: `inter-font grim slurp gpu-screen-recorder cliphist satty`.
- Look: clean, apple-ish, theme-colored. Translucent surfaces blurred by Hyprland via layerrules on `rot-*` namespaces. Rounded, soft shadows, no borders. Inter for text, Lucide svg icons (vendored, ISC) recolored at runtime.

## Config
- `colors.conf`: ghostty theme format (`palette = N=#hex` 0-15, `background`, `foreground`, `cursor-color`, `selection-background`), so terminal themes paste in. UI roles derived: surface = background shifted, accent = 4, error = 1, success = 2, warning = 3. Lines like `accent = 5` override the mapping. Hot reload.
- `config.json`: everything else (wallpaper path, idle times, ...). No settings GUI.

## Bar
- Top, same position and layout on both monitors (DP-2 2560x1440, HDMI-A-1 rotated 1080x1920). No separate compact mode; the tray chevron keeps the narrow one from overflowing.
- Left: rot glyph (session menu), then workspace pills with numbers. Only occupied + active shown; active is wider and accent-colored.
- Right, from the edge inwards: clock, control center, volume, network, bluetooth, tray chevron (tray apps collapse behind it). Red recording dot while recording.
- Clock click: notification history (no calendar).
- Icon popovers:
  - volume: slider + output device picker, no per-app mixer. Virtual sinks (the equrv EQ) are hidden; they sit in front of whichever real output is default.
  - network: ethernet status (ip, speed); wifi list/connect only if `wlan0` becomes available; docker bridges hidden; via `nmcli`
  - bluetooth: devices
- Session menu: lock, suspend (locks first), logout, reboot, shutdown.

## Control center
- Tiles: network, bluetooth, do not disturb, capture (opens capture picker).
- Volume slider + output picker.
- Brightness slider per monitor (both via ddcutil). Brightness has no bind.
- No media card.

## Launcher (`SUPER+Space`)
- Spotlight-style: centered search box, results grow below.
- Apps: fuzzy match ranked by launch frequency (stored locally).
- Calculator result on top; enter copies it.
- Clipboard mode (`clip` or tab): cliphist history with search and image thumbnails; enter copies (no auto-paste).
- No web or file search.

## Notifications
- Banners top-right on both monitors, ~5s; critical stay until dismissed. Action buttons when sent.
- History grouped per app, persisted in `~/.local/state/rot/`.
- DND hides banners, still logs them.

## OSD
- Bottom-center pill on both monitors, icon + bar, fades after ~1.5s. Volume, and brightness when changed.

## Capture (`SUPER+SHIFT+S`)
- Picker: screenshot / record x region / full screen. No window mode, no annotations in rot.
- Screenshots: grim + slurp, saved to `~/Pictures/Screenshots`, copied to clipboard, notification with thumbnail; clicking it opens satty.
- Recording: gpu-screen-recorder, mp4 to `~/Videos/Recordings`, no audio. Stop with the same bind or the red bar dot.

## Sounds
- Played with `pw-play`. `sounds/<name>.*` in the shell dir overrides the freedesktop theme fallback. `"sounds": false` in config.json mutes all.
- volume (tick on volume change, at most one per ~90ms), notification (silent under DND), screenshot, record-start, record-stop. Nothing for lock, login or errors.

## Wallpaper
- Background layer window per screen, path from config, crossfade on change, `sourceSize` capped to the screen. Thumbnail picker later.

## Lock, idle, polkit
- Lockscreen: blurred wallpaper, big clock, centered password field, PAM.
- Idle via quickshell idle monitor: lock at 10 min, screens off at 15 (configurable).
- Polkit agent: centered modal matching the lockscreen, shows reason, password, cancel/auth.

## Build order (sign-off after each)
1. bar + wallpaper + colors
2. popovers + osd
3. control center
4. launcher + clipboard
5. notifications
6. capture
7. lockscreen + polkit
8. retire noctalia; repoint the desktop-theme skill at `colors.conf`
