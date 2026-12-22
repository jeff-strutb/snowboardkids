# Text on the screen: the two sizes of the coloured alphabet, written in the
# game's own 16 bit characters, and the small one, written in ASCII.

.set noreorder
.set noat
.set nomacro

# @routine 800128C8 TextDrawAlphabet
# WHAT IT DOES: Writes a text in the letters' own colours, from any alphabet.
#   Nothing is known to reach it.
# HOW: Character by character to the end mark; a new line goes back to x and
#   16 down, a space only moves on.
# Entry: x and y from the middle of the view, the text, 1 for the small
#   letters, how bright it is, 256 for full, the alphabet's slot. Exit: nothing.
.section .text.TextDrawAlphabet, "ax", @progbits
.globl TextDrawAlphabet
TextDrawAlphabet:
    addiu $sp, $sp, -0x60
    sw $a3, 0x6C($sp)
    lbu $t8, 0x6F($sp)
    sw $s1, 0x24($sp)
    sw $a0, 0x60($sp)
    sw $s3, 0x2C($sp)
    sll $t6, $a1, 16
    lh $s1, 0x62($sp)
    sra $s3, $t6, 16
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s2, 0x28($sp)
    sw $s0, 0x20($sp)
    bne $t8, $zero, 1f
     sw $a1, 0x64($sp)
    b 2f
     li $t0, 0x10
1:
    li $t0, 0x8
2:
    lhu $t9, 0x0($a2)
    ori $s6, $zero, 0xFFFF
    beq $s6, $t9, 7f
     move $s0, $a2
    lhu $s5, 0x76($sp)
    lhu $s4, 0x72($sp)
    andi $v0, $t9, 0xFFFF
    ori $fp, $zero, 0xFFFE
    ori $s7, $zero, 0xFFFD
3:
    bne $s7, $v0, 4f
     nop
    lh $s1, 0x62($sp)
    b 6f
     addiu $s3, $s3, 0x10
4:
    beq $fp, $v0, 5f
     move $s2, $t0
    sll $a0, $s1, 16
    sll $a1, $s3, 16
    sra $t2, $a1, 16
    sra $t1, $a0, 16
    lbu $a3, 0x6F($sp)
    move $a0, $t1
    move $a1, $t2
    andi $a2, $v0, 0xFFFF
    sw $s4, 0x10($sp)
    sw $s5, 0x14($sp)
    jal TextLetterDraw
     sh $t0, 0x4E($sp)
    lhu $t0, 0x4E($sp)
    nop
5:
    addu $s1, $s1, $s2
6:
    lhu $v0, 0x2($s0)
    addiu $s0, $s0, 0x2
    bne $s6, $v0, 3b
     nop
7:
    lw $ra, 0x44($sp)
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    lw $s5, 0x34($sp)
    lw $s6, 0x38($sp)
    lw $s7, 0x3C($sp)
    lw $fp, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 800129DC TextDraw
# WHAT IT DOES: Writes a text in the letters' own colours.
# HOW: As TextDrawAlphabet, always from the game's alphabet.
# Entry: x and y from the middle of the view, the text, 1 for the small
#   letters, how bright it is, 256 for full. Exit: nothing.
.section .text.TextDraw, "ax", @progbits
.globl TextDraw
TextDraw:
    addiu $sp, $sp, -0x48
    sw $a3, 0x54($sp)
    lbu $t8, 0x57($sp)
    sw $s1, 0x24($sp)
    sw $a0, 0x48($sp)
    sw $s3, 0x2C($sp)
    sll $t6, $a1, 16
    lh $s1, 0x4A($sp)
    sra $s3, $t6, 16
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s2, 0x28($sp)
    sw $s0, 0x20($sp)
    bne $t8, $zero, 1f
     sw $a1, 0x4C($sp)
    b 2f
     li $fp, 0x10
1:
    li $fp, 0x8
2:
    lhu $t9, 0x0($a2)
    ori $s5, $zero, 0xFFFF
    beq $s5, $t9, 7f
     move $s0, $a2
    lhu $s4, 0x5A($sp)
    andi $v0, $t9, 0xFFFF
    ori $s7, $zero, 0xFFFE
    ori $s6, $zero, 0xFFFD
3:
    bne $s6, $v0, 4f
     nop
    lh $s1, 0x4A($sp)
    b 6f
     addiu $s3, $s3, 0x10
4:
    beq $s7, $v0, 5f
     move $s2, $fp
    sll $a0, $s1, 16
    sll $a1, $s3, 16
    sra $t1, $a1, 16
    sra $t0, $a0, 16
    lbu $a3, 0x57($sp)
    li $t2, 0x22
    sw $t2, 0x14($sp)
    move $a0, $t0
    move $a1, $t1
    andi $a2, $v0, 0xFFFF
    jal TextLetterDraw
     sw $s4, 0x10($sp)
5:
    addu $s1, $s1, $s2
6:
    lhu $v0, 0x2($s0)
    addiu $s0, $s0, 0x2
    bne $s5, $v0, 3b
     nop
7:
    lw $ra, 0x44($sp)
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    lw $s5, 0x34($sp)
    lw $s6, 0x38($sp)
    lw $s7, 0x3C($sp)
    lw $fp, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80012AE4 TextLetterDraw
