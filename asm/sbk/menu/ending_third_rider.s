# The ending's third rider: everything the rider in model slot 2 does while the
# staff roll runs. It is one object that hands itself from routine to routine;
# each routine waits for a step of the scene, for its animation to end or for
# a place to be reached, and then names the next. The routines lie in the file
# last act first.

.set noreorder
.set noat
.set nomacro

# @routine 800373E0 EndThirdLastPose
# WHAT IT DOES: The last routine: holds the closing animation.
# HOW: Steps the animation and draws; no routine follows.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdLastPose, "ax", @progbits
.globl EndThirdLastPose
EndThirdLastPose:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003740C EndThirdWaitLastPose
# WHAT IT DOES: Waits for the call to the closing animation.
# HOW: Runs its animation and is drawn until the scene reaches step 0x41.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitLastPose, "ax", @progbits
.globl EndThirdWaitLastPose
EndThirdWaitLastPose:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x41
    bne $t6, $at, 1f
     move $a0, $s0
    lui $a1, %hi(EndThirdLastPose)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdLastPose)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x56
    li $t7, 0xC00
    sh $t7, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x2
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037484 EndThirdWaitBeforeLast
# WHAT IT DOES: Loops an animation until the one before the last is called.
# HOW: Runs its animation and is drawn until the scene reaches step 0x40.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitBeforeLast, "ax", @progbits
.globl EndThirdWaitBeforeLast
EndThirdWaitBeforeLast:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x40
    bne $t6, $at, 1f
     lui $a1, %hi(EndThirdWaitLastPose)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdWaitLastPose)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x68
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800374DC EndThirdRestAfterSet
# WHAT IT DOES: Rests after its set of four animations and lets the scene
#   go on.
# HOW: Counts 30 frames, then the next routine.
# Entry: the rider. Exit: the scene step 0x3F.
.section .text.EndThirdRestAfterSet, "ax", @progbits
.globl EndThirdRestAfterSet
EndThirdRestAfterSet:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $a2, 0x18($sp)
    li $at, 0x1E
    lhu $t6, 0x2A($a2)
    move $a0, $a2
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(EndThirdWaitBeforeLast)
    sh $zero, 0x2A($a2)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdWaitBeforeLast)
    li $t9, 0x3F
    lui $at, %hi(ending_step)
    sh $t9, %lo(ending_step)($at)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80037548 EndThirdSetLast
# WHAT IT DOES: Plays the last animation of a set of four.
# HOW: Steps the animation; when it has ended it gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdSetLast, "ax", @progbits
.globl EndThirdSetLast
EndThirdSetLast:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    sw $a0, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x2
    lw $t6, 0x18($sp)
    li $at, 0x1
    bne $t6, $at, 1f
     lui $a1, %hi(EndThirdRestAfterSet)
    lw $a0, 0x20($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdRestAfterSet)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x67
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 800375A0 EndThirdSetThird
# WHAT IT DOES: Plays the third animation of a set of four and holds it for
#   a moment.
# HOW: Steps the animation; when it has ended and held for 30 frames it
#   gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdSetThird, "ax", @progbits
.globl EndThirdSetThird
EndThirdSetThird:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x2
    lw $t6, 0x18($sp)
    lw $a2, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 2f
     lw $ra, 0x14($sp)
    lhu $t7, 0x2A($a2)
    li $at, 0x1E
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($a2)
    lui $a1, %hi(EndThirdSetLast)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(EndThirdSetLast)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x66
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80037620 EndThirdSetSecond
# WHAT IT DOES: Plays the second animation of a set of four and holds it;
#   at its end a mark appears at the left.
# HOW: Steps the animation; when it has ended and held for 20 frames it
#   gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdSetSecond, "ax", @progbits
.globl EndThirdSetSecond
EndThirdSetSecond:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x2
    lw $t6, 0x18($sp)
    lw $a2, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 2f
     lw $ra, 0x14($sp)
    lhu $t7, 0x2A($a2)
    li $at, 0x14
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($a2)
    lui $a1, %hi(EndThirdSetThird)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(EndThirdSetThird)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x65
    li $a0, -0x1F
    jal EndOpenMarkMake
     li $a1, -0x6B
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 800376AC EndThirdWaitSet
# WHAT IT DOES: Waits for its set of four animations.
# HOW: Runs its animation and is drawn until the scene reaches step 0x3E.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitSet, "ax", @progbits
.globl EndThirdWaitSet
EndThirdWaitSet:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x3E
    bne $t6, $at, 1f
     lui $a1, %hi(EndThirdSetSecond)
    lw $a0, 0x18($sp)
    addiu $a1, $a1, %lo(EndThirdSetSecond)
    jal ObjectSetUpdate
     sh $zero, 0x2A($a0)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x64
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80037708 EndThirdRestBeforeSet
# WHAT IT DOES: Rests after the second hop and lets the scene go on.
# HOW: Counts 50 frames, then the next routine.
# Entry: the rider. Exit: the scene step 0x3D.
.section .text.EndThirdRestBeforeSet, "ax", @progbits
.globl EndThirdRestBeforeSet
EndThirdRestBeforeSet:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $a2, 0x18($sp)
    li $at, 0x32
    lhu $t6, 0x2A($a2)
    move $a0, $a2
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(EndThirdWaitSet)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdWaitSet)
    li $t9, 0x3D
    lui $at, %hi(ending_step)
    sh $t9, %lo(ending_step)($at)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80037770 EndThirdSecondHopFourth
# WHAT IT DOES: Plays the fourth animation after the second hop.
# HOW: Steps the animation; when it has ended it gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdSecondHopFourth, "ax", @progbits
.globl EndThirdSecondHopFourth
EndThirdSecondHopFourth:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    sw $a0, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x2
    lw $t6, 0x18($sp)
    li $at, 0x1
    bne $t6, $at, 1f
     lui $a1, %hi(EndThirdRestBeforeSet)
    lw $a0, 0x20($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdRestBeforeSet)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x63
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 800377C8 EndThirdSecondHopThird
# WHAT IT DOES: Plays the third animation after the second hop.
# HOW: Steps the animation; when it has ended it gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdSecondHopThird, "ax", @progbits
.globl EndThirdSecondHopThird
EndThirdSecondHopThird:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    li $at, 0x1
    bne $v0, $at, 1f
     lui $a1, %hi(EndThirdSecondHopFourth)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdSecondHopFourth)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x62
1:
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80037818 EndThirdSecondHopSecond
# WHAT IT DOES: Plays the second animation after the second hop.
# HOW: Steps the animation; when it has ended it gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdSecondHopSecond, "ax", @progbits
.globl EndThirdSecondHopSecond
EndThirdSecondHopSecond:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    li $at, 0x1
    bne $v0, $at, 1f
     lui $a1, %hi(EndThirdSecondHopThird)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdSecondHopThird)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x23
