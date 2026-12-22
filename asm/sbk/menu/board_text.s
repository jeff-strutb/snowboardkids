# The text of the board menu for a single player: what the board under the
# cursor is like, its level, and in the shop its price.

.set noreorder
.set noat
.set nomacro

# @routine 80026C4C BoardTextDraw
# WHAT IT DOES: Writes the text: while the cursor is on a kind what that kind is
#   like, while it is on the levels which level, and in the shop the level's
#   number and price.
# HOW: A notice takes everything else's place. The level is kept while the
#   levels fold up, since the step in menu_question_step no longer tells it. The price is
#   turned into signs from its last digit on, in a field of 5, 6 or 7; an
#   ordinary board's first level has five signs that are no digits instead.
# Entry: the text. Exit: nothing.
.section .text.BoardTextDraw, "ax", @progbits
.globl BoardTextDraw
BoardTextDraw:
    lui $a1, %hi(board_menu)
    addiu $a1, $a1, %lo(board_menu)
    lhu $v0, 0x2C($a1)
    addiu $sp, $sp, -0x60
    sw $ra, 0x1C($sp)
    bne $v0, $zero, 39f
     sw $a0, 0x60($sp)
    lui $t6, %hi(board_level_text_on)
    lbu $t6, %lo(board_level_text_on)($t6)
    lui $t2, %hi(riders)
    bne $t6, $zero, 8f
     li $a3, 0x1
    addiu $t2, $t2, %lo(riders)
    lbu $v0, 0x8($t2)
    li $v1, 0x3
    beq $v0, $zero, 1f
     lui $t9, %hi(board_kind_texts)
    beq $v1, $v0, 1f
     nop
    li $a0, 0x9
    bne $a0, $v0, 8f
     nop
1:
    lbu $v0, 0x2E($a1)
    li $at, 0x1
    bne $v0, $at, 2f
     li $v1, 0x3
    b 7f
     li $v0, 0x3
2:
    li $at, 0x2
    bne $v0, $at, 3f
     nop
    b 7f
     li $v0, 0x4
3:
    lbu $a2, 0x6($t2)
    nop
    slti $at, $a2, 0x9
    bne $at, $zero, 4f
     nop
    slti $at, $a2, 0xC
    beq $at, $zero, 4f
     nop
    b 7f
     li $v0, 0x5
4:
    div $zero, $a2, $v1
    bne $v1, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $v1, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 6f
     nop
    break 6
6:
    mfhi $v0
    andi $t7, $v0, 0xFFFF
    move $v0, $t7
7:
    sll $t8, $v0, 3
    addu $t8, $t8, $v0
    sll $t8, $t8, 2
    subu $t8, $t8, $v0
    sll $t8, $t8, 1
    addiu $t9, $t9, %lo(board_kind_texts)
    addu $t3, $t8, $t9
    b 22f
     sw $t3, 0x58($sp)
8:
    lui $v0, %hi(menu_question_step)
    lh $v0, %lo(menu_question_step)($v0)
    lui $t2, %hi(riders)
    slti $at, $v0, 0x2
    addiu $t2, $t2, %lo(riders)
    li $v1, 0x3
    bne $at, $zero, 9f
     li $a0, 0x9
    bne $a0, $v0, 10f
     slti $at, $v0, 0x5
9:
    li $t4, 0x1
    b 11f
     sh $t4, 0x2E($sp)
10:
    beq $at, $zero, 12f
     slti $at, $v0, 0x5
    addiu $t5, $v0, -0x1
    sh $t5, 0x2E($sp)
11:
    slti $at, $v0, 0x5
12:
    bne $at, $zero, 13f
     lw $t8, 0x60($sp)
    beq $a0, $v0, 13f
     lw $t8, 0x60($sp)
    lw $t7, 0x60($sp)
    li $t6, 0x1
    sb $t6, 0x20($t7)
    lw $t8, 0x60($sp)
13:
    lui $t6, %hi(menu_mode)
    lbu $t9, 0x20($t8)
    nop
    bne $t9, $zero, 14f
     nop
    lhu $t3, 0x2E($sp)
    b 15f
     sb $t3, 0x1F($t8)
14:
    lw $t4, 0x60($sp)
    nop
    lbu $t5, 0x1F($t4)
    nop
    sh $t5, 0x2E($sp)
