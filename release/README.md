# The downloads

What is on the repository's Releases page: Snowboard Kids and Snowboard Kids 2, each finished, for each system, with none
of the cartridge's data in it. The first time a game is started it asks for the player's own ROM and makes its data from
it. No program is made on the player's machine, and the games start no other program.

| `SnowboardKids-…`, `SnowboardKids2-…` | for |
|---|---|
| `macOS.zip` | the app, Apple silicon and Intel, macOS 12 or later; signed with a Developer ID and notarized |
| `Windows.zip` | a folder with the game, x64, Windows 10 or later, Direct3D 12 or 11; not signed yet |
| `Linux-x86_64.tar.gz` | a folder with the game, Vulkan, glibc 2.31 or later, and the Steam Deck |
| `Linux-arm64.tar.gz` | the same for 64-bit ARM, glibc 2.35 or later |
| `iOS.ipa` | iPhone and iPad, iOS 15 or later (Snowboard Kids 2: 16); unsigned, for the player to sign |
| `Android-arm64.apk` | nearly every phone and tablet, Android 9 or later (Snowboard Kids 2: 8) with Vulkan |
| `Android-x86_64.apk` | the same for a 64-bit Intel or AMD processor |

On a phone or tablet the games are called SBK and SBK 2.

## The first launch

1. The ROM. The MD5 expected is shown above the file's own, and it goes on only when it is the right one: the USA's, in
   any of the three byte orders (`.z64`, `.v64`, `.n64`).

   | Game | ROM | MD5, in .z64 order |
   |---|---|---|
   | Snowboard Kids | Snowboard Kids (USA), 8 MB | `eb31f4f9c1fe26a3a663f74e9790516e` |
   | Snowboard Kids 2 | Snowboard Kids 2 (USA), 16 MB | `08e1152e9d9742e9bbf6c224b6958f2d` |
2. The data is made, in a few seconds, and checked against the MD5 the game was built with.
3. It says that the ROM can be archived or removed, and Play starts the game.

Every later start checks the data and goes straight to the game. A new version that wants the data in another form makes
it again from what the data folder keeps, and asks for nothing; so is data made again that was damaged.

| | the data | saves and settings |
|---|---|---|
| Windows, Linux | `data` beside the game | `saves` beside the game |
| macOS | `~/Library/Application Support/Snowboard Kids/data` | `Snowboard Kids Saves` beside the app |
| iPhone, iPad, Android | in the app's own storage, not in backups | in the app's own storage |

(Snowboard Kids 2's are named for it.) Neither is inside the Mac's app: a file written into it breaks its signature, and
an update replaces the app with all that is in it.

- **A new version** unpacked over the old one finds both where they are. In another place it copies them from the copy
  played last, the first time it starts, if that is still there. Where that is stands in a note in the player's own folder
  of the system.
- **Saves from up to 1.4**, which were in `%APPDATA%`, `~/.local/share` or `~/Library/Application Support`, are copied the
  first time, and stay there as they are.
- **Where the game's folder cannot be written**, saves are in that folder of the system as before, and the data is in
  `%LOCALAPPDATA%` or `~/.local/share`.
- **Deleting the game's folder deletes the saves.**

How it works: `native/setup/setup.h` and `native/setup/saves.c`.

## Making them

| path | what |
|---|---|
| `VERSION` | the version of both games. Android's version number comes from it, so it must never go down |
| `build.sh` | builds the downloads into `build/release/dist/` |
| `android_key.sh` | makes the key of the Android releases, once |
| `publish.sh` | builds and publishes them as a GitHub release |
| `check_payload.py` | proves that they hold none of either cartridge's data |
| `check_starts.py` | proves that nothing in them can start another program |

```sh
release/build.sh                 # all, from HEAD; or name some: sbk1 sbk2 macos windows linux ios android
release/publish.sh --dry-run     # the release notes and the files, nothing published
release/publish.sh               # tag vVERSION at HEAD (already pushed) and publish
```

It runs on a Mac, and builds from a commit (`REV`, default HEAD) and not from the files being worked on (`REV=work` tries
those). The head of `build.sh` says what it needs, your own two ROMs among it.

Two things are asked of whoever publishes:
- **Notarization.** Xcode signed in to the team's account (Settings, Accounts), and `NOTARIZE=1`, which `publish.sh` sets
  by itself. `build.sh` sends the apps through Xcode, so no password is kept for it.
- **The Android key.** Once: `release/android_key.sh`, which asks for a password, makes `~/sbk-android.keystore` and keeps
  the password in the keychain. Keep a copy of both somewhere else: an app is updated only by one with the same key.
  Neither belongs in the repository. (Another key: `KEYSTORE`, `KEY_ALIAS`, `KEYSTORE_PASS`.)

Without them the files are made all the same, `dist/NOT-READY` says what is missing, and `publish.sh` does not publish them.

The iPhone's app is not signed because a signature for other people's devices is the App Store's to give: a development
or ad hoc one names each device, and at most 100 of a kind in a year. `native/testflight.sh` is for testers.

## Without a hand on it

`--rom FILE` names the ROM beforehand, and `--go` sets up without a window and goes on to play. `SBK_DATADIR` is another
place for the data, `SBK_SAVEDIR` for the saves, and `SBK_HOMEDIR` for the player's own folder of the system.
`SBK_SNAPSHOT=1` makes the first launch's window go on by itself with a good ROM; on the Mac a folder's name there gets a
picture of each page.
