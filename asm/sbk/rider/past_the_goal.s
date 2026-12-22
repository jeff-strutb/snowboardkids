# A rider past the goal: he brakes, turns to the camera, and shows the joy or the
# disappointment his animations hold, one routine for each of the riders.

.set noreorder
.set noat
.set nomacro

# @routine 8009617C GoalStateStep
# WHAT IT DOES: State 0x1E of a rider: past the goal.
# HOW: Runs the step in state_step from the table goal_steps and lets width grow by
#   0x8000 a frame until it reaches 0xF0000.
# Entry: the rider. Exit: nothing.
.section .text.GoalStateStep, "ax", @progbits
.globl GoalStateStep
GoalStateStep:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lh $t6, 0x302($a0)
    lui $t9, %hi(goal_steps)
    sll $t7, $t6, 2
    addu $t9, $t9, $t7
    lw $t9, %lo(goal_steps)($t9)
    nop
    jalr $t9
     nop
    lw $a0, 0x18($sp)
    lui $at, 0xF                         # 0x000F0000
    lw $v0, 0x280($a0)
    nop
    slt $at, $v0, $at
    beq $at, $zero, 1f
     ori $at, $zero, 0x8000
    addu $t8, $v0, $at
    sw $t8, 0x280($a0)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800961DC GoalBrake
# WHAT IT DOES: Step 0 past the goal: the rider brakes to a stop with his
#   board turned across the way he slides.
# HOW: If ground_speed is over 0x20000 he takes the heading a quarter turn off his
#   speed that is nearer and turns there by 0x40 a frame, leaning into it; the lean's
#   sign picks animation 2 or 3. If not he just slows down. Once he stands on
#   the ground he goes on to the next step, but not when is_ghost is set.
# Entry: the rider. Exit: nothing.
.section .text.GoalBrake, "ax", @progbits
.globl GoalBrake
GoalBrake:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0x304($a0)
    move $s0, $a0
    bne $v0, $zero, 7f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    sh $zero, 0x308($a0)
    lhu $a0, 0x0($a0)
    jal CameraSetMode
     li $a1, 0x5
    lw $t7, 0x29C($s0)
    lui $at, 0x2                         # 0x00020001
    ori $at, $at, 0x1
    slt $at, $t7, $at
    bne $at, $zero, 6f
     move $a0, $s0
    li $t8, 0x1
    lw $a0, 0x40($s0)
    lw $a1, 0x48($s0)
    jal DirectionOfLine
     sh $t8, 0x306($s0)
    lw $a0, 0x2FC($s0)
    sh $v0, 0x31E($s0)
    andi $t9, $a0, 0x400
    beq $t9, $zero, 1f
     move $a0, $t9
    lh $t0, 0x31E($s0)
    lw $a0, 0x2FC($s0)
    addiu $t1, $t0, 0x800
    andi $t2, $a0, 0x400
    move $a0, $t2
    sh $t1, 0x31E($s0)
1:
    lh $t3, 0x31E($s0)
    lh $t4, 0x2EC($s0)
    li $t1, 0x1
    subu $v1, $t3, $t4
    andi $t5, $v1, 0x800
    sll $t6, $t5, 16
    sra $t7, $t6, 16
    slti $at, $t7, 0x800
    beq $at, $zero, 3f
     nop
    beq $a0, $zero, 2f
     sh $zero, 0x31C($s0)
    li $t8, 0x1
    sh $t8, 0x31C($s0)
2:
    lh $t9, 0x31E($s0)
    nop
    addiu $t0, $t9, -0x400
    b 5f
     sh $t0, 0x31E($s0)
3:
    beq $a0, $zero, 4f
     sh $t1, 0x31C($s0)
    sh $zero, 0x31C($s0)
4:
    lh $t2, 0x31E($s0)
    nop
    addiu $t3, $t2, 0x400
    sh $t3, 0x31E($s0)
