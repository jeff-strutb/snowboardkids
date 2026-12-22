# A camera that goes round a point: from two angles, a distance and the point
# it makes the view's place and turn.

.set noreorder
.set noat
.set nomacro

# @routine 8003DDD0 OrbitViewPlace
# WHAT IT DOES: Sets the view on its circle round the point looked at.
# HOW: The turn is the two angles taken backwards. The distance, straight back,
#   is turned by the angles, and the point is taken from it.
# Entry: nothing; the view is view_now. Exit: the view's form.
.section .text.OrbitViewPlace, "ax", @progbits
.globl OrbitViewPlace
OrbitViewPlace:
    lui $v0, %hi(view_now)
    lw $v0, %lo(view_now)($v0)
    addiu $sp, $sp, -0x58
    sw $ra, 0x14($sp)
    lh $a2, 0x6($v0)
    lh $a1, 0x4($v0)
    subu $a2, $zero, $a2
    subu $a1, $zero, $a1
    sll $t6, $a1, 16
    sll $t8, $a2, 16
    sra $a2, $t8, 16
    sra $a1, $t6, 16
    jal TurnYX
     addiu $a0, $v0, 0x30
    lui $v0, %hi(view_now)
    lw $v0, %lo(view_now)($v0)
    sw $zero, 0x4C($sp)
    sw $zero, 0x50($sp)
    lw $t0, 0x24($v0)
    addiu $a0, $sp, 0x20
    subu $t1, $zero, $t0
    sw $t1, 0x54($sp)
    lh $a2, 0x6($v0)
    lh $a1, 0x4($v0)
    jal TurnXY
     nop
    addiu $a0, $sp, 0x20
    addiu $a1, $sp, 0x4C
    jal TurnPoint
     addiu $a2, $sp, 0x40
    lui $v1, %hi(view_now)
    addiu $v1, $v1, %lo(view_now)
    lw $v0, 0x0($v1)
    lw $t2, 0x40($sp)
    lw $t3, 0x18($v0)
    nop
    subu $t4, $t2, $t3
    sw $t4, 0x44($v0)
    lw $v0, 0x0($v1)
    lw $t5, 0x44($sp)
    lw $t6, 0x1C($v0)
    nop
    subu $t7, $t5, $t6
    sw $t7, 0x48($v0)
    lw $v0, 0x0($v1)
    lw $t8, 0x48($sp)
    lw $t9, 0x20($v0)
    nop
    subu $t0, $t8, $t9
    sw $t0, 0x4C($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x58
    jr $ra
     nop

# @routine 8003DEA8 OrbitViewRun
# WHAT IT DOES: The view's routine for each frame: goes round the point.
# HOW: Hands on to OrbitViewPlace.
# Entry: nothing. Exit: nothing.
.section .text.OrbitViewRun, "ax", @progbits
.globl OrbitViewRun
OrbitViewRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal OrbitViewPlace
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003DEC8 OrbitViewPlaceShifted
# WHAT IT DOES: Sets the view on its circle, shifted sideways and up.
# HOW: As OrbitViewPlace, but the camera stands off the axis by the first two
#   of orbit_view_shift.
# Entry: nothing; the view is view_now. Exit: the view's form.
.section .text.OrbitViewPlaceShifted, "ax", @progbits
.globl OrbitViewPlaceShifted
OrbitViewPlaceShifted:
    lui $v0, %hi(view_now)
    lw $v0, %lo(view_now)($v0)
    addiu $sp, $sp, -0x58
    sw $ra, 0x14($sp)
    lh $a2, 0x6($v0)
    lh $a1, 0x4($v0)
    subu $a2, $zero, $a2
    subu $a1, $zero, $a1
    sll $t6, $a1, 16
    sll $t8, $a2, 16
    sra $a2, $t8, 16
    sra $a1, $t6, 16
    jal TurnYX
     addiu $a0, $v0, 0x30
    lui $v1, %hi(orbit_view_shift)
    addiu $v1, $v1, %lo(orbit_view_shift)
    lw $t0, 0x0($v1)
    lw $t1, 0x4($v1)
    lui $v0, %hi(view_now)
    lw $v0, %lo(view_now)($v0)
    sw $t0, 0x4C($sp)
    sw $t1, 0x50($sp)
    lw $t2, 0x24($v0)
    addiu $a0, $sp, 0x20
    subu $t3, $zero, $t2
    sw $t3, 0x54($sp)
    lh $a2, 0x6($v0)
    lh $a1, 0x4($v0)
    jal TurnXY
     nop
    addiu $a0, $sp, 0x20
    addiu $a1, $sp, 0x4C
    jal TurnPoint
     addiu $a2, $sp, 0x40
    lui $v1, %hi(view_now)
    addiu $v1, $v1, %lo(view_now)
    lw $v0, 0x0($v1)
    lw $t4, 0x40($sp)
    lw $t5, 0x18($v0)
    nop
    subu $t6, $t4, $t5
    sw $t6, 0x44($v0)
    lw $v0, 0x0($v1)
    lw $t7, 0x44($sp)
    lw $t8, 0x1C($v0)
    nop
    subu $t9, $t7, $t8
    sw $t9, 0x48($v0)
    lw $v0, 0x0($v1)
    lw $t0, 0x48($sp)
    lw $t1, 0x20($v0)
    nop
    subu $t2, $t0, $t1
    sw $t2, 0x4C($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x58
    jr $ra
     nop

# @routine 8003DFB0 OrbitViewRunShifted
# WHAT IT DOES: The ending view's routine for each frame.
# HOW: Hands on to OrbitViewPlaceShifted.
# Entry: nothing. Exit: nothing.
.section .text.OrbitViewRunShifted, "ax", @progbits
.globl OrbitViewRunShifted
OrbitViewRunShifted:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal OrbitViewPlaceShifted
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
