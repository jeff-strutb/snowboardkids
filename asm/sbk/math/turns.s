# Turns in space: sine and cosine, 3 by 3 matrices of 4.12 fixed point made
# from angles, their products, and points turned by them. A full turn is
# 0x1000. Points are rows: a point times a matrix gives the turned point.

.set noreorder
.set noat
.set nomacro

# @routine 80097A80 XformClear
# WHAT IT DOES: Clears a transform.
# HOW: Copies the one that does nothing.
# Entry: out. Exit: it is set.
.section .text.XformClear, "ax", @progbits
.globl XformClear
XformClear:
    lui $t6, %hi(xform_identity)
    addiu $t6, $t6, %lo(xform_identity)
    lw $at, 0x0($t6)
    nop
    sw $at, 0x0($a0)
    lw $t9, 0x4($t6)
    nop
    sw $t9, 0x4($a0)
    lw $at, 0x8($t6)
    nop
    sw $at, 0x8($a0)
    lw $t9, 0xC($t6)
    nop
    sw $t9, 0xC($a0)
    lw $at, 0x10($t6)
    nop
    sw $at, 0x10($a0)
    lw $t9, 0x14($t6)
    nop
    sw $t9, 0x14($a0)
    lw $at, 0x18($t6)
    nop
    sw $at, 0x18($a0)
    lw $t9, 0x1C($t6)
    jr $ra
     sw $t9, 0x1C($a0)

# @routine 80097AE8 Sine
# WHAT IT DOES: The sine of an angle.
# HOW: From the table, three bits fewer; the two peaks are given by hand,
#   as the table cannot hold 1.0.
# Entry: an angle, any number of turns. Exit: -0x1000 to 0x1000.
.section .text.Sine, "ax", @progbits
.globl Sine
Sine:
    move $t7, $a0
    andi $t8, $t7, 0xFFF
    sw $a0, 0x0($sp)
    sll $t9, $t8, 16
    sra $a0, $t9, 16
    li $at, 0x400
    bne $a0, $at, 1f
     li $at, 0xC00
    jr $ra
     li $v0, 0x1000
    li $at, 0xC00
1:
    bne $a0, $at, 2f
     sll $t1, $a0, 1
    jr $ra
     li $v0, -0x1000
2:
    lui $v1, %hi(sine_table)
    addu $v1, $v1, $t1
    lh $v1, %lo(sine_table)($v1)
    nop
    sra $t2, $v1, 3
    sll $t3, $t2, 16
    sra $v0, $t3, 16
    jr $ra
     nop

# @routine 80097B48 Cosine
# WHAT IT DOES: The cosine of an angle.
# HOW: The sine a quarter turn further on.
# Entry: an angle, any number of turns. Exit: -0x1000 to 0x1000.
.section .text.Cosine, "ax", @progbits
.globl Cosine
Cosine:
    sw $a0, 0x0($sp)
    move $t7, $a0
    addiu $a0, $t7, 0x400
    andi $t8, $a0, 0xFFF
    sll $t9, $t8, 16
    sra $a0, $t9, 16
    li $at, 0x400
    bne $a0, $at, 1f
     li $at, 0xC00
    jr $ra
     li $v0, 0x1000
    li $at, 0xC00
1:
    bne $a0, $at, 2f
     sll $t1, $a0, 1
    jr $ra
     li $v0, -0x1000
2:
    lui $v1, %hi(sine_table)
    addu $v1, $v1, $t1
    lh $v1, %lo(sine_table)($v1)
    nop
    sra $t2, $v1, 3
    sll $t3, $t2, 16
    sra $v0, $t3, 16
    jr $ra
     nop

