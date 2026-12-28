#!/bin/sh
# package_android.sh: the native game for Android 9 or later on 64-bit ARM, or on x86-64
# (link.sh, Android host, Vulkan renderer). The game's data is made from your cartridge's ROM while it builds
# and is part of the package.
#
#   build/native/sbk1/android-vulkan/Snowboard Kids.apk            (--arch x86_64: android-x86_64-vulkan/)
#
# Saves (the Controller Paks) and keys.cfg are in the app's own folder.
#
# Usage: native/sbk1/package_android.sh [--arch x86_64] [--rom FILE] [--icon FILE] [--no-build]
#                                       [--debuggable] [--install [--device SERIAL]]
#   --arch A      the processor: arm64 (default) or x86_64
#   --rom FILE    the ROM to build from (default: $SBK_ROM, else references/Snowboard Kids
#                 (USA).z64)
#   --icon FILE   the icon, .png, square (default: $SBK_ICON, else the one in android/res)
#   --no-build    package what link.sh built last
#   --debuggable  for checks: the program's options come with the intent (host_android.c)
#   --install     put it on the device adb finds, or on --device's
#   VERSION=1.0 VERSION_CODE=1   the version the app says it is
#   KEYSTORE, KEYSTORE_PASS, KEY_ALIAS   the key that signs it. Without one a key is made, once:
#                 build/native/sbk1/android.keystore (keep it: Android replaces an app only by
#                 one signed with the same key)
#
# Needs Android's SDK (ANDROID_HOME: build-tools, a platform, the NDK) and a JDK (javac, keytool).
#   env: RELEASE=1  a release: none of the data in it. The player's ROM is asked for on the first launch
#                (../setup), and it is made in build/native/sbk1/release-... (link.sh, ROMDATA=ask)
set -e
cd "$(dirname "$0")/../.."
BUILD=1 SBK_ARCH=${SBK_ARCH:-arm64} DEBUGGABLE= INSTALL= DEVICE= ICON=$SBK_ICON
while [ $# -gt 0 ]; do
    case $1 in
        --arch) SBK_ARCH=${2:?package_android: --arch names no processor}; shift 2 ;;
        --rom) SBK_ROM=${2:?package_android: --rom names no file}; export SBK_ROM; shift 2 ;;
        --icon) ICON=${2:?package_android: --icon names no file}; shift 2 ;;
        --no-build) BUILD=0; shift ;;
        --debuggable) DEBUGGABLE=1; shift ;;
        --install) INSTALL=1; shift ;;
        --device) DEVICE=${2:?package_android: --device names none}; shift 2 ;;
        *) echo "package_android: unknown argument $1" >&2; exit 2 ;;
    esac
done
[ -z "$ICON" ] || [ -f "$ICON" ] || { echo "package_android: no icon at $ICON" >&2; exit 1; }
SDK=${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}
[ -d "$SDK" ] || SDK=$HOME/Android/Sdk
BT=$(ls -d "$SDK"/build-tools/*/ 2>/dev/null | sort -V | tail -1)
PLATFORM=$(ls -d "$SDK"/platforms/android-*/ 2>/dev/null | sort -V | tail -1)
[ -x "${BT}aapt2" ] && [ -f "${PLATFORM}android.jar" ] || {
    echo "package_android: no build-tools or platform in $SDK (ANDROID_HOME)" >&2; exit 1; }

for T in javac keytool zip; do command -v $T >/dev/null || { echo "package_android: no $T" >&2; exit 1; }; done

S=native/sbk1
case $SBK_ARCH in
    arm64) OUT=build/native/sbk1/android-vulkan ABI=arm64-v8a ;;
    x86_64) OUT=build/native/sbk1/android-x86_64-vulkan ABI=x86_64 ;;
    *) echo "package_android: --arch is arm64 or x86_64 (got $SBK_ARCH)" >&2; exit 2 ;;
