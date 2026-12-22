# The screen where the game is chosen.

.set noreorder
.set noat
.set nomacro

# @routine 80005540 GameSelectReturn
# WHAT IT DOES: Goes back from the courses to the choosing of the game, the
#   pictures still being loaded.
# HOW: Sets the screen's record as GameSelectSetup does, with one step of the
#   fade left.
# Entry: nothing. Exit: nothing; the next frame runs GameSelectRun.
.section .text.GameSelectReturn, "ax", @progbits
.globl GameSelectReturn
GameSelectReturn:
    lui $t7, %hi(current_task)
    lw $t7, %lo(current_task)($t7)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x1
    li $a0, 0x1
    jal SongPlay
     sw $t6, 0x18($t7)
    lui $at, %hi(choice_blink)
    sb $zero, %lo(choice_blink)($at)
    lui $at, %hi(riders+0x8)
    sb $zero, %lo(riders+0x8)($at)
    lui $v0, %hi(current_task)
    lui $at, %hi(menu_object_a)
    addiu $v0, $v0, %lo(current_task)
    sw $zero, %lo(menu_object_a)($at)
    lw $t8, 0x0($v0)
    lui $at, %hi(scene_signal)
    sw $zero, 0x1C($t8)
    sw $zero, %lo(scene_signal)($at)
    lui $at, %hi(menu_cancelled)
    sb $zero, %lo(menu_cancelled)($at)
    lui $at, %hi(skill_course_menu)
    sb $zero, %lo(skill_course_menu)($at)
    lui $at, %hi(menu_hold_frames)
    sh $zero, %lo(menu_hold_frames)($at)
    lw $t9, 0x0($v0)
    lui $at, %hi(screen_dark)
    lw $t0, 0x18($t9)
    lui $a0, %hi(GameSelectRun)
    addiu $a0, $a0, %lo(GameSelectRun)
    move $a1, $zero
    jal TaskSetStep
     sh $t0, %lo(screen_dark)($at)
    lui $v0, %hi(mode_menu)
    addiu $v0, $v0, %lo(mode_menu)
    sb $zero, 0x0($v0)
    jal ObjectsRun
     sh $zero, 0x2($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800055EC GameSelectSetup
# WHAT IT DOES: Sets up the screen where the game is chosen.
# HOW: Loads the pictures the coming screens share, makes the backdrop's object
#   and starts black.
# Entry: nothing. Exit: nothing; the next frame runs GameSelectRun.
.section .text.GameSelectSetup, "ax", @progbits
.globl GameSelectSetup
GameSelectSetup:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    jal SongPlay
     li $a0, 0x1
    lui $at, %hi(game_menu_unread_mark)
    sb $zero, %lo(game_menu_unread_mark)($at)
    lui $at, %hi(skill_course_menu)
    jal ViewsReset
     sb $zero, %lo(skill_course_menu)($at)
    lui $at, %hi(D_800E0990)
    lwc1 $f4, %lo(D_800E0990)($at)       # 1.33333337f
    li $t6, 0xD0
    li $t7, 0x140
    li $t8, 0xF0
    sw $t8, 0x18($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lui $t0, %hi(current_task)
    lw $t0, %lo(current_task)($t0)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    li $t9, 0xFF
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5C                        # 0x005C0000
    addiu $a1, $a1, 0x5320
    addiu $a0, $a0, 0x1ED0
    li $a2, 0x21
    jal FileLoadPacked
     sw $t9, 0x18($t0)
    lui $a0, 0x59                        # 0x00590000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x7590
    addiu $a0, $a0, 0x3D10
    jal FileLoadPacked
     li $a2, 0x22
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x5560
    addiu $a0, $a0, -0x7590
    jal FileLoadPacked
     li $a2, 0x23
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x1810
    addiu $a0, $a0, -0x2020
    jal FileLoadPacked
     li $a2, 0x26
    lui $a0, 0x24                        # 0x00240000
    lui $a1, 0x25                        # 0x00250000
    addiu $a1, $a1, -0x3720
    addiu $a0, $a0, 0x5A80
    jal FileLoadPacked
     li $a2, 0x1F
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x2020
    addiu $a0, $a0, -0x5560
    jal FileLoadPacked
     li $a2, 0x24
    jal ObjectListInit
     move $a0, $zero
    lui $a0, %hi(MenuBackgroundInit)
    addiu $a0, $a0, %lo(MenuBackgroundInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x5E
    lui $at, %hi(choice_blink)
    sb $zero, %lo(choice_blink)($at)
    lui $at, %hi(riders+0x8)
    sb $zero, %lo(riders+0x8)($at)
    lui $v0, %hi(current_task)
    lui $at, %hi(menu_object_a)
    addiu $v0, $v0, %lo(current_task)
    sw $zero, %lo(menu_object_a)($at)
    lw $t1, 0x0($v0)
    lui $at, %hi(menu_cancelled)
    sw $zero, 0x1C($t1)
    sb $zero, %lo(menu_cancelled)($at)
    lui $at, %hi(menu_hold_frames)
    sh $zero, %lo(menu_hold_frames)($at)
    lw $t2, 0x0($v0)
    lui $at, %hi(screen_dark)
    lw $t3, 0x18($t2)
    lui $a0, %hi(GameSelectRun)
    addiu $a0, $a0, %lo(GameSelectRun)
    move $a1, $zero
    jal TaskSetStep
     sh $t3, %lo(screen_dark)($at)
    lui $v0, %hi(mode_menu)
    addiu $v0, $v0, %lo(mode_menu)
    sb $zero, 0x0($v0)
    jal ObjectsRun
     sh $zero, 0x2($v0)
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80005788 GameSelectRun
# WHAT IT DOES: Takes the choice of the game, one of five.
# HOW: Up and down move, held ones repeat every third frame after the tenth.
#   START chooses at once, A only when all five are drawn, which the objects
#   tell by scene_signal. The fourth game is refused to the sixth rider with a
#   buzz. B goes back. Seven frames after a choice the objects are told to
#   leave, and when they are gone GameSelectNext is next.
# Entry: nothing. Exit: nothing; menu_mode the game, menu_cancelled 1 on the way
#   back.
.section .text.GameSelectRun, "ax", @progbits
.globl GameSelectRun
GameSelectRun:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x18($t6)
    lui $t0, %hi(mode_menu)
    beq $v0, $zero, 1f
     addiu $t0, $t0, %lo(mode_menu)
    sll $a0, $v0, 16
    sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x24
    jal ScreenDarkStep
     move $a2, $zero
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t8, 0x0($v1)
    lui $a0, %hi(ModeNamesInit)
    sw $v0, 0x18($t8)
    lw $t9, 0x0($v1)
    addiu $a0, $a0, %lo(ModeNamesInit)
    lw $t4, 0x18($t9)
    move $a1, $zero
    bne $t4, $zero, 18f
     nop
    jal ObjectMake
     li $a2, 0x63
    b 18f
     nop
1:
    lh $t5, 0x4($t0)
    li $at, 0x100
    bne $t5, $at, 14f
     lui $t6, %hi(riders+0x8)
    lbu $t6, %lo(riders+0x8)($t6)
    lui $v1, %hi(choice_blink)
    bne $t6, $zero, 14f
     nop
    lbu $v1, %lo(choice_blink)($v1)
    lui $at, %hi(choice_blink)
    bne $v1, $zero, 13f
     addiu $t5, $v1, 0x1
    lbu $t7, 0x0($t0)
    li $at, 0x1
    bne $t7, $at, 14f
     lui $v1, 0x1                         # 0x00010800
    lui $t1, %hi(menu_mode)
    lui $a0, %hi(buttons_held)
    lw $a0, %lo(buttons_held)($a0)
    addiu $t1, $t1, %lo(menu_mode)
    lbu $a1, 0x0($t1)
    ori $v1, $v1, 0x800
    and $v0, $a0, $v1
    bne $v0, $zero, 2f
     move $t3, $a1
    lui $t2, 0x2                         # 0x00020400
    ori $t2, $t2, 0x400
    and $t8, $a0, $t2
    bne $t8, $zero, 2f
     lui $a2, %hi(menu_hold_frames)
    addiu $a2, $a2, %lo(menu_hold_frames)
    sh $zero, 0x0($a2)
2:
    lui $a3, %hi(buttons_pressed)
    lw $a3, %lo(buttons_pressed)($a3)
    lui $a2, %hi(menu_hold_frames)
    lui $t2, 0x2                         # 0x00020400
    and $t9, $a3, $v1
    ori $t2, $t2, 0x400
    bne $t9, $zero, 3f
     addiu $a2, $a2, %lo(menu_hold_frames)
    beq $v0, $zero, 5f
     and $t7, $a3, $t2
    lhu $v0, 0x0($a2)
    nop
    slti $at, $v0, 0xB
    bne $at, $zero, 5f
     li $at, 0x3
    div $zero, $v0, $at
    mfhi $t4
    bne $t4, $zero, 5f
     nop
3:
    lhu $v1, 0x0($a2)
    addiu $t6, $a1, -0x1
    bne $v1, $zero, 4f
     addiu $t5, $v1, 0x1
    sh $t5, 0x0($a2)
    andi $v1, $t5, 0xFFFF
4:
    blez $a1, 8f
     nop
    sb $t6, 0x0($t1)
    b 8f
     andi $a1, $t6, 0xFF
5:
    lhu $v1, 0x0($a2)
    bne $t7, $zero, 6f
     and $t8, $a0, $t2
    beq $t8, $zero, 8f
     slti $at, $v1, 0xB
    bne $at, $zero, 8f
     move $v0, $v1
    li $at, 0x3
    div $zero, $v0, $at
    mfhi $t9
    bne $t9, $zero, 8f
     nop
6:
    bne $v1, $zero, 7f
     slti $at, $a1, 0x4
    addiu $t4, $v1, 0x1
    sh $t4, 0x0($a2)
    andi $v1, $t4, 0xFFFF
7:
    beq $at, $zero, 8f
     addiu $t5, $a1, 0x1
    sb $t5, 0x0($t1)
    andi $a1, $t5, 0xFF
8:
    beq $v1, $zero, 9f
     move $v0, $a1
    addiu $t6, $v1, 0x1
    andi $t7, $t6, 0xFFFF
    ori $at, $zero, 0xFFFF
    bne $t7, $at, 9f
     sh $t6, 0x0($a2)
    li $t8, 0xC
    sh $t8, 0x0($a2)
9:
    beq $v0, $t3, 10f
     li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $a3, %hi(buttons_pressed)
    lui $t1, %hi(menu_mode)
    lw $a3, %lo(buttons_pressed)($a3)
    addiu $t1, $t1, %lo(menu_mode)
10:
    andi $t9, $a3, 0x1000
    bne $t9, $zero, 11f
     andi $t4, $a3, 0x8000
    beq $t4, $zero, 14f
     lui $t5, %hi(scene_signal)
    lw $t5, %lo(scene_signal)($t5)
    li $at, 0x5
    bne $t5, $at, 14f
     nop
11:
    lbu $t6, 0x0($t1)
    li $at, 0x3
    bne $t6, $at, 12f
     lui $t7, %hi(riders+0x5)
    lbu $t7, %lo(riders+0x5)($t7)
    li $at, 0x5
    bne $t7, $at, 12f
     li $a0, 0x46
    jal SoundPlay
     li $a1, 0x32
    b 14f
     nop
12:
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    li $t8, 0x1
    lui $at, %hi(choice_blink)
    lui $t0, %hi(mode_menu)
    sb $t8, %lo(choice_blink)($at)
    addiu $t0, $t0, %lo(mode_menu)
    li $t9, 0x2
    li $t4, 0x100
    sb $t9, 0x0($t0)
    sh $t4, 0x2($t0)
    lui $at, %hi(menu_cancelled)
    b 14f
     sb $zero, %lo(menu_cancelled)($at)
13:
    sb $t5, %lo(choice_blink)($at)
14:
    lui $t6, %hi(buttons_pressed)
    lw $t6, %lo(buttons_pressed)($t6)
    lui $v1, %hi(choice_blink)
    lbu $v1, %lo(choice_blink)($v1)
    andi $t7, $t6, 0x4000
    beq $t7, $zero, 15f
     move $a0, $v1
    lui $t8, %hi(scene_signal)
    lw $t8, %lo(scene_signal)($t8)
    li $at, 0x5
    bne $t8, $at, 16f
     li $at, 0x7
    bne $a0, $zero, 15f
     li $a1, 0x32
    jal SoundPlay
     li $a0, 0x1
    li $a1, 0x1
    lui $t0, %hi(mode_menu)
    lui $at, %hi(choice_blink)
    addiu $t0, $t0, %lo(mode_menu)
    sb $a1, %lo(choice_blink)($at)
    li $t9, 0x2
    li $t4, 0x100
    sb $t9, 0x0($t0)
    sh $t4, 0x2($t0)
    lui $v1, %hi(choice_blink)
    lbu $v1, %lo(choice_blink)($v1)
    lui $at, %hi(menu_cancelled)
    sb $a1, %lo(menu_cancelled)($at)
    move $a0, $v1
15:
    li $at, 0x7
16:
    bne $a0, $at, 17f
     li $a1, 0x1
    lui $at, %hi(riders+0x8)
    sb $a1, %lo(riders+0x8)($at)
    lui $at, %hi(choice_blink)
    addiu $t5, $v1, 0x1
    sb $t5, %lo(choice_blink)($at)
17:
    lui $t6, %hi(riders+0x8)
    lbu $t6, %lo(riders+0x8)($t6)
    li $at, 0x2
    bne $t6, $at, 18f
     lui $a0, %hi(GameSelectNext)
    addiu $a0, $a0, %lo(GameSelectNext)
    jal TaskSetStep
     move $a1, $zero
    lui $t7, %hi(menu_cancelled)
    lbu $t7, %lo(menu_cancelled)($t7)
    nop
    bne $t7, $zero, 18f
     nop
    jal SongStop
     li $a0, 0x4
18:
    lui $at, %hi(scene_signal)
    jal ObjectsRun
     sw $zero, %lo(scene_signal)($at)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80005B14 GameSelectNext
# WHAT IT DOES: Goes on from the choosing of the game.
# HOW: The first and third game go straight to the courses, the others and the
#   way back fade out first.
# Entry: nothing. Exit: nothing.
.section .text.GameSelectNext, "ax", @progbits
.globl GameSelectNext
GameSelectNext:
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    addiu $sp, $sp, -0x18
    beq $v0, $zero, 1f
     sw $ra, 0x14($sp)
    li $at, 0x2
    bne $v0, $at, 2f
1:
     lui $t6, %hi(menu_cancelled)
    lbu $t6, %lo(menu_cancelled)($t6)
    lui $a0, %hi(CourseSelectFromGame)
    bne $t6, $zero, 2f
     addiu $a0, $a0, %lo(CourseSelectFromGame)
    jal TaskSetStep
     move $a1, $zero
    lui $at, %hi(scene_signal)
    b 3f
     sw $zero, %lo(scene_signal)($at)
2:
    lui $a0, %hi(GameSelectLeave)
    addiu $a0, $a0, %lo(GameSelectLeave)
    jal TaskSetStep
     move $a1, $zero
3:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80005B80 GameSelectLeave
# WHAT IT DOES: Leaves the choosing of the game.
# HOW: Fades out; once the last frame is off the screen, wakes the task that
#   set this one up and ends it.
# Entry: nothing. Exit: nothing; scene_signal is 1 on the way back.
.section .text.GameSelectLeave, "ax", @progbits
.globl GameSelectLeave
GameSelectLeave:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x18($t6)
    li $at, 0xFF
    beq $v0, $at, 2f
     lui $t2, %hi(frames_free)
    sll $a0, $v0, 16
    sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x24
    jal ScreenDarkStep
     li $a2, 0x1
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t8, 0x0($v1)
    li $at, 0xFF
    sw $v0, 0x18($t8)
    lw $t9, 0x0($v1)
    li $t1, 0x1
    lw $t0, 0x18($t9)
    nop
    bne $t0, $at, 1f
     lui $at, %hi(drawing_off)
    b 5f
     sb $t1, %lo(drawing_off)($at)
1:
    jal ObjectsRun
     nop
    b 6f
     lw $ra, 0x14($sp)
2:
    lbu $t2, %lo(frames_free)($t2)
    li $at, 0x2
    bne $t2, $at, 6f
     lw $ra, 0x14($sp)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    lui $t3, %hi(menu_cancelled)
    lbu $t3, %lo(menu_cancelled)($t3)
    sb $zero, %lo(drawing_off)($at)
    li $v0, 0x1
    lui $at, %hi(draw_wait_length)
    bne $v0, $t3, 3f
     sb $zero, %lo(draw_wait_length)($at)
    lui $at, %hi(scene_signal)
    b 4f
     sw $v0, %lo(scene_signal)($at)
3:
    lui $at, %hi(scene_signal)
    sw $zero, %lo(scene_signal)($at)
4:
    jal TaskResume
     li $a0, 0x2
    jal TaskEnd
     li $a0, 0x4
5:
    lw $ra, 0x14($sp)
6:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
