# The boards that turn in the players' windows on the board menu: the one under
# the cursor, and the one that takes its place when the cursor moves.

.set noreorder
.set noat
.set nomacro

# @routine 80023880 BoardModelsDraw
# WHAT IT DOES: Draws the board under a player's cursor in his window.
# HOW: Runs once a window. With a single player who tries paintings (board_design_tried is
#   set) window 1 is player 0's as well. While the list moves it draws the board
#   that comes in; when it blinks it draws every second frame. The character with
#   boards of his own has them after the twelve others, in one painting.
# Entry: the object. Exit: nothing.
.section .text.BoardModelsDraw, "ax", @progbits
.globl BoardModelsDraw
BoardModelsDraw:
    lui $a1, %hi(board_design_tried)
    lhu $a1, %lo(board_design_tried)($a1)
    addiu $sp, $sp, -0x58
    sw $ra, 0x14($sp)
    beq $a1, $zero, 1f
     sw $a0, 0x58($sp)
    lui $a0, %hi(view_number)
    lbu $a0, %lo(view_number)($a0)
    li $a2, 0x1
    bne $a2, $a0, 1f
     nop
    b 2f
     move $t0, $zero
1:
    lui $a0, %hi(view_number)
    lbu $a0, %lo(view_number)($a0)
    li $a2, 0x1
    move $t0, $a0
2:
    lui $v1, %hi(board_scroll_step)
    addu $v1, $v1, $t0
    lbu $v1, %lo(board_scroll_step)($v1)
    lw $t7, 0x58($sp)
    beq $v1, $zero, 3f
     andi $t6, $v1, 0x1
    beq $t6, $zero, 12f
3:
     addu $t8, $t7, $t0
    lbu $v0, 0xFC($t8)
    sll $t5, $t0, 4
    beq $v0, $zero, 4f
     andi $t9, $v0, 0x1
    beq $t9, $zero, 13f
     lw $ra, 0x14($sp)
4:
    bne $a2, $v1, 5f
     subu $t5, $t5, $t0
    lw $t1, 0x58($sp)
    sll $t2, $t0, 1
    addu $t3, $t1, $t2
    lbu $a3, 0xF5($t3)
    b 6f
     sll $t5, $t5, 3
5:
    sll $t4, $t0, 2
    subu $t4, $t4, $t0
    sll $t4, $t4, 5
    addu $t4, $t4, $t0
    sll $t4, $t4, 2
    subu $t4, $t4, $t0
    sll $t4, $t4, 2
    lui $a3, %hi(riders+0x6)
    addu $a3, $a3, $t4
    lbu $a3, %lo(riders+0x6)($a3)
    nop
    sll $t5, $t5, 3
6:
    addu $t5, $t5, $t0
    sll $t5, $t5, 5
    subu $t5, $t5, $t0
    sll $t5, $t5, 3
    addu $t6, $t5, $a3
    lui $v0, %hi(board_colors)
    addu $v0, $v0, $t6
    lb $v0, %lo(board_colors)($v0)
    li $at, -0x1
    bne $v0, $at, 7f
     sll $t8, $a0, 2
    b 8f
     li $v1, 0x9
7:
    andi $v1, $v0, 0xFF
8:
    beq $a1, $zero, 9f
     subu $t8, $t8, $a0
    bne $a2, $a0, 9f
     nop
    addiu $v1, $a1, -0x1
    andi $t7, $v1, 0xFF
    move $v1, $t7
9:
    sll $t8, $t8, 5
    addu $t8, $t8, $a0
    sll $t8, $t8, 2
    subu $t8, $t8, $a0
    lui $t9, %hi(riders)
    addiu $t9, $t9, %lo(riders)
    sll $t8, $t8, 2
    addu $v0, $t8, $t9
    lbu $t1, 0x5($v0)
    li $at, 0x5
    bne $t1, $at, 10f
     sll $t6, $t0, 5
    li $at, 0x3
    div $zero, $a3, $at
    move $v1, $zero
    mfhi $t2
    addiu $a3, $t2, 0xC
    andi $t3, $a3, 0xFF
    move $a3, $t3
10:
    lbu $t4, 0x6($v0)
    lw $t5, 0x58($sp)
    slti $at, $t4, 0x9
    bne $at, $zero, 11f
     addiu $a0, $t5, 0x1C
    move $v1, $zero
11:
    addu $a1, $t5, $t6
    addiu $a1, $a1, 0x3C
    addiu $a2, $sp, 0x30
    sb $v1, 0x2E($sp)
    jal XformJoin
     sb $a3, 0x2F($sp)
    jal MatrixMake
     addiu $a0, $sp, 0x30
    lw $t0, 0x58($sp)
    lbu $v1, 0x2E($sp)
    lbu $a3, 0x2F($sp)
    beq $v0, $zero, 12f
     sw $v0, 0x18($t0)
    sll $a1, $a3, 16
    sll $a2, $v1, 16
    sra $t8, $a2, 16
    sra $t7, $a1, 16
    move $a1, $t7
    move $a2, $t8
    jal BoardDraw
     move $a0, $v0
12:
    lw $ra, 0x14($sp)
13:
    addiu $sp, $sp, 0x58
    jr $ra
     nop

