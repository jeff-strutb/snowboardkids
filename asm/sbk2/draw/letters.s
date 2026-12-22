# The game's own letters: writing a line of them, all of it or only its first
# letters, and drawing one letter by hand.
#
# A text is a list of 16 bit numbers. The low 12 bits are the letter's picture
# in the sheet and the high 4 its width, 0 standing for 12 dots. The numbers
# from 0xFFF0 on are commands.

.set noreorder
.set noat
.set nomacro

# @routine 80035260 LettersWrite
# WHAT IT DOES: Writes a text.
# HOW: Makes a sprite for each letter in the frame's memory and puts it in the draw queue. When there is
#      no memory left the letter is missing but keeps its place.
# Entry: the letters, the text, the place, brightness, alpha, palette (0 lets the text choose), the draw
#        queue's layer and priority. Exit: nothing.
.section .text.LettersWrite, "ax", @progbits
.globl LettersWrite
LettersWrite:
    addiu $sp, $sp, -0x60
    sw $s7, 0x54($sp)
    lbu $s7, 0x7B($sp)
    lbu $t0, 0x73($sp)
    sw $s1, 0x3C($sp)
    addu $s1, $a1, $zero
    sw $ra, 0x5C($sp)
    sw $fp, 0x58($sp)
    sw $s6, 0x50($sp)
    sw $s5, 0x4C($sp)
    sw $s4, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s2, 0x40($sp)
    sw $s0, 0x38($sp)
    sw $a0, 0x14($sp)
    lhu $s3, 0x0($s1)
    sb $t0, 0x1F($sp)
    lbu $t0, 0x77($sp)
    addu $fp, $a2, $zero
    addu $s2, $fp, $zero
    sb $t0, 0x27($sp)
    lbu $t0, 0x7F($sp)
    addu $s5, $a3, $zero
    ori $v0, $zero, 0xFFFF
    sb $t0, 0x2F($sp)
    lbu $t0, 0x83($sp)
    andi $s6, $s7, 0xFF
    andi $v1, $s3, 0xFFFF
    beq $v1, $v0, 9f
     sb $t0, 0x37($sp)
    andi $a0, $s3, 0xFFFF
1:
    ori $v0, $zero, 0xFFFD
    bne $a0, $v0, 2f
     xori $v1, $a0, 0xFFFE
    addu $s2, $fp, $zero
    j 7f
     addiu $s5, $s5, 0x10
2:
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0xFFFB
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 3f
     ori $t0, $zero, 0xFFFE
    j 7f
     addiu $s2, $s2, 0x4
3:
    ori $v0, $zero, 0xFFFC
    bnel $a0, $v0, 4f
     ori $v0, $zero, 0xFFF0
    bne $s7, $zero, 7f
     addiu $s1, $s1, 0x2
    lhu $s6, 0x0($s1)
    j 8f
     addiu $s1, $s1, 0x2
4:
    bne $a0, $v0, 5f
     ori $v0, $zero, 0xFFF1
    j 7f
     addiu $s1, $s1, 0x6
5:
    beq $a0, $v0, 7f
     srl $v0, $s3, 12
    bne $v0, $zero, 6f
     addu $s4, $v0, $zero
    li $s4, 0xC
6:
    jal NodeAllocAny
     li $a0, 0x10
    addu $s0, $v0, $zero
    beql $s0, $zero, 7f
     addu $s2, $s2, $s4
    jal PrizePanelClear
     addu $a0, $s0, $zero
    lbu $t0, 0x27($sp)
    lbu $a0, 0x2F($sp)
    sb $t0, 0xE($s0)
    lbu $t0, 0x1F($sp)
    sh $t0, 0xA($s0)
    lw $t0, 0x14($sp)
    addiu $v0, $s6, 0x1
    sb $v0, 0xD($s0)
    andi $v0, $s3, 0xFFF
    sh $s2, 0x0($s0)
    sh $s5, 0x2($s0)
    sh $v0, 0x8($s0)
    sw $t0, 0x4($s0)
    lbu $a1, 0x37($sp)
    lui $a2, %hi(SheetSpriteDrawFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawFaded)
    jal DrawAdd
     addu $a3, $s0, $zero
    addu $s2, $s2, $s4
