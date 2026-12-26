#!/bin/sh
# builder/build.sh: build Snowboard Kids Builder for macOS, Windows and Linux.
#
#   builder/build.sh [macos] [windows] [linux]   (none named: all three)
#
#   build/builder/dist/
#     SnowboardKidsBuilder-VERSION-macOS.zip              Snowboard Kids Builder.app, universal: builds
#                                                         either game for the Mac, the iPhone and iPad,
#                                                         or Android
#     SnowboardKidsBuilder-VERSION-Windows.zip            Snowboard Kids Builder\SnowboardKidsBuilder.exe
#                                                         and games\, x64: for Windows or Android
#     SnowboardKidsBuilder-VERSION-Linux-x86_64.AppImage  the GTK 3 builder with the games in it
#     SnowboardKidsBuilder-VERSION-Linux-arm64.AppImage   (usr/share/snowboard-kids-builder/games), for a
#                                                         PC and for a computer with an ARM processor:
#                                                         each for Linux on either, or Android
#
# Android's packages are for ARM and for x86-64, both in every one of them.
#
# Each carries both games as their own package scripts make them (native/sbk1, native/sbk2), with
# none of the games' data: they are linked with ROMDATA=file and sbkdata.bin is taken out.
# check_payload.py proves that before anything is packed, and tools/games_h.py that the data is
# laid out alike in every one of them, which is why the player's own computer can convert it for
# a phone. Your ROMs are needed for the build, as for any build of the games, and for that proof.
#
#   env: REV        the commit the games are built from (default HEAD): they are built in a
#                   checkout of their own, build/builder/tree, so nothing uncommitted is shipped
#        VERSION    MAJOR.MINOR (default: builder/VERSION). It is the games' version too, and
#                   Android's version number for them, which must never go down
#        SBK_ROM1, SBK_ROM2  the two ROMs (default references/Snowboard Kids (USA).z64 and
#                   references/Snowboard Kids 2 (USA).z64)
#        SBK_TOOLCHAINS, LINUX_ARM_SYSROOT, PYTHON, ANDROID_HOME, ANDROID_NDK_HOME  as native/sbkN/link.sh
#        ARM_RUNTIME  the AppImage runtime for ARM (default: SBK_TOOLCHAINS' linux/appimage/runtime-aarch64,
#                   else ../remotecodec/app/third_party/appimage/runtime-aarch64)
#        JOBS       files compiled at a time (default one for each processor), between the two games
#
# Runs on a Mac. Needs what the games' builds need: Xcode with the iOS SDK and xcodegen;
# mingw-w64; the two Linux sysroots, SDL 3 and LLVM's ld.lld; the Android SDK, NDK and a JDK; and for
# the AppImages their runtimes (SBK_TOOLCHAINS' linux/appimage) and mksquashfs, and rsvg-convert for
# the icon.
set -eu
DO_MAC=1 DO_WIN=1 DO_LINUX=1
if [ $# -gt 0 ]; then
    DO_MAC= DO_WIN= DO_LINUX=
    for a in "$@"; do
        case $a in macos) DO_MAC=1;; windows) DO_WIN=1;; linux) DO_LINUX=1;;
                   *) echo "build.sh: macos, windows or linux (got $a)" >&2; exit 2;; esac
    done
fi
cd "$(dirname "$0")/.."
ROOT=$PWD
NAME="Snowboard Kids Builder"
EXE=SnowboardKidsBuilder
VERSION=${VERSION:-$(cat builder/VERSION)}
case $VERSION in
    *[!0-9.]*|*.*.*|.*|*.) echo "build.sh: VERSION is MAJOR.MINOR (got $VERSION)" >&2; exit 2;;
    *.*) ;;
    *) echo "build.sh: VERSION is MAJOR.MINOR (got $VERSION)" >&2; exit 2;;
esac
MAJOR=${VERSION%%.*}
MINOR=$(echo "${VERSION#*.}" | sed 's/^0*\([0-9]\)/\1/')
VERSION_CODE=$((MAJOR * 1000 + MINOR))
export VERSION VERSION_CODE
SBK_TOOLCHAINS=${SBK_TOOLCHAINS:-$(cd .. && pwd)/brally/tools/toolchains}
if [ -z "${PYTHON:-}" ]; then
    PYTHON=$(cd .. && pwd)/brally/.venv/bin/python
    [ -x "$PYTHON" ] || PYTHON=python3
fi
export SBK_TOOLCHAINS PYTHON
unset SBK_ROM SBK_ICON SBK_ARCH OUT HOST RENDER CC
JOBS=$(((${JOBS:-$(sysctl -n hw.ncpu)} + 1) / 2))
export JOBS
ROM1=${SBK_ROM1:-$ROOT/references/Snowboard Kids (USA).z64}
ROM2=${SBK_ROM2:-$ROOT/references/Snowboard Kids 2 (USA).z64}
B=build/builder
T=$B/tree
DIST=$B/dist
mkdir -p "$DIST"