5:
    b 7f
     sw $zero, 0x7C($s0)
6:
    sh $zero, 0x306($s0)
    jal RiderMotionStart
     li $a1, 0x1
7:
    lh $t4, 0x306($s0)
    move $a0, $s0
    beq $t4, $zero, 18f
     move $a1, $zero
    lh $v0, 0x2EC($s0)
    lh $t5, 0x31E($s0)
    move $a0, $s0
    subu $v1, $t5, $v0
    andi $t6, $v1, 0xFFF
    sll $t7, $t6, 16
    sra $t8, $t7, 16
    slti $at, $t8, 0x801
    bne $at, $zero, 8f
     move $v1, $t8
    addiu $v1, $t8, -0x1000
    sll $t9, $v1, 16
    sra $v1, $t9, 16
8:
    slti $at, $v1, 0x41
    bne $at, $zero, 9f
     li $t5, 0x3F
    li $v1, 0x40
9:
    slti $at, $v1, -0x40
    beq $at, $zero, 10f
     li $t4, -0x1F
    li $v1, -0x40
10:
    lh $t2, 0x31C($s0)
    addu $t1, $v0, $v1
    beq $t2, $zero, 11f
     sh $t1, 0x2EC($s0)
    li $t3, 0x1F
    b 12f
     sw $t3, 0x7C($s0)
11:
    sw $t4, 0x7C($s0)
12:
    lw $a1, 0x29C($s0)
    lh $a2, 0x7E($s0)
    jal RiderLeanIntoTurn
     sh $t5, 0x2F8($s0)
    lh $a0, 0x2FA($s0)
    nop
    subu $v1, $v0, $a0
    sll $t6, $v1, 16
    sra $v1, $t6, 16
    slti $at, $v1, 0x31
    bne $at, $zero, 13f
     slti $at, $v1, -0x30
    li $v1, 0x30
    slti $at, $v1, -0x30
13:
    beq $at, $zero, 14f
     addu $t8, $a0, $v1
    li $v1, -0x30
    addu $t8, $a0, $v1
14:
    sh $t8, 0x2FA($s0)
    lh $a0, 0x2FA($s0)
    nop
    bne $a0, $zero, 16f
     nop
    lh $t9, 0x452($s0)
    li $at, 0x1
    beq $t9, $at, 15f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1
15:
    jal RiderMotionUpperLoop
     move $a0, $s0
    b 19f
     lw $t0, 0x44($s0)
16:
    bltz $a0, 17f
     li $a1, 0x2
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x3
    lh $a2, 0x2FA($s0)
    move $a0, $s0
    li $a1, 0x3
    jal RiderMotionUpperBlend
     li $a3, 0x118
    b 19f
     lw $t0, 0x44($s0)
17:
    jal RiderMotionStart
     move $a0, $s0
    lh $a2, 0x2FA($s0)
    move $a0, $s0
    li $a1, 0x2
    li $a3, 0x118
    jal RiderMotionUpperBlend
     subu $a2, $zero, $a2
    b 19f
     lw $t0, 0x44($s0)
18:
    jal RiderLeanIntoTurn
     move $a2, $zero
    jal RiderMotionUpperLoop
     move $a0, $s0
    lw $t0, 0x44($s0)