7:
    addiu $s1, $s1, 0x2
8:
    lhu $s3, 0x0($s1)
    ori $v0, $zero, 0xFFFF
    andi $v1, $s3, 0xFFFF
    bne $v1, $v0, 1b
     andi $a0, $s3, 0xFFFF
9:
    lw $ra, 0x5C($sp)
    lw $fp, 0x58($sp)
    lw $s7, 0x54($sp)
    lw $s6, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 80035408 LettersDrawLine
# WHAT IT DOES: Draws a line of the draw queue.
# HOW: Reads the text as LettersWrite does and draws every letter at once.
# Entry: the line. Exit: nothing.
.section .text.LettersDrawLine, "ax", @progbits
.globl LettersDrawLine
LettersDrawLine:
    addiu $sp, $sp, -0x40
    sw $s3, 0x2C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lw $s1, 0x4($s3)
    lhu $s2, 0x0($s3)
    lhu $s4, 0x2($s3)
    lhu $a2, 0x0($s1)
    lbu $s5, 0x10($s3)
    ori $v0, $zero, 0xFFFF
    andi $v1, $a2, 0xFFFF
    beq $v1, $v0, 9f
     ori $s6, $zero, 0xFFFE
    andi $a0, $a2, 0xFFFF
1:
    ori $v0, $zero, 0xFFFD
    bne $a0, $v0, 2f
     xori $v1, $a0, 0xFFFE
    lhu $s2, 0x0($s3)
    j 7f
     addiu $s4, $s4, 0x10
2:
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0xFFFB
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 3f
     ori $v0, $zero, 0xFFFC
    j 7f
     addiu $s2, $s2, 0x4
3:
    bne $a0, $v0, 4f
     ori $v0, $zero, 0xFFF0
    lbu $v0, 0x10($s3)
    bne $v0, $zero, 7f
     addiu $s1, $s1, 0x2
    lhu $s5, 0x0($s1)
    j 8f
     addiu $s1, $s1, 0x2
4:
    bne $a0, $v0, 5f
     ori $v0, $zero, 0xFFF1
    j 7f
     addiu $s1, $s1, 0x6
5:
    beq $a0, $v0, 7f
     srl $v0, $a2, 12
    bne $v0, $zero, 6f
     addu $s0, $v0, $zero
    li $s0, 0xC
6:
    lhu $a3, 0xC($s3)
    lhu $v0, 0xE($s3)
    sll $a0, $s2, 16
    addu $s2, $s2, $s0
    sll $a1, $s4, 16
    sra $a0, $a0, 16
    sw $s5, 0x14($sp)
    sw $v0, 0x10($sp)
    lw $v0, 0x8($s3)
    sra $a1, $a1, 16
    andi $a2, $a2, 0xFFF
    jal LettersDrawOne
     sw $v0, 0x18($sp)
7:
    addiu $s1, $s1, 0x2
8:
    lhu $a2, 0x0($s1)
    ori $v0, $zero, 0xFFFF
    andi $v1, $a2, 0xFFFF
    bne $v1, $v0, 1b
     andi $a0, $a2, 0xFFFF
9:
    lw $ra, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80035548 LettersDrawLineStart
# WHAT IT DOES: Draws the start of a line of the draw queue, for text that appears bit by bit.
# HOW: As LettersDrawLine, but stops after the line's limit, which counts the text's numbers and not its
#      letters.
# Entry: the line. Exit: nothing.
.section .text.LettersDrawLineStart, "ax", @progbits
.globl LettersDrawLineStart
LettersDrawLineStart:
    addiu $sp, $sp, -0x48
    sw $s3, 0x2C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lw $s1, 0x4($s3)
    lhu $s2, 0x0($s3)
    lhu $s5, 0x2($s3)
    lhu $a2, 0x0($s1)
    lbu $s6, 0x10($s3)
    ori $v0, $zero, 0xFFFF
    andi $v1, $a2, 0xFFFF
    beq $v1, $v0, 9f
     addu $s4, $zero, $zero
    ori $s7, $zero, 0xFFFE
