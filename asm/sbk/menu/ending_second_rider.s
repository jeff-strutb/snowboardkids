# The ending: the second rider's part. Each routine is one beat of it, runs once
# a frame and hands over to the next; the last beat stands first in the file.
# The riders wait for each other by the cue number in ending_step.

.set noreorder
.set noat
.set nomacro

# @routine 80035220 SecondRiderFinalPose
# WHAT IT DOES: The second rider's last beat: holds its pose.
# HOW: Plays the clip to its end and stays on it.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderFinalPose, "ax", @progbits
.globl SecondRiderFinalPose
SecondRiderFinalPose:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003524C SecondRiderBeforePose
# WHAT IT DOES: Waits for cue 65, then starts its last pose.
# HOW: Turns down x with clip 91.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderBeforePose, "ax", @progbits
.globl SecondRiderBeforePose
SecondRiderBeforePose:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x41
    bne $t6, $at, 1f
     move $a0, $s0
    lui $a1, %hi(SecondRiderFinalPose)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderFinalPose)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x5B
    li $t7, 0xC00
    sh $t7, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x1
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800352C4 SecondRiderWaitFifth
# WHAT IT DOES: Waits for the fifth rider.
# HOW: Plays the clip to its end and holds it; cue 64 starts clip 90.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderWaitFifth, "ax", @progbits
.globl SecondRiderWaitFifth
SecondRiderWaitFifth:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x40
    bne $t6, $at, 1f
     lui $a1, %hi(SecondRiderBeforePose)
    lw $a0, 0x18($sp)
    addiu $a1, $a1, %lo(SecondRiderBeforePose)
    jal ObjectSetUpdate
     sh $zero, 0x2A($a0)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x5A
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80035320 SecondRiderReactAfterSlide
# WHAT IT DOES: Holds a clip, then starts the next with a picture beside it.
# HOW: 26 frames after the clip has ended it starts clip 89 and shows
#   EndOpenMarkMake's picture.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderReactAfterSlide, "ax", @progbits
.globl SecondRiderReactAfterSlide
SecondRiderReactAfterSlide:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x1
    lw $t6, 0x18($sp)
    lw $a2, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 2f
     lw $ra, 0x14($sp)
    lhu $t7, 0x2A($a2)
    li $at, 0x1A
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($a2)
    lui $a1, %hi(SecondRiderWaitFifth)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(SecondRiderWaitFifth)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x59
    li $a0, 0x53
    jal EndOpenMarkMake
     li $a1, -0x64
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 800353AC SecondRiderPauseAfterSlide
# WHAT IT DOES: Holds a clip for a moment.
# HOW: 20 frames after the clip has ended it starts clip 88.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderPauseAfterSlide, "ax", @progbits
.globl SecondRiderPauseAfterSlide
SecondRiderPauseAfterSlide:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x1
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
    lui $a1, %hi(SecondRiderReactAfterSlide)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(SecondRiderReactAfterSlide)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x58
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8003542C SecondRiderSlideToStop
# WHAT IT DOES: Slides on until its clip has ended, then waits.
# HOW: Moves 1.5 a frame up x while the clip runs; cue 63 starts clip 87.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderSlideToStop, "ax", @progbits
.globl SecondRiderSlideToStop
SecondRiderSlideToStop:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    sw $v0, 0x20($sp)
    jal FigureShow
     li $a0, 0x1
    lw $t6, 0x20($sp)
    lui $at, 0x1                         # 0x00018000
    bne $t6, $zero, 1f
     ori $at, $at, 0x8000
    lw $t7, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addu $a1, $t7, $at
    sw $a1, 0x18($s0)
    jal FigurePlace
     li $a0, 0x1
1:
    lui $t9, %hi(ending_step)
    lhu $t9, %lo(ending_step)($t9)
    li $at, 0x3F
    bne $t9, $at, 2f
     move $a0, $s0
    lui $a1, %hi(SecondRiderPauseAfterSlide)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderPauseAfterSlide)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x57
2:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800354BC SecondRiderSpringBack
# WHAT IT DOES: Is thrown back up x in an arc.
# HOW: Moves 7.4 a frame up x, 8 a frame up for 5 frames and down after that. The
#   clip's end starts clip 93.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderSpringBack, "ax", @progbits
.globl SecondRiderSpringBack
SecondRiderSpringBack:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    sw $v0, 0x20($sp)
    lhu $v1, 0x2A($s0)
    li $a0, 0x1
    slti $at, $v1, 0x5
    beq $at, $zero, 1f
     addiu $t1, $v1, 0x1
    b 2f
     li $v0, 0x1
1:
    li $v0, -0x1
2:
    lw $t6, 0x18($s0)
    lw $t8, 0x1C($s0)
    lui $at, 0x7                         # 0x00076000
    ori $at, $at, 0x6000
    sll $t9, $v0, 19
    lw $a3, 0x20($s0)
    addu $a1, $t6, $at
    addu $a2, $t8, $t9
    sw $a1, 0x18($s0)
    sw $a2, 0x1C($s0)
    jal FigurePlace
     sh $t1, 0x2A($s0)
    jal FigureShow
     li $a0, 0x1
    lw $t2, 0x20($sp)
    li $at, 0x1
    bne $t2, $at, 3f
     move $a0, $s0
    lui $a1, %hi(SecondRiderSlideToStop)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderSlideToStop)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x5D
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8003556C SecondRiderRush
# WHAT IT DOES: Rushes down x until cue 60.
# HOW: Moves 10.5 a frame. The cue starts clip 92 and takes its trail away.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderRush, "ax", @progbits
.globl SecondRiderRush
SecondRiderRush:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x1
    lw $t6, 0x18($s0)
    lui $at, 0xFFF5                      # 0xFFF58000
    ori $at, $at, 0x8000
    addu $t7, $t6, $at
    sw $t7, 0x18($s0)
    lui $t8, %hi(ending_step)
    lhu $t8, %lo(ending_step)($t8)
    li $at, 0x3C
    bne $t8, $at, 1f
     move $a0, $s0
    lui $a1, %hi(SecondRiderSpringBack)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderSpringBack)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x5C
    li $t9, 0x1
    lui $at, %hi(end_trail_off+0x1)
    sb $t9, %lo(end_trail_off+0x1)($at)
1:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80035600 SecondRiderRideInPlace
# WHAT IT DOES: Rides in place until cue 58.
# HOW: The clip loops.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderRideInPlace, "ax", @progbits
.globl SecondRiderRideInPlace
SecondRiderRideInPlace:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x3A
    bne $t6, $at, 1f
     lui $a1, %hi(SecondRiderRush)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderRush)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003564C SecondRiderPullAhead
# WHAT IT DOES: Rides up x to 288, out ahead.
# HOW: Moves 2.25 a frame.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderPullAhead, "ax", @progbits
.globl SecondRiderPullAhead
SecondRiderPullAhead:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x1
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x00024000
    ori $at, $at, 0x4000
    lui $v0, 0x120                       # 0x01200000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(SecondRiderRideInPlace)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(SecondRiderRideInPlace)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800356C8 SecondRiderRideBeside
# WHAT IT DOES: Rides in place until cue 56.
# HOW: The clip loops.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderRideBeside, "ax", @progbits
.globl SecondRiderRideBeside
SecondRiderRideBeside:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x38
    bne $t6, $at, 1f
     lui $a1, %hi(SecondRiderPullAhead)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderPullAhead)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80035714 SecondRiderSpeedInFromRight
