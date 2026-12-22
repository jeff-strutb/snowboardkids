# The rabbit of the town: how it hops, for each of its actions.

.set noreorder
.set noat
.set nomacro

# @routine 80007B00 RabbitHopStart
# WHAT IT DOES: Starts the rabbit's hopping.
# HOW: Upright, on the ground, at rest.
# Entry: the task's work. Exit: nothing.
.section .text.RabbitHopStart, "ax", @progbits
.globl RabbitHopStart
RabbitHopStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a0, $s0, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    sw $ra, 0x14($sp)
    jal memcpy
     li $a2, 0x20
    lui $a0, %hi(RabbitHopEnd)
    addiu $a0, $a0, %lo(RabbitHopEnd)
    sw $zero, 0x24($s0)
    sh $zero, 0x28($s0)
    jal TaskSetEnd
     sh $zero, 0x2A($s0)
    lui $a0, %hi(RabbitHopUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(RabbitHopUpdate)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80007B58 RabbitHopUpdate
# WHAT IT DOES: Hops as the rabbit's action says.
# HOW: Hopping without end, a quicker one, tilting back and floating, a small hop now and then, or three high hops,
#   after which the action is taken back. The floating height is not added up: the turn is cleared in each frame.
# Entry: the task's work. Exit: nothing.
# @table 8009DD50 RabbitHopUpdate_table
.section .text.RabbitHopUpdate, "ax", @progbits
.globl RabbitHopUpdate
RabbitHopUpdate:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s1, 0x1C($sp)
    lw $a0, 0x0($s0)
    lb $v1, 0x3C($a0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    jal TaskEnd
     nop
    j 14f
     nop
1:
    lb $v1, 0x3D($a0)
    sltiu $v0, $v1, 0x7
    beq $v0, $zero, 2f
     sll $v0, $v1, 2
    lui $at, %hi(RabbitHopUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(RabbitHopUpdate_table)($at)
    jr $v0
     nop
2:
    addiu $a0, $s0, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    sw $zero, 0x24($s0)
    jal memcpy
     sh $zero, 0x28($s0)
    j 13f
     nop
3:
    lw $s1, 0x1C($s0)
    addiu $a0, $s0, 0x4
    lw $v1, 0x24($s0)
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    lui $v0, 0xFFFF                      # 0xFFFF0000
    sh $zero, 0x28($s0)
    addu $v1, $v1, $v0
    jal memcpy
     sw $v1, 0x24($s0)
    lw $v0, 0x24($s0)
    sw $s1, 0x1C($s0)
    addu $v0, $s1, $v0
    bgtz $v0, 13f
     sw $v0, 0x1C($s0)
    lui $v0, 0x8                         # 0x0008C000
    ori $v0, $v0, 0xC000
    j 12f
     sw $zero, 0x1C($s0)
4:
    lw $s1, 0x1C($s0)
    addiu $a0, $s0, 0x4
    lw $v1, 0x24($s0)
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    lui $v0, 0xFFFE                      # 0xFFFE0000
    sh $zero, 0x28($s0)
    addu $v1, $v1, $v0
    jal memcpy
     sw $v1, 0x24($s0)
    lw $v0, 0x24($s0)
    sw $s1, 0x1C($s0)
    addu $v0, $s1, $v0
    bgtz $v0, 13f
     sw $v0, 0x1C($s0)
    lui $v0, 0x8                         # 0x0008C000
    ori $v0, $v0, 0xC000
    j 12f
     sw $zero, 0x1C($s0)
5:
    addiu $s1, $s0, 0x4
    addu $a0, $s1, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lhu $v0, 0x28($s0)
    addiu $v0, $v0, -0x111
    sh $v0, 0x28($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x800
    beq $v0, $zero, 6f
     li $v0, -0x800
    sh $v0, 0x28($s0)
6:
    lhu $a1, 0x28($s0)
    jal TurnX
     addu $a0, $s1, $zero
    lw $v0, 0x1C($s0)
    lui $v1, 0x9                         # 0x00099999
    ori $v1, $v1, 0x9999
    addu $v0, $v0, $v1
    j 13f
     sw $v0, 0x1C($s0)
7:
    lh $v0, 0x2A($s0)
    bne $v0, $zero, 8f
     addu $v1, $v0, $zero
    lw $s1, 0x1C($s0)
    addiu $a0, $s0, 0x4
    lw $v1, 0x24($s0)
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    lui $v0, 0xFFFF                      # 0xFFFF0000
    sh $zero, 0x28($s0)
    addu $v1, $v1, $v0
    jal memcpy
     sw $v1, 0x24($s0)
    lw $v0, 0x24($s0)
    sw $s1, 0x1C($s0)
    addu $v0, $s1, $v0
    bgtz $v0, 13f
     sw $v0, 0x1C($s0)
    lui $v0, 0x2                         # 0x0002EAAA
    ori $v0, $v0, 0xEAAA
    sw $zero, 0x1C($s0)
    jal RandomNext
     sw $v0, 0x24($s0)
    lui $v1, 0x51EB                      # 0x51EB851F
    ori $v1, $v1, 0x851F
    andi $v0, $v0, 0xFF
    multu $v0, $v1
    mfhi $a3
    srl $a0, $a3, 3
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v1, $v1, 3
    addu $v1, $v1, $a0
    subu $v0, $v0, $v1
    andi $v0, $v0, 0xFF
    addiu $v0, $v0, 0xA
    j 13f
     sh $v0, 0x2A($s0)
8:
    addiu $v0, $v1, -0x1
    j 13f
     sh $v0, 0x2A($s0)
9:
    lw $v0, 0x0($s0)
    li $v1, 0x3
    sh $v1, 0x2C($s0)
    li $v1, 0x6
    j 13f
     sb $v1, 0x3D($v0)
10:
    lw $s1, 0x1C($s0)
    addiu $a0, $s0, 0x4
    lw $v1, 0x24($s0)
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    lui $v0, 0xFFFD                      # 0xFFFD0000
    sh $zero, 0x28($s0)
    addu $v1, $v1, $v0
    jal memcpy
     sw $v1, 0x24($s0)
    lw $v0, 0x24($s0)
    sw $s1, 0x1C($s0)
    addu $v0, $s1, $v0
    bgtz $v0, 13f
     sw $v0, 0x1C($s0)
    lhu $v0, 0x2C($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x2C($s0)
    lh $v0, 0x2C($s0)
    bne $v0, $zero, 11f
     sw $zero, 0x1C($s0)
    lw $v0, 0x0($s0)
    j 13f
     sb $zero, 0x3D($v0)
11:
    lui $v0, 0x14                        # 0x00146AAA
    ori $v0, $v0, 0x6AAA
12:
    sw $v0, 0x24($s0)
13:
    lw $a0, 0x0($s0)
    addiu $a1, $s0, 0x4
    li $a2, 0x20
    jal memcpy
     addiu $a0, $a0, 0xF0
14:
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28
.section .rodata.RabbitHopUpdate_table, "a", @progbits
RabbitHopUpdate_table:
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 7b
    .word 9b
    .word 10b

# @routine 80007E30 RabbitHopEnd
# WHAT IT DOES: Nothing; called when the rabbit's task has ended.
# HOW: Returns.
# Entry: the task's work. Exit: nothing.
.section .text.RabbitHopEnd, "ax", @progbits
.globl RabbitHopEnd
RabbitHopEnd:
    jr $ra
     nop
