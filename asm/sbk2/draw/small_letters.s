# The small letters: 8 by 8 dots, 64 of them on one picture that stays loaded while only letters are drawn.

.set noreorder
.set noat
.set nomacro

# @routine 800680F0 SmallLettersSet
# WHAT IT DOES: Takes over the file of the small letters.
# HOW: Looks up its first picture and keeps where that and its palettes lie.
# Entry: the file. Exit: small_letters_texels, small_letters_palettes.
.section .text.SmallLettersSet, "ax", @progbits
.globl SmallLettersSet
SmallLettersSet:
    addiu $sp, $sp, -0x28
    addu $a1, $zero, $zero
    sw $ra, 0x20($sp)
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lw $v0, 0x10($sp)
    lw $v1, 0x14($sp)
    lui $at, %hi(small_letters_texels)
    sw $v0, %lo(small_letters_texels)($at)
    lui $at, %hi(small_letters_palettes)
    sw $v1, %lo(small_letters_palettes)($at)
    lw $ra, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80068128 SmallLettersDraw
# WHAT IT DOES: Draws a text in the small letters.
# HOW: Loads their picture unless letters were drawn just before, and the palette when it is another one. Each letter
#   from '!' to '_' is a rectangle, cut at the left and the top of the view; one that starts past the right or the
#   bottom is left out.
# Entry: the text's record. Exit: draw_list_end moves on; drawn_last, small_letters_palette_loaded say what is loaded.
.section .text.SmallLettersDraw, "ax", @progbits
.globl SmallLettersDraw
SmallLettersDraw:
    addiu $sp, $sp, -0x48
    lui $t2, %hi(view_now_kind)
    addiu $t2, $t2, %lo(view_now_kind)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0x0($t2)
    beq $v0, $zero, 1f
     addu $s2, $a0, $zero
    lui $a1, 0xD700                      # 0xD7000002
    ori $a1, $a1, 0x2
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, 0x8000                      # 0x80008000
    ori $a0, $a0, 0x8000
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a1, 0x0($v1)
    sw $a0, 0x4($v1)
1:
    lw $t3, 0x8($s2)
    lhu $t4, 0x2($s2)
    lhu $s1, 0x0($s2)
    lbu $v0, 0x0($t3)
    beq $v0, $zero, 16f
     sh $t4, 0x6($sp)
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    li $v0, 0x1
    beq $v1, $v0, 2f
     lui $a1, 0x708                       # 0x07080200
    ori $a1, $a1, 0x200
    lui $a2, 0x73F                       # 0x073FF200
    ori $a2, $a2, 0xF200
    lui $t0, 0xF540                      # 0xF5400800
    ori $t0, $t0, 0x800
    lui $a3, 0x8                         # 0x00080200
    ori $a3, $a3, 0x200
    lui $t1, 0xF                         # 0x000FC0FC
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a0, %hi(small_letters_texels)
    lw $a0, %lo(small_letters_texels)($a0)
    ori $t1, $t1, 0xC0FC
    li $v1, 0x1
    lui $at, %hi(drawn_last)
    sh $v1, %lo(drawn_last)($at)
    li $v1, -0x1
    lui $at, %hi(small_letters_palette_loaded)
    sb $v1, %lo(small_letters_palette_loaded)($at)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xDE00                      # 0xDE000000
    sw $v1, 0x0($v0)
    lui $v1, %hi(small_letters_setup)
    addiu $v1, $v1, %lo(small_letters_setup)
    sw $v1, 0x4($v0)
    addiu $v1, $v0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD50                      # 0xFD500000
    sw $v1, 0x8($v0)
    addiu $v1, $v0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF550                      # 0xF5500000
    sw $v1, 0x10($v0)
    addiu $v1, $v0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x18($v0)
    addiu $v1, $v0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF300                      # 0xF3000000
    sw $v1, 0x20($v0)
    addiu $v1, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE700                      # 0xE7000000
    sw $v1, 0x28($v0)
    addiu $v1, $v0, 0x38
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x40
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF200                      # 0xF2000000
    sw $a0, 0xC($v0)
    sw $a1, 0x14($v0)
    sw $zero, 0x1C($v0)
    sw $a2, 0x24($v0)
    sw $zero, 0x2C($v0)
    sw $t0, 0x30($v0)
    sw $a3, 0x34($v0)
    sw $v1, 0x38($v0)
    sw $t1, 0x3C($v0)
