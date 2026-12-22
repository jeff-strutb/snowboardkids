# The rock a rider leaves behind him: it lies on the course and trips
# whoever runs into it.

.set noreorder
.set noat
.set nomacro

# @routine 8004AA50 LaidRockLoad
# WHAT IT DOES: Loads the rock's picture.
# HOW: It comes from the file of the weapons' pictures.
# Entry: the task. Exit: nothing.
.section .text.LaidRockLoad, "ax", @progbits
.globl LaidRockLoad
LaidRockLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal EffectPicturesLoad
     addu $s0, $a0, $zero
    lui $a0, %hi(LaidRockEnd)
    addiu $a0, $a0, %lo(LaidRockEnd)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(LaidRockBegin)
    jal TaskRunStep
     addiu $a0, $a0, %lo(LaidRockBegin)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004AA90 LaidRockBegin
# WHAT IT DOES: The rock leaves the rider who lays it.
# HOW: Starts at the thirteenth piece of his model with his speed and a push upward.
# Entry: the task. Exit: nothing.
.section .text.LaidRockBegin, "ax", @progbits
.globl LaidRockBegin
LaidRockBegin:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    addiu $a0, $s0, 0x4
    lw $v0, 0x44($v0)
    lw $a1, 0x0($s0)
    li $a2, 0x3F
    addiu $v0, $v0, 0xEC0
    jal WorldPictureSetFrame
     sw $v0, 0x4($s0)
    lw $a1, 0x30($s0)
    addiu $s1, $s0, 0x8
    addu $a0, $s1, $zero
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x31C
    lw $v0, 0x30($s0)
    lw $v1, 0x30($s0)
    lw $a1, 0x30($s0)
    lhu $v0, 0xB94($v0)
    addiu $a0, $s0, 0x24
    sh $v0, 0x34($s0)
    lbu $v0, 0xBB8($v1)
    li $a2, 0xC
    addiu $a1, $a1, 0x44C
    jal memcpy
     sh $v0, 0x38($s0)
    lui $a2, 0x2                         # 0x00028000
    ori $a2, $a2, 0x8000
    addu $a0, $s1, $zero
    lw $v1, 0x28($s0)
    li $a1, 0x17
    li $v0, 0x1
    sh $v0, 0x3A($s0)
    addu $v1, $v1, $a2
    jal SoundAt
     sw $v1, 0x28($s0)
    lui $a0, %hi(LaidRockFall)
    jal TaskRunStep
     addiu $a0, $a0, %lo(LaidRockFall)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8004AB50 LaidRockFall
