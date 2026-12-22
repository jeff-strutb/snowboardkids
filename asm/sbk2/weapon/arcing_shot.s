# A shot that is thrown up and falls: a pull is added to its speed on every
# frame. It bursts on the ground, on a wall and on a rider. Course 11's own code
# throws it. Its first routines stand with the shot before it.

.set noreorder
.set noat
.set nomacro

# @routine 80054AE4 ArcingShotFly
# WHAT IT DOES: Flies the falling shot and bursts it where it lands.
# HOW: Leaves a trail, takes 0x8000 off its climb, moves it by speed and pull, then tries walls, ground and riders. Anything it meets counts in ended, and the burst is made then.
# Entry: the shot. Exit: nothing.
.section .text.ArcingShotFly, "ax", @progbits
.globl ArcingShotFly
ArcingShotFly:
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
    addiu $s1, $s3, 0x30
    lhu $a1, 0x40($s2)
    lw $v1, 0x28($s2)
    lw $t0, 0x24($s2)
    lw $t1, 0x30($s2)
    lw $a3, 0x4($s2)
    li $v0, -0x8000
    lw $t2, 0x34($s2)
    addu $v1, $v1, $v0
    addu $t0, $t0, $t1
    addu $a3, $a3, $t0
    sw $v1, 0x28($s2)
    lw $t0, 0x28($s2)
    lw $v1, 0x2C($s2)
    lw $t1, 0x38($s2)
    lw $v0, 0xC($s2)
    addu $a0, $s1, $zero
    addu $a2, $s0, $zero
    sw $a3, 0x4($s2)
    lw $a3, 0x8($s2)
    addu $v1, $v1, $t1
    addu $v0, $v0, $v1
    addu $t0, $t0, $t2
    addu $a3, $a3, $t0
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
    lh $a1, 0x42($s2)
    jal BlastBoomMakeForOwner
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

# @routine 80054C8C ArcingShotThrow
# WHAT IT DOES: Throws the falling shot.
# HOW: Makes its task and notes the thrower.
# Entry: the thrower. Exit: the shot, or NULL when there is no room.
.section .text.ArcingShotThrow, "ax", @progbits
.globl ArcingShotThrow
ArcingShotThrow:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(FallingShotInit)
    addiu $a0, $a0, %lo(FallingShotInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x24($sp)
    jal TaskStart
     li $a3, 0x6F
    bnel $v0, $zero, 1f
     sh $s0, 0x42($v0)
1:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28
