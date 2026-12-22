# The start of a race: who rides, how many, the screen's views, and the first
# look at the course before the start.

.set noreorder
.set noat
.set nomacro

# @routine 80073988 RaceInit
# WHAT IT DOES: Sets a race up: the riders, the memory for a time trial, the
#   views, and goes on to the first look at the course or right to the start.
# HOW: The players keep what they chose; for the others it goes down the
#   course's list of riders and takes each one no player has. The list has no
#   end: it relies on finding enough. On a time trial it takes memory to record
#   the run in, and when a run is kept for the course a second rider rides it.
# Entry: the course, the players and the kind of race in their globals. Exit:
#   nothing.
# @table 800E15F4 RaceInit_table
.section .text.RaceInit, "ax", @progbits
.globl RaceInit
RaceInit:
    lui $at, %hi(race_paused)
    sb $zero, %lo(race_paused)($at)
    lui $at, %hi(pause_choice)
    sb $zero, %lo(pause_choice)($at)
    lui $at, %hi(replay_on)
    sb $zero, %lo(replay_on)($at)
    lui $at, %hi(result_kind)
    sb $zero, %lo(result_kind)($at)
    lui $at, %hi(opening_scene_on)
    sb $zero, %lo(opening_scene_on)($at)
    lui $at, %hi(lesson_tried)
    sb $zero, %lo(lesson_tried)($at)
    lui $at, %hi(lesson_shown)
    addiu $sp, $sp, -0x48
    sb $zero, %lo(lesson_shown)($at)
    sw $ra, 0x24($sp)
    lui $at, %hi(last_course_won)
    jal SoundsSilence
     sb $zero, %lo(last_course_won)($at)
    jal SongStop
     move $a0, $zero
    lui $t1, %hi(riders)
    addiu $t1, $t1, %lo(riders)
    li $t5, 0x1
    sb $t5, 0x4($t1)
    sb $t5, 0x610($t1)
    sb $t5, 0xC1C($t1)
    sb $t5, 0x1228($t1)
    lui $v1, %hi(course)
    lh $v1, %lo(course)($v1)
    lui $v0, %hi(computer_fire_chances)
    addu $v0, $v0, $v1
    lbu $v0, %lo(computer_fire_chances)($v0)
    lui $t0, %hi(player_count)
    sb $v0, 0x1A($t1)
    sb $v0, 0x626($t1)
    sb $v0, 0xC32($t1)
    sb $v0, 0x123E($t1)
    sb $v0, 0x1B($t1)
    sb $v0, 0x627($t1)
    sb $v0, 0xC33($t1)
    sb $v0, 0x123F($t1)
    lbu $t0, %lo(player_count)($t0)
    li $t4, 0x1
    beq $t4, $t0, 1f
     li $t6, 0x2
    sb $zero, 0x1A($t1)
    sb $zero, 0x626($t1)
    sb $zero, 0xC32($t1)
    sb $zero, 0x123E($t1)
    sb $zero, 0x1B($t1)
    sb $zero, 0x627($t1)
    sb $zero, 0xC33($t1)
    sb $zero, 0x123F($t1)
1:
    li $t7, 0x3
    sb $zero, 0x17($t1)
    sb $t4, 0x623($t1)
    sb $t6, 0xC2F($t1)
    blez $t0, 3f
     sb $t7, 0x123B($t1)
    sll $t9, $t0, 2
    subu $t9, $t9, $t0
    sll $t9, $t9, 5
    addu $t9, $t9, $t0
    sll $t9, $t9, 2
    subu $t9, $t9, $t0
    lui $t8, %hi(riders)
    addiu $a3, $t8, %lo(riders)
    sll $t9, $t9, 2
    addu $v0, $t9, $a3
2:
    addiu $a3, $a3, 0x60C
    sltu $at, $a3, $v0
    bne $at, $zero, 2b
     sb $zero, -0x608($a3)
