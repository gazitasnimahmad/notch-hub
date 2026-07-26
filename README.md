# NotchHub

<p align="center">
  <img src="docs/hero.png" alt="NotchHub" width="660">
</p>

<p align="center">
  <a href="https://github.com/gazitasnimahmad/notch-hub/releases/download/v1.0.0/NotchHub-Installer.dmg">
    <strong>⬇ Download NotchHub-Installer.dmg</strong>
  </a>
  · <a href="https://github.com/gazitasnimahmad/notch-hub/releases/latest">All releases</a>
</p>

A hover-to-expand notch utility for Mac. Move your mouse to the notch and it grows into a small panel with five widgets — no window to find, no Dock icon in the way.

## Features

- 🎵 **Music** — shows what's playing in Music, Spotify, or VLC with artwork, play/pause/skip, and a draggable scrub bar to seek within the track.
- ⏱ **Timer** — a Pomodoro-style countdown with presets, that keeps running even after you collapse the panel.
- 📷 **Mirror** — a quick live camera preview, handy right before a video call.
- 🎛 **System** — battery, Wi-Fi status, volume, brightness, and a Dark/Light appearance toggle at a glance.
- 📋 **Clipboard** — remembers your last several copied snippets; click one to copy it again.

## Install

1. Download **[NotchHub-Installer.dmg](https://github.com/gazitasnimahmad/notch-hub/releases/download/v1.0.0/NotchHub-Installer.dmg)** and open it.
2. Drag `NotchHub.app` into the `Applications` shortcut in the same window.
3. **First launch only:** this build isn't notarized by Apple (no paid developer account was used), so macOS Gatekeeper will initially refuse to open it.
   - In Finder, go to `Applications`, **right-click (or Control-click) NotchHub** → **Open** → click **Open** again in the dialog that appears.
   - If that doesn't offer an "Open" option, go to **System Settings → Privacy & Security**, scroll down, and click **Open Anyway** next to the NotchHub notice, then confirm.
4. Hover your mouse over the notch at the top of the screen to expand it.

## Permissions it will ask for

NotchHub is a plain menu-bar-only app (no Dock icon — quit it from its menu bar icon). Each permission is requested only when you first use the relevant feature, and all are grantable/revocable anytime in **System Settings → Privacy & Security**:

- **Camera** — for the Mirror tab.
- **Automation (Music / Spotify / VLC)** — to show what's playing and control playback.
- **Automation (System Events) + Accessibility** — for the Dark/Light toggle and Lock button.

## Known limitations

- Only Music.app, Spotify, and VLC are supported for now-playing info — browser-based playback (e.g. a YouTube tab) can't be read, since macOS blocks the system-wide API a third-party app would need for that.
- Lock and Awake (keep-awake) buttons are still being debugged in this build.

## Building from source

No Xcode installation required — this is a plain Swift Package.

```bash
git clone https://github.com/gazitasnimahmad/notch-hub.git
cd notch-hub
Packaging/make_dmg.sh   # builds NotchHub.app and packages NotchHub-Installer.dmg
```

To just build and run locally without packaging a DMG: `swift build -c release`, then `Packaging/build_app.sh` to assemble the `.app` bundle.
