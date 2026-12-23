#!/bin/bash

set -euo pipefail

cd "$(dirname "$0")/.."

APP="dist/MousePinch.app"

# Compile an optimized release binary
swift build -c release

BIN_DIR="$(swift build -c release --show-bin-path)"

# Create the application directory structure
mkdir -p "$APP/Contents/MacOS"
mkdir -p "$APP/Contents/Resources"

# Copy the executable and application metadata
cp "$BIN_DIR/mouse-pinch" "$APP/Contents/MacOS/MousePinch"
cp packaging/Info.plist "$APP/Contents/Info.plist"
# Copy the application icon
cp packaging/MousePinch.icns \
    "$APP/Contents/Resources/MousePinch.icns"

VERSION="${1:-0.1.0}"
BUILD_NUMBER="${GITHUB_RUN_NUMBER:-1}"

/usr/libexec/PlistBuddy \
    -c "Set :CFBundleShortVersionString $VERSION" \
    "$APP/Contents/Info.plist"

/usr/libexec/PlistBuddy \
    -c "Set :CFBundleVersion $BUILD_NUMBER" \
    "$APP/Contents/Info.plist"

# Validate metadata and ad-hoc sign the application
plutil -lint "$APP/Contents/Info.plist"
codesign --force --sign - "$APP"

echo "Application created: $APP"
