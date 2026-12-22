# One frame of all the riders once their states have moved them: the ground,
# the sound of the board, and the pictures on the draw lists.

.set noreorder
.set noat
.set nomacro

# @routine 80096E3C RidersFinishFrame
# WHAT IT DOES: Finishes the frame for every rider.
# HOW: Unless the race stands still each rider is settled on the
#   ground; then all fans are run; then for each the sound of his board is set (silent when
#   is_ghost is set), his place is kept for the pictures, with the height
#   shifted, and his drawing routines are put on the lists. A rider with
#   is_ghost set has one routine, the others two.
# Entry: nothing. Exit: nothing.
.section .text.RidersFinishFrame, "ax", @progbits
.globl RidersFinishFrame
RidersFinishFrame:
    addiu $sp, $sp, -0x48
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    bne $t6, $zero, 2f
     sw $s0, 0x20($sp)
    lui $s6, %hi(rider_count)
    addiu $s6, $s6, %lo(rider_count)
    lb $t7, 0x0($s6)
    move $s1, $zero
    blez $t7, 2f
     lui $s0, %hi(riders)
    addiu $s0, $s0, %lo(riders)
1:
    jal RiderSettle
     move $a0, $s0
    lb $t8, 0x0($s6)
    addiu $s1, $s1, 0x1
    slt $at, $s1, $t8
    bne $at, $zero, 1b
     addiu $s0, $s0, 0x60C
2:
    lui $s6, %hi(rider_count)
    addiu $s6, $s6, %lo(rider_count)
    lb $v0, 0x0($s6)
    move $s1, $zero
    blez $v0, 4f
     lui $s0, %hi(riders)
    addiu $s0, $s0, %lo(riders)
3:
    jal FanStep
     move $a0, $s0
    lb $v0, 0x0($s6)
    addiu $s1, $s1, 0x1
    slt $at, $s1, $v0
    bne $at, $zero, 3b
     addiu $s0, $s0, 0x60C
    move $s1, $zero
4:
    blez $v0, 10f
     lui $s0, %hi(riders)
    lui $s2, %hi(riders+0x1C)
    lui $s4, %hi(riders+0x28)
    lui $fp, %hi(scene_draw_list_4)
    lui $s5, %hi(scene_draw_list_7)
    addiu $s5, $s5, %lo(scene_draw_list_7)
    addiu $fp, $fp, %lo(scene_draw_list_4)
    addiu $s4, $s4, %lo(riders+0x28)
    addiu $s2, $s2, %lo(riders+0x1C)
    addiu $s0, $s0, %lo(riders)
    ori $s7, $zero, 0xA000
5:
    lb $t9, 0x14($s0)
    move $a1, $s2
    bne $t9, $zero, 6f
     move $a2, $zero
    lwc1 $f4, 0x588($s0)
    lh $a0, 0x584($s0)
    lh $a2, 0x582($s0)
    move $a1, $s2
    li $a3, 0x46
    sw $s1, 0x14($sp)
    jal SoundRequestWithPitch
     swc1 $f4, 0x10($sp)
    b 7f
     lw $at, 0x0($s2)
6:
    lwc1 $f6, 0x588($s0)
    lh $a0, 0x584($s0)
    li $a3, 0x46
    sw $s1, 0x14($sp)
    jal SoundRequestWithPitch
     swc1 $f6, 0x10($sp)
    lw $at, 0x0($s2)
