# The windows of the board shop: how good the board under the cursor is, the
# sign that there is none left, and what the shopkeeper says. The list of the
# boards for sale is made here too.

.set noreorder
.set noat
.set nomacro

# @routine 80030694 BoardShopStrengthsStart
# WHAT IT DOES: Makes the window that tells how good the board under the cursor is.
# HOW: Loads its paper and its heading and places three lines for numbers.
# Entry: the task. Exit: nothing.
.section .text.BoardShopStrengthsStart, "ax", @progbits
.globl BoardShopStrengthsStart
BoardShopStrengthsStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    jal CourseThingsLoadFirstSmall
     nop
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x63A0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5E30
    li $a2, 0x1548
    jal LoadPacked
     sw $v0, 0x0($s1)
    lui $a0, %hi(BoardShopStrengthsEnd)
    addiu $a0, $a0, %lo(BoardShopStrengthsEnd)
    jal TaskSetEnd
     addu $s0, $v0, $zero
    addu $a2, $zero, $zero
    li $a3, 0xC
    li $a1, 0x38
    li $a0, 0x1C
    addu $v1, $s1, $zero
    li $v0, -0x24
    sh $v0, 0x34($s1)
    sh $v0, 0x4($s1)
    li $v0, 0x1C
    sh $v0, 0x6($s1)
    li $v0, 0x4
    sh $zero, 0x36($s1)
    sw $s0, 0x8($s1)
    sh $v0, 0xC($s1)
1:
    addu $v0, $s1, $a1
    addiu $a1, $a1, 0x3
    sh $a0, 0x12($v1)
    addiu $a0, $a0, 0x8
    sh $a3, 0x10($v1)
    sw $v0, 0x18($v1)
    sh $zero, 0x14($v1)
    addiu $a2, $a2, 0x1
    slti $v0, $a2, 0x3
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0xC
    lui $a0, %hi(BoardShopStrengthsDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardShopStrengthsDraw)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80030764 BoardShopStrengthsDraw
