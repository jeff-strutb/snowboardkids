# Snowboard Kids and Snowboard Kids 2: bit-exact decompilation

## Bring your classic game to a new generation

**Jeffrey Wilbur, Strut B, LLC** ·
[retro@strutb.com](mailto:retro@strutb.com)

If you hold the rights to a classic game, I would love to help it live
again. This repository shows the ground such a return is built on: I take
a shipped cartridge back to readable, commented source that rebuilds the
original ROM byte for byte. Here the C goes further: fed to the compiler the
game was made with, it gives back the original's own machine code, for every
routine of both games. From there that source can run natively on today's
hardware, with no emulation of any processor, as my Aladdin, Stunt Race FX
and Top Gear Rally remasters do, and as
[the first](#the-native-game-snowboard-kids-remastered) and
[the second](#the-native-game-snowboard-kids-2-remastered) of these games now do
here, all without losing the game your players remember.

- **Preserve** it: source you own and can read, maintain and build on,
  recovered from the code that shipped, checked against the original at
  every step.
- **Remaster** it: modern frame rates, screens and controls, on the
  platforms your audience plays on today, with the feel of the original
  intact.
- **Reach new players**, and give your longtime fans the version they
  always pictured.

If you have a game you would like to see again, write to me at
[retro@strutb.com](mailto:retro@strutb.com).

## Snowboard Kids

**Started December 21, 2026; every routine decompiled and certified December
22, 2026.** Every routine the code map finds in *Snowboard Kids* (USA) is
filed as assembly and typed C. M1 and M2 both stand at 100%: all 1,890
routines are byte exact. The game is decompiled twice, to one standard:

| | Decompilation | Exact when |
|---|---|---|
| **ASM** | symbolic, commented MIPS assembly | it is put back together to the original: the whole ROM rebuilt with 0 differing bytes |
| **C** | readable, typed, documented C per routine | the original compiler turns it into the original's bytes, or it is shown to do what the original does |

It is done when every routine of the game's own code is decompiled to both,
code nothing reaches included ([the standard](docs/sbk/STANDARD.md)).

The native game, **Snowboard Kids Remastered**, is made from that C and runs on
macOS, Windows and Linux with no emulation
([below](#the-native-game-snowboard-kids-remastered)).

## Play them: Snowboard Kids Builder

[Snowboard Kids Builder](https://github.com/jeff-strutb/snowboardkids/releases) makes either native
game for your devices from your own cartridge ROM. It is an app of a few clicks: choose the game,
what to build it for, and your ROM.

| The Builder on | builds for |
|---|---|
| macOS | the Mac, the iPhone and iPad, Android |
| Windows | Windows, Android |
| Linux, x86-64 or ARM | Linux on either processor, Android |

Android's build is for ARM, as nearly every phone is, or for x86-64, whichever computer the Builder runs on.

There is no game data in it: the ROM is yours, it is checked by its MD5, and the finished game does
not need it any more. What each system needs, how a phone's build is signed, and how the Builder is
made: [builder/README.md](builder/README.md).

## The native game: Snowboard Kids Remastered

https://github.com/user-attachments/assets/218d2b92-5acf-47ce-83fc-63e6c759fe5a

https://github.com/user-attachments/assets/fccc1d07-516e-4bce-9486-afdb62926a28

[`native/sbk1`](native/sbk1/PORT.md) is the whole first game as a native 64-bit
program: every course, the skill games, time attack, the board shop, the
lessons, one to four players, saves and sound, in C ported by hand from the
decompiled source. No processor instructions run, and there is no imitated
memory, display processor, sound processor or operating system. The game's own
logic is the original's; everything below is added round it.

| ![The title, with the riders in front of the slope](docs/sbk/native/shots/title.png)<br>The title | ![The nine courses, Ninja Land chosen](docs/sbk/native/shots/courses.png)<br>Course select |
|---|---|
| ![Four riders on the line under the start banner](docs/sbk/native/shots/rookie.png)<br>Rookie Mt. | ![A rider among cherry trees and lanterns](docs/sbk/native/shots/ninja.png)<br>Ninja Land |
| ![Riders on their way down toward a low sun](docs/sbk/native/shots/sunset.png)<br>Sunset Rock | ![Four views of the start in one window](docs/sbk/native/shots/four-players.png)<br>Four players: Silver Mt. |

The window's shape sets how much of the game is seen. This is 21:9:

![Grass Valley in a very wide window, the farm and its pond in view](docs/sbk/native/shots/ultrawide.png)

*Pictures the native game drew on Metal, run without a window on December 22,
2026: 16:9 at 1280 x 720, the last at 2560 x 1080 and scaled down. They were taken
in recorded runs, which step 30 times a second as the original does.*

### What it adds

- **A true 60 Hz tick.** The original steps 30 times a second. Every speed,
  count, decay and chance in the source was gone through so that the game keeps
  its pace at 60.
- **Pictures at the display's refresh rate.** Each is blended between the last
  two ticks. There is no other limit.
- **The window's own pixels.** Everything is drawn at the window's resolution,
  with four samples to each pixel, not at the console's.
- **Any window, any shape.** A wider or taller window shows more of the course,
  never a stretched one. The race display moves out with the window's edges, for
  one to four players. The game opens again at the size it was left.
- **Controllers.** Up to four, in the order they were connected; each keeps its
  player until it is unplugged. When one comes or goes, the screen says whose is
  whose for three seconds. The keyboard is player 1, and player 2 while there is
  no second controller.
- **A pause menu,** opened with Start in a race, and anywhere with Escape or a
  controller's View button. It changes the keys and buttons of each of the four
  players, named by what they do, and has the default controls, full screen, an FPS
  counter, and the ways to the title and out of the game. The game's own texts then
  name what was set: "PUSH ENTER KEY" where the cartridge says "PUSH START BUTTON".
- **Rumble and Controller Paks for everyone.** Each player has both at once, with
  nothing to swap.
- **macOS (Metal), Windows (Direct3D 12, or Direct3D 11 without it) and Linux
  (Vulkan)** from one source.

### Not done

- **Testing by hand.** The game has been run and compared by machine, not played
  through.
- **Controllers and rumble** have been tried with virtual controllers, not yet
  with a real one.
- **Sound** has been checked in recordings, not by ear in play.
- **Platforms:** Windows has been run in a virtual machine on an AMD graphics
  card, with both versions of Direct3D. Linux has been run in a virtual machine
  whose Vulkan is passed on to Direct3D, not yet on a Linux graphics driver. On
  ARM Linux it has been run without a window alone, and the x86-64 Android build
  not yet on a device. The
  macOS game has been run without showing its window. Nvidia and Intel graphics
  and Windows 10 have not been tried.
- **At 60 ticks a few movements are not quite the original's:** springs throw a
  rider about 3% less high, and flights off an edge are about 7% longer.

### Building it from source

[Snowboard Kids Builder](#play-them-snowboard-kids-builder) does this without any tools. From source, the build takes the game's data from your own ROM of Snowboard Kids (USA) and puts
it inside the program. The ROM is not needed after that, and none of its data is
ever committed.

```sh
native/sbk1/package_app.sh --rom "your ROM.z64"        # build/native/sbk1/macos-metal/Snowboard Kids.app
native/sbk1/package_linux.sh --rom "your ROM.z64"      # build/native/sbk1/linux-vulkan/Snowboard Kids/ (--arch arm64: linux-arm64-vulkan/)
native/sbk1/package_windows.sh --rom "your ROM.z64"    # build/native/sbk1/windows-d3d/Snowboard Kids/
```

It needs `clang` and a Python 3 with `libclang` (set `PYTHON` to it). Windows is
built with mingw-w64. Windows and Linux also need SDL 3, and Linux built on another
system a sysroot: both are looked for in
[Boss Rally's](https://github.com/jeff-strutb/brally) `tools/toolchains`, in a
checkout beside this one, or where `SBK_TOOLCHAINS` says; the `setup.sh` in its
`linux` and `windows` folders makes them. Linux for ARM is built against an
Ubuntu 22.04 (arm64) root with its development packages, at `~/jammy-sysroot-arm64`
or where `LINUX_ARM_SYSROOT` says. All keys and the save folder are in the
`README.txt` beside the Windows and Linux games.

| | Controller | Keyboard, player 1 |
|---|---|---|
| Steer | left stick | arrows |
| A | A | X |
| B | X or B | Z |
| Z | either trigger | Space or C |
| Start | menu | Return |
| L, R | bumpers | Q, E |
| C buttons | right stick, Y | W, A, S, D |
| Pause menu | View | Escape |

### Checks

- **Against the original.** The port, set to the original's 30 steps a second, was
  run in step with the ROM on 32 recorded runs: every course, two to four players,
  the skill games, time attack with its ghost, the shop, the lessons, saving, the
  rewards, and random buttons. The game's state was compared after every frame,
  and all 368,965 frames are the same. Between them they run 1,730 of the game's
  1,890 routines.
- **At 60.** Every course was raced to its end, and the times and movements were
  measured against the same races at 30.
- **Between renderers.** Direct3D 12, Direct3D 11 and Vulkan were compared with
  Metal, picture by picture.
- **For bad memory use.** All 32 runs, and 40 more with random buttons, were made in a
  build that checks each memory access and undefined operation.

How the port is made, and its switches for testing:
[native/sbk1/PORT.md](native/sbk1/PORT.md).

## Snowboard Kids 2

The native game, **Snowboard Kids 2 Remastered**, is made from its C and runs on
macOS, Windows and Linux with no emulation
([below](#the-native-game-snowboard-kids-2-remastered)).

**Started and finished December 22, 2026.** The sequel is decompiled the same
way, to [the same standard](docs/sbk2/STANDARD.md), beside the first game.
Every routine of the game's own code is filed as assembly and as typed C. M1
and M2 both stand at 100%: all 2,795 routines are byte exact, and the assembly
rebuilds the 16 MB ROM with 0 differing bytes.

- **Another compiler.** The first game was built with SGI's IDO 5.3, this one
  with GCC 2.7.2 for the Nintendo 64
  ([docs/sbk2/COMPILER.md](docs/sbk2/COMPILER.md)). None of the first game's
  compiled code occurs in it, so its C is written from its own code; what
  carries over is the layout of things, the methods and the tools.
- **Overlays.** One main program stays in memory, and 21 smaller ones are
  loaded over each other when a race, a menu or a course needs them. The tools
  tell them apart by the second byte of an address: `820B00C0` is the address
  `800B00C0` in the second overlay.

<!-- sbk2-progress:start -->
**M1 100.0%, M2 100.0%** of 617,768 B of the game's code, code nothing reaches included; byte exact alone, named or not: 100.0%.

```
M1          C certified, byte exact or behaviour exact
    ████████████████████████████████████████  100.0%   617,768 / 617,768 B, 2,795 of 2,795 routines
Byte exact  the compiler gives back the original's words
    ████████████████████████████████████████  100.0%   617,768 / 617,768 B, 2,795 of 2,795 routines
M2          byte exact, every name in place, assembly in the build
    ████████████████████████████████████████  100.0%   617,768 / 617,768 B, 2,795 of 2,795 routines
```

![Progress of the whole game and by area](docs/sbk2/progress.svg)

![Every routine by area, coloured by status](docs/sbk2/progress-map.svg)

Every box is one routine, sized by its code bytes and grouped by area: blue M2, light blue byte exact with names missing, green behaviour exact, amber C written but not certified, grey to do. Hover a box for its name and place.

| | |
|---|---|
| ROM image rebuilt from the assembly | 0 differing bytes |
| Bytes of it that came from assembled code | 684,332; the other 16,092,884 are data, from your ROM |
| Instructions the assembler could not spell, kept as `.word` | 0 |
| Routines byte exact | 2,795 of 2,795 |
| Routines behaviour exact, not byte exact | 0 |
| C written, neither proof yet | 0 routines, 0 B |

Percentages are rounded down. Written C counts in neither M1 nor M2 until it is certified. Nintendo's library is assembled but not counted. Generated by `tools/sbk2/progress.py`.
<!-- sbk2-progress:end -->

<!-- sbk2-progress-detail:start -->
| Area | Routines | Code | Written, not certified | Behaviour exact | Byte exact | M1 | M2 |
|---|--:|--:|--:|--:|--:|---|---|
| Menu | 1,207 | 222,540 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 222,540 B | `████████████` 100.0%: 222,540 B | `████████████` 100.0%: 222,540 B |
| Rider | 359 | 104,024 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 104,024 B | `████████████` 100.0%: 104,024 B | `████████████` 100.0%: 104,024 B |
| Draw | 252 | 89,204 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 89,204 B | `████████████` 100.0%: 89,204 B | `████████████` 100.0%: 89,204 B |
| Course | 231 | 55,712 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 55,712 B | `████████████` 100.0%: 55,712 B | `████████████` 100.0%: 55,712 B |
| Weapon | 209 | 44,340 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 44,340 B | `████████████` 100.0%: 44,340 B | `████████████` 100.0%: 44,340 B |
| Race | 170 | 39,140 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 39,140 B | `████████████` 100.0%: 39,140 B | `████████████` 100.0%: 39,140 B |
| Sound | 173 | 27,400 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 27,400 B | `████████████` 100.0%: 27,400 B | `████████████` 100.0%: 27,400 B |
| System | 135 | 20,444 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 20,444 B | `████████████` 100.0%: 20,444 B | `████████████` 100.0%: 20,444 B |
| Math | 38 | 12,260 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 12,260 B | `████████████` 100.0%: 12,260 B | `████████████` 100.0%: 12,260 B |
| Save | 21 | 2,704 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 2,704 B | `████████████` 100.0%: 2,704 B | `████████████` 100.0%: 2,704 B |
| **All** | 2,795 | 617,768 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 617,768 B | `████████████` 100.0%: 617,768 B | `████████████` 100.0%: 617,768 B |
<!-- sbk2-progress-detail:end -->

The same commands as for the first game, under `tools/sbk2/`, measure and
check it, and `tools/sbk2/search.py` looks for the wording of a routine that is
nearly exact. [docs/sbk2/WRITING.md](docs/sbk2/WRITING.md) lists what each kind of
difference from the original turned out to mean. The ROM goes to `references/Snowboard Kids 2 (USA).z64`
(16,777,216 bytes, SHA-1 `5ce896fd64276948bc2b8cccd8cd51c25a9f32aa`).
`./setup.sh rom2` and `./setup.sh compiler2` check the ROM and the compiler.

## The native game: Snowboard Kids 2 Remastered

[`native/sbk2`](native/sbk2/PORT.md) is the whole second game as a native 64-bit
program: the story, the town, races, bosses, battles for up to four players, the
shops, the lesson, saves and sound, in about 85,000 lines of C ported by hand from
the decompiled source. No processor instructions run, and there is no imitated
memory, display processor, sound processor or operating system. The game's own
logic is the original's; everything below is added round it.

| ![The title, with the riders in the snow](docs/sbk2/native/shots/title.png)<br>The title | ![The town square with its school and shops](docs/sbk2/native/shots/town.png)<br>The town |
|---|---|
| ![A rider crossing the sea floor between corals](docs/sbk2/native/shots/turtle-island.png)<br>Turtle Island, under water | ![Four riders at the start line in a giant room](docs/sbk2/native/shots/wendys-house.png)<br>Wendy's House |
| ![The start of a race against a dinosaur at night](docs/sbk2/native/shots/dinosaur.png)<br>A boss: the dinosaur of Crazy Jungle | ![Four views of a race in one window](docs/sbk2/native/shots/four-players.png)<br>Four players: Linda's Castle |

The window's shape sets how much of the game is seen. This is 21:9:

![The beach of Turtle Island in a very wide window, green cliffs ahead](docs/sbk2/native/shots/ultrawide.png)

And this is a phone's, with its touch controls, on its side and upright:

![A race on a phone: a joystick at the left, at the right a green button with an arrow and a red and a blue one with a parachute and ghosts](docs/sbk2/native/shots/phone.png)

<img src="docs/sbk2/native/shots/phone-upright.png" width="300" alt="The same course on a phone held upright, the rider in the air and a hand on the green button">

*Pictures the native game drew on Metal, run without a window on December 22,
2026: 16:9 at 1280 x 720, the wide one at 2560 x 1080 and scaled down, the phone's at 1278 x 590 and 590 x 1278,
with an item and shots put in the rider's hands for the first. But for the
title and the phone they were taken in recorded runs, which step 30 times a second as the
original does.*

### What it adds

- **A true 60 Hz tick.** The original steps 30 times a second. Its counts, speeds
  and decays were gone through so that the game keeps its pace at 60.
- **Pictures at the display's refresh rate.** Each is blended between the last
  two ticks. There is no other limit.
- **The window's own pixels.** Everything is drawn at the window's resolution,
  not at the console's.
- **Any window, any shape.** A wider or taller window shows more of the course,
  never a stretched one, and the whole course is seen into the distance. The race
  display moves out with the window's edges, for one to four players.
- **Controllers.** Up to four, in the order they were connected; each keeps its
  player until it is unplugged. When one comes or goes, the screen says whose is
  whose for three seconds. The keyboard is player 1 too, and player 2 while there
  is no second controller.
- **A pause menu** at any time, with Start in a race, Escape or a controller's View. It changes
  the keys and buttons of each of the four players, named by what they do: Jump, Shoot, Use
  Item. It also has the default controls, full screen, an FPS counter and the ways out, to the
  title or out of the game. On a phone or a tablet the controls are there while a controller is
  attached. Where the game's texts name A, B, Z or R, they name your own key or button for it.
- **Rumble and Controller Paks for everyone.** Each player has both at once, with
  nothing to swap.
- **Upright or on its side.** A phone or a tablet can be held either way and turned while
  you play. Upright the race is seen from a little nearer and its buttons have places of their own.
- **Touch.** On a phone or a tablet you tap what you want in the menus, or swipe, and a
  button in the corner goes back. In a race there is a joystick and three buttons: hold
  the green one to crouch and let go to jump, the red one shoots and the blue one uses
  the item. The last two show the very thing you hold and
  are faded while you hold none. All of them are drawn in the game's own style, after
  its round snowman badges, its 1P to 4P tiles and the colours of its race lettering. Tricks are the joystick's: hold it over as you let go of
  the jump to spin, or press the jump, which shows a hand in the air, and push it to grab the board.
  The game's texts speak of taps and of these buttons.
- **macOS, iOS (Metal), Windows (Direct3D 12, or Direct3D 11 without it), Linux and
  Android (Vulkan)** from one source.

### Not done

- **Testing by hand.** The game has been run and compared by machine, not played
  through. Winning the story's race on six of the courses, the title's codes and
  the retry after a failed save have not been reached.
- **Controllers and rumble** have been tried with virtual controllers, not yet
  with a real one.
- **Sound** has been checked in recordings, not by ear in play.
- **Platforms:** Linux has been run in a virtual machine whose Vulkan is passed on
  to Direct3D, and on a software driver, not yet on a Linux graphics driver.
  On ARM Linux it has been run without a window alone, and the x86-64 Android build
  not yet on a device.
  iOS and Android have been run in a simulator and an emulator, not yet on a phone.
- **Known faults:** upright seams show in the night sky of Crazy Jungle. In very
  wide windows some scenery ends in view, such as one side of the room in Wendy's
  House and the ground of the town.

### Building it from source

[Snowboard Kids Builder](#play-them-snowboard-kids-builder) does this without any tools. From source, the build takes the game's data from your own ROM of Snowboard Kids 2 (USA) and
puts it inside the program. The ROM is not needed after that, and none of its data
is ever committed.

```sh
native/sbk2/package_app.sh --rom "your ROM.z64"        # build/native/sbk2/macos-metal/Snowboard Kids 2.app
native/sbk2/package_linux.sh --rom "your ROM.z64"      # build/native/sbk2/linux-vulkan/Snowboard Kids 2/ (--arch arm64: linux-arm64-vulkan/)
native/sbk2/package_windows.sh --rom "your ROM.z64"    # build/native/sbk2/windows-d3d/Snowboard Kids 2/
native/sbk2/package_ios.sh --rom "your ROM.z64"        # build/native/sbk2/ios-metal/Snowboard Kids 2.ipa, and one for the simulator
native/sbk2/package_android.sh --rom "your ROM.z64"    # build/native/sbk2/android-vulkan/Snowboard Kids 2.apk (--arch x86_64: android-x86_64-vulkan/)
```

It needs the same tools as the first game's build, looked for in the same places: `clang`, a
Python 3 with `libclang`, mingw-w64 for Windows, SDL 3 for Windows and Linux, and
a sysroot for Linux built on another system. The iOS build needs Xcode, and a signature of
your own before a device takes it; the Android build needs the Android SDK with its NDK and a JDK.

| | Controller | Keyboard, player 1 |
|---|---|---|
| Steer | left stick | arrows |
| A: jump, choose | A | X |
| B: use an item, go back | X or B | Z |
| Z: shoot | either trigger | Space or C |
| R: look back | right bumper | E |
| Start: pause a race | menu | Return |
| Pause menu, anywhere | view | Escape |
| C buttons: tricks in the air | right stick, Y | W, A, S, D |
| Full screen | | F11 or Alt+Enter; Control-Command-F on a Mac |

### Checks

- **Against the original.** The port, set to the original's 30 steps a second, is
  run in step with the ROM on recorded runs, and the game's state is compared after
  every step. 25 runs are the same to their last step, 282,075 steps in all: the
  story's races and bosses, the lesson, the trick game and the other extra games,
  the town's houses, the options and the title's demo races.
  The five battles and one scene of the town differ in ways that change nothing in play. The
  console leaves out a picture now and then when it is busy, so what flickers with every
  picture is one step off after that; a few counters start from whatever was in its memory;
  and two riders who race round the town keep their memory seven steps longer here, because the
  original still read it after giving it back.
- **Sound.** All 33 songs and 312 effects send the synthesizer what the original's
  player sends, and the macOS, Windows and Linux builds give the same sound.
- **Between renderers.** Pictures drawn on Direct3D 12, Direct3D 11 and Vulkan are
  within 0.13% of Metal's.
- **For bad memory use.** All 16 courses, all 38 cutscenes, the shops, battles and
  saves, and the touch controls with fingers at random, were run in a build that checks
  each memory access and undefined operation.

How the port is made, and its switches for testing:
[native/sbk2/PORT.md](native/sbk2/PORT.md).

## License, and no claim to the game

**I claim no ownership whatsoever of the decompiled source code.**
*Snowboard Kids* and *Snowboard Kids 2*, their code and their assets belong to
their rights holders. The assembly and C in this repository are a
reconstruction of their work, recovered so that they rebuild the original
bytes, and the native game's C is made from it. It is not mine to own, license or give away, and nothing here says
otherwise. No game data ships in this repository: every build starts from your
own copy of the ROM.

This project exists for preservation and for love of these games, so that what
Racdym made for the Nintendo 64 can still be read, studied, built and
played long after the cartridges and hardware it shipped on are gone.

The work that is my own (the tools and the native game's platform code) is
dedicated to the public domain under
[CC0 1.0 Universal](LICENSE). Anyone may use it for any purpose, with no
permission or credit needed.

**Why CC0.** A preservation project should claim as little as possible. CC0
asserts nothing over the reconstructed game, and it gives everything that is
mine to the public domain, with a fallback licence for countries where
copyright cannot be waived outright. That fallback is why CC0 was chosen over
the Unlicense, which has the same intent but no fallback.

## The Decompilation Standard

The purpose of a decompilation, as opposed to a recompilation, is
preservation: recovering the game itself, as written, in a form that outlives
the original hardware and media. Playability and portability are welcome side
effects, not the direct goal. With a bit-exact decompilation, every function,
built with the original compiler, must reproduce the original machine code
byte for byte. A bit-exact match is 100% reliability that the source is
accurate to the original, ensuring preservation for future generations.

Both games were compiled from C, and their compilers are known: SGI's IDO 5.3
for the first, GCC 2.7.2 for the second. So byte exact is what each routine's C
aims for. Where the C does not get there, it must be shown to behave as the original does, and it is counted as that and
not as more.

## Project Purpose

A decompilation of *Snowboard Kids* and *Snowboard Kids 2* (Nintendo 64), each
in two forms. In assembly, every routine symbolic and commented, and the ROM rebuilt from it byte for
byte. In C, every routine rewritten as proper C, documented with what it does
and how, and filed by what it is for. Playability is a consequence, never a
reason to reorder the work.

## Game background

Racdym developed *Snowboard Kids* and Atlus published it, for the Nintendo 64:
in Japan in 1997 and in North America in 1998. It is a racing game for one to
four players. The riders pick up shots and items on the way down, use them on
each other, and take a lift back up for the next lap. *Snowboard Kids 2* followed
for the same console in 1999, by the same developer and publisher. It has a
town to walk about in, a story told between the races, and races against bosses.

The first game's cartridge holds 8 MB. The console's boot code copies one
block of the ROM into memory and starts it there. That block has all the code of the main
processor: the game, compiled from C by IDO 5.3 ([docs/sbk/COMPILER.md](docs/sbk/COMPILER.md)),
and Nintendo's library, compiled apart. Everything else in the ROM is data.

### Memory map of the first game

| Where it runs | Where it lies in the ROM | What |
|---|---|---|
| `80000400` | `001000` | Entry code: clears memory and starts the game |
| `80000450` to `800A0290` | `001050` to `0A0E90` | The game's code |
| `800A0290` to `800B0DD0` | `0A0E90` to `0B19D0` | Nintendo's library |
| `800B0DD0` to `800E29C0` | `0B19D0` to `0E35C0` | Code for the signal processor, and the program's data |
| `800E29C0` to `80160480` | not in the ROM | Memory the entry code clears |
| loaded when needed | `0E35C0` on | Data |

Data stays in your ROM: the build takes it from there.

### Memory map of the second game

Its cartridge holds 16 MB. Here too one block starts the game and stays, but
some of the code lies in overlays, which are loaded over each other.

| Where it runs | Where it lies in the ROM | What |
|---|---|---|
| `80000400` to `800750E0` | `001000` to `075CE0` | Entry code, and the game's code that stays in memory |
| `800750E0` to `800845F0` | `075CE0` to `0851F0` | Nintendo's library |
| `800845F0` to `8009F1F0` | `0851F0` to `09FDF0` | Code for the signal processor, and the program's data |
| `8009F1F0` to `800AFF30` | not in the ROM | Memory the entry code clears |
| `800AFF30` to `800BCC80` | `09FDF0` to `0B7E70` | Overlays: random numbers, the race, and one for each of 14 courses |
| `800B00C0` to `800BB8B0` | `1DA660` to `1E8900` | Overlays: choosing riders and players, the credits, the cutscenes |
| loaded when needed | the rest | Data |

## Two decompilations of each game

The games were compiled from C, so the right C fed to the original compiler
gives back the original bytes, and one source carries both proofs. The
assembly holds the whole ROM's code all the same, Nintendo's library included:

- **ASM, byte exact.** Symbolic, commented assembly that rebuilds the ROM byte
  for byte: every address a name, every routine with the same header as its C.
  Where the two disagree, the assembly and the original ROM are right.
- **C, byte exact.** Compiled with its game's compiler and flags, every word is
  the original's, and every call, address and literal is the original's too.
- **C, behaviour exact.** Where the words differ, the compiled C is run against
  the original's code from the same states and must do the same. No routine
  rests on this any more.

## Timing: behaviour exact

**Behaviour exact does not mean cycle exact.** The C states no instruction
time: how long the original's instructions took is an emulator's bookkeeping,
never part of the original source. Where the C is byte exact the question does
not arise, since the compiler gives back the very same instructions, and here
that is every routine. The assembly rebuilds the original's own bytes, so its timing is the
original's.

## Current Status of Snowboard Kids

**M1** is the code in routines whose C is certified, byte exact or behaviour
exact. **M2** is the code in routines whose C is byte exact and fully named,
and whose assembly is in the build with no differing byte. Both are measured
in bytes, never in routines, over every code byte of the game; Nintendo's
library is not in the count. The numbers and pictures below are a snapshot of
December 22, 2026; regenerate them in one step with
`python3 tools/sbk/progress.py`: do not hand-edit them.

<!-- progress:start -->
**M1 100.0%, M2 100.0%** of 654,412 B of the game's code, code nothing reaches included; byte exact alone, named or not: 100.0%.

```
M1          C certified, byte exact or behaviour exact
    ████████████████████████████████████████  100.0%   654,412 / 654,412 B, 1,890 of 1,890 routines
Byte exact  the compiler gives back the original's words
    ████████████████████████████████████████  100.0%   654,412 / 654,412 B, 1,890 of 1,890 routines
M2          byte exact, every name in place, assembly in the build
    ████████████████████████████████████████  100.0%   654,412 / 654,412 B, 1,890 of 1,890 routines
```

![Progress of the whole game and by area](docs/sbk/progress.svg)

![Every routine by area, coloured by status](docs/sbk/progress-map.svg)

Every box is one routine, sized by its code bytes and grouped by area: blue M2, light blue byte exact with names missing, green behaviour exact, amber C written but not certified, grey to do. Hover a box for its name and place.

| | |
|---|---|
| ROM image rebuilt from the assembly | 0 differing bytes |
| Bytes of it that came from assembled code | 725,856; the other 7,662,752 are data, from your ROM |
| Instructions the assembler could not spell, kept as `.word` | 0 |
| Routines byte exact | 1,890 of 1,890 |
| Routines behaviour exact, not byte exact | 0 |
| C written, neither proof yet | 0 routines, 0 B |
| Instructions the behaviour check ran, of those it certified | 3,819 of 3,819 |

Percentages are rounded down. Written C counts in neither M1 nor M2 until it is certified. Nintendo's library is assembled but not counted. Generated by `tools/sbk/progress.py`.
<!-- progress:end -->

Query the tree; do not trust a number in this file.

## More

- [native/sbk1/PORT.md](native/sbk1/PORT.md): the native game: how it is made,
  its rules, and its switches for testing.
- [native/sbk2/PORT.md](native/sbk2/PORT.md): the same for the second native game.
- [docs/sbk/STANDARD.md](docs/sbk/STANDARD.md): the standard: what each
  decompilation must do, and how it is certified.
- [docs/sbk/WRITING.md](docs/sbk/WRITING.md): how a routine is read, written,
  named, filed and checked.
- [docs/sbk/COMPILER.md](docs/sbk/COMPILER.md): the compiler, its flags, and
  the evidence for them.
- The same three for the second game: [STANDARD.md](docs/sbk2/STANDARD.md),
  [WRITING.md](docs/sbk2/WRITING.md) and [COMPILER.md](docs/sbk2/COMPILER.md).

## Snowboard Kids by area

**What the bars measure.** Bytes of code, not routines. The denominator is
every code byte of the game that the code map finds, with the code nothing is
known to reach. The areas are the directories under `src/sbk`.

<!-- progress-detail:start -->
| Area | Routines | Code | Written, not certified | Behaviour exact | Byte exact | M1 | M2 |
|---|--:|--:|--:|--:|--:|---|---|
| Menu | 877 | 250,900 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 250,900 B | `████████████` 100.0%: 250,900 B | `████████████` 100.0%: 250,900 B |
| Rider | 227 | 105,616 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 105,616 B | `████████████` 100.0%: 105,616 B | `████████████` 100.0%: 105,616 B |
| Race | 237 | 82,368 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 82,368 B | `████████████` 100.0%: 82,368 B | `████████████` 100.0%: 82,368 B |
| Course | 152 | 77,212 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 77,212 B | `████████████` 100.0%: 77,212 B | `████████████` 100.0%: 77,212 B |
| Draw | 84 | 50,088 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 50,088 B | `████████████` 100.0%: 50,088 B | `████████████` 100.0%: 50,088 B |
| Weapon | 86 | 39,244 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 39,244 B | `████████████` 100.0%: 39,244 B | `████████████` 100.0%: 39,244 B |
| Sound | 106 | 18,916 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 18,916 B | `████████████` 100.0%: 18,916 B | `████████████` 100.0%: 18,916 B |
| System | 78 | 16,572 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 16,572 B | `████████████` 100.0%: 16,572 B | `████████████` 100.0%: 16,572 B |
| Math | 28 | 6,024 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 6,024 B | `████████████` 100.0%: 6,024 B | `████████████` 100.0%: 6,024 B |
| Save | 4 | 5,060 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 5,060 B | `████████████` 100.0%: 5,060 B | `████████████` 100.0%: 5,060 B |
| Object | 11 | 2,412 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 2,412 B | `████████████` 100.0%: 2,412 B | `████████████` 100.0%: 2,412 B |
| **All** | 1,890 | 654,412 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 654,412 B | `████████████` 100.0%: 654,412 B | `████████████` 100.0%: 654,412 B |
<!-- progress-detail:end -->

### Commands

```bash
python3 tools/sbk/grade.py          # the C compiled and compared with the original, word for word
python3 tools/sbk/equiv.py          # the C that is not byte exact, if any, run against the original
python3 tools/sbk/equiv.py --plant 600 --self  # 600 routines broken on purpose; how many are noticed
python3 tools/sbk/asmgen.py         # the assembly written anew from the ROM, the names and the C's headers
python3 tools/sbk/build.py          # the ROM rebuilt from the assembly and compared
python3 tools/sbk/build.py --plant  # one operand changed on purpose; the comparison must notice
python3 tools/sbk/names.py left     # what still has no name
python3 tools/sbk/progress.py       # the blocks and pictures here, from what the runs measured
```

### How the C is verified

**Byte exact.** `grade.py` compiles each file with IDO 5.3 and compares every
word with the ROM, with every relocation resolved: a call must go where the
original calls, an address must be the original's, and strings, floats and
jump tables must hold what the original's hold.

**Behaviour exact.** Same input, same output, against the original's own code.
`equiv.py` runs the original's words and the compiled C from the same made-up
states, many for each routine, and compares:

- memory at the end;
- the result a caller reads;
- the calls made and what they are given;
- the writes to the hardware, in their order.

Any difference fails the routine. It is a test over many states, not a proof
over all of them, and of the faults planted by `--plant` about 3% go unnoticed.
A routine is certified only when every instruction of it ran, or was proven
impossible to reach. Every routine is byte exact today, so this is for C that
is changed later. [The standard](docs/sbk/STANDARD.md), section 6, has the whole of it.

### Keeping it that way

A routine is not done until it says what it does and how, and lives in the
file for what it is for. The pre-commit hook refuses an `@routine` without its
full header, a file named for an address, a raw address in the assembly and
any ROM data. Every commit and commit message also passes the provenance
check.

### Architecture

    src/sbk/                the C decompilation, by area, and the shared headers in include/
    asm/sbk/                the ASM decompilation, same areas and files, and Nintendo's library
    config/sbk/             the code map, names, the library's names, the compiler's checksums
    tools/sbk/              ROM reader, code map, type inference, grading, build, names, progress
    native/sbk1/            the native game: Snowboard Kids Remastered
    */sbk2/                 the same places for the second game
    tools/common/           the commit checks
    .githooks/              the hooks that run them
    docs/sbk/               the standard, the compiler, the pictures
    tools/toolchains/       the compiler (not tracked)
    references/             your ROM (not tracked)
    build/                  everything generated (not tracked)

### Building & Setup

- **`./setup.sh`**: checks the ROM, stages IDO 5.3 into `tools/toolchains/ido53`
  and verifies every file of it, installs the git hooks and looks for the
  assembler. Nothing is installed on the host. `./setup.sh rom`, `compiler`,
  `hooks` or `assembler` runs one part. The compiler is copied from
  `$IDO53_DIR`, or from a [brally](https://github.com/jeff-strutb/brally)
  checkout next to this one. Without either, take IDO 5.3 from the releases of
  decompals' [ido-static-recomp](https://github.com/decompals/ido-static-recomp).
- **`./setup.sh rom2`** and **`./setup.sh compiler2`** do the same for the second
  game. Its compiler comes from two releases of decompals,
  [mips-gcc-2.7.2](https://github.com/decompals/mips-gcc-2.7.2) and
  [mips-binutils-2.6](https://github.com/decompals/mips-binutils-2.6); unpack
  them and name the folders in `$KMCGCC_DIR` and `$BINUTILS26_DIR`.
- It needs Python 3, git, and LLVM's `llvm-mc` with the MIPS target.
- **`python3 tools/sbk/asmgen.py`**, then **`python3 tools/sbk/build.py`**:
  write the assembly and rebuild the ROM from it into `build/sbk/image.z64`.
  Data is taken from your ROM at build time, so the tree carries none of it. The
  same two under `tools/sbk2` do so for the second game.

### Reference ROM (you supply; not tracked in git)

```
references/Snowboard Kids (USA).z64
    SHA-1  1583bacc9046a360df8ea4d536942155247e154c     8,388,608 bytes
    MD5    eb31f4f9c1fe26a3a663f74e9790516e

references/Snowboard Kids 2 (USA).z64
    SHA-1  5ce896fd64276948bc2b8cccd8cd51c25a9f32aa    16,777,216 bytes
```

Both are big-endian (`.z64`). Every tool checks the SHA-1 and refuses any other
dump.
