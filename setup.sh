#!/bin/sh
# Check the ROM, stage the compiler inside the repo, install the git hooks and
# look for the assembler. Nothing is installed on the host.
#
#   ./setup.sh                 everything, in order
#   ./setup.sh rom             one step (rom, compiler, hooks, assembler)
#
# The compiler is SGI's IDO 5.3, rebuilt to run on today's machines. It is not
# in this repo. It is copied from $IDO53_DIR, or from the brally checkout next
# to this one, and every file is held to config/sbk/ido53.sha256. Another build
# of it means grading every routine again, so the list changes deliberately.
set -eu
top="$(cd "$(dirname "$0")" && pwd)"
ido="$top/tools/toolchains/ido53"
sums="$top/config/sbk/ido53.sha256"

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

[ $# -gt 0 ] || set -- rom compiler hooks assembler
for c in "$@"; do
    case "$c" in
        rom) rom ;;
        compiler) compiler ;;
        hooks) hooks ;;
        assembler) assembler ;;
        *) echo "unknown step: $c" >&2; exit 2 ;;
    esac
done