# WHAT IT DOES: Draws one letter in its own colours.
# HOW: Cut to the view. Its palette is copied to memory that lasts the frame,
#   each colour that is not clear scaled down to the brightness.
# Entry: x and y from the middle of the view, the letter, 1 for a small one,
#   the brightness, 256 for full, the big alphabet's slot. Exit: nothing.
.section .text.TextLetterDraw, "ax", @progbits
.globl TextLetterDraw
TextLetterDraw:
    addiu $sp, $sp, -0xA0
    andi $t6, $a3, 0xFF
    sw $ra, 0x14($sp)
    sw $a0, 0xA0($sp)
    sw $a1, 0xA4($sp)
    sw $a2, 0xA8($sp)
    bne $t6, $zero, 1f
     sw $a3, 0xAC($sp)
    lhu $t7, 0xB6($sp)
    lui $a0, %hi(loaded_blocks)
    sll $t8, $t7, 1
    addu $a0, $a0, $t8
    lh $a0, %lo(loaded_blocks)($a0)
    jal MemoryAddress
     nop
    sw $v0, 0x74($sp)
    b 2f
     li $a1, 0x10
1:
    lhu $t9, 0xB6($sp)
    lui $a0, %hi(loaded_blocks+0x2)
    sll $t6, $t9, 1
    addu $a0, $a0, $t6
    lh $a0, %lo(loaded_blocks+0x2)($a0)
    jal MemoryAddress
     nop
    sw $v0, 0x74($sp)
    li $a1, 0x8
2:
    lw $t7, 0x4($v0)
    lui $t0, %hi(view_width)
    lh $t0, %lo(view_width)($t0)
    lui $v1, %hi(view_middle_x)
    sll $t8, $t7, 3
    lh $v1, %lo(view_middle_x)($v1)
    lh $t9, 0xA2($sp)
    lui $a0, %hi(view_middle_y)
    lh $a0, %lo(view_middle_y)($a0)
    lh $t6, 0xA6($sp)
    addu $ra, $t9, $v1
    addu $t1, $t6, $a0
    addu $t4, $t8, $v0
    addu $a2, $a1, $ra
    addiu $a3, $t1, 0x10
    addiu $t4, $t4, 0x8
    move $t5, $a2
    sw $a3, 0x90($sp)
    sw $zero, 0x8C($sp)
    sw $zero, 0x88($sp)
    bgez $t0, 3f
     sra $t7, $t0, 1
    addiu $at, $t0, 0x1
    sra $t7, $at, 1
3:
    addu $t2, $v1, $t7
    slt $at, $ra, $t2
    beq $at, $zero, 14f
     move $t0, $t7
    lui $a1, %hi(view_height)
    lh $a1, %lo(view_height)($a1)
    subu $v0, $v1, $t0
    bgez $a1, 4f
     sra $t8, $a1, 1
    addiu $at, $a1, 0x1
    sra $t8, $at, 1
4:
    addu $t3, $a0, $t8
    slt $at, $t1, $t3
    beq $at, $zero, 14f
     slt $at, $a2, $v0
    bne $at, $zero, 14f
     subu $v1, $a0, $t8
    slt $at, $a3, $v1
    bne $at, $zero, 14f
     li $a0, 0x20
    slt $at, $ra, $v0
    beq $at, $zero, 5f
     subu $t9, $v0, $ra
    sw $t9, 0x8C($sp)
    move $ra, $v0
5:
    slt $at, $t1, $v1
    beq $at, $zero, 6f
     subu $t6, $v1, $t1
    sw $t6, 0x88($sp)
    move $t1, $v1
6:
    slt $at, $t5, $t2
    bne $at, $zero, 7f
     addiu $t8, $t3, -0x1
    addiu $t5, $t2, -0x1
7:
    lw $t7, 0x90($sp)
    sw $t5, 0x94($sp)
    slt $at, $t7, $t3
    bne $at, $zero, 8f
     lhu $t6, 0xAA($sp)
    sw $t8, 0x90($sp)
    sw $t5, 0x94($sp)
    lhu $t6, 0xAA($sp)
8:
    lw $t9, 0x74($sp)
    sll $t7, $t6, 3
    addu $t5, $t9, $t7
    lhu $t8, 0xC($t5)
    addiu $t5, $t5, 0x8
    sll $t6, $t8, 5
    addu $t9, $t6, $t4
    sw $ra, 0x9C($sp)
    sw $t9, 0x70($sp)
    sw $t5, 0x1C($sp)
    jal MatrixHeapAlloc
     sw $t1, 0x98($sp)
    lw $t5, 0x1C($sp)
    lw $ra, 0x9C($sp)
    lw $t2, 0x70($sp)
    lhu $t3, 0xB2($sp)
    move $t1, $zero
    move $a3, $v0
    li $t4, 0x20
9:
    lhu $t7, 0x0($t2)
    addiu $t1, $t1, 0x2
    andi $t0, $t7, 0xFFFF
    andi $t8, $t0, 0x1
    beq $t8, $zero, 13f
     sh $t7, 0x0($a3)
    sra $t6, $t0, 11
    andi $v1, $t6, 0x1F
    multu $v1, $t3
    sra $a0, $t0, 6
    andi $t7, $a0, 0x1F
    andi $t8, $t7, 0xFFFF
    move $a0, $t8
    move $a2, $t3
    sra $a1, $t0, 1
    andi $t6, $a1, 0x1F
    andi $t9, $t6, 0xFFFF
    move $a1, $t9
    mflo $v1
    bgez $v1, 10f
     sra $t7, $v1, 8
    addiu $at, $v1, 0xFF
    sra $t7, $at, 8
10:
    multu $a0, $a2
    move $t8, $t7
    move $v1, $t8
    mflo $a0
    bgez $a0, 11f
     sra $t6, $a0, 8
    addiu $at, $a0, 0xFF
    sra $t6, $at, 8
