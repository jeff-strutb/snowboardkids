# The ending: the fifth rider's part and the thing passed around in it. Each
# routine is one beat, runs once a frame and hands over to the next; the last
# beat stands first in the file. The riders wait for each other by the cue
# number in ending_step.

.set noreorder
.set noat
.set nomacro

# @routine 80036380 FifthRiderEmpty
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Returns.
# Entry: nothing. Exit: nothing.
.section .text.FifthRiderEmpty, "ax", @progbits
.globl FifthRiderEmpty
FifthRiderEmpty:
    jr $ra
     nop

# @routine 80036388 FifthRiderFinalPose
# WHAT IT DOES: The fifth rider's last beat: holds its pose.
# HOW: Plays the clip to its end and stays on it.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderFinalPose, "ax", @progbits
.globl FifthRiderFinalPose
FifthRiderFinalPose:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x4
    jal FigureShow
     li $a0, 0x4
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800363B4 FifthRiderHoldForPose
# WHAT IT DOES: Waits for cue 65, still holding the thing.
# HOW: Then starts clip 97.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderHoldForPose, "ax", @progbits
.globl FifthRiderHoldForPose
FifthRiderHoldForPose:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x4
    jal FigureShow
     li $a0, 0x4
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x41
    bne $t6, $at, 1f
     lui $a1, %hi(FifthRiderFinalPose)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FifthRiderFinalPose)
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x61
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80036418 FifthRiderWaitBeforePose
# WHAT IT DOES: Waits for the others, then for cue 64.
# HOW: The 30th frame after the clip has ended gives cue 62; cue 64 starts clip 96.
# Entry: self, the rider. Exit: cue 62 in ending_step.
.section .text.FifthRiderWaitBeforePose, "ax", @progbits
.globl FifthRiderWaitBeforePose
FifthRiderWaitBeforePose:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x4
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x4
    lw $t6, 0x18($sp)
    lw $a2, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 2f
     lui $t0, %hi(ending_step)
    lhu $v0, 0x2A($a2)
    move $a0, $a2
    slti $at, $v0, 0x1E
    beq $at, $zero, 1f
     addiu $t7, $v0, 0x1
    andi $t8, $t7, 0xFFFF
    li $at, 0x1E
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    li $t9, 0x3E
    lui $at, %hi(ending_step)
    sh $t9, %lo(ending_step)($at)
1:
    lhu $t0, %lo(ending_step)($t0)
    li $at, 0x40
    bne $t0, $at, 2f
     lui $a1, %hi(FifthRiderHoldForPose)
    sh $zero, 0x2A($a2)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FifthRiderHoldForPose)
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x60
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 800364B8 FifthRiderStandWithItem
# WHAT IT DOES: Stands with what it holds until cue 61.
# HOW: Then starts clip 95.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderStandWithItem, "ax", @progbits
.globl FifthRiderStandWithItem
FifthRiderStandWithItem:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x4
    jal FigureShow
     li $a0, 0x4
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x3D
    bne $t6, $at, 1f
     lui $a1, %hi(FifthRiderWaitBeforePose)
    lw $a0, 0x18($sp)
    addiu $a1, $a1, %lo(FifthRiderWaitBeforePose)
    jal ObjectSetUpdate
     sh $zero, 0x2A($a0)
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x5F
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80036520 FifthRiderRunBackIn
# WHAT IT DOES: Comes in from far down x to -144.
# HOW: Moves 4.5 a frame and gives cue 58 there.
# Entry: self, the rider. Exit: cue 58 in ending_step.
.section .text.FifthRiderRunBackIn, "ax", @progbits
.globl FifthRiderRunBackIn
FifthRiderRunBackIn:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x4
    lw $t6, 0x18($s0)
    lui $at, 0x4                         # 0x00048000
    ori $at, $at, 0x8000
    lui $v0, 0xFF70                      # 0xFF700000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    sw $v0, 0x18($s0)
    li $t8, 0x3A
    lui $at, %hi(ending_step)
    lui $a1, %hi(FifthRiderStandWithItem)
    sh $t8, %lo(ending_step)($at)
    addiu $a1, $a1, %lo(FifthRiderStandWithItem)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x4
    jal FigureShow
     li $a0, 0x4
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800365B4 FifthRiderWaitToReturn
# WHAT IT DOES: Waits off the stage: gives cue 16 after 35 frames, then waits for
#   cue 57.
# HOW: Then stands at x -864 with a yaw of 0 and clip 4, with the held thing moved
#   to its place for running.
# Entry: self, the rider. Exit: cue 16 in ending_step.
.section .text.FifthRiderWaitToReturn, "ax", @progbits
.globl FifthRiderWaitToReturn
FifthRiderWaitToReturn:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lhu $v0, 0x2A($a0)
    move $s0, $a0
    slti $at, $v0, 0x23
    beq $at, $zero, 1f
     lui $t9, %hi(ending_step)
    addiu $t6, $v0, 0x1
    andi $t7, $t6, 0xFFFF
    li $at, 0x23
    bne $t7, $at, 2f
     sh $t6, 0x2A($a0)
    li $t8, 0x10
    lui $at, %hi(ending_step)
    b 2f
     sh $t8, %lo(ending_step)($at)
