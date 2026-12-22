# What a rider does to jump: bending down, springing off, and flying without
# a trick.

.set noreorder
.set noat
.set nomacro

# @routine 8008DC2C RiderFlyPlainJump
# WHAT IT DOES: Flying after a plain jump.
# HOW: Until a grab starts, the stick turns the rider by 0x18 a frame, and a
#   computer rider turns towards its next point by as much at most.
# Entry: the rider. Exit: nothing.
.section .text.RiderFlyPlainJump, "ax", @progbits
.globl RiderFlyPlainJump
RiderFlyPlainJump:
    addiu $sp, $sp, -0x48
    sw $ra, 0x2C($sp)
    sw $s0, 0x28($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 2f
     nop
    lh $t6, 0x452($a0)
    li $at, 0x4
    beq $t6, $at, 1f
     nop
    jal RiderMotionStart
     li $a1, 0x4
    lh $v0, 0x302($s0)
    nop
1:
    lw $t8, 0x2FC($s0)
    addiu $t7, $v0, 0x1
    ori $t9, $t8, 0x200
    sh $t7, 0x302($s0)
    sw $t9, 0x2FC($s0)
    sw $zero, 0x60($s0)
    jal GrabReset
     move $a0, $s0
    sh $zero, 0x2A6($s0)
2:
    lh $t0, 0x308($s0)
    nop
    bne $t0, $zero, 9f
     nop
    jal RiderShotFire
     move $a0, $s0
    lbu $t1, 0x4($s0)
    addiu $t6, $sp, 0x3C
    bne $t1, $zero, 4f
     nop
    lb $v0, 0x90($s0)
    nop
    blez $v0, 3f
     nop
    lh $t2, 0x2EC($s0)
    lb $v0, 0x90($s0)
    addiu $t3, $t2, -0x18
    sh $t3, 0x2EC($s0)
3:
    bgez $v0, 8f
     nop
    lh $t4, 0x2EC($s0)
    nop
    addiu $t5, $t4, 0x18
    b 8f
     sh $t5, 0x2EC($s0)
4:
    lh $a0, 0x502($s0)
    lw $a1, 0x1C($s0)
    lw $a2, 0x24($s0)
    sw $t6, 0x10($sp)
    lb $t7, 0x17($s0)
    addiu $a3, $sp, 0x40
    sw $t7, 0x14($sp)
    lhu $t8, 0x0($s0)
    jal SegmentAimFind
     sw $t8, 0x18($sp)
    lw $a0, 0x1C($s0)
    lw $a1, 0x24($s0)
    lw $a2, 0x40($sp)
    lw $a3, 0x3C($sp)
    jal DirectionBetween
     nop
    lh $a0, 0x2EC($s0)
    nop
    subu $v1, $v0, $a0
    andi $t9, $v1, 0xFFF
    sll $t0, $t9, 16
    sra $t1, $t0, 16
    slti $at, $t1, 0x801
    bne $at, $zero, 5f
     move $v1, $t1
    addiu $v1, $t1, -0x1000
    sll $t2, $v1, 16
    sra $v1, $t2, 16
5:
    slti $at, $v1, 0x19
    bne $at, $zero, 6f
     slti $at, $v1, -0x18
    li $v1, 0x18
    slti $at, $v1, -0x18
6:
    beq $at, $zero, 7f
     addu $t4, $a0, $v1
    li $v1, -0x18
    addu $t4, $a0, $v1
7:
    sh $t4, 0x2EC($s0)
8:
    jal RiderMotionOnce
     move $a0, $s0
9:
    jal GrabStep
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t5, 0x44($s0)
    lw $t6, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t7, $t5, $t6
    sw $t7, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t8, 0x1C($s0)
    lw $t9, 0x40($s0)
    lw $t1, 0x20($s0)
    lw $t3, 0x24($s0)
    lw $t4, 0x48($s0)
    lb $t6, 0x517($s0)
    addu $t0, $t8, $t9
    addu $t2, $t1, $v0
    addu $t5, $t3, $t4
    sw $t0, 0x1C($s0)
    sw $t2, 0x20($s0)
    sw $t5, 0x24($s0)
    beq $t6, $zero, 10f
     sw $v0, 0x74($s0)
    move $a0, $s0
    jal RiderShout
     li $a1, 0x5
10:
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8008DE1C RiderFlyOffEdge
# WHAT IT DOES: Flying without having jumped, as off an edge.
# HOW: As RiderFlyPlainJump, but the animation and the lean stay as they were.
# Entry: the rider. Exit: nothing.
.section .text.RiderFlyOffEdge, "ax", @progbits
.globl RiderFlyOffEdge
RiderFlyOffEdge:
    addiu $sp, $sp, -0x48
    sw $ra, 0x2C($sp)
    sw $s0, 0x28($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    lw $t7, 0x2FC($a0)
    sh $t6, 0x302($a0)
    ori $t8, $t7, 0x208
    sw $t8, 0x2FC($a0)
    sw $zero, 0x60($a0)
    jal GrabReset
     sw $zero, 0x80($a0)
    sh $zero, 0x2A6($s0)
1:
    lh $t9, 0x308($s0)
    nop
    bne $t9, $zero, 7f
     nop
    jal RiderShotFire
     move $a0, $s0
    lbu $t0, 0x4($s0)
    addiu $t5, $sp, 0x3C
    bne $t0, $zero, 3f
     nop
    lb $v0, 0x90($s0)
    nop
    blez $v0, 2f
     nop
    lh $t1, 0x2EC($s0)
    lb $v0, 0x90($s0)
    addiu $t2, $t1, -0x18
    sh $t2, 0x2EC($s0)
2:
    bgez $v0, 7f
     nop
    lh $t3, 0x2EC($s0)
    nop
    addiu $t4, $t3, 0x18
    b 7f
     sh $t4, 0x2EC($s0)
3:
    lh $a0, 0x502($s0)
    lw $a1, 0x1C($s0)
    lw $a2, 0x24($s0)
    sw $t5, 0x10($sp)
    lb $t6, 0x17($s0)
    addiu $a3, $sp, 0x40
    sw $t6, 0x14($sp)
    lhu $t7, 0x0($s0)
    jal SegmentAimFind
     sw $t7, 0x18($sp)
    lw $a0, 0x1C($s0)
    lw $a1, 0x24($s0)
    lw $a2, 0x40($sp)
    lw $a3, 0x3C($sp)
    jal DirectionBetween
     nop
    lh $a0, 0x2EC($s0)
    nop
    subu $v1, $v0, $a0
    andi $t8, $v1, 0xFFF
    sll $t9, $t8, 16
    sra $t0, $t9, 16
    slti $at, $t0, 0x801
    bne $at, $zero, 4f
     move $v1, $t0
    addiu $v1, $t0, -0x1000
    sll $t1, $v1, 16
    sra $v1, $t1, 16
4:
    slti $at, $v1, 0x19
    bne $at, $zero, 5f
     slti $at, $v1, -0x18
    li $v1, 0x18
    slti $at, $v1, -0x18
5:
    beq $at, $zero, 6f
     addu $t3, $a0, $v1
    li $v1, -0x18
    addu $t3, $a0, $v1
6:
    sh $t3, 0x2EC($s0)
7:
    jal GrabStep
     move $a0, $s0
    lw $t4, 0x44($s0)
    lw $t5, 0x264($s0)
    addiu $a0, $s0, 0x40
    subu $t6, $t4, $t5
    sw $t6, 0x44($s0)
    jal RiderLimitSpeed
     move $a1, $s0
    lw $v0, 0x44($s0)
    lw $t7, 0x1C($s0)
    lw $t8, 0x40($s0)
    lw $t0, 0x20($s0)
    lw $t2, 0x24($s0)
    lw $t3, 0x48($s0)
    lb $t5, 0x517($s0)
    addu $t9, $t7, $t8
    addu $t1, $t0, $v0
    addu $t4, $t2, $t3
    sw $t9, 0x1C($s0)
    sw $t1, 0x20($s0)
    sw $t4, 0x24($s0)
    beq $t5, $zero, 8f
     sw $v0, 0x74($s0)
    move $a0, $s0
    jal RiderShout
     li $a1, 0x5
8:
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8008DFD0 RiderJump
# WHAT IT DOES: The state of getting ready to jump.
# HOW: Its two parts through a table by state_step.
# Entry: the rider. Exit: nothing.
.section .text.RiderJump, "ax", @progbits
.globl RiderJump
RiderJump:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x302($a0)
    lui $t9, %hi(jump_parts)
    sll $t7, $t6, 2
    addu $t9, $t9, $t7
    lw $t9, %lo(jump_parts)($t9)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8008E008 RiderJumpBendDown
# WHAT IT DOES: The first part of a jump: bending down.
# HOW: Lowers the body from 0x40000 by 0x20000 a frame, then goes on to the
#   second part. The board still turns round when the rider goes backwards, and
#   the trick's buttons are read already. Letting go early is remembered.
# Entry: the rider. Exit: nothing.
.section .text.RiderJumpBendDown, "ax", @progbits
.globl RiderJumpBendDown
RiderJumpBendDown:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0x304($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     nop
    lw $t8, 0x2FC($a0)
    addiu $t6, $v0, 0x1
    lui $t7, 0x4                         # 0x00040000
    ori $t9, $t8, 0x10
    sh $t6, 0x304($a0)
    sw $t7, 0x7C($a0)
    sw $t9, 0x2FC($a0)
    jal RiderMotionStart
     li $a1, 0x5
    jal TrickRunsClear
     move $a0, $s0
    lui $t0, 0x4                         # 0x00040000
    sw $t0, 0x60($s0)
    sh $zero, 0x2A6($s0)
    sb $zero, 0x93($s0)
    sh $zero, 0x336($s0)
1:
    lbu $t1, 0x4($s0)
    nop
    bne $t1, $zero, 6f
     lui $t2, %hi(course)
    lh $t2, %lo(course)($t2)
    lui $t4, %hi(course_info)
    sll $t3, $t2, 3
    addu $t3, $t3, $t2
    sll $t3, $t3, 3
    addiu $t4, $t4, %lo(course_info)
    addu $v0, $t3, $t4
    lh $t6, 0x0($v0)
    lh $t5, 0x502($s0)
    nop
    bne $t5, $t6, 3f
     nop
    lw $t7, 0x2FC($s0)
    nop
    andi $t8, $t7, 0x40
    bne $t8, $zero, 3f
     nop
    lw $a0, 0x1C($s0)
    lw $a1, 0x24($s0)
    lw $a2, 0x40($v0)
    lw $a3, 0x44($v0)
    jal DirectionBetween
     nop
    lh $t9, 0x2EC($s0)
    nop
    subu $v1, $v0, $t9
    addiu $v1, $v1, 0x400
    andi $t0, $v1, 0xFFF
    sll $t1, $t0, 16
    sra $t2, $t1, 16
    slti $at, $t2, 0x800
    beq $at, $zero, 2f
     nop
    lw $v0, 0x2FC($s0)
    li $at, -0x401
    andi $t3, $v0, 0x400
    beq $t3, $zero, 6f
     and $t4, $v0, $at
    lb $t5, 0x93($s0)
    li $t6, 0x6
    subu $t7, $t6, $t5
    sw $t4, 0x2FC($s0)
    b 6f
     sb $t7, 0x93($s0)
2:
    lw $v0, 0x2FC($s0)
    li $t1, 0x6
    andi $t8, $v0, 0x400
    bne $t8, $zero, 6f
     ori $t9, $v0, 0x400
    lb $t0, 0x93($s0)
    sw $t9, 0x2FC($s0)
    subu $t2, $t1, $t0
    b 6f
     sb $t2, 0x93($s0)
3:
    lw $v1, 0x254($s0)
    nop
    slti $at, $v1, -0x8000
    beq $at, $zero, 5f
     ori $at, $zero, 0x8001
    lw $v0, 0x2FC($s0)
    li $at, -0x401
    andi $t3, $v0, 0x400
    beq $t3, $zero, 4f
     and $t4, $v0, $at
    lb $t6, 0x93($s0)
    li $t5, 0x6
    subu $t7, $t5, $t6
    lw $v1, 0x254($s0)
    sw $t4, 0x2FC($s0)
    sb $t7, 0x93($s0)
4:
    ori $at, $zero, 0x8001
5:
    slt $at, $v1, $at
    bne $at, $zero, 6f
     nop
    lw $v0, 0x2FC($s0)
    li $t0, 0x6
    andi $t8, $v0, 0x400
    bne $t8, $zero, 6f
     ori $t9, $v0, 0x400
    lb $t1, 0x93($s0)
    sw $t9, 0x2FC($s0)
    subu $t2, $t0, $t1
    sb $t2, 0x93($s0)
6:
    lb $v0, 0x93($s0)
    nop
    beq $v0, $zero, 7f
     addiu $t3, $v0, -0x1
    sb $t3, 0x93($s0)
    lb $a1, 0x93($s0)
    move $a0, $s0
    jal RiderMotionStart
     addiu $a1, $a1, 0x8
    b 8f
     nop
7:
    lh $t4, 0x452($s0)
    li $at, 0x5
    beq $t4, $at, 8f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x5
8:
    jal RiderShotFire
     move $a0, $s0
    jal RiderMotionUpperOnce
     move $a0, $s0
    lw $v1, 0x60($s0)
    lui $at, 0x2                         # 0x00020000
    beq $v1, $zero, 10f
     move $a0, $s0
    slt $at, $v1, $at
    beq $at, $zero, 9f
     lui $at, 0xFFFE                      # 0xFFFE0000
    b 11f
     sw $zero, 0x60($s0)
    lui $at, 0xFFFE                      # 0xFFFE0000
9:
    addu $t5, $v1, $at
    b 11f
     sw $t5, 0x60($s0)
10:
    lh $t6, 0x302($s0)
    nop
    addiu $t7, $t6, 0x1
    sh $t7, 0x302($s0)
11:
    lbu $t8, 0x4($s0)
    nop
    bne $t8, $zero, 12f
     nop
    lw $t9, 0x84($s0)
    nop
    andi $t0, $t9, 0x8000
    bne $t0, $zero, 12f
     nop
    lw $t1, 0x2FC($s0)
    li $at, -0x11
    and $t2, $t1, $at
    sw $t2, 0x2FC($s0)
12:
    lw $a1, 0x254($s0)
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t3, 0x44($s0)
    lw $t4, 0x260($s0)
    lh $t6, 0x2DA($s0)
    subu $t5, $t3, $t4
    sw $t5, 0x44($s0)
    beq $t6, $zero, 13f
     move $a2, $zero
    lbu $t7, 0x2DC($s0)
    li $a2, -0x8000
    beq $t7, $zero, 13f
     nop
    ori $a2, $zero, 0x8000
13:
    lw $t8, 0x278($s0)
    lw $a3, 0x274($s0)
    sw $t8, 0x10($sp)
    lw $t9, 0x27C($s0)
    move $a0, $s0
    move $a1, $zero
    jal RiderPushAndFriction
     sw $t9, 0x14($sp)
    lw $t0, 0x1C($s0)
    lw $t1, 0x40($s0)
    lw $t3, 0x20($s0)
    lw $t4, 0x44($s0)
    lw $t6, 0x24($s0)
    lw $t7, 0x48($s0)
    addu $t2, $t0, $t1
    addu $t5, $t3, $t4
    addu $t8, $t6, $t7
    sw $t2, 0x1C($s0)
    sw $t5, 0x20($s0)
    sw $t8, 0x24($s0)
    jal TrickInputRead
     move $a0, $s0
    jal RiderBoardSound
     move $a0, $s0
    lb $t9, 0x517($s0)
    move $a0, $s0
    beq $t9, $zero, 14f
     lw $ra, 0x24($sp)
    jal RiderShout
     li $a1, 0x5
    lw $ra, 0x24($sp)
14:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8008E350 RiderJumpHoldAndSpring
# WHAT IT DOES: The second part of a jump: holding low, then springing off into
#   the trick the buttons made.
# HOW: The jump grows by 0x2000 a frame while the button is held, up to 0x46000.
#   Letting go pushes the rider ahead, more after a wait of 60 frames and in the
#   first frames of a race. TrickInputRead gives the trick: 0 a plain jump,
#   1 to 8 the plain tricks, 9 to 34 the special ones, which jump higher.
#   A jump too small has none. state becomes the trick's state, trick_kind its number
#   for the scoring.
# Entry: the rider. Exit: nothing.
# @table 800E1968 RiderJumpHoldAndSpring_table
.section .text.RiderJumpHoldAndSpring, "ax", @progbits
.globl RiderJumpHoldAndSpring
RiderJumpHoldAndSpring:
    addiu $sp, $sp, -0x30
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    sw $zero, 0x2C($sp)
    lbu $t6, 0x4($a0)
    move $s0, $a0
    bne $t6, $zero, 6f
     lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    lui $t9, %hi(course_info)
    sll $t8, $t7, 3
    addu $t8, $t8, $t7
    sll $t8, $t8, 3
    addiu $t9, $t9, %lo(course_info)
    addu $v0, $t8, $t9
    lh $t1, 0x0($v0)
    lh $t0, 0x502($a0)
    nop
    bne $t0, $t1, 2f
     nop
    lw $t2, 0x2FC($a0)
    nop
    andi $t3, $t2, 0x40
    bne $t3, $zero, 2f
     nop
    lw $a0, 0x1C($a0)
    lw $a1, 0x24($s0)
    lw $a2, 0x40($v0)
    lw $a3, 0x44($v0)
    jal DirectionBetween
     nop
    lh $t4, 0x2EC($s0)
    nop
    subu $v1, $v0, $t4
    addiu $v1, $v1, 0x400
    andi $t5, $v1, 0xFFF
    sll $t6, $t5, 16
    sra $t7, $t6, 16
    slti $at, $t7, 0x800
    beq $at, $zero, 1f
     nop
    lw $v0, 0x2FC($s0)
    li $at, -0x401
    andi $t8, $v0, 0x400
    beq $t8, $zero, 5f
     and $t9, $v0, $at
    lb $t0, 0x93($s0)
    li $t1, 0x6
    subu $t2, $t1, $t0
    sw $t9, 0x2FC($s0)
    b 5f
     sb $t2, 0x93($s0)
1:
    lw $v0, 0x2FC($s0)
    li $t6, 0x6
    andi $t3, $v0, 0x400
    bne $t3, $zero, 5f
     ori $t4, $v0, 0x400
    lb $t5, 0x93($s0)
    sw $t4, 0x2FC($s0)
    subu $t7, $t6, $t5
    b 5f
     sb $t7, 0x93($s0)
2:
    lw $v1, 0x254($s0)
    nop
    slti $at, $v1, -0x8000
    beq $at, $zero, 4f
     ori $at, $zero, 0x8001
    lw $v0, 0x2FC($s0)
    li $at, -0x401
    andi $t8, $v0, 0x400
    beq $t8, $zero, 3f
     and $t9, $v0, $at
    lb $t1, 0x93($s0)
    li $t0, 0x6
    subu $t2, $t0, $t1
    lw $v1, 0x254($s0)
    sw $t9, 0x2FC($s0)
    sb $t2, 0x93($s0)
3:
    ori $at, $zero, 0x8001
4:
    slt $at, $v1, $at
    bne $at, $zero, 5f
     nop
    lw $v0, 0x2FC($s0)
    li $t5, 0x6
    andi $t3, $v0, 0x400
    bne $t3, $zero, 5f
     ori $t4, $v0, 0x400
    lb $t6, 0x93($s0)
    sw $t4, 0x2FC($s0)
    subu $t7, $t5, $t6
    sb $t7, 0x93($s0)
5:
    lui $t8, %hi(opening_scene_on)
    lbu $t8, %lo(opening_scene_on)($t8)
    nop
    bne $t8, $zero, 6f
     nop
    lh $v0, 0x336($s0)
    nop
    slti $at, $v0, 0x5A
    beq $at, $zero, 6f
     addiu $t9, $v0, 0x1
    sh $t9, 0x336($s0)
6:
    lb $v0, 0x93($s0)
    move $a0, $s0
    beq $v0, $zero, 7f
     addiu $t0, $v0, -0x1
    sb $t0, 0x93($s0)
    lb $a1, 0x93($s0)
    jal RiderMotionStart
     addiu $a1, $a1, 0x8
    b 9f
     lw $v0, 0x2FC($s0)
7:
    lh $t1, 0x452($s0)
    li $at, 0x5
    beq $t1, $at, 8f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x5
8:
    lw $v0, 0x2FC($s0)
9:
    nop
    andi $t2, $v0, 0x10
    beq $t2, $zero, 12f
     nop
    lbu $t3, 0x4($s0)
    li $at, -0x11
    bne $t3, $zero, 10f
     nop
    lw $t4, 0x84($s0)
    li $at, -0x11
    andi $t5, $t4, 0x8000
    bne $t5, $zero, 11f
     and $t6, $v0, $at
    b 11f
     sw $t6, 0x2FC($s0)
10:
    lb $t8, 0x525($s0)
    and $t7, $v0, $at
    beq $t8, $zero, 11f
     sw $t7, 0x2FC($s0)
    lui $t9, 0x4                         # 0x00046000
    ori $t9, $t9, 0x6000
    sw $t9, 0x7C($s0)
11:
    lw $t0, 0x2FC($s0)
    lui $at, 0x4                         # 0x00046000
    andi $t1, $t0, 0x10
    beq $t1, $zero, 12f
     nop
    lw $v0, 0x7C($s0)
    ori $at, $at, 0x6000
    slt $at, $v0, $at
    beq $at, $zero, 12f
     addiu $t2, $v0, 0x2000
    sw $t2, 0x7C($s0)
12:
    jal RiderShotFire
     move $a0, $s0
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $t3, 0x44($s0)
    lw $t4, 0x260($s0)
    lh $t6, 0x2DA($s0)
    subu $t5, $t3, $t4
    sw $t5, 0x44($s0)
    beq $t6, $zero, 13f
     move $a2, $zero
    lbu $t7, 0x2DC($s0)
    li $a2, -0x8000
    beq $t7, $zero, 13f
     nop
    ori $a2, $zero, 0x8000
13:
    lw $v0, 0x2FC($s0)
    nop
    andi $t8, $v0, 0x10
    bne $t8, $zero, 17f
     andi $t9, $v0, 0x400
    beq $t9, $zero, 15f
     lui $t7, 0xFFFD                      # 0xFFFD0000
    lui $t0, 0x3                         # 0x00030000
    sw $t0, 0x2C($sp)
    lbu $t1, 0x519($s0)
    lui $v0, 0x5                         # 0x00050000
    beq $t1, $zero, 14f
     move $a0, $s0
    lui $a2, 0x10                        # 0x00100000
14:
    lh $t2, 0x336($s0)
    move $a1, $zero
    slti $at, $t2, 0x3C
    bne $at, $zero, 17f
     nop
    lw $t3, 0x310($s0)
    lw $t5, 0x314($s0)
    addu $t4, $t3, $v0
    addu $t6, $t5, $v0
    sw $t4, 0x310($s0)
    sw $t6, 0x314($s0)
    addu $a2, $a2, $v0
    jal RiderShout
     sw $a2, 0x28($sp)
    lw $a2, 0x28($sp)
    b 18f
     lw $t4, 0x278($s0)
15:
    sw $t7, 0x2C($sp)
    lbu $t8, 0x519($s0)
    move $a0, $s0
    beq $t8, $zero, 16f
     move $a1, $zero
    lui $a2, 0xFFF0                      # 0xFFF00000
16:
    lh $t9, 0x336($s0)
    nop
    slti $at, $t9, 0x3C
    bne $at, $zero, 17f
     nop
    lw $t0, 0x310($s0)
    lw $t2, 0x314($s0)
    lui $at, 0x5                         # 0x00050000
    addu $t1, $t0, $at
    addu $t3, $t2, $at
    lui $at, 0xFFFB                      # 0xFFFB0000
    sw $t1, 0x310($s0)
    sw $t3, 0x314($s0)
    addu $a2, $a2, $at
    jal RiderShout
     sw $a2, 0x28($sp)
    lw $a2, 0x28($sp)
    nop
17:
    lw $t4, 0x278($s0)
18:
    lw $a3, 0x274($s0)
    sw $t4, 0x10($sp)
    lw $t5, 0x27C($s0)
    lw $a1, 0x2C($sp)
    move $a0, $s0
    jal RiderPushAndFriction
     sw $t5, 0x14($sp)
    jal TrickInputRead
     move $a0, $s0
    lw $t6, 0x2FC($s0)
    move $v1, $v0
    andi $t7, $t6, 0x10
    bne $t7, $zero, 91f
     lui $at, 0x4                         # 0x00046000
    lw $t8, 0x7C($s0)
    ori $at, $at, 0x6000
    slt $at, $t8, $at
    beq $at, $zero, 19f
     lui $t9, 0x5                         # 0x00050000
    move $v1, $zero
19:
    slti $at, $v1, 0x9
    bne $at, $zero, 20f
     sll $t0, $v1, 2
    sw $t9, 0x7C($s0)
20:
    sltiu $at, $v1, 0x23
    beq $at, $zero, 89f
     sh $zero, 0x2A2($s0)
    lui $at, %hi(RiderJumpHoldAndSpring_table)
    addu $at, $at, $t0
    lw $t0, %lo(RiderJumpHoldAndSpring_table)($at)
    nop
    jr $t0
     nop
21:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 22f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     move $a1, $zero
22:
    lw $t4, 0x2FC($s0)
    li $t2, 0xD
    li $t3, 0x1
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
23:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 24f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     move $a1, $zero
24:
    lw $t9, 0x2FC($s0)
    li $t7, 0xF
    li $t8, 0x2
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
25:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 26f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     move $a1, $zero
26:
    lw $t4, 0x2FC($s0)
    li $t2, 0x10
    li $t3, 0x3
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
27:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 28f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     move $a1, $zero
28:
    lw $t9, 0x2FC($s0)
    li $t7, 0x11
    li $t8, 0x4
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
29:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 30f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
30:
    lw $t4, 0x2FC($s0)
    li $t2, 0x12
    li $t3, 0x5
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
31:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 32f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
32:
    lw $t9, 0x2FC($s0)
    li $t7, 0x13
    li $t8, 0x6
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
33:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 34f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
34:
    lw $t4, 0x2FC($s0)
    li $t2, 0x14
    li $t3, 0x7
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
35:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 36f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
36:
    lw $t9, 0x2FC($s0)
    li $t7, 0x15
    li $t8, 0x8
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
37:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 38f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
38:
    lw $t4, 0x2FC($s0)
    li $t2, 0x1F
    li $t3, 0xB
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
39:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 40f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
40:
    lw $t9, 0x2FC($s0)
    li $t7, 0x20
    li $t8, 0xB
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
41:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 42f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
42:
    lw $t4, 0x2FC($s0)
    li $t2, 0x21
    li $t3, 0xC
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
43:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 44f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
44:
    lw $t9, 0x2FC($s0)
    li $t7, 0x22
    li $t8, 0xD
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
45:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 46f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
46:
    lw $t4, 0x2FC($s0)
    li $t2, 0x23
    li $t3, 0xA
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
47:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 48f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
48:
    lw $t9, 0x2FC($s0)
    li $t7, 0x24
    li $t8, 0xC
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
49:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 50f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
50:
    lw $t4, 0x2FC($s0)
    li $t2, 0x25
    li $t3, 0xB
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
51:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 52f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
52:
    lw $t9, 0x2FC($s0)
    li $t7, 0x26
    li $t8, 0xD
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
53:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 54f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
54:
    lw $t4, 0x2FC($s0)
    li $t2, 0x27
    li $t3, 0xE
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
55:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 56f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
56:
    lw $t9, 0x2FC($s0)
    li $t7, 0x29
    li $t8, 0x9
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
57:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 58f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
58:
    lw $t4, 0x2FC($s0)
    li $t2, 0x2A
    li $t3, 0xA
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
59:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 60f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
60:
    lw $t9, 0x2FC($s0)
    li $t7, 0x2B
    li $t8, 0xC
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
61:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 62f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
62:
    lw $t4, 0x2FC($s0)
    li $t2, 0x2C
    li $t3, 0x9
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
63:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 64f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
64:
    lw $t9, 0x2FC($s0)
    li $t7, 0x2D
    li $t8, 0xA
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
65:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 66f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
66:
    lw $t4, 0x2FC($s0)
    li $t2, 0x2E
    li $t3, 0xE
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
67:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 68f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
68:
    lw $t9, 0x2FC($s0)
    li $t7, 0x2F
    li $t8, 0x9
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
69:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 70f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
70:
    lw $t4, 0x2FC($s0)
    li $t2, 0x30
    li $t3, 0xB
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
71:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 72f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
72:
    lw $t9, 0x2FC($s0)
    li $t7, 0x31
    li $t8, 0xD
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
73:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 74f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
74:
    lw $t4, 0x2FC($s0)
    li $t2, 0x32
    li $t3, 0x9
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
75:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 76f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
76:
    lw $t9, 0x2FC($s0)
    li $t7, 0x33
    li $t8, 0xA
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
77:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 78f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
78:
    lw $t4, 0x2FC($s0)
    li $t2, 0x34
    li $t3, 0xC
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
79:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 80f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
80:
    lw $t9, 0x2FC($s0)
    li $t7, 0x35
    li $t8, 0xA
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
81:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 82f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
82:
    lw $t4, 0x2FC($s0)
    li $t2, 0x36
    li $t3, 0xC
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
83:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 84f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
84:
    lw $t9, 0x2FC($s0)
    li $t7, 0x37
    li $t8, 0x9
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
85:
    lb $t1, 0x14($s0)
    li $a0, 0x17
    bne $t1, $zero, 86f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
86:
    lw $t4, 0x2FC($s0)
    li $t2, 0x38
    li $t3, 0xA
    ori $t5, $t4, 0x800
    sh $t2, 0x300($s0)
    sh $t3, 0x2A6($s0)
    b 90f
     sw $t5, 0x2FC($s0)
87:
    lb $t6, 0x14($s0)
    li $a0, 0x17
    bne $t6, $zero, 88f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s0
    jal RiderShout
     li $a1, 0x1
88:
    lw $t9, 0x2FC($s0)
    li $t7, 0x39
    li $t8, 0xD
    ori $t0, $t9, 0x800
    sh $t7, 0x300($s0)
    sh $t8, 0x2A6($s0)
    b 90f
     sw $t0, 0x2FC($s0)
89:
    li $t1, 0x1
    sh $t1, 0x300($s0)
    sh $zero, 0x2A6($s0)
90:
    lw $t2, 0x44($s0)
    lw $t3, 0x7C($s0)
    lw $t5, 0x20($s0)
    lw $t8, 0x2FC($s0)
    lui $at, 0x6                         # 0x00060000
    addu $t4, $t2, $t3
    addu $t6, $t5, $at
    ori $t9, $t8, 0x208
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    sw $t4, 0x44($s0)
    sw $t6, 0x20($s0)
    sw $t4, 0x74($s0)
    sw $t9, 0x2FC($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x4
    b 92f
     lw $t0, 0x1C($s0)
91:
    jal TrickInputRead
     move $a0, $s0
    lw $t0, 0x1C($s0)
92:
    lw $t1, 0x40($s0)
    lw $t3, 0x20($s0)
    lw $t4, 0x44($s0)
    lw $t6, 0x24($s0)
    lw $t7, 0x48($s0)
    addu $t2, $t0, $t1
    addu $t5, $t3, $t4
    addu $t8, $t6, $t7
    sw $t2, 0x1C($s0)
    sw $t5, 0x20($s0)
    sw $t8, 0x24($s0)
    jal RiderMotionUpperOnce
     move $a0, $s0
    jal RiderBoardSound
     move $a0, $s0
    lb $t9, 0x517($s0)
    move $a0, $s0
    beq $t9, $zero, 93f
     lw $ra, 0x24($sp)
    jal RiderShout
     li $a1, 0x5
    lw $ra, 0x24($sp)
93:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30
.section .rodata.RiderJumpHoldAndSpring_table, "a", @progbits
RiderJumpHoldAndSpring_table:
    .word 89b
    .word 21b
    .word 23b
    .word 25b
    .word 27b
    .word 29b
    .word 31b
    .word 33b
    .word 35b
    .word 37b
    .word 39b
    .word 41b
    .word 43b
    .word 45b
    .word 47b
    .word 49b
    .word 51b
    .word 53b
    .word 55b
    .word 57b
    .word 59b
    .word 61b
    .word 63b
    .word 65b
    .word 67b
    .word 69b
    .word 71b
    .word 73b
    .word 75b
    .word 77b
    .word 79b
    .word 81b
    .word 83b
    .word 85b
    .word 87b
