# A sound that is heard when the first rider of each lap comes past one part of
# the course.

.set noreorder
.set noat
.set nomacro

# @routine 870BBAF8 LineSoundSetUp
# WHAT IT DOES: Sets up the sound of the passing riders.
# HOW: Waits for the first lap.
# Entry: the task. Exit: nothing.
.section .text.LineSoundSetUp, "ax", @progbits
.globl LineSoundSetUp
LineSoundSetUp:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    sh $zero, 0x0($a0)
    lui $a0, %hi(LineSoundRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LineSoundRun)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 870BBB1C LineSoundRun
# WHAT IT DOES: Plays the sound when a rider on the awaited lap comes to ground cells 0x95 to 0xA1.
# HOW: Goes through the riders and counts the lap on at once, so that the sound comes once a lap.
# Entry: the task. Exit: nothing.
.section .text.LineSoundRun, "ax", @progbits
.globl LineSoundRun
LineSoundRun:
    addiu $sp, $sp, -0x38
    sw $s3, 0x2C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s2, $v0, $zero
    lbu $v0, 0x5F($s2)
    blez $v0, 3f
     addu $s0, $zero, $zero
    addu $s1, $zero, $zero
1:
    lw $v0, 0x10($s2)
    lh $v1, 0x0($s3)
    addu $a0, $s1, $v0
    lbu $v0, 0xBC5($a0)
    bne $v0, $v1, 2f
     addu $a1, $v1, $zero
    lhu $v0, 0xB94($a0)
    addiu $v0, $v0, -0x95
    sltiu $v0, $v0, 0xD
    beq $v0, $zero, 2f
     addiu $v0, $a1, 0x1
    sh $v0, 0x0($s3)
    li $a0, 0x4D
    jal SoundOnceFullEcho
     li $a1, 0x6
2:
    lbu $v0, 0x5F($s2)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0xBE8
3:
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38
