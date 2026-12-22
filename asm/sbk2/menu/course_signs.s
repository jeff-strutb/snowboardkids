# The signs round the course under the cursor: its number, the mark of a course that
# is won, the arrows, the question whether it shall be this one, and the map behind.

.set noreorder
.set noat
.set nomacro

# @routine 80020B44 CourseSignsInit
# WHAT IT DOES: Sets the signs up.
# HOW: Ten stand where a table says; the marks, the number and the four arrows in the corners have their places here.
# Entry: the task's work. Exit: nothing.
.section .text.CourseSignsInit, "ax", @progbits
.globl CourseSignsInit
CourseSignsInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x44                        # 0x00440000
    addiu $a0, $a0, -0x6000
    lui $a1, 0x44                        # 0x00440000
    addiu $a1, $a1, -0xFB0
    ori $a2, $zero, 0xB198
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x6CF0
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x6200
    li $a2, 0x2278
    jal LoadPacked
     addu $s1, $v0, $zero
    lui $a0, %hi(CourseSignsEnd)
    addiu $a0, $a0, %lo(CourseSignsEnd)
    jal TaskSetEnd
     addu $s2, $v0, $zero
    addu $a2, $zero, $zero
    li $a3, 0x9
    addu $v1, $s0, $zero
    lui $v0, %hi(course_sign_places)
    addiu $v0, $v0, %lo(course_sign_places)
    addiu $a1, $v0, 0x2
    addu $a0, $v0, $zero
1:
    lhu $v0, 0x0($a0)
    sh $v0, 0x0($v1)
    lhu $v0, 0x0($a1)
    bne $a2, $a3, 2f
     sh $v0, 0x2($v1)
    j 3f
     sh $a2, 0x74($s0)
2:
    sh $a2, 0x8($v1)
3:
    sw $s1, 0x4($v1)
    addiu $v1, $v1, 0xC
    addiu $a1, $a1, 0x4
    addiu $a2, $a2, 0x1
    slti $v0, $a2, 0xA
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x4
    addu $a2, $zero, $zero
    li $a3, 0xFF
    addu $a1, $s0, $zero
    li $a0, -0x24
    li $v1, 0x38
    li $v0, 0xC
    sh $v0, 0x80($s0)
    li $v0, 0xD
    sh $v0, 0x8C($s0)
    li $v0, -0x10
    sh $v0, 0x90($s0)
    li $v0, -0x64
    sh $v0, 0x92($s0)
    li $v0, 0xE
    sh $v1, 0x7A($s0)
    sh $v1, 0x86($s0)
    li $v1, -0x4C
    sh $v0, 0x98($s0)
    li $v0, 0x8
    sh $v0, 0xE8($s0)
    addiu $v0, $s0, 0xF4
    sh $a0, 0x78($s0)
    sw $s1, 0x7C($s0)
    sh $a0, 0x84($s0)
    sw $s1, 0x88($s0)
    sw $s1, 0x94($s0)
    sh $zero, 0x9C($s0)
    sh $v1, 0x9E($s0)
    sw $s2, 0xA0($s0)
    sh $v1, 0xEA($s0)
    sh $zero, 0xEC($s0)
    sw $v0, 0xF0($s0)
