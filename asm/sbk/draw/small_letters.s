# The small letters: 8 by 8 pixels, all on one picture that stays loaded, with
# the capitals and figures first and the small letters in a second half.

.set noreorder
.set noat
.set nomacro

# @routine 80047B84 SmallLetterCell
# WHAT IT DOES: Draws one letter from the picture that is loaded.
# HOW: Cut to the view like a sprite. The palette is only loaded when it is not
#   the one the last letter used.
# Entry: the place from the view's middle, the letter's place in the picture,
#   the palette. Exit: small_letters_palette, the palette loaded.
.section .text.SmallLetterCell, "ax", @progbits
.globl SmallLetterCell
SmallLetterCell:
    sll $t8, $a1, 16
    sra $t9, $t8, 16
    addiu $sp, $sp, -0x68
    lui $t2, %hi(view_width)
    lh $t2, %lo(view_width)($t2)
    lui $v0, %hi(view_middle_x)
    lui $v1, %hi(view_middle_y)
    lh $v0, %lo(view_middle_x)($v0)
    lh $v1, %lo(view_middle_y)($v1)
    sw $a0, 0x68($sp)
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    sw $a1, 0x6C($sp)
    move $a1, $t9
    addu $t3, $a0, $v0
    addu $t4, $t9, $v1
    andi $t6, $a2, 0xFFFF
    sw $s0, 0x8($sp)
    sw $a2, 0x70($sp)
    sw $a3, 0x74($sp)
    andi $t7, $a3, 0xFFFF
    addiu $t0, $t3, 0x8
    addiu $t1, $t4, 0x8
    move $a3, $t7
    move $a2, $t6
    sw $s1, 0xC($sp)
    sw $t0, 0x5C($sp)
    sw $t1, 0x58($sp)
    move $t5, $zero
    move $s0, $zero
    bgez $t2, 1f
     sra $t8, $t2, 1
    addiu $at, $t2, 0x1
    sra $t8, $at, 1
1:
    addu $t9, $v0, $t8
    slt $at, $t3, $t9
    sw $t9, 0x14($sp)
    beq $at, $zero, 8f
     move $t2, $t8
    lui $a0, %hi(view_height)
    lh $a0, %lo(view_height)($a0)
    subu $s1, $v0, $t2
    bgez $a0, 2f
     sra $t7, $a0, 1
    addiu $at, $a0, 0x1
    sra $t7, $at, 1
2:
    addu $a1, $v1, $t7
    slt $at, $t4, $a1
    beq $at, $zero, 8f
     slt $at, $t0, $s1
    bne $at, $zero, 8f
     subu $v0, $v1, $t7
    slt $at, $t1, $v0
    bne $at, $zero, 8f
     slt $at, $t3, $s1
    beq $at, $zero, 3f
     lui $v1, %hi(gfx_next)
    subu $t5, $s1, $t3
    move $t3, $s1
3:
    slt $at, $t4, $v0
    beq $at, $zero, 4f
     addiu $v1, $v1, %lo(gfx_next)
    subu $s0, $v0, $t4
    move $t4, $v0
4:
    lw $t8, 0x5C($sp)
    lw $t9, 0x14($sp)
    nop
    slt $at, $t8, $t9
    bne $at, $zero, 5f
     addiu $t6, $t9, -0x1
    sw $t6, 0x5C($sp)
5:
    lw $t7, 0x58($sp)
    addiu $t8, $a1, -0x1
    slt $at, $t7, $a1
    bne $at, $zero, 6f
     lui $t9, %hi(small_letters_palette)
    sw $t8, 0x58($sp)
