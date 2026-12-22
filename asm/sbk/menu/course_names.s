# The course menu's list: the names of the courses that are open, and the way
# back as the last entry. The race's and the time attack's.

.set noreorder
.set noat
.set nomacro

# @routine 8001BD70 CourseNamesDraw
# WHAT IT DOES: Draws the names in the course menu, each with its number or
#   the place the player once took there.
# HOW: The first and the last name have sprites of their own. The chosen one
#   blinks after A was pressed. The place shows for one player only and is
#   coloured by it. The skill games' lists are looked up here too, though
#   another object draws those, and with other bounds than the menu's.
# Entry: the list. Exit: nothing.
.section .text.CourseNamesDraw, "ax", @progbits
.globl CourseNamesDraw
CourseNamesDraw:
    addiu $sp, $sp, -0x68
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    sw $s4, 0x38($sp)
    move $s4, $a0
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    beq $v0, $zero, 1f
     sw $a0, 0x64($sp)
    li $at, 0x2
    bne $v0, $at, 2f
     lui $t0, %hi(skill_game)
1:
    lui $t6, %hi(extra_courses)
    lbu $t6, %lo(extra_courses)($t6)
    lui $t8, %hi(course_lists)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 1
    addiu $t8, $t8, %lo(course_lists)
    addu $t9, $t7, $t8
    b 4f
     sw $t9, 0x60($sp)
2:
    lbu $t0, %lo(skill_game)($t0)
    lui $t2, %hi(trick_course_list)
    slti $at, $t0, 0x3
    bne $at, $zero, 3f
     addiu $t2, $t2, %lo(trick_course_list)
    lui $t1, %hi(skill_course_list)
    addiu $t1, $t1, %lo(skill_course_list)
    b 4f
     sw $t1, 0x60($sp)
3:
    sw $t2, 0x60($sp)
4:
    lbu $t3, 0x48($s4)
    move $s2, $zero
    blez $t3, 15f
     move $s7, $zero
    lui $fp, %hi(course_count)
    lui $s6, %hi(choice_blink)
    lui $s5, %hi(course)
    lui $s3, %hi(loaded_blocks)
    addiu $s3, $s3, %lo(loaded_blocks)
    addiu $s5, $s5, %lo(course)
    addiu $s6, $s6, %lo(choice_blink)
    addiu $fp, $fp, %lo(course_count)
    move $s0, $s4
5:
    bne $s2, $zero, 7f
     move $s1, $zero
    lh $t4, 0x0($s5)
    nop
    bne $s2, $t4, 6f
     nop
    lbu $v0, 0x0($s6)
    nop
    blez $v0, 6f
     slti $at, $v0, 0x8
    beq $at, $zero, 6f
     andi $t5, $v0, 0x1
    beq $t5, $zero, 6f
     nop
    li $s1, 0xFF
6:
    lh $a0, 0x42($s3)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x2E($s0)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x1C
    b 12f
     lhu $t0, 0x0($fp)
7:
    lhu $v0, 0x0($fp)
    lui $t0, %hi(player_count)
    bne $s2, $v0, 10f
     nop
    lh $t8, 0x0($s5)
    nop
    bne $v0, $t8, 8f
     nop
    lbu $v0, 0x0($s6)
    nop
    blez $v0, 8f
     slti $at, $v0, 0x8
    beq $at, $zero, 8f
     andi $t9, $v0, 0x1
    beq $t9, $zero, 8f
     nop
    li $s1, 0xFF
8:
    lbu $t0, %lo(player_count)($t0)
    li $at, 0x1
    bne $t0, $at, 9f
     nop
    lh $a0, 0x42($s3)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x2E($s0)
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x1B
    b 12f
     lhu $t0, 0x0($fp)
9:
    lh $a0, 0x42($s3)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x2E($s0)
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x1E
    b 12f
     lhu $t0, 0x0($fp)
10:
    lh $t5, 0x0($s5)
    nop
    bne $s2, $t5, 11f
     nop
    lbu $v0, 0x0($s6)
    nop
    blez $v0, 11f
     slti $at, $v0, 0x8
    beq $at, $zero, 11f
     andi $t6, $v0, 0x1
    beq $t6, $zero, 11f
     nop
    li $s1, 0xFF
