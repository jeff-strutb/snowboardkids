# After the goal: whether the result is a good one, its place in the records,
# the panel for the kind of race, and the wait until it is left.

.set noreorder
.set noat
.set nomacro

# @routine 80076054 ResultJudge
# WHAT IT DOES: Judges the race: whether a player won, or the result has a
#   place in the records.
# HOW: In a battle the player on place 0 counts, the last of them if there are
#   more. Else the result is held against the five on record; a skill game not
#   finished has no place. With a good one the winner's song starts.
# Entry: nothing. Exit: nothing.
.section .text.ResultJudge, "ax", @progbits
.globl ResultJudge
ResultJudge:
    lui $at, %hi(last_course_won)
    sb $zero, %lo(last_course_won)($at)
    lui $at, %hi(draw_wait_length)
    lui $t1, %hi(result_player)
    lui $t2, %hi(result_best)
    sb $zero, %lo(draw_wait_length)($at)
    addiu $t2, $t2, %lo(result_best)
    addiu $t1, $t1, %lo(result_player)
    sb $zero, 0x0($t1)
    sb $zero, 0x0($t2)
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    addiu $sp, $sp, -0x18
    beq $v0, $zero, 1f
     sw $ra, 0x14($sp)
    li $t3, 0x1
    beq $v0, $t3, 9f
     li $at, 0x2
    beq $v0, $at, 5f
     lui $v1, %hi(clock_up)
    b 24f
     nop
1:
    lui $v1, %hi(player_count)
    lbu $v1, %lo(player_count)($v1)
    li $v0, 0x1
    lui $at, %hi(result_kind)
    sb $v0, %lo(result_kind)($at)
    blez $v1, 4f
     move $a0, $zero
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
2:
    lb $t6, 0x509($v0)
    addiu $t7, $a0, 0x1
    bne $t6, $zero, 3f
     nop
    sb $t7, 0x0($t1)
3:
    addiu $a0, $a0, 0x1
    slt $at, $a0, $v1
    bne $at, $zero, 2b
     addiu $v0, $v0, 0x60C
4:
    b 24f
     nop
5:
    addiu $v1, $v1, %lo(clock_up)
    lb $t9, 0x1($v1)
    li $a3, 0x6400
    multu $t9, $a3
    lb $t6, 0x0($v1)
    lui $t0, 0x17                        # 0x00177000
    ori $t0, $t0, 0x7000
    lh $t8, 0x2($v1)
    lui $t9, %hi(course)
    lh $t9, %lo(course)($t9)
    move $a1, $zero
    li $a0, 0x14
    mflo $t4
    addu $t5, $t8, $t4
    sll $t8, $t9, 2
    multu $t6, $t0
    lui $t4, %hi(save_records)
    addu $t8, $t8, $t9
    sll $t8, $t8, 2
    addiu $t4, $t4, %lo(save_records)
    addu $v0, $t8, $t4
    mflo $t7
    addu $a2, $t5, $t7
    nop
6:
    lb $t6, 0x4E($v0)
    lb $t8, 0x4F($v0)
    multu $t6, $t0
    lh $t7, 0x50($v0)
    mflo $t5
    addu $t9, $t5, $t7
    nop
    multu $t8, $a3
    mflo $t4
    addu $v1, $t9, $t4
    slt $at, $a2, $v1
    bne $at, $zero, 7f
     slti $at, $a1, 0x14
    addiu $a1, $a1, 0x4
    bne $a1, $a0, 6b
     addiu $v0, $v0, 0x4
    slti $at, $a1, 0x14
7:
    beq $at, $zero, 8f
     li $t6, 0x2
    li $v0, 0x1
    lui $at, %hi(result_kind)
    sb $v0, %lo(result_kind)($at)
    bne $a1, $zero, 24f
     sb $v0, 0x0($t1)
    b 24f
     sb $t3, 0x0($t2)
8:
    lui $at, %hi(result_kind)
    b 24f
     sb $t6, %lo(result_kind)($at)
9:
    lui $v0, %hi(skill_game)
    lbu $v0, %lo(skill_game)($v0)
    lui $v1, %hi(clock_up)
    beq $v0, $zero, 19f
     addiu $v1, $v1, %lo(clock_up)
    beq $v0, $t3, 14f
     move $a0, $zero
    li $at, 0x2
    bne $v0, $at, 24f
     move $a0, $zero
    lui $t5, %hi(course)
    lh $t5, %lo(course)($t5)
    lui $t8, %hi(save_records)
    sll $t7, $t5, 2
    lui $v1, %hi(riders+0x2C0)
    addu $t7, $t7, $t5
    sll $t7, $t7, 1
    addiu $t8, $t8, %lo(save_records)
    lh $v1, %lo(riders+0x2C0)($v1)
    addu $v0, $t7, $t8
10:
    lhu $t9, 0x7756($v0)
    nop
    slt $at, $t9, $v1
    bne $at, $zero, 11f
     nop
    addiu $a0, $a0, 0x1
    slti $at, $a0, 0x5
    bne $at, $zero, 10b
     addiu $v0, $v0, 0x2
11:
    lui $t4, %hi(time_up)
    lbu $t4, %lo(time_up)($t4)
    li $v0, 0x1
    beq $t4, $zero, 12f
     li $t6, 0x2
    li $a0, 0x5
12:
    slti $at, $a0, 0x5
    beq $at, $zero, 13f
     lui $at, %hi(result_kind)
    sb $v0, %lo(result_kind)($at)
    b 24f
     sb $v0, 0x0($t1)
13:
    lui $at, %hi(result_kind)
    b 24f
     sb $t6, %lo(result_kind)($at)
14:
    lui $t5, %hi(course)
    lh $t5, %lo(course)($t5)
    lui $t8, %hi(save_records)
    lui $v1, %hi(first_rider_targets_hit)
    sll $t7, $t5, 2
    addiu $t8, $t8, %lo(save_records)
    addu $t7, $t7, $t5
    lh $v1, %lo(first_rider_targets_hit)($v1)
    addu $v0, $t7, $t8
15:
    lbu $t9, 0x7832($v0)
    nop
    slt $at, $t9, $v1
    bne $at, $zero, 16f
     nop
    addiu $a0, $a0, 0x1
    slti $at, $a0, 0x5
    bne $at, $zero, 15b
     addiu $v0, $v0, 0x1
