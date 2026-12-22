# Writing a lot

The game is C compiled by KMC GCC 2.7.2 (`-O2 -mips3 -G0`, [COMPILER.md](COMPILER.md)). The right C gives back the
original's bytes, so a function is written until its source says exactly what the
listing does, in the shape a person would have written it. That is known from
the listing, while writing. Nothing is graded while a lot is written: the whole lot
is graded together, once.

This compiler is kinder than the first game's: plain C that says the same thing in the same order mostly comes out
exact at once. All 24 functions of [scenes.c](../../src/sbk2/system/scenes.c) are such C.

## What to do

1. Read the whole lot, `build/sbk2/lots/NN.txt`: the callees, the data, then the
   code. See what the part of the game is, which functions are one shape
   repeated, and which records they share. Settle those once.
2. Read [scenes.c](../../src/sbk2/system/scenes.c) (a finished file),
   `src/sbk2/include/sbk2.h` and `player.h`. The first game was made by the same people a year before: where your part has a
   counterpart in `src/sbk/<area>/` (sound, text, sprites, the ground, turns, riders, menus), look how it is done there. Its algorithms,
   record layouts and names often carry over; its addresses and its compiler do not.
3. Write every function of the lot, in address order, in files under
   `src/sbk2/<area>/`. No function is left out, whatever its size.
4. `python3 tools/sbk2/grade.py --check FILE...` once everything is written:
   compile errors, functions without a header, names with no address. Fix those.
5. `python3 tools/sbk2/grade.py --local --diff build/sbk2/scratch/lotNN/d FILE...`, once, for the whole lot. Read all the diffs, find the
   reason of each difference, correct all of them in one go, and run it a second time. That is the end: what still differs goes in the report.
   No third run, no change and test loops, no sweeps of variants.
6. Write `config/sbk2/names.d/lotNN.csv`: the names you can prove.

Areas: `system` (boot, threads, scheduler, controllers, memory, loading),
`draw` (display lists, sprites, text, fades), `math`, `sound`, `save`, `object`
(not used here: scenes and tasks are in `system`), `menu` (title, choosing, shop, options, demo and ending
screens), `race` (the race's flow, its display, results), `rider` (moving,
tricks, states, computer riders, models), `course` (the ground, what stands on
it, weather, lifts), `weapon` (shots, items, coins). A file holds one subject
and is named for it in a word or three (`shop_list.c`), never an address or a
number. Keep a file inside one object file of the listing and its functions in
address order; an object file with several subjects may be split at a point
where the subject changes. Look what is there (`ls src/sbk2/*`) before choosing a
name: other lots are written at the same time.

## The header, above every function

    /*
     * @routine 8006982C func_8006982C
     * WHAT IT DOES: its purpose in the game's terms, one or two lines.
     * HOW: how it does it: the steps that matter, tables, tricks, bugs.
     * Entry: the parameters. Exit: the result, and globals it sets that others read.
     */

If nothing is known to reach it, WHAT IT DOES ends by saying so. If you cannot
tell what it is for, say what it does; never give a guess as a fact. For the
many small task routines two short lines are enough. The function keeps its
token (`func_8006982C`) as its name in the code; names go in the CSV.

## Tokens and names

- `func_XXXXXXXX`, `D_XXXXXXXX` and `plXXX` (a field of `Player`) are tokens. Use
  them in the code exactly as the listing does; a tool renames all of them at
  once at the end. Never invent another name for one of these in the code.
- Everything that is yours alone gets a real name at once: parameters, locals,
  constants, macros, enums, the fields of records you declare. A field whose
  meaning you cannot tell is `unkXX` with its offset.
- `config/sbk2/names.d/lotNN.csv`, first line `token,name,meaning`: one row for
  every function of the lot, and for every global and `plXXX` whose meaning the
  code shows. Functions are CamelCase and start with their subject
  (`ShopListDraw`); globals and fields are lower case with underscores
  (`race_timer`). `meaning` is a few words, in quotes when it holds a comma.
  A name says what the thing is. One that only restates an address, an offset or
  a number (`Func12`, `field_2C`, `State7`) is not a name: leave the row out.
  Never use a name twice; for many siblings say what tells them apart.

