# The choice of how many laps a race of two or more has.

.set noreorder
.set noat
.set nomacro

# @routine 80077DA0 LapChoiceInit
# WHAT IT DOES: Gives the race the course's own laps and, for a battle of two
#   or more, opens the choice of them.
# HOW: Only when laps_choosable allows it. Loads the screen's pictures and the one
#   of the course; the eighth course has none.
# Entry: the course in course. Exit: nothing.
# @table 800E16D4 LapChoiceInit_table
.section .text.LapChoiceInit, "ax", @progbits
.globl LapChoiceInit
LapChoiceInit:
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $t8, %hi(course_laps)
    sll $t7, $t6, 3
    addu $t7, $t7, $t6
    sll $t7, $t7, 3
    addu $t8, $t8, $t7
    lui $t9, %hi(menu_mode)
    lh $t8, %lo(course_laps)($t8)
    lbu $t9, %lo(menu_mode)($t9)
    addiu $sp, $sp, -0x18
    lui $at, %hi(lap_count)
    sw $ra, 0x14($sp)
    beq $t9, $zero, 1f
     sh $t8, %lo(lap_count)($at)
    lui $a0, %hi(RaceInit)
    addiu $a0, $a0, %lo(RaceInit)
    jal TaskSetStep
     move $a1, $zero
    b 14f
     lw $ra, 0x14($sp)
1:
    lui $t0, %hi(player_count)
    lbu $t0, %lo(player_count)($t0)
    li $at, 0x1
    bne $t0, $at, 2f
     lui $t1, %hi(laps_choosable)
    lui $a0, %hi(RaceInit)
    addiu $a0, $a0, %lo(RaceInit)
    jal TaskSetStep
     move $a1, $zero
    b 14f
     lw $ra, 0x14($sp)
2:
    lbu $t1, %lo(laps_choosable)($t1)
    nop
    bne $t1, $zero, 3f
     lui $a0, %hi(RaceInit)
    addiu $a0, $a0, %lo(RaceInit)
    jal TaskSetStep
     move $a1, $zero
    b 14f
     lw $ra, 0x14($sp)
3:
    jal ViewsReset
     nop
    lui $at, %hi(draw_wait_length)
    lui $a0, 0x59                        # 0x00590000
    lui $a1, 0x5A                        # 0x005A0000
    sb $zero, %lo(draw_wait_length)($at)
    addiu $a1, $a1, -0x7590
    addiu $a0, $a0, 0x3D10
    jal FileLoadPacked
     li $a2, 0x29
    lui $a0, 0x61                        # 0x00610000
    lui $a1, 0x61                        # 0x00610000
    addiu $a1, $a1, -0x670
    addiu $a0, $a0, -0xE60
    jal FileLoadPacked
     li $a2, 0x2A
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x1810
    addiu $a0, $a0, -0x2020
    jal FileLoadPacked
     li $a2, 0x26
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, 0x2220
    addiu $a0, $a0, 0x1A90
    jal FileLoadPacked
     li $a2, 0x28
    lui $t2, %hi(course)
    lhu $t2, %lo(course)($t2)
    nop
    sltiu $at, $t2, 0xA
    beq $at, $zero, 13f
     sll $t2, $t2, 2
    lui $at, %hi(LapChoiceInit_table)
    addu $at, $at, $t2
    lw $t2, %lo(LapChoiceInit_table)($at)
    nop
    jr $t2
     nop
4:
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x3B60
    addiu $a0, $a0, -0x3F10
    jal FileLoadPacked
     li $a2, 0x1D
    b 13f
     nop
5:
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x37F0
    addiu $a0, $a0, -0x3B60
    jal FileLoadPacked
     li $a2, 0x1D
    b 13f
     nop
6:
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x3300
    addiu $a0, $a0, -0x37F0
    jal FileLoadPacked
     li $a2, 0x1D
    b 13f
     nop
7:
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x26F0
    addiu $a0, $a0, -0x3300
    jal FileLoadPacked
     li $a2, 0x1D
    b 13f
     nop
8:
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x2380
    addiu $a0, $a0, -0x26F0
    jal FileLoadPacked
     li $a2, 0x1D
    b 13f
     nop
9:
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x1FA0
    addiu $a0, $a0, -0x2380
    jal FileLoadPacked
     li $a2, 0x1D
    b 13f
     nop
10:
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x1160
    addiu $a0, $a0, -0x1FA0
    jal FileLoadPacked
     li $a2, 0x1D
    b 13f
     nop
11:
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0xE30
    addiu $a0, $a0, -0x1160
    jal FileLoadPacked
     li $a2, 0x1D
    b 13f
     nop
12:
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0xAD0
    addiu $a0, $a0, -0xE30
    jal FileLoadPacked
     li $a2, 0x1D