4:
    andi $v1, $a2, 0x1
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addiu $v0, $v0, -0x7C
    srl $v1, $a2, 31
    addu $v1, $a2, $v1
    sra $v1, $v1, 1
    sh $v0, 0xA8($a1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addiu $v0, $v0, -0x58
    addiu $v1, $v1, 0xA
    sh $v0, 0xAA($a1)
    sw $s1, 0xAC($a1)
    sh $v1, 0xB0($a1)
    sh $a3, 0xB2($a1)
    sb $zero, 0xB4($a1)
    sb $zero, 0xB5($a1)
    addiu $a2, $a2, 0x1
    slti $v0, $a2, 0x4
    bne $v0, $zero, 4b
     addiu $a1, $a1, 0x10
    lui $a0, %hi(CourseSignsDraw)
    addiu $a0, $a0, %lo(CourseSignsDraw)
    li $v0, 0xFF
    sb $zero, 0xF8($s0)
    jal TaskSetStep
     sh $v0, 0xF6($s0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80020D18 CourseSignsDraw
# WHAT IT DOES: Draws the signs.
# HOW: The ten always. Then what the course under the cursor asks for, a course that is won with its number, and the arrows, which fade in and out while there is something to choose.
# Entry: the task's work. Exit: nothing.
.section .text.CourseSignsDraw, "ax", @progbits
.globl CourseSignsDraw
CourseSignsDraw:
    addiu $sp, $sp, -0x28
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s2, $v0, $zero
    addu $s0, $zero, $zero
    addu $s1, $s3, $zero
1:
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0xA
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0xC
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x4($v0)
    bne $v0, $zero, 5f
     nop
    lb $v0, 0xB2C($s2)
    addu $v0, $s2, $v0
    lbu $a1, 0xB33($v0)
    andi $a0, $a1, 0xFF
    xori $v1, $a0, 0x3
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0x7
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bnel $v1, $zero, 2f
     li $a0, 0x8
    li $v0, 0xB
    bne $a0, $v0, 3f
     addiu $v0, $a1, -0xC
    li $a0, 0x8
2:
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    j 4f
     addiu $a3, $s3, 0x78
3:
    sltiu $v0, $v0, 0x3
    beq $v0, $zero, 5f
     nop
    lbu $v0, 0xB2F($s2)
    sltiu $v0, $v0, 0x6
    beq $v0, $zero, 5f
     li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    addiu $a3, $s3, 0x84
4:
    jal DrawAdd
     nop
5:
    lb $v0, 0xB2C($s2)
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    addu $v0, $s2, $v0
    lbu $v0, 0xB33($v0)
    addu $v1, $v1, $v0
    lbu $v1, 0x10($v1)
    li $v0, 0x1
    bne $v1, $v0, 8f
     li $a0, 0x8
    li $a1, 0x6
    lui $s0, %hi(SheetSpriteDraw)
    addiu $s0, $s0, %lo(SheetSpriteDraw)
    addu $a2, $s0, $zero
    jal DrawAdd
     addiu $a3, $s3, 0x90
    lb $v0, 0xB2C($s2)
    addu $v0, $s2, $v0
    lbu $v1, 0xB33($v0)
    andi $a2, $v1, 0xFF
    sltiu $v0, $a2, 0x9
    beq $v0, $zero, 6f
     addiu $a0, $s3, 0xF4
    lui $a1, %hi(D_8009E200)
    addiu $a1, $a1, %lo(D_8009E200)
    jal sprintf
     addiu $a2, $a2, 0x1
    li $a0, 0x8
    li $a1, 0x7
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    j 7f
     addiu $a3, $s3, 0xE8
6:
    addiu $v0, $v1, 0x4
    sh $v0, 0xA4($s3)
    li $a0, 0x8
    li $a1, 0x7
    addu $a2, $s0, $zero
    addiu $a3, $s3, 0x9C
7:
    jal DrawAdd
     nop
8:
    lbu $v0, 0xB45($s2)
    bne $v0, $zero, 15f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x4($v0)
    li $v0, 0x1
    beq $v1, $v0, 9f
     nop
    bne $v1, $zero, 15f
     nop
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    lbu $v1, 0x10($v0)
    li $v0, 0x5
    beq $v1, $v0, 15f
     nop
9:
    lbu $v0, 0xB2F($s2)
    bne $v0, $zero, 12f
     li $v0, 0xFF
    lbu $v0, 0xF8($s3)
    addiu $v0, $v0, 0x1
    sb $v0, 0xF8($s3)
    andi $v0, $v0, 0xFF
    sltiu $v0, $v0, 0x11
    beq $v0, $zero, 10f
     nop
    lhu $v0, 0xF6($s3)
    j 11f
     addiu $v0, $v0, -0x8
10:
    lhu $v0, 0xF6($s3)
    addiu $v0, $v0, 0x8
11:
    sh $v0, 0xF6($s3)
    lbu $v1, 0xF8($s3)
    li $v0, 0x20
    bne $v1, $v0, 13f
     addu $s0, $zero, $zero
    li $v0, 0xFF
12:
    sb $zero, 0xF8($s3)
    sh $v0, 0xF6($s3)
    addu $s0, $zero, $zero
13:
    li $s2, 0xA8
    addu $s1, $s3, $zero
14:
    li $a0, 0x8
    li $a1, 0x7
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    addu $a3, $s3, $s2
    lhu $v0, 0xF6($s3)
    addiu $s2, $s2, 0x10
    addiu $s0, $s0, 0x1
    jal DrawAdd
     sh $v0, 0xB2($s1)
    slti $v0, $s0, 0x4
    bne $v0, $zero, 14b
     addiu $s1, $s1, 0x10
15:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80020FA4 CourseSignsEnd
# WHAT IT DOES: Gives the two sheets of the signs back.
# HOW: The first is reached through the first sign, the second through the mark that uses it.
# Entry: the task's work. Exit: nothing.
.section .text.CourseSignsEnd, "ax", @progbits
.globl CourseSignsEnd
CourseSignsEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0xA0($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0xA0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80020FDC CourseQuestionInit
# WHAT IT DOES: Sets up the question whether it shall be this course.
# HOW: One sprite.
# Entry: the task's work. Exit: nothing.
.section .text.CourseQuestionInit, "ax", @progbits
.globl CourseQuestionInit
CourseQuestionInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x5E30
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5280
    li $a2, 0x1B48
    sw $ra, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    lui $a0, %hi(CourseQuestionEnd)
    addiu $a0, $a0, %lo(CourseQuestionEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a0, %hi(CourseQuestionDraw)
    addiu $a0, $a0, %lo(CourseQuestionDraw)
    li $v0, -0x2C
    sh $v0, 0x0($s0)
    li $v0, 0x4
    sh $v0, 0x2($s0)
    li $v0, 0xD
    sh $v0, 0x8($s0)
    jal TaskSetStep
     sw $s1, 0x4($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80021054 CourseQuestionDraw
# WHAT IT DOES: Draws the question while the player is asked.
# HOW: By the scene's state.
# Entry: the task's work. Exit: nothing.
.section .text.CourseQuestionDraw, "ax", @progbits
.globl CourseQuestionDraw
CourseQuestionDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0xB2F($v0)
    li $v0, 0x2
    bne $v1, $v0, 1f
     li $a0, 0x8
    li $a1, 0x7
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002109C CourseQuestionEnd
# WHAT IT DOES: Gives the question's sheet back.
# HOW: Nothing else to clear up.
# Entry: the task's work. Exit: nothing.
.section .text.CourseQuestionEnd, "ax", @progbits
.globl CourseQuestionEnd
CourseQuestionEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800210C8 CourseMapInit
# WHAT IT DOES: Sets up the map behind the choice.
# HOW: Asks for the map and for the sheet with the sprite that points at the first course.
# Entry: the task's work. Exit: nothing.
.section .text.CourseMapInit, "ax", @progbits
.globl CourseMapInit
CourseMapInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x44                        # 0x00440000
    addiu $a0, $a0, -0xFB0
    lui $a1, 0x45                        # 0x00450000
    addiu $a1, $a1, -0x7720
    lui $a2, 0x1                         # 0x00014010
    ori $a2, $a2, 0x4010
    sw $ra, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x6CF0
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x6200
    li $a2, 0x2278
    jal LoadPacked
     sw $v0, 0x2C($s0)
    lui $a0, %hi(CourseMapEnd)
    addiu $a0, $a0, %lo(CourseMapEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a0, %hi(CourseMapStart)
    addiu $a0, $a0, %lo(CourseMapStart)
    li $v0, 0x40
    sh $v0, 0x30($s0)
    sh $v0, 0x32($s0)
    li $v0, 0x13
    sw $s1, 0x34($s0)
    jal TaskSetStep
     sh $v0, 0x38($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8002115C CourseMapStart
# WHAT IT DOES: Gets the map ready to be drawn once it is loaded.
# HOW: Runs for one frame.
# Entry: the task's work. Exit: nothing.
.section .text.CourseMapStart, "ax", @progbits
.globl CourseMapStart
CourseMapStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal TileMapInit
     lw $a1, 0x2C($a0)
    lui $a0, %hi(CourseMapDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CourseMapDraw)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021184 CourseMapDraw
# WHAT IT DOES: Draws the map.
# HOW: As long as the first course is not won the sprite is drawn too, its two pictures taking turns every eight frames.
# Entry: the task's work. Exit: nothing.
.section .text.CourseMapDraw, "ax", @progbits
.globl CourseMapDraw
CourseMapDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    li $a0, 0xA
    addu $a1, $zero, $zero
    lui $a2, %hi(TileMapDraw)
    addiu $a2, $a2, %lo(TileMapDraw)
    sw $ra, 0x14($sp)
    jal DrawAdd
     addu $a3, $s0, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x4($v0)
    bne $v0, $zero, 3f
     nop
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    lbu $v1, 0x10($v0)
    li $v0, 0x5
    bne $v1, $v0, 3f
     nop
    lui $v0, %hi(frame_counter)
    lhu $v0, %lo(frame_counter)($v0)
    andi $v0, $v0, 0x7
    bne $v0, $zero, 1f
     li $a0, 0x8
    lhu $v0, 0x38($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x38($s0)
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0x15
    bne $v0, $zero, 2f
     li $a1, 0x7
    li $v0, 0x13
    sh $v0, 0x38($s0)
    li $a0, 0x8
1:
    li $a1, 0x7
2:
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addiu $a3, $s0, 0x30
3:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021238 CourseMapEnd
# WHAT IT DOES: Gives the map and the sheet back.
# HOW: Nothing else to clear up.
# Entry: the task's work. Exit: nothing.
.section .text.CourseMapEnd, "ax", @progbits
.globl CourseMapEnd
CourseMapEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x2C($s0)
    lw $a0, 0x34($s0)
    jal BlockFree
     sw $v0, 0x2C($s0)
    sw $v0, 0x34($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
