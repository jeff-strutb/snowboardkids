# A place of the town that has no screen of its own: only its name is shown.
# Nothing leads to this one.

.set noreorder
.set noat
.set nomacro

# @routine 8001C810 NamedPlaceUnusedInit
# WHAT IT DOES: Shows the name of the place the player has gone into. Nothing is known to reach it.
# HOW: One view and one task that writes the name.
# Entry: nothing. Exit: nothing.
.section .text.NamedPlaceUnusedInit, "ax", @progbits
.globl NamedPlaceUnusedInit
NamedPlaceUnusedInit:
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
    lui $a0, %hi(HouseNameStart)
    addiu $a0, $a0, %lo(HouseNameStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(NamedPlaceUnusedWait)
    jal SceneSetStep
     addiu $a0, $a0, %lo(NamedPlaceUnusedWait)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8001C898 NamedPlaceUnusedWait
# WHAT IT DOES: Shows the name for a second, or until A is pressed.
# HOW: A press sets the time to its end.
# Entry: nothing. Exit: nothing.
.section .text.NamedPlaceUnusedWait, "ax", @progbits
.globl NamedPlaceUnusedWait
NamedPlaceUnusedWait:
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
    lui $a0, %hi(NamedPlaceUnusedReturn)
    jal SceneEnd
     addiu $a0, $a0, %lo(NamedPlaceUnusedReturn)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001C900 NamedPlaceUnusedReturn
# WHAT IT DOES: Tells the scene that opened it that the name has been shown.
# HOW: Its result is 1.
# Entry: nothing. Exit: nothing.
.section .text.NamedPlaceUnusedReturn, "ax", @progbits
.globl NamedPlaceUnusedReturn
NamedPlaceUnusedReturn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
