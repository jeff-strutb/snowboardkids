# A rider's body: from the turns of his joints to a matrix and a place for
# every part of him.

.set noreorder
.set noat
.set nomacro

# @routine 80086170 RiderBodyBuild
# WHAT IT DOES: Builds a rider's body for this frame: a turn and a place for
#   each of his joints.
# HOW: Turns each joint's three angles into a matrix (squashed flat by squash
#   eighths under flag 0x200000), puts the body's lean and the slope on it, then
#   hangs the places on one another from the hips out. Flag 0x400 is the rider
#   on the other foot: every joint takes the turn of its twin, left for right.
#   Last all turns are cut to a quarter, the size the models are drawn at. The
#   place is worked out after the two joints that hang free, 0 and 1.
# Entry: the rider. Exit: nothing.
.section .text.RiderBodyBuild, "ax", @progbits
.globl RiderBodyBuild
RiderBodyBuild:
    addiu $sp, $sp, -0x2E0
    sw $s1, 0x1C($sp)
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    lw $t9, 0x2FC($a0)
    lh $t6, 0x2EA($a0)
    lh $t7, 0x2EC($a0)
    lh $t8, 0x2EE($a0)
    andi $t4, $t9, 0x400
    move $s1, $a0
    sh $t6, 0x288($a0)
    sh $t7, 0x28A($a0)
    beq $t4, $zero, 26f
     sh $t8, 0x28C($a0)
    sw $a0, 0x2E0($sp)
    lh $t5, 0x450($a0)
    move $fp, $zero
    blez $t5, 20f
     move $s4, $a0
    addiu $s0, $sp, 0x110
    sw $a0, 0x2E0($sp)
    li $s7, 0x14
1:
    lbu $t6, 0x339($s4)
    lw $s1, 0x2E0($sp)
    multu $t6, $s7
    mflo $t7
    addu $t8, $s1, $t7
    lh $a0, 0x33A($t8)
    jal Sine
     nop
    lbu $t4, 0x339($s4)
    lw $t9, 0x2E0($sp)
    multu $t4, $s7
    move $s5, $v0
    mflo $t5
    addu $t6, $t9, $t5
    lh $a0, 0x33A($t6)
    jal Cosine
     nop
    lbu $t8, 0x339($s4)
    lw $t7, 0x2E0($sp)
    multu $t8, $s7
    move $s3, $v0
    mflo $t4
    addu $t9, $t7, $t4
    lh $a0, 0x33C($t9)
    nop
    subu $a0, $zero, $a0
    sll $t5, $a0, 16
    jal Sine
     sra $a0, $t5, 16
    lbu $t7, 0x339($s4)
    lw $t8, 0x2E0($sp)
    multu $t7, $s7
    move $s6, $v0
    mflo $t4
    addu $t9, $t8, $t4
    lh $a0, 0x33C($t9)
    nop
    subu $a0, $zero, $a0
    sll $t5, $a0, 16
    jal Cosine
     sra $a0, $t5, 16
    lbu $t8, 0x339($s4)
    lw $t7, 0x2E0($sp)
    multu $t8, $s7
    move $s2, $v0
    mflo $t4
    addu $t9, $t7, $t4
    lh $a0, 0x33E($t9)
    nop
    subu $a0, $zero, $a0
    sll $t5, $a0, 16
    jal Sine
     sra $a0, $t5, 16
    lbu $t7, 0x339($s4)
    lw $t8, 0x2E0($sp)
    multu $t7, $s7
    move $s1, $v0
    mflo $t4
    addu $t9, $t8, $t4
    lh $a0, 0x33E($t9)
    nop
    subu $a0, $zero, $a0
    sll $t5, $a0, 16
    jal Cosine
     sra $a0, $t5, 16
    multu $s2, $v0
    subu $t5, $zero, $s6
    sh $t5, 0x4($s0)
    addiu $fp, $fp, 0x1
    mflo $t7
    bgez $t7, 2f
     sra $t8, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t8, $at, 12
2:
    multu $s2, $s1
    sh $t8, 0x0($s0)
    mflo $t4
    bgez $t4, 3f
     sra $t9, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t9, $at, 12
3:
    multu $s5, $s6
    subu $t4, $zero, $s1
    sh $t9, 0x2($s0)
    mflo $a0
    bgez $a0, 4f
     sra $t6, $a0, 12
    addiu $at, $a0, 0xFFF
    sra $t6, $at, 12
4:
    multu $t6, $v0
    move $a0, $t6
    mflo $t7
    bgez $t7, 5f
     sra $t8, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t8, $at, 12
5:
    multu $s3, $t4
    mflo $t9
    bgez $t9, 6f
     sra $t5, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t5, $at, 12
