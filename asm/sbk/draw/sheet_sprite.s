# Sprites out of a sheet, drawn as rectangles. Places are dots from the middle
# of the view; each routine cuts the sprite to the part of the view it may draw
# on. They differ in how they size it, light it and cut it. The rectangle's
# edges are in quarters of a dot, its place in the texture in 32nds.

.set noreorder
.set noat
.set nomacro

# @routine 8000EA80 SheetSpriteDrawPartOld
# WHAT IT DOES: Draws a part of a sprite at any size. Nothing is known to reach
#   it.
# HOW: The part is a place and a size in the sprite; 0x20 is its own size. What
#   is cut off on the left or above moves the place in the texture on. The sheet
#   is taken to lie in the machine's own addresses, so 0x80000000 is added.
# Entry: the place on the screen, the sheet, the sprite, the two scales, the
#   part. Exit: nothing.
.section .text.SheetSpriteDrawPartOld, "ax", @progbits
.globl SheetSpriteDrawPartOld
SheetSpriteDrawPartOld:
    addiu $sp, $sp, -0x98
    sw $a0, 0x98($sp)
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    sw $s1, 0xC($sp)
    sw $s0, 0x8($sp)
    sw $a1, 0x9C($sp)
    sw $a3, 0xA4($sp)
    lw $t6, 0x4($a2)
    sll $t8, $a1, 16
    sra $a1, $t8, 16
    sll $t7, $t6, 3
    addu $t8, $t7, $a2
    addiu $t9, $t8, 0x8
    sw $t9, 0x8C($sp)
    lbu $t9, 0xBB($sp)
    lhu $t8, 0xAA($sp)
    lui $v0, %hi(view_middle_x)
    multu $t9, $t8
    lh $v0, %lo(view_middle_x)($v0)
    lui $v1, %hi(view_middle_y)
    lh $v1, %lo(view_middle_y)($v1)
    addu $s0, $a0, $v0
    sll $t6, $s0, 2
    move $s0, $t6
    addu $s1, $a1, $v1
    sll $t7, $s1, 2
    move $s1, $t7
    sw $t8, 0x20($sp)
    lhu $t8, 0xAE($sp)
    mflo $t6
    sll $t7, $t6, 2
    lbu $t6, 0xBF($sp)
    sra $t9, $t7, 5
    multu $t6, $t8
    addu $t4, $t9, $s0
    sw $t8, 0x1C($sp)
    lbu $t8, 0xB3($sp)
    lui $t0, %hi(view_height)
    lh $t0, %lo(view_height)($t0)
    lui $t1, %hi(view_width)
    lh $t1, %lo(view_width)($t1)
    sw $t4, 0x80($sp)
    sw $a2, 0xA0($sp)
    mflo $t7
    sll $t9, $t7, 2
    sra $t6, $t9, 5
    addu $t5, $t6, $s1
    lbu $t6, 0xB7($sp)
    sll $t9, $t8, 5
    sll $t8, $t6, 5
    sw $t9, 0x14($sp)
    sw $t9, 0x78($sp)
    sw $t8, 0x10($sp)
    move $t7, $t8
    sw $t8, 0x74($sp)
    sw $t5, 0x7C($sp)
    bgez $t0, 1f
     sra $t9, $t0, 1
    addiu $at, $t0, 0x1
    sra $t9, $at, 1
1:
    subu $t6, $v1, $t9
    sll $t8, $t6, 18
    sra $t7, $t8, 16
    move $t2, $t7
    move $t0, $t9
    addu $t9, $v1, $t9
    sll $t6, $t9, 2
    sh $t6, 0x68($sp)
    bgez $t1, 2f
     sra $t8, $t1, 1
    addiu $at, $t1, 0x1
    sra $t8, $at, 1
2:
    subu $t7, $v0, $t8
    move $t1, $t8
    sll $t9, $t7, 18
    addu $t8, $v0, $t8
    sll $t7, $t8, 2
    sra $t6, $t9, 16
    sh $t7, 0x6A($sp)
    lh $t9, 0x6A($sp)
    lh $v0, 0x68($sp)
    slt $at, $s0, $t9
    beq $at, $zero, 15f
     move $t3, $t6
    lh $v1, 0x6A($sp)
    slt $at, $s1, $v0
    beq $at, $zero, 15f
     slt $at, $t4, $t6
    bne $at, $zero, 15f
     slt $at, $t5, $t2
    bne $at, $zero, 15f
     slt $at, $s0, $t6
    beq $at, $zero, 5f
     subu $t6, $t6, $s0
    lw $t9, 0x20($sp)
    sll $t8, $t6, 3
    sll $t7, $t8, 5
    div $zero, $t7, $t9
    lw $t8, 0x14($sp)
    bne $t9, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $t9, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t7, $at, 4f
     nop
    break 6
4:
    move $s0, $t3
    mflo $t6
    addu $t7, $t6, $t8
    sw $t7, 0x78($sp)
5:
    slt $at, $s1, $t2
    beq $at, $zero, 8f
     subu $t9, $t2, $s1
    lw $t7, 0x1C($sp)
    sll $t6, $t9, 3
    sll $t8, $t6, 5
    div $zero, $t8, $t7
    lw $t6, 0x10($sp)
    bne $t7, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $t7, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 7f
     nop
    break 6
7:
    move $s1, $t2
    mflo $t9
    addu $t8, $t9, $t6
    sw $t8, 0x74($sp)
8:
    lw $t7, 0x80($sp)
    addiu $t9, $v1, -0x4
    slt $at, $t7, $v1
    bne $at, $zero, 9f
     addiu $t8, $v0, -0x4
    sw $t9, 0x80($sp)
9:
    lw $t6, 0x7C($sp)
    lui $v1, %hi(gfx_next)
    slt $at, $t6, $v0
    bne $at, $zero, 10f
     addiu $v1, $v1, %lo(gfx_next)
    sw $t8, 0x7C($sp)
10:
    lw $v0, 0x0($v1)
    lhu $t9, 0xA6($sp)
    lw $t4, 0xA0($sp)
    addiu $t7, $v0, 0x8
    sll $t6, $t9, 3
    sw $t7, 0x0($v1)
    addu $a0, $t4, $t6
    lbu $t8, 0xE($a0)
    lui $at, 0xFD48                      # 0xFD480000
    sra $t7, $t8, 1
    addiu $t9, $t7, -0x1
    andi $t6, $t9, 0xFFF
    or $t8, $t6, $at
    sw $t8, 0x0($v0)
    lw $t7, 0x8($a0)
    lui $t5, 0x8000                      # 0x80000000
    addu $t9, $t7, $t4
    addu $t6, $t9, $t5
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF548                      # 0xF5480000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t7, 0xE($a0)
    addiu $a0, $a0, 0x8
    addiu $t9, $t7, 0x1
    sra $t6, $t9, 1
    addiu $t8, $t6, 0x7
    sra $t7, $t8, 3
    andi $t9, $t7, 0x1FF
    sll $t6, $t9, 9
    lui $t7, 0x708                       # 0x07080200
    ori $t7, $t7, 0x200
    or $t8, $t6, $at
    sw $t8, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF400                      # 0xF4000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t7, 0x0($v0)
    lbu $t9, 0x6($a0)
    lui $at, 0x700                       # 0x07000000
    sll $t6, $t9, 1
    andi $t8, $t6, 0xFFF
    lbu $t6, 0x7($a0)
    sll $t7, $t8, 12
    or $t9, $t7, $at
    sll $t8, $t6, 2
    andi $t7, $t8, 0xFFF
    or $t6, $t9, $t7
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lbu $t6, 0x6($a0)
    nop
    addiu $t8, $t6, 0x1
    sra $t9, $t8, 1
    addiu $t7, $t9, 0x7
    sra $t6, $t7, 3
    andi $t8, $t6, 0x1FF
    sll $t9, $t8, 9
    lui $t6, 0x8                         # 0x00080200
    ori $t6, $t6, 0x200
    or $t7, $t9, $at
    sw $t7, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF200                      # 0xF2000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    lbu $t7, 0x6($a0)
    move $t3, $v0
    sll $t6, $t7, 2
    lbu $t7, 0x7($a0)
    andi $t8, $t6, 0xFFF
    sll $t9, $t8, 12
    sll $t6, $t7, 2
    andi $t8, $t6, 0xFFF
    or $t7, $t9, $t8
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lhu $t8, 0x4($a0)
    lw $t6, 0x8C($sp)
    sll $t7, $t8, 5
    addu $t9, $t7, $t6
    addu $t8, $t9, $t5
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE800                      # 0xE8000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x0($v0)
    sw $zero, 0x4($v0)
    move $a2, $v0
    lw $v0, 0x0($v1)
    lui $t8, 0xF500                      # 0xF5000100
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0x100
    lui $t7, 0x700                       # 0x07000000
    sw $t7, 0x4($v0)
    sw $t8, 0x0($v0)
    move $a3, $v0
    lw $v0, 0x0($v1)
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    sw $zero, 0x4($v0)
    move $t0, $v0
    lw $v0, 0x0($v1)
    lui $t6, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0xC000
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t6, 0x4($v0)
    move $t1, $v0
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t8, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $t6, 0x80($sp)
    move $t2, $v0
    lw $v0, 0x0($v1)
    andi $t9, $t6, 0xFFF
    lw $t6, 0x7C($sp)
    sll $t8, $t9, 12
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $at, 0xE400                      # 0xE4000000
    or $t7, $t8, $at
    andi $t9, $t6, 0xFFF
    or $t8, $t7, $t9
    andi $t6, $s0, 0xFFF
    sll $t7, $t6, 12
    andi $t9, $s1, 0xFFF
    sw $t8, 0x0($v0)
    or $t8, $t7, $t9
    sw $t8, 0x4($v0)
    move $t4, $v0
    lw $v0, 0x0($v1)
    lui $t7, 0xB400                      # 0xB4000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t7, 0x74($sp)
    lw $t8, 0x78($sp)
    andi $t9, $t7, 0xFFFF
    sll $t6, $t8, 16
    or $t8, $t6, $t9
    sw $t8, 0x4($v0)
    move $a0, $v0
    lw $v0, 0x0($v1)
    lui $t6, 0xB300                      # 0xB3000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t9, 0x20($sp)
    ori $t8, $zero, 0x8000
    div $zero, $t8, $t9
    lw $t7, 0x1C($sp)
    ori $t6, $zero, 0x8000
    move $a1, $v0
    bne $t9, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $t9, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 12f
     nop
    break 6
12:
    mflo $t8
    sll $t9, $t8, 16
    nop
    div $zero, $t6, $t7
    bne $t7, $zero, 13f
     nop
    break 7
13:
    li $at, -0x1
    bne $t7, $at, 14f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 14f
     nop
    break 6
14:
    mflo $t8
    andi $t6, $t8, 0xFFFF
    andi $t7, $t6, 0xFFFF
    or $t8, $t9, $t7
    sw $t8, 0x4($a1)
15:
    lw $s0, 0x8($sp)
    lw $s1, 0xC($sp)
    jr $ra
     addiu $sp, $sp, 0x98

