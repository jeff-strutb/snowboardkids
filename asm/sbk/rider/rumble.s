# The shaking of a rider's controller.

.set noreorder
.set noat
.set nomacro

# @routine 800830C0 RiderRumbleStep
# WHAT IT DOES: Shakes a player's controller in the pattern he has coming.
# HOW: rumble_time is how long it goes on, rumble_pattern the pattern, rumble_at the place in it.
#   A pattern is 16 frames, pattern 2 only six.
# Entry: the rider; nothing is done for a computer rider or one with is_ghost set.
#   Exit: nothing.
.section .text.RiderRumbleStep, "ax", @progbits
.globl RiderRumbleStep
RiderRumbleStep:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $t6, 0x4($a0)
    move $a1, $a0
    bne $t6, $zero, 8f
     lw $ra, 0x14($sp)
    lb $t7, 0x14($a0)
    nop
    bne $t7, $zero, 8f
     lw $ra, 0x14($sp)
    lh $v1, 0x604($a0)
    li $at, 0x1
    bne $v1, $zero, 1f
     addiu $t8, $v1, -0x1
    b 7f
     sh $zero, 0x606($a0)
1:
    lb $v0, 0x608($a1)
    lui $a0, %hi(rumble_steady)
    sh $t8, 0x604($a1)
    bne $v0, $at, 2f
     addiu $a0, $a0, %lo(rumble_steady)
    lui $a0, %hi(rumble_slow_beat)
    addiu $a0, $a0, %lo(rumble_slow_beat)
2:
    li $v1, 0x2
    bne $v1, $v0, 3f
     li $at, 0x3
    lui $a0, %hi(rumble_double_beat)
    addiu $a0, $a0, %lo(rumble_double_beat)
3:
    bne $v0, $at, 4f
     nop
    lui $a0, %hi(rumble_fast_beat)
    addiu $a0, $a0, %lo(rumble_fast_beat)
4:
    bne $v1, $v0, 5f
     nop
    lh $t9, 0x606($a1)
    nop
    slti $at, $t9, 0x6
    bne $at, $zero, 5f
     nop
    sh $zero, 0x606($a1)
5:
    lh $v0, 0x606($a1)
    nop
    addu $t0, $v0, $a0
    lbu $t1, 0x0($t0)
    nop
    beq $t1, $zero, 6f
     addiu $t2, $v0, 0x1
    lhu $a0, 0x0($a1)
    jal RumbleAsk
     sw $a1, 0x18($sp)
    lw $a1, 0x18($sp)
    nop
    lh $v0, 0x606($a1)
    nop
    addiu $t2, $v0, 0x1
6:
    andi $t3, $t2, 0xF
    sh $t3, 0x606($a1)
7:
    lw $ra, 0x14($sp)
8:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