## Addresses

The main program lies at `80xxxxxx`. The overlays are pieces of code copied in when needed, several of them to the same place, so the tools give
each a number in the second digit pair: `func_820B00C0` is at 800B00C0 in overlay 2 (`race`), `func_860B00C0` at the same address in
overlay 6 (`scene_d`). `tools/sbk2/rom.py` lists them. Tokens, headers and names always use these addresses; the grader knows the real ones.

## The C

- `#include "sbk2.h"`, then the file's records, `extern` data and prototypes.
  Declare what you use, in your own file: the shared headers have one owner. If
  a shared type is wrong for your code, say so in your report and cast there.
- Readable C as it would have been written: loops, `switch`, structs, arrays,
  named constants. Not one statement per instruction, no `goto` where a loop or
  `if` says it, no inline assembly, no raw words, no register variables.
- No `static` functions and no `static` data. A global is `extern`. Strings, float constants and `switch` tables are
  written in place, as literals.
- No local or parameter has the name of a global.
- Tasks: declare the task's own work as a record and give its routines `Name *` parameters. `func_800699F4(update, kind, id, priority)` makes a
  task and returns its work, `func_80069CC0(update)` sets the running task's next routine, `func_80069CE8(f)` what to call at its end,
  `func_80069CF8()` ends it. `func_800698BC()` is the running scene's memory: declare that record too and use a typed local for it. Leave
  such routines unprototyped in your file, or cast; both compile the same.