# @routine 8000F030 SheetSpriteDraw
# WHAT IT DOES: Draws a sprite cut to the whole view.
# HOW: SheetSpriteDrawInWindow with half the view on each side.
# Entry: the place, the sheet, the sprite, the two scales (0x20 is its own size),
#   the flip, the palette from 1 or 0 for its own. Exit: nothing.
.section .text.SheetSpriteDraw, "ax", @progbits
.globl SheetSpriteDraw
SheetSpriteDraw:
    addiu $sp, $sp, -0x38
    lui $v0, %hi(view_width)
    lh $v0, %lo(view_width)($v0)
    sll $t8, $a1, 16
    sra $t9, $t8, 16
    lui $v1, %hi(view_height)
    lh $v1, %lo(view_height)($v1)
    sll $t6, $a0, 16
    sra $t7, $t6, 16
    sw $a0, 0x38($sp)
    sw $a1, 0x3C($sp)
    move $a1, $t9
    move $a0, $t7
    lhu $t1, 0x4A($sp)
    lhu $t2, 0x4E($sp)
    lbu $t3, 0x53($sp)
    lbu $t4, 0x57($sp)
    sw $ra, 0x34($sp)
    sw $a3, 0x44($sp)
    andi $t0, $a3, 0xFFFF
    move $a3, $t0
    sw $t1, 0x10($sp)
    sw $t2, 0x14($sp)
    sw $t3, 0x18($sp)
    sw $t4, 0x1C($sp)
    bgez $v0, 1f
     sra $t5, $v0, 1
    addiu $at, $v0, 0x1
    sra $t5, $at, 1
1:
    sll $t6, $t5, 16
    sra $t7, $t6, 16
    move $v0, $t7
    sw $v0, 0x28($sp)
    sw $t7, 0x20($sp)
    bgez $v1, 2f
     sra $t8, $v1, 1
    addiu $at, $v1, 0x1
    sra $t8, $at, 1
2:
    sll $t9, $t8, 16
    sra $v1, $t9, 16
    sw $v1, 0x24($sp)
    jal SheetSpriteDrawInWindow
     sw $v1, 0x2C($sp)
    lw $ra, 0x34($sp)
    addiu $sp, $sp, 0x38
    jr $ra
     nop

# @routine 8000F0EC SheetSpriteDrawInWindow
# WHAT IT DOES: Draws a sprite at any size, flipped or not, cut to a window.
# HOW: The window's four sides are distances from the view's middle, and never
#   beyond the view. Flipping starts at the texture's last dot and steps
#   backwards. An edge that reaches the window's is set a whole dot inside it.
#   Palette 0xFF, which counts as number 0xFE, is the white one at white_palette.
# Entry: as SheetSpriteDraw, and the window. Exit: nothing.
.section .text.SheetSpriteDrawInWindow, "ax", @progbits
.globl SheetSpriteDrawInWindow
SheetSpriteDrawInWindow:
    addiu $sp, $sp, -0xA0
    sw $a0, 0xA0($sp)
    sw $a1, 0xA4($sp)
    sw $a3, 0xAC($sp)
    lw $t6, 0x4($a2)
    lhu $t0, 0xB2($sp)
    sll $t7, $t6, 3
    addu $t8, $t7, $a2
    addiu $t9, $t8, 0x8
    slti $at, $t0, 0x201
    beq $at, $zero, 27f
     sw $t9, 0x94($sp)
    blez $t0, 27f
     nop
    lhu $t1, 0xB6($sp)
    nop
    slti $at, $t1, 0x201
    beq $at, $zero, 27f
     nop
    blez $t1, 27f
     sw $a2, 0xA8($sp)
    lbu $t6, 0xBB($sp)
    lui $a0, %hi(view_middle_x)
    andi $t8, $t6, 0x3
    lui $t6, %hi(tile_turns)
    addiu $t6, $t6, %lo(tile_turns)
    sll $t9, $t8, 2
    addu $v0, $t9, $t6
    lh $t7, 0x0($v0)
    lhu $t6, 0xAE($sp)
    lh $t8, 0x2($v0)
    sh $t7, 0x72($sp)
    sll $t7, $t6, 3
    addu $t4, $a2, $t7
    sh $t8, 0x70($sp)
    lbu $t2, 0xE($t4)
    lh $t8, 0xA2($sp)
    multu $t0, $t2
    lh $a0, %lo(view_middle_x)($a0)
    lui $a1, %hi(view_middle_y)
    lh $a1, %lo(view_middle_y)($a1)
    lh $t7, 0xA6($sp)
    addu $t6, $t8, $a0
    addu $t8, $t7, $a1
    lbu $t3, 0xF($t4)
    sll $t9, $t6, 2
    sll $t6, $t8, 2
    sw $t9, 0x90($sp)
    li $t5, -0x1
    mflo $t7
    sll $t8, $t7, 2
    sra $t7, $t8, 5
    multu $t1, $t3
    addu $t8, $t7, $t9
    sw $t8, 0x88($sp)
    addiu $t4, $t4, 0x8
    sw $t6, 0x8C($sp)
    move $a2, $zero
    move $a3, $zero
    lui $v0, %hi(view_width)
    mflo $t7
    sll $t9, $t7, 2
    sra $t8, $t9, 5
    lh $t9, 0x72($sp)
    addu $t7, $t8, $t6
    bne $t9, $t5, 1f
     sw $t7, 0x84($sp)
    addiu $a2, $t2, -0x1
    sll $t8, $a2, 5
    move $a2, $t8
1:
    lh $t6, 0x70($sp)
    sw $a2, 0x80($sp)
    sw $a3, 0x7C($sp)
    sw $t0, 0x4($sp)
    bne $t6, $t5, 2f
     sw $t1, 0x0($sp)
    addiu $a3, $t3, -0x1
    sll $t7, $a3, 5
    sw $t7, 0x7C($sp)
    sw $a2, 0x80($sp)
    sw $t0, 0x4($sp)
    sw $t1, 0x0($sp)
2:
    lh $a3, 0xC6($sp)
    lh $t1, 0xC2($sp)
    subu $a3, $a1, $a3
    sll $t9, $a3, 16
    sra $a3, $t9, 16
    subu $t1, $a0, $t1
    sll $t9, $t1, 16
    lh $t0, 0xCE($sp)
    sra $t8, $t9, 16
    lh $v0, %lo(view_width)($v0)
    lh $a2, 0xCA($sp)
    addu $t0, $a1, $t0
    sll $t6, $t0, 16
    sra $t0, $t6, 16
    addu $a2, $a0, $a2
    move $t1, $t8
    sll $t6, $a2, 16
    sra $t7, $t6, 16
    move $a2, $t7
    bgez $v0, 3f
     sra $t9, $v0, 1
    addiu $at, $v0, 0x1
    sra $t9, $at, 1
3:
    subu $v1, $a0, $t9
    slt $at, $t1, $v1
    beq $at, $zero, 4f
     move $v0, $t9
    sll $t1, $v1, 16
    sra $t8, $t1, 16
    move $t1, $t8
4:
    addu $v1, $a0, $v0
    slt $at, $v1, $a2
    beq $at, $zero, 5f
     lui $v0, %hi(view_height)
    sll $a2, $v1, 16
    sra $t6, $a2, 16
    move $a2, $t6
5:
    lh $v0, %lo(view_height)($v0)
    move $a0, $a2
    bgez $v0, 6f
     sra $t7, $v0, 1
    addiu $at, $v0, 0x1
    sra $t7, $at, 1
6:
    subu $v1, $a1, $t7
    slt $at, $a3, $v1
    beq $at, $zero, 7f
     move $v0, $t7
    sll $a3, $v1, 16
    sra $t9, $a3, 16
    move $a3, $t9
7:
    addu $v1, $a1, $v0
    slt $at, $v1, $t0
    beq $at, $zero, 8f
     sll $t6, $a0, 18
    sll $t0, $v1, 16
    sra $t8, $t0, 16
    move $t0, $t8
8:
    lw $t9, 0x90($sp)
    sra $a0, $t6, 16
    slt $at, $t9, $a0
    beq $at, $zero, 27f
     move $a1, $t0
    lw $a2, 0x8C($sp)
    sll $t8, $a1, 18
    sra $a1, $t8, 16
    slt $at, $a2, $a1
    beq $at, $zero, 27f
     move $v1, $t1
    lw $t0, 0x88($sp)
    sll $t7, $v1, 18
    sra $t9, $t7, 16
    slt $at, $t0, $t9
    bne $at, $zero, 27f
     move $v1, $t9
    move $v0, $a3
    lw $t1, 0x84($sp)
    sll $t8, $v0, 18
    sra $v0, $t8, 16
    slt $at, $t1, $v0
    bne $at, $zero, 27f
     nop
    lw $t7, 0x90($sp)
    nop
    slt $at, $t7, $t9
    beq $at, $zero, 12f
     subu $t9, $t9, $t7
    lw $t7, 0x4($sp)
    sll $t8, $t9, 3
    sll $t6, $t8, 5
    div $zero, $t6, $t7
    lh $t9, 0x72($sp)
    addiu $t8, $t2, -0x1
    bne $t7, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $t7, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 10f
     nop
    break 6
10:
    sll $t6, $t8, 5
    mflo $a3
    sw $a3, 0x80($sp)
    bne $t9, $t5, 11f
     subu $t7, $t6, $a3
    sw $t7, 0x80($sp)
11:
    sw $v1, 0x90($sp)
12:
    slt $at, $a2, $v0
    beq $at, $zero, 16f
     nop
    lw $t9, 0x8C($sp)
    nop
    subu $t8, $v0, $t9
    lw $t9, 0x0($sp)
    sll $t6, $t8, 3
    sll $t7, $t6, 5
    div $zero, $t7, $t9
    lh $t8, 0x70($sp)
    addiu $t6, $t3, -0x1
    bne $t9, $zero, 13f
     nop
    break 7
13:
    li $at, -0x1
    bne $t9, $at, 14f
     lui $at, 0x8000                      # 0x80000000
    bne $t7, $at, 14f
     nop
    break 6
14:
    sll $t7, $t6, 5
    mflo $v1
    sw $v1, 0x7C($sp)
    bne $t8, $t5, 15f
     subu $t9, $t7, $v1
    sw $t9, 0x7C($sp)
15:
    sw $v0, 0x8C($sp)
16:
    slt $at, $t0, $a0
    bne $at, $zero, 17f
     lui $v1, %hi(gfx_next)
    addiu $t8, $a0, -0x4
    sw $t8, 0x88($sp)
17:
    slt $at, $t1, $a1
    bne $at, $zero, 18f
     addiu $v1, $v1, %lo(gfx_next)
    addiu $t6, $a1, -0x4
    sw $t6, 0x84($sp)
18:
    lbu $v0, 0xBF($sp)
    nop
    bne $v0, $zero, 19f
     addiu $t2, $v0, -0x1
    lhu $t2, 0x4($t4)
    b 20f
     lw $v0, 0x0($v1)
19:
    andi $t7, $t2, 0xFFFF
    move $t2, $t7
    lw $v0, 0x0($v1)