1:
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80037868 EndThirdSecondHopDown
# WHAT IT DOES: Holds the first animation after the second hop.
# HOW: Steps the animation; when it has ended and held for 15 frames it
#   gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdSecondHopDown, "ax", @progbits
.globl EndThirdSecondHopDown
EndThirdSecondHopDown:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    lw $a2, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 1f
     nop
    lhu $t6, 0x2A($a2)
    li $at, 0xF
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(EndThirdSecondHopSecond)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(EndThirdSecondHopSecond)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x22
1:
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800378E0 EndThirdSecondHop
# WHAT IT DOES: Flies right in an arc, the second time.
# HOW: x moves on by a fixed step, y rises for four frames and falls after
#   them, until the animation has ended.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdSecondHop, "ax", @progbits
.globl EndThirdSecondHop
EndThirdSecondHop:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    sw $v0, 0x20($sp)
    lhu $v1, 0x2A($s0)
    li $a0, 0x2
    slti $at, $v1, 0x5
    beq $at, $zero, 1f
     addiu $t1, $v1, 0x1
    b 2f
     li $v0, 0x1
1:
    li $v0, -0x1
2:
    sll $t9, $v0, 2
    lw $t6, 0x18($s0)
    lw $t8, 0x1C($s0)
    lui $at, 0x5                         # 0x0005D000
    subu $t9, $t9, $v0
    ori $at, $at, 0xD000
    sll $t9, $t9, 17
    lw $a3, 0x20($s0)
    addu $a1, $t6, $at
    addu $a2, $t8, $t9
    sw $a1, 0x18($s0)
    sw $a2, 0x1C($s0)
    jal FigurePlace
     sh $t1, 0x2A($s0)
    jal FigureShow
     li $a0, 0x2
    lw $t2, 0x20($sp)
    li $at, 0x1
    bne $t2, $at, 3f
     move $a0, $s0
    lui $a1, %hi(EndThirdSecondHopDown)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdSecondHopDown)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x21
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80037998 EndThirdDashLeft
# WHAT IT DOES: Dashes to the left, then is sent off on the second hop.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: the scene step 0x3B and its marks taken away.
.section .text.EndThirdDashLeft, "ax", @progbits
.globl EndThirdDashLeft
EndThirdDashLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0xFFF7                      # 0xFFF70000
    addu $a1, $t6, $at
    lui $at, 0xFFA0                      # 0xFFA00001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xFFA0                      # 0xFFA00000
    lui $a1, %hi(EndThirdSecondHop)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(EndThirdSecondHop)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t9, 0xC00
    sh $t9, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x2
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x20
    li $t0, 0x3B
    lui $at, %hi(ending_step)
    sh $t0, %lo(ending_step)($at)
    lui $at, %hi(end_trail_off+0x2)
    li $t1, 0x1
    sb $t1, %lo(end_trail_off+0x2)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037A58 EndThirdWaitDashLeft
# WHAT IT DOES: Loops its animation at the middle until it dashes left.
# HOW: Runs its animation and is drawn until the scene reaches step 0x3A.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitDashLeft, "ax", @progbits
.globl EndThirdWaitDashLeft
EndThirdWaitDashLeft:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x3A
    bne $t6, $at, 1f
     lui $a1, %hi(EndThirdDashLeft)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdDashLeft)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80037AA4 EndThirdDriftToMiddle
# WHAT IT DOES: Drifts right to the middle of the picture.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdDriftToMiddle, "ax", @progbits
.globl EndThirdDriftToMiddle
EndThirdDriftToMiddle:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x00024000
    ori $at, $at, 0x4000
    lui $v0, 0x10                        # 0x00100000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(EndThirdWaitDashLeft)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(EndThirdWaitDashLeft)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037B20 EndThirdWaitDriftToMiddle
# WHAT IT DOES: Loops its animation at the left until it drifts to the
#   middle.
# HOW: Runs its animation and is drawn until the scene reaches step 0x38.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitDriftToMiddle, "ax", @progbits
.globl EndThirdWaitDriftToMiddle
EndThirdWaitDriftToMiddle:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x38
    bne $t6, $at, 1f
     lui $a1, %hi(EndThirdDriftToMiddle)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdDriftToMiddle)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80037B6C EndThirdThirdEntry
# WHAT IT DOES: Comes in from the right and goes on to the left.
# HOW: x falls to its mark; passing the right edge moves the scene on once.
# Entry: the rider. Exit: the scene step 0x34.
.section .text.EndThirdThirdEntry, "ax", @progbits
.globl EndThirdThirdEntry
EndThirdThirdEntry:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0xFFFB                      # 0xFFFB8000
    ori $at, $at, 0x8000
    addu $a1, $t6, $at
    lui $at, 0xFF80                      # 0xFF800001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xFF80                      # 0xFF800000
    lui $a1, %hi(EndThirdWaitDriftToMiddle)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(EndThirdWaitDriftToMiddle)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    b 3f
     lw $a2, 0x1C($s0)
1:
    lui $at, 0x130                       # 0x01300001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 2f
     lui $v0, %hi(ending_step)
    addiu $v0, $v0, %lo(ending_step)
    lhu $t9, 0x0($v0)
    li $at, 0x33
    bne $t9, $at, 2f
     li $t0, 0x34
    sh $t0, 0x0($v0)
    lw $a1, 0x18($s0)
    nop
2:
    lw $a2, 0x1C($s0)
3:
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037C28 EndThirdWaitThirdEntry
# WHAT IT DOES: Waits out of sight to come in from the right.
# HOW: Not drawn. Twenty frames into step 0x33 it is put at the right edge,
#   nearer, with a mark that follows it.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitThirdEntry, "ax", @progbits
.globl EndThirdWaitThirdEntry
EndThirdWaitThirdEntry:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    li $at, 0x33
    move $s0, $a0
    bne $t6, $at, 1f
     sw $ra, 0x1C($sp)
    lhu $t7, 0x2A($a0)
    li $at, 0x14
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($a0)
    lui $a1, %hi(EndThirdThirdEntry)
    sh $zero, 0x2A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdThirdEntry)
    lui $t0, 0x190                       # 0x01900000
    lui $t1, 0x12                        # 0x00120000
    sw $t0, 0x18($s0)
    sw $t1, 0x20($s0)
    lui $at, %hi(end_trail_off+0x2)
    sb $zero, %lo(end_trail_off+0x2)($at)
    li $a0, 0x18
    li $a1, -0x36
    li $a2, 0x2
    jal EndTrailMake
     li $a3, 0x1
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037CAC EndThirdLeaveLeft
# WHAT IT DOES: Moves out of the picture to the left.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: the scene step 0x31 and its marks taken away.
.section .text.EndThirdLeaveLeft, "ax", @progbits
.globl EndThirdLeaveLeft
EndThirdLeaveLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0xFFFB                      # 0xFFFB8000
    ori $at, $at, 0x8000
    addu $a1, $t6, $at
    lui $at, 0xFE70                      # 0xFE700001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xFE70                      # 0xFE700000
    lui $a1, %hi(EndThirdWaitThirdEntry)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(EndThirdWaitThirdEntry)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t9, 0x31
    lui $at, %hi(ending_step)
    sh $t9, %lo(ending_step)($at)
    lui $at, %hi(end_trail_off+0x2)
    li $t0, 0x1
    sb $t0, %lo(end_trail_off+0x2)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037D48 EndThirdLeapLeft
