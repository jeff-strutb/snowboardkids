# Filled rectangles, and the frames of the windows: a sheet's corners and
# middle pieces of 16 dots, with a cursor in the last place if one is wanted.

.set noreorder
.set noat
.set nomacro

# @routine 8006D250 RectFill
# WHAT IT DOES: Fills a rectangle of the view being drawn with a colour.
# HOW: In a flat view RectFillFlat does it. In a view with depth the
#   rectangle is cut to the view's edges and drawn with the colour as the
#   environment's, for which the drawing unit is set up if it was set up for
#   something else.
# Entry: the rectangle, its place from the view's middle. Exit: draw_list_end
#   moves on, drawn_last is 0.
.section .text.RectFill, "ax", @progbits
.globl RectFill
RectFill:
    lui $v0, %hi(view_now_kind)
    lh $v0, %lo(view_now_kind)($v0)
    addiu $sp, $sp, -0x38
    addu $t3, $a0, $zero
    bne $v0, $zero, 1f
     sw $ra, 0x30($sp)
    jal RectFillFlat
     nop
    j 7f
     nop
1:
    lhu $a0, 0x0($t3)
    lui $a3, %hi(clip_middle_x)
    lhu $a3, %lo(clip_middle_x)($a3)
    lhu $v1, 0x2($t3)
    lui $a2, %hi(clip_middle_y)
    lhu $a2, %lo(clip_middle_y)($a2)
    lhu $a1, 0x4($t3)
    addu $v0, $a0, $a3
    addu $t5, $v0, $zero
    addu $t0, $v1, $a2
    addu $t4, $t0, $zero
    addu $a0, $a0, $a1
    lhu $a1, 0x6($t3)
    addu $a3, $a3, $a0
    addu $t1, $a3, $zero
    sll $v0, $v0, 16
    addu $v1, $v1, $a1
    addu $a2, $a2, $v1
    lui $v1, %hi(clip_edges)
    lh $v1, %lo(clip_edges)($v1)
    sra $v0, $v0, 16
    addu $a1, $a2, $zero
    slt $v0, $v0, $v1
    beq $v0, $zero, 2f
     addu $a0, $v1, $zero
    addu $t5, $a0, $zero
2:
    lui $v1, %hi(clip_top)
    lh $v1, %lo(clip_top)($v1)
    sll $v0, $t0, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    beq $v0, $zero, 3f
     addu $a0, $v1, $zero
    addu $t4, $a0, $zero
3:
    lui $v1, %hi(clip_right)
    lh $v1, %lo(clip_right)($v1)
    sll $v0, $a3, 16
    sra $v0, $v0, 16
    addu $a0, $v1, $zero
    slt $v1, $v1, $v0
    bnel $v1, $zero, 4f
     addu $t1, $a0, $zero
4:
    lui $v1, %hi(clip_bottom)
    lh $v1, %lo(clip_bottom)($v1)
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    addu $a0, $v1, $zero
    slt $v1, $v1, $v0
    bnel $v1, $zero, 5f
     addu $a1, $a0, $zero
