# What a lesson the player tries shows over the course: the window that asks
# what to do next, the window that tells about the trick, and the lesson's name.
# Their answer goes to the lesson through menu_answer.

.set noreorder
.set noat
.set nomacro

# @routine 8000D7F0 LessonAnswersDraw
# WHAT IT DOES: Draws the window that asks what to do after a lesson.
# HOW: The frame tile by tile, the lesson's number, then the answers, the chosen
#   one bright. After the last lesson the first answer is left out and the other
#   two stand half a line lower.
# Entry: o, the window. Exit: nothing.
.section .text.LessonAnswersDraw, "ax", @progbits
.globl LessonAnswersDraw
LessonAnswersDraw:
    addiu $sp, $sp, -0x48
    sw $s4, 0x40($sp)
    lui $s4, %hi(loaded_blocks)
    sw $s2, 0x38($sp)
    move $s2, $a0
    addiu $s4, $s4, %lo(loaded_blocks)
    sw $ra, 0x44($sp)
    lh $a0, 0x54($s4)
    sw $s3, 0x3C($sp)
    sw $s1, 0x34($sp)
    jal MemoryAddress
     sw $s0, 0x30($sp)
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x2
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x50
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
    move $s1, $zero
1:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lh $t2, 0x18($s2)
    lh $a1, 0x1A($s2)
    addu $a0, $t2, $s1
    addiu $a0, $a0, 0x10
    sll $t3, $a0, 16
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sra $a0, $t3, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x3
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lh $t7, 0x18($s2)
    lh $a1, 0x1A($s2)
    addu $a0, $t7, $s1
    addiu $a0, $a0, 0x10
    addiu $a1, $a1, 0x40
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x8
    addiu $s1, $s1, 0x10
    slti $at, $s1, 0x40
    bne $at, $zero, 1b
     nop
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lh $a1, 0x1A($s2)
    lh $a0, 0x18($s2)
    addiu $a1, $a1, 0x40
    sll $t4, $a1, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a1, $t4, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x7
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x50
    addiu $a1, $a1, 0x40
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x9
    move $s1, $zero
    li $s3, 0x40
2:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lh $t4, 0x1A($s2)
    lh $a0, 0x18($s2)
    addu $a1, $t4, $s1
    addiu $a1, $a1, 0x10
    sll $t5, $a1, 16
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sra $a1, $t5, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x5
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $t1, 0x1A($s2)
    addiu $a0, $a0, 0x50
    addu $a1, $t1, $s1
    addiu $a1, $a1, 0x10
    sll $t2, $a1, 16
    sll $t9, $a0, 16
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a0, $t9, 16
    sra $a1, $t2, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x6
    move $s0, $zero
3:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lh $t6, 0x18($s2)
    lh $t9, 0x1A($s2)
    addu $a0, $t6, $s0
    addu $a1, $t9, $s1
    addiu $a1, $a1, 0x10
    addiu $a0, $a0, 0x10
    sll $t7, $a0, 16
    sll $t0, $a1, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sra $a1, $t0, 16
    sra $a0, $t7, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0xB
    addiu $s0, $s0, 0x10
    bne $s0, $s3, 3b
     nop
    addiu $s1, $s1, 0x10
    slti $at, $s1, 0x30
    bne $at, $zero, 2b
     nop
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x8
    addiu $a1, $a1, 0x4
    sll $t6, $a1, 16
    sll $t4, $a0, 16
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sra $a0, $t4, 16
    sra $a1, $t6, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x15
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    lui $a3, %hi(lesson_tried)
    lbu $a3, %lo(lesson_tried)($a3)
    addiu $a0, $a0, 0x44
    addiu $a1, $a1, 0x4
    addiu $a3, $a3, 0xB
    andi $t4, $a3, 0xFFFF
    sll $t2, $a1, 16
    sll $t0, $a0, 16
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sra $a0, $t0, 16
    sra $a1, $t2, 16
    move $a3, $t4
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lui $t7, %hi(lesson_tried)
    lbu $t7, %lo(lesson_tried)($t7)
    li $at, 0x9
    beq $t7, $at, 6f
     move $s0, $zero
    move $s0, $zero
    move $s1, $zero
