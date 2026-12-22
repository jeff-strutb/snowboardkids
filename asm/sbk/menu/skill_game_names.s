# The course menu's list as the skill games have it: three courses for the
# speed and the shoot game, one for the trick game, and the way back.

.set noreorder
.set noat
.set nomacro

# @routine 8001C96C SkillCourseNamesDraw
# WHAT IT DOES: Draws the names in a skill game's course menu, each with its
#   number.
# HOW: The first name is another one in the trick game, and the last is the
#   way back, without a number. The chosen one blinks after A was pressed.
# Entry: the list. Exit: nothing.
.section .text.SkillCourseNamesDraw, "ax", @progbits
.globl SkillCourseNamesDraw
SkillCourseNamesDraw:
    addiu $sp, $sp, -0x60
    lui $v1, %hi(skill_game)
    addiu $v1, $v1, %lo(skill_game)
    lbu $t6, 0x0($v1)
    sw $fp, 0x48($sp)
    sw $s4, 0x38($sp)
    slti $at, $t6, 0x2
    move $s4, $a0
    sw $ra, 0x4C($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    beq $at, $zero, 1f
     move $fp, $a0
    b 2f
     li $v0, 0x2
1:
    move $v0, $zero
2:
    lbu $t7, 0x48($s4)
    move $s0, $zero
    blez $t7, 12f
     addiu $s7, $v0, 0x1
    lui $s6, %hi(choice_blink)
    lui $s5, %hi(course)
    lui $s3, %hi(loaded_blocks)
    addiu $s3, $s3, %lo(loaded_blocks)
    addiu $s5, $s5, %lo(course)
    addiu $s6, $s6, %lo(choice_blink)
    move $s1, $s4
3:
    lui $v1, %hi(skill_game)
    addiu $v1, $v1, %lo(skill_game)
    bne $s0, $zero, 6f
     move $s2, $zero
    lbu $t8, 0x0($v1)
    li $at, 0x2
    bne $t8, $at, 4f
     li $a3, 0x1C
    b 4f
     li $a3, 0x1D
4:
    lh $t9, 0x0($s5)
    nop
    bne $s0, $t9, 5f
     nop
    lbu $v0, 0x0($s6)
    nop
    blez $v0, 5f
     slti $at, $v0, 0x8
    beq $at, $zero, 5f
     andi $t0, $v0, 0x1
    beq $t0, $zero, 5f
     nop
    li $s2, 0xFF
5:
    lh $a0, 0x42($s3)
    jal MemoryAddress
     sh $a3, 0x54($sp)
    lh $a0, 0x18($s1)
    lh $a1, 0x2E($s1)
    lhu $a3, 0x54($sp)
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $s2, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    b 10f
     nop
6:
    bne $s0, $s7, 8f
     nop
    lh $t3, 0x0($s5)
    nop
    bne $s0, $t3, 7f
     nop
    lbu $v0, 0x0($s6)
    nop
    blez $v0, 7f
     slti $at, $v0, 0x8
    beq $at, $zero, 7f
     andi $t4, $v0, 0x1
    beq $t4, $zero, 7f
     nop
    li $s2, 0xFF
7:
    lh $a0, 0x42($s3)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s1)
    lh $a1, 0x2E($s1)
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sw $s2, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x20
    b 10f
     nop
8:
    lh $t7, 0x0($s5)
    nop
    bne $s0, $t7, 9f
     nop
    lbu $v0, 0x0($s6)
    nop
    blez $v0, 9f
     slti $at, $v0, 0x8
    beq $at, $zero, 9f
     andi $t8, $v0, 0x1
    beq $t8, $zero, 9f
     nop
    li $s2, 0xFF
9:
    lh $a0, 0x42($s3)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s1)
    lh $a1, 0x2E($s1)
    addiu $a3, $s0, 0x12
    andi $t9, $a3, 0xFFFF
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    move $a3, $t9
    sw $s2, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
10:
    beq $s0, $s7, 11f
     nop
    lh $a0, 0x42($s3)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s1)
    lh $a1, 0x2E($s1)
    addiu $a3, $s0, 0x29
    addiu $a0, $a0, -0x10
    sll $t2, $a0, 16
    andi $t4, $a3, 0xFFFF
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    move $a3, $t4
    sra $a0, $t2, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