6:
    lhu $t2, 0x7A($sp)
    lh $t9, %lo(small_letters_palette)($t9)
    addu $t5, $t5, $a2
    beq $t2, $t9, 7f
     addu $s0, $s0, $a3
    lui $at, %hi(small_letters_palette)
    sh $t2, %lo(small_letters_palette)($at)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t9, %hi(small_letters_palettes)
    sw $t7, 0x0($v0)
    lw $t9, %lo(small_letters_palettes)($t9)
    sll $t8, $t2, 5
    addu $t6, $t8, $t9
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE800                      # 0xE8000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF500                      # 0xF5000100
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t6, $t6, 0x100
    lui $t7, 0x700                       # 0x07000000
    sw $t7, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t8, $t8, 0xC000
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
7:
    lui $v1, %hi(gfx_next)
    lw $t8, 0x5C($sp)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    sll $t9, $t8, 2
    andi $t6, $t9, 0xFFF
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lw $t9, 0x58($sp)
    sll $t7, $t6, 12
    lui $at, 0xE400                      # 0xE4000000
    or $t8, $t7, $at
    sll $t6, $t9, 2
    andi $t7, $t6, 0xFFF
    or $t9, $t8, $t7
    sll $t6, $t3, 2
    andi $t8, $t6, 0xFFF
    sw $t9, 0x0($v0)
    sll $t9, $t4, 2
    andi $t6, $t9, 0xFFF
    sll $t7, $t8, 12
    or $t8, $t7, $t6
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xB400                      # 0xB4000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    sll $t7, $s0, 5
    andi $t6, $t7, 0xFFFF
    sll $t9, $t5, 21
    or $t8, $t9, $t6
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x400                       # 0x04000400
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0x400
    lui $t9, 0xB300                      # 0xB3000000
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
8:
    lw $s0, 0x8($sp)
    lw $s1, 0xC($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 80047E38 SmallLettersBegin
# WHAT IT DOES: Gets the small letters ready for a new frame.
# HOW: Finds their palettes and marks the picture and the palette as not loaded.
# Entry: nothing. Exit: small_letters_palettes, small_letters_missing, small_letters_palette.
.section .text.SmallLettersBegin, "ax", @progbits
.globl SmallLettersBegin
SmallLettersBegin:
    addiu $sp, $sp, -0x18
    lui $a0, %hi(loaded_blocks+0xC)
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0xC)($a0)
    jal MemoryAddress
     nop
    lw $t6, 0x4($v0)
    lui $at, %hi(small_letters_palettes)
    sll $t7, $t6, 3
    addu $t8, $t7, $v0
    addiu $t9, $t8, 0x8
    sw $t9, %lo(small_letters_palettes)($at)
    li $v1, -0x1
    lui $at, %hi(small_letters_missing)
    lw $ra, 0x14($sp)
    sh $v1, %lo(small_letters_missing)($at)
    lui $at, %hi(small_letters_palette)
    sh $v1, %lo(small_letters_palette)($at)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80047E88 SmallLetterDraw
