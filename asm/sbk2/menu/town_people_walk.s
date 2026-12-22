# How the persons of the town walk: from point to point of a path, past what
# stands in the way, up to the player and around him, and how they turn to the
# player for a talk and back again.

.set noreorder
.set noat
.set nomacro

# @routine 8002A390 TownPersonStep
# WHAT IT DOES: Takes a person one step on.
# HOW: Along the path, until the player stands in the way of one who heeds him; then the person stands, or goes around, until the way is free.
# Entry: the person. Exit: 1 at the path's end, else 0.
.section .text.TownPersonStep, "ax", @progbits
.globl TownPersonStep
TownPersonStep:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lbu $v1, 0x5E($s0)
    addu $s1, $v0, $zero
    slti $v0, $v1, 0x5
    beql $v0, $zero, 1f
     li $v0, 0x44
    bne $v1, $zero, 4f
     nop
    beq $v1, $zero, 2f
     addu $v0, $zero, $zero
    j 7f
     nop
1:
    beq $v1, $v0, 5f
     addu $v0, $zero, $zero
    j 7f
     nop
2:
    lbu $a1, 0x5D($s0)
    jal TownPersonFollowPath
     addiu $a0, $s0, 0x4
    bne $v0, $zero, 7f
     li $v0, 0x1
    lbu $v0, 0x421($s1)
    bne $v0, $zero, 7f
     addu $v0, $zero, $zero
    lw $a0, 0x18($s0)
    lw $a1, 0x20($s0)
    jal TownPlayerInTheWay
     lh $a2, 0x2E($s0)
    beq $v0, $zero, 7f
     addu $v0, $zero, $zero
    lhu $v0, 0x50($s0)
    lbu $v1, 0x5D($s0)
    sh $v0, 0x54($s0)
    li $v0, 0x5
    bnel $v1, $v0, 3f
     sh $zero, 0x50($s0)
    li $v0, 0x21
    sh $v0, 0x50($s0)
3:
    lbu $v1, 0x5E($s0)
    li $v0, 0x44
    sb $v0, 0x5E($s0)
    j 6f
     sb $v1, 0x61($s0)
4:
    jal TownPersonGoAround
     addu $a0, $s0, $zero
    beq $v0, $zero, 7f
     addu $v0, $zero, $zero
    lbu $v0, 0x5E($s0)
    sb $zero, 0x5E($s0)
    j 6f
     sb $v0, 0x61($s0)
5:
    jal TownPersonGoAround
     addu $a0, $s0, $zero
    beq $v0, $zero, 7f
     addu $v0, $zero, $zero
    lbu $v0, 0x5E($s0)
    lhu $v1, 0x54($s0)
    sb $zero, 0x5E($s0)
    sb $v0, 0x61($s0)
    sh $v1, 0x50($s0)
6:
    addu $v0, $zero, $zero
7:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8002A4AC TownPersonFollowPath
# WHAT IT DOES: Walks a person along the path.
# HOW: Goes by the speed the way it is heading, turns the model after it, and at a point takes the next one; the path is run either way. At one of its ends the walk is over, except for the acts on path 4.
# Entry: the person's walk, the act. Exit: 1 at the path's end, else 0.
.section .text.TownPersonFollowPath, "ax", @progbits
.globl TownPersonFollowPath
TownPersonFollowPath:
    addiu $sp, $sp, -0x28
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s4, 0x20($sp)
    addu $s4, $a1, $zero
    sw $ra, 0x24($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lbu $v0, 0x34($s0)
    beq $v0, $zero, 3f
     addu $s3, $zero, $zero
    lbu $v0, 0x36($s0)
    lbu $v1, 0x35($s0)
    addiu $v0, $v0, 0x1
    div $zero, $v0, $v1
    bne $v1, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v1, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 2f
     nop
    break 6
2:
    mfhi $v1
    nop
    nop
    j 4f
     sll $a0, $v1, 1
3:
    lbu $v0, 0x36($s0)
    addiu $v0, $v0, -0x1
    sll $a0, $v0, 1
    sll $v0, $v0, 25
    bgez $v0, 4f
     nop
    lbu $v0, 0x35($s0)
    addiu $v0, $v0, -0x1
    sll $a0, $v0, 1
4:
    lw $v1, 0x24($s0)
    sll $v0, $a0, 24
    sra $v0, $v0, 23
    addu $v0, $v0, $v1
    lh $v1, 0x2($v0)
    lh $v0, 0x4($v0)
    lh $a0, 0x2A($s0)
    sll $s1, $v1, 16
    jal Sine
     sll $s2, $v0, 16
    lw $v1, 0x20($s0)
    sra $v1, $v1, 4
    mult $v0, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 5f
     addiu $v0, $v0, 0x1FFF
5:
    lh $a0, 0x2A($s0)
    lw $v1, 0x14($s0)
    sra $v0, $v0, 13
    sll $v0, $v0, 4
    addu $v1, $v1, $v0
    jal Cosine
     sw $v1, 0x14($s0)
    lw $v1, 0x20($s0)
    sra $v1, $v1, 4
    mult $v0, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 6f
     addiu $v0, $v0, 0x1FFF
6:
    lh $a0, 0x2A($s0)
    lh $a1, 0x28($s0)
    lw $v1, 0x1C($s0)
    sra $v0, $v0, 13
    sll $v0, $v0, 4
    addu $v1, $v1, $v0
    jal TownPersonTurnStep
     sw $v1, 0x1C($s0)
    addu $a0, $s0, $zero
    andi $a1, $v0, 0x1FFF
    jal TurnY
     sh $v0, 0x28($s0)
    lui $v1, 0x1                         # 0x0001AFFF
    ori $v1, $v1, 0xAFFF
    lw $v0, 0x20($s0)
    lui $a0, 0x1                         # 0x0001C000
    ori $a0, $a0, 0xC000
    slt $v1, $v1, $v0
    subu $v1, $zero, $v1
    and $v1, $v1, $a0
    lw $v0, 0x14($s0)
    lui $a0, 0x1                         # 0x00010000
    or $v1, $v1, $a0
    subu $v0, $s1, $v0
    bltzl $v0, 7f
     subu $v0, $zero, $v0
7:
    slt $v0, $v1, $v0
    bne $v0, $zero, 21f
     addu $v0, $s3, $zero
    lw $v0, 0x1C($s0)
    subu $v0, $s2, $v0
    bltzl $v0, 8f
     subu $v0, $zero, $v0
8:
    slt $v0, $v1, $v0
    bne $v0, $zero, 21f
     addu $v0, $s3, $zero
    lbu $v0, 0x34($s0)
    beq $v0, $zero, 9f
     nop
    lbu $v0, 0x36($s0)
    j 10f
     addiu $v0, $v0, 0x1
9:
    lbu $v0, 0x36($s0)
    addiu $v0, $v0, -0x1
10:
    sb $v0, 0x36($s0)
    lbu $v1, 0x36($s0)
    li $v0, 0xFF
    bne $v1, $v0, 11f
     nop
    lbu $v0, 0x35($s0)
    addiu $v0, $v0, -0x1
    j 13f
     sb $v0, 0x36($s0)
11:
    lbu $v0, 0x35($s0)
    divu $zero, $v1, $v0
    bne $v0, $zero, 12f
     nop
    break 7
12:
    mfhi $v1
    sb $v1, 0x36($s0)
13:
    lbu $v0, 0x34($s0)
    beq $v0, $zero, 16f
     nop
    lbu $v0, 0x36($s0)
    lbu $v1, 0x35($s0)
    addiu $v0, $v0, 0x1
    div $zero, $v0, $v1
    bne $v1, $zero, 14f
     nop
    break 7
14:
    li $at, -0x1
    bne $v1, $at, 15f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 15f
     nop
    break 6
15:
    mfhi $v1
    nop
    nop
    j 17f
     sll $a0, $v1, 1
16:
    lbu $v0, 0x36($s0)
    addiu $v0, $v0, -0x1
    sll $a0, $v0, 1
    sll $v0, $v0, 25
    bgez $v0, 17f
     nop
    lbu $v0, 0x35($s0)
    addiu $v0, $v0, -0x1
    sll $a0, $v0, 1
17:
    lbu $v1, 0x36($s0)
    beq $v1, $zero, 18f
     andi $v0, $s4, 0xFF
    lbu $v0, 0x35($s0)
    addiu $v0, $v0, -0x1
    bne $v1, $v0, 19f
     andi $v0, $s4, 0xFF
18:
    sll $v0, $v0, 1
    lui $v1, %hi(town_act_paths)
    addu $v1, $v1, $v0
    lh $v1, %lo(town_act_paths)($v1)
    li $v0, 0x4
    beq $v1, $v0, 19f
     nop
    j 20f
     li $s3, 0x1
19:
    lw $v1, 0x24($s0)
    sll $v0, $a0, 24
    sra $v0, $v0, 23
    lw $a2, 0x14($s0)
    addu $v0, $v0, $v1
    lh $a0, 0x2($v0)
    lh $a1, 0x4($v0)
    lw $a3, 0x1C($s0)
    sll $a0, $a0, 16
    jal DirectionBetween
     sll $a1, $a1, 16
    sh $v0, 0x2A($s0)
20:
    addu $v0, $s3, $zero
21:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8002A7CC TownPersonGoAround
# WHAT IT DOES: Takes a person who has left the path one step on: around the player, or back to where the path was left.
# HOW: Around: moves by the speed, is pushed off what stands in the way, and stops to turn when it hits a wall, leaves the ring it may walk in or has gone too far. Waiting: turns, and goes back when the way is free. Back: goes until it is near the place. Blocked and standing: waits until the player is out of the way.
# Entry: the person. Exit: 1 when the path can be gone on with, else 0.
.section .text.TownPersonGoAround, "ax", @progbits
.globl TownPersonGoAround
TownPersonGoAround:
    addiu $sp, $sp, -0x38
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    lbu $v1, 0x5E($s0)
    addu $s3, $v0, $zero
    li $v0, 0x3
    beq $v1, $v0, 15f
     addu $s4, $zero, $zero
    slti $v0, $v1, 0x4
    beq $v0, $zero, 1f
     li $v0, 0x1
    beq $v1, $v0, 2f
     li $v0, 0x2
    beq $v1, $v0, 9f
     addu $v0, $s4, $zero
    j 24f
     nop
1:
    li $v0, 0x4
    beq $v1, $v0, 20f
     li $v0, 0x44
    beq $v1, $v0, 22f
     addu $v0, $s4, $zero
    j 24f
     nop
2:
    addiu $s1, $sp, 0x10
    addu $a0, $s1, $zero
    addiu $s2, $s0, 0x18
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0xC
    lh $a0, 0x2E($s0)
    jal Sine
     nop
    lw $v1, 0x24($s0)
    sra $v1, $v1, 4
    mult $v0, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 3f
     addiu $v0, $v0, 0x1FFF
3:
    lw $v1, 0x10($sp)
    sra $v0, $v0, 13
    sll $v0, $v0, 4
    addu $v1, $v1, $v0
    sw $v1, 0x10($sp)
    jal Cosine
     lh $a0, 0x2E($s0)
    lw $v1, 0x24($s0)
    sra $v1, $v1, 4
    mult $v0, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 4f
     addiu $v0, $v0, 0x1FFF
4:
    lw $a0, 0x10($sp)
    addu $a2, $zero, $zero
    lw $a1, 0x18($sp)
    sra $v0, $v0, 13
    sll $v0, $v0, 4
    addu $a1, $a1, $v0
    jal TownPersonMeets
     sw $a1, 0x18($sp)
    beq $v0, $zero, 5f
     addu $a0, $s1, $zero
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0xC
    lbu $v1, 0x5E($s0)
    li $v0, 0x2
    sb $v0, 0x5E($s0)
    sb $v1, 0x61($s0)
5:
    lw $a0, 0x10($sp)
    lw $a1, 0x18($sp)
    jal TownObstacleFind
     lh $a2, 0x418($s3)
    beq $v0, $zero, 6f
     addu $a0, $s1, $zero
    lh $a1, 0x418($s3)
    jal TownObstaclePush
     addu $a2, $v0, $zero
6:
    lw $a0, 0x10($sp)
    jal LengthFlat
     lw $a1, 0x18($sp)
    lui $v1, 0xFFDC                      # 0xFFDC0000
    addu $v0, $v0, $v1
    lui $v1, 0x64                        # 0x00640000
    sltu $v1, $v1, $v0
    beq $v1, $zero, 7f
     addu $a0, $s1, $zero
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0xC
    lbu $v1, 0x5E($s0)
    li $v0, 0x2
    sb $v0, 0x5E($s0)
    sb $v1, 0x61($s0)
    lui $a0, %hi(town_leave_x)
    lw $a0, %lo(town_leave_x)($a0)
    lui $a1, %hi(town_leave_z)
    lw $a1, %lo(town_leave_z)($a1)
    lw $a2, 0x10($sp)
    j 21f
     lw $a3, 0x18($sp)
7:
    addu $a0, $s2, $zero
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0xC
    lh $a0, 0x2E($s0)
    jal TownPersonTurnStep
     lh $a1, 0x2C($s0)
    addu $a2, $v0, $zero
    lh $v1, 0x2C($s0)
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    addiu $v1, $v1, 0x1000
    bne $v0, $v1, 8f
     addiu $a0, $s0, 0x4
    li $v0, 0x1
    sh $v0, 0x50($s0)
8:
    andi $a1, $a2, 0x1FFF
    jal TurnY
     sh $a2, 0x2C($s0)
    lw $v1, 0x10($sp)
    lui $a0, %hi(town_leave_x)
    lw $a0, %lo(town_leave_x)($a0)
    lw $v0, 0x18($sp)
    lui $a1, %hi(town_leave_z)
    lw $a1, %lo(town_leave_z)($a1)
    subu $a0, $v1, $a0
    jal LengthFlat
     subu $a1, $v0, $a1
    lui $v1, 0x10                        # 0x00100000
    slt $v1, $v1, $v0
    beq $v1, $zero, 23f
     li $v0, 0x2
    lbu $v1, 0x5E($s0)
    sb $v0, 0x5E($s0)
    sb $v1, 0x61($s0)
    lw $a0, 0x3EC($s3)
    lw $a1, 0x3F0($s3)
    lw $a2, 0x10($sp)
    j 21f
     lw $a3, 0x18($sp)
9:
    lh $a0, 0x2E($s0)
    jal TownPersonTurnStep
     lh $a1, 0x2C($s0)
    addu $a2, $v0, $zero
    lh $v1, 0x2C($s0)
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    addiu $v1, $v1, 0x1000
    bne $v0, $v1, 10f
     addiu $a0, $s0, 0x4
    li $v0, 0x1
    sh $v0, 0x50($s0)
10:
    andi $a1, $a2, 0x1FFF
    jal TurnY
     sh $a2, 0x2C($s0)
    lh $v1, 0x2E($s0)
    lh $v0, 0x2C($s0)
    bne $v1, $v0, 11f
     nop
    j 12f
     sh $zero, 0x50($s0)
11:
    lhu $v0, 0x58($s0)
    sh $v0, 0x50($s0)
12:
    lui $a0, %hi(town_leave_x)
    lw $a0, %lo(town_leave_x)($a0)
    lui $a1, %hi(town_leave_z)
    lw $a1, %lo(town_leave_z)($a1)
    lui $a2, %hi(town_leave_heading)
    jal TownPlayerInTheWay
     lh $a2, %lo(town_leave_heading)($a2)
    bne $v0, $zero, 24f
     addu $v0, $s4, $zero
    lbu $v0, 0x5E($s0)
    lhu $v1, 0x58($s0)
    sb $v0, 0x61($s0)
    lui $a0, %hi(town_leave_x)
    lw $a0, %lo(town_leave_x)($a0)
    lw $v0, 0x18($s0)
    bne $a0, $v0, 13f
     sh $v1, 0x50($s0)
    lui $v1, %hi(town_leave_z)
    lw $v1, %lo(town_leave_z)($v1)
    lw $v0, 0x20($s0)
    bne $v1, $v0, 14f
     li $v0, 0x3
    sb $zero, 0x5E($s0)
    lui $v0, %hi(town_leave_heading)
    lhu $v0, %lo(town_leave_heading)($v0)
    j 23f
     sh $v0, 0x2E($s0)
13:
    li $v0, 0x3
14:
    sb $v0, 0x5E($s0)
    lui $a0, %hi(town_leave_x)
    lw $a0, %lo(town_leave_x)($a0)
    lui $a1, %hi(town_leave_z)
    lw $a1, %lo(town_leave_z)($a1)
    lw $a2, 0x18($s0)
    j 21f
     lw $a3, 0x20($s0)
15:
    addiu $s2, $sp, 0x10
    addu $a0, $s2, $zero
    addiu $s1, $s0, 0x18
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0xC
    lh $a0, 0x2E($s0)
    jal Sine
     nop
    lw $v1, 0x24($s0)
    sra $v1, $v1, 4
    mult $v0, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 16f
     addiu $v0, $v0, 0x1FFF
16:
    lw $v1, 0x10($sp)
    sra $v0, $v0, 13
    sll $v0, $v0, 4
    addu $v1, $v1, $v0
    sw $v1, 0x10($sp)
    jal Cosine
     lh $a0, 0x2E($s0)
    lw $v1, 0x24($s0)
    sra $v1, $v1, 4
    mult $v0, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 17f
     addiu $v0, $v0, 0x1FFF
17:
    addu $a0, $s1, $zero
    addu $a1, $s2, $zero
    li $a2, 0xC
    lw $v1, 0x18($sp)
    sra $v0, $v0, 13
    sll $v0, $v0, 4
    addu $v1, $v1, $v0
    jal memcpy
     sw $v1, 0x18($sp)
    lh $a0, 0x2E($s0)
    jal TownPersonTurnStep
     lh $a1, 0x2C($s0)
    addu $a2, $v0, $zero
    lh $v1, 0x2C($s0)
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    addiu $v1, $v1, 0x1000
    bne $v0, $v1, 18f
     addiu $a0, $s0, 0x4
    li $v0, 0x1
    sh $v0, 0x50($s0)
18:
    andi $a1, $a2, 0x1FFF
    jal TurnY
     sh $a2, 0x2C($s0)
    lw $a0, 0x10($sp)
    lw $a1, 0x18($sp)
    jal TownPlayerInTheWay
     lh $a2, 0x2E($s0)
    bne $v0, $zero, 19f
     li $v0, 0x4
    lw $v1, 0x10($sp)
    lui $a0, %hi(town_leave_x)
    lw $a0, %lo(town_leave_x)($a0)
    lw $v0, 0x18($sp)
    lui $a1, %hi(town_leave_z)
    lw $a1, %lo(town_leave_z)($a1)
    subu $a0, $v1, $a0
    jal LengthFlat
     subu $a1, $v0, $a1
    ori $v1, $zero, 0xBFFF
    slt $v1, $v1, $v0
    bne $v1, $zero, 24f
     addu $v0, $s4, $zero
    lui $v0, %hi(town_leave_heading)
    lhu $v0, %lo(town_leave_heading)($v0)
    li $s4, 0x1
    j 23f
     sh $v0, 0x2E($s0)
19:
    lbu $v1, 0x5E($s0)
    sb $v0, 0x5E($s0)
    sh $zero, 0x50($s0)
    j 23f
     sb $v1, 0x61($s0)
20:
    lw $a0, 0x18($s0)
    lw $a1, 0x20($s0)
    jal TownPlayerInTheWay
     lh $a2, 0x2E($s0)
    bne $v0, $zero, 24f
     addu $v0, $s4, $zero
    lw $a2, 0x18($s0)
    lw $a3, 0x20($s0)
    lbu $v0, 0x5E($s0)
    li $v1, 0x3
    sb $v1, 0x5E($s0)
    sb $v0, 0x61($s0)
    lhu $v0, 0x58($s0)
    lui $a0, %hi(town_leave_x)
    lw $a0, %lo(town_leave_x)($a0)
    lui $a1, %hi(town_leave_z)
    lw $a1, %lo(town_leave_z)($a1)
    sh $v0, 0x50($s0)
21:
    jal DirectionBetween
     nop
    j 23f
     sh $v0, 0x2E($s0)
22:
    lw $a0, 0x18($s0)
    lw $a1, 0x20($s0)
    jal TownPlayerInTheWay
     lh $a2, 0x2E($s0)
    beql $v0, $zero, 23f
     li $s4, 0x1
23:
    addu $v0, $s4, $zero
24:
    lw $ra, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8002ACFC TownPlayerInTheWay
# WHAT IT DOES: Tells whether the player stands in a person's way.
# HOW: The player is within 40 units and less than 0x238 to either side of the heading. A heading near the full circle is not carried over.
# Entry: the place, the heading. Exit: 1 or 0.
.section .text.TownPlayerInTheWay, "ax", @progbits
.globl TownPlayerInTheWay
TownPlayerInTheWay:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a2, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $s1, $v0, $zero
    lw $a0, 0x3EC($s1)
    lw $a1, 0x3F0($s1)
    addu $a2, $s2, $zero
    jal DirectionBetween
     addu $a3, $s3, $zero
    sll $s0, $s0, 16
    sra $s0, $s0, 16
    addiu $v1, $s0, -0x238
    sll $v0, $v0, 16
    sra $a0, $v0, 16
    slt $v1, $v1, $a0
    beq $v1, $zero, 1f
     addiu $v0, $s0, 0x238
    slt $v0, $a0, $v0
    beq $v0, $zero, 2f
     addu $v0, $zero, $zero
    lw $a0, 0x3EC($s1)
    lw $a1, 0x3F0($s1)
    subu $a0, $a0, $s2
    jal LengthFlat
     subu $a1, $a1, $s3
    lui $v1, 0x28                        # 0x00280000
    slt $v1, $v1, $v0
    bne $v1, $zero, 2f
     addu $v0, $zero, $zero
    j 2f
     li $v0, 0x1
1:
    addu $v0, $zero, $zero
2:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8002ADB4 TownPersonTurnStep
# WHAT IT DOES: Turns an angle towards another one, a frame's worth.
# HOW: The short way round, by 0x80 at most. When the two are a third of a circle apart or more it is turned about by half a circle at once, not cut to the circle, which the callers look for.
# Entry: the angle to reach, the angle now. Exit: the new angle.
.section .text.TownPersonTurnStep, "ax", @progbits
.globl TownPersonTurnStep
TownPersonTurnStep:
    addu $t0, $a0, $zero
    sll $v0, $a0, 16
    sra $a2, $v0, 16
    sll $v0, $a1, 16
    sra $v1, $v0, 16
    beq $a2, $v1, 7f
     addu $a3, $a1, $zero
    subu $v0, $a2, $v1
    bltzl $v0, 1f
     subu $v0, $zero, $v0
1:
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x1001
    bne $v0, $zero, 3f
     sll $v0, $t0, 16
    slt $v0, $v1, $a2
    beql $v0, $zero, 2f
     addiu $t0, $a0, 0x2000
    addiu $a3, $a1, 0x2000
2:
    sll $v0, $t0, 16
3:
    sra $a1, $v0, 16
    sll $v0, $a3, 16
    sra $v1, $v0, 16
    subu $v0, $a1, $v1
    bgez $v0, 4f
     addu $a2, $v0, $zero
    subu $a2, $zero, $a2
4:
    sll $v0, $a2, 16
    sra $a0, $v0, 16
    slti $v0, $a0, 0xAAB
    bnel $v0, $zero, 5f
     slt $v0, $v1, $a1
    j 7f
     addiu $a3, $a3, 0x1000
5:
    xori $v0, $v0, 0x1
    subu $v0, $zero, $v0
    ori $v1, $v0, 0x1
    slti $v0, $a0, 0x80
    bne $v0, $zero, 6f
     nop
    sll $v0, $v1, 7
    j 7f
     addu $a3, $a3, $v0
6:
    nop
    mult $a2, $v1
    mflo $v0
    addu $v0, $a3, $v0
    andi $a3, $v0, 0x1FFF
7:
    sll $v0, $a3, 16
    jr $ra
     sra $v0, $v0, 16

# @routine 8002AE80 TownPersonTalkStep
# WHAT IT DOES: Runs the person's side of a talk.
# HOW: Turns to the player, about on the spot first if it is a sharp turn; when both are ready it speaks, with a list of movements to go with it; then stands until the player's side is over, and turns back. The step is kept in the low half of the scene's talk byte.
# Entry: the person. Exit: nothing.
# @table 8009E290 TownPersonTalkStep_table
.section .text.TownPersonTalkStep, "ax", @progbits
.globl TownPersonTalkStep
TownPersonTalkStep:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s2, $v0, $zero
    lbu $v0, 0x42A($s2)
    andi $s0, $v0, 0xF
    andi $v0, $v0, 0xF0
    addiu $v1, $s0, -0x1
    sb $v0, 0x42A($s2)
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 24f
     sll $v0, $v1, 2
    lui $at, %hi(TownPersonTalkStep_table)
    addu $at, $at, $v0
    lw $v0, %lo(TownPersonTalkStep_table)($at)
    jr $v0
     nop
1:
    lhu $v0, 0x2C($s1)
    lw $a2, 0x18($s1)
    lw $a3, 0x20($s1)
    sh $v0, 0x30($s1)
    lw $a0, 0x3EC($s2)
    lw $a1, 0x3F0($s2)
    jal DirectionBetween
     addu $s0, $v0, $zero
    sll $a0, $s0, 16
    sra $a0, $a0, 16
    sll $a1, $v0, 16
    sra $a1, $a1, 16
    jal AngleDistance
     sh $v0, 0x32($s1)
    addu $a0, $v0, $zero
    sll $v0, $a0, 16
    bgezl $v0, 2f
     sb $zero, 0x36($s1)
    li $v0, 0x1
    sb $v0, 0x36($s1)
    sll $v0, $a0, 16
2:
    sra $v0, $v0, 16
    bgez $v0, 3f
     addu $v1, $v0, $zero
    subu $v1, $zero, $v1
3:
    slti $v0, $v1, 0xAAB
    bne $v0, $zero, 5f
     slti $v0, $v1, 0x2AA
    lhu $v0, 0x30($s1)
    li $v1, 0x1
    sh $v1, 0x50($s1)
    lbu $v1, 0x5D($s1)
    addiu $v0, $v0, 0x1000
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x30($s1)
    li $v0, 0x5
    bne $v1, $v0, 4f
     li $v0, 0x22
    sh $v0, 0x50($s1)
4:
    lh $a0, 0x30($s1)
    lh $a1, 0x32($s1)
    jal AngleDistance
     sb $zero, 0x37($s1)
    sll $v0, $v0, 16
    bgezl $v0, 10f
     sb $zero, 0x36($s1)
    li $v0, 0x1
    j 10f
     sb $v0, 0x36($s1)
5:
    beq $v0, $zero, 6f
     li $v0, 0x5
    lbu $v1, 0x5D($s1)
    beq $v1, $v0, 7f
     li $v0, 0x21
    j 8f
     sh $zero, 0x50($s1)
6:
    lbu $v0, 0x5D($s1)
    li $v1, 0x2
    sh $v1, 0x50($s1)
    li $v1, 0x5
    bne $v0, $v1, 9f
     li $v0, 0x1
    li $v0, 0x1D
7:
    sh $v0, 0x50($s1)
8:
    li $v0, 0x1
9:
    sb $v0, 0x37($s1)
10:
    j 24f
     li $s0, 0x2
11:
    lh $a0, 0x30($s1)
    jal AngleDistance
     lh $a1, 0x32($s1)
    addu $a0, $v0, $zero
    sll $v0, $a0, 16
    sra $v0, $v0, 16
    bltzl $v0, 12f
     subu $v0, $zero, $v0
12:
    slti $v0, $v0, 0xA0
    beql $v0, $zero, 15f
     li $a0, 0xA0
    lh $v0, 0x50($s1)
    xori $v1, $v0, 0x2
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x1D
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 13f
     li $v0, 0x5
    lbu $v1, 0x5D($s1)
    bne $v1, $v0, 13f
     sh $zero, 0x50($s1)
    li $v0, 0x21
    sh $v0, 0x50($s1)
13:
    sll $v0, $a0, 16
    sra $v0, $v0, 16
    bgez $v0, 14f
     addu $a0, $v0, $zero
    subu $a0, $zero, $a0
14:
    li $s0, 0x3
15:
    lbu $v0, 0x36($s1)
    beq $v0, $zero, 16f
     sll $v0, $a0, 16
    sra $v0, $v0, 16
    subu $a0, $zero, $v0
16:
    lh $v0, 0x50($s1)
    xori $v1, $v0, 0x1
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x22
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 17f
     nop
    lbu $v0, 0x37($s1)
    beq $v0, $zero, 17f
     li $v0, 0x5
    lbu $v1, 0x5D($s1)
    bne $v1, $v0, 17f
     sh $zero, 0x50($s1)
    li $v0, 0x21
    sh $v0, 0x50($s1)
17:
    lhu $v0, 0x30($s1)
    addu $v0, $v0, $a0
    j 24f
     sh $v0, 0x30($s1)
18:
    lbu $v1, 0x42A($s2)
    li $v0, 0x30
    bne $v1, $v0, 19f
     nop
    lbu $v0, 0x37($s1)
    beq $v0, $zero, 19f
     nop
    lbu $v1, 0x5C($s1)
    lui $a1, %hi(town_person_scripts)
    addiu $a1, $a1, %lo(town_person_scripts)
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    lbu $v1, 0x9($a0)
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    sll $v1, $v1, 2
    addu $v1, $v1, $v0
    lw $v0, 0x0($v1)
    sw $v0, 0x4C($s1)
    lhu $v1, 0x0($v0)
    lw $v0, 0x4C($s1)
    sb $zero, 0x37($s1)
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    sh $v1, 0x50($s1)
    lbu $v1, 0x5C($s1)
    lui $a1, %hi(town_person_voices)
    addiu $a1, $a1, %lo(town_person_voices)
    addiu $v0, $v0, 0x2
    sw $v0, 0x4C($s1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    lbu $v1, 0x9($a0)
    sll $v0, $v0, 2
    addu $v0, $v0, $a1
    sll $v1, $v1, 1
    addu $v1, $v1, $v0
    lhu $a0, 0x0($v1)
    li $s0, 0x4
    jal ChannelPlayFullLowEcho
     li $a1, 0x1
    jal TownPersonOwnWords
     addu $a0, $s1, $zero
    j 24f
     nop
19:
    lh $v0, 0x50($s1)
    xori $v1, $v0, 0x1
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x22
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 24f
     nop
    lbu $v0, 0x37($s1)
    beq $v0, $zero, 24f
     li $v0, 0x5
    lbu $v1, 0x5D($s1)
    j 21f
     nop
20:
    lbu $v0, 0x37($s1)
    beq $v0, $zero, 24f
     nop
    lw $v0, 0x4C($s1)
    sb $zero, 0x37($s1)
    lhu $a0, 0x0($v0)
    ori $v0, $zero, 0xFFFF
    andi $v1, $a0, 0xFFFF
    bne $v1, $v0, 22f
     li $v0, 0x5
    lbu $v1, 0x5D($s1)
    li $s0, 0x5
21:
    bne $v1, $v0, 24f
     sh $zero, 0x50($s1)
    li $v0, 0x21
    j 24f
     sh $v0, 0x50($s1)
22:
    lw $v0, 0x4C($s1)
    sh $a0, 0x50($s1)
    addiu $v0, $v0, 0x2
    j 24f
     sw $v0, 0x4C($s1)
23:
    lbu $v0, 0x42A($s2)
    bne $v0, $zero, 24f
     li $v0, 0x15
    li $s0, 0xF
    sb $v0, 0x5E($s1)
    sh $zero, 0x32($s1)
24:
    lbu $v0, 0x42A($s2)
    or $v0, $v0, $s0
    sb $v0, 0x42A($s2)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
.section .rodata.TownPersonTalkStep_table, "a", @progbits
TownPersonTalkStep_table:
    .word 1b
    .word 11b
    .word 18b
    .word 20b
    .word 23b

# @routine 8002B248 TownPersonTurnBack
# WHAT IT DOES: Turns a person back to the way it was going after a talk.
# HOW: As the turn to the player, in three steps; at the end the talk is over and the movement and the state from before it are set again.
# Entry: the person. Exit: nothing.
.section .text.TownPersonTurnBack, "ax", @progbits
.globl TownPersonTurnBack
TownPersonTurnBack:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lh $v1, 0x32($s0)
    addu $s2, $v0, $zero
    li $v0, 0x1
    beq $v1, $v0, 11f
     addu $s1, $zero, $zero
    slti $v0, $v1, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $v1, $zero, 2f
     andi $v0, $s1, 0xFF
    j 19f
     nop
1:
    beq $v1, $v0, 17f
     andi $v0, $s1, 0xFF
    j 19f
     nop
2:
    lh $a0, 0x30($s0)
    jal AngleDistance
     lh $a1, 0x2E($s0)
    addu $a0, $v0, $zero
    sll $v0, $a0, 16
    bgezl $v0, 3f
     sb $zero, 0x36($s0)
    li $v0, 0x1
    sb $v0, 0x36($s0)
    sll $v0, $a0, 16
3:
    sra $v0, $v0, 16
    bgez $v0, 4f
     addu $v1, $v0, $zero
    subu $v1, $zero, $v1
4:
    slti $v0, $v1, 0xAAB
    bne $v0, $zero, 6f
     li $v0, 0x1
    lhu $v0, 0x30($s0)
    li $v1, 0x1
    sh $v1, 0x50($s0)
    lbu $v1, 0x5D($s0)
    addiu $v0, $v0, 0x1000
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x30($s0)
    li $v0, 0x5
    bne $v1, $v0, 5f
     li $v0, 0x22
    sh $v0, 0x50($s0)
5:
    lh $a0, 0x30($s0)
    lh $a1, 0x2E($s0)
    jal AngleDistance
     sb $zero, 0x37($s0)
    sll $v0, $v0, 16
    bgezl $v0, 9f
     sb $zero, 0x36($s0)
    li $v0, 0x1
    j 9f
     sb $v0, 0x36($s0)
6:
    sb $v0, 0x37($s0)
    slti $v0, $v1, 0x2AA
    beq $v0, $zero, 7f
     li $v0, 0x5
    lbu $v1, 0x5D($s0)
    beq $v1, $v0, 8f
     li $v0, 0x21
    j 9f
     sh $zero, 0x50($s0)
7:
    lbu $v0, 0x5D($s0)
    li $v1, 0x2
    sh $v1, 0x50($s0)
    li $v1, 0x5
    bne $v0, $v1, 10f
     li $v0, 0x1
    li $v0, 0x1D
8:
    sh $v0, 0x50($s0)
9:
    li $v0, 0x1
10:
    j 18f
     sh $v0, 0x32($s0)
11:
    lh $a0, 0x30($s0)
    jal AngleDistance
     lh $a1, 0x2E($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bgez $v0, 12f
     addu $v1, $v0, $zero
    subu $v1, $zero, $v1
12:
    slti $v0, $v1, 0xA0
    beql $v0, $zero, 15f
     li $a0, 0xA0
    lbu $v0, 0x37($s0)
    beq $v0, $zero, 13f
     addu $a0, $v1, $zero
    j 14f
     li $s1, 0x1
13:
    li $v0, 0x2
    sh $v0, 0x32($s0)
14:
    lh $v0, 0x50($s0)
    xori $v1, $v0, 0x2
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x1D
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 15f
     li $v0, 0x5
    lbu $v1, 0x5D($s0)
    bne $v1, $v0, 15f
     sh $zero, 0x50($s0)
    li $v0, 0x21
    sh $v0, 0x50($s0)
15:
    lbu $v0, 0x36($s0)
    beq $v0, $zero, 16f
     sll $v0, $a0, 16
    sra $v0, $v0, 16
    subu $a0, $zero, $v0
16:
    lhu $v0, 0x30($s0)
    lh $v1, 0x50($s0)
    addu $v0, $v0, $a0
    sh $v0, 0x30($s0)
    xori $v0, $v1, 0x1
    sltiu $v0, $v0, 0x1
    xori $v1, $v1, 0x22
    sltiu $v1, $v1, 0x1
    or $v0, $v0, $v1
    beq $v0, $zero, 19f
     andi $v0, $s1, 0xFF
    lbu $v0, 0x37($s0)
    beq $v0, $zero, 18f
     li $v0, 0x5
    lbu $v1, 0x5D($s0)
    bnel $v1, $v0, 18f
     sh $zero, 0x50($s0)
    li $v0, 0x21
    j 18f
     sh $v0, 0x50($s0)
17:
    lbu $v0, 0x37($s0)
    bnel $v0, $zero, 18f
     li $s1, 0x1
18:
    andi $v0, $s1, 0xFF
19:
    beq $v0, $zero, 20f
     nop
    sb $zero, 0x42A($s2)
    lhu $v0, 0x2E($s0)
    lhu $v1, 0x56($s0)
    lbu $a0, 0x5F($s0)
    sh $v0, 0x2C($s0)
    sh $v1, 0x50($s0)
    sb $a0, 0x5E($s0)
20:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8002B4B8 AngleDistance
# WHAT IT DOES: Tells how far one angle is from another, the short way round.
# HOW: Takes the difference in the circle; more than half of it becomes a number below 0.
# Entry: the angle now, the angle to reach. Exit: -0xFFF to 0x1000.
.section .text.AngleDistance, "ax", @progbits
.globl AngleDistance
AngleDistance:
    andi $a0, $a0, 0x1FFF
    andi $a1, $a1, 0x1FFF
    subu $a1, $a1, $a0
    andi $a1, $a1, 0x1FFF
    slti $v0, $a1, 0x1001
    bne $v0, $zero, 1f
     addu $v1, $a1, $zero
    ori $v1, $a1, 0xE000
1:
    sll $v0, $v1, 16
    jr $ra
     sra $v0, $v0, 16

# @routine 8002B4E4 TownPersonOwnWords
# WHAT IT DOES: Gives two persons other words and movements in one act each.
# HOW: The fifth person in act 5 and the fourth in act 8: starts the list over with their own and plays another voice.
# Entry: the person. Exit: nothing.
.section .text.TownPersonOwnWords, "ax", @progbits
.globl TownPersonOwnWords
TownPersonOwnWords:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v1, 0x5C($s0)
    li $v0, 0x4
    bne $v1, $v0, 2f
     li $v0, 0x3
    lbu $v1, 0x5D($s0)
    li $v0, 0x5
    bne $v1, $v0, 1f
     li $a0, 0xBE
    lui $v0, %hi(town_act_5_movements)
    addiu $v0, $v0, %lo(town_act_5_movements)
    sw $v0, 0x4C($s0)
    lhu $v1, 0x0($v0)
    lw $v0, 0x4C($s0)
    li $a1, 0x1
    sb $zero, 0x37($s0)
    addiu $v0, $v0, 0x2
    sh $v1, 0x50($s0)
    jal ChannelPlayFullLowEcho
     sw $v0, 0x4C($s0)
1:
    lbu $v1, 0x5C($s0)
    li $v0, 0x3
2:
    bne $v1, $v0, 3f
     li $v0, 0x8
    lbu $v1, 0x5D($s0)
    bne $v1, $v0, 3f
     li $a0, 0xAA
    lui $v0, %hi(town_act_8_movements)
    addiu $v0, $v0, %lo(town_act_8_movements)
    sw $v0, 0x4C($s0)
    lhu $v1, 0x0($v0)
    lw $v0, 0x4C($s0)
    li $a1, 0x1
    sb $zero, 0x37($s0)
    addiu $v0, $v0, 0x2
    sh $v1, 0x50($s0)
    jal ChannelPlayFullLowEcho
     sw $v0, 0x4C($s0)
3:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
