# The skill menu: three kinds of skill game and the way back. This file loads
# it, moves its cursor and leaves it; the objects it starts draw it.

.set noreorder
.set noat
.set nomacro

# @routine 80008620 SkillMenuReturn
# WHAT IT DOES: Opens the skill menu again when the player backs out of the
#   screen after it; everything is still loaded.
# HOW: Resets the menu's state and starts one step from clear. The special
#   course becomes the first skill course and the way back is not left chosen.
# Entry: nothing. Exit: the menu runs from the next frame on.
.section .text.SkillMenuReturn, "ax", @progbits
.globl SkillMenuReturn
SkillMenuReturn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SongPlay
     li $a0, 0x4
    lui $at, %hi(choice_blink)
    sb $zero, %lo(choice_blink)($at)
    lui $at, %hi(riders+0x8)
    sb $zero, %lo(riders+0x8)($at)
    lui $v0, %hi(current_task)
    lui $at, %hi(menu_object_a)
    addiu $v0, $v0, %lo(current_task)
    sw $zero, %lo(menu_object_a)($at)
    lw $t7, 0x0($v0)
    li $t6, 0x1
    sw $t6, 0x18($t7)
    lw $t8, 0x0($v0)
    lui $at, %hi(menu_cancelled)
    sw $zero, 0x1C($t8)
    sb $zero, %lo(menu_cancelled)($at)
    lui $v1, %hi(course)
    lui $at, %hi(menu_hold_frames)
    addiu $v1, $v1, %lo(course)
    sh $zero, %lo(menu_hold_frames)($at)
    lh $t9, 0x0($v1)
    li $at, 0x7
    bne $t9, $at, 1f
     lui $a0, %hi(SkillMenuRun)
    li $t0, 0x9
    sh $t0, 0x0($v1)
1:
    lw $t1, 0x0($v0)
    lui $v1, %hi(skill_game)
    lw $t2, 0x18($t1)
    lui $at, %hi(screen_dark)
    addiu $v1, $v1, %lo(skill_game)
    sh $t2, %lo(screen_dark)($at)
    lbu $t3, 0x0($v1)
    li $at, 0x3
    bne $t3, $at, 2f
     addiu $a0, $a0, %lo(SkillMenuRun)
    sb $zero, 0x0($v1)
2:
    jal TaskSetStep
     move $a1, $zero
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    lui $v0, %hi(skill_menu_cursor_brightness)
    addiu $v0, $v0, %lo(skill_menu_cursor_brightness)
    sb $zero, 0x2($v0)
    sh $zero, 0x0($v0)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800086EC SkillMenuOpen
# WHAT IT DOES: Opens the skill menu from the game menu.
# HOW: Sets the view, loads the sheets, empties the object list, starts the
#   backdrop and then resets the menu as SkillMenuReturn does, from black.
# Entry: nothing. Exit: the menu runs from the next frame on.
.section .text.SkillMenuOpen, "ax", @progbits
.globl SkillMenuOpen
SkillMenuOpen:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    jal SongPlay
     li $a0, 0x4
    jal ViewsReset
     nop
    lui $at, %hi(D_800E09D0)
    lwc1 $f4, %lo(D_800E09D0)($at)       # 1.33333337f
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
    addiu $a1, $a1, -0x2020
    addiu $a0, $a0, -0x5560
    jal FileLoadPacked
     li $a2, 0x24
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x1810
    addiu $a0, $a0, -0x2020
    jal FileLoadPacked
     li $a2, 0x26
    lui $a0, 0x5D                        # 0x005D0000
    lui $a1, 0x5D                        # 0x005D0000
    addiu $a1, $a1, 0x4280
    addiu $a0, $a0, -0x32C0
    jal FileLoadPacked
     li $a2, 0x25
    lui $a0, 0x24                        # 0x00240000
    lui $a1, 0x25                        # 0x00250000
    addiu $a1, $a1, -0x3720
    addiu $a0, $a0, 0x5A80
    jal FileLoadPacked
     li $a2, 0x1F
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
    lui $v1, %hi(current_task)
    lui $at, %hi(menu_object_a)
    addiu $v1, $v1, %lo(current_task)
    sw $zero, %lo(menu_object_a)($at)
    lw $t1, 0x0($v1)
    lui $at, %hi(menu_cancelled)
    sw $zero, 0x1C($t1)
    sb $zero, %lo(menu_cancelled)($at)
    lui $v0, %hi(course)
    lui $at, %hi(menu_hold_frames)
    addiu $v0, $v0, %lo(course)
    sh $zero, %lo(menu_hold_frames)($at)
    lh $t2, 0x0($v0)
    li $at, 0x7
    bne $t2, $at, 1f
     lui $a0, %hi(SkillMenuRun)
    li $t3, 0x9
    sh $t3, 0x0($v0)
