# The pieces that fly off the third boss when he is hit.

.set noreorder
.set noat
.set nomacro

# @routine 8004B7F4 BossPieceLoad
# WHAT IT DOES: Loads the pictures of the pieces that fly off the third boss.
# HOW: They come from the file of the weapons' pictures.
# Entry: the task. Exit: nothing.
.section .text.BossPieceLoad, "ax", @progbits
.globl BossPieceLoad
BossPieceLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal EffectPicturesLoad
     addu $s0, $a0, $zero
    lui $a0, %hi(BossPieceEnd)
    addiu $a0, $a0, %lo(BossPieceEnd)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(BossPieceThrow)
    jal TaskRunStep
     addiu $a0, $a0, %lo(BossPieceThrow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004B834 BossPieceThrow
# WHAT IT DOES: A piece flies off the third boss.
# HOW: One of three pictures, a random direction, a random throw forward and upward, and his own speed. The random part of the throw is stored in the table itself.
# Entry: the task. Exit: nothing.
.section .text.BossPieceThrow, "ax", @progbits
.globl BossPieceThrow
BossPieceThrow:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lw $v0, 0x44($v0)
    addiu $v0, $v0, 0x1400
    jal RandomNext
     sw $v0, 0x4($s1)
    andi $v0, $v0, 0xFF
    lui $v1, 0xAAAA                      # 0xAAAAAAAB
    ori $v1, $v1, 0xAAAB
    multu $v0, $v1
    addiu $a0, $s1, 0x4
    lw $a1, 0x0($s1)
    mfhi $t0
    srl $a2, $t0, 1
    sll $v1, $a2, 1
    addu $v1, $v1, $a2
    subu $v0, $v0, $v1
    andi $v0, $v0, 0xFF
    jal WorldPictureSetFrame
     addiu $a2, $v0, 0x6B
    lw $a1, 0x24($s1)
    addiu $a0, $s1, 0x8
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x4C
    lw $v0, 0xC($s1)
    lw $a0, 0x24($s1)
    lui $v1, 0xFFF1                      # 0xFFF10000
    addu $v0, $v0, $v1
    sw $v0, 0xC($s1)
    lhu $v0, 0xB94($a0)
    lw $v1, 0x24($s1)
    sh $v0, 0x34($s1)
    lbu $v0, 0xBB8($v1)
    jal RandomNext
     sh $v0, 0x38($s1)
    lw $v1, 0x24($s1)
    lhu $v1, 0xA94($v1)
    andi $s0, $v0, 0xFF
    sll $s0, $s0, 5
    jal RandomNext
     addu $s0, $s0, $v1
    lui $a3, %hi(boss_piece_throw+0x8)
    addiu $a3, $a3, %lo(boss_piece_throw+0x8)
    addiu $a0, $a3, -0x8
    sll $s0, $s0, 16
    sra $a1, $s0, 16
    addiu $a2, $s1, 0x28
    andi $v0, $v0, 0xFF
    sll $v1, $v0, 3
    subu $v1, $v1, $v0
    sll $v1, $v1, 8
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
    sll $v1, $v0, 2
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
    lui $a0, %hi(BossPieceFly)
    addiu $a0, $a0, %lo(BossPieceFly)
    addu $v0, $v0, $v1
    jal TaskRunStep
     sw $v0, 0x30($s1)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8004B990 BossPieceFly
# WHAT IT DOES: The piece flies until it lands or hits another rider.
# HOW: Falls by 0x6000 more each frame. Once it lies it stays for 150 frames.
# Entry: the task. Exit: the state of a rider who is hit.
.section .text.BossPieceFly, "ax", @progbits
.globl BossPieceFly
BossPieceFly:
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
    addiu $v0, $v0, -0x6000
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
     li $v0, 0x96
    lui $a0, %hi(BossPieceLie)
    addiu $a0, $a0, %lo(BossPieceLie)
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

# @routine 8004BB0C BossPieceLie
# WHAT IT DOES: The piece lies on the course and trips the rider who runs into it.
# HOW: The boss himself is spared. It blinks for its last 30 frames.
# Entry: the task. Exit: the state of a rider who is hit.
.section .text.BossPieceLie, "ax", @progbits
.globl BossPieceLie
BossPieceLie:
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

# @routine 8004BC20 BossPieceEnd
# WHAT IT DOES: Ends one of the third boss's pieces.
# HOW: Gives back its place among the loose things and its pictures.
# Entry: the task. Exit: the race's free places.
.section .text.BossPieceEnd, "ax", @progbits
.globl BossPieceEnd
BossPieceEnd:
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

# @routine 8004BC5C BossPieceMake
# WHAT IT DOES: A piece flies off the third boss.
# HOW: Makes its task and takes a place among the loose things, without asking whether one is free.
# Entry: the boss. Exit: the race's free places.
.section .text.BossPieceMake, "ax", @progbits
.globl BossPieceMake
BossPieceMake:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lui $a0, %hi(BossPieceLoad)
    addiu $a0, $a0, %lo(BossPieceLoad)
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
