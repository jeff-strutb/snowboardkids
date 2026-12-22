# A rider and the course after he has moved: kept out of the walls, laid on the
# snow, and told what he rides on.

.set noreorder
.set noat
.set nomacro

# @routine 820B82D8 RiderSettle
# WHAT IT DOES: Settles a rider against the course after his state has moved him: other riders and walls push him out, a hard knock throws
#   him back, he is laid on the snow, and what kind of ground he is on is read.
# HOW: When the course moved him he is at a wall. If that was more than PUSH_LEAST the way he was pushed is seen from him: from one side
#   or the other, at some speed, he is thrown back. For that his speed is split along the wall and into it, the part into the wall turned
#   round and held to PUSH_BACK_MOST. He may not get more than JUMP_ROOM above the ground. ground_kind is the kind of ground, ground_echo what its
#   byte holds beside, and after three frames on kind 1 or at once on kind 2 something is done about it.
# Entry: the rider. Exit: nothing.
# @table 820BB248 RiderSettle_table
.section .text.RiderSettle, "ax", @progbits
.globl RiderSettle
RiderSettle:
    addiu $sp, $sp, -0xA8
    sw $s3, 0x8C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0xA4($sp)
    sw $fp, 0xA0($sp)
    sw $s7, 0x9C($sp)
    sw $s6, 0x98($sp)
    sw $s5, 0x94($sp)
    sw $s4, 0x90($sp)
    sw $s2, 0x88($sp)
    sw $s1, 0x84($sp)
    jal SceneMemory
     sw $s0, 0x80($sp)
    sw $v0, 0x6C($sp)
    lbu $v1, 0x7A($v0)
    sltiu $v0, $v1, 0x9
    beq $v0, $zero, 1f
     sll $v0, $v1, 2
    lui $at, %hi(RiderSettle_table)
    addu $at, $at, $v0
    lw $v0, %lo(RiderSettle_table)($at)
    jr $v0
     nop
1:
    jal TouchRiders
     addu $a0, $s3, $zero
    j 3f
     addu $a0, $s3, $zero
2:
    jal TouchBoss
     addu $a0, $s3, $zero
    addu $a0, $s3, $zero
3:
    lw $t2, 0x6C($sp)
    lhu $a2, 0xB94($s3)
    addiu $s0, $s3, 0x434
    addu $a3, $s0, $zero
    jal GroundFindCell
     addiu $a1, $t2, 0x30
    addiu $a0, $s3, 0x984
    addu $a1, $s0, $zero
    li $a2, 0xC
    jal memcpy
     sh $v0, 0xB94($s3)
    lw $v0, 0xB84($s3)
    andi $v0, $v0, 0x100
    bne $v0, $zero, 13f
     addiu $s1, $sp, 0x18
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0xC
    jal GroundKeepOffWalls
     addu $a0, $s3, $zero
    li $v1, -0x1
    bne $v0, $v1, 11f
     nop
    lw $v1, 0x18($sp)
    lw $v0, 0x434($s3)
    bne $v1, $v0, 4f
     nop
    lw $v1, 0x20($sp)
    lw $v0, 0x43C($s3)
    beq $v1, $v0, 11f
     nop
4:
    lw $v0, 0xB84($s3)
    ori $v0, $v0, 0x10
    sw $v0, 0xB84($s3)
    lw $v0, 0x434($s3)
    lw $v1, 0x18($sp)
    subu $v0, $v0, $v1
    mult $v0, $v0
    sw $v0, 0x18($sp)
    lw $v0, 0x43C($s3)
    lw $v1, 0x20($sp)
    mfhi $a0
    mflo $a1
    subu $v0, $v0, $v1
    nop
    mult $v0, $v0
    mfhi $t2
    mflo $t3
    sw $t2, 0x78($sp)
    sw $t3, 0x7C($sp)
    lw $t2, 0x78($sp)
    lw $t3, 0x7C($sp)
    sw $v0, 0x20($sp)
    addu $a1, $a1, $t3
    sltu $v0, $a1, $t3
    addu $a0, $a0, $t2
    jal SquareRootLong
     addu $a0, $a0, $v0
    addu $s4, $v0, $zero
    ori $v0, $zero, 0x8000
    slt $v0, $v0, $s4
    beq $v0, $zero, 12f
     nop
    lw $v0, 0xB84($s3)
    andi $v0, $v0, 0x1000
    beq $v0, $zero, 5f
     addiu $s0, $sp, 0x48
    addu $a0, $s3, $zero
    jal HitAskHardPush
     addu $a1, $s1, $zero
    j 12f
     nop