5:
    sll $v0, $t5, 16
    sra $v0, $v0, 16
    sll $v1, $t1, 16
    sra $t7, $v1, 16
    slt $v0, $t7, $v0
    bne $v0, $zero, 7f
     sll $v0, $t4, 16
    sra $v0, $v0, 16
    sll $v1, $a1, 16
    sra $t6, $v1, 16
    slt $v0, $t6, $v0
    bne $v0, $zero, 7f
     lui $a0, 0xE700                      # 0xE7000000
    lui $t2, %hi(draw_list_end)
    lw $t2, %lo(draw_list_end)($t2)
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    addiu $v0, $t2, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x0($t2)
    beq $v1, $zero, 6f
     sw $zero, 0x4($t2)
    lui $v1, 0xE300                      # 0xE3000A01
    ori $v1, $v1, 0xA01
    lui $t0, 0xFC62                      # 0xFC62EAC5
    ori $t0, $t0, 0xEAC5
    lui $a2, 0xFFD7                      # 0xFFD7FFFF
    ori $a2, $a2, 0xFFFF
    lui $t1, 0xE200                      # 0xE200001C
    ori $t1, $t1, 0x1C
    lui $a3, 0xF0A                       # 0x0F0A0000
    addiu $v0, $t2, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $t2, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $t2, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFB00                      # 0xFB000000
    lui $at, %hi(drawn_last)
    sh $zero, %lo(drawn_last)($at)
    sw $a0, 0x8($t2)
    sw $zero, 0xC($t2)
    sw $v1, 0x10($t2)
    sw $zero, 0x14($t2)
    sw $v0, 0x18($t2)
    lbu $v1, 0x8($t3)
    lbu $a0, 0x9($t3)
    lbu $a1, 0xA($t3)
    ori $a3, $a3, 0x4000
    addiu $v0, $t2, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $t2, 0x30
    sw $t0, 0x20($t2)
    sw $a2, 0x24($t2)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $t1, 0x28($t2)
    sw $a3, 0x2C($t2)
    sll $v1, $v1, 24
    sll $a0, $a0, 16
    or $v1, $v1, $a0
    sll $a1, $a1, 8
    or $v1, $v1, $a1
    ori $v1, $v1, 0xFF
    sw $v1, 0x1C($t2)
6:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    addiu $v1, $t7, 0x1
    andi $v1, $v1, 0x3FF
    sll $v1, $v1, 14
    lui $a0, 0xF600                      # 0xF6000000
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $t6, 0x1
    andi $v0, $v0, 0x3FF
    sll $v0, $v0, 2
    or $v0, $v0, $a0
    or $v1, $v1, $v0
    sw $v1, 0x0($a1)
    andi $v1, $t5, 0x3FF
    sll $v1, $v1, 14
    andi $v0, $t4, 0x3FF
    sll $v0, $v0, 2
    or $v1, $v1, $v0
    sw $v1, 0x4($a1)
7:
    lw $ra, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8006D4B8 WindowFrameDrawColour
# WHAT IT DOES: Draws a window's frame, and a blinking cursor in its last
#   place, in a colour.
# HOW: The cursor's picture is chosen by the count of pictures drawn. The
#   window is a grid with one more row and one more column than its size, its
#   middle pieces all one picture. The colour is made darker by the
#   brightness, 256 for as it is. A slip: when there is no memory for a piece
#   the next ones of its row stand one place too far left.
# Entry: the sheet, the place of the window's inside, its size in pieces of
#   16 dots, whether it has a cursor, the brightness, the colour, how strong,
#   the view's number and the layer. Exit: the pieces are on the view's list.
.section .text.WindowFrameDrawColour, "ax", @progbits
.globl WindowFrameDrawColour
WindowFrameDrawColour:
    addiu $sp, $sp, -0xA0
    sw $s2, 0x80($sp)
    lw $s2, 0xB0($sp)
    lbu $t0, 0xBF($sp)
    sw $s6, 0x90($sp)
    lbu $s6, 0xBB($sp)
    lbu $v0, 0xB7($sp)
    sb $t0, 0x37($sp)
    lbu $t0, 0xC3($sp)
    sb $t0, 0x3F($sp)
    lbu $t0, 0xC7($sp)
    sb $t0, 0x47($sp)
    lbu $t0, 0xCB($sp)
    sb $t0, 0x4F($sp)
    lbu $t0, 0xCF($sp)
    sb $t0, 0x57($sp)
    lbu $t0, 0xD3($sp)
    sw $s0, 0x78($sp)
    addu $s0, $a1, $zero
    sw $s3, 0x84($sp)
    addu $s3, $a2, $zero
    sw $s1, 0x7C($sp)
    addu $s1, $a3, $zero
    sw $s4, 0x88($sp)
    addiu $s4, $s0, -0x8
    sw $s5, 0x8C($sp)
    addiu $s5, $s3, -0x8
    sw $ra, 0x9C($sp)
    sw $fp, 0x98($sp)
    sw $s7, 0x94($sp)
    sw $a0, 0x14($sp)
    sh $s0, 0x1E($sp)
    sh $s1, 0x26($sp)
    sh $s2, 0x2E($sp)
    beq $v0, $zero, 3f
     sb $t0, 0x5F($sp)
    jal NodeAllocAny
     li $a0, 0xC
    addu $a3, $v0, $zero
    beq $a3, $zero, 3f
     sll $v0, $s1, 16
    sra $v0, $v0, 12
    addiu $v0, $v0, -0x10
    addu $v0, $s0, $v0
    sh $v0, 0x0($a3)
    sll $v0, $s2, 16
    sra $v0, $v0, 12
    lui $v1, %hi(frame_made)
    lw $v1, %lo(frame_made)($v1)
    addiu $v0, $v0, -0x10
    addu $v0, $s3, $v0
    sh $v0, 0x2($a3)
    lw $t0, 0x14($sp)
    andi $v1, $v1, 0x8
    beq $v1, $zero, 1f
     sw $t0, 0x4($a3)
    j 2f
     li $v0, 0x5
