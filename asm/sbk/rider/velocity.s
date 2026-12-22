# A rider's speed over the snow: its limits, and the push and friction along
# and across the board.

.set noreorder
.set noat
.set nomacro

# @routine 8008B508 RiderLimitSpeed
# WHAT IT DOES: Holds a speed to the rider's top speed.
# HOW: Shortens x and z together when they are longer than speed_limit; y is left.
# Entry: the speed, the rider. Exit: the speed, shortened.
.section .text.RiderLimitSpeed, "ax", @progbits
.globl RiderLimitSpeed
RiderLimitSpeed:
    addiu $sp, $sp, -0x48
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a1, 0x4C($sp)
    lw $a3, 0x0($a0)
    move $s0, $a0
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    sw $v0, 0x30($sp)
    sw $v1, 0x34($sp)
    lw $a3, 0x8($s0)
    nop
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t9, 0x34($sp)
    lw $t8, 0x30($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t8
    lw $t2, 0x4C($sp)
    nop
    lw $t0, 0x314($t2)
    nop
    slt $at, $t0, $v0
    beq $at, $zero, 1f
     move $a3, $t0
    lw $a1, 0x0($s0)
    sw $v0, 0x44($sp)
    sra $a2, $t0, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a3, 0x44($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x24($sp)
    sw $v1, 0x0($s0)
    lw $t8, 0x4C($sp)
    lw $a1, 0x8($s0)
    lw $a3, 0x314($t8)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a2, 0x20($sp)
    lw $a3, 0x24($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    sw $v1, 0x8($s0)
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8008B60C RiderLimitSpeedHalf
# WHAT IT DOES: Holds a speed to half the rider's top speed.
# HOW: As RiderLimitSpeed, with speed_limit halved.
# Entry: the speed, the rider. Exit: the speed, shortened.
.section .text.RiderLimitSpeedHalf, "ax", @progbits
.globl RiderLimitSpeedHalf
RiderLimitSpeedHalf:
    addiu $sp, $sp, -0x48
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a1, 0x4C($sp)
    lw $a3, 0x0($a0)
    move $s0, $a0
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    sw $v0, 0x30($sp)
    sw $v1, 0x34($sp)
    lw $a3, 0x8($s0)
    nop
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t9, 0x34($sp)
    lw $t8, 0x30($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t8
    lw $t2, 0x4C($sp)
    move $t1, $v0
    lw $t0, 0x314($t2)
    nop
    bgez $t0, 1f
     sra $t3, $t0, 1
    addiu $at, $t0, 0x1
    sra $t3, $at, 1
1:
    slt $at, $t3, $v0
    beq $at, $zero, 3f
     move $a3, $t3
    lw $a1, 0x0($s0)
    sw $t1, 0x44($sp)
    sra $a2, $t3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a3, 0x44($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x24($sp)
    sw $v1, 0x0($s0)
    lw $t9, 0x4C($sp)
    lw $t8, 0x8($s0)
    lw $t2, 0x314($t9)
    move $t5, $v1
    move $a1, $t8
    sra $a0, $t8, 31
    bgez $t2, 2f
     sra $t3, $t2, 1
    addiu $at, $t2, 0x1
    sra $t3, $at, 1
2:
    move $a3, $t3
    jal __ll_mul
     sra $a2, $t3, 31
    lw $a2, 0x20($sp)
    lw $a3, 0x24($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    sw $v1, 0x8($s0)
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8008B73C RiderPushAndFriction
# WHAT IT DOES: One frame of push and friction on a rider's speed.
# HOW: Turns the speed into the board's own directions, on the slope it stands
#   on. Adds the push (up to PUSH_LIMIT) and the boost along the board, stops
#   sinking, holds the speed to its limit, then takes the friction off, along
#   the board and across it. A board that slides tail first with a friction of
#   its own is held to half speed. Turns the speed back at the end. The height
#   comes back as the speed it had: the sum adds and takes off the same value.
# Entry: the rider, push, boost, friction across, friction going ahead, friction
#   going back. Exit: speed, speed_along and speed_across the same along and
#   across the board, rise_limit the ground's rise.
.section .text.RiderPushAndFriction, "ax", @progbits
.globl RiderPushAndFriction
RiderPushAndFriction:
    addiu $sp, $sp, -0xA8
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    sw $a1, 0xAC($sp)
    sw $a2, 0xB0($sp)
    sw $a3, 0xB4($sp)
    lh $a0, 0x2EC($a0)
    nop
    subu $a0, $zero, $a0
    sll $t6, $a0, 16
    jal Sine
     sra $a0, $t6, 16
    sw $v0, 0x44($sp)
    lh $a0, 0x2EC($s0)
    nop
    subu $a0, $zero, $a0
    sll $t8, $a0, 16
    jal Cosine
     sra $a0, $t8, 16
    sw $v0, 0x40($sp)
    lw $a1, 0x40($s0)
    move $a3, $v0
    sra $a2, $v0, 31
    jal __ll_mul
     sra $a0, $a1, 31
    sw $v0, 0x20($sp)
    sw $v1, 0x24($sp)
    lw $a1, 0x48($s0)
    lw $a3, 0x44($sp)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t5, 0x24($sp)
    lw $t4, 0x20($sp)
    addu $a1, $v1, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    lw $t7, 0x44($sp)
    sw $v1, 0x5C($sp)
    lw $a1, 0x40($s0)
    subu $a3, $zero, $t7
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    sw $v0, 0x20($sp)
    sw $v1, 0x24($sp)
    lw $a1, 0x48($s0)
    lw $a3, 0x40($sp)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t3, 0x24($sp)
    lw $t2, 0x20($sp)
    addu $a1, $v1, $t3
    sltu $at, $a1, $t3
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t2
    sw $v1, 0x64($sp)
    lw $t4, 0x44($s0)
    addiu $a0, $sp, 0x68
    sw $t4, 0x60($sp)
    lh $a2, 0x2F4($s0)
    lh $a1, 0x2F0($s0)
    subu $a2, $zero, $a2
    subu $a1, $zero, $a1
    sll $t5, $a1, 16
    sll $t7, $a2, 16
    sra $a2, $t7, 16
    jal TurnXZ
     sra $a1, $t5, 16
    addiu $a0, $sp, 0x68
    addiu $a1, $sp, 0x5C
    jal TurnPoint
     addiu $a2, $sp, 0x50
    lw $v1, 0xAC($sp)
    lw $t9, 0xB0($sp)
    blez $v1, 1f
     lw $v0, 0x58($sp)
    lw $v0, 0x58($sp)
    lui $at, 0x3                         # 0x00030000
    slt $at, $v0, $at
    beq $at, $zero, 3f
     lw $t0, 0x54($sp)
    b 2f
     addu $v0, $v0, $v1
    lw $v0, 0x58($sp)
1:
    lui $at, 0xFFFD                      # 0xFFFD0001
    ori $at, $at, 0x1
    slt $at, $v0, $at
    bne $at, $zero, 3f
     lw $t0, 0x54($sp)
    addu $v0, $v0, $v1
2:
    lw $t0, 0x54($sp)
3:
    addu $v0, $v0, $t9
    bgez $t0, 4f
     move $a0, $zero
    sw $zero, 0x54($sp)
4:
    bgez $v0, 5f
     sw $v0, 0x58($sp)
    lw $v1, 0xB8($sp)
    b 6f
     nop
5:
    lw $v1, 0xBC($sp)
    lw $t2, 0xB8($sp)
    nop
    beq $t2, $v1, 6f
     nop
    li $a0, 0x1
6:
    beq $a0, $zero, 7f
     addiu $a0, $sp, 0x50
    move $a1, $s0
    jal RiderLimitSpeedHalf
     sw $v1, 0x4C($sp)
    lw $v1, 0x4C($sp)
    b 8f
     lw $v0, 0x58($sp)
7:
    addiu $a0, $sp, 0x50
    move $a1, $s0
    jal RiderLimitSpeed
     sw $v1, 0x4C($sp)
    lw $v1, 0x4C($sp)
    nop
    lw $v0, 0x58($sp)
8:
    addiu $a0, $sp, 0x68
    bltz $v0, 10f
     slt $at, $v1, $v0
    beq $at, $zero, 9f
     subu $v0, $v0, $v1
    b 12f
     sw $v0, 0x58($sp)
9:
    b 12f
     sw $zero, 0x58($sp)
10:
    subu $t3, $zero, $v1
    slt $at, $v0, $t3
    beq $at, $zero, 11f
     addu $v0, $v0, $v1
    b 12f
     sw $v0, 0x58($sp)
11:
    sw $zero, 0x58($sp)
12:
    lw $v0, 0x50($sp)
    nop
    bltz $v0, 14f
     lw $v1, 0xB4($sp)
    lw $v1, 0xB4($sp)
    nop
    slt $at, $v1, $v0
    beq $at, $zero, 13f
     subu $v0, $v0, $v1
    b 16f
     sw $v0, 0x50($sp)
13:
    b 16f
     sw $zero, 0x50($sp)
    lw $v1, 0xB4($sp)
14:
    nop
    subu $t1, $zero, $v1
    slt $at, $v0, $t1
    beq $at, $zero, 15f
     addu $v0, $v0, $v1
    b 16f
     sw $v0, 0x50($sp)
15:
    sw $zero, 0x50($sp)
16:
    lw $t4, 0x50($sp)
    lh $a1, 0x2F0($s0)
    sw $t4, 0x258($s0)
    lw $t5, 0x58($sp)
    lh $a2, 0x2F4($s0)
    jal TurnZX
     sw $t5, 0x254($s0)
    addiu $a0, $sp, 0x68
    addiu $a1, $sp, 0x50
    jal TurnPoint
     addiu $a2, $sp, 0x5C
    lw $t6, 0x60($sp)
    lw $t9, 0x44($s0)
    addiu $t7, $t6, 0x1000
    sw $t7, 0x74($s0)
    lw $t8, 0x60($sp)
    nop
    addu $t0, $t8, $t9
    subu $t2, $t0, $t8
    sw $t2, 0x60($sp)
    lh $a0, 0x2EC($s0)
    jal Sine
     nop
    sw $v0, 0x44($sp)
    lh $a0, 0x2EC($s0)
    jal Cosine
     nop
    lw $a1, 0x5C($sp)
    sw $v0, 0x40($sp)
    move $a3, $v0
    sra $a2, $v0, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a1, 0x64($sp)
    lw $a3, 0x44($sp)
    sw $v0, 0x20($sp)
    sw $v1, 0x24($sp)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x24($sp)
    lw $t6, 0x20($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    sw $v1, 0x40($s0)
    lw $t0, 0x44($sp)
    lw $a1, 0x5C($sp)
    subu $a3, $zero, $t0
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a1, 0x64($sp)
    lw $a3, 0x40($sp)
    sw $v0, 0x20($sp)
    sw $v1, 0x24($sp)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t5, 0x24($sp)
    lw $t4, 0x20($sp)
    addu $a1, $v1, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    sw $v1, 0x48($s0)
    lw $t6, 0x60($sp)
    nop
    sw $t6, 0x44($s0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xA8

# @routine 8008BB20 RiderPushAndFrictionPlain
# WHAT IT DOES: One frame of push and friction without a boost.
# HOW: RiderPushAndFriction with a boost of 0.
# Entry: the rider, push, friction across, friction ahead, friction back.
# Exit: as RiderPushAndFriction.
.section .text.RiderPushAndFrictionPlain, "ax", @progbits
.globl RiderPushAndFrictionPlain
RiderPushAndFrictionPlain:
    addiu $sp, $sp, -0x20
    sw $a3, 0x2C($sp)
    lw $t6, 0x2C($sp)
    lw $t7, 0x30($sp)
    move $a3, $a2
    sw $ra, 0x1C($sp)
    sw $a2, 0x28($sp)
    move $a2, $zero
    sw $t6, 0x10($sp)
    jal RiderPushAndFriction
     sw $t7, 0x14($sp)
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop
