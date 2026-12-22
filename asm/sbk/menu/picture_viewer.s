# A tool of the makers left in the game: shows the ending's small pictures one
# by one and moves them with the pad, to read off places for them.

.set noreorder
.set noat
.set nomacro

# @routine 8003BC00 PictureViewerDraw
# WHAT IT DOES: Draws the picture looked at and its number.
# HOW: Only while the viewer is switched on.
# Entry: the viewer. Exit: nothing.
.section .text.PictureViewerDraw, "ax", @progbits
.globl PictureViewerDraw
PictureViewerDraw:
    addiu $sp, $sp, -0x48
    sw $ra, 0x2C($sp)
    sw $s0, 0x28($sp)
    lbu $t6, 0x1E($a0)
    li $at, 0x1
    bne $t6, $at, 1f
     move $s0, $a0
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lhu $a3, 0x1C($s0)
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    lbu $t9, 0x1F($s0)
    sw $zero, 0x1C($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     sw $t9, 0x18($sp)
    lui $a1, %hi(D_800E1060)
    lh $a2, 0x1C($s0)
    addiu $a1, $a1, %lo(D_800E1060)
    jal sprintf
     addiu $a0, $sp, 0x38
    li $t0, 0x100
    sw $t0, 0x10($sp)
    li $a0, 0x40
    li $a1, -0x66
    addiu $a2, $sp, 0x38
    jal AsciiTextDraw
     move $a3, $zero
1:
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8003BC9C PictureViewerRun
# WHAT IT DOES: Runs the viewer from the first pad.
# HOW: Z switches it on and off. Up, down, left and right, on the cross or the
#   stick, move the picture; A and B step through the pictures; C up flips
#   it. When it moved its place goes to the makers' console.
# Entry: the viewer. Exit: nothing.
.section .text.PictureViewerRun, "ax", @progbits
.globl PictureViewerRun
PictureViewerRun:
    lui $v1, %hi(buttons_pressed)
    addiu $v1, $v1, %lo(buttons_pressed)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    andi $t7, $t6, 0x2000
    sw $ra, 0x14($sp)
    beq $t7, $zero, 2f
     move $a3, $a0
    lbu $t8, 0x1E($a0)
    li $at, 0x1
    bne $t8, $at, 1f
     li $t9, 0x1
    b 2f
     sb $zero, 0x1E($a0)
1:
    sb $t9, 0x1E($a3)
2:
    lbu $t1, 0x1E($a3)
    li $at, 0x1
    bne $t1, $at, 13f
     lui $v0, %hi(buttons_held)
    lh $a2, 0x1A($a3)
    lw $v0, %lo(buttons_held)($v0)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    sll $t0, $a2, 16
    lh $a0, 0x18($a3)
    sra $t2, $t0, 16
    and $t3, $v0, $at
    beq $t3, $zero, 3f
     move $t0, $t2
    slti $at, $a2, -0x73
    bne $at, $zero, 3f
     addiu $t4, $a2, -0x1
    sh $t4, 0x1A($a3)
    lui $v0, %hi(buttons_held)
    lw $v0, %lo(buttons_held)($v0)
    nop
3:
    lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    and $t5, $v0, $at
    beq $t5, $zero, 5f
     lui $at, 0x8                         # 0x00080000
    lh $a2, 0x1A($a3)
    nop
    slti $at, $a2, 0x68
    beq $at, $zero, 4f
     addiu $t6, $a2, 0x1
    sh $t6, 0x1A($a3)
    lui $v0, %hi(buttons_held)
    lw $v0, %lo(buttons_held)($v0)
    nop
4:
    lui $at, 0x8                         # 0x00080200
5:
    ori $at, $at, 0x200
    and $t7, $v0, $at
    beq $t7, $zero, 7f
     lui $at, 0x4                         # 0x00040000
    lh $a1, 0x18($a3)
    nop
    slti $at, $a1, -0x67
    bne $at, $zero, 6f
     addiu $t8, $a1, -0x1
    sh $t8, 0x18($a3)
    lui $v0, %hi(buttons_held)
    lw $v0, %lo(buttons_held)($v0)
    nop
6:
    lui $at, 0x4                         # 0x00040100
7:
    ori $at, $at, 0x100
    and $t9, $v0, $at
    beq $t9, $zero, 8f
     nop
    lh $a1, 0x18($a3)
    nop
    slti $at, $a1, 0x68
    beq $at, $zero, 8f
     addiu $t1, $a1, 0x1
    sh $t1, 0x18($a3)
8:
    lw $t2, 0x0($v1)
    nop
    andi $t3, $t2, 0x8000
    beq $t3, $zero, 9f
     nop
    lh $t4, 0x1C($a3)
    li $at, 0x35
    addiu $t5, $t4, 0x1
    sh $t5, 0x1C($a3)
    lh $t6, 0x1C($a3)
    nop
    bne $t6, $at, 9f
     nop
    sh $zero, 0x1C($a3)
9:
    lw $t7, 0x0($v1)
    nop
    andi $t8, $t7, 0x4000
    beq $t8, $zero, 10f
     nop
    lh $t9, 0x1C($a3)
    li $t3, 0x34
    addiu $t1, $t9, -0x1
    sh $t1, 0x1C($a3)
    lh $t2, 0x1C($a3)
    nop
    bgez $t2, 10f
     nop
    sh $t3, 0x1C($a3)
10:
    lw $t4, 0x0($v1)
    nop
    andi $t5, $t4, 0x8
    beq $t5, $zero, 11f
     nop
    lbu $t6, 0x1F($a3)
    nop
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0x1
    sb $t8, 0x1F($a3)
11:
    lh $a1, 0x18($a3)
    lh $a2, 0x1A($a3)
    bne $a0, $a1, 12f
     nop
    beq $t0, $a2, 13f
12:
     lui $a0, %hi(D_800E1070)
    addiu $a0, $a0, %lo(D_800E1070)
    jal osSyncPrintf
     sw $a3, 0x18($sp)
    lw $a3, 0x18($sp)
    nop
13:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PictureViewerDraw)
    addiu $a1, $a1, %lo(PictureViewerDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003BEB4 PictureViewerInit
# WHAT IT DOES: Starts the viewer, switched off. Nothing is known to reach it.
# HOW: Picture 0 in the middle of the screen.
# Entry: the viewer. Exit: nothing.
.section .text.PictureViewerInit, "ax", @progbits
.globl PictureViewerInit
PictureViewerInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(PictureViewerRun)
    sh $zero, 0x18($a0)
    sh $zero, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    sb $zero, 0x1F($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(PictureViewerRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