1:
    lbu $v1, 0x11($s3)
    andi $v0, $s4, 0xFF
    sltu $v0, $v0, $v1
    beq $v0, $zero, 9f
     andi $a0, $a2, 0xFFFF
    ori $v0, $zero, 0xFFFD
    bne $a0, $v0, 2f
     xori $v1, $a0, 0xFFFE
    lhu $s2, 0x0($s3)
    j 7f
     addiu $s5, $s5, 0x10
2:
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0xFFFB
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 3f
     ori $v0, $zero, 0xFFFC
    j 7f
     addiu $s2, $s2, 0x4
3:
    bne $a0, $v0, 4f
     ori $v0, $zero, 0xFFF0
    lbu $v0, 0x10($s3)
    addiu $s1, $s1, 0x2
    bne $v0, $zero, 7f
     addiu $s4, $s4, 0x1
    lhu $s6, 0x0($s1)
    j 8f
     addiu $s1, $s1, 0x2
4:
    bne $a0, $v0, 5f
     ori $v0, $zero, 0xFFF1
    addiu $s1, $s1, 0x6
    j 7f
     addiu $s4, $s4, 0x3
5:
    beq $a0, $v0, 7f
     srl $v0, $a2, 12
    bne $v0, $zero, 6f
     addu $s0, $v0, $zero
    li $s0, 0xC
6:
    lhu $a3, 0xC($s3)
    lhu $v0, 0xE($s3)
    sll $a0, $s2, 16
    addu $s2, $s2, $s0
    sll $a1, $s5, 16
    sra $a0, $a0, 16
    sw $s6, 0x14($sp)
    sw $v0, 0x10($sp)
    lw $v0, 0x8($s3)
    sra $a1, $a1, 16
    andi $a2, $a2, 0xFFF
    jal LettersDrawOne
     sw $v0, 0x18($sp)
7:
    addiu $s1, $s1, 0x2
8:
    lhu $a2, 0x0($s1)
    ori $v0, $zero, 0xFFFF
    andi $v1, $a2, 0xFFFF
    bne $v1, $v0, 1b
     addiu $s4, $s4, 0x1
9:
    lw $ra, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 800356AC LettersWriteStart
# WHAT IT DOES: Writes the start of a text; nothing is known to reach it.
# HOW: As LettersWrite with the limit of LettersDrawLineStart.
# Entry: the letters, the text, the place, brightness, alpha, palette, the limit, the draw queue's layer
#        and priority. Exit: nothing.
.section .text.LettersWriteStart, "ax", @progbits
.globl LettersWriteStart
LettersWriteStart:
    addiu $sp, $sp, -0x70
    sw $s2, 0x50($sp)
    sh $a2, 0x1E($sp)
    lhu $s2, 0x1E($sp)
    sw $fp, 0x68($sp)
    lbu $fp, 0x8B($sp)
    lbu $t0, 0x83($sp)
    sw $s1, 0x4C($sp)
    addu $s1, $a1, $zero
    sw $ra, 0x6C($sp)
    sw $s7, 0x64($sp)
    sw $s6, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s4, 0x58($sp)
    sw $s3, 0x54($sp)
    sw $s0, 0x48($sp)
    sw $a0, 0x14($sp)
    lhu $s3, 0x0($s1)
    sb $t0, 0x27($sp)
    lbu $t0, 0x87($sp)
    sb $t0, 0x2F($sp)
    lbu $t0, 0x8F($sp)
    addu $s6, $a3, $zero
    sb $t0, 0x37($sp)
    lbu $t0, 0x93($sp)
    addu $s4, $zero, $zero
    ori $v0, $zero, 0xFFFF
    sb $t0, 0x3F($sp)
    lbu $t0, 0x97($sp)
    andi $s7, $fp, 0xFF
    andi $v1, $s3, 0xFFFF
    beq $v1, $v0, 9f
     sb $t0, 0x47($sp)
1:
    lbu $t0, 0x37($sp)
    andi $v0, $s4, 0xFF
    sltu $v0, $v0, $t0
    beq $v0, $zero, 9f
     andi $a0, $s3, 0xFFFF
    ori $v0, $zero, 0xFFFD
    bne $a0, $v0, 2f
     xori $v1, $a0, 0xFFFE
    lhu $s2, 0x1E($sp)
    j 7f
     addiu $s6, $s6, 0x10