11:
    multu $a1, $a2
    move $t9, $t6
    move $a0, $t9
    sll $t9, $a0, 6
    sll $t6, $v1, 11
    mflo $a1
    bgez $a1, 12f
     sra $t7, $a1, 8
    addiu $at, $a1, 0xFF
    sra $t7, $at, 8
12:
    move $t8, $t7
    sll $t8, $t8, 1
    or $t7, $t6, $t9
    or $t6, $t7, $t8
    ori $t9, $t6, 0x1
    sh $t9, 0x0($a3)
13:
    addiu $t2, $t2, 0x2
    bne $t1, $t4, 9b
     addiu $a3, $a3, 0x2
    lui $a0, %hi(gfx_next)
    addiu $a0, $a0, %lo(gfx_next)
    lw $v1, 0x0($a0)
    lui $t8, 0xFD10                      # 0xFD100000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    sw $v0, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0xE800                      # 0xE8000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0xF500                      # 0xF5000100
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    ori $t8, $t8, 0x100
    lui $t6, 0x700                       # 0x07000000
    sw $t6, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    ori $t9, $t9, 0xC000
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    lbu $t9, 0x6($t5)
    nop
    sra $t7, $t9, 1
    addiu $t8, $t7, -0x1
    andi $t6, $t8, 0xFFF
    or $t9, $t6, $at
    sw $t9, 0x0($v1)
    lw $t8, 0x74($sp)
    lw $t7, 0x0($t5)
    lui $at, 0xF548                      # 0xF5480000
    addu $t6, $t7, $t8
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a0)
    nop
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    lbu $t7, 0x6($t5)
    nop
    addiu $t8, $t7, 0x1
    sra $t6, $t8, 1
    addiu $t9, $t6, 0x7
    sra $t7, $t9, 3
    andi $t8, $t7, 0x1FF
    sll $t6, $t8, 9
    lui $t7, 0x708                       # 0x07080200
    ori $t7, $t7, 0x200
    or $t9, $t6, $at
    sw $t9, 0x0($v1)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t7, 0xF400                      # 0xF4000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    sw $t7, 0x0($v1)
    lbu $t8, 0x6($t5)
    lui $at, 0x700                       # 0x07000000
    sll $t6, $t8, 1
    andi $t9, $t6, 0xFFF
    lbu $t6, 0x7($t5)
    sll $t7, $t9, 12
    or $t8, $t7, $at
    sll $t9, $t6, 2
    andi $t7, $t9, 0xFFF
    or $t6, $t8, $t7
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    lbu $t6, 0x6($t5)
    nop
    addiu $t9, $t6, 0x1
    sra $t8, $t9, 1
    addiu $t7, $t8, 0x7
    sra $t6, $t7, 3
    andi $t9, $t6, 0x1FF
    sll $t8, $t9, 9
    lui $t6, 0x8                         # 0x00080200
    ori $t6, $t6, 0x200
    or $t7, $t8, $at
    sw $t7, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0xF200                      # 0xF2000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    sw $t8, 0x0($v1)
    lbu $t7, 0x6($t5)
    lui $at, 0xE400                      # 0xE4000000
    sll $t6, $t7, 2
    lbu $t7, 0x7($t5)
    andi $t9, $t6, 0xFFF
    sll $t8, $t9, 12
    sll $t6, $t7, 2
    andi $t9, $t6, 0xFFF
    or $t7, $t8, $t9
    sw $t7, 0x4($v1)
    lw $t8, 0x94($sp)
    lw $v1, 0x0($a0)
    sll $t9, $t8, 2
    andi $t7, $t9, 0xFFF
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    lw $t9, 0x90($sp)
    sll $t6, $t7, 12
    or $t8, $t6, $at
    sll $t7, $t9, 2
    andi $t6, $t7, 0xFFF
    or $t9, $t8, $t6
    sll $t7, $ra, 2
    sw $t9, 0x0($v1)
    lw $t9, 0x98($sp)
    andi $t8, $t7, 0xFFF
    sll $t6, $t8, 12
    sll $t7, $t9, 2
    andi $t8, $t7, 0xFFF
    or $t9, $t6, $t8
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t6, 0xB400                      # 0xB4000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    sw $t6, 0x0($v1)
    lw $t8, 0x88($sp)
    lw $t7, 0x8C($sp)
    sll $t9, $t8, 5
    sll $t6, $t7, 21
    andi $t7, $t9, 0xFFFF
    or $t8, $t6, $t7
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t7, 0x400                       # 0x04000400
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    ori $t7, $t7, 0x400
    lui $t6, 0xB300                      # 0xB3000000
    sw $t6, 0x0($v1)
    sw $t7, 0x4($v1)
14:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0xA0
    jr $ra
     nop

# @routine 8001303C TextDrawAlphabetColour
# WHAT IT DOES: Writes a text in one colour, from any alphabet.
# HOW: As TextDrawAlphabet, with one of the alphabet's palettes for all letters.
# Entry: x and y from the middle of the view, the text, 1 for the small
#   letters, how bright it is, 256 for full, the palette, the alphabet's slot.
#   Exit: nothing.
.section .text.TextDrawAlphabetColour, "ax", @progbits
.globl TextDrawAlphabetColour
TextDrawAlphabetColour:
    addiu $sp, $sp, -0x68
    sw $a3, 0x74($sp)
    lbu $t8, 0x77($sp)
    sw $s1, 0x2C($sp)
    sw $a0, 0x68($sp)
    sw $s3, 0x34($sp)
    sll $t6, $a1, 16
    lh $s1, 0x6A($sp)
    sra $s3, $t6, 16
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s2, 0x30($sp)
    sw $s0, 0x28($sp)
    bne $t8, $zero, 1f
     sw $a1, 0x6C($sp)
    b 2f
     li $t0, 0x10
