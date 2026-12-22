# A task that leans an actor to a side as its signal says. No kind of actor is
# known to use it.

.set noreorder
.set noat
.set nomacro

# @routine 80006010 ActorLeanStart
# WHAT IT DOES: Starts a task that leans an actor. Nothing is known to reach it.
# HOW: Starts upright.
# Entry: the task. Exit: nothing.
.section .text.ActorLeanStart, "ax", @progbits
.globl ActorLeanStart
ActorLeanStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(ActorLeanEnd)
    addiu $a0, $a0, %lo(ActorLeanEnd)
    sw $ra, 0x14($sp)
    jal TaskSetEnd
     nop
    lui $a0, %hi(ActorLeanUpdate)
    addiu $a0, $a0, %lo(ActorLeanUpdate)
    sh $zero, 0xA($s0)
    sh $zero, 0x8($s0)
    sh $zero, 0x6($s0)
    jal TaskSetStep
     sh $zero, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000605C ActorLeanUpdate
# WHAT IT DOES: Leans an actor to where its signal says, until the actor ends.
# HOW: Signals 1 to 4 are the four sides, 0 is upright. Goes an eighth of the way in each frame and turns around a point 16 units up. The original's slip stays: when that eighth comes to 0 it is set upright again instead of being left at the goal.
# Entry: the task. Exit: nothing.
# @table 8009DD38 ActorLeanUpdate_table
.section .text.ActorLeanUpdate, "ax", @progbits
.globl ActorLeanUpdate
ActorLeanUpdate:
    addiu $sp, $sp, -0x48
    sw $s1, 0x3C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s0, 0x38($sp)
    lw $a0, 0x0($s1)
    lb $v1, 0x3C($a0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    jal TaskEnd
     nop
    j 13f
     nop
1:
    lb $v1, 0x3D($a0)
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 2f
     sll $v0, $v1, 2
    lui $at, %hi(ActorLeanUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(ActorLeanUpdate_table)($at)
    jr $v0
     nop
2:
    sh $zero, 0xA($s1)
    sh $zero, 0x8($s1)
    sh $zero, 0x6($s1)
    j 8f
     sh $zero, 0x4($s1)
3:
    li $v0, 0x2000
    j 8f
     sh $v0, 0x8($s1)
4:
    li $v0, -0x2000
    j 8f
     sh $v0, 0x8($s1)
5:
    j 7f
     li $v0, 0x2000
6:
    li $v0, -0x2000
7:
    sh $v0, 0xA($s1)
8:
    lh $v0, 0x8($s1)
    lh $v1, 0x4($s1)
    subu $a0, $v0, $v1
    bgez $a0, 9f
     addu $a2, $v1, $zero
    addiu $a0, $a0, 0x7
9:
    lh $v1, 0xA($s1)
    lh $v0, 0x6($s1)
    subu $a1, $v1, $v0
    bgez $a1, 10f
     sra $a0, $a0, 3
    addiu $a1, $a1, 0x7
10:
    lhu $v1, 0x6($s1)
    addu $v0, $a2, $a0
    sh $v0, 0x4($s1)
    sra $v0, $a1, 3
    addu $v1, $v1, $v0
    bne $a0, $zero, 11f
     sh $v1, 0x6($s1)
    sh $zero, 0x8($s1)
    sh $zero, 0x4($s1)
11:
    bne $v0, $zero, 12f
     nop
    sh $zero, 0xA($s1)
    sh $zero, 0x6($s1)
12:
    lui $s0, %hi(ground_pull_x)
    addiu $s0, $s0, %lo(ground_pull_x)
    lui $v0, 0xFFF0                      # 0xFFF00000
    sw $zero, 0x0($s0)
    lui $at, %hi(ground_pull_y)
    sw $v0, %lo(ground_pull_y)($at)
    lui $at, %hi(ground_pull_z)
    sw $zero, %lo(ground_pull_z)($at)
    lhu $a1, 0x6($s1)
    lhu $a2, 0x4($s1)
    jal TurnYX
     addiu $a0, $sp, 0x10
    lui $v0, 0x10                        # 0x00100000
    sw $zero, 0x24($sp)
    sw $v0, 0x28($sp)
    sw $zero, 0x2C($sp)
    lw $a2, 0x0($s1)
    addiu $a0, $s0, -0x14
    addiu $a1, $sp, 0x10
    jal XformJoin
     addiu $a2, $a2, 0xF0
13:
    lw $ra, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x48
.section .rodata.ActorLeanUpdate_table, "a", @progbits
ActorLeanUpdate_table:
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b

# @routine 800061C0 ActorLeanEnd
# WHAT IT DOES: Ends such a task.
# HOW: Has nothing to give back.
# Entry: the task. Exit: nothing.
.section .text.ActorLeanEnd, "ax", @progbits
.globl ActorLeanEnd
ActorLeanEnd:
    jr $ra
     nop
