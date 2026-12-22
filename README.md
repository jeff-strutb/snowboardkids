# Snowboard Kids: bit-exact decompilation

## Bring your classic game to a new generation

**Jeffrey Wilbur, Strut B, LLC** ·
[retro@strutb.com](mailto:retro@strutb.com)

If you hold the rights to a classic game, I would love to help it live
again. This repository shows the ground such a return is built on: I take
a shipped cartridge back to readable, commented source that rebuilds the
original ROM byte for byte. Here the C goes further: fed to the compiler the
game was made with, it gives back the original's own machine code, for every
routine but one. From there that source can run natively on today's
hardware, with no emulation of any processor, as my Aladdin, Stunt Race FX
and Top Gear Rally remasters do, all without losing the game your players
remember.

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
filed as assembly and typed C. M1 stands at 100% and M2 at 99.4%: all
routines but one are byte exact. The last, `RiderJumpHoldAndSpring`, does what
the original does but compiles to one instruction more. The game is decompiled
twice, to one standard:

| | Decompilation | Exact when |
|---|---|---|
| **ASM** | symbolic, commented MIPS assembly | it is put back together to the original: the whole ROM rebuilt with 0 differing bytes |
| **C** | readable, typed, documented C per routine | the original compiler turns it into the original's bytes, or it is shown to do what the original does |

It is done when every routine of the game's own code is decompiled to both,
code nothing reaches included ([the standard](docs/sbk/STANDARD.md)).

## License, and no claim to the game

**I claim no ownership whatsoever of the decompiled source code.**
*Snowboard Kids*, its code and its assets belong to its rights holders. The
assembly and C in this repository are a reconstruction of their work,
recovered so that they rebuild the original bytes. It is not mine to own,
license or give away, and nothing here says otherwise. No game data ships in
this repository: every build starts from your own copy of the ROM.

This project exists for preservation and for love of this game, so that the
game Racdym made for the Nintendo 64 can still be read, studied, built and
played long after the cartridges and hardware it shipped on are gone.

The work that is my own (the tools) is dedicated to the public domain under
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

This game was compiled from C, and its compiler is known: SGI's IDO 5.3. So
byte exact is what each routine's C aims for. Where the C does not get there,
it must be shown to behave as the original does, and it is counted as that and
not as more.

## Project Purpose

A decompilation of *Snowboard Kids* (Nintendo 64) in two forms. In assembly,
every routine symbolic and commented, and the ROM rebuilt from it byte for
byte. In C, every routine rewritten as proper C, documented with what it does
and how, and filed by what it is for. Playability is a consequence, never a
reason to reorder the work.

## Game background

Racdym developed *Snowboard Kids* and Atlus published it, for the Nintendo 64:
in Japan in 1997 and in North America in 1998. It is a racing game for one to
four players. The riders pick up shots and items on the way down, use them on
each other, and take a lift back up for the next lap.

The cartridge holds 8 MB. The console's boot code copies one block of the ROM
into memory and starts it there. That block has all the code of the main
processor: the game, compiled from C by IDO 5.3 ([docs/sbk/COMPILER.md](docs/sbk/COMPILER.md)),
and Nintendo's library, compiled apart. Everything else in the ROM is data.

### Memory map

| Where it runs | Where it lies in the ROM | What |
|---|---|---|
| `80000400` | `001000` | Entry code: clears memory and starts the game |
| `80000450` to `800A0290` | `001050` to `0A0E90` | The game's code |
| `800A0290` to `800B0DD0` | `0A0E90` to `0B19D0` | Nintendo's library |
| `800B0DD0` to `800E29C0` | `0B19D0` to `0E35C0` | Code for the signal processor, and the program's data |
| `800E29C0` to `80160480` | not in the ROM | Memory the entry code clears |
| loaded when needed | `0E35C0` on | Data |

Data stays in your ROM: the build takes it from there.

## Two decompilations, one game

This game was compiled from C, so the right C fed to the original compiler
gives back the original bytes, and one source carries both proofs. The
assembly holds the whole ROM's code all the same, Nintendo's library and the
one routine whose C is not byte exact included:

- **ASM, byte exact.** Symbolic, commented assembly that rebuilds the ROM byte
  for byte: every address a name, every routine with the same header as its C.
  Where the two disagree, the assembly and the original ROM are right.
- **C, byte exact.** Compiled with IDO 5.3 and the game's flags, every word is
  the original's, and every call, address and literal is the original's too.
- **C, behaviour exact.** Where the words differ, the compiled C is run against
  the original's code from the same states and must do the same.

## Timing: behaviour exact

**Behaviour exact does not mean cycle exact.** The C states no instruction
time: how long the original's instructions took is an emulator's bookkeeping,
never part of the original source. Where the C is byte exact the question does
not arise, since the compiler gives back the very same instructions. The one
routine that is only behaviour exact runs at most one instruction more than
the original. The assembly rebuilds the original's own bytes, so its timing is the
original's.

## Current Status

**M1** is the code in routines whose C is certified, byte exact or behaviour
exact. **M2** is the code in routines whose C is byte exact and fully named,
and whose assembly is in the build with no differing byte. Both are measured
in bytes, never in routines, over every code byte of the game; Nintendo's
library is not in the count. The numbers and pictures below are a snapshot of
December 22, 2026; regenerate them in one step with
`python3 tools/sbk/progress.py`: do not hand-edit them.

<!-- progress:start -->
**M1 100.0%, M2 99.4%** of 654,412 B of the game's code, code nothing reaches included; byte exact alone, named or not: 99.4%.