6:
    multu $a0, $s1
    addu $t6, $t8, $t5
    sh $t6, 0x6($s0)
    mflo $t7
    bgez $t7, 7f
     sra $t4, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t4, $at, 12
7:
    multu $s3, $v0
    mflo $t9
    bgez $t9, 8f
     sra $t8, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t8, $at, 12
8:
    multu $s5, $s2
    addu $t5, $t4, $t8
    sh $t5, 0x8($s0)
    mflo $t6
    bgez $t6, 9f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
9:
    multu $s3, $s6
    sh $t7, 0xA($s0)
    lw $a1, 0x2E0($sp)
    mflo $a0
    bgez $a0, 10f
     sra $t9, $a0, 12
    addiu $at, $a0, 0xFFF
    sra $t9, $at, 12
10:
    multu $t9, $v0
    move $a0, $t9
    mflo $t4
    bgez $t4, 11f
     sra $t8, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t8, $at, 12
11:
    multu $s5, $s1
    mflo $t5
    bgez $t5, 12f
     sra $t6, $t5, 12
    addiu $at, $t5, 0xFFF
    sra $t6, $at, 12
12:
    multu $a0, $s1
    subu $t5, $zero, $s5
    addu $t7, $t8, $t6
    sh $t7, 0xC($s0)
    mflo $t9
    bgez $t9, 13f
     sra $t4, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t4, $at, 12
13:
    multu $t5, $v0
    mflo $t8
    bgez $t8, 14f
     sra $t6, $t8, 12
    addiu $at, $t8, 0xFFF
    sra $t6, $at, 12
14:
    multu $s3, $s2
    addu $t7, $t4, $t6
    sh $t7, 0xE($s0)
    mflo $t9
    bgez $t9, 15f
     sra $t5, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t5, $at, 12
15:
    sh $t5, 0x10($s0)
    lw $t8, 0x2FC($a1)
    nop
    sll $t4, $t8, 10
    bgez $t4, 19f
     nop
    lh $t6, 0x2($s0)
    lh $t7, 0x2D6($a1)
    lh $t8, 0x8($s0)
    multu $t6, $t7
    mflo $t9
    bgez $t9, 16f
     sra $t5, $t9, 3
    addiu $at, $t9, 0x7
    sra $t5, $at, 3
16:
    sh $t5, 0x2($s0)
    lh $t4, 0x2D6($a1)
    lh $t9, 0xE($s0)
    multu $t8, $t4
    mflo $t6
    bgez $t6, 17f
     sra $t7, $t6, 3
    addiu $at, $t6, 0x7
    sra $t7, $at, 3
17:
    sh $t7, 0x8($s0)
    lh $t5, 0x2D6($a1)
    nop
    multu $t9, $t5
    mflo $t8
    bgez $t8, 18f
     sra $t4, $t8, 3
    addiu $at, $t8, 0x7
    sra $t4, $at, 3
18:
    sh $t4, 0xE($s0)
19:
    lh $t6, 0x450($a1)
    addiu $s4, $s4, 0x14
    slt $at, $fp, $t6
    bne $at, $zero, 1b
     addiu $s0, $s0, 0x20
20:
    lw $s1, 0x2E0($sp)
    addiu $s3, $sp, 0x90
    lh $a2, 0x6E($s1)
    lh $a3, 0x70($s1)
    subu $a2, $zero, $a2
    subu $a3, $zero, $a3
    sll $t5, $a3, 16
    sll $t7, $a2, 16
    lh $a1, 0x6C($s1)
    sra $a2, $t7, 16
    sra $a3, $t5, 16
    jal TurnZYX
     move $a0, $s3
    lw $v0, 0x2E0($sp)
    addiu $s2, $sp, 0xD0
    lh $a1, 0x288($v0)
    lh $a2, 0x28A($v0)
    lh $a3, 0x28C($v0)
    jal TurnZXY
     move $a0, $s2
    lw $t6, 0x2E0($sp)
    lh $a1, 0xD6($sp)
    lw $a3, 0x68($t6)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t8, 0x2E0($sp)
    sw $v1, 0xA4($sp)
    lh $a1, 0xD8($sp)
    lw $a3, 0x68($t8)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t9, 0x2E0($sp)
    sw $v1, 0xA8($sp)
    lh $a1, 0xDA($sp)
    lw $a3, 0x68($t9)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    addiu $a2, $sp, 0xB0
    sw $v1, 0xAC($sp)
    move $a0, $s3
    jal TurnJoin
     move $a1, $s2
    lw $t3, 0x2E0($sp)
    move $s7, $zero
    lh $t4, 0x450($t3)
    nop
    blez $t4, 25f
     move $s6, $t3
    addiu $t2, $sp, 0x110
    li $t1, 0x12
    addiu $a1, $sp, 0xB6
