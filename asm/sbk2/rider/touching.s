# Riders and things that touch. A rider is one ball, a boss several. Where two
# overlap the push is as long as they overlap. Shots, bursts and the things on
# the courses ask here which rider they meet: the riders that can be hit hang
# themselves into a list for that in every frame.

.set noreorder
.set noat
.set nomacro

# @routine 8005AB58 TouchRiders
# WHAT IT DOES: Pushes a rider away from the riders he touches.
# HOW: Both give way by half, for the other does the same in his turn; one who cannot be moved (flag 0x80) leaves it all to the other.
# Entry: the rider. Exit: nothing.
.section .text.TouchRiders, "ax", @progbits
.globl TouchRiders
TouchRiders:
    addiu $sp, $sp, -0x68
    sw $s6, 0x58($sp)
    addu $s6, $a0, $zero
    sw $ra, 0x64($sp)
    sw $fp, 0x60($sp)
    sw $s7, 0x5C($sp)
    sw $s5, 0x54($sp)
    sw $s4, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s2, 0x48($sp)
    sw $s1, 0x44($sp)
    jal SceneMemory
     sw $s0, 0x40($sp)
    sw $v0, 0x24($sp)
    lbu $v0, 0x5E($v0)
    blez $v0, 6f
     addu $fp, $zero, $zero
    sw $zero, 0x34($sp)
1:
    lw $t0, 0x24($sp)
    lw $t1, 0x34($sp)
    lw $v0, 0x10($t0)
    lbu $v1, 0xBB8($s6)
    addu $s7, $v0, $t1
    lbu $v0, 0xBB8($s7)
    beq $v1, $v0, 5f
     nop
    lw $v0, 0xB88($s6)
    andi $v0, $v0, 0x10
    bne $v0, $zero, 5f
     nop
    lw $v0, 0xB88($s7)
    andi $v0, $v0, 0x10
    bne $v0, $zero, 5f
     addiu $a0, $sp, 0x10
    addiu $a1, $s7, 0xAD4
    jal memcpy
     li $a2, 0xC
    lw $a0, 0x10($sp)
    lw $v0, 0x434($s7)
    lw $a1, 0x14($sp)
    addu $a0, $a0, $v0
    sw $a0, 0x10($sp)
    lw $v0, 0x438($s7)
    lw $a2, 0x18($sp)
    addu $a1, $a1, $v0
    sw $a1, 0x14($sp)
    lw $v0, 0x43C($s7)
    addu $a2, $a2, $v0
    sw $a2, 0x18($sp)
    lw $v0, 0x434($s6)
    lw $v1, 0xAD4($s6)
    addu $v0, $v0, $v1
    subu $a0, $a0, $v0
    sw $a0, 0x10($sp)
    lw $v0, 0x438($s6)
    lw $v1, 0xAD8($s6)
    addu $v0, $v0, $v1
    subu $a3, $a1, $v0
    sw $a3, 0x14($sp)
    lw $v0, 0x43C($s6)
    lw $v1, 0xADC($s6)
    addu $v0, $v0, $v1
    subu $a2, $a2, $v0
    sw $a2, 0x18($sp)
    lw $v1, 0xAE0($s7)
    lw $v0, 0xAE0($s6)
    addu $s5, $v1, $v0
    subu $v1, $zero, $s5
    slt $v0, $v1, $a0
    beq $v0, $zero, 4f
     slt $v0, $a0, $s5
    beq $v0, $zero, 4f
     slt $v0, $v1, $a3
    beq $v0, $zero, 4f
     slt $v0, $a3, $s5
    beq $v0, $zero, 4f
     slt $v0, $v1, $a2
    beq $v0, $zero, 4f
     slt $v0, $a2, $s5
    beq $v0, $zero, 4f
     mult $a0, $a0
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $a3, $a3
    mfhi $t0
    mflo $t1
    nop
    nop
    mult $a2, $a2
    sw $t0, 0x38($sp)
    sw $t1, 0x3C($sp)
    addu $a1, $a1, $t1
    sltu $a2, $a1, $t1
    addu $a0, $a0, $t0
    addu $a0, $a0, $a2
    mfhi $v0
    mflo $v1
    addu $a1, $a1, $v1
    sltu $a2, $a1, $v1
    addu $a0, $a0, $v0
    jal SquareRootLong
     addu $a0, $a0, $a2
    addu $v1, $v0, $zero
    slt $v0, $v1, $s5
    beq $v0, $zero, 4f
     nop
    beql $v1, $zero, 2f
     li $v1, 0x1
