# Riders that touch: one another, and things that stand or fly. A touch pushes
# the rider away, or only leaves a bit in touches for the hit to be settled by.
# width is a rider's width, height his height, takes_part whether he is there.

.set noreorder
.set noat
.set nomacro

# @routine 80087EFC RidersPushApart
# WHAT IT DOES: Pushes riders apart who ride into one another.
# HOW: Every pair once: near enough in height, then on each axis, then really.
#   Each gives way by half; a rider who is down (flag 0x1000) stays and the other
#   gives way by the whole.
# Entry: nothing. Exit: nothing.
.section .text.RidersPushApart, "ax", @progbits
.globl RidersPushApart
RidersPushApart:
    addiu $sp, $sp, -0x98
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    lui $fp, %hi(riders)
    sw $ra, 0x3C($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    addiu $fp, $fp, %lo(riders)
    lui $s6, 0x20                        # 0x00200000
    li $s7, -0x1
    move $v0, $zero
    addiu $s5, $v0, 0x1
1:
    slti $at, $s5, 0x4
    beq $at, $zero, 11f
     sw $s5, 0x54($sp)
    sll $t8, $v0, 2
    subu $t8, $t8, $v0
    sll $t8, $t8, 5
    addu $t8, $t8, $v0
    sll $t8, $t8, 2
    subu $t8, $t8, $v0
    sll $t8, $t8, 2
    addu $s2, $fp, $t8
2:
    lb $t9, 0x13($s2)
    sll $t0, $s5, 2
    beq $t9, $zero, 10f
     subu $t0, $t0, $s5
    sll $t0, $t0, 5
    addu $t0, $t0, $s5
    sll $t0, $t0, 2
    subu $t0, $t0, $s5
    sll $t0, $t0, 2
    addu $s1, $fp, $t0
    lb $t1, 0x13($s1)
    nop
    beq $t1, $zero, 10f
     nop
    lb $t2, 0x14($s2)
    nop
    bne $t2, $zero, 10f
     nop
    lb $t3, 0x14($s1)
    nop
    bne $t3, $zero, 10f
     nop
    lw $t4, 0x2FC($s2)
    nop
    and $t5, $t4, $s6
    bne $t5, $zero, 10f
     nop
    lw $t6, 0x2FC($s1)
    nop
    and $t7, $t6, $s6
    bne $t7, $zero, 10f
     nop
    lw $t8, 0x5C($s2)
    lw $t9, 0x5C($s1)
    nop
    subu $s0, $t8, $t9
    bgez $s0, 3f
     nop
    lw $v0, 0x284($s2)
    b 4f
     subu $s0, $zero, $s0
3:
    lw $v0, 0x284($s1)
    nop
4:
    slt $at, $v0, $s0
    bne $at, $zero, 10f
     nop
    lw $t2, 0x1C($s2)
    lw $t3, 0x1C($s1)
    lw $t0, 0x280($s1)
    lw $t1, 0x280($s2)
    subu $v0, $t2, $t3
    bgez $v0, 5f
     addu $s3, $t0, $t1
    subu $v0, $zero, $v0
5:
    slt $at, $v0, $s3
    beq $at, $zero, 10f
     nop
    lw $t4, 0x24($s2)
    lw $t5, 0x24($s1)
    sra $a2, $v0, 31
    subu $s0, $t4, $t5
    bgez $s0, 6f
     move $a0, $a2
    multu $s0, $s7
    mflo $s0
    nop
    nop
6:
    slt $at, $s0, $s3
    beq $at, $zero, 10f
     move $a1, $v0
    sw $a2, 0x40($sp)
    sw $v0, 0x44($sp)
    jal __ll_mul
     move $a3, $v0
    sra $a2, $s0, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v0, 0x58($sp)
    sw $v1, 0x5C($sp)
    sw $s0, 0x44($sp)
    move $a1, $s0
    jal __ll_mul
     move $a3, $s0
    lw $t5, 0x5C($sp)
    lw $t4, 0x58($sp)
    addu $a1, $v1, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t4
    slt $at, $v0, $s3
    beq $at, $zero, 10f
     subu $t6, $s3, $v0
    multu $t6, $s7
    lw $a0, 0x1C($s2)
    lw $a1, 0x24($s2)
    lw $a2, 0x1C($s1)
    lw $a3, 0x24($s1)
    mflo $s0
    bgez $s0, 7f
     sra $t7, $s0, 1
    addiu $at, $s0, 0x1
    sra $t7, $at, 1
7:
    jal DirectionBetween
     move $s0, $t7
    sll $s3, $v0, 16
    sll $a0, $v0, 16
    sra $t8, $s3, 16
    sra $t9, $a0, 16
    move $s3, $t8
    jal Sine
     move $a0, $t9
    sll $a0, $s3, 16
    sra $t0, $a0, 16
    move $s4, $v0
    jal Cosine
     move $a0, $t0
    subu $a1, $zero, $s4
    sra $a2, $s0, 31
    move $s3, $v0
    sw $a2, 0x40($sp)
    sra $a0, $a1, 31
    sw $s0, 0x44($sp)
    jal __ll_mul
     move $a3, $s0
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $s0, $v1
    move $a1, $s3
    jal __ll_mul
     sra $a0, $s3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t4, 0x2FC($s2)
    nop
    andi $t5, $t4, 0x1000
    beq $t5, $zero, 8f
     nop
    lw $t6, 0x2FC($s1)
    sll $t9, $s0, 1
    andi $t7, $t6, 0x1000
    bne $t7, $zero, 10f
     sll $t3, $v1, 1
    lw $t8, 0x1C($s1)
    lw $t1, 0x24($s1)
    subu $t0, $t8, $t9
    addu $t4, $t1, $t3
    sw $t0, 0x1C($s1)
    b 10f
     sw $t4, 0x24($s1)
8:
    lw $t5, 0x2FC($s1)
    sll $t8, $s0, 1
    andi $t6, $t5, 0x1000
    beq $t6, $zero, 9f
     sll $t1, $v1, 1
    lw $t7, 0x1C($s2)
    lw $t0, 0x24($s2)
    addu $t9, $t7, $t8
    subu $t3, $t0, $t1
    sw $t9, 0x1C($s2)
    b 10f
     sw $t3, 0x24($s2)
9:
    lw $t4, 0x1C($s2)
    lw $t6, 0x24($s2)
    addu $t5, $t4, $s0
    subu $t7, $t6, $v1
    sw $t5, 0x1C($s2)
    sw $t7, 0x24($s2)
    lw $t8, 0x1C($s1)
    lw $t2, 0x24($s1)
    subu $t9, $t8, $s0
    addu $t0, $t2, $v1
    sw $t9, 0x1C($s1)
    sw $t0, 0x24($s1)
10:
    addiu $s5, $s5, 0x1
    li $at, 0x4
    bne $s5, $at, 2b
     nop
11:
    lw $v0, 0x54($sp)
    li $at, 0x3
    bne $v0, $at, 1b
     addiu $s5, $v0, 0x1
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
     addiu $sp, $sp, 0x98

# @routine 80088294 TouchPushRiders
# WHAT IT DOES: Lets a thing push away every rider who runs into it, and throw
#   him back.
# HOW: Moves him out along the line between them. His push (rebound_x, rebound_z) is
#   turned to that line, the part into the thing made to point away, and turned
#   back.
# Entry: at, the thing's place; radius, height, its size; what, the bits to
#   leave in touches. Exit: nothing.
.section .text.TouchPushRiders, "ax", @progbits
.globl TouchPushRiders
TouchPushRiders:
    addiu $sp, $sp, -0xB8
    sw $s1, 0x1C($sp)
    sw $s5, 0x2C($sp)
    lui $s1, %hi(riders)
    move $s5, $a0
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    sw $a1, 0xBC($sp)
    sw $a2, 0xC0($sp)
    sw $a3, 0xC4($sp)
    addiu $s1, $s1, %lo(riders)
1:
    lb $t6, 0x13($s1)
    nop
    beq $t6, $zero, 7f
     nop
    lw $t7, 0x4($s5)
    lw $t8, 0x5C($s1)
    lw $v0, 0xC0($sp)
    subu $s0, $t7, $t8
    bgez $s0, 2f
     nop
    b 3f
     subu $s0, $zero, $s0
2:
    lw $v0, 0x284($s1)
    nop
3:
    slt $at, $v0, $s0
    bne $at, $zero, 7f
     nop
    lw $t1, 0x0($s5)
    lw $t2, 0x1C($s1)
    lw $t9, 0x280($s1)
    lw $t0, 0xBC($sp)
    subu $v0, $t1, $t2
    bgez $v0, 4f
     addu $s2, $t9, $t0
    subu $v0, $zero, $v0
4:
    slt $at, $v0, $s2
    beq $at, $zero, 7f
     nop
    lw $t3, 0x8($s5)
    lw $t4, 0x24($s1)
    sra $a2, $v0, 31
    subu $s0, $t3, $t4
    bgez $s0, 5f
     move $a0, $a2
    subu $s0, $zero, $s0
5:
    slt $at, $s0, $s2
    beq $at, $zero, 7f
     move $a1, $v0
    sw $a2, 0x60($sp)
    sw $v0, 0x64($sp)
    jal __ll_mul
     move $a3, $v0
    sra $a2, $s0, 31
    sw $a2, 0x60($sp)
    move $a0, $a2
    sw $v0, 0x70($sp)
    sw $v1, 0x74($sp)
    sw $s0, 0x64($sp)
    move $a1, $s0
    jal __ll_mul
     move $a3, $s0
    lw $t5, 0x74($sp)
    lw $t4, 0x70($sp)
    addu $a1, $v1, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t4
    slt $at, $v0, $s2
    beq $at, $zero, 7f
     move $s0, $v0
    lw $a0, 0x0($s5)
    lw $a1, 0x8($s5)
    lw $a2, 0x1C($s1)
    lw $a3, 0x24($s1)
    lhu $s6, 0xC6($sp)
    jal DirectionBetween
     nop
    sll $s3, $v0, 16
    sll $a0, $v0, 16
    sra $t6, $s3, 16
    sra $t7, $a0, 16
    move $s3, $t6
    jal Sine
     move $a0, $t7
    sll $a0, $s3, 16
    sra $t8, $a0, 16
    move $s4, $v0
    jal Cosine
     move $a0, $t8
    subu $s0, $s2, $s0
    subu $a3, $zero, $s0
    subu $a1, $zero, $s4
    sra $a0, $a1, 31
    sra $a2, $a3, 31
    move $s3, $v0
    sw $a2, 0x58($sp)
    sw $a0, 0x60($sp)
    sw $a1, 0x64($sp)
    jal __ll_mul
     sw $a3, 0x5C($sp)
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sra $a0, $s3, 31
    lw $a2, 0x58($sp)
    lw $a3, 0x5C($sp)
    move $s0, $v1
    sw $a0, 0x48($sp)
    sw $s3, 0x4C($sp)
    jal __ll_mul
     move $a1, $s3
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t1, 0x1C($s1)
    lw $t9, 0x24($s1)
    lw $a3, 0x2C8($s1)
    lw $a0, 0x48($sp)
    lw $a1, 0x4C($sp)
    subu $t8, $t1, $s0
    addu $t2, $t9, $v1
    sw $t8, 0x1C($s1)
    sw $t2, 0x24($s1)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a3, 0x2CC($s1)
    sra $a0, $s4, 31
    sw $a0, 0x58($sp)
    sw $v0, 0x70($sp)
    sw $v1, 0x74($sp)
    sw $s4, 0x5C($sp)
    move $a1, $s4
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t8, 0x70($sp)
    lw $t9, 0x74($sp)
    subu $a0, $t8, $v0
    sltu $at, $t9, $v1
    subu $a0, $a0, $at
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     subu $a1, $t9, $v1
    lw $a3, 0x2C8($s1)
    lw $a0, 0x58($sp)
    lw $a1, 0x5C($sp)
    move $s2, $v1
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a3, 0x2CC($s1)
    lw $a0, 0x48($sp)
    lw $a1, 0x4C($sp)
    sw $v0, 0x70($sp)
    sw $v1, 0x74($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t1, 0x74($sp)
    lw $t0, 0x70($sp)
    addu $a1, $v1, $t1
    sltu $at, $a1, $t1
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t0
    blez $v1, 6f
     move $s0, $v1
    subu $s0, $zero, $v1
6:
    lw $a0, 0x48($sp)
    lw $a1, 0x4C($sp)
    sra $a2, $s2, 31
    sw $a2, 0x40($sp)
    sw $s2, 0x44($sp)
    jal __ll_mul
     move $a3, $s2
    lw $a0, 0x58($sp)
    lw $a1, 0x5C($sp)
    sra $a2, $s0, 31
    sw $a2, 0x38($sp)
    sw $v0, 0x70($sp)
    sw $v1, 0x74($sp)
    sw $s0, 0x3C($sp)
    jal __ll_mul
     move $a3, $s0
    lw $t7, 0x74($sp)
    lw $t6, 0x70($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lw $a0, 0x60($sp)
    lw $a1, 0x64($sp)
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    jal __ll_mul
     sw $v1, 0x2C8($s1)
    lw $a0, 0x48($sp)
    lw $a1, 0x4C($sp)
    lw $a2, 0x38($sp)
    lw $a3, 0x3C($sp)
    sw $v0, 0x70($sp)
    jal __ll_mul
     sw $v1, 0x74($sp)
    lw $t1, 0x74($sp)
    lw $t0, 0x70($sp)
    addu $a1, $v1, $t1
    sltu $at, $a1, $t1
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t0
    lhu $t2, 0x2C6($s1)
    sw $v1, 0x2CC($s1)
    or $t3, $t2, $s6
    sh $t3, 0x2C6($s1)
7:
    lui $t4, %hi(frame_counter)
    addiu $t4, $t4, %lo(frame_counter)
    addiu $s1, $s1, 0x60C
    bne $s1, $t4, 1b
     nop
    lw $ra, 0x34($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0xB8

# @routine 80088664 TouchPushRider
# WHAT IT DOES: Lets a thing push away one rider and throw him back.
# HOW: As TouchPushRiders, for one.
# Entry: at, radius, height, what, as there; rider. Exit: nothing.
.section .text.TouchPushRider, "ax", @progbits
.globl TouchPushRider
TouchPushRider:
    addiu $sp, $sp, -0xA0
    lh $t6, 0xB2($sp)
    lui $t8, %hi(riders)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 5
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    subu $t7, $t7, $t6
    sw $s0, 0x18($sp)
    sll $t7, $t7, 2
    addiu $t8, $t8, %lo(riders)
    addu $s0, $t7, $t8
    lb $t9, 0x13($s0)
    sw $ra, 0x1C($sp)
    sw $a0, 0xA0($sp)
    beq $t9, $zero, 6f
     sw $a3, 0xAC($sp)
    lw $t2, 0x4($a0)
    lw $t3, 0x5C($s0)
    lw $t5, 0xA0($sp)
    subu $t0, $t2, $t3
    bgez $t0, 1f
     move $v0, $a2
    b 2f
     subu $t0, $zero, $t0
1:
    lw $v0, 0x284($s0)
    nop
2:
    slt $at, $v0, $t0
    bne $at, $zero, 7f
     lw $ra, 0x1C($sp)
    lw $t6, 0x0($t5)
    lw $t7, 0x1C($s0)
    lw $t4, 0x280($s0)
    subu $v0, $t6, $t7
    bgez $v0, 3f
     addu $v1, $t4, $a1
    subu $v0, $zero, $v0
3:
    slt $at, $v0, $v1
    beq $at, $zero, 7f
     lw $ra, 0x1C($sp)
    lw $t8, 0xA0($sp)
    lw $t1, 0x24($s0)
    lw $t9, 0x8($t8)
    sra $a2, $v0, 31
    subu $t0, $t9, $t1
    bgez $t0, 4f
     move $a0, $a2
    subu $t0, $zero, $t0
4:
    slt $at, $t0, $v1
    beq $at, $zero, 6f
     move $a1, $v0
    sw $a2, 0x48($sp)
    sw $v0, 0x4C($sp)
    move $a3, $v0
    sw $v1, 0x90($sp)
    jal __ll_mul
     sw $t0, 0x88($sp)
    lw $a3, 0x88($sp)
    sw $v0, 0x58($sp)
    sra $a2, $a3, 31
    sw $a2, 0x48($sp)
    move $a0, $a2
    sw $v1, 0x5C($sp)
    sw $a3, 0x4C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t3, 0x5C($sp)
    lw $t2, 0x58($sp)
    addu $a1, $v1, $t3
    sltu $at, $a1, $t3
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t2
    lw $t1, 0x90($sp)
    move $t0, $v0
    slt $at, $v0, $t1
    beq $at, $zero, 7f
     lw $ra, 0x1C($sp)
    lw $v0, 0xA0($sp)
    lw $a2, 0x1C($s0)
    lw $a3, 0x24($s0)
    lw $a0, 0x0($v0)
    lw $a1, 0x8($v0)
    jal DirectionBetween
     sw $t0, 0x98($sp)
    sll $a0, $v0, 16
    sra $t4, $a0, 16
    sh $v0, 0x76($sp)
    jal Sine
     move $a0, $t4
    lh $a0, 0x76($sp)
    jal Cosine
     sw $v0, 0x84($sp)
    lw $t0, 0x98($sp)
    lw $t5, 0x90($sp)
    lw $t7, 0x84($sp)
    subu $t0, $t5, $t0
    subu $a3, $zero, $t0
    subu $a1, $zero, $t7
    sra $a0, $a1, 31
    sra $a2, $a3, 31
    sw $v0, 0x80($sp)
    sw $a2, 0x40($sp)
    sw $a0, 0x48($sp)
    sw $a1, 0x4C($sp)
    jal __ll_mul
     sw $a3, 0x44($sp)
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a1, 0x80($sp)
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    sra $a0, $a1, 31
    sw $v1, 0x7C($sp)
    sw $a0, 0x30($sp)
    jal __ll_mul
     sw $a1, 0x34($sp)
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t8, 0x1C($s0)
    lw $t2, 0x7C($sp)
    lw $t4, 0x24($s0)
    lw $a3, 0x2C8($s0)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    subu $t3, $t8, $t2
    addu $t9, $t4, $v1
    sw $t3, 0x1C($s0)
    sw $t9, 0x24($s0)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x84($sp)
    lw $a3, 0x2CC($s0)
    sra $a0, $a1, 31
    sw $a0, 0x40($sp)
    sw $v0, 0x58($sp)
    sw $v1, 0x5C($sp)
    sw $a1, 0x44($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t2, 0x58($sp)
    lw $t3, 0x5C($sp)
    subu $a0, $t2, $v0
    sltu $at, $t3, $v1
    subu $a0, $a0, $at
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     subu $a1, $t3, $v1
    lw $a3, 0x2C8($s0)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    sw $v1, 0x70($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a3, 0x2CC($s0)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    sw $v0, 0x58($sp)
    sw $v1, 0x5C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x5C($sp)
    lw $t6, 0x58($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    blez $v1, 5f
     move $t0, $v1
    subu $t0, $zero, $v1
5:
    lw $a3, 0x70($sp)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    sra $a2, $a3, 31
    sw $a2, 0x28($sp)
    sw $t0, 0x6C($sp)
    jal __ll_mul
     sw $a3, 0x2C($sp)
    lw $a3, 0x6C($sp)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    sw $v0, 0x58($sp)
    sw $v1, 0x5C($sp)
    jal __ll_mul
     sw $a3, 0x24($sp)
    lw $t7, 0x5C($sp)
    lw $t6, 0x58($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lw $a0, 0x48($sp)
    lw $a1, 0x4C($sp)
    lw $a2, 0x28($sp)
    lw $a3, 0x2C($sp)
    jal __ll_mul
     sw $v1, 0x2C8($s0)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    lw $a2, 0x20($sp)
    lw $a3, 0x24($sp)
    sw $v0, 0x58($sp)
    jal __ll_mul
     sw $v1, 0x5C($sp)
    lw $t9, 0x5C($sp)
    lw $t8, 0x58($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lhu $t2, 0x2C6($s0)
    lhu $t3, 0xAE($sp)
    sw $v1, 0x2CC($s0)
    or $t4, $t2, $t3
    sh $t4, 0x2C6($s0)
6:
    lw $ra, 0x1C($sp)
7:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 80088A1C TouchPushSlowRiders
# WHAT IT DOES: Lets a thing push away slow riders and hit fast ones.
# HOW: One slower than speed is moved out along the line between them; any other
#   gets the bits.
# Entry: at, the thing's place; radius, height, its size; speed; what, the bits
#   for touches. Exit: nothing.
.section .text.TouchPushSlowRiders, "ax", @progbits
.globl TouchPushSlowRiders
TouchPushSlowRiders:
    addiu $sp, $sp, -0x98
    sw $s1, 0x1C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    lui $s1, %hi(riders)
    move $s5, $a0
    move $s6, $a2
    move $s7, $a1
    move $fp, $a3
    sw $ra, 0x3C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    addiu $s1, $s1, %lo(riders)
1:
    lb $t6, 0x13($s1)
    nop
    beq $t6, $zero, 7f
     nop
    lw $t7, 0x4($s5)
    lw $t8, 0x5C($s1)
    move $v0, $s6
    subu $s0, $t7, $t8
    bgez $s0, 2f
     nop
    b 3f
     subu $s0, $zero, $s0
2:
    lw $v0, 0x284($s1)
    nop
3:
    slt $at, $v0, $s0
    bne $at, $zero, 7f
     nop
    lw $t0, 0x0($s5)
    lw $t1, 0x1C($s1)
    lw $t9, 0x280($s1)
    subu $v0, $t0, $t1
    bgez $v0, 4f
     addu $s2, $t9, $s7
    subu $v0, $zero, $v0
4:
    slt $at, $v0, $s2
    beq $at, $zero, 7f
     nop
    lw $t2, 0x8($s5)
    lw $t3, 0x24($s1)
    sra $a2, $v0, 31
    subu $s0, $t2, $t3
    bgez $s0, 5f
     move $a0, $a2
    subu $s0, $zero, $s0
5:
    slt $at, $s0, $s2
    beq $at, $zero, 7f
     move $a1, $v0
    sw $a2, 0x40($sp)
    sw $v0, 0x44($sp)
    jal __ll_mul
     move $a3, $v0
    sra $a2, $s0, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $s0, 0x44($sp)
    move $a1, $s0
    jal __ll_mul
     move $a3, $s0
    lw $t3, 0x54($sp)
    lw $t2, 0x50($sp)
    addu $a1, $v1, $t3
    sltu $at, $a1, $t3
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t2
    slt $at, $v0, $s2
    beq $at, $zero, 7f
     move $s0, $v0
    lw $t4, 0x29C($s1)
    lh $t8, 0xAA($sp)
    slt $at, $t4, $fp
    beq $at, $zero, 6f
     nop
    lw $a0, 0x0($s5)
    lw $a1, 0x8($s5)
    lw $a2, 0x1C($s1)
    lw $a3, 0x24($s1)
    jal DirectionBetween
     nop
    sll $s3, $v0, 16
    sll $a0, $v0, 16
    sra $t5, $s3, 16
    sra $t6, $a0, 16
    move $s3, $t5
    jal Sine
     move $a0, $t6
    sll $a0, $s3, 16
    sra $t7, $a0, 16
    move $s4, $v0
    jal Cosine
     move $a0, $t7
    subu $s0, $s2, $s0
    subu $a3, $zero, $s0
    sra $a2, $a3, 31
    subu $a1, $zero, $s4
    move $s3, $v0
    sra $a0, $a1, 31
    sw $a2, 0x40($sp)
    jal __ll_mul
     sw $a3, 0x44($sp)
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $s0, $v1
    move $a1, $s3
    jal __ll_mul
     sra $a0, $s3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t2, 0x1C($s1)
    lw $t4, 0x24($s1)
    subu $t3, $t2, $s0
    addu $t6, $t4, $v1
    sw $t3, 0x1C($s1)
    b 7f
     sw $t6, 0x24($s1)
6:
    lhu $t7, 0x2C6($s1)
    nop
    or $t9, $t7, $t8
    sh $t9, 0x2C6($s1)
7:
    lui $t0, %hi(frame_counter)
    addiu $t0, $t0, %lo(frame_counter)
    addiu $s1, $s1, 0x60C
    bne $s1, $t0, 1b
     nop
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
     addiu $sp, $sp, 0x98

# @routine 80088C80 TouchPushRiderOnly
# WHAT IT DOES: Lets a thing push away one rider, no more.
# HOW: Moves him out along the line between them.
# Entry: at, the thing's place; radius, height, its size; rider. Exit: nothing.
.section .text.TouchPushRiderOnly, "ax", @progbits
.globl TouchPushRiderOnly
TouchPushRiderOnly:
    sll $t6, $a3, 16
    sra $t7, $t6, 16
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    addiu $sp, $sp, -0x70
    subu $t8, $t8, $t7
    lui $t9, %hi(riders)
    sw $s0, 0x18($sp)
    addiu $t9, $t9, %lo(riders)
    sll $t8, $t8, 2
    addu $s0, $t8, $t9
    lb $t1, 0x13($s0)
    sw $ra, 0x1C($sp)
    sw $a0, 0x70($sp)
    beq $t1, $zero, 5f
     sw $a3, 0x7C($sp)
    lw $t3, 0x4($a0)
    lw $t4, 0x5C($s0)
    lw $t6, 0x70($sp)
    subu $t0, $t3, $t4
    bgez $t0, 1f
     move $v0, $a2
    b 2f
     subu $t0, $zero, $t0
1:
    lw $v0, 0x284($s0)
    nop
2:
    slt $at, $v0, $t0
    bne $at, $zero, 6f
     lw $ra, 0x1C($sp)
    lw $t7, 0x0($t6)
    lw $t8, 0x1C($s0)
    lw $t5, 0x280($s0)
    subu $v0, $t7, $t8
    bgez $v0, 3f
     addu $v1, $t5, $a1
    subu $v0, $zero, $v0
3:
    slt $at, $v0, $v1
    beq $at, $zero, 6f
     lw $ra, 0x1C($sp)
    lw $t9, 0x70($sp)
    lw $t2, 0x24($s0)
    lw $t1, 0x8($t9)
    sra $a2, $v0, 31
    subu $t0, $t1, $t2
    bgez $t0, 4f
     move $a0, $a2
    subu $t0, $zero, $t0
4:
    slt $at, $t0, $v1
    beq $at, $zero, 5f
     move $a1, $v0
    sw $a2, 0x20($sp)
    sw $v0, 0x24($sp)
    move $a3, $v0
    sw $v1, 0x64($sp)
    jal __ll_mul
     sw $t0, 0x5C($sp)
    lw $a3, 0x5C($sp)
    sw $v0, 0x30($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $v1, 0x34($sp)
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t5, 0x34($sp)
    lw $t4, 0x30($sp)
    addu $a1, $v1, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t4
    lw $t1, 0x64($sp)
    move $t0, $v0
    slt $at, $v0, $t1
    beq $at, $zero, 6f
     lw $ra, 0x1C($sp)
    lw $v0, 0x70($sp)
    lw $a2, 0x1C($s0)
    lw $a3, 0x24($s0)
    lw $a0, 0x0($v0)
    lw $a1, 0x8($v0)
    jal DirectionBetween
     sw $t0, 0x6C($sp)
    sll $a0, $v0, 16
    sra $t6, $a0, 16
    sh $v0, 0x4A($sp)
    jal Sine
     move $a0, $t6
    lh $a0, 0x4A($sp)
    jal Cosine
     sw $v0, 0x58($sp)
    lw $t0, 0x6C($sp)
    lw $t7, 0x64($sp)
    lw $t9, 0x58($sp)
    subu $t0, $t7, $t0
    subu $a3, $zero, $t0
    sra $a2, $a3, 31
    subu $a1, $zero, $t9
    sw $v0, 0x54($sp)
    sra $a0, $a1, 31
    sw $a2, 0x20($sp)
    jal __ll_mul
     sw $a3, 0x24($sp)
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a1, 0x54($sp)
    lw $a2, 0x20($sp)
    lw $a3, 0x24($sp)
    sw $v1, 0x50($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t6, 0x1C($s0)
    lw $t7, 0x50($sp)
    lw $t9, 0x24($s0)
    subu $t8, $t6, $t7
    addu $t4, $t9, $v1
    sw $t8, 0x1C($s0)
    sw $t4, 0x24($s0)
5:
    lw $ra, 0x1C($sp)
6:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80088E98 TouchTestRider
# WHAT IT DOES: Says whether a rider touches a thing.
# HOW: The tests of TouchPushRiders alone.
# Entry: at, the thing's place; radius, height, its size; rider. Exit: 1 or 0.
.section .text.TouchTestRider, "ax", @progbits
.globl TouchTestRider
TouchTestRider:
    sll $t6, $a3, 16
    sra $t7, $t6, 16
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    lui $t9, %hi(riders)
    addiu $t9, $t9, %lo(riders)
    sll $t8, $t8, 2
    addiu $sp, $sp, -0x68
    addu $v1, $t8, $t9
    lb $t2, 0x13($v1)
    sw $ra, 0x14($sp)
    sw $a0, 0x68($sp)
    sw $a3, 0x74($sp)
    bne $t2, $zero, 1f
     sh $zero, 0x40($sp)
    b 8f
     move $v0, $zero
1:
    lw $t3, 0x68($sp)
    lw $t5, 0x5C($v1)
    lw $t4, 0x4($t3)
    lw $t7, 0x68($sp)
    subu $v0, $t4, $t5
    bgez $v0, 2f
     move $a0, $a2
    b 3f
     subu $v0, $zero, $v0
2:
    lw $a0, 0x284($v1)
    nop
3:
    slt $at, $v0, $a0
    beq $at, $zero, 7f
     lh $v0, 0x40($sp)
    lw $t8, 0x0($t7)
    lw $t9, 0x1C($v1)
    lw $t6, 0x280($v1)
    subu $v0, $t8, $t9
    bgez $v0, 4f
     addu $t1, $t6, $a1
    subu $v0, $zero, $v0
4:
    slt $at, $v0, $t1
    beq $at, $zero, 6f
     nop
    lw $t2, 0x68($sp)
    lw $t4, 0x24($v1)
    lw $t3, 0x8($t2)
    sra $a2, $v0, 31
    subu $t0, $t3, $t4
    bgez $t0, 5f
     move $a0, $a2
    subu $t0, $zero, $t0
5:
    slt $at, $t0, $t1
    beq $at, $zero, 6f
     move $a1, $v0
    sw $a2, 0x18($sp)
    sw $v0, 0x1C($sp)
    move $a3, $v0
    sw $t0, 0x54($sp)
    jal __ll_mul
     sw $t1, 0x5C($sp)
    lw $a3, 0x54($sp)
    sw $v0, 0x28($sp)
    sra $a2, $a3, 31
    sw $a2, 0x18($sp)
    move $a0, $a2
    sw $v1, 0x2C($sp)
    sw $a3, 0x1C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x2C($sp)
    lw $t6, 0x28($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    lw $t1, 0x5C($sp)
    li $t8, 0x1
    slt $at, $v0, $t1
    beq $at, $zero, 7f
     lh $v0, 0x40($sp)
    sh $t8, 0x40($sp)
6:
    lh $v0, 0x40($sp)
7:
    nop
8:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x68
    jr $ra
     nop

# @routine 80089000 TouchBallRiders
# WHAT IT DOES: Leaves bits with every rider inside a ball.
# HOW: Measures from the middle of the rider, his width above his feet.
# Entry: at, the ball's middle; its radius; what, the bits for touches.
#   Exit: nothing.
.section .text.TouchBallRiders, "ax", @progbits
.globl TouchBallRiders
TouchBallRiders:
    addiu $sp, $sp, -0x88
    sw $s7, 0x30($sp)
    sll $s7, $a2, 16
    sw $s5, 0x28($sp)
    sw $s1, 0x18($sp)
    sra $t6, $s7, 16
    sw $s6, 0x2C($sp)
    sw $s4, 0x24($sp)
    lui $s1, %hi(riders)
    lui $s5, %hi(frame_counter)
    move $s4, $a0
    move $s6, $a1
    move $s7, $t6
    sw $ra, 0x34($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s0, 0x14($sp)
    sw $a2, 0x90($sp)
    addiu $s5, $s5, %lo(frame_counter)
    addiu $s1, $s1, %lo(riders)
1:
    lb $t7, 0x13($s1)
    nop
    beq $t7, $zero, 5f
     nop
    lw $t8, 0x1C($s1)
    lw $t9, 0x0($s4)
    lw $v1, 0x280($s1)
    subu $s2, $t8, $t9
    bgez $s2, 2f
     addu $s3, $v1, $s6
    subu $s2, $zero, $s2
2:
    slt $at, $s2, $s3
    beq $at, $zero, 5f
     nop
    lw $t0, 0x5C($s1)
    lw $t2, 0x4($s4)
    addu $t1, $v1, $t0
    subu $v0, $t1, $t2
    bgez $v0, 3f
     slt $at, $v0, $s3
    subu $v0, $zero, $v0
    slt $at, $v0, $s3
3:
    beq $at, $zero, 5f
     nop
    lw $t3, 0x24($s1)
    lw $t4, 0x8($s4)
    sra $a2, $v0, 31
    subu $s0, $t3, $t4
    bgez $s0, 4f
     move $a0, $a2
    subu $s0, $zero, $s0
4:
    slt $at, $s0, $s3
    beq $at, $zero, 5f
     move $a1, $v0
    sw $a2, 0x38($sp)
    sw $v0, 0x3C($sp)
    jal __ll_mul
     move $a3, $v0
    sra $a2, $s2, 31
    sw $a2, 0x38($sp)
    move $a0, $a2
    sw $v0, 0x48($sp)
    sw $v1, 0x4C($sp)
    sw $s2, 0x3C($sp)
    move $a1, $s2
    jal __ll_mul
     move $a3, $s2
    sra $a2, $s0, 31
    sw $a2, 0x38($sp)
    move $a0, $a2
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $s0, 0x3C($sp)
    move $a1, $s0
    jal __ll_mul
     move $a3, $s0
    lw $t9, 0x54($sp)
    lw $t3, 0x4C($sp)
    addu $t1, $v1, $t9
    sltu $at, $t1, $t9
    lw $t8, 0x50($sp)
    addu $t0, $at, $v0
    addu $a1, $t1, $t3
    lw $t2, 0x48($sp)
    sltu $at, $a1, $t3
    addu $t0, $t0, $t8
    addu $a0, $at, $t0
    jal SquareRoot
     addu $a0, $a0, $t2
    slt $at, $v0, $s3
    beq $at, $zero, 5f
     nop
    lhu $t4, 0x2C6($s1)
    nop
    or $t5, $t4, $s7
    sh $t5, 0x2C6($s1)
5:
    addiu $s1, $s1, 0x60C
    bne $s1, $s5, 1b
     nop
    lw $ra, 0x34($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    lw $s6, 0x2C($sp)
    lw $s7, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 800891B8 TouchBallRider
# WHAT IT DOES: Leaves bits with one rider if he is inside a ball, and says so.
# HOW: As TouchBallRiders, for one; never while his flicker_timer counts.
# Entry: at, radius, what, as there; rider. Exit: 1 if he was hit, else 0.
.section .text.TouchBallRider, "ax", @progbits
.globl TouchBallRider
TouchBallRider:
    sll $t6, $a3, 16
    sra $t7, $t6, 16
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    lui $t9, %hi(riders)
    addiu $t9, $t9, %lo(riders)
    sll $t8, $t8, 2
    addu $t1, $t8, $t9
    lb $t4, 0x13($t1)
    addiu $sp, $sp, -0x60
    sw $ra, 0x14($sp)
    sw $a2, 0x68($sp)
    bne $t4, $zero, 1f
     sw $a3, 0x6C($sp)
    b 7f
     move $v0, $zero
1:
    lh $t5, 0x320($t1)
    nop
    beq $t5, $zero, 2f
     nop
    b 7f
     move $v0, $zero
2:
    lw $t6, 0x1C($t1)
    lw $t7, 0x0($a0)
    lw $v1, 0x280($t1)
    subu $t2, $t6, $t7
    bgez $t2, 3f
     addu $t3, $v1, $a1
    subu $t2, $zero, $t2
3:
    slt $at, $t2, $t3
    beq $at, $zero, 7f
     move $v0, $zero
    lw $t8, 0x5C($t1)
    lw $t4, 0x4($a0)
    addu $t9, $v1, $t8
    subu $v0, $t9, $t4
    bgez $v0, 4f
     slt $at, $v0, $t3
    subu $v0, $zero, $v0
    slt $at, $v0, $t3
4:
    beq $at, $zero, 6f
     nop
    lw $t5, 0x24($t1)
    lw $t6, 0x8($a0)
    sra $a2, $v0, 31
    subu $t0, $t5, $t6
    bgez $t0, 5f
     move $a0, $a2
    subu $t0, $zero, $t0
5:
    slt $at, $t0, $t3
    beq $at, $zero, 6f
     move $a1, $v0
    sw $a2, 0x18($sp)
    sw $v0, 0x1C($sp)
    move $a3, $v0
    sw $t0, 0x48($sp)
    sw $t1, 0x24($sp)
    sw $t2, 0x50($sp)
    jal __ll_mul
     sw $t3, 0x54($sp)
    lw $a3, 0x50($sp)
    sw $v0, 0x28($sp)
    sra $a2, $a3, 31
    sw $a2, 0x18($sp)
    move $a0, $a2
    sw $v1, 0x2C($sp)
    sw $a3, 0x1C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x48($sp)
    sw $v0, 0x30($sp)
    sra $a2, $a3, 31
    sw $a2, 0x18($sp)
    move $a0, $a2
    sw $v1, 0x34($sp)
    sw $a3, 0x1C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t9, 0x34($sp)
    lw $t7, 0x2C($sp)
    addu $t5, $v1, $t9
    sltu $at, $t5, $t9
    lw $t8, 0x30($sp)
    addu $t4, $at, $v0
    addu $a1, $t5, $t7
    lw $t6, 0x28($sp)
    sltu $at, $a1, $t7
    addu $t4, $t4, $t8
    addu $a0, $at, $t4
    jal SquareRoot
     addu $a0, $a0, $t6
    lw $t3, 0x54($sp)
    lw $t1, 0x24($sp)
    slt $at, $v0, $t3
    beq $at, $zero, 7f
     move $v0, $zero
    lhu $t8, 0x2C6($t1)
    lh $t9, 0x6A($sp)
    li $v0, 0x1
    or $t4, $t8, $t9
    b 7f
     sh $t4, 0x2C6($t1)
6:
    move $v0, $zero
7:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x60
    jr $ra
     nop