2:
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0xFFFB
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 3f
     ori $t0, $zero, 0xFFFE
    j 7f
     addiu $s2, $s2, 0x4
3:
    ori $v0, $zero, 0xFFFC
    bnel $a0, $v0, 4f
     ori $v0, $zero, 0xFFF0
    addiu $s1, $s1, 0x2
    bne $fp, $zero, 7f
     addiu $s4, $s4, 0x1
    lhu $s7, 0x0($s1)
    j 8f
     addiu $s1, $s1, 0x2
4:
    bne $a0, $v0, 5f
     ori $v0, $zero, 0xFFF1
    addiu $s1, $s1, 0x6
    j 7f
     addiu $s4, $s4, 0x3
5:
    beq $a0, $v0, 7f
     srl $v0, $s3, 12
    bne $v0, $zero, 6f
     addu $s5, $v0, $zero
    li $s5, 0xC
6:
    jal NodeAllocAny
     li $a0, 0x10
    addu $s0, $v0, $zero
    beql $s0, $zero, 7f
     addu $s2, $s2, $s5
    jal PrizePanelClear
     addu $a0, $s0, $zero
    lbu $t0, 0x2F($sp)
    lbu $a0, 0x3F($sp)
    sb $t0, 0xE($s0)
    lbu $t0, 0x27($sp)
    sh $t0, 0xA($s0)
    lw $t0, 0x14($sp)
    addiu $v0, $s7, 0x1
    sb $v0, 0xD($s0)
    andi $v0, $s3, 0xFFF
    sh $s2, 0x0($s0)
    sh $s6, 0x2($s0)
    sh $v0, 0x8($s0)
    sw $t0, 0x4($s0)
    lbu $a1, 0x47($sp)
    lui $a2, %hi(SheetSpriteDrawFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawFaded)
    jal DrawAdd
     addu $a3, $s0, $zero
    addu $s2, $s2, $s5
7:
    addiu $s1, $s1, 0x2
8:
    lhu $s3, 0x0($s1)
    ori $v0, $zero, 0xFFFF
    andi $v1, $s3, 0xFFFF
    bne $v1, $v0, 1b
     addiu $s4, $s4, 0x1
9:
    lw $ra, 0x6C($sp)
    lw $fp, 0x68($sp)
    lw $s7, 0x64($sp)
    lw $s6, 0x60($sp)
    lw $s5, 0x5C($sp)
    lw $s4, 0x58($sp)
    lw $s3, 0x54($sp)
    lw $s2, 0x50($sp)
    lw $s1, 0x4C($sp)
    lw $s0, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80035878 LettersDrawOne
# WHAT IT DOES: Draws one letter.
# HOW: A rectangle in the letter's own size, lit and let through by the primitive colour. It is left out
#      when it starts right of or below the view; one that starts left of or above the view is not cut.
#      The palette and the texture are loaded only when they are not the ones loaded last. After it the
#      drawing is set up for plain sprites again.
# Entry: the place from the view's middle, the picture, brightness, alpha, palette, the letters.
# Exit: nothing.
.section .text.LettersDrawOne, "ax", @progbits
.globl LettersDrawOne
LettersDrawOne:
    addiu $sp, $sp, -0x8
    lw $t3, 0x20($sp)
    lw $t4, 0x18($sp)
    lui $v1, %hi(clip_middle_x)
    lhu $v1, %lo(clip_middle_x)($v1)
    lhu $t5, 0x1E($sp)
    andi $a2, $a2, 0xFFFF
    sll $a2, $a2, 4
    sw $s0, 0x0($sp)
    lw $v0, 0x4($t3)
    addiu $t1, $t3, 0x8
    addu $v1, $v1, $a0
    addu $t9, $v1, $zero
    sll $v0, $v0, 4
    addu $t6, $t1, $v0
    lui $v0, %hi(clip_middle_y)
    lhu $v0, %lo(clip_middle_y)($v0)
    addu $t1, $t1, $a2
    lhu $a0, 0x8($t1)
    addu $a1, $v0, $a1
    lhu $v0, 0x6($t1)
    addu $s0, $a1, $zero
    addu $t0, $a1, $a0
    addu $t8, $t0, $zero
    addu $a2, $v1, $v0
    lui $v0, %hi(clip_right)
    lh $v0, %lo(clip_right)($v0)
    sll $v1, $v1, 16
    sra $a0, $v1, 16
    slt $v0, $v0, $a0
    bne $v0, $zero, 6f
     addu $t7, $a2, $zero
    lui $v0, %hi(clip_bottom)
    lh $v0, %lo(clip_bottom)($v0)
    sll $v1, $a1, 16
    sra $a1, $v1, 16
    sll $v1, $a2, 16
    sra $v1, $v1, 16
    slt $v1, $a0, $v1
    slt $v0, $v0, $a1
    xori $v0, $v0, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 6f
     sll $v0, $t0, 16
    sra $v0, $v0, 16
    slt $v0, $a1, $v0
    beq $v0, $zero, 6f
     li $v0, 0x100
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    beq $v1, $v0, 1f
     li $v0, 0x100
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    lui $at, %hi(sprite_loaded_palette)
    sw $zero, %lo(sprite_loaded_palette)($at)
    lui $at, %hi(sprite_loaded_texture)
    sw $zero, %lo(sprite_loaded_texture)($at)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lui $v0, %hi(sprite_setup_list)
    addiu $v0, $v0, %lo(sprite_setup_list)
    sw $v0, 0x4($v1)
