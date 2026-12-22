# Walking about the town: the stick moves the walker on a ring round the
# middle of the town, past the houses. He can go in at a door, come out of
# one, bump into people and walk out at either end.

.set noreorder
.set noat
.set nomacro

# @routine 80017350 TownWalkWait
# WHAT IT DOES: Holds the walker until the town is there.
# HOW: Waits for its count to run out.
# Entry: the task's work. Exit: nothing.
.section .text.TownWalkWait, "ax", @progbits
.globl TownWalkWait
TownWalkWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lbu $v0, 0x429($v0)
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(TownWalkStart)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownWalkStart)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80017384 TownWalkStart
# WHAT IT DOES: Puts the walker where he enters the town.
# HOW: In front of the house he comes out of, in the open after a race, or outside one of the two ends, from where he walks in.
# Entry: the task's work. Exit: nothing.
.section .text.TownWalkStart, "ax", @progbits
.globl TownWalkStart
TownWalkStart:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    addu $s2, $v0, $zero
    li $v0, 0x4
    sb $v0, 0x400($s2)
    lui $v0, %hi(town_house)
    lbu $v0, %lo(town_house)($v0)
    beq $v0, $zero, 1f
     addiu $v0, $v0, -0x1
    lui $a0, %hi(TownWalkAtDoor)
    addiu $a0, $a0, %lo(TownWalkAtDoor)
    jal TaskRunStep
     sb $v0, 0x425($s2)
    j 9f
     nop
