#!/bin/sh
# release/build.sh: build the downloads: each of the two games, finished, for each system, with none of the cartridge's data
# in it. The player's ROM is asked for on the first launch (native/setup). Runs on a Mac.
#
#   release/build.sh [sbk1] [sbk2] [macos] [windows] [linux] [ios] [android]      (none named: both games, all systems)
#
#   build/release/dist/                              (and the same for Snowboard Kids 2, SnowboardKids2-...)
#     SnowboardKids-VERSION-macOS.zip             Snowboard Kids.app, universal, signed and notarized
#     SnowboardKids-VERSION-Windows.zip           a folder with snowboardkids.exe, x64
#     SnowboardKids-VERSION-Linux-x86_64.tar.gz   a folder with snowboardkids
#     SnowboardKids-VERSION-Linux-arm64.tar.gz
#     SnowboardKids-VERSION-iOS.ipa               for iPhone and iPad, unsigned: the player signs it
#     SnowboardKids-VERSION-Android-arm64.apk     signed with the key given
#     SnowboardKids-VERSION-Android-x86_64.apk
#     REV                                         the commit they are all from (empty: not all, or not from one)
#     NOT-READY                                   why they are not to be published; not there when they are
#
# It is built from a commit laid out in build/release/tree, never from the files being worked on: what is released is what is
# committed. Every program is looked through before it is packaged: check_payload.py finds none of either cartridge's data
# in it, and check_starts.py nothing that starts another program.
#
#   env: REV        the commit (default HEAD); "work": the files being worked on, to try them
#        VERSION    MAJOR.MINOR (default: the commit's release/VERSION), of both games
#        CLEAN=1    compile everything again, not only what changed since the last run
#        SBK_ROM1, SBK_ROM2   your ROMs (default references/Snowboard Kids (USA).z64 and Snowboard Kids 2 (USA).z64): to
#                   learn the data's MD5 and where its pointers are, and for check_payload.py
#        MAC_IDENTITY     what signs the Mac's apps (default: the Developer ID Application certificate, by its
#                         fingerprint); "-": nothing but the machine's own mark
#        NOTARIZE=1       the Mac's apps are notarized, sent to Apple with the account Xcode is signed in to (Xcode, Settings,
#                         Accounts); without it they are not, and macOS stops the player
#        KEYSTORE, KEY_ALIAS, KEYSTORE_PASS   the key of the Android releases. Always the same one: an app is updated only
#                         by one with the same key. Default: the one release/android_key.sh made, its password from the
#                         keychain; without that a test key is used
#        AT_ONCE    builds made at the same time (default 4)
#        PYTHON, SBK_TOOLCHAINS, LINUX_ARM_SYSROOT, ANDROID_HOME, ANDROID_NDK_HOME   as native/sbkN/link.sh
#
# Needs what those builds need: Xcode with the iOS SDK and xcodegen, the Android SDK and NDK with a JDK, mingw-w64 and SDL 3
# for Windows; for Linux the sysroot and SDL 3 of the toolchains' folder (its linux/setup.sh) and the sysroot for ARM.
set -e
GAMES= WANT=
for a in "$@"; do
    case $a in
        sbk1|sbk2) GAMES="$GAMES $a" ;;
        macos|windows|linux|ios|android) WANT="$WANT $a" ;;
        *) echo "build.sh: sbk1, sbk2, macos, windows, linux, ios or android (got $a)" >&2; exit 2 ;;
    esac
done
ALL=1
[ $# = 0 ] || ALL=
GAMES=${GAMES:-sbk1 sbk2}
WANT=" ${WANT:-macos windows linux ios android} "
want() { case $WANT in *" $1 "*) return 0;; *) return 1;; esac; }
cd "$(dirname "$0")/.."
ROOT=$PWD
B=$ROOT/build/release
DIST=$B/dist
TREE=$B/tree
LOG=$B/log
MAC_IDENTITY=${MAC_IDENTITY:-E9985B2397FCF7554ACB8A8EC73B3F4F292C92B1}      # Developer ID Application: Strut B, LLC
file() { [ -f "$1" ] || { echo "build.sh: no file at $1 ($2)" >&2; exit 1; }; echo "$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"; }
ROM1=$(file "${SBK_ROM1:-references/Snowboard Kids (USA).z64}" SBK_ROM1)
ROM2=$(file "${SBK_ROM2:-references/Snowboard Kids 2 (USA).z64}" SBK_ROM2)
[ -n "$KEYSTORE" ] || [ ! -f "$HOME/sbk-android.keystore" ] || KEYSTORE=$HOME/sbk-android.keystore
if [ -n "$KEYSTORE" ]; then
    KEYSTORE=$(file "$KEYSTORE" KEYSTORE)
    KEY_ALIAS=${KEY_ALIAS:-release}
    KEYSTORE_PASS=${KEYSTORE_PASS:-$(security find-generic-password -a release -s "${ANDROID_KEY_ITEM:-sbk-android-key}" -w)}
    export KEYSTORE KEY_ALIAS KEYSTORE_PASS
