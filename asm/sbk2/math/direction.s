# Which way something lies: the arc tangent, in 8192ths of a turn.

.set noreorder
.set noat
.set nomacro

# @routine 8006CF7C DirectionOfLine
# WHAT IT DOES: Gives the direction of a line on the ground.
# HOW: Splits the plane in quarters by the signs, each quarter in halves by which part is longer, and looks up short over
#   long. The table counts in 4096ths of a turn, so the angle is doubled.
# Entry: the line's x and z. Exit: the angle, 0 to 0x1FFF; 0 for no line at all.
.section .text.DirectionOfLine, "ax", @progbits
.globl DirectionOfLine
DirectionOfLine:
    addiu $sp, $sp, -0x18
    subu $a1, $zero, $a1
    sltiu $v0, $a0, 0x1
    sltiu $v1, $a1, 0x1
    and $v0, $v0, $v1
    bne $v0, $zero, 10f
     sw $ra, 0x10($sp)
    nor $v1, $zero, $a0
    srl $v1, $v1, 31
    nor $v0, $zero, $a1
    srl $v0, $v0, 31
    and $v1, $v1, $v0
    beq $v1, $zero, 2f
     slt $v0, $a0, $a1
    beq $v0, $zero, 1f
     addu $a3, $a1, $zero
    li $v0, 0x280
    mult $a0, $v0
    sra $a2, $a1, 31
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    sll $v0, $v1, 16
    sra $v0, $v0, 15
    lui $at, %hi(slope_angles)
    addu $at, $at, $v0
    lh $v0, %lo(slope_angles)($at)
    subu $v0, $zero, $v0
    sll $v0, $v0, 1
    j 11f
     andi $v0, $v0, 0x1FFE
1:
    li $v0, 0x280
    mult $a1, $v0
    addu $a3, $a0, $zero
    sra $a2, $a0, 31
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    sll $v0, $v1, 16
    sra $v0, $v0, 15
    lui $v1, %hi(slope_angles)
    addu $v1, $v1, $v0
    lhu $v1, %lo(slope_angles)($v1)
    j 8f
     li $v0, 0x400
2:
    nor $v0, $zero, $a0
    srl $v0, $v0, 31
    srl $v1, $a1, 31
    and $v0, $v0, $v1
    beq $v0, $zero, 4f
     srl $a2, $a0, 31
    subu $a1, $zero, $a1
    slt $v0, $a1, $a0
    beq $v0, $zero, 3f
     addu $a3, $a0, $zero
    li $v0, 0x280
    mult $a1, $v0
    sra $a2, $a0, 31
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    sll $v0, $v1, 16
    sra $v0, $v0, 15
    lui $at, %hi(slope_angles)
    addu $at, $at, $v0
    lhu $v0, %lo(slope_angles)($at)
    j 9f
     addiu $v0, $v0, 0x400
3:
    li $v0, 0x280
    mult $a0, $v0
    addu $a3, $a1, $zero
    sra $a2, $a1, 31
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    sll $v0, $v1, 16
    sra $v0, $v0, 15
    lui $v1, %hi(slope_angles)
    addu $v1, $v1, $v0
    lhu $v1, %lo(slope_angles)($v1)
    j 8f
     li $v0, 0x800
4:
    and $v0, $a2, $v1
    beq $v0, $zero, 6f
     nor $v0, $zero, $a1
    subu $a0, $zero, $a0
    subu $a1, $zero, $a1
    slt $v0, $a0, $a1
    beq $v0, $zero, 5f
     addu $a3, $a1, $zero
    li $v0, 0x280
    mult $a0, $v0
    sra $a2, $a1, 31
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    sll $v0, $v1, 16
    sra $v0, $v0, 15
    lui $at, %hi(slope_angles)
    addu $at, $at, $v0
    lhu $v0, %lo(slope_angles)($at)
    j 9f
     addiu $v0, $v0, 0x800
5:
    li $v0, 0x280
    mult $a1, $v0
    addu $a3, $a0, $zero
    sra $a2, $a0, 31
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    sll $v0, $v1, 16
    sra $v0, $v0, 15
    lui $v1, %hi(slope_angles)
    addu $v1, $v1, $v0
    lhu $v1, %lo(slope_angles)($v1)
    j 8f
     li $v0, 0xC00
6:
    srl $v0, $v0, 31
    and $v0, $a2, $v0
    beq $v0, $zero, 10f
     subu $a0, $zero, $a0
    slt $v0, $a1, $a0
    beq $v0, $zero, 7f
     addu $a3, $a0, $zero
    li $v0, 0x280
    mult $a1, $v0
    sra $a2, $a0, 31
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    sll $v0, $v1, 16
    sra $v0, $v0, 15
    lui $at, %hi(slope_angles)
    addu $at, $at, $v0
    lhu $v0, %lo(slope_angles)($at)
    j 9f
     addiu $v0, $v0, 0xC00
7:
    li $v0, 0x280
    mult $a0, $v0
    addu $a3, $a1, $zero
    sra $a2, $a1, 31
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    sll $v0, $v1, 16
    sra $v0, $v0, 15
    lui $v1, %hi(slope_angles)
    addu $v1, $v1, $v0
    lhu $v1, %lo(slope_angles)($v1)
    li $v0, 0x1000
8:
    subu $v0, $v0, $v1
9:
    sll $v0, $v0, 16
    sra $v0, $v0, 15
    subu $v0, $zero, $v0
    j 11f
     andi $v0, $v0, 0x1FFF
10:
    addu $v0, $zero, $zero
11:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8006D21C DirectionBetween
# WHAT IT DOES: Gives the direction from one place to another.
# HOW: DirectionOfLine of the difference.
# Entry: x and z of the first, x and z of the second. Exit: the angle.
.section .text.DirectionBetween, "ax", @progbits
.globl DirectionBetween
DirectionBetween:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    subu $a0, $a2, $a0
    jal DirectionOfLine
     subu $a1, $a3, $a1
    sll $v0, $v0, 16
    lw $ra, 0x10($sp)
    sra $v0, $v0, 16
    jr $ra
     addiu $sp, $sp, 0x18