20:
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lbu $t8, 0x6($t4)
    lui $t5, 0xE600                      # 0xE6000000
    sra $t6, $t8, 1
    addiu $t7, $t6, -0x1
    andi $t9, $t7, 0xFFF
    or $t8, $t9, $at
    sw $t8, 0x0($v0)
    lw $t7, 0xA8($sp)
    lw $t6, 0x0($t4)
    lui $at, 0xF548                      # 0xF5480000
    addu $t9, $t6, $t7
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t6, 0x6($t4)
    nop
    addiu $t7, $t6, 0x1
    sra $t9, $t7, 1
    addiu $t8, $t9, 0x7
    sra $t6, $t8, 3
    andi $t7, $t6, 0x1FF
    sll $t9, $t7, 9
    lui $t6, 0x708                       # 0x07080200
    ori $t6, $t6, 0x200
    or $t8, $t9, $at
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF400                      # 0xF4000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $at, 0x700                       # 0x07000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t8, 0x0($v0)
    lbu $t6, 0x6($t4)
    nop
    sll $t7, $t6, 1
    andi $t9, $t7, 0xFFF
    lbu $t7, 0x7($t4)
    sll $t8, $t9, 12
    or $t6, $t8, $at
    sll $t9, $t7, 2
    andi $t8, $t9, 0xFFF
    or $t7, $t6, $t8
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t7, 0x6($t4)
    nop
    addiu $t9, $t7, 0x1
    sra $t6, $t9, 1
    addiu $t8, $t6, 0x7
    sra $t7, $t8, 3
    andi $t9, $t7, 0x1FF
    sll $t6, $t9, 9
    lui $t7, 0x8                         # 0x00080200
    ori $t7, $t7, 0x200
    or $t8, $t6, $at
    sw $t8, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $t3, 0x0($v1)
    lui $t6, 0xF200                      # 0xF2000000
    addiu $t9, $t3, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x0($t3)
    lbu $t8, 0x6($t4)
    li $at, 0xFE
    sll $t7, $t8, 2
    lbu $t8, 0x7($t4)
    andi $t9, $t7, 0xFFF
    sll $t6, $t9, 12
    sll $t7, $t8, 2
    andi $t9, $t7, 0xFFF
    or $t8, $t6, $t9
    beq $t2, $at, 21f
     sw $t8, 0x4($t3)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD10                      # 0xFD100000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t8, 0x94($sp)
    sll $t9, $t2, 5
    addu $t7, $t9, $t8
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE800                      # 0xE8000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF500                      # 0xF5000100
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t7, $t7, 0x100
    lui $t6, 0x700                       # 0x07000000
    sw $t6, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $a3, 0x0($v1)
    lui $t6, 0x703                       # 0x0703C000
    addiu $t9, $a3, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($a3)
    sw $t5, 0x0($a3)
    lw $t0, 0x0($v1)
    ori $t6, $t6, 0xC000
    addiu $t8, $t0, 0x8
    sw $t8, 0x0($v1)
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($t0)
    sw $t6, 0x4($t0)
    lw $t1, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t9, $t1, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($t1)
    b 22f
     sw $t8, 0x0($t1)