# @routine 80023A68 BoardModelsUpdate
# WHAT IT DOES: Runs the boards under the cursors: in from the side, turning,
#   up or down with the list, blinking when chosen, out when the menu ends.
# HOW: The menu can set a player's state, blink and turn through board_menu; they are
#   taken over when the state there differs. On a move the board that comes in is
#   the kind before or after this one; place 3 of the list holds the special board
#   and 8 stands for the last kind. A blink of 15 frames ends the choice.
# Entry: the object. Exit: nothing; it frees itself and clears menu_object_b.
# @table 800E0DBC BoardModelsUpdate_table
.section .text.BoardModelsUpdate, "ax", @progbits
.globl BoardModelsUpdate
BoardModelsUpdate:
    addiu $sp, $sp, -0x88
    sw $ra, 0x3C($sp)
    lui $ra, %hi(player_count)
    addiu $ra, $ra, %lo(player_count)
    lbu $t6, 0x0($ra)
    sw $s4, 0x28($sp)
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    blez $t6, 38f
     move $s4, $zero
    lui $s6, %hi(board_menu)
    addiu $t7, $a0, 0x3C
    addiu $t8, $a0, 0xBC
    lui $fp, %hi(riders)
    lui $t5, %hi(board_menu_leave_frames)
    addiu $t5, $t5, %lo(board_menu_leave_frames)
    addiu $fp, $fp, %lo(riders)
    sw $t8, 0x40($sp)
    sw $t7, 0x44($sp)
    addiu $s6, $s6, %lo(board_menu)
    move $t1, $zero
    move $s1, $a0
    move $s2, $a0
    move $s3, $a0
    move $s7, $a0
    li $s5, 0x3
    li $t4, 0x60C
    lui $t3, 0x20                        # 0x00200000
    li $t2, 0x1
    li $t0, 0x2
    li $a3, 0x4
1:
    lbu $a1, 0x4($s6)
    lbu $v1, 0x100($s1)
    lui $t8, %hi(scene_signal)
    beq $a1, $v1, 2f
     move $a0, $v1
    sb $a1, 0x100($s1)
    lbu $t9, 0xC($s6)
    lui $t6, %hi(board_menu)
    addiu $t6, $t6, %lo(board_menu)
    addu $v0, $t1, $t6
    sb $t9, 0xFC($s1)
    lhu $t7, 0x14($v0)
    nop
    sh $t7, 0xEC($s2)
    sb $zero, 0xC($s6)
    sh $zero, 0x14($v0)
    lbu $v1, 0x100($s1)
    nop
    move $a0, $v1
2:
    lw $t8, %lo(scene_signal)($t8)
    slti $at, $a0, 0x5
    beq $t8, $zero, 3f
     nop
    beq $at, $zero, 4f
     sltiu $at, $a0, 0xA
    sb $a3, 0x100($s1)
    sh $zero, 0xEC($s2)
    lbu $v1, 0x100($s1)
    nop
    move $a0, $v1
3:
    sltiu $at, $a0, 0xA
4:
    beq $at, $zero, 35f
     sll $t9, $a0, 2
    lui $at, %hi(BoardModelsUpdate_table)
    addu $at, $at, $t9
    lw $t9, %lo(BoardModelsUpdate_table)($at)
    nop
    jr $t9
     nop
5:
    lw $t6, 0xBC($s3)
    lui $at, 0xFFE0                      # 0xFFE00000
    addu $t7, $t6, $at
    bgtz $t7, 6f
     sw $t7, 0xBC($s3)
    sw $zero, 0xBC($s3)
    sb $t2, 0x100($s1)
6:
    lbu $v1, 0x100($s1)
    b 35f
     nop
7:
    lui $t9, %hi(board_scroll_step)
    addiu $t9, $t9, %lo(board_scroll_step)
    addu $a1, $s4, $t9
    lbu $t6, 0x0($a1)
    sll $a0, $s4, 2
    andi $t7, $t6, 0x1
    beq $t7, $zero, 19f
     lui $t8, %hi(board_list_offset)
    sll $t9, $s4, 2
    subu $t9, $t9, $s4
    sll $t9, $t9, 5
    addu $t9, $t9, $s4
    addiu $t8, $t8, %lo(board_list_offset)
    addu $v1, $a0, $t8
    sll $t9, $t9, 2
    lw $t6, 0x0($v1)
    subu $t9, $t9, $s4
    sll $t9, $t9, 2
    bgez $t6, 11f
     addu $v0, $fp, $t9
    lbu $t7, 0x11($v0)
    nop
    slti $at, $t7, 0x9
    bne $at, $zero, 8f
     nop
    b 14f
     sh $t0, 0xF4($s2)
8:
    lbu $t8, 0x6($v0)
    nop
    div $zero, $t8, $s5
    bne $s5, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $s5, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 10f
     nop
    break 6
10:
    mfhi $t9
    addiu $t6, $t9, -0x1
    b 14f
     sh $t6, 0xF4($s2)
11:
    lbu $t7, 0x6($v0)
    nop
    div $zero, $t7, $s5
    bne $s5, $zero, 12f
     nop
    break 7
12:
    li $at, -0x1
    bne $s5, $at, 13f
     lui $at, 0x8000                      # 0x80000000
    bne $t7, $at, 13f
     nop
    break 6
