# One frame of all the riders once their states have moved them: the ground, the
# pictures, the order they ride in, who has reached the goal, and the
# controllers' shaking.

.set noreorder
.set noat
.set nomacro

# @routine 820B7B7C RidersFinishFrame
# WHAT IT DOES: Finishes the frame for every rider: puts him on the ground and draws him, sorts the riders into their order, sees who has
#   reached the goal and what that means in this kind of race, and runs the controllers' shaking.
# HOW: Four sets of routines, by boss, for the riders and three bosses. The order goes by the place already won, then laps, the stretch of
#   the lap reached, the way that is left, and the finer number beside it. A rider is in the goal in his last lap with no way left; he then
#   gets goal_rank as his place, and a sign and a winner's or loser's scene by the mode. The shaking is a row of bits, one for each frame.
#   While the race stands still riders are only drawn, and all shaking stops.
# Entry: nothing. Exit: nothing.
# @table 820BB208 RidersFinishFrame_table1
# @table 820BB220 RidersFinishFrame_table2
.section .text.RidersFinishFrame, "ax", @progbits
.globl RidersFinishFrame
RidersFinishFrame:
    addiu $sp, $sp, -0x68
    sw $ra, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s4, 0x58($sp)
    sw $s3, 0x54($sp)
    sw $s2, 0x50($sp)
    sw $s1, 0x4C($sp)
    jal SceneMemory
     sw $s0, 0x48($sp)
    addu $s1, $v0, $zero
    lbu $v0, 0x5E($s1)
    blez $v0, 12f
     addu $s3, $zero, $zero
    addu $s0, $zero, $zero
1:
    lw $v0, 0x10($s1)
    addu $a0, $s0, $v0
    lbu $v1, 0xBD9($a0)
    li $v0, 0x1
    beq $v1, $v0, 5f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 2f
     li $v0, 0x2
    beq $v1, $zero, 3f
     nop
    j 11f
     nop
2:
    beq $v1, $v0, 7f
     li $v0, 0x3
    beq $v1, $v0, 9f
     nop
    j 11f
     nop
3:
    lbu $v0, 0x76($s1)
    bne $v0, $zero, 4f
     nop
    jal RiderSettle
     nop
4:
    lw $a0, 0x10($s1)
    jal RiderBuildBody
     addu $a0, $a0, $s0
    lw $a0, 0x10($s1)
    jal RiderShadowPlace
     addu $a0, $a0, $s0
    j 11f
     nop
5:
    lbu $v0, 0x76($s1)
    bne $v0, $zero, 6f
     nop
    jal CourseBossPlaceSettle
     nop
6:
    lw $a0, 0x10($s1)
    jal CourseBossDraw
     addu $a0, $a0, $s0
    lw $a0, 0x10($s1)
    jal CourseBossShadow
     addu $a0, $a0, $s0
    j 11f
     nop
7:
    lbu $v0, 0x76($s1)
    bne $v0, $zero, 8f
     nop
    jal CourseBossShadow_plus_48
     nop
8:
    lw $a0, 0x10($s1)
    jal TurretBossDraw
     addu $a0, $a0, $s0
    lw $a0, 0x10($s1)
    jal TurretBossShadow
     addu $a0, $a0, $s0
    j 11f
     nop
9:
    lbu $v0, 0x76($s1)
    bne $v0, $zero, 10f
     nop
    jal TwoFormBossPlaceSettle
     nop
10:
    lw $a0, 0x10($s1)
    jal TwoFormBossDraw
     addu $a0, $a0, $s0
    lw $a0, 0x10($s1)
    jal TwoFormBossShadow
     addu $a0, $a0, $s0
11:
    lbu $v0, 0x5E($s1)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0xBE8
12:
    lbu $v0, 0x76($s1)
    bne $v0, $zero, 47f
     nop
    lbu $v0, 0x5E($s1)
    blez $v0, 14f
     addu $s3, $zero, $zero
    addiu $s4, $s1, 0x30
    addu $s2, $zero, $zero
13:
    lw $v0, 0x10($s1)
    addu $s0, $v0, $s2
    lhu $a1, 0xB94($s0)
    addu $a0, $s4, $zero
    jal GroundCellAlong
     addiu $a2, $s0, 0x434
    lhu $a1, 0xB94($s0)
    addu $a0, $s4, $zero
    jal GroundCellNumber
     sh $v0, 0xB96($s0)
    sh $v0, 0xB98($s0)
    lbu $v0, 0x5E($s1)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 13b
     addiu $s2, $s2, 0xBE8
