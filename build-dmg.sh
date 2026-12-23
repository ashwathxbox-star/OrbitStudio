#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
APP_NAME="Orbit"
BUNDLE_ID="com.orbitstudio.Orbit"
VERSION="1.0.0"
DIST="$PWD/dist"
APP="$DIST/$APP_NAME.app"
DMG="$DIST/$APP_NAME-$VERSION-macOS.dmg"

command -v swift >/dev/null || { echo "Swift is missing. Install Xcode Command Line Tools: xcode-select --install"; exit 1; }
command -v hdiutil >/dev/null || { echo "hdiutil is only available on macOS."; exit 1; }

swift build -c release
rm -rf "$APP" "$DIST/dmg-root"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$DIST/dmg-root"
cp ".build/release/OrbitStudio" "$APP/Contents/MacOS/Orbit"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Orbit</string>
<key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
<key>CFBundleName</key><string>$APP_NAME</string>
<key>CFBundleDisplayName</key><string>$APP_NAME</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>NSHighResolutionCapable</key><true/>
<key>NSPrincipalClass</key><string>NSApplication</string>
</dict></plist>
PLIST
chmod +x "$APP/Contents/MacOS/Orbit"
# Ad-hoc signing allows local testing; it is not Developer ID notarisation.
codesign --force --deep --sign - "$APP"
cp -R "$APP" "$DIST/dmg-root/"
ln -s /Applications "$DIST/dmg-root/Applications"
hdiutil create -volname "$APP_NAME" -srcfolder "$DIST/dmg-root" -ov -format UDZO "$DMG"
rm -rf "$DIST/dmg-root"
echo "Created: $DMG"
