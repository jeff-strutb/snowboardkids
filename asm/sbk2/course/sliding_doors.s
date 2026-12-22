# Two doors of one course, each of two wings that slide apart when a rider comes
# near and close behind him.

.set noreorder
.set noat
.set nomacro

# @routine 8A0BC6C4 SlidingDoorSetUp
# WHAT IT DOES: Sets up a door, closed.
# HOW: Its wings are two models of the course's file and stand slanted.
# Entry: the door. Exit: nothing.
.section .text.SlidingDoorSetUp, "ax", @progbits
.globl SlidingDoorSetUp
SlidingDoorSetUp:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal CourseLoadPlainFile
     li $a0, 0x8
    li $a0, 0x8
    jal CourseLoadThirdFile
     sw $v0, 0x24($s0)
    li $a0, 0x8
    sw $v0, 0x28($s0)
    jal CourseThirdRecord
     sw $zero, 0x2C($s0)
    lw $v1, 0x24($s0)
    lw $a1, 0x28($s0)
    li $a0, 0x8
    addiu $v0, $v0, 0xA0
    sw $v0, 0x20($s0)
    sw $zero, 0x68($s0)
    sw $v1, 0x60($s0)
    jal CourseThirdRecord
     sw $a1, 0x64($s0)
    addu $a0, $s0, $zero
    li $a1, 0x1BEC
    addiu $v0, $v0, 0xB0
    jal TurnY
     sw $v0, 0x5C($s0)
    addiu $a0, $s0, 0x3C
    jal TurnY
     li $a1, 0x1BEC
    lui $a0, %hi(SlidingDoorEnd)
    addiu $a0, $a0, %lo(SlidingDoorEnd)
    jal TaskSetEnd
     sw $zero, 0x78($s0)
    lui $a0, %hi(SlidingDoorRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SlidingDoorRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8A0BC768 SlidingDoorRun
# WHAT IT DOES: Opens and closes a door and draws it in the four views.
# HOW: It opens in six frames while any rider is on the cell before it and closes when none is. The wings go apart along the slanted line.
# Entry: the door. Exit: nothing.
.section .text.SlidingDoorRun, "ax", @progbits
.globl SlidingDoorRun
SlidingDoorRun:
    addiu $sp, $sp, -0x38
    sw $s1, 0x2C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x30($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    addu $a1, $v0, $zero
    lbu $v1, 0x5E($a1)
    addu $a0, $zero, $zero
    blez $v1, 3f
     addu $s0, $zero, $zero
    lbu $v0, 0x7C($s1)
    addu $a3, $v1, $zero
    lw $v1, 0x10($a1)
    sll $v0, $v0, 1
    lui $a2, %hi(sliding_door_cells)
    addu $a2, $a2, $v0
    lh $a2, %lo(sliding_door_cells)($a2)
1:
    lhu $v0, 0xB94($v1)
    beql $v0, $a2, 2f
     li $a0, 0x1
2:
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $a3
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0xBE8
3:
    beq $a0, $zero, 4f
     nop
    lbu $v0, 0x76($a1)
    bnel $v0, $zero, 7f
     addiu $a0, $sp, 0x10
    lw $v1, 0x78($s1)
    lui $v0, 0x60                        # 0x00600000
    beq $v1, $v0, 6f
     lui $v0, 0x10                        # 0x00100000
    j 5f
     addu $v0, $v1, $v0
4:
    lbu $v0, 0x76($a1)
    bne $v0, $zero, 7f
     addiu $a0, $sp, 0x10
    lw $v1, 0x78($s1)
    beq $v1, $zero, 7f
     lui $v0, 0xFFF0                      # 0xFFF00000
    addu $v0, $v1, $v0
5:
    sw $v0, 0x78($s1)
6:
    addiu $a0, $sp, 0x10
7:
    lw $v0, 0x78($s1)
    li $a1, 0x1BEC
    addiu $a2, $s1, 0x14
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    subu $v0, $zero, $v0
    jal PointTurnY
     sw $v0, 0x10($sp)
    addiu $a0, $sp, 0x10
    lw $v0, 0x78($s1)
    li $a1, 0x1BEC
    addiu $a2, $s1, 0x50
    jal PointTurnY
     sw $v0, 0x10($sp)
    lbu $v1, 0x7C($s1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lw $v1, 0x14($s1)
    lui $at, %hi(sliding_door_places)
    addu $at, $at, $v0
    lw $v0, %lo(sliding_door_places)($at)
    lbu $a0, 0x7C($s1)
    addu $v1, $v1, $v0
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    sw $v1, 0x14($s1)
    lw $v1, 0x18($s1)
    lui $at, %hi(sliding_door_places+0x4)
    addu $at, $at, $v0
    lw $v0, %lo(sliding_door_places+0x4)($at)
    lbu $a0, 0x7C($s1)
    addu $v1, $v1, $v0
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    sw $v1, 0x18($s1)
    lw $v1, 0x1C($s1)
    lui $at, %hi(sliding_door_places+0x8)
    addu $at, $at, $v0
    lw $v0, %lo(sliding_door_places+0x8)($at)
    lbu $a0, 0x7C($s1)
    addu $v1, $v1, $v0
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    sw $v1, 0x1C($s1)
    lw $v1, 0x50($s1)
    lui $at, %hi(sliding_door_places)
    addu $at, $at, $v0
    lw $v0, %lo(sliding_door_places)($at)
    lbu $a0, 0x7C($s1)
    addu $v1, $v1, $v0
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    sw $v1, 0x50($s1)
    lw $v1, 0x54($s1)
    lui $at, %hi(sliding_door_places+0x4)
    addu $at, $at, $v0
    lw $v0, %lo(sliding_door_places+0x4)($at)
    lbu $a0, 0x7C($s1)
    addu $v1, $v1, $v0
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    sw $v1, 0x54($s1)
    lw $v1, 0x58($s1)
    lui $at, %hi(sliding_door_places+0x8)
    addu $at, $at, $v0
    lw $v0, %lo(sliding_door_places+0x8)($at)
    addu $s0, $zero, $zero
    addu $v1, $v1, $v0
    sw $v1, 0x58($s1)
    addu $a0, $s0, $zero
8:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addu $a0, $s0, $zero
    jal SeenModelShow
     addiu $a1, $s1, 0x3C
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 8b
     addu $a0, $s0, $zero
    lw $ra, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8A0BC984 SlidingDoorEnd
# WHAT IT DOES: Ends a door.
# HOW: Gives the model's two files back.
# Entry: the task. Exit: nothing.
.section .text.SlidingDoorEnd, "ax", @progbits
.globl SlidingDoorEnd
SlidingDoorEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    sw $v0, 0x28($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8A0BC9BC SlidingDoorsMake
# WHAT IT DOES: Makes the two doors.
# HOW: One task for each, with its number.
# Entry: nothing. Exit: nothing.
.section .text.SlidingDoorsMake, "ax", @progbits
.globl SlidingDoorsMake
SlidingDoorsMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    lui $s0, %hi(SlidingDoorSetUp)
    addiu $s0, $s0, %lo(SlidingDoorSetUp)
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xC8
    addu $v1, $v0, $zero
    bnel $v1, $zero, 1f
     sb $zero, 0x7C($v1)
1:
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xC8
    addu $v1, $v0, $zero
    beq $v1, $zero, 2f
     li $v0, 0x1
    sb $v0, 0x7C($v1)
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