21:
    move $fp, $zero
    move $a2, $s6
    move $a3, $zero
    move $a0, $t2
22:
    move $v1, $a2
    addiu $v0, $sp, 0xB0
23:
    lh $t6, 0xC($v0)
    lh $t7, 0x4($a0)
    lh $t5, 0x0($a0)
    multu $t6, $t7
    lh $t8, 0x0($v0)
    lh $t7, 0x2($a0)
    addiu $v0, $v0, 0x2
    addiu $v1, $v1, 0x2
    mflo $t9
    nop
    nop
    multu $t5, $t8
    lh $t5, 0x4($v0)
    mflo $t4
    addu $t6, $t9, $t4
    nop
    multu $t7, $t5
    mflo $t8
    addu $t9, $t6, $t8
    bgez $t9, 24f
     sra $t4, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t4, $at, 12
24:
    bne $v0, $a1, 23b
     sh $t4, 0x92($v1)
    addiu $a3, $a3, 0x6
    addiu $a2, $a2, 0x6
    bne $a3, $t1, 22b
     addiu $a0, $a0, 0x6
    lh $t7, 0x450($t3)
    addiu $s7, $s7, 0x1
    slt $at, $s7, $t7
    addiu $s6, $s6, 0x20
    bne $at, $zero, 21b
     addiu $t2, $t2, 0x20
