#!/bin/sh
# package_windows.sh: the native game for 64-bit Windows (link.sh, Windows host, Direct3D
# renderer) in a folder with all it needs. The game's data is made from your cartridge's
# ROM while it builds and is part of the executable.
#
#   build/native/sbk1/windows-d3d/Snowboard Kids/
#     snowboardkids.exe     the game, its data and icon inside; Windows' own DLLs are all it uses
#     icon.ico              the window's icon, when another is given
#     README.txt            the controls, and where the saves are
#
# Saves (the Controller Paks) and keys.cfg are in %APPDATA%\Snowboard Kids; a release's are in the
# folder saves beside it (../setup/saves.c).
#
# Usage: native/sbk1/package_windows.sh [--rom FILE] [--icon FILE] [--no-build]
#   --rom FILE   the ROM to build from (default: $SBK_ROM, else references/Snowboard Kids
#                (USA).z64)
#   --icon FILE  the window's icon, .ico (default: $SBK_ICON, else the exe's, icon/windows)
#   --no-build   package what link.sh built last
#   VERSION=1.0  the version the exe says it is
#   env: RELEASE=1  a release: none of the data in it. The player's ROM is asked for on the first launch
#                (../setup), and it is made in build/native/sbk1/release-... (link.sh, ROMDATA=ask)
set -e
cd "$(dirname "$0")/../.."
BUILD=1
ICON=$SBK_ICON
while [ $# -gt 0 ]; do
    case $1 in
        --rom) SBK_ROM=${2:?package_windows: --rom names no file}; export SBK_ROM; shift 2 ;;
        --icon) ICON=${2:?package_windows: --icon names no file}; shift 2 ;;
        --no-build) BUILD=0; shift ;;
        *) echo "package_windows: unknown argument $1" >&2; exit 2 ;;
    esac
done
[ -z "$ICON" ] || [ -f "$ICON" ] || { echo "package_windows: no icon at $ICON" >&2; exit 1; }

RENDER=d3d
OUT=build/native/sbk1/windows-$RENDER
ROMDATA=embed
if [ -n "$RELEASE" ]; then ROMDATA=ask OUT=build/native/sbk1/release-${OUT##*/}; fi
DIR="$OUT/Snowboard Kids"
if [ $BUILD = 1 ]; then
    OUT=$OUT HOST=windows RENDER=$RENDER ROMDATA=$ROMDATA GFLAG=-g0 native/sbk1/link.sh
fi
EXE=$OUT/snowboardkids.exe
[ -f $EXE ] || { echo "package_windows: no build at $EXE" >&2; exit 1; }
# the compiler's own libraries are to be inside it
BAD=$(x86_64-w64-mingw32-objdump -p $EXE | sed -n 's/.*DLL Name: //p' | grep -iE '^(lib|SDL)' || true)
[ -z "$BAD" ] || { echo "package_windows: the exe needs $BAD" >&2; exit 1; }

rm -rf "$DIR"
mkdir -p "$DIR"
cp $EXE "$DIR/snowboardkids.exe"
native/sbk1/tools/package_clean.sh x86_64-w64-mingw32-strip "$DIR/snowboardkids.exe"
# a game built with ROMDATA=file has its data beside it, not inside
if [ $ROMDATA != ask ] && ! x86_64-w64-mingw32-nm $EXE 2>/dev/null | grep -q ' sbk_pack_blob$'; then
    cp $OUT/sbkdata.bin "$DIR/sbkdata.bin"
fi
[ -z "$ICON" ] || cp "$ICON" "$DIR/icon.ico"
SAVES='%APPDATA%\Snowboard Kids'
[ $ROMDATA != ask ] || SAVES='the folder saves beside this file'
sh native/sbk1/tools/package_readme.sh "$SAVES" 'F11 or Alt+Enter' $ROMDATA | sed 's/$/\r/' > "$DIR/README.txt"
echo "packaged $DIR"
