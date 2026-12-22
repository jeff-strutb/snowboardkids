# The compiler

*Snowboard Kids* was compiled from C by SGI's IDO compiler, version 5.3. The
same compiler, rebuilt to run on today's machines, gives back the original's
words when it is fed the right source.

```
cc -c -non_shared -G 0 -O2 -mips1 -Wab,-r4300_mul -w -Xcpluscomm -Isrc/sbk/include FILE.c
```

| Flag | Why |
|---|---|
| `-O2` | the game's optimisation level |
| `-mips1` | the game's instruction set: the oldest one, with a gap after each load |
| `-Wab,-r4300_mul` | the assembler keeps two multiplications from following each other too closely, which the first N64 processors got wrong |
| `-G 0` | no data is reached through `$gp` |
| `-non_shared` | addresses are absolute |
| `-w`, `-Xcpluscomm` | no warnings, `//` comments allowed; neither changes the code |

`tools/sbk/grade.py` holds these flags and nothing else does. `setup.sh`
stages the compiler into `tools/toolchains/ido53` and holds each of its files
to `config/sbk/ido53.sha256`. It is not in this repo.

## The evidence

**A control set.** Six functions were written by hand and compiled with each
set of flags. A function counts when every word is the original's and every
address resolves to the original's.

| Function | Words | `-O2 -mips1` | `-O1` | `-g` | `-O2 -mips2` |
|---|--:|---|---|---|---|
| `8001B9F0` | 14 | exact | no | no | exact |
| `80034574` | 34 | exact | no | no | no |
| `80037620` | 34 | exact | no | no | no |
| `800563C4` | 32 | exact | no | no | no |
| `8006D700` | 32 | exact | no | no | no |
| `80077C4C` | 17 | exact | exact | no | exact |
| **All six** | 163 | **exact** | no | no | no |

IDO 7.1 gives the same bytes on all six with every one of these flags. So the
set settles the level and the instruction set. It does not tell 5.3 from 7.1.
A function that only one of the two can give back would. Until one is found,
5.3 stands because nothing written so far speaks against it.

**The multiplication flag.** `MusicPowerOfTwo` (`8009F194`) and
`ChannelRunEnvelope` (`8009EBDC`) come out exact only with `-Wab,-r4300_mul`.
Without it the same C puts the load of a constant in another place beside a
multiplication. No other function changes with it, and none is lost.

**The code's own marks.** Counted over the whole program with the code map:

| | The game | Nintendo's library |
|---|--:|--:|
| branch-likely instructions (from `-mips2` on) | 0 | 165 |
| loads followed by a `nop` that fills the gap | 3,717 | 0 |
| loads whose value is used by the very next instruction | 6 | 728 |
| moves made with `or` | 8,339 | 854 |
| moves made with `addu` | 2 | 0 |

- `move` is an `or` with `$zero`, which is how IDO's assembler writes it.
- Scratch values take `$t6` first, then `$t7`, `$t8`, `$t9`, `$t0` and on.
  That order is the mark of IDO's code generator.
- Load gaps and no branch-likely instruction: `-mips1`. The library was
  compiled apart, for `-mips2`, and is not part of the count.
- Each object file's code is padded with zero words to 16 bytes. The code map
  uses that to tell where one of the original's source files ends.

## What it means for the C

- **One statement on a line.** The assembler, `as1`, puts instructions in
  order by source line as well as by need. Two statements on one line, or one
  statement over two, can change the order of the words.
- **The order of the locals counts.** It decides their places on the stack.
- **Unused locals take room on the stack.** Where the original's frame is
  larger than the code needs, the source had one, and the C says so.
- **Loops of a known length are unrolled** at `-O2`. The C is the plain loop.
- **Literals are pooled by file.** Strings, floats and jump tables have no
  name in the object file, so `grade.py` compares them by what they hold at
  the original's address.
- **A test the assembler folds still shapes the code.** For an unsigned value
  or an address, `as1` turns `x >= 0` into a plain branch and `x < 0` into
  nothing, so the pair costs no word, but it leaves an empty block nothing
  reaches. That matters because `as1`, looking for an instruction to move
  ahead of a branch, tries at most 11 of the blocks reached only through that
  branch, and what an unreachable block runs into no longer counts as one. In
  `RiderJumpHoldAndSpring` the original has `move $a0, $s0` moved up like that
  before the test of `turn_round_steps`, which needs such an unreachable block
  late in the routine. The always true test at the end of case 34 makes one.
  That some unreachable code stood there is what the words show; this spelling
  of it is ours.