3:
    lbu $t6, 0x5($t1)
    lbu $t7, 0x611($t1)
    lbu $t9, 0xC1D($t1)
    lbu $t8, 0x1229($t1)
    sb $t6, 0x10($t1)
    sb $t7, 0x61C($t1)
    sb $t9, 0xC28($t1)
    sb $t8, 0x1234($t1)
    lbu $t6, 0x6($t1)
    lbu $t7, 0x612($t1)
    lbu $t9, 0xC1E($t1)
    lbu $t8, 0x122A($t1)
    sb $t6, 0x11($t1)
    sb $t7, 0x61D($t1)
    sb $t9, 0xC29($t1)
    sb $t8, 0x1235($t1)
    lbu $t6, 0x7($t1)
    lbu $t7, 0x613($t1)
    lbu $t9, 0xC1F($t1)
    lbu $t8, 0x122B($t1)
    slti $at, $t0, 0x4
    sb $t6, 0x12($t1)
    sb $t7, 0x61E($t1)
    sb $t9, 0xC2A($t1)
    beq $at, $zero, 11f
     sb $t8, 0x1236($t1)
    sll $t6, $t0, 2
    subu $t6, $t6, $t0
    sll $t6, $t6, 5
    addu $t6, $t6, $t0
    sll $t6, $t6, 2
    sll $v0, $v1, 2
    lui $t2, %hi(computer_boards)
    addu $t2, $t2, $v0
    subu $t6, $t6, $t0
    lui $t7, %hi(computer_characters)
    addiu $t7, $t7, %lo(computer_characters)
    sll $t6, $t6, 2
    lui $t3, %hi(frame_counter)
    lw $t2, %lo(computer_boards)($t2)
    addiu $t3, $t3, %lo(frame_counter)
    addu $a3, $t1, $t6
    addu $a2, $v0, $t7
4:
    li $a0, 0x1
5:
    lbu $t9, 0x0($a2)
    addiu $a2, $a2, 0x1
    blez $t0, 8f
     sb $t9, 0x10($a3)
    sll $t6, $t0, 2
    subu $t6, $t6, $t0
    sll $t6, $t6, 5
    addu $t6, $t6, $t0
    sll $t6, $t6, 2
    subu $t6, $t6, $t0
    lui $t8, %hi(riders)
    addiu $v0, $t8, %lo(riders)
    sll $t6, $t6, 2
    addu $v1, $t6, $v0
    andi $a1, $t9, 0xFF
6:
    lbu $t7, 0x10($v0)
    addiu $v0, $v0, 0x60C
    bne $a1, $t7, 7f
     sltu $at, $v0, $v1
    move $a0, $zero
7:
    bne $at, $zero, 6b
     nop
8:
    beq $a0, $zero, 9f
     nop
    lbu $a1, 0x10($a3)
    b 10f
     sll $t9, $a1, 1
9:
    b 5b
     li $a0, 0x1
10:
    addu $v0, $t9, $t2
    lbu $t6, 0x0($v0)
    addiu $a3, $a3, 0x60C
    sb $t6, -0x5FB($a3)
    lbu $t8, 0x1($v0)
    sltu $at, $a3, $t3
    bne $at, $zero, 4b
     sb $t8, -0x5FA($a3)
11:
    lui $t7, %hi(menu_mode)
    lbu $t7, %lo(menu_mode)($t7)
    nop
    bne $t7, $zero, 12f
     nop
    sb $t4, 0x13($t1)
    sb $t4, 0x61F($t1)
    sb $t4, 0xC2B($t1)
    sb $t4, 0x1237($t1)
    li $t9, 0x4
    lui $at, %hi(rider_count)
    sb $t9, %lo(rider_count)($at)
    lui $at, %hi(lift_turn_next)
    li $t6, 0x64
    sh $t6, %lo(lift_turn_next)($at)
    jal ObjectListInit
     move $a0, $t4
    b 13f
     nop
12:
    sb $t4, 0x13($t1)
    sb $zero, 0x61F($t1)
    sb $zero, 0xC2B($t1)
    sb $zero, 0x1237($t1)
    lui $at, %hi(rider_count)
    sb $t4, %lo(rider_count)($at)
    lui $at, %hi(lap_count)
    sh $t4, %lo(lap_count)($at)
    lui $at, %hi(lift_turn_next)
    li $t8, 0x64
    sh $t8, %lo(lift_turn_next)($at)
    jal ObjectListInit
     li $a0, 0x2