16:
    lui $t4, %hi(time_up)
    lbu $t4, %lo(time_up)($t4)
    li $v0, 0x1
    beq $t4, $zero, 17f
     li $t6, 0x2
    li $a0, 0x5
17:
    slti $at, $a0, 0x5
    beq $at, $zero, 18f
     lui $at, %hi(result_kind)
    sb $v0, %lo(result_kind)($at)
    b 24f
     sb $v0, 0x0($t1)
18:
    lui $at, %hi(result_kind)
    b 24f
     sb $t6, %lo(result_kind)($at)
19:
    lb $t7, 0x1($v1)
    li $a3, 0x6400
    multu $t7, $a3
    lb $t4, 0x0($v1)
    lui $t0, 0x17                        # 0x00177000
    ori $t0, $t0, 0x7000
    lh $t5, 0x2($v1)
    lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    move $a0, $zero
    mflo $t8
    addu $t9, $t5, $t8
    sll $t5, $t7, 2
    multu $t4, $t0
    lui $t8, %hi(save_records)
    addu $t5, $t5, $t7
    sll $t5, $t5, 2
    addiu $t8, $t8, %lo(save_records)
    addu $v0, $t5, $t8
    mflo $t6
    addu $a2, $t9, $t6
    nop
20:
    lb $t4, 0x156($v0)
    lb $t5, 0x157($v0)
    multu $t4, $t0
    lh $t6, 0x158($v0)
    mflo $t9
    addu $t7, $t9, $t6
    nop
    multu $t5, $a3
    mflo $t8
    addu $v1, $t7, $t8
    slt $at, $a2, $v1
    bne $at, $zero, 21f
     nop
    addiu $a0, $a0, 0x1
    slti $at, $a0, 0x5
    bne $at, $zero, 20b
     addiu $v0, $v0, 0x4
21:
    lui $t4, %hi(time_up)
    lbu $t4, %lo(time_up)($t4)
    li $v0, 0x1
    beq $t4, $zero, 22f
     li $t9, 0x2
    li $a0, 0x5
22:
    slti $at, $a0, 0x5
    beq $at, $zero, 23f
     lui $at, %hi(result_kind)
    sb $v0, %lo(result_kind)($at)
    b 24f
     sb $v0, 0x0($t1)
23:
    lui $at, %hi(result_kind)
    sb $t9, %lo(result_kind)($at)
24:
    lui $t5, %hi(current_task)
    lw $t5, %lo(current_task)($t5)
    li $t6, 0x3C
    lui $a0, %hi(ResultRecord)
    addiu $a0, $a0, %lo(ResultRecord)
    move $a1, $zero
    jal TaskSetStep
     sw $t6, 0x1C($t5)
    lui $t1, %hi(result_player)
    addiu $t1, $t1, %lo(result_player)
    lbu $t7, 0x0($t1)
    nop
    beq $t7, $zero, 26f
     nop
    jal SongPlay
     li $a0, 0x6
    lui $t8, %hi(player_count)
    lbu $t8, %lo(player_count)($t8)
    lui $t1, %hi(result_player)
    li $at, 0x1
    bne $t8, $at, 25f
     addiu $t1, $t1, %lo(result_player)
    lui $t4, %hi(menu_mode)
    lbu $t4, %lo(menu_mode)($t4)
    lui $a0, %hi(PlacePictureUpdate)
    bne $t4, $zero, 25f
     addiu $a0, $a0, %lo(PlacePictureUpdate)
    li $a1, 0x6
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0xA9
    lui $t1, %hi(result_player)
    addiu $t1, $t1, %lo(result_player)
25:
    lbu $a3, 0x0($t1)
    lui $a0, %hi(MenuSnowInit)
    addiu $a0, $a0, %lo(MenuSnowInit)
    li $a1, 0x5
    li $a2, 0x64
    jal ObjectMakeWithArg
     addiu $a3, $a3, -0x1
26:
    jal RaceFrameOutside
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80076490 ResultRecord
# WHAT IT DOES: Waits, then shows the result's panel and writes the result into
#   the records.
# HOW: It waits until every player has come to rest and at least a second went
#   by; after a good result also until the song has ended. The panel is told
#   the place. The records below move down one, the last falls out. A best time
#   takes its best lap along. A panel that cannot be made is tried again the
#   next frame. A battle against others counts who won, up to 99.
# Entry: nothing. Exit: nothing.
.section .text.ResultRecord, "ax", @progbits
.globl ResultRecord
ResultRecord:
    lui $at, %hi(last_course_won)
    lui $a0, %hi(player_count)
    lbu $a0, %lo(player_count)($a0)
    sb $zero, %lo(last_course_won)($at)
    addiu $sp, $sp, -0x28
    lui $at, %hi(draw_wait_length)
    sw $ra, 0x14($sp)
    sb $zero, %lo(draw_wait_length)($at)
    blez $a0, 3f
     li $a1, 0x1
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
    lui $a0, 0x800                       # 0x08000000
1:
    lw $t8, 0x2FC($v0)
    addiu $v0, $v0, 0x60C
    and $t9, $t8, $a0
    bne $t9, $zero, 2f
     sltu $at, $v0, $v1
    move $a1, $zero
2:
    bne $at, $zero, 1b
     nop
3:
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    lui $t6, %hi(result_player)
    lw $v1, 0x1C($v0)
    nop
    beq $v1, $zero, 4f
     addiu $t7, $v1, -0x1
    b 5f
     sw $t7, 0x1C($v0)
4:
    li $a1, 0x1
5:
    lbu $t6, %lo(result_player)($t6)
    nop
    beq $t6, $zero, 6f
     nop
    jal SongBusy
     sw $a1, 0x1C($sp)
    lw $a1, 0x1C($sp)
    beq $v0, $zero, 6f
     nop
    move $a1, $zero
6:
    lui $v0, %hi(result_player)
    lbu $v0, %lo(result_player)($v0)
    beq $a1, $zero, 71f
     nop
    bne $v0, $zero, 7f
     nop
    jal SongStop
     li $a0, 0x4