21:
    lw $v0, 0x0($v1)
    lui $t9, %hi(white_palette)
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    addiu $t9, $t9, %lo(white_palette)
    lui $t6, 0xFD10                      # 0xFD100000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE800                      # 0xE8000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF500                      # 0xF5000100
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x100
    lui $t8, 0x700                       # 0x07000000
    sw $t8, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $a3, 0x0($v1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t7, $a3, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($a3)
    sw $t5, 0x0($a3)
    lw $t0, 0x0($v1)
    ori $t8, $t8, 0xC000
    addiu $t6, $t0, 0x8
    sw $t6, 0x0($v1)
    lui $t9, 0xF000                      # 0xF0000000
    sw $t9, 0x0($t0)
    sw $t8, 0x4($t0)
    lw $t1, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t7, $t1, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($t1)
    sw $t6, 0x0($t1)
22:
    lw $t8, 0x88($sp)
    lw $v0, 0x0($v1)
    andi $t7, $t8, 0xFFF
    lw $t8, 0x84($sp)
    sll $t6, $t7, 12
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $at, 0xE400                      # 0xE4000000
    or $t9, $t6, $at
    andi $t7, $t8, 0xFFF
    or $t6, $t9, $t7
    sw $t6, 0x0($v0)
    lw $t8, 0x90($sp)
    lw $t6, 0x8C($sp)
    andi $t9, $t8, 0xFFF
    sll $t7, $t9, 12
    andi $t8, $t6, 0xFFF
    or $t9, $t7, $t8
    sw $t9, 0x4($v0)
    move $a0, $v0
    lw $v0, 0x0($v1)
    lui $t7, 0xB400                      # 0xB4000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t7, 0x7C($sp)
    lw $t9, 0x80($sp)
    andi $t8, $t7, 0xFFFF
    sll $t6, $t9, 16
    or $t9, $t6, $t8
    sw $t9, 0x4($v0)
    move $a1, $v0
    lw $v0, 0x0($v1)
    lui $t6, 0xB300                      # 0xB3000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t8, 0x4($sp)
    ori $t9, $zero, 0x8000
    div $zero, $t9, $t8
    move $a2, $v0
    bne $t8, $zero, 23f
     nop
    break 7
23:
    li $at, -0x1
    bne $t8, $at, 24f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 24f
     nop
    break 6
24:
    lh $t9, 0x72($sp)
    lw $t8, 0x0($sp)
    mflo $t7
    andi $t6, $t7, 0xFFFF
    ori $t7, $zero, 0x8000
    multu $t6, $t9
    mflo $t6
    sll $t9, $t6, 16
    nop
    div $zero, $t7, $t8
    bne $t8, $zero, 25f
     nop
    break 7
25:
    li $at, -0x1
    bne $t8, $at, 26f
     lui $at, 0x8000                      # 0x80000000
    bne $t7, $at, 26f
     nop
    break 6
26:
    lh $t8, 0x70($sp)
    mflo $t6
    andi $t7, $t6, 0xFFFF
    nop
    multu $t7, $t8
    mflo $t6
    andi $t7, $t6, 0xFFFF
    andi $t8, $t7, 0xFFFF
    or $t6, $t9, $t8
    sw $t6, 0x4($a2)
27:
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 8000F8AC SheetSpriteDrawLit
# WHAT IT DOES: Draws a sprite with light on it, cut to the whole view.
# HOW: SheetSpriteDrawLitInWindow with half the view on each side.
# Entry: as SheetSpriteDraw, with the light before the palette, 0x100 for full.
# Exit: nothing.
.section .text.SheetSpriteDrawLit, "ax", @progbits
.globl SheetSpriteDrawLit
SheetSpriteDrawLit:
    addiu $sp, $sp, -0x40
    lui $v0, %hi(view_width)
    lh $v0, %lo(view_width)($v0)
    sll $t6, $a0, 16
    sra $t7, $t6, 16
    sll $t8, $a1, 16
    sra $t9, $t8, 16
    lui $v1, %hi(view_height)
    lh $v1, %lo(view_height)($v1)
    sw $a0, 0x40($sp)
    sw $a1, 0x44($sp)
    move $a1, $t9
    move $a0, $t7
    sw $a3, 0x4C($sp)
    andi $t0, $a3, 0xFFFF
    move $a3, $t0
    lhu $t1, 0x52($sp)
    lhu $t2, 0x56($sp)
    lbu $t3, 0x5B($sp)
    lhu $t4, 0x5E($sp)
    lbu $t5, 0x63($sp)
    sw $ra, 0x3C($sp)
    sw $t1, 0x10($sp)
    sw $t2, 0x14($sp)
    sw $t3, 0x18($sp)
    sw $t4, 0x1C($sp)
    sw $t5, 0x20($sp)
    bgez $v0, 1f
     sra $t6, $v0, 1
    addiu $at, $v0, 0x1
    sra $t6, $at, 1
1:
    sll $t7, $t6, 16
    sra $t8, $t7, 16
    move $v0, $t8
    sw $v0, 0x2C($sp)
    sw $t8, 0x24($sp)
    bgez $v1, 2f
     sra $t9, $v1, 1
    addiu $at, $v1, 0x1
    sra $t9, $at, 1
2:
    sll $t0, $t9, 16
    sra $v1, $t0, 16
    sw $v1, 0x28($sp)
    jal SheetSpriteDrawLitInWindow
     sw $v1, 0x30($sp)
    lw $ra, 0x3C($sp)
    addiu $sp, $sp, 0x40
    jr $ra
     nop

# @routine 8000F970 SheetSpriteDrawLitInWindow
# WHAT IT DOES: Draws a sprite at any size, flipped or not, with light on it,
#   cut to a window.
# HOW: As SheetSpriteDrawInWindow, but the window is not held inside the view and there is
#   no white palette. Below full light the texture is multiplied by a grey, and
#   the drawing is set back to plain at the end.
# Entry: as SheetSpriteDrawLit, and the window. Exit: nothing.
.section .text.SheetSpriteDrawLitInWindow, "ax", @progbits
.globl SheetSpriteDrawLitInWindow
SheetSpriteDrawLitInWindow:
    addiu $sp, $sp, -0xA8
    sw $a0, 0xA8($sp)
    sw $a1, 0xAC($sp)
    sw $a3, 0xB4($sp)
    lw $t6, 0x4($a2)
    lhu $t0, 0xBA($sp)
    sll $t7, $t6, 3
    addu $t8, $t7, $a2
    addiu $t9, $t8, 0x8
    slti $at, $t0, 0x201
    beq $at, $zero, 20f
     sw $t9, 0x9C($sp)
    blez $t0, 20f
     nop
    lhu $a3, 0xBE($sp)
    nop
    slti $at, $a3, 0x201
    beq $at, $zero, 20f
     nop
    blez $a3, 20f
     sw $a2, 0xB0($sp)
    lbu $t6, 0xC3($sp)
    lui $a0, %hi(view_middle_x)
    andi $t8, $t6, 0x3
    lui $t6, %hi(tile_turns)
    addiu $t6, $t6, %lo(tile_turns)
    sll $t9, $t8, 2
    addu $v0, $t9, $t6
    lh $t7, 0x0($v0)
    lhu $t6, 0xB6($sp)
    lh $t8, 0x2($v0)
    sh $t7, 0x76($sp)
    sll $t7, $t6, 3
    addu $t2, $a2, $t7
    sh $t8, 0x74($sp)
    lbu $a2, 0xE($t2)
    lh $t8, 0xAA($sp)
    multu $t0, $a2
    lh $a0, %lo(view_middle_x)($a0)
    lui $a1, %hi(view_middle_y)
    lh $a1, %lo(view_middle_y)($a1)
    lh $t7, 0xAE($sp)
    addu $t6, $t8, $a0
    addu $t8, $t7, $a1
    lbu $t1, 0xF($t2)
    sll $t9, $t6, 2
    sll $t6, $t8, 2
    sw $t9, 0x98($sp)
    li $t3, -0x1
    mflo $t7
    sll $t8, $t7, 2
    sra $t7, $t8, 5
    multu $a3, $t1
    addu $t8, $t7, $t9
    sw $t8, 0x90($sp)
    addiu $t2, $t2, 0x8
    sw $t6, 0x94($sp)
    move $t4, $zero
    move $t5, $zero
    mflo $t7
    sll $t9, $t7, 2
    sra $t8, $t9, 5
    lh $t9, 0x76($sp)
    addu $t7, $t8, $t6
    bne $t9, $t3, 1f
     sw $t7, 0x8C($sp)
    addiu $t4, $a2, -0x1
    sll $t8, $t4, 5
    move $t4, $t8
1:
    lh $t6, 0x74($sp)
    sw $a3, 0x0($sp)
    bne $t6, $t3, 2f
     sw $t0, 0x4($sp)
    addiu $t5, $t1, -0x1
    sll $t7, $t5, 5
    move $t5, $t7
    sw $a3, 0x0($sp)
    sw $t0, 0x4($sp)
2:
    lh $t9, 0xD2($sp)
    nop
    subu $t8, $a1, $t9
    lh $t9, 0xDA($sp)
    sll $t6, $t8, 18
    addu $t8, $a1, $t9
    lh $t9, 0xCE($sp)
    sra $v1, $t6, 16
    sll $t6, $t8, 18
    subu $t8, $a0, $t9
    lh $t9, 0xD6($sp)
    sra $a3, $t6, 16
    sll $t6, $t8, 18
    addu $t8, $a0, $t9
    sra $v0, $t6, 16
    lw $t9, 0x98($sp)
    sll $t6, $t8, 18
    sra $t0, $t6, 16
    slt $at, $t9, $t0
    beq $at, $zero, 20f
     nop
    lw $a0, 0x94($sp)
    lw $t8, 0x90($sp)
    slt $at, $a0, $a3
    beq $at, $zero, 20f
     slt $at, $t8, $v0
    bne $at, $zero, 20f
     nop
    lw $t6, 0x8C($sp)
    lw $t7, 0x98($sp)
    slt $at, $t6, $v1
    bne $at, $zero, 20f
     slt $at, $t7, $v0
    beq $at, $zero, 6f
     subu $t9, $v0, $t7
    lw $t7, 0x4($sp)
    sll $t8, $t9, 3
    sll $t6, $t8, 5
    div $zero, $t6, $t7
    lh $t9, 0x76($sp)
    addiu $t8, $a2, -0x1
    bne $t7, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $t7, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 4f
     nop
    break 6
4:
    sll $t6, $t8, 5
    mflo $a1
    move $t4, $a1
    bne $t9, $t3, 5f
     nop
    subu $t4, $t6, $a1
5:
    sw $v0, 0x98($sp)
6:
    slt $at, $a0, $v1
    beq $at, $zero, 10f
     subu $t7, $v1, $a0
    lw $t6, 0x0($sp)
    sll $t9, $t7, 3
    sll $t8, $t9, 5
    div $zero, $t8, $t6
    lh $t7, 0x74($sp)
    addiu $t9, $t1, -0x1
    bne $t6, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $t6, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 8f
     nop
    break 6
8:
    sll $t8, $t9, 5
    mflo $v0
    move $t5, $v0
    bne $t7, $t3, 9f
     nop
    subu $t5, $t8, $v0
9:
    sw $v1, 0x94($sp)
10:
    lw $t6, 0x90($sp)
    addiu $t7, $t0, -0x4
    slt $at, $t6, $t0
    bne $at, $zero, 11f
     addiu $t8, $a3, -0x4
    sw $t7, 0x90($sp)
11:
    lw $t9, 0x8C($sp)
    lui $v1, %hi(gfx_next)
    slt $at, $t9, $a3
    bne $at, $zero, 12f
     addiu $v1, $v1, %lo(gfx_next)
    sw $t8, 0x8C($sp)
12:
    lbu $v0, 0xCB($sp)
    lui $t8, 0xE700                      # 0xE7000000
    bne $v0, $zero, 13f
     addiu $t7, $v0, -0x1
    lhu $t6, 0x4($t2)
    sw $t5, 0x84($sp)
    sw $t4, 0x88($sp)
    b 14f
     sh $t6, 0x5C($sp)
13:
    sh $t7, 0x5C($sp)
    sw $t4, 0x88($sp)
    sw $t5, 0x84($sp)
14:
    lhu $t0, 0xC6($sp)
    li $at, 0x100
    beq $t0, $at, 15f
     move $t3, $t0
    lw $v0, 0x0($v1)
    lui $t7, 0xFC11                      # 0xFC110000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFF2F                      # 0xFF2FFFFF
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0xFFFF
    ori $t7, $t7, 0x9623
    sw $t7, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    andi $a0, $t0, 0xFF
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t6, 0xFA00                      # 0xFA000000
    sll $t7, $a0, 24
    sll $t9, $a0, 16
    sw $t6, 0x0($v0)
    sll $t6, $a0, 8
    or $t8, $t7, $t9
    or $t7, $t8, $t6
    ori $t9, $t7, 0xFF
    sw $t9, 0x4($v0)
15:
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t6, 0x6($t2)
    nop
    sra $t7, $t6, 1
    addiu $t9, $t7, -0x1
    andi $t8, $t9, 0xFFF
    or $t6, $t8, $at
    sw $t6, 0x0($v0)
    lw $t9, 0xB0($sp)
    lw $t7, 0x0($t2)
    lui $at, 0xF548                      # 0xF5480000
    addu $t8, $t7, $t9
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lbu $t7, 0x6($t2)
    nop
    addiu $t9, $t7, 0x1
    sra $t8, $t9, 1
    addiu $t6, $t8, 0x7
    sra $t7, $t6, 3
    andi $t9, $t7, 0x1FF
    sll $t8, $t9, 9
    lui $t7, 0x708                       # 0x07080200
    ori $t7, $t7, 0x200
    or $t6, $t8, $at
    sw $t6, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t8, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF400                      # 0xF4000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t7, 0x0($v0)
    lbu $t9, 0x6($t2)
    lui $at, 0x700                       # 0x07000000
    sll $t8, $t9, 1
    andi $t6, $t8, 0xFFF
    lbu $t8, 0x7($t2)
    sll $t7, $t6, 12
    or $t9, $t7, $at
    sll $t6, $t8, 2
    andi $t7, $t6, 0xFFF
    or $t8, $t9, $t7
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lbu $t8, 0x6($t2)
    nop
    addiu $t6, $t8, 0x1
    sra $t9, $t6, 1
    addiu $t7, $t9, 0x7
    sra $t8, $t7, 3
    andi $t6, $t8, 0x1FF
    sll $t9, $t6, 9
    lui $t8, 0x8                         # 0x00080200
    ori $t8, $t8, 0x200
    or $t7, $t9, $at
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF200                      # 0xF2000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lbu $t7, 0x6($t2)
    move $t4, $v0
    sll $t8, $t7, 2
    lbu $t7, 0x7($t2)
    andi $t6, $t8, 0xFFF
    sll $t9, $t6, 12
    sll $t8, $t7, 2
    andi $t6, $t8, 0xFFF
    or $t7, $t9, $t6
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    lhu $t6, 0x5C($sp)
    lw $t8, 0x9C($sp)
    sll $t7, $t6, 5
    addu $t9, $t7, $t8
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE800                      # 0xE8000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t7, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF500                      # 0xF5000100
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0x100
    lui $t6, 0x700                       # 0x07000000
    sw $t6, 0x4($v0)
    sw $t9, 0x0($v0)
    move $a2, $v0
    lw $v0, 0x0($v1)
    lui $t8, 0xE600                      # 0xE6000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    sw $zero, 0x4($v0)
    move $a3, $v0
    lw $v0, 0x0($v1)
    lui $t7, 0x703                       # 0x0703C000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0xC000
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v0)
    sw $t7, 0x4($v0)
    move $t0, $v0
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $t7, 0x90($sp)
    move $t1, $v0
    lw $v0, 0x0($v1)
    andi $t8, $t7, 0xFFF
    lw $t7, 0x8C($sp)
    sll $t9, $t8, 12
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $at, 0xE400                      # 0xE4000000
    or $t6, $t9, $at
    andi $t8, $t7, 0xFFF
    or $t9, $t6, $t8
    sw $t9, 0x0($v0)
    lw $t7, 0x98($sp)
    lw $t9, 0x94($sp)
    andi $t6, $t7, 0xFFF
    sll $t8, $t6, 12
    andi $t7, $t9, 0xFFF
    or $t6, $t8, $t7
    sw $t6, 0x4($v0)
    move $t5, $v0
    lw $v0, 0x0($v1)
    lui $t8, 0xB400                      # 0xB4000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t8, 0x84($sp)
    lw $t6, 0x88($sp)
    andi $t7, $t8, 0xFFFF
    sll $t9, $t6, 16
    or $t6, $t9, $t7
    sw $t6, 0x4($v0)
    move $a0, $v0
    lw $v0, 0x0($v1)
    lui $t9, 0xB300                      # 0xB3000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    lw $t7, 0x4($sp)
    ori $t6, $zero, 0x8000
    div $zero, $t6, $t7
    move $a1, $v0
    bne $t7, $zero, 16f
     nop
    break 7
16:
    li $at, -0x1
    bne $t7, $at, 17f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 17f
     nop
    break 6
17:
    lh $t6, 0x76($sp)
    lw $t7, 0x0($sp)
    mflo $t8
    andi $t9, $t8, 0xFFFF
    ori $t8, $zero, 0x8000
    multu $t9, $t6
    mflo $t9
    sll $t6, $t9, 16
    nop
    div $zero, $t8, $t7
    bne $t7, $zero, 18f
     nop
    break 7
18:
    li $at, -0x1
    bne $t7, $at, 19f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 19f
     nop
    break 6
19:
    lh $t7, 0x74($sp)
    li $at, 0x100
    mflo $t9
    andi $t8, $t9, 0xFFFF
    nop
    multu $t8, $t7
    mflo $t9
    andi $t8, $t9, 0xFFFF
    andi $t7, $t8, 0xFFFF
    or $t9, $t6, $t7
    beq $t3, $at, 20f
     sw $t9, 0x4($a1)
    lw $v0, 0x0($v1)
    lui $t7, %hi(flat_dl)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t7, $t7, %lo(flat_dl)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t7, 0x4($v0)
20:
    jr $ra
     addiu $sp, $sp, 0xA8

