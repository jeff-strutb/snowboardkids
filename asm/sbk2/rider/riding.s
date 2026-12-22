# Riding: down the course on the snow, through the air, along a wall, and the
# wait for the start signal.

.set noreorder
.set noat
.set nomacro

# @routine 820B12C0 RideRun
# WHAT IT DOES: Runs a rider that rides.
# HOW: Each part of riding has its routine.
# Entry: the rider. Exit: true when the new part is to run in this frame too.
.section .text.RideRun, "ax", @progbits
.globl RideRun
RideRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0xBBE($a0)
    sll $v0, $v0, 2
    lui $at, %hi(ride_parts)
    addu $at, $at, $v0
    lw $v0, %lo(ride_parts)($at)
    jalr $v0
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B12F0 RideWaitAtStart
# WHAT IT DOES: Lets a rider wait at the start.
# HOW: Counts from the frame B is pressed; when the signal comes, at least nine frames later earns a flying start.
#   The demo modes do not listen. Until then the rider only stands on the ground.
# Entry: the rider. Exit: true when it is off.
.section .text.RideWaitAtStart, "ax", @progbits
.globl RideWaitAtStart
RideWaitAtStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $v1, $v0, $zero
    lbu $v0, 0x79($v1)
    bne $v0, $zero, 2f
     nop
    lbu $v0, 0xBBF($s0)
    beq $v0, $zero, 1f
     sw $zero, 0xAAC($s0)
    lw $v0, 0xB8C($s0)
    slti $v0, $v0, 0x9
    beq $v0, $zero, 1f
     nop
    jal ItemGiveFastHelper
     addu $a0, $s0, $zero
1:
    jal RiderRideOn
     addu $a0, $s0, $zero
    j 5f
     li $v0, 0x1
2:
    lbu $v0, 0x7A($v1)
    sltiu $v0, $v0, 0xA
    beq $v0, $zero, 4f
     nop
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 3f
     nop
    lhu $v0, 0xB7E($s0)
    andi $v0, $v0, 0x4000
    beq $v0, $zero, 4f
     nop
    lbu $v0, 0xBBF($s0)
    sw $zero, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    j 4f
     sb $v0, 0xBBF($s0)
3:
    lw $v0, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    sw $v0, 0xB8C($s0)
4:
    lw $v0, 0x450($s0)
    lw $v1, 0xAB8($s0)
    addu $a0, $s0, $zero
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    subu $v0, $v0, $v1
    jal RiderMove
     sw $v0, 0x450($s0)
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
    addu $v0, $zero, $zero
5:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B13D4 RideAlongWall
# WHAT IT DOES: Takes a rider along a wall it has run into.
# HOW: Until the wall is left. After four frames it cries out. The body turns to the wall and the speed keeps only what goes along it.
# Entry: the rider. Exit: true when it is off the wall.
.section .text.RideAlongWall, "ax", @progbits
.globl RideAlongWall
RideAlongWall:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s0, 0x20($sp)
    lw $v0, 0xB84($s1)
    lui $v1, 0x2                         # 0x00020000
    and $v0, $v0, $v1
    bne $v0, $zero, 1f
     nop
    jal RiderRideOn
     nop
    j 10f
     li $v0, 0x1
1:
    lbu $v0, 0xBBF($s1)
    bne $v0, $zero, 3f
     addiu $v0, $v0, 0x1
    lw $v1, 0x450($s1)
    blez $v1, 2f
     sb $v0, 0xBBF($s1)
    sw $zero, 0x450($s1)
2:
    sw $zero, 0xB8C($s1)
3:
    lw $v1, 0xB8C($s1)
    slti $v0, $v1, 0x4
    bne $v0, $zero, 4f
     addiu $v0, $v1, 0x1
    li $v0, 0x4
    bne $v1, $v0, 5f
     nop
    jal VoiceWhenFreeFourth
     addu $a0, $s1, $zero
    lw $v0, 0xB8C($s1)
    addiu $v0, $v0, 0x1
4:
    sw $v0, 0xB8C($s1)
