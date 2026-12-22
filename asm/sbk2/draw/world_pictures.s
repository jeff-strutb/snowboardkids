# Pictures that stand in the course: four corners with a picture of 16 colours on them. One that is too far
# from the eye is left out, and one whose picture is loaded already is not loaded again.

.set noreorder
.set noat
.set nomacro

# @routine 80065DD8 WorldPictureDraw
# WHAT IT DOES: Draws a picture that faces the viewer.
# HOW: Makes its matrix once a frame, turned by the view's own turn. Loads picture and palette only when others are loaded.
# Entry: the picture. Exit: draw_list_end moves on; drawn_last, picture_loaded and picture_palette_loaded say what is set now.
.section .text.WorldPictureDraw, "ax", @progbits
.globl WorldPictureDraw
WorldPictureDraw:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    lui $a0, %hi(view_now)
    lw $a0, %lo(view_now)($a0)
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v1, 0x4($s1)
    lw $v0, 0x134($a0)
    lui $a2, 0xFEA                       # 0x0FEA0000
    lui $a1, 0x1FD4                      # 0x1FD40000
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 18f
     nop
    lw $v0, 0x13C($a0)
    lw $v1, 0xC($s1)
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 18f
     nop
    lw $v0, 0x138($a0)
    lw $v1, 0x8($s1)
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 18f
     nop
    lw $v0, 0x1C($s1)
    bne $v0, $zero, 1f
     nop
    jal PictureAlloc
     li $a0, 0x40
    beq $v0, $zero, 18f
     sw $v0, 0x1C($s1)
    lui $s0, %hi(ground_pull_x)
    addiu $s0, $s0, %lo(ground_pull_x)
    addu $a0, $s0, $zero
    addiu $a1, $s1, 0x4
    jal memcpy
     li $a2, 0xC
    lw $a1, 0x1C($s1)
    jal MatrixFromXform
     addiu $a0, $s0, -0x14
