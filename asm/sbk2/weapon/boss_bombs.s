# What the first boss throws behind him.

.set noreorder
.set noat
.set nomacro

# @routine 8004B36C BossBombLoad
# WHAT IT DOES: Loads the picture of what the first boss throws.
# HOW: It is in the ninth of the picture files.
# Entry: the task. Exit: nothing.
.section .text.BossBombLoad, "ax", @progbits
.globl BossBombLoad
BossBombLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal TaskFileLoad
     li $a0, 0x9
    lui $a0, %hi(BossBombEnd)
    addiu $a0, $a0, %lo(BossBombEnd)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(BossBombThrow)
    jal TaskRunStep
     addiu $a0, $a0, %lo(BossBombThrow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004B3B0 BossBombThrow
# WHAT IT DOES: The first boss throws.
# HOW: Starts under a piece of his model; the throw goes backward, turned a little by chance, and his own speed is added.
# Entry: the task. Exit: nothing.
.section .text.BossBombThrow, "ax", @progbits
.globl BossBombThrow
BossBombThrow:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    addiu $a0, $s0, 0x4
    lw $v0, 0x44($v0)
    lw $a1, 0x0($s0)
    li $a2, 0x3
    addiu $v0, $v0, 0x1300
    jal WorldPictureSetFrame
     sw $v0, 0x4($s0)
    lw $a1, 0x24($s0)
    addiu $s1, $s0, 0x8
    addu $a0, $s1, $zero
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x358
    lw $v0, 0xC($s0)
    lw $a0, 0x24($s0)
    lui $v1, 0xFFF1                      # 0xFFF10000
    addu $v0, $v0, $v1
    sw $v0, 0xC($s0)
    lhu $v0, 0xB94($a0)
    lw $v1, 0x24($s0)
    sh $v0, 0x34($s0)
    lbu $v0, 0xBB8($v1)
    jal RandomNext
     sh $v0, 0x38($s0)
    andi $v0, $v0, 0xFF
    lui $a0, %hi(boss_bomb_throw)
    addiu $a0, $a0, %lo(boss_bomb_throw)
    addiu $a2, $s0, 0x28
    addiu $v0, $v0, -0x80
    lw $a1, 0x24($s0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    lhu $a1, 0xA94($a1)
    sll $v1, $v1, 1
    addiu $v1, $v1, 0x1000
    addu $a1, $a1, $v1
    sll $a1, $a1, 16
    jal PointTurnY
     sra $a1, $a1, 16
    lw $v1, 0x24($s0)
    lw $v0, 0x28($s0)
    lw $v1, 0x44C($v1)
    lw $a0, 0x24($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x28($s0)
    lw $v0, 0x2C($s0)
    lw $v1, 0x450($a0)
    lw $a0, 0x24($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x2C($s0)
    lw $v0, 0x30($s0)
    lw $v1, 0x454($a0)
    li $a1, 0x1F
    addu $a0, $s1, $zero
    addu $v0, $v0, $v1
    jal SoundAt
     sw $v0, 0x30($s0)
    lui $a0, %hi(BossBombFly)
    jal TaskRunStep
     addiu $a0, $a0, %lo(BossBombFly)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8004B4CC BossBombFly
# WHAT IT DOES: The first boss's bomb flies until it lands or hits another rider.
# HOW: Falls by 0x4000 more each frame. Once it lies it stays for 480 frames.
# Entry: the task. Exit: the state of a rider who is hit.
.section .text.BossBombFly, "ax", @progbits
.globl BossBombFly
BossBombFly:
    addiu $sp, $sp, -0x38
    sw $s1, 0x2C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s2, 0x30($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    addu $s0, $v0, $zero
    lbu $v0, 0x76($s0)
    bnel $v0, $zero, 3f
     addu $s0, $zero, $zero
    lhu $a1, 0x34($s1)
    lw $v0, 0x2C($s1)
    addiu $s0, $s0, 0x30
    addu $a0, $s0, $zero
    lw $v1, 0x8($s1)
    lw $t1, 0x28($s1)
    lw $a3, 0xC($s1)
    lw $t0, 0x30($s1)
    addiu $s2, $s1, 0x8
    addiu $v0, $v0, -0x4000
    sw $v0, 0x2C($s1)
    lw $t2, 0x2C($s1)
    lw $v0, 0x10($s1)
    addu $a2, $s2, $zero
    addu $v1, $v1, $t1
    sw $v1, 0x8($s1)
    addu $v0, $v0, $t0
    addu $a3, $a3, $t2
    sw $v0, 0x10($s1)
    jal GroundCellFind
     sw $a3, 0xC($s1)
    addu $a0, $s0, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s2, $zero
    sh $v0, 0x34($s1)
    addiu $v0, $sp, 0x18
    lui $a3, 0x10                        # 0x00100000
    jal GroundWallsPush
     sw $v0, 0x10($sp)
    lw $v0, 0x8($s1)
    lw $v1, 0x18($sp)
    addu $a0, $s0, $zero
    addu $v0, $v0, $v1
    sw $v0, 0x8($s1)
    lw $v0, 0x10($s1)
    lw $v1, 0x20($sp)
    lhu $a1, 0x34($s1)
    addu $a2, $s2, $zero
    addu $v0, $v0, $v1
    jal GroundFloorHeight
     sw $v0, 0x10($s1)
    sw $v0, 0x1C($sp)
    lh $a1, 0x38($s1)
    addu $a0, $s2, $zero
    jal TouchFindRider
     lui $a2, 0xA                         # 0x000A0000
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     nop
    jal ShotEndPuffMake
     addu $a0, $s2, $zero
    addu $a0, $s2, $zero
    jal SoundAt
     li $a1, 0xD
    jal HitAskLight
     addu $a0, $s0, $zero
    jal TaskEnd
     nop
    j 5f
     nop
1:
    lw $v0, 0xC($s1)
    lw $v1, 0x1C($sp)
    slt $v0, $v0, $v1
    beq $v0, $zero, 2f
     li $v0, 0x1E0
    lui $a0, %hi(BossBombLie)
    addiu $a0, $a0, %lo(BossBombLie)
    sw $v1, 0xC($s1)
    jal TaskSetStep
     sh $v0, 0x36($s1)
2:
    addu $s0, $zero, $zero
3:
    addu $a0, $s0, $zero
4:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
5:
    lw $ra, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8004B648 BossBombLie
# WHAT IT DOES: The first boss's bomb lies on the course and trips the rider who runs into it.
# HOW: The boss is not spared any more. It blinks for its last 30 frames.
# Entry: the task. Exit: the state of a rider who is hit.
.section .text.BossBombLie, "ax", @progbits
.globl BossBombLie
BossBombLie:
    addiu $sp, $sp, -0x38
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lhu $v0, 0x36($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x36($s1)
1:
    lh $v0, 0x36($s1)
    bne $v0, $zero, 2f
     addiu $s2, $s1, 0x8
    jal TaskEnd
     nop
2:
    addu $a0, $s2, $zero
    li $a1, -0x1
    jal TouchFindRider
     lui $a2, 0xA                         # 0x000A0000
    addu $s3, $v0, $zero
    beq $s3, $zero, 3f
     addiu $s0, $sp, 0x10
    addu $a0, $s0, $zero
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x14($sp)
    addu $a0, $s0, $zero
    lui $v1, 0xA                         # 0x000A0000
    addu $v0, $v0, $v1
    jal ShotEndPuffMake
     sw $v0, 0x14($sp)
    addu $a0, $s0, $zero
    jal SoundAt
     li $a1, 0xD
    jal HitAskLight
     addu $a0, $s3, $zero
    jal TaskEnd
     nop
    j 6f
     nop
3:
    lh $v0, 0x36($s1)
    slti $v0, $v0, 0x1F
    beq $v0, $zero, 4f
     addu $s0, $zero, $zero
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 6f
     nop
4:
    addu $a0, $s0, $zero
5:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 5b
     addu $a0, $s0, $zero
6:
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8004B758 BossBombEnd
# WHAT IT DOES: Ends one of the first boss's bombs.
# HOW: Gives back its place among the loose things and its pictures.
# Entry: the task. Exit: the race's free places.
.section .text.BossBombEnd, "ax", @progbits
.globl BossBombEnd
BossBombEnd:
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

# @routine 8004B794 BossBombMake
# WHAT IT DOES: The first boss throws a bomb behind him.
# HOW: Makes its task and takes a place among the loose things, without asking whether one is free.
# Entry: the boss. Exit: the race's free places.
.section .text.BossBombMake, "ax", @progbits
.globl BossBombMake
BossBombMake:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lui $a0, %hi(BossBombLoad)
    addiu $a0, $a0, %lo(BossBombLoad)
    li $a1, 0x3
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xEF
    beq $v0, $zero, 1f
     nop
    sw $s1, 0x24($v0)
    lbu $v0, 0x5B($s0)
    addiu $v0, $v0, -0x1
    sb $v0, 0x5B($s0)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
