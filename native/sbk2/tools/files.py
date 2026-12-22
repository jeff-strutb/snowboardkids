#!/usr/bin/env python3
"""files.py: every file of the cartridge, by its place.

The list below runs from the first file to the last without a gap. From it are made
  include/files.h        the FileIds (between the two marks there)
  convert/files.c        where each lies (likewise), and convert/convert.h the kinds of files
  build-notes/files.md   who loads what, and what it is drawn with
  build-notes/files-renames.txt   the source's old name for a file, and its FileId

  python3 native/sbk2/tools/files.py           writes them
  python3 native/sbk2/tools/files.py --check   looks through the cartridge as well: that
                                               each packed file ends where the list says
"""
import collections
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PORT = os.path.dirname(HERE)
ROOT = os.path.dirname(os.path.dirname(PORT))
ROM = os.path.join(ROOT, 'references', 'Snowboard Kids 2 (USA).z64')

# start, end, size when unpacked (- for a plain one), name, kind | its name in the source
# until now | who loads it | what it is drawn with
LIST = """
0B7E70 0B9C40 -      COURSE_THINGS_SHAPES           shapes    | course_plain_file | CommonLoadPlainFile, course/course_files.c | COURSE_THINGS_PICTURES
0B9C40 0C2E50 -      COURSE_0_SHAPES                shapes    |  | CourseLoadPlainFile(0) | COURSE_0_PICTURES
0C2E50 0CE7A0 -      COURSE_1_SHAPES                shapes    |  | CourseLoadPlainFile(1) | COURSE_1_PICTURES
0CE7A0 0DA9D0 -      COURSE_2_SHAPES                shapes    |  | CourseLoadPlainFile(2) | COURSE_2_PICTURES
0DA9D0 0E6880 -      COURSE_3_SHAPES                shapes    |  | CourseLoadPlainFile(3) | COURSE_3_PICTURES
0E6880 0F2B50 -      COURSE_4_SHAPES                shapes    |  | CourseLoadPlainFile(4) | COURSE_4_PICTURES
0F2B50 1004E0 -      COURSE_5_SHAPES                shapes    |  | CourseLoadPlainFile(5) | COURSE_5_PICTURES
1004E0 10B010 -      COURSE_6_SHAPES                shapes    |  | CourseLoadPlainFile(6) | COURSE_6_PICTURES
10B010 116860 -      COURSE_7_SHAPES                shapes    |  | CourseLoadPlainFile(7) | COURSE_7_PICTURES
116860 124DD0 -      COURSE_8_SHAPES                shapes    |  | CourseLoadPlainFile(8) | COURSE_8_PICTURES
124DD0 132BB0 -      COURSE_9_SHAPES                shapes    |  | CourseLoadPlainFile(9) | COURSE_9_PICTURES
132BB0 13D660 -      COURSE_10_SHAPES               shapes    |  | CourseLoadPlainFile(10) | COURSE_10_PICTURES
13D660 147B70 -      COURSE_11_SHAPES               shapes    |  | CourseLoadPlainFile(11) | COURSE_11_PICTURES
147B70 156C00 -      COURSE_12_SHAPES               shapes    |  | CourseLoadPlainFile(12) | COURSE_12_PICTURES
156C00 165720 -      COURSE_13_SHAPES               shapes    |  | CourseLoadPlainFile(13) | COURSE_13_PICTURES
165720 16D920 -      COURSE_14_SHAPES               shapes    |  | CourseLoadPlainFile(14), course_plain_files[15] | COURSE_14_PICTURES
16D920 170780 -      RIDER_SLASH_0_SHAPES           shapes    |  | RiderModelLoad(0, 0) | RIDER_SLASH_0_PICTURES
170780 1734B0 -      RIDER_SLASH_1_SHAPES           shapes    |  | RiderModelLoad(0, 1) | RIDER_SLASH_1_PICTURES
1734B0 1768E0 -      RIDER_SLASH_2_SHAPES           shapes    |  | RiderModelLoad(0, 2) | RIDER_SLASH_2_PICTURES
1768E0 1793A0 -      RIDER_SLASH_3_SHAPES           shapes    |  | RiderModelLoad(0, 3) | RIDER_SLASH_3_PICTURES
1793A0 17BE20 -      RIDER_NANCY_0_SHAPES           shapes    |  | RiderModelLoad(1, 0) | RIDER_NANCY_0_PICTURES
17BE20 17EA60 -      RIDER_NANCY_1_SHAPES           shapes    |  | RiderModelLoad(1, 1) | RIDER_NANCY_1_PICTURES
17EA60 1817F0 -      RIDER_NANCY_2_SHAPES           shapes    |  | RiderModelLoad(1, 2) | RIDER_NANCY_2_PICTURES
1817F0 184050 -      RIDER_NANCY_3_SHAPES           shapes    |  | RiderModelLoad(1, 3) | RIDER_NANCY_3_PICTURES
184050 186B10 -      RIDER_JAM_0_SHAPES             shapes    |  | RiderModelLoad(2, 0) | RIDER_JAM_0_PICTURES
186B10 189C20 -      RIDER_JAM_1_SHAPES             shapes    |  | RiderModelLoad(2, 1) | RIDER_JAM_1_PICTURES
189C20 18C490 -      RIDER_JAM_2_SHAPES             shapes    |  | RiderModelLoad(2, 2) | RIDER_JAM_2_PICTURES
18C490 18F2B0 -      RIDER_JAM_3_SHAPES             shapes    |  | RiderModelLoad(2, 3) | RIDER_JAM_3_PICTURES
18F2B0 191EA0 -      RIDER_LINDA_0_SHAPES           shapes    |  | RiderModelLoad(3, 0) | RIDER_LINDA_0_PICTURES
191EA0 194840 -      RIDER_LINDA_1_SHAPES           shapes    |  | RiderModelLoad(3, 1) | RIDER_LINDA_1_PICTURES
194840 197300 -      RIDER_LINDA_2_SHAPES           shapes    |  | RiderModelLoad(3, 2) | RIDER_LINDA_2_PICTURES
197300 199A90 -      RIDER_LINDA_3_SHAPES           shapes    |  | RiderModelLoad(3, 3) | RIDER_LINDA_3_PICTURES
199A90 19CCF0 -      RIDER_TOMMY_0_SHAPES           shapes    |  | RiderModelLoad(4, 0) | RIDER_TOMMY_0_PICTURES
19CCF0 1A0190 -      RIDER_TOMMY_1_SHAPES           shapes    |  | RiderModelLoad(4, 1) | RIDER_TOMMY_1_PICTURES
1A0190 1A35C0 -      RIDER_TOMMY_2_SHAPES           shapes    |  | RiderModelLoad(4, 2) | RIDER_TOMMY_2_PICTURES
1A35C0 1A6B00 -      RIDER_TOMMY_3_SHAPES           shapes    |  | RiderModelLoad(4, 3) | RIDER_TOMMY_3_PICTURES
1A6B00 1A9B70 -      RIDER_WENDY_0_SHAPES           shapes    |  | RiderModelLoad(5, 0) | RIDER_WENDY_0_PICTURES
1A9B70 1ACCA0 -      RIDER_WENDY_1_SHAPES           shapes    |  | RiderModelLoad(5, 1) | RIDER_WENDY_1_PICTURES
1ACCA0 1AFBA0 -      RIDER_WENDY_2_SHAPES           shapes    |  | RiderModelLoad(5, 2) | RIDER_WENDY_2_PICTURES
1AFBA0 1B26E0 -      RIDER_WENDY_3_SHAPES           shapes    |  | RiderModelLoad(5, 3) | RIDER_WENDY_3_PICTURES
1B26E0 1B5A40 -      RIDER_BLACK_0_SHAPES           shapes    |  | RiderModelLoad(6, 0) | RIDER_BLACK_0_PICTURES
1B5A40 1B8DE0 -      RIDER_BLACK_1_SHAPES           shapes    |  | RiderModelLoad(6, 1) | RIDER_BLACK_1_PICTURES
1B8DE0 1BC420 -      RIDER_BLACK_2_SHAPES           shapes    |  | RiderModelLoad(6, 2) | RIDER_BLACK_2_PICTURES
1BC420 1BF7B0 -      RIDER_BLACK_3_SHAPES           shapes    |  | RiderModelLoad(6, 3) | RIDER_BLACK_3_PICTURES
1BF7B0 1C1B20 -      RIDER_PEN_0_SHAPES             shapes    |  | RiderModelLoad(7, 0) | RIDER_PEN_0_PICTURES
1C1B20 1C4240 -      RIDER_PEN_1_SHAPES             shapes    |  | RiderModelLoad(7, 1) | RIDER_PEN_1_PICTURES
1C4240 1C6520 -      RIDER_PEN_2_SHAPES             shapes    |  | RiderModelLoad(7, 2) | RIDER_PEN_2_PICTURES
1C6520 1C87D0 -      RIDER_PEN_3_SHAPES             shapes    |  | RiderModelLoad(7, 3) | RIDER_PEN_3_PICTURES
1C87D0 1CB5C0 -      RIDER_DOG_0_SHAPES             shapes    |  | RiderModelLoad(8, 0) | RIDER_DOG_0_PICTURES
1CB5C0 1CE250 -      RIDER_DOG_1_SHAPES             shapes    |  | RiderModelLoad(8, 1) | RIDER_DOG_1_PICTURES
1CE250 1D0CC0 -      RIDER_DOG_2_SHAPES             shapes    |  | RiderModelLoad(8, 2) | RIDER_DOG_2_PICTURES
1D0CC0 1D3FF0 -      RIDER_DOG_3_SHAPES             shapes    |  | RiderModelLoad(8, 3) | RIDER_DOG_3_PICTURES
1D3FF0 1D54C0 -      RIDER_DINOS_SHAPES             shapes    |  | RiderModelLoad(9, 0), RiderModelLoad(9, 1), RiderModelLoad(9, 2), RiderModelLoad(9, 3) | RIDER_DINOS_PICTURES
1D54C0 1D59D0 -      RIDER_SNOW_SHAPES              shapes    |  | RiderModelLoad(10, 0), RiderModelLoad(10, 1), RiderModelLoad(10, 2), RiderModelLoad(10, 3) | RIDER_SNOW_PICTURES
1D59D0 1D8E50 -      RIDER_ROBO_SHAPES              shapes    |  | RiderModelLoad(11, 0), RiderModelLoad(11, 1), RiderModelLoad(11, 2), RiderModelLoad(11, 3) | RIDER_ROBO_PICTURES
1D8E50 1D8FB0 -      BOARD_0_SHAPES                 shapes    |  | BoardModelLoad(0) | BOARD_0_PICTURES and a paint
1D8FB0 1D9110 -      BOARD_1_SHAPES                 shapes    |  | BoardModelLoad(1) | BOARD_1_PICTURES and a paint
1D9110 1D9270 -      BOARD_2_SHAPES                 shapes    |  | BoardModelLoad(2) | BOARD_2_PICTURES and a paint
1D9270 1D93E0 -      BOARD_3_SHAPES                 shapes    |  | BoardModelLoad(3) | BOARD_3_PICTURES and a paint
1D93E0 1D9550 -      BOARD_4_SHAPES                 shapes    |  | BoardModelLoad(4) | BOARD_4_PICTURES and a paint
1D9550 1D96C0 -      BOARD_5_SHAPES                 shapes    |  | BoardModelLoad(5) | BOARD_5_PICTURES and a paint
1D96C0 1D9810 -      BOARD_6_SHAPES                 shapes    |  | BoardModelLoad(6) | BOARD_6_PICTURES and a paint
1D9810 1D9960 -      BOARD_7_SHAPES                 shapes    |  | BoardModelLoad(7) | BOARD_7_PICTURES and a paint
1D9960 1D9AB0 -      BOARD_8_SHAPES                 shapes    |  | BoardModelLoad(8) | BOARD_8_PICTURES and a paint
1D9AB0 1D9C20 -      BOARD_9_SHAPES                 shapes    |  | BoardModelLoad(9) | BOARD_9_PICTURES
1D9C20 1D9D60 -      BOARD_10_SHAPES                shapes    |  | BoardModelLoad(10) | BOARD_10_PICTURES
1D9D60 1D9EB0 -      BOARD_11_SHAPES                shapes    |  | BoardModelLoad(11) | BOARD_11_PICTURES
1D9EB0 1D9FD0 -      BOARD_12_SHAPES                shapes    |  | BoardModelLoad(12) | BOARD_12_PICTURES
1D9FD0 1DA0E0 -      BOARD_13_SHAPES                shapes    |  | BoardModelLoad(13) | BOARD_13_PICTURES
1DA0E0 1DA1F0 -      BOARD_14_SHAPES                shapes    |  | BoardModelLoad(14) | BOARD_14_PICTURES
1DA1F0 1DA3A0 -      BOARD_15_SHAPES                shapes    |  | BoardModelLoad(15) | BOARD_15_PICTURES
1DA3A0 1DA4F0 -      BOARD_16_SHAPES                shapes    |  | BoardModelLoad(16) | BOARD_16_PICTURES
1DA4F0 1DA660 -      BOARD_17_SHAPES                shapes    |  | BoardModelLoad(17) | BOARD_17_PICTURES
1DA660 1DC0D0 -      -                              code      | | |
1DC0D0 1DC260 -      CHARACTER_MARKS_SHAPES         shapes    | character_marks_places_file | menu/character_marks.c | CHARACTER_MARKS_PICTURES
1DC260 1E8900 -      -                              code      | | |
1E8900 1E8A90 -      ACTOR_LIFT_TABLE_3_SHAPES      shapes    |  | actor kind 95 | ACTOR_LIFT_TABLE_3_PICTURES
1E8A90 1E8E60 -      ACTOR_LIFT_TABLE_2_SHAPES      shapes    |  | actor kind 94 | ACTOR_LIFT_TABLE_2_PICTURES
1E8E60 1E9300 -      PLACE_LINDA_ROOM_B_SHAPES      shapes    |  | place kind 5 | PLACE_LINDA_ROOM_B_PICTURES
1E9300 1E9490 -      ACTOR_LIFT_TABLE_1_SHAPES      shapes    |  | actor kind 91 | ACTOR_LIFT_TABLE_1_PICTURES
1E9490 1E9790 -      ACTOR_LIFT_TABLE_0_SHAPES      shapes    |  | actor kind 90 | ACTOR_LIFT_TABLE_0_PICTURES
1E9790 1E9C40 -      PLACE_LINDA_ROOM_P_SHAPES      shapes    |  | place kind 4 | PLACE_LINDA_ROOM_P_PICTURES
1E9C40 1EA200 -      ACTOR_DOOR_SHAPES              shapes    |  | actor kind 89 | ACTOR_DOOR_PICTURES
1EA200 1EA480 -      ACTOR_BOMB_2_SHAPES            shapes    |  | actor kind 79, held kind 16 | ACTOR_BOMB_2_PICTURES
1EA480 1EACD0 -      PLACE_HAUNTED_SHAPES           shapes    |  | place kind 11 | PLACE_HAUNTED_PICTURES
1EACD0 1EAEF0 -      HELD_15_SHAPES                 shapes    |  | held kind 15 | HELD_15_PICTURES
1EAEF0 1EC940 -      ACTOR_ROBOT_SHAPES             shapes    |  | actor kind 69, actor kind 112 | ACTOR_ROBOT_PICTURES
1EC940 1ECAD0 -      ACTOR_BURGER_SHAPES            shapes    |  | actor kind 68, held kind 5 | ACTOR_BURGER_PICTURES
1ECAD0 1ED370 -      ACTOR_HELICOPTER_SHAPES        shapes    |  | actor kind 67 | ACTOR_HELICOPTER_PICTURES
1ED370 1ED5F0 -      ACTOR_RABBIT_SHAPES            shapes    |  | actor kind 64, actor kind 113 | ACTOR_RABBIT_PICTURES
1ED5F0 1ED740 -      ACTOR_PRESENT_0_SHAPES         shapes    |  | actor kind 62 | ACTOR_PRESENT_0_PICTURES
1ED740 1ED890 -      ACTOR_PRESENT_1_SHAPES         shapes    |  | actor kind 63 | ACTOR_PRESENT_1_PICTURES
1ED890 1ED9E0 -      HELD_1_SHAPES                  shapes    |  | held kind 1 | HELD_1_PICTURES
1ED9E0 1EDB30 -      HELD_2_SHAPES                  shapes    |  | held kind 2 | HELD_2_PICTURES
1EDB30 1EDCF0 -      ACTOR_DISH_SHAPES              shapes    |  | actor kind 59, held kind 13 | ACTOR_DISH_PICTURES
1EDCF0 1EDEE0 -      ACTOR_PARCEL_SHAPES            shapes    |  | actor kind 49 | ACTOR_PARCEL_PICTURES
1EDEE0 1EE140 -      ACTOR_TABLE_SHAPES             shapes    |  | actor kind 48 | ACTOR_TABLE_PICTURES
1EE140 1EE410 -      ACTOR_RADIO_SHAPES             shapes    |  | actor kind 47 | ACTOR_RADIO_PICTURES
1EE410 1EE7D0 -      ACTOR_POT_SHAPES               shapes    |  | actor kind 14, held kind 12 | ACTOR_POT_PICTURES
1EE7D0 1EEC10 -      ACTOR_CUP_SHAPES               shapes    |  | actor kind 13, held kind 11 | ACTOR_CUP_PICTURES
1EEC10 1EEDF0 -      ACTOR_CHAIR_SHAPES             shapes    |  | actor kind 12 | ACTOR_CHAIR_PICTURES
1EEDF0 1EF1C0 -      UNUSED_0_SHAPES                unused    |  | nobody | 
1EF1C0 1EF780 -      ACTOR_SNOWMAN_3_SHAPES         shapes    |  | actor kind 60 | ACTOR_SNOWMAN_3_PICTURES
1EF780 1EFB50 -      ACTOR_SNOWMAN_2_SHAPES         shapes    |  | actor kind 15 | ACTOR_SNOWMAN_2_PICTURES
1EFB50 1F1DB0 -      PLACE_TOWN_SHAPES              shapes    |  | place kind 0, place kind 1, place kind 7 | PLACE_TOWN_PICTURES
1F1DB0 1F4730 -      UNUSED_1_SHAPES                unused    |  | nobody | 
1F4730 1F5270 -      PLACE_JUNGLE_SHAPES            shapes    |  | place kind 8 | PLACE_JUNGLE_PICTURES
1F5270 1F5FD0 -      PLACE_JUNGLE_2_SHAPES          shapes    |  | place kind 12 | PLACE_JUNGLE_2_PICTURES
1F5FD0 1F6D00 -      PLACE_SPACE_SHAPES             shapes    |  | place kind 9 | PLACE_SPACE_PICTURES
1F6D00 1F7DB0 -      PLACE_YAMA_SHAPES              shapes    |  | place kind 2 | PLACE_YAMA_PICTURES
1F7DB0 1F8D10 -      PLACE_YAMA_NIGHT_SHAPES        shapes    |  | place kind 3 | PLACE_YAMA_NIGHT_PICTURES
1F8D10 1F94F0 -      ACTOR_UFO_SHAPES               shapes    |  | actor kind 19, actor kind 115 | ACTOR_UFO_PICTURES
1F94F0 1FA080 -      PLACE_WENDY_HOUSE_SHAPES       shapes    |  | place kind 6 | PLACE_WENDY_HOUSE_PICTURES
1FA080 1FB040 -      PLACE_ISLAND_SHAPES            shapes    |  | place kind 10 | PLACE_ISLAND_PICTURES
1FB040 1FB4E0 -      ACTOR_BUS_SHAPES               shapes    |  | actor kind 18 | ACTOR_BUS_PICTURES
1FB4E0 1FB8B0 -      ROCKET_FAN_SHAPES              shapes    | rocket_fan_shapes_file | menu/rocket_fan.c | ROCKET_FAN_PICTURES
1FB8B0 1FBE00 -      GROWING_MARK_SHAPES            shapes    | growing_mark_vertices_file | rider/growing_mark.c | GROWING_MARK_PICTURES
1FBE00 1FBF30 -      ACTOR_NEWSPAPER_SHAPES         shapes    |  | actor kind 39, held kind 6 | ACTOR_NEWSPAPER_PICTURES
1FBF30 1FC140 -      ACTOR_POST_SHAPES              shapes    |  | actor kind 38 | ACTOR_POST_PICTURES
1FC140 1FC370 -      ACTOR_POSTER_SHAPES            shapes    |  | actor kind 37 | ACTOR_POSTER_PICTURES
1FC370 1FC700 -      ACTOR_CAKE_SHAPES              shapes    |  | actor kind 36 | ACTOR_CAKE_PICTURES
1FC700 1FC9A0 -      ACTOR_CRAB_SHAPES              shapes    |  | actor kind 33, actor kind 116, held kind 8 | ACTOR_CRAB_PICTURES
1FC9A0 1FCBA0 -      ACTOR_CAKE_EATEN_SHAPES        shapes    |  | actor kind 35 | ACTOR_CAKE_EATEN_PICTURES
1FCBA0 1FCE20 -      ACTOR_ITEM_BOX_L_SHAPES        shapes    |  | actor kind 32, held kind 14 | ACTOR_ITEM_BOX_L_PICTURES
1FCE20 1FD350 -      ACTOR_ITEM_BOX_O_SHAPES        shapes    |  | actor kind 29 | ACTOR_ITEM_BOX_O_PICTURES
1FD350 1FD500 -      ACTOR_KEY_O_SHAPES             shapes    |  | actor kind 30 | ACTOR_KEY_O_PICTURES
1FD500 1FD6B0 -      ACTOR_KEY_L_SHAPES             shapes    |  | actor kind 31 | ACTOR_KEY_L_PICTURES
1FD6B0 1FDA30 -      ACTOR_MOUSE_SHAPES             shapes    |  | actor kind 34 | ACTOR_MOUSE_PICTURES
1FDA30 1FEEE0 -      FACES_SLASH_0_SHAPES           shapes    |  | FaceSet 0 of SLASH | FACES_SLASH_0_PICTURES
1FEEE0 200580 -      FACES_SLASH_1_SHAPES           shapes    |  | FaceSet 1 of SLASH | FACES_SLASH_1_PICTURES
200580 202550 -      FACES_SLASH_2_SHAPES           shapes    |  | FaceSet 2 of SLASH | FACES_SLASH_2_PICTURES
202550 203C30 -      FACES_SLASH_3_SHAPES           shapes    |  | FaceSet 3 of SLASH | FACES_SLASH_3_PICTURES
203C30 204980 -      FACES_NANCY_0_SHAPES           shapes    |  | FaceSet 0 of NANCY | FACES_NANCY_0_PICTURES
204980 205510 -      FACES_NANCY_1_SHAPES           shapes    |  | FaceSet 1 of NANCY | FACES_NANCY_1_PICTURES
205510 206080 -      FACES_NANCY_2_SHAPES           shapes    |  | FaceSet 2 of NANCY | FACES_NANCY_2_PICTURES
206080 206C10 -      FACES_NANCY_3_SHAPES           shapes    |  | FaceSet 3 of NANCY | FACES_NANCY_3_PICTURES
206C10 207A30 -      FACES_JAM_0_SHAPES             shapes    |  | FaceSet 0 of JAM | FACES_JAM_0_PICTURES
207A30 208AC0 -      FACES_JAM_1_SHAPES             shapes    |  | FaceSet 1 of JAM | FACES_JAM_1_PICTURES
208AC0 209A40 -      FACES_JAM_2_SHAPES             shapes    |  | FaceSet 2 of JAM | FACES_JAM_2_PICTURES
209A40 20B0B0 -      FACES_JAM_3_SHAPES             shapes    |  | FaceSet 3 of JAM | FACES_JAM_3_PICTURES
20B0B0 20BB50 -      FACES_LINDA_0_SHAPES           shapes    |  | FaceSet 0 of LINDA | FACES_LINDA_0_PICTURES
20BB50 20C5F0 -      FACES_LINDA_1_SHAPES           shapes    |  | FaceSet 1 of LINDA | FACES_LINDA_1_PICTURES
20C5F0 20D040 -      FACES_LINDA_2_SHAPES           shapes    |  | FaceSet 2 of LINDA | FACES_LINDA_2_PICTURES
20D040 20DAE0 -      FACES_LINDA_3_SHAPES           shapes    |  | FaceSet 3 of LINDA | FACES_LINDA_3_PICTURES
20DAE0 20E850 -      FACES_TOMMY_0_SHAPES           shapes    |  | FaceSet 0 of TOMMY | FACES_TOMMY_0_PICTURES
20E850 20F730 -      FACES_TOMMY_1_SHAPES           shapes    |  | FaceSet 1 of TOMMY | FACES_TOMMY_1_PICTURES
20F730 210390 -      FACES_TOMMY_2_SHAPES           shapes    |  | FaceSet 2 of TOMMY | FACES_TOMMY_2_PICTURES
210390 2110E0 -      FACES_TOMMY_3_SHAPES           shapes    |  | FaceSet 3 of TOMMY | FACES_TOMMY_3_PICTURES
2110E0 211920 -      FACES_WENDY_0_SHAPES           shapes    |  | FaceSet 0 of WENDY | FACES_WENDY_0_PICTURES
211920 211F40 -      FACES_WENDY_1_SHAPES           shapes    |  | FaceSet 1 of WENDY | FACES_WENDY_1_PICTURES
211F40 2125A0 -      FACES_WENDY_2_SHAPES           shapes    |  | FaceSet 2 of WENDY | FACES_WENDY_2_PICTURES
2125A0 212CF0 -      FACES_WENDY_3_SHAPES           shapes    |  | FaceSet 3 of WENDY | FACES_WENDY_3_PICTURES
212CF0 214B70 -      FACES_BLACK_SHAPES             shapes    |  | FaceSet 0 of BLACK, FaceSet 1 of BLACK, FaceSet 2 of BLACK, FaceSet 3 of BLACK | FACES_BLACK_PICTURES
214B70 214E70 -      FACES_PEN_SHAPES               shapes    |  | FaceSet 0 of PEN, FaceSet 1 of PEN, FaceSet 2 of PEN, FaceSet 3 of PEN | FACES_PEN_PICTURES
214E70 214F20 -      IRIS_0_SHAPES                  shapes    |  | iris_files[0] | IRIS_0_PICTURES
214F20 214FC0 -      IRIS_1_SHAPES                  shapes    |  | iris_files[1] | IRIS_1_PICTURES
214FC0 215120 -      HELD_0_SHAPES                  shapes    |  | held kind 0 | HELD_0_PICTURES
215120 2151D0 -      LIGHT_SPOT_SHAPES              shapes    | light_spot_shapes_file | menu/light_spot.c | LIGHT_SPOT_PICTURES
2151D0 215280 -      GROWING_LIGHT_SHAPES           shapes    | growing_light_shapes_file | menu/growing_light.c, menu/light_spot.c | GROWING_LIGHT_PICTURES
215280 215360 -      HELD_3_SHAPES                  shapes    |  | held kind 3 | HELD_3_PICTURES
215360 215440 -      HELD_17_SHAPES                 shapes    |  | held kind 17 | HELD_17_PICTURES
215440 215550 -      HELD_4_SHAPES                  shapes    |  | held kind 4 | HELD_4_PICTURES
215550 215700 -      HELD_7_SHAPES                  shapes    |  | held kind 7 | HELD_7_PICTURES
215700 2158B0 -      HELD_9_SHAPES                  shapes    |  | held kind 9 | HELD_9_PICTURES
2158B0 215A60 -      HELD_10_SHAPES                 shapes    |  | held kind 10 | HELD_10_PICTURES
215A60 215D70 -      HELD_18_SHAPES                 shapes    |  | held kind 18 | HELD_18_PICTURES
215D70 216290 918    FIRST_LETTERS                  sheet     | first_letters_file | - | 
216290 218F00 5740   COURSE_THINGS_PICTURES         pictures  | course_shared_file_1 | CommonLoadPackedFile, course/course_files.c | COURSE_THINGS_SHAPES
218F00 224420 14CB0  COURSE_0_PICTURES              pictures  |  | CourseLoadThirdFile(0) | COURSE_0_SHAPES
224420 226BA0 24A8   COURSE_0_GROUND                ground    |  | CourseLoadFirstFile(0) | 
226BA0 228400 2208   COURSE_0_SPRITES               sheet     |  | CourseLoadSecondFile(0) | 
228400 23CB80 1D560  COURSE_1_PICTURES              pictures  |  | CourseLoadThirdFile(1) | COURSE_1_SHAPES
23CB80 240520 3468   COURSE_1_GROUND                ground    |  | CourseLoadFirstFile(1) | 
240520 2415B0 1BA8   COURSE_1_SPRITES               sheet     |  | CourseLoadSecondFile(1) | 
2415B0 24D6C0 182B0  COURSE_2_PICTURES              pictures  |  | CourseLoadThirdFile(2) | COURSE_2_SHAPES
24D6C0 251060 342A   COURSE_2_GROUND                ground    |  | CourseLoadFirstFile(2) | 
251060 252E80 2A58   COURSE_2_SPRITES               sheet     |  | CourseLoadSecondFile(2) | 
252E80 261530 181D0  COURSE_3_PICTURES              pictures  |  | CourseLoadThirdFile(3) | COURSE_3_SHAPES
261530 264EC0 342A   COURSE_3_GROUND                ground    |  | CourseLoadFirstFile(3) | 
264EC0 266C50 2A58   COURSE_3_SPRITES               sheet     |  | CourseLoadSecondFile(3) | 
266C50 274E20 1C6C0  COURSE_4_PICTURES              pictures  |  | CourseLoadThirdFile(4) | COURSE_4_SHAPES
274E20 27A020 4A9A   COURSE_4_GROUND                ground    |  | CourseLoadFirstFile(4) | 
27A020 27A780 918    COURSE_4_SPRITES               sheet     |  | CourseLoadSecondFile(4) | 
27A780 28BA90 21480  COURSE_5_PICTURES              pictures  |  | CourseLoadThirdFile(5) | COURSE_5_SHAPES
28BA90 28FF50 3F92   COURSE_5_GROUND                ground    |  | CourseLoadFirstFile(5) | 
28FF50 290D70 1528   COURSE_5_SPRITES               sheet     |  | CourseLoadSecondFile(5) | 
290D70 29DF80 176D0  COURSE_6_PICTURES              pictures  |  | CourseLoadThirdFile(6) | COURSE_6_SHAPES
29DF80 2A1080 2E50   COURSE_6_GROUND                ground    |  | CourseLoadFirstFile(6) | 
2A1080 2A2810 1D68   COURSE_6_SPRITES               sheet     |  | CourseLoadSecondFile(6) | 
2A2810 2B0500 19040  COURSE_7_PICTURES              pictures  |  | CourseLoadThirdFile(7) | COURSE_7_SHAPES
2B0500 2B35E0 2E50   COURSE_7_GROUND                ground    |  | CourseLoadFirstFile(7) | 
2B35E0 2B45F0 1298   COURSE_7_SPRITES               sheet     |  | CourseLoadSecondFile(7) | 
2B45F0 2C8310 27BE0  COURSE_8_PICTURES              pictures  |  | CourseLoadThirdFile(8) | COURSE_8_SHAPES
2C8310 2CD0D0 4742   COURSE_8_GROUND                ground    |  | CourseLoadFirstFile(8) | 
2CD0D0 2CD790 BC8    COURSE_8_SPRITES               sheet     |  | CourseLoadSecondFile(8) | 
2CD790 2DFA30 25EA0  COURSE_9_PICTURES              pictures  |  | CourseLoadThirdFile(9) | COURSE_9_SHAPES
2DFA30 2E59C0 59B6   COURSE_9_GROUND                ground    |  | CourseLoadFirstFile(9) | 
2E59C0 2E6CC0 15E8   COURSE_9_SPRITES               sheet     |  | CourseLoadSecondFile(9) | 
2E6CC0 2F6620 1C050  COURSE_10_PICTURES             pictures  |  | CourseLoadThirdFile(10) | COURSE_10_SHAPES
2F6620 2FA740 3BE6   COURSE_10_GROUND               ground    |  | CourseLoadFirstFile(10) | 
2FA740 2FC440 2C28   COURSE_10_SPRITES              sheet     |  | CourseLoadSecondFile(10) | 
2FC440 30B250 1ACD0  COURSE_11_PICTURES             pictures  |  | CourseLoadThirdFile(11) | COURSE_11_SHAPES
30B250 30F370 3BE6   COURSE_11_GROUND               ground    |  | CourseLoadFirstFile(11) | 
30F370 30F9D0 938    COURSE_11_SPRITES              sheet     |  | CourseLoadSecondFile(11) | 
30F9D0 322130 20640  COURSE_12_PICTURES             pictures  |  | CourseLoadThirdFile(12) | COURSE_12_SHAPES
322130 325120 2C9E   COURSE_12_GROUND               ground    |  | CourseLoadFirstFile(12) | 
325120 325260 438    COURSE_12_SPRITES              sheet     |  | CourseLoadSecondFile(12) | 
325260 3375E0 20210  COURSE_13_PICTURES             pictures  |  | CourseLoadThirdFile(13) | COURSE_13_SHAPES
3375E0 33A5D0 2C9E   COURSE_13_GROUND               ground    |  | CourseLoadFirstFile(13) | 
33A5D0 33A710 438    COURSE_13_SPRITES              sheet     |  | CourseLoadSecondFile(13) | 
33A710 3471A0 16160  COURSE_14_PICTURES             pictures  |  | CourseLoadThirdFile(14), course_third_files[15] | COURSE_14_SHAPES
3471A0 34A2C0 2E2C   COURSE_14_GROUND               ground    |  | CourseLoadFirstFile(14), course_first_files[15] | 
34A2C0 34A750 438    COURSE_14_SPRITES              sheet     |  | CourseLoadSecondFile(14), course_second_files[15] | 
34A750 34AB10 3A0    PICTURE_BOARDS_0               places    |  | picture_board_files[0] | 
34AB10 34AF20 3B0    PICTURE_BOARDS_4               places    |  | picture_board_files[4] | 
34AF20 34B450 510    PICTURE_BOARDS_3               places    |  | picture_board_files[3] | 
34B450 34B800 3E0    PICTURE_BOARDS_5               places    |  | picture_board_files[5] | 
34B800 34B8B0 B0     PICTURE_BOARDS_10              places    |  | picture_board_files[10] | 
34B8B0 34BB10 270    PICTURE_BOARDS_6               places    |  | picture_board_files[6] | 
34BB10 34BDE0 340    PICTURE_BOARDS_1               places    |  | picture_board_files[1] | 
34BDE0 34C100 330    PICTURE_BOARDS_2               places    |  | picture_board_files[2] | 
34C100 34C750 810    PICTURE_BOARDS_11              places    |  | picture_board_files[11] | 
34C750 34CA30 280    PICTURE_BOARDS_8               places    |  | picture_board_files[8] | 
34CA30 34CAB0 90     PICTURE_BOARDS_9               places    |  | picture_board_files[9] | 
34CAB0 34CB50 B0     PICTURE_BOARDS_7               places    |  | picture_board_files[7] | 
34CB50 34F7E0 5E28   COURSE_PANEL_SPRITES           sheet     | course_shared_file_2 | CourseThingsLoadLargeFile, course/course_files.c, race/race_scene.c | 
34F7E0 34F9A0 438    PAPER_SPRITES                  sheet     | course_shared_file_3 | CourseThingsLoadFirstSmall, course/course_files.c | 
34F9A0 350140 E08    COURSE_SMALL_SPRITES_2         sheet     | course_shared_file_4 | CourseThingsLoadSecondSmall, course/course_files.c | 
350140 3505F0 868    COURSE_SMALL_SPRITES_3         sheet     | course_shared_file_5 | CourseThingsLoadThirdSmall, course/course_files.c | 
3505F0 350C70 A88    COURSE_SMALL_SPRITES_4         sheet     | course_shared_file_6 | CourseThingsLoadFourthSmall, course/course_files.c | 
350C70 352A40 45A0   RIDER_SLASH_0_PICTURES         pictures  |  | RiderPicturesLoad(0, 0) | RIDER_SLASH_0_SHAPES
352A40 354A80 4870   RIDER_SLASH_1_PICTURES         pictures  |  | RiderPicturesLoad(0, 1) | RIDER_SLASH_1_SHAPES
354A80 356F50 54D0   RIDER_SLASH_2_PICTURES         pictures  |  | RiderPicturesLoad(0, 2) | RIDER_SLASH_2_SHAPES
356F50 358E80 48E0   RIDER_SLASH_3_PICTURES         pictures  |  | RiderPicturesLoad(0, 3) | RIDER_SLASH_3_SHAPES
358E80 35AC60 42A0   RIDER_NANCY_0_PICTURES         pictures  |  | RiderPicturesLoad(1, 0) | RIDER_NANCY_0_SHAPES
35AC60 35CA40 43F0   RIDER_NANCY_1_PICTURES         pictures  |  | RiderPicturesLoad(1, 1) | RIDER_NANCY_1_SHAPES
35CA40 35E810 43E0   RIDER_NANCY_2_PICTURES         pictures  |  | RiderPicturesLoad(1, 2) | RIDER_NANCY_2_SHAPES
35E810 360460 4120   RIDER_NANCY_3_PICTURES         pictures  |  | RiderPicturesLoad(1, 3) | RIDER_NANCY_3_SHAPES
360460 3622B0 4300   RIDER_JAM_0_PICTURES           pictures  |  | RiderPicturesLoad(2, 0) | RIDER_JAM_0_SHAPES
3622B0 364550 4D10   RIDER_JAM_1_PICTURES           pictures  |  | RiderPicturesLoad(2, 1) | RIDER_JAM_1_SHAPES
364550 366550 4640   RIDER_JAM_2_PICTURES           pictures  |  | RiderPicturesLoad(2, 2) | RIDER_JAM_2_SHAPES
366550 3686A0 49C0   RIDER_JAM_3_PICTURES           pictures  |  | RiderPicturesLoad(2, 3) | RIDER_JAM_3_SHAPES
3686A0 36A3E0 4360   RIDER_LINDA_0_PICTURES         pictures  |  | RiderPicturesLoad(3, 0) | RIDER_LINDA_0_SHAPES
36A3E0 36C090 4160   RIDER_LINDA_1_PICTURES         pictures  |  | RiderPicturesLoad(3, 1) | RIDER_LINDA_1_SHAPES
36C090 36DE80 45F0   RIDER_LINDA_2_PICTURES         pictures  |  | RiderPicturesLoad(3, 2) | RIDER_LINDA_2_SHAPES
36DE80 36F920 3E40   RIDER_LINDA_3_PICTURES         pictures  |  | RiderPicturesLoad(3, 3) | RIDER_LINDA_3_SHAPES
36F920 372800 5CB0   RIDER_TOMMY_0_PICTURES         pictures  |  | RiderPicturesLoad(4, 0) | RIDER_TOMMY_0_SHAPES
372800 3757D0 66D0   RIDER_TOMMY_1_PICTURES         pictures  |  | RiderPicturesLoad(4, 1) | RIDER_TOMMY_1_SHAPES
3757D0 378850 6850   RIDER_TOMMY_2_PICTURES         pictures  |  | RiderPicturesLoad(4, 2) | RIDER_TOMMY_2_SHAPES
378850 37B1E0 5160   RIDER_TOMMY_3_PICTURES         pictures  |  | RiderPicturesLoad(4, 3) | RIDER_TOMMY_3_SHAPES
37B1E0 37D270 4710   RIDER_WENDY_0_PICTURES         pictures  |  | RiderPicturesLoad(5, 0) | RIDER_WENDY_0_SHAPES
37D270 37F6D0 4F60   RIDER_WENDY_1_PICTURES         pictures  |  | RiderPicturesLoad(5, 1) | RIDER_WENDY_1_SHAPES
37F6D0 381CD0 5550   RIDER_WENDY_2_PICTURES         pictures  |  | RiderPicturesLoad(5, 2) | RIDER_WENDY_2_SHAPES
381CD0 383E00 4C40   RIDER_WENDY_3_PICTURES         pictures  |  | RiderPicturesLoad(5, 3) | RIDER_WENDY_3_SHAPES
383E00 3860C0 4EE0   RIDER_BLACK_0_PICTURES         pictures  |  | RiderPicturesLoad(6, 0) | RIDER_BLACK_0_SHAPES
3860C0 388430 5070   RIDER_BLACK_1_PICTURES         pictures  |  | RiderPicturesLoad(6, 1) | RIDER_BLACK_1_SHAPES
388430 38AC10 5670   RIDER_BLACK_2_PICTURES         pictures  |  | RiderPicturesLoad(6, 2) | RIDER_BLACK_2_SHAPES
38AC10 38CF10 4F60   RIDER_BLACK_3_PICTURES         pictures  |  | RiderPicturesLoad(6, 3) | RIDER_BLACK_3_SHAPES
38CF10 38EA50 4450   RIDER_PEN_0_PICTURES           pictures  |  | RiderPicturesLoad(7, 0) | RIDER_PEN_0_SHAPES
38EA50 390C10 5350   RIDER_PEN_1_PICTURES           pictures  |  | RiderPicturesLoad(7, 1) | RIDER_PEN_1_SHAPES
390C10 392790 4490   RIDER_PEN_2_PICTURES           pictures  |  | RiderPicturesLoad(7, 2) | RIDER_PEN_2_SHAPES
392790 3942D0 4420   RIDER_PEN_3_PICTURES           pictures  |  | RiderPicturesLoad(7, 3) | RIDER_PEN_3_SHAPES
3942D0 3967C0 4BE0   RIDER_DOG_0_PICTURES           pictures  |  | RiderPicturesLoad(8, 0) | RIDER_DOG_0_SHAPES
3967C0 398960 47C0   RIDER_DOG_1_PICTURES           pictures  |  | RiderPicturesLoad(8, 1) | RIDER_DOG_1_SHAPES
398960 39AC40 48A0   RIDER_DOG_2_PICTURES           pictures  |  | RiderPicturesLoad(8, 2) | RIDER_DOG_2_SHAPES
39AC40 39D100 4DD0   RIDER_DOG_3_PICTURES           pictures  |  | RiderPicturesLoad(8, 3) | RIDER_DOG_3_SHAPES
39D100 39E030 1D80   RIDER_DINOS_PICTURES           pictures  |  | RiderPicturesLoad(9, 0), RiderPicturesLoad(9, 1), RiderPicturesLoad(9, 2), RiderPicturesLoad(9, 3) | RIDER_DINOS_SHAPES
39E030 39E710 D50    RIDER_SNOW_PICTURES            pictures  |  | RiderPicturesLoad(10, 0), RiderPicturesLoad(10, 1), RiderPicturesLoad(10, 2), RiderPicturesLoad(10, 3) | RIDER_SNOW_SHAPES
39E710 3A0F70 5280   RIDER_ROBO_PICTURES            pictures  |  | RiderPicturesLoad(11, 0), RiderPicturesLoad(11, 1), RiderPicturesLoad(11, 2), RiderPicturesLoad(11, 3) | RIDER_ROBO_SHAPES
3A0F70 3A89C0 AAFA   RIDER_SLASH_MOTIONS            motions   |  | rider_motion_files[0], rider_motion_files[10] | 
3A89C0 3B0D30 B03C   RIDER_NANCY_MOTIONS            motions   |  | rider_motion_files[1] | 
3B0D30 3B8900 B078   RIDER_JAM_MOTIONS              motions   |  | rider_motion_files[2] | 
3B8900 3C0470 B4B6   RIDER_LINDA_MOTIONS            motions   |  | rider_motion_files[3] | 
3C0470 3C8BC0 C2D4   RIDER_TOMMY_MOTIONS            motions   |  | rider_motion_files[4] | 
3C8BC0 3D0C20 B79E   RIDER_WENDY_MOTIONS            motions   |  | rider_motion_files[5] | 
3D0C20 3D9A90 CA78   RIDER_BLACK_MOTIONS            motions   |  | rider_motion_files[6] | 
3D9A90 3E13F0 B678   RIDER_PEN_MOTIONS              motions   |  | rider_motion_files[7] | 
3E13F0 3E9B20 BE9A   RIDER_DOG_MOTIONS              motions   |  | rider_motion_files[8] | 
3E9B20 3EADF0 1DD0   RIDER_DINOS_MOTIONS            motions   |  | rider_motion_files[9] | 
3EADF0 3ECE40 3094   RIDER_ROBO_MOTIONS             motions   |  | rider_motion_files[11] | 
3ECE40 3F2980 A518   EFFECT_SPRITES                 sheet     | rider_shared_pictures_file | EffectPicturesLoad, system/model_files.c | 
3F2980 3F2AE0 1F8    RIDER_SLASH_SPRITES            sheet     |  | TaskFileLoad(0) | 
3F2AE0 3F2C40 1F8    RIDER_NANCY_SPRITES            sheet     |  | TaskFileLoad(1) | 
3F2C40 3F2DA0 1F8    RIDER_JAM_SPRITES              sheet     |  | TaskFileLoad(2) | 
3F2DA0 3F2F00 1F8    RIDER_LINDA_SPRITES            sheet     |  | TaskFileLoad(3) | 
3F2F00 3F3060 1F8    RIDER_TOMMY_SPRITES            sheet     |  | TaskFileLoad(4) | 
3F3060 3F31B0 1F8    RIDER_WENDY_SPRITES            sheet     |  | TaskFileLoad(5) | 
3F31B0 3F3320 1F8    RIDER_BLACK_SPRITES            sheet     |  | TaskFileLoad(6), TaskFileLoad(11) | 
3F3320 3F3450 1F8    RIDER_PEN_SPRITES              sheet     |  | TaskFileLoad(7) | 
3F3450 3F3580 1F8    RIDER_DOG_SPRITES              sheet     |  | TaskFileLoad(8) | 
3F3580 3F37C0 2A8    RIDER_DINOS_SPRITES            sheet     |  | TaskFileLoad(9) | 
3F37C0 3F3940 210    RIDER_SNOW_SPRITES             sheet     |  | TaskFileLoad(10) | 
3F3940 3F3D10 888    PLACE_LETTERS_LARGE            sheet     | places_large_file | race/prize_panels.c, race/rider_panels.c | 
3F3D10 3F3EF0 288    PLACE_LETTERS_SMALL            sheet     | places_small_file | race/rider_panels.c | 
3F3EF0 3F58E0 2608   ITEM_PICTURES_LARGE            sheet     | shots_and_items_large_file | race/clock_panels.c, race/rider_panels.c, weapon/dropped_items.c, weapon/lying_items.c | 
3F58E0 3F6420 B08    ITEM_PICTURES_SMALL            sheet     | shots_and_items_small_file | race/rider_panels.c | 
3F6420 3F65C0 168    LAP_SIGN_LARGE                 sheet     | lap_sign_large_file | race/rider_panels.c | 
3F65C0 3F6670 98     LAP_SIGN_SMALL                 sheet     | lap_sign_small_file | race/rider_panels.c | 
3F6670 3F6950 388    COIN_PICTURE                   sheet     | coin_file | course/placed_coins.c, menu/board_shop.c, menu/board_shop_scene.c, and 4 more | 
3F6950 3F6BB0 508    NUMBER_LETTERS                 sheet     | number_letters_file | draw/letter_sheets.c, menu/board_shop.c, menu/board_shop_scene.c, and 9 more | 
3F6BB0 3F6D90 320    BOARD_0_PICTURES               pictures  |  | BoardPicturesLoad(0) | BOARD_0_SHAPES
3F6D90 3F6F90 300    BOARD_1_PICTURES               pictures  |  | BoardPicturesLoad(1) | BOARD_1_SHAPES
3F6F90 3F71B0 300    BOARD_2_PICTURES               pictures  |  | BoardPicturesLoad(2) | BOARD_2_SHAPES
3F71B0 3F73B0 360    BOARD_3_PICTURES               pictures  |  | BoardPicturesLoad(3) | BOARD_3_SHAPES
3F73B0 3F75B0 360    BOARD_4_PICTURES               pictures  |  | BoardPicturesLoad(4) | BOARD_4_SHAPES
3F75B0 3F77B0 360    BOARD_5_PICTURES               pictures  |  | BoardPicturesLoad(5) | BOARD_5_SHAPES
3F77B0 3F7980 2E0    BOARD_6_PICTURES               pictures  |  | BoardPicturesLoad(6) | BOARD_6_SHAPES
3F7980 3F7B50 2E0    BOARD_7_PICTURES               pictures  |  | BoardPicturesLoad(7) | BOARD_7_SHAPES
3F7B50 3F7D20 2E0    BOARD_8_PICTURES               pictures  |  | BoardPicturesLoad(8) | BOARD_8_SHAPES
3F7D20 3F80C0 C00    BOARD_9_PICTURES               pictures  |  | BoardPicturesLoad(9) | BOARD_9_SHAPES
3F80C0 3F86A0 A00    BOARD_10_PICTURES              pictures  |  | BoardPicturesLoad(10) | BOARD_10_SHAPES
3F86A0 3F8B90 A90    BOARD_11_PICTURES              pictures  |  | BoardPicturesLoad(11) | BOARD_11_SHAPES
3F8B90 3F9110 9C0    BOARD_12_PICTURES              pictures  |  | BoardPicturesLoad(12) | BOARD_12_SHAPES
3F9110 3F9710 A20    BOARD_13_PICTURES              pictures  |  | BoardPicturesLoad(13) | BOARD_13_SHAPES
3F9710 3F9B90 A20    BOARD_14_PICTURES              pictures  |  | BoardPicturesLoad(14) | BOARD_14_SHAPES
3F9B90 3FA1A0 D60    BOARD_15_PICTURES              pictures  |  | BoardPicturesLoad(15) | BOARD_15_SHAPES
3FA1A0 3FA830 B00    BOARD_16_PICTURES              pictures  |  | BoardPicturesLoad(16) | BOARD_16_SHAPES
3FA830 3FAE90 BA0    BOARD_17_PICTURES              pictures  |  | BoardPicturesLoad(17) | BOARD_17_SHAPES
3FAE90 3FB1F0 820    PAINT_0                        paint     |  | BoardPaintLoad(0) | BOARD_0_SHAPES to 8
3FB1F0 3FB470 820    PAINT_1                        paint     |  | BoardPaintLoad(1) | BOARD_0_SHAPES to 8
3FB470 3FB8D0 820    PAINT_2                        paint     |  | BoardPaintLoad(2) | BOARD_0_SHAPES to 8
3FB8D0 3FBCF0 820    PAINT_3                        paint     |  | BoardPaintLoad(3) | BOARD_0_SHAPES to 8
3FBCF0 3FC200 820    PAINT_4                        paint     |  | BoardPaintLoad(4) | BOARD_0_SHAPES to 8
3FC200 3FC540 820    PAINT_5                        paint     |  | BoardPaintLoad(5) | BOARD_0_SHAPES to 8
3FC540 3FCB80 820    PAINT_6                        paint     |  | BoardPaintLoad(6) | BOARD_0_SHAPES to 8
3FCB80 3FD0B0 820    PAINT_7                        paint     |  | BoardPaintLoad(7) | BOARD_0_SHAPES to 8
3FD0B0 3FD4F0 820    PAINT_8                        paint     |  | BoardPaintLoad(8) | BOARD_0_SHAPES to 8
3FD4F0 3FD770 820    PAINT_9                        paint     |  | BoardPaintLoad(9) | BOARD_0_SHAPES to 8
3FD770 3FDBB0 820    PAINT_10                       paint     |  | BoardPaintLoad(10) | BOARD_0_SHAPES to 8
3FDBB0 3FE0C0 820    PAINT_11                       paint     |  | BoardPaintLoad(11) | BOARD_0_SHAPES to 8
3FE0C0 3FE3A0 820    PAINT_12                       paint     |  | BoardPaintLoad(12) | BOARD_0_SHAPES to 8
3FE3A0 3FE880 820    PAINT_13                       paint     |  | BoardPaintLoad(13) | BOARD_0_SHAPES to 8
3FE880 3FECA0 820    PAINT_14                       paint     |  | BoardPaintLoad(14) | BOARD_0_SHAPES to 8
3FECA0 3FF010 820    PAINT_15                       paint     |  | BoardPaintLoad(15) | BOARD_0_SHAPES to 8
3FF010 3FF910 16E0   RACE_CORNERS                   corners   | race_corners_file | race/race_scene.c | 
3FF910 3FFC00 200    COURSE_0_COINS                 places    |  | the coins of course 0 | 
3FFC00 3FFD30 C0     COURSE_0_ITEM_BOXES            places    |  | the item boxes of course 0 | 
3FFD30 400240 370    COURSE_1_COINS                 places    |  | the coins of course 1 | 
400240 4003D0 F0     COURSE_1_ITEM_BOXES            places    |  | the item boxes of course 1 | 
4003D0 4008F0 370    COURSE_2_COINS                 places    |  | the coins of course 2 | 
4008F0 400A80 F0     COURSE_2_ITEM_BOXES            places    |  | the item boxes of course 2 | 
400A80 400F90 370    COURSE_3_COINS                 places    |  | the coins of course 3 | 
400F90 401120 F0     COURSE_3_ITEM_BOXES            places    |  | the item boxes of course 3 | 
401120 4015B0 310    COURSE_4_COINS                 places    |  | the coins of course 4 | 
4015B0 401770 110    COURSE_4_ITEM_BOXES            places    |  | the item boxes of course 4 | 
401770 401CC0 3A0    COURSE_5_COINS                 places    |  | the coins of course 5 | 
401CC0 401E60 100    COURSE_5_ITEM_BOXES            places    |  | the item boxes of course 5 | 
401E60 4023D0 3A0    COURSE_6_COINS                 places    |  | the coins of course 6 | 
4023D0 402570 100    COURSE_6_ITEM_BOXES            places    |  | the item boxes of course 6 | 
402570 402AA0 380    COURSE_7_COINS                 places    |  | the coins of course 7 | 
402AA0 402CB0 140    COURSE_7_ITEM_BOXES            places    |  | the item boxes of course 7 | 
402CB0 403240 3D0    COURSE_8_COINS                 places    |  | the coins of course 8 | 
403240 403440 130    COURSE_8_ITEM_BOXES            places    |  | the item boxes of course 8 | 
403440 403980 390    COURSE_9_COINS                 places    |  | the coins of course 9 | 
403980 403B60 120    COURSE_9_ITEM_BOXES            places    |  | the item boxes of course 9 | 
403B60 404110 3E0    COURSE_10_COINS                places    |  | the coins of course 10 | 
404110 404310 130    COURSE_10_ITEM_BOXES           places    |  | the item boxes of course 10 | 
404310 4048D0 3E0    COURSE_11_COINS                places    |  | the coins of course 11 | 
4048D0 404B30 170    COURSE_11_ITEM_BOXES           places    |  | the item boxes of course 11 | 
404B30 404FF0 340    COURSE_12_COINS                places    |  | the coins of course 12 | 
404FF0 4051B0 110    COURSE_12_ITEM_BOXES           places    |  | the item boxes of course 12 | 
4051B0 405670 340    COURSE_13_COINS                places    |  | the coins of course 13 | 
405670 4057E0 E0     COURSE_13_ITEM_BOXES           places    |  | the item boxes of course 13 | 
4057E0 405AB0 200    COURSE_14_COINS                places    |  | the coins of course 14 | 
405AB0 405BE0 C0     COURSE_14_ITEM_BOXES           places    |  | the item boxes of course 14 | 
405BE0 405F60 280    COURSE_15_COINS                places    |  | the coins of course 15 | 
405F60 4060A0 E0     COURSE_15_ITEM_BOXES           places    |  | the item boxes of course 15 | 
4060A0 4062B0 160    TARGET_BOARDS                  places    | target_board_places_rom | course/target_boards.c | 
4062B0 406480 130    LYING_ITEMS_0                  places    |  | lying_item_files[0] | 
406480 4068B0 2A0    LYING_ITEMS_1                  places    |  | lying_item_files[1] | 
4068B0 406BD0 200    LYING_ITEMS_2                  places    |  | lying_item_files[2] | 
406BD0 406F00 200    LYING_ITEMS_3                  places    |  | lying_item_files[3] | 
406F00 407160 3D0    COURSE_0_WAYS                  ways      |  | CourseRiderFileLoad(0) | 
407160 407490 5D0    COURSE_1_WAYS                  ways      |  | CourseRiderFileLoad(1) | 
407490 407860 6E0    COURSE_2_WAYS                  ways      |  | CourseRiderFileLoad(2) | 
407860 407C10 6E0    COURSE_3_WAYS                  ways      |  | CourseRiderFileLoad(3) | 
407C10 407FD0 790    COURSE_4_WAYS                  ways      |  | CourseRiderFileLoad(4) | 
407FD0 408440 8A0    COURSE_5_WAYS                  ways      |  | CourseRiderFileLoad(5) | 
408440 408830 6B0    COURSE_6_WAYS                  ways      |  | CourseRiderFileLoad(6) | 
408830 408C00 6B0    COURSE_7_WAYS                  ways      |  | CourseRiderFileLoad(7) | 
408C00 409010 7C0    COURSE_8_WAYS                  ways      |  | CourseRiderFileLoad(8) | 
409010 4093D0 700    COURSE_9_WAYS                  ways      |  | CourseRiderFileLoad(9) | 
4093D0 409770 710    COURSE_10_WAYS                 ways      |  | CourseRiderFileLoad(10) | 
409770 409B20 710    COURSE_11_WAYS                 ways      |  | CourseRiderFileLoad(11) | 
409B20 409E10 5C0    COURSE_12_WAYS                 ways      |  | CourseRiderFileLoad(12) | 
409E10 40A140 5C0    COURSE_13_WAYS                 ways      |  | CourseRiderFileLoad(13) | 
40A140 40A370 2E0    COURSE_14_WAYS                 ways      |  | CourseRiderFileLoad(14) | 
40A370 40A450 100    COURSE_15_WAYS                 ways      |  | CourseRiderFileLoad(15) | 
40A450 40A590 250    COURSE_1_WAYS_ALONE            ways      | course_rider_pictures_1 | system/model_files.c | 
40A590 40A760 260    COURSE_2_WAYS_ALONE            ways      | course_rider_pictures_2 | system/model_files.c | 
40A760 40A930 270    COURSE_3_WAYS_ALONE            ways      | course_rider_pictures_3 | system/model_files.c | 
40A930 40AC00 E10    REPLAY_0_INPUTS                inputs    |  | RiderExtraFileLoad(0) | 
40AC00 40AF90 E10    REPLAY_1_INPUTS                inputs    |  | RiderExtraFileLoad(1) | 
40AF90 40B220 E10    REPLAY_2_INPUTS                inputs    |  | RiderExtraFileLoad(2) | 
40B220 40B4D0 E10    REPLAY_3_INPUTS                inputs    |  | RiderExtraFileLoad(3) | 
40B4D0 40B730 E10    REPLAY_4_INPUTS                inputs    |  | RiderExtraFileLoad(4) | 
40B730 40BA40 E10    REPLAY_5_INPUTS                inputs    |  | RiderExtraFileLoad(5) | 
40BA40 40BCF0 E10    REPLAY_6_INPUTS                inputs    |  | RiderExtraFileLoad(6) | 
40BCF0 40C690 3390   REPLAY_7_INPUTS                inputs    |  | RiderExtraFileLoad(7) | 
40C690 40CF20 3390   REPLAY_8_INPUTS                inputs    |  | RiderExtraFileLoad(8) | 
40CF20 40D7C0 3390   REPLAY_9_INPUTS                inputs    |  | RiderExtraFileLoad(9) | 
40D7C0 40E1C0 3390   REPLAY_10_INPUTS               inputs    |  | RiderExtraFileLoad(10) | 
40E1C0 40E870 1130   LESSON_MESSAGES                messages  | lesson_messages_file | race/lesson_windows.c | 
40E870 414CF0 B8E0   INTRO_CUTS                     snapshots | intro_snapshots_rom | race/race_scene.c | 
414CF0 418520 7B50   TITLE_BACKDROP                 tiles     | title_backdrop_file | menu/title_menu.c | 
418520 419440 2238   TITLE_LETTERS                  sheet     | title_letters_file | menu/title_menu.c, menu/title_scenery.c | 
419440 4196E0 -      TOWN_PATHS                     paths     | D_00419440 | menu/town_scene.c | 
4196E0 419C60 BB8    OPTIONS_SHEET                  sheet     | options_sheet_file | menu/options.c, menu/options_panel.c | 
419C60 41A1D0 1548   SHOP_FRAMES                    sheet     | shop_frames_sheet | menu/board_shop.c, menu/board_shop_scene.c | 
41A1D0 41AD80 1B48   WINDOW_MARKS                   sheet     | window_marks_sheet | menu/board_shop_scene.c, menu/character_marks.c, menu/course_signs.c, and 5 more | 
41AD80 422C60 13FF0  CHARACTER_CHOICE_BACKDROP      tiles     | character_marks_file | menu/character_marks.c, menu/rider_choice.c | 
422C60 4237C0 -      CHARACTER_MARKS_PICTURES       pictures  | choice_arrows_file | menu/character_marks.c | CHARACTER_MARKS_SHAPES
4237C0 426EF0 8A08   SHOP_LETTERS                   sheet     | shop_letters_sheet | menu/board_shop.c, menu/board_shop_scene.c, menu/course_laps.c, menu/options_panel.c, menu/rider_select.c | 
426EF0 42F1D0 EEE8   PLAYER_COUNT_PICTURES          sheet     | player_count_pictures_file | menu/player_count.c, menu/player_count_scene.c | 
42F1D0 43A000 14410  BOARD_SHOP_BACKDROP            tiles     | board_shop_picture | menu/board_shop_room.c, menu/board_shop_scene.c | 
43A000 43F050 B198   COURSE_PICTURES                sheet     | course_picture_file | menu/course_picture.c, menu/course_select.c, menu/course_signs.c | 
43F050 4488E0 14010  COURSE_SELECT_BACKDROP         tiles     | course_picture_next_file | menu/course_select.c, menu/course_signs.c | 
4488E0 4547D0 14410  PAINT_SHOP_BACKDROP            tiles     | paint_shop_picture | menu/board_shop.c, menu/paint_shop_room.c | 
4547D0 458E30 9488   DESIGN_PICTURES                sheet     | designs_sheet | menu/board_shop.c, menu/save_slots.c, menu/slot_panels.c | 
458E30 459310 AE0    CHOICE_BACKGROUND              tiles     | choice_background_file | menu/course_intro_text.c, menu/course_select.c, menu/rider_select.c | 
459310 459E00 2278   COURSE_MARKS                   sheet     | course_marks_file | menu/course_signs.c, menu/save_slots.c, menu/slot_panels.c, menu/slot_rows.c | 
459E00 45A890 22E8   SMALL_LETTERS                  sheet     | small_letter_sheet | draw/letter_sheets.c | 
45A890 45B130 3108   TOWN_LETTERS                   sheet     | town_letters_file | menu/door_signs.c, menu/town_scene.c | 
45B130 45D620 356E   ACTOR_SLASHS_MOTIONS           motions   |  | actor kind 50 | 
45D620 45F6D0 32A4   ACTOR_NANCYS_MOTIONS           motions   |  | actor kind 51 | 
45F6D0 462B50 477C   ACTOR_JAMS_MOTIONS             motions   |  | actor kind 52 | 
462B50 464DD0 3BEC   ACTOR_LINDAS_MOTIONS           motions   |  | actor kind 53 | 
464DD0 4666C0 341E   ACTOR_TOMMYS_MOTIONS           motions   |  | actor kind 54 | 
4666C0 46A0E0 4E52   ACTOR_WENDYS_MOTIONS           motions   |  | actor kind 55 | 
46A0E0 46D570 58A4   ACTOR_BLACKS_MOTIONS           motions   |  | actor kind 56 | 
46D570 46F0C0 35BC   ACTOR_PENS_MOTIONS             motions   |  | actor kind 57 | 
46F0C0 476EB0 D8F2   ACTOR_DOGS_MOTIONS             motions   |  | actor kind 58 | 
476EB0 47B2D0 8274   ACTOR_SLASHN_MOTIONS           motions   |  | actor kind 80 | 
47B2D0 47EFC0 6CA4   ACTOR_NANCYN_MOTIONS           motions   |  | actor kind 81 | 
47EFC0 482E40 6A3C   ACTOR_JAMN_MOTIONS             motions   |  | actor kind 82 | 
482E40 4875E0 7D5A   ACTOR_LINDAN_MOTIONS           motions   |  | actor kind 83 | 
4875E0 48E8F0 D8B6   ACTOR_TOMMYN_MOTIONS           motions   |  | actor kind 84 | 
48E8F0 4937A0 800E   ACTOR_WENDYN_MOTIONS           motions   |  | actor kind 85 | 
4937A0 498680 8F0C   ACTOR_BLACKN_MOTIONS           motions   |  | actor kind 86 | 
498680 4998E0 252E   ACTOR_PENN_MOTIONS             motions   |  | actor kind 87 | 
4998E0 49B420 3668   ACTOR_DOGN_MOTIONS             motions   |  | actor kind 88 | 
49B420 49B500 240    TWIN_FLASH_CORNERS             corners   | twin_flash_corners_file | draw/twin_flash.c | 
49B500 49BA20 C00    BOX_BURST_CORNERS              corners   | box_burst_corners_file | menu/box_burst.c | 
49BA20 49BC40 2B0    SONG_WORDS_TIMES               times     | song_words_file | menu/credits.c | 
49BC40 49C200 D80    MESSAGES_0                     messages  |  | message_files[0] | 
49C200 49C430 660    MESSAGES_1                     messages  |  | message_files[1] | 
49C430 49C5B0 2A0    MESSAGES_2                     messages  |  | message_files[2] | 
49C5B0 49CCA0 CB0    MESSAGES_3                     messages  |  | message_files[3] | 
49CCA0 49D710 1940   MESSAGES_4                     messages  |  | message_files[4] | 
49D710 49D8F0 4A0    ACTOR_LIFT_TABLE_3_PICTURES    pictures  |  | actor kind 95 | ACTOR_LIFT_TABLE_3_SHAPES
49D8F0 49E2E0 1240   ACTOR_LIFT_TABLE_2_PICTURES    pictures  |  | actor kind 94 | ACTOR_LIFT_TABLE_2_SHAPES
49E2E0 49F0D0 1680   PLACE_LINDA_ROOM_B_PICTURES    pictures  |  | place kind 5 | PLACE_LINDA_ROOM_B_SHAPES
49F0D0 49F270 4A0    ACTOR_LIFT_TABLE_1_PICTURES    pictures  |  | actor kind 91 | ACTOR_LIFT_TABLE_1_SHAPES
49F270 49FA20 BC0    ACTOR_LIFT_TABLE_0_PICTURES    pictures  |  | actor kind 90 | ACTOR_LIFT_TABLE_0_SHAPES
49FA20 4A0670 14A0   PLACE_LINDA_ROOM_P_PICTURES    pictures  |  | place kind 4 | PLACE_LINDA_ROOM_P_SHAPES
4A0670 4A0E80 F50    ACTOR_DOOR_PICTURES            pictures  |  | actor kind 89 | ACTOR_DOOR_SHAPES
4A0E80 4A1160 7E0    ACTOR_BOMB_2_PICTURES          pictures  |  | actor kind 79, held kind 16 | ACTOR_BOMB_2_SHAPES
4A1160 4A2980 24B0   PLACE_HAUNTED_PICTURES         pictures  |  | place kind 11 | PLACE_HAUNTED_SHAPES
4A2980 4A2BC0 790    HELD_15_PICTURES               pictures  |  | held kind 15 | HELD_15_SHAPES
4A2BC0 4A3E80 4070   ACTOR_ROBOT_PICTURES           pictures  |  | actor kind 69, actor kind 112 | ACTOR_ROBOT_SHAPES
4A3E80 4A4260 620    ACTOR_BURGER_PICTURES          pictures  |  | actor kind 68, held kind 5 | ACTOR_BURGER_SHAPES
4A4260 4A51C0 1A80   ACTOR_HELICOPTER_PICTURES      pictures  |  | actor kind 67 | ACTOR_HELICOPTER_SHAPES
4A51C0 4A5460 5E0    ACTOR_RABBIT_PICTURES          pictures  |  | actor kind 64, actor kind 113 | ACTOR_RABBIT_SHAPES
4A5460 4A5650 370    ACTOR_PRESENT_0_PICTURES       pictures  |  | actor kind 62 | ACTOR_PRESENT_0_SHAPES
4A5650 4A5840 370    ACTOR_PRESENT_1_PICTURES       pictures  |  | actor kind 63 | ACTOR_PRESENT_1_SHAPES
4A5840 4A5A30 370    HELD_1_PICTURES                pictures  |  | held kind 1 | HELD_1_SHAPES
4A5A30 4A5C20 370    HELD_2_PICTURES                pictures  |  | held kind 2 | HELD_2_SHAPES
4A5C20 4A5E10 320    ACTOR_DISH_PICTURES            pictures  |  | actor kind 59, held kind 13 | ACTOR_DISH_SHAPES
4A5E10 4A6360 930    ACTOR_PARCEL_PICTURES          pictures  |  | actor kind 49 | ACTOR_PARCEL_SHAPES
4A6360 4A6920 C20    ACTOR_TABLE_PICTURES           pictures  |  | actor kind 48 | ACTOR_TABLE_SHAPES
4A6920 4A6B60 620    ACTOR_RADIO_PICTURES           pictures  |  | actor kind 47 | ACTOR_RADIO_SHAPES
4A6B60 4A7070 A90    ACTOR_POT_PICTURES             pictures  |  | actor kind 14, held kind 12 | ACTOR_POT_SHAPES
4A7070 4A73F0 A90    ACTOR_CUP_PICTURES             pictures  |  | actor kind 13, held kind 11 | ACTOR_CUP_SHAPES
4A73F0 4A7600 560    ACTOR_CHAIR_PICTURES           pictures  |  | actor kind 12 | ACTOR_CHAIR_SHAPES
4A7600 4A79C0 -      UNUSED_0_PICTURES              unused    |  | nobody | 
4A79C0 4A8180 EB0    ACTOR_SNOWMAN_3_PICTURES       pictures  |  | actor kind 60 | ACTOR_SNOWMAN_3_SHAPES
4A8180 4A8650 B20    ACTOR_SNOWMAN_2_PICTURES       pictures  |  | actor kind 15 | ACTOR_SNOWMAN_2_SHAPES
4A8650 4B04A0 E180   PLACE_TOWN_PICTURES            pictures  |  | place kind 0, place kind 1, place kind 7 | PLACE_TOWN_SHAPES
4B04A0 4B73C0 -      UNUSED_1_PICTURES              unused    |  | nobody | 
4B73C0 4B8D10 21D0   PLACE_JUNGLE_PICTURES          pictures  |  | place kind 8 | PLACE_JUNGLE_SHAPES
4B8D10 4BAF60 2EC0   PLACE_JUNGLE_2_PICTURES        pictures  |  | place kind 12 | PLACE_JUNGLE_2_SHAPES
4BAF60 4BCFB0 36D0   PLACE_SPACE_PICTURES           pictures  |  | place kind 9 | PLACE_SPACE_SHAPES
4BCFB0 4BF950 3FE0   PLACE_YAMA_PICTURES            pictures  |  | place kind 2 | PLACE_YAMA_SHAPES
4BF950 4C20A0 3B30   PLACE_YAMA_NIGHT_PICTURES      pictures  |  | place kind 3 | PLACE_YAMA_NIGHT_SHAPES
4C20A0 4C3660 25A0   ACTOR_UFO_PICTURES             pictures  |  | actor kind 19, actor kind 115 | ACTOR_UFO_SHAPES
4C3660 4C3A60 838    ACTOR_UFO_SHEET                sheet     |  | actor kind 19, actor kind 115 | 
4C3A60 4C5840 4120   PLACE_WENDY_HOUSE_PICTURES     pictures  |  | place kind 6 | PLACE_WENDY_HOUSE_SHAPES
4C5840 4C9310 5AD0   PLACE_ISLAND_PICTURES          pictures  |  | place kind 10 | PLACE_ISLAND_SHAPES
4C9310 4C9E70 1280   ACTOR_BUS_PICTURES             pictures  |  | actor kind 18 | ACTOR_BUS_SHAPES
4C9E70 4CA440 A10    ROCKET_FAN_PICTURES            pictures  | rocket_fan_pictures_file | menu/rocket_fan.c | ROCKET_FAN_SHAPES
4CA440 4CAD30 E90    GROWING_MARK_PICTURES          pictures  | growing_mark_pictures_file | rider/growing_mark.c | GROWING_MARK_SHAPES
4CAD30 4CB1E0 620    ACTOR_NEWSPAPER_PICTURES       pictures  |  | actor kind 39, held kind 6 | ACTOR_NEWSPAPER_SHAPES
4CB1E0 4CB700 7A0    ACTOR_POST_PICTURES            pictures  |  | actor kind 38 | ACTOR_POST_SHAPES
4CB700 4CBCF0 8E0    ACTOR_POSTER_PICTURES          pictures  |  | actor kind 37 | ACTOR_POSTER_SHAPES
4CBCF0 4CCA00 1620   ACTOR_CAKE_PICTURES            pictures  |  | actor kind 36 | ACTOR_CAKE_SHAPES
4CCA00 4CCE20 770    ACTOR_CRAB_PICTURES            pictures  |  | actor kind 33, actor kind 116, held kind 8 | ACTOR_CRAB_SHAPES
4CCE20 4CD980 F80    ACTOR_CAKE_EATEN_PICTURES      pictures  |  | actor kind 35 | ACTOR_CAKE_EATEN_SHAPES
4CD980 4CDCB0 710    ACTOR_ITEM_BOX_L_PICTURES      pictures  |  | actor kind 32, held kind 14 | ACTOR_ITEM_BOX_L_SHAPES
4CDCB0 4CE2A0 D10    ACTOR_ITEM_BOX_O_PICTURES      pictures  |  | actor kind 29 | ACTOR_ITEM_BOX_O_SHAPES
4CE2A0 4CE500 4A0    ACTOR_KEY_O_PICTURES           pictures  |  | actor kind 30 | ACTOR_KEY_O_SHAPES
4CE500 4CE760 4A0    ACTOR_KEY_L_PICTURES           pictures  |  | actor kind 31 | ACTOR_KEY_L_SHAPES
4CE760 4CEFF0 1080   ACTOR_MOUSE_PICTURES           pictures  |  | actor kind 34 | ACTOR_MOUSE_SHAPES
4CEFF0 4D0470 3DE0   FACES_SLASH_0_PICTURES         pictures  |  | FaceSet 0 of SLASH | FACES_SLASH_0_SHAPES
4D0470 4D1870 3AD0   FACES_SLASH_1_PICTURES         pictures  |  | FaceSet 1 of SLASH | FACES_SLASH_1_SHAPES
4D1870 4D2FD0 4D90   FACES_SLASH_2_PICTURES         pictures  |  | FaceSet 2 of SLASH | FACES_SLASH_2_SHAPES
4D2FD0 4D45C0 3F60   FACES_SLASH_3_PICTURES         pictures  |  | FaceSet 3 of SLASH | FACES_SLASH_3_SHAPES
4D45C0 4D5270 2F20   FACES_NANCY_0_PICTURES         pictures  |  | FaceSet 0 of NANCY | FACES_NANCY_0_SHAPES
4D5270 4D5D60 27F0   FACES_NANCY_1_PICTURES         pictures  |  | FaceSet 1 of NANCY | FACES_NANCY_1_SHAPES
4D5D60 4D6880 2890   FACES_NANCY_2_PICTURES         pictures  |  | FaceSet 2 of NANCY | FACES_NANCY_2_SHAPES
4D6880 4D7470 2C00   FACES_NANCY_3_PICTURES         pictures  |  | FaceSet 3 of NANCY | FACES_NANCY_3_SHAPES
4D7470 4D84B0 2B00   FACES_JAM_0_PICTURES           pictures  |  | FaceSet 0 of JAM | FACES_JAM_0_SHAPES
4D84B0 4D9560 2FE0   FACES_JAM_1_PICTURES           pictures  |  | FaceSet 1 of JAM | FACES_JAM_1_SHAPES
4D9560 4DA6E0 2B80   FACES_JAM_2_PICTURES           pictures  |  | FaceSet 2 of JAM | FACES_JAM_2_SHAPES
4DA6E0 4DBC80 4050   FACES_JAM_3_PICTURES           pictures  |  | FaceSet 3 of JAM | FACES_JAM_3_SHAPES
4DBC80 4DC7A0 27F0   FACES_LINDA_0_PICTURES         pictures  |  | FaceSet 0 of LINDA | FACES_LINDA_0_SHAPES
4DC7A0 4DD2C0 27F0   FACES_LINDA_1_PICTURES         pictures  |  | FaceSet 1 of LINDA | FACES_LINDA_1_SHAPES
4DD2C0 4DDD90 2750   FACES_LINDA_2_PICTURES         pictures  |  | FaceSet 2 of LINDA | FACES_LINDA_2_SHAPES
4DDD90 4DE820 25C0   FACES_LINDA_3_PICTURES         pictures  |  | FaceSet 3 of LINDA | FACES_LINDA_3_SHAPES
4DE820 4DFAC0 4D00   FACES_TOMMY_0_PICTURES         pictures  |  | FaceSet 0 of TOMMY | FACES_TOMMY_0_SHAPES
4DFAC0 4E0ED0 5020   FACES_TOMMY_1_PICTURES         pictures  |  | FaceSet 1 of TOMMY | FACES_TOMMY_1_SHAPES
4E0ED0 4E21A0 4E40   FACES_TOMMY_2_PICTURES         pictures  |  | FaceSet 2 of TOMMY | FACES_TOMMY_2_SHAPES
4E21A0 4E33D0 48D0   FACES_TOMMY_3_PICTURES         pictures  |  | FaceSet 3 of TOMMY | FACES_TOMMY_3_SHAPES
4E33D0 4E40A0 27A0   FACES_WENDY_0_PICTURES         pictures  |  | FaceSet 0 of WENDY | FACES_WENDY_0_SHAPES
4E40A0 4E4AA0 1AC0   FACES_WENDY_1_PICTURES         pictures  |  | FaceSet 1 of WENDY | FACES_WENDY_1_SHAPES
4E4AA0 4E54E0 1AE0   FACES_WENDY_2_PICTURES         pictures  |  | FaceSet 2 of WENDY | FACES_WENDY_2_SHAPES
4E54E0 4E5FC0 1D00   FACES_WENDY_3_PICTURES         pictures  |  | FaceSet 3 of WENDY | FACES_WENDY_3_SHAPES
4E5FC0 4E7640 3DE0   FACES_BLACK_PICTURES           pictures  |  | FaceSet 0 of BLACK, FaceSet 1 of BLACK, FaceSet 2 of BLACK, FaceSet 3 of BLACK | FACES_BLACK_SHAPES
4E7640 4E7AA0 980    FACES_PEN_PICTURES             pictures  |  | FaceSet 0 of PEN, FaceSet 1 of PEN, FaceSet 2 of PEN, FaceSet 3 of PEN | FACES_PEN_SHAPES
4E7AA0 4ED9C0 9F02   ACTOR_SLASH_MOTIONS            motions   |  | actor kind 0 | 
4ED9C0 4F45E0 C3F2   ACTOR_SLASH2_MOTIONS           motions   |  | actor kind 20 | 
4F45E0 4FDE20 F51A   ACTOR_SLASH3_MOTIONS           motions   |  | actor kind 40 | 
4FDE20 504740 AFF4   ACTOR_SLASH4_MOTIONS           motions   |  | actor kind 65 | 
504740 50BFD0 C5C0   ACTOR_SLASH5_MOTIONS           motions   |  | actor kind 66 | 
50BFD0 510AD0 737A   ACTOR_SLASHO_MOTIONS           motions   |  | actor kind 70 | 
510AD0 518BA0 DE48   ACTOR_NANCY_MOTIONS            motions   |  | actor kind 1 | 
518BA0 51BCF0 6032   ACTOR_NANCY2_MOTIONS           motions   |  | actor kind 21 | 
51BCF0 5242F0 E65E   ACTOR_NANCY3_MOTIONS           motions   |  | actor kind 41 | 
5242F0 527EE0 6CEE   ACTOR_NANCYO_MOTIONS           motions   |  | actor kind 71 | 
527EE0 52FC30 C848   ACTOR_JAM_MOTIONS              motions   |  | actor kind 2 | 
52FC30 535E80 B2DA   ACTOR_JAM2_MOTIONS             motions   |  | actor kind 22 | 
535E80 53E160 DB44   ACTOR_JAM3_MOTIONS             motions   |  | actor kind 42 | 
53E160 542AF0 66FC   ACTOR_JAMO_MOTIONS             motions   |  | actor kind 72 | 
542AF0 54B280 E6AE   ACTOR_LINDA_MOTIONS            motions   |  | actor kind 3 | 
54B280 550BC0 9814   ACTOR_LINDA2_MOTIONS           motions   |  | actor kind 23 | 
550BC0 5596D0 DAD4   ACTOR_LINDA3_MOTIONS           motions   |  | actor kind 43 | 
5596D0 55E550 8938   ACTOR_LINDAO_MOTIONS           motions   |  | actor kind 73 | 
55E550 564920 B6D0   ACTOR_TOMMY_MOTIONS            motions   |  | actor kind 4 | 
564920 568A70 8094   ACTOR_TOMMY2_MOTIONS           motions   |  | actor kind 24, actor kind 28 | 
568A70 573660 127A2  ACTOR_TOMMY3_MOTIONS           motions   |  | actor kind 44 | 
573660 576600 5498   ACTOR_TOMMYO_MOTIONS           motions   |  | actor kind 74 | 
576600 580AD0 FE66   ACTOR_WENDY_MOTIONS            motions   |  | actor kind 5, actor kind 7, actor kind 77 | 
580AD0 584650 6C2A   ACTOR_WENDY2_MOTIONS           motions   |  | actor kind 25 | 
584650 590790 12DD2  ACTOR_WENDY3_MOTIONS           motions   |  | actor kind 45 | 
590790 5944E0 5E66   ACTOR_WENDYO_MOTIONS           motions   |  | actor kind 75 | 
5944E0 59C0A0 C8A4   ACTOR_BLACK_MOTIONS            motions   |  | actor kind 6 | 
59C0A0 59EF90 5A70   ACTOR_BLACK2_MOTIONS           motions   |  | actor kind 26 | 
59EF90 5A9D70 11794  ACTOR_BLACK3_MOTIONS           motions   |  | actor kind 46 | 
5A9D70 5AD1C0 53D6   ACTOR_BLACKO_MOTIONS           motions   |  | actor kind 76 | 
5AD1C0 5AD910 -      UNUSED_MOTIONS                 unused    |  | nobody | 
5AD910 5B0030 40A2   ACTOR_PEN2_MOTIONS             motions   |  | actor kind 27 | 
5B0030 5B05A0 B54    ACTOR_DOGO_MOTIONS             motions   |  | actor kind 78 | 
5B05A0 5B4130 5788   ACTOR_DINOS_MOTIONS            motions   |  | actor kind 9 | 
5B4130 5B4B50 1FE0   ACTOR_NEZU_MOTIONS             motions   |  | actor kind 34 | 
5B4B50 5B5590 1CDA   ACTOR_SNOW2_MOTIONS            motions   |  | actor kind 15, actor kind 60, actor kind 61 | 
5B5590 5B7D30 3CDA   ACTOR_ROBO_MOTIONS             motions   |  | actor kind 11 | 
5B7D30 5B9AC0 3F40   ACTOR_MROBO_MOTIONS            motions   |  | actor kind 69 | 
5B9AC0 5BD9F0 8070   ACTOR_DOG_MOTIONS              motions   |  | actor kind 8 | 
5BD9F0 5BDB20 108    ACTOR_KEY_O_MOTIONS            motions   |  | actor kind 30, actor kind 31 | 
5BDB20 5C4040 7E3A   ACTOR_SHARED_MOTIONS           motions   |  | actor kind 100, actor kind 101, actor kind 102, and 10 more | 
5C4040 5C6450 78E0   SCRIPT_0_0_0                   script    |  | cutscene_places[0] | 
5C6450 5C8110 78E0   SCRIPT_0_1_0                   script    |  | cutscene_places[0] | 
5C8110 5CA830 78E0   SCRIPT_1_0_0                   script    |  | cutscene_places[1] | 
5CA830 5CCA40 78E0   SCRIPT_1_1_0                   script    |  | cutscene_places[1] | 
5CCA40 5CEEC0 78E0   SCRIPT_2_0_0                   script    |  | cutscene_places[2] | 
5CEEC0 5D1350 78E0   SCRIPT_2_1_0                   script    |  | cutscene_places[2], cutscene_places[3] | 
5D1350 5D3500 78E0   SCRIPT_3_1_0                   script    |  | cutscene_places[3] | 
5D3500 5D5960 78E0   SCRIPT_4_0_0                   script    |  | cutscene_places[4] | 
5D5960 5D7DD0 78E0   SCRIPT_4_1_0                   script    |  | cutscene_places[4] | 
5D7DD0 5DA5C0 78E0   SCRIPT_5_0_0                   script    |  | cutscene_places[5] | 
5DA5C0 5DCA00 78E0   SCRIPT_5_1_0                   script    |  | cutscene_places[5] | 
5DCA00 5DF040 78E0   SCRIPT_6_0_0                   script    |  | cutscene_places[6] | 
5DF040 5E0A70 78E0   SCRIPT_6_0_1                   script    |  | cutscene_places[6] | 
5E0A70 5E2520 78E0   SCRIPT_6_0_2                   script    |  | cutscene_places[6] | 
5E2520 5E4A50 78E0   SCRIPT_6_0_3                   script    |  | cutscene_places[6] | 
5E4A50 5E6D10 78E0   SCRIPT_6_1_0                   script    |  | cutscene_places[6], cutscene_places[7] | 
5E6D10 5E9130 78E0   SCRIPT_7_1_0                   script    |  | cutscene_places[7] | 
5E9130 5EB590 78E0   SCRIPT_8_0_0                   script    |  | cutscene_places[8] | 
5EB590 5ED030 78E0   SCRIPT_8_0_1                   script    |  | cutscene_places[8] | 
5ED030 5EEE90 78E0   SCRIPT_8_1_0                   script    |  | cutscene_places[8] | 
5EEE90 5F15F0 78E0   SCRIPT_9_0_0                   script    |  | cutscene_places[9] | 
5F15F0 5F3D30 78E0   SCRIPT_9_1_0                   script    |  | cutscene_places[9] | 
5F3D30 5F62C0 78E0   SCRIPT_10_0_0                  script    |  | cutscene_places[10] | 
5F62C0 5F8140 78E0   SCRIPT_10_1_0                  script    |  | cutscene_places[10], cutscene_places[11] | 
5F8140 5FAB50 78E0   SCRIPT_11_1_0                  script    |  | cutscene_places[11] | 
5FAB50 5FCFB0 78E0   SCRIPT_13_0_0                  script    |  | cutscene_places[13] | 
5FCFB0 5FF220 78E0   SCRIPT_12_0_0                  script    |  | cutscene_places[12] | 
5FF220 6013B0 78E0   SCRIPT_14_0_0                  script    |  | cutscene_places[14] | 
6013B0 6034D0 78E0   SCRIPT_0_2_0                   script    |  | cutscene_places[0] | 
6034D0 605840 78E0   SCRIPT_0_2_1                   script    |  | cutscene_places[0] | 
605840 607BF0 78E0   SCRIPT_0_2_2                   script    |  | cutscene_places[0] | 
607BF0 6099A0 78E0   SCRIPT_10_2_0                  script    |  | cutscene_places[10] | 
6099A0 60B690 78E0   SCRIPT_1_2_0                   script    |  | cutscene_places[1] | 
60B690 60D380 78E0   SCRIPT_2_2_0                   script    |  | cutscene_places[2] | 
60D380 60F070 78E0   SCRIPT_3_2_0                   script    |  | cutscene_places[3] | 
60F070 610D60 78E0   SCRIPT_4_2_0                   script    |  | cutscene_places[4] | 
610D60 612A50 78E0   SCRIPT_5_2_0                   script    |  | cutscene_places[5] | 
612A50 614740 78E0   SCRIPT_6_2_0                   script    |  | cutscene_places[6] | 
614740 616430 78E0   SCRIPT_7_2_0                   script    |  | cutscene_places[7] | 
616430 618120 78E0   SCRIPT_8_2_0                   script    |  | cutscene_places[8] | 
618120 619E10 78E0   SCRIPT_9_2_0                   script    |  | cutscene_places[9] | 
619E10 621390 9578   CREDITS_PICTURES_0             sheet     |  | credits_picture_files[0] | 
621390 6280F0 9578   CREDITS_PICTURES_1             sheet     |  | credits_picture_files[1] | 
6280F0 62F2F0 9578   CREDITS_PICTURES_2             sheet     |  | credits_picture_files[2] | 
62F2F0 635AB0 9578   CREDITS_PICTURES_3             sheet     |  | credits_picture_files[3] | 
635AB0 63C9F0 9578   CREDITS_PICTURES_4             sheet     |  | credits_picture_files[4] | 
63C9F0 6448D0 9578   CREDITS_PICTURES_5             sheet     |  | credits_picture_files[5] | 
6448D0 6462A0 35D8   MOVING_PICTURES_8              sheet     |  | sheet_kinds[8] | 
6462A0 646850 A78    MOVING_PICTURES_7              sheet     |  | sheet_kinds[7], actor kind 92 | 
646850 646910 238    ACTOR_SHADOW_PICTURE           sheet     | actor_shadow_picture_file | rider/actor.c | 
646910 646CD0 658    FADING_ROW_SHEET               sheet     | fading_row_sheet_rom | menu/fading_row.c | 
646CD0 646DF0 E8     BOX_BURST_SHEET                sheet     | box_burst_sheet_file | menu/box_burst.c | 
646DF0 647740 1188   TRICK_TRAIL_PICTURES           sheet     | trick_trail_pictures_file | menu/trick_trail.c | 
647740 647930 468    MOVING_PICTURES_5              sheet     |  | sheet_kinds[5], actor kind 36 | 
647930 647F90 638    MOVING_PICTURES_4              sheet     |  | sheet_kinds[4] | 
647F90 6489F0 F18    TWIN_FLASH_PICTURES            sheet     | twin_flash_pictures_file | draw/twin_flash.c, draw/twin_glow.c | 
6489F0 648B50 358    MOVING_PICTURES_3              sheet     |  | sheet_kinds[3], actor kind 16 | 
648B50 648C60 358    MOVING_PICTURES_6              sheet     |  | sheet_kinds[6], actor kind 79 | 
648C60 648EB0 358    MOVING_PICTURES_2              sheet     |  | sheet_kinds[2] | 
648EB0 64EFD0 147C8  MOVING_PICTURES_0              sheet     |  | sheet_kinds[0] | 
64EFD0 64F190 1F8    MOVING_PICTURES_1              sheet     |  | sheet_kinds[1] | 
64F190 650AD0 36B8   CUTSCENE_0_TITLE               sheet     |  | cutscene_titles[0] | 
650AD0 652620 3CC8   CUTSCENE_1_TITLE               sheet     |  | cutscene_titles[1] | 
652620 654050 36B8   CUTSCENE_2_TITLE               sheet     |  | cutscene_titles[2] | 
654050 655BF0 3CC8   CUTSCENE_4_TITLE               sheet     |  | cutscene_titles[4] | 
655BF0 657610 36B8   CUTSCENE_5_TITLE               sheet     |  | cutscene_titles[5] | 
657610 6592F0 3CC8   CUTSCENE_6_TITLE               sheet     |  | cutscene_titles[6] | 
6592F0 65AC00 36B8   CUTSCENE_8_TITLE               sheet     |  | cutscene_titles[8] | 
65AC00 65C5C0 36B8   CUTSCENE_9_TITLE               sheet     |  | cutscene_titles[9] | 
65C5C0 65DFD0 36B8   CUTSCENE_10_TITLE              sheet     |  | cutscene_titles[10] | 
65DFD0 65F910 36B8   CUTSCENE_12_TITLE              sheet     |  | cutscene_titles[12] | 
65F910 6613B0 36B8   CUTSCENE_13_TITLE              sheet     |  | cutscene_titles[13] | 
6613B0 663010 3CC8   CUTSCENE_14_TITLE              sheet     |  | cutscene_titles[14] | 
663010 663330 848    MOVING_PICTURES_9              sheet     |  | sheet_kinds[9], actor kind 93 | 
663330 6633B0 180    IRIS_0_PICTURES                pictures  |  | iris_files[0] | IRIS_0_SHAPES
6633B0 663440 120    IRIS_1_PICTURES                pictures  |  | iris_files[1] | IRIS_1_SHAPES
663440 6636F0 520    HELD_0_PICTURES                pictures  |  | held kind 0 | HELD_0_SHAPES
6636F0 6637B0 200    LIGHT_SPOT_PICTURES            pictures  | light_spot_pictures_file | menu/light_spot.c | LIGHT_SPOT_SHAPES
6637B0 663BE0 858    GROWING_LIGHT_SHEET            sheet     | growing_light_sheet_file | menu/growing_light.c, menu/light_spot.c | 
663BE0 663C90 200    GROWING_LIGHT_PICTURES         pictures  | growing_light_pictures_file | menu/growing_light.c, menu/light_spot.c | GROWING_LIGHT_SHAPES
663C90 663DB0 1D0    HELD_3_PICTURES                pictures  |  | held kind 3 | HELD_3_SHAPES
663DB0 663EE0 240    HELD_17_PICTURES               pictures  |  | held kind 17 | HELD_17_SHAPES
663EE0 664140 3C0    HELD_4_PICTURES                pictures  |  | held kind 4 | HELD_4_SHAPES
664140 664400 3B0    HELD_7_PICTURES                pictures  |  | held kind 7 | HELD_7_SHAPES
664400 664660 4A0    HELD_9_PICTURES                pictures  |  | held kind 9 | HELD_9_SHAPES
664660 6648C0 4A0    HELD_10_PICTURES               pictures  |  | held kind 10 | HELD_10_SHAPES
6648C0 664C10 810    HELD_18_PICTURES               pictures  |  | held kind 18 | HELD_18_SHAPES
664C10 667220 3280   PICTURE_ROW_0_0                tiles     |  | picture_row_kinds[0] | 
667220 669380 3290   PICTURE_ROW_0_1                tiles     |  | picture_row_kinds[0] | 
669380 66A560 2E80   PICTURE_ROW_1_0                tiles     |  | picture_row_kinds[1] | 
66A560 66C040 3690   PICTURE_ROW_1_3                tiles     |  | picture_row_kinds[1] | 
66C040 66F9D0 4290   PICTURE_ROW_1_2                tiles     |  | picture_row_kinds[1] | 
66F9D0 671E90 3A90   PICTURE_ROW_1_4                tiles     |  | picture_row_kinds[1] | 
671E90 674970 4290   PICTURE_ROW_1_6                tiles     |  | picture_row_kinds[1] | 
674970 677F60 4290   PICTURE_ROW_1_1                tiles     |  | picture_row_kinds[1] | 
677F60 67AB10 4290   PICTURE_ROW_1_5                tiles     |  | picture_row_kinds[1] | 
67AB10 67BEB0 6350   FIRST_LOGO                     tiles     | first_logo_file | menu/logo_screens.c | 
67BEB0 67DB80 4320   SECOND_LOGO                    tiles     | second_logo_file | menu/logo_screens.c | 
67DB80 67E860 1A68   LOGO_LETTERS                   sheet     | logo_letters_file | menu/logo_screens.c | 
67E860 67FB80 2448   CREDITS_LETTERS                sheet     | credits_letters_file | menu/credits.c | 
67FB80 684630 C010   ALBUM_BACKDROP                 tiles     | album_backdrop_file | menu/album.c | 
684630 6848B0 D00    ALBUM_PANEL                    tiles     | album_panel_file | menu/album.c | 
6848B0 686740 4DDA   SONG_1                         song      |  | song_files[1] | 
686740 686D40 940    SONG_2                         song      |  | song_files[2] | 
686D40 687070 5D1    SONG_3                         song      |  | song_files[3] | 
687070 6884D0 3F35   SONG_4                         song      |  | song_files[4] | 
6884D0 688950 11ED   SONG_5                         song      |  | song_files[5] | 
688950 688C40 31F    SONG_6                         song      |  | song_files[6] | 
688C40 688F30 3C0    SONG_7                         song      |  | song_files[7] | 
688F30 689220 3CD    SONG_8                         song      |  | song_files[8] | 
689220 689460 33A    SONG_9                         song      |  | song_files[9] | 
689460 6897C0 35D    SONG_10                        song      |  | song_files[10] | 
6897C0 68B4A0 6695   SONG_11                        song      |  | song_files[11] | 
68B4A0 68D260 4006   SONG_0                         song      |  | song_files[0], song_files[12] | 
68D260 68F7F0 5877   SONG_13                        song      |  | song_files[13] | 
68F7F0 691680 65AD   SONG_14                        song      |  | song_files[14] | 
691680 693CE0 73FF   SONG_15                        song      |  | song_files[15] | 
693CE0 6951A0 386C   SONG_16                        song      |  | song_files[16] | 
6951A0 696A60 5D8E   SONG_17                        song      |  | song_files[17] | 
696A60 6989D0 76E9   SONG_18                        song      |  | song_files[18] | 
6989D0 699E00 349D   SONG_19                        song      |  | song_files[19] | 
699E00 69D1D0 8351   SONG_20                        song      |  | song_files[20] | 
69D1D0 69E750 4B92   SONG_21                        song      |  | song_files[21] | 
69E750 69FFA0 43A4   SONG_22                        song      |  | song_files[22] | 
69FFA0 6A1650 345F   SONG_23                        song      |  | song_files[23] | 
6A1650 6A2150 150B   SONG_24                        song      |  | song_files[24] | 
6A2150 6A37D0 53A8   SONG_25                        song      |  | song_files[25] | 
6A37D0 6A3E30 143D   SONG_26                        song      |  | song_files[26] | 
6A3E30 6A4780 1096   SONG_27                        song      |  | song_files[27] | 
6A4780 6A4FF0 1455   SONG_28                        song      |  | song_files[28] | 
6A4FF0 6A5E20 2031   SONG_29                        song      |  | song_files[29] | 
6A5E20 6A6510 148E   SONG_30                        song      |  | song_files[30] | 
6A6510 6A7210 1BD0   SONG_31                        song      |  | song_files[31] | 
6A7210 6A83F0 284E   SONG_32                        song      |  | song_files[32] | 
6A83F0 6B6410 CFD8   PLACED_SOUND_BANK              bank      | placed_sounds_bank_file | sound/placed_sounds.c | 
6B6410 6BA350 35BC   BANK_1                         bank      |  | song_bank_files[0], song_bank_files[1], song_bank_files[2], and 12 more | 
6BA350 6C03F0 4BD0   BANK_2                         bank      |  | song_bank_files[4], song_bank_files[11], song_bank_files[13], and 5 more | 
6C03F0 6C6300 4ACC   BANK_3                         bank      |  | song_bank_files[20], song_bank_files[22], song_bank_files[23], and 7 more | 
6C6300 8E6B50 -      PLACED_SOUND_WAVES             waves     | placed_sounds_waves | the placed sounds | 
8E6B50 B19320 -      BANK_1_WAVES                   waves     |  | bank 1 | 
B19320 C54370 -      BANK_3_WAVES                   waves     |  | bank 3 | 
C54370 E0CAD0 -      BANK_2_WAVES                   waves     |  | bank 2 | 
"""

