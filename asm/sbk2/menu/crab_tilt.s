# The crab of the town: it rocks from side to side or rolls round, as its
# action says.

.set noreorder
.set noat
.set nomacro

# @routine 80007380 CrabTiltStart
# WHAT IT DOES: Starts the crab's rocking.
# HOW: Clears its angles and their steps.
# Entry: the task's work. Exit: nothing.
.section .text.CrabTiltStart, "ax", @progbits
.globl CrabTiltStart
CrabTiltStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(CrabTiltEnd)
    addiu $a0, $a0, %lo(CrabTiltEnd)
    sw $ra, 0x14($sp)
    jal TaskSetEnd
     nop
    lui $a0, %hi(CrabTiltUpdate)
    addiu $a0, $a0, %lo(CrabTiltUpdate)
    sh $zero, 0x8($s0)
    sh $zero, 0x6($s0)
    sh $zero, 0x4($s0)
    sh $zero, 0xE($s0)
    sh $zero, 0xC($s0)
    sh $zero, 0xA($s0)
    sh $zero, 0x14($s0)
    sh $zero, 0x12($s0)
    jal TaskSetStep
     sh $zero, 0x10($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800073E0 CrabTiltUpdate
# WHAT IT DOES: Turns the crab: upright, rocking, or rolling one way or the other.
# HOW: Action 1 rocks between two angles, 2 and 3 roll, any other stands. The turn is made about a point above
#   its feet: down by that much, turned, and up again.
# Entry: the task's work. Exit: nothing.
.section .text.CrabTiltUpdate, "ax", @progbits
.globl CrabTiltUpdate
CrabTiltUpdate:
    addiu $sp, $sp, -0x40
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s0, 0x30($sp)
    lw $v1, 0x0($s1)
    lb $v0, 0x3C($v1)
    li $a0, 0x1
    bne $v0, $a0, 1f
     nop
    jal TaskEnd
     nop
    j 9f
     nop
1:
    lb $v1, 0x3D($v1)
    beq $v1, $a0, 3f
     slti $v0, $v1, 0x2
    bnel $v0, $zero, 2f
     sh $zero, 0x8($s1)
    li $v0, 0x2
    beq $v1, $v0, 5f
     li $v0, 0x3
    beq $v1, $v0, 6f
     li $v0, -0x222
    sh $zero, 0x8($s1)
2:
    sh $zero, 0x6($s1)
    sh $zero, 0x4($s1)
    sh $zero, 0xE($s1)
    sh $zero, 0xC($s1)
    sh $zero, 0xA($s1)
    sh $zero, 0x14($s1)
    sh $zero, 0x12($s1)
    j 7f
     sh $zero, 0x10($s1)
3:
    lh $v0, 0x14($s1)
    blez $v0, 4f
     nop
    lh $v0, 0x8($s1)
    slti $v0, $v0, 0xE4
    bne $v0, $zero, 8f
     lui $t0, 0xFFFB                      # 0xFFFB0000
    j 6f
     li $v0, -0x5B
4:
    bgez $v0, 6f
     li $v0, 0x44
    lh $v0, 0x8($s1)
    slti $v0, $v0, -0xE3
    beq $v0, $zero, 7f
     li $v0, 0x5B
    j 7f
     sh $v0, 0x14($s1)
5:
    li $v0, 0x222
6:
    sh $v0, 0x14($s1)
7:
    lui $t0, 0xFFFB                      # 0xFFFB3334
8:
    lhu $v0, 0x4($s1)
    lhu $a1, 0x10($s1)
    lhu $v1, 0x6($s1)
    lhu $a2, 0x12($s1)
    lhu $a0, 0x8($s1)
    lhu $a3, 0x14($s1)
    ori $t0, $t0, 0x3334
    lui $s0, %hi(ground_pull_x)
    addiu $s0, $s0, %lo(ground_pull_x)
    addu $v0, $v0, $a1
    addu $v1, $v1, $a2
    addu $a0, $a0, $a3
    sh $v0, 0x4($s1)
    sh $v1, 0x6($s1)
    sh $a0, 0x8($s1)
    sw $zero, 0x0($s0)
    lui $at, %hi(ground_pull_y)
    sw $t0, %lo(ground_pull_y)($at)
    lui $at, %hi(ground_pull_z)
    sw $zero, %lo(ground_pull_z)($at)
    lhu $a1, 0x4($s1)
    lhu $a2, 0x6($s1)
    lhu $a3, 0x8($s1)
    jal TurnXYZ
     addiu $a0, $sp, 0x10
    lui $v0, 0x4                         # 0x0004CCCC
    ori $v0, $v0, 0xCCCC
    sw $zero, 0x24($sp)
    sw $v0, 0x28($sp)
    sw $zero, 0x2C($sp)
    lw $a2, 0x0($s1)
    addiu $a0, $s0, -0x14
    addiu $a1, $sp, 0x10
    jal XformJoin
     addiu $a2, $a2, 0xF0
9:
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80007558 CrabTiltEnd
# WHAT IT DOES: Nothing; called when the crab's task has ended.
# HOW: Returns.
# Entry: the task's work. Exit: nothing.
.section .text.CrabTiltEnd, "ax", @progbits
.globl CrabTiltEnd
CrabTiltEnd:
    jr $ra
     nop
