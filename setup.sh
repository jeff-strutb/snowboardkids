#!/bin/sh
# Check the ROM, stage the compiler inside the repo, install the git hooks and
# look for the assembler. Nothing is installed on the host.
#
#   ./setup.sh                 everything, in order
#   ./setup.sh rom             one step (rom, compiler, rom2, compiler2, hooks,
#                              assembler)
#
# rom and compiler are for Snowboard Kids, rom2 and compiler2 for Snowboard
# Kids 2. With no step named, what is missing for the second game is told and
# passed over, so the first can be used alone.
#
# The first game's compiler is SGI's IDO 5.3, rebuilt to run on today's machines. It is not
# in this repo. It is copied from $IDO53_DIR, or from the brally checkout next
# to this one, and every file is held to config/sbk/ido53.sha256. Another build
# of it means grading every routine again, so the list changes deliberately.
#
# The second game's compiler is KMC GCC 2.7.2 with GNU as 2.6. They too are not
# in this repo and this script never downloads them. It takes them from
# $KMCGCC_DIR and $BINUTILS26_DIR, the two unpacked releases, and holds every
# file to config/sbk2/toolchain.sha256.
set -eu
top="$(cd "$(dirname "$0")" && pwd)"
ido="$top/tools/toolchains/ido53"
sums="$top/config/sbk/ido53.sha256"
sums2="$top/config/sbk2/toolchain.sha256"

ROM="Snowboard Kids (USA).z64"
ROM_SHA1=1583bacc9046a360df8ea4d536942155247e154c

sha1() {
    if command -v shasum >/dev/null 2>&1; then shasum "$1"; else sha1sum "$1"; fi | cut -c1-40
}

rom() {
    f="$top/references/$ROM"
    if [ ! -f "$f" ]; then
        echo "missing: references/$ROM (SHA-1 $ROM_SHA1)" >&2
        return 1
    fi
    got="$(sha1 "$f")"
    if [ "$got" != "$ROM_SHA1" ]; then
        echo "wrong dump: references/$ROM" >&2
        echo "  SHA-1 $got, expected $ROM_SHA1" >&2
        return 1
    fi
    echo "ok: $ROM"
}

# Every file of the list is in directory $1 with its sum.
ido_ok() {
    [ -d "$1" ] || return 1
    if command -v shasum >/dev/null 2>&1; then
        (cd "$1" && shasum -a 256 -c "$sums" >/dev/null 2>&1)
    else
        (cd "$1" && sha256sum -c "$sums" >/dev/null 2>&1)
    fi
}

compiler() {
    if ido_ok "$ido"; then
        echo "ok: IDO 5.3 (already staged)"
        return 0
    fi
    from="${IDO53_DIR:-$top/../brally/tools/toolchains/ido53}"
    if [ ! -d "$from" ]; then
        echo "missing: IDO 5.3; nothing at $from" >&2
        echo "  Set IDO53_DIR to a folder with cc, cfe, uopt, ugen, as1 and the rest." >&2
        echo "  Such a build is in the releases of decompals' ido-static-recomp" >&2
        echo "  (https://github.com/decompals/ido-static-recomp), IDO 5.3 for your system." >&2
        return 1
    fi
    if ! ido_ok "$from"; then
        echo "wrong compiler: the files in $from are not those of config/sbk/ido53.sha256" >&2
        echo "  The list is of the macOS build. For another system, compare its results with" >&2
        echo "  python3 tools/sbk/grade.py before you trust it, and copy it by hand." >&2
        return 1
    fi
    mkdir -p "$ido"
    while read -r _ name; do
        cp -p "$from/$name" "$ido/$name"
    done < "$sums"
    ido_ok "$ido" || { echo "the staged compiler does not verify" >&2; return 1; }
    echo "ok: IDO 5.3 (from $from)"
}

