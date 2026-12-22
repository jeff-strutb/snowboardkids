# The files

Made by `tools/files.py`, whose list runs through the cartridge without a gap; a change goes there.

- `LoadPlain(FILE_X)`, `LoadPacked(FILE_X)` give the record named under each heading, const.
- The old name of a file in the source and its `FileId` stand side by side in
  `build-notes/files-renames.txt`. A second name in an old call was where the file ends: it goes, with the size.
- In initialised tables a file is a `RawFile` or a `PackedFile` (`files.h`); `.file` is the `FileId`,
  `FILE_NONE` where the table has none. `{start, end}` and `{start, end, size}` declared as such are filled
  by the build; where the size has 16 bits it is a `RawFile` and the table's own fields behind it.
- For the build: `conv_file(FILE_X, &size)` gives a file's bytes, `conv_file_at(start)` the `FileId`
  of a place on the cartridge (0 gives `FILE_NONE`, a place where no file starts ends the build),
  `conv_file_kind(FILE_X)` its kind (`KIND_SHEET` and so on, as the headings below), to go through all of one kind.
- A model's shapes go with one file of pictures only, named in the last column. How they are drawn:
  `build-notes/models.md`.


## The shapes of models: display lists and their vertices: `ShapesFile`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_COURSE_THINGS_SHAPES` | plain, 0x1DD0 | CommonLoadPlainFile, course/course_files.c | `FILE_COURSE_THINGS_PICTURES` |
| `FILE_COURSE_0_SHAPES` | plain, 0x9210 | CourseLoadPlainFile(0) | `FILE_COURSE_0_PICTURES` |
| `FILE_COURSE_1_SHAPES` | plain, 0xB950 | CourseLoadPlainFile(1) | `FILE_COURSE_1_PICTURES` |
| `FILE_COURSE_2_SHAPES` | plain, 0xC230 | CourseLoadPlainFile(2) | `FILE_COURSE_2_PICTURES` |
| `FILE_COURSE_3_SHAPES` | plain, 0xBEB0 | CourseLoadPlainFile(3) | `FILE_COURSE_3_PICTURES` |
| `FILE_COURSE_4_SHAPES` | plain, 0xC2D0 | CourseLoadPlainFile(4) | `FILE_COURSE_4_PICTURES` |
| `FILE_COURSE_5_SHAPES` | plain, 0xD990 | CourseLoadPlainFile(5) | `FILE_COURSE_5_PICTURES` |
| `FILE_COURSE_6_SHAPES` | plain, 0xAB30 | CourseLoadPlainFile(6) | `FILE_COURSE_6_PICTURES` |
| `FILE_COURSE_7_SHAPES` | plain, 0xB850 | CourseLoadPlainFile(7) | `FILE_COURSE_7_PICTURES` |
| `FILE_COURSE_8_SHAPES` | plain, 0xE570 | CourseLoadPlainFile(8) | `FILE_COURSE_8_PICTURES` |
| `FILE_COURSE_9_SHAPES` | plain, 0xDDE0 | CourseLoadPlainFile(9) | `FILE_COURSE_9_PICTURES` |
| `FILE_COURSE_10_SHAPES` | plain, 0xAAB0 | CourseLoadPlainFile(10) | `FILE_COURSE_10_PICTURES` |
| `FILE_COURSE_11_SHAPES` | plain, 0xA510 | CourseLoadPlainFile(11) | `FILE_COURSE_11_PICTURES` |
| `FILE_COURSE_12_SHAPES` | plain, 0xF090 | CourseLoadPlainFile(12) | `FILE_COURSE_12_PICTURES` |
| `FILE_COURSE_13_SHAPES` | plain, 0xEB20 | CourseLoadPlainFile(13) | `FILE_COURSE_13_PICTURES` |
| `FILE_COURSE_14_SHAPES` | plain, 0x8200 | CourseLoadPlainFile(14), course_plain_files[15] | `FILE_COURSE_14_PICTURES` |
| `FILE_RIDER_SLASH_0_SHAPES` | plain, 0x2E60 | RiderModelLoad(0, 0) | `FILE_RIDER_SLASH_0_PICTURES` |
| `FILE_RIDER_SLASH_1_SHAPES` | plain, 0x2D30 | RiderModelLoad(0, 1) | `FILE_RIDER_SLASH_1_PICTURES` |
| `FILE_RIDER_SLASH_2_SHAPES` | plain, 0x3430 | RiderModelLoad(0, 2) | `FILE_RIDER_SLASH_2_PICTURES` |
| `FILE_RIDER_SLASH_3_SHAPES` | plain, 0x2AC0 | RiderModelLoad(0, 3) | `FILE_RIDER_SLASH_3_PICTURES` |
| `FILE_RIDER_NANCY_0_SHAPES` | plain, 0x2A80 | RiderModelLoad(1, 0) | `FILE_RIDER_NANCY_0_PICTURES` |
| `FILE_RIDER_NANCY_1_SHAPES` | plain, 0x2C40 | RiderModelLoad(1, 1) | `FILE_RIDER_NANCY_1_PICTURES` |
| `FILE_RIDER_NANCY_2_SHAPES` | plain, 0x2D90 | RiderModelLoad(1, 2) | `FILE_RIDER_NANCY_2_PICTURES` |
| `FILE_RIDER_NANCY_3_SHAPES` | plain, 0x2860 | RiderModelLoad(1, 3) | `FILE_RIDER_NANCY_3_PICTURES` |
| `FILE_RIDER_JAM_0_SHAPES` | plain, 0x2AC0 | RiderModelLoad(2, 0) | `FILE_RIDER_JAM_0_PICTURES` |
| `FILE_RIDER_JAM_1_SHAPES` | plain, 0x3110 | RiderModelLoad(2, 1) | `FILE_RIDER_JAM_1_PICTURES` |
| `FILE_RIDER_JAM_2_SHAPES` | plain, 0x2870 | RiderModelLoad(2, 2) | `FILE_RIDER_JAM_2_PICTURES` |
| `FILE_RIDER_JAM_3_SHAPES` | plain, 0x2E20 | RiderModelLoad(2, 3) | `FILE_RIDER_JAM_3_PICTURES` |
| `FILE_RIDER_LINDA_0_SHAPES` | plain, 0x2BF0 | RiderModelLoad(3, 0) | `FILE_RIDER_LINDA_0_PICTURES` |
| `FILE_RIDER_LINDA_1_SHAPES` | plain, 0x29A0 | RiderModelLoad(3, 1) | `FILE_RIDER_LINDA_1_PICTURES` |
| `FILE_RIDER_LINDA_2_SHAPES` | plain, 0x2AC0 | RiderModelLoad(3, 2) | `FILE_RIDER_LINDA_2_PICTURES` |
| `FILE_RIDER_LINDA_3_SHAPES` | plain, 0x2790 | RiderModelLoad(3, 3) | `FILE_RIDER_LINDA_3_PICTURES` |
| `FILE_RIDER_TOMMY_0_SHAPES` | plain, 0x3260 | RiderModelLoad(4, 0) | `FILE_RIDER_TOMMY_0_PICTURES` |
| `FILE_RIDER_TOMMY_1_SHAPES` | plain, 0x34A0 | RiderModelLoad(4, 1) | `FILE_RIDER_TOMMY_1_PICTURES` |
| `FILE_RIDER_TOMMY_2_SHAPES` | plain, 0x3430 | RiderModelLoad(4, 2) | `FILE_RIDER_TOMMY_2_PICTURES` |
| `FILE_RIDER_TOMMY_3_SHAPES` | plain, 0x3540 | RiderModelLoad(4, 3) | `FILE_RIDER_TOMMY_3_PICTURES` |
| `FILE_RIDER_WENDY_0_SHAPES` | plain, 0x3070 | RiderModelLoad(5, 0) | `FILE_RIDER_WENDY_0_PICTURES` |
| `FILE_RIDER_WENDY_1_SHAPES` | plain, 0x3130 | RiderModelLoad(5, 1) | `FILE_RIDER_WENDY_1_PICTURES` |
| `FILE_RIDER_WENDY_2_SHAPES` | plain, 0x2F00 | RiderModelLoad(5, 2) | `FILE_RIDER_WENDY_2_PICTURES` |
| `FILE_RIDER_WENDY_3_SHAPES` | plain, 0x2B40 | RiderModelLoad(5, 3) | `FILE_RIDER_WENDY_3_PICTURES` |
| `FILE_RIDER_BLACK_0_SHAPES` | plain, 0x3360 | RiderModelLoad(6, 0) | `FILE_RIDER_BLACK_0_PICTURES` |
| `FILE_RIDER_BLACK_1_SHAPES` | plain, 0x33A0 | RiderModelLoad(6, 1) | `FILE_RIDER_BLACK_1_PICTURES` |
| `FILE_RIDER_BLACK_2_SHAPES` | plain, 0x3640 | RiderModelLoad(6, 2) | `FILE_RIDER_BLACK_2_PICTURES` |
| `FILE_RIDER_BLACK_3_SHAPES` | plain, 0x3390 | RiderModelLoad(6, 3) | `FILE_RIDER_BLACK_3_PICTURES` |
| `FILE_RIDER_PEN_0_SHAPES` | plain, 0x2370 | RiderModelLoad(7, 0) | `FILE_RIDER_PEN_0_PICTURES` |
| `FILE_RIDER_PEN_1_SHAPES` | plain, 0x2720 | RiderModelLoad(7, 1) | `FILE_RIDER_PEN_1_PICTURES` |
| `FILE_RIDER_PEN_2_SHAPES` | plain, 0x22E0 | RiderModelLoad(7, 2) | `FILE_RIDER_PEN_2_PICTURES` |
| `FILE_RIDER_PEN_3_SHAPES` | plain, 0x22B0 | RiderModelLoad(7, 3) | `FILE_RIDER_PEN_3_PICTURES` |
| `FILE_RIDER_DOG_0_SHAPES` | plain, 0x2DF0 | RiderModelLoad(8, 0) | `FILE_RIDER_DOG_0_PICTURES` |
| `FILE_RIDER_DOG_1_SHAPES` | plain, 0x2C90 | RiderModelLoad(8, 1) | `FILE_RIDER_DOG_1_PICTURES` |
| `FILE_RIDER_DOG_2_SHAPES` | plain, 0x2A70 | RiderModelLoad(8, 2) | `FILE_RIDER_DOG_2_PICTURES` |
| `FILE_RIDER_DOG_3_SHAPES` | plain, 0x3330 | RiderModelLoad(8, 3) | `FILE_RIDER_DOG_3_PICTURES` |
| `FILE_RIDER_DINOS_SHAPES` | plain, 0x14D0 | RiderModelLoad(9, 0), RiderModelLoad(9, 1), RiderModelLoad(9, 2), RiderModelLoad(9, 3) | `FILE_RIDER_DINOS_PICTURES` |
| `FILE_RIDER_SNOW_SHAPES` | plain, 0x510 | RiderModelLoad(10, 0), RiderModelLoad(10, 1), RiderModelLoad(10, 2), RiderModelLoad(10, 3) | `FILE_RIDER_SNOW_PICTURES` |
| `FILE_RIDER_ROBO_SHAPES` | plain, 0x3480 | RiderModelLoad(11, 0), RiderModelLoad(11, 1), RiderModelLoad(11, 2), RiderModelLoad(11, 3) | `FILE_RIDER_ROBO_PICTURES` |
| `FILE_BOARD_0_SHAPES` | plain, 0x160 | BoardModelLoad(0) | `FILE_BOARD_0_PICTURES` and a paint |
| `FILE_BOARD_1_SHAPES` | plain, 0x160 | BoardModelLoad(1) | `FILE_BOARD_1_PICTURES` and a paint |
| `FILE_BOARD_2_SHAPES` | plain, 0x160 | BoardModelLoad(2) | `FILE_BOARD_2_PICTURES` and a paint |
| `FILE_BOARD_3_SHAPES` | plain, 0x170 | BoardModelLoad(3) | `FILE_BOARD_3_PICTURES` and a paint |
| `FILE_BOARD_4_SHAPES` | plain, 0x170 | BoardModelLoad(4) | `FILE_BOARD_4_PICTURES` and a paint |
| `FILE_BOARD_5_SHAPES` | plain, 0x170 | BoardModelLoad(5) | `FILE_BOARD_5_PICTURES` and a paint |
| `FILE_BOARD_6_SHAPES` | plain, 0x150 | BoardModelLoad(6) | `FILE_BOARD_6_PICTURES` and a paint |
| `FILE_BOARD_7_SHAPES` | plain, 0x150 | BoardModelLoad(7) | `FILE_BOARD_7_PICTURES` and a paint |
| `FILE_BOARD_8_SHAPES` | plain, 0x150 | BoardModelLoad(8) | `FILE_BOARD_8_PICTURES` and a paint |
| `FILE_BOARD_9_SHAPES` | plain, 0x170 | BoardModelLoad(9) | `FILE_BOARD_9_PICTURES` |
| `FILE_BOARD_10_SHAPES` | plain, 0x140 | BoardModelLoad(10) | `FILE_BOARD_10_PICTURES` |
| `FILE_BOARD_11_SHAPES` | plain, 0x150 | BoardModelLoad(11) | `FILE_BOARD_11_PICTURES` |
| `FILE_BOARD_12_SHAPES` | plain, 0x120 | BoardModelLoad(12) | `FILE_BOARD_12_PICTURES` |
| `FILE_BOARD_13_SHAPES` | plain, 0x110 | BoardModelLoad(13) | `FILE_BOARD_13_PICTURES` |
| `FILE_BOARD_14_SHAPES` | plain, 0x110 | BoardModelLoad(14) | `FILE_BOARD_14_PICTURES` |
| `FILE_BOARD_15_SHAPES` | plain, 0x1B0 | BoardModelLoad(15) | `FILE_BOARD_15_PICTURES` |
| `FILE_BOARD_16_SHAPES` | plain, 0x150 | BoardModelLoad(16) | `FILE_BOARD_16_PICTURES` |
| `FILE_BOARD_17_SHAPES` | plain, 0x170 | BoardModelLoad(17) | `FILE_BOARD_17_PICTURES` |
| `FILE_CHARACTER_MARKS_SHAPES` | plain, 0x190 | menu/character_marks.c | `FILE_CHARACTER_MARKS_PICTURES` |
| `FILE_ACTOR_LIFT_TABLE_3_SHAPES` | plain, 0x190 | actor kind 95 | `FILE_ACTOR_LIFT_TABLE_3_PICTURES` |
| `FILE_ACTOR_LIFT_TABLE_2_SHAPES` | plain, 0x3D0 | actor kind 94 | `FILE_ACTOR_LIFT_TABLE_2_PICTURES` |
| `FILE_PLACE_LINDA_ROOM_B_SHAPES` | plain, 0x4A0 | place kind 5 | `FILE_PLACE_LINDA_ROOM_B_PICTURES` |
| `FILE_ACTOR_LIFT_TABLE_1_SHAPES` | plain, 0x190 | actor kind 91 | `FILE_ACTOR_LIFT_TABLE_1_PICTURES` |
| `FILE_ACTOR_LIFT_TABLE_0_SHAPES` | plain, 0x300 | actor kind 90 | `FILE_ACTOR_LIFT_TABLE_0_PICTURES` |
| `FILE_PLACE_LINDA_ROOM_P_SHAPES` | plain, 0x4B0 | place kind 4 | `FILE_PLACE_LINDA_ROOM_P_PICTURES` |
| `FILE_ACTOR_DOOR_SHAPES` | plain, 0x5C0 | actor kind 89 | `FILE_ACTOR_DOOR_PICTURES` |
| `FILE_ACTOR_BOMB_2_SHAPES` | plain, 0x280 | actor kind 79, held kind 16 | `FILE_ACTOR_BOMB_2_PICTURES` |
| `FILE_PLACE_HAUNTED_SHAPES` | plain, 0x850 | place kind 11 | `FILE_PLACE_HAUNTED_PICTURES` |
| `FILE_HELD_15_SHAPES` | plain, 0x220 | held kind 15 | `FILE_HELD_15_PICTURES` |
| `FILE_ACTOR_ROBOT_SHAPES` | plain, 0x1A50 | actor kind 69, actor kind 112 | `FILE_ACTOR_ROBOT_PICTURES` |
| `FILE_ACTOR_BURGER_SHAPES` | plain, 0x190 | actor kind 68, held kind 5 | `FILE_ACTOR_BURGER_PICTURES` |
| `FILE_ACTOR_HELICOPTER_SHAPES` | plain, 0x8A0 | actor kind 67 | `FILE_ACTOR_HELICOPTER_PICTURES` |
| `FILE_ACTOR_RABBIT_SHAPES` | plain, 0x280 | actor kind 64, actor kind 113 | `FILE_ACTOR_RABBIT_PICTURES` |
| `FILE_ACTOR_PRESENT_0_SHAPES` | plain, 0x150 | actor kind 62 | `FILE_ACTOR_PRESENT_0_PICTURES` |
| `FILE_ACTOR_PRESENT_1_SHAPES` | plain, 0x150 | actor kind 63 | `FILE_ACTOR_PRESENT_1_PICTURES` |
| `FILE_HELD_1_SHAPES` | plain, 0x150 | held kind 1 | `FILE_HELD_1_PICTURES` |
| `FILE_HELD_2_SHAPES` | plain, 0x150 | held kind 2 | `FILE_HELD_2_PICTURES` |
| `FILE_ACTOR_DISH_SHAPES` | plain, 0x1C0 | actor kind 59, held kind 13 | `FILE_ACTOR_DISH_PICTURES` |
| `FILE_ACTOR_PARCEL_SHAPES` | plain, 0x1F0 | actor kind 49 | `FILE_ACTOR_PARCEL_PICTURES` |
| `FILE_ACTOR_TABLE_SHAPES` | plain, 0x260 | actor kind 48 | `FILE_ACTOR_TABLE_PICTURES` |
| `FILE_ACTOR_RADIO_SHAPES` | plain, 0x2D0 | actor kind 47 | `FILE_ACTOR_RADIO_PICTURES` |
| `FILE_ACTOR_POT_SHAPES` | plain, 0x3C0 | actor kind 14, held kind 12 | `FILE_ACTOR_POT_PICTURES` |
| `FILE_ACTOR_CUP_SHAPES` | plain, 0x440 | actor kind 13, held kind 11 | `FILE_ACTOR_CUP_PICTURES` |
| `FILE_ACTOR_CHAIR_SHAPES` | plain, 0x1E0 | actor kind 12 | `FILE_ACTOR_CHAIR_PICTURES` |
| `FILE_ACTOR_SNOWMAN_3_SHAPES` | plain, 0x5C0 | actor kind 60 | `FILE_ACTOR_SNOWMAN_3_PICTURES` |
| `FILE_ACTOR_SNOWMAN_2_SHAPES` | plain, 0x3D0 | actor kind 15 | `FILE_ACTOR_SNOWMAN_2_PICTURES` |
| `FILE_PLACE_TOWN_SHAPES` | plain, 0x2260 | place kind 0, place kind 1, place kind 7 | `FILE_PLACE_TOWN_PICTURES` |
| `FILE_PLACE_JUNGLE_SHAPES` | plain, 0xB40 | place kind 8 | `FILE_PLACE_JUNGLE_PICTURES` |
| `FILE_PLACE_JUNGLE_2_SHAPES` | plain, 0xD60 | place kind 12 | `FILE_PLACE_JUNGLE_2_PICTURES` |
| `FILE_PLACE_SPACE_SHAPES` | plain, 0xD30 | place kind 9 | `FILE_PLACE_SPACE_PICTURES` |
| `FILE_PLACE_YAMA_SHAPES` | plain, 0x10B0 | place kind 2 | `FILE_PLACE_YAMA_PICTURES` |
| `FILE_PLACE_YAMA_NIGHT_SHAPES` | plain, 0xF60 | place kind 3 | `FILE_PLACE_YAMA_NIGHT_PICTURES` |
| `FILE_ACTOR_UFO_SHAPES` | plain, 0x7E0 | actor kind 19, actor kind 115 | `FILE_ACTOR_UFO_PICTURES` |
| `FILE_PLACE_WENDY_HOUSE_SHAPES` | plain, 0xB90 | place kind 6 | `FILE_PLACE_WENDY_HOUSE_PICTURES` |
| `FILE_PLACE_ISLAND_SHAPES` | plain, 0xFC0 | place kind 10 | `FILE_PLACE_ISLAND_PICTURES` |
| `FILE_ACTOR_BUS_SHAPES` | plain, 0x4A0 | actor kind 18 | `FILE_ACTOR_BUS_PICTURES` |
| `FILE_ROCKET_FAN_SHAPES` | plain, 0x3D0 | menu/rocket_fan.c | `FILE_ROCKET_FAN_PICTURES` |
| `FILE_GROWING_MARK_SHAPES` | plain, 0x550 | rider/growing_mark.c | `FILE_GROWING_MARK_PICTURES` |
| `FILE_ACTOR_NEWSPAPER_SHAPES` | plain, 0x130 | actor kind 39, held kind 6 | `FILE_ACTOR_NEWSPAPER_PICTURES` |
| `FILE_ACTOR_POST_SHAPES` | plain, 0x210 | actor kind 38 | `FILE_ACTOR_POST_PICTURES` |
| `FILE_ACTOR_POSTER_SHAPES` | plain, 0x230 | actor kind 37 | `FILE_ACTOR_POSTER_PICTURES` |
| `FILE_ACTOR_CAKE_SHAPES` | plain, 0x390 | actor kind 36 | `FILE_ACTOR_CAKE_PICTURES` |
| `FILE_ACTOR_CRAB_SHAPES` | plain, 0x2A0 | actor kind 33, actor kind 116, held kind 8 | `FILE_ACTOR_CRAB_PICTURES` |
| `FILE_ACTOR_CAKE_EATEN_SHAPES` | plain, 0x200 | actor kind 35 | `FILE_ACTOR_CAKE_EATEN_PICTURES` |
| `FILE_ACTOR_ITEM_BOX_L_SHAPES` | plain, 0x280 | actor kind 32, held kind 14 | `FILE_ACTOR_ITEM_BOX_L_PICTURES` |
| `FILE_ACTOR_ITEM_BOX_O_SHAPES` | plain, 0x530 | actor kind 29 | `FILE_ACTOR_ITEM_BOX_O_PICTURES` |
| `FILE_ACTOR_KEY_O_SHAPES` | plain, 0x1B0 | actor kind 30 | `FILE_ACTOR_KEY_O_PICTURES` |
| `FILE_ACTOR_KEY_L_SHAPES` | plain, 0x1B0 | actor kind 31 | `FILE_ACTOR_KEY_L_PICTURES` |
| `FILE_ACTOR_MOUSE_SHAPES` | plain, 0x380 | actor kind 34 | `FILE_ACTOR_MOUSE_PICTURES` |
| `FILE_FACES_SLASH_0_SHAPES` | plain, 0x14B0 | FaceSet 0 of SLASH | `FILE_FACES_SLASH_0_PICTURES` |
| `FILE_FACES_SLASH_1_SHAPES` | plain, 0x16A0 | FaceSet 1 of SLASH | `FILE_FACES_SLASH_1_PICTURES` |
| `FILE_FACES_SLASH_2_SHAPES` | plain, 0x1FD0 | FaceSet 2 of SLASH | `FILE_FACES_SLASH_2_PICTURES` |
| `FILE_FACES_SLASH_3_SHAPES` | plain, 0x16E0 | FaceSet 3 of SLASH | `FILE_FACES_SLASH_3_PICTURES` |
| `FILE_FACES_NANCY_0_SHAPES` | plain, 0xD50 | FaceSet 0 of NANCY | `FILE_FACES_NANCY_0_PICTURES` |
| `FILE_FACES_NANCY_1_SHAPES` | plain, 0xB90 | FaceSet 1 of NANCY | `FILE_FACES_NANCY_1_PICTURES` |
| `FILE_FACES_NANCY_2_SHAPES` | plain, 0xB70 | FaceSet 2 of NANCY | `FILE_FACES_NANCY_2_PICTURES` |
| `FILE_FACES_NANCY_3_SHAPES` | plain, 0xB90 | FaceSet 3 of NANCY | `FILE_FACES_NANCY_3_PICTURES` |
| `FILE_FACES_JAM_0_SHAPES` | plain, 0xE20 | FaceSet 0 of JAM | `FILE_FACES_JAM_0_PICTURES` |
| `FILE_FACES_JAM_1_SHAPES` | plain, 0x1090 | FaceSet 1 of JAM | `FILE_FACES_JAM_1_PICTURES` |
| `FILE_FACES_JAM_2_SHAPES` | plain, 0xF80 | FaceSet 2 of JAM | `FILE_FACES_JAM_2_PICTURES` |
| `FILE_FACES_JAM_3_SHAPES` | plain, 0x1670 | FaceSet 3 of JAM | `FILE_FACES_JAM_3_PICTURES` |
| `FILE_FACES_LINDA_0_SHAPES` | plain, 0xAA0 | FaceSet 0 of LINDA | `FILE_FACES_LINDA_0_PICTURES` |
| `FILE_FACES_LINDA_1_SHAPES` | plain, 0xAA0 | FaceSet 1 of LINDA | `FILE_FACES_LINDA_1_PICTURES` |
| `FILE_FACES_LINDA_2_SHAPES` | plain, 0xA50 | FaceSet 2 of LINDA | `FILE_FACES_LINDA_2_PICTURES` |
| `FILE_FACES_LINDA_3_SHAPES` | plain, 0xAA0 | FaceSet 3 of LINDA | `FILE_FACES_LINDA_3_PICTURES` |
| `FILE_FACES_TOMMY_0_SHAPES` | plain, 0xD70 | FaceSet 0 of TOMMY | `FILE_FACES_TOMMY_0_PICTURES` |
| `FILE_FACES_TOMMY_1_SHAPES` | plain, 0xEE0 | FaceSet 1 of TOMMY | `FILE_FACES_TOMMY_1_PICTURES` |
| `FILE_FACES_TOMMY_2_SHAPES` | plain, 0xC60 | FaceSet 2 of TOMMY | `FILE_FACES_TOMMY_2_PICTURES` |
| `FILE_FACES_TOMMY_3_SHAPES` | plain, 0xD50 | FaceSet 3 of TOMMY | `FILE_FACES_TOMMY_3_PICTURES` |
| `FILE_FACES_WENDY_0_SHAPES` | plain, 0x840 | FaceSet 0 of WENDY | `FILE_FACES_WENDY_0_PICTURES` |
| `FILE_FACES_WENDY_1_SHAPES` | plain, 0x620 | FaceSet 1 of WENDY | `FILE_FACES_WENDY_1_PICTURES` |
| `FILE_FACES_WENDY_2_SHAPES` | plain, 0x660 | FaceSet 2 of WENDY | `FILE_FACES_WENDY_2_PICTURES` |
| `FILE_FACES_WENDY_3_SHAPES` | plain, 0x750 | FaceSet 3 of WENDY | `FILE_FACES_WENDY_3_PICTURES` |
| `FILE_FACES_BLACK_SHAPES` | plain, 0x1E80 | FaceSet 0 of BLACK, FaceSet 1 of BLACK, FaceSet 2 of BLACK, FaceSet 3 of BLACK | `FILE_FACES_BLACK_PICTURES` |
| `FILE_FACES_PEN_SHAPES` | plain, 0x300 | FaceSet 0 of PEN, FaceSet 1 of PEN, FaceSet 2 of PEN, FaceSet 3 of PEN | `FILE_FACES_PEN_PICTURES` |
| `FILE_IRIS_0_SHAPES` | plain, 0xB0 | iris_files[0] | `FILE_IRIS_0_PICTURES` |
| `FILE_IRIS_1_SHAPES` | plain, 0xA0 | iris_files[1] | `FILE_IRIS_1_PICTURES` |
| `FILE_HELD_0_SHAPES` | plain, 0x160 | held kind 0 | `FILE_HELD_0_PICTURES` |
| `FILE_LIGHT_SPOT_SHAPES` | plain, 0xB0 | menu/light_spot.c | `FILE_LIGHT_SPOT_PICTURES` |
| `FILE_GROWING_LIGHT_SHAPES` | plain, 0xB0 | menu/growing_light.c, menu/light_spot.c | `FILE_GROWING_LIGHT_PICTURES` |
| `FILE_HELD_3_SHAPES` | plain, 0xE0 | held kind 3 | `FILE_HELD_3_PICTURES` |
| `FILE_HELD_17_SHAPES` | plain, 0xE0 | held kind 17 | `FILE_HELD_17_PICTURES` |
| `FILE_HELD_4_SHAPES` | plain, 0x110 | held kind 4 | `FILE_HELD_4_PICTURES` |
| `FILE_HELD_7_SHAPES` | plain, 0x1B0 | held kind 7 | `FILE_HELD_7_PICTURES` |
| `FILE_HELD_9_SHAPES` | plain, 0x1B0 | held kind 9 | `FILE_HELD_9_PICTURES` |
| `FILE_HELD_10_SHAPES` | plain, 0x1B0 | held kind 10 | `FILE_HELD_10_PICTURES` |
| `FILE_HELD_18_SHAPES` | plain, 0x310 | held kind 18 | `FILE_HELD_18_PICTURES` |