# ---- the games' source, as it is committed
REV=$(git rev-parse --verify "${REV:-HEAD}^{commit}")
[ -e "$T/.git" ] || { git worktree prune; git worktree add -q --detach "$T" "$REV"; }
git -C "$T" checkout -q --force --detach "$REV"
echo "$NAME $VERSION, the games at $(git -C "$T" log -1 --format=%h)"

game() {                                # which one the functions below build
    G=$1
    case $G in
        sbk1) SBK_ROM=$ROM1 TITLE="Snowboard Kids" PROG=snowboardkids;;
        sbk2) SBK_ROM=$ROM2 TITLE="Snowboard Kids 2" PROG=snowboardkids2;;
    esac
    export SBK_ROM
    N=build/native/$G                   # in the tree
}
link() {                                # HOST RENDER folder [NAME=value...]
    LOG=$ROOT/$B/link-$G-$3.log
    H=$1 R=$2 D=$3
    shift 3
    (cd "$T" && env HOST=$H RENDER=$R OUT=$N/$D ROMDATA=file GFLAG=-g0 "$@" native/$G/link.sh) > "$LOG" 2>&1 ||
        { tail -30 "$LOG" >&2; echo "build.sh: $G did not build for $D ($LOG)" >&2; exit 1; }
    grep '^linked' "$LOG" | tail -1
    echo "$G/$D" >> "$ROOT/$B/laid-$G"    # the builds whose layouts must be one
}
package() {                             # script [argument...]: with --no-build
    S=$1
    shift
    (cd "$T" && native/$G/$S "$@" --no-build) > "$ROOT/$B/$S-$G.log" 2>&1 ||
        { tail -30 "$ROOT/$B/$S-$G.log" >&2; echo "build.sh: $G: $S failed" >&2; exit 1; }
}
ship() {                                # folder it is in now, where it goes: without its data
    mkdir -p "$(dirname "$2")"
    cp -R "$1" "$2"
    find "$2" -name sbkdata.bin -type f -delete
}

android() {                             # folder: Android's packages, for either processor, into it
    for A in arm64 x86_64; do cp $B/payload/android/$G-$A.apk "$1/android-$A.apk"; done
}

one() {                                 # a game, for every system asked for
    game $1
    rm -f $B/laid-$G
    # ---- Android: every Builder's
    for A in arm64 x86_64; do
        D=android-vulkan; [ $A = arm64 ] || D=android-$A-vulkan
        link android vulkan $D SBK_ARCH=$A
        package package_android.sh --arch $A
        python3 builder/tools/apk_template.py "$T/$N/$D/$TITLE.apk" $B/payload/android/$G-$A.apk
    done

    # ---- the Mac, for both its processors; the iPhone and iPad (not signed: the Builder adds the
    # data first)
    if [ -n "$DO_MAC" ]; then
        for A in arm64 x86_64; do
            link macos metal macos-metal-$A CC="$ROOT/$B/cc-$A" MACOSX_DEPLOYMENT_TARGET=12.0
        done
        mkdir -p "$T/$N/macos-metal"
        lipo -create "$T/$N/macos-metal-arm64/$PROG" "$T/$N/macos-metal-x86_64/$PROG" -output "$T/$N/macos-metal/$PROG"
        cp "$T/$N/macos-metal-arm64/sbkdata.bin" "$T/$N/macos-metal/"
        package package_app.sh
        ship "$T/$N/macos-metal/$TITLE.app" $B/payload/macos/$G/mac
        codesign --force --sign - $B/payload/macos/$G/mac 2>/dev/null
        link ios metal ios-metal
        case $G in
            sbk1) package package_ios.sh --unsigned; APP="ios-metal/app/$TITLE.app";;
            sbk2) package package_ios.sh --device; APP="ios-metal/$TITLE.app";;
        esac
        ship "$T/$N/$APP" $B/payload/macos/$G/ios
        # (Xcode leaves the places of its object files among the names of the first one's functions)
        xcrun strip -Sx "$B/payload/macos/$G/ios/$(plutil -extract CFBundleExecutable raw -o - $B/payload/macos/$G/ios/Info.plist)"
        android $B/payload/macos/$G
    fi
    # ---- Windows (Direct3D), Linux (Vulkan)
    if [ -n "$DO_WIN" ]; then
        link windows d3d windows-d3d
        package package_windows.sh
        ship "$T/$N/windows-d3d/$TITLE" $B/payload/windows/$G/windows
        android $B/payload/windows/$G
    fi
    if [ -n "$DO_LINUX" ]; then
        for A in x86_64 arm64; do
            D=linux-vulkan; [ $A = x86_64 ] || D=linux-$A-vulkan
            link linux vulkan $D SBK_ARCH=$A
            package package_linux.sh --arch $A
            ship "$T/$N/$D/$TITLE" $B/payload/linux/$G/linux-$A
        done
        android $B/payload/linux/$G
    fi
}
rm -rf "${B:?}/payload"
mkdir -p $B/payload/android
for A in arm64 x86_64; do
    printf '#!/bin/sh\nexec clang --target=%s-apple-macos12.0 "$@"\n' $A > $B/cc-$A
    chmod 755 $B/cc-$A
