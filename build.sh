#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$ROOT_DIR/build"
APP_NAME="Time Zone"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

rm -rf "$BUILD_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

SDK_PATH="$(xcrun --show-sdk-path --sdk macosx)"
ARCH="$(uname -m)"
TARGET="${ARCH}-apple-macosx27.0"

swiftc \
    -Osize \
    -whole-module-optimization \
    -target "$TARGET" \
    -sdk "$SDK_PATH" \
    -Xlinker -dead_strip \
    -framework AppKit \
    -framework SwiftUI \
    -framework Combine \
    -framework ServiceManagement \
    "$ROOT_DIR/TimeZone/NativeClockFormat.swift" \
    "$ROOT_DIR/TimeZone/WorldLocations.swift" \
    "$ROOT_DIR/TimeZone/UpdateChecker.swift" \
    "$ROOT_DIR/TimeZone/MenuBarPopoverView.swift" \
    "$ROOT_DIR/TimeZone/TimeZoneApp.swift" \
    -o "$MACOS_DIR/TimeZone"

strip -rSTx "$MACOS_DIR/TimeZone"

cp "$ROOT_DIR/TimeZone/Info.plist" "$CONTENTS_DIR/Info.plist"

xcrun actool "$ROOT_DIR/TimeZone/AppIcon.icon" \
    --compile "$RESOURCES_DIR" \
    --app-icon AppIcon \
    --compress-pngs \
    --include-all-app-icons \
    --enable-on-demand-resources NO \
    --development-region en \
    --target-device mac \
    --minimum-deployment-target 27.0 \
    --platform macosx \
    --output-partial-info-plist "$BUILD_DIR/assetcatalog_generated_info.plist" >/dev/null

codesign --force --deep --sign - "$APP_BUNDLE"
codesign --verify --deep --strict "$APP_BUNDLE"

echo "Built $APP_BUNDLE"