7:
    lui $ra, %hi(scene_signal)
    addiu $ra, $ra, %lo(scene_signal)
    lw $t8, 0x0($ra)
    lui $v0, %hi(menu_mode)
    ori $t9, $t8, 0x20
    sw $t9, 0x0($ra)
    lbu $v0, %lo(menu_mode)($v0)
    li $v1, 0x1
    beq $v0, $zero, 8f
     lui $t7, %hi(player_count)
    beq $v0, $v1, 33f
     li $at, 0x2
    beq $v0, $at, 22f
     lui $a0, %hi(LapScreenInit)
    lui $v0, %hi(result_player)
    lbu $v0, %lo(result_player)($v0)
    b 71f
     nop
8:
    lbu $t7, %lo(player_count)($t7)
    li $v1, 0x1
    bne $v1, $t7, 14f
     lui $a0, %hi(StandingsInit)
    lui $a0, %hi(PrizeScreenInit)
    addiu $a0, $a0, %lo(PrizeScreenInit)
    li $a1, 0x6
    jal ObjectMake
     li $a2, 0x64
    lui $ra, %hi(scene_signal)
    beq $v0, $zero, 21f
     addiu $ra, $ra, %lo(scene_signal)
    lui $a1, %hi(riders)
    addiu $a1, $a1, %lo(riders)
    lb $a2, 0x509($a1)
    li $at, 0x3
    beq $a2, $at, 11f
     lui $a0, %hi(save_records)
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    addiu $a0, $a0, %lo(save_records)
    addu $v1, $a0, $v0
    lbu $a3, 0x34($v1)
    addiu $t0, $a2, 0x1
    bne $a3, $zero, 9f
     sll $t8, $v0, 2
    addiu $t6, $a2, 0x1
    b 10f
     sb $t6, 0x34($v1)
9:
    slt $at, $t0, $a3
    beq $at, $zero, 10f
     nop
    sb $t0, 0x34($v1)
10:
    addu $v1, $a0, $t8
    lw $t9, 0x8($v1)
    lw $a3, 0x56C($a1)
    nop
    slt $at, $t9, $a3
    beq $at, $zero, 11f
     nop
    sw $a3, 0x8($v1)
11:
    lui $a0, %hi(save_records)
    bne $a2, $zero, 12f
     addiu $a0, $a0, %lo(save_records)
    lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    li $at, 0x8
    bne $t7, $at, 13f
     li $t6, 0x1
    lui $at, %hi(last_course_won)
    sb $t6, %lo(last_course_won)($at)
    lbu $t8, 0x78D7($a0)
    lbu $t7, 0x4B($a0)
    ori $t9, $t8, 0x1
    ori $t6, $t7, 0x1
    sb $t9, 0x78D7($a0)
    b 13f
     sb $t6, 0x4B($a0)
12:
    lw $t8, 0x0($ra)
    nop
    ori $t9, $t8, 0x20
    sw $t9, 0x0($ra)
13:
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    li $t7, 0xA
    lui $a0, %hi(ResultWait)
    addiu $a0, $a0, %lo(ResultWait)
    move $a1, $zero
    jal TaskSetStep
     sw $t7, 0x18($t6)
    b 21f
     nop
14:
    addiu $a0, $a0, %lo(StandingsInit)
    li $a1, 0x6
    jal ObjectMake
     li $a2, 0x64
    lui $ra, %hi(scene_signal)
    beq $v0, $zero, 21f
     addiu $ra, $ra, %lo(scene_signal)
    lui $v0, %hi(riders)
    lui $a0, %hi(frame_counter)
    addiu $a0, $a0, %lo(frame_counter)
    addiu $v0, $v0, %lo(riders)
    li $v1, 0x63
15:
    lb $t8, 0x509($v0)
    nop
    bne $t8, $zero, 16f
     nop
    lh $t9, 0x18($v0)
    nop
    addiu $t7, $t9, 0x1
    sh $t7, 0x18($v0)
    lh $t6, 0x18($v0)
    nop
    slti $at, $t6, 0x64
    bne $at, $zero, 16f
     nop
    sh $v1, 0x18($v0)
16:
    addiu $v0, $v0, 0x60C
    sltu $at, $v0, $a0
    bne $at, $zero, 15b
     nop
    lui $a0, %hi(player_count)
    lbu $a0, %lo(player_count)($a0)
    move $a1, $zero
    blez $a0, 19f
     lui $t8, %hi(riders)
    sll $t9, $a0, 2
    subu $t9, $t9, $a0
    sll $t9, $t9, 5
    addu $t9, $t9, $a0
    sll $t9, $t9, 2
    subu $t9, $t9, $a0
    sll $t9, $t9, 2
    addiu $v0, $t8, %lo(riders)
    addu $v1, $t9, $v0
17:
    lb $t7, 0x509($v0)
    addiu $v0, $v0, 0x60C
    bne $t7, $zero, 18f
     sltu $at, $v0, $v1
    li $a1, 0x1
18:
    bne $at, $zero, 17b
     nop
19:
    bne $a1, $zero, 20f
     li $t8, 0xA
    lw $t6, 0x0($ra)
    nop
    ori $t9, $t6, 0x20
    sw $t9, 0x0($ra)
20:
    lui $t7, %hi(current_task)
    lw $t7, %lo(current_task)($t7)
    lui $a0, %hi(ResultWait)
    addiu $a0, $a0, %lo(ResultWait)
    move $a1, $zero
    jal TaskSetStep
     sw $t8, 0x18($t7)
21:
    lui $v0, %hi(result_player)
    lbu $v0, %lo(result_player)($v0)
    b 71f
     nop
22:
    addiu $a0, $a0, %lo(LapScreenInit)
    li $a1, 0x6
    jal ObjectMake
     li $a2, 0x64
    lui $ra, %hi(scene_signal)
    beq $v0, $zero, 32f
     addiu $ra, $ra, %lo(scene_signal)
    lui $t5, %hi(clock_up)
    addiu $t5, $t5, %lo(clock_up)
    lb $t9, 0x1($t5)
    li $a2, 0x6400
    multu $t9, $a2
    lb $t9, 0x0($t5)
    lui $a3, 0x17                        # 0x00177000
    ori $a3, $a3, 0x7000
    lh $t6, 0x2($t5)
    move $t2, $zero
    move $t4, $zero
    li $t0, 0x5
    mflo $t8
    addu $t7, $t6, $t8
    lui $t8, %hi(course)
    multu $t9, $a3
    lh $t8, %lo(course)($t8)
    nop
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    mflo $t6
    addu $a1, $t7, $t6
    lui $t7, %hi(save_records)
    addiu $t7, $t7, %lo(save_records)
    addu $v1, $t9, $t7
