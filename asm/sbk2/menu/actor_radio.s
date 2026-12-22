# The radio among the actors, which rocks to its music.

.set noreorder
.set noat
.set nomacro

# @routine 80006AB0 RadioRockStart
# WHAT IT DOES: Starts the radio's own task.
# HOW: It stands straight at the first step.
# Entry: the task. Exit: nothing.
.section .text.RadioRockStart, "ax", @progbits
.globl RadioRockStart
RadioRockStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a0, $s0, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    sw $ra, 0x14($sp)
    jal memcpy
     li $a2, 0x20
    lui $a0, %hi(RadioRockEnd)
    addiu $a0, $a0, %lo(RadioRockEnd)
    sh $zero, 0x24($s0)
    jal TaskSetEnd
     sh $zero, 0x28($s0)
    lui $a0, %hi(RadioRockUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(RadioRockUpdate)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80006B04 RadioRockUpdate
# WHAT IT DOES: Rocks the radio from side to side while its signal is 1, until its actor ends.
# HOW: Every four frames it takes the next step of a table: how far up, and how it leans.
# Entry: the task. Exit: nothing.
.section .text.RadioRockUpdate, "ax", @progbits
.globl RadioRockUpdate
RadioRockUpdate:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v1, 0x0($s1)
    lb $v0, 0x3C($v1)
    li $a0, 0x1
    bne $v0, $a0, 1f
     nop
    jal TaskEnd
     nop
    j 8f
     nop
1:
    lb $v0, 0x3D($v1)
    beql $v0, $zero, 2f
     addiu $a0, $s1, 0x4
    beq $v0, $a0, 3f
     addiu $a0, $s1, 0x4
2:
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    j 7f
     nop
3:
    lh $v0, 0x24($s1)
    bne $v0, $zero, 6f
     nop
    addiu $s0, $s1, 0x4
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lh $v0, 0x28($s1)
    sll $v0, $v0, 3
    lui $a1, %hi(radio_rock_steps+0x4)
    addu $a1, $a1, $v0
    lhu $a1, %lo(radio_rock_steps+0x4)($a1)
    jal TurnZ
     addu $a0, $s0, $zero
    lh $v0, 0x28($s1)
    lui $v1, %hi(radio_rock_step_count)
    lw $v1, %lo(radio_rock_step_count)($v1)
    addiu $v0, $v0, 0x1
    div $zero, $v0, $v1
    bne $v1, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $v1, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 5f
     nop
    break 6
5:
    mfhi $a0
    lh $v0, 0x28($s1)
    sll $v0, $v0, 3
    lui $v1, %hi(radio_rock_steps)
    addu $v1, $v1, $v0
    lw $v1, %lo(radio_rock_steps)($v1)
    li $v0, 0x4
    sh $v0, 0x24($s1)
    sw $v1, 0x1C($s1)
    sh $a0, 0x28($s1)
6:
    lhu $v0, 0x24($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x24($s1)
7:
    lw $a0, 0x0($s1)
    addiu $a1, $s1, 0x4
    li $a2, 0x20
    jal memcpy
     addiu $a0, $a0, 0xF0
8:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80006C3C RadioRockEnd
# WHAT IT DOES: Ends the radio's own task.
# HOW: Has nothing to give back.
# Entry: the task. Exit: nothing.
.section .text.RadioRockEnd, "ax", @progbits
.globl RadioRockEnd
RadioRockEnd:
    jr $ra
     nop