KINDS = [
    ('shapes', 'the shapes of models: display lists and their vertices', 'ShapesFile'),
    ('pictures', "the models' pictures, and most of their vertices", 'PicturesFile'),
    ('paint', 'the paint of a snowboard', 'PicturesFile'),
    ('sheet', 'sprite sheets, letters among them', 'SpriteSheet'),
    ('tiles', 'tiled pictures', 'TileMapFile'),
    ('ground', 'the ground of a course', 'GroundFile'),
    ('places', 'where things stand on a course: ITEM_BOXES, COINS, LYING_ITEMS, PICTURE_BOARDS, TARGET_BOARDS',
     'ItemBoxesFile, CoinsFile, LyingItemsFile, PictureBoardsFile, TargetBoardsFile'),
    ('ways', 'the ways computer riders take', 'CourseWays'),
    ('inputs', 'recorded inputs', 'a row of RecordedInput'),
    ('snapshots', "the riders at each cut of the race's intro", 'RiderSnapshots'),
    ('motions', 'motions of riders and actors', 'MotionFile'),
    ('corners', 'rows of vertices', 'CornersFile (RACE_CORNERS: RaceCorners)'),
    ('paths', "the paths of the town's people", 'TownPaths'),
    ('messages', 'texts', 'MessageFile (LESSON_MESSAGES: TextFile)'),
    ('times', 'the words of the credits song', 'SongWordsFile'),
    ('script', 'cutscenes', 'CutsceneScript'),
    ('bank', 'the banks of waves', 'WaveBankFile'),
    ('song', 'songs', 'SongFile'),
    ('waves', "the waves' bytes, for the build alone (conv_file)", '-'),
    ('unused', 'nothing in the game loads them; they have no record', '-'),
]