1:
    lui $a0, 0xE200                      # 0xE200001C
    ori $a0, $a0, 0x1C
    lui $v1, 0x50                        # 0x00504240
    ori $v1, $v1, 0x4240
    lui $a2, 0xFC11                      # 0xFC119623
    ori $a2, $a2, 0x9623
    lui $t0, %hi(draw_list_end)
    lw $t0, %lo(draw_list_end)($t0)
    lui $a1, 0xFF2F                      # 0xFF2FFFFF
    ori $a1, $a1, 0xFFFF
    lui $t2, 0xE700                      # 0xE7000000
    addiu $v0, $t0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $t0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $t0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xB00                       # 0x0B000000
    sw $v0, 0x10($t0)
    li $v0, 0xE
    sw $v0, 0x14($t0)
    addiu $v0, $t0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $t0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFA00                      # 0xFA000000
    sw $v1, 0xC($t0)
    andi $v1, $a3, 0xFF
    sw $v0, 0x20($t0)
    sll $v0, $v1, 24
    sw $a0, 0x8($t0)
    sll $a0, $v1, 16
    or $v0, $v0, $a0
    sll $v1, $v1, 8
    or $v0, $v0, $v1
    andi $v1, $t4, 0xFF
    or $v0, $v0, $v1
    andi $a0, $t5, 0xFFFF
    sw $v0, 0x24($t0)
    li $v0, 0xFF
    sw $t2, 0x0($t0)
    sw $zero, 0x4($t0)
    sw $a2, 0x18($t0)
    bne $a0, $v0, 2f
     sw $a1, 0x1C($t0)
    lui $v0, %hi(sprite_loaded_palette)
    lw $v0, %lo(sprite_loaded_palette)($v0)
    lui $a1, %hi(white_palette)
    addiu $a1, $a1, %lo(white_palette)
    beq $v0, $a1, 4f
     lui $v1, 0xF500                      # 0xF5000000
    j 3f
     nop
2:
    lui $v1, %hi(sprite_loaded_palette)
    lw $v1, %lo(sprite_loaded_palette)($v1)
    sll $v0, $a0, 5
    addu $a1, $t6, $v0
    beq $a1, $v1, 4f
     lui $v1, 0xF500                      # 0xF5000100