1:
    li $t0, 0x8
2:
    lhu $t9, 0x0($a2)
    ori $s7, $zero, 0xFFFF
    beq $s7, $t9, 7f
     move $s0, $a2
    lhu $s6, 0x82($sp)
    lhu $s5, 0x7E($sp)
    lhu $s4, 0x7A($sp)
    andi $v0, $t9, 0xFFFF
    ori $fp, $zero, 0xFFFD
3:
    bne $fp, $v0, 4f
     ori $at, $zero, 0xFFFE
    lh $s1, 0x6A($sp)
    b 6f
     addiu $s3, $s3, 0x10
4:
    beq $v0, $at, 5f
     move $s2, $t0
    sll $a0, $s1, 16
    sll $a1, $s3, 16
    sra $t2, $a1, 16
    sra $t1, $a0, 16
    lbu $a3, 0x77($sp)
    move $a0, $t1
    move $a1, $t2
    andi $a2, $v0, 0xFFFF
    sw $s4, 0x10($sp)
    sw $s5, 0x14($sp)
    sw $s6, 0x18($sp)
    jal TextLetterDrawColour
     sh $t0, 0x56($sp)
    lhu $t0, 0x56($sp)
    nop
5:
    addu $s1, $s1, $s2
6:
    lhu $v0, 0x2($s0)
    addiu $s0, $s0, 0x2
    bne $s7, $v0, 3b
     nop