# WHAT IT DOES: Draws one character of the small letters.
# HOW: Loads the picture first if this frame has not yet. The small letters
#   follow the 64 characters from the space on, 0x40 below their code; the
#   rest is 0x20 below, and what lies outside the first 64 is not drawn.
# Entry: the place from the view's middle, the character, the palette.
# Exit: small_letters_missing, small_letters_palette.
.section .text.SmallLetterDraw, "ax", @progbits
.globl SmallLetterDraw
SmallLetterDraw:
    addiu $sp, $sp, -0x70
    andi $t6, $a2, 0xFF
    slti $at, $t6, 0x61
    sw $ra, 0x1C($sp)
    sw $a0, 0x70($sp)
    sw $a1, 0x74($sp)
    sw $a2, 0x78($sp)
    sw $a3, 0x7C($sp)
    bne $at, $zero, 2f
     move $t4, $t6
    slti $at, $t6, 0x7B
    beq $at, $zero, 2f
     lui $t7, %hi(small_letters_missing)
    lh $t7, %lo(small_letters_missing)($t7)
    lui $a0, %hi(loaded_blocks+0xC)
    beq $t7, $zero, 1f
     addiu $v0, $t4, -0x40
    lh $a0, %lo(loaded_blocks+0xC)($a0)
    jal MemoryAddress
     sw $t6, 0x20($sp)
    lui $a0, %hi(gfx_next)
    addiu $a0, $a0, %lo(gfx_next)
    lw $v1, 0x0($a0)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    lbu $t9, 0xE($v0)
    lw $t4, 0x20($sp)
    sra $t5, $t9, 1
    addiu $t6, $t5, -0x1
    andi $t7, $t6, 0xFFF
    or $t8, $t7, $at
    sw $t8, 0x0($v1)
    lw $t9, 0x8($v0)
    lui $at, 0xF548                      # 0xF5480000
    addu $t5, $t9, $v0
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a0)
    nop
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    lbu $t7, 0xE($v0)
    nop
    addiu $t8, $t7, 0x1
    sra $t9, $t8, 1
    addiu $t5, $t9, 0x7
    sra $t6, $t5, 3
    andi $t7, $t6, 0x1FF
    sll $t8, $t7, 9
    lui $t5, 0x708                       # 0x07080200
    ori $t5, $t5, 0x200
    or $t9, $t8, $at
    sw $t9, 0x0($v1)
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0xF400                      # 0xF4000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    sw $t9, 0x0($v1)
    lbu $t5, 0xE($v0)
    lui $at, 0x700                       # 0x07000000
    sll $t6, $t5, 1
    lbu $t5, 0xF($v0)
    andi $t7, $t6, 0xFFF
    sll $t8, $t7, 12
    sll $t6, $t5, 2
    andi $t7, $t6, 0xFFF
    or $t9, $t8, $at
    or $t8, $t9, $t7
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    lbu $t7, 0xE($v0)
    nop
    addiu $t8, $t7, 0x1
    sra $t5, $t8, 1
    addiu $t6, $t5, 0x7
    sra $t9, $t6, 3
    andi $t7, $t9, 0x1FF
    sll $t8, $t7, 9
    lui $t6, 0x8                         # 0x00080200
    ori $t6, $t6, 0x200
    or $t5, $t8, $at
    sw $t5, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t7, 0xF200                      # 0xF2000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    sw $t7, 0x0($v1)
    lbu $t8, 0xE($v0)
    lbu $t7, 0xF($v0)
    sll $t5, $t8, 2
    andi $t6, $t5, 0xFFF
    sll $t8, $t7, 2
    andi $t5, $t8, 0xFFF
    sll $t9, $t6, 12
    or $t6, $t9, $t5
    lui $at, %hi(small_letters_missing)
    sw $t6, 0x4($v1)
    sh $zero, %lo(small_letters_missing)($at)
    lui $at, %hi(small_letters_palette)
    li $t7, -0x1
    sh $t7, %lo(small_letters_palette)($at)
    addiu $v0, $t4, -0x40
1:
    andi $a2, $v0, 0x7
    sll $t5, $a2, 3
    andi $a2, $t5, 0xFFFF
    lhu $t5, 0x7E($sp)
    lh $a0, 0x72($sp)
    lh $a1, 0x76($sp)
    andi $a3, $v0, 0x38
    jal SmallLetterCell
     sw $t5, 0x10($sp)
    b 5f
     lw $ra, 0x1C($sp)
