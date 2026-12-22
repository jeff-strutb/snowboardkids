# The picture of the course under the cursor, in two halves that turn over when the
# cursor moves, and the two words beside it.

.set noreorder
.set noat
.set nomacro

# @routine 800206B4 CoursePictureInit
# WHAT IT DOES: Starts the task of the course's picture.
# HOW: Asks for the sheet and waits for it.
# Entry: the task's work. Exit: nothing.
.section .text.CoursePictureInit, "ax", @progbits
.globl CoursePictureInit
CoursePictureInit:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x44                        # 0x00440000
    addiu $a0, $a0, -0x6000
    lui $a1, 0x44                        # 0x00440000
    addiu $a1, $a1, -0xFB0
    sw $ra, 0x24($sp)
    jal LoadPacked
     ori $a2, $zero, 0xB198
    lui $a0, %hi(CoursePictureEnd)
    addiu $a0, $a0, %lo(CoursePictureEnd)
    jal TaskSetEnd
     sw $v0, 0xF8($s0)
    lui $a0, %hi(CoursePictureSetUp)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CoursePictureSetUp)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80020708 CoursePictureSetUp
# WHAT IT DOES: Sets the four halves and the two words up.
# HOW: Two halves show the course in front and two more stand on their backs. All of them begin with the same course.
# Entry: the task's work. Exit: nothing.
.section .text.CoursePictureSetUp, "ax", @progbits
.globl CoursePictureSetUp
CoursePictureSetUp:
    addiu $sp, $sp, -0x70
    sw $s4, 0x58($sp)
    addu $s4, $a0, $zero
    sw $ra, 0x6C($sp)
    sw $fp, 0x68($sp)
    sw $s7, 0x64($sp)
    sw $s6, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s3, 0x54($sp)
    sw $s2, 0x50($sp)
    sw $s1, 0x4C($sp)
    jal SceneMemory
     sw $s0, 0x48($sp)
    addu $s5, $zero, $zero
    li $fp, -0x46
    addu $s3, $s4, $zero
    addu $s6, $zero, $zero
    sw $v0, 0x44($sp)
1:
    addu $s2, $zero, $zero
    sll $s7, $s5, 12
2:
    addu $v0, $s6, $s2
    sll $s1, $v0, 1
    addu $s0, $s1, $v0
    sll $s0, $s0, 2
    addu $s0, $s0, $v0
    sll $s0, $s0, 2
    addu $s0, $s4, $s0
    addiu $a0, $s0, 0x1C
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    addu $s1, $s1, $s4
    sh $s7, 0xF0($s1)
    lui $a3, 0x3A                        # 0x003A0000
    lui $v0, 0xFF70                      # 0xFF700000
    sw $v0, 0x38($s0)
    sll $v0, $s2, 6
    lui $v1, %hi(course_picture_corners)
    addiu $v1, $v1, %lo(course_picture_corners)
    addu $v0, $v0, $v1
    sw $zero, 0x30($s0)
    sw $a3, 0x34($s0)
    sw $v0, 0x18($s0)
    lw $a3, 0x44($sp)
    lbu $v0, 0xB30($a3)
    lui $a3, %hi(course_picture_frames)
    addiu $a3, $a3, %lo(course_picture_frames)
    sll $v0, $v0, 1
    addu $v0, $v0, $a3
    lhu $a1, 0x0($v0)
    addu $a1, $a1, $s2
    sh $a1, 0xE8($s1)
    lw $a0, 0xF8($s4)
    addiu $a2, $sp, 0x30
    jal SheetFindPicture
     andi $a1, $a1, 0xFFFF
    lw $v0, 0x30($sp)
    sw $v0, 0x3C($s0)
    lw $v0, 0x34($sp)
    sw $v0, 0x40($s0)
    lhu $v0, 0x38($sp)
    sb $v0, 0x44($s0)
    lhu $v1, 0x3A($sp)
    addiu $s2, $s2, 0x1
    li $v0, 0xFF
    sb $v0, 0x46($s0)
    slti $v0, $s2, 0x2
    bne $v0, $zero, 2b
     sb $v1, 0x45($s0)
    li $v0, -0x68
    sh $v0, 0x0($s3)
    sh $fp, 0x2($s3)
    lw $a3, 0x44($sp)
    lbu $v0, 0xB30($a3)
    lui $a3, %hi(course_picture_frames)
    addiu $a3, $a3, %lo(course_picture_frames)
    sll $v0, $v0, 1
    addu $v0, $v0, $a3
    lhu $v0, 0x0($v0)
    addiu $fp, $fp, 0x10
    addu $v0, $v0, $s5
    sh $v0, 0x8($s3)
    lw $v0, 0xF8($s4)
    addiu $s6, $s6, 0x2
    addiu $s5, $s5, 0x1
    sw $v0, 0x4($s3)
    slti $v0, $s5, 0x2
    bne $v0, $zero, 1b
     addiu $s3, $s3, 0xC
    lui $a0, %hi(CoursePictureShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CoursePictureShow)
    lw $ra, 0x6C($sp)
    lw $fp, 0x68($sp)
    lw $s7, 0x64($sp)
    lw $s6, 0x60($sp)
    lw $s5, 0x5C($sp)
    lw $s4, 0x58($sp)
    lw $s3, 0x54($sp)
    lw $s2, 0x50($sp)
    lw $s1, 0x4C($sp)
    lw $s0, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 800208AC CoursePictureShow
