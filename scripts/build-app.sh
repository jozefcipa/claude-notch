#!/bin/sh
# Builds ClaudeNotch.app (ad-hoc signed), zips it for a GitHub release and installs it to /Applications.
set -e
cd "$(dirname "$0")/.."
swift build -c release
APP=ClaudeNotch.app
rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp .build/release/ClaudeNotch "$APP/Contents/MacOS/"
cp scripts/hook.sh scripts/install-hooks.sh Resources/AppIcon.icns "$APP/Contents/Resources/"

cat > "$APP/Contents/Info.plist" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>local.claude-notch</string>
  <key>CFBundleName</key><string>Claude Notch</string>
  <key>CFBundleExecutable</key><string>ClaudeNotch</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>LSUIElement</key><true/>
  <key>NSAppleEventsUsageDescription</key><string>Claude Notch brings the iTerm window of a session to the front when you click it.</string>
</dict></plist>
PL
codesign --force --deep -s - "$APP"
ditto -c -k --keepParent "$APP" ClaudeNotch.zip
pkill -x ClaudeNotch 2>/dev/null || true
rm -rf "/Applications/$APP"; cp -R "$APP" /Applications/
echo "installed /Applications/$APP"
