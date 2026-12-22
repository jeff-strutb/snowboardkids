# What stands before the course menu's pictures: the cursor, the heading, the
# course's facts, the prizes, the board and the text about the course.

.set noreorder
.set noat
.set nomacro

# @routine 80020AE0 CourseCursorDraw
# WHAT IT DOES: Draws the course menu's cursor behind the name it is on.
# HOW: One sprite with its own alpha; none once a course has been taken.
# Entry: the cursor. Exit: nothing.
.section .text.CourseCursorDraw, "ax", @progbits
.globl CourseCursorDraw
CourseCursorDraw:
    addiu $sp, $sp, -0x38
    sw $ra, 0x34($sp)
    sw $s0, 0x30($sp)
    lbu $t6, 0x1E($a0)
    move $s0, $a0
    slti $at, $t6, 0x3
    beq $at, $zero, 1f
     lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    lbu $t8, 0x20($s0)
    lh $t0, 0x1A($s0)
    multu $t7, $t8
    lh $a0, 0x18($s0)
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t5, 0x1C($s0)
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x12
    sw $t5, 0x1C($sp)
    mflo $t9
    addu $a1, $t0, $t9
    sll $t1, $a1, 16
    jal SheetSpriteDrawLit
     sra $a1, $t1, 16
1:
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80020B70 CourseCursorUpdate
# WHAT IT DOES: Runs the course menu's cursor: fades it in, pulses it, holds
#   it when a course is chosen and hides it when the names move.
# HOW: Others may set state, alpha and phase through course_menu; the cursor
#   leaves its state there each frame. The pulse takes 9 from alpha for 16
#   frames and gives it back for 16.
# Entry: the cursor. Exit: nothing; it frees itself when the menu is left.
.section .text.CourseCursorUpdate, "ax", @progbits
.globl CourseCursorUpdate
CourseCursorUpdate:
    addiu $sp, $sp, -0x18
    lui $a3, %hi(course_menu)
    addiu $a3, $a3, %lo(course_menu)
    sw $ra, 0x14($sp)
    lbu $a1, 0x1E($a0)
    lbu $v0, 0x0($a3)
    move $a2, $a0
    beq $a1, $v0, 1f
     move $v1, $a1
    sb $v0, 0x1E($a0)
    lh $t6, 0x4($a3)
    andi $a1, $v0, 0xFF
    sh $t6, 0x1C($a0)
    lbu $t7, 0x6($a3)
    move $v1, $a1
    sb $t7, 0x1F($a0)
1:
    beq $v1, $zero, 2f
     move $v0, $v1
    li $v1, 0x1
    beq $v0, $v1, 4f
     li $at, 0x2
    beq $v0, $at, 7f
     li $at, 0x3
    beq $v0, $at, 8f
     lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    b 9f
     nop
2:
    lh $t8, 0x1C($a2)
    li $t1, 0x100
    addiu $t9, $t8, 0x26
    sh $t9, 0x1C($a2)
    lh $t0, 0x1C($a2)
    li $t2, 0x1
    slti $at, $t0, 0x100
    bne $at, $zero, 3f
     lui $v0, %hi(riders+0x8)
    sh $t1, 0x1C($a2)
    sb $t2, 0x1E($a2)
3:
    lbu $a1, 0x1E($a2)
    lbu $v0, %lo(riders+0x8)($v0)
    b 9f
     nop
4:
    lbu $t3, 0x1F($a2)
    lui $v0, %hi(riders+0x8)
    slti $at, $t3, 0x10
    beq $at, $zero, 5f
     nop
    lh $t4, 0x1C($a2)
    nop
    addiu $t5, $t4, -0x9
    b 6f
     sh $t5, 0x1C($a2)
5:
    lh $t6, 0x1C($a2)
    nop
    addiu $t7, $t6, 0x9
    sh $t7, 0x1C($a2)
6:
    lbu $t8, 0x1F($a2)
    lbu $a1, 0x1E($a2)
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0x1F
    sb $t0, 0x1F($a2)
    lbu $v0, %lo(riders+0x8)($v0)
    b 9f
     nop
7:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $t1, 0x3
    bne $v1, $v0, 9f
     nop
    sb $t1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    b 9f
     andi $a1, $t1, 0xFF
8:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
9:
    lui $at, %hi(course_menu)
    sb $a1, %lo(course_menu)($at)
    li $at, 0x7
    bne $v0, $at, 10f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 11f
     lw $ra, 0x14($sp)
