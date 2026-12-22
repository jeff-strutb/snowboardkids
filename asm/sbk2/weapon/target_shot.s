# The shot for course 13: it flies as the others do, but only cares for the
# targets that stand there.

.set noreorder
.set noat
.set nomacro

# @routine 80055418 TargetShotBegin
# WHAT IT DOES: Begins the target shot.
# HOW: Notes the thrower, has its pictures loaded and goes on at once.
# Entry: the shot. Exit: nothing.
.section .text.TargetShotBegin, "ax", @progbits
.globl TargetShotBegin
TargetShotBegin:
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
    lui $a0, %hi(TargetShotSetUp)
    jal TaskRunStep
     addiu $a0, $a0, %lo(TargetShotSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80055460 TargetShotSetUp
# WHAT IT DOES: Sets the target shot up once its pictures are there.
# HOW: Takes picture 110 and clears its counts.
# Entry: the shot. Exit: nothing.
.section .text.TargetShotSetUp, "ax", @progbits
.globl TargetShotSetUp
TargetShotSetUp:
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
     li $a2, 0x6E
    lw $v0, 0x44($s1)
    lui $a0, %hi(TargetShotLaunch)
    addiu $a0, $a0, %lo(TargetShotLaunch)
    sb $zero, 0x4E($s0)
    sh $zero, 0x46($s0)
    jal TaskRunStep
     sw $v0, 0x0($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800554BC TargetShotTryHit
# WHAT IT DOES: Looks whether the target shot has met a target.
# HOW: Asks the course.
# Entry: the shot. Exit: nothing; ended is counted up on a hit.
.section .text.TargetShotTryHit, "ax", @progbits
.globl TargetShotTryHit
TargetShotTryHit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a0, $s0, 0x4
    sw $ra, 0x14($sp)
    jal TargetBoardsHitTest
     lui $a1, 0x8                         # 0x00080000
    beq $v0, $zero, 1f
     nop
    lbu $v0, 0x4E($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0x4E($s0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800554FC TargetShotLaunch
# WHAT IT DOES: Lets the target shot go.
# HOW: Two points that turn with its thrower's hand give its place and its way.
# Entry: the shot. Exit: nothing.
.section .text.TargetShotLaunch, "ax", @progbits
.globl TargetShotLaunch
TargetShotLaunch:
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
    lhu $v0, 0xB94($v0)
    li $a1, 0x10
    addu $a0, $s2, $zero
    jal SoundAt
     sh $v0, 0x40($s1)
    lui $a0, %hi(TargetShotFly)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TargetShotFly)
    jal TargetShotTryHit
     addu $a0, $s1, $zero
    lb $v0, 0x4E($s1)
    beq $v0, $zero, 1f
     addu $a0, $s2, $zero
    jal SoundAt
     li $a1, 0x43
    jal TaskEnd
     nop
1:
    addu $s0, $zero, $zero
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

# @routine 80055650 TargetShotFly
# WHAT IT DOES: Flies the target shot.
# HOW: Keeps its speed at one length and lets it fall, moves it, slides it along the ground, ends it at walls and targets.
# Entry: the shot. Exit: nothing.
.section .text.TargetShotFly, "ax", @progbits
.globl TargetShotFly
TargetShotFly:
    addiu $sp, $sp, -0x80
    sw $s2, 0x70($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x78($sp)
    sw $s3, 0x74($sp)
    sw $s1, 0x6C($sp)
    jal SceneMemory
     sw $s0, 0x68($sp)
    addu $s3, $v0, $zero
    lbu $v0, 0x76($s3)
    bne $v0, $zero, 4f
     addiu $s1, $s2, 0x4
    addu $a0, $s1, $zero
    addiu $s0, $s2, 0x24
    addu $a1, $s0, $zero
    jal ShotTrailMake
     li $a2, 0x6E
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
     addiu $a0, $s3, 0x30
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
    addiu $a0, $s3, 0x30
2:
    lhu $a1, 0x40($s2)
    addiu $a2, $s2, 0x4
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    lw $v1, 0x8($s2)
    lui $a0, 0x10                        # 0x00100000
    addu $v0, $v0, $a0
    slt $v1, $v1, $v0
    bnel $v1, $zero, 3f
     sw $v0, 0x8($s2)
3:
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
    jal TargetShotTryHit
     sw $v0, 0x2C($s2)
4:
    lb $v0, 0x4E($s2)
    beq $v0, $zero, 5f
     addiu $a0, $s2, 0x4
    jal SoundAt
     li $a1, 0x43
    jal TaskEnd
     nop
5:
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
6:
    jal WorldPictureShow
     addu $a1, $s2, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 6b
     addu $a0, $s0, $zero
    lw $ra, 0x78($sp)
    lw $s3, 0x74($sp)
    lw $s2, 0x70($sp)
    lw $s1, 0x6C($sp)
    lw $s0, 0x68($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 80055820 TargetShotThrow
# WHAT IT DOES: Throws the target shot.
# HOW: Makes its task from the thrower's own budget and notes him.
# Entry: the thrower. Exit: the shot, or NULL when there is no room.
.section .text.TargetShotThrow, "ax", @progbits
.globl TargetShotThrow
TargetShotThrow:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a1, $s0, 0x4
    lui $a0, %hi(TargetShotBegin)
    addiu $a0, $a0, %lo(TargetShotBegin)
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