13:
    lui $a0, 0x1E                        # 0x001E0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x3F10
    addiu $a0, $a0, 0x74E0
    jal FileLoadPacked
     li $a2, 0x1C
    jal ObjectListInit
     move $a0, $zero
    lui $at, %hi(scene_signal)
    lui $a0, %hi(LapSelectInit)
    sw $zero, %lo(scene_signal)($at)
    addiu $a0, $a0, %lo(LapSelectInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    lui $a0, %hi(MenuBackgroundInit)
    addiu $a0, $a0, %lo(MenuBackgroundInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x5E
    lui $a0, %hi(LapChoiceRun)
    addiu $a0, $a0, %lo(LapChoiceRun)
    jal TaskSetStep
     move $a1, $zero
    jal SongPlay
     li $a0, 0x7
    lw $ra, 0x14($sp)
14:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.LapChoiceInit_table, "a", @progbits
LapChoiceInit_table:
    .word 4b
    .word 5b
    .word 6b
    .word 7b
    .word 8b
    .word 9b
    .word 10b
    .word 13b
    .word 11b
    .word 12b

# @routine 80078078 LapChoiceRun
# WHAT IT DOES: Lets the first player choose the laps, 1 to 9.
# HOW: Down is one more, up one less. Only once the screen is light.
# Entry: nothing. Exit: nothing.
.section .text.LapChoiceRun, "ax", @progbits
.globl LapChoiceRun
LapChoiceRun:
    lui $v1, %hi(screen_dark)
    addiu $v1, $v1, %lo(screen_dark)
    lh $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, -0x10
    sh $t7, 0x0($v1)
    lh $t8, 0x0($v1)
    sw $ra, 0x14($sp)
    bgez $t8, 3f
     lui $v0, %hi(buttons_pressed)
    sh $zero, 0x0($v1)
    lw $v0, %lo(buttons_pressed)($v0)
    lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    and $t9, $v0, $at
    beq $t9, $zero, 1f
     lui $v1, %hi(lap_count)
    addiu $v1, $v1, %lo(lap_count)
    lh $t0, 0x0($v1)
    li $at, 0x9
    beq $t0, $at, 1f
     li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(lap_count)
    addiu $v1, $v1, %lo(lap_count)
    lh $t1, 0x0($v1)
    lui $v0, %hi(buttons_pressed)
    addiu $t2, $t1, 0x1
    sh $t2, 0x0($v1)
    lw $v0, %lo(buttons_pressed)($v0)
    nop
1:
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    lui $v1, %hi(lap_count)
    and $t3, $v0, $at
    beq $t3, $zero, 2f
     addiu $v1, $v1, %lo(lap_count)
    lh $t4, 0x0($v1)
    li $at, 0x1
    beq $t4, $at, 2f
     li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(lap_count)
    addiu $v1, $v1, %lo(lap_count)
    lh $t5, 0x0($v1)
    lui $v0, %hi(buttons_pressed)
    addiu $t6, $t5, -0x1
    sh $t6, 0x0($v1)
    lw $v0, %lo(buttons_pressed)($v0)
    nop
2:
    andi $t7, $v0, 0x9000
    beq $t7, $zero, 3f
     li $t8, 0x1
    lui $at, %hi(scene_signal)
    sw $t8, %lo(scene_signal)($at)
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    jal SongStop
     li $a0, 0x3C
    lui $a0, %hi(LapChoiceFadeOut)
    addiu $a0, $a0, %lo(LapChoiceFadeOut)
    jal TaskSetStep
     move $a1, $zero
3:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80078198 LapChoiceFadeOut
# WHAT IT DOES: Darkens the screen after the choice.
# HOW: In steps of 16, then asks for the drawing to stop.
# Entry: nothing. Exit: nothing.
.section .text.LapChoiceFadeOut, "ax", @progbits
.globl LapChoiceFadeOut
LapChoiceFadeOut:
    lui $v0, %hi(screen_dark)
    addiu $v0, $v0, %lo(screen_dark)
    lh $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    addiu $t7, $t6, 0x10
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    sw $ra, 0x14($sp)
    slti $at, $t8, 0x100
    bne $at, $zero, 1f
     li $t9, 0xFF
    sh $t9, 0x0($v0)
    li $t0, 0x1
    lui $at, %hi(drawing_off)
    lui $a0, %hi(LapChoiceEnd)
    sb $t0, %lo(drawing_off)($at)
    addiu $a0, $a0, %lo(LapChoiceEnd)
    jal TaskSetStep
     move $a1, $zero
1:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800781FC LapChoiceEnd
# WHAT IT DOES: Goes on to the race once the last picture is drawn.
# HOW: Waits for the drawing to stop, then RaceInit.
# Entry: nothing. Exit: nothing.
.section .text.LapChoiceEnd, "ax", @progbits
.globl LapChoiceEnd
LapChoiceEnd:
    lui $t6, %hi(frames_free)
    lbu $t6, %lo(frames_free)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x2
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    lui $a0, %hi(RaceInit)
    sb $zero, %lo(draw_wait_length)($at)
    addiu $a0, $a0, %lo(RaceInit)
    jal TaskSetStep
     move $a1, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
