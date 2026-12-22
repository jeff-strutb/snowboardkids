# Snowboard Kids 2 decomp: the standard

Target: *Snowboard Kids 2* (USA), Racdym and Atlus, for the Nintendo 64. The ROM
is pinned by SHA-1 in `tools/sbk2/rom.py`. The compiler and its flags are in
[COMPILER.md](COMPILER.md), how a lot is written in [WRITING.md](WRITING.md).
The rules are the first game's ([its standard](../sbk/STANDARD.md)); this file
gives them in full, with this game's paths.

## 1. Two decompilations, one standard

The game was compiled from C by KMC GCC 2.7.2
(`-O2 -mips3 -mgp32 -mfp32 -G0 -fno-builtin -mmemcpy`). The right C fed to that compiler
gives back the original bytes, so one source can carry both proofs.

| | Exact when |
|---|---|
| **ASM: byte exact** | the assembly, symbolic and commented, is put back together with the rest to the whole ROM with 0 differing bytes (`tools/sbk2/build.py`) |
| **C: byte exact** | every word the compiler makes of the routine is the original's, with every relocation resolved (`tools/sbk2/grade.py`) |
| **C: behaviour exact** | the C is not byte exact, and does what the original does from every state tried (`tools/sbk2/equiv.py`) |

Byte exact is the aim. Behaviour exact is for a routine whose C says the right
thing in a way the compiler turns into other instructions.

**M1** is the code in routines whose C is certified, byte exact or behaviour
exact.

**M2** is the code in routines whose C is byte exact, whose name, parameters,
data and record fields are all symbolic, and whose assembly is in the build
with 0 differing bytes.

**Byte exact** alone, without the condition on names, is shown as well.

All three are code bytes over all the code bytes of the game: class `game` in
`config/sbk2/functions.csv`, the main program and every overlay.

- **Unreached code is still code.** A routine nothing is known to reach is
  decompiled like any other and stays in the count. Its header says so.
- **An overlay's code counts once for each overlay.** Courses that hold the same
  routine hold it at addresses of their own, and each is a routine.
- **Nintendo's library is outside the count.** Its routines have class
  `library`; `config/sbk2/library.csv` has the names of those whose code tells
  them. That covers `libultra`, its audio library, its matrices and the
  compiler's own 64 bit routines. They are in the assembly tree all the same,
  since the build needs every byte.
- **Written is not certified.** C with neither proof is counted apart and is
  never called M1.

Where the C and the assembly disagree, the assembly and the ROM are right.

## 2. Overlays and addresses

The game is one main program and 21 pieces of code that lie elsewhere in the ROM:
overlays, which the main program copies in when a screen or a course needs
them. Several run at the same address, one at a time.

So that every routine has one address of its own, a tool address carries the
number of its segment in the second pair of digits:

| Tool address | Segment | Runs at |
|---|---|---|
| `80xxxxxx` | the main program | `80000400` to `800AFF30` |
| `81xxxxxx` | `counters` | `800AFF30` |
| `82xxxxxx` | `race` | `800B00C0` |
| `83xxxxxx` to `86xxxxxx` | `scene_a` to `scene_d` | `800B00C0` |
| `87xxxxxx` to `94xxxxxx` | the 14 courses | `800BB2B0` |
| `95xxxxxx` | `scene_d_rest`, which nothing copies in | `800BAF10` |

- Tokens, headers, names and the CSV files always use tool addresses:
  `func_820B00C0` runs at `800B00C0` while `race` is loaded.
- The words of the ROM hold real addresses. `rom.real()` gives the real address
  of a tool address, `rom.off()` its place in the ROM, and `rom.resolve()` the
  tool address a real one means in a given segment.
- A segment sees the main program, `counters`, itself, and for a course `race`.
  When the main program names an address several overlays share, the code map
  takes the overlay the rest of the routine speaks of.

## 3. The assembly

`tools/sbk2/asmgen.py` writes it: one `.s` file under `asm/sbk2` for each C file
under `src/sbk2`, with the original code of that file's routines and the header
comments of the C. The library is in `asm/sbk2/library`. Routines no C file has
yet go to `build/sbk2/asm/unfiled`, which is not tracked. Do not edit any of it
by hand; a change to a header or a name is made in the C or in `config/sbk2`,
and the tool is run again.

- **Symbolic.** Calls, data and hardware registers go by name. A place inside
  a record or a table is the name plus an offset. Branches go to local labels:
  `3f` is label 3 further on, `3b` label 3 further back.
- **A delay slot is set in by one space.** After a branch-likely instruction
  (`beql`, `bnel` and the rest) it runs only when the branch is taken.