23:
    lb $t6, 0x4E($v1)
    lh $t9, 0x50($v1)
    multu $t6, $a3
    lb $t6, 0x4F($v1)
    addiu $v1, $v1, 0x4
    mflo $t8
    addu $t7, $t8, $t9
    nop
    multu $t6, $a2
    mflo $t8
    addu $a0, $t7, $t8
    slt $at, $a1, $a0
    bne $at, $zero, 24f
     slti $at, $t2, 0x5
    addiu $t2, $t2, 0x1
    bne $t2, $t0, 23b
     addiu $t4, $t4, 0x4
    slti $at, $t2, 0x5
24:
    beq $at, $zero, 29f
     sh $t2, 0x10($v0)
    slti $at, $t2, 0x4
    beq $at, $zero, 28f
     li $a1, 0x3
    li $t9, 0x4
    subu $a3, $t9, $t2
    andi $t6, $a3, 0x3
    subu $a3, $zero, $t6
    beq $a3, $zero, 26f
     addiu $a2, $a3, 0x3
    lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    sll $t9, $a1, 2
    sll $t8, $t7, 2
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $t6, $t8, $t9
    lui $t8, %hi(save_records)
    addiu $t8, $t8, %lo(save_records)
    addu $t3, $t6, $t8
    sll $t9, $t7, 2
    addu $t9, $t9, $t7
    addu $t6, $t9, $a1
    addu $v0, $t6, $t8
    addiu $a0, $t3, 0x52
    addiu $v1, $t3, 0x4E
25:
    lwl $at, 0x0($v1)
    lwr $at, 0x3($v1)
    addiu $a1, $a1, -0x1
    swl $at, 0x0($a0)
    swr $at, 0x3($a0)
    lbu $t6, 0x77FB($v0)
    addiu $a0, $a0, -0x4
    addiu $v1, $v1, -0x4
    addiu $v0, $v0, -0x1
    bne $a2, $a1, 25b
     sb $t6, 0x77FD($v0)
    addiu $t8, $a1, 0x1
    beq $t8, $t2, 28f
26:
     lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    sll $t6, $a1, 2
    sll $t9, $t7, 2
    addu $t9, $t9, $t7
    sll $t9, $t9, 2
    addu $t8, $t9, $t6
    lui $t9, %hi(save_records)
    addiu $t9, $t9, %lo(save_records)
    addu $t3, $t8, $t9
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    addu $t8, $t6, $a1
    addu $v0, $t8, $t9
    addiu $a0, $t3, 0x52
    addiu $v1, $t3, 0x4E
    addiu $a2, $t3, 0x4A
    addiu $a3, $t3, 0x46
    addiu $t0, $t3, 0x42
    addiu $t1, $t2, -0x1
27:
    lwl $at, 0x0($v1)
    lwr $at, 0x3($v1)
    addiu $a1, $a1, -0x4
    swl $at, 0x0($a0)
    swr $at, 0x3($a0)
    lbu $t8, 0x77FB($v0)
    addiu $a0, $a0, -0x10
    sb $t8, 0x77FC($v0)
    lwl $at, 0x0($a2)
    lwr $at, 0x3($a2)
    addiu $v1, $v1, -0x10
    swl $at, 0x10($v1)
    swr $at, 0x13($v1)
    lbu $t6, 0x77FA($v0)
    addiu $v0, $v0, -0x4
    sb $t6, 0x77FF($v0)
    lwl $at, 0x0($a3)
    lwr $at, 0x3($a3)
    addiu $a2, $a2, -0x10
    swl $at, 0x10($a2)
    swr $at, 0x13($a2)
    lbu $t7, 0x77FD($v0)
    addiu $a3, $a3, -0x10
    sb $t7, 0x77FE($v0)
    lwl $at, 0x0($t0)
    lwr $at, 0x3($t0)
    addiu $t0, $t0, -0x10
    swl $at, 0x10($a3)
    swr $at, 0x13($a3)
    lbu $t9, 0x77FC($v0)
    bne $a1, $t1, 27b
     sb $t9, 0x77FD($v0)
28:
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    lui $a0, %hi(save_records)
    sll $t7, $v0, 2
    addu $t7, $t7, $v0
    addiu $a0, $a0, %lo(save_records)
    sll $t7, $t7, 2
    lw $at, 0x0($t5)
    addu $t6, $a0, $t7
    addu $t8, $t6, $t4
    lui $a1, %hi(riders)
    swl $at, 0x4E($t8)
    addiu $a1, $a1, %lo(riders)
    swr $at, 0x51($t8)
    lbu $t6, 0x11($a1)
    lbu $t8, 0x10($a1)
    sll $t9, $t6, 3
    sll $t6, $v0, 2
    addu $t6, $t6, $v0
    addu $t7, $t9, $t8
    addu $t9, $a0, $t6
    addu $t8, $t9, $t2
    bne $t4, $zero, 29f
     sb $t7, 0x77FB($t8)
    lui $t7, %hi(lap_time)
    addiu $t7, $t7, %lo(lap_time)
    lw $at, 0x0($t7)
    sll $t6, $v0, 2
    addu $t9, $a0, $t6
    swl $at, 0x12A($t9)
    swr $at, 0x12D($t9)
29:
    slti $at, $t4, 0x14
    beq $at, $zero, 30f
     lui $a0, %hi(ResultWait)
    li $t8, 0x1
    lui $at, %hi(result_kind)
    b 31f
     sb $t8, %lo(result_kind)($at)
30:
    li $t9, 0x2
    lui $at, %hi(result_kind)
    sb $t9, %lo(result_kind)($at)
    lw $t7, 0x0($ra)
    nop
    ori $t6, $t7, 0x20
    sw $t6, 0x0($ra)