7:
    lw $ra, 0x4C($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    lw $s5, 0x3C($sp)
    lw $s6, 0x40($sp)
    lw $s7, 0x44($sp)
    lw $fp, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 80013154 TextDrawColour
# WHAT IT DOES: Writes a text in one colour at a time.
# HOW: As TextDrawAlphabetColour, always from the game's alphabet; a colour mark
#   changes the palette to the one after it.
# Entry: x and y from the middle of the view, the text, 1 for the small
#   letters, how bright it is, 256 for full, the palette it starts with.
#   Exit: nothing.
.section .text.TextDrawColour, "ax", @progbits
.globl TextDrawColour
TextDrawColour:
    addiu $sp, $sp, -0x50
    sw $a3, 0x5C($sp)
    lbu $t8, 0x5F($sp)
    sw $s1, 0x2C($sp)
    sw $a0, 0x50($sp)
    sw $s3, 0x34($sp)
    sll $t6, $a1, 16
    lh $s1, 0x52($sp)
    sra $s3, $t6, 16
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s2, 0x30($sp)
    sw $s0, 0x28($sp)
    bne $t8, $zero, 1f
     sw $a1, 0x54($sp)
    b 2f
     li $s4, 0x10
1:
    li $s4, 0x8
2:
    lhu $t9, 0x0($a2)
    ori $at, $zero, 0xFFFF
    beq $t9, $at, 8f
     move $s0, $a2
    lhu $s6, 0x62($sp)
    lhu $s5, 0x66($sp)
    andi $v0, $t9, 0xFFFF
    ori $fp, $zero, 0xFFFE
    ori $s7, $zero, 0xFFFD
3:
    bne $s7, $v0, 4f
     nop
    lh $s1, 0x52($sp)
    b 7f
     addiu $s3, $s3, 0x10
4:
    bne $fp, $v0, 5f
     ori $at, $zero, 0xFFFC
    b 7f
     addu $s1, $s1, $s4
5:
    bne $v0, $at, 6f
     sll $a0, $s1, 16
    lhu $s5, 0x2($s0)
    b 7f
     addiu $s0, $s0, 0x2
6:
    sll $a1, $s3, 16
    sra $t1, $a1, 16
    sra $t0, $a0, 16
    lbu $a3, 0x5F($sp)
    li $t2, 0x22
    sw $t2, 0x18($sp)
    move $a0, $t0
    move $a1, $t1
    andi $a2, $v0, 0xFFFF
    sw $s6, 0x10($sp)
    sw $s5, 0x14($sp)
    jal TextLetterDrawColour
     move $s2, $s4
    addu $s1, $s1, $s2
7:
    lhu $v0, 0x2($s0)
    ori $at, $zero, 0xFFFF
    bne $v0, $at, 3b
     addiu $s0, $s0, 0x2
    sh $s5, 0x66($sp)
8:
    lw $ra, 0x4C($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    lw $s5, 0x3C($sp)
    lw $s6, 0x40($sp)
    lw $s7, 0x44($sp)
    lw $fp, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80013284 TextLetterDrawColour
# WHAT IT DOES: Draws one letter in a colour of the caller's.
# HOW: As TextLetterDraw, with the palette given instead of the letter's own.
# Entry: x and y from the middle of the view, the letter, 1 for a small one,
#   the brightness, 256 for full, the palette, the big alphabet's slot.
#   Exit: nothing.
.section .text.TextLetterDrawColour, "ax", @progbits
.globl TextLetterDrawColour
TextLetterDrawColour:
    addiu $sp, $sp, -0x48
    andi $t6, $a3, 0xFF
    sw $ra, 0x14($sp)
    sw $a0, 0x48($sp)
    sw $a1, 0x4C($sp)
    sw $a2, 0x50($sp)
    bne $t6, $zero, 1f
     sw $a3, 0x54($sp)
    lhu $t7, 0x62($sp)
    lui $a0, %hi(loaded_blocks)
    sll $t8, $t7, 1
    addu $a0, $a0, $t8
    lh $a0, %lo(loaded_blocks)($a0)
    jal MemoryAddress
     nop
    sw $v0, 0x1C($sp)
    b 2f
     li $a1, 0x10
1:
    lhu $t9, 0x62($sp)
    lui $a0, %hi(loaded_blocks+0x2)
    sll $t6, $t9, 1
    addu $a0, $a0, $t6
    lh $a0, %lo(loaded_blocks+0x2)($a0)
    jal MemoryAddress
     nop
    sw $v0, 0x1C($sp)
    li $a1, 0x8
2:
    lw $t7, 0x4($v0)
    lui $t0, %hi(view_width)
    sll $t8, $t7, 3
    addu $t9, $t8, $v0
    lh $t0, %lo(view_width)($t0)
    lui $v1, %hi(view_middle_x)
    lh $v1, %lo(view_middle_x)($v1)
    lh $t7, 0x4A($sp)
    addiu $t6, $t9, 0x8
    lui $a0, %hi(view_middle_y)
    lh $a0, %lo(view_middle_y)($a0)
    lh $t8, 0x4E($sp)
    addu $ra, $t7, $v1
    addu $t1, $t8, $a0
    addu $a2, $a1, $ra
    addiu $a3, $t1, 0x10
    sw $t6, 0x20($sp)
    move $t4, $a2
    move $t5, $a3
    sw $zero, 0x34($sp)
    sw $zero, 0x30($sp)
    bgez $t0, 3f
     sra $t9, $t0, 1
    addiu $at, $t0, 0x1
    sra $t9, $at, 1
3:
    addu $t2, $v1, $t9
    slt $at, $ra, $t2
    beq $at, $zero, 14f
     move $t0, $t9
    lui $a1, %hi(view_height)
    lh $a1, %lo(view_height)($a1)
    subu $v0, $v1, $t0
    bgez $a1, 4f
     sra $t6, $a1, 1
    addiu $at, $a1, 0x1
    sra $t6, $at, 1
4:
    addu $t3, $a0, $t6
    slt $at, $t1, $t3
    beq $at, $zero, 14f
     slt $at, $a2, $v0
    bne $at, $zero, 14f
     subu $v1, $a0, $t6
    slt $at, $a3, $v1
    bne $at, $zero, 14f
     li $a0, 0x20
    slt $at, $ra, $v0
    beq $at, $zero, 5f
     subu $t7, $v0, $ra
    sw $t7, 0x34($sp)
    move $ra, $v0
5:
    slt $at, $t1, $v1
    beq $at, $zero, 6f
     subu $t8, $v1, $t1
    sw $t8, 0x30($sp)
    move $t1, $v1
6:
    slt $at, $t4, $t2
    bne $at, $zero, 7f
     slt $at, $t5, $t3
    addiu $t4, $t2, -0x1
    slt $at, $t5, $t3
7:
    bne $at, $zero, 8f
     nop
    addiu $t5, $t3, -0x1
8:
    sw $ra, 0x44($sp)
    sw $t1, 0x40($sp)
    sw $t4, 0x3C($sp)
    jal MatrixHeapAlloc
     sw $t5, 0x38($sp)
    lhu $t9, 0x5E($sp)
    lw $t7, 0x20($sp)
    sll $t6, $t9, 5
    lw $ra, 0x44($sp)
    lhu $t3, 0x5A($sp)
    move $t1, $zero
    move $a3, $v0
    li $t4, 0x20
    addu $t2, $t6, $t7
9:
    addu $t8, $t2, $t1
    lhu $t9, 0x0($t8)
    addiu $t1, $t1, 0x2
    andi $t0, $t9, 0xFFFF
    andi $t6, $t0, 0x1
    beq $t6, $zero, 13f
     sh $t9, 0x0($a3)
    sra $t7, $t0, 11
    andi $v1, $t7, 0x1F
    multu $v1, $t3
    sra $a0, $t0, 6
    andi $t9, $a0, 0x1F
    andi $t6, $t9, 0xFFFF
    move $a0, $t6
    move $a2, $t3
    sra $a1, $t0, 1
    andi $t7, $a1, 0x1F
    andi $t8, $t7, 0xFFFF
    move $a1, $t8
    mflo $v1
    bgez $v1, 10f
     sra $t9, $v1, 8
    addiu $at, $v1, 0xFF
    sra $t9, $at, 8
10:
    multu $a0, $a2
    move $t6, $t9
    move $v1, $t6
    mflo $a0
    bgez $a0, 11f
     sra $t7, $a0, 8
    addiu $at, $a0, 0xFF
    sra $t7, $at, 8
11:
    multu $a1, $a2
    move $t8, $t7
    move $a0, $t8
    sll $t8, $a0, 6
    sll $t7, $v1, 11
    mflo $a1
    bgez $a1, 12f
     sra $t9, $a1, 8
    addiu $at, $a1, 0xFF
    sra $t9, $at, 8
12:
    move $t6, $t9
    sll $t6, $t6, 1
    or $t9, $t7, $t8
    or $t7, $t9, $t6
    ori $t8, $t7, 0x1
    sh $t8, 0x0($a3)
13:
    bne $t1, $t4, 9b
     addiu $a3, $a3, 0x2
    lui $a0, %hi(gfx_next)
    addiu $a0, $a0, %lo(gfx_next)
    lw $v1, 0x0($a0)
    lui $t6, 0xFD10                      # 0xFD100000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    sw $v0, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0xE800                      # 0xE8000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t6, 0xF500                      # 0xF5000100
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    ori $t6, $t6, 0x100
    lui $t7, 0x700                       # 0x07000000
    sw $t7, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    ori $t8, $t8, 0xC000
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($a0)
    lhu $t9, 0x52($sp)
    lw $t8, 0x1C($sp)
    addiu $t7, $v1, 0x8
    sll $t6, $t9, 3
    sw $t7, 0x0($a0)
    addu $a1, $t8, $t6
    lbu $t7, 0xE($a1)
    lui $at, 0xFD48                      # 0xFD480000
    sra $t9, $t7, 1
    addiu $t8, $t9, -0x1
    andi $t6, $t8, 0xFFF
    or $t7, $t6, $at
    sw $t7, 0x0($v1)
    lw $t8, 0x1C($sp)
    lw $t9, 0x8($a1)
    lui $at, 0xF548                      # 0xF5480000
    addu $t6, $t9, $t8
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a0)
    addiu $a1, $a1, 0x8
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    lbu $t9, 0x6($a1)
    nop
    addiu $t8, $t9, 0x1
    sra $t6, $t8, 1
    addiu $t7, $t6, 0x7
    sra $t9, $t7, 3
    andi $t8, $t9, 0x1FF
    sll $t6, $t8, 9
    lui $t9, 0x708                       # 0x07080200
    ori $t9, $t9, 0x200
    or $t7, $t6, $at
    sw $t7, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0xF400                      # 0xF4000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    sw $t9, 0x0($v1)
    lbu $t8, 0x6($a1)
    lui $at, 0x700                       # 0x07000000
    sll $t6, $t8, 1
    andi $t7, $t6, 0xFFF
    lbu $t6, 0x7($a1)
    sll $t9, $t7, 12
    or $t8, $t9, $at
    sll $t7, $t6, 2
    andi $t9, $t7, 0xFFF
    or $t6, $t8, $t9
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    lbu $t6, 0x6($a1)
    nop
    addiu $t7, $t6, 0x1
    sra $t8, $t7, 1
    addiu $t9, $t8, 0x7
    sra $t6, $t9, 3
    andi $t7, $t6, 0x1FF
    sll $t8, $t7, 9
    lui $t6, 0x8                         # 0x00080200
    ori $t6, $t6, 0x200
    or $t9, $t8, $at
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0xF200                      # 0xF2000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    sw $t8, 0x0($v1)
    lbu $t9, 0x6($a1)
    lui $at, 0xE400                      # 0xE4000000
    sll $t6, $t9, 2
    lbu $t9, 0x7($a1)
    andi $t7, $t6, 0xFFF
    sll $t8, $t7, 12
    sll $t6, $t9, 2
    andi $t7, $t6, 0xFFF
    or $t9, $t8, $t7
    sw $t9, 0x4($v1)
    lw $t8, 0x3C($sp)
    lw $v1, 0x0($a0)
    sll $t7, $t8, 2
    andi $t9, $t7, 0xFFF
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    lw $t7, 0x38($sp)
    sll $t6, $t9, 12
    or $t8, $t6, $at
    sll $t9, $t7, 2
    andi $t6, $t9, 0xFFF
    or $t7, $t8, $t6
    sll $t9, $ra, 2
    sw $t7, 0x0($v1)
    lw $t7, 0x40($sp)
    andi $t8, $t9, 0xFFF
    sll $t6, $t8, 12
    sll $t9, $t7, 2
    andi $t8, $t9, 0xFFF
    or $t7, $t6, $t8
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t6, 0xB400                      # 0xB4000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    sw $t6, 0x0($v1)
    lw $t8, 0x30($sp)
    lw $t9, 0x34($sp)
    sll $t7, $t8, 5
    sll $t6, $t9, 21
    andi $t9, $t7, 0xFFFF
    or $t8, $t6, $t9
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0x400                       # 0x04000400
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    ori $t9, $t9, 0x400
    lui $t6, 0xB300                      # 0xB3000000
    sw $t6, 0x0($v1)
    sw $t9, 0x4($v1)
14:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @routine 800137C8 AsciiLetterDraw
# WHAT IT DOES: Draws one 8 by 8 letter of the small ASCII alphabet.
# HOW: As TextLetterDrawColour, but all letters lie on one picture, and it is told
#   where on it. The colour is that palette's, whatever the picture's own is.
# Entry: x and y from the middle of the view, the letter's place on the
#   picture, the palette, the brightness, 256 for full. Exit: nothing.
.section .text.AsciiLetterDraw, "ax", @progbits
.globl AsciiLetterDraw
AsciiLetterDraw:
    addiu $sp, $sp, -0x50
    sw $a0, 0x50($sp)
    lui $a0, %hi(loaded_blocks+0xC)
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0xC)($a0)
    sw $a1, 0x54($sp)
    sw $a2, 0x58($sp)
    jal MemoryAddress
     sw $a3, 0x5C($sp)
    sw $v0, 0x24($sp)
    lw $t6, 0x4($v0)
    lui $a3, %hi(view_width)
    sll $t7, $t6, 3
    addu $t8, $t7, $v0
    lh $a3, %lo(view_width)($a3)
    addiu $t9, $t8, 0x8
    lui $v1, %hi(view_middle_x)
    lh $v1, %lo(view_middle_x)($v1)
    lh $t6, 0x52($sp)
    sw $t9, 0x28($sp)
    lui $a0, %hi(view_middle_y)
    lh $a0, %lo(view_middle_y)($a0)
    lh $t7, 0x56($sp)
    lh $t4, 0xC($v0)
    addu $ra, $t6, $v1
    addu $t1, $t7, $a0
    addiu $a1, $ra, 0x8
    addiu $a2, $t1, 0x8
    addiu $t5, $v0, 0x8
    sw $a1, 0x44($sp)
    sw $a2, 0x40($sp)
    sw $zero, 0x3C($sp)
    sw $zero, 0x38($sp)
    bgez $a3, 1f
     sra $t8, $a3, 1
    addiu $at, $a3, 0x1
    sra $t8, $at, 1
