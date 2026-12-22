# Drawing a picture made of tiles: a map says which tile stands where, and each
# tile has a picture, a palette and a way to be turned over.

.set noreorder
.set noat
.set nomacro

# @routine 80038420 TileMapDraw
# WHAT IT DOES: Draws the part of a tile map that shows in its window.
# HOW: Goes over the window tile by tile from the one its corner lies in, wrapping round at the map's
#      edges. A tile that sticks out at the left or top is cut and its texture started further in, one
#      that sticks out at the right or bottom ends a dot before the edge. A tile turned over is read
#      from its far edge backwards. Palette and picture are loaded when they change. A list of its own
#      is taken from the frame's memory and called at the end, though nothing is ever put in it.
# Entry: the map. Exit: nothing.
.section .text.TileMapDraw, "ax", @progbits
.globl TileMapDraw
TileMapDraw:
    addiu $sp, $sp, -0x88
    sw $ra, 0x84($sp)
    sw $fp, 0x80($sp)
    addu $fp, $sp, $zero
    sw $a0, 0x88($fp)
    lw $v0, 0x88($fp)
    lw $v1, 0x20($v0)
    sw $v1, 0x48($fp)
    lw $v0, 0x88($fp)
    lw $v1, 0x1C($v0)
    sw $v1, 0x4C($fp)
    lw $v0, 0x88($fp)
    lw $v1, 0x24($v0)
    sw $v1, 0x68($fp)
    lw $v0, 0x88($fp)
    lw $v1, 0x28($v0)
    sw $v1, 0x6C($fp)
    sw $zero, 0x70($fp)
    sw $zero, 0x5C($fp)
    li $v0, -0x1
    sh $v0, 0x3C($fp)
    lw $v0, 0x88($fp)
    lhu $v1, 0x10($v0)
    sh $v1, 0x14($fp)
    lw $v0, 0x88($fp)
    lhu $v1, 0x0($v0)
    sh $v1, 0x10($fp)
    jal PictureAlloc
     li $a0, 0x1B30
    addu $v1, $v0, $zero
    beq $v1, $zero, 40f
     sw $v1, 0x60($fp)
    lw $v0, 0x60($fp)
    sw $v0, 0x64($fp)
    lh $v0, 0x14($fp)
    lui $v1, %hi(clip_edges)
    lh $v1, %lo(clip_edges)($v1)
    slt $v0, $v0, $v1
    beq $v0, $zero, 1f
     nop
    lui $v0, %hi(clip_edges)
    lhu $v0, %lo(clip_edges)($v0)
    sh $v0, 0x14($fp)
    lw $v0, 0x88($fp)
    lhu $v1, 0x14($fp)
    lhu $v0, 0x10($v0)
    subu $v1, $v1, $v0
    lhu $v0, 0x10($fp)
    addu $v0, $v0, $v1
    sh $v0, 0x10($fp)
1:
    lw $v0, 0x88($fp)
    lhu $v1, 0x12($v0)
    sh $v1, 0x16($fp)
    lw $v0, 0x88($fp)
    lhu $v1, 0x2($v0)
    sh $v1, 0x12($fp)
    lh $v0, 0x16($fp)
    lui $v1, %hi(clip_top)
    lh $v1, %lo(clip_top)($v1)
    slt $v0, $v0, $v1
    beq $v0, $zero, 2f
     nop
    lui $v0, %hi(clip_top)
    lhu $v0, %lo(clip_top)($v0)
    sh $v0, 0x16($fp)
    lw $v0, 0x88($fp)
    lhu $v1, 0x16($fp)
    lhu $v0, 0x12($v0)
    subu $v1, $v1, $v0
    lhu $v0, 0x12($fp)
    addu $v0, $v0, $v1
    sh $v0, 0x12($fp)
2:
    lw $v0, 0x88($fp)
    lw $v1, 0x88($fp)
    lhu $v0, 0x10($v0)
    lhu $v1, 0x14($v1)
    addu $v0, $v0, $v1
    sh $v0, 0x18($fp)
    lh $v0, 0x18($fp)
    lui $v1, %hi(clip_right)
    lh $v1, %lo(clip_right)($v1)
    slt $v0, $v1, $v0
    beq $v0, $zero, 3f
     nop
    lui $v0, %hi(clip_right)
    lhu $v0, %lo(clip_right)($v0)
    sh $v0, 0x18($fp)