13:
    lui $a3, %hi(riders)
    lui $v0, %hi(frame_counter)
    addiu $v0, $v0, %lo(frame_counter)
    addiu $a3, $a3, %lo(riders)
14:
    addiu $a3, $a3, 0x60C
    sltu $at, $a3, $v0
    sb $zero, -0x5F7($a3)
    sb $zero, -0x5F6($a3)
    bne $at, $zero, 14b
     sb $zero, -0x5F8($a3)
    lui $t7, %hi(menu_mode)
    lbu $t7, %lo(menu_mode)($t7)
    li $at, 0x2
    bne $t7, $at, 26f
     nop
    jal ReplayMomentsInit
     nop
    lui $t1, %hi(riders)
    addiu $t1, $t1, %lo(riders)
    li $t9, 0x1
    sb $t9, 0x15($t1)
    jal MemoryTake
     li $a0, 0x34CC
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x56($v1)
    lh $a0, 0x56($v1)
    jal MemoryAddress
     nop
    li $t6, 0x1
    sw $zero, 0x0($v0)
    sb $t6, 0x8($v0)
    lui $t8, %hi(course)
    lh $t8, %lo(course)($t8)
    lui $t1, %hi(riders)
    addiu $t1, $t1, %lo(riders)
    sb $t8, 0x9($v0)
    lbu $t7, 0x10($t1)
    move $a1, $zero
    sb $t7, 0xA($v0)
    lbu $t9, 0x11($t1)
    move $v1, $v0
    sb $t9, 0xB($v0)
    lbu $t6, 0x12($t1)
    li $a0, 0x1194
    sb $t6, 0xC($v0)
15:
    addiu $a1, $a1, 0x4
    sb $zero, 0xE($v1)
    sb $zero, 0x11A2($v1)
    sb $zero, 0x2336($v1)
    sb $zero, 0xF($v1)
    sb $zero, 0x11A3($v1)
    sb $zero, 0x2337($v1)
    sb $zero, 0x10($v1)
    sb $zero, 0x11A4($v1)
    sb $zero, 0x2338($v1)
    addiu $v1, $v1, 0x4
    sb $zero, 0x9($v1)
    sb $zero, 0x119D($v1)
    bne $a1, $a0, 15b
     sb $zero, 0x2331($v1)
    lui $v1, %hi(course)
    lh $v1, %lo(course)($v1)
    nop
    sltiu $at, $v1, 0xA
    beq $at, $zero, 25f
     sll $t8, $v1, 2
    lui $at, %hi(RaceInit_table)
    addu $at, $at, $t8
    lw $t8, %lo(RaceInit_table)($at)
    nop
    jr $t8
     nop
16:
    lui $t7, %hi(save_records+0x232)
    addiu $t7, $t7, %lo(save_records+0x232)
    b 25f
     sw $t7, 0x28($sp)
17:
    lui $t9, %hi(save_records+0x236)
    addiu $t9, $t9, %lo(save_records+0x236)
    b 25f
     sw $t9, 0x28($sp)
18:
    lui $t6, %hi(save_records+0x23A)
    addiu $t6, $t6, %lo(save_records+0x23A)
    b 25f
     sw $t6, 0x28($sp)
19:
    lui $t8, %hi(save_records+0x23E)
    addiu $t8, $t8, %lo(save_records+0x23E)
    b 25f
     sw $t8, 0x28($sp)
20:
    lui $t7, %hi(save_records+0x242)
    addiu $t7, $t7, %lo(save_records+0x242)
    b 25f
     sw $t7, 0x28($sp)
21:
    lui $t9, %hi(save_records+0x246)
    addiu $t9, $t9, %lo(save_records+0x246)
    b 25f
     sw $t9, 0x28($sp)
22:
    lui $t6, %hi(save_records+0x24A)
    addiu $t6, $t6, %lo(save_records+0x24A)
    b 25f
     sw $t6, 0x28($sp)
