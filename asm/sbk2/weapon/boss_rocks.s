# The rocks the third boss throws about.

.set noreorder
.set noat
.set nomacro

# @routine 8004BCBC BossRockLoad
# WHAT IT DOES: Loads the picture of the third boss's rocks.
# HOW: It comes from the file of the weapons' pictures.
# Entry: the task. Exit: nothing.
.section .text.BossRockLoad, "ax", @progbits
.globl BossRockLoad
BossRockLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal EffectPicturesLoad
     addu $s0, $a0, $zero
    lui $a0, %hi(BossRockEnd)
    addiu $a0, $a0, %lo(BossRockEnd)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(BossRockThrow)
    jal TaskRunStep
     addiu $a0, $a0, %lo(BossRockThrow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004BCFC BossRockThrow
# WHAT IT DOES: The third boss throws a rock.
# HOW: Starts at a fixed point of a piece of his model, in a random direction with a random throw forward and upward, and his own speed. The random part of the throw is stored in the table itself.
# Entry: the task. Exit: nothing.
.section .text.BossRockThrow, "ax", @progbits
.globl BossRockThrow
BossRockThrow:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addiu $a0, $s1, 0x4
    lw $v0, 0x44($v0)
    lw $a1, 0x0($s1)
    li $a2, 0x3F
    addiu $v0, $v0, 0xEC0
    jal WorldPictureSetFrame
     sw $v0, 0x4($s1)
    lw $v0, 0x24($s1)
    lui $a0, %hi(boss_rock_offset)
    addiu $a0, $a0, %lo(boss_rock_offset)
    lw $a1, 0x24($s1)
    addiu $s2, $s1, 0x8
    lhu $v0, 0xB94($v0)
    addu $a2, $s2, $zero
    addiu $a1, $a1, 0x164
    jal PointThroughXform
     sh $v0, 0x34($s1)
    lw $v0, 0x24($s1)
    lbu $v0, 0xBB8($v0)
    jal RandomNext
     sh $v0, 0x38($s1)
    lw $v1, 0x24($s1)
    lhu $v1, 0xA94($v1)
    andi $s0, $v0, 0xFF
    sll $s0, $s0, 5
    jal RandomNext
     addu $s0, $s0, $v1
    lui $a3, %hi(boss_rock_throw+0x8)
    addiu $a3, $a3, %lo(boss_rock_throw+0x8)
    addiu $a0, $a3, -0x8
    sll $s0, $s0, 16
    sra $a1, $s0, 16
    addiu $a2, $s1, 0x28
    andi $v0, $v0, 0xFF
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    subu $v1, $v1, $v0
    sll $v1, $v1, 7
    jal PointTurnY
     sw $v1, 0x0($a3)
    lw $v1, 0x24($s1)
    lw $v0, 0x28($s1)
    lw $v1, 0x44C($v1)
    addu $v0, $v0, $v1
    jal RandomNext
     sw $v0, 0x28($s1)
    lw $a0, 0x24($s1)
    andi $v0, $v0, 0xFF
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 9
    lw $v0, 0x450($a0)
    lw $a0, 0x2C($s1)
    lw $a1, 0x24($s1)
    addu $v0, $v0, $v1
    addu $a0, $a0, $v0
    lw $v0, 0x30($s1)
    sw $a0, 0x2C($s1)
    lw $v1, 0x454($a1)
    addu $a0, $s2, $zero
    li $a1, 0x17
    addu $v0, $v0, $v1
    jal SoundAt
     sw $v0, 0x30($s1)
    lui $a0, %hi(BossRockFly)
    jal TaskRunStep
     addiu $a0, $a0, %lo(BossRockFly)
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8004BE40 BossRockFly
# WHAT IT DOES: The third boss's rock flies until it lands or hits another rider.
# HOW: Falls by 0x4000 more each frame. Once it lies it stays for 240 frames.
# Entry: the task. Exit: the state of a rider who is hit.
.section .text.BossRockFly, "ax", @progbits
.globl BossRockFly
BossRockFly:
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
     li $v0, 0xF0
    lui $a0, %hi(BossRockLie)
    addiu $a0, $a0, %lo(BossRockLie)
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

# @routine 8004BFBC BossRockLie
# WHAT IT DOES: The third boss's rock lies on the course and trips the rider who runs into it.
# HOW: The boss himself is spared. It blinks for its last 30 frames.
# Entry: the task. Exit: the state of a rider who is hit.
.section .text.BossRockLie, "ax", @progbits
.globl BossRockLie
BossRockLie:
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
     nop
    jal TaskEnd
     nop
2:
    lh $a1, 0x38($s1)
    addiu $s2, $s1, 0x8
    addu $a0, $s2, $zero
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

# @routine 8004C0D0 BossRockEnd
# WHAT IT DOES: Ends one of the third boss's rocks.
# HOW: Gives back its place among the loose things and its pictures.
# Entry: the task. Exit: the race's free places.
.section .text.BossRockEnd, "ax", @progbits
.globl BossRockEnd
BossRockEnd:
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

# @routine 8004C10C BossRockMake
# WHAT IT DOES: The third boss throws a rock.
# HOW: Makes its task and takes a place among the loose things, without asking whether one is free.
# Entry: the boss. Exit: the race's free places.
.section .text.BossRockMake, "ax", @progbits
.globl BossRockMake
BossRockMake:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lui $a0, %hi(BossRockLoad)
    addiu $a0, $a0, %lo(BossRockLoad)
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