## The models' pictures, and most of their vertices: `PicturesFile`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_COURSE_THINGS_PICTURES` | 0x5740 | CommonLoadPackedFile, course/course_files.c | `FILE_COURSE_THINGS_SHAPES` |
| `FILE_COURSE_0_PICTURES` | 0x14CB0 | CourseLoadThirdFile(0) | `FILE_COURSE_0_SHAPES` |
| `FILE_COURSE_1_PICTURES` | 0x1D560 | CourseLoadThirdFile(1) | `FILE_COURSE_1_SHAPES` |
| `FILE_COURSE_2_PICTURES` | 0x182B0 | CourseLoadThirdFile(2) | `FILE_COURSE_2_SHAPES` |
| `FILE_COURSE_3_PICTURES` | 0x181D0 | CourseLoadThirdFile(3) | `FILE_COURSE_3_SHAPES` |
| `FILE_COURSE_4_PICTURES` | 0x1C6C0 | CourseLoadThirdFile(4) | `FILE_COURSE_4_SHAPES` |
| `FILE_COURSE_5_PICTURES` | 0x21480 | CourseLoadThirdFile(5) | `FILE_COURSE_5_SHAPES` |
| `FILE_COURSE_6_PICTURES` | 0x176D0 | CourseLoadThirdFile(6) | `FILE_COURSE_6_SHAPES` |
| `FILE_COURSE_7_PICTURES` | 0x19040 | CourseLoadThirdFile(7) | `FILE_COURSE_7_SHAPES` |
| `FILE_COURSE_8_PICTURES` | 0x27BE0 | CourseLoadThirdFile(8) | `FILE_COURSE_8_SHAPES` |
| `FILE_COURSE_9_PICTURES` | 0x25EA0 | CourseLoadThirdFile(9) | `FILE_COURSE_9_SHAPES` |
| `FILE_COURSE_10_PICTURES` | 0x1C050 | CourseLoadThirdFile(10) | `FILE_COURSE_10_SHAPES` |
| `FILE_COURSE_11_PICTURES` | 0x1ACD0 | CourseLoadThirdFile(11) | `FILE_COURSE_11_SHAPES` |
| `FILE_COURSE_12_PICTURES` | 0x20640 | CourseLoadThirdFile(12) | `FILE_COURSE_12_SHAPES` |
| `FILE_COURSE_13_PICTURES` | 0x20210 | CourseLoadThirdFile(13) | `FILE_COURSE_13_SHAPES` |
| `FILE_COURSE_14_PICTURES` | 0x16160 | CourseLoadThirdFile(14), course_third_files[15] | `FILE_COURSE_14_SHAPES` |
| `FILE_RIDER_SLASH_0_PICTURES` | 0x45A0 | RiderPicturesLoad(0, 0) | `FILE_RIDER_SLASH_0_SHAPES` |
| `FILE_RIDER_SLASH_1_PICTURES` | 0x4870 | RiderPicturesLoad(0, 1) | `FILE_RIDER_SLASH_1_SHAPES` |
| `FILE_RIDER_SLASH_2_PICTURES` | 0x54D0 | RiderPicturesLoad(0, 2) | `FILE_RIDER_SLASH_2_SHAPES` |
| `FILE_RIDER_SLASH_3_PICTURES` | 0x48E0 | RiderPicturesLoad(0, 3) | `FILE_RIDER_SLASH_3_SHAPES` |
| `FILE_RIDER_NANCY_0_PICTURES` | 0x42A0 | RiderPicturesLoad(1, 0) | `FILE_RIDER_NANCY_0_SHAPES` |
| `FILE_RIDER_NANCY_1_PICTURES` | 0x43F0 | RiderPicturesLoad(1, 1) | `FILE_RIDER_NANCY_1_SHAPES` |
| `FILE_RIDER_NANCY_2_PICTURES` | 0x43E0 | RiderPicturesLoad(1, 2) | `FILE_RIDER_NANCY_2_SHAPES` |
| `FILE_RIDER_NANCY_3_PICTURES` | 0x4120 | RiderPicturesLoad(1, 3) | `FILE_RIDER_NANCY_3_SHAPES` |
| `FILE_RIDER_JAM_0_PICTURES` | 0x4300 | RiderPicturesLoad(2, 0) | `FILE_RIDER_JAM_0_SHAPES` |
| `FILE_RIDER_JAM_1_PICTURES` | 0x4D10 | RiderPicturesLoad(2, 1) | `FILE_RIDER_JAM_1_SHAPES` |
| `FILE_RIDER_JAM_2_PICTURES` | 0x4640 | RiderPicturesLoad(2, 2) | `FILE_RIDER_JAM_2_SHAPES` |
| `FILE_RIDER_JAM_3_PICTURES` | 0x49C0 | RiderPicturesLoad(2, 3) | `FILE_RIDER_JAM_3_SHAPES` |
| `FILE_RIDER_LINDA_0_PICTURES` | 0x4360 | RiderPicturesLoad(3, 0) | `FILE_RIDER_LINDA_0_SHAPES` |
| `FILE_RIDER_LINDA_1_PICTURES` | 0x4160 | RiderPicturesLoad(3, 1) | `FILE_RIDER_LINDA_1_SHAPES` |
| `FILE_RIDER_LINDA_2_PICTURES` | 0x45F0 | RiderPicturesLoad(3, 2) | `FILE_RIDER_LINDA_2_SHAPES` |
| `FILE_RIDER_LINDA_3_PICTURES` | 0x3E40 | RiderPicturesLoad(3, 3) | `FILE_RIDER_LINDA_3_SHAPES` |
| `FILE_RIDER_TOMMY_0_PICTURES` | 0x5CB0 | RiderPicturesLoad(4, 0) | `FILE_RIDER_TOMMY_0_SHAPES` |
| `FILE_RIDER_TOMMY_1_PICTURES` | 0x66D0 | RiderPicturesLoad(4, 1) | `FILE_RIDER_TOMMY_1_SHAPES` |
| `FILE_RIDER_TOMMY_2_PICTURES` | 0x6850 | RiderPicturesLoad(4, 2) | `FILE_RIDER_TOMMY_2_SHAPES` |
| `FILE_RIDER_TOMMY_3_PICTURES` | 0x5160 | RiderPicturesLoad(4, 3) | `FILE_RIDER_TOMMY_3_SHAPES` |
| `FILE_RIDER_WENDY_0_PICTURES` | 0x4710 | RiderPicturesLoad(5, 0) | `FILE_RIDER_WENDY_0_SHAPES` |
| `FILE_RIDER_WENDY_1_PICTURES` | 0x4F60 | RiderPicturesLoad(5, 1) | `FILE_RIDER_WENDY_1_SHAPES` |
| `FILE_RIDER_WENDY_2_PICTURES` | 0x5550 | RiderPicturesLoad(5, 2) | `FILE_RIDER_WENDY_2_SHAPES` |
| `FILE_RIDER_WENDY_3_PICTURES` | 0x4C40 | RiderPicturesLoad(5, 3) | `FILE_RIDER_WENDY_3_SHAPES` |
| `FILE_RIDER_BLACK_0_PICTURES` | 0x4EE0 | RiderPicturesLoad(6, 0) | `FILE_RIDER_BLACK_0_SHAPES` |
| `FILE_RIDER_BLACK_1_PICTURES` | 0x5070 | RiderPicturesLoad(6, 1) | `FILE_RIDER_BLACK_1_SHAPES` |
| `FILE_RIDER_BLACK_2_PICTURES` | 0x5670 | RiderPicturesLoad(6, 2) | `FILE_RIDER_BLACK_2_SHAPES` |
| `FILE_RIDER_BLACK_3_PICTURES` | 0x4F60 | RiderPicturesLoad(6, 3) | `FILE_RIDER_BLACK_3_SHAPES` |
| `FILE_RIDER_PEN_0_PICTURES` | 0x4450 | RiderPicturesLoad(7, 0) | `FILE_RIDER_PEN_0_SHAPES` |
| `FILE_RIDER_PEN_1_PICTURES` | 0x5350 | RiderPicturesLoad(7, 1) | `FILE_RIDER_PEN_1_SHAPES` |
| `FILE_RIDER_PEN_2_PICTURES` | 0x4490 | RiderPicturesLoad(7, 2) | `FILE_RIDER_PEN_2_SHAPES` |
| `FILE_RIDER_PEN_3_PICTURES` | 0x4420 | RiderPicturesLoad(7, 3) | `FILE_RIDER_PEN_3_SHAPES` |
| `FILE_RIDER_DOG_0_PICTURES` | 0x4BE0 | RiderPicturesLoad(8, 0) | `FILE_RIDER_DOG_0_SHAPES` |
| `FILE_RIDER_DOG_1_PICTURES` | 0x47C0 | RiderPicturesLoad(8, 1) | `FILE_RIDER_DOG_1_SHAPES` |
| `FILE_RIDER_DOG_2_PICTURES` | 0x48A0 | RiderPicturesLoad(8, 2) | `FILE_RIDER_DOG_2_SHAPES` |
| `FILE_RIDER_DOG_3_PICTURES` | 0x4DD0 | RiderPicturesLoad(8, 3) | `FILE_RIDER_DOG_3_SHAPES` |
| `FILE_RIDER_DINOS_PICTURES` | 0x1D80 | RiderPicturesLoad(9, 0), RiderPicturesLoad(9, 1), RiderPicturesLoad(9, 2), RiderPicturesLoad(9, 3) | `FILE_RIDER_DINOS_SHAPES` |
| `FILE_RIDER_SNOW_PICTURES` | 0xD50 | RiderPicturesLoad(10, 0), RiderPicturesLoad(10, 1), RiderPicturesLoad(10, 2), RiderPicturesLoad(10, 3) | `FILE_RIDER_SNOW_SHAPES` |
| `FILE_RIDER_ROBO_PICTURES` | 0x5280 | RiderPicturesLoad(11, 0), RiderPicturesLoad(11, 1), RiderPicturesLoad(11, 2), RiderPicturesLoad(11, 3) | `FILE_RIDER_ROBO_SHAPES` |
| `FILE_BOARD_0_PICTURES` | 0x320 | BoardPicturesLoad(0) | `FILE_BOARD_0_SHAPES` |
| `FILE_BOARD_1_PICTURES` | 0x300 | BoardPicturesLoad(1) | `FILE_BOARD_1_SHAPES` |
| `FILE_BOARD_2_PICTURES` | 0x300 | BoardPicturesLoad(2) | `FILE_BOARD_2_SHAPES` |
| `FILE_BOARD_3_PICTURES` | 0x360 | BoardPicturesLoad(3) | `FILE_BOARD_3_SHAPES` |
| `FILE_BOARD_4_PICTURES` | 0x360 | BoardPicturesLoad(4) | `FILE_BOARD_4_SHAPES` |
| `FILE_BOARD_5_PICTURES` | 0x360 | BoardPicturesLoad(5) | `FILE_BOARD_5_SHAPES` |
| `FILE_BOARD_6_PICTURES` | 0x2E0 | BoardPicturesLoad(6) | `FILE_BOARD_6_SHAPES` |
| `FILE_BOARD_7_PICTURES` | 0x2E0 | BoardPicturesLoad(7) | `FILE_BOARD_7_SHAPES` |
| `FILE_BOARD_8_PICTURES` | 0x2E0 | BoardPicturesLoad(8) | `FILE_BOARD_8_SHAPES` |
| `FILE_BOARD_9_PICTURES` | 0xC00 | BoardPicturesLoad(9) | `FILE_BOARD_9_SHAPES` |
| `FILE_BOARD_10_PICTURES` | 0xA00 | BoardPicturesLoad(10) | `FILE_BOARD_10_SHAPES` |
| `FILE_BOARD_11_PICTURES` | 0xA90 | BoardPicturesLoad(11) | `FILE_BOARD_11_SHAPES` |
| `FILE_BOARD_12_PICTURES` | 0x9C0 | BoardPicturesLoad(12) | `FILE_BOARD_12_SHAPES` |
| `FILE_BOARD_13_PICTURES` | 0xA20 | BoardPicturesLoad(13) | `FILE_BOARD_13_SHAPES` |
| `FILE_BOARD_14_PICTURES` | 0xA20 | BoardPicturesLoad(14) | `FILE_BOARD_14_SHAPES` |
| `FILE_BOARD_15_PICTURES` | 0xD60 | BoardPicturesLoad(15) | `FILE_BOARD_15_SHAPES` |
| `FILE_BOARD_16_PICTURES` | 0xB00 | BoardPicturesLoad(16) | `FILE_BOARD_16_SHAPES` |
| `FILE_BOARD_17_PICTURES` | 0xBA0 | BoardPicturesLoad(17) | `FILE_BOARD_17_SHAPES` |
| `FILE_CHARACTER_MARKS_PICTURES` | plain, 0xB60 | menu/character_marks.c | `FILE_CHARACTER_MARKS_SHAPES` |
| `FILE_ACTOR_LIFT_TABLE_3_PICTURES` | 0x4A0 | actor kind 95 | `FILE_ACTOR_LIFT_TABLE_3_SHAPES` |
| `FILE_ACTOR_LIFT_TABLE_2_PICTURES` | 0x1240 | actor kind 94 | `FILE_ACTOR_LIFT_TABLE_2_SHAPES` |
| `FILE_PLACE_LINDA_ROOM_B_PICTURES` | 0x1680 | place kind 5 | `FILE_PLACE_LINDA_ROOM_B_SHAPES` |
| `FILE_ACTOR_LIFT_TABLE_1_PICTURES` | 0x4A0 | actor kind 91 | `FILE_ACTOR_LIFT_TABLE_1_SHAPES` |
| `FILE_ACTOR_LIFT_TABLE_0_PICTURES` | 0xBC0 | actor kind 90 | `FILE_ACTOR_LIFT_TABLE_0_SHAPES` |
| `FILE_PLACE_LINDA_ROOM_P_PICTURES` | 0x14A0 | place kind 4 | `FILE_PLACE_LINDA_ROOM_P_SHAPES` |
| `FILE_ACTOR_DOOR_PICTURES` | 0xF50 | actor kind 89 | `FILE_ACTOR_DOOR_SHAPES` |
| `FILE_ACTOR_BOMB_2_PICTURES` | 0x7E0 | actor kind 79, held kind 16 | `FILE_ACTOR_BOMB_2_SHAPES` |
| `FILE_PLACE_HAUNTED_PICTURES` | 0x24B0 | place kind 11 | `FILE_PLACE_HAUNTED_SHAPES` |
| `FILE_HELD_15_PICTURES` | 0x790 | held kind 15 | `FILE_HELD_15_SHAPES` |
| `FILE_ACTOR_ROBOT_PICTURES` | 0x4070 | actor kind 69, actor kind 112 | `FILE_ACTOR_ROBOT_SHAPES` |
| `FILE_ACTOR_BURGER_PICTURES` | 0x620 | actor kind 68, held kind 5 | `FILE_ACTOR_BURGER_SHAPES` |
| `FILE_ACTOR_HELICOPTER_PICTURES` | 0x1A80 | actor kind 67 | `FILE_ACTOR_HELICOPTER_SHAPES` |
| `FILE_ACTOR_RABBIT_PICTURES` | 0x5E0 | actor kind 64, actor kind 113 | `FILE_ACTOR_RABBIT_SHAPES` |
| `FILE_ACTOR_PRESENT_0_PICTURES` | 0x370 | actor kind 62 | `FILE_ACTOR_PRESENT_0_SHAPES` |
| `FILE_ACTOR_PRESENT_1_PICTURES` | 0x370 | actor kind 63 | `FILE_ACTOR_PRESENT_1_SHAPES` |
| `FILE_HELD_1_PICTURES` | 0x370 | held kind 1 | `FILE_HELD_1_SHAPES` |
| `FILE_HELD_2_PICTURES` | 0x370 | held kind 2 | `FILE_HELD_2_SHAPES` |
| `FILE_ACTOR_DISH_PICTURES` | 0x320 | actor kind 59, held kind 13 | `FILE_ACTOR_DISH_SHAPES` |
| `FILE_ACTOR_PARCEL_PICTURES` | 0x930 | actor kind 49 | `FILE_ACTOR_PARCEL_SHAPES` |
| `FILE_ACTOR_TABLE_PICTURES` | 0xC20 | actor kind 48 | `FILE_ACTOR_TABLE_SHAPES` |
| `FILE_ACTOR_RADIO_PICTURES` | 0x620 | actor kind 47 | `FILE_ACTOR_RADIO_SHAPES` |
| `FILE_ACTOR_POT_PICTURES` | 0xA90 | actor kind 14, held kind 12 | `FILE_ACTOR_POT_SHAPES` |
| `FILE_ACTOR_CUP_PICTURES` | 0xA90 | actor kind 13, held kind 11 | `FILE_ACTOR_CUP_SHAPES` |
| `FILE_ACTOR_CHAIR_PICTURES` | 0x560 | actor kind 12 | `FILE_ACTOR_CHAIR_SHAPES` |
| `FILE_ACTOR_SNOWMAN_3_PICTURES` | 0xEB0 | actor kind 60 | `FILE_ACTOR_SNOWMAN_3_SHAPES` |
| `FILE_ACTOR_SNOWMAN_2_PICTURES` | 0xB20 | actor kind 15 | `FILE_ACTOR_SNOWMAN_2_SHAPES` |
| `FILE_PLACE_TOWN_PICTURES` | 0xE180 | place kind 0, place kind 1, place kind 7 | `FILE_PLACE_TOWN_SHAPES` |
| `FILE_PLACE_JUNGLE_PICTURES` | 0x21D0 | place kind 8 | `FILE_PLACE_JUNGLE_SHAPES` |
| `FILE_PLACE_JUNGLE_2_PICTURES` | 0x2EC0 | place kind 12 | `FILE_PLACE_JUNGLE_2_SHAPES` |
| `FILE_PLACE_SPACE_PICTURES` | 0x36D0 | place kind 9 | `FILE_PLACE_SPACE_SHAPES` |
| `FILE_PLACE_YAMA_PICTURES` | 0x3FE0 | place kind 2 | `FILE_PLACE_YAMA_SHAPES` |
| `FILE_PLACE_YAMA_NIGHT_PICTURES` | 0x3B30 | place kind 3 | `FILE_PLACE_YAMA_NIGHT_SHAPES` |
| `FILE_ACTOR_UFO_PICTURES` | 0x25A0 | actor kind 19, actor kind 115 | `FILE_ACTOR_UFO_SHAPES` |
| `FILE_PLACE_WENDY_HOUSE_PICTURES` | 0x4120 | place kind 6 | `FILE_PLACE_WENDY_HOUSE_SHAPES` |
| `FILE_PLACE_ISLAND_PICTURES` | 0x5AD0 | place kind 10 | `FILE_PLACE_ISLAND_SHAPES` |
| `FILE_ACTOR_BUS_PICTURES` | 0x1280 | actor kind 18 | `FILE_ACTOR_BUS_SHAPES` |
| `FILE_ROCKET_FAN_PICTURES` | 0xA10 | menu/rocket_fan.c | `FILE_ROCKET_FAN_SHAPES` |
| `FILE_GROWING_MARK_PICTURES` | 0xE90 | rider/growing_mark.c | `FILE_GROWING_MARK_SHAPES` |
| `FILE_ACTOR_NEWSPAPER_PICTURES` | 0x620 | actor kind 39, held kind 6 | `FILE_ACTOR_NEWSPAPER_SHAPES` |
| `FILE_ACTOR_POST_PICTURES` | 0x7A0 | actor kind 38 | `FILE_ACTOR_POST_SHAPES` |
| `FILE_ACTOR_POSTER_PICTURES` | 0x8E0 | actor kind 37 | `FILE_ACTOR_POSTER_SHAPES` |
| `FILE_ACTOR_CAKE_PICTURES` | 0x1620 | actor kind 36 | `FILE_ACTOR_CAKE_SHAPES` |
| `FILE_ACTOR_CRAB_PICTURES` | 0x770 | actor kind 33, actor kind 116, held kind 8 | `FILE_ACTOR_CRAB_SHAPES` |
| `FILE_ACTOR_CAKE_EATEN_PICTURES` | 0xF80 | actor kind 35 | `FILE_ACTOR_CAKE_EATEN_SHAPES` |
| `FILE_ACTOR_ITEM_BOX_L_PICTURES` | 0x710 | actor kind 32, held kind 14 | `FILE_ACTOR_ITEM_BOX_L_SHAPES` |
| `FILE_ACTOR_ITEM_BOX_O_PICTURES` | 0xD10 | actor kind 29 | `FILE_ACTOR_ITEM_BOX_O_SHAPES` |
| `FILE_ACTOR_KEY_O_PICTURES` | 0x4A0 | actor kind 30 | `FILE_ACTOR_KEY_O_SHAPES` |
| `FILE_ACTOR_KEY_L_PICTURES` | 0x4A0 | actor kind 31 | `FILE_ACTOR_KEY_L_SHAPES` |
| `FILE_ACTOR_MOUSE_PICTURES` | 0x1080 | actor kind 34 | `FILE_ACTOR_MOUSE_SHAPES` |
| `FILE_FACES_SLASH_0_PICTURES` | 0x3DE0 | FaceSet 0 of SLASH | `FILE_FACES_SLASH_0_SHAPES` |
| `FILE_FACES_SLASH_1_PICTURES` | 0x3AD0 | FaceSet 1 of SLASH | `FILE_FACES_SLASH_1_SHAPES` |
| `FILE_FACES_SLASH_2_PICTURES` | 0x4D90 | FaceSet 2 of SLASH | `FILE_FACES_SLASH_2_SHAPES` |
| `FILE_FACES_SLASH_3_PICTURES` | 0x3F60 | FaceSet 3 of SLASH | `FILE_FACES_SLASH_3_SHAPES` |
| `FILE_FACES_NANCY_0_PICTURES` | 0x2F20 | FaceSet 0 of NANCY | `FILE_FACES_NANCY_0_SHAPES` |
| `FILE_FACES_NANCY_1_PICTURES` | 0x27F0 | FaceSet 1 of NANCY | `FILE_FACES_NANCY_1_SHAPES` |
| `FILE_FACES_NANCY_2_PICTURES` | 0x2890 | FaceSet 2 of NANCY | `FILE_FACES_NANCY_2_SHAPES` |
| `FILE_FACES_NANCY_3_PICTURES` | 0x2C00 | FaceSet 3 of NANCY | `FILE_FACES_NANCY_3_SHAPES` |
| `FILE_FACES_JAM_0_PICTURES` | 0x2B00 | FaceSet 0 of JAM | `FILE_FACES_JAM_0_SHAPES` |
| `FILE_FACES_JAM_1_PICTURES` | 0x2FE0 | FaceSet 1 of JAM | `FILE_FACES_JAM_1_SHAPES` |
| `FILE_FACES_JAM_2_PICTURES` | 0x2B80 | FaceSet 2 of JAM | `FILE_FACES_JAM_2_SHAPES` |
| `FILE_FACES_JAM_3_PICTURES` | 0x4050 | FaceSet 3 of JAM | `FILE_FACES_JAM_3_SHAPES` |
| `FILE_FACES_LINDA_0_PICTURES` | 0x27F0 | FaceSet 0 of LINDA | `FILE_FACES_LINDA_0_SHAPES` |
| `FILE_FACES_LINDA_1_PICTURES` | 0x27F0 | FaceSet 1 of LINDA | `FILE_FACES_LINDA_1_SHAPES` |
| `FILE_FACES_LINDA_2_PICTURES` | 0x2750 | FaceSet 2 of LINDA | `FILE_FACES_LINDA_2_SHAPES` |
| `FILE_FACES_LINDA_3_PICTURES` | 0x25C0 | FaceSet 3 of LINDA | `FILE_FACES_LINDA_3_SHAPES` |
| `FILE_FACES_TOMMY_0_PICTURES` | 0x4D00 | FaceSet 0 of TOMMY | `FILE_FACES_TOMMY_0_SHAPES` |
| `FILE_FACES_TOMMY_1_PICTURES` | 0x5020 | FaceSet 1 of TOMMY | `FILE_FACES_TOMMY_1_SHAPES` |
| `FILE_FACES_TOMMY_2_PICTURES` | 0x4E40 | FaceSet 2 of TOMMY | `FILE_FACES_TOMMY_2_SHAPES` |
| `FILE_FACES_TOMMY_3_PICTURES` | 0x48D0 | FaceSet 3 of TOMMY | `FILE_FACES_TOMMY_3_SHAPES` |
| `FILE_FACES_WENDY_0_PICTURES` | 0x27A0 | FaceSet 0 of WENDY | `FILE_FACES_WENDY_0_SHAPES` |
| `FILE_FACES_WENDY_1_PICTURES` | 0x1AC0 | FaceSet 1 of WENDY | `FILE_FACES_WENDY_1_SHAPES` |
| `FILE_FACES_WENDY_2_PICTURES` | 0x1AE0 | FaceSet 2 of WENDY | `FILE_FACES_WENDY_2_SHAPES` |
| `FILE_FACES_WENDY_3_PICTURES` | 0x1D00 | FaceSet 3 of WENDY | `FILE_FACES_WENDY_3_SHAPES` |
| `FILE_FACES_BLACK_PICTURES` | 0x3DE0 | FaceSet 0 of BLACK, FaceSet 1 of BLACK, FaceSet 2 of BLACK, FaceSet 3 of BLACK | `FILE_FACES_BLACK_SHAPES` |
| `FILE_FACES_PEN_PICTURES` | 0x980 | FaceSet 0 of PEN, FaceSet 1 of PEN, FaceSet 2 of PEN, FaceSet 3 of PEN | `FILE_FACES_PEN_SHAPES` |
| `FILE_IRIS_0_PICTURES` | 0x180 | iris_files[0] | `FILE_IRIS_0_SHAPES` |
| `FILE_IRIS_1_PICTURES` | 0x120 | iris_files[1] | `FILE_IRIS_1_SHAPES` |
| `FILE_HELD_0_PICTURES` | 0x520 | held kind 0 | `FILE_HELD_0_SHAPES` |
| `FILE_LIGHT_SPOT_PICTURES` | 0x200 | menu/light_spot.c | `FILE_LIGHT_SPOT_SHAPES` |
| `FILE_GROWING_LIGHT_PICTURES` | 0x200 | menu/growing_light.c, menu/light_spot.c | `FILE_GROWING_LIGHT_SHAPES` |
| `FILE_HELD_3_PICTURES` | 0x1D0 | held kind 3 | `FILE_HELD_3_SHAPES` |
| `FILE_HELD_17_PICTURES` | 0x240 | held kind 17 | `FILE_HELD_17_SHAPES` |
| `FILE_HELD_4_PICTURES` | 0x3C0 | held kind 4 | `FILE_HELD_4_SHAPES` |
| `FILE_HELD_7_PICTURES` | 0x3B0 | held kind 7 | `FILE_HELD_7_SHAPES` |
| `FILE_HELD_9_PICTURES` | 0x4A0 | held kind 9 | `FILE_HELD_9_SHAPES` |
| `FILE_HELD_10_PICTURES` | 0x4A0 | held kind 10 | `FILE_HELD_10_SHAPES` |
| `FILE_HELD_18_PICTURES` | 0x810 | held kind 18 | `FILE_HELD_18_SHAPES` |