# WHAT IT DOES: Leaps to the left and lands.
# HOW: x falls fast, y rises for two frames and falls after them; when the
#   animation has ended the rider is set on the ground with a mark that
#   follows it.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdLeapLeft, "ax", @progbits
.globl EndThirdLeapLeft
EndThirdLeapLeft:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    sw $v0, 0x20($sp)
    lhu $t8, 0x2A($s0)
    lw $t6, 0x18($s0)
    lui $at, 0xFFF0                      # 0xFFF00000
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0xFFFF
    addu $t7, $t6, $at
    slti $at, $t0, 0x3
    sw $t7, 0x18($s0)
    beq $at, $zero, 1f
     sh $t9, 0x2A($s0)
    lw $t1, 0x1C($s0)
    lui $at, 0x14                        # 0x00140000
    addu $t2, $t1, $at
    b 2f
     sw $t2, 0x1C($s0)
1:
    lw $t3, 0x1C($s0)
    lui $at, 0xFFEC                      # 0xFFEC0000
    addu $t4, $t3, $at
    sw $t4, 0x1C($s0)
2:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $t5, 0x20($sp)
    li $at, 0x1
    bne $t5, $at, 3f
     move $a0, $s0
    lui $a1, %hi(EndThirdLeaveLeft)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdLeaveLeft)
    lw $a1, 0x18($s0)
    lw $a3, 0x20($s0)
    sw $zero, 0x1C($s0)
    li $a0, 0x2
    jal FigurePlace
     move $a2, $zero
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x1B
    lui $at, %hi(end_trail_off+0x2)
    sb $zero, %lo(end_trail_off+0x2)($at)
    li $a0, 0x18
    li $a1, -0x36
    li $a2, 0x2
    jal EndTrailMake
     li $a3, 0x1
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80037E3C EndThirdWaitLeapLeft
# WHAT IT DOES: Holds still until it leaps left.
# HOW: Runs its animation and is drawn until the scene reaches step 0x2F.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitLeapLeft, "ax", @progbits
.globl EndThirdWaitLeapLeft
EndThirdWaitLeapLeft:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigureShow
     li $a0, 0x2
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x2F
    bne $t6, $at, 1f
     lui $a1, %hi(EndThirdLeapLeft)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdLeapLeft)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x4E
    li $a0, 0x8
    li $a1, -0x40
    li $a2, 0x2
    jal EndBurstMake
     move $a3, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80037EA0 EndThirdCreepRight
# WHAT IT DOES: Creeps to the right until the scene goes on.
# HOW: x creeps up until the scene reaches step 0x2D.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdCreepRight, "ax", @progbits
.globl EndThirdCreepRight
EndThirdCreepRight:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addiu $a1, $t6, 0x2000
    sw $a1, 0x18($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lui $t8, %hi(ending_step)
    lhu $t8, %lo(ending_step)($t8)
    li $at, 0x2D
    bne $t8, $at, 1f
     move $a0, $s0
    lui $a1, %hi(EndThirdWaitLeapLeft)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdWaitLeapLeft)
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037F0C EndThirdPauseBeforeCreep
# WHAT IT DOES: Stays in place for a moment and lets the scene go on.
# HOW: Counts 25 frames, then the next routine.
# Entry: the rider. Exit: the scene step 0x2C.
.section .text.EndThirdPauseBeforeCreep, "ax", @progbits
.globl EndThirdPauseBeforeCreep
EndThirdPauseBeforeCreep:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lhu $t6, 0x2A($s0)
    li $at, 0x19
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($s0)
    li $t9, 0x2C
    lui $at, %hi(ending_step)
    lui $a1, %hi(EndThirdCreepRight)
    sh $t9, %lo(ending_step)($at)
    addiu $a1, $a1, %lo(EndThirdCreepRight)
    jal ObjectSetUpdate
     move $a0, $s0
    sh $zero, 0x2A($s0)
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037F74 EndThirdSlideLeft
# WHAT IT DOES: Slides on to the left.
# HOW: x falls while the animation runs; at its end the rider is set a
#   little back.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdSlideLeft, "ax", @progbits
.globl EndThirdSlideLeft
EndThirdSlideLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    bne $v0, $zero, 1f
     move $a0, $s0
    lw $t6, 0x18($s0)
    lui $at, 0xFFF6                      # 0xFFF60000
    addu $t7, $t6, $at
    b 2f
     sw $t7, 0x18($s0)
1:
    lui $a1, %hi(EndThirdPauseBeforeCreep)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdPauseBeforeCreep)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x44
    lui $t8, 0xFFFF                      # 0xFFFF0000
    sw $t8, 0x20($s0)
    sh $zero, 0x2A($s0)
2:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037FF8 EndThirdCrossLeft
# WHAT IT DOES: Crosses the picture to the left.
# HOW: x and z fall by fixed steps; past the mark x is set further left.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdCrossLeft, "ax", @progbits
.globl EndThirdCrossLeft
EndThirdCrossLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0xFFFC                      # 0xFFFC8000
    ori $at, $at, 0x8000
    lw $t8, 0x20($s0)
    addu $a1, $t6, $at
    lui $at, 0xFFFF                      # 0xFFFF0000
    addu $t9, $t8, $at
    lui $at, 0xFFA8                      # 0xFFA80001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    sw $a1, 0x18($s0)
    beq $at, $zero, 1f
     sw $t9, 0x20($s0)
    lui $t0, 0xFF78                      # 0xFF780000
    lui $a1, %hi(EndThirdSlideLeft)
    sw $t0, 0x18($s0)
    addiu $a1, $a1, %lo(EndThirdSlideLeft)
    jal ObjectSetUpdate
     move $a0, $s0
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x43
    lw $a1, 0x18($s0)
    sh $zero, 0x2A($s0)
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038098 EndThirdWaitCrossLeft
# WHAT IT DOES: Loops its animation at the right until it crosses.
# HOW: Runs its animation and is drawn until the scene reaches step 0x2A.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitCrossLeft, "ax", @progbits
.globl EndThirdWaitCrossLeft
EndThirdWaitCrossLeft:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x2A
    bne $t6, $at, 1f
     lui $a1, %hi(EndThirdCrossLeft)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdCrossLeft)
    lw $t8, 0x18($sp)
    lui $t7, 0xFFFC                      # 0xFFFC0000
    sw $t7, 0x20($t8)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800380F0 EndThirdDriftFarRight