1:
    lhu $t9, %lo(ending_step)($t9)
    li $at, 0x39
    bne $t9, $at, 2f
     lui $t0, 0xFCA0                      # 0xFCA00000
    lui $a1, %hi(FifthRiderRunBackIn)
    sw $t0, 0x18($s0)
    addiu $a1, $a1, %lo(FifthRiderRunBackIn)
    jal ObjectSetUpdate
     move $a0, $s0
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x4
    sh $zero, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x4
    lui $v0, %hi(ending_held_item)
    addiu $v0, $v0, %lo(ending_held_item)
    lui $v1, 0xFFF2                      # 0xFFF20000
    li $t1, 0x9
    lui $t2, 0xA                         # 0x000A0000
    sb $t1, 0xC($v0)
    sw $v1, 0x0($v0)
    sw $v1, 0x4($v0)
    sw $t2, 0x8($v0)
2:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80036674 FifthRiderWalkOff
# WHAT IT DOES: Goes off the stage down x with what it holds.
# HOW: Moves 1.5 a frame to -400.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderWalkOff, "ax", @progbits
.globl FifthRiderWalkOff
FifthRiderWalkOff:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $t6, 0x18($a0)
    lui $at, 0xFFFE                      # 0xFFFE8000
    ori $at, $at, 0x8000
    addu $a1, $t6, $at
    lui $at, 0xFE70                      # 0xFE700001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    move $s0, $a0
    beq $at, $zero, 1f
     sw $a1, 0x18($a0)
    lui $t8, 0xFE70                      # 0xFE700000
    lui $a1, %hi(FifthRiderWaitToReturn)
    sw $t8, 0x18($a0)
    sw $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FifthRiderWaitToReturn)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x4
    jal FigurePlayLoop
     li $a0, 0x4
    jal FigureShow
     li $a0, 0x4
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80036704 FifthRiderTurnToLeave
# WHAT IT DOES: Plays a clip with what it holds, then turns to leave.
# HOW: The end starts clip 3, turns it down x and moves the held thing to its place
#   for walking.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderTurnToLeave, "ax", @progbits
.globl FifthRiderTurnToLeave
FifthRiderTurnToLeave:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x4
    sw $v0, 0x20($sp)
    jal FigureShow
     li $a0, 0x4
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lw $t6, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 1f
     move $a0, $s0
    lui $a1, %hi(FifthRiderWalkOff)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FifthRiderWalkOff)
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x3
    li $t7, 0xC00
    sh $t7, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x4
    lui $v0, %hi(ending_held_item)
    addiu $v0, $v0, %lo(ending_held_item)
    lui $v1, 0xFFF2                      # 0xFFF20000
    li $t8, 0x9
    sb $t8, 0xC($v0)
    sw $v1, 0x0($v0)
    sw $v1, 0x4($v0)
    sw $zero, 0x8($v0)
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800367A8 FifthRiderTakeItemBack
# WHAT IT DOES: Takes the held thing back and keeps it for 65 frames.
# HOW: Frame 31 of the clip passes it to this rider, frame 39 makes
#   EndPairInit's object. 65 frames after the end it starts clip 30.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderTakeItemBack, "ax", @progbits
.globl FifthRiderTakeItemBack
FifthRiderTakeItemBack:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    move $a3, $a0
    sw $a3, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x4
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x4
    lw $t6, 0x18($sp)
    lw $a3, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 1f
     nop
    lhu $t7, 0x2A($a3)
    li $at, 0x41
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 3f
     sh $t8, 0x2A($a3)
    lui $a1, %hi(FifthRiderTurnToLeave)
    sh $zero, 0x2A($a3)
    addiu $a1, $a1, %lo(FifthRiderTurnToLeave)
    jal ObjectSetUpdate
     move $a0, $a3
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x1E
    b 3f
     nop
