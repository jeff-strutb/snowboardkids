# Square roots of whole numbers, and the lengths they are for.

.set noreorder
.set noat
.set nomacro

# @routine 8006C3F0 SquareRoot
# WHAT IT DOES: The square root of a 32-bit number, cut to a whole one.
# HOW: Two bits of the number and one of the root at a time, from the top. double_root holds twice the root so far; a bit
#   fits when what is left of the number reaches double_root + 1 at that place, and is taken off then.
# Entry: the number. Exit: its root.
.section .text.SquareRoot, "ax", @progbits
.globl SquareRoot
SquareRoot:
    addu $v1, $zero, $zero
    addu $a2, $zero, $zero
    li $a1, 0x1E
    sll $v1, $v1, 1
1:
    srlv $v0, $a0, $a1
    sltu $v0, $v1, $v0
    beq $v0, $zero, 2f
     sll $a2, $a2, 1
    addiu $v1, $v1, 0x1
    sllv $v0, $v1, $a1
    subu $a0, $a0, $v0
    addiu $v1, $v1, 0x1
    addiu $a2, $a2, 0x1
2:
    addiu $a1, $a1, -0x2
    bgezl $a1, 1b
     sll $v1, $v1, 1
    jr $ra
     addu $v0, $a2, $zero

# @routine 8006C438 SquareRootLong
# WHAT IT DOES: The square root of a 64-bit number, cut to a whole one.
# HOW: Finds first how high the number reaches, two bits at a time. If the high half is empty SquareRoot does it, else
#   the same way with 64 bits.
# Entry: the number. Exit: its root.
.section .text.SquareRootLong, "ax", @progbits
.globl SquareRootLong
SquareRootLong:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $t4, $a0, $zero
    addu $t5, $a1, $zero
    addu $t0, $zero, $zero
    addu $t1, $zero, $zero
    li $a2, -0x1
    li $a3, 0x0
    addu $a1, $zero, $zero
    li $a0, 0x1E
    addu $t2, $zero, $zero
1:
    and $v0, $t4, $a2
    and $v1, $t5, $a3
    bnel $v0, $zero, 2f
     sll $a2, $a2, 2
    beq $v1, $zero, 3f
     nop
    sll $a2, $a2, 2
2:
    srl $v0, $a3, 30
    or $a2, $a2, $v0
    sll $a3, $a3, 2
    addiu $t2, $t2, 0x1
    slti $v0, $t2, 0x10
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x2
3:
    beq $t2, $zero, 13f
     addu $t2, $a0, $zero
    bltz $t2, 14f
     addu $v0, $a1, $zero
    sll $t0, $t0, 1
4:
    srl $v0, $t1, 31
    or $t0, $t0, $v0
    sll $t1, $t1, 1
    sll $v0, $t2, 26
    bgez $v0, 5f
     nop
    srlv $a3, $t4, $t2
    b 7f
     addu $a2, $zero, $zero
5:
    beq $v0, $zero, 6f
     srlv $a3, $t5, $t2
    subu $v0, $zero, $t2
    sllv $v0, $t4, $v0
    or $a3, $a3, $v0
6:
    srlv $a2, $t4, $t2
7:
    sltu $v0, $t0, $a2
    bne $v0, $zero, 8f
     sll $a1, $a1, 1
    bnel $a2, $t0, 12f
     addiu $t2, $t2, -0x2
    sltu $v0, $t1, $a3
    beql $v0, $zero, 12f
     addiu $t2, $t2, -0x2
8:
    addiu $t1, $t1, 0x1
    sltiu $v0, $t1, 0x1
    addu $t0, $t0, $v0
    sll $a0, $t2, 26
    bgez $a0, 9f
     nop
    sllv $v0, $t1, $t2
    b 11f
     addu $v1, $zero, $zero
9:
    beq $a0, $zero, 10f
     sllv $v0, $t0, $t2
    subu $a0, $zero, $t2
    srlv $a0, $t1, $a0
    or $v0, $v0, $a0
10:
    sllv $v1, $t1, $t2
11:
    sltu $a0, $t5, $v1
    subu $t5, $t5, $v1
    subu $t4, $t4, $v0
    subu $t4, $t4, $a0
    addiu $t1, $t1, 0x1
    sltiu $v0, $t1, 0x1
    addu $t0, $t0, $v0
    addiu $a1, $a1, 0x1
    addiu $t2, $t2, -0x2
12:
    bgez $t2, 4b
     sll $t0, $t0, 1
    j 14f
     addu $v0, $a1, $zero
13:
    jal SquareRoot
     addu $a0, $t5, $zero
14:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8006C590 LengthFlat
# WHAT IT DOES: The length of a line in the plane.
# HOW: The root of the sum of the squares, which are 64 bits wide.
# Entry: its two sides. Exit: its length.
.section .text.LengthFlat, "ax", @progbits
.globl LengthFlat
LengthFlat:
    mult $a0, $a0
    mfhi $v0
    mflo $v1
    nop
    nop
    mult $a1, $a1
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    mfhi $t0
    mflo $t1
    sw $t0, 0x10($sp)
    sw $t1, 0x14($sp)
    addu $a1, $v1, $t1
    sltu $a2, $a1, $t1
    addu $a0, $v0, $t0
    jal SquareRootLong
     addu $a0, $a0, $a2
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006C5E0 LengthOfLine
# WHAT IT DOES: The length of a line in space.
# HOW: As LengthFlat, with a third side.
# Entry: its three sides. Exit: its length.
.section .text.LengthOfLine, "ax", @progbits
.globl LengthOfLine
LengthOfLine:
    mult $a0, $a0
    mfhi $t0
    mflo $t1
    nop
    nop
    mult $a1, $a1
    mfhi $t2
    mflo $t3
    nop
    nop
    mult $a2, $a2
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    sw $t2, 0x10($sp)
    sw $t3, 0x14($sp)
    addu $a1, $t1, $t3
    sltu $a2, $a1, $t3
    addu $a0, $t0, $t2
    addu $a0, $a0, $a2
    mfhi $v0
    mflo $v1
    addu $a1, $a1, $v1
    sltu $a2, $a1, $v1
    addu $a0, $a0, $v0
    jal SquareRootLong
     addu $a0, $a0, $a2
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