# WHAT IT DOES: Drifts to the right end of the picture.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: the scene step 0x29 and its marks taken away.
.section .text.EndThirdDriftFarRight, "ax", @progbits
.globl EndThirdDriftFarRight
EndThirdDriftFarRight:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x0002D000
    ori $at, $at, 0xD000
    lui $v0, 0xF0                        # 0x00F00000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(EndThirdWaitCrossLeft)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(EndThirdWaitCrossLeft)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t8, 0x29
    lui $at, %hi(ending_step)
    sh $t8, %lo(ending_step)($at)
    lui $at, %hi(end_trail_off+0x2)
    li $t9, 0x1
    sb $t9, %lo(end_trail_off+0x2)($at)
    li $a0, -0x10
    li $a1, -0x4E
    jal EndSlowMarkMake
     li $a2, 0x2
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038194 EndThirdWaitDriftFarRight
# WHAT IT DOES: Loops its animation until it drifts to the right end.
# HOW: Runs its animation and is drawn until the scene reaches step 0x28.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitDriftFarRight, "ax", @progbits
.globl EndThirdWaitDriftFarRight
EndThirdWaitDriftFarRight:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x28
    bne $t6, $at, 1f
     lui $a1, %hi(EndThirdDriftFarRight)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdDriftFarRight)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800381E0 EndThirdSwayRight
# WHAT IT DOES: Sways to the right.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdSwayRight, "ax", @progbits
.globl EndThirdSwayRight
EndThirdSwayRight:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x0002E000
    ori $at, $at, 0xE000
    lui $v0, 0xFFD0                      # 0xFFD00000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(EndThirdWaitDriftFarRight)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(EndThirdWaitDriftFarRight)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003825C EndThirdSwayRestLeft
# WHAT IT DOES: Stays at the left for a moment.
# HOW: Counts 15 frames, then the next routine.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdSwayRestLeft, "ax", @progbits
.globl EndThirdSwayRestLeft
EndThirdSwayRestLeft:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $a2, 0x18($sp)
    li $at, 0xF
    lhu $t6, 0x2A($a2)
    move $a0, $a2
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(EndThirdSwayRight)
    sh $zero, 0x2A($a2)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdSwayRight)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800382BC EndThirdSwayLeft
# WHAT IT DOES: Sways to the left.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdSwayLeft, "ax", @progbits
.globl EndThirdSwayLeft
EndThirdSwayLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0xFFFD                      # 0xFFFD2000
    ori $at, $at, 0x2000
    addu $a1, $t6, $at
    lui $at, 0xFF80                      # 0xFF800001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xFF80                      # 0xFF800000
    lui $a1, %hi(EndThirdSwayRestLeft)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(EndThirdSwayRestLeft)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038340 EndThirdSwayRestRight
# WHAT IT DOES: Stays in place for a moment and lets the scene go on.
# HOW: Counts 25 frames, then the next routine.
# Entry: the rider. Exit: the scene step 0x27.
.section .text.EndThirdSwayRestRight, "ax", @progbits
.globl EndThirdSwayRestRight
EndThirdSwayRestRight:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $a2, 0x18($sp)
    li $at, 0x19
    lhu $t6, 0x2A($a2)
    move $a0, $a2
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(EndThirdSwayLeft)
    sh $zero, 0x2A($a2)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdSwayLeft)
    li $t9, 0x27
    lui $at, %hi(ending_step)
    sh $t9, %lo(ending_step)($at)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800383AC EndThirdEaseRight
# WHAT IT DOES: Eases back to the right.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdEaseRight, "ax", @progbits
.globl EndThirdEaseRight
EndThirdEaseRight:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x00020000
    lui $v0, 0xFFD8                      # 0xFFD80000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(EndThirdSwayRestRight)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(EndThirdSwayRestRight)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038424 EndThirdStartEaseRight
# WHAT IT DOES: Lets the scene go on and turns back to the right at once.
# HOW: The test was meant to wait for step 0x26 but sets it: one = for two,
#   so it always holds.
# Entry: the rider. Exit: the scene step 0x26.
.section .text.EndThirdStartEaseRight, "ax", @progbits
.globl EndThirdStartEaseRight
EndThirdStartEaseRight:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lui $v0, %hi(ending_step)
    li $t6, 0x26
    addiu $v0, $v0, %lo(ending_step)
    andi $t7, $t6, 0xFFFF
    beq $t7, $zero, 1f
     sh $t6, 0x0($v0)
    lw $a0, 0x18($sp)
    lui $a1, %hi(EndThirdEaseRight)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdEaseRight)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80038478 EndThirdDropLeft
# WHAT IT DOES: Drops back to the left.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: the scene step 0x25.
.section .text.EndThirdDropLeft, "ax", @progbits
.globl EndThirdDropLeft
EndThirdDropLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0xFFFD                      # 0xFFFD4000
    ori $at, $at, 0x4000
    addu $a1, $t6, $at
    lui $at, 0xFF55                      # 0xFF550001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xFF55                      # 0xFF550000
    lui $a1, %hi(EndThirdStartEaseRight)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(EndThirdStartEaseRight)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t9, 0x25
    lui $at, %hi(ending_step)
    sh $t9, %lo(ending_step)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038508 EndThirdWaitDropLeft
# WHAT IT DOES: Loops its animation until it drops back.
# HOW: Eighteen frames into step 0x24 the next routine.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitDropLeft, "ax", @progbits
.globl EndThirdWaitDropLeft
EndThirdWaitDropLeft:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    lw $a2, 0x18($sp)
    li $at, 0x24
    bne $t6, $at, 2f
     lw $ra, 0x14($sp)
    lhu $t7, 0x2A($a2)
    li $at, 0x12
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($a2)
    lui $a1, %hi(EndThirdDropLeft)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(EndThirdDropLeft)
    jal ObjectSetUpdate
     move $a0, $a2
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003857C EndThirdSecondEntry
# WHAT IT DOES: Comes in from the left.
# HOW: x rises to its mark; passing the left edge moves the scene on once.
# Entry: the rider. Exit: the scene step 0x22.
.section .text.EndThirdSecondEntry, "ax", @progbits
.globl EndThirdSecondEntry
EndThirdSecondEntry:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x00028000
    ori $at, $at, 0x8000
    lui $v0, 0xFFD0                      # 0xFFD00000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(EndThirdWaitDropLeft)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(EndThirdWaitDropLeft)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
