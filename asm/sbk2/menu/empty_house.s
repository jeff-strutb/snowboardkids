# A house with nothing in it but its name: it stands in the table for the
# ones that were not made.

.set noreorder
.set noat
.set nomacro

# @routine 8001AE80 EmptyHouseStart
# WHAT IT DOES: Makes an empty house.
# HOW: One camera and the task that shows the name.
# Entry: nothing. Exit: nothing.
.section .text.EmptyHouseStart, "ax", @progbits
.globl EmptyHouseStart
EmptyHouseStart:
    addiu $sp, $sp, -0x28
    li $a0, 0x1E0
    sw $ra, 0x24($sp)
    jal SceneGetMemory
     sw $s0, 0x20($sp)
    li $a0, 0x14
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    addu $s0, $v0, $zero
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    li $a2, 0xA
    addu $a3, $zero, $zero
    jal MenuViewFullScreen
     sh $zero, 0x1D8($a0)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0x8
    lui $a0, %hi(HouseNameStart)
    addiu $a0, $a0, %lo(HouseNameStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(EmptyHouseWait)
    jal SceneSetStep
     addiu $a0, $a0, %lo(EmptyHouseWait)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8001AF18 EmptyHouseWait
# WHAT IT DOES: Leaves the empty house.
# HOW: After a second, or at once with A.
# Entry: nothing. Exit: nothing.
.section .text.EmptyHouseWait, "ax", @progbits
.globl EmptyHouseWait
EmptyHouseWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    addu $a0, $v0, $zero
    lhu $v0, 0x1D8($a0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x1D8($a0)
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 1f
     li $v0, 0x3C
    sh $v0, 0x1D8($a0)
1:
    lhu $v0, 0x1D8($a0)
    sltiu $v0, $v0, 0x3C
    bne $v0, $zero, 2f
     nop
    jal ViewRemove
     nop
    lui $a0, %hi(EmptyHouseTell)
    jal SceneEnd
     addiu $a0, $a0, %lo(EmptyHouseTell)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001AF80 EmptyHouseTell
# WHAT IT DOES: Tells the parent scene that the house was left.
# HOW: Result 1.
# Entry: nothing. Exit: nothing.
.section .text.EmptyHouseTell, "ax", @progbits
.globl EmptyHouseTell
EmptyHouseTell:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