3:
    ori $v1, $v1, 0x100
    lui $a0, 0x703                       # 0x0703C000
    ori $a0, $a0, 0xC000
    addiu $v0, $t0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFD10                      # 0xFD100000
    sw $v0, 0x28($t0)
    addiu $v0, $t0, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x30($t0)
    addiu $v0, $t0, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x3C($t0)
    addiu $v0, $t0, 0x48
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x40($t0)
    addiu $v0, $t0, 0x50
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF000                      # 0xF0000000
    sw $v0, 0x48($t0)
    addiu $v0, $t0, 0x58
    lui $at, %hi(sprite_loaded_palette)
    sw $a1, %lo(sprite_loaded_palette)($at)
    sw $a1, 0x2C($t0)
    sw $zero, 0x34($t0)
    sw $v1, 0x38($t0)
    sw $zero, 0x44($t0)
    sw $a0, 0x4C($t0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $t2, 0x50($t0)
    sw $zero, 0x54($t0)
4:
    lw $v0, 0x0($t1)
    lui $v1, %hi(sprite_loaded_texture)
    lw $v1, %lo(sprite_loaded_texture)($v1)
    addu $a2, $t3, $v0
    beq $a2, $v1, 5f
     lui $v1, 0xFD48                      # 0xFD480000
    lhu $v0, 0x6($t1)
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    srl $v0, $v0, 1
    addiu $v0, $v0, -0x1
    andi $v0, $v0, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x0($a1)
    lw $v0, 0x0($t1)
    addu $v0, $t3, $v0
    sw $v0, 0x4($a1)
    lhu $v0, 0x6($t1)
    lui $v1, 0x708                       # 0x07080200
    ori $v1, $v1, 0x200
    sw $v1, 0xC($a1)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x10($a1)
    lui $v1, 0xF400                      # 0xF4000000
    sw $v1, 0x18($a1)
    lui $v1, 0xF548                      # 0xF5480000
    sw $zero, 0x14($a1)
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x7
    sra $v0, $v0, 3
    andi $v0, $v0, 0x1FF
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a1)
    lhu $v0, 0x6($t1)
    lhu $v1, 0x8($t1)
    lui $a0, 0xE700                      # 0xE7000000
    sw $a0, 0x20($a1)
    lui $a0, 0x700                       # 0x07000000
    sw $zero, 0x24($a1)
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 1
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    or $v1, $v1, $a0
    or $v0, $v0, $v1
    sw $v0, 0x1C($a1)
    lhu $v0, 0x6($t1)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    sw $v1, 0x2C($a1)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x30($a1)
    lui $v1, 0xF540                      # 0xF5400000
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x7
    sra $v0, $v0, 3
    andi $v0, $v0, 0x1FF
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x28($a1)
    lhu $v1, 0x6($t1)
    lui $at, %hi(sprite_loaded_texture)
    sw $a2, %lo(sprite_loaded_texture)($at)
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lhu $v0, 0x8($t1)
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    or $v1, $v1, $v0
    sw $v1, 0x34($a1)