File = collections.namedtuple('File', 'start end size name kind old users drawn')


def files():
    out, last = [], None
    for line in LIST.strip().split('\n'):
        place, old, users, drawn = [x.strip() for x in line.split('|')]
        start, end, size, name, kind = place.split()
        f = File(int(start, 16), int(end, 16), None if size == '-' else int(size, 16), name, kind, old, users, drawn)
        if f.end <= f.start or (last is not None and f.start != last):
            sys.exit('files.py: a gap or an overlap at %06X' % f.start)
        last = f.end
        if kind != 'code':
            out.append(f)
    names = collections.Counter(f.name for f in out)
    if max(names.values()) > 1:
        sys.exit('files.py: two files of one name')
    return out


def between(path, text):
    s = open(path).read()
    a, b = '/* files.py: from here */\n', '/* files.py: to here */\n'
    i, j = s.index(a) + len(a), s.index(b)
    new = s[:i] + text + s[j:]
    if new != s:
        open(path, 'w').write(new)


def unpacked(data, f):
    """how many bytes the packed file gives, and where it was read to"""
    out, at = 0, f.start
    while out < f.size:
        a, b = data[at], data[at + 1]
        at += 2
        if a == 0:
            out += 1
            continue
        back = (a & 15) << 8 | b
        if back == 0 or back > out:
            sys.exit('files.py: %s repeats what lies before its start' % f.name)
        out += a >> 4
    return out, at


