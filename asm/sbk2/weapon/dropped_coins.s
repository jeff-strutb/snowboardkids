# The coins a rider drops when he is hit: they roll over the snow and can be
# picked up again.

.set noreorder
.set noat
.set nomacro

# @routine 8004A5E0 DroppedCoinLoad
# WHAT IT DOES: Loads the pictures of a dropped coin.
# HOW: They are those of the coins on the course.
# Entry: the task. Exit: nothing.
.section .text.DroppedCoinLoad, "ax", @progbits
.globl DroppedCoinLoad
DroppedCoinLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6670
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6950
    sw $ra, 0x14($sp)
    jal LoadPacked
     li $a2, 0x388
    lui $a0, %hi(DroppedCoinEnd)
    addiu $a0, $a0, %lo(DroppedCoinEnd)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(DroppedCoinThrow)
    jal TaskRunStep
     addiu $a0, $a0, %lo(DroppedCoinThrow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004A634 DroppedCoinThrow
# WHAT IT DOES: Throws a dropped coin up in a random direction.
# HOW: Adds a fixed throw, turned by chance, to the speed it was given.
# Entry: the task. Exit: nothing.
.section .text.DroppedCoinThrow, "ax", @progbits
.globl DroppedCoinThrow
DroppedCoinThrow:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $a1, 0x0($s0)
    sh $zero, 0x26($s0)
    lw $v0, 0x44($v0)
    lh $a2, 0x26($s0)
    addiu $a0, $s0, 0x4
    addiu $v0, $v0, 0x80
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
    lw $v0, 0x2C($s0)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x2C($s0)
    lw $v0, 0x30($s0)
    lw $v1, 0x14($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x30($s0)
    lw $v0, 0x34($s0)
    lw $v1, 0x18($sp)
    lui $a0, %hi(DroppedCoinFly)
    addiu $a0, $a0, %lo(DroppedCoinFly)
    addu $v0, $v0, $v1
    jal TaskRunStep
     sw $v0, 0x34($s0)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8004A6D4 DroppedCoinFly
# WHAT IT DOES: A dropped coin flies until it lands.
# HOW: Moves it, keeps it inside the course's walls and ends when it is below the ground; then it lies for 90 frames.
# Entry: the task. Exit: nothing.
.section .text.DroppedCoinFly, "ax", @progbits
.globl DroppedCoinFly
DroppedCoinFly:
    addiu $sp, $sp, -0x38
    sw $s2, 0x30($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s1, 0x2C($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    addu $s1, $v0, $zero
    lbu $v0, 0x76($s1)
    bne $v0, $zero, 3f
     addu $s0, $zero, $zero
    addiu $s1, $s1, 0x30
    addu $a0, $s1, $zero
    lhu $a1, 0x24($s2)
    lw $v0, 0x8($s2)
    lw $t1, 0x2C($s2)
    lw $v1, 0xC($s2)
    lw $t2, 0x30($s2)
    lw $a3, 0x10($s2)
    lw $t3, 0x34($s2)
    lw $t0, 0x30($s2)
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
     sw $t0, 0x30($s2)
    addu $a0, $s1, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    sh $v0, 0x24($s2)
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
    lhu $a1, 0x24($s2)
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
    lui $a0, %hi(DroppedCoinLie)
    addiu $a0, $a0, %lo(DroppedCoinLie)
    sw $v1, 0xC($s2)
    jal TaskSetStep
     sh $v0, 0x28($s2)
1:
    lui $v0, %hi(frame_counter)
    lhu $v0, %lo(frame_counter)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 3f
     addu $s0, $zero, $zero
    lhu $v0, 0x26($s2)
    addiu $v0, $v0, 0x1
    sh $v0, 0x26($s2)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x6
    beql $v0, $zero, 2f
     sh $zero, 0x26($s2)
2:
    lw $a1, 0x0($s2)
    lh $a2, 0x26($s2)
    jal WorldPictureSetFrame
     addiu $a0, $s2, 0x4
    addu $s0, $zero, $zero
3:
    addu $a0, $s0, $zero
4:
    jal WorldPictureShow
     addiu $a1, $s2, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
    lw $ra, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8004A850 DroppedCoinLie
# WHAT IT DOES: A dropped coin lies on the snow and gives 100 to the rider who touches it.
# HOW: It spins on, in a pause too, and blinks for its last 30 frames.
# Entry: the task. Exit: nothing.
.section .text.DroppedCoinLie, "ax", @progbits
.globl DroppedCoinLie
DroppedCoinLie:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lhu $v0, 0x28($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x28($s1)
1:
    lh $v0, 0x28($s1)
    bne $v0, $zero, 2f
     addiu $s2, $s1, 0x8
    jal TaskEnd
     nop
2:
    addu $a0, $s2, $zero
    li $a1, -0x1
    jal TouchFindRider
     lui $a2, 0x10                        # 0x00100000
    addu $s0, $v0, $zero
    beq $s0, $zero, 3f
     addu $a0, $s2, $zero
    jal SoundAt
     li $a1, 0x7
    addu $a0, $s0, $zero
    jal PurseAddCoins
     li $a1, 0x64
    jal TaskEnd
     nop
3:
    lui $v0, %hi(frame_counter)
    lhu $v0, %lo(frame_counter)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 5f
     nop
    lhu $v0, 0x26($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x26($s1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x6
    beql $v0, $zero, 4f
     sh $zero, 0x26($s1)
4:
    lw $a1, 0x0($s1)
    lh $a2, 0x26($s1)
    jal WorldPictureSetFrame
     addiu $a0, $s1, 0x4
5:
    lh $v0, 0x28($s1)
    slti $v0, $v0, 0x1F
    beq $v0, $zero, 6f
     addu $s0, $zero, $zero
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 8f
     nop
6:
    addu $a0, $s0, $zero
7:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 7b
     addu $a0, $s0, $zero
8:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004A96C DroppedCoinEnd
# WHAT IT DOES: Ends a dropped coin.
# HOW: Gives back its place among the loose things and its pictures.
# Entry: the task. Exit: the race's free places.
.section .text.DroppedCoinEnd, "ax", @progbits
.globl DroppedCoinEnd
DroppedCoinEnd:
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

# @routine 8004A9A8 DroppedCoinMake
# WHAT IT DOES: Drops a coin.
# HOW: Makes its task when there is a free place among the loose things.
# Entry: where, on which piece of ground, the speed it starts with. Exit: the race's free places.
.section .text.DroppedCoinMake, "ax", @progbits
.globl DroppedCoinMake
DroppedCoinMake:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s4, 0x20($sp)
    addu $s4, $a1, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a2, $zero
    sw $ra, 0x24($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s1, $v0, $zero
    lbu $v0, 0x5B($s1)
    beq $v0, $zero, 1f
     li $a1, 0x3
    lui $a0, %hi(DroppedCoinLoad)
    addiu $a0, $a0, %lo(DroppedCoinLoad)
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
    addiu $a0, $s0, 0x2C
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0xC
    sh $s4, 0x24($s0)
1:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28