done
(one sbk1) & P1=$!                      # the two share nothing they write
(one sbk2) & P2=$!
OK=1
wait $P1 || OK=
wait $P2 || OK=
[ -n "$OK" ] || exit 1
[ -z "$DO_MAC" ] || cp builder/src/mac/ios_sign.sh $B/payload/macos/

# ---- the proofs, and what the core has to know of the games
PAY=
[ -z "$DO_MAC" ] || PAY="$PAY $B/payload/macos"
[ -z "$DO_WIN" ] || PAY="$PAY $B/payload/windows"
[ -z "$DO_LINUX" ] || PAY="$PAY $B/payload/linux"
mkdir -p $B/gen
SBK_ROM=$ROM1 python3 $T/native/sbk1/tools/assets.py $B/gen/sbk1
SBK_ROM=$ROM2 python3 $T/native/sbk2/tools/assets.py $B/gen/sbk2
python3 builder/check_payload.py --data $B/gen/sbk1/romdata.bin $B/gen/sbk2/romdata.bin --in $PAY
python3 builder/tools/games_h.py $T $B/gen/games.h $(cat $B/laid-sbk1 $B/laid-sbk2)
CORE="-O2 -Wall -Wextra -DRB_VERSION=\"$VERSION\" -Ibuilder/src/core -I$B/gen"