3:
    lw $v0, 0x88($fp)
    lw $v1, 0x88($fp)
    lhu $v0, 0x12($v0)
    lhu $v1, 0x16($v1)
    addu $v0, $v0, $v1
    sh $v0, 0x1A($fp)
    lh $v0, 0x1A($fp)
    lui $v1, %hi(clip_bottom)
    lh $v1, %lo(clip_bottom)($v1)
    slt $v0, $v1, $v0
    beq $v0, $zero, 4f
     nop
    lui $v0, %hi(clip_bottom)
    lhu $v0, %lo(clip_bottom)($v0)
    sh $v0, 0x1A($fp)
4:
    lw $v0, 0x88($fp)
    lhu $v1, 0x4($v0)
    addiu $v0, $v1, -0x1
    sh $v0, 0x54($fp)
    lw $v0, 0x88($fp)
    lhu $v1, 0x4($v0)
    li $v0, 0x10
    bne $v1, $v0, 5f
     nop
    li $v0, 0x4
    j 6f
     sh $v0, 0x56($fp)
5:
    li $v0, 0x5
    sh $v0, 0x56($fp)
6:
    lhu $v0, 0x10($fp)
    lhu $v1, 0x54($fp)
    and $v0, $v0, $v1
    lhu $v1, 0x14($fp)
    subu $v1, $v1, $v0
    sh $v1, 0x1C($fp)
    lhu $v0, 0x12($fp)
    lhu $v1, 0x54($fp)
    and $v0, $v0, $v1
    lhu $v1, 0x16($fp)
    subu $v1, $v1, $v0
    sh $v1, 0x1E($fp)
    lh $v0, 0x18($fp)
    lh $v1, 0x14($fp)
    subu $v0, $v0, $v1
    addiu $v1, $v0, -0x1
    lhu $v0, 0x54($fp)
    addu $v1, $v1, $v0
    lhu $v0, 0x56($fp)
    srav $v1, $v1, $v0
    sh $v1, 0x20($fp)
    lh $v0, 0x1A($fp)
    lh $v1, 0x16($fp)
    subu $v0, $v0, $v1
    addiu $v1, $v0, -0x1
    lhu $v0, 0x54($fp)
    addu $v1, $v1, $v0
    lhu $v0, 0x56($fp)
    srav $v1, $v1, $v0
    sh $v1, 0x22($fp)
    lh $v0, 0x10($fp)
    lhu $v1, 0x54($fp)
    and $v0, $v0, $v1
    beq $v0, $zero, 7f
     nop
    lhu $v0, 0x20($fp)
    addiu $v1, $v0, 0x1
    addu $v0, $v1, $zero
    sh $v0, 0x20($fp)
7:
    lh $v0, 0x12($fp)
    lhu $v1, 0x54($fp)
    and $v0, $v0, $v1
    beq $v0, $zero, 8f
     nop
    lhu $v0, 0x22($fp)
    addiu $v1, $v0, 0x1
    addu $v0, $v1, $zero
    sh $v0, 0x22($fp)
8:
    lhu $v0, 0x1E($fp)
    sh $v0, 0x2A($fp)
    lh $v0, 0x12($fp)
    lhu $v1, 0x56($fp)
    srav $v0, $v0, $v1
    lw $v1, 0x88($fp)
    lhu $a0, 0xE($v1)
    div $zero, $v0, $a0
    bne $a0, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $a0, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 10f
     nop
    break 6
10:
    mfhi $v0
    sh $v0, 0x40($fp)
    lh $v0, 0x40($fp)
    bgez $v0, 11f
     nop
    lw $v0, 0x88($fp)
    lhu $v1, 0x40($fp)
    lhu $v0, 0xE($v0)
    addu $v1, $v1, $v0
    sh $v1, 0x40($fp)
11:
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xDE00                      # 0xDE000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    lui $v1, %hi(sprite_setup_list)
    addiu $v1, $v1, %lo(sprite_setup_list)
    sw $v1, 0x4($v0)
    sh $zero, 0x26($fp)