2:
    lui $t6, %hi(small_letters_missing)
    lh $t6, %lo(small_letters_missing)($t6)
    lui $a0, %hi(loaded_blocks+0xC)
    beq $t6, $zero, 3f
     addiu $v0, $t4, -0x20
    lh $a0, %lo(loaded_blocks+0xC)($a0)
    jal MemoryAddress
     sw $t4, 0x20($sp)
    lui $a0, %hi(gfx_next)
    addiu $a0, $a0, %lo(gfx_next)
    lw $v1, 0x0($a0)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    lbu $t8, 0xE($v0)
    lw $t4, 0x20($sp)
    sra $t9, $t8, 1
    addiu $t5, $t9, -0x1
    andi $t6, $t5, 0xFFF
    or $t7, $t6, $at
    sw $t7, 0x0($v1)
    lw $t8, 0x8($v0)
    lui $at, 0xF548                      # 0xF5480000
    addu $t9, $t8, $v0
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a0)
    nop
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a0)
    lbu $t6, 0xE($v0)
    nop
    addiu $t7, $t6, 0x1
    sra $t8, $t7, 1
    addiu $t9, $t8, 0x7
    sra $t5, $t9, 3
    andi $t6, $t5, 0x1FF
    sll $t7, $t6, 9
    lui $t9, 0x708                       # 0x07080200
    ori $t9, $t9, 0x200
    or $t8, $t7, $at
    sw $t8, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0xF400                      # 0xF4000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    sw $t8, 0x0($v1)
    lbu $t9, 0xE($v0)
    lui $at, 0x700                       # 0x07000000
    sll $t5, $t9, 1
    lbu $t9, 0xF($v0)
    andi $t6, $t5, 0xFFF
    sll $t7, $t6, 12
    sll $t5, $t9, 2
    andi $t6, $t5, 0xFFF
    or $t8, $t7, $at
    or $t7, $t8, $t6
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t5, 0xE700                      # 0xE7000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    lbu $t6, 0xE($v0)
    nop
    addiu $t7, $t6, 0x1
    sra $t9, $t7, 1
    addiu $t5, $t9, 0x7
    sra $t8, $t5, 3
    andi $t6, $t8, 0x1FF
    sll $t7, $t6, 9
    lui $t5, 0x8                         # 0x00080200
    ori $t5, $t5, 0x200
    or $t9, $t7, $at
    sw $t9, 0x0($v1)
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t6, 0xF200                      # 0xF2000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    sw $t6, 0x0($v1)
    lbu $t7, 0xE($v0)
    lbu $t6, 0xF($v0)
    sll $t9, $t7, 2
    andi $t5, $t9, 0xFFF
    sll $t7, $t6, 2
    andi $t9, $t7, 0xFFF
    sll $t8, $t5, 12
    or $t5, $t8, $t9
    lui $at, %hi(small_letters_missing)
    sw $t5, 0x4($v1)
    sh $zero, %lo(small_letters_missing)($at)
    lui $at, %hi(small_letters_palette)
    li $t6, -0x1
    sh $t6, %lo(small_letters_palette)($at)
    addiu $v0, $t4, -0x20
3:
    sltiu $at, $v0, 0x40
    beq $at, $zero, 4f
     andi $a2, $v0, 0x7
    sll $t9, $a2, 3
    andi $a2, $t9, 0xFFFF
    lhu $t9, 0x7E($sp)
    lh $a0, 0x72($sp)
    lh $a1, 0x76($sp)
    andi $a3, $v0, 0x38
    jal SmallLetterCell
     sw $t9, 0x10($sp)
4:
    lw $ra, 0x1C($sp)
5:
    addiu $sp, $sp, 0x70
    jr $ra
     nop

# @routine 80048278 SmallLettersWrite
# WHAT IT DOES: Writes a text in the small letters.
# HOW: Eight pixels a character; a newline goes back to the start and down.
# Entry: the place from the view's middle, the text, the palette. Exit: nothing.
.section .text.SmallLettersWrite, "ax", @progbits
.globl SmallLettersWrite
SmallLettersWrite:
    addiu $sp, $sp, -0x30
    sw $s4, 0x24($sp)
    sw $ra, 0x2C($sp)
    sw $s5, 0x28($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    sw $a0, 0x30($sp)
    sw $a1, 0x34($sp)
    sw $a3, 0x3C($sp)
    lbu $t9, 0x0($a2)
    sll $s4, $a0, 16
    sra $s0, $s4, 16
    sll $t7, $a1, 16
    sra $s2, $t7, 16
    move $s4, $s0
    andi $s5, $a3, 0xFFFF
    beq $t9, $zero, 4f
     move $s1, $a2
    andi $a2, $t9, 0xFF
    li $s3, 0xA
1:
    bne $s3, $a2, 2f
     sll $a0, $s0, 16
    move $s0, $s4
    b 3f
     addiu $s2, $s2, 0x8
2:
    sll $a1, $s2, 16
    sra $t1, $a1, 16
    sra $t0, $a0, 16
    move $a0, $t0
    move $a1, $t1
    jal SmallLetterDraw
     andi $a3, $s5, 0xFFFF
    addiu $s0, $s0, 0x8
3:
    lbu $a2, 0x1($s1)
    addiu $s1, $s1, 0x1
    bne $a2, $zero, 1b
     nop
4:
    lw $ra, 0x2C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30
