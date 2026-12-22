# The levels of a board kind on the board menu: up to three lines that unfold
# under the chosen kind, with a glowing frame.

.set noreorder
.set noat
.set nomacro

# @routine 800275E0 BoardLevelsDraw
# WHAT IT DOES: Draws each player's levels, the one with the frame full, the
#   others half seen, and the frame.
# HOW: From the last line up, so that the first lies on top while they unfold.
# Entry: the levels. Exit: nothing.
.section .text.BoardLevelsDraw, "ax", @progbits
.globl BoardLevelsDraw
BoardLevelsDraw:
    addiu $sp, $sp, -0x90
    lui $v1, %hi(player_count)
    lbu $v1, %lo(player_count)($v1)
    sw $fp, 0x60($sp)
    sw $s3, 0x4C($sp)
    move $s3, $a0
    sw $ra, 0x64($sp)
    sw $s7, 0x5C($sp)
    sw $s6, 0x58($sp)
    sw $s5, 0x54($sp)
    sw $s4, 0x50($sp)
    sw $s2, 0x48($sp)
    sw $s1, 0x44($sp)
    sw $s0, 0x40($sp)
    blez $v1, 10f
     move $fp, $zero
    lui $s5, %hi(menu_question_step)
    lui $s7, %hi(loaded_blocks)
    addiu $s7, $s7, %lo(loaded_blocks)
    addiu $s5, $s5, %lo(menu_question_step)
    sw $zero, 0x74($sp)
    li $s6, 0x1
1:
    lh $v0, 0x0($s5)
    li $at, 0x9
    beq $v0, $zero, 9f
     lw $t5, 0x74($sp)
    beq $v0, $at, 8f
     addu $t6, $s3, $fp
    sw $t6, 0x68($sp)
    lbu $s2, 0x5C($t6)
    slti $s4, $fp, 0x2
    addiu $s2, $s2, -0x1
    bltz $s2, 5f
     xori $s4, $s4, 0x1
    sll $t8, $s4, 3
    sll $t9, $fp, 2
    subu $t9, $t9, $fp
    addu $t8, $t8, $s4
    sll $t8, $t8, 2
    sll $t9, $t9, 1
    addu $t0, $s3, $t9
    subu $t8, $t8, $s4
    sll $t1, $s2, 1
    addu $s1, $t0, $t1
    sll $s4, $t8, 2
2:
    lh $v0, 0x0($s5)
    addiu $t2, $s2, 0x2
    bne $s6, $v0, 3f
     nop
    b 4f
     li $s0, 0x100
3:
    bne $t2, $v0, 4f
     li $s0, 0x60
    b 4f
     li $s0, 0x100
