# The ending's fourth rider: everything the rider in model slot 3 does while the
# staff roll runs, built like the third rider's file: one object that hands
# itself from routine to routine, last act first. In the middle acts it is
# drawn together with a board.

.set noreorder
.set noat
.set nomacro

# @routine 800394E0 EndFourthLastPose
# WHAT IT DOES: The last routine: holds the closing animation.
# HOW: Steps the animation and draws; no routine follows.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthLastPose, "ax", @progbits
.globl EndFourthLastPose
EndFourthLastPose:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    jal FigureShow
     li $a0, 0x3
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003950C EndFourthWaitLastPose
# WHAT IT DOES: Waits for the call to the closing animation.
# HOW: Runs its animation and is drawn until the scene reaches step 0x41.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthWaitLastPose, "ax", @progbits
.globl EndFourthWaitLastPose
EndFourthWaitLastPose:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    jal FigureShow
     li $a0, 0x3
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x41
    bne $t6, $at, 1f
     move $a0, $s0
    lui $a1, %hi(EndFourthLastPose)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthLastPose)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x5B
    li $t7, 0xC00
    sh $t7, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x3
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80039584 EndFourthLandingLast
# WHAT IT DOES: Plays the last animation after the long leap, holds it and
#   lets the scene go on.
# HOW: Steps the animation; when it has ended and held for 20 frames it
#   gives way to the next.
# Entry: the rider. Exit: the scene step 0x40.
.section .text.EndFourthLandingLast, "ax", @progbits
.globl EndFourthLandingLast
EndFourthLandingLast:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x3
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
    lui $a1, %hi(EndFourthWaitLastPose)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(EndFourthWaitLastPose)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x5A
    li $t0, 0x40
    lui $at, %hi(ending_step)
    sh $t0, %lo(ending_step)($at)
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80039610 EndFourthLandingHold
# WHAT IT DOES: Holds the first animation after the long leap; at its end a
#   mark appears at the right.
# HOW: Steps the animation; when it has ended and held for 27 frames it
#   gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthLandingHold, "ax", @progbits
.globl EndFourthLandingHold
EndFourthLandingHold:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x3
    lw $t6, 0x18($sp)
    lw $a2, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 2f
     lw $ra, 0x14($sp)
    lhu $t7, 0x2A($a2)
    li $at, 0x1B
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($a2)
    lui $a1, %hi(EndFourthLandingLast)
    sh $zero, 0x2A($a2)
    addiu $a1, $a1, %lo(EndFourthLandingLast)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x59
    li $a0, 0x30
    jal EndOpenMarkMake
     li $a1, -0x5B
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8003969C EndFourthComeNearer
# WHAT IT DOES: Comes nearer after the long leap.
# HOW: z rises while the animation runs; after it 20 frames are counted.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthComeNearer, "ax", @progbits
.globl EndFourthComeNearer
EndFourthComeNearer:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    li $at, 0x1
    bne $v0, $at, 1f
     nop
    lhu $t6, 0x2A($s0)
    li $at, 0x14
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 2f
     sh $t7, 0x2A($s0)
    lui $a1, %hi(EndFourthLandingHold)
    sh $zero, 0x2A($s0)
    addiu $a1, $a1, %lo(EndFourthLandingHold)
    jal ObjectSetUpdate
     move $a0, $s0
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x58
    b 3f
     lw $a1, 0x18($s0)
1:
    lw $t9, 0x20($s0)
    lui $at, 0x8                         # 0x00080000
    addu $t0, $t9, $at
    sw $t0, 0x20($s0)
2:
    lw $a1, 0x18($s0)
3:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    jal FigureShow
     li $a0, 0x3
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003973C EndFourthSlideAfterLeap
# WHAT IT DOES: Slides on to the right after the long leap and waits to
#   come nearer.
# HOW: x rises while the animation runs; at step 0x3F the next routine.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthSlideAfterLeap, "ax", @progbits
.globl EndFourthSlideAfterLeap
EndFourthSlideAfterLeap:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    bne $v0, $zero, 1f
     lui $at, 0x1                         # 0x00018000
    lw $t6, 0x18($s0)
    ori $at, $at, 0x8000
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addu $a1, $t6, $at
    sw $a1, 0x18($s0)
    jal FigurePlace
     li $a0, 0x3
1:
    lui $t8, %hi(ending_step)
    lhu $t8, %lo(ending_step)($t8)
    li $at, 0x3F
    bne $t8, $at, 2f
     move $a0, $s0
    lui $a1, %hi(EndFourthComeNearer)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthComeNearer)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x57
2:
    jal FigureShow
     li $a0, 0x3
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800397C4 EndFourthLongLeap
# WHAT IT DOES: Flies right and away from the picture in an arc.
# HOW: x and z move by fixed steps, y rises for four frames and falls after
#   them, until the animation has ended.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthLongLeap, "ax", @progbits
.globl EndFourthLongLeap
EndFourthLongLeap:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    sw $v0, 0x20($sp)
    lhu $v1, 0x2A($s0)
    li $a0, 0x3
    slti $at, $v1, 0x5
    beq $at, $zero, 1f
     addiu $t3, $v1, 0x1
    b 2f
     li $v0, 0x1
1:
    li $v0, -0x1
2:
    lw $t6, 0x18($s0)
    lui $at, 0x7                         # 0x00076000
    ori $at, $at, 0x6000
    lw $t8, 0x1C($s0)
    lw $t1, 0x20($s0)
    addu $a1, $t6, $at
    sll $t9, $v0, 19
    lui $at, 0xFFFA                      # 0xFFFA0000
    addu $a2, $t8, $t9
    addu $a3, $t1, $at
    sw $a1, 0x18($s0)
    sw $a2, 0x1C($s0)
    sw $a3, 0x20($s0)
    jal FigurePlace
     sh $t3, 0x2A($s0)
    jal FigureShow
     li $a0, 0x3
    lw $t4, 0x20($sp)
    li $at, 0x1
    bne $t4, $at, 3f
     move $a0, $s0
    lui $a1, %hi(EndFourthSlideAfterLeap)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthSlideAfterLeap)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x5D
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80039880 EndFourthRushLeft
# WHAT IT DOES: Rushes to the left until it is sent off on the long leap.
# HOW: x falls by a fixed step; at step 0x3C the next routine.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthRushLeft, "ax", @progbits
.globl EndFourthRushLeft
EndFourthRushLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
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
    lui $a1, %hi(EndFourthLongLeap)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthLongLeap)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x5C
    li $t9, 0xC00
    sh $t9, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x3
1:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80039930 EndFourthWaitRushLeft
# WHAT IT DOES: Loops its animation at the right until it rushes left.
# HOW: Runs its animation and is drawn until the scene reaches step 0x3A.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthWaitRushLeft, "ax", @progbits
.globl EndFourthWaitRushLeft
EndFourthWaitRushLeft:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lw $v0, 0x18($sp)
    li $a0, 0x3
    lhu $a1, 0x2E($v0)
    lhu $a2, 0x30($v0)
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x3A
    bne $t6, $at, 1f
     lui $a1, %hi(EndFourthRushLeft)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthRushLeft)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003998C EndFourthDriftRight
# WHAT IT DOES: Drifts to the right.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthDriftRight, "ax", @progbits
.globl EndFourthDriftRight
EndFourthDriftRight:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x00024000
    ori $at, $at, 0x4000
    lui $v0, 0xE0                        # 0x00E00000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(EndFourthWaitRushLeft)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(EndFourthWaitRushLeft)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80039A14 EndFourthWaitDriftRight
# WHAT IT DOES: Loops its animation until it drifts right.
# HOW: Runs its animation and is drawn until the scene reaches step 0x38.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthWaitDriftRight, "ax", @progbits
.globl EndFourthWaitDriftRight
EndFourthWaitDriftRight:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lw $v0, 0x18($sp)
    li $a0, 0x3
    lhu $a1, 0x2E($v0)
    lhu $a2, 0x30($v0)
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x38
    bne $t6, $at, 1f
     lui $a1, %hi(EndFourthDriftRight)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthDriftRight)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80039A70 EndFourthThirdEntry
# WHAT IT DOES: Comes in from the right to its place.
# HOW: x falls to its mark; passing the right edge moves the scene on once.
# Entry: the rider. Exit: the scene step 0x36.
.section .text.EndFourthThirdEntry, "ax", @progbits
.globl EndFourthThirdEntry
EndFourthThirdEntry:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lw $t6, 0x18($s0)
    lui $at, 0xFFFB                      # 0xFFFB8000
    ori $at, $at, 0x8000
    addu $a1, $t6, $at
    lui $at, 0xA0                        # 0x00A00001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xA0                        # 0x00A00000
    lui $a1, %hi(EndFourthWaitDriftRight)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(EndFourthWaitDriftRight)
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
    li $at, 0x35
    bne $t9, $at, 2f
     li $t0, 0x36
    sh $t0, 0x0($v0)
    lw $a1, 0x18($s0)
    nop
2:
    lw $a2, 0x1C($s0)
3:
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80039B38 EndFourthWaitThirdEntry
# WHAT IT DOES: Waits out of sight to come in from the right.
# HOW: Not drawn. At step 0x35 it is put at the right edge, a little back.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthWaitThirdEntry, "ax", @progbits
.globl EndFourthWaitThirdEntry
EndFourthWaitThirdEntry:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x35
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $a1, %hi(EndFourthThirdEntry)
    addiu $a1, $a1, %lo(EndFourthThirdEntry)
    jal ObjectSetUpdate
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    lui $t7, 0x190                       # 0x01900000
    lui $t8, 0xFFF8                      # 0xFFF80000
    sw $t7, 0x18($a0)
    sw $t8, 0x20($a0)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80039B84 EndFourthLeaveLeft
# WHAT IT DOES: Moves out of the picture to the left, swerving back and
#   near again.
# HOW: x falls all the way; z falls until the middle left is passed and
#   then rises to 0 or a little over it. Passing the left edge moves the
#   scene on once.
# Entry: the rider. Exit: the scene step 0x32.
.section .text.EndFourthLeaveLeft, "ax", @progbits
.globl EndFourthLeaveLeft
EndFourthLeaveLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lw $t6, 0x18($s0)
    lui $v0, 0xFFFB                      # 0xFFFB8000
    ori $v0, $v0, 0x8000
    lui $at, 0xFFC0                      # 0xFFC00000
    addu $t7, $t6, $v0
    slt $at, $t7, $at
    sw $t7, 0x18($s0)
    bne $at, $zero, 1f
     move $a1, $t7
    lw $t8, 0x20($s0)
    move $a1, $t7
    addu $t9, $t8, $v0
    b 2f
     sw $t9, 0x20($s0)
1:
    lw $v0, 0x20($s0)
    lui $at, 0x7                         # 0x00070000
    bgez $v0, 2f
     addu $t0, $v0, $at
    lw $a1, 0x18($s0)
    sw $t0, 0x20($s0)
2:
    lui $at, 0xFE70                      # 0xFE700001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 3f
     lui $t1, 0xFE70                      # 0xFE700000
    lui $a1, %hi(EndFourthWaitThirdEntry)
    sw $t1, 0x18($s0)
    addiu $a1, $a1, %lo(EndFourthWaitThirdEntry)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
3:
    lui $at, 0xFF10                      # 0xFF100001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 4f
     lui $v0, %hi(ending_step)
    addiu $v0, $v0, %lo(ending_step)
    lhu $t2, 0x0($v0)
    li $at, 0x31
    bne $t2, $at, 4f
     li $t3, 0x32
    sh $t3, 0x0($v0)
    lw $a1, 0x18($s0)
    nop
4:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80039C84 EndFourthWaitLeaveLeft
# WHAT IT DOES: Waits until it moves out to the left.
# HOW: Runs its animation and is drawn until the scene reaches step 0x31.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthWaitLeaveLeft, "ax", @progbits
.globl EndFourthWaitLeaveLeft
EndFourthWaitLeaveLeft:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    lw $v0, 0x18($sp)
    li $a0, 0x3
    lhu $a1, 0x2E($v0)
    lhu $a2, 0x30($v0)
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x31
    bne $t6, $at, 1f
     lui $a1, %hi(EndFourthLeaveLeft)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthLeaveLeft)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x4B
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80039CEC EndFourthEdgeLeft
# WHAT IT DOES: Edges to the left, plays one animation three times and lets
#   the scene go on.
# HOW: x falls while the animation runs; after it the animation is started
#   again every 28 frames, and the third time the scene moves on instead.
# Entry: the rider. Exit: the scene step 0x2E.
.section .text.EndFourthEdgeLeft, "ax", @progbits
.globl EndFourthEdgeLeft
EndFourthEdgeLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    bne $v0, $zero, 1f
     nop
    lw $t6, 0x18($s0)
    lui $at, 0xFFFF                      # 0xFFFF6000
    ori $at, $at, 0x6000
    addu $t7, $t6, $at
    b 7f
     sw $t7, 0x18($s0)
1:
    lhu $t8, 0x2A($s0)
    li $v1, 0x1C
    addiu $t9, $t8, 0x1
    andi $v0, $t9, 0xFFFF
    div $zero, $v0, $v1
    sh $t9, 0x2A($s0)
    bne $v1, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $v1, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 3f
     nop
    break 6
