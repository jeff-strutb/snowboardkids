#!/bin/sh
# linuxcc.sh: clang aimed at 64-bit Linux, linking with LLVM's ld.lld. link.sh uses it for HOST=linux
# when it runs on another system or for another processor.
#   SBK_ARCH=x86_64 (default)  against the Steam Runtime 3 ("sniper", Debian 11, glibc 2.31) sysroot of the
#                    toolchains' folder (SBK_TOOLCHAINS, else Boss Rally's, beside this repository; or
#                    LINUX_SYSROOT): for the Steam Deck and any x86-64 Linux with glibc 2.31 or later
#   SBK_ARCH=arm64   against Ubuntu 22.04's for 64-bit ARM (LINUX_ARM_SYSROOT, else ~/jammy-sysroot-arm64):
#                    for any such Linux with glibc 2.35 or later
D=$(cd "$(dirname "$0")/../../.." && pwd)
if [ "${SBK_ARCH:-x86_64}" = arm64 ]; then
    SR=${LINUX_ARM_SYSROOT:-$HOME/jammy-sysroot-arm64}
    [ -d "$SR/usr/include" ] || { echo "linuxcc.sh: no sysroot for ARM at $SR (set LINUX_ARM_SYSROOT)" >&2; exit 1; }
    set -- --target=aarch64-linux-gnu "$@"
else
    SR=${LINUX_SYSROOT:-${SBK_TOOLCHAINS:-$D/../brally/tools/toolchains}/linux/sysroot}
    [ -d "$SR/usr/include" ] || { echo "linuxcc.sh: no sysroot at $SR (set SBK_TOOLCHAINS; its linux/setup.sh makes it)" >&2; exit 1; }
    set -- --target=x86_64-linux-gnu -march=x86-64-v2 "$@"      # (as wincc.sh)
fi
LLD=${LD_LLD:-$(command -v ld.lld || echo /opt/homebrew/opt/lld/bin/ld.lld)}
[ -x "$LLD" ] || { echo "linuxcc.sh: no ld.lld (brew install lld)" >&2; exit 1; }
# (-fno-math-errno as wincc.sh)
exec clang --sysroot="$SR" --ld-path="$LLD" -fno-math-errno "$@"