7:
    lui $a1, %hi(RiderClearDraw)
    sw $at, 0x0($s4)
    lw $t1, 0x4($s2)
    addiu $a1, $a1, %lo(RiderClearDraw)
    sw $t1, 0x4($s4)
    lw $at, 0x8($s2)
    move $a0, $s5
    sw $at, 0x8($s4)
    lw $t3, 0x2C($s0)
    lw $t2, 0x64($s0)
    lw $t5, 0x58($s0)
    addu $t4, $t2, $t3
    lb $t8, 0x14($s0)
    subu $t6, $t4, $t5
    addu $t7, $t6, $s7
    bne $t8, $zero, 8f
     sw $t7, 0x2C($s0)
    lui $a1, %hi(RiderDraw)
    lui $s3, %hi(RiderShadowDraw)
    addiu $s3, $s3, %lo(RiderShadowDraw)
    addiu $a1, $a1, %lo(RiderDraw)
    move $a0, $fp
    jal DrawQueueAdd
     move $a2, $s0
    move $a0, $s5
    move $a1, $s3
    jal DrawQueueAdd
     move $a2, $s0
    b 9f
     lb $t9, 0x0($s6)
8:
    jal DrawQueueAdd
     move $a2, $s0
    lb $t9, 0x0($s6)
9:
    addiu $s1, $s1, 0x1
    slt $at, $s1, $t9
    addiu $s0, $s0, 0x60C
    addiu $s2, $s2, 0x60C
    bne $at, $zero, 5b
     addiu $s4, $s4, 0x60C
10:
    lw $ra, 0x44($sp)
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    lw $s5, 0x34($sp)
    lw $s6, 0x38($sp)
    lw $s7, 0x3C($sp)
    lw $fp, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80097038 RiderSettle
# WHAT IT DOES: Settles one rider after his state has moved him: what the
#   ground does to him, the snow his board throws up, the end of the race, his
#   body and the controller's shaking.
# HOW: The ground's part comes from ground_routines by the state state. Snow is made at
#   either edge that corners_in_snow says is in it, unless is_ghost is set.
#   The random number passes through 64 bits on its way, which changes nothing;
#   SnowTrackMake does not read it.
# Entry: the rider. Exit: nothing.
.section .text.RiderSettle, "ax", @progbits
.globl RiderSettle
RiderSettle:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    move $s0, $a0
    sw $ra, 0x24($sp)
    lh $t6, 0x300($s0)
    lui $t9, %hi(ground_routines)
    sll $t7, $t6, 2
    addu $t9, $t9, $t7
    lw $t9, %lo(ground_routines)($t9)
    nop
    jalr $t9
     nop
    lui $t8, %hi(scene_signal)
    lw $t8, %lo(scene_signal)($t8)
    lui $at, 0x4                         # 0x00041000
    andi $t0, $t8, 0x1
    bne $t0, $zero, 2f
     nop
    lw $t1, 0x2FC($s0)
    ori $at, $at, 0x1000
    and $t2, $t1, $at
    bne $t2, $zero, 2f
     nop
    lb $t3, 0x14($s0)
    nop
    bne $t3, $zero, 2f
     nop
    lbu $v0, 0x500($s0)
    nop
    andi $t4, $v0, 0x3
    beq $t4, $zero, 1f
     andi $t8, $v0, 0xC
    jal RandomDraw
     nop
    sw $v0, 0x10($sp)
    lb $t9, 0x330($s0)
    addiu $a0, $s0, 0x4A0
    addiu $a1, $s0, 0x4AC
    addiu $a2, $s0, 0x4D0
    addiu $a3, $s0, 0x4DC
    jal SnowTrackMake
     sw $t9, 0x14($sp)
    lbu $v0, 0x500($s0)
    nop
    andi $t8, $v0, 0xC
1:
    beq $t8, $zero, 2f
     nop
    jal RandomDraw
     nop
    sw $v0, 0x10($sp)
    lb $t3, 0x330($s0)
    addiu $a0, $s0, 0x4B8
    addiu $a1, $s0, 0x4C4
    addiu $a2, $s0, 0x4E8
    addiu $a3, $s0, 0x4F4
    jal SnowTrackMake
     sw $t3, 0x14($sp)
2:
    jal RaceFinishCheck
     move $a0, $s0
    jal RiderBodyBuild
     move $a0, $s0
    jal RiderRumbleStep
     move $a0, $s0
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28