- Loading packed files that lie one behind the other: the end of the first and the start of the next are one address but two symbols, and the listing loads it twice. Write the end as `D_0067BEB0_end` and the start as `D_0067BEB0`, each declared; both stand for the same address.
- `if (c) return A; ... return B;` can come out with its two ends swapped. The mirrored form, `if (!c) { ...; return B; } return A;`, then gives the original's layout.
- `__builtin_abs(x)` gives the `bltzl` or `bgez` with `subu` of an absolute value. `step *= -1` on an `s16` keeps the `sll`/`sra` pair that `-step` loses. Small tables with two columns are often one-dimensional: `T[scene * 2 + i]`.
- A frame that is 4 or 8 bytes too small, with everything else right, usually means tables of small rows read as `*&T[i].x` or `*&T[i][0]`: each such load leaves 4 empty bytes, above the locals, and the address gets a register of its own. Try that before an unused local.
- `w ? -A : A` becomes `slt`, `and`, `or` only when it goes through a local first.
- Equal addresses given to one call (a file's end and start, an overlay's start as code and as data) need two spellings, or the compiler loads the address once.
- `x << 2` and `x * 4` differ when the result goes into an `s16`: the shift is worked out again each time, the product is shared with a comparison before it. A second `sll` of the same value in the original, and 4 bytes more frame for each, mean `<< 2`.
- A short `return NULL` that stands in the middle of the original, with ours at the very end and one word longer, wants the last test mirrored: `if (fits) { ...; return new; } return NULL;`.
- Other registers for the parameter and the first locals usually mean another order of the first assignments, not of the declarations.
- A global index loaded again between storing the two halves of a small row: the table is a one-dimensional `s16` array, `T[i * 2]` and `T[i * 2 + 1]`, not rows with `.x` and `.z`.
- A table's address in a saved register, used at `0` and later at the size of an entry, with the fields between loaded by their own addresses: one pointer stepped with `file++`.
- A sum shifted and added to a field with only `v0`, `v1` and `a0` changed over: put the sum into a local first, the same local for x and for z.
- Two saved registers changed over through a whole function: a near tie. Changing over two neighbouring assignments can settle it.
- `addu a0,v0,zero` before a comparison with a constant limit: the limit is written as `if (n >= MOST) { count = MOST; } else { count = n; }`, not as an assignment and then a test.
- A value worked out in `v1` that ours works out in `a2`, the register it is passed in: its local is an `s32`, not an `s16`.
- A load that comes too early in a `switch`: two cases share a local. Give each its own. The other way round, a count in the "wrong" register can be the loop's counter used again.
- `beq` to the good arm and then `j` to a failure shared with others: the source tests for the failure first.
- `lh, lh, beq, subu, bltzl` with the two registers changed over: `__builtin_abs(a - b)`.
- A loop that keeps both a pointer and a counter, with the limit in a register: `sum += *bytes++` and the limit in a local.
- Sums for x, y and z whose loads come in another order: the source sets them in that order, often x, z and then the height.
- A block that stands once, is reached from several branches and still uses values worked out before them: the source has a copy in each branch and the compiler merged them. A flag worked out first (`d ? p : q`) loses those values.
- A loop's counter in a saved register where ours has it on the stack: `while (i < N)` with `i++; continue;` in each branch, not a `for`.
- A parameter saved to the stack a few words early, or a constant built in a late register at the end: a local was set to the "nothing found" value before the loop and returned after it.
- A search loop: `if (found) break; if (++i == count) return 0;` with `return i` after it. Two stack slots changed over: two locals declared in the other order.
- No `sll`/`sra` at the return of a masked `s16`: the call's result goes into the variable first, `turn = f(); turn -= way; turn &= MASK;`.
- `bgez a; move v,a; subu v,0,v` or `bltzl v; subu v,0,v`: `__builtin_abs(x)`. A macro with `?:` often gives two comparisons.
- `move v0,a2; bltzl v0; addiu v0,v0,31` where ours has `bgez a2; addiu v0,a2,31`: the local is declared inside its block. The same saved register in two loops: one local for both.
- A copy the original keeps (`lhu v0; sh v0; move s0,v0`) and ours merges: the local is used in another block or `case` too.
- `move s1,v0; addiu s0,s1,N` where the original works in place after a call: the prototype must return `s16`.
- A constant drawn into a neighbouring sum or a loop's pointer: put the first part in a local, `x = a - 128; p->x = x + left;`.
- `li` in the delay slot of a `beq` to the join: `if (c) { f = A; } else { f = B; }`, not `f = B` before the `if`.
- `move v1,a0` in a branch's delay slot after two loads from tables: load into a second local and assign it in the arm.
- A load or a constant repeated in both arms before they join, or float constants the original keeps in `f20` to `f30` and ours loads again: calls the arms share are written out in both, and the compiler merges the ends.
- `lbu` of the same letter twice, at the loop's top and after: `for (i = 0; text[i] != 0; i++) switch (text[i])`, not a pointer.
- Two saved registers changed over through a whole function: also one local that should be two, set twice for two purposes.
- `blez v0` where ours has `slt` against a register that holds 0, and a frame 8 bytes too small: the local is an `s16`.
- Two values changed over in the argument registers and a frame that seems to need an unused local: a sum that partly cancels, such as `(far - near) - (nearest - near)`.
- A parameter from the stack in too late a saved register, with `sll`/`sra` 24 or 16 only where it is used: it is an `s8` or `s16`, and so in the callers' prototypes.
- A result built in `v1` and then moved to `v0`, one word too long: separate returns and no result local, the failure tested first.
- `addu a1,a0,a1` where ours has `a1,a1,a0`: step the pointer first and read at an offset, `start = file + i; start[2]`; for a table of pointers `looks = T[i]; f(looks[j])`.
- `addu a0` before instead of after the working out of a later argument: that local is an `s16` or `u16`.
- Two locals changed over, one of them set in both arms of `if (a && b) ... else`: nest the ifs and repeat the `else` arm.
- `mult` by a constant that ours turns into shifts: the constant in a local of its own.
- `x / 2` and `x / 4` of one value: a local for the value, not used again for a quotient.
- Texture rectangles with a shift one step early: `s += ...; t += ...;` before the macro.
- A loop's counter kept beside an offset, over two tables that lie back to back: it is one table, `T[i + 9]`.
- `addu a0,idx,p; addiu a0,N`: the field lies inside the array's element, which starts before it.
- `andi` after the loads: the routine called returns a `u8`, its result is kept in a local first, and the mask stands in the sum.
- `srl` by 12 on the letter as loaded, where ours shifts its `andi 0xFFFF` copy: `(letter & 0xF000) >> 12`.
- `andi x,0xFF; sll 4; andi 0xF0`: the product goes through a `u8` local.
- `bnel` where ours has `bne` with the same delay slot: the test mirrored, the short arm for the error in the `else`.
- An extra `andi 0xFFFF` on a step added to a position: the position is an `s16`.
- A constant added last where the original adds it to its variable first: `column + (s16)(x - 160)`.
- Copies of parameters in another order: a local for each, set before the first load.
- `li` of one argument in the slot of a `beql` and the others after it: the whole call written in both arms. So too for a function's address picked by a test before a call.
- `lh` then `subu` where ours has `lhu`: `x = v * -1`, not `-v`.
- A byte of a text read again before it is stored: indexed, `text[i]`, not `*text++`.
- `bltz` straight to the store of a clamp: `switch` on the field itself, not on a copy of it.
- `move v1,s7` where ours has `andi 0xFF`: the flag is an `s8`.
- An `addu sN,v0,zero` that ours lacks, loading straight into `sN`: the local is used in several `case` arms and set from the stored field in each.
- A constant local built before the first parameter is saved: the parameter is a `void *`, copied to a typed local.
- A pointer and a loop's constant changed over: two `case` labels that share a body in ours were written out twice.
- The address of a call's argument worked out after the last store, where ours has it before: a macro in `do { } while (0)` stands there.
- `addiu v0,a3,N` where ours changes `a3` itself: a second local for the sum.
- A loop's step copied by a plain `addu` with no `sll`/`sra`: it is an `s16`.
- `sll 8` placed late: `* 0x100`, not `<< 8`.
- Float registers wrong all through a function that gathers its result in a local: a `return` in each arm and no local.
- Two constants added one after the other: one of them is a local set once before the loop.
- `sll 16` worked out afresh in an inner loop where ours moves it out: its operand is an `s32` local set in that loop and used outside it too.
- A counter set up after the constants a loop keeps: it is a sum such as `top + i`, used twice, not a variable with `++`.
- A plain copy before a call stays as a move: put it after the call. `-da` writes a `.loop` file that says what was moved, combined or refused.
- A parameter from the stack in too late a register and all else equal: it is a `u16`, `s16` or `s8`, even where the original loads it with `lw`. The life of an `s32` or a pointer from the stack counts double, so it gets its register later.
- Two values converted or loaded in the wrong order before a call: give the first a local of its own that is set once. A local set several times drifts upwards.
- A few loads in another order with two registers changed over: move the whole group of statements, not single lines.
- A global pointer loaded before a value where ours loads it after: read the pointer into a local first.
- `addiu a0,sp,N` in the slot of a text loop's first `beq`: a pointer beside the count, `for (p = text; *p != 0; p++) { n++; }`.
- `la` between `slti` and `beq`, or a result that stays in `v0` over a join: the call, or the test and its `return`, stand in both arms.
- `li v0,1` before the last stores: the routine called before them returns `s32` in that file.
- Stores to globals before loads from a record, where ours has them after: the globals are one record, a `Vec3i`, not three words.
- `li -1` as a loop's limit and an empty 8 bytes of frame: `while (--n != -1)`.
- After a call, the move of its result and the next argument's move changed over, and a variable of its own for the result swaps two saved registers: a local set once for the first use, then copied into a variable that is used elsewhere too.
- `lui at; addu at; lw %lo(T)(at)` inside a loop where ours moves the table's address out: the table is an array of records with a field, `T[i].run(...)`, not of plain pointers.
- Records are copied by plain assignment, `to = from;`. With this compiler's `-mmemcpy` that makes the call of `memcpy` the listing shows (0x20 bytes: an `Xform`; 0xC: a `Vec3i`). Write `memcpy(...)` only where no record type fits. Three `lw` then three `sw` in a row are three assignments of the fields, `to.x = from.x;` and so on.
- C89: declarations at the top of a block, no `//` comments, no mixed declarations.

