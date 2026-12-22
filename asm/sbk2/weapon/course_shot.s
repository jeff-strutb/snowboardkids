# The shot a thing on course 9 fires, two at a time, one from each side. It
# belongs to no rider.

.set noreorder
.set noat
.set nomacro

# @routine 80055864 CourseShotBegin
# WHAT IT DOES: Begins the course's shot.
# HOW: Has its pictures loaded and goes on at once.
# Entry: the shot. Exit: nothing.
.section .text.CourseShotBegin, "ax", @progbits
.globl CourseShotBegin
CourseShotBegin:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal EffectPicturesLoad
     addu $s0, $a0, $zero
    lui $a0, %hi(SeekingShotEnd)
    addiu $a0, $a0, %lo(SeekingShotEnd)
    jal TaskSetEnd
     sw $v0, 0x20($s0)
    lui $a0, %hi(CourseShotSetUp)
    jal TaskRunStep
     addiu $a0, $a0, %lo(CourseShotSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800558A4 CourseShotSetUp
# WHAT IT DOES: Sets the course's shot up once its pictures are there.
# HOW: Takes picture 4 and clears its counts.
# Entry: the shot. Exit: nothing.
.section .text.CourseShotSetUp, "ax", @progbits
.globl CourseShotSetUp
CourseShotSetUp:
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
    lui $a0, %hi(CourseShotLaunch)
    addiu $a0, $a0, %lo(CourseShotLaunch)
    sb $zero, 0x4E($s0)
    sh $zero, 0x46($s0)
    jal TaskRunStep
     sw $v0, 0x0($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80055900 CourseShotTryHit
# WHAT IT DOES: Looks whether the course's shot has met a rider.
# HOW: One whose flag 0x1000 is set stops nothing; any other gets state 0x35 asked for him.
# Entry: the shot. Exit: nothing; ended is counted up on a hit.
.section .text.CourseShotTryHit, "ax", @progbits
.globl CourseShotTryHit
CourseShotTryHit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lh $a1, 0x42($s0)
    addiu $a0, $s0, 0x4
    jal TouchFindHit
     lui $a2, 0x8                         # 0x00080000
    addu $a0, $v0, $zero
    beq $a0, $zero, 1f
     nop
    lw $v0, 0xB84($a0)
    andi $v0, $v0, 0x1000
    bne $v0, $zero, 1f
     nop
    jal HitAskByCommonShot
     nop
    lbu $v0, 0x4E($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0x4E($s0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80055964 CourseShotLaunch
# WHAT IT DOES: Lets the course's shot go.
# HOW: Turns one of two offsets, by its side, and its speed to the way it was given. It starts over ground cell 60 and lives 45 frames.
# Entry: the shot. Exit: nothing.
.section .text.CourseShotLaunch, "ax", @progbits
.globl CourseShotLaunch
CourseShotLaunch:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lh $v1, 0x4A($s1)
    bne $v1, $zero, 1f
     addu $s0, $v0, $zero
    lw $a0, 0x48($s0)
    lh $a1, 0x44($s1)
    addiu $a2, $sp, 0x10
    j 2f
     addiu $a0, $a0, 0x210
1:
    lw $a0, 0x48($s0)
    lh $a1, 0x44($s1)
    addiu $a2, $sp, 0x10
    addiu $a0, $a0, 0x21C
2:
    jal PointTurnY
     nop
    lw $a0, 0x48($s0)
    lh $a1, 0x44($s1)
    addiu $a2, $s1, 0x24
    jal PointTurnY
     addiu $a0, $a0, 0x228
    lw $v0, 0x4($s1)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x4($s1)
    lw $v0, 0x8($s1)
    lw $v1, 0x14($sp)
    addu $v0, $v0, $v1
    lw $v1, 0xC($s1)
    addiu $s0, $s1, 0x4
    addu $a0, $s0, $zero
    sw $v0, 0x8($s1)
    lw $a2, 0x18($sp)
    li $a1, 0x10
    li $v0, 0x3C
    sh $v0, 0x40($s1)
    li $v0, 0x2D
    sh $v0, 0x48($s1)
    addu $v1, $v1, $a2
    jal SoundAt
     sw $v1, 0xC($s1)
    lui $a0, %hi(CourseShotFly)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CourseShotFly)
    jal CourseShotTryHit
     addu $a0, $s1, $zero
    lb $v0, 0x4E($s1)
    beql $v0, $zero, 3f
     addu $s0, $zero, $zero
    jal ShotEndPuffMake
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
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
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80055A84 CourseShotFly
# WHAT IT DOES: Flies the course's shot.
# HOW: Keeps its speed at one length and lets it fall, moves it, slides it along the ground, ends it at walls, riders and when its time is up.
# Entry: the shot. Exit: nothing.
.section .text.CourseShotFly, "ax", @progbits
.globl CourseShotFly
CourseShotFly:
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
    bne $v0, $zero, 5f
     addiu $s1, $s2, 0x4
    addu $a0, $s1, $zero
    addiu $s0, $s2, 0x24
    addu $a1, $s0, $zero
    jal ShotTrailMake
     li $a2, 0x4
    addu $a0, $s0, $zero
    lw $v0, 0x28($s2)
    lui $a1, 0x19                        # 0x00190000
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
    addiu $a2, $s2, 0x4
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
    jal CourseShotTryHit
     sw $v0, 0x2C($s2)
5:
    lb $v0, 0x4E($s2)
    beq $v0, $zero, 6f
     addiu $s0, $s2, 0x4
    jal ShotEndPuffMake
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal SoundAt
     li $a1, 0xD
    jal TaskEnd
     nop
6:
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
7:
    jal WorldPictureShow
     addu $a1, $s2, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 7b
     addu $a0, $s0, $zero
    lw $ra, 0x78($sp)
    lw $s3, 0x74($sp)
    lw $s2, 0x70($sp)
    lw $s1, 0x6C($sp)
    lw $s0, 0x68($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 80055C80 CourseShotFire
# WHAT IT DOES: Fires the course's shot.
# HOW: Makes its task, with no owner, and gives it its side, its way and its start.
# Entry: the side, 0 or 1; the way; from where. Exit: the shot, or NULL when there is no room.
.section .text.CourseShotFire, "ax", @progbits
.globl CourseShotFire
CourseShotFire:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    lui $a0, %hi(CourseShotBegin)
    addiu $a0, $a0, %lo(CourseShotBegin)
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    addu $a1, $zero, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    addu $a2, $zero, $zero
    li $a3, 0x6F
    sw $ra, 0x20($sp)
    jal TaskStart
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addiu $a0, $s0, 0x4
    addu $a1, $s1, $zero
    li $a2, 0xC
    li $v0, -0x1
    sh $v0, 0x42($s0)
    sh $s2, 0x4A($s0)
    jal memcpy
     sh $s3, 0x44($s0)
1:
    addu $v0, $s0, $zero
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28