## The paint of a snowboard: `PicturesFile`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_PAINT_0` | 0x820 | BoardPaintLoad(0) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_1` | 0x820 | BoardPaintLoad(1) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_2` | 0x820 | BoardPaintLoad(2) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_3` | 0x820 | BoardPaintLoad(3) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_4` | 0x820 | BoardPaintLoad(4) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_5` | 0x820 | BoardPaintLoad(5) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_6` | 0x820 | BoardPaintLoad(6) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_7` | 0x820 | BoardPaintLoad(7) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_8` | 0x820 | BoardPaintLoad(8) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_9` | 0x820 | BoardPaintLoad(9) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_10` | 0x820 | BoardPaintLoad(10) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_11` | 0x820 | BoardPaintLoad(11) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_12` | 0x820 | BoardPaintLoad(12) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_13` | 0x820 | BoardPaintLoad(13) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_14` | 0x820 | BoardPaintLoad(14) | `FILE_BOARD_0_SHAPES` to 8 |
| `FILE_PAINT_15` | 0x820 | BoardPaintLoad(15) | `FILE_BOARD_0_SHAPES` to 8 |

## Sprite sheets, letters among them: `SpriteSheet`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_FIRST_LETTERS` | 0x918 | - |  |
| `FILE_COURSE_0_SPRITES` | 0x2208 | CourseLoadSecondFile(0) |  |
| `FILE_COURSE_1_SPRITES` | 0x1BA8 | CourseLoadSecondFile(1) |  |
| `FILE_COURSE_2_SPRITES` | 0x2A58 | CourseLoadSecondFile(2) |  |
| `FILE_COURSE_3_SPRITES` | 0x2A58 | CourseLoadSecondFile(3) |  |
| `FILE_COURSE_4_SPRITES` | 0x918 | CourseLoadSecondFile(4) |  |
| `FILE_COURSE_5_SPRITES` | 0x1528 | CourseLoadSecondFile(5) |  |
| `FILE_COURSE_6_SPRITES` | 0x1D68 | CourseLoadSecondFile(6) |  |
| `FILE_COURSE_7_SPRITES` | 0x1298 | CourseLoadSecondFile(7) |  |
| `FILE_COURSE_8_SPRITES` | 0xBC8 | CourseLoadSecondFile(8) |  |
| `FILE_COURSE_9_SPRITES` | 0x15E8 | CourseLoadSecondFile(9) |  |
| `FILE_COURSE_10_SPRITES` | 0x2C28 | CourseLoadSecondFile(10) |  |
| `FILE_COURSE_11_SPRITES` | 0x938 | CourseLoadSecondFile(11) |  |
| `FILE_COURSE_12_SPRITES` | 0x438 | CourseLoadSecondFile(12) |  |
| `FILE_COURSE_13_SPRITES` | 0x438 | CourseLoadSecondFile(13) |  |
| `FILE_COURSE_14_SPRITES` | 0x438 | CourseLoadSecondFile(14), course_second_files[15] |  |
| `FILE_COURSE_PANEL_SPRITES` | 0x5E28 | CourseThingsLoadLargeFile, course/course_files.c, race/race_scene.c |  |
| `FILE_PAPER_SPRITES` | 0x438 | CourseThingsLoadFirstSmall, course/course_files.c |  |
| `FILE_COURSE_SMALL_SPRITES_2` | 0xE08 | CourseThingsLoadSecondSmall, course/course_files.c |  |
| `FILE_COURSE_SMALL_SPRITES_3` | 0x868 | CourseThingsLoadThirdSmall, course/course_files.c |  |
| `FILE_COURSE_SMALL_SPRITES_4` | 0xA88 | CourseThingsLoadFourthSmall, course/course_files.c |  |
| `FILE_EFFECT_SPRITES` | 0xA518 | EffectPicturesLoad, system/model_files.c |  |
| `FILE_RIDER_SLASH_SPRITES` | 0x1F8 | TaskFileLoad(0) |  |
| `FILE_RIDER_NANCY_SPRITES` | 0x1F8 | TaskFileLoad(1) |  |
| `FILE_RIDER_JAM_SPRITES` | 0x1F8 | TaskFileLoad(2) |  |
| `FILE_RIDER_LINDA_SPRITES` | 0x1F8 | TaskFileLoad(3) |  |
| `FILE_RIDER_TOMMY_SPRITES` | 0x1F8 | TaskFileLoad(4) |  |
| `FILE_RIDER_WENDY_SPRITES` | 0x1F8 | TaskFileLoad(5) |  |
| `FILE_RIDER_BLACK_SPRITES` | 0x1F8 | TaskFileLoad(6), TaskFileLoad(11) |  |
| `FILE_RIDER_PEN_SPRITES` | 0x1F8 | TaskFileLoad(7) |  |
| `FILE_RIDER_DOG_SPRITES` | 0x1F8 | TaskFileLoad(8) |  |
| `FILE_RIDER_DINOS_SPRITES` | 0x2A8 | TaskFileLoad(9) |  |
| `FILE_RIDER_SNOW_SPRITES` | 0x210 | TaskFileLoad(10) |  |
| `FILE_PLACE_LETTERS_LARGE` | 0x888 | race/prize_panels.c, race/rider_panels.c |  |
| `FILE_PLACE_LETTERS_SMALL` | 0x288 | race/rider_panels.c |  |
| `FILE_ITEM_PICTURES_LARGE` | 0x2608 | race/clock_panels.c, race/rider_panels.c, weapon/dropped_items.c, weapon/lying_items.c |  |
| `FILE_ITEM_PICTURES_SMALL` | 0xB08 | race/rider_panels.c |  |
| `FILE_LAP_SIGN_LARGE` | 0x168 | race/rider_panels.c |  |
| `FILE_LAP_SIGN_SMALL` | 0x98 | race/rider_panels.c |  |
| `FILE_COIN_PICTURE` | 0x388 | course/placed_coins.c, menu/board_shop.c, menu/board_shop_scene.c, and 4 more |  |
| `FILE_NUMBER_LETTERS` | 0x508 | draw/letter_sheets.c, menu/board_shop.c, menu/board_shop_scene.c, and 9 more |  |
| `FILE_TITLE_LETTERS` | 0x2238 | menu/title_menu.c, menu/title_scenery.c |  |
| `FILE_OPTIONS_SHEET` | 0xBB8 | menu/options.c, menu/options_panel.c |  |
| `FILE_SHOP_FRAMES` | 0x1548 | menu/board_shop.c, menu/board_shop_scene.c |  |
| `FILE_WINDOW_MARKS` | 0x1B48 | menu/board_shop_scene.c, menu/character_marks.c, menu/course_signs.c, and 5 more |  |
| `FILE_SHOP_LETTERS` | 0x8A08 | menu/board_shop.c, menu/board_shop_scene.c, menu/course_laps.c, menu/options_panel.c, menu/rider_select.c |  |
| `FILE_PLAYER_COUNT_PICTURES` | 0xEEE8 | menu/player_count.c, menu/player_count_scene.c |  |
| `FILE_COURSE_PICTURES` | 0xB198 | menu/course_picture.c, menu/course_select.c, menu/course_signs.c |  |
| `FILE_DESIGN_PICTURES` | 0x9488 | menu/board_shop.c, menu/save_slots.c, menu/slot_panels.c |  |
| `FILE_COURSE_MARKS` | 0x2278 | menu/course_signs.c, menu/save_slots.c, menu/slot_panels.c, menu/slot_rows.c |  |
| `FILE_SMALL_LETTERS` | 0x22E8 | draw/letter_sheets.c |  |
| `FILE_TOWN_LETTERS` | 0x3108 | menu/door_signs.c, menu/town_scene.c |  |
| `FILE_ACTOR_UFO_SHEET` | 0x838 | actor kind 19, actor kind 115 |  |
| `FILE_CREDITS_PICTURES_0` | 0x9578 | credits_picture_files[0] |  |
| `FILE_CREDITS_PICTURES_1` | 0x9578 | credits_picture_files[1] |  |
| `FILE_CREDITS_PICTURES_2` | 0x9578 | credits_picture_files[2] |  |
| `FILE_CREDITS_PICTURES_3` | 0x9578 | credits_picture_files[3] |  |
| `FILE_CREDITS_PICTURES_4` | 0x9578 | credits_picture_files[4] |  |
| `FILE_CREDITS_PICTURES_5` | 0x9578 | credits_picture_files[5] |  |
| `FILE_MOVING_PICTURES_8` | 0x35D8 | sheet_kinds[8] |  |
| `FILE_MOVING_PICTURES_7` | 0xA78 | sheet_kinds[7], actor kind 92 |  |
| `FILE_ACTOR_SHADOW_PICTURE` | 0x238 | rider/actor.c |  |
| `FILE_FADING_ROW_SHEET` | 0x658 | menu/fading_row.c |  |
| `FILE_BOX_BURST_SHEET` | 0xE8 | menu/box_burst.c |  |
| `FILE_TRICK_TRAIL_PICTURES` | 0x1188 | menu/trick_trail.c |  |
| `FILE_MOVING_PICTURES_5` | 0x468 | sheet_kinds[5], actor kind 36 |  |
| `FILE_MOVING_PICTURES_4` | 0x638 | sheet_kinds[4] |  |
| `FILE_TWIN_FLASH_PICTURES` | 0xF18 | draw/twin_flash.c, draw/twin_glow.c |  |
| `FILE_MOVING_PICTURES_3` | 0x358 | sheet_kinds[3], actor kind 16 |  |
| `FILE_MOVING_PICTURES_6` | 0x358 | sheet_kinds[6], actor kind 79 |  |
| `FILE_MOVING_PICTURES_2` | 0x358 | sheet_kinds[2] |  |
| `FILE_MOVING_PICTURES_0` | 0x147C8 | sheet_kinds[0] |  |
| `FILE_MOVING_PICTURES_1` | 0x1F8 | sheet_kinds[1] |  |
| `FILE_CUTSCENE_0_TITLE` | 0x36B8 | cutscene_titles[0] |  |
| `FILE_CUTSCENE_1_TITLE` | 0x3CC8 | cutscene_titles[1] |  |
| `FILE_CUTSCENE_2_TITLE` | 0x36B8 | cutscene_titles[2] |  |
| `FILE_CUTSCENE_4_TITLE` | 0x3CC8 | cutscene_titles[4] |  |
| `FILE_CUTSCENE_5_TITLE` | 0x36B8 | cutscene_titles[5] |  |
| `FILE_CUTSCENE_6_TITLE` | 0x3CC8 | cutscene_titles[6] |  |
| `FILE_CUTSCENE_8_TITLE` | 0x36B8 | cutscene_titles[8] |  |
| `FILE_CUTSCENE_9_TITLE` | 0x36B8 | cutscene_titles[9] |  |
| `FILE_CUTSCENE_10_TITLE` | 0x36B8 | cutscene_titles[10] |  |
| `FILE_CUTSCENE_12_TITLE` | 0x36B8 | cutscene_titles[12] |  |
| `FILE_CUTSCENE_13_TITLE` | 0x36B8 | cutscene_titles[13] |  |
| `FILE_CUTSCENE_14_TITLE` | 0x3CC8 | cutscene_titles[14] |  |
| `FILE_MOVING_PICTURES_9` | 0x848 | sheet_kinds[9], actor kind 93 |  |
| `FILE_GROWING_LIGHT_SHEET` | 0x858 | menu/growing_light.c, menu/light_spot.c |  |
| `FILE_LOGO_LETTERS` | 0x1A68 | menu/logo_screens.c |  |
| `FILE_CREDITS_LETTERS` | 0x2448 | menu/credits.c |  |

