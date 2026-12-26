#!/bin/sh
# android_sdl.sh: SDL 3 for the Android build (link.sh): static, for one processor, only the parts the
# host uses (the activity, touches, keys, game controllers, sound). The source is the toolchains'
# folder's, as for Linux; its Java side is compiled with the package (package_android.sh).
#
#   native/sbk2/tools/android_sdl.sh      build/native/sbk2/android-sdl3/{include,lib,java}, once
#                                         (SBK_ARCH=x86_64: android-x86_64-sdl3)
#   env: SBK_ARCH and SBK_TOOLCHAINS as link.sh, ANDROID_HOME and ANDROID_NDK_HOME as androidcc.sh, JOBS (default 4)
set -e
cd "$(dirname "$0")/../../.."
ROOT=$(pwd)
SRC=${SBK_TOOLCHAINS:-$(cd .. && pwd)/brally/tools/toolchains}/linux/sdl3-src
case ${SBK_ARCH:-arm64} in
  arm64) ABI=arm64-v8a; NAME=android;;
  x86_64) ABI=x86_64; NAME=android-x86_64;;
  *) echo "android_sdl: SBK_ARCH is arm64 or x86_64 (got $SBK_ARCH)" >&2; exit 2;;
esac
OUT=$ROOT/build/native/sbk2/$NAME-sdl3
[ ! -f "$OUT/lib/libSDL3.a" ] || exit 0
[ -f "$SRC/CMakeLists.txt" ] || { echo "android_sdl: no source of SDL 3 at $SRC" >&2; exit 1; }
for t in cmake ninja; do
  command -v $t >/dev/null || { echo "android_sdl: no $t (brew install cmake ninja)" >&2; exit 1; }
done
CLANG=$(native/sbk2/tools/androidcc.sh -print-prog-name=clang)
NDK=${CLANG%/toolchains/llvm/*}
[ -f "$NDK/build/cmake/android.toolchain.cmake" ] || { echo "android_sdl: no NDK at $NDK" >&2; exit 1; }
W=$ROOT/build/native/sbk2/$NAME-sdl3-build
rm -rf "$W" && mkdir -p "$W"
# (its messages name its source files: not with the folders of this machine)
cmake -S "$SRC" -B "$W" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI=$ABI -DANDROID_PLATFORM=android-26 -DANDROID_STL=c++_static \
  -DCMAKE_C_FLAGS="-ffile-prefix-map=$SRC=sdl3 -ffile-prefix-map=$W=sdl3" \
  -DCMAKE_CXX_FLAGS="-ffile-prefix-map=$SRC=sdl3 -ffile-prefix-map=$W=sdl3" \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$OUT" -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
  -DSDL_SHARED=OFF -DSDL_STATIC=ON -DSDL_TEST_LIBRARY=OFF -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF \
  -DSDL_ANDROID_JAR=OFF -DSDL_HIDAPI=OFF -DSDL_CAMERA=OFF -DSDL_GPU=OFF -DSDL_RENDER=OFF \
  -DSDL_OPENGL=OFF -DSDL_OPENGLES=OFF -DSDL_VULKAN=OFF -DSDL_SENSOR=OFF -DSDL_POWER=OFF \
  -DSDL_DIALOG=OFF -DSDL_TRAY=OFF > "$W/cmake.log"
ninja -C "$W" -j "${JOBS:-4}" > "$W/build.log" || { tail -20 "$W/build.log" >&2; exit 1; }
cmake --install "$W" > /dev/null
mkdir -p "$OUT/java"
cp -R "$SRC/android-project/app/src/main/java/org" "$OUT/java/"
cp "$SRC/LICENSE.txt" "$OUT/"
rm -rf "$W"
echo "android_sdl: $OUT ($ABI)"