12:
    lh $v0, 0x26($fp)
    lh $v1, 0x22($fp)
    slt $v0, $v0, $v1
    bne $v0, $zero, 13f
     nop
    j 39f
     nop
13:
    lhu $v0, 0x1C($fp)
    sh $v0, 0x28($fp)
    lh $v0, 0x10($fp)
    lhu $v1, 0x56($fp)
    srav $v0, $v0, $v1
    lw $v1, 0x88($fp)
    lhu $a0, 0xC($v1)
    div $zero, $v0, $a0
    bne $a0, $zero, 14f
     nop
    break 7
14:
    li $at, -0x1
    bne $a0, $at, 15f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 15f
     nop
    break 6
15:
    mfhi $v0
    sh $v0, 0x3E($fp)
    lh $v0, 0x3E($fp)
    bgez $v0, 16f
     nop
    lw $v0, 0x88($fp)
    lhu $v1, 0x3E($fp)
    lhu $v0, 0xC($v0)
    addu $v1, $v1, $v0
    sh $v1, 0x3E($fp)
16:
    nop
    sh $zero, 0x24($fp)
17:
    lh $v0, 0x24($fp)
    lh $v1, 0x20($fp)
    slt $v0, $v0, $v1
    bne $v0, $zero, 18f
     nop
    j 36f
     nop
18:
    lh $v0, 0x40($fp)
    lw $v1, 0x88($fp)
    lhu $a0, 0x8($v1)
    mult $v0, $a0
    mflo $v0
    lhu $v1, 0x3E($fp)
    addu $v1, $v1, $v0
    sh $v1, 0x38($fp)
    lh $v0, 0x38($fp)
    addu $v1, $v0, $zero
    sll $v0, $v1, 1
    lw $v1, 0x48($fp)
    addu $v0, $v0, $v1
    lhu $v1, 0x0($v0)
    sh $v1, 0x3A($fp)
    lh $v0, 0x3A($fp)
    addu $v1, $v0, $zero
    sll $v0, $v1, 2
    lw $v1, 0x68($fp)
    addu $v0, $v0, $v1
    lbu $v1, 0x2($v0)
    sw $v1, 0x44($fp)
    lh $v0, 0x3A($fp)
    addu $v1, $v0, $zero
    sll $v0, $v1, 2
    lw $v1, 0x68($fp)
    addu $v0, $v0, $v1
    lhu $v1, 0x0($v0)
    sh $v1, 0x38($fp)
    lh $v0, 0x3A($fp)
    beq $v0, $zero, 33f
     nop
    lw $v1, 0x5C($fp)
    addiu $v0, $v1, 0x1
    addu $v1, $v0, $zero
    sw $v1, 0x5C($fp)
    lh $v0, 0x3A($fp)
    addu $v1, $v0, $zero
    sll $v0, $v1, 2
    lw $v1, 0x68($fp)
    addu $v0, $v0, $v1
    lbu $v1, 0x3($v0)
    addu $v0, $v1, $zero
    sll $v1, $v0, 2
    lui $a0, %hi(sprite_ways)
    addiu $a0, $a0, %lo(sprite_ways)
    addu $v0, $v1, $a0
    lhu $v1, 0x0($v0)
    sh $v1, 0x50($fp)
    lh $v0, 0x3A($fp)
    addu $v1, $v0, $zero
    sll $v0, $v1, 2
    lw $v1, 0x68($fp)
    addu $v0, $v0, $v1
    lbu $v1, 0x3($v0)
    addu $v0, $v1, $zero
    sll $v1, $v0, 1
    addu $v0, $v1, $zero
    sll $v1, $v0, 1
    lui $a0, %hi(sprite_ways+0x2)
    addiu $a0, $a0, %lo(sprite_ways+0x2)
    addu $v0, $v1, $a0
    lhu $v1, 0x0($v0)
    sh $v1, 0x52($fp)
    lhu $v0, 0x28($fp)
    sh $v0, 0x2C($fp)
    lhu $v0, 0x2A($fp)
    sh $v0, 0x2E($fp)
    lw $v0, 0x88($fp)
    lhu $v1, 0x28($fp)
    lhu $v0, 0x4($v0)
    addu $v1, $v1, $v0
    sh $v1, 0x30($fp)
    lw $v0, 0x88($fp)
    lhu $v1, 0x2A($fp)
    lhu $v0, 0x6($v0)
    addu $v1, $v1, $v0
    sh $v1, 0x32($fp)
    sh $zero, 0x34($fp)
    sh $zero, 0x36($fp)
    lh $v0, 0x50($fp)
    li $v1, -0x1
    bne $v0, $v1, 19f
     nop
    lw $v0, 0x88($fp)
    lhu $v1, 0x4($v0)
    addiu $v0, $v1, -0x1
    sh $v0, 0x34($fp)
