# Transforms as the graphics chip wants them: matrices of 16.16, the whole parts first and the fractions behind.

.set noreorder
.set noat
.set nomacro

# @routine 8006BFB8 MatrixFromXform
# WHAT IT DOES: Makes a transform into a matrix for the graphics chip.
# HOW: The turn goes from 3.13 to 16.16 by three places; the move is 16.16 already.
# Entry: the transform, the matrix. Exit: the matrix is set.
.section .text.MatrixFromXform, "ax", @progbits
.globl MatrixFromXform
MatrixFromXform:
    lh $v1, 0x0($a0)
    lhu $v0, 0x2($a0)
    lui $a2, 0xFFFF                      # 0xFFFF0000
    sll $v1, $v1, 3
    and $v1, $v1, $a2
    sll $v0, $v0, 16
    sra $v0, $v0, 29
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x0($a1)
    lh $v0, 0x4($a0)
    sll $v0, $v0, 3
    and $v0, $v0, $a2
    sw $v0, 0x4($a1)
    lh $v1, 0x6($a0)
    lhu $v0, 0x8($a0)
    sll $v1, $v1, 3
    and $v1, $v1, $a2
    sll $v0, $v0, 16
    sra $v0, $v0, 29
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x8($a1)
    lh $v0, 0xA($a0)
    sll $v0, $v0, 3
    and $v0, $v0, $a2
    sw $v0, 0xC($a1)
    lh $v1, 0xC($a0)
    lhu $v0, 0xE($a0)
    sll $v1, $v1, 3
    and $v1, $v1, $a2
    sll $v0, $v0, 16
    sra $v0, $v0, 29
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x10($a1)
    lh $v0, 0x10($a0)
    sll $v0, $v0, 3
    and $v0, $v0, $a2
    sw $v0, 0x14($a1)
    lw $v0, 0x14($a0)
    lhu $v1, 0x18($a0)
    and $v0, $v0, $a2
    addu $v0, $v0, $v1
    sw $v0, 0x18($a1)
    lw $v0, 0x1C($a0)
    and $v0, $v0, $a2
    addiu $v0, $v0, 0x1
    sw $v0, 0x1C($a1)
    lh $v0, 0x0($a0)
    lh $v1, 0x2($a0)
    sll $v0, $v0, 19
    and $v0, $v0, $a2
    sll $v1, $v1, 3
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0x20($a1)
    lh $v0, 0x4($a0)
    sll $v0, $v0, 19
    and $v0, $v0, $a2
    sw $v0, 0x24($a1)
    lh $v0, 0x6($a0)
    lh $v1, 0x8($a0)
    sll $v0, $v0, 19
    and $v0, $v0, $a2
    sll $v1, $v1, 3
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0x28($a1)
    lh $v0, 0xA($a0)
    sll $v0, $v0, 19
    and $v0, $v0, $a2
    sw $v0, 0x2C($a1)
    lh $v0, 0xC($a0)
    lh $v1, 0xE($a0)
    sll $v0, $v0, 19
    and $v0, $v0, $a2
    sll $v1, $v1, 3
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0x30($a1)
    lh $v0, 0x10($a0)
    sll $v0, $v0, 19
    and $v0, $v0, $a2
    sw $v0, 0x34($a1)
    lw $v0, 0x14($a0)
    lhu $v1, 0x1A($a0)
    sll $v0, $v0, 16
    addu $v0, $v0, $v1
    sw $v0, 0x38($a1)
    lw $v0, 0x1C($a0)
    sll $v0, $v0, 16
    jr $ra
     sw $v0, 0x3C($a1)