# WHAT IT DOES: Draws the window with the three strengths of the board under the cursor.
# HOW: The paper opens row by row as the shop counts; the heading and the numbers are left out for a board that is sold, the numbers also while the row slides.
# Entry: the task. Exit: nothing.
.section .text.BoardShopStrengthsDraw, "ax", @progbits
.globl BoardShopStrengthsDraw
BoardShopStrengthsDraw:
    addiu $sp, $sp, -0x40
    sw $s2, 0x30($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s1, 0x2C($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    addu $s0, $v0, $zero
    lbu $v0, 0x5D7($s0)
    li $a2, 0x30
    lh $a1, 0x34($s2)
    sll $v0, $v0, 3
    subu $a2, $a2, $v0
    sh $a2, 0x36($s2)
    lbu $v1, 0x5D7($s0)
    li $v0, 0x20
    sw $v0, 0x18($sp)
    li $v0, 0xB0
    sw $v0, 0x1C($sp)
    li $v0, 0x8
    sw $zero, 0x14($sp)
    sw $v0, 0x20($sp)
    sw $zero, 0x24($sp)
    sw $v1, 0x10($sp)
    lw $a0, 0x0($s2)
    jal WindowFrameDraw
     li $a3, 0x4
    lbu $v1, 0x5C5($s0)
    li $v0, 0x14
    beq $v1, $v0, 3f
     nop
    lb $v0, 0x5C8($s0)
    addu $v0, $s0, $v0
    lbu $s3, 0x5CA($v0)
    sltiu $s1, $s3, 0x80
    beq $s1, $zero, 1f
     li $a0, 0x8
    li $a1, 0x1
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addiu $a3, $s2, 0x4
    lbu $v1, 0x5C5($s0)
1:
    li $v0, 0x2
    beq $v1, $v0, 3f
     nop
    beq $s1, $zero, 3f
     andi $s1, $s3, 0xFF
    jal BoardFirstQuality
     addu $a0, $s1, $zero
    addiu $a0, $s2, 0x38
    lui $s0, %hi(D_8009E478)
    addiu $s0, $s0, %lo(D_8009E478)
    addu $a1, $s0, $zero
    jal sprintf
     andi $a2, $v0, 0xFF
    jal BoardSecondQuality
     addu $a0, $s1, $zero
    addiu $a0, $s2, 0x3B
    addu $a1, $s0, $zero
    jal sprintf
     andi $a2, $v0, 0xFF
    jal BoardThirdQuality
     addu $a0, $s1, $zero
    addiu $a0, $s2, 0x3E
    addu $a1, $s0, $zero
    jal sprintf
     andi $a2, $v0, 0xFF
    addu $s1, $zero, $zero
    li $s0, 0x10
2:
    li $a0, 0x8
    li $a1, 0x1
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    jal DrawAdd
     addu $a3, $s2, $s0
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x3
    bne $v0, $zero, 2b
     addiu $s0, $s0, 0xC
3:
    lw $ra, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 800308C4 BoardShopStrengthsEnd
# WHAT IT DOES: Gives back the paper and the sheet of the window.
# HOW: Frees them.
# Entry: the task. Exit: nothing.
.section .text.BoardShopStrengthsEnd, "ax", @progbits
.globl BoardShopStrengthsEnd
BoardShopStrengthsEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    lw $a0, 0x8($s0)
    jal BlockFree
     sw $v0, 0x0($s0)
    sw $v0, 0x8($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800308FC BoardShopSoldStart
# WHAT IT DOES: Makes the sign that a board is sold.
# HOW: Loads its sheet and places it in the middle.
# Entry: the task. Exit: nothing.
.section .text.BoardShopSoldStart, "ax", @progbits
.globl BoardShopSoldStart
BoardShopSoldStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x63A0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5E30
    li $a2, 0x1548
    sw $ra, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    lui $a0, %hi(BoardShopSoldEnd)
    addiu $a0, $a0, %lo(BoardShopSoldEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a0, %hi(BoardShopSoldDraw)
    addiu $a0, $a0, %lo(BoardShopSoldDraw)
    li $v0, -0x2C
    sh $v0, 0x0($s0)
    li $v0, -0x18
    sh $v0, 0x2($s0)
    li $v0, 0x5
    sw $s1, 0x4($s0)
    jal TaskSetStep
     sh $v0, 0x8($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80030974 BoardShopSoldDraw
# WHAT IT DOES: Draws the sign when the board under the cursor is sold or the shop has none at all.
# HOW: Looks at the board's number and at the count.
# Entry: the task. Exit: nothing.
.section .text.BoardShopSoldDraw, "ax", @progbits
.globl BoardShopSoldDraw
BoardShopSoldDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $v1, $v0, $zero
    lb $v0, 0x5C8($v1)
    addu $v0, $v1, $v0
    lbu $v0, 0x5CA($v0)
    sltiu $v0, $v0, 0x80
    beq $v0, $zero, 1f
     li $a0, 0x8
    lbu $v0, 0x5C9($v1)
    bne $v0, $zero, 2f
     nop
1:
    li $a1, 0x1
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800309D4 BoardShopSoldEnd
# WHAT IT DOES: Gives back the file the sign used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.BoardShopSoldEnd, "ax", @progbits
.globl BoardShopSoldEnd
BoardShopSoldEnd:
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

# @routine 80030A00 BoardShopGreetingStart
# WHAT IT DOES: Makes the window with the shopkeeper's words.
# HOW: Four pieces of a frame and the text over them.
# Entry: the task. Exit: nothing.
.section .text.BoardShopGreetingStart, "ax", @progbits
.globl BoardShopGreetingStart
BoardShopGreetingStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x63A0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5E30
    li $a2, 0x1548
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    li $a0, 0x1
    jal LettersLoad
     addu $s1, $v0, $zero
    lui $a0, %hi(BoardShopGreetingEnd)
    addiu $a0, $a0, %lo(BoardShopGreetingEnd)
    jal TaskSetEnd
     addu $s2, $v0, $zero
    addu $v1, $zero, $zero
    addu $a0, $s0, $zero
1:
    andi $v0, $v1, 0x1
    sll $v0, $v0, 7
    addiu $v0, $v0, -0x80
    sh $v0, 0x0($a0)
    srl $v0, $v1, 31
    addu $v0, $v1, $v0
    sra $v0, $v0, 1
    sll $v0, $v0, 4
    addiu $v0, $v0, -0x66
    sh $v0, 0x2($a0)
    sw $s1, 0x4($a0)
    sh $v1, 0x8($a0)
    addiu $v1, $v1, 0x1
    slti $v0, $v1, 0x4
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0xC
    lui $a0, %hi(BoardShopGreetingDraw)
    addiu $a0, $a0, %lo(BoardShopGreetingDraw)
    li $v0, -0x68
    sh $v0, 0x30($s0)
    li $v0, -0x60
    sh $v0, 0x32($s0)
    lui $v0, %hi(board_shop_greeting)
    addiu $v0, $v0, %lo(board_shop_greeting)
    sw $v0, 0x34($s0)
    li $v0, 0xFF
    sh $v0, 0x3C($s0)
    sh $v0, 0x3E($s0)
    li $v0, 0x5
    sw $s2, 0x38($s0)
    jal TaskSetStep
     sb $v0, 0x40($s0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80030AEC BoardShopGreetingDraw
# WHAT IT DOES: Draws the window with the shopkeeper's words while he greets the player.
# HOW: Asks for the text once with each of the four pieces, so it is drawn four times.
# Entry: the task. Exit: nothing.
.section .text.BoardShopGreetingDraw, "ax", @progbits
.globl BoardShopGreetingDraw
BoardShopGreetingDraw:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x5D8($v0)
    beq $v0, $zero, 2f
     addu $s1, $zero, $zero
    addu $s0, $s2, $zero
1:
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
    li $a0, 0x8
    li $a1, 0x1
    lui $a2, %hi(LettersDrawLine)
    addiu $a2, $a2, %lo(LettersDrawLine)
    jal DrawAdd
     addiu $a3, $s2, 0x30
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x4
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0xC
2:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80030B70 BoardShopGreetingEnd
# WHAT IT DOES: Gives back the frame and the font of the shopkeeper's window.
# HOW: Frees them.
# Entry: the task. Exit: nothing.
.section .text.BoardShopGreetingEnd, "ax", @progbits
.globl BoardShopGreetingEnd
BoardShopGreetingEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0x38($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0x38($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80030BA8 BoardShopListBoards
# WHAT IT DOES: Lists the boards that are for sale.
# HOW: Of each kind the lowest level the player does not own, then the special boards the shop has got and he has not.
# Entry: the list, room for 12. Exit: how many there are.
.section .text.BoardShopListBoards, "ax", @progbits
.globl BoardShopListBoards
BoardShopListBoards:
    addu $t0, $zero, $zero
    li $a2, 0xB
    addiu $v0, $a0, 0xB
1:
    sb $zero, 0x0($v0)
    addiu $a2, $a2, -0x1
    bgez $a2, 1b
     addiu $v0, $v0, -0x1
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
2:
    addu $a1, $zero, $zero
    addu $t1, $t0, $a0
3:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v1, $a3, $a1
    addu $v0, $v0, $v1
    lbu $v0, 0x30($v0)
    bnel $v0, $zero, 4f
     addiu $a1, $a1, 0x1
    sb $v1, 0x0($t1)
    j 5f
     addiu $t0, $t0, 0x1
4:
    slti $v0, $a1, 0x3
    bne $v0, $zero, 3b
     nop
5:
    addiu $a2, $a2, 0x1
    slti $v0, $a2, 0x3
    bne $v0, $zero, 2b
     addiu $a3, $a3, 0x3
    addu $a2, $zero, $zero
    addu $a0, $t0, $a0
6:
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    addu $v0, $v1, $a2
    lbu $a1, 0x42($v0)
    andi $v0, $a1, 0xFF
    beq $v0, $zero, 7f
     addiu $a2, $a2, 0x1
    addu $v0, $v1, $v0
    lbu $v0, 0x30($v0)
    bne $v0, $zero, 7f
     nop
    sb $a1, 0x0($a0)
    addiu $a0, $a0, 0x1
    addiu $t0, $t0, 0x1
7:
    slti $v0, $a2, 0x9
    bne $v0, $zero, 6b
     nop
    jr $ra
     andi $v0, $t0, 0xFF