# WHAT IT DOES: The rock falls until it lands or hits another rider.
# HOW: Loses an eighth of its speed over the ground each frame. Once it lies it stays for 5400 frames.
# Entry: the task. Exit: the state of a rider who is hit.
.section .text.LaidRockFall, "ax", @progbits
.globl LaidRockFall
LaidRockFall:
    addiu $sp, $sp, -0x38
    sw $s1, 0x2C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s2, 0x30($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    addu $s0, $v0, $zero
    lbu $v0, 0x76($s0)
    bnel $v0, $zero, 7f
     addu $s0, $zero, $zero
    lh $v0, 0x3A($s1)
    beq $v0, $zero, 1f
     nop
    j 4f
     sh $zero, 0x3A($s1)
1:
    lw $a0, 0x24($s1)
    bgez $a0, 2f
     addu $v0, $a0, $zero
    addiu $v0, $a0, 0x7
2:
    lw $v1, 0x28($s1)
    lw $a1, 0x2C($s1)
    sra $v0, $v0, 3
    subu $v0, $a0, $v0
    sw $v0, 0x24($s1)
    addu $v0, $a1, $zero
    addiu $v1, $v1, -0x3000
    bgez $a1, 3f
     sw $v1, 0x28($s1)
    addiu $v0, $a1, 0x7
3:
    sra $v0, $v0, 3
    subu $v0, $a1, $v0
    sw $v0, 0x2C($s1)
    lw $v0, 0x8($s1)
    lw $a1, 0x24($s1)
    lw $v1, 0xC($s1)
    lw $a2, 0x28($s1)
    lw $a0, 0x10($s1)
    lw $a3, 0x2C($s1)
    addu $v0, $v0, $a1
    addu $v1, $v1, $a2
    addu $a0, $a0, $a3
    sw $v0, 0x8($s1)
    sw $v1, 0xC($s1)
    sw $a0, 0x10($s1)
4:
    addiu $s0, $s0, 0x30
    addu $a0, $s0, $zero
    lhu $a1, 0x34($s1)
    addiu $s2, $s1, 0x8
    jal GroundCellFind
     addu $a2, $s2, $zero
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
    beq $s0, $zero, 5f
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
    j 9f
     nop
5:
    lw $v0, 0xC($s1)
    lw $v1, 0x1C($sp)
    slt $v0, $v0, $v1
    beq $v0, $zero, 6f
     li $v0, 0x1518
    lui $a0, %hi(LaidRockLie)
    addiu $a0, $a0, %lo(LaidRockLie)
    sw $v1, 0xC($s1)
    jal TaskSetStep
     sh $v0, 0x36($s1)
6:
    addu $s0, $zero, $zero
7:
    addu $a0, $s0, $zero
8:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 8b
     addu $a0, $s0, $zero
9:
    lw $ra, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8004AD18 LaidRockLie
# WHAT IT DOES: The rock lies on the course and trips the rider who runs into it.
# HOW: Its owner is not spared any more. When fewer than 10 places for loose things are free, a rock that has lain for 900 frames or more goes at once. It blinks for its last 30 frames.
# Entry: the task. Exit: the state of a rider who is hit.
.section .text.LaidRockLie, "ax", @progbits
.globl LaidRockLie
LaidRockLie:
    addiu $sp, $sp, -0x38
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $v1, $v0, $zero
    lbu $v0, 0x76($v1)
    bne $v0, $zero, 2f
     nop
    lbu $v0, 0x5B($v1)
    sltiu $v0, $v0, 0xA
    beq $v0, $zero, 1f
     nop
    lh $v1, 0x36($s1)
    slti $v0, $v1, 0x1194
    beq $v0, $zero, 1f
     slti $v0, $v1, 0x1F
    bne $v0, $zero, 1f
     li $v0, 0x1E
    sh $v0, 0x36($s1)
1:
    lhu $v0, 0x36($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x36($s1)
2:
    lh $v0, 0x36($s1)
    bne $v0, $zero, 3f
     addiu $s2, $s1, 0x8
    jal TaskEnd
     nop
3:
    addu $a0, $s2, $zero
    li $a1, -0x1
    jal TouchFindRider
     lui $a2, 0xA                         # 0x000A0000
    addu $s3, $v0, $zero
    beq $s3, $zero, 4f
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
    j 7f
     nop
4:
    lh $v0, 0x36($s1)
    slti $v0, $v0, 0x1F
    beq $v0, $zero, 5f
     addu $s0, $zero, $zero
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 7f
     nop
5:
    addu $a0, $s0, $zero
6:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 6b
     addu $a0, $s0, $zero
7:
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8004AE58 LaidRockEnd
# WHAT IT DOES: Ends a rock.
# HOW: Gives back its place among the loose things and its pictures.
# Entry: the task. Exit: the race's free places.
.section .text.LaidRockEnd, "ax", @progbits
.globl LaidRockEnd
LaidRockEnd:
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

# @routine 8004AE94 LaidRockMake
# WHAT IT DOES: A rider lays a rock.
# HOW: Makes its task. The place among the loose things was taken when he got the item.
# Entry: the rider. Exit: nothing.
.section .text.LaidRockMake, "ax", @progbits
.globl LaidRockMake
LaidRockMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $a0, %hi(LaidRockLoad)
    addiu $a0, $a0, %lo(LaidRockLoad)
    li $a1, 0x3
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xEF
    bnel $v0, $zero, 1f
     sw $s0, 0x30($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
