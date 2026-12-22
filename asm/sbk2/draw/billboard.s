# Sprites that stand in the world and always face the viewer, and the
# animations they play. A sheet's kind gives its file in the ROM and its
# animations; an animation is a row of steps, each a picture and how long it
# stays.

.set noreorder
.set noat
.set nomacro

# @routine 800084F0 SheetKindCount
# WHAT IT DOES: Tells how many kinds of sheets there are.
# HOW: Returns the number.
# Entry: nothing. Exit: 10.
.section .text.SheetKindCount, "ax", @progbits
.globl SheetKindCount
SheetKindCount:
    jr $ra
     li $v0, 0xA

# @routine 800084F8 SheetAnimationCount
# WHAT IT DOES: Tells how many animations a kind of sheet has. Nothing is known to reach it.
# HOW: Reads the table.
# Entry: the kind. Exit: how many.
.section .text.SheetAnimationCount, "ax", @progbits
.globl SheetAnimationCount
SheetAnimationCount:
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    lui $at, %hi(sheet_kinds+0x10)
    addu $at, $at, $v0
    jr $ra
     lh $v0, %lo(sheet_kinds+0x10)($at)

# @routine 80008514 BillboardDraw
# WHAT IT DOES: Draws a picture in the world, facing the viewer.
# HOW: Not if its place is too far off. What the one before has set up and loaded is not sent again; the palette always is.
#   The four matrices are made at the first of the frame's drawings.
# Entry: the billboard. Exit: nothing.
.section .text.BillboardDraw, "ax", @progbits
.globl BillboardDraw
BillboardDraw:
    addiu $sp, $sp, -0x58
    sw $s2, 0x48($sp)
    addu $s2, $a0, $zero
    addiu $a0, $s2, 0x4
    sw $ra, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s1, 0x44($sp)
    jal PlaceTooFar
     sw $s0, 0x40($sp)
    bne $v0, $zero, 29f
     nop
    lw $a0, 0x10($s2)
    lhu $a1, 0x14($s2)
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lh $v0, 0x32($s2)
    lw $v1, 0x14($sp)
    lui $a0, %hi(drawn_last)
    lh $a0, %lo(drawn_last)($a0)
    sll $v0, $v0, 5
    addu $t4, $v1, $v0
    li $v0, 0x202
    beq $a0, $v0, 9f
     addu $t3, $zero, $zero
    lhu $v1, 0x18($sp)
1:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 2f
     nop
    addiu $t3, $t3, 0x1
    slti $v0, $t3, 0x10
    bne $v0, $zero, 1b
     sra $v1, $v1, 1
2:
    lhu $v1, 0x1A($sp)
    addu $t2, $zero, $zero
3:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 4f
     nop
    addiu $t2, $t2, 0x1
    slti $v0, $t2, 0x10
    bne $v0, $zero, 3b
     sra $v1, $v1, 1
4:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    lui $a1, 0x708                       # 0x07080200
    lui $v0, 0xDE00                      # 0xDE000000
    ori $a1, $a1, 0x200
    andi $v1, $t2, 0xF
    sw $v0, 0x0($a0)
    lui $v0, %hi(billboard_setup_list)
    addiu $v0, $v0, %lo(billboard_setup_list)
    sw $v0, 0x4($a0)
    lui $v0, 0xFD50                      # 0xFD500000
    sw $v0, 0x8($a0)
    lw $a2, 0x10($sp)
    sll $v1, $v1, 14
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x10($a0)
    andi $v0, $t3, 0xF
    sll $v0, $v0, 4
    or $v0, $v0, $a1
    or $v1, $v1, $v0
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x18($a0)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v0, 0x20($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x20
    addu $a3, $v0, $zero
    sw $v1, 0x14($a0)
    sw $zero, 0x1C($a0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a2, 0xC($a0)
    lhu $v1, 0x18($sp)
    addiu $a0, $a0, 0x28
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    srl $a0, $v1, 4
    beq $a0, $zero, 5f
     li $a2, 0x800
    addiu $a2, $a0, 0x7FF
5:
    lhu $v0, 0x1A($sp)
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 6f
     li $v1, 0x7FF
6:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a0, $zero, 18f
     or $a1, $v0, $v1
    div $zero, $a2, $a0
    bne $a0, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $a0, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 8f
     nop
    break 6
8:
    mflo $v0
    nop
    nop
    j 19f
     andi $v0, $v0, 0xFFF
9:
    lui $v1, %hi(billboard_loaded)
    lw $v1, %lo(billboard_loaded)($v1)
    lw $v0, 0x10($sp)
    beq $v1, $v0, 20f
     lui $a1, 0xF500                      # 0xF5000000
    lhu $v1, 0x18($sp)
10:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 11f
     nop
    addiu $t3, $t3, 0x1
    slti $v0, $t3, 0x10
    bne $v0, $zero, 10b
     sra $v1, $v1, 1
11:
    lhu $v1, 0x1A($sp)
    addu $t2, $zero, $zero
12:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 13f
     nop
    addiu $t2, $t2, 0x1
    slti $v0, $t2, 0x10
    bne $v0, $zero, 12b
     sra $v1, $v1, 1
13:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    lui $a1, 0x708                       # 0x07080200
    lui $v0, 0xE700                      # 0xE7000000
    ori $a1, $a1, 0x200
    andi $v1, $t2, 0xF
    sw $v0, 0x0($a0)
    lui $v0, 0xFD50                      # 0xFD500000
    sw $zero, 0x4($a0)
    sw $v0, 0x8($a0)
    lw $a2, 0x10($sp)
    sll $v1, $v1, 14
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x10($a0)
    andi $v0, $t3, 0xF
    sll $v0, $v0, 4
    or $v0, $v0, $a1
    or $v1, $v1, $v0
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x18($a0)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v0, 0x20($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x20
    addu $a3, $v0, $zero
    sw $v1, 0x14($a0)
    sw $zero, 0x1C($a0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a2, 0xC($a0)
    lhu $v1, 0x18($sp)
    addiu $a0, $a0, 0x28
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    srl $a0, $v1, 4
    beq $a0, $zero, 14f
     li $a2, 0x800
    addiu $a2, $a0, 0x7FF
14:
    lhu $v0, 0x1A($sp)
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 15f
     li $v1, 0x7FF
15:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a0, $zero, 18f
     or $a1, $v0, $v1
    div $zero, $a2, $a0
    bne $a0, $zero, 16f
     nop
    break 7
16:
    li $at, -0x1
    bne $a0, $at, 17f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 17f
     nop
    break 6
17:
    mflo $v0
    nop
    nop
    j 19f
     andi $v0, $v0, 0xFFF
18:
    andi $v0, $a2, 0xFFF
19:
    or $v0, $a1, $v0
    lui $a2, 0x8                         # 0x00080200
    ori $a2, $a2, 0x200
    lui $t0, 0xF500                      # 0xF5000100
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    ori $t0, $t0, 0x100
    lui $t1, 0x703                       # 0x07030000
    sw $v0, 0x4($a3)
    lui $a3, 0xE700                      # 0xE7000000
    andi $a0, $t2, 0xF
    sll $a0, $a0, 14
    andi $v0, $t3, 0xF
    sll $v0, $v0, 4
    or $v0, $v0, $a2
    sw $a3, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v1, 0x18($sp)
    or $a0, $a0, $v0
    lui $v0, 0xF200                      # 0xF2000000
    sw $v0, 0x10($a1)
    lui $v0, 0xF540                      # 0xF5400000
    sw $a0, 0xC($a1)
    srl $v1, $v1, 1
    addiu $v1, $v1, 0x7
    sra $v1, $v1, 3
    andi $v1, $v1, 0x1FF
    sll $v1, $v1, 9
    or $v1, $v1, $v0
    sw $v1, 0x8($a1)
    lhu $v1, 0x18($sp)
    lhu $a0, 0x1A($sp)
    ori $t1, $t1, 0xC000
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
    lui $v0, 0xFD10                      # 0xFD100000
    sw $v0, 0x18($a1)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x20($a1)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x2C($a1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x30($a1)
    lui $v0, 0xF000                      # 0xF0000000
    sw $t4, 0x1C($a1)
    sw $zero, 0x24($a1)
    sw $t0, 0x28($a1)
    sw $zero, 0x34($a1)
    sw $v0, 0x38($a1)
    sw $t1, 0x3C($a1)
    sw $a3, 0x40($a1)
    sw $zero, 0x44($a1)
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $a0, $a0, -0x1
    sll $a0, $a0, 2
    andi $a0, $a0, 0xFFF
    or $v1, $v1, $a0
    j 21f
     sw $v1, 0x14($a1)
20:
    ori $a1, $a1, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a2, 0x703                       # 0x0703C000
    ori $a2, $a2, 0xC000
    lui $a0, 0xE700                      # 0xE7000000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x8($v0)
    addiu $v1, $v0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE800                      # 0xE8000000
    sw $v1, 0x10($v0)
    addiu $v1, $v0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0x700                       # 0x07000000
    sw $v1, 0x1C($v0)
    addiu $v1, $v0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x20($v0)
    addiu $v1, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF000                      # 0xF0000000
    sw $v1, 0x28($v0)
    addiu $v1, $v0, 0x38
    sw $a0, 0x0($v0)
    sw $zero, 0x4($v0)
    sw $t4, 0xC($v0)
    sw $zero, 0x14($v0)
    sw $a1, 0x18($v0)
    sw $zero, 0x24($v0)
    sw $a2, 0x2C($v0)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a0, 0x30($v0)
    sw $zero, 0x34($v0)
21:
    lui $a0, %hi(billboard_loaded)
    addiu $a0, $a0, %lo(billboard_loaded)
    addiu $a1, $sp, 0x10
    li $v0, 0x202
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x18($s2)
    bne $v0, $zero, 22f
     nop
    jal PictureAlloc
     li $a0, 0x40
    sw $v0, 0x18($s2)
22:
    lw $v0, 0x1C($s2)
    bne $v0, $zero, 23f
     nop
    jal PictureAlloc
     li $a0, 0x40
    sw $v0, 0x1C($s2)
23:
    lw $v0, 0x20($s2)
    bne $v0, $zero, 24f
     nop
    jal PictureAlloc
     li $a0, 0x40
    sw $v0, 0x20($s2)
24:
    lw $v0, 0x24($s2)
    bne $v0, $zero, 25f
     nop
    jal PictureAlloc
     li $a0, 0x40
    sw $v0, 0x24($s2)
25:
    lw $v0, 0x18($s2)
    beq $v0, $zero, 29f
     nop
    lw $v0, 0x1C($s2)
    beq $v0, $zero, 29f
     nop
    lw $v0, 0x20($s2)
    beq $v0, $zero, 29f
     nop
    lw $v0, 0x24($s2)
    beq $v0, $zero, 29f
     addiu $s1, $sp, 0x20
    addu $a0, $s1, $zero
    lui $s3, %hi(identity_matrix)
    addiu $s3, $s3, %lo(identity_matrix)
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0x20
    lui $s0, %hi(ground_pull_x)
    addiu $s0, $s0, %lo(ground_pull_x)
    addu $a0, $s0, $zero
    addiu $a1, $s2, 0x4
    jal memcpy
     li $a2, 0xC
    lw $a1, 0x18($s2)
    jal MatrixFromXform
     addiu $a0, $s0, -0x14
    addu $a0, $s1, $zero
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0x20
    lw $v0, 0x28($s2)
    bltzl $v0, 26f
     addiu $v0, $v0, 0x3
26:
    lw $a2, 0x2C($s2)
    sll $v0, $v0, 14
    bgez $a2, 27f
     sra $a1, $v0, 16
    addiu $a2, $a2, 0x3
27:
    addu $a0, $s1, $zero
    sll $a2, $a2, 14
    sra $a2, $a2, 16
    jal TurnScale
     li $a3, 0x2000
    lw $a1, 0x1C($s2)
    jal MatrixFromXform
     addu $a0, $s1, $zero
    addu $a0, $s1, $zero
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0x20
    lbu $v0, 0x17($s2)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 28f
     nop
    addu $a0, $s1, $zero
    jal TurnY
     li $a1, 0x1000
28:
    lw $a1, 0x20($s2)
    jal MatrixFromXform
     addu $a0, $s1, $zero
    addu $a0, $s1, $zero
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0x20
    lhu $a1, 0x30($s2)
    jal TurnZ
     addu $a0, $s1, $zero
    lw $a1, 0x24($s2)
    jal MatrixFromXform
     addu $a0, $s1, $zero
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a0, %hi(view_turn_matrix)
    lw $a0, %lo(view_turn_matrix)($a0)
    lui $v1, 0xDA38                      # 0xDA380003
    ori $v1, $v1, 0x3
    sw $v1, 0x0($v0)
    lw $a1, 0x18($s2)
    lui $v1, 0xDA38                      # 0xDA380001
    ori $v1, $v1, 0x1
    sw $v1, 0x8($v0)
    sw $a0, 0xC($v0)
    sw $v1, 0x10($v0)
    sw $a1, 0x4($v0)
    lw $a0, 0x1C($s2)
    lui $a3, 0x600                       # 0x06000604
    sw $v1, 0x18($v0)
    sw $a0, 0x14($v0)
    lw $a0, 0x20($s2)
    ori $a3, $a3, 0x604
    lui $a2, 0x4                         # 0x00040000
    sw $v1, 0x20($v0)
    sw $a0, 0x1C($v0)
    lw $v1, 0x24($s2)
    lui $a1, 0x100                       # 0x01004008
    ori $a1, $a1, 0x4008
    sw $a1, 0x28($v0)
    sw $v1, 0x24($v0)
    lw $a0, 0x0($s2)
    ori $a2, $a2, 0x200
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
    addiu $v1, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x38
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a3, 0x30($v0)
    sw $a2, 0x34($v0)
    sw $a0, 0x2C($v0)
29:
    lw $ra, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80008D18 BillboardDrawFaded
# WHAT IT DOES: Draws a picture that can be seen through.
# HOW: As BillboardDraw with another set-up; the environment colour's alpha is the picture's.
# Entry: the billboard. Exit: nothing.
.section .text.BillboardDrawFaded, "ax", @progbits
.globl BillboardDrawFaded
BillboardDrawFaded:
    addiu $sp, $sp, -0x58
    sw $s2, 0x48($sp)
    addu $s2, $a0, $zero
    addiu $a0, $s2, 0x4
    sw $ra, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s1, 0x44($sp)
    jal PlaceTooFar
     sw $s0, 0x40($sp)
    bne $v0, $zero, 29f
     nop
    lw $a0, 0x10($s2)
    lhu $a1, 0x14($s2)
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lh $v0, 0x32($s2)
    lw $v1, 0x14($sp)
    lui $a0, %hi(drawn_last)
    lh $a0, %lo(drawn_last)($a0)
    sll $v0, $v0, 5
    addu $t4, $v1, $v0
    li $v0, 0x203
    beq $a0, $v0, 9f
     addu $t3, $zero, $zero
    lhu $v1, 0x18($sp)
1:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 2f
     nop
    addiu $t3, $t3, 0x1
    slti $v0, $t3, 0x10
    bne $v0, $zero, 1b
     sra $v1, $v1, 1
2:
    lhu $v1, 0x1A($sp)
    addu $t2, $zero, $zero
3:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 4f
     nop
    addiu $t2, $t2, 0x1
    slti $v0, $t2, 0x10
    bne $v0, $zero, 3b
     sra $v1, $v1, 1
4:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    lui $a1, 0x708                       # 0x07080200
    lui $v0, 0xDE00                      # 0xDE000000
    ori $a1, $a1, 0x200
    andi $v1, $t2, 0xF
    sw $v0, 0x0($a0)
    lui $v0, %hi(billboard_faded_setup_list)
    addiu $v0, $v0, %lo(billboard_faded_setup_list)
    sw $v0, 0x4($a0)
    lui $v0, 0xFD50                      # 0xFD500000
    sw $v0, 0x8($a0)
    lw $a2, 0x10($sp)
    sll $v1, $v1, 14
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x10($a0)
    andi $v0, $t3, 0xF
    sll $v0, $v0, 4
    or $v0, $v0, $a1
    or $v1, $v1, $v0
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x18($a0)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v0, 0x20($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x20
    addu $a3, $v0, $zero
    sw $v1, 0x14($a0)
    sw $zero, 0x1C($a0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a2, 0xC($a0)
    lhu $v1, 0x18($sp)
    addiu $a0, $a0, 0x28
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    srl $a0, $v1, 4
    beq $a0, $zero, 5f
     li $a2, 0x800
    addiu $a2, $a0, 0x7FF
5:
    lhu $v0, 0x1A($sp)
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 6f
     li $v1, 0x7FF
6:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a0, $zero, 18f
     or $a1, $v0, $v1
    div $zero, $a2, $a0
    bne $a0, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $a0, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 8f
     nop
    break 6
8:
    mflo $v0
    nop
    nop
    j 19f
     andi $v0, $v0, 0xFFF
9:
    lui $v1, %hi(billboard_loaded)
    lw $v1, %lo(billboard_loaded)($v1)
    lw $v0, 0x10($sp)
    beq $v1, $v0, 20f
     lui $a1, 0xF500                      # 0xF5000000
    lhu $v1, 0x18($sp)
10:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 11f
     nop
    addiu $t3, $t3, 0x1
    slti $v0, $t3, 0x10
    bne $v0, $zero, 10b
     sra $v1, $v1, 1
11:
    lhu $v1, 0x1A($sp)
    addu $t2, $zero, $zero
12:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 13f
     nop
    addiu $t2, $t2, 0x1
    slti $v0, $t2, 0x10
    bne $v0, $zero, 12b
     sra $v1, $v1, 1
13:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    lui $a1, 0x708                       # 0x07080200
    lui $v0, 0xE700                      # 0xE7000000
    ori $a1, $a1, 0x200
    andi $v1, $t2, 0xF
    sw $v0, 0x0($a0)
    lui $v0, 0xFD50                      # 0xFD500000
    sw $zero, 0x4($a0)
    sw $v0, 0x8($a0)
    lw $a2, 0x10($sp)
    sll $v1, $v1, 14
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x10($a0)
    andi $v0, $t3, 0xF
    sll $v0, $v0, 4
    or $v0, $v0, $a1
    or $v1, $v1, $v0
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x18($a0)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v0, 0x20($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x20
    addu $a3, $v0, $zero
    sw $v1, 0x14($a0)
    sw $zero, 0x1C($a0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a2, 0xC($a0)
    lhu $v1, 0x18($sp)
    addiu $a0, $a0, 0x28
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    srl $a0, $v1, 4
    beq $a0, $zero, 14f
     li $a2, 0x800
    addiu $a2, $a0, 0x7FF
14:
    lhu $v0, 0x1A($sp)
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 15f
     li $v1, 0x7FF
15:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a0, $zero, 18f
     or $a1, $v0, $v1
    div $zero, $a2, $a0
    bne $a0, $zero, 16f
     nop
    break 7
16:
    li $at, -0x1
    bne $a0, $at, 17f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 17f
     nop
    break 6
17:
    mflo $v0
    nop
    nop
    j 19f
     andi $v0, $v0, 0xFFF
18:
    andi $v0, $a2, 0xFFF
19:
    or $v0, $a1, $v0
    lui $a2, 0x8                         # 0x00080200
    ori $a2, $a2, 0x200
    lui $t0, 0xF500                      # 0xF5000100
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    ori $t0, $t0, 0x100
    lui $t1, 0x703                       # 0x07030000
    sw $v0, 0x4($a3)
    lui $a3, 0xE700                      # 0xE7000000
    andi $a0, $t2, 0xF
    sll $a0, $a0, 14
    andi $v0, $t3, 0xF
    sll $v0, $v0, 4
    or $v0, $v0, $a2
    sw $a3, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v1, 0x18($sp)
    or $a0, $a0, $v0
    lui $v0, 0xF200                      # 0xF2000000
    sw $v0, 0x10($a1)
    lui $v0, 0xF540                      # 0xF5400000
    sw $a0, 0xC($a1)
    srl $v1, $v1, 1
    addiu $v1, $v1, 0x7
    sra $v1, $v1, 3
    andi $v1, $v1, 0x1FF
    sll $v1, $v1, 9
    or $v1, $v1, $v0
    sw $v1, 0x8($a1)
    lhu $v1, 0x18($sp)
    lhu $a0, 0x1A($sp)
    ori $t1, $t1, 0xC000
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
    lui $v0, 0xFD10                      # 0xFD100000
    sw $v0, 0x18($a1)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x20($a1)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x2C($a1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x30($a1)
    lui $v0, 0xF000                      # 0xF0000000
    sw $t4, 0x1C($a1)
    sw $zero, 0x24($a1)
    sw $t0, 0x28($a1)
    sw $zero, 0x34($a1)
    sw $v0, 0x38($a1)
    sw $t1, 0x3C($a1)
    sw $a3, 0x40($a1)
    sw $zero, 0x44($a1)
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $a0, $a0, -0x1
    sll $a0, $a0, 2
    andi $a0, $a0, 0xFFF
    or $v1, $v1, $a0
    j 21f
     sw $v1, 0x14($a1)
20:
    ori $a1, $a1, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a2, 0x703                       # 0x0703C000
    ori $a2, $a2, 0xC000
    lui $a0, 0xE700                      # 0xE7000000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x8($v0)
    addiu $v1, $v0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE800                      # 0xE8000000
    sw $v1, 0x10($v0)
    addiu $v1, $v0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0x700                       # 0x07000000
    sw $v1, 0x1C($v0)
    addiu $v1, $v0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x20($v0)
    addiu $v1, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF000                      # 0xF0000000
    sw $v1, 0x28($v0)
    addiu $v1, $v0, 0x38
    sw $a0, 0x0($v0)
    sw $zero, 0x4($v0)
    sw $t4, 0xC($v0)
    sw $zero, 0x14($v0)
    sw $a1, 0x18($v0)
    sw $zero, 0x24($v0)
    sw $a2, 0x2C($v0)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a0, 0x30($v0)
    sw $zero, 0x34($v0)
21:
    lui $a0, %hi(billboard_loaded)
    addiu $a0, $a0, %lo(billboard_loaded)
    addiu $a1, $sp, 0x10
    li $v0, 0x203
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    jal memcpy
     li $a2, 0xC
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFB00                      # 0xFB000000
    sw $v0, 0x0($a0)
    lbu $v0, 0x16($s2)
    li $v1, -0x100
    or $v0, $v0, $v1
    sw $v0, 0x4($a0)
    lw $v0, 0x18($s2)
    bne $v0, $zero, 22f
     nop
    jal PictureAlloc
     li $a0, 0x40
    sw $v0, 0x18($s2)
22:
    lw $v0, 0x1C($s2)
    bne $v0, $zero, 23f
     nop
    jal PictureAlloc
     li $a0, 0x40
    sw $v0, 0x1C($s2)
23:
    lw $v0, 0x20($s2)
    bne $v0, $zero, 24f
     nop
    jal PictureAlloc
     li $a0, 0x40
    sw $v0, 0x20($s2)
24:
    lw $v0, 0x24($s2)
    bne $v0, $zero, 25f
     nop
    jal PictureAlloc
     li $a0, 0x40
    sw $v0, 0x24($s2)
25:
    lw $v0, 0x18($s2)
    beq $v0, $zero, 29f
     nop
    lw $v0, 0x1C($s2)
    beq $v0, $zero, 29f
     nop
    lw $v0, 0x20($s2)
    beq $v0, $zero, 29f
     nop
    lw $v0, 0x24($s2)
    beq $v0, $zero, 29f
     addiu $s1, $sp, 0x20
    addu $a0, $s1, $zero
    lui $s3, %hi(identity_matrix)
    addiu $s3, $s3, %lo(identity_matrix)
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0x20
    lui $s0, %hi(ground_pull_x)
    addiu $s0, $s0, %lo(ground_pull_x)
    addu $a0, $s0, $zero
    addiu $a1, $s2, 0x4
    jal memcpy
     li $a2, 0xC
    lw $a1, 0x18($s2)
    jal MatrixFromXform
     addiu $a0, $s0, -0x14
    addu $a0, $s1, $zero
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0x20
    lw $v0, 0x28($s2)
    bltzl $v0, 26f
     addiu $v0, $v0, 0x3
26:
    lw $a2, 0x2C($s2)
    sll $v0, $v0, 14
    bgez $a2, 27f
     sra $a1, $v0, 16
    addiu $a2, $a2, 0x3
27:
    addu $a0, $s1, $zero
    sll $a2, $a2, 14
    sra $a2, $a2, 16
    jal TurnScale
     li $a3, 0x2000
    lw $a1, 0x1C($s2)
    jal MatrixFromXform
     addu $a0, $s1, $zero
    addu $a0, $s1, $zero
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0x20
    lbu $v0, 0x17($s2)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 28f
     nop
    addu $a0, $s1, $zero
    jal TurnY
     li $a1, 0x1000
28:
    lw $a1, 0x20($s2)
    jal MatrixFromXform
     addu $a0, $s1, $zero
    addu $a0, $s1, $zero
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0x20
    lhu $a1, 0x30($s2)
    jal TurnZ
     addu $a0, $s1, $zero
    lw $a1, 0x24($s2)
    jal MatrixFromXform
     addu $a0, $s1, $zero
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a0, %hi(view_turn_matrix)
    lw $a0, %lo(view_turn_matrix)($a0)
    lui $v1, 0xDA38                      # 0xDA380003
    ori $v1, $v1, 0x3
    sw $v1, 0x0($v0)
    lw $a1, 0x18($s2)
    lui $v1, 0xDA38                      # 0xDA380001
    ori $v1, $v1, 0x1
    sw $v1, 0x8($v0)
    sw $a0, 0xC($v0)
    sw $v1, 0x10($v0)
    sw $a1, 0x4($v0)
    lw $a0, 0x1C($s2)
    lui $a3, 0x600                       # 0x06000604
    sw $v1, 0x18($v0)
    sw $a0, 0x14($v0)
    lw $a0, 0x20($s2)
    ori $a3, $a3, 0x604
    lui $a2, 0x4                         # 0x00040000
    sw $v1, 0x20($v0)
    sw $a0, 0x1C($v0)
    lw $v1, 0x24($s2)
    lui $a1, 0x100                       # 0x01004008
    ori $a1, $a1, 0x4008
    sw $a1, 0x28($v0)
    sw $v1, 0x24($v0)
    lw $a0, 0x0($s2)
    ori $a2, $a2, 0x200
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
    addiu $v1, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x38
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a3, 0x30($v0)
    sw $a2, 0x34($v0)
    sw $a0, 0x2C($v0)
29:
    lw $ra, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80009548 BillboardDrawTurned
# WHAT IT DOES: Draws a picture that can be seen through on something that is turned.
# HOW: As BillboardDrawFaded, but it takes a whole turn and place of its own.
# Entry: the billboard. Exit: nothing.
.section .text.BillboardDrawTurned, "ax", @progbits
.globl BillboardDrawTurned
BillboardDrawTurned:
    addiu $sp, $sp, -0x50
    sw $s1, 0x44($sp)
    addu $s1, $a0, $zero
    addiu $a0, $s1, 0x4
    sw $ra, 0x4C($sp)
    sw $s2, 0x48($sp)
    jal PlaceTooFar
     sw $s0, 0x40($sp)
    bne $v0, $zero, 29f
     nop
    lw $a0, 0x10($s1)
    lhu $a1, 0x14($s1)
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lh $v0, 0x32($s1)
    lw $v1, 0x14($sp)
    lui $a0, %hi(drawn_last)
    lh $a0, %lo(drawn_last)($a0)
    sll $v0, $v0, 5
    addu $t4, $v1, $v0
    li $v0, 0x203
    beq $a0, $v0, 9f
     addu $t3, $zero, $zero
    lhu $v1, 0x18($sp)
1:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 2f
     nop
    addiu $t3, $t3, 0x1
    slti $v0, $t3, 0x10
    bne $v0, $zero, 1b
     sra $v1, $v1, 1
2:
    lhu $v1, 0x1A($sp)
    addu $t2, $zero, $zero
3:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 4f
     nop
    addiu $t2, $t2, 0x1
    slti $v0, $t2, 0x10
    bne $v0, $zero, 3b
     sra $v1, $v1, 1
4:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    lui $a1, 0x708                       # 0x07080200
    lui $v0, 0xDE00                      # 0xDE000000
    ori $a1, $a1, 0x200
    andi $v1, $t2, 0xF
    sw $v0, 0x0($a0)
    lui $v0, %hi(billboard_faded_setup_list)
    addiu $v0, $v0, %lo(billboard_faded_setup_list)
    sw $v0, 0x4($a0)
    lui $v0, 0xFD50                      # 0xFD500000
    sw $v0, 0x8($a0)
    lw $a2, 0x10($sp)
    sll $v1, $v1, 14
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x10($a0)
    andi $v0, $t3, 0xF
    sll $v0, $v0, 4
    or $v0, $v0, $a1
    or $v1, $v1, $v0
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x18($a0)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v0, 0x20($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x20
    addu $a3, $v0, $zero
    sw $v1, 0x14($a0)
    sw $zero, 0x1C($a0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a2, 0xC($a0)
    lhu $v1, 0x18($sp)
    addiu $a0, $a0, 0x28
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    srl $a0, $v1, 4
    beq $a0, $zero, 5f
     li $a2, 0x800
    addiu $a2, $a0, 0x7FF
5:
    lhu $v0, 0x1A($sp)
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 6f
     li $v1, 0x7FF
6:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a0, $zero, 18f
     or $a1, $v0, $v1
    div $zero, $a2, $a0
    bne $a0, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $a0, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 8f
     nop
    break 6
8:
    mflo $v0
    nop
    nop
    j 19f
     andi $v0, $v0, 0xFFF
9:
    lui $v1, %hi(billboard_loaded)
    lw $v1, %lo(billboard_loaded)($v1)
    lw $v0, 0x10($sp)
    beq $v1, $v0, 20f
     lui $a1, 0xF500                      # 0xF5000000
    lhu $v1, 0x18($sp)
10:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 11f
     nop
    addiu $t3, $t3, 0x1
    slti $v0, $t3, 0x10
    bne $v0, $zero, 10b
     sra $v1, $v1, 1
11:
    lhu $v1, 0x1A($sp)
    addu $t2, $zero, $zero
12:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 13f
     nop
    addiu $t2, $t2, 0x1
    slti $v0, $t2, 0x10
    bne $v0, $zero, 12b
     sra $v1, $v1, 1
13:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    lui $a1, 0x708                       # 0x07080200
    lui $v0, 0xE700                      # 0xE7000000
    ori $a1, $a1, 0x200
    andi $v1, $t2, 0xF
    sw $v0, 0x0($a0)
    lui $v0, 0xFD50                      # 0xFD500000
    sw $zero, 0x4($a0)
    sw $v0, 0x8($a0)
    lw $a2, 0x10($sp)
    sll $v1, $v1, 14
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x10($a0)
    andi $v0, $t3, 0xF
    sll $v0, $v0, 4
    or $v0, $v0, $a1
    or $v1, $v1, $v0
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x18($a0)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v0, 0x20($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x20
    addu $a3, $v0, $zero
    sw $v1, 0x14($a0)
    sw $zero, 0x1C($a0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a2, 0xC($a0)
    lhu $v1, 0x18($sp)
    addiu $a0, $a0, 0x28
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    srl $a0, $v1, 4
    beq $a0, $zero, 14f
     li $a2, 0x800
    addiu $a2, $a0, 0x7FF
14:
    lhu $v0, 0x1A($sp)
    mult $v1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 15f
     li $v1, 0x7FF
15:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a0, $zero, 18f
     or $a1, $v0, $v1
    div $zero, $a2, $a0
    bne $a0, $zero, 16f
     nop
    break 7
16:
    li $at, -0x1
    bne $a0, $at, 17f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 17f
     nop
    break 6
17:
    mflo $v0
    nop
    nop
    j 19f
     andi $v0, $v0, 0xFFF
18:
    andi $v0, $a2, 0xFFF
19:
    or $v0, $a1, $v0
    lui $a2, 0x8                         # 0x00080200
    ori $a2, $a2, 0x200
    lui $t0, 0xF500                      # 0xF5000100
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    ori $t0, $t0, 0x100
    lui $t1, 0x703                       # 0x07030000
    sw $v0, 0x4($a3)
    lui $a3, 0xE700                      # 0xE7000000
    andi $a0, $t2, 0xF
    sll $a0, $a0, 14
    andi $v0, $t3, 0xF
    sll $v0, $v0, 4
    or $v0, $v0, $a2
    sw $a3, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v1, 0x18($sp)
    or $a0, $a0, $v0
    lui $v0, 0xF200                      # 0xF2000000
    sw $v0, 0x10($a1)
    lui $v0, 0xF540                      # 0xF5400000
    sw $a0, 0xC($a1)
    srl $v1, $v1, 1
    addiu $v1, $v1, 0x7
    sra $v1, $v1, 3
    andi $v1, $v1, 0x1FF
    sll $v1, $v1, 9
    or $v1, $v1, $v0
    sw $v1, 0x8($a1)
    lhu $v1, 0x18($sp)
    lhu $a0, 0x1A($sp)
    ori $t1, $t1, 0xC000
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
    lui $v0, 0xFD10                      # 0xFD100000
    sw $v0, 0x18($a1)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x20($a1)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x2C($a1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x30($a1)
    lui $v0, 0xF000                      # 0xF0000000
    sw $t4, 0x1C($a1)
    sw $zero, 0x24($a1)
    sw $t0, 0x28($a1)
    sw $zero, 0x34($a1)
    sw $v0, 0x38($a1)
    sw $t1, 0x3C($a1)
    sw $a3, 0x40($a1)
    sw $zero, 0x44($a1)
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $a0, $a0, -0x1
    sll $a0, $a0, 2
    andi $a0, $a0, 0xFFF
    or $v1, $v1, $a0
    j 21f
     sw $v1, 0x14($a1)
20:
    ori $a1, $a1, 0x100
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a2, 0x703                       # 0x0703C000
    ori $a2, $a2, 0xC000
    lui $a0, 0xE700                      # 0xE7000000
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xFD10                      # 0xFD100000
    sw $v1, 0x8($v0)
    addiu $v1, $v0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE800                      # 0xE8000000
    sw $v1, 0x10($v0)
    addiu $v1, $v0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0x700                       # 0x07000000
    sw $v1, 0x1C($v0)
    addiu $v1, $v0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x20($v0)
    addiu $v1, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xF000                      # 0xF0000000
    sw $v1, 0x28($v0)
    addiu $v1, $v0, 0x38
    sw $a0, 0x0($v0)
    sw $zero, 0x4($v0)
    sw $t4, 0xC($v0)
    sw $zero, 0x14($v0)
    sw $a1, 0x18($v0)
    sw $zero, 0x24($v0)
    sw $a2, 0x2C($v0)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a0, 0x30($v0)
    sw $zero, 0x34($v0)
21:
    lui $a0, %hi(billboard_loaded)
    addiu $a0, $a0, %lo(billboard_loaded)
    addiu $a1, $sp, 0x10
    li $v0, 0x203
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    jal memcpy
     li $a2, 0xC
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFB00                      # 0xFB000000
    sw $v0, 0x0($a0)
    lbu $v0, 0x16($s1)
    li $v1, -0x100
    or $v0, $v0, $v1
    sw $v0, 0x4($a0)
    lw $v0, 0x18($s1)
    bne $v0, $zero, 22f
     nop
    jal PictureAlloc
     li $a0, 0x40
    sw $v0, 0x18($s1)
22:
    lw $v0, 0x1C($s1)
    bne $v0, $zero, 23f
     nop
    jal PictureAlloc
     li $a0, 0x40
    sw $v0, 0x1C($s1)
23:
    lw $v0, 0x20($s1)
    bne $v0, $zero, 24f
     nop
    jal PictureAlloc
     li $a0, 0x40
    sw $v0, 0x20($s1)
24:
    lw $v0, 0x24($s1)
    bne $v0, $zero, 25f
     nop
    jal PictureAlloc
     li $a0, 0x40
    sw $v0, 0x24($s1)
25:
    lw $v0, 0x18($s1)
    beq $v0, $zero, 29f
     nop
    lw $v0, 0x1C($s1)
    beq $v0, $zero, 29f
     nop
    lw $v0, 0x20($s1)
    beq $v0, $zero, 29f
     nop
    lw $v0, 0x24($s1)
    beq $v0, $zero, 29f
     addiu $s0, $sp, 0x20
    addu $a0, $s0, $zero
    lui $s2, %hi(identity_matrix)
    addiu $s2, $s2, %lo(identity_matrix)
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0x20
    lw $a1, 0x18($s1)
    jal MatrixFromXform
     addiu $a0, $s1, 0x34
    addu $a0, $s0, $zero
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0x20
    lw $v0, 0x28($s1)
    bltzl $v0, 26f
     addiu $v0, $v0, 0x3
26:
    lw $a2, 0x2C($s1)
    sll $v0, $v0, 14
    bgez $a2, 27f
     sra $a1, $v0, 16
    addiu $a2, $a2, 0x3
27:
    addu $a0, $s0, $zero
    sll $a2, $a2, 14
    sra $a2, $a2, 16
    jal TurnScale
     li $a3, 0x2000
    lw $a1, 0x1C($s1)
    jal MatrixFromXform
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0x20
    lbu $v0, 0x17($s1)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 28f
     nop
    addu $a0, $s0, $zero
    jal TurnY
     li $a1, 0x1000
28:
    lw $a1, 0x20($s1)
    jal MatrixFromXform
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0x20
    lhu $a1, 0x30($s1)
    jal TurnZ
     addu $a0, $s0, $zero
    lw $a1, 0x24($s1)
    jal MatrixFromXform
     addu $a0, $s0, $zero
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a0, %hi(view_turn_matrix)
    lw $a0, %lo(view_turn_matrix)($a0)
    lui $v1, 0xDA38                      # 0xDA380003
    ori $v1, $v1, 0x3
    sw $v1, 0x0($v0)
    lw $a1, 0x18($s1)
    lui $v1, 0xDA38                      # 0xDA380001
    ori $v1, $v1, 0x1
    sw $v1, 0x8($v0)
    sw $a0, 0xC($v0)
    sw $v1, 0x10($v0)
    sw $a1, 0x4($v0)
    lw $a0, 0x1C($s1)
    lui $a3, 0x600                       # 0x06000604
    sw $v1, 0x18($v0)
    sw $a0, 0x14($v0)
    lw $a0, 0x20($s1)
    ori $a3, $a3, 0x604
    lui $a2, 0x4                         # 0x00040000
    sw $v1, 0x20($v0)
    sw $a0, 0x1C($v0)
    lw $v1, 0x24($s1)
    lui $a1, 0x100                       # 0x01004008
    ori $a1, $a1, 0x4008
    sw $a1, 0x28($v0)
    sw $v1, 0x24($v0)
    lw $a0, 0x0($s1)
    ori $a2, $a2, 0x200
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
    addiu $v1, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x38
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a3, 0x30($v0)
    sw $a2, 0x34($v0)
    sw $a0, 0x2C($v0)
29:
    lw $ra, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80009D58 BillboardAdd
# WHAT IT DOES: Has a picture drawn in this frame.
# HOW: Puts it on the view's list with BillboardDraw; its matrices are to be made again.
# Entry: the view, the billboard. Exit: nothing.
.section .text.BillboardAdd, "ax", @progbits
.globl BillboardAdd
BillboardAdd:
    addiu $sp, $sp, -0x18
    addu $a3, $a1, $zero
    andi $a0, $a0, 0xFFFF
    li $a1, 0x4
    lui $a2, %hi(BillboardDraw)
    addiu $a2, $a2, %lo(BillboardDraw)
    sw $ra, 0x10($sp)
    sw $zero, 0x18($a3)
    sw $zero, 0x1C($a3)
    sw $zero, 0x20($a3)
    jal DrawAdd
     sw $zero, 0x24($a3)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80009D94 BillboardAddFaded
# WHAT IT DOES: Has a picture drawn in this frame that can be seen through.
# HOW: As BillboardAdd with BillboardDrawFaded.
# Entry: the view, the billboard. Exit: nothing.
.section .text.BillboardAddFaded, "ax", @progbits
.globl BillboardAddFaded
BillboardAddFaded:
    addiu $sp, $sp, -0x18
    addu $a3, $a1, $zero
    andi $a0, $a0, 0xFFFF
    li $a1, 0x4
    lui $a2, %hi(BillboardDrawFaded)
    addiu $a2, $a2, %lo(BillboardDrawFaded)
    sw $ra, 0x10($sp)
    sw $zero, 0x18($a3)
    sw $zero, 0x1C($a3)
    sw $zero, 0x20($a3)
    jal DrawAdd
     sw $zero, 0x24($a3)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80009DD0 BillboardAddTurned
# WHAT IT DOES: Has a picture drawn in this frame that stands turned. Nothing is known to reach it.
# HOW: As BillboardAdd with BillboardDrawTurned.
# Entry: the view, the billboard. Exit: nothing.
.section .text.BillboardAddTurned, "ax", @progbits
.globl BillboardAddTurned
BillboardAddTurned:
    addiu $sp, $sp, -0x18
    addu $a3, $a1, $zero
    andi $a0, $a0, 0xFFFF
    li $a1, 0x4
    lui $a2, %hi(BillboardDrawTurned)
    addiu $a2, $a2, %lo(BillboardDrawTurned)
    sw $ra, 0x10($sp)
    sw $zero, 0x18($a3)
    sw $zero, 0x1C($a3)
    sw $zero, 0x20($a3)
    jal DrawAdd
     sw $zero, 0x24($a3)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80009E0C SpriteSetFirstMark
# WHAT IT DOES: Sets a sprite's first mark, which nothing here looks at. Nothing is known to reach it.
# HOW: Sets the bit.
# Entry: the sprite. Exit: nothing.
.section .text.SpriteSetFirstMark, "ax", @progbits
.globl SpriteSetFirstMark
SpriteSetFirstMark:
    lbu $v0, 0x6($a0)
    ori $v0, $v0, 0x1
    jr $ra
     sb $v0, 0x6($a0)

# @routine 80009E1C SpriteClearFirstMark
# WHAT IT DOES: Clears a sprite's first mark. Nothing is known to reach it.
# HOW: Clears the bit.
# Entry: the sprite. Exit: nothing.
.section .text.SpriteClearFirstMark, "ax", @progbits
.globl SpriteClearFirstMark
SpriteClearFirstMark:
    lbu $v0, 0x6($a0)
    andi $v0, $v0, 0xFE
    jr $ra
     sb $v0, 0x6($a0)

# @routine 80009E2C SpriteHasFirstMark
# WHAT IT DOES: Tells whether a sprite's first mark is set. Nothing is known to reach it.
# HOW: Tests the bit.
# Entry: the sprite. Exit: 1 or 0.
.section .text.SpriteHasFirstMark, "ax", @progbits
.globl SpriteHasFirstMark
SpriteHasFirstMark:
    lbu $v0, 0x6($a0)
    jr $ra
     andi $v0, $v0, 0x1

# @routine 80009E38 SpriteSetSecondMark
# WHAT IT DOES: Sets a sprite's second mark, which nothing here looks at. Nothing is known to reach it.
# HOW: Sets the bit.
# Entry: the sprite. Exit: nothing.
.section .text.SpriteSetSecondMark, "ax", @progbits
.globl SpriteSetSecondMark
SpriteSetSecondMark:
    lbu $v0, 0x6($a0)
    ori $v0, $v0, 0x2
    jr $ra
     sb $v0, 0x6($a0)

# @routine 80009E48 SpriteClearSecondMark
# WHAT IT DOES: Clears a sprite's second mark. Nothing is known to reach it.
# HOW: Clears the bit.
# Entry: the sprite. Exit: nothing.
.section .text.SpriteClearSecondMark, "ax", @progbits
.globl SpriteClearSecondMark
SpriteClearSecondMark:
    lbu $v0, 0x6($a0)
    andi $v0, $v0, 0xFD
    jr $ra
     sb $v0, 0x6($a0)

# @routine 80009E58 SpriteHasSecondMark
# WHAT IT DOES: Tells whether a sprite's second mark is set. Nothing is known to reach it.
# HOW: Tests the bit.
# Entry: the sprite. Exit: 1 or 0.
.section .text.SpriteHasSecondMark, "ax", @progbits
.globl SpriteHasSecondMark
SpriteHasSecondMark:
    lbu $v0, 0x6($a0)
    andi $v0, $v0, 0x2
    jr $ra
     sltu $v0, $zero, $v0

# @routine 80009E68 SpriteOpen
# WHAT IT DOES: Makes a sprite and loads its sheet.
# HOW: The table gives the file; a kind that is not in it leaves the sprite empty.
# Entry: the sprite, the kind of sheet. Exit: 1, or 0 when there is no such kind.
.section .text.SpriteOpen, "ax", @progbits
.globl SpriteOpen
SpriteOpen:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sll $a1, $a1, 16
    sw $s0, 0x10($sp)
    sw $ra, 0x1C($sp)
    jal SheetKindCount
     sra $s0, $a1, 16
    slt $v0, $s0, $v0
    beq $v0, $zero, 1f
     sll $v0, $s0, 2
    addu $v0, $v0, $s0
    sll $v0, $v0, 2
    lui $v1, %hi(sheet_kinds)
    addiu $v1, $v1, %lo(sheet_kinds)
    addu $v0, $v0, $v1
    lw $a0, 0x0($v0)
    lw $a1, 0x4($v0)
    jal LoadPacked
     lw $a2, 0x8($v0)
    sw $v0, 0x0($s1)
    li $v0, 0x1
    sh $s2, 0x4($s1)
    j 2f
     sb $zero, 0x6($s1)
1:
    addu $v0, $zero, $zero
    sw $zero, 0x0($s1)
    sh $zero, 0x4($s1)
2:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80009EF8 SpriteSheetLoad
# WHAT IT DOES: Loads a kind of sheet.
# HOW: The table gives the file.
# Entry: the kind. Exit: the sheet, or NULL when there is no such kind.
.section .text.SpriteSheetLoad, "ax", @progbits
.globl SpriteSheetLoad
SpriteSheetLoad:
    addiu $sp, $sp, -0x18
    sll $a0, $a0, 16
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SheetKindCount
     sra $s0, $a0, 16
    slt $v0, $s0, $v0
    beq $v0, $zero, 1f
     sll $v0, $s0, 2
    addu $v0, $v0, $s0
    sll $v0, $v0, 2
    lui $v1, %hi(sheet_kinds)
    addiu $v1, $v1, %lo(sheet_kinds)
    addu $v0, $v0, $v1
    lw $a0, 0x0($v0)
    lw $a1, 0x4($v0)
    jal LoadPacked
     lw $a2, 0x8($v0)
    j 2f
     nop
1:
    addu $v0, $zero, $zero
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80009F5C SpriteClose
# WHAT IT DOES: Gives a sprite's sheet back.
# HOW: Hands it on.
# Entry: the sprite, or NULL. Exit: nothing.
.section .text.SpriteClose, "ax", @progbits
.globl SpriteClose
SpriteClose:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    beq $s0, $zero, 1f
     sw $ra, 0x14($sp)
    lw $a0, 0x0($s0)
    jal BlockFree
     nop
    sw $v0, 0x0($s0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80009F90 SpritePlay
# WHAT IT DOES: Begins one of a sprite's animations.
# HOW: At its first step. The speed and the number of times are not looked at; a number beyond the last animation changes nothing.
# Entry: the sprite, the speed, the animation, -1 for none, the times. Exit: nothing.
.section .text.SpritePlay, "ax", @progbits
.globl SpritePlay
SpritePlay:
    addu $a1, $a2, $zero
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    li $v0, -0x1
    bne $a2, $v0, 1f
     nop
    j 2f
     sw $zero, 0x8($a0)
1:
    lh $v1, 0x4($a0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $v1, %hi(sheet_kinds)
    addiu $v1, $v1, %lo(sheet_kinds)
    addu $v1, $v0, $v1
    lh $v0, 0x10($v1)
    slt $v0, $a2, $v0
    beq $v0, $zero, 2f
     nop
    lw $v0, 0xC($v1)
    sll $v1, $a2, 3
    addu $v0, $v0, $v1
    sw $v0, 0x8($a0)
    lw $v0, 0x0($v0)
    sw $v0, 0xC($a0)
    lw $v0, 0xC($a0)
    sh $a1, 0x10($a0)
    lw $v1, 0xC($a0)
    lhu $v0, 0x4($v0)
    sh $zero, 0x14($a0)
    sh $v0, 0x12($a0)
    lhu $v0, 0x6($v1)
    lw $v1, 0x8($a0)
    sh $v0, 0x16($a0)
    lw $v0, 0x0($a0)
    lhu $v1, 0x6($v1)
    sw $v0, 0x28($a0)
    sb $v1, 0x7($a0)
2:
    jr $ra
     nop

# @routine 8000A030 SpriteAdvance
# WHAT IT DOES: Moves a sprite's animation on by a frame.
# HOW: When the step's time is up the next one comes. A step may send it back to another, or be the end, where the one
#   before stays. The speed is not looked at.
# Entry: the sprite, the speed. Exit: 0, 1 when it has begun again, 2 when it has ended.
.section .text.SpriteAdvance, "ax", @progbits
.globl SpriteAdvance
SpriteAdvance:
    addiu $sp, $sp, -0x8
    addu $a2, $a0, $zero
    lh $v0, 0x16($a2)
    addu $a0, $zero, $zero
    addu $a3, $zero, $zero
    blez $v0, 1f
     addu $v1, $v0, $zero
    j 5f
     addiu $v0, $v1, -0x1
1:
    lhu $v0, 0x14($a2)
    lw $v1, 0x8($a2)
    addiu $v0, $v0, 0x1
    sh $v0, 0x14($a2)
    lh $v1, 0x4($v1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    bne $v0, $zero, 2f
     nop
    sh $zero, 0x14($a2)
    li $a3, 0x1
2:
    lh $v0, 0x14($a2)
    lw $v1, 0xC($a2)
    sll $v0, $v0, 3
    addu $a1, $v1, $v0
    lh $v1, 0x2($a1)
    li $v0, 0x1
    beq $v1, $v0, 3f
     slti $v0, $v1, 0x2
    beq $v0, $zero, 4f
     nop
    bne $v1, $zero, 4f
     nop
    lhu $v0, 0x4($a1)
    sh $v0, 0x12($a2)
    lhu $v0, 0x6($a1)
    j 6f
     sh $v0, 0x16($a2)
3:
    lhu $a0, 0x6($a1)
    lw $v1, 0xC($a2)
    sll $v0, $a0, 16
    sra $v0, $v0, 13
    addu $a1, $v1, $v0
    sh $a0, 0x14($a2)
    lhu $v0, 0x4($a1)
    sh $v0, 0x12($a2)
    lhu $v0, 0x6($a1)
    j 5f
     li $a0, 0x1
4:
    lhu $v1, 0x14($a2)
    lw $a0, 0xC($a2)
    addiu $v1, $v1, -0x1
    sll $v0, $v1, 16
    sra $v0, $v0, 13
    addu $a1, $a0, $v0
    sh $v1, 0x14($a2)
    lhu $v0, 0x4($a1)
    sh $v0, 0x12($a2)
    lhu $v0, 0x6($a1)
    li $a0, 0x2
5:
    sh $v0, 0x16($a2)
6:
    li $v0, 0x1
    beql $a3, $v0, 7f
     li $a0, 0x1
7:
    addu $v0, $a0, $zero
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 8000A13C SpriteDraw
# WHAT IT DOES: Draws a sprite that cannot be seen through.
# HOW: Hands on with full alpha and its own palette.
# Entry: the sprite, the view, its place, its two sizes (0x10000 is its own), its roll, its flip. Exit: nothing.
.section .text.SpriteDraw, "ax", @progbits
.globl SpriteDraw
SpriteDraw:
    addiu $sp, $sp, -0x38
    lw $t0, 0x48($sp)
    lw $t1, 0x4C($sp)
    lw $t2, 0x50($sp)
    lw $v1, 0x54($sp)
    lbu $t3, 0x5B($sp)
    li $v0, 0xFF
    sw $ra, 0x30($sp)
    sw $v0, 0x24($sp)
    sw $zero, 0x28($sp)
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    sw $t0, 0x10($sp)
    sw $t1, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $v1, 0x1C($sp)
    jal SpriteDrawTinted
     sw $t3, 0x20($sp)
    lw $ra, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8000A190 SpriteDrawFaded
# WHAT IT DOES: Draws a sprite that may be seen through.
# HOW: Hands on with its own palette.
# Entry: as SpriteDraw, and the alpha. Exit: nothing.
.section .text.SpriteDrawFaded, "ax", @progbits
.globl SpriteDrawFaded
SpriteDrawFaded:
    addiu $sp, $sp, -0x38
    lw $v1, 0x48($sp)
    lw $t0, 0x4C($sp)
    lw $t1, 0x50($sp)
    lw $v0, 0x54($sp)
    lbu $t2, 0x5B($sp)
    lbu $t3, 0x5F($sp)
    sw $ra, 0x30($sp)
    sw $zero, 0x28($sp)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    sw $v1, 0x10($sp)
    sw $t0, 0x14($sp)
    sw $t1, 0x18($sp)
    sw $v0, 0x1C($sp)
    sw $t2, 0x20($sp)
    jal SpriteDrawTinted
     sw $t3, 0x24($sp)
    lw $ra, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8000A1E4 SpriteDrawTinted
# WHAT IT DOES: Draws a sprite as its animation stands.
# HOW: The step's own shift is turned over with the picture. The picture's size chooses the four corners; a size that is
#   not in the list keeps those it had. Full alpha takes the quicker way.
# Entry: as SpriteDrawFaded, and the palette, counted from the picture's own. Exit: nothing.
.section .text.SpriteDrawTinted, "ax", @progbits
.globl SpriteDrawTinted
SpriteDrawTinted:
    addiu $sp, $sp, -0x30
    lbu $t0, 0x53($sp)
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $s2, 0x28($sp)
    addu $s2, $a1, $zero
    sw $ra, 0x2C($sp)
    sw $s1, 0x24($sp)
    lh $v0, 0x14($s0)
    lw $a1, 0xC($s0)
    sltu $v1, $zero, $t0
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    lb $v0, 0x0($a1)
    subu $v1, $zero, $v1
    ori $v1, $v1, 0x1
    mult $v0, $v1
    mflo $v0
    sll $v0, $v0, 16
    addu $a2, $a2, $v0
    sw $a2, 0x1C($s0)
    lb $v0, 0x1($a1)
    lw $a0, 0x28($s0)
    lw $v1, 0x40($sp)
    sll $v0, $v0, 16
    addu $a3, $a3, $v0
    sw $v1, 0x24($s0)
    sw $a3, 0x20($s0)
    lhu $v0, 0x4($a1)
    sh $v0, 0x2C($s0)
    lhu $a1, 0x2C($s0)
    lw $v0, 0x44($sp)
    lw $v1, 0x48($sp)
    lhu $a2, 0x4E($sp)
    lbu $s1, 0x57($sp)
    lhu $a3, 0x5A($sp)
    sb $t0, 0x2F($s0)
    sra $v0, $v0, 4
    sra $v1, $v1, 4
    sh $a2, 0x48($s0)
    addiu $a2, $sp, 0x10
    sw $v0, 0x40($s0)
    sw $v1, 0x44($s0)
    sb $s1, 0x2E($s0)
    jal SheetFindPicture
     sh $a3, 0x4A($s0)
    lui $a0, 0x20                        # 0x00200010
    lhu $v0, 0x18($sp)
    lhu $v1, 0x1A($sp)
    ori $a0, $a0, 0x10
    sll $v0, $v0, 16
    or $v1, $v0, $v1
    beq $v1, $a0, 7f
     slt $v0, $a0, $v1
    bne $v0, $zero, 2f
     lui $v0, 0x20                        # 0x00200000
    lui $v0, 0x10                        # 0x00100010
    ori $v0, $v0, 0x10
    beq $v1, $v0, 5f
     slt $v0, $v0, $v1
    bne $v0, $zero, 1f
     lui $v0, 0x10                        # 0x00100000
    lui $v0, 0x8                         # 0x00080008
    ori $v0, $v0, 0x8
    beq $v1, $v0, 4f
     andi $v1, $s1, 0xFF
    j 13f
     nop
1:
    ori $v0, $v0, 0x20
    beq $v1, $v0, 6f
     andi $v1, $s1, 0xFF
    j 13f
     nop
2:
    ori $v0, $v0, 0x40
    beq $v1, $v0, 10f
     slt $v0, $v0, $v1
    bne $v0, $zero, 3f
     lui $v0, 0x40                        # 0x00400000
    lui $v0, 0x20                        # 0x00200020
    ori $v0, $v0, 0x20
    beq $v1, $v0, 8f
     andi $v1, $s1, 0xFF
    j 13f
     nop
3:
    ori $v0, $v0, 0x20
    beq $v1, $v0, 9f
     lui $v0, 0x40                        # 0x00400040
    ori $v0, $v0, 0x40
    beq $v1, $v0, 11f
     andi $v1, $s1, 0xFF
    j 13f
     nop
4:
    lui $v0, %hi(corners_eight_square)
    addiu $v0, $v0, %lo(corners_eight_square)
    j 12f
     sw $v0, 0x18($s0)
5:
    lui $v0, %hi(corners_sixteen_square)
    addiu $v0, $v0, %lo(corners_sixteen_square)
    j 12f
     sw $v0, 0x18($s0)
6:
    lui $v0, %hi(corners_sixteen_tall)
    addiu $v0, $v0, %lo(corners_sixteen_tall)
    j 12f
     sw $v0, 0x18($s0)
7:
    lui $v0, %hi(corners_sixteen_wide)
    addiu $v0, $v0, %lo(corners_sixteen_wide)
    j 12f
     sw $v0, 0x18($s0)
8:
    lui $v0, %hi(corners_medium_square)
    addiu $v0, $v0, %lo(corners_medium_square)
    j 12f
     sw $v0, 0x18($s0)
9:
    lui $v0, %hi(corners_medium_wide)
    addiu $v0, $v0, %lo(corners_medium_wide)
    j 12f
     sw $v0, 0x18($s0)
10:
    lui $v0, %hi(corners_medium_tall)
    addiu $v0, $v0, %lo(corners_medium_tall)
    j 12f
     sw $v0, 0x18($s0)
11:
    lui $v0, %hi(corners_large_square)
    addiu $v0, $v0, %lo(corners_large_square)
    sw $v0, 0x18($s0)
12:
    andi $v1, $s1, 0xFF
13:
    li $v0, 0xFF
    bne $v1, $v0, 14f
     addu $a0, $s2, $zero
    jal BillboardAdd
     addiu $a1, $s0, 0x18
    j 15f
     nop
14:
    jal BillboardAddFaded
     addiu $a1, $s0, 0x18
15:
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8000A410 SpriteWidth
# WHAT IT DOES: Tells how wide a sprite is.
# HOW: Looks up a picture in its sheet, but with the animation's number for the picture's.
# Entry: the sprite. Exit: the width in dots.
.section .text.SpriteWidth, "ax", @progbits
.globl SpriteWidth
SpriteWidth:
    addiu $sp, $sp, -0x28
    addu $v0, $a0, $zero
    sw $ra, 0x20($sp)
    lw $a0, 0x0($v0)
    lhu $a1, 0x10($v0)
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lhu $v0, 0x18($sp)
    lw $ra, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28