2:
    lw $s4, 0x10($sp)
    mult $s4, $s5
    addu $s1, $v1, $zero
    sra $s0, $v1, 31
    lw $s3, 0x14($sp)
    mfhi $a0
    mflo $a1
    addu $a2, $s0, $zero
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    mult $s3, $s5
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    lw $s2, 0x18($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     subu $s4, $v1, $s4
    nop
    mult $s2, $s5
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    subu $s3, $v1, $s3
    sw $s4, 0x10($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s3, 0x14($sp)
    subu $s2, $v1, $s2
    sw $s2, 0x18($sp)
    lw $v0, 0xB84($s6)
    andi $v0, $v0, 0x80
    bne $v0, $zero, 4f
     nop
    lw $v0, 0xB84($s7)
    andi $v0, $v0, 0x80
    beq $v0, $zero, 3f
     srl $v0, $s4, 31
    lw $v0, 0x434($s6)
    subu $v0, $v0, $s4
    sw $v0, 0x434($s6)
    lw $v0, 0x438($s6)
    lw $v1, 0x14($sp)
    subu $v0, $v0, $v1
    sw $v0, 0x438($s6)
    lw $v0, 0x43C($s6)
    lw $v1, 0x18($sp)
    subu $v0, $v0, $v1
    j 4f
     sw $v0, 0x43C($s6)
3:
    lw $v1, 0x434($s6)
    addu $v0, $s4, $v0
    sra $v0, $v0, 1
    subu $v1, $v1, $v0
    sw $v1, 0x434($s6)
    lw $v0, 0x14($sp)
    lw $v1, 0x438($s6)
    srl $a0, $v0, 31
    addu $v0, $v0, $a0
    sra $v0, $v0, 1
    subu $v1, $v1, $v0
    sw $v1, 0x438($s6)
    lw $v0, 0x18($sp)
    lw $v1, 0x43C($s6)
    srl $a0, $v0, 31
    addu $v0, $v0, $a0
    sra $v0, $v0, 1
    subu $v1, $v1, $v0
    sw $v1, 0x43C($s6)
4:
    lw $t0, 0x24($sp)
    lw $t1, 0x34($sp)
5:
    lbu $v0, 0x5E($t0)
    addiu $fp, $fp, 0x1
    addiu $t1, $t1, 0xBE8
    slt $v0, $fp, $v0
    bne $v0, $zero, 1b
     sw $t1, 0x34($sp)
6:
    lw $ra, 0x64($sp)
    lw $fp, 0x60($sp)
    lw $s7, 0x5C($sp)
    lw $s6, 0x58($sp)
    lw $s5, 0x54($sp)
    lw $s4, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8005AE8C TouchBoss
# WHAT IT DOES: Pushes a rider away from the boss.
# HOW: The boss rides second and is made of several balls. With flag 0x40000 two of them strike: the arms of the first boss, parts 1 and 2 of the third. The body of the second one also throws a rider back when he runs into it hard.
# Entry: the rider. Exit: nothing.
.section .text.TouchBoss, "ax", @progbits
.globl TouchBoss
TouchBoss:
    addiu $sp, $sp, -0x60
    sw $s6, 0x50($sp)
    addu $s6, $a0, $zero
    sw $ra, 0x5C($sp)
    sw $fp, 0x58($sp)
    sw $s7, 0x54($sp)
    sw $s5, 0x4C($sp)
    sw $s4, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s2, 0x40($sp)
    sw $s1, 0x3C($sp)
    jal SceneMemory
     sw $s0, 0x38($sp)
    lw $a0, 0x10($v0)
    lbu $v1, 0xBB8($s6)
    lbu $v0, 0x17A0($a0)
    beq $v1, $v0, 8f
     addiu $s7, $a0, 0xBE8
    lw $v0, 0xB88($s6)
    andi $v0, $v0, 0x10
    bne $v0, $zero, 8f
     nop
    lw $v0, 0x1770($a0)
    andi $v0, $v0, 0x10
    bne $v0, $zero, 8f
     nop
    lb $v0, 0x179C($a0)
    blez $v0, 8f
     addu $fp, $zero, $zero
    sw $s7, 0x2C($sp)
1:
    lw $t0, 0x2C($sp)
    addiu $a0, $sp, 0x10
    li $a2, 0xC
    jal memcpy
     addiu $a1, $t0, 0xAE4
    lw $a0, 0x10($sp)
    lw $v0, 0x434($s7)
    lw $a1, 0x14($sp)
    addu $a0, $a0, $v0
    sw $a0, 0x10($sp)
    lw $v0, 0x438($s7)
    lw $a2, 0x18($sp)
    addu $a1, $a1, $v0
    sw $a1, 0x14($sp)
    lw $v0, 0x43C($s7)
    addu $a2, $a2, $v0
    sw $a2, 0x18($sp)
    lw $v0, 0x434($s6)
    lw $v1, 0xAD4($s6)
    addu $v0, $v0, $v1
    subu $a0, $a0, $v0
    sw $a0, 0x10($sp)
    lw $v0, 0x438($s6)
    lw $v1, 0xAD8($s6)
    addu $v0, $v0, $v1
    subu $a3, $a1, $v0
    sw $a3, 0x14($sp)
    lw $v0, 0x43C($s6)
    lw $v1, 0xADC($s6)
    addu $v0, $v0, $v1
    subu $a2, $a2, $v0
    sll $v0, $fp, 2
    addu $v0, $v0, $s7
    sw $a2, 0x18($sp)
    lw $v1, 0xB2C($v0)
    lw $v0, 0xAE0($s6)
    addu $s5, $v1, $v0
    subu $v1, $zero, $s5
    slt $v0, $v1, $a0
    beq $v0, $zero, 7f
     slt $v0, $a0, $s5
    beq $v0, $zero, 7f
     slt $v0, $v1, $a3
    beq $v0, $zero, 7f
     slt $v0, $a3, $s5
    beq $v0, $zero, 7f
     slt $v0, $v1, $a2
    beq $v0, $zero, 7f
     slt $v0, $a2, $s5
    beq $v0, $zero, 7f
     mult $a0, $a0
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $a3, $a3
    mfhi $t0
    mflo $t1
    nop
    nop
    mult $a2, $a2
    sw $t0, 0x30($sp)
    sw $t1, 0x34($sp)
    addu $a1, $a1, $t1
    sltu $a2, $a1, $t1
    addu $a0, $a0, $t0
    addu $a0, $a0, $a2
    mfhi $v0
    mflo $v1
    addu $a1, $a1, $v1
    sltu $a2, $a1, $v1
    addu $a0, $a0, $v0
    jal SquareRootLong
     addu $a0, $a0, $a2
    addu $s2, $v0, $zero
    slt $v0, $s2, $s5
    beq $v0, $zero, 7f
     li $v0, 0x1
    lbu $v1, 0xBD9($s7)
    bne $v1, $v0, 3f
     li $v0, 0x3
    lw $v0, 0xB84($s7)
    lui $t0, 0x4                         # 0x00040000
    and $v0, $v0, $t0
    beq $v0, $zero, 2f
     addiu $v0, $fp, -0x4
    sltiu $v0, $v0, 0x2
    bne $v0, $zero, 4f
     nop
2:
    li $v0, 0x3
3:
    bne $v1, $v0, 5f
     lui $t1, 0x4                         # 0x00040000
    lw $v0, 0xB84($s7)
    and $v0, $v0, $t1
    beq $v0, $zero, 5f
     addiu $v0, $fp, -0x1
    sltiu $v0, $v0, 0x2
    beq $v0, $zero, 5f
     nop
4:
    jal HitAskByBoss
     addu $a0, $s6, $zero
    j 7f
     nop
5:
    beql $s2, $zero, 6f
     li $s2, 0x1
6:
    lw $s4, 0x10($sp)
    mult $s4, $s5
    addu $s1, $s2, $zero
    sra $s0, $s2, 31
    lw $s3, 0x14($sp)
    mfhi $a0
    mflo $a1
    addu $a2, $s0, $zero
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    mult $s3, $s5
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    lw $s2, 0x18($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     subu $s4, $v1, $s4
    nop
    mult $s2, $s5
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    subu $s3, $v1, $s3
    sw $s4, 0x10($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s3, 0x14($sp)
    subu $s2, $v1, $s2
    sw $s2, 0x18($sp)
    lw $v0, 0x434($s6)
    subu $v0, $v0, $s4
    sw $v0, 0x434($s6)
    lw $v0, 0x438($s6)
    lw $v1, 0x14($sp)
    subu $v0, $v0, $v1
    sw $v0, 0x438($s6)
    lw $v0, 0x43C($s6)
    lw $v1, 0x18($sp)
    subu $v0, $v0, $v1
    sw $v0, 0x43C($s6)
    lbu $v0, 0xBD9($s7)
    sltiu $v1, $fp, 0x1
    xori $v0, $v0, 0x2
    sltiu $v0, $v0, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 7f
     nop
    lw $v0, 0x10($sp)
    mult $v0, $v0
    lw $v0, 0x18($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t0
    mflo $t1
    sw $t0, 0x30($sp)
    sw $t1, 0x34($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    addu $s2, $v0, $zero
    lui $v0, 0x3                         # 0x00030000
    slt $v0, $v0, $s2
    beq $v0, $zero, 7f
     nop
    lw $a0, 0x434($s7)
    lw $a1, 0x43C($s7)
    lw $a2, 0x434($s6)
    jal DirectionBetween
     lw $a3, 0x43C($s6)
    addu $a0, $s6, $zero
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    jal HitAskPushBack
     addu $a2, $s2, $zero
7:
    lw $t0, 0x2C($sp)
    lb $v0, 0xBB4($s7)
    addiu $fp, $fp, 0x1
    addiu $t0, $t0, 0xC
    slt $v0, $fp, $v0
    bne $v0, $zero, 1b
     sw $t0, 0x2C($sp)
8:
    lw $ra, 0x5C($sp)
    lw $fp, 0x58($sp)
    lw $s7, 0x54($sp)
    lw $s6, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 8005B24C TouchFindRider
# WHAT IT DOES: Finds the rider that a thing touches.
# HOW: Goes through the targets; the first that is near enough counts.
# Entry: the thing's place, a rider who does not count or -1, its radius. Exit: the rider, or NULL.
.section .text.TouchFindRider, "ax", @progbits
.globl TouchFindRider
TouchFindRider:
    addiu $sp, $sp, -0x48
    sw $s2, 0x30($sp)
    addu $s2, $a0, $zero
    sw $s4, 0x38($sp)
    addu $s4, $a1, $zero
    sw $s5, 0x3C($sp)
    addu $s5, $a2, $zero
    sw $ra, 0x40($sp)
    sw $s3, 0x34($sp)
    sw $s1, 0x2C($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    addu $s3, $v0, $zero
    lw $s1, 0x2C($s3)
    beq $s1, $zero, 3f
     addu $v0, $zero, $zero
1:
    lbu $v0, 0x18($s1)
    beq $s4, $v0, 2f
     addiu $a0, $sp, 0x10
    addiu $a1, $s1, 0x8
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x4($s1)
    lw $a1, 0x10($sp)
    lw $v0, 0x0($v0)
    addu $a1, $a1, $v0
    sw $a1, 0x10($sp)
    lw $v0, 0x4($s1)
    lw $a0, 0x14($sp)
    lw $v0, 0x4($v0)
    addu $a0, $a0, $v0
    sw $a0, 0x14($sp)
    lw $v0, 0x4($s1)
    lw $v1, 0x18($sp)
    lw $v0, 0x8($v0)
    addu $v1, $v1, $v0
    sw $v1, 0x18($sp)
    lw $v0, 0x0($s2)
    subu $a1, $a1, $v0
    sw $a1, 0x10($sp)
    lw $v0, 0x4($s2)
    subu $a2, $a0, $v0
    sw $a2, 0x14($sp)
    lw $v0, 0x8($s2)
    subu $v1, $v1, $v0
    sw $v1, 0x18($sp)
    lw $v0, 0x14($s1)
    addu $s0, $v0, $s5
    subu $a0, $zero, $s0
    slt $v0, $a0, $a1
    beq $v0, $zero, 2f
     slt $v0, $a1, $s0
    beq $v0, $zero, 2f
     slt $v0, $a0, $a2
    beq $v0, $zero, 2f
     slt $v0, $a2, $s0
    beq $v0, $zero, 2f
     slt $v0, $a0, $v1
    beq $v0, $zero, 2f
     slt $v0, $v1, $s0
    beq $v0, $zero, 2f
     mult $a1, $a1
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $a2, $a2
    mfhi $t0
    mflo $t1
    nop
    nop
    mult $v1, $v1
    sw $t0, 0x20($sp)
    sw $t1, 0x24($sp)
    addu $a1, $a1, $t1
    sltu $a2, $a1, $t1
    addu $a0, $a0, $t0
    addu $a0, $a0, $a2
    mfhi $v0
    mflo $v1
    addu $a1, $a1, $v1
    sltu $a2, $a1, $v1
    addu $a0, $a0, $v0
    jal SquareRootLong
     addu $a0, $a0, $a2
    slt $v0, $v0, $s0
    beq $v0, $zero, 2f
     nop
    lbu $v0, 0x18($s1)
    lw $a0, 0x10($s3)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    j 3f
     addu $v0, $a0, $v0
2:
    lw $s1, 0x0($s1)
    bne $s1, $zero, 1b
     addu $v0, $zero, $zero
3:
    lw $ra, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8005B400 TouchTestRider
# WHAT IT DOES: Tells whether a rider touches a thing.
# HOW: Two balls.
# Entry: the rider, the thing's place, its radius. Exit: 1 when they touch, else 0.
.section .text.TouchTestRider, "ax", @progbits
.globl TouchTestRider
TouchTestRider:
    addiu $sp, $sp, -0x38
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x2C($sp)
    addu $s1, $a1, $zero
    sw $s2, 0x30($sp)
    addu $s2, $a2, $zero
    addiu $a0, $sp, 0x10
    addiu $a1, $s0, 0xAD4
    sw $ra, 0x34($sp)
    jal memcpy
     li $a2, 0xC
    lw $a1, 0x10($sp)
    lw $v0, 0x434($s0)
    lw $a0, 0x14($sp)
    addu $a1, $a1, $v0
    sw $a1, 0x10($sp)
    lw $v0, 0x438($s0)
    lw $v1, 0x18($sp)
    addu $a0, $a0, $v0
    sw $a0, 0x14($sp)
    lw $v0, 0x43C($s0)
    addu $v1, $v1, $v0
    sw $v1, 0x18($sp)
    lw $v0, 0x0($s1)
    subu $a1, $a1, $v0
    sw $a1, 0x10($sp)
    lw $v0, 0x4($s1)
    subu $a2, $a0, $v0
    sw $a2, 0x14($sp)
    lw $v0, 0x8($s1)
    subu $v1, $v1, $v0
    sw $v1, 0x18($sp)
    lw $v0, 0xAE0($s0)
    addu $s0, $v0, $s2
    subu $a0, $zero, $s0
    slt $v0, $a0, $a1
    beq $v0, $zero, 1f
     slt $v0, $a1, $s0
    beq $v0, $zero, 1f
     slt $v0, $a0, $a2
    beq $v0, $zero, 1f
     slt $v0, $a2, $s0
    beq $v0, $zero, 1f
     slt $v0, $a0, $v1
    beq $v0, $zero, 1f
     slt $v0, $v1, $s0
    beq $v0, $zero, 1f
     mult $a1, $a1
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $a2, $a2
    mfhi $t0
    mflo $t1
    nop
    nop
    mult $v1, $v1
    sw $t0, 0x20($sp)
    sw $t1, 0x24($sp)
    addu $a1, $a1, $t1
    sltu $a2, $a1, $t1
    addu $a0, $a0, $t0
    addu $a0, $a0, $a2
    mfhi $v0
    mflo $v1
    addu $a1, $a1, $v1
    sltu $a2, $a1, $v1
    addu $a0, $a0, $v0
    jal SquareRootLong
     addu $a0, $a0, $a2
    slt $v0, $v0, $s0
    bne $v0, $zero, 2f
     li $v0, 0x1
1:
    addu $v0, $zero, $zero
2:
    lw $ra, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8005B548 TouchFindHit
# WHAT IT DOES: Finds the rider that a shot hits.
# HOW: As TouchFindRider, but passes over those who cannot be hit just now and those who cannot be seen.
# Entry: the shot's place, the rider who fired it or -1, its radius. Exit: the rider, or NULL.
.section .text.TouchFindHit, "ax", @progbits
.globl TouchFindHit
TouchFindHit:
    addiu $sp, $sp, -0x48
    sw $s2, 0x30($sp)
    addu $s2, $a0, $zero
    sw $s4, 0x38($sp)
    addu $s4, $a1, $zero
    sw $s5, 0x3C($sp)
    addu $s5, $a2, $zero
    sw $ra, 0x40($sp)
    sw $s3, 0x34($sp)
    sw $s1, 0x2C($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    addu $s3, $v0, $zero
    lw $s1, 0x2C($s3)
    beq $s1, $zero, 3f
     addu $v0, $zero, $zero
1:
    lbu $v0, 0x18($s1)
    beq $s4, $v0, 2f
     sll $v1, $v0, 1
    lw $a0, 0x10($s3)
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v1, $v0, $a0
    lw $v0, 0xB88($v1)
    andi $v0, $v0, 0x10
    bne $v0, $zero, 2f
     nop
    lhu $v0, 0xBA4($v1)
    bne $v0, $zero, 2f
     addiu $a0, $sp, 0x10
    addiu $a1, $s1, 0x8
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x4($s1)
    lw $a1, 0x10($sp)
    lw $v0, 0x0($v0)
    addu $a1, $a1, $v0
    sw $a1, 0x10($sp)
    lw $v0, 0x4($s1)
    lw $a0, 0x14($sp)
    lw $v0, 0x4($v0)
    addu $a0, $a0, $v0
    sw $a0, 0x14($sp)
    lw $v0, 0x4($s1)
    lw $v1, 0x18($sp)
    lw $v0, 0x8($v0)
    addu $v1, $v1, $v0
    sw $v1, 0x18($sp)
    lw $v0, 0x0($s2)
    subu $a1, $a1, $v0
    sw $a1, 0x10($sp)
    lw $v0, 0x4($s2)
    subu $a2, $a0, $v0
    sw $a2, 0x14($sp)
    lw $v0, 0x8($s2)
    subu $v1, $v1, $v0
    sw $v1, 0x18($sp)
    lw $v0, 0x14($s1)
    addu $s0, $v0, $s5
    subu $a0, $zero, $s0
    slt $v0, $a0, $a1
    beq $v0, $zero, 2f
     slt $v0, $a1, $s0
    beq $v0, $zero, 2f
     slt $v0, $a0, $a2
    beq $v0, $zero, 2f
     slt $v0, $a2, $s0
    beq $v0, $zero, 2f
     slt $v0, $a0, $v1
    beq $v0, $zero, 2f
     slt $v0, $v1, $s0
    beq $v0, $zero, 2f
     mult $a1, $a1
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $a2, $a2
    mfhi $t0
    mflo $t1
    nop
    nop
    mult $v1, $v1
    sw $t0, 0x20($sp)
    sw $t1, 0x24($sp)
    addu $a1, $a1, $t1
    sltu $a2, $a1, $t1
    addu $a0, $a0, $t0
    addu $a0, $a0, $a2
    mfhi $v0
    mflo $v1
    addu $a1, $a1, $v1
    sltu $a2, $a1, $v1
    addu $a0, $a0, $v0
    jal SquareRootLong
     addu $a0, $a0, $a2
    slt $v0, $v0, $s0
    beq $v0, $zero, 2f
     nop
    lbu $v0, 0x18($s1)
    lw $a0, 0x10($s3)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    j 3f
     addu $v0, $a0, $v0
2:
    lw $s1, 0x0($s1)
    bne $s1, $zero, 1b
     addu $v0, $zero, $zero
3:
    lw $ra, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8005B730 TouchPushByBar
# WHAT IT DOES: Pushes the riders out of a thing that is long and moves along its way.
# HOW: A round bar: turned into its own way, a rider is touched when he is near enough to its line and to its middle. In front he is pushed out and thrown back, behind pushed out and hit with the push. Behind, the original takes target_radius where the test took ball_radius.
# Entry: the bar's middle, its width, its length from the middle, its way. Exit: nothing.
.section .text.TouchPushByBar, "ax", @progbits
.globl TouchPushByBar
TouchPushByBar:
    addiu $sp, $sp, -0x70
    sw $s5, 0x5C($sp)
    addu $s5, $a0, $zero
    sw $s6, 0x60($sp)
    addu $s6, $a1, $zero
    sw $s1, 0x4C($sp)
    addu $s1, $a2, $zero
    sw $s0, 0x48($sp)
    addu $s0, $a3, $zero
    sw $ra, 0x6C($sp)
    sw $fp, 0x68($sp)
    sw $s7, 0x64($sp)
    sw $s4, 0x58($sp)
    sw $s3, 0x54($sp)
    jal SceneMemory
     sw $s2, 0x50($sp)
    addu $s7, $v0, $zero
    lbu $v0, 0x5E($s7)
    blez $v0, 5f
     addu $s3, $zero, $zero
    subu $v0, $zero, $s0
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    sw $v0, 0x34($sp)
    addiu $s2, $sp, 0x20
    sll $fp, $s0, 16
    addu $s4, $zero, $zero
1:
    lw $v0, 0x10($s7)
    addu $s0, $v0, $s4
    slt $v0, $s6, $s1
    beq $v0, $zero, 2f
     addu $a2, $s6, $zero
    addu $a2, $s1, $zero
2:
    lw $v0, 0xAD4($s0)
    lw $v1, 0x434($s0)
    lw $a0, 0x0($s5)
    lw $a1, 0xAE0($s0)
    addu $v0, $v0, $v1
    subu $t0, $v0, $a0
    sw $t0, 0x10($sp)
    lw $v0, 0xAD8($s0)
    lw $v1, 0x438($s0)
    lw $a0, 0x4($s5)
    addu $v0, $v0, $v1
    subu $a3, $v0, $a0
    sw $a3, 0x14($sp)
    lw $v0, 0xADC($s0)
    lw $v1, 0x43C($s0)
    lw $a0, 0x8($s5)
    addu $a2, $a2, $a1
    addu $v0, $v0, $v1
    subu $a0, $v0, $a0
    slt $v0, $t0, $a2
    beq $v0, $zero, 4f
     sw $a0, 0x18($sp)
    subu $v1, $zero, $a2
    slt $v0, $v1, $t0
    beq $v0, $zero, 4f
     slt $v0, $a3, $a2
    beq $v0, $zero, 4f
     slt $v0, $v1, $a3
    beq $v0, $zero, 4f
     slt $v0, $a0, $a2
    beq $v0, $zero, 4f
     slt $v0, $v1, $a0
    beq $v0, $zero, 4f
     addiu $a0, $sp, 0x10
    lw $a1, 0x34($sp)
    jal PointTurnY
     addu $a2, $s2, $zero
    lw $v0, 0x20($sp)
    mult $v0, $v0
    lw $v0, 0x24($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t2
    mflo $t3
    sw $t2, 0x40($sp)
    sw $t3, 0x44($sp)
    addu $a1, $a1, $t3
    sltu $v0, $a1, $t3
    addu $a0, $a0, $t2
    jal SquareRootLong
     addu $a0, $a0, $v0
    slt $v0, $v0, $s6
    beq $v0, $zero, 4f
     nop
    lw $v1, 0x28($sp)
    bltz $v1, 3f
     nop
    lw $v0, 0xAE0($s0)
    addu $v0, $s1, $v0
    slt $v0, $v1, $v0
    beq $v0, $zero, 4f
     addiu $a0, $sp, 0x10
    sw $zero, 0x14($sp)
    sw $zero, 0x10($sp)
    lw $v0, 0xAE0($s0)
    sra $a1, $fp, 16
    addu $a2, $s2, $zero
    addu $v0, $s1, $v0
    subu $v0, $v0, $v1
    jal PointTurnY
     sw $v0, 0x18($sp)
    lw $v0, 0x434($s0)
    lw $v1, 0x20($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x434($s0)
    lw $v0, 0x438($s0)
    lw $v1, 0x24($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x438($s0)
    lw $v0, 0x43C($s0)
    lw $v1, 0x28($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x43C($s0)
    lw $a2, 0x18($sp)
    lw $a1, 0x34($sp)
    jal HitAskPushBack
     addu $a0, $s0, $zero
    j 4f
     nop
3:
    lw $v0, 0xAE0($s0)
    addu $v0, $s1, $v0
    subu $v0, $zero, $v0
    slt $v0, $v0, $v1
    beq $v0, $zero, 4f
     addiu $a0, $sp, 0x10
    sw $zero, 0x14($sp)
    sw $zero, 0x10($sp)
    lw $v0, 0xB64($s0)
    sra $a1, $fp, 16
    addu $a2, $s2, $zero
    addu $v0, $s1, $v0
    subu $v0, $zero, $v0
    subu $v0, $v0, $v1
    jal PointTurnY
     sw $v0, 0x18($sp)
    lw $v0, 0x434($s0)
    lw $v1, 0x20($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x434($s0)
    lw $v0, 0x438($s0)
    lw $v1, 0x24($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x438($s0)
    lw $v0, 0x43C($s0)
    lw $v1, 0x28($sp)
    addu $a0, $s0, $zero
    addu $a1, $s2, $zero
    addu $v0, $v0, $v1
    jal HitAskHardPush
     sw $v0, 0x43C($a0)
4:
    lbu $v0, 0x5E($s7)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 1b
     addiu $s4, $s4, 0xBE8
5:
    lw $ra, 0x6C($sp)
    lw $fp, 0x68($sp)
    lw $s7, 0x64($sp)
    lw $s6, 0x60($sp)
    lw $s5, 0x5C($sp)
    lw $s4, 0x58($sp)
    lw $s3, 0x54($sp)
    lw $s2, 0x50($sp)
    lw $s1, 0x4C($sp)
    lw $s0, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 8005B9E4 TouchPushByPost
# WHAT IT DOES: Pushes the riders away from a thing that stands upright, and throws the first who runs into it hard back.
# HOW: A column: only those between its foot and its top count, and up and down does not.
# Entry: the foot, its radius and height, a rider who does not count or -1. Exit: 1 when one was thrown back, else 0.
.section .text.TouchPushByPost, "ax", @progbits
.globl TouchPushByPost
TouchPushByPost:
    addiu $sp, $sp, -0x78
    sw $s6, 0x68($sp)
    addu $s6, $a0, $zero
    sw $s0, 0x50($sp)
    addu $s0, $a3, $zero
    sw $ra, 0x74($sp)
    sw $fp, 0x70($sp)
    sw $s7, 0x6C($sp)
    sw $s5, 0x64($sp)
    sw $s4, 0x60($sp)
    sw $s3, 0x5C($sp)
    sw $s2, 0x58($sp)
    sw $s1, 0x54($sp)
    sw $a1, 0x24($sp)
    jal SceneMemory
     sw $a2, 0x2C($sp)
    sw $v0, 0x34($sp)
    lbu $v0, 0x5E($v0)
    blez $v0, 5f
     addu $s7, $zero, $zero
    sll $v0, $s0, 16
    sra $v0, $v0, 16
    sw $v0, 0x3C($sp)
    addu $fp, $zero, $zero
1:
    lw $t0, 0x34($sp)
    lw $v0, 0x10($t0)
    lw $t1, 0x3C($sp)
    addu $s5, $v0, $fp
    lbu $v0, 0xBB8($s5)
    beq $t1, $v0, 4f
     addiu $a0, $sp, 0x10
    addiu $a1, $s5, 0xAD4
    jal memcpy
     li $a2, 0xC
    lw $a1, 0x10($sp)
    lw $v0, 0x434($s5)
    lw $a0, 0x14($sp)
    addu $a1, $a1, $v0
    sw $a1, 0x10($sp)
    lw $v0, 0x438($s5)
    lw $v1, 0x18($sp)
    addu $a0, $a0, $v0
    sw $a0, 0x14($sp)
    lw $v0, 0x43C($s5)
    addu $v1, $v1, $v0
    sw $v1, 0x18($sp)
    lw $v0, 0x0($s6)
    subu $a1, $a1, $v0
    sw $a1, 0x10($sp)
    lw $v0, 0x4($s6)
    subu $a0, $a0, $v0
    sw $a0, 0x14($sp)
    lw $v0, 0x8($s6)
    subu $a2, $v1, $v0
    blez $a0, 3f
     sw $a2, 0x18($sp)
    lw $t0, 0x2C($sp)
    slt $v0, $a0, $t0
    beq $v0, $zero, 3f
     nop
    lw $v0, 0xAE0($s5)
    lw $t1, 0x24($sp)
    addu $s4, $v0, $t1
    subu $v1, $zero, $s4
    slt $v0, $v1, $a1
    beq $v0, $zero, 3f
     slt $v0, $a1, $s4
    beq $v0, $zero, 3f
     slt $v0, $v1, $a2
    beq $v0, $zero, 3f
     slt $v0, $a2, $s4
    beq $v0, $zero, 3f
     mult $a1, $a1
    mfhi $v0
    mflo $v1
    nop
    nop
    mult $a2, $a2
    mfhi $t0
    mflo $t1
    sw $t0, 0x48($sp)
    sw $t1, 0x4C($sp)
    addu $a1, $v1, $t1
    sltu $a2, $a1, $t1
    addu $a0, $v0, $t0
    jal SquareRootLong
     addu $a0, $a0, $a2
    addu $s2, $v0, $zero
    slt $v0, $s2, $s4
    beq $v0, $zero, 3f
     nop
    beql $s2, $zero, 2f
     li $s2, 0x1
2:
    lw $s3, 0x10($sp)
    mult $s3, $s4
    addu $s1, $s2, $zero
    sra $s0, $s2, 31
    lw $s2, 0x18($sp)
    mfhi $a0
    mflo $a1
    addu $a2, $s0, $zero
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    mult $s2, $s4
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    subu $s0, $v1, $s3
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s0, 0x10($sp)
    subu $s2, $v1, $s2
    sw $s2, 0x18($sp)
    lw $v0, 0xB84($s5)
    andi $v0, $v0, 0x80
    bne $v0, $zero, 3f
     nop
    lw $v0, 0x434($s5)
    addu $v0, $v0, $s0
    sw $v0, 0x434($s5)
    lw $v0, 0x43C($s5)
    lw $v1, 0x18($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x43C($s5)
    lw $v0, 0x10($sp)
    mult $v0, $v0
    lw $v0, 0x18($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t0
    mflo $t1
    sw $t0, 0x48($sp)
    sw $t1, 0x4C($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    addu $s2, $v0, $zero
    lui $v0, 0x3                         # 0x00030000
    slt $v0, $v0, $s2
    beq $v0, $zero, 3f
     nop
    lw $a0, 0x0($s6)
    lw $a1, 0x8($s6)
    lw $a2, 0x434($s5)
    jal DirectionBetween
     lw $a3, 0x43C($s5)
    addu $a0, $s5, $zero
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    jal HitAskPushBack
     addu $a2, $s2, $zero
    j 6f
     li $v0, 0x1
3:
    lw $t0, 0x34($sp)
4:
    lbu $v0, 0x5E($t0)
    addiu $s7, $s7, 0x1
    slt $v0, $s7, $v0
    bne $v0, $zero, 1b
     addiu $fp, $fp, 0xBE8
5:
    addu $v0, $zero, $zero
6:
    lw $ra, 0x74($sp)
    lw $fp, 0x70($sp)
    lw $s7, 0x6C($sp)
    lw $s6, 0x68($sp)
    lw $s5, 0x64($sp)
    lw $s4, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 8005BCB8 TouchHitByPost
# WHAT IT DOES: Pushes the riders away from a thing that stands upright, and hits those who run into it hard.
# HOW: As TouchPushByPost, for all riders; they are hit with the push.
# Entry: the foot, its radius and height. Exit: 0.
.section .text.TouchHitByPost, "ax", @progbits
.globl TouchHitByPost
TouchHitByPost:
    addiu $sp, $sp, -0x78
    sw $fp, 0x70($sp)
    addu $fp, $a0, $zero
    sw $ra, 0x74($sp)
    sw $s7, 0x6C($sp)
    sw $s6, 0x68($sp)
    sw $s5, 0x64($sp)
    sw $s4, 0x60($sp)
    sw $s3, 0x5C($sp)
    sw $s2, 0x58($sp)
    sw $s1, 0x54($sp)
    sw $s0, 0x50($sp)
    sw $a1, 0x24($sp)
    jal SceneMemory
     sw $a2, 0x2C($sp)
    sw $v0, 0x34($sp)
    lbu $v0, 0x5E($v0)
    blez $v0, 4f
     addu $s6, $zero, $zero
    addiu $t0, $sp, 0x10
    sw $t0, 0x3C($sp)
    addu $s7, $zero, $zero
1:
    lw $t1, 0x34($sp)
    lw $v0, 0x10($t1)
    lw $a0, 0x3C($sp)
    li $a2, 0xC
    addu $s5, $v0, $s7
    jal memcpy
     addiu $a1, $s5, 0xAD4
    lw $a1, 0x10($sp)
    lw $v0, 0x434($s5)
    lw $a0, 0x14($sp)
    addu $a1, $a1, $v0
    sw $a1, 0x10($sp)
    lw $v0, 0x438($s5)
    lw $v1, 0x18($sp)
    addu $a0, $a0, $v0
    sw $a0, 0x14($sp)
    lw $v0, 0x43C($s5)
    addu $v1, $v1, $v0
    sw $v1, 0x18($sp)
    lw $v0, 0x0($fp)
    subu $a1, $a1, $v0
    sw $a1, 0x10($sp)
    lw $v0, 0x4($fp)
    subu $a0, $a0, $v0
    sw $a0, 0x14($sp)
    lw $v0, 0x8($fp)
    subu $a2, $v1, $v0
    blez $a0, 3f
     sw $a2, 0x18($sp)
    lw $t0, 0x2C($sp)
    slt $v0, $a0, $t0
    beq $v0, $zero, 3f
     nop
    lw $v0, 0xAE0($s5)
    lw $t1, 0x24($sp)
    addu $s4, $v0, $t1
    subu $v1, $zero, $s4
    slt $v0, $v1, $a1
    beq $v0, $zero, 3f
     slt $v0, $a1, $s4
    beq $v0, $zero, 3f
     slt $v0, $v1, $a2
    beq $v0, $zero, 3f
     slt $v0, $a2, $s4
    beq $v0, $zero, 3f
     mult $a1, $a1
    mfhi $v0
    mflo $v1
    nop
    nop
    mult $a2, $a2
    mfhi $t0
    mflo $t1
    sw $t0, 0x48($sp)
    sw $t1, 0x4C($sp)
    addu $a1, $v1, $t1
    sltu $a2, $a1, $t1
    addu $a0, $v0, $t0
    jal SquareRootLong
     addu $a0, $a0, $a2
    addu $v1, $v0, $zero
    slt $v0, $v1, $s4
    beq $v0, $zero, 3f
     nop
    beql $v1, $zero, 2f
     li $v1, 0x1
2:
    lw $s3, 0x10($sp)
    mult $s3, $s4
    addu $s1, $v1, $zero
    sra $s0, $v1, 31
    lw $s2, 0x18($sp)
    mfhi $a0
    mflo $a1
    addu $a2, $s0, $zero
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    mult $s2, $s4
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    subu $s0, $v1, $s3
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s0, 0x10($sp)
    subu $s2, $v1, $s2
    sw $s2, 0x18($sp)
    lw $v0, 0xB84($s5)
    andi $v0, $v0, 0x80
    bne $v0, $zero, 3f
     nop
    lw $v0, 0x434($s5)
    addu $v0, $v0, $s0
    sw $v0, 0x434($s5)
    lw $v0, 0x43C($s5)
    lw $v1, 0x18($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x43C($s5)
    lw $v0, 0x10($sp)
    mult $v0, $v0
    lw $v0, 0x18($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t0
    mflo $t1
    sw $t0, 0x48($sp)
    sw $t1, 0x4C($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    lui $v1, 0x4                         # 0x00040000
    slt $v1, $v1, $v0
    beq $v1, $zero, 3f
     addu $a0, $s5, $zero
    lw $a1, 0x3C($sp)
    jal HitAskHardPush
     sw $zero, 0x14($sp)
3:
    lw $t0, 0x34($sp)
    lbu $v0, 0x5E($t0)
    addiu $s6, $s6, 0x1
    slt $v0, $s6, $v0
    bne $v0, $zero, 1b
     addiu $s7, $s7, 0xBE8
4:
    addu $v0, $zero, $zero
    lw $ra, 0x74($sp)
    lw $fp, 0x70($sp)
    lw $s7, 0x6C($sp)
    lw $s6, 0x68($sp)
    lw $s5, 0x64($sp)
    lw $s4, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 8005BF50 TouchAimAtNearest
# WHAT IT DOES: Finds the way a shot must turn to get at the nearest rider before it.
# HOW: Those within a quarter turn to either side count. They are warned: the near ones, the far ones, and the one that is chosen once he is within four and a half times the length given.
# Entry: the shot's place, its way, the rider who fired it, how far it sees, the length for the warning. Exit: the turn, 0 for none.
.section .text.TouchAimAtNearest, "ax", @progbits
.globl TouchAimAtNearest
TouchAimAtNearest:
    addiu $sp, $sp, -0x60
    sw $s5, 0x4C($sp)
    addu $s5, $a0, $zero
    sw $fp, 0x58($sp)
    addu $fp, $zero, $zero
    sw $s2, 0x40($sp)
    addu $s2, $a3, $zero
    sw $ra, 0x5C($sp)
    sw $s7, 0x54($sp)
    sw $s6, 0x50($sp)
    sw $s4, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s1, 0x3C($sp)
    sw $s0, 0x38($sp)
    sw $a2, 0x2C($sp)
    jal SceneMemory
     sh $a1, 0x26($sp)
    addu $s3, $v0, $zero
    lw $s0, 0x2C($s3)
    addiu $s6, $s2, 0xA
    beq $s0, $zero, 5f
     li $s7, -0x1
    subu $s4, $zero, $s2
1:
    lbu $v0, 0x18($s0)
    lw $t0, 0x2C($sp)
    beq $t0, $v0, 4f
     sll $v1, $v0, 1
    lw $a0, 0x10($s3)
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lhu $v0, 0xBA4($v0)
    bne $v0, $zero, 4f
     addiu $a0, $sp, 0x10
    addiu $a1, $s0, 0x8
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x4($s0)
    lw $a1, 0x10($sp)
    lw $v0, 0x0($v0)
    addu $a1, $a1, $v0
    sw $a1, 0x10($sp)
    lw $v0, 0x4($s0)
    lw $a0, 0x14($sp)
    lw $v0, 0x4($v0)
    addu $a0, $a0, $v0
    sw $a0, 0x14($sp)
    lw $v0, 0x4($s0)
    lw $v1, 0x18($sp)
    lw $v0, 0x8($v0)
    addu $v1, $v1, $v0
    sw $v1, 0x18($sp)
    lw $v0, 0x0($s5)
    subu $a2, $a1, $v0
    sw $a2, 0x10($sp)
    lw $v0, 0x4($s5)
    subu $a0, $a0, $v0
    sw $a0, 0x14($sp)
    lw $v0, 0x8($s5)
    subu $a1, $v1, $v0
    slt $v0, $a2, $s2
    beq $v0, $zero, 4f
     sw $a1, 0x18($sp)
    slt $v0, $s4, $a2
    beq $v0, $zero, 4f
     slt $v0, $a0, $s2
    beq $v0, $zero, 4f
     slt $v0, $s4, $a0
    beq $v0, $zero, 4f
     slt $v0, $a1, $s2
    beq $v0, $zero, 4f
     slt $v0, $s4, $a1
    beq $v0, $zero, 4f
     nop
    jal DirectionOfLine
     addu $a0, $a2, $zero
    lhu $t1, 0x26($sp)
    subu $v0, $v0, $t1
    andi $v0, $v0, 0x1FFF
    addu $s1, $v0, $zero
    addiu $v0, $v0, -0x800
    sltiu $v0, $v0, 0x1001
    bne $v0, $zero, 4f
     nop
    lw $v0, 0x10($sp)
    mult $v0, $v0
    lw $v0, 0x14($sp)
    mfhi $a2
    mflo $a3
    nop
    nop
    mult $v0, $v0
    lw $v0, 0x18($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t0
    mflo $t1
    sw $t0, 0x30($sp)
    sw $t1, 0x34($sp)
    addu $t1, $a3, $a1
    sltu $v0, $t1, $a1
    addu $t0, $a2, $a0
    addu $t0, $t0, $v0
    addu $a0, $t0, $zero
    addu $a1, $t1, $zero
    lw $t0, 0x30($sp)
    lw $t1, 0x34($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    addu $a1, $v0, $zero
    slt $v0, $a1, $s2
    beq $v0, $zero, 4f
     lui $v0, 0x13F                       # 0x013FFFFF
    ori $v0, $v0, 0xFFFF
    slt $v0, $v0, $a1
    bne $v0, $zero, 2f
     nop
    lbu $v0, 0x18($s0)
    lw $a0, 0x10($s3)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lbu $v1, 0xBDE($v0)
    j 3f
     ori $v1, $v1, 0x2
2:
    lbu $v0, 0x18($s0)
    lw $a0, 0x10($s3)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lbu $v1, 0xBDE($v0)
    ori $v1, $v1, 0x1
3:
    sb $v1, 0xBDE($v0)
    slt $v0, $a1, $s6
    beq $v0, $zero, 4f
     nop
    addu $fp, $s1, $zero
    addu $s6, $a1, $zero
    lbu $s7, 0x18($s0)
4:
    lw $s0, 0x0($s0)
    bne $s0, $zero, 1b
     nop
5:
    sll $v0, $s7, 16
    sra $a1, $v0, 16
    bltz $a1, 7f
     sll $v0, $fp, 16
    lw $t1, 0x70($sp)
    sll $v1, $t1, 2
    srl $v0, $t1, 31
    addu $v0, $t1, $v0
    sra $v0, $v0, 1
    addu $v1, $v1, $v0
    slt $v1, $s6, $v1
    beq $v1, $zero, 6f
     sll $v1, $a1, 1
    lw $a0, 0x10($s3)
    addu $v1, $v1, $a1
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lbu $v1, 0xBDE($v0)
    ori $v1, $v1, 0x8
    sb $v1, 0xBDE($v0)
6:
    sll $v0, $fp, 16
7:
    sra $v0, $v0, 16
    lw $ra, 0x5C($sp)
    lw $fp, 0x58($sp)
    lw $s7, 0x54($sp)
    lw $s6, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 8005C250 TouchBurst
# WHAT IT DOES: Throws all riders that a burst reaches.
# HOW: As TouchFindHit, but goes on after the first; the push is how they lie from the burst.
# Entry: the burst's place, a rider who does not count or -1, its radius. Exit: 1 when it reached any, else 0.
.section .text.TouchBurst, "ax", @progbits
.globl TouchBurst
TouchBurst:
    addiu $sp, $sp, -0x50
    sw $s2, 0x30($sp)
    addu $s2, $a0, $zero
    sw $s6, 0x40($sp)
    addu $s6, $a1, $zero
    sw $s7, 0x44($sp)
    addu $s7, $a2, $zero
    sw $ra, 0x48($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s1, 0x2C($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    addu $s3, $v0, $zero
    lw $s1, 0x2C($s3)
    beq $s1, $zero, 3f
     addu $s5, $zero, $zero
    addiu $s4, $sp, 0x10
1:
    lbu $v0, 0x18($s1)
    beq $s6, $v0, 2f
     sll $v1, $v0, 1
    lw $a0, 0x10($s3)
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v1, $v0, $a0
    lw $v0, 0xB88($v1)
    andi $v0, $v0, 0x10
    bne $v0, $zero, 2f
     nop
    lhu $v0, 0xBA4($v1)
    bne $v0, $zero, 2f
     addiu $a1, $s1, 0x8
    addu $a0, $s4, $zero
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x4($s1)
    lw $a1, 0x10($sp)
    lw $v0, 0x0($v0)
    addu $a1, $a1, $v0
    sw $a1, 0x10($sp)
    lw $v0, 0x4($s1)
    lw $a0, 0x14($sp)
    lw $v0, 0x4($v0)
    addu $a0, $a0, $v0
    sw $a0, 0x14($sp)
    lw $v0, 0x4($s1)
    lw $v1, 0x18($sp)
    lw $v0, 0x8($v0)
    addu $v1, $v1, $v0
    sw $v1, 0x18($sp)
    lw $v0, 0x0($s2)
    subu $a1, $a1, $v0
    sw $a1, 0x10($sp)
    lw $v0, 0x4($s2)
    subu $a2, $a0, $v0
    sw $a2, 0x14($sp)
    lw $v0, 0x8($s2)
    subu $v1, $v1, $v0
    sw $v1, 0x18($sp)
    lw $v0, 0x14($s1)
    addu $s0, $v0, $s7
    subu $a0, $zero, $s0
    slt $v0, $a0, $a1
    beq $v0, $zero, 2f
     slt $v0, $a1, $s0
    beq $v0, $zero, 2f
     slt $v0, $a0, $a2
    beq $v0, $zero, 2f
     slt $v0, $a2, $s0
    beq $v0, $zero, 2f
     slt $v0, $a0, $v1
    beq $v0, $zero, 2f
     slt $v0, $v1, $s0
    beq $v0, $zero, 2f
     mult $a1, $a1
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $a2, $a2
    mfhi $t0
    mflo $t1
    nop
    nop
    mult $v1, $v1
    sw $t0, 0x20($sp)
    sw $t1, 0x24($sp)
    addu $a1, $a1, $t1
    sltu $a2, $a1, $t1
    addu $a0, $a0, $t0
    addu $a0, $a0, $a2
    mfhi $v0
    mflo $v1
    addu $a1, $a1, $v1
    sltu $a2, $a1, $v1
    addu $a0, $a0, $v0
    jal SquareRootLong
     addu $a0, $a0, $a2
    slt $v0, $v0, $s0
    beq $v0, $zero, 2f
     addu $a1, $s4, $zero
    lbu $v1, 0x18($s1)
    li $s5, 0x1
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $a0, $v0, 7
    lw $v1, 0x10($s3)
    subu $a0, $a0, $v0
    sll $a0, $a0, 3
    jal HitAskThrown
     addu $a0, $v1, $a0
2:
    lw $s1, 0x0($s1)
    bne $s1, $zero, 1b
     nop
3:
    addu $v0, $s5, $zero
    lw $ra, 0x48($sp)
    lw $s7, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 8005C454 TouchFindHitAndWay
# WHAT IT DOES: Finds the rider that a thing hits and how he lies from it.
# HOW: As TouchFindHit; the way to him is left with the caller, that of the last one looked at when there is none.
# Entry: the thing's place, a rider who does not count or -1, its radius, room for the way. Exit: the rider, or NULL.
.section .text.TouchFindHitAndWay, "ax", @progbits
.globl TouchFindHitAndWay
TouchFindHitAndWay:
    addiu $sp, $sp, -0x30
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $s5, 0x24($sp)
    addu $s5, $a1, $zero
    sw $s6, 0x28($sp)
    addu $s6, $a2, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a3, $zero
    sw $ra, 0x2C($sp)
    sw $s4, 0x20($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s4, $v0, $zero
    lw $s2, 0x2C($s4)
    beq $s2, $zero, 3f
     addu $v0, $zero, $zero
1:
    lbu $v0, 0x18($s2)
    beq $s5, $v0, 2f
     sll $v1, $v0, 1
    lw $a0, 0x10($s4)
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v1, $v0, $a0
    lw $v0, 0xB88($v1)
    andi $v0, $v0, 0x10
    bne $v0, $zero, 2f
     nop
    lhu $v0, 0xBA4($v1)
    bne $v0, $zero, 2f
     addu $a0, $s1, $zero
    addiu $a1, $s2, 0x8
    jal memcpy
     li $a2, 0xC
    lw $v1, 0x4($s2)
    lw $v0, 0x0($s1)
    lw $v1, 0x0($v1)
    addu $v0, $v0, $v1
    sw $v0, 0x0($s1)
    lw $v1, 0x4($s2)
    lw $v0, 0x4($s1)
    lw $v1, 0x4($v1)
    addu $v0, $v0, $v1
    sw $v0, 0x4($s1)
    lw $v1, 0x4($s2)
    lw $v0, 0x8($s1)
    lw $v1, 0x8($v1)
    addu $v0, $v0, $v1
    sw $v0, 0x8($s1)
    lw $v0, 0x0($s1)
    lw $v1, 0x0($s3)
    subu $v0, $v0, $v1
    sw $v0, 0x0($s1)
    lw $v0, 0x4($s1)
    lw $v1, 0x4($s3)
    subu $v0, $v0, $v1
    lw $v1, 0x8($s1)
    sw $v0, 0x4($s1)
    lw $v0, 0x8($s3)
    subu $a2, $v1, $v0
    sw $a2, 0x8($s1)
    lw $v0, 0x14($s2)
    lw $a0, 0x0($s1)
    addu $s0, $v0, $s6
    subu $a3, $zero, $s0
    slt $v0, $a3, $a0
    beq $v0, $zero, 2f
     slt $v0, $a0, $s0
    beq $v0, $zero, 2f
     nop
    lw $a1, 0x4($s1)
    slt $v0, $a3, $a1
    beq $v0, $zero, 2f
     slt $v0, $a1, $s0
    beq $v0, $zero, 2f
     slt $v0, $a3, $a2
    beq $v0, $zero, 2f
     slt $v0, $a2, $s0
    beq $v0, $zero, 2f
     nop
    jal LengthOfLine
     nop
    slt $v0, $v0, $s0
    beq $v0, $zero, 2f
     nop
    lbu $v0, 0x18($s2)
    lw $a0, 0x10($s4)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    j 3f
     addu $v0, $a0, $v0
2:
    lw $s2, 0x0($s2)
    bne $s2, $zero, 1b
     addu $v0, $zero, $zero
3:
    lw $ra, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8005C60C TouchPushByBall
# WHAT IT DOES: Pushes a rider away from a thing.
# HOW: Two balls; the thing stays where it is.
# Entry: the thing's place, its radius, the rider. Exit: 1 when they touched, else 0.
.section .text.TouchPushByBall, "ax", @progbits
.globl TouchPushByBall
TouchPushByBall:
    addiu $sp, $sp, -0x48
    addu $v0, $a0, $zero
    sw $s0, 0x28($sp)
    addu $s0, $a1, $zero
    sw $s6, 0x40($sp)
    addu $s6, $a2, $zero
    addiu $a0, $sp, 0x10
    addu $a1, $v0, $zero
    li $a2, 0xC
    sw $ra, 0x44($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    jal memcpy
     sw $s1, 0x2C($sp)
    lw $v0, 0x434($s6)
    lw $v1, 0xAD4($s6)
    lw $a0, 0x10($sp)
    addu $v0, $v0, $v1
    subu $a1, $a0, $v0
    sw $a1, 0x10($sp)
    lw $v0, 0x438($s6)
    lw $v1, 0xAD8($s6)
    lw $a0, 0x14($sp)
    addu $v0, $v0, $v1
    subu $a3, $a0, $v0
    sw $a3, 0x14($sp)
    lw $v0, 0x43C($s6)
    lw $v1, 0xADC($s6)
    lw $a0, 0x18($sp)
    addu $v0, $v0, $v1
    subu $a2, $a0, $v0
    sw $a2, 0x18($sp)
    lw $v0, 0xAE0($s6)
    addu $s5, $s0, $v0
    subu $v1, $zero, $s5
    slt $v0, $v1, $a1
    beq $v0, $zero, 2f
     slt $v0, $a1, $s5
    beq $v0, $zero, 2f
     slt $v0, $v1, $a3
    beq $v0, $zero, 2f
     slt $v0, $a3, $s5
    beq $v0, $zero, 2f
     slt $v0, $v1, $a2
    beq $v0, $zero, 2f
     slt $v0, $a2, $s5
    beq $v0, $zero, 2f
     mult $a1, $a1
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $a3, $a3
    mfhi $t0
    mflo $t1
    nop
    nop
    mult $a2, $a2
    sw $t0, 0x20($sp)
    sw $t1, 0x24($sp)
    addu $a1, $a1, $t1
    sltu $a2, $a1, $t1
    addu $a0, $a0, $t0
    addu $a0, $a0, $a2
    mfhi $v0
    mflo $v1
    addu $a1, $a1, $v1
    sltu $a2, $a1, $v1
    addu $a0, $a0, $v0
    jal SquareRootLong
     addu $a0, $a0, $a2
    addu $v1, $v0, $zero
    slt $v0, $v1, $s5
    beql $v0, $zero, 3f
     addu $v0, $zero, $zero
    beql $v1, $zero, 1f
     li $v1, 0x1
1:
    lw $s4, 0x10($sp)
    mult $s4, $s5
    addu $s1, $v1, $zero
    sra $s0, $v1, 31
    lw $s3, 0x14($sp)
    mfhi $a0
    mflo $a1
    addu $a2, $s0, $zero
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    mult $s3, $s5
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    lw $s2, 0x18($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     subu $s4, $v1, $s4
    nop
    mult $s2, $s5
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    subu $s3, $v1, $s3
    sw $s4, 0x10($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s3, 0x14($sp)
    subu $s2, $v1, $s2
    sw $s2, 0x18($sp)
    lw $v0, 0x434($s6)
    subu $v0, $v0, $s4
    sw $v0, 0x434($s6)
    lw $v0, 0x438($s6)
    lw $v1, 0x14($sp)
    subu $v0, $v0, $v1
    lw $v1, 0x43C($s6)
    sw $v0, 0x438($s6)
    lw $a0, 0x18($sp)
    li $v0, 0x1
    subu $v1, $v1, $a0
    j 3f
     sw $v1, 0x43C($s6)
2:
    addu $v0, $zero, $zero
3:
    lw $ra, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8005C838 TouchAddTarget
# WHAT IT DOES: Hangs a rider into the list of those that can be hit.
# HOW: At its head.
# Entry: what of him can be hit. Exit: nothing.
.section .text.TouchAddTarget, "ax", @progbits
.globl TouchAddTarget
TouchAddTarget:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $v1, 0x2C($v0)
    sw $v1, 0x0($s0)
    sw $s0, 0x2C($v0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
