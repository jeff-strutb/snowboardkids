# A rider and the ground: kept out of the walls, laid on the snow, and told
# whether he stands on it.

.set noreorder
.set noat
.set nomacro

# @routine 80089374 RiderGroundSettle
# WHAT IT DOES: Settles a rider against the course: walls push him out, the board
#   lies along the snow under it, and its corners get their shadows.
# HOW: Walls of kind 1 leave bit 1 in touches, those of kind 3 bit 0x200. Under the
#   flags 0x7C000 he is one wide circle; else both ends of the board are tried
#   too, and the board is turned to lie between where they end up. Then, three
#   times over, the board's pitch is taken from the ground under its ends, unless
#   flag 4 holds it. height_over_board is how high he stands over the board,
#   corner_lift what the lowest corner still has to be lifted, slope_pitch and
#   slope_roll the slope along and across.
# Entry: the rider. Exit: 1 if he is on the snow, else 0.
.section .text.RiderGroundSettle, "ax", @progbits
.globl RiderGroundSettle
RiderGroundSettle:
    addiu $sp, $sp, -0x1F8
    sw $s4, 0x40($sp)
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    move $s4, $a0
    sb $zero, 0x500($a0)
    lw $a2, 0x24($s4)
    lw $a1, 0x1C($s4)
    lh $a0, 0x502($a0)
    jal GroundCellFind
     nop
    lw $a1, 0x1C($s4)
    lw $a2, 0x24($s4)
    sll $a0, $v0, 16
    sra $t6, $a0, 16
    li $t7, 0x2
    addiu $t8, $sp, 0x118
    addiu $t9, $sp, 0x114
    addiu $t0, $sp, 0x110
    addiu $t1, $sp, 0x10C
    sw $t1, 0x20($sp)
    sw $t0, 0x1C($sp)
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    move $a0, $t6
    jal GroundKindWallsPush
     lui $a3, 0x6                         # 0x00060000
    lw $t2, 0x118($sp)
    lui $at, 0x7                         # 0x00070000
    bne $t2, $zero, 1f
     nop
    lw $t3, 0x114($sp)
    nop
    beq $t3, $zero, 2f
     nop
1:
    lw $t4, 0x1C($s4)
    lw $t5, 0x118($sp)
    lw $t7, 0x24($s4)
    addu $t6, $t4, $t5
    sw $t6, 0x1C($s4)
    lw $t8, 0x114($sp)
    nop
    addu $t9, $t7, $t8
    sw $t9, 0x24($s4)
2:
    lw $t0, 0x2FC($s4)
    ori $at, $at, 0xC000
    and $t1, $t0, $at
    beq $t1, $zero, 6f
     nop
    lh $a0, 0x502($s4)
    lw $a1, 0x1C($s4)
    lw $a2, 0x24($s4)
    jal GroundCellFind
     nop
    lw $a1, 0x1C($s4)
    lw $a2, 0x24($s4)
    sll $a0, $v0, 16
    lui $s0, 0xC                         # 0x000C0000
    sra $t2, $a0, 16
    li $t3, 0x1
    addiu $t4, $sp, 0x118
    addiu $t5, $sp, 0x114
    addiu $s7, $s4, 0x2C8
    addiu $fp, $s4, 0x2CC
    sw $fp, 0x20($sp)
    sw $s7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    move $a0, $t2
    jal GroundKindWallsPush
     move $a3, $s0
    lw $t6, 0x118($sp)
    lw $t7, 0x114($sp)
    bne $t6, $zero, 3f
     nop
    beq $t7, $zero, 4f
     nop
3:
    lw $t8, 0x1C($s4)
    lw $t9, 0x118($sp)
    lw $t1, 0x24($s4)
    addu $t0, $t8, $t9
    sw $t0, 0x1C($s4)
    lw $t2, 0x114($sp)
    lhu $t4, 0x2C6($s4)
    addu $t3, $t1, $t2
    ori $t5, $t4, 0x1
    sw $t3, 0x24($s4)
    sh $t5, 0x2C6($s4)
4:
    lh $a0, 0x502($s4)
    lw $a1, 0x1C($s4)
    lw $a2, 0x24($s4)
    jal GroundCellFind
     nop
    lw $a1, 0x1C($s4)
    lw $a2, 0x24($s4)
    sll $a0, $v0, 16
    sra $t6, $a0, 16
    li $t7, 0x3
    addiu $t8, $sp, 0x118
    addiu $t9, $sp, 0x114
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    move $a0, $t6
    sw $fp, 0x20($sp)
    sw $s7, 0x1C($sp)
    jal GroundKindWallsPush
     move $a3, $s0
    lw $t0, 0x118($sp)
    lw $t1, 0x114($sp)
    bne $t0, $zero, 5f
     nop
    beq $t1, $zero, 21f
     nop
5:
    lw $t2, 0x1C($s4)
    lw $t3, 0x118($sp)
    lw $t5, 0x24($s4)
    addu $t4, $t2, $t3
    sw $t4, 0x1C($s4)
    lw $t6, 0x114($sp)
    lhu $t8, 0x2C6($s4)
    addu $t7, $t5, $t6
    ori $t9, $t8, 0x200
    sw $t7, 0x24($s4)
    b 21f
     sh $t9, 0x2C6($s4)
6:
    lh $a0, 0x502($s4)
    lw $a1, 0x1C($s4)
    lw $a2, 0x24($s4)
    jal GroundCellFind
     nop
    lw $a1, 0x1C($s4)
    lw $a2, 0x24($s4)
    lui $s0, 0x7                         # 0x00078000
    sll $a0, $v0, 16
    ori $s0, $s0, 0x8000
    sra $t0, $a0, 16
    li $t1, 0x1
    addiu $t2, $sp, 0x118
    addiu $t3, $sp, 0x114
    addiu $s7, $s4, 0x2C8
    addiu $fp, $s4, 0x2CC
    sw $fp, 0x20($sp)
    sw $s7, 0x1C($sp)
    sw $t3, 0x18($sp)
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    move $a0, $t0
    jal GroundKindWallsPush
     move $a3, $s0
    lw $t4, 0x118($sp)
    lw $t5, 0x114($sp)
    bne $t4, $zero, 7f
     nop
    beq $t5, $zero, 8f
     nop
7:
    lhu $t6, 0x2C6($s4)
    lw $t8, 0x1C($s4)
    ori $t7, $t6, 0x1
    sh $t7, 0x2C6($s4)
    lw $t9, 0x118($sp)
    lw $t1, 0x24($s4)
    addu $t0, $t8, $t9
    sw $t0, 0x1C($s4)
    lw $t2, 0x114($sp)
    nop
    addu $t3, $t1, $t2
    sw $t3, 0x24($s4)
8:
    lh $a0, 0x502($s4)
    lw $a1, 0x1C($s4)
    lw $a2, 0x24($s4)
    jal GroundCellFind
     nop
    lw $a1, 0x1C($s4)
    lw $a2, 0x24($s4)
    sll $a0, $v0, 16
    sra $t4, $a0, 16
    li $t5, 0x3
    addiu $t6, $sp, 0x118
    addiu $t7, $sp, 0x114
    sw $t7, 0x18($sp)
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    move $a0, $t4
    sw $fp, 0x20($sp)
    sw $s7, 0x1C($sp)
    jal GroundKindWallsPush
     move $a3, $s0
    lw $t8, 0x118($sp)
    lw $t9, 0x114($sp)
    bne $t8, $zero, 9f
     nop
    beq $t9, $zero, 10f
     nop
9:
    lhu $t0, 0x2C6($s4)
    lw $t2, 0x1C($s4)
    ori $t1, $t0, 0x200
    sh $t1, 0x2C6($s4)
    lw $t3, 0x118($sp)
    lw $t5, 0x24($s4)
    addu $t4, $t2, $t3
    sw $t4, 0x1C($s4)
    lw $t6, 0x114($sp)
    nop
    addu $t7, $t5, $t6
    sw $t7, 0x24($s4)
10:
    lh $a0, 0x2EC($s4)
    jal Sine
     nop
    lh $a0, 0x2EC($s4)
    jal Cosine
     move $s1, $v0
    subu $t2, $zero, $s1
    sra $t4, $t2, 31
    sra $t8, $v0, 31
    sra $t0, $s1, 31
    lui $s6, 0x4                         # 0x0004C000
    move $s5, $zero
    ori $s6, $s6, 0xC000
    sw $t0, 0x68($sp)
    sw $t8, 0x70($sp)
    sw $t4, 0x58($sp)
    sw $t2, 0x5C($sp)
    move $s2, $zero
    sw $v0, 0x74($sp)
    sw $s1, 0x6C($sp)
    sll $s1, $s2, 2
