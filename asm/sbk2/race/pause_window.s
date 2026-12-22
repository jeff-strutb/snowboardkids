# The window with three lines that stands on the screen while the race is
# paused.

.set noreorder
.set noat
.set nomacro

# @routine 8004E6F8 PauseWindowInit
# WHAT IT DOES: Starts the pause window.
# HOW: Loads the window and the lines, which stand eight points apart.
# Entry: the panel. Exit: nothing.
.section .text.PauseWindowInit, "ax", @progbits
.globl PauseWindowInit
PauseWindowInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    jal CourseThingsLoadFirstSmall
     nop
    jal CourseThingsLoadLargeFile
     sw $v0, 0x24($s0)
    addu $a1, $zero, $zero
    li $a2, -0x1C
    li $a0, -0xC
    addu $v1, $s0, $zero
    sw $v0, 0x4($s0)
1:
    sh $a2, 0x0($v1)
    sh $a0, 0x2($v1)
    lw $v0, 0x4($s0)
    addiu $a0, $a0, 0x8
    addiu $a1, $a1, 0x1
    sw $v0, 0x4($v1)
    slti $v0, $a1, 0x3
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0xC
    lui $a0, %hi(PauseWindowEnd)
    addiu $a0, $a0, %lo(PauseWindowEnd)
    li $v0, 0x1B
    sh $v0, 0x8($s0)
    li $v0, 0x1C
    sh $v0, 0x14($s0)
    li $v0, 0x1D
    jal TaskSetEnd
     sh $v0, 0x20($s0)
    lui $a0, %hi(PauseWindowShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PauseWindowShow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004E794 PauseWindowShow
# WHAT IT DOES: Draws the pause window while the race is paused.
# HOW: The line under the cursor has another palette.
# Entry: the panel. Exit: nothing.
.section .text.PauseWindowShow, "ax", @progbits
.globl PauseWindowShow
PauseWindowShow:
    addiu $sp, $sp, -0x58
    sw $s5, 0x4C($sp)
    addu $s5, $a0, $zero
    sw $ra, 0x50($sp)
    sw $s4, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s2, 0x40($sp)
    sw $s1, 0x3C($sp)
    jal SceneMemory
     sw $s0, 0x38($sp)
    addu $s2, $v0, $zero
    lbu $v1, 0x76($s2)
    li $v0, 0x1
    bne $v1, $v0, 3f
     addu $s1, $zero, $zero
    li $s4, 0x12
    li $s3, 0x11
    addu $s0, $s5, $zero
1:
    lbu $v0, 0x77($s2)
    bnel $v0, $s1, 2f
     sb $s3, 0xA($s0)
    sb $s4, 0xA($s0)
2:
    li $a0, 0xC
    li $a1, 0x6
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x3
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0xC
    li $v0, 0x1
    li $v1, 0x80
    sw $v0, 0x10($sp)
    li $v0, 0xFF
    sw $v0, 0x24($sp)
    li $v0, 0xC
    sw $v0, 0x2C($sp)
    li $v0, 0x6
    sw $zero, 0x14($sp)
    sw $v1, 0x18($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $v1, 0x28($sp)
    sw $v0, 0x30($sp)
    lw $a0, 0x24($s5)
    li $a1, -0x20
    li $a2, -0x8
    jal WindowFrameDrawColour
     li $a3, 0x4
3:
    lw $ra, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8004E884 PauseWindowEnd
# WHAT IT DOES: Ends the pause window.
# HOW: Gives the lines and the window back.
# Entry: the panel. Exit: nothing.
.section .text.PauseWindowEnd, "ax", @progbits
.globl PauseWindowEnd
PauseWindowEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0x24($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0x24($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
