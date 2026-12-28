#!/bin/sh
# package_app.sh: build "Snowboard Kids.app": the native game (link.sh, macOS host, Metal
# renderer). The game's data is made from your cartridge's ROM while it builds and is part
# of the executable, so the app needs no ROM: it can be copied and run on its own.
#
#   build/native/sbk1/macos-metal/Snowboard Kids.app
#     Contents/MacOS/snowboardkids        the game, its data inside
#     Contents/Resources/icon.icns        the icon
#
# Saves (the Controller Paks) and keys.cfg are in ~/Library/Application Support/Snowboard Kids;
# a release's are in "Snowboard Kids Saves", beside the app (../setup/saves.c).
#
# Usage: native/sbk1/package_app.sh [--rom FILE] [--icon FILE] [--no-build]
#   --rom FILE   the ROM to build from (default: $SBK_ROM, else references/Snowboard Kids
#                (USA).z64)
#   --icon FILE  the app's icon, .icns or .png (default: $SBK_ICON, else icon/icon_mac.png)
#   --no-build   package what link.sh built last
#   VERSION=1.0  the version the app says it is
#   env: RELEASE=1  a release: none of the data in it. The player's ROM is asked for on the first launch
#                (../setup), and it is made in build/native/sbk1/release-... (link.sh, ROMDATA=ask)
set -e
cd "$(dirname "$0")/../.."
BUILD=1
ICON=${SBK_ICON:-native/sbk1/icon/icon_mac.png}
while [ $# -gt 0 ]; do
    case $1 in
        --rom) SBK_ROM=${2:?package_app: --rom names no file}; export SBK_ROM; shift 2 ;;
        --icon) ICON=${2:?package_app: --icon names no file}; shift 2 ;;
        --no-build) BUILD=0; shift ;;
        *) echo "package_app: unknown argument $1" >&2; exit 2 ;;
    esac
done
[ -f "$ICON" ] || { echo "package_app: no icon at $ICON" >&2; exit 1; }

OUT=build/native/sbk1/macos-metal
ROMDATA=embed
if [ -n "$RELEASE" ]; then ROMDATA=ask OUT=build/native/sbk1/release-${OUT##*/}; fi
APP="$OUT/Snowboard Kids.app"
if [ $BUILD = 1 ]; then
    OUT=$OUT HOST=macos RENDER=metal ROMDATA=$ROMDATA GFLAG=-g0 native/sbk1/link.sh
fi
[ -x $OUT/snowboardkids ] || { echo "package_app: no build at $OUT/snowboardkids" >&2; exit 1; }

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp $OUT/snowboardkids "$APP/Contents/MacOS/snowboardkids"
# a game built with ROMDATA=file has its data beside it, not inside
native/sbk1/tools/package_clean.sh strip "$APP/Contents/MacOS/snowboardkids"     # (signed below)
if [ $ROMDATA != ask ] && ! nm "$OUT/snowboardkids" 2>/dev/null | grep -q ' _sbk_pack_blob$'; then
    cp $OUT/sbkdata.bin "$APP/Contents/Resources/sbkdata.bin"
fi
case "$ICON" in
    *.icns) cp "$ICON" "$APP/Contents/Resources/icon.icns" ;;
    *) SET=$OUT/icon.iconset
       rm -rf "$SET"
       mkdir -p "$SET"
       for n in 16 32 128 256 512; do
           sips -z $n $n "$ICON" --out "$SET/icon_${n}x$n.png" >/dev/null
           sips -z $((2 * n)) $((2 * n)) "$ICON" --out "$SET/icon_${n}x$n@2x.png" >/dev/null
       done
       iconutil -c icns "$SET" -o "$APP/Contents/Resources/icon.icns"
       rm -rf "$SET" ;;
esac
cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>Snowboard Kids</string>
    <key>CFBundleDisplayName</key><string>Snowboard Kids</string>
    <key>CFBundleIdentifier</key><string>com.strutb.snowboardkids</string>
    <key>CFBundleExecutable</key><string>snowboardkids</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>${VERSION:-1.0}</string>
    <key>CFBundleVersion</key><string>${VERSION:-1.0}</string>
    <key>LSApplicationCategoryType</key><string>public.app-category.racing-games</string>
    <key>LSMinimumSystemVersion</key><string>12.0</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSPrincipalClass</key><string>NSApplication</string>
    <key>GCSupportsControllerUserInteraction</key><true/>
    <key>NSLocalNetworkUsageDescription</key><string>To race with others on your local network.</string>
    <key>CFBundleIconFile</key><string>icon</string>
</dict>
</plist>
EOF
plutil -lint "$APP/Contents/Info.plist" >/dev/null
codesign --force --sign - "$APP" 2>/dev/null || { echo "package_app: the app could not be signed" >&2; exit 1; }
echo "packaged $APP"
