# The eight triangles an item box flies into: each side cut from corner to
# corner.

.set noreorder
.set noat
.set nomacro

# @routine 8006935C BoxPieceDraw
# WHAT IT DOES: Draws one piece of a broken box.
# HOW: Two pieces share a side: the arg halved gives its four corners, the
#   lowest bit which half. The triangle is drawn from both faces.
# Entry: the object. Exit: nothing.
.section .text.BoxPieceDraw, "ax", @progbits
.globl BoxPieceDraw
BoxPieceDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x98
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x44($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x18
    beq $v0, $zero, 6f
     lw $ra, 0x1C($sp)
    lb $t8, 0x44($s0)
    addiu $a0, $sp, 0x74
    beq $t8, $zero, 2f
     nop
    lh $a1, 0x30($s0)
    lh $a2, 0x32($s0)
    lh $a3, 0x34($s0)
    jal TurnXYZ
     sb $zero, 0x44($s0)
    lw $t9, 0x18($s0)
    addiu $a0, $sp, 0x74
    sw $t9, 0x88($sp)
    lw $t6, 0x1C($s0)
    nop
    sw $t6, 0x8C($sp)
    lw $t7, 0x20($s0)
    jal MatrixMake
     sw $t7, 0x90($sp)
    sw $v0, 0x40($s0)
2:
    lw $t8, 0x40($s0)
    lui $v1, %hi(gfx_next)
    beq $t8, $zero, 5f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t6, %hi(flat_drawing_begin)
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t5, 0x600                       # 0x06000000
    addiu $t6, $t6, %lo(flat_drawing_begin)
    sw $t6, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD50                      # 0xFD500000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t9, 0x4C($s0)
    lui $t8, 0x708                       # 0x07080200
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0x200
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t7, 0xF550                      # 0xF5500000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $ra, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x70F                       # 0x070FF400
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t8, $t8, 0xF400
    lui $t7, 0xF300                      # 0xF3000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x8                         # 0x00080200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xF540                      # 0xF5400400
    ori $t8, $t8, 0x400
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x7                         # 0x0007C07C
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t8, $t8, 0xC07C
    lui $t7, 0xF200                      # 0xF2000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD10                      # 0xFD100000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t7, 0x48($s0)
    lui $t9, 0xE800                      # 0xE8000000
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF500                      # 0xF5000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x700                       # 0x07000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0x100
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0xC000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x102                       # 0x01020040
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x40
    sw $t8, 0x0($v0)
    lw $t9, 0x40($s0)
    lui $t7, 0x400                       # 0x0400103F
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0x103F
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t7, 0x0($v0)
    lhu $t8, 0x10($s0)
    lui $t9, %hi(item_box_corners)
    sra $t6, $t8, 1
    sll $t7, $t6, 6
    addiu $t8, $t7, 0x80
    addiu $t9, $t9, %lo(item_box_corners)
    addu $t6, $t8, $t9
    sw $t6, 0x4($v0)
    lhu $t7, 0x10($s0)
    li $t6, 0x604
    andi $t8, $t7, 0x1
    beq $t8, $zero, 3f
     lui $a2, 0xBF00                      # 0xBF000000
    lw $v0, 0x0($v1)
    lui $a2, 0xBF00                      # 0xBF000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v0)
    sw $a2, 0x0($v0)
    lw $v0, 0x0($v1)
    li $t8, 0x406
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v0)
    b 4f
     sw $a2, 0x0($v0)
3:
    lw $v0, 0x0($v1)
    li $t6, 0x402
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v0)
    sw $a2, 0x0($v0)
    lw $v0, 0x0($v1)
    li $t8, 0x204
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v0)
    sw $a2, 0x0($v0)
4:
    lw $v0, 0x0($v1)
    lui $t6, %hi(flat_drawing_end)
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    addiu $t6, $t6, %lo(flat_drawing_end)
    sw $t6, 0x4($v0)
    sw $t5, 0x0($v0)
5:
    lw $ra, 0x1C($sp)
6:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x98

# @routine 80069678 BoxPieceFly
# WHAT IT DOES: Moves a piece until its time is up.
# HOW: Adds the speed, the pull downward and the three spins.
# Entry: the object. Exit: nothing.
.section .text.BoxPieceFly, "ax", @progbits
.globl BoxPieceFly
BoxPieceFly:
    lui $v0, %hi(race_paused)
    addiu $v0, $v0, %lo(race_paused)
    lbu $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a2, $a0
    lh $t7, 0x3C($a0)
    nop
    addiu $t8, $t7, -0x1
    sh $t8, 0x3C($a0)
