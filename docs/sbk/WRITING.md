# Writing a lot

The game is C compiled by SGI IDO 5.3 (`-O2 -mips1 -Wab,-r4300_mul`). The right C gives back the
original's bytes, so a function is written until its source says exactly what the
listing does, in the shape a person would have written it. That is known from
the listing, while writing. Nothing is graded while a lot is written: all lots
are graded together, once.

## What to do

1. Read the whole lot, `build/sbk/lots/NN.txt`: the callees, the data, then the
   code. See what the part of the game is, which functions are one shape
   repeated, and which records they share. Settle those once.
2. Read [object_list.c](../../src/sbk/object/object_list.c) (a finished file),
   `src/sbk/include/sbk.h` and `player.h`.
3. Write every function of the lot, in address order, in files under
   `src/sbk/<area>/`. No function is left out, whatever its size.
4. `python3 tools/sbk/grade.py --check FILE...` once everything is written:
   compile errors, functions without a header, names with no address. Fix
   those and stop. Do not grade, do not look at compiled code, do not try
   variants.
5. Write `config/sbk/names.d/lotNN.csv`: the names you can prove.

Areas: `system` (boot, threads, scheduler, controllers, memory, loading),
`draw` (display lists, sprites, text, fades), `math`, `sound`, `save`, `object`
(the object list), `menu` (title, choosing, shop, options, demo and ending
screens), `race` (the race's flow, its display, results), `rider` (moving,
tricks, states, computer riders, models), `course` (the ground, what stands on
it, weather, lifts), `weapon` (shots, items, coins). A file holds one subject
and is named for it in a word or three (`shop_list.c`), never an address or a
number. Keep a file inside one object file of the listing and its functions in
address order; an object file with several subjects may be split at a point
where the subject changes. Look what is there (`ls src/sbk/*`) before choosing a
name: other lots are written at the same time.

## The header, above every function

    /*
     * @routine 8001B9F0 func_8001B9F0
     * WHAT IT DOES: its purpose in the game's terms, one or two lines.
     * HOW: how it does it: the steps that matter, tables, tricks, bugs.
     * Entry: the parameters. Exit: the result, and globals it sets that others read.
     */

If nothing is known to reach it, WHAT IT DOES ends by saying so. If you cannot
tell what it is for, say what it does; never give a guess as a fact. For the
many small object routines two short lines are enough. The function keeps its
token (`func_8001B9F0`) as its name in the code; names go in the CSV.

## Tokens and names

- `func_XXXXXXXX`, `D_XXXXXXXX` and `plXXX` (a field of `Player`) are tokens. Use
  them in the code exactly as the listing does; a tool renames all of them at
  once at the end. Never invent another name for one of these in the code.
- Everything that is yours alone gets a real name at once: parameters, locals,
  constants, macros, enums, the fields of records you declare. A field whose
  meaning you cannot tell is `unkXX` with its offset.
- `config/sbk/names.d/lotNN.csv`, first line `token,name,meaning`: one row for
  every function of the lot, and for every global and `plXXX` whose meaning the
  code shows. Functions are CamelCase and start with their subject
  (`ShopListDraw`); globals and fields are lower case with underscores
  (`race_timer`). `meaning` is a few words, in quotes when it holds a comma.
  A name says what the thing is. One that only restates an address, an offset or
  a number (`Func12`, `field_2C`, `State7`) is not a name: leave the row out.
  Never use a name twice; for many siblings say what tells them apart.

## The C

- `#include "sbk.h"`, then the file's records, `extern` data and prototypes.
  Declare what you use, in your own file: the shared headers have one owner. If
  a shared type is wrong for your code, say so in your report and cast there.
- Readable C as it would have been written: loops, `switch`, structs, arrays,
  named constants. Not one statement per instruction, no `goto` where a loop or
  `if` says it, no inline assembly, no raw words, no register file.
- **One statement per line.** The compiler orders instructions by source line;
  two statements on one line come out differently. Never wrap one simple
  statement over lines for looks either. A display-list macro stays one line.
- No `static` functions (they leave no symbol to grade) and no `static` data. A
  global is `extern`, except where its own file must define it: the compiler
  addresses a variable it sees defined differently from one it only knows of.
  Define it without a value. Strings, float constants and `switch` tables are
  written in place, as literals.
