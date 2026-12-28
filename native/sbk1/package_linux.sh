#!/bin/sh
# package_linux.sh: the native game for 64-bit Linux and the Steam Deck (link.sh, Linux
# host, Vulkan renderer) in a folder with all it needs. The game's data is made from your
# cartridge's ROM while it builds and is part of the executable.
#
#   build/native/sbk1/linux-vulkan/Snowboard Kids/
#     snowboardkids             the game, its data and SDL 3 inside
#     snowboard-kids.desktop    a desktop entry; install.sh puts it in the menu
#     install.sh                writes the entry for where the folder is
#     icon.png                  the icon
#     README.txt                the controls, and where the saves are
#
# Saves (the Controller Paks) and keys.cfg are in ~/.local/share/Snowboard Kids
# ($XDG_DATA_HOME); a release's are in the folder saves beside it (../setup/saves.c).
#
# Usage: native/sbk1/package_linux.sh [--arch arm64] [--rom FILE] [--icon FILE] [--no-build]
#   --arch A     the processor: x86_64 or arm64 (default: on Linux this machine's, else x86_64);
#                arm64 goes to build/native/sbk1/linux-arm64-vulkan
#   --rom FILE   the ROM to build from (default: $SBK_ROM, else references/Snowboard Kids
#                (USA).z64)
#   --icon FILE  the icon, .png (default: $SBK_ICON, else icon/icon_linux.png)
#   --no-build   package what link.sh built last
#   env: RELEASE=1  a release: none of the data in it. The player's ROM is asked for on the first launch
#                (../setup), and it is made in build/native/sbk1/release-... (link.sh, ROMDATA=ask)
set -e
cd "$(dirname "$0")/../.."
BUILD=1
if [ -z "$SBK_ARCH" ]; then
    SBK_ARCH=x86_64
    case "$(uname -sm)" in "Linux aarch64"|"Linux arm64") SBK_ARCH=arm64 ;; esac
fi
ICON=${SBK_ICON:-native/sbk1/icon/icon_linux.png}
while [ $# -gt 0 ]; do
    case $1 in
        --arch) SBK_ARCH=${2:?package_linux: --arch names no processor}; shift 2 ;;
        --rom) SBK_ROM=${2:?package_linux: --rom names no file}; export SBK_ROM; shift 2 ;;
        --icon) ICON=${2:?package_linux: --icon names no file}; shift 2 ;;
        --no-build) BUILD=0; shift ;;
        *) echo "package_linux: unknown argument $1" >&2; exit 2 ;;
    esac
done
[ -f "$ICON" ] || { echo "package_linux: no icon at $ICON" >&2; exit 1; }

case $SBK_ARCH in
    x86_64) OUT=build/native/sbk1/linux-vulkan ;;
    arm64) OUT=build/native/sbk1/linux-arm64-vulkan ;;
    *) echo "package_linux: --arch is x86_64 or arm64 (got $SBK_ARCH)" >&2; exit 2 ;;
esac
export SBK_ARCH
ROMDATA=embed
if [ -n "$RELEASE" ]; then ROMDATA=ask OUT=build/native/sbk1/release-${OUT##*/}; fi
DIR="$OUT/Snowboard Kids"
if [ $BUILD = 1 ]; then
    OUT=$OUT HOST=linux RENDER=vulkan ROMDATA=$ROMDATA GFLAG=-g0 native/sbk1/link.sh
fi
[ -f $OUT/snowboardkids ] || { echo "package_linux: no build at $OUT/snowboardkids" >&2; exit 1; }

rm -rf "$DIR"
mkdir -p "$DIR"
cp $OUT/snowboardkids "$DIR/snowboardkids"
native/sbk1/tools/package_clean.sh "${STRIP:-$(command -v llvm-strip || ls /opt/homebrew/opt/llvm/bin/llvm-strip 2>/dev/null || echo strip)}" "$DIR/snowboardkids"
chmod 755 "$DIR/snowboardkids"
# a game built with ROMDATA=file has its data beside it, not inside
if [ $ROMDATA != ask ] && ! nm $OUT/snowboardkids 2>/dev/null | grep -q ' sbk_pack_blob$'; then
    cp $OUT/sbkdata.bin "$DIR/sbkdata.bin"
fi
cp "$ICON" "$DIR/icon.png"
if [ $ROMDATA != ask ]; then            # (a release puts itself in the menu, at the end of its setup)
cat > "$DIR/snowboard-kids.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Snowboard Kids
Exec=snowboardkids
Icon=applications-games
Categories=Game;SportsGame;
StartupWMClass=snowboard-kids
Terminal=false
EOF
cat > "$DIR/install.sh" <<'EOF'
#!/bin/sh
# Puts Snowboard Kids in the desktop's menu, run from where this folder is now.
set -e
D=$(cd "$(dirname "$0")" && pwd)
A=${XDG_DATA_HOME:-$HOME/.local/share}/applications
mkdir -p "$A"
I=applications-games
[ ! -f "$D/icon.png" ] || I=$D/icon.png
while IFS= read -r line; do
    case $line in
        Exec=*) printf 'Exec="%s"\n' "$D/snowboardkids" ;;
        Icon=*) printf 'Icon=%s\n' "$I" ;;
        *) printf '%s\n' "$line" ;;
    esac
done < "$D/snowboard-kids.desktop" > "$A/snowboard-kids.desktop"
echo "installed $A/snowboard-kids.desktop"
EOF
chmod 755 "$DIR/install.sh"
fi
SAVES='~/.local/share/Snowboard Kids'
[ $ROMDATA != ask ] || SAVES='the folder saves beside this file'
sh native/sbk1/tools/package_readme.sh "$SAVES" 'F11 or Alt+Enter' $ROMDATA > "$DIR/README.txt"
echo "packaged $DIR"