1:
    lw $t4, 0x0($v1)
    lui $v0, %hi(skill_game)
    lw $t5, 0x18($t4)
    lui $at, %hi(screen_dark)
    addiu $v0, $v0, %lo(skill_game)
    sh $t5, %lo(screen_dark)($at)
    lbu $t6, 0x0($v0)
    li $at, 0x3
    bne $t6, $at, 2f
     addiu $a0, $a0, %lo(SkillMenuRun)
    sb $zero, 0x0($v0)
2:
    jal TaskSetStep
     move $a1, $zero
    jal ObjectsRun
     nop
    lw $ra, 0x24($sp)
    lui $v0, %hi(skill_menu_cursor_brightness)
    addiu $v0, $v0, %lo(skill_menu_cursor_brightness)
    sb $zero, 0x2($v0)
    sh $zero, 0x0($v0)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800088C8 SkillMenuRun
# WHAT IT DOES: The skill menu's frame: fades in, moves the cursor, and lets
#   the player pick or go back.
# HOW: An arrow moves at once, then every third frame once it was held nine.
#   Start always picks; A and B wait until all four entries are in place. Eight
#   frames after the pick the objects are told to leave, and when they
#   answer the menu goes on to SkillMenuLeave. The objects count themselves in
#   anew each frame. last, the count B is held against, can be read before it
#   is set: when B is pressed while the cursor does not glow yet. Then it is
#   whatever the register held.
# Entry: nothing. Exit: menu_cancelled is 1 when B was pressed.
.section .text.SkillMenuRun, "ax", @progbits
.globl SkillMenuRun
SkillMenuRun:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    lw $v0, 0x18($t6)
    lui $t5, %hi(riders+0x8)
    beq $v0, $zero, 1f
     sll $a0, $v0, 16
    sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x24
    jal ScreenDarkStep
     move $a2, $zero
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t8, 0x0($v1)
    lui $a0, %hi(SkillMenuEntriesInit)
    sw $v0, 0x18($t8)
    lw $t9, 0x0($v1)
    addiu $a0, $a0, %lo(SkillMenuEntriesInit)
    lw $t4, 0x18($t9)
    move $a1, $zero
    bne $t4, $zero, 16f
     nop
    jal ObjectMake
     li $a2, 0x62
    b 16f
     nop
1:
    lbu $t5, %lo(riders+0x8)($t5)
    lui $t0, %hi(choice_blink)
    bne $t5, $zero, 13f
     addiu $t0, $t0, %lo(choice_blink)
    lbu $v0, 0x0($t0)
    lui $t6, %hi(skill_menu_cursor_state)
    bne $v0, $zero, 12f
     addiu $t4, $v0, 0x1
    lbu $t6, %lo(skill_menu_cursor_state)($t6)
    li $at, 0x1
    bne $t6, $at, 13f
     lui $v1, 0x1                         # 0x00010800
    lui $t1, %hi(skill_game)
    lui $a0, %hi(buttons_held)
    lw $a0, %lo(buttons_held)($a0)
    addiu $t1, $t1, %lo(skill_game)
    lbu $a1, 0x0($t1)
    ori $v1, $v1, 0x800
    li $t7, 0x3
    and $v0, $a0, $v1
    sh $t7, 0x18($sp)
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
    slti $at, $v0, 0x9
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
     slti $at, $v1, 0x9
    bne $at, $zero, 8f
     move $v0, $v1
    li $at, 0x3
    div $zero, $v0, $at
    mfhi $t9
    bne $t9, $zero, 8f
     nop
6:
    bne $v1, $zero, 7f
     slti $at, $a1, 0x3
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
    li $t9, 0x9
    lui $at, %hi(course)
    lw $a3, %lo(buttons_pressed)($a3)
    sh $t9, %lo(course)($at)
10:
    andi $t4, $a3, 0x1000
    bne $t4, $zero, 11f
     andi $t5, $a3, 0x8000
    beq $t5, $zero, 13f
     lui $t6, %hi(scene_signal)
    lw $t6, %lo(scene_signal)($t6)
    li $at, 0x4
    bne $t6, $at, 13f
11:
     li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $a0, %hi(skill_menu_cursor_brightness)
    addiu $a0, $a0, %lo(skill_menu_cursor_brightness)
    lui $t0, %hi(choice_blink)
    addiu $t0, $t0, %lo(choice_blink)
    li $t7, 0x1
    li $t8, 0x2
    li $t9, 0x100
    sb $t7, 0x0($t0)
    sb $t8, 0x2($a0)
    sh $t9, 0x0($a0)
    lui $at, %hi(menu_cancelled)
    b 13f
     sb $zero, %lo(menu_cancelled)($at)