31:
    lui $t9, %hi(current_task)
    lw $t9, %lo(current_task)($t9)
    li $t8, 0xA
    addiu $a0, $a0, %lo(ResultWait)
    move $a1, $zero
    jal TaskSetStep
     sw $t8, 0x18($t9)
32:
    lui $v0, %hi(result_player)
    lbu $v0, %lo(result_player)($v0)
    b 71f
     nop
33:
    lui $v0, %hi(skill_game)
    lbu $v0, %lo(skill_game)($v0)
    lui $a0, %hi(FanScreenInit)
    beq $v0, $zero, 59f
     addiu $a0, $a0, %lo(FanScreenInit)
    beq $v0, $v1, 47f
     lui $a0, %hi(HitScreenInit)
    li $at, 0x2
    beq $v0, $at, 34f
     lui $a0, %hi(TrickScreenInit)
    lui $v0, %hi(result_player)
    lbu $v0, %lo(result_player)($v0)
    b 71f
     nop
34:
    addiu $a0, $a0, %lo(TrickScreenInit)
    li $a1, 0x6
    jal ObjectMake
     li $a2, 0x64
    lui $ra, %hi(scene_signal)
    beq $v0, $zero, 46f
     addiu $ra, $ra, %lo(scene_signal)
    lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    lui $t8, %hi(save_records)
    sll $t6, $t7, 2
    lui $a0, %hi(riders+0x2C0)
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    addiu $t8, $t8, %lo(save_records)
    lh $a0, %lo(riders+0x2C0)($a0)
    addu $v1, $t6, $t8
    move $t2, $zero
35:
    lhu $t9, 0x7756($v1)
    nop
    slt $at, $t9, $a0
    bne $at, $zero, 36f
     nop
    addiu $t2, $t2, 0x1
    slti $at, $t2, 0x5
    bne $at, $zero, 35b
     addiu $v1, $v1, 0x2
36:
    lui $t7, %hi(time_up)
    lbu $t7, %lo(time_up)($t7)
    li $a1, 0x3
    beq $t7, $zero, 37f
     slti $at, $t2, 0x5
    li $t2, 0x5
    slti $at, $t2, 0x5
37:
    beq $at, $zero, 42f
     sh $t2, 0x10($v0)
    slti $at, $t2, 0x4
    beq $at, $zero, 41f
     sll $a2, $t2, 1
    li $t6, 0x4
    subu $a3, $t6, $t2
    andi $t8, $a3, 0x3
    subu $a3, $zero, $t8
    beq $a3, $zero, 39f
     addiu $a0, $a3, 0x3
    lui $t9, %hi(course)
    lh $t9, %lo(course)($t9)
    lui $t8, %hi(save_records)
    sll $t7, $t9, 2
    addu $t7, $t7, $t9
    addu $t6, $t7, $a1
    sll $t7, $t9, 2
    addiu $t8, $t8, %lo(save_records)
    addu $t7, $t7, $t9
    addu $v0, $t6, $t8
    sll $t6, $a1, 1
    sll $t7, $t7, 1
    lui $t9, %hi(save_records)
    addiu $t9, $t9, %lo(save_records)
    addu $t8, $t7, $t6
    addu $v1, $t8, $t9
38:
    lhu $t7, 0x7756($v1)
    addiu $a1, $a1, -0x1
    sh $t7, 0x7758($v1)
    lbu $t6, 0x77C4($v0)
    addiu $v0, $v0, -0x1
    addiu $v1, $v1, -0x2
    bne $a0, $a1, 38b
     sb $t6, 0x77C6($v0)
    addiu $t8, $a1, 0x1
    beq $t8, $t2, 41f
39:
     lui $t9, %hi(course)
    lh $t9, %lo(course)($t9)
    lui $t8, %hi(save_records)
    sll $t7, $t9, 2
    addu $t7, $t7, $t9
    addu $t6, $t7, $a1
    addiu $t8, $t8, %lo(save_records)
    sll $t7, $t9, 2
    addu $v0, $t6, $t8
    addu $t7, $t7, $t9
    sll $t7, $t7, 1
    sll $t6, $a1, 1
    addu $t9, $t7, $t6
    addu $v1, $t9, $t8
    addiu $t1, $t2, -0x1
40:
    lhu $t7, 0x7756($v1)
    addiu $a1, $a1, -0x4
    sh $t7, 0x7758($v1)
    lbu $t6, 0x77C4($v0)
    addiu $v0, $v0, -0x4
    sb $t6, 0x77C9($v0)
    lhu $t9, 0x7754($v1)
    addiu $v1, $v1, -0x8
    sh $t9, 0x775E($v1)
    lbu $t8, 0x77C7($v0)
    nop
    sb $t8, 0x77C8($v0)
    lhu $t7, 0x775A($v1)
    nop
    sh $t7, 0x775C($v1)
    lbu $t6, 0x77C6($v0)
    nop
    sb $t6, 0x77C7($v0)
    lhu $t9, 0x7758($v1)
    nop
    sh $t9, 0x775A($v1)
    lbu $t8, 0x77C5($v0)
    bne $a1, $t1, 40b
     sb $t8, 0x77C6($v0)
41:
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    lui $a0, %hi(save_records)
    sll $t6, $v0, 2
    lui $a1, %hi(riders)
    addu $t6, $t6, $v0
    addiu $a1, $a1, %lo(riders)
    addiu $a0, $a0, %lo(save_records)
    sll $t6, $t6, 1
    lh $t7, 0x2C0($a1)
    addu $t9, $a0, $t6
    addu $t8, $t9, $a2
    sh $t7, 0x7756($t8)
    lbu $t6, 0x11($a1)
    lbu $t7, 0x10($a1)
    sll $t9, $t6, 3
    sll $t6, $v0, 2
    addu $t6, $t6, $v0
    addu $t8, $t9, $t7
    addu $t9, $a0, $t6
    addu $t7, $t9, $t2
    sb $t8, 0x77C4($t7)
42:
    lui $a1, %hi(riders)
    addiu $a1, $a1, %lo(riders)
    lh $t6, 0x2C0($a1)
    lui $a0, %hi(save_records)
    slti $at, $t6, 0x7D0
    bne $at, $zero, 43f
     addiu $a0, $a0, %lo(save_records)
    lbu $t9, 0x78D7($a0)
    nop
    ori $t8, $t9, 0x2
    sb $t8, 0x78D7($a0)