# @routine 80097BAC TurnX
# WHAT IT DOES: Makes a turn about the x axis.
# HOW: Sets the nine places; the move is left alone.
# Entry: out, the angle. Exit: the turn is set.
.section .text.TurnX, "ax", @progbits
.globl TurnX
TurnX:
    addiu $sp, $sp, -0x20
    sw $a1, 0x24($sp)
    move $a2, $a0
    sw $ra, 0x14($sp)
    lh $a0, 0x26($sp)
    jal Sine
     sw $a2, 0x20($sp)
    lh $a0, 0x26($sp)
    jal Cosine
     sw $v0, 0x1C($sp)
    lw $v1, 0x1C($sp)
    lw $a2, 0x20($sp)
    li $t6, 0x1000
    subu $t7, $zero, $v1
    sh $t6, 0x0($a2)
    sh $zero, 0x2($a2)
    sh $zero, 0x4($a2)
    sh $zero, 0x6($a2)
    sh $v0, 0x8($a2)
    sh $v1, 0xA($a2)
    sh $zero, 0xC($a2)
    sh $t7, 0xE($a2)
    sh $v0, 0x10($a2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80097C18 TurnY
# WHAT IT DOES: Makes a turn about the y axis, a heading.
# HOW: Sets the nine places; the move is left alone.
# Entry: out, the angle. Exit: the turn is set.
.section .text.TurnY, "ax", @progbits
.globl TurnY
TurnY:
    addiu $sp, $sp, -0x20
    sw $a1, 0x24($sp)
    move $a2, $a0
    sw $ra, 0x14($sp)
    lh $a0, 0x26($sp)
    jal Sine
     sw $a2, 0x20($sp)
    lh $a0, 0x26($sp)
    jal Cosine
     sw $v0, 0x1C($sp)
    lw $v1, 0x1C($sp)
    lw $a2, 0x20($sp)
    li $t7, 0x1000
    subu $t6, $zero, $v1
    sh $v0, 0x0($a2)
    sh $zero, 0x2($a2)
    sh $t6, 0x4($a2)
    sh $zero, 0x6($a2)
    sh $t7, 0x8($a2)
    sh $zero, 0xA($a2)
    sh $v1, 0xC($a2)
    sh $zero, 0xE($a2)
    sh $v0, 0x10($a2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80097C84 TurnZ
# WHAT IT DOES: Makes a turn about the z axis.
# HOW: Sets the nine places; the move is left alone.
# Entry: out, the angle. Exit: the turn is set.
.section .text.TurnZ, "ax", @progbits
.globl TurnZ
TurnZ:
    addiu $sp, $sp, -0x20
    sw $a1, 0x24($sp)
    move $a2, $a0
    sw $ra, 0x14($sp)
    lh $a0, 0x26($sp)
    jal Sine
     sw $a2, 0x20($sp)
    lh $a0, 0x26($sp)
    jal Cosine
     sw $v0, 0x1C($sp)
    lw $v1, 0x1C($sp)
    lw $a2, 0x20($sp)
    li $t7, 0x1000
    subu $t6, $zero, $v1
    sh $v0, 0x0($a2)
    sh $v1, 0x2($a2)
    sh $zero, 0x4($a2)
    sh $t6, 0x6($a2)
    sh $v0, 0x8($a2)
    sh $zero, 0xA($a2)
    sh $zero, 0xC($a2)
    sh $zero, 0xE($a2)
    sh $t7, 0x10($a2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80097CF0 TurnJoin
# WHAT IT DOES: Joins two turns: first a, then b.
# HOW: The matrix product a times b, each term cut to 4.12 by itself.
# Entry: a, b, and out, which must be neither. Exit: the turn of out is set.
.section .text.TurnJoin, "ax", @progbits
.globl TurnJoin
TurnJoin:
    move $v1, $a2
    move $a3, $zero
    move $t0, $a0
    li $t2, 0x12
    li $t1, 0x3
1:
    move $v0, $zero
    move $a0, $v1
    move $a2, $a1
2:
    lh $t6, 0xC($a2)
    lh $t7, 0x4($t0)
    lh $t3, 0x0($t0)
    multu $t6, $t7
    lh $t4, 0x0($a2)
    addiu $v0, $v0, 0x1
    addiu $a0, $a0, 0x2
    addiu $a2, $a2, 0x2
    mflo $t8
    bgez $t8, 3f
     sra $t9, $t8, 12
    addiu $at, $t8, 0xFFF
    sra $t9, $at, 12
3:
    multu $t3, $t4
    lh $t3, 0x4($a2)
    lh $t8, 0x2($t0)
    mflo $t5
    bgez $t5, 4f
     sra $t6, $t5, 12
    addiu $at, $t5, 0xFFF
    sra $t6, $at, 12
4:
    multu $t8, $t3
    addu $t7, $t9, $t6
    mflo $t4
    bgez $t4, 5f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
5:
    addu $t9, $t7, $t5
    bne $v0, $t1, 2b
     sh $t9, -0x2($a0)
    addiu $a3, $a3, 0x6
    addiu $v1, $v1, 0x6
    bne $a3, $t2, 1b
     addiu $t0, $t0, 0x6
    jr $ra
     nop

# @routine 80097DA4 TurnXYZ
# WHAT IT DOES: Makes a turn about x, then y, then z in one go.
# HOW: The product of the three written out.
# Entry: out, the three angles. Exit: the turn is set.
.section .text.TurnXYZ, "ax", @progbits
.globl TurnXYZ
TurnXYZ:
    addiu $sp, $sp, -0x40
    sw $s2, 0x20($sp)
    sll $s2, $a1, 16
    sw $s0, 0x18($sp)
    move $s0, $a0
    sra $t6, $s2, 16
    sll $a0, $t6, 16
    sw $ra, 0x24($sp)
    sra $t7, $a0, 16
    move $s2, $t6
    sw $s1, 0x1C($sp)
    sw $a1, 0x44($sp)
    sw $a2, 0x48($sp)
    sw $a3, 0x4C($sp)
    jal Sine
     move $a0, $t7
    sll $a0, $s2, 16
    sra $t8, $a0, 16
    move $s1, $v0
    jal Cosine
     move $a0, $t8
    lh $a0, 0x4A($sp)
    jal Sine
     move $s2, $v0
    lh $a0, 0x4A($sp)
    jal Cosine
     sw $v0, 0x34($sp)
    lh $a0, 0x4E($sp)
    jal Sine
     sw $v0, 0x30($sp)
    lh $a0, 0x4E($sp)
    jal Cosine
     sw $v0, 0x2C($sp)
    lw $a1, 0x30($sp)
    lw $v1, 0x2C($sp)
    multu $a1, $v0
    lw $a2, 0x34($sp)
    subu $t7, $zero, $v1
    subu $t3, $zero, $a2
    sh $t3, 0x4($s0)
    mflo $t9
    bgez $t9, 1f
     sra $t0, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t0, $at, 12
1:
    multu $a1, $v1
    sh $t0, 0x0($s0)
    mflo $t1
    bgez $t1, 2f
     sra $t2, $t1, 12
    addiu $at, $t1, 0xFFF
    sra $t2, $at, 12
2:
    multu $s1, $a2
    sh $t2, 0x2($s0)
    mflo $a0
    bgez $a0, 3f
     sra $t4, $a0, 12
    addiu $at, $a0, 0xFFF
    sra $t4, $at, 12
3:
    multu $t4, $v0
    move $a0, $t4
    mflo $t5
    bgez $t5, 4f
     sra $t6, $t5, 12
    addiu $at, $t5, 0xFFF
    sra $t6, $at, 12
4:
    multu $s2, $t7
    mflo $t8
    bgez $t8, 5f
     sra $t9, $t8, 12
    addiu $at, $t8, 0xFFF
    sra $t9, $at, 12
5:
    multu $a0, $v1
    addu $t0, $t6, $t9
    sh $t0, 0x6($s0)
    mflo $t1
    bgez $t1, 6f
     sra $t2, $t1, 12
    addiu $at, $t1, 0xFFF
    sra $t2, $at, 12
6:
    multu $s2, $v0
    mflo $t3
    bgez $t3, 7f
     sra $t4, $t3, 12
    addiu $at, $t3, 0xFFF
    sra $t4, $at, 12
7:
    multu $s1, $a1
    addu $t5, $t2, $t4
    sh $t5, 0x8($s0)
    mflo $t7
    bgez $t7, 8f
     sra $t8, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t8, $at, 12
8:
    multu $s2, $a2
    subu $t7, $zero, $s1
    sh $t8, 0xA($s0)
    mflo $a0
    bgez $a0, 9f
     sra $t6, $a0, 12
    addiu $at, $a0, 0xFFF
    sra $t6, $at, 12
9:
    multu $t6, $v0
    move $a0, $t6
    mflo $t9
    bgez $t9, 10f
     sra $t0, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t0, $at, 12
10:
    multu $s1, $v1
    mflo $t1
    bgez $t1, 11f
     sra $t3, $t1, 12
    addiu $at, $t1, 0xFFF
    sra $t3, $at, 12
11:
    multu $a0, $v1
    addu $t2, $t0, $t3
    sh $t2, 0xC($s0)
    mflo $t4
    bgez $t4, 12f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
12:
    multu $t7, $v0
    mflo $t8
    bgez $t8, 13f
     sra $t6, $t8, 12
    addiu $at, $t8, 0xFFF
    sra $t6, $at, 12
13:
    multu $s2, $a1
    addu $t9, $t5, $t6
    sh $t9, 0xE($s0)
    mflo $t1
    bgez $t1, 14f
     sra $t0, $t1, 12
    addiu $at, $t1, 0xFFF
    sra $t0, $at, 12
14:
    sh $t0, 0x10($s0)
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80097FE4 TurnXY
# WHAT IT DOES: Makes a turn about x, then y: a slope and a heading.
# HOW: The product of the two written out.
# Entry: out, the two angles. Exit: the turn is set.
.section .text.TurnXY, "ax", @progbits
.globl TurnXY
TurnXY:
    addiu $sp, $sp, -0x30
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $a1, 0x34($sp)
    sw $ra, 0x1C($sp)
    lh $a0, 0x36($sp)
    jal Sine
     sw $a2, 0x38($sp)
    lh $a0, 0x36($sp)
    jal Cosine
     sw $v0, 0x2C($sp)
    lh $a0, 0x3A($sp)
    jal Sine
     sw $v0, 0x28($sp)
    lh $a0, 0x3A($sp)
    jal Cosine
     sw $v0, 0x24($sp)
    lw $a0, 0x2C($sp)
    lw $a1, 0x24($sp)
    lw $v1, 0x28($sp)
    multu $a0, $a1
    subu $t3, $zero, $a0
    subu $t6, $zero, $a1
    sh $v0, 0x0($s0)
    sh $zero, 0x2($s0)
    sh $t6, 0x4($s0)
    sh $t3, 0xE($s0)
    sh $v1, 0x8($s0)
    mflo $t7
    bgez $t7, 1f
     sra $t8, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t8, $at, 12
1:
    multu $a0, $v0
    sh $t8, 0x6($s0)
    mflo $t9
    bgez $t9, 2f
     sra $t0, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t0, $at, 12
2:
    multu $v1, $a1
    sh $t0, 0xA($s0)
    mflo $t1
    bgez $t1, 3f
     sra $t2, $t1, 12
    addiu $at, $t1, 0xFFF
    sra $t2, $at, 12
3:
    multu $v1, $v0
    sh $t2, 0xC($s0)
    mflo $t4
    bgez $t4, 4f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
4:
    sh $t5, 0x10($s0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800980D0 TurnZX
# WHAT IT DOES: Makes a turn about z, then x.
# HOW: Two single turns joined.
# Entry: out, the angles about x and z. Exit: the turn is set.
.section .text.TurnZX, "ax", @progbits
.globl TurnZX
TurnZX:
    addiu $sp, $sp, -0x58
    sw $a1, 0x5C($sp)
    sll $a1, $a2, 16
    sw $ra, 0x14($sp)
    sw $a0, 0x58($sp)
    sra $t8, $a1, 16
    sw $a2, 0x60($sp)
    move $a1, $t8
    jal TurnZ
     addiu $a0, $sp, 0x38
    lh $a1, 0x5E($sp)
    jal TurnX
     addiu $a0, $sp, 0x18
    lw $a2, 0x58($sp)
    addiu $a0, $sp, 0x38
    jal TurnJoin
     addiu $a1, $sp, 0x18
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x58
    jr $ra
     nop

# @routine 80098124 TurnXZ
# WHAT IT DOES: Makes a turn about x, then z.
# HOW: Two single turns joined.
# Entry: out, the angles about x and z. Exit: the turn is set.
.section .text.TurnXZ, "ax", @progbits
.globl TurnXZ
TurnXZ:
    addiu $sp, $sp, -0x58
    sw $ra, 0x14($sp)
    sw $a0, 0x58($sp)
    sw $a1, 0x5C($sp)
    sll $t6, $a1, 16
    sra $a1, $t6, 16
    sw $a2, 0x60($sp)
    jal TurnX
     addiu $a0, $sp, 0x38
    lh $a1, 0x62($sp)
    jal TurnZ
     addiu $a0, $sp, 0x18
    lw $a2, 0x58($sp)
    addiu $a0, $sp, 0x38
    jal TurnJoin
     addiu $a1, $sp, 0x18
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x58
    jr $ra
     nop

# @routine 80098174 TurnZY
# WHAT IT DOES: Makes a turn about z, then y.
# HOW: Two single turns joined.
# Entry: out, the angles about y and z. Exit: the turn is set.
.section .text.TurnZY, "ax", @progbits
.globl TurnZY
TurnZY:
    addiu $sp, $sp, -0x58
    sw $a1, 0x5C($sp)
    sll $a1, $a2, 16
    sw $ra, 0x14($sp)
    sw $a0, 0x58($sp)
    sra $t8, $a1, 16
    sw $a2, 0x60($sp)
    move $a1, $t8
    jal TurnZ
     addiu $a0, $sp, 0x38
    lh $a1, 0x5E($sp)
    jal TurnY
     addiu $a0, $sp, 0x18
    lw $a2, 0x58($sp)
    addiu $a0, $sp, 0x38
    jal TurnJoin
     addiu $a1, $sp, 0x18
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x58
    jr $ra
     nop

# @routine 800981C8 TurnZXY
# WHAT IT DOES: Makes a turn about z, then x, then y in one go: what a body
#   with a heading, a slope and a roll needs.
# HOW: The product of the three written out.
# Entry: out, the three angles. Exit: the turn is set.
.section .text.TurnZXY, "ax", @progbits
.globl TurnZXY
TurnZXY:
    addiu $sp, $sp, -0x38
    sw $s1, 0x18($sp)
    sll $s1, $a1, 16
    sw $s0, 0x14($sp)
    move $s0, $a0
    sra $t6, $s1, 16
    sll $a0, $t6, 16
    sw $ra, 0x1C($sp)
    sra $t7, $a0, 16
    move $s1, $t6
    sw $a1, 0x3C($sp)
    sw $a2, 0x40($sp)
    sw $a3, 0x44($sp)
    jal Sine
     move $a0, $t7
    sll $a0, $s1, 16
    sra $t8, $a0, 16
    sw $v0, 0x34($sp)
    jal Cosine
     move $a0, $t8
    lh $a0, 0x42($sp)
    jal Sine
     move $s1, $v0
    lh $a0, 0x42($sp)
    jal Cosine
     sw $v0, 0x2C($sp)
    lh $a0, 0x46($sp)
    jal Sine
     sw $v0, 0x28($sp)
    lh $a0, 0x46($sp)
    jal Cosine
     sw $v0, 0x24($sp)
    lw $a2, 0x24($sp)
    lw $t2, 0x34($sp)
    lw $v1, 0x28($sp)
    multu $a2, $t2
    lw $a1, 0x2C($sp)
    subu $t0, $zero, $a2
    subu $a3, $zero, $a1
    mflo $a0
    bgez $a0, 1f
     sra $t9, $a0, 12
    addiu $at, $a0, 0xFFF
    sra $t9, $at, 12
1:
    multu $v0, $v1
    move $a0, $t9
    mflo $t3
    nop
    nop
    multu $t9, $a1
    mflo $t4
    addu $t5, $t3, $t4
    bgez $t5, 2f
     sra $t6, $t5, 12
    addiu $at, $t5, 0xFFF
    sra $t6, $at, 12
2:
    multu $a2, $s1
    sh $t6, 0x0($s0)
    mflo $t7
    bgez $t7, 3f
     sra $t8, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t8, $at, 12
3:
    multu $a3, $v0
    sh $t8, 0x2($s0)
    mflo $t9
    nop
    nop
    multu $a0, $v1
    mflo $t3
    addu $t4, $t9, $t3
    bgez $t4, 4f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
4:
    multu $v0, $t2
    sh $t5, 0x4($s0)
    mflo $t1
    bgez $t1, 5f
     sra $t6, $t1, 12
    addiu $at, $t1, 0xFFF
    sra $t6, $at, 12
5:
    multu $t0, $v1
    move $t1, $t6
    mflo $t7
    nop
    nop
    multu $t6, $a1
    mflo $t8
    addu $t9, $t7, $t8
    bgez $t9, 6f
     sra $t3, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t3, $at, 12
6:
    multu $v0, $s1
    sh $t3, 0x6($s0)
    mflo $t4
    bgez $t4, 7f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
7:
    multu $t0, $a3
    sh $t5, 0x8($s0)
    subu $t5, $zero, $t2
    sh $t5, 0xE($s0)
    mflo $t6
    nop
    nop
    multu $t1, $v1
    mflo $t7
    addu $t8, $t6, $t7
    bgez $t8, 8f
     sra $t9, $t8, 12
    addiu $at, $t8, 0xFFF
    sra $t9, $at, 12
8:
    multu $s1, $a1
    sh $t9, 0xA($s0)
    mflo $t3
    bgez $t3, 9f
     sra $t4, $t3, 12
    addiu $at, $t3, 0xFFF
    sra $t4, $at, 12
9:
    multu $s1, $v1
    sh $t4, 0xC($s0)
    mflo $t6
    bgez $t6, 10f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
10:
    sh $t7, 0x10($s0)
    lw $ra, 0x1C($sp)
    lw $s1, 0x18($sp)
    lw $s0, 0x14($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 800983E4 TurnYZX
# WHAT IT DOES: Makes a turn about y, then z, then x.
# HOW: Three single turns joined, the second place used twice.
# Entry: out, the three angles. Exit: the turn is set.
.section .text.TurnYZX, "ax", @progbits
.globl TurnYZX
TurnYZX:
    addiu $sp, $sp, -0x78
    sw $a1, 0x7C($sp)
    sll $a1, $a2, 16
    sw $ra, 0x14($sp)
    sw $a0, 0x78($sp)
    sra $t8, $a1, 16
    sw $a2, 0x80($sp)
    sw $a3, 0x84($sp)
    move $a1, $t8
    jal TurnY
     addiu $a0, $sp, 0x58
    lh $a1, 0x86($sp)
    jal TurnZ
     addiu $a0, $sp, 0x38
    addiu $a0, $sp, 0x58
    addiu $a1, $sp, 0x38
    jal TurnJoin
     addiu $a2, $sp, 0x18
    lh $a1, 0x7E($sp)
    jal TurnX
     addiu $a0, $sp, 0x38
    lw $a2, 0x78($sp)
    addiu $a0, $sp, 0x18
    jal TurnJoin
     addiu $a1, $sp, 0x38
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x78
    jr $ra
     nop

# @routine 80098458 TurnZYX
# WHAT IT DOES: Makes a turn about z, then y, then x.
# HOW: Three single turns joined, the second place used twice.
# Entry: out, the three angles. Exit: the turn is set.
.section .text.TurnZYX, "ax", @progbits
.globl TurnZYX
TurnZYX:
    addiu $sp, $sp, -0x78
    sw $a1, 0x7C($sp)
    sll $a1, $a2, 16
    sw $ra, 0x14($sp)
    sw $a0, 0x78($sp)
    sra $t8, $a1, 16
    sw $a2, 0x80($sp)
    sw $a3, 0x84($sp)
    move $a1, $t8
    jal TurnY
     addiu $a0, $sp, 0x58
    lh $a1, 0x86($sp)
    jal TurnZ
     addiu $a0, $sp, 0x38
    addiu $a0, $sp, 0x38
    addiu $a1, $sp, 0x58
    jal TurnJoin
     addiu $a2, $sp, 0x18
    lh $a1, 0x7E($sp)
    jal TurnX
     addiu $a0, $sp, 0x38
    lw $a2, 0x78($sp)
    addiu $a0, $sp, 0x18
    jal TurnJoin
     addiu $a1, $sp, 0x38
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x78
    jr $ra
     nop

# @routine 800984CC TurnXZY
# WHAT IT DOES: Makes a turn about x, then z, then y. Nothing is known to
#   reach it.
# HOW: Three single turns joined, the second place used twice.
# Entry: out, the three angles. Exit: the turn is set.
.section .text.TurnXZY, "ax", @progbits
.globl TurnXZY
TurnXZY:
    addiu $sp, $sp, -0x78
    sw $ra, 0x14($sp)
    sw $a0, 0x78($sp)
    sw $a1, 0x7C($sp)
    sll $t6, $a1, 16
    sra $a1, $t6, 16
    sw $a2, 0x80($sp)
    sw $a3, 0x84($sp)
    jal TurnX
     addiu $a0, $sp, 0x58
    lh $a1, 0x86($sp)
    jal TurnZ
     addiu $a0, $sp, 0x38
    addiu $a0, $sp, 0x58
    addiu $a1, $sp, 0x38
    jal TurnJoin
     addiu $a2, $sp, 0x18
    lh $a1, 0x82($sp)
    jal TurnY
     addiu $a0, $sp, 0x38
    lw $a2, 0x78($sp)
    addiu $a0, $sp, 0x18
    jal TurnJoin
     addiu $a1, $sp, 0x38
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x78
    jr $ra
     nop

# @routine 8009853C TurnYX
# WHAT IT DOES: Makes a turn about y, then x: what a camera needs.
# HOW: Two single turns joined.
# Entry: out, the angles about x and y. Exit: the turn is set.
.section .text.TurnYX, "ax", @progbits
.globl TurnYX
TurnYX:
    addiu $sp, $sp, -0x58
    sw $a1, 0x5C($sp)
    sll $a1, $a2, 16
    sw $ra, 0x14($sp)
    sw $a0, 0x58($sp)
    sra $t8, $a1, 16
    sw $a2, 0x60($sp)
    move $a1, $t8
    jal TurnY
     addiu $a0, $sp, 0x38
    lh $a1, 0x5E($sp)
    jal TurnX
     addiu $a0, $sp, 0x18
    lw $a2, 0x58($sp)
    addiu $a0, $sp, 0x38
    jal TurnJoin
     addiu $a1, $sp, 0x18
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x58
    jr $ra
     nop

# @routine 80098590 TurnPoint
# WHAT IT DOES: Turns a point.
# HOW: The row times the matrix in 64 bits; the move is not added.
# Entry: the turn, the point, and out, which must not be the point. Exit:
#   out is set.
.section .text.TurnPoint, "ax", @progbits
.globl TurnPoint
TurnPoint:
    addiu $sp, $sp, -0x40
    sw $s1, 0x18($sp)
    move $s1, $a1
    sw $ra, 0x1C($sp)
    sw $s0, 0x14($sp)
    sw $a2, 0x48($sp)
    lw $a3, 0x4($s1)
    lh $a1, 0x6($a0)
    move $s0, $a0
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x20($sp)
    sw $v1, 0x24($sp)
    lw $a3, 0x0($s1)
    lh $a1, 0x0($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x30($sp)
    sw $v1, 0x34($sp)
    lw $a3, 0x8($s1)
    lh $a1, 0xC($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t3, 0x34($sp)
    lw $t7, 0x24($sp)
    lw $t1, 0x48($sp)
    addu $t5, $v1, $t3
    addu $t9, $t5, $t7
    sw $t9, 0x0($t1)
    lw $a3, 0x4($s1)
    lh $a1, 0x8($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x20($sp)
    sw $v1, 0x24($sp)
    lw $a3, 0x0($s1)
    lh $a1, 0x2($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x30($sp)
    sw $v1, 0x34($sp)
    lw $a3, 0x8($s1)
    lh $a1, 0xE($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t9, 0x34($sp)
    lw $t3, 0x24($sp)
    lw $t7, 0x48($sp)
    addu $t1, $v1, $t9
    addu $t5, $t1, $t3
    sw $t5, 0x4($t7)
    lw $a3, 0x4($s1)
    lh $a1, 0xA($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x20($sp)
    sw $v1, 0x24($sp)
    lw $a3, 0x0($s1)
    lh $a1, 0x4($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x30($sp)
    sw $v1, 0x34($sp)
    lw $a3, 0x8($s1)
    lh $a1, 0x10($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t5, 0x34($sp)
    lw $t9, 0x24($sp)
    lw $t3, 0x48($sp)
    addu $t7, $v1, $t5
    addu $t1, $t7, $t9
    sw $t1, 0x8($t3)
    lw $ra, 0x1C($sp)
    lw $s1, 0x18($sp)
    lw $s0, 0x14($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 800987A0 XformJoin
# WHAT IT DOES: Joins two transforms: first a, then b.
# HOW: The place of a is turned by b and moved by b, then the turns are
#   joined.
# Entry: a, b, and out, which must be neither. Exit: out is set.
.section .text.XformJoin, "ax", @progbits
.globl XformJoin
XformJoin:
    addiu $sp, $sp, -0x48
    sw $s1, 0x1C($sp)
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x6($a1)
    move $s1, $a0
    lw $a3, 0x18($s1)
    move $s0, $a1
    move $s2, $a2
    move $a1, $t6
    sra $a0, $t6, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x28($sp)
    sw $v1, 0x2C($sp)
    lw $a3, 0x14($s1)
    lh $a1, 0x0($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x38($sp)
    sw $v1, 0x3C($sp)
    lw $a3, 0x1C($s1)
    lh $a1, 0xC($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t3, 0x3C($sp)
    lw $t7, 0x2C($sp)
    addu $t5, $v1, $t3
    addu $t9, $t5, $t7
    sw $t9, 0x14($s2)
    lw $a3, 0x18($s1)
    lh $a1, 0x8($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x28($sp)
    sw $v1, 0x2C($sp)
    lw $a3, 0x14($s1)
    lh $a1, 0x2($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x38($sp)
    sw $v1, 0x3C($sp)
    lw $a3, 0x1C($s1)
    lh $a1, 0xE($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t9, 0x3C($sp)
    lw $t3, 0x2C($sp)
    addu $t1, $v1, $t9
    addu $t5, $t1, $t3
    sw $t5, 0x18($s2)
    lw $a3, 0x18($s1)
    lh $a1, 0xA($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x28($sp)
    sw $v1, 0x2C($sp)
    lw $a3, 0x14($s1)
    lh $a1, 0x4($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x38($sp)
    sw $v1, 0x3C($sp)
    lw $a3, 0x1C($s1)
    lh $a1, 0x10($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t5, 0x3C($sp)
    lw $t9, 0x2C($sp)
    addu $t7, $v1, $t5
    addu $t1, $t7, $t9
    sw $t1, 0x1C($s2)
    lw $t2, 0x14($s0)
    lw $t3, 0x14($s2)
    lw $t5, 0x18($s2)
    addu $t4, $t3, $t2
    sw $t4, 0x14($s2)
    lw $t6, 0x18($s0)
    move $a0, $s1
    addu $t7, $t5, $t6
    sw $t7, 0x18($s2)
    lw $t8, 0x1C($s0)
    move $a1, $s0
    addu $t9, $t1, $t8
    sw $t9, 0x1C($s2)
    jal TurnJoin
     move $a2, $s2
    lw $ra, 0x24($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 800989EC XformJoinPlace
# WHAT IT DOES: As XformJoin for the place alone. Nothing is known to
#   reach it.
# HOW: The turn of out is left as it was.
# Entry: a, b, and out, which must not be a. Exit: the place of out is set.
.section .text.XformJoinPlace, "ax", @progbits
.globl XformJoinPlace
XformJoinPlace:
    addiu $sp, $sp, -0x48
    sw $s1, 0x1C($sp)
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x6($a1)
    move $s1, $a0
    lw $a3, 0x18($s1)
    move $s0, $a1
    move $s2, $a2
    move $a1, $t6
    sra $a0, $t6, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x28($sp)
    sw $v1, 0x2C($sp)
    lw $a3, 0x14($s1)
    lh $a1, 0x0($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x38($sp)
    sw $v1, 0x3C($sp)
    lw $a3, 0x1C($s1)
    lh $a1, 0xC($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t3, 0x3C($sp)
    lw $t7, 0x2C($sp)
    addu $t5, $v1, $t3
    addu $t9, $t5, $t7
    sw $t9, 0x14($s2)
    lw $a3, 0x18($s1)
    lh $a1, 0x8($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x28($sp)
    sw $v1, 0x2C($sp)
    lw $a3, 0x14($s1)
    lh $a1, 0x2($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x38($sp)
    sw $v1, 0x3C($sp)
    lw $a3, 0x1C($s1)
    lh $a1, 0xE($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t9, 0x3C($sp)
    lw $t3, 0x2C($sp)
    addu $t1, $v1, $t9
    addu $t5, $t1, $t3
    sw $t5, 0x18($s2)
    lw $a3, 0x18($s1)
    lh $a1, 0xA($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x28($sp)
    sw $v1, 0x2C($sp)
    lw $a3, 0x14($s1)
    lh $a1, 0x4($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v0, 0x38($sp)
    sw $v1, 0x3C($sp)
    lw $a3, 0x1C($s1)
    lh $a1, 0x10($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t5, 0x3C($sp)
    lw $t9, 0x2C($sp)
    addu $t7, $v1, $t5
    addu $t1, $t7, $t9
    sw $t1, 0x1C($s2)
    lw $t2, 0x14($s0)
    lw $t3, 0x14($s2)
    lw $t5, 0x18($s2)
    addu $t4, $t3, $t2
    sw $t4, 0x14($s2)
    lw $t6, 0x18($s0)
    nop
    addu $t7, $t5, $t6
    sw $t7, 0x18($s2)
    lw $t8, 0x1C($s0)
    nop
    addu $t9, $t1, $t8
    sw $t9, 0x1C($s2)
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80098C30 SquareRoot
# WHAT IT DOES: The square root of a 64-bit number, cut to a whole one.
# HOW: Two bits of the number and one of the root at a time, from the top.
#   double_root holds twice the root so far; a bit fits when what is left of the
#   number reaches double_root + 1 at that place, and is taken off then.
# Entry: the number. Exit: its root.
.section .text.SquareRoot, "ax", @progbits
.globl SquareRoot
SquareRoot:
    addiu $sp, $sp, -0x50
    sw $s0, 0x18($sp)
    li $t6, 0x0
    li $t7, 0x0
    li $t8, 0x0
    li $t9, 0x0
    sw $ra, 0x1C($sp)
    sw $a0, 0x50($sp)
    sw $a1, 0x54($sp)
    sw $t9, 0x3C($sp)
    sw $t8, 0x38($sp)
    sw $t7, 0x44($sp)
    sw $t6, 0x40($sp)
    li $s0, 0x3E
    lw $t1, 0x44($sp)
1:
    lw $t0, 0x40($sp)
    lw $t5, 0x3C($sp)
    addu $t3, $t1, $t1
    sltu $at, $t3, $t1
    lw $t4, 0x38($sp)
    addu $t2, $at, $t0
    addu $t7, $t5, $t5
    sltu $at, $t7, $t5
    addu $t6, $at, $t4
    lw $a0, 0x50($sp)
    lw $a1, 0x54($sp)
    sra $a2, $s0, 31
    addu $t2, $t2, $t0
    addu $t6, $t6, $t4
    sw $t2, 0x40($sp)
    sw $t3, 0x44($sp)
    sw $t6, 0x38($sp)
    sw $t7, 0x3C($sp)
    sw $a2, 0x20($sp)
    sw $s0, 0x24($sp)
    jal __ull_rshift
     move $a3, $s0
    lw $t0, 0x40($sp)
    lw $t1, 0x44($sp)
    sltu $at, $v0, $t0
    bne $at, $zero, 3f
     sltu $at, $t0, $v0
    bne $at, $zero, 2f
     addiu $a1, $t1, 0x1
    sltu $at, $t1, $v1
    beq $at, $zero, 3f
2:
     sltiu $at, $a1, 0x1
    addu $a0, $t0, $at
    lw $a2, 0x20($sp)
    lw $a3, 0x24($sp)
    sw $a0, 0x40($sp)
    jal __ll_lshift
     sw $a1, 0x44($sp)
    lw $t4, 0x50($sp)
    lw $t5, 0x54($sp)
    lw $t9, 0x44($sp)
    subu $t6, $t4, $v0
    sltu $at, $t5, $v1
    lw $t8, 0x40($sp)
    lw $t3, 0x3C($sp)
    subu $t6, $t6, $at
    addiu $t1, $t9, 0x1
    sltiu $at, $t1, 0x1
    subu $t7, $t5, $v1
    lw $t2, 0x38($sp)
    addu $t0, $t8, $at
    addiu $t5, $t3, 0x1
    sltiu $at, $t5, 0x1
    addu $t4, $t2, $at
    sw $t7, 0x54($sp)
    sw $t6, 0x50($sp)
    sw $t0, 0x40($sp)
    sw $t1, 0x44($sp)
    sw $t4, 0x38($sp)
    sw $t5, 0x3C($sp)
3:
    addiu $s0, $s0, -0x2
    bgez $s0, 1b
     lw $t1, 0x44($sp)
    lw $ra, 0x1C($sp)
    lw $v0, 0x3C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x50