1:
    li $v0, 0x6
2:
    sh $v0, 0x8($a3)
    lbu $t0, 0x57($sp)
    addu $a0, $t0, $zero
    lbu $t0, 0x5F($sp)
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a1, $t0, $zero
3:
    lhu $t0, 0x2E($sp)
    sll $v0, $t0, 16
    bltz $v0, 15f
     addu $s7, $zero, $zero
    lbu $t0, 0x37($sp)
    andi $fp, $s6, 0xFF
    mult $t0, $fp
    mflo $t0
    sw $t0, 0x64($sp)
    lhu $t0, 0x26($sp)
    sll $v0, $t0, 16
    sra $s3, $v0, 16
    slti $t0, $s3, 0x0
    sw $t0, 0x74($sp)
    lbu $t0, 0x3F($sp)
    mult $t0, $fp
    mflo $t0
    sw $t0, 0x6C($sp)
4:
    lw $t0, 0x74($sp)
    bne $t0, $zero, 14f
     addu $s0, $zero, $zero
    sll $v1, $s7, 16
    lhu $t0, 0x2E($sp)
    sra $v1, $v1, 16
    sltiu $s2, $v1, 0x1
    sll $v0, $t0, 16
    sra $v0, $v0, 16
    lbu $t0, 0x47($sp)
    xor $v1, $v1, $v0
    sltiu $s1, $v1, 0x1
    mult $t0, $fp
    mflo $s6
    nop
    nop
5:
    jal NodeAllocAny
     li $a0, 0x14
    addu $a3, $v0, $zero
    beq $a3, $zero, 13f
     addiu $v0, $s0, 0x1
    lw $v0, 0x64($sp)
    sb $zero, 0xE($a3)
    sb $zero, 0xF($a3)
    lbu $t0, 0x4F($sp)
    bgez $v0, 6f
     sb $t0, 0xD($a3)
    addiu $v0, $v0, 0xFF
6:
    sra $v0, $v0, 8
    sb $v0, 0xA($a3)
    lw $v0, 0x6C($sp)
    bltzl $v0, 7f
     addiu $v0, $v0, 0xFF
7:
    sra $v0, $v0, 8
    sb $v0, 0xB($a3)
    addu $v0, $s6, $zero
    bltzl $v0, 8f
     addiu $v0, $v0, 0xFF
8:
    sra $v0, $v0, 8
    sh $s4, 0x0($a3)
    sb $v0, 0xC($a3)
    lw $t0, 0x14($sp)
    addiu $s4, $s4, 0x10
    li $v0, 0xFF
    sb $v0, 0x10($a3)
    li $v0, 0x4
    sh $v0, 0x8($a3)
    sll $v0, $s0, 16
    sra $v1, $v0, 16
    sltiu $a0, $v1, 0x1
    and $v0, $s2, $a0
    sh $s5, 0x2($a3)
    beq $v0, $zero, 9f
     sw $t0, 0x4($a3)
    sh $zero, 0x8($a3)
9:
    xor $v0, $v1, $s3
    sltiu $v1, $v0, 0x1
    and $v0, $s2, $v1
    beq $v0, $zero, 10f
     li $v0, 0x1
    sh $v0, 0x8($a3)
