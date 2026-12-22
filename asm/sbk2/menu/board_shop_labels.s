# The signs in the board shop: the arrows beside the row, the name and the
# level of the board under the cursor, and the question at the end.

.set noreorder
.set noat
.set nomacro

# @routine 8002FA9C BoardShopArrowsStart
# WHAT IT DOES: Makes the two arrows beside the row of boards.
# HOW: Loads the sheet and places both.
# Entry: the task. Exit: nothing.
.section .text.BoardShopArrowsStart, "ax", @progbits
.globl BoardShopArrowsStart
BoardShopArrowsStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    ori $a2, $zero, 0x8A08
    sw $ra, 0x18($sp)
    jal LoadPacked
     sw $s0, 0x10($sp)
    lui $a0, %hi(BoardShopArrowsEnd)
    addiu $a0, $a0, %lo(BoardShopArrowsEnd)
    jal TaskSetEnd
     addu $s0, $v0, $zero
    addu $a0, $zero, $zero
    li $a3, -0x18
    li $a2, 0xFF
    addu $v1, $s1, $zero
    li $a1, -0x40
1:
    sh $a1, 0x0($v1)
    sh $a3, 0x2($v1)
    sh $a0, 0x8($v1)
    sw $s0, 0x4($v1)
    sh $a2, 0xA($v1)
    sb $zero, 0xD($v1)
    sb $zero, 0xC($v1)
    addiu $v1, $v1, 0x10
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x2
    bne $v0, $zero, 1b
     addiu $a1, $a1, 0x60
    lui $a0, %hi(BoardShopArrowsDraw)
    addiu $a0, $a0, %lo(BoardShopArrowsDraw)
    jal TaskSetStep
     sb $zero, 0x20($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8002FB40 BoardShopArrowsDraw
# WHAT IT DOES: Draws the arrows, which fade out and in while there is a board on that side to choose.
# HOW: With three or more for sale both do; with two only the one on the side of the other board. The blink counts 32 frames.
# Entry: the task. Exit: nothing.
.section .text.BoardShopArrowsDraw, "ax", @progbits
.globl BoardShopArrowsDraw
BoardShopArrowsDraw:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $a2, $v0, $zero
    lbu $a1, 0x5C5($a2)
    sltu $v0, $zero, $a1
    sltiu $v1, $a1, 0x4
    and $v0, $v0, $v1
    beq $v0, $zero, 11f
     li $v0, 0x1
    bne $a1, $v0, 7f
     li $v0, 0xFF
    lbu $v0, 0x20($s0)
    addiu $v1, $v0, 0x1
    sb $v1, 0x20($s0)
    lbu $a0, 0x5C9($a2)
    sltiu $v0, $a0, 0x3
    bne $v0, $zero, 3f
     li $v0, 0x2
    andi $v0, $v1, 0xFF
    sltiu $v0, $v0, 0x11
    beq $v0, $zero, 1f
     nop
    lhu $v0, 0xA($s0)
    lhu $v1, 0x1A($s0)
    addiu $v0, $v0, -0x8
    j 2f
     addiu $v1, $v1, -0x8
1:
    lhu $v0, 0xA($s0)
    lhu $v1, 0x1A($s0)
    addiu $v0, $v0, 0x8
    addiu $v1, $v1, 0x8
2:
    sh $v0, 0xA($s0)
    j 9f
     sh $v1, 0x1A($s0)
3:
    bne $a0, $v0, 7f
     li $v0, 0xFF
    andi $v0, $v1, 0xFF
    sltiu $v0, $v0, 0x11
    beq $v0, $zero, 5f
     nop
    lb $v0, 0x5C8($a2)
    bne $v0, $a1, 4f
     li $v1, 0xFF
    lhu $v0, 0xA($s0)
    sh $v1, 0x1A($s0)
    addiu $v0, $v0, -0x8
    j 9f
     sh $v0, 0xA($s0)
4:
    lhu $v0, 0x1A($s0)
    sh $v1, 0xA($s0)
    j 8f
     addiu $v0, $v0, -0x8
5:
    lb $v0, 0x5C8($a2)
    bne $v0, $a1, 6f
     li $v1, 0xFF
    lhu $v0, 0xA($s0)
    sh $v1, 0x1A($s0)
    addiu $v0, $v0, 0x8
    j 9f
     sh $v0, 0xA($s0)
6:
    lhu $v0, 0x1A($s0)
    sh $v1, 0xA($s0)
    j 8f
     addiu $v0, $v0, 0x8
7:
    sb $zero, 0x20($s0)
    sh $v0, 0xA($s0)
8:
    sh $v0, 0x1A($s0)
9:
    lbu $v0, 0x20($s0)
    addu $s1, $zero, $zero
    andi $v0, $v0, 0x1F
    sb $v0, 0x20($s0)
10:
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x2
    bne $v0, $zero, 10b
     addiu $s0, $s0, 0x10
11:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8002FCA8 BoardShopArrowsEnd
# WHAT IT DOES: Gives back the file the arrows used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.BoardShopArrowsEnd, "ax", @progbits
.globl BoardShopArrowsEnd
BoardShopArrowsEnd:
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

# @routine 8002FCD4 BoardShopNameStart
# WHAT IT DOES: Makes the name of the board under the cursor.
# HOW: The common boards share one name for each kind; the special ones have their own, set in the middle by their width.
# Entry: the task. Exit: nothing.
.section .text.BoardShopNameStart, "ax", @progbits
.globl BoardShopNameStart
BoardShopNameStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    addu $s1, $v0, $zero
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    jal LoadPacked
     ori $a2, $zero, 0x8A08
    lui $a0, %hi(BoardShopNameEnd)
    addiu $a0, $a0, %lo(BoardShopNameEnd)
    jal TaskSetEnd
     addu $s2, $v0, $zero
    li $v0, -0x18
    sh $v0, 0x2($s0)
    lb $v0, 0x5C8($s1)
    addu $v0, $s1, $v0
    lbu $a1, 0x5CA($v0)
    andi $v1, $a1, 0xFF
    sltiu $v0, $v1, 0x9
    beq $v0, $zero, 1f
     li $v0, -0x30
    sh $v0, 0x0($s0)
    lb $v0, 0x5C8($s1)
    addu $v0, $s1, $v0
    lbu $v1, 0x5CA($v0)
    lui $v0, 0xAAAA                      # 0xAAAAAAAB
    ori $v0, $v0, 0xAAAB
    multu $v1, $v0
    mfhi $a3
    srl $v0, $a3, 1
    andi $v0, $v0, 0xFF
    addiu $v0, $v0, 0x1D
    j 2f
     sh $v0, 0x8($s0)
1:
    sll $v0, $v1, 1
    lui $v1, %hi(D_8008F0B2)
    addu $v1, $v1, $v0
    lhu $v1, %lo(D_8008F0B2)($v1)
    lui $a0, %hi(D_8008F0C6)
    addu $a0, $a0, $v0
    lhu $a0, %lo(D_8008F0C6)($a0)
    addiu $v0, $a1, 0x23
    sh $v0, 0x8($s0)
    li $v0, 0x120
    addiu $v1, $v1, 0x18
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    subu $v0, $v0, $v1
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    subu $v0, $v0, $a0
    addiu $v0, $v0, -0x96
    sh $v0, 0x0($s0)
2:
    lui $a0, %hi(BoardShopNameDraw)
    addiu $a0, $a0, %lo(BoardShopNameDraw)
    li $v0, 0xFF
    sh $v0, 0xA($s0)
    sb $zero, 0xC($s0)
    sb $zero, 0xD($s0)
    jal TaskSetStep
     sw $s2, 0x4($s0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8002FDFC BoardShopNameDraw
# WHAT IT DOES: Draws the name of the board under the cursor, unless it is sold or the row slides.
# HOW: Places it as BoardShopNameStart does; once the board is picked the name flashes in every other frame.
# Entry: the task. Exit: nothing.
.section .text.BoardShopNameDraw, "ax", @progbits
.globl BoardShopNameDraw
BoardShopNameDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a2, $v0, $zero
    lb $v0, 0x5C8($a2)
    addu $v0, $a2, $v0
    lbu $a1, 0x5CA($v0)
    andi $v0, $a1, 0xFF
    sltiu $v0, $v0, 0x80
    beq $v0, $zero, 5f
     nop
    lbu $v0, 0x5C5($a2)
    sltu $v1, $zero, $v0
    xori $v0, $v0, 0x2
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    beq $v1, $zero, 5f
     andi $a1, $a1, 0x1F
    andi $v1, $a1, 0xFF
    sltiu $v0, $v1, 0x9
    beq $v0, $zero, 1f
     sll $v0, $v1, 1
    lui $v0, 0xAAAA                      # 0xAAAAAAAB
    ori $v0, $v0, 0xAAAB
    multu $v1, $v0
    li $v0, -0x30
    sh $v0, 0x0($s0)
    mfhi $t0
    srl $v0, $t0, 1
    andi $v0, $v0, 0xFF
    addiu $v0, $v0, 0x1D
    j 2f
     sh $v0, 0x8($s0)
1:
    lui $v1, %hi(D_8008F0B2)
    addu $v1, $v1, $v0
    lhu $v1, %lo(D_8008F0B2)($v1)
    lui $a0, %hi(D_8008F0C6)
    addu $a0, $a0, $v0
    lhu $a0, %lo(D_8008F0C6)($a0)
    addiu $v0, $a1, 0x23
    sh $v0, 0x8($s0)
    li $v0, 0x120
    addiu $v1, $v1, 0x18
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    subu $v0, $v0, $v1
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    subu $v0, $v0, $a0
    addiu $v0, $v0, -0x96
    sh $v0, 0x0($s0)
2:
    lbu $v1, 0x5C5($a2)
    li $v0, 0x3
    bne $v1, $v0, 4f
     li $a0, 0x8
    lhu $v0, 0x5C0($a2)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 3f
     li $v0, 0xFF
    j 4f
     sb $v0, 0xD($s0)
3:
    sb $zero, 0xD($s0)
    li $a0, 0x8
4:
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s0, $zero
5:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002FF28 BoardShopNameEnd
# WHAT IT DOES: Gives back the file the name used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.BoardShopNameEnd, "ax", @progbits
.globl BoardShopNameEnd
BoardShopNameEnd:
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

# @routine 8002FF54 BoardShopLevelStart
# WHAT IT DOES: Makes the level of the board under the cursor.
# HOW: Level 1 to 3 stands right of the kind; the special boards have one word instead, right of their name.
# Entry: the task. Exit: nothing.
.section .text.BoardShopLevelStart, "ax", @progbits
.globl BoardShopLevelStart
BoardShopLevelStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    addu $s0, $v0, $zero
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    jal LoadPacked
     ori $a2, $zero, 0x8A08
    lui $a0, %hi(BoardShopLevelEnd)
    addiu $a0, $a0, %lo(BoardShopLevelEnd)
    jal TaskSetEnd
     addu $s2, $v0, $zero
    li $v0, -0x18
    sh $v0, 0x2($s1)
    lb $v0, 0x5C8($s0)
    addu $s0, $s0, $v0
    lbu $a0, 0x5CA($s0)
    sltiu $v0, $a0, 0x9
    beq $v0, $zero, 1f
     sll $v0, $a0, 1
    lui $v0, 0xAAAA                      # 0xAAAAAAAB
    ori $v0, $v0, 0xAAAB
    multu $a0, $v0
    li $v0, 0x12
    sh $v0, 0x0($s1)
    mfhi $a3
    srl $v1, $a3, 1
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    subu $v0, $a0, $v0
    andi $v0, $v0, 0xFF
    addiu $v0, $v0, 0x24
    j 2f
     sh $v0, 0x8($s1)
1:
    lui $a0, %hi(D_8008F0B2)
    addu $a0, $a0, $v0
    lhu $a0, %lo(D_8008F0B2)($a0)
    li $v0, 0x35
    sh $v0, 0x8($s1)
    li $v0, 0x120
    addiu $v1, $a0, 0x18
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    subu $v0, $v0, $v1
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    addu $a0, $a0, $v0
    addiu $a0, $a0, -0x96
    sh $a0, 0x0($s1)
2:
    lui $a0, %hi(BoardShopLevelDraw)
    addiu $a0, $a0, %lo(BoardShopLevelDraw)
    li $v0, 0xFF
    sh $v0, 0xA($s1)
    sb $zero, 0xC($s1)
    sb $zero, 0xD($s1)
    jal TaskSetStep
     sw $s2, 0x4($s1)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003006C BoardShopLevelDraw
# WHAT IT DOES: Draws the level of the board under the cursor, unless it is sold or the row slides.
# HOW: Places it as BoardShopLevelStart does; once the board is picked it flashes in every other frame.
# Entry: the task. Exit: nothing.
.section .text.BoardShopLevelDraw, "ax", @progbits
.globl BoardShopLevelDraw
BoardShopLevelDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a1, $v0, $zero
    lb $v0, 0x5C8($a1)
    addu $v0, $a1, $v0
    lbu $a2, 0x5CA($v0)
    andi $a0, $a2, 0xFF
    sltiu $v0, $a0, 0x80
    beq $v0, $zero, 5f
     nop
    lbu $v0, 0x5C5($a1)
    sltu $v1, $zero, $v0
    xori $v0, $v0, 0x2
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    beq $v1, $zero, 5f
     sltiu $v0, $a0, 0x9
    beq $v0, $zero, 1f
     andi $v1, $a2, 0x1F
    lui $v0, 0xAAAA                      # 0xAAAAAAAB
    ori $v0, $v0, 0xAAAB
    multu $v1, $v0
    li $v0, 0x12
    sh $v0, 0x0($s0)
    mfhi $t0
    srl $a0, $t0, 1
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    subu $v1, $v1, $v0
    andi $v1, $v1, 0xFF
    addiu $v1, $v1, 0x24
    j 2f
     sh $v1, 0x8($s0)
1:
    sll $v0, $a0, 1
    lui $a0, %hi(D_8008F0B2)
    addu $a0, $a0, $v0
    lhu $a0, %lo(D_8008F0B2)($a0)
    li $v0, 0x35
    sh $v0, 0x8($s0)
    li $v0, 0x120
    addiu $v1, $a0, 0x18
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    subu $v0, $v0, $v1
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    addu $a0, $a0, $v0
    addiu $a0, $a0, -0x96
    sh $a0, 0x0($s0)
2:
    lbu $v1, 0x5C5($a1)
    li $v0, 0x3
    bne $v1, $v0, 4f
     li $a0, 0x8
    lhu $v0, 0x5C0($a1)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 3f
     li $v0, 0xFF
    j 4f
     sb $v0, 0xD($s0)
3:
    sb $zero, 0xD($s0)
    li $a0, 0x8
4:
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s0, $zero
5:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80030194 BoardShopLevelEnd
# WHAT IT DOES: Gives back the file the level used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.BoardShopLevelEnd, "ax", @progbits
.globl BoardShopLevelEnd
BoardShopLevelEnd:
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

# @routine 800301C0 BoardShopQuestionStart
# WHAT IT DOES: Makes the sign that asks whether to buy the board.
# HOW: Loads its sheet and places it.
# Entry: the task. Exit: nothing.
.section .text.BoardShopQuestionStart, "ax", @progbits
.globl BoardShopQuestionStart
BoardShopQuestionStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x5E30
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5280
    li $a2, 0x1B48
    sw $ra, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    lui $a0, %hi(BoardShopQuestionEnd)
    addiu $a0, $a0, %lo(BoardShopQuestionEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a0, %hi(BoardShopQuestionDraw)
    addiu $a0, $a0, %lo(BoardShopQuestionDraw)
    li $v0, -0x2C
    sh $v0, 0x0($s0)
    li $v0, -0x14
    sh $v0, 0x2($s0)
    li $v0, 0xD
    sh $v0, 0x8($s0)
    jal TaskSetStep
     sw $s1, 0x4($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80030238 BoardShopQuestionDraw
# WHAT IT DOES: Draws the sign that asks whether to buy the board, while the shop asks.
# HOW: Looks at the shop's state.
# Entry: the task. Exit: nothing.
.section .text.BoardShopQuestionDraw, "ax", @progbits
.globl BoardShopQuestionDraw
BoardShopQuestionDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x5C5($v0)
    li $v0, 0x4
    bne $v1, $v0, 1f
     li $a0, 0x8
    li $a1, 0x7
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80030280 BoardShopQuestionEnd
# WHAT IT DOES: Gives back the file the sign used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.BoardShopQuestionEnd, "ax", @progbits
.globl BoardShopQuestionEnd
BoardShopQuestionEnd:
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