43:
    slti $at, $t2, 0x5
    beq $at, $zero, 44f
     lui $a0, %hi(ResultWait)
    li $t7, 0x1
    lui $at, %hi(result_kind)
    b 45f
     sb $t7, %lo(result_kind)($at)
44:
    li $t6, 0x2
    lui $at, %hi(result_kind)
    sb $t6, %lo(result_kind)($at)
    lw $t9, 0x0($ra)
    nop
    ori $t8, $t9, 0x20
    sw $t8, 0x0($ra)
45:
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    li $t7, 0xA
    addiu $a0, $a0, %lo(ResultWait)
    move $a1, $zero
    jal TaskSetStep
     sw $t7, 0x18($t6)
46:
    lui $v0, %hi(result_player)
    lbu $v0, %lo(result_player)($v0)
    b 71f
     nop
47:
    addiu $a0, $a0, %lo(HitScreenInit)
    li $a1, 0x6
    jal ObjectMake
     li $a2, 0x64
    lui $ra, %hi(scene_signal)
    beq $v0, $zero, 58f
     addiu $ra, $ra, %lo(scene_signal)
    lui $t9, %hi(course)
    lh $t9, %lo(course)($t9)
    lui $t7, %hi(save_records)
    lui $a0, %hi(first_rider_targets_hit)
    sll $t8, $t9, 2
    addiu $t7, $t7, %lo(save_records)
    addu $t8, $t8, $t9
    lh $a0, %lo(first_rider_targets_hit)($a0)
    addu $v1, $t8, $t7
    move $t2, $zero
48:
    lbu $t6, 0x7832($v1)
    nop
    slt $at, $t6, $a0
    bne $at, $zero, 49f
     nop
    addiu $t2, $t2, 0x1
    slti $at, $t2, 0x5
    bne $at, $zero, 48b
     addiu $v1, $v1, 0x1
49:
    lui $t9, %hi(time_up)
    lbu $t9, %lo(time_up)($t9)
    lui $a0, %hi(save_records)
    beq $t9, $zero, 50f
     addiu $a0, $a0, %lo(save_records)
    li $t2, 0x5
50:
    slti $at, $t2, 0x5
    beq $at, $zero, 55f
     sh $t2, 0x10($v0)
    slti $at, $t2, 0x4
    beq $at, $zero, 54f
     li $a1, 0x3
    li $t8, 0x4
    subu $a3, $t8, $t2
    andi $t7, $a3, 0x3
    subu $a3, $zero, $t7
    beq $a3, $zero, 52f
     addiu $v1, $a3, 0x3
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $t7, %hi(save_records)
    sll $t9, $t6, 2
    addu $t9, $t9, $t6
    addu $t8, $t9, $a1
    addiu $t7, $t7, %lo(save_records)
    addu $v0, $t8, $t7
51:
    lbu $t6, 0x7832($v0)
    lbu $t9, 0x7869($v0)
    addiu $a1, $a1, -0x1
    addiu $v0, $v0, -0x1
    sb $t6, 0x7834($v0)
    bne $v1, $a1, 51b
     sb $t9, 0x786B($v0)
    addiu $t8, $a1, 0x1
    beq $t8, $t2, 54f
52:
     lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    lui $t8, %hi(save_records)
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    addu $t9, $t6, $a1
    addiu $t8, $t8, %lo(save_records)
    addu $v0, $t9, $t8
    addiu $t1, $t2, -0x1
53:
    lbu $t9, 0x7831($v0)
    lbu $t8, 0x7868($v0)
    lbu $t7, 0x7832($v0)
    lbu $t6, 0x7869($v0)
    sb $t9, 0x7832($v0)
    sb $t8, 0x7869($v0)
    sb $t7, 0x7833($v0)
    sb $t6, 0x786A($v0)
    lbu $t6, 0x7867($v0)
    lbu $t7, 0x7830($v0)
    lbu $t8, 0x7866($v0)
    lbu $t9, 0x782F($v0)
    addiu $a1, $a1, -0x4
    addiu $v0, $v0, -0x4
    sb $t6, 0x786C($v0)
    sb $t7, 0x7835($v0)
    sb $t8, 0x786B($v0)
    bne $a1, $t1, 53b
     sb $t9, 0x7834($v0)
54:
    lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    lui $a1, %hi(riders)
    sll $t6, $t7, 2
    addiu $a1, $a1, %lo(riders)
    addu $t6, $t6, $t7
    addu $t9, $a0, $t6
    lh $t8, 0x574($a1)
    lbu $t7, 0x11($a1)
    addu $v1, $t9, $t2
    lbu $t9, 0x10($a1)
    sb $t8, 0x7832($v1)
    sll $t6, $t7, 3
    addu $t8, $t6, $t9
    sb $t8, 0x7869($v1)
55:
    slti $at, $t2, 0x5
    beq $at, $zero, 56f
     lui $a0, %hi(ResultWait)
    li $t7, 0x1
    lui $at, %hi(result_kind)
    b 57f
     sb $t7, %lo(result_kind)($at)
56:
    li $t6, 0x2
    lui $at, %hi(result_kind)
    sb $t6, %lo(result_kind)($at)
    lw $t9, 0x0($ra)
    nop
    ori $t8, $t9, 0x20
    sw $t8, 0x0($ra)
57:
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    li $t7, 0xA
    addiu $a0, $a0, %lo(ResultWait)
    move $a1, $zero
    jal TaskSetStep
     sw $t7, 0x18($t6)
58:
    lui $v0, %hi(result_player)
    lbu $v0, %lo(result_player)($v0)
    b 71f
     nop
59:
    li $a1, 0x6
    jal ObjectMake
     li $a2, 0x64
    lui $ra, %hi(scene_signal)
    beq $v0, $zero, 70f
     addiu $ra, $ra, %lo(scene_signal)
    lui $t5, %hi(clock_up)
    addiu $t5, $t5, %lo(clock_up)
    lb $t8, 0x1($t5)
    li $a2, 0x6400
    multu $t8, $a2
    lb $t8, 0x0($t5)
    lui $a3, 0x17                        # 0x00177000
    ori $a3, $a3, 0x7000
    lh $t9, 0x2($t5)
    move $t2, $zero
    mflo $t7
    addu $t6, $t9, $t7
    lui $t7, %hi(course)
    multu $t8, $a3
    lh $t7, %lo(course)($t7)
    nop
    sll $t8, $t7, 2
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    mflo $t9
    addu $a1, $t6, $t9
    lui $t6, %hi(save_records)
    addiu $t6, $t6, %lo(save_records)
    addu $v1, $t8, $t6