15:
    lbu $t6, %lo(menu_mode)($t6)
    nop
    bne $v1, $t6, 18f
     nop
    lbu $a2, 0x6($t2)
    nop
    slti $at, $a2, 0x9
    beq $at, $zero, 18f
     nop
    div $zero, $a2, $v1
    lui $t3, %hi(board_level_texts)
    addiu $t3, $t3, %lo(board_level_texts)
    bne $v1, $zero, 16f
     nop
    break 7
16:
    li $at, -0x1
    bne $v1, $at, 17f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 17f
     nop
    break 6
17:
    mfhi $t7
    sll $t9, $t7, 2
    subu $t9, $t9, $t7
    sll $t9, $t9, 4
    addu $t8, $t9, $t3
    b 22f
     sw $t8, 0x58($sp)
18:
    lbu $a2, 0x6($t2)
    nop
    slti $at, $a2, 0x9
    bne $at, $zero, 21f
     slti $at, $a2, 0xC
    beq $at, $zero, 21f
     nop
    lhu $t4, 0x2E($sp)
    lui $t5, %hi(board_list+0xF)
    addu $t5, $t5, $t4
    lbu $t5, %lo(board_list+0xF)($t5)
    lui $t7, %hi(special_board_texts)
    div $zero, $t5, $v1
    addiu $t7, $t7, %lo(special_board_texts)
    bne $v1, $zero, 19f
     nop
    break 7
19:
    li $at, -0x1
    bne $v1, $at, 20f
     lui $at, 0x8000                      # 0x80000000
    bne $t5, $at, 20f
     nop
    break 6
20:
    mfhi $a1
    sll $t6, $a1, 2
    subu $t6, $t6, $a1
    sll $t6, $t6, 5
    addu $a2, $t6, $t7
    b 22f
     sw $a2, 0x58($sp)
21:
    lui $a2, %hi(select_board_level_text)
    addiu $a2, $a2, %lo(select_board_level_text)
    sw $a2, 0x58($sp)
22:
    lw $t9, 0x60($sp)
    lw $a2, 0x58($sp)
    lh $t3, 0x1C($t9)
    lh $a0, 0x18($t9)
    lh $a1, 0x1A($t9)
    sw $zero, 0x14($sp)
    jal TextDrawColour
     sw $t3, 0x10($sp)
    lui $t8, %hi(menu_mode)
    lbu $t8, %lo(menu_mode)($t8)
    li $v1, 0x3
    lw $t1, 0x60($sp)
    lui $t2, %hi(riders)
    bne $v1, $t8, 40f
     addiu $t2, $t2, %lo(riders)
    lbu $v0, 0x8($t2)
    li $at, 0x1
    beq $v0, $at, 23f
     lui $t4, %hi(menu_places)
    li $at, 0x2
    bne $v0, $at, 40f
     nop
23:
    lb $t4, %lo(menu_places)($t4)
    lui $t5, %hi(special_board_bits)
    bne $v1, $t4, 24f
     ori $t8, $zero, 0xFFFF
    lbu $t5, %lo(special_board_bits)($t5)
    nop
    andi $t6, $t5, 0x7
    bne $t6, $zero, 25f
     nop
24:
    lhu $t3, 0x2E($sp)
    ori $t7, $zero, 0xFFFC
    li $t9, 0x6
    sh $t7, 0x44($sp)
    sh $t9, 0x46($sp)
    sh $t8, 0x4A($sp)
    sh $t3, 0x48($sp)
    lh $a1, 0x1A($t1)
    lh $a0, 0x18($t1)
    lh $t9, 0x1C($t1)
    addiu $a1, $a1, 0x10
    addiu $a0, $a0, 0x48
    sll $t4, $a0, 16
    sll $t6, $a1, 16
    sra $a1, $t6, 16
    sra $a0, $t4, 16
    sw $zero, 0x14($sp)
    addiu $a2, $sp, 0x44
    li $a3, 0x1
    jal TextDrawColour
     sw $t9, 0x10($sp)
    lui $t2, %hi(riders)
    lw $t1, 0x60($sp)
    addiu $t2, $t2, %lo(riders)
    li $v1, 0x3
25:
    lui $t3, %hi(shop_menu_choice)
    lbu $t3, %lo(shop_menu_choice)($t3)
    addiu $t0, $sp, 0x44
    bne $t3, $zero, 40f
     ori $t8, $zero, 0xFFFC
    lhu $v0, 0x2E($sp)
    li $t4, 0x6
    slti $at, $v0, 0x2
    sh $t8, 0x44($sp)
    beq $at, $zero, 26f
     sh $t4, 0x46($sp)
    lbu $t5, 0x6($t2)
    nop
    slti $at, $t5, 0x9
    bne $at, $zero, 36f
     nop