1:
    lhu $t0, 0x2A($a3)
    li $at, 0x1F
    addiu $t1, $t0, 0x1
    andi $v0, $t1, 0xFFFF
    bne $v0, $at, 2f
     sh $t1, 0x2A($a3)
    lui $v1, %hi(ending_held_item)
    addiu $v1, $v1, %lo(ending_held_item)
    li $t2, 0x4
    li $t3, 0xB
    lui $t4, 0xFFE8                      # 0xFFE80000
    sb $t2, 0xD($v1)
    sb $t3, 0xC($v1)
    sw $t4, 0x4($v1)
    lhu $v0, 0x2A($a3)
    nop
2:
    li $at, 0x27
    bne $v0, $at, 3f
     lui $a0, %hi(EndPairInit)
    addiu $a0, $a0, %lo(EndPairInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMake
     sw $a3, 0x20($sp)
    lw $a3, 0x20($sp)
    nop
    sh $zero, 0x2A($a3)
3:
    lui $a0, %hi(ending_held_item)
    addiu $a0, $a0, %lo(ending_held_item)
    lbu $t5, 0xD($a0)
    li $at, 0x4
    bne $t5, $at, 4f
     lw $ra, 0x14($sp)
    jal HeldItemShow
     nop
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 800368BC FifthRiderBeforeTakeBack
# WHAT IT DOES: Waits 30 frames, then plays a clip to its end.
# HOW: The end starts clip 29.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderBeforeTakeBack, "ax", @progbits
.globl FifthRiderBeforeTakeBack
FifthRiderBeforeTakeBack:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $v0, 0x2A($a0)
    move $a2, $a0
    slti $at, $v0, 0x1E
    beq $at, $zero, 1f
     addiu $t6, $v0, 0x1
    b 2f
     sh $t6, 0x2A($a0)
1:
    li $a0, 0x4
    jal FigurePlayOnce
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 2f
     move $a0, $a2
    lui $a1, %hi(FifthRiderTakeItemBack)
    sh $zero, 0x2A($a2)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FifthRiderTakeItemBack)
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x1D
2:
    jal FigureShow
     li $a0, 0x4
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80036930 FifthRiderWaitAlone
# WHAT IT DOES: Loops a clip until cue 15, when the second rider is off the
#   stage.
# HOW: The cue starts clip 28 and takes its trail away.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderWaitAlone, "ax", @progbits
.globl FifthRiderWaitAlone
FifthRiderWaitAlone:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x4
    jal FigureShow
     li $a0, 0x4
    lhu $t6, 0x2A($s0)
    lui $t8, %hi(ending_step)
    addiu $t7, $t6, 0x1
    sh $t7, 0x2A($s0)
    lhu $t8, %lo(ending_step)($t8)
    li $at, 0xF
    bne $t8, $at, 1f
     li $a0, 0x4
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     sh $zero, 0x2A($s0)
    lui $a1, %hi(FifthRiderBeforeTakeBack)
    addiu $a1, $a1, %lo(FifthRiderBeforeTakeBack)
    jal ObjectSetUpdate
     move $a0, $s0
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x1C
    li $t9, 0x1
    lui $at, %hi(end_trail_off+0x4)
    sb $t9, %lo(end_trail_off+0x4)($at)
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800369BC FifthRiderSignalSecond
# WHAT IT DOES: Plays a clip to its end and gives cue 12.
# HOW: The end starts clip 12 with a trail on each side.
# Entry: self, the rider. Exit: cue 12 in ending_step.
.section .text.FifthRiderSignalSecond, "ax", @progbits
.globl FifthRiderSignalSecond
FifthRiderSignalSecond:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x4
    lw $a0, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 1f
     lui $a1, %hi(FifthRiderWaitAlone)
    sh $zero, 0x2A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FifthRiderWaitAlone)
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0xC
    li $t6, 0xC
    lui $at, %hi(ending_step)
    sh $t6, %lo(ending_step)($at)
    lui $at, %hi(end_trail_off+0x4)
    sb $zero, %lo(end_trail_off+0x4)($at)
    li $a0, -0x24
    li $a1, -0x32
    li $a2, 0x4
    jal EndTrailMake
     move $a3, $zero
    li $a0, 0x10
    li $a1, -0x32
    li $a2, 0x4
    jal EndTrailMake
     li $a3, 0x1
1:
    jal FigureShow
     li $a0, 0x4
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80036A4C FifthRiderPauseAfterStop
# WHAT IT DOES: Holds a clip for a moment.
# HOW: 20 frames after the clip has ended it starts clip 11.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderPauseAfterStop, "ax", @progbits
.globl FifthRiderPauseAfterStop
FifthRiderPauseAfterStop:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x4
    lw $a2, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 1f
     nop
    lhu $t6, 0x2A($a2)
    li $at, 0x14
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(FifthRiderSignalSecond)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(FifthRiderSignalSecond)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0xB
1:
    jal FigureShow
     li $a0, 0x4
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80036AC4 FifthRiderSlideToEdge
# WHAT IT DOES: Slides down x to -160.
# HOW: Moves 4.5 a frame and starts clip 10 there.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderSlideToEdge, "ax", @progbits
.globl FifthRiderSlideToEdge
FifthRiderSlideToEdge:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x4
    lw $t6, 0x18($s0)
    lui $at, 0xFFFB                      # 0xFFFB8000
    ori $at, $at, 0x8000
    addu $a1, $t6, $at
    lui $at, 0xFF60                      # 0xFF600001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xFF60                      # 0xFF600000
    lui $a1, %hi(FifthRiderPauseAfterStop)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(FifthRiderPauseAfterStop)
    jal ObjectSetUpdate
     move $a0, $s0
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0xA
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x4
    jal FigureShow
     li $a0, 0x4
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80036B54 FifthRiderThrownBack
# WHAT IT DOES: Is thrown back down x while its clip runs.
# HOW: Moves 10 a frame down x and 7.75 up. It was meant to fall after 5 frames,
#   but the timer is never counted here, so it only rises until the clip's end puts
#   it at 6.75. A bug of the original.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderThrownBack, "ax", @progbits
.globl FifthRiderThrownBack
FifthRiderThrownBack:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x4
    bne $v0, $zero, 2f
     lui $a2, 0x6                         # 0x00060000
    lhu $t6, 0x2A($s0)
    li $v0, -0x1
    slti $at, $t6, 0x5
    beq $at, $zero, 1f
     li $a0, 0x4
    b 1f
     li $v0, 0x1
1:
    sll $t8, $v0, 5
    lw $t7, 0x1C($s0)
    lw $t0, 0x18($s0)
    subu $t8, $t8, $v0
    sll $t8, $t8, 13
    lui $at, 0xFFF6                      # 0xFFF60000
    lw $a3, 0x20($s0)
    addu $a2, $t7, $t8
    addu $a1, $t0, $at
    sw $a2, 0x1C($s0)
    jal FigurePlace
     sw $a1, 0x18($s0)
    b 3f
     nop
2:
    ori $a2, $a2, 0xC000
    lw $a1, 0x18($s0)
    lw $a3, 0x20($s0)
    sw $a2, 0x1C($s0)
    jal FigurePlace
     li $a0, 0x4
    lui $a1, %hi(FifthRiderSlideToEdge)
    addiu $a1, $a1, %lo(FifthRiderSlideToEdge)
    jal ObjectSetUpdate
     move $a0, $s0
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x9
3:
    jal FigureShow
     li $a0, 0x4
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80036C14 FifthRiderBesideFirst
# WHAT IT DOES: Loops a clip with the held thing until cue 10, then waits for cue
#   11 with the clip stopped.
# HOW: Cue 11 starts clip 8 and takes its trail away.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderBesideFirst, "ax", @progbits
.globl FifthRiderBesideFirst
FifthRiderBesideFirst:
    lui $v0, %hi(ending_step)
    lhu $v0, %lo(ending_step)($v0)
    addiu $sp, $sp, -0x18
    slti $at, $v0, 0xA
    beq $at, $zero, 1f
     sw $ra, 0x14($sp)
    jal FigurePlayLoop
     li $a0, 0x4
    b 2f
     nop
1:
    li $at, 0xB
    bne $v0, $at, 2f
     lui $a1, %hi(FifthRiderThrownBack)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FifthRiderThrownBack)
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x8
    li $t6, 0x1
    lui $at, %hi(end_trail_off+0x4)
    sb $t6, %lo(end_trail_off+0x4)($at)
2:
    jal FigureShow
     li $a0, 0x4
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80036C8C FifthRiderWaitForFirst
# WHAT IT DOES: Holds still with the held thing until cue 8.
# HOW: Then starts clip 7 with a trail and lowers the held thing.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderWaitForFirst, "ax", @progbits
.globl FifthRiderWaitForFirst
FifthRiderWaitForFirst:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x8
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $a1, %hi(FifthRiderBesideFirst)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FifthRiderBesideFirst)
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x7
    lui $t7, 0xFFE8                      # 0xFFE80000
    lui $at, %hi(ending_held_item+0x4)
    sw $t7, %lo(ending_held_item+0x4)($at)
    lui $at, %hi(end_trail_off+0x4)
    sb $zero, %lo(end_trail_off+0x4)($at)
    li $a0, -0x24
    li $a1, -0x32
    li $a2, 0x4
    jal EndTrailMake
     move $a3, $zero
1:
    jal FigureShow
     li $a0, 0x4
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80036D08 FifthRiderSignalFirst
# WHAT IT DOES: Plays the same clip six times with the held thing.
# HOW: The sixth end gives cue 7 and takes its trail away.
# Entry: self, the rider. Exit: cue 7 in ending_step.
.section .text.FifthRiderSignalFirst, "ax", @progbits
.globl FifthRiderSignalFirst
FifthRiderSignalFirst:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x4
    li $at, 0x1
    bne $v0, $at, 1f
     nop
    lhu $t6, 0x2A($s0)
    li $a0, 0x4
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    slti $at, $t8, 0x6
    beq $at, $zero, 1f
     sh $t7, 0x2A($s0)
    jal FigureStartMotion
     li $a1, 0x6
1:
    lhu $t9, 0x2A($s0)
    li $at, 0x6
    bne $t9, $at, 2f
     move $a0, $s0
    lui $a1, %hi(FifthRiderWaitForFirst)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FifthRiderWaitForFirst)
    sh $zero, 0x2A($s0)
    li $t0, 0x1
    lui $at, %hi(end_trail_off+0x4)
    sb $t0, %lo(end_trail_off+0x4)($at)
    lui $at, %hi(ending_step)
    li $t1, 0x7
    sh $t1, %lo(ending_step)($at)
2:
    jal FigureShow
     li $a0, 0x4
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80036DAC FifthRiderWaitAnswer
# WHAT IT DOES: Shows the held thing and waits for an answer.
# HOW: The clip's end answers cue 4 with 5; cue 6 starts clip 6 with a trail.
# Entry: self, the rider. Exit: cue 5 in ending_step.
.section .text.FifthRiderWaitAnswer, "ax", @progbits
.globl FifthRiderWaitAnswer
FifthRiderWaitAnswer:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x4
    li $at, 0x1
    bne $v0, $at, 1f
     lui $a1, %hi(FifthRiderSignalFirst)
    lui $v0, %hi(ending_step)
    addiu $v0, $v0, %lo(ending_step)
    lhu $t6, 0x0($v0)
    li $at, 0x4
    bne $t6, $at, 1f
     li $t7, 0x5
    sh $t7, 0x0($v0)
1:
    lui $v0, %hi(ending_step)
    addiu $v0, $v0, %lo(ending_step)
    lhu $t8, 0x0($v0)
    li $at, 0x6
    bne $t8, $at, 2f
     nop
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FifthRiderSignalFirst)
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x6
    lui $at, %hi(end_trail_off+0x4)
    sb $zero, %lo(end_trail_off+0x4)($at)
    li $a0, -0x1C
    li $a1, -0x3A
    li $a2, 0x4
    jal EndTrailMake
     move $a3, $zero
2:
    jal FigureShow
     li $a0, 0x4
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80036E58 FifthRiderWaitAfterWalkOn
# WHAT IT DOES: Waits with the held thing until cue 4.
# HOW: Then starts clip 5.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderWaitAfterWalkOn, "ax", @progbits
.globl FifthRiderWaitAfterWalkOn
FifthRiderWaitAfterWalkOn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x4
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x4
    bne $t6, $at, 1f
     lui $a1, %hi(FifthRiderWaitAnswer)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FifthRiderWaitAnswer)
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x5
1:
    jal FigureShow
     li $a0, 0x4
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80036EBC FifthRiderWalkOn
# WHAT IT DOES: Comes on from far down x to 16 with the held thing.
# HOW: Moves 2.25 a frame, gives cue 2 there and starts clip 4.
# Entry: self, the rider. Exit: cue 2 in ending_step.
.section .text.FifthRiderWalkOn, "ax", @progbits
.globl FifthRiderWalkOn
FifthRiderWalkOn:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $t6, 0x18($a0)
    lui $at, 0x2                         # 0x00024000
    ori $at, $at, 0x4000
    lui $v0, 0x10                        # 0x00100000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    move $s0, $a0
    bne $at, $zero, 1f
     sw $a1, 0x18($a0)
    sw $v0, 0x18($a0)
    li $t8, 0x2
    lui $at, %hi(ending_step)
    lui $a1, %hi(FifthRiderWaitAfterWalkOn)
    sh $t8, %lo(ending_step)($at)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FifthRiderWaitAfterWalkOn)
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x4
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x4
    b 2f
     nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x4
    jal FigurePlayLoop
     li $a0, 0x4
2:
    jal FigureShow
     li $a0, 0x4
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80036F6C FifthRiderWaitForStart
# WHAT IT DOES: Waits off the stage for cue 1.
# HOW: Then comes on, and EndDriftMarkInit's object is made.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderWaitForStart, "ax", @progbits
.globl FifthRiderWaitForStart
FifthRiderWaitForStart:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x1
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $a1, %hi(FifthRiderWalkOn)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FifthRiderWalkOn)
    lui $a0, %hi(EndDriftMarkInit)
    addiu $a0, $a0, %lo(EndDriftMarkInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80036FB4 FifthRiderInit
# WHAT IT DOES: Sets the fifth rider up, off the stage down x, holding the thing.
# HOW: Loads character 4 as rider 4 with clip 3, facing up x.
# Entry: self, the rider. Exit: nothing.
.section .text.FifthRiderInit, "ax", @progbits
.globl FifthRiderInit
FifthRiderInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    lui $t6, 0xFE70                      # 0xFE700000
    li $t7, 0x400
    move $s0, $a0
    sw $t6, 0x18($a0)
    sw $zero, 0x1C($a0)
    sw $zero, 0x20($a0)
    sh $zero, 0x24($a0)
    sh $t7, 0x26($a0)
    sh $zero, 0x28($a0)
    sh $zero, 0x2A($a0)
    li $a0, 0x4
    jal FigureInit
     li $a1, 0x4
    li $a0, 0x4
    jal FigureStartMotion
     li $a1, 0x3
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x4
    lh $a1, 0x24($s0)
    lh $a2, 0x26($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x4
    lui $v0, %hi(ending_held_item)
    addiu $v0, $v0, %lo(ending_held_item)
    lui $v1, 0xFFF2                      # 0xFFF20000
    li $t8, 0x4
    li $t9, 0x9
    lui $a1, %hi(FifthRiderWaitForStart)
    sb $t8, 0xD($v0)
    sb $t9, 0xC($v0)
    sw $v1, 0x0($v0)
    sw $v1, 0x4($v0)
    sw $zero, 0x8($v0)
    addiu $a1, $a1, %lo(FifthRiderWaitForStart)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037070 HeldItemDraw
# WHAT IT DOES: Draws the thing a rider holds, a flat picture of 16 by 16.
# HOW: Turns the thing's place by the part of the body that holds it and adds
#   that part's own x and y; its z is the part's alone. The picture itself is
#   not turned. Then loads the palette and the dots and draws two triangles.
# Entry: item, the thing. Exit: nothing.
.section .text.HeldItemDraw, "ax", @progbits
.globl HeldItemDraw
HeldItemDraw:
    addiu $sp, $sp, -0xB8
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    move $a3, $a0
    lbu $a0, 0xD($a0)
    jal FigureFind
     sw $a3, 0xB8($sp)
    lw $a3, 0xB8($sp)
    addiu $a1, $sp, 0x84
    lw $t6, 0x0($a3)
    addiu $a2, $sp, 0x78
    sw $t6, 0x84($sp)
    lw $t7, 0x4($a3)
    nop
    sw $t7, 0x88($sp)
    lw $t8, 0x8($a3)
    nop
    sw $t8, 0x8C($sp)
    lbu $t9, 0xC($a3)
    sw $v0, 0x6C($sp)
    sll $t5, $t9, 5
    addu $a0, $v0, $t5
    jal TurnPoint
     addiu $a0, $a0, 0x148
    lui $t7, %hi(xform_identity)
    addiu $t7, $t7, %lo(xform_identity)
    lw $a3, 0xB8($sp)
    lw $t0, 0x6C($sp)
    lw $at, 0x0($t7)
    lw $t5, 0x4($t7)
    addiu $t6, $sp, 0x94
    sw $at, 0x0($t6)
    sw $t5, 0x4($t6)
    lw $t5, 0xC($t7)
    lw $at, 0x8($t7)
    sw $t5, 0xC($t6)
    sw $at, 0x8($t6)
    lw $at, 0x10($t7)
    lw $t5, 0x14($t7)
    sw $at, 0x10($t6)
    sw $t5, 0x14($t6)
    lw $t5, 0x1C($t7)
    lw $at, 0x18($t7)
    sw $t5, 0x1C($t6)
    sw $at, 0x18($t6)
    lbu $t9, 0xC($a3)
    lw $t5, 0x78($sp)
    sll $t8, $t9, 5
    addu $t6, $t0, $t8
    lw $t7, 0x15C($t6)
    lui $s0, %hi(gfx_next)
    addu $t9, $t7, $t5
    sw $t9, 0xA8($sp)
    lbu $t8, 0xC($a3)
    lw $t9, 0x7C($sp)
    sll $t6, $t8, 5
    addu $t7, $t0, $t6
    lw $t5, 0x160($t7)
    addiu $s0, $s0, %lo(gfx_next)
    addu $t8, $t5, $t9
    sw $t8, 0xAC($sp)
    lbu $t6, 0xC($a3)
    lw $v1, 0x0($s0)
    sll $t7, $t6, 5
    addu $t5, $t0, $t7
    lw $t9, 0x164($t5)
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    lui $t7, %hi(cutout_setup_dl)
    sw $t9, 0xB0($sp)
    addiu $t7, $t7, %lo(cutout_setup_dl)
    lui $t6, 0x600                       # 0x06000000
    lui $a0, %hi(menu_sprites_block)
    sw $t6, 0x0($v1)
    sw $t7, 0x4($v1)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x31
    addiu $a2, $sp, 0x74
    jal SpriteFind
     addiu $a3, $sp, 0x70
    lw $v1, 0x0($s0)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    sw $t9, 0x0($v1)
    lw $t8, 0x70($sp)
    lui $t7, 0xE800                      # 0xE8000000
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t9, 0xF500                      # 0xF5000100
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($s0)
    ori $t9, $t9, 0x100
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    lui $t8, 0x700                       # 0x07000000
    sw $t8, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    ori $t8, $t8, 0xC000
    lui $t9, 0xF000                      # 0xF0000000
    sw $t9, 0x0($v1)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    addiu $a0, $sp, 0x94
    sw $zero, 0x4($v1)
    jal MatrixMake
     sw $t7, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t9, 0x102                       # 0x01020040
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    ori $t9, $t9, 0x40
    sw $t9, 0x0($v1)
    sw $v0, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t6, 0xFD50                      # 0xFD500000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    sw $t6, 0x0($v1)
    lw $t7, 0x74($sp)
    lui $t8, 0x708                       # 0x07080200
    sw $t7, 0x4($v1)
    lw $v1, 0x0($s0)
    ori $t8, $t8, 0x200
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    lui $t9, 0xF550                      # 0xF5500000
    sw $t9, 0x0($v1)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t8, 0x703                       # 0x0703F800
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    ori $t8, $t8, 0xF800
    lui $t9, 0xF300                      # 0xF3000000
    sw $t9, 0x0($v1)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t8, 0x8                         # 0x00080200
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    lui $t9, 0xF540                      # 0xF5400200
    ori $t9, $t9, 0x200
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t5, 0x3                         # 0x0003C03C
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    ori $t5, $t5, 0xC03C
    lui $t7, 0xF200                      # 0xF2000000
    sw $t7, 0x0($v1)
    sw $t5, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t6, %hi(held_item_corners)
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s0)
    lui $t8, 0x400                       # 0x0400103F
    ori $t8, $t8, 0x103F
    addiu $t6, $t6, %lo(held_item_corners)
    sw $t6, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t9, 0x6                         # 0x00060200
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    lui $t5, 0xB106                      # 0xB1060402
    ori $t5, $t5, 0x402
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xB8

# @routine 800373AC HeldItemShow
# WHAT IT DOES: Has the held thing drawn this frame.
# HOW: Puts it on the solid things' drawing list.
# Entry: item, the thing. Exit: nothing.
.section .text.HeldItemShow, "ax", @progbits
.globl HeldItemShow
HeldItemShow:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(scene_draw_lists)
    lui $a1, %hi(HeldItemDraw)
    addiu $a1, $a1, %lo(HeldItemDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_lists)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