23:
    lui $t8, %hi(save_records+0x24E)
    addiu $t8, $t8, %lo(save_records+0x24E)
    b 25f
     sw $t8, 0x28($sp)
24:
    lui $t7, %hi(save_records+0x252)
    addiu $t7, $t7, %lo(save_records+0x252)
    sw $t7, 0x28($sp)
25:
    li $at, 0x7
    beq $v1, $at, 26f
     nop
    lw $t9, 0x28($sp)
    nop
    lhu $t6, 0x0($t9)
    nop
    beq $t6, $zero, 26f
     nop
    jal MemoryTake
     li $a0, 0x34CC
    lui $at, %hi(pak_run_tape)
    jal BestRunUnpack
     sh $v0, %lo(pak_run_tape)($at)
    lui $a0, %hi(pak_run_tape)
    lh $a0, %lo(pak_run_tape)($a0)
    jal MemoryAddress
     nop
    lb $t8, 0x8($v0)
    lui $t1, %hi(riders)
    beq $t8, $zero, 26f
     addiu $t1, $t1, %lo(riders)
    sw $zero, 0x0($v0)
    li $t7, 0x1
    li $t9, 0x1
    li $t6, 0x1
    sb $t7, 0x61F($t1)
    sb $zero, 0x610($t1)
    sb $t9, 0x620($t1)
    sb $t6, 0x622($t1)
    lb $t8, 0xA($v0)
    lui $at, %hi(riders+0x61C)
    sb $t8, %lo(riders+0x61C)($at)
    lb $t7, 0xB($v0)
    lui $at, %hi(riders+0x61D)
    sb $t7, %lo(riders+0x61D)($at)
    lb $t9, 0xC($v0)
    lui $at, %hi(riders+0x61E)
    sb $t9, %lo(riders+0x61E)($at)
    lui $at, %hi(rider_count)
    li $t6, 0x2
    sb $t6, %lo(rider_count)($at)
26:
    jal CourseLoadFiles
     nop
    jal CourseLoadRiders
     nop
    li $t8, 0x1
    lui $at, %hi(scene_signal)
    jal CameraResetAll
     sw $t8, %lo(scene_signal)($at)
    jal ViewsReset
     nop
    lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    li $at, 0x6
    beq $t7, $at, 27f
     move $a0, $zero
    lui $at, %hi(D_800E161C)
    lwc1 $f4, %lo(D_800E161C)($at)       # 1.33333337f
    li $t9, 0xD0
    li $t6, 0x140
    li $t8, 0xF0
    sw $t8, 0x18($sp)
    sw $t6, 0x14($sp)
    sw $t9, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    b 28f
     li $t8, 0x1
27:
    lui $at, %hi(D_800E1620)
    lwc1 $f6, %lo(D_800E1620)($at)       # 1.33333337f
    li $t7, 0xD0
    li $t9, 0x140
    li $t6, 0xF0
    sw $t6, 0x18($sp)
    sw $t9, 0x14($sp)
    sw $t7, 0x10($sp)
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpenNear
     swc1 $f6, 0x1C($sp)
    li $t8, 0x1
28:
    lui $at, %hi(camera_shown)
    sb $t8, %lo(camera_shown)($at)
    lui $at, %hi(draw_wait_length)
    jal RidersSetUp
     sb $zero, %lo(draw_wait_length)($at)
    jal PanelInit
     nop
    jal CourseMakeObjects
     nop
    li $t7, 0xFF
    lui $at, %hi(screen_dark)
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    sh $t7, %lo(screen_dark)($at)
    li $at, 0x2
    bne $v0, $at, 29f
     li $t9, 0x1
    jal RandomRestartCourse
     nop
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    nop
    li $t9, 0x1