10:
    and $v0, $s1, $a0
    beq $v0, $zero, 11f
     li $v0, 0x2
    sh $v0, 0x8($a3)
11:
    and $v0, $s1, $v1
    beq $v0, $zero, 12f
     li $v0, 0x3
    sh $v0, 0x8($a3)
12:
    lbu $a0, 0x57($sp)
    lbu $a1, 0x5F($sp)
    lui $a2, %hi(SheetSpriteDrawBlended)
    jal DrawAdd
     addiu $a2, $a2, %lo(SheetSpriteDrawBlended)
    addiu $v0, $s0, 0x1
13:
    addu $s0, $v0, $zero
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slt $v0, $s3, $v0
    beq $v0, $zero, 5b
     nop
14:
    lhu $t0, 0x1E($sp)
    addiu $v1, $s7, 0x1
    addu $s7, $v1, $zero
    addiu $s4, $t0, -0x8
    lhu $t0, 0x2E($sp)
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    sll $v0, $t0, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    beq $v0, $zero, 4b
     addiu $s5, $s5, 0x10
15:
    lw $ra, 0x9C($sp)
    lw $fp, 0x98($sp)
    lw $s7, 0x94($sp)
    lw $s6, 0x90($sp)
    lw $s5, 0x8C($sp)
    lw $s4, 0x88($sp)
    lw $s3, 0x84($sp)
    lw $s2, 0x80($sp)
    lw $s1, 0x7C($sp)
    lw $s0, 0x78($sp)
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 8006D7B0 WindowFrameDraw
# WHAT IT DOES: Draws a window's frame in green, the usual one.
# HOW: WindowFrameDrawColour with that colour.
# Entry: the sheet, the place, the size in pieces of 16 dots, whether it has
#   a cursor, the brightness, how strong, the view's number and the layer.
#   Exit: the pieces are on the view's list.
.section .text.WindowFrameDraw, "ax", @progbits
.globl WindowFrameDraw
WindowFrameDraw:
    addiu $sp, $sp, -0x40
    lbu $t0, 0x57($sp)
    lbu $t1, 0x5B($sp)
    lbu $t2, 0x5F($sp)
    lbu $t3, 0x63($sp)
    lbu $t4, 0x67($sp)
    lh $v1, 0x52($sp)
    li $v0, 0xFF
    sll $a1, $a1, 16
    sll $a2, $a2, 16
    sll $a3, $a3, 16
    sra $a1, $a1, 16
    sra $a2, $a2, 16
    sra $a3, $a3, 16
    sw $ra, 0x38($sp)
    sw $zero, 0x1C($sp)
    sw $v0, 0x20($sp)
    sw $zero, 0x24($sp)
    sw $v1, 0x10($sp)
    sw $t0, 0x14($sp)
    sw $t1, 0x18($sp)
    sw $t2, 0x28($sp)
    sw $t3, 0x2C($sp)
    jal WindowFrameDrawColour
     sw $t4, 0x30($sp)
    lw $ra, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8006D820 RectFillFlat