13:
    mfhi $t8
    addiu $t9, $t8, 0x1
    sh $t9, 0xF4($s2)
14:
    lh $v0, 0xF4($s2)
    lui $t6, %hi(board_list+0x3)
    bgez $v0, 15f
     li $at, 0x8
    sh $t0, 0xF4($s2)
    lh $v0, 0xF4($s2)
    nop
15:
    bne $s5, $v0, 16f
     addu $t6, $t6, $a0
    lbu $t6, %lo(board_list+0x3)($t6)
    nop
    sh $t6, 0xF4($s2)
    lh $v0, 0xF4($s2)
    nop
16:
    bne $v0, $at, 17f
     li $t6, 0x2
    sh $t0, 0xF4($s2)
17:
    lbu $t7, 0x0($a1)
    nop
    bne $s5, $t7, 18f
     nop
    lw $t8, 0x0($v1)
    nop
    subu $t9, $zero, $t8
    sw $t9, 0xC0($s3)
18:
    sb $t6, 0x100($s1)
    b 35f
     andi $v1, $t6, 0xFF
19:
    lui $t7, %hi(current_task)
    lw $t7, %lo(current_task)($t7)
    li $at, 0x9
    lw $t8, 0x20($t7)
    li $t9, 0x8
    bne $t8, $at, 35f
     nop
    sb $t9, 0x100($s1)
    b 35f
     andi $v1, $t9, 0xFF
20:
    lui $t7, %hi(board_list_offset)
    addiu $t7, $t7, %lo(board_list_offset)
    sll $t6, $s4, 2
    addu $v1, $t6, $t7
    lw $t8, 0x0($v1)
    move $v0, $t3
    bgez $t8, 21f
     nop
    lui $v0, 0xFFE0                      # 0xFFE00000
21:
    lw $t9, 0xC0($s3)
    nop
    addu $t6, $t9, $v0
    sw $t6, 0xC0($s3)
    lw $t7, 0x0($v1)
    nop
    bne $t7, $v0, 22f
     nop
    sb $t2, 0x100($s1)
22:
    lbu $v1, 0x100($s1)
    b 35f
     nop
23:
    lbu $t9, 0xFC($s1)
    nop
    addiu $t6, $t9, 0x1
    sb $t6, 0xFC($s1)
    lbu $t7, 0x0($t5)
    nop
    beq $t7, $zero, 24f
     nop
    sb $t2, 0x0($t5)
24:
    lbu $t8, 0xFC($s1)
    li $at, 0xF
    bne $t8, $at, 25f
     nop
    sb $zero, 0xFC($s1)
    sb $a3, 0x100($s1)
    lbu $t9, 0x0($ra)
    li $at, 0x1
    bne $t9, $at, 25f
     li $t6, 0x3
    li $t7, 0x10
    sb $t6, 0x8($fp)
    sb $t7, 0x0($t5)
25:
    lbu $v1, 0x100($s1)
    b 35f
     nop
26:
    multu $s4, $t4
    li $t7, 0x5
    mflo $t8
    addu $t9, $fp, $t8
    lbu $t6, 0x8($t9)
    nop
    bne $s5, $t6, 35f
     nop
    sb $t7, 0x100($s1)
    b 35f
     andi $v1, $t7, 0xFF
27:
    lw $t8, 0xBC($s3)
    lui $at, 0x100                       # 0x01000000
    addu $t9, $t8, $t3
    bne $t9, $at, 28f
     sw $t9, 0xBC($s3)
    li $t7, 0x6
    sb $t7, 0x100($s1)
28:
    lbu $v1, 0x100($s1)
    b 35f
     nop
29:
    multu $s4, $t4
    mflo $t8
    addu $t9, $fp, $t8
    bne $s4, $t0, 30f
     sb $a3, 0x8($t9)
    lbu $t6, 0x0($ra)
    nop
    bne $s5, $t6, 30f
     nop
    sb $a3, 0x122C($fp)
30:
    lbu $v1, 0x100($s1)
    b 35f
     nop
31:
    multu $s4, $t4
    li $t6, 0x5
    mflo $t7
    addu $t8, $fp, $t7
    lbu $t9, 0x8($t8)
    lui $t7, %hi(current_task)
    bne $s5, $t9, 32f
     nop
    sb $t6, 0x100($s1)
    b 35f
     andi $v1, $t6, 0xFF
32:
    lw $t7, %lo(current_task)($t7)
    li $at, 0x9
    lw $t8, 0x20($t7)
    li $t9, 0x8
    bne $t8, $at, 35f
     nop
    sb $t9, 0x100($s1)
    b 35f
     andi $v1, $t9, 0xFF
33:
    lw $t6, 0xBC($s3)
    lui $at, 0xC0                        # 0x00C00000
    addu $t7, $t6, $t3
    bne $t7, $at, 34f
     sw $t7, 0xBC($s3)
    li $t9, 0x9
    sb $t9, 0x100($s1)
34:
    lbu $v1, 0x100($s1)
    nop
35:
    beq $v1, $zero, 36f
     slti $at, $v1, 0x3
    beq $at, $zero, 37f
     lw $a0, 0x44($sp)
    lhu $t6, 0xEC($s2)
    nop
    addiu $t8, $t6, 0x20
    sh $t8, 0xEC($s2)
    andi $t9, $t8, 0xFFF
    sh $t9, 0xEC($s2)
