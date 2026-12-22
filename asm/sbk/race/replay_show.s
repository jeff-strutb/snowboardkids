# The replay after a time trial: the moments of the run, one after the other,
# cut to the music.

.set noreorder
.set noat
.set nomacro

# @routine 80077554 ReplayInit
# WHAT IT DOES: Sets the replay up, or leaves when there is nothing to show.
# HOW: Winds the run back, gives the race's pictures back, and sets up one
#   rider who rides the run again in a slightly smaller view.
# Entry: nothing. Exit: nothing.
.section .text.ReplayInit, "ax", @progbits
.globl ReplayInit
ReplayInit:
    lui $at, %hi(race_paused)
    sb $zero, %lo(race_paused)($at)
    lui $at, %hi(replay_on)
    li $t6, 0x1
    sb $t6, %lo(replay_on)($at)
    lui $v1, %hi(loaded_blocks)
    lui $at, %hi(result_kind)
    addiu $v1, $v1, %lo(loaded_blocks)
    addiu $sp, $sp, -0x40
    sb $zero, %lo(result_kind)($at)
    sw $ra, 0x24($sp)
    lh $a0, 0x56($v1)
    jal MemoryAddress
     nop
    sw $v0, 0x28($sp)
    lb $t7, 0x8($v0)
    li $t8, 0x1
    bne $t7, $zero, 1f
     lui $at, %hi(drawing_off)
    lui $a0, %hi(RaceEnd)
    sb $t8, %lo(drawing_off)($at)
    addiu $a0, $a0, %lo(RaceEnd)
    jal TaskSetStep
     move $a1, $zero
    b 15f
     lw $ra, 0x24($sp)
1:
    jal ReplayMomentsAny
     nop
    lui $v1, %hi(loaded_blocks)
    bne $v0, $zero, 2f
     addiu $v1, $v1, %lo(loaded_blocks)
    li $t9, 0x1
    lui $at, %hi(drawing_off)
    lui $a0, %hi(RaceEnd)
    sb $t9, %lo(drawing_off)($at)
    addiu $a0, $a0, %lo(RaceEnd)
    jal TaskSetStep
     move $a1, $zero
    b 15f
     lw $ra, 0x24($sp)
2:
    lw $t0, 0x28($sp)
    li $at, -0x1
    sw $zero, 0x0($t0)
    lh $a0, 0x42($v1)
    nop
    beq $a0, $at, 3f
     nop
    jal MemoryGive
     nop
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x42($v1)
3:
    lh $a0, 0x44($v1)
    li $at, -0x1
    beq $a0, $at, 4f
     nop
    jal MemoryGive
     nop
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x44($v1)
4:
    lh $a0, 0x46($v1)
    li $at, -0x1
    beq $a0, $at, 5f
     nop
    jal MemoryGive
     nop
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x46($v1)
5:
    lh $a0, 0x48($v1)
    li $at, -0x1
    beq $a0, $at, 6f
     nop
    jal MemoryGive
     nop
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x48($v1)
6:
    lh $a0, 0x4A($v1)
    li $at, -0x1
    beq $a0, $at, 7f
     nop
    jal MemoryGive
     nop
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x4A($v1)
7:
    lh $a0, 0x4C($v1)
    li $at, -0x1
    beq $a0, $at, 8f
     nop
    jal MemoryGive
     nop
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x4C($v1)
8:
    lh $a0, 0x4E($v1)
    li $at, -0x1
    beq $a0, $at, 9f
     nop
    jal MemoryGive
     nop
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x4E($v1)
9:
    lh $a0, 0x50($v1)
    li $at, -0x1
    beq $a0, $at, 10f
     nop
    jal MemoryGive
     nop
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x50($v1)
10:
    lh $a0, 0x3E($v1)
    li $at, -0x1
    beq $a0, $at, 11f
     lw $t1, 0x28($sp)
    jal MemoryGive
     nop
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x3E($v1)
    lw $t1, 0x28($sp)
11:
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    sw $zero, 0x0($t1)
    li $a1, 0x1
    li $v1, 0x1
    sb $zero, 0x4($v0)
    sb $a1, 0x610($v0)
    sb $a1, 0xC1C($v0)
    sb $a1, 0x1228($v0)
    sb $v1, 0x13($v0)
    sb $zero, 0x61F($v0)
    sb $zero, 0xC2B($v0)
    sb $zero, 0x1237($v0)
    lui $at, %hi(rider_count)
    sb $v1, %lo(rider_count)($at)
    lui $at, %hi(lap_count)
    sh $v1, %lo(lap_count)($at)
    lui $at, %hi(lift_turn_next)
    li $t2, 0x64
    sh $t2, %lo(lift_turn_next)($at)
    jal ObjectListInit
     li $a0, 0x2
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
    lui $v0, %hi(riders)
    sb $zero, %lo(riders+0x1238)($at)
    addiu $v0, $v0, %lo(riders)
    li $t3, 0x2
    sb $t3, 0x16($v0)
    lui $at, %hi(scene_signal)
    jal CameraResetAll
     sw $zero, %lo(scene_signal)($at)
    jal ViewsReset
     nop
    lui $t4, %hi(course)
    lh $t4, %lo(course)($t4)
    li $at, 0x6
    beq $t4, $at, 12f
     move $a0, $zero
    lui $at, %hi(D_800E16CC)
    lwc1 $f4, %lo(D_800E16CC)($at)       # 1.33333337f
    li $t5, 0xB0
    li $t6, 0x120
    li $t7, 0xD0
    sw $t7, 0x18($sp)
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x100
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    b 13f
     nop
12:
    lui $at, %hi(D_800E16D0)
    lwc1 $f6, %lo(D_800E16D0)($at)       # 1.33333337f
    li $t8, 0xB0
    li $t9, 0x120
    li $t0, 0xD0
    sw $t0, 0x18($sp)
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x100
    jal ViewOpenNear
     swc1 $f6, 0x1C($sp)
13:
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x5560
    addiu $a0, $a0, -0x7590
    jal FileLoadPacked
     li $a2, 0x29
    li $t1, 0x1
    lui $at, %hi(camera_shown)
    sb $t1, %lo(camera_shown)($at)
    lui $at, %hi(draw_wait_length)
    jal RandomRestartCourse
     sb $zero, %lo(draw_wait_length)($at)
    jal RidersSetUp
     nop
    jal PanelInit
     nop
    jal CourseMakeObjects
     nop
    li $t2, 0xFF
    lui $at, %hi(screen_dark)
    jal MemoryNothing
     sh $t2, %lo(screen_dark)($at)
    jal SongPlay
     move $a0, $zero
    lui $v0, %hi(current_task)
    addiu $v0, $v0, %lo(current_task)
    lw $t3, 0x0($v0)
    lui $a0, %hi(BlinkingMarkUpdate)
    sw $zero, 0x18($t3)
    lw $t4, 0x0($v0)
    addiu $a0, $a0, %lo(BlinkingMarkUpdate)
    li $a1, 0x6
    li $a2, 0x64
    jal ObjectMake
     sw $zero, 0x1C($t4)
    lui $t5, %hi(result_best)
    lb $t5, %lo(result_best)($t5)
    li $at, -0x1
    bne $t5, $at, 14f
     lui $a0, %hi(GhostNoticeUpdate)
    addiu $a0, $a0, %lo(GhostNoticeUpdate)
    li $a1, 0x6
    jal ObjectMake
     li $a2, 0x64
14:
    lui $a0, %hi(ReplayRun)
    addiu $a0, $a0, %lo(ReplayRun)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x24($sp)
15:
    addiu $sp, $sp, 0x40
    jr $ra
     nop