5:
    lhu $a1, 0xA94($s3)
    lhu $v0, 0xA90($s3)
    addu $a0, $s0, $zero
    addu $a1, $a1, $v0
    jal TurnY
     andi $a1, $a1, 0xFFFF
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    jal PointTurnBack
     addiu $a2, $sp, 0x28
    lw $a0, 0x28($sp)
    lw $a1, 0x30($sp)
    jal DirectionOfLine
     addu $s7, $zero, $zero
    lw $v1, 0xB84($s3)
    sll $v0, $v0, 16
    andi $v1, $v1, 0x2
    beq $v1, $zero, 6f
     sra $a0, $v0, 16
    addiu $v0, $a0, -0x1000
    sltiu $s7, $v0, 0x680
    addiu $v0, $a0, -0x981
    j 8f
     sltiu $v0, $v0, 0x67F
6:
    slti $v0, $a0, 0x1981
    beql $v0, $zero, 7f
     li $s7, 0x1
7:
    slti $v0, $a0, 0x680
8:
    bnel $v0, $zero, 9f
     li $s7, 0x2
9:
    beq $s7, $zero, 12f
     nop
    lw $v0, 0x44C($s3)
    mult $v0, $v0
    lw $v0, 0x454($s3)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t2
    mflo $t3
    sw $t2, 0x78($sp)
    sw $t3, 0x7C($sp)
    addu $a1, $a1, $t3
    sltu $v0, $a1, $t3
    addu $a0, $a0, $t2
    jal SquareRootLong
     addu $a0, $a0, $v0
    lui $v1, 0x3                         # 0x00030000
    slt $v1, $v1, $v0
    beq $v1, $zero, 12f
     li $s2, 0x2000
    lw $v0, 0x18($sp)
    mult $v0, $s2
    addu $s1, $s4, $zero
    mfhi $t2
    mflo $t3
    sw $t2, 0x78($sp)
    sw $t3, 0x7C($sp)
    lw $a0, 0x78($sp)
    lw $a1, 0x7C($sp)
    sra $s0, $s4, 31
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    lw $a0, 0x20($sp)
    mult $a0, $s2
    mfhi $t2
    mflo $t3
    sw $t2, 0x78($sp)
    sw $t3, 0x7C($sp)
    lw $a0, 0x78($sp)
    lw $a1, 0x7C($sp)
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    jal __divdi3
     addu $s5, $v1, $zero
    lw $s1, 0x44C($s3)
    addu $s4, $v1, $zero
    mult $s4, $s1
    lw $s0, 0x454($s3)
    mfhi $v0
    mflo $v1
    subu $fp, $zero, $s5
    nop
    mult $fp, $s0
    li $a2, 0x0
    li $a3, 0x2000
    mfhi $t2
    mflo $t3
    sw $t2, 0x78($sp)
    sw $t3, 0x7C($sp)
    addu $a1, $v1, $t3
    sltu $t0, $a1, $t3
    addu $a0, $v0, $t2
    jal __divdi3
     addu $a0, $a0, $t0
    nop
    mult $s5, $s1
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $s4, $s0
    li $a2, 0x0
    li $a3, 0x2000
    addu $s6, $v1, $zero
    mfhi $t2
    mflo $t3
    sw $t2, 0x78($sp)
    sw $t3, 0x7C($sp)
    addu $a1, $a1, $t3
    sltu $t0, $a1, $t3
    addu $a0, $a0, $t2
    jal __divdi3
     addu $a0, $a0, $t0
    addu $s2, $v1, $zero
    bgez $s2, 12f
     subu $s2, $zero, $s2
    lui $v0, 0x4                         # 0x00040000
    slt $v0, $v0, $s2
    bnel $v0, $zero, 10f
     lui $s2, 0x4                         # 0x00040000
