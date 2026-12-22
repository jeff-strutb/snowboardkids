# The records of the files (include/files_records.h, included by files.h; some in race.h and player.h, as said below)

`LoadPlain`/`LoadPacked` give them `const`, at once. Host order, pointers instead of offsets,
counts instead of end marks. What the game writes in, its task copies first.

| Record | Files | How the source read it | What to change |
|---|---|---|---|
| `SpriteSheet` | every sheet: course_second_files, course_shared_file_2 to 6, rider_shared_pictures, rider_set_pictures, places, shots_and_items, lap_sign, coin, all letters, shop frames, window marks, options, player counts, course pictures, designs, course marks, cutscene titles, credits pictures, sheet_kinds, shadow, fading row, box burst, trick trail, twin flash, growing light, logo and credits letters | `(u8 *)sheet + 8 + n * 0x10`, texels and palettes by offset | `sheet->pictures[n]` (image, palette, width, height, wide), `sheet->palettes[n]`, for 256 colours `sheet->wide[n]`. Size and format per picture are gone: `wide` says it. A task keeps `const SheetPicture *` or image and palette pointers. The image is width + 1 by height + 1. |
| `SpriteSheet.shade` | rider_shared_pictures | picture 0 bound as I (rider_shadow.c) | bind `sheet->shade`, 32 by 32 |
| `TileMapFile` | title backdrop, character marks, board and paint shop, choice background, story pictures, logos, album | header of halfwords, offsets | `map[row * columns + column]` is a tile's number, `tiles[]`, `pictures[tile.picture - 1]`, `palettes[tile.palette]` (already 256 colours when `wide`) |
| `MessageFile` | message_files (5) | groups and texts by offset | `file->groups[g].texts[n]` |
| `TextFile` | lesson words 40E1C0 | texts by offset | `file->texts[n]`, `count` 22 |
| `SongWordsFile` | song words 49BA20 | lines, count, times by offset | `file->lines[n]`; `times` NULL where it was -1 |
| `GroundFile` (race.h) | course_first_files | GroundInit walked the counts | point race.h's `Ground` into it. `left` was unk0A |
| `CourseWays` (player.h) | board_pictures_first, course_rider_pictures_1 to 3 | s32[4] offsets by rider number | `file->riders[number][cell]` |
| `CoinsFile` | coin_files | list at +4, ends below 0 | copy `places`, `count` of them |
| `ItemBoxesFile` | item_box_files | the same | read only |
| `LyingItemsFile` | lying_item_files | the same | copy (`shown` is written) |
| `TargetBoardsFile` | 4060A0 | the same | copy (`state` is written) |
| `PictureBoardsFile` | picture_board_files | corners and boards by offset | `corners[shape * 4]`, `places`, `count` |
| `RaceCorners` (race.h) | race_corners_file | race->unk44 corners, unk48 spots | `->corners`, `->spots` |
| `CornersFile` | flash corners 49B420, box burst corners 49B500 | Vtx rows | flash: `corners[kind * 4]`; burst: `corners[step * 24]`. The burst's program list took its vertices from segment 2: it needs them as a pointer |
| `MotionFile` | rider_motion_files, the motion files of actor_kinds | s32 words, offsets in halfwords | `motions[n]` (`BodyMotion`): `.bone_count`, `.links[bone]`, `.keys[bone]` (walk on to `time` 0), `places[key->place]`. A bone's motion keeps `const MotionKey *` |
| `RecordedInput` row (player.h) | board_pictures_second | Input a step | the file is the row itself, one for each thirtieth of a second. Recording writes to memory of its own |
| `RiderSnapshots` (race.h) | intro snapshots 40E870 | raw bytes of Player from 0x434 on | `riders[cut * 4 + rider]` is a whole Player; what lies from `place` on is copied |
| `TownPaths` | town paths 419440 | s16 row, town_path_lengths to find a path | `paths[n]`: how many points, then x, z of each; town_path_lengths is not needed any more |
| `CutsceneScript` | cutscene_places' scripts | Script, 0x78C0 bytes | copy the record. An event's `data` holds its command's settings record at the console's offsets in host order: cast `data.bytes` to it as before, the records of settings hold no pointers |

- A file's `FileId` and its users: `files.md`. The converters: `convert/sheets.c` (`conv_sheets`), `convert/ground.c`
  (`conv_ground`, the way through all the rest), `motions.c`, `texts.c`, `places.c`, `inputs.c`, `scripts.c`, `records.h`.
- `RiderSnapshots`: `riders[n].target.next` and `.at` are NULL in the file (they were the console's addresses). Who puts a
  snapshot over a rider keeps the rider's own two.
- The box bursts' vertices: `CornersFile.corners + step * 24` goes to the program's list as `gxVertices` names them (models.md).