19:
    lw $t1, 0x260($s0)
    li $t3, 0x6000
    subu $t2, $t0, $t1
    sw $t2, 0x44($s0)
    sw $t3, 0x10($sp)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x6000
    jal RiderPushAndFrictionPlain
     li $a3, 0x6000
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t8, 0x44($s0)
    lw $t0, 0x24($s0)
    lw $t1, 0x48($s0)
    addu $t6, $t4, $t5
    addu $t9, $t7, $t8
    addu $t2, $t0, $t1
    sw $t6, 0x1C($s0)
    sw $t9, 0x20($s0)
    sw $t2, 0x24($s0)
    jal RiderBoardSound
     move $a0, $s0
    lw $t3, 0x40($s0)
    nop
    bne $t3, $zero, 21f
     lw $ra, 0x24($sp)
    lw $t4, 0x48($s0)
    nop
    bne $t4, $zero, 21f
     lw $ra, 0x24($sp)
    lw $t5, 0x2FC($s0)
    nop
    andi $t6, $t5, 0x1
    bne $t6, $zero, 21f
     lw $ra, 0x24($sp)
    lb $t7, 0x14($s0)
    li $t0, 0x1E
    bne $t7, $zero, 20f
     li $at, 0x1
    lh $t8, 0x302($s0)
    lh $t1, 0x452($s0)
    addiu $t9, $t8, 0x1
    sh $t9, 0x302($s0)
    beq $t1, $at, 20f
     sw $t0, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1
20:
    lw $ra, 0x24($sp)
21:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8009652C GoalChooseMood
# WHAT IT DOES: Step 1 past the goal: chooses between joy and disappointment.
# HOW: In a race the first rider is glad and the others are not; elsewhere
#   result_kind says who won. state_timer is only waited for, never counted down
#   here; a set result_kind clears it.
# Entry: the rider. Exit: nothing; state_step becomes 2 for joy, 3 if not.
.section .text.GoalChooseMood, "ax", @progbits
.globl GoalChooseMood
GoalChooseMood:
    lui $v0, %hi(result_kind)
    addiu $v0, $v0, %lo(result_kind)
    lbu $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    beq $t6, $zero, 1f
     sw $ra, 0x14($sp)
    sw $zero, 0x7C($a0)
1:
    lw $t7, 0x7C($a0)
    move $a1, $zero
    bne $t7, $zero, 5f
     move $a2, $zero
    lui $t8, %hi(menu_mode)
    lbu $t8, %lo(menu_mode)($t8)
    nop
    bne $t8, $zero, 3f
     nop
    lb $t9, 0x509($a0)
    li $t0, 0x2
    bne $t9, $zero, 2f
     li $t1, 0x3
    sh $t0, 0x302($a0)
    b 5f
     sh $zero, 0x304($a0)
2:
    sh $t1, 0x302($a0)
    b 5f
     sh $zero, 0x304($a0)
3:
    lbu $t2, 0x0($v0)
    li $at, 0x1
    bne $t2, $at, 4f
     li $t4, 0x3
    li $t3, 0x2
    sh $t3, 0x302($a0)
    b 5f
     sh $zero, 0x304($a0)
4:
    sh $t4, 0x302($a0)
    sh $zero, 0x304($a0)
5:
    jal RiderLeanIntoTurn
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    jal RiderMotionUpperLoop
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800965E0 GoalJoy
# WHAT IT DOES: Step 2 past the goal: the rider is glad.
# HOW: Holds him in place and runs his character's routine from goal_joy_routines.
# Entry: the rider. Exit: nothing.
.section .text.GoalJoy, "ax", @progbits
.globl GoalJoy
GoalJoy:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    move $a1, $zero
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $a0, 0x18($sp)
    lui $t9, %hi(goal_joy_routines)
    lbu $t6, 0x10($a0)
    nop
    sll $t7, $t6, 2
    addu $t9, $t9, $t7
    lw $t9, %lo(goal_joy_routines)($t9)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80096630 GoalJoyFirst