19:
    lh $v0, 0x52($fp)
    li $v1, -0x1
    bne $v0, $v1, 20f
     nop
    lw $v0, 0x88($fp)
    lhu $v1, 0x6($v0)
    addiu $v0, $v1, -0x1
    sh $v0, 0x36($fp)
20:
    lh $v0, 0x2C($fp)
    lh $v1, 0x18($fp)
    slt $v0, $v0, $v1
    beq $v0, $zero, 33f
     nop
    lh $v0, 0x2E($fp)
    lh $v1, 0x1A($fp)
    slt $v0, $v0, $v1
    beq $v0, $zero, 33f
     nop
    lh $v0, 0x30($fp)
    lh $v1, 0x14($fp)
    slt $v0, $v0, $v1
    bne $v0, $zero, 33f
     nop
    lh $v0, 0x32($fp)
    lh $v1, 0x16($fp)
    slt $v0, $v0, $v1
    bne $v0, $zero, 33f
     nop
    lh $v0, 0x2C($fp)
    lh $v1, 0x14($fp)
    slt $v0, $v0, $v1
    beq $v0, $zero, 22f
     nop
    lhu $v0, 0x14($fp)
    lhu $v1, 0x2C($fp)
    subu $v0, $v0, $v1
    sh $v0, 0x34($fp)
    lh $v0, 0x50($fp)
    li $v1, -0x1
    bne $v0, $v1, 21f
     nop
    lw $v0, 0x88($fp)
    lhu $v1, 0x4($v0)
    addiu $v0, $v1, -0x1
    addu $v1, $v0, $zero
    lhu $v0, 0x34($fp)
    subu $v1, $v1, $v0
    sh $v1, 0x34($fp)
21:
    lhu $v0, 0x14($fp)
    sh $v0, 0x2C($fp)
22:
    lh $v0, 0x2E($fp)
    lh $v1, 0x16($fp)
    slt $v0, $v0, $v1
    beq $v0, $zero, 24f
     nop
    lhu $v0, 0x16($fp)
    lhu $v1, 0x2E($fp)
    subu $v0, $v0, $v1
    sh $v0, 0x36($fp)
    lh $v0, 0x52($fp)
    li $v1, -0x1
    bne $v0, $v1, 23f
     nop
    lw $v0, 0x88($fp)
    lhu $v1, 0x6($v0)
    addiu $v0, $v1, -0x1
    addu $v1, $v0, $zero
    lhu $v0, 0x36($fp)
    subu $v1, $v1, $v0
    sh $v1, 0x36($fp)
23:
    lhu $v0, 0x16($fp)
    sh $v0, 0x2E($fp)
24:
    lh $v0, 0x30($fp)
    lh $v1, 0x18($fp)
    slt $v0, $v0, $v1
    bne $v0, $zero, 25f
     nop
    lhu $v0, 0x18($fp)
    addiu $v1, $v0, -0x1
    sh $v1, 0x30($fp)
25:
    lh $v0, 0x32($fp)
    lh $v1, 0x1A($fp)
    slt $v0, $v0, $v1
    bne $v0, $zero, 26f
     nop
    lhu $v0, 0x1A($fp)
    addiu $v1, $v0, -0x1
    sh $v1, 0x32($fp)