## Tiled pictures: `TileMapFile`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_TITLE_BACKDROP` | 0x7B50 | menu/title_menu.c |  |
| `FILE_CHARACTER_CHOICE_BACKDROP` | 0x13FF0 | menu/character_marks.c, menu/rider_choice.c |  |
| `FILE_BOARD_SHOP_BACKDROP` | 0x14410 | menu/board_shop_room.c, menu/board_shop_scene.c |  |
| `FILE_COURSE_SELECT_BACKDROP` | 0x14010 | menu/course_select.c, menu/course_signs.c |  |
| `FILE_PAINT_SHOP_BACKDROP` | 0x14410 | menu/board_shop.c, menu/paint_shop_room.c |  |
| `FILE_CHOICE_BACKGROUND` | 0xAE0 | menu/course_intro_text.c, menu/course_select.c, menu/rider_select.c |  |
| `FILE_PICTURE_ROW_0_0` | 0x3280 | picture_row_kinds[0] |  |
| `FILE_PICTURE_ROW_0_1` | 0x3290 | picture_row_kinds[0] |  |
| `FILE_PICTURE_ROW_1_0` | 0x2E80 | picture_row_kinds[1] |  |
| `FILE_PICTURE_ROW_1_3` | 0x3690 | picture_row_kinds[1] |  |
| `FILE_PICTURE_ROW_1_2` | 0x4290 | picture_row_kinds[1] |  |
| `FILE_PICTURE_ROW_1_4` | 0x3A90 | picture_row_kinds[1] |  |
| `FILE_PICTURE_ROW_1_6` | 0x4290 | picture_row_kinds[1] |  |
| `FILE_PICTURE_ROW_1_1` | 0x4290 | picture_row_kinds[1] |  |
| `FILE_PICTURE_ROW_1_5` | 0x4290 | picture_row_kinds[1] |  |
| `FILE_FIRST_LOGO` | 0x6350 | menu/logo_screens.c |  |
| `FILE_SECOND_LOGO` | 0x4320 | menu/logo_screens.c |  |
| `FILE_ALBUM_BACKDROP` | 0xC010 | menu/album.c |  |
| `FILE_ALBUM_PANEL` | 0xD00 | menu/album.c |  |

