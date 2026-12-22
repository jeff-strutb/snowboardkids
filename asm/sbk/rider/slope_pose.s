# Standing a rider on the snow: the slope under the board, the pose that goes
# with it, and the board's lean into a turn.

.set noreorder
.set noat
.set nomacro

# @routine 8008A940 RiderStandOnSlope
# WHAT IT DOES: Stands a rider on the course: finds the slope under the board,
#   turns the board to it, sets the rider's height and the shadow's corners.
# HOW: Asks the ground's height under the four corners and the two sides of
#   the board. The deeper of each left and right pair gives the pitch, the
#   corners the slope's two angles. Then lifts the board out of the snow
#   where a corner still dips in, builds the body's turn with the trick's own
#   turning in it, and drops the shadow's four corners on the ground.
# Entry: the rider. Exit: 1 when the rider is at its riding height, 0 when it
#   was pressed lower; pitch, slope_pitch, slope_roll the angles,
#   height_over_board and corner_lift the heights.
.section .text.RiderStandOnSlope, "ax", @progbits
.globl RiderStandOnSlope
RiderStandOnSlope:
    addiu $sp, $sp, -0x1B0
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    move $s2, $a0
    sb $zero, 0x500($a0)
    addiu $s3, $sp, 0x190
    lh $s6, 0x502($a0)
    lh $a1, 0x2EE($s2)
    jal TurnZ
     move $a0, $s3
    lui $a1, %hi(board_points+0x48)
    addiu $a1, $a1, %lo(board_points+0x48)
    move $a0, $s3
    jal TurnPoint
     addiu $a2, $sp, 0xE8
    lw $t6, 0xE8($sp)
    move $a0, $s3
    sw $t6, 0x78($sp)
    lh $a1, 0x2EA($s2)
    jal TurnX
     nop
    lui $a1, %hi(board_points+0x60)
    addiu $a1, $a1, %lo(board_points+0x60)
    move $a0, $s3
    jal TurnPoint
     addiu $a2, $sp, 0xE8
    lw $t7, 0xF0($sp)
    lui $at, 0xFFFD                      # 0xFFFD0000
    sw $t7, 0x7C($sp)
    lw $t8, 0x20($s2)
    move $a0, $s3
    addu $t9, $t8, $at
    sw $t9, 0xC8($sp)
    lh $a2, 0x2EC($s2)
    lh $a1, 0x2EA($s2)
    jal TurnXY
     nop
    lui $s4, %hi(board_points)
    addiu $s4, $s4, %lo(board_points)
    move $s1, $zero
    li $s5, 0xC