11:
    subu $s1, $s1, $s2
    lui $t3, %hi(board_points)
    addiu $t3, $t3, %lo(board_points)
    sll $s1, $s1, 2
    addu $s3, $s1, $t3
    lw $a1, 0x0($s3)
    lw $a2, 0x70($sp)
    lw $a3, 0x74($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a1, 0x8($s3)
    lw $a2, 0x68($sp)
    lw $a3, 0x6C($sp)
    sw $v0, 0x98($sp)
    sw $v1, 0x9C($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t9, 0x9C($sp)
    lw $t8, 0x98($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    addiu $t0, $sp, 0x130
    addu $s0, $s1, $t0
    sw $v1, 0x0($s0)
    lw $a1, 0x0($s3)
    lw $a3, 0x5C($sp)
    lw $a2, 0x58($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a1, 0x8($s3)
    lw $a2, 0x70($sp)
    lw $a3, 0x74($sp)
    sw $v0, 0x98($sp)
    sw $v1, 0x9C($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t7, 0x9C($sp)
    lw $t6, 0x98($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    sw $v1, 0x8($s0)
    lw $t3, 0x1C($s4)
    lw $t5, 0x0($s0)
    nop
    addu $a1, $t5, $t3
    sw $a1, 0x0($s0)
    lw $t9, 0x24($s4)
    nop
    addu $a2, $v1, $t9
    sw $a2, 0x8($s0)
    lh $a0, 0x502($s4)
    jal GroundCellFind
     nop
    lw $a1, 0x0($s0)
    lw $a2, 0x8($s0)
    sll $a0, $v0, 16
    sra $t1, $a0, 16
    li $t2, 0x1
    addiu $t4, $sp, 0x118
    addiu $t6, $sp, 0x114
    sw $t6, 0x18($sp)
    sw $t4, 0x14($sp)
    sw $t2, 0x10($sp)
    move $a0, $t1
    sw $fp, 0x20($sp)
    sw $s7, 0x1C($sp)
    jal GroundKindWallsPush
     move $a3, $s6
    lw $t7, 0x118($sp)
    lw $t5, 0x114($sp)
    bne $t7, $zero, 12f
     nop
    beq $t5, $zero, 13f
     nop
12:
    lw $t3, 0x0($s0)
    lw $t8, 0x118($sp)
    lw $t0, 0x8($s0)
    addu $t9, $t3, $t8
    sw $t9, 0x0($s0)
    lw $t1, 0x114($sp)
    li $s5, 0x1
    addu $t2, $t0, $t1
    sw $t2, 0x8($s0)
    lhu $t4, 0x2C6($s4)
    nop
    ori $t6, $t4, 0x1
    sh $t6, 0x2C6($s4)
13:
    lh $a0, 0x502($s4)
    lw $a1, 0x0($s0)
    lw $a2, 0x8($s0)
    jal GroundCellFind
     nop
    lw $a1, 0x0($s0)
    lw $a2, 0x8($s0)
    sll $a0, $v0, 16
    sra $t7, $a0, 16
    li $t5, 0x3
    addiu $t3, $sp, 0x118
    addiu $t8, $sp, 0x114
    sw $t8, 0x18($sp)
    sw $t3, 0x14($sp)
    sw $t5, 0x10($sp)
    move $a0, $t7
    sw $fp, 0x20($sp)
    sw $s7, 0x1C($sp)
    jal GroundKindWallsPush
     move $a3, $s6
    lw $t9, 0x118($sp)
    lw $t0, 0x114($sp)
    bne $t9, $zero, 14f
     addiu $s2, $s2, 0x1
    beq $t0, $zero, 15f
     sll $t9, $s2, 16
14:
    lw $t1, 0x0($s0)
    lw $t2, 0x118($sp)
    lw $t6, 0x8($s0)
    addu $t4, $t1, $t2
    sw $t4, 0x0($s0)
    lw $t7, 0x114($sp)
    li $s5, 0x1
    addu $t5, $t6, $t7
    sw $t5, 0x8($s0)
    lhu $t3, 0x2C6($s4)
    nop
    ori $t8, $t3, 0x200
    sh $t8, 0x2C6($s4)
    sll $t9, $s2, 16
15:
    sra $s2, $t9, 16
    slti $at, $s2, 0x2
    bne $at, $zero, 11b
     sll $s1, $s2, 2
    beq $s5, $zero, 21f
     nop
    lw $a0, 0x13C($sp)
    lw $a1, 0x144($sp)
    lw $a2, 0x130($sp)
    lw $a3, 0x138($sp)
    jal DirectionBetween
     nop
    sh $v0, 0x2EC($s4)
    lw $t4, 0x130($sp)
    lw $t1, 0x13C($sp)
    sra $t6, $t4, 31
    addu $a1, $t1, $t4
    sltu $at, $a1, $t4
    sra $t2, $t1, 31
    addu $a0, $at, $t2
    addu $a0, $a0, $t6
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x2
    sw $v1, 0x1C($s4)
    lw $t9, 0x138($sp)
    lw $t8, 0x144($sp)
    sra $t4, $t9, 31
    addu $a1, $t8, $t9
    sltu $at, $a1, $t9
    sra $t0, $t8, 31
    addu $a0, $at, $t0
    addu $a0, $a0, $t4
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x2
    lh $a0, 0x2EC($s4)
    jal Sine
     sw $v1, 0x24($s4)
    lh $a0, 0x2EC($s4)
    jal Cosine
     move $s1, $v0
    subu $t3, $zero, $s1
    sra $t0, $t3, 31
    sra $t6, $v0, 31
    sra $t8, $s1, 31
    sw $t8, 0x68($sp)
    sw $t6, 0x70($sp)
    sw $t0, 0x58($sp)
    sw $t3, 0x5C($sp)
    move $s2, $zero
    sw $v0, 0x74($sp)
    sw $s1, 0x6C($sp)
    sll $s1, $s2, 2
16:
    subu $s1, $s1, $s2
    lui $t4, %hi(board_points)
    addiu $t4, $t4, %lo(board_points)
    sll $s1, $s1, 2
    addu $s3, $s1, $t4
    lw $a1, 0x0($s3)
    lw $a2, 0x70($sp)
    lw $a3, 0x74($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a1, 0x8($s3)
    lw $a2, 0x68($sp)
    lw $a3, 0x6C($sp)
    sw $v0, 0x98($sp)
    sw $v1, 0x9C($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t7, 0x9C($sp)
    lw $t6, 0x98($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    addiu $t8, $sp, 0x130
    addu $s0, $s1, $t8
    sw $v1, 0x0($s0)
    lw $a1, 0x0($s3)
    lw $a3, 0x5C($sp)
    lw $a2, 0x58($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a1, 0x8($s3)
    lw $a2, 0x70($sp)
    lw $a3, 0x74($sp)
    sw $v0, 0x98($sp)
    sw $v1, 0x9C($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t5, 0x9C($sp)
    lw $t4, 0x98($sp)
    addu $a1, $v1, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    sw $v1, 0x8($s0)
    lw $t2, 0x1C($s4)
    lw $t1, 0x0($s0)
    nop
    addu $a1, $t1, $t2
    sw $a1, 0x0($s0)
    lw $t7, 0x24($s4)
    nop
    addu $a2, $v1, $t7
    sw $a2, 0x8($s0)
    lh $a0, 0x502($s4)
    jal GroundCellFind
     nop
    lw $a1, 0x0($s0)
    lw $a2, 0x8($s0)
    sll $a0, $v0, 16
    sra $t9, $a0, 16
    li $t3, 0x1
    addiu $t0, $sp, 0x118
    addiu $t4, $sp, 0x114
    sw $t4, 0x18($sp)
    sw $t0, 0x14($sp)
    sw $t3, 0x10($sp)
    move $a0, $t9
    sw $fp, 0x20($sp)
    sw $s7, 0x1C($sp)
    jal GroundKindWallsPush
     move $a3, $s6
    lw $t5, 0x118($sp)
    lw $t1, 0x114($sp)
    bne $t5, $zero, 17f
     nop
    beq $t1, $zero, 18f
     nop
17:
    lw $t2, 0x1C($s4)
    lw $t6, 0x118($sp)
    lw $t8, 0x24($s4)
    addu $t7, $t2, $t6
    sw $t7, 0x1C($s4)
    lw $t9, 0x114($sp)
    nop
    addu $t3, $t8, $t9
    sw $t3, 0x24($s4)
18:
    lh $a0, 0x502($s4)
    lw $a1, 0x0($s0)
    lw $a2, 0x8($s0)
    jal GroundCellFind
     nop
    lw $a1, 0x0($s0)
    lw $a2, 0x8($s0)
    sll $a0, $v0, 16
    sra $t0, $a0, 16
    li $t4, 0x3
    addiu $t5, $sp, 0x118
    addiu $t1, $sp, 0x114
    sw $t1, 0x18($sp)
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    move $a0, $t0
    sw $fp, 0x20($sp)
    sw $s7, 0x1C($sp)
    jal GroundKindWallsPush
     move $a3, $s6
    lw $t2, 0x118($sp)
    addiu $s2, $s2, 0x1
    bne $t2, $zero, 19f
     sll $t5, $s2, 16
    lw $t6, 0x114($sp)
    nop
    beq $t6, $zero, 20f
     nop
19:
    lw $t7, 0x1C($s4)
    lw $t8, 0x118($sp)
    lw $t3, 0x24($s4)
    addu $t9, $t7, $t8
    sw $t9, 0x1C($s4)
    lw $t0, 0x114($sp)
    nop
    addu $t4, $t3, $t0
    sw $t4, 0x24($s4)
20:
    sra $s2, $t5, 16
    slti $at, $s2, 0x2
    bne $at, $zero, 16b
     sll $s1, $s2, 2
21:
    lh $a0, 0x2EE($s4)
    jal Sine
     nop
    lh $a0, 0x2EE($s4)
    jal Cosine
     move $s1, $v0
    lui $t2, %hi(board_points+0x48)
    lw $a1, %lo(board_points+0x48)($t2)
    move $a3, $v0
    sra $a2, $v0, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lui $t6, %hi(board_points+0x4C)
    lw $a1, %lo(board_points+0x4C)($t6)
    subu $a3, $zero, $s1
    sra $a2, $a3, 31
    sw $v0, 0x98($sp)
    sw $v1, 0x9C($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t9, 0x9C($sp)
    lw $t8, 0x98($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    sw $v1, 0xB8($sp)
    lw $s6, 0x5C($s4)
    lw $a2, 0x24($s4)
    lw $a1, 0x1C($s4)
    lh $a0, 0x502($s4)
    jal GroundCellFind
     nop
    sh $v0, 0x502($s4)
    lh $a0, 0x502($s4)
    lw $a1, 0x1C($s4)
    lw $a2, 0x24($s4)
    jal GroundHeight
     nop
    slt $at, $s6, $v0
    beq $at, $zero, 22f
     addiu $fp, $sp, 0x1D8
    move $s6, $v0
22:
    sw $s6, 0xB4($sp)
    sh $zero, 0xAC($sp)
    addiu $s7, $sp, 0xF0
    addiu $s5, $sp, 0xC0
    addiu $s3, $sp, 0xD8
23:
    lh $a0, 0x2EA($s4)
    jal Sine
     nop
    lh $a0, 0x2EA($s4)
    jal Cosine
     move $s1, $v0
    lui $t0, %hi(board_points+0x64)
    lw $a1, %lo(board_points+0x64)($t0)
    move $s0, $v0
    move $a3, $s1
    sra $a2, $s1, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lui $t4, %hi(board_points+0x68)
    lw $a1, %lo(board_points+0x68)($t4)
    sw $v0, 0x98($sp)
    sw $v1, 0x9C($sp)
    move $a3, $s0
    sra $a2, $s0, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t3, 0x9C($sp)
    lw $t2, 0x98($sp)
    addu $a1, $v1, $t3
    sltu $at, $a1, $t3
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t2
    sw $v1, 0xBC($sp)
    lh $a2, 0x2EC($s4)
    lh $a1, 0x2EA($s4)
    jal TurnXY
     move $a0, $fp
    move $s2, $zero
    sll $s1, $s2, 2
24:
    subu $s1, $s1, $s2
    sll $s1, $s1, 2
    lui $t6, %hi(board_points)
    addiu $t7, $sp, 0x130
    addu $s0, $s1, $t7
    addiu $t6, $t6, %lo(board_points)
    addiu $t1, $s1, 0x18
    addu $a1, $t1, $t6
    move $a2, $s0
    jal TurnPoint
     move $a0, $fp
    lw $t8, 0x0($s0)
    lw $t9, 0x1C($s4)
    lw $t4, 0x4($s0)
    addu $a1, $t8, $t9
    addu $t2, $t4, $s6
    sw $a1, 0x0($s0)
    sw $t2, 0x4($s0)
    lw $t5, 0x24($s4)
    lw $t3, 0x8($s0)
    nop
    addu $a2, $t3, $t5
    sw $a2, 0x8($s0)
    lh $a0, 0x502($s4)
    jal GroundCellFind
     nop
    sll $a0, $v0, 16
    sra $t6, $a0, 16
    lw $a1, 0x0($s0)
    lw $a2, 0x8($s0)
    jal GroundHeight
     move $a0, $t6
    sll $a0, $s2, 2
    addu $t7, $s3, $a0
    sw $v0, 0x0($t7)
    lw $a2, 0x4($s0)
    addu $a3, $s7, $a0
    addu $t8, $s5, $a0
    subu $a1, $v0, $a2
    sw $v0, 0x0($a3)
    bgez $a1, 25f
     sw $a1, 0x0($t8)
    sw $a2, 0x0($a3)
25:
    addiu $s2, $s2, 0x1
    sll $t9, $s2, 16
    sra $s2, $t9, 16
    slti $at, $s2, 0x6
    bne $at, $zero, 24b
     sll $s1, $s2, 2
    lw $t4, 0xE0($sp)
    lw $t5, 0xD8($sp)
    sra $t2, $t4, 31
    addu $a1, $t4, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $t2
    sra $t6, $t5, 31
    addu $a0, $a0, $t6
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x2
    lw $t8, 0xE4($sp)
    lw $t9, 0xDC($sp)
    sra $t0, $t8, 31
    addu $a1, $t8, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $t0
    sra $t4, $t9, 31
    sw $v1, 0xE8($sp)
    addu $a0, $a0, $t4
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x2
    lw $a0, 0xC4($sp)
    lw $a1, 0xC0($sp)
    lw $t3, 0xF4($sp)
    slt $at, $a1, $a0
    beq $at, $zero, 26f
     sw $v1, 0xEC($sp)
    lw $t6, 0xDC($sp)
    move $a1, $a0
    sw $t3, 0xF0($sp)
    sw $t6, 0xD8($sp)
26:
    lw $v0, 0xCC($sp)
    lw $t7, 0xC8($sp)
    nop
    slt $at, $t7, $v0
    beq $at, $zero, 27f
     nop
    lw $t8, 0xFC($sp)
    lw $t9, 0xE4($sp)
    sw $v0, 0xC8($sp)
    sw $t8, 0xF8($sp)
    sw $t9, 0xE0($sp)
27:
    lw $v0, 0xD4($sp)
    lw $t0, 0xD0($sp)
    nop
    slt $at, $t0, $v0
    beq $at, $zero, 28f
     nop
    lw $t1, 0x104($sp)
    sw $v0, 0xD0($sp)
    sw $t1, 0x100($sp)
28:
    bltz $a1, 30f
     nop
    lw $t4, 0xC8($sp)
    nop
    bltz $t4, 30f
     nop
    sw $a1, 0xC0($sp)
    lw $t5, 0x2FC($s4)
    lw $t3, 0xF0($sp)
    andi $t2, $t5, 0x4
    bne $t2, $zero, 29f
     lw $t9, 0xF8($sp)
    lw $a1, 0xBC($sp)
    lw $t6, 0xF8($sp)
    subu $a1, $zero, $a1
    sll $t7, $a1, 1
    subu $a0, $t3, $t6
    subu $a0, $zero, $a0
    jal DirectionOfLine
     move $a1, $t7
    andi $t8, $v0, 0xFFF
    sh $t8, 0x2EA($s4)
    lw $t9, 0xF8($sp)
29:
    lw $t4, 0xF0($sp)
    sra $t0, $t9, 31
    addu $a1, $t9, $t4
    sltu $at, $a1, $t4
    addu $a0, $at, $t0
    sra $t2, $t4, 31
    addu $a0, $a0, $t2
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x2
    b 34f
     sw $v1, 0xB4($sp)
30:
    bltz $a1, 32f
     sw $a1, 0xC0($sp)
    lw $t6, 0x2FC($s4)
    lw $t8, 0xF0($sp)
    andi $t7, $t6, 0x4
    bne $t7, $zero, 31f
     lw $t0, 0x100($sp)
    lw $t9, 0x100($sp)
    lw $a1, 0xBC($sp)
    subu $a0, $t8, $t9
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    andi $t4, $v0, 0xFFF
    sh $t4, 0x2EA($s4)
    lw $t0, 0x100($sp)
31:
    b 34f
     sw $t0, 0xB4($sp)
32:
    lw $t1, 0xC8($sp)
    nop
    bltz $t1, 35f
     lh $v0, 0xAC($sp)
    lw $t2, 0x2FC($s4)
    lw $t5, 0x100($sp)
    andi $t3, $t2, 0x4
    bne $t3, $zero, 33f
     lw $t8, 0x100($sp)
    lw $t6, 0xF8($sp)
    lw $a1, 0xBC($sp)
    subu $a0, $t5, $t6
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    andi $t7, $v0, 0xFFF
    sh $t7, 0x2EA($s4)
    lw $t8, 0x100($sp)
33:
    nop
    sw $t8, 0xB4($sp)
34:
    lh $v0, 0xAC($sp)
35:
    nop
    addiu $v0, $v0, 0x1
    sll $t9, $v0, 16
    sra $t4, $t9, 16
    slti $at, $t4, 0x3
    bne $at, $zero, 23b
     sh $t4, 0xAC($sp)
    lw $a1, 0xBC($sp)
    lw $t1, 0xD8($sp)
    lw $t2, 0xE0($sp)
    subu $a1, $zero, $a1
    sll $t0, $a1, 1
    subu $a0, $t1, $t2
    move $a1, $t0
    jal DirectionOfLine
     subu $a0, $zero, $a0
    sh $v0, 0x2F0($s4)
    lw $a1, 0xB8($sp)
    lw $t5, 0xEC($sp)
    lw $t3, 0xE8($sp)
    subu $a1, $zero, $a1
    sll $t6, $a1, 1
    subu $a0, $t3, $t5
    subu $a0, $zero, $a0
    jal DirectionOfLine
     move $a1, $t6
    lh $a1, 0x2EA($s4)
    lh $a2, 0x2EC($s4)
    lh $a3, 0x2EE($s4)
    sh $v0, 0x2F4($s4)
    sw $zero, 0x64($s4)
    jal TurnZXY
     move $a0, $fp
    move $s2, $zero
    sll $s1, $s2, 2
36:
    subu $s1, $s1, $s2
    sll $s1, $s1, 2
    lui $t8, %hi(board_points)
    addiu $t9, $sp, 0x130
    addu $s0, $s1, $t9
    addiu $t8, $t8, %lo(board_points)
    addiu $t7, $s1, 0x18
    addu $a1, $t7, $t8
    move $a2, $s0
    jal TurnPoint
     move $a0, $fp
    lw $t4, 0x0($s0)
    lw $t0, 0x1C($s4)
    lw $t2, 0x8($s0)
    addu $a1, $t4, $t0
    sw $a1, 0x0($s0)
    lw $t3, 0x24($s4)
    lw $t6, 0x4($s0)
    addu $a2, $t2, $t3
    sw $a2, 0x8($s0)
    lw $t7, 0xB4($sp)
    lw $t9, 0x64($s4)
    addu $t8, $t6, $t7
    addu $t4, $t8, $t9
    sw $t4, 0x4($s0)
    lh $a0, 0x502($s4)
    jal GroundCellFind
     nop
    sll $a0, $v0, 16
    sra $t0, $a0, 16
    lw $a1, 0x0($s0)
    lw $a2, 0x8($s0)
    jal GroundHeight
     move $a0, $t0
    lw $a2, 0x4($s0)
    sll $t1, $s2, 2
    addu $a3, $s7, $t1
    slt $at, $a2, $v0
    beq $at, $zero, 37f
     sw $v0, 0x0($a3)
    lw $t2, 0x64($s4)
    nop
    addu $t5, $t2, $v0
    subu $t6, $t5, $a2
    sw $t6, 0x64($s4)
37:
    addiu $s2, $s2, 0x1
    sll $t7, $s2, 16
    sra $s2, $t7, 16
    slti $at, $s2, 0x4
    bne $at, $zero, 36b
     sll $s1, $s2, 2
    lw $v1, 0x20($s4)
    lw $t9, 0xB4($sp)
    nop
    subu $v0, $v1, $t9
    bgez $v0, 38f
     sw $v0, 0x58($s4)
    subu $t0, $v1, $v0
    sw $t0, 0x20($s4)
    move $v1, $t0
    sw $zero, 0x58($s4)
38:
    lw $v0, 0x58($s4)
    lw $a0, 0x60($s4)
    move $s6, $zero
    slt $at, $v0, $a0
    beq $at, $zero, 39f
     addu $t1, $v0, $s6
    lw $a1, 0x260($s4)
    subu $s6, $a0, $v0
    addiu $a1, $a1, 0xC00
    slt $at, $a1, $s6
    beq $at, $zero, 39f
     addu $t1, $v0, $s6
    move $s6, $a1
    addu $t1, $v0, $s6
39:
    addu $t2, $v1, $s6
    sw $t1, 0x58($s4)
    sw $t2, 0x20($s4)
    lh $a1, 0x1DE($sp)
    lw $a3, 0x68($s4)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v1, 0x18C($sp)
    lw $a3, 0x68($s4)
    lh $a1, 0x1E0($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v1, 0x190($sp)
    lw $a3, 0x68($s4)
    lh $a1, 0x1E2($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v1, 0x194($sp)
    lw $t2, 0x2FC($s4)
    addiu $s0, $sp, 0x178
    andi $t3, $t2, 0x400
    beq $t3, $zero, 40f
     nop
    lh $a2, 0x6E($s4)
    lh $a3, 0x70($s4)
    subu $a2, $zero, $a2
    subu $a3, $zero, $a3
    addiu $s0, $sp, 0x178
    sll $t7, $a3, 16
    sll $t5, $a2, 16
    lh $a1, 0x6C($s4)
    sra $a2, $t5, 16
    sra $a3, $t7, 16
    jal TurnZYX
     move $a0, $s0
    addiu $s2, $sp, 0x198
    move $a2, $s2
    move $a0, $s0
    jal TurnJoin
     move $a1, $fp
    b 41f
     addiu $s1, $sp, 0x1B8
40:
    lh $a1, 0x6C($s4)
    lh $a2, 0x6E($s4)
    lh $a3, 0x70($s4)
    jal TurnZYX
     move $a0, $s0
    addiu $s2, $sp, 0x198
    move $a0, $s2
    jal TurnY
     li $a1, 0x800
    addiu $s1, $sp, 0x1B8
    move $a2, $s1
    move $a0, $s2
    jal TurnJoin
     move $a1, $fp
    move $a0, $s0
    move $a1, $s1
    jal TurnJoin
     move $a2, $s2
41:
    lw $t9, 0x2FC($s4)
    lh $a1, 0x19E($sp)
    andi $t4, $t9, 0x400
    beq $t4, $zero, 42f
     nop
    lw $t1, 0x344($s4)
    lw $t2, 0x68($s4)
    lh $a1, 0x19E($sp)
    subu $a3, $t1, $t2
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lh $t5, 0x198($sp)
    sw $v0, 0x88($sp)
    sw $v1, 0x8C($sp)
    lw $a3, 0x340($s4)
    sra $a0, $t5, 31
    nor $a0, $a0, $zero
    sltiu $at, $t5, 0x1
    addu $a0, $a0, $at
    subu $a1, $zero, $t5
    jal __ll_mul
     sra $a2, $a3, 31
    sw $v0, 0x98($sp)
    sw $v1, 0x9C($sp)
    lw $a3, 0x348($s4)
    lh $a1, 0x1A4($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t5, 0x9C($sp)
    lw $t3, 0x8C($sp)
    addu $t1, $v1, $t5
    sltu $at, $t1, $t5
    lw $t4, 0x98($sp)
    addu $t0, $at, $v0
    addu $a1, $t1, $t3
    lw $t2, 0x88($sp)
    sltu $at, $a1, $t3
    addu $t0, $t0, $t4
    addu $a0, $at, $t0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t2
    sw $v1, 0x124($sp)
    lw $t8, 0x68($s4)
    lw $t7, 0x344($s4)
    lh $a1, 0x1A0($sp)
    subu $a3, $t7, $t8
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lh $t5, 0x19A($sp)
    sw $v0, 0x88($sp)
    sw $v1, 0x8C($sp)
    lw $a3, 0x340($s4)
    sra $a0, $t5, 31
    nor $a0, $a0, $zero
    sltiu $at, $t5, 0x1
    addu $a0, $a0, $at
    subu $a1, $zero, $t5
    jal __ll_mul
     sra $a2, $a3, 31
    sw $v0, 0x98($sp)
    sw $v1, 0x9C($sp)
    lw $a3, 0x348($s4)
    lh $a1, 0x1A6($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t7, 0x9C($sp)
    lw $t5, 0x8C($sp)
    addu $t9, $v1, $t7
    sltu $at, $t9, $t7
    lw $t6, 0x98($sp)
    addu $t8, $at, $v0
    addu $a1, $t9, $t5
    lw $t4, 0x88($sp)
    sltu $at, $a1, $t5
    addu $t8, $t8, $t6
    addu $a0, $at, $t8
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    lw $t0, 0x344($s4)
    lw $t1, 0x68($s4)
    lh $a1, 0x1A2($sp)
    subu $a3, $t0, $t1
    move $s7, $v1
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lh $t6, 0x19C($sp)
    sw $v0, 0x88($sp)
    sw $v1, 0x8C($sp)
    lw $a3, 0x340($s4)
    sra $a0, $t6, 31
    nor $a0, $a0, $zero
    sltiu $at, $t6, 0x1
    addu $a0, $a0, $at
    subu $a1, $zero, $t6
    jal __ll_mul
     sra $a2, $a3, 31
    sw $v0, 0x98($sp)
    sw $v1, 0x9C($sp)
    lw $a3, 0x348($s4)
    lh $a1, 0x1A8($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t5, 0x9C($sp)
    lw $t3, 0x8C($sp)
    addu $t1, $v1, $t5
    sltu $at, $t1, $t5
    lw $t4, 0x98($sp)
    addu $t0, $at, $v0
    addu $a1, $t1, $t3
    lw $t2, 0x88($sp)
    sltu $at, $a1, $t3
    addu $t0, $t0, $t4
    addu $a0, $at, $t0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t2
    lh $a2, 0x33C($s4)
    lh $a3, 0x33E($s4)
    subu $a2, $zero, $a2
    subu $a3, $zero, $a3
    sll $t8, $a3, 16
    sll $t6, $a2, 16
    lh $a1, 0x33A($s4)
    move $s5, $v1
    sra $a2, $t6, 16
    sra $a3, $t8, 16
    jal TurnXYZ
     move $a0, $s1
    b 43f
     lw $t2, 0x124($sp)
42:
    lw $t5, 0x344($s4)
    lw $t0, 0x68($s4)
    sra $a0, $a1, 31
    subu $a3, $t5, $t0
    jal __ll_mul
     sra $a2, $a3, 31
    sw $v0, 0x88($sp)
    sw $v1, 0x8C($sp)
    lw $a3, 0x340($s4)
    lh $a1, 0x198($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    sw $v0, 0x98($sp)
    sw $v1, 0x9C($sp)
    lw $a3, 0x348($s4)
    lh $a1, 0x1A4($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t9, 0x9C($sp)
    lw $t1, 0x8C($sp)
    addu $t5, $v1, $t9
    sltu $at, $t5, $t9
    lw $t8, 0x98($sp)
    addu $t4, $at, $v0
    addu $a1, $t5, $t1
    lw $t0, 0x88($sp)
    sltu $at, $a1, $t1
    addu $t4, $t4, $t8
    addu $a0, $at, $t4
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t0
    sw $v1, 0x124($sp)
    lw $t7, 0x68($s4)
    lw $t6, 0x344($s4)
    lh $a1, 0x1A0($sp)
    subu $a3, $t6, $t7
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    sw $v0, 0x88($sp)
    sw $v1, 0x8C($sp)
    lw $a3, 0x340($s4)
    lh $a1, 0x19A($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    sw $v0, 0x98($sp)
    sw $v1, 0x9C($sp)
    lw $a3, 0x348($s4)
    lh $a1, 0x1A6($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t3, 0x9C($sp)
    lw $t9, 0x8C($sp)
    addu $t7, $v1, $t3
    sltu $at, $t7, $t3
    lw $t2, 0x98($sp)
    addu $t6, $at, $v0
    addu $a1, $t7, $t9
    lw $t8, 0x88($sp)
    sltu $at, $a1, $t9
    addu $t6, $t6, $t2
    addu $a0, $at, $t6
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lw $t4, 0x344($s4)
    lw $t5, 0x68($s4)
    lh $a1, 0x1A2($sp)
    subu $a3, $t4, $t5
    move $s7, $v1
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    sw $v0, 0x88($sp)
    sw $v1, 0x8C($sp)
    lw $a3, 0x340($s4)
    lh $a1, 0x19C($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    sw $v0, 0x98($sp)
    sw $v1, 0x9C($sp)
    lw $a3, 0x348($s4)
    lh $a1, 0x1A8($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t9, 0x9C($sp)
    lw $t1, 0x8C($sp)
    addu $t5, $v1, $t9
    sltu $at, $t5, $t9
    lw $t8, 0x98($sp)
    addu $t4, $at, $v0
    addu $a1, $t5, $t1
    lw $t0, 0x88($sp)
    sltu $at, $a1, $t1
    addu $t4, $t4, $t8
    addu $a0, $at, $t4
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t0
    lh $a1, 0x33A($s4)
    lh $a2, 0x33C($s4)
    lh $a3, 0x33E($s4)
    move $s5, $v1
    jal TurnXYZ
     move $a0, $s1
    lw $t2, 0x124($sp)
43:
    lw $t3, 0x1C($s4)
    lw $t7, 0x18C($sp)
    addu $t6, $t2, $t3
    addu $t8, $t6, $t7
    sw $t8, 0x124($sp)
    lw $t9, 0x20($s4)
    lw $t5, 0x58($s4)
    lw $t1, 0x64($s4)
    addu $t4, $s7, $t9
    lw $t3, 0x190($sp)
    lw $t6, 0x24($s4)
    subu $t0, $t4, $t5
    lw $t8, 0x194($sp)
    addu $t2, $t0, $t1
    ori $at, $zero, 0xA000
    addu $s7, $t2, $t3
    addu $t7, $s5, $t6
    addu $s7, $s7, $at
    move $a0, $s1
    move $a1, $s2
    move $a2, $fp
    jal TurnJoin
     addu $s5, $t7, $t8
    lui $s6, 0x2                         # 0x0002C000
    ori $s6, $s6, 0xC000
    move $s2, $zero
    sll $s1, $s2, 2
44:
    subu $s1, $s1, $s2
    sll $s1, $s1, 2
    addu $s0, $s4, $s1
    lui $t4, %hi(board_points)
    addiu $t4, $t4, %lo(board_points)
    addiu $s3, $s0, 0x4A0
    addiu $t9, $s1, 0x6C
    addu $a1, $t9, $t4
    move $a2, $s3
    jal TurnPoint
     move $a0, $fp
    lw $t0, 0x124($sp)
    lw $t5, 0x4A0($s0)
    lw $t2, 0x4A4($s0)
    lw $t6, 0x4A8($s0)
    addu $t1, $t5, $t0
    addu $t3, $t2, $s7
    addu $t7, $t6, $s5
    sw $t1, 0x4A0($s0)
    sw $t3, 0x4A4($s0)
    sw $t7, 0x4A8($s0)
    lw $at, 0x0($s3)
    nop
    sw $at, 0x468($s0)
    lw $t9, 0x4($s3)
    lw $a1, 0x468($s0)
    sw $t9, 0x46C($s0)
    lw $a2, 0x8($s3)
    nop
    sw $a2, 0x470($s0)
    lh $a0, 0x502($s4)
    jal GroundCellFind
     nop
    sll $a0, $v0, 16
    sra $t4, $a0, 16
    lw $a1, 0x468($s0)
    lw $a2, 0x470($s0)
    jal GroundHeight
     move $a0, $t4
    lw $t0, 0x4A4($s0)
    addu $t5, $v0, $s6
    slt $at, $t5, $t0
    bne $at, $zero, 45f
     sw $v0, 0x46C($s0)
    lbu $t1, 0x500($s4)
    li $t2, 0x1
    sllv $t3, $t2, $s2
    or $t6, $t1, $t3
    sb $t6, 0x500($s4)
45:
    addiu $s2, $s2, 0x1
    sll $t7, $s2, 16
    sra $s2, $t7, 16
    slti $at, $s2, 0x4
    bne $at, $zero, 44b
     sll $s1, $s2, 2
    jal RiderFindPointAbove
     move $a0, $s4
    lw $t9, 0x58($s4)
    lui $at, 0x6                         # 0x00060000
    bne $t9, $at, 46f
     nop
    lw $t4, 0x2FC($s4)
    li $v0, 0x1
    ori $t5, $t4, 0x1
    b 48f
     sw $t5, 0x2FC($s4)
46:
    lw $t0, 0x2FC($s4)
    li $at, -0x2
    and $t2, $t0, $at
    sll $t3, $t2, 7
    bgez $t3, 47f
     sw $t2, 0x2FC($s4)
    lh $t6, 0x2F4($s4)
    nop
    sh $t6, 0x2EE($s4)
    lh $t7, 0x2EE($s4)
    nop
    andi $t8, $t7, 0xFFF
    sh $t8, 0x2EE($s4)
    lh $v0, 0x2EE($s4)
    nop
    slti $at, $v0, 0x801
    bne $at, $zero, 47f
     addiu $t9, $v0, -0x1000
    sh $t9, 0x2EE($s4)
47:
    move $v0, $zero
48:
    lw $ra, 0x54($sp)
    lw $s0, 0x30($sp)
    lw $s1, 0x34($sp)
    lw $s2, 0x38($sp)
    lw $s3, 0x3C($sp)
    lw $s4, 0x40($sp)
    lw $s5, 0x44($sp)
    lw $s6, 0x48($sp)
    lw $s7, 0x4C($sp)
    lw $fp, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x1F8