25:
    lw $t6, 0x344($t3)
    lw $t8, 0x68($t3)
    lh $a1, 0xB6($sp)
    subu $a3, $t6, $t8
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lh $t4, 0xB0($sp)
    lw $t7, 0x2E0($sp)
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    lw $a3, 0x340($t7)
    sra $a0, $t4, 31
    nor $a0, $a0, $zero
    sltiu $at, $t4, 0x1
    addu $a0, $a0, $at
    subu $a1, $zero, $t4
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t8, 0x2E0($sp)
    sw $v0, 0x68($sp)
    sw $v1, 0x6C($sp)
    lh $a1, 0xBC($sp)
    lw $a3, 0x348($t8)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t5, 0x6C($sp)
    lw $t9, 0x64($sp)
    addu $t7, $v1, $t5
    sltu $at, $t7, $t5
    lw $t4, 0x68($sp)
    addu $t6, $at, $v0
    addu $a1, $t7, $t9
    lw $t8, 0x60($sp)
    sltu $at, $a1, $t9
    addu $t6, $t6, $t4
    addu $a0, $at, $t6
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lw $t0, 0x2E0($sp)
    nop
    lw $t6, 0x344($t0)
    lw $t7, 0x68($t0)
    sw $v1, 0xA8($t0)
    lh $a1, 0xB8($sp)
    subu $a3, $t6, $t7
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lh $t9, 0xB2($sp)
    lw $t4, 0x2E0($sp)
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    lw $a3, 0x340($t4)
    sra $a0, $t9, 31
    nor $a0, $a0, $zero
    sltiu $at, $t9, 0x1
    addu $a0, $a0, $at
    subu $a1, $zero, $t9
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x2E0($sp)
    sw $v0, 0x68($sp)
    sw $v1, 0x6C($sp)
    lh $a1, 0xBE($sp)
    lw $a3, 0x348($t7)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t5, 0x6C($sp)
    lw $t9, 0x64($sp)
    addu $t7, $v1, $t5
    sltu $at, $t7, $t5
    lw $t4, 0x68($sp)
    addu $t6, $at, $v0
    addu $a1, $t7, $t9
    lw $t8, 0x60($sp)
    sltu $at, $a1, $t9
    addu $t6, $t6, $t4
    addu $a0, $at, $t6
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lw $t0, 0x2E0($sp)
    nop
    lw $t6, 0x344($t0)
    lw $t7, 0x68($t0)
    sw $v1, 0xAC($t0)
    lh $a1, 0xBA($sp)
    subu $a3, $t6, $t7
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lh $t9, 0xB4($sp)
    lw $t4, 0x2E0($sp)
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    lw $a3, 0x340($t4)
    sra $a0, $t9, 31
    nor $a0, $a0, $zero
    sltiu $at, $t9, 0x1
    addu $a0, $a0, $at
    subu $a1, $zero, $t9
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x2E0($sp)
    sw $v0, 0x68($sp)
    sw $v1, 0x6C($sp)
    lh $a1, 0xC0($sp)
    lw $a3, 0x348($t7)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t5, 0x6C($sp)
    lw $t9, 0x64($sp)
    addu $t7, $v1, $t5
    sltu $at, $t7, $t5
    lw $t4, 0x68($sp)
    addu $t6, $at, $v0
    addu $a1, $t7, $t9
    lw $t8, 0x60($sp)
    sltu $at, $a1, $t9
    addu $t6, $t6, $t4
    addu $a0, $at, $t6
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lw $t0, 0x2E0($sp)
    nop
    lh $a1, 0x9A($t0)
    lw $a3, 0x358($t0)
    sw $v1, 0xB0($t0)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t0, 0x2E0($sp)
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    lh $t7, 0x94($t0)
    lw $a3, 0x354($t0)
    sra $a0, $t7, 31
    nor $a0, $a0, $zero
    sltiu $at, $t7, 0x1
    addu $a0, $a0, $at
    subu $a1, $zero, $t7
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t0, 0x2E0($sp)
    sw $v0, 0x68($sp)
    sw $v1, 0x6C($sp)
    lw $a3, 0x35C($t0)
    lh $a1, 0xA0($t0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t7, 0x6C($sp)
    lw $t5, 0x64($sp)
    addu $t9, $v1, $t7
    sltu $at, $t9, $t7
    lw $t6, 0x68($sp)
    addu $t8, $at, $v0
    addu $a1, $t9, $t5
    lw $t4, 0x60($sp)
    sltu $at, $a1, $t5
    addu $t8, $t8, $t6
    addu $a0, $at, $t8
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    lw $t0, 0x2E0($sp)
    nop
    lh $a1, 0x9C($t0)
    lw $a3, 0x358($t0)
    sw $v1, 0xC8($t0)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t0, 0x2E0($sp)
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    lh $t9, 0x96($t0)
    lw $a3, 0x354($t0)
    sra $a0, $t9, 31
    nor $a0, $a0, $zero
    sltiu $at, $t9, 0x1
    addu $a0, $a0, $at
    subu $a1, $zero, $t9
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t0, 0x2E0($sp)
    sw $v0, 0x68($sp)
    sw $v1, 0x6C($sp)
    lw $a3, 0x35C($t0)
    lh $a1, 0xA2($t0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t9, 0x6C($sp)
    lw $t7, 0x64($sp)
    addu $t5, $v1, $t9
    sltu $at, $t5, $t9
    lw $t8, 0x68($sp)
    addu $t4, $at, $v0
    addu $a1, $t5, $t7
    lw $t6, 0x60($sp)
    sltu $at, $a1, $t7
    addu $t4, $t4, $t8
    addu $a0, $at, $t4
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lw $t0, 0x2E0($sp)
    nop
    lh $a1, 0x9E($t0)
    lw $a3, 0x358($t0)
    sw $v1, 0xCC($t0)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t0, 0x2E0($sp)
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    lh $t5, 0x98($t0)
    lw $a3, 0x354($t0)
    sra $a0, $t5, 31
    nor $a0, $a0, $zero
    sltiu $at, $t5, 0x1
    addu $a0, $a0, $at
    subu $a1, $zero, $t5
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t0, 0x2E0($sp)
    sw $v0, 0x68($sp)
    sw $v1, 0x6C($sp)
    lw $a3, 0x35C($t0)
    lh $a1, 0xA4($t0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t5, 0x6C($sp)
    lw $t9, 0x64($sp)
    addu $t7, $v1, $t5
    sltu $at, $t7, $t5
    lw $t4, 0x68($sp)
    addu $t6, $at, $v0
    addu $a1, $t7, $t9
    lw $t8, 0x60($sp)
    sltu $at, $a1, $t9
    addu $t6, $t6, $t4
    addu $a0, $at, $t6
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lw $t0, 0x2E0($sp)
    b 52f
     sw $v1, 0xD0($t0)
26:
    sw $s1, 0x2E0($sp)
    lh $t5, 0x450($s1)
    move $fp, $zero
    blez $t5, 46f
     move $s4, $s1
    addiu $s0, $sp, 0x110
    sw $s1, 0x2E0($sp)
27:
    lh $a0, 0x33A($s4)
    jal Sine
     nop
    lh $a0, 0x33A($s4)
    jal Cosine
     move $s5, $v0
    lh $a0, 0x33C($s4)
    jal Sine
     move $s3, $v0
    lh $a0, 0x33C($s4)
    jal Cosine
     move $s6, $v0
    lh $a0, 0x33E($s4)
    jal Sine
     move $s2, $v0
    lh $a0, 0x33E($s4)
    jal Cosine
     move $s1, $v0
    multu $s2, $v0
    subu $t4, $zero, $s6
    sh $t4, 0x4($s0)
    mflo $t6
    bgez $t6, 28f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
28:
    multu $s2, $s1
    sh $t7, 0x0($s0)
    mflo $t8
    bgez $t8, 29f
     sra $t9, $t8, 12
    addiu $at, $t8, 0xFFF
    sra $t9, $at, 12
29:
    multu $s5, $s6
    subu $t8, $zero, $s1
    sh $t9, 0x2($s0)
    mflo $a0
    bgez $a0, 30f
     sra $t5, $a0, 12
    addiu $at, $a0, 0xFFF
    sra $t5, $at, 12
30:
    multu $t5, $v0
    move $a0, $t5
    mflo $t6
    bgez $t6, 31f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
31:
    multu $s3, $t8
    mflo $t9
    bgez $t9, 32f
     sra $t4, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t4, $at, 12
32:
    multu $a0, $s1
    addu $t5, $t7, $t4
    sh $t5, 0x6($s0)
    mflo $t6
    bgez $t6, 33f
     sra $t8, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t8, $at, 12
33:
    multu $s3, $v0
    mflo $t9
    bgez $t9, 34f
     sra $t7, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t7, $at, 12
34:
    multu $s5, $s2
    addu $t4, $t8, $t7
    sh $t4, 0x8($s0)
    mflo $t5
    bgez $t5, 35f
     sra $t6, $t5, 12
    addiu $at, $t5, 0xFFF
    sra $t6, $at, 12
35:
    multu $s3, $s6
    sh $t6, 0xA($s0)
    mflo $a0
    bgez $a0, 36f
     sra $t9, $a0, 12
    addiu $at, $a0, 0xFFF
    sra $t9, $at, 12
36:
    multu $t9, $v0
    move $a0, $t9
    mflo $t8
    bgez $t8, 37f
     sra $t7, $t8, 12
    addiu $at, $t8, 0xFFF
    sra $t7, $at, 12
37:
    multu $s5, $s1
    mflo $t4
    bgez $t4, 38f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
38:
    multu $a0, $s1
    subu $t4, $zero, $s5
    addu $t6, $t7, $t5
    sh $t6, 0xC($s0)
    mflo $t9
    bgez $t9, 39f
     sra $t8, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t8, $at, 12
39:
    multu $t4, $v0
    mflo $t7
    bgez $t7, 40f
     sra $t5, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t5, $at, 12
40:
    multu $s3, $s2
    addu $t6, $t8, $t5
    sh $t6, 0xE($s0)
    mflo $t9
    bgez $t9, 41f
     sra $t4, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t4, $at, 12
41:
    sh $t4, 0x10($s0)
    lw $t7, 0x2E0($sp)
    nop
    lw $t8, 0x2FC($t7)
    nop
    sll $t5, $t8, 10
    bgez $t5, 45f
     lw $t4, 0x2E0($sp)
    lh $t6, 0x2($s0)
    lh $t9, 0x2D6($t7)
    lh $t5, 0x8($s0)
    multu $t6, $t9
    mflo $t4
    bgez $t4, 42f
     sra $t8, $t4, 3
    addiu $at, $t4, 0x7
    sra $t8, $at, 3
42:
    sh $t8, 0x2($s0)
    lw $t7, 0x2E0($sp)
    lh $t8, 0xE($s0)
    lh $t6, 0x2D6($t7)
    nop
    multu $t5, $t6
    mflo $t9
    bgez $t9, 43f
     sra $t4, $t9, 3
    addiu $at, $t9, 0x7
    sra $t4, $at, 3
43:
    sh $t4, 0x8($s0)
    lw $t7, 0x2E0($sp)
    nop
    lh $t5, 0x2D6($t7)
    nop
    multu $t8, $t5
    mflo $t6
    bgez $t6, 44f
     sra $t9, $t6, 3
    addiu $at, $t6, 0x7
    sra $t9, $at, 3
44:
    sh $t9, 0xE($s0)
    lw $t4, 0x2E0($sp)
45:
    addiu $fp, $fp, 0x1
    lh $t7, 0x450($t4)
    addiu $s4, $s4, 0x14
    slt $at, $fp, $t7
    bne $at, $zero, 27b
     addiu $s0, $s0, 0x20
46:
    lw $s1, 0x2E0($sp)
    addiu $s3, $sp, 0x90
    lh $a1, 0x6C($s1)
    lh $a2, 0x6E($s1)
    lh $a3, 0x70($s1)
    jal TurnZYX
     move $a0, $s3
    lw $t8, 0x2E0($sp)
    addiu $s2, $sp, 0xD0
    lh $a1, 0x288($t8)
    lh $a2, 0x28A($t8)
    lh $a3, 0x28C($t8)
    jal TurnZXY
     move $a0, $s2
    lw $t6, 0x2E0($sp)
    lh $a1, 0xD6($sp)
    lw $a3, 0x68($t6)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t8, 0x2E0($sp)
    sw $v1, 0xA4($sp)
    lh $a1, 0xD8($sp)
    lw $a3, 0x68($t8)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t4, 0x2E0($sp)
    sw $v1, 0xA8($sp)
    lh $a1, 0xDA($sp)
    lw $a3, 0x68($t4)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    addiu $s0, $sp, 0xB0
    sw $v1, 0xAC($sp)
    move $a0, $s0
    jal TurnY
     li $a1, 0x800
    addiu $s1, $sp, 0xF0
    move $a2, $s1
    move $a0, $s0
    jal TurnJoin
     move $a1, $s2
    move $a0, $s3
    move $a1, $s1
    jal TurnJoin
     move $a2, $s0
    lw $t5, 0x2E0($sp)
    move $s7, $zero
    lh $t6, 0x450($t5)
    nop
    blez $t6, 51f
     move $s6, $t5
    addiu $t2, $sp, 0x110
    li $t1, 0x12
    addiu $a1, $sp, 0xB6
47:
    move $fp, $zero
    move $a2, $s6
    move $a3, $zero
    move $a0, $t2
48:
    move $v1, $a2
    addiu $v0, $sp, 0xB0
49:
    lh $t9, 0xC($v0)
    lh $t4, 0x4($a0)
    lh $t8, 0x0($a0)
    multu $t9, $t4
    lh $t6, 0x0($v0)
    lh $t4, 0x2($a0)
    addiu $v0, $v0, 0x2
    addiu $v1, $v1, 0x2
    mflo $t7
    nop
    nop
    multu $t8, $t6
    lh $t8, 0x4($v0)
    mflo $t5
    addu $t9, $t7, $t5
    nop
    multu $t4, $t8
    mflo $t6
    addu $t7, $t9, $t6
    bgez $t7, 50f
     sra $t5, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t5, $at, 12
50:
    bne $v0, $a1, 49b
     sh $t5, 0x92($v1)
    addiu $a3, $a3, 0x6
    addiu $a2, $a2, 0x6
    bne $a3, $t1, 48b
     addiu $a0, $a0, 0x6
    lw $t4, 0x2E0($sp)
    addiu $s7, $s7, 0x1
    lh $t8, 0x450($t4)
    addiu $s6, $s6, 0x20
    slt $at, $s7, $t8
    bne $at, $zero, 47b
     addiu $t2, $t2, 0x20
51:
    lw $t6, 0x2E0($sp)
    lh $a1, 0xB6($sp)
    lw $t7, 0x344($t6)
    lw $t5, 0x68($t6)
    sra $a0, $a1, 31
    subu $a3, $t7, $t5
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x2E0($sp)
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    lh $a1, 0xB0($sp)
    lw $a3, 0x340($t9)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t5, 0x2E0($sp)
    sw $v0, 0x68($sp)
    sw $v1, 0x6C($sp)
    lh $a1, 0xBC($sp)
    lw $a3, 0x348($t5)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x6C($sp)
    lw $t5, 0x64($sp)
    addu $t7, $v1, $t9
    sltu $at, $t7, $t9
    lw $t8, 0x68($sp)
    addu $t6, $at, $v0
    addu $a1, $t7, $t5
    lw $t4, 0x60($sp)
    sltu $at, $a1, $t5
    addu $t6, $t6, $t8
    addu $a0, $at, $t6
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    lw $t9, 0x2E0($sp)
    nop
    lw $t7, 0x344($t9)
    lw $t4, 0x68($t9)
    sw $v1, 0xA8($t9)
    lh $a1, 0xB8($sp)
    subu $a3, $t7, $t4
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t6, 0x2E0($sp)
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    lh $a1, 0xB2($sp)
    lw $a3, 0x340($t6)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t4, 0x2E0($sp)
    sw $v0, 0x68($sp)
    sw $v1, 0x6C($sp)
    lh $a1, 0xBE($sp)
    lw $a3, 0x348($t4)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x6C($sp)
    lw $t5, 0x64($sp)
    addu $t7, $v1, $t9
    sltu $at, $t7, $t9
    lw $t8, 0x68($sp)
    addu $t6, $at, $v0
    addu $a1, $t7, $t5
    lw $t4, 0x60($sp)
    sltu $at, $a1, $t5
    addu $t6, $t6, $t8
    addu $a0, $at, $t6
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    lw $t9, 0x2E0($sp)
    nop
    lw $t7, 0x344($t9)
    lw $t4, 0x68($t9)
    sw $v1, 0xAC($t9)
    lh $a1, 0xBA($sp)
    subu $a3, $t7, $t4
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t6, 0x2E0($sp)
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    lh $a1, 0xB4($sp)
    lw $a3, 0x340($t6)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t4, 0x2E0($sp)
    sw $v0, 0x68($sp)
    sw $v1, 0x6C($sp)
    lh $a1, 0xC0($sp)
    lw $a3, 0x348($t4)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x6C($sp)
    lw $t5, 0x64($sp)
    addu $t7, $v1, $t9
    sltu $at, $t7, $t9
    lw $t8, 0x68($sp)
    addu $t6, $at, $v0
    addu $a1, $t7, $t5
    lw $t4, 0x60($sp)
    sltu $at, $a1, $t5
    addu $t6, $t6, $t8
    addu $a0, $at, $t6
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    lw $t9, 0x2E0($sp)
    nop
    lh $a1, 0x9A($t9)
    lw $a3, 0x358($t9)
    sw $v1, 0xB0($t9)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t4, 0x2E0($sp)
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    lw $a3, 0x354($t4)
    lh $a1, 0x94($t4)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t6, 0x2E0($sp)
    sw $v0, 0x68($sp)
    sw $v1, 0x6C($sp)
    lw $a3, 0x35C($t6)
    lh $a1, 0xA0($t6)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t5, 0x6C($sp)
    lw $t7, 0x64($sp)
    addu $t9, $v1, $t5
    sltu $at, $t9, $t5
    lw $t4, 0x68($sp)
    addu $t8, $at, $v0
    addu $a1, $t9, $t7
    lw $t6, 0x60($sp)
    sltu $at, $a1, $t7
    addu $t8, $t8, $t4
    addu $a0, $at, $t8
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lw $t5, 0x2E0($sp)
    nop
    lh $a1, 0x9C($t5)
    lw $a3, 0x358($t5)
    sw $v1, 0xC8($t5)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t6, 0x2E0($sp)
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    lw $a3, 0x354($t6)
    lh $a1, 0x96($t6)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t8, 0x2E0($sp)
    sw $v0, 0x68($sp)
    sw $v1, 0x6C($sp)
    lw $a3, 0x35C($t8)
    lh $a1, 0xA2($t8)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t7, 0x6C($sp)
    lw $t9, 0x64($sp)
    addu $t5, $v1, $t7
    sltu $at, $t5, $t7
    lw $t6, 0x68($sp)
    addu $t4, $at, $v0
    addu $a1, $t5, $t9
    lw $t8, 0x60($sp)
    sltu $at, $a1, $t9
    addu $t4, $t4, $t6
    addu $a0, $at, $t4
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lw $t7, 0x2E0($sp)
    nop
    lh $a1, 0x9E($t7)
    lw $a3, 0x358($t7)
    sw $v1, 0xCC($t7)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t8, 0x2E0($sp)
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    lw $a3, 0x354($t8)
    lh $a1, 0x98($t8)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t4, 0x2E0($sp)
    sw $v0, 0x68($sp)
    sw $v1, 0x6C($sp)
    lw $a3, 0x35C($t4)
    lh $a1, 0xA4($t4)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t9, 0x6C($sp)
    lw $t5, 0x64($sp)
    addu $t7, $v1, $t9
    sltu $at, $t7, $t9
    lw $t8, 0x68($sp)
    addu $t6, $at, $v0
    addu $a1, $t7, $t5
    lw $t4, 0x60($sp)
    sltu $at, $a1, $t5
    addu $t6, $t6, $t8
    addu $a0, $at, $t6
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    lw $t0, 0x2E0($sp)
    nop
    sw $v1, 0xD0($t0)
52:
    lw $t6, 0xA8($t0)
    lw $t7, 0x1C($t0)
    lw $t5, 0xA4($sp)
    addu $t4, $t6, $t7
    lw $t6, 0x20($t0)
    lw $t9, 0xAC($t0)
    addu $t8, $t4, $t5
    lw $t4, 0x58($t0)
    sw $t8, 0xA8($t0)
    addu $t7, $t9, $t6
    lw $t8, 0x64($t0)
    subu $t5, $t7, $t4
    lw $t6, 0xA8($sp)
    addu $t9, $t5, $t8
    ori $at, $zero, 0xA000
    addu $t7, $t9, $t6
    lw $t8, 0x24($t0)
    lw $t5, 0xB0($t0)
    addu $t4, $t7, $at
    sw $t4, 0xAC($t0)
    lw $t6, 0xAC($sp)
    addu $t9, $t5, $t8
    lw $t5, 0xA8($t0)
    lw $t4, 0xC8($t0)
    addu $t7, $t9, $t6
    addu $t8, $t4, $t5
    sw $t7, 0xB0($t0)
    lw $t6, 0xAC($t0)
    lw $t9, 0xCC($t0)
    lw $t5, 0xB0($t0)
    lw $t4, 0xD0($t0)
    lh $v0, 0x450($t0)
    sw $t8, 0xC8($t0)
    addu $t7, $t9, $t6
    addu $t8, $t4, $t5
    slti $at, $v0, 0x3
    sw $t7, 0xCC($t0)
    sw $t8, 0xD0($t0)
    bne $at, $zero, 55f
     li $s7, 0x2
    addiu $s6, $t0, 0x40
    addiu $s2, $t0, 0x28
    li $s5, 0x6
53:
    lbu $v0, 0x338($s2)
    lw $t0, 0x2E0($sp)
    sll $t9, $v0, 5
    addu $s4, $t0, $t9
    move $s0, $s4
    move $fp, $zero
    move $s3, $zero
    move $s1, $s6
54:
    lh $a1, 0x9A($s0)
    lw $a3, 0x344($s2)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    lw $a3, 0x340($s2)
    lh $a1, 0x94($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    sw $v0, 0x68($sp)
    sw $v1, 0x6C($sp)
    lw $a3, 0x348($s2)
    lh $a1, 0xA0($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t7, 0x6C($sp)
    lw $t9, 0x64($sp)
    addu $t5, $v1, $t7
    sltu $at, $t5, $t7
    lw $t6, 0x68($sp)
    addu $t4, $at, $v0
    addu $a1, $t5, $t9
    lw $t8, 0x60($sp)
    sltu $at, $a1, $t9
    addu $t4, $t4, $t6
    addu $a0, $at, $t4
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    sw $v1, 0xA8($s1)
    lw $t6, 0xA8($s4)
    addiu $s3, $s3, 0x2
    addu $t7, $v1, $t6
    addiu $s0, $s0, 0x2
    addiu $s1, $s1, 0x4
    addiu $s4, $s4, 0x4
    bne $s3, $s5, 54b
     sw $t7, 0xA4($s1)
    lw $t4, 0x2E0($sp)
    addiu $s7, $s7, 0x1
    lh $v0, 0x450($t4)
    addiu $s6, $s6, 0x20
    slt $at, $s7, $v0
    bne $at, $zero, 53b
     addiu $s2, $s2, 0x14
    move $t0, $t4
55:
    blez $v0, 66f
     move $fp, $zero
    move $v0, $t0
56:
    lh $t5, 0x94($v0)
    lh $t9, 0x96($v0)
    bgez $t5, 57f
     sra $t8, $t5, 2
    addiu $at, $t5, 0x3
    sra $t8, $at, 2
57:
    lh $t7, 0x98($v0)
    lh $t5, 0x9A($v0)
    sh $t8, 0x94($v0)
    bgez $t9, 58f
     sra $t6, $t9, 2
    addiu $at, $t9, 0x3
    sra $t6, $at, 2
58:
    lh $t9, 0x9C($v0)
    sh $t6, 0x96($v0)
    bgez $t7, 59f
     sra $t4, $t7, 2
    addiu $at, $t7, 0x3
    sra $t4, $at, 2
59:
    lh $t7, 0x9E($v0)
    sh $t4, 0x98($v0)
    bgez $t5, 60f
     sra $t8, $t5, 2
    addiu $at, $t5, 0x3
    sra $t8, $at, 2
60:
    lh $t5, 0xA0($v0)
    sh $t8, 0x9A($v0)
    bgez $t9, 61f
     sra $t6, $t9, 2
    addiu $at, $t9, 0x3
    sra $t6, $at, 2
61:
    lh $t9, 0xA2($v0)
    sh $t6, 0x9C($v0)
    bgez $t7, 62f
     sra $t4, $t7, 2
    addiu $at, $t7, 0x3
    sra $t4, $at, 2
62:
    lh $t7, 0xA4($v0)
    sh $t4, 0x9E($v0)
    bgez $t5, 63f
     sra $t8, $t5, 2
    addiu $at, $t5, 0x3
    sra $t8, $at, 2
63:
    sh $t8, 0xA0($v0)
    bgez $t9, 64f
     sra $t6, $t9, 2
    addiu $at, $t9, 0x3
    sra $t6, $at, 2
64:
    sh $t6, 0xA2($v0)
    bgez $t7, 65f
     sra $t4, $t7, 2
    addiu $at, $t7, 0x3
    sra $t4, $at, 2
65:
    sh $t4, 0xA4($v0)
    lh $t5, 0x450($t0)
    addiu $fp, $fp, 0x1
    slt $at, $fp, $t5
    bne $at, $zero, 56b
     addiu $v0, $v0, 0x20
66:
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x2E0
