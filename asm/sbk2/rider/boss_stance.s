# How a boss lies on the ground, and the way along the course.

.set noreorder
.set noat
.set nomacro

# @routine 8005C868 BossLayOnGround
# WHAT IT DOES: Lays a boss on the ground.
# HOW: Puts him on it when he is below, lifts his three points out of it, and takes the normal of the plane through them. Seen from the way he goes, that gives how he tips forward and how he leans.
# Entry: the boss. Exit: nothing; his place, his angles and flag 1.
.section .text.BossLayOnGround, "ax", @progbits
.globl BossLayOnGround
BossLayOnGround:
    addiu $sp, $sp, -0xE8
    sw $s3, 0xD4($sp)
    addu $s3, $a0, $zero
    sw $ra, 0xE0($sp)
    sw $s5, 0xDC($sp)
    sw $s4, 0xD8($sp)
    sw $s2, 0xD0($sp)
    sw $s1, 0xCC($sp)
    sw $s0, 0xC8($sp)
    lw $v0, 0xB84($s3)
    ori $v0, $v0, 0x1
    jal SceneMemory
     sw $v0, 0xB84($s3)
    addu $s5, $v0, $zero
    addiu $a0, $s5, 0x30
    lhu $a1, 0xB94($s3)
    addiu $s0, $s3, 0x434
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    lw $v1, 0x438($s3)
    addu $a0, $v0, $zero
    slt $v1, $a0, $v1
    bnel $v1, $zero, 1f
     addiu $a0, $s3, 0x984
    lw $v0, 0xB84($s3)
    li $v1, -0x2
    sw $a0, 0x438($s3)
    and $v0, $v0, $v1
    sw $v0, 0xB84($s3)
    addiu $a0, $s3, 0x984
1:
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0xC
    lhu $a1, 0xA94($s3)
    addiu $s0, $s3, 0x970
    jal TurnY
     addu $a0, $s0, $zero
    addiu $a0, $s3, 0x990
    addu $a1, $s0, $zero
    addiu $s0, $sp, 0x78
    jal XformJoin
     addu $a2, $s0, $zero
    addiu $a0, $s3, 0x9B0
    addu $a1, $s0, $zero
    jal XformJoin
     addiu $a2, $sp, 0x58
    lbu $v1, 0xBD9($s3)
    li $v0, 0x2
    beq $v1, $v0, 4f
     slti $v0, $v1, 0x3
    beq $v0, $zero, 2f
     li $v0, 0x1
    beq $v1, $v0, 3f
     addu $s4, $zero, $zero
    j 6f
     nop
2:
    li $v0, 0x3
    beq $v1, $v0, 5f
     addu $s4, $zero, $zero
    j 6f
     nop
3:
    lui $s1, %hi(first_boss_feet)
    j 6f
     addiu $s1, $s1, %lo(first_boss_feet)
4:
    lui $s1, %hi(second_boss_feet)
    addiu $s1, $s1, %lo(second_boss_feet)
    j 6f
     addu $s4, $zero, $zero
5:
    lui $s1, %hi(third_boss_feet)
    addiu $s1, $s1, %lo(third_boss_feet)
6:
    addiu $s2, $sp, 0x30
    addu $s0, $s1, $zero
7:
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x58
    jal PointThroughXform
     addu $a2, $s2, $zero
    addiu $s2, $s2, 0xC
    addiu $s4, $s4, 0x1
    slti $v0, $s4, 0x3
    bne $v0, $zero, 7b
     addiu $s0, $s0, 0xC
    addu $s4, $zero, $zero
    addiu $s2, $s5, 0x30
    addiu $s0, $sp, 0x30
8:
    addu $a0, $s3, $zero
    lhu $a2, 0xB94($s3)
    addu $a1, $s2, $zero
    jal GroundFindCell
     addu $a3, $s0, $zero
    addu $a0, $s2, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    lw $v1, 0x4($s0)
    slt $v1, $v1, $v0
    bnel $v1, $zero, 9f
     sw $v0, 0x4($s0)