1:
    addiu $a0, $s1, 0x20
    lui $s0, %hi(identity_matrix)
    addiu $s0, $s0, %lo(identity_matrix)
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    jal TownEntryGet
     nop
    andi $v0, $v0, 0xFF
    li $v1, 0x3
    bne $v0, $v1, 2f
     lui $v0, 0xFFE6                      # 0xFFE60000
    sw $v0, 0x34($s1)
    lw $a0, 0x34($s1)
    lui $a1, 0xFF9C                      # 0xFF9C0000
    lui $v0, 0xFF9C                      # 0xFF9C0000
    jal DirectionOfLine
     sw $v0, 0x3C($s1)
    lw $v1, 0x34($s1)
    mult $v1, $v1
    lw $v1, 0x3C($s1)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v1, $v1
    mfhi $t0
    mflo $t1
    sw $t0, 0x10($sp)
    sw $t1, 0x14($sp)
    sh $v0, 0x48($s1)
    lw $t0, 0x10($sp)
    lw $t1, 0x14($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    sw $v0, 0x4C($s1)
    sh $zero, 0x46($s1)
    sh $zero, 0x44($s1)
    j 7f
     sb $zero, 0x400($s2)
2:
    jal TownEntryGet
     nop
    andi $v0, $v0, 0xFF
    li $v1, 0x1
    bnel $v0, $v1, 3f
     li $v0, 0xB50
    li $v0, 0x14B0
    sh $v0, 0x48($s1)
    lui $v0, 0x65                        # 0x00650000
    sw $v0, 0x4C($s1)
    j 4f
     li $v0, 0x1800
3:
    sh $v0, 0x48($s1)
    lui $v0, 0x65                        # 0x00650000
    sw $v0, 0x4C($s1)
    li $v0, 0x800
4:
    sh $v0, 0x46($s1)
    sh $v0, 0x44($s1)
    jal Sine
     lh $a0, 0x48($s1)
    lw $v1, 0x4C($s1)
    sra $v1, $v1, 8
    subu $v1, $zero, $v1
    mult $v0, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 5f
     addiu $v0, $v0, 0x1FFF
5:
    lh $a0, 0x48($s1)
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    jal Cosine
     sw $v0, 0x34($s1)
    lw $v1, 0x4C($s1)
    sra $v1, $v1, 8
    subu $v1, $zero, $v1
    mult $v0, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 6f
     addiu $v0, $v0, 0x1FFF
6:
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x3C($s1)
7:
    lw $v0, 0x34($s1)
    sw $v0, 0x3EC($s2)
    lw $v0, 0x3C($s1)
    sw $v0, 0x3F0($s2)
    lhu $v0, 0x48($s1)
    sh $v0, 0x3F4($s2)
    lw $v0, 0x4C($s1)
    sw $v0, 0x3F8($s2)
    lhu $v0, 0x44($s1)
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x3FC($s2)
    lhu $a1, 0x44($s1)
    addu $a0, $s1, $zero
    li $v0, 0x8
    sh $zero, 0x50($s1)
    sb $v0, 0x5B($s1)
    jal TurnY
     sb $v0, 0x5A($s1)
    lhu $a1, 0x48($s1)
    jal TurnY
     addiu $a0, $s1, 0x20
    jal TownEntryGet
     nop
    andi $v0, $v0, 0xFF
    li $v1, 0x3
    lui $a0, %hi(TownWalkIntoTown)
    bne $v0, $v1, 8f
     addiu $a0, $a0, %lo(TownWalkIntoTown)
    lui $a0, %hi(TownWalkUpdate)
    addiu $a0, $a0, %lo(TownWalkUpdate)
8:
    jal TaskSetStep
     nop
9:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800175E0 TownWalkUpdate
# WHAT IT DOES: Walks about the town.
# HOW: The stick pushes the walker round the town and towards or away from its middle; the push grows to a walk's or a run's.
#      Standing things and people push him aside, and he is kept on a ring. He turns about by 13 of 256 steps a frame, or at once by half a turn.
#      At the two ends he leaves the town, A at a door goes in, and he may be spoken to.
# Entry: the task's work. Exit: nothing.
.section .text.TownWalkUpdate, "ax", @progbits
.globl TownWalkUpdate
TownWalkUpdate:
    addiu $sp, $sp, -0xB0
    sw $s1, 0x8C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0xAC($sp)
    sw $fp, 0xA8($sp)
    sw $s7, 0xA4($sp)
    sw $s6, 0xA0($sp)
    sw $s5, 0x9C($sp)
    sw $s4, 0x98($sp)
    sw $s3, 0x94($sp)
    sw $s2, 0x90($sp)
    jal SceneMemory
     sw $s0, 0x88($sp)
    lui $v1, %hi(pads_stick_x)
    lb $v1, %lo(pads_stick_x)($v1)
    lui $s3, %hi(pads_stick_y)
    lbu $s3, %lo(pads_stick_y)($s3)
    addu $s7, $v1, $zero
    bltzl $v1, 1f
     subu $v1, $zero, $v1
1:
    slti $v1, $v1, 0x12
    beq $v1, $zero, 3f
     addu $s4, $v0, $zero
    sll $v0, $s3, 24
    sra $v0, $v0, 24
    bltzl $v0, 2f
     subu $v0, $zero, $v0
2:
    slti $v0, $v0, 0x12
    beq $v0, $zero, 3f
     li $fp, 0xF
    lb $v0, 0x5A($s1)
    li $v1, 0xF
    slt $v0, $v1, $v0
    bne $v0, $zero, 4f
     li $s2, 0x4
    lb $v0, 0x5B($s1)
    slt $v0, $v1, $v0
    beql $v0, $zero, 4f
     li $s2, 0x2
    j 5f
     addiu $s0, $sp, 0x20
3:
    li $fp, 0x1F
    li $s2, 0x4
4:
    addiu $s0, $sp, 0x20
5:
    addu $a0, $s0, $zero
    addiu $a1, $s1, 0x34
    jal memcpy
     li $a2, 0xC
    addiu $a0, $sp, 0x10
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0xC
    li $v0, 0x1
    sb $v0, 0x426($s4)
    sll $v0, $s7, 24
    sra $a1, $v0, 24
    sltu $v1, $zero, $a1
    sll $v0, $s3, 24
    sra $a0, $v0, 24
    sltu $v0, $zero, $a0
    or $v1, $v1, $v0
    beq $v1, $zero, 27f
     addu $s3, $a0, $zero
    addu $s6, $a1, $zero
    addu $a0, $s6, $zero
    addu $a1, $s3, $zero
    jal DirectionOfLine
     sb $s2, 0x400($s4)
    subu $s6, $zero, $s6
    subu $v0, $zero, $v0
    andi $v0, $v0, 0x1FFF
    bne $s6, $zero, 6f
     sh $v0, 0x46($s1)
    j 7f
     addu $v1, $zero, $zero
6:
    slti $v0, $s6, 0x1
    subu $v0, $zero, $v0
    ori $v1, $v0, 0x1
7:
    bne $s3, $zero, 8f
     slti $v0, $s3, 0x1
    j 9f
     addu $a1, $zero, $zero
8:
    subu $v0, $zero, $v0
    ori $a1, $v0, 0x1
9:
    lb $a2, 0x5A($s1)
    sll $v0, $v1, 16
    sra $s2, $v0, 16
    mult $a2, $s2
    mflo $a0
    nop
    nop
    bltzl $a0, 10f
     addiu $a0, $a0, 0x7
10:
    lb $v1, 0x5B($s1)
    sll $v0, $a1, 16
    sra $s5, $v0, 16
    mult $v1, $s5
    mflo $v1
    sra $v0, $a0, 3
    nop
    bgez $v1, 11f
     addu $s6, $v0, $s2
    addiu $v1, $v1, 0x7
11:
    sra $v0, $v1, 3
    addu $s3, $v0, $s5
    andi $s0, $fp, 0xFF
    slt $v0, $a2, $s0
    beq $v0, $zero, 12f
     nop
    jal NumberSize
     addu $a0, $s2, $zero
    lbu $v1, 0x5A($s1)
    addu $v1, $v1, $v0
    sb $v1, 0x5A($s1)
12:
    lb $v0, 0x5B($s1)
    slt $v0, $v0, $s0
    beq $v0, $zero, 13f
     nop
    jal NumberSize
     addu $a0, $s5, $zero
    lbu $v1, 0x5B($s1)
    addu $v1, $v1, $v0
    sb $v1, 0x5B($s1)
13:
    lb $v0, 0x5A($s1)
    addu $v1, $v0, $zero
    slt $v0, $v0, $s0
    bne $v0, $zero, 15f
     nop
    bgez $s2, 14f
     addu $v0, $s2, $zero
    subu $v0, $zero, $v0
14:
    subu $v0, $v1, $v0
    sb $v0, 0x5A($s1)
15:
    lb $v0, 0x5B($s1)
    addu $v1, $v0, $zero
    slt $v0, $v0, $s0
    bne $v0, $zero, 17f
     nop
    bgez $s5, 16f
     addu $v0, $s5, $zero
    subu $v0, $zero, $v0
16:
    subu $v0, $v1, $v0
    sb $v0, 0x5B($s1)
17:
    jal NumberSize
     addu $a0, $s6, $zero
    addu $a0, $s3, $zero
    jal NumberSize
     addu $s0, $v0, $zero
    addu $v1, $v0, $zero
    slt $v0, $v1, $s0
    beql $v0, $zero, 18f
     sb $v1, 0x426($s4)
    sb $s0, 0x426($s4)
18:
    lw $v0, 0x10($sp)
    mult $v0, $v0
    lw $v0, 0x18($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t2
    mflo $t3
    sw $t2, 0x80($sp)
    sw $t3, 0x84($sp)
    addu $a1, $a1, $t3
    sltu $v0, $a1, $t3
    addu $a0, $a0, $t2
    jal SquareRootLong
     addu $a0, $a0, $v0
    sw $v0, 0x4C($s1)
    lw $a2, 0x28($sp)
    sra $a2, $a2, 8
    mult $s6, $a2
    mflo $t0
    sra $v0, $v0, 8
    nop
    div $zero, $t0, $v0
    bne $v0, $zero, 19f
     nop
    break 7
19:
    li $at, -0x1
    bne $v0, $at, 20f
     lui $at, 0x8000                      # 0x80000000
    bne $t0, $at, 20f
     nop
    break 6
20:
    mflo $t0
    lw $v1, 0x20($sp)
    sra $v1, $v1, 8
    mult $s3, $v1
    mflo $a1
    nop
    nop
    div $zero, $a1, $v0
    bne $v0, $zero, 21f
     nop
    break 7
21:
    li $at, -0x1
    bne $v0, $at, 22f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 22f
     nop
    break 6
22:
    mflo $a1
    subu $a3, $zero, $s6
    nop
    mult $a3, $v1
    mflo $a3
    lw $a0, 0x10($sp)
    addu $v1, $t0, $a1
    sll $v0, $v1, 16
    addu $a0, $a0, $v0
    sw $a0, 0x10($sp)
    lw $v0, 0x4C($s1)
    sra $v0, $v0, 8
    div $zero, $a3, $v0
    bne $v0, $zero, 23f
     nop
    break 7
23:
    li $at, -0x1
    bne $v0, $at, 24f
     lui $at, 0x8000                      # 0x80000000
    bne $a3, $at, 24f
     nop
    break 6
24:
    mflo $a3
    nop
    nop
    mult $s3, $a2
    mflo $a2
    nop
    nop
    div $zero, $a2, $v0
    bne $v0, $zero, 25f
     nop
    break 7
25:
    li $at, -0x1
    bne $v0, $at, 26f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 26f
     nop
    break 6
26:
    mflo $a2
    lw $a1, 0x18($sp)
    addu $v1, $a3, $a2
    sll $v0, $v1, 16
    addu $a1, $a1, $v0
    sw $a1, 0x18($sp)
    jal TownObstacleFind
     lh $a2, 0x3FE($s4)
    beq $v0, $zero, 28f
     nop
    lh $a1, 0x3FE($s4)
    addiu $a0, $sp, 0x10
    jal TownObstaclePush
     addu $a2, $v0, $zero
    lw $a0, 0x10($sp)
    jal LengthFlat
     lw $a1, 0x18($sp)
    j 28f
     sw $v0, 0x4C($s1)
27:
    li $v0, 0x8
    sb $v0, 0x5A($s1)
    sb $v0, 0x5B($s1)
    sb $zero, 0x400($s4)
28:
    lw $v0, 0x10($sp)
    mult $v0, $v0
    lw $v0, 0x18($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t2
    mflo $t3
    sw $t2, 0x80($sp)
    sw $t3, 0x84($sp)
    addu $a1, $a1, $t3
    sltu $v0, $a1, $t3
    addu $a0, $a0, $t2
    jal SquareRootLong
     addu $a0, $a0, $v0
    lui $v1, 0xFFDC                      # 0xFFDC0000
    addu $v0, $v0, $v1
    lui $v1, 0x64                        # 0x00640000
    sltu $v1, $v1, $v0
    beq $v1, $zero, 38f
     sll $v0, $s7, 24
    beq $v0, $zero, 33f
     addiu $s0, $sp, 0x20
    addu $a0, $s0, $zero
    addiu $a1, $s1, 0x34
    jal memcpy
     li $a2, 0xC
    addiu $a0, $sp, 0x10
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x10($sp)
    mult $v0, $v0
    lw $v0, 0x18($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t2
    mflo $t3
    sw $t2, 0x80($sp)
    sw $t3, 0x84($sp)
    addu $a1, $a1, $t3
    sltu $v0, $a1, $t3
    addu $a0, $a0, $t2
    jal SquareRootLong
     addu $a0, $a0, $v0
    sw $v0, 0x4C($s1)
    lw $v1, 0x28($sp)
    sra $v1, $v1, 8
    mult $s6, $v1
    mflo $v1
    sra $v0, $v0, 8
    nop
    div $zero, $v1, $v0
    bne $v0, $zero, 29f
     nop
    break 7
29:
    li $at, -0x1
    bne $v0, $at, 30f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 30f
     nop
    break 6
30:
    mflo $v1
    lw $v0, 0x20($sp)
    subu $a0, $zero, $s6
    sra $v0, $v0, 8
    mult $a0, $v0
    mflo $a0
    lw $v0, 0x10($sp)
    sll $v1, $v1, 16
    addu $v0, $v0, $v1
    sw $v0, 0x10($sp)
    lw $v0, 0x4C($s1)
    sra $v0, $v0, 8
    div $zero, $a0, $v0
    bne $v0, $zero, 31f
     nop
    break 7
31:
    li $at, -0x1
    bne $v0, $at, 32f
     lui $at, 0x8000                      # 0x80000000
    bne $a0, $at, 32f
     nop
    break 6
32:
    mflo $v1
    lw $v0, 0x18($sp)
    sll $v1, $v1, 16
    addu $v0, $v0, $v1
    j 34f
     sw $v0, 0x18($sp)
33:
    addiu $a0, $sp, 0x10
    addiu $a1, $s1, 0x34
    jal memcpy
     li $a2, 0xC
34:
    lw $a0, 0x10($sp)
    jal DirectionOfLine
     lw $a1, 0x18($sp)
    lw $a1, 0x4C($s1)
    addu $a0, $v0, $zero
    lui $v1, 0xFFDC                      # 0xFFDC0000
    lui $v0, 0x64                        # 0x00640000
    addu $v1, $a1, $v1
    sltu $v0, $v0, $v1
    beq $v0, $zero, 38f
     sh $a0, 0x48($s1)
    lui $v0, 0x88                        # 0x00880000
    slt $v0, $v0, $a1
    beq $v0, $zero, 35f
     lui $s0, 0xFFDA                      # 0xFFDA0000
    lui $s0, 0xFF7A                      # 0xFF7A0000
35:
    sll $a0, $a0, 16
    jal Sine
     sra $a0, $a0, 16
    sra $s0, $s0, 8
    mult $v0, $s0
    mflo $v0
    nop
    nop
    bltzl $v0, 36f
     addiu $v0, $v0, 0x1FFF
36:
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x10($sp)
    jal Cosine
     lh $a0, 0x48($s1)
    mult $v0, $s0
    mflo $v0
    nop
    nop
    bltzl $v0, 37f
     addiu $v0, $v0, 0x1FFF
37:
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x18($sp)
38:
    lw $v0, 0x41C($s4)
    blez $v0, 41f
     addu $s0, $zero, $zero
39:
    lw $a0, 0x10($sp)
    lw $a1, 0x18($sp)
    jal TownPersonFind
     addu $a2, $s0, $zero
    beq $v0, $zero, 40f
     addu $a0, $s1, $zero
    addiu $a1, $sp, 0x10
    jal TownPersonPush
     addu $a2, $v0, $zero
    lw $a0, 0x10($sp)
    lw $a1, 0x18($sp)
    jal TownObstacleFind
     lh $a2, 0x3FE($s4)
    beq $v0, $zero, 40f
     addiu $a0, $sp, 0x10
    lh $a1, 0x3FE($s4)
    jal TownObstaclePush
     addu $a2, $v0, $zero
    lw $a0, 0x10($sp)
    jal LengthFlat
     lw $a1, 0x18($sp)
    sw $v0, 0x4C($s1)
40:
    lw $v0, 0x41C($s4)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 39b
     nop
41:
    addiu $a0, $s1, 0x34
    addiu $a1, $sp, 0x10
    jal memcpy
     li $a2, 0xC
    lw $a0, 0x10($sp)
    jal DirectionOfLine
     lw $a1, 0x18($sp)
    sh $v0, 0x48($s1)
    lw $v0, 0x10($sp)
    mult $v0, $v0
    lw $v0, 0x18($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t2
    mflo $t3
    sw $t2, 0x80($sp)
    sw $t3, 0x84($sp)
    addu $a1, $a1, $t3
    sltu $v0, $a1, $t3
    addu $a0, $a0, $t2
    jal SquareRootLong
     addu $a0, $a0, $v0
    lh $a0, 0x46($s1)
    lh $v1, 0x44($s1)
    beq $a0, $v1, 47f
     sw $v0, 0x4C($s1)
    jal NumberSize
     subu $a0, $a0, $v1
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x1001
    bne $v0, $zero, 43f
     nop
    lh $v1, 0x46($s1)
    lh $v0, 0x44($s1)
    addu $a0, $v0, $zero
    slt $v0, $v0, $v1
    beq $v0, $zero, 42f
     addu $a1, $v1, $zero
    addiu $v0, $a0, 0x2000
    j 43f
     sh $v0, 0x44($s1)
42:
    addiu $v0, $a1, 0x2000
    sh $v0, 0x46($s1)
43:
    lh $v1, 0x46($s1)
    lh $v0, 0x44($s1)
    subu $a0, $v1, $v0
    slt $v0, $v0, $v1
    xori $v0, $v0, 0x1
    subu $v0, $zero, $v0
    jal NumberSize
     ori $s0, $v0, 0x1
    addu $v1, $v0, $zero
    sll $v0, $v1, 16
    sra $a0, $v0, 16
    slti $v0, $a0, 0xAAB
    bne $v0, $zero, 44f
     slti $v0, $a0, 0x1A1
    lhu $v0, 0x44($s1)
    addiu $v0, $v0, 0x1000
    sh $v0, 0x44($s1)
    li $v0, 0x1
    sb $v0, 0x400($s4)
    j 46f
     sb $v0, 0x404($s4)
44:
    bne $v0, $zero, 45f
     addu $v0, $s0, $zero
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    lhu $a0, 0x44($s1)
    addu $v1, $v1, $v0
    sll $v1, $v1, 5
    addu $a0, $a0, $v1
    j 46f
     sh $a0, 0x44($s1)
45:
    nop
    mult $v1, $s0
    mflo $v1
    lhu $v0, 0x44($s1)
    addu $v0, $v0, $v1
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x44($s1)
    sh $v0, 0x46($s1)
46:
    lhu $a1, 0x44($s1)
    addu $a0, $s1, $zero
    jal TurnY
     andi $a1, $a1, 0x1FFF
47:
    lhu $a1, 0x48($s1)
    addiu $s0, $s1, 0x20
    jal TurnY
     addu $a0, $s0, $zero
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    addiu $s0, $sp, 0x30
    jal XformJoin
     addu $a2, $s0, $zero
    lw $v0, 0x34($s1)
    addiu $a0, $s4, 0x3B0
    sw $v0, 0x3EC($s4)
    lw $v0, 0x3C($s1)
    addu $a1, $s0, $zero
    li $a2, 0x20
    jal memcpy
     sw $v0, 0x3F0($s4)
    addiu $a0, $s4, 0x3D0
    addiu $a1, $sp, 0x44
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x4C($s1)
    sw $v0, 0x3F8($s4)
    lhu $v0, 0x48($s1)
    sh $v0, 0x3F4($s4)
    lhu $v0, 0x44($s1)
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x3FC($s4)
    lw $v1, 0x4C($s1)
    lhu $a0, 0x3F4($s4)
    lui $v0, 0x58                        # 0x00580000
    slt $v0, $v0, $v1
    beq $v0, $zero, 48f
     li $v1, 0xB00
    j 49f
     li $a1, 0x1500
48:
    li $v1, 0xD50
    li $a1, 0x12B0
49:
    sll $v0, $a0, 16
    sra $a0, $v0, 16
    slt $v0, $v1, $a0
    slti $v1, $a0, 0x1000
    and $v0, $v0, $v1
    bnel $v0, $zero, 50f
     addu $a0, $zero, $zero
    slti $v0, $a0, 0x1001
    xori $v0, $v0, 0x1
    slt $v1, $a0, $a1
    and $v0, $v0, $v1
    beq $v0, $zero, 52f
     addu $a0, $zero, $zero
50:
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    lw $v0, 0x34($s1)
    blez $v0, 51f
     li $a0, 0x2
    li $a0, 0x1
51:
    jal TownEntrySet
     nop
    lui $a0, %hi(TownWalkAway)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownWalkAway)
52:
    lbu $v0, 0x424($s4)
    beq $v0, $zero, 54f
     nop
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 54f
     nop
    lbu $v1, 0x425($s4)
    sltiu $v0, $v1, 0xA
    beq $v0, $zero, 54f
     sltiu $v0, $v1, 0x6
    beq $v0, $zero, 53f
     li $v0, 0x4
    lui $a0, %hi(TownWalkToDoor)
    addiu $a0, $a0, %lo(TownWalkToDoor)
    jal TaskRunStep
     sb $v0, 0x400($s4)
    j 56f
     nop
53:
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    lui $a0, %hi(TownWalkToPlace)
    j 55f
     addiu $a0, $a0, %lo(TownWalkToPlace)
54:
    lbu $v0, 0x404($s4)
    bne $v0, $zero, 56f
     sb $zero, 0x424($s4)
    jal TownTalkBegins
     addu $a0, $s1, $zero
    addu $v1, $v0, $zero
    andi $v0, $v1, 0xFF
    beq $v0, $zero, 56f
     addiu $v0, $v1, -0x1
    sb $v0, 0x42B($s4)
    lui $a0, %hi(TownTalkRun)
    addiu $a0, $a0, %lo(TownTalkRun)
55:
    jal TaskSetStep
     nop
56:
    lw $ra, 0xAC($sp)
    lw $fp, 0xA8($sp)
    lw $s7, 0xA4($sp)
    lw $s6, 0xA0($sp)
    lw $s5, 0x9C($sp)
    lw $s4, 0x98($sp)
    lw $s3, 0x94($sp)
    lw $s2, 0x90($sp)
    lw $s1, 0x8C($sp)
    lw $s0, 0x88($sp)
    jr $ra
     addiu $sp, $sp, 0xB0

# @routine 80017FE8 TownWalkToDoor
# WHAT IT DOES: Turns the walker to the door he goes in at.
# HOW: Faces him along the line to the door, keeps its length, and starts the fade.
# Entry: the task's work. Exit: nothing.
.section .text.TownWalkToDoor, "ax", @progbits
.globl TownWalkToDoor
TownWalkToDoor:
    addiu $sp, $sp, -0x58
    sw $s0, 0x40($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s2, 0x48($sp)
    jal SceneMemory
     sw $s1, 0x44($sp)
    addu $s3, $v0, $zero
    lbu $v0, 0x425($s3)
    lw $a0, 0x34($s0)
    sll $v0, $v0, 2
    lui $s1, %hi(town_door_places)
    addu $s1, $s1, $v0
    lh $s1, %lo(town_door_places)($s1)
    lui $s2, %hi(town_door_places+0x2)
    addu $s2, $s2, $v0
    lh $s2, %lo(town_door_places+0x2)($s2)
    lw $a1, 0x3C($s0)
    sll $s1, $s1, 16
    sll $s2, $s2, 16
    addu $a2, $s1, $zero
    jal DirectionBetween
     addu $a3, $s2, $zero
    addu $v1, $v0, $zero
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x1000
    sh $v1, 0x46($s0)
    beq $v0, $zero, 1f
     sh $v1, 0x44($s0)
    j 2f
     addiu $v0, $v1, 0x1000
1:
    addiu $v0, $v1, -0x1000
2:
    sh $v0, 0x44($s0)
    lw $v0, 0x34($s0)
    subu $s1, $s1, $v0
    mult $s1, $s1
    lw $v0, 0x3C($s0)
    mfhi $a0
    mflo $a1
    subu $s2, $s2, $v0
    nop
    mult $s2, $s2
    mfhi $t0
    mflo $t1
    sw $t0, 0x38($sp)
    sw $t1, 0x3C($sp)
    lhu $v0, 0x44($s0)
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x44($s0)
    sh $v0, 0x46($s0)
    lw $t0, 0x38($sp)
    lw $t1, 0x3C($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    addu $a0, $zero, $zero
    li $a1, 0xFF
    li $a2, 0x10
    jal ViewFade
     sw $v0, 0x54($s0)
    lhu $a1, 0x44($s0)
    lhu $v0, 0x48($s0)
    addu $a0, $s0, $zero
    subu $a1, $a1, $v0
    jal TurnY
     andi $a1, $a1, 0xFFFF
    addu $a0, $s0, $zero
    addiu $a1, $a0, 0x20
    jal XformJoin
     addiu $a2, $sp, 0x10
    addiu $a0, $s3, 0x3B0
    addiu $a1, $sp, 0x10
    jal memcpy
     li $a2, 0x20
    lui $a0, %hi(TownWalkThroughDoor)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownWalkThroughDoor)
    lw $ra, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80018148 TownWalkThroughDoor
# WHAT IT DOES: Walks the walker in at the door while the screen darkens.
# HOW: A 32nd of the way each frame; when it is dark, notes the door.
# Entry: the task's work. Exit: the door, for the scene behind it.
.section .text.TownWalkThroughDoor, "ax", @progbits
.globl TownWalkThroughDoor
TownWalkThroughDoor:
    addiu $sp, $sp, -0x48
    sw $s2, 0x38($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s1, 0x34($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    lw $s0, 0x54($s2)
    bgez $s0, 1f
     addu $s3, $v0, $zero
    addiu $s0, $s0, 0x1F
1:
    lh $a0, 0x44($s2)
    jal Sine
     sra $s0, $s0, 9
    nop
    mult $v0, $s0
    mflo $v0
    nop
    nop
    bltzl $v0, 2f
     addiu $v0, $v0, 0x1FFF
2:
    lh $a0, 0x44($s2)
    lw $v1, 0x34($s2)
    sra $v0, $v0, 13
    sll $v0, $v0, 4
    addu $v1, $v1, $v0
    jal Cosine
     sw $v1, 0x34($s2)
    nop
    mult $v0, $s0
    mflo $v0
    nop
    nop
    bltzl $v0, 3f
     addiu $v0, $v0, 0x1FFF
3:
    lw $a0, 0x34($s2)
    lw $a1, 0x3C($s2)
    sra $v0, $v0, 13
    sll $v0, $v0, 4
    addu $a1, $a1, $v0
    jal DirectionOfLine
     sw $a1, 0x3C($s2)
    addiu $s1, $s2, 0x20
    addu $a0, $s1, $zero
    addu $s0, $v0, $zero
    jal TurnY
     andi $a1, $s0, 0xFFFF
    lhu $a1, 0x44($s2)
    addu $a0, $s2, $zero
    subu $a1, $a1, $s0
    jal TurnY
     andi $a1, $a1, 0xFFFF
    addu $a0, $s2, $zero
    addu $a1, $s1, $zero
    jal XformJoin
     addiu $a2, $sp, 0x10
    addiu $a0, $s3, 0x3B0
    addiu $a1, $sp, 0x10
    jal memcpy
     li $a2, 0x20
    lw $v0, 0x34($s2)
    sw $v0, 0x3EC($s3)
    lw $v0, 0x3C($s2)
    addu $a0, $zero, $zero
    jal ViewFadeLeft
     sw $v0, 0x3F0($s3)
    bne $v0, $zero, 4f
     nop
    lbu $v0, 0x425($s3)
    lui $at, %hi(town_house)
    sb $v0, %lo(town_house)($at)
    lbu $v0, 0x425($s3)
    lui $a0, %hi(TownWalkIndoors)
    addiu $a0, $a0, %lo(TownWalkIndoors)
    addiu $v0, $v0, 0x1
    jal TaskSetStep
     sb $v0, 0x427($s3)
4:
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8001829C TownWalkToPlace
# WHAT IT DOES: Leaves for one of the places without a door to walk in at.
# HOW: Waits until the screen is dark and notes the place.
# Entry: the task's work. Exit: the place, for the scene behind it.
.section .text.TownWalkToPlace, "ax", @progbits
.globl TownWalkToPlace
TownWalkToPlace:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $a0, $zero, $zero
    jal ViewFadeLeft
     addu $s0, $v0, $zero
    bne $v0, $zero, 1f
     nop
    lbu $v0, 0x425($s0)
    lui $at, %hi(town_house)
    sb $v0, %lo(town_house)($at)
    lbu $v0, 0x425($s0)
    lui $a0, %hi(TownWalkIndoors)
    addiu $a0, $a0, %lo(TownWalkIndoors)
    addiu $v0, $v0, 0x1
    jal TaskSetStep
     sb $v0, 0x427($s0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800182F4 TownWalkIndoors
# WHAT IT DOES: Nothing: the walker has gone in and the town is about to end.
# HOW: Empty.
# Entry: the task's work. Exit: nothing.
.section .text.TownWalkIndoors, "ax", @progbits
.globl TownWalkIndoors
TownWalkIndoors:
    jr $ra
     nop

# @routine 800182FC TownWalkAtDoor
# WHAT IT DOES: Puts the walker at the door he comes out of.
# HOW: Takes its place from the table and turns him away from the town's middle.
# Entry: the task's work. Exit: nothing.
.section .text.TownWalkAtDoor, "ax", @progbits
.globl TownWalkAtDoor
TownWalkAtDoor:
    addiu $sp, $sp, -0x38
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    addiu $s3, $s0, 0x20
    addu $a0, $s3, $zero
    lui $s2, %hi(identity_matrix)
    addiu $s2, $s2, %lo(identity_matrix)
    addu $a1, $s2, $zero
    li $a2, 0x20
    jal memcpy
     addu $s1, $v0, $zero
    addu $a0, $s0, $zero
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0x20
    lbu $v0, 0x425($s1)
    sll $v0, $v0, 2
    lui $at, %hi(town_door_places)
    addu $at, $at, $v0
    lh $v0, %lo(town_door_places)($at)
    sw $v0, 0x34($s0)
    lbu $v0, 0x425($s1)
    sll $v0, $v0, 2
    lui $at, %hi(town_door_places+0x2)
    addu $at, $at, $v0
    lh $v0, %lo(town_door_places+0x2)($at)
    sw $v0, 0x3C($s0)
    lw $v0, 0x34($s0)
    lw $a1, 0x3C($s0)
    sll $v0, $v0, 16
    sw $v0, 0x34($s0)
    lw $a0, 0x34($s0)
    sll $a1, $a1, 16
    jal DirectionOfLine
     sw $a1, 0x3C($s0)
    lw $v1, 0x34($s0)
    mult $v1, $v1
    lw $v1, 0x3C($s0)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v1, $v1
    mfhi $t0
    mflo $t1
    sw $t0, 0x18($sp)
    sw $t1, 0x1C($sp)
    sh $v0, 0x48($s0)
    lw $t0, 0x18($sp)
    lw $t1, 0x1C($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    lw $v1, 0x34($s0)
    sw $v0, 0x4C($s0)
    sh $zero, 0x46($s0)
    sh $zero, 0x44($s0)
    sw $v1, 0x3EC($s1)
    lw $v0, 0x3C($s0)
    sw $v0, 0x3F0($s1)
    lhu $v0, 0x48($s0)
    sh $v0, 0x3F4($s1)
    lw $v0, 0x4C($s0)
    sw $v0, 0x3F8($s1)
    lhu $v0, 0x44($s0)
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x3FC($s1)
    lhu $a1, 0x48($s0)
    addu $a0, $s3, $zero
    li $v0, 0x8
    sh $zero, 0x50($s0)
    sb $v0, 0x5B($s0)
    jal TurnY
     sb $v0, 0x5A($s0)
    lhu $a1, 0x44($s0)
    jal TurnY
     addu $a0, $s0, $zero
    lui $a0, %hi(TownWalkOutOfDoor)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownWalkOutOfDoor)
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80018474 TownWalkOutOfDoor
# WHAT IT DOES: Walks the walker out of a door.
# HOW: Two units a frame towards the town's middle until he is on the ring.
# Entry: the task's work. Exit: nothing.
.section .text.TownWalkOutOfDoor, "ax", @progbits
.globl TownWalkOutOfDoor
TownWalkOutOfDoor:
    addiu $sp, $sp, -0x48
    sw $s0, 0x38($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x40($sp)
    jal SceneMemory
     sw $s1, 0x3C($sp)
    lh $a0, 0x48($s0)
    jal Sine
     addu $s1, $v0, $zero
    lw $v1, 0x34($s0)
    lh $a0, 0x48($s0)
    sll $v0, $v0, 4
    addu $v1, $v1, $v0
    jal Cosine
     sw $v1, 0x34($s0)
    addu $a0, $s0, $zero
    addiu $a1, $s0, 0x20
    lw $v1, 0x3C($s0)
    addiu $a2, $sp, 0x10
    sll $v0, $v0, 4
    addu $v1, $v1, $v0
    jal XformJoin
     sw $v1, 0x3C($s0)
    lw $v0, 0x34($s0)
    addiu $a0, $s1, 0x3B0
    sw $v0, 0x3EC($s1)
    lw $v0, 0x3C($s0)
    addiu $a1, $sp, 0x10
    li $a2, 0x20
    jal memcpy
     sw $v0, 0x3F0($s1)
    lhu $v0, 0x48($s0)
    sh $v0, 0x3F4($s1)
    lw $v0, 0x4C($s0)
    sw $v0, 0x3F8($s1)
    lhu $v0, 0x44($s0)
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x3FC($s1)
    lw $v0, 0x34($s0)
    mult $v0, $v0
    lw $v0, 0x3C($s0)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t0
    mflo $t1
    sw $t0, 0x30($sp)
    sw $t1, 0x34($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    lui $v1, 0x88                        # 0x00880000
    slt $v1, $v1, $v0
    bne $v1, $zero, 1f
     nop
    lui $a0, %hi(TownWalkUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownWalkUpdate)
1:
    lw $ra, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80018580 TownWalkIntoTown
# WHAT IT DOES: Walks the walker into the town from one of its ends.
# HOW: Three units a frame round the middle until he is past the houses at that end; then the stick has him.
# Entry: the task's work. Exit: nothing.
.section .text.TownWalkIntoTown, "ax", @progbits
.globl TownWalkIntoTown
TownWalkIntoTown:
    addiu $sp, $sp, -0x70
    sw $s1, 0x64($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x6C($sp)
    sw $s2, 0x68($sp)
    jal SceneMemory
     sw $s0, 0x60($sp)
    addiu $a0, $sp, 0x30
    addiu $a1, $s1, 0x34
    li $a2, 0xC
    jal memcpy
     addu $s2, $v0, $zero
    jal TownEntryGet
     nop
    andi $v0, $v0, 0xFF
    li $v1, 0x1
    bne $v0, $v1, 1f
     li $a2, -0x3
    li $a2, 0x3
1:
    lw $v1, 0x38($sp)
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sra $v1, $v1, 8
    mult $a2, $v1
    mflo $v1
    lw $v0, 0x4C($s1)
    sra $v0, $v0, 8
    div $zero, $v1, $v0
    bne $v0, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $v0, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 3f
     nop
    break 6
3:
    mflo $v1
    lw $v0, 0x34($s1)
    sll $v1, $v1, 16
    addu $v0, $v0, $v1
    sw $v0, 0x34($s1)
    lw $v0, 0x30($sp)
    subu $a2, $zero, $a2
    sra $v0, $v0, 8
    mult $a2, $v0
    mflo $a2
    lw $v0, 0x4C($s1)
    sra $v0, $v0, 8
    div $zero, $a2, $v0
    bne $v0, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $v0, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 5f
     nop
    break 6
5:
    mflo $a2
    lw $a1, 0x3C($s1)
    lw $a0, 0x34($s1)
    sll $a2, $a2, 16
    addu $a1, $a1, $a2
    jal DirectionOfLine
     sw $a1, 0x3C($s1)
    lw $v1, 0x34($s1)
    mult $v1, $v1
    lw $v1, 0x3C($s1)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v1, $v1
    mfhi $t0
    mflo $t1
    sw $t0, 0x58($sp)
    sw $t1, 0x5C($sp)
    sh $v0, 0x48($s1)
    lw $t0, 0x58($sp)
    lw $t1, 0x5C($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    lhu $a1, 0x48($s1)
    addiu $s0, $s1, 0x20
    addu $a0, $s0, $zero
    jal TurnY
     sw $v0, 0x4C($s1)
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    jal XformJoin
     addiu $a2, $sp, 0x10
    lw $v0, 0x34($s1)
    addiu $a0, $s2, 0x3B0
    sw $v0, 0x3EC($s2)
    lw $v0, 0x3C($s1)
    addiu $a1, $sp, 0x10
    li $a2, 0x20
    jal memcpy
     sw $v0, 0x3F0($s2)
    lhu $v0, 0x48($s1)
    sh $v0, 0x3F4($s2)
    lw $v0, 0x4C($s1)
    sw $v0, 0x3F8($s2)
    lhu $v0, 0x44($s1)
    andi $v0, $v0, 0x1FFF
    jal TownEntryGet
     sh $v0, 0x3FC($s2)
    andi $v0, $v0, 0xFF
    li $v1, 0x2
    bne $v0, $v1, 6f
     nop
    lh $v0, 0x48($s1)
    slti $v0, $v0, 0x8D1
    beq $v0, $zero, 8f
     nop
    j 7f
     nop
6:
    lh $v0, 0x48($s1)
    slti $v0, $v0, 0x1730
    bne $v0, $zero, 8f
     nop
7:
    lui $a0, %hi(TownWalkUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownWalkUpdate)
8:
    lw $ra, 0x6C($sp)
    lw $s2, 0x68($sp)
    lw $s1, 0x64($sp)
    lw $s0, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80018798 TownWalkAway
# WHAT IT DOES: Leaves the town by one of its ends.
# HOW: Waits until the screen is dark and marks the leaving.
# Entry: the task's work. Exit: nothing.
.section .text.TownWalkAway, "ax", @progbits
.globl TownWalkAway
TownWalkAway:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $a0, $zero, $zero
    jal ViewFadeLeft
     addu $s0, $v0, $zero
    bne $v0, $zero, 1f
     li $v0, 0xFF
    lui $a0, %hi(TownWalkGone)
    addiu $a0, $a0, %lo(TownWalkGone)
    jal TaskRunStep
     sb $v0, 0x427($s0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800187DC TownWalkGone
# WHAT IT DOES: Nothing: the walker has left and the town is about to end.
# HOW: Empty.
# Entry: the task's work. Exit: nothing.
.section .text.TownWalkGone, "ax", @progbits
.globl TownWalkGone
TownWalkGone:
    jr $ra
     nop

# @routine 800187E4 NumberSize
# WHAT IT DOES: Gives a number without its sign.
# HOW: Turns a negative one round.
# Entry: the number. Exit: its size.
.section .text.NumberSize, "ax", @progbits
.globl NumberSize
NumberSize:
    addu $v0, $a0, $zero
    bltzl $v0, 1f
     subu $v0, $zero, $v0
1:
    jr $ra
     nop