3:
    mfhi $t0
    bne $t0, $zero, 7f
     nop
    div $zero, $v0, $v1
    lui $a1, %hi(EndFourthWaitLeaveLeft)
    bne $v1, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $v1, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 5f
     nop
    break 6
5:
    li $at, 0x3
    addiu $a1, $a1, %lo(EndFourthWaitLeaveLeft)
    li $a0, 0x3
    mflo $t1
    bne $t1, $at, 6f
     nop
    jal ObjectSetUpdate
     move $a0, $s0
    li $t2, 0x2E
    lui $at, %hi(ending_step)
    b 7f
     sh $t2, %lo(ending_step)($at)
6:
    jal FigureStartMotion
     li $a1, 0x4A
7:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80039E08 EndFourthRestBeforeEdge
# WHAT IT DOES: Rests a moment before it edges left.
# HOW: Counts 15 frames, drawn without the board.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthRestBeforeEdge, "ax", @progbits
.globl EndFourthRestBeforeEdge
EndFourthRestBeforeEdge:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x2A($a0)
    li $at, 0xF
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a0)
    lui $a1, %hi(EndFourthEdgeLeft)
    sh $zero, 0x2A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthEdgeLeft)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x4A
1:
    jal FigureShow
     li $a0, 0x3
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80039E5C EndFourthStepLeft
# WHAT IT DOES: Moves left, one animation after the other, until its place
#   is reached.
# HOW: x falls by a fixed step. When an animation ends it is started again,
#   or, past the mark, the scene moves on.
# Entry: the rider. Exit: the scene step 0x2D.
.section .text.EndFourthStepLeft, "ax", @progbits
.globl EndFourthStepLeft
EndFourthStepLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    lw $t6, 0x18($s0)
    lui $at, 0xFFFD                      # 0xFFFD8000
    ori $at, $at, 0x8000
    li $v1, 0x1
    addu $t7, $t6, $at
    bne $v0, $v1, 1f
     sw $t7, 0x18($s0)
    lui $at, 0x80                        # 0x00800001
    ori $at, $at, 0x1
    slt $at, $t7, $at
    beq $at, $zero, 1f
     move $a0, $s0
    lui $a1, %hi(EndFourthRestBeforeEdge)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthRestBeforeEdge)
    li $t9, 0x2D
    lui $at, %hi(ending_step)
    sh $t9, %lo(ending_step)($at)
    lw $a1, 0x18($s0)
    b 3f
     lw $a2, 0x1C($s0)
1:
    lw $a1, 0x18($s0)
    bne $v0, $v1, 2f
     lui $at, 0x80                        # 0x00800001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    bne $at, $zero, 2f
     li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x4B
    lw $a1, 0x18($s0)
    nop
2:
    lw $a2, 0x1C($s0)
3:
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80039F2C EndFourthWaitStepLeft
# WHAT IT DOES: Waits out of sight to come in from the right once more.
# HOW: Not drawn. At step 0x2C the next routine.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthWaitStepLeft, "ax", @progbits
.globl EndFourthWaitStepLeft
EndFourthWaitStepLeft:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x2C
    sw $ra, 0x14($sp)
    bne $t6, $at, 1f
     sw $a0, 0x18($sp)
    lui $a1, %hi(EndFourthStepLeft)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthStepLeft)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x4B
    lw $t7, 0x18($sp)
    nop
    sh $zero, 0x2A($t7)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80039F7C EndFourthLeaveRight
# WHAT IT DOES: Moves out of the picture to the right and lets the scene go
#   on.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: the scene step 0x28.
.section .text.EndFourthLeaveRight, "ax", @progbits
.globl EndFourthLeaveRight
EndFourthLeaveRight:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x00028000
    ori $at, $at, 0x8000
    lui $v0, 0x190                       # 0x01900000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(EndFourthWaitStepLeft)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(EndFourthWaitStepLeft)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t8, 0x28
    lui $at, %hi(ending_step)
    sh $t8, %lo(ending_step)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003A010 EndFourthRestBeforeLeaveRight
# WHAT IT DOES: Stays in place before it moves out to the right.
# HOW: Counts 65 frames, then the next routine.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthRestBeforeLeaveRight, "ax", @progbits
.globl EndFourthRestBeforeLeaveRight
EndFourthRestBeforeLeaveRight:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lhu $t6, 0x2A($s0)
    li $at, 0x41
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($s0)
    lui $a1, %hi(EndFourthLeaveRight)
    sh $zero, 0x2A($s0)
    addiu $a1, $a1, %lo(EndFourthLeaveRight)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003A078 EndFourthSwaySecondLeft
# WHAT IT DOES: Sways left to its place, the second time.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthSwaySecondLeft, "ax", @progbits
.globl EndFourthSwaySecondLeft
EndFourthSwaySecondLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lw $t6, 0x18($s0)
    lui $at, 0xFFFD                      # 0xFFFD8000
    ori $at, $at, 0x8000
    addu $a1, $t6, $at
    lui $at, 0x80                        # 0x00800001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0x80                        # 0x00800000
    lui $a1, %hi(EndFourthRestBeforeLeaveRight)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(EndFourthRestBeforeLeaveRight)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003A108 EndFourthSwaySecondRight
# WHAT IT DOES: Sways to the right, the second time.
# HOW: x moves by a fixed step for 40 frames.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthSwaySecondRight, "ax", @progbits
.globl EndFourthSwaySecondRight
EndFourthSwaySecondRight:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x00020000
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addu $a1, $t6, $at
    sw $a1, 0x18($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $t8, 0x2A($s0)
    li $at, 0x28
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0xFFFF
    bne $t0, $at, 1f
     sh $t9, 0x2A($s0)
    lui $a1, %hi(EndFourthSwaySecondLeft)
    sh $zero, 0x2A($s0)
    addiu $a1, $a1, %lo(EndFourthSwaySecondLeft)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003A190 EndFourthSwayFirstLeft
# WHAT IT DOES: Sways to the left, the first time.
# HOW: x moves by a fixed step for 45 frames.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthSwayFirstLeft, "ax", @progbits
.globl EndFourthSwayFirstLeft
EndFourthSwayFirstLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lw $t6, 0x18($s0)
    lui $at, 0xFFFD                      # 0xFFFD8000
    ori $at, $at, 0x8000
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addu $a1, $t6, $at
    sw $a1, 0x18($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $t8, 0x2A($s0)
    li $at, 0x2D
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0xFFFF
    bne $t0, $at, 1f
     sh $t9, 0x2A($s0)
    lui $a1, %hi(EndFourthSwaySecondRight)
    sh $zero, 0x2A($s0)
    addiu $a1, $a1, %lo(EndFourthSwaySecondRight)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003A21C EndFourthSwayFirstRight
# WHAT IT DOES: Sways to the right, the first time.
# HOW: x moves by a fixed step for 30 frames.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthSwayFirstRight, "ax", @progbits
.globl EndFourthSwayFirstRight
EndFourthSwayFirstRight:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x00028000
    ori $at, $at, 0x8000
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addu $a1, $t6, $at
    sw $a1, 0x18($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $t8, 0x2A($s0)
    li $at, 0x1E
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0xFFFF
    bne $t0, $at, 1f
     sh $t9, 0x2A($s0)
    lui $a1, %hi(EndFourthSwayFirstLeft)
    sh $zero, 0x2A($s0)
    addiu $a1, $a1, %lo(EndFourthSwayFirstLeft)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003A2A8 EndFourthWaitSway
# WHAT IT DOES: Loops its animation until it starts to sway.
# HOW: 45 frames into step 0x23 the next routine.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthWaitSway, "ax", @progbits
.globl EndFourthWaitSway
EndFourthWaitSway:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x23
    bne $t6, $at, 2f
     lw $ra, 0x1C($sp)
    lhu $t7, 0x2A($s0)
    li $at, 0x2D
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($s0)
    lui $a1, %hi(EndFourthSwayFirstRight)
    sh $zero, 0x2A($s0)
    addiu $a1, $a1, %lo(EndFourthSwayFirstRight)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lw $ra, 0x1C($sp)
2:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003A324 EndFourthSecondEntry
# WHAT IT DOES: Comes in from the left to its place.
# HOW: x rises to its mark; passing the middle moves the scene on once.
# Entry: the rider. Exit: the scene step 0x21.
.section .text.EndFourthSecondEntry, "ax", @progbits
.globl EndFourthSecondEntry
EndFourthSecondEntry:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lw $t6, 0x18($s0)
    lui $at, 0x2                         # 0x00028000
    ori $at, $at, 0x8000
    lui $v0, 0x80                        # 0x00800000
    addu $a1, $t6, $at
    slt $at, $a1, $v0
    bne $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $a1, %hi(EndFourthWaitSway)
    sh $zero, 0x2A($s0)
    sw $v0, 0x18($s0)
    addiu $a1, $a1, %lo(EndFourthWaitSway)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
1:
    lui $at, 0x20                        # 0x00200000
    slt $at, $a1, $at
    bne $at, $zero, 2f
     lui $v0, %hi(ending_step)
    addiu $v0, $v0, %lo(ending_step)
    lhu $t8, 0x0($v0)
    li $at, 0x20
    bne $t8, $at, 2f
     li $t9, 0x21
    sh $t9, 0x0($v0)
    lw $a1, 0x18($s0)
    nop
2:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003A3E0 EndFourthRushOutLeft
# WHAT IT DOES: Rushes out to the left.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthRushOutLeft, "ax", @progbits
.globl EndFourthRushOutLeft
EndFourthRushOutLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lw $t6, 0x18($s0)
    lui $at, 0xFFFA                      # 0xFFFA0000
    addu $a1, $t6, $at
    lui $at, 0xFF60                      # 0xFF600001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xFF60                      # 0xFF600000
    lui $a1, %hi(EndFourthSecondEntry)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(EndFourthSecondEntry)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003A46C EndFourthRepeatInPlace
# WHAT IT DOES: Plays one animation again and again, and lets the scene go
#   on after the third.
# HOW: The scene steps from 0x1D to 0x1E once the animation has been
#   running for three frames of that step. At step 0x20 the next routine.
# Entry: the rider. Exit: the scene step 0x1E.
.section .text.EndFourthRepeatInPlace, "ax", @progbits
.globl EndFourthRepeatInPlace
EndFourthRepeatInPlace:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    sw $v0, 0x20($sp)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $v1, 0x20($sp)
    lui $t6, %hi(ending_step)
    bne $v1, $zero, 1f
     li $a0, 0x3
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x1D
    bne $t6, $at, 2f
     li $at, 0x1
    lhu $t7, 0x2A($s0)
    li $at, 0x3
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($s0)
    li $t0, 0x1E
    lui $at, %hi(ending_step)
    sh $t0, %lo(ending_step)($at)
    sh $zero, 0x2A($s0)
1:
    li $at, 0x1
2:
    bne $v1, $at, 3f
     nop
    jal FigureStartMotion
     li $a1, 0x4A
3:
    lui $t1, %hi(ending_step)
    lhu $t1, %lo(ending_step)($t1)
    li $at, 0x20
    bne $t1, $at, 4f
     move $a0, $s0
    lui $a1, %hi(EndFourthRushOutLeft)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthRushOutLeft)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x4B
4:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8003A538 EndFourthWaitRepeat
# WHAT IT DOES: Holds still until the third rider has come.
# HOW: At step 0x1D the next routine.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthWaitRepeat, "ax", @progbits
.globl EndFourthWaitRepeat
EndFourthWaitRepeat:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    lw $t6, 0x18($sp)
    sw $ra, 0x14($sp)
    lhu $a2, 0x30($t6)
    lhu $a1, 0x2E($t6)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lui $t7, %hi(ending_step)
    lhu $t7, %lo(ending_step)($t7)
    li $at, 0x1D
    bne $t7, $at, 1f
     lui $a1, %hi(EndFourthRepeatInPlace)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthRepeatInPlace)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x4A
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003A598 EndFourthComeLeft
# WHAT IT DOES: Comes slowly to the left with its board and lets the scene
#   go on.
# HOW: The looping animation runs, x moves by a fixed step and stops at its
#   mark, where the next routine takes over.
# Entry: the rider. Exit: the scene step 0x1C.
.section .text.EndFourthComeLeft, "ax", @progbits
.globl EndFourthComeLeft
EndFourthComeLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    lw $t6, 0x18($s0)
    lui $at, 0xFFFE                      # 0xFFFE8000
    ori $at, $at, 0x8000
    addu $a1, $t6, $at
    lui $at, 0xC8                        # 0x00C80001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    beq $at, $zero, 1f
     sw $a1, 0x18($s0)
    lui $t8, 0xC8                        # 0x00C80000
    lui $a1, %hi(EndFourthWaitRepeat)
    sw $t8, 0x18($s0)
    addiu $a1, $a1, %lo(EndFourthWaitRepeat)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t9, 0x1C
    lui $at, %hi(ending_step)
    sh $t9, %lo(ending_step)($at)
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $a1, 0x2E($s0)
    lhu $a2, 0x30($s0)
    li $a0, 0x3
    jal FigureShowOnBoardAgain
     li $a3, 0xB
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003A634 EndFourthBoardSecond
# WHAT IT DOES: Plays the second of two animations with the board.
# HOW: Drawn with the board. When the animation has ended the rider is set
#   further left.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthBoardSecond, "ax", @progbits
.globl EndFourthBoardSecond
EndFourthBoardSecond:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    sw $v0, 0x20($sp)
    lhu $a2, 0x30($s0)
    lhu $a1, 0x2E($s0)
    jal FigureShowOnBoard
     li $a0, 0x3
    lw $t6, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 1f
     move $a0, $s0
    lui $a1, %hi(EndFourthComeLeft)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthComeLeft)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x49
    lw $t7, 0x18($s0)
    lui $at, 0xFFEC                      # 0xFFEC0000
    addu $t8, $t7, $at
    sw $t8, 0x18($s0)
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8003A6A8 EndFourthBoardFirst
# WHAT IT DOES: Plays the first of two animations with the board.
# HOW: Steps the animation; when it has ended it gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthBoardFirst, "ax", @progbits
.globl EndFourthBoardFirst
EndFourthBoardFirst:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    sw $a0, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    lw $v1, 0x20($sp)
    sw $v0, 0x18($sp)
    lhu $a2, 0x30($v1)
    lhu $a1, 0x2E($v1)
    jal FigureShowOnBoard
     li $a0, 0x3
    lw $t6, 0x18($sp)
    li $at, 0x1
    bne $t6, $at, 1f
     lui $a1, %hi(EndFourthBoardSecond)
    lw $a0, 0x20($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthBoardSecond)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x42
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8003A70C EndFourthRestAtRight
# WHAT IT DOES: Rests at the right, then calls the boards away.
# HOW: Counts 30 frames without moving the animation. Step 0x1B takes the
#   flying boards off the list; from here on the rider is drawn with its
#   own.
# Entry: the rider. Exit: the scene step 0x1B.
.section .text.EndFourthRestAtRight, "ax", @progbits
.globl EndFourthRestAtRight
EndFourthRestAtRight:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigureShow
     li $a0, 0x3
    lw $a2, 0x18($sp)
    li $at, 0x1E
    lhu $t6, 0x2A($a2)
    li $t9, 0x1B
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($a2)
    sh $zero, 0x2A($a2)
    lui $at, %hi(ending_step)
    lui $a1, %hi(EndFourthBoardFirst)
    sh $t9, %lo(ending_step)($at)
    addiu $a1, $a1, %lo(EndFourthBoardFirst)
    jal ObjectSetUpdate
     move $a0, $a2
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x41
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003A77C EndFourthSlideRight
# WHAT IT DOES: Slides on to the right after the second leap.
# HOW: x rises while the animation runs.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthSlideRight, "ax", @progbits
.globl EndFourthSlideRight
EndFourthSlideRight:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    li $at, 0x1
    bne $v0, $at, 1f
     li $a0, 0x3
    lui $a1, %hi(EndFourthRestAtRight)
    addiu $a1, $a1, %lo(EndFourthRestAtRight)
    jal ObjectSetUpdate
     move $a0, $s0
    b 2f
     nop