- No local or parameter has the name of a global. It would hide it, and the
  code would go wrong without a word from the compiler.
- Objects: declare the object's own record, starting with `OBJECT_HEAD(Name);`
  (0x18 bytes; `work` starts there), and give its routines `Name *` parameters.
  Pass routines to `func_80071824(o, f)` and `func_80071664(f, pool, priority, arg)`
  without casts by leaving those two unprototyped in your file or casting the
  argument; both compile the same. A call whose result is used needs its real
  return type declared.
- `u16`/`s16`/`u8`/`s8` parameters matter: a callee that starts with `andi aN,0xffff`
  (or `sll 16`, `sra 16`) and stores `aN` home has a `u16` (`s16`) parameter, and
  its callers narrow the argument first if they have its prototype.

## Reading IDO -O2 -mips1

**Layout**
- The instruction after a jump, branch or call runs before it lands. A `nop`
  after a load is the load's delay and means nothing.
- Locals lie from the top of the frame down in the order they are declared,
  used or not. A gap in the frame is a local never kept there or an unused one:
  a spill at `0x18(sp)` in a 0x20 frame, where `0x1C(sp)` is never touched, has one more
  `s32` declared before it. Count the frame: it must come out the same.
- `sw aN,(frame+4N)(sp)` is a parameter's home. A parameter stored there and
  loaded again after a call is just a parameter used after the call.
- Values alive across calls and loops go to s-registers; short ones to
  `v0 v1 a0..`, `t0..t5`; the temporaries of expressions are `t6 t7 t8 t9 t0 ...` in turn.
  So a value in `v0`, `v1` or an `a` register that is used more than once is a
  local or a repeated expression; one in `t6..t9` is part of one expression.

**Compares**
- `slt at,a,b` / `beq at,zero,ELSE`: `if (a < b)`. With `bne at,zero,ELSE` it is `if (a >= b)`,
  loads in the order `a`, `b`. `slti at,x,N` / `beq` is `x < N` or `x <= N-1`; prefer the one
  the numbers suggest.
- `sltu`, `sltiu` compare unsigned values: the variable is `u32`, `u16` or `u8`, or it
  is a `switch` bound.
- The arm that follows the test is the `if` arm; the jumped-to one is `else` or
  what comes after. Keep the arms in the listing's order.
- `if (a && b)` jumps to one place from both tests; `||` jumps into the arm.

**Reads and writes**
- A global read again after a store or call is written as the global again. A
  value read once and kept is a local.
- `lui`/`addiu` once, then small offsets from the register: a pointer to it, a
  record, or a scalar used often in the function. A `lui` for each access: a
  plain scalar global.
- `D_80121D9C` indexed 0x60C bytes apart is `D_80121D80[i].pl01C`: write a data token inside
  a known array as that array's element or field. The same for your own tables.
- `lb` is `s8`, `lbu` `u8`, `lh` `s16`, `lhu` `u16`. `andi 0xffff` or `sll`/`sra 16` on a computed value is a
  narrowing: a local, field or parameter of that type or a cast. `x++` on a `u16`
  field then a test: `sh` of the sum, `andi` of the same, compare.
- `lw`/`sw` pairs with registers taking turns (`at`, `t7`, `at`) are a struct assignment.
- A run of words copied from data to the stack at the start of a function is an
  initialised local array or struct. The listing shows where; read its values
  with `python3 -c` through `tools/sbk/rom.py`, and write the initialiser.

**Arithmetic**
- `sll`/`addu`/`subu` chains are a multiplication by a constant: `x * 0x60C`, `a[i]`.
- `bgez x` / `addiu at,x,3` / `sra 2` is a signed `x / 4`; `andi` with a fix-up for negatives is `x % 4`.
  A bare `sra` is `>>`.
- `div` with `break 7` and `break 6` tests after it: a signed division by a variable; the
  tests are the compiler's. Write `/` or `%`.
- `__ll_mul(a0:a1, a2:a3)` with `sra 31` high halves is `(s64)a * b`; `__ll_rshift` by 12 is
  `>> 12` of that; `__ll_div`, `__ll_lshift` likewise. `(s32)(((s64)a * b) >> 12)`. Never call
  them by name.
