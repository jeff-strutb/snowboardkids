# The boss who races on his own course: how he starts, chooses his speed,
# hops after the racing line, takes hits and is drawn. He is a rider like the
# others, with 17 limbs of his own and fewer states.

.set noreorder
.set noat
.set nomacro

# @routine 880BB2B0 CourseBossRun
# WHAT IT DOES: Runs the boss for one frame.
# HOW: Chooses his top speed: full at the start of the course; after that by the distance to the first rider, so that he holds back when he is far ahead. Every coin or item in ghost_count takes a quarter off. The top speed follows by 0x100 up or 0x80 down a frame. A hit that waits puts him in a hit state. His states then run until one says it is done. At the end the matrices of his limbs and the places others touch him at are made.
# Entry: the rider. Exit: nothing.
.section .text.CourseBossRun, "ax", @progbits
.globl CourseBossRun
CourseBossRun:
    addiu $sp, $sp, -0x70
    sw $s3, 0x64($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x6C($sp)
    sw $s4, 0x68($sp)
    sw $s2, 0x60($sp)
    sw $s1, 0x5C($sp)
    jal SceneMemory
     sw $s0, 0x58($sp)
    addu $a0, $s3, $zero
    jal ComputerAim
     addu $s4, $v0, $zero
    addiu $a0, $s3, 0x440
    addiu $a1, $s3, 0x434
    lw $v0, 0x434($s3)
    lw $t0, 0x440($s3)
    lw $v1, 0x438($s3)
    lw $t1, 0x444($s3)
    lw $a3, 0x43C($s3)
    lw $t2, 0x448($s3)
    li $a2, 0xC
    subu $v0, $v0, $t0
    subu $v1, $v1, $t1
    subu $a3, $a3, $t2
    sw $v0, 0x44C($s3)
    sw $v1, 0x450($s3)
    jal memcpy
     sw $a3, 0x454($s3)
    lhu $v0, 0xB94($s3)
    sltiu $v0, $v0, 0x16
    bne $v0, $zero, 5f
     lui $v0, 0x18                        # 0x00180000
    lw $v0, 0x10($s4)
    lw $t0, 0x434($s3)
    lw $a3, 0x438($s3)
    lw $v1, 0x43C($s3)
    lw $a0, 0x434($v0)
    lw $a1, 0x438($v0)
    lw $a2, 0x43C($v0)
    subu $a0, $t0, $a0
    subu $a1, $a3, $a1
    jal LengthOfLine
     subu $a2, $v1, $a2
    lbu $v1, 0x86($s4)
    beq $v1, $zero, 2f
     addu $a0, $v0, $zero
    lbu $v1, 0xBC4($s3)
    lui $v0, 0xE0                        # 0x00E00000
    slt $v0, $v0, $a0
    sltiu $v1, $v1, 0x1
    and $v1, $v1, $v0
    beq $v1, $zero, 1f
     addu $a0, $zero, $zero
    jal RiderTopSpeed
     li $a1, 0x8
    j 4f
     lui $v1, 0x4                         # 0x00040000
1:
    j 5f
     lui $v0, 0x18                        # 0x00180000
2:
    lbu $v1, 0xBC4($s3)
    lui $v0, 0xE0                        # 0x00E00000
    slt $v0, $v0, $a0
    sltiu $v1, $v1, 0x1
    and $v1, $v1, $v0
    beq $v1, $zero, 3f
     addu $a0, $zero, $zero
    jal RiderTopSpeed
     li $a1, 0x6
    j 4f
     li $v1, -0x8000
3:
    jal RiderTopSpeed
     li $a1, 0x6
    lui $v1, 0x1                         # 0x00018000
    ori $v1, $v1, 0x8000
4:
    addu $v0, $v0, $v1
5:
    sw $v0, 0xAA4($s3)
    lw $v0, 0xAA4($s3)
    lui $v1, 0x18                        # 0x00180000
    slt $v0, $v1, $v0
    bnel $v0, $zero, 6f
     sw $v1, 0xAA4($s3)
6:
    lbu $v0, 0xBCF($s3)
    blez $v0, 8f
     addu $a0, $zero, $zero
    addu $a1, $v0, $zero
7:
    lw $v0, 0xAA4($s3)
    addiu $a0, $a0, 0x1
    sra $v1, $v0, 2
    subu $v0, $v0, $v1
    sw $v0, 0xAA4($s3)
    slt $v0, $a0, $a1
    bne $v0, $zero, 7b
     nop
8:
    lw $v0, 0xAA4($s3)
    lw $a3, 0xAA8($s3)
    subu $a2, $v0, $a3
    slti $v0, $a2, 0x101
    beql $v0, $zero, 9f
     li $a2, 0x100
9:
    slti $v0, $a2, -0x80
    bnel $v0, $zero, 10f
     li $a2, -0x80
10:
    lui $a0, 0xFFFB                      # 0xFFFBFFFF
    lw $v1, 0xB84($s3)
    lbu $a1, 0xBBD($s3)
    ori $a0, $a0, 0xFFFF
    addu $v0, $a3, $a2
    sw $v0, 0xAA8($s3)
    li $v0, 0x3
    and $v1, $v1, $a0
    beq $a1, $v0, 13f
     sw $v1, 0xB84($s3)
    lh $v1, 0xAC2($s3)
    beq $v1, $zero, 13f
     li $v0, 0x3D
    beq $v1, $v0, 11f
     li $v0, 0x3E
    bnel $v1, $v0, 14f
     sh $zero, 0xAC2($s3)
    li $v0, 0x2
    sb $v0, 0xBBD($s3)
    j 12f
     sb $zero, 0xBBE($s3)
11:
    li $v0, 0x2
    sb $v0, 0xBBD($s3)
    li $v0, 0x1
    sb $v0, 0xBBE($s3)
12:
    sb $zero, 0xBBF($s3)
    sb $zero, 0xBC0($s3)
13:
    sh $zero, 0xAC2($s3)
14:
    lui $s0, %hi(course_boss_states)
    addiu $s0, $s0, %lo(course_boss_states)
15:
    lbu $v0, 0xBBD($s3)
    sll $v0, $v0, 2
    addu $v0, $v0, $s0
    lw $v0, 0x0($v0)
    jalr $v0
     addu $a0, $s3, $zero
    bne $v0, $zero, 15b
     addiu $s2, $s3, 0x9B0
    lhu $a1, 0xA92($s3)
    jal TurnZ
     addu $a0, $s2, $zero
    lhu $a1, 0xA8E($s3)
    lhu $a2, 0xA90($s3)
    addiu $s0, $s3, 0x990
    jal TurnXY
     addu $a0, $s0, $zero
    lhu $a1, 0xA94($s3)
    addiu $s1, $s3, 0x970
    jal TurnY
     addu $a0, $s1, $zero
    addu $a0, $s2, $zero
    addu $a1, $s0, $zero
    jal XformJoin
     addiu $a2, $sp, 0x10
    addiu $a0, $sp, 0x10
    addu $a1, $s1, $zero
    addiu $s0, $sp, 0x30
    jal XformJoin
     addu $a2, $s0, $zero
    lw $v0, 0x44($sp)
    lw $v1, 0x984($s3)
    subu $v0, $v0, $v1
    sw $v0, 0x44($sp)
    lw $v0, 0x48($sp)
    lw $v1, 0x988($s3)
    subu $v0, $v0, $v1
    sw $v0, 0x48($sp)
    lw $v0, 0x4C($sp)
    lw $v1, 0x98C($s3)
    addu $a1, $s0, $zero
    subu $v0, $v0, $v1
    sw $v0, 0x4C($sp)
    lw $a0, 0x48($s4)
    addiu $s0, $s3, 0xAD4
    addu $a2, $s0, $zero
    jal PointThroughXform
     addiu $a0, $a0, 0xF0
    addiu $a0, $s3, 0xB58
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0xC
    jal TouchAddTarget
     addiu $a0, $s3, 0xB50
    jal CourseBossLimbsMake
     addu $a0, $s3, $zero
    lw $a0, 0x48($s4)
    addiu $a1, $s3, 0x38
    addiu $a2, $s3, 0xAE4
    jal PointThroughXform
     addiu $a0, $a0, 0xFC
    lw $v0, 0xAE4($s3)
    lw $a1, 0x984($s3)
    lw $v1, 0xAE8($s3)
    lw $a2, 0x988($s3)
    lw $a0, 0xAEC($s3)
    lw $a3, 0x98C($s3)
    subu $v0, $v0, $a1
    subu $v1, $v1, $a2
    subu $a0, $a0, $a3
    sw $v0, 0xAE4($s3)
    sw $v1, 0xAE8($s3)
    sw $a0, 0xAEC($s3)
    lw $a0, 0x48($s4)
    addiu $a1, $s3, 0x344
    addiu $a2, $s3, 0xAF0
    jal PointThroughXform
     addiu $a0, $a0, 0x108
    lw $v0, 0xAF0($s3)
    lw $a1, 0x984($s3)
    lw $v1, 0xAF4($s3)
    lw $a2, 0x988($s3)
    lw $a0, 0xAF8($s3)
    lw $a3, 0x98C($s3)
    subu $v0, $v0, $a1
    subu $v1, $v1, $a2
    subu $a0, $a0, $a3
    sw $v0, 0xAF0($s3)
    sw $v1, 0xAF4($s3)
    sw $a0, 0xAF8($s3)
    lw $a0, 0x48($s4)
    addiu $a1, $s3, 0x380
    addiu $a2, $s3, 0xAFC
    jal PointThroughXform
     addiu $a0, $a0, 0x114
    lw $v0, 0xAFC($s3)
    lw $a1, 0x984($s3)
    lw $v1, 0xB00($s3)
    lw $a2, 0x988($s3)
    lw $a0, 0xB04($s3)
    lw $a3, 0x98C($s3)
    subu $v0, $v0, $a1
    subu $v1, $v1, $a2
    subu $a0, $a0, $a3
    sw $v0, 0xAFC($s3)
    sw $v1, 0xB00($s3)
    sw $a0, 0xB04($s3)
    lw $a0, 0x48($s4)
    addiu $a1, $s3, 0x3BC
    addiu $a2, $s3, 0xB08
    jal PointThroughXform
     addiu $a0, $a0, 0x120
    lw $v0, 0xB08($s3)
    lw $a1, 0x984($s3)
    lw $v1, 0xB0C($s3)
    lw $a2, 0x988($s3)
    lw $a0, 0xB10($s3)
    lw $a3, 0x98C($s3)
    subu $v0, $v0, $a1
    subu $v1, $v1, $a2
    subu $a0, $a0, $a3
    sw $v0, 0xB08($s3)
    sw $v1, 0xB0C($s3)
    sw $a0, 0xB10($s3)
    lw $a0, 0x48($s4)
    addiu $a1, $s3, 0xEC
    addiu $a2, $s3, 0xB14
    jal PointThroughXform
     addiu $a0, $a0, 0x12C
    lw $v0, 0xB14($s3)
    lw $a1, 0x984($s3)
    lw $v1, 0xB18($s3)
    lw $a2, 0x988($s3)
    lw $a0, 0xB1C($s3)
    lw $a3, 0x98C($s3)
    subu $v0, $v0, $a1
    subu $v1, $v1, $a2
    subu $a0, $a0, $a3
    sw $v0, 0xB14($s3)
    sw $v1, 0xB18($s3)
    sw $a0, 0xB1C($s3)
    lw $a0, 0x48($s4)
    addiu $a1, $s3, 0x1A0
    addiu $a2, $s3, 0xB20
    jal PointThroughXform
     addiu $a0, $a0, 0x138
    lw $v0, 0xB20($s3)
    lw $a1, 0x984($s3)
    lw $v1, 0xB24($s3)
    lw $a2, 0x988($s3)
    lw $a0, 0xB28($s3)
    lw $a3, 0x98C($s3)
    subu $v0, $v0, $a1
    subu $v1, $v1, $a2
    subu $a0, $a0, $a3
    sw $v0, 0xB20($s3)
    sw $v1, 0xB24($s3)
    sw $a0, 0xB28($s3)
    lw $ra, 0x6C($sp)
    lw $s4, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 880BB754 CourseBossSetUp
# WHAT IT DOES: Puts the boss at the start of the course.
# HOW: Takes his column from a table by his number and the row from the first ground cell, clears his transforms, gives his 17 limbs their models, sets the first pose, his sizes and his weight.
# Entry: the rider. Exit: 1, so that racing begins in the same frame.
.section .text.CourseBossSetUp, "ax", @progbits
.globl CourseBossSetUp
CourseBossSetUp:
    addiu $sp, $sp, -0x58
    sw $s2, 0x40($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x50($sp)
    sw $s5, 0x4C($sp)
    sw $s4, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s1, 0x3C($sp)
    jal SceneMemory
     sw $s0, 0x38($sp)
    addiu $s1, $s2, 0x970
    addu $a0, $s1, $zero
    lui $s0, %hi(identity_matrix)
    addiu $s0, $s0, %lo(identity_matrix)
    addu $a1, $s0, $zero
    li $a2, 0x20
    jal memcpy
     addu $s5, $v0, $zero
    addu $a0, $s1, $zero
    lhu $a1, 0xA94($s2)
    addu $s3, $zero, $zero
    jal TurnY
     addu $s4, $s2, $zero
    addiu $a0, $s2, 0x990
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    addiu $a0, $s2, 0x9B0
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    lbu $v0, 0xBB8($s2)
    addiu $s1, $s5, 0x30
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    sll $v0, $v0, 2
    lui $at, %hi(course_boss_columns)
    addu $at, $at, $v0
    lw $v0, %lo(course_boss_columns)($at)
    addiu $a2, $sp, 0x10
    addiu $a3, $sp, 0x20
    jal GroundCellEnds
     sw $v0, 0x434($s2)
    addu $a0, $s2, $zero
    addu $a1, $s1, $zero
    addu $a2, $zero, $zero
    lw $v1, 0x18($sp)
    addiu $s0, $s2, 0x434
    addu $a3, $s0, $zero
    lui $v0, 0x20                        # 0x00200000
    addu $v1, $v1, $v0
    jal GroundFindCell
     sw $v1, 0x43C($s2)
    addu $a0, $s1, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    lui $a3, 0x10                        # 0x00100000
    jal GroundHeightGet
     sh $v0, 0xB94($s2)
    addiu $a0, $s2, 0x440
    addu $a1, $s0, $zero
    li $a2, 0xC
    jal memcpy
     sw $v0, 0x438($s2)
    li $v0, 0x1000
    sw $zero, 0x44C($s2)
    sw $zero, 0x450($s2)
    sw $zero, 0x454($s2)
    sh $v0, 0xA94($s2)
1:
    addiu $a0, $s4, 0x38
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lw $v0, 0x4($s2)
    sw $v0, 0x5C($s4)
    lw $v0, 0x8($s2)
    sw $zero, 0x64($s4)
    sw $v0, 0x60($s4)
    lbu $a0, 0xBB9($s2)
    lbu $a1, 0xBBA($s2)
    sll $s0, $s3, 4
    jal RiderListsFind
     addiu $s3, $s3, 0x1
    addu $v0, $v0, $s0
    sw $v0, 0x58($s4)
    slti $v0, $s3, 0x11
    bne $v0, $zero, 1b
     addiu $s4, $s4, 0x3C
    sh $zero, 0xA8C($s2)
    lw $a0, 0x0($s2)
    addu $a1, $zero, $zero
    jal MotionBoneCount
     addu $s3, $zero, $zero
    sb $v0, 0xBB7($s2)
    andi $v0, $v0, 0xFF
    blez $v0, 3f
     lui $a1, 0x17                        # 0x00170000
    li $s0, 0x488
2:
    lw $a0, 0x0($s2)
    lh $a1, 0xA8C($s2)
    sll $a2, $s3, 16
    sra $a2, $a2, 16
    jal BoneMotionStart
     addu $a3, $s2, $s0
    lbu $v0, 0xBB7($s2)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 2b
     addiu $s0, $s0, 0x48
    lui $a1, 0x17                        # 0x00174000
3:
    ori $a1, $a1, 0x4000
    lui $v1, 0xD                         # 0x000DC000
    ori $v1, $v1, 0xC000
    lui $a0, 0x14                        # 0x00148000
    ori $a0, $a0, 0x8000
    lui $a2, 0x15                        # 0x0015E000
    lbu $a3, 0xBB8($s2)
    lbu $t0, 0xBC7($s2)
    ori $a2, $a2, 0xE000
    li $v0, 0x1
    sb $v0, 0xBBD($s2)
    lui $v0, 0xA                         # 0x000A0000
    sw $v0, 0xAE0($s2)
    lui $v0, 0x24                        # 0x00240000
    sw $v0, 0xB2C($s2)
    li $v0, 0x6
    sb $v0, 0xBB4($s2)
    addiu $v0, $s2, 0x434
    sb $zero, 0xBBE($s2)
    sw $a1, 0xB30($s2)
    sw $v1, 0xB34($s2)
    sw $v1, 0xB38($s2)
    sw $a0, 0xB3C($s2)
    sw $a0, 0xB40($s2)
    sw $v0, 0xB54($s2)
    sw $a2, 0xB64($s2)
    bne $t0, $zero, 4f
     sb $a3, 0xB68($s2)
    lbu $a0, 0xBB8($s2)
    jal ChaseCameraMake
     nop
4:
    lw $v0, 0x10($s5)
    lw $v0, 0xAA0($v0)
    lw $a0, 0x1C($s2)
    lui $v1, 0xFFFF                      # 0xFFFF0000
    addu $v0, $v0, $v1
    beq $a0, $zero, 5f
     sw $v0, 0xAA0($s2)
    lbu $v0, 0xBB8($s2)
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    lw $v0, 0x0($v0)
    addu $v0, $a0, $v0
    sw $v0, 0x28($s2)
5:
    li $v0, 0x1
    lw $ra, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 880BB9E8 CourseBossRace
# WHAT IT DOES: Runs the boss's step while he races.
# HOW: Waiting, racing or rolling out, by rider_state_kind.
# Entry: the rider. Exit: 1 when his next state shall run at once.
.section .text.CourseBossRace, "ax", @progbits
.globl CourseBossRace
CourseBossRace:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0xBBE($a0)
    sll $v0, $v0, 2
    lui $at, %hi(course_boss_race_steps)
    addu $at, $at, $v0
    lw $v0, %lo(course_boss_race_steps)($at)
    jalr $v0
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 880BBA18 CourseBossWait
# WHAT IT DOES: Keeps the boss at the start until the race begins.
# HOW: Loses an eighth of his speed a frame, with his weight on; goes over to racing when the riders may go.
# Entry: the rider. Exit: 1 when racing begins, else 0.
.section .text.CourseBossWait, "ax", @progbits
.globl CourseBossWait
CourseBossWait:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x79($v0)
    bne $v0, $zero, 1f
     addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0x1
    j 4f
     li $v0, 0x1
1:
    lw $v1, 0x44C($s0)
    bgez $v1, 2f
     addu $v0, $v1, $zero
    addiu $v0, $v1, 0x7
2:
    lw $a1, 0x454($s0)
    sra $v0, $v0, 3
    subu $v0, $v1, $v0
    sw $v0, 0x44C($s0)
    bgez $a1, 3f
     addu $v1, $a1, $zero
    addiu $v1, $a1, 0x7
3:
    addu $a0, $s0, $zero
    lw $v0, 0x450($s0)
    sra $v1, $v1, 3
    subu $v1, $a1, $v1
    sw $v1, 0x454($s0)
    li $v1, -0x8000
    addu $v0, $v0, $v1
    jal RiderMove
     sw $v0, 0x450($s0)
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
    addu $v0, $zero, $zero
4:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 880BBAB8 CourseBossRide
# WHAT IT DOES: Lets the boss race.
# HOW: Turns by at most 0x38 a frame to the point he makes for. On the ground he drops all speed to the side, as his own axes show it, and gets his push from a place of the course's list; in the air he loses a 16th. His weight is 0x10000 a frame. He is heard twice in each round of his pose, and shoots when his wait is over, more often when the race is hard.
# Entry: the rider. Exit: 1 when he goes over to rolling out, else 0.
.section .text.CourseBossRide, "ax", @progbits
.globl CourseBossRide
CourseBossRide:
    addiu $sp, $sp, -0x58
    sw $s2, 0x48($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s1, 0x44($sp)
    jal SceneMemory
     sw $s0, 0x40($sp)
    lbu $v1, 0xBC6($s2)
    beq $v1, $zero, 1f
     addu $s3, $v0, $zero
    addu $a0, $s2, $zero
    jal RiderSetPart
     li $a1, 0x2
    j 20f
     li $v0, 0x1
1:
    lw $v0, 0xB84($s2)
    lbu $a0, 0xBBF($s2)
    lui $v1, 0x4                         # 0x00040000
    or $v0, $v0, $v1
    bne $a0, $zero, 4f
     sw $v0, 0xB84($s2)
    lw $v0, 0x50($s3)
    sltiu $v0, $v0, 0x1E
    beq $v0, $zero, 2f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 2
    addiu $v0, $v0, 0x5A
    j 3f
     sw $v0, 0xB8C($s2)
2:
    jal RandomNext
     nop
    lw $v1, 0xB8C($s2)
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 1
    addu $v1, $v1, $v0
    sw $v1, 0xB8C($s2)
3:
    lbu $v1, 0xBBF($s2)
    ori $v0, $zero, 0xFFFF
    sw $zero, 0xB90($s2)
    sh $v0, 0xA8C($s2)
    addiu $v1, $v1, 0x1
    sb $v1, 0xBBF($s2)
4:
    lw $a0, 0xA7C($s2)
    lw $a1, 0xA84($s2)
    lw $a2, 0x434($s2)
    jal DirectionBetween
     lw $a3, 0x43C($s2)
    lhu $a0, 0xA94($s2)
    subu $v0, $v0, $a0
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 5f
     addu $a1, $v1, $zero
    ori $a1, $v1, 0xE000
5:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x39
    beql $v0, $zero, 6f
     li $a1, 0x38
6:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x38
    bnel $v0, $zero, 7f
     li $a1, -0x38
7:
    lw $v0, 0xB84($s2)
    addu $a1, $a0, $a1
    andi $v0, $v0, 0x1
    bne $v0, $zero, 9f
     sh $a1, 0xA94($s2)
    addiu $s0, $s2, 0x970
    addu $a0, $s0, $zero
    jal TurnY
     andi $a1, $a1, 0xFFFF
    addiu $a0, $s2, 0x990
    addu $a1, $s0, $zero
    jal TurnJoin
     addiu $a2, $sp, 0x10
    addiu $s1, $s2, 0x44C
    addu $a0, $s1, $zero
    addiu $a1, $sp, 0x10
    addiu $s0, $sp, 0x30
    jal PointTurnBack
     addu $a2, $s0, $zero
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    addu $a2, $s1, $zero
    jal PointTurn
     sw $zero, 0x30($sp)
    lw $a0, 0x48($s3)
    addiu $a1, $sp, 0x10
    addu $a2, $s0, $zero
    jal PointTurn
     addiu $a0, $a0, 0x144
    lw $v0, 0x34($sp)
    bgtzl $v0, 8f
     sw $zero, 0x34($sp)
8:
    lw $v0, 0x44C($s2)
    lw $v1, 0x30($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x44C($s2)
    lw $v0, 0x450($s2)
    lw $v1, 0x34($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x450($s2)
    lw $v0, 0x454($s2)
    lw $v1, 0x38($sp)
    j 12f
     addu $v0, $v0, $v1
9:
    lw $v1, 0x44C($s2)
    bgez $v1, 10f
     addu $v0, $v1, $zero
    addiu $v0, $v1, 0xF
10:
    lw $a0, 0x454($s2)
    sra $v0, $v0, 4
    subu $v0, $v1, $v0
    sw $v0, 0x44C($s2)
    bgez $a0, 11f
     addu $v0, $a0, $zero
    addiu $v0, $a0, 0xF
11:
    sra $v0, $v0, 4
    subu $v0, $a0, $v0
12:
    sw $v0, 0x454($s2)
    lw $v0, 0x450($s2)
    bgtzl $v0, 13f
     sw $zero, 0x450($s2)
13:
    lw $v0, 0x450($s2)
    addu $a0, $s2, $zero
    lui $v1, 0xFFFF                      # 0xFFFF0000
    addu $v0, $v0, $v1
    jal RiderMove
     sw $v0, 0x450($s2)
    addu $a0, $s2, $zero
    jal RiderMoveRepeat
     li $a1, 0x1
    bnel $v0, $zero, 14f
     sw $zero, 0xB90($s2)
14:
    lw $v0, 0xB90($s2)
    addiu $v0, $v0, 0x1
    xori $v1, $v0, 0x4
    sltiu $v1, $v1, 0x1
    sw $v0, 0xB90($s2)
    xori $v0, $v0, 0xC
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 15f
     addiu $a0, $s2, 0x434
    jal SoundAt
     li $a1, 0x49
15:
    lw $v0, 0xB8C($s2)
    bne $v0, $zero, 18f
     addiu $v0, $v0, -0x1
    jal BossBombMake
     addu $a0, $s2, $zero
    lbu $v0, 0x86($s3)
    beq $v0, $zero, 16f
     nop
    jal RandomNext
     nop
    lw $v1, 0xB8C($s2)
    andi $v0, $v0, 0xFF
    j 17f
     srl $v0, $v0, 4
16:
    jal RandomNext
     nop
    lw $v1, 0xB8C($s2)
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 2
17:
    addiu $v1, $v1, 0xF
    addu $v1, $v1, $v0
    j 19f
     sw $v1, 0xB8C($s2)
18:
    sw $v0, 0xB8C($s2)
19:
    addu $v0, $zero, $zero
20:
    lw $ra, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 880BBD98 CourseBossRollOut
# WHAT IT DOES: Lets the boss roll out behind the goal.
# HOW: Loses an eighth of his speed a frame, with his weight on.
# Entry: the rider. Exit: 0.
.section .text.CourseBossRollOut, "ax", @progbits
.globl CourseBossRollOut
CourseBossRollOut:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $v1, 0x44C($s0)
    bgez $v1, 1f
     addu $v0, $v1, $zero
    addiu $v0, $v1, 0x7
1:
    lw $a1, 0x454($s0)
    sra $v0, $v0, 3
    subu $v0, $v1, $v0
    sw $v0, 0x44C($s0)
    bgez $a1, 2f
     addu $v1, $a1, $zero
    addiu $v1, $a1, 0x7
2:
    addu $a0, $s0, $zero
    lw $v0, 0x450($s0)
    sra $v1, $v1, 3
    subu $v1, $a1, $v1
    sw $v1, 0x454($s0)
    li $v1, -0x8000
    addu $v0, $v0, $v1
    jal RiderMove
     sw $v0, 0x450($s0)
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 880BBE1C CourseBossHit
# WHAT IT DOES: Runs the boss's step while a hit holds him.
# HOW: Squashed or thrown, by rider_state_kind.
# Entry: the rider. Exit: 1 when his next state shall run at once.
.section .text.CourseBossHit, "ax", @progbits
.globl CourseBossHit
CourseBossHit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0xBBE($a0)
    sll $v0, $v0, 2
    lui $at, %hi(course_boss_hits)
    addu $at, $at, $v0
    lw $v0, %lo(course_boss_hits)($at)
    jalr $v0
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 880BBE4C CourseBossSquashed
# WHAT IT DOES: Holds the boss while he is squashed flat.
# HOW: Stands still for 60 frames at a 16th of his height and comes up to half of it in three steps. Then he races on.
# Entry: the rider. Exit: 0.
.section .text.CourseBossSquashed, "ax", @progbits
.globl CourseBossSquashed
CourseBossSquashed:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v1, 0xBBF($s0)
    bne $v1, $zero, 2f
     addiu $v1, $v1, 0x1
    lw $v0, 0x450($s0)
    sb $v1, 0xBBF($s0)
    li $v1, 0x1
    blez $v0, 1f
     sw $v1, 0xB8C($s0)
    sw $zero, 0x450($s0)
1:
    addiu $a0, $s0, 0x434
    jal SoundAt
     li $a1, 0x21
2:
    lw $v0, 0xB8C($s0)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 3f
     sw $v0, 0xB8C($s0)
    lbu $v0, 0xBC0($s0)
    lbu $v1, 0xBC0($s0)
    sll $v0, $v0, 2
    lui $at, %hi(course_boss_squash)
    addu $at, $at, $v0
    lh $v0, %lo(course_boss_squash)($at)
    sll $v1, $v1, 2
    sw $v0, 0xB8C($s0)
    lbu $v0, 0xBC0($s0)
    lui $at, %hi(course_boss_squash+0x2)
    addu $at, $at, $v1
    lhu $v1, %lo(course_boss_squash+0x2)($at)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBC0($s0)
    sh $v1, 0xB9E($s0)
3:
    lw $v1, 0x450($s0)
    addu $a0, $s0, $zero
    li $v0, 0x10
    sw $v0, 0xB88($s0)
    li $v0, -0x8000
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addu $v1, $v1, $v0
    jal RiderMove
     sw $v1, 0x450($s0)
    lw $v1, 0xB8C($s0)
    li $v0, -0x1
    bne $v1, $v0, 4f
     addu $v0, $zero, $zero
    li $v0, 0x1
    sw $zero, 0xB88($s0)
    sb $v0, 0xBBD($s0)
    sb $v0, 0xBBE($s0)
    sb $zero, 0xBBF($s0)
    sb $zero, 0xBC0($s0)
    addu $v0, $zero, $zero
4:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 880BBF3C CourseBossThrown
# WHAT IT DOES: Throws the boss up after a hit.
# HOW: Goes straight up at 0x80000 and falls with his weight; when he is on the ground again he races on.
# Entry: the rider. Exit: 0.
.section .text.CourseBossThrown, "ax", @progbits
.globl CourseBossThrown
CourseBossThrown:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 1f
     addiu $a0, $s0, 0x434
    lbu $v0, 0xBBF($s0)
    li $a1, 0x21
    ori $v1, $zero, 0xFFFF
    sh $v1, 0xA8C($s0)
    lui $v1, 0x8                         # 0x00080000
    sw $v1, 0x450($s0)
    addiu $v0, $v0, 0x1
    jal SoundAt
     sb $v0, 0xBBF($s0)
1:
    lw $v1, 0x450($s0)
    addu $a0, $s0, $zero
    li $v0, 0x200
    sw $v0, 0xB88($s0)
    li $v0, -0x8000
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addu $v1, $v1, $v0
    jal RiderMove
     sw $v1, 0x450($s0)
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     li $a1, 0x2
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 2f
     addu $v0, $zero, $zero
    li $v0, 0x1
    sw $zero, 0xB88($s0)
    sb $v0, 0xBBD($s0)
    sb $v0, 0xBBE($s0)
    sb $zero, 0xBBF($s0)
    sb $zero, 0xBC0($s0)
    addu $v0, $zero, $zero
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 880BBFEC CourseBossPlaceSettle
# WHAT IT DOES: Sets the boss's place against the course after all riders have moved.
# HOW: Keeps the place he is drawn at, finds his ground cell, lets the walls push him back and reads the surface and the light he is on.
# Entry: the rider. Exit: nothing.
.section .text.CourseBossPlaceSettle, "ax", @progbits
.globl CourseBossPlaceSettle
CourseBossPlaceSettle:
    addiu $sp, $sp, -0x78
    sw $s1, 0x6C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x74($sp)
    sw $s2, 0x70($sp)
    jal SceneMemory
     sw $s0, 0x68($sp)
    addiu $a0, $s1, 0x984
    addiu $s2, $s1, 0x434
    addu $a1, $s2, $zero
    li $a2, 0xC
    jal memcpy
     addu $s0, $v0, $zero
    addu $a0, $s1, $zero
    lhu $a2, 0xB94($s1)
    addiu $s0, $s0, 0x30
    addu $a1, $s0, $zero
    jal GroundFindCell
     addu $a3, $s2, $zero
    addu $a0, $s0, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s2, $zero
    lui $a3, 0x18                        # 0x00187000
    ori $a3, $a3, 0x7000
    sh $v0, 0xB94($s1)
    addiu $v0, $sp, 0x38
    jal GroundWallsPush
     sw $v0, 0x10($sp)
    lw $v0, 0x434($s1)
    lw $v1, 0x38($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x434($s1)
    lw $v0, 0x43C($s1)
    lw $v1, 0x40($sp)
    addu $a0, $s1, $zero
    addu $v0, $v0, $v1
    jal BossLayOnGround
     sw $v0, 0x43C($s1)
    lw $v0, 0xB84($s1)
    lui $v1, 0x1                         # 0x00010000
    and $v0, $v0, $v1
    beq $v0, $zero, 1f
     addu $a0, $s0, $zero
    j 2f
     sb $zero, 0xBC9($s1)
1:
    addu $a2, $s2, $zero
    lhu $a1, 0xB94($s1)
    addiu $a3, $s1, 0xBC9
    addiu $v0, $s1, 0xBCC
    jal GroundKindGet
     sw $v0, 0x10($sp)
    lbu $v0, 0xBC9($s1)
    lbu $v1, 0xBC9($s1)
    srl $v0, $v0, 4
    andi $v1, $v1, 0xF
    sb $v0, 0xBCA($s1)
    sb $v1, 0xBC9($s1)
2:
    lw $ra, 0x74($sp)
    lw $s2, 0x70($sp)
    lw $s1, 0x6C($sp)
    lw $s0, 0x68($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 880BC0E8 CourseBossLimbsMake
# WHAT IT DOES: Makes the matrices of the boss's limbs.
# HOW: Goes down the list of joints of his pose: each limb's turn is taken on the limb it hangs on. Limbs that hang on the body itself are pressed flat while he is squashed.
# Entry: the rider. Exit: nothing.
.section .text.CourseBossLimbsMake, "ax", @progbits
.globl CourseBossLimbsMake
CourseBossLimbsMake:
    addiu $sp, $sp, -0x70
    sw $s1, 0x5C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x6C($sp)
    sw $s4, 0x68($sp)
    sw $s3, 0x64($sp)
    sw $s2, 0x60($sp)
    sw $s0, 0x58($sp)
    lw $a0, 0x0($s1)
    lh $a1, 0xA8C($s1)
    jal MotionLinksFind
     addiu $s0, $s1, 0x9F0
    addiu $a0, $s1, 0x990
    addiu $a1, $s1, 0x970
    addu $a2, $s0, $zero
    jal XformJoin
     addu $s3, $v0, $zero
    addiu $a0, $s1, 0x9B0
    addu $a1, $s0, $zero
    jal XformJoin
     addiu $a2, $s1, 0x950
    lbu $v0, 0xBB7($s1)
    blez $v0, 6f
     addu $s2, $zero, $zero
    addiu $s4, $sp, 0x30
    addu $s0, $s3, $zero
1:
    lbu $v1, 0x1($s0)
    li $v0, 0xFF
    bne $v1, $v0, 3f
     sll $a1, $v1, 4
    lw $v0, 0xB88($s1)
    andi $v0, $v0, 0x10
    beq $v0, $zero, 2f
     addu $a0, $s4, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lhu $v0, 0xB9E($s1)
    sh $v0, 0x38($sp)
    lbu $v0, 0x0($s0)
    addu $a1, $s4, $zero
    addiu $a2, $sp, 0x10
    sll $a0, $v0, 3
    addu $a0, $a0, $v0
    sll $a0, $a0, 3
    addu $a0, $a0, $s1
    jal XformJoin
     addiu $a0, $a0, 0x4A8
    lbu $v0, 0x0($s0)
    addiu $a0, $sp, 0x10
    j 5f
     addiu $a1, $s1, 0x950
2:
    lbu $v0, 0x0($s0)
    j 4f
     addiu $a1, $s1, 0x950
3:
    lbu $v0, 0x0($s0)
    subu $a1, $a1, $v1
    sll $a1, $a1, 2
    addiu $a1, $a1, 0x38
    addu $a1, $s1, $a1
4:
    sll $a0, $v0, 3
    addu $a0, $a0, $v0
    sll $a0, $a0, 3
    addu $a0, $a0, $s1
    addiu $a0, $a0, 0x4A8
5:
    sll $a2, $v0, 4
    subu $a2, $a2, $v0
    sll $a2, $a2, 2
    addiu $a2, $a2, 0x38
    jal XformJoin
     addu $a2, $s1, $a2
    lbu $v0, 0xBB7($s1)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x2
6:
    lw $ra, 0x6C($sp)
    lw $s4, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 880BC23C CourseBossDraw
# WHAT IT DOES: Draws the boss in the four views.
# HOW: Makes the limbs' matrices; when the ground gives him a tint he is drawn in its two colours.
# Entry: the rider. Exit: nothing.
.section .text.CourseBossDraw, "ax", @progbits
.globl CourseBossDraw
CourseBossDraw:
    addiu $sp, $sp, -0xB0
    sw $s1, 0xA4($sp)
    addu $s1, $a0, $zero
    sw $ra, 0xA8($sp)
    jal SceneMemory
     sw $s0, 0xA0($sp)
    jal CourseBossLimbsMake
     addu $a0, $s1, $zero
    lbu $v0, 0xBCC($s1)
    srl $v0, $v0, 4
    bne $v0, $zero, 2f
     sll $v1, $v0, 3
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
1:
    lbu $a2, 0xBB7($s1)
    addiu $a1, $s1, 0x38
    jal ModelRowShow
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 1b
     addu $a0, $s0, $zero
    j 4f
     nop
2:
    lui $v0, %hi(rider_shades)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades)($v0)
    sb $v0, 0x6C($s1)
    lui $v0, %hi(rider_shades+0x1)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x1)($v0)
    sb $v0, 0x6D($s1)
    lui $v0, %hi(rider_shades+0x2)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x2)($v0)
    sb $v0, 0x6E($s1)
    lui $v0, %hi(rider_shades+0x4)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x4)($v0)
    sb $v0, 0x70($s1)
    lui $v0, %hi(rider_shades+0x5)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x5)($v0)
    sb $v0, 0x71($s1)
    lui $v0, %hi(rider_shades+0x6)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x6)($v0)
    addu $s0, $zero, $zero
    sb $v0, 0x72($s1)
    addu $a0, $s0, $zero
3:
    lbu $a2, 0xBB7($s1)
    addiu $a1, $s1, 0x38
    jal LitModelShow
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
4:
    lw $ra, 0xA8($sp)
    lw $s1, 0xA4($sp)
    lw $s0, 0xA0($sp)
    jr $ra
     addiu $sp, $sp, 0xB0

# @routine 880BC330 CourseBossShadow
# WHAT IT DOES: Lays the boss's shadow on the ground and draws it in the four views.
# HOW: Nine points round him are each set to the height of the ground below them.
# Entry: the rider. Exit: nothing.
.section .text.CourseBossShadow, "ax", @progbits
.globl CourseBossShadow
CourseBossShadow:
    addiu $sp, $sp, -0x30
    sw $s4, 0x20($sp)
    addu $s4, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s1, $zero, $zero
    addiu $s5, $v0, 0x30
    li $s3, 0xA10
    addu $s2, $s4, $zero
1:
    lw $v0, 0x984($s4)
    lui $v1, %hi(course_boss_shadow-0xA10)
    addu $v1, $v1, $s3
    lw $v1, %lo(course_boss_shadow-0xA10)($v1)
.globl CourseBossShadow_plus_48
CourseBossShadow_plus_48:
    addu $a0, $s4, $zero
    addu $a1, $s5, $zero
    addu $v0, $v0, $v1
    sw $v0, 0xA10($s2)
    lw $v0, 0x98C($s4)
    lui $v1, %hi(D_880BC494-0xA10)
    addu $v1, $v1, $s3
    lw $v1, %lo(D_880BC494-0xA10)($v1)
    addu $s0, $s4, $s3
    addu $a3, $s0, $zero
    addu $v0, $v0, $v1
    sw $v0, 0xA18($s2)
    lhu $a2, 0xB94($s4)
    addiu $s1, $s1, 0x1
    jal GroundFindCell
     addiu $s3, $s3, 0xC
    addu $a0, $s5, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    sw $v0, 0xA14($s2)
    slti $v0, $s1, 0x9
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0xC
    li $v0, 0x1
    sb $v0, 0xBC1($s4)
    addu $s1, $zero, $zero
    andi $a0, $s1, 0xFFFF
2:
    li $a1, 0x1
    lui $a2, %hi(RiderShadowDraw)
    addiu $a2, $a2, %lo(RiderShadowDraw)
    jal DrawAdd
     addu $a3, $s4, $zero
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x4
    bne $v0, $zero, 2b
     andi $a0, $s1, 0xFFFF
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30