4:
    lh $a0, 0x42($s7)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s1)
    lh $a1, 0x30($s1)
    lhu $a3, 0x68($s1)
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sw $zero, 0x20($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x18($sp)
    lh $t5, 0x48($s3)
    move $a2, $v0
    subu $t6, $t5, $s4
    sw $t6, 0x24($sp)
    lh $t7, 0x4C($s3)
    nop
    sw $t7, 0x28($sp)
    lh $t8, 0x4A($s3)
    nop
    sw $t8, 0x2C($sp)
    lh $t9, 0x4E($s3)
    jal SheetSpriteDrawLitInWindow
     sw $t9, 0x30($sp)
    addiu $s2, $s2, -0x1
    bgez $s2, 2b
     addiu $s1, $s1, -0x2
    lui $v1, %hi(player_count)
    lbu $v1, %lo(player_count)($v1)
    nop
5:
    lui $t0, %hi(board_menu_left)
    lbu $t0, %lo(board_menu_left)($t0)
    nop
    bne $t0, $zero, 9f
     lw $t5, 0x74($sp)
    lh $v0, 0x0($s5)
    nop
    slti $at, $v0, 0x2
    bne $at, $zero, 8f
     slti $at, $v0, 0x5
    beq $at, $zero, 8f
     sll $t1, $fp, 2
    lw $t2, 0x74($sp)
    subu $t1, $t1, $fp
    sll $t1, $t1, 1
    addu $s1, $s3, $t1
    bne $s6, $v1, 6f
     addu $s2, $s3, $t2
    b 7f
     li $s0, 0xF
6:
    li $s0, 0x1B
7:
    lh $a0, 0x42($s7)
    jal MemoryAddress
     nop
    lw $t3, 0x68($sp)
    lh $t5, 0x0($s5)
    lbu $t4, 0x50($t3)
    addiu $t6, $t5, -0x2
    multu $t4, $t6
    lh $t8, 0x30($s1)
    lh $a0, 0x18($s1)
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $zero, 0x18($sp)
    lhu $t3, 0x60($s2)
    sw $zero, 0x20($sp)
    move $a2, $v0
    andi $a3, $s0, 0xFFFF
    mflo $t7
    addu $a1, $t7, $t8
    sll $t9, $a1, 16
    sra $a1, $t9, 16
    jal SheetSpriteDrawLit
     sw $t3, 0x1C($sp)
    lui $v1, %hi(player_count)
    lbu $v1, %lo(player_count)($v1)
    nop
8:
    lw $t5, 0x74($sp)
9:
    addiu $fp, $fp, 0x1
    slt $at, $fp, $v1
    addiu $t4, $t5, 0x2
    sw $t4, 0x74($sp)
    bne $at, $zero, 1b
     addiu $s5, $s5, 0x2
10:
    lw $ra, 0x64($sp)
    lw $s0, 0x40($sp)
    lw $s1, 0x44($sp)
    lw $s2, 0x48($sp)
    lw $s3, 0x4C($sp)
    lw $s4, 0x50($sp)
    lw $s5, 0x54($sp)
    lw $s6, 0x58($sp)
    lw $s7, 0x5C($sp)
    lw $fp, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 8002784C BoardLevelsReturn
# WHAT IT DOES: Brings the single player's levels back in from the left.
# HOW: Until they stand at home; then it waits for the flow to go on and hands
#   back to BoardLevelsUpdate.
# Entry: the levels. Exit: nothing.
.section .text.BoardLevelsReturn, "ax", @progbits
.globl BoardLevelsReturn
BoardLevelsReturn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x18($a0)
    move $a2, $a0
    slti $at, $t6, -0x74
    beq $at, $zero, 3f
     move $a1, $a0
    lbu $t7, 0x5C($a0)
    move $v1, $zero
    blez $t7, 4f
     move $v0, $a0
    li $a0, -0x74
1:
    lh $t8, 0x18($v0)
    nop
    addiu $t9, $t8, 0x20
    sh $t9, 0x18($v0)
    lh $t0, 0x18($v0)
    nop
    slti $at, $t0, -0x74
    bne $at, $zero, 2f
     nop
    sh $a0, 0x18($v0)
2:
    lbu $t1, 0x5C($a1)
    addiu $v1, $v1, 0x1
    slt $at, $v1, $t1
    bne $at, $zero, 1b
     addiu $v0, $v0, 0x2
    b 4f
     nop
3:
    lui $t2, %hi(current_task)
    lw $t2, %lo(current_task)($t2)
    li $at, 0x4
    lw $t3, 0x20($t2)
    move $a0, $a2
    bne $t3, $at, 4f
     lui $a1, %hi(BoardLevelsUpdate)
    addiu $a1, $a1, %lo(BoardLevelsUpdate)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
4:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(BoardLevelsDraw)
    addiu $a1, $a1, %lo(BoardLevelsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80027914 BoardLevelsLeave
# WHAT IT DOES: Takes the single player's levels out to the left when the menu
#   goes over to another one.
# HOW: Out there it waits: the flow either calls them back or ends them.
# Entry: the levels. Exit: nothing.
.section .text.BoardLevelsLeave, "ax", @progbits
.globl BoardLevelsLeave
BoardLevelsLeave:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x18($a0)
    move $a2, $a0
    slti $at, $v0, -0xE7
    bne $at, $zero, 4f
     lui $t2, %hi(current_task)
    lbu $t6, 0x5C($a0)
    move $v1, $zero
    blez $t6, 2f
     lui $t1, %hi(current_task)
    move $v0, $a0
1:
    lh $t7, 0x18($v0)
    addiu $v1, $v1, 0x1
    addiu $t8, $t7, -0x20
    sh $t8, 0x18($v0)
    lbu $t9, 0x5C($a2)
    addiu $v0, $v0, 0x2
    slt $at, $v1, $t9
    bne $at, $zero, 1b
     nop
    lh $v0, 0x18($a2)
    nop
2:
    slti $at, $v0, -0xE7
    beq $at, $zero, 3f
     li $t0, -0xE8
    sh $t0, 0x18($a2)
3:
    lw $t1, %lo(current_task)($t1)
    nop
    lw $v0, 0x20($t1)
    b 6f
     li $at, 0x9
4:
    lw $t2, %lo(current_task)($t2)
    li $at, 0x3
    lw $v0, 0x20($t2)
    move $a0, $a2
    bne $v0, $at, 5f
     lui $a1, %hi(BoardLevelsReturn)
    addiu $a1, $a1, %lo(BoardLevelsReturn)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lui $t3, %hi(current_task)
    lw $t3, %lo(current_task)($t3)
    lw $a2, 0x18($sp)
    lw $v0, 0x20($t3)
    nop
5:
    li $at, 0x9
6:
    bne $v0, $at, 7f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 8f
     lw $ra, 0x14($sp)
7:
    lui $a1, %hi(BoardLevelsDraw)
    addiu $a1, $a1, %lo(BoardLevelsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
8:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80027A08 BoardLevelsEnd
# WHAT IT DOES: Takes all levels out to the left when the boards are chosen.
# HOW: Ends when player 0's first line is out, or at once when a single player
#   has none. That first way out leaves board_levels_object set and does not report.
# Entry: the levels. Exit: nothing; it frees itself and clears board_levels_object.
.section .text.BoardLevelsEnd, "ax", @progbits
.globl BoardLevelsEnd
BoardLevelsEnd:
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    blez $v0, 4f
     move $a1, $zero
1:
    lbu $t6, 0x5C($a0)
    move $v1, $zero
    blez $t6, 3f
     sll $t7, $a1, 2
    subu $t7, $t7, $a1
    sll $t7, $t7, 1
    addu $v0, $a2, $t7
2:
    lh $t8, 0x18($v0)
    addiu $v1, $v1, 0x1
    addiu $t9, $t8, -0x20
    sh $t9, 0x18($v0)
    lbu $t0, 0x5C($a0)
    addiu $v0, $v0, 0x2
    slt $at, $v1, $t0
    bne $at, $zero, 2b
     nop
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    nop
3:
    addiu $a1, $a1, 0x1
    slt $at, $a1, $v0
    bne $at, $zero, 1b
     addiu $a0, $a0, 0x1
4:
    li $at, 0x1
    bne $v0, $at, 5f
     nop
    lbu $t1, 0x5C($a2)
    nop
    bne $t1, $zero, 5f
     nop
    jal ObjectFree
     move $a0, $a2
    b 8f
     lw $ra, 0x14($sp)
5:
    lh $t2, 0x18($a2)
    lui $a0, %hi(front_draw_list)
    slti $at, $t2, -0xDF
    beq $at, $zero, 6f
     addiu $a0, $a0, %lo(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    jal BoardMenuPartEnded
     li $a0, 0x8
    lui $at, %hi(board_levels_object)
    b 7f
     sw $zero, %lo(board_levels_object)($at)
6:
    lui $a1, %hi(BoardLevelsDraw)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(BoardLevelsDraw)
7:
    lw $ra, 0x14($sp)
8:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80027AF8 BoardLevelsUpdate
# WHAT IT DOES: Runs each player's levels: finds which ones he has, unfolds
#   them, lets the frame glow, folds them up.
# HOW: A line is there when its board is owned; of the special boards the shop
#   shows those in stock, and of the others one level more than is owned. The
#   character with boards of his own has one line. Unfolding, line n starts to
#   move at the top and stops after 3n+3 frames of a third of the pitch; folding
#   takes 2n+3 frames of a half. Then the lines are put back at the top.
# Entry: the levels. Exit: nothing; menu_question_step goes to the frame's line when they are
#   open, to 0 when they are shut, and board_menu has their number.
.section .text.BoardLevelsUpdate, "ax", @progbits
.globl BoardLevelsUpdate
BoardLevelsUpdate:
    addiu $sp, $sp, -0x38
    lui $t6, %hi(riders+0x8)
    lbu $t6, %lo(riders+0x8)($t6)
    li $t1, 0x3
    sw $ra, 0x2C($sp)
    sw $s5, 0x28($sp)
    sw $s4, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    move $a2, $a0
    bne $t1, $t6, 2f
     sw $a0, 0x34($sp)
    lui $a1, %hi(BoardLevelsEnd)
    addiu $a1, $a1, %lo(BoardLevelsEnd)
    move $a0, $a2
    jal ObjectSetUpdate
     sw $a2, 0x38($sp)
    lui $t4, %hi(player_count)
    addiu $t4, $t4, %lo(player_count)
    lbu $t7, 0x0($t4)
    lw $a2, 0x38($sp)
    blez $t7, 40f
     move $t0, $zero
    move $v0, $a2
    li $v1, 0x100
1:
    sh $v1, 0x60($v0)
    lbu $t8, 0x0($t4)
    addiu $t0, $t0, 0x1
    slt $at, $t0, $t8
    bne $at, $zero, 1b
     addiu $v0, $v0, 0x2
    b 40f
     nop
2:
    lui $t9, %hi(current_task)
    lw $t9, %lo(current_task)($t9)
    li $t3, 0x1
    lw $t6, 0x20($t9)
    lui $t4, %hi(player_count)
    bne $t3, $t6, 3f
     addiu $t4, $t4, %lo(player_count)
    lui $a1, %hi(BoardLevelsLeave)
    addiu $a1, $a1, %lo(BoardLevelsLeave)
    move $a0, $a2
    jal ObjectSetUpdate
     sw $a2, 0x38($sp)
    lw $a2, 0x38($sp)
    li $v1, 0x100
    sh $v1, 0x60($a2)
    b 40f
     sb $zero, 0x54($a2)
3:
    lbu $t7, 0x0($t4)
    move $t0, $zero
    blez $t7, 40f
     lui $s0, %hi(riders)
    lui $s5, %hi(board_menu)
    lui $s1, %hi(menu_mode)
    lui $t5, %hi(save_records)
    addiu $t5, $t5, %lo(save_records)
    addiu $s1, $s1, %lo(menu_mode)
    addiu $s5, $s5, %lo(board_menu)
    addiu $s0, $s0, %lo(riders)
    move $a1, $a2
    li $s2, 0x78F8
    li $ra, -0x1
4:
    lbu $t8, 0x8($s0)
    li $at, 0x2
    beq $t8, $at, 39f
     sll $s4, $t0, 1
    lui $t9, %hi(menu_question_step)
    addiu $t9, $t9, %lo(menu_question_step)
    addu $s3, $s4, $t9
    lh $v0, 0x0($s3)
    nop
    beq $t3, $v0, 5f
     slti $at, $v0, 0x5
    bne $at, $zero, 36f
     slti $at, $v0, 0x9
    beq $at, $zero, 36f
     nop
5:
    bne $t3, $v0, 20f
     sll $t2, $ra, 16
    lbu $t6, 0x5C($a1)
    nop
    bne $t6, $zero, 20f
     nop
    lbu $t7, 0x5($s0)
    li $at, 0x5
    bne $t7, $at, 7f
     move $a3, $t3
    li $t8, 0x1
    sb $t8, 0x5C($a1)
    sll $t9, $t0, 2
    lbu $t6, 0x0($t4)
    subu $t9, $t9, $t0
    sll $t9, $t9, 1
    bne $t3, $t6, 6f
     addu $v0, $a2, $t9
    li $t7, 0x9
    b 20f
     sh $t7, 0x68($v0)
6:
    li $t8, 0x1C
    b 20f
     sh $t8, 0x68($v0)
7:
    move $v1, $zero
8:
    lbu $v0, 0x6($s0)
    nop
    slti $at, $v0, 0x9
    bne $at, $zero, 13f
     nop
    lbu $t9, 0x0($s1)
    sll $t6, $t0, 4
    bne $t1, $t9, 11f
     subu $t6, $t6, $t0
    multu $t0, $s2
    mflo $t6
    addu $t7, $t5, $t6
    lbu $t8, 0x78D7($t7)
    nop
    and $t9, $t8, $a3
    beq $t9, $zero, 10f
     sll $t8, $t0, 2
    lbu $t6, 0x5C($a1)
    subu $t8, $t8, $t0
    addiu $t7, $t6, 0x1
    sb $t7, 0x5C($a1)
    lbu $t9, 0x0($t4)
    sll $t8, $t8, 1
    bne $t3, $t9, 9f
     addu $a0, $a2, $t8
    andi $t7, $t7, 0xFF
    sll $t8, $t7, 1
    addu $t9, $a0, $t8
    addiu $t6, $v1, 0xC
    sll $t8, $a3, 1
    sh $t6, 0x66($t9)
    b 17f
     move $a3, $t8
9:
    lbu $t8, 0x5C($a1)
    addiu $t7, $v1, 0x1F
    sll $t6, $t8, 1
    addu $t9, $a0, $t6
    sh $t7, 0x66($t9)
10:
    sll $t8, $a3, 1
    b 17f
     move $a3, $t8
11:
    sll $t6, $t6, 3
    addu $t6, $t6, $t0
    sll $t6, $t6, 5
    subu $t6, $t6, $t0
    sll $t6, $t6, 3
    addu $t7, $t5, $t6
    addu $t9, $t7, $v1
    lb $t8, 0x48($t9)
    sll $t9, $t0, 2
    beq $ra, $t8, 17f
     nop
    lbu $t6, 0x5C($a1)
    subu $t9, $t9, $t0
    addiu $t7, $t6, 0x1
    sb $t7, 0x5C($a1)
    lbu $t8, 0x0($t4)
    sll $t9, $t9, 1
    bne $t3, $t8, 12f
     addu $a0, $a2, $t9
    andi $t7, $t7, 0xFF
    sll $t9, $t7, 1
    addu $t8, $a0, $t9
    addiu $t6, $v1, 0xC
    b 17f
     sh $t6, 0x66($t8)
12:
    lbu $t9, 0x5C($a1)
    addiu $t7, $v1, 0x1F
    sll $t6, $t9, 1
    addu $t8, $a0, $t6
    b 17f
     sh $t7, 0x66($t8)
13:
    div $zero, $v0, $t1
    sll $t9, $t0, 4
    subu $t9, $t9, $t0
    sll $t9, $t9, 3
    addu $t9, $t9, $t0
    sll $t9, $t9, 5
    subu $t9, $t9, $t0
    sll $t9, $t9, 3
    addu $t6, $t5, $t9
    bne $t1, $zero, 14f
     nop
    break 7
14:
    li $at, -0x1
    bne $t1, $at, 15f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 15f
     nop
    break 6
15:
    mfhi $t7
    addu $t8, $t6, $t7
    nop
    multu $v1, $t1
    mflo $t9
    addu $t6, $t8, $t9
    lb $t7, 0x3F($t6)
    sll $t6, $t0, 2
    beq $ra, $t7, 17f
     subu $t6, $t6, $t0
    lbu $t8, 0x5C($a1)
    sll $t6, $t6, 1
    addiu $t9, $t8, 0x1
    sb $t9, 0x5C($a1)
    lbu $t9, 0x0($t4)
    sll $t8, $v1, 1
    addu $t7, $a2, $t6
    bne $t3, $t9, 16f
     addu $v0, $t7, $t8
    addiu $t6, $v1, 0x9
    b 17f
     sh $t6, 0x68($v0)
16:
    addiu $t7, $v1, 0x1C
    sh $t7, 0x68($v0)
17:
    addiu $v1, $v1, 0x1
    bne $v1, $t1, 8b
     nop
    lbu $v0, 0x0($s1)
    lui $t8, %hi(shop_menu_choice)
    bne $t1, $v0, 20f
     nop
    lbu $t8, %lo(shop_menu_choice)($t8)
    nop
    bne $t8, $zero, 20f
     nop
    lbu $t9, 0x6($s0)
    lbu $v0, 0x5C($a1)
    slti $at, $t9, 0x9
    beq $at, $zero, 18f
     addiu $t6, $v0, 0x1
    sb $t6, 0x5C($a1)
    andi $v0, $t6, 0xFF
18:
    slti $at, $v0, 0x4
    bne $at, $zero, 19f
     li $t7, 0x3
    sb $t7, 0x5C($a1)
19:
    lbu $t8, 0x6($s0)
    sll $t6, $t0, 2
    slti $at, $t8, 0x9
    beq $at, $zero, 20f
     subu $t6, $t6, $t0
    lbu $v0, 0x5C($a1)
    sll $t6, $t6, 1
    addu $t7, $a2, $t6
    sll $t8, $v0, 1
    addu $t6, $t7, $t8
    addiu $t9, $v0, 0x8
    sh $t9, 0x66($t6)
20:
    lh $t7, 0x0($s3)
    lbu $v0, 0x5C($a1)
    bne $t3, $t7, 21f
     move $v1, $zero
    sll $t2, $t3, 16
    sra $t8, $t2, 16
    b 22f
     move $t2, $t8
21:
    sra $t9, $t2, 16
    move $t2, $t9
22:
    blez $v0, 29f
     nop
    lw $t6, 0x34($sp)
    nop
    addu $a3, $t6, $t0
23:
    lbu $v0, 0x58($a1)
    bne $t2, $t3, 26f
     nop
    multu $v1, $t1
    sll $t9, $t0, 2
    subu $t9, $t9, $t0
    sll $t9, $t9, 1
    addu $t6, $a2, $t9
    mflo $t7
    addiu $t8, $t7, 0x3
    slt $at, $v0, $t8
    beq $at, $zero, 28f
     nop
    lbu $t9, 0x50($a1)
    sll $t7, $v1, 1
    div $zero, $t9, $t1
    addu $v0, $t6, $t7
    lh $t8, 0x30($v0)
    bne $t1, $zero, 24f
     nop
    break 7
24:
    li $at, -0x1
    bne $t1, $at, 25f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 25f
     nop
    break 6
25:
    mflo $t6
    addu $t7, $t8, $t6
    b 28f
     sh $t7, 0x30($v0)
26:
    sll $a0, $v1, 1
    addiu $t9, $a0, 0x2
    slt $at, $t9, $v0
    bne $at, $zero, 28f
     sll $t8, $t0, 2
    subu $t8, $t8, $t0
    sll $t8, $t8, 1
    addu $t6, $a2, $t8
    lbu $t9, 0x50($a1)
    addu $v0, $t6, $a0
    lh $t7, 0x30($v0)
    bgez $t9, 27f
     sra $t8, $t9, 1
    addiu $at, $t9, 0x1
    sra $t8, $at, 1
27:
    subu $t6, $t7, $t8
    sh $t6, 0x30($v0)
28:
    lbu $t9, 0x5C($a3)
    addiu $v1, $v1, 0x1
    slt $at, $v1, $t9
    bne $at, $zero, 23b
     nop
29:
    lbu $v0, 0x58($a1)
    bne $t2, $t3, 30f
     addiu $t8, $v0, -0x1
    addiu $t7, $v0, 0x1
    b 31f
     sb $t7, 0x58($a1)
30:
    sb $t8, 0x58($a1)
31:
    bne $t2, $t3, 32f
     nop
    lbu $t9, 0x5C($a1)
    lbu $t6, 0x58($a1)
    multu $t9, $t1
    lui $t8, %hi(board_first_level)
    addu $t8, $t8, $t0
    mflo $t7
    bne $t6, $t7, 36f
     nop
    lbu $t8, %lo(board_first_level)($t8)
    nop
    addiu $t9, $t8, 0x2
    b 36f
     sh $t9, 0x0($s3)
32:
    lbu $t6, 0x58($a1)
    move $v1, $zero
    bne $t6, $zero, 36f
     sll $t7, $t0, 2
    sh $zero, 0x0($s3)
    sb $zero, 0x5C($a1)
    lbu $v0, 0x0($t4)
    subu $t7, $t7, $t0
    sll $t7, $t7, 1
    slti $at, $v0, 0x3
    beq $at, $zero, 33f
     addu $a0, $a2, $t7
    b 34f
     addiu $t2, $v0, -0x1
33:
    li $t2, 0x2
34:
    sll $t8, $t2, 2
    andi $t6, $t0, 0x1
    sll $t7, $t6, 2
    subu $t8, $t8, $t2
    sll $t8, $t8, 2
    lui $t6, %hi(board_list_layouts)
    addiu $t6, $t6, %lo(board_list_layouts)
    addu $t9, $t8, $t7
    addu $a3, $t9, $t6
    move $v0, $a0
35:
    lh $t8, 0x4($a3)
    addiu $v1, $v1, 0x1
    addiu $v0, $v0, 0x2
    bne $v1, $t1, 35b
     sh $t8, 0x2E($v0)
36:
    lh $v0, 0x0($s3)
    nop
    slti $at, $v0, 0x2
    bne $at, $zero, 39f
     slti $at, $v0, 0x5
    beq $at, $zero, 39f
     nop
    lbu $t7, 0x54($a1)
    addu $v0, $a2, $s4
    slti $at, $t7, 0x10
    beq $at, $zero, 37f
     nop
    lhu $t9, 0x60($v0)
    nop
    addiu $t6, $t9, -0x9
    b 38f
     sh $t6, 0x60($v0)
37:
    lhu $t8, 0x60($v0)
    nop
    addiu $t7, $t8, 0x9
    sh $t7, 0x60($v0)
38:
    lbu $t9, 0x54($a1)
    nop
    addiu $t6, $t9, 0x1
    andi $t8, $t6, 0x1F
    sb $t8, 0x54($a1)
39:
    lbu $t9, 0x0($t4)
    lbu $t7, 0x5C($a1)
    addiu $t0, $t0, 0x1
    slt $at, $t0, $t9
    addiu $s0, $s0, 0x60C
    addiu $s5, $s5, 0x1
    addiu $a1, $a1, 0x1
    bne $at, $zero, 4b
     sb $t7, 0x23($s5)
40:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(BoardLevelsDraw)
    addiu $a1, $a1, %lo(BoardLevelsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x2C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80028194 BoardLevelsInit
# WHAT IT DOES: Starts the levels, folded up at the top of each player's list.
# HOW: The places come from the list's two tables, a little further right.
#   With three or four players the pitch is always 0xC.
# Entry: the object. Exit: nothing.
.section .text.BoardLevelsInit, "ax", @progbits
.globl BoardLevelsInit
BoardLevelsInit:
    addiu $sp, $sp, -0x38
    lui $t4, %hi(player_count)
    addiu $t4, $t4, %lo(player_count)
    lbu $v0, 0x0($t4)
    sw $s0, 0x18($sp)
    slti $at, $v0, 0x3
    move $s0, $a0
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    beq $at, $zero, 1f
     sw $s1, 0x1C($sp)
    b 2f
     addiu $t5, $v0, -0x1
1:
    li $t5, 0x2
2:
    blez $v0, 9f
     move $t0, $zero
    sll $t8, $t5, 2
    subu $t8, $t8, $t5
    lui $t7, %hi(board_list_places)
    lui $t9, %hi(board_list_layouts)
    addiu $t9, $t9, %lo(board_list_layouts)
    addiu $t7, $t7, %lo(board_list_places)
    sll $t8, $t8, 2
    sll $t6, $t5, 3
    lui $s5, %hi(board_list_layouts)
    addiu $s5, $s5, %lo(board_list_layouts)
    addu $ra, $t6, $t7
    addu $s1, $t8, $t9
    move $t1, $s0
    move $t2, $s0
    move $t3, $s0
    li $s6, 0xC
    li $s4, 0x1
    li $s3, 0x100
    li $s2, 0xC
    li $a3, 0x3
3:
    slti $at, $v0, 0x3
    bne $at, $zero, 4f
     move $v1, $zero
    b 5f
     sb $s2, 0x50($t1)
4:
    multu $t5, $s6
    mflo $t6
    addu $t7, $s5, $t6
    lh $t8, 0x0($t7)
    nop
    sb $t8, 0x50($t1)
5:
    sb $zero, 0x5C($t1)
    sh $s3, 0x60($t3)
    lbu $t9, 0x0($t4)
    slti $t6, $t0, 0x2
    bne $s4, $t9, 6f
     xori $t7, $t6, 0x1
    b 7f
     li $a0, 0x8
6:
    li $a0, 0x4
7:
    sll $t8, $t7, 2
    andi $t6, $t0, 0x1
    sll $t7, $t6, 2
    addu $a2, $s1, $t7
    addu $a1, $ra, $t8
    move $v0, $t2
8:
    lh $t8, 0x2($a1)
    addiu $v1, $v1, 0x1
    addu $t9, $t8, $a0
    sh $t9, 0x18($v0)
    lh $t6, 0x4($a2)
    addiu $v0, $v0, 0x2
    bne $v1, $a3, 8b
     sh $t6, 0x2E($v0)
    lbu $v0, 0x0($t4)
    addiu $t0, $t0, 0x1
    slt $at, $t0, $v0
    addiu $t1, $t1, 0x1
    addiu $t2, $t2, 0x6
    bne $at, $zero, 3b
     addiu $t3, $t3, 0x2
9:
    li $v1, 0x78
    li $a0, 0xA0
    sh $a0, 0x4A($s0)
    sh $v1, 0x4C($s0)
    sh $v1, 0x4E($s0)
    lbu $v0, 0x0($t4)
    li $s4, 0x1
    bne $s4, $v0, 10f
     lui $a1, %hi(BoardLevelsUpdate)
    b 12f
     sh $a0, 0x48($s0)
10:
    li $at, 0x2
    bne $v0, $at, 11f
     li $t8, 0x88
    li $t7, 0x7E
    b 12f
     sh $t7, 0x48($s0)
11:
    sh $t8, 0x48($s0)
12:
    move $a0, $s0
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(BoardLevelsUpdate)
    lw $ra, 0x34($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38
