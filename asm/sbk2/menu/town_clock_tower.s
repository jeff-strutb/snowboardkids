# The clock tower of the town.

.set noreorder
.set noat
.set nomacro

# @routine 80019970 ClockTowerStart
# WHAT IT DOES: Sets up the clock tower.
# HOW: Notes its number, name and the place of the name.
# Entry: the task's work. Exit: nothing.
.section .text.ClockTowerStart, "ax", @progbits
.globl ClockTowerStart
ClockTowerStart:
    addiu $sp, $sp, -0x18
    li $v0, 0x8
    sw $ra, 0x10($sp)
    sb $v0, 0x0($a0)
    li $v0, -0x68
    sh $v0, 0x6($a0)
    lui $v0, %hi(clock_tower_name)
    addiu $v0, $v0, %lo(clock_tower_name)
    sb $zero, 0x1($a0)
    sh $zero, 0x4($a0)
    sh $zero, 0x8($a0)
    sw $v0, 0xC($a0)
    lui $a0, %hi(ClockTowerCheck)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ClockTowerCheck)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800199B8 ClockTowerCheck
# WHAT IT DOES: Tells whether the walker is at the clock tower.
# HOW: He must be in the middle of the ring and between two turns round the town, and face it.
# Entry: the task's work. Exit: the mark and the door's number in the town's memory.
.section .text.ClockTowerCheck, "ax", @progbits
.globl ClockTowerCheck
ClockTowerCheck:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $v1, 0xFFB3                      # 0xFFB3FFFF
    ori $v1, $v1, 0xFFFF
    addu $a2, $v0, $zero
    lw $v0, 0x3F8($a2)
    lui $a0, 0xB                         # 0x000BFFFE
    ori $a0, $a0, 0xFFFE
    addu $v0, $v0, $v1
    sltu $a0, $a0, $v0
    bne $a0, $zero, 2f
     nop
    lh $v0, 0x3F4($a2)
    addu $v1, $v0, $zero
    slti $v0, $v0, 0x1001
    beql $v0, $zero, 1f
     addiu $v1, $v1, -0x2000
1:
    lbu $v0, 0x0($s0)
    lui $a0, %hi(town_door_ranges)
    addiu $a0, $a0, %lo(town_door_ranges)
    sll $a1, $v0, 2
    lui $v0, %hi(town_door_ranges)
    addu $v0, $v0, $a1
    lh $v0, %lo(town_door_ranges)($v0)
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    slt $v0, $v1, $v0
    beq $v0, $zero, 2f
     addu $v0, $a0, $a1
    lh $v0, 0x2($v0)
    slt $v0, $v0, $v1
    beq $v0, $zero, 2f
     nop
    lhu $v0, 0x3FC($a2)
    addiu $v0, $v0, -0xC01
    sltiu $v0, $v0, 0x7FF
    beq $v0, $zero, 2f
     li $v0, 0x1
    sb $v0, 0x424($a2)
    lbu $v0, 0x0($s0)
    sb $v0, 0x425($a2)
2:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28
