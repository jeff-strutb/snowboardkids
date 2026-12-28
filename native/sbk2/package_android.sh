#!/bin/sh
# package_android.sh: build "Snowboard Kids 2.apk" for Android phones and tablets (64-bit ARM,
# or x86-64 with --arch; Android 8.0 or later, Vulkan): the native game (link.sh, Android host, Vulkan renderer). The
# game's data is made from your cartridge's ROM while it builds and is part of the program.
#
#   build/native/sbk2/android-vulkan/Snowboard Kids 2.apk          (--arch x86_64: android-x86_64-vulkan/)
#       adb install -r "build/native/sbk2/android-vulkan/Snowboard Kids 2.apk"
#
# Android installs only what is signed, and a newer build over an older one only with the same
# key. Without --keystore a key is made once, in build/native/sbk2/android-debug.keystore, and
# used from then on: keep that file, or the saves go with the app when it is installed anew.
#
# Saves (the Controller Paks) and keys.cfg are in the app's own folder. They stay when a newer
# build is installed over it, and go when the app is removed (Android asks).
#
# Usage: native/sbk2/package_android.sh [--arch x86_64] [--rom FILE] [--icon FILE] [--keystore FILE --alias NAME]
#                                       [--debuggable] [--no-build]
#   --arch A         the processor: arm64 (default) or x86_64
#   --rom FILE       the ROM to build from (default: $SBK_ROM, else references/Snowboard Kids 2
#                    (USA).z64)
#   --icon FILE      the app's icon, .png or .icns, square (default: $SBK_ICON, else
#                    the one in platform/host/android/res)
#   --keystore FILE  sign with this key instead; its password is asked for, or is in $KEYSTORE_PASS
#   --alias NAME     which one of that file
#   --debuggable     for tests: the program's arguments and environment can be given when it is
#                    started (GameActivity.java), and adb run-as reaches its folder
#   --no-build       package what link.sh built last
#   VERSION=1.0      the version the app says it is, and VERSION_CODE=1 its number, which must not
#                    be lower than the installed one's
#   ANDROID_HOME     the SDK: build-tools and a platform, 35 or later, and its NDK. No other tool
#                    than those and a JDK is used
#   env: RELEASE=1  a release: none of the data in it. The player's ROM is asked for on the first launch
#                (../setup), and it is made in build/native/sbk2/release-... (link.sh, ROMDATA=ask)
set -e
cd "$(dirname "$0")/../.."
S=native/sbk2
A=$S/platform/host/android
BUILD=1
SBK_ARCH=${SBK_ARCH:-arm64}
ICON=$SBK_ICON
KEYSTORE=
ALIAS=
DEBUG=
while [ $# -gt 0 ]; do
    case $1 in
        --arch) SBK_ARCH=${2:?package_android: --arch names no processor}; shift 2 ;;
        --rom) SBK_ROM=${2:?package_android: --rom names no file}; export SBK_ROM; shift 2 ;;
        --icon) ICON=${2:?package_android: --icon names no file}; shift 2 ;;
        --keystore) KEYSTORE=${2:?package_android: --keystore names no file}; shift 2 ;;
        --alias) ALIAS=${2:?package_android: --alias names none}; shift 2 ;;
        --debuggable) DEBUG=--debug-mode; shift ;;
        --no-build) BUILD=0; shift ;;
        *) echo "package_android: unknown argument $1" >&2; exit 2 ;;
    esac
done
fail() { echo "package_android: $1" >&2; exit 1; }
[ -z "$ICON" ] || [ -f "$ICON" ] || fail "no icon at $ICON"
[ -z "$KEYSTORE" ] || [ -f "$KEYSTORE" ] || fail "no keystore at $KEYSTORE"
[ -z "$KEYSTORE" ] || [ -n "$ALIAS" ] || fail "--keystore needs --alias"

SDK=${ANDROID_HOME:-$HOME/Library/Android/sdk}
[ -d "$SDK" ] || SDK=$HOME/Android/Sdk
newest() { ls -d "$1"* 2>/dev/null | sort -V | tail -1; }
BT=$(newest "$SDK/build-tools/")
JAR=$(newest "$SDK/platforms/android-")/android.jar
[ -x "$BT/aapt2" ] || fail "no build-tools in $SDK (set ANDROID_HOME)"
[ -f "$JAR" ] || fail "no platform in $SDK/platforms"
for t in javac keytool zip; do command -v $t >/dev/null || fail "no $t"; done

case $SBK_ARCH in
    arm64) OUT=build/native/sbk2/android-vulkan ABI=arm64-v8a ;;
    x86_64) OUT=build/native/sbk2/android-x86_64-vulkan ABI=x86_64 ;;
    *) echo "package_android: --arch is arm64 or x86_64 (got $SBK_ARCH)" >&2; exit 2 ;;