12:
    sb $t4, 0x0($t0)
13:
    lui $t0, %hi(choice_blink)
    addiu $t0, $t0, %lo(choice_blink)
    lbu $v0, 0x0($t0)
    li $at, 0x8
    bne $v0, $at, 14f
     move $v1, $v0
    li $t5, 0x1
    lui $at, %hi(riders+0x8)
    addiu $t6, $v0, 0x1
    sb $t5, %lo(riders+0x8)($at)
    sb $t6, 0x0($t0)
    andi $v1, $t6, 0xFF
14:
    bne $v1, $zero, 15f
     lui $t7, %hi(buttons_pressed)
    lw $t7, %lo(buttons_pressed)($t7)
    lhu $t4, 0x18($sp)
    andi $t8, $t7, 0x4000
    beq $t8, $zero, 15f
     lui $t9, %hi(scene_signal)
    lw $t9, %lo(scene_signal)($t9)
    addiu $t5, $t4, 0x1
    bne $t9, $t5, 15f
     li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $a0, %hi(skill_menu_cursor_brightness)
    addiu $a0, $a0, %lo(skill_menu_cursor_brightness)
    lui $t0, %hi(choice_blink)
    addiu $t0, $t0, %lo(choice_blink)
    li $v1, 0x1
    li $t6, 0x2
    li $t7, 0x100
    sb $t6, 0x2($a0)
    sh $t7, 0x0($a0)
    sb $v1, 0x0($t0)
    lui $at, %hi(menu_cancelled)
    sb $v1, %lo(menu_cancelled)($at)
15:
    lui $t8, %hi(riders+0x8)
    lbu $t8, %lo(riders+0x8)($t8)
    li $at, 0x2
    bne $t8, $at, 16f
     lui $a0, %hi(SkillMenuLeave)
    addiu $a0, $a0, %lo(SkillMenuLeave)
    jal TaskSetStep
     move $a1, $zero
    jal SongStop
     li $a0, 0x4
16:
    lui $at, %hi(scene_signal)
    jal ObjectsRun
     sw $zero, %lo(scene_signal)($at)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80008C04 SkillMenuLeave
# WHAT IT DOES: Decides where the skill menu leads: on to choosing a rider, or
#   back to the game menu.
# HOW: B and the last entry both go back.
# Entry: nothing. Exit: the next routine is set.
.section .text.SkillMenuLeave, "ax", @progbits
.globl SkillMenuLeave
SkillMenuLeave:
    lui $t6, %hi(skill_game)
    lbu $t6, %lo(skill_game)($t6)
    addiu $sp, $sp, -0x18
    slti $at, $t6, 0x3
    beq $at, $zero, 1f
     sw $ra, 0x14($sp)
    lui $t7, %hi(menu_cancelled)
    lbu $t7, %lo(menu_cancelled)($t7)
    lui $a0, %hi(CourseSelectReturn)
    bne $t7, $zero, 1f
     addiu $a0, $a0, %lo(CourseSelectReturn)
    jal TaskSetStep
     move $a1, $zero
    li $t8, 0x1
    lui $at, %hi(skill_course_menu)
    b 2f
     sb $t8, %lo(skill_course_menu)($at)
1:
    lui $a0, %hi(SkillMenuFadeOut)
    addiu $a0, $a0, %lo(SkillMenuFadeOut)
    jal TaskSetStep
     move $a1, $zero
    jal SongStop
     li $a0, 0x8
    li $t9, 0x1
    lui $at, %hi(skill_course_menu)
    sb $t9, %lo(skill_course_menu)($at)
2:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80008C84 SkillMenuFadeOut
# WHAT IT DOES: Fades the skill menu out and ends it.
# HOW: When the screen is black it asks for the drawing to stop, waits until
#   it has, frees what was loaded and ends the screen with the result 1.
# Entry: nothing. Exit: scene_signal is 1.
.section .text.SkillMenuFadeOut, "ax", @progbits
.globl SkillMenuFadeOut
SkillMenuFadeOut:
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
    b 3f
     sb $t1, %lo(drawing_off)($at)
1:
    jal ObjectsRun
     nop
    b 4f
     lw $ra, 0x14($sp)
2:
    lbu $t2, %lo(frames_free)($t2)
    li $at, 0x2
    bne $t2, $at, 4f
     lw $ra, 0x14($sp)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    lui $at, %hi(scene_signal)
    li $t3, 0x1
    sw $t3, %lo(scene_signal)($at)
    jal TaskResume
     li $a0, 0x2
    jal TaskEnd
     li $a0, 0x4
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
