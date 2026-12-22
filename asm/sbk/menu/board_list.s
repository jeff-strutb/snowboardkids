# The board menu's list: a column of board kinds for each player, which folds
# up into the chosen one while its levels are shown.

.set noreorder
.set noat
.set nomacro

# @routine 80024A90 BoardListDraw
# WHAT IT DOES: Draws each player's list, cut to his half of the screen; the
#   chosen entry flashes white for a moment.
# HOW: The last entry is the way back and is drawn with a single player only.
#   board_flash_frames counts the flash from 1 to 7.
# Entry: the list. Exit: nothing.
.section .text.BoardListDraw, "ax", @progbits
.globl BoardListDraw
BoardListDraw:
    addiu $sp, $sp, -0x90
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    sw $s5, 0x4C($sp)
    sw $s0, 0x38($sp)
    move $s0, $a0
    sw $ra, 0x5C($sp)
    sw $fp, 0x58($sp)
    sw $s7, 0x54($sp)
    sw $s6, 0x50($sp)
    sw $s4, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s2, 0x40($sp)
    sw $s1, 0x3C($sp)
    sw $a0, 0x8C($sp)
    blez $v0, 17f
     move $s5, $zero
    sw $a0, 0x60($sp)
    li $fp, 0x3
    li $s7, 0x1
1:
    lw $t6, 0x60($sp)
    lw $t8, 0x8C($sp)
    lbu $t7, 0x98($t6)
    move $s1, $zero
    blez $t7, 16f
     addu $t9, $t8, $s5
    sw $t9, 0x74($sp)
    lw $t0, 0x60($sp)
2:
    sll $t3, $s5, 2
    lbu $t1, 0x98($t0)
    subu $t3, $t3, $s5
    addiu $t2, $t1, -0x1
    slt $at, $s1, $t2
    beq $at, $zero, 11f
     sll $t3, $t3, 5
    slti $s6, $s5, 0x2
    xori $s6, $s6, 0x1
    sll $t6, $s6, 3
    addu $t6, $t6, $s6
    addu $t3, $t3, $s5
    sll $t7, $s5, 2
    addu $t7, $t7, $s5
    sll $t3, $t3, 2
    sll $t6, $t6, 2
    subu $t6, $t6, $s6
    subu $t3, $t3, $s5
    sll $t7, $t7, 1
    lui $t4, %hi(riders)
    lui $t5, %hi(board_flash_frames)
    addiu $t5, $t5, %lo(board_flash_frames)
    addiu $t4, $t4, %lo(riders)
    addu $t8, $s0, $t7
    sll $t3, $t3, 2
    sll $t6, $t6, 2
    sll $t9, $s1, 1
    addu $s4, $t8, $t9
    move $s6, $t6
    addu $a0, $t3, $t4
    addu $v1, $s5, $t5
    bne $s7, $v0, 4f
     move $s3, $zero
    lbu $t0, 0x5($a0)
    li $at, 0x5
    beq $t0, $at, 3f
     addiu $s2, $s1, 0x6
    addiu $s2, $s1, 0x1
    andi $t1, $s2, 0xFFFF
    b 6f
     move $s2, $t1
3:
    andi $t2, $s2, 0xFFFF
    b 6f
     move $s2, $t2
4:
    lbu $t3, 0x5($a0)
    li $at, 0x5
    beq $t3, $at, 5f
     addiu $s2, $s1, 0x18
    addiu $s2, $s1, 0x14
    andi $t4, $s2, 0xFFFF
    b 6f
     move $s2, $t4
5:
    andi $t5, $s2, 0xFFFF
    move $s2, $t5
6:
    lbu $v0, 0x0($v1)
    nop
    blez $v0, 10f
     slti $at, $v0, 0x8
    beq $at, $zero, 10f
     nop
    lbu $v1, 0x6($a0)
    nop
    slti $at, $v1, 0x9
    bne $at, $zero, 7f
     nop
    bne $s1, $fp, 10f
     andi $t6, $v0, 0x1
    beq $t6, $zero, 10f
     nop
    b 10f
     li $s3, 0xFF
7:
    div $zero, $v1, $fp
    andi $t8, $v0, 0x1
    bne $fp, $zero, 8f
     nop
    break 7
8:
    li $at, -0x1
    bne $fp, $at, 9f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 9f
     nop
    break 6
9:
    mfhi $t7
    bne $s1, $t7, 10f
     nop
    beq $t8, $zero, 10f
     nop
    li $s3, 0xFF
