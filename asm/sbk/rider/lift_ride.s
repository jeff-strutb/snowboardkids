# The lift at the foot of the course: a rider who reaches it slides to its
# gate, jumps off to its side, is carried off by the seat, and is set down at
# the start for the next lap.

.set noreorder
.set noat
.set nomacro

# @routine 80095300 LiftStateStep
# WHAT IT DOES: State 7 of a rider: the lift.
# HOW: Runs the step in state_step from the table lift_steps.
# Entry: the rider. Exit: nothing.
.section .text.LiftStateStep, "ax", @progbits
.globl LiftStateStep
LiftStateStep:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x302($a0)
    lui $t9, %hi(lift_steps)
    sll $t7, $t6, 2
    addu $t9, $t9, $t7
    lw $t9, %lo(lift_steps)($t9)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80095338 LiftDrawToGate
# WHAT IT DOES: Step 0 of the lift: the rider is drawn to the gate and turned
#   to the lift in 20 frames.
# HOW: Each frame a tenth of what is left in place and heading is made up;
#   at the end the place is set exactly.
# Entry: the rider. Exit: nothing; sets 4 in scene_signal.
.section .text.LiftDrawToGate, "ax", @progbits
.globl LiftDrawToGate
LiftDrawToGate:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x304($a0)
    move $s0, $a0
    bne $v0, $zero, 2f
     addiu $t6, $v0, 0x1
    li $t7, 0x14
    li $t8, 0xA
    sh $t6, 0x304($a0)
    sw $t7, 0x7C($a0)
    sw $t8, 0x80($a0)
    lui $t9, %hi(course)
    lh $t9, %lo(course)($t9)
    lui $t2, %hi(course_info+0x16)
    sll $t1, $t9, 3
    addu $t1, $t1, $t9
    sll $t1, $t1, 3
    lw $t3, 0x2FC($a0)
    addu $t2, $t2, $t1
    lh $t2, %lo(course_info+0x16)($t2)
    andi $t4, $t3, 0x400
    beq $t4, $zero, 1f
     sh $t2, 0x2FA($a0)
    lh $t5, 0x2FA($a0)
    nop
    addiu $t6, $t5, 0x800
    sh $t6, 0x2FA($a0)
1:
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t7, 0x0($v0)
    move $a0, $s0
    ori $t8, $t7, 0x4
    sw $t8, 0x0($v0)
    jal RiderMotionStart
     li $a1, 0x1
2:
    jal RiderMotionLoop
     move $a0, $s0
    lh $t9, 0x2FA($s0)
    lh $t1, 0x2EC($s0)
    move $a0, $s0
    subu $v0, $t9, $t1
    andi $t2, $v0, 0xFFF
    sll $t3, $t2, 16
    sra $t4, $t3, 16
    slti $at, $t4, 0x801
    bne $at, $zero, 3f
     move $v0, $t4
    addiu $v0, $t4, -0x1000
    sll $t5, $v0, 16
    sra $v0, $t5, 16
3:
    lui $a1, 0x1                         # 0x00010000
    move $a2, $zero
    jal RiderLeanIntoTurn
     sh $v0, 0x26($sp)
    lw $a1, 0x80($s0)
    lh $v0, 0x26($sp)
    beq $a1, $zero, 10f
     nop
    div $zero, $v0, $a1
    lh $t9, 0x2EC($s0)
    lui $a3, %hi(course)
    addiu $a3, $a3, %lo(course)
    li $t0, 0x48
    lui $a2, %hi(course_info)
    addiu $a2, $a2, %lo(course_info)
    bne $a1, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $a1, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 5f
     nop
    break 6
5:
    lw $v1, 0x1C($s0)
    lw $a0, 0x24($s0)
    mflo $v0
    sll $t7, $v0, 16
    sra $t8, $t7, 16
    addu $t1, $t9, $t8
    sh $t1, 0x2EC($s0)
    lh $t2, 0x0($a3)
    move $v0, $t8
    multu $t2, $t0
    mflo $t3
    addu $t4, $a2, $t3
    lw $t5, 0x18($t4)
    nop
    subu $t6, $t5, $v1
    div $zero, $t6, $a1
    bne $a1, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $a1, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 7f
     nop
    break 6
7:
    mflo $t7
    addu $t8, $v1, $t7
    sw $t8, 0x1C($s0)
    lh $t9, 0x0($a3)
    nop
    multu $t9, $t0
    mflo $t1
    addu $t2, $a2, $t1
    lw $t3, 0x1C($t2)
    nop
    subu $t4, $t3, $a0
    div $zero, $t4, $a1
    bne $a1, $zero, 8f
     nop
    break 7