26:
    lw $v0, 0x88($fp)
    lh $v1, 0x18($v0)
    bne $v1, $zero, 30f
     nop
    lw $v0, 0x44($fp)
    addu $v1, $v0, $zero
    sll $v0, $v1, 5
    lw $v1, 0x6C($fp)
    addu $v0, $v0, $v1
    lw $v1, 0x70($fp)
    beq $v0, $v1, 27f
     nop
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    lw $v1, 0x44($fp)
    addu $a0, $v1, $zero
    sll $v1, $a0, 5
    lw $a0, 0x6C($fp)
    addu $v1, $a0, $v1
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xE800                      # 0xE8000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    sw $zero, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xF500                      # 0xF5000100
    ori $v1, $v1, 0x100
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    lui $v1, 0x700                       # 0x07000000
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    sw $zero, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xF000                      # 0xF0000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    lui $v1, 0x703                       # 0x0703C000
    ori $v1, $v1, 0xC000
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xE700                      # 0xE7000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    sw $zero, 0x4($v0)
    lw $v0, 0x44($fp)
    addu $v1, $v0, $zero
    sll $v0, $v1, 5
    lw $v1, 0x6C($fp)
    addu $v0, $v1, $v0
    sw $v0, 0x70($fp)
27:
    lh $v0, 0x38($fp)
    addiu $v1, $v0, -0x1
    lh $v0, 0x3C($fp)
    beq $v1, $v0, 29f
     nop
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lw $v1, 0x88($fp)
    lhu $a0, 0x4($v1)
    srl $v1, $a0, 1
    andi $a0, $v1, 0xFFFF
    addiu $v1, $a0, -0x1
    andi $a0, $v1, 0xFFF
    lui $v1, 0xFD48                      # 0xFD480000
    or $a0, $a0, $v1
    sw $a0, 0x0($v0)
    lw $v0, 0x74($fp)
    lh $a0, 0x38($fp)
    addiu $v1, $a0, -0x1
    lw $a0, 0x88($fp)
    lhu $a1, 0x4($a0)
    mult $v1, $a1
    mflo $v1
    lw $a0, 0x88($fp)
    lhu $a1, 0x6($a0)
    mult $v1, $a1
    mflo $a0
    addu $v1, $a0, $zero
    bgez $v1, 28f
     nop
    addiu $v1, $v1, 0x3
28:
    sra $v1, $v1, 2
    addu $a0, $v1, $zero
    sll $v1, $a0, 1
    lw $a0, 0x4C($fp)
    addu $v1, $a0, $v1
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lw $v1, 0x88($fp)
    lhu $a0, 0x4($v1)
    srl $v1, $a0, 1
    andi $a0, $v1, 0xFFFF
    addiu $v1, $a0, 0x7
    sra $a0, $v1, 3
    andi $v1, $a0, 0x1FF
    sll $a0, $v1, 9
    lui $v1, 0xF548                      # 0xF5480000
    or $a0, $a0, $v1
    sw $a0, 0x0($v0)
    lw $v0, 0x74($fp)
    lui $v1, 0x708                       # 0x07080200
    ori $v1, $v1, 0x200
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    sw $zero, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xF400                      # 0xF4000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    lw $v1, 0x88($fp)
    lhu $a0, 0x4($v1)
    addiu $v1, $a0, -0x1
    sll $a0, $v1, 1
    andi $a1, $a0, 0xFFF
    sll $v1, $a1, 12
    lw $a0, 0x88($fp)
    lhu $a1, 0x6($a0)
    addiu $a0, $a1, -0x1
    sll $a1, $a0, 2
    andi $a0, $a1, 0xFFF
    lui $a1, 0x700                       # 0x07000000
    or $a0, $a0, $a1
    or $v1, $v1, $a0
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xE700                      # 0xE7000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    sw $zero, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lw $v1, 0x88($fp)
    lhu $a0, 0x4($v1)
    srl $v1, $a0, 1
    andi $a0, $v1, 0xFFFF
    addiu $v1, $a0, 0x7
    sra $a0, $v1, 3
    andi $v1, $a0, 0x1FF
    sll $a0, $v1, 9
    lui $v1, 0xF540                      # 0xF5400000
    or $a0, $a0, $v1
    sw $a0, 0x0($v0)
    lw $v0, 0x74($fp)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    lw $v1, 0x88($fp)
    lhu $a0, 0x4($v1)
    addiu $v1, $a0, -0x1
    sll $a0, $v1, 2
    andi $a1, $a0, 0xFFF
    sll $v1, $a1, 12
    lw $a0, 0x88($fp)
    lhu $a1, 0x6($a0)
    addiu $a0, $a1, -0x1
    sll $a1, $a0, 2
    andi $a0, $a1, 0xFFF
    or $v1, $v1, $a0
    sw $v1, 0x4($v0)
    lhu $v0, 0x38($fp)
    addiu $v1, $v0, -0x1
    sh $v1, 0x3C($fp)