# WHAT IT DOES: Rides in from far up x to 256.
# HOW: Moves 4.5 a frame down x and gives cue 55 there.
# Entry: self, the rider. Exit: cue 55 in ending_step.
.section .text.SecondRiderSpeedInFromRight, "ax", @progbits
.globl SecondRiderSpeedInFromRight
SecondRiderSpeedInFromRight:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x1
    lw $t6, 0x18($s0)
    lui $at, 0xFFFB                      # 0xFFFB8000
    ori $at, $at, 0x8000
    addu $a1, $t6, $at
    lui $at, 0x100                       # 0x01000001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0x100                       # 0x01000000
    lui $a1, %hi(SecondRiderRideBeside)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(SecondRiderRideBeside)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t9, 0x37
    lui $at, %hi(ending_step)
    sh $t9, %lo(ending_step)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800357A4 SecondRiderReenterAtSpeed
# WHAT IT DOES: Waits off the stage for cue 54.
# HOW: Then stands at x 400.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderReenterAtSpeed, "ax", @progbits
.globl SecondRiderReenterAtSpeed
SecondRiderReenterAtSpeed:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x36
    sw $ra, 0x14($sp)
    bne $t6, $at, 1f
     sw $a0, 0x18($sp)
    lui $a1, %hi(SecondRiderSpeedInFromRight)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderSpeedInFromRight)
    lw $t8, 0x18($sp)
    lui $t7, 0x190                       # 0x01900000
    sw $t7, 0x18($t8)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800357E8 SecondRiderChaseOff
# WHAT IT DOES: Rides off the stage down x.
# HOW: Moves 4.5 a frame to -400 and gives cue 51 there.
# Entry: self, the rider. Exit: cue 51 in ending_step.
.section .text.SecondRiderChaseOff, "ax", @progbits
.globl SecondRiderChaseOff
SecondRiderChaseOff:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x1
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
    lui $a1, %hi(SecondRiderReenterAtSpeed)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(SecondRiderReenterAtSpeed)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t9, 0x33
    lui $at, %hi(ending_step)
    sh $t9, %lo(ending_step)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80035878 SecondRiderTurnToChase
# WHAT IT DOES: Waits for cue 50, then rides.
# HOW: While its clip runs it is kept at z 0. The cue turns it down x with clip 82
#   and a trail. It clears the first rider's flag, not its own: a slip of the
#   original.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderTurnToChase, "ax", @progbits
.globl SecondRiderTurnToChase
SecondRiderTurnToChase:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    bne $v0, $zero, 1f
     nop
    sw $zero, 0x20($s0)
1:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x32
    bne $t6, $at, 2f
     move $a0, $s0
    lui $a1, %hi(SecondRiderChaseOff)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderChaseOff)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x52
    li $t7, 0xC00
    sh $t7, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x1
    lui $at, %hi(end_trail_off)
    sb $zero, %lo(end_trail_off)($at)
    li $a0, 0x13
    li $a1, -0x3A
    li $a2, 0x1
    jal EndTrailMake
     li $a3, 0x1
2:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003592C SecondRiderStandUntilLeap
# WHAT IT DOES: Stands until cue 48.
# HOW: Then starts clip 81 with a picture over its head.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderStandUntilLeap, "ax", @progbits
.globl SecondRiderStandUntilLeap
SecondRiderStandUntilLeap:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigureShow
     li $a0, 0x1
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x30
    bne $t6, $at, 1f
     lui $a1, %hi(SecondRiderTurnToChase)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderTurnToChase)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x51
    li $a0, 0x6
    li $a1, -0x40
    li $a2, 0x1
    jal EndBurstMake
     move $a3, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80035990 SecondRiderStepBack
# WHAT IT DOES: Moves up x while its clip runs.
# HOW: Moves 2 a frame. 10 frames after the clip has ended it gives cue 47.
# Entry: self, the rider. Exit: cue 47 in ending_step.
.section .text.SecondRiderStepBack, "ax", @progbits
.globl SecondRiderStepBack
SecondRiderStepBack:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    li $at, 0x1
    bne $v0, $at, 1f
     nop
    lhu $t6, 0x2A($s0)
    li $at, 0xA
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 2f
     sh $t7, 0x2A($s0)
    lui $a1, %hi(SecondRiderStandUntilLeap)
    sh $zero, 0x2A($s0)
    addiu $a1, $a1, %lo(SecondRiderStandUntilLeap)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t9, 0x2F
    lui $at, %hi(ending_step)
    b 2f
     sh $t9, %lo(ending_step)($at)
1:
    lw $t0, 0x18($s0)
    lui $at, 0x2                         # 0x00020000
    addu $t1, $t0, $at
    sw $t1, 0x18($s0)
2:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80035A2C SecondRiderStandBeforeStep
# WHAT IT DOES: Stands until 20 frames after cue 46.
# HOW: Then starts clip 80.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderStandBeforeStep, "ax", @progbits
.globl SecondRiderStandBeforeStep
SecondRiderStandBeforeStep:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigureShow
     li $a0, 0x1
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    lw $a2, 0x18($sp)
    li $at, 0x2E
    bne $t6, $at, 2f
     lw $ra, 0x14($sp)
    lhu $t7, 0x2A($a2)
    li $at, 0x14
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($a2)
    lui $a1, %hi(SecondRiderStepBack)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(SecondRiderStepBack)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x50
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80035AA4 SecondRiderFinishClipAfterCreep
# WHAT IT DOES: Plays a clip to its end.
# HOW: The end goes on to standing.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderFinishClipAfterCreep, "ax", @progbits
.globl SecondRiderFinishClipAfterCreep
SecondRiderFinishClipAfterCreep:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    sw $a0, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x1
    lw $t6, 0x18($sp)
    li $at, 0x1
    bne $t6, $at, 1f
     lui $a1, %hi(SecondRiderStandBeforeStep)
    lw $a0, 0x20($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderStandBeforeStep)
    lw $t7, 0x20($sp)
    nop
    sh $zero, 0x2A($t7)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80035AFC SecondRiderCreepUp
# WHAT IT DOES: Creeps up x until cue 45.
# HOW: Moves a sixth a frame. The cue starts clip 79 with a picture over its head.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderCreepUp, "ax", @progbits
.globl SecondRiderCreepUp
SecondRiderCreepUp:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    lw $t6, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addiu $a1, $t6, 0x2800
    sw $a1, 0x18($s0)
    jal FigurePlace
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lui $t8, %hi(ending_step)
    lhu $t8, %lo(ending_step)($t8)
    li $at, 0x2D
    bne $t8, $at, 1f
     move $a0, $s0
    lui $a1, %hi(SecondRiderFinishClipAfterCreep)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderFinishClipAfterCreep)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x4F
    li $a0, 0x8
    li $a1, -0x40
    li $a2, 0x1
    jal EndBurstMake
     move $a3, $zero
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80035B88 SecondRiderRideUntilCreep
# WHAT IT DOES: Rides in place until cue 43.
# HOW: Then starts clip 77 and makes EndJumpMarkInit's object.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderRideUntilCreep, "ax", @progbits
.globl SecondRiderRideUntilCreep
SecondRiderRideUntilCreep:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x2B
    bne $t6, $at, 1f
     lui $a1, %hi(SecondRiderCreepUp)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderCreepUp)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x4D
    lui $a0, %hi(EndJumpMarkInit)
    addiu $a0, $a0, %lo(EndJumpMarkInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80035BF4 SecondRiderBurstIn
# WHAT IT DOES: Bursts in from far down x to -96.
# HOW: Moves 18 a frame and gives cue 42 there.
# Entry: self, the rider. Exit: cue 42 in ending_step.
.section .text.SecondRiderBurstIn, "ax", @progbits
.globl SecondRiderBurstIn
SecondRiderBurstIn:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x1
    lw $t6, 0x18($s0)
    lui $at, 0x12                        # 0x00120000
    lui $v0, 0xFFA0                      # 0xFFA00000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(SecondRiderRideUntilCreep)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(SecondRiderRideUntilCreep)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t8, 0x2A
    lui $at, %hi(ending_step)
    sh $t8, %lo(ending_step)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80035C78 SecondRiderReenterBehind
# WHAT IT DOES: Waits off the stage for cue 41.
# HOW: Then starts clip 76 at z 10.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderReenterBehind, "ax", @progbits
.globl SecondRiderReenterBehind
SecondRiderReenterBehind:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x29
    sw $ra, 0x14($sp)
    bne $t6, $at, 1f
     sw $a0, 0x18($sp)
    lui $a1, %hi(SecondRiderBurstIn)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderBurstIn)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x4C
    lw $t8, 0x18($sp)
    lui $t7, 0xA                         # 0x000A0000
    sw $t7, 0x20($t8)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80035CC8 SecondRiderDropOff