1:
    lui $at, 0xFFA0                      # 0xFFA00000
    slt $at, $a1, $at
    bne $at, $zero, 2f
     lui $v0, %hi(ending_step)
    addiu $v0, $v0, %lo(ending_step)
    lhu $t8, 0x0($v0)
    li $at, 0x21
    bne $t8, $at, 2f
     li $t9, 0x22
    sh $t9, 0x0($v0)
    lw $a1, 0x18($s0)
    nop
2:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038628 EndThirdWaitSecondEntry
# WHAT IT DOES: Waits out of sight to come in from the left.
# HOW: Not drawn. At step 0x21 the next routine, with a mark that follows
#   the rider.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitSecondEntry, "ax", @progbits
.globl EndThirdWaitSecondEntry
EndThirdWaitSecondEntry:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x21
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $a1, %hi(EndThirdSecondEntry)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdSecondEntry)
    lui $at, %hi(end_trail_off+0x2)
    sb $zero, %lo(end_trail_off+0x2)($at)
    li $a0, 0x18
    li $a1, -0x36
    li $a2, 0x2
    jal EndTrailMake
     li $a3, 0x1
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80038678 EndThirdRushOutLeft
# WHAT IT DOES: Rushes out of the picture to the left.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: its marks taken away.
.section .text.EndThirdRushOutLeft, "ax", @progbits
.globl EndThirdRushOutLeft
EndThirdRushOutLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0xFFFA                      # 0xFFFA0000
    addu $a1, $t6, $at
    lui $at, 0xFE70                      # 0xFE700001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xFE70                      # 0xFE700000
    lui $a1, %hi(EndThirdWaitSecondEntry)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(EndThirdWaitSecondEntry)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t9, 0x1
    lui $at, %hi(end_trail_off+0x2)
    sb $t9, %lo(end_trail_off+0x2)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038704 EndThirdSetOffLeft
# WHAT IT DOES: Sets off to the left.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: the scene step 0x20.
.section .text.EndThirdSetOffLeft, "ax", @progbits
.globl EndThirdSetOffLeft
EndThirdSetOffLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0xFFFB                      # 0xFFFB0000
    addu $a1, $t6, $at
    lui $at, 0xFF60                      # 0xFF600001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xFF60                      # 0xFF600000
    lui $a1, %hi(EndThirdRushOutLeft)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(EndThirdRushOutLeft)
    jal ObjectSetUpdate
     move $a0, $s0
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x1B
    li $t9, 0xC00
    sh $t9, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x2
    li $t0, 0x20
    lui $at, %hi(ending_step)
    sh $t0, %lo(ending_step)($at)
    lui $at, %hi(end_trail_off+0x2)
    sb $zero, %lo(end_trail_off+0x2)($at)
    li $a0, 0x18
    li $a1, -0x36
    li $a2, 0x2
    jal EndTrailMake
     li $a3, 0x1
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800387D4 EndThirdHoldBeforeSetOff
# WHAT IT DOES: Plays an animation and holds it before setting off.
# HOW: Steps the animation; when it has ended and held for 20 frames it
#   gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdHoldBeforeSetOff, "ax", @progbits
.globl EndThirdHoldBeforeSetOff
EndThirdHoldBeforeSetOff:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x2
    lw $t6, 0x18($sp)
    lw $a2, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 2f
     lw $ra, 0x14($sp)
    lhu $t7, 0x2A($a2)
    li $at, 0x14
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($a2)
    lui $a1, %hi(EndThirdSetOffLeft)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(EndThirdSetOffLeft)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x48
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80038854 EndThirdPlayBeforeSetOff
# WHAT IT DOES: Plays the first of two animations before setting off.
# HOW: Steps the animation; when it has ended it gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdPlayBeforeSetOff, "ax", @progbits
.globl EndThirdPlayBeforeSetOff
EndThirdPlayBeforeSetOff:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    sw $a0, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x2
    lw $t6, 0x18($sp)
    li $at, 0x1
    bne $t6, $at, 1f
     lui $a1, %hi(EndThirdHoldBeforeSetOff)
    lw $a0, 0x20($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdHoldBeforeSetOff)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x47
    li $a0, 0x5
    li $a1, -0x46
    li $a2, 0x2
    jal EndBurstMake
     move $a3, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 800388C0 EndThirdShuffleLeft
# WHAT IT DOES: Shuffles to the left and stops for a moment.
# HOW: x falls while the animation runs; after it 15 frames are counted.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdShuffleLeft, "ax", @progbits
.globl EndThirdShuffleLeft
EndThirdShuffleLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    bne $v0, $zero, 1f
     lui $at, 0xFFFE                      # 0xFFFE0000
    lw $t6, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addu $a1, $t6, $at
    sw $a1, 0x18($s0)
    jal FigurePlace
     li $a0, 0x2
    b 2f
     nop
1:
    lhu $t8, 0x2A($s0)
    li $at, 0xF
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0xFFFF
    bne $t0, $at, 2f
     sh $t9, 0x2A($s0)
    lui $a1, %hi(EndThirdPlayBeforeSetOff)
    sh $zero, 0x2A($s0)
    addiu $a1, $a1, %lo(EndThirdPlayBeforeSetOff)
    jal ObjectSetUpdate
     move $a0, $s0
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x46
2:
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038954 EndThirdWaitShuffleLeft
# WHAT IT DOES: Holds still until it shuffles left.
# HOW: Runs its animation and is drawn until the scene reaches step 0x1E.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitShuffleLeft, "ax", @progbits
.globl EndThirdWaitShuffleLeft
EndThirdWaitShuffleLeft:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigureShow
     li $a0, 0x2
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    lw $a0, 0x18($sp)
    li $at, 0x1E
    bne $t6, $at, 1f
     lui $a1, %hi(EndThirdShuffleLeft)
    sh $zero, 0x2A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdShuffleLeft)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x45
    li $a0, 0x2A
    jal EndFlashMake
     li $a1, -0x57
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800389B4 EndThirdComeLeft
# WHAT IT DOES: Comes to the left and lets the scene go on.
# HOW: x falls while the animation runs; five frames after it the scene
#   goes on.
# Entry: the rider. Exit: the scene step 0x1D.
.section .text.EndThirdComeLeft, "ax", @progbits
.globl EndThirdComeLeft
EndThirdComeLeft:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    sw $v0, 0x20($sp)
    jal FigureShow
     li $a0, 0x2
    lw $t6, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 1f
     li $a0, 0x2
    lhu $t7, 0x2A($s0)
    li $at, 0x5
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 2f
     sh $t8, 0x2A($s0)
    lui $a1, %hi(EndThirdWaitShuffleLeft)
    sh $zero, 0x2A($s0)
    addiu $a1, $a1, %lo(EndThirdWaitShuffleLeft)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t0, 0x1D
    lui $at, %hi(ending_step)
    b 2f
     sh $t0, %lo(ending_step)($at)