11:
    lh $a0, 0x42($s3)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x2E($s0)
    addiu $a3, $s2, 0x12
    andi $t7, $a3, 0xFFFF
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    move $a3, $t7
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lhu $t0, 0x0($fp)
12:
    lui $t1, %hi(player_count)
    beq $s2, $t0, 14f
     lw $t8, 0x64($sp)
    lbu $t1, %lo(player_count)($t1)
    li $at, 0x1
    bne $t1, $at, 13f
     nop
    lw $t2, 0x60($sp)
    lui $t4, %hi(best_places)
    addu $v1, $t2, $s7
    lh $t3, 0x0($v1)
    nop
    addu $t4, $t4, $t3
    lbu $t4, %lo(best_places)($t4)
    nop
    beq $t4, $zero, 13f
     nop
    lh $a0, 0x48($s3)
    jal MemoryAddress
     sw $v1, 0x50($sp)
    lh $a0, 0x18($s0)
    lh $a1, 0x2E($s0)
    lw $v1, 0x50($sp)
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t0, 0x0($v1)
    lui $t1, %hi(best_places)
    addu $t1, $t1, $t0
    lbu $t1, %lo(best_places)($t1)
    addiu $a3, $s2, 0x1A
    addiu $a0, $a0, -0x10
    sll $t5, $a0, 16
    andi $t7, $a3, 0xFFFF
    addiu $t2, $t1, 0x6
    sw $t2, 0x1C($sp)
    move $a3, $t7
    sra $a0, $t5, 16
    jal SheetSpriteDraw
     move $a2, $v0
    b 14f
     lw $t8, 0x64($sp)
13:
    lh $a0, 0x42($s3)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x2E($s0)
    addiu $a3, $s2, 0x29
    addiu $a0, $a0, -0x10
    sll $t3, $a0, 16
    andi $t5, $a3, 0xFFFF
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    move $a3, $t5
    sra $a0, $t3, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $t8, 0x64($sp)
14:
    addiu $s2, $s2, 0x1
    lbu $t9, 0x48($t8)
    addiu $s7, $s7, 0x2
    slt $at, $s2, $t9
    bne $at, $zero, 5b
     addiu $s0, $s0, 0x2
15:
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
     addiu $sp, $sp, 0x68

# @routine 8001C158 CourseNamesUpdate
# WHAT IT DOES: Runs the course menu's names: slides them in, clears all but
#   the chosen one away and lifts that to the top while the player confirms,
#   puts the list back if he does not, slides it out when the menu is left.
# HOW: When the last name is let in the pictures are made, one for each open
#   course and one for the way back. When the chosen name is at the top, the
#   objects that show the course and ask the player are made; the time attack
#   has others than the race. The menu's stage is 1 for chosen, 4 for refused,
#   5 for the list being whole again, 7 for left.
# Entry: the list. Exit: nothing; it frees itself when the names are gone.
# @table 800E0BB0 CourseNamesUpdate_table
.section .text.CourseNamesUpdate, "ax", @progbits
.globl CourseNamesUpdate
CourseNamesUpdate:
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    lbu $v0, 0x46($a0)
    move $a3, $a0
    sltiu $at, $v0, 0x8
    beq $at, $zero, 38f
     move $a2, $a0
    sll $t6, $v0, 2
    lui $at, %hi(CourseNamesUpdate_table)
    addu $at, $at, $t6
    lw $t6, %lo(CourseNamesUpdate_table)($at)
    nop
    jr $t6
     nop
1:
    lbu $t7, 0x48($a3)
    move $t0, $zero
    blez $t7, 4f
     move $v1, $zero
    move $v0, $a3
    li $a1, -0x7C
2:
    lh $a0, 0x18($v0)
    nop
    slti $at, $a0, -0x7C
    beq $at, $zero, 3f
     addiu $t8, $a0, 0x10
    sh $t8, 0x18($v0)
    lh $t9, 0x18($v0)
    addiu $t0, $t0, 0x1
    slti $at, $t9, -0x7C
    bne $at, $zero, 3f
     nop
    sh $a1, 0x18($v0)
3:
    lbu $t1, 0x48($a2)
    addiu $v1, $v1, 0x1
    slt $at, $v1, $t1
    bne $at, $zero, 2b
     addiu $v0, $v0, 0x2