1:
    lw $t6, 0x18($s0)
    lui $at, 0x4                         # 0x00040000
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addu $a1, $t6, $at
    jal FigurePlace
     sw $a1, 0x18($s0)
2:
    jal FigureShow
     li $a0, 0x3
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003A7EC EndFourthRelayLeapSecond
# WHAT IT DOES: Leaps right in a low arc, the second time.
# HOW: x moves by a fixed step, y rises for four frames and falls after
#   them.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthRelayLeapSecond, "ax", @progbits
.globl EndFourthRelayLeapSecond
EndFourthRelayLeapSecond:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    lhu $t6, 0x2A($s0)
    lw $t8, 0x18($s0)
    lui $at, 0x7                         # 0x00070000
    addiu $t7, $t6, 0x1
    andi $t0, $t7, 0xFFFF
    addu $t9, $t8, $at
    slti $at, $t0, 0x5
    sh $t7, 0x2A($s0)
    beq $at, $zero, 1f
     sw $t9, 0x18($s0)
    lw $t1, 0x1C($s0)
    lui $at, 0x5                         # 0x00050000
    addu $t2, $t1, $at
    b 2f
     sw $t2, 0x1C($s0)
1:
    lw $t3, 0x1C($s0)
    lui $at, 0xFFFB                      # 0xFFFB0000
    addu $t4, $t3, $at
    sw $t4, 0x1C($s0)
2:
    li $at, 0x1
    bne $v0, $at, 3f
     move $a0, $s0
    lui $a1, %hi(EndFourthSlideRight)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthSlideRight)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x40
3:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    jal FigureShow
     li $a0, 0x3
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003A8A4 EndFourthRelayLeapFirst
# WHAT IT DOES: Leaps right out of the relay and lets the scene go on.
# HOW: x and y rise by fixed steps while the animation runs.
# Entry: the rider. Exit: the scene step 0x1A.
.section .text.EndFourthRelayLeapFirst, "ax", @progbits
.globl EndFourthRelayLeapFirst
EndFourthRelayLeapFirst:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $t6, 0x18($a0)
    lui $at, 0x10                        # 0x00100000
    addu $t7, $t6, $at
    move $s0, $a0
    sw $t7, 0x18($a0)
    lw $a3, 0x20($s0)
    lw $a2, 0x1C($s0)
    lw $a1, 0x18($s0)
    jal FigurePlace
     li $a0, 0x3
    jal FigurePlayOnce
     li $a0, 0x3
    sw $v0, 0x20($sp)
    jal FigureShow
     li $a0, 0x3
    lw $t8, 0x1C($s0)
    lui $at, 0x5                         # 0x00050000
    addu $t9, $t8, $at
    sw $t9, 0x1C($s0)
    lw $t0, 0x20($sp)
    li $at, 0x1
    bne $t0, $at, 1f
     li $t1, 0x1A
    sh $zero, 0x2A($s0)
    lui $at, %hi(ending_step)
    lui $a1, %hi(EndFourthRelayLeapSecond)
    sh $t1, %lo(ending_step)($at)
    addiu $a1, $a1, %lo(EndFourthRelayLeapSecond)
    jal ObjectSetUpdate
     move $a0, $s0
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x3F
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8003A944 EndFourthRelayLand
# WHAT IT DOES: Lands in the relay and passes the turn on.
# HOW: The animation is stepped once, or twice from the third jump on.
# Entry: the rider. Exit: ending_relay_turn moved on.
.section .text.EndFourthRelayLand, "ax", @progbits
.globl EndFourthRelayLand
EndFourthRelayLand:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    sw $a0, 0x28($sp)
    lhu $t7, 0x2C($a0)
    li $s1, 0x1
    slti $at, $t7, 0x3
    bne $at, $zero, 1f
     nop
    b 1f
     li $s1, 0x2