36:
    lw $a0, 0x44($sp)
37:
    lh $a1, 0xEC($s2)
    jal TurnY
     sw $t1, 0x64($sp)
    lw $a0, 0x44($sp)
    lw $a1, 0x40($sp)
    jal TurnPoint
     addiu $a2, $sp, 0x78
    lw $t6, 0x78($sp)
    lw $t1, 0x64($sp)
    sw $t6, 0x50($s7)
    lw $t7, 0x7C($sp)
    lui $ra, %hi(player_count)
    sw $t7, 0x54($s7)
    lw $t8, 0x80($sp)
    addiu $ra, $ra, %lo(player_count)
    sw $t8, 0x58($s7)
    lw $t6, 0x44($sp)
    lbu $t9, 0x100($s1)
    addiu $t7, $t6, 0x20
    lbu $t6, 0x0($ra)
    lw $t8, 0x40($sp)
    addiu $s4, $s4, 0x1
    sb $t9, 0x4($s6)
    lui $t5, %hi(board_menu_leave_frames)
    slt $at, $s4, $t6
    addiu $t9, $t8, 0xC
    sw $t9, 0x40($sp)
    sw $t7, 0x44($sp)
    addiu $s6, $s6, 0x1
    addiu $s1, $s1, 0x1
    addiu $s2, $s2, 0x2
    addiu $s3, $s3, 0xC
    addiu $s7, $s7, 0x20
    addiu $t5, $t5, %lo(board_menu_leave_frames)
    li $a3, 0x4
    li $t0, 0x2
    li $t2, 0x1
    lui $t3, 0x20                        # 0x00200000
    li $t4, 0x60C
    bne $at, $zero, 1b
     addiu $t1, $t1, 0x2
38:
    lui $fp, %hi(riders)
    addiu $fp, $fp, %lo(riders)
    lbu $t7, 0x8($fp)
    li $at, 0x4
    beq $t7, $at, 39f
     nop
    lbu $t8, 0x100($s0)
    li $at, 0x9
    bne $t8, $at, 40f
     lui $a0, %hi(scene_draw_lists)
39:
    jal ObjectFree
     move $a0, $s0
    jal BoardMenuPartEnded
     li $a0, 0x1
    lui $at, %hi(menu_object_b)
    b 41f
     sw $zero, %lo(menu_object_b)($at)
40:
    lui $a1, %hi(BoardModelsDraw)
    addiu $a1, $a1, %lo(BoardModelsDraw)
    addiu $a0, $a0, %lo(scene_draw_lists)
    jal DrawQueueAdd
     move $a2, $s0
41:
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x88
.section .rodata.BoardModelsUpdate_table, "a", @progbits
BoardModelsUpdate_table:
    .word 5b
    .word 7b
    .word 20b
    .word 23b
    .word 26b
    .word 27b
    .word 29b
    .word 31b
    .word 33b
    .word 35b

# @routine 80024050 BoardModelsInit
# WHAT IT DOES: Starts the boards under the cursors, all four out at the side.
# HOW: Sets each player's place and turn and the slant all are seen at.
# Entry: the object. Exit: nothing.
.section .text.BoardModelsInit, "ax", @progbits
.globl BoardModelsInit
BoardModelsInit:
    addiu $sp, $sp, -0x70
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x3C($sp)
    move $s1, $a0
    move $s2, $a0
    addiu $s3, $a0, 0x3C
    move $s4, $a0
    move $s5, $zero
    move $s6, $a0
    addiu $s7, $a0, 0xBC
    lui $fp, 0xC0                        # 0x00C00000