60:
    lb $t9, 0x156($v1)
    lh $t8, 0x158($v1)
    multu $t9, $a3
    lb $t9, 0x157($v1)
    mflo $t7
    addu $t6, $t7, $t8
    nop
    multu $t9, $a2
    mflo $t7
    addu $a0, $t6, $t7
    slt $at, $a1, $a0
    bne $at, $zero, 61f
     nop
    addiu $t2, $t2, 0x1
    slti $at, $t2, 0x5
    bne $at, $zero, 60b
     addiu $v1, $v1, 0x4
61:
    lui $t8, %hi(time_up)
    lbu $t8, %lo(time_up)($t8)
    li $a1, 0x3
    beq $t8, $zero, 62f
     slti $at, $t2, 0x5
    li $t2, 0x5
    slti $at, $t2, 0x5
62:
    beq $at, $zero, 67f
     sh $t2, 0x10($v0)
    slti $at, $t2, 0x4
    beq $at, $zero, 66f
     sll $t4, $t2, 2
    li $t9, 0x4
    subu $a3, $t9, $t2
    andi $t6, $a3, 0x3
    subu $a3, $zero, $t6
    beq $a3, $zero, 64f
     addiu $a2, $a3, 0x3
    lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    sll $t9, $a1, 2
    sll $t8, $t7, 2
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $t6, $t8, $t9
    lui $t8, %hi(save_records)
    addiu $t8, $t8, %lo(save_records)
    addu $t3, $t6, $t8
    sll $t9, $t7, 2
    lui $t8, %hi(save_records)
    addu $t9, $t9, $t7
    addu $t6, $t9, $a1
    addiu $t8, $t8, %lo(save_records)
    addu $v0, $t6, $t8
    addiu $a0, $t3, 0x15A
    addiu $v1, $t3, 0x156
63:
    lwl $at, 0x0($v1)
    lwr $at, 0x3($v1)
    addiu $a1, $a1, -0x1
    swl $at, 0x0($a0)
    swr $at, 0x3($a0)
    lbu $t6, 0x78A0($v0)
    addiu $v0, $v0, -0x1
    addiu $a0, $a0, -0x4
    addiu $v1, $v1, -0x4
    bne $a2, $a1, 63b
     sb $t6, 0x78A2($v0)
    addiu $t8, $a1, 0x1
    beq $t8, $t2, 66f
64:
     lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    sll $t6, $a1, 2
    sll $t9, $t7, 2
    addu $t9, $t9, $t7
    sll $t9, $t9, 2
    addu $t8, $t9, $t6
    lui $t9, %hi(save_records)
    addiu $t9, $t9, %lo(save_records)
    addu $t3, $t8, $t9
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    addu $t8, $t6, $a1
    addu $v0, $t8, $t9
    addiu $a0, $t3, 0x15A
    addiu $v1, $t3, 0x156
    addiu $a2, $t3, 0x152
    addiu $a3, $t3, 0x14E
    addiu $t0, $t3, 0x14A
    addiu $t1, $t2, -0x1
65:
    lwl $at, 0x0($v1)
    lwr $at, 0x3($v1)
    addiu $a1, $a1, -0x4
    swl $at, 0x0($a0)
    swr $at, 0x3($a0)
    lbu $t8, 0x78A0($v0)
    addiu $v0, $v0, -0x4
    sb $t8, 0x78A5($v0)
    lwl $at, 0x0($a2)
    lwr $at, 0x3($a2)
    addiu $a0, $a0, -0x10
    swl $at, 0x0($v1)
    swr $at, 0x3($v1)
    lbu $t6, 0x78A3($v0)
    addiu $v1, $v1, -0x10
    sb $t6, 0x78A4($v0)
    lwl $at, 0x0($a3)
    lwr $at, 0x3($a3)
    addiu $a2, $a2, -0x10
    swl $at, 0x10($a2)
    swr $at, 0x13($a2)
    lbu $t7, 0x78A2($v0)
    addiu $a3, $a3, -0x10
    sb $t7, 0x78A3($v0)
    lwl $at, 0x0($t0)
    lwr $at, 0x3($t0)
    addiu $t0, $t0, -0x10
    swl $at, 0x10($a3)
    swr $at, 0x13($a3)
    lbu $t9, 0x78A1($v0)
    bne $a1, $t1, 65b
     sb $t9, 0x78A2($v0)
66:
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    lui $a0, %hi(save_records)
    sll $t7, $v0, 2
    addu $t7, $t7, $v0
    addiu $a0, $a0, %lo(save_records)
    sll $t7, $t7, 2
    lw $at, 0x0($t5)
    addu $t6, $a0, $t7
    addu $t8, $t6, $t4
    lui $a1, %hi(riders)
    swl $at, 0x156($t8)
    addiu $a1, $a1, %lo(riders)
    swr $at, 0x159($t8)
    lbu $t6, 0x11($a1)
    lbu $t8, 0x10($a1)
    sll $t9, $t6, 3
    sll $t6, $v0, 2
    addu $t6, $t6, $v0
    addu $t7, $t9, $t8
    addu $t9, $a0, $t6
    addu $t8, $t9, $t2
    sb $t7, 0x78A0($t8)
67:
    slti $at, $t2, 0x5
    beq $at, $zero, 68f
     lui $a0, %hi(ResultWait)
    li $t6, 0x1
    lui $at, %hi(result_kind)
    b 69f
     sb $t6, %lo(result_kind)($at)
68:
    li $t9, 0x2
    lui $at, %hi(result_kind)
    sb $t9, %lo(result_kind)($at)
    lw $t7, 0x0($ra)
    nop
    ori $t8, $t7, 0x20
    sw $t8, 0x0($ra)
