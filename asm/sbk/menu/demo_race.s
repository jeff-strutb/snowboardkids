# The race the title shows when nobody plays: one of five recorded races, each
# in turn, faded in and out, until its time is up or START is pressed.

.set noreorder
.set noat
.set nomacro

# @routine 8003E600 DemoRaceInit
# WHAT IT DOES: Sets the title's next recorded race up.
# HOW: Takes the course, the mode, the riders and the place of the recorded
#   inputs from demo_races, loads everything a race needs, makes one view or
#   four, and goes on to DemoRaceWait. Each rider follows recorded inputs
#   (run_playing is 5).
# Entry: nothing. Exit: the race's globals are set, the screen is dark.
.section .text.DemoRaceInit, "ax", @progbits
.globl DemoRaceInit
DemoRaceInit:
    lui $t6, %hi(demo_index)
    lbu $t6, %lo(demo_index)($t6)
    lui $t8, %hi(demo_races)
    addiu $t8, $t8, %lo(demo_races)
    sll $t7, $t6, 4
    addu $v1, $t7, $t8
    lbu $t9, 0x0($v1)
    lui $at, %hi(course)
    sh $t9, %lo(course)($at)
    lui $at, %hi(race_paused)
    sb $zero, %lo(race_paused)($at)
    lui $at, %hi(replay_on)
    sb $zero, %lo(replay_on)($at)
    lui $at, %hi(result_kind)
    sb $zero, %lo(result_kind)($at)
    lui $at, %hi(opening_scene_on)
    sb $zero, %lo(opening_scene_on)($at)
    lui $at, %hi(lesson_tried)
    sb $zero, %lo(lesson_tried)($at)
    lui $at, %hi(lesson_shown)
    sb $zero, %lo(lesson_shown)($at)
    lbu $t0, 0x1($v1)
    lui $at, %hi(menu_mode)
    sb $t0, %lo(menu_mode)($at)
    lbu $t1, 0x2($v1)
    addiu $sp, $sp, -0x30
    sw $ra, 0x2C($sp)
    lui $at, %hi(skill_game)
    sw $s0, 0x28($sp)
    jal RandomRestart
     sb $t1, %lo(skill_game)($at)
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    sb $zero, 0x4($v0)
    sb $zero, 0x610($v0)
    sb $zero, 0xC1C($v0)
    sb $zero, 0x1228($v0)
    lui $t2, %hi(demo_index)
    lbu $t2, %lo(demo_index)($t2)
    lui $t4, %hi(demo_races)
    addiu $t4, $t4, %lo(demo_races)
    sll $t3, $t2, 4
    addu $v1, $t3, $t4
    li $a0, 0x6
    lbu $t5, 0xC($v1)
    lbu $t6, 0xD($v1)
    lbu $t7, 0xE($v1)
    lbu $t8, 0xF($v1)
    li $a2, 0x1
    li $a3, 0x4
    li $t9, 0x2
    li $t0, 0x3
    sb $a0, 0x11($v0)
    sb $a0, 0x61D($v0)
    sb $a0, 0xC29($v0)
    sb $a0, 0x1235($v0)
    sb $a2, 0x12($v0)
    sb $t9, 0x61E($v0)
    sb $t0, 0xC2A($v0)
    sb $a3, 0x1236($v0)
    lui $a1, %hi(menu_mode)
    sb $t5, 0x10($v0)
    sb $t6, 0x61C($v0)
    sb $t7, 0xC28($v0)
    sb $t8, 0x1234($v0)
    lbu $a1, %lo(menu_mode)($a1)
    li $t2, 0x2
    bne $a1, $zero, 1f
     li $t3, 0x64
    li $s0, 0x1
    sb $s0, 0x13($v0)
    sb $s0, 0x61F($v0)
    sb $s0, 0xC2B($v0)
    sb $s0, 0x1237($v0)
    li $t1, 0x4
    lui $at, %hi(rider_count)
    sb $t1, %lo(rider_count)($at)
    lui $at, %hi(player_count)
    b 2f
     sb $a3, %lo(player_count)($at)
