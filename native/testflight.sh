#!/bin/sh
# testflight.sh: put the iPhone and iPad app of either game on TestFlight, for internal
# testing alone: the builds are marked so that App Store Connect takes them neither for
# external testers nor for the App Store.
#
#   build/native/sbk1/testflight/SnowboardKids.xcarchive      what is uploaded
#   build/native/sbk2/testflight/SnowboardKids2.xcarchive
#
# Usage: native/testflight.sh sbk1|sbk2 [--team ID] [--rom FILE] [--no-build] [--upload]
#   --team ID     the Apple developer team (default: $SBK_TEAM)
#   --rom FILE    the ROM to build from (default: as the game's package_ios.sh)
#   --no-build    archive the app that package_ios.sh made last
#   --upload      send the archive to App Store Connect. Without it nothing leaves this Mac
#   VERSION=1.0   the version the app says it is
#   BUILD=...     its build number (default: the time, in UTC). Each upload of a version needs
#                 a higher one than the last
#   BUNDLE_ID=... its identifier (default com.strutb.sbk1, com.strutb.sbk2)
#
# Before the first upload App Store Connect must have an app with that identifier (Apps, New
# App). Xcode has to be signed in to the team (Settings, Accounts).
#
# The app is the one package_ios.sh makes: its Info.plist and its code (libsnowboardkids*.a,
# link.sh). Here an Xcode project is made around them (testflight.yml), for App Store Connect
# takes only what Xcode has built: the icon in an asset catalog and the marks of the SDK.
#
# Needs Xcode and xcodegen.
set -e
cd "$(dirname "$0")/.."
GAME=${1:-}
case $GAME in
    sbk1) N=SnowboardKids TITLE="Snowboard Kids" ID=com.strutb.sbk1
          APP="build/native/sbk1/ios-metal/app/$TITLE.app" LIB=build/native/sbk1/ios-metal/libsnowboardkids.a ;;
    sbk2) N=SnowboardKids2 TITLE="Snowboard Kids 2" ID=com.strutb.sbk2
          APP="build/native/sbk2/ios-metal/$TITLE.app" LIB=build/native/sbk2/ios-metal/libsnowboardkids2.a ;;
    *) echo "usage: native/testflight.sh sbk1|sbk2 [--team ID] [--rom FILE] [--no-build] [--upload]" >&2; exit 2 ;;
esac
shift
MAKE=1 UPLOAD=
while [ $# -gt 0 ]; do
    case $1 in
        --team) SBK_TEAM=${2:?testflight: --team names none}; shift 2 ;;
        --rom) SBK_ROM=${2:?testflight: --rom names no file}; export SBK_ROM; shift 2 ;;
        --no-build) MAKE=0; shift ;;
        --upload) UPLOAD=1; shift ;;
        *) echo "testflight: unknown argument $1" >&2; exit 2 ;;
    esac
done
[ -n "$SBK_TEAM" ] || { echo "testflight: name the team (--team ID)" >&2; exit 2; }
command -v xcodegen >/dev/null || { echo "testflight: no xcodegen (brew install xcodegen)" >&2; exit 1; }
VERSION=${VERSION:-1.0} BUILD=${BUILD:-$(date -u +%Y%m%d%H%M)} BUNDLE_ID=${BUNDLE_ID:-$ID}
export VERSION BUNDLE_ID

if [ $MAKE = 1 ]; then
    case $GAME in
        sbk1) native/sbk1/package_ios.sh --unsigned ;;
        sbk2) native/sbk2/package_ios.sh --device ;;
    esac
fi
[ -d "$APP" ] && [ -f "$LIB" ] || { echo "testflight: no app at $APP, or no $LIB beside it" >&2; exit 1; }

T=build/native/$GAME/testflight
rm -rf "$T"
mkdir -p "$T"

# ---- the Info.plist: package_ios.sh's, without what Xcode writes itself
P=$T/Info.plist
cp "$APP/Info.plist" "$P"
plutil -convert xml1 "$P"
MINOS=$(plutil -extract MinimumOSVersion raw -o - "$P")
EXE=$(plutil -extract CFBundleExecutable raw -o - "$P")
for K in BuildMachineOSBuild CFBundleIcons CFBundleIcons~ipad CFBundleSupportedPlatforms DTCompiler \
         DTPlatformBuild DTPlatformName DTPlatformVersion DTSDKBuild DTSDKName DTXcode DTXcodeBuild \
         MinimumOSVersion UIDeviceFamily; do
    plutil -remove "$K" "$P" >/dev/null 2>&1 || true