1:
    blez $s1, 3f
     move $s0, $zero
2:
    jal FigurePlayOnce
     li $a0, 0x3
    addiu $s0, $s0, 0x1
    bne $s0, $s1, 2b
     nop
    sw $v0, 0x20($sp)
3:
    jal FigureShow
     li $a0, 0x3
    lw $v1, 0x20($sp)
    li $at, 0x1
    bne $v1, $at, 4f
     lui $v0, %hi(ending_relay_turn)
    addiu $v0, $v0, %lo(ending_relay_turn)
    lbu $t8, 0x0($v0)
    lw $a0, 0x28($sp)
    lui $a1, %hi(EndFourthRelayWait)
    addiu $t9, $t8, 0x1
    sb $t9, 0x0($v0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthRelayWait)
4:
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8003A9E0 EndFourthRelayJump
# WHAT IT DOES: Jumps to and fro in the relay.
# HOW: A jump takes four frames, up for two and down after them; at turns 1
#   and 5 it goes right, else left. From the third jump on two frames are
#   done at once. In the middle of the 13th the turn becomes 5, and its end
#   is the leap out of the relay.
# Entry: the rider. Exit: ending_relay_turn set to 5 in the last jump.
.section .text.EndFourthRelayJump, "ax", @progbits
.globl EndFourthRelayJump
EndFourthRelayJump:
    addiu $sp, $sp, -0x38
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lhu $t6, 0x2C($a0)
    move $s0, $a0
    slti $at, $t6, 0x3
    bne $at, $zero, 1f
     li $s4, 0x1
    b 1f
     li $s4, 0x2
1:
    blez $s4, 13f
     move $s1, $zero
    lui $s2, %hi(ending_relay_turn)
    addiu $s2, $s2, %lo(ending_relay_turn)
    li $s6, 0xD
    li $s5, 0x5
    li $s3, 0x1
2:
    jal FigurePlayOnce
     li $a0, 0x3
    jal FigureShow
     li $a0, 0x3
    lhu $t7, 0x2A($s0)
    nop
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    slti $at, $t9, 0x5
    beq $at, $zero, 8f
     sh $t8, 0x2A($s0)
    lbu $v0, 0x0($s2)
    nop
    beq $s3, $v0, 3f
     nop
    bne $s5, $v0, 4f
     nop
3:
    lw $t0, 0x18($s0)
    lui $at, 0x10                        # 0x00100000
    addu $t1, $t0, $at
    b 5f
     sw $t1, 0x18($s0)
4:
    lw $t2, 0x18($s0)
    lui $at, 0xFFF0                      # 0xFFF00000
    addu $t3, $t2, $at
    sw $t3, 0x18($s0)
5:
    lhu $t4, 0x2A($s0)
    nop
    slti $at, $t4, 0x3
    beq $at, $zero, 6f
     nop
    lw $t5, 0x1C($s0)
    lui $at, 0x9                         # 0x00090000
    addu $t6, $t5, $at
    b 7f
     sw $t6, 0x1C($s0)
6:
    lw $t7, 0x1C($s0)
    lui $at, 0xFFF7                      # 0xFFF70000
    addu $t8, $t7, $at
    sw $t8, 0x1C($s0)
7:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $t9, 0x2C($s0)
    addiu $s1, $s1, 0x1
    bne $s6, $t9, 12f
     nop
    lbu $t0, 0x0($s2)
    nop
    bne $s3, $t0, 12f
     nop
    lhu $t1, 0x2A($s0)
    li $at, 0x3
    bne $t1, $at, 12f
     li $t2, 0x5
    b 12f
     sb $t2, 0x0($s2)
8:
    lw $a1, 0x18($s0)
    lw $a3, 0x20($s0)
    sh $zero, 0x2A($s0)
    sw $zero, 0x1C($s0)
    li $a0, 0x3
    jal FigurePlace
     move $a2, $zero
    lui $a1, %hi(EndFourthRelayLand)
    addiu $a1, $a1, %lo(EndFourthRelayLand)
    jal ObjectSetUpdate
     move $a0, $s0
    lbu $v0, 0x0($s2)
    li $a0, 0x3
    beq $s3, $v0, 9f
     nop
    bne $s5, $v0, 10f
     li $a1, 0x3C
9:
    jal FigureStartMotion
     li $a1, 0x3A
    b 11f
     lhu $t5, 0x2C($s0)
10:
    jal FigureStartMotion
     li $a0, 0x3
    lhu $t3, 0x2C($s0)
    nop
    addiu $t4, $t3, 0x1
    sh $t4, 0x2C($s0)
    lhu $t5, 0x2C($s0)
11:
    nop
    bne $s6, $t5, 14f
     lw $ra, 0x34($sp)
    lbu $t6, 0x0($s2)
    move $a0, $s0
    bne $s5, $t6, 13f
     lui $a1, %hi(EndFourthRelayLeapFirst)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthRelayLeapFirst)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x3E
    b 13f
     sh $zero, 0x2C($s0)
12:
    bne $s1, $s4, 2b
     nop
13:
    lw $ra, 0x34($sp)
14:
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8003AC00 EndFourthRelayWait
# WHAT IT DOES: Waits for its turns in the relay, 1 and 3.
# HOW: Starts the jump that goes with the turn. The first one is entered
#   with the timer still at 15, so it starts in mid air.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthRelayWait, "ax", @progbits
.globl EndFourthRelayWait
EndFourthRelayWait:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigureShow
     li $a0, 0x3
    lui $v0, %hi(ending_relay_turn)
    lbu $v0, %lo(ending_relay_turn)($v0)
    li $at, 0x1
    beq $v0, $at, 1f
     move $a0, $s0
    li $at, 0x3
    bne $v0, $at, 6f
1:
     lui $a1, %hi(EndFourthRelayJump)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthRelayJump)
    lui $t6, %hi(ending_relay_turn)
    lbu $t6, %lo(ending_relay_turn)($t6)
    li $at, 0x1
    bne $t6, $at, 3f
     li $t1, 0x400
    lhu $t8, 0x2A($s0)
    li $t7, 0x400
    li $at, 0xF
    bne $t8, $at, 2f
     sh $t7, 0x26($s0)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x39
    li $t9, 0x2
    lui $t0, 0x12                        # 0x00120000
    sh $t9, 0x2A($s0)
    b 4f
     sw $t0, 0x1C($s0)
