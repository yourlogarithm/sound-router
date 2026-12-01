#!/bin/sh
# Builds SoundRouter.app (menu-bar only, ad-hoc signed) next to this script.
set -e
cd "$(dirname "$0")"
APP=SoundRouter.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
swiftc -O main.swift -o "$APP/Contents/MacOS/SoundRouter"

# icon.svg -> AppIcon.icns (qlmanage renders SVG via WebKit, no extra tools needed)
TMP=$(mktemp -d)
qlmanage -t -s 1024 -o "$TMP" icon.svg >/dev/null
mkdir "$TMP/AppIcon.iconset"
for s in 16 32 128 256 512; do
    sips -z $s $s "$TMP/icon.svg.png" --out "$TMP/AppIcon.iconset/icon_${s}x${s}.png" >/dev/null
    sips -z $((s*2)) $((s*2)) "$TMP/icon.svg.png" --out "$TMP/AppIcon.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
mkdir -p "$APP/Contents/Resources"
iconutil -c icns "$TMP/AppIcon.iconset" -o "$APP/Contents/Resources/AppIcon.icns"
rm -rf "$TMP"

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key><string>local.soundrouter</string>
    <key>CFBundleName</key><string>SoundRouter</string>
    <key>CFBundleExecutable</key><string>SoundRouter</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>LSMinimumSystemVersion</key><string>15.0</string>
    <key>LSUIElement</key><true/>
    <key>NSMicrophoneUsageDescription</key><string>SoundRouter plays your capture card's audio input on your speakers.</string>
</dict>
</plist>
EOF
codesign --force --sign - "$APP"
echo "Built $APP"
