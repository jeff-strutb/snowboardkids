# Snowboard Kids: the native port

The N64 game, decompiled byte exact in `src/sbk`, as a native 64-bit program. No part
of the console is emulated: there is no image of its memory, no model of its operating
system, no display processor's commands, no sound processor. The game's own C runs on
the host, on native records and pointers, and a thin platform layer gives it a window,
controllers, sound and files. Metal on the Mac, the iPhone and the iPad, Vulkan on Linux
and Android, Direct3D 12 on Windows with Direct3D 11 behind it.

1. **The original game first.** What it draws, plays and computes is what the cartridge
   does. The recorded demos and lessons replay the simulation, so its arithmetic is exact.
2. **The player's own ROM.** Nothing derived from the cartridge is committed. The ROM is
   converted once into the game's native data (the pack): by the build, which puts it into
   the program, or, in a release, by the game on its first launch (Releases, below).
3. **`src/sbk` is never edited for the port.** `src/` here is a fork of it
   (`tools/fork.py`, `src/FORKED-FROM`), ported by hand from there.

## Where things are

| | |
|---|---|
| `include/` | what every file shares: `sbk.h` (includes the rest), `types.h`, `gbi.h` (drawing commands), `records.h` (records several files share), `files.h` (the game's files and their records), `models.h` (the models' lists), `machine.h` (what the game asks of the platform), `functions.h` (generated: one prototype of every function), `player.h`, `save.h`, `frame.h` |
| `src/` | the game |
| `convert/` | the converter: cartridge data to native records, when the game is built, or on a release's first launch |
| `../setup/` | a release's first launch, both games': the player's ROM checked, the data made, the saves' folder, and the screens for it on each system |
| `platform/os` | the run, the pack, controllers, Controller Paks, files |
| `platform/gfx` | the drawer: runs a display list onto a renderer |
| `platform/render` | the renderers, behind `rdr.h` |
| `platform/audio` | sound out |
| `platform/host` | window, input, audio device, clock, files, network sockets of each system |
| `tools/` | `globals.py` (the game's data as native objects), `check.sh` (does it compile), build tools |
| `ios/`, `android/` | what those apps need beside the C: the iOS app's entry and Xcode project (made by xcodegen), Android's manifest |
| `icon/` | the app's icon for each system, made from `icon/art.jpg` by `tools/icons.py` (Android's is in `android/res`); the package scripts' `--icon` takes another |
| `tools/package_clean.sh` | what the package scripts put the program through: no function names, no folders of this machine; fails when one is left |
| `tools/hidden_window.m` | put into the Mac program: its window is made but never shown, for a test of the window's own path |
| `tools/box/` | `lockstep.py`: runs the original ROM and the port side by side on every script in `scripts/` and compares the game's state after each game frame, the menus' and rewards' figures with it (Python with numpy and libclang; build with `OUT=build/native/sbk1/lockstep` first). `play.py` records the scripts from `plans.py` |

Output goes to `build/native/sbk1/HOST-RENDER`.

## Data

**Variables.** Every variable the game declares `extern` and nobody defines is given a
native object by `tools/globals.py`, with the size and layout its declared type has on
the host. If the cartridge has a value for it (its address is below 0x800E29C0), the
converter fills the object from the cartridge (`platform/os/lift.c`): numbers in the
host's order, an address of the program as a pointer to the object or function there.
`globals.py` reads the declaration twice, as the console laid it out and as the host does.

- A record of **initialised** data keeps the cartridge's fields in their order and sizes.
  A pointer stays declared as a pointer to what it points at. Do not add, drop or
  reorder its fields. `Mtx`, `Vtx`, `Gfx` and `Vp` in such data are converted by type.
- A record of memory that starts out zero may be changed freely.
- All declarations of a variable agree in type and size, in every file.
- A variable marked `CONVERTED` has no counterpart of its kind on the cartridge; it gets
  storage and `convert/` sets it. A new variable of the port's own is an ordinary
  definition in the file that owns it.
- A constant value from the cartridge is never typed into the source.