1:
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    li $v0, 0x6
    beq $v1, $v0, 8f
     lui $a0, 0x708                       # 0x07080000
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lui $v0, %hi(picture_setup)
    addiu $v0, $v0, %lo(picture_setup)
    sw $v0, 0x4($v1)
    lui $v0, 0xFD50                      # 0xFD500000
    sw $v0, 0x8($v1)
    lw $a1, 0x10($s1)
    ori $a0, $a0, 0x200
    li $v0, 0x6
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF550                      # 0xF5500000
    sw $a0, 0x14($v1)
    addiu $a0, $v1, 0x20
    sw $v0, 0x10($v1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x18($v1)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF300                      # 0xF3000000
    sw $zero, 0x1C($v1)
    sw $v0, 0x20($v1)
    sw $a1, 0xC($v1)
    lbu $v1, 0x18($s1)
    srl $a1, $v1, 4
    beq $a1, $zero, 2f
     li $a3, 0x800
    addiu $a3, $a1, 0x7FF
2:
    lbu $v0, 0x19($s1)
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 3f
     li $v1, 0x7FF
3:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a1, $zero, 6f
     or $a2, $v0, $v1
    div $zero, $a3, $a1
    bne $a1, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $a1, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $a3, $at, 5f
     nop
    break 6
5:
    mflo $v0
    nop
    nop
    j 7f
     or $v0, $a2, $v0
6:
    or $v0, $a2, $a3
7:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    lui $a3, 0xE700                      # 0xE7000000
    sw $v0, 0x4($a0)
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    sw $a3, 0x0($a1)
    sw $zero, 0x4($a1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lbu $v0, 0x18($s1)
    lui $t0, 0xF500                      # 0xF5000100
    ori $t0, $t0, 0x100
    sw $v1, 0xC($a1)
    addiu $v1, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x10($a1)
    lui $v1, 0xF540                      # 0xF5400000
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x7
    srl $v0, $v0, 3
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a1)
    lbu $v0, 0x18($s1)
    lbu $v1, 0x19($s1)
    lui $a2, 0x703                       # 0x07030000
    lui $a0, 0xFD10                      # 0xFD100000
    sw $a0, 0x18($a1)
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x14($a1)
    lw $v1, 0x14($s1)
    ori $a2, $a2, 0xC000
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x20($a1)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x2C($a1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x30($a1)
    lui $v0, 0xF000                      # 0xF0000000
    sw $zero, 0x24($a1)
    sw $t0, 0x28($a1)
    sw $zero, 0x34($a1)
    sw $v0, 0x38($a1)
    sw $a2, 0x3C($a1)
    sw $a3, 0x40($a1)
    sw $zero, 0x44($a1)
    sw $v1, 0x1C($a1)
    lw $v1, 0x10($s1)
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $a1, $a1, 0x48
    lui $at, %hi(draw_list_end)
    sw $a1, %lo(draw_list_end)($at)
    lui $at, %hi(picture_loaded)
    sw $v1, %lo(picture_loaded)($at)
    lw $v0, 0x14($s1)
    lui $at, %hi(picture_palette_loaded)
    sw $v0, %lo(picture_palette_loaded)($at)
    j 17f
     lui $v0, 0xDA38                      # 0xDA380000
8:
    lui $v1, %hi(picture_loaded)
    lw $v1, %lo(picture_loaded)($v1)
    lw $v0, 0x10($s1)
    beq $v1, $v0, 15f
     lui $v0, 0xFD50                      # 0xFD500000
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    sw $v0, 0x0($v1)
    lw $a1, 0x10($s1)
    ori $a0, $a0, 0x200
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF550                      # 0xF5500000
    sw $a0, 0xC($v1)
    addiu $a0, $v1, 0x18
    sw $v0, 0x8($v1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x10($v1)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF300                      # 0xF3000000
    sw $zero, 0x14($v1)
    sw $v0, 0x18($v1)
    sw $a1, 0x4($v1)
    lbu $v1, 0x18($s1)
    addu $a3, $a0, $zero
    srl $a0, $v1, 4
    beq $a0, $zero, 9f
     li $a2, 0x800
    addiu $a2, $a0, 0x7FF
9:
    lbu $v0, 0x19($s1)
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 10f
     li $v1, 0x7FF
10:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a0, $zero, 13f
     or $a1, $v0, $v1
    div $zero, $a2, $a0
    bne $a0, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $a0, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 12f
     nop
    break 6
12:
    mflo $v0
    nop
    nop
    j 14f
     or $v0, $a1, $v0
13:
    or $v0, $a1, $a2
14:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    sw $v0, 0x4($a3)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a0)
    addiu $v0, $a0, 0x10
    sw $zero, 0x4($a0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lbu $v0, 0x18($s1)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    sw $v1, 0xC($a0)
    addiu $v1, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x10($a0)
    lui $v1, 0xF540                      # 0xF5400000
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x7
    srl $v0, $v0, 3
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a0)
    lbu $v1, 0x18($s1)
    lbu $v0, 0x19($s1)
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    or $v1, $v1, $v0
    sw $v1, 0x14($a0)
    lw $v0, 0x10($s1)
    lui $at, %hi(picture_loaded)
    sw $v0, %lo(picture_loaded)($at)
15:
    lui $v1, %hi(picture_palette_loaded)
    lw $v1, %lo(picture_palette_loaded)($v1)
    lw $v0, 0x14($s1)
    beq $v1, $v0, 16f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x703                       # 0x0703C000
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
    lw $a2, 0x14($s1)
    ori $a1, $a1, 0xC000
    lui $v1, 0xE800                      # 0xE8000000
    sw $v1, 0x8($v0)
    lui $v1, 0x700                       # 0x07000000
    sw $v1, 0x14($v0)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x18($v0)
    lui $v1, 0xF000                      # 0xF0000000
    sw $v1, 0x20($v0)
    lui $v1, 0xE700                      # 0xE7000000
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    sw $v1, 0x28($v0)
    sw $zero, 0x2C($v0)
    sw $a2, 0x4($v0)
    lw $a0, 0x14($s1)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v0, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $at, %hi(picture_palette_loaded)
    sw $a0, %lo(picture_palette_loaded)($at)
16:
    lui $v0, 0xDA38                      # 0xDA380003
17:
    ori $v0, $v0, 0x3
    lui $a1, 0xDA38                      # 0xDA380001
    ori $a1, $a1, 0x1
    lui $a2, 0x100                       # 0x01004008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $a2, $a2, 0x4008
    lui $t0, 0x600                       # 0x06000604
    sw $v0, 0x0($v1)
    lw $a0, 0x1C($s1)
    lui $v0, %hi(view_turn_matrix)
    lw $v0, %lo(view_turn_matrix)($v0)
    ori $t0, $t0, 0x604
    lui $a3, 0x4                         # 0x00040200
    sw $a1, 0x8($v1)
    sw $a2, 0x10($v1)
    sw $v0, 0xC($v1)
    sw $a0, 0x4($v1)
    lw $a0, 0x0($s1)
    ori $a3, $a3, 0x200
    addiu $v0, $v1, 0x8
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
    sw $t0, 0x18($v1)
    sw $a3, 0x1C($v1)
    sw $a0, 0x14($v1)
18:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80066444 WorldPictureShow
# WHAT IT DOES: Asks for a picture that faces the viewer to be drawn in a view.
# HOW: Forgets its matrix and asks for the draw in its layer.
# Entry: the view, the picture. Exit: nothing.
.section .text.WorldPictureShow, "ax", @progbits
.globl WorldPictureShow
WorldPictureShow:
    addiu $sp, $sp, -0x18
    addu $a3, $a1, $zero
    andi $a0, $a0, 0xFFFF
    li $a1, 0x4
    lui $a2, %hi(WorldPictureDraw)
    addiu $a2, $a2, %lo(WorldPictureDraw)
    sw $ra, 0x10($sp)
    jal DrawAdd
     sw $zero, 0x1C($a3)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80066474 TurnedPictureDraw
# WHAT IT DOES: Draws a picture that has a turn of its own as well.
# HOW: As WorldPictureDraw, with a matrix from the picture's own turn and place.
# Entry: the picture. Exit: draw_list_end moves on; drawn_last, picture_loaded and picture_palette_loaded say what is set now.
.section .text.TurnedPictureDraw, "ax", @progbits
.globl TurnedPictureDraw
TurnedPictureDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(view_now)
    lw $a0, %lo(view_now)($a0)
    sw $ra, 0x14($sp)
    lw $v1, 0x18($s0)
    lw $v0, 0x134($a0)
    lui $a2, 0xFEA                       # 0x0FEA0000
    lui $a1, 0x1FD4                      # 0x1FD40000
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 18f
     nop
    lw $v0, 0x13C($a0)
    lw $v1, 0x20($s0)
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 18f
     nop
    lw $v0, 0x138($a0)
    lw $v1, 0x1C($s0)
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 18f
     nop
    lw $v0, 0x30($s0)
    bne $v0, $zero, 1f
     nop
    jal PictureAlloc
     li $a0, 0x40
    beq $v0, $zero, 18f
     sw $v0, 0x30($s0)
    addiu $a0, $s0, 0x4
    jal MatrixFromXform
     addu $a1, $v0, $zero
1:
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    li $v0, 0x6
    beq $v1, $v0, 8f
     lui $a0, 0x708                       # 0x07080000
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lui $v0, %hi(picture_setup)
    addiu $v0, $v0, %lo(picture_setup)
    sw $v0, 0x4($v1)
    lui $v0, 0xFD50                      # 0xFD500000
    sw $v0, 0x8($v1)
    lw $a1, 0x24($s0)
    ori $a0, $a0, 0x200
    li $v0, 0x6
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF550                      # 0xF5500000
    sw $a0, 0x14($v1)
    addiu $a0, $v1, 0x20
    sw $v0, 0x10($v1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x18($v1)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF300                      # 0xF3000000
    sw $zero, 0x1C($v1)
    sw $v0, 0x20($v1)
    sw $a1, 0xC($v1)
    lbu $v1, 0x2C($s0)
    srl $a1, $v1, 4
    beq $a1, $zero, 2f
     li $a3, 0x800
    addiu $a3, $a1, 0x7FF
2:
    lbu $v0, 0x2D($s0)
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 3f
     li $v1, 0x7FF
3:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a1, $zero, 6f
     or $a2, $v0, $v1
    div $zero, $a3, $a1
    bne $a1, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $a1, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $a3, $at, 5f
     nop
    break 6
5:
    mflo $v0
    nop
    nop
    j 7f
     or $v0, $a2, $v0
6:
    or $v0, $a2, $a3
7:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    lui $a3, 0xE700                      # 0xE7000000
    sw $v0, 0x4($a0)
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    sw $a3, 0x0($a1)
    sw $zero, 0x4($a1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lbu $v0, 0x2C($s0)
    lui $t0, 0xF500                      # 0xF5000100
    ori $t0, $t0, 0x100
    sw $v1, 0xC($a1)
    addiu $v1, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x10($a1)
    lui $v1, 0xF540                      # 0xF5400000
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x7
    srl $v0, $v0, 3
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a1)
    lbu $v0, 0x2C($s0)
    lbu $v1, 0x2D($s0)
    lui $a2, 0x703                       # 0x07030000
    lui $a0, 0xFD10                      # 0xFD100000
    sw $a0, 0x18($a1)
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x14($a1)
    lw $v1, 0x28($s0)
    ori $a2, $a2, 0xC000
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x20($a1)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x2C($a1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x30($a1)
    lui $v0, 0xF000                      # 0xF0000000
    sw $zero, 0x24($a1)
    sw $t0, 0x28($a1)
    sw $zero, 0x34($a1)
    sw $v0, 0x38($a1)
    sw $a2, 0x3C($a1)
    sw $a3, 0x40($a1)
    sw $zero, 0x44($a1)
    sw $v1, 0x1C($a1)
    lw $v1, 0x24($s0)
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $a1, $a1, 0x48
    lui $at, %hi(draw_list_end)
    sw $a1, %lo(draw_list_end)($at)
    lui $at, %hi(picture_loaded)
    sw $v1, %lo(picture_loaded)($at)
    lw $v0, 0x28($s0)
    lui $at, %hi(picture_palette_loaded)
    sw $v0, %lo(picture_palette_loaded)($at)
    j 17f
     lui $v0, 0xDA38                      # 0xDA380000
8:
    lui $v1, %hi(picture_loaded)
    lw $v1, %lo(picture_loaded)($v1)
    lw $v0, 0x24($s0)
    beq $v1, $v0, 15f
     lui $v0, 0xFD50                      # 0xFD500000
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    sw $v0, 0x0($v1)
    lw $a1, 0x24($s0)
    ori $a0, $a0, 0x200
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF550                      # 0xF5500000
    sw $a0, 0xC($v1)
    addiu $a0, $v1, 0x18
    sw $v0, 0x8($v1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x10($v1)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF300                      # 0xF3000000
    sw $zero, 0x14($v1)
    sw $v0, 0x18($v1)
    sw $a1, 0x4($v1)
    lbu $v1, 0x2C($s0)
    addu $a3, $a0, $zero
    srl $a0, $v1, 4
    beq $a0, $zero, 9f
     li $a2, 0x800
    addiu $a2, $a0, 0x7FF
9:
    lbu $v0, 0x2D($s0)
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 10f
     li $v1, 0x7FF
10:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a0, $zero, 13f
     or $a1, $v0, $v1
    div $zero, $a2, $a0
    bne $a0, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $a0, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 12f
     nop
    break 6
12:
    mflo $v0
    nop
    nop
    j 14f
     or $v0, $a1, $v0
13:
    or $v0, $a1, $a2
14:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    sw $v0, 0x4($a3)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a0)
    addiu $v0, $a0, 0x10
    sw $zero, 0x4($a0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lbu $v0, 0x2C($s0)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    sw $v1, 0xC($a0)
    addiu $v1, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x10($a0)
    lui $v1, 0xF540                      # 0xF5400000
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x7
    srl $v0, $v0, 3
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a0)
    lbu $v1, 0x2C($s0)
    lbu $v0, 0x2D($s0)
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    or $v1, $v1, $v0
    sw $v1, 0x14($a0)
    lw $v0, 0x24($s0)
    lui $at, %hi(picture_loaded)
    sw $v0, %lo(picture_loaded)($at)
15:
    lui $v1, %hi(picture_palette_loaded)
    lw $v1, %lo(picture_palette_loaded)($v1)
    lw $v0, 0x28($s0)
    beq $v1, $v0, 16f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x703                       # 0x0703C000
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
    lw $a2, 0x28($s0)
    ori $a1, $a1, 0xC000
    lui $v1, 0xE800                      # 0xE8000000
    sw $v1, 0x8($v0)
    lui $v1, 0x700                       # 0x07000000
    sw $v1, 0x14($v0)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x18($v0)
    lui $v1, 0xF000                      # 0xF0000000
    sw $v1, 0x20($v0)
    lui $v1, 0xE700                      # 0xE7000000
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    sw $v1, 0x28($v0)
    sw $zero, 0x2C($v0)
    sw $a2, 0x4($v0)
    lw $a0, 0x28($s0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v0, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $at, %hi(picture_palette_loaded)
    sw $a0, %lo(picture_palette_loaded)($at)
16:
    lui $v0, 0xDA38                      # 0xDA380003
17:
    ori $v0, $v0, 0x3
    lui $a1, 0xDA38                      # 0xDA380001
    ori $a1, $a1, 0x1
    lui $a2, 0x100                       # 0x01004008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $a2, $a2, 0x4008
    lui $t0, 0x600                       # 0x06000604
    sw $v0, 0x0($v1)
    lw $a0, 0x30($s0)
    lui $v0, %hi(view_turn_matrix)
    lw $v0, %lo(view_turn_matrix)($v0)
    ori $t0, $t0, 0x604
    lui $a3, 0x4                         # 0x00040200
    sw $a1, 0x8($v1)
    sw $a2, 0x10($v1)
    sw $v0, 0xC($v1)
    sw $a0, 0x4($v1)
    lw $a0, 0x0($s0)
    ori $a3, $a3, 0x200
    addiu $v0, $v1, 0x8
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
    sw $t0, 0x18($v1)
    sw $a3, 0x1C($v1)
    sw $a0, 0x14($v1)
18:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80066AC0 TurnedPictureShow
# WHAT IT DOES: Asks for a picture with a turn of its own to be drawn in a view.
# HOW: Forgets its matrix and asks for the draw in its layer.
# Entry: the view, the picture. Exit: nothing.
.section .text.TurnedPictureShow, "ax", @progbits
.globl TurnedPictureShow
TurnedPictureShow:
    addiu $sp, $sp, -0x18
    addu $a3, $a1, $zero
    andi $a0, $a0, 0xFFFF
    li $a1, 0x4
    lui $a2, %hi(TurnedPictureDraw)
    addiu $a2, $a2, %lo(TurnedPictureDraw)
    sw $ra, 0x10($sp)
    jal DrawAdd
     sw $zero, 0x30($a3)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80066AF0 WidePictureDraw
# WHAT IT DOES: Draws a picture that faces the viewer, for widths a block load cannot take.
# HOW: As WorldPictureDraw, but the picture is loaded as a tile, row by row.
# Entry: the picture. Exit: draw_list_end moves on; drawn_last, picture_loaded and picture_palette_loaded say what is set now.
.section .text.WidePictureDraw, "ax", @progbits
.globl WidePictureDraw
WidePictureDraw:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    lui $a0, %hi(view_now)
    lw $a0, %lo(view_now)($a0)
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v1, 0x4($s1)
    lw $v0, 0x134($a0)
    lui $a2, 0xFEA                       # 0x0FEA0000
    lui $a1, 0x1FD4                      # 0x1FD40000
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 6f
     nop
    lw $v0, 0x13C($a0)
    lw $v1, 0xC($s1)
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 6f
     nop
    lw $v0, 0x138($a0)
    lw $v1, 0x8($s1)
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 6f
     nop
    lw $v0, 0x1C($s1)
    bne $v0, $zero, 1f
     nop
    jal PictureAlloc
     li $a0, 0x40
    beq $v0, $zero, 6f
     sw $v0, 0x1C($s1)
    lui $s0, %hi(ground_pull_x)
    addiu $s0, $s0, %lo(ground_pull_x)
    addu $a0, $s0, $zero
    addiu $a1, $s1, 0x4
    jal memcpy
     li $a2, 0xC
    lw $a1, 0x1C($s1)
    jal MatrixFromXform
     addiu $a0, $s0, -0x14
1:
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    li $v0, 0x6
    beq $v1, $v0, 2f
     li $v0, 0x6
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    lui $v1, 0xFD48                      # 0xFD480000
    lui $a1, 0x708                       # 0x07080200
    ori $a1, $a1, 0x200
    lui $t1, 0x8                         # 0x00080000
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($a0)
    lui $v0, %hi(picture_setup)
    addiu $v0, $v0, %lo(picture_setup)
    sw $v0, 0x4($a0)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lbu $v0, 0x18($s1)
    lui $t2, 0xE600                      # 0xE6000000
    ori $t1, $t1, 0x200
    srl $v0, $v0, 1
    addiu $v0, $v0, -0x1
    andi $v0, $v0, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x8($a0)
    lw $v1, 0x10($s1)
    lui $t0, 0xE700                      # 0xE7000000
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $v1, 0xC($a0)
    lbu $v0, 0x18($s1)
    lui $a2, 0x700                       # 0x07000000
    addiu $v1, $a0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $a0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF400                      # 0xF4000000
    sw $v1, 0x20($a0)
    lui $v1, 0xF548                      # 0xF5480000
    sw $a1, 0x14($a0)
    sw $t2, 0x18($a0)
    sw $zero, 0x1C($a0)
    addiu $v0, $v0, 0x1
    sra $v0, $v0, 1
    addiu $v0, $v0, 0x7
    srl $v0, $v0, 3
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x10($a0)
    lbu $a1, 0x18($s1)
    lbu $v1, 0x19($s1)
    lui $a3, 0xF500                      # 0xF5000000
    addiu $v0, $a0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x38
    sw $t0, 0x28($a0)
    sw $zero, 0x2C($a0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $a1, $a1, 13
    sll $v1, $v1, 2
    or $v1, $v1, $a2
    or $a1, $a1, $v1
    sw $a1, 0x24($a0)
    lbu $v0, 0x18($s1)
    ori $a3, $a3, 0x100
    addiu $v1, $a0, 0x40
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x38($a0)
    lui $v1, 0xF540                      # 0xF5400000
    sw $t1, 0x34($a0)
    addiu $v0, $v0, 0x1
    sra $v0, $v0, 1
    addiu $v0, $v0, 0x7
    srl $v0, $v0, 3
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x30($a0)
    lbu $v0, 0x18($s1)
    lbu $v1, 0x19($s1)
    lui $a1, 0x703                       # 0x07030000
    sll $v0, $v0, 14
    sll $v1, $v1, 2
    or $v0, $v0, $v1
    sw $v0, 0x3C($a0)
    lui $v0, 0xFD10                      # 0xFD100000
    sw $v0, 0x40($a0)
    lw $v1, 0x14($s1)
    ori $a1, $a1, 0xC000
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x48($a0)
    lui $v0, 0xF000                      # 0xF0000000
    sw $zero, 0x4C($a0)
    sw $a3, 0x50($a0)
    sw $a2, 0x54($a0)
    sw $t2, 0x58($a0)
    sw $zero, 0x5C($a0)
    sw $v0, 0x60($a0)
    sw $a1, 0x64($a0)
    sw $t0, 0x68($a0)
    sw $zero, 0x6C($a0)
    sw $v1, 0x44($a0)
    lw $v1, 0x10($s1)
    lw $a1, 0x14($s1)
    addiu $v0, $a0, 0x48
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x50
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x58
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x60
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x68
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $a0, $a0, 0x70
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    lui $at, %hi(picture_loaded)
    sw $v1, %lo(picture_loaded)($at)
    lui $at, %hi(picture_palette_loaded)
    sw $a1, %lo(picture_palette_loaded)($at)
    j 5f
     lui $v0, 0xDA38                      # 0xDA380000
2:
    lui $v1, %hi(picture_loaded)
    lw $v1, %lo(picture_loaded)($v1)
    lw $v0, 0x10($s1)
    beq $v1, $v0, 3f
     lui $v1, 0xFD48                      # 0xFD480000
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lbu $v0, 0x18($s1)
    srl $v0, $v0, 1
    addiu $v0, $v0, -0x1
    andi $v0, $v0, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x0($a0)
    lw $v1, 0x10($s1)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $v1, 0x4($a0)
    lbu $v0, 0x18($s1)
    lui $v1, 0x708                       # 0x07080200
    ori $v1, $v1, 0x200
    sw $v1, 0xC($a0)
    addiu $v1, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x10($a0)
    addiu $v1, $a0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF400                      # 0xF4000000
    sw $v1, 0x18($a0)
    lui $v1, 0xF548                      # 0xF5480000
    sw $zero, 0x14($a0)
    addiu $v0, $v0, 0x1
    sra $v0, $v0, 1
    addiu $v0, $v0, 0x7
    srl $v0, $v0, 3
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a0)
    lbu $a1, 0x18($s1)
    lbu $v1, 0x19($s1)
    addiu $v0, $a0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x20($a0)
    addiu $v0, $a0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0x700                       # 0x07000000
    sw $zero, 0x24($a0)
    sll $a1, $a1, 13
    sll $v1, $v1, 2
    or $v1, $v1, $v0
    or $a1, $a1, $v1
    sw $a1, 0x1C($a0)
    lbu $v0, 0x18($s1)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    sw $v1, 0x2C($a0)
    addiu $v1, $a0, 0x38
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x30($a0)
    lui $v1, 0xF540                      # 0xF5400000
    addiu $v0, $v0, 0x1
    sra $v0, $v0, 1
    addiu $v0, $v0, 0x7
    srl $v0, $v0, 3
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x28($a0)
    lbu $v1, 0x18($s1)
    lbu $v0, 0x19($s1)
    sll $v1, $v1, 14
    sll $v0, $v0, 2
    or $v1, $v1, $v0
    sw $v1, 0x34($a0)
    lw $v0, 0x10($s1)
    lui $at, %hi(picture_loaded)
    sw $v0, %lo(picture_loaded)($at)
3:
    lui $v1, %hi(picture_palette_loaded)
    lw $v1, %lo(picture_palette_loaded)($v1)
    lw $v0, 0x14($s1)
    beq $v1, $v0, 4f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x703                       # 0x0703C000
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
    lw $a2, 0x14($s1)
    ori $a1, $a1, 0xC000
    lui $v1, 0xE800                      # 0xE8000000
    sw $v1, 0x8($v0)
    lui $v1, 0x700                       # 0x07000000
    sw $v1, 0x14($v0)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x18($v0)
    lui $v1, 0xF000                      # 0xF0000000
    sw $v1, 0x20($v0)
    lui $v1, 0xE700                      # 0xE7000000
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    sw $v1, 0x28($v0)
    sw $zero, 0x2C($v0)
    sw $a2, 0x4($v0)
    lw $a0, 0x14($s1)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v0, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $at, %hi(picture_palette_loaded)
    sw $a0, %lo(picture_palette_loaded)($at)
4:
    lui $v0, 0xDA38                      # 0xDA380003
5:
    ori $v0, $v0, 0x3
    lui $a1, 0xDA38                      # 0xDA380001
    ori $a1, $a1, 0x1
    lui $a2, 0x100                       # 0x01004008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $a2, $a2, 0x4008
    lui $t0, 0x600                       # 0x06000604
    sw $v0, 0x0($v1)
    lw $a0, 0x1C($s1)
    lui $v0, %hi(view_turn_matrix)
    lw $v0, %lo(view_turn_matrix)($v0)
    ori $t0, $t0, 0x604
    lui $a3, 0x4                         # 0x00040200
    sw $a1, 0x8($v1)
    sw $a2, 0x10($v1)
    sw $v0, 0xC($v1)
    sw $a0, 0x4($v1)
    lw $a0, 0x0($s1)
    ori $a3, $a3, 0x200
    addiu $v0, $v1, 0x8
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
    sw $t0, 0x18($v1)
    sw $a3, 0x1C($v1)
    sw $a0, 0x14($v1)
6:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800670A4 WidePictureShow
# WHAT IT DOES: Asks for a picture that is loaded row by row to be drawn in a view.
# HOW: Forgets its matrix and asks for the draw in its layer.
# Entry: the view, the picture. Exit: nothing.
.section .text.WidePictureShow, "ax", @progbits
.globl WidePictureShow
WidePictureShow:
    addiu $sp, $sp, -0x18
    addu $a3, $a1, $zero
    andi $a0, $a0, 0xFFFF
    li $a1, 0x4
    lui $a2, %hi(WidePictureDraw)
    addiu $a2, $a2, %lo(WidePictureDraw)
    sw $ra, 0x10($sp)
    jal DrawAdd
     sw $zero, 0x1C($a3)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800670D4 FadedPictureDraw
# WHAT IT DOES: Draws a picture that faces the viewer and lets through what is behind it.
# HOW: As WorldPictureDraw, and sets the alpha when another one is set.
# Entry: the picture. Exit: draw_list_end moves on; drawn_last, picture_loaded and picture_palette_loaded, picture_alpha_set say what is set now.
.section .text.FadedPictureDraw, "ax", @progbits
.globl FadedPictureDraw
FadedPictureDraw:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    lui $a0, %hi(view_now)
    lw $a0, %lo(view_now)($a0)
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v1, 0x4($s1)
    lw $v0, 0x134($a0)
    lui $a2, 0xFEA                       # 0x0FEA0000
    lui $a1, 0x1FD4                      # 0x1FD40000
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 19f
     nop
    lw $v0, 0x13C($a0)
    lw $v1, 0xC($s1)
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 19f
     nop
    lw $v0, 0x138($a0)
    lw $v1, 0x8($s1)
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 19f
     nop
    lw $v0, 0x1C($s1)
    bne $v0, $zero, 1f
     nop
    jal PictureAlloc
     li $a0, 0x40
    beq $v0, $zero, 19f
     sw $v0, 0x1C($s1)
    lui $s0, %hi(ground_pull_x)
    addiu $s0, $s0, %lo(ground_pull_x)
    addu $a0, $s0, $zero
    addiu $a1, $s1, 0x4
    jal memcpy
     li $a2, 0xC
    lw $a1, 0x1C($s1)
    jal MatrixFromXform
     addiu $a0, $s0, -0x14
1:
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    li $v0, 0x7
    beq $v1, $v0, 8f
     lui $a0, 0x708                       # 0x07080000
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lui $v0, %hi(faded_picture_setup)
    addiu $v0, $v0, %lo(faded_picture_setup)
    sw $v0, 0x4($v1)
    lui $v0, 0xFD50                      # 0xFD500000
    sw $v0, 0x8($v1)
    lw $a1, 0x10($s1)
    ori $a0, $a0, 0x200
    li $v0, 0x7
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF550                      # 0xF5500000
    sw $a0, 0x14($v1)
    addiu $a0, $v1, 0x20
    sw $v0, 0x10($v1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x18($v1)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF300                      # 0xF3000000
    sw $zero, 0x1C($v1)
    sw $v0, 0x20($v1)
    sw $a1, 0xC($v1)
    lbu $v1, 0x18($s1)
    srl $a1, $v1, 4
    beq $a1, $zero, 2f
     li $a3, 0x800
    addiu $a3, $a1, 0x7FF
2:
    lbu $v0, 0x19($s1)
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 3f
     li $v1, 0x7FF
3:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a1, $zero, 6f
     or $a2, $v0, $v1
    div $zero, $a3, $a1
    bne $a1, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $a1, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $a3, $at, 5f
     nop
    break 6
5:
    mflo $v0
    nop
    nop
    j 7f
     or $v0, $a2, $v0
6:
    or $v0, $a2, $a3
7:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    lui $a3, 0xE700                      # 0xE7000000
    sw $v0, 0x4($a0)
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    sw $a3, 0x0($a1)
    sw $zero, 0x4($a1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lbu $v0, 0x18($s1)
    lui $t0, 0xF500                      # 0xF5000100
    ori $t0, $t0, 0x100
    sw $v1, 0xC($a1)
    addiu $v1, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x10($a1)
    lui $v1, 0xF540                      # 0xF5400000
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x7
    srl $v0, $v0, 3
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a1)
    lbu $v0, 0x18($s1)
    lbu $v1, 0x19($s1)
    lui $a2, 0x703                       # 0x07030000
    lui $a0, 0xFD10                      # 0xFD100000
    sw $a0, 0x18($a1)
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x14($a1)
    lw $v1, 0x14($s1)
    ori $a2, $a2, 0xC000
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x48
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x20($a1)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x2C($a1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x30($a1)
    lui $v0, 0xF000                      # 0xF0000000
    sw $v0, 0x38($a1)
    addiu $v0, $a1, 0x50
    sw $zero, 0x24($a1)
    sw $t0, 0x28($a1)
    sw $zero, 0x34($a1)
    sw $a2, 0x3C($a1)
    sw $a3, 0x40($a1)
    sw $zero, 0x44($a1)
    sw $v1, 0x1C($a1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFB00                      # 0xFB000000
    sw $v0, 0x48($a1)
    lbu $v0, 0x1A($s1)
    li $v1, -0x100
    or $v0, $v0, $v1
    sw $v0, 0x4C($a1)
    lw $v0, 0x10($s1)
    lw $v1, 0x14($s1)
    lui $at, %hi(picture_loaded)
    sw $v0, %lo(picture_loaded)($at)
    lui $at, %hi(picture_palette_loaded)
    j 17f
     sw $v1, %lo(picture_palette_loaded)($at)
8:
    lui $v1, %hi(picture_loaded)
    lw $v1, %lo(picture_loaded)($v1)
    lw $v0, 0x10($s1)
    beq $v1, $v0, 15f
     lui $v0, 0xFD50                      # 0xFD500000
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    sw $v0, 0x0($v1)
    lw $a1, 0x10($s1)
    ori $a0, $a0, 0x200
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF550                      # 0xF5500000
    sw $a0, 0xC($v1)
    addiu $a0, $v1, 0x18
    sw $v0, 0x8($v1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x10($v1)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF300                      # 0xF3000000
    sw $zero, 0x14($v1)
    sw $v0, 0x18($v1)
    sw $a1, 0x4($v1)
    lbu $v1, 0x18($s1)
    addu $a3, $a0, $zero
    srl $a0, $v1, 4
    beq $a0, $zero, 9f
     li $a2, 0x800
    addiu $a2, $a0, 0x7FF
9:
    lbu $v0, 0x19($s1)
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 10f
     li $v1, 0x7FF
10:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a0, $zero, 13f
     or $a1, $v0, $v1
    div $zero, $a2, $a0
    bne $a0, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $a0, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 12f
     nop
    break 6
12:
    mflo $v0
    nop
    nop
    j 14f
     or $v0, $a1, $v0
13:
    or $v0, $a1, $a2
14:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    sw $v0, 0x4($a3)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a0)
    addiu $v0, $a0, 0x10
    sw $zero, 0x4($a0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lbu $v0, 0x18($s1)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    sw $v1, 0xC($a0)
    addiu $v1, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x10($a0)
    lui $v1, 0xF540                      # 0xF5400000
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x7
    srl $v0, $v0, 3
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a0)
    lbu $v1, 0x18($s1)
    lbu $v0, 0x19($s1)
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    or $v1, $v1, $v0
    sw $v1, 0x14($a0)
    lw $v0, 0x10($s1)
    lui $at, %hi(picture_loaded)
    sw $v0, %lo(picture_loaded)($at)
15:
    lui $v1, %hi(picture_palette_loaded)
    lw $v1, %lo(picture_palette_loaded)($v1)
    lw $v0, 0x14($s1)
    beq $v1, $v0, 16f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x703                       # 0x0703C000
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
    lw $a2, 0x14($s1)
    ori $a1, $a1, 0xC000
    lui $v1, 0xE800                      # 0xE8000000
    sw $v1, 0x8($v0)
    lui $v1, 0x700                       # 0x07000000
    sw $v1, 0x14($v0)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x18($v0)
    lui $v1, 0xF000                      # 0xF0000000
    sw $v1, 0x20($v0)
    lui $v1, 0xE700                      # 0xE7000000
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    sw $v1, 0x28($v0)
    sw $zero, 0x2C($v0)
    sw $a2, 0x4($v0)
    lw $a0, 0x14($s1)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v0, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $at, %hi(picture_palette_loaded)
    sw $a0, %lo(picture_palette_loaded)($at)
16:
    lbu $v1, 0x1A($s1)
    lui $v0, %hi(picture_alpha_set)
    lbu $v0, %lo(picture_alpha_set)($v0)
    beq $v1, $v0, 18f
     li $v1, -0x100
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a0)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFB00                      # 0xFB000000
    sw $zero, 0x4($a0)
    sw $v0, 0x8($a0)
    lbu $v0, 0x1A($s1)
    or $v0, $v0, $v1
    sw $v0, 0xC($a0)
17:
    lbu $v0, 0x1A($s1)
    lui $at, %hi(picture_alpha_set)
    sb $v0, %lo(picture_alpha_set)($at)
18:
    lui $v0, 0xDA38                      # 0xDA380003
    ori $v0, $v0, 0x3
    lui $a1, 0xDA38                      # 0xDA380001
    ori $a1, $a1, 0x1
    lui $a2, 0x100                       # 0x01004008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $a2, $a2, 0x4008
    lui $t0, 0x600                       # 0x06000604
    sw $v0, 0x0($v1)
    lw $a0, 0x1C($s1)
    lui $v0, %hi(view_turn_matrix)
    lw $v0, %lo(view_turn_matrix)($v0)
    ori $t0, $t0, 0x604
    lui $a3, 0x4                         # 0x00040200
    sw $a1, 0x8($v1)
    sw $a2, 0x10($v1)
    sw $v0, 0xC($v1)
    sw $a0, 0x4($v1)
    lw $a0, 0x0($s1)
    ori $a3, $a3, 0x200
    addiu $v0, $v1, 0x8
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
    sw $t0, 0x18($v1)
    sw $a3, 0x1C($v1)
    sw $a0, 0x14($v1)
19:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800677C0 FadedPictureShow
# WHAT IT DOES: Asks for a picture that can fade to be drawn in a view.
# HOW: Forgets its matrix and asks for the draw in its layer.
# Entry: the view, the picture. Exit: nothing.
.section .text.FadedPictureShow, "ax", @progbits
.globl FadedPictureShow
FadedPictureShow:
    addiu $sp, $sp, -0x18
    addu $a3, $a1, $zero
    andi $a0, $a0, 0xFFFF
    li $a1, 0x6
    lui $a2, %hi(FadedPictureDraw)
    addiu $a2, $a2, %lo(FadedPictureDraw)
    sw $ra, 0x10($sp)
    jal DrawAdd
     sw $zero, 0x1C($a3)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800677F0 SmallFadedPictureDraw
# WHAT IT DOES: Draws a picture that can fade, at a quarter of the size.
# HOW: As FadedPictureDraw, with the matrix of MatrixFromXformSmall.
# Entry: the picture. Exit: draw_list_end moves on; drawn_last, picture_loaded and picture_palette_loaded, picture_alpha_set say what is set now.
.section .text.SmallFadedPictureDraw, "ax", @progbits
.globl SmallFadedPictureDraw
SmallFadedPictureDraw:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    lui $a0, %hi(view_now)
    lw $a0, %lo(view_now)($a0)
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v1, 0x4($s1)
    lw $v0, 0x134($a0)
    lui $a2, 0xFEA                       # 0x0FEA0000
    lui $a1, 0x1FD4                      # 0x1FD40000
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 19f
     nop
    lw $v0, 0x13C($a0)
    lw $v1, 0xC($s1)
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 19f
     nop
    lw $v0, 0x138($a0)
    lw $v1, 0x8($s1)
    subu $v0, $v0, $v1
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 19f
     nop
    lw $v0, 0x1C($s1)
    bne $v0, $zero, 1f
     nop
    jal PictureAlloc
     li $a0, 0x40
    beq $v0, $zero, 19f
     sw $v0, 0x1C($s1)
    lui $s0, %hi(ground_pull_x)
    addiu $s0, $s0, %lo(ground_pull_x)
    addu $a0, $s0, $zero
    addiu $a1, $s1, 0x4
    jal memcpy
     li $a2, 0xC
    lw $a1, 0x1C($s1)
    jal MatrixFromXformSmall
     addiu $a0, $s0, -0x14
1:
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    li $v0, 0x7
    beq $v1, $v0, 8f
     lui $a0, 0x708                       # 0x07080000
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lui $v0, %hi(faded_picture_setup)
    addiu $v0, $v0, %lo(faded_picture_setup)
    sw $v0, 0x4($v1)
    lui $v0, 0xFD50                      # 0xFD500000
    sw $v0, 0x8($v1)
    lw $a1, 0x10($s1)
    ori $a0, $a0, 0x200
    li $v0, 0x7
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF550                      # 0xF5500000
    sw $a0, 0x14($v1)
    addiu $a0, $v1, 0x20
    sw $v0, 0x10($v1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x18($v1)
    addiu $v0, $v1, 0x28
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF300                      # 0xF3000000
    sw $zero, 0x1C($v1)
    sw $v0, 0x20($v1)
    sw $a1, 0xC($v1)
    lbu $v1, 0x18($s1)
    srl $a1, $v1, 4
    beq $a1, $zero, 2f
     li $a3, 0x800
    addiu $a3, $a1, 0x7FF
2:
    lbu $v0, 0x19($s1)
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 3f
     li $v1, 0x7FF
3:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a1, $zero, 6f
     or $a2, $v0, $v1
    div $zero, $a3, $a1
    bne $a1, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $a1, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $a3, $at, 5f
     nop
    break 6
5:
    mflo $v0
    nop
    nop
    j 7f
     or $v0, $a2, $v0
6:
    or $v0, $a2, $a3
7:
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    lui $a3, 0xE700                      # 0xE7000000
    sw $v0, 0x4($a0)
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    sw $a3, 0x0($a1)
    sw $zero, 0x4($a1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lbu $v0, 0x18($s1)
    lui $t0, 0xF500                      # 0xF5000100
    ori $t0, $t0, 0x100
    sw $v1, 0xC($a1)
    addiu $v1, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x10($a1)
    lui $v1, 0xF540                      # 0xF5400000
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x7
    srl $v0, $v0, 3
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a1)
    lbu $v0, 0x18($s1)
    lbu $v1, 0x19($s1)
    lui $a2, 0x703                       # 0x07030000
    lui $a0, 0xFD10                      # 0xFD100000
    sw $a0, 0x18($a1)
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x14($a1)
    lw $v1, 0x14($s1)
    ori $a2, $a2, 0xC000
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x48
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x20($a1)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x2C($a1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x30($a1)
    lui $v0, 0xF000                      # 0xF0000000
    sw $v0, 0x38($a1)
    addiu $v0, $a1, 0x50
    sw $zero, 0x24($a1)
    sw $t0, 0x28($a1)
    sw $zero, 0x34($a1)
    sw $a2, 0x3C($a1)
    sw $a3, 0x40($a1)
    sw $zero, 0x44($a1)
    sw $v1, 0x1C($a1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFB00                      # 0xFB000000
    sw $v0, 0x48($a1)
    lbu $v0, 0x1A($s1)
    li $v1, -0x100
    or $v0, $v0, $v1
    sw $v0, 0x4C($a1)
    lw $v0, 0x10($s1)
    lw $v1, 0x14($s1)
    lui $at, %hi(picture_loaded)
    sw $v0, %lo(picture_loaded)($at)
    lui $at, %hi(picture_palette_loaded)
    j 17f
     sw $v1, %lo(picture_palette_loaded)($at)
8:
    lui $v1, %hi(picture_loaded)
    lw $v1, %lo(picture_loaded)($v1)
    lw $v0, 0x10($s1)
    beq $v1, $v0, 15f
     lui $v0, 0xFD50                      # 0xFD500000
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    sw $v0, 0x0($v1)
    lw $a1, 0x10($s1)
    ori $a0, $a0, 0x200
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF550                      # 0xF5500000
    sw $a0, 0xC($v1)
    addiu $a0, $v1, 0x18
    sw $v0, 0x8($v1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x10($v1)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF300                      # 0xF3000000
    sw $zero, 0x14($v1)
    sw $v0, 0x18($v1)
    sw $a1, 0x4($v1)
    lbu $v1, 0x18($s1)
    addu $a3, $a0, $zero
    srl $a0, $v1, 4
    beq $a0, $zero, 9f
     li $a2, 0x800
    addiu $a2, $a0, 0x7FF
9:
    lbu $v0, 0x19($s1)
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 10f
     li $v1, 0x7FF
10:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a0, $zero, 13f
     or $a1, $v0, $v1
    div $zero, $a2, $a0
    bne $a0, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $a0, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 12f
     nop
    break 6
12:
    mflo $v0
    nop
    nop
    j 14f
     or $v0, $a1, $v0
13:
    or $v0, $a1, $a2
14:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    sw $v0, 0x4($a3)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a0)
    addiu $v0, $a0, 0x10
    sw $zero, 0x4($a0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lbu $v0, 0x18($s1)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    sw $v1, 0xC($a0)
    addiu $v1, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x10($a0)
    lui $v1, 0xF540                      # 0xF5400000
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x7
    srl $v0, $v0, 3
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a0)
    lbu $v1, 0x18($s1)
    lbu $v0, 0x19($s1)
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    or $v1, $v1, $v0
    sw $v1, 0x14($a0)
    lw $v0, 0x10($s1)
    lui $at, %hi(picture_loaded)
    sw $v0, %lo(picture_loaded)($at)
15:
    lui $v1, %hi(picture_palette_loaded)
    lw $v1, %lo(picture_palette_loaded)($v1)
    lw $v0, 0x14($s1)
    beq $v1, $v0, 16f
     lui $a0, 0xF500                      # 0xF5000100
    ori $a0, $a0, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a1, 0x703                       # 0x0703C000
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x0($v0)
    lw $a2, 0x14($s1)
    ori $a1, $a1, 0xC000
    lui $v1, 0xE800                      # 0xE8000000
    sw $v1, 0x8($v0)
    lui $v1, 0x700                       # 0x07000000
    sw $v1, 0x14($v0)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x18($v0)
    lui $v1, 0xF000                      # 0xF0000000
    sw $v1, 0x20($v0)
    lui $v1, 0xE700                      # 0xE7000000
    sw $zero, 0xC($v0)
    sw $a0, 0x10($v0)
    sw $zero, 0x1C($v0)
    sw $a1, 0x24($v0)
    sw $v1, 0x28($v0)
    sw $zero, 0x2C($v0)
    sw $a2, 0x4($v0)
    lw $a0, 0x14($s1)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v0, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $at, %hi(picture_palette_loaded)
    sw $a0, %lo(picture_palette_loaded)($at)
16:
    lbu $v1, 0x1A($s1)
    lui $v0, %hi(picture_alpha_set)
    lbu $v0, %lo(picture_alpha_set)($v0)
    beq $v1, $v0, 18f
     li $v1, -0x100
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a0)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFB00                      # 0xFB000000
    sw $zero, 0x4($a0)
    sw $v0, 0x8($a0)
    lbu $v0, 0x1A($s1)
    or $v0, $v0, $v1
    sw $v0, 0xC($a0)
17:
    lbu $v0, 0x1A($s1)
    lui $at, %hi(picture_alpha_set)
    sb $v0, %lo(picture_alpha_set)($at)
18:
    lui $v0, 0xDA38                      # 0xDA380003
    ori $v0, $v0, 0x3
    lui $a1, 0xDA38                      # 0xDA380001
    ori $a1, $a1, 0x1
    lui $a2, 0x100                       # 0x01004008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $a2, $a2, 0x4008
    lui $t0, 0x600                       # 0x06000604
    sw $v0, 0x0($v1)
    lw $a0, 0x1C($s1)
    lui $v0, %hi(view_turn_matrix)
    lw $v0, %lo(view_turn_matrix)($v0)
    ori $t0, $t0, 0x604
    lui $a3, 0x4                         # 0x00040200
    sw $a1, 0x8($v1)
    sw $a2, 0x10($v1)
    sw $v0, 0xC($v1)
    sw $a0, 0x4($v1)
    lw $a0, 0x0($s1)
    ori $a3, $a3, 0x200
    addiu $v0, $v1, 0x8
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
    sw $t0, 0x18($v1)
    sw $a3, 0x1C($v1)
    sw $a0, 0x14($v1)
19:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80067EDC SmallFadedPictureShow
# WHAT IT DOES: Asks for a picture that can fade to be drawn in a view at a quarter of the size.
# HOW: Forgets its matrix and asks for the draw in its layer.
# Entry: the view, the picture. Exit: nothing.
.section .text.SmallFadedPictureShow, "ax", @progbits
.globl SmallFadedPictureShow
SmallFadedPictureShow:
    addiu $sp, $sp, -0x18
    addu $a3, $a1, $zero
    andi $a0, $a0, 0xFFFF
    li $a1, 0x6
    lui $a2, %hi(SmallFadedPictureDraw)
    addiu $a2, $a2, %lo(SmallFadedPictureDraw)
    sw $ra, 0x10($sp)
    jal DrawAdd
     sw $zero, 0x1C($a3)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80067F0C WorldPictureSetFrame
# WHAT IT DOES: Gives a picture of the course a frame of a sheet.
# HOW: Looks it up and copies where it lies and its size.
# Entry: the picture, the sheet, the frame. Exit: the picture's texels, palette and size.
.section .text.WorldPictureSetFrame, "ax", @progbits
.globl WorldPictureSetFrame
WorldPictureSetFrame:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    addu $a0, $a1, $zero
    andi $a1, $a2, 0xFFFF
    sw $ra, 0x24($sp)
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lw $v0, 0x10($sp)
    sw $v0, 0x10($s0)
    lw $v0, 0x14($sp)
    sw $v0, 0x14($s0)
    lhu $v0, 0x18($sp)
    sb $v0, 0x18($s0)
    lhu $v0, 0x1A($sp)
    sb $v0, 0x19($s0)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80067F5C WorldPictureSetFrameColours
# WHAT IT DOES: Gives a picture of the course a frame of a sheet in the colours of a palette of choice.
# HOW: As WorldPictureSetFrame, with the palette's number in place of the frame's own.
# Entry: the picture, the sheet, the frame, the palette. Exit: the picture's texels, palette and size.
.section .text.WorldPictureSetFrameColours, "ax", @progbits
.globl WorldPictureSetFrameColours
WorldPictureSetFrameColours:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    addu $a0, $a1, $zero
    andi $a1, $a2, 0xFFFF
    andi $a2, $a3, 0xFF
    sw $ra, 0x24($sp)
    jal SheetFindRecolored
     addiu $a3, $sp, 0x10
    lw $v0, 0x10($sp)
    sw $v0, 0x10($s0)
    lw $v0, 0x14($sp)
    sw $v0, 0x14($s0)
    lhu $v0, 0x18($sp)
    sb $v0, 0x18($s0)
    lhu $v0, 0x1A($sp)
    sb $v0, 0x19($s0)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28
