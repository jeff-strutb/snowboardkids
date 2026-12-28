#!/bin/sh
# link.sh: build Snowboard Kids: the game (build.sh), the platform layer, one host and one
# renderer, and the game's data made from your cartridge's ROM.
#
#   HOST=macos RENDER=metal native/sbk1/link.sh      build/native/sbk1/macos-metal/snowboardkids
#   HOST=windows RENDER=d3d native/sbk1/link.sh      .../windows-d3d/snowboardkids.exe
#   HOST=linux RENDER=vulkan native/sbk1/link.sh     .../linux-vulkan/snowboardkids
#   SBK_ARCH=arm64 HOST=linux RENDER=vulkan native/sbk1/link.sh     .../linux-arm64-vulkan/snowboardkids
#   HOST=ios RENDER=metal native/sbk1/link.sh        .../ios-metal/libsnowboardkids.a, for
#                                                    the app (package_ios.sh)
#   HOST=android RENDER=vulkan native/sbk1/link.sh   .../android-vulkan/libsnowboardkids.so,
#                                                    for the app (package_android.sh)
#
#   env: HOST     null (default: no window, no sound) | macos | linux | windows |
#                 ios | android
#        RENDER   null (default) | metal (macos, ios, null) | vulkan (linux, android, null) |
#                 d3d (windows: Direct3D 12, else 11)
#        SBK_ARCH the processor, for HOST=linux and android: arm64 | x86_64. Without it Android is built
#                 for arm64, and Linux for x86_64 or, on Linux, for the machine this runs on
#        OUT      the build's folder (default build/native/sbk1/HOST-RENDER, or HOST-SBK_ARCH-RENDER for
#                 linux-arm64-vulkan and android-x86_64-vulkan)
#        SBK_ROM  your ROM of Snowboard Kids (USA) (default references/Snowboard Kids (USA).z64)
#        ROMDATA  embed (default): the game's data is inside the program | file: it is beside
#                 it, sbkdata.bin | ask: a release: it has none, and makes it from the player's ROM the
#                 first time it is started (../setup/). Your ROM is used all the same, to learn where the
#                 data's pointers are and its MD5 (../setup/sites.py)
#        SBK_TOOLCHAINS  where linux/ (sysroot, SDL 3) and windows/ (SDL 3) are (default Boss
#                 Rally's tools/toolchains, beside this repository). Without a Wayland driver
#                 in that Linux SDL, one is built from its source, once (tools/linux_sdl.sh)
#        IOS_SIM  1: HOST=ios for the Simulator (.../ios-sim-metal)
#        ANDROID_NDK_HOME  the Android NDK (default: the newest in ANDROID_HOME)
#        SBK_DATA_MADE=1  null-null (below) is built already, from these sources: several systems can then be
#                 built at the same time (../../release/build.sh)
#        CC, JOBS, GFLAG, PYTHON  as build.sh; LDFLAGS_SBK  more for the linker
#
# The data (the pack, platform/os/pack.c) is made by the game itself: it is linked, run with
# --convert, and linked again with the result inside. A build for a system that cannot run
# here (a telephone, Windows or Linux built on a Mac) does not need to: the pack's bytes depend on the
# layout of the game's objects and records and on nothing else of the system. All of them
# have fields of fixed sizes, so every 64-bit little-endian system lays them out alike.
# That is checked, not taken for granted: tools/globals.py writes each layout out, field by
# field, for the target it is run for (gen/layout.txt), its hash is in the program and in
# the pack, and a pack is used only where the two are the same. For such a build the game is
# first built for this machine from the same sources (null-null), which makes the pack.
set -e
cd "$(dirname "$0")/../.."
HOST=${HOST:-null}
RENDER=${RENDER:-null}
THIS=$(uname -s)
case "$THIS" in MINGW*|MSYS*|CYGWIN*) THIS=Windows;; esac
HARCH=$(uname -m); case "$HARCH" in aarch64) HARCH=arm64;; amd64) HARCH=x86_64;; esac
ARCH=                                   # the processor's name in the folder, where it is not the usual one
case $HOST in
  linux) [ "$THIS" != Linux ] || SBK_ARCH=${SBK_ARCH:-$HARCH}
         SBK_ARCH=${SBK_ARCH:-x86_64}; [ $SBK_ARCH = x86_64 ] || ARCH=-$SBK_ARCH;;
  android) SBK_ARCH=${SBK_ARCH:-arm64}; [ $SBK_ARCH = arm64 ] || ARCH=-$SBK_ARCH;;
  *) SBK_ARCH=;;
