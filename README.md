# NotchHub

A hover-to-expand notch utility for Mac: Music controls, a Pomodoro timer, a quick camera mirror, a system HUD, and clipboard history — all tucked behind the notch.

## Install

1. Download `NotchHub-Installer.dmg` and open it.
2. Drag `NotchHub.app` into the `Applications` shortcut in the same window.
3. **First launch only:** this app isn't notarized by Apple (no paid developer account was used to build it), so macOS Gatekeeper will initially refuse to open it.
   - In Finder, go to `Applications`, **right-click (or Control-click) NotchHub** → **Open** → click **Open** again in the dialog that appears.
   - If that doesn't offer an "Open" option, go to **System Settings → Privacy & Security**, scroll down, and click **Open Anyway** next to the NotchHub notice, then confirm.
4. Hover your mouse over the notch at the top of the screen to expand it.

## Permissions it will ask for

NotchHub is a plain menu-bar-only app (no Dock icon — quit it from its menu bar icon). Each permission is requested only when you first use the relevant feature:

- **Camera** — for the Mirror tab.
- **Automation (Music / Spotify / VLC)** — to show what's playing and control playback.
- **Automation (System Events) + Accessibility** — for the Dark/Light toggle and Lock button.

All are grantable/revocable anytime in **System Settings → Privacy & Security**.

## Known limitations

- Only Music.app, Spotify, and VLC are supported for now-playing info — browser-based playback (e.g. a YouTube tab) can't be read, since macOS blocks the system-wide API a third-party app would need for that.
- Lock and Awake (keep-awake) buttons are still being debugged in this build.
