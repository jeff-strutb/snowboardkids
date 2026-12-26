#!/bin/sh
# linux_sdl.sh: SDL 3 for the Linux build (link.sh) with its Wayland driver in it, static, every
# library of the system loaded when it runs. Boss Rally's toolchain folder has SDL 3 already, but
# where that was built without wayland-scanner on the machine (a Mac) it speaks X11 alone, and a
# session without Xwayland has no window for it. Here tools/wayland_scanner.py does that tool's
# part. The source and the system's headers are the toolchain folder's.
#
#   native/sbk2/tools/linux_sdl.sh      build/native/sbk2/linux-sdl3/{include,lib}, once
#   env: SBK_ARCH (arm64: .../linux-arm64-sdl3), LINUX_ARM_SYSROOT as linuxcc.sh, SBK_TOOLCHAINS as
#        link.sh, JOBS (default 4)
#
# The sysroot for ARM may be without the headers of ALSA and udev: they are the same for every
# processor, so the x86-64 one's are used, with the libraries of its own.
set -e
cd "$(dirname "$0")/../../.."
ROOT=$(pwd)
TL=${SBK_TOOLCHAINS:-$(cd .. && pwd)/brally/tools/toolchains}/linux
SBK_ARCH=${SBK_ARCH:-x86_64}
export SBK_ARCH
AR=x86_64-w64-mingw32-ar RANLIB=x86_64-w64-mingw32-ranlib       # (the Mac's own ar indexes Mach-O only; mingw-w64's binutils
                                        # read x86-64's ELF too)
case $SBK_ARCH in
  x86_64) CPU=x86_64; SR=$TL/sysroot; NAME=linux;;
  arm64) CPU=aarch64; SR=${LINUX_ARM_SYSROOT:-$HOME/jammy-sysroot-arm64}; NAME=linux-arm64
         LLVM=$(dirname "$(command -v llvm-ar || echo /opt/homebrew/opt/llvm/bin/llvm-ar)")
         AR=$LLVM/llvm-ar; RANLIB=$LLVM/llvm-ranlib;;
  *) echo "linux_sdl: SBK_ARCH is x86_64 or arm64 (got $SBK_ARCH)" >&2; exit 2;;
esac
OUT=$ROOT/build/native/sbk2/$NAME-sdl3
[ ! -f "$OUT/lib/libSDL3.a" ] || exit 0
[ -f "$TL/sdl3-src/CMakeLists.txt" ] || { echo "linux_sdl: no source of SDL 3 at $TL/sdl3-src" >&2; exit 1; }
for t in cmake ninja $AR; do
  command -v $t >/dev/null || { echo "linux_sdl: no $t (brew install cmake ninja mingw-w64 llvm)" >&2; exit 1; }
done
W=$ROOT/build/native/sbk2/$NAME-sdl3-build
rm -rf "$W" && mkdir -p "$W"
MORE=$W/more/usr                        # what the sysroot is without
mkdir -p "$MORE/include" "$MORE/lib/$CPU-linux-gnu"
[ -d "$SR/usr/include/alsa" ] || cp -R "$TL/sysroot/usr/include/alsa" "$MORE/include/"
[ -f "$SR/usr/include/libudev.h" ] || cp "$TL/sysroot/usr/include/libudev.h" "$MORE/include/"
for l in libasound.so.2 libudev.so.1; do
  [ -e "$SR/usr/lib/$CPU-linux-gnu/${l%.*}" ] || ln -s "$SR/usr/lib/$CPU-linux-gnu/$l" "$MORE/lib/$CPU-linux-gnu/${l%.*}"
done
cat > "$W/toolchain.cmake" <<EOF
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR $CPU)
set(CMAKE_SYSROOT $SR)
set(CMAKE_FIND_ROOT_PATH $SR $W/more)
set(CMAKE_LIBRARY_ARCHITECTURE $CPU-linux-gnu)
set(CMAKE_C_FLAGS_INIT "-isystem $MORE/include")
set(CMAKE_C_COMPILER $ROOT/native/sbk2/tools/linuxcc.sh)
set(CMAKE_CXX_COMPILER $ROOT/native/sbk2/tools/linuxcc.sh)
set(CMAKE_AR $(command -v $AR))
set(CMAKE_RANLIB $(command -v $RANLIB))
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
set(ENV{PKG_CONFIG_SYSROOT_DIR} $SR)
set(ENV{PKG_CONFIG_LIBDIR} $SR/usr/lib/$CPU-linux-gnu/pkgconfig:$SR/usr/share/pkgconfig)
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
for d in SDL_WAYLAND SDL_X11 SDL_ALSA SDL_PULSEAUDIO SDL_PIPEWIRE SDL_LIBUDEV; do
  grep -Eq "$d  .*: ON" "$W/cmake.log" || { echo "linux_sdl: no $d: $W/cmake.log" >&2; exit 1; }
done
ninja -C "$W" -j "${JOBS:-4}" > "$W/build.log" || { tail -20 "$W/build.log" >&2; exit 1; }
cmake --install "$W" > /dev/null
rm -rf "$W"
echo "linux_sdl: $OUT ($SBK_ARCH, X11 and Wayland)"