## Reading GCC 2.7.2 -O2 -mips3

**Layout**
- The instruction after a jump, branch or call runs before it lands. After a branch-likely (`beql`, `bnel`, `bgezl` ...) it runs only when the
  branch is taken: it is the first instruction of the place jumped to, copied up, and the branch really goes to the place before it.
- `addu x,y,zero` is a move. `lui at` before a load or store with `%lo(..)(at)` is one access to a global.
- The frame, from the bottom: 0x10 bytes for the callee's arguments (more when a call has over four), then locals that need memory (arrays and
  records, in the order they are declared, going up; a scalar whose address is taken gets its place at the first `&`), then the saved registers,
  `s0` lowest, `ra` highest.
- Parameters past the fourth are at `frame + 0x10` and up. A parameter is moved to an s-register when it lives across a call.
- A `lhu`/`lbu` of a stack parameter at its low bytes (`0x5A(sp)` for the word at 0x58) shows a `u16`/`u8` parameter.
- `andi aN,0xFF` or `sll 16`/`sra 16` of a parameter before its use: a `u8` or `s16` parameter. A caller shows the same on what it passes when it
  had a prototype. The register `v0` alive at `jr ra` is a result.

**Expressions**
- Operand order is the source's: `addu v0,a2,v0` is `a + (b + c)`, not `a + b + c`. Turn a sum round when only that differs.
- `x * 28` is `sll 3, subu, sll 2`; `mult` with a `lui`/`ori` constant and `mfhi` is a division by a constant; `bltzl x / addiu x,x,7 / sra 3` is `x / 8`;
  the same with `sll 3` and `subu` is `x % 8`.