# The second game's ROM, by the name and sum tools/sbk2/rom.py has.
rom2() {
    title="$(sed -n "s/^TITLE = '\(.*\)'\$/\1/p" "$top/tools/sbk2/rom.py")"
    want="$(sed -n "s/^SHA1 = '\(.*\)'\$/\1/p" "$top/tools/sbk2/rom.py")"
    f="$top/references/$title"
    if [ ! -f "$f" ]; then
        echo "missing: references/$title (SHA-1 $want)" >&2
        return 1
    fi
    got="$(sha1 "$f")"
    if [ "$got" != "$want" ]; then
        echo "wrong dump: references/$title" >&2
        echo "  SHA-1 $got, expected $want" >&2
        return 1
    fi
    echo "ok: $title"
}

sha256() {
    if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1"; else sha256sum "$1"; fi | cut -c1-64
}

# Directory $2 has every file the list names under $1, with its sum.
kmc_ok() {
    [ -d "$2" ] || return 1
    while read -r sum name; do
        case "$name" in
            "$1"/*)
                [ -f "$2/${name#*/}" ] || return 1
                [ "$(sha256 "$2/${name#*/}")" = "$sum" ] || return 1 ;;
        esac
    done < "$sums2"
}

# One of the second game's two tools: its directory, what it is, where it may
# come from, the variable that says so, its release.
kmc_tool() {
    to="$top/tools/toolchains/$1"
    if kmc_ok "$1" "$to"; then
        echo "ok: $2 (already staged)"
        return 0
    fi
    if [ -z "$3" ] || [ ! -d "$3" ]; then
        echo "missing: $2" >&2
        echo "  Unpack $5 for your system" >&2
        echo "  and set $4 to that folder." >&2
        return 1
    fi
    if ! kmc_ok "$1" "$3"; then
        echo "wrong tool: the files in $3 are not those of config/sbk2/toolchain.sha256" >&2
        echo "  The list is of the macOS build. For another system, compare its results with" >&2
        echo "  python3 tools/sbk2/grade.py before you trust it, and copy it by hand." >&2
        return 1
    fi
    mkdir -p "$to"
    while read -r _ name; do
        case "$name" in
            "$1"/*) cp -p "$3/${name#*/}" "$to/${name#*/}" ;;
        esac
    done < "$sums2"
    kmc_ok "$1" "$to" || { echo "the staged $2 does not verify" >&2; return 1; }
    echo "ok: $2 (from $3)"
}

compiler2() {
    bad=0
    kmc_tool kmcgcc272 "KMC GCC 2.7.2" "${KMCGCC_DIR:-}" KMCGCC_DIR \
        "release v0.2 of https://github.com/decompals/mips-gcc-2.7.2" || bad=1
    kmc_tool binutils26 "GNU binutils 2.6" "${BINUTILS26_DIR:-}" BINUTILS26_DIR \
        "release v0.4 of https://github.com/decompals/mips-binutils-2.6" || bad=1
    return $bad
}

hooks() {
    python3 "$top/tools/common/install_hooks.py"
}

assembler() {
    for p in /opt/homebrew/opt/llvm/bin/llvm-mc /usr/local/opt/llvm/bin/llvm-mc llvm-mc; do
        if command -v "$p" >/dev/null 2>&1; then
            if ! "$p" --version | grep -q "mips "; then
                echo "$p was built without the MIPS target" >&2
                return 1
            fi
            echo "ok: $p"
            return 0
        fi
    done
    echo "missing: llvm-mc, which assembles the .s files; it comes with LLVM" >&2
    return 1
}

second() {
    "$1" || echo "  passed over: only Snowboard Kids 2 needs it (./setup.sh $1)" >&2
}

if [ $# -eq 0 ]; then
    rom
    compiler
    second rom2
    second compiler2
    hooks
    assembler
fi
for c in "$@"; do
    case "$c" in
        rom) rom ;;
        compiler) compiler ;;
        rom2) rom2 ;;
        compiler2) compiler2 ;;
        hooks) hooks ;;
        assembler) assembler ;;
        *) echo "unknown step: $c" >&2; exit 2 ;;
    esac
done