- **A constant stays a constant.** A `lui` that is no part of an address loads
  a number, a float or a graphics command. The whole value stands beside it.
- **Jump tables are rebuilt** from the labels they point to.
- **Every instruction is the original's word.** One the assembler would encode
  otherwise is kept as `.word` with the instruction beside it, and counted.
- **The signal processor's programs are data** to the main processor. The parts
  that lie in the code are in `asm/sbk2/library/microcode.s` as `.word`, under
  their labels, and counted apart.
- **Data stays in the ROM.** The build takes every byte that no routine claims
  from the user's own copy.

## 4. The C

Readable, typed C as a person would have written it: parameters, locals,
loops, `switch`, records and named data. It is never instruction by
instruction, and it has no inline assembly.

- **Names say what a thing is for.** A placeholder says only where it lies:
  `func_80012345`, `D_820B1234`, `pl2F4`, `unk12`. It keeps a draft building.
  A routine that still uses one is not in M2. So is a routine with a name from
  a machine draft, such as `arg0`, `temp_v0`, `var_s1` or `sp24`.
- **Records are shared.** A record several files use is declared once, in
  `src/sbk2/include`. What only one file uses is declared in that file.
- **C89.** Declarations at the top of a block, no `//` comments.
- **Odd results and bugs are kept.** The header says that it is one.
- **A trick to match is explained.** Where the source must say something in an
  unlikely way to give the original's bytes, a comment says so.

In a behaviour exact routine, what must be the original's is every value left
in memory, every call and its arguments, every write to the hardware and the
order of those writes, and the result a caller reads. The order of plain
memory reads and writes, the registers used and the time it takes may differ.

## 5. Every routine's header

Directly above the routine, the same in the C and in the assembly:

```c
/*
 * @routine 80069CC0 func_80069CC0
 * WHAT IT DOES: Changes what the running task does from the next frame on.
 * HOW: Sets its update.
 * Entry: the task's new routine. Exit: nothing.
 */
```

`@routine` takes the tool address, in eight capital hex digits, and the name.
What the routine means to the game comes first. An address, an instruction or a
register never stands in for it. If nothing is known to reach the routine, the
header says that.

## 6. Filing and names

A routine is filed by its responsibility: what it is for decides its area and
its file. It is never filed by address, by object file number, by overlay or by
the order it was written in. An area is a directory under `src/sbk2`, and
`asm/sbk2` has the same ones. A file name says what its routines do.

Names are proposed in `config/sbk2/names.d/*.csv` (`token,name,meaning`). They
are folded into `config/sbk2/names.csv` without those that do not agree: two
names for one thing, one name for two things, a word of C, a name that only
says an address again.

The names in `config/sbk2/library.csv` are Nintendo's and GCC's own. A routine
is listed only when its code shows which one it is.

## 7. Certification

**The assembly** is certified by the build. Every routine is assembled from
source and placed at its address, and the whole 16 MB is compared with the ROM.

**The C, byte exact,** is certified by the compiler. Every word must be the
original's:

- a call goes where the original calls;
- a `%hi` and `%lo` pair forms the address the original forms;
- strings, floats and jump tables, which have no names, hold the same bytes
  as the original's at the original's address.

Addresses are compared as the game runs them. Two overlays' tokens for one real
address give the same words, so the grade does not tell them apart; the reader
of the code must.

**The C, behaviour exact,** is certified by running it. The original's code and
the compiled C start from the same states, and what they do is compared:
memory at the end, the result, the calls and what they are given, and the
order of the writes to the hardware. Any difference fails the routine.

That is a test over many states. It is not a proof over all of them. The
report gives, for each routine, how many states were tried and how many of its
instructions ran. A routine with some that never ran is certified for what
ran, and that number is part of the result.

- A certificate is for the source as it stands. A changed routine is graded
  and certified again.
- A routine the check cannot run is untested, with the reason. Untested is not
  certified and is not counted.
- A check that cannot fail proves nothing. `build.py --plant` changes one
  operand, and the comparison must notice.
- When a check fails, the C is corrected from the assembly. The check is never
  loosened to let a routine through.

## 8. What is never committed

- **The ROM, or any byte of its data:** no ROM image, no extracted table,
  picture, text or music. `references/` and `build/` are not tracked.
- **The compiler.** `tools/toolchains/` is not tracked either.
- **Generated files under `build/`.** They come back from the tools.
- **Claims the tools did not make.** A number in the README comes from a tool.
- **Credit lines and provenance.** Repository text and commit messages say what
  was found, what changed and why, and nothing else.

`.githooks/` holds commits to this: `tools/common/provcheck.py` for the text
and `tools/common/filing.py` for headers, filing, raw addresses and ROM data.