26:
    lbu $a2, 0x6($t2)
    lui $a0, %hi(board_prices)
    slti $at, $a2, 0x9
    bne $at, $zero, 27f
     addiu $t5, $sp, 0x44
    lui $a1, %hi(board_list+0xF)
    addu $a1, $a1, $v0
    lbu $a1, %lo(board_list+0xF)($a1)
    b 30f
     sll $t9, $a1, 2
27:
    div $zero, $a2, $v1
    bne $v1, $zero, 28f
     nop
    break 7
28:
    li $at, -0x1
    bne $v1, $at, 29f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 29f
     nop
    break 6
29:
    mfhi $t6
    nop
    nop
    multu $v0, $v1
    mflo $t7
    addu $a1, $t6, $t7
    addiu $a1, $a1, -0x3
    sll $t9, $a1, 2
30:
    addu $a0, $a0, $t9
    lw $a0, %lo(board_prices)($a0)
    li $t6, 0x10
    sltiu $at, $a0, 0x2710
    beq $at, $zero, 31f
     ori $t7, $zero, 0xFFFF
    b 32f
     li $a3, 0x5
31:
    lui $at, 0x1                         # 0x000186A0
    ori $at, $at, 0x86A0
    sltu $at, $a0, $at
    beq $at, $zero, 32f
     li $a3, 0x7
    b 32f
     li $a3, 0x6
32:
    beq $a0, $zero, 35f
     move $a1, $zero
    sll $t3, $a3, 1
    addu $v1, $t0, $t3
    li $v0, 0xA
33:
    divu $zero, $a0, $v0
    addiu $v1, $v1, -0x2
    bne $v0, $zero, 34f
     nop
    break 7
34:
    mfhi $t8
    mflo $a0
    sh $t8, 0x2($v1)
    bne $a0, $zero, 33b
     nop
35:
    sll $t4, $a3, 1
    addu $v0, $t4, $t5
    slti $at, $a2, 0x9
    sh $t6, 0x2($v0)
    bne $at, $zero, 37f
     sh $t7, 0x4($v0)
    b 38f
     lh $a0, 0x18($t1)
36:
    li $a1, 0x3
    sll $t3, $a1, 1
    li $t9, 0x2B
    sh $t9, 0x48($sp)
    addu $v0, $t0, $t3
    li $v1, 0x2B
    sh $v1, 0x0($v0)
    sh $v1, 0x2($v0)
    sh $v1, 0x4($v0)
    sh $v1, 0x6($v0)
    ori $t8, $zero, 0xFFFF
    sh $t8, 0x52($sp)
37:
    lh $a0, 0x18($t1)
38:
    lh $a1, 0x1A($t1)
    lh $t9, 0x1C($t1)
    addiu $a0, $a0, 0x20
    addiu $a1, $a1, 0x20
    sll $t6, $a1, 16
    sll $t4, $a0, 16
    sra $a0, $t4, 16
    sra $a1, $t6, 16
    sw $zero, 0x14($sp)
    addiu $a2, $sp, 0x44
    li $a3, 0x1
    jal TextDrawColour
     sw $t9, 0x10($sp)
    b 41f
     lw $ra, 0x1C($sp)
39:
    lw $t5, 0x60($sp)
    sll $t3, $v0, 2
    subu $t3, $t3, $v0
    sll $t3, $t3, 3
    addu $t3, $t3, $v0
    lh $t6, 0x1C($t5)
    sll $t3, $t3, 1
    lui $t4, %hi(shop_refusal_texts)
    lh $a0, 0x18($t5)
    lh $a1, 0x1A($t5)
    addiu $t4, $t4, %lo(shop_refusal_texts)
    addiu $t8, $t3, -0x32
    addu $a2, $t8, $t4
    sw $zero, 0x14($sp)
    li $a3, 0x1
    jal TextDrawColour
     sw $t6, 0x10($sp)
40:
    lw $ra, 0x1C($sp)
41:
    addiu $sp, $sp, 0x60
    jr $ra
     nop