```
M1          C certified, byte exact or behaviour exact
    ████████████████████████████████████████  100.0%   654,412 / 654,412 B, 1,890 of 1,890 routines
Byte exact  the compiler gives back the original's words
    ███████████████████████████████████████░   99.4%   650,728 / 654,412 B, 1,889 of 1,890 routines
M2          byte exact, every name in place, assembly in the build
    ███████████████████████████████████████░   99.4%   650,728 / 654,412 B, 1,889 of 1,890 routines
```

![Progress of the whole game and by area](docs/sbk/progress.svg)

![Every routine by area, coloured by status](docs/sbk/progress-map.svg)

Every box is one routine, sized by its code bytes and grouped by area: blue M2, light blue byte exact with names missing, green behaviour exact, amber C written but not certified, grey to do. Hover a box for its name and place.

| | |
|---|---|
| ROM image rebuilt from the assembly | 0 differing bytes |
| Bytes of it that came from assembled code | 725,856; the other 7,662,752 are data, from your ROM |
| Instructions the assembler could not spell, kept as `.word` | 0 |
| Routines byte exact | 1,889 of 1,890 |
| Routines behaviour exact, not byte exact | 1: `RiderJumpHoldAndSpring` |
| C written, neither proof yet | 0 routines, 0 B |
| Instructions the behaviour check ran, of those it certified | 3,819 of 3,819 |

Percentages are rounded down. Written C counts in neither M1 nor M2 until it is certified. Nintendo's library is assembled but not counted. Generated by `tools/sbk/progress.py`.
<!-- progress:end -->

Query the tree; do not trust a number in this file.

## More

- [docs/sbk/STANDARD.md](docs/sbk/STANDARD.md): the standard: what each
  decompilation must do, and how it is certified.
- [docs/sbk/WRITING.md](docs/sbk/WRITING.md): how a routine is read, written,
  named, filed and checked.
- [docs/sbk/COMPILER.md](docs/sbk/COMPILER.md): the compiler, its flags, and
  the evidence for them.

## Snowboard Kids decompilation

**What the bars measure.** Bytes of code, not routines. The denominator is
every code byte of the game that the code map finds, with the code nothing is
known to reach. The areas are the directories under `src/sbk`.

<!-- progress-detail:start -->
| Area | Routines | Code | Written, not certified | Behaviour exact | Byte exact | M1 | M2 |
|---|--:|--:|--:|--:|--:|---|---|
| Menu | 877 | 250,900 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 250,900 B | `████████████` 100.0%: 250,900 B | `████████████` 100.0%: 250,900 B |
| Rider | 227 | 105,616 B | 0.0%: 0 B | 3.4%: 3,684 B | 96.5%: 101,932 B | `████████████` 100.0%: 105,616 B | `███████████░` 96.5%: 101,932 B |
| Race | 237 | 82,368 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 82,368 B | `████████████` 100.0%: 82,368 B | `████████████` 100.0%: 82,368 B |
| Course | 152 | 77,212 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 77,212 B | `████████████` 100.0%: 77,212 B | `████████████` 100.0%: 77,212 B |
| Draw | 84 | 50,088 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 50,088 B | `████████████` 100.0%: 50,088 B | `████████████` 100.0%: 50,088 B |
| Weapon | 86 | 39,244 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 39,244 B | `████████████` 100.0%: 39,244 B | `████████████` 100.0%: 39,244 B |
| Sound | 106 | 18,916 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 18,916 B | `████████████` 100.0%: 18,916 B | `████████████` 100.0%: 18,916 B |
| System | 78 | 16,572 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 16,572 B | `████████████` 100.0%: 16,572 B | `████████████` 100.0%: 16,572 B |
| Math | 28 | 6,024 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 6,024 B | `████████████` 100.0%: 6,024 B | `████████████` 100.0%: 6,024 B |
| Save | 4 | 5,060 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 5,060 B | `████████████` 100.0%: 5,060 B | `████████████` 100.0%: 5,060 B |
| Object | 11 | 2,412 B | 0.0%: 0 B | 0.0%: 0 B | 100.0%: 2,412 B | `████████████` 100.0%: 2,412 B | `████████████` 100.0%: 2,412 B |
| **All** | 1,890 | 654,412 B | 0.0%: 0 B | 0.5%: 3,684 B | 99.4%: 650,728 B | `████████████` 100.0%: 654,412 B | `███████████░` 99.4%: 650,728 B |
<!-- progress-detail:end -->

### Commands

```bash
python3 tools/sbk/grade.py          # the C compiled and compared with the original, word for word
python3 tools/sbk/equiv.py --seed 2 # the C that is not byte exact, run against the original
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
impossible to reach. `RiderJumpHoldAndSpring` picks a computer rider's trick at
random, and the usual states miss one of them; those of `--seed 2` run them all.
[The standard](docs/sbk/STANDARD.md), section 6, has the whole of it.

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
- It needs Python 3, git, and LLVM's `llvm-mc` with the MIPS target.
- **`python3 tools/sbk/asmgen.py`**, then **`python3 tools/sbk/build.py`**:
  write the assembly and rebuild the ROM from it into `build/sbk/image.z64`.
  Data is taken from your ROM at build time, so the tree carries none of it.

### Reference ROM (you supply; not tracked in git)

```
references/Snowboard Kids (USA).z64
    SHA-1  1583bacc9046a360df8ea4d536942155247e154c     8,388,608 bytes
    MD5    eb31f4f9c1fe26a3a663f74e9790516e
```

It is big-endian (`.z64`). Every tool checks the SHA-1 and refuses any other
dump.