29:
    j 32f
     nop
30:
    lw $v0, 0x44($fp)
    addu $v1, $v0, $zero
    sll $v0, $v1, 5
    lw $v1, 0x6C($fp)
    addu $v0, $v0, $v1
    lw $v1, 0x70($fp)
    beq $v0, $v1, 31f
     nop
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    lw $v1, 0x44($fp)
    addu $a0, $v1, $zero
    sll $v1, $a0, 5
    lw $a0, 0x6C($fp)
    addu $v1, $a0, $v1
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xE800                      # 0xE8000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    sw $zero, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xF500                      # 0xF5000100
    ori $v1, $v1, 0x100
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    lui $v1, 0x700                       # 0x07000000
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    sw $zero, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xF000                      # 0xF0000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    lui $v1, 0x73F                       # 0x073FC000
    ori $v1, $v1, 0xC000
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xE700                      # 0xE7000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    sw $zero, 0x4($v0)
    lw $v0, 0x44($fp)
    addu $v1, $v0, $zero
    sll $v0, $v1, 5
    lw $v1, 0x6C($fp)
    addu $v0, $v1, $v0
    sw $v0, 0x70($fp)
31:
    lh $v0, 0x38($fp)
    addiu $v1, $v0, -0x1
    lh $v0, 0x3C($fp)
    beq $v1, $v0, 32f
     nop
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lw $v1, 0x88($fp)
    lhu $a0, 0x4($v1)
    addiu $v1, $a0, -0x1
    andi $a0, $v1, 0xFFF
    lui $v1, 0xFD48                      # 0xFD480000
    or $a0, $a0, $v1
    sw $a0, 0x0($v0)
    lw $v0, 0x74($fp)
    lh $a0, 0x38($fp)
    addiu $v1, $a0, -0x1
    lw $a0, 0x88($fp)
    lhu $a1, 0x4($a0)
    mult $v1, $a1
    mflo $v1
    lw $a0, 0x88($fp)
    lhu $a1, 0x6($a0)
    mult $v1, $a1
    mflo $v1
    sra $a0, $v1, 31
    srl $a1, $a0, 31
    addu $a0, $v1, $a1
    sra $v1, $a0, 1
    addu $a0, $v1, $zero
    sll $v1, $a0, 1
    lw $a0, 0x4C($fp)
    addu $v1, $a0, $v1
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lw $v1, 0x88($fp)
    lhu $a0, 0x4($v1)
    addiu $v1, $a0, 0x7
    sra $a0, $v1, 3
    andi $v1, $a0, 0x1FF
    sll $a0, $v1, 9
    lui $v1, 0xF548                      # 0xF5480000
    or $a0, $a0, $v1
    sw $a0, 0x0($v0)
    lw $v0, 0x74($fp)
    lui $v1, 0x708                       # 0x07080200
    ori $v1, $v1, 0x200
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    sw $zero, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xF400                      # 0xF4000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    lw $v1, 0x88($fp)
    lhu $a0, 0x4($v1)
    addiu $v1, $a0, -0x1
    sll $a0, $v1, 2
    andi $a1, $a0, 0xFFF
    sll $v1, $a1, 12
    lw $a0, 0x88($fp)
    lhu $a1, 0x6($a0)
    addiu $a0, $a1, -0x1
    sll $a1, $a0, 2
    andi $a0, $a1, 0xFFF
    lui $a1, 0x700                       # 0x07000000
    or $a0, $a0, $a1
    or $v1, $v1, $a0
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xE700                      # 0xE7000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    sw $zero, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lw $v1, 0x88($fp)
    lhu $a0, 0x4($v1)
    addiu $v1, $a0, 0x7
    sra $a0, $v1, 3
    andi $v1, $a0, 0x1FF
    sll $a0, $v1, 9
    lui $v1, 0xF548                      # 0xF5480000
    or $a0, $a0, $v1
    sw $a0, 0x0($v0)
    lw $v0, 0x74($fp)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    lw $v1, 0x88($fp)
    lhu $a0, 0x4($v1)
    addiu $v1, $a0, -0x1
    sll $a0, $v1, 2
    andi $a1, $a0, 0xFFF
    sll $v1, $a1, 12
    lw $a0, 0x88($fp)
    lhu $a1, 0x6($a0)
    addiu $a0, $a1, -0x1
    sll $a1, $a0, 2
    andi $a0, $a1, 0xFFF
    or $v1, $v1, $a0
    sw $v1, 0x4($v0)
    lhu $v0, 0x38($fp)
    addiu $v1, $v0, -0x1
    sh $v1, 0x3C($fp)
