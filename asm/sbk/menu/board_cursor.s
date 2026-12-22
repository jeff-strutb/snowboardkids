# The glowing frame on the board menu's list, one for each player.

.set noreorder
.set noat
.set nomacro

# @routine 80025AA8 BoardCursorDraw
# WHAT IT DOES: Draws each player's frame on the entry his cursor is on.
# HOW: A single player has a larger frame from another sheet. Nothing is drawn
#   while board_menu_left is set.
# Entry: the frames. Exit: nothing.
.section .text.BoardCursorDraw, "ax", @progbits
.globl BoardCursorDraw
BoardCursorDraw:
    addiu $sp, $sp, -0x50
    lui $t6, %hi(board_menu_left)
    lbu $t6, %lo(board_menu_left)($t6)
    sw $s4, 0x3C($sp)
    move $s4, $a0
    sw $ra, 0x4C($sp)
    sw $s7, 0x48($sp)
    sw $s6, 0x44($sp)
    sw $s5, 0x40($sp)
    sw $s3, 0x38($sp)
    sw $s2, 0x34($sp)
    sw $s1, 0x30($sp)
    bne $t6, $zero, 5f
     sw $s0, 0x2C($sp)
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    move $s3, $zero
    blez $v0, 5f
     move $s2, $a0
    lui $s7, %hi(loaded_blocks)
    addiu $s7, $s7, %lo(loaded_blocks)
    li $s6, 0x1
1:
    lbu $t7, 0x30($s2)
    lui $t8, %hi(menu_places)
    slti $at, $t7, 0x2
    beq $at, $zero, 4f
     addiu $t8, $t8, %lo(menu_places)
    sll $t9, $s3, 1
    addu $s0, $s4, $t9
    bne $s6, $v0, 2f
     addu $s5, $s3, $t8
    li $s1, 0x7
    b 3f
     li $v0, 0x25
2:
    li $s1, 0x13
    li $v0, 0x21
3:
    sll $t0, $v0, 1
    addu $t1, $s7, $t0
    lh $a0, 0x0($t1)
    jal MemoryAddress
     nop
    lbu $t2, 0x38($s2)
    lb $t3, 0x0($s5)
    lh $t5, 0x20($s0)
    multu $t2, $t3
    lh $a0, 0x18($s0)
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t0, 0x28($s0)
    sw $zero, 0x20($sp)
    move $a2, $v0
    andi $a3, $s1, 0xFFFF
    sw $t0, 0x1C($sp)
    mflo $t4
    addu $a1, $t4, $t5
    sll $t6, $a1, 16
    jal SheetSpriteDrawLit
     sra $a1, $t6, 16
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    nop
4:
    addiu $s3, $s3, 0x1
    slt $at, $s3, $v0
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x1
5:
    lw $ra, 0x4C($sp)
    lw $s0, 0x2C($sp)
    lw $s1, 0x30($sp)
    lw $s2, 0x34($sp)
    lw $s3, 0x38($sp)
    lw $s4, 0x3C($sp)
    lw $s5, 0x40($sp)
    lw $s6, 0x44($sp)
    lw $s7, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80025BE4 BoardCursorUpdate
# WHAT IT DOES: Fades the frames in, lets them glow, and hides one while its
#   player looks at the levels.
# HOW: Each state is copied to board_menu for the menu. Player 0's state ends the object.
# Entry: the frames. Exit: nothing.
# @table 800E0E44 BoardCursorUpdate_table
.section .text.BoardCursorUpdate, "ax", @progbits
.globl BoardCursorUpdate
BoardCursorUpdate:
    addiu $sp, $sp, -0x30
    sw $s5, 0x28($sp)
    lui $s5, %hi(player_count)
    addiu $s5, $s5, %lo(player_count)
    lbu $t6, 0x0($s5)
    sw $ra, 0x2C($sp)
    sw $s4, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    move $a2, $a0
    blez $t6, 16f
     move $a1, $zero
    lui $t1, %hi(board_menu)
    lui $s2, %hi(current_task)
    lui $ra, %hi(menu_mode)
    lui $t5, %hi(scene_signal)
    lui $t4, %hi(riders)
    addiu $t4, $t4, %lo(riders)
    addiu $t5, $t5, %lo(scene_signal)
    addiu $ra, $ra, %lo(menu_mode)
    addiu $s2, $s2, %lo(current_task)
    addiu $t1, $t1, %lo(board_menu)
    move $v1, $a0
    li $s4, 0x2
    li $s3, 0x1
    li $s1, 0x9
    li $s0, 0x60C
    li $t3, 0x1
    li $t2, 0x100
    li $t0, 0x4
    li $a3, 0x3