**Files.** `FileLoad(FILE_X, slot)` puts a file's native record in a slot;
`MemoryAddress(loaded_blocks[slot])` is then the record: a `SpriteSheet`, `TileMapFile`,
`GroundFile`, `MotionFile`, `DemoInputs`. Files that come one per course, rider, demo, lesson or
song are `FILE_COURSE_0_GROUND + course` and so on. They are const: nothing in play writes
to a file. `MemoryTake` is for memory the game fills itself.

**Models.** A list is called by name (`gSPDisplayList(gfx_next++, snowman_dl)`) or through a
table of lists; it is a pointer. There are no segments. A list has its pictures bound in it.

**Pictures.** `const SbkImage *` and `const SbkPalette *`. `SpriteFind` and its like give
both. The loading macros in `gbi.h` keep their names and take these. A palette made for one
frame (lit, dimmed) is allocated with its colours from the frame's heap, and its `gen` is a
hash of its colours, so that the drawer knows it from the last one at that address. The
game's colours in a palette are RGBA8 (`sbk_rgba`); arithmetic that was done on 5-bit
channels is done on them (`sbk_c8to5`, `sbk_c5`) so the result is the same.

**Matrices.** `Mtx` is a plain 4 by 4 of 16.16, row by row, `m[3]` the place. Use
`MatrixMake`, `MatrixSetPlace`, `MatrixSetTurn` and so on (`draw/matrices.c`).

