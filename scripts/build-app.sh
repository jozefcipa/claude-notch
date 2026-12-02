#!/bin/sh
# Builds ClaudeSessionsBar.app (ad-hoc signed) and installs it to /Applications.
set -e
cd "$(dirname "$0")/.."
swift build -c release
APP=ClaudeSessionsBar.app
rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp .build/release/ClaudeSessionsBar "$APP/Contents/MacOS/"
cp scripts/hook.sh scripts/install-hooks.sh Resources/AppIcon.icns "$APP/Contents/Resources/"

cat > "$APP/Contents/Info.plist" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>local.claude-sessions-bar</string>
  <key>CFBundleName</key><string>Claude Sessions Bar</string>
  <key>CFBundleExecutable</key><string>ClaudeSessionsBar</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>LSUIElement</key><true/>
  <key>NSAppleEventsUsageDescription</key><string>Claude Sessions Bar brings the iTerm window of a session to the front when you click it.</string>
</dict></plist>
PL
codesign --force --deep -s - "$APP"
pkill -x ClaudeSessionsBar 2>/dev/null || true
rm -rf "/Applications/$APP"; cp -R "$APP" /Applications/
echo "installed /Applications/$APP"
