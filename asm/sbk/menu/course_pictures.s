# The course menu's pictures: one for each course and one for the way back,
# the later ones over the earlier.

.set noreorder
.set noat
.set nomacro

# @routine 8001D2F0 CoursePictureFirstDraw
# WHAT IT DOES: Draws the first course's picture and the frame around all of
#   them.
# HOW: The trick game has a picture of its own. 21 tiles: 4 by 4 of 32, then
#   a right column, a bottom row and a corner of 64. The frame is four
#   corners and eight sprites a side.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureFirstDraw, "ax", @progbits
.globl CoursePictureFirstDraw
CoursePictureFirstDraw:
    addiu $sp, $sp, -0x58
    lui $t6, %hi(menu_mode)
    lbu $t6, %lo(menu_mode)($t6)
    sw $s3, 0x34($sp)
    li $at, 0x1
    move $s3, $a0
    sw $ra, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    bne $t6, $at, 1f
     sw $s0, 0x28($sp)
    lui $t7, %hi(skill_game)
    lbu $t7, %lo(skill_game)($t7)
    li $at, 0x2
    bne $t7, $at, 1f
     li $t8, 0x9
    b 2f
     sh $t8, 0x4E($sp)
1:
    lhu $t9, 0x1C($s3)
    nop
    sh $t9, 0x4E($sp)
2:
    lhu $t0, 0x4E($sp)
    lui $t2, %hi(course_picture_tiles)
    sll $t1, $t0, 2
    addu $t1, $t1, $t0
    sll $t1, $t1, 2
    addu $t1, $t1, $t0
    sll $t1, $t1, 1
    addiu $t2, $t2, %lo(course_picture_tiles)
    addu $s0, $t1, $t2
    lui $s4, %hi(loaded_blocks)
    addiu $s4, $s4, %lo(loaded_blocks)
    sw $s0, 0x44($sp)
    move $s1, $zero
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $t3, 0x18($s3)
    andi $t4, $s1, 0x3
    lh $t8, 0x1A($s3)
    sll $t5, $t4, 5
    addu $a0, $t3, $t5
    sll $t6, $a0, 16
    sra $t7, $t6, 16
    li $t4, 0x100
    lhu $a3, 0x0($s0)
    sw $t4, 0x14($sp)
    move $a0, $t7
    bgez $s1, 4f
     sra $t9, $s1, 2
    addiu $at, $s1, 0x3
    sra $t9, $at, 2
4:
    sll $t0, $t9, 5
    addu $a1, $t8, $t0
    sll $t1, $a1, 16
    sra $a1, $t1, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFull
     move $a2, $v0
    addiu $s1, $s1, 0x1
    slti $at, $s1, 0x10
    bne $at, $zero, 3b
     addiu $s0, $s0, 0x2
    lw $s0, 0x44($sp)
    move $s2, $zero
5:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $t6, 0x1A($s3)
    addiu $a0, $a0, 0x80
    addu $a1, $t6, $s2
    sll $t7, $a1, 16
    sll $t3, $a0, 16
    lhu $a3, 0x20($s0)
    li $t8, 0x100
    sw $t8, 0x14($sp)
    sra $a0, $t3, 16
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFull
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $t0, 0x18($s3)
    lh $a1, 0x1A($s3)
    addu $a0, $t0, $s2
    addiu $a1, $a1, 0x80
    sll $t4, $a1, 16
    sll $t1, $a0, 16
    lhu $a3, 0x24($s0)
    li $t5, 0x100
    sw $t5, 0x14($sp)
    sra $a0, $t1, 16
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFull
     move $a2, $v0
    addiu $s2, $s2, 0x40
    slti $at, $s2, 0x80
    bne $at, $zero, 5b
     addiu $s0, $s0, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x4E($sp)
    lh $a0, 0x18($s3)
    sll $t1, $t0, 2
    addu $t1, $t1, $t0
    sll $t1, $t1, 2
    lh $a1, 0x1A($s3)
    addu $t1, $t1, $t0
    sll $t1, $t1, 1
    lui $a3, %hi(course_picture_tiles+0x28)
    addu $a3, $a3, $t1
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    lhu $a3, %lo(course_picture_tiles+0x28)($a3)
    li $t2, 0x100
    sw $t2, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFull
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $a1, 0x1A($s3)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, -0x4
    sll $t5, $a1, 16
    sll $t4, $a0, 16
    li $t7, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t7, 0x10($sp)
    sra $a0, $t4, 16
    sra $a1, $t5, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x33
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $a1, 0x1A($s3)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, 0x8C
    sll $t1, $a1, 16
    sll $t8, $a0, 16
    li $t4, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a0, $t8, 16
    sra $a1, $t1, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x38
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $a1, 0x1A($s3)
    addiu $a0, $a0, 0x8C
    addiu $a1, $a1, -0x4
    sll $t7, $a1, 16
    sll $t5, $a0, 16
    li $t8, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t8, 0x10($sp)
    sra $a0, $t5, 16
    sra $a1, $t7, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x35
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $a1, 0x1A($s3)
    addiu $a0, $a0, 0x8C
    addiu $a1, $a1, 0x8C
    sll $t4, $a1, 16
    sll $t1, $a0, 16
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sra $a0, $t1, 16
    sra $a1, $t4, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x3A
    move $s0, $zero
    li $s1, 0x80
6:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $t7, 0x18($s3)
    lh $a1, 0x1A($s3)
    addu $a0, $t7, $s0
    addiu $a0, $a0, 0xC
    addiu $a1, $a1, -0x4
    sll $t0, $a1, 16
    sll $t9, $a0, 16
    li $t2, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t2, 0x10($sp)
    sra $a0, $t9, 16
    sra $a1, $t0, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x34
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $t3, 0x18($s3)
    lh $a1, 0x1A($s3)
    addu $a0, $t3, $s0
    addiu $a0, $a0, 0xC
    addiu $a1, $a1, 0x8C
    sll $t7, $a1, 16
    sll $t5, $a0, 16
    li $t8, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t8, 0x10($sp)
    sra $a0, $t5, 16
    sra $a1, $t7, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x39
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $t4, 0x1A($s3)
    addiu $a0, $a0, -0x4
    addu $a1, $t4, $s0
    addiu $a1, $a1, 0xC
    sll $t3, $a1, 16
    sll $t1, $a0, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a0, $t1, 16
    sra $a1, $t3, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x36
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $t0, 0x1A($s3)
    addiu $a0, $a0, 0x8C
    addu $a1, $t0, $s0
    addiu $a1, $a1, 0xC
    sll $t1, $a1, 16
    sll $t9, $a0, 16
    li $t4, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a0, $t9, 16
    sra $a1, $t1, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x37
    addiu $s0, $s0, 0x10
    bne $s0, $s1, 6b
     nop
    lw $ra, 0x3C($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8001D7B8 CoursePictureFirstUpdate
# WHAT IT DOES: Moves the first course's picture: in from the right, up and
#   down with the cursor, out when the menu is left.
# HOW: Takes a state another part left for it in course_menu and leaves its
#   own there. Once in place it makes the cursor, the heading and the
#   course's facts. It answers the menu's stage 5 with 6, and sets 8 when it
#   is out.
# Entry: the picture. Exit: nothing; it frees itself at the end.
# @table 800E0BFC CoursePictureFirstUpdate_table
.section .text.CoursePictureFirstUpdate, "ax", @progbits
.globl CoursePictureFirstUpdate
CoursePictureFirstUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(course)
    lh $a1, %lo(course)($a1)
    lhu $a2, 0x1C($a0)
    move $a3, $a0
    slt $at, $a1, $a2
    bne $at, $zero, 1f
     nop
    lbu $t6, 0x1E($a0)
    nop
    beq $t6, $zero, 1f
     nop
    lh $t7, 0x1A($a0)
    li $at, -0x48
    beq $t7, $at, 1f
     li $t8, 0x2
    andi $v0, $t8, 0xFF
    move $v1, $v0
    b 3f
     sb $t8, 0x1E($a0)
1:
    lbu $v0, 0x1E($a3)
    slt $at, $a1, $a2
    beq $at, $zero, 2f
     move $v1, $v0
    beq $v1, $zero, 2f
     nop
    lh $t9, 0x1A($a3)
    li $at, -0x140
    beq $t9, $at, 2f
     li $t1, 0x1
    andi $v0, $t1, 0xFF
    move $v1, $v0
    b 3f
     sb $t1, 0x1E($a3)
2:
    beq $v1, $zero, 3f
     slti $at, $v1, 0x4
    beq $at, $zero, 3f
     li $t0, 0x3
    andi $v0, $t0, 0xFF
    move $v1, $v0
    sb $t0, 0x1E($a3)
3:
    lui $a0, %hi(course_menu+0x2)
    lbu $a0, %lo(course_menu+0x2)($a0)
    li $t0, 0x3
    beq $v1, $a0, 4f
     sltiu $at, $v1, 0x7
    andi $v0, $a0, 0xFF
    move $v1, $v0
    sb $a0, 0x1E($a3)
    sltiu $at, $v1, 0x7
4:
    beq $at, $zero, 20f
     sll $t2, $v1, 2
    lui $at, %hi(CoursePictureFirstUpdate_table)
    addu $at, $at, $t2
    lw $t2, %lo(CoursePictureFirstUpdate_table)($at)
    nop
    jr $t2
     nop
5:
    lh $t3, 0x18($a3)
    lui $a0, %hi(CourseCursorInit)
    addiu $t4, $t3, -0x26
    sh $t4, 0x18($a3)
    lh $t5, 0x18($a3)
    li $t6, -0x8
    slti $at, $t5, -0x7
    beq $at, $zero, 6f
     addiu $a0, $a0, %lo(CourseCursorInit)
    sh $t6, 0x18($a3)
    sb $t0, 0x1E($a3)
    sw $a3, 0x18($sp)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $at, %hi(menu_object_a)
    lui $a0, %hi(CourseHeadingInit)
    sw $v0, %lo(menu_object_a)($at)
    addiu $a0, $a0, %lo(CourseHeadingInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x62
    lui $a0, %hi(CourseFactsInit)
    addiu $a0, $a0, %lo(CourseFactsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x62
    lw $a3, 0x18($sp)
    nop
6:
    lbu $v0, 0x1E($a3)
    b 20f
     nop
7:
    lh $t7, 0x1A($a3)
    li $t1, -0x140
    addiu $t8, $t7, -0x24
    sh $t8, 0x1A($a3)
    lh $t9, 0x1A($a3)
    nop
    slti $at, $t9, -0x13F
    beq $at, $zero, 8f
     nop
    sh $t1, 0x1A($a3)
    sb $t0, 0x1E($a3)
8:
    lbu $v0, 0x1E($a3)
    b 20f
     nop
9:
    lh $t2, 0x1A($a3)
    li $t5, -0x48
    addiu $t3, $t2, 0x24
    sh $t3, 0x1A($a3)
    lh $t4, 0x1A($a3)
    nop
    slti $at, $t4, -0x48
    bne $at, $zero, 10f
     nop
    sh $t5, 0x1A($a3)
    sb $t0, 0x1E($a3)
10:
    lbu $v0, 0x1E($a3)
    b 20f
     nop
11:
    lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lui $a0, %hi(riders)
    lw $t6, 0x0($v1)
    addiu $a0, $a0, %lo(riders)
    lbu $v0, 0x8($a0)
    li $at, 0x1
    addiu $t7, $t6, 0x1
    bne $v0, $at, 12f
     sw $t7, 0x0($v1)
    li $t8, 0x4
    sb $t8, 0x1E($a3)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
12:
    li $at, 0x7
    bne $v0, $at, 13f
     li $t9, 0x5
    sb $t9, 0x1E($a3)
13:
    lbu $v0, 0x1E($a3)
    b 20f
     nop
14:
    lui $a0, %hi(riders)
    addiu $a0, $a0, %lo(riders)
    lbu $v0, 0x8($a0)
    li $at, 0x5
    bne $v0, $at, 15f
     li $t1, 0x6
    sb $t0, 0x1E($a3)
    sb $t1, 0x8($a0)
    andi $v0, $t1, 0xFF
15:
    li $at, 0x7
    bne $v0, $at, 16f
     li $t2, 0x5
    sb $t2, 0x1E($a3)
16:
    lbu $v0, 0x1E($a3)
    b 20f
     nop
17:
    lh $t3, 0x18($a3)
    li $t6, 0x6
    addiu $t4, $t3, 0x20
    sh $t4, 0x18($a3)
    lh $t5, 0x18($a3)
    nop
    slti $at, $t5, 0x94
    bne $at, $zero, 18f
     nop
    sb $t6, 0x1E($a3)
18:
    lbu $v0, 0x1E($a3)
    b 20f
     nop
19:
    lui $a0, %hi(riders)
    li $t7, 0x7
    addiu $a0, $a0, %lo(riders)
    sb $t7, 0x1E($a3)
    li $t8, 0x8
    sb $t8, 0x8($a0)
    lbu $v0, 0x1E($a3)
    nop
20:
    lui $at, %hi(course_menu+0x2)
    sb $v0, %lo(course_menu+0x2)($at)
    lbu $t9, 0x1E($a3)
    li $at, 0x7
    bne $t9, $at, 21f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a3
    b 22f
     lw $ra, 0x14($sp)
21:
    lui $a1, %hi(CoursePictureFirstDraw)
    addiu $a1, $a1, %lo(CoursePictureFirstDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
22:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.CoursePictureFirstUpdate_table, "a", @progbits
CoursePictureFirstUpdate_table:
    .word 5b
    .word 7b
    .word 9b
    .word 11b
    .word 14b
    .word 17b
    .word 19b

# @routine 8001DACC CoursePictureFirstInit
# WHAT IT DOES: Sets up the first course's picture, right of the screen.
# HOW: Its place and state, then on as CoursePictureFirstUpdate.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureFirstInit, "ax", @progbits
.globl CoursePictureFirstInit
CoursePictureFirstInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x96
    li $t7, -0x48
    lui $a1, %hi(CoursePictureFirstUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CoursePictureFirstUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001DB0C CoursePictureSecondDraw
# WHAT IT DOES: Draws the second course's picture.
# HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
#   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureSecondDraw, "ax", @progbits
.globl CoursePictureSecondDraw
CoursePictureSecondDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(course_picture_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(course_picture_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, 0x20($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, 0x24($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, 0x28($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8001DD80 CoursePictureSecondUpdate
# WHAT IT DOES: Moves the second course's picture with the cursor, and out to
#   the right when the menu is left.
# HOW: Down when the cursor is on its course or a later one, up when it is
#   not. It counts itself in scene_signal when it rests, and follows the menu's
#   stage: 1 stay, 5 go on, 7 leave. State 6 goes to 7, where it is never
#   freed; nothing sets 6.
# Entry: the picture. Exit: nothing; it frees itself when it is out.
# @table 800E0C18 CoursePictureSecondUpdate_table
.section .text.CoursePictureSecondUpdate, "ax", @progbits
.globl CoursePictureSecondUpdate
CoursePictureSecondUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
    b 4f
     andi $v0, $t7, 0xFF
1:
    slt $at, $v0, $v1
2:
    beq $at, $zero, 3f
     nop
    lh $t8, 0x1A($a2)
    li $at, -0x140
    beq $t8, $at, 3f
     li $t9, 0x1
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x7
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x7
5:
    beq $at, $zero, 18f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(CoursePictureSecondUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(CoursePictureSecondUpdate_table)($at)
    nop
    jr $t0
     nop
6:
    lh $t1, 0x1A($a2)
    li $t4, -0x140
    addiu $t2, $t1, -0x24
    sh $t2, 0x1A($a2)
    lh $t3, 0x1A($a2)
    nop
    slti $at, $t3, -0x13F
    beq $at, $zero, 7f
     nop
    sh $t4, 0x1A($a2)
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
    b 19f
     li $at, 0x5
8:
    lh $t5, 0x1A($a2)
    li $t8, -0x48
    addiu $t6, $t5, 0x24
    sh $t6, 0x1A($a2)
    lh $t7, 0x1A($a2)
    nop
    slti $at, $t7, -0x48
    bne $at, $zero, 9f
     nop
    sh $t8, 0x1A($a2)
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    b 19f
     li $at, 0x5
10:
    lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lw $t9, 0x0($v1)
    lui $v0, %hi(riders+0x8)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($v1)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x1
    bne $v0, $at, 11f
     li $t1, 0x4
    sb $t1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
11:
    li $at, 0x7
    bne $v0, $at, 12f
     li $t2, 0x5
    sb $t2, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
    b 19f
     li $at, 0x5
13:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x5
    bne $v0, $at, 14f
     li $t3, 0x5
    sb $v1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
14:
    li $at, 0x7
    bne $v0, $at, 15f
     nop
    sb $t3, 0x1E($a2)
15:
    lbu $v0, 0x1E($a2)
    b 19f
     li $at, 0x5
16:
    lh $t4, 0x18($a2)
    lbu $v0, 0x1E($a2)
    addiu $t5, $t4, 0x20
    b 18f
     sh $t5, 0x18($a2)
17:
    li $t6, 0x7
    sb $t6, 0x1E($a2)
    andi $v0, $t6, 0xFF
18:
    li $at, 0x5
19:
    bne $v0, $at, 20f
     lui $a0, %hi(front_draw_list)
    lh $t7, 0x18($a2)
    nop
    slti $at, $t7, 0x94
    bne $at, $zero, 20f
     nop
    jal ObjectFree
     move $a0, $a2
    b 21f
     lw $ra, 0x14($sp)
20:
    lui $a1, %hi(CoursePictureSecondDraw)
    addiu $a1, $a1, %lo(CoursePictureSecondDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
21:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.CoursePictureSecondUpdate_table, "a", @progbits
CoursePictureSecondUpdate_table:
    .word 18b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 16b
    .word 17b

# @routine 8001DFA0 CoursePictureSecondInit
# WHAT IT DOES: Sets up the second course's picture, above the screen.
# HOW: Its place and which picture it shows, then on as CoursePictureSecondUpdate.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureSecondInit, "ax", @progbits
.globl CoursePictureSecondInit
CoursePictureSecondInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x1
    lui $a1, %hi(CoursePictureSecondUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CoursePictureSecondUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001DFE4 CoursePictureThirdDraw
# WHAT IT DOES: Draws the third course's picture.
# HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
#   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureThirdDraw, "ax", @progbits
.globl CoursePictureThirdDraw
CoursePictureThirdDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(course_picture_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(course_picture_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, 0x20($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, 0x24($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, 0x28($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8001E258 CoursePictureThirdUpdate
# WHAT IT DOES: Moves the third course's picture with the cursor, and out to
#   the right when the menu is left.
# HOW: Down when the cursor is on its course or a later one, up when it is
#   not. It counts itself in scene_signal when it rests, and follows the menu's
#   stage: 1 stay, 5 go on, 7 leave.
# Entry: the picture. Exit: nothing; it frees itself when it is out.
# @table 800E0C34 CoursePictureThirdUpdate_table
.section .text.CoursePictureThirdUpdate, "ax", @progbits
.globl CoursePictureThirdUpdate
CoursePictureThirdUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
    b 4f
     andi $v0, $t7, 0xFF
1:
    slt $at, $v0, $v1
2:
    beq $at, $zero, 3f
     nop
    lh $t8, 0x1A($a2)
    li $at, -0x140
    beq $t8, $at, 3f
     li $t9, 0x1
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 17f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(CoursePictureThirdUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(CoursePictureThirdUpdate_table)($at)
    nop
    jr $t0
     nop
6:
    lh $t1, 0x1A($a2)
    li $t4, -0x140
    addiu $t2, $t1, -0x24
    sh $t2, 0x1A($a2)
    lh $t3, 0x1A($a2)
    nop
    slti $at, $t3, -0x13F
    beq $at, $zero, 7f
     nop
    sh $t4, 0x1A($a2)
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
8:
    lh $t5, 0x1A($a2)
    li $t8, -0x48
    addiu $t6, $t5, 0x24
    sh $t6, 0x1A($a2)
    lh $t7, 0x1A($a2)
    nop
    slti $at, $t7, -0x48
    bne $at, $zero, 9f
     nop
    sh $t8, 0x1A($a2)
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
10:
    lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lw $t9, 0x0($v1)
    lui $v0, %hi(riders+0x8)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($v1)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x1
    bne $v0, $at, 11f
     li $t1, 0x4
    sb $t1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
11:
    li $at, 0x7
    bne $v0, $at, 12f
     li $t2, 0x5
    sb $t2, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
13:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x5
    bne $v0, $at, 14f
     li $t3, 0x5
    sb $v1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
14:
    li $at, 0x7
    bne $v0, $at, 15f
     nop
    sb $t3, 0x1E($a2)
15:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
16:
    lh $t4, 0x18($a2)
    lbu $v0, 0x1E($a2)
    addiu $t5, $t4, 0x20
    sh $t5, 0x18($a2)
17:
    li $at, 0x5
18:
    bne $v0, $at, 19f
     lui $a0, %hi(front_draw_list)
    lh $t6, 0x18($a2)
    nop
    slti $at, $t6, 0x94
    bne $at, $zero, 19f
     nop
    jal ObjectFree
     move $a0, $a2
    b 20f
     lw $ra, 0x14($sp)
19:
    lui $a1, %hi(CoursePictureThirdDraw)
    addiu $a1, $a1, %lo(CoursePictureThirdDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
20:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.CoursePictureThirdUpdate_table, "a", @progbits
CoursePictureThirdUpdate_table:
    .word 17b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 16b

# @routine 8001E468 CoursePictureThirdInit
# WHAT IT DOES: Sets up the third course's picture, above the screen.
# HOW: Its place and which picture it shows, then on as CoursePictureThirdUpdate.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureThirdInit, "ax", @progbits
.globl CoursePictureThirdInit
CoursePictureThirdInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x2
    lui $a1, %hi(CoursePictureThirdUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CoursePictureThirdUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001E4AC CoursePictureFourthDraw
# WHAT IT DOES: Draws the fourth course's picture.
# HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
#   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureFourthDraw, "ax", @progbits
.globl CoursePictureFourthDraw
CoursePictureFourthDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(course_picture_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(course_picture_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, 0x20($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, 0x24($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, 0x28($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8001E720 CoursePictureFourthUpdate
# WHAT IT DOES: Moves the fourth course's picture with the cursor, and out to
#   the right when the menu is left.
# HOW: Down when the cursor is on its course or a later one, up when it is
#   not. It counts itself in scene_signal when it rests, and follows the menu's
#   stage: 1 stay, 5 go on, 7 leave.
# Entry: the picture. Exit: nothing; it frees itself when it is out.
# @table 800E0C4C CoursePictureFourthUpdate_table
.section .text.CoursePictureFourthUpdate, "ax", @progbits
.globl CoursePictureFourthUpdate
CoursePictureFourthUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
    b 4f
     andi $v0, $t7, 0xFF
1:
    slt $at, $v0, $v1
2:
    beq $at, $zero, 3f
     nop
    lh $t8, 0x1A($a2)
    li $at, -0x140
    beq $t8, $at, 3f
     li $t9, 0x1
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 17f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(CoursePictureFourthUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(CoursePictureFourthUpdate_table)($at)
    nop
    jr $t0
     nop
6:
    lh $t1, 0x1A($a2)
    li $t4, -0x140
    addiu $t2, $t1, -0x24
    sh $t2, 0x1A($a2)
    lh $t3, 0x1A($a2)
    nop
    slti $at, $t3, -0x13F
    beq $at, $zero, 7f
     nop
    sh $t4, 0x1A($a2)
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
8:
    lh $t5, 0x1A($a2)
    li $t8, -0x48
    addiu $t6, $t5, 0x24
    sh $t6, 0x1A($a2)
    lh $t7, 0x1A($a2)
    nop
    slti $at, $t7, -0x48
    bne $at, $zero, 9f
     nop
    sh $t8, 0x1A($a2)
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
10:
    lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lw $t9, 0x0($v1)
    lui $v0, %hi(riders+0x8)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($v1)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x1
    bne $v0, $at, 11f
     li $t1, 0x4
    sb $t1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
11:
    li $at, 0x7
    bne $v0, $at, 12f
     li $t2, 0x5
    sb $t2, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
13:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x5
    bne $v0, $at, 14f
     li $t3, 0x5
    sb $v1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
14:
    li $at, 0x7
    bne $v0, $at, 15f
     nop
    sb $t3, 0x1E($a2)
15:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
16:
    lh $t4, 0x18($a2)
    lbu $v0, 0x1E($a2)
    addiu $t5, $t4, 0x20
    sh $t5, 0x18($a2)
17:
    li $at, 0x5
18:
    bne $v0, $at, 19f
     lui $a0, %hi(front_draw_list)
    lh $t6, 0x18($a2)
    nop
    slti $at, $t6, 0x94
    bne $at, $zero, 19f
     nop
    jal ObjectFree
     move $a0, $a2
    b 20f
     lw $ra, 0x14($sp)
19:
    lui $a1, %hi(CoursePictureFourthDraw)
    addiu $a1, $a1, %lo(CoursePictureFourthDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
20:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.CoursePictureFourthUpdate_table, "a", @progbits
CoursePictureFourthUpdate_table:
    .word 17b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 16b

# @routine 8001E930 CoursePictureFourthInit
# WHAT IT DOES: Sets up the fourth course's picture, above the screen.
# HOW: Its place and which picture it shows, then on as CoursePictureFourthUpdate.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureFourthInit, "ax", @progbits
.globl CoursePictureFourthInit
CoursePictureFourthInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x3
    lui $a1, %hi(CoursePictureFourthUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CoursePictureFourthUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001E974 CoursePictureFifthDraw
# WHAT IT DOES: Draws the fifth course's picture.
# HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
#   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureFifthDraw, "ax", @progbits
.globl CoursePictureFifthDraw
CoursePictureFifthDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(course_picture_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(course_picture_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, 0x20($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, 0x24($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, 0x28($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8001EBE8 CoursePictureFifthUpdate
# WHAT IT DOES: Moves the fifth course's picture with the cursor, and out to
#   the right when the menu is left.
# HOW: Down when the cursor is on its course or a later one, up when it is
#   not. It counts itself in scene_signal when it rests, and follows the menu's
#   stage: 1 stay, 5 go on, 7 leave.
# Entry: the picture. Exit: nothing; it frees itself when it is out.
# @table 800E0C64 CoursePictureFifthUpdate_table
.section .text.CoursePictureFifthUpdate, "ax", @progbits
.globl CoursePictureFifthUpdate
CoursePictureFifthUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
    b 4f
     andi $v0, $t7, 0xFF
1:
    slt $at, $v0, $v1
2:
    beq $at, $zero, 3f
     nop
    lh $t8, 0x1A($a2)
    li $at, -0x140
    beq $t8, $at, 3f
     li $t9, 0x1
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 17f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(CoursePictureFifthUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(CoursePictureFifthUpdate_table)($at)
    nop
    jr $t0
     nop
6:
    lh $t1, 0x1A($a2)
    li $t4, -0x140
    addiu $t2, $t1, -0x24
    sh $t2, 0x1A($a2)
    lh $t3, 0x1A($a2)
    nop
    slti $at, $t3, -0x13F
    beq $at, $zero, 7f
     nop
    sh $t4, 0x1A($a2)
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
8:
    lh $t5, 0x1A($a2)
    li $t8, -0x48
    addiu $t6, $t5, 0x24
    sh $t6, 0x1A($a2)
    lh $t7, 0x1A($a2)
    nop
    slti $at, $t7, -0x48
    bne $at, $zero, 9f
     nop
    sh $t8, 0x1A($a2)
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
10:
    lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lw $t9, 0x0($v1)
    lui $v0, %hi(riders+0x8)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($v1)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x1
    bne $v0, $at, 11f
     li $t1, 0x4
    sb $t1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
11:
    li $at, 0x7
    bne $v0, $at, 12f
     li $t2, 0x5
    sb $t2, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
13:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x5
    bne $v0, $at, 14f
     li $t3, 0x5
    sb $v1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
14:
    li $at, 0x7
    bne $v0, $at, 15f
     nop
    sb $t3, 0x1E($a2)
15:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
16:
    lh $t4, 0x18($a2)
    lbu $v0, 0x1E($a2)
    addiu $t5, $t4, 0x20
    sh $t5, 0x18($a2)
17:
    li $at, 0x5
18:
    bne $v0, $at, 19f
     lui $a0, %hi(front_draw_list)
    lh $t6, 0x18($a2)
    nop
    slti $at, $t6, 0x94
    bne $at, $zero, 19f
     nop
    jal ObjectFree
     move $a0, $a2
    b 20f
     lw $ra, 0x14($sp)
19:
    lui $a1, %hi(CoursePictureFifthDraw)
    addiu $a1, $a1, %lo(CoursePictureFifthDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
20:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.CoursePictureFifthUpdate_table, "a", @progbits
CoursePictureFifthUpdate_table:
    .word 17b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 16b

# @routine 8001EDF8 CoursePictureFifthInit
# WHAT IT DOES: Sets up the fifth course's picture, above the screen.
# HOW: Its place and which picture it shows, then on as CoursePictureFifthUpdate.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureFifthInit, "ax", @progbits
.globl CoursePictureFifthInit
CoursePictureFifthInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x4
    lui $a1, %hi(CoursePictureFifthUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CoursePictureFifthUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001EE3C CoursePictureSixthDraw
# WHAT IT DOES: Draws the sixth course's picture.
# HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
#   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureSixthDraw, "ax", @progbits
.globl CoursePictureSixthDraw
CoursePictureSixthDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(course_picture_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(course_picture_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, 0x20($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, 0x24($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, 0x28($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8001F0B0 CoursePictureSixthUpdate
# WHAT IT DOES: Moves the sixth course's picture with the cursor, and out to
#   the right when the menu is left.
# HOW: Down when the cursor is on its course or a later one, up when it is
#   not. It counts itself in scene_signal when it rests, and follows the menu's
#   stage: 1 stay, 5 go on, 7 leave.
# Entry: the picture. Exit: nothing; it frees itself when it is out.
# @table 800E0C7C CoursePictureSixthUpdate_table
.section .text.CoursePictureSixthUpdate, "ax", @progbits
.globl CoursePictureSixthUpdate
CoursePictureSixthUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
    b 4f
     andi $v0, $t7, 0xFF
1:
    slt $at, $v0, $v1
2:
    beq $at, $zero, 3f
     nop
    lh $t8, 0x1A($a2)
    li $at, -0x140
    beq $t8, $at, 3f
     li $t9, 0x1
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 17f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(CoursePictureSixthUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(CoursePictureSixthUpdate_table)($at)
    nop
    jr $t0
     nop
6:
    lh $t1, 0x1A($a2)
    li $t4, -0x140
    addiu $t2, $t1, -0x24
    sh $t2, 0x1A($a2)
    lh $t3, 0x1A($a2)
    nop
    slti $at, $t3, -0x13F
    beq $at, $zero, 7f
     nop
    sh $t4, 0x1A($a2)
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
8:
    lh $t5, 0x1A($a2)
    li $t8, -0x48
    addiu $t6, $t5, 0x24
    sh $t6, 0x1A($a2)
    lh $t7, 0x1A($a2)
    nop
    slti $at, $t7, -0x48
    bne $at, $zero, 9f
     nop
    sh $t8, 0x1A($a2)
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
10:
    lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lw $t9, 0x0($v1)
    lui $v0, %hi(riders+0x8)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($v1)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x1
    bne $v0, $at, 11f
     li $t1, 0x4
    sb $t1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
11:
    li $at, 0x7
    bne $v0, $at, 12f
     li $t2, 0x5
    sb $t2, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
13:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x5
    bne $v0, $at, 14f
     li $t3, 0x5
    sb $v1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
14:
    li $at, 0x7
    bne $v0, $at, 15f
     nop
    sb $t3, 0x1E($a2)
15:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
16:
    lh $t4, 0x18($a2)
    lbu $v0, 0x1E($a2)
    addiu $t5, $t4, 0x20
    sh $t5, 0x18($a2)
17:
    li $at, 0x5
18:
    bne $v0, $at, 19f
     lui $a0, %hi(front_draw_list)
    lh $t6, 0x18($a2)
    nop
    slti $at, $t6, 0x94
    bne $at, $zero, 19f
     nop
    jal ObjectFree
     move $a0, $a2
    b 20f
     lw $ra, 0x14($sp)
19:
    lui $a1, %hi(CoursePictureSixthDraw)
    addiu $a1, $a1, %lo(CoursePictureSixthDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
20:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.CoursePictureSixthUpdate_table, "a", @progbits
CoursePictureSixthUpdate_table:
    .word 17b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 16b

# @routine 8001F2C0 CoursePictureSixthInit
# WHAT IT DOES: Sets up the sixth course's picture, above the screen.
# HOW: Its place and which picture it shows, then on as CoursePictureSixthUpdate.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureSixthInit, "ax", @progbits
.globl CoursePictureSixthInit
CoursePictureSixthInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x5
    lui $a1, %hi(CoursePictureSixthUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CoursePictureSixthUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001F304 CoursePictureSeventhDraw
# WHAT IT DOES: Draws the seventh course's picture.
# HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
#   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureSeventhDraw, "ax", @progbits
.globl CoursePictureSeventhDraw
CoursePictureSeventhDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(course_picture_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(course_picture_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, 0x20($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, 0x24($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, 0x28($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8001F578 CoursePictureSeventhUpdate
# WHAT IT DOES: Moves the seventh course's picture with the cursor, and out
#   to the right when the menu is left.
# HOW: Down when the cursor is on its course or a later one, up when it is
#   not. It counts itself in scene_signal when it rests, and follows the menu's
#   stage: 1 stay, 5 go on, 7 leave.
# Entry: the picture. Exit: nothing; it frees itself when it is out.
# @table 800E0C94 CoursePictureSeventhUpdate_table
.section .text.CoursePictureSeventhUpdate, "ax", @progbits
.globl CoursePictureSeventhUpdate
CoursePictureSeventhUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
    b 4f
     andi $v0, $t7, 0xFF
1:
    slt $at, $v0, $v1
2:
    beq $at, $zero, 3f
     nop
    lh $t8, 0x1A($a2)
    li $at, -0x140
    beq $t8, $at, 3f
     li $t9, 0x1
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 17f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(CoursePictureSeventhUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(CoursePictureSeventhUpdate_table)($at)
    nop
    jr $t0
     nop
6:
    lh $t1, 0x1A($a2)
    li $t4, -0x140
    addiu $t2, $t1, -0x24
    sh $t2, 0x1A($a2)
    lh $t3, 0x1A($a2)
    nop
    slti $at, $t3, -0x13F
    beq $at, $zero, 7f
     nop
    sh $t4, 0x1A($a2)
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
8:
    lh $t5, 0x1A($a2)
    li $t8, -0x48
    addiu $t6, $t5, 0x24
    sh $t6, 0x1A($a2)
    lh $t7, 0x1A($a2)
    nop
    slti $at, $t7, -0x48
    bne $at, $zero, 9f
     nop
    sh $t8, 0x1A($a2)
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
10:
    lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lw $t9, 0x0($v1)
    lui $v0, %hi(riders+0x8)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($v1)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x1
    bne $v0, $at, 11f
     li $t1, 0x4
    sb $t1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
11:
    li $at, 0x7
    bne $v0, $at, 12f
     li $t2, 0x5
    sb $t2, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
13:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x5
    bne $v0, $at, 14f
     li $t3, 0x5
    sb $v1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
14:
    li $at, 0x7
    bne $v0, $at, 15f
     nop
    sb $t3, 0x1E($a2)
15:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
16:
    lh $t4, 0x18($a2)
    lbu $v0, 0x1E($a2)
    addiu $t5, $t4, 0x20
    sh $t5, 0x18($a2)
17:
    li $at, 0x5
18:
    bne $v0, $at, 19f
     lui $a0, %hi(front_draw_list)
    lh $t6, 0x18($a2)
    nop
    slti $at, $t6, 0x94
    bne $at, $zero, 19f
     nop
    jal ObjectFree
     move $a0, $a2
    b 20f
     lw $ra, 0x14($sp)
19:
    lui $a1, %hi(CoursePictureSeventhDraw)
    addiu $a1, $a1, %lo(CoursePictureSeventhDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
20:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.CoursePictureSeventhUpdate_table, "a", @progbits
CoursePictureSeventhUpdate_table:
    .word 17b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 16b

# @routine 8001F788 CoursePictureSeventhInit
# WHAT IT DOES: Sets up the seventh course's picture, above the screen.
# HOW: Its place and which picture it shows, then on as CoursePictureSeventhUpdate.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureSeventhInit, "ax", @progbits
.globl CoursePictureSeventhInit
CoursePictureSeventhInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x6
    lui $a1, %hi(CoursePictureSeventhUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CoursePictureSeventhUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001F7CC CoursePictureEighthDraw
# WHAT IT DOES: Draws the eighth course's picture.
# HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
#   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureEighthDraw, "ax", @progbits
.globl CoursePictureEighthDraw
CoursePictureEighthDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(course_picture_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(course_picture_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, 0x20($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, 0x24($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, 0x28($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8001FA40 CoursePictureEighthUpdate
# WHAT IT DOES: Moves the eighth course's picture with the cursor, and out to
#   the right when the menu is left.
# HOW: Down when the cursor is on its course or a later one, up when it is
#   not. It counts itself in scene_signal when it rests, and follows the menu's
#   stage: 1 stay, 5 go on, 7 leave.
# Entry: the picture. Exit: nothing; it frees itself when it is out.
# @table 800E0CAC CoursePictureEighthUpdate_table
.section .text.CoursePictureEighthUpdate, "ax", @progbits
.globl CoursePictureEighthUpdate
CoursePictureEighthUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
    b 4f
     andi $v0, $t7, 0xFF
1:
    slt $at, $v0, $v1
2:
    beq $at, $zero, 3f
     nop
    lh $t8, 0x1A($a2)
    li $at, -0x140
    beq $t8, $at, 3f
     li $t9, 0x1
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 17f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(CoursePictureEighthUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(CoursePictureEighthUpdate_table)($at)
    nop
    jr $t0
     nop
6:
    lh $t1, 0x1A($a2)
    li $t4, -0x140
    addiu $t2, $t1, -0x24
    sh $t2, 0x1A($a2)
    lh $t3, 0x1A($a2)
    nop
    slti $at, $t3, -0x13F
    beq $at, $zero, 7f
     nop
    sh $t4, 0x1A($a2)
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
8:
    lh $t5, 0x1A($a2)
    li $t8, -0x48
    addiu $t6, $t5, 0x24
    sh $t6, 0x1A($a2)
    lh $t7, 0x1A($a2)
    nop
    slti $at, $t7, -0x48
    bne $at, $zero, 9f
     nop
    sh $t8, 0x1A($a2)
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
10:
    lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lw $t9, 0x0($v1)
    lui $v0, %hi(riders+0x8)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($v1)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x1
    bne $v0, $at, 11f
     li $t1, 0x4
    sb $t1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
11:
    li $at, 0x7
    bne $v0, $at, 12f
     li $t2, 0x5
    sb $t2, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
13:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x5
    bne $v0, $at, 14f
     li $t3, 0x5
    sb $v1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
14:
    li $at, 0x7
    bne $v0, $at, 15f
     nop
    sb $t3, 0x1E($a2)
15:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
16:
    lh $t4, 0x18($a2)
    lbu $v0, 0x1E($a2)
    addiu $t5, $t4, 0x20
    sh $t5, 0x18($a2)
17:
    li $at, 0x5
18:
    bne $v0, $at, 19f
     lui $a0, %hi(front_draw_list)
    lh $t6, 0x18($a2)
    nop
    slti $at, $t6, 0x94
    bne $at, $zero, 19f
     nop
    jal ObjectFree
     move $a0, $a2
    b 20f
     lw $ra, 0x14($sp)
19:
    lui $a1, %hi(CoursePictureEighthDraw)
    addiu $a1, $a1, %lo(CoursePictureEighthDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
20:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.CoursePictureEighthUpdate_table, "a", @progbits
CoursePictureEighthUpdate_table:
    .word 17b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 16b

# @routine 8001FC50 CoursePictureEighthInit
# WHAT IT DOES: Sets up the eighth course's picture, above the screen.
# HOW: Its place and which picture it shows, then on as CoursePictureEighthUpdate.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureEighthInit, "ax", @progbits
.globl CoursePictureEighthInit
CoursePictureEighthInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x7
    lui $a1, %hi(CoursePictureEighthUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CoursePictureEighthUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001FC94 CoursePictureNinthDraw
# WHAT IT DOES: Draws the ninth course's picture.
# HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
#   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureNinthDraw, "ax", @progbits
.globl CoursePictureNinthDraw
CoursePictureNinthDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(course_picture_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(course_picture_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, 0x20($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, 0x24($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, 0x28($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8001FF08 CoursePictureNinthUpdate
# WHAT IT DOES: Moves the ninth course's picture with the cursor, and out to
#   the right when the menu is left.
# HOW: Down when the cursor is on its course or a later one, up when it is
#   not. It counts itself in scene_signal when it rests, and follows the menu's
#   stage: 1 stay, 5 go on, 7 leave.
# Entry: the picture. Exit: nothing; it frees itself when it is out.
# @table 800E0CC4 CoursePictureNinthUpdate_table
.section .text.CoursePictureNinthUpdate, "ax", @progbits
.globl CoursePictureNinthUpdate
CoursePictureNinthUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
    b 4f
     andi $v0, $t7, 0xFF
1:
    slt $at, $v0, $v1
2:
    beq $at, $zero, 3f
     nop
    lh $t8, 0x1A($a2)
    li $at, -0x140
    beq $t8, $at, 3f
     li $t9, 0x1
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 17f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(CoursePictureNinthUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(CoursePictureNinthUpdate_table)($at)
    nop
    jr $t0
     nop
6:
    lh $t1, 0x1A($a2)
    li $t4, -0x140
    addiu $t2, $t1, -0x24
    sh $t2, 0x1A($a2)
    lh $t3, 0x1A($a2)
    nop
    slti $at, $t3, -0x13F
    beq $at, $zero, 7f
     nop
    sh $t4, 0x1A($a2)
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
8:
    lh $t5, 0x1A($a2)
    li $t8, -0x48
    addiu $t6, $t5, 0x24
    sh $t6, 0x1A($a2)
    lh $t7, 0x1A($a2)
    nop
    slti $at, $t7, -0x48
    bne $at, $zero, 9f
     nop
    sh $t8, 0x1A($a2)
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
10:
    lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lw $t9, 0x0($v1)
    lui $v0, %hi(riders+0x8)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($v1)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x1
    bne $v0, $at, 11f
     li $t1, 0x4
    sb $t1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
11:
    li $at, 0x7
    bne $v0, $at, 12f
     li $t2, 0x5
    sb $t2, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
13:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x5
    bne $v0, $at, 14f
     li $t3, 0x5
    sb $v1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
14:
    li $at, 0x7
    bne $v0, $at, 15f
     nop
    sb $t3, 0x1E($a2)
15:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
16:
    lh $t4, 0x18($a2)
    lbu $v0, 0x1E($a2)
    addiu $t5, $t4, 0x20
    sh $t5, 0x18($a2)
17:
    li $at, 0x5
18:
    bne $v0, $at, 19f
     lui $a0, %hi(front_draw_list)
    lh $t6, 0x18($a2)
    nop
    slti $at, $t6, 0x94
    bne $at, $zero, 19f
     nop
    jal ObjectFree
     move $a0, $a2
    b 20f
     lw $ra, 0x14($sp)
19:
    lui $a1, %hi(CoursePictureNinthDraw)
    addiu $a1, $a1, %lo(CoursePictureNinthDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
20:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.CoursePictureNinthUpdate_table, "a", @progbits
CoursePictureNinthUpdate_table:
    .word 17b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 16b

# @routine 80020118 CoursePictureNinthInit
# WHAT IT DOES: Sets up the ninth course's picture, above the screen.
# HOW: Its place and which picture it shows, then on as CoursePictureNinthUpdate.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureNinthInit, "ax", @progbits
.globl CoursePictureNinthInit
CoursePictureNinthInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x8
    lui $a1, %hi(CoursePictureNinthUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CoursePictureNinthUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002015C CoursePictureTenthDraw
# WHAT IT DOES: Draws the tenth course's picture. Nothing is known to reach
#   it: no such picture is made.
# HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
#   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureTenthDraw, "ax", @progbits
.globl CoursePictureTenthDraw
CoursePictureTenthDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(course_picture_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(course_picture_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, 0x20($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, 0x24($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, 0x28($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 800203D0 CoursePictureTenthUpdate
# WHAT IT DOES: Moves the tenth course's picture with the cursor, and out to
#   the right when the menu is left. Nothing is known to reach it.
# HOW: Down when the cursor is on its course or a later one, up when it is
#   not. It counts itself in scene_signal when it rests, and follows the menu's
#   stage: 1 stay, 5 go on, 7 leave.
# Entry: the picture. Exit: nothing; it frees itself when it is out.
# @table 800E0CDC CoursePictureTenthUpdate_table
.section .text.CoursePictureTenthUpdate, "ax", @progbits
.globl CoursePictureTenthUpdate
CoursePictureTenthUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
    b 4f
     andi $v0, $t7, 0xFF
1:
    slt $at, $v0, $v1
2:
    beq $at, $zero, 3f
     nop
    lh $t8, 0x1A($a2)
    li $at, -0x140
    beq $t8, $at, 3f
     li $t9, 0x1
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 17f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(CoursePictureTenthUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(CoursePictureTenthUpdate_table)($at)
    nop
    jr $t0
     nop
6:
    lh $t1, 0x1A($a2)
    li $t4, -0x140
    addiu $t2, $t1, -0x24
    sh $t2, 0x1A($a2)
    lh $t3, 0x1A($a2)
    nop
    slti $at, $t3, -0x13F
    beq $at, $zero, 7f
     nop
    sh $t4, 0x1A($a2)
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
8:
    lh $t5, 0x1A($a2)
    li $t8, -0x48
    addiu $t6, $t5, 0x24
    sh $t6, 0x1A($a2)
    lh $t7, 0x1A($a2)
    nop
    slti $at, $t7, -0x48
    bne $at, $zero, 9f
     nop
    sh $t8, 0x1A($a2)
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
10:
    lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lw $t9, 0x0($v1)
    lui $v0, %hi(riders+0x8)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($v1)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x1
    bne $v0, $at, 11f
     li $t1, 0x4
    sb $t1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
11:
    li $at, 0x7
    bne $v0, $at, 12f
     li $t2, 0x5
    sb $t2, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
13:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x5
    bne $v0, $at, 14f
     li $t3, 0x5
    sb $v1, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
14:
    li $at, 0x7
    bne $v0, $at, 15f
     nop
    sb $t3, 0x1E($a2)
15:
    lbu $v0, 0x1E($a2)
    b 18f
     li $at, 0x5
16:
    lh $t4, 0x18($a2)
    lbu $v0, 0x1E($a2)
    addiu $t5, $t4, 0x20
    sh $t5, 0x18($a2)
17:
    li $at, 0x5
18:
    bne $v0, $at, 19f
     lui $a0, %hi(front_draw_list)
    lh $t6, 0x18($a2)
    nop
    slti $at, $t6, 0x94
    bne $at, $zero, 19f
     nop
    jal ObjectFree
     move $a0, $a2
    b 20f
     lw $ra, 0x14($sp)
19:
    lui $a1, %hi(CoursePictureTenthDraw)
    addiu $a1, $a1, %lo(CoursePictureTenthDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
20:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.CoursePictureTenthUpdate_table, "a", @progbits
CoursePictureTenthUpdate_table:
    .word 17b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 16b

# @routine 800205E0 CoursePictureTenthInit
# WHAT IT DOES: Sets up the tenth course's picture, above the screen. Nothing
#   is known to reach it.
# HOW: Its place and which picture it shows, then on as CoursePictureTenthUpdate.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureTenthInit, "ax", @progbits
.globl CoursePictureTenthInit
CoursePictureTenthInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x9
    lui $a1, %hi(CoursePictureTenthUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CoursePictureTenthUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80020624 CoursePictureReturnDraw
# WHAT IT DOES: Draws the picture of the way back to the main menu, the
#   list's last entry.
# HOW: The last picture of the table, cut in 21 tiles as the others and
#   clipped to 160 by 73 around the middle.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureReturnDraw, "ax", @progbits
.globl CoursePictureReturnDraw
CoursePictureReturnDraw:
    addiu $sp, $sp, -0x40
    sw $s4, 0x38($sp)
    sw $s1, 0x2C($sp)
    sw $s3, 0x34($sp)
    sw $s0, 0x28($sp)
    lui $s1, %hi(course_picture_tiles)
    lui $s4, %hi(loaded_blocks)
    move $s3, $a0
    sw $ra, 0x3C($sp)
    sw $s2, 0x30($sp)
    addiu $s4, $s4, %lo(loaded_blocks)
    addiu $s1, $s1, %lo(course_picture_tiles)
    move $s0, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $t6, 0x18($s3)
    andi $t7, $s0, 0x3
    lh $t1, 0x1A($s3)
    sll $t8, $t7, 5
    addu $a0, $t6, $t8
    sll $t9, $a0, 16
    sra $t0, $t9, 16
    li $t8, 0x49
    li $t6, 0xA0
    li $t7, 0x100
    lhu $a3, 0x1A4($s1)
    sw $t7, 0x14($sp)
    sw $t6, 0x18($sp)
    sw $t8, 0x1C($sp)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x2
    lui $s1, %hi(course_picture_tiles)
    addiu $s1, $s1, %lo(course_picture_tiles)
    move $s2, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $t2, 0x1A($s3)
    addiu $a0, $a0, 0x80
    addu $a1, $t2, $s2
    sll $t1, $a1, 16
    sll $t9, $a0, 16
    lhu $a3, 0x1C4($s1)
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t9, 16
    sra $a1, $t1, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $t6, 0x18($s3)
    lh $a1, 0x1A($s3)
    addu $a0, $t6, $s2
    addiu $a1, $a1, 0x80
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    lhu $a3, 0x1C8($s1)
    li $t1, 0x100
    li $t3, 0xA0
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t3, 0x18($sp)
    sw $t1, 0x14($sp)
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s2, $s2, 0x40
    bne $s2, $s0, 3b
     addiu $s1, $s1, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $a1, 0x1A($s3)
    lui $a3, %hi(D_800B618C)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t6, $a1, 16
    sll $t5, $a0, 16
    lhu $a3, %lo(D_800B618C)($a3)
    li $t9, 0x100
    li $t0, 0xA0
    li $t2, 0x49
    sw $t2, 0x1C($sp)
    sw $t0, 0x18($sp)
    sw $t9, 0x14($sp)
    sra $a0, $t5, 16
    sra $a1, $t6, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80020818 CoursePictureReturnUpdate
# WHAT IT DOES: Moves the picture of the way back: down when the cursor is on
#   the list's last entry, up when it is not, out when the menu is left.
# HOW: It lands like a shutter: up and down by 8, 4, 2 and 1. It rests, and
#   counts itself in scene_signal, only when the bounce is over.
# Entry: the picture. Exit: nothing; it frees itself when it is out.
# @table 800E0CF4 CoursePictureReturnUpdate_table
.section .text.CoursePictureReturnUpdate, "ax", @progbits
.globl CoursePictureReturnUpdate
CoursePictureReturnUpdate:
    lui $v1, %hi(course_count)
    lui $a1, %hi(course)
    lh $a1, %lo(course)($a1)
    lhu $v1, %lo(course_count)($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $v1, $a1, 1f
     move $a2, $a0
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     nop
    lbu $t7, 0x22($a0)
    li $t8, 0x2
    slti $at, $t7, 0x6
    beq $at, $zero, 1f
     andi $v0, $t8, 0xFF
    b 4f
     sb $t8, 0x22($a0)
1:
    lbu $v0, 0x22($a2)
    beq $v1, $a1, 3f
     slti $at, $v0, 0x4
    lh $t9, 0x1A($a2)
    li $at, -0x140
    beq $t9, $at, 2f
     slti $at, $v0, 0x6
    beq $at, $zero, 2f
     li $t0, 0x1
    sb $t0, 0x22($a2)
    b 4f
     andi $v0, $t0, 0xFF
2:
    slti $at, $v0, 0x4
3:
    beq $at, $zero, 4f
     li $v1, 0x3
    sb $v1, 0x22($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x8
    beq $at, $zero, 21f
     li $v1, 0x3
    sll $t1, $v0, 2
    lui $at, %hi(CoursePictureReturnUpdate_table)
    addu $at, $at, $t1
    lw $t1, %lo(CoursePictureReturnUpdate_table)($at)
    nop
    jr $t1
     nop
5:
    lh $t2, 0x1A($a2)
    li $t5, -0x140
    addiu $t3, $t2, -0x24
    sh $t3, 0x1A($a2)
    lh $t4, 0x1A($a2)
    nop
    slti $at, $t4, -0x13F
    beq $at, $zero, 6f
     nop
    sh $t5, 0x1A($a2)
    sb $v1, 0x22($a2)
6:
    lbu $v0, 0x22($a2)
    b 22f
     li $at, 0x5
7:
    lh $t6, 0x1A($a2)
    li $t9, -0x48
    addiu $t7, $t6, 0x24
    sh $t7, 0x1A($a2)
    lh $t8, 0x1A($a2)
    li $t0, 0x6
    slti $at, $t8, -0x48
    bne $at, $zero, 8f
     li $t1, 0x8
    sh $t9, 0x1A($a2)
    sb $t0, 0x22($a2)
    sh $t1, 0x1E($a2)
8:
    lbu $v0, 0x22($a2)
    b 22f
     li $at, 0x5
9:
    lui $v1, %hi(scene_signal)
    addiu $v1, $v1, %lo(scene_signal)
    lw $t2, 0x0($v1)
    lui $v0, %hi(riders+0x8)
    addiu $t3, $t2, 0x1
    sw $t3, 0x0($v1)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x1
    bne $v0, $at, 10f
     li $t4, 0x4
    sb $t4, 0x22($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
10:
    li $at, 0x7
    bne $v0, $at, 11f
     li $t5, 0x5
    sb $t5, 0x22($a2)
11:
    lbu $v0, 0x22($a2)
    b 22f
     li $at, 0x5
12:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x5
    bne $v0, $at, 13f
     li $t6, 0x5
    sb $v1, 0x22($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
13:
    li $at, 0x7
    bne $v0, $at, 14f
     nop
    sb $t6, 0x22($a2)
14:
    lbu $v0, 0x22($a2)
    b 22f
     li $at, 0x5
15:
    lh $t7, 0x18($a2)
    lbu $v0, 0x22($a2)
    addiu $t8, $t7, 0x20
    b 21f
     sh $t8, 0x18($a2)
16:
    lh $t9, 0x1A($a2)
    lhu $t0, 0x1E($a2)
    li $t2, 0x7
    subu $t1, $t9, $t0
    sh $t1, 0x1A($a2)
    sb $t2, 0x22($a2)
    b 21f
     andi $v0, $t2, 0xFF
17:
    lhu $v0, 0x1E($a2)
    lh $t3, 0x1A($a2)
    li $t7, 0x6
    addu $t4, $t3, $v0
    sh $t4, 0x1A($a2)
    bgez $v0, 18f
     sra $t5, $v0, 1
    addiu $at, $v0, 0x1
    sra $t5, $at, 1
18:
    andi $t6, $t5, 0xFFFF
    bne $t6, $zero, 19f
     sh $t5, 0x1E($a2)
    b 20f
     sb $v1, 0x22($a2)
19:
    sb $t7, 0x22($a2)
20:
    lbu $v0, 0x22($a2)
    nop
21:
    li $at, 0x5
22:
    bne $v0, $at, 23f
     lui $a0, %hi(front_draw_list)
    lh $t8, 0x18($a2)
    nop
    slti $at, $t8, 0x94
    bne $at, $zero, 23f
     nop
    jal ObjectFree
     move $a0, $a2
    b 24f
     lw $ra, 0x14($sp)
23:
    lui $a1, %hi(CoursePictureReturnDraw)
    addiu $a1, $a1, %lo(CoursePictureReturnDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
24:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.CoursePictureReturnUpdate_table, "a", @progbits
CoursePictureReturnUpdate_table:
    .word 21b
    .word 5b
    .word 7b
    .word 9b
    .word 12b
    .word 15b
    .word 16b
    .word 17b

# @routine 80020AA0 CoursePictureReturnInit
# WHAT IT DOES: Sets up the picture of the way back, above the screen.
# HOW: Its place and state, then on as CoursePictureReturnUpdate.
# Entry: the picture. Exit: nothing.
.section .text.CoursePictureReturnInit, "ax", @progbits
.globl CoursePictureReturnInit
CoursePictureReturnInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    lui $a1, %hi(CoursePictureReturnUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x23($a0)
    sb $zero, 0x22($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CoursePictureReturnUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