1:
    lw $t1, 0x18($s0)
    lui $at, 0xFFFB                      # 0xFFFB8000
    ori $at, $at, 0x8000
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addu $a1, $t1, $at
    jal FigurePlace
     sw $a1, 0x18($s0)
2:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80038A54 EndThirdHoldBeforeComing
# WHAT IT DOES: Plays an animation and holds it before coming left.
# HOW: Steps the animation; when it has ended and held for 20 frames it
#   gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdHoldBeforeComing, "ax", @progbits
.globl EndThirdHoldBeforeComing
EndThirdHoldBeforeComing:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x2
    lw $t6, 0x18($sp)
    lw $a2, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 2f
     lw $ra, 0x14($sp)
    lhu $t7, 0x2A($a2)
    li $at, 0x14
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($a2)
    lui $a1, %hi(EndThirdComeLeft)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(EndThirdComeLeft)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x35
    li $a0, 0x8
    li $a1, -0x40
    li $a2, 0x2
    jal EndBurstMake
     move $a3, $zero
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80038AE8 EndThirdWaitAtBack
# WHAT IT DOES: Plays an animation at the back until the scene goes on.
# HOW: Runs its animation and is drawn until the scene reaches step 0x1C.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitAtBack, "ax", @progbits
.globl EndThirdWaitAtBack
EndThirdWaitAtBack:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x1C
    bne $t6, $at, 1f
     lui $a1, %hi(EndThirdHoldBeforeComing)
    lw $a0, 0x18($sp)
    addiu $a1, $a1, %lo(EndThirdHoldBeforeComing)
    jal ObjectSetUpdate
     sh $zero, 0x2A($a0)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x34
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80038B44 EndThirdRestAtBack
# WHAT IT DOES: Rests at the back, then is set in its place.
# HOW: Counts 30 frames without moving the animation.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdRestAtBack, "ax", @progbits
.globl EndThirdRestAtBack
EndThirdRestAtBack:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigureShow
     li $a0, 0x2
    lhu $t6, 0x2A($s0)
    li $at, 0x1E
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($s0)
    lui $a1, %hi(EndThirdWaitAtBack)
    sh $zero, 0x2A($s0)
    addiu $a1, $a1, %lo(EndThirdWaitAtBack)
    jal ObjectSetUpdate
     move $a0, $s0
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x33
    lui $a3, 0xFFFF                      # 0xFFFF0000
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    sw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038BBC EndThirdMoveBack
# WHAT IT DOES: Moves away from the picture.
# HOW: z falls while the animation runs.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdMoveBack, "ax", @progbits
.globl EndThirdMoveBack
EndThirdMoveBack:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    li $at, 0x1
    bne $v0, $at, 1f
     li $a0, 0x2
    lui $a1, %hi(EndThirdRestAtBack)
    addiu $a1, $a1, %lo(EndThirdRestAtBack)
    jal ObjectSetUpdate
     move $a0, $s0
    b 2f
     nop
1:
    lw $t6, 0x20($s0)
    lui $at, 0xFFFC                      # 0xFFFC0000
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    addu $a3, $t6, $at
    jal FigurePlace
     sw $a3, 0x20($s0)
2:
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038C2C EndThirdRelayWaitEnd
# WHAT IT DOES: Waits for the relay to end.
# HOW: Held still until the relay says 5.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdRelayWaitEnd, "ax", @progbits
.globl EndThirdRelayWaitEnd
EndThirdRelayWaitEnd:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigureShow
     li $a0, 0x2
    lui $t6, %hi(ending_relay_turn)
    lbu $t6, %lo(ending_relay_turn)($t6)
    li $at, 0x5
    bne $t6, $at, 1f
     move $a0, $s0
    lui $a1, %hi(EndThirdMoveBack)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdMoveBack)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x32
    li $t7, 0x400
    sh $t7, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x2
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038C9C EndThirdRelayLast
# WHAT IT DOES: Takes its last turns in the relay.
# HOW: At its turn, 2, the animation is played at double speed; its end
#   passes the turn on. After 4 turns the next routine.
# Entry: the rider. Exit: ending_relay_turn moved on.
.section .text.EndThirdRelayLast, "ax", @progbits
.globl EndThirdRelayLast
EndThirdRelayLast:
    lui $t6, %hi(ending_relay_turn)
    lbu $t6, %lo(ending_relay_turn)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    li $at, 0x2
    move $s0, $a0
    bne $t6, $at, 1f
     sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    jal FigurePlayOnce
     li $a0, 0x2
    li $at, 0x1
    bne $v0, $at, 1f
     li $a0, 0x2
    lui $v0, %hi(ending_relay_turn)
    addiu $v0, $v0, %lo(ending_relay_turn)
    lbu $t7, 0x0($v0)
    li $a1, 0x2B
    addiu $t8, $t7, 0x1
    jal FigureStartMotion
     sb $t8, 0x0($v0)
    lhu $t9, 0x2A($s0)
    li $at, 0x4
    addiu $t0, $t9, 0x1
    andi $t1, $t0, 0xFFFF
    bne $t1, $at, 1f
     sh $t0, 0x2A($s0)
    lui $a1, %hi(EndThirdRelayWaitEnd)
    addiu $a1, $a1, %lo(EndThirdRelayWaitEnd)
    jal ObjectSetUpdate
     move $a0, $s0
    sh $zero, 0x2A($s0)
