#!/bin/sh
# androidcc.sh: the Android NDK's clang aimed at 64-bit ARM (arm64-v8a), Android 8.0 (API 26) and
# later: the first with AAudio and with icons of two layers, and every 64-bit phone that has Vulkan
# got it or can have it. link.sh uses it for HOST=android.
#   env: SBK_ARCH          arm64 (default) | x86_64 (tablets, Chromebooks and emulators with such a processor)
#        ANDROID_NDK_HOME  the NDK (default: the newest in the SDK's ndk folder)
#        ANDROID_HOME      the SDK (default: Android Studio's place for it on this system)
SDK=${ANDROID_HOME:-$HOME/Library/Android/sdk}
[ -d "$SDK" ] || SDK=$HOME/Android/Sdk
NDK=${ANDROID_NDK_HOME:-$(ls -d "$SDK"/ndk/* 2>/dev/null | sort -V | tail -1)}
set -- "$NDK"/toolchains/llvm/prebuilt/*/bin/clang "$@"
[ -x "$1" ] || { echo "androidcc.sh: no NDK (set ANDROID_NDK_HOME, or install one in $SDK/ndk)" >&2; exit 1; }
CLANG=$1
shift
case ${SBK_ARCH:-arm64} in
    arm64) CPU=aarch64 ;;
    x86_64) CPU=x86_64 ;;
    *) echo "androidcc.sh: SBK_ARCH is arm64 or x86_64 (got $SBK_ARCH)" >&2; exit 2 ;;
esac
# (one shared library is made of it all, and shows only what it says it does)
exec "$CLANG" --target=$CPU-linux-android26 -fPIC -fvisibility=hidden "$@"