done
plutil -replace CFBundleIdentifier -string "$BUNDLE_ID" "$P"
plutil -replace CFBundleShortVersionString -string "$VERSION" "$P"
plutil -replace CFBundleVersion -string "$BUILD" "$P"
plutil -replace ITSAppUsesNonExemptEncryption -bool NO "$P"     # (it encrypts nothing)

# ---- the privacy manifest: nothing is collected. stat() is asked whether a folder of the
# app's own is there (packos.c), which Apple wants declared
cat > "$T/PrivacyInfo.xcprivacy" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>NSPrivacyTracking</key><false/>
    <key>NSPrivacyTrackingDomains</key><array/>
    <key>NSPrivacyCollectedDataTypes</key><array/>
    <key>NSPrivacyAccessedAPITypes</key>
    <array>
        <dict>
            <key>NSPrivacyAccessedAPIType</key><string>NSPrivacyAccessedAPICategoryFileTimestamp</string>
            <key>NSPrivacyAccessedAPITypeReasons</key><array><string>C617.1</string></array>
        </dict>
    </array>
</dict>
</plist>
XML

# ---- the icon: 1024 points, without transparency
IC=$T/Assets.xcassets/AppIcon.appiconset
mkdir -p "$IC"
sips -s format jpeg -s formatOptions best -z 1024 1024 "${SBK_ICON:-native/$GAME/icon/icon.png}" --out "$T/icon.jpg" >/dev/null
sips -s format png "$T/icon.jpg" --out "$IC/icon.png" >/dev/null
rm "$T/icon.jpg"
echo '{ "info" : { "author" : "xcode", "version" : 1 } }' > "$T/Assets.xcassets/Contents.json"
cat > "$IC/Contents.json" <<'JSON'
{ "images" : [ { "filename" : "icon.png", "idiom" : "universal", "platform" : "ios", "size" : "1024x1024" } ],
  "info" : { "author" : "xcode", "version" : 1 } }
JSON

# ---- the project. Xcode links only where it has compiled something: the first game's app has
# its main.m, the second's main is in the library
if [ $GAME = sbk1 ]; then cp native/sbk1/ios/main.m "$T/main.m"
else echo '/* main is in libsnowboardkids2.a */' > "$T/main.m"
fi
cp "$LIB" "$T/libgame.a"
SBK_NAME=$N SBK_TITLE=$TITLE SBK_BUNDLE_ID=$BUNDLE_ID SBK_MINOS=$MINOS SBK_EXE=$EXE
export SBK_EXE SBK_NAME SBK_TITLE SBK_BUNDLE_ID SBK_MINOS SBK_TEAM
xcodegen generate --quiet --spec native/testflight.yml --project "$T" --project-root "$T"

# ---- the archive
ARCHIVE=$T/$N.xcarchive
xcodebuild -project "$T/$N.xcodeproj" -scheme "$N" -configuration Release -destination generic/platform=iOS \
    -derivedDataPath "$T/derived" -archivePath "$ARCHIVE" ARCHS=arm64 -quiet archive
rm -rf "$ARCHIVE"/dSYMs/*.dSYM/Contents/Resources/Relocations   # (dsymutil's own notes, with this machine's paths)
BIN="$ARCHIVE/Products/Applications/$TITLE.app/$EXE"
[ -f "$BIN" ] || { echo "testflight: no program at $BIN" >&2; exit 1; }
if strings -a "$BIN" | grep -F -e "$HOME" -e "/$(id -un)/" >&2; then
    echo "testflight: the app still names this machine's folders" >&2; exit 1
fi
cat > "$T/export.plist" <<XML
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key><string>app-store-connect</string>
    <key>destination</key><string>upload</string>
    <key>teamID</key><string>$SBK_TEAM</string>
    <key>signingStyle</key><string>automatic</string>
    <key>testFlightInternalTestingOnly</key><true/>
    <key>manageAppVersionAndBuildNumber</key><false/>
    <key>uploadSymbols</key><true/>
</dict>
</plist>
XML
echo "archived $ARCHIVE ($BUNDLE_ID $VERSION, build $BUILD)"
[ -n "$UPLOAD" ] || exit 0

# ---- to App Store Connect. Xcode makes the identifier and the store profile in the team's
# account where they are missing
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportPath "$T/export" -exportOptionsPlist "$T/export.plist" \
    -allowProvisioningUpdates
echo "uploaded $TITLE $VERSION, build $BUILD: it is under TestFlight once Apple has processed it"