10:
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s4)
    lh $a1, 0x40($s4)
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    lh $t1, 0xA0($s0)
    move $a2, $v0
    subu $t2, $t1, $s6
    sw $t2, 0x20($sp)
    lh $t3, 0xA4($s0)
    andi $a3, $s2, 0xFFFF
    sw $t3, 0x24($sp)
    lh $t4, 0xA2($s0)
    nop
    sw $t4, 0x28($sp)
    lh $t5, 0xA6($s0)
    jal SheetSpriteDrawInWindow
     sw $t5, 0x2C($sp)
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    b 15f
     lw $t7, 0x74($sp)
11:
    bne $s7, $v0, 14f
     move $s3, $zero
    lui $v0, %hi(board_flash_frames)
    slti $s2, $s5, 0x2
    sll $t7, $s5, 2
    addu $t7, $t7, $s5
    xori $s2, $s2, 0x1
    addu $v0, $v0, $s5
    lbu $v0, %lo(board_flash_frames)($v0)
    sll $t6, $s2, 4
    sll $t7, $t7, 1
    addu $t8, $s0, $t7
    addu $t6, $t6, $s2
    sll $t9, $s1, 1
    addu $s4, $t8, $t9
    blez $v0, 12f
     sll $s2, $t6, 3
    slti $at, $v0, 0x8
    beq $at, $zero, 12f
     lui $t0, %hi(board_menu+0x2E)
    lbu $t0, %lo(board_menu+0x2E)($t0)
    andi $t1, $v0, 0x1
    bne $s7, $t0, 12f
     nop
    beq $t1, $zero, 12f
     nop
    li $s3, 0xFF
12:
    lui $t2, %hi(menu_mode)
    lbu $t2, %lo(menu_mode)($t2)
    lui $a0, %hi(menu_sprites_block)
    bne $fp, $t2, 13f
     nop
    lui $a0, %hi(ending_front_block)
    lh $a0, %lo(ending_front_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s4)
    lh $a1, 0x40($s4)
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    lh $t5, 0xA0($s0)
    move $a2, $v0
    subu $t6, $t5, $s2
    sw $t6, 0x20($sp)
    lh $t7, 0xA4($s0)
    li $a3, 0x5
    sw $t7, 0x24($sp)
    lh $t8, 0xA2($s0)
    nop
    sw $t8, 0x28($sp)
    lh $t9, 0xA6($s0)
    jal SheetSpriteDrawInWindow
     sw $t9, 0x2C($sp)
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    b 15f
     lw $t7, 0x74($sp)
13:
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s4)
    lh $a1, 0x40($s4)
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    lh $t2, 0xA0($s0)
    move $a2, $v0
    subu $t3, $t2, $s2
    sw $t3, 0x20($sp)
    lh $t4, 0xA4($s0)
    li $a3, 0x5
    sw $t4, 0x24($sp)
    lh $t5, 0xA2($s0)
    nop
    sw $t5, 0x28($sp)
    lh $t6, 0xA6($s0)
    jal SheetSpriteDrawInWindow
     sw $t6, 0x2C($sp)
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    nop
14:
    lw $t7, 0x74($sp)
15:
    addiu $s1, $s1, 0x1
    lbu $t8, 0x98($t7)
    nop
    slt $at, $s1, $t8
    bne $at, $zero, 2b
     lw $t0, 0x60($sp)
16:
    lw $t9, 0x60($sp)
    addiu $s5, $s5, 0x1
    slt $at, $s5, $v0
    addiu $t0, $t9, 0x1
    bne $at, $zero, 1b
     sw $t0, 0x60($sp)
17:
    lw $ra, 0x5C($sp)
    lw $s0, 0x38($sp)
    lw $s1, 0x3C($sp)
    lw $s2, 0x40($sp)
    lw $s3, 0x44($sp)
    lw $s4, 0x48($sp)
    lw $s5, 0x4C($sp)
    lw $s6, 0x50($sp)
    lw $s7, 0x54($sp)
    lw $fp, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 80024E98 BoardListUpdate
