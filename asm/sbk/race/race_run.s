# The race itself, frame by frame: the start's light, the pause and its three
# choices, and the end, with who won when the screen is split.

.set noreorder
.set noat
.set nomacro

# @routine 800747E8 RaceWaitStart
# WHAT IT DOES: Runs the race up to the start signal.
# HOW: Lightens the screen; when bit 0 of scene_signal is cleared it starts the
#   course's song and goes on to RaceRun.
# Entry: nothing. Exit: nothing.
.section .text.RaceWaitStart, "ax", @progbits
.globl RaceWaitStart
RaceWaitStart:
    lui $v1, %hi(screen_dark)
    addiu $v1, $v1, %lo(screen_dark)
    lh $v0, 0x0($v1)
    addiu $sp, $sp, -0x18
    beq $v0, $zero, 1f
     sw $ra, 0x14($sp)
    addiu $t6, $v0, -0x10
    sh $t6, 0x0($v1)
    lh $v0, 0x0($v1)
    nop
1:
    bgez $v0, 2f
     nop
    sh $zero, 0x0($v1)
2:
    jal RaceFrame
     nop
    lui $t7, %hi(scene_signal)
    lw $t7, %lo(scene_signal)($t7)
    lui $at, %hi(screen_fades_white)
    andi $t8, $t7, 0x1
    bne $t8, $zero, 3f
     lw $ra, 0x14($sp)
    jal SongPlayForCourse
     sb $zero, %lo(screen_fades_white)($at)
    lui $a0, %hi(RaceRun)
    addiu $a0, $a0, %lo(RaceRun)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80074864 RacePauseDraw
# WHAT IT DOES: Draws the pause's window: a heading and three lines.
# HOW: The chosen line has other colours.
# Entry: arg is not used. Exit: nothing.
.section .text.RacePauseDraw, "ax", @progbits
.globl RacePauseDraw
RacePauseDraw:
    addiu $sp, $sp, -0x28
    sw $a0, 0x28($sp)
    lui $a0, %hi(loaded_blocks+0x3E)
    sw $ra, 0x24($sp)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     sw $s0, 0x20($sp)
    li $a0, -0x14
    li $a1, -0x10
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x57
    lui $t6, %hi(pause_choice)
    lbu $t6, %lo(pause_choice)($t6)
    li $s0, 0x1A
    bne $t6, $zero, 1f
     lui $a0, %hi(loaded_blocks+0x3E)
    li $s0, 0x1B
1:
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    sw $s0, 0x10($sp)
    li $s0, 0x1A
    li $a0, -0x1C
    move $a1, $zero
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x58
    lui $t7, %hi(pause_choice)
    lbu $t7, %lo(pause_choice)($t7)
    li $at, 0x1
    bne $t7, $at, 2f
     lui $a0, %hi(loaded_blocks+0x3E)
    li $s0, 0x1B
2:
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    sw $s0, 0x10($sp)
    li $s0, 0x1A
    li $a0, -0x1C
    li $a1, 0xA
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x59
    lui $t8, %hi(pause_choice)
    lbu $t8, %lo(pause_choice)($t8)
    li $at, 0x2
    bne $t8, $at, 3f
     lui $a0, %hi(loaded_blocks+0x3E)
    li $s0, 0x1B
3:
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x1C
    li $a1, 0x14
    move $a2, $v0
    li $a3, 0x5A
    jal SpriteDrawRecoloured
     sw $s0, 0x10($sp)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80074960 RaceRun
# WHAT IT DOES: Runs the race and its pause.
# HOW: Any player still riding can pause it, and any can then choose. The frame
#   that pauses it does not look at the choice. At the goal it waits 60 frames
#   in RaceFindBest.
# Entry: nothing. Exit: nothing.
.section .text.RaceRun, "ax", @progbits
.globl RaceRun
RaceRun:
    addiu $sp, $sp, -0x38
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    move $s0, $zero
    blez $v0, 3f
     move $s1, $zero
    lui $s2, %hi(riders)
    lui $s6, %hi(buttons_pressed)
    lui $s4, %hi(race_paused)
    lui $s3, %hi(pause_choice)
    addiu $s3, $s3, %lo(pause_choice)
    addiu $s4, $s4, %lo(race_paused)
    addiu $s6, $s6, %lo(buttons_pressed)
    addiu $s2, $s2, %lo(riders)