## The ground of a course: `GroundFile`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_COURSE_0_GROUND` | 0x24A8 | CourseLoadFirstFile(0) |  |
| `FILE_COURSE_1_GROUND` | 0x3468 | CourseLoadFirstFile(1) |  |
| `FILE_COURSE_2_GROUND` | 0x342A | CourseLoadFirstFile(2) |  |
| `FILE_COURSE_3_GROUND` | 0x342A | CourseLoadFirstFile(3) |  |
| `FILE_COURSE_4_GROUND` | 0x4A9A | CourseLoadFirstFile(4) |  |
| `FILE_COURSE_5_GROUND` | 0x3F92 | CourseLoadFirstFile(5) |  |
| `FILE_COURSE_6_GROUND` | 0x2E50 | CourseLoadFirstFile(6) |  |
| `FILE_COURSE_7_GROUND` | 0x2E50 | CourseLoadFirstFile(7) |  |
| `FILE_COURSE_8_GROUND` | 0x4742 | CourseLoadFirstFile(8) |  |
| `FILE_COURSE_9_GROUND` | 0x59B6 | CourseLoadFirstFile(9) |  |
| `FILE_COURSE_10_GROUND` | 0x3BE6 | CourseLoadFirstFile(10) |  |
| `FILE_COURSE_11_GROUND` | 0x3BE6 | CourseLoadFirstFile(11) |  |
| `FILE_COURSE_12_GROUND` | 0x2C9E | CourseLoadFirstFile(12) |  |
| `FILE_COURSE_13_GROUND` | 0x2C9E | CourseLoadFirstFile(13) |  |
| `FILE_COURSE_14_GROUND` | 0x2E2C | CourseLoadFirstFile(14), course_first_files[15] |  |