- `lui 0x3f80` / `mtc1` is `1.0f`. A float loaded from a listed literal is that literal. Two
  `mtc1`/`lwc1` into an even and odd pair are a double: `1.5` without the `f`.
  `cvt.s.w` is `(f32)i`; `trunc.w.s` or the `cfc1`/`ctc1` dance around `cvt.w` is `(s32)f`.
- `x * 2` and `x << 1` differ in what the compiler may do in loops; indexes are
  written as indexes.

**Loops**
- A counted loop is unrolled four times: a first loop for `n & 3`, then one that
  does four. Write the simple `for` loop. So is a loop with a constant count:
  four copies of the body and a counter stepping by 4 is `i++`.
- Pointers stepping by a record's size beside or instead of a counter are made
  by the compiler from `a[i]`: write the index.
- The test at the bottom with a copy above the loop is `for` or `while`; without
  the copy, a `do`, or a `for` whose first test is known true.
- `while (1)` loops end in a plain `b`.

**Switches**
- `sltiu`, a table and `jr`: a `switch` with the cases the listing numbers; the
  table's order gives each case's place, and cases with one place share a body.
  Bodies come in the source's order. Under five or so cases it is a chain of
  `beq`, all tests first, then the bodies: still a `switch`, not `if`s.
- `if`/`else if` chains have each body right after its own test.

**Results**
- `move v0,...` at the end: the function returns that. A caller that uses `v0` shows
  the type. An unused `v0` is not a result.

## When the words still differ

What brought the last few hundred functions to the original's words, most
useful first:

- **Operand order.** `beq v1,v0` for `beq v0,v1`, or two loads the other way round: turn
  the compare or the sum round. `return base + (x & M)` reversed is `x &= M;` and then
  `return base + x;`.
- **Object pointers.** Two registers hold the object: `void f(Object *arg) { T *o = (T *)arg;`,
  with `arg` passed on to the calls at the end.
- **Addresses in the ROM or a segment** are linker symbols, not numbers: `addiu` where
  a number gives `ori`.
- **A sprite of a sheet** is `(Sprite *)((s32)sheet + index * 8 + 8)`.
- **Tables.** Write `TABLE[n].field` each time, without a local pointer, when the frame
  is a word short of one; or a flat table with `[i * 3 + k]` when the index is
  built in one go.
- **Narrow arithmetic.** `way = (a - b + 0x800) & 0xFFF;` in one statement and the same
  in three use other registers. `sine >>= 3; return sine;` is not `return sine >> 3;`.
- **Constants held in a register** and loaded twice have two types: one of the
  locals is `s16` or `u16`.
- **Counters.** One used again later in the function keeps `slti` as its loop's test; the
  last loop gets `bne`. Four short loops with counters of their own are fully unrolled.
- **Flow.** `step = A; if (x < 0) step = -A;` is not the `if`/`else` of it. An early `return`,
  or nested positive tests in place of `continue`, move whole blocks.
- **Temporaries off by one or two** (`t6` to `t9`) with the same instructions: a split
  shift (`(x << 2) * 4`) or a step through an `s16` that the assembler joined or
  dropped. The register it used stays used up.
- **Constants joined** (`+0x800` and `+0x100` into `+0x900`): two statements through an
  `s16` keep them apart.
- **`x++` once after an `if`/`else`**, not in both arms, and a counter of its own for each
  kind of loop: both change which variable gets the better register.
- **A local copy of a pointer parameter** (`map = drawn;`), read everywhere in its
  place: no code of its own, but it changes which value gets the better register and
  which stack word. Look for it when a parameter ranks too low, or is stored to its
  home and never read back.
- **`x = c ? a : x`** against `if (c) x = a`: the same code, two more blocks.
- **The type a called function returns.** `void` where it is `s32` moves registers and
  stack words around the call.
- **The frame** 8 bytes off: an unused local to add or drop, and its place counts.
- **Prototypes.** Some callers were compiled without one, or with another than the
  definition's types: the caller's own code decides what its file declares.

More, for a shape not covered here: `../brally/docs/tgrally/decomp/IDO-HANDBOOK.md`,
the same compiler's allocator and scheduler in detail. Search it, do not read
it through.

## Plain text

Short sentences, plain words, no em dashes. Nothing in any file says who or
what wrote it.
