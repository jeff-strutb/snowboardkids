# The motion viewer: a test screen that shows one rider and steps through its
# motions with the C buttons.

.set noreorder
.set noat
.set nomacro

# @routine 80078250 MotionViewerInit
# WHAT IT DOES: Puts the first rider at the origin with its first motion, ready
#   to be looked at. Nothing is known to reach it.
# HOW: Clears place, motion and speed, sets the height speed to -6.0 and loads
#   the model.
# Entry: nothing. Exit: nothing.
.section .text.MotionViewerInit, "ax", @progbits
.globl MotionViewerInit
MotionViewerInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a0, $zero
    jal CameraSetMode
     li $a1, 0x2
    lui $a0, %hi(riders)
    addiu $a0, $a0, %lo(riders)
    sh $zero, 0x2EE($a0)
    lh $v0, 0x2EE($a0)
    lui $t6, 0xFFFA                      # 0xFFFA0000
    sw $zero, 0x1C($a0)
    sw $zero, 0x20($a0)
    sw $zero, 0x24($a0)
    sh $zero, 0x452($a0)
    sw $t6, 0x64($a0)
    sw $zero, 0x58($a0)
    sh $zero, 0x300($a0)
    sh $zero, 0x0($a0)
    sh $v0, 0x2EC($a0)
    jal RiderJointsInit
     sh $v0, 0x2EA($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800782B4 MotionViewerTextDraw
# WHAT IT DOES: Writes the number of the motion being shown.
# HOW: A draw routine: one line of text at the top left.
# Entry: its word, unused. Exit: nothing.
.section .text.MotionViewerTextDraw, "ax", @progbits
.globl MotionViewerTextDraw
MotionViewerTextDraw:
    addiu $sp, $sp, -0x80
    lui $a2, %hi(riders+0x452)
    sw $ra, 0x14($sp)
    sw $a0, 0x80($sp)
    lh $a2, %lo(riders+0x452)($a2)
    lui $a1, %hi(D_800E1700)
    addiu $a1, $a1, %lo(D_800E1700)
    jal sprintf
     addiu $a0, $sp, 0x1C
    li $a0, 0x28
    li $a1, 0x28
    addiu $a2, $sp, 0x1C
    jal SmallLettersWrite
     li $a3, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x80
    jr $ra
     nop

# @routine 800782FC MotionViewerStep
# WHAT IT DOES: One frame of the motion viewer: starts the chosen motion or
#   takes the buttons, then draws the rider. Nothing is known to reach it.
# HOW: Z turns the mirror flag on and off, C up and C down choose the motion, C
#   left runs it while held, C right steps it once.
# Entry: nothing. Exit: nothing.
.section .text.MotionViewerStep, "ax", @progbits
.globl MotionViewerStep
MotionViewerStep:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    lui $s0, %hi(riders)
    addiu $s0, $s0, %lo(riders)
    lh $t6, 0x300($s0)
    sw $ra, 0x1C($sp)
    bne $t6, $zero, 1f
     lui $v1, %hi(buttons_pressed)
    li $t7, 0x1
    lh $a1, 0x452($s0)
    sh $t7, 0x300($s0)
    jal RiderMotionStart
     move $a0, $s0
    jal RiderMotionLoop
     move $a0, $s0
    b 7f
     nop
1:
    lw $v1, %lo(buttons_pressed)($v1)
    lui $t6, %hi(buttons_held)
    andi $t8, $v1, 0x2000
    beq $t8, $zero, 3f
     andi $t1, $v1, 0x8
    lw $t9, 0x2FC($s0)
    li $t0, 0x400
    beq $t9, $zero, 2f
     nop
    b 3f
     sw $zero, 0x2FC($s0)
2:
    sw $t0, 0x2FC($s0)
3:
    beq $t1, $zero, 4f
     andi $t3, $v1, 0x4
    lh $v0, 0x452($s0)
    nop
    beq $v0, $zero, 4f
     addiu $t2, $v0, -0x1
    sh $t2, 0x452($s0)
    sh $zero, 0x300($s0)
4:
    beq $t3, $zero, 5f
     nop
    lh $t4, 0x452($s0)
    sh $zero, 0x300($s0)
    addiu $t5, $t4, 0x1
    sh $t5, 0x452($s0)
5:
    lw $t6, %lo(buttons_held)($t6)
    nop
    andi $t7, $t6, 0x2
    beq $t7, $zero, 6f
     andi $t8, $v1, 0x1
    jal RiderMotionLoop
     move $a0, $s0
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    nop
    andi $t8, $v1, 0x1
6:
    beq $t8, $zero, 7f
     nop
    jal RiderMotionLoop
     move $a0, $s0
7:
    lui $a0, %hi(scene_draw_lists)
    lui $a1, %hi(RiderDraw)
    addiu $a1, $a1, %lo(RiderDraw)
    addiu $a0, $a0, %lo(scene_draw_lists)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(MotionViewerTextDraw)
    addiu $a1, $a1, %lo(MotionViewerTextDraw)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