1:
    addu $t2, $v1, $t8
    slt $at, $ra, $t2
    beq $at, $zero, 13f
     move $a3, $t8
    lui $t0, %hi(view_height)
    lh $t0, %lo(view_height)($t0)
    subu $v0, $v1, $a3
    bgez $t0, 2f
     sra $t9, $t0, 1
    addiu $at, $t0, 0x1
    sra $t9, $at, 1
2:
    addu $t3, $a0, $t9
    slt $at, $t1, $t3
    beq $at, $zero, 13f
     slt $at, $a1, $v0
    bne $at, $zero, 13f
     subu $v1, $a0, $t9
    slt $at, $a2, $v1
    bne $at, $zero, 13f
     li $a0, 0x20
    slt $at, $ra, $v0
    beq $at, $zero, 3f
     subu $t6, $v0, $ra
    sw $t6, 0x3C($sp)
    move $ra, $v0
3:
    slt $at, $t1, $v1
    beq $at, $zero, 4f
     subu $t7, $v1, $t1
    sw $t7, 0x38($sp)
    move $t1, $v1
4:
    lw $t8, 0x44($sp)
    addiu $t9, $t2, -0x1
    slt $at, $t8, $t2
    bne $at, $zero, 5f
     addiu $t7, $t3, -0x1
    sw $t9, 0x44($sp)
