# Sprites: pictures out of a sheet, put straight on the screen as rectangles.
# Each routine here draws one record of the draw queue. A sheet holds a list of
# frames, then its palettes. Places are dots from the middle of the view; what
# lies outside of the view is cut off, and what is cut at the left or the top
# moves the start in the texture on. The routines differ in how they size,
# flip, light and colour the sprite. They remember which texture and palette
# were loaded last and do not load those again.

.set noreorder
.set noat
.set nomacro

# @routine 8000FED0 SheetSpriteDraw
# WHAT IT DOES: Draws a sprite as it is, in its own palette.
# HOW: One rectangle, a texel to a dot; the palette is loaded only for texels that are numbers of colours.
# Entry: the sprite. Exit: nothing.
.section .text.SheetSpriteDraw, "ax", @progbits
.globl SheetSpriteDraw
SheetSpriteDraw:
    addiu $sp, $sp, -0x48
    addu $t0, $a0, $zero
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lw $a2, 0x4($t0)
    addu $fp, $zero, $zero
    sw $zero, 0x1C($sp)
    lh $a0, 0x0($t0)
    lui $v0, %hi(clip_middle_x)
    lh $v0, %lo(clip_middle_x)($v0)
    lh $a1, 0x2($t0)
    lui $v1, %hi(clip_middle_y)
    lh $v1, %lo(clip_middle_y)($v1)
    addiu $a3, $a2, 0x8
    addu $s0, $a0, $v0
    lw $v0, 0x4($a2)
    addu $s1, $a1, $v1
    lhu $v1, 0x8($t0)
    sll $v0, $v0, 4
    addu $s5, $a3, $v0
    sll $v1, $v1, 4
    addu $a3, $a3, $v1
    lhu $v0, 0xA($a3)
    lui $a0, %hi(clip_edges)
    lh $a0, %lo(clip_edges)($a0)
    lhu $v1, 0xC($a3)
    sll $v0, $v0, 1
    lui $s2, %hi(sprite_formats)
    addu $s2, $s2, $v0
    lhu $s2, %lo(sprite_formats)($s2)
    sll $v1, $v1, 1
    lui $s3, %hi(sprite_sizes)
    addu $s3, $s3, $v1
    lhu $s3, %lo(sprite_sizes)($s3)
    lhu $v0, 0x6($a3)
    lhu $v1, 0x8($a3)
    lhu $s4, 0x4($a3)
    addu $s6, $s0, $v0
    slt $v0, $s0, $a0
    beq $v0, $zero, 1f
     addu $s7, $s1, $v1
    subu $fp, $a0, $s0
    addu $s0, $a0, $zero
1:
    lui $v1, %hi(clip_top)
    lh $v1, %lo(clip_top)($v1)
    slt $v0, $s1, $v1
    beq $v0, $zero, 2f
     nop
    subu $s1, $v1, $s1
    sw $s1, 0x1C($sp)
    addu $s1, $v1, $zero
2:
    lui $v0, %hi(clip_right)
    lh $v0, %lo(clip_right)($v0)
    slt $v0, $v0, $s0
    bne $v0, $zero, 8f
     slt $v1, $s0, $s6
    lui $v0, %hi(clip_bottom)
    lh $v0, %lo(clip_bottom)($v0)
    slt $v0, $v0, $s1
    xori $v0, $v0, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 8f
     slt $v0, $s1, $s7
    beq $v0, $zero, 8f
     li $v0, 0x100
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    beq $v1, $v0, 3f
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
3:
    lw $v0, 0x4($t0)
    lw $v1, 0x0($a3)
    lui $a0, %hi(sprite_loaded_texture)
    lw $a0, %lo(sprite_loaded_texture)($a0)
    addu $v1, $v0, $v1
    beq $v1, $a0, 4f
     nop
    lw $a0, 0x0($a3)
    lhu $a1, 0x6($a3)
    lhu $a2, 0x8($a3)
    addu $a3, $s3, $zero
    lui $at, %hi(sprite_loaded_texture)
    sw $v1, %lo(sprite_loaded_texture)($at)
    sw $s2, 0x10($sp)
    jal SheetSpriteLoadTexture
     addu $a0, $v0, $a0
4:
    lui $v1, %hi(sprite_loaded_palette)
    lw $v1, %lo(sprite_loaded_palette)($v1)
    sll $v0, $s4, 5
    addu $a2, $s5, $v0
    beq $a2, $v1, 7f
     andi $v1, $s2, 0xFFFF
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    li $v0, 0x2
    bne $v1, $v0, 7f
     nop
    bne $s3, $zero, 5f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 6f
     lui $a1, 0x703                       # 0x07030000
5:
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x73F                       # 0x073FC000
6:
    ori $a1, $a1, 0xC000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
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
    sw $a2, 0x4($v0)
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    sw $v1, 0x28($v0)
    sw $zero, 0x2C($v0)
7:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $a2, 0x400                       # 0x04000000
    sll $v1, $s7, 2
    andi $v1, $v1, 0xFFF
    lui $a0, 0xE400                      # 0xE4000000
    or $v1, $v1, $a0
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $s6, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    or $v0, $v0, $v1
    sw $v0, 0x0($a1)
    sll $v0, $s0, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    sll $v1, $s1, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sw $v0, 0x8($a1)
    lw $t1, 0x1C($sp)
    ori $a2, $a2, 0x400
    sll $v1, $fp, 21
    sll $v0, $t1, 5
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($a1)
    sw $v0, 0x10($a1)
    sw $a2, 0x14($a1)
8:
    lw $ra, 0x44($sp)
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

# @routine 80010240 SheetSpriteDrawPalette
# WHAT IT DOES: Draws a sprite as it is, in any palette of its sheet.
# HOW: As SheetSpriteDraw, with the palette from the record.
# Entry: the sprite. Exit: nothing.
.section .text.SheetSpriteDrawPalette, "ax", @progbits
.globl SheetSpriteDrawPalette
SheetSpriteDrawPalette:
    addiu $sp, $sp, -0x48
    addu $t0, $a0, $zero
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lw $a2, 0x4($t0)
    addu $fp, $zero, $zero
    sw $zero, 0x1C($sp)
    lh $a0, 0x0($t0)
    lui $v0, %hi(clip_middle_x)
    lh $v0, %lo(clip_middle_x)($v0)
    lh $a1, 0x2($t0)
    lui $v1, %hi(clip_middle_y)
    lh $v1, %lo(clip_middle_y)($v1)
    addiu $a3, $a2, 0x8
    addu $s0, $a0, $v0
    lw $v0, 0x4($a2)
    addu $s1, $a1, $v1
    lhu $v1, 0x8($t0)
    sll $v0, $v0, 4
    addu $s5, $a3, $v0
    sll $v1, $v1, 4
    addu $a3, $a3, $v1
    lhu $v0, 0xA($a3)
    lbu $s4, 0xA($t0)
    lhu $v1, 0xC($a3)
    sll $v0, $v0, 1
    lui $s2, %hi(sprite_formats)
    addu $s2, $s2, $v0
    lhu $s2, %lo(sprite_formats)($s2)
    sll $v1, $v1, 1
    lui $s3, %hi(sprite_sizes)
    addu $s3, $s3, $v1
    lhu $s3, %lo(sprite_sizes)($s3)
    lhu $v0, 0x6($a3)
    lhu $v1, 0x8($a3)
    lui $a0, %hi(clip_edges)
    lh $a0, %lo(clip_edges)($a0)
    addu $s6, $s0, $v0
    slt $v0, $s0, $a0
    beq $v0, $zero, 1f
     addu $s7, $s1, $v1
    subu $fp, $a0, $s0
    addu $s0, $a0, $zero
1:
    lui $v1, %hi(clip_top)
    lh $v1, %lo(clip_top)($v1)
    slt $v0, $s1, $v1
    beq $v0, $zero, 2f
     nop
    subu $s1, $v1, $s1
    sw $s1, 0x1C($sp)
    addu $s1, $v1, $zero
2:
    lui $v0, %hi(clip_right)
    lh $v0, %lo(clip_right)($v0)
    slt $v0, $v0, $s0
    bne $v0, $zero, 8f
     slt $v1, $s0, $s6
    lui $v0, %hi(clip_bottom)
    lh $v0, %lo(clip_bottom)($v0)
    slt $v0, $v0, $s1
    xori $v0, $v0, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 8f
     slt $v0, $s1, $s7
    beq $v0, $zero, 8f
     li $v0, 0x100
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    beq $v1, $v0, 3f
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
3:
    lw $v0, 0x4($t0)
    lw $v1, 0x0($a3)
    lui $a0, %hi(sprite_loaded_texture)
    lw $a0, %lo(sprite_loaded_texture)($a0)
    addu $v1, $v0, $v1
    beq $a0, $v1, 4f
     nop
    lw $a0, 0x0($a3)
    lhu $a1, 0x6($a3)
    lhu $a2, 0x8($a3)
    addu $a3, $s3, $zero
    lui $at, %hi(sprite_loaded_texture)
    sw $v1, %lo(sprite_loaded_texture)($at)
    sw $s2, 0x10($sp)
    jal SheetSpriteLoadTexture
     addu $a0, $v0, $a0
4:
    lui $v1, %hi(sprite_loaded_palette)
    lw $v1, %lo(sprite_loaded_palette)($v1)
    sll $v0, $s4, 5
    addu $a2, $s5, $v0
    beq $a2, $v1, 7f
     andi $v1, $s2, 0xFFFF
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    li $v0, 0x2
    bne $v1, $v0, 7f
     nop
    bne $s3, $zero, 5f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 6f
     lui $a1, 0x703                       # 0x07030000
5:
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x73F                       # 0x073FC000
6:
    ori $a1, $a1, 0xC000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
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
    sw $a2, 0x4($v0)
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    sw $v1, 0x28($v0)
    sw $zero, 0x2C($v0)
7:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $a2, 0x400                       # 0x04000000
    sll $v1, $s7, 2
    andi $v1, $v1, 0xFFF
    lui $a0, 0xE400                      # 0xE4000000
    or $v1, $v1, $a0
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $s6, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    or $v0, $v0, $v1
    sw $v0, 0x0($a1)
    sll $v0, $s0, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    sll $v1, $s1, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sw $v0, 0x8($a1)
    lw $t1, 0x1C($sp)
    ori $a2, $a2, 0x400
    sll $v1, $fp, 21
    sll $v0, $t1, 5
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($a1)
    sw $v0, 0x10($a1)
    sw $a2, 0x14($a1)
8:
    lw $ra, 0x44($sp)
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