8:
    li $at, -0x1
    bne $a1, $at, 9f
     lui $at, 0x8000                      # 0x80000000
    bne $t4, $at, 9f
     nop
    break 6
9:
    mflo $t5
    addu $t6, $a0, $t5
    sw $t6, 0x24($s0)
10:
    lw $t7, 0x7C($s0)
    lui $a2, %hi(course_info)
    lui $a3, %hi(course)
    addiu $t8, $t7, -0x1
    addiu $a3, $a3, %lo(course)
    addiu $a2, $a2, %lo(course_info)
    li $t0, 0x48
    bne $t8, $zero, 11f
     sw $t8, 0x7C($s0)
    lh $t1, 0x0($a3)
    lh $t9, 0x302($s0)
    multu $t1, $t0
    addiu $t1, $t9, 0x1
    move $a0, $s0
    li $a1, 0x5
    mflo $t2
    addu $t3, $a2, $t2
    lw $t4, 0x18($t3)
    nop
    sw $t4, 0x1C($s0)
    lh $t5, 0x0($a3)
    nop
    multu $t5, $t0
    mflo $t6
    addu $t7, $a2, $t6
    lw $t8, 0x1C($t7)
    sh $t1, 0x302($s0)
    sh $zero, 0x304($s0)
    sw $zero, 0x7C($s0)
    jal RiderMotionStart
     sw $t8, 0x24($s0)
    lhu $a0, 0x0($s0)
    jal CameraSetMode
     li $a1, 0x3
11:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800955C0 LiftCrouchAtGate
# WHAT IT DOES: Step 1 of the lift: the rider crouches at the gate.
# HOW: Waits for the animation, then sets heading and place exactly.
# Entry: the rider. Exit: nothing.
.section .text.LiftCrouchAtGate, "ax", @progbits
.globl LiftCrouchAtGate
LiftCrouchAtGate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal RiderMotionOnce
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    beq $v0, $zero, 1f
     lui $v1, %hi(course)
    lh $t6, 0x302($a0)
    lh $t8, 0x2FA($a0)
    addiu $t7, $t6, 0x1
    addiu $v1, $v1, %lo(course)
    sh $t7, 0x302($a0)
    sh $zero, 0x304($a0)
    sh $t8, 0x2EC($a0)
    lh $t9, 0x0($v1)
    li $a1, 0x48
    multu $t9, $a1
    lui $v0, %hi(course_info)
    addiu $v0, $v0, %lo(course_info)
    mflo $t0
    addu $t1, $v0, $t0
    lw $t2, 0x18($t1)
    nop
    sw $t2, 0x1C($a0)
    lh $t3, 0x0($v1)
    nop
    multu $t3, $a1
    mflo $t4
    addu $t5, $v0, $t4
    lw $t6, 0x1C($t5)
    nop
    sw $t6, 0x24($a0)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80095650 LiftJumpAside
# WHAT IT DOES: Step 2 of the lift: the rider jumps sideways off the gate, which
#   is free for the next then, and the seat that carries him is called.
# HOW: Moves 0x20000 to his side twice a frame for 30 frames, up from a
#   speed of 0x30000. Which side depends on the way he rides.
# Entry: the rider. Exit: nothing.
.section .text.LiftJumpAside, "ax", @progbits
.globl LiftJumpAside
LiftJumpAside:
    addiu $sp, $sp, -0x60
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x304($a0)
    move $s0, $a0
    bne $v0, $zero, 2f
     addiu $t6, $v0, 0x1
    lui $t7, 0x3                         # 0x00030000
    li $t8, 0x1E
    sh $t6, 0x304($a0)
    sw $t7, 0x44($a0)
    sw $t8, 0x7C($a0)
    jal RiderMotionStart
     li $a1, 0x4
    lw $t9, 0x2FC($s0)
    lui $t1, 0x2                         # 0x00020000
    andi $t0, $t9, 0x400
    beq $t0, $zero, 1f
     lui $t2, 0xFFFE                      # 0xFFFE0000
    b 2f
     sw $t1, 0x80($s0)
1:
    sw $t2, 0x80($s0)