32:
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x74($fp)
    lw $v0, 0x74($fp)
    lh $v1, 0x30($fp)
    sll $a0, $v1, 2
    andi $a1, $a0, 0xFFF
    sll $v1, $a1, 12
    lh $a0, 0x32($fp)
    sll $a1, $a0, 2
    andi $a0, $a1, 0xFFF
    lui $a1, 0xE400                      # 0xE4000000
    or $a0, $a0, $a1
    or $v1, $v1, $a0
    sw $v1, 0x0($v0)
    lw $v0, 0x74($fp)
    lh $v1, 0x2C($fp)
    sll $a0, $v1, 2
    andi $a1, $a0, 0xFFF
    sll $v1, $a1, 12
    lh $a0, 0x2E($fp)
    sll $a1, $a0, 2
    andi $a0, $a1, 0xFFF
    or $v1, $v1, $a0
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x78($fp)
    lw $v0, 0x78($fp)
    lui $v1, 0xE100                      # 0xE1000000
    sw $v1, 0x0($v0)
    lw $v0, 0x78($fp)
    lh $v1, 0x34($fp)
    sll $a0, $v1, 5
    andi $a1, $a0, 0xFFFF
    sll $v1, $a1, 16
    lh $a0, 0x36($fp)
    sll $a1, $a0, 5
    andi $a0, $a1, 0xFFFF
    or $v1, $v1, $a0
    sw $v1, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x78($fp)
    lw $v0, 0x78($fp)
    lui $v1, 0xF100                      # 0xF1000000
    sw $v1, 0x0($v0)
    lw $v0, 0x78($fp)
    lh $v1, 0x50($fp)
    sll $a0, $v1, 10
    andi $a1, $a0, 0xFFFF
    sll $v1, $a1, 16
    lh $a0, 0x52($fp)
    sll $a1, $a0, 10
    andi $a0, $a1, 0xFFFF
    or $v1, $v1, $a0
    sw $v1, 0x4($v0)
33:
    lw $v0, 0x88($fp)
    lhu $v1, 0x28($fp)
    lhu $v0, 0x4($v0)
    addu $v1, $v1, $v0
    sh $v1, 0x28($fp)
    lh $v1, 0x3E($fp)
    addiu $v0, $v1, 0x1
    lw $v1, 0x88($fp)
    lhu $a0, 0xC($v1)
    div $zero, $v0, $a0
    bne $a0, $zero, 34f
     nop
    break 7
34:
    li $at, -0x1
    bne $a0, $at, 35f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 35f
     nop
    break 6
35:
    mfhi $v0
    sh $v0, 0x3E($fp)
    lhu $v0, 0x24($fp)
    addiu $v1, $v0, 0x1
    addu $v0, $v1, $zero
    j 17b
     sh $v0, 0x24($fp)
36:
    lw $v0, 0x88($fp)
    lhu $v1, 0x2A($fp)
    lhu $v0, 0x6($v0)
    addu $v1, $v1, $v0
    sh $v1, 0x2A($fp)
    lh $v1, 0x40($fp)
    addiu $v0, $v1, 0x1
    lw $v1, 0x88($fp)
    lhu $a0, 0xE($v1)
    div $zero, $v0, $a0
    bne $a0, $zero, 37f
     nop
    break 7
37:
    li $at, -0x1
    bne $a0, $at, 38f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 38f
     nop
    break 6
38:
    mfhi $v0
    sh $v0, 0x40($fp)
    lhu $v0, 0x26($fp)
    addiu $v1, $v0, 0x1
    addu $v0, $v1, $zero
    j 12b
     sh $v0, 0x26($fp)
