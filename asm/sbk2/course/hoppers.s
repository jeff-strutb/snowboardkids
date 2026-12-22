# Six things on course 2 that hop to and fro between two places and
# push riders away.

.set noreorder
.set noat
.set nomacro

# @routine 900BB2B0 HopperDraw
# WHAT IT DOES: Draws a hopper.
# HOW: Puts the model over its place on the ground by the height of its hop.
# Entry: the hopper. Exit: nothing.
.section .text.HopperDraw, "ax", @progbits
.globl HopperDraw
HopperDraw:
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

# @routine 900BB320 HopperPushRiders
# WHAT IT DOES: Pushes riders away from a hopper.
# HOW: A rider who touches it within 0xC0000 is thrown from the point halfway between them. The original's mistake:
#   x of the hopper is taken off in all three directions, so height and z of that point are far off.
# Entry: the hopper. Exit: nothing.
.section .text.HopperPushRiders, "ax", @progbits
.globl HopperPushRiders
HopperPushRiders:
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
    lui $v1, 0xC                         # 0x000C0000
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
    lui $a1, 0xC                         # 0x000C0000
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

# @routine 900BB454 HopperStart
# WHAT IT DOES: Starts a hopper at the first end of its route.
# HOW: The routes are in a table; it faces the second end and rests for a time of chance.
# Entry: the task, its number filled in. Exit: nothing.
.section .text.HopperStart, "ax", @progbits
.globl HopperStart
HopperStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $s1, $v0, $zero
    jal CourseThirdRecord
     lbu $a0, 0x5C($s1)
    addiu $v0, $v0, 0x90
    sw $v0, 0x20($s0)
    jal CourseLoadPlainFile
     lbu $a0, 0x5C($s1)
    sw $v0, 0x24($s0)
    jal CourseLoadThirdFile
     lbu $a0, 0x5C($s1)
    lh $v1, 0x50($s0)
    sw $v0, 0x28($s0)
    li $v0, 0x1
    sw $zero, 0x2C($s0)
    sh $v0, 0x52($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(hopper_routes)
    addu $at, $at, $v0
    lw $v0, %lo(hopper_routes)($at)
    lh $v1, 0x50($s0)
    sh $v0, 0x56($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(hopper_routes+0x4)
    addu $at, $at, $v0
    lw $v0, %lo(hopper_routes+0x4)($at)
    lhu $a1, 0x56($s0)
    lh $v1, 0x50($s0)
    sw $v0, 0x3C($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(hopper_routes+0x8)
    addu $at, $at, $v0
    lw $v0, %lo(hopper_routes+0x8)($at)
    addiu $a0, $s1, 0x30
    addiu $a2, $s0, 0x3C
    jal GroundFloorHeight
     sw $v0, 0x44($s0)
    lw $a2, 0x3C($s0)
    lh $v1, 0x50($s0)
    lw $a3, 0x44($s0)
    sw $v0, 0x40($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $a0, %hi(hopper_routes+0xC)
    addu $a0, $a0, $v0
    lw $a0, %lo(hopper_routes+0xC)($a0)
    lui $a1, %hi(hopper_routes+0x10)
    addu $a1, $a1, $v0
    jal DirectionBetween
     lw $a1, %lo(hopper_routes+0x10)($a1)
    sh $v0, 0x54($s0)
    sw $zero, 0x48($s0)
    jal RandomNext
     sw $zero, 0x4C($s0)
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 1
    lui $a0, %hi(HopperEnd)
    addiu $a0, $a0, %lo(HopperEnd)
    addiu $v0, $v0, 0xA
    jal TaskSetEnd
     sh $v0, 0x58($s0)
    lui $a0, %hi(HopperRest)
    jal TaskRunStep
     addiu $a0, $a0, %lo(HopperRest)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 900BB598 HopperRest
# WHAT IT DOES: A hopper rests, then chooses how it goes on.
# HOW: By chance three high hops or six low ones.
# Entry: the task. Exit: nothing.
.section .text.HopperRest, "ax", @progbits
.globl HopperRest
HopperRest:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lh $v1, 0x58($s0)
    bne $v1, $zero, 3f
     addu $s1, $v0, $zero
    jal RandomNext
     nop
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1f
     lui $v0, 0x3                         # 0x00030000
    lui $a0, %hi(HopperHopHigh)
    addiu $a0, $a0, %lo(HopperHopHigh)
    sw $v0, 0x4C($s0)
    j 2f
     li $v0, 0x3
1:
    lui $a0, %hi(HopperHopLow)
    addiu $a0, $a0, %lo(HopperHopLow)
    lui $v0, 0x2                         # 0x00020000
    sw $v0, 0x4C($s0)
    li $v0, 0x6
2:
    sw $zero, 0x48($s0)
    jal TaskSetStep
     sh $v0, 0x5A($s0)
3:
    lbu $v0, 0x76($s1)
    bne $v0, $zero, 4f
     addu $a0, $s0, $zero
    lhu $v0, 0x58($s0)
    addiu $v0, $v0, -0x1
    jal HopperPushRiders
     sh $v0, 0x58($s0)
4:
    jal HopperDraw
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 900BB63C HopperHopHigh
# WHAT IT DOES: A hopper goes high hops of its three towards the end it makes for.
# HOW: Turns by at most 0x80 a frame. A hop starts at 0x30000 upward and loses 0x8000 a frame; after the last it
#   rests for a time of chance. Near the end it makes for the other one. The original's mistake: the way left along z
#   is put in y and what is tested as z is still the step of this frame, so only x counts.
# Entry: the task. Exit: nothing.
.section .text.HopperHopHigh, "ax", @progbits
.globl HopperHopHigh
HopperHopHigh:
    addiu $sp, $sp, -0x30
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s1, $v0, $zero
    lbu $v0, 0x76($s1)
    bne $v0, $zero, 7f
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
    lui $a0, %hi(hopper_routes+0x4)
    addu $a0, $a0, $v1
    lw $a0, %lo(hopper_routes+0x4)($a0)
    lui $a1, %hi(hopper_routes+0x8)
    addu $a1, $a1, $v1
    jal DirectionBetween
     lw $a1, %lo(hopper_routes+0x8)($a1)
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
    lui $a0, %hi(hopper_step_high)
    addiu $a0, $a0, %lo(hopper_step_high)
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
    bne $a0, $zero, 5f
     sw $v0, 0x4C($s2)
    lhu $v0, 0x5A($s2)
    addiu $v0, $v0, -0x1
    sh $v0, 0x5A($s2)
    sll $v0, $v0, 16
    bne $v0, $zero, 4f
     lui $v0, 0x3                         # 0x00030000
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 1
    addiu $v0, $v0, 0xA
    lui $a0, %hi(HopperRest)
    addiu $a0, $a0, %lo(HopperRest)
    jal TaskSetStep
     sh $v0, 0x58($s2)
    j 5f
     nop
4:
    sw $v0, 0x4C($s2)
5:
    lh $v1, 0x52($s2)
    lh $a0, 0x50($s2)
    sll $v1, $v1, 3
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v1, $v1, $v0
    lui $a0, %hi(hopper_routes+0x4)
    addu $a0, $a0, $v1
    lw $a0, %lo(hopper_routes+0x4)($a0)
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
    lui $v0, %hi(hopper_routes+0x8)
    addu $v0, $v0, $v1
    lw $v0, %lo(hopper_routes+0x8)($v0)
    lw $v1, 0x44($s2)
    lui $a1, 0x1F                        # 0x001FFFFE
    ori $a1, $a1, 0xFFFE
    sltu $a0, $a1, $a0
    subu $v0, $v0, $v1
    bne $a0, $zero, 6f
     sw $v0, 0x14($sp)
    lw $v0, 0x18($sp)
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 6f
     nop
    lhu $v0, 0x52($s2)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x1
    sh $v0, 0x52($s2)
6:
    jal HopperPushRiders
     addu $a0, $s2, $zero
7:
    jal HopperDraw
     addu $a0, $s2, $zero
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 900BB89C HopperHopLow
# WHAT IT DOES: A hopper goes low hops of its six towards the end it makes for.
# HOW: Turns by at most 0x80 a frame. A hop starts at 0x20000 upward and loses 0x8000 a frame; after the last it
#   rests for a time of chance. Near the end it makes for the other one. The original's mistake: the way left along z
#   is put in y and what is tested as z is still the step of this frame, so only x counts.
# Entry: the task. Exit: nothing.
.section .text.HopperHopLow, "ax", @progbits
.globl HopperHopLow
HopperHopLow:
    addiu $sp, $sp, -0x30
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s1, $v0, $zero
    lbu $v0, 0x76($s1)
    bne $v0, $zero, 7f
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
    lui $a0, %hi(hopper_routes+0x4)
    addu $a0, $a0, $v1
    lw $a0, %lo(hopper_routes+0x4)($a0)
    lui $a1, %hi(hopper_routes+0x8)
    addu $a1, $a1, $v1
    jal DirectionBetween
     lw $a1, %lo(hopper_routes+0x8)($a1)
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
    lui $a0, %hi(hopper_step_low)
    addiu $a0, $a0, %lo(hopper_step_low)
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
    bne $a0, $zero, 5f
     sw $v0, 0x4C($s2)
    lhu $v0, 0x5A($s2)
    addiu $v0, $v0, -0x1
    sh $v0, 0x5A($s2)
    sll $v0, $v0, 16
    bne $v0, $zero, 4f
     lui $v0, 0x2                         # 0x00020000
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 1
    addiu $v0, $v0, 0xA
    lui $a0, %hi(HopperRest)
    addiu $a0, $a0, %lo(HopperRest)
    jal TaskSetStep
     sh $v0, 0x58($s2)
    j 5f
     nop
4:
    sw $v0, 0x4C($s2)
5:
    lh $v1, 0x52($s2)
    lh $a0, 0x50($s2)
    sll $v1, $v1, 3
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v1, $v1, $v0
    lui $a0, %hi(hopper_routes+0x4)
    addu $a0, $a0, $v1
    lw $a0, %lo(hopper_routes+0x4)($a0)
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
    lui $v0, %hi(hopper_routes+0x8)
    addu $v0, $v0, $v1
    lw $v0, %lo(hopper_routes+0x8)($v0)
    lw $v1, 0x44($s2)
    lui $a1, 0x1F                        # 0x001FFFFE
    ori $a1, $a1, 0xFFFE
    sltu $a0, $a1, $a0
    subu $v0, $v0, $v1
    bne $a0, $zero, 6f
     sw $v0, 0x14($sp)
    lw $v0, 0x18($sp)
    addu $v0, $v0, $a2
    sltu $v0, $a1, $v0
    bne $v0, $zero, 6f
     nop
    lhu $v0, 0x52($s2)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x1
    sh $v0, 0x52($s2)
6:
    jal HopperPushRiders
     addu $a0, $s2, $zero
7:
    jal HopperDraw
     addu $a0, $s2, $zero
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 900BBAFC HopperEnd
# WHAT IT DOES: Gives back the memory of a hopper.
# HOW: Frees the shapes and the pictures.
# Entry: the task. Exit: nothing.
.section .text.HopperEnd, "ax", @progbits
.globl HopperEnd
HopperEnd:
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

# @routine 900BBB34 HoppersMake
# WHAT IT DOES: Makes the six hoppers.
# HOW: Each is told its number.
# Entry: nothing. Exit: nothing.
.section .text.HoppersMake, "ax", @progbits
.globl HoppersMake
HoppersMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $zero, $zero
    sw $ra, 0x14($sp)
1:
    lui $a0, %hi(HopperStart)
    addiu $a0, $a0, %lo(HopperStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x32
    bnel $v0, $zero, 2f
     sh $s0, 0x50($v0)
2:
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x6
    bne $v0, $zero, 1b
     nop
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
