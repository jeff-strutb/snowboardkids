# Two models of one course whose picture blinks while the race says so.

.set noreorder
.set noat
.set nomacro

# @routine 8A0BB2B0 BlinkingPairSetUp
# WHAT IT DOES: Sets up the two models. Nothing is known to call it.
# HOW: Both stand at fixed places and share the files of course 8.
# Entry: the task. Exit: nothing.
.section .text.BlinkingPairSetUp, "ax", @progbits
.globl BlinkingPairSetUp
BlinkingPairSetUp:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal CourseLoadPlainFile
     li $a0, 0x8
    li $a0, 0x8
    jal CourseLoadThirdFile
     sw $v0, 0x24($s0)
    addu $a0, $s0, $zero
    li $a1, 0x98A
    sw $v0, 0x28($s0)
    jal TurnY
     sw $zero, 0x2C($s0)
    lui $v0, 0x130F                      # 0x130F588E
    ori $v0, $v0, 0x588E
    lui $v1, 0xDB7                       # 0x0DB72F2C
    ori $v1, $v1, 0x2F2C
    lw $a2, 0x24($s0)
    lw $a3, 0x28($s0)
    addiu $a0, $s0, 0x3C
    addu $a1, $zero, $zero
    sw $v0, 0x14($s0)
    lui $v0, 0x393                       # 0x03930000
    sw $v0, 0x18($s0)
    sw $v1, 0x1C($s0)
    sw $zero, 0x68($s0)
    sw $a2, 0x60($s0)
    jal TurnY
     sw $a3, 0x64($s0)
    lui $v1, 0x3045                      # 0x30458CB2
    ori $v1, $v1, 0x8CB2
    lui $a0, %hi(BlinkingPairEnd)
    addiu $a0, $a0, %lo(BlinkingPairEnd)
    lui $v0, 0x3000                      # 0x30000000
    sw $zero, 0x50($s0)
    sw $v0, 0x54($s0)
    jal TaskSetEnd
     sw $v1, 0x58($s0)
    lui $a0, %hi(BlinkingPairRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BlinkingPairRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8A0BB368 BlinkingPairRun
# WHAT IT DOES: Draws the two models in the four views.
# HOW: A model at rest shows the first of its three looks; one that blinks changes between the other two each frame.
# Entry: the task. Exit: nothing.
.section .text.BlinkingPairRun, "ax", @progbits
.globl BlinkingPairRun
BlinkingPairRun:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lbu $v0, 0x80($s0)
    beq $v0, $zero, 2f
     nop
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1f
     nop
    jal CourseThirdRecord
     li $a0, 0x8
    j 3f
     addiu $v0, $v0, 0x10
1:
    jal CourseThirdRecord
     li $a0, 0x8
    j 3f
     addiu $v0, $v0, 0x20
2:
    jal CourseThirdRecord
     li $a0, 0x8
3:
    sw $v0, 0x20($s1)
    lbu $v0, 0x81($s0)
    beq $v0, $zero, 5f
     nop
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 4f
     nop
    jal CourseThirdRecord
     li $a0, 0x8
    j 6f
     addiu $v0, $v0, 0x10
4:
    jal CourseThirdRecord
     li $a0, 0x8
    j 6f
     addiu $v0, $v0, 0x20
5:
    jal CourseThirdRecord
     li $a0, 0x8
6:
    sw $v0, 0x5C($s1)
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
7:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addu $a0, $s0, $zero
    jal SeenModelShow
     addiu $a1, $s1, 0x3C
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 7b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8A0BB45C BlinkingPairEnd
# WHAT IT DOES: Ends the two models.
# HOW: Gives the model's two files back.
# Entry: the task. Exit: nothing.
.section .text.BlinkingPairEnd, "ax", @progbits
.globl BlinkingPairEnd
BlinkingPairEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    sw $v0, 0x28($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