4:
    lbu $t2, 0x47($a3)
    lui $a1, %hi(course_count)
    addiu $t4, $t2, 0x1
    andi $t5, $t4, 0x1
    bne $t5, $zero, 6f
     sb $t4, 0x47($a3)
    addiu $a1, $a1, %lo(course_count)
    lhu $t6, 0x0($a1)
    lbu $v0, 0x48($a3)
    addiu $t7, $t6, 0x1
    slt $at, $v0, $t7
    beq $at, $zero, 6f
     addiu $t8, $v0, 0x1
    sb $t8, 0x48($a3)
    lhu $t9, 0x0($a1)
    andi $t2, $t8, 0xFF
    addiu $t1, $t9, 0x1
    bne $t1, $t2, 6f
     lui $a0, %hi(CoursePictureFirstInit)
    addiu $a0, $a0, %lo(CoursePictureFirstInit)
    move $a1, $zero
    li $a2, 0x58
    sw $a3, 0x28($sp)
    jal ObjectMake
     sw $t0, 0x1C($sp)
    lui $at, %hi(menu_object_c)
    lui $a0, %hi(CoursePictureSecondInit)
    sw $v0, %lo(menu_object_c)($at)
    addiu $a0, $a0, %lo(CoursePictureSecondInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x59
    lui $a0, %hi(CoursePictureThirdInit)
    addiu $a0, $a0, %lo(CoursePictureThirdInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x5A
    lui $a0, %hi(CoursePictureFourthInit)
    addiu $a0, $a0, %lo(CoursePictureFourthInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x5B
    lui $a0, %hi(CoursePictureFifthInit)
    addiu $a0, $a0, %lo(CoursePictureFifthInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x5C
    lui $a0, %hi(CoursePictureSixthInit)
    addiu $a0, $a0, %lo(CoursePictureSixthInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x5D
    lui $t3, %hi(extra_courses)
    lbu $t3, %lo(extra_courses)($t3)
    lw $a3, 0x28($sp)
    lw $t0, 0x1C($sp)
    beq $t3, $zero, 5f
     lui $a0, %hi(CoursePictureSeventhInit)
    addiu $a0, $a0, %lo(CoursePictureSeventhInit)
    move $a1, $zero
    li $a2, 0x5E
    sw $a3, 0x28($sp)
    jal ObjectMake
     sw $t0, 0x1C($sp)
    lui $t4, %hi(extra_courses)
    lbu $t4, %lo(extra_courses)($t4)
    lw $a3, 0x28($sp)
    lw $t0, 0x1C($sp)
    slti $at, $t4, 0x2
    bne $at, $zero, 5f
     lui $a0, %hi(CoursePictureEighthInit)
    addiu $a0, $a0, %lo(CoursePictureEighthInit)
    move $a1, $zero
    li $a2, 0x5F
    sw $a3, 0x28($sp)
    jal ObjectMake
     sw $t0, 0x1C($sp)
    lui $t5, %hi(extra_courses)
    lbu $t5, %lo(extra_courses)($t5)
    lw $a3, 0x28($sp)
    lw $t0, 0x1C($sp)
    slti $at, $t5, 0x3
    bne $at, $zero, 5f
     lui $a0, %hi(CoursePictureNinthInit)
    addiu $a0, $a0, %lo(CoursePictureNinthInit)
    move $a1, $zero
    li $a2, 0x60
    sw $a3, 0x28($sp)
    jal ObjectMake
     sw $t0, 0x1C($sp)
    lw $a3, 0x28($sp)
    lw $t0, 0x1C($sp)
    nop
5:
    lui $a0, %hi(CoursePictureReturnInit)
    addiu $a0, $a0, %lo(CoursePictureReturnInit)
    move $a1, $zero
    li $a2, 0x61
    sw $a3, 0x28($sp)
    jal ObjectMake
     sw $t0, 0x1C($sp)
    lw $a3, 0x28($sp)
    lw $t0, 0x1C($sp)
    nop
6:
    bne $t0, $zero, 7f
     li $t6, 0x1
    sb $t6, 0x46($a3)
7:
    lbu $v0, 0x46($a3)
    b 39f
     li $at, 0x7
8:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x1
    bne $v0, $at, 9f
     li $t7, 0x2
    sb $t7, 0x46($a3)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
9:
    li $at, 0x7
    bne $v0, $at, 10f
     li $t8, 0x7
    sb $t8, 0x46($a3)
10:
    lbu $v0, 0x46($a3)
    b 39f
     li $at, 0x7
11:
    lui $a1, %hi(course)
    addiu $a1, $a1, %lo(course)
    lh $a0, 0x0($a1)
    li $at, 0x1
    beq $a0, $zero, 12f
     li $v1, 0x3
    lh $t9, 0x18($a3)
    lui $a0, %hi(course)
    addiu $t1, $t9, -0x20
    sh $t1, 0x18($a3)
    lh $a0, %lo(course)($a0)
    nop
12:
    beq $a0, $at, 13f
     li $a1, 0xB
    lh $t2, 0x1A($a3)
    lui $a0, %hi(course)
    addiu $t3, $t2, -0x20
    sh $t3, 0x1A($a3)
    lh $a0, %lo(course)($a0)
    nop
13:
    li $at, 0x2
    beq $a0, $at, 14f
     nop
    lh $t4, 0x1C($a3)
    lui $a0, %hi(course)
    addiu $t5, $t4, -0x20
    sh $t5, 0x1C($a3)
    lh $a0, %lo(course)($a0)
    nop
14:
    beq $v1, $a0, 15f
     addiu $t9, $v1, 0x1
    sll $t6, $v1, 1
    addu $v0, $a3, $t6
    lh $t7, 0x18($v0)
    lui $a0, %hi(course)
    addiu $t8, $t7, -0x20
    sh $t8, 0x18($v0)
    lh $a0, %lo(course)($a0)
    nop
15:
    beq $t9, $a0, 16f
     addiu $t4, $v1, 0x2
    sll $t1, $v1, 1
    addu $v0, $a3, $t1
    lh $t2, 0x1A($v0)
    lui $a0, %hi(course)
    addiu $t3, $t2, -0x20
    sh $t3, 0x1A($v0)
    lh $a0, %lo(course)($a0)
    nop
16:
    beq $t4, $a0, 17f
     addiu $t8, $v1, 0x3
    sll $t5, $v1, 1
    addu $v0, $a3, $t5
    lh $t6, 0x1C($v0)
    lui $a0, %hi(course)
    addiu $t7, $t6, -0x20
    sh $t7, 0x1C($v0)
    lh $a0, %lo(course)($a0)
    nop
17:
    beq $t8, $a0, 18f
     sll $t9, $v1, 1
    addu $v0, $a3, $t9
    lh $t1, 0x1E($v0)
    lui $a0, %hi(course)
    addiu $t2, $t1, -0x20
    sh $t2, 0x1E($v0)
    lh $a0, %lo(course)($a0)
    nop
18:
    addiu $v1, $v1, 0x4
    bne $v1, $a1, 14b
     nop
    beq $a0, $zero, 19f
     nop
    lh $t3, 0x18($a3)
    li $t4, 0x3
    slti $at, $t3, -0x103
    beq $at, $zero, 20f
     nop
    b 20f
     sb $t4, 0x46($a3)
19:
    lh $t5, 0x1A($a3)
    li $t6, 0x3
    slti $at, $t5, -0x103
    beq $at, $zero, 20f
     nop
    sb $t6, 0x46($a3)
20:
    lbu $v0, 0x46($a3)
    b 39f
     li $at, 0x7
21:
    lui $a1, %hi(course)
    addiu $a1, $a1, %lo(course)
    lh $t7, 0x0($a1)
    lbu $t1, 0x49($a3)
    sll $t8, $t7, 1
    addu $v0, $a3, $t8
    lh $t9, 0x2E($v0)
    li $t6, -0x60
    subu $t2, $t9, $t1
    sh $t2, 0x2E($v0)
    lh $t3, 0x0($a1)
    li $t7, 0x4
    sll $t4, $t3, 1
    addu $v0, $a3, $t4
    lh $t5, 0x2E($v0)
    lui $t8, %hi(menu_mode)
    slti $at, $t5, -0x5F
    beq $at, $zero, 23f
     nop
    sh $t6, 0x2E($v0)
    sb $t7, 0x46($a3)
    lbu $t8, %lo(menu_mode)($t8)
    li $at, 0x2
    bne $t8, $at, 22f
     lui $a0, %hi(CoursePrizesInit)
    lui $a0, %hi(StartSignInit)
    addiu $a0, $a0, %lo(StartSignInit)
    move $a1, $zero
    li $a2, 0x62
    jal ObjectMake
     sw $a3, 0x28($sp)
    lui $at, %hi(menu_object_b)
    lui $a0, %hi(RecordPanelInit)
    sw $v0, %lo(menu_object_b)($at)
    addiu $a0, $a0, %lo(RecordPanelInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lw $a3, 0x28($sp)
    b 24f
     lbu $v0, 0x46($a3)
22:
    addiu $a0, $a0, %lo(CoursePrizesInit)
    move $a1, $zero
    li $a2, 0x61
    jal ObjectMake
     sw $a3, 0x28($sp)
    lui $a0, %hi(CourseBoardInit)
    addiu $a0, $a0, %lo(CourseBoardInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x62
    lw $a3, 0x28($sp)
    nop
23:
    lbu $v0, 0x46($a3)
24:
    b 39f
     li $at, 0x7
25:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x4
    bne $v0, $at, 26f
     li $t9, 0x5
    sb $t9, 0x46($a3)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
26:
    li $at, 0x7
    bne $v0, $at, 27f
     li $t1, 0x7
    sb $t1, 0x46($a3)
27:
    lbu $v0, 0x46($a3)
    b 39f
     li $at, 0x7
28:
    lui $a1, %hi(course)
    addiu $a1, $a1, %lo(course)
    lh $t2, 0x0($a1)
    lbu $t5, 0x49($a3)
    sll $t3, $t2, 1
    addu $v0, $a3, $t3
    lh $t4, 0x2E($v0)
    li $t3, 0x6
    addu $t6, $t4, $t5
    sh $t6, 0x2E($v0)
    lbu $t9, 0x49($a3)
    lh $a0, 0x0($a1)
    lh $t8, 0x44($a3)
    multu $a0, $t9
    sll $t7, $a0, 1
    addu $v0, $a3, $t7
    lh $t2, 0x2E($v0)
    mflo $t1
    addu $v1, $t8, $t1
    slt $at, $t2, $v1
    bne $at, $zero, 29f
     nop
    sh $v1, 0x2E($v0)
    sb $t3, 0x46($a3)
29:
    lbu $v0, 0x46($a3)
    b 39f
     li $at, 0x7
30:
    lui $a1, %hi(course_count)
    addiu $a1, $a1, %lo(course_count)
    lhu $a0, 0x0($a1)
    lui $a1, %hi(course)
    addiu $a0, $a0, 0x1
    blez $a0, 33f
     move $v1, $zero
    addiu $a1, $a1, %lo(course)
31:
    lh $t4, 0x0($a1)
    sll $t5, $v1, 1
    beq $v1, $t4, 32f
     addu $v0, $a3, $t5
    lh $t6, 0x18($v0)
    lui $a0, %hi(course_count)
    addiu $t7, $t6, 0x20
    sh $t7, 0x18($v0)
    lhu $a0, %lo(course_count)($a0)
    nop
    addiu $a0, $a0, 0x1
32:
    addiu $v1, $v1, 0x1
    slt $at, $v1, $a0
    bne $at, $zero, 31b
     nop
33:
    lui $a1, %hi(course)
    addiu $a1, $a1, %lo(course)
    lh $t9, 0x0($a1)
    li $t4, 0x5
    beq $t9, $zero, 34f
     nop
    lh $t8, 0x18($a3)
    li $t1, 0x1
    slti $at, $t8, -0x7C
    bne $at, $zero, 35f
     nop
    b 35f
     sb $t1, 0x46($a3)
34:
    lh $t2, 0x1A($a3)
    li $t3, 0x1
    slti $at, $t2, -0x7C
    bne $at, $zero, 35f
     nop
    sb $t3, 0x46($a3)
35:
    lbu $v0, 0x46($a3)
    li $at, 0x1
    bne $v0, $at, 38f
     lui $at, %hi(riders+0x8)
    sb $t4, %lo(riders+0x8)($at)
    lbu $v0, 0x46($a3)
    b 39f
     li $at, 0x7
36:
    lui $a1, %hi(course_count)
    addiu $a1, $a1, %lo(course_count)
    lhu $t5, 0x0($a1)
    move $v1, $zero
    addiu $t6, $t5, 0x1
    blez $t6, 39f
     li $at, 0x7
    move $v0, $a3
37:
    lh $t7, 0x18($v0)
    addiu $v1, $v1, 0x1
    addiu $t9, $t7, -0x20
    sh $t9, 0x18($v0)
    lhu $t8, 0x0($a1)
    addiu $v0, $v0, 0x2
    addiu $t1, $t8, 0x1
    slt $at, $v1, $t1
    bne $at, $zero, 37b
     nop
    lbu $v0, 0x46($a3)
    nop
38:
    li $at, 0x7
39:
    bne $v0, $at, 40f
     lui $a0, %hi(front_draw_list)
    lh $t2, 0x18($a3)
    nop
    slti $at, $t2, -0x103
    beq $at, $zero, 40f
     nop
    jal ObjectFree
     move $a0, $a3
    b 41f
     lw $ra, 0x14($sp)
40:
    lui $a1, %hi(CourseNamesDraw)
    addiu $a1, $a1, %lo(CourseNamesDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
41:
    addiu $sp, $sp, 0x28
    jr $ra
     nop
.section .rodata.CourseNamesUpdate_table, "a", @progbits
CourseNamesUpdate_table:
    .word 1b
    .word 8b
    .word 11b
    .word 21b
    .word 25b
    .word 28b
    .word 30b
    .word 36b

# @routine 8001C83C CourseNamesInit
# WHAT IT DOES: Sets up the course menu's list of names, all off the screen.
# HOW: The more courses are open, the higher the list starts and the closer
#   the names stand.
# Entry: the list. Exit: nothing.
.section .text.CourseNamesInit, "ax", @progbits
.globl CourseNamesInit
CourseNamesInit:
    lui $v0, %hi(extra_courses)
    lbu $v0, %lo(extra_courses)($v0)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    bne $v0, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t0, 0x18
    b 4f
     li $a2, -0x50
1:
    li $at, 0x1
    bne $v0, $at, 2f
     li $t0, 0x16
    b 4f
     li $a2, -0x54
2:
    li $at, 0x2
    bne $v0, $at, 3f
     li $t0, 0x13
    li $t0, 0x16
    b 4f
     li $a2, -0x60
3:
    li $a2, -0x60
4:
    li $a1, -0x104
    sll $t7, $t0, 1
    addu $t8, $a2, $t7
    addu $t6, $a2, $t0
    sh $a2, 0x44($s0)
    sb $t0, 0x49($s0)
    sh $t6, 0x30($s0)
    sh $t8, 0x32($s0)
    sh $a1, 0x18($s0)
    sh $a1, 0x1A($s0)
    sh $a1, 0x1C($s0)
    move $a0, $t0
    sh $a2, 0x2E($s0)
    li $v1, 0x3
    addiu $v0, $s0, 0x6
    li $a3, 0xB
5:
    multu $v1, $a0
    addiu $t2, $v1, 0x1
    addiu $t5, $v1, 0x2
    addiu $t8, $v1, 0x3
    addiu $v1, $v1, 0x4
    sh $a1, 0x1A($v0)
    sh $a1, 0x1C($v0)
    sh $a1, 0x1E($v0)
    addiu $v0, $v0, 0x8
    sh $a1, 0x10($v0)
    mflo $t9
    addu $t1, $a2, $t9
    sh $t1, 0x26($v0)
    multu $t2, $a0
    mflo $t3
    addu $t4, $a2, $t3
    sh $t4, 0x28($v0)
    multu $t5, $a0
    mflo $t6
    addu $t7, $a2, $t6
    sh $t7, 0x2A($v0)
    multu $t8, $a0
    mflo $t9
    addu $t1, $a2, $t9
    bne $v1, $a3, 5b
     sh $t1, 0x2C($v0)
    li $t2, 0x1
    lui $a1, %hi(CourseNamesUpdate)
    sb $zero, 0x47($s0)
    sb $t2, 0x48($s0)
    sb $zero, 0x46($s0)
    addiu $a1, $a1, %lo(CourseNamesUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
