# The models: what the build makes of them

`convert/models.c`, `convert/lists.c`. Every list a model of the game has is converted once, in 162 files
of shapes, with 162 files of pictures and 16 paints.

## For who draws and loads models
- `ModelLists.pass[n]` in an initialised table is a native list after the build; the tables stay as they are.
- A list points at its vertices and pictures, each picture with its own palette. A file of shapes goes with one
  file of pictures only (`files.md`), so a rider's look, a face or a course is chosen by its lists.
- The one thing chosen in play is a snowboard's paint: `gxModelFiles(list, shapes, pictures, paint)` before the model,
  paint being what `BoardPaintLoad` gives. Boards 0 to 8 take it, 9 to 17 have a design of their own.
- A list may be NULL though the cartridge has a number there: nothing draws it.
- No list is changed in play, and no vertices of a model either. The game makes vertices itself only for the shadows
  (`rider_shadow.c`, `actor_shadow.c`), in the frame's memory.
- The two bursts (`box_burst_list`, `town_box_burst_list`) take their 24 vertices from the caller: `gxVertices` with
  `corners + step * 24` in place of segment 2.

## Lists that draw with the picture of their caller
They load none, and what is bound before them stays: the strips of the courses (`course_*_strip*`), `light_sheet_lists`,
the UFO's beam, `light_spot_lists`, `light_spot_flat_lists`, the sliding things of the places JUNGLE and JUNGLE2.
Their callers bind it (`scrolling_strip.c`, `fading_sheet.c`, `sliding_texture.c`, `light_spot.c`, `growing_light.c`).

## For the drawer
- What the shapes hold: vertices (at most 32), one and two triangles, calls, culls (slots 0 to 7), geometry modes, other
  modes, the combiner, the environment's colour, the texture's scale, bindings of slot 0. No matrix, no level of
  detail in a texture, no second tile, no detail texture: there is none on the cartridge.
- A picture of colours has 16 or 256; it repeats by its masks, and windows are up to 512 texels wide and high.
- The riders' parts in `rider_lists` (not `rider_plain_lists`): a list of one vertex, then `GX_NEARER` twice and `GX_JUMP`. The depths
  are, through the race's lens (near 20, far 3800), 150 and 600 units from the eye; the third was past every far end,
  so it holds for all the rest.
- The program's own lists: thirteen, in place (`conv_program_list`); what a sync or a loading was is `GX_NOP`.

## For the tools (`globals.py`, `lift.c`, `romdata.c`)
- A `FileRef` (canonical type: the enum `FileId`) is filled with `conv_file_at(word)`.
- An address whose first byte is 1 is a list in a file of shapes: `conv_segment_pointer(symbol, offset, value, CONV_GFX)`.
- `sbk_data_word` and `sbk_data_bytes` are asked for addresses as `tools/sbk2` writes them (`830B1140` is an overlay's).
- Order: `conv_models`, `sbk_lift`, `conv_sheets`, `conv_ground`, `conv_sounds`, `conv_program`.
