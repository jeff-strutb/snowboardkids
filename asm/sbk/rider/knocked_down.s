# A rider who was pushed or thrown down: the stagger, the fall, lying on the
# snow and getting up again.

.set noreorder
.set noat
.set nomacro

# @routine 80092E58 RiderStagger
# WHAT IT DOES: State 3 of a rider: he is shoved and staggers, then rides on.
# HOW: The push push_x, push_z becomes his speed and the animation shows the
#   side it came from. In the air 0x2000 of speed is lost each frame. On the
#   last stretch he is turned towards the course's aim by 0x96 a frame at most.
#   When the animation ends he goes to riding, or to the air if he is in it.
# Entry: the rider. Exit: nothing; state changes at the end.
.section .text.RiderStagger, "ax", @progbits
.globl RiderStagger
RiderStagger:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 3f
     addiu $t6, $v0, 0x1
    lw $t7, 0x2FC($a0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    lh $t1, 0x2DE($a0)
    lh $t2, 0x2EC($a0)
    ori $at, $at, 0x1FFB
    and $t8, $t7, $at
    subu $t3, $t1, $t2
    andi $t4, $t3, 0xFFF
    sw $t8, 0x2FC($a0)
    ori $t0, $t8, 0x2000
    slti $at, $t4, 0x800
    sh $t6, 0x302($a0)
    beq $at, $zero, 1f
     sw $t0, 0x2FC($a0)
    jal RiderMotionStart
     li $a1, 0x7
    b 2f
     lw $t5, 0x2E0($s0)
1:
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x6
    lw $t5, 0x2E0($s0)
2:
    lw $t6, 0x2E4($s0)
    li $t7, 0x3
    sh $t7, 0x604($s0)
    sb $zero, 0x608($s0)
    sw $t5, 0x40($s0)
    sw $t6, 0x48($s0)
3:
    move $a0, $s0
    lui $a1, 0x1                         # 0x00010000
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $v1, 0x2FC($s0)
    lui $t8, 0x6                         # 0x00060000
    andi $t9, $v1, 0x1
    bne $t9, $zero, 4f
     sw $t8, 0x314($s0)
    li $at, -0x201
    and $t0, $v1, $at
    lw $t1, 0x44($s0)
    lui $at, 0xFFFF                      # 0xFFFF6000
    ori $at, $at, 0x6000
    addu $t2, $t1, $at
    sw $t0, 0x2FC($s0)
    sw $t2, 0x44($s0)
    li $t3, 0x2000
    sw $t3, 0x10($sp)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x2000
    jal RiderPushAndFrictionPlain
     li $a3, 0x2000
    b 9f
     lw $t9, 0x1C($s0)
4:
    lw $t5, 0x44($s0)
    ori $t4, $v1, 0x200
    addiu $t6, $t5, -0x7000
    sw $t4, 0x2FC($s0)
    sw $t6, 0x44($s0)
    addiu $a0, $s0, 0x40
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v1, 0x40($s0)
    nop
    slti $at, $v1, 0x2001
    bne $at, $zero, 5f
     move $v0, $v1
    li $v0, 0x2000
5:
    slti $at, $v0, -0x2000
    beq $at, $zero, 6f
     nop
    li $v0, -0x2000
6:
    lw $a0, 0x48($s0)
    subu $t7, $v1, $v0
    slti $at, $a0, 0x2001
    sw $t7, 0x40($s0)
    bne $at, $zero, 7f
     move $v0, $a0
    li $v0, 0x2000
7:
    slti $at, $v0, -0x2000
    beq $at, $zero, 8f
     subu $t8, $a0, $v0
    li $v0, -0x2000
    subu $t8, $a0, $v0
8:
    sw $t8, 0x48($s0)
    lw $t9, 0x1C($s0)
9:
    lw $t0, 0x40($s0)
    lw $t2, 0x20($s0)
    lw $t3, 0x44($s0)
    lw $t5, 0x24($s0)
    lw $t6, 0x48($s0)
    addu $t1, $t9, $t0
    addu $t4, $t2, $t3
    addu $t7, $t5, $t6
    sw $t1, 0x1C($s0)
    sw $t4, 0x20($s0)
    sw $t7, 0x24($s0)
    lui $t8, %hi(course)
    lh $t8, %lo(course)($t8)
    lui $t0, %hi(course_info)
    sll $t9, $t8, 3
    addu $t9, $t9, $t8
    sll $t9, $t9, 3
    addiu $t0, $t0, %lo(course_info)
    addu $v0, $t9, $t0
    lh $t2, 0x0($v0)
    lh $t1, 0x502($s0)
    nop
    bne $t1, $t2, 14f
     nop
    lw $t3, 0x2FC($s0)
    nop
    andi $t4, $t3, 0x40
    bne $t4, $zero, 14f
     nop
    lw $a0, 0x1C($s0)
    lw $a2, 0x40($v0)
    lw $a3, 0x44($v0)
    jal DirectionBetween
     move $a1, $t7
    lw $t6, 0x2FC($s0)
    sll $v1, $v0, 16
    sra $t5, $v1, 16
    andi $t7, $t6, 0x400
    beq $t7, $zero, 10f
     move $v1, $t5
    addiu $v1, $v0, 0x800
    sll $t8, $v1, 16
    sra $v1, $t8, 16
10:
    lh $v0, 0x2EC($s0)
    nop
    subu $v1, $v1, $v0
    andi $t0, $v1, 0xFFF
    sll $t1, $t0, 16
    sra $t2, $t1, 16
    slti $at, $t2, 0x801
    bne $at, $zero, 11f
     move $v1, $t2
    addiu $v1, $t2, -0x1000
    sll $t3, $v1, 16
    sra $v1, $t3, 16
11:
    slti $at, $v1, 0x97
    bne $at, $zero, 12f
     slti $at, $v1, -0x96
    li $v1, 0x96
    slti $at, $v1, -0x96
12:
    beq $at, $zero, 13f
     addu $t5, $v0, $v1
    li $v1, -0x96
    addu $t5, $v0, $v1
13:
    sh $t5, 0x2EC($s0)
14:
    lw $t6, 0x2FC($s0)
    nop
    andi $t7, $t6, 0x1
    bne $t7, $zero, 15f
     nop
    jal RiderBoardSound
     move $a0, $s0
15:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 17f
     lui $at, 0xFE0C                      # 0xFE0C1FFB
    lw $t8, 0x2FC($s0)
    ori $at, $at, 0x1FFB
    and $t9, $t8, $at
    andi $t1, $t9, 0x200
    beq $t1, $zero, 16f
     sw $t9, 0x2FC($s0)
    li $t2, 0x1
    sh $t2, 0x300($s0)
    sh $zero, 0x302($s0)
    b 17f
     sh $zero, 0x304($s0)
16:
    sh $zero, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
17:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80093144 RiderKnockedOff
# WHAT IT DOES: State 4 of a rider: he is knocked off his feet and flies in
#   the direction of the push.
# HOW: Starts with the push and an upward speed of 0x20000; in the air a
#   fifteenth of the level speed goes each frame. Once the animation is over
#   and he is on the ground he lies down (state 5).
# Entry: the rider. Exit: nothing; state changes at the end.
.section .text.RiderKnockedOff, "ax", @progbits
.globl RiderKnockedOff
RiderKnockedOff:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x302($a0)
    jal RiderMotionStart
     li $a1, 0xE
    lw $t7, 0x2FC($s0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t8, $t7, $at
    lui $at, 0x1                         # 0x00012204
    ori $at, $at, 0x2204
    sw $t8, 0x2FC($s0)
    or $t0, $t8, $at
    sw $t0, 0x2FC($s0)
    sh $zero, 0x2EA($s0)
    move $a0, $s0
    move $a1, $zero
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t1, 0x2E0($s0)
    lw $t2, 0x2E4($s0)
    lui $t3, 0x2                         # 0x00020000
    li $t4, 0x3
    sw $t3, 0x44($s0)
    sw $zero, 0x60($s0)
    sh $t4, 0x604($s0)
    sb $zero, 0x608($s0)
    sw $t1, 0x40($s0)
    sw $t2, 0x48($s0)
1:
    lw $t6, 0x2FC($s0)
    lui $t5, 0x6                         # 0x00060000
    andi $t7, $t6, 0x1
    beq $t7, $zero, 6f
     sw $t5, 0x314($s0)
    addiu $a0, $s0, 0x40
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x40($s0)
    li $a0, 0xF
    div $zero, $v0, $a0
    lw $v1, 0x48($s0)
    lw $t8, 0x44($s0)
    lui $at, 0xFFFF                      # 0xFFFF6000
    ori $at, $at, 0x6000
    addu $t9, $t8, $at
    sw $t9, 0x44($s0)
    bne $a0, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $a0, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 3f
     nop
    break 6
3:
    mflo $t0
    subu $t1, $v0, $t0
    sw $t1, 0x40($s0)
    div $zero, $v1, $a0
    bne $a0, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $a0, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 5f
     nop
    break 6
5:
    mflo $t2
    subu $t3, $v1, $t2
    b 7f
     sw $t3, 0x48($s0)
6:
    li $t4, 0x3000
    sw $t4, 0x10($sp)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x3000
    jal RiderPushAndFrictionPlain
     li $a3, 0x3000
7:
    lw $t5, 0x1C($s0)
    lw $t6, 0x40($s0)
    lw $t8, 0x20($s0)
    lw $t9, 0x44($s0)
    lw $t1, 0x24($s0)
    lw $t2, 0x48($s0)
    addu $t7, $t5, $t6
    addu $t0, $t8, $t9
    addu $t3, $t1, $t2
    sw $t7, 0x1C($s0)
    sw $t0, 0x20($s0)
    sw $t3, 0x24($s0)
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 8f
     lw $ra, 0x24($sp)
    lw $t4, 0x2FC($s0)
    li $t6, 0x5
    andi $t5, $t4, 0x1
    bne $t5, $zero, 8f
     lw $ra, 0x24($sp)
    sh $t6, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    lw $ra, 0x24($sp)
8:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80093304 RiderLieDown
# WHAT IT DOES: State 5 of a rider: he lies on the snow until his time is up.
# HOW: The time is 30 frames, or 90 with stars round his head, less an eighth for
#   each rider ahead of him, and each button pressed takes a frame off it. Should the
#   ground drop away it starts again at 30 or more. Then he gets up (state 8).
# Entry: the rider. Exit: nothing; state changes at the end.
.section .text.RiderLieDown, "ax", @progbits
.globl RiderLieDown
RiderLieDown:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 3f
     addiu $t6, $v0, 0x1
    lw $t8, 0x2FC($a0)
    li $t7, 0x1E
    sll $t9, $t8, 8
    sh $t6, 0x302($a0)
    bgez $t9, 1f
     sw $t7, 0x7C($a0)
    li $t0, 0x5A
    sw $t0, 0x7C($a0)
    lh $a0, 0x0($a0)
    jal DizzyStarsMake
     nop
1:
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0xF
    lw $v0, 0x7C($s0)
    lb $t7, 0x509($s0)
    lw $t1, 0x2FC($s0)
    multu $v0, $t7
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t2, $t1, $at
    li $at, -0x201
    and $t4, $t2, $at
    lui $at, 0x101                       # 0x01012000
    ori $at, $at, 0x2000
    or $t6, $t4, $at
    sw $t2, 0x2FC($s0)
    sw $t4, 0x2FC($s0)
    li $t1, 0x1
    mflo $t8
    move $t3, $t2
    sw $t6, 0x2FC($s0)
    move $t5, $t4
    sw $zero, 0x60($s0)
    bgez $t8, 2f
     sra $t9, $t8, 3
    addiu $at, $t8, 0x7
    sra $t9, $at, 3
2:
    subu $t0, $v0, $t9
    sw $t0, 0x7C($s0)
    sh $t1, 0x604($s0)
    sb $zero, 0x608($s0)
3:
    move $a0, $s0
    move $a1, $zero
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $v1, 0x2FC($s0)
    move $a1, $zero
    andi $a0, $v1, 0x1
    bne $a0, $zero, 4f
     li $a2, 0x4000
    li $t2, 0x4000
    sw $t2, 0x10($sp)
    move $a0, $s0
    jal RiderPushAndFrictionPlain
     li $a3, 0x4000
    lw $v1, 0x2FC($s0)
    nop
    andi $a0, $v1, 0x1
4:
    lw $t3, 0x44($s0)
    lui $at, 0xFFFF                      # 0xFFFF6000
    lw $t5, 0x20($s0)
    ori $at, $at, 0x6000
    addu $t4, $t3, $at
    addu $t7, $t5, $t4
    sw $t4, 0x44($s0)
    bne $a0, $zero, 6f
     sw $t7, 0x20($s0)
    jal RiderStruggleCount
     move $a0, $s0
    lw $t8, 0x7C($s0)
    nop
    subu $t9, $t8, $v0
    addiu $t0, $t9, -0x1
    bgez $t0, 5f
     sw $t0, 0x7C($s0)
    sw $zero, 0x7C($s0)
5:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 8f
     li $at, -0x201
    lw $t2, 0x2FC($s0)
    lw $t4, 0x7C($s0)
    and $t3, $t2, $at
    bne $t4, $zero, 8f
     sw $t3, 0x2FC($s0)
    li $t5, 0x8
    sh $t5, 0x300($s0)
    sh $zero, 0x302($s0)
    b 8f
     sh $zero, 0x304($s0)
6:
    ori $t6, $v1, 0x200
    sw $t6, 0x2FC($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0xF
    jal RiderMotionOnce
     move $a0, $s0
    lw $t7, 0x7C($s0)
    li $t8, 0x1E
    slti $at, $t7, 0x1E
    beq $at, $zero, 7f
     li $t1, 0x1
    sw $t8, 0x7C($s0)
7:
    lw $t9, 0x2FC($s0)
    nop
    andi $t0, $t9, 0x1
    bne $t0, $zero, 9f
     lw $ra, 0x24($sp)
    sh $t1, 0x604($s0)
    sb $zero, 0x608($s0)
8:
    lw $ra, 0x24($sp)
9:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800934EC RiderGetUp
# WHAT IT DOES: State 8 of a rider: he gets up and rides on.
# HOW: One of two animations, by which way he fell. On the last stretch he is
#   turned towards the course's aim meanwhile, 0x66 a frame at most. The end of the
#   animation is the end of the state.
# Entry: the rider. Exit: nothing; state changes at the end.
.section .text.RiderGetUp, "ax", @progbits
.globl RiderGetUp
RiderGetUp:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 3f
     nop
    lw $t7, 0x2FC($a0)
    addiu $t6, $v0, 0x1
    sll $t8, $t7, 15
    bgez $t8, 1f
     sh $t6, 0x302($a0)
    jal RiderMotionStart
     li $a1, 0x11
    b 2f
     lw $t9, 0x2FC($s0)
1:
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x10
    lw $t9, 0x2FC($s0)
2:
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t0, $t9, $at
    li $at, -0x201
    and $t2, $t0, $at
    sw $t0, 0x2FC($s0)
    sw $t2, 0x2FC($s0)
    ori $t4, $t2, 0xA000
    lui $t5, 0x4                         # 0x00040000
    sw $t4, 0x2FC($s0)
    sw $t5, 0x60($s0)
3:
    lw $v0, 0x2FC($s0)
    lui $t9, %hi(course)
    andi $t6, $v0, 0x1
    beq $t6, $zero, 4f
     lui $t1, %hi(course_info)
    ori $t7, $v0, 0x200
    b 5f
     sw $t7, 0x2FC($s0)
4:
    li $at, -0x201
    and $t8, $v0, $at
    sw $t8, 0x2FC($s0)
5:
    lh $t9, %lo(course)($t9)
    addiu $t1, $t1, %lo(course_info)
    sll $t0, $t9, 3
    addu $t0, $t0, $t9
    sll $t0, $t0, 3
    addu $v0, $t0, $t1
    lh $t3, 0x0($v0)
    lh $t2, 0x502($s0)
    nop
    bne $t2, $t3, 10f
     move $a0, $s0
    lw $t4, 0x2FC($s0)
    nop
    andi $t5, $t4, 0x40
    bne $t5, $zero, 10f
     move $a0, $s0
    lw $a0, 0x1C($s0)
    lw $a1, 0x24($s0)
    lw $a2, 0x40($v0)
    lw $a3, 0x44($v0)
    jal DirectionBetween
     nop
    lw $t7, 0x2FC($s0)
    sll $v1, $v0, 16
    sra $t6, $v1, 16
    andi $t8, $t7, 0x400
    beq $t8, $zero, 6f
     move $v1, $t6
    addiu $v1, $v0, 0x800
    sll $t9, $v1, 16
    sra $v1, $t9, 16
6:
    lh $v0, 0x2EC($s0)
    nop
    subu $v1, $v1, $v0
    andi $t1, $v1, 0xFFF
    sll $t2, $t1, 16
    sra $t3, $t2, 16
    slti $at, $t3, 0x801
    bne $at, $zero, 7f
     move $v1, $t3
    addiu $v1, $t3, -0x1000
    sll $t4, $v1, 16
    sra $v1, $t4, 16
7:
    slti $at, $v1, 0x67
    bne $at, $zero, 8f
     slti $at, $v1, -0x66
    li $v1, 0x66
    slti $at, $v1, -0x66
8:
    beq $at, $zero, 9f
     addu $t6, $v0, $v1
    li $v1, -0x66
    addu $t6, $v0, $v1
9:
    sh $t6, 0x2EC($s0)
    move $a0, $s0
10:
    move $a1, $zero
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t7, 0x44($s0)
    lui $at, 0xFFFF                      # 0xFFFF6000
    lw $t9, 0x20($s0)
    ori $at, $at, 0x6000
    addu $t8, $t7, $at
    addu $t1, $t9, $t8
    sw $t8, 0x44($s0)
    sw $t1, 0x20($s0)
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 11f
     lui $at, 0xFE0C                      # 0xFE0C1FFB
    lw $t2, 0x2FC($s0)
    ori $at, $at, 0x1FFB
    and $t3, $t2, $at
    sw $t3, 0x2FC($s0)
    sh $zero, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
11:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
