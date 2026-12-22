# The ending: the riders' skit in front of a moving mountain, with the staff's
# names. This file loads it, starts it and leaves it; the objects play it.

.set noreorder
.set noat
.set nomacro

# @routine 8000D340 EndingScreenOpen
# WHAT IT DOES: Opens the ending.
# HOW: Sets a wide, low view with a narrow angle and its camera, clears the
#   skit's numbers, loads the sheets and the boards' models, and starts the two
#   backdrops and the picture in front. The skit waits for EndingScreenStart.
# Entry: nothing. Exit: the ending runs from the next frame on.
.section .text.EndingScreenOpen, "ax", @progbits
.globl EndingScreenOpen
EndingScreenOpen:
    addiu $sp, $sp, -0x48
    sw $ra, 0x2C($sp)
    jal CameraResetAll
     nop
    lui $v0, %hi(cameras)
    addiu $v0, $v0, %lo(cameras)
    lui $t6, %hi(OrbitViewRunShifted)
    lui $t7, 0x5D2                       # 0x05D24000
    addiu $t6, $t6, %lo(OrbitViewRunShifted)
    ori $t7, $t7, 0x4000
    li $t8, 0xFC0
    sw $t6, 0x2C($v0)
    sw $t7, 0x24($v0)
    jal ViewsReset
     sh $t8, 0x4($v0)
    lui $at, %hi(D_800E0A70)
    lwc1 $f4, %lo(D_800E0A70)($at)       # 1.33333337f
    li $t9, 0x50
    li $t0, 0x140
    li $t1, 0xF0
    li $t2, 0x14
    li $t3, 0xAF0
    sw $t3, 0x24($sp)
    sw $t2, 0x20($sp)
    sw $t1, 0x18($sp)
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x38
    li $a3, 0x120
    jal ViewOpenWithAngle
     swc1 $f4, 0x1C($sp)
    lui $at, %hi(draw_wait_length)
    lui $v0, %hi(orbit_view_shift)
    sb $zero, %lo(draw_wait_length)($at)
    addiu $v0, $v0, %lo(orbit_view_shift)
    lui $t4, 0xFFB6                      # 0xFFB60000
    sw $zero, 0x0($v0)
    sw $t4, 0x4($v0)
    sw $zero, 0x8($v0)
    lui $at, %hi(ending_unread_count)
    sh $zero, %lo(ending_unread_count)($at)
    lui $at, %hi(ending_step)
    sh $zero, %lo(ending_step)($at)
    lui $at, %hi(ending_relay_turn)
    sb $zero, %lo(ending_relay_turn)($at)
    lui $at, %hi(backdrop_scroll)
    sh $zero, %lo(backdrop_scroll)($at)
    lui $at, %hi(backdrop_speed)
    sb $zero, %lo(backdrop_speed)($at)
    lui $t5, %hi(end_trail_off)
    lui $at, %hi(end_trail_off)
    li $v1, 0x1
    addiu $t5, $t5, %lo(end_trail_off)
    sb $zero, %lo(end_trail_off)($at)
    addu $v0, $v1, $t5
    lui $a0, 0x61                        # 0x00610000
    lui $a1, 0x61                        # 0x00610000
    sb $zero, 0x1($v0)
    sb $zero, 0x2($v0)
    sb $zero, 0x3($v0)
    sb $zero, 0x0($v0)
    addiu $a1, $a1, -0x6560
    addiu $a0, $a0, -0x7AA0
    jal FileLoadPacked
     li $a2, 0x21
    lui $a0, 0x59                        # 0x00590000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x7590
    addiu $a0, $a0, 0x3D10
    jal FileLoadPacked
     li $a2, 0x22
    lui $a0, 0x61                        # 0x00610000
    lui $a1, 0x61                        # 0x00610000
    addiu $a1, $a1, -0x1350
    addiu $a0, $a0, -0x6560
    jal FileLoadPacked
     li $a2, 0x26
    lui $a0, 0x61                        # 0x00610000
    lui $a1, 0x61                        # 0x00610000
    addiu $a1, $a1, -0xE60
    addiu $a0, $a0, -0x1350
    jal FileLoadPacked
     li $a2, 0x27
    lui $t6, 0x15                        # 0x00150000
    lui $t7, 0x15                        # 0x00150000
    addiu $t7, $t7, -0x4BB0
    addiu $t6, $t6, 0x2A0
    subu $v0, $t6, $t7
    move $a0, $v0
    jal MemoryTake
     sw $v0, 0x34($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x18($v1)
    lh $a0, 0x18($v1)
    jal MemoryAddress
     nop
    lui $a0, 0x15                        # 0x00150000
    lw $a2, 0x34($sp)
    addiu $a0, $a0, -0x4BB0
    jal CartRead
     move $a1, $v0
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, 0x1A90
    addiu $a0, $a0, -0xAD0
    jal FileLoadPacked
     li $a2, 0xD
    jal FigureLoadMotions
     nop
    jal ObjectListInit
     move $a0, $zero
    lui $a0, %hi(BackdropInit)
    addiu $a0, $a0, %lo(BackdropInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(FrontPictureInit)
    addiu $a0, $a0, %lo(FrontPictureInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(SlowBackdropInit)
    addiu $a0, $a0, %lo(SlowBackdropInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a2, %hi(current_task)
    addiu $a2, $a2, %lo(current_task)
    lw $t9, 0x0($a2)
    li $t8, 0xFF
    sw $t8, 0x18($t9)
    lw $v1, 0x0($a2)
    lui $at, %hi(screen_dark)
    lw $t0, 0x18($v1)
    li $t1, 0x5
    lui $a0, %hi(EndingScreenStart)
    sh $t0, %lo(screen_dark)($at)
    addiu $a0, $a0, %lo(EndingScreenStart)
    move $a1, $zero
    jal TaskSetStep
     sw $t1, 0x1C($v1)
    lw $ra, 0x2C($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @routine 8000D590 EndingScreenStart
# WHAT IT DOES: Fades the ending in and starts the skit and its music.
# HOW: Waits five frames, fades, then makes the staff's names and the five
#   riders.
# Entry: nothing. Exit: nothing.
.section .text.EndingScreenStart, "ax", @progbits
.globl EndingScreenStart
EndingScreenStart:
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v1, 0x1C($v0)
    nop
    beq $v1, $zero, 1f
     addiu $t6, $v1, -0x1
    b 3f
     sw $t6, 0x1C($v0)
1:
    lw $v1, 0x18($v0)
    lui $a0, %hi(EndingScreenRun)
    beq $v1, $zero, 2f
     addiu $a0, $a0, %lo(EndingScreenRun)
    sll $a0, $v1, 16
    sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x10
    jal ScreenDarkStep
     move $a2, $zero
    lui $t8, %hi(current_task)
    lw $t8, %lo(current_task)($t8)
    b 3f
     sw $v0, 0x18($t8)
2:
    jal TaskSetStep
     move $a1, $zero
    lui $a0, %hi(StaffRollInit)
    addiu $a0, $a0, %lo(StaffRollInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(FirstRiderInit)
    addiu $a0, $a0, %lo(FirstRiderInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(SecondRiderInit)
    addiu $a0, $a0, %lo(SecondRiderInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(FifthRiderInit)
    addiu $a0, $a0, %lo(FifthRiderInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(EndThirdInit)
    addiu $a0, $a0, %lo(EndThirdInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(EndFourthInit)
    addiu $a0, $a0, %lo(EndFourthInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    jal SongPlay
     li $a0, 0xA
3:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000D690 EndingScreenRun
# WHAT IT DOES: The ending's frame: runs the objects and the camera.
# HOW: The skit moves itself on. 300 frames after its last cue the scene ends.
# Entry: nothing. Exit: nothing.
.section .text.EndingScreenRun, "ax", @progbits
.globl EndingScreenRun
EndingScreenRun:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x43
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $v0, 0x0($v1)
    li $at, 0x12C
    lw $t7, 0x1C($v0)
    lui $a0, %hi(EndingScreenFadeOut)
    addiu $t8, $t7, 0x1
    sw $t8, 0x1C($v0)
    lw $v0, 0x0($v1)
    addiu $a0, $a0, %lo(EndingScreenFadeOut)
    lw $t9, 0x1C($v0)
    move $a1, $zero
    bne $t9, $at, 1f
     nop
    jal TaskSetStep
     sw $zero, 0x1C($v0)
1:
    jal ObjectsRun
     nop
    lui $v0, %hi(view_now)
    lui $t0, %hi(cameras)
    addiu $v0, $v0, %lo(view_now)
    addiu $t0, $t0, %lo(cameras)
    sw $t0, 0x0($v0)
    lw $t9, 0x2C($t0)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000D724 EndingScreenFadeOut
# WHAT IT DOES: Fades the ending out and ends it.
# HOW: When the screen is black it asks for the drawing to stop, waits until it
#   has and frees what was loaded.
# Entry: nothing. Exit: nothing.
.section .text.EndingScreenFadeOut, "ax", @progbits
.globl EndingScreenFadeOut
EndingScreenFadeOut:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x18($t6)
    li $at, 0xFF
    beq $v0, $at, 2f
     lui $t2, %hi(frames_free)
    sll $a0, $v0, 16
    sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x10
    jal ScreenDarkStep
     li $a2, 0x1
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t8, 0x0($v1)
    li $at, 0xFF
    sw $v0, 0x18($t8)
    lw $t9, 0x0($v1)
    li $t1, 0x1
    lw $t0, 0x18($t9)
    nop
    bne $t0, $at, 1f
     lui $at, %hi(drawing_off)
    b 3f
     sb $t1, %lo(drawing_off)($at)
1:
    jal ObjectsRun
     nop
    b 4f
     lw $ra, 0x14($sp)
2:
    lbu $t2, %lo(frames_free)($t2)
    li $at, 0x2
    bne $t2, $at, 4f
     lw $ra, 0x14($sp)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    jal TaskResume
     li $a0, 0x2
    jal TaskEnd
     li $a0, 0x4
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