## Where things stand on a course: ITEM_BOXES, COINS, LYING_ITEMS, PICTURE_BOARDS, TARGET_BOARDS: `ItemBoxesFile, CoinsFile, LyingItemsFile, PictureBoardsFile, TargetBoardsFile`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_PICTURE_BOARDS_0` | 0x3A0 | picture_board_files[0] |  |
| `FILE_PICTURE_BOARDS_4` | 0x3B0 | picture_board_files[4] |  |
| `FILE_PICTURE_BOARDS_3` | 0x510 | picture_board_files[3] |  |
| `FILE_PICTURE_BOARDS_5` | 0x3E0 | picture_board_files[5] |  |
| `FILE_PICTURE_BOARDS_10` | 0xB0 | picture_board_files[10] |  |
| `FILE_PICTURE_BOARDS_6` | 0x270 | picture_board_files[6] |  |
| `FILE_PICTURE_BOARDS_1` | 0x340 | picture_board_files[1] |  |
| `FILE_PICTURE_BOARDS_2` | 0x330 | picture_board_files[2] |  |
| `FILE_PICTURE_BOARDS_11` | 0x810 | picture_board_files[11] |  |
| `FILE_PICTURE_BOARDS_8` | 0x280 | picture_board_files[8] |  |
| `FILE_PICTURE_BOARDS_9` | 0x90 | picture_board_files[9] |  |
| `FILE_PICTURE_BOARDS_7` | 0xB0 | picture_board_files[7] |  |
| `FILE_COURSE_0_COINS` | 0x200 | the coins of course 0 |  |
| `FILE_COURSE_0_ITEM_BOXES` | 0xC0 | the item boxes of course 0 |  |
| `FILE_COURSE_1_COINS` | 0x370 | the coins of course 1 |  |
| `FILE_COURSE_1_ITEM_BOXES` | 0xF0 | the item boxes of course 1 |  |
| `FILE_COURSE_2_COINS` | 0x370 | the coins of course 2 |  |
| `FILE_COURSE_2_ITEM_BOXES` | 0xF0 | the item boxes of course 2 |  |
| `FILE_COURSE_3_COINS` | 0x370 | the coins of course 3 |  |
| `FILE_COURSE_3_ITEM_BOXES` | 0xF0 | the item boxes of course 3 |  |
| `FILE_COURSE_4_COINS` | 0x310 | the coins of course 4 |  |
| `FILE_COURSE_4_ITEM_BOXES` | 0x110 | the item boxes of course 4 |  |
| `FILE_COURSE_5_COINS` | 0x3A0 | the coins of course 5 |  |
| `FILE_COURSE_5_ITEM_BOXES` | 0x100 | the item boxes of course 5 |  |
| `FILE_COURSE_6_COINS` | 0x3A0 | the coins of course 6 |  |
| `FILE_COURSE_6_ITEM_BOXES` | 0x100 | the item boxes of course 6 |  |
| `FILE_COURSE_7_COINS` | 0x380 | the coins of course 7 |  |
| `FILE_COURSE_7_ITEM_BOXES` | 0x140 | the item boxes of course 7 |  |
| `FILE_COURSE_8_COINS` | 0x3D0 | the coins of course 8 |  |
| `FILE_COURSE_8_ITEM_BOXES` | 0x130 | the item boxes of course 8 |  |
| `FILE_COURSE_9_COINS` | 0x390 | the coins of course 9 |  |
| `FILE_COURSE_9_ITEM_BOXES` | 0x120 | the item boxes of course 9 |  |
| `FILE_COURSE_10_COINS` | 0x3E0 | the coins of course 10 |  |
| `FILE_COURSE_10_ITEM_BOXES` | 0x130 | the item boxes of course 10 |  |
| `FILE_COURSE_11_COINS` | 0x3E0 | the coins of course 11 |  |
| `FILE_COURSE_11_ITEM_BOXES` | 0x170 | the item boxes of course 11 |  |
| `FILE_COURSE_12_COINS` | 0x340 | the coins of course 12 |  |
| `FILE_COURSE_12_ITEM_BOXES` | 0x110 | the item boxes of course 12 |  |
| `FILE_COURSE_13_COINS` | 0x340 | the coins of course 13 |  |
| `FILE_COURSE_13_ITEM_BOXES` | 0xE0 | the item boxes of course 13 |  |
| `FILE_COURSE_14_COINS` | 0x200 | the coins of course 14 |  |
| `FILE_COURSE_14_ITEM_BOXES` | 0xC0 | the item boxes of course 14 |  |
| `FILE_COURSE_15_COINS` | 0x280 | the coins of course 15 |  |
| `FILE_COURSE_15_ITEM_BOXES` | 0xE0 | the item boxes of course 15 |  |
| `FILE_TARGET_BOARDS` | 0x160 | course/target_boards.c |  |
| `FILE_LYING_ITEMS_0` | 0x130 | lying_item_files[0] |  |
| `FILE_LYING_ITEMS_1` | 0x2A0 | lying_item_files[1] |  |
| `FILE_LYING_ITEMS_2` | 0x200 | lying_item_files[2] |  |
| `FILE_LYING_ITEMS_3` | 0x200 | lying_item_files[3] |  |

