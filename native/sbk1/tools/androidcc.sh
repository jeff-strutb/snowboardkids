#!/bin/sh
# androidcc.sh: the Android NDK's clang aimed at 64-bit ARM, or with SBK_ARCH=x86_64 at x86-64,
# Android 9 (API 28) and later.
# link.sh uses it for HOST=android. ANDROID_NDK_HOME, else the newest NDK in ANDROID_HOME
# (default: where Android's own tools put it).
NDK=$ANDROID_NDK_HOME
if [ -z "$NDK" ]; then
    SDK=${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}
    [ -d "$SDK" ] || SDK=$HOME/Android/Sdk
    NDK=$(ls -d "$SDK"/ndk/*/ 2>/dev/null | sort -V | tail -1)
fi
BIN=$(ls -d "${NDK%/}"/toolchains/llvm/prebuilt/*/bin 2>/dev/null | head -1)
[ -x "$BIN/clang" ] || { echo "androidcc.sh: no Android NDK (set ANDROID_NDK_HOME)" >&2; exit 1; }
case ${SBK_ARCH:-arm64} in
    arm64) CPU=aarch64 ;;
    x86_64) CPU=x86_64 ;;
    *) echo "androidcc.sh: SBK_ARCH is arm64 or x86_64 (got $SBK_ARCH)" >&2; exit 2 ;;
esac
# (-fno-math-errno as wincc.sh; every function but the activity's entry stays inside)
exec "$BIN/clang" --target=$CPU-linux-android28 -fPIC -fvisibility=hidden -fno-math-errno "$@"