# WHAT IT DOES: Fills a rectangle of a flat view with a colour.
# HOW: Cuts it to the view's edges and has the drawing unit fill it, two dots
#   at a time; the unit is set up for that if it was set up for something
#   else. The right and bottom edges are not taken one further, as they are
#   in RectFill.
# Entry: the rectangle, its place from the view's middle. Exit: draw_list_end
#   moves on, drawn_last is 0.
.section .text.RectFillFlat, "ax", @progbits
.globl RectFillFlat
RectFillFlat:
    addiu $sp, $sp, -0x20
    addu $t1, $a0, $zero
    lhu $v1, 0x0($t1)
    lui $a2, %hi(clip_middle_x)
    lhu $a2, %lo(clip_middle_x)($a2)
    lhu $a0, 0x2($t1)
    lui $a3, %hi(clip_middle_y)
    lhu $a3, %lo(clip_middle_y)($a3)
    lhu $a1, 0x4($t1)
    addu $v0, $v1, $a2
    addu $t5, $v0, $zero
    addu $t0, $a0, $a3
    addu $t4, $t0, $zero
    addu $v1, $v1, $a1
    lhu $a1, 0x6($t1)
    addu $a2, $a2, $v1
    addu $t3, $a2, $zero
    lui $v1, %hi(clip_edges)
    lh $v1, %lo(clip_edges)($v1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    addu $a0, $a0, $a1
    addu $a3, $a3, $a0
    addu $t2, $a3, $zero
    slt $v0, $v0, $v1
    beq $v0, $zero, 1f
     addu $a0, $v1, $zero
    addu $t5, $a0, $zero
1:
    lui $v1, %hi(clip_top)
    lh $v1, %lo(clip_top)($v1)
    sll $v0, $t0, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    beq $v0, $zero, 2f
     addu $a0, $v1, $zero
    addu $t4, $a0, $zero
2:
    lui $v1, %hi(clip_right)
    lh $v1, %lo(clip_right)($v1)
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    addu $a0, $v1, $zero
    slt $v1, $v1, $v0
    bnel $v1, $zero, 3f
     addu $t3, $a0, $zero
3:
    lui $v1, %hi(clip_bottom)
    lh $v1, %lo(clip_bottom)($v1)
    sll $v0, $a3, 16
    sra $v0, $v0, 16
    addu $a0, $v1, $zero
    slt $v1, $v1, $v0
    bnel $v1, $zero, 4f
     addu $t2, $a0, $zero
4:
    sll $v1, $t5, 16
    sra $v1, $v1, 16
    sll $v0, $t3, 16
    sra $v0, $v0, 16
    slt $v1, $v1, $v0
    beq $v1, $zero, 6f
     sll $v1, $t4, 16
    sra $v1, $v1, 16
    sll $v0, $t2, 16
    sra $v0, $v0, 16
    slt $v1, $v1, $v0
    beq $v1, $zero, 6f
     nop
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v0, %hi(drawn_last)
    lh $v0, %lo(drawn_last)($v0)
    addiu $v1, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE700                      # 0xE7000000
    sw $v1, 0x0($a1)
    beq $v0, $zero, 5f
     sw $zero, 0x4($a1)
    lui $v1, 0xE300                      # 0xE3000A01
    ori $v1, $v1, 0xA01
    lui $a0, 0xE200                      # 0xE200001C
    ori $a0, $a0, 0x1C
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0x30                        # 0x00300000
    sw $v0, 0xC($a1)
    addiu $v0, $a1, 0x18
    lui $at, %hi(drawn_last)
    sh $zero, %lo(drawn_last)($at)
    sw $v1, 0x8($a1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x10($a1)
    sw $zero, 0x14($a1)
5:
    lui $t0, %hi(draw_list_end)
    lw $t0, %lo(draw_list_end)($t0)
    andi $a0, $t3, 0x3FF
    sll $a0, $a0, 14
    addiu $v0, $t0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF700                      # 0xF7000000
    sw $v0, 0x0($t0)
    lbu $a1, 0x8($t1)
    lbu $a2, 0x9($t1)
    lbu $a3, 0xA($t1)
    lui $v1, 0xF600                      # 0xF6000000
    addiu $v0, $t0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    andi $v0, $t2, 0x3FF
    sll $v0, $v0, 2
    or $v0, $v0, $v1
    or $a0, $a0, $v0
    andi $v1, $t5, 0x3FF
    sll $v1, $v1, 14
    andi $v0, $t4, 0x3FF
    sll $v0, $v0, 2
    or $v1, $v1, $v0
    sw $a0, 0x8($t0)
    sw $v1, 0xC($t0)
    sll $a1, $a1, 8
    andi $a1, $a1, 0xF800
    sll $a2, $a2, 3
    andi $a2, $a2, 0x7C0
    or $a1, $a1, $a2
    srl $a3, $a3, 2
    andi $a3, $a3, 0x3E
    or $a1, $a1, $a3
    ori $v0, $a1, 0x1
    sll $v0, $v0, 16
    ori $v0, $v0, 0x1
    or $v0, $v0, $a1
    sw $v0, 0x4($t0)
6:
    jr $ra
     addiu $sp, $sp, 0x20
