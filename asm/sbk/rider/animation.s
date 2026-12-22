# A rider's animations: the turns of the joints read from packed frames, a step
# at a time or blended between two animations.
#
# An animation is a count of frames, then the frames. A frame is the places of
# the first two joints (three halfwords each) and the turns of twelve joints
# (two halfwords each: three angles of eight bits and three low bits).

.set noreorder
.set noat
.set nomacro

# @routine 80081E40 RiderMotionStart
# WHAT IT DOES: Starts an animation for a rider.
# HOW: The file opens with a table of offsets in halfwords. The count of frames
#   is kept one higher than it is, for the step RiderMotionLoop takes first.
# Entry: the rider; id, the animation. Exit: nothing.
.section .text.RiderMotionStart, "ax", @progbits
.globl RiderMotionStart
RiderMotionStart:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    sw $a1, 0x24($sp)
    lhu $t6, 0x0($a0)
    move $a2, $a0
    lui $a0, %hi(rider_motion_files)
    sll $t7, $t6, 1
    addu $a0, $a0, $t7
    lh $a0, %lo(rider_motion_files)($a0)
    jal MemoryAddress
     sw $a2, 0x20($sp)
    lw $t8, 0x24($sp)
    lw $a2, 0x20($sp)
    sll $t9, $t8, 1
    addu $t0, $v0, $t9
    lhu $t1, 0x0($t0)
    lhu $t5, 0x0($a2)
    sll $t2, $t1, 1
    addu $a1, $t2, $v0
    lh $v1, 0x0($a1)
    lui $a0, %hi(rider_motion_files)
    sh $v1, 0x45E($a2)
    lh $t3, 0x45E($a2)
    sll $t6, $t5, 1
    addiu $t4, $t3, 0x1
    addu $a0, $a0, $t6
    sh $t4, 0x45E($a2)
    sh $v1, 0x45C($a2)
    addiu $a1, $a1, 0x2
    lh $a0, %lo(rider_motion_files)($a0)
    jal MemoryAddress
     sw $a1, 0x1C($sp)
    lw $a1, 0x1C($sp)
    lw $a2, 0x20($sp)
    subu $v1, $a1, $v0
    sw $v1, 0x454($a2)
    sw $v1, 0x458($a2)
    sh $zero, 0x466($a2)
    lw $t7, 0x24($sp)
    nop
    sh $t7, 0x452($a2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80081EF4 RiderMotionFrameNext
# WHAT IT DOES: Puts the next frame of a rider's animation on the joints.
# HOW: Unpacks two places and twelve turns, moves the reading place on, and
#   gives joints 12 and 13 the first joint's turn.
# Entry: the rider. Exit: nothing.
.section .text.RiderMotionFrameNext, "ax", @progbits
.globl RiderMotionFrameNext
RiderMotionFrameNext:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    lhu $t6, 0x0($a0)
    move $a3, $a0
    lui $a0, %hi(rider_motion_files)
    sll $t7, $t6, 1
    addu $a0, $a0, $t7
    lh $a0, %lo(rider_motion_files)($a0)
    jal MemoryAddress
     sw $a3, 0x20($sp)
    lw $a3, 0x20($sp)
    li $t9, 0x1
    sh $t9, 0x464($a3)
    lw $t8, 0x458($a3)
    lh $t1, 0x464($a3)
    move $a0, $zero
    move $v1, $a3
    addu $a1, $v0, $t8
    sh $t1, 0x466($a3)
1:
    lh $t2, 0x0($a1)
    addiu $a0, $a0, 0x1
    sll $t3, $t2, 14
    sw $t3, 0x340($v1)
    lh $t4, 0x2($a1)
    slti $at, $a0, 0x2
    sll $t5, $t4, 14
    sw $t5, 0x344($v1)
    lh $t6, 0x4($a1)
    addiu $v1, $v1, 0x14
    sll $t7, $t6, 14
    sw $t7, 0x334($v1)
    bne $at, $zero, 1b
     addiu $a1, $a1, 0x6
    move $a2, $zero
    move $v1, $a3
    li $t0, 0xF0
2:
    lh $v0, 0x0($a1)
    lh $a0, 0x2($a1)
    sra $t8, $v0, 4
    sll $t1, $v0, 4
    sra $t3, $a0, 4
    andi $t9, $t8, 0xFF0
    andi $t2, $t1, 0xFF0
    andi $t4, $t3, 0xFF0
    andi $t5, $a0, 0x1
    addiu $a1, $a1, 0x4
    sh $t9, 0x33A($v1)
    sh $t2, 0x33C($v1)
    beq $t5, $zero, 3f
     sh $t4, 0x33E($v1)
    lh $t6, 0x33A($v1)
    nop
    addiu $t7, $t6, 0x8
    sh $t7, 0x33A($v1)
3:
    andi $t8, $a0, 0x2
    beq $t8, $zero, 4f
     andi $t2, $a0, 0x4
    lh $t9, 0x33C($v1)
    nop
    addiu $t1, $t9, 0x8
    sh $t1, 0x33C($v1)
4:
    beq $t2, $zero, 5f
     addiu $a2, $a2, 0x14
    lh $t3, 0x33E($v1)
    nop
    addiu $t4, $t3, 0x8
    sh $t4, 0x33E($v1)
5:
    bne $a2, $t0, 2b
     addiu $v1, $v1, 0x14
    lhu $t5, 0x0($a3)
    lui $a0, %hi(rider_motion_files)
    sll $t6, $t5, 1
    addu $a0, $a0, $t6
    lh $a0, %lo(rider_motion_files)($a0)
    sw $a3, 0x20($sp)
    jal MemoryAddress
     sw $a1, 0x1C($sp)
    lw $a3, 0x20($sp)
    lw $a1, 0x1C($sp)
    lh $v1, 0x33A($a3)
    subu $t7, $a1, $v0
    sh $v1, 0x43E($a3)
    sh $v1, 0x42A($a3)
    lh $v1, 0x33C($a3)
    sw $t7, 0x458($a3)
    sh $v1, 0x440($a3)
    sh $v1, 0x42C($a3)
    lh $v1, 0x33E($a3)
    nop
    sh $v1, 0x442($a3)
    sh $v1, 0x42E($a3)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80082070 RiderMotionUpperFrameNext
# WHAT IT DOES: Puts the next frame of an animation on the upper joints only.
# HOW: As RiderMotionFrameNext, but skips the places and the first six turns.
# Entry: the rider. Exit: nothing.
.section .text.RiderMotionUpperFrameNext, "ax", @progbits
.globl RiderMotionUpperFrameNext
RiderMotionUpperFrameNext:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lhu $t6, 0x0($a0)
    move $s0, $a0
    lui $a0, %hi(rider_motion_files)
    sll $t7, $t6, 1
    addu $a0, $a0, $t7
    lh $a0, %lo(rider_motion_files)($a0)
    jal MemoryAddress
     nop
    li $t9, 0x1
    lw $t8, 0x458($s0)
    sh $t9, 0x464($s0)
    lh $t0, 0x464($s0)
    addu $a1, $v0, $t8
    addiu $a1, $a1, 0x24
    li $a2, 0x78
    addiu $v1, $s0, 0x78
    li $a3, 0xF0
    sh $t0, 0x466($s0)
1:
    lh $v0, 0x0($a1)
    lh $a0, 0x2($a1)
    sra $t1, $v0, 4
    sll $t3, $v0, 4
    sra $t5, $a0, 4
    andi $t2, $t1, 0xFF0
    andi $t4, $t3, 0xFF0
    andi $t6, $t5, 0xFF0
    andi $t7, $a0, 0x1
    addiu $a1, $a1, 0x4
    sh $t2, 0x33A($v1)
    sh $t4, 0x33C($v1)
    beq $t7, $zero, 2f
     sh $t6, 0x33E($v1)
    lh $t8, 0x33A($v1)
    nop
    addiu $t9, $t8, 0x8
    sh $t9, 0x33A($v1)
2:
    andi $t0, $a0, 0x2
    beq $t0, $zero, 3f
     andi $t3, $a0, 0x4
    lh $t1, 0x33C($v1)
    nop
    addiu $t2, $t1, 0x8
    sh $t2, 0x33C($v1)
3:
    beq $t3, $zero, 4f
     addiu $a2, $a2, 0x14
    lh $t4, 0x33E($v1)
    nop
    addiu $t5, $t4, 0x8
    sh $t5, 0x33E($v1)
4:
    bne $a2, $a3, 1b
     addiu $v1, $v1, 0x14
    lhu $t6, 0x0($s0)
    lui $a0, %hi(rider_motion_files)
    sll $t7, $t6, 1
    addu $a0, $a0, $t7
    lh $a0, %lo(rider_motion_files)($a0)
    jal MemoryAddress
     sw $a1, 0x24($sp)
    lw $a1, 0x24($sp)
    nop
    subu $t8, $a1, $v0
    sw $t8, 0x458($s0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80082184 RiderMotionBlend
# WHAT IT DOES: Sets all twelve joints between the first two frames of an
#   animation. Nothing is known to reach it.
# HOW: Unpacks both frames, then adds amount / whole of the way from one to the
#   other, turns the short way round.
# Entry: the rider; id, the animation; amount, whole, how far. Exit: nothing.
.section .text.RiderMotionBlend, "ax", @progbits
.globl RiderMotionBlend
RiderMotionBlend:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a1, 0x2C($sp)
    lhu $t6, 0x0($a0)
    move $s2, $a0
    lui $a0, %hi(rider_motion_files)
    sll $t7, $t6, 1
    addu $a0, $a0, $t7
    lh $a0, %lo(rider_motion_files)($a0)
    move $s0, $a2
    jal MemoryAddress
     move $s1, $a3
    lw $t8, 0x2C($sp)
    lui $t0, %hi(blend_places)
    sll $t9, $t8, 1
    addu $t2, $v0, $t9
    lhu $t3, 0x0($t2)
    lui $a3, %hi(blend_turns)
    sll $t4, $t3, 1
    addu $v1, $t4, $v0
    lui $t1, %hi(hit_asked)
    addiu $v1, $v1, 0x2
    addiu $t1, $t1, %lo(hit_asked)
    addiu $a3, $a3, %lo(blend_turns)
    addiu $t0, $t0, %lo(blend_places)
1:
    move $a0, $zero
    move $v0, $t0
2:
    lh $t5, 0x0($v1)
    addiu $a0, $a0, 0x1
    sll $t6, $t5, 14
    sw $t6, 0x0($v0)
    lh $t7, 0x2($v1)
    slti $at, $a0, 0x2
    sll $t8, $t7, 14
    sw $t8, 0x4($v0)
    lh $t9, 0x4($v1)
    addiu $v0, $v0, 0xC
    sll $t2, $t9, 14
    sw $t2, -0x4($v0)
    bne $at, $zero, 2b
     addiu $v1, $v1, 0x6
    move $a2, $zero
    move $v0, $a3
3:
    lh $a0, 0x0($v1)
    lh $a1, 0x2($v1)
    sra $t3, $a0, 4
    sll $t5, $a0, 4
    sra $t7, $a1, 4
    andi $t4, $t3, 0xFF0
    andi $t6, $t5, 0xFF0
    andi $t8, $t7, 0xFF0
    andi $t9, $a1, 0x1
    addiu $v1, $v1, 0x4
    sw $t4, 0x0($v0)
    sw $t6, 0x4($v0)
    beq $t9, $zero, 4f
     sw $t8, 0x8($v0)
    addiu $t3, $t4, 0x8
    sw $t3, 0x0($v0)
4:
    andi $t4, $a1, 0x2
    beq $t4, $zero, 5f
     andi $t7, $a1, 0x4
    lw $t5, 0x4($v0)
    nop
    addiu $t6, $t5, 0x8
    sw $t6, 0x4($v0)
5:
    beq $t7, $zero, 6f
     addiu $a2, $a2, 0xC
    lw $t8, 0x8($v0)
    nop
    addiu $t9, $t8, 0x8
    sw $t9, 0x8($v0)
6:
    slti $at, $a2, 0x90
    bne $at, $zero, 3b
     addiu $v0, $v0, 0xC
    addiu $a3, $a3, 0xA8
    sltu $at, $a3, $t1
    bne $at, $zero, 1b
     addiu $t0, $t0, 0x18
    lui $v1, %hi(blend_turns)
    addiu $v1, $v1, %lo(blend_turns)
    move $a0, $zero
    move $a1, $s2
    li $t0, 0xC
7:
    lw $a2, 0x0($v1)
    lw $t2, 0xA8($v1)
    nop
    subu $v0, $t2, $a2
    andi $t3, $v0, 0xFFF
    slti $at, $t3, 0x801
    bne $at, $zero, 8f
     move $v0, $t3
    addiu $v0, $v0, -0x1000
8:
    multu $v0, $s0
    mflo $t4
    nop
    nop
    div $zero, $t4, $s1
    bne $s1, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $s1, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $t4, $at, 10f
     nop
    break 6
10:
    mflo $t5
    addu $t6, $a2, $t5
    sh $t6, 0x33A($a1)
    lw $t7, 0xAC($v1)
    lw $a3, 0x4($v1)
    nop
    subu $v0, $t7, $a3
    andi $t8, $v0, 0xFFF
    slti $at, $t8, 0x801
    bne $at, $zero, 11f
     move $v0, $t8
    addiu $v0, $v0, -0x1000
11:
    multu $v0, $s0
    mflo $t9
    nop
    nop
    div $zero, $t9, $s1
    bne $s1, $zero, 12f
     nop
    break 7
12:
    li $at, -0x1
    bne $s1, $at, 13f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 13f
     nop
    break 6
13:
    mflo $t2
    addu $t3, $a3, $t2
    sh $t3, 0x33C($a1)
    lw $t4, 0xB0($v1)
    lw $a2, 0x8($v1)
    nop
    subu $v0, $t4, $a2
    andi $t5, $v0, 0xFFF
    slti $at, $t5, 0x801
    bne $at, $zero, 14f
     move $v0, $t5
    addiu $v0, $v0, -0x1000
14:
    multu $v0, $s0
    addiu $a0, $a0, 0x1
    addiu $v1, $v1, 0xC
    addiu $a1, $a1, 0x14
    mflo $t6
    nop
    nop
    div $zero, $t6, $s1
    bne $s1, $zero, 15f
     nop
    break 7
15:
    li $at, -0x1
    bne $s1, $at, 16f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 16f
     nop
    break 6
16:
    mflo $t7
    addu $t8, $a2, $t7
    bne $a0, $t0, 7b
     sh $t8, 0x32A($a1)
    lui $v0, %hi(blend_places)
    addiu $v0, $v0, %lo(blend_places)
    lw $a0, 0x0($v0)
    lw $t9, 0x18($v0)
    lh $v1, 0x33A($s2)
    subu $t2, $t9, $a0
    multu $t2, $s0
    mflo $t3
    nop
    nop
    div $zero, $t3, $s1
    bne $s1, $zero, 17f
     nop
    break 7
17:
    li $at, -0x1
    bne $s1, $at, 18f
     lui $at, 0x8000                      # 0x80000000
    bne $t3, $at, 18f
     nop
    break 6
18:
    mflo $t4
    addu $t5, $a0, $t4
    sw $t5, 0x340($s2)
    lw $t6, 0x1C($v0)
    lw $a1, 0x4($v0)
    nop
    subu $t7, $t6, $a1
    multu $t7, $s0
    mflo $t8
    nop
    nop
    div $zero, $t8, $s1
    bne $s1, $zero, 19f
     nop
    break 7
19:
    li $at, -0x1
    bne $s1, $at, 20f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 20f
     nop
    break 6
20:
    mflo $t9
    addu $t2, $a1, $t9
    sw $t2, 0x344($s2)
    lw $t3, 0x20($v0)
    lw $a2, 0x8($v0)
    nop
    subu $t4, $t3, $a2
    multu $t4, $s0
    mflo $t5
    nop
    nop
    div $zero, $t5, $s1
    bne $s1, $zero, 21f
     nop
    break 7
21:
    li $at, -0x1
    bne $s1, $at, 22f
     lui $at, 0x8000                      # 0x80000000
    bne $t5, $at, 22f
     nop
    break 6
22:
    mflo $t6
    addu $t7, $a2, $t6
    sw $t7, 0x348($s2)
    lw $t8, 0x24($v0)
    lw $a3, 0xC($v0)
    nop
    subu $t9, $t8, $a3
    multu $t9, $s0
    mflo $t2
    nop
    nop
    div $zero, $t2, $s1
    bne $s1, $zero, 23f
     nop
    break 7
23:
    li $at, -0x1
    bne $s1, $at, 24f
     lui $at, 0x8000                      # 0x80000000
    bne $t2, $at, 24f
     nop
    break 6
24:
    mflo $t3
    addu $t4, $a3, $t3
    sw $t4, 0x354($s2)
    lw $t5, 0x28($v0)
    lw $t0, 0x10($v0)
    nop
    subu $t6, $t5, $t0
    multu $t6, $s0
    mflo $t7
    nop
    nop
    div $zero, $t7, $s1
    bne $s1, $zero, 25f
     nop
    break 7
25:
    li $at, -0x1
    bne $s1, $at, 26f
     lui $at, 0x8000                      # 0x80000000
    bne $t7, $at, 26f
     nop
    break 6
26:
    mflo $t8
    addu $t9, $t0, $t8
    sw $t9, 0x358($s2)
    lw $t2, 0x2C($v0)
    lw $t1, 0x14($v0)
    sh $v1, 0x42A($s2)
    subu $t3, $t2, $t1
    multu $t3, $s0
    sh $v1, 0x43E($s2)
    lh $v1, 0x33C($s2)
    nop
    sh $v1, 0x440($s2)
    sh $v1, 0x42C($s2)
    lh $v1, 0x33E($s2)
    nop
    sh $v1, 0x442($s2)
    sh $v1, 0x42E($s2)
    mflo $t4
    nop
    nop
    div $zero, $t4, $s1
    bne $s1, $zero, 27f
     nop
    break 7
27:
    li $at, -0x1
    bne $s1, $at, 28f
     lui $at, 0x8000                      # 0x80000000
    bne $t4, $at, 28f
     nop
    break 6
28:
    mflo $t5
    addu $t6, $t1, $t5
    sw $t6, 0x35C($s2)
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80082664 RiderMotionLowerBlend
# WHAT IT DOES: Sets the first five joints between the first two frames of an
#   animation, the way a rider leans or crouches by degrees.
# HOW: As RiderMotionBlend, but steps over the turns of the other seven joints.
# Entry: the rider; id, the animation; amount, whole, how far. Exit: nothing.
.section .text.RiderMotionLowerBlend, "ax", @progbits
.globl RiderMotionLowerBlend
RiderMotionLowerBlend:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a1, 0x2C($sp)
    lhu $t6, 0x0($a0)
    move $s2, $a0
    lui $a0, %hi(rider_motion_files)
    sll $t7, $t6, 1
    addu $a0, $a0, $t7
    lh $a0, %lo(rider_motion_files)($a0)
    move $s0, $a2
    jal MemoryAddress
     move $s1, $a3
    lw $t8, 0x2C($sp)
    lui $t0, %hi(blend_places)
    sll $t9, $t8, 1
    addu $t2, $v0, $t9
    lhu $t3, 0x0($t2)
    lui $a3, %hi(blend_turns)
    sll $t4, $t3, 1
    addu $v1, $t4, $v0
    lui $t1, %hi(hit_asked)
    addiu $v1, $v1, 0x2
    addiu $t1, $t1, %lo(hit_asked)
    addiu $a3, $a3, %lo(blend_turns)
    addiu $t0, $t0, %lo(blend_places)
1:
    move $a0, $zero
    move $v0, $t0
2:
    lh $t5, 0x0($v1)
    addiu $a0, $a0, 0x1
    sll $t6, $t5, 14
    sw $t6, 0x0($v0)
    lh $t7, 0x2($v1)
    slti $at, $a0, 0x2
    sll $t8, $t7, 14
    sw $t8, 0x4($v0)
    lh $t9, 0x4($v1)
    addiu $v0, $v0, 0xC
    sll $t2, $t9, 14
    sw $t2, -0x4($v0)
    bne $at, $zero, 2b
     addiu $v1, $v1, 0x6
    move $a2, $zero
    move $v0, $a3
3:
    lh $a0, 0x0($v1)
    lh $a1, 0x2($v1)
    sra $t3, $a0, 4
    sll $t5, $a0, 4
    sra $t7, $a1, 4
    andi $t4, $t3, 0xFF0
    andi $t6, $t5, 0xFF0
    andi $t8, $t7, 0xFF0
    andi $t9, $a1, 0x1
    addiu $v1, $v1, 0x4
    sw $t4, 0x0($v0)
    sw $t6, 0x4($v0)
    beq $t9, $zero, 4f
     sw $t8, 0x8($v0)
    addiu $t3, $t4, 0x8
    sw $t3, 0x0($v0)
4:
    andi $t4, $a1, 0x2
    beq $t4, $zero, 5f
     andi $t7, $a1, 0x4
    lw $t5, 0x4($v0)
    nop
    addiu $t6, $t5, 0x8
    sw $t6, 0x4($v0)
5:
    beq $t7, $zero, 6f
     addiu $a2, $a2, 0xC
    lw $t8, 0x8($v0)
    nop
    addiu $t9, $t8, 0x8
    sw $t9, 0x8($v0)
6:
    slti $at, $a2, 0x3C
    bne $at, $zero, 3b
     addiu $v0, $v0, 0xC
    li $a0, 0x5
7:
    addiu $a0, $a0, 0x1
    slti $at, $a0, 0xC
    bne $at, $zero, 7b
     addiu $v1, $v1, 0x4
    addiu $a3, $a3, 0xA8
    sltu $at, $a3, $t1
    bne $at, $zero, 1b
     addiu $t0, $t0, 0x18
    lui $v1, %hi(blend_turns)
    addiu $v1, $v1, %lo(blend_turns)
    move $a0, $zero
    move $a1, $s2
    li $t0, 0x5
8:
    lw $a2, 0x0($v1)
    lw $t2, 0xA8($v1)
    nop
    subu $v0, $t2, $a2
    andi $t3, $v0, 0xFFF
    slti $at, $t3, 0x801
    bne $at, $zero, 9f
     move $v0, $t3
    addiu $v0, $v0, -0x1000
9:
    multu $v0, $s0
    mflo $t4
    nop
    nop
    div $zero, $t4, $s1
    bne $s1, $zero, 10f
     nop
    break 7
10:
    li $at, -0x1
    bne $s1, $at, 11f
     lui $at, 0x8000                      # 0x80000000
    bne $t4, $at, 11f
     nop
    break 6
11:
    mflo $t5
    addu $t6, $a2, $t5
    sh $t6, 0x33A($a1)
    lw $t7, 0xAC($v1)
    lw $a3, 0x4($v1)
    nop
    subu $v0, $t7, $a3
    andi $t8, $v0, 0xFFF
    slti $at, $t8, 0x801
    bne $at, $zero, 12f
     move $v0, $t8
    addiu $v0, $v0, -0x1000
12:
    multu $v0, $s0
    mflo $t9
    nop
    nop
    div $zero, $t9, $s1
    bne $s1, $zero, 13f
     nop
    break 7
13:
    li $at, -0x1
    bne $s1, $at, 14f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 14f
     nop
    break 6
14:
    mflo $t2
    addu $t3, $a3, $t2
    sh $t3, 0x33C($a1)
    lw $t4, 0xB0($v1)
    lw $a2, 0x8($v1)
    nop
    subu $v0, $t4, $a2
    andi $t5, $v0, 0xFFF
    slti $at, $t5, 0x801
    bne $at, $zero, 15f
     move $v0, $t5
    addiu $v0, $v0, -0x1000
15:
    multu $v0, $s0
    addiu $a0, $a0, 0x1
    addiu $v1, $v1, 0xC
    addiu $a1, $a1, 0x14
    mflo $t6
    nop
    nop
    div $zero, $t6, $s1
    bne $s1, $zero, 16f
     nop
    break 7
16:
    li $at, -0x1
    bne $s1, $at, 17f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 17f
     nop
    break 6
17:
    mflo $t7
    addu $t8, $a2, $t7
    bne $a0, $t0, 8b
     sh $t8, 0x32A($a1)
    lui $v0, %hi(blend_places)
    addiu $v0, $v0, %lo(blend_places)
    lw $a0, 0x0($v0)
    lw $t9, 0x18($v0)
    lh $v1, 0x33A($s2)
    subu $t2, $t9, $a0
    multu $t2, $s0
    mflo $t3
    nop
    nop
    div $zero, $t3, $s1
    bne $s1, $zero, 18f
     nop
    break 7
18:
    li $at, -0x1
    bne $s1, $at, 19f
     lui $at, 0x8000                      # 0x80000000
    bne $t3, $at, 19f
     nop
    break 6
19:
    mflo $t4
    addu $t5, $a0, $t4
    sw $t5, 0x340($s2)
    lw $t6, 0x1C($v0)
    lw $a1, 0x4($v0)
    nop
    subu $t7, $t6, $a1
    multu $t7, $s0
    mflo $t8
    nop
    nop
    div $zero, $t8, $s1
    bne $s1, $zero, 20f
     nop
    break 7
20:
    li $at, -0x1
    bne $s1, $at, 21f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 21f
     nop
    break 6
21:
    mflo $t9
    addu $t2, $a1, $t9
    sw $t2, 0x344($s2)
    lw $t3, 0x20($v0)
    lw $a2, 0x8($v0)
    nop
    subu $t4, $t3, $a2
    multu $t4, $s0
    mflo $t5
    nop
    nop
    div $zero, $t5, $s1
    bne $s1, $zero, 22f
     nop
    break 7
22:
    li $at, -0x1
    bne $s1, $at, 23f
     lui $at, 0x8000                      # 0x80000000
    bne $t5, $at, 23f
     nop
    break 6
23:
    mflo $t6
    addu $t7, $a2, $t6
    sw $t7, 0x348($s2)
    lw $t8, 0x24($v0)
    lw $a3, 0xC($v0)
    nop
    subu $t9, $t8, $a3
    multu $t9, $s0
    mflo $t2
    nop
    nop
    div $zero, $t2, $s1
    bne $s1, $zero, 24f
     nop
    break 7
24:
    li $at, -0x1
    bne $s1, $at, 25f
     lui $at, 0x8000                      # 0x80000000
    bne $t2, $at, 25f
     nop
    break 6
25:
    mflo $t3
    addu $t4, $a3, $t3
    sw $t4, 0x354($s2)
    lw $t5, 0x28($v0)
    lw $t0, 0x10($v0)
    nop
    subu $t6, $t5, $t0
    multu $t6, $s0
    mflo $t7
    nop
    nop
    div $zero, $t7, $s1
    bne $s1, $zero, 26f
     nop
    break 7
26:
    li $at, -0x1
    bne $s1, $at, 27f
     lui $at, 0x8000                      # 0x80000000
    bne $t7, $at, 27f
     nop
    break 6
27:
    mflo $t8
    addu $t9, $t0, $t8
    sw $t9, 0x358($s2)
    lw $t2, 0x2C($v0)
    lw $t1, 0x14($v0)
    sh $v1, 0x42A($s2)
    subu $t3, $t2, $t1
    multu $t3, $s0
    sh $v1, 0x43E($s2)
    lh $v1, 0x33C($s2)
    nop
    sh $v1, 0x440($s2)
    sh $v1, 0x42C($s2)
    lh $v1, 0x33E($s2)
    nop
    sh $v1, 0x442($s2)
    sh $v1, 0x42E($s2)
    mflo $t4
    nop
    nop
    div $zero, $t4, $s1
    bne $s1, $zero, 28f
     nop
    break 7
28:
    li $at, -0x1
    bne $s1, $at, 29f
     lui $at, 0x8000                      # 0x80000000
    bne $t4, $at, 29f
     nop
    break 6
29:
    mflo $t5
    addu $t6, $t1, $t5
    sw $t6, 0x35C($s2)
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80082B58 RiderMotionUpperBlend
# WHAT IT DOES: Sets the upper joints, 6 to 11, between the first two frames of
#   an animation.
# HOW: As RiderMotionBlend, without the places and the first six turns.
# Entry: the rider; id, the animation; amount, whole, how far. Exit: nothing.
.section .text.RiderMotionUpperBlend, "ax", @progbits
.globl RiderMotionUpperBlend
RiderMotionUpperBlend:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a1, 0x2C($sp)
    lhu $t6, 0x0($a0)
    move $s2, $a0
    lui $a0, %hi(rider_motion_files)
    sll $t7, $t6, 1
    addu $a0, $a0, $t7
    lh $a0, %lo(rider_motion_files)($a0)
    move $s0, $a2
    jal MemoryAddress
     move $s1, $a3
    lw $t8, 0x2C($sp)
    lui $t0, %hi(blend_turns)
    sll $t9, $t8, 1
    addu $t2, $v0, $t9
    lhu $t3, 0x0($t2)
    lui $t1, %hi(hit_asked)
    sll $t4, $t3, 1
    addu $a1, $t4, $v0
    addiu $a1, $a1, 0x2
    addiu $t1, $t1, %lo(hit_asked)
    addiu $t0, $t0, %lo(blend_turns)
    addiu $a1, $a1, 0x24
1:
    li $a2, 0x48
    addiu $v0, $t0, 0x48
2:
    lh $v1, 0x0($a1)
    lh $a0, 0x2($a1)
    sra $t5, $v1, 4
    sll $t7, $v1, 4
    sra $t9, $a0, 4
    andi $t6, $t5, 0xFF0
    andi $t8, $t7, 0xFF0
    andi $t2, $t9, 0xFF0
    andi $t3, $a0, 0x1
    addiu $a1, $a1, 0x4
    sw $t6, 0x0($v0)
    sw $t8, 0x4($v0)
    beq $t3, $zero, 3f
     sw $t2, 0x8($v0)
    addiu $t5, $t6, 0x8
    sw $t5, 0x0($v0)
3:
    andi $t6, $a0, 0x2
    beq $t6, $zero, 4f
     andi $t9, $a0, 0x4
    lw $t7, 0x4($v0)
    nop
    addiu $t8, $t7, 0x8
    sw $t8, 0x4($v0)
4:
    beq $t9, $zero, 5f
     addiu $a2, $a2, 0xC
    lw $t2, 0x8($v0)
    nop
    addiu $t3, $t2, 0x8
    sw $t3, 0x8($v0)
5:
    slti $at, $a2, 0x90
    bne $at, $zero, 2b
     addiu $v0, $v0, 0xC
    addiu $t0, $t0, 0xA8
    sltu $at, $t0, $t1
    bne $at, $zero, 1b
     addiu $a1, $a1, 0x24
    lui $v1, %hi(blend_turns+0x48)
    addiu $v1, $v1, %lo(blend_turns+0x48)
    li $a3, 0x6
    addiu $a0, $s2, 0x78
    li $t0, 0xC
6:
    lw $a1, 0x0($v1)
    lw $t4, 0xA8($v1)
    nop
    subu $v0, $t4, $a1
    andi $t5, $v0, 0xFFF
    slti $at, $t5, 0x801
    bne $at, $zero, 7f
     move $v0, $t5
    addiu $v0, $v0, -0x1000
7:
    multu $v0, $s0
    mflo $t6
    nop
    nop
    div $zero, $t6, $s1
    bne $s1, $zero, 8f
     nop
    break 7
8:
    li $at, -0x1
    bne $s1, $at, 9f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 9f
     nop
    break 6
9:
    mflo $t7
    addu $t8, $a1, $t7
    sh $t8, 0x33A($a0)
    lw $t9, 0xAC($v1)
    lw $a2, 0x4($v1)
    nop
    subu $v0, $t9, $a2
    andi $t2, $v0, 0xFFF
    slti $at, $t2, 0x801
    bne $at, $zero, 10f
     move $v0, $t2
    addiu $v0, $v0, -0x1000
10:
    multu $v0, $s0
    mflo $t3
    nop
    nop
    div $zero, $t3, $s1
    bne $s1, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $s1, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $t3, $at, 12f
     nop
    break 6
12:
    mflo $t4
    addu $t5, $a2, $t4
    sh $t5, 0x33C($a0)
    lw $t6, 0xB0($v1)
    lw $a1, 0x8($v1)
    nop
    subu $v0, $t6, $a1
    andi $t7, $v0, 0xFFF
    slti $at, $t7, 0x801
    bne $at, $zero, 13f
     move $v0, $t7
    addiu $v0, $v0, -0x1000
13:
    multu $v0, $s0
    addiu $a3, $a3, 0x1
    addiu $v1, $v1, 0xC
    addiu $a0, $a0, 0x14
    mflo $t8
    nop
    nop
    div $zero, $t8, $s1
    bne $s1, $zero, 14f
     nop
    break 7
14:
    li $at, -0x1
    bne $s1, $at, 15f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 15f
     nop
    break 6
15:
    mflo $t9
    addu $t2, $a1, $t9
    bne $a3, $t0, 6b
     sh $t2, 0x32A($a0)
    lw $ra, 0x24($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80082DD0 RiderMotionLoop
# WHAT IT DOES: Runs a rider's animation over and over.
# HOW: When the frame's time is up, goes to the next frame, back to the first
#   after the last.
# Entry: the rider. Exit: nothing.
.section .text.RiderMotionLoop, "ax", @progbits
.globl RiderMotionLoop
RiderMotionLoop:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x466($a0)
    nop
    bne $v0, $zero, 2f
     addiu $t1, $v0, -0x1
    lh $t6, 0x45E($a0)
    nop
    addiu $t7, $t6, -0x1
    sh $t7, 0x45E($a0)
    lh $t8, 0x45E($a0)
    nop
    bgtz $t8, 1f
     nop
    lh $t9, 0x45C($a0)
    lw $t0, 0x454($a0)
    sh $t9, 0x45E($a0)
    sw $t0, 0x458($a0)
1:
    jal RiderMotionFrameNext
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    nop
    lh $v0, 0x466($a0)
    nop
    addiu $t1, $v0, -0x1
2:
    sh $t1, 0x466($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80082E48 RiderMotionUpperLoop
# WHAT IT DOES: Runs an animation of the upper joints over and over.
# HOW: As RiderMotionLoop, with RiderMotionUpperFrameNext.
# Entry: the rider. Exit: nothing.
.section .text.RiderMotionUpperLoop, "ax", @progbits
.globl RiderMotionUpperLoop
RiderMotionUpperLoop:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x466($a0)
    nop
    bne $v0, $zero, 2f
     addiu $t1, $v0, -0x1
    lh $t6, 0x45E($a0)
    nop
    addiu $t7, $t6, -0x1
    sh $t7, 0x45E($a0)
    lh $t8, 0x45E($a0)
    nop
    bgtz $t8, 1f
     nop
    lh $t9, 0x45C($a0)
    lw $t0, 0x454($a0)
    sh $t9, 0x45E($a0)
    sw $t0, 0x458($a0)
1:
    jal RiderMotionUpperFrameNext
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    nop
    lh $v0, 0x466($a0)
    nop
    addiu $t1, $v0, -0x1
2:
    sh $t1, 0x466($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80082EC0 RiderMotionOnce
# WHAT IT DOES: Runs a rider's animation once and stays on its last frame.
# HOW: As RiderMotionLoop, but stops when one frame is left.
# Entry: the rider. Exit: 1 when the animation is over, else 0.
.section .text.RiderMotionOnce, "ax", @progbits
.globl RiderMotionOnce
RiderMotionOnce:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v1, 0x466($a0)
    nop
    bne $v1, $zero, 3f
     addiu $t8, $v1, -0x1
    lh $v0, 0x45E($a0)
    li $at, 0x1
    beq $v0, $at, 2f
     addiu $t6, $v0, -0x1
    sh $t6, 0x45E($a0)
    jal RiderMotionFrameNext
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    li $at, 0x1
    lh $t7, 0x45E($a0)
    nop
    bne $t7, $at, 1f
     nop
    b 4f
     li $v0, 0x1
1:
    lh $v1, 0x466($a0)
    b 3f
     addiu $t8, $v1, -0x1
2:
    b 4f
     li $v0, 0x1
    addiu $t8, $v1, -0x1
3:
    sh $t8, 0x466($a0)
    move $v0, $zero
4:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80082F44 RiderMotionUpperOnce
# WHAT IT DOES: Runs an animation of the upper joints once.
# HOW: As RiderMotionOnce, with RiderMotionUpperFrameNext.
# Entry: the rider. Exit: 1 when the animation is over, else 0.
.section .text.RiderMotionUpperOnce, "ax", @progbits
.globl RiderMotionUpperOnce
RiderMotionUpperOnce:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v1, 0x466($a0)
    nop
    bne $v1, $zero, 3f
     addiu $t8, $v1, -0x1
    lh $v0, 0x45E($a0)
    li $at, 0x1
    beq $v0, $at, 2f
     addiu $t6, $v0, -0x1
    sh $t6, 0x45E($a0)
    jal RiderMotionUpperFrameNext
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    li $at, 0x1
    lh $t7, 0x45E($a0)
    nop
    bne $t7, $at, 1f
     nop
    b 4f
     li $v0, 0x1
1:
    lh $v1, 0x466($a0)
    b 3f
     addiu $t8, $v1, -0x1
2:
    b 4f
     li $v0, 0x1
    addiu $t8, $v1, -0x1
3:
    sh $t8, 0x466($a0)
    move $v0, $zero
4:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80082FC8 RiderJointsInit
# WHAT IT DOES: Puts a rider's joints together, all straight.
# HOW: By the character: how many, what each hangs on, its twin, its place.
# Entry: the rider. Exit: nothing.
.section .text.RiderJointsInit, "ax", @progbits
.globl RiderJointsInit
RiderJointsInit:
    lbu $v0, 0x10($a0)
    lui $t6, %hi(joint_counts)
    addu $t6, $t6, $v0
    lbu $t6, %lo(joint_counts)($t6)
    sll $a1, $v0, 2
    sh $t6, 0x450($a0)
    lui $v1, %hi(joint_parents)
    lui $a2, %hi(joint_mirrors)
    lh $t0, 0x450($a0)
    addu $v1, $v1, $a1
    addu $a2, $a2, $a1
    lw $v1, %lo(joint_parents)($v1)
    lw $a2, %lo(joint_mirrors)($a2)
    blez $t0, 2f
     move $a3, $zero
    move $v0, $a0
1:
    lbu $t7, 0x0($v1)
    addiu $a3, $a3, 0x1
    sb $t7, 0x338($v0)
    lbu $t8, 0x0($a2)
    addiu $v0, $v0, 0x14
    sb $t8, 0x325($v0)
    lh $t0, 0x450($a0)
    addiu $v1, $v1, 0x1
    slt $at, $a3, $t0
    bne $at, $zero, 1b
     addiu $a2, $a2, 0x1
    lbu $a1, 0x10($a0)
    move $a3, $zero
    sll $t9, $a1, 2
    move $a1, $t9
2:
    lui $v1, %hi(joint_places)
    addu $v1, $v1, $a1
    lw $v1, %lo(joint_places)($v1)
    blez $t0, 4f
     move $v0, $a0
3:
    sh $zero, 0x33E($v0)
    lh $a1, 0x33E($v0)
    addiu $a3, $a3, 0x1
    sh $a1, 0x33C($v0)
    sh $a1, 0x33A($v0)
    lh $t1, 0x0($v1)
    addiu $v0, $v0, 0x14
    sll $t2, $t1, 14
    sw $t2, 0x32C($v0)
    lh $t3, 0x2($v1)
    addiu $v1, $v1, 0x6
    sll $t4, $t3, 14
    sw $t4, 0x330($v0)
    lh $t5, -0x2($v1)
    nop
    sll $t6, $t5, 14
    sw $t6, 0x334($v0)
    lh $t7, 0x450($a0)
    nop
    slt $at, $a3, $t7
    bne $at, $zero, 3b
     nop
4:
    jr $ra
     nop
