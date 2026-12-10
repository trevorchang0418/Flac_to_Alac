#!/bin/bash
# 重新建置「FLAC轉ALAC.app」：bash src/build_app.sh
set -e
cd "$(dirname "$0")/.."
APP="FLAC轉ALAC.app"
TMP="$(mktemp -d)"

rm -rf "$APP"
osacompile -o "$APP" "src/FLAC轉ALAC.applescript"
cp flac2alac.sh "$APP/Contents/Resources/flac2alac.sh"
chmod +x "$APP/Contents/Resources/flac2alac.sh"

# 圖示
swift src/make_icon.swift "$TMP/icon.png"
mkdir "$TMP/applet.iconset"
for s in 16 32 128 256 512; do
  sips -z $s $s "$TMP/icon.png" --out "$TMP/applet.iconset/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) "$TMP/icon.png" --out "$TMP/applet.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
ICON="$(/usr/libexec/PlistBuddy -c "Print :CFBundleIconFile" "$APP/Contents/Info.plist")"
iconutil -c icns "$TMP/applet.iconset" -o "$APP/Contents/Resources/${ICON%.icns}.icns"
rm -f "$APP/Contents/Resources/Assets.car"
/usr/libexec/PlistBuddy -c "Delete :CFBundleIconName" "$APP/Contents/Info.plist" 2>/dev/null || true

/usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier local.flac2alac" "$APP/Contents/Info.plist" 2>/dev/null \
  || /usr/libexec/PlistBuddy -c "Add :CFBundleIdentifier string local.flac2alac" "$APP/Contents/Info.plist"

codesign --force --deep -s - "$APP" 2>/dev/null
touch "$APP"
rm -rf "$TMP"
echo "已建立 $APP"