## The ways computer riders take: `CourseWays`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_COURSE_0_WAYS` | 0x3D0 | CourseRiderFileLoad(0) |  |
| `FILE_COURSE_1_WAYS` | 0x5D0 | CourseRiderFileLoad(1) |  |
| `FILE_COURSE_2_WAYS` | 0x6E0 | CourseRiderFileLoad(2) |  |
| `FILE_COURSE_3_WAYS` | 0x6E0 | CourseRiderFileLoad(3) |  |
| `FILE_COURSE_4_WAYS` | 0x790 | CourseRiderFileLoad(4) |  |
| `FILE_COURSE_5_WAYS` | 0x8A0 | CourseRiderFileLoad(5) |  |
| `FILE_COURSE_6_WAYS` | 0x6B0 | CourseRiderFileLoad(6) |  |
| `FILE_COURSE_7_WAYS` | 0x6B0 | CourseRiderFileLoad(7) |  |
| `FILE_COURSE_8_WAYS` | 0x7C0 | CourseRiderFileLoad(8) |  |
| `FILE_COURSE_9_WAYS` | 0x700 | CourseRiderFileLoad(9) |  |
| `FILE_COURSE_10_WAYS` | 0x710 | CourseRiderFileLoad(10) |  |
| `FILE_COURSE_11_WAYS` | 0x710 | CourseRiderFileLoad(11) |  |
| `FILE_COURSE_12_WAYS` | 0x5C0 | CourseRiderFileLoad(12) |  |
| `FILE_COURSE_13_WAYS` | 0x5C0 | CourseRiderFileLoad(13) |  |
| `FILE_COURSE_14_WAYS` | 0x2E0 | CourseRiderFileLoad(14) |  |
| `FILE_COURSE_15_WAYS` | 0x100 | CourseRiderFileLoad(15) |  |
| `FILE_COURSE_1_WAYS_ALONE` | 0x250 | system/model_files.c |  |
| `FILE_COURSE_2_WAYS_ALONE` | 0x260 | system/model_files.c |  |
| `FILE_COURSE_3_WAYS_ALONE` | 0x270 | system/model_files.c |  |

## Recorded inputs: `a row of RecordedInput`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_REPLAY_0_INPUTS` | 0xE10 | RiderExtraFileLoad(0) |  |
| `FILE_REPLAY_1_INPUTS` | 0xE10 | RiderExtraFileLoad(1) |  |
| `FILE_REPLAY_2_INPUTS` | 0xE10 | RiderExtraFileLoad(2) |  |
| `FILE_REPLAY_3_INPUTS` | 0xE10 | RiderExtraFileLoad(3) |  |
| `FILE_REPLAY_4_INPUTS` | 0xE10 | RiderExtraFileLoad(4) |  |
| `FILE_REPLAY_5_INPUTS` | 0xE10 | RiderExtraFileLoad(5) |  |
| `FILE_REPLAY_6_INPUTS` | 0xE10 | RiderExtraFileLoad(6) |  |
| `FILE_REPLAY_7_INPUTS` | 0x3390 | RiderExtraFileLoad(7) |  |
| `FILE_REPLAY_8_INPUTS` | 0x3390 | RiderExtraFileLoad(8) |  |
| `FILE_REPLAY_9_INPUTS` | 0x3390 | RiderExtraFileLoad(9) |  |
| `FILE_REPLAY_10_INPUTS` | 0x3390 | RiderExtraFileLoad(10) |  |

## The riders at each cut of the race's intro: `RiderSnapshots`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_INTRO_CUTS` | 0xB8E0 | race/race_scene.c |  |

## Motions of riders and actors: `MotionFile`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_RIDER_SLASH_MOTIONS` | 0xAAFA | rider_motion_files[0], rider_motion_files[10] |  |
| `FILE_RIDER_NANCY_MOTIONS` | 0xB03C | rider_motion_files[1] |  |
| `FILE_RIDER_JAM_MOTIONS` | 0xB078 | rider_motion_files[2] |  |
| `FILE_RIDER_LINDA_MOTIONS` | 0xB4B6 | rider_motion_files[3] |  |
| `FILE_RIDER_TOMMY_MOTIONS` | 0xC2D4 | rider_motion_files[4] |  |
| `FILE_RIDER_WENDY_MOTIONS` | 0xB79E | rider_motion_files[5] |  |
| `FILE_RIDER_BLACK_MOTIONS` | 0xCA78 | rider_motion_files[6] |  |
| `FILE_RIDER_PEN_MOTIONS` | 0xB678 | rider_motion_files[7] |  |
| `FILE_RIDER_DOG_MOTIONS` | 0xBE9A | rider_motion_files[8] |  |
| `FILE_RIDER_DINOS_MOTIONS` | 0x1DD0 | rider_motion_files[9] |  |
| `FILE_RIDER_ROBO_MOTIONS` | 0x3094 | rider_motion_files[11] |  |
| `FILE_ACTOR_SLASHS_MOTIONS` | 0x356E | actor kind 50 |  |
| `FILE_ACTOR_NANCYS_MOTIONS` | 0x32A4 | actor kind 51 |  |
| `FILE_ACTOR_JAMS_MOTIONS` | 0x477C | actor kind 52 |  |
| `FILE_ACTOR_LINDAS_MOTIONS` | 0x3BEC | actor kind 53 |  |
| `FILE_ACTOR_TOMMYS_MOTIONS` | 0x341E | actor kind 54 |  |
| `FILE_ACTOR_WENDYS_MOTIONS` | 0x4E52 | actor kind 55 |  |
| `FILE_ACTOR_BLACKS_MOTIONS` | 0x58A4 | actor kind 56 |  |
| `FILE_ACTOR_PENS_MOTIONS` | 0x35BC | actor kind 57 |  |
| `FILE_ACTOR_DOGS_MOTIONS` | 0xD8F2 | actor kind 58 |  |
| `FILE_ACTOR_SLASHN_MOTIONS` | 0x8274 | actor kind 80 |  |
| `FILE_ACTOR_NANCYN_MOTIONS` | 0x6CA4 | actor kind 81 |  |
| `FILE_ACTOR_JAMN_MOTIONS` | 0x6A3C | actor kind 82 |  |
| `FILE_ACTOR_LINDAN_MOTIONS` | 0x7D5A | actor kind 83 |  |
| `FILE_ACTOR_TOMMYN_MOTIONS` | 0xD8B6 | actor kind 84 |  |
| `FILE_ACTOR_WENDYN_MOTIONS` | 0x800E | actor kind 85 |  |
| `FILE_ACTOR_BLACKN_MOTIONS` | 0x8F0C | actor kind 86 |  |
| `FILE_ACTOR_PENN_MOTIONS` | 0x252E | actor kind 87 |  |
| `FILE_ACTOR_DOGN_MOTIONS` | 0x3668 | actor kind 88 |  |
| `FILE_ACTOR_SLASH_MOTIONS` | 0x9F02 | actor kind 0 |  |
| `FILE_ACTOR_SLASH2_MOTIONS` | 0xC3F2 | actor kind 20 |  |
| `FILE_ACTOR_SLASH3_MOTIONS` | 0xF51A | actor kind 40 |  |
| `FILE_ACTOR_SLASH4_MOTIONS` | 0xAFF4 | actor kind 65 |  |
| `FILE_ACTOR_SLASH5_MOTIONS` | 0xC5C0 | actor kind 66 |  |
| `FILE_ACTOR_SLASHO_MOTIONS` | 0x737A | actor kind 70 |  |
| `FILE_ACTOR_NANCY_MOTIONS` | 0xDE48 | actor kind 1 |  |
| `FILE_ACTOR_NANCY2_MOTIONS` | 0x6032 | actor kind 21 |  |
| `FILE_ACTOR_NANCY3_MOTIONS` | 0xE65E | actor kind 41 |  |
| `FILE_ACTOR_NANCYO_MOTIONS` | 0x6CEE | actor kind 71 |  |
| `FILE_ACTOR_JAM_MOTIONS` | 0xC848 | actor kind 2 |  |
| `FILE_ACTOR_JAM2_MOTIONS` | 0xB2DA | actor kind 22 |  |
| `FILE_ACTOR_JAM3_MOTIONS` | 0xDB44 | actor kind 42 |  |
| `FILE_ACTOR_JAMO_MOTIONS` | 0x66FC | actor kind 72 |  |
| `FILE_ACTOR_LINDA_MOTIONS` | 0xE6AE | actor kind 3 |  |
| `FILE_ACTOR_LINDA2_MOTIONS` | 0x9814 | actor kind 23 |  |
| `FILE_ACTOR_LINDA3_MOTIONS` | 0xDAD4 | actor kind 43 |  |
| `FILE_ACTOR_LINDAO_MOTIONS` | 0x8938 | actor kind 73 |  |
| `FILE_ACTOR_TOMMY_MOTIONS` | 0xB6D0 | actor kind 4 |  |
| `FILE_ACTOR_TOMMY2_MOTIONS` | 0x8094 | actor kind 24, actor kind 28 |  |
| `FILE_ACTOR_TOMMY3_MOTIONS` | 0x127A2 | actor kind 44 |  |
| `FILE_ACTOR_TOMMYO_MOTIONS` | 0x5498 | actor kind 74 |  |
| `FILE_ACTOR_WENDY_MOTIONS` | 0xFE66 | actor kind 5, actor kind 7, actor kind 77 |  |
| `FILE_ACTOR_WENDY2_MOTIONS` | 0x6C2A | actor kind 25 |  |
| `FILE_ACTOR_WENDY3_MOTIONS` | 0x12DD2 | actor kind 45 |  |
| `FILE_ACTOR_WENDYO_MOTIONS` | 0x5E66 | actor kind 75 |  |
| `FILE_ACTOR_BLACK_MOTIONS` | 0xC8A4 | actor kind 6 |  |
| `FILE_ACTOR_BLACK2_MOTIONS` | 0x5A70 | actor kind 26 |  |
| `FILE_ACTOR_BLACK3_MOTIONS` | 0x11794 | actor kind 46 |  |
| `FILE_ACTOR_BLACKO_MOTIONS` | 0x53D6 | actor kind 76 |  |
| `FILE_ACTOR_PEN2_MOTIONS` | 0x40A2 | actor kind 27 |  |
| `FILE_ACTOR_DOGO_MOTIONS` | 0xB54 | actor kind 78 |  |
| `FILE_ACTOR_DINOS_MOTIONS` | 0x5788 | actor kind 9 |  |
| `FILE_ACTOR_NEZU_MOTIONS` | 0x1FE0 | actor kind 34 |  |
| `FILE_ACTOR_SNOW2_MOTIONS` | 0x1CDA | actor kind 15, actor kind 60, actor kind 61 |  |
| `FILE_ACTOR_ROBO_MOTIONS` | 0x3CDA | actor kind 11 |  |
| `FILE_ACTOR_MROBO_MOTIONS` | 0x3F40 | actor kind 69 |  |
| `FILE_ACTOR_DOG_MOTIONS` | 0x8070 | actor kind 8 |  |
| `FILE_ACTOR_KEY_O_MOTIONS` | 0x108 | actor kind 30, actor kind 31 |  |
| `FILE_ACTOR_SHARED_MOTIONS` | 0x7E3A | actor kind 100, actor kind 101, actor kind 102, and 10 more |  |

