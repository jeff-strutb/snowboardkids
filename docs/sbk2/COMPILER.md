# The compiler

*Snowboard Kids 2* was compiled from C by KMC GCC 2.7.2, with GNU as 2.6 behind
it: the GCC that Kyoto Microcomputer sold for the Nintendo 64. The same two
programs, rebuilt to run on today's machines, give back the original's words
when they are fed the right source.

```
gcc -c -G0 -mips3 -mgp32 -mfp32 -O2 -fno-builtin -mmemcpy -w -Isrc/sbk2/include FILE.c
```

| Flag | Why |
|---|---|
| `-O2` | the game's optimisation level |
| `-mips3` | the instruction set. It also sets how the compiler places its instructions |
| `-mgp32`, `-mfp32` | registers are used as 32 bits wide, as in the game |
| `-fno-builtin` | `memcpy` stays a call, whatever its length |
| `-mmemcpy` | a record assigned to another is copied by a call of `memcpy`, not by loads and stores |
| `-G0` | no data is reached through `$gp` |
| `-w` | no warnings; it does not change the code |

`tools/sbk2/grade.py` holds these flags and nothing else does.

| Tool | Version | Where from |
|---|---|---|
| `gcc`, `cpp`, `cc1` | GNU C 2.7.2, MIPS GNU/ELF | decompals' `mips-gcc-2.7.2`, release v0.2 |
| `as` | GNU assembler 2.6, `mips-kmc-elf` | decompals' `mips-binutils-2.6`, release v0.4 |
| `llvm-mc` | LLVM 23.1.5 when the build was last checked | assembles the `.s` files only |

`setup.sh compiler2` stages the first two into `tools/toolchains/kmcgcc272` and
`tools/toolchains/binutils26`, from `$KMCGCC_DIR` and `$BINUTILS26_DIR`, and
holds each file to `config/sbk2/toolchain.sha256`. It downloads nothing. They
are not in this repo.

## The evidence

**A control set.** The 24 functions of `src/sbk2/system/scenes.c`, compiled with
each set of flags. A function counts when every word is the original's and
every address resolves to the original's. Each row changes one thing.

| Flags | Functions exact | Words in them |
|---|--:|--:|
| **as above** | **24 of 24** | **517 of 517** |
| `-O1` | 15 | 133 |
| `-O3` | 24 | 517 |
| `-mips1` | 2 | 12 |
| `-mips2` | 24 | 517 |
| `-mips3` with 64 bit registers | 19 | 291 |
| with `-g` | 17 | 235 |
| without `-fno-builtin` | 24 | 517 |
| `-G8` | 24 | 517 |

So the set settles GCC 2.7.2, rules out `-O1`, `-mips1`, `-g` and 64 bit
registers, and says nothing about the other four rows. The code itself does,
for three of them:

- **`-O2`, not `-O3`.** `-O3` puts a small function's code into later functions
  of the same file. The game has at least 21 routines of eight instructions or
  fewer that later routines of the same object file call, some of them only
  two or three instructions long. `-O3` would have left no such calls.
- **`-mips3`, not `-mips2`.** After a `mult`, `-mips3` fetches the result at
  once and `-mips2` moves other work in between, where there is any. In the
  game 608 of 891 multiplications have `mflo` or `mfhi` as the very next
  instruction.
- **One file at `-O0`.** The two routines of `src/sbk2/draw/tile_map.c` (80038420 and
  800394BC) keep every local on the stack and read it back for each use, which no
  optimised build does. Compiled with `-O0` they come out as the original has them,
  where `-O2` gives other code throughout. The file says so itself, in the line
  `/* @flags -O0: ... */`, which the tools read.
- **One constant put back.** A cast from float to unsigned compares with 2^31. The
  compiler as built for this machine loses that constant and writes a literal of 0 in its
  place, which no correct build does and which the original does not show (`lui at,0x4F00`
  at 80071B34, the only such cast in the game). `grade.py` puts the constant back in the
  compiler's output before it is assembled; nothing else is changed there.
- **`-mmemcpy`.** 443 of the original's calls of `memcpy` copy 0x20 or 0xC bytes, the
  sizes of its two commonest records, and only three places copy a record with loads
  and stores; those three are exact as field by field assignments. Nine functions of
  `src/sbk2/course` and `src/sbk2/weapon` settle it: written with plain assignments
  they are exact with this option, and with plain `memcpy` calls they are not (the
  address of the local stays in a saved register, and the index is added before the
  base, only for an assignment).
- **`-fno-builtin`.** Without it a `memcpy` of 12 bytes becomes three loads and
  three stores. The game calls `memcpy` with a constant length of 12 in 188
  places.
- **`-G0`** rests on the code alone: nothing in the program uses `$gp` as a base.

**The code's own marks.** Counted over the whole program with the code map, the
library from `800750E0` on:

| | The game | Nintendo's library |
|---|--:|--:|
| instructions | 154,457 | 15,426 |
| moves made with `addu` | 11,569 | 1,463 |
| moves made with `or` | 0 | 0 |
| branch-likely instructions | 1,108 | 107 |
| loads whose value is used by the very next instruction | 7,082 | 626 |
| loads followed by a `nop` | 10 | 2 |
| instructions only `-mips3` has | 0 | 84 |

- `move` is an `addu` with `$zero`. The first game's compiler, SGI's IDO, writes
  an `or`.
- Branch-likely instructions rule out `-mips1`. So do loads used at once: there
  is no gap after a load.
- The 84 are `ld` and `sd` in the library's exception code, which saves whole
  registers. It was written in assembly.
- A division tests for zero (`break 7`) and for the one overflow (`break 6`).
  The assembler adds both.
- Each object file's code is padded with zero words to 16 bytes. The code map
  uses that to tell where one of the original's source files ends. Two files
  that need no padding between them stand as one.

## What it means for the C

- **The order of statements and of operands counts.** `a + (b + c)` and
  `a + b + c` give different words. The shape of a line does not matter: unlike
  the first game's assembler, this one does not go by source lines.
- **Locals need no padding.** The frame holds only the locals that must be in
  memory, in the order they are declared.
- **Loops are not unrolled.**
- **Records are assigned.** `to = from;` becomes the call of `memcpy` the original has. Three loads and three stores in a row are assignments of the fields.
- **64 bit arithmetic is inline** except division, which calls `__divdi3` and its
  kin. Write `/` on `s64`; never call them by name.
- **An index that starts past zero can be folded into the address.** A table read
  with an index register that counts from `0xA10` is addressed as the table less
  `0xA10`. The assembly writes it so: `D_820BAD58-0xA10`.
- **Literals are pooled by file.** Strings, floats and jump tables have no name
  in the object file, so `grade.py` compares them by what they hold at the
  original's address.

[WRITING.md](WRITING.md) goes through the patterns one by one.
