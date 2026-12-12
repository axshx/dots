# rot

Quickshell desktop shell for Hyprland, replacing noctalia.

## Basics
- Lives in `~/.config/quickshell/rot/`, run with `qs -c rot`. Versioned in the chezmoi dots repo (`~/dots`, public), one commit per slice.
- rot (this quickshell config) is the daily driver, autostarted by Hyprland. `SUPER+CTRL+R` swaps to noctalia while it stays installed as a fallback.
- Packages from pacman only (no aur, hyprpm, flatpak, npm, go). Needed: `noto-fonts grim slurp gpu-screen-recorder cliphist satty`.
- Look: clean, apple-ish, theme-colored. Translucent surfaces blurred by Hyprland via layerrules on `rot-*` namespaces. Gently rounded, 1px hairline outlines, soft shadows (cut out under the glass) on floating panels but not the bar, no overshoot in motion. Cream is for text and slider fills, not for filling active things. Noto Sans for text, Lucide svg icons (vendored, ISC) recolored at runtime.

## Config
- `colors.conf`: ghostty theme format (`palette = N=#hex` 0-15, `background`, `foreground`, `cursor-color`, `selection-background`), so terminal themes paste in. UI roles derived: surface = background shifted, accent = 7 (the soft foreground, so the UI accent stays neutral), error = 1, success = 2, warning = 3. Lines like `accent = 5` override the mapping. Hot reload.
- `config.json`: everything else (wallpaper path, idle times, ...). No settings GUI.

## Bar
- Top, same position and layout on both monitors (DP-2 2560x1440, HDMI-A-1 rotated 1080x1920). No separate compact mode; the tray chevron keeps the narrow one from overflowing.
- Left: rot glyph (session menu), then workspace numbers. Only occupied + active shown; active sits on a faint tile.
- Right, from the edge inwards: clock, control center, volume, network, bluetooth, tray chevron (tray apps collapse behind it). Red recording dot while recording.
- Clock click: notification history (no calendar).
- Icon popovers:
  - volume: slider + output device picker, no per-app mixer. Virtual sinks (the equrv EQ) are hidden; they sit in front of whichever real output is default.
  - network: ethernet status (ip, speed); wifi list/connect only if `wlan0` becomes available; docker bridges hidden; via `nmcli`
  - bluetooth: devices
- Session menu: lock, suspend (locks first), logout, reboot, shutdown. Every item needs a second click within ~3s (item turns red, label asks "Shut Down?" etc.). Not built yet.

## Control center
- Big Sur layout: network + bluetooth in one card, do not disturb card beside it, then Display and Sound cards. Capture tile comes with the capture slice.
- Volume slider + output picker.
- Brightness slider per monitor (both via ddcutil). Brightness has no bind.
- No media card.

## Popover design
- Every popover is a panel of cards. Three text styles only: title (semibold), body, caption (smaller, dimmed). Icons sit on soft rounded tiles, brighter when on. One slider style: thin track, knob, icon at each end; values sit top-right of their row in caption style.
- Panels live in one fullscreen window per screen, mapped only while one is open: keeping it mapped holds ~125 MiB of vram, and Hyprland stretches the old frame when a window resizes, so the bar's window keeps its size. Starting `ddcutil` freezes the shell for ~300ms, so brightness is read after the panel has opened.

## Launcher (`SUPER+Space`)
- Spotlight-style: centered search box, results grow below.
- Apps: fuzzy match ranked by launch frequency (stored locally).
- Calculator result on top; enter copies it.
- Clipboard mode (`clip` or tab): cliphist history with search and image thumbnails; enter copies (no auto-paste).
- Empty query: "Frequently Used" then "All Apps" (alphabetical, scrollable) so every installed app can be browsed.
- Toggled over IPC (`qs -c rot ipc call launcher toggle`).
- Clipboard history comes from two autostarted watchers (`wl-paste --type text|image --watch cliphist store`); browser `<img>` html lines are hidden.
- No web or file search.

## Notifications
- Banners top-right on both monitors, ~5s; critical stay until dismissed. Action buttons when sent.
- History grouped per app, persisted in `~/.local/state/rot/`.
- DND hides banners, still logs them.
- Banners: clicking opens the app (default action) or dismisses; x on hover; hovering pauses the 5s timer.
- History (clock click): cards per app with per-app and "Clear All", last 100 kept; transient notifications are not logged. DND state persists.

## OSD
- Bottom-center panel on both monitors, icon + bar, fades after ~1.5s. Volume, and brightness when changed.

## Capture (`SUPER+SHIFT+S`)
- Picker: screenshot / record x region / full screen. No window mode, no annotations in rot.
- Screenshots: grim + slurp, saved to `~/Pictures/Screenshots`, copied to clipboard, notification with thumbnail; clicking it opens satty.
- Recording: gpu-screen-recorder, mp4 to `~/Videos/Recordings`, no audio. Stop with the same bind or the red bar dot.
- Picker is a bottom-center toolbar on the focused monitor (Esc closes, Enter = region screenshot); the control center Screen Capture tile opens it too. The bar dot shows elapsed time.
- Banner clicks: screenshot opens satty on the file, recording opens the video.

## Sounds
- Played with `pw-play`. `sounds/<name>.*` in the shell dir overrides the freedesktop theme fallback. `"sounds": false` in config.json mutes all.
- volume (tick on volume change, at most one per ~90ms), notification (silent under DND), screenshot, record-start, record-stop. Nothing for lock, login or errors.

## Wallpaper
- Background layer window per screen, path from config, crossfade on change, `sourceSize` capped to the screen. Thumbnail picker later.

## Lock, idle, polkit
- Lockscreen: blurred wallpaper, big clock, centered password field, PAM.
- Idle via quickshell idle monitor: lock at 10 min, screens off at 15 (configurable).
- Polkit agent: centered modal matching the lockscreen, shows reason, password, cancel/auth.
- Lock via session menu ("Lock Screen"), idle, or `qs -c rot ipc call lock lock`. Suspend from the session menu locks first. PAM uses rot's own `pam/lock` (password only, no faillock).
- Times in config.json: `lockMinutes`, `screensOffMinutes`. Apps that inhibit idle (video) are respected.
- Hyprland `misc.allow_session_lock_restore` lets a restarted rot take over a lock if rot crashed while locked.

## Build order (sign-off after each)
1. bar + wallpaper + colors
2. popovers + osd
3. control center
4. launcher + clipboard
5. notifications
6. capture
7. lockscreen + polkit
8. retire noctalia; repoint the desktop-theme skill at `colors.conf`
