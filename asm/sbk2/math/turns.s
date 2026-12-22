# Turns in space: sine and cosine, 3 by 3 matrices of 3.13 fixed point made from angles, their products, and points
# turned by them. A full turn is 0x2000. Points are rows: a point times a matrix gives the turned point.

.set noreorder
.set noat
.set nomacro

# @routine 8006A540 Sine
# WHAT IT DOES: The sine of an angle.
# HOW: From the library's table, two bits fewer; the two peaks are given by hand, as the table cannot hold 1.0.
# Entry: an angle, any number of turns. Exit: -0x2000 to 0x2000.
.section .text.Sine, "ax", @progbits
.globl Sine
Sine:
    addiu $sp, $sp, -0x18
    andi $a0, $a0, 0x1FFF
    addu $v1, $a0, $zero
    li $v0, 0x800
    bne $v1, $v0, 1f
     sw $ra, 0x10($sp)
    j 2f
     li $v0, 0x2000
1:
    li $v0, 0x1800
    beql $v1, $v0, 2f
     li $v0, -0x2000
    jal sins
     sll $a0, $a0, 3
    sll $v0, $v0, 16
    sra $v0, $v0, 18
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8006A588 Cosine
# WHAT IT DOES: The cosine of an angle.
# HOW: As Sine; the peaks are at no turn and at half a turn.
# Entry: an angle, any number of turns. Exit: -0x2000 to 0x2000.
.section .text.Cosine, "ax", @progbits
.globl Cosine
Cosine:
    addiu $sp, $sp, -0x18
    andi $a0, $a0, 0x1FFF
    addu $v1, $a0, $zero
    bne $v1, $zero, 1f
     sw $ra, 0x10($sp)
    j 2f
     li $v0, 0x2000