4:
    lhu $t8, 0x24($s2)
    li $s3, 0x60
    bne $s0, $t8, 5f
     nop
    b 5f
     li $s3, 0x100
5:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $t1, 0x1A($s2)
    addiu $a3, $s0, 0x16
    addu $a1, $t1, $s1
    addiu $a1, $a1, 0x18
    addiu $a0, $a0, 0x8
    sll $t9, $a0, 16
    sll $t2, $a1, 16
    andi $t4, $a3, 0xFFFF
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    move $a3, $t4
    sra $a1, $t2, 16
    sra $a0, $t9, 16
    sw $zero, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDrawLit
     move $a2, $v0
    addiu $s0, $s0, 0x1
    li $at, 0x3
    bne $s0, $at, 4b
     addiu $s1, $s1, 0x10
    b 9f
     nop
6:
    move $s1, $zero
7:
    lhu $t8, 0x24($s2)
    addiu $t7, $s0, 0x1
    bne $t7, $t8, 8f
     li $s3, 0x60
    b 8f
     li $s3, 0x100
8:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $t1, 0x1A($s2)
    addiu $a3, $s0, 0x17
    addu $a1, $t1, $s1
    addiu $a1, $a1, 0x20
    addiu $a0, $a0, 0x8
    sll $t9, $a0, 16
    sll $t2, $a1, 16
    andi $t4, $a3, 0xFFFF
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    move $a3, $t4
    sra $a1, $t2, 16
    sra $a0, $t9, 16
    sw $zero, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDrawLit
     move $a2, $v0
    addiu $s0, $s0, 0x1
    li $at, 0x2
    bne $s0, $at, 7b
     addiu $s1, $s1, 0x10
9:
    lui $t7, %hi(lesson_tried)
    lbu $t7, %lo(lesson_tried)($t7)
    li $at, 0x9
    beq $t7, $at, 10f
     nop
    lhu $s0, 0x24($s2)
    b 11f
     lh $a0, 0x54($s4)
10:
    lhu $s0, 0x24($s2)
    nop
    addiu $s0, $s0, -0x1
    lh $a0, 0x54($s4)
11:
    jal MemoryAddress
     nop
    lh $t8, 0x1E($s2)
    lh $a0, 0x1C($s2)
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sw $zero, 0x18($sp)
    sll $t9, $s0, 4
    lh $t4, 0x20($s2)
    addu $a1, $t8, $t9
    sll $t0, $a1, 16
    sra $a1, $t0, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0xA
    jal SheetSpriteDrawLit
     sw $t4, 0x1C($sp)
    lw $ra, 0x44($sp)
    lw $s0, 0x30($sp)
    lw $s1, 0x34($sp)
    lw $s2, 0x38($sp)
    lw $s3, 0x3C($sp)
    lw $s4, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8000DD74 LessonAnswersGone
# WHAT IT DOES: The answered window: should go on drawing it.
# HOW: An original mistake: it puts itself in the list of things to draw where
#   LessonAnswersDraw was meant, so nothing draws the window any more.
# Entry: o, the window. Exit: nothing.
.section .text.LessonAnswersGone, "ax", @progbits
.globl LessonAnswersGone
LessonAnswersGone:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(LessonAnswersGone)
    addiu $a1, $a1, %lo(LessonAnswersGone)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000DDA4 LessonAnswersUpdate
# WHAT IT DOES: The window's frame: moves the cursor and takes the answer.
# HOW: The glow goes 16 frames down and 16 up. A or start answers.
# Entry: o, the window. Exit: menu_answer is 1 to 3 once there is an answer.
.section .text.LessonAnswersUpdate, "ax", @progbits
.globl LessonAnswersUpdate
LessonAnswersUpdate:
    addiu $sp, $sp, -0x18
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    sw $ra, 0x14($sp)
    lui $at, 0x1                         # 0x00010800
    lhu $v0, 0x24($a0)
    ori $at, $at, 0x800
    and $t6, $v1, $at
    move $a2, $a0
    beq $t6, $zero, 2f
     move $a1, $v0
    lui $t7, %hi(lesson_tried)
    lbu $t7, %lo(lesson_tried)($t7)
    li $at, 0x9
    beq $t7, $at, 1f
     li $at, 0x1
    beq $v0, $zero, 2f
     addiu $t8, $v0, -0x1
    sh $t8, 0x24($a0)
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    b 2f
     andi $v0, $t8, 0xFFFF
    li $at, 0x1
