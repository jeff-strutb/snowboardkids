# The page about a special course: a pattern that slides by and the text on it.

.set noreorder
.set noat
.set nomacro

# @routine 80021658 CoursePagePatternInit
# WHAT IT DOES: Starts the pattern behind the page.
# HOW: Asks for its file.
# Entry: the task's work. Exit: nothing.
.section .text.CoursePagePatternInit, "ax", @progbits
.globl CoursePagePatternInit
CoursePagePatternInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x71D0
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x6CF0
    sw $ra, 0x14($sp)
    jal LoadPacked
     li $a2, 0xAE0
    lui $a0, %hi(CoursePagePatternEnd)
    addiu $a0, $a0, %lo(CoursePagePatternEnd)
    jal TaskSetEnd
     sw $v0, 0x2C($s0)
    lui $a0, %hi(CoursePagePatternStart)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CoursePagePatternStart)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800216AC CoursePagePatternStart
# WHAT IT DOES: Gets the pattern ready to be drawn once it is loaded.
# HOW: Runs for one frame.
# Entry: the task's work. Exit: nothing.
.section .text.CoursePagePatternStart, "ax", @progbits
.globl CoursePagePatternStart
CoursePagePatternStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal TileMapInit
     lw $a1, 0x2C($a0)
    lui $a0, %hi(CoursePagePatternSlide)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CoursePagePatternSlide)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800216D4 CoursePagePatternSlide
# WHAT IT DOES: Slides the pattern and draws it while the page is read.
# HOW: By one step a frame both ways, round after 1024.
# Entry: the task's work. Exit: nothing.
.section .text.CoursePagePatternSlide, "ax", @progbits
.globl CoursePagePatternSlide
CoursePagePatternSlide:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0xB2F($v0)
    li $v0, 0x8
    bne $v1, $v0, 1f
     li $a0, 0xB
    lhu $v0, 0x0($s0)
    lhu $v1, 0x2($s0)
    addu $a1, $zero, $zero
    addiu $v0, $v0, 0x1
    sh $v0, 0x0($s0)
    lhu $v0, 0x0($s0)
    lui $a2, %hi(TileMapDraw)
    addiu $a2, $a2, %lo(TileMapDraw)
    addiu $v1, $v1, 0x1
    sh $v1, 0x2($s0)
    lhu $v1, 0x2($s0)
    addu $a3, $s0, $zero
    andi $v0, $v0, 0x3FF
    andi $v1, $v1, 0x3FF
    sh $v0, 0x0($s0)
    jal DrawAdd
     sh $v1, 0x2($s0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002174C CoursePagePatternEnd
# WHAT IT DOES: Gives the pattern's file back.
# HOW: Nothing else to clear up.
# Entry: the task's work. Exit: nothing.
.section .text.CoursePagePatternEnd, "ax", @progbits
.globl CoursePagePatternEnd
CoursePagePatternEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x2C($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021778 CoursePageTextInit
# WHAT IT DOES: Sets the text of the page up.
# HOW: The course tells which one.
# Entry: the task's work. Exit: nothing.
.section .text.CoursePageTextInit, "ax", @progbits
.globl CoursePageTextInit
CoursePageTextInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    li $a0, 0x1
    sw $ra, 0x18($sp)
    jal LettersLoad
     sw $s1, 0x14($sp)
    lui $a0, %hi(CoursePageTextEnd)
    addiu $a0, $a0, %lo(CoursePageTextEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    li $v0, 0x5
    sb $v0, 0x10($s0)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    li $v0, -0x50
    sh $v0, 0x0($s0)
    li $v0, -0x10
    sh $v0, 0x2($s0)
    li $v0, 0xFF
    sh $v0, 0xC($s0)
    sh $v0, 0xE($s0)
    sw $s1, 0x8($s0)
    lbu $v0, 0x7($v1)
    addiu $v0, $v0, -0xC
    sll $v0, $v0, 2
    lui $at, %hi(course_page_texts)
    addu $at, $at, $v0
    lw $v0, %lo(course_page_texts)($at)
    lui $a0, %hi(CoursePageTextDraw)
    addiu $a0, $a0, %lo(CoursePageTextDraw)
    jal TaskSetStep
     sw $v0, 0x4($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80021810 CoursePageTextDraw
# WHAT IT DOES: Draws the text while the page is read.
# HOW: By the scene's state.
# Entry: the task's work. Exit: nothing.
.section .text.CoursePageTextDraw, "ax", @progbits
.globl CoursePageTextDraw
CoursePageTextDraw:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    sw $ra, 0x2C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0xB2F($v0)
    li $v0, 0x8
    bne $v1, $v0, 1f
     nop
    lbu $v0, 0xD($s0)
    lh $a2, 0x0($s0)
    lh $a3, 0x2($s0)
    sw $v0, 0x10($sp)
    lbu $v0, 0xF($s0)
    sw $v0, 0x14($sp)
    lbu $v1, 0x10($s0)
    li $v0, 0xB
    sw $v0, 0x1C($sp)
    li $v0, 0x1
    sw $v0, 0x20($sp)
    sw $v1, 0x18($sp)
    lw $a0, 0x8($s0)
    jal LettersWrite
     lw $a1, 0x4($s0)
1:
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80021880 CoursePageTextEnd
# WHAT IT DOES: Gives the letters back.
# HOW: Nothing else to clear up.
# Entry: the task's work. Exit: nothing.
.section .text.CoursePageTextEnd, "ax", @progbits
.globl CoursePageTextEnd
CoursePageTextEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x8($s0)
    sw $v0, 0x8($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
