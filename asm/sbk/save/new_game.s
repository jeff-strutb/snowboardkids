# The game a player starts with.

.set noreorder
.set noat
.set nomacro

# @routine 800045D8 SaveNewGame
# WHAT IT DOES: Gives a player a new game.
# HOW: No money, three boards, and in every table of records the times and
#   counts the game comes with, held by the five first riders. The course 9
#   has its own second times and counts. When the code was entered at the
#   title everything is open and all twelve boards are there.
# Entry: pad. Exit: nothing; save_records[pad].
.section .text.SaveNewGame, "ax", @progbits
.globl SaveNewGame
SaveNewGame:
    addiu $sp, $sp, -0x40
    sll $t6, $a0, 4
    sll $t8, $a0, 4
    subu $t6, $t6, $a0
    subu $t8, $t8, $a0
    sll $t6, $t6, 3
    sll $t8, $t8, 3
    addu $t6, $t6, $a0
    addu $t8, $t8, $a0
    sll $t6, $t6, 5
    sll $t8, $t8, 5
    subu $t6, $t6, $a0
    lui $t7, %hi(save_records)
    subu $t8, $t8, $a0
    lui $t9, %hi(save_records)
    sw $s5, 0x1C($sp)
    addiu $t7, $t7, %lo(save_records)
    sll $t6, $t6, 3
    addiu $t9, $t9, %lo(save_records)
    sll $t8, $t8, 3
    addu $s5, $t6, $t7
    addu $v0, $t8, $t9
    sw $ra, 0x2C($sp)
    sw $fp, 0x28($sp)
    sw $s7, 0x24($sp)
    sw $s6, 0x20($sp)
    sw $s4, 0x18($sp)
    sw $s3, 0x14($sp)
    sw $s2, 0x10($sp)
    sw $s1, 0xC($sp)
    sw $s0, 0x8($sp)
    sw $zero, 0x0($s5)
    sw $zero, 0x4($s5)
    move $v1, $v0
    move $a1, $v0
    move $a2, $zero
1:
    addiu $a2, $a2, 0x1
    slti $at, $a2, 0xB
    sw $zero, 0x8($v1)
    addiu $v1, $v1, 0x4
    addiu $a1, $a1, 0x1
    bne $at, $zero, 1b
     sb $zero, 0x33($a1)
    move $a2, $zero
    move $a1, $v0
2:
    sb $a2, 0x3F($a1)
    addiu $a2, $a2, 0x1
    slti $at, $a2, 0x3
    bne $at, $zero, 2b
     addiu $a1, $a1, 0x1
    li $v1, -0x1
    sb $v1, 0x42($v0)
    li $a2, 0x4
    addiu $a1, $v0, 0x4
    li $a0, 0xC
3:
    addiu $a2, $a2, 0x4
    sb $v1, 0x40($a1)
    sb $v1, 0x41($a1)
    sb $v1, 0x42($a1)
    addiu $a1, $a1, 0x4
    bne $a2, $a0, 3b
     sb $v1, 0x3B($a1)
    lui $s7, %hi(new_game_race_times)
    lui $s4, %hi(new_game_lap_times)
    lui $s1, %hi(new_game_speed_times)
    lui $s0, %hi(new_game_speed_times_course_9)
    sb $zero, 0x4B($s5)
    sb $zero, 0x4C($s5)
    sb $zero, 0x78D7($s5)
    addiu $s0, $s0, %lo(new_game_speed_times_course_9)
    addiu $s1, $s1, %lo(new_game_speed_times)
    addiu $s4, $s4, %lo(new_game_lap_times)
    addiu $s7, $s7, %lo(new_game_race_times)
    move $t3, $zero
    move $s6, $v0
    move $fp, $v0
    move $ra, $v0
    move $s3, $v0
    sw $v0, 0x30($sp)
    li $s2, 0xF
    li $t5, 0x9
    li $t4, 0x10
4:
    lui $t0, %hi(new_game_shot_counts)
    lui $t2, %hi(new_game_points)
    addiu $t2, $t2, %lo(new_game_points)
    addiu $t0, $t0, %lo(new_game_shot_counts)
    move $a2, $zero
    move $a0, $s6
    move $a3, $zero
    move $a1, $s7
    move $v0, $fp
    move $t1, $ra
5:
    lb $t7, 0x1($a1)
    lb $t8, 0x2($a1)
    lb $t6, 0x0($a1)
    sb $t7, 0x4F($a0)
    sll $t9, $t8, 8
    sh $t9, 0x50($a0)
    sb $t6, 0x4E($a0)
    sb $t4, 0x77FB($v0)
    addu $t7, $t4, $a2
    bne $t3, $t5, 6f
     sb $t7, 0x77FB($v0)
    addu $v1, $s0, $a3
    lb $t6, 0x2($v1)
    lb $t8, 0x0($v1)
    lb $t9, 0x1($v1)
    sll $t7, $t6, 8
    sh $t7, 0x158($a0)
    sb $t8, 0x156($a0)
    b 7f
     sb $t9, 0x157($a0)