# WHAT IT DOES: Runs each player's list: the entries come in one after another,
#   the others leave when a kind is chosen, that kind goes to the top, and back.
# HOW: Every second frame one more entry sets off, up to four, or five for a
#   player with a fourth board. When all stand the other parts of the menu are
#   made. menu_question_step is set to 1 when the chosen kind is at the top: the levels open.
#   Player 0's state decides for all when the list ends.
# Entry: the list. Exit: nothing; it frees itself.
# @table 800E0E0C BoardListUpdate_table
.section .text.BoardListUpdate, "ax", @progbits
.globl BoardListUpdate
BoardListUpdate:
    addiu $sp, $sp, -0x50
    lui $t6, %hi(player_count)
    lbu $t6, %lo(player_count)($t6)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    move $s0, $a0
    sw $ra, 0x2C($sp)
    sw $s5, 0x28($sp)
    sw $s4, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $a0, 0x4C($sp)
    blez $t6, 47f
     move $s1, $zero
    lui $s4, %hi(menu_places)
    addiu $s4, $s4, %lo(menu_places)
    move $s2, $a0
    li $s5, -0x1
    li $s3, 0x1
1:
    lui $t7, %hi(current_task)
    lw $t7, %lo(current_task)($t7)
    li $t8, 0x9
    lw $v0, 0x20($t7)
    li $at, 0x3
    bne $s3, $v0, 2f
     lui $t6, %hi(scene_signal)
    sb $t8, 0x90($s2)
    lui $t9, %hi(current_task)
    lw $t9, %lo(current_task)($t9)
    nop
    lw $v0, 0x20($t9)
    nop
2:
    bne $v0, $at, 3f
     li $t5, 0xD
    lbu $t2, 0x90($s2)
    li $t3, 0xB
    slti $at, $t2, 0xB
    beq $at, $zero, 3f
     lui $t4, %hi(current_task)
    sb $t3, 0x90($s2)
    lw $t4, %lo(current_task)($t4)
    nop
    lw $v0, 0x20($t4)
    nop
3:
    li $at, 0x9
    bne $v0, $at, 4f
     nop
    sb $t5, 0x90($s2)
4:
    lw $t6, %lo(scene_signal)($t6)
    lbu $v0, 0x90($s2)
    beq $t6, $zero, 5f
     slti $at, $v0, 0x4
    beq $at, $zero, 5f
     li $t7, 0x4
    sb $t7, 0x90($s2)
    andi $v0, $t7, 0xFF
5:
    sltiu $at, $v0, 0xE
    beq $at, $zero, 46f
     sll $t8, $v0, 2
    lui $at, %hi(BoardListUpdate_table)
    addu $at, $at, $t8
    lw $t8, %lo(BoardListUpdate_table)($at)
    nop
    jr $t8
     nop
6:
    sll $t9, $s1, 2
    subu $t9, $t9, $s1
    sll $t9, $t9, 5
    addu $t9, $t9, $s1
    sll $t9, $t9, 2
    lbu $t3, 0x98($s2)
    subu $t9, $t9, $s1
    lui $t2, %hi(riders)
    addiu $t2, $t2, %lo(riders)
    sll $t9, $t9, 2
    move $v1, $zero
    addu $t1, $t9, $t2
    blez $t3, 9f
     move $a2, $zero
    sll $t6, $s1, 2
    lw $t4, 0x4C($sp)
    addu $t6, $t6, $s1
    sll $t6, $t6, 1
    sll $t5, $s1, 1
    addu $t0, $s0, $t5
    addu $v0, $s0, $t6
    addu $a3, $t4, $s1
7:
    lh $a1, 0x18($v0)
    lh $t7, 0x80($t0)
    addiu $t8, $a1, 0x10
    slt $at, $a1, $t7
    beq $at, $zero, 8f
     nop
    sh $t8, 0x18($v0)
    lh $t9, 0x18($v0)
    lh $a0, 0x80($t0)
    addiu $v1, $v1, 0x1
    slt $at, $t9, $a0
    bne $at, $zero, 8f
     nop
    sh $a0, 0x18($v0)
8:
    lbu $t2, 0x98($a3)
    addiu $a2, $a2, 0x1
    slt $at, $a2, $t2
    bne $at, $zero, 7b
     addiu $v0, $v0, 0x2
9:
    lbu $t3, 0x94($s2)
    li $at, 0x5
    addiu $t4, $t3, 0x1
    sb $t4, 0x94($s2)
    lbu $t5, 0x5($t1)
    lui $v0, %hi(has_special_board)
    beq $t5, $at, 10f
     addu $v0, $v0, $s1
    lbu $v0, %lo(has_special_board)($v0)
    lui $t6, %hi(shop_menu_choice)
    beq $v0, $zero, 11f
     li $t7, 0x4
    lbu $t6, %lo(shop_menu_choice)($t6)
    nop
    bne $s3, $t6, 12f
10:
     li $t7, 0x4
11:
    b 13f
     sb $t7, 0x3F($sp)
12:
    beq $v0, $zero, 13f
     li $t8, 0x5
    sb $t8, 0x3F($sp)
13:
    lbu $t9, 0x94($s2)
    lbu $t3, 0x3F($sp)
    andi $t2, $t9, 0x1
    bne $t2, $zero, 14f
     li $t5, 0x1
    lbu $v0, 0x98($s2)
    nop
    slt $at, $v0, $t3
    beq $at, $zero, 14f
     addiu $t4, $v0, 0x1
    sb $t4, 0x98($s2)
14:
    bne $v1, $zero, 46f
     lui $t6, %hi(player_count)
    sb $t5, 0x90($s2)
    lbu $t6, %lo(player_count)($t6)
    lui $a0, %hi(BoardModelsInit)
    bne $s3, $t6, 15f
     addiu $a0, $a0, %lo(BoardModelsInit)
    lui $t7, %hi(BoardNextModelsInit)
    lui $t8, %hi(BoardBannerInit)
    addiu $t8, $t8, %lo(BoardBannerInit)
    addiu $t7, $t7, %lo(BoardNextModelsInit)
    sw $t7, 0x38($sp)
    sw $t8, 0x34($sp)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $at, %hi(menu_object_b)
    lw $a0, 0x38($sp)
    sw $v0, %lo(menu_object_b)($at)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x62
    lui $at, %hi(menu_object_c)
    lw $a0, 0x34($sp)
    sw $v0, %lo(menu_object_c)($at)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x60
    b 46f
     nop