5:
    lw $t6, 0x40($sp)
    nop
    slt $at, $t6, $t3
    bne $at, $zero, 6f
     lw $t8, 0x3C($sp)
    sw $t7, 0x40($sp)
    lw $t8, 0x3C($sp)
6:
    lhu $t9, 0x5A($sp)
    lw $t7, 0x38($sp)
    addu $t6, $t8, $t9
    lhu $t8, 0x5E($sp)
    lhu $v0, 0x62($sp)
    addu $t9, $t7, $t8
    sw $t6, 0x3C($sp)
    beq $t4, $v0, 7f
     sw $t9, 0x38($sp)
    sll $t4, $v0, 16
    sra $t6, $t4, 16
    move $t4, $t6
7:
    sw $ra, 0x4C($sp)
    sw $t1, 0x48($sp)
    sh $t4, 0x1A($sp)
    jal MatrixHeapAlloc
     sw $t5, 0x2C($sp)
    lh $t4, 0x1A($sp)
    lw $t8, 0x28($sp)
    sll $t7, $t4, 5
    lw $t5, 0x2C($sp)
    lw $ra, 0x4C($sp)
    lhu $t3, 0x66($sp)
    li $t4, 0x20
    move $t1, $zero
    move $a3, $v0
    addu $t2, $t7, $t8
8:
    addu $t9, $t2, $t1
    lhu $t6, 0x0($t9)
    addiu $t1, $t1, 0x2
    andi $t0, $t6, 0xFFFF
    andi $t7, $t0, 0x1
    beq $t7, $zero, 12f
     sh $t6, 0x0($a3)
    sra $t8, $t0, 11
    andi $v1, $t8, 0x1F
    multu $v1, $t3
    sra $a0, $t0, 6
    andi $t6, $a0, 0x1F
    andi $t7, $t6, 0xFFFF
    move $a0, $t7
    move $a2, $t3
    sra $a1, $t0, 1
    andi $t8, $a1, 0x1F
    andi $t9, $t8, 0xFFFF
    move $a1, $t9
    mflo $v1
    bgez $v1, 9f
     sra $t6, $v1, 8
    addiu $at, $v1, 0xFF
    sra $t6, $at, 8
9:
    multu $a0, $a2
    move $t7, $t6
    move $v1, $t7
    mflo $a0
    bgez $a0, 10f
     sra $t8, $a0, 8
    addiu $at, $a0, 0xFF
    sra $t8, $at, 8
10:
    multu $a1, $a2
    move $t9, $t8
    move $a0, $t9
    sll $t9, $a0, 6
    sll $t8, $v1, 11
    mflo $a1
    bgez $a1, 11f
     sra $t6, $a1, 8
    addiu $at, $a1, 0xFF
    sra $t6, $at, 8
11:
    move $t7, $t6
    sll $t7, $t7, 1
    or $t6, $t8, $t9
    or $t8, $t6, $t7
    ori $t9, $t8, 0x1
    sh $t9, 0x0($a3)