2:
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x3D
    b 5f
     lh $a1, 0x24($s0)
3:
    sh $t1, 0x26($s0)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x3B
4:
    lh $a1, 0x24($s0)
5:
    lh $a2, 0x26($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x3
6:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003ACD0 EndFourthRestBeforeRelay
# WHAT IT DOES: Rests a moment and lets the scene go on to the relay.
# HOW: Counts 15 frames and leaves the timer there.
# Entry: the rider. Exit: the scene step 0x19.
.section .text.EndFourthRestBeforeRelay, "ax", @progbits
.globl EndFourthRestBeforeRelay
EndFourthRestBeforeRelay:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigureShow
     li $a0, 0x3
    lhu $t6, 0x2A($s0)
    li $at, 0xF
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $at, 1f
     sh $t7, 0x2A($s0)
    li $t9, 0x19
    lui $at, %hi(ending_step)
    lui $a1, %hi(EndFourthRelayWait)
    sh $t9, %lo(ending_step)($at)
    addiu $a1, $a1, %lo(EndFourthRelayWait)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003AD40 EndFourthHoldBeforeRelay
# WHAT IT DOES: Holds an animation before the relay and lets the scene go
#   on.
# HOW: Steps the animation; when it has ended and held for 10 frames it
#   gives way to the next.
# Entry: the rider. Exit: the scene step 0x18.
.section .text.EndFourthHoldBeforeRelay, "ax", @progbits
.globl EndFourthHoldBeforeRelay
EndFourthHoldBeforeRelay:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x20($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    sw $v0, 0x18($sp)
    jal FigureShow
     li $a0, 0x3
    lw $t6, 0x18($sp)
    lw $a2, 0x20($sp)
    li $at, 0x1
    bne $t6, $at, 2f
     lw $ra, 0x14($sp)
    lhu $t7, 0x2A($a2)
    li $at, 0xA
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $at, 1f
     sh $t8, 0x2A($a2)
    sh $zero, 0x2A($a2)
    li $t0, 0x18
    lui $at, %hi(ending_step)
    lui $a1, %hi(EndFourthRestBeforeRelay)
    sh $t0, %lo(ending_step)($at)
    addiu $a1, $a1, %lo(EndFourthRestBeforeRelay)
    jal ObjectSetUpdate
     move $a0, $a2
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8003ADC0 EndFourthComeBackLeft
# WHAT IT DOES: Comes back to the left after the boards have flown.
# HOW: x and z fall by fixed steps to their mark.
# Entry: the rider. Exit: the scene step 0x17.
.section .text.EndFourthComeBackLeft, "ax", @progbits
.globl EndFourthComeBackLeft
EndFourthComeBackLeft:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayLoop
     li $a0, 0x3
    jal FigureShow
     li $a0, 0x3
    lw $t6, 0x18($s0)
    lui $at, 0xFFFD                      # 0xFFFD0000
    lw $t8, 0x20($s0)
    addu $a1, $t6, $at
    lui $at, 0xFFFF                      # 0xFFFF0000
    addu $t9, $t8, $at
    lui $at, 0x2D                        # 0x002D0001
    ori $at, $at, 0x1
    slt $at, $a1, $at
    sw $a1, 0x18($s0)
    beq $at, $zero, 1f
     sw $t9, 0x20($s0)
    lui $t0, 0x2D                        # 0x002D0000
    lui $t1, 0xFFFE                      # 0xFFFE0000
    lui $a1, %hi(EndFourthHoldBeforeRelay)
    sw $t0, 0x18($s0)
    sw $t1, 0x20($s0)
    addiu $a1, $a1, %lo(EndFourthHoldBeforeRelay)
    jal ObjectSetUpdate
     move $a0, $s0
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x38
    li $t2, 0x17
    lui $at, %hi(ending_step)
    sh $t2, %lo(ending_step)($at)
    li $t3, 0x400
    sh $t3, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a3, 0x28($s0)
    lh $a1, 0x24($s0)
    jal FigureTurn
     li $a0, 0x3
    lw $a1, 0x18($s0)
    nop
1:
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003AE8C EndFourthRepeatBeforeComeBack
# WHAT IT DOES: Plays one animation twice before it comes back left.
# HOW: A first frame is drawn as usual, the later ones by the twin of that
#   routine.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthRepeatBeforeComeBack, "ax", @progbits
.globl EndFourthRepeatBeforeComeBack
EndFourthRepeatBeforeComeBack:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    sw $v0, 0x20($sp)
    lhu $t6, 0x2C($s0)
    nop
    bne $t6, $zero, 1f
     nop
    jal FigureShow
     li $a0, 0x3
    b 2f
     lhu $t7, 0x2C($s0)
1:
    jal FigureShowAgain
     li $a0, 0x3
    lhu $t7, 0x2C($s0)
2:
    li $at, 0x1
    addiu $t8, $t7, 0x1
    sh $t8, 0x2C($s0)
    lw $t9, 0x20($sp)
    nop
    bne $t9, $at, 4f
     lw $ra, 0x1C($sp)
    lhu $t0, 0x2A($s0)
    sh $zero, 0x2C($s0)
    addiu $t1, $t0, 0x1
    andi $t2, $t1, 0xFFFF
    slti $at, $t2, 0x2
    beq $at, $zero, 3f
     sh $t1, 0x2A($s0)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x37
    b 4f
     lw $ra, 0x1C($sp)
3:
    lui $a1, %hi(EndFourthComeBackLeft)
    sh $zero, 0x2A($s0)
    addiu $a1, $a1, %lo(EndFourthComeBackLeft)
    jal ObjectSetUpdate
     move $a0, $s0
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0xF
    li $t3, 0xC00
    sh $t3, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x3
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8003AF6C EndFourthBeforeRepeat
# WHAT IT DOES: Plays an animation before the repeated one.
# HOW: Steps the animation; when it has ended it gives way to the next.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthBeforeRepeat, "ax", @progbits
.globl EndFourthBeforeRepeat
EndFourthBeforeRepeat:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    lw $a0, 0x18($sp)
    li $at, 0x1
    bne $v0, $at, 1f
     lui $a1, %hi(EndFourthRepeatBeforeComeBack)
    sh $zero, 0x2C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthRepeatBeforeComeBack)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x37
1:
    jal FigureShow
     li $a0, 0x3
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003AFC0 EndFourthMoveAsBoardsFly
# WHAT IT DOES: Moves right as the boards fly, and waits for the third
#   rider.
# HOW: x rises while the animation runs; a mark appears in its second
#   frame. At step 0x16 the next routine.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthMoveAsBoardsFly, "ax", @progbits
.globl EndFourthMoveAsBoardsFly
EndFourthMoveAsBoardsFly:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    bne $v0, $zero, 1f
     lui $at, 0x4                         # 0x00048000
    lw $t6, 0x18($s0)
    ori $at, $at, 0x8000
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    addu $a1, $t6, $at
    sw $a1, 0x18($s0)
    jal FigurePlace
     li $a0, 0x3
    lhu $t8, 0x2A($s0)
    li $at, 0x2
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0xFFFF
    bne $t0, $at, 1f
     sh $t9, 0x2A($s0)
    li $a0, -0x14
    li $a1, -0x40
    li $a2, 0x3
    jal EndBurstMake
     li $a3, 0x1
1:
    lui $t1, %hi(ending_step)
    lhu $t1, %lo(ending_step)($t1)
    li $at, 0x16
    bne $t1, $at, 2f
     move $a0, $s0
    lui $a1, %hi(EndFourthBeforeRepeat)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthBeforeRepeat)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x36