1:
    lw $t7, 0x0($t5)
    nop
    beq $t7, $zero, 2f
     nop
    lbu $t8, 0x0($ra)
    nop
    beq $a3, $t8, 2f
     nop
    sb $t0, 0x30($v1)
2:
    lbu $v0, 0x30($v1)
    nop
    sltiu $at, $v0, 0x5
    beq $at, $zero, 14f
     sll $t9, $v0, 2
    lui $at, %hi(BoardCursorUpdate_table)
    addu $at, $at, $t9
    lw $t9, %lo(BoardCursorUpdate_table)($at)
    nop
    jr $t9
     nop
3:
    sll $t6, $a1, 1
    addu $v0, $a2, $t6
    lh $t7, 0x28($v0)
    nop
    addiu $t8, $t7, 0x26
    sh $t8, 0x28($v0)
    lh $t9, 0x28($v0)
    nop
    slti $at, $t9, 0x100
    bne $at, $zero, 4f
     nop
    sh $t2, 0x28($v0)
    sb $t3, 0x30($v1)
4:
    lbu $v0, 0x30($v1)
    b 15f
     lbu $t7, 0x0($s5)
5:
    sll $t6, $a1, 2
    subu $t6, $t6, $a1
    sll $t6, $t6, 5
    addu $t6, $t6, $a1
    lbu $t8, 0x34($v1)
    sll $t6, $t6, 2
    subu $t6, $t6, $a1
    sll $t6, $t6, 2
    sll $t7, $a1, 1
    slti $at, $t8, 0x10
    addu $v0, $a2, $t7
    beq $at, $zero, 6f
     addu $a0, $t4, $t6
    lh $t9, 0x28($v0)
    nop
    addiu $t6, $t9, -0x9
    b 7f
     sh $t6, 0x28($v0)
6:
    lh $t7, 0x28($v0)
    nop
    addiu $t8, $t7, 0x9
    sh $t8, 0x28($v0)
7:
    lbu $t9, 0x34($v1)
    nop
    addiu $t6, $t9, 0x1
    andi $t7, $t6, 0x1F
    sb $t7, 0x34($v1)
    lbu $t8, 0x8($a0)
    nop
    beq $s3, $t8, 8f
     nop
    lbu $t9, 0x8($t4)
    nop
    bne $a3, $t9, 9f
     nop
8:
    sb $s4, 0x30($v1)
9:
    lbu $v0, 0x30($v1)
    b 15f
     lbu $t7, 0x0($s5)
10:
    multu $a1, $s0
    sll $t7, $a1, 1
    addu $t8, $a2, $t7
    mflo $t6
    addu $a0, $t4, $t6
    lbu $v0, 0x8($a0)
    nop
    bne $a3, $v0, 11f
     nop
    sb $t0, 0x30($v1)
    lbu $v0, 0x8($a0)
    nop
11:
    bne $v0, $zero, 12f
     nop
    sb $t3, 0x30($v1)
    sh $t2, 0x28($t8)
    sb $zero, 0x34($v1)
12:
    lw $t9, 0x0($s2)
    nop
    lw $t6, 0x20($t9)
    nop
    bne $s1, $t6, 13f
     nop
    sb $t0, 0x30($v1)