## Rows of vertices: `CornersFile (RACE_CORNERS: RaceCorners)`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_RACE_CORNERS` | 0x16E0 | race/race_scene.c |  |
| `FILE_TWIN_FLASH_CORNERS` | 0x240 | draw/twin_flash.c |  |
| `FILE_BOX_BURST_CORNERS` | 0xC00 | menu/box_burst.c |  |

## The paths of the town's people: `TownPaths`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_TOWN_PATHS` | plain, 0x2A0 | menu/town_scene.c |  |

## Texts: `MessageFile (LESSON_MESSAGES: TextFile)`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_LESSON_MESSAGES` | 0x1130 | race/lesson_windows.c |  |
| `FILE_MESSAGES_0` | 0xD80 | message_files[0] |  |
| `FILE_MESSAGES_1` | 0x660 | message_files[1] |  |
| `FILE_MESSAGES_2` | 0x2A0 | message_files[2] |  |
| `FILE_MESSAGES_3` | 0xCB0 | message_files[3] |  |
| `FILE_MESSAGES_4` | 0x1940 | message_files[4] |  |

## The words of the credits song: `SongWordsFile`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_SONG_WORDS_TIMES` | 0x2B0 | menu/credits.c |  |

## Cutscenes: `CutsceneScript`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_SCRIPT_0_0_0` | 0x78E0 | cutscene_places[0] |  |
| `FILE_SCRIPT_0_1_0` | 0x78E0 | cutscene_places[0] |  |
| `FILE_SCRIPT_1_0_0` | 0x78E0 | cutscene_places[1] |  |
| `FILE_SCRIPT_1_1_0` | 0x78E0 | cutscene_places[1] |  |
| `FILE_SCRIPT_2_0_0` | 0x78E0 | cutscene_places[2] |  |
| `FILE_SCRIPT_2_1_0` | 0x78E0 | cutscene_places[2], cutscene_places[3] |  |
| `FILE_SCRIPT_3_1_0` | 0x78E0 | cutscene_places[3] |  |
| `FILE_SCRIPT_4_0_0` | 0x78E0 | cutscene_places[4] |  |
| `FILE_SCRIPT_4_1_0` | 0x78E0 | cutscene_places[4] |  |
| `FILE_SCRIPT_5_0_0` | 0x78E0 | cutscene_places[5] |  |
| `FILE_SCRIPT_5_1_0` | 0x78E0 | cutscene_places[5] |  |
| `FILE_SCRIPT_6_0_0` | 0x78E0 | cutscene_places[6] |  |
| `FILE_SCRIPT_6_0_1` | 0x78E0 | cutscene_places[6] |  |
| `FILE_SCRIPT_6_0_2` | 0x78E0 | cutscene_places[6] |  |
| `FILE_SCRIPT_6_0_3` | 0x78E0 | cutscene_places[6] |  |
| `FILE_SCRIPT_6_1_0` | 0x78E0 | cutscene_places[6], cutscene_places[7] |  |
| `FILE_SCRIPT_7_1_0` | 0x78E0 | cutscene_places[7] |  |
| `FILE_SCRIPT_8_0_0` | 0x78E0 | cutscene_places[8] |  |
| `FILE_SCRIPT_8_0_1` | 0x78E0 | cutscene_places[8] |  |
| `FILE_SCRIPT_8_1_0` | 0x78E0 | cutscene_places[8] |  |
| `FILE_SCRIPT_9_0_0` | 0x78E0 | cutscene_places[9] |  |
| `FILE_SCRIPT_9_1_0` | 0x78E0 | cutscene_places[9] |  |
| `FILE_SCRIPT_10_0_0` | 0x78E0 | cutscene_places[10] |  |
| `FILE_SCRIPT_10_1_0` | 0x78E0 | cutscene_places[10], cutscene_places[11] |  |
| `FILE_SCRIPT_11_1_0` | 0x78E0 | cutscene_places[11] |  |
| `FILE_SCRIPT_13_0_0` | 0x78E0 | cutscene_places[13] |  |
| `FILE_SCRIPT_12_0_0` | 0x78E0 | cutscene_places[12] |  |
| `FILE_SCRIPT_14_0_0` | 0x78E0 | cutscene_places[14] |  |
| `FILE_SCRIPT_0_2_0` | 0x78E0 | cutscene_places[0] |  |
| `FILE_SCRIPT_0_2_1` | 0x78E0 | cutscene_places[0] |  |
| `FILE_SCRIPT_0_2_2` | 0x78E0 | cutscene_places[0] |  |
| `FILE_SCRIPT_10_2_0` | 0x78E0 | cutscene_places[10] |  |
| `FILE_SCRIPT_1_2_0` | 0x78E0 | cutscene_places[1] |  |
| `FILE_SCRIPT_2_2_0` | 0x78E0 | cutscene_places[2] |  |
| `FILE_SCRIPT_3_2_0` | 0x78E0 | cutscene_places[3] |  |
| `FILE_SCRIPT_4_2_0` | 0x78E0 | cutscene_places[4] |  |
| `FILE_SCRIPT_5_2_0` | 0x78E0 | cutscene_places[5] |  |
| `FILE_SCRIPT_6_2_0` | 0x78E0 | cutscene_places[6] |  |
| `FILE_SCRIPT_7_2_0` | 0x78E0 | cutscene_places[7] |  |
| `FILE_SCRIPT_8_2_0` | 0x78E0 | cutscene_places[8] |  |
| `FILE_SCRIPT_9_2_0` | 0x78E0 | cutscene_places[9] |  |

## The banks of waves: `WaveBankFile`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_PLACED_SOUND_BANK` | 0xCFD8 | sound/placed_sounds.c |  |
| `FILE_BANK_1` | 0x35BC | song_bank_files[0], song_bank_files[1], song_bank_files[2], and 12 more |  |
| `FILE_BANK_2` | 0x4BD0 | song_bank_files[4], song_bank_files[11], song_bank_files[13], and 5 more |  |
| `FILE_BANK_3` | 0x4ACC | song_bank_files[20], song_bank_files[22], song_bank_files[23], and 7 more |  |

## Songs: `SongFile`

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_SONG_1` | 0x4DDA | song_files[1] |  |
| `FILE_SONG_2` | 0x940 | song_files[2] |  |
| `FILE_SONG_3` | 0x5D1 | song_files[3] |  |
| `FILE_SONG_4` | 0x3F35 | song_files[4] |  |
| `FILE_SONG_5` | 0x11ED | song_files[5] |  |
| `FILE_SONG_6` | 0x31F | song_files[6] |  |
| `FILE_SONG_7` | 0x3C0 | song_files[7] |  |
| `FILE_SONG_8` | 0x3CD | song_files[8] |  |
| `FILE_SONG_9` | 0x33A | song_files[9] |  |
| `FILE_SONG_10` | 0x35D | song_files[10] |  |
| `FILE_SONG_11` | 0x6695 | song_files[11] |  |
| `FILE_SONG_0` | 0x4006 | song_files[0], song_files[12] |  |
| `FILE_SONG_13` | 0x5877 | song_files[13] |  |
| `FILE_SONG_14` | 0x65AD | song_files[14] |  |
| `FILE_SONG_15` | 0x73FF | song_files[15] |  |
| `FILE_SONG_16` | 0x386C | song_files[16] |  |
| `FILE_SONG_17` | 0x5D8E | song_files[17] |  |
| `FILE_SONG_18` | 0x76E9 | song_files[18] |  |
| `FILE_SONG_19` | 0x349D | song_files[19] |  |
| `FILE_SONG_20` | 0x8351 | song_files[20] |  |
| `FILE_SONG_21` | 0x4B92 | song_files[21] |  |
| `FILE_SONG_22` | 0x43A4 | song_files[22] |  |
| `FILE_SONG_23` | 0x345F | song_files[23] |  |
| `FILE_SONG_24` | 0x150B | song_files[24] |  |
| `FILE_SONG_25` | 0x53A8 | song_files[25] |  |
| `FILE_SONG_26` | 0x143D | song_files[26] |  |
| `FILE_SONG_27` | 0x1096 | song_files[27] |  |
| `FILE_SONG_28` | 0x1455 | song_files[28] |  |
| `FILE_SONG_29` | 0x2031 | song_files[29] |  |
| `FILE_SONG_30` | 0x148E | song_files[30] |  |
| `FILE_SONG_31` | 0x1BD0 | song_files[31] |  |
| `FILE_SONG_32` | 0x284E | song_files[32] |  |

## The waves' bytes, for the build alone (conv_file): no record

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_PLACED_SOUND_WAVES` | plain, 0x220850 | the placed sounds |  |
| `FILE_BANK_1_WAVES` | plain, 0x2327D0 | bank 1 |  |
| `FILE_BANK_3_WAVES` | plain, 0x13B050 | bank 3 |  |
| `FILE_BANK_2_WAVES` | plain, 0x1B8760 | bank 2 |  |

## Nothing in the game loads them; they have no record: no record

| File | Size | Who loads it | Drawn with |
|---|---|---|---|
| `FILE_UNUSED_0_SHAPES` | plain, 0x3D0 | nobody |  |
| `FILE_UNUSED_1_SHAPES` | plain, 0x2980 | nobody |  |
| `FILE_UNUSED_0_PICTURES` | plain, 0x3C0 | nobody |  |
| `FILE_UNUSED_1_PICTURES` | plain, 0x6F20 | nobody |  |
| `FILE_UNUSED_MOTIONS` | plain, 0x750 | nobody |  |