# @routine 80010074 SheetSpriteDrawHalfLit
# WHAT IT DOES: Draws a sprite at half its size with light on it.
# HOW: The light is in the palette: a copy of its sixteen colours is made in the
#   frame's own memory, each part of a colour times the light, but colours that
#   are not seen stay. The filter averages four dots into one. What is cut off
#   on the left moves the texture on by as many of its dots, half of what it
#   should be.
# Entry: the place, the sheet, the sprite, the light, 0x100 for full.
# Exit: nothing.
.section .text.SheetSpriteDrawHalfLit, "ax", @progbits
.globl SheetSpriteDrawHalfLit
SheetSpriteDrawHalfLit:
    addiu $sp, $sp, -0xB8
    sw $a0, 0xB8($sp)
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    andi $t6, $a3, 0xFFFF
    sw $ra, 0x1C($sp)
    sw $a1, 0xBC($sp)
    sw $a3, 0xC4($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    sll $t9, $t6, 3
    lw $t7, 0x4($a2)
    move $a3, $t6
    sll $t8, $a1, 16
    addu $ra, $a2, $t9
    lbu $t6, 0xE($ra)
    sra $a1, $t8, 16
    lui $t1, %hi(view_width)
    lh $t1, %lo(view_width)($t1)
    lui $v1, %hi(view_middle_x)
    sll $t8, $t7, 3
    lh $v1, %lo(view_middle_x)($v1)
    sra $t7, $t6, 1
    addu $t4, $t8, $a2
    lui $t0, %hi(view_middle_y)
    lh $t0, %lo(view_middle_y)($t0)
    lbu $t8, 0xF($ra)
    addu $s0, $a0, $v1
    addu $s1, $a1, $t0
    sra $t9, $t8, 1
    addiu $t4, $t4, 0x8
    addu $t3, $t7, $s0
    addiu $ra, $ra, 0x8
    addu $t5, $t9, $s1
    sw $zero, 0x98($sp)
    sw $zero, 0x94($sp)
    bgez $t1, 1f
     sra $t6, $t1, 1
    addiu $at, $t1, 0x1
    sra $t6, $at, 1
1:
    addu $t2, $v1, $t6
    slt $at, $s0, $t2
    beq $at, $zero, 12f
     move $t1, $t6
    lui $a0, %hi(view_height)
    lh $a0, %lo(view_height)($a0)
    subu $v0, $v1, $t1
    bgez $a0, 2f
     sra $t7, $a0, 1
    addiu $at, $a0, 0x1
    sra $t7, $at, 1
2:
    addu $a1, $t0, $t7
    slt $at, $s1, $a1
    beq $at, $zero, 12f
     slt $at, $t3, $v0
    bne $at, $zero, 12f
     subu $v1, $t0, $t7
    slt $at, $t5, $v1
    bne $at, $zero, 12f
     lui $t7, 0xE700                      # 0xE7000000
    slt $at, $s0, $v0
    beq $at, $zero, 3f
     li $a0, 0x20
    subu $t8, $v0, $s0
    sw $t8, 0x98($sp)
    move $s0, $v0
3:
    slt $at, $s1, $v1
    beq $at, $zero, 4f
     subu $t9, $v1, $s1
    sw $t9, 0x94($sp)
    move $s1, $v1
4:
    slt $at, $t3, $t2
    bne $at, $zero, 5f
     lui $t9, 0xBA00                      # 0xBA000000
    move $t3, $t2
5:
    slt $at, $t5, $a1
    sw $a2, 0xC0($sp)
    sw $t3, 0xA0($sp)
    bne $at, $zero, 6f
     sw $t5, 0x9C($sp)
    sw $a2, 0xC0($sp)
    sw $t3, 0xA0($sp)
    sw $a1, 0x9C($sp)
6:
    lui $t3, %hi(gfx_next)
    addiu $t3, $t3, %lo(gfx_next)
    lw $v1, 0x0($t3)
    ori $t9, $t9, 0xC02
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($t3)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($t3)
    li $t6, 0x3000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($t3)
    sw $t6, 0x4($v1)
    sw $t9, 0x0($v1)
    lhu $t7, 0x4($ra)
    sw $ra, 0x24($sp)
    sll $t8, $t7, 5
    addu $t9, $t8, $t4
    jal MatrixHeapAlloc
     sw $t9, 0x88($sp)
    lui $t3, %hi(gfx_next)
    lw $ra, 0x24($sp)
    lw $t2, 0x88($sp)
    lhu $t4, 0xCA($sp)
    addiu $t3, $t3, %lo(gfx_next)
    move $t1, $zero
    move $a3, $v0
    li $t5, 0x20
7:
    lhu $t6, 0x0($t2)
    addiu $t1, $t1, 0x2
    andi $t0, $t6, 0xFFFF
    andi $t7, $t0, 0x1
    beq $t7, $zero, 11f
     sh $t6, 0x0($a3)
    sra $t8, $t0, 11
    andi $v1, $t8, 0x1F
    multu $v1, $t4
    sra $a0, $t0, 6
    andi $t6, $a0, 0x1F
    andi $t7, $t6, 0xFFFF
    move $a0, $t7
    move $a2, $t4
    sra $a1, $t0, 1
    andi $t8, $a1, 0x1F
    andi $t9, $t8, 0xFFFF
    move $a1, $t9
    mflo $v1
    bgez $v1, 8f
     sra $t6, $v1, 8
    addiu $at, $v1, 0xFF
    sra $t6, $at, 8
8:
    multu $a0, $a2
    move $t7, $t6
    move $v1, $t7
    mflo $a0
    bgez $a0, 9f
     sra $t8, $a0, 8
    addiu $at, $a0, 0xFF
    sra $t8, $at, 8
9:
    multu $a1, $a2
    move $t9, $t8
    move $a0, $t9
    sll $t9, $a0, 6
    sll $t8, $v1, 11
    mflo $a1
    bgez $a1, 10f
     sra $t6, $a1, 8
    addiu $at, $a1, 0xFF
    sra $t6, $at, 8
10:
    move $t7, $t6
    sll $t7, $t7, 1
    or $t6, $t8, $t9
    or $t8, $t6, $t7
    ori $t9, $t8, 0x1
    sh $t9, 0x0($a3)
11:
    addiu $t2, $t2, 0x2
    bne $t1, $t5, 7b
     addiu $a3, $a3, 0x2
    lw $v1, 0x0($t3)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($t3)
    sw $v0, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($t3)
    lui $t9, 0xE800                      # 0xE8000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($t3)
    sw $zero, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($t3)
    lui $t7, 0xF500                      # 0xF5000100
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($t3)
    lui $t5, 0x700                       # 0x07000000
    ori $t7, $t7, 0x100
    sw $t7, 0x0($v1)
    sw $t5, 0x4($v1)
    lw $v1, 0x0($t3)
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($t3)
    sw $zero, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($t3)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($t3)
    ori $t8, $t8, 0xC000
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($t3)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($t3)
    sw $zero, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($t3)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($t3)
    lbu $t8, 0x6($ra)
    nop
    sra $t9, $t8, 1
    addiu $t6, $t9, -0x1
    andi $t7, $t6, 0xFFF
    or $t8, $t7, $at
    sw $t8, 0x0($v1)
    lw $t6, 0xC0($sp)
    lw $t9, 0x0($ra)
    lui $at, 0xF548                      # 0xF5480000
    addu $t7, $t9, $t6
    sw $t7, 0x4($v1)
    lw $v1, 0x0($t3)
    nop
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($t3)
    lbu $t9, 0x6($ra)
    nop
    addiu $t6, $t9, 0x1
    sra $t7, $t6, 1
    addiu $t8, $t7, 0x7
    sra $t9, $t8, 3
    andi $t6, $t9, 0x1FF
    sll $t7, $t6, 9
    lui $t9, 0x708                       # 0x07080200
    ori $t9, $t9, 0x200
    or $t8, $t7, $at
    sw $t8, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($t3)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($t3)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($t3)
    lui $t9, 0xF400                      # 0xF4000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($t3)
    sw $t9, 0x0($v1)
    lbu $t6, 0x6($ra)
    lui $at, 0xF540                      # 0xF5400000
    sll $t7, $t6, 1
    andi $t8, $t7, 0xFFF
    lbu $t7, 0x7($ra)
    sll $t9, $t8, 12
    or $t6, $t9, $t5
    sll $t8, $t7, 2
    andi $t9, $t8, 0xFFF
    or $t7, $t6, $t9
    sw $t7, 0x4($v1)
    lw $v1, 0x0($t3)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($t3)
    sw $zero, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($t3)
    nop
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($t3)
    lbu $t7, 0x6($ra)
    nop
    addiu $t8, $t7, 0x1
    sra $t6, $t8, 1
    addiu $t9, $t6, 0x7
    sra $t7, $t9, 3
    andi $t8, $t7, 0x1FF
    sll $t6, $t8, 9
    lui $t7, 0x8                         # 0x00080200
    ori $t7, $t7, 0x200
    or $t9, $t6, $at
    sw $t9, 0x0($v1)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($t3)
    lui $t6, 0xF200                      # 0xF2000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($t3)
    sw $t6, 0x0($v1)
    lbu $t9, 0x6($ra)
    lui $at, 0xE400                      # 0xE4000000
    sll $t7, $t9, 2
    lbu $t9, 0x7($ra)
    andi $t8, $t7, 0xFFF
    sll $t6, $t8, 12
    sll $t7, $t9, 2
    andi $t8, $t7, 0xFFF
    or $t9, $t6, $t8
    sw $t9, 0x4($v1)
    lw $t6, 0xA0($sp)
    lw $v1, 0x0($t3)
    sll $t8, $t6, 2
    andi $t9, $t8, 0xFFF
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($t3)
    lw $t8, 0x9C($sp)
    sll $t7, $t9, 12
    or $t6, $t7, $at
    sll $t9, $t8, 2
    andi $t7, $t9, 0xFFF
    or $t8, $t6, $t7
    sll $t9, $s0, 2
    andi $t6, $t9, 0xFFF
    sw $t8, 0x0($v1)
    sll $t8, $s1, 2
    andi $t9, $t8, 0xFFF
    sll $t7, $t6, 12
    or $t6, $t7, $t9
    sw $t6, 0x4($v1)
    lw $v1, 0x0($t3)
    lui $t7, 0xB400                      # 0xB4000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($t3)
    sw $t7, 0x0($v1)
    lw $t9, 0x98($sp)
    nop
    sll $t6, $t9, 5
    addiu $t7, $t6, 0x10
    lw $t6, 0x94($sp)
    sll $t9, $t7, 16
    sll $t8, $t6, 5
    addiu $t7, $t8, 0x10
    andi $t6, $t7, 0xFFFF
    or $t8, $t9, $t6
    sw $t8, 0x4($v1)
    lw $v1, 0x0($t3)
    lui $t6, 0x800                       # 0x08000800
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($t3)
    ori $t6, $t6, 0x800
    lui $t9, 0xB300                      # 0xB3000000
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($t3)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($t3)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($t3)
    lui $t6, 0xBA00                      # 0xBA000C02
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($t3)
    ori $t6, $t6, 0xC02
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($t3)
    nop
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($t3)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
12:
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xB8

# @routine 8001061C SheetSpriteDrawPart
# WHAT IT DOES: Draws a part of a sprite at any size.
# HOW: SheetSpriteDrawPartOld again, with the part before the scales.
# Entry: the place on the screen, the sheet, the sprite, the part, the two
#   scales (0x20 is its own size). Exit: nothing.
.section .text.SheetSpriteDrawPart, "ax", @progbits
.globl SheetSpriteDrawPart
SheetSpriteDrawPart:
    addiu $sp, $sp, -0x98
    sw $a0, 0x98($sp)
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    sw $s1, 0xC($sp)
    sw $s0, 0x8($sp)
    sw $a1, 0x9C($sp)
    sw $a3, 0xA4($sp)
    lw $t6, 0x4($a2)
    sll $t8, $a1, 16
    sra $a1, $t8, 16
    sll $t7, $t6, 3
    addu $t8, $t7, $a2
    addiu $t9, $t8, 0x8
    sw $t9, 0x8C($sp)
    lbu $t9, 0xB3($sp)
    lhu $t8, 0xBA($sp)
    lui $v0, %hi(view_middle_x)
    multu $t9, $t8
    lh $v0, %lo(view_middle_x)($v0)
    lui $v1, %hi(view_middle_y)
    lh $v1, %lo(view_middle_y)($v1)
    addu $s0, $a0, $v0
    sll $t6, $s0, 2
    move $s0, $t6
    addu $s1, $a1, $v1
    sll $t7, $s1, 2
    move $s1, $t7
    sw $t8, 0x20($sp)
    lhu $t8, 0xBE($sp)
    mflo $t6
    sll $t7, $t6, 2
    lbu $t6, 0xB7($sp)
    sra $t9, $t7, 5
    multu $t6, $t8
    addu $t4, $t9, $s0
    sw $t8, 0x1C($sp)
    lbu $t8, 0xAB($sp)
    lui $t0, %hi(view_height)
    lh $t0, %lo(view_height)($t0)
    lui $t1, %hi(view_width)
    lh $t1, %lo(view_width)($t1)
    sw $t4, 0x80($sp)
    sw $a2, 0xA0($sp)
    mflo $t7
    sll $t9, $t7, 2
    sra $t6, $t9, 5
    addu $t5, $t6, $s1
    lbu $t6, 0xAF($sp)
    sll $t9, $t8, 5
    sll $t8, $t6, 5
    sw $t9, 0x14($sp)
    sw $t9, 0x78($sp)
    sw $t8, 0x10($sp)
    move $t7, $t8
    sw $t8, 0x74($sp)
    sw $t5, 0x7C($sp)
    bgez $t0, 1f
     sra $t9, $t0, 1
    addiu $at, $t0, 0x1
    sra $t9, $at, 1
1:
    subu $t6, $v1, $t9
    sll $t8, $t6, 18
    sra $t7, $t8, 16
    move $t2, $t7
    move $t0, $t9
    addu $t9, $v1, $t9
    sll $t6, $t9, 2
    sh $t6, 0x68($sp)
    bgez $t1, 2f
     sra $t8, $t1, 1
    addiu $at, $t1, 0x1
    sra $t8, $at, 1
2:
    subu $t7, $v0, $t8
    move $t1, $t8
    sll $t9, $t7, 18
    addu $t8, $v0, $t8
    sll $t7, $t8, 2
    sra $t6, $t9, 16
    sh $t7, 0x6A($sp)
    lh $t9, 0x6A($sp)
    lh $v0, 0x68($sp)
    slt $at, $s0, $t9
    beq $at, $zero, 15f
     move $t3, $t6
    lh $v1, 0x6A($sp)
    slt $at, $s1, $v0
    beq $at, $zero, 15f
     slt $at, $t4, $t6
    bne $at, $zero, 15f
     slt $at, $t5, $t2
    bne $at, $zero, 15f
     slt $at, $s0, $t6
    beq $at, $zero, 5f
     subu $t6, $t6, $s0
    lw $t9, 0x20($sp)
    sll $t8, $t6, 3
    sll $t7, $t8, 5
    div $zero, $t7, $t9
    lw $t8, 0x14($sp)
    bne $t9, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $t9, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t7, $at, 4f
     nop
    break 6
4:
    move $s0, $t3
    mflo $t6
    addu $t7, $t6, $t8
    sw $t7, 0x78($sp)
5:
    slt $at, $s1, $t2
    beq $at, $zero, 8f
     subu $t9, $t2, $s1
    lw $t7, 0x1C($sp)
    sll $t6, $t9, 3
    sll $t8, $t6, 5
    div $zero, $t8, $t7
    lw $t6, 0x10($sp)
    bne $t7, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $t7, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 7f
     nop
    break 6
7:
    move $s1, $t2
    mflo $t9
    addu $t8, $t9, $t6
    sw $t8, 0x74($sp)
8:
    lw $t7, 0x80($sp)
    addiu $t9, $v1, -0x4
    slt $at, $t7, $v1
    bne $at, $zero, 9f
     addiu $t8, $v0, -0x4
    sw $t9, 0x80($sp)
9:
    lw $t6, 0x7C($sp)
    lui $v1, %hi(gfx_next)
    slt $at, $t6, $v0
    bne $at, $zero, 10f
     addiu $v1, $v1, %lo(gfx_next)
    sw $t8, 0x7C($sp)
10:
    lw $v0, 0x0($v1)
    lhu $t9, 0xA6($sp)
    lw $t4, 0xA0($sp)
    addiu $t7, $v0, 0x8
    sll $t6, $t9, 3
    sw $t7, 0x0($v1)
    addu $a0, $t4, $t6
    lbu $t8, 0xE($a0)
    lui $at, 0xFD48                      # 0xFD480000
    sra $t7, $t8, 1
    addiu $t9, $t7, -0x1
    andi $t6, $t9, 0xFFF
    or $t8, $t6, $at
    sw $t8, 0x0($v0)
    lw $t7, 0x8($a0)
    lui $t5, 0x8000                      # 0x80000000
    addu $t9, $t7, $t4
    addu $t6, $t9, $t5
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF548                      # 0xF5480000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t7, 0xE($a0)
    addiu $a0, $a0, 0x8
    addiu $t9, $t7, 0x1
    sra $t6, $t9, 1
    addiu $t8, $t6, 0x7
    sra $t7, $t8, 3
    andi $t9, $t7, 0x1FF
    sll $t6, $t9, 9
    lui $t7, 0x708                       # 0x07080200
    ori $t7, $t7, 0x200
    or $t8, $t6, $at
    sw $t8, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF400                      # 0xF4000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t7, 0x0($v0)
    lbu $t9, 0x6($a0)
    lui $at, 0x700                       # 0x07000000
    sll $t6, $t9, 1
    andi $t8, $t6, 0xFFF
    lbu $t6, 0x7($a0)
    sll $t7, $t8, 12
    or $t9, $t7, $at
    sll $t8, $t6, 2
    andi $t7, $t8, 0xFFF
    or $t6, $t9, $t7
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lbu $t6, 0x6($a0)
    nop
    addiu $t8, $t6, 0x1
    sra $t9, $t8, 1
    addiu $t7, $t9, 0x7
    sra $t6, $t7, 3
    andi $t8, $t6, 0x1FF
    sll $t9, $t8, 9
    lui $t6, 0x8                         # 0x00080200
    ori $t6, $t6, 0x200
    or $t7, $t9, $at
    sw $t7, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF200                      # 0xF2000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    lbu $t7, 0x6($a0)
    move $t3, $v0
    sll $t6, $t7, 2
    lbu $t7, 0x7($a0)
    andi $t8, $t6, 0xFFF
    sll $t9, $t8, 12
    sll $t6, $t7, 2
    andi $t8, $t6, 0xFFF
    or $t7, $t9, $t8
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lhu $t8, 0x4($a0)
    lw $t6, 0x8C($sp)
    sll $t7, $t8, 5
    addu $t9, $t7, $t6
    addu $t8, $t9, $t5
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE800                      # 0xE8000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x0($v0)
    sw $zero, 0x4($v0)
    move $a2, $v0
    lw $v0, 0x0($v1)
    lui $t8, 0xF500                      # 0xF5000100
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0x100
    lui $t7, 0x700                       # 0x07000000
    sw $t7, 0x4($v0)
    sw $t8, 0x0($v0)
    move $a3, $v0
    lw $v0, 0x0($v1)
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    sw $zero, 0x4($v0)
    move $t0, $v0
    lw $v0, 0x0($v1)
    lui $t6, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0xC000
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t6, 0x4($v0)
    move $t1, $v0
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t8, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $t6, 0x80($sp)
    move $t2, $v0
    lw $v0, 0x0($v1)
    andi $t9, $t6, 0xFFF
    lw $t6, 0x7C($sp)
    sll $t8, $t9, 12
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $at, 0xE400                      # 0xE4000000
    or $t7, $t8, $at
    andi $t9, $t6, 0xFFF
    or $t8, $t7, $t9
    andi $t6, $s0, 0xFFF
    sll $t7, $t6, 12
    andi $t9, $s1, 0xFFF
    sw $t8, 0x0($v0)
    or $t8, $t7, $t9
    sw $t8, 0x4($v0)
    move $t4, $v0
    lw $v0, 0x0($v1)
    lui $t7, 0xB400                      # 0xB4000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t7, 0x74($sp)
    lw $t8, 0x78($sp)
    andi $t9, $t7, 0xFFFF
    sll $t6, $t8, 16
    or $t8, $t6, $t9
    sw $t8, 0x4($v0)
    move $a0, $v0
    lw $v0, 0x0($v1)
    lui $t6, 0xB300                      # 0xB3000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t9, 0x20($sp)
    ori $t8, $zero, 0x8000
    div $zero, $t8, $t9
    lw $t7, 0x1C($sp)
    ori $t6, $zero, 0x8000
    move $a1, $v0
    bne $t9, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $t9, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 12f
     nop
    break 6
12:
    mflo $t8
    sll $t9, $t8, 16
    nop
    div $zero, $t6, $t7
    bne $t7, $zero, 13f
     nop
    break 7
13:
    li $at, -0x1
    bne $t7, $at, 14f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 14f
     nop
    break 6
14:
    mflo $t8
    andi $t6, $t8, 0xFFFF
    andi $t7, $t6, 0xFFFF
    or $t8, $t9, $t7
    sw $t8, 0x4($a1)
15:
    lw $s0, 0x8($sp)
    lw $s1, 0xC($sp)
    jr $ra
     addiu $sp, $sp, 0x98

# @routine 80010BCC SheetSpriteDrawFine
# WHAT IT DOES: Draws a sprite at any size with finer scales. Nothing is known
#   to reach it.
# HOW: As SheetSpriteDraw, but 0x1000 is the sprite's own size, the palette is its
#   own, and 0x80000000 is added to the sheet's addresses.
# Entry: the place, the sheet, the sprite, the two scales, the flip.
# Exit: nothing.
.section .text.SheetSpriteDrawFine, "ax", @progbits
.globl SheetSpriteDrawFine
SheetSpriteDrawFine:
    addiu $sp, $sp, -0x88
    sw $a0, 0x88($sp)
    sw $a1, 0x8C($sp)
    sw $a2, 0x90($sp)
    sw $a3, 0x94($sp)
    lw $t8, 0x4($a2)
    andi $t6, $a3, 0xFFFF
    lhu $t1, 0x9A($sp)
    move $a3, $t6
    sll $t9, $t8, 3
    addu $t6, $t9, $a2
    ori $at, $zero, 0xF001
    addiu $t8, $t6, 0x8
    slt $at, $t1, $at
    beq $at, $zero, 21f
     sw $t8, 0x7C($sp)
    slti $at, $t1, 0x10
    bne $at, $zero, 21f
     nop
    lhu $a2, 0x9E($sp)
    ori $at, $zero, 0xE801
    slt $at, $a2, $at
    beq $at, $zero, 21f
     slti $at, $a2, 0x10
    bne $at, $zero, 21f
     li $t3, -0x1
    lbu $t9, 0xA3($sp)
    lui $a0, %hi(view_middle_x)
    andi $v1, $t9, 0x3
    lui $t9, %hi(tile_turns)
    addiu $t9, $t9, %lo(tile_turns)
    sll $t8, $v1, 2
    addu $v0, $t8, $t9
    lh $t7, 0x0($v0)
    lh $t6, 0x2($v0)
    lw $t8, 0x90($sp)
    sll $t9, $a3, 3
    sh $t7, 0x5A($sp)
    sh $t6, 0x58($sp)
    addu $t2, $t8, $t9
    lbu $t0, 0xE($t2)
    lh $t7, 0x8A($sp)
    multu $t1, $t0
    lh $a0, %lo(view_middle_x)($a0)
    lui $a1, %hi(view_middle_y)
    lh $a1, %lo(view_middle_y)($a1)
    lh $t9, 0x8E($sp)
    addu $t6, $t7, $a0
    addu $t7, $t9, $a1
    sll $t8, $t6, 2
    sll $t6, $t7, 2
    lbu $t4, 0xF($t2)
    sw $t8, 0x78($sp)
    sw $t4, 0x64($sp)
    mflo $t9
    sll $t7, $t9, 2
    move $t5, $t0
    addiu $t2, $t2, 0x8
    sw $t6, 0x74($sp)
    bgez $t7, 1f
     sra $t9, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t9, $at, 12
1:
    addu $t7, $t9, $t8
    lw $t9, 0x64($sp)
    sw $t7, 0x70($sp)
    multu $a2, $t9
    move $t5, $zero
    sw $zero, 0x64($sp)
    lui $v0, %hi(view_height)
    lui $v1, %hi(view_width)
    mflo $t8
    sll $t7, $t8, 2
    bgez $t7, 2f
     sra $t9, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t9, $at, 12
2:
    lh $t7, 0x5A($sp)
    addu $t8, $t9, $t6
    bne $t7, $t3, 3f
     sw $t8, 0x6C($sp)
    addiu $t5, $t0, -0x1
    sll $t9, $t5, 5
    move $t5, $t9
3:
    lh $t6, 0x58($sp)
    sw $a2, 0x4($sp)
    bne $t6, $t3, 4f
     sw $t1, 0x8($sp)
    addiu $t8, $t4, -0x1
    sll $t7, $t8, 5
    sw $t7, 0x64($sp)
    sw $a2, 0x4($sp)
    sw $t1, 0x8($sp)
4:
    lh $v0, %lo(view_height)($v0)
    lh $v1, %lo(view_width)($v1)
    bgez $v0, 5f
     sra $t9, $v0, 1
    addiu $at, $v0, 0x1
    sra $t9, $at, 1
5:
    subu $t6, $a1, $t9
    sll $t8, $t6, 18
    sra $t7, $t8, 16
    move $v0, $t9
    addu $t1, $a1, $t9
    move $a3, $t7
    sll $t9, $t1, 2
    sll $t6, $t9, 16
    sra $t8, $t6, 16
    move $t1, $t8
    bgez $v1, 6f
     sra $t7, $v1, 1
    addiu $at, $v1, 0x1
    sra $t7, $at, 1
6:
    subu $t9, $a0, $t7
    move $v1, $t7
    addu $t3, $a0, $t7
    sll $t6, $t9, 18
    move $t7, $t3
    lw $t8, 0x78($sp)
    sll $t9, $t7, 18
    sra $t3, $t9, 16
    slt $at, $t8, $t3
    beq $at, $zero, 21f
     sra $a2, $t6, 16
    lw $v0, 0x74($sp)
    lw $a0, 0x70($sp)
    slt $at, $v0, $t1
    beq $at, $zero, 21f
     slt $at, $a0, $a2
    bne $at, $zero, 21f
     nop
    lw $a1, 0x6C($sp)
    lw $t7, 0x78($sp)
    slt $at, $a1, $a3
    bne $at, $zero, 21f
     slt $at, $t7, $a2
    beq $at, $zero, 10f
     subu $t9, $a2, $t7
    lw $t7, 0x8($sp)
    sll $t6, $t9, 3
    sll $t8, $t6, 12
    div $zero, $t8, $t7
    lh $t9, 0x5A($sp)
    bne $t7, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $t7, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 8f
     nop
    break 6
8:
    li $at, -0x1
    addiu $t6, $t0, -0x1
    sll $t8, $t6, 5
    mflo $v1
    move $t5, $v1
    bne $t9, $at, 9f
     nop
    subu $t5, $t8, $v1
9:
    sw $a2, 0x78($sp)
10:
    slt $at, $v0, $a3
    beq $at, $zero, 14f
     subu $t7, $a3, $v0
    lw $t8, 0x4($sp)
    sll $t9, $t7, 3
    sll $t6, $t9, 12
    div $zero, $t6, $t8
    lh $t7, 0x58($sp)
    bne $t8, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $t8, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 12f
     nop
    break 6
12:
    addiu $t9, $t4, -0x1
    sll $t6, $t9, 5
    li $at, -0x1
    mflo $v1
    sw $v1, 0x64($sp)
    bne $t7, $at, 13f
     subu $t8, $t6, $v1
    sw $t8, 0x64($sp)
13:
    sw $a3, 0x74($sp)
14:
    slt $at, $a0, $t3
    bne $at, $zero, 15f
     lui $v1, %hi(gfx_next)
    addiu $t7, $t3, -0x4
    sw $t7, 0x70($sp)
15:
    slt $at, $a1, $t1
    bne $at, $zero, 16f
     addiu $v1, $v1, %lo(gfx_next)
    addiu $t9, $t1, -0x4
    sw $t9, 0x6C($sp)
16:
    lw $v0, 0x0($v1)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lbu $t8, 0x6($t2)
    nop
    sra $t7, $t8, 1
    addiu $t9, $t7, -0x1
    andi $t6, $t9, 0xFFF
    or $t8, $t6, $at
    sw $t8, 0x0($v0)
    lw $t9, 0x90($sp)
    lw $t7, 0x0($t2)
    lui $at, 0x8000                      # 0x80000000
    addu $t6, $t7, $t9
    addu $t8, $t6, $at
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF548                      # 0xF5480000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lbu $t9, 0x6($t2)
    nop
    addiu $t6, $t9, 0x1
    sra $t8, $t6, 1
    addiu $t7, $t8, 0x7
    sra $t9, $t7, 3
    andi $t6, $t9, 0x1FF
    sll $t8, $t6, 9
    lui $t9, 0x708                       # 0x07080200
    ori $t9, $t9, 0x200
    or $t7, $t8, $at
    sw $t7, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t8, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF400                      # 0xF4000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t9, 0x0($v0)
    lbu $t6, 0x6($t2)
    lui $at, 0x700                       # 0x07000000
    sll $t8, $t6, 1
    andi $t7, $t8, 0xFFF
    lbu $t8, 0x7($t2)
    sll $t9, $t7, 12
    or $t6, $t9, $at
    sll $t7, $t8, 2
    andi $t9, $t7, 0xFFF
    or $t8, $t6, $t9
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lbu $t8, 0x6($t2)
    nop
    addiu $t7, $t8, 0x1
    sra $t6, $t7, 1
    addiu $t9, $t6, 0x7
    sra $t8, $t9, 3
    andi $t7, $t8, 0x1FF
    sll $t6, $t7, 9
    lui $t8, 0x8                         # 0x00080200
    ori $t8, $t8, 0x200
    or $t9, $t6, $at
    sw $t9, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF200                      # 0xF2000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x0($v0)
    lbu $t9, 0x6($t2)
    move $t3, $v0
    sll $t8, $t9, 2
    lbu $t9, 0x7($t2)
    andi $t7, $t8, 0xFFF
    sll $t6, $t7, 12
    sll $t8, $t9, 2
    andi $t7, $t8, 0xFFF
    or $t9, $t6, $t7
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD10                      # 0xFD100000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t6, 0x0($v0)
    lhu $t7, 0x4($t2)
    lw $t8, 0x7C($sp)
    sll $t9, $t7, 5
    lui $at, 0x8000                      # 0x80000000
    addu $t6, $t9, $t8
    addu $t7, $t6, $at
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE800                      # 0xE8000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t8, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF500                      # 0xF5000100
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0x100
    lui $t9, 0x700                       # 0x07000000
    sw $t9, 0x4($v0)
    sw $t7, 0x0($v0)
    move $a2, $v0
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t6, 0x0($v0)
    sw $zero, 0x4($v0)
    move $a3, $v0
    lw $v0, 0x0($v1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0xC000
    lui $t9, 0xF000                      # 0xF0000000
    sw $t9, 0x0($v0)
    sw $t8, 0x4($v0)
    move $t0, $v0
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t7, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $t8, 0x70($sp)
    move $t1, $v0
    lw $v0, 0x0($v1)
    andi $t6, $t8, 0xFFF
    lw $t8, 0x6C($sp)
    sll $t7, $t6, 12
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $at, 0xE400                      # 0xE4000000
    or $t9, $t7, $at
    andi $t6, $t8, 0xFFF
    or $t7, $t9, $t6
    sw $t7, 0x0($v0)
    lw $t8, 0x78($sp)
    lw $t7, 0x74($sp)
    andi $t9, $t8, 0xFFF
    sll $t6, $t9, 12
    andi $t8, $t7, 0xFFF
    or $t9, $t6, $t8
    sw $t9, 0x4($v0)
    move $t4, $v0
    lw $v0, 0x0($v1)
    lui $t6, 0xB400                      # 0xB4000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t7, 0x64($sp)
    move $t8, $t5
    sll $t9, $t8, 16
    andi $t6, $t7, 0xFFFF
    or $t8, $t9, $t6
    sw $t8, 0x4($v0)
    move $a0, $v0
    lw $v0, 0x0($v1)
    lui $t9, 0xB300                      # 0xB3000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t9, 0x0($v0)
    lw $t6, 0x8($sp)
    lui $t8, 0x40                        # 0x00400000
    div $zero, $t8, $t6
    move $a1, $v0
    bne $t6, $zero, 17f
     nop
    break 7
17:
    li $at, -0x1
    bne $t6, $at, 18f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 18f
     nop
    break 6
18:
    lh $t8, 0x5A($sp)
    lw $t6, 0x4($sp)
    mflo $t7
    andi $t9, $t7, 0xFFFF
    lui $t7, 0x40                        # 0x00400000
    multu $t9, $t8
    mflo $t9
    sll $t8, $t9, 16
    nop
    div $zero, $t7, $t6
    bne $t6, $zero, 19f
     nop
    break 7
19:
    li $at, -0x1
    bne $t6, $at, 20f
     lui $at, 0x8000                      # 0x80000000
    bne $t7, $at, 20f
     nop
    break 6
20:
    lh $t6, 0x58($sp)
    mflo $t9
    andi $t7, $t9, 0xFFFF
    nop
    multu $t7, $t6
    mflo $t9
    andi $t7, $t9, 0xFFFF
    andi $t6, $t7, 0xFFFF
    or $t9, $t8, $t6
    sw $t9, 0x4($a1)
21:
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 80011264 SheetSpriteDrawFull
# WHAT IT DOES: Draws a sprite of 256 colours at its own size, cut to the view.
# HOW: SheetSpriteDrawFullInWindow with half the view on each side.
# Entry: the place, the sheet, the sprite, a flip that is not used, the light,
#   0x100 for full. Exit: nothing.
.section .text.SheetSpriteDrawFull, "ax", @progbits
.globl SheetSpriteDrawFull
SheetSpriteDrawFull:
    addiu $sp, $sp, -0x28
    lui $t3, %hi(view_width)
    lh $t3, %lo(view_width)($t3)
    lui $t5, %hi(view_height)
    lh $t5, %lo(view_height)($t5)
    sll $t6, $a0, 16
    sra $t7, $t6, 16
    lhu $t1, 0x3A($sp)
    lhu $t2, 0x3E($sp)
    sll $t8, $a1, 16
    sra $t9, $t8, 16
    sw $ra, 0x24($sp)
    sw $a0, 0x28($sp)
    sw $a1, 0x2C($sp)
    sw $a3, 0x34($sp)
    andi $t0, $a3, 0xFFFF
    move $a3, $t0
    move $a1, $t9
    move $a0, $t7
    sw $t1, 0x10($sp)
    sw $t2, 0x14($sp)
    bgez $t3, 1f
     sra $t4, $t3, 1
    addiu $at, $t3, 0x1
    sra $t4, $at, 1
1:
    sw $t4, 0x18($sp)
    bgez $t5, 2f
     sra $t6, $t5, 1
    addiu $at, $t5, 0x1
    sra $t6, $at, 1
2:
    jal SheetSpriteDrawFullInWindow
     sw $t6, 0x1C($sp)
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 800112F4 SheetSpriteDrawFullInWindow
# WHAT IT DOES: Draws a sprite of 256 colours at its own size with light on it,
#   cut to a window round the view's middle.
# HOW: Works in whole dots until the rectangle is written. The window is held
#   inside the view. The palettes are counted in steps of 16 colours, so a
#   sprite's 256 take up sixteen numbers.
# Entry: as SheetSpriteDrawFull, and the window's half width and half height.
# Exit: nothing.
.section .text.SheetSpriteDrawFullInWindow, "ax", @progbits
.globl SheetSpriteDrawFullInWindow
SheetSpriteDrawFullInWindow:
    addiu $sp, $sp, -0x50
    sw $a0, 0x50($sp)
    sw $a1, 0x54($sp)
    sw $a3, 0x5C($sp)
    sll $t6, $a0, 16
    lw $t7, 0x4($a2)
    sra $a0, $t6, 16
    sll $t8, $a1, 16
    sra $a1, $t8, 16
    andi $t6, $a3, 0xFFFF
    move $a3, $t6
    sll $t8, $t7, 3
    addu $t9, $t8, $a2
    addiu $t6, $t9, 0x8
    sll $t7, $a3, 3
    lui $v0, %hi(view_middle_x)
    lh $v0, %lo(view_middle_x)($v0)
    sw $t6, 0x44($sp)
    addu $t3, $a2, $t7
    lbu $t8, 0xE($t3)
    lui $v1, %hi(view_middle_y)
    lh $v1, %lo(view_middle_y)($v1)
    addu $t5, $a0, $v0
    addu $t7, $t5, $t8
    sw $t7, 0x24($sp)
    addu $t9, $a1, $v1
    sw $t9, 0x28($sp)
    sw $t8, 0x1C($sp)
    lbu $t8, 0xF($t3)
    lh $t7, 0x6A($sp)
    addu $t6, $t8, $t9
    subu $t2, $v0, $t7
    sll $t8, $t2, 16
    sra $t2, $t8, 16
    lh $t8, 0x6E($sp)
    sw $t6, 0x20($sp)
    lui $t0, %hi(view_width)
    subu $t4, $v1, $t8
    lh $t0, %lo(view_width)($t0)
    sll $t9, $t4, 16
    addu $t6, $v0, $t7
    sra $t7, $t9, 16
    sh $t6, 0x6($sp)
    addu $t6, $v1, $t8
    addiu $t3, $t3, 0x8
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $t4, $t7
    sh $t6, 0x4($sp)
    bgez $t0, 1f
     sra $t9, $t0, 1
    addiu $at, $t0, 0x1
    sra $t9, $at, 1
1:
    subu $t1, $v0, $t9
    slt $at, $t2, $t1
    move $t0, $t9
    beq $at, $zero, 2f
     sw $a2, 0x58($sp)
    sll $t2, $t1, 16
    sra $t7, $t2, 16
    move $t2, $t7
2:
    lh $a1, 0x6($sp)
    addu $a0, $v0, $t0
    lh $a2, 0x4($sp)
    slt $at, $a0, $a1
    beq $at, $zero, 3f
     lui $v0, %hi(view_height)
    sll $a1, $a0, 16
    sra $t8, $a1, 16
    move $a1, $t8
3:
    lh $v0, %lo(view_height)($v0)
    nop
    bgez $v0, 4f
     sra $t6, $v0, 1
    addiu $at, $v0, 0x1
    sra $t6, $at, 1
4:
    subu $a0, $v1, $t6
    slt $at, $t4, $a0
    beq $at, $zero, 5f
     move $v0, $t6
    sll $t4, $a0, 16
    sra $t9, $t4, 16
    move $t4, $t9
5:
    addu $a0, $v1, $v0
    slt $at, $a0, $a2
    beq $at, $zero, 6f
     slt $at, $t5, $a1
    sll $a2, $a0, 16
    sra $t7, $a2, 16
    move $a2, $t7
    slt $at, $t5, $a1
6:
    beq $at, $zero, 12f
     nop
    lw $v0, 0x28($sp)
    lw $t8, 0x24($sp)
    slt $at, $v0, $a2
    beq $at, $zero, 12f
     slt $at, $t8, $t2
    bne $at, $zero, 12f
     nop
    lw $t6, 0x20($sp)
    lui $v1, %hi(gfx_next)
    slt $at, $t6, $t4
    bne $at, $zero, 12f
     addiu $v1, $v1, %lo(gfx_next)
    slt $at, $t5, $t2
    beq $at, $zero, 7f
     subu $t9, $t2, $t5
    sw $t9, 0x1C($sp)
    move $t5, $t2
7:
    slt $at, $v0, $t4
    beq $at, $zero, 8f
     subu $t7, $t4, $v0
    sw $t7, 0x18($sp)
    move $v0, $t4
8:
    lw $t8, 0x24($sp)
    addiu $t6, $a1, -0x1
    slt $at, $t8, $a1
    bne $at, $zero, 9f
     addiu $t7, $a2, -0x1
    sw $t6, 0x24($sp)
9:
    lw $t9, 0x20($sp)
    sw $v0, 0x28($sp)
    slt $at, $t9, $a2
    bne $at, $zero, 10f
     nop
    sw $t7, 0x20($sp)
    sw $v0, 0x28($sp)
10:
    lw $v0, 0x0($v1)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t6, 0x6($t3)
    lui $t4, 0xF548                      # 0xF5480000
    addiu $t9, $t6, -0x1
    andi $t7, $t9, 0xFFF
    or $t8, $t7, $at
    sw $t8, 0x0($v0)
    lw $t9, 0x58($sp)
    lw $t6, 0x0($t3)
    lui $at, 0x700                       # 0x07000000
    addu $t7, $t6, $t9
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t6, 0x6($t3)
    nop
    addiu $t9, $t6, 0x8
    sra $t7, $t9, 3
    andi $t8, $t7, 0x1FF
    sll $t6, $t8, 9
    lui $t7, 0x708                       # 0x07080200
    ori $t7, $t7, 0x200
    or $t9, $t6, $t4
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF400                      # 0xF4000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lbu $t8, 0x6($t3)
    nop
    sll $t6, $t8, 2
    andi $t9, $t6, 0xFFF
    lbu $t6, 0x7($t3)
    sll $t7, $t9, 12
    or $t8, $t7, $at
    sll $t9, $t6, 2
    andi $t7, $t9, 0xFFF
    or $t6, $t8, $t7
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    li $at, 0x100
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lbu $t6, 0x6($t3)
    nop
    addiu $t9, $t6, 0x8
    sra $t8, $t9, 3
    andi $t7, $t8, 0x1FF
    sll $t6, $t7, 9
    lui $t8, 0x8                         # 0x00080200
    ori $t8, $t8, 0x200
    or $t9, $t6, $t4
    sw $t9, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF200                      # 0xF2000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x0($v0)
    lbu $t9, 0x6($t3)
    lhu $t0, 0x66($sp)
    sll $t8, $t9, 2
    lbu $t9, 0x7($t3)
    andi $t7, $t8, 0xFFF
    sll $t6, $t7, 12
    sll $t8, $t9, 2
    andi $t7, $t8, 0xFFF
    or $t9, $t6, $t7
    sw $t9, 0x4($v0)
    beq $t0, $at, 11f
     move $t4, $t0
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFF2F                      # 0xFF2FFFFF
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t9, 0xFC11                      # 0xFC119623
    ori $t9, $t9, 0x9623
    ori $t8, $t8, 0xFFFF
    sw $t8, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    andi $a0, $t0, 0xFF
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t7, 0xFA00                      # 0xFA000000
    sll $t9, $a0, 24
    sll $t8, $a0, 16
    sw $t7, 0x0($v0)
    sll $t7, $a0, 8
    or $t6, $t9, $t8
    or $t9, $t6, $t7
    ori $t8, $t9, 0xFF
    sw $t8, 0x4($v0)
11:
    lw $v0, 0x0($v1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t7, 0x0($v0)
    lhu $t9, 0x4($t3)
    lw $t6, 0x44($sp)
    sll $t8, $t9, 5
    addu $t7, $t8, $t6
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE800                      # 0xE8000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF500                      # 0xF5000100
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0x100
    lui $t9, 0x700                       # 0x07000000
    sw $t9, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x73F                       # 0x073FC000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0xC000
    lui $t9, 0xF000                      # 0xF0000000
    sw $t9, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $t8, 0x24($sp)
    lw $v0, 0x0($v1)
    sll $t6, $t8, 2
    andi $t7, $t6, 0xFFF
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lw $t6, 0x20($sp)
    sll $t9, $t7, 12
    lui $at, 0xE400                      # 0xE4000000
    or $t8, $t9, $at
    sll $t7, $t6, 2
    andi $t9, $t7, 0xFFF
    or $t6, $t8, $t9
    sll $t7, $t5, 2
    sw $t6, 0x0($v0)
    lw $t6, 0x28($sp)
    andi $t8, $t7, 0xFFF
    sll $t9, $t8, 12
    sll $t7, $t6, 2
    andi $t8, $t7, 0xFFF
    or $t6, $t9, $t8
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xB400                      # 0xB4000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t9, 0x0($v0)
    lw $t8, 0x18($sp)
    lw $t7, 0x1C($sp)
    sll $t6, $t8, 5
    sll $t9, $t7, 21
    andi $t7, $t6, 0xFFFF
    or $t8, $t9, $t7
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x400                       # 0x04000400
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0x400
    lui $t9, 0xB300                      # 0xB3000000
    li $at, 0x100
    sw $t9, 0x0($v0)
    beq $t4, $at, 12f
     sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, %hi(flat_dl)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t9, $t9, %lo(flat_dl)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
12:
    jr $ra
     addiu $sp, $sp, 0x50
