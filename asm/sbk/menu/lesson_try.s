# The lessons that are tried: nine runs, one after another, with the player on
# pad one. After each the player goes on, tries again or leaves. lesson_tried is
# the lesson, 1 to 9.

.set noreorder
.set noat
.set nomacro

# @routine 8003FFD0 LessonTryStart
# WHAT IT DOES: Starts the tried lessons at the first.
# HOW: Sets lesson_tried and goes on to LessonTryNext.
# Entry: nothing. Exit: lesson_tried is 1.
.section .text.LessonTryStart, "ax", @progbits
.globl LessonTryStart
LessonTryStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x1
    lui $at, %hi(lesson_tried)
    lui $a0, %hi(LessonTryNext)
    sb $t6, %lo(lesson_tried)($at)
    addiu $a0, $a0, %lo(LessonTryNext)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80040004 LessonTryNext
# WHAT IT DOES: Lets a frame pass before the next lesson is set up.
# HOW: Goes on to LessonTryInit.
# Entry: nothing. Exit: nothing.
.section .text.LessonTryNext, "ax", @progbits
.globl LessonTryNext
LessonTryNext:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(LessonTryInit)
    addiu $a0, $a0, %lo(LessonTryInit)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004002C LessonTryInit
# WHAT IT DOES: Sets a tried lesson up in a small window, its text under it.
# HOW: Lessons 1 to 6 are on course 0, the rest on course 9. The player is alone but in
#   lessons 7 and 8, which have all four riders.
# Entry: nothing. Exit: the race's globals are set, scene_signal is 1, the screen is dark.
# @table 800E10F0 LessonTryInit_table1
# @table 800E1108 LessonTryInit_table2
.section .text.LessonTryInit, "ax", @progbits
.globl LessonTryInit
LessonTryInit:
    lui $a0, %hi(lesson_tried)
    lbu $a0, %lo(lesson_tried)($a0)
    addiu $sp, $sp, -0x28
    addiu $t6, $a0, -0x1
    sltiu $at, $t6, 0x6
    beq $at, $zero, 2f
     sw $ra, 0x24($sp)
    sll $t6, $t6, 2
    lui $at, %hi(LessonTryInit_table1)
    addu $at, $at, $t6
    lw $t6, %lo(LessonTryInit_table1)($at)
    nop
    jr $t6
     nop
1:
    lui $at, %hi(course)
    b 3f
     sh $zero, %lo(course)($at)
2:
    li $t7, 0x9
    lui $at, %hi(course)
    sh $t7, %lo(course)($at)
3:
    lui $at, %hi(race_paused)
    sb $zero, %lo(race_paused)($at)
    lui $at, %hi(replay_on)
    sb $zero, %lo(replay_on)($at)
    lui $at, %hi(result_kind)
    sb $zero, %lo(result_kind)($at)
    lui $at, %hi(opening_scene_on)
    sb $zero, %lo(opening_scene_on)($at)
    lui $at, %hi(lesson_shown)
    sb $zero, %lo(lesson_shown)($at)
    lui $at, %hi(menu_mode)
    sb $zero, %lo(menu_mode)($at)
    lui $at, %hi(skill_game)
    lui $v0, %hi(riders)
    sb $zero, %lo(skill_game)($at)
    addiu $v0, $v0, %lo(riders)
    li $v1, 0x1
    li $a2, 0x3
    li $a1, 0x1
    li $t8, 0x2
    li $t9, 0x5
    li $t0, 0x6
    li $t1, 0x7
    li $t2, 0x2
    li $t3, 0x3
    sb $zero, 0x4($v0)
    sb $v1, 0x610($v0)
    sb $v1, 0xC1C($v0)
    sb $v1, 0x1228($v0)
    sb $zero, 0x10($v0)
    sb $v1, 0x61C($v0)
    sb $t8, 0xC28($v0)
    sb $a2, 0x1234($v0)
    sb $zero, 0x11($v0)
    sb $zero, 0x61D($v0)
    sb $zero, 0xC29($v0)
    sb $zero, 0x1235($v0)
    sb $a2, 0x12($v0)
    sb $t9, 0x61E($v0)
    sb $t0, 0xC2A($v0)
    sb $t1, 0x1236($v0)
    sb $zero, 0x17($v0)
    sb $a1, 0x623($v0)
    sb $t2, 0xC2F($v0)
    sb $t3, 0x123B($v0)
    lui $at, %hi(player_count)
    sb $v1, %lo(player_count)($at)
    addiu $t4, $a0, -0x1
    sltiu $at, $t4, 0x9
    beq $at, $zero, 5f
     sll $t4, $t4, 2
    lui $at, %hi(LessonTryInit_table2)
    addu $at, $at, $t4
    lw $t4, %lo(LessonTryInit_table2)($at)
    nop
    jr $t4
     nop