- `mult`, `mflo`, `mfhi`, `srl 12`, `sll 20`, `or`: `((s64)a * b) >> 12`. A call of the 64-bit division routines is `/` on `s64`. Never call them by name.
- A global read again after a store or a call is written as the global again; a value read once and kept is a local.
- `lui at,%hi(T)`, `addu at,at,i`, `lw %lo(T)(at)`: `T[i]`, written so. `lui`/`addiu` into a register that is then used with offsets: a pointer local, or
  the table used several times.
- `sltiu x,1` is `x == 0`; `sltu zero,x` is `x != 0`; a value and `li` in the delay slot of a branch is `x = c ? a : b` or an assignment before the `if`.
- `(u32)(x - 3) < 2` is what `x == 3 || x == 4` compiles to. So is `x >= 3 && x < 5`. Write the first.

**Flow**
- The arm that follows the test is the `if` arm. `if (a && b)` jumps to one place from both tests.
- `for` and `while` have the test copied above the loop and again at the bottom. A counted loop with a constant count that does not use its counter
  runs down to `bgez`. Loops are not unrolled. A pointer that steps beside a counter is made from `a[i]`: write the index, unless the pointer itself is
  the variable compared.
- `switch` of five or more near cases: a table. Fewer: a tree of compares, the middle case first (`beq x,1`, `slti x,2`, `beq x,0`, `beq x,2`). It is a
  `switch` when the compares are not in the order of the bodies. Bodies come in the source's order.
- A `j` to the function's end with the result in its delay slot is an early `return`.

**When the words still differ**
- The same instructions in other registers: a local that is one variable in the source and two in yours, or the reverse; a missing or extra local; a
  value kept where the source reads the field again.
- Two loads or stores changed over: the statements are in the other order in the source.
- `s16` or `u8` locals bring `sll`/`sra` or `andi` with them; an `s32` local does not.
- `bnel` for `bne` and a copied instruction: look at what stands first at the place jumped to; usually the order of two statements there.
- A prototype with `s16` or `u8` changes the caller; none, or another than the definition's, is common in this game.

## Plain text

Short sentences, plain words, no em dashes. Nothing in any file says who or
what wrote it.