29:
    lui $at, %hi(rumble_on)
    bne $v0, $zero, 30f
     sb $t9, %lo(rumble_on)($at)
    lui $v0, %hi(current_task)
    addiu $v0, $v0, %lo(current_task)
    lw $t6, 0x0($v0)
    li $t7, 0x1E
    sw $zero, 0x18($t6)
    lw $t8, 0x0($v0)
    lui $a0, %hi(CourseSignInit)
    sw $zero, 0x1C($t8)
    lw $t9, 0x0($v0)
    addiu $a0, $a0, %lo(CourseSignInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMake
     sw $t7, 0x20($t9)
    lui $a0, %hi(RaceFadeIn)
    addiu $a0, $a0, %lo(RaceFadeIn)
    jal TaskSetStep
     move $a1, $zero
    b 31f
     nop
30:
    lui $a0, %hi(StartSignsInit)
    addiu $a0, $a0, %lo(StartSignsInit)
    li $a1, 0x6
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(StartSignalInit)
    addiu $a0, $a0, %lo(StartSignalInit)
    li $a1, 0x6
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(RaceWaitStart)
    addiu $a0, $a0, %lo(RaceWaitStart)
    jal TaskSetStep
     move $a1, $zero
31:
    lui $t6, %hi(player_count)
    lbu $t6, %lo(player_count)($t6)
    move $a1, $zero
    blez $t6, 33f
     andi $a0, $a1, 0xFFFF
32:
    jal RumbleFind
     sw $a1, 0x44($sp)
    lw $a1, 0x44($sp)
    lui $t8, %hi(player_count)
    lbu $t8, %lo(player_count)($t8)
    addiu $a1, $a1, 0x1
    slt $at, $a1, $t8
    bne $at, $zero, 32b
     andi $a0, $a1, 0xFFFF
33:
    jal MemoryNothing
     nop
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop
.section .rodata.RaceInit_table, "a", @progbits
RaceInit_table:
    .word 16b
    .word 17b
    .word 18b
    .word 19b
    .word 20b
    .word 21b
    .word 22b
    .word 25b
    .word 23b
    .word 24b

# @routine 800740C0 RaceFadeIn
# WHAT IT DOES: Fades the course in and holds it for a while.
# HOW: When it is light it counts 30 frames down, then changes the camera,
#   starts the song and goes on to RaceOpenViews.
# Entry: nothing. Exit: nothing.
.section .text.RaceFadeIn, "ax", @progbits
.globl RaceFadeIn
RaceFadeIn:
    lui $v1, %hi(screen_dark)
    addiu $v1, $v1, %lo(screen_dark)
    lh $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, -0x8
    sh $t7, 0x0($v1)
    lh $t8, 0x0($v1)
    sw $ra, 0x14($sp)
    bgez $t8, 1f
     lui $t1, %hi(current_task)
    sh $zero, 0x0($v1)
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    nop
    lw $t9, 0x20($v0)
    nop
    addiu $t0, $t9, -0x1
    sw $t0, 0x20($v0)
1:
    lw $t1, %lo(current_task)($t1)
    move $a0, $zero
    lw $t2, 0x20($t1)
    nop
    bne $t2, $zero, 2f
     nop
    jal CameraSetMode
     li $a1, 0x1E
    jal SongPlay
     li $a0, 0x5
    lui $a0, %hi(RaceOpenViews)
    addiu $a0, $a0, %lo(RaceOpenViews)
    jal TaskSetStep
     move $a1, $zero
2:
    jal RaceFrameOutside
     nop
    lw $ra, 0x14($sp)
    li $t3, 0xFF
    lui $at, %hi(first_view_fade)
    sh $t3, %lo(first_view_fade)($at)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80074160 RaceOpenViews
# WHAT IT DOES: Looks at the course for 50 frames, darkens, and opens a view
#   for every player.
# HOW: One player has the whole screen, two a half each, three and four a
#   quarter each. The seventh course has views that see less far.
# Entry: nothing. Exit: nothing.
.section .text.RaceOpenViews, "ax", @progbits
.globl RaceOpenViews
RaceOpenViews:
    lui $v1, %hi(current_task)
    lw $v1, %lo(current_task)($v1)
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    lw $a0, 0x1C($v1)
    lui $v0, %hi(screen_dark)
    slti $at, $a0, 0x32
    bne $at, $zero, 14f
     addiu $v0, $v0, %lo(screen_dark)
    lui $v0, %hi(screen_dark)
    li $t6, 0x1
    lui $at, %hi(screen_fades_white)
    addiu $v0, $v0, %lo(screen_dark)
    sb $t6, %lo(screen_fades_white)($at)
    lh $t7, 0x0($v0)
    move $a0, $zero
    addiu $t8, $t7, 0x16
    sh $t8, 0x0($v0)
    lh $t9, 0x0($v0)
    nop
    slti $at, $t9, 0x100
    bne $at, $zero, 15f
     nop
    jal CameraSetMode
     li $a1, 0x1
    lui $v0, %hi(screen_dark)
    addiu $v0, $v0, %lo(screen_dark)
    li $t0, 0xFF
    lui $a0, %hi(StartSignsInit)
    sh $t0, 0x0($v0)
    addiu $a0, $a0, %lo(StartSignsInit)
    li $a1, 0x6
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(StartSignalInit)
    addiu $a0, $a0, %lo(StartSignalInit)
    li $a1, 0x6
    jal ObjectMake
     li $a2, 0x64
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    li $at, 0x1
    beq $v0, $at, 1f
     lui $t1, %hi(course)
    li $at, 0x2
    beq $v0, $at, 4f
     li $at, 0x3
    beq $v0, $at, 7f
     li $at, 0x4
    beq $v0, $at, 10f
     nop
    b 13f
     nop
1:
    lh $t1, %lo(course)($t1)
    li $at, 0x6
    beq $t1, $at, 2f
     move $a0, $zero
    lui $at, %hi(D_800E1624)
    lwc1 $f4, %lo(D_800E1624)($at)       # 1.33333337f
    li $t2, 0xD0
    li $t3, 0x140
    li $t4, 0xF0
    sw $t4, 0x18($sp)
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    b 3f
     nop
2:
    lui $at, %hi(D_800E1628)
    lwc1 $f6, %lo(D_800E1628)($at)       # 1.33333337f
    li $t5, 0xD0
    li $t6, 0x140
    li $t7, 0xF0
    sw $t7, 0x18($sp)
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpenNear
     swc1 $f6, 0x1C($sp)
3:
    lui $v0, %hi(cameras)
    addiu $v0, $v0, %lo(cameras)
    li $t8, 0x1
    sb $t8, 0xAC($v0)
    lui $at, %hi(draw_wait_length)
    b 13f
     sb $zero, %lo(draw_wait_length)($at)
4:
    lui $t9, %hi(course)
    lh $t9, %lo(course)($t9)
    li $at, 0x6
    beq $t9, $at, 5f
     lui $at, %hi(D_800E162C)
    lwc1 $f8, %lo(D_800E162C)($at)       # 2.66666675f
    li $t0, 0x68
    li $t1, 0x140
    li $t2, 0x78
    sw $t2, 0x18($sp)
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x43
    li $a3, 0x120
    jal ViewOpen
     swc1 $f8, 0x1C($sp)
    lui $at, %hi(D_800E1630)
    lwc1 $f10, %lo(D_800E1630)($at)      # 2.66666675f
    li $t3, 0x68
    li $t4, 0x140
    li $t5, 0x78
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    li $a0, 0x1
    li $a1, 0xA0
    li $a2, 0xAD
    li $a3, 0x120
    jal ViewOpen
     swc1 $f10, 0x1C($sp)
    b 6f
     nop
5:
    lui $at, %hi(D_800E1634)
    lwc1 $f16, %lo(D_800E1634)($at)      # 2.66666675f
    li $t6, 0x68
    li $t7, 0x140
    li $t8, 0x78
    sw $t8, 0x18($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x43
    li $a3, 0x120
    jal ViewOpenNear
     swc1 $f16, 0x1C($sp)
    lui $at, %hi(D_800E1638)
    lwc1 $f18, %lo(D_800E1638)($at)      # 2.66666675f
    li $t9, 0x68
    li $t0, 0x140
    li $t1, 0x78
    sw $t1, 0x18($sp)
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    li $a0, 0x1
    li $a1, 0xA0
    li $a2, 0xAD
    li $a3, 0x120
    jal ViewOpenNear
     swc1 $f18, 0x1C($sp)
6:
    lui $v0, %hi(cameras)
    addiu $v0, $v0, %lo(cameras)
    li $t2, 0x1
    li $t3, 0x1
    sb $t2, 0xAC($v0)
    sb $t3, 0x15C($v0)
    li $t4, 0x1
    lui $at, %hi(draw_wait_length)
    b 13f
     sb $t4, %lo(draw_wait_length)($at)
7:
    lui $t5, %hi(course)
    lh $t5, %lo(course)($t5)
    li $at, 0x6
    beq $t5, $at, 8f
     lui $at, %hi(D_800E163C)
    lwc1 $f4, %lo(D_800E163C)($at)       # 1.33333337f
    li $t6, 0x68
    li $t7, 0xA0
    li $t8, 0x78
    sw $t8, 0x18($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    move $a0, $zero
    li $a1, 0x57
    li $a2, 0x43
    li $a3, 0x90
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lui $at, %hi(D_800E1640)
    lwc1 $f6, %lo(D_800E1640)($at)       # 1.33333337f
    li $t9, 0x68
    li $t0, 0xA0
    li $t1, 0x78
    sw $t1, 0x18($sp)
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    li $a0, 0x1
    li $a1, 0x57
    li $a2, 0xAD
    li $a3, 0x90
    jal ViewOpen
     swc1 $f6, 0x1C($sp)
    lui $at, %hi(D_800E1644)
    lwc1 $f8, %lo(D_800E1644)($at)       # 1.33333337f
    li $t2, 0x68
    li $t3, 0xA0
    li $t4, 0x78
    sw $t4, 0x18($sp)
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    li $a0, 0x2
    li $a1, 0xE9
    li $a2, 0x43
    li $a3, 0x90
    jal ViewOpen
     swc1 $f8, 0x1C($sp)
    b 9f
     nop
8:
    lui $at, %hi(D_800E1648)
    lwc1 $f10, %lo(D_800E1648)($at)      # 1.33333337f
    li $t5, 0x68
    li $t6, 0xA0
    li $t7, 0x78
    sw $t7, 0x18($sp)
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    move $a0, $zero
    li $a1, 0x57
    li $a2, 0x43
    li $a3, 0x90
    jal ViewOpenNear
     swc1 $f10, 0x1C($sp)
    lui $at, %hi(D_800E164C)
    lwc1 $f16, %lo(D_800E164C)($at)      # 1.33333337f
    li $t8, 0x68
    li $t9, 0xA0
    li $t0, 0x78
    sw $t0, 0x18($sp)
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    li $a0, 0x1
    li $a1, 0x57
    li $a2, 0xAD
    li $a3, 0x90
    jal ViewOpenNear
     swc1 $f16, 0x1C($sp)
    lui $at, %hi(D_800E1650)
    lwc1 $f18, %lo(D_800E1650)($at)      # 1.33333337f
    li $t1, 0x68
    li $t2, 0xA0
    li $t3, 0x78
    sw $t3, 0x18($sp)
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    li $a0, 0x2
    li $a1, 0xE9
    li $a2, 0x43
    li $a3, 0x90
    jal ViewOpenNear
     swc1 $f18, 0x1C($sp)
9:
    lui $v0, %hi(cameras)
    addiu $v0, $v0, %lo(cameras)
    li $t4, 0x1
    li $t5, 0x1
    li $t6, 0x1
    sb $t4, 0xAC($v0)
    sb $t5, 0x15C($v0)
    sb $t6, 0x20C($v0)
    li $t7, 0x1
    lui $at, %hi(draw_wait_length)
    b 13f
     sb $t7, %lo(draw_wait_length)($at)
10:
    lui $t8, %hi(course)
    lh $t8, %lo(course)($t8)
    li $at, 0x6
    beq $t8, $at, 11f
     lui $at, %hi(D_800E1654)
    lwc1 $f4, %lo(D_800E1654)($at)       # 1.33333337f
    li $t9, 0x68
    li $t0, 0xA0
    li $t1, 0x78
    sw $t1, 0x18($sp)
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    move $a0, $zero
    li $a1, 0x57
    li $a2, 0x43
    li $a3, 0x90
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lui $at, %hi(D_800E1658)
    lwc1 $f6, %lo(D_800E1658)($at)       # 1.33333337f
    li $t2, 0x68
    li $t3, 0xA0
    li $t4, 0x78
    sw $t4, 0x18($sp)
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    li $a0, 0x1
    li $a1, 0x57
    li $a2, 0xAD
    li $a3, 0x90
    jal ViewOpen
     swc1 $f6, 0x1C($sp)
    lui $at, %hi(D_800E165C)
    lwc1 $f8, %lo(D_800E165C)($at)       # 1.33333337f
    li $t5, 0x68
    li $t6, 0xA0
    li $t7, 0x78
    sw $t7, 0x18($sp)
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    li $a0, 0x2
    li $a1, 0xE9
    li $a2, 0x43
    li $a3, 0x90
    jal ViewOpen
     swc1 $f8, 0x1C($sp)
    lui $at, %hi(D_800E1660)
    lwc1 $f10, %lo(D_800E1660)($at)      # 1.33333337f
    li $t8, 0x68
    li $t9, 0xA0
    li $t0, 0x78
    sw $t0, 0x18($sp)
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    li $a0, 0x3
    li $a1, 0xE9
    li $a2, 0xAD
    li $a3, 0x90
    jal ViewOpen
     swc1 $f10, 0x1C($sp)
    b 12f
     nop
11:
    lui $at, %hi(D_800E1664)
    lwc1 $f16, %lo(D_800E1664)($at)      # 1.33333337f
    li $t1, 0x68
    li $t2, 0xA0
    li $t3, 0x78
    sw $t3, 0x18($sp)
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    move $a0, $zero
    li $a1, 0x57
    li $a2, 0x43
    li $a3, 0x90
    jal ViewOpenNear
     swc1 $f16, 0x1C($sp)
    lui $at, %hi(D_800E1668)
    lwc1 $f18, %lo(D_800E1668)($at)      # 1.33333337f
    li $t4, 0x68
    li $t5, 0xA0
    li $t6, 0x78
    sw $t6, 0x18($sp)
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    li $a0, 0x1
    li $a1, 0x57
    li $a2, 0xAD
    li $a3, 0x90
    jal ViewOpenNear
     swc1 $f18, 0x1C($sp)
    lui $at, %hi(D_800E166C)
    lwc1 $f4, %lo(D_800E166C)($at)       # 1.33333337f
    li $t7, 0x68
    li $t8, 0xA0
    li $t9, 0x78
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    li $a0, 0x2
    li $a1, 0xE9
    li $a2, 0x43
    li $a3, 0x90
    jal ViewOpenNear
     swc1 $f4, 0x1C($sp)
    lui $at, %hi(D_800E1670)
    lwc1 $f6, %lo(D_800E1670)($at)       # 1.33333337f
    li $t0, 0x68
    li $t1, 0xA0
    li $t2, 0x78
    sw $t2, 0x18($sp)
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    li $a0, 0x3
    li $a1, 0xE9
    li $a2, 0xAD
    li $a3, 0x90
    jal ViewOpenNear
     swc1 $f6, 0x1C($sp)
12:
    lui $v0, %hi(cameras)
    addiu $v0, $v0, %lo(cameras)
    li $v1, 0x1
    sb $v1, 0xAC($v0)
    sb $v1, 0x15C($v0)
    sb $v1, 0x20C($v0)
    sb $v1, 0x2BC($v0)
    li $t3, 0x1
    lui $at, %hi(draw_wait_length)
    sb $t3, %lo(draw_wait_length)($at)
13:
    lui $a0, %hi(RaceWaitStart)
    addiu $a0, $a0, %lo(RaceWaitStart)
    jal TaskSetStep
     move $a1, $zero
    b 15f
     nop
14:
    addiu $t4, $a0, 0x1
    sw $t4, 0x1C($v1)
    lh $t5, 0x0($v0)
    nop
    addiu $t6, $t5, -0x10
    sh $t6, 0x0($v0)
    lh $t7, 0x0($v0)
    nop
    bgez $t7, 15f
     nop
    sh $zero, 0x0($v0)
15:
    jal RaceFrameOutside
     nop
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop
