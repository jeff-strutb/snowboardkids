# The screen that checks the players' Controller Paks and Rumble Paks before a
# game.

.set noreorder
.set noat
.set nomacro

# @routine 800035F8 PakScreenSetup
# WHAT IT DOES: Begins the check of the players' Controller Paks.
# HOW: Clears each pad's findings, gives all four players a new game to start
#   from and sets the four windows' places.
# Entry: nothing. Exit: nothing; the next frame runs PakScreenRun.
.section .text.PakScreenSetup, "ax", @progbits
.globl PakScreenSetup
PakScreenSetup:
    addiu $sp, $sp, -0x20
    lui $v1, %hi(pak_findings)
    lui $a0, %hi(menu_question_step)
    lui $a1, %hi(pak_tries)
    lui $v0, %hi(pak_done)
    lui $a2, %hi(pak_all_done_frames)
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    addiu $a2, $a2, %lo(pak_all_done_frames)
    addiu $v0, $v0, %lo(pak_done)
    addiu $a1, $a1, %lo(pak_tries)
    addiu $a0, $a0, %lo(menu_question_step)
    addiu $v1, $v1, %lo(pak_findings)
1:
    addiu $v0, $v0, 0x1
    sltu $at, $v0, $a2
    addiu $v1, $v1, 0x2
    addiu $a0, $a0, 0x2
    addiu $a1, $a1, 0x1
    sh $zero, -0x2($v1)
    sh $zero, -0x2($a0)
    sb $zero, -0x1($a1)
    bne $at, $zero, 1b
     sb $zero, -0x1($v0)
    lui $a0, %hi(controller_count)
    lbu $a0, %lo(controller_count)($a0)
    lui $at, %hi(pak_all_done_frames)
    sb $zero, %lo(pak_all_done_frames)($at)
    blez $a0, 3f
     move $s0, $zero
    sll $t7, $a0, 2
    subu $t7, $t7, $a0
    sll $t7, $t7, 5
    addu $t7, $t7, $a0
    sll $t7, $t7, 2
    subu $t7, $t7, $a0
    lui $t6, %hi(riders)
    addiu $v0, $t6, %lo(riders)
    sll $t7, $t7, 2
    addu $v1, $t7, $v0
2:
    addiu $v0, $v0, 0x60C
    sltu $at, $v0, $v1
    bne $at, $zero, 2b
     sb $zero, -0x604($v0)
    move $s0, $zero
3:
    jal SaveNewGame
     move $a0, $s0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x4
    bne $at, $zero, 3b
     nop
    lui $at, %hi(menu_object_b)
    sw $zero, %lo(menu_object_b)($at)
    lui $at, %hi(menu_object_c)
    sw $zero, %lo(menu_object_c)($at)
    lui $at, %hi(board_levels_object)
    sw $zero, %lo(board_levels_object)($at)
    lui $at, %hi(choice_blink)
    sb $zero, %lo(choice_blink)($at)
    lui $at, %hi(scene_signal)
    sw $zero, %lo(scene_signal)($at)
    lui $at, %hi(rumble_on)
    lui $t8, %hi(pak_window_places)
    lh $t8, %lo(pak_window_places)($t8)
    sb $zero, %lo(rumble_on)($at)
    lui $at, %hi(pak_window_x)
    lui $t9, %hi(pak_window_places+0x2)
    lh $t9, %lo(pak_window_places+0x2)($t9)
    sh $t8, %lo(pak_window_x)($at)
    lui $t0, %hi(pak_window_places+0x4)
    lui $at, %hi(pak_window_y)
    lh $t0, %lo(pak_window_places+0x4)($t0)
    sh $t9, %lo(pak_window_y)($at)
    lui $at, %hi(pak_window_x+0x2)
    lui $t1, %hi(pak_window_places+0x6)
    lh $t1, %lo(pak_window_places+0x6)($t1)
    sh $t0, %lo(pak_window_x+0x2)($at)
    lui $at, %hi(pak_window_y+0x2)
    lui $t2, %hi(pak_window_places+0x8)
    lh $t2, %lo(pak_window_places+0x8)($t2)
    sh $t1, %lo(pak_window_y+0x2)($at)
    lui $at, %hi(pak_window_x+0x4)
    lui $t3, %hi(pak_window_places+0xA)
    lh $t3, %lo(pak_window_places+0xA)($t3)
    sh $t2, %lo(pak_window_x+0x4)($at)
    lui $at, %hi(pak_window_y+0x4)
    lui $t4, %hi(pak_window_places+0xC)
    lh $t4, %lo(pak_window_places+0xC)($t4)
    sh $t3, %lo(pak_window_y+0x4)($at)
    lui $at, %hi(pak_window_x+0x6)
    lui $t5, %hi(pak_window_places+0xE)
    lh $t5, %lo(pak_window_places+0xE)($t5)
    sh $t4, %lo(pak_window_x+0x6)($at)
    lui $at, %hi(pak_window_y+0x6)
    lui $a0, %hi(PakScreenRun)
    addiu $a0, $a0, %lo(PakScreenRun)
    move $a1, $zero
    jal TaskSetStep
     sh $t5, %lo(pak_window_y+0x6)($at)
    jal ObjectsRun
     nop
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80003798 PakScreenRun
# WHAT IT DOES: Checks every player's Controller Pak: loads the game on it, or
#   talks the player through what is wrong with it.
# HOW: Each frame takes every pad that is not done with one step on by what
#   its pak was found to be. The first pass works without windows; when all
#   pads are done once the windows are made, and from then on a finding goes
#   to the player's window, which closes and opens with the new text. A
#   question has two answers, lit by up and down. 15 frames after every player
#   is through the question about Rumble Paks follows.
# Entry: nothing. Exit: nothing; save_records the players' games, extra_courses the
#   highest rank among them.
# @table 800E0904 PakScreenRun_table
.section .text.PakScreenRun, "ax", @progbits
.globl PakScreenRun
PakScreenRun:
    addiu $sp, $sp, -0x70
    sw $s6, 0x30($sp)
    lui $s6, %hi(pak_check_menu)
    addiu $s6, $s6, %lo(pak_check_menu)
    sw $fp, 0x38($sp)
    lui $t6, %hi(menu_object_b)
    lw $t6, %lo(menu_object_b)($t6)
    lbu $v0, 0x4($s6)
    lui $fp, %hi(board_levels_object)
    lw $fp, %lo(board_levels_object)($fp)
    li $at, 0x1
    sw $ra, 0x3C($sp)
    sw $s7, 0x34($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $zero, 0x64($sp)
    sh $zero, 0x62($sp)
    bne $v0, $at, 1f
     sw $t6, 0x58($sp)
    lbu $t7, 0x0($s6)
    li $at, 0x5
    bne $t7, $at, 1f
     li $t8, 0x6
    sb $t8, 0x0($s6)
1:
    lw $t9, 0x58($sp)
    nop
    beq $t9, $zero, 2f
     nop
    beq $v0, $zero, 56f
     lh $t7, 0x62($sp)
2:
    lbu $v0, 0x0($s6)
    li $t4, 0x1
    slti $at, $v0, 0x6
    bne $at, $zero, 4f
     li $t5, 0x1
    slti $at, $v0, 0x8
    beq $at, $zero, 4f
     li $at, 0x6
    bne $v0, $at, 55f
     lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    li $a0, 0x1
    andi $t0, $v0, 0x8000
    bne $t0, $zero, 3f
     andi $t1, $v0, 0x1000
    beq $t1, $zero, 56f
     lh $t7, 0x62($sp)
3:
    jal SoundPlay
     li $a1, 0x32
    li $t2, 0x7
    li $t3, 0xFF
    sb $t2, 0x0($s6)
    sh $t3, 0x2($s6)
    b 55f
     sb $zero, 0x1($s6)
4:
    lui $a1, %hi(player_count)
    lbu $a1, %lo(player_count)($a1)
    sw $t4, 0x64($sp)
    sh $t5, 0x62($sp)
    blez $a1, 55f
     move $s3, $zero
    lui $s5, %hi(pak_done)
    addiu $s5, $s5, %lo(pak_done)
5:
    lbu $a0, 0x0($s5)
    li $at, 0x1
    beq $a0, $at, 54f
     sll $t6, $s3, 2
    subu $t6, $t6, $s3
    sll $t6, $t6, 5
    addu $t6, $t6, $s3
    sll $t6, $t6, 2
    subu $t6, $t6, $s3
    lui $t7, %hi(riders)
    addiu $t7, $t7, %lo(riders)
    sll $t6, $t6, 2
    beq $fp, $zero, 6f
     addu $s7, $t6, $t7
    addu $t8, $s6, $s3
    lbu $t9, 0xE($t8)
    nop
    bne $t9, $zero, 52f
6:
     lui $t0, %hi(menu_question_step)
    addiu $t0, $t0, %lo(menu_question_step)
    sll $s2, $s3, 1
    addu $s4, $s2, $t0
    lh $a2, 0x0($s4)
    lui $v1, %hi(pak_findings)
    beq $a2, $zero, 7f
     addu $v1, $v1, $s2
    b 8f
     li $v1, 0x6
7:
    lh $v1, %lo(pak_findings)($v1)
    nop
8:
    sltiu $at, $v1, 0x13
    beq $at, $zero, 52f
     sll $t1, $v1, 2
    lui $at, %hi(PakScreenRun_table)
    addu $at, $at, $t1
    lw $t1, %lo(PakScreenRun_table)($at)
    nop
    jr $t1
     nop
9:
    lui $t2, %hi(pad_has_rumble)
    addiu $t2, $t2, %lo(pad_has_rumble)
    lui $t4, %hi(rumble_errors)
    addu $s0, $s3, $t2
    addiu $t4, $t4, %lo(rumble_errors)
    andi $s1, $s3, 0xFFFF
    sll $t3, $s3, 2
    sb $zero, 0x0($s0)
    addu $s2, $t3, $t4
    jal RumbleFind
     andi $a0, $s1, 0xFFFF
    lw $v0, 0x0($s2)
    li $at, 0x1
    beq $v0, $at, 10f
     li $at, 0xB
    beq $v0, $at, 10f
     li $at, 0x4
    beq $v0, $at, 10f
     li $t5, 0x1
    b 11f
     sb $t5, 0x0($s0)
10:
    sb $zero, 0x0($s0)
11:
    jal PakCheck
     andi $a0, $s1, 0xFFFF
    lui $a1, %hi(player_count)
    lbu $a1, %lo(player_count)($a1)
    lbu $a0, 0x0($s5)
    b 53f
     lw $t2, 0x64($sp)
12:
    jal PakFindGame
     andi $a0, $s3, 0xFFFF
    lui $a1, %hi(player_count)
    lbu $a1, %lo(player_count)($a1)
    lbu $a0, 0x0($s5)
    b 53f
     lw $t2, 0x64($sp)
13:
    lui $t6, %hi(pak_tries)
    addiu $t6, $t6, %lo(pak_tries)
    addu $s0, $s3, $t6
    jal PakLoadGame
     andi $a0, $s3, 0xFFFF
    lbu $v0, 0x0($s0)
    sll $t7, $s3, 4
    bne $v0, $zero, 14f
     subu $t7, $t7, $s3
    sll $t7, $t7, 3
    addu $t7, $t7, $s3
    sll $t7, $t7, 5
    subu $t7, $t7, $s3
    sll $t7, $t7, 3
    lui $t8, %hi(save_records+0x4)
    addu $t8, $t8, $t7
    lw $t8, %lo(save_records+0x4)($t8)
    lui $at, %hi(pak_findings)
    sw $zero, 0x568($s7)
    addu $at, $at, $s2
    li $t9, 0x8
    sw $t8, 0xC($s7)
    sh $t9, %lo(pak_findings)($at)
    li $t0, 0x1
    b 17f
     sh $t0, 0x0($s4)
14:
    li $at, 0x3
    bne $v0, $at, 17f
     nop
    beq $fp, $zero, 15f
     li $t5, 0xD
    li $t1, 0x2
    addu $t2, $s6, $s3
    sb $t1, 0xE($t2)
    li $t3, 0xD
    addu $t4, $s6, $s2
    b 16f
     sh $t3, 0x12($t4)
15:
    lui $at, %hi(pak_findings)
    addu $at, $at, $s2
    sh $t5, %lo(pak_findings)($at)
16:
    sb $zero, 0x0($s0)
17:
    lui $a1, %hi(player_count)
    lbu $a1, %lo(player_count)($a1)
    lbu $a0, 0x0($s5)
    b 53f
     lw $t2, 0x64($sp)
18:
    lui $t6, %hi(pak_tries)
    addiu $t6, $t6, %lo(pak_tries)
    addu $s0, $s3, $t6
    jal PakRepair
     andi $a0, $s3, 0xFFFF
    lbu $v0, 0x0($s0)
    li $at, 0x3
    bne $v0, $zero, 20f
     lui $a1, %hi(player_count)
    beq $fp, $zero, 19f
     li $t1, 0xF
    li $t7, 0x2
    addu $t8, $s6, $s3
    sb $t7, 0xE($t8)
    li $t9, 0xF
    addu $t0, $s6, $s2
    b 23f
     sh $t9, 0x12($t0)
19:
    lui $at, %hi(pak_findings)
    addu $at, $at, $s2
    b 23f
     sh $t1, %lo(pak_findings)($at)
20:
    bne $v0, $at, 23f
     nop
    beq $fp, $zero, 21f
     li $t6, 0xE
    li $t2, 0x2
    addu $t3, $s6, $s3
    sb $t2, 0xE($t3)
    li $t4, 0xE
    addu $t5, $s6, $s2
    b 22f
     sh $t4, 0x12($t5)
21:
    lui $at, %hi(pak_findings)
    addu $at, $at, $s2
    sh $t6, %lo(pak_findings)($at)
22:
    sb $zero, 0x0($s0)
23:
    lbu $a1, %lo(player_count)($a1)
    lbu $a0, 0x0($s5)
    b 53f
     lw $t2, 0x64($sp)
24:
    sll $t7, $s3, 2
    lui $v1, %hi(buttons_pressed)
    addu $v1, $v1, $t7
    lw $v1, %lo(buttons_pressed)($v1)
    nop
    andi $t8, $v1, 0x8000
    bne $t8, $zero, 25f
     andi $t9, $v1, 0x1000
    beq $t9, $zero, 53f
     lw $t2, 0x64($sp)
25:
    li $a0, 0x1
    jal SoundPlay
     li $a1, 0x32
    beq $fp, $zero, 26f
     lui $at, %hi(pak_findings)
    li $t0, 0x2
    addu $t1, $s6, $s3
    sb $t0, 0xE($t1)
    addu $t2, $s6, $s2
    sh $zero, 0x12($t2)
    lui $a1, %hi(player_count)
    lbu $a1, %lo(player_count)($a1)
    lbu $a0, 0x0($s5)
    b 53f
     lw $t2, 0x64($sp)
26:
    addu $at, $at, $s2
    sh $zero, %lo(pak_findings)($at)
    lui $a1, %hi(player_count)
    lbu $a1, %lo(player_count)($a1)
    lbu $a0, 0x0($s5)
    b 53f
     lw $t2, 0x64($sp)
27:
    lbu $t3, 0x8($s7)
    li $t4, 0x1
    bne $t3, $zero, 53f
     lw $t2, 0x64($sp)
    b 52f
     sb $t4, 0x8($s7)
28:
    li $at, 0x3
    beq $a2, $at, 29f
     sll $t5, $s3, 2
    li $at, 0x4
    bne $a2, $at, 40f
29:
     lui $t6, %hi(buttons_pressed)
    addiu $t6, $t6, %lo(buttons_pressed)
    addu $s0, $t5, $t6
    lw $v1, 0x0($s0)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    and $t7, $v1, $at
    beq $t7, $zero, 30f
     li $at, 0x3
    beq $a2, $at, 30f
     addiu $t8, $a2, -0x1
    sh $t8, 0x0($s4)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lw $v1, 0x0($s0)
    nop
30:
    lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    and $t9, $v1, $at
    beq $t9, $zero, 32f
     andi $t1, $v1, 0x8000
    lh $a2, 0x0($s4)
    li $at, 0x4
    beq $a2, $at, 31f
     addiu $t0, $a2, 0x1
    sh $t0, 0x0($s4)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lw $v1, 0x0($s0)
    nop
31:
    andi $t1, $v1, 0x8000
32:
    bne $t1, $zero, 33f
     andi $t2, $v1, 0x1000
    beq $t2, $zero, 40f
33:
     lui $t3, %hi(pak_findings)
    addiu $t3, $t3, %lo(pak_findings)
    addu $s0, $s2, $t3
    li $a0, 0x1
    li $a1, 0x32
    jal SoundPlay
     addu $s1, $s6, $s2
    lh $a2, 0x0($s4)
    li $at, 0x4
    bne $a2, $at, 36f
     nop
    lh $v0, 0x0($s0)
    li $at, 0x8
    bne $v0, $at, 34f
     move $a0, $s3
    sll $t4, $s3, 4
    subu $t4, $t4, $s3
    sll $t4, $t4, 3
    addu $t4, $t4, $s3
    sll $t4, $t4, 5
    subu $t4, $t4, $s3
    lui $t5, %hi(save_records)
    addiu $t5, $t5, %lo(save_records)
    sll $t4, $t4, 3
    addu $v0, $t4, $t5
    jal SaveNewGame
     sw $v0, 0x44($sp)
    lw $v0, 0x44($sp)
    li $t7, 0x5
    lw $t6, 0x4($v0)
    lh $a2, 0x0($s4)
    sh $t7, 0x6($s1)
    b 39f
     sw $t6, 0xC($s7)
34:
    li $at, 0x7
    bne $v0, $at, 35f
     li $t8, 0x3
    b 39f
     sh $t8, 0x6($s1)
35:
    li $t9, 0x4
    b 39f
     sh $t9, 0x6($s1)
36:
    lh $v0, 0x0($s0)
    li $at, 0x8
    bne $v0, $at, 37f
     li $t0, 0x12
    b 39f
     sh $t0, 0x6($s1)
37:
    li $at, 0x7
    bne $v0, $at, 38f
     li $t2, 0x5
    li $t1, 0x4
    b 39f
     sh $t1, 0x6($s1)
38:
    sll $t3, $s3, 4
    subu $t3, $t3, $s3
    sll $t3, $t3, 3
    addu $t3, $t3, $s3
    sll $t3, $t3, 5
    subu $t3, $t3, $s3
    lui $t4, %hi(save_records)
    addiu $t4, $t4, %lo(save_records)
    sll $t3, $t3, 3
    addu $v0, $t3, $t4
    sh $t2, 0x6($s1)
    sw $v0, 0x44($sp)
    jal SaveNewGame
     move $a0, $s3
    lw $v0, 0x44($sp)
    lh $a2, 0x0($s4)
    lw $t5, 0x4($v0)
    nop
    sw $t5, 0xC($s7)
39:
    addiu $t6, $a2, 0x2
    sh $t6, 0x0($s4)
40:
    lui $a1, %hi(player_count)
    lbu $a1, %lo(player_count)($a1)
    lbu $a0, 0x0($s5)
    b 53f
     lw $t2, 0x64($sp)
41:
    sll $t7, $s3, 2
    lui $v1, %hi(buttons_pressed)
    addu $v1, $v1, $t7
    lw $v1, %lo(buttons_pressed)($v1)
    lui $t0, %hi(pak_findings)
    andi $t8, $v1, 0x8000
    bne $t8, $zero, 42f
     andi $t9, $v1, 0x1000
    beq $t9, $zero, 52f
42:
     addiu $t0, $t0, %lo(pak_findings)
    addu $s0, $s2, $t0
    li $a0, 0x1
    jal SoundPlay
     li $a1, 0x32
    lh $t1, 0x0($s0)
    lui $t2, %hi(D_800B3199)
    addu $t2, $t2, $t1
    lbu $t2, %lo(D_800B3199)($t2)
    lui $a1, %hi(player_count)
    sh $t2, 0x0($s4)
    lbu $a1, %lo(player_count)($a1)
    lbu $a0, 0x0($s5)
    b 53f
     lw $t2, 0x64($sp)
43:
    sll $t3, $s3, 2
    lui $v1, %hi(buttons_pressed)
    addu $v1, $v1, $t3
    lw $v1, %lo(buttons_pressed)($v1)
    lui $t6, %hi(pak_findings)
    andi $t4, $v1, 0x8000
    bne $t4, $zero, 44f
     andi $t5, $v1, 0x1000
    beq $t5, $zero, 52f
44:
     addiu $t6, $t6, %lo(pak_findings)
    addu $s0, $s2, $t6
    li $a0, 0x1
    jal SoundPlay
     li $a1, 0x32
    lh $t7, 0x0($s0)
    li $at, 0xE
    bne $t7, $at, 47f
     lui $a1, %hi(player_count)
    beq $fp, $zero, 45f
     li $t2, 0x7
    li $t8, 0x2
    addu $t9, $s6, $s3
    sb $t8, 0xE($t9)
    li $t0, 0x11
    addu $t1, $s6, $s2
    b 46f
     sh $t0, 0x12($t1)
45:
    sh $t2, 0x0($s0)
46:
    lbu $a1, %lo(player_count)($a1)
    lbu $a0, 0x0($s5)
    b 53f
     lw $t2, 0x64($sp)
47:
    beq $fp, $zero, 48f
     lui $a1, %hi(player_count)
    li $t3, 0x2
    addu $t4, $s6, $s3
    sb $t3, 0xE($t4)
    addu $t5, $s6, $s2
    sh $zero, 0x12($t5)
    lui $a1, %hi(player_count)
    lbu $a1, %lo(player_count)($a1)
    lbu $a0, 0x0($s5)
    b 53f
     lw $t2, 0x64($sp)
48:
    sh $zero, 0x0($s0)
    lbu $a1, %lo(player_count)($a1)
    lbu $a0, 0x0($s5)
    b 53f
     lw $t2, 0x64($sp)
49:
    sll $t6, $s3, 2
    lui $v1, %hi(buttons_pressed)
    addu $v1, $v1, $t6
    lw $v1, %lo(buttons_pressed)($v1)
    nop
    andi $t7, $v1, 0x8000
    bne $t7, $zero, 50f
     andi $t8, $v1, 0x1000
    beq $t8, $zero, 53f
     lw $t2, 0x64($sp)
50:
    li $a0, 0x1
    li $a1, 0x32
    addu $s0, $s6, $s3
    jal SoundPlay
     addu $s1, $s6, $s2
    li $t9, 0x2
    sb $t9, 0xE($s0)
    sh $zero, 0x12($s1)
    lui $a1, %hi(player_count)
    lbu $a1, %lo(player_count)($a1)
    lbu $a0, 0x0($s5)
    b 53f
     lw $t2, 0x64($sp)
51:
    lbu $t0, 0x8($s7)
    li $t1, 0x1
    bne $t0, $zero, 53f
     lw $t2, 0x64($sp)
    sb $t1, 0x8($s7)
52:
    lw $t2, 0x64($sp)
53:
    lbu $t3, 0x8($s7)
    nop
    and $t4, $t2, $t3
    sw $t4, 0x64($sp)
54:
    lh $t5, 0x62($sp)
    addiu $s3, $s3, 0x1
    slt $at, $s3, $a1
    and $t6, $t5, $a0
    addiu $s5, $s5, 0x1
    bne $at, $zero, 5b
     sh $t6, 0x62($sp)
55:
    lh $t7, 0x62($sp)
56:
    nop
    beq $t7, $zero, 59f
     lw $t5, 0x64($sp)
    lw $t8, 0x58($sp)
    lui $v0, %hi(pak_all_done_frames)
    bne $t8, $zero, 58f
     addiu $v0, $v0, %lo(pak_all_done_frames)
    lbu $t9, 0x0($v0)
    lui $a0, %hi(PakWindowsInit)
    addiu $t0, $t9, 0x1
    andi $t1, $t0, 0xFF
    slti $at, $t1, 0x5
    bne $at, $zero, 58f
     sb $t0, 0x0($v0)
    sb $zero, 0x0($v0)
    addiu $a0, $a0, %lo(PakWindowsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $at, %hi(board_levels_object)
    lui $a0, %hi(PakRanksInit)
    sw $v0, %lo(board_levels_object)($at)
    addiu $a0, $a0, %lo(PakRanksInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $a0, %hi(PakPanelsInit)
    addiu $a0, $a0, %lo(PakPanelsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $at, %hi(menu_object_b)
    lui $a0, %hi(PakAnswersInit)
    sw $v0, %lo(menu_object_b)($at)
    addiu $a0, $a0, %lo(PakAnswersInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $a1, %hi(player_count)
    lbu $a1, %lo(player_count)($a1)
    lui $at, %hi(menu_object_c)
    blez $a1, 58f
     sw $v0, %lo(menu_object_c)($at)
    lui $t2, %hi(pak_done)
    addiu $v0, $t2, %lo(pak_done)
    addu $v1, $a1, $v0
57:
    lbu $t3, 0x0($v0)
    addiu $v0, $v0, 0x1
    sltu $at, $v0, $v1
    addiu $t4, $t3, 0x1
    bne $at, $zero, 57b
     sb $t4, -0x1($v0)
58:
    lw $t5, 0x64($sp)
59:
    nop
    beq $t5, $zero, 62f
     lui $v0, %hi(choice_blink)
    addiu $v0, $v0, %lo(choice_blink)
    lbu $t6, 0x0($v0)
    li $at, 0xF
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFF
    bne $t8, $at, 62f
     sb $t7, 0x0($v0)
    lui $a0, %hi(RumbleScreenRun)
    addiu $a0, $a0, %lo(RumbleScreenRun)
    move $a1, $zero
    jal TaskSetStep
     move $s3, $zero
    lui $a0, %hi(RumbleWindowInit)
    addiu $a0, $a0, %lo(RumbleWindowInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $v1, %hi(rumble_order)
    addiu $v1, $v1, %lo(rumble_order)
    li $t9, 0x6
    li $t0, 0x2
    sb $t9, 0x2($v1)
    sb $zero, 0x8($v1)
    sh $t0, 0x4($v1)
    lui $a1, %hi(player_count)
    lbu $a1, %lo(player_count)($a1)
    lui $s0, %hi(pak_check_menu)
    blez $a1, 62f
     addiu $s0, $s0, %lo(pak_check_menu)
    sll $t2, $a1, 4
    subu $t2, $t2, $a1
    sll $t2, $t2, 3
    addu $t2, $t2, $a1
    sll $t2, $t2, 5
    subu $t2, $t2, $a1
    lui $t1, %hi(save_records)
    addiu $v0, $t1, %lo(save_records)
    sll $t2, $t2, 3
    lui $a0, %hi(extra_courses)
    addiu $a0, $a0, %lo(extra_courses)
    addu $a2, $t2, $v0
    li $a1, 0x3
60:
    lbu $v1, 0x4C($v0)
    lbu $t3, 0x0($a0)
    addiu $v0, $v0, 0x78F8
    slt $at, $t3, $v1
    beq $at, $zero, 61f
     sb $a1, 0xE($s0)
    sb $v1, 0x0($a0)
61:
    sltu $at, $v0, $a2
    bne $at, $zero, 60b
     addiu $s0, $s0, 0x1
62:
    jal ObjectsRun
     nop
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
.section .rodata.PakScreenRun_table, "a", @progbits
PakScreenRun_table:
    .word 9b
    .word 12b
    .word 13b
    .word 18b
    .word 24b
    .word 27b
    .word 28b
    .word 41b
    .word 41b
    .word 41b
    .word 41b
    .word 41b
    .word 41b
    .word 41b
    .word 43b
    .word 43b
    .word 41b
    .word 49b
    .word 51b

# @routine 8000415C PakScreenEmpty
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Returns.
# Entry: nothing. Exit: nothing.
.section .text.PakScreenEmpty, "ax", @progbits
.globl PakScreenEmpty
PakScreenEmpty:
    jr $ra
     nop

# @routine 80004164 RumbleScreenRun
# WHAT IT DOES: Has the players put their Rumble Paks in, and looks which pads
#   have one.
# HOW: Walks through the messages of the object RumbleWindowInit: looks at the
#   pads, tells what it found and, when some pad had none, asks whether to
#   look again. Ends in state 5, which the object sets.
# Entry: nothing. Exit: nothing; rumble_pads and pad_has_rumble the pads with a
#   Rumble Pak.
# @table 800E0950 RumbleScreenRun_table
.section .text.RumbleScreenRun, "ax", @progbits
.globl RumbleScreenRun
RumbleScreenRun:
    addiu $sp, $sp, -0x48
    lui $a2, %hi(rumble_order)
    addiu $a2, $a2, %lo(rumble_order)
    lbu $v1, 0x2($a2)
    sw $ra, 0x3C($sp)
    sltiu $at, $v1, 0xA
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    beq $at, $zero, 31f
     sw $s0, 0x18($sp)
    sll $t6, $v1, 2
    lui $at, %hi(RumbleScreenRun_table)
    addu $at, $at, $t6
    lw $t6, %lo(RumbleScreenRun_table)($at)
    nop
    jr $t6
     nop
1:
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    li $a0, 0x1
    andi $t7, $v0, 0x8000
    bne $t7, $zero, 2f
     andi $t8, $v0, 0x1000
    beq $t8, $zero, 32f
     li $at, 0x5
2:
    jal SoundPlay
     li $a1, 0x32
    li $s7, 0x1
    li $t9, 0x2
    lui $at, %hi(rumble_order+0x4)
    sb $t9, %lo(rumble_order+0x2)($at)
    sh $s7, %lo(rumble_order+0x4)($at)
    b 31f
     li $v1, 0x2
3:
    lui $fp, %hi(player_count)
    addiu $fp, $fp, %lo(player_count)
    lbu $t0, 0x0($fp)
    lui $s3, %hi(rumble_pads)
    addiu $s3, $s3, %lo(rumble_pads)
    sb $zero, 0x0($s3)
    blez $t0, 7f
     move $s1, $zero
    lui $s2, %hi(rumble_errors)
    lui $s0, %hi(pad_has_rumble)
    addiu $s0, $s0, %lo(pad_has_rumble)
    addiu $s2, $s2, %lo(rumble_errors)
    li $s7, 0x1
    li $s6, 0x1
    li $s5, 0x4
    li $s4, 0xB
4:
    jal RumbleFind
     andi $a0, $s1, 0xFFFF
    lw $v0, 0x0($s2)
    addiu $s2, $s2, 0x4
    beq $s6, $v0, 5f
     nop
    beq $s4, $v0, 5f
     nop
    beq $s5, $v0, 5f
     li $t2, 0x1
    lbu $t1, 0x0($s3)
    sllv $t3, $t2, $s1
    or $t4, $t1, $t3
    sb $s7, 0x0($s0)
    b 6f
     sb $t4, 0x0($s3)
5:
    sb $zero, 0x0($s0)
6:
    lbu $t5, 0x0($fp)
    addiu $s1, $s1, 0x1
    slt $at, $s1, $t5
    bne $at, $zero, 4b
     addiu $s0, $s0, 0x1
    lui $a2, %hi(rumble_order)
    addiu $a2, $a2, %lo(rumble_order)
7:
    li $t6, 0x7
    li $t7, 0x11
    sb $t6, 0x2($a2)
    sh $t7, 0x6($a2)
    b 31f
     andi $v1, $t6, 0xFF
8:
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    li $a0, 0x1
    andi $t8, $v0, 0x8000
    bne $t8, $zero, 9f
     andi $t9, $v0, 0x1000
    beq $t9, $zero, 32f
     li $at, 0x5
9:
    jal SoundPlay
     li $a1, 0x32
    li $t0, 0x4
    lui $at, %hi(rumble_order+0x2)
    sb $t0, %lo(rumble_order+0x2)($at)
    b 31f
     li $v1, 0x4
10:
    lui $fp, %hi(player_count)
    addiu $fp, $fp, %lo(player_count)
    lbu $v0, 0x0($fp)
    lui $s3, %hi(rumble_pads)
    addiu $s3, $s3, %lo(rumble_pads)
    move $v1, $zero
    sb $zero, 0x0($s3)
    blez $v0, 14f
     move $s1, $zero
    lui $s2, %hi(rumble_errors)
    lui $s0, %hi(pad_has_rumble)
    addiu $s0, $s0, %lo(pad_has_rumble)
    addiu $s2, $s2, %lo(rumble_errors)
    li $s7, 0x1
    li $s6, 0x1
    li $s5, 0x4
    li $s4, 0xB
11:
    andi $a0, $s1, 0xFFFF
    jal RumbleFind
     sw $v1, 0x40($sp)
    lw $v0, 0x0($s2)
    lw $v1, 0x40($sp)
    beq $s6, $v0, 12f
     addiu $s2, $s2, 0x4
    beq $s4, $v0, 12f
     nop
    beq $s5, $v0, 12f
     li $t1, 0x1
    lbu $t2, 0x0($s3)
    sllv $t3, $t1, $s1
    or $t4, $t2, $t3
    sb $t4, 0x0($s3)
    sb $s7, 0x0($s0)
    b 13f
     addiu $v1, $v1, 0x1
12:
    sb $zero, 0x0($s0)
13:
    lbu $v0, 0x0($fp)
    addiu $s1, $s1, 0x1
    slt $at, $s1, $v0
    bne $at, $zero, 11b
     addiu $s0, $s0, 0x1
    lui $a2, %hi(rumble_order)
    addiu $a2, $a2, %lo(rumble_order)
14:
    bne $v1, $v0, 15f
     li $s7, 0x1
    li $t5, 0x2
    sb $s7, 0x8($a2)
    b 16f
     sh $t5, 0x4($a2)
15:
    sb $zero, 0x8($a2)
    sh $zero, 0x4($a2)
16:
    sb $zero, 0x2($a2)
    b 31f
     andi $v1, $zero, 0xFF
17:
    lhu $t6, 0x6($a2)
    li $t9, 0x8
    addiu $t7, $t6, -0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $zero, 31f
     sh $t7, 0x6($a2)
    li $t0, 0x2
    sb $t9, 0x2($a2)
    sh $t0, 0x4($a2)
    b 31f
     andi $v1, $t9, 0xFF
18:
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    li $a0, 0x1
    andi $t1, $v0, 0x8000
    bne $t1, $zero, 19f
     andi $t2, $v0, 0x1000
    beq $t2, $zero, 32f
     li $at, 0x5
19:
    jal SoundPlay
     li $a1, 0x32
    lui $at, %hi(rumble_order+0x4)
    li $t3, 0x9
    li $t4, 0x3
    sb $t3, %lo(rumble_order+0x2)($at)
    sh $t4, %lo(rumble_order+0x4)($at)
    li $s7, 0x1
    lui $at, %hi(rumble_order+0x9)
    sb $s7, %lo(rumble_order+0x9)($at)
    b 31f
     li $v1, 0x9
20:
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    and $t5, $v0, $at
    beq $t5, $zero, 21f
     lui $at, 0x2                         # 0x00020000
    lbu $v1, 0x9($a2)
    li $a0, 0x19
    beq $v1, $zero, 21f
     addiu $t6, $v1, -0x1
    sb $t6, 0x9($a2)
    jal SoundPlay
     li $a1, 0x32
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    b 23f
     andi $t9, $v0, 0x8000
21:
    ori $at, $at, 0x400
    and $t7, $v0, $at
    beq $t7, $zero, 23f
     andi $t9, $v0, 0x8000
    lbu $v1, 0x9($a2)
    li $s6, 0x1
    beq $s6, $v1, 22f
     addiu $t8, $v1, 0x1
    sb $t8, 0x9($a2)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    nop
22:
    andi $t9, $v0, 0x8000
23:
    bne $t9, $zero, 24f
     li $s6, 0x1
    andi $t0, $v0, 0x1000
    beq $t0, $zero, 30f
24:
     sll $a0, $s6, 16
    sra $t1, $a0, 16
    move $a0, $t1
    jal SoundPlay
     li $a1, 0x32
    lui $t2, %hi(rumble_order+0x9)
    lbu $t2, %lo(rumble_order+0x9)($t2)
    li $s7, 0x1
    bne $s6, $t2, 25f
     lui $at, %hi(rumble_order+0x4)
    sb $s7, %lo(rumble_order+0x2)($at)
    b 30f
     sh $zero, %lo(rumble_order+0x4)($at)
25:
    lui $fp, %hi(player_count)
    addiu $fp, $fp, %lo(player_count)
    lbu $v0, 0x0($fp)
    move $v1, $zero
    blez $v0, 28f
     lui $t3, %hi(pad_has_rumble)
    addiu $s0, $t3, %lo(pad_has_rumble)
    addu $a0, $v0, $s0
26:
    lbu $t4, 0x0($s0)
    addiu $s0, $s0, 0x1
    bne $s6, $t4, 27f
     sltu $at, $s0, $a0
    addiu $v1, $v1, 0x1
27:
    bne $at, $zero, 26b
     nop
28:
    blez $v1, 29f
     li $t7, 0x4
    li $t5, 0x3
    lui $at, %hi(rumble_order+0x4)
    li $t6, 0x2
    sb $t5, %lo(rumble_order+0x2)($at)
    b 30f
     sh $t6, %lo(rumble_order+0x4)($at)
29:
    lui $at, %hi(rumble_order+0x2)
    sb $t7, %lo(rumble_order+0x2)($at)
30:
    lui $v1, %hi(rumble_order+0x2)
    lbu $v1, %lo(rumble_order+0x2)($v1)
    nop
31:
    li $at, 0x5
32:
    bne $v1, $at, 33f
     lui $a0, %hi(RiderSelectSetup)
    addiu $a0, $a0, %lo(RiderSelectSetup)
    jal TaskSetStep
     move $a1, $zero
33:
    jal ObjectsRun
     nop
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
     addiu $sp, $sp, 0x48
.section .rodata.RumbleScreenRun_table, "a", @progbits
RumbleScreenRun_table:
    .word 31b
    .word 1b
    .word 3b
    .word 8b
    .word 31b
    .word 31b
    .word 10b
    .word 17b
    .word 18b
    .word 20b
