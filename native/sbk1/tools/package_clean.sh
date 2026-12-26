#!/bin/sh
# package_clean.sh: a program made fit to be given away: without the names of the game's
# functions, and without the folders of the machine it was built on.
#
#   package_clean.sh STRIP PROGRAM...
#
# STRIP is the strip for the program's system. A header's path that a library's message has
# (SDL's, from the sysroot) keeps what follows the sysroot. Fails when a path of the home
# folder or the user's name in a path is still there.
set -e
STRIP=$1
shift
"$STRIP" "$@"
for f; do
    perl -0777 -pi -e 's{/[^\0]{1,300}/[^/\0]*sysroot[^/\0]*/usr/include/([^\0]{1,200})\0}{$1 . "\0" x (length($&) - length($1))}ge' "$f"
    if strings -a "$f" | grep -F -e "$HOME" -e "/$(id -un)/" >&2; then
        echo "package_clean: $f still names this machine's folders" >&2
        exit 1
    fi
done