14:
    lbu $v1, 0x5E($s1)
    addiu $v0, $v1, -0x1
    blez $v0, 20f
     addu $s3, $zero, $zero
    addiu $t3, $s3, 0x1
15:
    slt $v0, $t3, $v1
    beq $v0, $zero, 19f
     nop
    addu $t2, $s1, $s3
16:
    lbu $t0, 0x64($t2)
    addu $t1, $s1, $t3
    lbu $a3, 0x64($t1)
    lw $a0, 0x10($s1)
    sll $v1, $t0, 1
    addu $v1, $v1, $t0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a2, $v0, $a0
    sll $v1, $a3, 1
    addu $v1, $v1, $a3
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $v0, $a0
    lbu $a0, 0xBC6($a2)
    lbu $v1, 0xBC6($a1)
    sltu $v0, $a0, $v1
    bnel $v0, $zero, 17f
     sb $a3, 0x64($t2)
    bne $a0, $v1, 18f
     nop
    lbu $a0, 0xBC5($a2)
    lbu $v1, 0xBC5($a1)
    sltu $v0, $a0, $v1
    bnel $v0, $zero, 17f
     sb $a3, 0x64($t2)
    bne $a0, $v1, 18f
     nop
    lhu $a0, 0xB9C($a2)
    lhu $v1, 0xB9C($a1)
    sltu $v0, $a0, $v1
    bnel $v0, $zero, 17f
     sb $a3, 0x64($t2)
    bne $a0, $v1, 18f
     nop
    lh $a0, 0xB98($a2)
    lh $v1, 0xB98($a1)
    slt $v0, $v1, $a0
    bnel $v0, $zero, 17f
     sb $a3, 0x64($t2)
    bne $a0, $v1, 18f
     nop
    lh $v0, 0xB96($a2)
    lh $v1, 0xB96($a1)
    slt $v0, $v0, $v1
    beq $v0, $zero, 18f
     nop
    sb $a3, 0x64($t2)
17:
    sb $t0, 0x64($t1)
18:
    lbu $v0, 0x5E($s1)
    addiu $t3, $t3, 0x1
    slt $v0, $t3, $v0
    bne $v0, $zero, 16b
     nop
19:
    lbu $v1, 0x5E($s1)
    addiu $s3, $s3, 0x1
    addiu $v0, $v1, -0x1
    slt $v0, $s3, $v0
    bnel $v0, $zero, 15b
     addiu $t3, $s3, 0x1
20:
    lbu $v0, 0x7A($s1)
    addiu $v1, $v0, -0x2
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 23f
     sll $v0, $v1, 2
    lui $at, %hi(RidersFinishFrame_table1)
    addu $at, $at, $v0
    lw $v0, %lo(RidersFinishFrame_table1)($at)
    jr $v0
     nop
21:
    lw $v0, 0x10($s1)
    lw $v1, 0x176C($v0)
    lui $s0, 0x8                         # 0x00080000
    and $v0, $v1, $s0
    bne $v0, $zero, 23f
     lui $v0, 0x10                        # 0x00100000
    and $v0, $v1, $v0
    beq $v0, $zero, 23f
     addu $a0, $zero, $zero
    jal StillBannerMake
     li $a1, 0x1
    addu $a0, $zero, $zero
    jal FallingPictureMakerMake
     addu $a1, $zero, $zero
    lw $v1, 0x10($s1)
    lw $v0, 0xB84($v1)
    or $v0, $v0, $s0
    sw $v0, 0xB84($v1)
    lw $v1, 0x10($s1)
    lw $v0, 0x176C($v1)
    or $v0, $v0, $s0
    j 23f
     sw $v0, 0x176C($v1)
22:
    lbu $v0, 0x7D($s1)
    beq $v0, $zero, 23f
     nop
    lw $a0, 0x10($s1)
    lw $v1, 0xB84($a0)
    lui $a1, 0x8                         # 0x00080000
    and $v0, $v1, $a1
    bne $v0, $zero, 23f
     or $v0, $v1, $a1
    sw $v0, 0xB84($a0)
    addu $a0, $zero, $zero
    jal StillBannerMake
     li $a1, 0x3
