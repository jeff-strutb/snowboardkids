# The lessons of the practice course: at fourteen places the race stops and a
# window opens that explains something, one page after the other.

.set noreorder
.set noat
.set nomacro

# @routine 930BB2B0 LessonsLoad
# WHAT IT DOES: Loads the lessons.
# HOW: Letters, window and the packed file of texts. The course setup starts it on the practice course.
# Entry: the task. Exit: nothing.
.section .text.LessonsLoad, "ax", @progbits
.globl LessonsLoad
LessonsLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    jal LettersLoad
     li $a0, 0x1
    jal CourseThingsLoadFirstSmall
     sw $v0, 0x4($s0)
    lui $a0, 0x41                        # 0x00410000
    addiu $a0, $a0, -0x1E40
    lui $a1, 0x41                        # 0x00410000
    addiu $a1, $a1, -0x1790
    li $a2, 0x1130
    jal LoadPacked
     sw $v0, 0x0($s0)
    lui $a0, %hi(LessonsEnd)
    addiu $a0, $a0, %lo(LessonsEnd)
    sw $v0, 0x8($s0)
    jal TaskSetEnd
     sh $zero, 0xC($s0)
    lui $a0, %hi(LessonsWait)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LessonsWait)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 930BB320 LessonsWait
# WHAT IT DOES: Waits for the place of the next lesson and opens the window.
# HOW: The first comes at the start, the last in the second lap, the others when the rider reaches a piece of
#   ground; two of them wait until he is on the ground. After the thirteenth there are no more.
# Entry: the task. Exit: nothing.
# @table 930BCBD0 LessonsWait_table
.section .text.LessonsWait, "ax", @progbits
.globl LessonsWait
LessonsWait:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $v1, $v0, $zero
    lbu $v0, 0x76($v1)
    bne $v0, $zero, 17f
     nop
    lh $a0, 0xC($s0)
    sltiu $v0, $a0, 0xE
    beq $v0, $zero, 15f
     sll $v0, $a0, 2
    lui $at, %hi(LessonsWait_table)
    addu $at, $at, $v0
    lw $v0, %lo(LessonsWait_table)($at)
    jr $v0
     nop
1:
    lbu $v0, 0x79($v1)
    bne $v0, $zero, 17f
     li $a0, 0x2C
    j 16f
     nop
2:
    lw $a0, 0x10($v1)
    lhu $v0, 0xB94($a0)
    j 5f
     sltiu $v0, $v0, 0x3
3:
    lw $v0, 0x10($v1)
    lhu $v0, 0xB94($v0)
    sltiu $v0, $v0, 0xE
    bne $v0, $zero, 17f
     li $a0, 0x2C
    j 16f
     nop
4:
    lw $a0, 0x10($v1)
    lhu $v0, 0xB94($a0)
    sltiu $v0, $v0, 0x12
5:
    bne $v0, $zero, 17f
     nop
    lw $v0, 0xB84($a0)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 17f
     li $a0, 0x2C
    j 16f
     nop
6:
    lw $v0, 0x10($v1)
    lhu $v0, 0xB94($v0)
    sltiu $v0, $v0, 0x14
    bne $v0, $zero, 17f
     li $a0, 0x2C
    j 16f
     nop
7:
    lw $v0, 0x10($v1)
    lhu $v0, 0xB94($v0)
    sltiu $v0, $v0, 0x1A
    bne $v0, $zero, 17f
     li $a0, 0x2C
    j 16f
     nop
8:
    lw $v0, 0x10($v1)
    lhu $v0, 0xB94($v0)
    sltiu $v0, $v0, 0x28
    bne $v0, $zero, 17f
     li $a0, 0x2C
    j 16f
     nop
9:
    lw $v0, 0x10($v1)
    lhu $v0, 0xB94($v0)
    sltiu $v0, $v0, 0x2D
    bne $v0, $zero, 17f
     li $a0, 0x2C
    j 16f
     nop
10:
    lw $v0, 0x10($v1)
    lhu $v0, 0xB94($v0)
    sltiu $v0, $v0, 0x30
    bne $v0, $zero, 17f
     li $a0, 0x2C
    j 16f
     nop
11:
    lw $v0, 0x10($v1)
    lhu $v0, 0xB94($v0)
    sltiu $v0, $v0, 0x32
    bne $v0, $zero, 17f
     li $a0, 0x2C
    j 16f
     nop
