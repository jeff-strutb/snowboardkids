# A line of digits and signs, drawn as pictures of a sheet: the times, the
# counts and the money of the race's display.

.set noreorder
.set noat
.set nomacro

# @routine 8003BD60 MarkTextDraw
# WHAT IT DOES: Draws a line of digits, 'G', ':', '"' and '\'' with the pictures of a sheet.
# HOW: Counts the letters that show and takes a record for each from the frame's memory. The bytes 1 to 4 set the
#   palette, a space only moves on. Solid ones are drawn with SheetSpriteDrawPalette, the others with SheetSpriteDrawFaded, whose palettes
#   count from 1.
# Entry: the text, its place, its alpha (0xFF is solid), the sheet, the view, the layer. Exit: nothing.
# @table 8009E4C8 MarkTextDraw_table1
# @table 8009E5E8 MarkTextDraw_table2
.section .text.MarkTextDraw, "ax", @progbits
.globl MarkTextDraw
MarkTextDraw:
    addiu $sp, $sp, -0x40
    sw $s7, 0x34($sp)
    addu $s7, $a0, $zero
    sw $s2, 0x20($sp)
    addu $s2, $a1, $zero
    sw $s0, 0x18($sp)
    addu $s0, $zero, $zero
    sw $s3, 0x24($sp)
    addu $s3, $zero, $zero
    sw $s6, 0x30($sp)
    addu $s6, $a2, $zero
    sw $fp, 0x38($sp)
    sw $ra, 0x3C($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s1, 0x1C($sp)
    lbu $v0, 0x0($s7)
    lhu $s5, 0x56($sp)
    lhu $s4, 0x5A($sp)
    beq $v0, $zero, 4f
     addu $fp, $a3, $zero
    li $a1, 0x20
1:
    lbu $v1, 0x0($a0)
    beq $v1, $zero, 2f
     slti $v0, $v1, 0x5
    bnel $v0, $zero, 3f
     addiu $a0, $a0, 0x1
    beql $v1, $a1, 3f
     addiu $a0, $a0, 0x1
2:
    addiu $s0, $s0, 0x1
    addiu $a0, $a0, 0x1
3:
    lbu $v0, 0x0($a0)
    bne $v0, $zero, 1b
     nop
4:
    sll $v0, $fp, 16
    sra $v0, $v0, 16
    li $v1, 0xFF
    bne $v0, $v1, 18f
     nop
    sll $a0, $s0, 1
    addu $a0, $a0, $s0
    jal NodeAllocAny
     sll $a0, $a0, 2
    lbu $v1, 0x0($s7)
    beq $v1, $zero, 34f
     addu $s1, $v0, $zero
    lui $fp, %hi(MarkTextDraw_table1)
    addiu $fp, $fp, %lo(MarkTextDraw_table1)
    addiu $s0, $s1, 0xA
    lbu $v0, 0x0($s7)
    addiu $v1, $v0, -0x1
5:
    sltiu $v0, $v1, 0x47
    beq $v0, $zero, 15f
     sll $v0, $v1, 2
    addu $v0, $v0, $fp
    lw $v0, 0x0($v0)
    jr $v0
     nop
6:
    j 17f
     li $s3, 0x1
7:
    j 17f
     li $s3, 0x2
8:
    j 17f
     li $s3, 0x3
9:
    j 17f
     li $s3, 0x4
10:
    j 17f
     addiu $s2, $s2, 0x8
11:
    li $v0, 0xA
    sh $v0, -0x2($s0)
    sh $s2, 0x0($s1)
    addiu $s2, $s2, 0x8
    andi $a0, $s5, 0xFFFF
    andi $a1, $s4, 0xFF
    sh $s6, -0x8($s0)
    lw $t0, 0x50($sp)
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    j 16f
     addu $a3, $s1, $zero
12:
    li $v0, 0xD
    sh $v0, -0x2($s0)
    sh $s2, 0x0($s1)
    addiu $s2, $s2, 0x8
    andi $a0, $s5, 0xFFFF
    andi $a1, $s4, 0xFF
    sh $s6, -0x8($s0)
    lw $t0, 0x50($sp)
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    j 16f
     addu $a3, $s1, $zero
13:
    li $v0, 0xB
    sh $v0, -0x2($s0)
    sh $s2, 0x0($s1)
    addiu $s2, $s2, 0x8
    andi $a0, $s5, 0xFFFF
    andi $a1, $s4, 0xFF
    sh $s6, -0x8($s0)
    lw $t0, 0x50($sp)
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    j 16f
     addu $a3, $s1, $zero
14:
    li $v0, 0xC
    sh $v0, -0x2($s0)
    sh $s2, 0x0($s1)
    addiu $s2, $s2, 0x8
    andi $a0, $s5, 0xFFFF
    andi $a1, $s4, 0xFF
    sh $s6, -0x8($s0)
    lw $t0, 0x50($sp)
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    j 16f
     addu $a3, $s1, $zero
15:
    andi $a0, $s5, 0xFFFF
    lbu $v0, 0x0($s7)
    andi $a1, $s4, 0xFF
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    addiu $v0, $v0, -0x30
    sh $v0, -0x2($s0)
    sh $s2, 0x0($s1)
    sh $s6, -0x8($s0)
    lw $t0, 0x50($sp)
    addu $a3, $s1, $zero
    addiu $s2, $s2, 0x8
16:
    sb $s3, 0x0($s0)
    jal DrawAdd
     sw $t0, -0x6($s0)
    addiu $s0, $s0, 0xC
    addiu $s1, $s1, 0xC
17:
    addiu $s7, $s7, 0x1
    lbu $v0, 0x0($s7)
    bne $v0, $zero, 5b
     addiu $v1, $v0, -0x1
    j 34f
     nop
18:
    jal NodeAllocAny
     sll $a0, $s0, 4
    addu $s1, $v0, $zero
    blez $s0, 20f
     addu $a0, $zero, $zero
    li $a1, 0xFF
    addu $v1, $s1, $zero
19:
    sb $zero, 0xC($v1)
    sb $zero, 0xD($v1)
    sb $fp, 0xE($v1)
    sh $a1, 0xA($v1)
    addiu $a0, $a0, 0x1
    slt $v0, $a0, $s0
    bne $v0, $zero, 19b
     addiu $v1, $v1, 0x10
20:
    lbu $v0, 0x0($s7)
    beq $v0, $zero, 34f
     addiu $s0, $s1, 0xD
    lbu $v0, 0x0($s7)
    addiu $v1, $v0, -0x1
21:
    sltiu $v0, $v1, 0x47
    beq $v0, $zero, 31f
     sll $v0, $v1, 2
    lui $at, %hi(MarkTextDraw_table2)
    addu $at, $at, $v0
    lw $v0, %lo(MarkTextDraw_table2)($at)
    jr $v0
     nop
22:
    j 33f
     li $s3, 0x1
23:
    j 33f
     li $s3, 0x2
24:
    j 33f
     li $s3, 0x3
25:
    j 33f
     li $s3, 0x4
26:
    j 33f
     addiu $s2, $s2, 0x8
27:
    li $v0, 0xA
    sh $v0, -0x5($s0)
    sh $s2, 0x0($s1)
    addiu $s2, $s2, 0x8
    andi $a0, $s5, 0xFFFF
    andi $a1, $s4, 0xFF
    lui $a2, %hi(SheetSpriteDrawFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawFaded)
    sh $s6, -0xB($s0)
    lw $t0, 0x50($sp)
    j 32f
     addu $a3, $s1, $zero
28:
    li $v0, 0xD
    sh $v0, -0x5($s0)
    sh $s2, 0x0($s1)
    addiu $s2, $s2, 0x8
    andi $a0, $s5, 0xFFFF
    andi $a1, $s4, 0xFF
    lui $a2, %hi(SheetSpriteDrawFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawFaded)
    sh $s6, -0xB($s0)
    lw $t0, 0x50($sp)
    j 32f
     addu $a3, $s1, $zero
29:
    li $v0, 0xB
    sh $v0, -0x5($s0)
    sh $s2, 0x0($s1)
    addiu $s2, $s2, 0x8
    andi $a0, $s5, 0xFFFF
    andi $a1, $s4, 0xFF
    lui $a2, %hi(SheetSpriteDrawFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawFaded)
    sh $s6, -0xB($s0)
    lw $t0, 0x50($sp)
    j 32f
     addu $a3, $s1, $zero
30:
    li $v0, 0xC
    sh $v0, -0x5($s0)
    sh $s2, 0x0($s1)
    addiu $s2, $s2, 0x8
    andi $a0, $s5, 0xFFFF
    andi $a1, $s4, 0xFF
    lui $a2, %hi(SheetSpriteDrawFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawFaded)
    sh $s6, -0xB($s0)
    lw $t0, 0x50($sp)
    j 32f
     addu $a3, $s1, $zero
31:
    andi $a0, $s5, 0xFFFF
    andi $a1, $s4, 0xFF
    lbu $v0, 0x0($s7)
    lui $a2, %hi(SheetSpriteDrawFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawFaded)
    addu $a3, $s1, $zero
    addiu $v0, $v0, -0x30
    sh $v0, -0x5($s0)
    sh $s2, 0x0($s1)
    sh $s6, -0xB($s0)
    lw $t0, 0x50($sp)
    addiu $s2, $s2, 0x8
32:
    addiu $v0, $s3, 0x1
    sb $v0, 0x0($s0)
    jal DrawAdd
     sw $t0, -0x9($s0)
    addiu $s0, $s0, 0x10
    addiu $s1, $s1, 0x10
33:
    addiu $s7, $s7, 0x1
    lbu $v0, 0x0($s7)
    bne $v0, $zero, 21b
     addiu $v1, $v0, -0x1
34:
    lw $ra, 0x3C($sp)
    lw $fp, 0x38($sp)
    lw $s7, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x40
.section .rodata.MarkTextDraw_table1, "a", @progbits
MarkTextDraw_table1:
    .word 6b
    .word 7b
    .word 8b
    .word 9b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 10b
    .word 15b
    .word 13b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 14b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 12b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 15b
    .word 11b
.section .rodata.MarkTextDraw_table2, "a", @progbits
MarkTextDraw_table2:
    .word 22b
    .word 23b
    .word 24b
    .word 25b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 26b
    .word 31b
    .word 29b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 30b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 28b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 31b
    .word 27b
