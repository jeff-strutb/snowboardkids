# The six houses of the town with a door to walk in at.

.set noreorder
.set noat
.set nomacro

# @routine 80018CB0 TownDoorStart
# WHAT IT DOES: Sets up one of the six houses.
# HOW: Notes its number, name and the place of the name.
# Entry: the task's work, with the number. Exit: nothing.
.section .text.TownDoorStart, "ax", @progbits
.globl TownDoorStart
TownDoorStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v1, 0x0($a0)
    li $v0, -0x68
    sb $zero, 0x1($a0)
    sh $zero, 0x4($a0)
    sh $v0, 0x6($a0)
    sh $zero, 0x8($a0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $v1, %hi(town_door_names)
    addiu $v1, $v1, %lo(town_door_names)
    addu $v0, $v0, $v1
    sw $v0, 0xC($a0)
    lui $a0, %hi(TownDoorCheck)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownDoorCheck)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80018D04 TownDoorCheck
# WHAT IT DOES: Tells whether the walker is at one of the six houses.
# HOW: He must be near the houses and between two turns round the town, and face it.
# Entry: the task's work. Exit: the mark and the door's number in the town's memory.
.section .text.TownDoorCheck, "ax", @progbits
.globl TownDoorCheck
TownDoorCheck:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a1, $v0, $zero
    lw $v1, 0x3F8($a1)
    lui $v0, 0x6E                        # 0x006E0000
    slt $v0, $v0, $v1
    beq $v0, $zero, 2f
     nop
    lh $v0, 0x3F4($a1)
    addu $v1, $v0, $zero
    slti $v0, $v0, 0x1001
    beql $v0, $zero, 1f
     addiu $v1, $v1, -0x2000
1:
    lbu $v0, 0x0($s0)
    lui $a0, %hi(town_door_ranges)
    addiu $a0, $a0, %lo(town_door_ranges)
    sll $a2, $v0, 2
    lui $v0, %hi(town_door_ranges)
    addu $v0, $v0, $a2
    lh $v0, %lo(town_door_ranges)($v0)
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    slt $v0, $v1, $v0
    beq $v0, $zero, 2f
     addu $v0, $a0, $a2
    lh $v0, 0x2($v0)
    slt $v0, $v0, $v1
    beq $v0, $zero, 2f
     nop
    lhu $v0, 0x3FC($a1)
    addiu $v0, $v0, -0xC01
    sltiu $v0, $v0, 0x7FF
    beq $v0, $zero, 2f
     li $v0, 0x1
    sb $v0, 0x424($a1)
    lbu $v0, 0x0($s0)
    sb $v0, 0x425($a1)
2:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28