# WHAT IT DOES: Drops back off the stage down x.
# HOW: Moves 2 a frame to -400 and gives cue 18 there.
# Entry: self, the rider. Exit: cue 18 in ending_step.
.section .text.SecondRiderDropOff, "ax", @progbits
.globl SecondRiderDropOff
SecondRiderDropOff:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $t6, 0x18($a0)
    lui $at, 0xFFFE                      # 0xFFFE0000
    addu $t7, $t6, $at
    move $s0, $a0
    sw $t7, 0x18($a0)
    lw $a3, 0x20($s0)
    lw $a2, 0x1C($s0)
    lw $a1, 0x18($s0)
    jal FigurePlace
     li $a0, 0x1
    lw $t8, 0x18($s0)
    lui $at, 0xFE70                      # 0xFE700001
    ori $at, $at, 0x1
    slt $at, $t8, $at
    beq $at, $zero, 1f
     li $t9, 0x12
    lui $at, %hi(ending_step)
    sh $t9, %lo(ending_step)($at)
    lui $t0, 0xFE70                      # 0xFE700000
    lui $a1, %hi(SecondRiderReenterBehind)
    sw $t0, 0x18($s0)
    addiu $a1, $a1, %lo(SecondRiderReenterBehind)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    jal FigurePlayLoop
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80035D54 SecondRiderRideBehind
# WHAT IT DOES: Rides in place for 50 frames.
# HOW: The clip loops.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderRideBehind, "ax", @progbits
.globl SecondRiderRideBehind
SecondRiderRideBehind:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lw $a2, 0x18($sp)
    li $at, 0x32
    lhu $t6, 0x2A($a2)
    move $a0, $a2
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(SecondRiderDropOff)
    sh $zero, 0x2A($a2)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderDropOff)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80035DB4 SecondRiderSpeedIn
# WHAT IT DOES: Rides in from far down x to -88.
# HOW: Moves 6 a frame.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderSpeedIn, "ax", @progbits
.globl SecondRiderSpeedIn
SecondRiderSpeedIn:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x1
    lw $t6, 0x18($s0)
    lui $at, 0x6                         # 0x00060000
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addu $a1, $t6, $at
    sw $a1, 0x18($s0)
    jal FigurePlace
     li $a0, 0x1
    lw $t8, 0x18($s0)
    lui $v0, 0xFFA8                      # 0xFFA80000
    slt $at, $t8, $v0
    bne $at, $zero, 1f
     move $a0, $s0
    lui $a1, %hi(SecondRiderRideBehind)
    sw $v0, 0x18($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderRideBehind)