fi
SBK_TOOLCHAINS=${SBK_TOOLCHAINS:-$(cd .. && pwd)/brally/tools/toolchains}
if [ -z "$PYTHON" ]; then
    for PYTHON in "$(cd .. && pwd)/brally/.venv/bin/python" "$ROOT/.venv/bin/python" "$(command -v python3)"; do
        "$PYTHON" -c 'import clang.cindex' 2>/dev/null && break
    done
fi
export SBK_TOOLCHAINS PYTHON
unset SBK_ROM SBK_ICON SBK_ARCH OUT HOST RENDER CC BUNDLE_ID SBK_TEAM

# ---- the source ----------------------------------------------------------------------------------
[ -z "$CLEAN" ] || rm -rf "${B:?}/tree"
rm -rf "${B:?}/new" "${LOG:?}"
mkdir -p "$B/new" "$TREE" "$DIST" "$LOG"
if [ "$REV" = work ]; then
    git ls-files -co --exclude-standard | while IFS= read -r f; do [ ! -f "$f" ] || printf '%s\n' "$f"; done > "$B/files.txt"
    rsync -lp --files-from="$B/files.txt" "$ROOT/" "$B/new/"
else
    REV=$(git rev-parse --verify "${REV:-HEAD}^{commit}")
    git archive "$REV" | tar -x -C "$B/new"
fi
rsync -rlp --checksum --delete --exclude /build "$B/new/" "$TREE/"      # (only what differs: the rest is not compiled again)
rm -rf "${B:?}/new"
cd "$TREE"
VERSION=${VERSION:-$(cat release/VERSION)}
MAJOR=${VERSION%%.*} MINOR=${VERSION#*.}
case "$MAJOR/$MINOR" in *[!0-9/]*|/*|*/|*/0?*|"$VERSION/$VERSION") echo "build.sh: VERSION is MAJOR.MINOR, like 1.5 (got $VERSION)" >&2; exit 2;; esac
VERSION_CODE=$((MAJOR * 1000 + MINOR))                  # (Android's: it must never go down)
RELEASE=1
export VERSION VERSION_CODE RELEASE
echo "Snowboard Kids and Snowboard Kids 2, $VERSION, from $REV:$GAMES,$WANT"

game() {                                # which one the lines after it are about
    G=$1 N=build/native/$1
    case $G in
        sbk1) TITLE="Snowboard Kids" PROG=snowboardkids SBK_ROM=$ROM1 FILE=SnowboardKids-$VERSION ID=com.strutb.snowboardkids ;;
        sbk2) TITLE="Snowboard Kids 2" PROG=snowboardkids2 SBK_ROM=$ROM2 FILE=SnowboardKids2-$VERSION ID=com.strutb.snowboardkids2 ;;
    esac
    export SBK_ROM
}

# ---- the games, for every system --------------------------------------------------------------------
CPUS=$(sysctl -n hw.ncpu)
AT_ONCE=${AT_ONCE:-4}
# link LOG VARIABLE=VALUE...: link.sh, all it says in a file
link() {
    name=$G-$1; shift
    if ! env GFLAG=-g0 "$@" native/$G/link.sh > "$LOG/$name.log" 2>&1 < /dev/null; then
        grep -E 'error|link:|build:' "$LOG/$name.log" | head -20 >&2
        echo "build.sh: $name did not build ($LOG/$name.log)" >&2
        echo "$name" >> "$B/failed"
        return 1
    fi
    echo "built $name"
}
for A in arm64 x86_64; do               # (link.sh takes one program as the compiler)
    printf '#!/bin/sh\nexec clang --target=%s-apple-macos12.0 "$@"\n' $A > "$B/cc-$A"
    chmod 755 "$B/cc-$A"
