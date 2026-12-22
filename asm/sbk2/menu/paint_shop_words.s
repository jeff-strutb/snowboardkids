# What the paint shop's keeper says, and the window it stands in.

.set noreorder
.set noat
.set nomacro

# @routine 80032F90 PaintShopWordsStart
# WHAT IT DOES: Makes the line for the shopkeeper's words.
# HOW: Loads the font and sets the first text.
# Entry: the task. Exit: nothing.
.section .text.PaintShopWordsStart, "ax", @progbits
.globl PaintShopWordsStart
PaintShopWordsStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    li $a0, 0x1
    sw $ra, 0x18($sp)
    jal LettersLoad
     sw $s1, 0x14($sp)
    lui $a0, %hi(PaintShopWordsEnd)
    addiu $a0, $a0, %lo(PaintShopWordsEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $v1, %hi(paint_shop_word_places)
    lhu $v1, %lo(paint_shop_word_places)($v1)
    lui $a0, %hi(PaintShopWordsDraw)
    addiu $a0, $a0, %lo(PaintShopWordsDraw)
    li $v0, -0x60
    sh $v0, 0x2($s0)
    lui $v0, %hi(paint_shop_first_words)
    addiu $v0, $v0, %lo(paint_shop_first_words)
    sw $v0, 0x4($s0)
    li $v0, 0xFF
    sh $v0, 0xC($s0)
    sh $v0, 0xE($s0)
    li $v0, 0x5
    sw $s1, 0x8($s0)
    sb $v0, 0x10($s0)
    jal TaskSetStep
     sh $v1, 0x0($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80033014 PaintShopWordsDraw
# WHAT IT DOES: Draws the shopkeeper's words, if there are any.
# HOW: The scene says which; each has a place of its own to begin.
# Entry: the task. Exit: nothing.
.section .text.PaintShopWordsDraw, "ax", @progbits
.globl PaintShopWordsDraw
PaintShopWordsDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $v1, $v0, $zero
    lbu $v0, 0x7A4($v1)
    beq $v0, $zero, 1f
     sll $v0, $v0, 1
    lui $at, %hi(D_8008F20A)
    addu $at, $at, $v0
    lhu $v0, %lo(D_8008F20A)($at)
    sh $v0, 0x0($s0)
    lbu $v0, 0x7A4($v1)
    li $a0, 0x9
    li $a1, 0x7
    sll $v0, $v0, 2
    lui $at, %hi(D_8008F200)
    addu $at, $at, $v0
    lw $v0, %lo(D_8008F200)($at)
    lui $a2, %hi(LettersDrawLine)
    addiu $a2, $a2, %lo(LettersDrawLine)
    addu $a3, $s0, $zero
    jal DrawAdd
     sw $v0, 0x4($s0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80033088 PaintShopWordsEnd
# WHAT IT DOES: Gives back the file the words used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.PaintShopWordsEnd, "ax", @progbits
.globl PaintShopWordsEnd
PaintShopWordsEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x8($s0)
    sw $v0, 0x8($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800330B4 PaintShopWindowStart
# WHAT IT DOES: Makes the window round the shopkeeper's words.
# HOW: Four pieces, two by two.
# Entry: the task. Exit: nothing.
.section .text.PaintShopWindowStart, "ax", @progbits
.globl PaintShopWindowStart
PaintShopWindowStart:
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
    lui $a0, %hi(PaintShopWindowEnd)
    addiu $a0, $a0, %lo(PaintShopWindowEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    addu $v1, $zero, $zero
    li $a2, -0x80
    li $a1, 0xFF
    li $a0, 0x1
1:
    andi $v0, $v1, 0x1
    beql $v0, $zero, 2f
     sh $zero, 0x0($s0)
    sh $a2, 0x0($s0)
2:
    srl $v0, $v1, 31
    addu $v0, $v1, $v0
    sra $v0, $v0, 1
    sll $v0, $v0, 4
    addiu $v0, $v0, -0x66
    sh $v0, 0x2($s0)
    sw $s1, 0x4($s0)
    sh $v1, 0x8($s0)
    sh $a1, 0xA($s0)
    sb $zero, 0xD($s0)
    sb $a0, 0xC($s0)
    addiu $v1, $v1, 0x1
    slti $v0, $v1, 0x4
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x10
    lui $a0, %hi(PaintShopWindowDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PaintShopWindowDraw)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003316C PaintShopWindowDraw
# WHAT IT DOES: Draws the window while the shopkeeper has words to show.
# HOW: Behind the words.
# Entry: the task. Exit: nothing.
.section .text.PaintShopWindowDraw, "ax", @progbits
.globl PaintShopWindowDraw
PaintShopWindowDraw:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lbu $v0, 0x7A4($v0)
    beq $v0, $zero, 2f
     addu $s1, $zero, $zero
1:
    li $a0, 0x9
    li $a1, 0x1
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x4
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x10
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800331CC PaintShopWindowEnd
# WHAT IT DOES: Gives back the file the window used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.PaintShopWindowEnd, "ax", @progbits
.globl PaintShopWindowEnd
PaintShopWindowEnd:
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
