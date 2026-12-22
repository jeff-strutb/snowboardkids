# The shot or item a rider loses when he is hit: it flies off him and can be
# picked up by anyone.

.set noreorder
.set noat
.set nomacro

# @routine 8004AED8 DroppedItemLoad
# WHAT IT DOES: Loads the pictures of a dropped item.
# HOW: They are those of the items that lie on the courses.
# Entry: the task. Exit: nothing.
.section .text.DroppedItemLoad, "ax", @progbits
.globl DroppedItemLoad
DroppedItemLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x3EF0
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x58E0
    sw $ra, 0x14($sp)
    jal LoadPacked
     li $a2, 0x2608
    lui $a0, %hi(DroppedItemEnd)
    addiu $a0, $a0, %lo(DroppedItemEnd)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(DroppedItemThrow)
    jal TaskRunStep
     addiu $a0, $a0, %lo(DroppedItemThrow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004AF2C DroppedItemThrow
# WHAT IT DOES: Throws a dropped item up in a random direction.
# HOW: Its picture is its number, the items after the 7 shots. Adds a fixed throw, turned by chance, to the speed it was given.
# Entry: the task. Exit: nothing.
.section .text.DroppedItemThrow, "ax", @progbits
.globl DroppedItemThrow
DroppedItemThrow:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lh $v1, 0x38($s0)
    bne $v1, $zero, 1f
     addu $a0, $v0, $zero
    lhu $v0, 0x36($s0)
    j 2f
     sh $v0, 0x32($s0)
1:
    lhu $v0, 0x36($s0)
    addiu $v0, $v0, 0x7
    sh $v0, 0x32($s0)
2:
    lw $a1, 0x0($s0)
    lw $v0, 0x44($a0)
    lh $a2, 0x32($s0)
    addiu $a0, $s0, 0x4
    addiu $v0, $v0, 0xF80
    jal WorldPictureSetFrame
     sw $v0, 0x4($s0)
    jal RandomNext
     nop
    lui $a0, %hi(dropped_throw)
    addiu $a0, $a0, %lo(dropped_throw)
    andi $v0, $v0, 0xFF
    sll $a1, $v0, 5
    jal PointTurnY
     addiu $a2, $sp, 0x10
    lw $v0, 0x24($s0)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x24($s0)
    lw $v0, 0x28($s0)
    lw $v1, 0x14($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x28($s0)
    lw $v0, 0x2C($s0)
    lw $v1, 0x18($sp)
    addiu $a0, $s0, 0x8
    li $a1, 0x17
    addu $v0, $v0, $v1
    jal SoundAt
     sw $v0, 0x2C($s0)
    lui $a0, %hi(DroppedItemFly)
    jal TaskRunStep
     addiu $a0, $a0, %lo(DroppedItemFly)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8004AFF8 DroppedItemFly
# WHAT IT DOES: A dropped item flies until it lands.
# HOW: Moves it, keeps it inside the course's walls and ends when it is below the ground; then it lies for 90 frames.
# Entry: the task. Exit: nothing.
.section .text.DroppedItemFly, "ax", @progbits
.globl DroppedItemFly
DroppedItemFly:
    addiu $sp, $sp, -0x38
    sw $s2, 0x30($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s1, 0x2C($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    addu $s1, $v0, $zero
    lbu $v0, 0x76($s1)
    bne $v0, $zero, 2f
     addu $s0, $zero, $zero
    addiu $s1, $s1, 0x30
    addu $a0, $s1, $zero
    lhu $a1, 0x30($s2)
    lw $v0, 0x8($s2)
    lw $t1, 0x24($s2)
    lw $v1, 0xC($s2)
    lw $t2, 0x28($s2)
    lw $a3, 0x10($s2)
    lw $t3, 0x2C($s2)
    lw $t0, 0x28($s2)
    addiu $s0, $s2, 0x8
    addu $a2, $s0, $zero
    addu $v0, $v0, $t1
    addu $v1, $v1, $t2
    addu $a3, $a3, $t3
    sw $v0, 0x8($s2)
    lui $v0, 0xFFFF                      # 0xFFFF0000
    addu $t0, $t0, $v0
    sw $v1, 0xC($s2)
    sw $a3, 0x10($s2)
    jal GroundCellFind
     sw $t0, 0x28($s2)
    addu $a0, $s1, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    sh $v0, 0x30($s2)
    addiu $v0, $sp, 0x18
    lui $a3, 0x10                        # 0x00100000
    jal GroundWallsPush
     sw $v0, 0x10($sp)
    lw $v0, 0x8($s2)
    lw $v1, 0x18($sp)
    addu $a0, $s1, $zero
    addu $v0, $v0, $v1
    sw $v0, 0x8($s2)
    lw $v0, 0x10($s2)
    lw $v1, 0x20($sp)
    lhu $a1, 0x30($s2)
    addu $a2, $s0, $zero
    addu $v0, $v0, $v1
    jal GroundFloorHeight
     sw $v0, 0x10($s2)
    addu $v1, $v0, $zero
    sw $v1, 0x1C($sp)
    lw $v0, 0xC($s2)
    slt $v0, $v0, $v1
    beq $v0, $zero, 1f
     li $v0, 0x5A
    lui $a0, %hi(DroppedItemLie)
    addiu $a0, $a0, %lo(DroppedItemLie)
    sw $v1, 0xC($s2)
    jal TaskSetStep
     sh $v0, 0x34($s2)
1:
    addu $s0, $zero, $zero
2:
    addu $a0, $s0, $zero
3:
    jal WorldPictureShow
     addiu $a1, $s2, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    lw $ra, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8004B130 DroppedItemLie
# WHAT IT DOES: A dropped item lies on the snow and goes to the rider who touches it.
# HOW: A shot comes three times. It blinks for its last 30 frames. Item 7 that nobody takes counts once more against
#   the free places, which makes up for the one its end gives back.
# Entry: the task. Exit: what the rider holds, the race's free places.
.section .text.DroppedItemLie, "ax", @progbits
.globl DroppedItemLie
DroppedItemLie:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $a0, $v0, $zero
    lbu $v0, 0x76($a0)
    bne $v0, $zero, 1f
     nop
    lhu $v0, 0x34($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x34($s1)
1:
    lh $v0, 0x34($s1)
    bnel $v0, $zero, 3f
     addiu $a0, $s1, 0x8
    lh $v1, 0x38($s1)
    li $v0, 0x1
    bne $v1, $v0, 2f
     li $v0, 0x7
    lh $v1, 0x36($s1)
    bne $v1, $v0, 2f
     nop
    lbu $v0, 0x5B($a0)
    addiu $v0, $v0, -0x1
    sb $v0, 0x5B($a0)
2:
    jal TaskEnd
     nop
    j 9f
     nop
3:
    li $a1, -0x1
    jal TouchFindRider
     lui $a2, 0x10                        # 0x00100000
    addu $a1, $v0, $zero
    beq $a1, $zero, 6f
     nop
    lh $v0, 0x38($s1)
    bne $v0, $zero, 4f
     li $v0, 0x3
    lhu $a0, 0x36($s1)
    lbu $v1, 0xBD8($a1)
    sb $v0, 0xBD3($a1)
    ori $v1, $v1, 0x1
    sb $a0, 0xBD2($a1)
    j 5f
     sb $v1, 0xBD8($a1)
4:
    lbu $v0, 0xBD8($a1)
    lhu $v1, 0x36($s1)
    ori $v0, $v0, 0x2
    sb $v1, 0xBD4($a1)
    sb $v0, 0xBD8($a1)
5:
    addiu $a0, $s1, 0x8
    jal SoundAt
     li $a1, 0x8
    jal TaskEnd
     nop
6:
    lh $v0, 0x34($s1)
    slti $v0, $v0, 0x1F
    beq $v0, $zero, 7f
     addu $s0, $zero, $zero
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 9f
     nop
7:
    addu $a0, $s0, $zero
8:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 8b
     addu $a0, $s0, $zero
9:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004B264 DroppedItemEnd
# WHAT IT DOES: Ends a dropped item.
# HOW: Gives back its place among the loose things and its pictures.
# Entry: the task. Exit: the race's free places.
.section .text.DroppedItemEnd, "ax", @progbits
.globl DroppedItemEnd
DroppedItemEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x5B($v0)
    addiu $v1, $v1, 0x1
    sb $v1, 0x5B($v0)
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004B2A0 DroppedItemMake
# WHAT IT DOES: Drops a rider's shot or item.
# HOW: Makes its task when there is a free place among the loose things. Without one the result was never set: it is
#   whatever the register held.
# Entry: where, on which piece of ground, the speed it starts with, 0 for a shot or 1 for an item, which one. Exit: the
#   task's work or NULL, and the race's free places.
.section .text.DroppedItemMake, "ax", @progbits
.globl DroppedItemMake
DroppedItemMake:
    addiu $sp, $sp, -0x30
    sw $s6, 0x28($sp)
    lw $s6, 0x40($sp)
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s4, 0x20($sp)
    addu $s4, $a1, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a2, $zero
    sw $s5, 0x24($sp)
    addu $s5, $a3, $zero
    sw $ra, 0x2C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s1, $v0, $zero
    lbu $v0, 0x5B($s1)
    beq $v0, $zero, 1f
     li $a1, 0x3
    lui $a0, %hi(DroppedItemLoad)
    addiu $a0, $a0, %lo(DroppedItemLoad)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xEF
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addiu $a0, $s0, 0x8
    lbu $v0, 0x5B($s1)
    addu $a1, $s2, $zero
    li $a2, 0xC
    addiu $v0, $v0, -0x1
    jal memcpy
     sb $v0, 0x5B($s1)
    addiu $a0, $s0, 0x24
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0xC
    sh $s4, 0x30($s0)
    sh $s5, 0x38($s0)
    sh $s6, 0x36($s0)
1:
    addu $v0, $s0, $zero
    lw $ra, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30
