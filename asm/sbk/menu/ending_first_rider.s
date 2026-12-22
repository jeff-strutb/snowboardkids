# The ending: the first rider's part. Each routine is one beat of it, runs once
# a frame and hands over to the next; the last beat stands first in the file.
# The riders wait for each other by the cue number in ending_step.

.set noreorder
.set noat
.set nomacro

# @routine 80032A80 FirstRiderEmpty
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Returns.
# Entry: nothing. Exit: nothing.
.section .text.FirstRiderEmpty, "ax", @progbits
.globl FirstRiderEmpty
FirstRiderEmpty:
    jr $ra
     nop

# @routine 80032A88 FirstRiderFinalPose
# WHAT IT DOES: The first rider's last beat: holds its pose and ends the scene.
# HOW: Plays the clip to its end. After 150 frames it gives the last cue; the count
#   then stays.
# Entry: self, the rider. Exit: cue 66 in ending_step.
.section .text.FirstRiderFinalPose, "ax", @progbits
.globl FirstRiderFinalPose
FirstRiderFinalPose:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a1, $a0
    sw $a1, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $a1, 0x18($sp)
    nop
    lhu $v0, 0x2A($a1)
    nop
    slti $at, $v0, 0x96
    beq $at, $zero, 1f
     addiu $t6, $v0, 0x1
    andi $t7, $t6, 0xFFFF
    li $at, 0x96
    bne $t7, $at, 1f
     sh $t6, 0x2A($a1)
    li $t8, 0x42
    lui $at, %hi(ending_step)
    sh $t8, %lo(ending_step)($at)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80032AF0 FirstRiderHoldBeforePose
# WHAT IT DOES: Holds a clip, then starts the last pose.
# HOW: 65 frames after the clip has ended it turns to face down x and starts clip
#   86.
# Entry: self, the rider. Exit: cue 65 in ending_step.
.section .text.FirstRiderHoldBeforePose, "ax", @progbits
.globl FirstRiderHoldBeforePose
FirstRiderHoldBeforePose:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     move $a0, $zero
    sw $v0, 0x20($sp)
    jal FigureShow
     move $a0, $zero
    lw $t6, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 2f
     lw $ra, 0x1C($sp)
    lhu $t7, 0x2A($s0)
    li $at, 0x41
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($s0)
    lui $a1, %hi(FirstRiderFinalPose)
    sh $zero, 0x2A($s0)
    addiu $a1, $a1, %lo(FirstRiderFinalPose)
    jal ObjectSetUpdate
     move $a0, $s0
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x56
    li $t0, 0x41
    lui $at, %hi(ending_step)
    sh $t0, %lo(ending_step)($at)
    li $t1, 0xC00
    sh $t1, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a3, 0x28($s0)
    lh $a1, 0x24($s0)
    jal FigureTurn
     move $a0, $zero
1:
    lw $ra, 0x1C($sp)
2:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80032B94 FirstRiderWaitFifth
# WHAT IT DOES: Waits for the fifth rider.
# HOW: Plays the clip to its end and holds it; cue 64 starts clip 85.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderWaitFifth, "ax", @progbits
.globl FirstRiderWaitFifth
FirstRiderWaitFifth:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x40
    bne $t6, $at, 1f
     lui $a1, %hi(FirstRiderHoldBeforePose)
    lw $a0, 0x18($sp)
    addiu $a1, $a1, %lo(FirstRiderHoldBeforePose)
    jal ObjectSetUpdate
     sh $zero, 0x2A($a0)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x55
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80032BF0 FirstRiderReactAfterSlide
# WHAT IT DOES: Holds a clip, then starts the next with a picture beside it.
# HOW: 30 frames after the clip has ended it starts clip 84 and shows
#   EndOpenMarkMake's picture.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderReactAfterSlide, "ax", @progbits
.globl FirstRiderReactAfterSlide
FirstRiderReactAfterSlide:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
    lw $a2, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 1f
     nop
    lhu $t6, 0x2A($a2)
    li $at, 0x1E
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(FirstRiderWaitFifth)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(FirstRiderWaitFifth)
    jal ObjectSetUpdate
     move $a0, $a2
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x54
    li $a0, 0xA
    jal EndOpenMarkMake
     li $a1, -0x64
1:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80032C74 FirstRiderPauseAfterSlide
# WHAT IT DOES: Holds a clip for a moment.
# HOW: 20 frames after the clip has ended it starts clip 83.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderPauseAfterSlide, "ax", @progbits
.globl FirstRiderPauseAfterSlide
FirstRiderPauseAfterSlide:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x20($sp)
    jal FigurePlayOnce
     move $a0, $zero
    sw $v0, 0x18($sp)
    jal FigureShow
     move $a0, $zero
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
    lui $a1, %hi(FirstRiderReactAfterSlide)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(FirstRiderReactAfterSlide)
    jal ObjectSetUpdate
     move $a0, $a2
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x53
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80032CF4 FirstRiderSlideToStop
# WHAT IT DOES: Slides on until its clip has ended, then waits.
# HOW: Moves 1.5 a frame up x while the clip runs; cue 63 starts clip 34.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderSlideToStop, "ax", @progbits
.globl FirstRiderSlideToStop
FirstRiderSlideToStop:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     move $a0, $zero
    bne $v0, $zero, 1f
     lui $at, 0x1                         # 0x00018000
    lw $t6, 0x18($s0)
    ori $at, $at, 0x8000
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addu $a1, $t6, $at
    sw $a1, 0x18($s0)
    jal FigurePlace
     move $a0, $zero
1:
    lui $t8, %hi(ending_step)
    lhu $t8, %lo(ending_step)($t8)
    li $at, 0x3F
    bne $t8, $at, 2f
     move $a0, $s0
    lui $a1, %hi(FirstRiderPauseAfterSlide)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderPauseAfterSlide)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x22
2:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80032D7C FirstRiderSpringBack
# WHAT IT DOES: Is thrown back up x in an arc.
# HOW: Moves 8 a frame up x, 8 a frame up for 5 frames and down after that. The
#   second frame gives cue 60, the clip's end starts clip 33.
# Entry: self, the rider. Exit: cue 60 in ending_step.
.section .text.FirstRiderSpringBack, "ax", @progbits
.globl FirstRiderSpringBack
FirstRiderSpringBack:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     move $a0, $zero
    sw $v0, 0x20($sp)
    lhu $v1, 0x2A($s0)
    li $v0, -0x1
    slti $at, $v1, 0x5
    beq $at, $zero, 1f
     addiu $t1, $v1, 0x1
    b 1f
     li $v0, 0x1
1:
    lw $t6, 0x18($s0)
    lw $t8, 0x1C($s0)
    lui $at, 0x8                         # 0x00080000
    sll $t9, $v0, 19
    addu $t7, $t6, $at
    li $at, 0x2
    andi $t2, $t1, 0xFFFF
    addu $t0, $t8, $t9
    sw $t7, 0x18($s0)
    sw $t0, 0x1C($s0)
    bne $t2, $at, 2f
     sh $t1, 0x2A($s0)
    li $t3, 0x3C
    lui $at, %hi(ending_step)
    sh $t3, %lo(ending_step)($at)
2:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $t4, 0x20($sp)
    li $at, 0x1
    bne $t4, $at, 3f
     move $a0, $s0
    lui $a1, %hi(FirstRiderSlideToStop)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderSlideToStop)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x21
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80032E48 FirstRiderRush
# WHAT IT DOES: Rushes down x until cue 59.
# HOW: Moves 9 a frame. The cue starts clip 32, turns it down x and takes its trail
#   away.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderRush, "ax", @progbits
.globl FirstRiderRush
FirstRiderRush:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lui $at, 0xFFF7                      # 0xFFF70000
    addu $t7, $t6, $at
    sw $t7, 0x18($s0)
    lui $t8, %hi(ending_step)
    lhu $t8, %lo(ending_step)($t8)
    li $at, 0x3B
    bne $t8, $at, 1f
     move $a0, $s0
    lui $a1, %hi(FirstRiderSpringBack)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderSpringBack)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x20
    li $t9, 0xC00
    sh $t9, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     move $a0, $zero
    li $t0, 0x1
    lui $at, %hi(end_trail_off)
    sb $t0, %lo(end_trail_off)($at)
1:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80032EF0 FirstRiderRideInPlace
# WHAT IT DOES: Rides in place until cue 58.
# HOW: The clip loops; nothing moves but the background.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderRideInPlace, "ax", @progbits
.globl FirstRiderRideInPlace
FirstRiderRideInPlace:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x3A
    bne $t6, $at, 1f
     lui $a1, %hi(FirstRiderRush)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderRush)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80032F3C FirstRiderSlowBackground
# WHAT IT DOES: Rides in place while the background slows down.
# HOW: Takes 1 off the background's speed every 15 frames. Once it is 2, 16 more
#   frames give cue 57.
# Entry: self, the rider. Exit: cue 57 in ending_step.
.section .text.FirstRiderSlowBackground, "ax", @progbits
.globl FirstRiderSlowBackground
FirstRiderSlowBackground:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayLoop
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $a2, 0x18($sp)
    lui $v1, %hi(backdrop_speed)
    lhu $t6, 0x2A($a2)
    addiu $v1, $v1, %lo(backdrop_speed)
    addiu $t7, $t6, 0x1
    sh $t7, 0x2A($a2)
    lbu $v0, 0x0($v1)
    andi $t8, $t7, 0xFFFF
    slti $at, $v0, 0x3
    bne $at, $zero, 1f
     li $at, 0xF
    div $zero, $t8, $at
    addiu $t0, $v0, -0x1
    andi $t1, $t0, 0xFF
    li $at, 0x2
    mfhi $t9
    bne $t9, $zero, 3f
     lw $ra, 0x14($sp)
    bne $t1, $at, 2f
     sb $t0, 0x0($v1)
    b 2f
     sh $zero, 0x2A($a2)
1:
    lhu $t2, 0x2A($a2)
    li $at, 0x10
    bne $t2, $at, 2f
     move $a0, $a2
    lui $a1, %hi(FirstRiderRideInPlace)
    sh $zero, 0x2A($a2)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderRideInPlace)
    li $t3, 0x39
    lui $at, %hi(ending_step)
    sh $t3, %lo(ending_step)($at)
2:
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80032FF0 FirstRiderPullAhead
# WHAT IT DOES: Rides up x to 80.
# HOW: Moves 2.25 a frame and stops there.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderPullAhead, "ax", @progbits
.globl FirstRiderPullAhead
FirstRiderPullAhead:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x00024000
    ori $at, $at, 0x4000
    lui $v0, 0x50                        # 0x00500000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(FirstRiderSlowBackground)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(FirstRiderSlowBackground)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003306C FirstRiderRideBeside
# WHAT IT DOES: Rides in place until cue 55, and a moment longer.
# HOW: 30 frames after cue 55 it gives cue 56.
# Entry: self, the rider. Exit: cue 56 in ending_step.
.section .text.FirstRiderRideBeside, "ax", @progbits
.globl FirstRiderRideBeside
FirstRiderRideBeside:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayLoop
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    lw $a2, 0x18($sp)
    li $at, 0x37
    bne $t6, $at, 2f
     lw $ra, 0x14($sp)
    lhu $t7, 0x2A($a2)
    li $at, 0x1E
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($a2)
    lui $a1, %hi(FirstRiderPullAhead)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(FirstRiderPullAhead)
    jal ObjectSetUpdate
     move $a0, $a2
    li $t0, 0x38
    lui $at, %hi(ending_step)
    sh $t0, %lo(ending_step)($at)
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800330EC FirstRiderSpeedInFromRight
# WHAT IT DOES: Rides in from far up x to -32.
# HOW: Moves 4.5 a frame down x. Past 208 it answers cue 52 with 53.
# Entry: self, the rider. Exit: cue 53 in ending_step.
.section .text.FirstRiderSpeedInFromRight, "ax", @progbits
.globl FirstRiderSpeedInFromRight
FirstRiderSpeedInFromRight:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lui $at, 0xFFFB                      # 0xFFFB8000
    ori $at, $at, 0x8000
    addu $a1, $t6, $at
    lui $at, 0xFFE0                      # 0xFFE00001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xFFE0                      # 0xFFE00000
    lui $a1, %hi(FirstRiderRideBeside)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(FirstRiderRideBeside)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    b 3f
     lw $a2, 0x1C($s0)
1:
    lui $at, 0xD0                        # 0x00D00001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 2f
     lui $v0, %hi(ending_step)
    addiu $v0, $v0, %lo(ending_step)
    lhu $t9, 0x0($v0)
    li $at, 0x34
    bne $t9, $at, 2f
     li $t0, 0x35
    sh $t0, 0x0($v0)
    lw $a1, 0x18($s0)
    nop
2:
    lw $a2, 0x1C($s0)
3:
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800331A8 FirstRiderReenterAtSpeed
# WHAT IT DOES: Waits off the stage for cue 52.
# HOW: Then stands at x 400 and gets its trail.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderReenterAtSpeed, "ax", @progbits
.globl FirstRiderReenterAtSpeed
FirstRiderReenterAtSpeed:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x34
    sw $ra, 0x14($sp)
    bne $t6, $at, 1f
     sw $a0, 0x18($sp)
    lui $a1, %hi(FirstRiderSpeedInFromRight)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderSpeedInFromRight)
    lw $v0, 0x18($sp)
    lui $t7, 0x190                       # 0x01900000
    lui $at, %hi(end_trail_off)
    sw $t7, 0x18($v0)
    sw $zero, 0x20($v0)
    sb $zero, %lo(end_trail_off)($at)
    li $a0, 0x1C
    li $a1, -0x30
    move $a2, $zero
    jal EndTrailMake
     li $a3, 0x1
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003320C FirstRiderChaseOff
# WHAT IT DOES: Rides off the stage down x.
# HOW: Moves 4.5 a frame to -400, where its trail goes.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderChaseOff, "ax", @progbits
.globl FirstRiderChaseOff
FirstRiderChaseOff:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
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
    lui $a1, %hi(FirstRiderReenterAtSpeed)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(FirstRiderReenterAtSpeed)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t9, 0x1
    lui $at, %hi(end_trail_off)
    sb $t9, %lo(end_trail_off)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003329C FirstRiderLeapUp
# WHAT IT DOES: Leaps down x and lands riding.
# HOW: Moves 16 a frame, 20 up for two frames and 20 down after that. The second
#   frame gives cue 48. When the clip ends it is put on the ground with clip 27 and
#   a trail.
# Entry: self, the rider. Exit: cue 48 in ending_step.
.section .text.FirstRiderLeapUp, "ax", @progbits
.globl FirstRiderLeapUp
FirstRiderLeapUp:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     move $a0, $zero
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
    lhu $t5, 0x2A($s0)
    li $at, 0x2
    bne $t5, $at, 3f
     li $t6, 0x30
    lui $at, %hi(ending_step)
    sh $t6, %lo(ending_step)($at)
3:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $t7, 0x20($sp)
    li $at, 0x1
    bne $t7, $at, 4f
     move $a0, $s0
    lui $a1, %hi(FirstRiderChaseOff)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderChaseOff)
    lw $a1, 0x18($s0)
    lw $a3, 0x20($s0)
    sw $zero, 0x1C($s0)
    move $a0, $zero
    jal FigurePlace
     move $a2, $zero
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x1B
    lui $at, %hi(end_trail_off)
    sb $zero, %lo(end_trail_off)($at)
    li $a0, 0x1C
    li $a1, -0x30
    move $a2, $zero
    jal EndTrailMake
     li $a3, 0x1
4:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800333A8 FirstRiderStandUntilStepBack
# WHAT IT DOES: Stands until cue 47.
# HOW: Then starts clip 78 with a picture over its head.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderStandUntilStepBack, "ax", @progbits
.globl FirstRiderStandUntilStepBack
FirstRiderStandUntilStepBack:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigureShow
     move $a0, $zero
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x2F
    bne $t6, $at, 1f
     lui $a1, %hi(FirstRiderLeapUp)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderLeapUp)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x4E
    li $a0, 0x8
    li $a1, -0x40
    move $a2, $zero
    jal EndBurstMake
     move $a3, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003340C FirstRiderCreepUp