esac
case "$SBK_ARCH" in ''|arm64|x86_64) ;; *) echo "link: SBK_ARCH is arm64 or x86_64 (got $SBK_ARCH)" >&2; exit 2;; esac
export SBK_ARCH
OUT=${OUT:-build/native/sbk1/$HOST${IOS_SIM:+-sim}$ARCH-$RENDER}
ROMDATA=${ROMDATA:-embed}
case "$OUT" in build/*) ;; *) echo "link: OUT must be under build/ (got $OUT)" >&2; exit 2;; esac
case "$ROMDATA" in embed|file) ;;
  ask) [ "$HOST" != null ] || { echo "link: ROMDATA=ask needs a HOST with screens" >&2; exit 2; };;
  *) echo "link: ROMDATA is embed, file or ask" >&2; exit 2;; esac
S=native/sbk1
P=$S/platform
TOOLS=${SBK_TOOLCHAINS:-$(cd .. && pwd)/brally/tools/toolchains}
SBK_TOOLCHAINS=$TOOLS
if [ -z "$CC" ]; then
  case "$HOST-$THIS" in
    windows-*) CC=$S/tools/wincc.sh;;
    linux-Linux) CC=clang; [ $SBK_ARCH = "$HARCH" ] || CC=$S/tools/linuxcc.sh;;
    linux-*) CC=$S/tools/linuxcc.sh;;
    ios-*) CC=$S/tools/ioscc.sh;;
    android-*) CC=$S/tools/androidcc.sh;;
    *) CC=clang;;
  esac
fi
export OUT CC SBK_TOOLCHAINS
SBK_TARGET=$("$CC" -dumpmachine)
export SBK_TARGET
case "$SBK_TARGET" in
  *mingw*|*windows*) TOS=Windows; EXE=.exe;;
  *android*) TOS=Android; EXE=;;
  *apple-ios*) TOS=iOS; EXE=;;
  *linux*) TOS=Linux; EXE=;;
  *apple*|*darwin*) TOS=Darwin; EXE=;;
  *) echo "link: $SBK_TARGET is no system the game is built for" >&2; exit 2;;
esac
case "$HOST-$TOS" in
  null-*|macos-Darwin|linux-Linux|windows-Windows|ios-iOS|android-Android) ;;
  *) echo "link: HOST=$HOST cannot be built by $CC ($SBK_TARGET)" >&2; exit 2;;
esac
case "$RENDER-$HOST" in
  null-*|metal-macos|metal-ios|vulkan-linux|vulkan-android|d3d-windows) ;;
  vulkan-null) ;;                       # (without a window: Linux, or macOS through MoltenVK)
  metal-null) [ $TOS = Darwin ] || { echo "link: RENDER=metal is macOS's" >&2; exit 2; };;
  *) echo "link: no RENDER=$RENDER with HOST=$HOST" >&2; exit 2;;
esac
TARCH=${SBK_TARGET%%-*}; case "$TARCH" in aarch64|arm64*) TARCH=arm64;; amd64) TARCH=x86_64;; esac
if [ -n "$SBK_ARCH" ] && [ "$TARCH" != "$SBK_ARCH" ]; then
  echo "link: SBK_ARCH=$SBK_ARCH cannot be built by $CC ($SBK_TARGET)" >&2; exit 2
fi
RUNS=
if [ "$TOS" = "$THIS" ] && [ "$TARCH" = "$HARCH" ]; then RUNS=1; fi

$S/build.sh

# ---- the platform: its files, and the system's libraries
TL=$TOOLS/linux
TW=$TOOLS/windows
OSINC="-I$P/host -I$P/render"           # the system's side: the system's headers, few of the game's
LIBS=
LD=$CC
case $TOS in
  Windows) OSSRC=$P/host/win32/host_win32.c; LD=${LD_WINDOWS:-x86_64-w64-mingw32-gcc}; OSLIBS="-static -lws2_32";;
  Linux)   OSSRC=$P/host/posix/host_posix.c; OSLIBS="-static-libgcc -lpthread -ldl -lm -lrt";;
  Darwin|iOS) OSSRC=$P/host/posix/host_posix.c; OSLIBS=;;
  Android) OSSRC=$P/host/posix/host_posix.c; OSLIBS="-ldl -lm";;
esac
OSSRC="$OSSRC $P/host/net/*.c"
MAC="-framework Foundation -framework Metal -framework QuartzCore"
case $HOST in
  null)  OSSRC="$OSSRC $P/host/null/*.c"; [ $RENDER = metal ] && LIBS=$MAC;;
  macos) OSSRC="$OSSRC $P/host/macos/*.m $P/host/apple/*.m"
         LIBS="$MAC -framework Cocoa -framework AudioToolbox -framework CoreAudio -framework GameController -framework CoreHaptics -framework AVFoundation";;
  ios)   OSSRC="$OSSRC $P/host/ios/*.m $P/host/apple/*.m";;      # (its frameworks: ios/project.yml)
  android) OSSRC="$OSSRC $P/host/android/*.c"; LIBS="-landroid -llog -laaudio";;
  linux) OSSRC="$OSSRC $P/host/linux/*.c $P/host/sdl/*.c"
         [ $RENDER = vulkan ] && OSINC="$OSINC -DHOST_LINUX_VULKAN"
         SDL=$TL/sdl3                             # (x86-64's)
         if [ $TARCH = arm64 ]; then
           SDL=build/native/sbk1/linux-arm64-sdl3
           [ "$THIS-$HARCH" = Linux-arm64 ] || $S/tools/linux_sdl.sh
         elif [ "$THIS" != Linux ] && [ -f "$TL/sdl3-src/CMakeLists.txt" ] && ! grep -q libwayland-client "$SDL/lib/libSDL3.a"; then
           $S/tools/linux_sdl.sh && SDL=build/native/sbk1/linux-sdl3     # (that one knows X11 alone)
         fi
         if [ -f "$SDL/lib/libSDL3.a" ]; then
           OSINC="$OSINC -I$P/host/sdl -I$SDL/include"; LIBS="$SDL/lib/libSDL3.a"
         elif [ "$THIS" = Linux ] && pkg-config --exists sdl3; then
           OSINC="$OSINC -I$P/host/sdl $(pkg-config --cflags sdl3)"; LIBS=$(pkg-config --libs sdl3)
         else
           echo "link: no SDL 3 at $TL/sdl3 (SBK_TOOLCHAINS; its linux/setup.sh makes it)" >&2; exit 2
         fi;;
  windows) OSSRC="$OSSRC $P/host/windows/*.c $P/host/sdl/*.c"
         [ -f "$TW/sdl3/lib/libSDL3.a" ] || { echo "link: no SDL 3 at $TW/sdl3 (SBK_TOOLCHAINS; its windows/setup.sh makes it)" >&2; exit 2; }
         OSINC="$OSINC -I$P/host/sdl -I$TW/sdl3/include"
         LIBS="$TW/sdl3/lib/libSDL3.a -lmfplat -lmfreadwrite -lmfuuid -lgdi32 -luser32 -lshell32 -lole32 -loleaut32 -luuid
               -lwinmm -limm32 -lversion -ladvapi32 -lsetupapi -ldinput8 -lkernel32 -mwindows";;
esac
# a release's first launch: its work, and the system's screens for it (../setup); else those are left out
SETUP=
FIRST=
if [ "$ROMDATA" = ask ]; then
  FIRST="-DSBK_FIRST_LAUNCH -DSBK_GAME=1 -Inative/setup"
  SETUP="native/setup/setup.c native/setup/files.c native/setup/md5.c"
  case $HOST in
    macos) SETUP="$SETUP native/setup/saves.c native/setup/macos/setup_macos.m";;
    windows) SETUP="$SETUP native/setup/saves.c native/setup/windows/setup_windows.c"; LIBS="$LIBS -lcomctl32";;
    linux) SETUP="$SETUP native/setup/saves.c native/setup/linux/setup_linux.c"
      if [ "$THIS" = Linux ] && pkg-config --exists gtk+-3.0; then GTK=$(pkg-config --cflags gtk+-3.0)
      else                                  # (its headers are the same for either processor)
        SR=$TL/sysroot
        GTK=$(PKG_CONFIG_SYSROOT_DIR=$SR PKG_CONFIG_LIBDIR=$SR/usr/lib/x86_64-linux-gnu/pkgconfig:$SR/usr/share/pkgconfig \
              pkg-config --cflags gtk+-3.0 | sed "s|-I$SR/usr/include ||")
      fi;;
    ios) SETUP="$SETUP native/setup/ios/setup_ios.m"; LIBS="$LIBS -framework UniformTypeIdentifiers";;
    android) SETUP="$SETUP native/setup/android/setup_android.c";;
  esac
fi
RSRC=
case $RENDER in
  null)   RSRC="$P/render/null/*.c";;
  metal)  RSRC="$P/render/metal/*.m";;
  vulkan) RSRC="$P/render/vulkan/*.c"             # (Linux: libvulkan.so.1 is looked for when it runs)
         [ $TOS = Darwin ] && { OSINC="$OSINC -I/opt/homebrew/include"; LIBS="$LIBS -L/opt/homebrew/lib -lvulkan"; };;
  d3d)    RSRC="$P/render/d3d/*.c"; LIBS="$LIBS -ld3d11 -ldxgi -luuid";;    # (d3d12.dll is loaded at start-up)
esac
MAIN=                                   # (an app is started by its system: main is one of its functions)
case $HOST in ios|android) MAIN=-Dmain=sbk_main;; esac
# what is compiled with which of the game's headers in sight: the system's side with none
line() { printf '%s' "$1"; shift; for f in "$@"; do printf '\t%s' "$f"; done; printf '\n'; }
{
  for f in $P/os/*.c $P/gfx/*.c $P/audio/*.c $P/render/*.c; do
    X=; case "$f" in */os/main.c) X=$MAIN;; esac
    [ -f "$f" ] && line "$f" -I$P/host -I$P/render -I$P/gfx -I$P/audio -Wno-error=format $X $FIRST
  done
  for f in $OSSRC $RSRC; do
    X=; case "$f" in *.m) X=-fobjc-arc;; esac
    case "$f" in $P/host/macos/*|$P/host/apple/*) X=;; esac      # (these count their references themselves)
    [ -f "$f" ] && line "$f" $OSINC -Wno-error=format $X $FIRST
  done
  for f in $SETUP; do
    X=; case "$f" in *.m) X=-fobjc-arc;; */linux/*) X="$GTK -DG_DISABLE_CAST_CHECKS";; */windows/*) X="-DUNICODE -D_UNICODE";; esac
    line "$f" $OSINC -Wno-error=format $X $FIRST
  done
} > "$OUT/platform.txt"
python3 $S/tools/compile.py "$OUT/plat" < "$OUT/platform.txt"
objects() { cut -f1 "$2" | sed "s#/#__#g; s#^#$1/#; s#\$#.o#"; }
OBJS="$(objects "$OUT/obj" "$OUT/game.txt") $(objects "$OUT/plat" "$OUT/platform.txt")"
if [ $TOS = Windows ]; then             # its name, version and manifest
  sh $P/host/windows/game_rc.sh "Snowboard Kids" "snowboardkids.exe" "$OUT/plat/game.res.o"
  OBJS="$OBJS $OUT/plat/game.res.o"
fi
GAME=$OUT/snowboardkids$EXE
[ $HOST = ios ] && GAME=$OUT/libsnowboardkids.a
[ $HOST = android ] && GAME=$OUT/libsnowboardkids.so
PACK=$OUT/sbkdata.bin

# ---- the data
if [ -n "$RUNS" ] && [ "$ROMDATA" != ask ]; then
  $LD $LDFLAGS_SBK -o "$OUT/convert$EXE" $OBJS $LIBS $OSLIBS
  python3 $S/tools/assets.py "$OUT/assets"
  rm -f "$PACK"
  SBK_ROMDATA="$(pwd)/$OUT/assets/romdata.bin" "$OUT/convert$EXE" --convert "$PACK"
else
  N=build/native/sbk1/null-null
  echo "link: the data for $SBK_TARGET is made by this machine's build, $N"
  [ -n "$SBK_DATA_MADE" ] ||
    env -u SBK_TARGET -u SBK_ARCH -u IOS_SIM CC="${NATIVE_CC:-clang}" HOST=null RENDER=null OUT=$N ROMDATA=file LDFLAGS_SBK= $S/link.sh
  if ! cmp -s "$N/gen/layout.hash" "$OUT/gen/layout.hash"; then
    echo "link: $SBK_TARGET lays the game's data out differently from this machine:" >&2
    diff "$N/gen/layout.txt" "$OUT/gen/layout.txt" | head -20 >&2
    echo "link: make its pack there: snowboardkids --convert (SBK_ROMDATA names romdata.bin)" >&2
    exit 1
  fi
  rm -f "$PACK"
  cp "$N/sbkdata.bin" "$PACK"
fi
# the pack is of this layout: its hash follows its first 8 bytes, low byte first
H=$(od -An -v -tx1 -j8 -N8 "$PACK" | awk '{for (i = NF; i > 0; i--) printf "%s", $i}')
[ "$H" = "$(cat "$OUT/gen/layout.hash")" ] || { echo "link: $PACK is of another layout ($H)" >&2; exit 1; }

# ---- the game
if [ "$ROMDATA" = embed ]; then
  cat > "$OUT/plat/sbkdata.S" <<EOF
/* the game's data, built in (link.sh) */
#ifdef __APPLE__
#define SYM(x) _##x
    .section __DATA,__const