1:
    sw $fp, 0xBC($s2)
    sw $zero, 0xC0($s2)
    sw $zero, 0xC4($s2)
    sh $zero, 0xEC($s4)
    lh $a1, 0xEC($s4)
    jal TurnY
     move $a0, $s3
    move $a0, $s3
    move $a1, $s7
    jal TurnPoint
     addiu $a2, $sp, 0x60
    lw $t6, 0x60($sp)
    addiu $s5, $s5, 0x2
    sw $t6, 0x50($s1)
    lw $t7, 0x64($sp)
    li $at, 0x8
    sw $t7, 0x54($s1)
    lw $t8, 0x68($sp)
    addiu $s1, $s1, 0x20
    sw $t8, 0x38($s1)
    addiu $s6, $s6, 0x1
    addiu $s3, $s3, 0x20
    addiu $s2, $s2, 0xC
    addiu $s7, $s7, 0xC
    addiu $s4, $s4, 0x2
    bne $s5, $at, 1b
     sb $zero, 0xFF($s6)
    sw $zero, 0x30($s0)
    sw $zero, 0x34($s0)
    sw $zero, 0x38($s0)
    addiu $a0, $s0, 0x1C
    li $a1, 0x400
    jal TurnYX
     li $a2, 0x280
    lui $a1, %hi(BoardModelsUpdate)
    addiu $a1, $a1, %lo(BoardModelsUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80024168 BoardNextModelsDraw
# WHAT IT DOES: Draws the second board of a player's window, the one that is
#   seen only while the list moves.
# HOW: As BoardModelsDraw, with the two boards' parts exchanged: this one is on while
#   board_scroll_step is not 0 and shows the coming board when it is 3.
# Entry: the object. Exit: nothing.
.section .text.BoardNextModelsDraw, "ax", @progbits
.globl BoardNextModelsDraw
BoardNextModelsDraw:
    lui $a1, %hi(board_design_tried)
    lhu $a1, %lo(board_design_tried)($a1)
    addiu $sp, $sp, -0x58
    sw $ra, 0x14($sp)
    beq $a1, $zero, 1f
     sw $a0, 0x58($sp)
    lui $a0, %hi(view_number)
    lbu $a0, %lo(view_number)($a0)
    li $at, 0x1
    bne $a0, $at, 1f
     nop
    b 2f
     move $t0, $zero
1:
    lui $a0, %hi(view_number)
    lbu $a0, %lo(view_number)($a0)
    nop
    move $t0, $a0
2:
    lui $v1, %hi(board_scroll_step)
    addu $v1, $v1, $t0
    lbu $v1, %lo(board_scroll_step)($v1)
    li $at, 0x2
    beq $v1, $at, 3f
     andi $t6, $v1, 0x1
    beq $t6, $zero, 14f
     nop
3:
    lw $t7, 0x58($sp)
    li $a2, 0x3
    addu $t8, $t7, $t0
    lbu $v0, 0xFC($t8)
    sll $t5, $t0, 4
    beq $v0, $zero, 4f
     andi $t9, $v0, 0x1
    beq $t9, $zero, 14f
     nop
4:
    bne $a2, $v1, 5f
     subu $t5, $t5, $t0
    lw $t1, 0x58($sp)
    sll $t2, $t0, 1
    addu $t3, $t1, $t2
    lbu $a3, 0xF5($t3)
    b 6f
     sll $t5, $t5, 3
5:
    sll $t4, $t0, 2
    subu $t4, $t4, $t0
    sll $t4, $t4, 5
    addu $t4, $t4, $t0
    sll $t4, $t4, 2
    subu $t4, $t4, $t0
    sll $t4, $t4, 2
    lui $a3, %hi(riders+0x6)
    addu $a3, $a3, $t4
    lbu $a3, %lo(riders+0x6)($a3)
    nop
    sll $t5, $t5, 3
6:
    addu $t5, $t5, $t0
    sll $t5, $t5, 5
    subu $t5, $t5, $t0
    sll $t5, $t5, 3
    addu $t6, $t5, $a3
    lui $v0, %hi(board_colors)
    addu $v0, $v0, $t6
    lb $v0, %lo(board_colors)($v0)
    li $at, -0x1
    bne $v0, $at, 7f
     sll $t8, $a0, 2
    b 8f
     li $v1, 0x9
7:
    andi $v1, $v0, 0xFF
8:
    beq $a1, $zero, 9f
     subu $t8, $t8, $a0
    li $at, 0x1
    bne $a0, $at, 9f
     nop
    addiu $v1, $a1, -0x1
    andi $t7, $v1, 0xFF
    move $v1, $t7
9:
    sll $t8, $t8, 5
    addu $t8, $t8, $a0
    sll $t8, $t8, 2
    subu $t8, $t8, $a0
    lui $t9, %hi(riders)
    addiu $t9, $t9, %lo(riders)
    sll $t8, $t8, 2
    addu $v0, $t8, $t9
    lbu $t1, 0x5($v0)
    li $at, 0x5
    bne $t1, $at, 12f
     sll $t5, $t0, 5
    div $zero, $a3, $a2
    move $v1, $zero
    bne $a2, $zero, 10f
     nop
    break 7
10:
    li $at, -0x1
    bne $a2, $at, 11f
     lui $at, 0x8000                      # 0x80000000
    bne $a3, $at, 11f
     nop
    break 6
11:
    mfhi $a3
    addiu $a3, $a3, 0xC
    andi $t2, $a3, 0xFF
    move $a3, $t2
12:
    lbu $t3, 0x6($v0)
    lw $t4, 0x58($sp)
    slti $at, $t3, 0x9
    bne $at, $zero, 13f
     addiu $a0, $t4, 0x1C
    move $v1, $zero
13:
    addu $a1, $t4, $t5
    addiu $a1, $a1, 0x3C
    addiu $a2, $sp, 0x30
    sb $v1, 0x2E($sp)
    jal XformJoin
     sb $a3, 0x2F($sp)
    jal MatrixMake
     addiu $a0, $sp, 0x30
    lw $t0, 0x58($sp)
    lbu $v1, 0x2E($sp)
    lbu $a3, 0x2F($sp)
    beq $v0, $zero, 14f
     sw $v0, 0x18($t0)
    sll $a1, $a3, 16
    sll $a2, $v1, 16
    sra $t7, $a2, 16
    sra $t6, $a1, 16
    move $a1, $t6
    move $a2, $t7
    jal BoardDraw
     move $a0, $v0
14:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x58
    jr $ra
     nop

# @routine 80024380 BoardNextModelsUpdate
# WHAT IT DOES: Runs the second boards, in step with BoardModelsUpdate.
# HOW: The same steps with the second half of board_menu. This one also wears board_list_offset
#   down as the list moves and steps board_scroll_step on when it stands again, and tells the
#   flow when it has left.
# Entry: the object. Exit: nothing; it frees itself and clears menu_object_c.
# @table 800E0DE4 BoardNextModelsUpdate_table
.section .text.BoardNextModelsUpdate, "ax", @progbits
.globl BoardNextModelsUpdate
BoardNextModelsUpdate:
    addiu $sp, $sp, -0x88
    sw $ra, 0x3C($sp)
    lui $ra, %hi(player_count)
    addiu $ra, $ra, %lo(player_count)
    lbu $t6, 0x0($ra)
    sw $s3, 0x24($sp)
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    blez $t6, 36f
     move $s3, $zero
    lui $s6, %hi(board_menu)
    addiu $t7, $a0, 0x3C
    addiu $t8, $a0, 0xBC
    lui $fp, %hi(riders)
    lui $t4, %hi(board_menu_leave_frames)
    lui $t2, %hi(current_task)
    addiu $t2, $t2, %lo(current_task)
    addiu $t4, $t4, %lo(board_menu_leave_frames)
    addiu $fp, $fp, %lo(riders)
    sw $t8, 0x40($sp)
    sw $t7, 0x44($sp)
    addiu $s6, $s6, %lo(board_menu)
    move $t5, $zero
    move $s1, $a0
    move $s2, $a0
    move $s4, $a0
    move $s7, $a0
    li $s5, 0x3
    li $t3, 0x60C
    lui $t1, 0x20                        # 0x00200000
    li $t0, 0x2
    li $a3, 0x4
1:
    lbu $a0, 0x8($s6)
    lbu $v1, 0x100($s1)
    lui $t6, %hi(board_menu)
    beq $a0, $v1, 2f
     lui $t8, %hi(scene_signal)
    sb $a0, 0x100($s1)
    lbu $t9, 0x10($s6)
    addiu $t6, $t6, %lo(board_menu)
    addu $v0, $t5, $t6
    sb $t9, 0xFC($s1)
    lhu $t7, 0x1C($v0)
    nop
    sh $t7, 0xEC($s2)
    sb $zero, 0x10($s6)
    sh $zero, 0x1C($v0)
    lbu $v1, 0x100($s1)
    nop
2:
    lw $t8, %lo(scene_signal)($t8)
    slti $at, $v1, 0x5
    beq $t8, $zero, 3f
     nop
    beq $at, $zero, 4f
     sltiu $at, $v1, 0xA
    sb $a3, 0x100($s1)
    sh $zero, 0xEC($s2)
    lbu $v1, 0x100($s1)
    nop
3:
    sltiu $at, $v1, 0xA
4:
    beq $at, $zero, 33f
     sll $t9, $v1, 2
    lui $at, %hi(BoardNextModelsUpdate_table)
    addu $at, $at, $t9
    lw $t9, %lo(BoardNextModelsUpdate_table)($at)
    nop
    jr $t9
     nop
5:
    lui $t6, %hi(board_scroll_step)
    addiu $t6, $t6, %lo(board_scroll_step)
    addu $a0, $s3, $t6
    lbu $t7, 0x0($a0)
    sll $a1, $s3, 2
    andi $t8, $t7, 0x1
    beq $t8, $zero, 17f
     lui $t9, %hi(board_list_offset)
    sll $t6, $s3, 2
    subu $t6, $t6, $s3
    sll $t6, $t6, 5
    addu $t6, $t6, $s3
    addiu $t9, $t9, %lo(board_list_offset)
    addu $v1, $a1, $t9
    sll $t6, $t6, 2
    lw $t7, 0x0($v1)
    subu $t6, $t6, $s3
    sll $t6, $t6, 2
    bgez $t7, 9f
     addu $v0, $fp, $t6
    lbu $t8, 0x11($v0)
    nop
    slti $at, $t8, 0x9
    bne $at, $zero, 6f
     nop
    b 12f
     sh $t0, 0xF4($s2)
6:
    lbu $t9, 0x6($v0)
    nop
    div $zero, $t9, $s5
    bne $s5, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $s5, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 8f
     nop
    break 6
8:
    mfhi $t6
    addiu $t7, $t6, -0x1
    b 12f
     sh $t7, 0xF4($s2)
9:
    lbu $t8, 0x6($v0)
    nop
    div $zero, $t8, $s5
    bne $s5, $zero, 10f
     nop
    break 7
10:
    li $at, -0x1
    bne $s5, $at, 11f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 11f
     nop
    break 6
11:
    mfhi $t9
    addiu $t6, $t9, 0x1
    sh $t6, 0xF4($s2)
12:
    lh $v0, 0xF4($s2)
    lui $t7, %hi(board_list+0x3)
    bgez $v0, 13f
     li $at, 0x8
    sh $t0, 0xF4($s2)
    lh $v0, 0xF4($s2)
    nop
13:
    bne $s5, $v0, 14f
     addu $t7, $t7, $a1
    lbu $t7, %lo(board_list+0x3)($t7)
    nop
    sh $t7, 0xF4($s2)
    lh $v0, 0xF4($s2)
    nop
14:
    bne $v0, $at, 15f
     li $t7, 0x2
    sh $t0, 0xF4($s2)
15:
    lbu $t8, 0x0($a0)
    li $at, 0x1
    bne $t8, $at, 16f
     nop
    lw $t9, 0x0($v1)
    nop
    subu $t6, $zero, $t9
    sw $t6, 0xC0($s4)
16:
    sb $t7, 0x100($s1)
    b 33f
     andi $v1, $t7, 0xFF
17:
    lw $t8, 0x0($t2)
    li $at, 0x9
    lw $t9, 0x20($t8)
    li $t6, 0x8
    bne $t9, $at, 34f
     slti $at, $v1, 0x3
    sb $t6, 0x100($s1)
    b 33f
     andi $v1, $t6, 0xFF
18:
    lui $t8, %hi(board_list_offset)
    addiu $t8, $t8, %lo(board_list_offset)
    sll $t7, $s3, 2
    addu $v1, $t7, $t8
    lw $t9, 0x0($v1)
    move $v0, $t1
    bgez $t9, 19f
     nop
    lui $v0, 0xFFE0                      # 0xFFE00000
19:
    lw $t6, 0xC0($s4)
    nop
    addu $t7, $t6, $v0
    sw $t7, 0xC0($s4)
    lw $t8, 0x0($v1)
    li $t7, 0x1
    subu $t9, $t8, $v0
    bne $t9, $zero, 20f
     sw $t9, 0x0($v1)
    lui $t8, %hi(board_scroll_step)
    addiu $t8, $t8, %lo(board_scroll_step)
    sb $t7, 0x100($s1)
    addu $a0, $s3, $t8
    lbu $t9, 0x0($a0)
    nop
    addiu $t7, $t9, 0x1
    sb $t7, 0x0($a0)
    andi $t8, $t7, 0x3
    sb $t8, 0x0($a0)
20:
    lbu $v1, 0x100($s1)
    b 34f
     slti $at, $v1, 0x3
21:
    lbu $t9, 0xFC($s1)
    li $t8, 0x1
    addiu $t6, $t9, 0x1
    sb $t6, 0xFC($s1)
    lbu $t7, 0x0($t4)
    nop
    beq $t7, $zero, 22f
     nop
    sb $t8, 0x0($t4)
22:
    lbu $t9, 0xFC($s1)
    li $at, 0xF
    bne $t9, $at, 23f
     nop
    sb $zero, 0xFC($s1)
    sb $a3, 0x100($s1)
    lbu $t6, 0x0($ra)
    li $at, 0x1
    bne $t6, $at, 23f
     li $t7, 0x3
    li $t8, 0x10
    sb $t7, 0x8($fp)
    sb $t8, 0x0($t4)
23:
    lbu $v1, 0x100($s1)
    b 34f
     slti $at, $v1, 0x3
24:
    multu $s3, $t3
    li $t8, 0x5
    mflo $t9
    addu $t6, $fp, $t9
    lbu $t7, 0x8($t6)
    nop
    bne $s5, $t7, 34f
     slti $at, $v1, 0x3
    sb $t8, 0x100($s1)
    b 33f
     andi $v1, $t8, 0xFF
25:
    lw $t9, 0xBC($s4)
    lui $at, 0x100                       # 0x01000000
    addu $t6, $t9, $t1
    bne $t6, $at, 26f
     sw $t6, 0xBC($s4)
    li $t8, 0x6
    sb $t8, 0x100($s1)
26:
    lbu $v1, 0x100($s1)
    b 34f
     slti $at, $v1, 0x3
27:
    multu $s3, $t3
    mflo $t9
    addu $t6, $fp, $t9
    bne $s3, $t0, 28f
     sb $a3, 0x8($t6)
    lbu $t7, 0x0($ra)
    nop
    bne $s5, $t7, 28f
     nop
    sb $a3, 0x122C($fp)
28:
    lbu $v1, 0x100($s1)
    b 34f
     slti $at, $v1, 0x3
29:
    multu $s3, $t3
    li $t7, 0x5
    mflo $t8
    addu $t9, $fp, $t8
    lbu $t6, 0x8($t9)
    nop
    bne $s5, $t6, 30f
     nop
    sb $t7, 0x100($s1)
    b 33f
     andi $v1, $t7, 0xFF
30:
    lw $t8, 0x0($t2)
    li $at, 0x9
    lw $t9, 0x20($t8)
    li $t6, 0x8
    bne $t9, $at, 34f
     slti $at, $v1, 0x3
    sb $t6, 0x100($s1)
    b 33f
     andi $v1, $t6, 0xFF
31:
    lw $t7, 0xBC($s4)
    lui $at, 0xC0                        # 0x00C00000
    addu $t8, $t7, $t1
    bne $t8, $at, 32f
     sw $t8, 0xBC($s4)
    li $t6, 0x9
    sb $t6, 0x100($s1)
    lw $t8, 0x0($t2)
    li $t7, 0xB
    sw $t7, 0x20($t8)
32:
    lbu $v1, 0x100($s1)
    nop
33:
    slti $at, $v1, 0x3
34:
    beq $at, $zero, 35f
     lw $a0, 0x44($sp)
    lhu $t9, 0xEC($s2)
    nop
    addiu $t7, $t9, 0x20
    sh $t7, 0xEC($s2)
    andi $t8, $t7, 0xFFF
    sh $t8, 0xEC($s2)
    lw $a0, 0x44($sp)
35:
    lh $a1, 0xEC($s2)
    jal TurnY
     sw $t5, 0x64($sp)
    lw $a0, 0x44($sp)
    lw $a1, 0x40($sp)
    jal TurnPoint
     addiu $a2, $sp, 0x78
    lw $t9, 0x78($sp)
    lw $t5, 0x64($sp)
    sw $t9, 0x50($s7)
    lw $t6, 0x7C($sp)
    lui $ra, %hi(player_count)
    sw $t6, 0x54($s7)
    lw $t7, 0x80($sp)
    addiu $ra, $ra, %lo(player_count)
    sw $t7, 0x58($s7)
    lw $t9, 0x44($sp)
    lbu $t8, 0x100($s1)
    addiu $t6, $t9, 0x20
    lbu $t9, 0x0($ra)
    lw $t7, 0x40($sp)
    addiu $s3, $s3, 0x1
    sb $t8, 0x8($s6)
    lui $t2, %hi(current_task)
    lui $t4, %hi(board_menu_leave_frames)
    slt $at, $s3, $t9
    addiu $t8, $t7, 0xC
    sw $t8, 0x40($sp)
    sw $t6, 0x44($sp)
    addiu $s6, $s6, 0x1
    addiu $s1, $s1, 0x1
    addiu $s2, $s2, 0x2
    addiu $s4, $s4, 0xC
    addiu $s7, $s7, 0x20
    addiu $t4, $t4, %lo(board_menu_leave_frames)
    addiu $t2, $t2, %lo(current_task)
    li $a3, 0x4
    li $t0, 0x2
    lui $t1, 0x20                        # 0x00200000
    li $t3, 0x60C
    bne $at, $zero, 1b
     addiu $t5, $t5, 0x2
36:
    lui $fp, %hi(riders)
    addiu $fp, $fp, %lo(riders)
    lbu $t6, 0x8($fp)
    li $at, 0x4
    beq $t6, $at, 37f
     nop
    lbu $t7, 0x100($s0)
    li $at, 0x9
    bne $t7, $at, 38f
     lui $a0, %hi(scene_draw_lists)
37:
    jal ObjectFree
     move $a0, $s0
    jal BoardMenuPartEnded
     li $a0, 0x2
    lui $at, %hi(menu_object_c)
    b 39f
     sw $zero, %lo(menu_object_c)($at)
38:
    lui $a1, %hi(BoardNextModelsDraw)
    addiu $a1, $a1, %lo(BoardNextModelsDraw)
    addiu $a0, $a0, %lo(scene_draw_lists)
    jal DrawQueueAdd
     move $a2, $s0
39:
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x88
.section .rodata.BoardNextModelsUpdate_table, "a", @progbits
BoardNextModelsUpdate_table:
    .word 33b
    .word 5b
    .word 18b
    .word 21b
    .word 24b
    .word 25b
    .word 27b
    .word 29b
    .word 31b
    .word 33b

# @routine 80024968 BoardNextModelsInit
# WHAT IT DOES: Starts the second boards, one place away from the first.
# HOW: As BoardModelsInit, but they stand at once and the menu's copy of the states is
#   set too.
# Entry: the object. Exit: nothing.
.section .text.BoardNextModelsInit, "ax", @progbits
.globl BoardNextModelsInit
BoardNextModelsInit:
    addiu $sp, $sp, -0x70
    sw $s3, 0x24($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lui $s3, %hi(board_menu)
    move $s0, $a0
    sw $ra, 0x3C($sp)
    addiu $s3, $s3, %lo(board_menu)
    move $s1, $a0
    move $s2, $a0
    addiu $s4, $a0, 0x3C
    move $s5, $a0
    move $s6, $a0
    addiu $s7, $a0, 0xBC
    li $fp, 0x1
1:
    lui $t6, 0x80                        # 0x00800000
    sw $zero, 0xBC($s2)
    sw $t6, 0xC0($s2)
    sw $zero, 0xC4($s2)
    sh $zero, 0xEC($s5)
    lh $a1, 0xEC($s5)
    jal TurnY
     move $a0, $s4
    move $a0, $s4
    move $a1, $s7
    jal TurnPoint
     addiu $a2, $sp, 0x60
    lw $t7, 0x60($sp)
    lui $t0, %hi(board_menu+0x4)
    sw $t7, 0x50($s1)
    lw $t8, 0x64($sp)
    addiu $t0, $t0, %lo(board_menu+0x4)
    sw $t8, 0x54($s1)
    lw $t9, 0x68($sp)
    addiu $s3, $s3, 0x1
    sw $t9, 0x58($s1)
    sb $fp, 0x100($s6)
    addiu $s1, $s1, 0x20
    addiu $s6, $s6, 0x1
    addiu $s4, $s4, 0x20
    addiu $s2, $s2, 0xC
    addiu $s7, $s7, 0xC
    addiu $s5, $s5, 0x2
    bne $s3, $t0, 1b
     sb $fp, 0x7($s3)
    sw $zero, 0x30($s0)
    sw $zero, 0x34($s0)
    sw $zero, 0x38($s0)
    addiu $a0, $s0, 0x1C
    li $a1, 0x400
    jal TurnYX
     li $a2, 0x280
    lui $a1, %hi(BoardNextModelsUpdate)
    addiu $a1, $a1, %lo(BoardNextModelsUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x70