# WHAT IT DOES: Character 0 is glad.
# HOW: Animation 0x23 once, then 0x24 again and again with a wait of 20 frames;
#   voice 6 the first time.
# Entry: the rider. Exit: nothing.
.section .text.GoalJoyFirst, "ax", @progbits
.globl GoalJoyFirst
GoalJoyFirst:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x304($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    sw $zero, 0x7C($a0)
    jal RiderMotionStart
     li $a1, 0x23
1:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 5f
     lw $ra, 0x1C($sp)
    lh $t7, 0x452($s0)
    li $at, 0x24
    bne $t7, $at, 2f
     nop
    lw $t8, 0x2FC($s0)
    lui $at, 0x800                       # 0x08000000
    or $t9, $t8, $at
    sw $t9, 0x2FC($s0)
2:
    lw $v0, 0x7C($s0)
    nop
    bne $v0, $zero, 4f
     addiu $t4, $v0, -0x1
    lh $t0, 0x304($s0)
    li $at, 0x1
    bne $t0, $at, 3f
     move $a0, $s0
    jal RiderShout
     li $a1, 0x6
    lh $t1, 0x304($s0)
    nop
    addiu $t2, $t1, 0x1
    sh $t2, 0x304($s0)
3:
    li $t3, 0x14
    sw $t3, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x24
    b 5f
     lw $ra, 0x1C($sp)
4:
    sw $t4, 0x7C($s0)
    lw $ra, 0x1C($sp)
5:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800966F4 GoalJoySecond
# WHAT IT DOES: Character 1 is glad.
# HOW: Animation 0x24 once, then 0x25 over and over; voice 6 the first time.
# Entry: the rider. Exit: nothing.
.section .text.GoalJoySecond, "ax", @progbits
.globl GoalJoySecond
GoalJoySecond:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x304($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    sw $zero, 0x7C($a0)
    jal RiderMotionStart
     li $a1, 0x24
1:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 5f
     lw $ra, 0x1C($sp)
    lh $t7, 0x452($s0)
    li $at, 0x25
    bne $t7, $at, 2f
     nop
    lw $t8, 0x2FC($s0)
    lui $at, 0x800                       # 0x08000000
    or $t9, $t8, $at
    sw $t9, 0x2FC($s0)
2:
    lw $v0, 0x7C($s0)
    nop
    bne $v0, $zero, 4f
     addiu $t3, $v0, -0x1
    lh $t0, 0x304($s0)
    li $at, 0x1
    bne $t0, $at, 3f
     move $a0, $s0
    jal RiderShout
     li $a1, 0x6
    lh $t1, 0x304($s0)
    nop
    addiu $t2, $t1, 0x1
    sh $t2, 0x304($s0)
3:
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x25
    b 5f
     lw $ra, 0x1C($sp)
4:
    sw $t3, 0x7C($s0)
    lw $ra, 0x1C($sp)
5:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800967B0 GoalJoyThird
# WHAT IT DOES: Character 2 is glad.
# HOW: Animation 0x23 once, then 0x24 again and again with a wait of 20 frames;
#   voice 6 the first time.
# Entry: the rider. Exit: nothing.
.section .text.GoalJoyThird, "ax", @progbits
.globl GoalJoyThird
GoalJoyThird:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x304($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    sw $zero, 0x7C($a0)
    jal RiderMotionStart
     li $a1, 0x23
1:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 5f
     lw $ra, 0x1C($sp)
    lh $t7, 0x452($s0)
    li $at, 0x24
    bne $t7, $at, 2f
     nop
    lw $t8, 0x2FC($s0)
    lui $at, 0x800                       # 0x08000000
    or $t9, $t8, $at
    sw $t9, 0x2FC($s0)
2:
    lw $v0, 0x7C($s0)
    nop
    bne $v0, $zero, 4f
     addiu $t4, $v0, -0x1
    lh $t0, 0x304($s0)
    li $at, 0x1
    bne $t0, $at, 3f
     move $a0, $s0
    jal RiderShout
     li $a1, 0x6
    lh $t1, 0x304($s0)
    nop
    addiu $t2, $t1, 0x1
    sh $t2, 0x304($s0)
3:
    li $t3, 0x14
    sw $t3, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x24
    b 5f
     lw $ra, 0x1C($sp)
4:
    sw $t4, 0x7C($s0)
    lw $ra, 0x1C($sp)
5:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80096874 GoalJoyFourth
# WHAT IT DOES: Character 3 is glad.
# HOW: Animation 0x24 once, then 0x25 over and over without a wait; voice 6
#   the first time.
# Entry: the rider. Exit: nothing.
.section .text.GoalJoyFourth, "ax", @progbits
.globl GoalJoyFourth
GoalJoyFourth:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x304($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    sw $zero, 0x7C($a0)
    jal RiderMotionStart
     li $a1, 0x24
1:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 5f
     lw $ra, 0x1C($sp)
    lh $t7, 0x452($s0)
    li $at, 0x25
    bne $t7, $at, 2f
     nop
    lw $t8, 0x2FC($s0)
    lui $at, 0x800                       # 0x08000000
    or $t9, $t8, $at
    sw $t9, 0x2FC($s0)
2:
    lw $v0, 0x7C($s0)
    nop
    bne $v0, $zero, 4f
     addiu $t3, $v0, -0x1
    lh $t0, 0x304($s0)
    li $at, 0x1
    bne $t0, $at, 3f
     move $a0, $s0
    jal RiderShout
     li $a1, 0x6
    lh $t1, 0x304($s0)
    nop
    addiu $t2, $t1, 0x1
    sh $t2, 0x304($s0)
3:
    sw $zero, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x25
    b 5f
     lw $ra, 0x1C($sp)
4:
    sw $t3, 0x7C($s0)
    lw $ra, 0x1C($sp)
5:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80096934 GoalJoyFifth
# WHAT IT DOES: Character 4 is glad.
# HOW: Animation 0x24 once, then 0x25 again and again with a wait of 50 frames;
#   voice 6 the first time.
# Entry: the rider. Exit: nothing.
.section .text.GoalJoyFifth, "ax", @progbits
.globl GoalJoyFifth
GoalJoyFifth:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x304($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    sw $zero, 0x7C($a0)
    jal RiderMotionStart
     li $a1, 0x24
1:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 5f
     lw $ra, 0x1C($sp)
    lh $t7, 0x452($s0)
    li $at, 0x25
    bne $t7, $at, 2f
     nop
    lw $t8, 0x2FC($s0)
    lui $at, 0x800                       # 0x08000000
    or $t9, $t8, $at
    sw $t9, 0x2FC($s0)
2:
    lw $v0, 0x7C($s0)
    nop
    bne $v0, $zero, 4f
     addiu $t4, $v0, -0x1
    lh $t0, 0x304($s0)
    li $at, 0x1
    bne $t0, $at, 3f
     move $a0, $s0
    jal RiderShout
     li $a1, 0x6
    lh $t1, 0x304($s0)
    nop
    addiu $t2, $t1, 0x1
    sh $t2, 0x304($s0)
3:
    li $t3, 0x32
    sw $t3, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x25
    b 5f
     lw $ra, 0x1C($sp)
4:
    sw $t4, 0x7C($s0)
    lw $ra, 0x1C($sp)
5:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800969F8 GoalJoySixth
# WHAT IT DOES: Character 5 is glad.
# HOW: Voice 6 once, and animation 0x23 again and again with a wait of 30
#   frames.
# Entry: the rider. Exit: nothing.
.section .text.GoalJoySixth, "ax", @progbits
.globl GoalJoySixth
GoalJoySixth:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x304($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    jal RiderShout
     li $a1, 0x6
    li $t7, 0x1E
    sw $t7, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x23
1:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 3f
     lui $at, 0x800                       # 0x08000000
    lw $t8, 0x2FC($s0)
    lw $v0, 0x7C($s0)
    or $t9, $t8, $at
    bne $v0, $zero, 2f
     sw $t9, 0x2FC($s0)
    li $t0, 0x1E
    sw $t0, 0x7C($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x23
    b 4f
     lw $ra, 0x1C($sp)
2:
    addiu $t1, $v0, -0x1
    sw $t1, 0x7C($s0)
3:
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80096A8C GoalGloom
# WHAT IT DOES: Step 3 past the goal: the rider is disappointed.
# HOW: Holds him in place and runs his character's routine from goal_gloom_routines.
# Entry: the rider. Exit: nothing.
.section .text.GoalGloom, "ax", @progbits
.globl GoalGloom
GoalGloom:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    move $a1, $zero
    jal RiderLeanIntoTurn
     move $a2, $zero
    lw $a0, 0x18($sp)
    lui $t9, %hi(goal_gloom_routines)
    lbu $t6, 0x10($a0)
    nop
    sll $t7, $t6, 2
    addu $t9, $t9, $t7
    lw $t9, %lo(goal_gloom_routines)($t9)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80096ADC GoalGloomFirst
# WHAT IT DOES: Character 0 is disappointed.
# HOW: Animation 0x25 once, then 0x26 again and again with a wait of 30 frames.
# Entry: the rider. Exit: nothing.
.section .text.GoalGloomFirst, "ax", @progbits
.globl GoalGloomFirst
GoalGloomFirst:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x304($a0)
    li $a1, 0x25
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    sw $zero, 0x7C($a0)
    jal RiderMotionStart
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    nop
1:
    jal RiderMotionOnce
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    beq $v0, $zero, 3f
     lw $ra, 0x14($sp)
    lw $v0, 0x7C($a0)
    lui $at, 0x800                       # 0x08000000
    bne $v0, $zero, 2f
     addiu $t0, $v0, -0x1
    lw $t7, 0x2FC($a0)
    li $t9, 0x1E
    or $t8, $t7, $at
    sw $t8, 0x2FC($a0)
    sw $t9, 0x7C($a0)
    jal RiderMotionStart
     li $a1, 0x26
    b 3f
     lw $ra, 0x14($sp)
2:
    sw $t0, 0x7C($a0)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80096B68 GoalGloomSecond
# WHAT IT DOES: Character 1 is disappointed.
# HOW: Animation 0x26 once, then 0x27 again and again with a wait of 30 frames.
# Entry: the rider. Exit: nothing.
.section .text.GoalGloomSecond, "ax", @progbits
.globl GoalGloomSecond
GoalGloomSecond:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x304($a0)
    li $a1, 0x26
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    sw $zero, 0x7C($a0)
    jal RiderMotionStart
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    nop
1:
    jal RiderMotionOnce
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    beq $v0, $zero, 3f
     lw $ra, 0x14($sp)
    lw $v0, 0x7C($a0)
    lui $at, 0x800                       # 0x08000000
    bne $v0, $zero, 2f
     addiu $t0, $v0, -0x1
    lw $t7, 0x2FC($a0)
    li $t9, 0x1E
    or $t8, $t7, $at
    sw $t8, 0x2FC($a0)
    sw $t9, 0x7C($a0)
    jal RiderMotionStart
     li $a1, 0x27
    b 3f
     lw $ra, 0x14($sp)
2:
    sw $t0, 0x7C($a0)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80096BF4 GoalGloomThird
# WHAT IT DOES: Character 2 is disappointed.
# HOW: Animation 0x25 once, then 0x26 over and over.
# Entry: the rider. Exit: nothing.
.section .text.GoalGloomThird, "ax", @progbits
.globl GoalGloomThird
GoalGloomThird:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x304($a0)
    li $a1, 0x25
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    sw $zero, 0x7C($a0)
    jal RiderMotionStart
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    nop
1:
    jal RiderMotionOnce
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    beq $v0, $zero, 3f
     lw $ra, 0x14($sp)
    lw $v0, 0x7C($a0)
    lui $at, 0x800                       # 0x08000000
    bne $v0, $zero, 2f
     addiu $t9, $v0, -0x1
    lw $t7, 0x2FC($a0)
    sw $zero, 0x7C($a0)
    or $t8, $t7, $at
    sw $t8, 0x2FC($a0)
    jal RiderMotionStart
     li $a1, 0x26
    b 3f
     lw $ra, 0x14($sp)
2:
    sw $t9, 0x7C($a0)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80096C7C GoalGloomFourth
# WHAT IT DOES: Character 3 is disappointed.
# HOW: Animation 0x26 once, then 0x27 over and over.
# Entry: the rider. Exit: nothing.
.section .text.GoalGloomFourth, "ax", @progbits
.globl GoalGloomFourth
GoalGloomFourth:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x304($a0)
    li $a1, 0x26
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    sw $zero, 0x7C($a0)
    jal RiderMotionStart
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    nop
1:
    jal RiderMotionOnce
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    beq $v0, $zero, 3f
     lw $ra, 0x14($sp)
    lw $v0, 0x7C($a0)
    lui $at, 0x800                       # 0x08000000
    bne $v0, $zero, 2f
     addiu $t9, $v0, -0x1
    lw $t7, 0x2FC($a0)
    sw $zero, 0x7C($a0)
    or $t8, $t7, $at
    sw $t8, 0x2FC($a0)
    jal RiderMotionStart
     li $a1, 0x27
    b 3f
     lw $ra, 0x14($sp)
2:
    sw $t9, 0x7C($a0)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80096D04 GoalGloomFifth
# WHAT IT DOES: Character 4 is disappointed.
# HOW: Animation 0x26 once, then 0x27 over and over.
# Entry: the rider. Exit: nothing.
.section .text.GoalGloomFifth, "ax", @progbits
.globl GoalGloomFifth
GoalGloomFifth:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x304($a0)
    li $a1, 0x26
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    sw $zero, 0x7C($a0)
    jal RiderMotionStart
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    nop
1:
    jal RiderMotionOnce
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    beq $v0, $zero, 3f
     lw $ra, 0x14($sp)
    lw $v0, 0x7C($a0)
    lui $at, 0x800                       # 0x08000000
    bne $v0, $zero, 2f
     addiu $t9, $v0, -0x1
    lw $t7, 0x2FC($a0)
    sw $zero, 0x7C($a0)
    or $t8, $t7, $at
    sw $t8, 0x2FC($a0)
    jal RiderMotionStart
     li $a1, 0x27
    b 3f
     lw $ra, 0x14($sp)
2:
    sw $t9, 0x7C($a0)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80096D8C GoalGloomSixth
# WHAT IT DOES: Character 5 is disappointed.
# HOW: Animation 0x24 once, then 0x25 and 0x26 in turn, with a wait of 30
#   frames after 0x25 begins.
# Entry: the rider. Exit: nothing.
.section .text.GoalGloomSixth, "ax", @progbits
.globl GoalGloomSixth
GoalGloomSixth:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x304($a0)
    li $a1, 0x24
    bne $v0, $zero, 1f
     addiu $t6, $v0, 0x1
    sh $t6, 0x304($a0)
    sw $zero, 0x7C($a0)
    jal RiderMotionStart
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    nop
1:
    jal RiderMotionOnce
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    beq $v0, $zero, 4f
     lw $ra, 0x14($sp)
    lw $v0, 0x7C($a0)
    nop
    bne $v0, $zero, 3f
     addiu $t1, $v0, -0x1
    lh $t7, 0x452($a0)
    li $at, 0x25
    bne $t7, $at, 2f
     li $t0, 0x1E
    sw $zero, 0x7C($a0)
    jal RiderMotionStart
     li $a1, 0x26
    b 4f
     lw $ra, 0x14($sp)
2:
    lw $t8, 0x2FC($a0)
    lui $at, 0x800                       # 0x08000000
    or $t9, $t8, $at
    sw $t9, 0x2FC($a0)
    sw $t0, 0x7C($a0)
    jal RiderMotionStart
     li $a1, 0x25
    b 4f
     lw $ra, 0x14($sp)
3:
    sw $t1, 0x7C($a0)
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