39:
    lw $v0, 0x60($fp)
    addiu $v1, $v0, 0x8
    sw $v1, 0x60($fp)
    sw $v0, 0x78($fp)
    lw $v0, 0x78($fp)
    lui $v1, 0xDF00                      # 0xDF000000
    sw $v1, 0x0($v0)
    lw $v0, 0x78($fp)
    sw $zero, 0x4($v0)
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $v0, 0x78($fp)
    lw $v0, 0x78($fp)
    lui $v1, 0xDE00                      # 0xDE000000
    sw $v1, 0x0($v0)
    lw $v0, 0x78($fp)
    lw $v1, 0x64($fp)
    sw $v1, 0x4($v0)
40:
    addu $sp, $fp, $zero
    lw $ra, 0x84($sp)
    lw $fp, 0x80($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 800394BC TileMapInit
# WHAT IT DOES: Sets a tile map up from its file.
# HOW: The window is the whole screen and the map wraps at its own size; its parts are found from the
#      distances at the file's start.
# Entry: the map, the file. Exit: nothing.
.section .text.TileMapInit, "ax", @progbits
.globl TileMapInit
TileMapInit:
    addiu $sp, $sp, -0x18
    sw $fp, 0x10($sp)
    addu $fp, $sp, $zero
    sw $a0, 0x18($fp)
    sw $a1, 0x1C($fp)
    lw $v0, 0x1C($fp)
    sw $v0, 0x0($fp)
    lw $v0, 0x18($fp)
    sh $zero, 0x0($v0)
    lw $v0, 0x18($fp)
    sh $zero, 0x2($v0)
    lw $v0, 0x18($fp)
    lw $v1, 0x1C($fp)
    lhu $a0, 0x0($v1)
    sh $a0, 0x8($v0)
    lw $v0, 0x18($fp)
    lw $v1, 0x1C($fp)
    lhu $a0, 0x2($v1)
    sh $a0, 0xA($v0)
    lw $v0, 0x18($fp)
    lw $v1, 0x18($fp)
    lhu $a0, 0x8($v1)
    sh $a0, 0xC($v0)
    lw $v0, 0x18($fp)
    lw $v1, 0x18($fp)
    lhu $a0, 0xA($v1)
    sh $a0, 0xE($v0)
    lw $v0, 0x18($fp)
    lw $v1, 0x1C($fp)
    lbu $a0, 0x4($v1)
    sh $a0, 0x4($v0)
    lw $v0, 0x18($fp)
    lw $v1, 0x1C($fp)
    lbu $a0, 0x5($v1)
    sh $a0, 0x6($v0)
    lw $v0, 0x18($fp)
    lw $v1, 0x1C($fp)
    lhu $a0, 0x6($v1)
    sh $a0, 0x18($v0)
    lw $v0, 0x18($fp)
    sh $zero, 0x10($v0)
    lw $v0, 0x18($fp)
    sh $zero, 0x12($v0)
    lw $v0, 0x18($fp)
    li $v1, 0x140
    sh $v1, 0x14($v0)
    lw $v0, 0x18($fp)
    li $v1, 0xF0
    sh $v1, 0x16($v0)
    lw $v0, 0x18($fp)
    lw $v1, 0x1C($fp)
    lhu $a0, 0xA($v1)
    lw $v1, 0x0($fp)
    addu $a0, $v1, $a0
    sw $a0, 0x20($v0)
    lw $v0, 0x18($fp)
    lw $v1, 0x1C($fp)
    lhu $a0, 0xE($v1)
    lw $v1, 0x0($fp)
    addu $a0, $v1, $a0
    sw $a0, 0x1C($v0)
    lw $v0, 0x18($fp)
    lw $v1, 0x1C($fp)
    addiu $a0, $v1, 0x10
    sw $a0, 0x24($v0)
    lw $v0, 0x18($fp)
    lw $v1, 0x1C($fp)
    lhu $a0, 0xC($v1)
    lw $v1, 0x0($fp)
    addu $a0, $v1, $a0
    sw $a0, 0x28($v0)
    addu $sp, $fp, $zero
    lw $fp, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
