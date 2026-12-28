#!/bin/sh
# package_ios.sh: build "Snowboard Kids 2.app" for iPhones and iPads, and for their
# simulator: the native game (link.sh, iOS host, Metal renderer). The game's data is made
# from your cartridge's ROM while it builds and is part of the program.
#
#   build/native/sbk2/ios-simulator/Snowboard Kids 2.app    for the simulator
#       xcrun simctl install booted "build/native/sbk2/ios-simulator/Snowboard Kids 2.app"
#   build/native/sbk2/ios-metal/Snowboard Kids 2.app        for a device
#   build/native/sbk2/ios-metal/Snowboard Kids 2.ipa        the same, as tools that install one take it
#
# A device runs only what is signed for it. Without --identity the app and the .ipa are not
# signed at all: that is left to the tool that installs them, or to a second run with both.
#
# Saves (the Controller Paks) and keys.cfg are in the app's own folder, Library/Application
# Support/Snowboard Kids 2. They stay when a newer build with the same bundle identifier is
# installed over it, and go when the app is deleted.
#
# Usage: native/sbk2/package_ios.sh [--rom FILE] [--icon FILE] [--sim | --device]
#                                   [--identity NAME --profile FILE] [--no-build]
#   --rom FILE       the ROM to build from (default: $SBK_ROM, else references/Snowboard Kids 2
#                    (USA).z64)
#   --icon FILE      the app's icon, .png or .icns, square (default: $SBK_ICON, else
#                    icon/icon.png)
#   --sim, --device  one of the two only
#   --identity NAME  sign the app for a device with this identity of your keychain, as
#                    `security find-identity -p codesigning` lists it
#   --profile FILE   and put this provisioning profile into it; what the app may do is taken
#                    from there
#   --no-build       package what link.sh built last
#   VERSION=1.0      the version the app says it is
#   BUNDLE_ID=...    its bundle identifier (default com.strutb.snowboardkids2), for a profile
#                    that is for another
#   env: RELEASE=1  a release: none of the data in it. The player's ROM is asked for on the first launch
#                (../setup), and it is made in build/native/sbk2/release-... (link.sh, ROMDATA=ask)
set -e
cd "$(dirname "$0")/../.."
BUILD=1
KINDS="sim device"
ICON=${SBK_ICON:-native/sbk2/icon/icon.png}
IDENTITY=
PROFILE=
while [ $# -gt 0 ]; do
    case $1 in
        --rom) SBK_ROM=${2:?package_ios: --rom names no file}; export SBK_ROM; shift 2 ;;
        --icon) ICON=${2:?package_ios: --icon names no file}; shift 2 ;;
        --identity) IDENTITY=${2:?package_ios: --identity names none}; shift 2 ;;
        --profile) PROFILE=${2:?package_ios: --profile names no file}; shift 2 ;;
        --sim) KINDS=sim; shift ;;
        --device) KINDS=device; shift ;;
        --no-build) BUILD=0; shift ;;
        *) echo "package_ios: unknown argument $1" >&2; exit 2 ;;
    esac
done
[ -f "$ICON" ] || { echo "package_ios: no icon at $ICON" >&2; exit 1; }
[ -z "$PROFILE" ] || [ -f "$PROFILE" ] || { echo "package_ios: no profile at $PROFILE" >&2; exit 1; }
if [ -n "$IDENTITY$PROFILE" ] && { [ -z "$IDENTITY" ] || [ -z "$PROFILE" ]; }; then
    echo "package_ios: --identity and --profile go together" >&2
    exit 2
fi
BUNDLE_ID=${BUNDLE_ID:-com.strutb.snowboardkids2}
VERSION=${VERSION:-1.0}
NAME="Snowboard Kids 2"

# an icon of so many pixels, opaque: iOS shows no other
icon() {
    sips -s format jpeg -s formatOptions 100 -z "$1" "$1" "$ICON" --out "$OUT/icon.jpg" >/dev/null
    sips -s format png "$OUT/icon.jpg" --out "$APP/$2" >/dev/null
    rm -f "$OUT/icon.jpg"
}