1:
    lb $t6, 0x14($s2)
    nop
    bne $t6, $zero, 2f
     nop
    lbu $t7, 0x0($s4)
    sll $t8, $s1, 2
    bne $t7, $zero, 2f
     addu $t9, $s6, $t8
    lw $t0, 0x0($t9)
    li $t2, 0x1
    andi $t1, $t0, 0x1000
    beq $t1, $zero, 2f
     li $a0, 0x1
    sb $zero, 0x0($s3)
    sb $t2, 0x0($s4)
    li $s0, 0x1
    jal SoundPlay
     li $a1, 0x32
    jal RumbleFind
     move $a0, $zero
    jal RumbleFind
     li $a0, 0x1
    jal RumbleFind
     li $a0, 0x2
    jal RumbleFind
     li $a0, 0x3
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    nop
2:
    addiu $s1, $s1, 0x1
    slt $at, $s1, $v0
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x60C
3:
    lui $s4, %hi(race_paused)
    addiu $s4, $s4, %lo(race_paused)
    lbu $t3, 0x0($s4)
    lui $s3, %hi(pause_choice)
    lui $s6, %hi(buttons_pressed)
    addiu $s6, $s6, %lo(buttons_pressed)
    beq $t3, $zero, 13f
     addiu $s3, $s3, %lo(pause_choice)
    bne $s0, $zero, 13f
     nop
    blez $v0, 12f
     move $s1, $zero
    lui $s2, %hi(riders)
    addiu $s2, $s2, %lo(riders)
    li $s5, 0x2
4:
    lb $t4, 0x14($s2)
    sll $t5, $s1, 2
    bne $t4, $zero, 11f
     addu $s0, $s6, $t5
    lw $v1, 0x0($s0)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    and $t6, $v1, $at
    beq $t6, $zero, 6f
     lui $at, 0x2                         # 0x00020000
    lbu $v0, 0x0($s3)
    li $a0, 0x1
    beq $v0, $zero, 5f
     addiu $t7, $v0, -0x1
    sb $t7, 0x0($s3)
    jal SoundPlay
     li $a1, 0x32
    lw $v1, 0x0($s0)
    nop
5:
    lui $at, 0x2                         # 0x00020400
6:
    ori $at, $at, 0x400
    and $t8, $v1, $at
    beq $t8, $zero, 8f
     andi $t0, $v1, 0x1000
    lbu $v0, 0x0($s3)
    li $a0, 0x1
    beq $s5, $v0, 7f
     addiu $t9, $v0, 0x1
    sb $t9, 0x0($s3)
    jal SoundPlay
     li $a1, 0x32
    lw $v1, 0x0($s0)
    nop
7:
    andi $t0, $v1, 0x1000
8:
    beq $t0, $zero, 11f
     nop
    lbu $v1, 0x0($s3)
    li $a0, 0x1
    bne $v1, $zero, 9f
     li $a1, 0x32
    jal SoundPlay
     sb $zero, 0x0($s4)
    lbu $v1, 0x0($s3)
    nop
9:
    li $at, 0x1
    bne $v1, $at, 10f
     lui $at, %hi(rumble_on)
    sb $zero, %lo(rumble_on)($at)
    sb $zero, 0x0($s4)
    lui $at, %hi(drawing_off)
    li $t1, 0x1
    sb $t1, %lo(drawing_off)($at)
    li $a0, 0x1
    jal SoundPlay
     li $a1, 0x32
    lui $a0, %hi(RaceEnd)
    addiu $a0, $a0, %lo(RaceEnd)
    jal TaskSetStep
     move $a1, $zero
    b 16f
     lw $ra, 0x34($sp)
