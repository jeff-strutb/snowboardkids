# The shot that does something else each time: it looks for riders as it flies,
# and one it meets gets what one of five other shots would have done, drawn by
# lot. Course 11's own code throws it.

.set noreorder
.set noat
.set nomacro

# @routine 80054CCC RandomShotBegin
# WHAT IT DOES: Begins the random shot.
# HOW: Has its pictures loaded and goes on at once.
# Entry: the shot. Exit: nothing.
.section .text.RandomShotBegin, "ax", @progbits
.globl RandomShotBegin
RandomShotBegin:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal EffectPicturesLoad
     addu $s0, $a0, $zero
    lui $a0, %hi(RandomShotEnd)
    addiu $a0, $a0, %lo(RandomShotEnd)
    jal TaskSetEnd
     sw $v0, 0x20($s0)
    lui $a0, %hi(RandomShotSetUp)
    jal TaskRunStep
     addiu $a0, $a0, %lo(RandomShotSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80054D0C RandomShotSetUp
# WHAT IT DOES: Sets the random shot up once its pictures are there.
# HOW: Takes picture 105 and clears its counts.
# Entry: the shot. Exit: nothing.
.section .text.RandomShotSetUp, "ax", @progbits
.globl RandomShotSetUp
RandomShotSetUp:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $a0, $s0, $zero
    lw $a1, 0x20($s0)
    addu $s1, $v0, $zero
    jal WorldPictureSetFrame
     li $a2, 0x69
    lw $v0, 0x44($s1)
    lhu $v1, 0x42($s0)
    lui $a0, %hi(RandomShotLaunch)
    addiu $a0, $a0, %lo(RandomShotLaunch)
    sb $zero, 0x4E($s0)
    sh $zero, 0x46($s0)
    sw $v0, 0x0($s0)
    jal TaskRunStep
     sh $v1, 0x4C($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80054D70 RandomShotTryHit
# WHAT IT DOES: Looks whether the random shot has met a rider and does one of five things to him.
# HOW: Draws a number from 0 to 4. The first also takes up to three times 100 coins from him and lets them fall. The thrower shouts.
# Entry: the shot. Exit: nothing; ended is counted up on a hit.
# @table 8009E980 RandomShotTryHit_table
.section .text.RandomShotTryHit, "ax", @progbits
.globl RandomShotTryHit
RandomShotTryHit:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    jal RandomNext
     addu $s3, $v0, $zero
    andi $v0, $v0, 0xFF
    lui $v1, 0xCCCC                      # 0xCCCCCCCD
    ori $v1, $v1, 0xCCCD
    multu $v0, $v1
    mfhi $a3
    srl $a0, $a3, 2
    sll $v1, $a0, 2
    addu $v1, $v1, $a0
    subu $v0, $v0, $v1
    andi $v1, $v0, 0xFF
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 9f
     sll $v0, $v1, 2
    lui $at, %hi(RandomShotTryHit_table)
    addu $at, $at, $v0
    lw $v0, %lo(RandomShotTryHit_table)($at)
    jr $v0
     nop
1:
    lh $a1, 0x42($s1)
    addiu $a0, $s1, 0x4
    jal TouchFindHit
     lui $a2, 0x8                         # 0x00080000
    addu $s0, $v0, $zero
    beq $s0, $zero, 9f
     nop
    jal HitAskByScatterShot
     addu $a0, $s0, $zero
    addu $s2, $zero, $zero
2:
    lw $v0, 0xB6C($s0)
    slti $v0, $v0, 0x64
    bnel $v0, $zero, 3f
     addiu $s2, $s2, 0x1
    lhu $a1, 0xB94($s0)
    addiu $a0, $s0, 0x434
    jal DroppedCoinMake
     addiu $a2, $s0, 0x44C
    addu $a0, $s0, $zero
    jal PurseAddCoins
     li $a1, -0x64
    addiu $s2, $s2, 0x1
3:
    slti $v0, $s2, 0x3
    beq $v0, $zero, 8f
     nop
    j 2b
     nop
4:
    lh $a1, 0x42($s1)
    addiu $a0, $s1, 0x4
    jal TouchFindHit
     lui $a2, 0x8                         # 0x00080000
    addu $s0, $v0, $zero
    beq $s0, $zero, 9f
     nop
    jal HitAskByShotSecond
     addu $a0, $s0, $zero
    j 8f
     nop
5:
    lh $a1, 0x42($s1)
    addiu $a0, $s1, 0x4
    jal TouchFindHit
     lui $a2, 0x8                         # 0x00080000
    addu $s0, $v0, $zero
    beq $s0, $zero, 9f
     nop
    jal HitAskByCommonShot
     addu $a0, $s0, $zero
    j 8f
     nop
6:
    lh $a1, 0x42($s1)
    addiu $a0, $s1, 0x4
    jal TouchFindHit
     lui $a2, 0x8                         # 0x00080000
    addu $s0, $v0, $zero
    beq $s0, $zero, 9f
     nop
    jal HitAskByShotFifth
     addu $a0, $s0, $zero
    j 8f
     nop
7:
    lh $a1, 0x42($s1)
    addiu $a0, $s1, 0x4
    jal TouchFindHit
     lui $a2, 0x8                         # 0x00080000
    addu $s0, $v0, $zero
    beq $s0, $zero, 9f
     nop
    jal HitAskByShotFourth
     addu $a0, $s0, $zero
8:
    lbu $v0, 0x4E($s1)
    lh $v1, 0x4C($s1)
    addiu $v0, $v0, 0x1
    bltz $v1, 9f
     sb $v0, 0x4E($s1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $a0, $v0, 7
    lw $v1, 0x10($s3)
    subu $a0, $a0, $v0
    sll $a0, $a0, 3
    jal VoiceShotHit
     addu $a0, $v1, $a0
9:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28
.section .rodata.RandomShotTryHit_table, "a", @progbits
RandomShotTryHit_table:
    .word 1b
    .word 4b
    .word 5b
    .word 6b
    .word 7b

# @routine 80054F44 RandomShotLaunch
# WHAT IT DOES: Lets the random shot go.
# HOW: Two points that turn with its thrower give its place and its way. It lives 240 frames, and tries for a hit at once.
# Entry: the shot. Exit: nothing.
.section .text.RandomShotLaunch, "ax", @progbits
.globl RandomShotLaunch
RandomShotLaunch:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lui $s1, %hi(course_shot_aim_points)
    addiu $s1, $s1, %lo(course_shot_aim_points)
    addu $a0, $s1, $zero
    lh $a1, 0x42($s2)
    addiu $s3, $s2, 0x4
    addu $a2, $s3, $zero
    addu $s0, $v0, $zero
    sll $v1, $a1, 1
    addu $v1, $v1, $a1
    sll $v0, $v1, 7
    lw $a1, 0x10($s0)
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal PointThroughXform
     addiu $a1, $a1, 0x164
    lh $v0, 0x42($s2)
    addiu $a0, $s1, 0x18
    addiu $a2, $s2, 0x24
    lw $a1, 0x10($s0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal PointThroughXform
     addiu $a1, $a1, 0x164
    lw $v0, 0x4($s2)
    lw $a1, 0x24($s2)
    lw $v1, 0x8($s2)
    lw $a2, 0x28($s2)
    lw $a0, 0xC($s2)
    lw $a3, 0x2C($s2)
    lh $t0, 0x42($s2)
    subu $v0, $v0, $a1
    subu $v1, $v1, $a2
    subu $a0, $a0, $a3
    sw $v0, 0x24($s2)
    sw $v1, 0x28($s2)
    sw $a0, 0x2C($s2)
    lw $a0, 0x10($s0)
    sll $v1, $t0, 1
    addu $v1, $v1, $t0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lhu $v1, 0xB94($v0)
    lui $a0, %hi(RandomShotFly)
    addiu $a0, $a0, %lo(RandomShotFly)
    li $v0, 0xF0
    sh $v0, 0x48($s2)
    jal TaskSetStep
     sh $v1, 0x40($s2)
    jal RandomShotTryHit
     addu $a0, $s2, $zero
    addu $a0, $s3, $zero
    jal SoundAt
     li $a1, 0x23
    lb $v0, 0x4E($s2)
    beq $v0, $zero, 1f
     addu $s0, $zero, $zero
    jal ShotEndPuffMake
     addu $a0, $s3, $zero
    addu $a0, $s3, $zero
    jal SoundAt
     li $a1, 0x11
    jal TaskEnd
     addu $s0, $zero, $zero
1:
    addu $a0, $s0, $zero
2:
    jal WorldPictureShow
     addu $a1, $s2, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     addu $a0, $s0, $zero
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800550B4 RandomShotFly
# WHAT IT DOES: Flies the random shot after the rider ahead of it.
# HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
# Entry: the shot. Exit: nothing.
.section .text.RandomShotFly, "ax", @progbits
.globl RandomShotFly
RandomShotFly:
    addiu $sp, $sp, -0x98
    sw $s2, 0x88($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x94($sp)
    sw $s4, 0x90($sp)
    sw $s3, 0x8C($sp)
    sw $s1, 0x84($sp)
    jal SceneMemory
     sw $s0, 0x80($sp)
    addu $s4, $v0, $zero
    lbu $v0, 0x76($s4)
    bne $v0, $zero, 10f
     addiu $s1, $s2, 0x4
    addu $a0, $s1, $zero
    addiu $s0, $s2, 0x24
    addu $a1, $s0, $zero
    jal ShotTrailMake
     li $a2, 0x6A
    addu $a0, $s0, $zero
    lw $v0, 0x28($s2)
    lui $a1, 0x1C                        # 0x001C0000
    lui $v1, 0xFFFC                      # 0xFFFC0000
    addu $v0, $v0, $v1
    jal ShotSpeedSetLength
     sw $v0, 0x28($s2)
    addiu $a0, $sp, 0x28
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0xC
    addiu $s0, $s4, 0x30
    addu $a0, $s0, $zero
    lhu $a1, 0x40($s2)
    lw $v0, 0x4($s2)
    lw $t0, 0x24($s2)
    lw $v1, 0x8($s2)
    lw $t1, 0x28($s2)
    lw $a3, 0xC($s2)
    lw $t2, 0x2C($s2)
    addu $a2, $s1, $zero
    addu $v0, $v0, $t0
    addu $v1, $v1, $t1
    addu $a3, $a3, $t2
    sw $v0, 0x4($s2)
    sw $v1, 0x8($s2)
    jal GroundCellFind
     sw $a3, 0xC($s2)
    addu $a0, $s0, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s1, $zero
    lui $a3, 0x8                         # 0x00080000
    sh $v0, 0x40($s2)
    addiu $v0, $sp, 0x18
    jal GroundWallsPush
     sw $v0, 0x10($sp)
    lw $v1, 0x18($sp)
    bne $v1, $zero, 1f
     nop
    lw $v0, 0x20($sp)
    beq $v0, $zero, 2f
     nop
1:
    lw $v0, 0x4($s2)
    addu $v0, $v0, $v1
    lw $v1, 0xC($s2)
    sw $v0, 0x4($s2)
    lbu $v0, 0x4E($s2)
    lw $a0, 0x20($sp)
    addiu $v0, $v0, 0x1
    addu $v1, $v1, $a0
    sb $v0, 0x4E($s2)
    sw $v1, 0xC($s2)
2:
    lhu $v0, 0x48($s2)
    addiu $v0, $v0, -0x1
    sh $v0, 0x48($s2)
    sll $v0, $v0, 16
    bne $v0, $zero, 3f
     addiu $a0, $s4, 0x30
    lbu $v0, 0x4E($s2)
    addiu $v0, $v0, 0x1
    sb $v0, 0x4E($s2)
3:
    lhu $a1, 0x40($s2)
    addiu $s0, $s2, 0x4
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    lw $v1, 0x8($s2)
    lui $a0, 0x10                        # 0x00100000
    addu $v0, $v0, $a0
    slt $v1, $v1, $v0
    bnel $v1, $zero, 4f
     sw $v0, 0x8($s2)
4:
    lw $v0, 0x4($s2)
    lw $v1, 0x28($sp)
    subu $v0, $v0, $v1
    sw $v0, 0x24($s2)
    lw $v0, 0x8($s2)
    lw $v1, 0x2C($sp)
    subu $v0, $v0, $v1
    sw $v0, 0x28($s2)
    lw $v0, 0xC($s2)
    lw $v1, 0x30($sp)
    addu $a0, $s2, $zero
    subu $v0, $v0, $v1
    jal RandomShotTryHit
     sw $v0, 0x2C($s2)
    lw $a0, 0x24($s2)
    jal DirectionOfLine
     lw $a1, 0x2C($s2)
    addu $a0, $s0, $zero
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    lh $a2, 0x42($s2)
    lui $a3, 0x3C0                       # 0x03C00000
    lui $v0, 0x1B                        # 0x001B0000
    jal TouchAimAtNearest
     sw $v0, 0x10($sp)
    addu $s3, $v0, $zero
    sll $v0, $s3, 16
    beq $v0, $zero, 8f
     andi $v1, $s3, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 5f
     addu $s3, $v1, $zero
    ori $s3, $v1, 0xE000
5:
    lh $v1, 0x46($s2)
    sll $v0, $s3, 16
    sra $v0, $v0, 16
    slt $v0, $v1, $v0
    beq $v0, $zero, 6f
     addu $a0, $v1, $zero
    addu $s3, $a0, $zero
6:
    sll $v0, $s3, 16
    sra $v0, $v0, 16
    subu $v1, $zero, $v1
    slt $v0, $v0, $v1
    bnel $v0, $zero, 7f
     subu $s3, $zero, $a0
7:
    addiu $s0, $sp, 0x38
    addu $a0, $s0, $zero
    addiu $s1, $s2, 0x24
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0xC
    addu $a0, $s0, $zero
    sll $a1, $s3, 16
    sra $a1, $a1, 16
    jal PointTurnY
     addu $a2, $s1, $zero
8:
    lbu $v0, 0x86($s4)
    beq $v0, $zero, 9f
     nop
    lh $v0, 0x46($s2)
    addu $v1, $v0, $zero
    slti $v0, $v0, 0x20
    beq $v0, $zero, 10f
     addiu $v0, $v1, 0x4
    j 10f
     sh $v0, 0x46($s2)
9:
    lh $v0, 0x46($s2)
    addu $v1, $v0, $zero
    slti $v0, $v0, 0xC
    beq $v0, $zero, 10f
     addiu $v0, $v1, 0x1
    sh $v0, 0x46($s2)
10:
    lb $v0, 0x4E($s2)
    beq $v0, $zero, 11f
     addiu $s0, $s2, 0x4
    jal ShotEndPuffMake
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal SoundAt
     li $a1, 0x11
    jal TaskEnd
     nop
11:
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
12:
    jal WorldPictureShow
     addu $a1, $s2, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 12b
     addu $a0, $s0, $zero
    lw $ra, 0x94($sp)
    lw $s4, 0x90($sp)
    lw $s3, 0x8C($sp)
    lw $s2, 0x88($sp)
    lw $s1, 0x84($sp)
    lw $s0, 0x80($sp)
    jr $ra
     addiu $sp, $sp, 0x98

# @routine 800553A8 RandomShotEnd
# WHAT IT DOES: Gives the random shot's pictures back when it has ended.
# HOW: Frees the block.
# Entry: the shot. Exit: nothing.
.section .text.RandomShotEnd, "ax", @progbits
.globl RandomShotEnd
RandomShotEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x20($s0)
    sw $v0, 0x20($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800553D4 RandomShotThrow
# WHAT IT DOES: Throws the random shot.
# HOW: Makes its task from the thrower's own budget and notes him.
# Entry: the thrower. Exit: the shot, or NULL when there is no room.
.section .text.RandomShotThrow, "ax", @progbits
.globl RandomShotThrow
RandomShotThrow:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a1, $s0, 0x4
    lui $a0, %hi(RandomShotBegin)
    addiu $a0, $a0, %lo(RandomShotBegin)
    andi $a1, $a1, 0xFF
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0x6E
    bnel $v0, $zero, 1f
     sh $s0, 0x42($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