11:
    lbu $t7, 0x48($fp)
    addiu $s0, $s0, 0x1
    slt $at, $s0, $t7
    bne $at, $zero, 3b
     addiu $s1, $s1, 0x2
12:
    lw $ra, 0x4C($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    lw $s5, 0x3C($sp)
    lw $s6, 0x40($sp)
    lw $s7, 0x44($sp)
    lw $fp, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 8001CC10 SkillCourseNamesUpdate
# WHAT IT DOES: Runs the names in a skill game's course menu, as
#   CourseNamesUpdate does the race's.
# HOW: When the last name is let in it makes the pictures and the board. When
#   the menu is left while a course is being confirmed, only the chosen name
#   is there to slide out.
# Entry: the list. Exit: nothing; it frees itself when the names are gone.
# @table 800E0BD0 SkillCourseNamesUpdate_table
.section .text.SkillCourseNamesUpdate, "ax", @progbits
.globl SkillCourseNamesUpdate
SkillCourseNamesUpdate:
    lui $t6, %hi(skill_game)
    lbu $t6, %lo(skill_game)($t6)
    addiu $sp, $sp, -0x28
    slti $at, $t6, 0x2
    sw $ra, 0x14($sp)
    move $a3, $a0
    beq $at, $zero, 1f
     move $a2, $a0
    b 2f
     li $t1, 0x2
1:
    move $t1, $zero
2:
    lbu $v0, 0x46($a3)
    nop
    sltiu $at, $v0, 0xB
    beq $at, $zero, 45f
     sll $t7, $v0, 2
    lui $at, %hi(SkillCourseNamesUpdate_table)
    addu $at, $at, $t7
    lw $t7, %lo(SkillCourseNamesUpdate_table)($at)
    nop
    jr $t7
     nop
3:
    lbu $t8, 0x48($a3)
    move $t0, $zero
    blez $t8, 6f
     move $v1, $zero
    move $v0, $a3
    li $a1, -0x7C
4:
    lh $a0, 0x18($v0)
    nop
    slti $at, $a0, -0x7C
    beq $at, $zero, 5f
     addiu $t9, $a0, 0x10
    sh $t9, 0x18($v0)
    lh $t2, 0x18($v0)
    addiu $t0, $t0, 0x1
    slti $at, $t2, -0x7C
    bne $at, $zero, 5f
     nop
    sh $a1, 0x18($v0)
5:
    lbu $t3, 0x48($a2)
    addiu $v1, $v1, 0x1
    slt $at, $v1, $t3
    bne $at, $zero, 4b
     addiu $v0, $v0, 0x2
6:
    lbu $t4, 0x47($a3)
    nop
    addiu $t6, $t4, 0x1
    andi $t7, $t6, 0x1
    bne $t7, $zero, 8f
     sb $t6, 0x47($a3)
    lbu $v0, 0x48($a3)
    addiu $a2, $t1, 0x2
    slt $at, $v0, $a2
    beq $at, $zero, 8f
     addiu $t8, $v0, 0x1
    andi $t9, $t8, 0xFF
    bne $a2, $t9, 8f
     sb $t8, 0x48($a3)
    lui $a0, %hi(CoursePictureFirstInit)
    addiu $a0, $a0, %lo(CoursePictureFirstInit)
    move $a1, $zero
    li $a2, 0x59
    sw $a3, 0x28($sp)
    jal ObjectMake
     sw $t0, 0x1C($sp)
    lui $t2, %hi(skill_game)
    lbu $t2, %lo(skill_game)($t2)
    lui $at, %hi(menu_object_c)
    sw $v0, %lo(menu_object_c)($at)
    lw $a3, 0x28($sp)
    lw $t0, 0x1C($sp)
    slti $at, $t2, 0x2
    beq $at, $zero, 7f
     lui $a0, %hi(CoursePictureSecondInit)
    addiu $a0, $a0, %lo(CoursePictureSecondInit)
    move $a1, $zero
    li $a2, 0x5A
    sw $a3, 0x28($sp)
    jal ObjectMake
     sw $t0, 0x1C($sp)
    lui $a0, %hi(CoursePictureThirdInit)
    addiu $a0, $a0, %lo(CoursePictureThirdInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x5B
    lw $a3, 0x28($sp)
    lw $t0, 0x1C($sp)
    nop
7:
    lui $a0, %hi(CoursePictureReturnInit)
    addiu $a0, $a0, %lo(CoursePictureReturnInit)
    move $a1, $zero
    li $a2, 0x5C
    sw $a3, 0x28($sp)
    jal ObjectMake
     sw $t0, 0x1C($sp)
    lui $a0, %hi(SkillCourseBoardInit)
    addiu $a0, $a0, %lo(SkillCourseBoardInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x62
    lw $a3, 0x28($sp)
    lw $t0, 0x1C($sp)
    nop
8:
    bne $t0, $zero, 9f
     li $t3, 0x1
    sb $t3, 0x46($a3)
9:
    lbu $v0, 0x46($a3)
    b 46f
     li $at, 0x9
10:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x7
    bne $v0, $at, 11f
     li $t4, 0x7
    sb $t4, 0x46($a3)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
11:
    li $at, 0x1
    bne $v0, $at, 12f
     li $t5, 0x2
    sb $t5, 0x46($a3)
12:
    lbu $v0, 0x46($a3)
    b 46f
     li $at, 0x9
13:
    lbu $t6, 0x48($a3)
    move $v1, $zero
    blez $t6, 16f
     lui $a1, %hi(course)
    addiu $a1, $a1, %lo(course)
14:
    lh $t7, 0x0($a1)
    sll $t8, $v1, 1
    beq $v1, $t7, 15f
     addu $v0, $a3, $t8
    lh $t9, 0x18($v0)
    nop
    addiu $t2, $t9, -0x20
    sh $t2, 0x18($v0)
15:
    lbu $t3, 0x48($a2)
    addiu $v1, $v1, 0x1
    slt $at, $v1, $t3
    bne $at, $zero, 14b
     nop
16:
    lui $a1, %hi(course)
    addiu $a1, $a1, %lo(course)
    lh $t4, 0x0($a1)
    nop
    beq $t4, $zero, 17f
     nop
    lh $t5, 0x18($a3)
    li $t6, 0x3
    slti $at, $t5, -0x103
    beq $at, $zero, 18f
     nop
    b 18f
     sb $t6, 0x46($a3)
17:
    lh $t7, 0x1A($a3)
    li $t8, 0x3
    slti $at, $t7, -0x103
    beq $at, $zero, 18f
     nop
    sb $t8, 0x46($a3)
18:
    lbu $v0, 0x46($a3)
    b 46f
     li $at, 0x9
19:
    lui $a1, %hi(course)
    addiu $a1, $a1, %lo(course)
    lh $t9, 0x0($a1)
    lbu $t4, 0x49($a3)
    sll $t2, $t9, 1
    addu $v0, $a3, $t2
    lh $t3, 0x2E($v0)
    lui $a0, %hi(RecordPanelInit)
    subu $t5, $t3, $t4
    sh $t5, 0x2E($v0)
    lh $t6, 0x0($a1)
    li $t9, -0x58
    sll $t7, $t6, 1
    addu $v0, $a3, $t7
    lh $t8, 0x2E($v0)
    li $t2, 0x4
    slti $at, $t8, -0x57
    beq $at, $zero, 20f
     addiu $a0, $a0, %lo(RecordPanelInit)
    sh $t9, 0x2E($v0)
    sb $t2, 0x46($a3)
    sw $a3, 0x28($sp)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x62
    lui $a0, %hi(StartSignInit)
    addiu $a0, $a0, %lo(StartSignInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $at, %hi(menu_object_b)
    lw $a3, 0x28($sp)
    sw $v0, %lo(menu_object_b)($at)
20:
    lbu $v0, 0x46($a3)
    b 46f
     li $at, 0x9
21:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x4
    bne $v0, $at, 22f
     li $t3, 0x5
    sb $t3, 0x46($a3)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
22:
    li $at, 0x7
    bne $v0, $at, 23f
     li $t4, 0xA
    sb $t4, 0x46($a3)
23:
    lbu $v0, 0x46($a3)
    b 46f
     li $at, 0x9
24:
    lui $a1, %hi(course)
    addiu $a1, $a1, %lo(course)
    lh $t5, 0x0($a1)
    lbu $t8, 0x49($a3)
    sll $t6, $t5, 1
    addu $v0, $a3, $t6
    lh $t7, 0x2E($v0)
    nop
    addu $t9, $t7, $t8
    sh $t9, 0x2E($v0)
    lbu $t4, 0x49($a3)
    lh $a0, 0x0($a1)
    lh $t3, 0x44($a3)
    multu $a0, $t4
    sll $t2, $a0, 1
    addu $v0, $a3, $t2
    lh $t6, 0x2E($v0)
    li $t7, 0x6
    mflo $t5
    addu $v1, $t3, $t5
    slt $at, $t6, $v1
    bne $at, $zero, 25f
     nop
    sh $v1, 0x2E($v0)
    sb $t7, 0x46($a3)
25:
    lbu $v0, 0x46($a3)
    b 46f
     li $at, 0x9
26:
    addiu $a2, $t1, 0x2
    blez $a2, 35f
     move $v1, $zero
    addiu $a1, $t1, 0x2
    andi $t8, $a1, 0x3
    beq $t8, $zero, 29f
     move $a0, $t8
    lui $a1, %hi(course)
    addiu $a1, $a1, %lo(course)
27:
    lh $t9, 0x0($a1)
    sll $t2, $v1, 1
    beq $v1, $t9, 28f
     addu $v0, $a3, $t2
    lh $t4, 0x18($v0)
    nop
    addiu $t3, $t4, 0x20
    sh $t3, 0x18($v0)
28:
    addiu $v1, $v1, 0x1
    bne $a0, $v1, 27b
     nop
    beq $v1, $a2, 35f
29:
     lui $a1, %hi(course)
    addiu $a1, $a1, %lo(course)
30:
    lh $a0, 0x0($a1)
    addiu $t8, $v1, 0x1
    beq $v1, $a0, 31f
     addiu $t3, $v1, 0x2
    sll $t5, $v1, 1
    addu $v0, $a3, $t5
    lh $t6, 0x18($v0)
    nop
    addiu $t7, $t6, 0x20
    sh $t7, 0x18($v0)
    lh $a0, 0x0($a1)
    nop
31:
    beq $t8, $a0, 32f
     sll $t9, $v1, 1
    addu $v0, $a3, $t9
    lh $t2, 0x1A($v0)
    nop
    addiu $t4, $t2, 0x20
    sh $t4, 0x1A($v0)
    lh $a0, 0x0($a1)
    nop
32:
    beq $t3, $a0, 33f
     addiu $t8, $v1, 0x3
    sll $t5, $v1, 1
    addu $v0, $a3, $t5
    lh $t6, 0x1C($v0)
    nop
    addiu $t7, $t6, 0x20
    sh $t7, 0x1C($v0)
    lh $a0, 0x0($a1)
    nop
33:
    beq $t8, $a0, 34f
     sll $t9, $v1, 1
    addu $v0, $a3, $t9
    lh $t2, 0x1E($v0)
    nop
    addiu $t4, $t2, 0x20
    sh $t4, 0x1E($v0)
34:
    addiu $v1, $v1, 0x4
    bne $v1, $a2, 30b
     nop
35:
    lui $a1, %hi(course)
    addiu $a1, $a1, %lo(course)
    lh $t3, 0x0($a1)
    li $t9, 0x5
    beq $t3, $zero, 36f
     nop
    lh $t5, 0x18($a3)
    li $t6, 0x1
    slti $at, $t5, -0x7C
    bne $at, $zero, 37f
     nop
    b 37f
     sb $t6, 0x46($a3)
36:
    lh $t7, 0x1A($a3)
    li $t8, 0x1
    slti $at, $t7, -0x7C
    bne $at, $zero, 37f
     nop
    sb $t8, 0x46($a3)
37:
    lbu $v0, 0x46($a3)
    li $at, 0x1
    bne $v0, $at, 45f
     lui $at, %hi(riders+0x8)
    sb $t9, %lo(riders+0x8)($at)
    lbu $v0, 0x46($a3)
    b 46f
     li $at, 0x9
38:
    lbu $t2, 0x48($a3)
    move $v1, $zero
    blez $t2, 40f
     move $v0, $a3
39:
    lh $t4, 0x18($v0)
    addiu $v1, $v1, 0x1
    addiu $t3, $t4, -0x20
    sh $t3, 0x18($v0)
    lbu $t5, 0x48($a3)
    addiu $v0, $v0, 0x2
    slt $at, $v1, $t5
    bne $at, $zero, 39b
     nop
40:
    lh $t6, 0x18($a3)
    li $t7, 0x8
    slti $at, $t6, -0x103
    beq $at, $zero, 41f
     nop
    sb $t7, 0x46($a3)
41:
    lbu $v0, 0x46($a3)
    b 46f
     li $at, 0x9
42:
    li $t8, 0x9
    sb $t8, 0x46($a3)
    b 45f
     andi $v0, $t8, 0xFF
43:
    lui $a1, %hi(course)
    addiu $a1, $a1, %lo(course)
    lh $t9, 0x0($a1)
    nop
    sll $t2, $t9, 1
    addu $v0, $a3, $t2
    lh $t4, 0x18($v0)
    li $t9, 0x8
    addiu $t3, $t4, -0x20
    sh $t3, 0x18($v0)
    lh $t5, 0x0($a1)
    nop
    sll $t6, $t5, 1
    addu $t7, $a3, $t6
    lh $t8, 0x18($t7)
    nop
    slti $at, $t8, -0x103
    beq $at, $zero, 44f
     nop
    sb $t9, 0x46($a3)
44:
    lbu $v0, 0x46($a3)
    nop
45:
    li $at, 0x9
46:
    bne $v0, $at, 47f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a3
    b 48f
     lw $ra, 0x14($sp)
47:
    lui $a1, %hi(SkillCourseNamesDraw)
    addiu $a1, $a1, %lo(SkillCourseNamesDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
48:
    addiu $sp, $sp, 0x28
    jr $ra
     nop
.section .rodata.SkillCourseNamesUpdate_table, "a", @progbits
SkillCourseNamesUpdate_table:
    .word 3b
    .word 10b
    .word 13b
    .word 19b
    .word 21b
    .word 24b
    .word 26b
    .word 38b
    .word 42b
    .word 45b
    .word 43b

# @routine 8001D254 SkillCourseNamesInit
# WHAT IT DOES: Sets up the list of names in a skill game's course menu, all
#   off the screen.
# HOW: Four entries, 0x18 apart.
# Entry: the list. Exit: nothing.
.section .text.SkillCourseNamesInit, "ax", @progbits
.globl SkillCourseNamesInit
SkillCourseNamesInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x58
    li $t7, 0x18
    sh $t6, 0x44($a0)
    lh $t8, 0x44($a0)
    lh $t9, 0x44($a0)
    sb $t7, 0x49($a0)
    andi $t0, $t7, 0xFF
    andi $t3, $t7, 0xFF
    andi $t7, $t7, 0xFF
    sh $t8, 0x2E($a0)
    lh $t2, 0x44($a0)
    lh $t6, 0x44($a0)
    sll $t8, $t7, 2
    li $v1, -0x104
    addu $t1, $t9, $t0
    subu $t8, $t8, $t7
    sll $t4, $t3, 1
    li $t0, 0x1
    lui $a1, %hi(SkillCourseNamesUpdate)
    addu $t5, $t2, $t4
    addu $t9, $t6, $t8
    sh $t9, 0x34($a0)
    sh $t5, 0x32($a0)
    sh $t1, 0x30($a0)
    sh $v1, 0x1A($a0)
    sh $v1, 0x1C($a0)
    sh $v1, 0x1E($a0)
    sh $v1, 0x18($a0)
    sb $zero, 0x47($a0)
    sb $t0, 0x48($a0)
    sb $zero, 0x46($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SkillCourseNamesUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