5:
    lw $v0, 0xB84($s1)
    sh $zero, 0xA90($s1)
    sh $zero, 0xA92($s1)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 6f
     sw $zero, 0x9A4($s1)
    lhu $v0, 0xBB0($s1)
    lhu $v1, 0xBB2($s1)
    j 7f
     sh $v0, 0xA8E($s1)
6:
    lhu $v0, 0xBB0($s1)
    lhu $v1, 0xBB2($s1)
    subu $v0, $zero, $v0
    addiu $v1, $v1, 0x1000
    sh $v0, 0xA8E($s1)
7:
    sh $v1, 0xA94($s1)
    addiu $s0, $s1, 0x44C
    lhu $a1, 0xBB2($s1)
    addu $a0, $s0, $zero
    addiu $a2, $sp, 0x10
    subu $a1, $zero, $a1
    sll $a1, $a1, 16
    jal PointTurnY
     sra $a1, $a1, 16
    sw $zero, 0x10($sp)
    lh $a1, 0xBB2($s1)
    addiu $a0, $sp, 0x10
    jal PointTurnY
     addu $a2, $s0, $zero
    lw $v0, 0x450($s1)
    lw $v1, 0xAB8($s1)
    addu $a0, $s1, $zero
    subu $v0, $v0, $v1
    jal RiderMove
     sw $v0, 0x450($s1)
    lbu $v0, 0xBC0($s1)
    bne $v0, $zero, 8f
     addu $a0, $s1, $zero
    jal RiderMoveOnce
     li $a1, 0x21
    beq $v0, $zero, 9f
     addu $a0, $s1, $zero
    lbu $v0, 0xBC0($s1)
    addiu $v0, $v0, 0x1
    j 9f
     sb $v0, 0xBC0($s1)
8:
    jal RiderMoveRepeat
     li $a1, 0x22
    addu $a0, $s1, $zero
