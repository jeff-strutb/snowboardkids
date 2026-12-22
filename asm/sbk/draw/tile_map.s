# The tiled pictures that lie behind the menus: a map of small tiles, drawn as
# far as its window lets it show, and wrapped round in both directions.

.set noreorder
.set noat
.set nomacro

# @routine 80011C18 MapViewerInit
# WHAT IT DOES: Starts the object that moves a tile map by hand. Nothing is
#   known to reach it.
# HOW: Goes on with MapViewerUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.MapViewerInit, "ax", @progbits
.globl MapViewerInit
MapViewerInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(MapViewerUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(MapViewerUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80011C3C MapViewerUpdate
# WHAT IT DOES: Moves the map with the yellow buttons and has it drawn.
# HOW: One step a frame, starting over past either end.
# Entry: the object. Exit: nothing.
.section .text.MapViewerUpdate, "ax", @progbits
.globl MapViewerUpdate
MapViewerUpdate:
    lui $v0, %hi(buttons_held)
    lw $v0, %lo(buttons_held)($v0)
    addiu $sp, $sp, -0x18
    andi $t6, $v0, 0x8
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a3, $a0
    lh $t7, 0x1A($a0)
    lui $v0, %hi(buttons_held)
    addiu $t8, $t7, 0x1
    sh $t8, 0x1A($a0)
    lw $v0, %lo(buttons_held)($v0)
    nop
1:
    andi $t9, $v0, 0x4
    beq $t9, $zero, 2f
     lui $a0, %hi(front_draw_list)
    lh $t0, 0x1A($a3)
    lui $v0, %hi(buttons_held)
    addiu $t1, $t0, -0x1
    sh $t1, 0x1A($a3)
    lw $v0, %lo(buttons_held)($v0)
    nop
2:
    andi $t2, $v0, 0x1
    beq $t2, $zero, 3f
     addiu $a0, $a0, %lo(front_draw_list)
    lh $t3, 0x18($a3)
    lui $v0, %hi(buttons_held)
    addiu $t4, $t3, 0x1
    sh $t4, 0x18($a3)
    lw $v0, %lo(buttons_held)($v0)
    nop
3:
    andi $t5, $v0, 0x2
    beq $t5, $zero, 4f
     lui $a1, %hi(MapViewerDraw)
    lh $t6, 0x18($a3)
    nop
    addiu $t7, $t6, -0x1
    sh $t7, 0x18($a3)
4:
    lh $v0, 0x18($a3)
    li $t8, 0x13F
    slti $at, $v0, 0x141
    bne $at, $zero, 5f
     addiu $a1, $a1, %lo(MapViewerDraw)
    sh $zero, 0x18($a3)
    lh $v0, 0x18($a3)
    nop
5:
    bgez $v0, 6f
     li $t9, 0x9BF
    sh $t8, 0x18($a3)
6:
    lh $v0, 0x1A($a3)
    nop
    slti $at, $v0, 0x9C1
    bne $at, $zero, 7f
     nop
    sh $zero, 0x1A($a3)
    lh $v0, 0x1A($a3)
    nop
7:
    bgez $v0, 8f
     nop
    sh $t9, 0x1A($a3)
8:
    jal DrawQueueAdd
     addiu $a2, $a3, 0x18
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80011D44 MapViewerDraw
# WHAT IT DOES: Draws the map that is moved by hand.
# HOW: Says that the map has no columns and no rows, by which TileMapDraw
#   divides.
# Entry: the map. Exit: nothing.
.section .text.MapViewerDraw, "ax", @progbits
.globl MapViewerDraw
MapViewerDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a1, $zero
    move $a2, $zero
    jal TileMapDraw
     move $a3, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80011D6C MapViewerNothing
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Returns.
# Entry: nothing. Exit: nothing.
.section .text.MapViewerNothing, "ax", @progbits
.globl MapViewerNothing
MapViewerNothing:
    jr $ra
     nop

# @routine 80011D74 TileMapDraw
# WHAT IT DOES: Draws a tile map in its window.
# HOW: The window is cut to the view, the place moving along when its top or
#   left is cut. Then row by row, from the tile that holds the place; the map
#   starts over at its last column and row. Each tile is a rectangle with its
#   own palette and picture loaded, cut at the window's edges, and mirrored
#   by a texture step of -1 from the far end. Tile 0 is not drawn.
# Entry: the map, 1 when its tiles have 256 colours and 0 for 16, the columns
#   and rows it starts over at. Exit: nothing.
.section .text.TileMapDraw, "ax", @progbits
.globl TileMapDraw
TileMapDraw:
    addiu $sp, $sp, -0x110
    sw $ra, 0x2C($sp)
    sw $fp, 0x28($sp)
    sw $s7, 0x24($sp)
    sw $s6, 0x20($sp)
    sw $s5, 0x1C($sp)
    sw $s4, 0x18($sp)
    sw $s3, 0x14($sp)
    sw $s2, 0x10($sp)
    sw $s1, 0xC($sp)
    sw $s0, 0x8($sp)
    sw $a1, 0x114($sp)
    sw $a2, 0x118($sp)
    sw $a3, 0x11C($sp)
    lw $t6, 0x18($a0)
    lui $t1, %hi(view_width)
    sw $t6, 0xD4($sp)
    lw $t7, 0x14($a0)
    lh $t1, %lo(view_width)($t1)
    sw $t7, 0xD0($sp)
    lw $t8, 0x1C($a0)
    subu $t0, $zero, $t1
    sw $t8, 0xC0($sp)
    lw $t9, 0x20($a0)
    move $s0, $a0
    sw $t9, 0xBC($sp)
    lh $v1, 0xC($a0)
    lh $t2, 0x0($a0)
    sll $v0, $v1, 16
    sra $t6, $v0, 16
    move $v0, $t6
    bgez $t0, 1f
     sra $t7, $t0, 1
    addiu $at, $t0, 0x1
    sra $t7, $at, 1
1:
    slt $at, $v0, $t7
    beq $at, $zero, 2f
     lui $a0, %hi(view_height)
    sll $v0, $t7, 16
    sra $t8, $v0, 16
    addu $t9, $t2, $t8
    subu $t2, $t9, $v1
    sll $t6, $t2, 16
    move $v0, $t8
    sra $t2, $t6, 16
2:
    lh $a2, 0xE($s0)
    lh $a0, %lo(view_height)($a0)
    sll $t0, $a2, 16
    subu $a1, $zero, $a0
    sra $t8, $t0, 16
    move $t0, $t8
    lh $t3, 0x2($s0)
    bgez $a1, 3f
     sra $t9, $a1, 1
    addiu $at, $a1, 0x1
    sra $t9, $at, 1
3:
    slt $at, $t0, $t9
    beq $at, $zero, 4f
     nop
    sll $t0, $t9, 16
    sra $t6, $t0, 16
    addu $t7, $t3, $t6
    subu $t3, $t7, $a2
    sll $t8, $t3, 16
    move $t0, $t6
    sra $t3, $t8, 16
4:
    lh $t6, 0x10($s0)
    nop
    addu $t4, $v1, $t6
    sll $t7, $t4, 16
    sra $t8, $t7, 16
    move $t4, $t8
    bgez $t1, 5f
     sra $a1, $t1, 1
    addiu $at, $t1, 0x1
    sra $a1, $at, 1
5:
    slt $at, $a1, $t4
    beq $at, $zero, 6f
     nop
    sll $t4, $a1, 16
    sra $t9, $t4, 16
    move $t4, $t9
6:
    lh $t6, 0x12($s0)
    nop
    addu $t1, $a2, $t6
    sll $t7, $t1, 16
    sra $t8, $t7, 16
    move $t1, $t8
    bgez $a0, 7f
     sra $v1, $a0, 1
    addiu $at, $a0, 0x1
    sra $v1, $at, 1
7:
    slt $at, $v1, $t1
    beq $at, $zero, 8f
     lui $a0, %hi(view_middle_y)
    sll $t1, $v1, 16
    sra $t9, $t1, 16
    move $t1, $t9
8:
    lui $v1, %hi(view_middle_x)
    lh $v1, %lo(view_middle_x)($v1)
    lh $a0, %lo(view_middle_y)($a0)
    addu $v0, $v0, $v1
    sll $t6, $v0, 16
    lh $a3, 0x4($s0)
    sra $v0, $t6, 16
    addu $t4, $t4, $v1
    addu $t0, $t0, $a0
    sll $t8, $t4, 16
    sll $t6, $t0, 16
    sra $t4, $t8, 16
    sra $t0, $t6, 16
    addu $t1, $t1, $a0
    addiu $t5, $a3, -0x1
    sll $t8, $t1, 16
    andi $t6, $t5, 0xFFFF
    li $at, 0x10
    sra $t1, $t8, 16
    bne $a3, $at, 9f
     move $t5, $t6
    li $a0, 0x4
    b 10f
     sh $v0, 0x106($sp)
9:
    li $a0, 0x5
    sh $v0, 0x106($sp)
10:
    lh $s4, 0x106($sp)
    and $s1, $t2, $t5
    subu $t7, $t4, $s4
    addu $t8, $t7, $t5
    addiu $t9, $t8, -0x1
    srav $a1, $t9, $a0
    subu $t7, $t1, $t0
    addu $t8, $t7, $t5
    sll $s3, $a1, 16
    addiu $t9, $t8, -0x1
    sra $t6, $s3, 16
    srav $a2, $t9, $a0
    move $s3, $t6
    sll $s2, $a2, 16
    sra $t6, $s2, 16
    move $v0, $t5
    move $v1, $a0
    beq $s1, $zero, 11f
     move $s2, $t6
    addiu $s3, $a1, 0x1
    sll $t8, $s3, 16
    sra $s3, $t8, 16
11:
    and $a0, $t3, $v0
    sh $t0, 0x104($sp)
    beq $a0, $zero, 12f
     sh $t4, 0x102($sp)
    addiu $s2, $a2, 0x1
    sll $t7, $s2, 16
    sra $s2, $t7, 16
    sh $t0, 0x104($sp)
    sh $t4, 0x102($sp)
12:
    lh $t9, 0x104($sp)
    srav $t8, $t3, $v1
    subu $s5, $t9, $a0
    lh $t9, 0x11E($sp)
    sll $t6, $s5, 16
    div $zero, $t8, $t9
    sra $t7, $t6, 16
    move $s5, $t7
    bne $t9, $zero, 13f
     nop
    break 7
13:
    li $at, -0x1
    bne $t9, $at, 14f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 14f
     nop
    break 6
14:
    lh $t8, 0x11A($sp)
    move $v0, $zero
    sh $t1, 0x100($sp)
    mfhi $t6
    sh $t6, 0xDC($sp)
    blez $s2, 37f
     srav $t7, $t2, $v1
    div $zero, $t7, $t8
    subu $t6, $s4, $s1
    bne $t8, $zero, 15f
     nop
    break 7
15:
    li $at, -0x1
    bne $t8, $at, 16f
     lui $at, 0x8000                      # 0x80000000
    bne $t7, $at, 16f
     nop
    break 6
16:
    sll $t7, $t6, 16
    sra $t8, $t7, 16
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    li $ra, -0x1
    mfhi $t9
    sw $t9, 0x44($sp)
    lh $t0, 0x6($s0)
    sh $s3, 0xFA($sp)
    sh $s2, 0xF8($sp)
    sw $t8, 0x34($sp)
    lw $t9, 0x44($sp)
17:
    lh $t6, 0xFA($sp)
    lh $t4, 0x36($sp)
    sh $zero, 0xF6($sp)
    blez $t6, 34f
     sh $t9, 0xDE($sp)
    sh $v0, 0xF4($sp)
    lh $t7, 0xDC($sp)
18:
    lh $t8, 0x8($s0)
    lh $t6, 0xDE($sp)
    multu $t7, $t8
    mflo $t9
    addu $t5, $t6, $t9
    sll $t7, $t5, 16
    lw $t6, 0xD4($sp)
    sra $t8, $t7, 16
    sll $t9, $t8, 1
    addu $t7, $t6, $t9
    lh $v0, 0x0($t7)
    lw $t8, 0xC0($sp)
    sll $t6, $v0, 2
    addu $a0, $t8, $t6
    lbu $s6, 0x2($a0)
    lh $t5, 0x0($a0)
    beq $v0, $zero, 31f
     lui $t6, %hi(tile_turns)
    lbu $t7, 0x3($a0)
    addiu $t6, $t6, %lo(tile_turns)
    sll $t8, $t7, 2
    addu $v0, $t8, $t6
    lh $s7, 0x0($v0)
    addu $s1, $t4, $a3
    addu $s2, $s5, $t0
    lh $fp, 0x2($v0)
    sll $t9, $s1, 16
    sll $t8, $s2, 16
    sh $t4, 0xEE($sp)
    sh $s5, 0xEC($sp)
    sra $s1, $t9, 16
    sra $s2, $t8, 16
    move $s3, $zero
    bne $s7, $ra, 19f
     move $s4, $zero
    addiu $s3, $a3, -0x1
    sll $t9, $s3, 16
    sra $s3, $t9, 16
19:
    lh $t9, 0x102($sp)
    bne $fp, $ra, 20f
     slt $at, $t4, $t9
    addiu $s4, $t0, -0x1
    sll $t8, $s4, 16
    sra $s4, $t8, 16
20:
    beq $at, $zero, 31f
     nop
    lh $t7, 0x100($sp)
    lh $t8, 0x106($sp)
    slt $at, $s5, $t7
    beq $at, $zero, 31f
     nop
    slt $at, $s1, $t8
    bne $at, $zero, 31f
     nop
    lh $t6, 0x104($sp)
    nop
    slt $at, $s2, $t6
    bne $at, $zero, 31f
     nop
    lbu $a0, 0x117($sp)
    slt $at, $t4, $t8
    beq $at, $zero, 22f
     subu $v0, $t8, $t4
    sll $s3, $v0, 16
    sra $t9, $s3, 16
    bne $s7, $ra, 21f
     move $s3, $t9
    subu $s3, $a3, $v0
    addiu $s3, $s3, -0x1
    sll $t8, $s3, 16
    sra $s3, $t8, 16
21:
    lh $t7, 0x106($sp)
    nop
    sh $t7, 0xEE($sp)
22:
    lh $t6, 0x104($sp)
    lh $t9, 0x104($sp)
    slt $at, $s5, $t6
    beq $at, $zero, 24f
     subu $v0, $t6, $s5
    sll $s4, $v0, 16
    sra $t8, $s4, 16
    bne $fp, $ra, 23f
     move $s4, $t8
    subu $s4, $t0, $v0
    addiu $s4, $s4, -0x1
    sll $t6, $s4, 16
    sra $s4, $t6, 16
23:
    sh $t9, 0xEC($sp)
24:
    lh $t7, 0x102($sp)
    lh $t9, 0x100($sp)
    slt $at, $s1, $t7
    bne $at, $zero, 25f
     slt $at, $s2, $t9
    addiu $s1, $t7, -0x1
    sll $t6, $s1, 16
    sra $s1, $t6, 16
    slt $at, $s2, $t9
25:
    bne $at, $zero, 26f
     nop
    addiu $s2, $t9, -0x1
    sll $t7, $s2, 16
    sra $s2, $t7, 16
26:
    bne $a0, $zero, 28f
     lui $t9, 0xFD10                      # 0xFD100000
    lw $a0, 0x0($v1)
    sll $t7, $s6, 5
    addiu $t8, $a0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($a0)
    lw $t6, 0xBC($sp)
    andi $t3, $s6, 0xF
    addu $t8, $t7, $t6
    sw $t8, 0x4($a0)
    lw $a1, 0x0($v1)
    lui $t7, 0xE800                      # 0xE8000000
    addiu $t9, $a1, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($a1)
    sw $t7, 0x0($a1)
    lw $a2, 0x0($v1)
    sll $t8, $t3, 4
    addiu $t6, $a2, 0x8
    sw $t6, 0x0($v1)
    addiu $t9, $t8, 0x100
    andi $t7, $t9, 0x1FF
    lui $at, 0xF500                      # 0xF5000000
    or $t6, $t7, $at
    lui $t8, 0x700                       # 0x07000000
    sw $t8, 0x4($a2)
    sw $t6, 0x0($a2)
    lw $a3, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t9, $a3, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($a3)
    sw $t7, 0x0($a3)
    lw $t0, 0x0($v1)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t6, $t0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0xC000
    lui $t8, 0xF000                      # 0xF0000000
    sw $t8, 0x0($t0)
    sw $t9, 0x4($t0)
    lw $t1, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t7, $t1, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($t1)
    sw $t6, 0x0($t1)
    lw $v0, 0x0($v1)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lh $t9, 0x4($s0)
    move $t2, $v0
    sra $t7, $t9, 1
    addiu $t6, $t7, -0x1
    andi $t8, $t6, 0xFFF
    or $t9, $t8, $at
    sw $t9, 0x0($v0)
    lh $t6, 0x4($s0)
    addiu $t7, $t5, -0x1
    multu $t7, $t6
    lh $t9, 0x6($s0)
    mflo $t8
    nop
    nop
    multu $t8, $t9
    lw $t9, 0xD0($sp)
    mflo $t7
    bgez $t7, 27f
     sra $t6, $t7, 2
    addiu $at, $t7, 0x3
    sra $t6, $at, 2
27:
    sll $t8, $t6, 1
    addu $t7, $t8, $t9
    sw $t7, 0x4($t2)
    lw $v0, 0x0($v1)
    lui $at, 0xF548                      # 0xF5480000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lh $t8, 0x4($s0)
    nop
    addiu $t9, $t8, 0x1
    sra $t7, $t9, 1
    addiu $t6, $t7, 0x7
    sra $t8, $t6, 3
    andi $t9, $t8, 0x1FF
    sll $t7, $t9, 9
    lui $t8, 0x708                       # 0x07080200
    ori $t8, $t8, 0x200
    or $t6, $t7, $at
    sw $t6, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF400                      # 0xF4000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t8, 0x0($v0)
    lh $t9, 0x4($s0)
    lui $at, 0x700                       # 0x07000000
    sll $t7, $t9, 1
    andi $t6, $t7, 0xFFF
    lh $t7, 0x6($s0)
    sll $t8, $t6, 12
    or $t9, $t8, $at
    sll $t6, $t7, 2
    andi $t8, $t6, 0xFFF
    or $t7, $t9, $t8
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lh $t7, 0x4($s0)
    nop
    addiu $t6, $t7, 0x1
    sra $t9, $t6, 1
    addiu $t8, $t9, 0x7
    sra $t7, $t8, 3
    andi $t6, $t7, 0x1FF
    sll $t9, $t6, 9
    or $t8, $t9, $at
    lui $at, 0x8                         # 0x00080000
    sll $t7, $t3, 20
    or $t6, $t7, $at
    ori $t9, $t6, 0x200
    sw $t9, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $t1, 0x0($v1)
    lui $t7, 0xF200                      # 0xF2000000
    addiu $t8, $t1, 0x8
    sw $t8, 0x0($v1)
    sw $t7, 0x0($t1)
    lh $t6, 0x4($s0)
    nop
    sll $t9, $t6, 2
    lh $t6, 0x6($s0)
    andi $t8, $t9, 0xFFF
    sll $t7, $t8, 12
    sll $t9, $t6, 2
    andi $t8, $t9, 0xFFF
    or $t6, $t7, $t8
    b 30f
     sw $t6, 0x4($t1)
28:
    lw $a0, 0x0($v1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t9, $a0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($a0)
    lw $t6, 0xBC($sp)
    sll $t8, $s6, 5
    addu $t9, $t8, $t6
    sw $t9, 0x4($a0)
    lw $a1, 0x0($v1)
    lui $t8, 0xE800                      # 0xE8000000
    addiu $t7, $a1, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($a1)
    sw $t8, 0x0($a1)
    lw $a2, 0x0($v1)
    lui $t9, 0xF500                      # 0xF5000100
    addiu $t6, $a2, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x100
    lui $t7, 0x700                       # 0x07000000
    sw $t7, 0x4($a2)
    sw $t9, 0x0($a2)
    lw $a3, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $a3, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($a3)
    sw $t6, 0x0($a3)
    lw $t0, 0x0($v1)
    lui $t8, 0x73F                       # 0x073FC000
    addiu $t9, $t0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0xC000
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($t0)
    sw $t8, 0x4($t0)
    lw $t1, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t6, $t1, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($t1)
    sw $t9, 0x0($t1)
    lw $v0, 0x0($v1)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lh $t8, 0x4($s0)
    move $t2, $v0
    addiu $t6, $t8, -0x1
    andi $t9, $t6, 0xFFF
    or $t7, $t9, $at
    sw $t7, 0x0($v0)
    lh $t6, 0x4($s0)
    addiu $t8, $t5, -0x1
    multu $t8, $t6
    lh $t7, 0x6($s0)
    mflo $t9
    nop
    nop
    multu $t9, $t7
    lw $t7, 0xD0($sp)
    mflo $t8
    bgez $t8, 29f
     sra $t6, $t8, 1
    addiu $at, $t8, 0x1
    sra $t6, $at, 1
29:
    sll $t9, $t6, 1
    addu $t8, $t9, $t7
    sw $t8, 0x4($t2)
    lw $v0, 0x0($v1)
    lui $t2, 0xF548                      # 0xF5480000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lh $t9, 0x4($s0)
    lui $at, 0x700                       # 0x07000000
    addiu $t7, $t9, 0x8
    sra $t8, $t7, 3
    andi $t6, $t8, 0x1FF
    sll $t9, $t6, 9
    lui $t8, 0x708                       # 0x07080200
    ori $t8, $t8, 0x200
    or $t7, $t9, $t2
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF400                      # 0xF4000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lh $t6, 0x4($s0)
    nop
    sll $t9, $t6, 2
    andi $t7, $t9, 0xFFF
    lh $t9, 0x6($s0)
    sll $t8, $t7, 12
    or $t6, $t8, $at
    sll $t7, $t9, 2
    andi $t8, $t7, 0xFFF
    or $t9, $t6, $t8
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lh $t9, 0x4($s0)
    nop
    addiu $t7, $t9, 0x8
    sra $t6, $t7, 3
    andi $t8, $t6, 0x1FF
    sll $t9, $t8, 9
    lui $t6, 0x8                         # 0x00080200
    ori $t6, $t6, 0x200
    or $t7, $t9, $t2
    sw $t7, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $t1, 0x0($v1)
    lui $t9, 0xF200                      # 0xF2000000
    addiu $t8, $t1, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($t1)
    lh $t7, 0x4($s0)
    nop
    sll $t6, $t7, 2
    lh $t7, 0x6($s0)
    andi $t8, $t6, 0xFFF
    sll $t9, $t8, 12
    sll $t6, $t7, 2
    andi $t8, $t6, 0xFFF
    or $t7, $t9, $t8
    sw $t7, 0x4($t1)
30:
    lw $a0, 0x0($v1)
    sll $t9, $s1, 2
    andi $t8, $t9, 0xFFF
    sll $t7, $t8, 12
    addiu $t6, $a0, 0x8
    sw $t6, 0x0($v1)
    sll $t9, $s2, 2
    lui $at, 0xE400                      # 0xE4000000
    or $t6, $t7, $at
    andi $t8, $t9, 0xFFF
    or $t7, $t6, $t8
    sw $t7, 0x0($a0)
    lh $t9, 0xEE($sp)
    nop
    sll $t6, $t9, 2
    lh $t9, 0xEC($sp)
    andi $t8, $t6, 0xFFF
    sll $t7, $t8, 12
    sll $t6, $t9, 2
    andi $t8, $t6, 0xFFF
    or $t9, $t7, $t8
    sw $t9, 0x4($a0)
    lw $a1, 0x0($v1)
    lui $t7, 0xB400                      # 0xB4000000
    addiu $t6, $a1, 0x8
    sw $t6, 0x0($v1)
    sw $t7, 0x0($a1)
    sll $t7, $s4, 5
    andi $t8, $t7, 0xFFFF
    sll $t6, $s3, 21
    or $t9, $t6, $t8
    sw $t9, 0x4($a1)
    lw $a2, 0x0($v1)
    lui $t6, 0xB300                      # 0xB3000000
    addiu $t7, $a2, 0x8
    sw $t7, 0x0($v1)
    sll $t9, $fp, 10
    sw $t6, 0x0($a2)
    sll $t6, $s7, 26
    andi $t7, $t9, 0xFFFF
    or $t8, $t6, $t7
    sw $t8, 0x4($a2)
    lh $t0, 0x6($s0)
    lh $a3, 0x4($s0)
    nop
31:
    addu $t4, $t4, $a3
    sll $t9, $t4, 16
    lh $t7, 0xDE($sp)
    sra $t6, $t9, 16
    lh $t9, 0x11A($sp)
    addiu $t8, $t7, 0x1
    div $zero, $t8, $t9
    lh $v0, 0xF6($sp)
    move $t4, $t6
    bne $t9, $zero, 32f
     nop
    break 7
32:
    li $at, -0x1
    bne $t9, $at, 33f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 33f
     nop
    break 6
33:
    addiu $v0, $v0, 0x1
    lh $t9, 0xFA($sp)
    sll $t7, $v0, 16
    sra $t8, $t7, 16
    slt $at, $t8, $t9
    move $v0, $t8
    sh $t8, 0xF6($sp)
    mfhi $t6
    sh $t6, 0xDE($sp)
    bne $at, $zero, 18b
     lh $t7, 0xDC($sp)
    lh $v0, 0xF4($sp)
    nop
34:
    addu $s5, $s5, $t0
    sll $t6, $s5, 16
    lh $t8, 0xDC($sp)
    sra $t7, $t6, 16
    lh $t6, 0x11E($sp)
    addiu $t9, $t8, 0x1
    div $zero, $t9, $t6
    addiu $v0, $v0, 0x1
    sll $t8, $v0, 16
    move $s5, $t7
    bne $t6, $zero, 35f
     nop
    break 7
35:
    li $at, -0x1
    bne $t6, $at, 36f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 36f
     nop
    break 6
36:
    lh $t6, 0xF8($sp)
    sra $t9, $t8, 16
    slt $at, $t9, $t6
    move $v0, $t9
    mfhi $t7
    sh $t7, 0xDC($sp)
    bne $at, $zero, 17b
     lw $t9, 0x44($sp)
37:
    lw $ra, 0x2C($sp)
    lw $s0, 0x8($sp)
    lw $s1, 0xC($sp)
    lw $s2, 0x10($sp)
    lw $s3, 0x14($sp)
    lw $s4, 0x18($sp)
    lw $s5, 0x1C($sp)
    lw $s6, 0x20($sp)
    lw $s7, 0x24($sp)
    lw $fp, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x110