esac
export SBK_ARCH
ROMDATA=embed
if [ -n "$RELEASE" ]; then ROMDATA=ask OUT=build/native/sbk1/release-${OUT##*/}; fi
APK="$OUT/Snowboard Kids.apk"
if [ $BUILD = 1 ]; then
    OUT=$OUT HOST=android RENDER=vulkan ROMDATA=$ROMDATA GFLAG=-g0 $S/link.sh
fi
[ -f $OUT/libsnowboardkids.so ] || { echo "package_android: no build at $OUT/libsnowboardkids.so" >&2; exit 1; }

W=$OUT/apk
rm -rf $W "$APK"
mkdir -p $W/lib/$ABI $W/res
cp $OUT/libsnowboardkids.so $W/lib/$ABI/
NDKBIN=$(dirname "$($S/tools/androidcc.sh -print-prog-name=clang)")
[ -x "$NDKBIN/llvm-strip" ] || NDKBIN=$(ls -d "$SDK"/ndk/*/toolchains/llvm/prebuilt/*/bin | sort -V | tail -1)
$S/tools/package_clean.sh "$NDKBIN/llvm-strip" $W/lib/$ABI/libsnowboardkids.so

# Bluetooth's part (Near.java), and a release's first launch
SETUP=
[ $ROMDATA != ask ] || SETUP=native/setup/android/java
mkdir -p $W/classes
javac -nowarn -Xlint:-options --release 17 -g:lines,source -classpath "${PLATFORM}android.jar" -d $W/classes \
    $(find $S/android/java $SETUP -name '*.java') 2> $W/javac.log || { cat $W/javac.log >&2; exit 1; }
find $W/classes -name '*.class' > $W/classes.txt
"${BT}d8" --release --min-api 28 --lib "${PLATFORM}android.jar" --output $W @$W/classes.txt

cp -R $S/android/res/. $W/res/
cp $S/android/AndroidManifest.xml $W/AndroidManifest.xml
if [ $ROMDATA = ask ]; then
    cp -R native/setup/android/res/. $W/res/
    python3 native/setup/android/manifest.py $S/android/AndroidManifest.xml $W/AndroidManifest.xml snowboardkids android.app.NativeActivity
fi
if [ -n "$ICON" ]; then             # in place of the one in android/res
    rm -r $W/res/mipmap-anydpi-v26 $W/res/drawable-nodpi
    mkdir -p $W/res/mipmap-xxxhdpi
    sips -s format png -z 192 192 "$ICON" --out $W/res/mipmap-xxxhdpi/icon.png >/dev/null 2>&1 || cp "$ICON" $W/res/mipmap-xxxhdpi/icon.png
fi
"${BT}aapt2" compile --dir $W/res -o $W/res.zip
"${BT}aapt2" link -o $W/base.apk -I "${PLATFORM}android.jar" --manifest $W/AndroidManifest.xml \
    --min-sdk-version 28 --target-sdk-version 35 --version-name "${VERSION:-1.0}" --version-code "${VERSION_CODE:-1}" \
    ${DEBUGGABLE:+--debug-mode} $W/res.zip
(cd $W && zip -q base.apk classes.dex && zip -q -0 base.apk lib/$ABI/libsnowboardkids.so)
"${BT}zipalign" -f -P 16 4 $W/base.apk $W/aligned.apk
if [ -z "$KEYSTORE" ]; then
    KEYSTORE=build/native/sbk1/android.keystore KEYSTORE_PASS=android KEY_ALIAS=game
    [ -f $KEYSTORE ] || keytool -genkeypair -keystore $KEYSTORE -storepass $KEYSTORE_PASS -keypass $KEYSTORE_PASS -alias $KEY_ALIAS \
        -keyalg RSA -keysize 2048 -validity 20000 -dname "CN=Snowboard Kids" >/dev/null 2>&1
fi
KEYSTORE_PASS=${KEYSTORE_PASS:?package_android: KEYSTORE_PASS is not set}; export KEYSTORE_PASS
"${BT}apksigner" sign --ks "$KEYSTORE" --ks-pass env:KEYSTORE_PASS ${KEY_ALIAS:+--ks-key-alias "$KEY_ALIAS"} --out "$APK" $W/aligned.apk
rm -f "$APK.idsig"
"${BT}apksigner" verify "$APK"
rm -rf $W
echo "packaged $APK"
[ -n "$INSTALL" ] || exit 0
"$SDK/platform-tools/adb" ${DEVICE:+-s "$DEVICE"} install -r "$APK"