# @routine 800271CC BoardTextUpdate
# WHAT IT DOES: Fades the text in and moves it out and back with its window.
# HOW: Follows the menu's flow as the window does. The kept level is let go as
#   soon as the cursor is on the kinds again.
# Entry: the text. Exit: nothing.
# @table 800E0E78 BoardTextUpdate_table
.section .text.BoardTextUpdate, "ax", @progbits
.globl BoardTextUpdate
BoardTextUpdate:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x20($t6)
    li $at, 0x1
    bne $v0, $at, 1f
     move $a2, $a0
    li $t7, 0x2
    sb $t7, 0x1E($a0)
    lw $t8, 0x0($v1)
    nop
    lw $v0, 0x20($t8)
    nop
1:
    li $a0, 0x3
    bne $a0, $v0, 2f
     nop
    lbu $t9, 0x1E($a2)
    li $t0, 0x5
    slti $at, $t9, 0x5
    beq $at, $zero, 2f
     nop
    sb $t0, 0x1E($a2)
2:
    lbu $t1, 0x1E($a2)
    nop
    sltiu $at, $t1, 0x7
    beq $at, $zero, 10f
     sll $t1, $t1, 2
    lui $at, %hi(BoardTextUpdate_table)
    addu $at, $at, $t1
    lw $t1, %lo(BoardTextUpdate_table)($at)
    nop
    jr $t1
     nop
3:
    lh $t2, 0x1C($a2)
    nop
    addiu $t3, $t2, 0x26
    sh $t3, 0x1C($a2)
    lh $t4, 0x1C($a2)
    nop
    slti $at, $t4, 0x100
    bne $at, $zero, 10f
     li $t5, 0x100
    li $t6, 0x1
    sh $t5, 0x1C($a2)
    b 10f
     sb $t6, 0x1E($a2)
4:
    lui $t7, %hi(riders+0x8)
    lbu $t7, %lo(riders+0x8)($t7)
    li $t8, 0x2
    bne $a0, $t7, 10f
     nop
    b 10f
     sb $t8, 0x1E($a2)
5:
    lh $t9, 0x18($a2)
    nop
    addiu $t0, $t9, -0x20
    sh $t0, 0x18($a2)
    lh $t1, 0x18($a2)
    nop
    slti $at, $t1, -0xFF
    beq $at, $zero, 10f
     nop
    lw $t2, 0x0($v1)
    li $t4, 0x4
    lw $t3, 0x20($t2)
    li $t5, 0x3
    beq $t3, $zero, 6f
     nop
    b 10f
     sb $t4, 0x1E($a2)
6:
    b 10f
     sb $t5, 0x1E($a2)
7:
    lw $t6, 0x0($v1)
    li $at, 0x9
    lw $t7, 0x20($t6)
    li $t8, 0x3
    bne $t7, $at, 10f
     nop
    b 10f
     sb $t8, 0x1E($a2)
8:
    lh $t9, 0x18($a2)
    li $t2, -0x84
    addiu $t0, $t9, 0x20
    sh $t0, 0x18($a2)
    lh $t1, 0x18($a2)
    li $t3, 0x6
    slti $at, $t1, -0x84
    bne $at, $zero, 10f
     nop
    sh $t2, 0x18($a2)
    b 10f
     sb $t3, 0x1E($a2)
9:
    lw $t4, 0x0($v1)
    li $at, 0x4
    lw $t5, 0x20($t4)
    li $t6, 0x1
    bne $t5, $at, 10f
     nop
    sb $t6, 0x1E($a2)
10:
    lui $t7, %hi(riders+0x8)
    lbu $t7, %lo(riders+0x8)($t7)
    nop
    bne $t7, $zero, 11f
     nop
    sb $zero, 0x20($a2)
11:
    lbu $t8, 0x1E($a2)
    nop
    bne $a0, $t8, 12f
     nop
    jal ObjectFree
     move $a0, $a2
    jal BoardMenuPartEnded
     li $a0, 0x6
    b 13f
     lw $ra, 0x14($sp)
12:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(BoardTextDraw)
    addiu $a1, $a1, %lo(BoardTextDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
13:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.BoardTextUpdate_table, "a", @progbits
BoardTextUpdate_table:
    .word 3b
    .word 4b
    .word 5b
    .word 10b
    .word 7b
    .word 8b
    .word 9b

# @routine 800273C4 BoardTextInit
# WHAT IT DOES: Starts the text, clear.
# HOW: Sets its place and state and hands it to BoardTextUpdate.
# Entry: the object. Exit: nothing.
.section .text.BoardTextInit, "ax", @progbits
.globl BoardTextInit
BoardTextInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x84
    li $t7, 0xC
    lui $a1, %hi(BoardTextUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    sb $zero, 0x20($a0)
    sb $zero, 0x1F($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(BoardTextUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