1:
    lh $t9, 0x3C($a2)
    lui $a0, %hi(scene_draw_list_5)
    beq $t9, $zero, 3f
     addiu $a0, $a0, %lo(scene_draw_list_5)
    lbu $t0, 0x0($v0)
    lui $at, 0xFFFF                      # 0xFFFF0000
    bne $t0, $zero, 2f
     lui $a1, %hi(BoxPieceDraw)
    lw $t1, 0x18($a2)
    lw $t2, 0x24($a2)
    lw $t6, 0x20($a2)
    lw $t7, 0x2C($a2)
    lw $v0, 0x28($a2)
    lw $t4, 0x1C($a2)
    addu $t3, $t1, $t2
    addu $t8, $t6, $t7
    sw $t3, 0x18($a2)
    addu $t5, $t4, $v0
    lh $t1, 0x36($a2)
    lh $t0, 0x30($a2)
    lh $t4, 0x38($a2)
    lh $t3, 0x32($a2)
    lh $t7, 0x3A($a2)
    lh $t6, 0x34($a2)
    sw $t5, 0x1C($a2)
    sw $t8, 0x20($a2)
    addu $t9, $v0, $at
    addu $t2, $t0, $t1
    addu $t5, $t3, $t4
    addu $t8, $t6, $t7
    sw $t9, 0x28($a2)
    sh $t2, 0x30($a2)
    sh $t5, 0x32($a2)
    sh $t8, 0x34($a2)
2:
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(BoxPieceDraw)
    b 4f
     lw $ra, 0x14($sp)
3:
    jal ObjectFree
     move $a0, $a2
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80069754 BoxPieceInit
# WHAT IT DOES: Starts a piece: ten frames, a random spin, its own speed.
# HOW: The speed comes from a table by the arg and is turned as the box was.
# Entry: the object. Exit: nothing.
.section .text.BoxPieceInit, "ax", @progbits
.globl BoxPieceInit
BoxPieceInit:
    addiu $sp, $sp, -0x48
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    li $t6, 0xA
    move $s0, $a0
    jal RandomDraw
     sh $t6, 0x3C($a0)
    addiu $t7, $v0, -0x80
    jal RandomDraw
     sh $t7, 0x36($s0)
    addiu $t8, $v0, -0x80
    jal RandomDraw
     sh $t8, 0x38($s0)
    addiu $t9, $v0, -0x80
    lh $a1, 0x32($s0)
    sh $t9, 0x3A($s0)
    jal TurnY
     addiu $a0, $sp, 0x28
    lhu $t0, 0x10($s0)
    lui $t2, %hi(box_piece_speeds)
    sll $t1, $t0, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    addiu $t2, $t2, %lo(box_piece_speeds)
    addu $a1, $t1, $t2
    addiu $a0, $sp, 0x28
    jal TurnPoint
     addiu $a2, $s0, 0x24
    lui $a0, %hi(loaded_blocks+0x38)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x22
    addiu $a2, $s0, 0x4C
    jal SpriteFind
     addiu $a3, $s0, 0x48
    lui $a1, %hi(BoxPieceFly)
    addiu $a1, $a1, %lo(BoxPieceFly)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80069808 BoxPieceMake
# WHAT IT DOES: Makes one piece of a broken box.
# HOW: Takes an object and fills in the place, the turn and the number.
# Entry: x, y, z and the turn of the box, the piece, 0 to 7. Exit: nothing.
.section .text.BoxPieceMake, "ax", @progbits
.globl BoxPieceMake
BoxPieceMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    lui $a0, %hi(BoxPieceInit)
    sw $a3, 0x24($sp)
    addiu $a0, $a0, %lo(BoxPieceInit)
    li $a2, 0x3B
    jal ObjectMakeRaw
     li $a1, 0x5
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lh $t6, 0x2A($sp)
    nop
    sh $t6, 0x10($v0)
    lw $t7, 0x18($sp)
    nop
    sw $t7, 0x18($v0)
    lw $t8, 0x1C($sp)
    nop
    sw $t8, 0x1C($v0)
    lw $t9, 0x20($sp)
    nop
    sw $t9, 0x20($v0)
    lh $t0, 0x26($sp)
    nop
    sh $t0, 0x32($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
