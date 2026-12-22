# The little window that asks for how many laps a course is raced.

.set noreorder
.set noat
.set nomacro

# @routine 800218AC LapsWindowInit
# WHAT IT DOES: Sets the window up.
# HOW: The title stands in the middle by its width; the number is a text of one digit between two arrows.
# Entry: the task's work. Exit: nothing.
.section .text.LapsWindowInit, "ax", @progbits
.globl LapsWindowInit
LapsWindowInit:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    li $a0, 0x1
    jal LettersLoad
     addu $s4, $v0, $zero
    jal CourseThingsLoadFirstSmall
     addu $s3, $v0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    ori $a2, $zero, 0x8A08
    jal LoadPacked
     sw $v0, 0x54($s1)
    lui $a0, %hi(LapsWindowEnd)
    addiu $a0, $a0, %lo(LapsWindowEnd)
    jal TaskSetEnd
     addu $s2, $v0, $zero
    lui $s0, %hi(laps_window_title)
    addiu $s0, $s0, %lo(laps_window_title)
    addu $a0, $s0, $zero
    jal MessageWidth
     sb $zero, 0x60($s1)
    addu $a1, $zero, $zero
    li $t0, 0x1C
    li $a3, 0xFF
    addu $a0, $s1, $zero
    li $a2, -0x28
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    li $v1, 0x120
    subu $v1, $v1, $v0
    srl $v0, $v1, 31
    addu $v1, $v1, $v0
    sra $v1, $v1, 1
    addiu $v1, $v1, -0x90
    li $v0, -0x8
    sh $v0, 0x2E($s1)
    li $v0, 0xFF
    sh $v0, 0x38($s1)
    sh $v0, 0x3A($s1)
    li $v0, 0x5
    sh $v1, 0x2C($s1)
    sw $s3, 0x34($s1)
    sw $s0, 0x30($s1)
    sb $v0, 0x3C($s1)
1:
    sh $a2, 0x0($a0)
    sh $t0, 0x2($a0)
    sw $s2, 0x4($a0)
    sh $a1, 0x8($a0)
    sh $a3, 0xA($a0)
    sb $zero, 0xD($a0)
    sb $zero, 0xC($a0)
    addiu $a0, $a0, 0x10
    addiu $a1, $a1, 0x1
    slti $v0, $a1, 0x2
    bne $v0, $zero, 1b
     addiu $a2, $a2, 0x40
    lbu $a1, 0xB46($s4)
    lhu $v1, 0x2($s1)
    lui $a0, %hi(LapsWindowDraw)
    addiu $a0, $a0, %lo(LapsWindowDraw)
    ori $v0, $zero, 0xFFFF
    sh $v0, 0x5A($s1)
    li $v0, -0x6
    sh $v0, 0x40($s1)
    addiu $v0, $s1, 0x58
    sw $v0, 0x44($s1)
    li $v0, 0xFF
    sh $v0, 0x4C($s1)
    sh $v0, 0x4E($s1)
    li $v0, 0x5
    sw $s3, 0x48($s1)
    sb $v0, 0x50($s1)
    addiu $v1, $v1, 0x2
    sh $a1, 0x58($s1)
    jal TaskSetStep
     sh $v1, 0x42($s1)
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80021A20 LapsWindowDraw
# WHAT IT DOES: Draws the window while the laps are asked for and until the course is confirmed.
# HOW: The arrows fade in and out as long as the number can be changed.
# Entry: the task's work. Exit: nothing.
.section .text.LapsWindowDraw, "ax", @progbits
.globl LapsWindowDraw
LapsWindowDraw:
    addiu $sp, $sp, -0x40
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    jal SceneMemory
     sw $s1, 0x2C($sp)
    addu $s3, $v0, $zero
    lbu $v1, 0xB2F($s3)
    li $v0, 0x3
    bne $v1, $v0, 3f
     li $v0, 0xFF
    lbu $v0, 0x60($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0x60($s0)
    andi $v0, $v0, 0xFF
    sltiu $v0, $v0, 0x11
    beq $v0, $zero, 1f
     nop
    lhu $v0, 0xA($s0)
    lhu $v1, 0x1A($s0)
    addiu $v0, $v0, -0x8
    j 2f
     addiu $v1, $v1, -0x8
1:
    lhu $v0, 0xA($s0)
    lhu $v1, 0x1A($s0)
    addiu $v0, $v0, 0x8
    addiu $v1, $v1, 0x8
2:
    sh $v0, 0xA($s0)
    sh $v1, 0x1A($s0)
    lbu $v1, 0x60($s0)
    li $v0, 0x20
    bne $v1, $v0, 4f
     li $v0, 0xFF
3:
    sb $zero, 0x60($s0)
    sh $v0, 0xA($s0)
    sh $v0, 0x1A($s0)
4:
    lbu $v0, 0xB2F($s3)
    addiu $v0, $v0, -0x2
    sltiu $v0, $v0, 0x2
    beq $v0, $zero, 6f
     li $v0, 0x4
    sw $v0, 0x10($sp)
    li $v0, 0x60
    sw $v0, 0x18($sp)
    li $v0, 0xC0
    sw $v0, 0x1C($sp)
    li $v0, 0x8
    sw $zero, 0x14($sp)
    sw $v0, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x54($s0)
    li $a1, -0x40
    li $a2, -0x8
    li $a3, 0x8
    addu $s2, $zero, $zero
    jal WindowFrameDraw
     addu $s1, $s0, $zero
    li $a0, 0x8
    li $a1, 0x1
    lui $a2, %hi(LettersDrawLine)
    addiu $a2, $a2, %lo(LettersDrawLine)
    jal DrawAdd
     addiu $a3, $s0, 0x2C
5:
    li $a0, 0x8
    li $a1, 0x1
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s1, $zero
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x2
    bne $v0, $zero, 5b
     addiu $s1, $s1, 0x10
    li $a0, 0x8
    li $a1, 0x1
    lbu $v0, 0xB46($s3)
    lui $a2, %hi(LettersDrawLine)
    addiu $a2, $a2, %lo(LettersDrawLine)
    addiu $a3, $s0, 0x40
    jal DrawAdd
     sh $v0, 0x58($s0)
6:
    lw $ra, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80021B88 LapsWindowEnd
# WHAT IT DOES: Gives the window's files back.
# HOW: The letters, the frame and the arrows' sheet.
# Entry: the task's work. Exit: nothing.
.section .text.LapsWindowEnd, "ax", @progbits
.globl LapsWindowEnd
LapsWindowEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x34($s0)
    lw $a0, 0x54($s0)
    jal BlockFree
     sw $v0, 0x34($s0)
    lw $a0, 0x4($s0)
    jal BlockFree
     sw $v0, 0x54($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