2:
    lui $v0, %hi(small_letters_palette_loaded)
    lb $v0, %lo(small_letters_palette_loaded)($v0)
    lhu $t0, 0x4($s2)
    beq $v0, $t0, 3f
     lui $a2, 0xF500                      # 0xF5000100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, %hi(small_letters_palettes)
    lw $a1, %lo(small_letters_palettes)($a1)
    ori $a2, $a2, 0x100
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
    lhu $a0, 0x4($s2)
    lui $a3, 0x703                       # 0x0703C000
    ori $a3, $a3, 0xC000
    lui $at, %hi(small_letters_palette_loaded)
    sb $t0, %lo(small_letters_palette_loaded)($at)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE800                      # 0xE8000000
    sw $v1, 0x8($v0)
    addiu $v1, $v0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0x700                       # 0x07000000
    sw $v1, 0x14($v0)
    addiu $v1, $v0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x18($v0)
    addiu $v1, $v0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF000                      # 0xF0000000
    sw $v1, 0x20($v0)
    addiu $v1, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE700                      # 0xE7000000
    sw $zero, 0xC($v0)
    sw $a2, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a3, 0x24($v0)
    sw $v1, 0x28($v0)
    sw $zero, 0x2C($v0)
    sll $a0, $a0, 5
    addu $a1, $a1, $a0
    sw $a1, 0x4($v0)
3:
    lw $t3, 0x8($s2)
    lbu $v1, 0x0($t3)
    beq $v1, $zero, 16f
     lui $fp, 0xFD10                      # 0xFD100000
    lui $s7, 0xE800                      # 0xE8000000
    lui $t9, 0xF500                      # 0xF5000100
    ori $t9, $t9, 0x100
    lui $s6, 0x700                       # 0x07000000
    lui $s5, 0xE600                      # 0xE6000000
    lui $s4, 0xF000                      # 0xF0000000
    lui $t8, 0x703                       # 0x0703C000
    ori $t8, $t8, 0xC000
    lui $s3, 0xE700                      # 0xE7000000
    addiu $s0, $t2, -0x4
    andi $a0, $v1, 0xFF
4:
    sltiu $v0, $a0, 0x20
    beq $v0, $zero, 10f
     li $v0, 0xA
    bne $a0, $v0, 5f
     li $v0, 0x1
    lhu $t4, 0x6($sp)
    lhu $s1, 0x0($s2)
    addiu $t4, $t4, 0x8
    sh $t4, 0x6($sp)