5:
    lui $a2, 0x400                       # 0x04000400
    ori $a2, $a2, 0x400
    lui $t1, 0xE200                      # 0xE200001C
    ori $t1, $t1, 0x1C
    lui $t0, 0x55                        # 0x00553048
    ori $t0, $t0, 0x3048
    lui $t2, 0xFCFF                      # 0xFCFFFFFF
    ori $t2, $t2, 0xFFFF
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $a3, 0xFFFC                      # 0xFFFCF279
    ori $a3, $a3, 0xF279
    sll $v1, $t8, 2
    andi $v1, $v1, 0xFFC
    lui $a0, 0xE400                      # 0xE4000000
    or $v1, $v1, $a0
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $t7, 2
    andi $v0, $v0, 0xFFC
    sll $v0, $v0, 12
    or $v0, $v0, $v1
    sw $v0, 0x0($a1)
    sll $v0, $t9, 2
    andi $v0, $v0, 0xFFC
    sll $v0, $v0, 12
    sll $v1, $s0, 2
    andi $v1, $v1, 0xFFC
    or $v0, $v0, $v1
    sw $v0, 0x4($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sw $v0, 0x8($a1)
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF100                      # 0xF1000000
    sw $v0, 0x10($a1)
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x18($a1)
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xB00                       # 0x0B000000
    sw $v0, 0x30($a1)
    li $v0, 0xC
    sw $v0, 0x34($a1)
    addiu $v0, $a1, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFA00                      # 0xFA000000
    sw $v0, 0x38($a1)
    li $v0, -0x1
    sw $zero, 0xC($a1)
    sw $a2, 0x14($a1)
    sw $zero, 0x1C($a1)
    sw $t1, 0x20($a1)
    sw $t0, 0x24($a1)
    sw $t2, 0x28($a1)
    sw $a3, 0x2C($a1)
    sw $v0, 0x3C($a1)
6:
    lw $s0, 0x0($sp)
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80035DE0 LettersWritePlain
# WHAT IT DOES: Writes a text whose letters are drawn without alpha.
# HOW: As LettersWrite, with another draw routine.
# Entry: the letters, the text, the place, brightness, palette (0 lets the text choose), the draw queue's
#        layer and priority. Exit: nothing.
.section .text.LettersWritePlain, "ax", @progbits
.globl LettersWritePlain
LettersWritePlain:
    addiu $sp, $sp, -0x58
    sw $s7, 0x4C($sp)
    lbu $s7, 0x6F($sp)
    sw $s1, 0x34($sp)
    addu $s1, $a1, $zero
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s0, 0x30($sp)
    sw $a0, 0x14($sp)
    lhu $s3, 0x0($s1)
    lbu $t0, 0x6B($sp)
    addu $fp, $a2, $zero
    addu $s2, $fp, $zero
    sb $t0, 0x1F($sp)
    lbu $t0, 0x73($sp)
    addu $s5, $a3, $zero
    ori $v0, $zero, 0xFFFF
    sb $t0, 0x27($sp)
    lbu $t0, 0x77($sp)
    andi $s6, $s7, 0xFF
    andi $v1, $s3, 0xFFFF
    beq $v1, $v0, 9f
     sb $t0, 0x2F($sp)
    andi $a0, $s3, 0xFFFF
1:
    ori $v0, $zero, 0xFFFD
    bne $a0, $v0, 2f
     xori $v1, $a0, 0xFFFE
    addu $s2, $fp, $zero
    j 7f
     addiu $s5, $s5, 0x10
2:
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0xFFFB
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 3f
     ori $t0, $zero, 0xFFFE
    j 7f
     addiu $s2, $s2, 0x4
3:
    ori $v0, $zero, 0xFFFC
    bnel $a0, $v0, 4f
     ori $v0, $zero, 0xFFF0
    bne $s7, $zero, 7f
     addiu $s1, $s1, 0x2
    lhu $s6, 0x0($s1)
    j 8f
     addiu $s1, $s1, 0x2
4:
    bne $a0, $v0, 5f
     ori $v0, $zero, 0xFFF1
    j 7f
     addiu $s1, $s1, 0x6
5:
    beq $a0, $v0, 7f
     srl $v0, $s3, 12
    bne $v0, $zero, 6f
     addu $s4, $v0, $zero
    li $s4, 0xC
6:
    jal NodeAllocAny
     li $a0, 0x10
    addu $s0, $v0, $zero
    beql $s0, $zero, 7f
     addu $s2, $s2, $s4
    jal PrizePanelClear
     addu $a0, $s0, $zero
    lbu $t0, 0x1F($sp)
    lbu $a0, 0x27($sp)
    sh $t0, 0xA($s0)
    lw $t0, 0x14($sp)
    addiu $v0, $s6, 0x1
    sb $v0, 0xD($s0)
    andi $v0, $s3, 0xFFF
    sh $s2, 0x0($s0)
    sh $s5, 0x2($s0)
    sh $v0, 0x8($s0)
    sw $t0, 0x4($s0)
    lbu $a1, 0x2F($sp)
    lui $a2, %hi(SheetSpriteDrawFlash)
    addiu $a2, $a2, %lo(SheetSpriteDrawFlash)
    jal DrawAdd
     addu $a3, $s0, $zero
    addu $s2, $s2, $s4
7:
    addiu $s1, $s1, 0x2
8:
    lhu $s3, 0x0($s1)
    ori $v0, $zero, 0xFFFF
    andi $v1, $s3, 0xFFFF
    bne $v1, $v0, 1b
     andi $a0, $s3, 0xFFFF
9:
    lw $ra, 0x54($sp)
    lw $fp, 0x50($sp)
    lw $s7, 0x4C($sp)
    lw $s6, 0x48($sp)
    lw $s5, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x58