1:
    multu $s1, $s5
    addiu $t0, $sp, 0xE8
    move $a0, $s3
    mflo $v0
    addu $a1, $s4, $v0
    addu $s0, $v0, $t0
    move $a2, $s0
    jal TurnPoint
     addiu $a1, $a1, 0x18
    lw $t1, 0x0($s0)
    lw $t2, 0x1C($s2)
    lw $t4, 0x4($s0)
    addu $a1, $t1, $t2
    sw $a1, 0x0($s0)
    lw $t5, 0xC8($sp)
    lw $t7, 0x8($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x4($s0)
    lw $t8, 0x24($s2)
    move $a0, $s6
    addu $a2, $t7, $t8
    jal GroundHeight
     sw $a2, 0x8($s0)
    sll $a0, $s1, 2
    addu $t0, $sp, $a0
    sw $v0, 0x98($t0)
    lw $a1, 0x4($s0)
    addiu $t1, $sp, 0xB0
    addu $a2, $a0, $t1
    sw $v0, 0x0($a2)
    addu $t2, $sp, $a0
    subu $a3, $v0, $a1
    bgez $a3, 2f
     sw $a3, 0x80($t2)
    sw $a1, 0x0($a2)
2:
    addiu $s1, $s1, 0x1
    sll $t3, $s1, 16
    sra $s1, $t3, 16
    slti $at, $s1, 0x6
    bne $at, $zero, 1b
     nop
    lw $t5, 0xA0($sp)
    lw $t8, 0x98($sp)
    sra $t6, $t5, 31
    addu $a1, $t5, $t8
    sltu $at, $a1, $t8
    addu $a0, $at, $t6
    sra $t0, $t8, 31
    addu $a0, $a0, $t0
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x2
    lw $t2, 0xA4($sp)
    lw $t3, 0x9C($sp)
    sra $t4, $t2, 31
    addu $a1, $t2, $t3
    sltu $at, $a1, $t3
    addu $a0, $at, $t4
    sra $t8, $t3, 31
    sw $v1, 0xA8($sp)
    addu $a0, $a0, $t8
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x2
    lw $a0, 0x84($sp)
    lw $a1, 0x80($sp)
    sw $v1, 0xAC($sp)
    slt $at, $a1, $a0
    beq $at, $zero, 3f
     lw $v0, 0x8C($sp)
    lw $t7, 0xB4($sp)
    lw $t0, 0x9C($sp)
    move $a1, $a0
    sw $t7, 0xB0($sp)
    sw $t0, 0x98($sp)
    lw $v0, 0x8C($sp)
3:
    lw $t1, 0x88($sp)
    nop
    slt $at, $t1, $v0
    beq $at, $zero, 4f
     nop
    lw $t2, 0xBC($sp)
    lw $t3, 0xA4($sp)
    sw $v0, 0x88($sp)
    sw $t2, 0xB8($sp)
    sw $t3, 0xA0($sp)
4:
    lw $v0, 0x94($sp)
    lw $t4, 0x90($sp)
    nop
    slt $at, $t4, $v0
    beq $at, $zero, 5f
     nop
    lw $t5, 0xC4($sp)
    sw $v0, 0x90($sp)
    sw $t5, 0xC0($sp)
5:
    bltz $a1, 7f
     nop
    lw $t8, 0x88($sp)
    nop
    bltz $t8, 7f
     nop
    sw $a1, 0x80($sp)
    lw $t9, 0x2FC($s2)
    lw $t7, 0xB0($sp)
    andi $t6, $t9, 0x4
    bne $t6, $zero, 6f
     lw $t2, 0xB8($sp)
    lw $a1, 0x7C($sp)
    lw $t0, 0xB8($sp)
    subu $a1, $zero, $a1
    sll $t1, $a1, 1
    subu $a0, $t7, $t0
    subu $a0, $zero, $a0
    jal DirectionOfLine
     move $a1, $t1
    sh $v0, 0x2EA($s2)
    lw $t2, 0xB8($sp)
6:
    lw $t3, 0xB0($sp)
    sra $t4, $t2, 31
    addu $a1, $t2, $t3
    sltu $at, $a1, $t3
    addu $a0, $at, $t4
    sra $t8, $t3, 31
    addu $a0, $a0, $t8
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x2
    b 11f
     sw $v1, 0xC8($sp)
7:
    bltz $a1, 9f
     sw $a1, 0x80($sp)
    lw $t7, 0x2FC($s2)
    lw $t1, 0xB0($sp)
    andi $t0, $t7, 0x4
    bne $t0, $zero, 8f
     lw $t3, 0xC0($sp)
    lw $t2, 0xC0($sp)
    lw $a1, 0x7C($sp)
    subu $a0, $t1, $t2
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    sh $v0, 0x2EA($s2)
    lw $t3, 0xC0($sp)
8:
    b 11f
     sw $t3, 0xC8($sp)
9:
    lw $t4, 0x88($sp)
    nop
    bltz $t4, 12f
     lw $a1, 0x7C($sp)
    lw $t5, 0x2FC($s2)
    lw $t9, 0xC0($sp)
    andi $t8, $t5, 0x4
    bne $t8, $zero, 10f
     lw $t7, 0xC0($sp)
    lw $t6, 0xB8($sp)
    lw $a1, 0x7C($sp)
    subu $a0, $t9, $t6
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    sh $v0, 0x2EA($s2)
    lw $t7, 0xC0($sp)
10:
    nop
    sw $t7, 0xC8($sp)
11:
    lw $a1, 0x7C($sp)
12:
    lw $t0, 0x98($sp)
    lw $t1, 0xA0($sp)
    subu $a1, $zero, $a1
    sll $t2, $a1, 1
    subu $a0, $t0, $t1
    subu $a0, $zero, $a0
    jal DirectionOfLine
     move $a1, $t2
    sh $v0, 0x2F0($s2)
    lw $a1, 0x78($sp)
    lw $t4, 0xAC($sp)
    lw $t3, 0xA8($sp)
    subu $a1, $zero, $a1
    sll $t5, $a1, 1
    subu $a0, $t3, $t4
    subu $a0, $zero, $a0
    jal DirectionOfLine
     move $a1, $t5
    lh $a1, 0x2EA($s2)
    lh $a2, 0x2EC($s2)
    lh $a3, 0x2EE($s2)
    sh $v0, 0x2F4($s2)
    sw $zero, 0x64($s2)
    jal TurnZXY
     move $a0, $s3
    move $s1, $zero
13:
    multu $s1, $s5
    addiu $t8, $sp, 0xE8
    move $a0, $s3
    mflo $v0
    addu $a1, $s4, $v0
    addu $s0, $v0, $t8
    move $a2, $s0
    jal TurnPoint
     addiu $a1, $a1, 0x18
    lw $t9, 0x0($s0)
    lw $t6, 0x1C($s2)
    lw $t0, 0x8($s0)
    addu $a1, $t9, $t6
    sw $a1, 0x0($s0)
    lw $t1, 0x24($s2)
    lw $t3, 0x4($s0)
    addu $a2, $t0, $t1
    sw $a2, 0x8($s0)
    lw $t4, 0xC8($sp)
    lw $t8, 0x64($s2)
    addu $t5, $t3, $t4
    addu $t9, $t5, $t8
    sw $t9, 0x4($s0)
    jal GroundHeight
     move $a0, $s6
    lw $a1, 0x4($s0)
    sll $t6, $s1, 2
    addiu $t7, $sp, 0xB0
    addu $a2, $t6, $t7
    slt $at, $a1, $v0
    beq $at, $zero, 14f
     sw $v0, 0x0($a2)
    lw $t0, 0x64($s2)
    nop
    addu $t2, $t0, $v0
    subu $t3, $t2, $a1
    sw $t3, 0x64($s2)
14:
    addiu $s1, $s1, 0x1
    sll $t4, $s1, 16
    sra $s1, $t4, 16
    slti $at, $s1, 0x4
    bne $at, $zero, 13b
     nop
    lw $t8, 0xC8($sp)
    lw $t9, 0x20($s2)
    lui $v1, 0x3                         # 0x00030000
    addu $v0, $t8, $v1
    slt $at, $t9, $v0
    beq $at, $zero, 15f
     nop
    lui $v0, 0x2                         # 0x0002FFFF
    ori $v0, $v0, 0xFFFF
    addu $t6, $t8, $v0
    sw $t6, 0x20($s2)
    b 16f
     sw $v0, 0x58($s2)
15:
    sw $v0, 0x20($s2)
    sw $v1, 0x58($s2)
16:
    lh $a1, 0x196($sp)
    lw $a3, 0x68($s2)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v1, 0x144($sp)
    lw $a3, 0x68($s2)
    lh $a1, 0x198($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v1, 0x148($sp)
    lw $a3, 0x68($s2)
    lh $a1, 0x19A($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v1, 0x14C($sp)
    lw $t6, 0x2FC($s2)
    addiu $s0, $sp, 0x130
    andi $t7, $t6, 0x400
    beq $t7, $zero, 17f
     nop
    lh $a2, 0x6E($s2)
    lh $a3, 0x70($s2)
    subu $a2, $zero, $a2
    subu $a3, $zero, $a3
    addiu $s0, $sp, 0x130
    sll $t2, $a3, 16
    sll $t0, $a2, 16
    lh $a1, 0x6C($s2)
    sra $a2, $t0, 16
    sra $a3, $t2, 16
    jal TurnZYX
     move $a0, $s0
    move $a0, $s0
    move $a1, $s3
    jal TurnJoin
     addiu $a2, $sp, 0x150
    b 18f
     addiu $s1, $sp, 0x170
17:
    lh $a1, 0x6C($s2)
    lh $a2, 0x6E($s2)
    lh $a3, 0x70($s2)
    jal TurnZYX
     move $a0, $s0
    addiu $a0, $sp, 0x150
    jal TurnY
     li $a1, 0x800
    addiu $s1, $sp, 0x170
    move $a2, $s1
    addiu $a0, $sp, 0x150
    jal TurnJoin
     move $a1, $s3
    move $a0, $s0
    move $a1, $s1
    jal TurnJoin
     addiu $a2, $sp, 0x150
18:
    lw $t4, 0x2FC($s2)
    lh $a1, 0x156($sp)
    andi $t5, $t4, 0x400
    beq $t5, $zero, 19f
     nop
    lw $t8, 0x344($s2)
    lw $t6, 0x68($s2)
    lh $a1, 0x156($sp)
    subu $a3, $t8, $t6
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lh $t0, 0x150($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x340($s2)
    sra $a0, $t0, 31
    nor $a0, $a0, $zero
    sltiu $at, $t0, 0x1
    addu $a0, $a0, $at
    subu $a1, $zero, $t0
    jal __ll_mul
     sra $a2, $a3, 31
    sw $v0, 0x58($sp)
    sw $v1, 0x5C($sp)
    lw $a3, 0x348($s2)
    lh $a1, 0x15C($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t5, 0x5C($sp)
    lw $t7, 0x54($sp)
    addu $t9, $v1, $t5
    sltu $at, $t9, $t5
    lw $t4, 0x58($sp)
    addu $t8, $at, $v0
    addu $a1, $t9, $t7
    lw $t6, 0x50($sp)
    sltu $at, $a1, $t7
    addu $t8, $t8, $t4
    addu $a0, $at, $t8
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    sw $v1, 0xDC($sp)
    lw $t3, 0x68($s2)
    lw $t2, 0x344($s2)
    lh $a1, 0x158($sp)
    subu $a3, $t2, $t3
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lh $t5, 0x152($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x340($s2)
    sra $a0, $t5, 31
    nor $a0, $a0, $zero
    sltiu $at, $t5, 0x1
    addu $a0, $a0, $at
    subu $a1, $zero, $t5
    jal __ll_mul
     sra $a2, $a3, 31
    sw $v0, 0x58($sp)
    sw $v1, 0x5C($sp)
    lw $a3, 0x348($s2)
    lh $a1, 0x15E($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t1, 0x5C($sp)
    lw $t5, 0x54($sp)
    addu $t3, $v1, $t1
    sltu $at, $t3, $t1
    lw $t0, 0x58($sp)
    addu $t2, $at, $v0
    addu $a1, $t3, $t5
    lw $t4, 0x50($sp)
    sltu $at, $a1, $t5
    addu $t2, $t2, $t0
    addu $a0, $at, $t2
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    lw $t8, 0x344($s2)
    lw $t9, 0x68($s2)
    lh $a1, 0x15A($sp)
    subu $a3, $t8, $t9
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lh $t0, 0x154($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x340($s2)
    sra $a0, $t0, 31
    nor $a0, $a0, $zero
    sltiu $at, $t0, 0x1
    addu $a0, $a0, $at
    subu $a1, $zero, $t0
    jal __ll_mul
     sra $a2, $a3, 31
    sw $v0, 0x58($sp)
    sw $v1, 0x5C($sp)
    lw $a3, 0x348($s2)
    lh $a1, 0x160($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t5, 0x5C($sp)
    lw $t7, 0x54($sp)
    addu $t9, $v1, $t5
    sltu $at, $t9, $t5
    lw $t4, 0x58($sp)
    addu $t8, $at, $v0
    addu $a1, $t9, $t7
    lw $t6, 0x50($sp)
    sltu $at, $a1, $t7
    addu $t8, $t8, $t4
    addu $a0, $at, $t8
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    sw $v1, 0xE4($sp)
    lh $a3, 0x33E($s2)
    lh $a2, 0x33C($s2)
    subu $a3, $zero, $a3
    subu $a2, $zero, $a2
    sll $t1, $a2, 16
    sll $t3, $a3, 16
    lh $a1, 0x33A($s2)
    sra $a3, $t3, 16
    sra $a2, $t1, 16
    jal TurnXYZ
     move $a0, $s1
    b 20f
     lw $t1, 0xDC($sp)
19:
    lw $t8, 0x344($s2)
    lw $t9, 0x68($s2)
    sra $a0, $a1, 31
    subu $a3, $t8, $t9
    jal __ll_mul
     sra $a2, $a3, 31
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x340($s2)
    lh $a1, 0x150($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    sw $v0, 0x58($sp)
    sw $v1, 0x5C($sp)
    lw $a3, 0x348($s2)
    lh $a1, 0x15C($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t5, 0x5C($sp)
    lw $t7, 0x54($sp)
    addu $t9, $v1, $t5
    sltu $at, $t9, $t5
    lw $t4, 0x58($sp)
    addu $t8, $at, $v0
    addu $a1, $t9, $t7
    lw $t6, 0x50($sp)
    sltu $at, $a1, $t7
    addu $t8, $t8, $t4
    addu $a0, $at, $t8
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    sw $v1, 0xDC($sp)
    lw $t2, 0x68($s2)
    lw $t1, 0x344($s2)
    lh $a1, 0x158($sp)
    subu $a3, $t1, $t2
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x340($s2)
    lh $a1, 0x152($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    sw $v0, 0x58($sp)
    sw $v1, 0x5C($sp)
    lw $a3, 0x348($s2)
    lh $a1, 0x15E($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t1, 0x5C($sp)
    lw $t5, 0x54($sp)
    addu $t3, $v1, $t1
    sltu $at, $t3, $t1
    lw $t0, 0x58($sp)
    addu $t2, $at, $v0
    addu $a1, $t3, $t5
    lw $t4, 0x50($sp)
    sltu $at, $a1, $t5
    addu $t2, $t2, $t0
    addu $a0, $at, $t2
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    lw $t8, 0x344($s2)
    lw $t9, 0x68($s2)
    lh $a1, 0x15A($sp)
    subu $a3, $t8, $t9
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x340($s2)
    lh $a1, 0x154($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    sw $v0, 0x58($sp)
    sw $v1, 0x5C($sp)
    lw $a3, 0x348($s2)
    lh $a1, 0x160($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t5, 0x5C($sp)
    lw $t7, 0x54($sp)
    addu $t9, $v1, $t5
    sltu $at, $t9, $t5
    lw $t4, 0x58($sp)
    addu $t8, $at, $v0
    addu $a1, $t9, $t7
    lw $t6, 0x50($sp)
    sltu $at, $a1, $t7
    addu $t8, $t8, $t4
    addu $a0, $at, $t8
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    sw $v1, 0xE4($sp)
    lh $a3, 0x33E($s2)
    lh $a2, 0x33C($s2)
    lh $a1, 0x33A($s2)
    jal TurnXYZ
     move $a0, $s1
    lw $t1, 0xDC($sp)
20:
    lw $t2, 0x1C($s2)
    lw $t4, 0x144($sp)
    addu $t3, $t1, $t2
    addu $t5, $t3, $t4
    sw $t5, 0xDC($sp)
    lw $t9, 0x24($s2)
    lw $t8, 0xE4($sp)
    lw $t7, 0x14C($sp)
    addu $t6, $t8, $t9
    addu $t0, $t6, $t7
    sw $t0, 0xE4($sp)
    move $a0, $s1
    addiu $a1, $sp, 0x150
    jal TurnJoin
     move $a2, $s3
    move $s1, $zero
21:
    multu $s1, $s5
    move $a0, $s3
    mflo $v0
    addu $a1, $s4, $v0
    addu $s0, $s2, $v0
    addiu $a2, $s0, 0x468
    jal TurnPoint
     addiu $a1, $a1, 0x6C
    lw $t1, 0x468($s0)
    lw $t2, 0xDC($sp)
    lw $t4, 0x470($s0)
    addu $a1, $t1, $t2
    sw $a1, 0x468($s0)
    lw $t5, 0xE4($sp)
    move $a0, $s6
    addu $a2, $t4, $t5
    jal GroundHeight
     sw $a2, 0x470($s0)
    addiu $s1, $s1, 0x1
    sll $t9, $s1, 16
    sra $s1, $t9, 16
    slti $at, $s1, 0x4
    bne $at, $zero, 21b
     sw $v0, 0x46C($s0)
    jal RiderFindPointAbove
     move $a0, $s2
    lw $t7, 0x58($s2)
    lui $at, 0x3                         # 0x00030000
    bne $t7, $at, 22f
     move $v0, $zero
    lw $t0, 0x2FC($s2)
    li $v0, 0x1
    ori $t1, $t0, 0x1
    b 23f
     sw $t1, 0x2FC($s2)
22:
    lw $t2, 0x2FC($s2)
    li $at, -0x2
    and $t3, $t2, $at
    sw $t3, 0x2FC($s2)
23:
    lw $ra, 0x34($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x1B0

# @routine 8008B408 RiderLeanIntoTurn
# WHAT IT DOES: Leans the board into a turn.
# HOW: Moves the steering kept in lean_steering towards the wanted one, by 0x80 at most,
#   scales it by the turn's sharpness and the speed (full from 0x40000 on), and
#   brings the board's roll a quarter of the way there.
# Entry: the rider, its speed ahead, the steering wanted. Exit: the lean aimed at;
#   board_roll the board's roll.
.section .text.RiderLeanIntoTurn, "ax", @progbits
.globl RiderLeanIntoTurn
RiderLeanIntoTurn:
    sw $a2, 0x8($sp)
    sll $t6, $a2, 16
    bgez $a1, 1f
     sra $a2, $t6, 16
    subu $a1, $zero, $a1
1:
    lh $v0, 0x2F6($a0)
    sll $t0, $a2, 4
    subu $a2, $t0, $v0
    sll $t1, $a2, 16
    sra $a2, $t1, 16
    slti $at, $a2, 0x81
    bne $at, $zero, 2f
     sll $v1, $a1, 3
    li $a2, 0x80
2:
    slti $at, $a2, -0x80
    beq $at, $zero, 3f
     addu $v1, $v1, $a1
    li $a2, -0x80
3:
    addu $t3, $v0, $a2
    sh $t3, 0x2F6($a0)
    lh $t4, 0x2F6($a0)
    lh $t5, 0x2F8($a0)
    li $at, 0x3F
    multu $t4, $t5
    sll $v1, $v1, 2
    subu $v1, $v1, $a1
    sll $v1, $v1, 3
    subu $v1, $v1, $a1
    mflo $a2
    nop
    nop
    div $zero, $a2, $at
    lui $at, 0x4                         # 0x00040001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    mflo $t6
    sll $t7, $t6, 16
    bne $at, $zero, 4f
     sra $a2, $t7, 16
    b 6f
     li $v1, 0x117
4:
    bgez $v1, 5f
     sra $t9, $v1, 18
    lui $at, 0x4                         # 0x00040000
    addiu $at, $at, -0x1
    addu $at, $at, $v1
    sra $t9, $at, 18
5:
    sll $t0, $t9, 16
    sra $v1, $t0, 16
6:
    multu $a2, $v1
    li $at, 0x1F0
    lh $a1, 0x2EE($a0)
    mflo $a2
    nop
    nop
    div $zero, $a2, $at
    mflo $t2
    sll $t3, $t2, 16
    sra $v0, $t3, 16
    subu $t5, $v0, $a1
    sra $t6, $t5, 2
    addu $t7, $a1, $t6
    jr $ra
     sh $t7, 0x2EE($a0)