13:
    lbu $v0, 0x30($v1)
    nop
14:
    lbu $t7, 0x0($s5)
15:
    addiu $a1, $a1, 0x1
    slt $at, $a1, $t7
    addiu $t1, $t1, 0x1
    addiu $v1, $v1, 0x1
    bne $at, $zero, 1b
     sb $v0, -0x1($t1)
16:
    lbu $t8, 0x30($a2)
    li $at, 0x4
    bne $t8, $at, 17f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 18f
     lw $ra, 0x2C($sp)
17:
    lui $a1, %hi(BoardCursorDraw)
    addiu $a1, $a1, %lo(BoardCursorDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x2C($sp)
18:
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30
.section .rodata.BoardCursorUpdate_table, "a", @progbits
BoardCursorUpdate_table:
    .word 3b
    .word 5b
    .word 10b
    .word 14b
    .word 14b

# @routine 80025E6C BoardCursorInit
# WHAT IT DOES: Starts the frames on the lists' places, clear.
# HOW: Reads the tables the list itself is placed by.
# Entry: the object. Exit: nothing.
.section .text.BoardCursorInit, "ax", @progbits
.globl BoardCursorInit
BoardCursorInit:
    lui $t5, %hi(player_count)
    addiu $t5, $t5, %lo(player_count)
    lbu $v0, 0x0($t5)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    slti $at, $v0, 0x3
    move $s0, $a0
    beq $at, $zero, 1f
     sw $ra, 0x1C($sp)
    b 2f
     addiu $a2, $v0, -0x1
1:
    li $a2, 0x2
2:
    blez $v0, 6f
     move $v1, $zero
    sll $t6, $a2, 2
    subu $t6, $t6, $a2
    lui $t7, %hi(board_list_layouts)
    lui $t9, %hi(board_list_places)
    addiu $t9, $t9, %lo(board_list_places)
    addiu $t7, $t7, %lo(board_list_layouts)
    sll $t6, $t6, 2
    lui $a3, %hi(has_special_board)
    sll $t8, $a2, 3
    lui $t3, %hi(riders)
    addiu $t3, $t3, %lo(riders)
    addu $t1, $t8, $t9
    addiu $a3, $a3, %lo(has_special_board)
    addu $t0, $t6, $t7
    move $a0, $s0
    move $a1, $s0
    li $t4, 0x60C
    li $t2, 0x5
3:
    lbu $t6, 0x0($a3)
    addiu $a3, $a3, 0x1
    beq $t6, $zero, 4f
     nop
    multu $v1, $t4
    li $a2, 0x1
    mflo $t7
    addu $t8, $t3, $t7
    lbu $t9, 0x5($t8)
    nop
    bne $t2, $t9, 5f
     nop
4:
    b 5f
     move $a2, $zero
5:
    sll $v0, $a2, 1
    addu $t6, $t0, $v0
    lh $t7, 0x0($t6)
    andi $t9, $v1, 0x1
    sll $t6, $t9, 2
    sb $t7, 0x38($a0)
    addu $t7, $t0, $t6
    addu $t8, $t7, $v0
    lh $t9, 0x4($t8)
    slti $t6, $v1, 0x2
    xori $t7, $t6, 0x1
    sll $t8, $t7, 2
    sh $t9, 0x20($a1)
    addu $t9, $t1, $t8
    lh $t6, 0x2($t9)
    sh $zero, 0x28($a1)
    sh $t6, 0x18($a1)
    sb $zero, 0x30($a0)
    sb $zero, 0x34($a0)
    lbu $t7, 0x0($t5)
    addiu $v1, $v1, 0x1
    slt $at, $v1, $t7
    addiu $a0, $a0, 0x1
    bne $at, $zero, 3b
     addiu $a1, $a1, 0x2
6:
    lui $a1, %hi(BoardCursorUpdate)
    addiu $a1, $a1, %lo(BoardCursorUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
