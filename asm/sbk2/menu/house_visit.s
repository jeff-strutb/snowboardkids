# A visit to one of the town's houses: the scene between the town and the
# house's own.

.set noreorder
.set noat
.set nomacro

# @routine 80018DC0 HouseVisitStart
# WHAT IT DOES: Goes into a house.
# HOW: Starts the houses' music, but not for house 4, which has its own, and makes the house's scene from a table.
# Entry: nothing. Exit: nothing.
.section .text.HouseVisitStart, "ax", @progbits
.globl HouseVisitStart
HouseVisitStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneGetMemory
     li $a0, 0x4
    sb $zero, 0x2($v0)
    lui $v1, %hi(town_house)
    lbu $v1, %lo(town_house)($v1)
    sh $zero, 0x0($v0)
    li $v0, 0x4
    beq $v1, $v0, 1f
     nop
    jal SongPlay
     li $a0, 0x2
1:
    lui $v0, %hi(town_house)
    lbu $v0, %lo(town_house)($v0)
    sll $v0, $v0, 2
    lui $a0, %hi(house_scenes)
    addu $a0, $a0, $v0
    lw $a0, %lo(house_scenes)($a0)
    jal SceneStartChild
     li $a1, 0x5A
    lui $a0, %hi(HouseVisitWait)
    jal SceneSetStep
     addiu $a0, $a0, %lo(HouseVisitWait)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80018E2C HouseVisitWait
# WHAT IT DOES: Ends the visit when the house's scene is over.
# HOW: Waits for the child's result, keeps it and lets the music fade.
# Entry: nothing. Exit: nothing.
.section .text.HouseVisitWait, "ax", @progbits
.globl HouseVisitWait
HouseVisitWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    jal SceneTakeResult
     nop
    addu $s0, $v0, $zero
    sll $v0, $s0, 16
    beq $v0, $zero, 1f
     nop
    jal SongFadeOut
     li $a0, 0xA
    lui $at, %hi(house_result)
    sh $s0, %lo(house_result)($at)
    lui $a0, %hi(HouseVisitTell)
    jal SceneEnd
     addiu $a0, $a0, %lo(HouseVisitTell)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80018E80 HouseVisitTell
# WHAT IT DOES: Tells the parent scene what the house told.
# HOW: Passes it on.
# Entry: nothing. Exit: nothing.
.section .text.HouseVisitTell, "ax", @progbits
.globl HouseVisitTell
HouseVisitTell:
    lui $a0, %hi(house_result)
    lh $a0, %lo(house_result)($a0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
