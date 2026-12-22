# The bus among the actors: its four wheels, which roll by themselves.

.set noreorder
.set noat
.set nomacro

# @routine 80005DB0 BusWheelsStart
# WHAT IT DOES: Starts the bus's own task.
# HOW: Loads the actor's files for each wheel.
# Entry: the task. Exit: nothing.
.section .text.BusWheelsStart, "ax", @progbits
.globl BusWheelsStart
BusWheelsStart:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $zero, $zero
    sw $s3, 0x1C($sp)
    lui $s3, %hi(bus_wheel_lists)
    addiu $s3, $s3, %lo(bus_wheel_lists)
    sw $s0, 0x10($sp)
    addu $s0, $s2, $zero
    sw $ra, 0x20($sp)
1:
    addiu $a0, $s0, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lw $a0, 0x0($s2)
    jal ActorLoadLists
     addiu $s1, $s1, 0x1
    sw $v0, 0x28($s0)
    jal ActorLoadTextures
     lw $a0, 0x0($s2)
    sw $v0, 0x2C($s0)
    sw $zero, 0x30($s0)
    sw $s3, 0x24($s0)
    slti $v0, $s1, 0x4
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x3C
    lui $a0, %hi(BusWheelsEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(BusWheelsEnd)
    lui $a0, %hi(BusWheelsUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BusWheelsUpdate)
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80005E54 BusWheelsUpdate
# WHAT IT DOES: Rolls the bus's wheels and draws them, until its actor ends.
# HOW: While the signal is 1 they gather speed up to a limit, otherwise they stand. The two on the other side face about and roll the other way.
# Entry: the task. Exit: nothing.
.section .text.BusWheelsUpdate, "ax", @progbits
.globl BusWheelsUpdate
BusWheelsUpdate:
    addiu $sp, $sp, -0x50
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    addiu $a0, $sp, 0x10
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    sw $ra, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    jal memcpy
     sw $s0, 0x30($sp)
    lw $v1, 0x0($s1)
    lb $v0, 0x3C($v1)
    li $a0, 0x1
    bne $v0, $a0, 1f
     nop
    jal TaskEnd
     nop
    j 10f
     nop
1:
    lb $v0, 0x3D($v1)
    beql $v0, $zero, 2f
     sh $zero, 0xF6($s1)
    beq $v0, $a0, 3f
     nop
    sh $zero, 0xF6($s1)
2:
    j 5f
     sh $zero, 0xF4($s1)
3:
    lhu $v0, 0xF6($s1)
    addiu $v0, $v0, 0x5B
    sh $v0, 0xF6($s1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x2AB
    bne $v0, $zero, 4f
     li $v0, 0x2AA
    sh $v0, 0xF6($s1)
4:
    lhu $v0, 0xF4($s1)
    lhu $v1, 0xF6($s1)
    addu $v0, $v0, $v1
    sh $v0, 0xF4($s1)
5:
    addu $s2, $zero, $zero
    li $s5, 0x2
    li $s4, 0x4
    lui $s3, %hi(bus_wheel_places)
    addiu $s3, $s3, %lo(bus_wheel_places)
6:
    beq $s2, $zero, 7f
     nop
    bne $s2, $s5, 8f
     addiu $a0, $sp, 0x10
7:
    lhu $a1, 0xF4($s1)
    addiu $a0, $sp, 0x10
    j 9f
     addu $a2, $zero, $zero
8:
    lhu $a1, 0xF4($s1)
    li $a2, 0x1000
    subu $a1, $zero, $a1
    andi $a1, $a1, 0xFFFF
9:
    jal TurnXY
     addu $s0, $s1, $s4
    addiu $a0, $sp, 0x24
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0xC
    addiu $a0, $sp, 0x10
    addu $a2, $s0, $zero
    lw $a1, 0x0($s1)
    addiu $s4, $s4, 0x3C
    addiu $s3, $s3, 0xC
    jal XformJoin
     addiu $a1, $a1, 0x18
    lw $a0, 0x0($s1)
    addiu $s2, $s2, 0x1
    jal ActorDrawModel
     addu $a1, $s0, $zero
    slti $v0, $s2, 0x4
    bne $v0, $zero, 6b
     nop
10:
    lw $ra, 0x48($sp)
    lw $s5, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80005FBC BusWheelsEnd
# WHAT IT DOES: Gives the memory of the bus's wheels back.
# HOW: Frees both files of each.
# Entry: the task. Exit: nothing.
.section .text.BusWheelsEnd, "ax", @progbits
.globl BusWheelsEnd
BusWheelsEnd:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $zero, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
1:
    lw $a0, 0x28($s0)
    jal BlockFree
     addiu $s1, $s1, 0x1
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    sw $v0, 0x2C($s0)
    slti $v0, $s1, 0x4
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x3C
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