4:
    sb $a1, 0x13($v0)
    sb $zero, 0x61F($v0)
    sb $zero, 0xC2B($v0)
    sb $zero, 0x1237($v0)
    lui $at, %hi(rider_count)
    b 6f
     sb $a1, %lo(rider_count)($at)
5:
    sb $a1, 0x13($v0)
    sb $a1, 0x61F($v0)
    sb $a1, 0xC2B($v0)
    sb $a1, 0x1237($v0)
    li $t5, 0x4
    lui $at, %hi(rider_count)
    sb $t5, %lo(rider_count)($at)
6:
    li $t6, 0x5
    lui $at, %hi(lap_count)
    sh $t6, %lo(lap_count)($at)
    lui $at, %hi(lift_turn_next)
    li $t7, 0x64
    sh $t7, %lo(lift_turn_next)($at)
    jal ObjectListInit
     move $a0, $a1
    lui $at, %hi(riders+0x15)
    sb $zero, %lo(riders+0x15)($at)
    lui $at, %hi(riders+0x16)
    sb $zero, %lo(riders+0x16)($at)
    lui $at, %hi(riders+0x14)
    sb $zero, %lo(riders+0x14)($at)
    lui $at, %hi(riders+0x621)
    sb $zero, %lo(riders+0x621)($at)
    lui $at, %hi(riders+0x622)
    sb $zero, %lo(riders+0x622)($at)
    lui $at, %hi(riders+0x620)
    sb $zero, %lo(riders+0x620)($at)
    lui $at, %hi(riders+0xC2D)
    sb $zero, %lo(riders+0xC2D)($at)
    lui $at, %hi(riders+0xC2E)
    sb $zero, %lo(riders+0xC2E)($at)
    lui $at, %hi(riders+0xC2C)
    sb $zero, %lo(riders+0xC2C)($at)
    lui $at, %hi(riders+0x1239)
    sb $zero, %lo(riders+0x1239)($at)
    lui $at, %hi(riders+0x123A)
    sb $zero, %lo(riders+0x123A)($at)
    lui $at, %hi(riders+0x1238)
    jal CourseLoadFiles
     sb $zero, %lo(riders+0x1238)($at)
    jal CourseLoadRiders
     nop
    jal CameraResetAll
     nop
    jal ViewsReset
     nop
    li $t8, 0x1
    lui $at, %hi(camera_shown)
    sb $t8, %lo(camera_shown)($at)
    lui $at, %hi(draw_wait_length)
    jal RidersSetUp
     sb $zero, %lo(draw_wait_length)($at)
    jal PanelInit
     nop
    lui $at, %hi(D_800E112C)
    lwc1 $f4, %lo(D_800E112C)($at)       # 2.28571439f
    li $t9, 0x78
    li $t0, 0x140
    li $t1, 0x8C
    sw $t1, 0x18($sp)
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x50
    li $a3, 0x108
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    li $t2, 0x1
    lui $at, %hi(camera_shown)
    sb $t2, %lo(camera_shown)($at)
    lui $at, %hi(draw_wait_length)
    jal CourseMakeObjects
     sb $zero, %lo(draw_wait_length)($at)
    li $t3, 0xFF
    lui $at, %hi(screen_dark)
    sh $t3, %lo(screen_dark)($at)
    lui $at, %hi(rumble_on)
    sb $zero, %lo(rumble_on)($at)
    lui $at, %hi(scene_signal)
    li $t4, 0x1
    lui $a0, 0x59                        # 0x00590000
    lui $a1, 0x5A                        # 0x005A0000
    sw $t4, %lo(scene_signal)($at)
    addiu $a1, $a1, -0x7590
    addiu $a0, $a0, 0x3D10
    jal FileLoadPacked
     li $a2, 0x29
    lui $a0, 0x61                        # 0x00610000
    lui $a1, 0x61                        # 0x00610000
    addiu $a1, $a1, -0x670
    addiu $a0, $a0, -0xE60
    jal FileLoadPacked
     li $a2, 0x2A
    lui $at, %hi(menu_answer)
    lui $a0, %hi(LessonTextInit)
    sb $zero, %lo(menu_answer)($at)
    addiu $a0, $a0, %lo(LessonTextInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(LessonNameInit)
    addiu $a0, $a0, %lo(LessonNameInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $a0, %hi(CornerMarksInit)
    addiu $a0, $a0, %lo(CornerMarksInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(LessonTryFadeIn)
    addiu $a0, $a0, %lo(LessonTryFadeIn)
    jal TaskSetStep
     move $a1, $zero
    jal SongPlay
     li $a0, 0x7
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop
.section .rodata.LessonTryInit_table1, "a", @progbits
LessonTryInit_table1:
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
.section .rodata.LessonTryInit_table2, "a", @progbits
LessonTryInit_table2:
    .word 4b
    .word 4b
    .word 4b
    .word 4b
    .word 4b
    .word 4b
    .word 5b
    .word 5b
    .word 4b

# @routine 80040360 LessonTryFadeIn
# WHAT IT DOES: Fades the lesson's window in.
# HOW: Takes 16 off the fade each frame, goes on to LessonTryText when it falls below 0.
#   The race runs meanwhile.
# Entry: nothing. Exit: nothing.
.section .text.LessonTryFadeIn, "ax", @progbits
.globl LessonTryFadeIn
LessonTryFadeIn:
    lui $v0, %hi(screen_dark)
    addiu $v0, $v0, %lo(screen_dark)
    lh $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, -0x10
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    sw $ra, 0x14($sp)
    bgez $t8, 1f
     lui $a0, %hi(LessonTryText)
    sh $zero, 0x0($v0)
    addiu $a0, $a0, %lo(LessonTryText)
    jal TaskSetStep
     move $a1, $zero
1:
    jal RidersStep
     nop
    jal ObjectsRunFirstHalf
     li $a0, 0x63
    jal RidersFinishFrame
     nop
    jal ObjectsRunSecondHalf
     nop
    jal CameraRunAll
     nop
    lw $ra, 0x14($sp)
    li $t9, 0x80
    lui $at, %hi(first_view_fade)
    sh $t9, %lo(first_view_fade)($at)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800403D8 LessonTryText
# WHAT IT DOES: Runs the lesson in its window until its text has been read.
# HOW: The text's object sets menu_answer; then the music fades and LessonTryOpen opens
#   the window.
# Entry: nothing. Exit: nothing.
.section .text.LessonTryText, "ax", @progbits
.globl LessonTryText
LessonTryText:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal RidersStep
     nop
    jal ObjectsRunFirstHalf
     li $a0, 0x63
    jal RidersFinishFrame
     nop
    jal ObjectsRunSecondHalf
     nop
    jal CameraRunAll
     nop
    lui $t6, %hi(menu_answer)
    lbu $t6, %lo(menu_answer)($t6)
    lui $t7, %hi(current_task)
    beq $t6, $zero, 1f
     li $a0, 0x20
    lw $t7, %lo(current_task)($t7)
    jal SongStop
     sw $zero, 0x18($t7)
    lui $a0, %hi(LessonTryOpen)
    addiu $a0, $a0, %lo(LessonTryOpen)
    jal TaskSetStep
     move $a1, $zero
1:
    lw $ra, 0x14($sp)
    li $t8, 0x80
    lui $at, %hi(first_view_fade)
    sh $t8, %lo(first_view_fade)($at)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80040450 LessonTryOpen
# WHAT IT DOES: Opens the lesson's window to the full screen in 16 frames.
# HOW: Moves the view's middle, size and aspect in a straight line from the window's to
#   the screen's; at the end sets the screen's own, starts tune 15 and goes on to
#   LessonTryRun.
# Entry: nothing. Exit: nothing.
.section .text.LessonTryOpen, "ax", @progbits
.globl LessonTryOpen
LessonTryOpen:
    lui $t3, %hi(current_task)
    addiu $t3, $t3, %lo(current_task)
    lw $v1, 0x0($t3)
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    lw $t6, 0x18($v1)
    mtc1 $zero, $f16
    addiu $t7, $t6, 0x1
    sw $t7, 0x18($v1)
    lw $t8, 0x0($t3)
    move $a0, $zero
    lw $v0, 0x18($t8)
    li $a1, 0xA0
    sll $t0, $v0, 2
    subu $t0, $t0, $v0
    sll $t0, $t0, 3
    sll $a2, $v0, 2
    bgez $t0, 1f
     sra $t9, $t0, 4
    addiu $at, $t0, 0xF
    sra $t9, $at, 4
1:
    addu $a2, $a2, $v0
    sll $a2, $a2, 3
    sll $t1, $v0, 2
    subu $t1, $t1, $v0
    sll $t1, $t1, 2
    sll $t2, $v0, 2
    subu $t1, $t1, $v0
    subu $t2, $t2, $v0
    addiu $t0, $t9, 0x108
    sll $t1, $t1, 3
    sll $t2, $t2, 3
    addu $t2, $t2, $v0
    sll $t2, $t2, 2
    mtc1 $v0, $f4
    sll $t4, $t0, 16
    cvt.d.w $f6, $f4
    sra $t5, $t4, 16
    move $t0, $t5
    bgez $a2, 2f
     sra $t6, $a2, 4
    addiu $at, $a2, 0xF
    sra $t6, $at, 4
2:
    addiu $a2, $t6, 0x50
    sll $t7, $a2, 16
    sra $t8, $t7, 16
    move $a2, $t8
    bgez $t1, 3f
     sra $t9, $t1, 4
    addiu $at, $t1, 0xF
    sra $t9, $at, 4
3:
    addiu $t1, $t9, 0x78
    sll $t4, $t1, 16
    sra $t5, $t4, 16
    move $t1, $t5
    bgez $t2, 4f
     sra $t6, $t2, 4
    addiu $at, $t2, 0xF
    sra $t6, $at, 4
4:
    lui $at, %hi(D_800E1134)
    lwc1 $f9, %lo(D_800E1130)($at)       # -1.86309516f
    lwc1 $f8, %lo(D_800E1134)($at)       # -1.32298476e-20f
    lui $at, 0x4030                      # 2.75f
    mul.d $f10, $f6, $f8
    mtc1 $at, $f17
    lui $at, %hi(D_800E113C)
    lwc1 $f5, %lo(D_800E1138)($at)       # 2.03571415f
    lwc1 $f4, %lo(D_800E113C)($at)       # -6.34694932e-28f
    div.d $f18, $f10, $f16
    addiu $t2, $t6, 0x8C
    sll $t7, $t2, 16
    sra $t8, $t7, 16
    li $t9, 0x140
    sw $t9, 0x14($sp)
    sw $t8, 0x18($sp)
    sw $t1, 0x10($sp)
    andi $a3, $t0, 0xFFFF
    add.d $f6, $f18, $f4
    cvt.s.d $f0, $f6
    jal ViewOpen
     swc1 $f0, 0x1C($sp)
    lui $t4, %hi(current_task)
    lw $t4, %lo(current_task)($t4)
    li $at, 0x10
    lw $t5, 0x18($t4)
    nop
    bne $t5, $at, 5f
     nop
    jal SongPlay
     li $a0, 0xF
    lui $at, %hi(D_800E1140)
    lwc1 $f8, %lo(D_800E1140)($at)       # 1.33333337f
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
     swc1 $f8, 0x1C($sp)
    lui $a0, %hi(LessonTryRun)
    addiu $a0, $a0, %lo(LessonTryRun)
    jal TaskSetStep
     move $a1, $zero
5:
    jal RidersStep
     nop
    jal ObjectsRunFirstHalf
     li $a0, 0x63
    jal RidersFinishFrame
     nop
    jal ObjectsRunSecondHalf
     nop
    jal CameraRunAll
     nop
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80040638 LessonTryRun
# WHAT IT DOES: Runs the lesson until the player comes to its end.
# HOW: Each lesson ends at a place on the course: when the player's path_piece is the
#   lesson's number the music fades and LessonTryDim stops the run.
# Entry: nothing. Exit: scene_signal is 0.
# @table 800E1144 LessonTryRun_table
.section .text.LessonTryRun, "ax", @progbits
.globl LessonTryRun
LessonTryRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $at, %hi(scene_signal)
    jal RidersStep
     sw $zero, %lo(scene_signal)($at)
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
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    lui $t7, %hi(lesson_tried)
    sw $zero, 0x18($t6)
    lbu $t7, %lo(lesson_tried)($t7)
    nop
    addiu $t8, $t7, -0x1
    sltiu $at, $t8, 0x9
    beq $at, $zero, 6f
     sll $t8, $t8, 2
    lui $at, %hi(LessonTryRun_table)
    addu $at, $at, $t8
    lw $t8, %lo(LessonTryRun_table)($at)
    nop
    jr $t8
     nop
1:
    lui $t9, %hi(riders+0x502)
    lh $t9, %lo(riders+0x502)($t9)
    li $at, 0x50
    bne $t9, $at, 6f
     lui $a0, %hi(LessonTryDim)
    addiu $a0, $a0, %lo(LessonTryDim)
    jal TaskSetStep
     move $a1, $zero
    jal SongStop
     li $a0, 0x40
    b 7f
     lw $ra, 0x14($sp)
2:
    lui $t0, %hi(riders+0x502)
    lh $t0, %lo(riders+0x502)($t0)
    li $at, 0x9C
    bne $t0, $at, 6f
     lui $a0, %hi(LessonTryDim)
    addiu $a0, $a0, %lo(LessonTryDim)
    jal TaskSetStep
     move $a1, $zero
    jal SongStop
     li $a0, 0x40
    b 7f
     lw $ra, 0x14($sp)
3:
    lui $t1, %hi(riders+0x502)
    lh $t1, %lo(riders+0x502)($t1)
    li $at, 0xB4
    bne $t1, $at, 6f
     lui $a0, %hi(LessonTryDim)
    addiu $a0, $a0, %lo(LessonTryDim)
    jal TaskSetStep
     move $a1, $zero
    jal SongStop
     li $a0, 0x40
    b 7f
     lw $ra, 0x14($sp)
4:
    lui $t2, %hi(riders+0x502)
    lh $t2, %lo(riders+0x502)($t2)
    li $at, 0x16
    bne $t2, $at, 6f
     lui $a0, %hi(LessonTryDim)
    addiu $a0, $a0, %lo(LessonTryDim)
    jal TaskSetStep
     move $a1, $zero
    jal SongStop
     li $a0, 0x40
    b 7f
     lw $ra, 0x14($sp)
5:
    lui $t3, %hi(riders+0x502)
    lh $t3, %lo(riders+0x502)($t3)
    li $at, 0x36
    bne $t3, $at, 6f
     lui $a0, %hi(LessonTryDim)
    addiu $a0, $a0, %lo(LessonTryDim)
    jal TaskSetStep
     move $a1, $zero
    jal SongStop
     li $a0, 0x40
6:
    lw $ra, 0x14($sp)
7:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.LessonTryRun_table, "a", @progbits
LessonTryRun_table:
    .word 1b
    .word 2b
    .word 2b
    .word 2b
    .word 2b
    .word 3b
    .word 4b
    .word 4b
    .word 5b

# @routine 800407AC LessonTryDim
# WHAT IT DOES: Holds the riders and dims the lesson's view in 8 frames.
# HOW: race_paused holds the riders. At full dimming makes the object that asks what to
#   do next.
# Entry: nothing. Exit: menu_answer is 0, no answer yet.
.section .text.LessonTryDim, "ax", @progbits
.globl LessonTryDim
LessonTryDim:
    li $t6, 0x1
    lui $at, %hi(race_paused)
    addiu $sp, $sp, -0x18
    sb $t6, %lo(race_paused)($at)
    sw $ra, 0x14($sp)
    lui $at, %hi(menu_answer)
    jal RidersStep
     sb $zero, %lo(menu_answer)($at)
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
    lui $a0, %hi(current_task)
    addiu $a0, $a0, %lo(current_task)
    lw $v0, 0x0($a0)
    li $at, 0x80
    lw $t7, 0x18($v0)
    move $a1, $zero
    addiu $t8, $t7, 0x10
    sw $t8, 0x18($v0)
    lw $t9, 0x0($a0)
    lui $a0, %hi(LessonAnswersInit)
    lw $v1, 0x18($t9)
    addiu $a0, $a0, %lo(LessonAnswersInit)
    bne $v1, $at, 1f
     lw $ra, 0x14($sp)
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(LessonTryAsk)
    addiu $a0, $a0, %lo(LessonTryAsk)
    jal TaskSetStep
     move $a1, $zero
    lui $t0, %hi(current_task)
    lw $t0, %lo(current_task)($t0)
    nop
    lw $v1, 0x18($t0)
    nop
    lw $ra, 0x14($sp)
1:
    lui $at, %hi(first_view_fade)
    sh $v1, %lo(first_view_fade)($at)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004086C LessonTryAsk
# WHAT IT DOES: Keeps the held lesson on the screen until the player has answered.
# HOW: The question's object sets menu_answer; then LessonTryFadeOut fades out.
# Entry: nothing. Exit: nothing.
.section .text.LessonTryAsk, "ax", @progbits
.globl LessonTryAsk
LessonTryAsk:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x1
    lui $at, %hi(race_paused)
    jal RidersStep
     sb $t6, %lo(race_paused)($at)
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
    lui $t8, %hi(menu_answer)
    lbu $t8, %lo(menu_answer)($t8)
    li $t7, 0x80
    lui $at, %hi(first_view_fade)
    beq $t8, $zero, 1f
     sh $t7, %lo(first_view_fade)($at)
    lui $a0, %hi(LessonTryFadeOut)
    addiu $a0, $a0, %lo(LessonTryFadeOut)
    jal TaskSetStep
     move $a1, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800408E4 LessonTryFadeOut
# WHAT IT DOES: Fades the held lesson out.
# HOW: Adds 16 to the fade each frame; from 255 on asks for the screen to be given up
#   and goes on to LessonTryAnswer.
# Entry: nothing. Exit: nothing.
.section .text.LessonTryFadeOut, "ax", @progbits
.globl LessonTryFadeOut
LessonTryFadeOut:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x1
    lui $at, %hi(race_paused)
    jal RidersStep
     sb $t6, %lo(race_paused)($at)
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
    lui $v0, %hi(screen_dark)
    li $t7, 0x80
    lui $at, %hi(first_view_fade)
    addiu $v0, $v0, %lo(screen_dark)
    sh $t7, %lo(first_view_fade)($at)
    lh $t8, 0x0($v0)
    lui $a0, %hi(LessonTryAnswer)
    addiu $t9, $t8, 0x10
    sh $t9, 0x0($v0)
    lh $t0, 0x0($v0)
    li $t1, 0x1
    slti $at, $t0, 0xFF
    bne $at, $zero, 1f
     addiu $a0, $a0, %lo(LessonTryAnswer)
    lui $at, %hi(drawing_off)
    sb $t1, %lo(drawing_off)($at)
    jal TaskSetStep
     move $a1, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004097C LessonTryAnswer
# WHAT IT DOES: Does what the player answered after a lesson.
# HOW: Waits until frames_free is 2, gives the loaded files back, then sets the next
#   lesson up, the same one, or leaves by LessonTryLeave.
# Entry: nothing. Exit: lesson_tried is the lesson to come.
.section .text.LessonTryAnswer, "ax", @progbits
.globl LessonTryAnswer
LessonTryAnswer:
    lui $t6, %hi(frames_free)
    lbu $t6, %lo(frames_free)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x2
    bne $t6, $at, 4f
     sw $ra, 0x14($sp)
    jal SoundsSilence
     nop
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    lui $v0, %hi(menu_answer)
    lbu $v0, %lo(menu_answer)($v0)
    sb $zero, %lo(draw_wait_length)($at)
    li $at, 0x1
    bne $v0, $at, 2f
     lui $v1, %hi(lesson_tried)
    addiu $v1, $v1, %lo(lesson_tried)
    lbu $v0, 0x0($v1)
    lui $a0, %hi(LessonTryNext)
    slti $at, $v0, 0x9
    beq $at, $zero, 1f
     addiu $a0, $a0, %lo(LessonTryNext)
    addiu $t7, $v0, 0x1
    sb $t7, 0x0($v1)
1:
    jal TaskSetStep
     move $a1, $zero
    lui $v0, %hi(menu_answer)
    lbu $v0, %lo(menu_answer)($v0)
    nop
2:
    li $at, 0x2
    bne $v0, $at, 3f
     lui $a0, %hi(LessonTryInit)
    addiu $a0, $a0, %lo(LessonTryInit)
    jal TaskSetStep
     move $a1, $zero
    lui $v0, %hi(menu_answer)
    lbu $v0, %lo(menu_answer)($v0)
    nop
3:
    li $at, 0x3
    bne $v0, $at, 4f
     lui $a0, %hi(LessonTryLeave)
    addiu $a0, $a0, %lo(LessonTryLeave)
    jal TaskSetStep
     move $a1, $zero
4:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80040A48 LessonTryLeave
# WHAT IT DOES: Leaves the tried lessons; after the last one a closing text is shown
#   first.
# HOW: Any other lesson goes straight to LessonTryEnd. The last loads the text's
#   pictures and makes its object.
# Entry: nothing. Exit: nothing.
.section .text.LessonTryLeave, "ax", @progbits
.globl LessonTryLeave
LessonTryLeave:
    lui $t6, %hi(lesson_tried)
    lbu $t6, %lo(lesson_tried)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x9
    beq $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(LessonTryEnd)
    addiu $a0, $a0, %lo(LessonTryEnd)
    jal TaskSetStep
     move $a1, $zero
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, 0x59                        # 0x00590000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x7590
    addiu $a0, $a0, 0x3D10
    jal FileLoadPacked
     li $a2, 0x29
    lui $a0, 0x61                        # 0x00610000
    lui $a1, 0x61                        # 0x00610000
    addiu $a1, $a1, -0x670
    addiu $a0, $a0, -0xE60
    jal FileLoadPacked
     li $a2, 0x2A
    lui $at, %hi(menu_answer)
    sb $zero, %lo(menu_answer)($at)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    lui $at, %hi(screen_dark)
    li $t7, 0xFF
    jal ViewsReset
     sh $t7, %lo(screen_dark)($at)
    jal ObjectListInit
     move $a0, $zero
    lui $a0, %hi(LessonTextEndInit)
    addiu $a0, $a0, %lo(LessonTextEndInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(LessonCloseFadeIn)
    addiu $a0, $a0, %lo(LessonCloseFadeIn)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80040B04 LessonCloseFadeIn
# WHAT IT DOES: Fades the closing text in.
# HOW: Takes 16 off the fade each frame; at 0 goes on to LessonCloseText.
# Entry: nothing. Exit: nothing.
.section .text.LessonCloseFadeIn, "ax", @progbits
.globl LessonCloseFadeIn
LessonCloseFadeIn:
    lui $v0, %hi(screen_dark)
    addiu $v0, $v0, %lo(screen_dark)
    lh $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, -0x10
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    sw $ra, 0x14($sp)
    bgtz $t8, 1f
     lui $a0, %hi(LessonCloseText)
    sh $zero, 0x0($v0)
    addiu $a0, $a0, %lo(LessonCloseText)
    jal TaskSetStep
     move $a1, $zero
1:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80040B54 LessonCloseText
# WHAT IT DOES: Shows the closing text until it has been read.
# HOW: Its object sets menu_answer.
# Entry: nothing. Exit: nothing.
.section .text.LessonCloseText, "ax", @progbits
.globl LessonCloseText
LessonCloseText:
    lui $t6, %hi(menu_answer)
    lbu $t6, %lo(menu_answer)($t6)
    addiu $sp, $sp, -0x18
    beq $t6, $zero, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(LessonCloseFadeOut)
    addiu $a0, $a0, %lo(LessonCloseFadeOut)
    jal TaskSetStep
     move $a1, $zero
1:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80040B90 LessonCloseFadeOut
# WHAT IT DOES: Fades the closing text out.
# HOW: Adds 16 to the fade each frame; once dark asks for the screen to be given up and
#   goes on to LessonCloseEnd.
# Entry: nothing. Exit: nothing.
.section .text.LessonCloseFadeOut, "ax", @progbits
.globl LessonCloseFadeOut
LessonCloseFadeOut:
    lui $v0, %hi(screen_dark)
    addiu $v0, $v0, %lo(screen_dark)
    lh $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, 0x10
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    sw $ra, 0x14($sp)
    slti $at, $t8, 0xFF
    bne $at, $zero, 1f
     li $t9, 0xFF
    sh $t9, 0x0($v0)
    li $t0, 0x1
    lui $at, %hi(drawing_off)
    lui $a0, %hi(LessonCloseEnd)
    sb $t0, %lo(drawing_off)($at)
    addiu $a0, $a0, %lo(LessonCloseEnd)
    jal TaskSetStep
     move $a1, $zero
1:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80040BF4 LessonCloseEnd
# WHAT IT DOES: Clears up after the closing text.
# HOW: Waits until frames_free is 2 and gives the loaded files back.
# Entry: nothing. Exit: nothing.
.section .text.LessonCloseEnd, "ax", @progbits
.globl LessonCloseEnd
LessonCloseEnd:
    lui $t6, %hi(frames_free)
    lbu $t6, %lo(frames_free)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x2
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    lui $a0, %hi(LessonTryEnd)
    sb $zero, %lo(draw_wait_length)($at)
    addiu $a0, $a0, %lo(LessonTryEnd)
    jal TaskSetStep
     move $a1, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80040C44 LessonTryEnd
# WHAT IT DOES: Ends the tried lessons.
# HOW: Wakes the task that waits for this one and ends its own.
# Entry: nothing. Exit: scene_signal is 0.
.section .text.LessonTryEnd, "ax", @progbits
.globl LessonTryEnd
LessonTryEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $at, %hi(scene_signal)
    sw $zero, %lo(scene_signal)($at)
    jal TaskResume
     li $a0, 0x3
    jal TaskEnd
     li $a0, 0x4
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
