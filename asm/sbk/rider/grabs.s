# Grabbing the board in the air. A grab has four steps, kept in grab_step: wait
# for a button, reach and hold, let go, done. grab_kind and air_frames tell the
# scoring which grab it was and how late it came.

.set noreorder
.set noat
.set nomacro

# @routine 8008F1B4 GrabReset
# WHAT IT DOES: Makes a rider ready to grab.
# HOW: Clears the step, the button, the letting go, a spare and the clock.
# Entry: the rider. Exit: nothing.
.section .text.GrabReset, "ax", @progbits
.globl GrabReset
GrabReset:
    sh $zero, 0x308($a0)
    sh $zero, 0x30A($a0)
    sh $zero, 0x30C($a0)
    sh $zero, 0x30E($a0)
    jr $ra
     sh $zero, 0x2A0($a0)

# @routine 8008F1CC GrabStep
# WHAT IT DOES: Runs a rider's grab for a frame.
# HOW: Through a table by grab_step.
# Entry: the rider. Exit: nothing.
.section .text.GrabStep, "ax", @progbits
.globl GrabStep
GrabStep:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x308($a0)
    lui $t9, %hi(grab_steps)
    sll $t7, $t6, 2
    addu $t9, $t9, $t7
    lw $t9, %lo(grab_steps)($t9)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8008F204 GrabWaitForButton
# WHAT IT DOES: The first step of a grab: waits for a C button and starts the reach.
# HOW: Only for a person. Notes the button and the grab's number, one higher
#   within the first six frames of the jump. Right and left change places
#   for a rider that rides switched.
# Entry: the rider. Exit: nothing.
.section .text.GrabWaitForButton, "ax", @progbits
.globl GrabWaitForButton
GrabWaitForButton:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    lbu $t6, 0x4($a0)
    move $s0, $a0
    sh $zero, 0x30A($a0)
    sh $zero, 0x30C($a0)
    sh $zero, 0x2A2($a0)
    bne $t6, $zero, 14f
     sh $zero, 0x2A4($a0)
    lw $v0, 0x88($a0)
    li $v1, 0x1
    andi $t7, $v0, 0x1
    beq $t7, $zero, 1f
     li $t9, 0x2
    lw $v0, 0x88($a0)
    sh $v1, 0x30A($a0)
    sh $v1, 0x2A2($a0)
1:
    andi $t8, $v0, 0x2
    beq $t8, $zero, 2f
     li $t0, 0x3
    lw $v0, 0x88($s0)
    sh $t9, 0x30A($s0)
    sh $t0, 0x2A2($s0)
2:
    andi $t1, $v0, 0x8
    beq $t1, $zero, 3f
     li $t2, 0x8
    li $t3, 0x7
    lw $v0, 0x88($s0)
    sh $t2, 0x30A($s0)
    sh $t3, 0x2A2($s0)
3:
    andi $t4, $v0, 0x4
    beq $t4, $zero, 4f
     li $t5, 0x4
    li $t6, 0x5
    sh $t5, 0x30A($s0)
    sh $t6, 0x2A2($s0)
4:
    lh $t7, 0x30A($s0)
    nop
    beq $t7, $zero, 13f
     nop
    lh $t8, 0x2A0($s0)
    nop
    slti $at, $t8, 0x6
    beq $at, $zero, 5f
     nop
    lh $t9, 0x2A2($s0)
    nop
    addiu $t0, $t9, 0x1
    sh $t0, 0x2A2($s0)
5:
    lh $t1, 0x308($s0)
    lw $t3, 0x2FC($s0)
    addiu $t2, $t1, 0x1
    andi $t4, $t3, 0x400
    beq $t4, $zero, 7f
     sh $t2, 0x308($s0)
    lh $v0, 0x30A($s0)
    move $a0, $s0
    andi $t5, $v0, 0x1
    beq $t5, $zero, 6f
     andi $t6, $v0, 0x2
    jal RiderMotionStart
     li $a1, 0x17
    lh $v0, 0x30A($s0)
    nop
    andi $t6, $v0, 0x2
6:
    beq $t6, $zero, 9f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x15
    lh $v0, 0x30A($s0)
    b 10f
     andi $t9, $v0, 0x8
7:
    lh $v0, 0x30A($s0)
    move $a0, $s0
    andi $t7, $v0, 0x1
    beq $t7, $zero, 8f
     andi $t8, $v0, 0x2
    jal RiderMotionStart
     li $a1, 0x15
    lh $v0, 0x30A($s0)
    nop
    andi $t8, $v0, 0x2