15:
    bne $s1, $zero, 46f
     lui $a0, %hi(BoardStatsInit)
    lui $t9, %hi(BoardCursorInit)
    addiu $t9, $t9, %lo(BoardCursorInit)
    sw $t9, 0x38($sp)
    addiu $a0, $a0, %lo(BoardStatsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x62
    lw $a0, 0x38($sp)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $at, %hi(menu_object_a)
    b 46f
     sw $v0, %lo(menu_object_a)($at)
16:
    sll $t2, $s1, 2
    subu $t2, $t2, $s1
    sll $t2, $t2, 5
    addu $t2, $t2, $s1
    sll $t2, $t2, 2
    subu $t2, $t2, $s1
    sll $t2, $t2, 2
    lui $t3, %hi(riders+0x8)
    addu $t3, $t3, $t2
    lbu $t3, %lo(riders+0x8)($t3)
    li $t4, 0x2
    bne $s3, $t3, 46f
     nop
    b 46f
     sb $t4, 0x90($s2)
17:
    lui $t5, %hi(board_flash_frames)
    addu $t5, $t5, $s1
    lbu $t5, %lo(board_flash_frames)($t5)
    move $v1, $zero
    slti $at, $t5, 0x9
    bne $at, $zero, 46f
     addu $a1, $s4, $s1
    sll $t7, $s1, 2
    lbu $t8, 0x98($s2)
    addu $t7, $t7, $s1
    sll $t7, $t7, 1
    sll $t6, $s1, 1
    addu $t0, $s0, $t6
    blez $t8, 20f
     addu $a0, $s0, $t7
    lw $t9, 0x4C($sp)
    nop
    addu $a3, $t9, $s1
18:
    lb $t2, 0x0($a1)
    sll $t3, $s1, 2
    beq $v1, $t2, 19f
     addu $t3, $t3, $s1
    sll $t3, $t3, 1
    addu $t4, $s0, $t3
    sll $t5, $v1, 1
    addu $v0, $t4, $t5
    lh $t6, 0x18($v0)
    nop
    addiu $t7, $t6, -0x20
    sh $t7, 0x18($v0)
19:
    lbu $t8, 0x98($a3)
    addiu $v1, $v1, 0x1
    slt $at, $v1, $t8
    bne $at, $zero, 18b
     nop
20:
    lb $t9, 0x0($a1)
    nop
    beq $t9, $zero, 21f
     nop
    lh $t2, 0x78($t0)
    lh $t3, 0x18($a0)
    li $t4, 0x3
    slt $at, $t2, $t3
    bne $at, $zero, 22f
     nop
    b 22f
     sb $t4, 0x90($s2)
21:
    lh $t5, 0x78($t0)
    lh $t6, 0x1A($a0)
    li $t7, 0x3
    slt $at, $t5, $t6
    bne $at, $zero, 22f
     nop
    sb $t7, 0x90($s2)
22:
    lbu $t8, 0x90($s2)
    li $at, 0x3
    bne $t8, $at, 46f
     sll $t9, $s1, 2
    lb $t3, 0x0($a1)
    addu $t9, $t9, $s1
    sll $t9, $t9, 1
    addu $t2, $s0, $t9
    sll $t4, $t3, 1
    addu $t5, $t2, $t4
    lh $t6, 0x40($t5)
    lh $t7, 0x88($t0)
    nop
    slt $at, $t6, $t7
    beq $at, $zero, 23f
     nop
    b 46f
     sh $s3, 0x70($t0)
23:
    b 46f
     sh $s5, 0x70($t0)
24:
    sll $a0, $s1, 1
    addu $t0, $s0, $a0
    lh $t4, 0x70($t0)
    lbu $t2, 0x9C($s2)
    sll $t8, $s1, 2
    multu $t2, $t4
    addu $a1, $s4, $s1
    lb $t9, 0x0($a1)
    addu $t8, $t8, $s1
    sll $t8, $t8, 1
    addu $a2, $s0, $t8
    sll $t3, $t9, 1
    addu $v0, $a2, $t3
    lh $t6, 0x40($v0)
    mflo $t5
    addu $t7, $t6, $t5
    sh $t7, 0x40($v0)
    lh $a3, 0x70($t0)
    nop
    bne $s3, $a3, 25f
     nop
    lb $t8, 0x0($a1)
    lh $v1, 0x88($t0)
    sll $t9, $t8, 1
    addu $v0, $a2, $t9
    lh $t3, 0x40($v0)
    nop
    slt $at, $t3, $v1
    beq $at, $zero, 26f
     nop
25:
    bne $s5, $a3, 46f
     nop
    lb $t2, 0x0($a1)
    lh $v1, 0x88($t0)
    sll $t4, $t2, 1
    addu $v0, $a2, $t4
    lh $t6, 0x40($v0)
    nop
    slt $at, $v1, $t6
    bne $at, $zero, 46f
     nop
26:
    sh $v1, 0x40($v0)
    li $t5, 0x4
    lui $at, %hi(menu_question_step)
    sb $t5, 0x90($s2)
    addu $at, $at, $a0
    b 46f
     sh $s3, %lo(menu_question_step)($at)
27:
    sll $t7, $s1, 2
    subu $t7, $t7, $s1
    sll $t7, $t7, 5
    addu $t7, $t7, $s1
    sll $t7, $t7, 2
    lui $t9, %hi(scene_signal)
    lw $t9, %lo(scene_signal)($t9)
    subu $t7, $t7, $s1
    lui $t8, %hi(riders)
    addiu $t8, $t8, %lo(riders)
    sll $t7, $t7, 2
    bne $t9, $zero, 28f
     addu $t1, $t7, $t8
    sll $t3, $s1, 1
    lui $t2, %hi(menu_question_step)
    addu $t2, $t2, $t3
    lh $t2, %lo(menu_question_step)($t2)
    li $t4, 0x5
    bne $t2, $zero, 28f
     nop
    sb $t4, 0x90($s2)
28:
    lbu $t6, 0x8($t1)
    li $at, 0x3
    bne $t6, $at, 46f
     li $t5, 0x7
    b 46f
     sb $t5, 0x90($s2)
29:
    sll $t3, $s1, 1
    addu $t0, $s0, $t3
    lh $t4, 0x70($t0)
    lbu $t2, 0x9C($s2)
    sll $t7, $s1, 2
    multu $t2, $t4
    addu $a1, $s4, $s1
    lb $t8, 0x0($a1)
    addu $t7, $t7, $s1
    sll $t7, $t7, 1
    addu $a2, $s0, $t7
    sll $t9, $t8, 1
    addu $v0, $a2, $t9
    lh $t7, 0x40($v0)
    mflo $t6
    nop
    nop
    multu $t6, $s5
    mflo $t5
    addu $t8, $t7, $t5
    sh $t8, 0x40($v0)
    lh $a3, 0x70($t0)
    nop
    bne $s3, $a3, 30f
     nop
    lb $v1, 0x0($a1)
    lbu $t9, 0x9C($s2)
    sll $t4, $v1, 1
    multu $v1, $t9
    lh $t2, 0x68($t0)
    addu $v0, $a2, $t4
    lh $t6, 0x40($v0)
    mflo $t3
    addu $a0, $t3, $t2
    slt $at, $a0, $t6
    beq $at, $zero, 31f
     nop
30:
    bne $s5, $a3, 46f
     nop
    lb $v1, 0x0($a1)
    lbu $t5, 0x9C($s2)
    sll $t7, $v1, 1
    multu $v1, $t5
    lh $t9, 0x68($t0)
    addu $v0, $a2, $t7
    lh $t3, 0x40($v0)
    mflo $t8
    addu $a0, $t8, $t9
    slt $at, $t3, $a0
    bne $at, $zero, 46f
     nop
31:
    sh $a0, 0x40($v0)
    li $t2, 0x6
    b 46f
     sb $t2, 0x90($s2)
32:
    sll $t6, $s1, 2
    lbu $t7, 0x98($s2)
    addu $t6, $t6, $s1
    sll $t6, $t6, 1
    sll $t4, $s1, 1
    addu $t0, $s0, $t4
    addu $a0, $s0, $t6
    move $v1, $zero
    blez $t7, 35f
     addu $a1, $s4, $s1
    lw $t5, 0x4C($sp)
    nop
    addu $a3, $t5, $s1
33:
    lb $t8, 0x0($a1)
    sll $t9, $s1, 2
    beq $v1, $t8, 34f
     addu $t9, $t9, $s1
    sll $t9, $t9, 1
    addu $t3, $s0, $t9
    sll $t2, $v1, 1
    addu $v0, $t3, $t2
    lh $t4, 0x18($v0)
    nop
    addiu $t6, $t4, 0x20
    sh $t6, 0x18($v0)
34:
    lbu $t7, 0x98($a3)
    addiu $v1, $v1, 0x1
    slt $at, $v1, $t7
    bne $at, $zero, 33b
     nop
35:
    lb $t5, 0x0($a1)
    nop
    beq $t5, $zero, 36f
     nop
    lh $t8, 0x18($a0)
    lh $t9, 0x80($t0)
    li $t3, 0x1
    slt $at, $t8, $t9
    bne $at, $zero, 37f
     nop
    b 37f
     sb $t3, 0x90($s2)
36:
    lh $t2, 0x1A($a0)
    lh $t4, 0x80($t0)
    li $t6, 0x1
    slt $at, $t2, $t4
    bne $at, $zero, 37f
     nop
    sb $t6, 0x90($s2)
37:
    lbu $t7, 0x90($s2)
    sll $t5, $s1, 2
    bne $s3, $t7, 46f
     subu $t5, $t5, $s1
    sll $t5, $t5, 5
    addu $t5, $t5, $s1
    sll $t5, $t5, 2
    subu $t5, $t5, $s1
    sll $t5, $t5, 2
    lui $at, %hi(riders+0x8)
    addu $at, $at, $t5
    b 46f
     sb $zero, %lo(riders+0x8)($at)
38:
    sll $t9, $s1, 2
    lui $t3, %hi(scene_signal)
    lw $t3, %lo(scene_signal)($t3)
    addu $t9, $t9, $s1
    sll $t9, $t9, 1
    sll $t8, $s1, 1
    addu $t0, $s0, $t8
    addu $a2, $s0, $t9
    beq $t3, $zero, 40f
     addu $a1, $s4, $s1
    lbu $t2, 0x98($s2)
    move $v1, $zero
    blez $t2, 41f
     move $v0, $a2
39:
    lh $t4, 0x18($v0)
    addiu $v1, $v1, 0x1
    addiu $t6, $t4, -0x20
    sh $t6, 0x18($v0)
    lbu $t7, 0x98($s2)
    addiu $v0, $v0, 0x2
    slt $at, $v1, $t7
    bne $at, $zero, 39b
     nop
    b 42f
     lb $t4, 0x0($a1)
40:
    lb $t5, 0x0($a1)
    nop
    sll $t8, $t5, 1
    addu $v0, $a2, $t8
    lh $t9, 0x18($v0)
    nop
    addiu $t3, $t9, -0x20
    sh $t3, 0x18($v0)
41:
    lb $t4, 0x0($a1)
42:
    lh $t2, 0x78($t0)
    sll $t6, $t4, 1
    addu $t7, $a2, $t6
    lh $t5, 0x18($t7)
    li $t8, 0x8
    slt $at, $t2, $t5
    bne $at, $zero, 46f
     nop
    b 46f
     sb $t8, 0x90($s2)
43:
    sll $t9, $s1, 2
    addu $a1, $s4, $s1
    lb $t3, 0x0($a1)
    addu $t9, $t9, $s1
    sll $t9, $t9, 1
    addu $a2, $s0, $t9
    sll $t4, $t3, 1
    addu $v0, $a2, $t4
    lh $t6, 0x18($v0)
    sll $t2, $s1, 1
    addiu $t7, $t6, -0x20
    sh $t7, 0x18($v0)
    lb $t9, 0x0($a1)
    addu $t5, $s0, $t2
    sll $t3, $t9, 1
    addu $t4, $a2, $t3
    lh $t6, 0x18($t4)
    lh $t8, 0x78($t5)
    li $t7, 0xA
    slt $at, $t8, $t6
    bne $at, $zero, 46f
     nop
    b 46f
     sb $t7, 0x90($s2)
44:
    sll $t2, $s1, 2
    addu $a1, $s4, $s1
    lb $t5, 0x0($a1)
    addu $t2, $t2, $s1
    sll $t2, $t2, 1
    addu $a2, $s0, $t2
    sll $t9, $t5, 1
    addu $v0, $a2, $t9
    lh $t3, 0x18($v0)
    sll $t7, $s1, 1
    addiu $t4, $t3, 0x20
    sh $t4, 0x18($v0)
    lb $t8, 0x0($a1)
    addu $t2, $s0, $t7
    sll $t6, $t8, 1
    addu $v0, $a2, $t6
    lh $t5, 0x18($v0)
    lh $a0, 0x80($t2)
    li $t9, 0xC
    slt $at, $t5, $a0
    bne $at, $zero, 46f
     nop
    sh $a0, 0x18($v0)
    b 46f
     sb $t9, 0x90($s2)
45:
    lui $t3, %hi(current_task)
    lw $t3, %lo(current_task)($t3)
    li $at, 0x4
    lw $t4, 0x20($t3)
    li $t8, 0x4
    bne $t4, $at, 46f
     nop
    sb $t8, 0x90($s2)
46:
    lui $t6, %hi(player_count)
    lbu $t6, %lo(player_count)($t6)
    addiu $s1, $s1, 0x1
    slt $at, $s1, $t6
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x1
47:
    lbu $v0, 0x90($s0)
    li $at, 0x8
    beq $v0, $at, 48f
     li $at, 0xD
    bne $v0, $at, 49f
     lui $a0, %hi(front_draw_list)
48:
    jal ObjectFree
     move $a0, $s0
    jal BoardMenuPartEnded
     li $a0, 0x3
    b 50f
     lw $ra, 0x2C($sp)
49:
    lui $a1, %hi(BoardListDraw)
    addiu $a1, $a1, %lo(BoardListDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x2C($sp)
50:
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x50
.section .rodata.BoardListUpdate_table, "a", @progbits
BoardListUpdate_table:
    .word 6b
    .word 16b
    .word 17b
    .word 24b
    .word 27b
    .word 29b
    .word 32b
    .word 38b
    .word 46b
    .word 43b
    .word 46b
    .word 44b
    .word 45b
    .word 46b

# @routine 800257F0 BoardListInit
# WHAT IT DOES: Starts the lists, one entry each, out at the left.
# HOW: Takes the places for this number of players from two tables; three and
#   four share one. A list with a fourth board is packed closer.
# Entry: the object. Exit: nothing.
.section .text.BoardListInit, "ax", @progbits
.globl BoardListInit
BoardListInit:
    addiu $sp, $sp, -0x40
    sw $s1, 0x1C($sp)
    lui $s1, %hi(player_count)
    addiu $s1, $s1, %lo(player_count)
    lbu $v0, 0x0($s1)
    sw $ra, 0x3C($sp)
    slti $at, $v0, 0x3
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    beq $at, $zero, 1f
     move $a2, $a0
    b 2f
     addiu $v1, $v0, -0x1
1:
    li $v1, 0x2
2:
    blez $v0, 9f
     move $t2, $zero
    sll $t6, $v1, 2
    subu $t6, $t6, $v1
    lui $t7, %hi(board_list_layouts)
    lui $t9, %hi(board_list_places)
    addiu $t9, $t9, %lo(board_list_places)
    addiu $t7, $t7, %lo(board_list_layouts)
    sll $t6, $t6, 2
    lui $t4, %hi(has_special_board)
    sll $t8, $v1, 3
    lui $s4, %hi(riders)
    addiu $s4, $s4, %lo(riders)
    addu $s2, $t8, $t9
    addiu $t4, $t4, %lo(has_special_board)
    addu $t5, $t6, $t7
    move $a1, $a2
    move $t0, $a2
    move $a0, $a2
    move $t3, $a2
    li $fp, 0x2
    li $s7, 0x1
    li $s6, 0x1
    li $s5, 0x60C
    li $s3, 0x5
    li $s0, 0xA0
    li $ra, 0x78
3:
    lbu $t6, 0x0($t4)
    andi $v1, $t2, 0x1
    beq $t6, $zero, 4f
     nop
    multu $t2, $s5
    sll $t1, $s6, 16
    sra $t6, $t1, 16
    move $t1, $t6
    mflo $t7
    addu $t8, $s4, $t7
    lbu $t9, 0x5($t8)
    nop
    bne $s3, $t9, 5f
     nop
4:
    b 5f
     move $t1, $zero
5:
    sll $v0, $t1, 1
    addu $t7, $t5, $v0
    lh $t8, 0x0($t7)
    sll $t9, $v1, 1
    sll $t6, $t9, 1
    addu $t7, $t5, $t6
    sb $t8, 0x9C($a1)
    addu $t8, $t7, $v0
    move $v1, $t9
    lh $t9, 0x4($t8)
    sll $t6, $v1, 1
    sh $t9, 0x68($a0)
    addu $t7, $t5, $t6
    lh $t8, 0x4($t7)
    slti $t9, $t2, 0x2
    xori $t6, $t9, 0x1
    sll $t7, $t6, 2
    addu $a3, $s2, $t7
    sh $t8, 0x88($a0)
    lh $t8, 0x2($a3)
    nop
    sh $t8, 0x80($a0)
    lh $t9, 0x0($a3)
    nop
    sh $t9, 0x78($a0)
    sh $ra, 0xA4($a2)
    sh $s0, 0xA2($a2)
    sh $ra, 0xA6($a2)
    lbu $v0, 0x0($s1)
    nop
    bne $s6, $v0, 6f
     nop
    b 8f
     sh $s0, 0xA0($a2)
6:
    bne $fp, $v0, 7f
     li $t7, 0x88
    li $t6, 0x7E
    b 8f
     sh $t6, 0xA0($a2)
7:
    sh $t7, 0xA0($a2)
8:
    lh $t8, 0x78($a0)
    sll $t6, $s6, 1
    sh $t8, 0x18($t3)
    lh $t9, 0x68($a0)
    addu $v0, $t0, $t6
    sh $t9, 0x40($t3)
    lh $t7, 0x78($a0)
    addiu $t2, $t2, 0x1
    sh $t7, 0x18($v0)
    lbu $t8, 0x9C($a1)
    lh $t6, 0x68($a0)
    multu $t8, $s6
    addiu $t0, $t0, 0xA
    addiu $t4, $t4, 0x1
    addiu $a1, $a1, 0x1
    addiu $a0, $a0, 0x2
    addiu $t3, $t3, 0xA
    mflo $t9
    addu $t7, $t9, $t6
    sh $t7, 0x40($v0)
    lh $t8, 0x76($a0)
    addiu $t6, $s6, 0x1
    sh $t8, 0x1A($v0)
    lbu $t9, 0x9B($a1)
    lh $t8, 0x66($a0)
    multu $t9, $t6
    mflo $t7
    addu $t9, $t7, $t8
    sh $t9, 0x42($v0)
    lh $t6, 0x76($a0)
    addiu $t8, $s6, 0x2
    sh $t6, 0x1C($v0)
    lbu $t7, 0x9B($a1)
    lh $t6, 0x66($a0)
    multu $t7, $t8
    mflo $t9
    addu $t7, $t9, $t6
    sh $t7, 0x44($v0)
    lh $t8, 0x76($a0)
    addiu $t6, $s6, 0x3
    sh $t8, 0x1E($v0)
    lbu $t9, 0x9B($a1)
    lh $t8, 0x66($a0)
    multu $t9, $t6
    mflo $t7
    addu $t9, $t7, $t8
    sh $t9, 0x46($v0)
    sb $zero, 0x93($a1)
    sb $s7, 0x97($a1)
    sb $zero, 0x8F($a1)
    lbu $t6, 0x0($s1)
    nop
    slt $at, $t2, $t6
    bne $at, $zero, 3b
     nop
9:
    lui $a1, %hi(BoardListUpdate)
    addiu $a1, $a1, %lo(BoardListUpdate)
    jal ObjectSetUpdate
     move $a0, $a2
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
     addiu $sp, $sp, 0x40
