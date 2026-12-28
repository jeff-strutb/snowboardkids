#!/bin/sh
# release/publish.sh: build the downloads of both games (build.sh) and publish them on the repository's Releases page as
# vVERSION (release/VERSION).
#
# The release is tagged at HEAD as it is when this starts, which must already be on GitHub. Running it again at the same
# version replaces that release's files.
#
# Usage: release/publish.sh [--dry-run] [--no-build]
#   --dry-run   the notes and the files there are; nothing built, nothing published
#   --no-build  publish what is in build/release/dist, which must have been built from HEAD (build.sh writes the commit to
#               dist/REV): for files checked before the release
# It needs the Android key (android_key.sh, once), and Xcode signed in to the team's account, which notarizes the Mac's apps.
set -e
cd "$(dirname "$0")/.."
DRY=0 BUILD=1
for a in "$@"; do
    case $a in
        --dry-run) DRY=1 BUILD=0 ;;
        --no-build) BUILD=0 ;;
        *) echo "publish: unknown argument $a" >&2; exit 2 ;;
    esac
done
VERSION=$(cat release/VERSION)
TAG=v$VERSION
DIST=build/release/dist
REPO=https://github.com/jeff-strutb/snowboardkids
ONE=SnowboardKids-$VERSION TWO=SnowboardKids2-$VERSION
set --
for n in $ONE $TWO; do
    for f in macOS.zip Windows.zip Linux-x86_64.tar.gz Linux-arm64.tar.gz iOS.ipa Android-arm64.apk Android-x86_64.apk; do
        set -- "$@" "$DIST/$n-$f"
    done
done

if [ $DRY = 0 ] && [ -n "$(git status --porcelain -- release native src config)" ]; then
    echo "publish: release/, native/, src/ or config/ has uncommitted changes; commit them first" >&2
    exit 1
fi
REV=$(git rev-parse HEAD)          # the commit checked here is the one tagged, whatever lands meanwhile
if [ $DRY = 0 ]; then
    git fetch -q origin
    git merge-base --is-ancestor "$REV" origin/main || { echo "publish: HEAD is not on origin/main; push it first" >&2; exit 1; }
fi
if [ $BUILD = 1 ]; then
    CLEAN=1 NOTARIZE=1 REV=$REV VERSION=$VERSION release/build.sh
fi
if [ $DRY = 0 ]; then
    [ "$(cat $DIST/REV 2>/dev/null)" = "$REV" ] || { echo "publish: the files in $DIST are not built from HEAD ($REV); build them first" >&2; exit 1; }
    [ ! -f $DIST/NOT-READY ] || { echo "publish: not to be published:" >&2; cat $DIST/NOT-READY >&2; exit 1; }
    for f in "$@"; do [ -f "$f" ] || { echo "publish: no $f" >&2; exit 1; }; done
fi

