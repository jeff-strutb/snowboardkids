# What stands before the main menu's pictures and board: the cursor, the text
# about the mode, the heading and the player's money.

.set noreorder
.set noat
.set nomacro

# @routine 8001B254 ModeCursorDraw
# WHAT IT DOES: Draws the main menu's cursor behind the name of the mode it is
#   on.
# HOW: One sprite, 20 lines a mode, with its own alpha.
# Entry: the cursor. Exit: nothing.
.section .text.ModeCursorDraw, "ax", @progbits
.globl ModeCursorDraw
ModeCursorDraw:
    addiu $sp, $sp, -0x30
    sw $a0, 0x30($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x30($sp)
    lui $t7, %hi(menu_mode)
    lbu $t7, %lo(menu_mode)($t7)
    lh $t6, 0x1A($v1)
    lh $a0, 0x18($v1)
    sll $t8, $t7, 2
    li $t1, 0x20
    li $t2, 0x20
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t3, 0x1C($v1)
    addu $a1, $t6, $t8
    sll $t9, $a1, 16
    sra $a1, $t9, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x7
    jal SheetSpriteDrawLit
     sw $t3, 0x1C($sp)
    lw $ra, 0x2C($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 8001B2D8 ModeCursorUpdate
# WHAT IT DOES: Runs the main menu's cursor: fades it in, pulses it, holds it
#   when a mode is chosen, slides it out to the left.
# HOW: The menu may set state and alpha through mode_menu; the cursor leaves
#   its state there each frame. The pulse takes 9 from alpha for 16 frames and
#   gives it back for 16.
# Entry: the cursor. Exit: nothing; it frees itself when it is gone.
# @table 800E0B60 ModeCursorUpdate_table
.section .text.ModeCursorUpdate, "ax", @progbits
.globl ModeCursorUpdate
ModeCursorUpdate:
    addiu $sp, $sp, -0x18
    lui $a3, %hi(mode_menu)
    addiu $a3, $a3, %lo(mode_menu)
    sw $ra, 0x14($sp)
    lbu $v0, 0x1E($a0)
    lbu $a1, 0x0($a3)
    move $a2, $a0
    beq $v0, $a1, 1f
     move $v1, $v0
    sb $a1, 0x1E($a0)
    lh $t6, 0x2($a3)
    andi $v0, $a1, 0xFF
    move $v1, $v0
    sh $t6, 0x1C($a0)
1:
    sltiu $at, $v1, 0x5
    beq $at, $zero, 10f
     sll $t7, $v1, 2
    lui $at, %hi(ModeCursorUpdate_table)
    addu $at, $at, $t7
    lw $t7, %lo(ModeCursorUpdate_table)($at)
    nop
    jr $t7
     nop
2:
    lh $t8, 0x1C($a2)
    li $t1, 0x100
    addiu $t9, $t8, 0x26
    sh $t9, 0x1C($a2)
    lh $t0, 0x1C($a2)
    li $t2, 0x1
    slti $at, $t0, 0x100
    bne $at, $zero, 3f
     nop
    sh $t1, 0x1C($a2)
    sb $t2, 0x1E($a2)
3:
    lbu $v0, 0x1E($a2)
    b 10f
     nop
4:
    lbu $t3, 0x1F($a2)
    nop
    slti $at, $t3, 0x10
    beq $at, $zero, 5f
     nop
    lh $t4, 0x1C($a2)
    nop
    addiu $t5, $t4, -0x9
    b 6f
     sh $t5, 0x1C($a2)
5:
    lh $t6, 0x1C($a2)
    nop
    addiu $t7, $t6, 0x9
    sh $t7, 0x1C($a2)
6:
    lbu $t8, 0x1F($a2)
    lbu $v0, 0x1E($a2)
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0x1F
    b 10f
     sb $t0, 0x1F($a2)
7:
    lui $t1, %hi(riders+0x8)
    lbu $t1, %lo(riders+0x8)($t1)
    li $at, 0x1
    bne $t1, $at, 10f
     li $t2, 0x3
    sb $t2, 0x1E($a2)
    b 10f
     andi $v0, $t2, 0xFF
8:
    lh $t3, 0x18($a2)
    li $t6, 0x4
    addiu $t4, $t3, -0x20
    sh $t4, 0x18($a2)
    lh $t5, 0x18($a2)
    nop
    slti $at, $t5, -0xEF
    beq $at, $zero, 9f
     nop
    sb $t6, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    nop
10:
    lui $at, %hi(mode_menu)
    sb $v0, %lo(mode_menu)($at)
    lbu $t7, 0x1E($a2)
    li $at, 0x4
    bne $t7, $at, 11f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 12f
     lw $ra, 0x14($sp)
11:
    lui $a1, %hi(ModeCursorDraw)
    addiu $a1, $a1, %lo(ModeCursorDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
12:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.ModeCursorUpdate_table, "a", @progbits
ModeCursorUpdate_table:
    .word 2b
    .word 4b
    .word 7b
    .word 8b
    .word 10b

# @routine 8001B454 ModeCursorInit
# WHAT IT DOES: Sets up the main menu's cursor on the first name, unseen.
# HOW: Its place and state, then on as ModeCursorUpdate.
# Entry: the cursor. Exit: nothing.
.section .text.ModeCursorInit, "ax", @progbits
.globl ModeCursorInit
ModeCursorInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x7C
    li $t7, -0x60
    lui $a1, %hi(ModeCursorUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    sb $zero, 0x1F($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ModeCursorUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001B494 ModeTextDraw
# WHAT IT DOES: Writes the text about the mode under the cursor on the board.
# HOW: A line of the table for each mode; the board shop has a second one,
#   for when it is shut (the first rider's chosen_character is 5).
# Entry: the text. Exit: nothing.
.section .text.ModeTextDraw, "ax", @progbits
.globl ModeTextDraw
ModeTextDraw:
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    addiu $sp, $sp, -0x20
    li $at, 0x3
    sw $ra, 0x1C($sp)
    bne $v0, $at, 1f
     sw $a0, 0x20($sp)
    lui $t6, %hi(riders+0x5)
    lbu $t6, %lo(riders+0x5)($t6)
    li $at, 0x5
    bne $t6, $at, 2f
     andi $v1, $v0, 0xFF
    b 2f
     li $v1, 0x5
1:
    andi $v1, $v0, 0xFF
2:
    lw $t7, 0x20($sp)
    sll $t8, $v1, 3
    addu $t8, $t8, $v1
    sll $t8, $t8, 2
    lh $t0, 0x1C($t7)
    subu $t8, $t8, $v1
    lui $t9, %hi(mode_texts)
    lh $a0, 0x18($t7)
    lh $a1, 0x1A($t7)
    addiu $t9, $t9, %lo(mode_texts)
    sll $t8, $t8, 2
    addu $a2, $t8, $t9
    sw $zero, 0x14($sp)
    li $a3, 0x1
    jal TextDrawColour
     sw $t0, 0x10($sp)
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8001B520 ModeTextUpdate
# WHAT IT DOES: Fades the main menu's text in, and slides it out to the left
#   once a mode is chosen.
# HOW: Leaves its alpha in mode_menu: the menu takes no buttons before it is
#   solid.
# Entry: the text. Exit: nothing; it frees itself when it is gone.
.section .text.ModeTextUpdate, "ax", @progbits
.globl ModeTextUpdate
ModeTextUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v0, 0x1E($a0)
    move $a2, $a0
    beq $v0, $zero, 1f
     li $v1, 0x1
    beq $v0, $v1, 2f
     lui $t0, %hi(riders+0x8)
    li $at, 0x2
    beq $v0, $at, 4f
     li $at, 0x3
    beq $v0, $at, 6f
     nop
    lh $v0, 0x1C($a0)
    b 7f
     nop
1:
    lh $t6, 0x1C($a2)
    li $t8, 0x100
    addiu $t7, $t6, 0x26
    sh $t7, 0x1C($a2)
    lh $v0, 0x1C($a2)
    li $t9, 0x1
    slti $at, $v0, 0x100
    bne $at, $zero, 7f
     nop
    sh $t8, 0x1C($a2)
    lh $v0, 0x1C($a2)
    b 7f
     sb $t9, 0x1E($a2)
2:
    lbu $t0, %lo(riders+0x8)($t0)
    li $t1, 0x2
    bne $v1, $t0, 3f
     nop
    sb $t1, 0x1E($a2)
3:
    lh $v0, 0x1C($a2)
    b 7f
     nop
4:
    lh $t2, 0x18($a2)
    li $t5, 0x3
    addiu $t3, $t2, -0x20
    sh $t3, 0x18($a2)
    lh $t4, 0x18($a2)
    nop
    slti $at, $t4, -0xFF
    beq $at, $zero, 5f
     nop
    sb $t5, 0x1E($a2)
5:
    lh $v0, 0x1C($a2)
    b 7f
     nop
6:
    lh $v0, 0x1C($a2)
    nop
7:
    lui $at, %hi(mode_menu+0x4)
    sh $v0, %lo(mode_menu+0x4)($at)
    lbu $t6, 0x1E($a2)
    li $at, 0x3
    bne $t6, $at, 8f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 9f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(ModeTextDraw)
    addiu $a1, $a1, %lo(ModeTextDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001B638 ModeTextInit
# WHAT IT DOES: Sets up the main menu's text on its board, unseen.
# HOW: Its place and state, then on as ModeTextUpdate.
# Entry: the text. Exit: nothing.
.section .text.ModeTextInit, "ax", @progbits
.globl ModeTextInit
ModeTextInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x84
    li $t7, 0xC
    lui $a1, %hi(ModeTextUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ModeTextUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001B674 ModeHeadingDraw
# WHAT IT DOES: Draws the main menu's heading.
# HOW: The sheet's first sprite with its own alpha.
# Entry: the heading. Exit: nothing.
.section .text.ModeHeadingDraw, "ax", @progbits
.globl ModeHeadingDraw
ModeHeadingDraw:
    addiu $sp, $sp, -0x30
    sw $a0, 0x30($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x30($sp)
    li $t6, 0x20
    lh $a0, 0x18($v1)
    lh $a1, 0x1A($v1)
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $t6, 0x10($sp)
    lh $t8, 0x1C($v1)
    sw $zero, 0x20($sp)
    move $a2, $v0
    move $a3, $zero
    jal SheetSpriteDrawLit
     sw $t8, 0x1C($sp)
    lw $ra, 0x2C($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 8001B6D8 ModeHeadingUpdate
# WHAT IT DOES: Fades the main menu's heading in, and slides it out to the
#   right once a mode is chosen.
# HOW: 0x26 of alpha, then 0x20 of x a frame.
# Entry: the heading. Exit: nothing; it frees itself when it is gone.
.section .text.ModeHeadingUpdate, "ax", @progbits
.globl ModeHeadingUpdate
ModeHeadingUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x1E($a0)
    move $a2, $a0
    beq $v1, $zero, 1f
     move $v0, $v1
    li $a0, 0x1
    beq $v1, $a0, 3f
     lui $t1, %hi(riders+0x8)
    li $at, 0x2
    beq $v0, $at, 4f
     li $at, 0x3
    beq $v0, $at, 7f
     li $at, 0x3
    b 7f
     li $at, 0x3
1:
    lh $t6, 0x1C($a2)
    li $t9, 0x100
    addiu $t7, $t6, 0x26
    sh $t7, 0x1C($a2)
    lh $t8, 0x1C($a2)
    li $t0, 0x1
    slti $at, $t8, 0x100
    bne $at, $zero, 2f
     nop
    sh $t9, 0x1C($a2)
    sb $t0, 0x1E($a2)
2:
    lbu $v1, 0x1E($a2)
    b 7f
     li $at, 0x3
3:
    lbu $t1, %lo(riders+0x8)($t1)
    li $t2, 0x2
    bne $a0, $t1, 7f
     li $at, 0x3
    sb $t2, 0x1E($a2)
    b 6f
     andi $v1, $t2, 0xFF
4:
    lh $t3, 0x18($a2)
    li $t6, 0x3
    addiu $t4, $t3, 0x20
    sh $t4, 0x18($a2)
    lh $t5, 0x18($a2)
    nop
    slti $at, $t5, 0xA0
    bne $at, $zero, 5f
     nop
    sb $t6, 0x1E($a2)
5:
    lbu $v1, 0x1E($a2)
    nop
6:
    li $at, 0x3
7:
    bne $v1, $at, 8f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 9f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(ModeHeadingDraw)
    addiu $a1, $a1, %lo(ModeHeadingDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001B7D8 ModeHeadingInit
# WHAT IT DOES: Sets up the main menu's heading, unseen.
# HOW: Its place and state, then on as ModeHeadingUpdate.
# Entry: the heading. Exit: nothing.
.section .text.ModeHeadingInit, "ax", @progbits
.globl ModeHeadingInit
ModeHeadingInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x5C
    lui $a1, %hi(ModeHeadingUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ModeHeadingUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001B814 ModeMoneyDraw
# WHAT IT DOES: Draws the first rider's money in the main menu.
# HOW: A dark box, a label and the sum.
# Entry: the money. Exit: nothing.
.section .text.ModeMoneyDraw, "ax", @progbits
.globl ModeMoneyDraw
ModeMoneyDraw:
    addiu $sp, $sp, -0x58
    sw $s0, 0x30($sp)
    move $s0, $a0
    sw $ra, 0x34($sp)
    lh $a1, 0x1A($s0)
    lh $a0, 0x18($a0)
    li $a2, 0x5000
    jal MenuShadeBoxDraw
     li $a3, 0x4000
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t2, 0x1C($s0)
    addiu $a0, $a0, 0x8
    addiu $a1, $a1, 0x4
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x11
    jal SheetSpriteDrawLit
     sw $t2, 0x1C($sp)
    lui $a2, %hi(riders+0xC)
    lw $a2, %lo(riders+0xC)($a2)
    lui $a1, %hi(D_800E0AE0)
    addiu $a1, $a1, %lo(D_800E0AE0)
    jal sprintf
     addiu $a0, $sp, 0x40
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lh $t7, 0x1C($s0)
    addiu $a0, $a0, 0x10
    addiu $a1, $a1, 0x10
    sll $t5, $a1, 16
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    sra $a1, $t5, 16
    addiu $a2, $sp, 0x40
    move $a3, $zero
    jal AsciiTextDraw
     sw $t7, 0x10($sp)
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8001B8F0 ModeMoneyUpdate
# WHAT IT DOES: Fades the money in, and slides it out to the right once a mode
#   is chosen.
# HOW: 0x26 of alpha, then 0x20 of x a frame.
# Entry: the money. Exit: nothing; it frees itself when it is gone.
.section .text.ModeMoneyUpdate, "ax", @progbits
.globl ModeMoneyUpdate
ModeMoneyUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x1E($a0)
    move $a2, $a0
    beq $v1, $zero, 1f
     move $v0, $v1
    li $a0, 0x1
    beq $v1, $a0, 3f
     lui $t1, %hi(riders+0x8)
    li $at, 0x2
    beq $v0, $at, 4f
     li $at, 0x3
    beq $v0, $at, 7f
     li $at, 0x3
    b 7f
     li $at, 0x3
1:
    lh $t6, 0x1C($a2)
    li $t9, 0x100
    addiu $t7, $t6, 0x26
    sh $t7, 0x1C($a2)
    lh $t8, 0x1C($a2)
    li $t0, 0x1
    slti $at, $t8, 0x100
    bne $at, $zero, 2f
     nop
    sh $t9, 0x1C($a2)
    sb $t0, 0x1E($a2)
2:
    lbu $v1, 0x1E($a2)
    b 7f
     li $at, 0x3
3:
    lbu $t1, %lo(riders+0x8)($t1)
    li $t2, 0x2
    bne $a0, $t1, 7f
     li $at, 0x3
    sb $t2, 0x1E($a2)
    b 6f
     andi $v1, $t2, 0xFF
4:
    lh $t3, 0x18($a2)
    li $t6, 0x3
    addiu $t4, $t3, 0x20
    sh $t4, 0x18($a2)
    lh $t5, 0x18($a2)
    nop
    slti $at, $t5, 0xA0
    bne $at, $zero, 5f
     nop
    sb $t6, 0x1E($a2)
5:
    lbu $v1, 0x1E($a2)
    nop
6:
    li $at, 0x3
7:
    bne $v1, $at, 8f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 9f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(ModeMoneyDraw)
    addiu $a1, $a1, %lo(ModeMoneyDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001B9F0 ModeMoneyInit
# WHAT IT DOES: Sets up the money in the main menu, unseen.
# HOW: Its place and state, then on as ModeMoneyUpdate.
# Entry: the money. Exit: nothing.
.section .text.ModeMoneyInit, "ax", @progbits
.globl ModeMoneyInit
ModeMoneyInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x30
    li $t7, 0x40
    lui $a1, %hi(ModeMoneyUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ModeMoneyUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001BA2C MenuShadeBoxDraw
# WHAT IT DOES: Draws the dark see-through box menus put behind their figures.
# HOW: A white texture of 16 by 8 stretched, black at alpha 100; the drawing
#   state is set back by a list of commands at the end.
# Entry: the box's place from the middle of the screen; its size as a scale of
#   16 by 8, 0x1000 is one. Exit: nothing.
.section .text.MenuShadeBoxDraw, "ax", @progbits
.globl MenuShadeBoxDraw
MenuShadeBoxDraw:
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    addiu $sp, $sp, -0x48
    lw $v0, 0x0($v1)
    sw $a0, 0x48($sp)
    addiu $t6, $v0, 0x8
    sw $a1, 0x4C($sp)
    sw $a2, 0x50($sp)
    sw $a3, 0x54($sp)
    sw $t6, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    sw $t7, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xBA00                      # 0xBA000E02
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xE02
    sw $t9, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFC11                      # 0xFC11FE23
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0xFE23
    li $t8, -0x805
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x50                        # 0x00504240
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t6, 0xB900                      # 0xB900031D
    ori $t6, $t6, 0x31D
    ori $t7, $t7, 0x4240
    sw $t7, 0x4($v0)
    sw $t6, 0x0($v0)
    move $t3, $v0
    lw $v0, 0x0($v1)
    lui $t6, %hi(white_texture)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t9, 0xFD88                      # 0xFD880007
    ori $t9, $t9, 0x7
    addiu $t6, $t6, %lo(white_texture)
    sw $t6, 0x4($v0)
    sw $t9, 0x0($v0)
    move $t4, $v0
    lw $v0, 0x0($v1)
    lui $t9, 0x708                       # 0x07080200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xF588                      # 0xF5880200
    ori $t8, $t8, 0x200
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t8, 0x0($v0)
    move $t5, $v0
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $v0, 0x10($sp)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x702                       # 0x07020020
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $v0, 0xC($sp)
    ori $t8, $t8, 0x20
    lui $t6, 0xF400                      # 0xF4000000
    sw $t6, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $v0, 0x8($sp)
    sw $t6, 0x0($v0)
    lw $t7, 0x8($sp)
    lui $t6, 0xF580                      # 0xF5800200
    sw $zero, 0x4($t7)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $v0, 0x4($sp)
    sw $t6, 0x0($v0)
    lw $t9, 0x4($sp)
    lui $t7, 0x8                         # 0x00080200
    ori $t7, $t7, 0x200
    sw $t7, 0x4($t9)
    lw $v0, 0x0($v1)
    lui $t7, 0x4                         # 0x00040020
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0x20
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v0)
    sw $t7, 0x4($v0)
    move $a0, $v0
    lw $v0, 0x0($v1)
    li $t8, 0x64
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t6, 0xFA00                      # 0xFA000000
    sw $t6, 0x0($v0)
    sw $t8, 0x4($v0)
    lui $t9, %hi(view_middle_x)
    lh $t9, %lo(view_middle_x)($t9)
    lh $t7, 0x4A($sp)
    lh $t8, 0x4E($sp)
    addu $t0, $t7, $t9
    lui $t7, %hi(view_middle_y)
    lh $t7, %lo(view_middle_y)($t7)
    lhu $a2, 0x52($sp)
    addu $t1, $t8, $t7
    move $a1, $v0
    sll $t8, $a2, 4
    lw $v0, 0x0($v1)
    sll $t6, $t0, 2
    sll $t7, $t8, 2
    move $t0, $t6
    sll $t9, $t1, 2
    move $t1, $t9
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lhu $a3, 0x56($sp)
    move $t2, $v0
    bgez $t7, 1f
     sra $t9, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t9, $at, 12
1:
    addu $t6, $t9, $t0
    andi $t8, $t6, 0xFFF
    sll $t7, $t8, 12
    sll $t6, $a3, 3
    sll $t8, $t6, 2
    lui $at, 0xE400                      # 0xE4000000
    or $t9, $t7, $at
    bgez $t8, 2f
     sra $t7, $t8, 12
    addiu $at, $t8, 0xFFF
    sra $t7, $at, 12
2:
    addu $t6, $t7, $t1
    andi $t8, $t6, 0xFFF
    or $t7, $t9, $t8
    andi $t6, $t0, 0xFFF
    sll $t9, $t6, 12
    sw $t7, 0x0($t2)
    andi $t8, $t1, 0xFFF
    or $t7, $t9, $t8
    sw $t7, 0x4($t2)
    lw $v0, 0x0($v1)
    lui $t9, 0xB400                      # 0xB4000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t6, 0x40                        # 0x00400000
    div $zero, $t6, $a2
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    move $t3, $v0
    lw $v0, 0x0($v1)
    lui $t9, 0x40                        # 0x00400000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t7, 0xB300                      # 0xB3000000
    sw $t7, 0x0($v0)
    move $t4, $v0
    bne $a2, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $a2, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 4f
     nop
    break 6
4:
    mflo $t8
    move $t7, $t8
    sll $t6, $t7, 16
    div $zero, $t9, $a3
    bne $a3, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $a3, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 6f
     nop
    break 6
6:
    mflo $t7
    andi $t9, $t7, 0xFFFF
    or $t8, $t6, $t9
    sw $t8, 0x4($t4)
    lw $v0, 0x0($v1)
    lui $t9, %hi(flat_dl)
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    addiu $t9, $t9, %lo(flat_dl)
    lui $t6, 0x600                       # 0x06000000
    addiu $sp, $sp, 0x48
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    jr $ra
     move $a0, $v0