10:
    bne $s5, $v1, 11f
     lui $at, %hi(rumble_on)
    sb $zero, %lo(rumble_on)($at)
    sb $zero, 0x0($s4)
    lui $at, %hi(drawing_off)
    li $t2, 0x1
    sb $t2, %lo(drawing_off)($at)
    li $a0, 0x1
    jal SoundPlay
     li $a1, 0x32
    lui $a0, %hi(RaceEnd)
    addiu $a0, $a0, %lo(RaceEnd)
    jal TaskSetStep
     move $a1, $zero
    b 16f
     lw $ra, 0x34($sp)
11:
    lui $t3, %hi(player_count)
    lbu $t3, %lo(player_count)($t3)
    addiu $s1, $s1, 0x1
    slt $at, $s1, $t3
    bne $at, $zero, 4b
     addiu $s2, $s2, 0x60C
12:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(RacePauseDraw)
    addiu $a1, $a1, %lo(RacePauseDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $zero
13:
    lui $t4, %hi(menu_mode)
    lbu $t4, %lo(menu_mode)($t4)
    li $s5, 0x2
    bne $s5, $t4, 14f
     nop
    jal ReplayMomentsKeep
     nop
14:
    jal RaceFrame
     nop
    jal RaceIsOver
     nop
    beq $v0, $zero, 15f
     li $t5, 0x3C
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    lui $at, %hi(rumble_on)
    lui $a0, %hi(RaceFindBest)
    sw $t5, 0x18($t6)
    sb $zero, %lo(rumble_on)($at)
    addiu $a0, $a0, %lo(RaceFindBest)
    jal TaskSetStep
     move $a1, $zero
15:
    lw $ra, 0x34($sp)
16:
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80074C5C RaceFindBest
# WHAT IT DOES: Runs on for a second after the goal, then finds the best
#   player.
# HOW: His view is to grow over the others: step becomes 0 to 8, which of the
#   ways WinnerViewGrow has for it. With two the loser's camera is turned off at
#   once. One player goes right on to ResultJudge.
# Entry: nothing. Exit: nothing.
.section .text.RaceFindBest, "ax", @progbits
.globl RaceFindBest
RaceFindBest:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $at, %hi(pause_choice)
    jal RaceFrame
     sb $zero, %lo(pause_choice)($at)
    lui $a2, %hi(current_task)
    addiu $a2, $a2, %lo(current_task)
    lw $v0, 0x0($a2)
    lui $a0, %hi(scene_signal)
    lw $t6, 0x18($v0)
    addiu $a0, $a0, %lo(scene_signal)
    addiu $t7, $t6, -0x1
    sw $t7, 0x18($v0)
    lw $v0, 0x0($a2)
    nop
    lw $t8, 0x18($v0)
    nop
    bne $t8, $zero, 12f
     lw $ra, 0x14($sp)
    lw $t9, 0x0($a0)
    lui $v1, %hi(player_count)
    ori $t2, $t9, 0x8
    sw $t2, 0x0($a0)
    lbu $v1, %lo(player_count)($v1)
    li $a3, 0x1
    beq $v1, $a3, 11f
     lui $a0, %hi(ResultJudge)
    li $t0, 0x2
    beq $v1, $t0, 8f
     lui $a1, %hi(riders)
    li $t1, 0x3
    beq $v1, $t1, 1f
     lui $a1, %hi(riders)
    li $at, 0x4
    beq $v1, $at, 4f
     lui $a1, %hi(riders)
    b 12f
     lw $ra, 0x14($sp)
1:
    sw $zero, 0x1C($v0)
    lw $v0, 0x0($a2)
    addiu $a1, $a1, %lo(riders)
    lw $v1, 0x1C($v0)
    lb $t5, 0xB15($a1)
    sll $t3, $v1, 2
    subu $t3, $t3, $v1
    sll $t3, $t3, 5
    addu $t3, $t3, $v1
    sll $t3, $t3, 2
    subu $t3, $t3, $v1
    sll $t3, $t3, 2
    addu $t4, $a1, $t3
    lb $a0, 0x509($t4)
    nop
    slt $at, $t5, $a0
    beq $at, $zero, 2f
     nop
    sw $a3, 0x1C($v0)
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    nop
    lw $v1, 0x1C($v0)
    nop
    sll $t6, $v1, 2
    subu $t6, $t6, $v1
    sll $t6, $t6, 5
    addu $t6, $t6, $v1
    sll $t6, $t6, 2
    subu $t6, $t6, $v1
    sll $t6, $t6, 2
    addu $t7, $a1, $t6
    lb $a0, 0x509($t7)
    nop
2:
    lb $t8, 0x1121($a1)
    move $a1, $zero
    slt $at, $t8, $a0
    beq $at, $zero, 3f
     lui $a0, %hi(WinnerViewGrow)
    sw $t0, 0x1C($v0)
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    nop
    lw $v1, 0x1C($v0)
    nop
3:
    addiu $t9, $v1, 0x2
    sw $t9, 0x1C($v0)
    jal TaskSetStep
     addiu $a0, $a0, %lo(WinnerViewGrow)
    b 12f
     lw $ra, 0x14($sp)
4:
    sw $zero, 0x1C($v0)
    lw $v0, 0x0($a2)
    addiu $a1, $a1, %lo(riders)
    lw $v1, 0x1C($v0)
    lb $t4, 0xB15($a1)
    sll $t2, $v1, 2
    subu $t2, $t2, $v1
    sll $t2, $t2, 5
    addu $t2, $t2, $v1
    sll $t2, $t2, 2
    subu $t2, $t2, $v1
    sll $t2, $t2, 2
    addu $t3, $a1, $t2
    lb $a0, 0x509($t3)
    nop
    slt $at, $t4, $a0
    beq $at, $zero, 5f
     nop
    sw $a3, 0x1C($v0)
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    nop
    lw $v1, 0x1C($v0)
    nop
    sll $t5, $v1, 2
    subu $t5, $t5, $v1
    sll $t5, $t5, 5
    addu $t5, $t5, $v1
    sll $t5, $t5, 2
    subu $t5, $t5, $v1
    sll $t5, $t5, 2
    addu $t6, $a1, $t5
    lb $a0, 0x509($t6)
    nop
5:
    lb $t7, 0x1121($a1)
    nop
    slt $at, $t7, $a0
    beq $at, $zero, 6f
     nop
    sw $t0, 0x1C($v0)
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    nop
    lw $v1, 0x1C($v0)
    nop
    sll $t8, $v1, 2
    subu $t8, $t8, $v1
    sll $t8, $t8, 5
    addu $t8, $t8, $v1
    sll $t8, $t8, 2
    subu $t8, $t8, $v1
    sll $t8, $t8, 2
    addu $t9, $a1, $t8
    lb $a0, 0x509($t9)
    nop
6:
    lb $t2, 0x172D($a1)
    move $a1, $zero
    slt $at, $t2, $a0
    beq $at, $zero, 7f
     lui $a0, %hi(WinnerViewGrow)
    sw $t1, 0x1C($v0)
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    nop
    lw $v1, 0x1C($v0)
    nop
7:
    addiu $t3, $v1, 0x5
    sw $t3, 0x1C($v0)
    jal TaskSetStep
     addiu $a0, $a0, %lo(WinnerViewGrow)
    b 12f
     lw $ra, 0x14($sp)
8:
    addiu $a1, $a1, %lo(riders)
    lb $t4, 0x509($a1)
    lb $t5, 0xB15($a1)
    lui $a0, %hi(WinnerViewGrow)
    slt $at, $t4, $t5
    beq $at, $zero, 9f
     addiu $a0, $a0, %lo(WinnerViewGrow)
    sw $zero, 0x1C($v0)
    lui $at, %hi(cameras+0x15C)
    b 10f
     sb $zero, %lo(cameras+0x15C)($at)
9:
    sw $a3, 0x1C($v0)
    lui $at, %hi(camera_shown)
    sb $zero, %lo(camera_shown)($at)
10:
    lw $t6, 0x0($a2)
    move $a1, $zero
    jal TaskSetStep
     sw $zero, 0x18($t6)
    b 12f
     lw $ra, 0x14($sp)
11:
    sw $zero, 0x18($v0)
    addiu $a0, $a0, %lo(ResultJudge)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
12:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