# WHAT IT DOES: Creeps up x until cue 45.
# HOW: Moves an eighth a frame.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderCreepUp, "ax", @progbits
.globl FirstRiderCreepUp
FirstRiderCreepUp:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addiu $a1, $t6, 0x2000
    sw $a1, 0x18($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lui $t8, %hi(ending_step)
    lhu $t8, %lo(ending_step)($t8)
    li $at, 0x2D
    bne $t8, $at, 1f
     move $a0, $s0
    lui $a1, %hi(FirstRiderStandUntilStepBack)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderStandUntilStepBack)
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80033478 FirstRiderSlideBack
# WHAT IT DOES: Goes on down x while its clip plays, then turns to creeping.
# HOW: Moves 10 a frame. The clip's end starts clip 68, puts it one unit back and
#   gives cue 43.
# Entry: self, the rider. Exit: cue 43 in ending_step.
.section .text.FirstRiderSlideBack, "ax", @progbits
.globl FirstRiderSlideBack
FirstRiderSlideBack:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     move $a0, $zero
    bne $v0, $zero, 1f
     move $a0, $s0
    lw $t6, 0x18($s0)
    lui $at, 0xFFF6                      # 0xFFF60000
    addu $t7, $t6, $at
    b 2f
     sw $t7, 0x18($s0)
1:
    lui $a1, %hi(FirstRiderCreepUp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderCreepUp)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x44
    lui $t8, 0xFFFF                      # 0xFFFF0000
    sw $t8, 0x20($s0)
    li $t9, 0x2B
    lui $at, %hi(ending_step)
    sh $t9, %lo(ending_step)($at)
2:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80033504 FirstRiderDriftBack
# WHAT IT DOES: Drifts down x to -48.
# HOW: Moves 3.5 a frame; there it is put at -96 with clip 67 and loses its trail.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderDriftBack, "ax", @progbits
.globl FirstRiderDriftBack
FirstRiderDriftBack:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lui $at, 0xFFFC                      # 0xFFFC8000
    ori $at, $at, 0x8000
    addu $a1, $t6, $at
    lui $at, 0xFFD0                      # 0xFFD00001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xFFA0                      # 0xFFA00000
    lui $a1, %hi(FirstRiderSlideBack)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(FirstRiderSlideBack)
    jal ObjectSetUpdate
     move $a0, $s0
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x43
    sh $zero, 0x2A($s0)
    li $t9, 0x1
    lui $at, %hi(end_trail_off)
    sb $t9, %lo(end_trail_off)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800335A4 FirstRiderRideUntilBurst
# WHAT IT DOES: Rides in place until cue 42.
# HOW: The clip loops.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderRideUntilBurst, "ax", @progbits
.globl FirstRiderRideUntilBurst
FirstRiderRideUntilBurst:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x2A
    bne $t6, $at, 1f
     lui $a1, %hi(FirstRiderDriftBack)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderDriftBack)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800335F0 FirstRiderSurgeAhead
# WHAT IT DOES: Rides up x to 128.
# HOW: Moves 2.8 a frame. There its trail goes and EndSlowMarkMake's picture shows.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderSurgeAhead, "ax", @progbits
.globl FirstRiderSurgeAhead
FirstRiderSurgeAhead:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x0002D000
    ori $at, $at, 0xD000
    lui $v0, 0x80                        # 0x00800000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(FirstRiderRideUntilBurst)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(FirstRiderRideUntilBurst)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t8, 0x1
    lui $at, %hi(end_trail_off)
    sb $t8, %lo(end_trail_off)($at)
    li $a0, -0x10
    li $a1, -0x4A
    jal EndSlowMarkMake
     move $a2, $zero
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80033688 FirstRiderRideUntilSurge
# WHAT IT DOES: Rides in place until cue 40.
# HOW: The clip loops.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderRideUntilSurge, "ax", @progbits
.globl FirstRiderRideUntilSurge
FirstRiderRideUntilSurge:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x28
    bne $t6, $at, 1f
     lui $a1, %hi(FirstRiderSurgeAhead)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderSurgeAhead)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800336D4 FirstRiderFallBackAgain
# WHAT IT DOES: Falls back down x to -144.
# HOW: Moves 2.375 a frame.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderFallBackAgain, "ax", @progbits
.globl FirstRiderFallBackAgain
FirstRiderFallBackAgain:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lui $at, 0xFFFD                      # 0xFFFDA000
    ori $at, $at, 0xA000
    addu $a1, $t6, $at
    lui $at, 0xFF70                      # 0xFF700001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xFF70                      # 0xFF700000
    lui $a1, %hi(FirstRiderRideUntilSurge)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(FirstRiderRideUntilSurge)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80033758 FirstRiderGainAgain
# WHAT IT DOES: Gains up x to -50.
# HOW: Moves 1.8 a frame.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderGainAgain, "ax", @progbits
.globl FirstRiderGainAgain
FirstRiderGainAgain:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lui $at, 0x1                         # 0x0001D000
    ori $at, $at, 0xD000
    lui $v0, 0xFFCE                      # 0xFFCE0000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(FirstRiderFallBackAgain)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(FirstRiderFallBackAgain)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800337D4 FirstRiderGiveCueAndGain
# WHAT IT DOES: Was meant to wait for cue 39 and gives it instead.
# HOW: The test is written with one equals sign, so it sets the cue and is always
#   true. A bug of the original.
# Entry: self, the rider. Exit: cue 39 in ending_step.
.section .text.FirstRiderGiveCueAndGain, "ax", @progbits
.globl FirstRiderGiveCueAndGain
FirstRiderGiveCueAndGain:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lui $v0, %hi(ending_step)
    li $t6, 0x27
    addiu $v0, $v0, %lo(ending_step)
    andi $t7, $t6, 0xFFFF
    beq $t7, $zero, 1f
     sh $t6, 0x0($v0)
    lw $a0, 0x18($sp)
    lui $a1, %hi(FirstRiderGainAgain)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderGainAgain)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80033828 FirstRiderFallBack
# WHAT IT DOES: Falls back down x to -144.
# HOW: Moves 2.5 a frame and gives cue 38 there.
# Entry: self, the rider. Exit: cue 38 in ending_step.
.section .text.FirstRiderFallBack, "ax", @progbits
.globl FirstRiderFallBack
FirstRiderFallBack:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lui $at, 0xFFFD                      # 0xFFFD8000
    ori $at, $at, 0x8000
    addu $a1, $t6, $at
    lui $at, 0xFF70                      # 0xFF700001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xFF70                      # 0xFF700000
    lui $a1, %hi(FirstRiderGiveCueAndGain)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(FirstRiderGiveCueAndGain)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t9, 0x26
    lui $at, %hi(ending_step)
    sh $t9, %lo(ending_step)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800338B8 FirstRiderEmptyBetween
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Returns.
# Entry: nothing. Exit: nothing.
.section .text.FirstRiderEmptyBetween, "ax", @progbits
.globl FirstRiderEmptyBetween
FirstRiderEmptyBetween:
    jr $ra
     nop

# @routine 800338C0 FirstRiderGain
# WHAT IT DOES: Gains up x to -56 and drifts down z on the way.
# HOW: Moves 2.5 a frame up x and 2 a frame down z. Gives cue 36 there.
# Entry: self, the rider. Exit: cue 36 in ending_step.
.section .text.FirstRiderGain, "ax", @progbits
.globl FirstRiderGain
FirstRiderGain:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x00028000
    ori $at, $at, 0x8000
    lw $t8, 0x20($s0)
    addu $a1, $t6, $at
    lui $at, 0xFFFE                      # 0xFFFE0000
    lui $v0, 0xFFC8                      # 0xFFC80000
    addu $t9, $t8, $at
    slt $at, $a1, $v0
    sw $a1, 0x18($s0)
    bne $at, $zero, 1f
     sw $t9, 0x20($s0)
    lui $a1, %hi(FirstRiderFallBack)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(FirstRiderFallBack)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t0, 0x24
    lui $at, %hi(ending_step)
    sh $t0, %lo(ending_step)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80033958 FirstRiderRideAtEdge
# WHAT IT DOES: Rides in place for 50 frames.
# HOW: The clip loops.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderRideAtEdge, "ax", @progbits
.globl FirstRiderRideAtEdge
FirstRiderRideAtEdge:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayLoop
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $a2, 0x18($sp)
    li $at, 0x32
    lhu $t6, 0x2A($a2)
    move $a0, $a2
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(FirstRiderGain)
    sh $zero, 0x2A($a2)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderGain)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800339B8 FirstRiderCatchUp
# WHAT IT DOES: Rides in from down x to -144.
# HOW: Moves 2.5 a frame and gives cue 35 there.
# Entry: self, the rider. Exit: cue 35 in ending_step.
.section .text.FirstRiderCatchUp, "ax", @progbits
.globl FirstRiderCatchUp
FirstRiderCatchUp:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x00028000
    ori $at, $at, 0x8000
    lui $v0, 0xFF70                      # 0xFF700000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(FirstRiderRideAtEdge)
    sw $v0, 0x18($s0)
    sh $zero, 0x2A($s0)
    addiu $a1, $a1, %lo(FirstRiderRideAtEdge)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t8, 0x23
    lui $at, %hi(ending_step)
    sh $t8, %lo(ending_step)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80033A44 FirstRiderReenterForRace
# WHAT IT DOES: Waits off the stage for cue 34.
# HOW: Then it gets its trail.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderReenterForRace, "ax", @progbits
.globl FirstRiderReenterForRace
FirstRiderReenterForRace:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x22
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $a1, %hi(FirstRiderCatchUp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderCatchUp)
    lui $at, %hi(end_trail_off)
    sb $zero, %lo(end_trail_off)($at)
    li $a0, 0x1C
    li $a1, -0x30
    move $a2, $zero
    jal EndTrailMake
     li $a3, 0x1
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80033A94 FirstRiderRaceOff
# WHAT IT DOES: Races off the stage down x.
# HOW: Moves 6 a frame to -400, where its trail goes.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderRaceOff, "ax", @progbits
.globl FirstRiderRaceOff
FirstRiderRaceOff:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lui $at, 0xFFFA                      # 0xFFFA0000
    addu $a1, $t6, $at
    lui $at, 0xFE70                      # 0xFE700001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xFE70                      # 0xFE700000
    lui $a1, %hi(FirstRiderReenterForRace)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(FirstRiderReenterForRace)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t9, 0x1
    lui $at, %hi(end_trail_off)
    sb $t9, %lo(end_trail_off)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80033B20 FirstRiderTurnToRace
# WHAT IT DOES: Turns and sets off.
# HOW: 20 frames after the clip has ended it turns down x with clip 27 and a trail,
#   and gives cue 31.
# Entry: self, the rider. Exit: cue 31 in ending_step.
.section .text.FirstRiderTurnToRace, "ax", @progbits
.globl FirstRiderTurnToRace
FirstRiderTurnToRace:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     move $a0, $zero
    sw $v0, 0x20($sp)
    jal FigureShow
     move $a0, $zero
    lw $t6, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 2f
     lw $ra, 0x1C($sp)
    lhu $t7, 0x2A($s0)
    li $at, 0x14
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($s0)
    lui $a1, %hi(FirstRiderRaceOff)
    sh $zero, 0x2A($s0)
    addiu $a1, $a1, %lo(FirstRiderRaceOff)
    jal ObjectSetUpdate
     move $a0, $s0
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x1B
    li $t0, 0xC00
    sh $t0, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     move $a0, $zero
    li $t1, 0x1F
    lui $at, %hi(ending_step)
    sh $t1, %lo(ending_step)($at)
    lui $at, %hi(end_trail_off)
    sb $zero, %lo(end_trail_off)($at)
    li $a0, 0x1C
    li $a1, -0x30
    move $a2, $zero
    jal EndTrailMake
     li $a3, 0x1
1:
    lw $ra, 0x1C($sp)
2:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80033BE0 FirstRiderStandUntilCalled
# WHAT IT DOES: Stands until cue 30.
# HOW: Then starts clip 45 with a picture over its head.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderStandUntilCalled, "ax", @progbits
.globl FirstRiderStandUntilCalled
FirstRiderStandUntilCalled:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigureShow
     move $a0, $zero
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x1E
    bne $t6, $at, 1f
     lui $a1, %hi(FirstRiderTurnToRace)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderTurnToRace)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x2D
    li $a0, 0x8
    li $a1, -0x40
    move $a2, $zero
    jal EndBurstMake
     move $a3, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80033C44 FirstRiderShuffle
# WHAT IT DOES: Shuffles down x three times with a rest between.
# HOW: Moves 1 a frame while clip 47 plays, rests 20 frames, and starts it again;
#   after the third rest it stands. The clip is started once more even then.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderShuffle, "ax", @progbits
.globl FirstRiderShuffle
FirstRiderShuffle:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     move $a0, $zero
    sw $v0, 0x20($sp)
    jal FigureShow
     move $a0, $zero
    lw $t6, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 1f
     move $a0, $zero
    lhu $t7, 0x2A($s0)
    li $at, 0x14
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    div $zero, $t9, $at
    sh $t8, 0x2A($s0)
    move $a0, $zero
    mfhi $t0
    bne $t0, $zero, 2f
     lw $ra, 0x1C($sp)
    jal FigureStartMotion
     li $a1, 0x2F
    lhu $t1, 0x2A($s0)
    li $at, 0x14
    div $zero, $t1, $at
    li $at, 0x3
    lui $a1, %hi(FirstRiderStandUntilCalled)
    addiu $a1, $a1, %lo(FirstRiderStandUntilCalled)
    move $a0, $s0
    mflo $t2
    bne $t2, $at, 2f
     lw $ra, 0x1C($sp)
    jal ObjectSetUpdate
     sh $zero, 0x2A($s0)
    b 2f
     lw $ra, 0x1C($sp)
1:
    lw $t3, 0x18($s0)
    lui $at, 0xFFFF                      # 0xFFFF0000
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addu $a1, $t3, $at
    jal FigurePlace
     sw $a1, 0x18($s0)
    lw $ra, 0x1C($sp)
2:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80033D0C FirstRiderBeforeShuffle
# WHAT IT DOES: Plays a clip to its end.
# HOW: The end starts clip 47.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderBeforeShuffle, "ax", @progbits
.globl FirstRiderBeforeShuffle
FirstRiderBeforeShuffle:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    sw $a0, 0x20($sp)
    jal FigurePlayOnce
     move $a0, $zero
    sw $v0, 0x18($sp)
    jal FigureShow
     move $a0, $zero
    lw $t6, 0x18($sp)
    li $at, 0x1
    bne $t6, $at, 1f
     lui $a1, %hi(FirstRiderShuffle)
    lw $a0, 0x20($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderShuffle)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x2F
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80033D64 FirstRiderHoldBeforeShuffle
# WHAT IT DOES: Holds a clip for a moment.
# HOW: 30 frames after the clip has ended it starts clip 46.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderHoldBeforeShuffle, "ax", @progbits
.globl FirstRiderHoldBeforeShuffle
FirstRiderHoldBeforeShuffle:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x20($sp)
    jal FigurePlayOnce
     move $a0, $zero
    sw $v0, 0x18($sp)
    jal FigureShow
     move $a0, $zero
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
    lui $a1, %hi(FirstRiderBeforeShuffle)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(FirstRiderBeforeShuffle)
    jal ObjectSetUpdate
     move $a0, $a2
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x2E
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80033DE4 FirstRiderIdleAfterRound
# WHAT IT DOES: Waits for cue 27.
# HOW: Then starts clip 45 with a picture over its head.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderIdleAfterRound, "ax", @progbits
.globl FirstRiderIdleAfterRound
FirstRiderIdleAfterRound:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x1B
    bne $t6, $at, 1f
     lui $a1, %hi(FirstRiderHoldBeforeShuffle)
    lw $a0, 0x18($sp)
    addiu $a1, $a1, %lo(FirstRiderHoldBeforeShuffle)
    jal ObjectSetUpdate
     sh $zero, 0x2A($a0)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x2D
    li $a0, 0x8
    li $a1, -0x40
    move $a2, $zero
    jal EndBurstMake
     move $a3, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80033E54 FirstRiderStandAfterRound
# WHAT IT DOES: Stands still until cue 26.
# HOW: Then starts clip 44.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderStandAfterRound, "ax", @progbits
.globl FirstRiderStandAfterRound
FirstRiderStandAfterRound:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigureShow
     move $a0, $zero
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x1A
    bne $t6, $at, 1f
     lui $a1, %hi(FirstRiderIdleAfterRound)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderIdleAfterRound)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x2C
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80033EA4 FirstRiderRoundLast
# WHAT IT DOES: Takes its turn in the riders' round, five times more, faster
#   still.
# HOW: ending_relay_turn goes from rider to rider; 4 comes back to it and starts clip
#   43. The clip moves twice a frame, and only the second step's result counts. Its
#   clip's end passes the turn on.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderRoundLast, "ax", @progbits
.globl FirstRiderRoundLast
FirstRiderRoundLast:
    lui $v0, %hi(ending_relay_turn)
    lbu $v0, %lo(ending_relay_turn)($v0)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    li $at, 0x4
    move $s0, $a0
    bne $v0, $at, 1f
     sw $ra, 0x1C($sp)
    lui $at, %hi(ending_relay_turn)
    sb $zero, %lo(ending_relay_turn)($at)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x2B
    lui $v0, %hi(ending_relay_turn)
    lbu $v0, %lo(ending_relay_turn)($v0)
    nop
