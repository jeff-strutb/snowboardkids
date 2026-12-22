# Which way something lies: the arc tangent, in 4096ths of a turn.

.set noreorder
.set noat
.set nomacro

# @routine 8004908C DirectionOfLine
# WHAT IT DOES: Gives the direction of a line on the ground.
# HOW: Splits the plane in quarters by the signs, each quarter in halves by
#   which part is longer, and looks up short over long. The result is negative
#   or 0; its low 12 bits are the angle.
# Entry: the line's x and z. Exit: the angle, 0 for no line at all.
.section .text.DirectionOfLine, "ax", @progbits
.globl DirectionOfLine
DirectionOfLine:
    addiu $sp, $sp, -0x20
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    move $s1, $a0
    sw $ra, 0x1C($sp)
    bne $a0, $zero, 1f
     subu $s0, $zero, $a1
    bne $s0, $zero, 1f
     nop
    b 9f
     move $v0, $zero
1:
    bltz $s1, 3f
     nop
    bltz $s0, 3f
     slt $at, $s1, $s0
    beq $at, $zero, 2f
     li $a0, 0x0
    li $a0, 0x0
    li $a1, 0x280
    move $a3, $s1
    jal __ll_mul
     sra $a2, $s1, 31
    move $a0, $v0
    move $a1, $v1
    move $a3, $s0
    jal __ll_div
     sra $a2, $s0, 31
    sll $t7, $v1, 16
    sra $t8, $t7, 16
    sll $t9, $t8, 1
    lui $a0, %hi(arc_tangents)
    addu $a0, $a0, $t9
    lh $a0, %lo(arc_tangents)($a0)
    nop
    subu $v0, $zero, $a0
    sll $t0, $v0, 16
    b 9f
     sra $v0, $t0, 16
2:
    li $a1, 0x280
    move $a3, $s0
    jal __ll_mul
     sra $a2, $s0, 31
    move $a0, $v0
    move $a1, $v1
    move $a3, $s1
    jal __ll_div
     sra $a2, $s1, 31
    sll $t3, $v1, 16
    sra $t4, $t3, 16
    sll $t5, $t4, 1
    lui $t6, %hi(arc_tangents)
    addu $t6, $t6, $t5
    lh $t6, %lo(arc_tangents)($t6)
    li $t7, 0x400
    subu $t9, $t7, $t6
    subu $v0, $zero, $t9
    sll $t0, $v0, 16
    b 9f
     sra $v0, $t0, 16
3:
    bltz $s1, 5f
     nop
    bgez $s0, 5f
     li $v0, -0x1
    multu $s0, $v0
    li $a0, 0x0
    li $a1, 0x280
    move $a3, $s1
    mflo $s0
    slt $at, $s0, $s1
    beq $at, $zero, 4f
     sra $a2, $s0, 31
    li $a0, 0x0
    li $a1, 0x280
    jal __ll_mul
     move $a3, $s0
    move $a0, $v0
    move $a1, $v1
    move $a3, $s1
    jal __ll_div
     sra $a2, $s1, 31
    sll $t3, $v1, 16
    sra $t4, $t3, 16
    sll $t5, $t4, 1
    lui $a0, %hi(arc_tangents)
    addu $a0, $a0, $t5
    lh $a0, %lo(arc_tangents)($a0)
    nop
    addiu $t6, $a0, 0x400
    subu $v0, $zero, $t6
    sll $t8, $v0, 16
    b 9f
     sra $v0, $t8, 16
4:
    jal __ll_mul
     sra $a2, $s1, 31
    move $a0, $v0
    move $a1, $v1
    move $a3, $s0
    jal __ll_div
     sra $a2, $s0, 31
    sll $t1, $v1, 16
    sra $t2, $t1, 16
    sll $t3, $t2, 1
    lui $t4, %hi(arc_tangents)
    addu $t4, $t4, $t3
    lh $t4, %lo(arc_tangents)($t4)
    li $t5, 0x800
    subu $t6, $t5, $t4
    subu $v0, $zero, $t6
    sll $t8, $v0, 16
    b 9f
     sra $v0, $t8, 16