10:
    lui $a1, %hi(CourseCursorDraw)
    addiu $a1, $a1, %lo(CourseCursorDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
11:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80020CEC CourseCursorInit
# WHAT IT DOES: Sets up the course menu's cursor on the first name, unseen.
# HOW: Its place and step are those the list of names was given.
# Entry: the cursor. Exit: nothing.
.section .text.CourseCursorInit, "ax", @progbits
.globl CourseCursorInit
CourseCursorInit:
    lui $v0, %hi(extra_courses)
    lbu $v0, %lo(extra_courses)($v0)
    addiu $sp, $sp, -0x18
    bne $v0, $zero, 1f
     sw $ra, 0x14($sp)
    li $v0, 0x18
    b 4f
     li $v1, -0x50
1:
    li $at, 0x1
    bne $v0, $at, 2f
     li $v1, -0x54
    b 4f
     li $v0, 0x16
2:
    li $at, 0x2
    bne $v0, $at, 3f
     li $v1, -0x60
    li $v0, 0x16
    b 4f
     li $v1, -0x60
3:
    li $v0, 0x13
4:
    lui $t6, %hi(skill_course_menu)
    lbu $t6, %lo(skill_course_menu)($t6)
    li $t7, -0x7C
    beq $t6, $zero, 5f
     lui $a1, %hi(CourseCursorUpdate)
    li $v1, -0x58
    li $v0, 0x18
5:
    sh $t7, 0x18($a0)
    sh $v1, 0x1A($a0)
    sb $v0, 0x20($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    sb $zero, 0x1F($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CourseCursorUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80020D88 CourseHeadingDraw
# WHAT IT DOES: Draws the course menu's heading.
# HOW: The sheet's second sprite with its own alpha.
# Entry: the heading. Exit: nothing.
.section .text.CourseHeadingDraw, "ax", @progbits
.globl CourseHeadingDraw
CourseHeadingDraw:
    addiu $sp, $sp, -0x30
    sw $a0, 0x30($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x30($sp)
    li $t6, 0x20
    lh $a0, 0x18($v1)
    lh $a1, 0x1A($v1)
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $t6, 0x10($sp)
    lh $t8, 0x1C($v1)
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x1
    jal SheetSpriteDrawLit
     sw $t8, 0x1C($sp)
    lw $ra, 0x2C($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 80020DEC CourseHeadingUpdate
# WHAT IT DOES: Fades the course menu's heading in, and slides it out to the
#   right when the menu is left.
# HOW: States: 0 fades, 1 stands, 2 a course is being confirmed, 3 slides, 4
#   gone.
# Entry: the heading. Exit: nothing; it frees itself when it is gone.
.section .text.CourseHeadingUpdate, "ax", @progbits
.globl CourseHeadingUpdate
CourseHeadingUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x1E($a0)
    move $a2, $a0
    beq $v1, $zero, 1f
     li $a0, 0x1
    beq $v1, $a0, 3f
     lui $v0, %hi(riders+0x8)
    li $at, 0x2
    beq $v1, $at, 6f
     lui $v0, %hi(riders+0x8)
    li $at, 0x3
    beq $v1, $at, 9f
     nop
    b 11f
     li $at, 0x4
1:
    lh $t6, 0x1C($a2)
    li $t9, 0x100
    addiu $t7, $t6, 0x26
    sh $t7, 0x1C($a2)
    lh $t8, 0x1C($a2)
    li $t0, 0x1
    slti $at, $t8, 0x100
    bne $at, $zero, 2f
     nop
    sh $t9, 0x1C($a2)
    sb $t0, 0x1E($a2)
2:
    lbu $v1, 0x1E($a2)
    b 11f
     li $at, 0x4
3:
    lbu $v0, %lo(riders+0x8)($v0)
    li $t1, 0x2
    bne $a0, $v0, 4f
     li $at, 0x7
    sb $t1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
4:
    bne $v0, $at, 5f
     li $t2, 0x3
    sb $t2, 0x1E($a2)
5:
    lbu $v1, 0x1E($a2)
    b 11f
     li $at, 0x4
6:
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x5
    bne $v0, $at, 7f
     li $t3, 0x1
    sb $t3, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
7:
    li $at, 0x7
    bne $v0, $at, 8f
     li $t4, 0x3
    sb $t4, 0x1E($a2)
8:
    lbu $v1, 0x1E($a2)
    b 11f
     li $at, 0x4
9:
    lh $t5, 0x18($a2)
    li $t8, 0x4
    addiu $t6, $t5, 0x20
    sh $t6, 0x18($a2)
    lh $t7, 0x18($a2)
    nop
    slti $at, $t7, 0x94
    bne $at, $zero, 10f
     nop
    sb $t8, 0x1E($a2)
10:
    lbu $v1, 0x1E($a2)
    nop
    li $at, 0x4
11:
    bne $v1, $at, 12f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 13f
     lw $ra, 0x14($sp)
12:
    lui $a1, %hi(CourseHeadingDraw)
    addiu $a1, $a1, %lo(CourseHeadingDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
13:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80020F44 CourseHeadingInit
# WHAT IT DOES: Sets up the course menu's heading, unseen.
# HOW: Its place and state, then on as CourseHeadingUpdate.
# Entry: the heading. Exit: nothing.
.section .text.CourseHeadingInit, "ax", @progbits
.globl CourseHeadingInit
CourseHeadingInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x5C
    lui $a1, %hi(CourseHeadingUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CourseHeadingUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80020F80 CourseFactsDraw
# WHAT IT DOES: Draws the facts of the course under the cursor: its length and
#   how hard it is. None for the way back.
# HOW: A dark box; the length from course_lengths with its label and unit; a row
#   of marks from course_difficulty, a half one last when the number is odd.
# Entry: the facts. Exit: nothing.
.section .text.CourseFactsDraw, "ax", @progbits
.globl CourseFactsDraw
CourseFactsDraw:
    addiu $sp, $sp, -0x68
    sw $s5, 0x40($sp)
    lui $s5, %hi(course)
    addiu $s5, $s5, %lo(course)
    lui $t6, %hi(course_count)
    lhu $t6, %lo(course_count)($t6)
    lh $t7, 0x0($s5)
    sw $s2, 0x34($sp)
    move $s2, $a0
    sw $ra, 0x44($sp)
    sw $s4, 0x3C($sp)
    sw $s3, 0x38($sp)
    sw $s1, 0x30($sp)
    beq $t6, $t7, 5f
     sw $s0, 0x2C($sp)
    lh $a0, 0x18($a0)
    lh $a1, 0x1A($s2)
    li $a2, 0x3800
    jal MenuShadeBoxDraw
     li $a3, 0x5800
    lui $s4, %hi(loaded_blocks)
    addiu $s4, $s4, %lo(loaded_blocks)
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t4, 0x1C($s2)
    addiu $a0, $a0, 0x4
    addiu $a1, $a1, 0x4
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x23
    jal SheetSpriteDrawLit
     sw $t4, 0x1C($sp)
    lh $t5, 0x0($s5)
    lui $a2, %hi(course_lengths)
    sll $t6, $t5, 1
    addu $a2, $a2, $t6
    addiu $s0, $sp, 0x58
    lhu $a2, %lo(course_lengths)($a2)
    lui $a1, %hi(D_800E0B80)
    addiu $a1, $a1, %lo(D_800E0B80)
    jal sprintf
     move $a0, $s0
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    lh $t1, 0x1C($s2)
    addiu $a0, $a0, 0x8
    addiu $a1, $a1, 0xC
    sll $t9, $a1, 16
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    sra $a1, $t9, 16
    move $a2, $s0
    move $a3, $zero
    jal AsciiTextDraw
     sw $t1, 0x10($sp)
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t8, 0x1C($s2)
    addiu $a0, $a0, 0x28
    addiu $a1, $a1, 0xC
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x24
    jal SheetSpriteDrawLit
     sw $t8, 0x1C($sp)
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a1, 0x1A($s2)
    lh $a0, 0x18($s2)
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t3, 0x1C($s2)
    addiu $a1, $a1, 0x14
    sll $t9, $a1, 16
    sra $a1, $t9, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x25
    jal SheetSpriteDrawLit
     sw $t3, 0x1C($sp)
    lh $t4, 0x0($s5)
    lui $s3, %hi(course_difficulty)
    addiu $s3, $s3, %lo(course_difficulty)
    addu $t5, $s3, $t4
    lbu $v0, 0x0($t5)
    move $s1, $zero
    move $s0, $zero
    bgez $v0, 1f
     sra $t6, $v0, 1
    addiu $at, $v0, 0x1
    sra $t6, $at, 1
1:
    blez $t6, 4f
     andi $t8, $v0, 0x1
2:
    lh $a0, 0x48($s4)
    jal MemoryAddress
     nop
    lh $t7, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a0, $t7, $s1
    lh $t4, 0x1C($s2)
    addiu $a0, $a0, 0x4
    addiu $a1, $a1, 0x1C
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x25
    jal SheetSpriteDrawLit
     sw $t4, 0x1C($sp)
    lh $t5, 0x0($s5)
    addiu $s0, $s0, 0x1
    addu $t6, $s3, $t5
    lbu $v0, 0x0($t6)
    addiu $s1, $s1, 0xC
    bgez $v0, 3f
     sra $t7, $v0, 1
    addiu $at, $v0, 0x1
    sra $t7, $at, 1
3:
    slt $at, $s0, $t7
    bne $at, $zero, 2b
     nop
    andi $t8, $v0, 0x1
4:
    beq $t8, $zero, 6f
     lw $ra, 0x44($sp)
    lh $a0, 0x48($s4)
    jal MemoryAddress
     nop
    lh $t9, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a0, $t9, $s1
    lh $t6, 0x1C($s2)
    addiu $a0, $a0, 0x4
    addiu $a1, $a1, 0x1C
    sll $t2, $a1, 16
    sll $t0, $a0, 16
    sra $a0, $t0, 16
    sra $a1, $t2, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x26
    jal SheetSpriteDrawLit
     sw $t6, 0x1C($sp)
5:
    lw $ra, 0x44($sp)
6:
    lw $s0, 0x2C($sp)
    lw $s1, 0x30($sp)
    lw $s2, 0x34($sp)
    lw $s3, 0x38($sp)
    lw $s4, 0x3C($sp)
    lw $s5, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8002127C CourseFactsUpdate
# WHAT IT DOES: Fades the course's facts in, and slides them out to the right
#   when the menu is left.
# HOW: The states of CourseHeadingUpdate.
# Entry: the facts. Exit: nothing; they free themselves when they are gone.
.section .text.CourseFactsUpdate, "ax", @progbits
.globl CourseFactsUpdate
CourseFactsUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x1E($a0)
    move $a2, $a0
    beq $v1, $zero, 1f
     li $a0, 0x1
    beq $v1, $a0, 3f
     lui $v0, %hi(riders+0x8)
    li $at, 0x2
    beq $v1, $at, 6f
     lui $v0, %hi(riders+0x8)
    li $at, 0x3
    beq $v1, $at, 9f
     nop
    b 11f
     li $at, 0x4
1:
    lh $t6, 0x1C($a2)
    li $t9, 0x100
    addiu $t7, $t6, 0x26
    sh $t7, 0x1C($a2)
    lh $t8, 0x1C($a2)
    li $t0, 0x1
    slti $at, $t8, 0x100
    bne $at, $zero, 2f
     nop
    sh $t9, 0x1C($a2)
    sb $t0, 0x1E($a2)
2:
    lbu $v1, 0x1E($a2)
    b 11f
     li $at, 0x4
3:
    lbu $v0, %lo(riders+0x8)($v0)
    li $t1, 0x2
    bne $a0, $v0, 4f
     li $at, 0x7
    sb $t1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
4:
    bne $v0, $at, 5f
     li $t2, 0x3
    sb $t2, 0x1E($a2)
5:
    lbu $v1, 0x1E($a2)
    b 11f
     li $at, 0x4
6:
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x5
    bne $v0, $at, 7f
     li $t3, 0x1
    sb $t3, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
7:
    li $at, 0x7
    bne $v0, $at, 8f
     li $t4, 0x3
    sb $t4, 0x1E($a2)
8:
    lbu $v1, 0x1E($a2)
    b 11f
     li $at, 0x4
9:
    lh $t5, 0x18($a2)
    li $t8, 0x4
    addiu $t6, $t5, 0x20
    sh $t6, 0x18($a2)
    lh $t7, 0x18($a2)
    nop
    slti $at, $t7, 0x94
    bne $at, $zero, 10f
     nop
    sb $t8, 0x1E($a2)
10:
    lbu $v1, 0x1E($a2)
    nop
    li $at, 0x4
11:
    bne $v1, $at, 12f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 13f
     lw $ra, 0x14($sp)
12:
    lui $a1, %hi(CourseFactsDraw)
    addiu $a1, $a1, %lo(CourseFactsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
13:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800213D4 CourseFactsInit
# WHAT IT DOES: Sets up the course's facts, unseen.
# HOW: Their place and state, then on as CourseFactsUpdate.
# Entry: the facts. Exit: nothing.
.section .text.CourseFactsInit, "ax", @progbits
.globl CourseFactsInit
CourseFactsInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x48
    li $t7, 0x34
    lui $a1, %hi(CourseFactsUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CourseFactsUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80021410 CoursePrizesDraw
# WHAT IT DOES: Draws what there is to win on the course chosen: for one
#   player the three prizes and the figure his save holds for the course, for
#   more each player's own number (races_won).
# HOW: Two sprites with the labels, the numbers over them in lines of 8.
# Entry: the prizes. Exit: nothing.
.section .text.CoursePrizesDraw, "ax", @progbits
.globl CoursePrizesDraw
CoursePrizesDraw:
    addiu $sp, $sp, -0x70
    lui $t6, %hi(extra_courses)
    lbu $t6, %lo(extra_courses)($t6)
    lui $t9, %hi(player_count)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    lbu $t9, %lo(player_count)($t9)
    lui $t8, %hi(course_lists)
    subu $t7, $t7, $t6
    sw $s3, 0x34($sp)
    sw $s0, 0x28($sp)
    sll $t7, $t7, 1
    addiu $t8, $t8, %lo(course_lists)
    li $at, 0x1
    move $s3, $a0
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    bne $t9, $at, 2f
     addu $s0, $t7, $t8
    lui $s1, %hi(loaded_blocks)
    addiu $s1, $s1, %lo(loaded_blocks)
    lh $a0, 0x42($s1)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $a1, 0x1A($s3)
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x21
    lh $a0, 0x42($s1)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $a1, 0x1A($s3)
    addiu $a0, $a0, 0x30
    sll $t2, $a0, 16
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a0, $t2, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x22
    lui $fp, %hi(course)
    addiu $fp, $fp, %lo(course)
    lh $t6, 0x0($fp)
    lui $a2, %hi(save_prize_records)
    sll $t7, $t6, 1
    addu $t8, $s0, $t7
    lh $t9, 0x0($t8)
    addiu $s2, $sp, 0x5C
    sll $t0, $t9, 2
    addu $a2, $a2, $t0
    lw $a2, %lo(save_prize_records)($a2)
    lui $a1, %hi(D_800E0B84)
    addiu $a1, $a1, %lo(D_800E0B84)
    jal sprintf
     move $a0, $s2
    lh $a0, 0x18($s3)
    lh $a1, 0x1A($s3)
    addiu $a0, $a0, 0x14
    addiu $a1, $a1, 0x2A
    sll $t3, $a1, 16
    sll $t1, $a0, 16
    li $t5, 0x100
    sw $t5, 0x10($sp)
    sra $a0, $t1, 16
    sra $a1, $t3, 16
    move $a2, $s2
    jal AsciiTextDraw
     move $a3, $zero
    lui $s5, %hi(course_prizes)
    lui $s4, %hi(D_800E0B88)
    addiu $s4, $s4, %lo(D_800E0B88)
    addiu $s5, $s5, %lo(course_prizes)
    move $s1, $zero
    move $s0, $zero
    li $s7, 0x18
    li $s6, 0x3
1:
    lh $t6, 0x0($fp)
    move $a0, $s2
    multu $t6, $s6
    move $a1, $s4
    mflo $t7
    sll $t8, $t7, 1
    addu $t9, $s5, $t8
    addu $t0, $t9, $s1
    lhu $a2, 0x0($t0)
    jal sprintf
     nop
    lh $t3, 0x1A($s3)
    lh $a0, 0x18($s3)
    addu $a1, $t3, $s0
    addiu $a1, $a1, 0x9
    addiu $a0, $a0, 0x28
    sll $t1, $a0, 16
    sll $t4, $a1, 16
    li $t6, 0x100
    sw $t6, 0x10($sp)
    sra $a1, $t4, 16
    sra $a0, $t1, 16
    move $a2, $s2
    jal AsciiTextDraw
     move $a3, $zero
    addiu $s0, $s0, 0x8
    bne $s0, $s7, 1b
     addiu $s1, $s1, 0x2
    b 4f
     lw $ra, 0x4C($sp)
2:
    lui $s1, %hi(loaded_blocks)
    addiu $s1, $s1, %lo(loaded_blocks)
    lh $a0, 0x42($s1)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $a1, 0x1A($s3)
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x26
    lh $a0, 0x42($s1)
    jal MemoryAddress
     nop
    lh $a1, 0x1A($s3)
    lh $a0, 0x18($s3)
    addiu $a1, $a1, 0x10
    sll $t9, $a1, 16
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sra $a1, $t9, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x27
    lui $s1, %hi(riders)
    lui $s5, %hi(frame_counter)
    lui $s4, %hi(D_800E0B8C)
    addiu $s4, $s4, %lo(D_800E0B8C)
    addiu $s5, $s5, %lo(frame_counter)
    addiu $s1, $s1, %lo(riders)
    move $s0, $zero
    addiu $s2, $sp, 0x5C
3:
    lh $a2, 0x18($s1)
    move $a0, $s2
    jal sprintf
     move $a1, $s4
    lh $t5, 0x1A($s3)
    lh $a0, 0x18($s3)
    addu $a1, $t5, $s0
    addiu $a1, $a1, 0x10
    addiu $a0, $a0, 0x40
    sll $t3, $a0, 16
    sll $t6, $a1, 16
    li $t8, 0x100
    sw $t8, 0x10($sp)
    sra $a1, $t6, 16
    sra $a0, $t3, 16
    move $a2, $s2
    jal AsciiTextDraw
     move $a3, $zero
    addiu $s1, $s1, 0x60C
    bne $s1, $s5, 3b
     addiu $s0, $s0, 0x8
    lw $ra, 0x4C($sp)
4:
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
     addiu $sp, $sp, 0x70

# @routine 8002172C CoursePrizesUpdate
# WHAT IT DOES: Slides the prizes in from the left, and out again when the
#   course is refused or taken.
# HOW: For one player they stop 8 further in. When a refused course's are out
#   the menu's stage goes from 3 to 4, which lets the names come back.
# Entry: the prizes. Exit: nothing; they free themselves when they are gone.
.section .text.CoursePrizesUpdate, "ax", @progbits
.globl CoursePrizesUpdate
CoursePrizesUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x1C($a0)
    move $a2, $a0
    beq $v1, $zero, 1f
     move $v0, $v1
    li $at, 0x1
    beq $v1, $at, 4f
     li $at, 0x2
    beq $v0, $at, 6f
     li $at, 0x3
    beq $v0, $at, 9f
     li $at, 0x3
    b 9f
     li $at, 0x3
1:
    lui $t6, %hi(player_count)
    lbu $t6, %lo(player_count)($t6)
    li $at, 0x1
    bne $t6, $at, 2f
     li $v0, -0x80
    b 2f
     li $v0, -0x78
2:
    lh $t7, 0x18($a2)
    li $t0, 0x1
    addiu $t8, $t7, 0x20
    sh $t8, 0x18($a2)
    lh $t9, 0x18($a2)
    nop
    slt $at, $t9, $v0
    bne $at, $zero, 3f
     nop
    sh $v0, 0x18($a2)
    sb $t0, 0x1C($a2)
3:
    lbu $v1, 0x1C($a2)
    b 9f
     li $at, 0x3
4:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x3
    beq $v0, $at, 5f
     li $t1, 0x2
    li $at, 0x7
    bne $v0, $at, 9f
     li $at, 0x3
5:
    sb $t1, 0x1C($a2)
    b 8f
     andi $v1, $t1, 0xFF
6:
    lh $t2, 0x18($a2)
    li $t5, 0x3
    addiu $t3, $t2, -0x20
    sh $t3, 0x18($a2)
    lh $t4, 0x18($a2)
    nop
    slti $at, $t4, -0x107
    beq $at, $zero, 7f
     nop
    sb $t5, 0x1C($a2)
7:
    lbu $v1, 0x1C($a2)
    nop
8:
    li $at, 0x3
9:
    bne $v1, $at, 10f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    lbu $t6, 0x8($v0)
    li $at, 0x3
    bne $t6, $at, 11f
     li $t7, 0x4
    b 11f
     sb $t7, 0x8($v0)
10:
    lui $a1, %hi(CoursePrizesDraw)
    addiu $a1, $a1, %lo(CoursePrizesDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
11:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002186C CoursePrizesInit
# WHAT IT DOES: Sets up the prizes, left of the screen.
# HOW: Their place and state, then on as CoursePrizesUpdate.
# Entry: the prizes. Exit: nothing.
.section .text.CoursePrizesInit, "ax", @progbits
.globl CoursePrizesInit
CoursePrizesInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x108
    li $t7, -0x50
    lui $a1, %hi(CoursePrizesUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CoursePrizesUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800218A4 CourseBoardDraw
# WHAT IT DOES: Draws the board under the text about a race's course.
# HOW: Four sprites, 0x40 apart.
# Entry: the board. Exit: nothing.
.section .text.CourseBoardDraw, "ax", @progbits
.globl CourseBoardDraw
CourseBoardDraw:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    move $s0, $a0
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x3
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x40
    sll $t8, $a0, 16
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x4
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a1, 0x1A($s0)
    lh $a0, 0x18($s0)
    addiu $a1, $a1, 0x40
    sll $t2, $a1, 16
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a1, $t2, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x5
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x40
    addiu $a1, $a1, 0x40
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x6
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800219E4 CourseBoardUpdate
# WHAT IT DOES: Slides the race's board in from the left, makes the text on
#   it, and slides it out when the course is refused or taken.
# HOW: 0x20 a frame both ways. The text is kept in menu_object_b.
# Entry: the board. Exit: nothing; it frees itself when it is gone.
.section .text.CourseBoardUpdate, "ax", @progbits
.globl CourseBoardUpdate
CourseBoardUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x1C($a0)
    move $a3, $a0
    beq $v1, $zero, 1f
     move $v0, $v1
    li $at, 0x1
    beq $v1, $at, 3f
     li $at, 0x2
    beq $v0, $at, 5f
     li $at, 0x3
    beq $v0, $at, 7f
     li $t6, 0x4
    b 9f
     li $at, 0x4
1:
    lh $t6, 0x18($a3)
    li $t9, -0x88
    addiu $t7, $t6, 0x20
    sh $t7, 0x18($a3)
    lh $t8, 0x18($a3)
    li $t0, 0x1
    slti $at, $t8, -0x88
    bne $at, $zero, 2f
     lui $a0, %hi(SkillCaptionInit)
    sh $t9, 0x18($a3)
    sb $t0, 0x1C($a3)
    sw $a3, 0x18($sp)
    addiu $a0, $a0, %lo(SkillCaptionInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $at, %hi(menu_object_b)
    lw $a3, 0x18($sp)
    sw $v0, %lo(menu_object_b)($at)
2:
    lbu $v1, 0x1C($a3)
    b 9f
     li $at, 0x4
3:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x3
    beq $v0, $at, 4f
     li $t1, 0x2
    li $at, 0x7
    bne $v0, $at, 9f
     li $at, 0x4
4:
    sb $t1, 0x1C($a3)
    b 8f
     andi $v1, $t1, 0xFF
5:
    lh $t2, 0x18($a3)
    li $t5, 0x3
    addiu $t3, $t2, -0x20
    sh $t3, 0x18($a3)
    lh $t4, 0x18($a3)
    nop
    slti $at, $t4, -0x107
    beq $at, $zero, 6f
     nop
    sb $t5, 0x1C($a3)
6:
    lbu $v1, 0x1C($a3)
    b 9f
     li $at, 0x4
7:
    sb $t6, 0x1C($a3)
    andi $v1, $t6, 0xFF
8:
    li $at, 0x4
9:
    bne $v1, $at, 10f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a3
    b 11f
     lw $ra, 0x14($sp)
10:
    lui $a1, %hi(CourseBoardDraw)
    addiu $a1, $a1, %lo(CourseBoardDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
11:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80021B20 CourseBoardInit
# WHAT IT DOES: Sets up the race's board, left of the screen.
# HOW: Its place and state, then on as CourseBoardUpdate.
# Entry: the board. Exit: nothing.
.section .text.CourseBoardInit, "ax", @progbits
.globl CourseBoardInit
CourseBoardInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x108
    li $t7, -0x18
    lui $a1, %hi(CourseBoardUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CourseBoardUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80021B58 SkillCourseBoardDraw
# WHAT IT DOES: Draws the board under the text about a skill game's course.
# HOW: Four sprites, 0x40 apart.
# Entry: the board. Exit: nothing.
.section .text.SkillCourseBoardDraw, "ax", @progbits
.globl SkillCourseBoardDraw
SkillCourseBoardDraw:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    move $s0, $a0
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x3
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x40
    sll $t8, $a0, 16
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x4
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a1, 0x1A($s0)
    lh $a0, 0x18($s0)
    addiu $a1, $a1, 0x40
    sll $t2, $a1, 16
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a1, $t2, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x5
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x40
    addiu $a1, $a1, 0x40
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x6
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80021C98 SkillCourseBoardUpdate
# WHAT IT DOES: Slides the skill game's board in from the left with the list,
#   out while a course is being confirmed, and in again if it is refused.
# HOW: States: 0 the first way in, 1 stands, 2 out, 3 waits for the names, 4
#   in again, 5 out for good, 6 a frame more, 7 gone. The text is made once.
# Entry: the board. Exit: nothing; it frees itself when it is gone.
# @table 800E0D14 SkillCourseBoardUpdate_table
.section .text.SkillCourseBoardUpdate, "ax", @progbits
.globl SkillCourseBoardUpdate
SkillCourseBoardUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v0, 0x1C($a0)
    move $a3, $a0
    sltiu $at, $v0, 0x7
    beq $at, $zero, 14f
     sll $t6, $v0, 2
    lui $at, %hi(SkillCourseBoardUpdate_table)
    addu $at, $at, $t6
    lw $t6, %lo(SkillCourseBoardUpdate_table)($at)
    nop
    jr $t6
     nop
1:
    lh $t7, 0x18($a3)
    li $t0, -0x88
    addiu $t8, $t7, 0x20
    sh $t8, 0x18($a3)
    lh $t9, 0x18($a3)
    li $t1, 0x1
    slti $at, $t9, -0x88
    bne $at, $zero, 2f
     lui $a0, %hi(SkillLevelTextInit)
    sh $t0, 0x18($a3)
    sb $t1, 0x1C($a3)
    sw $a3, 0x18($sp)
    addiu $a0, $a0, %lo(SkillLevelTextInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lw $a3, 0x18($sp)
    nop
2:
    lbu $v0, 0x1C($a3)
    b 15f
     li $at, 0x7
3:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x7
    bne $v0, $at, 4f
     li $t2, 0x5
    sb $t2, 0x1C($a3)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
4:
    li $at, 0x1
    bne $v0, $at, 5f
     li $t3, 0x2
    sb $t3, 0x1C($a3)
5:
    lbu $v0, 0x1C($a3)
    b 15f
     li $at, 0x7
6:
    lh $t4, 0x18($a3)
    li $t7, 0x3
    addiu $t5, $t4, -0x20
    sh $t5, 0x18($a3)
    lh $t6, 0x18($a3)
    li $t8, -0x128
    slti $at, $t6, -0x127
    beq $at, $zero, 7f
     nop
    sb $t7, 0x1C($a3)
    sh $t8, 0x18($a3)
7:
    lbu $v0, 0x1C($a3)
    b 15f
     li $at, 0x7
8:
    lui $t9, %hi(riders+0x8)
    lbu $t9, %lo(riders+0x8)($t9)
    li $at, 0x5
    bne $t9, $at, 14f
     li $t0, 0x4
    sb $t0, 0x1C($a3)
    b 14f
     andi $v0, $t0, 0xFF
9:
    lh $t1, 0x18($a3)
    li $t4, -0x88
    addiu $t2, $t1, 0x20
    sh $t2, 0x18($a3)
    lh $t3, 0x18($a3)
    li $t5, 0x1
    slti $at, $t3, -0x88
    bne $at, $zero, 10f
     nop
    sh $t4, 0x18($a3)
    sb $t5, 0x1C($a3)
10:
    lbu $v0, 0x1C($a3)
    b 15f
     li $at, 0x7
11:
    lh $t6, 0x18($a3)
    li $t9, 0x6
    addiu $t7, $t6, -0x20
    sh $t7, 0x18($a3)
    lh $t8, 0x18($a3)
    nop
    slti $at, $t8, -0x107
    beq $at, $zero, 12f
     nop
    sb $t9, 0x1C($a3)
12:
    lbu $v0, 0x1C($a3)
    b 15f
     li $at, 0x7
13:
    li $t0, 0x7
    sb $t0, 0x1C($a3)
    andi $v0, $t0, 0xFF
14:
    li $at, 0x7
15:
    bne $v0, $at, 16f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a3
    b 17f
     lw $ra, 0x14($sp)
16:
    lui $a1, %hi(SkillCourseBoardDraw)
    addiu $a1, $a1, %lo(SkillCourseBoardDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
17:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.SkillCourseBoardUpdate_table, "a", @progbits
SkillCourseBoardUpdate_table:
    .word 1b
    .word 3b
    .word 6b
    .word 8b
    .word 9b
    .word 11b
    .word 13b

# @routine 80021E70 SkillCourseBoardInit
# WHAT IT DOES: Sets up the skill game's board, left of the screen.
# HOW: Its place and state, then on as SkillCourseBoardUpdate.
# Entry: the board. Exit: nothing.
.section .text.SkillCourseBoardInit, "ax", @progbits
.globl SkillCourseBoardInit
SkillCourseBoardInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x128
    li $t7, 0x8
    lui $a1, %hi(SkillCourseBoardUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SkillCourseBoardUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80021EA8 CourseTextDraw
# WHAT IT DOES: Writes the text about the course chosen for a race, with a
#   button that moves while the menu waits for the answer.
# HOW: The text by the entry the cursor is on; the button's two frames take
#   turns every 8 frames.
# Entry: the text. Exit: nothing.
.section .text.CourseTextDraw, "ax", @progbits
.globl CourseTextDraw
CourseTextDraw:
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    move $s0, $a0
    sw $ra, 0x2C($sp)
    sll $t7, $t6, 3
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    lh $t9, 0x1C($s0)
    lui $t8, %hi(course_texts)
    lh $a1, 0x1A($s0)
    lh $a0, 0x18($a0)
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    addiu $t8, $t8, %lo(course_texts)
    addu $a2, $t7, $t8
    sw $zero, 0x14($sp)
    li $a3, 0x1
    jal TextDrawColour
     sw $t9, 0x10($sp)
    lbu $t0, 0x1E($s0)
    li $at, 0x2
    bne $t0, $at, 1f
     lui $a0, %hi(loaded_blocks+0x48)
    lh $a0, %lo(loaded_blocks+0x48)($a0)
    jal MemoryAddress
     nop
    lbu $a3, 0x1F($s0)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    slti $t5, $a3, 0x8
    xori $t5, $t5, 0x1
    addiu $a3, $t5, 0x5
    addiu $a0, $a0, 0x60
    addiu $a1, $a1, 0x40
    sll $t3, $a1, 16
    sll $t1, $a0, 16
    andi $t6, $a3, 0xFFFF
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    move $a3, $t6
    sra $a0, $t1, 16
    sra $a1, $t3, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
1:
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80021F80 CourseTextUpdate
# WHAT IT DOES: Runs the text about the course chosen for a race: fades it in,
#   waits for the answer, slides it out to the left.
# HOW: Others may set its state and phase through course_menu; it leaves them
#   there each frame and clears them when it goes. States: 0 a frame's wait, 1
#   fades, 2 waits for a button, 3 the question is open, 4 it is answered, 5
#   slides, 6 gone.
# Entry: the text. Exit: nothing; it frees itself and empties menu_object_b.
# @table 800E0D30 CourseTextUpdate_table
.section .text.CourseTextUpdate, "ax", @progbits
.globl CourseTextUpdate
CourseTextUpdate:
    addiu $sp, $sp, -0x18
    lui $a3, %hi(course_menu)
    addiu $a3, $a3, %lo(course_menu)
    sw $ra, 0x14($sp)
    lbu $v0, 0x1E($a0)
    lbu $a1, 0x1($a3)
    move $a2, $a0
    beq $v0, $a1, 1f
     move $v1, $v0
    sb $a1, 0x1E($a0)
    lbu $t6, 0x7($a3)
    andi $v0, $a1, 0xFF
    move $v1, $v0
    sb $t6, 0x1F($a0)
1:
    sltiu $at, $v1, 0x7
    beq $at, $zero, 14f
     sll $t7, $v1, 2
    lui $at, %hi(CourseTextUpdate_table)
    addu $at, $at, $t7
    lw $t7, %lo(CourseTextUpdate_table)($at)
    nop
    jr $t7
     nop
2:
    lbu $t8, 0x1F($a2)
    li $at, 0x2
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0xFF
    bne $t0, $at, 3f
     sb $t9, 0x1F($a2)
    li $t1, 0x1
    sb $t1, 0x1E($a2)
    sb $zero, 0x1F($a2)
3:
    lbu $v0, 0x1E($a2)
    b 14f
     nop
4:
    lh $t2, 0x1C($a2)
    li $t5, 0x100
    addiu $t3, $t2, 0x30
    sh $t3, 0x1C($a2)
    lh $t4, 0x1C($a2)
    li $t6, 0x2
    slti $at, $t4, 0x100
    bne $at, $zero, 5f
     nop
    sh $t5, 0x1C($a2)
    sb $t6, 0x1E($a2)
5:
    lbu $v0, 0x1E($a2)
    b 14f
     nop
6:
    lbu $t7, 0x1F($a2)
    lui $t0, %hi(riders+0x8)
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xF
    sb $t9, 0x1F($a2)
    lbu $t0, %lo(riders+0x8)($t0)
    li $at, 0x3
    bne $t0, $at, 7f
     li $t1, 0x5
    sb $t1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
    b 14f
     nop
8:
    lbu $v0, 0x1E($a2)
    b 14f
     sb $zero, 0x1F($a2)
9:
    lbu $t2, 0x1F($a2)
    lui $v0, %hi(riders+0x8)
    addiu $t3, $t2, 0x1
    sb $t3, 0x1F($a2)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x3
    beq $v0, $at, 10f
     li $t4, 0x5
    li $at, 0x7
    bne $v0, $at, 11f
     nop
10:
    sb $t4, 0x1E($a2)
11:
    lbu $v0, 0x1E($a2)
    b 14f
     nop
12:
    lh $t5, 0x18($a2)
    li $t8, 0x6
    addiu $t6, $t5, -0x20
    sh $t6, 0x18($a2)
    lh $t7, 0x18($a2)
    nop
    slti $at, $t7, -0xFF
    beq $at, $zero, 13f
     nop
    sb $t8, 0x1E($a2)
13:
    lbu $v0, 0x1E($a2)
    nop
14:
    lui $at, %hi(course_menu+0x1)
    sb $v0, %lo(course_menu+0x1)($at)
    lbu $t9, 0x1F($a2)
    lui $at, %hi(course_menu+0x7)
    sb $t9, %lo(course_menu+0x7)($at)
    lbu $t0, 0x1E($a2)
    li $at, 0x6
    bne $t0, $at, 15f
     nop
    jal ObjectFree
     move $a0, $a2
    lui $a3, %hi(course_menu)
    lui $at, %hi(menu_object_b)
    addiu $a3, $a3, %lo(course_menu)
    sw $zero, %lo(menu_object_b)($at)
    sb $zero, 0x1($a3)
    b 16f
     sb $zero, 0x7($a3)
15:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(CourseTextDraw)
    addiu $a1, $a1, %lo(CourseTextDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
16:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.CourseTextUpdate_table, "a", @progbits
CourseTextUpdate_table:
    .word 2b
    .word 4b
    .word 6b
    .word 8b
    .word 9b
    .word 12b
    .word 14b
