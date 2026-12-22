# The player's money, as the paint shop shows it.

.set noreorder
.set noat
.set nomacro

# @routine 80032330 PaintShopMoneyStart
# WHAT IT DOES: Makes the player's money in the paint shop: seven digits and the sign before them.
# HOW: Loads both sheets and places them in the lower right.
# Entry: the task. Exit: nothing.
.section .text.PaintShopMoneyStart, "ax", @progbits
.globl PaintShopMoneyStart
PaintShopMoneyStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6670
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6950
    li $a2, 0x388
    jal LoadPacked
     addu $s1, $v0, $zero
    lui $a0, %hi(PaintShopMoneyEnd)
    addiu $a0, $a0, %lo(PaintShopMoneyEnd)
    jal TaskSetEnd
     addu $s2, $v0, $zero
    addu $a1, $zero, $zero
    li $a2, 0x58
    addu $v1, $s0, $zero
    li $a0, 0x48
1:
    sh $a0, 0x0($v1)
    sh $a2, 0x2($v1)
    sw $s1, 0x4($v1)
    addiu $v1, $v1, 0xC
    addiu $a1, $a1, 0x1
    slti $v0, $a1, 0x7
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x8
    lui $a0, %hi(PaintShopMoneyDraw)
    addiu $a0, $a0, %lo(PaintShopMoneyDraw)
    li $v0, 0x38
    sh $v0, 0x54($s0)
    li $v0, 0x58
    sh $v0, 0x56($s0)
    sh $zero, 0x5C($s0)
    sb $zero, 0x5E($s0)
    jal TaskSetStep
     sw $s2, 0x58($s0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800323FC PaintShopMoneyDraw
# WHAT IT DOES: Draws the player's money, in red when nothing in the shops can be had for it.
# HOW: Writes the number and draws a digit for each character that is not a space.
# Entry: the task. Exit: nothing.
.section .text.PaintShopMoneyDraw, "ax", @progbits
.globl PaintShopMoneyDraw
PaintShopMoneyDraw:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $sp, $sp, -0x28
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x0($v0)
    slti $v0, $v0, 0x64
    beq $v0, $zero, 2f
     addu $s2, $a0, $zero
    li $v1, 0x1
    li $s0, 0x6
    addiu $v0, $s2, 0x48
1:
    sb $v1, 0xA($v0)
    addiu $s0, $s0, -0x1
    bgez $s0, 1b
     addiu $v0, $v0, -0xC
    j 4f
     addiu $a0, $s2, 0x60
2:
    li $v1, 0x2
    li $s0, 0x6
    addiu $v0, $s2, 0x48
3:
    sb $v1, 0xA($v0)
    addiu $s0, $s0, -0x1
    bgez $s0, 3b
     addiu $v0, $v0, -0xC
    addiu $a0, $s2, 0x60
4:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lui $a1, %hi(D_8009E47C)
    addiu $a1, $a1, %lo(D_8009E47C)
    addu $s0, $zero, $zero
    lw $a2, 0x0($v0)
    li $s3, 0x20
    jal sprintf
     addu $s1, $s2, $zero
5:
    addu $v0, $s2, $s0
    lbu $v0, 0x60($v0)
    beq $v0, $s3, 6f
     addiu $v0, $v0, -0x30
    sh $v0, 0x8($s1)
    li $a0, 0x9
    li $a1, 0x7
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    jal DrawAdd
     addu $a3, $s1, $zero
6:
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x7
    bne $v0, $zero, 5b
     addiu $s1, $s1, 0xC
    li $a0, 0x9
    li $a1, 0x7
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    jal DrawAdd
     addiu $a3, $s2, 0x54
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80032504 PaintShopMoneyEnd
# WHAT IT DOES: Gives back the two sheets of the money.
# HOW: Frees them.
# Entry: the task. Exit: nothing.
.section .text.PaintShopMoneyEnd, "ax", @progbits
.globl PaintShopMoneyEnd
PaintShopMoneyEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0x58($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0x58($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