# WHAT IT DOES: Draws the two words, or begins to turn the picture over.
# HOW: The scene's state tells when; the turning begins in the same frame.
# Entry: the task's work. Exit: nothing.
.section .text.CoursePictureShow, "ax", @progbits
.globl CoursePictureShow
CoursePictureShow:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lbu $v1, 0xB2F($v0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     addu $s1, $zero, $zero
    lui $a0, %hi(CoursePictureTurnStart)
    jal TaskRunStep
     addiu $a0, $a0, %lo(CoursePictureTurnStart)
    j 2f
     nop
1:
    li $a0, 0x8
    li $a1, 0x7
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x2
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0xC
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80020924 CoursePictureTurnStart
# WHAT IT DOES: Gives the halves the pictures they need for the turn.
# HOW: The ones in front get the course that was left, the ones behind the course that comes.
# Entry: the task's work. Exit: nothing.
.section .text.CoursePictureTurnStart, "ax", @progbits
.globl CoursePictureTurnStart
CoursePictureTurnStart:
    addiu $sp, $sp, -0x48
    sw $s3, 0x34($sp)
    addu $s3, $a0, $zero
    sw $s0, 0x28($sp)
    addu $s0, $zero, $zero
    sw $s1, 0x2C($sp)
    addu $s1, $s3, $zero
    sw $ra, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    jal SceneMemory
     sw $s2, 0x30($sp)
    lbu $v1, 0xB30($v0)
    addu $s2, $s1, $zero
    lbu $v0, 0xB31($v0)
    sll $v1, $v1, 1
    lui $s5, %hi(course_picture_frames)
    addu $s5, $s5, $v1
    lhu $s5, %lo(course_picture_frames)($s5)
    sll $v0, $v0, 1
    lui $s4, %hi(course_picture_frames)
    addu $s4, $s4, $v0
    lhu $s4, %lo(course_picture_frames)($s4)
1:
    lhu $v0, 0xF0($s2)
    bne $v0, $zero, 2f
     andi $a1, $s0, 0x1
    lw $a0, 0xF8($s3)
    j 3f
     addu $a1, $s4, $a1
2:
    lw $a0, 0xF8($s3)
    addu $a1, $s5, $a1
3:
    andi $a1, $a1, 0xFFFF
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lw $v0, 0x10($sp)
    sw $v0, 0x3C($s1)
    lw $v0, 0x14($sp)
    addiu $s2, $s2, 0x2
    addiu $s0, $s0, 0x1
    sw $v0, 0x40($s1)
    slti $v0, $s0, 0x4
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x34
    lui $a0, %hi(CoursePictureTurn)
    jal TaskRunStep
     addiu $a0, $a0, %lo(CoursePictureTurn)
    lw $ra, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80020A00 CoursePictureTurn
# WHAT IT DOES: Turns the four halves and draws them.
# HOW: A sixteenth of a turn in a frame, up or down as the cursor went. After half a turn the words change and the scene may go on.
# Entry: the task's work. Exit: nothing.
.section .text.CoursePictureTurn, "ax", @progbits
.globl CoursePictureTurn
CoursePictureTurn:
    addiu $sp, $sp, -0x30
    sw $s4, 0x20($sp)
    addu $s4, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $zero, $zero
    sw $ra, 0x2C($sp)
    sw $s6, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s5, $v0, $zero
    lbu $v0, 0xB32($s5)
    li $s3, 0x18
    addu $s2, $s4, $zero
    li $v1, -0x200
    sltiu $v0, $v0, 0x1
    subu $v0, $zero, $v0
    and $v0, $v0, $v1
    ori $s6, $v0, 0x200
1:
    addu $s0, $s4, $s3
    addiu $a0, $s0, 0x4
    lhu $a1, 0xF0($s2)
    addiu $s3, $s3, 0x34
    addiu $s1, $s1, 0x1
    addu $a1, $a1, $s6
    andi $a1, $a1, 0x1FFF
    jal TurnX
     sh $a1, 0xF0($s2)
    li $a0, 0x9
    jal TurnedPictureShow
     addu $a1, $s0, $zero
    slti $v0, $s1, 0x4
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0x2
    lhu $v0, 0xF0($s4)
    sltiu $v1, $v0, 0x1
    xori $v0, $v0, 0x1000
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 3f
     addu $s1, $zero, $zero
    sb $zero, 0xB2F($s5)
    lui $v1, %hi(course_picture_frames)
    addiu $v1, $v1, %lo(course_picture_frames)
    addu $a0, $s4, $zero
2:
    lbu $v0, 0xB30($s5)
    sll $v0, $v0, 1
    addu $v0, $v0, $v1
    lhu $v0, 0x0($v0)
    addu $v0, $v0, $s1
    sh $v0, 0x8($a0)
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x2
    bne $v0, $zero, 2b
     addiu $a0, $a0, 0xC
    lui $a0, %hi(CoursePictureShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CoursePictureShow)
3:
    lw $ra, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80020B18 CoursePictureEnd
# WHAT IT DOES: Gives the sheet back when the task ends.
# HOW: Nothing else to clear up.
# Entry: the task's work. Exit: nothing.
.section .text.CoursePictureEnd, "ax", @progbits
.globl CoursePictureEnd
CoursePictureEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0xF8($s0)
    sw $v0, 0xF8($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