1:
    beq $v0, $at, 2f
     addiu $t9, $v0, -0x1
    sh $t9, 0x24($a2)
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    andi $v0, $t9, 0xFFFF
2:
    lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    and $t0, $v1, $at
    beq $t0, $zero, 3f
     move $a0, $v0
    li $at, 0x2
    beq $v0, $at, 3f
     addiu $t1, $v0, 0x1
    sh $t1, 0x24($a2)
    andi $a0, $t1, 0xFFFF
3:
    beq $a0, $a1, 4f
     li $a0, 0x19
    li $a1, 0x32
    jal SoundPlay
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
4:
    lhu $t2, 0x22($a2)
    li $a0, 0x1
    slti $at, $t2, 0x10
    beq $at, $zero, 5f
     li $a1, 0x32
    lh $t3, 0x20($a2)
    nop
    addiu $t4, $t3, -0x9
    b 6f
     sh $t4, 0x20($a2)
5:
    lh $t5, 0x20($a2)
    nop
    addiu $t6, $t5, 0x9
    sh $t6, 0x20($a2)
6:
    lhu $t7, 0x22($a2)
    lui $v1, %hi(buttons_pressed)
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0x1F
    sh $t9, 0x22($a2)
    lw $v1, %lo(buttons_pressed)($v1)
    nop
    andi $t0, $v1, 0x8000
    bne $t0, $zero, 7f
     andi $t1, $v1, 0x1000
    beq $t1, $zero, 8f
     nop
7:
    jal SoundPlay
     sw $a2, 0x18($sp)
    lw $a0, 0x18($sp)
    lui $at, %hi(menu_answer)
    lhu $t2, 0x24($a0)
    li $t4, 0x100
    addiu $t3, $t2, 0x1
    sb $t3, %lo(menu_answer)($at)
    lui $a1, %hi(LessonAnswersGone)
    addiu $a1, $a1, %lo(LessonAnswersGone)
    sh $t4, 0x20($a0)
    jal ObjectSetUpdate
     sh $zero, 0x22($a0)
    lw $a2, 0x18($sp)
    nop
8:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(LessonAnswersDraw)
    addiu $a1, $a1, %lo(LessonAnswersDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000DF28 LessonAnswersInit
# WHAT IT DOES: Starts the window that asks what to do after a lesson.
# HOW: The cursor starts on going on, after the last lesson on leaving.
# Entry: o, the window. Exit: nothing.
.section .text.LessonAnswersInit, "ax", @progbits
.globl LessonAnswersInit
LessonAnswersInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v0, -0x30
    li $t6, -0x2C
    sh $v0, 0x18($a0)
    sh $v0, 0x1A($a0)
    sh $t6, 0x1C($a0)
    lui $t7, %hi(lesson_tried)
    lbu $t7, %lo(lesson_tried)($t7)
    li $at, 0x9
    beq $t7, $at, 1f
     li $t1, 0x100
    li $t8, -0x1A
    sh $t8, 0x1E($a0)
    b 2f
     sh $zero, 0x24($a0)
1:
    li $t9, -0x12
    li $t0, 0x2
    sh $t9, 0x1E($a0)
    sh $t0, 0x24($a0)
2:
    lui $a1, %hi(LessonAnswersUpdate)
    sh $t1, 0x20($a0)
    sh $zero, 0x22($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(LessonAnswersUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000DF9C LessonTextDraw
# WHAT IT DOES: Draws the text window: its frame, the text as far as it is told,
#   and the arrow that asks for a button.
# HOW: Reads the page from its start each time: codes change the line and the
#   colour or end the text, letters go through TextDrawAlphabetColour one by one. The
#   colour is kept in the object, so it is set back first. Every fourth frame
#   one letter more is told until the page or the text ends, so it is the
#   drawing that moves the text on.
# Entry: o, the window. Exit: its state says that the page or the text is out.
.section .text.LessonTextDraw, "ax", @progbits
.globl LessonTextDraw
LessonTextDraw:
    addiu $sp, $sp, -0x88
    sw $s7, 0x44($sp)
    lui $s7, %hi(loaded_blocks)
    sw $s4, 0x38($sp)
    sw $s0, 0x28($sp)
    move $s0, $a0
    addiu $s7, $s7, %lo(loaded_blocks)
    move $s4, $a0
    sw $ra, 0x4C($sp)
    lh $a0, 0x54($s7)
    sw $fp, 0x48($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    jal MemoryAddress
     sw $s1, 0x2C($sp)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, -0x4
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    addiu $a1, $a1, 0x14
    sll $t8, $a1, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a1, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x2
    lh $a0, 0x54($s7)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0xF8
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    addiu $a1, $a1, 0x14
    sll $t6, $a1, 16
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sra $a1, $t6, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x4
    move $s1, $zero
1:
    lh $a0, 0x54($s7)
    jal MemoryAddress
     nop
    lh $t6, 0x18($s0)
    lh $a1, 0x1A($s0)
    addu $a0, $t6, $s1
    addiu $a0, $a0, 0xC
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x14
    sll $t9, $a1, 16
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sra $a1, $t9, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x3
    lh $a0, 0x54($s7)
    jal MemoryAddress
     nop
    lh $t9, 0x18($s0)
    lh $a1, 0x1A($s0)
    addu $a0, $t9, $s1
    addiu $a0, $a0, 0xC
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    addiu $a1, $a1, 0x4C
    sll $t8, $a1, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a1, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x8
    addiu $s1, $s1, 0x10
    slti $at, $s1, 0xF0
    bne $at, $zero, 1b
     nop
    lh $a0, 0x54($s7)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, -0x4
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    addiu $a1, $a1, 0x4C
    sll $t6, $a1, 16
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sra $a1, $t6, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x7
    lh $a0, 0x54($s7)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0xF8
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    addiu $a1, $a1, 0x4C
    sll $t8, $a1, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a1, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x9
    move $s1, $zero
2:
    lh $a0, 0x54($s7)
    jal MemoryAddress
     nop
    lh $t6, 0x1A($s0)
    lh $a0, 0x18($s0)
    addu $a1, $t6, $s1
    addiu $a1, $a1, 0x24
    addiu $a0, $a0, -0x4
    sll $t8, $a0, 16
    sll $t7, $a1, 16
    li $t6, 0x20
    li $t9, 0x20
    sw $t9, 0x10($sp)
    sw $t6, 0x14($sp)
    sra $a1, $t7, 16
    sra $a0, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x5
    lh $a0, 0x54($s7)
    jal MemoryAddress
     nop
    lh $t9, 0x1A($s0)
    lh $a0, 0x18($s0)
    addu $a1, $t9, $s1
    addiu $a1, $a1, 0x24
    addiu $a0, $a0, 0xF8
    sll $t7, $a0, 16
    sll $t6, $a1, 16
    li $t9, 0x20
    li $t8, 0x20
    sw $t8, 0x10($sp)
    sw $t9, 0x14($sp)
    sra $a1, $t6, 16
    sra $a0, $t7, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x6
    addiu $s1, $s1, 0x10
    slti $at, $s1, 0x30
    bne $at, $zero, 2b
     nop
    li $t6, 0x7
    sh $t6, 0x26($s0)
    ori $t7, $zero, 0xFFFF
    sh $t7, 0x76($sp)
    lbu $t8, 0x24($s0)
    move $s6, $zero
    move $t3, $zero
    blez $t8, 14f
     move $s5, $zero
    move $t0, $zero
    move $s1, $zero
    li $fp, 0x1
    ori $s2, $zero, 0xFFFB
    ori $ra, $zero, 0xFFFC
    ori $t5, $zero, 0xFFFD
    ori $t4, $zero, 0xFFFF
    ori $t2, $zero, 0xFFFE
    ori $t1, $zero, 0xFF01
3:
    lw $t9, 0x1C($s0)
    move $a3, $zero
    addu $a0, $t9, $t0
    lhu $a1, 0x0($a0)
    nop
    slt $at, $a1, $t1
    bne $at, $zero, 9f
     move $a2, $a1
    beq $t2, $a1, 9f
     andi $v0, $a1, 0xFFFF
4:
    bne $t4, $v0, 5f
     li $t6, 0x1
    sb $t6, 0x2A($s0)
    b 9f
     li $s6, 0x1
5:
    bne $t5, $v0, 6f
     nop
    lhu $a1, 0x2($a0)
    addiu $v0, $s1, 0x10
    andi $s1, $v0, 0xFFFF
    move $t3, $zero
    addiu $t0, $t0, 0x2
    addiu $a0, $a0, 0x2
    b 8f
     move $a2, $a1
6:
    bne $ra, $v0, 7f
     nop
    lhu $t8, 0x2($a0)
    addiu $t0, $t0, 0x4
    sh $t8, 0x26($s0)
    lhu $a1, 0x4($a0)
    addiu $a0, $a0, 0x4
    b 8f
     move $a2, $a1
7:
    bne $s2, $v0, 8f
     li $t9, 0x2
    sb $t9, 0x2A($s0)
    b 9f
     li $s6, 0x1
8:
    slt $at, $a2, $t1
    bne $at, $zero, 10f
     move $v0, $s6
    lw $t6, 0x1C($s4)
    nop
    addu $t7, $t6, $t0
    lhu $t8, 0x0($t7)
    nop
    bne $t2, $t8, 4b
     andi $v0, $a1, 0xFFFF
9:
    move $v0, $s6
10:
    bne $fp, $s6, 11f
     move $s3, $t3
    ori $t9, $zero, 0xFFFE
    b 12f
     sh $t9, 0x74($sp)
11:
    lw $t6, 0x1C($s0)
    nop
    addu $t7, $t6, $t0
    lhu $t8, 0x0($t7)
    nop
    sh $t8, 0x74($sp)
12:
    lh $t9, 0x18($s0)
    lh $t8, 0x1A($s0)
    li $t7, 0x100
    sw $t7, 0x10($sp)
    addu $a1, $t8, $s1
    lhu $t8, 0x26($s0)
    addiu $a1, $a1, 0x18
    addu $a0, $t9, $s3
    sll $t9, $a1, 16
    sra $a1, $t9, 16
    li $t9, 0x29
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    sw $t9, 0x18($sp)
    sh $t3, 0x82($sp)
    sw $t0, 0x68($sp)
    sw $v0, 0x64($sp)
    addiu $a2, $sp, 0x74
    jal TextDrawAlphabetColour
     sw $t8, 0x14($sp)
    lw $v0, 0x64($sp)
    lw $t0, 0x68($sp)
    lhu $t3, 0x82($sp)
    ori $t1, $zero, 0xFF01
    ori $t2, $zero, 0xFFFE
    ori $t4, $zero, 0xFFFF
    ori $t5, $zero, 0xFFFD
    beq $fp, $v0, 13f
     ori $ra, $zero, 0xFFFC
    addiu $t3, $s3, 0x10
    andi $t6, $t3, 0xFFFF
    addiu $t0, $t0, 0x2
    move $t3, $t6
13:
    lbu $t7, 0x24($s4)
    addiu $s5, $s5, 0x1
    slt $at, $s5, $t7
    bne $at, $zero, 3b
     nop
14:
    lhu $t8, 0x28($s0)
    li $at, 0x4
    addiu $t9, $t8, 0x1
    andi $t6, $t9, 0xFFFF
    li $fp, 0x1
    bne $t6, $at, 15f
     sh $t9, 0x28($s0)
    beq $fp, $s6, 15f
     sh $zero, 0x28($s0)
    lbu $t7, 0x24($s0)
    nop
    addiu $t8, $t7, 0x1
    sb $t8, 0x24($s0)
15:
    lbu $v0, 0x2A($s0)
    li $at, 0x2
    beq $fp, $v0, 16f
     lui $t9, %hi(menu_answer)
    bne $v0, $at, 17f
     lw $ra, 0x4C($sp)
16:
    lbu $t9, %lo(menu_answer)($t9)
    nop
    bne $t9, $zero, 17f
     lw $ra, 0x4C($sp)
    lh $a0, 0x54($s7)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lbu $a3, 0x2B($s0)
    addiu $a0, $a0, 0xF4
    sll $t6, $a0, 16
    addiu $a1, $a1, 0x48
    sll $t8, $a1, 16
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    slti $t6, $a3, 0x8
    xori $t6, $t6, 0x1
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    andi $a3, $t6, 0xFFFF
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $ra, 0x4C($sp)
17:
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
     addiu $sp, $sp, 0x88

# @routine 8000E548 LessonTextLeave
# WHAT IT DOES: Slides the text window down off the screen and ends it.
# HOW: 16 dots a frame.
# Entry: o, the window. Exit: nothing.
.section .text.LessonTextLeave, "ax", @progbits
.globl LessonTextLeave
LessonTextLeave:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x1A($a0)
    lui $a1, %hi(LessonTextDraw)
    addiu $t7, $t6, 0x10
    sh $t7, 0x1A($a0)
    lh $t8, 0x1A($a0)
    move $a2, $a0
    slti $at, $t8, 0x79
    bne $at, $zero, 1f
     addiu $a1, $a1, %lo(LessonTextDraw)
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(front_draw_list)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000E5A0 LessonTextUpdate
# WHAT IT DOES: The text window's frame: A or start tells the page at once,
#   turns the page, or closes the window.
# HOW: To tell it all it counts the page's letters up to its end. To turn the
#   page it moves the text on behind the page's end and starts again at one
#   letter.
# Entry: o, the window. Exit: menu_answer is 1 when the last page was read.
.section .text.LessonTextUpdate, "ax", @progbits
.globl LessonTextUpdate
LessonTextUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v0, 0x2A($a0)
    move $a2, $a0
    beq $v0, $zero, 1f
     li $at, 0x1
    beq $v0, $at, 10f
     li $at, 0x2
    beq $v0, $at, 13f
     nop
    b 17f
     nop
1:
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    li $a1, 0x1
    andi $t6, $v0, 0x8000
    bne $t6, $zero, 2f
     andi $t7, $v0, 0x1000
    beq $t7, $zero, 17f
     nop
2:
    lw $v1, 0x1C($a2)
    sb $zero, 0x24($a2)
    ori $t4, $zero, 0xFFFF
    ori $t3, $zero, 0xFFFC
    ori $t2, $zero, 0xFFFE
    ori $t1, $zero, 0xFFFD
    ori $t0, $zero, 0xFF00
    ori $a3, $zero, 0xFFFB
3:
    lhu $a0, 0x0($v1)
    nop
    slt $at, $a0, $t0
    beq $at, $zero, 4f
     nop
    lbu $t8, 0x24($a2)
    addiu $v1, $v1, 0x2
    addiu $t9, $t8, 0x1
    b 9f
     sb $t9, 0x24($a2)
4:
    bne $t1, $a0, 5f
     nop
    addiu $v1, $v1, 0x2
5:
    bne $t2, $a0, 6f
     nop
    lbu $t5, 0x24($a2)
    addiu $v1, $v1, 0x2
    addiu $t6, $t5, 0x1
    sb $t6, 0x24($a2)
6:
    bne $t3, $a0, 7f
     nop
    addiu $v1, $v1, 0x4
7:
    bne $a3, $a0, 8f
     nop
    move $a1, $zero
8:
    bne $t4, $a0, 9f
     nop
    move $a1, $zero
9:
    bne $a1, $zero, 3b
     nop
    b 17f
     nop
10:
    lbu $t7, 0x2B($a2)
    lui $v0, %hi(buttons_pressed)
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xF
    sb $t9, 0x2B($a2)
    lw $v0, %lo(buttons_pressed)($v0)
    li $a0, 0x1
    andi $t5, $v0, 0x8000
    bne $t5, $zero, 11f
     andi $t6, $v0, 0x1000
    beq $t6, $zero, 17f
11:
     li $a1, 0x32
    jal SoundPlay
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    li $t7, 0x1
    lui $at, %hi(menu_answer)
    sb $zero, 0x2B($a2)
    sb $t7, %lo(menu_answer)($at)
    lbu $t8, 0x2C($a2)
    lui $a1, %hi(LessonTextStay)
    bne $t8, $zero, 12f
     move $a0, $a2
    lui $a1, %hi(LessonTextLeave)
    addiu $a1, $a1, %lo(LessonTextLeave)
    move $a0, $a2
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    b 17f
     nop
12:
    addiu $a1, $a1, %lo(LessonTextStay)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    b 17f
     nop
13:
    lbu $t9, 0x2B($a2)
    lui $v0, %hi(buttons_pressed)
    addiu $t5, $t9, 0x1
    andi $t6, $t5, 0xF
    sb $t6, 0x2B($a2)
    lw $v0, %lo(buttons_pressed)($v0)
    li $a0, 0x1
    andi $t7, $v0, 0x8000
    bne $t7, $zero, 14f
     andi $t8, $v0, 0x1000
    beq $t8, $zero, 17f
14:
     li $a1, 0x32
    jal SoundPlay
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    ori $a3, $zero, 0xFFFB
    lw $v0, 0x1C($a2)
    li $t8, 0x1
    lhu $t9, 0x0($v0)
    nop
    beq $a3, $t9, 16f
     addiu $t5, $v0, 0x2
15:
    sw $t5, 0x1C($a2)
    lhu $t6, 0x0($t5)
    move $v0, $t5
    bne $a3, $t6, 15b
     addiu $t5, $v0, 0x2
16:
    addiu $t7, $v0, 0x2
    sw $t7, 0x1C($a2)
    sb $zero, 0x2A($a2)
    sb $t8, 0x24($a2)
    sh $zero, 0x28($a2)
    sb $zero, 0x2B($a2)
17:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(LessonTextDraw)
    addiu $a1, $a1, %lo(LessonTextDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000E7CC LessonTextInit
# WHAT IT DOES: Starts the window that tells about the lesson's trick.
# HOW: The text is the lesson's; the window slides away when it is read.
# Entry: o, the window. Exit: nothing.
.section .text.LessonTextInit, "ax", @progbits
.globl LessonTextInit
LessonTextInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x80
    li $t7, 0x4
    li $t8, 0x1
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $zero, 0x2A($a0)
    sb $t8, 0x24($a0)
    sh $zero, 0x26($a0)
    lui $t9, %hi(lesson_tried)
    lbu $t9, %lo(lesson_tried)($t9)
    lui $t2, %hi(lesson_texts)
    sll $t0, $t9, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 5
    subu $t0, $t0, $t9
    sll $t0, $t0, 3
    addiu $t1, $t0, -0x2F8
    addiu $t2, $t2, %lo(lesson_texts)
    addu $t3, $t1, $t2
    lui $a1, %hi(LessonTextUpdate)
    sw $t3, 0x1C($a0)
    sb $zero, 0x2C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(LessonTextUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000E844 LessonTextStay
# WHAT IT DOES: Keeps the read text window on the screen.
# HOW: Only puts it in the list of things to draw.
# Entry: o, the window. Exit: nothing.
.section .text.LessonTextStay, "ax", @progbits
.globl LessonTextStay
LessonTextStay:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(LessonTextDraw)
    addiu $a1, $a1, %lo(LessonTextDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000E874 LessonTextEndInit
# WHAT IT DOES: Starts the text window that ends the lessons.
# HOW: Higher on the screen, and it stays when it is read.
# Entry: o, the window. Exit: nothing.
.section .text.LessonTextEndInit, "ax", @progbits
.globl LessonTextEndInit
LessonTextEndInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $t9, %hi(lesson_end_text)
    li $v0, 0x1
    li $t6, -0x80
    li $t7, -0x24
    li $t8, 0x7
    addiu $t9, $t9, %lo(lesson_end_text)
    lui $a1, %hi(LessonTextUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $zero, 0x2A($a0)
    sb $v0, 0x24($a0)
    sh $t8, 0x26($a0)
    sw $t9, 0x1C($a0)
    sb $v0, 0x2C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(LessonTextUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000E8CC LessonNameDraw
# WHAT IT DOES: Draws the lesson's number and, below it, its name.
# HOW: The number is put into the text as its tenth letter. Each name has a
#   place of its own, so that it stands in the middle.
# Entry: o, the object. Exit: nothing.
.section .text.LessonNameDraw, "ax", @progbits
.globl LessonNameDraw
LessonNameDraw:
    lui $t6, %hi(lesson_tried)
    lbu $t6, %lo(lesson_tried)($t6)
    addiu $sp, $sp, -0x28
    lui $a2, %hi(lesson_number_text)
    addiu $a2, $a2, %lo(lesson_number_text)
    sw $ra, 0x24($sp)
    sw $a0, 0x28($sp)
    move $t7, $a0
    sh $t6, 0x12($a2)
    lh $a0, 0x18($a0)
    lh $a1, 0x1A($t7)
    addiu $a0, $a0, -0x10
    sll $t8, $a0, 16
    li $t0, 0x100
    li $t1, 0x5
    li $t2, 0x29
    sw $t2, 0x18($sp)
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t8, 16
    jal TextDrawAlphabetColour
     move $a3, $zero
    lui $v0, %hi(lesson_tried)
    lbu $v0, %lo(lesson_tried)($v0)
    lw $t4, 0x28($sp)
    sll $t8, $v0, 2
    lh $a1, 0x1A($t4)
    lui $a0, %hi(lesson_name_x)
    addu $t8, $t8, $v0
    sll $t3, $v0, 1
    addu $a0, $a0, $t3
    sll $t8, $t8, 3
    lui $t7, %hi(lesson_names)
    addiu $a1, $a1, 0x18
    sll $t5, $a1, 16
    addiu $t7, $t7, %lo(lesson_names)
    addiu $t9, $t8, -0x28
    lh $a0, %lo(lesson_name_x)($a0)
    li $t0, 0x100
    li $t1, 0x4
    li $t2, 0x29
    sw $t2, 0x18($sp)
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    addu $a2, $t9, $t7
    sra $a1, $t5, 16
    jal TextDrawAlphabetColour
     move $a3, $zero
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8000E99C LessonNameLeave
# WHAT IT DOES: Slides the lesson's name up off the screen and ends it.
# HOW: Ten dots a frame.
# Entry: o, the object. Exit: nothing.
.section .text.LessonNameLeave, "ax", @progbits
.globl LessonNameLeave
LessonNameLeave:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x1A($a0)
    lui $a1, %hi(LessonNameDraw)
    addiu $t7, $t6, -0xA
    sh $t7, 0x1A($a0)
    lh $t8, 0x1A($a0)
    move $a2, $a0
    slti $at, $t8, -0xC7
    beq $at, $zero, 1f
     addiu $a1, $a1, %lo(LessonNameDraw)
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(front_draw_list)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000E9F4 LessonNameWait
# WHAT IT DOES: Keeps the lesson's name until the text has been read.
# HOW: The text window sets menu_answer.
# Entry: o, the object. Exit: nothing.
.section .text.LessonNameWait, "ax", @progbits
.globl LessonNameWait
LessonNameWait:
    lui $t6, %hi(menu_answer)
    lbu $t6, %lo(menu_answer)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x1
    sw $ra, 0x14($sp)
    bne $t6, $at, 1f
     sw $a0, 0x18($sp)
    lui $a1, %hi(LessonNameLeave)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(LessonNameLeave)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(LessonNameDraw)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(LessonNameDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000EA44 LessonNameInit
# WHAT IT DOES: Starts the lesson's name.
# HOW: wait is set and never read.
# Entry: o, the object. Exit: nothing.
.section .text.LessonNameInit, "ax", @progbits
.globl LessonNameInit
LessonNameInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v0, -0x48
    li $t6, 0x78
    lui $a1, %hi(LessonNameWait)
    sh $v0, 0x18($a0)
    sh $v0, 0x1A($a0)
    sw $t6, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(LessonNameWait)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