# @routine 8006C130 MatrixFromXformSmall
# WHAT IT DOES: Makes a transform into a matrix that also makes things four times smaller.
# HOW: As MatrixFromXform, with the turn moved up two places less.
# Entry: the transform, the matrix. Exit: the matrix is set.
.section .text.MatrixFromXformSmall, "ax", @progbits
.globl MatrixFromXformSmall
MatrixFromXformSmall:
    lh $v1, 0x0($a0)
    lhu $v0, 0x2($a0)
    lui $a2, 0xFFFF                      # 0xFFFF0000
    sll $v1, $v1, 1
    and $v1, $v1, $a2
    srl $v0, $v0, 15
    subu $v0, $zero, $v0
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x0($a1)
    lh $v0, 0x4($a0)
    sll $v0, $v0, 1
    and $v0, $v0, $a2
    sw $v0, 0x4($a1)
    lh $v1, 0x6($a0)
    lhu $v0, 0x8($a0)
    sll $v1, $v1, 1
    and $v1, $v1, $a2
    srl $v0, $v0, 15
    subu $v0, $zero, $v0
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x8($a1)
    lh $v0, 0xA($a0)
    sll $v0, $v0, 1
    and $v0, $v0, $a2
    sw $v0, 0xC($a1)
    lh $v1, 0xC($a0)
    lhu $v0, 0xE($a0)
    sll $v1, $v1, 1
    and $v1, $v1, $a2
    srl $v0, $v0, 15
    subu $v0, $zero, $v0
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x10($a1)
    lh $v0, 0x10($a0)
    sll $v0, $v0, 1
    and $v0, $v0, $a2
    sw $v0, 0x14($a1)
    lw $v0, 0x14($a0)
    lhu $v1, 0x18($a0)
    and $v0, $v0, $a2
    addu $v0, $v0, $v1
    sw $v0, 0x18($a1)
    lw $v0, 0x1C($a0)
    and $v0, $v0, $a2
    addiu $v0, $v0, 0x1
    sw $v0, 0x1C($a1)
    lh $v0, 0x0($a0)
    lh $v1, 0x2($a0)
    sll $v0, $v0, 17
    and $v0, $v0, $a2
    sll $v1, $v1, 1
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0x20($a1)
    lh $v0, 0x4($a0)
    sll $v0, $v0, 17
    and $v0, $v0, $a2
    sw $v0, 0x24($a1)
    lh $v0, 0x6($a0)
    lh $v1, 0x8($a0)
    sll $v0, $v0, 17
    and $v0, $v0, $a2
    sll $v1, $v1, 1
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0x28($a1)
    lh $v0, 0xA($a0)
    sll $v0, $v0, 17
    and $v0, $v0, $a2
    sw $v0, 0x2C($a1)
    lh $v0, 0xC($a0)
    lh $v1, 0xE($a0)
    sll $v0, $v0, 17
    and $v0, $v0, $a2
    sll $v1, $v1, 1
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0x30($a1)
    lh $v0, 0x10($a0)
    sll $v0, $v0, 17
    and $v0, $v0, $a2
    sw $v0, 0x34($a1)
    lw $v0, 0x14($a0)
    lhu $v1, 0x1A($a0)
    sll $v0, $v0, 16
    addu $v0, $v0, $v1
    sw $v0, 0x38($a1)
    lw $v0, 0x1C($a0)
    sll $v0, $v0, 16
    jr $ra
     sw $v0, 0x3C($a1)

# @routine 8006C2A8 MatrixFromXformSmallest
# WHAT IT DOES: Makes a transform into a matrix that also makes things eight times smaller. Nothing is known to reach it.
# HOW: As MatrixFromXform, with the turn taken as it is.
# Entry: the transform, the matrix. Exit: the matrix is set.
.section .text.MatrixFromXformSmallest, "ax", @progbits
.globl MatrixFromXformSmallest
MatrixFromXformSmallest:
    lh $v1, 0x0($a0)
    lhu $v0, 0x2($a0)
    lui $a2, 0xFFFF                      # 0xFFFF0000
    and $v1, $v1, $a2
    sll $v0, $v0, 16
    sra $v0, $v0, 31
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x0($a1)
    lh $v0, 0x4($a0)
    and $v0, $v0, $a2
    sw $v0, 0x4($a1)
    lh $v1, 0x6($a0)
    lhu $v0, 0x8($a0)
    and $v1, $v1, $a2
    sll $v0, $v0, 16
    sra $v0, $v0, 31
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x8($a1)
    lh $v0, 0xA($a0)
    and $v0, $v0, $a2
    sw $v0, 0xC($a1)
    lh $v1, 0xC($a0)
    lhu $v0, 0xE($a0)
    and $v1, $v1, $a2
    sll $v0, $v0, 16
    sra $v0, $v0, 31
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x10($a1)
    lh $v0, 0x10($a0)
    and $v0, $v0, $a2
    sw $v0, 0x14($a1)
    lw $v0, 0x14($a0)
    lhu $v1, 0x18($a0)
    and $v0, $v0, $a2
    addu $v0, $v0, $v1
    sw $v0, 0x18($a1)
    lw $v0, 0x1C($a0)
    and $v0, $v0, $a2
    addiu $v0, $v0, 0x1
    sw $v0, 0x1C($a1)
    lh $v0, 0x0($a0)
    lhu $v1, 0x2($a0)
    sll $v0, $v0, 16
    and $v0, $v0, $a2
    addu $v0, $v0, $v1
    sw $v0, 0x20($a1)
    lh $v0, 0x4($a0)
    sll $v0, $v0, 16
    and $v0, $v0, $a2
    sw $v0, 0x24($a1)
    lh $v0, 0x6($a0)
    lhu $v1, 0x8($a0)
    sll $v0, $v0, 16
    and $v0, $v0, $a2
    addu $v0, $v0, $v1
    sw $v0, 0x28($a1)
    lh $v0, 0xA($a0)
    sll $v0, $v0, 16
    and $v0, $v0, $a2
    sw $v0, 0x2C($a1)
    lh $v0, 0xC($a0)
    lhu $v1, 0xE($a0)
    sll $v0, $v0, 16
    and $v0, $v0, $a2
    addu $v0, $v0, $v1
    sw $v0, 0x30($a1)
    lh $v0, 0x10($a0)
    sll $v0, $v0, 16
    and $v0, $v0, $a2
    sw $v0, 0x34($a1)
    lw $v0, 0x14($a0)
    lhu $v1, 0x1A($a0)
    sll $v0, $v0, 16
    addu $v0, $v0, $v1
    sw $v0, 0x38($a1)
    lw $v0, 0x1C($a0)
    sll $v0, $v0, 16
    jr $ra
     sw $v0, 0x3C($a1)