5:
    bgez $s1, 7f
     nop
    bgez $s0, 7f
     li $v0, -0x1
    multu $s1, $v0
    li $a0, 0x0
    li $a1, 0x280
    mflo $s1
    sra $a2, $s1, 31
    nop
    multu $s0, $v0
    mflo $s0
    slt $at, $s1, $s0
    beq $at, $zero, 6f
     move $a3, $s0
    li $a0, 0x0
    li $a1, 0x280
    jal __ll_mul
     move $a3, $s1
    move $a0, $v0
    move $a1, $v1
    move $a3, $s0
    jal __ll_div
     sra $a2, $s0, 31
    sll $t1, $v1, 16
    sra $t2, $t1, 16
    sll $t3, $t2, 1
    lui $a0, %hi(arc_tangents)
    addu $a0, $a0, $t3
    lh $a0, %lo(arc_tangents)($a0)
    nop
    addiu $t4, $a0, 0x800
    subu $v0, $zero, $t4
    sll $t7, $v0, 16
    b 9f
     sra $v0, $t7, 16
6:
    jal __ll_mul
     sra $a2, $s0, 31
    move $a0, $v0
    move $a1, $v1
    move $a3, $s1
    jal __ll_div
     sra $a2, $s1, 31
    sll $t9, $v1, 16
    sra $t0, $t9, 16
    sll $t1, $t0, 1
    lui $t2, %hi(arc_tangents)
    addu $t2, $t2, $t1
    lh $t2, %lo(arc_tangents)($t2)
    li $t3, 0xC00
    subu $t4, $t3, $t2
    subu $v0, $zero, $t4
    sll $t7, $v0, 16
    b 9f
     sra $v0, $t7, 16
7:
    bgez $s1, 9f
     move $v0, $zero
    bltz $s0, 9f
     nop
    li $v0, -0x1
    multu $s1, $v0
    sra $a2, $s0, 31
    li $a0, 0x0
    li $a1, 0x280
    mflo $s1
    slt $at, $s0, $s1
    beq $at, $zero, 8f
     move $a3, $s1
    li $a0, 0x0
    li $a1, 0x280
    jal __ll_mul
     move $a3, $s0
    move $a0, $v0
    move $a1, $v1
    move $a3, $s1
    jal __ll_div
     sra $a2, $s1, 31
    sll $t9, $v1, 16
    sra $t0, $t9, 16
    sll $t1, $t0, 1
    lui $a0, %hi(arc_tangents)
    addu $a0, $a0, $t1
    lh $a0, %lo(arc_tangents)($a0)
    nop
    addiu $t2, $a0, 0xC00
    subu $v0, $zero, $t2
    sll $t5, $v0, 16
    b 9f
     sra $v0, $t5, 16
8:
    jal __ll_mul
     sra $a2, $s1, 31
    move $a0, $v0
    move $a1, $v1
    move $a3, $s0
    jal __ll_div
     sra $a2, $s0, 31
    sll $t6, $v1, 16
    sra $t8, $t6, 16
    sll $t9, $t8, 1
    lui $t0, %hi(arc_tangents)
    addu $t0, $t0, $t9
    lh $t0, %lo(arc_tangents)($t0)
    li $t1, 0x1000
    subu $t2, $t1, $t0
    subu $v0, $zero, $t2
    sll $t5, $v0, 16
    b 9f
     sra $v0, $t5, 16
9:
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004940C DirectionBetween
# WHAT IT DOES: Gives the direction from one place to another.
# HOW: DirectionOfLine of the difference.
# Entry: x and z of the first, x and z of the second. Exit: the angle.
.section .text.DirectionBetween, "ax", @progbits
.globl DirectionBetween
DirectionBetween:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    sw $a1, 0x1C($sp)
    subu $a1, $a3, $a1
    jal DirectionOfLine
     subu $a0, $a2, $a0
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
