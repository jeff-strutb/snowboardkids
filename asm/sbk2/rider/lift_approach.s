# The way to the lift at the end of a lap: the rider stops where the lift takes
# it and turns to face it.

.set noreorder
.set noat
.set nomacro

# @routine 820B65C8 LiftRun
# WHAT IT DOES: Runs a rider that takes the lift.
# HOW: Each part of it has its routine.
# Entry: the rider. Exit: true when the new step is to run in this frame too.
.section .text.LiftRun, "ax", @progbits
.globl LiftRun
LiftRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0xBBE($a0)
    sll $v0, $v0, 2
    lui $at, %hi(lift_parts)
    addu $at, $at, $v0
    lw $v0, %lo(lift_parts)($at)
    jalr $v0
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B65F8 LiftTakeRider
# WHAT IT DOES: Gives a rider over to the lift.
# HOW: Sets the state for it and starts its parts over.
# Entry: the rider. Exit: nothing.
.section .text.LiftTakeRider, "ax", @progbits
.globl LiftTakeRider
LiftTakeRider:
    li $v0, 0x3
    sb $v0, 0xBBD($a0)
    sb $zero, 0xBBE($a0)
    sb $zero, 0xBBF($a0)
    jr $ra
     sb $zero, 0xBC0($a0)

# @routine 820B6610 LiftApproachRun
# WHAT IT DOES: Takes a rider to the place where the lift takes it.
# HOW: Each step has its routine.
# Entry: the rider. Exit: true when the new step is to run in this frame too.
.section .text.LiftApproachRun, "ax", @progbits
.globl LiftApproachRun
LiftApproachRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0xBBF($a0)
    sll $v0, $v0, 2
    lui $at, %hi(lift_steps)
    addu $at, $at, $v0
    lw $v0, %lo(lift_steps)($at)
    jalr $v0
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B6640 LiftApproachBegin
# WHAT IT DOES: Begins the way to the lift.
# HOW: Ten frames; nothing touches the rider from now on. One that goes backwards turns round on its board meanwhile.
# Entry: the rider. Exit: 1, go on at once.
.section .text.LiftApproachBegin, "ax", @progbits
.globl LiftApproachBegin
LiftApproachBegin:
    lw $v0, 0xB84($a0)
    li $v1, 0xA
    sw $v1, 0xB8C($a0)
    ori $v0, $v0, 0x180
    sw $v0, 0xB84($a0)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 1f
     li $v1, 0x1
    lw $v0, 0xB84($a0)
    sb $v1, 0xBC0($a0)
    li $v1, -0x3
    and $v0, $v0, $v1
    sw $v0, 0xB84($a0)
1:
    lbu $v0, 0xBBF($a0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($a0)
    jr $ra
     li $v0, 0x1

# @routine 820B6688 LiftApproach
# WHAT IT DOES: Brings a rider to the lift.
# HOW: A quarter of what is left of the way in each frame, and the turn shared out so that it is done with the last.
# Entry: the rider. Exit: 0.
.section .text.LiftApproach, "ax", @progbits
.globl LiftApproach
LiftApproach:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s0, $v0, $zero
    jal CourseFactsFind
     lbu $a0, 0x5C($s0)
    addiu $a0, $s0, 0x30
    addiu $a1, $sp, 0x10
    jal GroundChainEnd
     addu $s0, $v0, $zero
    lhu $v1, 0x8($s0)
    lhu $a1, 0xA94($s1)
    addu $v1, $v1, $v0
    addiu $v1, $v1, 0x1000
    subu $v1, $v1, $a1
    andi $v1, $v1, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 1f
     addu $a0, $v1, $zero
    ori $a0, $v1, 0xE000
1:
    lw $v1, 0xB8C($s1)
    sll $v0, $a0, 16
    sra $v0, $v0, 16
    div $zero, $v0, $v1
    bne $v1, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $v1, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 3f
     nop
    break 6
3:
    mflo $v0
    lw $v1, 0x450($s1)
    addiu $v1, $v1, -0x6000
    sw $v1, 0x450($s1)
    lw $v1, 0x434($s1)
    sw $zero, 0x44C($s1)
    sw $zero, 0x454($s1)
    addu $v0, $a1, $v0
    sh $v0, 0xA94($s1)
    lw $v0, 0x0($s0)
    subu $v0, $v0, $v1
    sra $v0, $v0, 2
    addu $v1, $v1, $v0
    sw $v1, 0x434($s1)
    lw $v0, 0x4($s0)
    lw $v1, 0x43C($s1)
    addu $a0, $s1, $zero
    subu $v0, $v0, $v1
    sra $v0, $v0, 2
    addu $v1, $v1, $v0
    jal RiderMove
     sw $v1, 0x43C($s1)
    jal BodyStraighten
     addu $a0, $s1, $zero
    lw $v0, 0xB8C($s1)
    lbu $v1, 0xBC0($s1)
    addiu $v0, $v0, -0x1
    beq $v1, $zero, 4f
     sw $v0, 0xB8C($s1)
    addu $a0, $s1, $zero
    jal RiderMoveOnce
     li $a1, 0x6
    bnel $v0, $zero, 5f
     sb $zero, 0xBC0($s1)
    j 5f
     nop
4:
    addu $a0, $s1, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
5:
    lw $v0, 0xB8C($s1)
    bne $v0, $zero, 6f
     addu $v0, $zero, $zero
    lbu $v0, 0xBBF($s1)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s1)
    addu $v0, $zero, $zero
6:
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 820B67E4 LiftCrouch
# WHAT IT DOES: Lets a rider crouch in front of the lift.
# HOW: It still comes closer until the motion is over.
# Entry: the rider. Exit: 0.
.section .text.LiftCrouch, "ax", @progbits
.globl LiftCrouch
LiftCrouch:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $a0, 0x5C($v0)
    jal CourseFactsFind
     nop
    lw $v1, 0x450($s0)
    lw $a0, 0x434($s0)
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addiu $v1, $v1, -0x6000
    sw $v1, 0x450($s0)
    lw $v1, 0x0($v0)
    subu $v1, $v1, $a0
    sra $v1, $v1, 2
    addu $a0, $a0, $v1
    sw $a0, 0x434($s0)
    lw $v0, 0x4($v0)
    lw $v1, 0x43C($s0)
    addu $a0, $s0, $zero
    subu $v0, $v0, $v1
    sra $v0, $v0, 2
    addu $v1, $v1, $v0
    jal RiderMove
     sw $v1, 0x43C($s0)
    jal BodyStraighten
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x3
    beq $v0, $zero, 1f
     addu $v0, $zero, $zero
    lbu $v0, 0xBBF($s0)
    sb $zero, 0xBC0($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
    addu $v0, $zero, $zero
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