#elif defined(_WIN32)
#define SYM(x) x
    .section .rdata,"dr"
#else
#define SYM(x) x
    .section .rodata
#endif
    .globl SYM(sbk_pack_blob)
    .globl SYM(sbk_pack_blob_end)
    .p2align 4
SYM(sbk_pack_blob):
    .incbin "$(pwd)/$PACK"
SYM(sbk_pack_blob_end):
#ifdef __ELF__
    .section .note.GNU-stack,"",@progbits
#endif
EOF
  $CC -c "$OUT/plat/sbkdata.S" -o "$OUT/plat/sbkdata.o"
  $S/cc.sh -I$P/host -DSBK_PACK_EMBED -c $P/os/pack.c -o "$OUT/plat/pack_embed.o"
  PLAIN=$OUT/plat/$(echo "$P/os/pack.c" | sed 's#/#__#g').o
  OBJS="$(for o in $OBJS; do [ "$o" = "$PLAIN" ] || echo "$o"; done) $OUT/plat/pack_embed.o $OUT/plat/sbkdata.o"
fi
if [ "$ROMDATA" = ask ]; then           # what it knows of the data, and nothing of the data itself
  python3 native/setup/sites.py "$PACK" "$OUT/plat/sites.S"
  $CC -c "$OUT/plat/sites.S" -o "$OUT/plat/sites.o"
  OBJS="$OBJS $OUT/plat/sites.o"
fi
case $HOST in
  ios) rm -f "$GAME"; xcrun libtool -static -no_warning_for_no_symbols -o "$GAME" $OBJS;;
  android) $LD $LDFLAGS_SBK -shared -Wl,-soname,libsnowboardkids.so -Wl,--no-undefined -Wl,--gc-sections \
             -Wl,-z,max-page-size=16384 -o "$GAME" $OBJS $LIBS $OSLIBS;;
  *) $LD $LDFLAGS_SBK -o "$GAME" $OBJS $LIBS $OSLIBS;;
esac
echo "linked $GAME (host $HOST, renderer $RENDER, data $ROMDATA)"
