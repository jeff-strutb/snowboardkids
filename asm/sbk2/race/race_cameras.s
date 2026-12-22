# The cameras of the race: the one behind a rider, the one that turns round
# the start, and the ones that follow a list of places in a demo.

.set noreorder
.set noat
.set nomacro

# @routine 8003C170 ChaseCameraInit
# WHAT IT DOES: Starts the camera behind a rider.
# HOW: Puts it 0x40 units behind the rider's direction and goes on with ChaseCameraFollow in the same frame.
# Entry: its work, with the rider and the view. Exit: nothing.
.section .text.ChaseCameraInit, "ax", @progbits
.globl ChaseCameraInit
ChaseCameraInit:
    addiu $sp, $sp, -0x60
    sw $s1, 0x54($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x5C($sp)
    sw $s2, 0x58($sp)
    jal SceneMemory
     sw $s0, 0x50($sp)
    lui $v1, 0xFFC0                      # 0xFFC00000
    sw $zero, 0x14($sp)
    sw $zero, 0x10($sp)
    sw $v1, 0x18($sp)
    lbu $a0, 0xC($s1)
    addu $s2, $v0, $zero
    lw $a1, 0x10($s2)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    lhu $a1, 0xA94($v0)
    addiu $s0, $sp, 0x30
    jal TurnY
     addu $a0, $s0, $zero
    addiu $a0, $sp, 0x10
    addu $a1, $s0, $zero
    jal PointTurn
     addiu $a2, $sp, 0x20
    lbu $v0, 0xC($s1)
    lw $a0, 0x10($s2)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lw $v0, 0x434($v0)
    lw $v1, 0x20($sp)
    lbu $a0, 0xC($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x0($s1)
    lw $a1, 0x10($s2)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    lw $v1, 0x24($sp)
    addu $v0, $v0, $a1
    lw $v0, 0x438($v0)
    lbu $a0, 0xC($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x4($s1)
    lw $a1, 0x10($s2)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    lw $v1, 0x43C($v0)
    lw $a1, 0x28($sp)
    lui $a0, %hi(ChaseCameraFollow)
    addiu $a0, $a0, %lo(ChaseCameraFollow)
    lui $v0, 0x60                        # 0x00600000
    sw $v0, 0x10($s1)
    lui $v0, 0x2                         # 0x00020000
    sw $v0, 0x1C($s1)
    lui $v0, 0x2C                        # 0x002C0000
    sw $v0, 0x18($s1)
    lui $v0, 0x1E                        # 0x001E0000
    sw $zero, 0x20($s1)
    sw $zero, 0x24($s1)
    sw $v0, 0x14($s1)
    addu $v1, $v1, $a1
    jal TaskRunStep
     sw $v1, 0x8($s1)
    lw $ra, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 8003C2BC ChaseCameraFollow
# WHAT IT DOES: Moves the camera behind a rider for a frame and looks through it.
# HOW: Follows the rider's height by at most 0x4000 a frame, keeps its distance between near and far by scaling the line
#   to the rider, and moves up along its own upward line so that the rider stands low in the picture. It stays 0xA0000
#   above the ground, and turns round for a rider who looks back. After the goal it draws away sideways.
# Entry: its work. Exit: nothing.
.section .text.ChaseCameraFollow, "ax", @progbits
.globl ChaseCameraFollow
ChaseCameraFollow:
    addiu $sp, $sp, -0x80
    sw $s3, 0x64($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x7C($sp)
    sw $fp, 0x78($sp)
    sw $s7, 0x74($sp)
    sw $s6, 0x70($sp)
    sw $s5, 0x6C($sp)
    sw $s4, 0x68($sp)
    sw $s2, 0x60($sp)
    sw $s1, 0x5C($sp)
    jal SceneMemory
     sw $s0, 0x58($sp)
    addu $fp, $v0, $zero
    lbu $v0, 0x76($fp)
    bne $v0, $zero, 25f
     nop
    lbu $v0, 0xC($s3)
    lw $a0, 0x10($fp)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lbu $v0, 0xBC3($v0)
    beq $v0, $zero, 3f
     lui $v0, 0xFFC0                      # 0xFFC00000
    sw $zero, 0x34($sp)
    sw $zero, 0x30($sp)
    sw $v0, 0x38($sp)
    lbu $v0, 0xC($s3)
    lw $a0, 0x10($fp)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a0, $v0, $a0
    lbu $v1, 0xBC3($a0)
    li $v0, 0x2
    bne $v1, $v0, 1f
     li $a1, 0x1000
    j 2f
     addiu $a0, $sp, 0x10
1:
    lhu $a1, 0xA94($a0)
    addiu $a0, $sp, 0x10
2:
    jal TurnY
     nop
    addiu $a0, $sp, 0x30
    addiu $a1, $sp, 0x10
    jal PointTurn
     addiu $a2, $sp, 0x40
    lbu $v0, 0xC($s3)
    lw $a0, 0x10($fp)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lw $v0, 0x434($v0)
    lw $v1, 0x40($sp)
    lbu $a0, 0xC($s3)
    addu $v0, $v0, $v1
    sw $v0, 0x0($s3)
    lw $a1, 0x10($fp)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    lw $v1, 0x44($sp)
    addu $v0, $v0, $a1
    lw $v0, 0x438($v0)
    lbu $a0, 0xC($s3)
    addu $v0, $v0, $v1
    sw $v0, 0x4($s3)
    lw $a1, 0x10($fp)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    lw $v1, 0x48($sp)
    addu $v0, $v0, $a1
    lw $v0, 0x43C($v0)
    lbu $a0, 0xC($s3)
    addu $v0, $v0, $v1
    sw $v0, 0x8($s3)
    lw $a1, 0x10($fp)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    sb $zero, 0xBC3($v0)
3:
    lbu $v0, 0xC($s3)
    lw $a0, 0x10($fp)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lw $v0, 0x438($v0)
    lw $v1, 0x4($s3)
    subu $s4, $v0, $v1
    slti $v0, $s4, 0x4001
    beql $v0, $zero, 4f
     li $s4, 0x4000
4:
    slti $v0, $s4, -0x4000
    bnel $v0, $zero, 5f
     li $s4, -0x4000
5:
    addu $v0, $v1, $s4
    sw $v0, 0x4($s3)
    lbu $v0, 0x7C($fp)
    beq $v0, $zero, 10f
     lui $v0, 0x1                         # 0x0001FFFF
    lw $v1, 0x1C($s3)
    ori $v0, $v0, 0xFFFF
    slt $v0, $v0, $v1
    bne $v0, $zero, 6f
     addiu $v0, $v1, 0x1000
    sw $v0, 0x1C($s3)
6:
    lw $v1, 0x10($s3)
    lui $v0, 0x96                        # 0x00960000
    subu $v0, $v0, $v1
    bltzl $v0, 7f
     addiu $v0, $v0, 0x1F
7:
    lw $a3, 0x14($s3)
    sra $v0, $v0, 5
    addu $v0, $v1, $v0
    sw $v0, 0x10($s3)
    lui $v0, 0x60                        # 0x00600000
    subu $v0, $v0, $a3
    bltzl $v0, 8f
     addiu $v0, $v0, 0x1F
8:
    addiu $a0, $s3, 0x1C
    addiu $a1, $s3, 0x28
    addiu $a2, $sp, 0x30
    sra $v0, $v0, 5
    addu $v0, $a3, $v0
    jal PointTurn
     sw $v0, 0x14($s3)
    lw $v0, 0x0($s3)
    lw $v1, 0x30($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x0($s3)
    lw $v0, 0x8($s3)
    lw $v1, 0x38($sp)
    lw $a0, 0x18($s3)
    addu $v0, $v0, $v1
    sw $v0, 0x8($s3)
    lui $v0, 0x40                        # 0x00400000
    beq $a0, $v0, 17f
     subu $v0, $v0, $a0
    bltzl $v0, 9f
     addiu $v0, $v0, 0x1F
9:
    sra $v0, $v0, 5
    j 16f
     addu $v0, $a0, $v0
10:
    lw $v1, 0x10($s3)
    lui $v0, 0x60                        # 0x00600000
    subu $v0, $v0, $v1
    bltzl $v0, 11f
     addiu $v0, $v0, 0x1F
11:
    lbu $a0, 0xC($s3)
    sra $v0, $v0, 5
    addu $v0, $v1, $v0
    sw $v0, 0x10($s3)
    lw $a1, 0x10($fp)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    lw $v0, 0xB84($v0)
    andi $v0, $v0, 0x1000
    beq $v0, $zero, 13f
     lui $v0, 0x1A                        # 0x001A0000
    lw $a0, 0x18($s3)
    subu $v1, $v0, $a0
    slti $v0, $v1, 0x6001
    beql $v0, $zero, 12f
     li $v1, 0x6000
12:
    slti $v0, $v1, -0x6000
    bnel $v0, $zero, 15f
     li $v1, -0x6000
    j 16f
     addu $v0, $a0, $v1
13:
    lw $a0, 0x18($s3)
    lui $v0, 0x2C                        # 0x002C0000
    subu $v1, $v0, $a0
    slti $v0, $v1, 0x3001
    beql $v0, $zero, 14f
     li $v1, 0x3000
14:
    slti $v0, $v1, -0x3000
    bnel $v0, $zero, 15f
     li $v1, -0x3000
15:
    addu $v0, $a0, $v1
16:
    sw $v0, 0x18($s3)
17:
    lbu $v1, 0xC($s3)
    lw $a0, 0x10($fp)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v1, $v0, 7
    subu $v1, $v1, $v0
    sll $v1, $v1, 3
    addu $v1, $v1, $a0
    lw $a0, 0x0($s3)
    lw $v0, 0x434($v1)
    subu $s7, $a0, $v0
    mult $s7, $s7
    lw $a0, 0x8($s3)
    lw $v0, 0x43C($v1)
    mfhi $a2
    mflo $a3
    subu $s2, $a0, $v0
    nop
    mult $s2, $s2
    mfhi $t4
    mflo $t5
    sw $t4, 0x50($sp)
    sw $t5, 0x54($sp)
    addu $a1, $a3, $t5
    sltu $v0, $a1, $t5
    addu $a0, $a2, $t4
    jal SquareRootLong
     addu $a0, $a0, $v0
    lw $s4, 0x14($s3)
    addu $s6, $v0, $zero
    slt $v0, $s6, $s4
    beq $v0, $zero, 19f
     nop
    bne $s6, $zero, 18f
     mult $s7, $s4
    li $s2, 0x1
    li $s6, 0x1
18:
    addu $s1, $s6, $zero
    sra $s0, $s6, 31
    mfhi $a0
    mflo $a1
    addu $a2, $s0, $zero
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    mult $s2, $s4
    addu $s7, $v1, $zero
    addu $a2, $s0, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    lbu $a0, 0xC($s3)
    lw $a2, 0x10($fp)
    sll $a1, $a0, 1
    addu $a1, $a1, $a0
    sll $a0, $a1, 7
    subu $a0, $a0, $a1
    sll $a0, $a0, 3
    addu $a0, $a0, $a2
    lw $a0, 0x434($a0)
    lbu $a2, 0xC($s3)
    addu $a0, $s7, $a0
    sw $a0, 0x0($s3)
    lw $a3, 0x10($fp)
    sll $a1, $a2, 1
    addu $a1, $a1, $a2
    sll $a0, $a1, 7
    subu $a0, $a0, $a1
    sll $a0, $a0, 3
    addu $a0, $a0, $a3
    lw $a0, 0x43C($a0)
    addu $a0, $v1, $a0
    sw $a0, 0x8($s3)
19:
    lbu $v1, 0xC($s3)
    lw $a0, 0x10($fp)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v1, $v0, 7
    subu $v1, $v1, $v0
    sll $v1, $v1, 3
    addu $v1, $v1, $a0
    lw $a0, 0x0($s3)
    lw $v0, 0x434($v1)
    subu $s7, $a0, $v0
    mult $s7, $s7
    lw $a0, 0x4($s3)
    lw $v0, 0x438($v1)
    mfhi $t0
    mflo $t1
    subu $s4, $a0, $v0
    nop
    mult $s4, $s4
    lw $a0, 0x8($s3)
    lw $v0, 0x43C($v1)
    mfhi $a2
    mflo $a3
    subu $s2, $a0, $v0
    nop
    mult $s2, $s2
    addu $a1, $t1, $a3
    sltu $v0, $a1, $a3
    addu $a0, $t0, $a2
    addu $a0, $a0, $v0
    mfhi $t4
    mflo $t5
    sw $t4, 0x50($sp)
    sw $t5, 0x54($sp)
    addu $a1, $a1, $t5
    sltu $v0, $a1, $t5
    addu $a0, $a0, $t4
    jal SquareRootLong
     addu $a0, $a0, $v0
    lw $v1, 0x10($s3)
    addu $s6, $v0, $zero
    lui $v0, 0x1                         # 0x00010000
    addu $s5, $v1, $v0
    slt $v0, $s5, $s6
    beq $v0, $zero, 20f
     mult $s7, $s5
    addu $s1, $s6, $zero
    sra $s0, $s6, 31
    mfhi $a0
    mflo $a1
    addu $a2, $s0, $zero
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    mult $s4, $s5
    addu $s7, $v1, $zero
    mfhi $a0
    mflo $a1
    addu $a2, $s0, $zero
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    mult $s2, $s5
    addu $s4, $v1, $zero
    addu $a2, $s0, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    lbu $a0, 0xC($s3)
    lw $a2, 0x10($fp)
    sll $a1, $a0, 1
    addu $a1, $a1, $a0
    sll $a0, $a1, 7
    subu $a0, $a0, $a1
    sll $a0, $a0, 3
    addu $a0, $a0, $a2
    lw $a0, 0x434($a0)
    lbu $a2, 0xC($s3)
    addu $a0, $s7, $a0
    sw $a0, 0x0($s3)
    lw $a3, 0x10($fp)
    sll $a1, $a2, 1
    addu $a1, $a1, $a2
    sll $a0, $a1, 7
    subu $a0, $a0, $a1
    sll $a0, $a0, 3
    lbu $a2, 0xC($s3)
    addu $a0, $a0, $a3
    lw $a0, 0x438($a0)
    sll $a1, $a2, 1
    addu $a1, $a1, $a2
    addu $a0, $s4, $a0
    sw $a0, 0x4($s3)
    lw $a3, 0x10($fp)
    sll $a0, $a1, 7
    subu $a0, $a0, $a1
    sll $a0, $a0, 3
    addu $a0, $a0, $a3
    lw $a0, 0x43C($a0)
    addu $s2, $v1, $zero
    addu $a0, $s2, $a0
    sw $a0, 0x8($s3)
20:
    lw $s5, 0x10($s3)
    slt $v0, $s6, $s5
    beq $v0, $zero, 21f
     mult $s7, $s5
    addu $s1, $s6, $zero
    sra $s0, $s6, 31
    mfhi $a0
    mflo $a1
    addu $a2, $s0, $zero
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    mult $s4, $s5
    addu $s7, $v1, $zero
    mfhi $a0
    mflo $a1
    addu $a2, $s0, $zero
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    mult $s2, $s5
    addu $s4, $v1, $zero
    addu $a2, $s0, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    lbu $a0, 0xC($s3)
    lw $a2, 0x10($fp)
    sll $a1, $a0, 1
    addu $a1, $a1, $a0
    sll $a0, $a1, 7
    subu $a0, $a0, $a1
    sll $a0, $a0, 3
    addu $a0, $a0, $a2
    lw $a0, 0x434($a0)
    lbu $a2, 0xC($s3)
    addu $a0, $s7, $a0
    sw $a0, 0x0($s3)
    lw $a3, 0x10($fp)
    sll $a1, $a2, 1
    addu $a1, $a1, $a2
    sll $a0, $a1, 7
    subu $a0, $a0, $a1
    sll $a0, $a0, 3
    lbu $a2, 0xC($s3)
    addu $a0, $a0, $a3
    lw $a0, 0x438($a0)
    sll $a1, $a2, 1
    addu $a1, $a1, $a2
    addu $a0, $s4, $a0
    sw $a0, 0x4($s3)
    lw $a3, 0x10($fp)
    sll $a0, $a1, 7
    subu $a0, $a0, $a1
    sll $a0, $a0, 3
    addu $a0, $a0, $a3
    lw $a0, 0x43C($a0)
    addu $a0, $v1, $a0
    sw $a0, 0x8($s3)
21:
    addu $a0, $s3, $zero
    lbu $v0, 0xC($s3)
    addiu $s2, $s3, 0x28
    addu $a2, $s2, $zero
    lw $a1, 0x10($fp)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal XformLookAt
     addiu $a1, $a1, 0x434
    lhu $a0, 0x2E($s3)
    lw $a1, 0x18($s3)
    sll $a0, $a0, 16
    sra $v1, $a0, 16
    sra $v0, $a0, 31
    addu $s1, $a1, $zero
    sra $s0, $a1, 31
    multu $v1, $s1
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v1, $s0
    mflo $t0
    nop
    nop
    mult $s1, $v0
    mflo $v0
    li $a2, 0x0
    li $a3, 0x2000
    addu $a0, $a0, $t0
    jal __divdi3
     addu $a0, $a0, $v0
    lhu $a0, 0x30($s3)
    sll $a0, $a0, 16
    sra $t1, $a0, 16
    sra $t0, $a0, 31
    multu $t1, $s1
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s0
    mflo $t2
    nop
    nop
    mult $s1, $t0
    mflo $t0
    addu $s7, $v1, $zero
    li $a2, 0x0
    li $a3, 0x2000
    addu $a0, $a0, $t2
    jal __divdi3
     addu $a0, $a0, $t0
    lhu $a0, 0x32($s3)
    sll $a0, $a0, 16
    sra $t1, $a0, 16
    sra $t0, $a0, 31
    multu $t1, $s1
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s0
    mflo $t2
    nop
    nop
    mult $s1, $t0
    mflo $t0
    addu $s4, $v1, $zero
    li $a2, 0x0
    li $a3, 0x2000
    addu $a0, $a0, $t2
    jal __divdi3
     addu $a0, $a0, $t0
    lw $a0, 0x3C($s3)
    lw $a1, 0x40($s3)
    addu $a0, $a0, $s7
    sw $a0, 0x3C($s3)
    lw $a0, 0x44($s3)
    addu $a1, $a1, $s4
    sw $a1, 0x40($s3)
    lbu $a1, 0xC($s3)
    addu $a0, $v1, $a0
    sw $a0, 0x44($s3)
    lw $a0, 0x10($fp)
    sll $v1, $a1, 1
    addu $v1, $v1, $a1
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a0, $v0, $a0
    lw $v0, 0xB84($a0)
    andi $v0, $v0, 0x200
    bne $v0, $zero, 22f
     addiu $s0, $fp, 0x30
    lhu $a2, 0xB94($a0)
    addu $a1, $s0, $zero
    jal GroundFindCell
     addu $a3, $s3, $zero
    addu $a0, $s0, $zero
    andi $a1, $v0, 0xFFFF
    addiu $a2, $s3, 0x3C
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    lw $a3, 0x40($s3)
    lui $v1, 0xA                         # 0x000A0000
    addu $v1, $v0, $v1
    slt $v0, $a3, $v1
    beq $v0, $zero, 22f
     addu $a0, $s3, $zero
    addu $a2, $s2, $zero
    lw $v0, 0x4($s3)
    lbu $a1, 0xC($s3)
    subu $v1, $v1, $a3
    addu $v0, $v0, $v1
    sll $v1, $a1, 1
    addu $v1, $v1, $a1
    sw $v0, 0x4($s3)
    sll $v0, $v1, 7
    lw $a1, 0x10($fp)
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    jal XformLookAt
     addiu $a1, $a1, 0x434
    lhu $a0, 0x2E($s3)
    lw $a1, 0x18($s3)
    sll $a0, $a0, 16
    sra $v1, $a0, 16
    sra $v0, $a0, 31
    addu $s1, $a1, $zero
    sra $s0, $a1, 31
    multu $v1, $s1
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v1, $s0
    mflo $t0
    nop
    nop
    mult $s1, $v0
    mflo $v0
    li $a2, 0x0
    li $a3, 0x2000
    addu $a0, $a0, $t0
    jal __divdi3
     addu $a0, $a0, $v0
    lhu $a0, 0x30($s3)
    sll $a0, $a0, 16
    sra $t1, $a0, 16
    sra $t0, $a0, 31
    multu $t1, $s1
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s0
    mflo $t2
    nop
    nop
    mult $s1, $t0
    mflo $t0
    addu $s7, $v1, $zero
    li $a2, 0x0
    li $a3, 0x2000
    addu $a0, $a0, $t2
    jal __divdi3
     addu $a0, $a0, $t0
    lhu $a0, 0x32($s3)
    sll $a0, $a0, 16
    sra $t1, $a0, 16
    sra $t0, $a0, 31
    multu $t1, $s1
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s0
    mflo $t2
    nop
    nop
    mult $s1, $t0
    mflo $t0
    addu $s4, $v1, $zero
    li $a2, 0x0
    li $a3, 0x2000
    addu $a0, $a0, $t2
    jal __divdi3
     addu $a0, $a0, $t0
    lw $a0, 0x3C($s3)
    lw $a1, 0x40($s3)
    lw $a2, 0x44($s3)
    addu $a0, $a0, $s7
    addu $a1, $a1, $s4
    addu $a2, $v1, $a2
    sw $a0, 0x3C($s3)
    sw $a1, 0x40($s3)
    sw $a2, 0x44($s3)
22:
    lbu $v0, 0xC($s3)
    lw $a0, 0x10($fp)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v1, $v0, $a0
    lhu $v0, 0xB7C($v1)
    andi $v0, $v0, 0x10
    beq $v0, $zero, 23f
     nop
    lw $v0, 0xB84($v1)
    andi $v0, $v0, 0x100
    bne $v0, $zero, 23f
     nop
    lhu $v0, 0x28($s3)
    lhu $v1, 0x2A($s3)
    lhu $a0, 0x2C($s3)
    lhu $a1, 0x34($s3)
    lhu $a2, 0x36($s3)
    lhu $a3, 0x38($s3)
    lbu $t0, 0xC($s3)
    subu $v0, $zero, $v0
    subu $v1, $zero, $v1
    subu $a0, $zero, $a0
    subu $a1, $zero, $a1
    subu $a2, $zero, $a2
    subu $a3, $zero, $a3
    sh $v0, 0x28($s3)
    sh $v1, 0x2A($s3)
    sh $a0, 0x2C($s3)
    sh $a1, 0x34($s3)
    sh $a2, 0x36($s3)
    sh $a3, 0x38($s3)
    lw $a0, 0x10($fp)
    sll $v1, $t0, 1
    addu $v1, $v1, $t0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lw $v0, 0x434($v0)
    lbu $a0, 0xC($s3)
    sw $v0, 0x3C($s3)
    lw $a1, 0x10($fp)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    lw $v0, 0x438($v0)
    lbu $a0, 0xC($s3)
    lui $v1, 0x30                        # 0x00300000
    addu $v0, $v0, $v1
    sw $v0, 0x40($s3)
    lw $a1, 0x10($fp)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    lw $v0, 0x43C($v0)
    sw $v0, 0x44($s3)
23:
    lbu $a0, 0xD($s3)
    addiu $s0, $s3, 0x28
    addu $a1, $s0, $zero
    jal ViewGroupSetCamera
     addiu $a0, $a0, 0x64
    addiu $a0, $sp, 0x24
    lbu $v1, 0xC($s3)
    li $a2, 0xC
    lw $a3, 0x10($fp)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $a1, $v0, 7
    subu $a1, $a1, $v0
    sll $a1, $a1, 3
    addu $a1, $a1, $a3
    jal memcpy
     addiu $a1, $a1, 0x434
    lbu $a2, 0xD($s3)
    lw $a0, 0x10($fp)
    sll $v1, $a2, 1
    addu $v1, $v1, $a2
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lbu $v0, 0xBCA($v0)
    bne $v0, $zero, 24f
     addu $a0, $s0, $zero
    sll $a1, $a2, 24
    jal SoundPutEar
     sra $a1, $a1, 24
    j 25f
     nop
24:
    li $a1, 0x30
    sll $a2, $a2, 24
    jal SoundPutEarWithEcho
     sra $a2, $a2, 24
25:
    lw $ra, 0x7C($sp)
    lw $fp, 0x78($sp)
    lw $s7, 0x74($sp)
    lw $s6, 0x70($sp)
    lw $s5, 0x6C($sp)
    lw $s4, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 8003CEC4 ChaseCameraMake
# WHAT IT DOES: Makes the camera behind a rider.
# HOW: A task of kind 1 that runs after the riders have moved; the view has the rider's number.
# Entry: the rider. Exit: nothing.
.section .text.ChaseCameraMake, "ax", @progbits
.globl ChaseCameraMake
ChaseCameraMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(ChaseCameraInit)
    addiu $a0, $a0, %lo(ChaseCameraInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xD2
    beq $v0, $zero, 1f
     nop
    sb $s0, 0xC($v0)
    sb $s0, 0xD($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003CF0C StartCameraInit
# WHAT IT DOES: Starts the camera that turns round the start.
# HOW: Clears its angle.
# Entry: its work. Exit: nothing.
.section .text.StartCameraInit, "ax", @progbits
.globl StartCameraInit
StartCameraInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $a0, %hi(StartCameraTurn)
    addiu $a0, $a0, %lo(StartCameraTurn)
    jal TaskRunStep
     sh $zero, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003CF40 StartCameraTurn
# WHAT IT DOES: Turns round the first rider before the start, and ends in a flash of white.
# HOW: Turns 0x58 a frame; the screen goes white at 0x12E8 and comes back at 0x1EF0, when the task ends and the race goes on.
# Entry: its work. Exit: nothing.
.section .text.StartCameraTurn, "ax", @progbits
.globl StartCameraTurn
StartCameraTurn:
    addiu $sp, $sp, -0xA0
    sw $s0, 0x88($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x98($sp)
    sw $s3, 0x94($sp)
    sw $s2, 0x90($sp)
    jal SceneMemory
     sw $s1, 0x8C($sp)
    addiu $s2, $sp, 0x10
    addu $a0, $s2, $zero
    lui $s3, %hi(identity_matrix)
    addiu $s3, $s3, %lo(identity_matrix)
    addu $a1, $s3, $zero
    li $a2, 0x20
    jal memcpy
     addu $s1, $v0, $zero
    lui $v0, 0x1E                        # 0x001E0000
    sw $v0, 0x28($sp)
    lui $v0, 0x87                        # 0x00870000
    sw $v0, 0x2C($sp)
    lhu $v0, 0x0($s0)
    li $v1, 0x12E8
    addiu $v0, $v0, 0x58
    sh $v0, 0x0($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 1f
     nop
    lw $a0, 0x0($s1)
    li $a1, 0xFF
    li $a2, 0xFF
    jal ViewSetFadeColour
     li $a3, 0xFF
    lw $a0, 0x0($s1)
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x20
1:
    lh $v1, 0x0($s0)
    li $v0, 0x1EF0
    bne $v1, $v0, 2f
     addu $a1, $v1, $zero
    lbu $v0, 0x79($s1)
    addiu $v0, $v0, -0x1
    jal TaskEnd
     sb $v0, 0x79($s1)
    lw $a0, 0x0($s1)
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0x10
    j 3f
     nop
2:
    addiu $s0, $sp, 0x30
    addu $a0, $s0, $zero
    addiu $a1, $a1, 0x1000
    jal TurnY
     andi $a1, $a1, 0xFFFF
    addiu $a0, $sp, 0x44
    addiu $a1, $s3, 0x14
    jal memcpy
     li $a2, 0xC
    addu $a0, $s2, $zero
    addu $a1, $s0, $zero
    addiu $s0, $sp, 0x50
    jal XformJoin
     addu $a2, $s0, $zero
    lw $a1, 0x10($s1)
    addu $a0, $s0, $zero
    addu $a2, $s2, $zero
    jal XformJoin
     addiu $a1, $a1, 0x950
    lw $a1, 0x10($s1)
    lui $a0, %hi(start_camera_aim_offset)
    addiu $a0, $a0, %lo(start_camera_aim_offset)
    addiu $a2, $sp, 0x70
    jal PointTurn
     addiu $a1, $a1, 0x950
    li $a0, 0x64
    lw $v0, 0x24($sp)
    lw $a3, 0x70($sp)
    lw $v1, 0x28($sp)
    lw $t0, 0x74($sp)
    lw $a2, 0x2C($sp)
    lw $t1, 0x78($sp)
    addu $a1, $s2, $zero
    addu $v0, $v0, $a3
    addu $v1, $v1, $t0
    addu $a2, $a2, $t1
    sw $v0, 0x24($sp)
    sw $v1, 0x28($sp)
    jal ViewGroupSetCamera
     sw $a2, 0x2C($sp)
3:
    lw $ra, 0x98($sp)
    lw $s3, 0x94($sp)
    lw $s2, 0x90($sp)
    lw $s1, 0x8C($sp)
    lw $s0, 0x88($sp)
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 8003D0C8 StartCameraMake
# WHAT IT DOES: Makes the camera that turns round the start.
# HOW: A task of kind 1.
# Entry: nothing. Exit: nothing.
.section .text.StartCameraMake, "ax", @progbits
.globl StartCameraMake
StartCameraMake:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(StartCameraInit)
    addiu $a0, $a0, %lo(StartCameraInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xF0
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003D0F4 DemoShotInit
# WHAT IT DOES: Starts a shot of a demo.
# HOW: Takes the shot's two lists, puts the eye and the aim at their first places, and passes over a first place that has no frames.
# Entry: its work, with the shot's number. Exit: nothing.
.section .text.DemoShotInit, "ax", @progbits
.globl DemoShotInit
DemoShotInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lb $v1, 0x26($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(demo_shots+0x4)
    addu $at, $at, $v0
    lw $v0, %lo(demo_shots+0x4)($at)
    lb $v1, 0x26($s0)
    sw $v0, 0x18($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(demo_shots+0x8)
    addu $at, $at, $v0
    lw $v0, %lo(demo_shots+0x8)($at)
    lb $v1, 0x26($s0)
    lw $a1, 0x18($s0)
    sw $v0, 0x1C($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(demo_shots)
    addu $at, $at, $v0
    lhu $v0, %lo(demo_shots)($at)
    lb $v1, 0x26($s0)
    sb $v0, 0x24($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(demo_shots+0x2)
    addu $at, $at, $v0
    lhu $v0, %lo(demo_shots+0x2)($at)
    li $a2, 0xC
    addiu $a1, $a1, 0x4
    jal memcpy
     sb $v0, 0x25($s0)
    lw $v0, 0x18($s0)
    lhu $v0, 0x0($v0)
    bne $v0, $zero, 1f
     sh $v0, 0x20($s0)
    lw $v0, 0x18($s0)
    addiu $v1, $v0, 0x10
    sw $v1, 0x18($s0)
    lhu $v0, 0x10($v0)
    sh $v0, 0x20($s0)
1:
    lw $a1, 0x1C($s0)
    beq $a1, $zero, 2f
     addiu $a0, $s0, 0xC
    addiu $a1, $a1, 0x4
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x1C($s0)
    lhu $v0, 0x0($v0)
    bne $v0, $zero, 2f
     sh $v0, 0x22($s0)
    lw $v0, 0x1C($s0)
    addiu $v1, $v0, 0x10
    sw $v1, 0x1C($s0)
    lhu $v0, 0x10($v0)
    sh $v0, 0x22($s0)
2:
    lui $a0, %hi(DemoShotMove)
    jal TaskRunStep
     addiu $a0, $a0, %lo(DemoShotMove)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003D210 DemoShotMove
# WHAT IT DOES: Moves the camera of a demo's shot for a frame and looks through it.
# HOW: Goes the part of the way to the next place that the frames left give. The aim goes along its own list or follows one of the first three riders.
# Entry: its work. Exit: nothing.
.section .text.DemoShotMove, "ax", @progbits
.globl DemoShotMove
DemoShotMove:
    addiu $sp, $sp, -0x50
    sw $s0, 0x40($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x48($sp)
    jal SceneMemory
     sw $s1, 0x44($sp)
    lb $v1, 0x24($s0)
    bne $v1, $zero, 7f
     addu $s1, $v0, $zero
    lw $v0, 0x18($s0)
    lw $v1, 0x0($s0)
    lw $v0, 0x4($v0)
    lh $a0, 0x20($s0)
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $a0, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 2f
     nop
    break 6
2:
    mflo $v0
    lw $a0, 0x18($s0)
    addu $v1, $v1, $v0
    sw $v1, 0x0($s0)
    lw $v0, 0x8($a0)
    lw $v1, 0x4($s0)
    lh $a0, 0x20($s0)
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $a0, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 4f
     nop
    break 6
4:
    mflo $v0
    lw $a0, 0x18($s0)
    addu $v1, $v1, $v0
    sw $v1, 0x4($s0)
    lw $v1, 0xC($a0)
    lw $a0, 0x8($s0)
    lh $v0, 0x20($s0)
    subu $v1, $v1, $a0
    div $zero, $v1, $v0
    bne $v0, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $v0, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 6f
     nop
    break 6
6:
    mflo $v1
    lhu $v0, 0x20($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x20($s0)
    sll $v0, $v0, 16
    addu $a0, $a0, $v1
    bne $v0, $zero, 7f
     sw $a0, 0x8($s0)
    lw $v0, 0x18($s0)
    addiu $v1, $v0, 0x10
    sw $v1, 0x18($s0)
    lhu $v0, 0x10($v0)
    sh $v0, 0x20($s0)
7:
    lb $v1, 0x25($s0)
    li $v0, 0x1
    beq $v1, $v0, 10f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 8f
     li $v0, 0x2
    beq $v1, $zero, 9f
     addiu $a0, $s0, 0xC
    j 21f
     addu $a0, $s0, $zero
8:
    beq $v1, $v0, 17f
     li $v0, 0x3
    beq $v1, $v0, 18f
     addiu $a0, $s0, 0xC
    j 21f
     addu $a0, $s0, $zero
9:
    lw $a1, 0x10($s1)
    li $a2, 0xC
    j 19f
     addiu $a1, $a1, 0x434
10:
    lw $v0, 0x1C($s0)
    lw $v1, 0xC($s0)
    lw $v0, 0x4($v0)
    lh $a0, 0x22($s0)
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $a0, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 12f
     nop
    break 6
12:
    mflo $v0
    lw $a0, 0x1C($s0)
    addu $v1, $v1, $v0
    sw $v1, 0xC($s0)
    lw $v0, 0x8($a0)
    lw $v1, 0x10($s0)
    lh $a0, 0x22($s0)
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 13f
     nop
    break 7
13:
    li $at, -0x1
    bne $a0, $at, 14f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 14f
     nop
    break 6
14:
    mflo $v0
    lw $a0, 0x1C($s0)
    addu $v1, $v1, $v0
    sw $v1, 0x10($s0)
    lw $v1, 0xC($a0)
    lw $a0, 0x14($s0)
    lh $v0, 0x22($s0)
    subu $v1, $v1, $a0
    div $zero, $v1, $v0
    bne $v0, $zero, 15f
     nop
    break 7
15:
    li $at, -0x1
    bne $v0, $at, 16f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 16f
     nop
    break 6
16:
    mflo $v1
    lhu $v0, 0x22($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x22($s0)
    sll $v0, $v0, 16
    addu $a0, $a0, $v1
    bne $v0, $zero, 20f
     sw $a0, 0x14($s0)
    lw $v0, 0x1C($s0)
    addiu $v1, $v0, 0x10
    sw $v1, 0x1C($s0)
    lhu $v0, 0x10($v0)
    j 20f
     sh $v0, 0x22($s0)
17:
    lw $a1, 0x10($s1)
    addiu $a0, $s0, 0xC
    li $a2, 0xC
    j 19f
     addiu $a1, $a1, 0x1C04
18:
    lw $a1, 0x10($s1)
    li $a2, 0xC
    addiu $a1, $a1, 0x101C
19:
    jal memcpy
     nop
    lw $v0, 0x10($s0)
    lui $v1, 0x20                        # 0x00200000
    addu $v0, $v0, $v1
    sw $v0, 0x10($s0)
20:
    addu $a0, $s0, $zero
21:
    addiu $a1, $a0, 0xC
    jal XformLookAt
     addiu $a2, $sp, 0x10
    li $a0, 0x64
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x10
    lw $v0, 0x10($s1)
    lbu $v0, 0xBCA($v0)
    bne $v0, $zero, 22f
     addiu $a0, $sp, 0x10
    jal SoundPutEar
     addu $a1, $zero, $zero
    j 23f
     nop
22:
    li $a1, 0x30
    jal SoundPutEarWithEcho
     addu $a2, $zero, $zero
23:
    lw $ra, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 8003D51C DemoShotMake
# WHAT IT DOES: Makes the camera for a shot of a demo.
# HOW: A task of kind 0 with the id 2, by which the last one is ended.
# Entry: the shot's number. Exit: nothing.
.section .text.DemoShotMake, "ax", @progbits
.globl DemoShotMake
DemoShotMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(DemoShotInit)
    addiu $a0, $a0, %lo(DemoShotInit)
    addu $a1, $zero, $zero
    li $a2, 0x2
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xF0
    bnel $v0, $zero, 1f
     sb $s0, 0x26($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