1:
    bne $v0, $zero, 2f
     nop
    jal FigurePlayOnce
     move $a0, $zero
    jal FigurePlayOnce
     move $a0, $zero
    li $at, 0x1
    bne $v0, $at, 2f
     lui $t6, %hi(ending_relay_turn)
    lbu $t6, %lo(ending_relay_turn)($t6)
    lui $at, %hi(ending_relay_turn)
    addiu $t7, $t6, 0x1
    sb $t7, %lo(ending_relay_turn)($at)
    lhu $t8, 0x2A($s0)
    li $at, 0x5
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0xFFFF
    bne $t0, $at, 2f
     sh $t9, 0x2A($s0)
    lui $a1, %hi(FirstRiderStandAfterRound)
    addiu $a1, $a1, %lo(FirstRiderStandAfterRound)
    jal ObjectSetUpdate
     move $a0, $s0
    sh $zero, 0x2A($s0)
2:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80033F5C FirstRiderRoundFast
# WHAT IT DOES: Takes its turn in the riders' round, five times, at double speed.
# HOW: As FirstRiderRoundLast, which follows it.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderRoundFast, "ax", @progbits
.globl FirstRiderRoundFast
FirstRiderRoundFast:
    lui $v0, %hi(ending_relay_turn)
    lbu $v0, %lo(ending_relay_turn)($v0)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    li $at, 0x4
    move $s0, $a0
    bne $v0, $at, 1f
     sw $ra, 0x1C($sp)
    lui $at, %hi(ending_relay_turn)
    sb $zero, %lo(ending_relay_turn)($at)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x2B
    lui $v0, %hi(ending_relay_turn)
    lbu $v0, %lo(ending_relay_turn)($v0)
    nop
1:
    bne $v0, $zero, 2f
     nop
    jal FigurePlayOnce
     move $a0, $zero
    jal FigurePlayOnce
     move $a0, $zero
    li $at, 0x1
    bne $v0, $at, 2f
     lui $t6, %hi(ending_relay_turn)
    lbu $t6, %lo(ending_relay_turn)($t6)
    lui $at, %hi(ending_relay_turn)
    addiu $t7, $t6, 0x1
    sb $t7, %lo(ending_relay_turn)($at)
    lhu $t8, 0x2A($s0)
    li $at, 0x5
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0xFFFF
    bne $t0, $at, 2f
     sh $t9, 0x2A($s0)
    lui $a1, %hi(FirstRiderRoundLast)
    addiu $a1, $a1, %lo(FirstRiderRoundLast)
    jal ObjectSetUpdate
     move $a0, $s0
    sh $zero, 0x2A($s0)
2:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80034014 FirstRiderRoundSlow
# WHAT IT DOES: Takes its turn in the riders' round, three times.
# HOW: ending_relay_turn goes from rider to rider; 4 comes back to it and starts clip
#   43. Its clip's end passes the turn on.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderRoundSlow, "ax", @progbits
.globl FirstRiderRoundSlow
FirstRiderRoundSlow:
    lui $v0, %hi(ending_relay_turn)
    lbu $v0, %lo(ending_relay_turn)($v0)
    addiu $sp, $sp, -0x18
    li $at, 0x4
    sw $ra, 0x14($sp)
    bne $v0, $at, 1f
     move $a2, $a0
    lui $at, %hi(ending_relay_turn)
    sb $zero, %lo(ending_relay_turn)($at)
    move $a0, $zero
    li $a1, 0x2B
    jal FigureStartMotion
     sw $a2, 0x18($sp)
    lui $v0, %hi(ending_relay_turn)
    lbu $v0, %lo(ending_relay_turn)($v0)
    lw $a2, 0x18($sp)
    nop
1:
    bne $v0, $zero, 2f
     move $a0, $zero
    jal FigurePlayOnce
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 2f
     lui $t6, %hi(ending_relay_turn)
    lbu $t6, %lo(ending_relay_turn)($t6)
    lui $at, %hi(ending_relay_turn)
    addiu $t7, $t6, 0x1
    sb $t7, %lo(ending_relay_turn)($at)
    lhu $t8, 0x2A($a2)
    li $at, 0x3
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0xFFFF
    bne $t0, $at, 2f
     sh $t9, 0x2A($a2)
    lui $a1, %hi(FirstRiderRoundFast)
    addiu $a1, $a1, %lo(FirstRiderRoundFast)
    move $a0, $a2
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
    sh $zero, 0x2A($a2)
2:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800340D8 FirstRiderOpenRound
# WHAT IT DOES: Opens the riders' round.
# HOW: The end of its clip passes the turn to the next rider.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderOpenRound, "ax", @progbits
.globl FirstRiderOpenRound
FirstRiderOpenRound:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    sw $a0, 0x20($sp)
    jal FigurePlayOnce
     move $a0, $zero
    sw $v0, 0x18($sp)
    jal FigureShow
     move $a0, $zero
    lw $t6, 0x18($sp)
    li $at, 0x1
    bne $t6, $at, 1f
     lui $v0, %hi(ending_relay_turn)
    addiu $v0, $v0, %lo(ending_relay_turn)
    lbu $t7, 0x0($v0)
    lw $a0, 0x20($sp)
    lui $a1, %hi(FirstRiderRoundSlow)
    addiu $t8, $t7, 0x1
    sb $t8, 0x0($v0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderRoundSlow)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80034138 FirstRiderBeforeRound
# WHAT IT DOES: Stands still until cue 25.
# HOW: Then starts clip 42.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderBeforeRound, "ax", @progbits
.globl FirstRiderBeforeRound
FirstRiderBeforeRound:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigureShow
     move $a0, $zero
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x19
    bne $t6, $at, 1f
     lui $a1, %hi(FirstRiderOpenRound)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderOpenRound)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x2A
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034188 FirstRiderStepAside
# WHAT IT DOES: Moves aside until cue 24.
# HOW: Moves 3 a frame down x.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderStepAside, "ax", @progbits
.globl FirstRiderStepAside
FirstRiderStepAside:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $t6, 0x18($s0)
    lui $at, 0xFFFD                      # 0xFFFD0000
    addu $t7, $t6, $at
    sw $t7, 0x18($s0)
    lui $t8, %hi(ending_step)
    lhu $t8, %lo(ending_step)($t8)
    li $at, 0x18
    bne $t8, $at, 1f
     move $a0, $s0
    lui $a1, %hi(FirstRiderBeforeRound)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderBeforeRound)
1:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800341FC FirstRiderGatherWait
# WHAT IT DOES: Waits where it is until cue 23.
# HOW: The clip loops; the cue starts clip 41.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderGatherWait, "ax", @progbits
.globl FirstRiderGatherWait
FirstRiderGatherWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x17
    bne $t6, $at, 1f
     lui $a1, %hi(FirstRiderStepAside)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderStepAside)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x29
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034254 FirstRiderWalkBack
# WHAT IT DOES: Goes up x to 13.
# HOW: Moves 3 a frame and starts clip 36 there.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderWalkBack, "ax", @progbits
.globl FirstRiderWalkBack
FirstRiderWalkBack:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lui $at, 0x3                         # 0x00030000
    lui $v0, 0xD                         # 0x000D0000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(FirstRiderGatherWait)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(FirstRiderGatherWait)
    jal ObjectSetUpdate
     move $a0, $s0
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x24
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800342D8 FirstRiderRecover
# WHAT IT DOES: Plays a clip to its end.
# HOW: The end starts clip 0.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderRecover, "ax", @progbits
.globl FirstRiderRecover
FirstRiderRecover:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
    li $at, 0x1
    bne $v0, $at, 1f
     lui $a1, %hi(FirstRiderWalkBack)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderWalkBack)
    move $a0, $zero
    jal FigureStartMotion
     move $a1, $zero
1:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034328 FirstRiderRestLonger
# WHAT IT DOES: Holds a clip for a moment.
# HOW: 15 frames after the clip has ended it starts clip 35.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderRestLonger, "ax", @progbits
.globl FirstRiderRestLonger
FirstRiderRestLonger:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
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
    lui $a1, %hi(FirstRiderRecover)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(FirstRiderRecover)
    jal ObjectSetUpdate
     move $a0, $a2
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x23
1:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800343A0 FirstRiderRestAfterThrow
# WHAT IT DOES: Holds a clip for a moment.
# HOW: 15 frames after the clip has ended it starts clip 34.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderRestAfterThrow, "ax", @progbits
.globl FirstRiderRestAfterThrow
FirstRiderRestAfterThrow:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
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
    lui $a1, %hi(FirstRiderRestLonger)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(FirstRiderRestLonger)
    jal ObjectSetUpdate
     move $a0, $a2
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x22
1:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034418 FirstRiderBounceOff
# WHAT IT DOES: Is thrown down x in an arc.
# HOW: Moves 8 a frame down x, 6 a frame up for 5 frames and down after that. The
#   clip's end starts clip 33.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderBounceOff, "ax", @progbits
.globl FirstRiderBounceOff
FirstRiderBounceOff:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     move $a0, $zero
    sw $v0, 0x20($sp)
    lhu $v1, 0x2A($s0)
    move $a0, $zero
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
    lui $at, 0xFFF8                      # 0xFFF80000
    sll $t9, $t9, 17
    lw $a3, 0x20($s0)
    addu $a1, $t6, $at
    addu $a2, $t8, $t9
    sw $a1, 0x18($s0)
    sw $a2, 0x1C($s0)
    jal FigurePlace
     sh $t1, 0x2A($s0)
    jal FigureShow
     move $a0, $zero
    lw $t2, 0x20($sp)
    li $at, 0x1
    bne $t2, $at, 3f
     move $a0, $s0
    lui $a1, %hi(FirstRiderRestAfterThrow)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderRestAfterThrow)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x21
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800344CC FirstRiderCrash
# WHAT IT DOES: Rides up x to 40, from where it is thrown back.
# HOW: Moves 4 a frame. At 40 it starts clip 32, gives cue 21, takes its trail away
#   and shows EndFlashMake's picture.
# Entry: self, the rider. Exit: cue 21 in ending_step.
.section .text.FirstRiderCrash, "ax", @progbits
.globl FirstRiderCrash
FirstRiderCrash:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lui $at, 0x4                         # 0x00040000
    lui $v0, 0x28                        # 0x00280000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    sw $v0, 0x18($s0)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x20
    lui $a1, %hi(FirstRiderBounceOff)
    addiu $a1, $a1, %lo(FirstRiderBounceOff)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t8, 0x15
    lui $at, %hi(ending_step)
    sh $t8, %lo(ending_step)($at)
    lui $at, %hi(end_trail_off)
    li $t9, 0x1
    sb $t9, %lo(end_trail_off)($at)
    li $a0, 0xB
    jal EndFlashMake
     li $a1, -0x4C
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80034574 FirstRiderTrailOthers
# WHAT IT DOES: Rides in place behind the others until cue 20.
# HOW: The 16th frame gives cue 19.
# Entry: self, the rider. Exit: cue 19 in ending_step.
.section .text.FirstRiderTrailOthers, "ax", @progbits
.globl FirstRiderTrailOthers
FirstRiderTrailOthers:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayLoop
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $a2, 0x18($sp)
    lui $t9, %hi(ending_step)
    lhu $v0, 0x2A($a2)
    nop
    slti $at, $v0, 0x10
    beq $at, $zero, 1f
     addiu $t6, $v0, 0x1
    andi $t7, $t6, 0xFFFF
    li $at, 0x10
    bne $t7, $at, 2f
     sh $t6, 0x2A($a2)
    li $t8, 0x13
    lui $at, %hi(ending_step)
    b 2f
     sh $t8, %lo(ending_step)($at)
1:
    lhu $t9, %lo(ending_step)($t9)
    li $at, 0x14
    bne $t9, $at, 2f
     move $a0, $a2
    lui $a1, %hi(FirstRiderCrash)
    sh $zero, 0x2A($a2)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderCrash)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034600 FirstRiderDropBack
# WHAT IT DOES: Drops back down x to -160 while the background slows down.
# HOW: Moves 2 a frame and takes 1 off the background's speed every 13 frames;
#   there the speed is 2.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderDropBack, "ax", @progbits
.globl FirstRiderDropBack
FirstRiderDropBack:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $t6, 0x18($a0)
    lhu $t8, 0x2A($a0)
    lui $at, 0xFFFE                      # 0xFFFE0000
    addu $t7, $t6, $at
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0xFFFF
    li $at, 0xD
    div $zero, $t0, $at
    move $s0, $a0
    sw $t7, 0x18($a0)
    sh $t9, 0x2A($a0)
    lui $v0, %hi(backdrop_speed)
    lui $at, 0xFF60                      # 0xFF600001
    addiu $v0, $v0, %lo(backdrop_speed)
    ori $at, $at, 0x1
    li $t4, 0x2
    lui $t5, 0xFF60                      # 0xFF600000
    move $a0, $s0
    mfhi $t1
    bne $t1, $zero, 1f
     nop
    lbu $t2, 0x0($v0)
    nop
    addiu $t3, $t2, -0x1
    sb $t3, 0x0($v0)
1:
    lw $a1, 0x18($s0)
    lui $v0, %hi(backdrop_speed)
    slt $at, $a1, $at
    beq $at, $zero, 2f
     addiu $v0, $v0, %lo(backdrop_speed)
    sb $t4, 0x0($v0)
    lui $a1, %hi(FirstRiderTrailOthers)
    sh $zero, 0x2A($s0)
    sw $t5, 0x18($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderTrailOthers)
    lw $a1, 0x18($s0)
    nop
2:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigurePlayLoop
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800346D4 FirstRiderEaseBackground
# WHAT IT DOES: Rides in place while the background slows from 20 to 10.
# HOW: Takes 2 off its speed each frame, then goes on.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderEaseBackground, "ax", @progbits
.globl FirstRiderEaseBackground
FirstRiderEaseBackground:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayLoop
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lui $v1, %hi(backdrop_speed)
    addiu $v1, $v1, %lo(backdrop_speed)
    lbu $v0, 0x0($v1)
    lw $a2, 0x18($sp)
    li $at, 0xA
    beq $v0, $at, 1f
     addiu $t6, $v0, -0x2
    b 2f
     sb $t6, 0x0($v1)
1:
    lhu $t7, 0x2A($a2)
    li $at, 0x1
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 2f
     sh $t8, 0x2A($a2)
    lui $a1, %hi(FirstRiderDropBack)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(FirstRiderDropBack)
    jal ObjectSetUpdate
     move $a0, $a2
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034754 FirstRiderRideInFront
# WHAT IT DOES: Rides in place until 30 frames after cue 18.
# HOW: The clip loops.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderRideInFront, "ax", @progbits
.globl FirstRiderRideInFront
FirstRiderRideInFront:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayLoop
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    lw $a2, 0x18($sp)
    li $at, 0x12
    bne $t6, $at, 2f
     lw $ra, 0x14($sp)
    lhu $t7, 0x2A($a2)
    li $at, 0x1E
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($a2)
    lui $a1, %hi(FirstRiderEaseBackground)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(FirstRiderEaseBackground)
    jal ObjectSetUpdate
     move $a0, $a2
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800347C8 FirstRiderSpeedIn
# WHAT IT DOES: Rides in from far down x to 48.
# HOW: Moves 6 a frame; the 24th frame gives cue 17.
# Entry: self, the rider. Exit: cue 17 in ending_step.
.section .text.FirstRiderSpeedIn, "ax", @progbits
.globl FirstRiderSpeedIn
FirstRiderSpeedIn:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lhu $t8, 0x2A($s0)
    lui $at, 0x6                         # 0x00060000
    lui $v0, 0x30                        # 0x00300000
    addu $t7, $t6, $at
    slt $at, $t7, $v0
    addiu $t9, $t8, 0x1
    sw $t7, 0x18($s0)
    bne $at, $zero, 1f
     sh $t9, 0x2A($s0)
    lui $a1, %hi(FirstRiderRideInFront)
    sh $zero, 0x2A($s0)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(FirstRiderRideInFront)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lhu $t1, 0x2A($s0)
    li $at, 0x18
    bne $t1, $at, 2f
     li $t2, 0x11
    lui $at, %hi(ending_step)
    sh $t2, %lo(ending_step)($at)
2:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80034864 FirstRiderReenter
# WHAT IT DOES: Waits off the stage for cue 16.
# HOW: Then stands at x -400 facing up x, riding, with a trail.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderReenter, "ax", @progbits
.globl FirstRiderReenter
FirstRiderReenter:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    li $at, 0x10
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
     move $a0, $zero
    lh $a1, 0x24($s0)
    lh $a2, 0x26($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     move $a0, $zero
    lui $a1, %hi(FirstRiderSpeedIn)
    addiu $a1, $a1, %lo(FirstRiderSpeedIn)
    jal ObjectSetUpdate
     move $a0, $s0
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x1B
    lui $at, %hi(end_trail_off)
    sb $zero, %lo(end_trail_off)($at)
    li $a0, -0x32
    li $a1, -0x30
    move $a2, $zero
    jal EndTrailMake
     move $a3, $zero
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80034900 FirstRiderSpeedOff
# WHAT IT DOES: Rides off the stage up x.
# HOW: Moves 6 a frame to 400, where its trail goes. The first frame gives cue 14.
# Entry: self, the rider. Exit: cue 14 in ending_step.
.section .text.FirstRiderSpeedOff, "ax", @progbits
.globl FirstRiderSpeedOff
FirstRiderSpeedOff:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     move $a0, $zero
    lw $t6, 0x18($s0)
    lhu $t8, 0x2A($s0)
    lui $at, 0x6                         # 0x00060000
    lui $v0, 0x190                       # 0x01900000
    addu $t7, $t6, $at
    slt $at, $t7, $v0
    addiu $t9, $t8, 0x1
    sw $t7, 0x18($s0)
    bne $at, $zero, 1f
     sh $t9, 0x2A($s0)
    lui $a1, %hi(FirstRiderReenter)
    sh $zero, 0x2A($s0)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(FirstRiderReenter)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t1, 0x1
    lui $at, %hi(end_trail_off)
    sb $t1, %lo(end_trail_off)($at)
1:
    lhu $t2, 0x2A($s0)
    li $at, 0x1
    bne $t2, $at, 2f
     li $t3, 0xE
    lui $at, %hi(ending_step)
    sh $t3, %lo(ending_step)($at)
2:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800349A8 FirstRiderSetOff
# WHAT IT DOES: Holds a clip, then rides.
# HOW: Two frames after the clip has ended a picture shows over its head; 25 frames
#   after, it rides with clip 27 and a trail.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderSetOff, "ax", @progbits
.globl FirstRiderSetOff
FirstRiderSetOff:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
    lw $a2, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 2f
     nop
    lhu $t6, 0x2A($a2)
    li $at, 0x19
    addiu $t7, $t6, 0x1
    andi $v0, $t7, 0xFFFF
    bne $v0, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(FirstRiderSpeedOff)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(FirstRiderSpeedOff)
    jal ObjectSetUpdate
     move $a0, $a2
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x1B
    lui $at, %hi(end_trail_off)
    sb $zero, %lo(end_trail_off)($at)
    li $a0, -0x32
    li $a1, -0x30
    move $a2, $zero
    jal EndTrailMake
     move $a3, $zero
    b 2f
     nop
1:
    li $at, 0x2
    bne $v0, $at, 2f
     li $a0, 0x5
    li $a1, -0x40
    move $a2, $zero
    jal EndBurstMake
     move $a3, $zero
2:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034A60 FirstRiderPrepareToRide
# WHAT IT DOES: Plays a clip to its end.
# HOW: The end starts clip 26.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderPrepareToRide, "ax", @progbits
.globl FirstRiderPrepareToRide
FirstRiderPrepareToRide:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
    li $at, 0x1
    bne $v0, $at, 1f
     lui $a1, %hi(FirstRiderSetOff)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderSetOff)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x1A
1:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034AB0 FirstRiderWaitBeforeRiding
# WHAT IT DOES: Plays a clip and holds it for a while.
# HOW: The 35th frame of the clip makes EndFloatMarkInit's object. 50 frames after the
#   end it starts clip 25.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderWaitBeforeRiding, "ax", @progbits
.globl FirstRiderWaitBeforeRiding
FirstRiderWaitBeforeRiding:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a3, $a0
    sw $a3, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
    lw $a3, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 1f
     nop
    lhu $t6, 0x2A($a3)
    li $at, 0x32
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 2f
     sh $t7, 0x2A($a3)
    lui $a1, %hi(FirstRiderPrepareToRide)
    sh $zero, 0x2A($a3)
    addiu $a1, $a1, %lo(FirstRiderPrepareToRide)
    jal ObjectSetUpdate
     move $a0, $a3
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x19
    b 2f
     nop
1:
    lhu $t9, 0x2A($a3)
    li $at, 0x23
    addiu $t0, $t9, 0x1
    andi $t1, $t0, 0xFFFF
    bne $t1, $at, 2f
     sh $t0, 0x2A($a3)
    lui $a0, %hi(EndFloatMarkInit)
    sh $zero, 0x2A($a3)
    addiu $a0, $a0, %lo(EndFloatMarkInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
2:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034B60 FirstRiderPauseAfterItem
# WHAT IT DOES: Stands still for 25 frames.
# HOW: Then starts clip 24.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderPauseAfterItem, "ax", @progbits
.globl FirstRiderPauseAfterItem
FirstRiderPauseAfterItem:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigureShow
     move $a0, $zero
    lw $a2, 0x18($sp)
    li $at, 0x19
    lhu $t6, 0x2A($a2)
    move $a0, $a2
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    lui $a1, %hi(FirstRiderWaitBeforeRiding)
    sh $zero, 0x2A($a2)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderWaitBeforeRiding)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x18
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034BC4 FirstRiderRepeatWithItem
# WHAT IT DOES: Plays the same clip with what it holds, ten times in all.
# HOW: Each end starts clip 23 again.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderRepeatWithItem, "ax", @progbits
.globl FirstRiderRepeatWithItem
FirstRiderRepeatWithItem:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
    lw $a2, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 2f
     nop
    lhu $t6, 0x2A($a2)
    move $a0, $a2
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    slti $at, $t8, 0xA
    beq $at, $zero, 1f
     sh $t7, 0x2A($a2)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x17
    b 2f
     nop
1:
    lui $a1, %hi(FirstRiderPauseAfterItem)
    sh $zero, 0x2A($a2)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderPauseAfterItem)
2:
    jal FigureShow
     move $a0, $zero
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034C50 FirstRiderStartWithItem
# WHAT IT DOES: Plays a clip to its end with what it holds.
# HOW: The end starts clip 23.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderStartWithItem, "ax", @progbits
.globl FirstRiderStartWithItem
FirstRiderStartWithItem:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
    li $at, 0x1
    bne $v0, $at, 1f
     lui $a1, %hi(FirstRiderRepeatWithItem)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderRepeatWithItem)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x17
1:
    jal FigureShow
     move $a0, $zero
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034CAC FirstRiderHoldItem
# WHAT IT DOES: Holds what it was given and stands still until cue 13.
# HOW: Then starts clip 22.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderHoldItem, "ax", @progbits
.globl FirstRiderHoldItem
FirstRiderHoldItem:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0xD
    sw $ra, 0x14($sp)
    bne $t6, $at, 1f
     sw $a0, 0x18($sp)
    lui $a1, %hi(FirstRiderStartWithItem)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderStartWithItem)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x16
    lw $t8, 0x18($sp)
    li $t7, 0x16
    sh $t7, 0x2C($t8)
1:
    jal FigureShow
     move $a0, $zero
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034D10 FirstRiderTakeItem
# WHAT IT DOES: Takes what the fifth rider held.
# HOW: The third frame shows EndFlashMake's picture; the clip's end gives cue 11.
# Entry: self, the rider. Exit: cue 11 in ending_step.
.section .text.FirstRiderTakeItem, "ax", @progbits
.globl FirstRiderTakeItem
FirstRiderTakeItem:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
    lw $a2, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 1f
     li $t6, 0xB
    lui $at, %hi(ending_step)
    lui $a1, %hi(FirstRiderHoldItem)
    sh $t6, %lo(ending_step)($at)
    addiu $a1, $a1, %lo(FirstRiderHoldItem)
    jal ObjectSetUpdate
     move $a0, $a2
    b 2f
     nop
1:
    lhu $t7, 0x2A($a2)
    li $at, 0x3
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 2f
     sh $t8, 0x2A($a2)
    li $a0, 0x6
    jal EndFlashMake
     li $a1, -0x42
2:
    jal FigureShow
     move $a0, $zero
    lui $a0, %hi(ending_held_item)
    jal HeldItemShow
     addiu $a0, $a0, %lo(ending_held_item)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034DA0 FirstRiderStandByFifth
# WHAT IT DOES: Stands by the fifth rider for 100 frames.
# HOW: Frame 6 gives cue 9. Frame 100 gives cue 10, starts clip 14, passes the held
#   thing to it and takes its trail away.
# Entry: self, the rider. Exit: cue 9 or 10 in ending_step.
.section .text.FirstRiderStandByFifth, "ax", @progbits
.globl FirstRiderStandByFifth
FirstRiderStandByFifth:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x2A($a0)
    li $at, 0x6
    addiu $t7, $t6, 0x1
    andi $v0, $t7, 0xFFFF
    move $a2, $a0
    bne $v0, $at, 1f
     sh $t7, 0x2A($a0)
    li $t8, 0x9
    lui $at, %hi(ending_step)
    sh $t8, %lo(ending_step)($at)
    lhu $v0, 0x2A($a0)
    nop
1:
    li $at, 0x64
    bne $v0, $at, 2f
     li $t9, 0xA
    lui $at, %hi(ending_step)
    lui $a1, %hi(FirstRiderTakeItem)
    sh $t9, %lo(ending_step)($at)
    addiu $a1, $a1, %lo(FirstRiderTakeItem)
    move $a0, $a2
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0xE
    lw $a2, 0x18($sp)
    lui $v0, %hi(ending_held_item)
    addiu $v0, $v0, %lo(ending_held_item)
    sh $zero, 0x2A($a2)
    li $t0, 0xB
    lui $t1, 0xFFE8                      # 0xFFE80000
    sb $zero, 0xD($v0)
    sb $t0, 0xC($v0)
    sw $t1, 0x4($v0)
    li $t2, 0x1
    lui $at, %hi(end_trail_off)
    b 3f
     sb $t2, %lo(end_trail_off)($at)
2:
    jal FigurePlayLoop
     move $a0, $zero
3:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034E60 FirstRiderWalkToFifth
# WHAT IT DOES: Goes down x to 88, where the fifth rider is.
# HOW: Moves 6 a frame. There it turns up x with clip 13 and a trail and gives cue
#   8.
# Entry: self, the rider. Exit: cue 8 in ending_step.
.section .text.FirstRiderWalkToFifth, "ax", @progbits
.globl FirstRiderWalkToFifth
FirstRiderWalkToFifth:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $t6, 0x18($a0)
    lui $at, 0xFFFA                      # 0xFFFA0000
    addu $a1, $t6, $at
    lui $at, 0x58                        # 0x00580001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    move $s0, $a0
    beq $at, $zero, 1f
     sw $a1, 0x18($a0)
    lui $t8, 0x58                        # 0x00580000
    lui $a1, %hi(FirstRiderStandByFifth)
    sw $t8, 0x18($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderStandByFifth)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0xD
    li $t9, 0x400
    sh $t9, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     move $a0, $zero
    li $t0, 0x8
    lui $at, %hi(ending_step)
    sh $t0, %lo(ending_step)($at)
    lui $at, %hi(end_trail_off)
    sb $zero, %lo(end_trail_off)($at)
    li $a0, 0x1C
    li $a1, -0x38
    move $a2, $zero
    jal EndTrailMake
     li $a3, 0x1
    b 2f
     nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigurePlayLoop
     move $a0, $zero
2:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80034F2C FirstRiderAnswer
# WHAT IT DOES: Answers the fifth rider.
# HOW: Once the clip has ended, 10 frames of cue 5 give cue 6; cue 7 starts clip 0.
# Entry: self, the rider. Exit: cue 6 in ending_step.
.section .text.FirstRiderAnswer, "ax", @progbits
.globl FirstRiderAnswer
FirstRiderAnswer:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
    lw $a2, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 2f
     lui $v0, %hi(ending_step)
    addiu $v0, $v0, %lo(ending_step)
    lhu $t6, 0x0($v0)
    li $at, 0x5
    bne $t6, $at, 1f
     move $a0, $a2
    lhu $t7, 0x2A($a2)
    li $at, 0xA
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($a2)
    li $t0, 0x6
    sh $t0, 0x0($v0)
1:
    lhu $t1, 0x0($v0)
    li $at, 0x7
    bne $t1, $at, 2f
     lui $a1, %hi(FirstRiderWalkToFifth)
    sh $zero, 0x2A($a2)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderWalkToFifth)
    move $a0, $zero
    jal FigureStartMotion
     move $a1, $zero
2:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80034FC8 FirstRiderListenAgain
# WHAT IT DOES: Waits for cue 5.
# HOW: Then starts clip 2 with EndLongMarkMake's picture.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderListenAgain, "ax", @progbits
.globl FirstRiderListenAgain
FirstRiderListenAgain:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x5
    bne $t6, $at, 1f
     lui $a1, %hi(FirstRiderAnswer)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderAnswer)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x2
    li $a0, 0x55
    li $a1, -0x62
    jal EndLongMarkMake
     move $a2, $zero
1:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80035030 FirstRiderListen
# WHAT IT DOES: Waits for cue 3.
# HOW: Then starts clip 2 with EndLongMarkMake's picture.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderListen, "ax", @progbits
.globl FirstRiderListen
FirstRiderListen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     move $a0, $zero
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x3
    bne $t6, $at, 1f
     lui $a1, %hi(FirstRiderListenAgain)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderListenAgain)
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x2
    li $a0, 0x55
    li $a1, -0x62
    jal EndLongMarkMake
     move $a2, $zero
    lw $t7, 0x18($sp)
    nop
    sh $zero, 0x2A($t7)
1:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800350A4 FirstRiderWalkOn
# WHAT IT DOES: Comes on from far up x to 144.
# HOW: Moves 2.44 a frame. There it starts clip 1 and EndOpenMarkMake's picture
#   shows.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderWalkOn, "ax", @progbits
.globl FirstRiderWalkOn
FirstRiderWalkOn:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $t6, 0x18($a0)
    lui $at, 0xFFFD                      # 0xFFFD8FD8
    ori $at, $at, 0x8FD8
    addu $a1, $t6, $at
    lui $at, 0x90                        # 0x00900001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    move $s0, $a0
    beq $at, $zero, 1f
     sw $a1, 0x18($a0)
    lui $t8, 0x90                        # 0x00900000
    lui $a1, %hi(FirstRiderListen)
    sw $t8, 0x18($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderListen)
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    move $a0, $zero
    jal FigureStartMotion
     li $a1, 0x1
    li $a0, 0x50
    jal EndOpenMarkMake
     li $a1, -0x68
    b 2f
     nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    jal FigurePlayLoop
     move $a0, $zero
2:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80035150 FirstRiderWaitForStart
# WHAT IT DOES: Waits off the stage for cue 2.
# HOW: Looks at ending_step each frame.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderWaitForStart, "ax", @progbits
.globl FirstRiderWaitForStart
FirstRiderWaitForStart:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x2
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $a1, %hi(FirstRiderWalkOn)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FirstRiderWalkOn)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80035184 FirstRiderInit
# WHAT IT DOES: Sets the first rider up, off the stage up x.
# HOW: Loads character 0 as rider 0 with clip 0, facing down x.
# Entry: self, the rider. Exit: nothing.
.section .text.FirstRiderInit, "ax", @progbits
.globl FirstRiderInit
FirstRiderInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    lui $t6, 0x190                       # 0x01900000
    li $t7, 0xC00
    move $s0, $a0
    sw $t6, 0x18($a0)
    sw $zero, 0x1C($a0)
    sw $zero, 0x20($a0)
    sh $zero, 0x24($a0)
    sh $t7, 0x26($a0)
    sh $zero, 0x28($a0)
    move $a0, $zero
    jal FigureInit
     move $a1, $zero
    move $a0, $zero
    jal FigureStartMotion
     move $a1, $zero
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     move $a0, $zero
    lh $a1, 0x24($s0)
    lh $a2, 0x26($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     move $a0, $zero
    lui $a1, %hi(FirstRiderWaitForStart)
    addiu $a1, $a1, %lo(FirstRiderWaitForStart)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