1:
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80035E28 SecondRiderReenter
# WHAT IT DOES: Waits off the stage for cue 17.
# HOW: Then stands at x -400 facing up x, riding.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderReenter, "ax", @progbits
.globl SecondRiderReenter
SecondRiderReenter:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    li $at, 0x11
    move $s0, $a0
    bne $t6, $at, 1f
     sw $ra, 0x1C($sp)
    lui $a1, 0xFE70                      # 0xFE700000
    li $t7, 0x400
    sw $a1, 0x18($a0)
    sh $t7, 0x26($a0)
    lw $a3, 0x20($s0)
    lw $a2, 0x1C($s0)
    jal FigurePlace
     li $a0, 0x1
    lh $a1, 0x24($s0)
    lh $a2, 0x26($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x1
    lui $a1, %hi(SecondRiderSpeedIn)
    addiu $a1, $a1, %lo(SecondRiderSpeedIn)
    jal ObjectSetUpdate
     move $a0, $s0
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x1F
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80035EA8 SecondRiderSpeedOff
# WHAT IT DOES: Rides off the stage up x.
# HOW: Moves 6 a frame to 400 and gives cue 15 there.
# Entry: self, the rider. Exit: cue 15 in ending_step.
.section .text.SecondRiderSpeedOff, "ax", @progbits
.globl SecondRiderSpeedOff
SecondRiderSpeedOff:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x1
    lw $t6, 0x18($s0)
    lui $at, 0x6                         # 0x00060000
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addu $a1, $t6, $at
    sw $a1, 0x18($s0)
    jal FigurePlace
     li $a0, 0x1
    lw $t8, 0x18($s0)
    lui $v0, 0x190                       # 0x01900000
    slt $at, $t8, $v0
    bne $at, $zero, 1f
     move $a0, $s0
    lui $a1, %hi(SecondRiderReenter)
    sw $v0, 0x18($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderReenter)
    li $t9, 0xF
    lui $at, %hi(ending_step)
    sh $t9, %lo(ending_step)($at)
1:
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80035F28 SecondRiderReadyToRide
# WHAT IT DOES: Waits for cue 14.
# HOW: Then rides with clip 31.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderReadyToRide, "ax", @progbits
.globl SecondRiderReadyToRide
SecondRiderReadyToRide:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x1
    jal FigureShow
     li $a0, 0x1
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0xE
    bne $t6, $at, 1f
     lui $a1, %hi(SecondRiderSpeedOff)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderSpeedOff)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x1F
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80035F80 SecondRiderPrepareToRide
# WHAT IT DOES: Holds a clip for a moment.
# HOW: 12 frames after the clip has ended it starts clip 21 and makes
#   EndSwingMarkInit's object.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderPrepareToRide, "ax", @progbits
.globl SecondRiderPrepareToRide
SecondRiderPrepareToRide:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    lw $a2, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 1f
     nop
    lhu $t6, 0x2A($a2)
    li $at, 0xC
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(SecondRiderReadyToRide)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(SecondRiderReadyToRide)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x15
    lui $a0, %hi(EndSwingMarkInit)
    addiu $a0, $a0, %lo(EndSwingMarkInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
1:
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003600C SecondRiderSignalFirst
# WHAT IT DOES: Plays the same clip three times.
# HOW: The third end gives cue 13 and starts clip 20 with a picture over its head.
# Entry: self, the rider. Exit: cue 13 in ending_step.
.section .text.SecondRiderSignalFirst, "ax", @progbits
.globl SecondRiderSignalFirst
SecondRiderSignalFirst:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    lw $a2, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 2f
     nop
    lhu $t6, 0x2A($a2)
    li $a0, 0x1
    addiu $t7, $t6, 0x1
    andi $v0, $t7, 0xFFFF
    slti $at, $v0, 0x3
    beq $at, $zero, 1f
     sh $t7, 0x2A($a2)
    li $a1, 0x13
    jal FigureStartMotion
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
    lhu $v0, 0x2A($a2)
    nop
1:
    li $at, 0x3
    bne $v0, $at, 2f
     li $t8, 0xD
    sh $zero, 0x2A($a2)
    lui $at, %hi(ending_step)
    lui $a1, %hi(SecondRiderPrepareToRide)
    sh $t8, %lo(ending_step)($at)
    addiu $a1, $a1, %lo(SecondRiderPrepareToRide)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x14
    li $a0, 0x8
    li $a1, -0x40
    li $a2, 0x1
    jal EndBurstMake
     move $a3, $zero
2:
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800360CC SecondRiderBeforeSignal
# WHAT IT DOES: Plays a clip to its end.
# HOW: The end starts clip 19.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderBeforeSignal, "ax", @progbits
.globl SecondRiderBeforeSignal
SecondRiderBeforeSignal:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    li $at, 0x1
    bne $v0, $at, 1f
     lui $a1, %hi(SecondRiderSignalFirst)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderSignalFirst)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x13
1:
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003611C SecondRiderWatch
# WHAT IT DOES: Watches for 70 frames.
# HOW: Then starts clip 18 with EndLongMarkMake's picture.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderWatch, "ax", @progbits
.globl SecondRiderWatch
SecondRiderWatch:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    lw $a2, 0x18($sp)
    li $at, 0x46
    lhu $t6, 0x2A($a2)
    move $a0, $a2
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(SecondRiderBeforeSignal)
    sh $zero, 0x2A($a2)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderBeforeSignal)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x12
    li $a0, -0xB
    li $a1, -0x58
    jal EndLongMarkMake
     li $a2, 0x1
1:
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80036198 SecondRiderSlideForward
# WHAT IT DOES: Slides down z and waits for cue 12.
# HOW: Moves 6 a frame down z while the clip runs; the cue starts clip 17.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderSlideForward, "ax", @progbits
.globl SecondRiderSlideForward
SecondRiderSlideForward:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x1
    bne $v0, $zero, 1f
     lui $at, 0xFFFA                      # 0xFFFA0000
    lw $t6, 0x20($s0)
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    addu $a3, $t6, $at
    sw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x1
1:
    lui $t8, %hi(ending_step)
    lhu $t8, %lo(ending_step)($t8)
    li $at, 0xC
    bne $t8, $at, 2f
     move $a0, $s0
    lui $a1, %hi(SecondRiderWatch)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderWatch)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x11
2:
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80036218 SecondRiderRunIn
# WHAT IT DOES: Comes in from far down x until cue 11.
# HOW: Moves 3.58 a frame. The cue starts clip 16 with a picture over its head.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderRunIn, "ax", @progbits
.globl SecondRiderRunIn
SecondRiderRunIn:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $t6, 0x18($a0)
    lui $at, 0x3                         # 0x00039435
    ori $at, $at, 0x9435
    addu $t7, $t6, $at
    sw $t7, 0x18($a0)
    lui $t8, %hi(ending_step)
    lhu $t8, %lo(ending_step)($t8)
    li $at, 0xB
    bne $t8, $at, 1f
     move $s0, $a0
    lui $a1, %hi(SecondRiderSlideForward)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderSlideForward)
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0x10
    li $a0, 0xA
    li $a1, -0x40
    li $a2, 0x1
    jal EndBurstMake
     move $a3, $zero
    b 2f
     nop
1:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x1
    jal FigurePlayLoop
     li $a0, 0x1
2:
    jal FigureShow
     li $a0, 0x1
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800362B4 SecondRiderWaitForStart
# WHAT IT DOES: Waits off the stage for cue 9.
# HOW: Looks at ending_step each frame.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderWaitForStart, "ax", @progbits
.globl SecondRiderWaitForStart
SecondRiderWaitForStart:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x9
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $a1, %hi(SecondRiderRunIn)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondRiderRunIn)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800362E8 SecondRiderInit
# WHAT IT DOES: Sets the second rider up, off the stage down x.
# HOW: Loads character 1 as rider 1 with clip 15, facing up x.
# Entry: self, the rider. Exit: nothing.
.section .text.SecondRiderInit, "ax", @progbits
.globl SecondRiderInit
SecondRiderInit:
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
    li $a0, 0x1
    jal FigureInit
     li $a1, 0x1
    li $a0, 0x1
    jal FigureStartMotion
     li $a1, 0xF
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x1
    lh $a1, 0x24($s0)
    lh $a2, 0x26($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x1
    lui $a1, %hi(SecondRiderWaitForStart)
    addiu $a1, $a1, %lo(SecondRiderWaitForStart)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