# the app of one kind: its folder APP in OUT
package() {
    if [ "$1" = sim ]; then
        SDK=iphonesimulator PLATFORM=iPhoneSimulator OUT=build/native/sbk2/ios-simulator
    else
        SDK=iphoneos PLATFORM=iPhoneOS OUT=build/native/sbk2/ios-metal
    fi
    ROMDATA=embed
    if [ -n "$RELEASE" ]; then ROMDATA=ask OUT=build/native/sbk2/release-${OUT##*/}; fi
    APP="$OUT/$NAME.app"
    if [ $BUILD = 1 ]; then
        env OUT=$OUT HOST=ios RENDER=metal IOS_SDK=$SDK ROMDATA=$ROMDATA GFLAG=-g0 native/sbk2/link.sh
    fi
    [ -x $OUT/snowboardkids2 ] || { echo "package_ios: no build at $OUT/snowboardkids2" >&2; exit 1; }
    rm -rf "$APP"
    mkdir -p "$APP"
    cp $OUT/snowboardkids2 "$APP/snowboardkids2"
    # a game built with ROMDATA=file has its data beside it, not inside
    if [ $ROMDATA != ask ] && ! nm "$APP/snowboardkids2" 2>/dev/null | grep -q ' _sbk_pack_blob$'; then
        cp $OUT/sbkdata.bin "$APP/sbkdata.bin"
    fi
    strip -x "$APP/snowboardkids2" 2>/dev/null          # (the names of the game's functions)
    icon 120 AppIcon60x60@2x.png
    icon 180 AppIcon60x60@3x.png
    icon 152 AppIcon76x76@2x~ipad.png
    icon 167 AppIcon83.5x83.5@2x~ipad.png
    ICONKEYS="<key>CFBundleIcons</key><dict><key>CFBundlePrimaryIcon</key><dict><key>CFBundleIconFiles</key>
        <array><string>AppIcon60x60</string></array></dict></dict>
    <key>CFBundleIcons~ipad</key><dict><key>CFBundlePrimaryIcon</key><dict><key>CFBundleIconFiles</key>
        <array><string>AppIcon60x60</string><string>AppIcon76x76</string><string>AppIcon83.5x83.5</string></array></dict></dict>"
    # UILaunchScreen without anything in it is the system's plain background, black as the
    # app's style is dark. Without UIRequiresFullScreen an iPad with iPadOS 26 or later gives
    # the game a window of any shape when the player wants one.
    cat > "$APP/Info.plist" <<XML
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>$NAME</string>
    <key>CFBundleDisplayName</key><string>SBK 2</string>
    <key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
    <key>CFBundleExecutable</key><string>snowboardkids2</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
    <key>CFBundleDevelopmentRegion</key><string>en</string>
    <key>CFBundleShortVersionString</key><string>$VERSION</string>
    <key>CFBundleVersion</key><string>$VERSION</string>
    <key>CFBundleSupportedPlatforms</key><array><string>$PLATFORM</string></array>
    <key>DTPlatformName</key><string>$SDK</string>
    <key>DTSDKName</key><string>$SDK$(xcrun --sdk $SDK --show-sdk-version)</string>
    <key>MinimumOSVersion</key><string>16.0</string>
    <key>LSRequiresIPhoneOS</key><true/>
    <key>LSApplicationCategoryType</key><string>public.app-category.racing-games</string>
    <key>LSSupportsGameMode</key><true/>
    <key>NSLocalNetworkUsageDescription</key><string>To find and play with other players on your network.</string>
    <key>NSBonjourServices</key><array><string>_snowkids2._udp</string></array>
    <key>NSBluetoothAlwaysUsageDescription</key><string>To find and play with other players close by without a network.</string>
    <key>UIDeviceFamily</key><array><integer>1</integer><integer>2</integer></array>
    <key>UIRequiredDeviceCapabilities</key><array><string>arm64</string><string>metal</string></array>
    <key>UIApplicationSceneManifest</key><dict><key>UIApplicationSupportsMultipleScenes</key><false/></dict>
    <key>UIApplicationSupportsIndirectInputEvents</key><true/>
    <key>UILaunchScreen</key><dict/>
    <key>UIUserInterfaceStyle</key><string>Dark</string>
    <key>UIStatusBarHidden</key><true/>
    <key>UISupportedInterfaceOrientations</key>
    <array>
        <string>UIInterfaceOrientationLandscapeRight</string>
        <string>UIInterfaceOrientationLandscapeLeft</string>
        <string>UIInterfaceOrientationPortrait</string>
        <string>UIInterfaceOrientationPortraitUpsideDown</string>
    </array>
    <key>CADisableMinimumFrameDurationOnPhone</key><true/>
    <key>GCSupportsControllerUserInteraction</key><true/>
    <key>GCSupportedGameControllers</key>
    <array><dict><key>ProfileName</key><string>ExtendedGamepad</string></dict></array>
    $ICONKEYS
</dict>
</plist>
XML
    plutil -lint "$APP/Info.plist" >/dev/null
    plutil -convert binary1 "$APP/Info.plist"
}

for K in $KINDS; do
    package $K
    if [ $K = sim ]; then                               # (the simulator asks for a signature, of nobody)
        codesign --force --sign - "$APP" 2>/dev/null || { echo "package_ios: the app could not be signed" >&2; exit 1; }
        echo "packaged $APP"
        continue
    fi
    if [ -n "$IDENTITY" ]; then
        cp "$PROFILE" "$APP/embedded.mobileprovision"
        # what the profile allows, for this app: one for any app has a star for its name
        security cms -D -i "$PROFILE" -o "$OUT/profile.plist"
        plutil -extract Entitlements xml1 -o "$OUT/entitlements.plist" "$OUT/profile.plist"
        ID=$(plutil -extract application-identifier raw -o - "$OUT/entitlements.plist")
        TEAM=${ID%%.*}
        case "$TEAM.$BUNDLE_ID" in
            $ID) ;;
            *) echo "package_ios: the profile is for ${ID#*.}, not for $BUNDLE_ID (BUNDLE_ID)" >&2; exit 1 ;;
        esac
        plutil -replace application-identifier -string "$TEAM.$BUNDLE_ID" "$OUT/entitlements.plist"
        codesign --force --sign "$IDENTITY" --timestamp=none --generate-entitlement-der \
            --entitlements "$OUT/entitlements.plist" "$APP"
        rm -f "$OUT/profile.plist" "$OUT/entitlements.plist"
        SIGNED="signed by $IDENTITY"
    else
        SIGNED="not signed"
    fi
    rm -rf "$OUT/Payload" "$OUT/$NAME.ipa"
    mkdir "$OUT/Payload"
    cp -R "$APP" "$OUT/Payload/"
    (cd "$OUT" && zip -qryX "$NAME.ipa" Payload)
    rm -rf "$OUT/Payload"
    echo "packaged $APP and $OUT/$NAME.ipa ($SIGNED)"
done
