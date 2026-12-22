# The decompilation at 100% (commit f4b0307) against the fork

All 2,795 routines are byte exact. Since the fork no routine was added, moved or renamed.

## Code that changed

Six routines in five files, none with another result. Take the new form in where the file is still as the fork had it.

- weapon/seeking_shots.c, two routines: `way` holds the wall's way, `i` only counts afterwards.
- course/clinging_ghosts.c ClingingGhostStart: `chance` in place of `turn`; same two RandomNext calls, same order.
- race/trick_banner.c TrickBannerDraw: `x` and `half` (0x28) in place of `length` used three ways.
- rider/jumping.c: jump_spin_count is cleared before next_spin.
- sound/music_player.c: track_commands are TrackCommand records with `run`. A plain table of functions does the same.

## Ends of files

The fork called some ends by the file that came next. These are all ENDS, and with FileRef they go away:

race_letters_file, race_letters_file_end, town_letters_next_file, town_letters_next_file_end, twin_flash_next_file,
and every D_00...... below whose new name ends in _end. D_00419440 is both: FILE_TOWN_PATHS as a start,
the end of the title's letters as an end.

## Names, file by file (fork -> decompilation)

Where include/ already has a name for the field, include/ wins; use this for what a field means and for any
field still called unkNN.

- course/blinking_pair.c: unk2C -> more_pictures
- course/bouncing_rollers.c: unk2C -> more_pictures
- course/clinging_ghosts.c: turn -> chance
- course/course_files.c: D_000B9C40 -> course_plain_file_end, D_00218F00 -> course_shared_file_1_end, D_00350C70 -> course_shared_file_6_end, course_shared_file_3 -> course_shared_file_2_end, course_shared_file_5 -> course_shared_file_4_end, course_shared_file_6 -> course_shared_file_5_end, course_shared_file_4 -> course_shared_file_3_end
- course/course_gun.c: unk2C -> more_pictures
- course/fading_sheet.c: unk2C -> more_pictures
- course/flapping_wings.c: unk2C -> targets / more_pictures, unkC4 -> set_at_start, unkC6 -> cleared_at_start
- course/goal_gate.c: unk2C -> more_pictures
- course/ground_cells.c: unk0A -> course_left
- course/hoppers.c: unk2C -> more_pictures
- course/leaping_model.c: unk2C -> more_pictures
- course/lift_flyer.c: plB44 -> carrier_x, plB74 -> carrier_pitch
- course/lift_gate.c: unk2C -> more_pictures
- course/lift_seat.c: unk2C -> more_pictures
- course/passing_car.c: unk2C -> more_pictures
- course/path_flyer.c: unk2C -> more_pictures, unk6C -> cleared_at_start
- course/placed_coins.c: number_letters_file -> coin_file_end
- course/ridden_slabs.c: unk2C -> targets / more_pictures
- course/scrolling_strip.c: unk2C -> more_pictures
- course/sliding_doors.c: unk2C -> more_pictures
- course/snatching_arms.c: unk2C -> more_pictures
- course/spring_posts.c: unk2C -> more_pictures
- course/start_gate.c: unk2C -> targets / more_pictures, unk63 -> goal_state
- course/swinging_bell.c: unk2C -> more_pictures
- course/swinging_thrower.c: unk2C -> more_pictures
- course/thrown_things.c: unk2C -> more_pictures
- course/track_draw.c: unk2C -> more_pictures
- course/tumbling_flyers.c: unk2C -> more_pictures
- course/turning_model.c: unk2C -> more_pictures
- course/wheel_model.c: unk2C -> more_pictures
- draw/letter_sheets.c: town_letters_file_end -> small_letter_sheet_end, race_letters_file_end -> number_letters_file_end
- draw/letter_window.c: unk00 -> cleared_at_start
- draw/twin_flash.c: twin_flash_next_file -> twin_flash_pictures_file_end, box_burst_corners_file -> twin_flash_corners_file_end
- draw/twin_glow.c: unk54 -> cleared_at_start, twin_flash_next_file -> twin_flash_pictures_file_end
- draw/window_border.c: unk0B -> always_zero
- menu/album.c: album_panel_file_end -> album_backdrop_file_end, D_006848B0_end -> album_panel_file_end
- menu/backdrop.c: unk32 -> has_model
- menu/board_shop.c: file_760 -> shop_letters, file_764 -> back_picture, file_768 -> design_pictures, file_76C -> window_frames, file_770 -> number_letters, file_778 -> coin_pictures, unk7A3 -> interrupt, unk7A4 -> words, number_letters_file_end -> coin_file_end, race_letters_file -> number_letters_file_end, window_marks_sheet -> shop_frames_sheet_end, player_count_pictures_file -> shop_letters_sheet_end, designs_sheet_end -> paint_shop_picture_end, choice_background_file -> designs_sheet_end
- menu/board_shop_labels.c: player_count_pictures_file -> shop_letters_sheet_end, character_marks_file -> window_marks_sheet_end
- menu/board_shop_prices.c: race_letters_file -> number_letters_file_end, number_letters_file_end -> coin_file_end
- menu/board_shop_room.c: course_picture_file -> board_shop_picture_end
- menu/board_shop_scene.c: unk5D8 -> greeting, race_letters_file -> number_letters_file_end, character_marks_file -> window_marks_sheet_end, window_marks_sheet_end -> shop_frames_sheet_end, number_letters_file_end -> coin_file_end, player_count_pictures_file -> shop_letters_sheet_end, course_picture_file -> board_shop_picture_end
- menu/board_shop_windows.c: window_marks_sheet -> shop_frames_sheet_end, unk0C -> shade
- menu/box_burst.c: fading_row_sheet_rom_end -> box_burst_sheet_file, trick_trail_pictures_file -> fading_row_sheet_rom_end_end, song_words_file -> box_burst_corners_file_end
- menu/character_marks.c: unk5AD -> character_8_lock, unk5AE -> character_7_lock, unk5B2 -> character_6_lock, unk5B3 -> loading, credits_overlay_rom -> character_marks_places_file_end, character_marks_file -> window_marks_sheet_end, choice_arrows_file -> character_marks_file_end, shop_letters_sheet -> choice_arrows_file_end
- menu/choice_panels.c: player_count_pictures_file -> shop_letters_sheet_end, character_marks_file -> window_marks_sheet_end, course_marks_file -> choice_background_file_end, unk0C -> flip, unk04 -> palette / map_rest
- menu/course_flyover.c: unk54 -> search_turn
- menu/course_intro_text.c: course_marks_file -> choice_background_file_end
- menu/course_laps.c: player_count_pictures_file -> shop_letters_sheet_end
- menu/course_picture.c: course_picture_next_file -> course_picture_file_end
- menu/course_select.c: unkB2A -> cleared_at_start, course_picture_next_file_end -> course_picture_file_end, paint_shop_picture -> course_picture_next_file_end, course_marks_file -> choice_background_file_end
- menu/course_signs.c: character_marks_file -> window_marks_sheet_end, small_letter_sheet -> course_marks_file_end, course_picture_next_file -> course_picture_file_end, paint_shop_picture -> course_picture_next_file_end
- menu/crab_tilt.c: unk0A -> cleared_angle
- menu/credits.c: unk95C -> words, unk960 -> font, unk964 -> texts, unk968 -> staff_texts, unkDEC -> sheet, album_backdrop_file -> credits_letters_file_end, D_0049BC40 -> song_words_file_end, cutscene_overlay_rom -> credits_overlay_rom_end
- menu/cutscene.c: D_001E7F60 -> cutscene_overlay_rom_end, WindowBorderMake -> cutscene_bss_end, cutscene_code_end -> cutscene_data_end
- menu/cutscene_actor_commands.c: unk16 -> motion / forward_lean, unk10 -> signal, unk18 -> side_lean / climb, unk12 -> signal, unk1C -> pull
- menu/cutscene_effect_commands.c: unk14 -> last_motion / roll_angle, unk16 -> motion / on_bone, unk13 -> flip
- menu/cutscene_player.c: unk14 -> last_motion, unk16 -> motion, unk45 -> cleared_at_start
- menu/cutscene_screen_commands.c: unk86 -> speech
- menu/cutscene_script.c: unk14 -> last_motion / fixed_number
- menu/cutscene_title.c: unk10 -> bright, unk12 -> flip, unk13 -> palette
- menu/door_signs.c: unk6E -> unread_scale_x, unk70 -> unread_scale_y, town_letters_next_file_end -> town_letters_file_end
- menu/duo_scenes.c: unk418 -> rider_radius
- menu/growing_light.c: unk2C -> more_pictures, unk4C -> picture, unk4E -> is_8bit, unk50 -> palette, D_00215280 -> growing_light_shapes_file_end, growing_light_pictures_file_end -> growing_light_sheet_file_end, D_00663C90 -> growing_light_pictures_file_end
- menu/house_name.c: unk04 -> palette
- menu/house_visit.c: unk00 -> cleared_half, unk02 -> cleared_byte
- menu/light_spot.c: unk2C -> more_pictures, unk4C -> picture, unk4E -> is_8bit, unk50 -> palette, growing_light_shapes_file -> light_spot_shapes_file_end, growing_light_sheet_file -> light_spot_pictures_file_end, D_00215280 -> growing_light_shapes_file_end, D_00663C90 -> growing_light_pictures_file_end, growing_light_pictures_file -> growing_light_sheet_file_end
- menu/logo_screens.c: unk12 -> flip, unk13 -> palette, second_logo_file_end -> first_logo_file_end, logo_letters_file_end -> second_logo_file_end, credits_letters_file -> logo_letters_file_end
- menu/options.c: shop_frames_sheet_end -> options_sheet_file_end
- menu/options_panel.c: shop_frames_sheet_end -> options_sheet_file_end, player_count_pictures_file_end -> shop_letters_sheet_end
- menu/paint_shop_labels.c: player_count_pictures_file -> shop_letters_sheet_end, character_marks_file -> window_marks_sheet_end
- menu/paint_shop_list.c: choice_background_file -> designs_sheet_end, unk12 -> flip
- menu/paint_shop_money.c: race_letters_file -> number_letters_file_end, number_letters_file_end -> coin_file_end
- menu/paint_shop_reveal.c: choice_background_file -> designs_sheet_end
- menu/paint_shop_room.c: designs_sheet -> paint_shop_picture_end
- menu/paint_shop_words.c: window_marks_sheet -> shop_frames_sheet_end, unk0C -> shade
- menu/picture_row.c: unk14 -> window_width, unk16 -> window_height
- menu/player_count.c: board_shop_picture -> player_count_pictures_file_end, character_marks_file -> window_marks_sheet_end
- menu/player_count_scene.c: unk09 -> riders, character_marks_places_file -> player_count_overlay_rom_end, character_marks_file -> window_marks_sheet_end, board_shop_picture -> player_count_pictures_file_end
- menu/rider_choice.c: unk15 -> colors, file_588 -> window_marks, file_58C -> mark_pictures, unk59E -> cleared_at_start, player_count_overlay_rom -> rider_choice_overlay_rom_end, character_marks_file_end -> window_marks_sheet_end, choice_arrows_file -> character_marks_file_end
- menu/rider_select.c: player_count_pictures_file -> shop_letters_sheet_end, course_marks_file -> choice_background_file_end
- menu/rocket_fan.c: unk2C -> more_pictures, growing_mark_vertices_file -> rocket_fan_shapes_file_end, growing_mark_pictures_file -> rocket_fan_pictures_file_end
- menu/save_slots.c: unk24 -> more_battle_courses / expert, unk42 -> new_boards, unk4B -> new_specials, unk4E -> seventh_rider_open, unk4F -> eighth_rider_open, unk50 -> ninth_rider_open, unk51 -> ending_scene_due, unkABE -> window_x, unk25 -> ending_seen, number_letters_file -> coin_file_end, character_marks_file -> window_marks_sheet_end, choice_background_file -> designs_sheet_end, small_letter_sheet -> course_marks_file_end
- menu/slot_panels.c: number_letters_file_end -> coin_file_end, character_marks_file_end -> window_marks_sheet_end, choice_background_file_end -> designs_sheet_end, small_letter_sheet_end -> course_marks_file_end
- menu/slot_rows.c: small_letter_sheet_end -> course_marks_file_end
- menu/staff_roll.c: unk10 -> bright, unk12 -> flip, unk13 -> palette, unkDD0 -> line_cleared
- menu/story_flow.c: unk25 -> ending_seen, unk00 -> mark / cleared_half, unk51 -> ending_scene_due, unk02 -> cleared_byte
- menu/title_menu.c: unk1A -> wins, unk3BE -> cleared_at_start, intro_snapshots_rom_end -> title_backdrop_file, title_letters_file_end -> intro_snapshots_rom_end_end, D_00419440 -> title_letters_file_end
- menu/title_scenery.c: unk0C -> flip, unk0D -> palette, unk0E -> alpha, intro_snapshots_rom_end -> title_backdrop_file, D_00419440 -> title_letters_file_end, title_letters_file -> intro_snapshots_rom_end_end
- menu/town_camera.c: unk3C -> text_palette
- menu/town_clock_tower.c: unk01 -> cleared_at_start, unk08 -> palette
- menu/town_doors.c: unk01 -> cleared_at_start, unk08 -> palette
- menu/town_flow.c: unk00 -> mark / cleared_half, unk51 -> ending_scene_due, unk03 -> cleared_byte
- menu/town_newspaper.c: unk01 -> cleared_at_start, unk08 -> palette
- menu/town_phone.c: unk01 -> cleared_at_start, unk08 -> palette
- menu/town_scene.c: unk3E4 -> paths, unk3E8 -> cleared_half, unk428 -> cleared_byte, unk42A -> talk, unk42E -> mark_ends, D_00419440 -> town_paths_file, options_sheet_file -> town_paths_file_end, town_letters_next_file -> town_letters_file_end
- menu/town_talk.c: unk421 -> heedless
- menu/town_trick_house.c: unk01 -> cleared_at_start, unk08 -> palette
- menu/town_walk.c: unk50 -> cleared_at_start
- menu/trick_trail.c: D_00647740 -> trick_trail_pictures_file_end
- race/bonus_panel.c: race_letters_file -> number_letters_file_end
- race/boss_gauge.c: plBDB -> hits_left
- race/clock_panels.c: unk79 -> waiting, shots_and_items_small_file -> shots_and_items_large_file_end, race_letters_file -> number_letters_file_end, padBD8 -> just_given
- race/lesson_windows.c: intro_snapshots_rom -> lesson_messages_file_end
- race/prize_panels.c: unk0A -> bright, places_small_file -> places_large_file_end, race_letters_file -> number_letters_file_end
- race/progress_bar.c: unk0E -> cleared_at_start
- race/race_cameras.c: plBCA -> ground_echo
- race/race_scene.c: unk18 -> course_things_pictures, unk1C -> common_shapes, unk20 -> common_pictures / no_shops, unk28 -> places_file, unk44 -> corners, unk48 -> spots, unk58 -> places_left, unk5B -> free_slots, unk60 -> gates_to_start, unk75 -> goal_rank, unk78 -> message, unk7E -> in_time, unk83 -> no_coins, unk84 -> no_boxes, unk11 -> board_designs, unk15 -> colors, unk1F -> no_coins, D_003FF910 -> race_corners_file_end, course_shared_file_3 -> course_shared_file_2_end, RollerDraw -> race_bss_end
- race/rider_panels.c: race_letters_file -> number_letters_file_end, shots_and_items_small_file_end -> shots_and_items_large_file_end, number_letters_file_end -> coin_file_end, places_small_file -> places_large_file_end, shots_and_items_large_file -> places_small_file_end, lap_sign_large_file -> shots_and_items_small_file_end, padBD8 -> just_given, lap_sign_small_file -> lap_sign_large_file_end, coin_file -> lap_sign_small_file_end
- race/shooting_counts.c: race_letters_file -> number_letters_file_end
- race/sliding_banners.c: race_letters_file -> number_letters_file_end
- race/time_left.c: unk79 -> waiting, race_letters_file -> number_letters_file_end
- race/trick_banner.c: race_letters_file -> number_letters_file_end
- race/trick_points.c: race_letters_file -> number_letters_file_end
- rider/actor.c: unk17 -> flip, unk30 -> roll, unk32 -> palette, unk40 -> cleared_at_start, unk48 -> also_cleared, unk114 -> flash_sheet, unk118 -> flash_corners, fading_row_sheet_rom -> actor_shadow_picture_file_end
- rider/body_moves.c: pl000 -> motions, plBE6 -> face, pl020 -> face_shapes, pl23C -> head_shapes, pl004 -> body_shapes, pl240 -> head_pictures, pl008 -> body_pictures, pl024 -> face_pictures, pl238 -> head_lists, plBE7 -> face_time
- rider/computer_aim.c: pl028 -> own_ways
- rider/course_boss.c: unk2C -> more_pictures, plAE4 -> first_ball_x, plAE8 -> first_ball_y, plAEC -> first_ball_z, plAF0 -> second_ball_x, plAF4 -> second_ball_y, plAF8 -> second_ball_z, plAFC -> third_ball_x, plB00 -> third_ball_y, plB04 -> third_ball_z, plB08 -> fourth_ball_x, plB0C -> fourth_ball_y, plB10 -> fourth_ball_z, plB14 -> fifth_ball_x, plB18 -> fifth_ball_y, plB1C -> fifth_ball_z, plB20 -> sixth_ball_x, plB24 -> sixth_ball_y, plB28 -> sixth_ball_z, pl004 -> body_shapes, pl008 -> body_pictures, pl000 -> motions, plB2C -> first_ball_radius, plB30 -> second_ball_radius, plB34 -> third_ball_radius, plB38 -> fourth_ball_radius, plB3C -> fifth_ball_radius, plB40 -> sixth_ball_radius, plB54 -> target_place, plB64 -> target_radius, plB68 -> target_rider, pl01C -> course_ways, pl028 -> own_ways, plB90 -> step_sound_frame, plBCA -> ground_echo, pl06C -> body_light_red, pl06D -> body_light_green, pl06E -> body_light_blue, pl070 -> body_shade_red, pl071 -> body_shade_green, pl072 -> body_shade_blue
- rider/goal_reach.c: plB9C -> lap_goal_order
- rider/growing_mark.c: D_001FBE00 -> growing_mark_vertices_file_end, D_004CAD30 -> growing_mark_pictures_file_end
- rider/jumping.c: next_spin -> jump_spin_count, jump_spin_count -> next_spin
- rider/lift_ride.c: unk63 -> goal_state, plB9C -> lap_goal_order, pad46C -> jump_start, pl480 -> jump_height, pl468 -> state_speed, pl474 -> state_height, plB48 -> carrier_y, plB44 -> carrier_x, plB4C -> carrier_z, plB74 -> carrier_pitch, plBA0 -> stretch_width, plBA2 -> stretch_height
- rider/overhead_mark.c: unk44 -> corners
- rider/rider_body.c: pl000 -> motions, pl956 -> body_up_x, pl958 -> body_up_y, pl95A -> body_up_z, plBA0 -> stretch_width, plBA2 -> stretch_height, pl42C -> board_light_red, pl42D -> board_light_green, pl42E -> board_light_blue, pl430 -> board_shade_red, pl431 -> board_shade_green, pl432 -> board_shade_blue, pl06C -> body_light_red, pl06D -> body_light_green, pl06E -> body_light_blue, pl070 -> body_shade_red, pl071 -> body_shade_green, pl072 -> body_shade_blue
- rider/rider_files.c: pl004 -> body_shapes, pl008 -> body_pictures, pl000 -> motions, pl020 -> face_shapes, pl024 -> face_pictures, pl00C -> board_shapes, pl010 -> board_pictures, pl014 -> board_paint, pl018 -> effect_pictures, pl01C -> course_ways
- rider/rider_frame.c: padB96 -> way_in_cell, plB9C -> lap_goal_order
- rider/rider_settle.c: plBCA -> ground_echo, plBCB -> unsteady_frames
- rider/rider_shadow.c: pl030 -> shadow_vertices, pl034 -> shadow_matrix, pl018 -> effect_pictures
- rider/rider_stats.c: plAC0 -> turn_sharpness, plAC1 -> turn_width
- rider/riders_run.c: unk2C -> targets / more_pictures, plBE7 -> face_time, pl004 -> body_shapes, pl008 -> body_pictures, pl00C -> board_shapes, pl010 -> board_pictures, pl014 -> board_paint, pl000 -> motions, plB64 -> target_radius, plB68 -> target_rider, pl01C -> course_ways, pl028 -> own_ways
- rider/riding.c: plAC0 -> turn_sharpness, plAC1 -> turn_width
- rider/touching.c: plB64 -> target_radius
- rider/tricks.c: plA9A -> spin_spare
- rider/turret_boss.c: unk2C -> more_pictures, pl474 -> state_height, plAE4 -> first_ball_x, plAE8 -> first_ball_y, plAEC -> first_ball_z, plAF0 -> second_ball_x, plAF4 -> second_ball_y, plAF8 -> second_ball_z, pl004 -> body_shapes, pl008 -> body_pictures, plB2C -> first_ball_radius, plB30 -> second_ball_radius, plB54 -> target_place, plB64 -> target_radius, plB68 -> target_rider, plBDB -> hits_left, pl01C -> course_ways, pl028 -> own_ways, plA9E -> upper_turn, plA9C -> upper_pitch, pl468 -> state_speed, plBCA -> ground_echo, pl0A8 -> upper_light_red, pl0A9 -> upper_light_green, pl0AA -> upper_light_blue, pl0AC -> upper_shade_red, pl0AD -> upper_shade_green, pl0AE -> upper_shade_blue, pl06C -> body_light_red, pl06D -> body_light_green, pl06E -> body_light_blue, pl070 -> body_shade_red, pl071 -> body_shade_green, pl072 -> body_shade_blue
- rider/two_form_boss.c: unk2C -> more_pictures, plAE4 -> first_ball_x, plAE8 -> first_ball_y, plAEC -> first_ball_z, plAF0 -> second_ball_x, plAF4 -> second_ball_y, plAF8 -> second_ball_z, plAFC -> third_ball_x, plB00 -> third_ball_y, plB04 -> third_ball_z, pl004 -> body_shapes, pl008 -> body_pictures, pl000 -> motions, plB2C -> first_ball_radius, plB30 -> second_ball_radius, plB34 -> third_ball_radius, plB54 -> target_place, plB64 -> target_radius, plB68 -> target_rider, pl01C -> course_ways, pl028 -> own_ways, plBDB -> hits_left, plB90 -> step_sound_frame, plA9E -> upper_turn, plBCA -> ground_echo, pl06C -> body_light_red, pl06D -> body_light_green, pl06E -> body_light_blue, pl070 -> body_shade_red, pl071 -> body_shade_green, pl072 -> body_shade_blue
- save/new_progress.c: unk00 -> mark, unk08 -> checksum, unk0C -> money, unk51 -> ending_scene_due, unk52 -> cleared_rest
- sound/placed_sounds.c: D_006B6410 -> placed_sounds_bank_file_end
- system/first_scene.c: race_code_rom -> random_overlay_rom_end, course_shared_file_1 -> first_letters_file_end, RiderSetState -> random_bss_end
- system/front_flow.c: unk11 -> board_designs, unk15 -> colors, unk1E -> slot, unk1F -> no_coins, unk20 -> no_shops, unk23 -> scene, unk25 -> after_ending
- system/model_files.c: D_003F2980 -> rider_shared_pictures_file_end, D_0040A930 -> course_rider_pictures_3_end, course_rider_pictures_2 -> course_rider_pictures_1_end, course_rider_pictures_3 -> course_rider_pictures_2_end
- system/rumble_pak.c: unk1C -> cleared_at_start
- system/scene_run.c: unk1A -> mark
- system/scenes.c: unk1A -> mark
- system/video_threads.c: s32 -> OSEvent
- weapon/coin_thief.c: unk44 -> corners / never_used, unk46 -> cleared_at_start
- weapon/dropped_coins.c: number_letters_file -> coin_file_end
- weapon/dropped_items.c: shots_and_items_small_file -> shots_and_items_large_file_end, padBD8 -> just_given
- weapon/haunting_ghost.c: unk44 -> corners
- weapon/item_box.c: unk2C -> more_pictures, padBD8 -> just_given
- weapon/lying_items.c: shots_and_items_small_file -> shots_and_items_large_file_end, padBD8 -> just_given
- weapon/rider_effects.c: unk18 -> course_things_pictures / width, unk2C -> targets / more_pictures, unk10 -> image, unk14 -> palette, unk19 -> height, unk30 -> matrix, pl1F0 -> chest_x, pl1F4 -> chest_y, pl1F8 -> chest_z
- weapon/worn_engines.c: unk2C -> targets / more_pictures
- weapon/worn_model.c: unk2C -> targets / more_pictures
