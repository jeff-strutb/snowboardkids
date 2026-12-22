# What a rider does on the ground: riding, and being carried down a slide.

.set noreorder
.set noat
.set nomacro

# @routine 8008D09C RiderRide
# WHAT IT DOES: Riding down the course, the state a rider is in most of the time.
# HOW: A person steers with the stick; a computer rider steers for the point
#   SegmentAimFind gives. Going backwards long enough, or heading away from
#   the goal at the end, turns the board round in six steps. The turn is worked
#   out as a circle: its size from the speed and the stick, stretched by 0xC0000
#   and held to 0x10000000, and the angle one frame's way makes on it, at
#   most 0x80. Then the push and friction, and what ends the state: a jump, a
#   slide or the goal. The speed used is never under 0x4000, so a rider that
#   stands still can turn.
# Entry: the rider. Exit: nothing.
.section .text.RiderRide, "ax", @progbits
.globl RiderRide
RiderRide:
    addiu $sp, $sp, -0x108
    sw $ra, 0x2C($sp)
    sw $s0, 0x28($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    lw $t7, 0x2FC($a0)
    lb $t9, 0x57B($a0)
    li $at, -0x201
    and $t8, $t7, $at
    sh $t6, 0x302($a0)
    sw $t8, 0x2FC($a0)
    sb $zero, 0x92($a0)
    sb $zero, 0x93($a0)
    sh $zero, 0x308($a0)
    sh $zero, 0x30A($a0)
    sh $zero, 0x2FA($a0)
    sb $zero, 0x528($a0)
    beq $t9, $zero, 1f
     sw $zero, 0x258($a0)
    jal RiderShout
     li $a1, 0x7
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x22
1:
    lb $t2, 0x57A($s0)
    li $t3, 0x6
    beq $t2, $zero, 2f
     lui $t5, 0x4                         # 0x00040000
    sb $t3, 0x92($s0)
2:
    lw $t4, 0x60($s0)
    nop
    bne $t4, $zero, 3f
     nop
    sw $t5, 0x60($s0)
3:
    lw $t6, 0x44($s0)
    lw $t7, 0x260($s0)
    lw $t9, 0x254($s0)
    subu $t8, $t6, $t7
    sw $t8, 0x44($s0)
    blez $t9, 4f
     sw $t9, 0x78($sp)
    slti $at, $t9, 0x4000
    beq $at, $zero, 5f
     li $t3, 0x4000
    b 5f
     sw $t3, 0x78($sp)
4:
    lw $t4, 0x78($sp)
    li $t5, -0x4000
    slti $at, $t4, -0x3FFF
    bne $at, $zero, 5f
     nop
    sw $t5, 0x78($sp)
5:
    lbu $t6, 0x4($s0)
    addiu $t7, $sp, 0x88
    beq $t6, $zero, 16f
     nop
    lh $a0, 0x502($s0)
    lw $a1, 0x1C($s0)
    lw $a2, 0x24($s0)
    sw $t7, 0x10($sp)
    lb $t8, 0x17($s0)
    addiu $a3, $sp, 0x90
    sw $t8, 0x14($sp)
    lhu $t9, 0x0($s0)
    jal SegmentAimFind
     sw $t9, 0x18($sp)
    lw $a0, 0x1C($s0)
    lw $a1, 0x24($s0)
    lw $a2, 0x90($sp)
    lw $a3, 0x88($sp)
    jal DirectionBetween
     nop
    lh $t2, 0x2EC($s0)
    nop
    subu $t3, $v0, $t2
    andi $t4, $t3, 0xFFF
    sll $t5, $t4, 16
    sra $t6, $t5, 16
    slti $at, $t6, 0x801
    bne $at, $zero, 6f
     sh $t4, 0x74($sp)
    addiu $t9, $t4, -0x1000
    sh $t9, 0x74($sp)
6:
    lh $t2, 0x74($sp)
    li $t3, 0x100
    slti $at, $t2, 0x101
    bne $at, $zero, 7f
     li $t6, -0x100
    sh $t3, 0x74($sp)
7:
    lh $t5, 0x74($sp)
    nop
    slti $at, $t5, -0x100
    beq $at, $zero, 8f
     li $t5, 0x1F
    sh $t6, 0x74($sp)
8:
    lh $t4, 0x74($sp)
    nop
    addiu $t8, $t4, 0x1
    sra $t9, $t8, 1
    sll $t2, $t9, 16
    sra $t3, $t2, 16
    slti $at, $t3, 0x20
    sra $t7, $t4, 2
    sh $t7, 0x72($sp)
    bne $at, $zero, 9f
     sh $t9, 0x74($sp)
    sh $t5, 0x74($sp)
9:
    lh $t6, 0x74($sp)
    li $t7, -0x1F
    slti $at, $t6, -0x1F
    beq $at, $zero, 10f
     nop
    sh $t7, 0x74($sp)
10:
    lb $v0, 0x528($s0)
    lh $t4, 0x74($sp)
    nop
    subu $t8, $t4, $v0
    andi $t9, $t8, 0xFFF
    sll $t2, $t9, 16
    sra $t3, $t2, 16
    slti $at, $t3, 0x801
    bne $at, $zero, 11f
     sh $t9, 0x74($sp)
    addiu $t7, $t9, -0x1000
    sh $t7, 0x74($sp)
11:
    lh $t4, 0x74($sp)
    li $t8, 0x2
    slti $at, $t4, 0x3
    bne $at, $zero, 12f
     li $t3, -0x2
    sh $t8, 0x74($sp)
12:
    lh $t2, 0x74($sp)
    li $t8, 0x3F
    slti $at, $t2, -0x2
    beq $at, $zero, 13f
     lh $t9, 0x74($sp)
    sh $t3, 0x74($sp)
    lh $t9, 0x74($sp)
13:
    li $at, 0x1
    addu $t5, $v0, $t9
    sb $t5, 0x528($s0)
    lb $t6, 0x528($s0)
    nop
    sh $t6, 0x74($sp)
    lh $t7, 0x74($sp)
    nop
    bne $t7, $at, 14f
     lh $t4, 0x74($sp)
    sh $zero, 0x74($sp)
    lh $t4, 0x74($sp)
14:
    li $at, -0x1
    bne $t4, $at, 15f
     nop
    sh $zero, 0x74($sp)
15:
    b 17f
     sh $t8, 0x2F8($s0)
16:
    lb $t2, 0x90($s0)
    li $t5, 0x20
    subu $t3, $zero, $t2
    sh $t3, 0x74($sp)
    lb $t9, 0x91($s0)
    li $t4, 0x1F
    subu $t6, $t5, $t9
    sh $t6, 0x2F8($s0)
    lh $t7, 0x2F8($s0)
    nop
    slti $at, $t7, 0x1F
    beq $at, $zero, 18f
     lw $t8, 0x78($sp)
    sh $t4, 0x2F8($s0)
17:
    lw $t8, 0x78($sp)
18:
    lui $t6, %hi(course)
    sw $t8, 0x7C($sp)
    lw $a0, 0x254($s0)
    lui $t4, %hi(course_info)
    blez $a0, 19f
     subu $t2, $zero, $t8
    lh $t3, 0x74($sp)
    sw $t2, 0x7C($sp)
    subu $t5, $zero, $t3
    sh $t5, 0x74($sp)
19:
    lbu $t9, 0x4($s0)
    addiu $t4, $t4, %lo(course_info)
    bne $t9, $zero, 26f
     nop
    lh $t6, %lo(course)($t6)
    lh $t8, 0x502($s0)
    sll $t7, $t6, 3
    addu $t7, $t7, $t6
    sll $t7, $t7, 3
    addu $v0, $t7, $t4
    lh $t2, 0x0($v0)
    slti $at, $a0, -0x8000
    bne $t8, $t2, 21f
     nop
    lw $t3, 0x2FC($s0)
    nop
    andi $t5, $t3, 0x40
    bne $t5, $zero, 21f
     nop
    lw $a0, 0x1C($s0)
    lw $a1, 0x24($s0)
    lw $a2, 0x40($v0)
    lw $a3, 0x44($v0)
    jal DirectionBetween
     nop
    lh $t9, 0x2EC($s0)
    nop
    subu $a0, $v0, $t9
    addiu $a0, $a0, 0x400
    andi $t6, $a0, 0xFFF
    sll $t7, $t6, 16
    sra $t4, $t7, 16
    slti $at, $t4, 0x800
    beq $at, $zero, 20f
     nop
    lw $v0, 0x2FC($s0)
    li $at, -0x401
    andi $t8, $v0, 0x400
    beq $t8, $zero, 26f
     and $t2, $v0, $at
    lb $t3, 0x93($s0)
    li $t5, 0x6
    subu $t9, $t5, $t3
    sb $zero, 0x92($s0)
    sw $t2, 0x2FC($s0)
    b 26f
     sb $t9, 0x93($s0)
20:
    lw $v0, 0x2FC($s0)
    li $t8, 0x6
    andi $t6, $v0, 0x400
    bne $t6, $zero, 26f
     ori $t7, $v0, 0x400
    lb $t4, 0x93($s0)
    sb $zero, 0x92($s0)
    subu $t2, $t8, $t4
    sw $t7, 0x2FC($s0)
    b 26f
     sb $t2, 0x93($s0)
21:
    beq $at, $zero, 24f
     ori $at, $zero, 0x8001
    lw $v0, 0x2FC($s0)
    nop
    andi $t5, $v0, 0x400
    beq $t5, $zero, 24f
     ori $at, $zero, 0x8001
    lb $v1, 0x92($s0)
    li $t6, 0x6
    slti $at, $v1, 0x6
    bne $at, $zero, 22f
     addiu $t8, $v1, 0x1
    lb $t9, 0x93($s0)
    li $at, -0x401
    and $t3, $v0, $at
    lw $a0, 0x254($s0)
    subu $t7, $t6, $t9
    sb $zero, 0x92($s0)
    sw $t3, 0x2FC($s0)
    b 23f
     sb $t7, 0x93($s0)
22:
    lw $a0, 0x254($s0)
    sb $t8, 0x92($s0)
23:
    ori $at, $zero, 0x8001
24:
    slt $at, $a0, $at
    bne $at, $zero, 26f
     nop
    lw $v0, 0x2FC($s0)
    nop
    andi $t4, $v0, 0x400
    bne $t4, $zero, 26f
     nop
    lb $v1, 0x92($s0)
    ori $t2, $v0, 0x400
    slti $at, $v1, 0x6
    bne $at, $zero, 25f
     addiu $t9, $v1, 0x1
    lb $t5, 0x93($s0)
    li $t3, 0x6
    subu $t6, $t3, $t5
    sb $zero, 0x92($s0)
    sw $t2, 0x2FC($s0)
    b 26f
     sb $t6, 0x93($s0)
25:
    sb $t9, 0x92($s0)
26:
    lui $t7, %hi(scene_signal)
    lw $t7, %lo(scene_signal)($t7)
    lw $a1, 0x7C($sp)
    andi $t8, $t7, 0x1
    bne $t8, $zero, 71f
     nop
    lh $a2, 0x74($sp)
    jal RiderLeanIntoTurn
     move $a0, $s0
    lb $a0, 0x93($s0)
    nop
    bne $a0, $zero, 33f
     nop
    lh $a2, 0x2FA($s0)
    nop
    subu $t0, $v0, $a2
    sll $t2, $t0, 16
    sra $t0, $t2, 16
    slti $at, $t0, 0x31
    bne $at, $zero, 27f
     slti $at, $t0, -0x30
    li $t0, 0x30
    slti $at, $t0, -0x30
27:
    beq $at, $zero, 28f
     addu $t5, $a2, $t0
    li $t0, -0x30
    addu $t5, $a2, $t0
28:
    sh $t5, 0x2FA($s0)
    lh $a2, 0x2FA($s0)
    nop
    bne $a2, $zero, 31f
     nop
    lh $v0, 0x452($s0)
    li $at, 0x22
    bne $v0, $at, 29f
     li $at, 0x1
    jal RiderMotionUpperOnce
     move $a0, $s0
    beq $v0, $zero, 36f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1
    b 37f
     lbu $t4, 0x4($s0)
    li $at, 0x1
29:
    beq $v0, $at, 30f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1
30:
    jal RiderMotionUpperLoop
     move $a0, $s0
    b 37f
     lbu $t4, 0x4($s0)
31:
    bltz $a2, 32f
     move $a0, $s0
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x3
    lh $a2, 0x2FA($s0)
    move $a0, $s0
    li $a1, 0x3
    jal RiderMotionUpperBlend
     li $a3, 0x118
    b 37f
     lbu $t4, 0x4($s0)
32:
    jal RiderMotionStart
     li $a1, 0x2
    lh $a2, 0x2FA($s0)
    move $a0, $s0
    li $a1, 0x2
    li $a3, 0x118
    jal RiderMotionUpperBlend
     subu $a2, $zero, $a2
    b 37f
     lbu $t4, 0x4($s0)
33:
    lh $a2, 0x2FA($s0)
    addiu $t6, $a0, -0x1
    subu $t0, $zero, $a2
    sll $t9, $t0, 16
    sra $t0, $t9, 16
    slti $at, $t0, 0x31
    bne $at, $zero, 34f
     sb $t6, 0x93($s0)
    li $t0, 0x30
34:
    slti $at, $t0, -0x30
    beq $at, $zero, 35f
     move $a0, $s0
    li $t0, -0x30
35:
    lb $a1, 0x93($s0)
    addu $t8, $a2, $t0
    sh $t8, 0x2FA($s0)
    jal RiderMotionStart
     addiu $a1, $a1, 0x8
    jal RiderMotionUpperOnce
     move $a0, $s0
36:
    lbu $t4, 0x4($s0)
37:
    lh $t3, 0x72($sp)
    bne $t4, $zero, 60f
     nop
    lh $t2, 0x74($sp)
    lw $t6, 0x268($s0)
    subu $t3, $zero, $t2
    sll $t5, $t3, 4
    multu $t5, $t6
    lw $v0, 0x26C($s0)
    lw $t7, 0x270($s0)
    lh $t4, 0x2F8($s0)
    li $t2, 0x3F
    subu $t8, $t7, $v0
    subu $t3, $t2, $t4
    move $t0, $zero
    mflo $t1
    bgez $t1, 38f
     sra $t9, $t1, 8
    addiu $at, $t1, 0xFF
    sra $t9, $at, 8
38:
    multu $t8, $t3
    move $t1, $t9
    lw $t9, 0x7C($sp)
    nop
    addiu $t7, $t9, -0xFF
    mflo $t5
    bgez $t5, 39f
     sra $t6, $t5, 5
    addiu $at, $t5, 0x1F
    sra $t6, $at, 5
39:
    beq $t1, $zero, 56f
     addu $v1, $t6, $v0
    bgez $t7, 40f
     sra $t2, $t7, 8
    addiu $at, $t7, 0xFF
    sra $t2, $at, 8
40:
    sra $a2, $t2, 31
    sw $t2, 0x7C($sp)
    sw $a2, 0x30($sp)
    sw $t2, 0x34($sp)
    move $a3, $t2
    move $a1, $v1
    sra $a0, $v1, 31
    sh $t0, 0x76($sp)
    jal __ll_mul
     sw $t1, 0x84($sp)
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    move $a0, $v0
    jal __ll_mul
     move $a1, $v1
    lw $a3, 0x84($sp)
    move $a0, $v0
    move $a1, $v1
    jal __ll_div
     sra $a2, $a3, 31
    lh $t0, 0x76($sp)
    sw $v0, 0x98($sp)
    bne $v0, $zero, 41f
     sw $v1, 0x9C($sp)
    beq $v1, $zero, 55f
     andi $t6, $t0, 0xFFF
41:
    bltz $v0, 43f
     move $a1, $zero
    bgtz $v0, 42f
     lui $at, 0xC                         # 0x000C0000
    beq $v1, $zero, 43f
42:
     addu $t9, $v1, $at
    sltu $at, $t9, $at
    addu $t8, $v0, $at
    addiu $t8, $t8, 0x0
    sw $t8, 0x98($sp)
    sw $t9, 0x9C($sp)
43:
    lw $t6, 0x98($sp)
    lw $t7, 0x9C($sp)
    bgtz $t6, 45f
     lw $t4, 0x98($sp)
    bltz $t6, 44f
     lui $at, 0xFFF4                      # 0xFFF40000
    b 45f
     lw $t4, 0x98($sp)
44:
    addu $t3, $t7, $at
    sltu $at, $t3, $at
    addu $t2, $t6, $at
    addiu $t2, $t2, -0x1
    sw $t2, 0x98($sp)
    sw $t3, 0x9C($sp)
    lw $t4, 0x98($sp)
45:
    lw $t5, 0x9C($sp)
    bltz $t4, 48f
     lw $t6, 0x98($sp)
    bgtz $t4, 46f
     lui $at, 0x1000                      # 0x10000001
    ori $at, $at, 0x1
    sltu $at, $t5, $at
    bne $at, $zero, 47f
46:
     li $t8, 0x0
    lui $t9, 0x1000                      # 0x10000000
    sw $t9, 0x9C($sp)
    sw $t8, 0x98($sp)
47:
    lw $t6, 0x98($sp)
48:
    lw $t7, 0x9C($sp)
    bgez $t6, 50f
     slti $at, $t6, -0x1
    bne $at, $zero, 49f
     li $t2, -0x1
    lui $at, 0xF000                      # 0xF0000000
    sltu $at, $t7, $at
    beq $at, $zero, 50f
49:
     lui $t3, 0xF000                      # 0xF0000000
    sw $t3, 0x9C($sp)
    sw $t2, 0x98($sp)
50:
    lw $a0, 0x9C($sp)
    lw $a3, 0x78($sp)
    jal DirectionBetween
     move $a2, $zero
    lw $t6, 0x98($sp)
    sll $t0, $v0, 16
    sra $t8, $t0, 16
    lw $t7, 0x9C($sp)
    bltz $t6, 52f
     move $t0, $t8
    bgtz $t6, 51f
     nop
    beq $t7, $zero, 53f
     lw $t4, 0x98($sp)
51:
    addiu $t0, $v0, -0x400
    sll $t9, $t0, 16
    sra $t0, $t9, 16
52:
    lw $t4, 0x98($sp)
53:
    nop
    bgtz $t4, 55f
     andi $t6, $t0, 0xFFF
    bltz $t4, 54f
     nop
    b 55f
     andi $t6, $t0, 0xFFF
54:
    addiu $t0, $t0, -0xC00
    sll $t3, $t0, 16
    sra $t0, $t3, 16
    andi $t6, $t0, 0xFFF
55:
    sll $t7, $t6, 16
    sra $t0, $t7, 16
56:
    slti $at, $t0, 0x801
    beq $at, $zero, 57f
     slti $at, $t0, 0x81
    bne $at, $zero, 58f
     slti $at, $t0, 0x801
    li $t0, 0x80
57:
    slti $at, $t0, 0x801
58:
    bne $at, $zero, 59f
     slti $at, $t0, 0xF80
    beq $at, $zero, 59f
     nop
    li $t0, 0xF80
59:
    lh $t2, 0x2EC($s0)
    nop
    addu $t4, $t2, $t0
    b 61f
     sh $t4, 0x2EC($s0)
60:
    lh $t5, 0x2EC($s0)
    nop
    addu $t8, $t5, $t3
    sh $t8, 0x2EC($s0)
61:
    lh $t6, 0x2DA($s0)
    move $a2, $zero
    beq $t6, $zero, 62f
     lui $t9, %hi(lesson_shown)
    lbu $t7, 0x2DC($s0)
    li $a2, -0x8000
    beq $t7, $zero, 62f
     nop
    ori $a2, $zero, 0x8000
62:
    lbu $t9, %lo(lesson_shown)($t9)
    move $a0, $s0
    beq $t9, $zero, 63f
     move $a1, $zero
    lbu $t2, 0x519($s0)
    li $at, 0x6
    bne $t2, $at, 63f
     nop
    lui $a2, 0xFFFA                      # 0xFFFA0000
63:
    lw $t4, 0x278($s0)
    lw $a3, 0x274($s0)
    sw $t4, 0x10($sp)
    lw $t5, 0x27C($s0)
    jal RiderPushAndFriction
     sw $t5, 0x14($sp)
    lb $v0, 0x57A($s0)
    li $t7, 0x6
    bne $v0, $zero, 68f
     addiu $t6, $v0, -0x1
    lbu $t3, 0x4($s0)
    nop
    bne $t3, $zero, 64f
     nop
    lw $t8, 0x84($s0)
    li $t7, 0x2
    andi $t6, $t8, 0x8000
    beq $t6, $zero, 67f
     nop
    sh $t7, 0x300($s0)
    sh $zero, 0x302($s0)
    b 67f
     sh $zero, 0x304($s0)
64:
    lb $t9, 0x524($s0)
    li $t2, 0x2
    beq $t9, $zero, 65f
     li $t4, 0x1
    sh $t2, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    b 67f
     sb $t4, 0x525($s0)
65:
    lw $t5, 0x29C($s0)
    lui $at, 0x3                         # 0x00030000
    slt $at, $t5, $at
    bne $at, $zero, 66f
     li $t8, 0x2
    lw $t3, 0x254($s0)
    lui $at, 0xFFFD                      # 0xFFFD0001
    ori $at, $at, 0x1
    slt $at, $t3, $at
    bne $at, $zero, 67f
     nop
66:
    sh $t8, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    sb $zero, 0x525($s0)
67:
    jal RiderShotFire
     move $a0, $s0
    jal RiderItemUse
     move $a0, $s0
    b 69f
     lw $v0, 0x2FC($s0)
68:
    sb $t6, 0x57A($s0)
    sb $t7, 0x92($s0)
    lw $v0, 0x2FC($s0)
69:
    li $t2, 0x1D
    sll $t9, $v0, 6
    bgez $t9, 70f
     li $t5, 0x1E
    lw $v0, 0x2FC($s0)
    sh $t2, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
70:
    andi $t4, $v0, 0x40
    beq $t4, $zero, 72f
     nop
    sh $t5, 0x300($s0)
    sh $zero, 0x302($s0)
    b 72f
     sh $zero, 0x304($s0)
71:
    jal RiderMotionUpperLoop
     move $a0, $s0
72:
    lw $t3, 0x1C($s0)
    lw $t8, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t9, 0x44($s0)
    lw $t4, 0x24($s0)
    lw $t5, 0x48($s0)
    addu $t6, $t3, $t8
    addu $t2, $t7, $t9
    addu $t3, $t4, $t5
    sw $t6, 0x1C($s0)
    sw $t2, 0x20($s0)
    sw $t3, 0x24($s0)
    jal RiderBoardSound
     move $a0, $s0
    lb $t8, 0x517($s0)
    move $a0, $s0
    beq $t8, $zero, 73f
     lw $ra, 0x2C($sp)
    jal RiderShout
     li $a1, 0x5
    lw $ra, 0x2C($sp)
73:
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x108

# @routine 8008DAF0 RiderCarriedBySlide
# WHAT IT DOES: Being carried down a slide, without steering.
# HOW: Takes its heading and pitch from slide_heading and slide_pitch, turned round for a
#   rider that rides switched. Plays animation 0x1E, then 0x1F over and over.
# Entry: the rider. Exit: nothing.
.section .text.RiderCarriedBySlide, "ax", @progbits
.globl RiderCarriedBySlide
RiderCarriedBySlide:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    lw $t7, 0x2FC($a0)
    li $at, -0x201
    and $t8, $t7, $at
    sh $t6, 0x302($a0)
    sw $t8, 0x2FC($a0)
    sw $zero, 0x7C($a0)
    sw $zero, 0x80($a0)
    sh $zero, 0x308($a0)
    sh $zero, 0x30A($a0)
    sh $zero, 0x2FA($a0)
    sb $zero, 0x528($a0)
    jal RiderMotionStart
     li $a1, 0x1E
1:
    lw $t9, 0x44($s0)
    lw $t0, 0x260($s0)
    lw $t4, 0x2FC($s0)
    lh $t2, 0x332($s0)
    lh $t3, 0x334($s0)
    subu $t1, $t9, $t0
    andi $t5, $t4, 0x400
    sw $t1, 0x44($s0)
    sh $t2, 0x2EC($s0)
    beq $t5, $zero, 2f
     sh $t3, 0x2EA($s0)
    lh $t8, 0x2EA($s0)
    lh $t6, 0x2EC($s0)
    andi $t9, $t8, 0xFFF
    subu $t0, $zero, $t9
    addiu $t7, $t6, 0x800
    sh $t7, 0x2EC($s0)
    sh $t0, 0x2EA($s0)
2:
    move $a0, $s0
    move $a1, $zero
    jal RiderLeanIntoTurn
     move $a2, $zero
    addiu $a0, $s0, 0x40
    jal RiderLimitSpeed
     move $a1, $s0
    lw $t1, 0x1C($s0)
    lw $t2, 0x40($s0)
    lw $t4, 0x20($s0)
    lw $t5, 0x44($s0)
    lw $t7, 0x24($s0)
    lw $t8, 0x48($s0)
    addu $t3, $t1, $t2
    addu $t6, $t4, $t5
    addu $t9, $t7, $t8
    sw $t3, 0x1C($s0)
    sw $t6, 0x20($s0)
    sw $t9, 0x24($s0)
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 3f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1F
    jal RiderMotionOnce
     move $a0, $s0
3:
    li $t0, 0x6
    sh $t0, 0x578($s0)
    jal RiderBoardSound
     move $a0, $s0
    lb $t1, 0x517($s0)
    move $a0, $s0
    beq $t1, $zero, 4f
     lw $ra, 0x1C($sp)
    jal RiderShout
     li $a1, 0x5
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
