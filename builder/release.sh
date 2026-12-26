#!/bin/sh
# builder/release.sh: build Snowboard Kids Builder for macOS, Windows and Linux and publish the
# four files on the repository's GitHub Releases page as vVERSION (builder/VERSION).
#
# The release is tagged at HEAD as it is when this starts, which must already be on GitHub.
# Run again at the same version it replaces the files of that release.
#
# Usage: builder/release.sh [--dry-run]     (the files and the notes, nothing published)
set -eu
cd "$(dirname "$0")/.."
DRY=0
[ "${1:-}" != --dry-run ] || DRY=1
VERSION=$(cat builder/VERSION)
TAG=v$VERSION
D=build/builder/dist/SnowboardKidsBuilder-$VERSION
REPO=https://github.com/jeff-strutb/snowboardkids

if [ -n "$(git status --porcelain -- builder)" ]; then
    echo "release: builder/ has uncommitted changes; commit them first" >&2
    exit 1
fi
git fetch -q origin
REV=$(git rev-parse HEAD)               # the commit checked here is the one built and tagged, whatever lands meanwhile
if [ $DRY = 0 ] && ! git merge-base --is-ancestor "$REV" origin/main; then
    echo "release: HEAD is not on origin/main; push it first" >&2
    exit 1
fi
REV=$REV VERSION=$VERSION builder/build.sh

NOTES=build/builder/notes.md
cat > $NOTES <<EOF
Snowboard Kids Builder makes a native build of a game from your own copy of it. Pick one of two:

- **Snowboard Kids** (Nintendo 64, 1997)
- **Snowboard Kids 2** (Nintendo 64, 1999)

Both can be played by up to four over a local network, each with a whole screen. iPhones, iPads and Android phones (Android 10 or later) that are close to each other need no network for it: they play over Bluetooth, and two of the same kind go over to direct Wi-Fi. Both games have a pause menu where every player's keys and buttons can be changed.

Everyone in a network or Bluetooth game needs a build from the same version of the Builder.

| The Builder on | builds for |
|---|---|
| macOS | the Mac, the iPhone and iPad, Android |
| Windows | Windows, Android |
| Linux, x86-64 or ARM | Linux on either processor, Android |

Android's build is for ARM, as nearly every phone is, or for x86-64: you choose, whatever the Builder runs on.

Linux on ARM and Android on x86-64 are new in 1.4 and have not been tried on a device yet.

The games' data is copyrighted, so the Builder does not include it: you provide a ROM of your cartridge, the Builder checks it by MD5, converts what the game needs from it, and makes a game that runs on its own. The ROM is not needed once the build is done. The games are the decompilations' own code, compiled natively, with no emulation: [what they add](${REPO}#what-it-adds).

### Download
- **macOS** (12 or later, Apple silicon and Intel): \`SnowboardKidsBuilder-$VERSION-macOS.zip\`. Unzip and open Snowboard Kids Builder. It is not notarized: if macOS refuses to open it, allow it in System Settings, Privacy & Security.
- **Windows** (10 or later, 64-bit): \`SnowboardKidsBuilder-$VERSION-Windows.zip\`. Unzip all of it and run \`SnowboardKidsBuilder.exe\` from the unzipped folder (the \`games\` folder beside it holds the games' code). It is not signed: if SmartScreen stops it, choose More info, then Run anyway.
- **Linux** (GTK 3; the games need a Vulkan driver): \`SnowboardKidsBuilder-$VERSION-Linux-x86_64.AppImage\` for PCs and the Steam Deck (glibc 2.31 or later), \`SnowboardKidsBuilder-$VERSION-Linux-arm64.AppImage\` for 64-bit ARM (glibc 2.35 or later). Make it executable (\`chmod +x\`) and run it. On a Steam Deck, do this in Desktop Mode. If your system has no FUSE, run it with \`--appimage-extract-and-run\`.

### What it needs
| Game | Your ROM | MD5 |
|---|---|---|
| Snowboard Kids | Snowboard Kids (USA) | \`eb31f4f9c1fe26a3a663f74e9790516e\` |
| Snowboard Kids 2 | Snowboard Kids 2 (USA) | \`08e1152e9d9742e9bbf6c224b6958f2d\` |

The MD5 is of the ROM in .z64 byte order; .v64 and .n64 are taken as well.

### Installing on a phone or tablet
- **iPhone and iPad** (iOS 15 or later for Snowboard Kids, 16 for Snowboard Kids 2): where your Mac has Xcode signing, the .ipa is signed with it, ready to install from Xcode (Devices and Simulators) or Apple Configurator. Otherwise it is unsigned, for you to sign and install with a tool such as AltStore or Sideloadly.
- **Android** (64-bit ARM or x86-64, and Vulkan; Android 9 or later for Snowboard Kids, 8 for Snowboard Kids 2): copy the .apk to the phone or tablet and open it there. It is signed with a key of your own that the Builder makes and keeps; the last page says where. Keep that file: a newer build installs over this one, and your saves stay, only with the same key.

Source: [builder/](${REPO}/tree/$REV/builder), [native/](${REPO}/tree/$REV/native).
EOF
if [ $DRY = 1 ]; then
    cat $NOTES
    ls -l "$D"-*
    exit 0
fi
set -- "$D-macOS.zip" "$D-Windows.zip" "$D-Linux-x86_64.AppImage" "$D-Linux-arm64.AppImage"
if gh release view "$TAG" >/dev/null 2>&1; then
    # the same version again: its tag moves to the source these files are from
    git tag -f "$TAG" "$REV" >/dev/null
    git push -q -f origin "refs/tags/$TAG"
    gh release upload "$TAG" "$@" --clobber
    gh release edit "$TAG" --notes-file $NOTES
else
    gh release create "$TAG" "$@" --target "$REV" --title "Snowboard Kids Builder $VERSION" --notes-file $NOTES
fi
gh release view "$TAG" --json url -q .url
