#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="${1:-0.2.0}"
APP_BUNDLE="$ROOT_DIR/build/Time Zone.app"
DMG_PATH="$ROOT_DIR/Time Zone-v${VERSION}.dmg"
STAGING_DIR="$ROOT_DIR/build/dmg_staging"

"$ROOT_DIR/build.sh"

rm -rf "$STAGING_DIR" "$DMG_PATH"
mkdir -p "$STAGING_DIR"
cp -R "$APP_BUNDLE" "$STAGING_DIR/"
ln -s /Applications "$STAGING_DIR/Applications"

hdiutil create -volname "Time Zone" \
    -srcfolder "$STAGING_DIR" \
    -ov -format UDZO \
    "$DMG_PATH"

rm -rf "$STAGING_DIR"
echo "Created $DMG_PATH"
