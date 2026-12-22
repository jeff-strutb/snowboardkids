# The things that hop across the slope of one course and push riders over. They
# come one after another on four ways, some with high hops, some with low
# and quick ones.

.set noreorder
.set noat
.set nomacro

# @routine 870BB2B0 RollerDraw
# WHAT IT DOES: Draws a roller in the four views.
# HOW: Its place is the ground's with the hop on top.
# Entry: the roller. Exit: nothing.
.section .text.RollerDraw, "ax", @progbits
.globl RollerDraw
RollerDraw:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lhu $a1, 0x54($s1)
    jal TurnY
     addu $s0, $zero, $zero
    addiu $a0, $s1, 0x14
    addiu $a1, $s1, 0x3C
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x18($s1)
    lw $v1, 0x48($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x18($s1)
    addu $a0, $s0, $zero
1:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 1b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 870BB320 RollerHitRiders
# WHAT IT DOES: Lets a roller knock over the riders it touches.
# HOW: Tries a ball of radius 0x1C0000 whose middle is as high. The place of the hit is meant to lie half way between the two, but all three parts are reckoned from the ball's x.
# Entry: the roller. Exit: nothing.
.section .text.RollerHitRiders, "ax", @progbits
.globl RollerHitRiders
RollerHitRiders:
    addiu $sp, $sp, -0x50
    sw $s0, 0x38($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s2, 0x40($sp)
    jal SceneMemory
     sw $s1, 0x3C($sp)
    addiu $a0, $sp, 0x10
    addiu $a1, $s0, 0x3C
    li $a2, 0xC
    jal memcpy
     addu $s3, $v0, $zero
    lw $v0, 0x14($sp)
    lw $a0, 0x48($s0)
    lui $v1, 0x1C                        # 0x001C0000
    addu $v0, $v0, $v1
    addu $v0, $v0, $a0
    sw $v0, 0x14($sp)
    lbu $v0, 0x5E($s3)
    blez $v0, 3f
     addu $s2, $zero, $zero
    addu $s1, $zero, $zero
1:
    lw $v0, 0x10($s3)
    addiu $a0, $sp, 0x10
    lui $a1, 0x1C                        # 0x001C0000
    addu $s0, $v0, $s1
    jal TouchPushByBall
     addu $a2, $s0, $zero
    beq $v0, $zero, 2f
     nop
    lw $v0, 0x434($s0)
    lw $v1, 0xAD4($s0)
    lw $a1, 0x10($sp)
    addu $v0, $v0, $v1
    subu $v0, $v0, $a1
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    addu $v0, $v0, $a1
    sw $v0, 0x20($sp)
    lw $v0, 0x438($s0)
    lw $v1, 0xAD8($s0)
    lw $a0, 0x14($sp)
    addu $v0, $v0, $v1
    subu $v0, $v0, $a1
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    addu $v0, $v0, $a0
    sw $v0, 0x24($sp)
    lw $v0, 0x43C($s0)
    lw $v1, 0xADC($s0)
    lw $a0, 0x18($sp)
    addu $v0, $v0, $v1
    subu $v0, $v0, $a1
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    addu $v0, $v0, $a0
    sw $v0, 0x28($sp)
    lw $a0, 0x10($s3)
    addiu $a1, $sp, 0x20
    jal HitAskHardPush
     addu $a0, $a0, $s1
2:
    lbu $v0, 0x5E($s3)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0xBE8
3:
    lw $ra, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 870BB454 RollerSetUp
# WHAT IT DOES: Sets up a roller at the start of its way.
# HOW: Seven of ten hop high, the others low and fast.
# Entry: the roller, its way set. Exit: nothing.
.section .text.RollerSetUp, "ax", @progbits
.globl RollerSetUp
RollerSetUp:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    jal CourseThirdRecord
     lbu $a0, 0x5C($s0)
    addiu $v0, $v0, 0x90
    sw $v0, 0x20($s1)
    jal CourseLoadPlainFile
     lbu $a0, 0x5C($s0)
    sw $v0, 0x24($s1)
    jal CourseLoadThirdFile
     lbu $a0, 0x5C($s0)
    lh $v1, 0x50($s1)
    sw $v0, 0x28($s1)
    li $v0, 0x1
    sw $zero, 0x2C($s1)
    sh $v0, 0x52($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(roller_ways)
    addu $at, $at, $v0
    lw $v0, %lo(roller_ways)($at)
    lh $v1, 0x50($s1)
    sh $v0, 0x56($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(roller_ways+0x4)
    addu $at, $at, $v0
    lw $v0, %lo(roller_ways+0x4)($at)
    lhu $a1, 0x56($s1)
    lh $v1, 0x50($s1)
    sw $v0, 0x3C($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(roller_ways+0x8)
    addu $at, $at, $v0
    lw $v0, %lo(roller_ways+0x8)($at)
    addiu $a0, $s0, 0x30
    addiu $a2, $s1, 0x3C
    jal GroundFloorHeight
     sw $v0, 0x44($s1)
    lw $a2, 0x3C($s1)
    lh $v1, 0x50($s1)
    lw $a3, 0x44($s1)
    sw $v0, 0x40($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $a0, %hi(roller_ways+0xC)
    addu $a0, $a0, $v0
    lw $a0, %lo(roller_ways+0xC)($a0)
    lui $a1, %hi(roller_ways+0x10)
    addu $a1, $a1, $v0
    jal DirectionBetween
     lw $a1, %lo(roller_ways+0x10)($a1)
    lui $a0, %hi(RollerEnd)
    addiu $a0, $a0, %lo(RollerEnd)
    sh $v0, 0x54($s1)
    sw $zero, 0x48($s1)
    jal TaskSetEnd
     sw $zero, 0x4C($s1)
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    sltiu $v0, $v0, 0xB3
    beq $v0, $zero, 1f
     lui $v0, 0x4                         # 0x00040000
    lui $a0, %hi(RollerRunHigh)
    addiu $a0, $a0, %lo(RollerRunHigh)
    j 2f
     sw $zero, 0x48($s1)
1:
    lui $v0, 0x1                         # 0x00018000
    ori $v0, $v0, 0x8000
    lui $a0, %hi(RollerRunLow)
    addiu $a0, $a0, %lo(RollerRunLow)
    sw $zero, 0x48($s1)
2:
    jal TaskSetStep
     sw $v0, 0x4C($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 870BB5BC RollerRunHigh
# WHAT IT DOES: Rolls a roller with high hops across the course.
# HOW: Turns at most 0x80 a frame to the end of its way, steps along the way it looks, and follows the ground with a hop on top that starts anew when it is down. It ends within 16 units of the end on x and on z; the distance on z is stored in the step's y by mistake, so z is judged by the step's own z, which is always small.
# Entry: the task. Exit: nothing.
.section .text.RollerRunHigh, "ax", @progbits
.globl RollerRunHigh
RollerRunHigh:
    addiu $sp, $sp, -0x30
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s1, $v0, $zero
    lbu $v0, 0x76($s1)
    bne $v0, $zero, 6f
     nop
    lh $v1, 0x52($s2)
    lh $a0, 0x50($s2)
    lw $a2, 0x3C($s2)
    lw $a3, 0x44($s2)
    sll $v1, $v1, 3
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v1, $v1, $v0
    lui $a0, %hi(roller_ways+0x4)
    addu $a0, $a0, $v1
    lw $a0, %lo(roller_ways+0x4)($a0)
    lui $a1, %hi(roller_ways+0x8)
    addu $a1, $a1, $v1
    jal DirectionBetween
     lw $a1, %lo(roller_ways+0x8)($a1)
    lhu $a1, 0x54($s2)
    subu $v0, $v0, $a1
    andi $a0, $v0, 0x1FFF
    slti $v0, $a0, 0x1001
    bne $v0, $zero, 1f
     addu $v1, $a0, $zero
    ori $v1, $a0, 0xE000
1:
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x81
    beql $v0, $zero, 2f
     li $v1, 0x80
2:
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x80
    bnel $v0, $zero, 3f
     li $v1, -0x80
3:
    lui $a0, %hi(roller_step_high)
    addiu $a0, $a0, %lo(roller_step_high)
    addu $v0, $a1, $v1
    sll $a1, $v0, 16
    sra $a1, $a1, 16
    addiu $a2, $sp, 0x10
    jal PointTurnY
     sh $v0, 0x54($s2)
    lhu $a1, 0x56($s2)
    lw $v0, 0x3C($s2)
    lw $v1, 0x10($sp)
    addiu $s1, $s1, 0x30
    addu $a0, $s1, $zero
    addu $v0, $v0, $v1
    sw $v0, 0x3C($s2)
    lw $v0, 0x44($s2)
    lw $v1, 0x18($sp)
    addiu $s0, $s2, 0x3C
    addu $a2, $s0, $zero
    addu $v0, $v0, $v1
    jal GroundCellFind
     sw $v0, 0x44($s2)
    addu $a0, $s1, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    jal GroundFloorHeight
     sh $v0, 0x56($s2)
    lw $v1, 0x48($s2)
    lw $a0, 0x4C($s2)
    sw $v0, 0x40($s2)
    lw $v0, 0x4C($s2)
    addu $v1, $v1, $a0
    sw $v1, 0x48($s2)
    lw $a0, 0x48($s2)
    li $v1, -0x8000
    addu $v0, $v0, $v1
    bne $a0, $zero, 4f
     sw $v0, 0x4C($s2)
    lui $v0, 0x4                         # 0x00040000
    sw $v0, 0x4C($s2)
4:
    lh $v1, 0x52($s2)
    lh $a0, 0x50($s2)
    sll $v1, $v1, 3
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v1, $v1, $v0
    lui $a0, %hi(roller_ways+0x4)
    addu $a0, $a0, $v1
    lw $a0, %lo(roller_ways+0x4)($a0)
    lw $v0, 0x3C($s2)
    lui $a2, 0xF                         # 0x000FFFFF
    ori $a2, $a2, 0xFFFF
    subu $a0, $a0, $v0
    sw $a0, 0x10($sp)
    lh $v1, 0x52($s2)
    lh $a1, 0x50($s2)
    addu $a0, $a0, $a2
    sll $v1, $v1, 3
    sll $v0, $a1, 2
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    addu $v1, $v1, $v0
    lui $v0, %hi(roller_ways+0x8)
    addu $v0, $v0, $v1
    lw $v0, %lo(roller_ways+0x8)($v0)
    lw $v1, 0x44($s2)
    lui $a1, 0x1F                        # 0x001FFFFE
    ori $a1, $a1, 0xFFFE
    sltu $a0, $a1, $a0
    subu $v0, $v0, $v1
    bne $a0, $zero, 5f
     sw $v0, 0x14($sp)
    lw $v0, 0x18($sp)
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 5f
     nop
    jal TaskEnd
     nop
5:
    jal RollerHitRiders
     addu $a0, $s2, $zero
6:
    jal RollerDraw
     addu $a0, $s2, $zero
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 870BB7D4 RollerRunLow
# WHAT IT DOES: Rolls a roller with low hops, twice as fast, across the course.
# HOW: Turns at most 0x80 a frame to the end of its way, steps along the way it looks, and follows the ground with a hop on top that starts anew when it is down. It ends within 16 units of the end on x and on z; the distance on z is stored in the step's y by mistake, so z is judged by the step's own z, which is always small.
# Entry: the task. Exit: nothing.
.section .text.RollerRunLow, "ax", @progbits
.globl RollerRunLow
RollerRunLow:
    addiu $sp, $sp, -0x30
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s1, $v0, $zero
    lbu $v0, 0x76($s1)
    bne $v0, $zero, 6f
     nop
    lh $v1, 0x52($s2)
    lh $a0, 0x50($s2)
    lw $a2, 0x3C($s2)
    lw $a3, 0x44($s2)
    sll $v1, $v1, 3
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v1, $v1, $v0
    lui $a0, %hi(roller_ways+0x4)
    addu $a0, $a0, $v1
    lw $a0, %lo(roller_ways+0x4)($a0)
    lui $a1, %hi(roller_ways+0x8)
    addu $a1, $a1, $v1
    jal DirectionBetween
     lw $a1, %lo(roller_ways+0x8)($a1)
    lhu $a1, 0x54($s2)
    subu $v0, $v0, $a1
    andi $a0, $v0, 0x1FFF
    slti $v0, $a0, 0x1001
    bne $v0, $zero, 1f
     addu $v1, $a0, $zero
    ori $v1, $a0, 0xE000
1:
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x81
    beql $v0, $zero, 2f
     li $v1, 0x80
2:
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x80
    bnel $v0, $zero, 3f
     li $v1, -0x80
3:
    lui $a0, %hi(roller_step_low)
    addiu $a0, $a0, %lo(roller_step_low)
    addu $v0, $a1, $v1
    sll $a1, $v0, 16
    sra $a1, $a1, 16
    addiu $a2, $sp, 0x10
    jal PointTurnY
     sh $v0, 0x54($s2)
    lhu $a1, 0x56($s2)
    lw $v0, 0x3C($s2)
    lw $v1, 0x10($sp)
    addiu $s1, $s1, 0x30
    addu $a0, $s1, $zero
    addu $v0, $v0, $v1
    sw $v0, 0x3C($s2)
    lw $v0, 0x44($s2)
    lw $v1, 0x18($sp)
    addiu $s0, $s2, 0x3C
    addu $a2, $s0, $zero
    addu $v0, $v0, $v1
    jal GroundCellFind
     sw $v0, 0x44($s2)
    addu $a0, $s1, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    jal GroundFloorHeight
     sh $v0, 0x56($s2)
    lw $v1, 0x48($s2)
    lw $a0, 0x4C($s2)
    sw $v0, 0x40($s2)
    lw $v0, 0x4C($s2)
    addu $v1, $v1, $a0
    sw $v1, 0x48($s2)
    lw $a0, 0x48($s2)
    li $v1, -0x8000
    addu $v0, $v0, $v1
    bne $a0, $zero, 4f
     sw $v0, 0x4C($s2)
    lui $v0, 0x1                         # 0x00018000
    ori $v0, $v0, 0x8000
    sw $v0, 0x4C($s2)
4:
    lh $v1, 0x52($s2)
    lh $a0, 0x50($s2)
    sll $v1, $v1, 3
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v1, $v1, $v0
    lui $a0, %hi(roller_ways+0x4)
    addu $a0, $a0, $v1
    lw $a0, %lo(roller_ways+0x4)($a0)
    lw $v0, 0x3C($s2)
    lui $a2, 0xF                         # 0x000FFFFF
    ori $a2, $a2, 0xFFFF
    subu $a0, $a0, $v0
    sw $a0, 0x10($sp)
    lh $v1, 0x52($s2)
    lh $a1, 0x50($s2)
    addu $a0, $a0, $a2
    sll $v1, $v1, 3
    sll $v0, $a1, 2
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    addu $v1, $v1, $v0
    lui $v0, %hi(roller_ways+0x8)
    addu $v0, $v0, $v1
    lw $v0, %lo(roller_ways+0x8)($v0)
    lw $v1, 0x44($s2)
    lui $a1, 0x1F                        # 0x001FFFFE
    ori $a1, $a1, 0xFFFE
    sltu $a0, $a1, $a0
    subu $v0, $v0, $v1
    bne $a0, $zero, 5f
     sw $v0, 0x14($sp)
    lw $v0, 0x18($sp)
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 5f
     nop
    jal TaskEnd
     nop
5:
    jal RollerHitRiders
     addu $a0, $s2, $zero
6:
    jal RollerDraw
     addu $a0, $s2, $zero
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 870BB9F0 RollerEnd
# WHAT IT DOES: Ends a roller.
# HOW: Gives the model's two files back.
# Entry: the task. Exit: nothing.
.section .text.RollerEnd, "ax", @progbits
.globl RollerEnd
RollerEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    sw $v0, 0x28($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 870BBA28 RollerMakerSetUp
# WHAT IT DOES: Sets up the task that sends the rollers.
# HOW: The first comes on the first way after 20 frames.
# Entry: the task. Exit: nothing.
.section .text.RollerMakerSetUp, "ax", @progbits
.globl RollerMakerSetUp
RollerMakerSetUp:
    addiu $sp, $sp, -0x18
    li $v0, 0x14
    sw $ra, 0x10($sp)
    sh $zero, 0x0($a0)
    sh $v0, 0x2($a0)
    lui $a0, %hi(RollerMakerRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(RollerMakerRun)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 870BBA54 RollerMakerRun
# WHAT IT DOES: Sends the rollers, one after another.
# HOW: The four ways take turns, 20 to 35 frames apart.
# Entry: the task. Exit: nothing.
.section .text.RollerMakerRun, "ax", @progbits
.globl RollerMakerRun
RollerMakerRun:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 5f
     nop
    lh $v0, 0x2($s0)
    bne $v0, $zero, 3f
     addu $v1, $v0, $zero
    lui $a0, %hi(RollerSetUp)
    addiu $a0, $a0, %lo(RollerSetUp)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x32
    addu $v1, $v0, $zero
    beq $v1, $zero, 1f
     nop
    lhu $v0, 0x0($s0)
    sh $v0, 0x50($v1)
1:
    lhu $v0, 0x0($s0)
    li $v1, 0x4
    addiu $v0, $v0, 0x1
    sh $v0, 0x0($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    beql $v0, $v1, 2f
     sh $zero, 0x0($s0)
2:
    jal RandomNext
     nop
    andi $v0, $v0, 0xF
    j 4f
     addiu $v0, $v0, 0x14
3:
    addiu $v0, $v1, -0x1
4:
    sh $v0, 0x2($s0)
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
