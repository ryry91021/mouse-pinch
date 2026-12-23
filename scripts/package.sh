#!/bin/bash

set -euo pipefail

cd "$(dirname "$0")/.."

APP="dist/MousePinch.app"

# Compile an optimized release binary
swift build -c release

BIN_DIR="$(swift build -c release --show-bin-path)"

# Create the application directory structure
mkdir -p "$APP/Contents/MacOS"

# Copy the executable and application metadata
cp "$BIN_DIR/mouse-pinch" "$APP/Contents/MacOS/MousePinch"
cp packaging/Info.plist "$APP/Contents/Info.plist"

# Validate metadata and ad-hoc sign the application
plutil -lint "$APP/Contents/Info.plist"
codesign --force --sign - "$APP"

echo "Application created: $APP"