#!/bin/sh
# check.sh: whether source files compile, and nothing else (no object is written).
#   native/sbk2/tools/check.sh FILE.c ...    those files; with none, every file of src and convert
# The flags are cc.sh's, so what passes here compiles in the build. Files are checked
# several at a time (JOBS, default 6).
cd "$(dirname "$0")/.." || exit 2
if [ "$1" = -one ]; then
  out=$(./cc.sh -fsyntax-only -ferror-limit=${ERRS:-20} "$2" 2>&1) || out="$out
FAIL $2"
  [ -n "$out" ] && printf '%s\n' "$out"
  exit 0
fi
if [ $# -eq 0 ]; then set -- $(find src convert -name '*.c' | sort); fi
n=$#
log=$(mktemp) || exit 2
for f in "$@"; do f=${f#"$PWD/"}; echo "${f#native/sbk2/}"; done | xargs -P "${JOBS:-6}" -n 1 tools/check.sh -one > "$log"
cat "$log"
bad=$(grep -c '^FAIL ' "$log")
rm -f "$log"
echo "check: $n files, $bad that do not compile"
[ "$bad" -eq 0 ]