12:
    lw $v0, 0x10($v1)
    lhu $v0, 0xB94($v0)
    sltiu $v0, $v0, 0x35
    bne $v0, $zero, 17f
     li $a0, 0x2C
    j 16f
     nop
13:
    lw $v0, 0x10($v1)
    lhu $v0, 0xB94($v0)
    sltiu $v0, $v0, 0x38
    bne $v0, $zero, 17f
     li $a0, 0x2C
    j 16f
     nop
14:
    lw $a0, 0x10($v1)
    lbu $v0, 0xBC5($a0)
    beq $v0, $zero, 17f
     nop
    lhu $v0, 0xB94($a0)
    beq $v0, $zero, 17f
     nop
15:
    li $a0, 0x2C
16:
    li $v0, 0x1
    jal SoundOnceFullLowEcho
     sb $v0, 0x78($v1)
    lui $a0, %hi(LessonsOpenWide)
    addiu $a0, $a0, %lo(LessonsOpenWide)
    li $v0, 0x1
    sh $v0, 0x10($s0)
    sh $v0, 0x12($s0)
    li $v0, 0xF0
    sh $v0, 0x14($s0)
    li $v0, 0xC0
    sh $zero, 0xE($s0)
    jal TaskSetStep
     sh $v0, 0x16($s0)
17:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
.section .rodata.LessonsWait_table, "a", @progbits
LessonsWait_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 6b
    .word 7b
    .word 8b
    .word 9b
    .word 10b
    .word 11b
    .word 12b
    .word 13b
    .word 14b
    .word 17b

# @routine 930BB51C LessonsOpenWide
# WHAT IT DOES: The window opens to its width.
# HOW: Grows by two columns a frame to 13 and gets darker.
# Entry: the task. Exit: nothing.
.section .text.LessonsOpenWide, "ax", @progbits
.globl LessonsOpenWide
LessonsOpenWide:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x34($sp)
    lhu $v0, 0x10($s0)
    lh $v1, 0x14($s0)
    addiu $v0, $v0, 0x2
    sh $v0, 0x10($s0)
    li $v0, 0x40
    beq $v1, $v0, 1f
     addu $a0, $v1, $zero
    addiu $v0, $a0, -0x10
    sh $v0, 0x14($s0)
1:
    lh $v1, 0x10($s0)
    li $v0, 0xD
    bne $v1, $v0, 2f
     nop
    lui $a0, %hi(LessonsOpenHigh)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LessonsOpenHigh)
