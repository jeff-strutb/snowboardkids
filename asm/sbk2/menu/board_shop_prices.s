# The player's money and the price of the board under the cursor, in the board
# shop.

.set noreorder
.set noat
.set nomacro

# @routine 800302AC BoardShopMoneyStart
# WHAT IT DOES: Makes the player's money in the board shop: seven digits and the sign before them.
# HOW: Loads both sheets and places them in the lower right.
# Entry: the task. Exit: nothing.
.section .text.BoardShopMoneyStart, "ax", @progbits
.globl BoardShopMoneyStart
BoardShopMoneyStart:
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
    lui $a0, %hi(BoardShopMoneyEnd)
    addiu $a0, $a0, %lo(BoardShopMoneyEnd)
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
    lui $a0, %hi(BoardShopMoneyDraw)
    addiu $a0, $a0, %lo(BoardShopMoneyDraw)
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

# @routine 80030378 BoardShopMoneyDraw
# WHAT IT DOES: Draws the player's money, in red when nothing in the shops can be had for it.
# HOW: Writes the number and draws a digit for each character that is not a space.
# Entry: the task. Exit: nothing.
.section .text.BoardShopMoneyDraw, "ax", @progbits
.globl BoardShopMoneyDraw
BoardShopMoneyDraw:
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
    lui $a1, %hi(D_8009E470)
    addiu $a1, $a1, %lo(D_8009E470)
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
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    jal DrawAdd
     addu $a3, $s1, $zero
6:
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x7
    bne $v0, $zero, 5b
     addiu $s1, $s1, 0xC
    li $a0, 0x8
    addu $a1, $zero, $zero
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

# @routine 80030480 BoardShopMoneyEnd
# WHAT IT DOES: Gives back the two sheets of the money.
# HOW: Frees them.
# Entry: the task. Exit: nothing.
.section .text.BoardShopMoneyEnd, "ax", @progbits
.globl BoardShopMoneyEnd
BoardShopMoneyEnd:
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

# @routine 800304B8 BoardShopPriceStart
# WHAT IT DOES: Makes the price of the board under the cursor: six digits.
# HOW: Loads the sheet and places them.
# Entry: the task. Exit: nothing.
.section .text.BoardShopPriceStart, "ax", @progbits
.globl BoardShopPriceStart
BoardShopPriceStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    sw $ra, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    lui $a0, %hi(BoardShopPriceEnd)
    addiu $a0, $a0, %lo(BoardShopPriceEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    addu $a0, $zero, $zero
    li $a1, 0x38
    li $v1, -0x1C
1:
    sh $v1, 0x0($s0)
    sh $a1, 0x2($s0)
    sw $s1, 0x4($s0)
    addiu $s0, $s0, 0xC
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x6
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0x8
    lui $a0, %hi(BoardShopPriceDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardShopPriceDraw)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80030540 BoardShopPriceDraw
# WHAT IT DOES: Draws the price of the board under the cursor, in red when the player cannot pay it.
# HOW: Not while the shop opens and not for a board that is sold; draws a digit for each character that is not a space.
# Entry: the task. Exit: nothing.
.section .text.BoardShopPriceDraw, "ax", @progbits
.globl BoardShopPriceDraw
BoardShopPriceDraw:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $a0, $v0, $zero
    lbu $v1, 0x5C5($a0)
    li $v0, 0x14
    beq $v1, $v0, 7f
     nop
    lb $v0, 0x5C8($a0)
    addu $v0, $a0, $v0
    lbu $v1, 0x5CA($v0)
    andi $v0, $v1, 0xFF
    sltiu $v0, $v0, 0x80
    beq $v0, $zero, 7f
     andi $v0, $v1, 0x1F
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    sll $v0, $v0, 2
    lui $a2, %hi(board_prices)
    addu $a2, $a2, $v0
    lw $a2, %lo(board_prices)($a2)
    lw $v0, 0x0($v1)
    slt $v0, $v0, $a2
    beq $v0, $zero, 2f
     li $v1, 0x1
    li $s0, 0x5
    addiu $v0, $s2, 0x3C
1:
    sb $v1, 0xA($v0)
    addiu $s0, $s0, -0x1
    bgez $s0, 1b
     addiu $v0, $v0, -0xC
    j 4f
     nop
2:
    li $v1, 0x2
    li $s0, 0x5
    addiu $v0, $s2, 0x3C
3:
    sb $v1, 0xA($v0)
    addiu $s0, $s0, -0x1
    bgez $s0, 3b
     addiu $v0, $v0, -0xC
4:
    lui $a1, %hi(D_8009E474)
    addiu $a1, $a1, %lo(D_8009E474)
    jal sprintf
     addiu $a0, $s2, 0x60
    addu $s0, $zero, $zero
    li $s3, 0x20
    addu $s1, $s2, $zero
5:
    addu $v0, $s2, $s0
    lbu $v0, 0x60($v0)
    beq $v0, $s3, 6f
     addiu $v0, $v0, -0x30
    sh $v0, 0x8($s1)
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    jal DrawAdd
     addu $a3, $s1, $zero
6:
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x6
    bne $v0, $zero, 5b
     addiu $s1, $s1, 0xC
7:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80030668 BoardShopPriceEnd
# WHAT IT DOES: Gives back the file the price used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.BoardShopPriceEnd, "ax", @progbits
.globl BoardShopPriceEnd
BoardShopPriceEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