23:
    lbu $v0, 0x5E($s1)
    blez $v0, 42f
     addu $s3, $zero, $zero
    lui $s2, 0x8                         # 0x00080000
    addu $v0, $s1, $s3
24:
    lbu $v0, 0x64($v0)
    lw $a0, 0x10($s1)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $s0, $a0, $v0
    lbu $v1, 0xBC5($s0)
    sb $s3, 0xBC4($s0)
    lbu $v0, 0x74($s1)
    bne $v1, $v0, 41f
     nop
    lh $v0, 0xB98($s0)
    bne $v0, $zero, 41f
     nop
    lbu $v0, 0xBC6($s0)
    bne $v0, $zero, 41f
     nop
    lbu $v1, 0x7A($s1)
    sltiu $v0, $v1, 0xA
    beq $v0, $zero, 41f
     sll $v0, $v1, 2
    lui $at, %hi(RidersFinishFrame_table2)
    addu $at, $at, $v0
    lw $v0, %lo(RidersFinishFrame_table2)($at)
    jr $v0
     nop
25:
    lbu $v0, 0xBC7($s0)
    bne $v0, $zero, 39f
     addu $a1, $zero, $zero
    lbu $a0, 0xBB8($s0)
    j 38f
     nop
26:
    lbu $v0, 0xBC4($s0)
    bne $v0, $zero, 39f
     nop
    lbu $v0, 0xBC7($s0)
    bne $v0, $zero, 27f
     addu $a0, $zero, $zero
    jal StillBannerMake
     li $a1, 0x1
    j 35f
     addu $a0, $zero, $zero
27:
    jal StillBannerMake
     li $a1, 0x2
    lw $v1, 0x10($s1)
    lw $v0, 0xB84($v1)
    or $v0, $v0, $s2
    j 39f
     sw $v0, 0xB84($v1)
28:
    lw $v0, 0xB84($s0)
    and $v0, $v0, $s2
    bne $v0, $zero, 41f
     nop
    lbu $v0, 0xBC7($s0)
    beq $v0, $zero, 41f
     addu $a0, $zero, $zero
    jal StillBannerMake
     li $a1, 0x2
    lw $v0, 0x10($s1)
    lw $v1, 0xB84($v0)
    or $v1, $v1, $s2
    sw $v1, 0xB84($v0)
    lw $v0, 0xB84($s0)
    or $v0, $v0, $s2
    j 41f
     sw $v0, 0xB84($s0)
29:
    lbu $v0, 0xBC7($s0)
    bne $v0, $zero, 39f
     nop
    lbu $v0, 0xBC4($s0)
    bne $v0, $zero, 32f
     nop
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0xBB8($s0)
    addu $v1, $v1, $v0
    lbu $v0, 0x1A($v1)
    addiu $v0, $v0, 0x1
    sb $v0, 0x1A($v1)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0xBB8($s0)
    addu $v1, $v1, $v0
    lbu $v0, 0x1A($v1)
    sltiu $v0, $v0, 0x64
    bne $v0, $zero, 30f
     li $v0, 0x63
    sb $v0, 0x1A($v1)
30:
    lbu $a0, 0xBB8($s0)
    jal StillBannerMake
     li $a1, 0x1
    lbu $v1, 0x5D($s1)
    li $v0, 0x1
    bne $v1, $v0, 31f
     nop
    lbu $a0, 0xBB8($s0)
    jal FallingPictureMakerMake
     addu $a1, $zero, $zero
    j 33f
     nop
31:
    lbu $a0, 0xBB8($s0)
    jal FallingPictureMakerMake
     li $a1, 0x1
    j 33f
     nop
32:
    lbu $a0, 0xBB8($s0)
    jal StillBannerMake
     li $a1, 0x2
33:
    jal RoundsWonMake
     addu $a0, $s0, $zero
    j 39f
     nop
34:
    lbu $v0, 0xBC7($s0)
    bne $v0, $zero, 39f
     nop
    lbu $v0, 0xBC4($s0)
    bne $v0, $zero, 37f
     li $a1, 0x2
    lbu $a0, 0xBB8($s0)
    jal StillBannerMake
     li $a1, 0x1
    lbu $v1, 0x5D($s1)
    li $v0, 0x1
    bne $v1, $v0, 36f
     nop
    lbu $a0, 0xBB8($s0)