8:
    beq $t8, $zero, 9f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x17
    lh $v0, 0x30A($s0)
    nop
9:
    andi $t9, $v0, 0x8
10:
    beq $t9, $zero, 11f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x19
    lh $v0, 0x30A($s0)
    nop
11:
    andi $t0, $v0, 0x4
    beq $t0, $zero, 12f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1B
12:
    lw $t1, 0x2FC($s0)
    nop
    ori $t2, $t1, 0x800
    sw $t2, 0x2FC($s0)
13:
    lh $t3, 0x2A0($s0)
    nop
    addiu $t4, $t3, 0x1
    sh $t4, 0x2A0($s0)
14:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8008F3C8 GrabReachAndHold
# WHAT IT DOES: The second step of a grab: reaches, holds while the button is
#   down, and starts to let go.
# HOW: Once the reach has played out, counts the frames held in grab_frames until the
#   button was seen up, then plays the animation back.
# Entry: the rider. Exit: nothing.
.section .text.GrabReachAndHold, "ax", @progbits
.globl GrabReachAndHold
GrabReachAndHold:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t7, 0x30A($a0)
    lw $t6, 0x84($a0)
    move $s0, $a0
    and $t8, $t6, $t7
    bne $t8, $zero, 1f
     li $t9, 0x1
    sh $t9, 0x30C($a0)
1:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 9f
     nop
    lh $t0, 0x30C($s0)
    nop
    beq $t0, $zero, 8f
     nop
    lh $t1, 0x308($s0)
    lw $t3, 0x2FC($s0)
    addiu $t2, $t1, 0x1
    andi $t4, $t3, 0x400
    beq $t4, $zero, 3f
     sh $t2, 0x308($s0)
    lh $v0, 0x30A($s0)
    move $a0, $s0
    andi $t5, $v0, 0x1
    beq $t5, $zero, 2f
     andi $t6, $v0, 0x2
    jal RiderMotionStart
     li $a1, 0x18
    lh $v0, 0x30A($s0)
    nop
    andi $t6, $v0, 0x2
2:
    beq $t6, $zero, 5f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x16
    lh $v0, 0x30A($s0)
    b 6f
     andi $t9, $v0, 0x8
3:
    lh $v0, 0x30A($s0)
    move $a0, $s0
    andi $t7, $v0, 0x1
    beq $t7, $zero, 4f
     andi $t8, $v0, 0x2
    jal RiderMotionStart
     li $a1, 0x16
    lh $v0, 0x30A($s0)
    nop
    andi $t8, $v0, 0x2
4:
    beq $t8, $zero, 5f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x18
    lh $v0, 0x30A($s0)
    nop
5:
    andi $t9, $v0, 0x8
6:
    beq $t9, $zero, 7f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1A
    lh $v0, 0x30A($s0)
    nop
7:
    andi $t0, $v0, 0x4
    beq $t0, $zero, 9f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1C
    b 10f
     lw $t3, 0x2FC($s0)
8:
    lh $t1, 0x2A4($s0)
    nop
    addiu $t2, $t1, 0x1
    sh $t2, 0x2A4($s0)
9:
    lw $t3, 0x2FC($s0)
10:
    nop
    ori $t4, $t3, 0x800
    sw $t4, 0x2FC($s0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8008F514 GrabLetGo
# WHAT IT DOES: The third step of a grab: letting go.
# HOW: Goes on when the animation has played out. Still a fall to land in.
# Entry: the rider. Exit: nothing.
.section .text.GrabLetGo, "ax", @progbits
.globl GrabLetGo
GrabLetGo:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal RiderMotionOnce
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    beq $v0, $zero, 1f
     nop
    lh $t6, 0x308($a0)
    nop
    addiu $t7, $t6, 0x1
    sh $t7, 0x308($a0)
1:
    lw $t8, 0x2FC($a0)
    nop
    ori $t9, $t8, 0x800
    sw $t9, 0x2FC($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8008F560 GrabDone
# WHAT IT DOES: The last step of a grab: nothing, one grab a jump.
# HOW: Returns.
# Entry: the rider. Exit: nothing.
.section .text.GrabDone, "ax", @progbits
.globl GrabDone
GrabDone:
    jr $ra
     sw $a0, 0x0($sp)