# @routine 8007797C ReplayRun
# WHAT IT DOES: Runs the replay: at each cut the next moment, until the last or
#   START.
# HOW: The cuts' frames are in a table, made for the song. It is dark up to the
#   first frame, and stands still while the race is paused.
# Entry: nothing. Exit: nothing.
.section .text.ReplayRun, "ax", @progbits
.globl ReplayRun
ReplayRun:
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    lw $t6, 0x1C($v0)
    lui $t8, %hi(replay_cuts)
    sll $t7, $t6, 1
    addu $t8, $t8, $t7
    lhu $t8, %lo(replay_cuts)($t8)
    lw $v1, 0x18($v0)
    nop
    bne $v1, $t8, 4f
     li $at, 0x1
    jal ReplayMomentsNext
     nop
    beq $v0, $zero, 3f
     lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    li $at, 0xB
    lw $v1, 0x1C($v0)
    lui $a0, %hi(riders)
    beq $v1, $at, 1f
     addiu $a0, $a0, %lo(riders)
    addiu $t9, $v1, 0x1
    sw $t9, 0x1C($v0)
    li $t0, 0x2
    sb $t0, 0x16($a0)
    sb $zero, 0x15($a0)
    lui $at, %hi(first_view_fade)
    b 2f
     sh $zero, %lo(first_view_fade)($at)
1:
    jal SongStop
     li $a0, 0x48
    lui $a0, %hi(ReplayFadeOut)
    addiu $a0, $a0, %lo(ReplayFadeOut)
    jal TaskSetStep
     move $a1, $zero
2:
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    nop
    lw $v1, 0x18($v0)
    b 4f
     li $at, 0x1
3:
    jal SongStop
     li $a0, 0x48
    lui $a0, %hi(ReplayFadeOut)
    addiu $a0, $a0, %lo(ReplayFadeOut)
    jal TaskSetStep
     move $a1, $zero
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    nop
    lw $v1, 0x18($v0)
    nop
    li $at, 0x1
4:
    bne $v1, $at, 5f
     lui $t1, %hi(race_paused)
    lui $at, %hi(screen_dark)
    sh $zero, %lo(screen_dark)($at)
5:
    lbu $t1, %lo(race_paused)($t1)
    nop
    bne $t1, $zero, 6f
     nop
    lw $t2, 0x18($v0)
    nop
    addiu $t3, $t2, 0x1
    sw $t3, 0x18($v0)
6:
    jal ReplayFrame
     nop
    lui $t4, %hi(buttons_pressed)
    lw $t4, %lo(buttons_pressed)($t4)
    nop
    andi $t5, $t4, 0x1000
    beq $t5, $zero, 7f
     lui $t6, %hi(ReplayFadeOut)
    addiu $t6, $t6, %lo(ReplayFadeOut)
    sw $t6, 0x18($sp)
    jal SongStop
     li $a0, 0x48
    lw $a0, 0x18($sp)
    jal TaskSetStep
     move $a1, $zero
7:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80077AD4 ReplayFadeOut
# WHAT IT DOES: Darkens the screen at the end of the replay.
# HOW: In steps of 7, then on to RaceEnd.
# Entry: nothing. Exit: nothing.
.section .text.ReplayFadeOut, "ax", @progbits
.globl ReplayFadeOut
ReplayFadeOut:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal ReplayFrame
     nop
    lui $v0, %hi(screen_dark)
    lui $at, %hi(rumble_on)
    addiu $v0, $v0, %lo(screen_dark)
    sb $zero, %lo(rumble_on)($at)
    lh $t6, 0x0($v0)
    lui $a0, %hi(RaceEnd)
    addiu $t7, $t6, 0x7
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    li $t9, 0xFF
    slti $at, $t8, 0xFF
    bne $at, $zero, 1f
     addiu $a0, $a0, %lo(RaceEnd)
    sh $t9, 0x0($v0)
    jal TaskSetStep
     move $a1, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
