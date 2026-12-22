# The six shots a rider can hold that seek the rider ahead: they fly over the
# snow, turn a little more with every frame, and do something of their own to
# the one they meet. A rider who is guarded sends them back.

.set noreorder
.set noat
.set nomacro

# @routine 80051C80 ShotSpeedSetLength
# WHAT IT DOES: Gives a speed a set length.
# HOW: A speed that hardly goes along the ground is first made to: its two level parts are stretched to 0x20000, and one that has none goes along z.
# Entry: the speed, the length. Exit: nothing.
.section .text.ShotSpeedSetLength, "ax", @progbits
.globl ShotSpeedSetLength
ShotSpeedSetLength:
    addiu $sp, $sp, -0x40
    sw $s3, 0x34($sp)
    addu $s3, $a0, $zero
    sw $s4, 0x38($sp)
    addu $s4, $a1, $zero
    sw $ra, 0x3C($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    lw $a0, 0x0($s3)
    jal LengthFlat
     lw $a1, 0x8($s3)
    addu $v1, $v0, $zero
    lui $v0, 0x1                         # 0x0001FFFF
    ori $v0, $v0, 0xFFFF
    slt $v0, $v0, $v1
    bne $v0, $zero, 2f
     nop
    beq $v1, $zero, 1f
     lui $s2, 0x2                         # 0x00020000
    lw $v0, 0x0($s3)
    mult $v0, $s2
    addu $s1, $v1, $zero
    sra $s0, $v1, 31
    addu $a2, $s0, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    lw $a0, 0x8($s3)
    mult $a0, $s2
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $v1, 0x0($s3)
    j 2f
     sw $v1, 0x8($s3)
1:
    lui $v0, 0x2                         # 0x00020000
    sw $v0, 0x8($s3)
2:
    lw $a0, 0x0($s3)
    lw $a1, 0x4($s3)
    jal LengthOfLine
     lw $a2, 0x8($s3)
    addu $v1, $v0, $zero
    beq $v1, $zero, 3f
     addu $s1, $v1, $zero
    lw $v0, 0x0($s3)
    mult $v0, $s4
    sra $s0, $v1, 31
    addu $a2, $s0, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    lw $a0, 0x4($s3)
    mult $a0, $s4
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $v1, 0x0($s3)
    lw $a0, 0x8($s3)
    mult $a0, $s4
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $v1, 0x4($s3)
    sw $v1, 0x8($s3)
3:
    lw $ra, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80051DEC SlidingShotInit
# WHAT IT DOES: Starts the sliding shot.
# HOW: Notes who threw it and loads the sheet.
# Entry: the shot, its owner already set. Exit: nothing.
.section .text.SlidingShotInit, "ax", @progbits
.globl SlidingShotInit
SlidingShotInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v0, 0x42($s0)
    jal EffectPicturesLoad
     sh $v0, 0x4C($s0)
    lui $a0, %hi(SeekingShotEnd)
    addiu $a0, $a0, %lo(SeekingShotEnd)
    jal TaskSetEnd
     sw $v0, 0x20($s0)
    lui $a0, %hi(SlidingShotSetUp)
    jal TaskRunStep
     addiu $a0, $a0, %lo(SlidingShotSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80051E34 SlidingShotSetUp
# WHAT IT DOES: Sets the sliding shot up a frame after it was made.
# HOW: Finds its picture and its corners.
# Entry: the shot. Exit: nothing.
.section .text.SlidingShotSetUp, "ax", @progbits
.globl SlidingShotSetUp
SlidingShotSetUp:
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
     li $a2, 0x2
    lw $v0, 0x44($s1)
    lui $a0, %hi(SlidingShotLaunch)
    addiu $a0, $a0, %lo(SlidingShotLaunch)
    sb $zero, 0x4E($s0)
    sh $zero, 0x46($s0)
    jal TaskRunStep
     sw $v0, 0x0($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80051E90 SlidingShotTryHit
# WHAT IT DOES: Looks whether the sliding shot has met a rider, who then slides and loses up to 300 coins.
# HOW: Three times 100 coins fall out of him while he has as many. One who is guarded sends the shot back and is its owner from then on.
# Entry: the shot. Exit: nothing; ended is counted up on a hit.
.section .text.SlidingShotTryHit, "ax", @progbits
.globl SlidingShotTryHit
SlidingShotTryHit:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addiu $s1, $s2, 0x4
    addu $a0, $s1, $zero
    lh $a1, 0x42($s2)
    lui $a2, 0x8                         # 0x00080000
    jal TouchFindHit
     addu $s3, $v0, $zero
    addu $s0, $v0, $zero
    beq $s0, $zero, 5f
     nop
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1000
    bne $v0, $zero, 4f
     addu $a0, $s1, $zero
    jal HitAskByScatterShot
     addu $a0, $s0, $zero
    addu $s1, $zero, $zero
1:
    lw $v0, 0xB6C($s0)
    slti $v0, $v0, 0x64
    bnel $v0, $zero, 2f
     addiu $s1, $s1, 0x1
    lhu $a1, 0xB94($s0)
    addiu $a0, $s0, 0x434
    jal DroppedCoinMake
     addiu $a2, $s0, 0x44C
    addu $a0, $s0, $zero
    jal PurseAddCoins
     li $a1, -0x64
    addiu $s1, $s1, 0x1
2:
    slti $v0, $s1, 0x3
    bne $v0, $zero, 1b
     nop
    lh $v1, 0x4C($s2)
    bltz $v1, 3f
     sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $a0, $v0, 7
    lw $v1, 0x10($s3)
    subu $a0, $a0, $v0
    sll $a0, $a0, 3
    jal VoiceShotHit
     addu $a0, $v1, $a0
3:
    lbu $v0, 0x4E($s2)
    addiu $v0, $v0, 0x1
    j 5f
     sb $v0, 0x4E($s2)
4:
    lbu $v0, 0xBB8($s0)
    lw $v1, 0x28($s2)
    lw $a1, 0x2C($s2)
    sh $v0, 0x42($s2)
    lbu $a2, 0xBB8($s0)
    lw $v0, 0x24($s2)
    subu $v1, $zero, $v1
    subu $a1, $zero, $a1
    sw $v1, 0x28($s2)
    sw $a1, 0x2C($s2)
    subu $v0, $zero, $v0
    sw $v0, 0x24($s2)
    jal ShotEndPuffMake
     sh $a2, 0x4C($s2)
    addu $a0, $s1, $zero
    jal SoundAt
     li $a1, 0x20
5:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80051FC4 SlidingShotLaunch
# WHAT IT DOES: Lets the sliding shot go.
# HOW: Two points that turn with its thrower give its place and its way. It lives 240 frames, and tries for a hit at once.
# Entry: the shot. Exit: nothing.
.section .text.SlidingShotLaunch, "ax", @progbits
.globl SlidingShotLaunch
SlidingShotLaunch:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lw $a0, 0x48($s0)
    lh $v0, 0x42($s1)
    addiu $s2, $s1, 0x4
    addu $a2, $s2, $zero
    lw $a1, 0x10($s0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal PointThroughXform
     addiu $a1, $a1, 0x950
    lw $a0, 0x48($s0)
    lh $v0, 0x42($s1)
    addiu $a2, $s1, 0x24
    lw $a1, 0x10($s0)
    addiu $a0, $a0, 0xC
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal PointThroughXform
     addiu $a1, $a1, 0x950
    lw $v0, 0x4($s1)
    lw $a3, 0x24($s1)
    lw $v1, 0x8($s1)
    lw $t0, 0x28($s1)
    lw $a1, 0xC($s1)
    lw $t1, 0x2C($s1)
    lh $a2, 0x42($s1)
    addu $a0, $s2, $zero
    subu $v0, $v0, $a3
    subu $v1, $v1, $t0
    subu $a1, $a1, $t1
    sw $v0, 0x24($s1)
    sw $v1, 0x28($s1)
    sw $a1, 0x2C($s1)
    lw $a1, 0x10($s0)
    sll $v1, $a2, 1
    addu $v1, $v1, $a2
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    lhu $v1, 0xB94($v0)
    li $a1, 0x10
    li $v0, 0xF0
    sh $v0, 0x48($s1)
    jal SoundAt
     sh $v1, 0x40($s1)
    lui $a0, %hi(SlidingShotFly)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SlidingShotFly)
    jal SlidingShotTryHit
     addu $a0, $s1, $zero
    lb $v0, 0x4E($s1)
    beq $v0, $zero, 1f
     addu $s0, $zero, $zero
    jal ShotEndPuffMake
     addu $a0, $s2, $zero
    addu $a0, $s2, $zero
    jal SoundAt
     li $a1, 0x11
    jal TaskEnd
     addu $s0, $zero, $zero
1:
    addu $a0, $s0, $zero
2:
    jal WorldPictureShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     addu $a0, $s0, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80052128 SlidingShotFly
# WHAT IT DOES: Flies the sliding shot after the rider ahead of it.
# HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
# Entry: the shot. Exit: nothing.
.section .text.SlidingShotFly, "ax", @progbits
.globl SlidingShotFly
SlidingShotFly:
    addiu $sp, $sp, -0x90
    sw $s2, 0x80($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x88($sp)
    sw $s3, 0x84($sp)
    sw $s1, 0x7C($sp)
    jal SceneMemory
     sw $s0, 0x78($sp)
    addu $s3, $v0, $zero
    lbu $v0, 0x76($s3)
    bne $v0, $zero, 9f
     addiu $s0, $s2, 0x24
    addiu $s1, $s2, 0x4
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    jal ShotTrailMake
     li $a2, 0x2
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
    addiu $s0, $s3, 0x30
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
     addiu $a0, $s3, 0x30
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
    jal SlidingShotTryHit
     sw $v0, 0x2C($s2)
    lw $a0, 0x24($s2)
    jal DirectionOfLine
     lw $a1, 0x2C($s2)
    addu $a0, $s0, $zero
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    lh $a2, 0x42($s2)
    lui $a3, 0x3C0                       # 0x03C00000
    lui $v0, 0x1C                        # 0x001C0000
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
    lh $v0, 0x46($s2)
    addu $v1, $v0, $zero
    slti $v0, $v0, 0x2C
    beq $v0, $zero, 9f
     addiu $v0, $v1, 0x5
    sh $v0, 0x46($s2)
9:
    lb $v0, 0x4E($s2)
    beq $v0, $zero, 10f
     addiu $s0, $s2, 0x4
    jal ShotEndPuffMake
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal SoundAt
     li $a1, 0x11
    jal TaskEnd
     nop
10:
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
11:
    jal WorldPictureShow
     addu $a1, $s2, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 11b
     addu $a0, $s0, $zero
    lw $ra, 0x88($sp)
    lw $s3, 0x84($sp)
    lw $s2, 0x80($sp)
    lw $s1, 0x7C($sp)
    lw $s0, 0x78($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 800523EC SeekingShotEnd
# WHAT IT DOES: Ends a shot.
# HOW: Gives its sheet back. Most of the shots share it.
# Entry: the shot. Exit: nothing.
.section .text.SeekingShotEnd, "ax", @progbits
.globl SeekingShotEnd
SeekingShotEnd:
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

# @routine 80052418 SlidingShotThrow
# WHAT IT DOES: Throws the sliding shot.
# HOW: Makes its task from the thrower's own budget.
# Entry: the thrower. Exit: the shot, or NULL when there is no room.
.section .text.SlidingShotThrow, "ax", @progbits
.globl SlidingShotThrow
SlidingShotThrow:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a1, $s0, 0x4
    lui $a0, %hi(SlidingShotInit)
    addiu $a0, $a0, %lo(SlidingShotInit)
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

# @routine 8005245C ParachuteShotInit
# WHAT IT DOES: Starts the parachute shot.
# HOW: Notes who threw it and loads the sheet.
# Entry: the shot, its owner already set. Exit: nothing.
.section .text.ParachuteShotInit, "ax", @progbits
.globl ParachuteShotInit
ParachuteShotInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v0, 0x42($s0)
    jal EffectPicturesLoad
     sh $v0, 0x4C($s0)
    lui $a0, %hi(SeekingShotEnd)
    addiu $a0, $a0, %lo(SeekingShotEnd)
    jal TaskSetEnd
     sw $v0, 0x20($s0)
    lui $a0, %hi(ParachuteShotSetUp)
    jal TaskRunStep
     addiu $a0, $a0, %lo(ParachuteShotSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800524A4 ParachuteShotSetUp
# WHAT IT DOES: Sets the parachute shot up a frame after it was made.
# HOW: Finds its picture and its corners.
# Entry: the shot. Exit: nothing.
.section .text.ParachuteShotSetUp, "ax", @progbits
.globl ParachuteShotSetUp
ParachuteShotSetUp:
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
     li $a2, 0x3
    lw $v0, 0x44($s1)
    lui $a0, %hi(ParachuteShotLaunch)
    addiu $a0, $a0, %lo(ParachuteShotLaunch)
    sb $zero, 0x4E($s0)
    sh $zero, 0x46($s0)
    jal TaskRunStep
     sw $v0, 0x0($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80052500 ParachuteShotTryHit
# WHAT IT DOES: Looks whether the parachute shot has met a rider, who then is stopped by a parachute.
# HOW: One who is guarded sends the shot back and is its owner from then on.
# Entry: the shot. Exit: nothing; ended is counted up on a hit.
.section .text.ParachuteShotTryHit, "ax", @progbits
.globl ParachuteShotTryHit
ParachuteShotTryHit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addiu $s1, $s0, 0x4
    addu $a0, $s1, $zero
    lh $a1, 0x42($s0)
    addu $s2, $v0, $zero
    jal TouchFindHit
     lui $a2, 0x8                         # 0x00080000
    addu $a0, $v0, $zero
    beq $a0, $zero, 2f
     nop
    lw $v0, 0xB84($a0)
    andi $v0, $v0, 0x1000
    bne $v0, $zero, 1f
     nop
    jal HitAskByShotSecond
     nop
    lbu $v0, 0x4E($s0)
    lh $v1, 0x4C($s0)
    addiu $v0, $v0, 0x1
    bltz $v1, 2f
     sb $v0, 0x4E($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $a0, $v0, 7
    lw $v1, 0x10($s2)
    subu $a0, $a0, $v0
    sll $a0, $a0, 3
    jal VoiceShotHit
     addu $a0, $v1, $a0
    j 2f
     nop
1:
    lbu $v0, 0xBB8($a0)
    lw $v1, 0x28($s0)
    lw $a1, 0x2C($s0)
    sh $v0, 0x42($s0)
    lbu $a2, 0xBB8($a0)
    lw $v0, 0x24($s0)
    addu $a0, $s1, $zero
    subu $v1, $zero, $v1
    subu $a1, $zero, $a1
    sw $v1, 0x28($s0)
    sw $a1, 0x2C($s0)
    subu $v0, $zero, $v0
    sw $v0, 0x24($s0)
    jal ShotEndPuffMake
     sh $a2, 0x4C($s0)
    addu $a0, $s1, $zero
    jal SoundAt
     li $a1, 0x20
2:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800525F4 ParachuteShotLaunch
# WHAT IT DOES: Lets the parachute shot go.
# HOW: Two points that turn with its thrower give its place and its way. It lives 240 frames, and tries for a hit at once.
# Entry: the shot. Exit: nothing.
.section .text.ParachuteShotLaunch, "ax", @progbits
.globl ParachuteShotLaunch
ParachuteShotLaunch:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lw $a0, 0x48($s0)
    lh $v0, 0x42($s1)
    addiu $s2, $s1, 0x4
    addu $a2, $s2, $zero
    lw $a1, 0x10($s0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal PointThroughXform
     addiu $a1, $a1, 0x950
    lw $a0, 0x48($s0)
    lh $v0, 0x42($s1)
    addiu $a2, $s1, 0x24
    lw $a1, 0x10($s0)
    addiu $a0, $a0, 0xC
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal PointThroughXform
     addiu $a1, $a1, 0x950
    lw $v0, 0x4($s1)
    lw $a3, 0x24($s1)
    lw $v1, 0x8($s1)
    lw $t0, 0x28($s1)
    lw $a1, 0xC($s1)
    lw $t1, 0x2C($s1)
    lh $a2, 0x42($s1)
    addu $a0, $s2, $zero
    subu $v0, $v0, $a3
    subu $v1, $v1, $t0
    subu $a1, $a1, $t1
    sw $v0, 0x24($s1)
    sw $v1, 0x28($s1)
    sw $a1, 0x2C($s1)
    lw $a1, 0x10($s0)
    sll $v1, $a2, 1
    addu $v1, $v1, $a2
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    lhu $v1, 0xB94($v0)
    li $a1, 0x10
    li $v0, 0xF0
    sh $v0, 0x48($s1)
    jal SoundAt
     sh $v1, 0x40($s1)
    lui $a0, %hi(ParachuteShotFly)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ParachuteShotFly)
    jal ParachuteShotTryHit
     addu $a0, $s1, $zero
    lb $v0, 0x4E($s1)
    beq $v0, $zero, 1f
     addu $s0, $zero, $zero
    jal ShotEndPuffMake
     addu $a0, $s2, $zero
    addu $a0, $s2, $zero
    jal SoundAt
     li $a1, 0xD
    jal TaskEnd
     addu $s0, $zero, $zero
1:
    addu $a0, $s0, $zero
2:
    jal WorldPictureShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     addu $a0, $s0, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80052758 ParachuteShotFly
# WHAT IT DOES: Flies the parachute shot after the rider ahead of it.
# HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
# Entry: the shot. Exit: nothing.
.section .text.ParachuteShotFly, "ax", @progbits
.globl ParachuteShotFly
ParachuteShotFly:
    addiu $sp, $sp, -0x90
    sw $s2, 0x80($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x88($sp)
    sw $s3, 0x84($sp)
    sw $s1, 0x7C($sp)
    jal SceneMemory
     sw $s0, 0x78($sp)
    addu $s3, $v0, $zero
    lbu $v0, 0x76($s3)
    bne $v0, $zero, 9f
     addiu $s0, $s2, 0x24
    addiu $s1, $s2, 0x4
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    jal ShotTrailMake
     li $a2, 0x3
    addu $a0, $s0, $zero
    lui $a1, 0x1C                        # 0x001C8000
    lw $v0, 0x28($s2)
    ori $a1, $a1, 0x8000
    lui $v1, 0xFFFC                      # 0xFFFC0000
    addu $v0, $v0, $v1
    jal ShotSpeedSetLength
     sw $v0, 0x28($s2)
    addiu $a0, $sp, 0x28
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0xC
    addiu $s0, $s3, 0x30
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
     addiu $a0, $s3, 0x30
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
    jal ParachuteShotTryHit
     sw $v0, 0x2C($s2)
    lw $a0, 0x24($s2)
    jal DirectionOfLine
     lw $a1, 0x2C($s2)
    lui $v1, 0x1C                        # 0x001C8000
    ori $v1, $v1, 0x8000
    addu $a0, $s0, $zero
    sll $v0, $v0, 16
    lh $a2, 0x42($s2)
    sra $a1, $v0, 16
    lui $a3, 0x360                       # 0x03600000
    jal TouchAimAtNearest
     sw $v1, 0x10($sp)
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
    lh $v0, 0x46($s2)
    addu $v1, $v0, $zero
    slti $v0, $v0, 0x20
    beq $v0, $zero, 9f
     addiu $v0, $v1, 0x4
    sh $v0, 0x46($s2)
9:
    lb $v0, 0x4E($s2)
    beq $v0, $zero, 10f
     addiu $s0, $s2, 0x4
    jal ShotEndPuffMake
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal SoundAt
     li $a1, 0xD
    jal TaskEnd
     nop
10:
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
11:
    jal WorldPictureShow
     addu $a1, $s2, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 11b
     addu $a0, $s0, $zero
    lw $ra, 0x88($sp)
    lw $s3, 0x84($sp)
    lw $s2, 0x80($sp)
    lw $s1, 0x7C($sp)
    lw $s0, 0x78($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 80052A24 ParachuteShotThrow
# WHAT IT DOES: Throws the parachute shot.
# HOW: Makes its task from the thrower's own budget.
# Entry: the thrower. Exit: the shot, or NULL when there is no room.
.section .text.ParachuteShotThrow, "ax", @progbits
.globl ParachuteShotThrow
ParachuteShotThrow:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a1, $s0, 0x4
    lui $a0, %hi(ParachuteShotInit)
    addiu $a0, $a0, %lo(ParachuteShotInit)
    andi $a1, $a1, 0xFF
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0x6F
    bnel $v0, $zero, 1f
     sh $s0, 0x42($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80052A68 HoldingShotInit
# WHAT IT DOES: Starts the holding shot.
# HOW: Notes who threw it and loads the sheet.
# Entry: the shot, its owner already set. Exit: nothing.
.section .text.HoldingShotInit, "ax", @progbits
.globl HoldingShotInit
HoldingShotInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v0, 0x42($s0)
    jal EffectPicturesLoad
     sh $v0, 0x4C($s0)
    lui $a0, %hi(SeekingShotEnd)
    addiu $a0, $a0, %lo(SeekingShotEnd)
    jal TaskSetEnd
     sw $v0, 0x20($s0)
    lui $a0, %hi(HoldingShotSetUp)
    jal TaskRunStep
     addiu $a0, $a0, %lo(HoldingShotSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80052AB0 HoldingShotSetUp
# WHAT IT DOES: Sets the holding shot up a frame after it was made.
# HOW: Finds its picture and its corners.
# Entry: the shot. Exit: nothing.
.section .text.HoldingShotSetUp, "ax", @progbits
.globl HoldingShotSetUp
HoldingShotSetUp:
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
     li $a2, 0x4
    lw $v0, 0x44($s1)
    lui $a0, %hi(HoldingShotLaunch)
    addiu $a0, $a0, %lo(HoldingShotLaunch)
    sb $zero, 0x4E($s0)
    sh $zero, 0x46($s0)
    jal TaskRunStep
     sw $v0, 0x0($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80052B0C HoldingShotTryHit
# WHAT IT DOES: Looks whether the holding shot has met a rider, who then is held where he is.
# HOW: One who is guarded sends the shot back and is its owner from then on.
# Entry: the shot. Exit: nothing; ended is counted up on a hit.
.section .text.HoldingShotTryHit, "ax", @progbits
.globl HoldingShotTryHit
HoldingShotTryHit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addiu $s1, $s0, 0x4
    addu $a0, $s1, $zero
    lh $a1, 0x42($s0)
    addu $s2, $v0, $zero
    jal TouchFindHit
     lui $a2, 0x8                         # 0x00080000
    addu $a0, $v0, $zero
    beq $a0, $zero, 2f
     nop
    lw $v0, 0xB84($a0)
    andi $v0, $v0, 0x1000
    bne $v0, $zero, 1f
     nop
    jal HitAskByCommonShot
     nop
    lbu $v0, 0x4E($s0)
    lh $v1, 0x4C($s0)
    addiu $v0, $v0, 0x1
    bltz $v1, 2f
     sb $v0, 0x4E($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $a0, $v0, 7
    lw $v1, 0x10($s2)
    subu $a0, $a0, $v0
    sll $a0, $a0, 3
    jal VoiceShotHit
     addu $a0, $v1, $a0
    j 2f
     nop
1:
    lbu $v0, 0xBB8($a0)
    lw $v1, 0x28($s0)
    lw $a1, 0x2C($s0)
    sh $v0, 0x42($s0)
    lbu $a2, 0xBB8($a0)
    lw $v0, 0x24($s0)
    addu $a0, $s1, $zero
    subu $v1, $zero, $v1
    subu $a1, $zero, $a1
    sw $v1, 0x28($s0)
    sw $a1, 0x2C($s0)
    subu $v0, $zero, $v0
    sw $v0, 0x24($s0)
    jal ShotEndPuffMake
     sh $a2, 0x4C($s0)
    addu $a0, $s1, $zero
    jal SoundAt
     li $a1, 0x20
2:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80052C00 HoldingShotLaunch
# WHAT IT DOES: Lets the holding shot go.
# HOW: Two points that turn with its thrower give its place and its way; one of the bosses has two of his own. It lives 240 frames, and tries for a hit at once.
# Entry: the shot. Exit: nothing.
.section .text.HoldingShotLaunch, "ax", @progbits
.globl HoldingShotLaunch
HoldingShotLaunch:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lh $a0, 0x42($s1)
    addu $s0, $v0, $zero
    lw $a1, 0x10($s0)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $v0, $a1
    lbu $v0, 0xBD9($a1)
    bnel $v0, $zero, 1f
     addiu $a1, $a1, 0x74
    lw $a0, 0x48($s0)
    addiu $a1, $a1, 0x950
    jal PointThroughXform
     addiu $a2, $s1, 0x4
    lw $a0, 0x48($s0)
    lh $v0, 0x42($s1)
    addiu $a2, $s1, 0x24
    lw $a1, 0x10($s0)
    addiu $a0, $a0, 0xC
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    j 2f
     addiu $a1, $a1, 0x950
1:
    lw $a0, 0x48($s0)
    addiu $a2, $s1, 0x4
    jal PointThroughXform
     addiu $a0, $a0, 0x60
    lw $a0, 0x48($s0)
    lh $v0, 0x42($s1)
    addiu $a2, $s1, 0x24
    lw $a1, 0x10($s0)
    addiu $a0, $a0, 0x6C
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    addiu $a1, $a1, 0x74
2:
    jal PointThroughXform
     addiu $s2, $s1, 0x4
    lw $v0, 0x4($s1)
    lw $a3, 0x24($s1)
    lw $v1, 0x8($s1)
    lw $t0, 0x28($s1)
    lw $a1, 0xC($s1)
    lw $t1, 0x2C($s1)
    lh $a2, 0x42($s1)
    addu $a0, $s2, $zero
    subu $v0, $v0, $a3
    subu $v1, $v1, $t0
    subu $a1, $a1, $t1
    sw $v0, 0x24($s1)
    sw $v1, 0x28($s1)
    sw $a1, 0x2C($s1)
    lw $a1, 0x10($s0)
    sll $v1, $a2, 1
    addu $v1, $v1, $a2
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    lhu $v1, 0xB94($v0)
    li $a1, 0x10
    li $v0, 0xF0
    sh $v0, 0x48($s1)
    jal SoundAt
     sh $v1, 0x40($s1)
    lui $a0, %hi(HoldingShotFly)
    jal TaskSetStep
     addiu $a0, $a0, %lo(HoldingShotFly)
    jal HoldingShotTryHit
     addu $a0, $s1, $zero
    lb $v0, 0x4E($s1)
    beq $v0, $zero, 3f
     addu $s0, $zero, $zero
    jal ShotEndPuffMake
     addu $a0, $s2, $zero
    addu $a0, $s2, $zero
    jal SoundAt
     li $a1, 0xD
    jal TaskEnd
     addu $s0, $zero, $zero
3:
    addu $a0, $s0, $zero
4:
    jal WorldPictureShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80052DB4 HoldingShotFly
# WHAT IT DOES: Flies the holding shot after the rider ahead of it.
# HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
# Entry: the shot. Exit: nothing.
.section .text.HoldingShotFly, "ax", @progbits
.globl HoldingShotFly
HoldingShotFly:
    addiu $sp, $sp, -0x90
    sw $s2, 0x80($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x88($sp)
    sw $s3, 0x84($sp)
    sw $s1, 0x7C($sp)
    jal SceneMemory
     sw $s0, 0x78($sp)
    addu $s3, $v0, $zero
    lbu $v0, 0x76($s3)
    bne $v0, $zero, 9f
     addiu $s0, $s2, 0x24
    addiu $s1, $s2, 0x4
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    jal ShotTrailMake
     li $a2, 0x4
    addu $a0, $s0, $zero
    lw $v0, 0x28($s2)
    lui $a1, 0x1D                        # 0x001D0000
    lui $v1, 0xFFFC                      # 0xFFFC0000
    addu $v0, $v0, $v1
    jal ShotSpeedSetLength
     sw $v0, 0x28($s2)
    addiu $a0, $sp, 0x28
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0xC
    addiu $s0, $s3, 0x30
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
     addiu $a0, $s3, 0x30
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
    jal HoldingShotTryHit
     sw $v0, 0x2C($s2)
    lw $a0, 0x24($s2)
    jal DirectionOfLine
     lw $a1, 0x2C($s2)
    addu $a0, $s0, $zero
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    lh $a2, 0x42($s2)
    lui $a3, 0x360                       # 0x03600000
    lui $v0, 0x1D                        # 0x001D0000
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
    lh $v0, 0x46($s2)
    addu $v1, $v0, $zero
    slti $v0, $v0, 0x20
    beq $v0, $zero, 9f
     addiu $v0, $v1, 0x4
    sh $v0, 0x46($s2)
9:
    lb $v0, 0x4E($s2)
    beq $v0, $zero, 10f
     addiu $s0, $s2, 0x4
    jal ShotEndPuffMake
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal SoundAt
     li $a1, 0xD
    jal TaskEnd
     nop
10:
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
11:
    jal WorldPictureShow
     addu $a1, $s2, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 11b
     addu $a0, $s0, $zero
    lw $ra, 0x88($sp)
    lw $s3, 0x84($sp)
    lw $s2, 0x80($sp)
    lw $s1, 0x7C($sp)
    lw $s0, 0x78($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 80053078 HoldingShotThrow
# WHAT IT DOES: Throws the holding shot.
# HOW: Makes its task from the thrower's own budget.
# Entry: the thrower. Exit: the shot, or NULL when there is no room.
.section .text.HoldingShotThrow, "ax", @progbits
.globl HoldingShotThrow
HoldingShotThrow:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a1, $s0, 0x4
    lui $a0, %hi(HoldingShotInit)
    addiu $a0, $a0, %lo(HoldingShotInit)
    andi $a1, $a1, 0xFF
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0x6F
    bnel $v0, $zero, 1f
     sh $s0, 0x42($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800530BC WrappingShotInit
# WHAT IT DOES: Starts the wrapping shot.
# HOW: Notes who threw it and loads the sheet.
# Entry: the shot, its owner already set. Exit: nothing.
.section .text.WrappingShotInit, "ax", @progbits
.globl WrappingShotInit
WrappingShotInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v0, 0x42($s0)
    jal EffectPicturesLoad
     sh $v0, 0x4C($s0)
    lui $a0, %hi(WrappingShotEnd)
    addiu $a0, $a0, %lo(WrappingShotEnd)
    jal TaskSetEnd
     sw $v0, 0x20($s0)
    lui $a0, %hi(WrappingShotSetUp)
    jal TaskRunStep
     addiu $a0, $a0, %lo(WrappingShotSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80053104 WrappingShotSetUp
# WHAT IT DOES: Sets the wrapping shot up a frame after it was made.
# HOW: Finds its picture and its corners.
# Entry: the shot. Exit: nothing.
.section .text.WrappingShotSetUp, "ax", @progbits
.globl WrappingShotSetUp
WrappingShotSetUp:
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
     li $a2, 0x5
    lw $v0, 0x44($s1)
    lui $a0, %hi(WrappingShotLaunch)
    addiu $a0, $a0, %lo(WrappingShotLaunch)
    sb $zero, 0x4E($s0)
    sh $zero, 0x46($s0)
    jal TaskRunStep
     sw $v0, 0x0($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80053160 WrappingShotTryHit
# WHAT IT DOES: Looks whether the wrapping shot has met a rider, who then is wrapped up.
# HOW: One who is guarded sends the shot back and is its owner from then on.
# Entry: the shot. Exit: nothing; ended is counted up on a hit.
.section .text.WrappingShotTryHit, "ax", @progbits
.globl WrappingShotTryHit
WrappingShotTryHit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addiu $s1, $s0, 0x4
    addu $a0, $s1, $zero
    lh $a1, 0x42($s0)
    addu $s2, $v0, $zero
    jal TouchFindHit
     lui $a2, 0x8                         # 0x00080000
    addu $a0, $v0, $zero
    beq $a0, $zero, 2f
     nop
    lw $v0, 0xB84($a0)
    andi $v0, $v0, 0x1000
    bne $v0, $zero, 1f
     nop
    jal HitAskByShotFifth
     nop
    lbu $v0, 0x4E($s0)
    lh $v1, 0x4C($s0)
    addiu $v0, $v0, 0x1
    bltz $v1, 2f
     sb $v0, 0x4E($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $a0, $v0, 7
    lw $v1, 0x10($s2)
    subu $a0, $a0, $v0
    sll $a0, $a0, 3
    jal VoiceShotHit
     addu $a0, $v1, $a0
    j 2f
     nop
1:
    lbu $v0, 0xBB8($a0)
    lw $v1, 0x28($s0)
    lw $a1, 0x2C($s0)
    sh $v0, 0x42($s0)
    lbu $a2, 0xBB8($a0)
    lw $v0, 0x24($s0)
    addu $a0, $s1, $zero
    subu $v1, $zero, $v1
    subu $a1, $zero, $a1
    sw $v1, 0x28($s0)
    sw $a1, 0x2C($s0)
    subu $v0, $zero, $v0
    sw $v0, 0x24($s0)
    jal ShotEndPuffMake
     sh $a2, 0x4C($s0)
    addu $a0, $s1, $zero
    jal SoundAt
     li $a1, 0x20
2:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80053254 WrappingShotLaunch
# WHAT IT DOES: Lets the wrapping shot go.
# HOW: Two points that turn with its thrower give its place and its way; one of the bosses has two of his own. It lives 240 frames, his only 120, and tries for a hit at once.
# Entry: the shot. Exit: nothing.
.section .text.WrappingShotLaunch, "ax", @progbits
.globl WrappingShotLaunch
WrappingShotLaunch:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lh $a0, 0x42($s1)
    addu $s0, $v0, $zero
    lw $a1, 0x10($s0)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $v0, $a1
    lbu $v0, 0xBD9($a1)
    bnel $v0, $zero, 1f
     addiu $a1, $a1, 0x74
    lw $a0, 0x48($s0)
    addiu $a1, $a1, 0x950
    jal PointThroughXform
     addiu $a2, $s1, 0x4
    lw $a0, 0x48($s0)
    lh $v0, 0x42($s1)
    addiu $a2, $s1, 0x24
    lw $a1, 0x10($s0)
    addiu $a0, $a0, 0xC
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    j 2f
     addiu $a1, $a1, 0x950
1:
    lw $a0, 0x48($s0)
    addiu $a2, $s1, 0x4
    jal PointThroughXform
     addiu $a0, $a0, 0x60
    lw $a0, 0x48($s0)
    lh $v0, 0x42($s1)
    addiu $a2, $s1, 0x24
    lw $a1, 0x10($s0)
    addiu $a0, $a0, 0x6C
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    addiu $a1, $a1, 0x74
2:
    jal PointThroughXform
     nop
    lw $v0, 0x4($s1)
    lw $a1, 0x24($s1)
    lw $v1, 0x8($s1)
    lw $a2, 0x28($s1)
    lw $a0, 0xC($s1)
    lw $a3, 0x2C($s1)
    lh $t0, 0x42($s1)
    subu $v0, $v0, $a1
    subu $v1, $v1, $a2
    subu $a0, $a0, $a3
    sw $v0, 0x24($s1)
    sw $v1, 0x28($s1)
    sw $a0, 0x2C($s1)
    lw $a0, 0x10($s0)
    sll $v1, $t0, 1
    addu $v1, $v1, $t0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lhu $v1, 0xB94($v0)
    lh $a0, 0x42($s1)
    li $v0, 0xF0
    sh $v0, 0x48($s1)
    sh $v1, 0x40($s1)
    lw $a1, 0x10($s0)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    lbu $v0, 0xBD9($v0)
    beq $v0, $zero, 3f
     li $v0, 0x78
    sh $v0, 0x48($s1)
3:
    addiu $s0, $s1, 0x4
    addu $a0, $s0, $zero
    jal SoundAt
     li $a1, 0x10
    lui $a0, %hi(WrappingShotFly)
    jal TaskSetStep
     addiu $a0, $a0, %lo(WrappingShotFly)
    jal WrappingShotTryHit
     addu $a0, $s1, $zero
    lb $v0, 0x4E($s1)
    beql $v0, $zero, 4f
     addu $s0, $zero, $zero
    jal ShotEndPuffMake
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal SoundAt
     li $a1, 0xD
    jal TaskEnd
     addu $s0, $zero, $zero
4:
    addu $a0, $s0, $zero
5:
    jal WorldPictureShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 5b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80053434 WrappingShotFly
# WHAT IT DOES: Flies the wrapping shot after the rider ahead of it.
# HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies. At a wall it bounces off, and from then on it can hit its owner too. A boss's shot does not learn to turn. After a bounce the owner is -1, and the original then reads that of the record before the first rider.
# Entry: the shot. Exit: nothing.
.section .text.WrappingShotFly, "ax", @progbits
.globl WrappingShotFly
WrappingShotFly:
    addiu $sp, $sp, -0x90
    sw $s2, 0x80($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x8C($sp)
    sw $s4, 0x88($sp)
    sw $s3, 0x84($sp)
    sw $s1, 0x7C($sp)
    jal SceneMemory
     sw $s0, 0x78($sp)
    addu $s4, $v0, $zero
    lbu $v0, 0x76($s4)
    bne $v0, $zero, 11f
     addiu $s0, $s2, 0x4
    addu $a0, $s0, $zero
    addiu $s3, $s2, 0x24
    addu $a1, $s3, $zero
    jal ShotTrailMake
     li $a2, 0x5
    addu $a0, $s3, $zero
    lw $v0, 0x28($s2)
    lui $a1, 0x1E                        # 0x001E0000
    lui $v1, 0xFFFC                      # 0xFFFC0000
    addu $v0, $v0, $v1
    jal ShotSpeedSetLength
     sw $v0, 0x28($s2)
    addiu $a0, $sp, 0x28
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0xC
    addiu $s1, $s4, 0x30
    addu $a0, $s1, $zero
    lhu $a1, 0x40($s2)
    lw $v0, 0x4($s2)
    lw $t0, 0x24($s2)
    lw $v1, 0x8($s2)
    lw $t1, 0x28($s2)
    lw $a3, 0xC($s2)
    lw $t2, 0x2C($s2)
    addu $a2, $s0, $zero
    addu $v0, $v0, $t0
    addu $v1, $v1, $t1
    addu $a3, $a3, $t2
    sw $v0, 0x4($s2)
    sw $v1, 0x8($s2)
    jal GroundCellFind
     sw $a3, 0xC($s2)
    addu $a0, $s1, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    lui $a3, 0x8                         # 0x00080000
    sh $v0, 0x40($s2)
    addiu $v0, $sp, 0x18
    jal GroundWallsPush
     sw $v0, 0x10($sp)
    lw $v1, 0x18($sp)
    bne $v1, $zero, 1f
     nop
    lw $v0, 0x20($sp)
    beq $v0, $zero, 3f
     nop
1:
    lw $v0, 0x4($s2)
    addu $v0, $v0, $v1
    sw $v0, 0x4($s2)
    lw $v0, 0xC($s2)
    lw $v1, 0x20($sp)
    addu $v0, $v0, $v1
    sw $v0, 0xC($s2)
    lw $a0, 0x18($sp)
    lw $a1, 0x20($sp)
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    addu $a0, $s3, $zero
    addu $s0, $v0, $zero
    subu $a1, $zero, $s0
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    addiu $s1, $sp, 0x38
    jal PointTurnY
     addu $a2, $s1, $zero
    lw $v0, 0x40($sp)
    bgez $v0, 2f
     addu $a0, $s1, $zero
    subu $v0, $zero, $v0
    sw $v0, 0x40($sp)
2:
    sll $a1, $s0, 16
    sra $a1, $a1, 16
    jal PointTurnY
     addu $a2, $s3, $zero
    li $v0, -0x1
    j 4f
     sh $v0, 0x42($s2)
3:
    lw $v0, 0x4($s2)
    lw $v1, 0x28($sp)
    subu $v0, $v0, $v1
    sw $v0, 0x24($s2)
    lw $v0, 0xC($s2)
    lw $v1, 0x30($sp)
    subu $v0, $v0, $v1
    sw $v0, 0x2C($s2)
4:
    lhu $v0, 0x48($s2)
    addiu $v0, $v0, -0x1
    sh $v0, 0x48($s2)
    sll $v0, $v0, 16
    bne $v0, $zero, 5f
     addiu $a0, $s4, 0x30
    lbu $v0, 0x4E($s2)
    addiu $v0, $v0, 0x1
    sb $v0, 0x4E($s2)
5:
    lhu $a1, 0x40($s2)
    addiu $s0, $s2, 0x4
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    lw $v1, 0x8($s2)
    lui $a0, 0x10                        # 0x00100000
    addu $v0, $v0, $a0
    slt $v1, $v1, $v0
    bnel $v1, $zero, 6f
     sw $v0, 0x8($s2)
6:
    lw $v0, 0x8($s2)
    lw $v1, 0x2C($sp)
    addu $a0, $s2, $zero
    subu $v0, $v0, $v1
    jal WrappingShotTryHit
     sw $v0, 0x28($s2)
    lw $a0, 0x24($s2)
    jal DirectionOfLine
     lw $a1, 0x2C($s2)
    addu $a0, $s0, $zero
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    lh $a2, 0x42($s2)
    lui $a3, 0x1E0                       # 0x01E00000
    lui $v0, 0x1E                        # 0x001E0000
    jal TouchAimAtNearest
     sw $v0, 0x10($sp)
    addu $s3, $v0, $zero
    sll $v0, $s3, 16
    beq $v0, $zero, 10f
     andi $v1, $s3, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 7f
     addu $s3, $v1, $zero
    ori $s3, $v1, 0xE000
7:
    lh $v1, 0x46($s2)
    sll $v0, $s3, 16
    sra $v0, $v0, 16
    slt $v0, $v1, $v0
    beq $v0, $zero, 8f
     addu $a0, $v1, $zero
    addu $s3, $a0, $zero
8:
    sll $v0, $s3, 16
    sra $v0, $v0, 16
    subu $v1, $zero, $v1
    slt $v0, $v0, $v1
    bnel $v0, $zero, 9f
     subu $s3, $zero, $a0
9:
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
10:
    lh $v0, 0x42($s2)
    lw $a0, 0x10($s4)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lbu $v0, 0xBD9($v0)
    bne $v0, $zero, 11f
     nop
    lh $v0, 0x46($s2)
    addu $v1, $v0, $zero
    slti $v0, $v0, 0x13
    beq $v0, $zero, 11f
     addiu $v0, $v1, 0x2
    sh $v0, 0x46($s2)
11:
    lb $v0, 0x4E($s2)
    beq $v0, $zero, 12f
     addiu $s0, $s2, 0x4
    jal ShotEndPuffMake
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal SoundAt
     li $a1, 0xD
    jal TaskEnd
     nop
12:
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
13:
    jal WorldPictureShow
     addu $a1, $s2, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 13b
     addu $a0, $s0, $zero
    lw $ra, 0x8C($sp)
    lw $s4, 0x88($sp)
    lw $s3, 0x84($sp)
    lw $s2, 0x80($sp)
    lw $s1, 0x7C($sp)
    lw $s0, 0x78($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 80053784 WrappingShotEnd
# WHAT IT DOES: Ends the wrapping shot.
# HOW: Gives its sheet back.
# Entry: the shot. Exit: nothing.
.section .text.WrappingShotEnd, "ax", @progbits
.globl WrappingShotEnd
WrappingShotEnd:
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

# @routine 800537B0 WrappingShotThrow
# WHAT IT DOES: Throws the wrapping shot.
# HOW: Makes its task from the thrower's own budget.
# Entry: the thrower. Exit: the shot, or NULL when there is no room.
.section .text.WrappingShotThrow, "ax", @progbits
.globl WrappingShotThrow
WrappingShotThrow:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a1, $s0, 0x4
    lui $a0, %hi(WrappingShotInit)
    addiu $a0, $a0, %lo(WrappingShotInit)
    andi $a1, $a1, 0xFF
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0x6F
    bnel $v0, $zero, 1f
     sh $s0, 0x42($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800537F4 BurstingShotInit
# WHAT IT DOES: Starts the bursting shot.
# HOW: Notes who threw it and loads the sheet.
# Entry: the shot, its owner already set. Exit: nothing.
.section .text.BurstingShotInit, "ax", @progbits
.globl BurstingShotInit
BurstingShotInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v0, 0x42($s0)
    jal EffectPicturesLoad
     sh $v0, 0x4C($s0)
    lui $a0, %hi(SeekingShotEnd)
    addiu $a0, $a0, %lo(SeekingShotEnd)
    jal TaskSetEnd
     sw $v0, 0x20($s0)
    lui $a0, %hi(BurstingShotSetUp)
    jal TaskRunStep
     addiu $a0, $a0, %lo(BurstingShotSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005383C BurstingShotSetUp
# WHAT IT DOES: Sets the bursting shot up a frame after it was made.
# HOW: Finds its picture and its corners.
# Entry: the shot. Exit: nothing.
.section .text.BurstingShotSetUp, "ax", @progbits
.globl BurstingShotSetUp
BurstingShotSetUp:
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
     li $a2, 0x6
    lw $v0, 0x44($s1)
    lui $a0, %hi(BurstingShotLaunch)
    addiu $a0, $a0, %lo(BurstingShotLaunch)
    sb $zero, 0x4E($s0)
    sh $zero, 0x46($s0)
    jal TaskRunStep
     sw $v0, 0x0($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80053898 BurstingShotTryHit
# WHAT IT DOES: Looks whether the bursting shot has met a rider, who is blown away from it.
# HOW: It reaches half as far again as the others. One who is guarded sends the shot back and is its owner from then on.
# Entry: the shot. Exit: nothing; ended is counted up on a hit.
.section .text.BurstingShotTryHit, "ax", @progbits
.globl BurstingShotTryHit
BurstingShotTryHit:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    addiu $s1, $s0, 0x4
    addu $a0, $s1, $zero
    lh $a1, 0x42($s0)
    addu $s2, $v0, $zero
    lui $a2, 0xC                         # 0x000C0000
    jal TouchFindHitAndWay
     addiu $a3, $sp, 0x10
    addu $a0, $v0, $zero
    beq $a0, $zero, 2f
     nop
    lw $v0, 0xB84($a0)
    andi $v0, $v0, 0x1000
    bne $v0, $zero, 1f
     nop
    jal HitAskThrown
     addiu $a1, $sp, 0x10
    lbu $v0, 0x4E($s0)
    lh $v1, 0x4C($s0)
    addiu $v0, $v0, 0x1
    bltz $v1, 2f
     sb $v0, 0x4E($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $a0, $v0, 7
    lw $v1, 0x10($s2)
    subu $a0, $a0, $v0
    sll $a0, $a0, 3
    jal VoiceShotHit
     addu $a0, $v1, $a0
    j 2f
     nop
1:
    lbu $v0, 0xBB8($a0)
    lw $v1, 0x28($s0)
    lw $a1, 0x2C($s0)
    sh $v0, 0x42($s0)
    lbu $a2, 0xBB8($a0)
    lw $v0, 0x24($s0)
    addu $a0, $s1, $zero
    subu $v1, $zero, $v1
    subu $a1, $zero, $a1
    sw $v1, 0x28($s0)
    sw $a1, 0x2C($s0)
    subu $v0, $zero, $v0
    sw $v0, 0x24($s0)
    jal ShotEndPuffMake
     sh $a2, 0x4C($s0)
    addu $a0, $s1, $zero
    jal SoundAt
     li $a1, 0x20
2:
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80053990 BurstingShotLaunch
# WHAT IT DOES: Lets the bursting shot go.
# HOW: As the others; thrown to the other side it starts from another point and is slower.
# Entry: the shot. Exit: nothing.
.section .text.BurstingShotLaunch, "ax", @progbits
.globl BurstingShotLaunch
BurstingShotLaunch:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lh $v1, 0x4A($s1)
    bne $v1, $zero, 1f
     addu $s0, $v0, $zero
    lh $v0, 0x42($s1)
    lw $a0, 0x48($s0)
    addiu $a2, $s1, 0x4
    lw $a1, 0x10($s0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal PointThroughXform
     addiu $a1, $a1, 0x950
    j 2f
     lui $v0, 0x1B                        # 0x001B0000
1:
    lw $a0, 0x48($s0)
    lh $v0, 0x42($s1)
    addiu $a2, $s1, 0x4
    lw $a1, 0x10($s0)
    addiu $a0, $a0, 0x18
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal PointThroughXform
     addiu $a1, $a1, 0x950
    lui $v0, 0x1A                        # 0x001A8000
2:
    ori $v0, $v0, 0x8000
    sw $v0, 0x3C($s1)
    lw $a0, 0x48($s0)
    lh $v0, 0x42($s1)
    addiu $a2, $s1, 0x24
    lw $a1, 0x10($s0)
    addiu $a0, $a0, 0xC
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal PointThroughXform
     addiu $a1, $a1, 0x950
    lw $v0, 0x4($s1)
    lw $a3, 0x24($s1)
    lw $v1, 0x8($s1)
    lw $t0, 0x28($s1)
    lw $a1, 0xC($s1)
    lw $t1, 0x2C($s1)
    lh $a2, 0x42($s1)
    addiu $s2, $s1, 0x4
    addu $a0, $s2, $zero
    subu $v0, $v0, $a3
    subu $v1, $v1, $t0
    subu $a1, $a1, $t1
    sw $v0, 0x24($s1)
    sw $v1, 0x28($s1)
    sw $a1, 0x2C($s1)
    lw $a1, 0x10($s0)
    sll $v1, $a2, 1
    addu $v1, $v1, $a2
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    lhu $v1, 0xB94($v0)
    li $a1, 0x10
    li $v0, 0xF0
    sh $v0, 0x48($s1)
    jal SoundAt
     sh $v1, 0x40($s1)
    lui $a0, %hi(BurstingShotFly)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BurstingShotFly)
    jal BurstingShotTryHit
     addu $a0, $s1, $zero
    lb $v0, 0x4E($s1)
    beq $v0, $zero, 3f
     addu $s0, $zero, $zero
    jal BlastBoomMakeForAll
     addu $a0, $s2, $zero
    jal TaskEnd
     addu $s0, $zero, $zero
3:
    addu $a0, $s0, $zero
4:
    jal WorldPictureShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80053B38 BurstingShotFly
# WHAT IT DOES: Flies the bursting shot after the rider ahead of it.
# HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
# Entry: the shot. Exit: nothing.
.section .text.BurstingShotFly, "ax", @progbits
.globl BurstingShotFly
BurstingShotFly:
    addiu $sp, $sp, -0x90
    sw $s2, 0x80($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x88($sp)
    sw $s3, 0x84($sp)
    sw $s1, 0x7C($sp)
    jal SceneMemory
     sw $s0, 0x78($sp)
    addu $s3, $v0, $zero
    lbu $v0, 0x76($s3)
    bne $v0, $zero, 9f
     addiu $s0, $s2, 0x24
    addiu $s1, $s2, 0x4
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    jal ShotTrailMake
     li $a2, 0x6
    addu $a0, $s0, $zero
    lw $v0, 0x28($s2)
    lw $a1, 0x3C($s2)
    lui $v1, 0xFFFC                      # 0xFFFC0000
    addu $v0, $v0, $v1
    jal ShotSpeedSetLength
     sw $v0, 0x28($s2)
    addiu $a0, $sp, 0x28
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0xC
    addiu $s0, $s3, 0x30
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
     addiu $a0, $s3, 0x30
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
    jal BurstingShotTryHit
     sw $v0, 0x2C($s2)
    lw $a0, 0x24($s2)
    jal DirectionOfLine
     lw $a1, 0x2C($s2)
    lui $v1, 0x1B                        # 0x001B8000
    ori $v1, $v1, 0x8000
    addu $a0, $s0, $zero
    sll $v0, $v0, 16
    lh $a2, 0x42($s2)
    sra $a1, $v0, 16
    lui $a3, 0x180                       # 0x01800000
    jal TouchAimAtNearest
     sw $v1, 0x10($sp)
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
    lh $v0, 0x46($s2)
    addu $v1, $v0, $zero
    slti $v0, $v0, 0x19
    beq $v0, $zero, 9f
     addiu $v0, $v1, 0x3
    sh $v0, 0x46($s2)
9:
    lb $v0, 0x4E($s2)
    beq $v0, $zero, 10f
     addu $s0, $zero, $zero
    jal BlastBoomMakeForAll
     addiu $a0, $s2, 0x4
    jal TaskEnd
     addu $s0, $zero, $zero
10:
    addu $a0, $s0, $zero
11:
    jal WorldPictureShow
     addu $a1, $s2, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 11b
     addu $a0, $s0, $zero
    lw $ra, 0x88($sp)
    lw $s3, 0x84($sp)
    lw $s2, 0x80($sp)
    lw $s1, 0x7C($sp)
    lw $s0, 0x78($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 80053DF0 BurstingShotThrow
# WHAT IT DOES: Throws the bursting shot.
# HOW: Makes its task from the thrower's own budget.
# Entry: the thrower, the side: 0 ahead. Exit: the shot, or NULL when there is no room.
.section .text.BurstingShotThrow, "ax", @progbits
.globl BurstingShotThrow
BurstingShotThrow:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    addiu $a1, $s0, 0x4
    lui $a0, %hi(BurstingShotInit)
    addiu $a0, $a0, %lo(BurstingShotInit)
    andi $a1, $a1, 0xFF
    addu $a2, $zero, $zero
    sw $ra, 0x18($sp)
    jal TaskStart
     li $a3, 0x6F
    beq $v0, $zero, 1f
     nop
    sh $s0, 0x42($v0)
    sh $s1, 0x4A($v0)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80053E48 LiftingShotInit
# WHAT IT DOES: Starts the lifting shot.
# HOW: Notes who threw it and loads the sheet.
# Entry: the shot, its owner already set. Exit: nothing.
.section .text.LiftingShotInit, "ax", @progbits
.globl LiftingShotInit
LiftingShotInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v0, 0x42($s0)
    jal EffectPicturesLoad
     sh $v0, 0x4C($s0)
    lui $a0, %hi(SeekingShotEnd)
    addiu $a0, $a0, %lo(SeekingShotEnd)
    jal TaskSetEnd
     sw $v0, 0x20($s0)
    lui $a0, %hi(LiftingShotSetUp)
    jal TaskRunStep
     addiu $a0, $a0, %lo(LiftingShotSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80053E90 LiftingShotSetUp
# WHAT IT DOES: Sets the lifting shot up a frame after it was made.
# HOW: Finds its picture and its corners.
# Entry: the shot. Exit: nothing.
.section .text.LiftingShotSetUp, "ax", @progbits
.globl LiftingShotSetUp
LiftingShotSetUp:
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
     li $a2, 0x7
    lw $v0, 0x44($s1)
    lui $a0, %hi(LiftingShotLaunch)
    addiu $a0, $a0, %lo(LiftingShotLaunch)
    sb $zero, 0x4E($s0)
    sh $zero, 0x46($s0)
    jal TaskRunStep
     sw $v0, 0x0($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80053EEC LiftingShotTryHit
# WHAT IT DOES: Looks whether the lifting shot has met a rider, who then is carried up.
# HOW: One who is guarded sends the shot back and is its owner from then on.
# Entry: the shot. Exit: nothing; ended is counted up on a hit.
.section .text.LiftingShotTryHit, "ax", @progbits
.globl LiftingShotTryHit
LiftingShotTryHit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addiu $s1, $s0, 0x4
    addu $a0, $s1, $zero
    lh $a1, 0x42($s0)
    addu $s2, $v0, $zero
    jal TouchFindHit
     lui $a2, 0x8                         # 0x00080000
    addu $a0, $v0, $zero
    beq $a0, $zero, 2f
     nop
    lw $v0, 0xB84($a0)
    andi $v0, $v0, 0x1000
    bne $v0, $zero, 1f
     nop
    jal HitAskByShotFourth
     nop
    lbu $v0, 0x4E($s0)
    lh $v1, 0x4C($s0)
    addiu $v0, $v0, 0x1
    bltz $v1, 2f
     sb $v0, 0x4E($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $a0, $v0, 7
    lw $v1, 0x10($s2)
    subu $a0, $a0, $v0
    sll $a0, $a0, 3
    jal VoiceShotHit
     addu $a0, $v1, $a0
    j 2f
     nop
1:
    lbu $v0, 0xBB8($a0)
    lw $v1, 0x28($s0)
    lw $a1, 0x2C($s0)
    sh $v0, 0x42($s0)
    lbu $a2, 0xBB8($a0)
    lw $v0, 0x24($s0)
    addu $a0, $s1, $zero
    subu $v1, $zero, $v1
    subu $a1, $zero, $a1
    sw $v1, 0x28($s0)
    sw $a1, 0x2C($s0)
    subu $v0, $zero, $v0
    sw $v0, 0x24($s0)
    jal ShotEndPuffMake
     sh $a2, 0x4C($s0)
    addu $a0, $s1, $zero
    jal SoundAt
     li $a1, 0x20
2:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80053FE0 LiftingShotLaunch
# WHAT IT DOES: Lets the lifting shot go.
# HOW: Two points that turn with its thrower give its place and its way. It lives 240 frames, and tries for a hit at once.
# Entry: the shot. Exit: nothing.
.section .text.LiftingShotLaunch, "ax", @progbits
.globl LiftingShotLaunch
LiftingShotLaunch:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lw $a0, 0x48($s0)
    lh $v0, 0x42($s1)
    addiu $s2, $s1, 0x4
    addu $a2, $s2, $zero
    lw $a1, 0x10($s0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal PointThroughXform
     addiu $a1, $a1, 0x950
    lw $a0, 0x48($s0)
    lh $v0, 0x42($s1)
    addiu $a2, $s1, 0x24
    lw $a1, 0x10($s0)
    addiu $a0, $a0, 0xC
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal PointThroughXform
     addiu $a1, $a1, 0x950
    lw $v0, 0x4($s1)
    lw $a3, 0x24($s1)
    lw $v1, 0x8($s1)
    lw $t0, 0x28($s1)
    lw $a1, 0xC($s1)
    lw $t1, 0x2C($s1)
    lh $a2, 0x42($s1)
    addu $a0, $s2, $zero
    subu $v0, $v0, $a3
    subu $v1, $v1, $t0
    subu $a1, $a1, $t1
    sw $v0, 0x24($s1)
    sw $v1, 0x28($s1)
    sw $a1, 0x2C($s1)
    lw $a1, 0x10($s0)
    sll $v1, $a2, 1
    addu $v1, $v1, $a2
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    lhu $v1, 0xB94($v0)
    li $a1, 0x10
    li $v0, 0xF0
    sh $v0, 0x48($s1)
    jal SoundAt
     sh $v1, 0x40($s1)
    lui $a0, %hi(LiftingShotFly)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LiftingShotFly)
    jal LiftingShotTryHit
     addu $a0, $s1, $zero
    lb $v0, 0x4E($s1)
    beq $v0, $zero, 1f
     addu $s0, $zero, $zero
    jal ShotEndPuffMake
     addu $a0, $s2, $zero
    addu $a0, $s2, $zero
    jal SoundAt
     li $a1, 0xD
    jal TaskEnd
     addu $s0, $zero, $zero
1:
    addu $a0, $s0, $zero
2:
    jal WorldPictureShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     addu $a0, $s0, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80054144 LiftingShotFly
# WHAT IT DOES: Flies the lifting shot after the rider ahead of it.
# HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies. At a wall it bounces off, and from then on it can hit its owner too.
# Entry: the shot. Exit: nothing.
.section .text.LiftingShotFly, "ax", @progbits
.globl LiftingShotFly
LiftingShotFly:
    addiu $sp, $sp, -0x90
    sw $s2, 0x80($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x8C($sp)
    sw $s4, 0x88($sp)
    sw $s3, 0x84($sp)
    sw $s1, 0x7C($sp)
    jal SceneMemory
     sw $s0, 0x78($sp)
    addu $s4, $v0, $zero
    lbu $v0, 0x76($s4)
    bne $v0, $zero, 11f
     addiu $s0, $s2, 0x4
    addu $a0, $s0, $zero
    addiu $s3, $s2, 0x24
    addu $a1, $s3, $zero
    jal ShotTrailMake
     li $a2, 0x7
    addu $a0, $s3, $zero
    lui $a1, 0x19                        # 0x00198000
    lw $v0, 0x28($s2)
    ori $a1, $a1, 0x8000
    lui $v1, 0xFFFC                      # 0xFFFC0000
    addu $v0, $v0, $v1
    jal ShotSpeedSetLength
     sw $v0, 0x28($s2)
    addiu $a0, $sp, 0x28
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0xC
    addiu $s1, $s4, 0x30
    addu $a0, $s1, $zero
    lhu $a1, 0x40($s2)
    lw $v0, 0x4($s2)
    lw $t0, 0x24($s2)
    lw $v1, 0x8($s2)
    lw $t1, 0x28($s2)
    lw $a3, 0xC($s2)
    lw $t2, 0x2C($s2)
    addu $a2, $s0, $zero
    addu $v0, $v0, $t0
    addu $v1, $v1, $t1
    addu $a3, $a3, $t2
    sw $v0, 0x4($s2)
    sw $v1, 0x8($s2)
    jal GroundCellFind
     sw $a3, 0xC($s2)
    addu $a0, $s1, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    lui $a3, 0x8                         # 0x00080000
    sh $v0, 0x40($s2)
    addiu $v0, $sp, 0x18
    jal GroundWallsPush
     sw $v0, 0x10($sp)
    lw $v1, 0x18($sp)
    bne $v1, $zero, 1f
     nop
    lw $v0, 0x20($sp)
    beq $v0, $zero, 3f
     nop
1:
    lw $v0, 0x4($s2)
    addu $v0, $v0, $v1
    sw $v0, 0x4($s2)
    lw $v0, 0xC($s2)
    lw $v1, 0x20($sp)
    addu $v0, $v0, $v1
    sw $v0, 0xC($s2)
    lw $a0, 0x18($sp)
    lw $a1, 0x20($sp)
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    addu $a0, $s3, $zero
    addu $s0, $v0, $zero
    subu $a1, $zero, $s0
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    addiu $s1, $sp, 0x38
    jal PointTurnY
     addu $a2, $s1, $zero
    lw $v0, 0x40($sp)
    bgez $v0, 2f
     addu $a0, $s1, $zero
    subu $v0, $zero, $v0
    sw $v0, 0x40($sp)
2:
    sll $a1, $s0, 16
    sra $a1, $a1, 16
    jal PointTurnY
     addu $a2, $s3, $zero
    li $v0, -0x1
    j 4f
     sh $v0, 0x42($s2)
3:
    lw $v0, 0x4($s2)
    lw $v1, 0x28($sp)
    subu $v0, $v0, $v1
    sw $v0, 0x24($s2)
    lw $v0, 0xC($s2)
    lw $v1, 0x30($sp)
    subu $v0, $v0, $v1
    sw $v0, 0x2C($s2)
4:
    lhu $v0, 0x48($s2)
    addiu $v0, $v0, -0x1
    sh $v0, 0x48($s2)
    sll $v0, $v0, 16
    bne $v0, $zero, 5f
     addiu $a0, $s4, 0x30
    lbu $v0, 0x4E($s2)
    addiu $v0, $v0, 0x1
    sb $v0, 0x4E($s2)
5:
    lhu $a1, 0x40($s2)
    addiu $s0, $s2, 0x4
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    lw $v1, 0x8($s2)
    lui $a0, 0x10                        # 0x00100000
    addu $v0, $v0, $a0
    slt $v1, $v1, $v0
    bnel $v1, $zero, 6f
     sw $v0, 0x8($s2)
6:
    lw $v0, 0x8($s2)
    lw $v1, 0x2C($sp)
    addu $a0, $s2, $zero
    subu $v0, $v0, $v1
    jal LiftingShotTryHit
     sw $v0, 0x28($s2)
    lw $a0, 0x24($s2)
    jal DirectionOfLine
     lw $a1, 0x2C($s2)
    lui $v1, 0x19                        # 0x00198000
    ori $v1, $v1, 0x8000
    addu $a0, $s0, $zero
    sll $v0, $v0, 16
    lh $a2, 0x42($s2)
    sra $a1, $v0, 16
    lui $a3, 0x120                       # 0x01200000
    jal TouchAimAtNearest
     sw $v1, 0x10($sp)
    addu $s3, $v0, $zero
    sll $v0, $s3, 16
    beq $v0, $zero, 10f
     andi $v1, $s3, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 7f
     addu $s3, $v1, $zero
    ori $s3, $v1, 0xE000
7:
    lh $v1, 0x46($s2)
    sll $v0, $s3, 16
    sra $v0, $v0, 16
    slt $v0, $v1, $v0
    beq $v0, $zero, 8f
     addu $a0, $v1, $zero
    addu $s3, $a0, $zero
8:
    sll $v0, $s3, 16
    sra $v0, $v0, 16
    subu $v1, $zero, $v1
    slt $v0, $v0, $v1
    bnel $v0, $zero, 9f
     subu $s3, $zero, $a0
9:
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
10:
    lh $v0, 0x46($s2)
    addu $v1, $v0, $zero
    slti $v0, $v0, 0x19
    beq $v0, $zero, 11f
     addiu $v0, $v1, 0x3
    sh $v0, 0x46($s2)
11:
    lb $v0, 0x4E($s2)
    beq $v0, $zero, 12f
     addiu $s0, $s2, 0x4
    jal ShotEndPuffMake
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal SoundAt
     li $a1, 0xD
    jal TaskEnd
     nop
12:
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
13:
    jal WorldPictureShow
     addu $a1, $s2, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 13b
     addu $a0, $s0, $zero
    lw $ra, 0x8C($sp)
    lw $s4, 0x88($sp)
    lw $s3, 0x84($sp)
    lw $s2, 0x80($sp)
    lw $s1, 0x7C($sp)
    lw $s0, 0x78($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 80054470 LiftingShotThrow
# WHAT IT DOES: Throws the lifting shot.
# HOW: Makes its task from the thrower's own budget.
# Entry: the thrower. Exit: the shot, or NULL when there is no room.
.section .text.LiftingShotThrow, "ax", @progbits
.globl LiftingShotThrow
LiftingShotThrow:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a1, $s0, 0x4
    lui $a0, %hi(LiftingShotInit)
    addiu $a0, $a0, %lo(LiftingShotInit)
    andi $a1, $a1, 0xFF
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0x6F
    bnel $v0, $zero, 1f
     sh $s0, 0x42($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800544B4 WeaponShotThrow
# WHAT IT DOES: Throws one of the seven shots.
# HOW: The seventh is the random shot. Only the bursting shot has a side.
# Entry: which shot, the thrower, the side. Exit: the shot, or NULL when there is no room or no such shot.
# @table 8009E960 WeaponShotThrow_table
.section .text.WeaponShotThrow, "ax", @progbits
.globl WeaponShotThrow
WeaponShotThrow:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $v1, $a0, $zero
    addu $a0, $a1, $zero
    sltiu $v0, $v1, 0x7
    beq $v0, $zero, 8f
     addu $a1, $a2, $zero
    sll $v0, $v1, 2
    lui $at, %hi(WeaponShotThrow_table)
    addu $at, $at, $v0
    lw $v0, %lo(WeaponShotThrow_table)($at)
    jr $v0
     nop
1:
    jal SlidingShotThrow
     nop
    j 9f
     nop
2:
    jal ParachuteShotThrow
     nop
    j 9f
     nop
3:
    jal HoldingShotThrow
     nop
    j 9f
     nop
4:
    jal WrappingShotThrow
     nop
    j 9f
     nop
5:
    jal BurstingShotThrow
     nop
    j 9f
     nop
6:
    jal LiftingShotThrow
     nop
    j 9f
     nop
7:
    jal TargetShotThrow
     nop
    j 9f
     nop
8:
    addu $v0, $zero, $zero
9:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
.section .rodata.WeaponShotThrow_table, "a", @progbits
WeaponShotThrow_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b