9:
    addiu $s4, $s4, 0x1
    slti $v0, $s4, 0x3
    bne $v0, $zero, 8b
     addiu $s0, $s0, 0xC
    lw $a1, 0x3C($sp)
    lw $v0, 0x30($sp)
    subu $a1, $a1, $v0
    mult $a1, $a1
    lw $a0, 0x40($sp)
    lw $v0, 0x34($sp)
    mfhi $t0
    mflo $t1
    subu $a0, $a0, $v0
    nop
    mult $a0, $a0
    lw $v1, 0x38($sp)
    lw $v0, 0x44($sp)
    mfhi $a2
    mflo $a3
    subu $v0, $v0, $v1
    nop
    mult $v0, $v0
    mfhi $t6
    mflo $t7
    sw $t6, 0xC0($sp)
    sw $t7, 0xC4($sp)
    lw $t6, 0xC0($sp)
    lw $t7, 0xC4($sp)
    sw $a1, 0x3C($sp)
    sw $a0, 0x40($sp)
    sw $v0, 0x44($sp)
    addu $a1, $t1, $a3
    sltu $v0, $a1, $a3
    addu $a0, $t0, $a2
    addu $a0, $a0, $v0
    addu $a1, $a1, $t7
    sltu $v0, $a1, $t7
    addu $a0, $a0, $t6
    jal SquareRootLong
     addu $a0, $a0, $v0
    lw $v1, 0x3C($sp)
    li $s2, 0x2000
    mult $v1, $s2
    addu $s1, $v0, $zero
    mfhi $t6
    mflo $t7
    sw $t6, 0xC0($sp)
    sw $t7, 0xC4($sp)
    lw $a0, 0xC0($sp)
    lw $a1, 0xC4($sp)
    sra $s0, $v0, 31
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    lw $a0, 0x40($sp)
    mult $a0, $s2
    mfhi $t6
    mflo $t7
    sw $t6, 0xC0($sp)
    sw $t7, 0xC4($sp)
    lw $a0, 0xC0($sp)
    lw $a1, 0xC4($sp)
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    jal __divdi3
     sw $v1, 0x3C($sp)
    lw $a0, 0x44($sp)
    mult $a0, $s2
    mfhi $t6
    mflo $t7
    sw $t6, 0xC0($sp)
    sw $t7, 0xC4($sp)
    lw $a0, 0xC0($sp)
    lw $a1, 0xC4($sp)
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    jal __divdi3
     sw $v1, 0x40($sp)
    lw $a3, 0x48($sp)
    lw $a0, 0x30($sp)
    subu $a3, $a3, $a0
    mult $a3, $a3
    lw $a2, 0x4C($sp)
    lw $a0, 0x34($sp)
    mfhi $t2
    mflo $t3
    subu $a2, $a2, $a0
    nop
    mult $a2, $a2
    lw $a1, 0x50($sp)
    lw $a0, 0x38($sp)
    mfhi $t0
    mflo $t1
    subu $a1, $a1, $a0
    nop
    mult $a1, $a1
    mfhi $t6
    mflo $t7
    sw $t6, 0xC0($sp)
    sw $t7, 0xC4($sp)
    lw $t6, 0xC0($sp)
    lw $t7, 0xC4($sp)
    sw $v1, 0x44($sp)
    sw $a3, 0x48($sp)
    sw $a2, 0x4C($sp)
    sw $a1, 0x50($sp)
    addu $a1, $t3, $t1
    sltu $v0, $a1, $t1
    addu $a0, $t2, $t0
    addu $a0, $a0, $v0
    addu $a1, $a1, $t7
    sltu $v0, $a1, $t7
    addu $a0, $a0, $t6
    jal SquareRootLong
     addu $a0, $a0, $v0
    lw $v1, 0x48($sp)
    mult $v1, $s2
    addu $s1, $v0, $zero
    mfhi $t6
    mflo $t7
    sw $t6, 0xC0($sp)
    sw $t7, 0xC4($sp)
    lw $a0, 0xC0($sp)
    lw $a1, 0xC4($sp)
    sra $s0, $v0, 31
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    lw $a0, 0x4C($sp)
    mult $a0, $s2
    mfhi $t6
    mflo $t7
    sw $t6, 0xC0($sp)
    sw $t7, 0xC4($sp)
    lw $a0, 0xC0($sp)
    lw $a1, 0xC4($sp)
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    addu $s4, $v0, $zero
    jal __divdi3
     addu $s5, $v1, $zero
    lw $a0, 0x50($sp)
    mult $a0, $s2
    mfhi $t6
    mflo $t7
    sw $t6, 0xC0($sp)
    sw $t7, 0xC4($sp)
    lw $a0, 0xC0($sp)
    lw $a1, 0xC4($sp)
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    addu $s0, $v0, $zero
    jal __divdi3
     addu $s1, $v1, $zero
    lw $a2, 0x44($sp)
    addu $a3, $s1, $zero
    mult $a3, $a2
    mflo $t0
    lw $t2, 0x40($sp)
    addu $a1, $v1, $zero
    mult $a1, $t2
    mflo $t3
    lw $t1, 0x3C($sp)
    nop
    mult $a1, $t1
    mflo $a1
    addu $a0, $s5, $zero
    nop
    mult $a0, $a2
    mflo $a2
    nop
    nop
    mult $a0, $t2
    mflo $a0
    nop
    nop
    mult $a3, $t1
    mflo $a3
    subu $t0, $t0, $t3
    nop
    mult $t0, $t0
    mfhi $t4
    mflo $t5
    subu $a1, $a1, $a2
    nop
    mult $a1, $a1
    mfhi $t2
    mflo $t3
    subu $a0, $a0, $a3
    nop
    mult $a0, $a0
    mfhi $t6
    mflo $t7
    sw $t6, 0xC0($sp)
    sw $t7, 0xC4($sp)
    lw $t6, 0xC0($sp)
    lw $t7, 0xC4($sp)
    sw $s5, 0x48($sp)
    sw $s1, 0x4C($sp)
    sw $v1, 0x50($sp)
    sw $t0, 0x10($sp)
    sw $a1, 0x14($sp)
    sw $a0, 0x18($sp)
    addu $a1, $t5, $t3
    sltu $v0, $a1, $t3
    addu $a0, $t4, $t2
    addu $a0, $a0, $v0
    addu $a1, $a1, $t7
    sltu $v0, $a1, $t7
    addu $a0, $a0, $t6
    jal SquareRootLong
     addu $a0, $a0, $v0
    lw $v1, 0x10($sp)
    mult $v1, $s2
    addu $s1, $v0, $zero
    mfhi $t6
    mflo $t7
    sw $t6, 0xC0($sp)
    sw $t7, 0xC4($sp)
    lw $a0, 0xC0($sp)
    lw $a1, 0xC4($sp)
    sra $s0, $v0, 31
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    lw $a0, 0x14($sp)
    mult $a0, $s2
    mfhi $t6
    mflo $t7
    sw $t6, 0xC0($sp)
    sw $t7, 0xC4($sp)
    lw $a0, 0xC0($sp)
    lw $a1, 0xC4($sp)
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    jal __divdi3
     sw $v1, 0x10($sp)
    lw $a0, 0x18($sp)
    mult $a0, $s2
    mfhi $t6
    mflo $t7
    sw $t6, 0xC0($sp)
    sw $t7, 0xC4($sp)
    lw $a0, 0xC0($sp)
    lw $a1, 0xC4($sp)
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    jal __divdi3
     sw $v1, 0x14($sp)
    addiu $a0, $sp, 0x10
    addiu $a1, $s3, 0x970
    addiu $a2, $sp, 0x20
    jal PointTurnBack
     sw $v1, 0x18($sp)
    lw $a1, 0x24($sp)
    lw $a0, 0x28($sp)
    jal DirectionOfLine
     subu $a1, $zero, $a1
    subu $v0, $zero, $v0
    andi $v0, $v0, 0x1FFF
    sh $v0, 0xA8E($s3)
    lw $v0, 0x24($sp)
    mult $v0, $v0
    lw $v0, 0x28($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t6
    mflo $t7
    sw $t6, 0xC0($sp)
    sw $t7, 0xC4($sp)
    addu $a1, $a1, $t7
    sltu $v0, $a1, $t7
    addu $a0, $a0, $t6
    jal SquareRootLong
     addu $a0, $a0, $v0
    lw $a0, 0x20($sp)
    subu $a1, $zero, $v0
    jal DirectionOfLine
     subu $a0, $zero, $a0
    addiu $a0, $s3, 0x990
    lhu $a1, 0xA8E($s3)
    subu $v0, $zero, $v0
    andi $v0, $v0, 0x1FFF
    jal TurnX
     sh $v0, 0xA92($s3)
    lw $ra, 0xE0($sp)
    lw $s5, 0xDC($sp)
    lw $s4, 0xD8($sp)
    lw $s3, 0xD4($sp)
    lw $s2, 0xD0($sp)
    lw $s1, 0xCC($sp)
    lw $s0, 0xC8($sp)
    jr $ra
     addiu $sp, $sp, 0xE8

# @routine 8005CE98 CourseWayAt
# WHAT IT DOES: Finds the way along the course where a rider is.
# HOW: From one corner of his cell to the one before it. On the last cells it is the way from the goal to him, or on the last lap across the cell. Turned round for one whose flag 2 is set.
# Entry: the rider. Exit: the way.
.section .text.CourseWayAt, "ax", @progbits
.globl CourseWayAt
CourseWayAt:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lhu $v1, 0xB94($s0)
    addu $a1, $v0, $zero
    lw $a0, 0x3C($a1)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $a0, $v0, $a0
    lh $v0, 0x0($a0)
    bgez $v0, 2f
     nop
    lbu $v1, 0x74($a1)
    lbu $v0, 0xBC5($s0)
    bne $v1, $v0, 1f
     nop
    lhu $v1, 0x1C($a0)
    lw $a2, 0x34($a1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a2
    lhu $v1, 0x16($a0)
    lh $a0, 0x0($v0)
    lh $a1, 0x4($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a2
    lh $a2, 0x0($v0)
    jal DirectionBetween
     lh $a3, 0x4($v0)
    j 4f
     addiu $v0, $v0, 0x800
1:
    lbu $a0, 0x5C($a1)
    jal CourseFactsFind
     nop
    lw $a0, 0x0($v0)
    lw $a1, 0x4($v0)
    lw $a2, 0x434($s0)
    j 3f
     lw $a3, 0x43C($s0)
2:
    lhu $v1, 0x16($a0)
    lw $a2, 0x34($a1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a2
    lhu $v1, 0x1C($a0)
    lh $a0, 0x0($v0)
    lh $a1, 0x4($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a2
    lh $a2, 0x0($v0)
    lh $a3, 0x4($v0)
3:
    jal DirectionBetween
     nop
    lw $v1, 0xB84($s0)
    andi $v1, $v1, 0x2
    bnel $v1, $zero, 4f
     addiu $v0, $v0, 0x1000
4:
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