NOTES=$(mktemp)
cat > "$NOTES" <<EOF
Native builds of **Snowboard Kids** (Nintendo 64, 1997) and **Snowboard Kids 2** (Nintendo 64, 1999): each whole game as C, compiled for your device, with nothing emulated. [What they add]($REPO#what-it-adds).

**New: no Builder.** A download is the finished game. The first time you start it, it asks for your own ROM of that game, checks it by MD5 and makes its data from it in a few seconds. The ROM is asked for once: after that you can archive or remove it, and new versions do not ask again. The game's data is copyrighted, so it is not included.

**New: your saves are in the game's own folder** on a computer, no longer in a folder of the system. The first start copies the saves you have; the old ones stay where they were.

### Download

| | Snowboard Kids | Snowboard Kids 2 |
|---|---|---|
| macOS | \`$ONE-macOS.zip\` | \`$TWO-macOS.zip\` |
| Windows | \`$ONE-Windows.zip\` | \`$TWO-Windows.zip\` |
| Linux, PCs and the Steam Deck | \`$ONE-Linux-x86_64.tar.gz\` | \`$TWO-Linux-x86_64.tar.gz\` |
| Linux, 64-bit ARM | \`$ONE-Linux-arm64.tar.gz\` | \`$TWO-Linux-arm64.tar.gz\` |
| Android, nearly every phone and tablet | \`$ONE-Android-arm64.apk\` | \`$TWO-Android-arm64.apk\` |
| Android, 64-bit Intel or AMD | \`$ONE-Android-x86_64.apk\` | \`$TWO-Android-x86_64.apk\` |
| iPhone and iPad | \`$ONE-iOS.ipa\` | \`$TWO-iOS.ipa\` |

- **macOS** (12 or later, Apple silicon and Intel): unzip it, move the app where you want to keep it, such as Applications, and open it. It is signed and notarized.
- **Windows** (10 or later, 64-bit, Direct3D 12 or 11): unzip all of it and open the game in the folder. It is not signed yet: if SmartScreen stops it, choose More info, then Run anyway.
- **Linux** (Vulkan; GTK 3 for the first launch; glibc 2.31 or later, on ARM 2.35 or later): unpack it and open the game in the folder. Add to Applications, at the end of the setup, puts it in your desktop's menu, where Steam's Add a Non-Steam Game finds it.
- **Android** (with Vulkan; Android 9 or later for Snowboard Kids, 8 for Snowboard Kids 2): copy the .apk and the ROM to the device and open the .apk there. The games are called SBK and SBK 2.
- **iPhone and iPad** (iOS 15 or later for Snowboard Kids, 16 for Snowboard Kids 2): the .ipa is unsigned. Sign and install it with a tool such as AltStore or Sideloadly and your own Apple ID, and put the ROM in Files. With a free Apple ID it has to be signed again every 7 days, which the tool does; the game's data and your saves stay as long as you use the same Apple ID and do not delete the app. The games are called SBK and SBK 2.

### If you have a game made by the Builder
- **Mac, Windows, Linux:** your saves are copied to the new game the first time it starts.
- **Android:** a game from the Builder was signed with a key of your own, so this one cannot be installed over it. Uninstall the old one first. **That deletes its saves.** If Android offers to keep the app's data, do not: what is kept stops the new one from being installed. From this version on, updates install over it and keep the saves.
- **iPhone and iPad:** signed with the same Apple ID and bundle identifier it installs over the old one and keeps the saves.

### Your ROM
| Game | ROM | MD5 |
|---|---|---|
| Snowboard Kids | Snowboard Kids (USA) | \`eb31f4f9c1fe26a3a663f74e9790516e\` |
| Snowboard Kids 2 | Snowboard Kids 2 (USA) | \`08e1152e9d9742e9bbf6c224b6958f2d\` |

The MD5 is of the ROM in .z64 byte order; .v64 and .n64 are taken as well. Other versions of the cartridges are not supported.

### Your saves
- **Windows, Linux:** in the folder \`saves\` beside the game. Unpack a new version over the folder you have, or start it once before you delete the old folder, so that it can copy your saves and data.
- **macOS:** in \`Snowboard Kids Saves\` or \`Snowboard Kids 2 Saves\`, beside the app.
- **Phones and tablets:** in the app.

Deleting that folder, or the app on a phone, deletes them. Where the game's folder cannot be written, saves are in the system's folder as before: \`%APPDATA%\`, \`~/.local/share\` or \`~/Library/Application Support\`.

### Playing together
Up to four over a local network, each with a whole screen, on any mix of the five systems. iPhones, iPads and Android phones (Android 10 or later) close to each other need no network for it: they play over Bluetooth, and two of the same kind go over to direct Wi-Fi. Everybody in such a game needs this same version.

Source: [native/]($REPO/tree/$REV/native).
EOF

if [ $DRY = 1 ]; then
    cat "$NOTES"
    ls -la "$@" || true
    [ ! -f $DIST/NOT-READY ] || { echo "not to be published yet:"; cat $DIST/NOT-READY; }
    rm -f "$NOTES"
    exit 0
fi
if gh release view "$TAG" >/dev/null 2>&1; then
    # the same version again: its tag moves to the source these files are from
    git tag -f "$TAG" "$REV" >/dev/null
    git push -q -f origin "refs/tags/$TAG"
    gh release upload "$TAG" "$@" --clobber
    gh release edit "$TAG" --notes-file "$NOTES"
else
    gh release create "$TAG" "$@" --target "$REV" --title "Snowboard Kids and Snowboard Kids 2, $VERSION" --notes-file "$NOTES"
fi
rm -f "$NOTES"
gh release view "$TAG" --json url -q .url
