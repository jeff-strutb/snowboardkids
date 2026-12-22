# The model of course 9 that turns to and fro over the track and
# throws things at the riders.

.set noreorder
.set noat
.set nomacro

# @routine 8B0BB8E8 SwingingThrowerLoad
# WHAT IT DOES: Loads the swinging model and puts it in its place.
# HOW: Its directions are counted from 0x2A0; it starts at one end of its swing.
# Entry: the task. Exit: nothing.
.section .text.SwingingThrowerLoad, "ax", @progbits
.globl SwingingThrowerLoad
SwingingThrowerLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal CourseLoadPlainFile
     li $a0, 0x9
    li $a0, 0x9
    jal CourseLoadThirdFile
     sw $v0, 0x24($s0)
    li $a0, 0x9
    sw $v0, 0x28($s0)
    jal CourseThirdRecord
     sw $zero, 0x2C($s0)
    lui $t0, 0xFD71                      # 0xFD71ABE1
    ori $t0, $t0, 0xABE1
    lui $a3, 0x1E37                      # 0x1E37049C
    ori $a3, $a3, 0x49C
    lui $a2, 0xF61F                      # 0xF61F3676
    ori $a2, $a2, 0x3676
    li $v1, 0x400
    sh $v1, 0x4A($s0)
    lhu $a1, 0x4A($s0)
    addu $a0, $s0, $zero
    addiu $v0, $v0, 0x90
    sw $v0, 0x20($a0)
    li $v0, 0xF
    sh $v0, 0x4E($a0)
    li $v0, 0x1E
    sw $t0, 0x3C($a0)
    sw $a3, 0x40($a0)
    sw $a2, 0x44($a0)
    sh $zero, 0x4C($a0)
    sh $zero, 0x48($a0)
    sh $v0, 0x50($a0)
    addiu $a1, $a1, 0x2A0
    jal TurnY
     andi $a1, $a1, 0xFFFF
    lui $a0, %hi(SwingingThrowerEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(SwingingThrowerEnd)
    lui $a0, %hi(SwingingThrowerRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SwingingThrowerRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8B0BB9A4 SwingingThrowerRun
# WHAT IT DOES: Swings the model from side to side, keeps riders off it and throws when one comes near.
# HOW: It rests 15 frames at each end. It throws two things at a time, only when a rider is on the
#   pieces of ground 0x38 to 0x3C; the time to the next throw comes from chance and stands still during rests.
# Entry: the task. Exit: nothing.
.section .text.SwingingThrowerRun, "ax", @progbits
.globl SwingingThrowerRun
SwingingThrowerRun:
    addiu $sp, $sp, -0x38
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s3, $v0, $zero
    lbu $v0, 0x76($s3)
    bne $v0, $zero, 12f
     addiu $a0, $s1, 0x14
    lh $v1, 0x48($s1)
    li $v0, 0x1
    beq $v1, $v0, 3f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $v1, $zero, 2f
     nop
    j 6f
     nop
1:
    beq $v1, $v0, 4f
     li $v0, 0x3
    beq $v1, $v0, 5f
     nop
    j 6f
     nop
2:
    lhu $v0, 0x4E($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x4E($s1)
    sll $v0, $v0, 16
    bne $v0, $zero, 6f
     nop
    lhu $v0, 0x48($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x48($s1)
3:
    lhu $v0, 0x50($s1)
    lhu $v1, 0x4A($s1)
    addiu $v0, $v0, -0x1
    addiu $v1, $v1, -0x10
    sh $v1, 0x4A($s1)
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    sh $v0, 0x50($s1)
    li $v0, -0x400
    bne $v1, $v0, 6f
     li $v1, 0xF
    lhu $v0, 0x48($s1)
    sh $v1, 0x4E($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x48($s1)
4:
    lhu $v0, 0x4E($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x4E($s1)
    sll $v0, $v0, 16
    bne $v0, $zero, 6f
     nop
    lhu $v0, 0x48($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x48($s1)
5:
    lhu $v0, 0x50($s1)
    lhu $v1, 0x4A($s1)
    addiu $v0, $v0, -0x1
    addiu $v1, $v1, 0x10
    sh $v1, 0x4A($s1)
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    sh $v0, 0x50($s1)
    li $v0, 0x400
    bne $v1, $v0, 6f
     li $v0, 0xF
    sh $zero, 0x48($s1)
    sh $v0, 0x4E($s1)
6:
    lhu $v0, 0x4C($s1)
    addiu $v0, $v0, 0x40
    sh $v0, 0x4C($s1)
    lbu $v0, 0x5E($s3)
    blez $v0, 8f
     addu $s0, $zero, $zero
    addu $s2, $zero, $zero
7:
    lw $a2, 0x10($s3)
    addiu $a0, $s1, 0x14
    lui $a1, 0x20                        # 0x00200000
    jal TouchPushByBall
     addu $a2, $a2, $s2
    lbu $v0, 0x5E($s3)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 7b
     addiu $s2, $s2, 0xBE8
8:
    lhu $a1, 0x4A($s1)
    addu $a0, $s1, $zero
    addiu $a1, $a1, 0x2A0
    jal TurnY
     andi $a1, $a1, 0xFFFF
    lh $v0, 0x50($s1)
    bne $v0, $zero, 12f
     addiu $a0, $s1, 0x14
    jal RandomNext
     addu $s0, $zero, $zero
    andi $v0, $v0, 0xF
    addiu $v0, $v0, 0xF
    sh $v0, 0x50($s1)
    lbu $v0, 0x5E($s3)
    blez $v0, 11f
     addu $a0, $v0, $zero
    lw $v1, 0x10($s3)
9:
    lhu $v0, 0xB94($v1)
    addiu $v0, $v0, -0x38
    sltiu $v0, $v0, 0x5
    bne $v0, $zero, 10f
     nop
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $a0
    bne $v0, $zero, 9b
     addiu $v1, $v1, 0xBE8
10:
    lbu $v0, 0x5E($s3)
    slt $v0, $s0, $v0
    beq $v0, $zero, 11f
     addu $a0, $zero, $zero
    lhu $a1, 0x4A($s1)
    addiu $s0, $s1, 0x14
    addu $a2, $s0, $zero
    addiu $a1, $a1, 0x2A0
    sll $a1, $a1, 16
    jal CourseShotFire
     sra $a1, $a1, 16
    lhu $a1, 0x4A($s1)
    li $a0, 0x1
    addu $a2, $s0, $zero
    addiu $a1, $a1, 0x2A0
    sll $a1, $a1, 16
    jal CourseShotFire
     sra $a1, $a1, 16
11:
    addiu $a0, $s1, 0x14
12:
    addiu $a1, $s1, 0x3C
    jal memcpy
     li $a2, 0xC
    lh $a0, 0x4C($s1)
    jal Sine
     addu $s0, $zero, $zero
    sll $v1, $v0, 3
    lw $a0, 0x18($s1)
    subu $v1, $v1, $v0
    sll $v1, $v1, 6
    addu $a0, $a0, $v1
    sw $a0, 0x18($s1)
    addu $a0, $s0, $zero
13:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 13b
     addu $a0, $s0, $zero
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8B0BBC2C SwingingThrowerEnd
# WHAT IT DOES: Gives back the memory of the swinging model.
# HOW: Frees its shapes and its pictures.
# Entry: the task. Exit: nothing.
.section .text.SwingingThrowerEnd, "ax", @progbits
.globl SwingingThrowerEnd
SwingingThrowerEnd:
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
