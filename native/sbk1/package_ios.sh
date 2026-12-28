#!/bin/sh
# package_ios.sh: the native game for the iPhone and iPad (link.sh, iOS host, Metal
# renderer), iOS 15 or later. The game's data is made from your cartridge's ROM while it
# builds and is part of the app.
#
#   build/native/sbk1/ios-metal/app/Snowboard Kids.app         signed with your team
#   build/native/sbk1/ios-sim-metal/app/Snowboard Kids.app     (--sim) for the Simulator
#
# Saves (the Controller Paks) and keys.cfg are in the app's own folder.
#
# Usage: native/sbk1/package_ios.sh [--rom FILE] [--icon FILE] [--no-build]
#                                   [--sim | --unsigned | --team ID [--install [--device ID]]]
#   --rom FILE    the ROM to build from (default: $SBK_ROM, else references/Snowboard Kids
#                 (USA).z64)
#   --icon FILE   the icon, .png, square (default: $SBK_ICON, else icon/icon.png)
#   --no-build    package what link.sh built last
#   --sim         for the Simulator
#   --unsigned    for a device, but not signed: to be signed by other means
#   --team ID     the Apple developer team that signs it (default: $SBK_TEAM). Xcode makes
#                 what it needs for that in the team's account
#   --install     put it on the device: --device's name or identifier, else the first iPhone
#                 or iPad that is paired
#   VERSION=1.0   the version the app says it is
#   BUNDLE_ID=... its identifier (default com.strutb.snowboardkids)
#
# Needs Xcode and xcodegen.
#   env: RELEASE=1  a release: none of the data in it. The player's ROM is asked for on the first launch
#                (../setup), and it is made in build/native/sbk1/release-... (link.sh, ROMDATA=ask)
set -e
cd "$(dirname "$0")/../.."
BUILD=1 SIM= UNSIGNED= INSTALL= DEVICE= ICON=${SBK_ICON:-native/sbk1/icon/icon.png}
while [ $# -gt 0 ]; do
    case $1 in
        --rom) SBK_ROM=${2:?package_ios: --rom names no file}; export SBK_ROM; shift 2 ;;
        --icon) ICON=${2:?package_ios: --icon names no file}; shift 2 ;;
        --no-build) BUILD=0; shift ;;
        --sim) SIM=1; shift ;;
        --unsigned) UNSIGNED=1; shift ;;
        --team) SBK_TEAM=${2:?package_ios: --team names none}; shift 2 ;;
        --install) INSTALL=1; shift ;;
        --device) DEVICE=${2:?package_ios: --device names none}; shift 2 ;;
        *) echo "package_ios: unknown argument $1" >&2; exit 2 ;;
    esac
done
[ -f "$ICON" ] || { echo "package_ios: no icon at $ICON" >&2; exit 1; }
command -v xcodegen >/dev/null || { echo "package_ios: no xcodegen (brew install xcodegen)" >&2; exit 1; }
if [ -z "$SIM$UNSIGNED$SBK_TEAM" ]; then
    echo "package_ios: name the team that signs the app (--team ID), or --unsigned, or --sim" >&2; exit 2
fi
if [ -n "$INSTALL" ] && [ -n "$SIM$UNSIGNED" ]; then
    echo "package_ios: only an app signed for a device is installed" >&2; exit 2
fi

OUT=build/native/sbk1/ios-metal SDK=iphoneos DEST=generic/platform=iOS
unset IOS_SIM
if [ -n "$SIM" ]; then
    OUT=build/native/sbk1/ios-sim-metal SDK=iphonesimulator DEST="generic/platform=iOS Simulator"
    IOS_SIM=1; export IOS_SIM
fi
ROMDATA=embed
if [ -n "$RELEASE" ]; then ROMDATA=ask OUT=build/native/sbk1/release-${OUT##*/}; fi
if [ $BUILD = 1 ]; then
    OUT=$OUT HOST=ios RENDER=metal ROMDATA=$ROMDATA GFLAG=-g0 native/sbk1/link.sh
fi
[ -f $OUT/libsnowboardkids.a ] || { echo "package_ios: no build at $OUT/libsnowboardkids.a" >&2; exit 1; }

# ---- the icon: one picture of 1024 points without transparency; Xcode makes the rest
rm -rf $OUT/Assets.xcassets
SBK_ICON_NAME=AppIcon
IC=$OUT/Assets.xcassets/AppIcon.appiconset
mkdir -p $IC
sips -s format jpeg -s formatOptions best -z 1024 1024 "$ICON" --out $IC/icon.jpg >/dev/null
sips -s format png $IC/icon.jpg --out $IC/icon.png >/dev/null
rm $IC/icon.jpg
echo '{ "info" : { "author" : "xcode", "version" : 1 } }' > $OUT/Assets.xcassets/Contents.json
cat > $IC/Contents.json <<EOF
{ "images" : [ { "filename" : "icon.png", "idiom" : "universal", "platform" : "ios", "size" : "1024x1024" } ],
  "info" : { "author" : "xcode", "version" : 1 } }
EOF

# ---- the app
SBK_ROOT=$(pwd) SBK_VERSION=${VERSION:-1.0} SBK_BUNDLE_ID=${BUNDLE_ID:-com.strutb.snowboardkids}
export SBK_ROOT SBK_TEAM SBK_VERSION SBK_BUNDLE_ID SBK_ICON_NAME
xcodegen generate --quiet --spec native/sbk1/ios/project.yml --project $OUT --project-root $OUT
if [ -n "$SIM" ]; then SIGN="CODE_SIGN_IDENTITY=-"
elif [ -n "$UNSIGNED" ]; then SIGN="CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="
else SIGN=-allowProvisioningUpdates
fi
xcodebuild -project $OUT/SnowboardKids.xcodeproj -scheme SnowboardKids -configuration Release -destination "$DEST" \
    -derivedDataPath $OUT/derived $SIGN ARCHS=arm64 ONLY_ACTIVE_ARCH=NO -quiet build
APP="$OUT/app/Snowboard Kids.app"
rm -rf $OUT/app
mkdir -p $OUT/app
cp -R "$OUT/derived/Build/Products/Release-$SDK/Snowboard Kids.app" "$APP"
if strings -a "$APP/Snowboard Kids" | grep -F -e "$HOME" -e "/$(id -un)/" >&2; then
    echo "package_ios: the app still names this machine's folders" >&2; exit 1
fi
echo "packaged $APP"
[ -n "$INSTALL" ] || exit 0
if [ -z "$DEVICE" ]; then
    DEVICE=$(xcrun devicectl list devices 2>/dev/null | awk '/iPhone|iPad/ && /available|connected/ {
        for (i = 1; i <= NF; i++) if ($i ~ /^[0-9A-F]+(-[0-9A-F]+)+$/) { print $i; exit } }')
fi
[ -n "$DEVICE" ] || { echo "package_ios: no paired iPhone or iPad was found" >&2; exit 1; }
xcrun devicectl device install app --device "$DEVICE" "$APP"