2:
    jal FigureShow
     li $a0, 0x3
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003B074 EndFourthStandAtMark
# WHAT IT DOES: Stands at its mark until the boards fly.
# HOW: The animation is started again every 16 frames after its end; at
#   step 0x15 the next routine.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthStandAtMark, "ax", @progbits
.globl EndFourthStandAtMark
EndFourthStandAtMark:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    sw $v0, 0x20($sp)
    jal FigureShow
     li $a0, 0x3
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    li $at, 0x15
    bne $t6, $at, 1f
     move $a0, $s0
    lui $a1, %hi(EndFourthMoveAsBoardsFly)
    sh $zero, 0x2A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthMoveAsBoardsFly)
    li $t7, 0x400
    sh $t7, 0x26($s0)
    lh $a2, 0x26($s0)
    lh $a1, 0x24($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x3
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x28
    b 3f
     lw $ra, 0x1C($sp)
1:
    lw $t8, 0x20($sp)
    li $at, 0x1
    bne $t8, $at, 3f
     lw $ra, 0x1C($sp)
    lhu $t9, 0x2A($s0)
    li $at, 0x10
    addiu $t0, $t9, 0x1
    andi $t1, $t0, 0xFFFF
    bne $t1, $at, 2f
     sh $t0, 0x2A($s0)
    sh $zero, 0x2A($s0)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x27
2:
    lw $ra, 0x1C($sp)
3:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8003B134 EndFourthFirstEntry
# WHAT IT DOES: Comes in from the right, its board gliding beside it, and
#   lets the scene go on.
# HOW: x falls to its mark; the animation is started again every 16 frames
#   after its end.
# Entry: the rider. Exit: the scene step 0x14.
.section .text.EndFourthFirstEntry, "ax", @progbits
.globl EndFourthFirstEntry
EndFourthFirstEntry:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    jal FigurePlayOnce
     li $a0, 0x3
    lw $t6, 0x18($s0)
    lui $at, 0xFFFB                      # 0xFFFB8000
    ori $at, $at, 0x8000
    addu $t7, $t6, $at
    lui $at, 0xE0                        # 0x00E00001
    ori $at, $at, 0x1
    slt $at, $t7, $at
    beq $at, $zero, 1f
     sw $t7, 0x18($s0)
    lui $t9, 0xE0                        # 0x00E00000
    lui $a1, %hi(EndFourthStandAtMark)
    sw $t9, 0x18($s0)
    addiu $a1, $a1, %lo(EndFourthStandAtMark)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t0, 0x14
    lui $at, %hi(ending_step)
    b 2f
     sh $t0, %lo(ending_step)($at)
1:
    li $at, 0x1
    bne $v0, $at, 2f
     nop
    lhu $t1, 0x2A($s0)
    li $at, 0x10
    addiu $t2, $t1, 0x1
    andi $t3, $t2, 0xFFFF
    bne $t3, $at, 2f
     sh $t2, 0x2A($s0)
    sh $zero, 0x2A($s0)
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x27
2:
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    jal FigureShow
     li $a0, 0x3
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003B1F8 EndFourthWaitFirstEntry
# WHAT IT DOES: Waits out of sight to come in, and makes its board.
# HOW: At step 0x13 the board is put a little ahead of the rider.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthWaitFirstEntry, "ax", @progbits
.globl EndFourthWaitFirstEntry
EndFourthWaitFirstEntry:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x20
    li $at, 0x13
    sw $ra, 0x1C($sp)
    bne $t6, $at, 1f
     sw $a0, 0x20($sp)
    lui $a1, %hi(EndFourthFirstEntry)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFourthFirstEntry)
    lw $v0, 0x20($sp)
    lui $at, 0x4                         # 0x00048000
    lw $a0, 0x18($v0)
    lhu $t7, 0x30($v0)
    lhu $a3, 0x2E($v0)
    ori $at, $at, 0x8000
    li $t8, 0x2
    sw $t8, 0x14($sp)
    lui $a1, 0x48                        # 0x00480000
    lui $a2, 0xFFF7                      # 0xFFF70000
    addu $a0, $a0, $at
    jal EndBoardMake
     sw $t7, 0x10($sp)
1:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8003B264 EndFourthInit
# WHAT IT DOES: Starts the fourth rider of the ending.
# HOW: Stands it far to the right, loads character 3 into its slot and
#   starts its animation.
# Entry: the rider. Exit: nothing.
.section .text.EndFourthInit, "ax", @progbits
.globl EndFourthInit
EndFourthInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    lui $t6, 0x3B4                       # 0x03B48000
    ori $t6, $t6, 0x8000
    li $t7, 0x3
    move $s0, $a0
    sw $t6, 0x18($a0)
    sw $zero, 0x1C($a0)
    sw $zero, 0x20($a0)
    sh $zero, 0x24($a0)
    sh $zero, 0x26($a0)
    sh $zero, 0x28($a0)
    sh $zero, 0x2A($a0)
    sh $zero, 0x2C($a0)
    sh $zero, 0x2E($a0)
    sh $t7, 0x30($a0)
    li $a0, 0x3
    jal FigureInit
     li $a1, 0x3
    li $a0, 0x3
    jal FigureStartMotion
     li $a1, 0x27
    lw $a1, 0x18($s0)
    lw $a2, 0x1C($s0)
    lw $a3, 0x20($s0)
    jal FigurePlace
     li $a0, 0x3
    lh $a1, 0x24($s0)
    lh $a2, 0x26($s0)
    lh $a3, 0x28($s0)
    jal FigureTurn
     li $a0, 0x3
    lui $a1, %hi(EndFourthWaitFirstEntry)
    addiu $a1, $a1, %lo(EndFourthWaitFirstEntry)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