# @routine 800105B0 SheetSpriteDrawHalf
# WHAT IT DOES: Draws a sprite at half its size, in its own palette.
# HOW: As SheetSpriteDraw, with two texels to a dot. What is cut off is counted as if there were one, so a sprite over the
#   left or top edge shows the wrong part.
# Entry: the sprite. Exit: nothing.
.section .text.SheetSpriteDrawHalf, "ax", @progbits
.globl SheetSpriteDrawHalf
SheetSpriteDrawHalf:
    addiu $sp, $sp, -0x48
    addu $a1, $a0, $zero
    sw $fp, 0x40($sp)
    sw $ra, 0x44($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    sw $zero, 0x1C($sp)
    lw $v0, 0x4($a1)
    lh $a0, 0x0($a1)
    lui $v1, %hi(clip_middle_x)
    lh $v1, %lo(clip_middle_x)($v1)
    addiu $a2, $v0, 0x8
    lw $v0, 0x4($v0)
    addu $s1, $a0, $v1
    lhu $v1, 0x8($a1)
    lh $a0, 0x2($a1)
    sll $v0, $v0, 4
    addu $s5, $a2, $v0
    sll $v1, $v1, 4
    lui $v0, %hi(clip_middle_y)
    lh $v0, %lo(clip_middle_y)($v0)
    addu $a2, $a2, $v1
    lhu $v1, 0xA($a2)
    lhu $s4, 0x4($a2)
    addu $s0, $a0, $v0
    sll $v1, $v1, 1
    lhu $v0, 0xC($a2)
    lui $s2, %hi(sprite_formats)
    addu $s2, $s2, $v1
    lhu $s2, %lo(sprite_formats)($s2)
    lhu $v1, 0x6($a2)
    sll $v0, $v0, 1
    lui $s3, %hi(sprite_sizes)
    addu $s3, $s3, $v0
    lhu $s3, %lo(sprite_sizes)($s3)
    srl $v1, $v1, 1
    lhu $v0, 0x8($a2)
    addu $s6, $s1, $v1
    lui $v1, %hi(clip_edges)
    lh $v1, %lo(clip_edges)($v1)
    srl $v0, $v0, 1
    addu $s7, $s0, $v0
    slt $v0, $s1, $v1
    beq $v0, $zero, 1f
     addu $fp, $zero, $zero
    subu $fp, $v1, $s1
    addu $s1, $v1, $zero
1:
    lui $v1, %hi(clip_top)
    lh $v1, %lo(clip_top)($v1)
    slt $v0, $s0, $v1
    beq $v0, $zero, 2f
     nop
    subu $s0, $v1, $s0
    sw $s0, 0x1C($sp)
    addu $s0, $v1, $zero
2:
    lui $v0, %hi(clip_right)
    lh $v0, %lo(clip_right)($v0)
    slt $v0, $v0, $s1
    bne $v0, $zero, 8f
     slt $v1, $s1, $s6
    lui $v0, %hi(clip_bottom)
    lh $v0, %lo(clip_bottom)($v0)
    slt $v0, $v0, $s0
    xori $v0, $v0, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 8f
     slt $v0, $s0, $s7
    beq $v0, $zero, 8f
     li $v0, 0x100
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    beq $v1, $v0, 3f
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
3:
    lw $v0, 0x4($a1)
    lw $v1, 0x0($a2)
    lui $a0, %hi(sprite_loaded_texture)
    lw $a0, %lo(sprite_loaded_texture)($a0)
    addu $v1, $v0, $v1
    beq $v1, $a0, 4f
     addu $a3, $s3, $zero
    lw $a0, 0x0($a2)
    lhu $a1, 0x6($a2)
    lhu $a2, 0x8($a2)
    lui $at, %hi(sprite_loaded_texture)
    sw $v1, %lo(sprite_loaded_texture)($at)
    sw $s2, 0x10($sp)
    jal SheetSpriteLoadTexture
     addu $a0, $v0, $a0
4:
    lui $v1, %hi(sprite_loaded_palette)
    lw $v1, %lo(sprite_loaded_palette)($v1)
    sll $v0, $s4, 5
    addu $a2, $s5, $v0
    beq $a2, $v1, 7f
     andi $v1, $s2, 0xFFFF
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    li $v0, 0x2
    bne $v1, $v0, 7f
     nop
    bne $s3, $zero, 5f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 6f
     lui $a1, 0x703                       # 0x07030000
5:
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x73F                       # 0x073FC000
6:
    ori $a1, $a1, 0xC000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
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
    sw $a2, 0x4($v0)
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    sw $v1, 0x28($v0)
    sw $zero, 0x2C($v0)
7:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $a2, 0x800                       # 0x08000000
    sll $v1, $s7, 2
    andi $v1, $v1, 0xFFF
    lui $a0, 0xE400                      # 0xE4000000
    or $v1, $v1, $a0
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $s6, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    or $v0, $v0, $v1
    sw $v0, 0x0($a1)
    sll $v0, $s1, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    sll $v1, $s0, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sw $v0, 0x8($a1)
    lw $t0, 0x1C($sp)
    ori $a2, $a2, 0x800
    sll $v1, $fp, 21
    sll $v0, $t0, 5
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($a1)
    sw $v0, 0x10($a1)
    sw $a2, 0x14($a1)
8:
    lw $ra, 0x44($sp)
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

# @routine 80010924 SheetSpriteDrawHalfPalette
# WHAT IT DOES: Draws a sprite at half its size, in any palette of its sheet.
# HOW: As SheetSpriteDrawHalf, with the palette from the record.
# Entry: the sprite. Exit: nothing.
.section .text.SheetSpriteDrawHalfPalette, "ax", @progbits
.globl SheetSpriteDrawHalfPalette
SheetSpriteDrawHalfPalette:
    addiu $sp, $sp, -0x48
    addu $a1, $a0, $zero
    sw $fp, 0x40($sp)
    sw $ra, 0x44($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    sw $zero, 0x1C($sp)
    lw $v0, 0x4($a1)
    lh $a0, 0x0($a1)
    lui $v1, %hi(clip_middle_x)
    lh $v1, %lo(clip_middle_x)($v1)
    addiu $a2, $v0, 0x8
    lw $v0, 0x4($v0)
    addu $s1, $a0, $v1
    lhu $v1, 0x8($a1)
    lh $a0, 0x2($a1)
    sll $v0, $v0, 4
    addu $s5, $a2, $v0
    sll $v1, $v1, 4
    lui $v0, %hi(clip_middle_y)
    lh $v0, %lo(clip_middle_y)($v0)
    addu $a2, $a2, $v1
    lhu $v1, 0xA($a2)
    lbu $s4, 0xA($a1)
    addu $s0, $a0, $v0
    sll $v1, $v1, 1
    lhu $v0, 0xC($a2)
    lui $s2, %hi(sprite_formats)
    addu $s2, $s2, $v1
    lhu $s2, %lo(sprite_formats)($s2)
    lhu $v1, 0x6($a2)
    sll $v0, $v0, 1
    lui $s3, %hi(sprite_sizes)
    addu $s3, $s3, $v0
    lhu $s3, %lo(sprite_sizes)($s3)
    srl $v1, $v1, 1
    lhu $v0, 0x8($a2)
    addu $s6, $s1, $v1
    lui $v1, %hi(clip_edges)
    lh $v1, %lo(clip_edges)($v1)
    srl $v0, $v0, 1
    addu $s7, $s0, $v0
    slt $v0, $s1, $v1
    beq $v0, $zero, 1f
     addu $fp, $zero, $zero
    subu $fp, $v1, $s1
    addu $s1, $v1, $zero
1:
    lui $v1, %hi(clip_top)
    lh $v1, %lo(clip_top)($v1)
    slt $v0, $s0, $v1
    beq $v0, $zero, 2f
     nop
    subu $s0, $v1, $s0
    sw $s0, 0x1C($sp)
    addu $s0, $v1, $zero
2:
    lui $v0, %hi(clip_right)
    lh $v0, %lo(clip_right)($v0)
    slt $v0, $v0, $s1
    bne $v0, $zero, 8f
     slt $v1, $s1, $s6
    lui $v0, %hi(clip_bottom)
    lh $v0, %lo(clip_bottom)($v0)
    slt $v0, $v0, $s0
    xori $v0, $v0, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 8f
     slt $v0, $s0, $s7
    beq $v0, $zero, 8f
     li $v0, 0x100
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    beq $v1, $v0, 3f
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
3:
    lw $v0, 0x4($a1)
    lw $v1, 0x0($a2)
    lui $a0, %hi(sprite_loaded_texture)
    lw $a0, %lo(sprite_loaded_texture)($a0)
    addu $v1, $v0, $v1
    beq $v1, $a0, 4f
     addu $a3, $s3, $zero
    lw $a0, 0x0($a2)
    lhu $a1, 0x6($a2)
    lhu $a2, 0x8($a2)
    lui $at, %hi(sprite_loaded_texture)
    sw $v1, %lo(sprite_loaded_texture)($at)
    sw $s2, 0x10($sp)
    jal SheetSpriteLoadTexture
     addu $a0, $v0, $a0
4:
    lui $v1, %hi(sprite_loaded_palette)
    lw $v1, %lo(sprite_loaded_palette)($v1)
    sll $v0, $s4, 5
    addu $a2, $s5, $v0
    beq $a2, $v1, 7f
     andi $v1, $s2, 0xFFFF
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    li $v0, 0x2
    bne $v1, $v0, 7f
     nop
    bne $s3, $zero, 5f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 6f
     lui $a1, 0x703                       # 0x07030000
5:
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x73F                       # 0x073FC000
6:
    ori $a1, $a1, 0xC000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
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
    sw $a2, 0x4($v0)
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    sw $v1, 0x28($v0)
    sw $zero, 0x2C($v0)
7:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $a2, 0x800                       # 0x08000000
    sll $v1, $s7, 2
    andi $v1, $v1, 0xFFF
    lui $a0, 0xE400                      # 0xE4000000
    or $v1, $v1, $a0
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $s6, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    or $v0, $v0, $v1
    sw $v0, 0x0($a1)
    sll $v0, $s1, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    sll $v1, $s0, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sw $v0, 0x8($a1)
    lw $t0, 0x1C($sp)
    ori $a2, $a2, 0x800
    sll $v1, $fp, 21
    sll $v0, $t0, 5
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($a1)
    sw $v0, 0x10($a1)
    sw $a2, 0x14($a1)
8:
    lw $ra, 0x44($sp)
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

# @routine 80010C98 SheetSpriteDrawPart
# WHAT IT DOES: Draws the start of a sprite at any size, flipped or not.
# HOW: The place is the corner. Edges are in quarters of a dot. A flipped sprite starts at the texture's last dot and
#   steps backwards. At any size but its own the edges are drawn sharp. The flip is cut to two bits only after it was used.
# Entry: the sprite. Exit: nothing.
.section .text.SheetSpriteDrawPart, "ax", @progbits
.globl SheetSpriteDrawPart
SheetSpriteDrawPart:
    addiu $sp, $sp, -0x70
    sw $s0, 0x48($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x6C($sp)
    sw $fp, 0x68($sp)
    sw $s7, 0x64($sp)
    sw $s6, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s4, 0x58($sp)
    sw $s3, 0x54($sp)
    sw $s2, 0x50($sp)
    sw $s1, 0x4C($sp)
    lw $v1, 0x4($s0)
    lw $v0, 0x4($v1)
    addiu $t0, $v1, 0x8
    lhu $v1, 0x8($s0)
    sll $v0, $v0, 4
    addu $s7, $t0, $v0
    sll $v1, $v1, 4
    addu $t0, $t0, $v1
    lhu $v0, 0xA($t0)
    lhu $v1, 0xC($t0)
    sll $v0, $v0, 1
    lui $t1, %hi(sprite_formats)
    addu $t1, $t1, $v0
    lhu $t1, %lo(sprite_formats)($t1)
    lbu $v0, 0x12($s0)
    sll $v1, $v1, 1
    lui $s3, %hi(sprite_sizes)
    addu $s3, $s3, $v1
    lhu $s3, %lo(sprite_sizes)($s3)
    lbu $v1, 0x13($s0)
    sll $v0, $v0, 2
    lui $t2, %hi(sprite_ways)
    addu $t2, $t2, $v0
    lhu $t2, %lo(sprite_ways)($t2)
    sh $t2, 0x26($sp)
    lui $at, %hi(sprite_ways+0x2)
    addu $at, $at, $v0
    lhu $v0, %lo(sprite_ways+0x2)($at)
    bne $v1, $zero, 1f
     sh $v0, 0x2E($sp)
    lhu $s6, 0x4($t0)
    j 2f
     nop
1:
    addiu $s6, $v1, -0x1
2:
    lhu $v1, 0xA($s0)
    li $a0, 0x7FFF
    sltu $v0, $a0, $v1
    sltiu $v1, $v1, 0x1
    or $v0, $v0, $v1
    bne $v0, $zero, 24f
     nop
    lhu $v0, 0xC($s0)
    sltu $v1, $a0, $v0
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bne $v1, $zero, 24f
     nop
    lhu $a1, 0xE($s0)
    lhu $v0, 0xA($s0)
    sll $a1, $a1, 12
    div $zero, $a1, $v0
    bne $v0, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v0, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 4f
     nop
    break 6
4:
    mflo $a1
    lhu $a0, 0x10($s0)
    lhu $v0, 0xC($s0)
    sll $a0, $a0, 12
    div $zero, $a0, $v0
    bne $v0, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $v0, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $a0, $at, 6f
     nop
    break 6
6:
    mflo $a0
    lh $a2, 0x0($s0)
    lbu $v0, 0x12($s0)
    lh $a3, 0x2($s0)
    andi $v0, $v0, 0x3
    sb $v0, 0x12($s0)
    lui $v0, %hi(clip_middle_x)
    lh $v0, %lo(clip_middle_x)($v0)
    lui $v1, %hi(clip_middle_y)
    lh $v1, %lo(clip_middle_y)($v1)
    lhu $t2, 0x26($sp)
    addu $v0, $v0, $a2
    sll $s1, $v0, 2
    addu $v1, $v1, $a3
    sll $s2, $v1, 2
    sll $v0, $t2, 16
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    addu $fp, $s1, $a1
    li $a1, -0x1
    sll $a0, $a0, 16
    sra $a0, $a0, 16
    addu $a0, $s2, $a0
    sw $a0, 0x1C($sp)
    sra $a0, $v0, 16
    bne $a0, $a1, 7f
     addu $s5, $zero, $zero
    lhu $v0, 0x6($t0)
    sll $v0, $v0, 2
    addiu $s5, $v0, -0x4
7:
    lui $v0, %hi(clip_edges)
    lh $v0, %lo(clip_edges)($v0)
    addu $v1, $v0, $zero
    sll $v0, $v0, 2
    slt $v0, $s1, $v0
    beq $v0, $zero, 10f
     nop
    bne $a0, $a1, 8f
     sll $v0, $v1, 2
    subu $v0, $v0, $s1
    j 9f
     subu $s5, $s5, $v0
8:
    subu $s5, $v0, $s1
9:
    lui $v0, %hi(clip_edges)
    lh $v0, %lo(clip_edges)($v0)
    sll $s1, $v0, 2
10:
    lhu $t2, 0x2E($sp)
    li $a1, -0x1
    sll $v0, $t2, 16
    sra $a0, $v0, 16
    bne $a0, $a1, 11f
     addu $s4, $zero, $zero
    lhu $v0, 0x8($t0)
    sll $v0, $v0, 2
    addiu $s4, $v0, -0x4
11:
    lui $v0, %hi(clip_top)
    lh $v0, %lo(clip_top)($v0)
    addu $v1, $v0, $zero
    sll $v0, $v0, 2
    slt $v0, $s2, $v0
    beq $v0, $zero, 14f
     nop
    bne $a0, $a1, 12f
     sll $v0, $v1, 2
    subu $v0, $v0, $s2
    j 13f
     subu $s4, $s4, $v0
12:
    subu $s4, $v0, $s2
13:
    lui $v0, %hi(clip_top)
    lh $v0, %lo(clip_top)($v0)
    sll $s2, $v0, 2
14:
    lui $v0, %hi(clip_right)
    lh $v0, %lo(clip_right)($v0)
    sll $v0, $v0, 2
    slt $v0, $v0, $s1
    bne $v0, $zero, 24f
     slt $v1, $s1, $fp
    lui $v0, %hi(clip_bottom)
    lh $v0, %lo(clip_bottom)($v0)
    sll $v0, $v0, 2
    slt $v0, $v0, $s2
    xori $v0, $v0, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 24f
     nop
    lw $t2, 0x1C($sp)
    slt $v0, $s2, $t2
    beq $v0, $zero, 24f
     li $v0, 0x100
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    beq $v1, $v0, 15f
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
15:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v1, 0xA($s0)
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    li $v0, 0x400
    bne $v1, $v0, 16f
     lui $a0, 0xE200                      # 0xE200001C
    lhu $v0, 0xC($s0)
    beq $v0, $v1, 17f
     nop
16:
    ori $a0, $a0, 0x1C
    lui $v1, 0xF0A                       # 0x0F0A7008
    ori $v1, $v1, 0x7008
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x8($a1)
    sw $v1, 0xC($a1)
17:
    lw $v0, 0x4($s0)
    lw $v1, 0x0($t0)
    lui $a0, %hi(sprite_loaded_texture)
    lw $a0, %lo(sprite_loaded_texture)($a0)
    addu $v1, $v0, $v1
    beq $v1, $a0, 18f
     addu $a3, $s3, $zero
    lw $a0, 0x0($t0)
    lhu $a1, 0x6($t0)
    lhu $a2, 0x8($t0)
    lui $at, %hi(sprite_loaded_texture)
    sw $v1, %lo(sprite_loaded_texture)($at)
    sw $t1, 0x10($sp)
    jal SheetSpriteLoadTexture
     addu $a0, $v0, $a0
18:
    andi $a0, $s6, 0xFFFF
    li $v0, 0xFE
    bne $a0, $v0, 19f
     sll $v0, $a0, 5
    lui $v0, %hi(sprite_loaded_palette)
    lw $v0, %lo(sprite_loaded_palette)($v0)
    lui $a2, %hi(white_palette)
    addiu $a2, $a2, %lo(white_palette)
    beq $v0, $a2, 22f
     nop
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    bne $s3, $zero, 20f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 21f
     lui $a1, 0x703                       # 0x07030000
19:
    lui $v1, %hi(sprite_loaded_palette)
    lw $v1, %lo(sprite_loaded_palette)($v1)
    addu $a2, $s7, $v0
    beq $a2, $v1, 22f
     nop
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    bne $s3, $zero, 20f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 21f
     lui $a1, 0x703                       # 0x07030000
20:
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x73F                       # 0x073FC000
21:
    ori $a1, $a1, 0xC000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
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
    sw $a2, 0x4($v0)
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    sw $v1, 0x28($v0)
    sw $zero, 0x2C($v0)
22:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    andi $v1, $fp, 0xFFF
    lw $t2, 0x1C($sp)
    sll $v1, $v1, 12
    lui $a0, 0xE400                      # 0xE4000000
    andi $v0, $t2, 0xFFF
    or $v0, $v0, $a0
    or $v1, $v1, $v0
    andi $v0, $s1, 0xFFF
    sll $v0, $v0, 12
    sw $v1, 0x0($a1)
    andi $v1, $s2, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($a1)
    lui $v0, 0xE100                      # 0xE1000000
    sll $v1, $s5, 19
    sw $v0, 0x8($a1)
    sll $v0, $s4, 3
    andi $v0, $v0, 0xFFF8
    or $v1, $v1, $v0
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($a1)
    sw $v0, 0x10($a1)
    lhu $t2, 0x26($sp)
    lhu $v0, 0xA($s0)
    sll $v1, $t2, 16
    sra $v1, $v1, 16
    mult $v1, $v0
    mflo $v1
    lhu $t2, 0x2E($sp)
    lhu $a0, 0xC($s0)
    sll $v0, $t2, 16
    sra $v0, $v0, 16
    mult $v0, $a0
    mflo $v0
    lui $a0, 0xE700                      # 0xE7000000
    sw $a0, 0x18($a1)
    sw $zero, 0x1C($a1)
    sll $v1, $v1, 16
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    sw $v1, 0x14($a1)
    lhu $v1, 0xA($s0)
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
    li $v0, 0x400
    bne $v1, $v0, 23f
     lui $a0, 0xE200                      # 0xE200001C
    lhu $v0, 0xC($s0)
    beq $v0, $v1, 24f
     nop
23:
    ori $a0, $a0, 0x1C
    lui $v1, 0x50                        # 0x00503048
    ori $v1, $v1, 0x3048
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x20($a1)
    sw $v1, 0x24($a1)
24:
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

# @routine 800112AC SheetSpriteDrawScaledLit
# WHAT IT DOES: Draws a sprite at any size about its middle, flipped or not, with light on it.
# HOW: As SheetSpriteDrawPart, but whole and with the place in its middle. The texture is multiplied by a grey, and the
#   drawing is set back to plain at the end.
# Entry: the sprite. Exit: nothing.
.section .text.SheetSpriteDrawScaledLit, "ax", @progbits
.globl SheetSpriteDrawScaledLit
SheetSpriteDrawScaledLit:
    addiu $sp, $sp, -0x60
    sw $s0, 0x38($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x5C($sp)
    sw $fp, 0x58($sp)
    sw $s7, 0x54($sp)
    sw $s6, 0x50($sp)
    sw $s5, 0x4C($sp)
    sw $s4, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s2, 0x40($sp)
    sw $s1, 0x3C($sp)
    lw $v1, 0x4($s0)
    lw $v0, 0x4($v1)
    addiu $t0, $v1, 0x8
    lhu $v1, 0x8($s0)
    sll $v0, $v0, 4
    addu $s7, $t0, $v0
    sll $v1, $v1, 4
    addu $t0, $t0, $v1
    lhu $v0, 0xA($t0)
    lhu $v1, 0xC($t0)
    sll $v0, $v0, 1
    lui $t1, %hi(sprite_formats)
    addu $t1, $t1, $v0
    lhu $t1, %lo(sprite_formats)($t1)
    lbu $v0, 0x12($s0)
    sll $v1, $v1, 1
    lui $s3, %hi(sprite_sizes)
    addu $s3, $s3, $v1
    lhu $s3, %lo(sprite_sizes)($s3)
    lbu $v1, 0x13($s0)
    sll $v0, $v0, 2
    lui $t2, %hi(sprite_ways)
    addu $t2, $t2, $v0
    lhu $t2, %lo(sprite_ways)($t2)
    sh $t2, 0x26($sp)
    lui $at, %hi(sprite_ways+0x2)
    addu $at, $at, $v0
    lhu $v0, %lo(sprite_ways+0x2)($at)
    bne $v1, $zero, 1f
     sh $v0, 0x2E($sp)
    lhu $s6, 0x4($t0)
    j 2f
     nop
1:
    addiu $s6, $v1, -0x1
2:
    lhu $v1, 0xA($s0)
    li $a0, 0x7FFF
    sltu $v0, $a0, $v1
    sltiu $v1, $v1, 0x1
    or $v0, $v0, $v1
    bne $v0, $zero, 22f
     nop
    lhu $v0, 0xC($s0)
    sltu $v1, $a0, $v0
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bne $v1, $zero, 22f
     addu $s5, $zero, $zero
    lbu $v0, 0x12($s0)
    andi $v0, $v0, 0x3
    sb $v0, 0x12($s0)
    lhu $a3, 0x6($t0)
    lhu $v0, 0xA($s0)
    sll $a2, $a3, 12
    div $zero, $a2, $v0
    bne $v0, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v0, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 4f
     nop
    break 6
4:
    mflo $a2
    lhu $a1, 0x8($t0)
    lhu $v0, 0xC($s0)
    sll $a1, $a1, 12
    div $zero, $a1, $v0
    bne $v0, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $v0, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 6f
     nop
    break 6
6:
    mflo $a1
    lh $v1, 0x0($s0)
    sll $v1, $v1, 2
    lui $v0, %hi(clip_middle_x)
    lh $v0, %lo(clip_middle_x)($v0)
    lhu $t2, 0x26($sp)
    sll $a3, $a3, 2
    sll $v0, $v0, 2
    srl $a0, $a2, 1
    subu $v1, $v1, $a0
    lh $a0, 0x2($s0)
    addu $s2, $v1, $v0
    lui $v0, %hi(clip_middle_y)
    lh $v0, %lo(clip_middle_y)($v0)
    sll $a0, $a0, 2
    srl $v1, $a1, 1
    subu $a0, $a0, $v1
    sll $v0, $v0, 2
    addu $s1, $a0, $v0
    addu $a1, $s1, $a1
    sll $v0, $t2, 16
    sra $a0, $v0, 16
    sw $a1, 0x1C($sp)
    li $a1, -0x1
    bne $a0, $a1, 7f
     addu $fp, $s2, $a2
    addiu $s5, $a3, -0x4
7:
    lui $v0, %hi(clip_edges)
    lh $v0, %lo(clip_edges)($v0)
    sll $v1, $v0, 2
    slt $v0, $s2, $v1
    beq $v0, $zero, 9f
     nop
    bnel $a0, $a1, 8f
     subu $s5, $v1, $s2
    subu $v0, $v1, $s2
    subu $s5, $s5, $v0
8:
    lui $v0, %hi(clip_edges)
    lh $v0, %lo(clip_edges)($v0)
    sll $s2, $v0, 2
9:
    lhu $t2, 0x2E($sp)
    li $a1, -0x1
    sll $v0, $t2, 16
    sra $a0, $v0, 16
    bne $a0, $a1, 10f
     addu $s4, $zero, $zero
    lhu $v0, 0x8($t0)
    sll $v0, $v0, 2
    addiu $s4, $v0, -0x4
10:
    lui $v0, %hi(clip_top)
    lh $v0, %lo(clip_top)($v0)
    sll $v1, $v0, 2
    slt $v0, $s1, $v1
    beq $v0, $zero, 12f
     nop
    bnel $a0, $a1, 11f
     subu $s4, $v1, $s1
    subu $v0, $v1, $s1
    subu $s4, $s4, $v0
11:
    lui $v0, %hi(clip_top)
    lh $v0, %lo(clip_top)($v0)
    sll $s1, $v0, 2
12:
    lui $v0, %hi(clip_right)
    lh $v0, %lo(clip_right)($v0)
    sll $v0, $v0, 2
    slt $v0, $v0, $s2
    bne $v0, $zero, 22f
     slt $v1, $s2, $fp
    lui $v0, %hi(clip_bottom)
    lh $v0, %lo(clip_bottom)($v0)
    sll $v0, $v0, 2
    slt $v0, $v0, $s1
    xori $v0, $v0, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 22f
     nop
    lw $t2, 0x1C($sp)
    slt $v0, $s1, $t2
    beq $v0, $zero, 22f
     li $v0, 0x100
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    beq $v1, $v0, 13f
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
13:
    lui $a0, 0xFC11                      # 0xFC11E223
    ori $a0, $a0, 0xE223
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v1, 0xFFC7                      # 0xFFC7FFFF
    ori $v1, $v1, 0xFFFF
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFA00                      # 0xFA000000
    sw $zero, 0x4($a1)
    sw $a0, 0x8($a1)
    sw $v1, 0xC($a1)
    sw $v0, 0x10($a1)
    lbu $v1, 0x11($s0)
    sll $v0, $v1, 24
    sll $a0, $v1, 16
    or $v0, $v0, $a0
    sll $v1, $v1, 8
    or $v0, $v0, $v1
    ori $v0, $v0, 0xFF
    sw $v0, 0x14($a1)
    lhu $v1, 0xA($s0)
    li $v0, 0x400
    bne $v1, $v0, 14f
     lui $a0, 0xE200                      # 0xE200001C
    lhu $v0, 0xC($s0)
    beq $v0, $v1, 15f
     nop
14:
    ori $a0, $a0, 0x1C
    lui $v1, 0xF0A                       # 0x0F0A7008
    ori $v1, $v1, 0x7008
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x18($a1)
    sw $v1, 0x1C($a1)
15:
    lw $v0, 0x4($s0)
    lw $v1, 0x0($t0)
    lui $a0, %hi(sprite_loaded_texture)
    lw $a0, %lo(sprite_loaded_texture)($a0)
    addu $v1, $v0, $v1
    beq $v1, $a0, 16f
     addu $a3, $s3, $zero
    lw $a0, 0x0($t0)
    lhu $a1, 0x6($t0)
    lhu $a2, 0x8($t0)
    lui $at, %hi(sprite_loaded_texture)
    sw $v1, %lo(sprite_loaded_texture)($at)
    sw $t1, 0x10($sp)
    jal SheetSpriteLoadTexture
     addu $a0, $v0, $a0
16:
    andi $a0, $s6, 0xFFFF
    li $v0, 0xFE
    bne $a0, $v0, 17f
     sll $v0, $a0, 5
    lui $v0, %hi(sprite_loaded_palette)
    lw $v0, %lo(sprite_loaded_palette)($v0)
    lui $a2, %hi(white_palette)
    addiu $a2, $a2, %lo(white_palette)
    beq $v0, $a2, 20f
     nop
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    bne $s3, $zero, 18f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 19f
     lui $a1, 0x703                       # 0x07030000
17:
    lui $v1, %hi(sprite_loaded_palette)
    lw $v1, %lo(sprite_loaded_palette)($v1)
    addu $a2, $s7, $v0
    beq $a2, $v1, 20f
     nop
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    bne $s3, $zero, 18f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 19f
     lui $a1, 0x703                       # 0x07030000
18:
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x73F                       # 0x073FC000
19:
    ori $a1, $a1, 0xC000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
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
    sw $a2, 0x4($v0)
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    sw $v1, 0x28($v0)
    sw $zero, 0x2C($v0)
20:
    lui $a3, %hi(draw_list_end)
    lw $a3, %lo(draw_list_end)($a3)
    andi $v1, $fp, 0xFFF
    lw $t2, 0x1C($sp)
    sll $v1, $v1, 12
    lui $a0, 0xE400                      # 0xE4000000
    andi $v0, $t2, 0xFFF
    or $v0, $v0, $a0
    or $v1, $v1, $v0
    andi $v0, $s2, 0xFFF
    sll $v0, $v0, 12
    sw $v1, 0x0($a3)
    andi $v1, $s1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($a3)
    lui $v0, 0xE100                      # 0xE1000000
    sll $v1, $s5, 19
    sw $v0, 0x8($a3)
    sll $v0, $s4, 3
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($a3)
    sw $v0, 0x10($a3)
    lhu $t2, 0x26($sp)
    lhu $v0, 0xA($s0)
    sll $a0, $t2, 16
    sra $a0, $a0, 16
    mult $a0, $v0
    mflo $a0
    lhu $t2, 0x2E($sp)
    lui $a2, 0xFCFF                      # 0xFCFFFFFF
    lhu $v0, 0xC($s0)
    sll $v1, $t2, 16
    sra $v1, $v1, 16
    mult $v1, $v0
    mflo $v1
    ori $a2, $a2, 0xFFFF
    lui $a1, 0xFFFC                      # 0xFFFCF279
    ori $a1, $a1, 0xF279
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x18($a3)
    sw $zero, 0x1C($a3)
    sw $a2, 0x20($a3)
    sw $a1, 0x24($a3)
    sll $a0, $a0, 16
    andi $v1, $v1, 0xFFFF
    or $a0, $a0, $v1
    sw $a0, 0x14($a3)
    lhu $v1, 0xA($s0)
    addiu $v0, $a3, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a3, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a3, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a3, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a3, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    li $v0, 0x400
    bne $v1, $v0, 21f
     lui $a0, 0xE200                      # 0xE200001C
    lhu $v0, 0xC($s0)
    beq $v0, $v1, 22f
     nop
21:
    ori $a0, $a0, 0x1C
    lui $v1, 0x50                        # 0x00503048
    ori $v1, $v1, 0x3048
    addiu $v0, $a3, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x28($a3)
    sw $v1, 0x2C($a3)
22:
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

# @routine 80011924 SheetSpriteDrawScaledFaded
# WHAT IT DOES: Draws a sprite at any size about its middle, flipped or not, with light on it and letting through what is behind.
# HOW: As SheetSpriteDrawScaledLit, with an alpha; at less than all of it the edges blend with what is behind.
# Entry: the sprite. Exit: nothing.
.section .text.SheetSpriteDrawScaledFaded, "ax", @progbits
.globl SheetSpriteDrawScaledFaded
SheetSpriteDrawScaledFaded:
    addiu $sp, $sp, -0x70
    sw $s0, 0x48($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x6C($sp)
    sw $fp, 0x68($sp)
    sw $s7, 0x64($sp)
    sw $s6, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s4, 0x58($sp)
    sw $s3, 0x54($sp)
    sw $s2, 0x50($sp)
    sw $s1, 0x4C($sp)
    lw $v1, 0x4($s0)
    lw $v0, 0x4($v1)
    addiu $t0, $v1, 0x8
    lhu $v1, 0x8($s0)
    sll $v0, $v0, 4
    addu $v0, $t0, $v0
    sll $v1, $v1, 4
    addu $t0, $t0, $v1
    sw $v0, 0x1C($sp)
    lhu $v0, 0xA($t0)
    lhu $v1, 0xC($t0)
    sll $v0, $v0, 1
    lui $t2, %hi(sprite_formats)
    addu $t2, $t2, $v0
    lhu $t2, %lo(sprite_formats)($t2)
    lbu $v0, 0x12($s0)
    sll $v1, $v1, 1
    lui $s4, %hi(sprite_sizes)
    addu $s4, $s4, $v1
    lhu $s4, %lo(sprite_sizes)($s4)
    lbu $v1, 0x13($s0)
    sll $v0, $v0, 2
    lui $t3, %hi(sprite_ways)
    addu $t3, $t3, $v0
    lhu $t3, %lo(sprite_ways)($t3)
    sh $t3, 0x26($sp)
    lui $at, %hi(sprite_ways+0x2)
    addu $at, $at, $v0
    lhu $v0, %lo(sprite_ways+0x2)($at)
    bne $v1, $zero, 1f
     sh $v0, 0x2E($sp)
    lhu $s6, 0x4($t0)
    j 2f
     nop
1:
    addiu $s6, $v1, -0x1
2:
    lhu $v1, 0xA($s0)
    li $a0, 0x7FFF
    sltu $v0, $a0, $v1
    sltiu $v1, $v1, 0x1
    or $v0, $v0, $v1
    bne $v0, $zero, 25f
     nop
    lhu $v0, 0xC($s0)
    sltu $v1, $a0, $v0
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bne $v1, $zero, 25f
     addu $s5, $zero, $zero
    lbu $v0, 0x12($s0)
    andi $v0, $v0, 0x3
    sb $v0, 0x12($s0)
    lhu $t1, 0x6($t0)
    lhu $v1, 0xA($s0)
    sll $v0, $t1, 12
    div $zero, $v0, $v1
    bne $v1, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v1, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 4f
     nop
    break 6
4:
    mflo $v0
    lhu $v1, 0x8($t0)
    lhu $a0, 0xC($s0)
    sll $v1, $v1, 12
    div $zero, $v1, $a0
    bne $a0, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $a0, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 6f
     nop
    break 6
6:
    mflo $v1
    lh $a1, 0x0($s0)
    lh $a2, 0x2($s0)
    sll $a1, $a1, 2
    lui $a0, %hi(clip_middle_x)
    lh $a0, %lo(clip_middle_x)($a0)
    sll $a2, $a2, 2
    lhu $t3, 0x26($sp)
    sll $a0, $a0, 2
    sll $v0, $v0, 16
    sra $a3, $v0, 16
    srl $v0, $v0, 31
    addu $v0, $a3, $v0
    sra $v0, $v0, 1
    subu $a1, $a1, $v0
    addu $s2, $a1, $a0
    lui $v0, %hi(clip_middle_y)
    lh $v0, %lo(clip_middle_y)($v0)
    li $a1, -0x1
    sll $v1, $v1, 16
    sra $a0, $v1, 16
    srl $v1, $v1, 31
    addu $v1, $a0, $v1
    sra $v1, $v1, 1
    subu $a2, $a2, $v1
    sll $v0, $v0, 2
    addu $s1, $a2, $v0
    addu $fp, $s1, $a0
    sll $v0, $t3, 16
    sra $a0, $v0, 16
    bne $a0, $a1, 7f
     addu $s7, $s2, $a3
    sll $v0, $t1, 2
    addiu $s5, $v0, -0x4
7:
    lui $v0, %hi(clip_edges)
    lh $v0, %lo(clip_edges)($v0)
    addu $v1, $v0, $zero
    sll $v0, $v0, 2
    slt $v0, $s2, $v0
    beq $v0, $zero, 10f
     nop
    bne $a0, $a1, 8f
     sll $v0, $v1, 2
    subu $v0, $v0, $s2
    j 9f
     subu $s5, $s5, $v0
8:
    subu $s5, $v0, $s2
9:
    lui $v0, %hi(clip_edges)
    lh $v0, %lo(clip_edges)($v0)
    sll $s2, $v0, 2
10:
    lhu $t3, 0x2E($sp)
    li $a1, -0x1
    sll $v0, $t3, 16
    sra $a0, $v0, 16
    bne $a0, $a1, 11f
     addu $s3, $zero, $zero
    lhu $v0, 0x8($t0)
    sll $v0, $v0, 2
    addiu $s3, $v0, -0x4
11:
    lui $v0, %hi(clip_top)
    lh $v0, %lo(clip_top)($v0)
    addu $v1, $v0, $zero
    sll $v0, $v0, 2
    slt $v0, $s1, $v0
    beq $v0, $zero, 14f
     nop
    bne $a0, $a1, 12f
     sll $v0, $v1, 2
    subu $v0, $v0, $s1
    j 13f
     subu $s3, $s3, $v0
12:
    subu $s3, $v0, $s1
13:
    lui $v0, %hi(clip_top)
    lh $v0, %lo(clip_top)($v0)
    sll $s1, $v0, 2
14:
    lui $v0, %hi(clip_right)
    lh $v0, %lo(clip_right)($v0)
    sll $v0, $v0, 2
    slt $v0, $v0, $s2
    bne $v0, $zero, 25f
     slt $v1, $s2, $s7
    lui $v0, %hi(clip_bottom)
    lh $v0, %lo(clip_bottom)($v0)
    sll $v0, $v0, 2
    slt $v0, $v0, $s1
    xori $v0, $v0, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 25f
     slt $v0, $s1, $fp
    beq $v0, $zero, 25f
     li $v0, 0x100
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    beq $v1, $v0, 15f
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
15:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a1)
    sw $zero, 0x4($a1)
    lbu $v1, 0x14($s0)
    li $v0, 0xFF
    beq $v1, $v0, 16f
     lui $a0, 0xE200                      # 0xE200001C
    ori $a0, $a0, 0x1C
    lui $v1, 0x50                        # 0x005041C8
    j 18f
     ori $v1, $v1, 0x41C8
16:
    lhu $v1, 0xA($s0)
    li $v0, 0x400
    bnel $v1, $v0, 17f
     ori $a0, $a0, 0x1C
    lhu $v0, 0xC($s0)
    beql $v0, $v1, 19f
     lui $a0, 0xFC11                      # 0xFC11001C
    ori $a0, $a0, 0x1C
17:
    lui $v1, 0xF0A                       # 0x0F0A7008
    ori $v1, $v1, 0x7008
18:
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x8($a1)
    sw $v1, 0xC($a1)
    lui $a0, 0xFC11                      # 0xFC119623
19:
    ori $a0, $a0, 0x9623
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v1, 0xFF2F                      # 0xFF2FFFFF
    ori $v1, $v1, 0xFFFF
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFA00                      # 0xFA000000
    sw $a0, 0x0($a1)
    sw $v1, 0x4($a1)
    sw $v0, 0x8($a1)
    lbu $v1, 0x11($s0)
    sll $v0, $v1, 24
    sll $a0, $v1, 16
    or $v0, $v0, $a0
    lbu $a0, 0x14($s0)
    sll $v1, $v1, 8
    or $v0, $v0, $v1
    or $v0, $v0, $a0
    sw $v0, 0xC($a1)
    lw $a0, 0x4($s0)
    lw $v0, 0x0($t0)
    lui $v1, %hi(sprite_loaded_texture)
    lw $v1, %lo(sprite_loaded_texture)($v1)
    addu $a3, $a0, $v0
    beql $a3, $v1, 20f
     andi $a0, $s6, 0xFFFF
    lw $v0, 0x4($s0)
    lw $a0, 0x0($t0)
    lhu $a1, 0x6($t0)
    lhu $a2, 0x8($t0)
    lui $at, %hi(sprite_loaded_texture)
    sw $a3, %lo(sprite_loaded_texture)($at)
    addu $a3, $s4, $zero
    sw $t2, 0x10($sp)
    jal SheetSpriteLoadTexture
     addu $a0, $v0, $a0
    andi $a0, $s6, 0xFFFF
20:
    li $v0, 0xFE
    bne $a0, $v0, 21f
     sll $v0, $a0, 5
    lui $v0, %hi(sprite_loaded_palette)
    lw $v0, %lo(sprite_loaded_palette)($v0)
    lui $a2, %hi(white_palette)
    addiu $a2, $a2, %lo(white_palette)
    beq $v0, $a2, 24f
     lui $t0, 0xFCFF                      # 0xFCFF0000
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    bne $s4, $zero, 22f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 23f
     lui $a1, 0x703                       # 0x07030000
21:
    lw $t3, 0x1C($sp)
    lui $v1, %hi(sprite_loaded_palette)
    lw $v1, %lo(sprite_loaded_palette)($v1)
    addu $a2, $t3, $v0
    beq $a2, $v1, 24f
     lui $t0, 0xFCFF                      # 0xFCFF0000
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    bne $s4, $zero, 22f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 23f
     lui $a1, 0x703                       # 0x07030000
22:
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x73F                       # 0x073FC000
23:
    ori $a1, $a1, 0xC000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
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
    sw $a2, 0x4($v0)
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    sw $v1, 0x28($v0)
    sw $zero, 0x2C($v0)
    lui $t0, 0xFCFF                      # 0xFCFFFFFF
24:
    ori $t0, $t0, 0xFFFF
    lui $a3, 0xFFFC                      # 0xFFFCF279
    ori $a3, $a3, 0xF279
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    andi $v1, $s7, 0xFFF
    sll $v1, $v1, 12
    andi $v0, $fp, 0xFFF
    lui $a0, 0xE400                      # 0xE4000000
    or $v0, $v0, $a0
    or $v1, $v1, $v0
    andi $v0, $s2, 0xFFF
    sll $v0, $v0, 12
    sw $v1, 0x0($a1)
    andi $v1, $s1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($a1)
    lui $v0, 0xE100                      # 0xE1000000
    sll $v1, $s5, 19
    sw $v0, 0x8($a1)
    sll $v0, $s3, 3
    andi $v0, $v0, 0xFFF8
    or $v1, $v1, $v0
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($a1)
    sw $v0, 0x10($a1)
    lhu $v1, 0xA($s0)
    lhu $a2, 0xC($s0)
    lui $t2, 0xE200                      # 0xE2000000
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
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x18($a1)
    lhu $t3, 0x26($sp)
    ori $t2, $t2, 0x1C
    lui $t1, 0x50                        # 0x00500000
    sll $a0, $t3, 16
    sra $a0, $a0, 16
    mult $a0, $v1
    mflo $a0
    sw $zero, 0x1C($a1)
    sw $t0, 0x20($a1)
    sw $a3, 0x24($a1)
    lhu $t3, 0x2E($sp)
    ori $t1, $t1, 0x3048
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v1, $t3, 16
    sra $v1, $v1, 16
    mult $v1, $a2
    mflo $v1
    lui $v0, 0xFA00                      # 0xFA000000
    sw $v0, 0x28($a1)
    li $v0, -0x1
    sw $v0, 0x2C($a1)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $t2, 0x30($a1)
    sw $t1, 0x34($a1)
    sll $a0, $a0, 16
    andi $v1, $v1, 0xFFFF
    or $a0, $a0, $v1
    sw $a0, 0x14($a1)
25:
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

# @routine 80012004 SheetSpriteDrawLit
# WHAT IT DOES: Draws a sprite at its own size, flipped or not, with light on it.
# HOW: The texture is multiplied by a grey, and the drawing is set back to plain at the end. A flipped sprite that is cut
#   at the left or top starts where one that is not flipped would.
# Entry: the sprite. Exit: nothing.
.section .text.SheetSpriteDrawLit, "ax", @progbits
.globl SheetSpriteDrawLit
SheetSpriteDrawLit:
    addiu $sp, $sp, -0x70
    addu $t1, $a0, $zero
    sw $ra, 0x6C($sp)
    sw $fp, 0x68($sp)
    sw $s7, 0x64($sp)
    sw $s6, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s4, 0x58($sp)
    sw $s3, 0x54($sp)
    sw $s2, 0x50($sp)
    sw $s1, 0x4C($sp)
    sw $s0, 0x48($sp)
    lw $v0, 0x4($t1)
    lw $v1, 0x4($v0)
    addiu $t0, $v0, 0x8
    lhu $v0, 0x8($t1)
    sll $v1, $v1, 4
    addu $fp, $t0, $v1
    lbu $v1, 0xD($t1)
    sll $v0, $v0, 4
    bne $v1, $zero, 1f
     addu $t0, $t0, $v0
    lhu $s7, 0x4($t0)
    j 2f
     nop
1:
    addiu $s7, $v1, -0x1
2:
    lbu $a0, 0xC($t1)
    lh $a2, 0x0($t1)
    lh $a1, 0x2($t1)
    addu $s6, $zero, $zero
    andi $a0, $a0, 0x3
    sb $a0, 0xC($t1)
    lui $v1, %hi(clip_middle_x)
    lh $v1, %lo(clip_middle_x)($v1)
    lui $v0, %hi(clip_middle_y)
    lh $v0, %lo(clip_middle_y)($v0)
    sll $a0, $a0, 2
    lui $t2, %hi(sprite_ways+0x2)
    addu $t2, $t2, $a0
    lhu $t2, %lo(sprite_ways+0x2)($t2)
    addu $s1, $a1, $v0
    lhu $v0, 0xA($t0)
    addu $s5, $zero, $zero
    addu $s0, $a2, $v1
    sh $t2, 0x36($sp)
    lhu $v1, 0xC($t0)
    lhu $a1, 0x8($t0)
    sll $v0, $v0, 1
    lui $s4, %hi(sprite_formats)
    addu $s4, $s4, $v0
    lhu $s4, %lo(sprite_formats)($s4)
    sll $v1, $v1, 1
    lui $s2, %hi(sprite_sizes)
    addu $s2, $s2, $v1
    lhu $s2, %lo(sprite_sizes)($s2)
    lhu $v1, 0x6($t0)
    lui $v0, %hi(sprite_ways)
    addu $v0, $v0, $a0
    lh $v0, %lo(sprite_ways)($v0)
    li $a0, -0x1
    addu $t2, $s0, $v1
    sw $t2, 0x1C($sp)
    addu $t2, $s1, $a1
    sw $t2, 0x24($sp)
    bne $v0, $a0, 3f
     sh $v0, 0x2E($sp)
    addiu $s5, $v1, -0x1
3:
    lhu $t2, 0x36($sp)
    sll $v0, $t2, 16
    sra $v0, $v0, 16
    beql $v0, $a0, 4f
     addiu $s6, $a1, -0x1
4:
    lui $v1, %hi(clip_edges)
    lh $v1, %lo(clip_edges)($v1)
    slt $v0, $s0, $v1
    beq $v0, $zero, 5f
     nop
    subu $s5, $v1, $s0
    addu $s0, $v1, $zero
5:
    lui $v1, %hi(clip_top)
    lh $v1, %lo(clip_top)($v1)
    slt $v0, $s1, $v1
    beq $v0, $zero, 6f
     nop
    subu $s6, $v1, $s1
    addu $s1, $v1, $zero
6:
    lui $v0, %hi(clip_right)
    lh $v0, %lo(clip_right)($v0)
    slt $v0, $v0, $s0
    bne $v0, $zero, 13f
     nop
    lui $v0, %hi(clip_bottom)
    lh $v0, %lo(clip_bottom)($v0)
    lw $t2, 0x1C($sp)
    slt $v0, $v0, $s1
    xori $v0, $v0, 0x1
    slt $v1, $s0, $t2
    and $v0, $v0, $v1
    beq $v0, $zero, 13f
     nop
    lw $t2, 0x24($sp)
    slt $v0, $s1, $t2
    beq $v0, $zero, 13f
     li $v0, 0x100
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    beq $v1, $v0, 7f
     li $v0, 0x100
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    lui $at, %hi(sprite_loaded_texture)
    sw $zero, %lo(sprite_loaded_texture)($at)
    lui $at, %hi(sprite_loaded_palette)
    sw $zero, %lo(sprite_loaded_palette)($at)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lui $v0, %hi(sprite_setup_list)
    addiu $v0, $v0, %lo(sprite_setup_list)
    sw $v0, 0x4($v1)
7:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v1, 0xFC11                      # 0xFC11FE23
    ori $v1, $v1, 0xFE23
    lui $s3, 0xE700                      # 0xE7000000
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    li $v0, -0xC07
    sw $v0, 0xC($a1)
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFA00                      # 0xFA000000
    sw $s3, 0x0($a1)
    sw $zero, 0x4($a1)
    sw $v1, 0x8($a1)
    sw $v0, 0x10($a1)
    lbu $v1, 0xB($t1)
    sll $v0, $v1, 24
    sll $a0, $v1, 16
    or $v0, $v0, $a0
    sll $v1, $v1, 8
    or $v0, $v0, $v1
    ori $v0, $v0, 0xFF
    sw $v0, 0x14($a1)
    lw $a0, 0x4($t1)
    lw $v0, 0x0($t0)
    lui $v1, %hi(sprite_loaded_texture)
    lw $v1, %lo(sprite_loaded_texture)($v1)
    addu $a3, $a0, $v0
    beq $a3, $v1, 8f
     andi $v1, $s4, 0xFFFF
    lw $v0, 0x4($t1)
    lw $a0, 0x0($t0)
    lhu $a1, 0x6($t0)
    lhu $a2, 0x8($t0)
    lui $at, %hi(sprite_loaded_texture)
    sw $a3, %lo(sprite_loaded_texture)($at)
    addu $a3, $s2, $zero
    sw $s4, 0x10($sp)
    jal SheetSpriteLoadTexture
     addu $a0, $v0, $a0
    andi $v1, $s4, 0xFFFF
8:
    li $v0, 0x2
    bne $v1, $v0, 12f
     andi $a0, $s7, 0xFFFF
    li $v0, 0xFE
    bne $a0, $v0, 9f
     sll $v0, $a0, 5
    lui $v0, %hi(sprite_loaded_palette)
    lw $v0, %lo(sprite_loaded_palette)($v0)
    lui $a2, %hi(white_palette)
    addiu $a2, $a2, %lo(white_palette)
    beq $v0, $a2, 12f
     nop
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    bne $s2, $zero, 10f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 11f
     lui $a1, 0x703                       # 0x07030000
9:
    lui $v1, %hi(sprite_loaded_palette)
    lw $v1, %lo(sprite_loaded_palette)($v1)
    addu $a2, $fp, $v0
    beq $a2, $v1, 12f
     nop
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    bne $s2, $zero, 10f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 11f
     lui $a1, 0x703                       # 0x07030000
10:
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x73F                       # 0x073FC000
11:
    ori $a1, $a1, 0xC000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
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
    sw $a2, 0x4($v0)
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $s3, 0x28($v0)
    sw $zero, 0x2C($v0)
12:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lw $t2, 0x1C($sp)
    lui $a0, 0xE400                      # 0xE4000000
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $t2, 2
    lw $t2, 0x24($sp)
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    sll $v1, $t2, 2
    andi $v1, $v1, 0xFFF
    or $v1, $v1, $a0
    or $v0, $v0, $v1
    sw $v0, 0x0($a1)
    sll $v0, $s0, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    sll $v1, $s1, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sll $v1, $s5, 21
    sw $v0, 0x8($a1)
    sll $v0, $s6, 5
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($a1)
    sw $v0, 0x10($a1)
    lhu $t2, 0x2E($sp)
    lui $a3, 0xFCFF                      # 0xFCFFFFFF
    ori $a3, $a3, 0xFFFF
    sll $v1, $t2, 26
    lhu $t2, 0x36($sp)
    lui $a2, 0xFFFC                      # 0xFFFCF279
    ori $a2, $a2, 0xF279
    sll $v0, $t2, 10
    andi $v0, $v0, 0xFC00
    or $v1, $v1, $v0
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
    lui $v0, 0xFA00                      # 0xFA000000
    sw $v0, 0x28($a1)
    li $v0, -0x1
    sw $v1, 0x14($a1)
    sw $zero, 0x1C($a1)
    sw $a3, 0x20($a1)
    sw $a2, 0x24($a1)
    sw $v0, 0x2C($a1)
13:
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

# @routine 80012518 SheetSpriteDrawFaded
# WHAT IT DOES: Draws a sprite at its own size, flipped or not, with light on it and letting through what is behind.
# HOW: As SheetSpriteDrawLit, with an alpha.
# Entry: the sprite. Exit: nothing.
.section .text.SheetSpriteDrawFaded, "ax", @progbits
.globl SheetSpriteDrawFaded
SheetSpriteDrawFaded:
    addiu $sp, $sp, -0x70
    addu $t1, $a0, $zero
    sw $ra, 0x6C($sp)
    sw $fp, 0x68($sp)
    sw $s7, 0x64($sp)
    sw $s6, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s4, 0x58($sp)
    sw $s3, 0x54($sp)
    sw $s2, 0x50($sp)
    sw $s1, 0x4C($sp)
    sw $s0, 0x48($sp)
    lw $v0, 0x4($t1)
    lw $v1, 0x4($v0)
    addiu $t0, $v0, 0x8
    lhu $v0, 0x8($t1)
    sll $v1, $v1, 4
    addu $fp, $t0, $v1
    lbu $v1, 0xD($t1)
    sll $v0, $v0, 4
    bne $v1, $zero, 1f
     addu $t0, $t0, $v0
    lhu $s7, 0x4($t0)
    j 2f
     nop
1:
    addiu $s7, $v1, -0x1
2:
    lbu $a0, 0xC($t1)
    lh $a2, 0x0($t1)
    lh $a1, 0x2($t1)
    addu $s6, $zero, $zero
    andi $a0, $a0, 0x3
    sb $a0, 0xC($t1)
    lui $v1, %hi(clip_middle_x)
    lh $v1, %lo(clip_middle_x)($v1)
    lui $v0, %hi(clip_middle_y)
    lh $v0, %lo(clip_middle_y)($v0)
    sll $a0, $a0, 2
    lui $t2, %hi(sprite_ways+0x2)
    addu $t2, $t2, $a0
    lhu $t2, %lo(sprite_ways+0x2)($t2)
    addu $s1, $a1, $v0
    lhu $v0, 0xA($t0)
    addu $s5, $zero, $zero
    addu $s0, $a2, $v1
    sh $t2, 0x36($sp)
    lhu $v1, 0xC($t0)
    lhu $a1, 0x8($t0)
    sll $v0, $v0, 1
    lui $s4, %hi(sprite_formats)
    addu $s4, $s4, $v0
    lhu $s4, %lo(sprite_formats)($s4)
    sll $v1, $v1, 1
    lui $s2, %hi(sprite_sizes)
    addu $s2, $s2, $v1
    lhu $s2, %lo(sprite_sizes)($s2)
    lhu $v1, 0x6($t0)
    lui $v0, %hi(sprite_ways)
    addu $v0, $v0, $a0
    lh $v0, %lo(sprite_ways)($v0)
    li $a0, -0x1
    addu $t2, $s0, $v1
    sw $t2, 0x1C($sp)
    addu $t2, $s1, $a1
    sw $t2, 0x24($sp)
    bne $v0, $a0, 3f
     sh $v0, 0x2E($sp)
    addiu $s5, $v1, -0x1
3:
    lhu $t2, 0x36($sp)
    sll $v0, $t2, 16
    sra $v0, $v0, 16
    beql $v0, $a0, 4f
     addiu $s6, $a1, -0x1
4:
    lui $v1, %hi(clip_edges)
    lh $v1, %lo(clip_edges)($v1)
    slt $v0, $s0, $v1
    beq $v0, $zero, 5f
     nop
    subu $s5, $v1, $s0
    addu $s0, $v1, $zero
5:
    lui $v1, %hi(clip_top)
    lh $v1, %lo(clip_top)($v1)
    slt $v0, $s1, $v1
    beq $v0, $zero, 6f
     nop
    subu $s6, $v1, $s1
    addu $s1, $v1, $zero
6:
    lui $v0, %hi(clip_right)
    lh $v0, %lo(clip_right)($v0)
    slt $v0, $v0, $s0
    bne $v0, $zero, 13f
     nop
    lui $v0, %hi(clip_bottom)
    lh $v0, %lo(clip_bottom)($v0)
    lw $t2, 0x1C($sp)
    slt $v0, $v0, $s1
    xori $v0, $v0, 0x1
    slt $v1, $s0, $t2
    and $v0, $v0, $v1
    beq $v0, $zero, 13f
     nop
    lw $t2, 0x24($sp)
    slt $v0, $s1, $t2
    beq $v0, $zero, 13f
     li $v0, 0x100
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    beq $v1, $v0, 7f
     li $v0, 0x100
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    lui $at, %hi(sprite_loaded_texture)
    sw $zero, %lo(sprite_loaded_texture)($at)
    lui $at, %hi(sprite_loaded_palette)
    sw $zero, %lo(sprite_loaded_palette)($at)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lui $v0, %hi(sprite_setup_list)
    addiu $v0, $v0, %lo(sprite_setup_list)
    sw $v0, 0x4($v1)
7:
    lui $a2, 0xE200                      # 0xE200001C
    ori $a2, $a2, 0x1C
    lui $a0, 0x50                        # 0x00504240
    ori $a0, $a0, 0x4240
    lui $a3, 0xFC11                      # 0xFC119623
    ori $a3, $a3, 0x9623
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v1, 0xFF2F                      # 0xFF2FFFFF
    ori $v1, $v1, 0xFFFF
    lui $s3, 0xE700                      # 0xE7000000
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
    lui $v0, 0xFA00                      # 0xFA000000
    sw $s3, 0x0($a1)
    sw $zero, 0x4($a1)
    sw $a2, 0x8($a1)
    sw $a0, 0xC($a1)
    sw $a3, 0x10($a1)
    sw $v1, 0x14($a1)
    sw $v0, 0x18($a1)
    lbu $v1, 0xB($t1)
    sll $v0, $v1, 24
    sll $a0, $v1, 16
    or $v0, $v0, $a0
    lbu $a0, 0xE($t1)
    sll $v1, $v1, 8
    or $v0, $v0, $v1
    or $v0, $v0, $a0
    sw $v0, 0x1C($a1)
    lw $a0, 0x4($t1)
    lw $v0, 0x0($t0)
    lui $v1, %hi(sprite_loaded_texture)
    lw $v1, %lo(sprite_loaded_texture)($v1)
    addu $a3, $a0, $v0
    beq $a3, $v1, 8f
     andi $v1, $s4, 0xFFFF
    lw $v0, 0x4($t1)
    lw $a0, 0x0($t0)
    lhu $a1, 0x6($t0)
    lhu $a2, 0x8($t0)
    lui $at, %hi(sprite_loaded_texture)
    sw $a3, %lo(sprite_loaded_texture)($at)
    addu $a3, $s2, $zero
    sw $s4, 0x10($sp)
    jal SheetSpriteLoadTexture
     addu $a0, $v0, $a0
    andi $v1, $s4, 0xFFFF
8:
    li $v0, 0x2
    bne $v1, $v0, 12f
     andi $a0, $s7, 0xFFFF
    li $v0, 0xFE
    bne $a0, $v0, 9f
     sll $v0, $a0, 5
    lui $v0, %hi(sprite_loaded_palette)
    lw $v0, %lo(sprite_loaded_palette)($v0)
    lui $a2, %hi(white_palette)
    addiu $a2, $a2, %lo(white_palette)
    beq $v0, $a2, 12f
     nop
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    bne $s2, $zero, 10f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 11f
     lui $a1, 0x703                       # 0x07030000
9:
    lui $v1, %hi(sprite_loaded_palette)
    lw $v1, %lo(sprite_loaded_palette)($v1)
    addu $a2, $fp, $v0
    beq $a2, $v1, 12f
     nop
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    bne $s2, $zero, 10f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 11f
     lui $a1, 0x703                       # 0x07030000
10:
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x73F                       # 0x073FC000
11:
    ori $a1, $a1, 0xC000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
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
    sw $a2, 0x4($v0)
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $s3, 0x28($v0)
    sw $zero, 0x2C($v0)
12:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lw $t2, 0x1C($sp)
    lui $a0, 0xE400                      # 0xE4000000
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $t2, 2
    lw $t2, 0x24($sp)
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    sll $v1, $t2, 2
    andi $v1, $v1, 0xFFF
    or $v1, $v1, $a0
    or $v0, $v0, $v1
    sw $v0, 0x0($a1)
    sll $v0, $s0, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    sll $v1, $s1, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sll $v1, $s5, 21
    sw $v0, 0x8($a1)
    sll $v0, $s6, 5
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($a1)
    sw $v0, 0x10($a1)
    lhu $t2, 0x2E($sp)
    lui $a3, 0xFCFF                      # 0xFCFFFFFF
    ori $a3, $a3, 0xFFFF
    sll $v1, $t2, 26
    lhu $t2, 0x36($sp)
    lui $a2, 0xFFFC                      # 0xFFFCF279
    ori $a2, $a2, 0xF279
    sll $v0, $t2, 10
    andi $v0, $v0, 0xFC00
    or $v1, $v1, $v0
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
    lui $v0, 0xFA00                      # 0xFA000000
    sw $v0, 0x28($a1)
    li $v0, -0x1
    sw $v1, 0x14($a1)
    sw $zero, 0x1C($a1)
    sw $a3, 0x20($a1)
    sw $a2, 0x24($a1)
    sw $v0, 0x2C($a1)
13:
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

# @routine 80012A58 SheetSpriteDrawBlended
# WHAT IT DOES: Draws a sprite at its own size, flipped or not, faded into a colour.
# HOW: As SheetSpriteDrawLit; the primitive alpha says how much of the texture is left over the environment colour.
# Entry: the sprite. Exit: nothing.
.section .text.SheetSpriteDrawBlended, "ax", @progbits
.globl SheetSpriteDrawBlended
SheetSpriteDrawBlended:
    addiu $sp, $sp, -0x70
    addu $t1, $a0, $zero
    sw $ra, 0x6C($sp)
    sw $fp, 0x68($sp)
    sw $s7, 0x64($sp)
    sw $s6, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s4, 0x58($sp)
    sw $s3, 0x54($sp)
    sw $s2, 0x50($sp)
    sw $s1, 0x4C($sp)
    sw $s0, 0x48($sp)
    lw $v0, 0x4($t1)
    lw $v1, 0x4($v0)
    addiu $t2, $v0, 0x8
    lhu $v0, 0x8($t1)
    sll $v1, $v1, 4
    addu $fp, $t2, $v1
    lbu $v1, 0xF($t1)
    sll $v0, $v0, 4
    bne $v1, $zero, 1f
     addu $t2, $t2, $v0
    lhu $s7, 0x4($t2)
    j 2f
     nop
1:
    addiu $s7, $v1, -0x1
2:
    lbu $a0, 0xE($t1)
    lh $a2, 0x0($t1)
    lh $a1, 0x2($t1)
    addu $s6, $zero, $zero
    andi $a0, $a0, 0x3
    sb $a0, 0xE($t1)
    lui $v1, %hi(clip_middle_x)
    lh $v1, %lo(clip_middle_x)($v1)
    lui $v0, %hi(clip_middle_y)
    lh $v0, %lo(clip_middle_y)($v0)
    sll $a0, $a0, 2
    lui $t3, %hi(sprite_ways+0x2)
    addu $t3, $t3, $a0
    lhu $t3, %lo(sprite_ways+0x2)($t3)
    addu $s1, $a1, $v0
    lhu $v0, 0xA($t2)
    addu $s5, $zero, $zero
    addu $s0, $a2, $v1
    sh $t3, 0x36($sp)
    lhu $v1, 0xC($t2)
    lhu $a1, 0x8($t2)
    sll $v0, $v0, 1
    lui $s4, %hi(sprite_formats)
    addu $s4, $s4, $v0
    lhu $s4, %lo(sprite_formats)($s4)
    sll $v1, $v1, 1
    lui $s2, %hi(sprite_sizes)
    addu $s2, $s2, $v1
    lhu $s2, %lo(sprite_sizes)($s2)
    lhu $v1, 0x6($t2)
    lui $v0, %hi(sprite_ways)
    addu $v0, $v0, $a0
    lh $v0, %lo(sprite_ways)($v0)
    li $a0, -0x1
    addu $t3, $s0, $v1
    sw $t3, 0x1C($sp)
    addu $t3, $s1, $a1
    sw $t3, 0x24($sp)
    bne $v0, $a0, 3f
     sh $v0, 0x2E($sp)
    addiu $s5, $v1, -0x1
3:
    lhu $t3, 0x36($sp)
    sll $v0, $t3, 16
    sra $v0, $v0, 16
    beql $v0, $a0, 4f
     addiu $s6, $a1, -0x1
4:
    lui $v1, %hi(clip_edges)
    lh $v1, %lo(clip_edges)($v1)
    slt $v0, $s0, $v1
    beq $v0, $zero, 5f
     nop
    subu $s5, $v1, $s0
    addu $s0, $v1, $zero
5:
    lui $v1, %hi(clip_top)
    lh $v1, %lo(clip_top)($v1)
    slt $v0, $s1, $v1
    beq $v0, $zero, 6f
     nop
    subu $s6, $v1, $s1
    addu $s1, $v1, $zero
6:
    lui $v0, %hi(clip_right)
    lh $v0, %lo(clip_right)($v0)
    slt $v0, $v0, $s0
    bne $v0, $zero, 13f
     nop
    lui $v0, %hi(clip_bottom)
    lh $v0, %lo(clip_bottom)($v0)
    lw $t3, 0x1C($sp)
    slt $v0, $v0, $s1
    xori $v0, $v0, 0x1
    slt $v1, $s0, $t3
    and $v0, $v0, $v1
    beq $v0, $zero, 13f
     nop
    lw $t3, 0x24($sp)
    slt $v0, $s1, $t3
    beq $v0, $zero, 13f
     li $v0, 0x100
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    beq $v1, $v0, 7f
     li $v0, 0x100
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    lui $at, %hi(sprite_loaded_texture)
    sw $zero, %lo(sprite_loaded_texture)($at)
    lui $at, %hi(sprite_loaded_palette)
    sw $zero, %lo(sprite_loaded_palette)($at)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lui $v0, %hi(sprite_setup_list)
    addiu $v0, $v0, %lo(sprite_setup_list)
    sw $v0, 0x4($v1)
7:
    lui $a1, 0xE200                      # 0xE200001C
    ori $a1, $a1, 0x1C
    lui $v1, 0x50                        # 0x00504240
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    ori $v1, $v1, 0x4240
    lui $t0, 0xFC55                      # 0xFC550000
    lui $s3, 0xE700                      # 0xE7000000
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFB00                      # 0xFB000000
    sw $s3, 0x0($a0)
    sw $zero, 0x4($a0)
    sw $a1, 0x8($a0)
    sw $v1, 0xC($a0)
    sw $v0, 0x10($a0)
    lbu $v0, 0xA($t1)
    lbu $a1, 0xB($t1)
    lbu $a2, 0xC($t1)
    lbu $a3, 0xD($t1)
    ori $t0, $t0, 0x1AAA
    addiu $v1, $a0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFA00                      # 0xFA000000
    sw $v1, 0x18($a0)
    sll $v0, $v0, 24
    sll $a1, $a1, 16
    or $v0, $v0, $a1
    sll $a2, $a2, 8
    or $v0, $v0, $a2
    or $v0, $v0, $a3
    sw $v0, 0x14($a0)
    lbu $v1, 0x10($t1)
    lui $v0, 0x1134                      # 0x1134FE7F
    ori $v0, $v0, 0xFE7F
    sw $v0, 0x24($a0)
    li $v0, -0x100
    sw $t0, 0x20($a0)
    or $v1, $v1, $v0
    sw $v1, 0x1C($a0)
    lw $a1, 0x4($t1)
    lw $v0, 0x0($t2)
    lui $v1, %hi(sprite_loaded_texture)
    lw $v1, %lo(sprite_loaded_texture)($v1)
    addiu $a0, $a0, 0x28
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    addu $a3, $a1, $v0
    beq $a3, $v1, 8f
     andi $v1, $s4, 0xFFFF
    lw $v0, 0x4($t1)
    lw $a0, 0x0($t2)
    lhu $a1, 0x6($t2)
    lhu $a2, 0x8($t2)
    lui $at, %hi(sprite_loaded_texture)
    sw $a3, %lo(sprite_loaded_texture)($at)
    addu $a3, $s2, $zero
    sw $s4, 0x10($sp)
    jal SheetSpriteLoadTexture
     addu $a0, $v0, $a0
    andi $v1, $s4, 0xFFFF
8:
    li $v0, 0x2
    bne $v1, $v0, 12f
     andi $a0, $s7, 0xFFFF
    li $v0, 0xFE
    bne $a0, $v0, 9f
     sll $v0, $a0, 5
    lui $v0, %hi(sprite_loaded_palette)
    lw $v0, %lo(sprite_loaded_palette)($v0)
    lui $a2, %hi(white_palette)
    addiu $a2, $a2, %lo(white_palette)
    beq $v0, $a2, 12f
     nop
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    bne $s2, $zero, 10f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 11f
     lui $a1, 0x703                       # 0x07030000
9:
    lui $v1, %hi(sprite_loaded_palette)
    lw $v1, %lo(sprite_loaded_palette)($v1)
    addu $a2, $fp, $v0
    beq $a2, $v1, 12f
     nop
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    bne $s2, $zero, 10f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 11f
     lui $a1, 0x703                       # 0x07030000
10:
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x73F                       # 0x073FC000
11:
    ori $a1, $a1, 0xC000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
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
    sw $a2, 0x4($v0)
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $s3, 0x28($v0)
    sw $zero, 0x2C($v0)
12:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lw $t3, 0x1C($sp)
    lui $a0, 0xE400                      # 0xE4000000
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $t3, 2
    lw $t3, 0x24($sp)
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    sll $v1, $t3, 2
    andi $v1, $v1, 0xFFF
    or $v1, $v1, $a0
    or $v0, $v0, $v1
    sw $v0, 0x0($a1)
    sll $v0, $s0, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    sll $v1, $s1, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sll $v1, $s5, 21
    sw $v0, 0x8($a1)
    sll $v0, $s6, 5
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($a1)
    sw $v0, 0x10($a1)
    lhu $t3, 0x2E($sp)
    lui $a3, 0xFCFF                      # 0xFCFFFFFF
    ori $a3, $a3, 0xFFFF
    sll $v1, $t3, 26
    lhu $t3, 0x36($sp)
    lui $a2, 0xFFFC                      # 0xFFFCF279
    ori $a2, $a2, 0xF279
    sll $v0, $t3, 10
    andi $v0, $v0, 0xFC00
    or $v1, $v1, $v0
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x18($a1)
    addiu $v0, $a1, 0x28
    sw $v1, 0x14($a1)
    sw $zero, 0x1C($a1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a3, 0x20($a1)
    sw $a2, 0x24($a1)
13:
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

# @routine 80012FA8 SheetSpriteDrawFlash
# WHAT IT DOES: Draws a sprite at its own size, flipped or not, with a white light over it.
# HOW: Draws it plain, then once more in the white palette, as solid as its brightness says.
# Entry: the sprite. Exit: nothing.
.section .text.SheetSpriteDrawFlash, "ax", @progbits
.globl SheetSpriteDrawFlash
SheetSpriteDrawFlash:
    addiu $sp, $sp, -0x70
    sw $s0, 0x48($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x6C($sp)
    sw $fp, 0x68($sp)
    sw $s7, 0x64($sp)
    sw $s6, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s4, 0x58($sp)
    sw $s3, 0x54($sp)
    sw $s2, 0x50($sp)
    sw $s1, 0x4C($sp)
    lw $v0, 0x4($s0)
    lw $v1, 0x4($v0)
    addiu $a3, $v0, 0x8
    lhu $v0, 0x8($s0)
    sll $v1, $v1, 4
    addu $fp, $a3, $v1
    lbu $v1, 0xD($s0)
    sll $v0, $v0, 4
    bne $v1, $zero, 1f
     addu $a3, $a3, $v0
    lhu $s5, 0x4($a3)
    j 2f
     nop
1:
    addiu $s5, $v1, -0x1
2:
    lbu $a0, 0xC($s0)
    lh $a2, 0x0($s0)
    lh $a1, 0x2($s0)
    addu $s7, $zero, $zero
    andi $a0, $a0, 0x3
    sb $a0, 0xC($s0)
    lui $v1, %hi(clip_middle_x)
    lh $v1, %lo(clip_middle_x)($v1)
    lui $v0, %hi(clip_middle_y)
    lh $v0, %lo(clip_middle_y)($v0)
    sll $a0, $a0, 2
    lui $t3, %hi(sprite_ways+0x2)
    addu $t3, $t3, $a0
    lhu $t3, %lo(sprite_ways+0x2)($t3)
    addu $s2, $a1, $v0
    lhu $v0, 0xA($a3)
    addu $s6, $zero, $zero
    addu $s1, $a2, $v1
    sh $t3, 0x36($sp)
    lhu $v1, 0xC($a3)
    lhu $a1, 0x8($a3)
    sll $v0, $v0, 1
    lui $s3, %hi(sprite_formats)
    addu $s3, $s3, $v0
    lhu $s3, %lo(sprite_formats)($s3)
    sll $v1, $v1, 1
    lui $s4, %hi(sprite_sizes)
    addu $s4, $s4, $v1
    lhu $s4, %lo(sprite_sizes)($s4)
    lhu $v1, 0x6($a3)
    lui $v0, %hi(sprite_ways)
    addu $v0, $v0, $a0
    lh $v0, %lo(sprite_ways)($v0)
    li $a0, -0x1
    addu $t3, $s1, $v1
    sw $t3, 0x1C($sp)
    addu $t3, $s2, $a1
    sw $t3, 0x24($sp)
    bne $v0, $a0, 3f
     sh $v0, 0x2E($sp)
    addiu $s6, $v1, -0x1
3:
    lhu $t3, 0x36($sp)
    sll $v0, $t3, 16
    sra $v0, $v0, 16
    beql $v0, $a0, 4f
     addiu $s7, $a1, -0x1
4:
    lui $v1, %hi(clip_edges)
    lh $v1, %lo(clip_edges)($v1)
    slt $v0, $s1, $v1
    beq $v0, $zero, 5f
     nop
    subu $s6, $v1, $s1
    addu $s1, $v1, $zero
5:
    lui $v1, %hi(clip_top)
    lh $v1, %lo(clip_top)($v1)
    slt $v0, $s2, $v1
    beq $v0, $zero, 6f
     nop
    subu $s7, $v1, $s2
    addu $s2, $v1, $zero
6:
    lui $v0, %hi(clip_right)
    lh $v0, %lo(clip_right)($v0)
    slt $v0, $v0, $s1
    bne $v0, $zero, 19f
     nop
    lui $v0, %hi(clip_bottom)
    lh $v0, %lo(clip_bottom)($v0)
    lw $t3, 0x1C($sp)
    slt $v0, $v0, $s2
    xori $v0, $v0, 0x1
    slt $v1, $s1, $t3
    and $v0, $v0, $v1
    beq $v0, $zero, 19f
     nop
    lw $t3, 0x24($sp)
    slt $v0, $s2, $t3
    beq $v0, $zero, 19f
     li $v0, 0x100
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    beq $v1, $v0, 7f
     li $v0, 0x100
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    lui $at, %hi(sprite_loaded_texture)
    sw $zero, %lo(sprite_loaded_texture)($at)
    lui $at, %hi(sprite_loaded_palette)
    sw $zero, %lo(sprite_loaded_palette)($at)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lui $v0, %hi(sprite_setup_list)
    addiu $v0, $v0, %lo(sprite_setup_list)
    sw $v0, 0x4($v1)
7:
    lw $v0, 0x4($s0)
    lw $v1, 0x0($a3)
    lui $a0, %hi(sprite_loaded_texture)
    lw $a0, %lo(sprite_loaded_texture)($a0)
    addu $v1, $v0, $v1
    beql $v1, $a0, 8f
     andi $v1, $s3, 0xFFFF
    lw $a0, 0x0($a3)
    lhu $a1, 0x6($a3)
    lhu $a2, 0x8($a3)
    addu $a3, $s4, $zero
    lui $at, %hi(sprite_loaded_texture)
    sw $v1, %lo(sprite_loaded_texture)($at)
    sw $s3, 0x10($sp)
    jal SheetSpriteLoadTexture
     addu $a0, $v0, $a0
    andi $v1, $s3, 0xFFFF
8:
    li $v0, 0x2
    bne $v1, $v0, 15f
     lui $a3, 0xE200                      # 0xE2000000
    andi $a2, $s5, 0xFFFF
    li $v0, 0xFE
    bne $a2, $v0, 11f
     nop
    lui $v0, %hi(sprite_loaded_palette)
    lw $v0, %lo(sprite_loaded_palette)($v0)
    lui $a2, %hi(white_palette)
    addiu $a2, $a2, %lo(white_palette)
    beq $v0, $a2, 16f
     ori $a3, $a3, 0x1C
    lui $at, %hi(sprite_loaded_palette)
    sw $a2, %lo(sprite_loaded_palette)($at)
    bne $s4, $zero, 9f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 10f
     lui $a1, 0x703                       # 0x07030000
9:
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x73F                       # 0x073FC000
10:
    ori $a1, $a1, 0xC000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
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
    sw $a2, 0x4($v0)
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    sw $v1, 0x28($v0)
    j 14f
     sw $zero, 0x2C($v0)
11:
    lui $at, %hi(sprite_loaded_palette)
    sw $zero, %lo(sprite_loaded_palette)($at)
    bne $s4, $zero, 12f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    j 13f
     lui $a1, 0x703                       # 0x07030000
12:
    ori $a0, $a0, 0x100
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a1, 0x73F                       # 0x073FC000
13:
    ori $a1, $a1, 0xC000
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFD10                      # 0xFD100000
    sw $v0, 0x0($v1)
    sll $v0, $a2, 5
    addu $v0, $fp, $v0
    sw $v0, 0x4($v1)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x8($v1)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x14($v1)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x18($v1)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF000                      # 0xF0000000
    sw $v0, 0x20($v1)
    addiu $v0, $v1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $zero, 0xC($v1)
    sw $a0, 0x10($v1)
    sw $zero, 0x1C($v1)
    sw $a1, 0x24($v1)
    sw $v0, 0x28($v1)
    sw $zero, 0x2C($v1)
14:
    lui $a3, 0xE200                      # 0xE200001C
15:
    ori $a3, $a3, 0x1C
16:
    lui $a2, 0x50                        # 0x00504240
    ori $a2, $a2, 0x4240
    lui $t0, 0xFC11                      # 0xFC110000
    lui $t1, %hi(draw_list_end)
    lw $t1, %lo(draw_list_end)($t1)
    lw $t3, 0x1C($sp)
    lui $a0, 0xE400                      # 0xE4000000
    addiu $v0, $t1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $t3, 2
    lw $t3, 0x24($sp)
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    sll $v1, $t3, 2
    andi $v1, $v1, 0xFFF
    or $v1, $v1, $a0
    or $v0, $v0, $v1
    sw $v0, 0x0($t1)
    sll $v0, $s1, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    sll $v1, $s2, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($t1)
    addiu $v0, $t1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sll $v1, $s6, 21
    sw $v0, 0x8($t1)
    sll $v0, $s7, 5
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    addiu $v0, $t1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($t1)
    sw $v0, 0x10($t1)
    lhu $t3, 0x2E($sp)
    ori $t0, $t0, 0x9623
    lui $a1, 0xFF2F                      # 0xFF2FFFFF
    sll $v1, $t3, 26
    lhu $t3, 0x36($sp)
    ori $a1, $a1, 0xFFFF
    lui $t2, 0xE700                      # 0xE7000000
    sw $t2, 0x18($t1)
    sw $zero, 0x1C($t1)
    sw $a3, 0x20($t1)
    sw $a2, 0x24($t1)
    sw $t0, 0x28($t1)
    sw $a1, 0x2C($t1)
    sll $v0, $t3, 10
    andi $v0, $v0, 0xFC00
    or $v1, $v1, $v0
    addiu $v0, $t1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $t1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $t1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $t1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFA00                      # 0xFA000000
    sw $v1, 0x14($t1)
    sw $v0, 0x30($t1)
    lbu $v1, 0xB($s0)
    lui $a1, %hi(white_palette)
    addiu $a1, $a1, %lo(white_palette)
    li $v0, -0x100
    lui $at, %hi(sprite_loaded_palette)
    sw $a1, %lo(sprite_loaded_palette)($at)
    or $v1, $v1, $v0
    bne $s4, $zero, 17f
     sw $v1, 0x34($t1)
    lui $v1, 0xF500                      # 0xF5000100
    ori $v1, $v1, 0x100
    j 18f
     lui $a0, 0x703                       # 0x07030000
17:
    lui $v1, 0xF500                      # 0xF5000100
    ori $v1, $v1, 0x100
    lui $a0, 0x73F                       # 0x073FC000
18:
    ori $a0, $a0, 0xC000
    addiu $v0, $t1, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFD10                      # 0xFD100000
    sw $v0, 0x38($t1)
    addiu $v0, $t1, 0x48
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x40($t1)
    addiu $v0, $t1, 0x50
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x4C($t1)
    addiu $v0, $t1, 0x58
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x50($t1)
    addiu $v0, $t1, 0x60
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF000                      # 0xF0000000
    sw $v0, 0x58($t1)
    addiu $v0, $t1, 0x68
    sw $a1, 0x3C($t1)
    sw $zero, 0x44($t1)
    sw $v1, 0x48($t1)
    sw $zero, 0x54($t1)
    sw $a0, 0x5C($t1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $t2, 0x60($t1)
    sw $zero, 0x64($t1)
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lw $t3, 0x1C($sp)
    lui $a0, 0xE400                      # 0xE4000000
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $t3, 2
    lw $t3, 0x24($sp)
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    sll $v1, $t3, 2
    andi $v1, $v1, 0xFFF
    or $v1, $v1, $a0
    or $v0, $v0, $v1
    sw $v0, 0x0($a1)
    sll $v0, $s1, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    sll $v1, $s2, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sll $v1, $s6, 21
    sw $v0, 0x8($a1)
    sll $v0, $s7, 5
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($a1)
    sw $v0, 0x10($a1)
    lhu $t3, 0x2E($sp)
    lui $a3, 0xFCFF                      # 0xFCFFFFFF
    ori $a3, $a3, 0xFFFF
    sll $v1, $t3, 26
    lhu $t3, 0x36($sp)
    lui $a2, 0xFFFC                      # 0xFFFCF279
    ori $a2, $a2, 0xF279
    sll $v0, $t3, 10
    andi $v0, $v0, 0xFC00
    or $v1, $v1, $v0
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
    lui $v0, 0xFA00                      # 0xFA000000
    sw $v0, 0x28($a1)
    li $v0, -0x1
    sw $v1, 0x14($a1)
    sw $zero, 0x1C($a1)
    sw $a3, 0x20($a1)
    sw $a2, 0x24($a1)
    sw $v0, 0x2C($a1)
19:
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

# @routine 800136E0 SheetSpriteDrawRow
# WHAT IT DOES: Draws one row of a sprite of two rows at any size about its middle, flipped or not, with light on it.
# HOW: As SheetSpriteDrawScaledLit. A row is 30 lines high and the second one starts at line 32 of the texture. It is drawn in the
#   sprite microcode's mode for textures that are shrunk. The palette loaded last is kept only for the white one.
# Entry: the sprite; its alpha is 1 for the second row. Exit: nothing.
.section .text.SheetSpriteDrawRow, "ax", @progbits
.globl SheetSpriteDrawRow
SheetSpriteDrawRow:
    addiu $sp, $sp, -0x70
    sw $s0, 0x48($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x6C($sp)
    sw $fp, 0x68($sp)
    sw $s7, 0x64($sp)
    sw $s6, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s4, 0x58($sp)
    sw $s3, 0x54($sp)
    sw $s2, 0x50($sp)
    sw $s1, 0x4C($sp)
    lw $v1, 0x4($s0)
    lw $v0, 0x4($v1)
    addiu $t0, $v1, 0x8
    lhu $v1, 0x8($s0)
    sll $v0, $v0, 4
    addu $v0, $t0, $v0
    sll $v1, $v1, 4
    addu $t0, $t0, $v1
    sw $v0, 0x1C($sp)
    lhu $v0, 0xA($t0)
    lhu $v1, 0xC($t0)
    sll $v0, $v0, 1
    lui $t2, %hi(sprite_formats)
    addu $t2, $t2, $v0
    lhu $t2, %lo(sprite_formats)($t2)
    lbu $v0, 0x12($s0)
    sll $v1, $v1, 1
    lui $s4, %hi(sprite_sizes)
    addu $s4, $s4, $v1
    lhu $s4, %lo(sprite_sizes)($s4)
    lbu $v1, 0x13($s0)
    sll $v0, $v0, 2
    lui $t3, %hi(sprite_ways)
    addu $t3, $t3, $v0
    lhu $t3, %lo(sprite_ways)($t3)
    sh $t3, 0x26($sp)
    lui $at, %hi(sprite_ways+0x2)
    addu $at, $at, $v0
    lhu $v0, %lo(sprite_ways+0x2)($at)
    bne $v1, $zero, 1f
     sh $v0, 0x2E($sp)
    lhu $s6, 0x4($t0)
    j 2f
     nop
1:
    addiu $s6, $v1, -0x1
2:
    lhu $v1, 0xA($s0)
    li $a0, 0x7FFF
    sltu $v0, $a0, $v1
    sltiu $v1, $v1, 0x1
    or $v0, $v0, $v1
    bne $v0, $zero, 26f
     nop
    lhu $v0, 0xC($s0)
    sltu $v1, $a0, $v0
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bne $v1, $zero, 26f
     lui $v1, 0x1                         # 0x0001E000
    lhu $v0, 0xC($s0)
    ori $v1, $v1, 0xE000
    div $zero, $v1, $v0
    bne $v0, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v0, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 4f
     nop
    break 6
4:
    mflo $v1
    lbu $v0, 0x12($s0)
    andi $v0, $v0, 0x3
    sb $v0, 0x12($s0)
    lhu $t1, 0x6($t0)
    lhu $v0, 0xA($s0)
    sll $a0, $t1, 12
    div $zero, $a0, $v0
    bne $v0, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $v0, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $a0, $at, 6f
     nop
    break 6
6:
    mflo $a0
    lh $a1, 0x2($s0)
    addu $s5, $zero, $zero
    lh $a2, 0x0($s0)
    sll $a1, $a1, 2
    lui $v0, %hi(clip_middle_y)
    lh $v0, %lo(clip_middle_y)($v0)
    sll $a2, $a2, 2
    lhu $t3, 0x26($sp)
    sll $v0, $v0, 2
    sll $v1, $v1, 16
    sra $a3, $v1, 16
    srl $v1, $v1, 31
    addu $v1, $a3, $v1
    sra $v1, $v1, 1
    subu $a1, $a1, $v1
    addu $s2, $a1, $v0
    lui $v0, %hi(clip_middle_x)
    lh $v0, %lo(clip_middle_x)($v0)
    addu $fp, $s2, $a3
    li $a1, -0x1
    sll $v0, $v0, 2
    sll $a0, $a0, 16
    sra $v1, $a0, 16
    srl $a0, $a0, 31
    addu $a0, $v1, $a0
    sra $a0, $a0, 1
    subu $a2, $a2, $a0
    addu $s1, $a2, $v0
    sll $v0, $t3, 16
    sra $a0, $v0, 16
    bne $a0, $a1, 7f
     addu $s7, $s1, $v1
    sll $v0, $t1, 2
    addiu $s5, $v0, -0x4
7:
    lui $v0, %hi(clip_edges)
    lh $v0, %lo(clip_edges)($v0)
    addu $v1, $v0, $zero
    sll $v0, $v0, 2
    slt $v0, $s1, $v0
    beq $v0, $zero, 10f
     nop
    bne $a0, $a1, 8f
     sll $v0, $v1, 2
    subu $v0, $v0, $s1
    j 9f
     subu $s5, $s5, $v0
8:
    subu $s5, $v0, $s1
9:
    lui $v0, %hi(clip_edges)
    lh $v0, %lo(clip_edges)($v0)
    sll $s1, $v0, 2
10:
    lhu $t3, 0x2E($sp)
    sll $v0, $t3, 16
    sra $a1, $v0, 16
    nor $v0, $zero, $a1
    sltiu $v0, $v0, 0x1
    subu $v0, $zero, $v0
    andi $a0, $v0, 0x74
    lui $v0, %hi(clip_top)
    lh $v0, %lo(clip_top)($v0)
    li $a2, -0x1
    addu $v1, $v0, $zero
    sll $v0, $v0, 2
    slt $v0, $s2, $v0
    beq $v0, $zero, 13f
     addu $s3, $a0, $zero
    bne $a1, $a2, 11f
     sll $v0, $v1, 2
    subu $v0, $v0, $s2
    j 12f
     subu $s3, $a0, $v0
11:
    subu $s3, $v0, $s2
12:
    lui $v0, %hi(clip_top)
    lh $v0, %lo(clip_top)($v0)
    sll $s2, $v0, 2
13:
    lbu $v0, 0x14($s0)
    lui $v1, %hi(clip_right)
    lh $v1, %lo(clip_right)($v1)
    xori $v0, $v0, 0x1
    sltiu $v0, $v0, 0x1
    sll $v0, $v0, 7
    sll $v1, $v1, 2
    slt $v1, $v1, $s1
    bne $v1, $zero, 26f
     addu $s3, $s3, $v0
    lui $v0, %hi(clip_bottom)
    lh $v0, %lo(clip_bottom)($v0)
    slt $v1, $s1, $s7
    sll $v0, $v0, 2
    slt $v0, $v0, $s2
    xori $v0, $v0, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 26f
     slt $v0, $s2, $fp
    beq $v0, $zero, 26f
     li $v0, 0x100
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    beq $v1, $v0, 14f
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
14:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a0)
    sw $zero, 0x4($a0)
    lhu $v0, 0xA($s0)
    addiu $v1, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sltiu $v0, $v0, 0x401
    beq $v0, $zero, 15f
     addiu $v0, $a0, 0x10
    lhu $v0, 0xC($s0)
    sltiu $v0, $v0, 0x401
    bne $v0, $zero, 16f
     addiu $v0, $a0, 0x10
15:
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xB00                       # 0x0B000000
    sw $v0, 0x8($a0)
    j 17f
     li $v0, 0x1C
16:
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xB00                       # 0x0B000000
    sw $v0, 0x8($a0)
    li $v0, 0xC
17:
    sw $v0, 0xC($a0)
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v1, 0xFC11                      # 0xFC11FE23
    ori $v1, $v1, 0xFE23
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    li $v0, -0xC07
    sw $v0, 0x4($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFA00                      # 0xFA000000
    sw $v1, 0x0($a1)
    sw $v0, 0x8($a1)
    lbu $v1, 0x11($s0)
    sll $v0, $v1, 24
    sll $a0, $v1, 16
    or $v0, $v0, $a0
    sll $v1, $v1, 8
    or $v0, $v0, $v1
    ori $v0, $v0, 0xFF
    sw $v0, 0xC($a1)
    lw $a0, 0x4($s0)
    lw $v0, 0x0($t0)
    lui $v1, %hi(sprite_loaded_texture)
    lw $v1, %lo(sprite_loaded_texture)($v1)
    addu $a3, $a0, $v0
    beql $a3, $v1, 18f
     andi $a0, $s6, 0xFFFF
    lw $v0, 0x4($s0)
    lw $a0, 0x0($t0)
    lhu $a1, 0x6($t0)
    lhu $a2, 0x8($t0)
    lui $at, %hi(sprite_loaded_texture)
    sw $a3, %lo(sprite_loaded_texture)($at)
    addu $a3, $s4, $zero
    sw $t2, 0x10($sp)
    jal SheetSpriteLoadTexture
     addu $a0, $v0, $a0
    andi $a0, $s6, 0xFFFF
18:
    lw $t3, 0x1C($sp)
    lui $v1, %hi(sprite_loaded_palette)
    lw $v1, %lo(sprite_loaded_palette)($v1)
    sll $v0, $a0, 5
    addu $a2, $t3, $v0
    beq $a2, $v1, 24f
     li $v0, 0xFE
    lui $at, %hi(sprite_loaded_palette)
    bne $a0, $v0, 20f
     sw $a2, %lo(sprite_loaded_palette)($at)
    lui $a3, %hi(white_palette)
    addiu $a3, $a3, %lo(white_palette)
    beq $a2, $a3, 25f
     lui $t0, 0xFCFF                      # 0xFCFF0000
    lui $at, %hi(sprite_loaded_palette)
    sw $a3, %lo(sprite_loaded_palette)($at)
    bne $s4, $zero, 19f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x703                       # 0x0703C000
    ori $a1, $a1, 0xC000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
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
    j 23f
     sw $a3, 0x4($v0)
19:
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x73F                       # 0x073FC000
    ori $a1, $a1, 0xC000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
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
    j 23f
     sw $a3, 0x4($v0)
20:
    lui $at, %hi(sprite_loaded_palette)
    sw $zero, %lo(sprite_loaded_palette)($at)
    bne $s4, $zero, 21f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    j 22f
     lui $a1, 0x703                       # 0x07030000
21:
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x73F                       # 0x073FC000
22:
    ori $a1, $a1, 0xC000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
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
    sw $a2, 0x4($v0)
23:
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    sw $v1, 0x28($v0)
    sw $zero, 0x2C($v0)
24:
    lui $t0, 0xFCFF                      # 0xFCFFFFFF
25:
    ori $t0, $t0, 0xFFFF
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $a3, 0xFFFC                      # 0xFFFC0000
    andi $v1, $s7, 0xFFF
    sll $v1, $v1, 12
    lui $a0, 0xE400                      # 0xE4000000
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    andi $v0, $fp, 0xFFF
    or $v0, $v0, $a0
    or $v1, $v1, $v0
    andi $v0, $s1, 0xFFF
    sll $v0, $v0, 12
    sw $v1, 0x0($a1)
    andi $v1, $s2, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE100                      # 0xE1000000
    sll $v1, $s5, 19
    sw $v0, 0x8($a1)
    sll $v0, $s3, 3
    andi $v0, $v0, 0xFFF8
    or $v1, $v1, $v0
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF100                      # 0xF1000000
    sw $v1, 0xC($a1)
    sw $v0, 0x10($a1)
    lhu $t3, 0x26($sp)
    lhu $v0, 0xA($s0)
    lhu $a2, 0xC($s0)
    sll $a0, $t3, 16
    sra $a0, $a0, 16
    mult $a0, $v0
    mflo $a0
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x18($a1)
    sw $zero, 0x1C($a1)
    lhu $t3, 0x2E($sp)
    ori $a3, $a3, 0xF279
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v1, $t3, 16
    sra $v1, $v1, 16
    mult $v1, $a2
    mflo $v1
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFA00                      # 0xFA000000
    sw $v0, 0x28($a1)
    li $v0, -0x1
    sw $t0, 0x20($a1)
    sw $a3, 0x24($a1)
    sw $v0, 0x2C($a1)
    sll $a0, $a0, 16
    andi $v1, $v1, 0xFFFF
    or $a0, $a0, $v1
    sw $a0, 0x14($a1)
26:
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

# @routine 80013EA0 SheetSpriteLoadTexture
# WHAT IT DOES: Loads a sprite's texels into the texture memory.
# HOW: A picture whose lines fill whole 64 bit words goes in one block, any other line by line.
# Entry: the texels, the width, the height, the size (0 for 16 colours, else 256), the format. Exit: nothing.
.section .text.SheetSpriteLoadTexture, "ax", @progbits
.globl SheetSpriteLoadTexture
SheetSpriteLoadTexture:
    addu $t2, $a0, $zero
    lw $v1, 0x10($sp)
    addu $t3, $a1, $zero
    addu $t4, $a2, $zero
    andi $a3, $a3, 0xFFFF
    bne $a3, $zero, 8f
     addu $t1, $v1, $zero
    andi $v0, $a1, 0xF
    bnel $v0, $zero, 7f
     lui $a1, 0x708                       # 0x07080000
    lui $a0, 0x708                       # 0x07080200
    lui $a2, %hi(draw_list_end)
    lw $a2, %lo(draw_list_end)($a2)
    ori $a0, $a0, 0x200
    li $t0, 0x800
    andi $v1, $v1, 0x7
    sll $v1, $v1, 21
    addiu $v0, $a2, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFD10                      # 0xFD100000
    or $v0, $v1, $v0
    sw $v0, 0x0($a2)
    addiu $v0, $a2, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF510                      # 0xF5100000
    or $v1, $v1, $v0
    addiu $v0, $a2, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x10($a2)
    addiu $v0, $a2, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v1, 0x8($a2)
    andi $v1, $t3, 0xFFFF
    sw $a0, 0xC($a2)
    srl $a0, $v1, 4
    sw $t2, 0x4($a2)
    sw $zero, 0x14($a2)
    beq $a0, $zero, 1f
     sw $v0, 0x18($a2)
    addiu $t0, $a0, 0x7FF
1:
    andi $v0, $t4, 0xFFFF
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 2f
     li $v1, 0x7FF
2:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a0, $zero, 5f
     or $a3, $v0, $v1
    div $zero, $t0, $a0
    bne $a0, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $a0, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t0, $at, 4f
     nop
    break 6
4:
    mflo $v0
    nop
    nop
    j 6f
     andi $v0, $v0, 0xFFF
5:
    andi $v0, $t0, 0xFFF
6:
    or $v0, $a3, $v0
    sw $v0, 0x1C($a2)
    lui $a2, %hi(draw_list_end)
    lw $a2, %lo(draw_list_end)($a2)
    lui $a3, 0x8                         # 0x00080200
    ori $a3, $a3, 0x200
    andi $a1, $t1, 0x7
    sll $a1, $a1, 21
    andi $a0, $t3, 0xFFFF
    lui $v1, 0xF500                      # 0xF5000000
    addiu $v0, $a2, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a2)
    addiu $v0, $a2, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    srl $v0, $a0, 1
    j 15f
     addiu $v0, $v0, 0x7
7:
    ori $a1, $a1, 0x200
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    lui $t1, 0x8                         # 0x00080200
    ori $t1, $t1, 0x200
    andi $t0, $v1, 0x7
    sll $t0, $t0, 21
    andi $a3, $t3, 0xFFFF
    srl $a2, $a3, 1
    lui $v1, 0xFD08                      # 0xFD080000
    addiu $a3, $a3, -0x1
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a2, -0x1
    andi $v0, $v0, 0xFFF
    or $v0, $v0, $v1
    or $v0, $t0, $v0
    sw $v0, 0x0($a0)
    addiu $v0, $a0, 0x10
    addiu $a2, $a2, 0x7
    sra $a2, $a2, 3
    andi $a2, $a2, 0x1FF
    sll $a2, $a2, 9
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF508                      # 0xF5080000
    or $v0, $a2, $v0
    or $v0, $t0, $v0
    sw $v0, 0x8($a0)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x10($a0)
    addiu $v0, $a0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF400                      # 0xF4000000
    sll $v1, $a3, 1
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    sw $a1, 0xC($a0)
    andi $a1, $t4, 0xFFFF
    addiu $a1, $a1, -0x1
    sll $a1, $a1, 2
    andi $a1, $a1, 0xFFF
    sw $v0, 0x18($a0)
    lui $v0, 0x700                       # 0x07000000
    or $v0, $a1, $v0
    or $v1, $v1, $v0
    addiu $v0, $a0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x20($a0)
    addiu $v0, $a0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF500                      # 0xF5000000
    or $a2, $a2, $v0
    or $t0, $t0, $a2
    addiu $v0, $a0, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF200                      # 0xF2000000
    sll $a3, $a3, 2
    andi $a3, $a3, 0xFFF
    sll $a3, $a3, 12
    or $a3, $a3, $a1
    sw $t2, 0x4($a0)
    sw $zero, 0x14($a0)
    sw $v1, 0x1C($a0)
    sw $zero, 0x24($a0)
    sw $t0, 0x28($a0)
    sw $t1, 0x2C($a0)
    sw $v0, 0x30($a0)
    j 17f
     sw $a3, 0x34($a0)
8:
    andi $v0, $a1, 0x7
    bne $v0, $zero, 16f
     lui $t0, 0x708                       # 0x07080000
    lui $a0, 0x708                       # 0x07080200
    lui $a2, %hi(draw_list_end)
    lw $a2, %lo(draw_list_end)($a2)
    ori $a0, $a0, 0x200
    li $t0, 0x800
    andi $v1, $v1, 0x7
    sll $v1, $v1, 21
    addiu $v0, $a2, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFD10                      # 0xFD100000
    or $v0, $v1, $v0
    sw $v0, 0x0($a2)
    addiu $v0, $a2, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF510                      # 0xF5100000
    or $v1, $v1, $v0
    addiu $v0, $a2, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x10($a2)
    addiu $v0, $a2, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v1, 0x8($a2)
    andi $v1, $t3, 0xFFFF
    sw $a0, 0xC($a2)
    srl $a0, $v1, 3
    sw $t2, 0x4($a2)
    sw $zero, 0x14($a2)
    beq $a0, $zero, 9f
     sw $v0, 0x18($a2)
    addiu $t0, $a0, 0x7FF
9:
    andi $v0, $t4, 0xFFFF
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x1
    sra $v0, $v0, 1
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 10f
     li $v1, 0x7FF
10:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a0, $zero, 13f
     or $a3, $v0, $v1
    div $zero, $t0, $a0
    bne $a0, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $a0, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $t0, $at, 12f
     nop
    break 6
12:
    mflo $v0
    nop
    nop
    j 14f
     andi $v0, $v0, 0xFFF
13:
    andi $v0, $t0, 0xFFF
14:
    or $v0, $a3, $v0
    sw $v0, 0x1C($a2)
    lui $a2, %hi(draw_list_end)
    lw $a2, %lo(draw_list_end)($a2)
    lui $a3, 0x8                         # 0x00080200
    ori $a3, $a3, 0x200
    andi $a1, $t1, 0x7
    sll $a1, $a1, 21
    andi $a0, $t3, 0xFFFF
    lui $v1, 0xF508                      # 0xF5080000
    addiu $v0, $a2, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a2)
    addiu $v0, $a2, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x7
15:
    sra $v0, $v0, 3
    andi $v0, $v0, 0x1FF
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    or $a1, $a1, $v0
    addiu $v0, $a2, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF200                      # 0xF2000000
    addiu $a0, $a0, -0x1
    sll $a0, $a0, 2
    andi $a0, $a0, 0xFFF
    sll $a0, $a0, 12
    sw $v0, 0x10($a2)
    andi $v0, $t4, 0xFFFF
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    or $a0, $a0, $v0
    sw $zero, 0x4($a2)
    sw $a1, 0x8($a2)
    sw $a3, 0xC($a2)
    j 17f
     sw $a0, 0x14($a2)
16:
    ori $t0, $t0, 0x200
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $t1, 0x8                         # 0x00080200
    ori $t1, $t1, 0x200
    andi $a3, $v1, 0x7
    sll $a3, $a3, 21
    andi $v1, $t3, 0xFFFF
    addiu $a2, $v1, -0x1
    lui $a0, 0xFD08                      # 0xFD080000
    addiu $v1, $v1, 0x7
    sra $v1, $v1, 3
    andi $v1, $v1, 0x1FF
    sll $v1, $v1, 9
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    andi $v0, $a2, 0xFFF
    or $v0, $v0, $a0
    or $v0, $a3, $v0
    sw $v0, 0x0($a1)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF508                      # 0xF5080000
    or $v1, $v1, $v0
    or $a3, $a3, $v1
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x10($a1)
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF400                      # 0xF4000000
    sll $a2, $a2, 2
    andi $a2, $a2, 0xFFF
    sll $a2, $a2, 12
    andi $v1, $t4, 0xFFFF
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sw $v0, 0x18($a1)
    lui $v0, 0x700                       # 0x07000000
    or $v0, $v1, $v0
    or $v0, $a2, $v0
    sw $v0, 0x1C($a1)
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x20($a1)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF200                      # 0xF2000000
    or $a2, $a2, $v1
    sw $t2, 0x4($a1)
    sw $a3, 0x8($a1)
    sw $t0, 0xC($a1)
    sw $zero, 0x14($a1)
    sw $zero, 0x24($a1)
    sw $a3, 0x28($a1)
    sw $t1, 0x2C($a1)
    sw $v0, 0x30($a1)
    sw $a2, 0x34($a1)
17:
    jr $ra
     nop

# @routine 80014440 SheetSpriteMakeWhitePalette
# WHAT IT DOES: Makes the white palette.
# HOW: Colour 0 is clear, the 255 others are white.
# Entry: nothing. Exit: nothing.
.section .text.SheetSpriteMakeWhitePalette, "ax", @progbits
.globl SheetSpriteMakeWhitePalette
SheetSpriteMakeWhitePalette:
    lui $v0, %hi(white_palette)
    addiu $v0, $v0, %lo(white_palette)
    sh $zero, 0x0($v0)
    li $a0, 0x1
    ori $a1, $zero, 0xFFFF
    addiu $v1, $v0, 0x2
1:
    sh $a1, 0x0($v1)
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x100
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0x2
    jr $ra
     nop