2:
    lh $a3, 0x10($s0)
    lh $a2, 0x12($s0)
    sw $zero, 0x14($sp)
    sw $a2, 0x10($sp)
    lbu $v0, 0x15($s0)
    subu $a1, $zero, $a3
    sll $a1, $a1, 19
    subu $a2, $zero, $a2
    sw $v0, 0x18($sp)
    lbu $v1, 0x17($s0)
    sll $a2, $a2, 19
    li $v0, 0xC
    sw $v0, 0x20($sp)
    li $v0, 0x6
    sw $v0, 0x24($sp)
    sw $v1, 0x1C($sp)
    lw $a0, 0x0($s0)
    sra $a1, $a1, 16
    jal WindowFrameDraw
     sra $a2, $a2, 16
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 930BB5CC LessonsTurnPage
# WHAT IT DOES: The window closes for the next page.
# HOW: Loses a row a frame and gets brighter, then opens again.
# Entry: the task. Exit: nothing.
.section .text.LessonsTurnPage, "ax", @progbits
.globl LessonsTurnPage
LessonsTurnPage:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x2C($sp)
    lhu $v0, 0x12($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x12($s0)
    lhu $v0, 0x14($s0)
    lh $v1, 0x12($s0)
    addiu $v0, $v0, 0x10
    sh $v0, 0x14($s0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    lui $a0, %hi(LessonsOpenHigh)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LessonsOpenHigh)
1:
    lh $a3, 0x10($s0)
    lh $a2, 0x12($s0)
    sw $zero, 0x14($sp)
    sw $a2, 0x10($sp)
    lbu $v0, 0x15($s0)
    subu $a1, $zero, $a3
    sll $a1, $a1, 19
    subu $a2, $zero, $a2
    sw $v0, 0x18($sp)
    lbu $v1, 0x17($s0)
    sll $a2, $a2, 19
    li $v0, 0xC
    sw $v0, 0x20($sp)
    li $v0, 0x6
    sw $v0, 0x24($sp)
    sw $v1, 0x1C($sp)
    lw $a0, 0x0($s0)
    sra $a1, $a1, 16
    jal WindowFrameDraw
     sra $a2, $a2, 16
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 930BB670 LessonsOpenHigh
# WHAT IT DOES: The window opens to its height.
# HOW: Grows by a row a frame to 6.
# Entry: the task. Exit: nothing.
.section .text.LessonsOpenHigh, "ax", @progbits
.globl LessonsOpenHigh
LessonsOpenHigh:
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s1, 0x34($sp)
    lhu $v0, 0x12($s0)
    lh $v1, 0x14($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x12($s0)
    li $v0, 0x40
    beq $v1, $v0, 1f
     addu $a0, $v1, $zero
    addiu $v0, $a0, -0x10
    sh $v0, 0x14($s0)
1:
    lh $v0, 0x12($s0)
    li $s1, 0x6
    bne $v0, $s1, 2f
     nop
    lui $a0, %hi(LessonsShowPage)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LessonsShowPage)
2:
    lh $a3, 0x10($s0)
    lh $a2, 0x12($s0)
    sw $zero, 0x14($sp)
    sw $a2, 0x10($sp)
    lbu $v0, 0x15($s0)
    subu $a1, $zero, $a3
    sll $a1, $a1, 19
    subu $a2, $zero, $a2
    sw $v0, 0x18($sp)
    lbu $v1, 0x17($s0)
    sll $a2, $a2, 19
    li $v0, 0xC
    sw $v0, 0x20($sp)
    sw $s1, 0x24($sp)
    sw $v1, 0x1C($sp)
    lw $a0, 0x0($s0)
    sra $a1, $a1, 16
    jal WindowFrameDraw
     sra $a2, $a2, 16
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 930BB724 LessonsShowPage
# WHAT IT DOES: Shows a page until the button is pressed.
# HOW: Goes to the next page of the lesson, or closes the window after the last.
# Entry: the task. Exit: nothing.
.section .text.LessonsShowPage, "ax", @progbits
.globl LessonsShowPage
LessonsShowPage:
    addiu $sp, $sp, -0x40
    sw $s2, 0x38($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x3C($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    lh $v0, 0xC($s2)
    sll $v0, $v0, 2
    lui $v1, %hi(lesson_pages)
    addu $v1, $v1, $v0
    lw $v1, %lo(lesson_pages)($v1)
    lh $v0, 0xE($s2)
    lw $a1, 0x8($s2)
    addu $v0, $v1, $v0
    lb $v0, 0x0($v0)
    li $a2, -0x68
    li $s1, 0xC
    sll $v0, $v0, 2
    addu $v0, $v0, $a1
    lw $v1, 0x0($v0)
    li $s0, 0x6
    li $v0, 0xFF
    sw $v0, 0x10($sp)
    sw $v0, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x20($sp)
    lw $a0, 0x4($s2)
    li $a3, -0x30
    jal LettersWrite
     addu $a1, $a1, $v1
    li $v0, 0x1
    sw $s0, 0x10($sp)
    sw $v0, 0x14($sp)
    lbu $v0, 0x15($s2)
    sw $v0, 0x18($sp)
    lbu $v0, 0x17($s2)
    li $a1, -0x68
    sw $s1, 0x20($sp)
    sw $s0, 0x24($sp)
    sw $v0, 0x1C($sp)
    lw $a0, 0x0($s2)
    li $a2, -0x30
    jal WindowFrameDraw
     li $a3, 0xD
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    lui $s0, %hi(lesson_pages)
    addiu $s0, $s0, %lo(lesson_pages)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 3f
     nop
    lhu $v0, 0xE($s2)
    lh $v1, 0xC($s2)
    addiu $v0, $v0, 0x1
    sll $v1, $v1, 2
    addu $v1, $v1, $s0
    sh $v0, 0xE($s2)
    lw $v1, 0x0($v1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    addu $v0, $v1, $v0
    lb $v1, 0x0($v0)
    li $v0, -0x1
    bne $v1, $v0, 1f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2D
    lhu $v0, 0xC($s2)
    lui $a0, %hi(LessonsCloseLow)
    addiu $a0, $a0, %lo(LessonsCloseLow)
    addiu $v0, $v0, 0x1
    j 2f
     sh $v0, 0xC($s2)
1:
    jal SoundOnceFullLowEcho
     li $a0, 0x2B
    lui $a0, %hi(LessonsTurnPage)
    addiu $a0, $a0, %lo(LessonsTurnPage)
2:
    jal TaskSetStep
     nop
3:
    lw $ra, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 930BB87C LessonsCloseLow
# WHAT IT DOES: The window closes to one row.
# HOW: Fades as it goes.
# Entry: the task. Exit: nothing.
.section .text.LessonsCloseLow, "ax", @progbits
.globl LessonsCloseLow
LessonsCloseLow:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x34($sp)
    lhu $v0, 0x12($s0)
    lh $v1, 0x16($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x12($s0)
    beq $v1, $zero, 1f
     addu $v0, $v1, $zero
    addiu $v0, $v0, -0x10
    sh $v0, 0x16($s0)
1:
    lh $v1, 0x12($s0)
    li $v0, 0x1
    bne $v1, $v0, 2f
     nop
    lui $a0, %hi(LessonsCloseNarrow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LessonsCloseNarrow)
2:
    lh $a3, 0x10($s0)
    lh $a2, 0x12($s0)
    sw $zero, 0x14($sp)
    sw $a2, 0x10($sp)
    lbu $v0, 0x15($s0)
    subu $a1, $zero, $a3
    sll $a1, $a1, 19
    subu $a2, $zero, $a2
    sw $v0, 0x18($sp)
    lbu $v1, 0x17($s0)
    sll $a2, $a2, 19
    li $v0, 0xC
    sw $v0, 0x20($sp)
    li $v0, 0x6
    sw $v0, 0x24($sp)
    sw $v1, 0x1C($sp)
    lw $a0, 0x0($s0)
    sra $a1, $a1, 16
    jal WindowFrameDraw
     sra $a2, $a2, 16
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 930BB928 LessonsCloseNarrow
# WHAT IT DOES: The window closes to nothing and the race goes on.
# HOW: Then the wait for the next lesson begins.
# Entry: the task. Exit: nothing.
.section .text.LessonsCloseNarrow, "ax", @progbits
.globl LessonsCloseNarrow
LessonsCloseNarrow:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    sw $ra, 0x34($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lhu $v1, 0x10($s0)
    lh $a0, 0x16($s0)
    addu $a1, $v0, $zero
    addiu $v1, $v1, -0x1
    addu $v0, $a0, $zero
    beq $a0, $zero, 1f
     sh $v1, 0x10($s0)
    addiu $v0, $v0, -0x10
    sh $v0, 0x16($s0)
1:
    lh $v1, 0x10($s0)
    li $v0, 0x1
    bne $v1, $v0, 2f
     li $v0, -0x1
    lui $a0, %hi(LessonsWait)
    addiu $a0, $a0, %lo(LessonsWait)
    jal TaskSetStep
     sb $v0, 0x78($a1)
2:
    lh $a3, 0x10($s0)
    lh $a2, 0x12($s0)
    sw $zero, 0x14($sp)
    sw $a2, 0x10($sp)
    lbu $v0, 0x15($s0)
    subu $a1, $zero, $a3
    sll $a1, $a1, 19
    subu $a2, $zero, $a2
    sw $v0, 0x18($sp)
    lbu $v1, 0x17($s0)
    sll $a2, $a2, 19
    li $v0, 0xC
    sw $v0, 0x20($sp)
    li $v0, 0x6
    sw $v0, 0x24($sp)
    sw $v1, 0x1C($sp)
    lw $a0, 0x0($s0)
    sra $a1, $a1, 16
    jal WindowFrameDraw
     sra $a2, $a2, 16
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 930BB9E0 LessonsEnd
# WHAT IT DOES: Gives back the memory of the lessons.
# HOW: Frees the window, the letters and the texts.
# Entry: the task. Exit: nothing.
.section .text.LessonsEnd, "ax", @progbits
.globl LessonsEnd
LessonsEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    lw $a0, 0x4($s0)
    jal BlockFree
     sw $v0, 0x0($s0)
    lw $a0, 0x8($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0x8($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
