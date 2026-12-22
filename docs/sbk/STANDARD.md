# Snowboard Kids decomp: the standard

Target: *Snowboard Kids* (USA), Racdym and Atlus, for the Nintendo 64. The ROM
is pinned by SHA-1 in `tools/sbk/rom.py`. The compiler and its flags are in
[COMPILER.md](COMPILER.md).

## 1. Two decompilations, one standard

The game was compiled from C by SGI's IDO 5.3 (`-O2 -mips1 -Wab,-r4300_mul -G 0 -non_shared`).
The right C fed to that compiler gives back the original bytes, so one source
can carry both proofs.

| | Exact when |
|---|---|
| **ASM: byte exact** | the assembly, symbolic and commented, is put back together with the rest to the whole ROM with 0 differing bytes (`tools/sbk/build.py`) |
| **C: byte exact** | every word the compiler makes of the routine is the original's, with every relocation resolved (`tools/sbk/grade.py`) |
| **C: behaviour exact** | the C is not byte exact, and does what the original does from every state tried (`tools/sbk/equiv.py`) |

Byte exact is the aim. Behaviour exact is for a routine whose C says the
right thing in a way the compiler turns into other instructions.

**M1** is the code in routines whose C is certified, byte exact or behaviour
exact.

**M2** is the code in routines whose C is byte exact, whose name, parameters,
data and record fields are all symbolic, and whose assembly is in the build
with 0 differing bytes.

**Byte exact** alone, without the condition on names, is shown as well.

All three are code bytes over all the code bytes of the game: class `game` in
`config/sbk/functions.csv`.

- **Unreached code is still code.** A routine nothing is known to reach is
  decompiled like any other and stays in the count. Its header says so.
- **Nintendo's library is outside the count.** Its routines are listed in
  `config/sbk/library.csv` and have class `library`. They are in the assembly
  tree all the same, since the build needs every byte.
- **Written is not certified.** C with neither proof is counted apart and is
  never called M1.

Where the C and the assembly disagree, the assembly and the ROM are right.

## 2. The assembly

`tools/sbk/asmgen.py` writes it: one `.s` file for each C file, with the
original code of that file's routines and the header comments of the C. Do not
edit it by hand; a change to a header or a name is made in the C or in
`config/sbk/names.csv`, and the tool is run again.

- **Symbolic.** Calls, data and hardware registers go by name. A place inside
  a record or a table is the name plus an offset. Branches go to local labels:
  `3f` is label 3 further on, `3b` label 3 further back.
- **A constant stays a constant.** A `lui` that is no part of an address loads
  a number, a float or a graphics command. The whole value stands beside it.
- **Jump tables are rebuilt** from the labels they point to.
- **Every instruction is the original's word.** One the assembler would encode
  otherwise is kept as `.word` with the instruction beside it, and counted.
- **Data stays in the ROM.** The build takes every byte that no routine claims
  from the user's own copy.

## 3. The C

Readable, typed C as a person would have written it: parameters, locals,
loops, `switch`, records and named data. It is never instruction by
instruction, and it has no inline assembly.

- **Names say what a thing is for.** A placeholder says only where it lies:
  `func_80012345`, `D_80012345`, `pl2F4`, `unk12`. It keeps a draft building.
  A routine that still uses one is not in M2. So is a routine with a name from
  a machine draft, such as `arg0`, `temp_v0`, `var_s1` or `sp24`.
- **Records are shared.** A record several files use is declared once, in
  `src/sbk/include`. What only one file uses is declared in that file.
- **One statement on a line.** The compiler's assembler orders code by source
  line ([COMPILER.md](COMPILER.md)).
- **Odd results and bugs are kept.** The header says that it is one.
- **A trick to match is explained.** Where the source must say something in an
  unlikely way to give the original's bytes, a comment says so.

In a behaviour exact routine, what must be the original's is every value left
in memory, every call and its arguments, every write to the hardware and the
order of those writes, and the result a caller reads. The order of plain
memory reads and writes, the registers used and the time it takes may differ.

## 4. Every routine's header

Directly above the routine, the same in the C and in the assembly:

```c
/*
 * @routine 80071824 func_80071824
 * WHAT IT DOES: Changes what an object does from the next frame on.
 * HOW: Sets its update.
 * Entry: the object, its new routine. Exit: nothing.
 */
```

`@routine` takes the address, in eight capital hex digits, and the name. What
the routine means to the game comes first. An address, an instruction or a
register never stands in for it. If nothing is known to reach the routine, the
header says that.

## 5. Filing and names

A routine is filed by its responsibility: what it is for decides its area and
its file. It is never filed by address, by object file number or by the order
it was written in. An area is a directory under `src/sbk`, and `asm/sbk` has
the same ones. A file name says what its routines do.

Names are proposed in `config/sbk/names.d/*.csv` (`token,name,meaning`, and
`lot` where the writer knows whose routine it is). `tools/sbk/names.py merge`
folds them into `config/sbk/names.csv` and leaves out what does not agree: two
names for one thing, one name for two things, a word of C, a name that only
says an address again. `names.py apply` puts the names in the source, and
`names.py left` lists the tokens still there.

## 6. Certification

**The assembly** is certified by the build. Every routine is assembled from
source and placed at its address, and the whole 8 MB is compared with the ROM.

**The C, byte exact,** is certified by the compiler. Every word must be the
original's:

- a call goes where the original calls;
- a `%hi` and `%lo` pair forms the address the original forms;
- strings, floats and jump tables, which have no names, hold the same bytes
  as the original's at the original's address.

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

## 7. What is never committed

- **The ROM, or any byte of its data:** no ROM image, no extracted table,
  picture, text or music. `references/` and `build/` are not tracked.
- **The compiler.** `tools/toolchains/` is not tracked either.
- **Generated files under `build/`.** They come back from the tools.
- **Claims the tools did not make.** A number in the README comes from
  `tools/sbk/progress.py`.
- **Credit lines and provenance.** Repository text and commit messages say what
  was found, what changed and why, and nothing else.

`.githooks/` holds commits to this: `tools/common/provcheck.py` for the text
and `tools/common/filing.py` for headers, filing, raw addresses and ROM data.