done
rm -f "$B/failed"
for g in $GAMES; do                     # the data of each, once for all its systems
    (game $g; link data HOST=null RENDER=null ROMDATA=file OUT=$N/null-null JOBS=$(((CPUS + 1) / 2))) &
done
wait
[ ! -f "$B/failed" ] || exit 1
for g in $GAMES; do
    if want macos; then
        echo "$g macos-arm64 HOST=macos RENDER=metal CC=$B/cc-arm64"
        echo "$g macos-x86_64 HOST=macos RENDER=metal CC=$B/cc-x86_64"
    fi
    ! want windows || echo "$g windows-d3d HOST=windows RENDER=d3d"
    if want linux; then
        echo "$g linux-vulkan HOST=linux RENDER=vulkan SBK_ARCH=x86_64"
        echo "$g linux-arm64-vulkan HOST=linux RENDER=vulkan SBK_ARCH=arm64"
    fi
    ! want ios || echo "$g ios-metal HOST=ios RENDER=metal"
    if want android; then
        echo "$g android-vulkan HOST=android RENDER=vulkan SBK_ARCH=arm64"
        echo "$g android-x86_64-vulkan HOST=android RENDER=vulkan SBK_ARCH=x86_64"
    fi
done > "$B/links.txt"
# AT_ONCE of them side by side, each with its share of the processors; every one has a folder of its own
i=0
while [ $i -lt "$AT_ONCE" ]; do
    awk -v n="$AT_ONCE" -v i=$i 'NR % n == i' "$B/links.txt" | while read -r g name vars; do
        game $g
        # shellcheck disable=SC2086
        link "$name" $vars OUT=$N/release-$name ROMDATA=ask SBK_DATA_MADE=1 JOBS=$(((CPUS + AT_ONCE - 1) / AT_ONCE)) || true
    done &
    i=$((i + 1))
done
wait
[ ! -f "$B/failed" ] || exit 1

# ---- packaged ----------------------------------------------------------------------------------------
LLVM=$(dirname "$(native/sbk2/tools/androidcc.sh -print-prog-name=clang)")      # (its tools read any system's files)
P=$B/packed                             # what goes into the downloads, in the open: what is looked through
rm -rf "${P:?}"
mkdir -p "$P"
WHY=                                    # why they are not to be published
why() { WHY="$WHY$1
"; echo "build.sh: $1" >&2; }
if [ -z "$ALL" ] || [ "$REV" = work ]; then why "not all of them, or not from a commit"; fi
[ "$MAC_IDENTITY" != - ] || ! want macos || why "the Mac's apps are not signed (MAC_IDENTITY)"
[ -n "$KEYSTORE" ] || ! want android || why "the Android apps are signed with a test key (release/android_key.sh)"

package() {                             # one game's, G; what the scripts say in a file
    R=$N/release
    if want macos; then
        mkdir -p $R-macos-metal
        lipo -create $R-macos-arm64/$PROG $R-macos-x86_64/$PROG -output $R-macos-metal/$PROG
        native/$G/package_app.sh --no-build
        APP="$P/$G-macos/$TITLE.app"
        mkdir -p "$P/$G-macos"
        ditto "$R-macos-metal/$TITLE.app" "$APP"
        [ "$MAC_IDENTITY" = - ] || codesign --force --sign "$MAC_IDENTITY" --options runtime --timestamp "$APP"
        codesign --verify --deep --strict "$APP"
    fi
    if want windows; then
        native/$G/package_windows.sh --no-build
        mkdir -p "$P/$G-windows"
        cp -R "$R-windows-d3d/$TITLE" "$P/$G-windows/"
    fi
    if want linux; then
        for ARCH in x86_64 arm64; do
            case $ARCH in x86_64) V=$R-linux-vulkan;; arm64) V=$R-linux-arm64-vulkan;; esac
            STRIP="$LLVM/llvm-strip" native/$G/package_linux.sh --no-build --arch $ARCH
            mkdir -p "$P/$G-linux-$ARCH"
            cp -R "$V/$TITLE" "$P/$G-linux-$ARCH/"
        done
    fi
    if want ios; then
        case $G in
            sbk1) native/sbk1/package_ios.sh --unsigned --no-build; V="$R-ios-metal/app/$TITLE.app" ;;
            sbk2) native/sbk2/package_ios.sh --device --no-build; V="$R-ios-metal/$TITLE.app" ;;
        esac
        mkdir -p "$P/$G-ios/Payload"
        ditto "$V" "$P/$G-ios/Payload/$TITLE.app"
        V="$P/$G-ios/Payload/$TITLE.app/$(plutil -extract CFBundleExecutable raw -o - "$V/Info.plist")"
        xcrun strip -Sx "$V"            # (Xcode leaves the places of its object files in it)
        xcrun vtool -show-build "$V" | grep -q 'platform IOS$' || { echo "build.sh: the iPhone's game is not built for a device" >&2; return 1; }
    fi
    if want android; then
        mkdir -p "$P/$G-android"
        for ARCH in arm64 x86_64; do
            case $ARCH in arm64) V=$R-android-vulkan;; x86_64) V=$R-android-x86_64-vulkan;; esac
            case $G in
                sbk1) native/sbk1/package_android.sh --no-build --arch $ARCH ;;
                sbk2) native/sbk2/package_android.sh --no-build --arch $ARCH ${KEYSTORE:+--keystore "$KEYSTORE" --alias "$KEY_ALIAS"} ;;
            esac
            cp "$V/$TITLE.apk" "$P/$G-android/$ARCH.apk"
        done
    fi
}
for g in $GAMES; do
    (game $g; set -e; package) > "$LOG/package-$g.log" 2>&1 &
    eval "PID_$g=\$!"