9:
    li $a1, 0x1
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
10:
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 820B1544 RideOnSnow
# WHAT IT DOES: Rides a rider down the snow for a frame.
# HOW: First what ends it: the goal, a wall, no ground, a jump (for a computer rider also one to get going again), the lift. The board
#   tilts after the stick, or for a computer rider after the way to its next point. Friction eats the speed. Fast enough, the tilt and the
#   speed give a circle, and the heading turns as far as the speed goes round it; slow, the stick turns the rider on the spot. The body sways after
#   the board and leans with the speed in curves, which picks how much of a leaning motion is shown.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.RideOnSnow, "ax", @progbits
.globl RideOnSnow
RideOnSnow:
    addiu $sp, $sp, -0x118
    sw $s2, 0xF8($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x114($sp)
    sw $fp, 0x110($sp)
    sw $s7, 0x10C($sp)
    sw $s6, 0x108($sp)
    sw $s5, 0x104($sp)
    sw $s4, 0x100($sp)
    sw $s3, 0xFC($sp)
    sw $s1, 0xF4($sp)
    jal SceneMemory
     sw $s0, 0xF0($sp)
    lw $v1, 0xB84($s2)
    addu $s0, $v0, $zero
    lui $v0, 0x8                         # 0x00080000
    and $v0, $v1, $v0
    beq $v0, $zero, 1f
     addu $a0, $s2, $zero
    j 8f
     li $a1, 0x7
1:
    lui $v0, 0x2                         # 0x00020000
    and $v0, $v1, $v0
    bne $v0, $zero, 8f
     li $a1, 0x6
    andi $v0, $v1, 0x1
    beq $v0, $zero, 2f
     li $a1, 0x1
    j 8f
     addu $a0, $s2, $zero
2:
    lw $v0, 0x44C($s2)
    mult $v0, $v0
    lw $v0, 0x450($s2)
    mfhi $a2
    mflo $a3
    nop
    nop
    mult $v0, $v0
    lw $v0, 0x454($s2)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t4
    mflo $t5
    sw $t4, 0xE8($sp)
    sw $t5, 0xEC($sp)
    addu $t5, $a3, $a1
    sltu $v0, $t5, $a1
    addu $t4, $a2, $a0
    addu $t4, $t4, $v0
    addu $a0, $t4, $zero
    addu $a1, $t5, $zero
    lw $t4, 0xE8($sp)
    lw $t5, 0xEC($sp)
    addu $a1, $a1, $t5
    sltu $v0, $a1, $t5
    addu $a0, $a0, $t4
    jal SquareRootLong
     addu $a0, $a0, $v0
    lbu $v1, 0xBDA($s2)
    beq $v1, $zero, 5f
     addu $fp, $v0, $zero
    jal ComputerChooseDeed
     addu $a0, $s2, $zero
    sb $v0, 0xBDC($s2)
    andi $v0, $v0, 0xFF
    bnel $v0, $zero, 7f
     addu $a0, $s2, $zero
    lui $v0, 0x5                         # 0x0005FFFF
    ori $v0, $v0, 0xFFFF
    slt $v0, $v0, $fp
    bne $v0, $zero, 3f
     nop
    lbu $v0, 0xBBB($s2)
    sltiu $v0, $v0, 0x10
    bne $v0, $zero, 4f
     nop
3:
    lbu $v1, 0x5C($s0)
    li $v0, 0x5
    bne $v1, $v0, 9f
     nop
    lhu $v0, 0xB94($s2)
    bne $v0, $zero, 9f
     li $v0, 0x11
    lbu $v1, 0xBBB($s2)
    bne $v1, $v0, 9f
     nop
4:
    jal GoalIsNear
     addu $a0, $s2, $zero
    bne $v0, $zero, 9f
     nop
    j 6f
     sb $zero, 0xBDC($s2)
5:
    lh $v0, 0xB7C($s2)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 9f
     nop
6:
    addu $a0, $s2, $zero
7:
    li $a1, 0x4
8:
    jal RiderSetPart
     nop
    j 56f
     li $v0, 0x1
9:
    jal GoalReachLap
     addu $a0, $s2, $zero
    beq $v0, $zero, 10f
     nop
    jal LiftTakeRider
     addu $a0, $s2, $zero
    j 56f
     li $v0, 0x1
10:
    lbu $v0, 0xBDA($s2)
    bne $v0, $zero, 12f
     nop
    lb $a0, 0xB7A($s2)
    subu $v1, $zero, $a0
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $v1
    sll $a1, $v0, 1
    li $v0, 0x7
    bne $a0, $v0, 11f
     addu $t1, $a1, $zero
    lb $v1, 0xB7B($s2)
    bgez $v1, 11f
     sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $t1, $a1, $v0
11:
    lb $v1, 0xB7A($s2)
    li $v0, -0x7
    bne $v1, $v0, 15f
     nop
    lb $v1, 0xB7B($s2)
    bgez $v1, 15f
     sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    j 15f
     subu $t1, $t1, $v0
12:
    jal ComputerAim
     addu $a0, $s2, $zero
    lw $a0, 0xA7C($s2)
    lw $a1, 0xA84($s2)
    lw $a2, 0x434($s2)
    jal DirectionBetween
     lw $a3, 0x43C($s2)
    lhu $v1, 0xA94($s2)
    subu $v0, $v0, $v1
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 13f
     addu $t1, $v1, $zero
    ori $t1, $v1, 0xE000
13:
    sll $v0, $t1, 16
    sra $v0, $v0, 17
    addu $t1, $v0, $zero
    slti $v0, $v0, 0x2BD
    beql $v0, $zero, 14f
     li $t1, 0x2BC
14:
    sll $v0, $t1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x2BC
    bnel $v0, $zero, 15f
     li $t1, -0x2BC
15:
    lhu $v0, 0xA90($s2)
    subu $v1, $t1, $v0
    addiu $v0, $v1, 0x7
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0xF
    beq $v0, $zero, 17f
     addu $t1, $v1, $zero
    sll $v0, $v1, 16
    bgtzl $v0, 16f
     li $t1, 0x1
16:
    sll $v0, $t1, 16
    bltzl $v0, 19f
     li $t1, -0x1
    j 20f
     addu $a0, $s2, $zero
17:
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    bltzl $v0, 18f
     addiu $v0, $v0, 0x7
18:
    srl $t1, $v0, 3
19:
    addu $a0, $s2, $zero
20:
    li $a1, 0x200
    lw $a3, 0xAB0($s2)
    lhu $v0, 0xA90($s2)
    lw $v1, 0x450($s2)
    lw $t0, 0xAB8($s2)
    li $a2, 0x200
    addu $v0, $v0, $t1
    subu $v1, $v1, $t0
    sh $v0, 0xA90($s2)
    jal BoardFriction
     sw $v1, 0x450($s2)
    sw $v0, 0xC4($sp)
    lui $v0, 0x1                         # 0x00010000
    slt $v0, $v0, $fp
    beq $v0, $zero, 37f
     nop
    lhu $v1, 0xA90($s2)
    lbu $a0, 0xAC0($s2)
    sll $v1, $v1, 16
    sra $v0, $v1, 16
    srl $v1, $v1, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    mult $v0, $a0
    mflo $v0
    lui $v1, 0x1062                      # 0x10624DD3
    ori $v1, $v1, 0x4DD3
    mult $v0, $v1
    sra $v0, $v0, 31
    mfhi $t5
    sra $v1, $t5, 3
    subu $t3, $v1, $v0
    beq $t3, $zero, 38f
     nop
    lw $a2, 0xC4($sp)
    bltzl $a2, 21f
     subu $a2, $zero, $a2
21:
    addiu $a3, $a2, 0x1FF
    sra $a2, $a3, 7
    beq $a2, $zero, 38f
     addu $v1, $a2, $zero
    lbu $a1, 0xAC1($s2)
    sra $v0, $a3, 31
    addu $a0, $zero, $zero
    multu $a1, $v1
    mfhi $t0
    mflo $t1
    nop
    nop
    mult $a1, $v0
    mflo $a2
    nop
    nop
    mult $v1, $a0
    mflo $a0
    addu $t0, $t0, $a2
    addu $t0, $t0, $a0
    multu $t1, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $v0
    mflo $t2
    nop
    nop
    mult $v1, $t0
    mflo $t0
    addu $a3, $t3, $zero
    sra $a2, $t3, 31
    addu $a0, $a0, $t2
    jal __divdi3
     addu $a0, $a0, $t0
    lbu $a0, 0x7A($s0)
    addu $a2, $v0, $zero
    addu $a3, $v1, $zero
    li $v0, 0xB
    beq $a0, $v0, 25f
     addu $s5, $a3, $zero
    bgtz $a2, 22f
     nop
    bne $a2, $zero, 23f
     slti $v0, $a2, -0x1
    lui $v0, 0x3FFF                      # 0x3FFFFFFF
    ori $v0, $v0, 0xFFFF
    sltu $v0, $v0, $a3
    beq $v0, $zero, 23f
     slti $v0, $a2, -0x1
22:
    li $a2, 0x0
    lui $a3, 0x3FFF                      # 0x3FFFFFFF
    ori $a3, $a3, 0xFFFF
    slti $v0, $a2, -0x1
23:
    bne $v0, $zero, 24f
     li $v0, -0x1
    bne $a2, $v0, 25f
     addu $s5, $a3, $zero
    lui $v0, 0xC000                      # 0xC0000001
    ori $v0, $v0, 0x1
    sltu $v0, $a3, $v0
    beq $v0, $zero, 26f
     lui $v1, 0xF                         # 0x000F0000
24:
    li $a2, -0x1
    lui $a3, 0xC000                      # 0xC0000001
    ori $a3, $a3, 0x1
    addu $s5, $a3, $zero
25:
    lui $v1, 0xF                         # 0x000FFFFE
26:
    ori $v1, $v1, 0xFFFE
    addiu $v0, $s5, -0x1
    sltu $v0, $v1, $v0
    beql $v0, $zero, 27f
     lui $s5, 0x10                        # 0x00100000
27:
    lui $v0, 0xF                         # 0x000FFFFF
    ori $v0, $v0, 0xFFFF
    addu $v0, $s5, $v0
    sltu $v0, $v1, $v0
    beql $v0, $zero, 28f
     lui $s5, 0xFFF0                      # 0xFFF00000
28:
    beq $s5, $zero, 38f
     nop
    lw $s3, 0xC4($sp)
    bgez $s3, 29f
     subu $s4, $zero, $s5
    subu $s3, $zero, $s3
29:
    nop
    mult $s4, $s4
    mfhi $s6
    mflo $s7
    nop
    nop
    mult $s3, $s3
    mfhi $t4
    mflo $t5
    sw $t4, 0xE8($sp)
    sw $t5, 0xEC($sp)
    addu $a1, $s7, $t5
    sltu $v0, $a1, $t5
    addu $a0, $s6, $t4
    jal SquareRootLong
     addu $a0, $a0, $v0
    blez $s5, 30f
     mult $s4, $s5
    addu $s1, $v0, $zero
    sra $s0, $v0, 31
    mfhi $a0
    mflo $a1
    addu $a2, $s0, $zero
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    mult $s3, $s5
    j 31f
     addu $s4, $v1, $zero
30:
    addu $s1, $v0, $zero
    sra $s0, $v0, 31
    addu $a0, $s6, $zero
    addu $a1, $s7, $zero
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    addu $a0, $s4, $zero
    mult $s3, $a0
    addu $s4, $v1, $zero
31:
    addu $a2, $s0, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    addu $s3, $v1, $zero
    blez $s3, 32f
     addu $s4, $s4, $s5
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s4, $zero
    jal DirectionBetween
     subu $a3, $zero, $s3
    j 33f
     subu $v0, $zero, $v0
32:
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s4, $zero
    jal DirectionBetween
     addu $a3, $s3, $zero
33:
    andi $t1, $v0, 0x1FFF
    andi $v1, $t1, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 34f
     addu $t1, $v1, $zero
    ori $t1, $v1, 0xE000
34:
    sll $v0, $t1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x101
    beql $v0, $zero, 35f
     li $t1, 0x100
35:
    sll $v0, $t1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x100
    bnel $v0, $zero, 36f
     li $t1, -0x100
36:
    lhu $v0, 0xA94($s2)
    addu $v0, $v0, $t1
    j 38f
     sh $v0, 0xA94($s2)
37:
    lb $v0, 0xB7A($s2)
    lhu $v1, 0xA94($s2)
    sll $v0, $v0, 2
    subu $v1, $v1, $v0
    sh $v1, 0xA94($s2)
38:
    lh $a0, 0xA90($s2)
    jal Sine
     li $s0, 0x60
    nop
    mult $v0, $s0
    mflo $t4
    sw $t4, 0x10($sp)
    jal Cosine
     lh $a0, 0xA90($s2)
    mult $v0, $s0
    mflo $t5
    sw $t5, 0x18($sp)
    lw $v0, 0xB84($s2)
    andi $v0, $v0, 0x2
    bne $v0, $zero, 39f
     nop
    lw $v0, 0x10($sp)
    subu $v0, $zero, $v0
    sw $v0, 0x10($sp)
39:
    lw $v0, 0x10($sp)
    lw $v1, 0x9A4($s2)
    subu $v0, $v0, $v1
    sw $v0, 0x10($sp)
    slti $v0, $v0, 0x6001
    bne $v0, $zero, 40f
     li $v0, 0x6000
    sw $v0, 0x10($sp)
40:
    lw $v0, 0x10($sp)
    slti $v0, $v0, -0x6000
    beq $v0, $zero, 41f
     li $v0, -0x6000
    sw $v0, 0x10($sp)
41:
    lw $v0, 0x9A4($s2)
    lw $v1, 0x10($sp)
    lw $a1, 0xC4($sp)
    addu $a0, $s2, $zero
    addu $v0, $v0, $v1
    jal RideMustTurnRound
     sw $v0, 0x9A4($s2)
    beq $v0, $zero, 42f
     addu $a0, $s2, $zero
    jal RiderSetPart
     li $a1, 0x2
42:
    jal RiderMoveBoosted
     addu $a0, $s2, $zero
    lui $v0, 0x8                         # 0x00080000
    slt $v0, $v0, $fp
    bnel $v0, $zero, 43f
     lui $fp, 0x8                         # 0x00080000
43:
    lw $v0, 0xB84($s2)
    andi $v0, $v0, 0x2
    bnel $v0, $zero, 44f
     subu $fp, $zero, $fp
44:
    lh $v0, 0xA90($s2)
    subu $v0, $zero, $v0
    mult $fp, $v0
    mflo $v0
    lui $v1, 0x5D9F                      # 0x5D9F7391
    ori $v1, $v1, 0x7391
    mult $v0, $v1
    sra $v0, $v0, 31
    mfhi $t4
    sra $v1, $t4, 7
    subu $fp, $v1, $v0
    sra $fp, $fp, 9
    slti $v0, $fp, 0x401
    beql $v0, $zero, 45f
     li $fp, 0x400
45:
    slti $v0, $fp, -0x400
    bnel $v0, $zero, 46f
     li $fp, -0x400
46:
    lh $v0, 0xA92($s2)
    subu $fp, $fp, $v0
    addu $v1, $v0, $zero
    slti $v0, $fp, 0x51
    beql $v0, $zero, 47f
     li $fp, 0x50
47:
    slti $v0, $fp, -0x50
    bnel $v0, $zero, 48f
     li $fp, -0x50
48:
    addu $v0, $v1, $fp
    sh $v0, 0xA92($s2)
    addiu $v0, $v0, 0x7
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0xF
    bnel $v0, $zero, 49f
     sh $zero, 0xA92($s2)
49:
    lh $v0, 0xA92($s2)
    bne $v0, $zero, 50f
     addu $v1, $v0, $zero
    addu $a0, $s2, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
    j 55f
     nop
50:
    blez $v0, 52f
     slti $v0, $v0, 0x401
    beql $v0, $zero, 51f
     li $v1, 0x400
51:
    addu $a0, $s2, $zero
    j 54f
     li $a1, 0x2
52:
    subu $v0, $zero, $v1
    addu $v1, $v0, $zero
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x401
    beql $v0, $zero, 53f
     li $v1, 0x400
53:
    addu $a0, $s2, $zero
    li $a1, 0x1
54:
    sll $v0, $v1, 16
    sra $a2, $v0, 16
    srl $v0, $v0, 31
    addu $a2, $a2, $v0
    jal RiderMovePart
     sra $a2, $a2, 1
55:
    jal ItemUseUpdate
     addu $a0, $s2, $zero
    addu $v0, $zero, $zero
56:
    lw $ra, 0x114($sp)
    lw $fp, 0x110($sp)
    lw $s7, 0x10C($sp)
    lw $s6, 0x108($sp)
    lw $s5, 0x104($sp)
    lw $s4, 0x100($sp)
    lw $s3, 0xFC($sp)
    lw $s2, 0xF8($sp)
    lw $s1, 0xF4($sp)
    lw $s0, 0xF0($sp)
    jr $ra
     addiu $sp, $sp, 0x118

# @routine 820B1DA0 RideInAir
# WHAT IT DOES: Takes a rider through the air when it has not jumped.
# HOW: A pressed direction of the trick buttons turns it into a jump with tricks. On the ground again, more than ten frames in the
#   air make a landing. The heading still turns a little; the way on loses one part in 128 a frame, and the body straightens out after ten frames.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.RideInAir, "ax", @progbits
.globl RideInAir
RideInAir:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    lhu $v0, 0xB7C($s0)
    andi $v0, $v0, 0xF
    beq $v0, $zero, 1f
     nop
    jal RiderSetPart
     li $a1, 0x4
    li $v0, 0x5
    sb $v0, 0xBBF($s0)
    jal TrickClear
     addu $a0, $s0, $zero
    j 16f
     li $v0, 0x1
1:
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 4f
     nop
    lbu $v0, 0xBC0($s0)
    sltiu $v0, $v0, 0xB
    bne $v0, $zero, 2f
     addu $a0, $s0, $zero
    j 3f
     li $a1, 0x3
2:
    addu $a1, $zero, $zero
3:
    jal RiderSetPart
     nop
    j 16f
     li $v0, 0x1
4:
    lbu $v1, 0xBC0($s0)
    sltiu $v0, $v1, 0x64
    beq $v0, $zero, 5f
     addiu $v0, $v1, 0x1
    sb $v0, 0xBC0($s0)
5:
    lbu $v0, 0xBDA($s0)
    beq $v0, $zero, 9f
     nop
    jal ComputerAim
     addu $a0, $s0, $zero
    lw $a0, 0xA7C($s0)
    lw $a1, 0xA84($s0)
    lw $a2, 0x434($s0)
    jal DirectionBetween
     lw $a3, 0x43C($s0)
    lh $v1, 0xA94($s0)
    sll $v0, $v0, 16
    sra $a3, $v0, 16
    subu $v0, $a3, $v1
    andi $a3, $v0, 0x1FFF
    slti $v0, $a3, 0x1001
    beql $v0, $zero, 6f
     addiu $a3, $a3, -0x2000
6:
    slti $v0, $a3, 0x41
    beql $v0, $zero, 7f
     li $a3, 0x40
7:
    slti $v0, $a3, -0x40
    bnel $v0, $zero, 8f
     li $a3, -0x40
8:
    addu $v0, $v1, $a3
    j 10f
     sh $v0, 0xA94($s0)
9:
    lb $v0, 0xB7A($s0)
    lhu $v1, 0xA94($s0)
    sll $v0, $v0, 2
    subu $v1, $v1, $v0
    sh $v1, 0xA94($s0)
10:
    lw $v0, 0x450($s0)
    lw $a0, 0xAB8($s0)
    lw $v1, 0x44C($s0)
    subu $v0, $v0, $a0
    lw $a0, 0x454($s0)
    sw $v0, 0x450($s0)
    sra $v0, $v1, 7
    subu $v1, $v1, $v0
    sw $v1, 0x44C($s0)
    lbu $v1, 0xBC0($s0)
    sra $v0, $a0, 7
    subu $a0, $a0, $v0
    sltiu $v1, $v1, 0xB
    bne $v1, $zero, 11f
     sw $a0, 0x454($s0)
    jal BodyStraightenInAir
     addu $a0, $s0, $zero
11:
    jal RiderMoveBoosted
     addu $a0, $s0, $zero
    lh $a3, 0xA92($s0)
    bltz $a3, 13f
     slti $v0, $a3, 0x401
    beql $v0, $zero, 12f
     li $a3, 0x400
12:
    addu $a0, $s0, $zero
    j 15f
     li $a1, 0x2
13:
    subu $a3, $zero, $a3
    slti $v0, $a3, 0x401
    beql $v0, $zero, 14f
     li $a3, 0x400
14:
    addu $a0, $s0, $zero
    li $a1, 0x1
15:
    srl $a2, $a3, 31
    addu $a2, $a3, $a2
    jal RiderMovePart
     sra $a2, $a2, 1
    jal ItemUseUpdate
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
16:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B1F60 RideMustTurnRound
# WHAT IT DOES: Tells whether a rider is to turn round on its board.
# HOW: When it slides fast enough toward the end of the board that is not ahead. Not for computer riders, nor
#   at the very start of the course, nor just after another turn.
# Entry: the rider, its speed along the board. Exit: 1 or 0.
.section .text.RideMustTurnRound, "ax", @progbits
.globl RideMustTurnRound
RideMustTurnRound:
    lbu $v0, 0xBDA($a0)
    bne $v0, $zero, 2f
     addu $v0, $zero, $zero
    lh $v0, 0xB98($a0)
    beq $v0, $zero, 2f
     addu $v0, $zero, $zero
    lbu $v0, 0xBC2($a0)
    bne $v0, $zero, 2f
     addu $v0, $zero, $zero
    ori $v0, $zero, 0x8000
    slt $v0, $v0, $a1
    beq $v0, $zero, 1f
     slti $v0, $a1, -0x8000
    lw $v0, 0xB84($a0)
    andi $v0, $v0, 0x2
    bne $v0, $zero, 2f
     li $v0, 0x1
    slti $v0, $a1, -0x8000
1:
    beq $v0, $zero, 2f
     addu $v0, $zero, $zero
    lw $v0, 0xB84($a0)
    andi $v0, $v0, 0x2
    bne $v0, $zero, 2f
     addu $v0, $zero, $zero
    li $v0, 0x1
2:
    jr $ra
     nop
