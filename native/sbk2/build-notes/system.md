# The system: what the others call

## Headers that are there
`machine.h`, `save.h`, `tick.h` (`src/system/tick.c`), `types.h`. `sbk2.h` has to include `save.h`
beside the others.

## Loading (`src/system/files.c`, `scene_run.c`)
- `void *LoadPlain(s32 file)`, `void *LoadPacked(s32 file)`: a `FileId`; the native record, at once.
  It is const: who writes into a loaded file takes a block and copies.
- `const void *LoadPackedInto(s32 file)`: as `LoadPacked`, for the songs. What was a block that files
  were loaded into, one after the other, becomes a pointer that is set to what this returns.
  `BlockFree` is not called for it.
- `RiderModelsLoad` and the like in `model_files.c` give `const void *`.
- `BlockFree(file)` stays where it was, for files and blocks alike; it gives NULL.
- Nothing has to be waited for, but the scene or task that loads a file nobody holds yet still lets one
  step go by, as on the console with the fastest cartridge: its tasks start after its next routine.
  `RomLoadsLeft()` is not 0 until the next step begins.
- `RomLoadOverlay(...)` becomes `OverlayEnter(OVERLAY_X)` (`machine.h`); the race's
  `course_overlays[course]` becomes `OverlayEnter(OverlayOfCourse(race->course))`.

## Memory (`memory_blocks.c`)
- `void *BlockGet(s32 size)`, `void *TaskGetBlock(s32 size)`: cleared, aligned to 16, no limit. (The owner
  and `found` are gone: only files had an owner.) `SceneGetMemory(size)` as before.
- A block given back stays readable for four more ticks: the display draws from the last two.

## Scenes and tasks
- `SceneRunAll` runs in every tick. A running scene and its tasks are called in every tick; what the
  machinery itself does (a new scene begins, one ends, a load is there, an ended task goes) it does on
  whole steps, so a scene's first routine always runs in the first tick of a step.
- `TaskSetStep`, `SceneSetStep`: the new routine is called in the next tick. `TaskRunStep`,
  `SceneRunStep`: in this one too.
- `TaskSetStep(void (*)(void *))` and the like take routines with a record of their own: use the macros
  in `sbk2.h` (below).

## For the drawing lot: `sbk2.h`
- `Task`, `Scene` and the macros are right as they stand there (`waits` and `ended` are not used and can go).
  A file with the routines themselves defines `SBK_RAW_NAMES`.
- `PictureBuild(void)` is called at the end of every tick. `PictureDone`, `PictureSendWaiting`, the
  framebuffers and the scheduler are gone. `PictureInit(void)` once, after `BlockReset`.
- `frame_made` counts pictures, one a tick: who blinks by it uses `frame_counter`.

## Time
- `frame_counter` (u16, `main_loop.c`): the console's rounds, one for each whole step. `frame_counter & 1` blinks as it did.
- `TickRateSet(1)` before a recorded demo's race is made, `TickRateSet(2)` when it is over. It holds from the next
  whole step.

## Pads (`controllers.c`)
`pads_held`, `pads_stick_x`, `pads_stick_y` are read anew in every tick. `pads_pressed` and `pads_repeated` are given in the
first tick of a step only (0 in the other), and hold every press since the last one: a routine that runs on whole
steps misses none, one that runs in every tick sees it once. All are `s32 [4]`, the sticks `s8 [4]`.

## Saved game (`save.h`)
`SaveData *saved_game`, `GameInfo *session`. Old names of fields:

| Record | Was | Is |
|---|---|---|
| Progress, SaveData, Belongings | unk00 / unk08 / unk0C | mark / checksum / money |
| | course, course_seen | courses, battle_courses |
| | board, more_board, extras, unk42 | boards, new_boards |
| | special_board, unk4B | new_specials |
| | rider_open, unk4E.. | specials |
| | unk51 | scene_due |
| Session, Game, Settings, GameSetup, GameChoice, Purse, GameState | kind | mode |
| | player_count, rider, unk09, characters | players, riders |
| | rank, chapter (at 9) | riders[0] |
| | unk11 / unk15 | board_levels / colors |
| | unk1A, rounds_won | wins |
| | unk1F / unk20 / laps_chosen | no_coins / no_shops / choose_laps |
| | unk23, prize | scene |
| | unk24, boss, gives_prize | again |
| | unk25 | story_over |

`EepromReadAsk(slot, SaveData *to)` and the rest as before; the answer is there at once.

## For the drawing lot: the display (`platform/os/plat.h`, `thread.c`)
As in sbk1, with a tick on every retrace: `sbk_gfx_init(dir)`, `sbk_gfx_picture()` over and over on the pictures' own thread
(waits for the window's display), `sbk_gfx_present()` at each retrace without a window, `sbk_gfx_counts()`. The clock is
`sbk_count()`; `sbk_game_retrace()` is the beat the running tick began at, so two ticks' lists are 1 apart (2 when `tick_rate` is 1).
`host_window_seen()` is there, and the window takes any shape.

## For the converters
- `sbk_data_ptr`, `sbk_data_bytes`, `sbk_data_word` take addresses with the overlay's number (`0x820B00C0`), or without one: then
  they mean the main part, or what the part that `sbk_lift` is filling sees.
- `conv_segment_pointer(symbol, ...)`: `symbol` has the number too.
- A `FileId` (or `FileRef`) anywhere in initialised data is filled through `conv_file_at`.
- `platform/os/lift.c` is this lot's. The order is conv_models, sbk_lift, conv_sheets, conv_ground, conv_sounds, conv_program.

## Declarations the data is lifted by (`tools/globals.py`, report in `<out>/globals.txt`)
- An overlay's variable stays `extern`: one defined in C is an error, for `OverlayEnter` could not put it back.
- An array of pointers to arrays, with another such array right behind it, needs its bound (`rider_model_files[12]`).
- A display list in a table is `const Gfx *`, never `void *`; a table of functions says what they take, not `()`.
- `SmallLettersSet(const void *)`: `LoadPacked` gives const records.