done
for g in $GAMES; do
    eval "wait \$PID_$g" || { tail -20 "$LOG/package-$g.log" >&2; echo "build.sh: $g was not packaged ($LOG/package-$g.log)" >&2; exit 1; }
done

# ---- looked through -------------------------------------------------------------------------------------
PACKS=
for g in $GAMES; do PACKS="$PACKS --pack build/native/$g/null-null/sbkdata.bin"; done
ls -d "$P"/* > "$B/looks.txt"
i=0
while [ $i -lt "$AT_ONCE" ]; do
    awk -v n="$AT_ONCE" -v i=$i 'NR % n == i' "$B/looks.txt" | while IFS= read -r d; do
        n=$(basename "$d")
        # shellcheck disable=SC2086
        { python3 release/check_payload.py --rom "$ROM1" 0xB19D0 --rom "$ROM2" 0x85420 $PACKS --in "$d" > "$LOG/check-$n.log" 2>&1 &&
              python3 release/check_starts.py "$LLVM" "$d" >> "$LOG/check-$n.log" 2>&1; } < /dev/null || echo "$n" >> "$B/failed"
        sed "s/^/$n: /" "$LOG/check-$n.log"
    done &
    i=$((i + 1))
done
wait
[ ! -f "$B/failed" ] || { echo "build.sh: not packaged" >&2; exit 1; }

# a Mac app sent to Apple's notary service and fetched back with its ticket, into notary-GAME/done: as an archive Xcode
# would make, which it sends with the Apple account it is signed in to, so no password or key is kept for this
notarize() {
    APP="$P/$G-macos/$TITLE.app"
    W=$B/notary-$G
    AR="$W/$PROG.xcarchive"
    rm -rf "${W:?}"
    mkdir -p "$AR/Products/Applications"
    ditto "$APP" "$AR/Products/Applications/$TITLE.app"
    TEAM=$(codesign -dvv "$APP" 2>&1 | sed -n 's/^TeamIdentifier=//p')
    HEAD='<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>'
    cat > "$AR/Info.plist" <<EOF
$HEAD
<key>ApplicationProperties</key><dict>
<key>ApplicationPath</key><string>Applications/$TITLE.app</string>
<key>CFBundleIdentifier</key><string>$ID</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>$VERSION</string>
<key>Team</key><string>$TEAM</string>
</dict>
<key>ArchiveVersion</key><integer>2</integer>
<key>CreationDate</key><date>$(date -u +%Y-%m-%dT%H:%M:%SZ)</date>
<key>Name</key><string>$TITLE</string>
<key>SchemeName</key><string>$TITLE</string>
</dict></plist>
EOF
    cat > "$W/options.plist" <<EOF
$HEAD
<key>method</key><string>developer-id</string>
<key>destination</key><string>upload</string>
<key>teamID</key><string>$TEAM</string>
<key>signingStyle</key><string>manual</string>
<key>signingCertificate</key><string>$MAC_IDENTITY</string>
</dict></plist>
EOF
    xcodebuild -exportArchive -archivePath "$AR" -exportOptionsPlist "$W/options.plist" -exportPath "$W/sent" || return 1
    for n in $(seq 1 60); do            # (usually a minute; it fails until Apple has answered)
        if xcodebuild -exportNotarizedApp -archivePath "$AR" -exportPath "$W/done"; then
            codesign --verify --deep --strict "$W/done/$TITLE.app" && xcrun stapler validate -q "$W/done/$TITLE.app"
            return
        fi
        sleep 10
    done
    return 1
}
NOTARIZED=
if want macos; then
    if [ -n "$NOTARIZE" ] && [ "$MAC_IDENTITY" != - ]; then
        for g in $GAMES; do
            (game $g; notarize) > "$LOG/notary-$g.log" 2>&1 < /dev/null &
            eval "PID_$g=\$!"
        done
        for g in $GAMES; do
            eval "wait \$PID_$g" || { tail -30 "$LOG/notary-$g.log" >&2; echo "build.sh: $g is not notarized ($LOG/notary-$g.log)" >&2; exit 1; }
            echo "notarized $g"
        done
        NOTARIZED=1
    else
        why "the Mac's apps are not notarized (NOTARIZE=1)"
    fi
fi

# ---- the downloads ----------------------------------------------------------------------------------------
drop() { rm -f "${DIST:?}/${FILE%-*}"-*-"$1"; }           # (an earlier version's)
for g in $GAMES; do
    game $g
    if want macos; then
        drop macOS.zip
        APP="$P/$G-macos/$TITLE.app"
        [ -z "$NOTARIZED" ] || APP="$B/notary-$G/done/$TITLE.app"
        # (without the "._" files ditto makes of the Mac's own marks: a program other than Finder unpacks them into the app,
        # which breaks its signature, and macOS calls it damaged. So it is taken out again with one such, and looked at)
        ditto -c -k --norsrc --noextattr --noqtn --keepParent "$APP" "$DIST/$FILE-macOS.zip"
        rm -rf "${B:?}/unpacked"
        mkdir "$B/unpacked"
        unzip -q "$DIST/$FILE-macOS.zip" -d "$B/unpacked"
        codesign --verify --deep --strict "$B/unpacked/$TITLE.app"
        [ -z "$NOTARIZED" ] || spctl --assess --type execute "$B/unpacked/$TITLE.app"
        rm -rf "${B:?}/unpacked"
    fi
    if want windows; then
        drop Windows.zip
        (cd "$P/$G-windows" && zip -qrX "$DIST/$FILE-Windows.zip" "$TITLE")
    fi
    if want linux; then
        for ARCH in x86_64 arm64; do
            drop Linux-$ARCH.tar.gz
            COPYFILE_DISABLE=1 tar --no-xattrs --uid 0 --gid 0 --uname root --gname root -czf "$DIST/$FILE-Linux-$ARCH.tar.gz" \
                -C "$P/$G-linux-$ARCH" "$TITLE"
        done
    fi
    if want ios; then
        drop iOS.ipa
        (cd "$P/$G-ios" && zip -qrX "$DIST/$FILE-iOS.ipa" Payload)
    fi
    if want android; then
        for ARCH in arm64 x86_64; do
            drop Android-$ARCH.apk
            cp "$P/$G-android/$ARCH.apk" "$DIST/$FILE-Android-$ARCH.apk"
        done
    fi
done
if [ -n "$ALL" ] && [ "$REV" != work ]; then echo "$REV" > "$DIST/REV"; else : > "$DIST/REV"; fi
if [ -n "$WHY" ]; then printf '%s' "$WHY" > "$DIST/NOT-READY"; else rm -f "$DIST/NOT-READY"; fi
ls -la "$DIST"