6:
    andi $t9, $t3, 0x1
    multu $t9, $s2
    addu $t8, $s1, $a3
    mflo $t6
    addu $v1, $t8, $t6
    lb $t8, 0x2($v1)
    lb $t7, 0x0($v1)
    lb $t9, 0x1($v1)
    sll $t6, $t8, 8
    sh $t6, 0x158($a0)
    sb $t7, 0x156($a0)
    sb $t9, 0x157($a0)
7:
    sb $t4, 0x78A0($v0)
    addu $t9, $t4, $a2
    bne $t3, $t5, 8f
     sb $t9, 0x78A0($v0)
    lbu $t8, 0x0($t0)
    b 9f
     sb $t8, 0x7832($v0)
8:
    lbu $t6, 0x5($t0)
    nop
    sb $t6, 0x7832($v0)
9:
    lhu $t7, 0x0($t2)
    sb $a2, 0x7869($v0)
    sh $t7, 0x7756($t1)
    sb $a2, 0x77C4($v0)
    addiu $a2, $a2, 0x1
    slti $at, $a2, 0x5
    addiu $a0, $a0, 0x4
    addiu $a3, $a3, 0x3
    addiu $a1, $a1, 0x3
    addiu $v0, $v0, 0x1
    addiu $t0, $t0, 0x1
    addiu $t1, $t1, 0x2
    bne $at, $zero, 5b
     addiu $t2, $t2, 0x2
    lb $t9, 0x0($s4)
    lb $t8, 0x1($s4)
    lb $t6, 0x2($s4)
    addiu $t3, $t3, 0x1
    slti $at, $t3, 0xB
    addiu $s6, $s6, 0x14
    addiu $s7, $s7, 0xF
    addiu $fp, $fp, 0x5
    addiu $ra, $ra, 0xA
    addiu $s3, $s3, 0x4
    addiu $s4, $s4, 0x3
    sb $t9, 0x126($s3)
    sb $t8, 0x127($s3)
    bne $at, $zero, 4b
     sh $t6, 0x128($s3)
    lw $a0, 0x30($sp)
    sh $zero, 0x232($s5)
    sh $zero, 0x236($s5)
    sh $zero, 0x23A($s5)
    sh $zero, 0x23E($s5)
    sh $zero, 0x242($s5)
    sh $zero, 0x246($s5)
    sh $zero, 0x24A($s5)
    sh $zero, 0x24E($s5)
    sh $zero, 0x252($s5)
    move $a2, $zero
    move $a1, $a0
10:
    addiu $a2, $a2, 0x1
    slti $at, $a2, 0x20
    addiu $a1, $a1, 0x1
    bne $at, $zero, 10b
     sb $zero, 0x78D7($a1)
    lui $t7, %hi(title_code_entered)
    lbu $t7, %lo(title_code_entered)($t7)
    li $at, 0x1
    bne $t7, $at, 13f
     move $a2, $zero
    move $a1, $a0
    li $v1, 0x1
11:
    addiu $a2, $a2, 0x1
    slti $at, $a2, 0xB
    sb $v1, 0x34($a1)
    bne $at, $zero, 11b
     addiu $a1, $a1, 0x1
    move $a1, $a0
    lui $a0, %hi(board_column_voices)
    lui $v0, %hi(all_boards)
    addiu $v0, $v0, %lo(all_boards)
    addiu $a0, $a0, %lo(board_column_voices)
12:
    lb $t9, 0x0($v0)
    lb $t8, 0x1($v0)
    lb $t6, 0x2($v0)
    lb $t7, 0x3($v0)
    addiu $v0, $v0, 0x4
    addiu $a1, $a1, 0x4
    sb $t9, 0x3B($a1)
    sb $t8, 0x3C($a1)
    sb $t6, 0x3D($a1)
    bne $v0, $a0, 12b
     sb $t7, 0x3E($a1)
    li $t9, 0x3
    li $t8, 0x3F
    sb $v1, 0x4B($s5)
    sb $t9, 0x4C($s5)
    sb $t8, 0x78D7($s5)
13:
    lw $ra, 0x2C($sp)
    lw $s0, 0x8($sp)
    lw $s1, 0xC($sp)
    lw $s2, 0x10($sp)
    lw $s3, 0x14($sp)
    lw $s4, 0x18($sp)
    lw $s5, 0x1C($sp)
    lw $s6, 0x20($sp)
    lw $s7, 0x24($sp)
    lw $fp, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40