1:
    li $v0, 0x1000
    beql $v1, $v0, 2f
     li $v0, -0x2000
    jal coss
     sll $a0, $a0, 3
    sll $v0, $v0, 16
    sra $v0, $v0, 18
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8006A5CC TurnX
# WHAT IT DOES: Makes a turn about the x axis.
# HOW: Sets the nine places; the move is left alone.
# Entry: out, the angle. Exit: the turn is set.
.section .text.TurnX, "ax", @progbits
.globl TurnX
TurnX:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    sll $s0, $a1, 16
    sra $s0, $s0, 16
    sw $ra, 0x18($sp)
    jal Sine
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal Cosine
     addu $s0, $v0, $zero
    li $v1, 0x2000
    sh $v1, 0x0($s1)
    addu $v1, $s0, $zero
    subu $s0, $zero, $s0
    sh $zero, 0x2($s1)
    sh $zero, 0x4($s1)
    sh $zero, 0x6($s1)
    sh $v0, 0x8($s1)
    sh $v1, 0xA($s1)
    sh $zero, 0xC($s1)
    sh $s0, 0xE($s1)
    sh $v0, 0x10($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006A640 TurnY
# WHAT IT DOES: Makes a turn about the y axis, a heading.
# HOW: Sets the nine places; the move is left alone.
# Entry: out, the angle. Exit: the turn is set.
.section .text.TurnY, "ax", @progbits
.globl TurnY
TurnY:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    sll $s0, $a1, 16
    sra $s0, $s0, 16
    sw $ra, 0x18($sp)
    jal Sine
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal Cosine
     addu $s0, $v0, $zero
    subu $v1, $zero, $s0
    sh $v1, 0x4($s1)
    li $v1, 0x2000
    sh $v0, 0x0($s1)
    sh $zero, 0x2($s1)
    sh $zero, 0x6($s1)
    sh $v1, 0x8($s1)
    sh $zero, 0xA($s1)
    sh $s0, 0xC($s1)
    sh $zero, 0xE($s1)
    sh $v0, 0x10($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006A6B0 TurnZ
# WHAT IT DOES: Makes a turn about the z axis.
# HOW: Sets the nine places; the move is left alone.
# Entry: out, the angle. Exit: the turn is set.
.section .text.TurnZ, "ax", @progbits
.globl TurnZ
TurnZ:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    sll $s0, $a1, 16
    sra $s0, $s0, 16
    sw $ra, 0x18($sp)
    jal Sine
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal Cosine
     addu $s0, $v0, $zero
    addu $v1, $s0, $zero
    subu $s0, $zero, $s0
    sh $v0, 0x0($s1)
    sh $v0, 0x8($s1)
    li $v0, 0x2000
    sh $v1, 0x2($s1)
    sh $zero, 0x4($s1)
    sh $s0, 0x6($s1)
    sh $zero, 0xA($s1)
    sh $zero, 0xC($s1)
    sh $zero, 0xE($s1)
    sh $v0, 0x10($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006A724 TurnXY
# WHAT IT DOES: Makes a turn about x, then y: a slope and a heading.
# HOW: The product of the two written out.
# Entry: out, the two angles. Exit: the turn is set.
.section .text.TurnXY, "ax", @progbits
.globl TurnXY
TurnXY:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s0, 0x10($sp)
    sll $s0, $a1, 16
    sra $s0, $s0, 16
    addu $a0, $s0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    sw $ra, 0x24($sp)
    sw $s4, 0x20($sp)
    jal Sine
     sw $s3, 0x1C($sp)
    addu $a0, $s0, $zero
    jal Cosine
     addu $s4, $v0, $zero
    sll $s1, $s1, 16
    sra $s1, $s1, 16
    addu $a0, $s1, $zero
    jal Sine
     addu $s3, $v0, $zero
    addu $a0, $s1, $zero
    jal Cosine
     addu $s0, $v0, $zero
    nop
    mult $s4, $s0
    mflo $v1
    addu $a1, $v0, $zero
    subu $v0, $zero, $s0
    sh $a1, 0x0($s2)
    sh $zero, 0x2($s2)
    bgez $v1, 1f
     sh $v0, 0x4($s2)
    addiu $v1, $v1, 0x1FFF
1:
    nop
    mult $s4, $a1
    mflo $a0
    sra $v0, $v1, 13
    sh $v0, 0x6($s2)
    bgez $a0, 2f
     sh $s3, 0x8($s2)
    addiu $a0, $a0, 0x1FFF
2:
    nop
    mult $s3, $s0
    mflo $v1
    sra $v0, $a0, 13
    nop
    bgez $v1, 3f
     sh $v0, 0xA($s2)
    addiu $v1, $v1, 0x1FFF
3:
    nop
    mult $s3, $a1
    mflo $a0
    sra $v0, $v1, 13
    sh $v0, 0xC($s2)
    subu $v0, $zero, $s4
    bgez $a0, 4f
     sh $v0, 0xE($s2)
    addiu $a0, $a0, 0x1FFF
4:
    sra $v0, $a0, 13
    sh $v0, 0x10($s2)
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8006A838 TurnYX
# WHAT IT DOES: Makes a turn about y, then x: what a camera needs.
# HOW: The product of the two written out.
# Entry: out, the angles about y and x. Exit: the turn is set.
.section .text.TurnYX, "ax", @progbits
.globl TurnYX
TurnYX:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s0, 0x10($sp)
    sll $s0, $a2, 16
    sra $s0, $s0, 16
    addu $a0, $s0, $zero
    sw $ra, 0x20($sp)
    jal Sine
     sw $s3, 0x1C($sp)
    addu $a0, $s0, $zero
    jal Cosine
     addu $s3, $v0, $zero
    sll $s1, $s1, 16
    sra $s1, $s1, 16
    addu $a0, $s1, $zero
    jal Sine
     addu $s0, $v0, $zero
    addu $a0, $s1, $zero
    jal Cosine
     addu $s1, $v0, $zero
    subu $a0, $zero, $s1
    subu $a1, $zero, $s3
    mult $a0, $a1
    mflo $v1
    addu $a2, $v0, $zero
    nop
    bgez $v1, 1f
     sh $a2, 0x0($s2)
    addiu $v1, $v1, 0x1FFF
1:
    nop
    mult $a0, $s0
    mflo $a0
    sra $v0, $v1, 13
    nop
    bgez $a0, 2f
     sh $v0, 0x2($s2)
    addiu $a0, $a0, 0x1FFF
2:
    nop
    mult $a2, $a1
    mflo $a1
    sra $v0, $a0, 13
    sh $v0, 0x4($s2)
    sh $zero, 0x6($s2)
    sh $s0, 0x8($s2)
    sh $s3, 0xA($s2)
    bgez $a1, 3f
     sh $s1, 0xC($s2)
    addiu $a1, $a1, 0x1FFF
3:
    nop
    mult $a2, $s0
    mflo $v1
    sra $v0, $a1, 13
    nop
    bgez $v1, 4f
     sh $v0, 0xE($s2)
    addiu $v1, $v1, 0x1FFF
4:
    sra $v0, $v1, 13
    sh $v0, 0x10($s2)
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8006A948 TurnZX
# WHAT IT DOES: Makes a turn about z, then x.
# HOW: The product of the two written out.
# Entry: out, the angles about z and x. Exit: the turn is set.
.section .text.TurnZX, "ax", @progbits
.globl TurnZX
TurnZX:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s0, 0x10($sp)
    sll $s0, $a1, 16
    sra $s0, $s0, 16
    addu $a0, $s0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    sw $ra, 0x20($sp)
    jal Sine
     sw $s3, 0x1C($sp)
    addu $a0, $s0, $zero
    jal Cosine
     addu $s3, $v0, $zero
    sll $s1, $s1, 16
    sra $s1, $s1, 16
    addu $a0, $s1, $zero
    jal Sine
     addu $s0, $v0, $zero
    addu $a0, $s1, $zero
    jal Cosine
     addu $s1, $v0, $zero
    addu $a1, $v0, $zero
    mult $s3, $a1
    mflo $v0
    nop
    nop
    bgez $v0, 1f
     sh $s0, 0x0($s2)
    addiu $v0, $v0, 0x1FFF
1:
    nop
    mult $s3, $s1
    mflo $v1
    sra $v0, $v0, 13
    nop
    bgez $v1, 2f
     sh $v0, 0x2($s2)
    addiu $v1, $v1, 0x1FFF
2:
    nop
    mult $s0, $a1
    mflo $a0
    sra $v0, $v1, 13
    sh $v0, 0x4($s2)
    subu $v0, $zero, $s3
    bgez $a0, 3f
     sh $v0, 0x6($s2)
    addiu $a0, $a0, 0x1FFF
3:
    nop
    mult $s0, $s1
    mflo $v1
    sra $v0, $a0, 13
    nop
    bgez $v1, 4f
     sh $v0, 0x8($s2)
    addiu $v1, $v1, 0x1FFF
4:
    sra $v0, $v1, 13
    sh $v0, 0xA($s2)
    subu $v0, $zero, $s1
    sh $zero, 0xC($s2)
    sh $v0, 0xE($s2)
    sh $a1, 0x10($s2)
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8006AA5C TurnZY
# WHAT IT DOES: Makes a turn about z, then y.
# HOW: The product of the two written out.
# Entry: out, the angles about z and y. Exit: the turn is set.
.section .text.TurnZY, "ax", @progbits
.globl TurnZY
TurnZY:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s0, 0x10($sp)
    sll $s0, $a1, 16
    sra $s0, $s0, 16
    addu $a0, $s0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    sw $ra, 0x20($sp)
    jal Sine
     sw $s3, 0x1C($sp)
    addu $a0, $s0, $zero
    jal Cosine
     addu $s3, $v0, $zero
    sll $s1, $s1, 16
    sra $s1, $s1, 16
    addu $a0, $s1, $zero
    jal Sine
     addu $s0, $v0, $zero
    addu $a0, $s1, $zero
    jal Cosine
     addu $s1, $v0, $zero
    addu $a2, $v0, $zero
    mult $s0, $a2
    mflo $v0
    nop
    nop
    bltzl $v0, 1f
     addiu $v0, $v0, 0x1FFF
1:
    subu $a3, $zero, $s1
    mult $s0, $a3
    mflo $a0
    sra $v0, $v0, 13
    sh $v0, 0x0($s2)
    bgez $a0, 2f
     sh $s3, 0x2($s2)
    addiu $a0, $a0, 0x1FFF
2:
    subu $a1, $zero, $s3
    mult $a1, $a2
    mflo $v1
    sra $v0, $a0, 13
    nop
    bgez $v1, 3f
     sh $v0, 0x4($s2)
    addiu $v1, $v1, 0x1FFF
3:
    nop
    mult $a1, $a3
    mflo $a0
    sra $v0, $v1, 13
    sh $v0, 0x6($s2)
    bgez $a0, 4f
     sh $s0, 0x8($s2)
    addiu $a0, $a0, 0x1FFF
4:
    sra $v0, $a0, 13
    sh $v0, 0xA($s2)
    sh $s1, 0xC($s2)
    sh $zero, 0xE($s2)
    sh $a2, 0x10($s2)
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8006AB64 TurnXYZ
# WHAT IT DOES: Makes a turn about x, then y, then z in one go.
# HOW: The product of the three written out.
# Entry: out, the three angles. Exit: the turn is set.
.section .text.TurnXYZ, "ax", @progbits
.globl TurnXYZ
TurnXYZ:
    addiu $sp, $sp, -0x30
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $s0, 0x10($sp)
    sll $s0, $a1, 16
    sra $s0, $s0, 16
    addu $a0, $s0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a3, $zero
    sw $ra, 0x2C($sp)
    sw $s6, 0x28($sp)
    sw $s5, 0x24($sp)
    jal Sine
     sw $s4, 0x20($sp)
    addu $a0, $s0, $zero
    jal Cosine
     addu $s6, $v0, $zero
    sll $s1, $s1, 16
    sra $s1, $s1, 16
    addu $a0, $s1, $zero
    jal Sine
     addu $s5, $v0, $zero
    addu $a0, $s1, $zero
    jal Cosine
     addu $s1, $v0, $zero
    sll $s2, $s2, 16
    sra $s2, $s2, 16
    addu $a0, $s2, $zero
    jal Sine
     addu $s4, $v0, $zero
    addu $a0, $s2, $zero
    jal Cosine
     addu $s0, $v0, $zero
    addu $a3, $v0, $zero
    mult $s4, $a3
    mflo $v0
    nop
    nop
    bltzl $v0, 1f
     addiu $v0, $v0, 0x1FFF
1:
    nop
    mult $s4, $s0
    mflo $v1
    sra $v0, $v0, 13
    nop
    bgez $v1, 2f
     sh $v0, 0x0($s3)
    addiu $v1, $v1, 0x1FFF
2:
    nop
    mult $s6, $s1
    mflo $a0
    sra $v0, $v1, 13
    sh $v0, 0x2($s3)
    subu $v0, $zero, $s1
    sh $v0, 0x4($s3)
    bgez $a0, 3f
     addu $v1, $a0, $zero
    addiu $v1, $a0, 0x1FFF
3:
    sra $a1, $v1, 13
    mult $a1, $a3
    mflo $v1
    subu $t0, $zero, $s0
    nop
    mult $s5, $t0
    mflo $v0
    addu $v0, $v1, $v0
    nop
    bltzl $v0, 4f
     addiu $v0, $v0, 0x1FFF
4:
    sra $v0, $v0, 13
    sh $v0, 0x6($s3)
    mult $a1, $s0
    mflo $v1
    nop
    nop
    mult $s5, $a3
    mflo $v0
    addu $v0, $v1, $v0
    nop
    bltzl $v0, 5f
     addiu $v0, $v0, 0x1FFF
5:
    nop
    mult $s6, $s4
    mflo $v1
    sra $v0, $v0, 13
    nop
    bgez $v1, 6f
     sh $v0, 0x8($s3)
    addiu $v1, $v1, 0x1FFF
6:
    nop
    mult $s5, $s1
    mflo $a0
    sra $v0, $v1, 13
    sh $v0, 0xA($s3)
    bgez $a0, 7f
     addu $v1, $a0, $zero
    addiu $v1, $a0, 0x1FFF
7:
    sra $a2, $v1, 13
    mult $a2, $a3
    mflo $v1
    subu $a1, $zero, $s6
    nop
    mult $a1, $t0
    mflo $v0
    addu $v0, $v1, $v0
    nop
    bltzl $v0, 8f
     addiu $v0, $v0, 0x1FFF
8:
    sra $v0, $v0, 13
    sh $v0, 0xC($s3)
    mult $a2, $s0
    mflo $v1
    nop
    nop
    mult $a1, $a3
    mflo $v0
    addu $v0, $v1, $v0
    nop
    bltzl $v0, 9f
     addiu $v0, $v0, 0x1FFF
9:
    nop
    mult $s5, $s4
    mflo $v1
    sra $v0, $v0, 13
    nop
    bgez $v1, 10f
     sh $v0, 0xE($s3)
    addiu $v1, $v1, 0x1FFF
10:
    sra $v0, $v1, 13
    sh $v0, 0x10($s3)
    lw $ra, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8006AD9C TurnZXY
# WHAT IT DOES: Makes a turn about z, then x, then y in one go: what a body with a heading, a slope and a roll needs.
#   Nothing is known to reach it.
# HOW: The product of the three written out.
# Entry: out, the angles about z, x and y. Exit: the turn is set.
.section .text.TurnZXY, "ax", @progbits
.globl TurnZXY
TurnZXY:
    addiu $sp, $sp, -0x30
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sw $s0, 0x10($sp)
    sll $s0, $a2, 16
    sra $s0, $s0, 16
    addu $a0, $s0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a3, $zero
    sw $ra, 0x2C($sp)
    sw $s6, 0x28($sp)
    sw $s5, 0x24($sp)
    jal Sine
     sw $s4, 0x20($sp)
    addu $a0, $s0, $zero
    jal Cosine
     addu $s6, $v0, $zero
    sll $s1, $s1, 16
    sra $s1, $s1, 16
    addu $a0, $s1, $zero
    jal Sine
     addu $s5, $v0, $zero
    addu $a0, $s1, $zero
    jal Cosine
     addu $s4, $v0, $zero
    sll $s2, $s2, 16
    sra $s2, $s2, 16
    addu $a0, $s2, $zero
    jal Sine
     addu $s1, $v0, $zero
    addu $a0, $s2, $zero
    jal Cosine
     addu $s0, $v0, $zero
    nop
    mult $s0, $s6
    mflo $a0
    addu $a2, $v0, $zero
    nop
    mult $a2, $s1
    mflo $a1
    nop
    nop
    bgez $a0, 1f
     addu $v1, $a0, $zero
    addiu $v1, $a0, 0x1FFF
1:
    sra $a3, $v1, 13
    mult $a3, $s4
    mflo $v0
    addu $v0, $a1, $v0
    nop
    bltzl $v0, 2f
     addiu $v0, $v0, 0x1FFF
2:
    nop
    mult $s0, $s5
    mflo $v1
    sra $v0, $v0, 13
    nop
    bgez $v1, 3f
     sh $v0, 0x0($s3)
    addiu $v1, $v1, 0x1FFF
3:
    sra $v0, $v1, 13
    sh $v0, 0x2($s3)
    subu $t0, $zero, $s4
    mult $a2, $t0
    mflo $v1
    nop
    nop
    mult $a3, $s1
    mflo $v0
    addu $v0, $v1, $v0
    nop
    bltzl $v0, 4f
     addiu $v0, $v0, 0x1FFF
4:
    nop
    mult $a2, $s6
    mflo $a0
    sra $v0, $v0, 13
    sh $v0, 0x4($s3)
    subu $a3, $zero, $s0
    mult $a3, $s1
    mflo $v1
    nop
    nop
    bgez $a0, 5f
     addu $v0, $a0, $zero
    addiu $v0, $a0, 0x1FFF
5:
    sra $a1, $v0, 13
    mult $a1, $s4
    mflo $v0
    addu $v0, $v1, $v0
    nop
    bltzl $v0, 6f
     addiu $v0, $v0, 0x1FFF
6:
    nop
    mult $a2, $s5
    mflo $v1
    sra $v0, $v0, 13
    nop
    bgez $v1, 7f
     sh $v0, 0x6($s3)
    addiu $v1, $v1, 0x1FFF
7:
    sra $v0, $v1, 13
    sh $v0, 0x8($s3)
    mult $a3, $t0
    mflo $v1
    nop
    nop
    mult $a1, $s1
    mflo $v0
    addu $v0, $v1, $v0
    nop
    bltzl $v0, 8f
     addiu $v0, $v0, 0x1FFF
8:
    nop
    mult $s5, $s4
    mflo $v1
    sra $v0, $v0, 13
    nop
    bgez $v1, 9f
     sh $v0, 0xA($s3)
    addiu $v1, $v1, 0x1FFF
9:
    nop
    mult $s5, $s1
    mflo $a0
    sra $v0, $v1, 13
    sh $v0, 0xC($s3)
    subu $v0, $zero, $s6
    bgez $a0, 10f
     sh $v0, 0xE($s3)
    addiu $a0, $a0, 0x1FFF
10:
    sra $v0, $a0, 13
    sh $v0, 0x10($s3)
    lw $ra, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8006AFDC XformSetPlace
# WHAT IT DOES: Sets the move of a transform. Nothing is known to reach it.
# HOW: Stores the three; the turn is left alone.
# Entry: out, the place. Exit: the move is set.
.section .text.XformSetPlace, "ax", @progbits
.globl XformSetPlace
XformSetPlace:
    sw $a1, 0x14($a0)
    sw $a2, 0x18($a0)
    jr $ra
     sw $a3, 0x1C($a0)

# @routine 8006AFEC TurnScale
# WHAT IT DOES: Makes what a transform turns wider, higher and deeper.
# HOW: Multiplies the columns of the turn; 0x2000 leaves one as it is.
# Entry: the transform, the three factors. Exit: its turn is changed.
.section .text.TurnScale, "ax", @progbits
.globl TurnScale
TurnScale:
    addu $t1, $zero, $zero
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    sll $a3, $a3, 16
    sra $a3, $a3, 16
1:
    lh $v0, 0x0($a0)
    mult $v0, $a1
    mflo $v1
    nop
    nop
    bltzl $v1, 2f
     addiu $v1, $v1, 0x1FFF
2:
    lh $v0, 0x2($a0)
    mult $v0, $a2
    mflo $t0
    sra $v0, $v1, 13
    nop
    bgez $t0, 3f
     sh $v0, 0x0($a0)
    addiu $t0, $t0, 0x1FFF
3:
    lh $v0, 0x4($a0)
    mult $v0, $a3
    mflo $v1
    sra $v0, $t0, 13
    nop
    bgez $v1, 4f
     sh $v0, 0x2($a0)
    addiu $v1, $v1, 0x1FFF
4:
    sra $v0, $v1, 13
    sh $v0, 0x4($a0)
    addiu $t1, $t1, 0x1
    slti $v0, $t1, 0x3
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x6
    jr $ra
     nop

# @routine 8006B084 XformJoin
# WHAT IT DOES: Joins two transforms: first a, then b.
# HOW: The matrix product a times b; then the place of a is turned by b and moved by b.
# Entry: a, b, and out, which must be neither. Exit: out is set.
.section .text.XformJoin, "ax", @progbits
.globl XformJoin
XformJoin:
    addu $t7, $a0, $zero
    addu $t6, $a1, $zero
    addu $t5, $zero, $zero
    addu $t4, $t7, $zero
    addu $t3, $a2, $zero
1:
    addu $t2, $zero, $zero
    addu $t1, $t4, $zero
    addu $t0, $t3, $zero
    addu $a3, $t6, $zero
2:
    lh $a0, 0x0($t1)
    lh $v0, 0x0($a3)
    mult $a0, $v0
    mflo $a0
    lh $a1, 0x2($t1)
    lh $v0, 0x6($a3)
    mult $a1, $v0
    mflo $a1
    lh $v1, 0x4($t1)
    lh $v0, 0xC($a3)
    mult $v1, $v0
    mflo $v1
    addu $a0, $a0, $a1
    addu $v0, $a0, $v1
    bltzl $v0, 3f
     addiu $v0, $v0, 0x1FFF
3:
    sra $v0, $v0, 13
    sh $v0, 0x0($t0)
    addiu $t0, $t0, 0x2
    addiu $t2, $t2, 0x1
    slti $v0, $t2, 0x3
    bne $v0, $zero, 2b
     addiu $a3, $a3, 0x2
    addiu $t4, $t4, 0x6
    addiu $t5, $t5, 0x1
    slti $v0, $t5, 0x3
    bne $v0, $zero, 1b
     addiu $t3, $t3, 0x6
    lw $a0, 0x14($t7)
    lh $v0, 0x0($t6)
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $t1
    nop
    nop
    bltzl $a3, 4f
     addiu $a3, $a3, 0x1FFF
4:
    lw $v1, 0x18($t7)
    lh $a1, 0x6($t6)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $t1, $v0
    bgez $t0, 5f
     addu $a3, $v0, $a0
    addiu $t0, $t0, 0x1FFF
5:
    lw $v1, 0x1C($t7)
    lh $a1, 0xC($t6)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $a1
    sra $v0, $t0, 13
    addu $v0, $a3, $v0
    bgez $a1, 6f
     addu $a0, $v0, $a0
    addiu $a1, $a1, 0x1FFF
6:
    lw $v1, 0x14($t6)
    sra $v0, $a1, 13
    addu $v0, $a0, $v0
    addu $v0, $v0, $v1
    sw $v0, 0x14($a2)
    lw $a0, 0x14($t7)
    lh $v0, 0x2($t6)
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $t1
    nop
    nop
    bltzl $a3, 7f
     addiu $a3, $a3, 0x1FFF
7:
    lw $v1, 0x18($t7)
    lh $a1, 0x8($t6)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $t1, $v0
    bgez $t0, 8f
     addu $a3, $v0, $a0
    addiu $t0, $t0, 0x1FFF
8:
    lw $v1, 0x1C($t7)
    lh $a1, 0xE($t6)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $a1
    sra $v0, $t0, 13
    addu $v0, $a3, $v0
    bgez $a1, 9f
     addu $a0, $v0, $a0
    addiu $a1, $a1, 0x1FFF
9:
    lw $v1, 0x18($t6)
    sra $v0, $a1, 13
    addu $v0, $a0, $v0
    addu $v0, $v0, $v1
    sw $v0, 0x18($a2)
    lw $a0, 0x14($t7)
    lh $v0, 0x4($t6)
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $t1
    nop
    nop
    bltzl $a3, 10f
     addiu $a3, $a3, 0x1FFF
10:
    lw $v1, 0x18($t7)
    lh $a1, 0xA($t6)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $t1, $v0
    bgez $t0, 11f
     addu $a3, $v0, $a0
    addiu $t0, $t0, 0x1FFF
11:
    lw $v1, 0x1C($t7)
    lh $a1, 0x10($t6)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $a1
    sra $v0, $t0, 13
    addu $v0, $a3, $v0
    bgez $a1, 12f
     addu $a0, $v0, $a0
    addiu $a1, $a1, 0x1FFF
12:
    lw $v1, 0x1C($t6)
    sra $v0, $a1, 13
    addu $v0, $a0, $v0
    addu $v0, $v0, $v1
    jr $ra
     sw $v0, 0x1C($a2)

# @routine 8006B35C PointThroughXform
# WHAT IT DOES: Takes a point through a transform.
# HOW: The row times the matrix, then the move.
# Entry: the point, the transform, and out, which must not be the point. Exit: out is set.
.section .text.PointThroughXform, "ax", @progbits
.globl PointThroughXform
PointThroughXform:
    addu $t2, $a0, $zero
    addu $t1, $a1, $zero
    lw $a0, 0x0($t2)
    lh $v0, 0x0($t1)
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $t3
    nop
    nop
    bltzl $a3, 1f
     addiu $a3, $a3, 0x1FFF
1:
    lw $v1, 0x4($t2)
    lh $a1, 0x6($t1)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $t3, $v0
    bgez $t0, 2f
     addu $a3, $v0, $a0
    addiu $t0, $t0, 0x1FFF
2:
    lw $v1, 0x8($t2)
    lh $a1, 0xC($t1)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $a1
    sra $v0, $t0, 13
    addu $v0, $a3, $v0
    bgez $a1, 3f
     addu $a0, $v0, $a0
    addiu $a1, $a1, 0x1FFF
3:
    lw $v1, 0x14($t1)
    sra $v0, $a1, 13
    addu $v0, $a0, $v0
    addu $v0, $v0, $v1
    sw $v0, 0x0($a2)
    lw $a0, 0x0($t2)
    lh $v0, 0x2($t1)
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $t3
    nop
    nop
    bltzl $a3, 4f
     addiu $a3, $a3, 0x1FFF
4:
    lw $v1, 0x4($t2)
    lh $a1, 0x8($t1)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $t3, $v0
    bgez $t0, 5f
     addu $a3, $v0, $a0
    addiu $t0, $t0, 0x1FFF
5:
    lw $v1, 0x8($t2)
    lh $a1, 0xE($t1)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $a1
    sra $v0, $t0, 13
    addu $v0, $a3, $v0
    bgez $a1, 6f
     addu $a0, $v0, $a0
    addiu $a1, $a1, 0x1FFF
6:
    lw $v1, 0x18($t1)
    sra $v0, $a1, 13
    addu $v0, $a0, $v0
    addu $v0, $v0, $v1
    sw $v0, 0x4($a2)
    lw $a0, 0x0($t2)
    lh $v0, 0x4($t1)
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $t3
    nop
    nop
    bltzl $a3, 7f
     addiu $a3, $a3, 0x1FFF
7:
    lw $v1, 0x4($t2)
    lh $a1, 0xA($t1)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $t3, $v0
    bgez $t0, 8f
     addu $a3, $v0, $a0
    addiu $t0, $t0, 0x1FFF
8:
    lw $v1, 0x8($t2)
    lh $a1, 0x10($t1)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $a1
    sra $v0, $t0, 13
    addu $v0, $a3, $v0
    bgez $a1, 9f
     addu $a0, $v0, $a0
    addiu $a1, $a1, 0x1FFF
9:
    lw $v1, 0x1C($t1)
    sra $v0, $a1, 13
    addu $v0, $a0, $v0
    addu $v0, $v0, $v1
    jr $ra
     sw $v0, 0x8($a2)

# @routine 8006B5A8 PointTurn
# WHAT IT DOES: Turns a point.
# HOW: The row times the matrix; the move is not added.
# Entry: the point, the turn, and out, which must not be the point. Exit: out is set.
.section .text.PointTurn, "ax", @progbits
.globl PointTurn
PointTurn:
    addu $t1, $a0, $zero
    addu $t2, $a1, $zero
    lw $a0, 0x0($t1)
    lh $v0, 0x0($t2)
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $t3
    nop
    nop
    bltzl $a3, 1f
     addiu $a3, $a3, 0x1FFF
1:
    lw $v1, 0x4($t1)
    lh $a1, 0x6($t2)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $t3, $v0
    bgez $t0, 2f
     addu $a3, $v0, $a0
    addiu $t0, $t0, 0x1FFF
2:
    lw $v1, 0x8($t1)
    lh $a1, 0xC($t2)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $v1
    sra $v0, $t0, 13
    addu $v0, $a3, $v0
    bgez $v1, 3f
     addu $a0, $v0, $a0
    addiu $v1, $v1, 0x1FFF
3:
    sra $v0, $v1, 13
    addu $v0, $a0, $v0
    sw $v0, 0x0($a2)
    lw $a0, 0x0($t1)
    lh $v0, 0x2($t2)
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $t3
    nop
    nop
    bltzl $a3, 4f
     addiu $a3, $a3, 0x1FFF
4:
    lw $v1, 0x4($t1)
    lh $a1, 0x8($t2)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $t3, $v0
    bgez $t0, 5f
     addu $a3, $v0, $a0
    addiu $t0, $t0, 0x1FFF
5:
    lw $v1, 0x8($t1)
    lh $a1, 0xE($t2)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $v1
    sra $v0, $t0, 13
    addu $v0, $a3, $v0
    bgez $v1, 6f
     addu $a0, $v0, $a0
    addiu $v1, $v1, 0x1FFF
6:
    sra $v0, $v1, 13
    addu $v0, $a0, $v0
    sw $v0, 0x4($a2)
    lw $a0, 0x0($t1)
    lh $v0, 0x4($t2)
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $t3
    nop
    nop
    bltzl $a3, 7f
     addiu $a3, $a3, 0x1FFF
7:
    lw $v1, 0x4($t1)
    lh $a1, 0xA($t2)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $t3, $v0
    bgez $t0, 8f
     addu $a3, $v0, $a0
    addiu $t0, $t0, 0x1FFF
8:
    lw $v1, 0x8($t1)
    lh $a1, 0x10($t2)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $v1
    sra $v0, $t0, 13
    addu $v0, $a3, $v0
    bgez $v1, 9f
     addu $a0, $v0, $a0
    addiu $v1, $v1, 0x1FFF
9:
    sra $v0, $v1, 13
    addu $v0, $a0, $v0
    jr $ra
     sw $v0, 0x8($a2)

# @routine 8006B7DC PointTurnBack
# WHAT IT DOES: Turns a point back.
# HOW: The matrix times the point, which undoes PointTurn.
# Entry: the point, the turn, and out, which must not be the point. Exit: out is set.
.section .text.PointTurnBack, "ax", @progbits
.globl PointTurnBack
PointTurnBack:
    addu $t1, $a0, $zero
    addu $t2, $a1, $zero
    lw $a0, 0x0($t1)
    lh $v0, 0x0($t2)
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $t3
    nop
    nop
    bltzl $a3, 1f
     addiu $a3, $a3, 0x1FFF
1:
    lw $v1, 0x4($t1)
    lh $a1, 0x2($t2)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $t3, $v0
    bgez $t0, 2f
     addu $a3, $v0, $a0
    addiu $t0, $t0, 0x1FFF
2:
    lw $v1, 0x8($t1)
    lh $a1, 0x4($t2)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $v1
    sra $v0, $t0, 13
    addu $v0, $a3, $v0
    bgez $v1, 3f
     addu $a0, $v0, $a0
    addiu $v1, $v1, 0x1FFF
3:
    sra $v0, $v1, 13
    addu $v0, $a0, $v0
    sw $v0, 0x0($a2)
    lw $a0, 0x0($t1)
    lh $v0, 0x6($t2)
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $t3
    nop
    nop
    bltzl $a3, 4f
     addiu $a3, $a3, 0x1FFF
4:
    lw $v1, 0x4($t1)
    lh $a1, 0x8($t2)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $t3, $v0
    bgez $t0, 5f
     addu $a3, $v0, $a0
    addiu $t0, $t0, 0x1FFF
5:
    lw $v1, 0x8($t1)
    lh $a1, 0xA($t2)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $v1
    sra $v0, $t0, 13
    addu $v0, $a3, $v0
    bgez $v1, 6f
     addu $a0, $v0, $a0
    addiu $v1, $v1, 0x1FFF
6:
    sra $v0, $v1, 13
    addu $v0, $a0, $v0
    sw $v0, 0x4($a2)
    lw $a0, 0x0($t1)
    lh $v0, 0xC($t2)
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $t3
    nop
    nop
    bltzl $a3, 7f
     addiu $a3, $a3, 0x1FFF
7:
    lw $v1, 0x4($t1)
    lh $a1, 0xE($t2)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $t3, $v0
    bgez $t0, 8f
     addu $a3, $v0, $a0
    addiu $t0, $t0, 0x1FFF
8:
    lw $v1, 0x8($t1)
    lh $a1, 0x10($t2)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $v1
    sra $v0, $t0, 13
    addu $v0, $a3, $v0
    bgez $v1, 9f
     addu $a0, $v0, $a0
    addiu $v1, $v1, 0x1FFF
9:
    sra $v0, $v1, 13
    addu $v0, $a0, $v0
    jr $ra
     sw $v0, 0x8($a2)

# @routine 8006BA10 PointSeenFrom
# WHAT IT DOES: Tells where a point lies as a transform sees it.
# HOW: Takes the move off and turns back, which undoes PointThroughXform.
# Entry: the point, the transform, out. Exit: out is set.
.section .text.PointSeenFrom, "ax", @progbits
.globl PointSeenFrom
PointSeenFrom:
    addu $t1, $a1, $zero
    lw $a1, 0x0($a0)
    lw $v0, 0x14($t1)
    addiu $sp, $sp, -0x10
    subu $a1, $a1, $v0
    sw $a1, 0x0($sp)
    lw $v1, 0x4($a0)
    lw $v0, 0x18($t1)
    subu $t0, $v1, $v0
    sw $t0, 0x4($sp)
    lw $v1, 0x8($a0)
    lw $v0, 0x1C($t1)
    subu $t2, $v1, $v0
    sw $t2, 0x8($sp)
    lh $v0, 0x0($t1)
    andi $v1, $a1, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a1, $a1, 16
    sll $v0, $v0, 3
    mult $a1, $v0
    mflo $a1
    nop
    nop
    bltzl $a3, 1f
     addiu $a3, $a3, 0x1FFF
1:
    lh $a0, 0x2($t1)
    sra $v1, $t0, 16
    sll $v0, $a0, 3
    mult $v1, $v0
    mflo $v1
    andi $v0, $t0, 0xFFFF
    nop
    mult $v0, $a0
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $a1, $v0
    bgez $t0, 2f
     addu $a1, $v0, $v1
    addiu $t0, $t0, 0x1FFF
2:
    lh $a0, 0x4($t1)
    sra $v1, $t2, 16
    sll $v0, $a0, 3
    mult $v1, $v0
    mflo $v1
    andi $v0, $t2, 0xFFFF
    nop
    mult $v0, $a0
    mflo $a0
    sra $v0, $t0, 13
    addu $v0, $a1, $v0
    bgez $a0, 3f
     addu $v1, $v0, $v1
    addiu $a0, $a0, 0x1FFF
3:
    sra $v0, $a0, 13
    addu $v0, $v1, $v0
    sw $v0, 0x0($a2)
    lw $a0, 0x0($sp)
    lh $v0, 0x6($t1)
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $t2
    nop
    nop
    bltzl $a3, 4f
     addiu $a3, $a3, 0x1FFF
4:
    lw $v1, 0x4($sp)
    lh $a1, 0x8($t1)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $t2, $v0
    bgez $t0, 5f
     addu $a3, $v0, $a0
    addiu $t0, $t0, 0x1FFF
5:
    lw $v1, 0x8($sp)
    lh $a1, 0xA($t1)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $v1
    sra $v0, $t0, 13
    addu $v0, $a3, $v0
    bgez $v1, 6f
     addu $a0, $v0, $a0
    addiu $v1, $v1, 0x1FFF
6:
    sra $v0, $v1, 13
    addu $v0, $a0, $v0
    sw $v0, 0x4($a2)
    lw $a0, 0x0($sp)
    lh $v0, 0xC($t1)
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a3
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $t2
    nop
    nop
    bltzl $a3, 7f
     addiu $a3, $a3, 0x1FFF
7:
    lw $v1, 0x4($sp)
    lh $a1, 0xE($t1)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $t0
    sra $v0, $a3, 13
    addu $v0, $t2, $v0
    bgez $t0, 8f
     addu $a3, $v0, $a0
    addiu $t0, $t0, 0x1FFF
8:
    lw $v1, 0x8($sp)
    lh $a1, 0x10($t1)
    sra $a0, $v1, 16
    sll $v0, $a1, 3
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a1
    mflo $v1
    sra $v0, $t0, 13
    addu $v0, $a3, $v0
    bgez $v1, 9f
     addu $a0, $v0, $a0
    addiu $v1, $v1, 0x1FFF
9:
    sra $v0, $v1, 13
    addu $v0, $a0, $v0
    sw $v0, 0x8($a2)
    jr $ra
     addiu $sp, $sp, 0x10

# @routine 8006BC6C PointTurnY
# WHAT IT DOES: Turns a point about the y axis.
# HOW: As a turn from TurnY would, without making one; the height stays.
# Entry: the point, the angle, and out, which must not be the point. Exit: out is set.
.section .text.PointTurnY, "ax", @progbits
.globl PointTurnY
PointTurnY:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    sll $s0, $a1, 16
    sra $s0, $s0, 16
    addu $a0, $s0, $zero
    sw $s2, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal Cosine
     addu $s2, $a2, $zero
    addu $a0, $s0, $zero
    jal Sine
     addu $s0, $v0, $zero
    lw $a0, 0x0($s1)
    sll $s0, $s0, 16
    sra $s0, $s0, 16
    andi $v1, $a0, 0xFFFF
    mult $v1, $s0
    mflo $a1
    sll $t0, $s0, 3
    sra $a0, $a0, 16
    mult $a0, $t0
    mflo $a3
    nop
    nop
    bltzl $a1, 1f
     addiu $a1, $a1, 0x1FFF
1:
    lw $v1, 0x8($s1)
    sll $v0, $v0, 16
    sra $a2, $v0, 16
    sll $v0, $a2, 3
    sra $a0, $v1, 16
    mult $a0, $v0
    mflo $a0
    andi $v1, $v1, 0xFFFF
    nop
    mult $v1, $a2
    mflo $v1
    sra $v0, $a1, 13
    addu $v0, $a3, $v0
    bgez $v1, 2f
     addu $a0, $v0, $a0
    addiu $v1, $v1, 0x1FFF
2:
    sra $v0, $v1, 13
    addu $v0, $a0, $v0
    sw $v0, 0x0($s2)
    lw $v0, 0x4($s1)
    sw $v0, 0x4($s2)
    lw $a0, 0x0($s1)
    subu $v0, $zero, $a2
    andi $v1, $a0, 0xFFFF
    mult $v1, $v0
    mflo $a1
    sra $a0, $a0, 16
    sll $v0, $v0, 3
    mult $a0, $v0
    mflo $a0
    nop
    nop
    bltzl $a1, 3f
     addiu $a1, $a1, 0x1FFF
3:
    lw $v0, 0x8($s1)
    sra $v1, $v0, 16
    mult $v1, $t0
    mflo $v1
    andi $v0, $v0, 0xFFFF
    nop
    mult $v0, $s0
    mflo $s0
    sra $v0, $a1, 13
    addu $v0, $a0, $v0
    bgez $s0, 4f
     addu $v1, $v0, $v1
    addiu $s0, $s0, 0x1FFF
4:
    sra $v0, $s0, 13
    addu $v0, $v1, $v0
    sw $v0, 0x8($s2)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006BDBC TurnJoin
# WHAT IT DOES: Joins two turns: first a, then b.
# HOW: The matrix product a times b.
# Entry: a, b, and out, which must be neither. Exit: the turn of out is set.
.section .text.TurnJoin, "ax", @progbits
.globl TurnJoin
TurnJoin:
    addu $t4, $a1, $zero
    addu $t3, $zero, $zero
    addu $t2, $a0, $zero
1:
    addu $t1, $zero, $zero
    addu $t0, $a2, $zero
    addu $a3, $t4, $zero
2:
    lh $a0, 0x0($t2)
    lh $v0, 0x0($a3)
    mult $a0, $v0
    mflo $a0
    lh $a1, 0x2($t2)
    lh $v0, 0x6($a3)
    mult $a1, $v0
    mflo $a1
    lh $v1, 0x4($t2)
    lh $v0, 0xC($a3)
    mult $v1, $v0
    mflo $v1
    addu $a0, $a0, $a1
    addu $v0, $a0, $v1
    bltzl $v0, 3f
     addiu $v0, $v0, 0x1FFF
3:
    sra $v0, $v0, 13
    sh $v0, 0x0($t0)
    addiu $t0, $t0, 0x2
    addiu $t1, $t1, 0x1
    slti $v0, $t1, 0x3
    bne $v0, $zero, 2b
     addiu $a3, $a3, 0x2
    addiu $t2, $t2, 0x6
    addiu $t3, $t3, 0x1
    slti $v0, $t3, 0x3
    bne $v0, $zero, 1b
     addiu $a2, $a2, 0x6
    jr $ra
     nop

# @routine 8006BE4C TurnJoinBack
# WHAT IT DOES: Joins two turns: first a, then b backwards. Nothing is known to reach it.
# HOW: The matrix product of a and b with rows and columns changed over.
# Entry: a, b, and out, which must be neither. Exit: the turn of out is set.
.section .text.TurnJoinBack, "ax", @progbits
.globl TurnJoinBack
TurnJoinBack:
    addu $t4, $a1, $zero
    addu $t3, $zero, $zero
    addu $t2, $a0, $zero
1:
    addu $t1, $zero, $zero
    addu $t0, $a2, $zero
    addu $a3, $t4, $zero
2:
    lh $a0, 0x0($t2)
    lh $v0, 0x0($a3)
    mult $a0, $v0
    mflo $a0
    lh $a1, 0x2($t2)
    lh $v0, 0x2($a3)
    mult $a1, $v0
    mflo $a1
    lh $v1, 0x4($t2)
    lh $v0, 0x4($a3)
    mult $v1, $v0
    mflo $v1
    addu $a0, $a0, $a1
    addu $v0, $a0, $v1
    bltzl $v0, 3f
     addiu $v0, $v0, 0x1FFF
3:
    sra $v0, $v0, 13
    sh $v0, 0x0($t0)
    addiu $t0, $t0, 0x2
    addiu $t1, $t1, 0x1
    slti $v0, $t1, 0x3
    bne $v0, $zero, 2b
     addiu $a3, $a3, 0x6
    addiu $t2, $t2, 0x6
    addiu $t3, $t3, 0x1
    slti $v0, $t3, 0x3
    bne $v0, $zero, 1b
     addiu $a2, $a2, 0x6
    jr $ra
     nop

# @routine 8006BEDC XformOrbit
# WHAT IT DOES: Places a camera so that it looks at a point from a distance.
# HOW: Joins three transforms: back by the distance, the pitch, and the heading with the point.
# Entry: out, the point, the distance, the pitch, the heading. Exit: out is set.
.section .text.XformOrbit, "ax", @progbits
.globl XformOrbit
XformOrbit:
    addiu $sp, $sp, -0x90
    sw $s2, 0x78($sp)
    addu $s2, $a1, $zero
    lhu $a1, 0xAA($sp)
    sw $s5, 0x84($sp)
    lw $s5, 0xA0($sp)
    sw $s0, 0x70($sp)
    lw $s0, 0xA4($sp)
    sw $s6, 0x88($sp)
    addu $s6, $a0, $zero
    sw $s3, 0x7C($sp)
    addu $s3, $a2, $zero
    sw $s4, 0x80($sp)
    addu $s4, $a3, $zero
    addiu $a0, $sp, 0x10
    sw $ra, 0x8C($sp)
    jal TurnY
     sw $s1, 0x74($sp)
    addiu $s1, $sp, 0x30
    addu $a0, $s1, $zero
    sll $s0, $s0, 16
    sra $a1, $s0, 16
    sw $s2, 0x24($sp)
    sw $s3, 0x28($sp)
    jal TurnX
     sw $s4, 0x2C($sp)
    addu $a0, $s1, $zero
    addiu $a1, $sp, 0x10
    addiu $s0, $sp, 0x50
    addu $a2, $s0, $zero
    sw $zero, 0x4C($sp)
    sw $zero, 0x48($sp)
    jal XformJoin
     sw $zero, 0x44($sp)
    lui $v0, %hi(ground_pull_x)
    addiu $v0, $v0, %lo(ground_pull_x)
    addiu $a0, $v0, -0x14
    addu $a1, $s0, $zero
    sw $zero, 0x0($v0)
    lui $at, %hi(ground_pull_y)
    sw $zero, %lo(ground_pull_y)($at)
    lui $at, %hi(ground_pull_z)
    sw $s5, %lo(ground_pull_z)($at)
    jal XformJoin
     addu $a2, $s6, $zero
    lw $ra, 0x8C($sp)
    lw $s6, 0x88($sp)
    lw $s5, 0x84($sp)
    lw $s4, 0x80($sp)
    lw $s3, 0x7C($sp)
    lw $s2, 0x78($sp)
    lw $s1, 0x74($sp)
    lw $s0, 0x70($sp)
    jr $ra
     addiu $sp, $sp, 0x90