def check(all_files):
    data = open(ROM, 'rb').read()
    for f in all_files:
        if f.size is None:
            continue
        out, at = unpacked(data, f)
        if not f.end - 16 < at <= f.end:
            sys.exit('files.py: %s is read to %06X, and ends at %06X' % (f.name, at, f.end))
    print('files.py: %d files, all as listed' % len(all_files))


def main():
    all_files = files()
    if '--check' in sys.argv:
        check(all_files)
    kinds = [k for k, _, _ in KINDS]
    for f in all_files:
        if f.kind not in kinds:
            sys.exit('files.py: %s is of no known kind' % f.name)
    ids, table, md = '', '', []
    md.append("""# The files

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
""")
    for kind, what, record in KINDS:
        some = [f for f in all_files if f.kind == kind]
        if kind != 'unused':
            ids += '\n    /* %s: %s */\n' % (what, record) if record != '-' else '\n    /* %s */\n' % what
        else:
            ids += '\n    /* %s */\n' % what
        md.append('\n## %s%s: %s\n\n| File | Size | Who loads it | Drawn with |\n|---|---|---|---|' % (
            what[0].upper(), what[1:], '`%s`' % record if record != '-' else 'no record'))
        for f in some:
            ids += '    FILE_%s,\n' % f.name
            table += '    [FILE_%s] = {0x%06X, 0x%06X, %s, KIND_%s},\n' % (
                f.name, f.start, f.end, 'PLAIN' if f.size is None else '0x%X' % f.size, f.kind.upper())
            md.append('| `FILE_%s` | %s | %s | %s |' % (
                f.name, 'plain, 0x%X' % (f.end - f.start) if f.size is None else '0x%X' % f.size,
                f.users, re.sub(r'\b([A-Z0-9]+_[A-Z0-9_]+)\b', r'`FILE_\1`', f.drawn) if f.drawn else ''))
    between(os.path.join(PORT, 'include', 'files.h'), ids.lstrip('\n'))
    between(os.path.join(PORT, 'convert', 'files.c'), table)
    between(os.path.join(PORT, 'convert', 'convert.h'),
            ''.join('    KIND_%s,%s/* %s */\n' % (k.upper(), ' ' * (20 - len(k)), w) for k, w, _ in KINDS))
    notes = os.path.join(PORT, 'build-notes')
    if os.path.isdir(notes):
        open(os.path.join(notes, 'files.md'), 'w').write('\n'.join(md) + '\n')
        open(os.path.join(notes, 'files-renames.txt'), 'w').write(
            ''.join('%s FILE_%s\n' % (f.old or 'D_%08X' % f.start, f.name) for f in all_files))


if __name__ == '__main__':
    main()