1:
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038D38 EndThirdRelayFast
# WHAT IT DOES: Takes its turns in the relay at double speed.
# HOW: At its turn, 2, the animation is played at double speed; its end
#   passes the turn on. After 5 turns the next routine.
# Entry: the rider. Exit: ending_relay_turn moved on.
.section .text.EndThirdRelayFast, "ax", @progbits
.globl EndThirdRelayFast
EndThirdRelayFast:
    lui $t6, %hi(ending_relay_turn)
    lbu $t6, %lo(ending_relay_turn)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    li $at, 0x2
    move $s0, $a0
    bne $t6, $at, 1f
     sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    jal FigurePlayOnce
     li $a0, 0x2
    li $at, 0x1
    bne $v0, $at, 1f
     li $a0, 0x2
    lui $v0, %hi(ending_relay_turn)
    addiu $v0, $v0, %lo(ending_relay_turn)
    lbu $t7, 0x0($v0)
    li $a1, 0x2B
    addiu $t8, $t7, 0x1
    jal FigureStartMotion
     sb $t8, 0x0($v0)
    lhu $t9, 0x2A($s0)
    li $at, 0x5
    addiu $t0, $t9, 0x1
    andi $t1, $t0, 0xFFFF
    bne $t1, $at, 1f
     sh $t0, 0x2A($s0)
    lui $a1, %hi(EndThirdRelayLast)
    addiu $a1, $a1, %lo(EndThirdRelayLast)
    jal ObjectSetUpdate
     move $a0, $s0
    sh $zero, 0x2A($s0)
1:
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038DD4 EndThirdRelaySlow
# WHAT IT DOES: Takes its first turns in the relay.
# HOW: At its turn, 2, the animation is played; its end passes the turn on.
#   After 3 turns the next routine.
# Entry: the rider. Exit: ending_relay_turn moved on.
.section .text.EndThirdRelaySlow, "ax", @progbits
.globl EndThirdRelaySlow
EndThirdRelaySlow:
    lui $t6, %hi(ending_relay_turn)
    lbu $t6, %lo(ending_relay_turn)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    li $at, 0x2
    move $s0, $a0
    bne $t6, $at, 2f
     sw $ra, 0x1C($sp)
    lh $t7, 0x26($a0)
    li $at, 0xC01
    bne $t7, $at, 1f
     li $t8, 0xC00
    sh $t8, 0x26($a0)
    lh $a3, 0x28($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    jal FigureTurn
     li $a0, 0x2
1:
    jal FigurePlayOnce
     li $a0, 0x2
    li $at, 0x1
    bne $v0, $at, 2f
     lui $t9, %hi(ending_relay_turn)
    lbu $t9, %lo(ending_relay_turn)($t9)
    lui $at, %hi(ending_relay_turn)
    addiu $t0, $t9, 0x1
    sb $t0, %lo(ending_relay_turn)($at)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x2B
    lhu $t1, 0x2A($s0)
    li $at, 0x3
    addiu $t2, $t1, 0x1
    andi $t3, $t2, 0xFFFF
    bne $t3, $at, 2f
     sh $t2, 0x2A($s0)
    lui $a1, %hi(EndThirdRelayFast)
    addiu $a1, $a1, %lo(EndThirdRelayFast)
    jal ObjectSetUpdate
     move $a0, $s0
    sh $zero, 0x2A($s0)
2:
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038E90 EndThirdRelayOpen
# WHAT IT DOES: Takes its opening turn in the relay.
# HOW: At its turn, 2, plays the animation once. The turn it leaves behind
#   is one unit off, which tells the next routine to set it.
# Entry: the rider. Exit: ending_relay_turn moved on.
.section .text.EndThirdRelayOpen, "ax", @progbits
.globl EndThirdRelayOpen
EndThirdRelayOpen:
    lui $v1, %hi(ending_relay_turn)
    addiu $v1, $v1, %lo(ending_relay_turn)
    lbu $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    li $at, 0x2
    sw $ra, 0x14($sp)
    bne $t6, $at, 1f
     sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    lui $v1, %hi(ending_relay_turn)
    li $at, 0x1
    bne $v0, $at, 1f
     addiu $v1, $v1, %lo(ending_relay_turn)
    lbu $t7, 0x0($v1)
    lw $a0, 0x18($sp)
    lui $a1, %hi(EndThirdRelaySlow)
    addiu $t8, $t7, 0x1
    sb $t8, 0x0($v1)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdRelaySlow)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x2B
    lw $t0, 0x18($sp)
    li $t9, 0xC01
    sh $t9, 0x26($t0)
    sh $zero, 0x2A($t0)
1:
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80038F18 EndThirdMoveToRelay
# WHAT IT DOES: Moves right to its place in the relay.
# HOW: x rises by a fixed step until the scene reaches step 0x18.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdMoveToRelay, "ax", @progbits
.globl EndThirdMoveToRelay
EndThirdMoveToRelay:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0x3                         # 0x00030000
    addu $t7, $t6, $at
    sw $t7, 0x18($s0)
    lui $t8, %hi(ending_step)
    lhu $t8, %lo(ending_step)($t8)
    li $at, 0x18
    bne $t8, $at, 1f
     move $a0, $s0
    lui $a1, %hi(EndThirdRelayOpen)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdRelayOpen)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x31
    li $t9, 0x400
    sh $t9, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x2
1:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80038FB4 EndThirdWaitMoveToRelay
# WHAT IT DOES: Rests, lets the scene go on, and waits to move to the
#   relay.
# HOW: After 45 frames the step is set to 0x16; at step 0x17 the next
#   routine.
# Entry: the rider. Exit: the scene step 0x16.
.section .text.EndThirdWaitMoveToRelay, "ax", @progbits
.globl EndThirdWaitMoveToRelay
EndThirdWaitMoveToRelay:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lhu $v0, 0x2A($s0)
    lui $t9, %hi(ending_step)
    slti $at, $v0, 0x2D
    beq $at, $zero, 1f
     addiu $t6, $v0, 0x1
    andi $t7, $t6, 0xFFFF
    li $at, 0x2D
    bne $t7, $at, 2f
     sh $t6, 0x2A($s0)
    li $t8, 0x16
    lui $at, %hi(ending_step)
    b 2f
     sh $t8, %lo(ending_step)($at)
1:
    lhu $t9, %lo(ending_step)($t9)
    li $at, 0x17
    bne $t9, $at, 2f
     move $a0, $s0
    lui $a1, %hi(EndThirdMoveToRelay)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdMoveToRelay)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x30
    li $t0, 0x400
    sh $t0, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x2
2:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003905C EndThirdComeBackLeft
# WHAT IT DOES: Comes back to the left after the first hop.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdComeBackLeft, "ax", @progbits
.globl EndThirdComeBackLeft
EndThirdComeBackLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    lw $t6, 0x18($s0)
    lui $at, 0xFFFD                      # 0xFFFD0000
    addu $a1, $t6, $at
    lui $at, 0x4E                        # 0x004E0001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0x4E                        # 0x004E0000
    lui $a1, %hi(EndThirdWaitMoveToRelay)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(EndThirdWaitMoveToRelay)
    jal ObjectSetUpdate
     move $a0, $s0
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x26
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800390E8 EndThirdFirstHopThird
# WHAT IT DOES: Plays the third animation after the first hop.
# HOW: Steps the animation; when it has ended it gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdFirstHopThird, "ax", @progbits
.globl EndThirdFirstHopThird
EndThirdFirstHopThird:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    li $at, 0x1
    bne $v0, $at, 1f
     lui $a1, %hi(EndThirdComeBackLeft)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdComeBackLeft)
    li $a0, 0x2
    jal FigureStartMotion
     move $a1, $zero
1:
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80039138 EndThirdFirstHopSecond
# WHAT IT DOES: Holds the second animation after the first hop.
# HOW: Steps the animation; when it has ended and held for 15 frames it
#   gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdFirstHopSecond, "ax", @progbits
.globl EndThirdFirstHopSecond
EndThirdFirstHopSecond:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    lw $a2, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 1f
     nop
    lhu $t6, 0x2A($a2)
    li $at, 0xF
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(EndThirdFirstHopThird)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(EndThirdFirstHopThird)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x23
1:
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800391B0 EndThirdFirstHopDown
# WHAT IT DOES: Holds the first animation after the first hop.
# HOW: Steps the animation; when it has ended and held for 15 frames it
#   gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdFirstHopDown, "ax", @progbits
.globl EndThirdFirstHopDown
EndThirdFirstHopDown:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    lw $a2, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 1f
     nop
    lhu $t6, 0x2A($a2)
    li $at, 0xF
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(EndThirdFirstHopSecond)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(EndThirdFirstHopSecond)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x22
1:
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80039228 EndThirdFirstHop
# WHAT IT DOES: Flies right in an arc, the first time.
# HOW: x moves on by a fixed step, y rises for four frames and falls after
#   them, until the animation has ended.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdFirstHop, "ax", @progbits
.globl EndThirdFirstHop
EndThirdFirstHop:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x2
    sw $v0, 0x20($sp)
    lhu $v1, 0x2A($s0)
    li $a0, 0x2
    slti $at, $v1, 0x5
    beq $at, $zero, 1f
     addiu $t1, $v1, 0x1
    b 2f
     li $v0, 0x1
1:
    li $v0, -0x1
2:
    sll $t9, $v0, 2
    lw $t6, 0x18($s0)
    lw $t8, 0x1C($s0)
    subu $t9, $t9, $v0
    lui $at, 0x5                         # 0x00050000
    sll $t9, $t9, 17
    lw $a3, 0x20($s0)
    addu $a1, $t6, $at
    addu $a2, $t8, $t9
    sw $a1, 0x18($s0)
    sw $a2, 0x1C($s0)
    jal FigurePlace
     sh $t1, 0x2A($s0)
    jal FigureShow
     li $a0, 0x2
    lw $t2, 0x20($sp)
    li $at, 0x1
    bne $t2, $at, 3f
     move $a0, $s0
    lui $a1, %hi(EndThirdFirstHopDown)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdFirstHopDown)
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x21
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800392DC EndThirdWaitFirstHop
# WHAT IT DOES: Loops its animation until the boards fly and it hops.
# HOW: Runs its animation and is drawn until the scene reaches step 0x15.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitFirstHop, "ax", @progbits
.globl EndThirdWaitFirstHop
EndThirdWaitFirstHop:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x15
    bne $t6, $at, 1f
     move $a0, $s0
    lui $a1, %hi(EndThirdFirstHop)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdFirstHop)
    li $t7, 0xC00
    sh $t7, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x2
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x20
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80039354 EndThirdFirstEntry
# WHAT IT DOES: Comes in from the right, its board gliding beside it.
# HOW: x falls to its mark.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdFirstEntry, "ax", @progbits
.globl EndThirdFirstEntry
EndThirdFirstEntry:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $t6, 0x18($a0)
    lui $at, 0xFFFB                      # 0xFFFB8000
    ori $at, $at, 0x8000
    addu $a1, $t6, $at
    lui $at, 0x50                        # 0x00500001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    move $s0, $a0
    beq $at, $zero, 1f
     sw $a1, 0x18($a0)
    lui $t8, 0x50                        # 0x00500000
    lui $a1, %hi(EndThirdWaitFirstHop)
    sw $t8, 0x18($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdWaitFirstHop)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    jal FigurePlayLoop
     li $a0, 0x2
    jal FigureShow
     li $a0, 0x2
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800393D4 EndThirdWaitFirstEntry
# WHAT IT DOES: Waits out of sight to come in, and makes its board.
# HOW: At step 0x13 the board is put a little ahead of the rider.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdWaitFirstEntry, "ax", @progbits
.globl EndThirdWaitFirstEntry
EndThirdWaitFirstEntry:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x20
    li $at, 0x13
    sw $ra, 0x1C($sp)
    bne $t6, $at, 1f
     sw $a0, 0x20($sp)
    lui $a1, %hi(EndThirdFirstEntry)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndThirdFirstEntry)
    lw $t7, 0x20($sp)
    lui $at, 0x4                         # 0x00048000
    lw $a0, 0x18($t7)
    ori $at, $at, 0x8000
    li $t8, 0x2
    li $t9, 0x1
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    lui $a1, 0x48                        # 0x00480000
    lui $a2, 0xFFF3                      # 0xFFF30000
    li $a3, 0x2
    jal EndBoardMake
     addu $a0, $a0, $at
1:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80039440 EndThirdInit
# WHAT IT DOES: Starts the third rider of the ending.
# HOW: Stands it far to the right, loads character 2 into its slot and
#   gives it its walk.
# Entry: the rider. Exit: nothing.
.section .text.EndThirdInit, "ax", @progbits
.globl EndThirdInit
EndThirdInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    lui $t6, 0x324                       # 0x03248000
    ori $t6, $t6, 0x8000
    li $t7, 0x400
    move $s0, $a0
    sw $t6, 0x18($a0)
    sw $zero, 0x1C($a0)
    sw $zero, 0x20($a0)
    sh $zero, 0x24($a0)
    sh $t7, 0x26($a0)
    sh $zero, 0x28($a0)
    li $a0, 0x2
    jal FigureInit
     li $a1, 0x2
    li $a0, 0x2
    jal FigureStartMotion
     li $a1, 0x25
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x2
    lh $a1, 0x24($s0)
    lh $a2, 0x26($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x2
    lui $a1, %hi(EndThirdWaitFirstEntry)
    addiu $a1, $a1, %lo(EndThirdWaitFirstEntry)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