1:
    li $s0, 0x1
    sb $s0, 0x13($v0)
    sb $zero, 0x61F($v0)
    sb $zero, 0xC2B($v0)
    sb $zero, 0x1237($v0)
    lui $at, %hi(rider_count)
    sb $s0, %lo(rider_count)($at)
    lui $at, %hi(player_count)
    sb $a2, %lo(player_count)($at)
2:
    lui $at, %hi(lap_count)
    sh $t2, %lo(lap_count)($at)
    lui $at, %hi(lift_turn_next)
    bne $a1, $zero, 3f
     sh $t3, %lo(lift_turn_next)($at)
    jal ObjectListInit
     move $a0, $s0
    b 4f
     nop
3:
    jal ObjectListInit
     li $a0, 0x2
4:
    lui $at, %hi(riders+0x15)
    sb $zero, %lo(riders+0x15)($at)
    lui $at, %hi(riders+0x14)
    sb $zero, %lo(riders+0x14)($at)
    lui $at, %hi(riders+0x16)
    li $t4, 0x5
    sb $t4, %lo(riders+0x16)($at)
    lui $at, %hi(riders+0x621)
    sb $zero, %lo(riders+0x621)($at)
    lui $at, %hi(riders+0x620)
    sb $zero, %lo(riders+0x620)($at)
    lui $at, %hi(riders+0x622)
    li $t5, 0x5
    sb $t5, %lo(riders+0x622)($at)
    lui $at, %hi(riders+0xC2D)
    sb $zero, %lo(riders+0xC2D)($at)
    lui $at, %hi(riders+0xC2C)
    sb $zero, %lo(riders+0xC2C)($at)
    lui $at, %hi(riders+0xC2E)
    li $t6, 0x5
    sb $t6, %lo(riders+0xC2E)($at)
    lui $at, %hi(riders+0x1239)
    sb $zero, %lo(riders+0x1239)($at)
    lui $t8, %hi(demo_index)
    lbu $t8, %lo(demo_index)($t8)
    lui $at, %hi(riders+0x1238)
    sb $zero, %lo(riders+0x1238)($at)
    lui $t0, %hi(demo_races)
    lui $at, %hi(riders+0x123A)
    li $t7, 0x5
    addiu $t0, $t0, %lo(demo_races)
    sll $t9, $t8, 4
    sb $t7, %lo(riders+0x123A)($at)
    addu $v1, $t9, $t0
    lw $a0, 0x4($v1)
    lw $a1, 0x8($v1)
    jal FileLoadPacked
     li $a2, 0x2B
    jal CourseLoadFiles
     nop
    jal CourseLoadRiders
     nop
    lui $at, %hi(scene_signal)
    jal CameraResetAll
     sw $zero, %lo(scene_signal)($at)
    jal ViewsReset
     nop
    lui $at, %hi(camera_shown)
    sb $s0, %lo(camera_shown)($at)
    lui $at, %hi(draw_wait_length)
    jal RidersSetUp
     sb $zero, %lo(draw_wait_length)($at)
    lui $t1, %hi(demo_index)
    lbu $t1, %lo(demo_index)($t1)
    lui $t3, %hi(demo_races+0x3)
    sll $t2, $t1, 4
    addu $t3, $t3, $t2
    lbu $t3, %lo(demo_races+0x3)($t3)
    li $t4, 0x1
    bne $t3, $zero, 5f
     lui $at, %hi(player_count)
    sb $t4, %lo(player_count)($at)