# ---- macOS: Snowboard Kids Builder.app
png() { rsvg-convert -w $1 -h $1 builder/icons/icon.svg -o "$2"; }
if [ -n "$DO_MAC" ]; then
    APP="$B/mac/$NAME.app"
    IS=$B/mac/AppIcon.iconset
    rm -rf "${B:?}/mac"
    mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" $IS
    clang -arch arm64 -arch x86_64 -mmacosx-version-min=12.0 -fobjc-arc $CORE builder/src/core/*.c \
        builder/src/mac/main.m -framework Cocoa -o "$APP/Contents/MacOS/$EXE"
    strip "$APP/Contents/MacOS/$EXE"
    for s in 16 32 128 256 512; do
        png $s $IS/icon_${s}x$s.png
        png $((s * 2)) $IS/icon_${s}x$s@2x.png
    done
    iconutil -c icns $IS -o "$APP/Contents/Resources/AppIcon.icns"
    sed "s/@VERSION@/$VERSION/g" builder/src/mac/Info.plist > "$APP/Contents/Info.plist"
    printf 'APPL????' > "$APP/Contents/PkgInfo"
    cp -R $B/payload/macos "$APP/Contents/Resources/payload"
    codesign --force --sign - "$APP"
    codesign --verify --strict "$APP"
    find "$DIST" -name "$EXE-*-macOS.zip" -type f -delete
    ditto -c -k --norsrc --keepParent "$APP" "$DIST/$EXE-$VERSION-macOS.zip"
fi

# ---- Windows: the program, and the games beside it as plain files: it carries no program in itself
if [ -n "$DO_WIN" ]; then
    WINCC=$T/native/sbk2/tools/wincc.sh
    W="$B/win/$NAME"
    O=$B/win/obj
    rm -rf "${B:?}/win"
    mkdir -p "$W" $O
    cat > $O/payload.h <<EOF
#define RB_VER_MAJOR $MAJOR
#define RB_VER_MINOR $MINOR
#define RB_VERSION_STR "$VERSION"
EOF
    for s in 16 24 32 48 64 128 256; do png $s $O/$s.png; done
    python3 builder/tools/ico.py $O/icon.ico $O/*.png
    x86_64-w64-mingw32-windres -I$O -Ibuilder/src/win builder/src/win/builder.rc -O coff -o $O/res.o
    for s in builder/src/core/*.c builder/src/win/main.c; do
        $WINCC $CORE -DUNICODE -D_UNICODE -c $s -o $O/$(basename $s .c).o
    done
    x86_64-w64-mingw32-gcc -municode -mwindows -static -s -o "$W/$EXE.exe" $O/*.o \
        -lcomctl32 -lole32 -lshell32 -luuid -lbcrypt
    cp -R $B/payload/windows "$W/games"
    find "$DIST" -name "$EXE-*-Windows.zip" -type f -delete
    (cd $B/win && zip -qrX "$ROOT/$DIST/$EXE-$VERSION-Windows.zip" "$NAME")
fi

# ---- Linux: the AppImages: each its runtime with a squashfs of the AppDir after it. GTK is the Steam
# Runtime's for both: its headers are the same for either processor, and for ARM its libraries are made
# into stubs, the names in them and no code, which is all that is linked against.
if [ -n "$DO_LINUX" ]; then
    LCC=$T/native/sbk2/tools/linuxcc.sh
    LLVM=$(dirname "$($T/native/sbk2/tools/androidcc.sh -print-prog-name=clang)")   # (its tools read any system's files)
    SR=$SBK_TOOLCHAINS/linux/sysroot
    STUBS=$B/linux/stubs
    if [ -z "${ARM_RUNTIME:-}" ]; then
        ARM_RUNTIME=$SBK_TOOLCHAINS/linux/appimage/runtime-aarch64
        [ -f "$ARM_RUNTIME" ] || ARM_RUNTIME=$(cd .. && pwd)/remotecodec/app/third_party/appimage/runtime-aarch64
    fi
    rm -rf "${B:?}/linux"
    mkdir -p $STUBS
    GTK_FLAGS=$(PKG_CONFIG_SYSROOT_DIR=$SR PKG_CONFIG_LIBDIR=$SR/usr/lib/x86_64-linux-gnu/pkgconfig:$SR/usr/share/pkgconfig \
                pkg-config --cflags gtk+-3.0 | sed "s|-I$SR/usr/include ||")       # (the C library's are each sysroot's own)
    GTK_LIBS="gtk-3 gdk-3 pango-1.0 gdk_pixbuf-2.0 gio-2.0 gobject-2.0 glib-2.0"
    for l in $GTK_LIBS; do
        "$LLVM/llvm-ifs" --input-format=ELF --strip-ifs-target --output-ifs=$STUBS/lib$l.ifs $SR/usr/lib/x86_64-linux-gnu/lib$l.so
        "$LLVM/llvm-ifs" --input-format=IFS --arch=AArch64 --bitwidth=64 --endianness=little \
            --output-elf=$STUBS/lib$l.so $STUBS/lib$l.ifs
    done
    find "$DIST" -name "$EXE-*-Linux-*.AppImage" -type f -delete
    for A in x86_64 arm64; do
        AD=$B/linux/$A/$EXE.AppDir
        IMAGE=$DIST/$EXE-$VERSION-Linux-$A.AppImage
        case $A in
            x86_64) LIBS=$SR/usr/lib/x86_64-linux-gnu RUNTIME=$SBK_TOOLCHAINS/linux/appimage/runtime-x86_64;;
            arm64) LIBS=$STUBS RUNTIME=$ARM_RUNTIME;;
        esac
        mkdir -p $AD/usr/bin $AD/usr/share/snowboard-kids-builder
        SBK_ARCH=$A $LCC $CORE -Wno-unused-command-line-argument $GTK_FLAGS builder/src/core/*.c builder/src/linux/main.c \
            -L$LIBS -Wl,--as-needed $(printf ' -l%s' $GTK_LIBS) -lpthread -lm -o $AD/usr/bin/$EXE
        "$LLVM/llvm-strip" $AD/usr/bin/$EXE
        chmod 755 $AD/usr/bin/$EXE
        cp -R $B/payload/linux $AD/usr/share/snowboard-kids-builder/games
        ln -s usr/bin/$EXE $AD/AppRun
        png 256 $AD/snowboard-kids-builder.png
        ln -s snowboard-kids-builder.png $AD/.DirIcon
        cat > $AD/snowboard-kids-builder.desktop <<EOF
[Desktop Entry]
Type=Application
Name=$NAME
Comment=Builds Snowboard Kids or Snowboard Kids 2 from your own cartridge ROM
Exec=$EXE
Icon=snowboard-kids-builder
Terminal=false
Categories=Game;
X-AppImage-Version=$VERSION
EOF
        mksquashfs $AD $B/linux/$A.squashfs -root-owned -noappend -no-xattrs -comp zstd -quiet -no-progress
        cat "$RUNTIME" $B/linux/$A.squashfs > "$IMAGE"
        chmod 755 "$IMAGE"
    done
fi

# no folder of this machine's, and not its user's name, in what is given away
if grep -rlaF -e "$HOME" -e "/$(id -un)/" $PAY ${DO_MAC:+$B/mac} ${DO_WIN:+"$B/win/$NAME"} \
        ${DO_LINUX:+$B/linux/x86_64/$EXE.AppDir $B/linux/arm64/$EXE.AppDir}; then
    echo "build.sh: those name this machine's folders" >&2
    exit 1
fi
ls -l "$DIST"
