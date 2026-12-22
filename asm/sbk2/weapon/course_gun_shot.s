# Two bursting shots that do not seek: the one a gun of the course fires, and
# the start of the falling shot that a boss throws at the player.

.set noreorder
.set noat
.set nomacro

# @routine 80054568 BurstingShotTryRider
# WHAT IT DOES: Looks whether a shot that bursts has met a rider.
# HOW: The burst itself does him harm, so nothing is asked of him here.
# Entry: the shot. Exit: nothing; ended is counted up on a hit.
.section .text.BurstingShotTryRider, "ax", @progbits
.globl BurstingShotTryRider
BurstingShotTryRider:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lh $a1, 0x42($s0)
    addiu $a0, $s0, 0x4
    jal TouchBurst
     lui $a2, 0xC                         # 0x000C0000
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

# @routine 800545B0 CourseGunShotInit
# WHAT IT DOES: Starts the course's shot.
# HOW: Notes who threw it, which is nobody, and loads the sheet.
# Entry: the shot, its place, speed and owner already set. Exit: nothing.
.section .text.CourseGunShotInit, "ax", @progbits
.globl CourseGunShotInit
CourseGunShotInit:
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
    lui $a0, %hi(CourseGunShotSetUp)
    jal TaskRunStep
     addiu $a0, $a0, %lo(CourseGunShotSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800545F8 CourseGunShotSetUp
# WHAT IT DOES: Sets the course's shot up a frame after it was made.
# HOW: Finds its picture and its corners. It always starts over ground cell 0x65.
# Entry: the shot. Exit: nothing.
.section .text.CourseGunShotSetUp, "ax", @progbits
.globl CourseGunShotSetUp
CourseGunShotSetUp:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    addu $a0, $s0, $zero
    lw $a1, 0x20($s0)
    addu $s1, $v0, $zero
    jal WorldPictureSetFrame
     li $a2, 0x6
    lw $v1, 0x44($s1)
    lui $a0, %hi(CourseGunShotFly)
    addiu $a0, $a0, %lo(CourseGunShotFly)
    li $v0, 0x65
    sh $v0, 0x40($s0)
    sb $zero, 0x4E($s0)
    jal TaskRunStep
     sw $v1, 0x0($s0)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80054658 CourseGunShotFly
# WHAT IT DOES: Flies the course's shot and bursts it where it lands.
# HOW: Leaves a trail, takes 0x3000 off its climb and moves it, then tries walls, ground and riders. Anything it meets counts in ended, and the burst is made then.
# Entry: the shot. Exit: nothing.
.section .text.CourseGunShotFly, "ax", @progbits
.globl CourseGunShotFly
CourseGunShotFly:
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
     addiu $s0, $s2, 0x4
    addu $a0, $s0, $zero
    addiu $a1, $s2, 0x24
    jal ShotTrailMake
     li $a2, 0x6
    lhu $a1, 0x40($s2)
    lw $v0, 0x28($s2)
    addiu $s1, $s3, 0x30
    lw $v1, 0x4($s2)
    lw $t1, 0x24($s2)
    lw $a3, 0x8($s2)
    lw $t0, 0x2C($s2)
    addu $a0, $s1, $zero
    addiu $v0, $v0, -0x3000
    sw $v0, 0x28($s2)
    lw $t2, 0x28($s2)
    lw $v0, 0xC($s2)
    addu $a2, $s0, $zero
    addu $v1, $v1, $t1
    sw $v1, 0x4($s2)
    addu $v0, $v0, $t0
    addu $a3, $a3, $t2
    sw $v0, 0xC($s2)
    jal GroundCellFind
     sw $a3, 0x8($s2)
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
    addu $a0, $v0, $a0
    slt $v1, $v1, $a0
    beq $v1, $zero, 3f
     nop
    lbu $v0, 0x4E($s2)
    sw $a0, 0x8($s2)
    addiu $v0, $v0, 0x1
    sb $v0, 0x4E($s2)
3:
    jal BurstingShotTryRider
     addu $a0, $s2, $zero
4:
    lb $v0, 0x4E($s2)
    beq $v0, $zero, 5f
     addu $s0, $zero, $zero
    jal BlastBoomMakeForAll
     addiu $a0, $s2, 0x4
    jal TaskEnd
     addu $s0, $zero, $zero
5:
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

# @routine 800547E0 CourseGunShotFire
# WHAT IT DOES: Fires a shot from a gun of the course.
# HOW: It starts at one fixed place, turned and as fast as asked. It has no owner, so it hits everyone.
# Entry: the way, the speed. Exit: nothing.
.section .text.CourseGunShotFire, "ax", @progbits
.globl CourseGunShotFire
CourseGunShotFire:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x28($sp)
    addu $s2, $a1, $zero
    lui $a0, %hi(CourseGunShotInit)
    addiu $a0, $a0, %lo(CourseGunShotInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0x6F
    sw $ra, 0x2C($sp)
    jal TaskStart
     sw $s0, 0x20($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addiu $a0, $sp, 0x10
    sll $a1, $s1, 16
    sra $a1, $a1, 16
    addiu $a2, $s0, 0x24
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal PointTurnY
     sw $s2, 0x18($sp)
    lui $a0, 0xDD12                      # 0xDD12D592
    ori $a0, $a0, 0xD592
    lui $v1, 0xB1D                       # 0x0B1D4CA3
    ori $v1, $v1, 0x4CA3
    lui $v0, 0xE278                      # 0xE27836C1
    ori $v0, $v0, 0x36C1
    sw $v0, 0xC($s0)
    li $v0, -0x1
    sw $a0, 0x4($s0)
    sw $v1, 0x8($s0)
    sh $v0, 0x42($s0)
1:
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80054880 FallingShotInit
# WHAT IT DOES: Starts the falling shot.
# HOW: Notes who threw it and loads the sheet.
# Entry: the shot, its owner already set. Exit: nothing.
.section .text.FallingShotInit, "ax", @progbits
.globl FallingShotInit
FallingShotInit:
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
    lui $a0, %hi(FallingShotLaunch)
    jal TaskRunStep
     addiu $a0, $a0, %lo(FallingShotLaunch)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800548C8 FallingShotLaunch
# WHAT IT DOES: Aims the falling shot at the player and lets it go.
# HOW: Asks how far the first rider is in front of or behind the thrower and takes a 26th of it, between 0x20000 and 0x300000, as how far back the second of two points stands; the way from that point to the first is the speed. The thrower's own speed is added on every frame.
# Entry: the shot. Exit: nothing.
.section .text.FallingShotLaunch, "ax", @progbits
.globl FallingShotLaunch
FallingShotLaunch:
    addiu $sp, $sp, -0x38
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    lw $a1, 0x20($s0)
    lh $a0, 0x42($s0)
    addu $s1, $v0, $zero
    lw $a2, 0x10($s1)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a2
    lhu $v0, 0xB94($v0)
    addu $a0, $s0, $zero
    li $a2, 0x6
    jal WorldPictureSetFrame
     sh $v0, 0x40($s0)
    lui $s4, %hi(course_shot_aim_points)
    addiu $s4, $s4, %lo(course_shot_aim_points)
    addu $a0, $s4, $zero
    lw $v1, 0x44($s1)
    lh $v0, 0x42($s0)
    addiu $s3, $s0, 0x4
    addu $a2, $s3, $zero
    sb $zero, 0x4E($s0)
    sw $v1, 0x0($s0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    lw $a1, 0x10($s1)
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal PointThroughXform
     addiu $a1, $a1, 0x164
    lw $a1, 0x10($s1)
    lh $v0, 0x42($s0)
    addiu $s2, $s0, 0x24
    addu $a2, $s2, $zero
    addiu $a0, $a1, 0x434
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal PointSeenFrom
     addiu $a1, $a1, 0x164
    lw $v0, 0x2C($s0)
    bgez $v0, 1f
     subu $v0, $zero, $v0
    sw $v0, 0x2C($s0)
1:
    lw $v1, 0x2C($s0)
    lui $v0, 0x4EC4                      # 0x4EC4EC4F
    ori $v0, $v0, 0xEC4F
    mult $v1, $v0
    lui $a0, 0x1                         # 0x0001FFFF
    ori $a0, $a0, 0xFFFF
    sra $v1, $v1, 31
    mfhi $t3
    sra $v0, $t3, 3
    subu $v0, $v0, $v1
    slt $a0, $a0, $v0
    bne $a0, $zero, 2f
     sw $v0, 0x2C($s0)
    lui $v0, 0x2                         # 0x00020000
    sw $v0, 0x2C($s0)
2:
    lw $v0, 0x2C($s0)
    lui $v1, 0x30                        # 0x00300000
    slt $v0, $v1, $v0
    bnel $v0, $zero, 3f
     sw $v1, 0x2C($s0)
3:
    lui $v0, %hi(course_shot_aim_points+0x8)
    lw $v0, %lo(course_shot_aim_points+0x8)($v0)
    lw $v1, 0x2C($s0)
    addiu $a0, $s4, 0xC
    subu $v0, $v0, $v1
    lui $at, %hi(course_shot_aim_points+0x14)
    sw $v0, %lo(course_shot_aim_points+0x14)($at)
    lh $v0, 0x42($s0)
    addu $a2, $s2, $zero
    lw $a1, 0x10($s1)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal PointThroughXform
     addiu $a1, $a1, 0x164
    addiu $a0, $s0, 0x30
    lw $v0, 0x4($s0)
    lw $t0, 0x24($s0)
    lw $v1, 0x8($s0)
    lw $t1, 0x28($s0)
    lw $a1, 0xC($s0)
    lw $t2, 0x2C($s0)
    lh $a3, 0x42($s0)
    li $a2, 0xC
    subu $v0, $v0, $t0
    subu $v1, $v1, $t1
    subu $a1, $a1, $t2
    sw $v0, 0x24($s0)
    sw $v1, 0x28($s0)
    sw $a1, 0x2C($s0)
    lw $v1, 0x10($s1)
    sll $v0, $a3, 1
    addu $v0, $v0, $a3
    sll $a1, $v0, 7
    subu $a1, $a1, $v0
    sll $a1, $a1, 3
    addu $a1, $a1, $v1
    jal memcpy
     addiu $a1, $a1, 0x44C
    addu $a0, $s3, $zero
    jal SoundAt
     li $a1, 0x23
    lui $a0, %hi(ArcingShotFly)
    jal TaskRunStep
     addiu $a0, $a0, %lo(ArcingShotFly)
    lw $ra, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38