**Heaps.** `MatrixHeapAlloc` (what a display list points at, for one frame) and
`DrawQueueAlloc` (for this frame's notes) return `void *`, aligned to 16, and are larger
than the console's: nothing is left out for want of room.

## Objects, tasks, records

- An object's record starts with `OBJECT_HEAD(T)` and is followed by `OBJECT_FITS(T);`.
  `ObjectSetUpdate`, `ObjectMake...` and `DrawQueueAdd` take a routine with a record of its own.
- A file's own record of the running task starts with `TASK_HEAD` and is followed by
  `TASK_FITS(T);`; its fields come after the head in the order they had.
- Offsets in comments (`/* 0x1C */`) are the console's. Where a record now has another
  layout, take them out. **Padding (`u8 pad00[0x94]`) that stands for fields holding a
  pointer or a `Mtx` is wrong on the host**: declare the real record, once. A record two
  files use that holds a pointer is declared once, in `records.h` or a header of its area.
- `views[]` is `View`, `cameras[]`, `current_camera` and `view_now` are `Camera`
  (`records.h`); a file's local versions of these are gone and its field names must be theirs
  (`look` the world's turn and place, `eye`, `ear`, `target`).
- `scene_signal` is a number in every file.
- Records the menus share are in `include/menu.h`, the figures' in `include/figure.h`; a file
  that uses them includes them.

## The C

gnu17, 64-bit little-endian, `-fwrapv`. `s32` is `int`. `tools/check.sh FILE...` says whether
files compile; it takes seconds.

- No pointer in a number, ever; no `(s32)pointer`, no arithmetic on addresses as numbers. The
  compiler stops the plain cases, not a cast through `u64` or `uintptr_t`.
- No prototype of a game function in a `.c` file: `functions.h` has it. After changing a
  signature run `python3 tools/fork.py --protos` (safe to run while others do).
- Reading halves or bytes of a wider number through a cast pointer gives the wrong half
  here; find and rewrite it. So does a union of the two.
- A variable read before it is set got whatever the console's registers held; work out what
  that was from the code (`asm/sbk`, `src/sbk` build byte exact) and set it, or show it does
  not matter.
- Values shifted by 32 or more, or by a negative count: the console used the low 5 bits.
  A float out of range converted to an integer: spell out what the console gave.
- `s16`/`u8` parameters are cut to size by the callee's declaration, as before.
- An index past the end of an array that landed in the next variable is fixed to name it.
- What only served the console is taken out: caches, the scheduler, messages, segments,
  `unused` locals that shaped a stack frame.
- Comments stay as good as they were: plain statements of what the code does. A routine's
  header comment keeps its `@routine` line; correct what no longer holds.

## The run

`platform/os` starts the game on a thread of its own (`GameRun` in `system/main_thread.c`).
A game frame runs on every other retrace, 30 a second: `TaskRunFrame`, `SoundUpdate`,
`RumbleRun` for each pad, then the controllers are read for the next. `FrameBuild` builds
the display list and calls `MachineFrameDraw`, which keeps a copy of it; the pictures are
drawn on another thread (see The display). The mixer has its own thread; it and the game's calls into the sound share its state under
`MachineSoundLock`.

`snowboardkids --convert OUT` converts: `conv_models`, `sbk_lift`, `conv_program`,
`conv_sheets`, `conv_ground`, `conv_sounds`, then the pack is written
(`platform/os/pack.c`). The build runs it and links the game again with the pack inside.
The converter finds the pointers in the data by running twice, the second time in a process of
its own whose objects are somewhere else: what differs is a pointer.

## Releases

A release (`ROMDATA=ask`, `RELEASE=1` for the package scripts, `../../release/build.sh` for all of them) has no
data in it. `../setup/setup.h` explains its first launch. It converts in one run, in the game's own process: where
the pointers are was found when it was built and is in the program (`../setup/sites.py`), with the MD5 the result must
have. The converter's errors do not end the program there (`sbk_convert_stop`). A release has no code that starts another
program: SDL's calls for that are answered by the setup's own, which do nothing.

`--rom FILE` names the ROM beforehand and `--go` sets up without a window. A release keeps its saves beside the game
(`../setup/saves.c`), and any other build in the player's own folder of the system.

## The controllers

As Top Gear Rally Remastered has them, for four players instead of two.

- **Who has which.** Every game controller is a player, in the order they were connected
  (GameController on the Mac, SDL 3 on Windows and Linux). One keeps its place until it is
  pulled, and the next to come takes the first free place: in a race for four, one that is
  pulled does not hand the others another rider. Remastered moves its second up. The keyboard
  is player 1 too, and player 2 while there is no second game controller.
- **On the screen.** For three seconds after one comes or goes, each player's is named at the
  top left (`platform/os/controls.c`, drawn by `src/draw/controls_page.c`).
- **The pause menu** (`platform/os/controls.c`, drawn by `src/draw/controls_page.c`). Escape,
  or View on a game controller, opens and shuts it, anywhere; START opens it in a race, on the
  controls of the player who pressed it. Laid out as that of Snowboard Kids 2, in this game's
  own pictures, over the game out of focus. It shows one of the four players at a time: what
  he does (turn, jump, shoot, grab), each with his key or button. One that another control had
  is exchanged, and A, B and START are never left without. Under them are Resume, in a race
  Restart Race and Quit Race, Default Controls (the shown player's), Full Screen or Windowed, FPS
  Counter, Quit to Title (not at the title) and Quit Game; the two for the race and the last two
  ask first. The two for the race do what the cartridge's own pause does (`RaceLeave`,
  `src/race/race_frame.c`) and are there from the first look at the course to the goal, not in a
  demo or a lesson. Over the network there is no Restart Race, and only the host has
  Quit Race, which takes everyone back to the lobby. The others have Leave Game in its place: out of
  the network game, while the rest ride on. The keys, the buttons, the mouse and a
  finger work it, and none of them can be set to anything that would shut one out: Escape
  belongs to the menu. A telephone has no window and no Quit Game, and nothing to set unless a
  game controller is connected: only Resume, the two for the race, FPS Counter and Quit to Title. The game stands
  still under it to the tick, its last frame drawn again, and what is held when it shuts
  reaches the game only when it was let go; a race over the network goes on. Buttons are
  called what they are marked with on an Xbox, a PlayStation or a Nintendo controller. Kept in
  `keys.cfg` (`KEYS1`, `KEYS2`, `PAD1` to `PAD4`), which has the console pad's other inputs
  too. A script of console pads alone gets the cartridge's own pause, so that it can be
  compared with the original.
- **To the title** (`src/system/return_to_title.c`) from anywhere: what runs is stopped and
  the title begins as after the demo.
- **Texts.** Where the game's texts name a button ("PRESS A", "THE C BUTTONS"), they name what
  player 1 presses for it, a key or his controller's button by what he used last
  (`src/draw/text_buttons.c`). Not in a script without `key`, `controller` or `button` lines.
- **Motors.** On or off at full strength, the heavy one, as the Rumble Pak's.
- A script can bring game controllers, press keys and click for the menu (`platform/os/si.c`).

## The touch screen

As Top Gear Rally Remastered is played on a telephone (`platform/os/touch.c`; iOS and
Android).

- **Menus.** The picture itself is what is touched. Each menu says every tick what it has to
  tap, where, which button moves its cursor closer and which takes the line (`MachineTap`,
  `src/menu/tap_rows.c`), or that it does not heed that button yet, while its pictures slide
  in. A line that is tapped has the cursor at once, which the menu itself puts there (it asks
  `MachineTapGoes`; `TapRows` and `TapColumns` give back the line to be on), and then its button
  is pressed, so the menu does all it does for a pad. In a menu that does not put it there the
  cursor is walked, one press at a time. A swipe is one move, the list following the finger. Where there is nothing to
  choose a tap goes on.
- **How large the menus are.** The console's lines are a third to a half of a finger high on a
  telephone. Where the screen is touched they are drawn larger, a finger (50 points) from one to
  the next, as far as there is room, and what stands beside them moves aside
  (`src/draw/menu_room.c`). The menus know nothing of it: `gxZoom` has the drawer put the
  rectangles of a menu's draw elsewhere, and `MachineTap` puts the places to tap there too. A menu
  is found by its draw routine, in the table `menu_draws`; a new one needs a line there. Until a
  first picture was drawn the screen's size is not known, and all is as on the console. The
  network's lobby lays itself out (`LayFind` in `src/menu/net_lobby.c`): its buttons stand left of
  the cards, or upright below them.
- **The way back.** The arrow in the upper left corner is B, on every screen that B backs out
  of (`MachineTapBack`). There is never one in a race. Android's own Back does the same, and
  is START in a race.
- **Races.** A stick under the left thumb, where it lands; under the right one the jump (held
  the rider crouches, let go he jumps, pulled off it he takes hold of the board that way), the
  red button and the blue one. Those two show the weapon with its count and the item that the
  rider holds, with the panel's own pictures; with nothing to use they are faint
  (`PanelHoldsTell`, `MachineHolds`). The button at the top, or a tap with two fingers, is the
  pause. All of it is there from READY to the goal, and goes away while a game controller or a
  keyboard is used.
- **How they look.** As in the second game (`platform/os/touch_art.c`): round badges with a
  bright rim, a green one with an arrow for the jump, a joystick, tiles at the top. On them is
  what this game has: the shot game's snowman on the stick, and the panel's pictures of what is
  held, without their window. In the air the arrow is a hand, with a small arrow for each way
  to pull. A thread paints them as sharp as the screen, once its size is known.
- **Texts.** "PRESS A", "PRESS START" and the like speak of taps (`FingerWordsSay` in
  `src/draw/text_buttons.c`); "PRESS B TO CANCEL", a picture, is a text for the first player.
  The A button that goes down and up where a window waits is a blinking "TAP" (`GoOnDraw`).
  The others play on game controllers, and theirs stay.
- **One player.** On a telephone or a tablet nobody is asked how many play, and the screen is
  never split, whatever is plugged in (`MachineOnePlayer`, `src/menu/player_count.c`): others
  are met over the network.
- **For checks anywhere.** `SBK_TOUCH=1` makes any screen one that is touched, and so does a
  script with `touch` lines (`platform/os/si.c`); `SBK_SAFE="59 0 59 21"` is what lies under
  a camera or a bar, in units: left, top, right, bottom.

## Play over the local network

NETWORK, the title's fourth line: one machine hosts, up to three others find it and join, on
any of the five systems. In the lobby everyone takes a rider and a board and says READY; the
host chooses the course, and can start once all are ready. Each has his view over his whole screen; after the results all are in the lobby again.

- **Where.** `platform/host/net/host_net.c` is the sockets, one file for all systems.
  `platform/os/net.c` is all that is said between machines, on a thread of its own; its head
  tells how. The game sees `MachineNet...` (`include/machine.h`) and nothing of either. The
  screens are `src/menu/net_menu.c` and `net_lobby.c`, the race's part is `src/race/net_race.c`.
- **The way back.** B, the arrow in the corner, Escape and Backspace all lead back on every one of
  these screens, and each has a line for it that A and START take. `MachineKeysBack`, told every
  tick, is what makes Escape and Backspace B there, in place of the pause menu. The lobby asks
  first when others are in it.
- **A race is run by every machine**, from the same start, a tick only when all controllers for
  it are there (`NetRaceTick`, before `TaskRunFrame`). What a tick does may therefore go by
  nothing that is another on each machine: the time, the sound (`SongBusy`), the size of the
  window, whether a frame was drawn, the saved games, `net_rider`. What only draws, sounds or
  shakes asks `ShownHere(player)` or `RiderHere()`. Numbers at random are drawn by ticks alone.
  A change to what a tick does is a new `VERSION` in `net.c`: two that differ do not play.
- **All views are open everywhere** and one is visible, for the race asks what is in sight.
- **It is not paused.** START opens the pause menu for that player alone. The host has Quit
  Race there, which ends it for all in the same tick (`MachineNetRaceQuit`): everyone is in the
  lobby again. Quit to Title leaves the game. The
  computer rides on for one who has left or is lost (6 seconds without a word, or 10 in which
  his game stood still, as a telephone's does behind another app). When the host leaves the game it is
  over for all. Where the sums of two machines differ the race is stopped and says so.
- **The boards** are chosen on the game's own board menu, opened from the lobby (`NetFlowAfterLobby`)
  and leading back to it. While `net_board_choice` is set it has every board, whatever is saved
  (`BoardDesignHad`), each in its first design (`NetBoardDesign`). The hidden rider has three of his own, and
  nobody else can take those (`MachineNetBoard`). Everyone begins with the balanced one (`NET_BOARD`).
- **Ready.** Who changes his rider or goes to the boards is not ready any more, and after a
  race nobody is. The host is asked for it too.
- All riders and courses are open. Nothing of it is saved. With `SBK_TICK=30` the line is not there.
- **Systems.** UDP, ports 26197 to 26200. iOS and macOS ask the player whether the app may use
  the local network (`NSLocalNetworkUsageDescription`), Windows' firewall whether the game may
  be reached: a host has to allow it. Android has the permission `INTERNET`.
- **Without a network.** iPhones, iPads and Android's telephones (Android 10 or later) also find each
  other over Bluetooth Low Energy, in any mix, with nothing to pair. The host shows himself, who
  searches connects to him, and the same datagrams go through an L2CAP channel; a host heard on a
  network too is played with there. `platform/host/near.h` tells how; `host/net/near.c` keeps a slow
  link from filling up with old packets, `host/ios/near_ios.m` and `host/android/near_android.c`
  with `android/java/.../Near.java` are the systems' Bluetooth. Both systems ask the player first.
  Two of the same kind then go over to Wi-Fi without a router, by themselves: iPhones and iPads to
  Apple's peer to peer (`host/ios/near_wifi.m`), Android's to Wi-Fi Direct (`Direct.java`; the
  group's name and password go over Bluetooth, so nobody is asked). The two kinds do not meet, so
  a mixed group stays with Bluetooth, and so does a link whose Wi-Fi is not there or goes silent.
  The desktops do not have any of it. `SBK_NEAR_TEST=PORT` has headless runs on one machine play over a
  stand-in for it alone; two Android emulators have a Bluetooth between them.
- **For checks.** Several `--headless` runs on one machine find each other. `SBK_NET_ASK=A.B.C.D`
  asks that address too, `SBK_NET_PORT=27311` has other ports than a game that is played meanwhile, `SBK_NET_LOSS=10` loses 10 of 100 datagrams, `SBK_NET_LAG=20` holds
  each back 20 to 40 ms. In a script with `touch` lines take a shot before the first: until a
  picture was drawn there is no place to touch.

## The iPhone, the iPad and Android

`package_ios.sh` and `package_android.sh` build the apps; their heads say how.

- **iOS** (`platform/host/ios`, `ios/`; what it shares with the Mac in `platform/host/apple`).
  `--sim` is for the Simulator; `--team` signs for a device, and `--unsigned` leaves that to
  others. `simctl launch DEVICE com.strutb.snowboardkids --script FILE` runs a script there.
- **Android** (`platform/host/android`). The activity is native; only Bluetooth and Wi-Fi Direct are Java. The window
  may go at any time (another app, the lock): the renderer lets go of it before the system
  takes it away and goes on when the next one comes. `--debuggable` takes the program's options
  with the intent, separated by `|`: `am start -n com.strutb.snowboardkids/android.app.NativeActivity
  --es args "--script|FILE" --es env "SBK_STATS=1"`.
- Both stand still, silent, while they are not in front.
- Both are played upright or on the side, and turn with the device. Upright, the lens keeps the
  width it has on the console and shows more above and below; the buttons go to the edges.

## The display

The picture is drawn at the window's own pixels, with four samples to each, and fills a
window of any shape. A new size counts from the next picture on.

- **Views.** The lens opens with the shape of the window, or of a split view's share of it:
  wider or higher than the console's, never narrower, never stretched. The game itself
  still asks the console's view what is in sight, so races, random numbers and recorded runs
  do not depend on the window; what only the wider view shows is marked for it
  (`src/draw/in_sight.c`).
- **Flat things.** `src/draw` says in the list where they belong: `GX_SPACE` (the part of
  the screen that follows, and what kind it is), `GX_PLACE` (to a side, in the middle, over
  everything), `GX_SCROLL` (a background that goes on past its edges; its place is in quarter
  pixels, so that one that moves a pixel every 30th of a second goes half of one each tick).
  `GX_BLUR` puts all that is drawn so far out of focus, on the graphics card, for the pause
  menu.
  `gx_fills` is 0 when the console's picture is wanted, and then none of this has an effect.
- **Skies.** They are spheres of some hundred triangles with colours at their corners, which
  show as creases and points where more of them is seen. A list called with `gxSkyList` is
  drawn with a finer sphere of evened-out colours instead (`platform/gfx/sky.c`).
- **The ending.** Its strip and the names below each get their share of a higher window; the
  backdrops and the curtain go on to its edges (`src/menu/ending_fill.c`).
- **Close to the eye.** The console cut what is nearer than its near plane. In a picture that
  fills the window it is drawn up to the eye (`near_piece` in `platform/gfx/drawer.c`).
- **Between two game frames.** `platform/gfx/frames.c` keeps the last frames with copies of
  what may change (matrices, vertices, viewports), and finds each thing of a frame in the
  frame before by its `GX_MARK`: who drew it, and which of its things it is. The pictures
  thread draws one picture for each refresh of the display, everything blended between the
  two. What has no partner is shown as it is; nothing is blended over a cut of the camera
  or a gap. The retrace stays 60 a second by the clock, whatever the display does.
- **Pace** (`frame_at` in `platform/gfx/gfx.c`). A frame lasts as long as its tick, one
  retrace or two. The picture goes towards it from when it is there, and has reached it when
  the next is due; a change of the rate shows no jump. A display that takes one picture for
  each frame, as one of 60 does at 60 ticks, gets the frames themselves, each once, at once;
  as its rate is never quite the clock's, one is shown twice or left out now and then. The
  game never waits for a picture being drawn.

`display.cfg` in the save folder: `original 1` for the console's picture, 4 to 3 with its
border and bars; `tween 0` for each game frame as it is, with nothing between. The game
writes the window's size there (`window 1280 720`, in points) and whether it filled the screen
(`fullscreen 1`) when they have changed, and opens like that again; a scripted or headless
run neither reads nor writes them. `fps 1` shows the pictures drawn a second. (`host_window_was` and `host_window_state` in
`platform/host/host.h`.) The environment goes before it:

| | |
|---|---|
| `SBK_ORIGINAL=1`, `SBK_TWEEN=0` | the same two |
| `SBK_FULLSCREEN=1` or `0` | the window opens full screen, or does not, this once |
| `SBK_STATS=1` | each second: retraces, ticks, game frames, pictures, drawing time, and how long after a tick the pictures show it |
| `SBK_PACELOG=FILE` | each picture: the time and the moment of the game it shows, in retraces |
| `SBK_DISPLAY=60` | with the null host: as if a display took that many pictures a second |
| `SBK_SIZE=1920x1080`, `SBK_SCALE=3` | the size of a headless run's pictures |
| `SBK_TWEEN=1 SBK_TWEEN_K=0.5` | headless: pictures that far from the frame before to the last (otherwise a headless run never blends) |
| `SBK_NOACTIVATE=1` | the Mac's or Windows' window opens without coming to the front |
| `D3D_API=11` | Windows: Direct3D 11 (or 12) and no other; `D3D_DEBUG=1` its debug layer |
| `SBK_LOGFILE=FILE` | the log, with where a crash was. Without it: Windows `log.txt` in the save folder, Linux standard error |

## Sixty ticks a second

The console's game steps 30 times a second and this one 60 (`include/tick.h`, `GameRun`). A
second holds the same in both: speeds, heights and lengths of jumps, times, how long a
menu takes to slide in, how often a computer rider decides or a thing is made.

- **At 30 nothing changes.** With `SBK_TICK=30` every expression gives the console's value to
  the bit, random draws included, and the comparison with the cartridge (`tools/box`) stays
  identical. Every change is checked against it.
  A build that checks its own memory finds what that cannot, a table read past its end:
  `GFLAG="-g -fsanitize=address,undefined -fno-sanitize=alignment,function"
  LDFLAGS_SBK="-fsanitize=address,undefined" OUT=build/native/sbk1/asan`, and `lockstep.py
  --game` with it.
- **Added each frame:** `x += TickStep(d)`, for a place, a speed, a turn, a fade. Both the
  speed's gain and the place's go through it.
- **Counted in frames:** a timer starts at `TICKS(n)`, is compared with `TICKS(n)`, and counts
  ticks. An index into a table by frame is `FRAMES(count)`. A test like `(count & 3) == 0`,
  `count % 5 == 0` or `count == 7` that starts something must be true once, not in two ticks
  running: count in the console's frames, or add `&& TICK_WHOLE`.
- **A share taken or kept each frame** (`d >> 3`, `v - v / 16`, `v * 15 / 16`): `TickTake`,
  `TickKeep`.
- **Decisions, random draws, things made every so many frames** (snow behind a board, a
  computer rider's plan): only in `TICK_WHOLE`.
- **What a button starts** is answered in any tick; how long it was held is counted in ticks.
- **Impulses are not steps.** A speed set once (a jump, a hit, a boost) stays as it is.
- **Collisions** are tested every tick; what they do once is done once.
- **What waits for a value to be exactly 0** (a rider past the goal, for his speed) must get there:
  nothing that is given back for rounding may go to one who stands.
- **A row of ways of the stick** (`TrickRunFollow`) is judged in `TICK_WHOLE`, or the thumb has
  half the time.
- **An animation** moves on half a frame a tick; a pose between two is the mean of them where
  the format allows, else it changes every other tick.
- **A cosmetic thing that only hops from picture to picture** may step in `TICK_WHOLE` alone.
- **Recordings made at 30** (the opening, the demos, the lessons, a run on a console's pak) are
  played at 30 ticks (`TickSet(30)` when the scene is set up, `TickSet(60)` when it is left);
  the display blends their pictures like all others. What this game records, it records at 60.
- **Saved times** are in the console's unit, a 30th of a second.