esac
export SBK_ARCH
ROMDATA=embed
if [ -n "$RELEASE" ]; then ROMDATA=ask OUT=build/native/sbk2/release-${OUT##*/}; fi
SDL=build/native/sbk2/android-sdl3
[ $SBK_ARCH = arm64 ] || SDL=build/native/sbk2/android-$SBK_ARCH-sdl3
APK="$OUT/Snowboard Kids 2.apk"
LIB=libsnowboardkids2.so
if [ $BUILD = 1 ]; then
    OUT=$OUT HOST=android RENDER=vulkan ROMDATA=$ROMDATA GFLAG=-g0 $S/link.sh
fi
[ -f $OUT/$LIB ] || fail "no build at $OUT/$LIB"

W=$OUT/apk
rm -rf "$W" "$APK"
mkdir -p "$W/root/lib/$ABI" "$W/classes" "$W/dex" "$W/res"

# ---- the program, without the names of the game's functions
CLANG=$($S/tools/androidcc.sh -print-prog-name=clang)
"${CLANG%/*}/llvm-strip" -o "$W/root/lib/$ABI/$LIB" $OUT/$LIB

# ---- the activity: SDL's own and the game's; and a release's first launch
SETUP=
[ $ROMDATA != ask ] || SETUP=native/setup/android/java
find $SDL/java $A/java $SETUP -name '*.java' > "$W/java.txt"
javac -nowarn -Xlint:-options --release 17 -g:lines,source -classpath "$JAR" -d "$W/classes" "@$W/java.txt" 2> "$W/javac.log" ||
    { cat "$W/javac.log" >&2; exit 1; }
find "$W/classes" -name '*.class' > "$W/classes.txt"
"$BT/d8" --release --min-api 26 --lib "$JAR" --output "$W/root" "@$W/classes.txt"

# ---- the icon, the names and the manifest
cp -R $A/res/. "$W/res/"
MANIFEST=$A/AndroidManifest.xml
if [ $ROMDATA = ask ]; then
    cp -R native/setup/android/res/. "$W/res/"
    MANIFEST=$W/AndroidManifest.xml
    python3 native/setup/android/manifest.py $A/AndroidManifest.xml "$MANIFEST" snowboardkids2 com.strutb.snowboardkids2.GameActivity
fi
if [ -n "$ICON" ]; then             # the whole of it inside the part every launcher shows, 72 of 108
    rm "$W/res/drawable-nodpi/icon_front.png"
    mkdir -p "$W/res/drawable"
    if command -v sips >/dev/null; then
        sips -s format png -z 432 432 "$ICON" --out "$W/res/drawable-nodpi/icon_picture.png" >/dev/null
    else
        cp "$ICON" "$W/res/drawable-nodpi/icon_picture.png"
    fi
    cat > "$W/res/drawable/icon_front.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<inset xmlns:android="http://schemas.android.com/apk/res/android"
    android:drawable="@drawable/icon_picture" android:inset="16.6%" />
XML
fi
"$BT/aapt2" compile --dir "$W/res" -o "$W/res.zip"
"$BT/aapt2" link -o "$W/base.apk" -I "$JAR" --manifest "$MANIFEST" $DEBUG \
    --min-sdk-version 26 --target-sdk-version 36 --version-code "${VERSION_CODE:-1}" --version-name "${VERSION:-1.0}" \
    "$W/res.zip"

# ---- the package: the program in it as it is, on a page's edge, to be run from there
(cd "$W/root" && zip -q -X ../base.apk classes*.dex && zip -q -X -0 ../base.apk lib/$ABI/$LIB)
"$BT/zipalign" -P 16 4 "$W/base.apk" "$W/aligned.apk"
if [ -z "$KEYSTORE" ]; then
    KEYSTORE=build/native/sbk2/android-debug.keystore
    ALIAS=game
    KEYSTORE_PASS=snowboard            # (it guards nothing: the key is for this machine's builds)
    [ -f $KEYSTORE ] || keytool -genkeypair -keystore $KEYSTORE -storetype PKCS12 -storepass $KEYSTORE_PASS \
        -alias $ALIAS -keyalg RSA -keysize 2048 -validity 10950 -dname "CN=Snowboard Kids 2" 2>/dev/null
fi
export KEYSTORE_PASS
"$BT/apksigner" sign --ks "$KEYSTORE" --ks-key-alias "$ALIAS" ${KEYSTORE_PASS:+--ks-pass env:KEYSTORE_PASS} \
    --v1-signing-enabled false --v4-signing-enabled false --out "$APK" "$W/aligned.apk"
"$BT/apksigner" verify "$APK"
rm -rf "$W"
echo "packaged $APK"