5:
    jal PanelInit
     nop
    lui $t5, %hi(player_count)
    lbu $t5, %lo(player_count)($t5)
    move $a0, $zero
    bne $s0, $t5, 6f
     li $a1, 0x57
    lui $at, %hi(D_800E10A0)
    lwc1 $f4, %lo(D_800E10A0)($at)       # 1.33333337f
    li $t6, 0xD0
    li $t7, 0x140
    li $t8, 0xF0
    sw $t8, 0x18($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lui $at, %hi(camera_shown)
    sb $s0, %lo(camera_shown)($at)
    lui $at, %hi(draw_wait_length)
    b 7f
     sb $zero, %lo(draw_wait_length)($at)
6:
    lui $at, %hi(D_800E10A4)
    lwc1 $f6, %lo(D_800E10A4)($at)       # 1.33333337f
    li $t9, 0x68
    li $t0, 0xA0
    li $t1, 0x78
    sw $t1, 0x18($sp)
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    li $a2, 0x43
    li $a3, 0x90
    jal ViewOpen
     swc1 $f6, 0x1C($sp)
    lui $at, %hi(D_800E10A8)
    lwc1 $f8, %lo(D_800E10A8)($at)       # 1.33333337f
    li $t2, 0x68
    li $t3, 0xA0
    li $t4, 0x78
    sw $t4, 0x18($sp)
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    move $a0, $s0
    li $a1, 0x57
    li $a2, 0xAD
    li $a3, 0x90
    jal ViewOpen
     swc1 $f8, 0x1C($sp)
    lui $at, %hi(D_800E10AC)
    lwc1 $f10, %lo(D_800E10AC)($at)      # 1.33333337f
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
     swc1 $f10, 0x1C($sp)
    lui $at, %hi(D_800E10B0)
    lwc1 $f16, %lo(D_800E10B0)($at)      # 1.33333337f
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
     swc1 $f16, 0x1C($sp)
    lui $v0, %hi(cameras)
    addiu $v0, $v0, %lo(cameras)
    sb $s0, 0xAC($v0)
    sb $s0, 0x15C($v0)
    sb $s0, 0x20C($v0)
    sb $s0, 0x2BC($v0)
    li $t1, 0x1
    lui $at, %hi(draw_wait_length)
    sb $t1, %lo(draw_wait_length)($at)
7:
    lui $t2, %hi(menu_mode)
    lbu $t2, %lo(menu_mode)($t2)
    li $t3, 0x4
    bne $t2, $zero, 8f
     lui $at, %hi(player_count)
    sb $t3, %lo(player_count)($at)
8:
    jal CourseMakeObjects
     nop
    lui $a0, %hi(DemoRaceWait)
    addiu $a0, $a0, %lo(DemoRaceWait)
    jal TaskSetStep
     move $a1, $zero
    li $t4, 0xFF
    lui $at, %hi(screen_dark)
    sh $t4, %lo(screen_dark)($at)
    lui $v0, %hi(current_task)
    lui $at, %hi(rumble_on)
    addiu $v0, $v0, %lo(current_task)
    sb $zero, %lo(rumble_on)($at)
    lw $t6, 0x0($v0)
    li $t5, 0x384
    sw $t5, 0x18($t6)
    lw $t7, 0x0($v0)
    li $t9, 0x14
    sw $zero, 0x1C($t7)
    lw $t8, 0x0($v0)
    nop
    sw $zero, 0x20($t8)
    lw $t0, 0x0($v0)
    nop
    sw $t9, 0x24($t0)
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8003EA78 DemoRaceWait
# WHAT IT DOES: Holds the recorded race back for 20 frames, then starts it with
#   the course's music.
# HOW: Counts the task's wait down; at 0 starts the music, makes the title's
#   caption object and goes on to DemoRaceRun.
# Entry: nothing. Exit: nothing.
.section .text.DemoRaceWait, "ax", @progbits
.globl DemoRaceWait
DemoRaceWait:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $v0, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $t6, 0x24($v0)
    nop
    addiu $t7, $t6, -0x1
    sw $t7, 0x24($v0)
    lw $t8, 0x0($v1)
    nop
    lw $t9, 0x24($t8)
    nop
    bne $t9, $zero, 1f
     lw $ra, 0x14($sp)
    jal SongPlayForCourse
     nop
    lui $a0, %hi(StartPromptUpdate)
    addiu $a0, $a0, %lo(StartPromptUpdate)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(DemoRaceRun)
    addiu $a0, $a0, %lo(DemoRaceRun)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003EAF0 DemoRaceRun
# WHAT IT DOES: One frame of the recorded race.
# HOW: Fades in, runs the riders, the objects and the views, and counts the
#   time down. At 0 it fades out slowly, on START four times as fast; once dark
#   it asks for the screen to be given up and goes on to DemoRaceEnd.
# Entry: nothing. Exit: screen_dark is the fade, 255 dark.
.section .text.DemoRaceRun, "ax", @progbits
.globl DemoRaceRun
DemoRaceRun:
    addiu $sp, $sp, -0x20
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $t7, 0x1C($t6)
    lui $s0, %hi(screen_dark)
    bne $t7, $zero, 1f
     addiu $s0, $s0, %lo(screen_dark)
    lh $t8, 0x0($s0)
    nop
    addiu $t9, $t8, -0x10
    sh $t9, 0x0($s0)
    lh $t0, 0x0($s0)
    nop
    bgez $t0, 1f
     nop
    sh $zero, 0x0($s0)
1:
    lui $s0, %hi(screen_dark)
    jal RidersStep
     addiu $s0, $s0, %lo(screen_dark)
    jal ObjectsRunFirstHalf
     li $a0, 0x63
    jal RidersFinishFrame
     nop
    jal ObjectsRunSecondHalf
     nop
    jal CameraRunAll
     nop
    jal PanelStep
     nop
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    nop
    lw $a0, 0x18($v0)
    nop
    beq $a0, $zero, 2f
     addiu $t1, $a0, -0x1
    sw $t1, 0x18($v0)
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    nop
    lw $v1, 0x1C($v0)
    b 3f
     nop
2:
    lw $v1, 0x1C($v0)
    li $t2, 0x4
    bne $v1, $zero, 3f
     li $a0, 0x78
    jal SongStop
     sw $t2, 0x1C($v0)
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    nop
    lw $v1, 0x1C($v0)
    nop
3:
    lui $t3, %hi(buttons_pressed)
    lw $t3, %lo(buttons_pressed)($t3)
    nop
    andi $t4, $t3, 0x1000
    beq $t4, $zero, 4f
     nop
    bne $v1, $zero, 4f
     li $t5, 0x10
    sw $t5, 0x1C($v0)
    jal SongStop
     li $a0, 0x1E
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    nop
    lw $v1, 0x1C($v0)
    nop
4:
    beq $v1, $zero, 5f
     lui $at, %hi(screen_fades_white)
    li $v1, 0x1
    sb $v1, %lo(screen_fades_white)($at)
    lh $t6, 0x0($s0)
    lw $t7, 0x1C($v0)
    lui $a0, %hi(DemoRaceEnd)
    addu $t8, $t6, $t7
    sh $t8, 0x0($s0)
    lh $t9, 0x0($s0)
    li $t0, 0xFF
    slti $at, $t9, 0xFF
    bne $at, $zero, 5f
     addiu $a0, $a0, %lo(DemoRaceEnd)
    sh $t0, 0x0($s0)
    lui $at, %hi(drawing_off)
    sb $v1, %lo(drawing_off)($at)
    jal TaskSetStep
     move $a1, $zero
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003EC6C DemoRaceEnd
# WHAT IT DOES: Ends the recorded race and picks the one for the next time.
# HOW: Waits until frames_free is 2, steps demo_index round the five races, gives
#   the loaded files back, wakes the task that waits for this one and ends.
# Entry: nothing. Exit: demo_index is the next race, scene_signal is 0.
.section .text.DemoRaceEnd, "ax", @progbits
.globl DemoRaceEnd
DemoRaceEnd:
    lui $t6, %hi(frames_free)
    lbu $t6, %lo(frames_free)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x2
    bne $t6, $at, 2f
     sw $ra, 0x14($sp)
    lui $v0, %hi(demo_index)
    addiu $v0, $v0, %lo(demo_index)
    lbu $t7, 0x0($v0)
    nop
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFF
    slti $at, $t9, 0x5
    bne $at, $zero, 1f
     sb $t8, 0x0($v0)
    sb $zero, 0x0($v0)
1:
    lui $at, %hi(rumble_on)
    sb $zero, %lo(rumble_on)($at)
    lui $at, %hi(replay_on)
    jal DataSlotsFreeScene
     sb $zero, %lo(replay_on)($at)
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    jal SoundsSilence
     sb $zero, %lo(draw_wait_length)($at)
    lui $at, %hi(scene_signal)
    sw $zero, %lo(scene_signal)($at)
    jal TaskResume
     li $a0, 0x3
    jal TaskEnd
     li $a0, 0x4
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
