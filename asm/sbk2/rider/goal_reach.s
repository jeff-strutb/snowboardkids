# Reaching the goal.

.set noreorder
.set noat
.set nomacro

# @routine 8005A9A8 GoalReachLap
# WHAT IT DOES: Looks whether a rider comes to the goal between two laps.
# HOW: He must be over a cell of the goal and nearer to it than 48. The first one also takes the place that is left. Nothing is done on the last lap, nor before the last one was dealt with.
# Entry: the rider. Exit: 1 when he is there, else 0.
.section .text.GoalReachLap, "ax", @progbits
.globl GoalReachLap
GoalReachLap:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    addu $s0, $v0, $zero
    lbu $v0, 0x63($s0)
    bne $v0, $zero, 1f
     addu $v0, $zero, $zero
    lbu $v1, 0xBC5($s1)
    lbu $v0, 0x74($s0)
    beq $v1, $v0, 1f
     addu $v0, $zero, $zero
    lhu $a1, 0xB94($s1)
    jal GroundCellNumber
     addiu $a0, $s0, 0x30
    sll $v0, $v0, 16
    bne $v0, $zero, 1f
     addu $v0, $zero, $zero
    lbu $a0, 0x5C($s0)
    jal CourseFactsFind
     nop
    lw $v1, 0x434($s1)
    lw $a0, 0x0($v0)
    subu $v1, $v1, $a0
    mult $v1, $v1
    lw $v0, 0x4($v0)
    lw $v1, 0x43C($s1)
    mfhi $a0
    mflo $a1
    subu $v1, $v1, $v0
    nop
    mult $v1, $v1
    mfhi $a2
    mflo $a3
    sw $a2, 0x10($sp)
    sw $a3, 0x14($sp)
    addu $a1, $a1, $a3
    sltu $v0, $a1, $a3
    addu $a0, $a0, $a2
    jal SquareRootLong
     addu $a0, $a0, $v0
    lui $v1, 0x2F                        # 0x002FFFFF
    ori $v1, $v1, 0xFFFF
    slt $v1, $v1, $v0
    bne $v1, $zero, 1f
     addu $v0, $zero, $zero
    lhu $v1, 0x58($s0)
    li $v0, 0x3
    sb $v0, 0x63($s0)
    sh $v1, 0xB9C($s1)
    lhu $v1, 0x58($s0)
    li $v0, 0x1
    addiu $v1, $v1, -0x1
    sh $v1, 0x58($s0)
1:
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8005AA9C GoalIsNear
# WHAT IT DOES: Looks whether a rider is at the goal.
# HOW: He must be over a cell of the goal and nearer to it than 32.
# Entry: the rider. Exit: 1 when he is there, else 0.
.section .text.GoalIsNear, "ax", @progbits
.globl GoalIsNear
GoalIsNear:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lhu $a1, 0xB94($s0)
    addu $s1, $v0, $zero
    jal GroundCellNumber
     addiu $a0, $s1, 0x30
    sll $v0, $v0, 16
    bne $v0, $zero, 1f
     addu $v0, $zero, $zero
    lbu $a0, 0x5C($s1)
    jal CourseFactsFind
     nop
    lw $v1, 0x434($s0)
    lw $a0, 0x0($v0)
    subu $v1, $v1, $a0
    mult $v1, $v1
    lw $v0, 0x4($v0)
    lw $v1, 0x43C($s0)
    mfhi $a0
    mflo $a1
    subu $v1, $v1, $v0
    nop
    mult $v1, $v1
    mfhi $a2
    mflo $a3
    sw $a2, 0x10($sp)
    sw $a3, 0x14($sp)
    addu $a1, $a1, $a3
    sltu $v0, $a1, $a3
    addu $a0, $a0, $a2
    jal SquareRootLong
     addu $a0, $a0, $v0
    lui $v1, 0x1F                        # 0x001FFFFF
    ori $v1, $v1, 0xFFFF
    slt $v1, $v1, $v0
    bne $v1, $zero, 1f
     addu $v0, $zero, $zero
    li $v0, 0x1
1:
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28