35:
    jal FallingPictureMakerMake
     addu $a1, $zero, $zero
    j 39f
     nop
36:
    lbu $a0, 0xBB8($s0)
    jal FallingPictureMakerMake
     li $a1, 0x1
    j 39f
     nop
37:
    lbu $a0, 0xBB8($s0)
38:
    jal StillBannerMake
     nop
39:
    lw $v0, 0xB84($s0)
    or $v0, $v0, $s2
    sw $v0, 0xB84($s0)
    lbu $v0, 0x75($s1)
    sb $v0, 0xBC6($s0)
    lbu $v0, 0x75($s1)
    addiu $v0, $v0, -0x1
    j 41f
     sb $v0, 0x75($s1)
40:
    lw $v1, 0xB84($s0)
    and $v0, $v1, $s2
    bne $v0, $zero, 41f
     or $v0, $v1, $s2
    sw $v0, 0xB84($s0)
    lbu $v0, 0x75($s1)
    sb $v0, 0xBC6($s0)
    lbu $v0, 0x75($s1)
    addiu $v0, $v0, -0x1
    sb $v0, 0x75($s1)
    lbu $a0, 0xBB8($s0)
    jal StillBannerMake
     addu $a1, $zero, $zero
41:
    lbu $v0, 0x5E($s1)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 24b
     addu $v0, $s1, $s3
42:
    lbu $v0, 0x5F($s1)
    blez $v0, 50f
     addu $s3, $zero, $zero
    li $s4, -0x1
    lui $s5, %hi(rumble_patterns)
    addiu $s5, $s5, %lo(rumble_patterns)
    addu $s2, $zero, $zero
43:
    lw $v0, 0x10($s1)
    addu $s0, $v0, $s2
    lb $v1, 0xBDF($s0)
    lb $v0, 0xBE0($s0)
    beq $v1, $v0, 44f
     addu $a0, $v1, $zero
    sb $a0, 0xBE0($s0)
    sb $zero, 0xBE2($s0)
44:
    lb $v0, 0xBDF($s0)
    beq $v0, $s4, 46f
     sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lhu $v0, 0x0($v0)
    lbu $v1, 0xBE2($s0)
    srav $v0, $v0, $v1
    andi $v0, $v0, 0x1
    beq $v0, $zero, 45f
     nop
    jal RumbleAsk
     lbu $a0, 0xBB8($s0)
45:
    lbu $v0, 0xBE2($s0)
    lbu $v1, 0xBE1($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBE2($s0)
    andi $v0, $v0, 0xFF
    sltu $v0, $v0, $v1
    bne $v0, $zero, 46f
     nop
    sb $s4, 0xBDF($s0)
    sb $s4, 0xBE0($s0)
46:
    lbu $v0, 0x5F($s1)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 43b
     addiu $s2, $s2, 0xBE8
    j 50f
     nop
47:
    lbu $v0, 0x5F($s1)
    blez $v0, 49f
     addu $s3, $zero, $zero
    li $a0, -0x1
    addu $v1, $zero, $zero
48:
    lw $v0, 0x10($s1)
    addu $s0, $v0, $v1
    sb $a0, 0xBDF($s0)
    sb $a0, 0xBE0($s0)
    sb $zero, 0xBE1($s0)
    sb $zero, 0xBE2($s0)
    lbu $v0, 0x5F($s1)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 48b
     addiu $v1, $v1, 0xBE8
49:
    jal RumbleStopAll
     nop
50:
    lw $ra, 0x60($sp)
    lw $s5, 0x5C($sp)
    lw $s4, 0x58($sp)
    lw $s3, 0x54($sp)
    lw $s2, 0x50($sp)
    lw $s1, 0x4C($sp)
    lw $s0, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x68
.section .rodata.RidersFinishFrame_table1, "a", @progbits
RidersFinishFrame_table1:
    .word 21b
    .word 21b
    .word 22b
    .word 22b
    .word 22b
.section .rodata.RidersFinishFrame_table2, "a", @progbits
RidersFinishFrame_table2:
    .word 25b
    .word 26b
    .word 28b
    .word 28b
    .word 40b
    .word 40b
    .word 40b
    .word 41b
    .word 29b
    .word 34b