5:
    bne $a0, $v0, 6f
     nop
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, %hi(small_letters_palettes)
    lw $a0, %lo(small_letters_palettes)($a0)
    addiu $v0, $v1, 0x8
    addiu $a0, $a0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x30
    sw $fp, 0x0($v1)
    sw $a0, 0x4($v1)
    sw $s7, 0x8($v1)
    sw $zero, 0xC($v1)
    sw $t9, 0x10($v1)
    sw $s6, 0x14($v1)
    sw $s5, 0x18($v1)
    sw $zero, 0x1C($v1)
    sw $s4, 0x20($v1)
    sw $t8, 0x24($v1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $s3, 0x28($v1)
    sw $zero, 0x2C($v1)
6:
    lbu $v1, 0x0($t3)
    li $v0, 0x2
    bne $v1, $v0, 7f
     li $v0, 0x3
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, %hi(small_letters_palettes)
    lw $a0, %lo(small_letters_palettes)($a0)
    addiu $v0, $v1, 0x8
    addiu $a0, $a0, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x30
    sw $fp, 0x0($v1)
    sw $a0, 0x4($v1)
    sw $s7, 0x8($v1)
    sw $zero, 0xC($v1)
    sw $t9, 0x10($v1)
    sw $s6, 0x14($v1)
    sw $s5, 0x18($v1)
    sw $zero, 0x1C($v1)
    sw $s4, 0x20($v1)
    sw $t8, 0x24($v1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $s3, 0x28($v1)
    sw $zero, 0x2C($v1)
    lbu $v1, 0x0($t3)
    li $v0, 0x3
7:
    bne $v1, $v0, 8f
     nop
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, %hi(small_letters_palettes)
    lw $a0, %lo(small_letters_palettes)($a0)
    addiu $v0, $v1, 0x8
    addiu $a0, $a0, 0x60
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x30
    sw $fp, 0x0($v1)
    sw $a0, 0x4($v1)
    sw $s7, 0x8($v1)
    sw $zero, 0xC($v1)
    sw $t9, 0x10($v1)
    sw $s6, 0x14($v1)
    sw $s5, 0x18($v1)
    sw $zero, 0x1C($v1)
    sw $s4, 0x20($v1)
    sw $t8, 0x24($v1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $s3, 0x28($v1)
    sw $zero, 0x2C($v1)
8:
    lbu $v1, 0x0($t3)
    li $v0, 0x4
    bne $v1, $v0, 9f
     li $v0, 0x7
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, %hi(small_letters_palettes)
    lw $a0, %lo(small_letters_palettes)($a0)
    addiu $v0, $v1, 0x8
    addiu $a0, $a0, 0x80
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x30
    sw $fp, 0x0($v1)
    sw $a0, 0x4($v1)
    sw $s7, 0x8($v1)
    sw $zero, 0xC($v1)
    sw $t9, 0x10($v1)
    sw $s6, 0x14($v1)
    sw $s5, 0x18($v1)
    sw $zero, 0x1C($v1)
    sw $s4, 0x20($v1)
    sw $t8, 0x24($v1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $s3, 0x28($v1)
    sw $zero, 0x2C($v1)
    lbu $v1, 0x0($t3)
    li $v0, 0x7
9:
    bnel $v1, $v0, 15f
     addiu $t3, $t3, 0x1
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, %hi(small_letters_palettes)
    lw $a0, %lo(small_letters_palettes)($a0)
    addiu $v0, $v1, 0x8
    addiu $a0, $a0, 0xE0
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x30
    sw $fp, 0x0($v1)
    sw $a0, 0x4($v1)
    sw $s7, 0x8($v1)
    sw $zero, 0xC($v1)
    sw $t9, 0x10($v1)
    sw $s6, 0x14($v1)
    sw $s5, 0x18($v1)
    sw $zero, 0x1C($v1)
    sw $s4, 0x20($v1)
    sw $t8, 0x24($v1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $s3, 0x28($v1)
    j 14f
     sw $zero, 0x2C($v1)
10:
    addiu $t2, $v1, -0x20
    andi $v0, $t2, 0xFF
    sltu $v1, $zero, $v0
    sltiu $v0, $v0, 0x40
    and $v1, $v1, $v0
    beq $v1, $zero, 13f
     addu $t7, $zero, $zero
    lhu $v0, 0x0($s0)
    addu $t6, $zero, $zero
    lhu $v1, 0x2($s0)
    lhu $t4, 0x6($sp)
    addu $a1, $s1, $v0
    addu $a3, $a1, $zero
    addu $a2, $t4, $v1
    addu $t0, $a2, $zero
    addiu $t4, $a1, 0x8
    addiu $t5, $a2, 0x8
    sw $t4, 0x1C($sp)
    lh $v1, -0x8($s0)
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    beq $v0, $zero, 11f
     addu $a0, $v1, $zero
    subu $t6, $a0, $a1
    addu $a3, $a0, $zero
11:
    lh $v1, -0x6($s0)
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    beq $v0, $zero, 12f
     addu $a0, $v1, $zero
    subu $t7, $a0, $a2
    addu $t0, $a0, $zero
12:
    lh $v1, -0x4($s0)
    sll $v0, $a3, 16
    sra $t1, $v0, 16
    slt $v1, $v1, $t1
    bnel $v1, $zero, 14f
     addiu $s1, $s1, 0x8
    lh $v1, -0x2($s0)
    sll $v0, $t0, 16
    sra $t0, $v0, 16
    lw $t4, 0x1C($sp)
    slt $v1, $v1, $t0
    xori $v1, $v1, 0x1
    sll $v0, $t4, 16
    sra $a3, $v0, 16
    slt $v0, $t1, $a3
    and $v1, $v1, $v0
    beq $v1, $zero, 13f
     sll $v0, $t5, 16
    sra $a0, $v0, 16
    slt $v0, $t0, $a0
    beq $v0, $zero, 13f
     lui $a2, 0x400                       # 0x04000400
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    ori $a2, $a2, 0x400
    sll $v1, $a3, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $a0, 2
    andi $v0, $v0, 0xFFF
    lui $a0, 0xE400                      # 0xE4000000
    or $v0, $v0, $a0
    or $v1, $v1, $v0
    sw $v1, 0x0($a1)
    sll $v1, $t1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    sll $v0, $t0, 2
    andi $v0, $v0, 0xFFF
    or $v1, $v1, $v0
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sw $v1, 0x4($a1)
    andi $v1, $t2, 0x7
    sll $v1, $v1, 3
    addu $v1, $t6, $v1
    sw $v0, 0x8($a1)
    andi $v0, $t2, 0x38
    addu $v0, $t7, $v0
    sll $v1, $v1, 21
    sll $v0, $v0, 5
    andi $v0, $v0, 0xFFE0
    or $v1, $v1, $v0
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($a1)
    sw $v0, 0x10($a1)
    sw $a2, 0x14($a1)
13:
    addiu $s1, $s1, 0x8
14:
    addiu $t3, $t3, 0x1
15:
    lbu $v1, 0x0($t3)
    bne $v1, $zero, 4b
     andi $a0, $v1, 0xFF
16:
    lw $fp, 0x40($sp)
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

# @routine 800688D4 SmallLettersShow
# WHAT IT DOES: Asks for a text in the small letters to be drawn in a view.
# HOW: Copies the text and makes its record, both in the frame's own memory. Without that it is not drawn.
# Entry: its place from the middle of the view, the palette, the text, the view, the layer. Exit: nothing.
.section .text.SmallLettersShow, "ax", @progbits
.globl SmallLettersShow
SmallLettersShow:
    addiu $sp, $sp, -0x30
    sw $s2, 0x18($sp)
    addu $s2, $a3, $zero
    sw $s0, 0x10($sp)
    addu $s0, $zero, $zero
    sw $s5, 0x24($sp)
    addu $s5, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    lbu $v0, 0x0($s2)
    addu $s3, $a1, $zero
    beq $v0, $zero, 2f
     addu $s4, $a2, $zero
    addu $v1, $s2, $zero
1:
    addiu $v1, $v1, 0x1
    lbu $v0, 0x0($v1)
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x1
2:
    addiu $s0, $s0, 0x1
    jal NodeAllocAny
     addu $a0, $s0, $zero
    addu $s1, $v0, $zero
    beq $s1, $zero, 5f
     nop
    blez $s0, 4f
     addu $v1, $s1, $zero
    addu $a3, $s2, $zero
    addu $a0, $s0, $s1
3:
    lbu $v0, 0x0($a3)
    sb $v0, 0x0($v1)
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $a0
    bne $v0, $zero, 3b
     addiu $a3, $a3, 0x1
4:
    jal NodeAllocAny
     li $a0, 0xC
    beq $v0, $zero, 5f
     nop
    lhu $a0, 0x42($sp)
    sh $s5, 0x0($v0)
    sh $s3, 0x2($v0)
    sh $s4, 0x4($v0)
    sw $s1, 0x8($v0)
    lbu $a1, 0x47($sp)
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    jal DrawAdd
     addu $a3, $v0, $zero
5:
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800689C0 SmallLettersDrawDark
# WHAT IT DOES: Draws a text in the small letters, darkened as the record says.
# HOW: As SmallLettersDraw, with the colours multiplied by a gray, which is taken off again behind the text. Palette 0xFF
#   is the one that is mixed while the game runs.
# Entry: the text's record. Exit: draw_list_end moves on; drawn_last, small_letters_palette_loaded say what is loaded.
.section .text.SmallLettersDrawDark, "ax", @progbits
.globl SmallLettersDrawDark
SmallLettersDrawDark:
    lui $v0, %hi(view_now_kind)
    lh $v0, %lo(view_now_kind)($v0)
    addiu $sp, $sp, -0x48
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    beq $v0, $zero, 1f
     sw $s0, 0x20($sp)
    lui $a1, 0xD700                      # 0xD7000002
    ori $a1, $a1, 0x2
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, 0x8000                      # 0x80008000
    ori $a0, $a0, 0x8000
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a1, 0x0($v1)
    sw $a0, 0x4($v1)
1:
    lw $t3, 0x8($s1)
    lhu $t4, 0x2($s1)
    lhu $s7, 0x0($s1)
    lbu $v0, 0x0($t3)
    beq $v0, $zero, 18f
     sh $t4, 0x6($sp)
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    li $v0, 0x1
    beq $v1, $v0, 2f
     lui $a1, 0x708                       # 0x07080200
    ori $a1, $a1, 0x200
    lui $a2, 0x73F                       # 0x073FF200
    ori $a2, $a2, 0xF200
    lui $t0, 0xF540                      # 0xF5400800
    ori $t0, $t0, 0x800
    lui $a3, 0x8                         # 0x00080200
    ori $a3, $a3, 0x200
    lui $t1, 0xF                         # 0x000FC0FC
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a0, %hi(small_letters_texels)
    lw $a0, %lo(small_letters_texels)($a0)
    ori $t1, $t1, 0xC0FC
    li $v1, 0x1
    lui $at, %hi(drawn_last)
    sh $v1, %lo(drawn_last)($at)
    li $v1, -0x1
    lui $at, %hi(small_letters_palette_loaded)
    sb $v1, %lo(small_letters_palette_loaded)($at)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xDE00                      # 0xDE000000
    sw $v1, 0x0($v0)
    lui $v1, %hi(small_letters_setup)
    addiu $v1, $v1, %lo(small_letters_setup)
    sw $v1, 0x4($v0)
    addiu $v1, $v0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD50                      # 0xFD500000
    sw $v1, 0x8($v0)
    addiu $v1, $v0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF550                      # 0xF5500000
    sw $v1, 0x10($v0)
    addiu $v1, $v0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x18($v0)
    addiu $v1, $v0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF300                      # 0xF3000000
    sw $v1, 0x20($v0)
    addiu $v1, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE700                      # 0xE7000000
    sw $v1, 0x28($v0)
    addiu $v1, $v0, 0x38
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x40
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF200                      # 0xF2000000
    sw $a0, 0xC($v0)
    sw $a1, 0x14($v0)
    sw $zero, 0x1C($v0)
    sw $a2, 0x24($v0)
    sw $zero, 0x2C($v0)
    sw $t0, 0x30($v0)
    sw $a3, 0x34($v0)
    sw $v1, 0x38($v0)
    sw $t1, 0x3C($v0)
2:
    lui $a3, %hi(draw_list_end)
    lw $a3, %lo(draw_list_end)($a3)
    lui $v1, 0xFC11                      # 0xFC11FE23
    ori $v1, $v1, 0xFE23
    lui $t0, 0xE700                      # 0xE7000000
    addiu $v0, $a3, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a3, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    li $v0, -0xC07
    sw $v0, 0xC($a3)
    addiu $v0, $a3, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFA00                      # 0xFA000000
    sw $t0, 0x0($a3)
    sw $zero, 0x4($a3)
    sw $v1, 0x8($a3)
    sw $v0, 0x10($a3)
    lbu $v1, 0x7($s1)
    sll $v0, $v1, 24
    sll $a0, $v1, 16
    or $v0, $v0, $a0
    sll $v1, $v1, 8
    or $v0, $v0, $v1
    ori $v0, $v0, 0xFF
    sw $v0, 0x14($a3)
    lui $v0, %hi(small_letters_palette_loaded)
    lb $v0, %lo(small_letters_palette_loaded)($v0)
    lhu $a0, 0x4($s1)
    beq $v0, $a0, 4f
     li $v0, 0xFF
    lhu $v1, 0x4($s1)
    lui $at, %hi(small_letters_palette_loaded)
    sb $a0, %lo(small_letters_palette_loaded)($at)
    bne $v1, $v0, 3f
     lui $a1, 0xF500                      # 0xF5000000
    lui $v1, 0xF500                      # 0xF5000100
    ori $v1, $v1, 0x100
    lui $a0, 0x703                       # 0x0703C000
    ori $a0, $a0, 0xC000
    addiu $v0, $a3, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFD10                      # 0xFD100000
    sw $v0, 0x18($a3)
    lui $v0, %hi(white_palette)
    addiu $v0, $v0, %lo(white_palette)
    sw $v0, 0x1C($a3)
    addiu $v0, $a3, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x20($a3)
    addiu $v0, $a3, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x2C($a3)
    addiu $v0, $a3, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x30($a3)
    addiu $v0, $a3, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF000                      # 0xF0000000
    sw $v0, 0x38($a3)
    addiu $v0, $a3, 0x48
    sw $zero, 0x24($a3)
    sw $v1, 0x28($a3)
    sw $zero, 0x34($a3)
    sw $a0, 0x3C($a3)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $t0, 0x40($a3)
    j 4f
     sw $zero, 0x44($a3)
3:
    ori $a1, $a1, 0x100
    lui $a2, 0x703                       # 0x0703C000
    lui $v0, 0xFD10                      # 0xFD100000
    sw $v0, 0x18($a3)
    lhu $v1, 0x4($s1)
    lui $a0, %hi(small_letters_palettes)
    lw $a0, %lo(small_letters_palettes)($a0)
    ori $a2, $a2, 0xC000
    addiu $v0, $a3, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a3, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x20($a3)
    addiu $v0, $a3, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x2C($a3)
    addiu $v0, $a3, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x30($a3)
    addiu $v0, $a3, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF000                      # 0xF0000000
    sw $v0, 0x38($a3)
    addiu $v0, $a3, 0x48
    sw $zero, 0x24($a3)
    sw $a1, 0x28($a3)
    sw $zero, 0x34($a3)
    sw $a2, 0x3C($a3)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $t0, 0x40($a3)
    sw $zero, 0x44($a3)
    sll $v1, $v1, 5
    addu $a0, $a0, $v1
    sw $a0, 0x1C($a3)
4:
    lw $t3, 0x8($s1)
    lbu $v1, 0x0($t3)
    beq $v1, $zero, 17f
     lui $a1, 0xFC60                      # 0xFC600000
    lui $fp, 0xFD10                      # 0xFD100000
    lui $s6, 0xE800                      # 0xE8000000
    lui $t9, 0xF500                      # 0xF5000100
    ori $t9, $t9, 0x100
    lui $s5, 0x700                       # 0x07000000
    lui $s4, 0xE600                      # 0xE6000000
    lui $s3, 0xF000                      # 0xF0000000
    lui $t8, 0x703                       # 0x0703C000
    ori $t8, $t8, 0xC000
    lui $s2, 0xE700                      # 0xE7000000
    lui $s0, %hi(clip_middle_x)
    addiu $s0, $s0, %lo(clip_middle_x)
    andi $a0, $v1, 0xFF
5:
    sltiu $v0, $a0, 0x20
    beq $v0, $zero, 11f
     li $v0, 0xA
    bne $a0, $v0, 6f
     li $v0, 0x1
    lhu $t4, 0x6($sp)
    lhu $s7, 0x0($s1)
    addiu $t4, $t4, 0x8
    sh $t4, 0x6($sp)
6:
    bne $a0, $v0, 7f
     nop
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, %hi(small_letters_palettes)
    lw $a0, %lo(small_letters_palettes)($a0)
    addiu $v0, $v1, 0x8
    addiu $a0, $a0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x30
    sw $fp, 0x0($v1)
    sw $a0, 0x4($v1)
    sw $s6, 0x8($v1)
    sw $zero, 0xC($v1)
    sw $t9, 0x10($v1)
    sw $s5, 0x14($v1)
    sw $s4, 0x18($v1)
    sw $zero, 0x1C($v1)
    sw $s3, 0x20($v1)
    sw $t8, 0x24($v1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $s2, 0x28($v1)
    sw $zero, 0x2C($v1)
7:
    lbu $v1, 0x0($t3)
    li $v0, 0x2
    bne $v1, $v0, 8f
     li $v0, 0x3
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, %hi(small_letters_palettes)
    lw $a0, %lo(small_letters_palettes)($a0)
    addiu $v0, $v1, 0x8
    addiu $a0, $a0, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x30
    sw $fp, 0x0($v1)
    sw $a0, 0x4($v1)
    sw $s6, 0x8($v1)
    sw $zero, 0xC($v1)
    sw $t9, 0x10($v1)
    sw $s5, 0x14($v1)
    sw $s4, 0x18($v1)
    sw $zero, 0x1C($v1)
    sw $s3, 0x20($v1)
    sw $t8, 0x24($v1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $s2, 0x28($v1)
    sw $zero, 0x2C($v1)
    lbu $v1, 0x0($t3)
    li $v0, 0x3
8:
    bne $v1, $v0, 9f
     nop
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, %hi(small_letters_palettes)
    lw $a0, %lo(small_letters_palettes)($a0)
    addiu $v0, $v1, 0x8
    addiu $a0, $a0, 0x60
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x30
    sw $fp, 0x0($v1)
    sw $a0, 0x4($v1)
    sw $s6, 0x8($v1)
    sw $zero, 0xC($v1)
    sw $t9, 0x10($v1)
    sw $s5, 0x14($v1)
    sw $s4, 0x18($v1)
    sw $zero, 0x1C($v1)
    sw $s3, 0x20($v1)
    sw $t8, 0x24($v1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $s2, 0x28($v1)
    sw $zero, 0x2C($v1)
9:
    lbu $v1, 0x0($t3)
    li $v0, 0x4
    bne $v1, $v0, 10f
     li $v0, 0x7
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, %hi(small_letters_palettes)
    lw $a0, %lo(small_letters_palettes)($a0)
    addiu $v0, $v1, 0x8
    addiu $a0, $a0, 0x80
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x30
    sw $fp, 0x0($v1)
    sw $a0, 0x4($v1)
    sw $s6, 0x8($v1)
    sw $zero, 0xC($v1)
    sw $t9, 0x10($v1)
    sw $s5, 0x14($v1)
    sw $s4, 0x18($v1)
    sw $zero, 0x1C($v1)
    sw $s3, 0x20($v1)
    sw $t8, 0x24($v1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $s2, 0x28($v1)
    sw $zero, 0x2C($v1)
    lbu $v1, 0x0($t3)
    li $v0, 0x7
10:
    bnel $v1, $v0, 16f
     addiu $t3, $t3, 0x1
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, %hi(small_letters_palettes)
    lw $a0, %lo(small_letters_palettes)($a0)
    addiu $v0, $v1, 0x8
    addiu $a0, $a0, 0xE0
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x30
    sw $fp, 0x0($v1)
    sw $a0, 0x4($v1)
    sw $s6, 0x8($v1)
    sw $zero, 0xC($v1)
    sw $t9, 0x10($v1)
    sw $s5, 0x14($v1)
    sw $s4, 0x18($v1)
    sw $zero, 0x1C($v1)
    sw $s3, 0x20($v1)
    sw $t8, 0x24($v1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $s2, 0x28($v1)
    j 15f
     sw $zero, 0x2C($v1)
11:
    addiu $t2, $v1, -0x20
    andi $v0, $t2, 0xFF
    sltu $v1, $zero, $v0
    sltiu $v0, $v0, 0x40
    and $v1, $v1, $v0
    beq $v1, $zero, 14f
     addu $t7, $zero, $zero
    lhu $v0, 0x0($s0)
    addu $t6, $zero, $zero
    lhu $v1, 0x2($s0)
    lhu $t4, 0x6($sp)
    addu $a1, $s7, $v0
    addu $a3, $a1, $zero
    addu $a2, $t4, $v1
    addu $t0, $a2, $zero
    addiu $t4, $a1, 0x8
    addiu $t5, $a2, 0x8
    sw $t4, 0x1C($sp)
    lh $v1, -0x8($s0)
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    beq $v0, $zero, 12f
     addu $a0, $v1, $zero
    subu $t6, $a0, $a1
    addu $a3, $a0, $zero
12:
    lh $v1, -0x6($s0)
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    beq $v0, $zero, 13f
     addu $a0, $v1, $zero
    subu $t7, $a0, $a2
    addu $t0, $a0, $zero
13:
    lh $v1, -0x4($s0)
    sll $v0, $a3, 16
    sra $t1, $v0, 16
    slt $v1, $v1, $t1
    bnel $v1, $zero, 15f
     addiu $s7, $s7, 0x8
    lh $v1, -0x2($s0)
    sll $v0, $t0, 16
    sra $t0, $v0, 16
    lw $t4, 0x1C($sp)
    slt $v1, $v1, $t0
    xori $v1, $v1, 0x1
    sll $v0, $t4, 16
    sra $a3, $v0, 16
    slt $v0, $t1, $a3
    and $v1, $v1, $v0
    beq $v1, $zero, 14f
     sll $v0, $t5, 16
    sra $a0, $v0, 16
    slt $v0, $t0, $a0
    beq $v0, $zero, 14f
     lui $a2, 0x400                       # 0x04000400
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    ori $a2, $a2, 0x400
    sll $v1, $a3, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $a0, 2
    andi $v0, $v0, 0xFFF
    lui $a0, 0xE400                      # 0xE4000000
    or $v0, $v0, $a0
    or $v1, $v1, $v0
    sw $v1, 0x0($a1)
    sll $v1, $t1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    sll $v0, $t0, 2
    andi $v0, $v0, 0xFFF
    or $v1, $v1, $v0
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sw $v1, 0x4($a1)
    andi $v1, $t2, 0x7
    sll $v1, $v1, 3
    addu $v1, $t6, $v1
    sw $v0, 0x8($a1)
    andi $v0, $t2, 0x38
    addu $v0, $t7, $v0
    sll $v1, $v1, 21
    sll $v0, $v0, 5
    andi $v0, $v0, 0xFFE0
    or $v1, $v1, $v0
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($a1)
    sw $v0, 0x10($a1)
    sw $a2, 0x14($a1)
14:
    addiu $s7, $s7, 0x8
15:
    addiu $t3, $t3, 0x1
16:
    lbu $v1, 0x0($t3)
    bne $v1, $zero, 5b
     andi $a0, $v1, 0xFF
    lui $a1, 0xFC60                      # 0xFC60E2C1
17:
    ori $a1, $a1, 0xE2C1
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, 0xFFC7                      # 0xFFC7FFFF
    ori $a0, $a0, 0xFFFF
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($v1)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFA00                      # 0xFA000000
    sw $v0, 0x10($v1)
    li $v0, -0x1
    sw $zero, 0x4($v1)
    sw $a1, 0x8($v1)
    sw $a0, 0xC($v1)
    sw $v0, 0x14($v1)
18:
    lw $fp, 0x40($sp)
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