10:
    nop
    mult $s4, $s6
    mfhi $a0
    mflo $a1
    li $a2, 0x0
    jal __divdi3
     li $a3, 0x2000
    mult $s5, $s2
    li $a2, 0x0
    li $a3, 0x2000
    mfhi $a0
    mflo $a1
    addu $s0, $v0, $zero
    nop
    jal __divdi3
     addu $s1, $v1, $zero
    nop
    mult $fp, $s6
    li $a2, 0x0
    li $a3, 0x2000
    addu $v0, $s1, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $v0, 0x28($sp)
    nop
    mult $s4, $s2
    li $a2, 0x0
    li $a3, 0x2000
    addu $s0, $v0, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     addu $s1, $v1, $zero
    addu $a0, $s3, $zero
    addu $a1, $s7, $zero
    addiu $a2, $sp, 0x28
    addu $v0, $s1, $v1
    jal HitAskGround
     sw $v0, 0x30($sp)
    j 12f
     nop
11:
    lw $v0, 0xB84($s3)
    li $v1, -0x11
    and $v0, $v0, $v1
    sw $v0, 0xB84($s3)
12:
    jal GroundKeepBelowCeiling
     addu $a0, $s3, $zero
    lw $t2, 0x6C($sp)
    lhu $a1, 0xB94($s3)
    addiu $a2, $s3, 0x434
    lui $a3, 0x10                        # 0x00100000
    jal GroundHeightGet
     addiu $a0, $t2, 0x30
    lw $v1, 0x438($s3)
    lui $a0, 0x3C0                       # 0x03C00000
    addu $v0, $v0, $a0
    slt $v1, $v0, $v1
    bnel $v1, $zero, 13f
     sw $v0, 0x438($s3)
13:
    lw $v0, 0xB84($s3)
    andi $v0, $v0, 0x200
    bne $v0, $zero, 14f
     nop
    jal GroundLayRider
     addu $a0, $s3, $zero
    addiu $a0, $s3, 0x984
    addiu $a1, $s3, 0x434
    jal memcpy
     li $a2, 0xC
14:
    lw $v1, 0xB84($s3)
    lui $s0, 0x2                         # 0x00020000
    and $v0, $v1, $s0
    beq $v0, $zero, 15f
     li $v0, -0x2
    and $v0, $v1, $v0
    sw $v0, 0xB84($s3)
15:
    lw $t3, 0x6C($sp)
    addiu $a2, $s3, 0x434
    lhu $a1, 0xB94($s3)
    addiu $a3, $s3, 0xBC9
    addiu $v0, $s3, 0xBCC
    sw $v0, 0x10($sp)
    jal GroundKindGet
     addiu $a0, $t3, 0x30
    lbu $v0, 0xBC9($s3)
    lbu $v1, 0xBC9($s3)
    lw $a0, 0xB84($s3)
    srl $v0, $v0, 4
    andi $v1, $v1, 0xF
    sb $v0, 0xBCA($s3)
    lui $v0, 0x1                         # 0x00010000
    and $v0, $a0, $v0
    beq $v0, $zero, 16f
     sb $v1, 0xBC9($s3)
    j 17f
     sb $zero, 0xBC9($s3)
16:
    and $v0, $a0, $s0
    beq $v0, $zero, 17f
     nop
    lbu $v0, 0xBCC($s3)
    sb $zero, 0xBC9($s3)
    andi $v0, $v0, 0xF0
    sb $v0, 0xBCC($s3)
17:
    lbu $v1, 0xBC9($s3)
    li $v0, 0x1
    bnel $v1, $v0, 19f
     sb $zero, 0xBCB($s3)
    lbu $a0, 0xBCB($s3)
    li $v0, 0x3
    andi $v1, $a0, 0xFF
    bne $v1, $v0, 18f
     addiu $v0, $a0, 0x1
    jal HitAskStrong
     addu $a0, $s3, $zero
    j 19f
     nop
18:
    sb $v0, 0xBCB($s3)
19:
    lbu $v1, 0xBC9($s3)
    li $v0, 0x2
    bne $v1, $v0, 20f
     nop
    jal HitAskStrongest
     addu $a0, $s3, $zero
20:
    lw $ra, 0xA4($sp)
    lw $fp, 0xA0($sp)
    lw $s7, 0x9C($sp)
    lw $s6, 0x98($sp)
    lw $s5, 0x94($sp)
    lw $s4, 0x90($sp)
    lw $s3, 0x8C($sp)
    lw $s2, 0x88($sp)
    lw $s1, 0x84($sp)
    lw $s0, 0x80($sp)
    jr $ra
     addiu $sp, $sp, 0xA8
.section .rodata.RiderSettle_table, "a", @progbits
RiderSettle_table:
    .word 1b
    .word 2b
    .word 2b
    .word 2b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
    .word 1b
