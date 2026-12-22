# The gate at the goal, which each rider sees in his own view: it changes for his last lap.

.set noreorder
.set noat
.set nomacro

# @routine 800457E0 GoalGateLoad
# WHAT IT DOES: Sets up the goal gate for one rider.
# HOW: The ground routines tell where the goal is and which way it faces.
# Entry: the task, its rider filled in. Exit: nothing.
.section .text.GoalGateLoad, "ax", @progbits
.globl GoalGateLoad
GoalGateLoad:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $s1, $v0, $zero
    addiu $a0, $s1, 0x30
    jal GroundChainEnd
     addiu $a1, $s0, 0x14
    addu $a0, $s0, $zero
    jal TurnY
     andi $a1, $v0, 0xFFFF
    lbu $a0, 0x5C($s1)
    jal CourseThirdRecord
     nop
    addiu $v0, $v0, 0x30
    sw $v0, 0x20($s0)
    jal CourseLoadPlainFile
     lbu $a0, 0x5C($s1)
    sw $v0, 0x24($s0)
    jal CourseLoadThirdFile
     lbu $a0, 0x5C($s1)
    lui $a0, %hi(GoalGateFree)
    addiu $a0, $a0, %lo(GoalGateFree)
    sw $v0, 0x28($s0)
    li $v0, 0x1
    sw $zero, 0x2C($s0)
    jal TaskSetEnd
     sw $v0, 0x40($s0)
    lui $a0, %hi(GoalGateReady)
    jal TaskSetStep
     addiu $a0, $a0, %lo(GoalGateReady)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80045878 GoalGateReady
# WHAT IT DOES: Tells the race that this gate is loaded.
# HOW: Takes one off the count of gates it waits for.
# Entry: the task. Exit: the race's count.
.section .text.GoalGateReady, "ax", @progbits
.globl GoalGateReady
GoalGateReady:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lbu $v1, 0x60($v0)
    lui $a0, %hi(GoalGateDraw)
    addiu $a0, $a0, %lo(GoalGateDraw)
    addiu $v1, $v1, -0x1
    jal TaskRunStep
     sb $v1, 0x60($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800458AC GoalGateDraw
# WHAT IT DOES: Draws the goal gate in its rider's view.
# HOW: Once, when his lap number reaches the race's laps, it takes the other model.
# Entry: the task. Exit: nothing.
.section .text.GoalGateDraw, "ax", @progbits
.globl GoalGateDraw
GoalGateDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $a2, 0x40($s0)
    beq $a2, $zero, 1f
     addu $a1, $v0, $zero
    lw $v0, 0x3C($s0)
    lw $a0, 0x10($a1)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lbu $v1, 0xBC5($v0)
    lbu $v0, 0x74($a1)
    bne $v1, $v0, 1f
     addiu $v0, $a2, -0x1
    sw $v0, 0x40($s0)
    jal CourseThirdRecord
     lbu $a0, 0x5C($a1)
    addiu $v0, $v0, 0x40
    sw $v0, 0x20($s0)
1:
    lw $a0, 0x3C($s0)
    jal ModelShow
     addu $a1, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004592C GoalGateFree
# WHAT IT DOES: Gives back the goal gate's model.
# HOW: Frees its two files.
# Entry: the task. Exit: nothing.
.section .text.GoalGateFree, "ax", @progbits
.globl GoalGateFree
GoalGateFree:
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

# @routine 80045964 GoalGateMake
# WHAT IT DOES: Puts up the goal gate for one rider.
# HOW: Makes its task.
# Entry: the rider's number. Exit: nothing.
.section .text.GoalGateMake, "ax", @progbits
.globl GoalGateMake
GoalGateMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(GoalGateLoad)
    addiu $a0, $a0, %lo(GoalGateLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xD3
    bnel $v0, $zero, 1f
     sw $s0, 0x3C($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
