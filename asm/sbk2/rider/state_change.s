# What every state of a rider is made of: going to another state, and the
# steps that move the rider at the end of a frame.

.set noreorder
.set noat
.set nomacro

# @routine 820B00C0 RiderSetState
# WHAT IT DOES: Puts a rider into another state.
# HOW: Sets the state and starts its parts and steps over.
# Entry: the rider, the state. Exit: nothing.
.section .text.RiderSetState, "ax", @progbits
.globl RiderSetState
RiderSetState:
    sb $a1, 0xBBD($a0)
    sb $zero, 0xBBE($a0)
    sb $zero, 0xBBF($a0)
    jr $ra
     sb $zero, 0xBC0($a0)

# @routine 820B00D4 RiderSetPart
# WHAT IT DOES: Goes to another part of a rider's state.
# HOW: Sets the part and starts its steps over.
# Entry: the rider, the part. Exit: nothing.
.section .text.RiderSetPart, "ax", @progbits
.globl RiderSetPart
RiderSetPart:
    sb $a1, 0xBBE($a0)
    sb $zero, 0xBBF($a0)
    jr $ra
     sb $zero, 0xBC0($a0)

# @routine 820B00E4 RiderRideOn
# WHAT IT DOES: Lets a rider ride on.
# HOW: Sets the riding state and starts it over.
# Entry: the rider. Exit: nothing.
.section .text.RiderRideOn, "ax", @progbits
.globl RiderRideOn
RiderRideOn:
    li $v0, 0x1
    sb $v0, 0xBBD($a0)
    sb $zero, 0xBBE($a0)
    sb $zero, 0xBBF($a0)
    jr $ra
     sb $zero, 0xBC0($a0)

# @routine 820B00FC RiderMoveBoosted
# WHAT IT DOES: Moves a rider by its speed, with the push of a boost.
# HOW: The kind of boost picks the push, which is turned the rider's way and added to the speed. Two kinds push
#   harder in their first frame. Then the ground has its say, and the speed is added to the place.
# Entry: the rider. Exit: nothing.
# @table 820BB000 RiderMoveBoosted_table
.section .text.RiderMoveBoosted, "ax", @progbits
.globl RiderMoveBoosted
RiderMoveBoosted:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0xBD0($s0)
    addu $a0, $v0, $zero
    addiu $v1, $v1, -0x1
    sltiu $v0, $v1, 0x8
    beq $v0, $zero, 9f
     sll $v0, $v1, 2
    lui $at, %hi(RiderMoveBoosted_table)
    addu $at, $at, $v0
    lw $v0, %lo(RiderMoveBoosted_table)($at)
    jr $v0
     nop
1:
    lbu $v1, 0xBC9($s0)
    li $v0, 0x3
    bne $v1, $v0, 2f
     addiu $a1, $s0, 0x9F0
    lw $a0, 0x48($a0)
    addiu $a2, $sp, 0x10
    j 5f
     addiu $a0, $a0, 0x1D4
2:
    lw $a0, 0x48($a0)
    addiu $a2, $sp, 0x10
    j 5f
     addiu $a0, $a0, 0xB4
3:
    lbu $v1, 0xBC9($s0)
    li $v0, 0x3
    bne $v1, $v0, 4f
     addiu $a1, $s0, 0x9F0
    lw $a0, 0x48($a0)
    addiu $a2, $sp, 0x10
    j 5f
     addiu $a0, $a0, 0x1E0
4:
    lw $a0, 0x48($a0)
    addiu $a2, $sp, 0x10
    addiu $a0, $a0, 0xC0
5:
    jal PointTurn
     nop
    lw $v0, 0x44C($s0)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x44C($s0)
    lw $v0, 0x450($s0)
    lw $v1, 0x14($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x450($s0)
    lw $v0, 0x454($s0)
    lw $v1, 0x18($sp)
    addu $v0, $v0, $v1
    j 9f
     sw $v0, 0x454($s0)
6:
    lw $a0, 0x48($a0)
    addiu $a1, $s0, 0x9F0
    addiu $a2, $sp, 0x10
    jal PointTurn
     addiu $a0, $a0, 0xCC
    lw $v0, 0x44C($s0)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x44C($s0)
    lw $v0, 0x450($s0)
    lw $v1, 0x14($sp)
    addu $v0, $v0, $v1
    lw $v1, 0x454($s0)
    sw $v0, 0x450($s0)
    lw $a0, 0x18($sp)
    j 8f
     li $v0, 0x7
7:
    lw $a0, 0x48($a0)
    addiu $a1, $s0, 0x9F0
    addiu $a2, $sp, 0x10
    jal PointTurn
     addiu $a0, $a0, 0xD8
    lw $v0, 0x44C($s0)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x44C($s0)
    lw $v0, 0x450($s0)
    lw $v1, 0x14($sp)
    addu $v0, $v0, $v1
    lw $v1, 0x454($s0)
    sw $v0, 0x450($s0)
    lw $a0, 0x18($sp)
    li $v0, 0x8
8:
    sb $v0, 0xBD0($s0)
    addu $v1, $v1, $a0
    sw $v1, 0x454($s0)
9:
    jal RiderSpeedLimit
     addu $a0, $s0, $zero
    lw $v0, 0x434($s0)
    lw $a1, 0x44C($s0)
    lw $v1, 0x438($s0)
    lw $a2, 0x450($s0)
    lw $a0, 0x43C($s0)
    lw $a3, 0x454($s0)
    addu $v0, $v0, $a1
    addu $v1, $v1, $a2
    addu $a0, $a0, $a3
    sw $v0, 0x434($s0)
    sw $v1, 0x438($s0)
    sw $a0, 0x43C($s0)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28
.section .rodata.RiderMoveBoosted_table, "a", @progbits
RiderMoveBoosted_table:
    .word 1b
    .word 3b
    .word 9b
    .word 9b
    .word 6b
    .word 7b
    .word 1b
    .word 3b

# @routine 820B02AC RiderMove
# WHAT IT DOES: Moves a rider by its speed.
# HOW: As RiderMoveBoosted, without the boost.
# Entry: the rider. Exit: nothing.
.section .text.RiderMove, "ax", @progbits
.globl RiderMove
RiderMove:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal RiderSpeedLimit
     addu $s0, $a0, $zero
    lw $v0, 0x434($s0)
    lw $a1, 0x44C($s0)
    lw $v1, 0x438($s0)
    lw $a2, 0x450($s0)
    lw $a0, 0x43C($s0)
    lw $a3, 0x454($s0)
    addu $v0, $v0, $a1
    addu $v1, $v1, $a2
    addu $a0, $a0, $a3
    sw $v0, 0x434($s0)
    sw $v1, 0x438($s0)
    sw $a0, 0x43C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B0300 RiderMoveFreely
# WHAT IT DOES: Moves a rider by its speed and nothing else.
# HOW: Adds the speed to the place; the ground is not asked.
# Entry: the rider. Exit: nothing.
.section .text.RiderMoveFreely, "ax", @progbits
.globl RiderMoveFreely
RiderMoveFreely:
    lw $v0, 0x434($a0)
    lw $a2, 0x44C($a0)
    lw $v1, 0x438($a0)
    lw $a3, 0x450($a0)
    lw $a1, 0x43C($a0)
    lw $t0, 0x454($a0)
    addu $v0, $v0, $a2
    addu $v1, $v1, $a3
    addu $a1, $a1, $t0
    sw $v0, 0x434($a0)
    sw $v1, 0x438($a0)
    jr $ra
     sw $a1, 0x43C($a0)