2:
    lh $a1, 0x2EC($s0)
    jal TurnY
     addiu $a0, $sp, 0x28
    sw $zero, 0x54($sp)
    sw $zero, 0x58($sp)
    lw $t3, 0x80($s0)
    addiu $a0, $sp, 0x28
    addiu $a1, $sp, 0x54
    addiu $a2, $sp, 0x48
    jal TurnPoint
     sw $t3, 0x5C($sp)
    lw $t4, 0x1C($s0)
    lw $t5, 0x48($sp)
    lw $t7, 0x24($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x1C($s0)
    lw $t8, 0x50($sp)
    lh $a1, 0x2EC($s0)
    addu $t9, $t7, $t8
    sw $t9, 0x24($s0)
    jal TurnY
     addiu $a0, $sp, 0x28
    sw $zero, 0x54($sp)
    sw $zero, 0x58($sp)
    lw $t0, 0x80($s0)
    addiu $a0, $sp, 0x28
    addiu $a1, $sp, 0x54
    addiu $a2, $sp, 0x48
    jal TurnPoint
     sw $t0, 0x5C($sp)
    lw $t1, 0x1C($s0)
    lw $t2, 0x48($sp)
    lw $t7, 0x44($s0)
    addu $t3, $t1, $t2
    sw $t3, 0x1C($s0)
    lw $t5, 0x50($sp)
    lw $t4, 0x24($s0)
    lw $t9, 0x20($s0)
    addiu $t8, $t7, -0x7000
    addu $t6, $t4, $t5
    addu $t0, $t9, $t8
    sw $t6, 0x24($s0)
    sw $t8, 0x44($s0)
    bgez $t8, 4f
     sw $t0, 0x20($s0)
    lw $t1, 0x2FC($s0)
    nop
    andi $t2, $t1, 0x1
    bne $t2, $zero, 4f
     nop
    lh $t3, 0x452($s0)
    li $at, 0x1
    beq $t3, $at, 3f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1
3:
    jal RiderMotionLoop
     move $a0, $s0
    jal RiderBoardSound
     move $a0, $s0
    b 5f
     lw $t4, 0x7C($s0)
4:
    jal RiderMotionOnce
     move $a0, $s0
    lw $t4, 0x7C($s0)
5:
    li $t9, 0x20
    addiu $t5, $t4, -0x1
    bne $t5, $zero, 6f
     sw $t5, 0x7C($s0)
    lh $t7, 0x302($s0)
    lui $a0, %hi(LiftSeatComingInit)
    addiu $t8, $t7, 0x1
    sh $t8, 0x302($s0)
    sh $zero, 0x304($s0)
    sw $t9, 0x7C($s0)
    addiu $a0, $a0, %lo(LiftSeatComingInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lw $t0, 0x2FC($s0)
    li $at, -0x21
    and $t1, $t0, $at
    sw $t1, 0x2FC($s0)
6:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 80095804 LiftGlideCurve
# WHAT IT DOES: Step 3 of the lift: the rider glides in a slowing curve
#   beside the gate.
# HOW: Twice a frame he turns by 0x10, loses 0x820 of speed and moves that
#   far, for 32 frames.
# Entry: the rider. Exit: nothing.
.section .text.LiftGlideCurve, "ax", @progbits
.globl LiftGlideCurve
LiftGlideCurve:
    addiu $sp, $sp, -0x60
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x2EC($a0)
    lw $v0, 0x80($a0)
    addiu $t7, $t6, 0x10
    move $s0, $a0
    blez $v0, 1f
     sh $t7, 0x2EC($a0)
    addiu $t8, $v0, -0x820
    b 2f
     sw $t8, 0x80($a0)
1:
    addiu $t9, $v0, 0x820
    sw $t9, 0x80($s0)
2:
    lh $a1, 0x2EC($s0)
    jal TurnY
     addiu $a0, $sp, 0x28
    sw $zero, 0x54($sp)
    sw $zero, 0x58($sp)
    lw $t0, 0x80($s0)
    addiu $a0, $sp, 0x28
    addiu $a1, $sp, 0x54
    addiu $a2, $sp, 0x48
    jal TurnPoint
     sw $t0, 0x5C($sp)
    lw $t1, 0x1C($s0)
    lw $t2, 0x48($sp)
    lw $t4, 0x24($s0)
    addu $t3, $t1, $t2
    sw $t3, 0x1C($s0)
    lw $t5, 0x50($sp)
    lh $t7, 0x2EC($s0)
    lw $v0, 0x80($s0)
    addu $t6, $t4, $t5
    addiu $t8, $t7, 0x10
    sw $t6, 0x24($s0)
    blez $v0, 3f
     sh $t8, 0x2EC($s0)
    addiu $t9, $v0, -0x820
    b 4f
     sw $t9, 0x80($s0)
3:
    addiu $t0, $v0, 0x820
    sw $t0, 0x80($s0)
4:
    lh $a1, 0x2EC($s0)
    jal TurnY
     addiu $a0, $sp, 0x28
    sw $zero, 0x54($sp)
    sw $zero, 0x58($sp)
    lw $t1, 0x80($s0)
    addiu $a0, $sp, 0x28
    addiu $a1, $sp, 0x54
    addiu $a2, $sp, 0x48
    jal TurnPoint
     sw $t1, 0x5C($sp)
    lw $t2, 0x1C($s0)
    lw $t3, 0x48($sp)
    lw $t5, 0x24($s0)
    addu $t4, $t2, $t3
    sw $t4, 0x1C($s0)
    lw $t6, 0x50($sp)
    move $a0, $s0
    addu $t7, $t5, $t6
    jal RiderMotionOnce
     sw $t7, 0x24($s0)
    jal RiderBoardSound
     move $a0, $s0
    lw $t8, 0x7C($s0)
    nop
    addiu $t9, $t8, -0x1
    bne $t9, $zero, 5f
     sw $t9, 0x7C($s0)
    lh $t1, 0x302($s0)
    sh $zero, 0x304($s0)
    addiu $t2, $t1, 0x1
    sh $t2, 0x302($s0)
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 80095940 LiftGrabHold
# WHAT IT DOES: Step 4 of the lift: the rider sits down.
# HOW: Starts animation 0x1D and lets it run for 19 frames.
# Entry: the rider. Exit: nothing.
.section .text.LiftGrabHold, "ax", @progbits
.globl LiftGrabHold
LiftGrabHold:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x304($a0)
    li $a1, 0x1D
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    jal RiderMotionStart
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    li $t7, 0x13
    sw $t7, 0x7C($a0)
1:
    jal RiderMotionOnce
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    nop
    lw $t8, 0x7C($a0)
    nop
    addiu $t9, $t8, -0x1
    bne $t9, $zero, 2f
     sw $t9, 0x7C($a0)
    lh $t1, 0x302($a0)
    sh $zero, 0x304($a0)
    addiu $t2, $t1, 0x1
    sh $t2, 0x302($a0)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800959B4 LiftCarryLevel
# WHAT IT DOES: Step 5 of the lift: the seat takes the rider along on the
#   level.
# HOW: Moves 0x40000 along his heading for 19 frames, backwards if he rides
#   backwards.
# Entry: the rider. Exit: nothing.
.section .text.LiftCarryLevel, "ax", @progbits
.globl LiftCarryLevel
LiftCarryLevel:
    addiu $sp, $sp, -0x58
    sw $ra, 0x14($sp)
    lh $v0, 0x304($a0)
    move $a3, $a0
    bne $v0, $zero, 2f
     addiu $t6, $v0, 0x1
    lw $t8, 0x2FC($a0)
    li $t7, 0x13
    andi $t9, $t8, 0x400
    sh $t6, 0x304($a0)
    beq $t9, $zero, 1f
     sw $t7, 0x7C($a0)
    lui $t0, 0x4                         # 0x00040000
    b 2f
     sw $t0, 0x80($a0)
1:
    lui $t1, 0xFFFC                      # 0xFFFC0000
    sw $t1, 0x80($a3)
2:
    lh $a1, 0x2EC($a3)
    sw $a3, 0x58($sp)
    jal TurnY
     addiu $a0, $sp, 0x20
    lw $a3, 0x58($sp)
    sw $zero, 0x4C($sp)
    sw $zero, 0x50($sp)
    lw $t2, 0x80($a3)
    addiu $a0, $sp, 0x20
    addiu $a1, $sp, 0x4C
    addiu $a2, $sp, 0x40
    jal TurnPoint
     sw $t2, 0x54($sp)
    lw $a3, 0x58($sp)
    lw $t4, 0x40($sp)
    lw $t3, 0x1C($a3)
    lw $t6, 0x24($a3)
    addu $t5, $t3, $t4
    sw $t5, 0x1C($a3)
    lw $t7, 0x48($sp)
    lw $t9, 0x7C($a3)
    addu $t8, $t6, $t7
    addiu $t0, $t9, -0x1
    sw $t8, 0x24($a3)
    bne $t0, $zero, 3f
     sw $t0, 0x7C($a3)
    lh $t2, 0x302($a3)
    sh $zero, 0x304($a3)
    addiu $t3, $t2, 0x1
    sh $t3, 0x302($a3)
3:
    jal RiderMotionOnce
     move $a0, $a3
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x58
    jr $ra
     nop

# @routine 80095A88 LiftCarryUp
# WHAT IT DOES: Step 6 of the lift: the seat climbs, faster and faster, and
#   the screen goes dark.
# HOW: The speed grows by 0x2000 a frame to 0xA0000, along a line 0x100 up
#   from the level. In the last 60 of 100 frames the dark is asked for.
# Entry: the rider. Exit: nothing; View.shown is 2 from then on.
.section .text.LiftCarryUp, "ax", @progbits
.globl LiftCarryUp
LiftCarryUp:
    addiu $sp, $sp, -0x60
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x304($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    li $t7, 0x64
    sh $t6, 0x304($a0)
    sw $t7, 0x7C($a0)
1:
    lw $v0, 0x80($s0)
    lui $at, 0xFFF6                      # 0xFFF60001
    blez $v0, 3f
     ori $at, $at, 0x1
    lui $at, 0xA                         # 0x000A0000
    slt $at, $v0, $at
    beq $at, $zero, 2f
     addiu $a0, $sp, 0x28
    addiu $t8, $v0, 0x2000
    sw $t8, 0x80($s0)
2:
    lh $a2, 0x2EC($s0)
    jal TurnXY
     li $a1, -0x100
    b 5f
     sw $zero, 0x54($sp)
3:
    slt $at, $v0, $at
    bne $at, $zero, 4f
     addiu $a0, $sp, 0x28
    addiu $t9, $v0, -0x2000
    sw $t9, 0x80($s0)
4:
    lh $a2, 0x2EC($s0)
    jal TurnXY
     li $a1, 0x100
    sw $zero, 0x54($sp)
5:
    sw $zero, 0x58($sp)
    lw $t0, 0x80($s0)
    addiu $a0, $sp, 0x28
    addiu $a1, $sp, 0x54
    addiu $a2, $sp, 0x48
    jal TurnPoint
     sw $t0, 0x5C($sp)
    lw $t1, 0x1C($s0)
    lw $t2, 0x48($sp)
    lw $t4, 0x20($s0)
    addu $t3, $t1, $t2
    sw $t3, 0x1C($s0)
    lw $t5, 0x4C($sp)
    lw $t0, 0x7C($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x20($s0)
    lw $t8, 0x50($sp)
    lw $t7, 0x24($s0)
    addiu $t1, $t0, -0x1
    addu $t9, $t7, $t8
    sw $t9, 0x24($s0)
    sw $t1, 0x7C($s0)
    bne $t1, $zero, 6f
     move $v0, $t1
    lh $t2, 0x302($s0)
    sh $zero, 0x304($s0)
    addiu $t3, $t2, 0x1
    sh $t3, 0x302($s0)
    move $v0, $t1
6:
    slti $at, $v0, 0x3C
    beq $at, $zero, 7f
     lui $t8, %hi(cameras)
    lhu $t6, 0x0($s0)
    lw $t4, 0x2FC($s0)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    lui $at, 0x8                         # 0x00080000
    subu $t7, $t7, $t6
    sll $t7, $t7, 4
    addiu $t8, $t8, %lo(cameras)
    or $t5, $t4, $at
    sw $t5, 0x2FC($s0)
    addu $v0, $t7, $t8
    lb $t9, 0xAC($v0)
    li $t0, 0x2
    beq $t9, $zero, 8f
     lw $ra, 0x1C($sp)
    sb $t0, 0xAC($v0)
7:
    lw $ra, 0x1C($sp)
8:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 80095BE4 LiftSetDown
# WHAT IT DOES: Step 7 of the lift: a new lap. The rider arrives above the
#   start and is let go.
# HOW: Once: a place beside and behind the start, in the start's own turn;
#   the lap is counted, the view is put on him and the sign for the last lap is
#   made if it is one. Then 40 frames of gliding to the start. When he is let go,
#   the rider in place 1, 2 or 3 is put one, two or four frames of his speed
#   further on.
# Entry: the rider. Exit: nothing; state is 1 at the end.
.section .text.LiftSetDown, "ax", @progbits
.globl LiftSetDown
LiftSetDown:
    addiu $sp, $sp, -0x60
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x304($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    lui $t9, %hi(course)
    lh $t9, %lo(course)($t9)
    lui $a1, %hi(course_info+0x14)
    sll $t1, $t9, 3
    addu $t1, $t1, $t9
    sll $t1, $t1, 3
    addu $a1, $a1, $t1
    lui $t7, 0xFFE0                      # 0xFFE00000
    lui $t8, 0x40                        # 0x00400000
    lh $a1, %lo(course_info+0x14)($a1)
    sw $t7, 0x54($sp)
    sw $zero, 0x58($sp)
    sw $t8, 0x5C($sp)
    jal TurnY
     addiu $a0, $sp, 0x28
    addiu $a3, $s0, 0x1C
    move $a2, $a3
    sw $a3, 0x24($sp)
    addiu $a0, $sp, 0x28
    jal TurnPoint
     addiu $a1, $sp, 0x54
    lui $v1, %hi(course)
    addiu $v1, $v1, %lo(course)
    lh $t3, 0x0($v1)
    li $t0, 0x48
    multu $t3, $t0
    lui $v0, %hi(course_info)
    addiu $v0, $v0, %lo(course_info)
    lw $t2, 0x1C($s0)
    lw $a3, 0x24($sp)
    lw $t8, 0x20($s0)
    lui $at, 0x8                         # 0x00080000
    mflo $t4
    addu $t5, $v0, $t4
    lw $t6, 0x8($t5)
    nop
    addu $t7, $t2, $t6
    sw $t7, 0x1C($s0)
    lh $t9, 0x0($v1)
    lw $t6, 0x24($s0)
    multu $t9, $t0
    lw $a1, 0x1C($s0)
    mflo $t1
    addu $t3, $v0, $t1
    lw $t4, 0xC($t3)
    nop
    addu $t5, $t8, $t4
    addu $t2, $t5, $at
    sw $t2, 0x20($s0)
    lh $t7, 0x0($v1)
    nop
    multu $t7, $t0
    mflo $t9
    addu $t1, $v0, $t9
    lw $t3, 0x10($t1)
    lb $t9, 0x508($s0)
    addu $t8, $t6, $t3
    sw $t8, 0x24($s0)
    lh $t4, 0x0($v1)
    addiu $t1, $t9, 0x1
    multu $t4, $t0
    lw $t4, 0x2FC($s0)
    li $t8, 0x28
    lw $a2, 0x24($s0)
    mflo $t5
    addu $t2, $v0, $t5
    lh $t7, 0x4($t2)
    sb $t1, 0x508($s0)
    sh $t7, 0x502($s0)
    lw $at, 0x0($a3)
    lh $a0, 0x502($s0)
    sw $at, 0x34($s0)
    lw $t3, 0x4($a3)
    nop
    sw $t3, 0x38($s0)
    lw $at, 0x8($a3)
    sw $t8, 0x7C($s0)
    sw $at, 0x3C($s0)
    lui $at, 0xFBFF                      # 0xFBFFFBFF
    ori $at, $at, 0xFBFF
    and $t5, $t4, $at
    sw $t5, 0x2FC($s0)
    lh $t2, 0x0($v1)
    nop
    multu $t2, $t0
    mflo $t7
    addu $t9, $v0, $t7
    lh $t1, 0x14($t9)
    jal SegmentAlongGet
     sh $t1, 0x2EC($s0)
    subu $t6, $zero, $v0
    lhu $a0, 0x0($s0)
    sw $t6, 0x504($s0)
    jal CameraSetMode
     li $a1, 0x1
    lhu $t8, 0x0($s0)
    li $v1, 0xB0
    multu $t8, $v1
    lui $v0, %hi(cameras)
    lw $t3, 0x1C($s0)
    addiu $v0, $v0, %lo(cameras)
    lui $a0, %hi(LiftSeatLeavingInit)
    addiu $a0, $a0, %lo(LiftSeatLeavingInit)
    move $a1, $zero
    li $a2, 0x64
    mflo $t4
    addu $t5, $v0, $t4
    sw $t3, 0x94($t5)
    lhu $t7, 0x0($s0)
    lw $t2, 0x20($s0)
    multu $t7, $v1
    mflo $t9
    addu $t1, $v0, $t9
    sw $t2, 0x98($t1)
    lhu $t8, 0x0($s0)
    lw $t6, 0x24($s0)
    multu $t8, $v1
    mflo $t4
    addu $t3, $v0, $t4
    jal ObjectMake
     sw $t6, 0x9C($t3)
    lui $t7, %hi(lap_count)
    lh $t7, %lo(lap_count)($t7)
    lb $t5, 0x508($s0)
    addiu $t9, $t7, -0x1
    slt $at, $t5, $t9
    bne $at, $zero, 1f
     lui $a0, %hi(LastLapSignInit)
    lhu $a3, 0x0($s0)
    addiu $a0, $a0, %lo(LastLapSignInit)
    move $a1, $zero
    jal ObjectMakeRawWithArg
     li $a2, 0x64
1:
    lw $t2, 0x2FC($s0)
    lui $at, 0xFFF7                      # 0xFFF7FFFF
    ori $at, $at, 0xFFFF
    and $t1, $t2, $at
    sw $t1, 0x2FC($s0)
    lui $t4, %hi(course)
    lh $t4, %lo(course)($t4)
    lui $a1, %hi(course_info+0x14)
    sll $t6, $t4, 3
    addu $t6, $t6, $t4
    sll $t6, $t6, 3
    addu $a1, $a1, $t6
    lui $t8, 0xFFFC                      # 0xFFFC0000
    lh $a1, %lo(course_info+0x14)($a1)
    sw $zero, 0x54($sp)
    sw $zero, 0x58($sp)
    sw $t8, 0x5C($sp)
    jal TurnY
     addiu $a0, $sp, 0x28
    addiu $a0, $sp, 0x28
    addiu $a1, $sp, 0x54
    jal TurnPoint
     addiu $a2, $sp, 0x48
    lw $t3, 0x1C($s0)
    lw $t7, 0x48($sp)
    lw $t9, 0x24($s0)
    addu $t5, $t3, $t7
    sw $t5, 0x1C($s0)
    lw $t2, 0x50($sp)
    lw $t8, 0x7C($s0)
    addu $t1, $t9, $t2
    addiu $t4, $t8, -0x1
    sw $t1, 0x24($s0)
    bne $t4, $zero, 5f
     sw $t4, 0x7C($s0)
    lb $v0, 0x509($s0)
    li $v1, 0x1
    sh $v1, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    bne $v1, $v0, 2f
     sw $zero, 0x2FC($s0)
    lw $t7, 0x40($s0)
    lw $t2, 0x48($s0)
    addu $t5, $t5, $t7
    addu $t1, $t1, $t2
    lb $v0, 0x509($s0)
    sw $t5, 0x1C($s0)
    sw $t1, 0x24($s0)
2:
    li $at, 0x2
    bne $v0, $at, 3f
     li $at, 0x3
    lw $t4, 0x40($s0)
    lw $t5, 0x48($s0)
    lw $t8, 0x1C($s0)
    lw $t7, 0x24($s0)
    sll $t6, $t4, 1
    sll $t9, $t5, 1
    addu $t3, $t8, $t6
    addu $t2, $t7, $t9
    lb $v0, 0x509($s0)
    sw $t3, 0x1C($s0)
    sw $t2, 0x24($s0)
    li $at, 0x3
3:
    bne $v0, $at, 4f
     nop
    lw $t4, 0x40($s0)
    lw $t5, 0x48($s0)
    lw $t1, 0x1C($s0)
    lw $t3, 0x24($s0)
    sll $t8, $t4, 2
    sll $t7, $t5, 2
    addu $t6, $t1, $t8
    addu $t9, $t3, $t7
    sw $t6, 0x1C($s0)
    sw $t9, 0x24($s0)
4:
    lhu $t2, 0x0($s0)
    lui $t1, %hi(cameras)
    sll $t4, $t2, 2
    subu $t4, $t4, $t2
    sll $t4, $t4, 2
    subu $t4, $t4, $t2
    sll $t4, $t4, 4
    addiu $t1, $t1, %lo(cameras)
    addu $v0, $t4, $t1
    lb $t8, 0xAC($v0)
    nop
    beq $t8, $zero, 6f
     lw $ra, 0x1C($sp)
    sb $v1, 0xAC($v0)
5:
    lw $ra, 0x1C($sp)
6:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 80095F90 LiftTake
# WHAT IT DOES: Tells whether a rider has reached the lift and may take it,
#   and if so takes it for him.
# HOW: Not if he has finished, if another rider of the race is at the
#   gate, or if he is more than 0x180000 from it on either axis.
#   Taking it sets his flags and hands him the count lift_turn_next, one less for the
#   next rider.
# Entry: the rider's number. Exit: 1 when he takes it, 0 if not.
.section .text.LiftTake, "ax", @progbits
.globl LiftTake
LiftTake:
    sw $a0, 0x0($sp)
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    sll $t8, $a0, 2
    subu $t8, $t8, $a0
    sll $t8, $t8, 5
    addu $t8, $t8, $a0
    sll $t8, $t8, 2
    subu $t8, $t8, $a0
    lui $t9, %hi(riders)
    addiu $t9, $t9, %lo(riders)
    sll $t8, $t8, 2
    addu $v0, $t8, $t9
    lw $v1, 0x2FC($v0)
    lui $t1, %hi(riders+0x13)
    andi $t0, $v1, 0x40
    beq $t0, $zero, 1f
     nop
    jr $ra
     move $v0, $zero
1:
    lb $t1, %lo(riders+0x13)($t1)
    lui $t5, %hi(riders+0x61F)
    beq $t1, $zero, 2f
     lui $t2, %hi(riders)
    lhu $t2, %lo(riders)($t2)
    lui $t3, %hi(riders+0x2FC)
    beq $a0, $t2, 2f
     nop
    lw $t3, %lo(riders+0x2FC)($t3)
    nop
    andi $t4, $t3, 0x20
    beq $t4, $zero, 2f
     nop
    jr $ra
     move $v0, $zero
2:
    lb $t5, %lo(riders+0x61F)($t5)
    lui $t6, %hi(riders+0x60C)
    beq $t5, $zero, 3f
     lui $t9, %hi(riders+0xC2B)
    lhu $t6, %lo(riders+0x60C)($t6)
    lui $t7, %hi(riders+0x908)
    beq $a0, $t6, 3f
     nop
    lw $t7, %lo(riders+0x908)($t7)
    nop
    andi $t8, $t7, 0x20
    beq $t8, $zero, 3f
     nop
    jr $ra
     move $v0, $zero
3:
    lb $t9, %lo(riders+0xC2B)($t9)
    lui $t0, %hi(riders+0xC18)
    beq $t9, $zero, 4f
     lui $t3, %hi(riders+0x1237)
    lhu $t0, %lo(riders+0xC18)($t0)
    lui $t1, %hi(riders+0xF14)
    beq $a0, $t0, 4f
     nop
    lw $t1, %lo(riders+0xF14)($t1)
    nop
    andi $t2, $t1, 0x20
    beq $t2, $zero, 4f
     nop
    jr $ra
     move $v0, $zero
4:
    lb $t3, %lo(riders+0x1237)($t3)
    lui $t4, %hi(riders+0x1224)
    beq $t3, $zero, 5f
     lui $t7, %hi(course)
    lhu $t4, %lo(riders+0x1224)($t4)
    lui $t5, %hi(riders+0x1520)
    beq $a0, $t4, 5f
     nop
    lw $t5, %lo(riders+0x1520)($t5)
    nop
    andi $t6, $t5, 0x20
    beq $t6, $zero, 5f
     nop
    jr $ra
     move $v0, $zero
5:
    lh $t7, %lo(course)($t7)
    lui $t9, %hi(course_info)
    sll $t8, $t7, 3
    addu $t8, $t8, $t7
    sll $t8, $t8, 3
    addiu $t9, $t9, %lo(course_info)
    addu $a1, $t8, $t9
    lw $t1, 0x18($a1)
    lw $t0, 0x1C($v0)
    lui $a2, 0x18                        # 0x00180001
    subu $a0, $t0, $t1
    bgez $a0, 6f
     ori $a2, $a2, 0x1
    subu $a0, $zero, $a0
6:
    slt $at, $a0, $a2
    bne $at, $zero, 7f
     nop
    jr $ra
     move $v0, $zero
7:
    lw $t2, 0x24($v0)
    lw $t3, 0x1C($a1)
    lui $a1, %hi(lift_turn_next)
    subu $a0, $t2, $t3
    bgez $a0, 8f
     addiu $a1, $a1, %lo(lift_turn_next)
    subu $a0, $zero, $a0
8:
    slt $at, $a0, $a2
    bne $at, $zero, 9f
     lui $at, 0x400                       # 0x04000000
    jr $ra
     move $v0, $zero
    lui $at, 0x400                       # 0x04001020
9:
    lh $a0, 0x0($a1)
    ori $at, $at, 0x1020
    or $t4, $v1, $at
    sw $t4, 0x2FC($v0)
    beq $a0, $zero, 10f
     sh $a0, 0x57C($v0)
    addiu $t5, $a0, -0x1
    sh $t5, 0x0($a1)
10:
    li $v0, 0x1
    jr $ra
     nop