69:
    lui $t9, %hi(current_task)
    lw $t9, %lo(current_task)($t9)
    li $t6, 0xA
    addiu $a0, $a0, %lo(ResultWait)
    move $a1, $zero
    jal TaskSetStep
     sw $t6, 0x18($t9)
70:
    lui $v0, %hi(result_player)
    lbu $v0, %lo(result_player)($v0)
    nop
71:
    beq $v0, $zero, 72f
     lui $a0, %hi(MenuSnowInit)
    addiu $a0, $a0, %lo(MenuSnowInit)
    li $a1, 0x5
    li $a2, 0x64
    jal ObjectMakeWithArg
     addiu $a3, $v0, -0x1
72:
    jal RaceFrameOutside
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80077324 ResultWait
# WHAT IT DOES: Keeps the panel up until it has been left.
# HOW: When the winner's song has ended, the one of the panel starts. Bit 4 of
#   scene_signal says it was left; ten frames later the song fades and it goes
#   on.
# Entry: nothing. Exit: nothing.
.section .text.ResultWait, "ax", @progbits
.globl ResultWait
ResultWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SongBusy
     nop
    bne $v0, $zero, 1f
     nop
    jal SongPlay
     li $a0, 0x7
    lui $t7, %hi(current_task)
    lw $t7, %lo(current_task)($t7)
    li $t6, 0x3C
    lui $t8, %hi(scene_signal)
    sw $t6, 0x1C($t7)
    lw $t8, %lo(scene_signal)($t8)
    lui $at, %hi(scene_signal)
    ori $t9, $t8, 0x20
    sw $t9, %lo(scene_signal)($at)
1:
    lui $v0, %hi(result_player)
    lbu $v0, %lo(result_player)($v0)
    lui $a0, %hi(MenuSnowInit)
    beq $v0, $zero, 2f
     addiu $a0, $a0, %lo(MenuSnowInit)
    li $a1, 0x5
    li $a2, 0x64
    jal ObjectMakeWithArg
     addiu $a3, $v0, -0x1
2:
    jal RaceFrameOutside
     nop
    lui $t0, %hi(scene_signal)
    lw $t0, %lo(scene_signal)($t0)
    lui $v0, %hi(current_task)
    andi $t1, $t0, 0x10
    beq $t1, $zero, 3f
     lw $ra, 0x14($sp)
    lw $v0, %lo(current_task)($v0)
    lui $a0, %hi(ResultFadeOut)
    lw $t2, 0x18($v0)
    li $t5, 0x4
    addiu $t3, $t2, -0x1
    sw $t3, 0x18($v0)
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    addiu $a0, $a0, %lo(ResultFadeOut)
    lw $t4, 0x18($v0)
    move $a1, $zero
    bne $t4, $zero, 3f
     lw $ra, 0x14($sp)
    jal TaskSetStep
     sw $t5, 0x18($v0)
    jal SongStop
     li $a0, 0x14
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80077400 ResultFadeOut
# WHAT IT DOES: Darkens the screen and leaves the race.
# HOW: A time trial goes on to its replay. The run of a best time is first
#   given to BestRunKeep, which tells whether it could be kept.
# Entry: nothing. Exit: nothing.
.section .text.ResultFadeOut, "ax", @progbits
.globl ResultFadeOut
ResultFadeOut:
    lui $v0, %hi(result_player)
    lbu $v0, %lo(result_player)($v0)
    addiu $sp, $sp, -0x18
    lui $at, %hi(draw_wait_length)
    sw $ra, 0x14($sp)
    beq $v0, $zero, 1f
     sb $zero, %lo(draw_wait_length)($at)
    lui $a0, %hi(MenuSnowInit)
    addiu $a0, $a0, %lo(MenuSnowInit)
    li $a1, 0x5
    li $a2, 0x64
    jal ObjectMakeWithArg
     addiu $a3, $v0, -0x1
1:
    jal RaceFrameOutside
     nop
    lui $v1, %hi(screen_dark)
    lui $at, %hi(rumble_on)
    addiu $v1, $v1, %lo(screen_dark)
    sb $zero, %lo(rumble_on)($at)
    lh $t6, 0x0($v1)
    lui $a0, %hi(current_task)
    addiu $t7, $t6, 0x10
    sh $t7, 0x0($v1)
    lh $t8, 0x0($v1)
    addiu $a0, $a0, %lo(current_task)
    slti $at, $t8, 0xFF
    bne $at, $zero, 4f
     li $t9, 0xFF
    lw $v0, 0x0($a0)
    sh $t9, 0x0($v1)
    lw $t0, 0x18($v0)
    nop
    addiu $t1, $t0, -0x1
    sw $t1, 0x18($v0)
    lw $t2, 0x0($a0)
    nop
    lw $t3, 0x18($t2)
    nop
    bne $t3, $zero, 5f
     lw $ra, 0x14($sp)
    jal SoundsSilence
     nop
    lui $t4, %hi(menu_mode)
    lbu $t4, %lo(menu_mode)($t4)
    li $at, 0x2
    bne $t4, $at, 2f
     lui $a0, %hi(run_tape)
    lh $a0, %lo(run_tape)($a0)
    jal MemoryAddress
     nop
    lb $t5, 0x8($v0)
    lui $t6, %hi(result_best)
    beq $t5, $zero, 2f
     nop
    lb $t6, %lo(result_best)($t6)
    nop
    beq $t6, $zero, 2f
     nop
    jal BestRunKeep
     nop
    beq $v0, $zero, 2f
     li $t7, -0x1
    lui $at, %hi(result_best)
    sb $t7, %lo(result_best)($at)
2:
    lui $t8, %hi(menu_mode)
    lbu $t8, %lo(menu_mode)($t8)
    li $at, 0x2
    bne $t8, $at, 3f
     li $t9, 0x1
    lui $a0, %hi(ReplayInit)
    addiu $a0, $a0, %lo(ReplayInit)
    jal TaskSetStep
     move $a1, $zero
    b 5f
     lw $ra, 0x14($sp)
3:
    lui $at, %hi(drawing_off)
    lui $a0, %hi(RaceEnd)
    sb $t9, %lo(drawing_off)($at)
    addiu $a0, $a0, %lo(RaceEnd)
    jal TaskSetStep
     move $a1, $zero
4:
    lw $ra, 0x14($sp)
5:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