12:
    bne $t1, $t4, 8b
     addiu $a3, $a3, 0x2
    lui $a0, %hi(gfx_next)
    addiu $a0, $a0, %lo(gfx_next)
    lw $v1, 0x0($a0)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    lbu $t7, 0x6($t5)
    nop
    sra $t8, $t7, 1
    addiu $t9, $t8, -0x1
    andi $t6, $t9, 0xFFF
    or $t7, $t6, $at
    sw $t7, 0x0($v1)
    lw $t9, 0x24($sp)
    lw $t8, 0x0($t5)
    lui $at, 0xF548                      # 0xF5480000
    addu $t6, $t8, $t9
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    lbu $t8, 0x6($t5)
    nop
    addiu $t9, $t8, 0x1
    sra $t6, $t9, 1
    addiu $t7, $t6, 0x7
    sra $t8, $t7, 3
    andi $t9, $t8, 0x1FF
    sll $t6, $t9, 9
    lui $t8, 0x708                       # 0x07080200
    ori $t8, $t8, 0x200
    or $t7, $t6, $at
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0xF400                      # 0xF4000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    sw $t8, 0x0($v1)
    lbu $t9, 0x6($t5)
    lui $at, 0x700                       # 0x07000000
    sll $t6, $t9, 1
    andi $t7, $t6, 0xFFF
    lbu $t6, 0x7($t5)
    sll $t8, $t7, 12
    or $t9, $t8, $at
    sll $t7, $t6, 2
    andi $t8, $t7, 0xFFF
    or $t6, $t9, $t8
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    lbu $t6, 0x6($t5)
    nop
    addiu $t7, $t6, 0x1
    sra $t9, $t7, 1
    addiu $t8, $t9, 0x7
    sra $t6, $t8, 3
    andi $t7, $t6, 0x1FF
    sll $t9, $t7, 9
    lui $t6, 0x8                         # 0x00080200
    ori $t6, $t6, 0x200
    or $t8, $t9, $at
    sw $t8, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0xF200                      # 0xF2000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    sw $t9, 0x0($v1)
    lbu $t8, 0x6($t5)
    lui $at, 0xE400                      # 0xE4000000
    sll $t6, $t8, 2
    lbu $t8, 0x7($t5)
    andi $t7, $t6, 0xFFF
    sll $t9, $t7, 12
    sll $t6, $t8, 2
    andi $t7, $t6, 0xFFF
    or $t8, $t9, $t7
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    sw $v0, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0xE800                      # 0xE8000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0xF500                      # 0xF5000100
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    ori $t9, $t9, 0x100
    lui $t7, 0x700                       # 0x07000000
    sw $t7, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    ori $t8, $t8, 0xC000
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $t8, 0x44($sp)
    lw $v1, 0x0($a0)
    sll $t6, $t8, 2
    andi $t9, $t6, 0xFFF
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    lw $t6, 0x40($sp)
    sll $t7, $t9, 12
    or $t8, $t7, $at
    sll $t9, $t6, 2
    andi $t7, $t9, 0xFFF
    or $t6, $t8, $t7
    sll $t9, $ra, 2
    sw $t6, 0x0($v1)
    lw $t6, 0x48($sp)
    andi $t8, $t9, 0xFFF
    sll $t7, $t8, 12
    sll $t9, $t6, 2
    andi $t8, $t9, 0xFFF
    or $t6, $t7, $t8
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t7, 0xB400                      # 0xB4000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    sw $t7, 0x0($v1)
    lw $t8, 0x38($sp)
    lw $t9, 0x3C($sp)
    sll $t6, $t8, 5
    sll $t7, $t9, 21
    andi $t9, $t6, 0xFFFF
    or $t8, $t7, $t9
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0x400                       # 0x04000400
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    ori $t9, $t9, 0x400
    lui $t7, 0xB300                      # 0xB3000000
    sw $t7, 0x0($v1)
    sw $t9, 0x4($v1)
13:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x50
    jr $ra
     nop

# @routine 80013D0C AsciiTextDraw
# WHAT IT DOES: Writes an ASCII text in the small letters.
# HOW: The letters from the space to the underscore lie in rows of eight on
#   one picture; others leave a gap. A new line goes back to x and 8 down.
# Entry: x and y from the middle of the view, the text, the palette, how
#   bright it is, 256 for full. Exit: nothing.
.section .text.AsciiTextDraw, "ax", @progbits
.globl AsciiTextDraw
AsciiTextDraw:
    addiu $sp, $sp, -0x40
    sw $s3, 0x2C($sp)
    sw $ra, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    sw $a0, 0x40($sp)
    sw $a1, 0x44($sp)
    sw $a3, 0x4C($sp)
    lbu $t9, 0x0($a2)
    sll $s3, $a0, 16
    sra $s0, $s3, 16
    sll $t7, $a1, 16
    sra $s2, $t7, 16
    move $s3, $s0
    andi $s4, $a3, 0xFFFF
    beq $t9, $zero, 5f
     move $s1, $a2
    lhu $s5, 0x52($sp)
    andi $v0, $t9, 0xFF
    li $s6, 0xA
1:
    bne $s6, $v0, 2f
     move $v1, $v0
    move $s0, $s3
    b 4f
     addiu $s2, $s2, 0x8
2:
    addiu $v0, $v1, -0x20
    sltiu $at, $v0, 0x40
    beq $at, $zero, 3f
     sll $a0, $s0, 16
    sll $a1, $s2, 16
    andi $a2, $v0, 0x7
    sll $t4, $a2, 3
    sra $t1, $a1, 16
    sra $t0, $a0, 16
    move $a0, $t0
    move $a1, $t1
    andi $a2, $t4, 0xFFFF
    andi $a3, $v0, 0x38
    sw $s4, 0x10($sp)
    jal AsciiLetterDraw
     sw $s5, 0x14($sp)
3:
    addiu $s0, $s0, 0x8
4:
    lbu $v0, 0x1($s1)
    addiu $s1, $s1, 0x1
    bne $v0, $zero, 1b
     nop
5:
    lw $ra, 0x3C($sp)
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    lw $s5, 0x34($sp)
    lw $s6, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40
