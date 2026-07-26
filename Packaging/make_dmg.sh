#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="NotchHub"
VOLUME_NAME="NotchHub Installer"
DMG_NAME="$APP_NAME-Installer.dmg"
STAGING_DIR="$ROOT_DIR/.dmg-staging"
TMP_DMG="$ROOT_DIR/.notchhub-tmp.dmg"
FINAL_DMG="$ROOT_DIR/$DMG_NAME"
BACKGROUND_PNG="$ROOT_DIR/Packaging/dmg-background.png"

# Rebuild the .app fresh so the DMG always ships the latest code.
"$ROOT_DIR/Packaging/build_app.sh"

echo "Rendering DMG background artwork..."
swift "$ROOT_DIR/Packaging/generate_background.swift" "$BACKGROUND_PNG"

echo "Preparing DMG staging folder..."
rm -rf "$STAGING_DIR"
mkdir -p "$STAGING_DIR/.background"
cp -R "$ROOT_DIR/$APP_NAME.app" "$STAGING_DIR/$APP_NAME.app"
cp "$BACKGROUND_PNG" "$STAGING_DIR/.background/background.png"
ln -s /Applications "$STAGING_DIR/Applications"

rm -f "$TMP_DMG" "$FINAL_DMG"

echo "Creating writable DMG..."
hdiutil create -volname "$VOLUME_NAME" -srcfolder "$STAGING_DIR" -ov -format UDRW -fs HFS+ -size 60m "$TMP_DMG"

echo "Mounting for styling..."
ATTACH_OUTPUT=$(hdiutil attach "$TMP_DMG" -readwrite -noverify -noautoopen)
MOUNT_DIR=$(echo "$ATTACH_OUTPUT" | grep -E '^/dev/' | grep '/Volumes/' | sed -E 's/^.*(\/Volumes\/.*)$/\1/')
echo "Mounted at $MOUNT_DIR"

osascript <<APPLESCRIPT
tell application "Finder"
    tell disk "$VOLUME_NAME"
        open
        delay 1
        set current view of container window to icon view
        try
            set toolbar visible of container window to false
            set statusbar visible of container window to false
        end try
        set the bounds of container window to {400, 120, 1070, 560}
        set viewOptions to the icon view options of container window
        set arrangement of viewOptions to not arranged
        set icon size of viewOptions to 96
        set text size of viewOptions to 12
        set background picture of viewOptions to file ".background:background.png"
        set position of item "$APP_NAME.app" of container window to {165, 190}
        set position of item "Applications" of container window to {495, 190}
        close
        open
        update without registering applications
        delay 2
    end tell
end tell
APPLESCRIPT

sync
hdiutil detach "$MOUNT_DIR"

echo "Compressing final DMG..."
hdiutil convert "$TMP_DMG" -format UDZO -imagekey zlib-level=9 -o "$FINAL_DMG"

rm -f "$TMP_DMG"
rm -rf "$STAGING_DIR"

echo "Done: $FINAL_DMG"
