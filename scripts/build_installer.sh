#!/bin/bash
set -e

APP_NAME="MacDirectoryStat"
BUILD_DIR=".build/release"
APP_DIR="$APP_NAME.app"

echo "Building release executable..."
swift build -c release

echo "Creating .app bundle structure..."
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"

echo "Copying executable..."
cp "$BUILD_DIR/$APP_NAME" "$APP_DIR/Contents/MacOS/"

echo "Creating Info.plist..."
cat > "$APP_DIR/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>com.knowlesy.MacDirectoryStat</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

echo "Creating DMG installer..."
DMG_NAME="${APP_NAME}_Installer.dmg"
rm -f "$DMG_NAME"
hdiutil create -volname "$APP_NAME" -srcfolder "$APP_DIR" -ov -format UDZO "$DMG_NAME"

echo "Cleaning up .app bundle..."
rm -rf "$APP_DIR"

echo "Done! Installer created at $DMG_NAME"
