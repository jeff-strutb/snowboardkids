# The screen where the course is chosen.

.set noreorder
.set noat
.set nomacro

# @routine 80005C70 CourseSelectReturn
# WHAT IT DOES: Goes on to the choosing of the course from a screen that has
#   the pictures loaded.
# HOW: Finds the highest rank among the players, takes the list of courses it
#   opens, or the short lists of the game skill_course_menu marks, and turns the
#   course in course into its place on the list.
# Entry: nothing. Exit: nothing; the next frame runs CourseSelectRun. course_list
#   the list, course_count its length.
.section .text.CourseSelectReturn, "ax", @progbits
.globl CourseSelectReturn
CourseSelectReturn:
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    li $a0, 0x2
    jal SongPlay
     sw $zero, 0x18($t6)
    lui $a0, %hi(SkillCourseNamesInit)
    addiu $a0, $a0, %lo(SkillCourseNamesInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $v0, %hi(current_task)
    addiu $v0, $v0, %lo(current_task)
    lw $t7, 0x0($v0)
    lui $at, %hi(choice_blink)
    sw $zero, 0x1C($t7)
    sb $zero, %lo(choice_blink)($at)
    lui $at, %hi(menu_cancelled)
    sb $zero, %lo(menu_cancelled)($at)
    lui $at, %hi(riders+0x8)
    sb $zero, %lo(riders+0x8)($at)
    lui $at, %hi(menu_hold_frames)
    sh $zero, %lo(menu_hold_frames)($at)
    lui $at, %hi(menu_question_step)
    sh $zero, %lo(menu_question_step)($at)
    lw $t8, 0x0($v0)
    lui $a1, %hi(player_count)
    lbu $a1, %lo(player_count)($a1)
    lw $t9, 0x18($t8)
    lui $at, %hi(screen_dark)
    move $v1, $zero
    blez $a1, 3f
     sh $t9, %lo(screen_dark)($at)
    sll $t2, $a1, 4
    subu $t2, $t2, $a1
    sll $t2, $t2, 3
    addu $t2, $t2, $a1
    sll $t2, $t2, 5
    subu $t2, $t2, $a1
    lui $t1, %hi(save_records)
    addiu $v0, $t1, %lo(save_records)
    sll $t2, $t2, 3
    lui $a2, %hi(extra_courses)
    addiu $a2, $a2, %lo(extra_courses)
    addu $a0, $t2, $v0
1:
    lbu $v1, 0x4C($v0)
    lbu $t3, 0x0($a2)
    addiu $v0, $v0, 0x78F8
    slt $at, $t3, $v1
    beq $at, $zero, 2f
     sltu $at, $v0, $a0
    sb $v1, 0x0($a2)
    sltu $at, $v0, $a0
2:
    bne $at, $zero, 1b
     nop
    move $v1, $zero
3:
    lui $at, %hi(menu_object_a)
    sw $zero, %lo(menu_object_a)($at)
    lui $at, %hi(menu_object_b)
    sw $zero, %lo(menu_object_b)($at)
    lui $at, %hi(menu_object_c)
    lui $a0, %hi(CourseSelectRun)
    sw $zero, %lo(menu_object_c)($at)
    addiu $a0, $a0, %lo(CourseSelectRun)
    move $a1, $zero
    jal TaskSetStep
     sw $v1, 0x1C($sp)
    jal ObjectsRun
     nop
    lui $t4, %hi(skill_course_menu)
    lbu $t4, %lo(skill_course_menu)($t4)
    li $v0, 0x1
    lw $v1, 0x1C($sp)
    lui $a2, %hi(extra_courses)
    bne $v0, $t4, 6f
     addiu $a2, $a2, %lo(extra_courses)
    lui $t5, %hi(skill_game)
    lbu $t5, %lo(skill_game)($t5)
    lui $t0, %hi(course)
    slti $at, $t5, 0x2
    beq $at, $zero, 4f
     addiu $t0, $t0, %lo(course)
    lui $t6, %hi(skill_course_list)
    lui $t0, %hi(course)
    addiu $t6, $t6, %lo(skill_course_list)
    lui $at, %hi(course_list)
    addiu $t0, $t0, %lo(course)
    sw $t6, %lo(course_list)($at)
    lh $a1, 0x0($t0)
    li $a0, 0x9
    beq $a0, $a1, 5f
     nop
    beq $a1, $zero, 5f
     nop
    beq $v0, $a1, 5f
     nop
    sh $a0, 0x0($t0)
    lh $a1, 0x0($t0)
    b 7f
     li $a3, -0x1
4:
    lui $t7, %hi(trick_course_list)
    addiu $t7, $t7, %lo(trick_course_list)
    lui $at, %hi(course_list)
    sw $t7, %lo(course_list)($at)
    li $t8, 0x7
    sh $t8, 0x0($t0)
    lh $a1, 0x0($t0)
    nop
5:
    b 7f
     li $a3, -0x1
6:
    lbu $t9, 0x0($a2)
    lui $t1, %hi(course_lists)
    sll $t2, $t9, 2
    subu $t2, $t2, $t9
    sll $t2, $t2, 2
    subu $t2, $t2, $t9
    sll $t2, $t2, 1
    addiu $t1, $t1, %lo(course_lists)
    lui $t0, %hi(course)
    addu $t3, $t2, $t1
    lui $at, %hi(course_list)
    addiu $t0, $t0, %lo(course)
    sw $t3, %lo(course_list)($at)
    lh $a1, 0x0($t0)
    li $a3, -0x1
    bne $a3, $a1, 7f
     li $a0, 0x9
    sh $a0, 0x0($t0)
    lh $a1, 0x0($t0)
    nop
7:
    lui $a2, %hi(course_list)
    lw $a2, %lo(course_list)($a2)
    li $a0, 0xA
    move $v0, $a2
8:
    lh $t4, 0x0($v0)
    nop
    bne $a1, $t4, 9f
     nop
    b 10f
     sh $v1, 0x0($t0)
9:
    addiu $v1, $v1, 0x1
    bne $v1, $a0, 8b
     addiu $v0, $v0, 0x2
10:
    lui $a0, %hi(course_count)
    addiu $a0, $a0, %lo(course_count)
    sh $zero, 0x0($a0)
    move $v0, $zero
    move $v1, $a2
    li $a1, 0x14
11:
    lh $t5, 0x0($v1)
    addiu $v0, $v0, 0x2
    beq $a3, $t5, 12f
     nop
    lhu $t6, 0x0($a0)
    addiu $v1, $v1, 0x2
    addiu $t7, $t6, 0x1
    bne $v0, $a1, 11b
     sh $t7, 0x0($a0)
12:
    lui $v0, %hi(course_menu)
    addiu $v0, $v0, %lo(course_menu)
    lw $ra, 0x14($sp)
    sb $zero, 0x0($v0)
    sb $zero, 0x1($v0)
    sb $zero, 0x2($v0)
    sh $zero, 0x4($v0)
    sb $zero, 0x6($v0)
    sb $zero, 0x7($v0)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80005F18 CourseSelectSetup
# WHAT IT DOES: Sets up the choosing of the course from nothing.
# HOW: Loads the pictures and makes the backdrop's object; the second game has
#   one picture and one object more and does not fade in. The rest as
#   CourseSelectReturn.
# Entry: nothing. Exit: nothing; the next frame runs CourseSelectRun.
.section .text.CourseSelectSetup, "ax", @progbits
.globl CourseSelectSetup
CourseSelectSetup:
    addiu $sp, $sp, -0x30
    sw $ra, 0x24($sp)
    jal SongPlay
     li $a0, 0x2
    jal ViewsReset
     nop
    lui $at, %hi(D_800E09A0)
    lwc1 $f4, %lo(D_800E09A0)($at)       # 1.33333337f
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
    lui $at, %hi(draw_wait_length)
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5C                        # 0x005C0000
    sb $zero, %lo(draw_wait_length)($at)
    addiu $a1, $a1, 0x5320
    addiu $a0, $a0, 0x1ED0
    jal FileLoadPacked
     li $a2, 0x21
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
    lui $t9, %hi(menu_mode)
    lbu $t9, %lo(menu_mode)($t9)
    li $at, 0x1
    bne $t9, $at, 1f
     lui $v0, %hi(current_task)
    lui $a0, 0x5D                        # 0x005D0000
    lui $a1, 0x5D                        # 0x005D0000
    addiu $a1, $a1, 0x4280
    addiu $a0, $a0, -0x32C0
    jal FileLoadPacked
     li $a2, 0x25
    lui $a0, %hi(SkillCourseNamesInit)
    addiu $a0, $a0, %lo(SkillCourseNamesInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $v0, %hi(current_task)
    addiu $v0, $v0, %lo(current_task)
    lw $t1, 0x0($v0)
    b 2f
     sw $zero, 0x18($t1)
1:
    addiu $v0, $v0, %lo(current_task)
    lw $t3, 0x0($v0)
    li $t2, 0xFF
    sw $t2, 0x18($t3)
2:
    lw $t4, 0x0($v0)
    lui $at, %hi(choice_blink)
    sw $zero, 0x1C($t4)
    sb $zero, %lo(choice_blink)($at)
    lui $at, %hi(menu_cancelled)
    sb $zero, %lo(menu_cancelled)($at)
    lui $at, %hi(scene_signal)
    sw $zero, %lo(scene_signal)($at)
    lui $at, %hi(riders+0x8)
    sb $zero, %lo(riders+0x8)($at)
    lui $at, %hi(menu_hold_frames)
    sh $zero, %lo(menu_hold_frames)($at)
    lui $at, %hi(menu_question_step)
    sh $zero, %lo(menu_question_step)($at)
    lw $t5, 0x0($v0)
    lui $a1, %hi(player_count)
    lbu $a1, %lo(player_count)($a1)
    lw $t6, 0x18($t5)
    lui $at, %hi(screen_dark)
    move $v1, $zero
    blez $a1, 5f
     sh $t6, %lo(screen_dark)($at)
    sll $t8, $a1, 4
    subu $t8, $t8, $a1
    sll $t8, $t8, 3
    addu $t8, $t8, $a1
    sll $t8, $t8, 5
    subu $t8, $t8, $a1
    lui $t7, %hi(save_records)
    addiu $v0, $t7, %lo(save_records)
    sll $t8, $t8, 3
    lui $a2, %hi(extra_courses)
    addiu $a2, $a2, %lo(extra_courses)
    addu $a0, $t8, $v0
3:
    lbu $v1, 0x4C($v0)
    lbu $t9, 0x0($a2)
    addiu $v0, $v0, 0x78F8
    slt $at, $t9, $v1
    beq $at, $zero, 4f
     sltu $at, $v0, $a0
    sb $v1, 0x0($a2)
    sltu $at, $v0, $a0
4:
    bne $at, $zero, 3b
     nop
    move $v1, $zero
5:
    lui $at, %hi(menu_object_a)
    sw $zero, %lo(menu_object_a)($at)
    lui $at, %hi(menu_object_b)
    sw $zero, %lo(menu_object_b)($at)
    lui $at, %hi(menu_object_c)
    lui $a0, %hi(CourseSelectRun)
    sw $zero, %lo(menu_object_c)($at)
    addiu $a0, $a0, %lo(CourseSelectRun)
    move $a1, $zero
    jal TaskSetStep
     sw $v1, 0x2C($sp)
    lui $t1, %hi(skill_course_menu)
    lbu $t1, %lo(skill_course_menu)($t1)
    lw $v1, 0x2C($sp)
    lui $a2, %hi(extra_courses)
    li $at, 0x1
    bne $t1, $at, 8f
     addiu $a2, $a2, %lo(extra_courses)
    lui $t2, %hi(skill_game)
    lbu $t2, %lo(skill_game)($t2)
    lui $t0, %hi(course)
    slti $at, $t2, 0x2
    beq $at, $zero, 6f
     addiu $t0, $t0, %lo(course)
    lui $t3, %hi(skill_course_list)
    lui $t0, %hi(course)
    addiu $t3, $t3, %lo(skill_course_list)
    lui $at, %hi(course_list)
    addiu $t0, $t0, %lo(course)
    sw $t3, %lo(course_list)($at)
    lh $a1, 0x0($t0)
    li $v0, 0x9
    beq $v0, $a1, 7f
     nop
    beq $a1, $zero, 7f
     li $at, 0x1
    beq $a1, $at, 7f
     nop
    sh $v0, 0x0($t0)
    lh $a1, 0x0($t0)
    b 9f
     li $a3, -0x1
6:
    lui $t4, %hi(trick_course_list)
    addiu $t4, $t4, %lo(trick_course_list)
    lui $at, %hi(course_list)
    sw $t4, %lo(course_list)($at)
    li $t5, 0x7
    sh $t5, 0x0($t0)
    lh $a1, 0x0($t0)
    nop
7:
    b 9f
     li $a3, -0x1
8:
    lbu $t6, 0x0($a2)
    lui $t7, %hi(course_lists)
    sll $t8, $t6, 2
    subu $t8, $t8, $t6
    sll $t8, $t8, 2
    subu $t8, $t8, $t6
    sll $t8, $t8, 1
    addiu $t7, $t7, %lo(course_lists)
    lui $t0, %hi(course)
    addu $t9, $t8, $t7
    lui $at, %hi(course_list)
    addiu $t0, $t0, %lo(course)
    sw $t9, %lo(course_list)($at)
    lh $a1, 0x0($t0)
    li $a3, -0x1
    bne $a3, $a1, 9f
     li $v0, 0x9
    sh $v0, 0x0($t0)
    lh $a1, 0x0($t0)
    nop
9:
    lui $a2, %hi(course_list)
    lw $a2, %lo(course_list)($a2)
    li $a0, 0xA
    move $v0, $a2
10:
    lh $t1, 0x0($v0)
    nop
    bne $a1, $t1, 11f
     nop
    b 12f
     sh $v1, 0x0($t0)
11:
    addiu $v1, $v1, 0x1
    bne $v1, $a0, 10b
     addiu $v0, $v0, 0x2
12:
    lui $a0, %hi(course_count)
    addiu $a0, $a0, %lo(course_count)
    sh $zero, 0x0($a0)
    move $v0, $zero
    move $v1, $a2
    li $a1, 0x14
13:
    lh $t2, 0x0($v1)
    addiu $v0, $v0, 0x2
    beq $a3, $t2, 14f
     nop
    lhu $t3, 0x0($a0)
    addiu $v1, $v1, 0x2
    addiu $t4, $t3, 0x1
    bne $v0, $a1, 13b
     sh $t4, 0x0($a0)
14:
    lui $v0, %hi(course_menu)
    addiu $v0, $v0, %lo(course_menu)
    sb $zero, 0x0($v0)
    sb $zero, 0x1($v0)
    sb $zero, 0x2($v0)
    sh $zero, 0x4($v0)
    sb $zero, 0x6($v0)
    jal ObjectsRun
     sb $zero, 0x7($v0)
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 800062F8 CourseSelectFromGame
# WHAT IT DOES: Sets up the choosing of the course after the choosing of the
#   game.
# HOW: With one player the pictures are there already and only the objects are
#   made; with more they are loaded. The rest as CourseSelectReturn.
# Entry: nothing. Exit: nothing; the next frame runs CourseSelectRun.
.section .text.CourseSelectFromGame, "ax", @progbits
.globl CourseSelectFromGame
CourseSelectFromGame:
    addiu $sp, $sp, -0x30
    sw $ra, 0x24($sp)
    jal SongPlay
     li $a0, 0x2
    lui $t6, %hi(player_count)
    lbu $t6, %lo(player_count)($t6)
    nop
    slti $at, $t6, 0x2
    bne $at, $zero, 1f
     nop
    jal ViewsReset
     nop
    lui $at, %hi(D_800E09A4)
    lwc1 $f4, %lo(D_800E09A4)($at)       # 1.33333337f
    li $t7, 0xD0
    li $t8, 0x140
    li $t9, 0xF0
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lui $at, %hi(draw_wait_length)
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5C                        # 0x005C0000
    sb $zero, %lo(draw_wait_length)($at)
    addiu $a1, $a1, 0x5320
    addiu $a0, $a0, 0x1ED0
    jal FileLoadPacked
     li $a2, 0x21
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
    lui $v0, %hi(current_task)
    addiu $v0, $v0, %lo(current_task)
    lw $t2, 0x0($v0)
    li $t1, 0xFF
    b 2f
     sw $t1, 0x18($t2)
1:
    lui $t3, %hi(current_task)
    lw $t3, %lo(current_task)($t3)
    lui $a0, %hi(CourseNamesInit)
    addiu $a0, $a0, %lo(CourseNamesInit)
    move $a1, $zero
    li $a2, 0x63
    jal ObjectMake
     sw $zero, 0x18($t3)
    lui $v0, %hi(current_task)
    addiu $v0, $v0, %lo(current_task)
2:
    lw $t4, 0x0($v0)
    lui $at, %hi(choice_blink)
    sw $zero, 0x1C($t4)
    sb $zero, %lo(choice_blink)($at)
    lui $at, %hi(menu_cancelled)
    sb $zero, %lo(menu_cancelled)($at)
    lui $at, %hi(scene_signal)
    sw $zero, %lo(scene_signal)($at)
    lui $at, %hi(riders+0x8)
    sb $zero, %lo(riders+0x8)($at)
    lui $at, %hi(menu_hold_frames)
    sh $zero, %lo(menu_hold_frames)($at)
    lui $at, %hi(menu_question_step)
    sh $zero, %lo(menu_question_step)($at)
    lw $t5, 0x0($v0)
    lui $at, %hi(screen_dark)
    lw $t6, 0x18($t5)
    lui $a1, %hi(player_count)
    sh $t6, %lo(screen_dark)($at)
    lui $at, %hi(menu_object_a)
    sw $zero, %lo(menu_object_a)($at)
    lui $at, %hi(menu_object_b)
    lbu $a1, %lo(player_count)($a1)
    sw $zero, %lo(menu_object_b)($at)
    lui $at, %hi(menu_object_c)
    sw $zero, %lo(menu_object_c)($at)
    blez $a1, 5f
     move $v1, $zero
    sll $t8, $a1, 4
    subu $t8, $t8, $a1
    sll $t8, $t8, 3
    addu $t8, $t8, $a1
    sll $t8, $t8, 5
    subu $t8, $t8, $a1
    lui $t7, %hi(save_records)
    addiu $v0, $t7, %lo(save_records)
    sll $t8, $t8, 3
    lui $a2, %hi(extra_courses)
    addiu $a2, $a2, %lo(extra_courses)
    addu $a0, $t8, $v0
3:
    lbu $v1, 0x4C($v0)
    lbu $t9, 0x0($a2)
    addiu $v0, $v0, 0x78F8
    slt $at, $t9, $v1
    beq $at, $zero, 4f
     sltu $at, $v0, $a0
    sb $v1, 0x0($a2)
    sltu $at, $v0, $a0
4:
    bne $at, $zero, 3b
     nop
    move $v1, $zero
5:
    lui $a0, %hi(CourseSelectRun)
    addiu $a0, $a0, %lo(CourseSelectRun)
    move $a1, $zero
    jal TaskSetStep
     sw $v1, 0x2C($sp)
    lui $t1, %hi(skill_course_menu)
    lbu $t1, %lo(skill_course_menu)($t1)
    li $v0, 0x1
    lw $v1, 0x2C($sp)
    lui $a2, %hi(extra_courses)
    bne $v0, $t1, 8f
     addiu $a2, $a2, %lo(extra_courses)
    lui $t2, %hi(skill_game)
    lbu $t2, %lo(skill_game)($t2)
    lui $t0, %hi(course)
    slti $at, $t2, 0x2
    beq $at, $zero, 6f
     addiu $t0, $t0, %lo(course)
    lui $t3, %hi(skill_course_list)
    lui $t0, %hi(course)
    addiu $t3, $t3, %lo(skill_course_list)
    lui $at, %hi(course_list)
    addiu $t0, $t0, %lo(course)
    sw $t3, %lo(course_list)($at)
    lh $a1, 0x0($t0)
    li $a0, 0x9
    beq $a0, $a1, 7f
     nop
    beq $a1, $zero, 7f
     nop
    beq $v0, $a1, 7f
     nop
    sh $a0, 0x0($t0)
    lh $a1, 0x0($t0)
    b 9f
     li $a3, -0x1
6:
    lui $t4, %hi(trick_course_list)
    addiu $t4, $t4, %lo(trick_course_list)
    lui $at, %hi(course_list)
    sw $t4, %lo(course_list)($at)
    li $t5, 0x7
    sh $t5, 0x0($t0)
    lh $a1, 0x0($t0)
    nop
7:
    b 9f
     li $a3, -0x1
8:
    lbu $t6, 0x0($a2)
    lui $t7, %hi(course_lists)
    sll $t8, $t6, 2
    subu $t8, $t8, $t6
    sll $t8, $t8, 2
    subu $t8, $t8, $t6
    sll $t8, $t8, 1
    addiu $t7, $t7, %lo(course_lists)
    lui $t0, %hi(course)
    addu $t9, $t8, $t7
    lui $at, %hi(course_list)
    addiu $t0, $t0, %lo(course)
    sw $t9, %lo(course_list)($at)
    lh $a1, 0x0($t0)
    li $a3, -0x1
    bne $a3, $a1, 9f
     li $a0, 0x9
    sh $a0, 0x0($t0)
    lh $a1, 0x0($t0)
    nop
9:
    lui $a2, %hi(course_list)
    lw $a2, %lo(course_list)($a2)
    li $a0, 0xA
    move $v0, $a2
10:
    lh $t1, 0x0($v0)
    nop
    bne $a1, $t1, 11f
     nop
    b 12f
     sh $v1, 0x0($t0)
11:
    addiu $v1, $v1, 0x1
    bne $v1, $a0, 10b
     addiu $v0, $v0, 0x2
12:
    lui $a0, %hi(course_count)
    addiu $a0, $a0, %lo(course_count)
    sh $zero, 0x0($a0)
    move $v0, $zero
    move $v1, $a2
    li $a1, 0x14
13:
    lh $t2, 0x0($v1)
    addiu $v0, $v0, 0x2
    beq $a3, $t2, 14f
     nop
    lhu $t3, 0x0($a0)
    addiu $v1, $v1, 0x2
    addiu $t4, $t3, 0x1
    bne $v0, $a1, 13b
     sh $t4, 0x0($a0)
14:
    lui $v0, %hi(course_menu)
    addiu $v0, $v0, %lo(course_menu)
    sb $zero, 0x0($v0)
    sb $zero, 0x1($v0)
    sb $zero, 0x2($v0)
    sh $zero, 0x4($v0)
    sb $zero, 0x6($v0)
    jal ObjectsRun
     sb $zero, 0x7($v0)
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 800066CC CourseSelectRun
# WHAT IT DOES: Takes the choice of the course.
# HOW: Up and down move along the list, whose end mark is one more line: the
#   way back. A choice counts only when every line has been drawn, which the
#   objects tell by scene_signal. The eighth frame after it tells the objects to
#   leave.
# Entry: nothing. Exit: nothing; course the place on the list.
.section .text.CourseSelectRun, "ax", @progbits
.globl CourseSelectRun
CourseSelectRun:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x18($t6)
    lui $t3, %hi(riders+0x8)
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
    lui $a0, %hi(CourseNamesInit)
    sw $v0, 0x18($t8)
    lw $t9, 0x0($v1)
    addiu $a0, $a0, %lo(CourseNamesInit)
    lw $t2, 0x18($t9)
    move $a1, $zero
    bne $t2, $zero, 21f
     nop
    jal ObjectMake
     li $a2, 0x63
    b 21f
     nop
1:
    lbu $t3, %lo(riders+0x8)($t3)
    lui $v0, %hi(choice_blink)
    bne $t3, $zero, 20f
     nop
    lbu $v0, %lo(choice_blink)($v0)
    lui $at, %hi(choice_blink)
    bne $v0, $zero, 17f
     addiu $t4, $v0, 0x1
    lui $t4, %hi(course_menu)
    lbu $t4, %lo(course_menu)($t4)
    li $at, 0x1
    bne $t4, $at, 16f
     lui $a0, %hi(buttons_held)
    lui $v1, %hi(course)
    lh $v1, %lo(course)($v1)
    lw $a0, %lo(buttons_held)($a0)
    lui $a3, 0x1                         # 0x00010800
    ori $a3, $a3, 0x800
    sll $t1, $v1, 16
    sra $t5, $t1, 16
    and $v0, $a0, $a3
    bne $v0, $zero, 2f
     move $t1, $t5
    lui $t0, 0x2                         # 0x00020400
    ori $t0, $t0, 0x400
    and $t6, $a0, $t0
    bne $t6, $zero, 2f
     lui $at, %hi(menu_hold_frames)
    sh $zero, %lo(menu_hold_frames)($at)
2:
    lui $a2, %hi(buttons_pressed)
    lw $a2, %lo(buttons_pressed)($a2)
    lui $a1, %hi(menu_hold_frames)
    lhu $a1, %lo(menu_hold_frames)($a1)
    lui $t0, 0x2                         # 0x00020400
    and $t7, $a2, $a3
    bne $t7, $zero, 3f
     ori $t0, $t0, 0x400
    beq $v0, $zero, 6f
     slti $at, $a1, 0xB
    bne $at, $zero, 6f
     move $v0, $a1
    li $at, 0x3
    div $zero, $v0, $at
    mfhi $t8
    bne $t8, $zero, 7f
     and $t3, $a2, $t0
3:
    bne $a1, $zero, 4f
     addiu $t2, $v1, -0x1
    addiu $a1, $a1, 0x1
    andi $t9, $a1, 0xFFFF
    move $a1, $t9
4:
    blez $v1, 5f
     lui $at, %hi(course)
    sh $t2, %lo(course)($at)
    lui $v1, %hi(course)
    lh $v1, %lo(course)($v1)
    nop
5:
    lui $at, %hi(menu_hold_frames)
    b 10f
     sh $a1, %lo(menu_hold_frames)($at)
6:
    and $t3, $a2, $t0
7:
    bne $t3, $zero, 8f
     lui $at, %hi(menu_hold_frames)
    and $t4, $a0, $t0
    beq $t4, $zero, 10f
     sh $a1, %lo(menu_hold_frames)($at)
    lui $at, %hi(menu_hold_frames)
    sh $a1, %lo(menu_hold_frames)($at)
    slti $at, $a1, 0xB
    bne $at, $zero, 10f
     lui $at, %hi(menu_hold_frames)
    sh $a1, %lo(menu_hold_frames)($at)
    li $at, 0x3
    div $zero, $a1, $at
    mfhi $t5
    bne $t5, $zero, 10f
8:
     lui $at, %hi(menu_hold_frames)
    bne $a1, $zero, 9f
     sh $a1, %lo(menu_hold_frames)($at)
    addiu $t6, $a1, 0x1
    lui $at, %hi(menu_hold_frames)
    sh $t6, %lo(menu_hold_frames)($at)
9:
    lui $t7, %hi(course_list)
    lw $t7, %lo(course_list)($t7)
    sll $t8, $v1, 1
    addu $t9, $t7, $t8
    lh $t2, 0x0($t9)
    li $at, -0x1
    beq $t2, $at, 10f
     addiu $t3, $v1, 0x1
    lui $at, %hi(course)
    sh $t3, %lo(course)($at)
    lui $v1, %hi(course)
    lh $v1, %lo(course)($v1)
    nop
10:
    lui $a1, %hi(menu_hold_frames)
    lhu $a1, %lo(menu_hold_frames)($a1)
    lui $at, %hi(menu_hold_frames)
    beq $a1, $zero, 11f
     li $a0, 0x19
    addiu $a1, $a1, 0x1
    andi $t4, $a1, 0xFFFF
    sh $t4, %lo(menu_hold_frames)($at)
    ori $at, $zero, 0xFFFF
    bne $t4, $at, 11f
     li $a1, 0xC
    lui $at, %hi(menu_hold_frames)
    sh $a1, %lo(menu_hold_frames)($at)
11:
    beq $t1, $v1, 12f
     nop
    jal SoundPlay
     li $a1, 0x32
12:
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    lui $t7, %hi(scene_signal)
    andi $t5, $v0, 0x1000
    bne $t5, $zero, 13f
     andi $t6, $v0, 0x8000
    beq $t6, $zero, 15f
13:
     lui $t8, %hi(course_count)
    lhu $t8, %lo(course_count)($t8)
    lw $t7, %lo(scene_signal)($t7)
    addiu $t9, $t8, 0x1
    bne $t7, $t9, 15f
     li $a0, 0x1
    jal SoundPlay
     li $a1, 0x32
    lui $t3, %hi(course)
    lh $t3, %lo(course)($t3)
    lui $t2, %hi(course_list)
    lw $t2, %lo(course_list)($t2)
    sll $t4, $t3, 1
    addu $t5, $t2, $t4
    lh $t6, 0x0($t5)
    li $at, -0x1
    beq $t6, $at, 14f
     li $t3, 0x2
    li $t8, 0x1
    lui $at, %hi(choice_blink)
    sb $t8, %lo(choice_blink)($at)
    lui $at, %hi(course_menu+0x4)
    li $t7, 0x2
    li $t9, 0x100
    sb $t7, %lo(course_menu)($at)
    b 16f
     sh $t9, %lo(course_menu+0x4)($at)
14:
    lui $at, %hi(course_menu+0x4)
    li $t2, 0x100
    sb $t3, %lo(course_menu)($at)
    sh $t2, %lo(course_menu+0x4)($at)
    lui $at, %hi(riders+0x8)
    li $t4, 0x7
    lui $a0, %hi(CourseSelectBack)
    sb $t4, %lo(riders+0x8)($at)
    addiu $a0, $a0, %lo(CourseSelectBack)
    jal TaskSetStep
     move $a1, $zero
    jal SongStop
     li $a0, 0x8
    b 16f
     nop
15:
    andi $t5, $v0, 0x4000
    beq $t5, $zero, 16f
     lui $t6, %hi(scene_signal)
    lui $t8, %hi(course_count)
    lhu $t8, %lo(course_count)($t8)
    lw $t6, %lo(scene_signal)($t6)
    addiu $t7, $t8, 0x1
    bne $t6, $t7, 16f
     li $a0, 0x1
    jal SoundPlay
     li $a1, 0x32
    lui $at, %hi(course_menu+0x4)
    li $t9, 0x2
    li $t3, 0x100
    sb $t9, %lo(course_menu)($at)
    sh $t3, %lo(course_menu+0x4)($at)
    lui $at, %hi(riders+0x8)
    li $t2, 0x7
    lui $a0, %hi(CourseSelectBack)
    sb $t2, %lo(riders+0x8)($at)
    addiu $a0, $a0, %lo(CourseSelectBack)
    jal TaskSetStep
     move $a1, $zero
    jal SongStop
     li $a0, 0x8
16:
    lui $v1, %hi(choice_blink)
    lbu $v1, %lo(choice_blink)($v1)
    b 18f
     li $at, 0x8
17:
    sb $t4, %lo(choice_blink)($at)
    lui $v1, %hi(choice_blink)
    lbu $v1, %lo(choice_blink)($v1)
    nop
    li $at, 0x8
18:
    bne $v1, $at, 20f
     lui $t5, %hi(course_list)
    lui $t8, %hi(course)
    lh $t8, %lo(course)($t8)
    lw $t5, %lo(course_list)($t5)
    sll $t6, $t8, 1
    addu $t7, $t5, $t6
    lh $t9, 0x0($t7)
    li $at, -0x1
    bne $t9, $at, 19f
     li $t2, 0x1
    li $t3, 0x2
    lui $at, %hi(riders+0x8)
    lui $a0, %hi(CourseSelectBack)
    sb $t3, %lo(riders+0x8)($at)
    addiu $a0, $a0, %lo(CourseSelectBack)
    jal TaskSetStep
     move $a1, $zero
    jal SongStop
     li $a0, 0x8
    b 20f
     nop
19:
    lui $at, %hi(riders+0x8)
    sb $t2, %lo(riders+0x8)($at)
20:
    lui $t4, %hi(course_menu+0x1)
    lbu $t4, %lo(course_menu+0x1)($t4)
    lui $a0, %hi(CourseSelectConfirm)
    slti $at, $t4, 0x2
    bne $at, $zero, 21f
     addiu $a0, $a0, %lo(CourseSelectConfirm)
    jal TaskSetStep
     move $a1, $zero
21:
    lui $at, %hi(scene_signal)
    jal ObjectsRun
     sw $zero, %lo(scene_signal)($at)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80006AE8 CourseSelectConfirm
# WHAT IT DOES: Shows the course chosen and asks whether it is the one.
# HOW: A brings the question up, B goes back to the list. Of its two answers the
#   first goes on; the second, or B, goes back. While the objects leave it
#   waits for them, then starts the list again or ends the screen.
# Entry: nothing. Exit: nothing.
.section .text.CourseSelectConfirm, "ax", @progbits
.globl CourseSelectConfirm
CourseSelectConfirm:
    lui $v1, %hi(riders)
    addiu $v1, $v1, %lo(riders)
    lbu $v0, 0x8($v1)
    addiu $sp, $sp, -0x18
    slti $at, $v0, 0x3
    beq $at, $zero, 13f
     sw $ra, 0x14($sp)
    lui $a3, %hi(course_menu)
    addiu $a3, $a3, %lo(course_menu)
    lbu $v0, 0x1($a3)
    li $at, 0x2
    beq $v0, $at, 1f
     li $a0, 0x3
    beq $v0, $a0, 4f
     lui $a2, %hi(menu_question_step)
    li $a0, 0x4
    beq $v0, $a0, 10f
     nop
    b 15f
     nop
1:
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    li $t7, 0x3
    andi $t6, $v0, 0x4000
    beq $t6, $zero, 2f
     andi $t8, $v0, 0x8000
    sb $t7, 0x8($v1)
    li $a0, 0x1
    jal SoundPlay
     li $a1, 0x32
    b 15f
     nop
2:
    bne $t8, $zero, 3f
     andi $t9, $v0, 0x1000
    beq $t9, $zero, 15f
3:
     li $a0, 0x1
    jal SoundPlay
     li $a1, 0x32
    lui $a3, %hi(course_menu)
    li $t0, 0x1
    lui $at, %hi(menu_question_step)
    addiu $a3, $a3, %lo(course_menu)
    sh $t0, %lo(menu_question_step)($at)
    li $t1, 0x3
    lui $a0, %hi(OptionDrawerInit)
    sb $t1, 0x1($a3)
    addiu $a0, $a0, %lo(OptionDrawerInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x61
    b 15f
     nop
4:
    addiu $a2, $a2, %lo(menu_question_step)
    lh $v1, 0x0($a2)
    lui $v0, %hi(buttons_pressed)
    slti $at, $v1, 0x3
    bne $at, $zero, 15f
     nop
    lw $v0, %lo(buttons_pressed)($v0)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    and $t2, $v0, $at
    beq $t2, $zero, 5f
     lui $at, 0x2                         # 0x00020000
    beq $a0, $v1, 5f
     addiu $t3, $v1, -0x1
    sh $t3, 0x0($a2)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    b 7f
     andi $t6, $v0, 0x8000
5:
    ori $at, $at, 0x400
    and $t4, $v0, $at
    beq $t4, $zero, 6f
     li $a0, 0x4
    beq $a0, $v1, 6f
     addiu $t5, $v1, 0x1
    sh $t5, 0x0($a2)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    nop
6:
    andi $t6, $v0, 0x8000
7:
    bne $t6, $zero, 8f
     andi $t7, $v0, 0x1000
    beq $t7, $zero, 9f
     andi $t1, $v0, 0x4000
8:
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $t8, %hi(menu_question_step)
    lh $t8, %lo(menu_question_step)($t8)
    lui $a3, %hi(course_menu)
    lui $at, %hi(menu_question_step)
    addiu $t9, $t8, 0x2
    addiu $a3, $a3, %lo(course_menu)
    sh $t9, %lo(menu_question_step)($at)
    li $t0, 0x4
    b 15f
     sb $t0, 0x1($a3)
9:
    beq $t1, $zero, 15f
     li $a0, 0x1
    jal SoundPlay
     li $a1, 0x32
    lui $a3, %hi(course_menu)
    li $t2, 0x6
    lui $at, %hi(menu_question_step)
    addiu $a3, $a3, %lo(course_menu)
    sh $t2, %lo(menu_question_step)($at)
    li $t3, 0x4
    b 15f
     sb $t3, 0x1($a3)
10:
    lbu $t4, 0x7($a3)
    lui $v0, %hi(menu_question_step)
    bne $a0, $t4, 15f
     addiu $v0, $v0, %lo(menu_question_step)
    lh $t5, 0x0($v0)
    li $at, 0x6
    bne $t5, $at, 11f
     li $t7, 0x7
    li $t6, 0x3
    b 12f
     sb $t6, 0x8($v1)
11:
    sb $t7, 0x8($v1)
12:
    b 15f
     sh $zero, 0x0($v0)
13:
    li $at, 0x6
    bne $v0, $at, 14f
     lui $a0, %hi(CourseSelectRun)
    sb $zero, 0x8($v1)
    lui $at, %hi(choice_blink)
    sb $zero, %lo(choice_blink)($at)
    addiu $a0, $a0, %lo(CourseSelectRun)
    jal TaskSetStep
     move $a1, $zero
    lui $a3, %hi(course_menu)
    addiu $a3, $a3, %lo(course_menu)
    li $t8, 0x1
    li $t9, 0x100
    sb $t8, 0x0($a3)
    sh $t9, 0x4($a3)
    sb $zero, 0x6($a3)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
14:
    li $at, 0x8
    bne $v0, $at, 15f
     lui $a0, %hi(CourseSelectLeave)
    addiu $a0, $a0, %lo(CourseSelectLeave)
    jal TaskSetStep
     move $a1, $zero
15:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80006D70 CourseSelectBack
# WHAT IT DOES: Goes back from the choosing of the course.
# HOW: Waits for the objects to be gone. With one player straight to the
#   choosing of the game (or SkillMenuReturn when skill_course_menu is set), with more
#   by a fade.
# Entry: nothing. Exit: nothing; for one player course is a course again.
.section .text.CourseSelectBack, "ax", @progbits
.globl CourseSelectBack
CourseSelectBack:
    lui $t6, %hi(riders+0x8)
    lbu $t6, %lo(riders+0x8)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x8
    bne $t6, $at, 4f
     sw $ra, 0x14($sp)
    lui $t7, %hi(player_count)
    lbu $t7, %lo(player_count)($t7)
    lui $a0, %hi(CourseSelectLeave)
    slti $at, $t7, 0x2
    bne $at, $zero, 1f
     lui $t0, %hi(skill_course_menu)
    addiu $a0, $a0, %lo(CourseSelectLeave)
    jal TaskSetStep
     move $a1, $zero
    li $t8, 0x1
    lui $at, %hi(scene_signal)
    sw $t8, %lo(scene_signal)($at)
    lui $at, %hi(menu_cancelled)
    li $t9, 0x1
    b 4f
     sb $t9, %lo(menu_cancelled)($at)
1:
    lbu $t0, %lo(skill_course_menu)($t0)
    lui $a0, %hi(SkillMenuReturn)
    bne $t0, $zero, 2f
     addiu $a0, $a0, %lo(SkillMenuReturn)
    lui $a0, %hi(GameSelectReturn)
    addiu $a0, $a0, %lo(GameSelectReturn)
    jal TaskSetStep
     move $a1, $zero
    b 3f
     nop
2:
    jal TaskSetStep
     move $a1, $zero
3:
    lui $v0, %hi(course)
    addiu $v0, $v0, %lo(course)
    lh $t2, 0x0($v0)
    lui $t1, %hi(course_list)
    lw $t1, %lo(course_list)($t1)
    sll $t3, $t2, 1
    addu $t4, $t1, $t3
    lh $t5, 0x0($t4)
    lui $at, %hi(scene_signal)
    sh $t5, 0x0($v0)
    sw $zero, %lo(scene_signal)($at)
4:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80006E3C CourseSelectLeave
# WHAT IT DOES: Leaves the choosing of the course.
# HOW: Fades out; once the last frame is off the screen, wakes the task that
#   set this one up and ends it. The place on
#   the list becomes the course.
# Entry: nothing. Exit: nothing; course the course, or -1 for the way back.
.section .text.CourseSelectLeave, "ax", @progbits
.globl CourseSelectLeave
CourseSelectLeave:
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
    lui $v0, %hi(course)
    lui $at, %hi(draw_wait_length)
    addiu $v0, $v0, %lo(course)
    sb $zero, %lo(draw_wait_length)($at)
    lh $t4, 0x0($v0)
    lui $t3, %hi(course_list)
    lw $t3, %lo(course_list)($t3)
    sll $t5, $t4, 1
    addu $t6, $t3, $t5
    lh $t7, 0x0($t6)
    li $a0, 0x2
    jal TaskResume
     sh $t7, 0x0($v0)
    jal TaskEnd
     li $a0, 0x4
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
