#!/bin/sh
# linux_sdl.sh: SDL 3 for the Linux build (link.sh) with its Wayland driver in it, static, every
# library of the system loaded when it runs. Boss Rally's toolchain folder has SDL 3 already, but
# where that was built without wayland-scanner on the machine (a Mac) it speaks X11 alone, and a
# session without Xwayland has no window for it. Here tools/wayland_scanner.py does that tool's
# part. The source and the system's headers are the toolchain folder's.
#
#   native/sbk2/tools/linux_sdl.sh      build/native/sbk2/linux-sdl3/{include,lib}, once
#   env: SBK_TOOLCHAINS as link.sh, JOBS (default 4)
set -e
cd "$(dirname "$0")/../../.."
ROOT=$(pwd)
TL=${SBK_TOOLCHAINS:-$(cd .. && pwd)/brally/tools/toolchains}/linux
OUT=$ROOT/build/native/sbk2/linux-sdl3
[ ! -f "$OUT/lib/libSDL3.a" ] || exit 0
[ -f "$TL/sdl3-src/CMakeLists.txt" ] || { echo "linux_sdl: no source of SDL 3 at $TL/sdl3-src" >&2; exit 1; }
for t in cmake ninja x86_64-w64-mingw32-ar; do
  command -v $t >/dev/null || { echo "linux_sdl: no $t (brew install cmake ninja mingw-w64)" >&2; exit 1; }
done
W=$ROOT/build/native/sbk2/linux-sdl3-build
rm -rf "$W" && mkdir -p "$W"
cat > "$W/toolchain.cmake" <<EOF
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR x86_64)
set(CMAKE_SYSROOT $TL/sysroot)
set(CMAKE_C_COMPILER $ROOT/native/sbk2/tools/linuxcc.sh)
set(CMAKE_CXX_COMPILER $ROOT/native/sbk2/tools/linuxcc.sh)
# (the Mac's own ar indexes Mach-O only; mingw-w64's binutils read ELF too)
set(CMAKE_AR $(command -v x86_64-w64-mingw32-ar))
set(CMAKE_RANLIB $(command -v x86_64-w64-mingw32-ranlib))
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
set(ENV{PKG_CONFIG_SYSROOT_DIR} $TL/sysroot)
set(ENV{PKG_CONFIG_LIBDIR} $TL/sysroot/usr/lib/x86_64-linux-gnu/pkgconfig:$TL/sysroot/usr/share/pkgconfig)
EOF
export SBK_TOOLCHAINS="${TL%/linux}"
cmake -S "$TL/sdl3-src" -B "$W" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$W/toolchain.cmake" \
  -DWAYLAND_SCANNER="$ROOT/native/sbk2/tools/wayland_scanner.py" \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$OUT" -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
  -DSDL_SHARED=OFF -DSDL_STATIC=ON -DSDL_TEST_LIBRARY=OFF -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF \
  -DSDL_DEPS_SHARED=ON -DSDL_WAYLAND_LIBDECOR=ON -DSDL_X11=ON -DSDL_WAYLAND=ON -DSDL_KMSDRM=OFF \
  -DSDL_ALSA=ON -DSDL_PULSEAUDIO=ON -DSDL_PIPEWIRE=ON -DSDL_JACK=OFF -DSDL_SNDIO=OFF \
  -DSDL_VULKAN=ON -DSDL_OPENGL=ON -DSDL_OPENGLES=ON -DSDL_HIDAPI=ON -DSDL_HIDAPI_LIBUSB=OFF \
  -DSDL_LIBUDEV=ON -DSDL_DBUS=ON -DSDL_IBUS=OFF -DSDL_RPATH=OFF > "$W/cmake.log"
grep -Eq 'SDL_WAYLAND  .*: ON' "$W/cmake.log" || { echo "linux_sdl: no Wayland driver: $W/cmake.log" >&2; exit 1; }
ninja -C "$W" -j "${JOBS:-4}" > "$W/build.log" || { tail -20 "$W/build.log" >&2; exit 1; }
cmake --install "$W" > /dev/null
rm -rf "$W"
echo "linux_sdl: $OUT (X11 and Wayland)"
