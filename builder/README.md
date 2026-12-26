# Snowboard Kids Builder

A native app for macOS, Windows and Linux that builds a game from the player's own copy of
it: Snowboard Kids (`native/sbk1`) or Snowboard Kids 2 (`native/sbk2`). It is for people who
want to play, not to compile: nothing else has to be installed. Nothing in it is game data.

1. Which game.
2. What to build for:

   | The Builder on | builds for |
   |---|---|
   | macOS | the Mac (`.app`), the iPhone and iPad (`.ipa`), Android (`.apk`) |
   | Windows | Windows (a folder with the game in it), Android (`.apk`) |
   | Linux, x86-64 or ARM | Linux on either processor (a folder with the game in it), Android (`.apk`) |

   Every one builds Android's for ARM or for x86-64, whatever it runs on itself.

3. The cartridge's ROM, and the folder to build into. The ROM is the USA's, in any of the
   three byte orders (`.z64`, `.v64`, `.n64`); the Builder shows the MD5 it expects and the
   file's own. One that does not match builds only after a warning the player accepts (Build
   Anyway), and only when it has the ROM's size.
4. The build: the code ships inside the Builder, the data comes from the ROM.
5. The result, with what to do with it, or the reason the build stopped. A build that failed
   or was cancelled leaves nothing in the folder. An earlier build is replaced after a
   question, and only one this Builder made: anything else of that name is left alone.

| Game | ROM | MD5, in .z64 order |
|---|---|---|
| Snowboard Kids | Snowboard Kids (USA), 8 MB | `eb31f4f9c1fe26a3a663f74e9790516e` |
| Snowboard Kids 2 | Snowboard Kids 2 (USA), 16 MB | `08e1152e9d9742e9bbf6c224b6958f2d` |

The finished game needs neither the ROM nor the Builder. Saves and settings are in the
player's own folder (Application Support on a Mac, `%APPDATA%` on Windows, `~/.local/share` on
Linux, the app's own on a phone), so a rebuild never touches them.

## What each needs

| | |
|---|---|
| The Builder, and the games it builds for the computer it runs on | macOS 12 or later, Apple silicon or Intel; 64-bit Windows 10 or later, Direct3D 12 or 11; Linux on x86-64 with glibc 2.31 or later, or on 64-bit ARM with glibc 2.35 or later, a Vulkan driver, and GTK 3 for the Builder |
| iPhone and iPad | iOS and iPadOS 15 or later (Snowboard Kids), 16 or later (Snowboard Kids 2) |
| Android | 64-bit ARM or x86-64, and Vulkan; Android 9 or later (Snowboard Kids), 8 or later (Snowboard Kids 2) |

On a phone or tablet the games are called SBK and SBK 2 under their icons.

### iPhone and iPad: signing

Where the Mac has a code-signing certificate and an unexpired provisioning profile made for
it, either for any app or for this one, the `.ipa` is signed with them, ready to install from
Xcode's Devices and Simulators or with Apple Configurator (`src/mac/ios_sign.sh`). Where it has not, the
Builder says so in red, and the `.ipa` is unsigned, for a tool such as AltStore or Sideloadly to
sign.

### Android: signing

Android installs only what is signed, and a newer build over an older one only when both have
the same key. So the first Android build makes a key of the player's own and every later one uses it:

| | |
|---|---|
| macOS | `~/Library/Application Support/Snowboard Kids Builder/android-signing-key.pem` |
| Windows | `%APPDATA%\Snowboard Kids Builder\android-signing-key.pem` |
| Linux | `~/.local/share/snowboard-kids-builder/android-signing-key.pem` |

The result page names the file and asks the player to keep it: with another key the game has to be
removed from the phone before a newer build goes on, and its saves go with it. A key that
cannot be read is an error, never replaced. `RB_ANDROID_KEY=FILE` names another place for it.

No Android tools are needed. The Builder ships each game's package without a signature, puts the
data into it and signs it itself (`src/core/apk.c`: APK Signature Scheme v2, ECDSA over P-256
with SHA-256, `src/core/sign.c`).

## How the data gets in

The games are built with `ROMDATA=file`: the program has none of the cartridge's data and reads it
from `sbkdata.bin`, beside it, or in an Android package's assets. The Builder writes the part of the
ROM that is data (no code) to a file in a work folder, runs the game for this computer there with
`--convert`, which makes `sbkdata.bin`, puts that into the build and deletes the work folder.

A phone's game cannot run on the computer, and does not have to. The file depends only on how the
game's objects are laid out, which is the same in every 64-bit build; each program carries a
hash of its layout and takes no other. `build.sh` stops unless they are all one, and the Builder checks
the file it made against that hash.

## Layout

| Path | What |
|---|---|
| `src/core/` | portable C: the checks and the build (`build.c`), the Android package and its signature (`apk.c`, `sign.c`), MD5, files and programs on each system (`util.c`), the build without a window (`cli.c`), what the pages say (`text.c`) |
| `src/mac/` | the AppKit front end, the app's Info.plist and `ios_sign.sh` |
| `src/win/` | the Win32 front end, its manifest and resources |
| `src/linux/` | the GTK 3 front end |
| `build.sh` | builds the Builders into `build/builder/dist/` |
| `release.sh` | builds and publishes them as a GitHub release |
| `check_payload.py` | proves that what is shipped has none of the games' data |
| `tools/` | for `build.sh`: what the core has to know of the games, the unsigned Android packages, the Windows icon |
| `icons/icon.svg` | the Builder's icon; the games' own come with them |
| `VERSION` | the version, MAJOR.MINOR: the games' too. It never goes down, or Android refuses the newer build |

## Building it

```sh
builder/build.sh                 # SnowboardKidsBuilder-VERSION-{macOS,Windows}.zip and -Linux-{x86_64,arm64}.AppImage
builder/build.sh linux           # one of them (macos, windows, linux)
builder/release.sh --dry-run     # the files and the release's notes, nothing published
builder/release.sh               # tag vVERSION at HEAD, which is pushed already, and publish
```

It runs on a Mac and builds the rest from there. It needs what the games' own builds need
([sbk1](../native/sbk1/PORT.md), [sbk2](../native/sbk2/PORT.md)), both ROMs in `references/`, and
`rsvg-convert`, `mksquashfs` and the two AppImage runtimes. The games are built from the last commit, in a
checkout of their own (`build/builder/tree`): changes that are not committed are not in them. `REV=`
names another commit. The Builder itself is built from the files as they are.

## Without a window

```sh
"Snowboard Kids Builder.app/Contents/MacOS/SnowboardKidsBuilder" --cli --game 2 --target android --rom FILE --dest DIR
```

The same on every system. `--game` is 1 or 2; `--target` is one of `mac`, `ios`, `windows`,
`linux-x86_64`, `linux-arm64`, `android-arm64` and `android-x86_64` that the system builds for, itself when none is
named; `linux` is Linux on the processor the Builder runs on, and `android` is `android-arm64`. `RB_BUILD_ANYWAY=1` builds from
a ROM that does not match. Without `--cli` the same arguments fill in the pages, and on Windows and
Linux `--build` starts the build. `RB_SNAPSHOT=DIR` walks through the pages and writes a picture of each to
DIR: on the Mac and Linux nothing is shown on the screen.
