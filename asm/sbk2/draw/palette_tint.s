# Tinting a picture of 256 colours: a second palette is made from its own,
# which stays as it was.

.set noreorder
.set noat
.set nomacro

# @routine 8000BC70 PaletteTintOpen
# WHAT IT DOES: Finds the two palettes of a sheet's first picture.
# HOW: The second one lies right behind the picture's own.
# Entry: where to put them, the sheet. Exit: nothing.
.section .text.PaletteTintOpen, "ax", @progbits
.globl PaletteTintOpen
PaletteTintOpen:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x24($sp)
    addu $s1, $a1, $zero
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    sw $ra, 0x28($sp)
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    sw $s1, 0x0($s0)
    lw $v0, 0x14($sp)
    addiu $v0, $v0, 0x200
    sw $v0, 0x4($s0)
    lw $v0, 0x14($sp)
    sw $v0, 0x8($s0)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8000BCC4 PaletteTintReset
# WHAT IT DOES: Copies a sheet's own palette over its second one. Nothing is known to reach it.
# HOW: Copies 256 colours.
# Entry: the palettes. Exit: nothing.
.section .text.PaletteTintReset, "ax", @progbits
.globl PaletteTintReset
PaletteTintReset:
    addiu $sp, $sp, -0x18
    addu $v0, $a0, $zero
    sw $ra, 0x10($sp)
    lw $a0, 0x4($v0)
    lw $a1, 0x8($v0)
    jal memcpy
     li $a2, 0x200
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000BCEC PaletteTintApply
# WHAT IT DOES: Tints a palette.
# HOW: A colour's grey is given the tint's proportions, so that its light stays; the result is mixed with the colour itself
#   and held between 0 and 255. A black tint leaves the colours as they are. The last step keeps bits 0xF1 of each
#   part, not 0xF8.
# Entry: the palettes, the tint's red, green and blue in 16.16, how much of it in percent. Exit: nothing.
.section .text.PaletteTintApply, "ax", @progbits
.globl PaletteTintApply
PaletteTintApply:
    addiu $sp, $sp, -0x20
    sw $s0, 0x8($sp)
    addu $s0, $a1, $zero
    sw $s1, 0xC($sp)
    lui $s1, 0x5555                      # 0x55555556
    ori $s1, $s1, 0x5556
    addu $v0, $s0, $a2
    addu $v0, $v0, $a3
    mult $v0, $s1
    addu $t9, $a0, $zero
    sw $s2, 0x10($sp)
    lw $s2, 0x30($sp)
    lui $t8, 0x51EB                      # 0x51EB851F
    ori $t8, $t8, 0x851F
    addu $t7, $zero, $zero
    sra $v0, $v0, 31
    sw $s4, 0x18($sp)
    sw $s3, 0x14($sp)
    mfhi $s3
    subu $v0, $s3, $v0
    sra $t5, $v0, 16
1:
    lw $v0, 0x8($t9)
    addu $v0, $t7, $v0
    lh $v0, 0x0($v0)
    addu $t6, $v0, $zero
    andi $v0, $v0, 0xF800
    sra $t1, $v0, 8
    andi $v0, $t6, 0x7C0
    srl $t3, $v0, 3
    andi $v0, $t6, 0x3E
    sll $t4, $v0, 2
    addu $v0, $t1, $t3
    addu $v0, $v0, $t4
    mult $v0, $s1
    sra $v0, $v0, 31
    mfhi $s3
    nop
    nop
    beq $t5, $zero, 11f
     subu $v1, $s3, $v0
    sra $v0, $s0, 16
    mult $v0, $v1
    mflo $v0
    nop
    nop
    div $zero, $v0, $t5
    bne $t5, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $t5, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 3f
     nop
    break 6
3:
    mflo $t0
    sra $v0, $a2, 16
    nop
    mult $v0, $v1
    mflo $v0
    nop
    nop
    div $zero, $v0, $t5
    bne $t5, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $t5, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 5f
     nop
    break 6
5:
    mflo $a0
    sra $v0, $a3, 16
    nop
    mult $v0, $v1
    mflo $v0
    nop
    nop
    div $zero, $v0, $t5
    bne $t5, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $t5, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 7f
     nop
    break 6
7:
    mflo $a1
    subu $v1, $t0, $t1
    nop
    mult $v1, $s2
    mflo $v1
    nop
    nop
    mult $v1, $t8
    mfhi $v0
    subu $a0, $a0, $t3
    nop
    mult $a0, $s2
    mflo $a0
    subu $a1, $a1, $t4
    nop
    mult $a1, $s2
    mflo $a1
    nop
    nop
    mult $a0, $t8
    mfhi $s4
    nop
    nop
    mult $a1, $t8
    sra $v1, $v1, 31
    sra $v0, $v0, 21
    subu $v0, $v0, $v1
    addu $t0, $t1, $v0
    sra $a0, $a0, 31
    sra $v0, $s4, 21
    subu $v0, $v0, $a0
    addu $a0, $t3, $v0
    sra $a1, $a1, 31
    mfhi $t2
    sra $v0, $t2, 21
    subu $v0, $v0, $a1
    addu $a1, $t4, $v0
    slti $v0, $t0, 0x100
    beql $v0, $zero, 8f
     li $t0, 0xFF
8:
    slti $v0, $a0, 0x100
    beql $v0, $zero, 9f
     li $a0, 0xFF
9:
    slti $v0, $a1, 0x100
    beql $v0, $zero, 10f
     li $a1, 0xFF
10:
    nor $v0, $zero, $t0
    sra $v0, $v0, 31
    and $t0, $t0, $v0
    nor $v0, $zero, $a0
    sra $v0, $v0, 31
    and $a0, $a0, $v0
    nor $v0, $zero, $a1
    sra $v0, $v0, 31
    j 12f
     and $a1, $a1, $v0
11:
    addu $t0, $t1, $zero
    addu $a0, $t3, $zero
    addu $a1, $t4, $zero
12:
    andi $v1, $t0, 0xF1
    sll $v1, $v1, 8
    andi $v0, $a0, 0xF1
    sll $v0, $v0, 3
    or $v1, $v1, $v0
    andi $v0, $a1, 0xF1
    sra $v0, $v0, 2
    or $v1, $v1, $v0
    lw $a0, 0x4($t9)
    andi $v0, $t6, 0x1
    or $v1, $v1, $v0
    addu $a0, $t7, $a0
    addiu $t7, $t7, 0x2
    slti $v0, $t7, 0x200
    bne $v0, $zero, 1b
     sh $v1, 0x0($a0)
    lw $s4, 0x18($sp)
    lw $s3, 0x14($sp)
    lw $s2, 0x10($sp)
    lw $s1, 0xC($sp)
    lw $s0, 0x8($sp)
    jr $ra
     addiu $sp, $sp, 0x20
