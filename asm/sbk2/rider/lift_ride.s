# The end of a lap: how a rider leaves the slope by the lift and comes back at
# the top. Each routine is one step of it. The usual lift is five steps; two
# courses have a way up of their own, one where something carries the rider and
# one where he is spun up into the air. Every step gives 0 back.

.set noreorder
.set noat
.set nomacro

# @routine 820B6890 LiftRideGoToLift
# WHAT IT DOES: Takes a rider who has come to the end of the course to the place where the lift fetches him, and makes the lift.
# HOW: The place is a point beside the course's end, turned as the ground there runs. He goes half the way that is left in each frame, at
#   most RUSH_MOST; rider_state_part counts a hop, the landing and the turning round, in which he leans by how far he still has to turn. When he stands
#   there and looks the right way the task of the lift is made, or on two courses what stands for it, and he goes on to its steps.
# Entry: the rider. Exit: 0; rider_state_step the next step, state_wait how long it lasts.
.section .text.LiftRideGoToLift, "ax", @progbits
.globl LiftRideGoToLift
LiftRideGoToLift:
    addiu $sp, $sp, -0x88
    sw $s2, 0x68($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x80($sp)
    sw $s7, 0x7C($sp)
    sw $s6, 0x78($sp)
    sw $s5, 0x74($sp)
    sw $s4, 0x70($sp)
    sw $s3, 0x6C($sp)
    sw $s1, 0x64($sp)
    jal SceneMemory
     sw $s0, 0x60($sp)
    addu $s5, $v0, $zero
    jal CourseFactsFind
     lbu $a0, 0x5C($s5)
    addiu $a0, $s5, 0x30
    addiu $s1, $sp, 0x30
    addu $a1, $s1, $zero
    jal GroundChainEnd
     addu $s0, $v0, $zero
    lhu $v1, 0x8($s0)
    addiu $a0, $sp, 0x10
    addu $v1, $v1, $v0
    addiu $s3, $v1, 0x800
    andi $a1, $s3, 0xFFFF
    jal TurnY
     addu $s7, $v1, $zero
    lw $v0, 0x0($s0)
    lw $v1, 0x34($sp)
    lui $a0, %hi(lift_waiting_place)
    addiu $a0, $a0, %lo(lift_waiting_place)
    sw $v0, 0x24($sp)
    sw $v1, 0x28($sp)
    lw $v0, 0x4($s0)
    addiu $a1, $sp, 0x10
    addu $a2, $s1, $zero
    jal PointThroughXform
     sw $v0, 0x2C($sp)
    lbu $v0, 0xBC0($s2)
    bne $v0, $zero, 1f
     lui $v1, 0x3                         # 0x00030000
    lw $v0, 0x450($s2)
    addu $v0, $v0, $v1
    sw $v0, 0x450($s2)
1:
    lw $v0, 0x450($s2)
    lw $v1, 0x434($s2)
    addiu $v0, $v0, -0x6000
    sw $v0, 0x450($s2)
    lw $v0, 0x30($sp)
    lui $s4, 0x4                         # 0x00048000
    subu $v0, $v0, $v1
    sw $v0, 0x44C($s2)
    lw $a1, 0x38($sp)
    lw $v0, 0x43C($s2)
    lw $a0, 0x44C($s2)
    ori $s4, $s4, 0x8000
    subu $a1, $a1, $v0
    jal LengthFlat
     sw $a1, 0x454($s2)
    addu $s6, $v0, $zero
    slt $v0, $s4, $s6
    beq $v0, $zero, 2f
     addu $s1, $s6, $zero
    lw $v0, 0x44C($s2)
    mult $v0, $s4
    sra $s0, $s6, 31
    addu $a2, $s0, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    lw $a0, 0x454($s2)
    mult $a0, $s4
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $v1, 0x44C($s2)
    j 3f
     sw $v1, 0x454($s2)
2:
    lw $v0, 0x44C($s2)
    lw $a0, 0x454($s2)
    sra $v1, $v0, 1
    subu $v0, $v0, $v1
    sw $v0, 0x44C($s2)
    sra $v0, $a0, 1
    subu $a0, $a0, $v0
    sw $a0, 0x454($s2)
3:
    jal RiderMove
     addu $a0, $s2, $zero
    lbu $a0, 0xBC0($s2)
    li $v0, 0x1
    andi $v1, $a0, 0xFF
    beq $v1, $v0, 6f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 4f
     li $v0, 0x2
    beq $v1, $zero, 5f
     addu $a0, $s2, $zero
    j 26f
     addu $v0, $zero, $zero
4:
    beq $v1, $v0, 8f
     li $v0, 0x3
    beq $v1, $v0, 10f
     addu $v0, $zero, $zero
    j 26f
     nop
5:
    jal RiderMoveOnce
     li $a1, 0x4
    lbu $v0, 0xBC0($s2)
    addu $a0, $s2, $zero
    addiu $v0, $v0, 0x1
    jal BodyStraighten
     sb $v0, 0xBC0($a0)
    j 26f
     addu $v0, $zero, $zero
6:
    lw $v0, 0xB84($s2)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 7f
     addiu $v0, $a0, 0x1
    addu $a0, $s2, $zero
    jal RiderMoveOnce
     li $a1, 0x4
    j 9f
     nop
7:
    sb $v0, 0xBC0($s2)
    addiu $a0, $s2, 0x434
    jal SoundAt
     li $a1, 0x25
8:
    addu $a0, $s2, $zero
    jal RiderMoveOnce
     li $a1, 0x5
    beq $v0, $zero, 9f
     nop
    lbu $v0, 0xBC0($s2)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBC0($s2)
9:
    jal BodyStraighten
     addu $a0, $s2, $zero
    j 26f
     addu $v0, $zero, $zero
10:
    lhu $a0, 0xA94($s2)
    subu $v0, $s3, $a0
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 11f
     addu $s3, $v1, $zero
    ori $s3, $v1, 0xE000
11:
    sll $v0, $s3, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x91
    beql $v0, $zero, 12f
     li $s3, 0x90
12:
    sll $v0, $s3, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x90
    bnel $v0, $zero, 13f
     li $s3, -0x90
13:
    addu $v0, $a0, $s3
    sh $v0, 0xA94($s2)
    subu $v0, $v0, $s7
    addiu $v0, $v0, 0x1000
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 14f
     addu $s3, $v1, $zero
    ori $s3, $v1, 0xE000
14:
    sll $v0, $s3, 16
    sra $v0, $v0, 16
    bgez $v0, 15f
     slti $v0, $v0, 0x401
    subu $v0, $zero, $s3
    addu $s3, $v0, $zero
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x401
    beq $v0, $zero, 16f
     nop
    j 17f
     sh $s3, 0xA92($s2)
15:
    beq $v0, $zero, 16f
     subu $v0, $zero, $s3
    j 17f
     sh $v0, 0xA92($s2)
16:
    jal BodyStraightenInAir
     addu $a0, $s2, $zero
17:
    lh $v0, 0xA92($s2)
    bltz $v0, 19f
     addu $v1, $v0, $zero
    slti $v0, $v0, 0x401
    beql $v0, $zero, 18f
     li $v1, 0x400
18:
    addu $a0, $s2, $zero
    j 21f
     li $a1, 0x2
19:
    subu $v0, $zero, $v1
    addu $v1, $v0, $zero
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x401
    beql $v0, $zero, 20f
     li $v1, 0x400
20:
    addu $a0, $s2, $zero
    li $a1, 0x1
21:
    sll $v0, $v1, 16
    sra $a2, $v0, 16
    srl $v0, $v0, 31
    addu $a2, $a2, $v0
    jal RiderMovePart
     sra $a2, $a2, 1
    slti $v0, $s6, 0x1000
    beq $v0, $zero, 26f
     addu $v0, $zero, $zero
    lh $v0, 0xA92($s2)
    bne $v0, $zero, 26f
     addu $v0, $zero, $zero
    lbu $v1, 0x5C($s5)
    li $v0, 0x1
    beq $v1, $v0, 22f
     li $v0, 0x8
    beq $v1, $v0, 24f
     addu $a1, $zero, $zero
    lui $a0, %hi(LiftSeatLoad)
    addiu $a0, $a0, %lo(LiftSeatLoad)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    beq $v0, $zero, 26f
     addu $v0, $zero, $zero
    lw $v0, 0x30($sp)
    sw $v0, 0x434($s2)
    lbu $v0, 0xBBF($s2)
    lw $v1, 0x38($sp)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s2)
    li $v0, 0x2F
    sw $v0, 0xB8C($s2)
    j 23f
     sw $v1, 0x43C($s2)
22:
    jal LiftFlyerMake
     addu $a0, $s2, $zero
    beq $v0, $zero, 26f
     addu $v0, $zero, $zero
    lw $v0, 0x30($sp)
    lbu $v1, 0xBCE($s2)
    sw $v0, 0x434($s2)
    lw $a0, 0x38($sp)
    li $v0, 0x8
    sb $v0, 0xBBF($s2)
    li $v0, 0xE
    andi $v1, $v1, 0xF1
    sw $v0, 0xB8C($s2)
    sb $v1, 0xBCE($s2)
    sw $a0, 0x43C($s2)
23:
    lbu $v0, 0x63($s5)
    andi $v0, $v0, 0x2
    j 25f
     sb $v0, 0x63($s5)
24:
    lbu $v0, 0x80($s5)
    addiu $v0, $v0, 0x1
    sb $v0, 0x80($s5)
    lw $v0, 0x30($sp)
    lbu $v1, 0xBCE($s2)
    sw $v0, 0x434($s2)
    lw $a0, 0x38($sp)
    li $v0, 0xF
    sb $v0, 0xBBF($s2)
    li $v0, 0xA
    andi $v1, $v1, 0xF1
    sw $v0, 0xB8C($s2)
    sb $v1, 0xBCE($s2)
    sw $a0, 0x43C($s2)
25:
    addu $v0, $zero, $zero
26:
    lw $ra, 0x80($sp)
    lw $s7, 0x7C($sp)
    lw $s6, 0x78($sp)
    lw $s5, 0x74($sp)
    lw $s4, 0x70($sp)
    lw $s3, 0x6C($sp)
    lw $s2, 0x68($sp)
    lw $s1, 0x64($sp)
    lw $s0, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 820B6D14 LiftRideGetOn
# WHAT IT DOES: The rider waits for the lift, and in the last frames gets on.
# HOW: Counts state_wait down; below 0x12 he moves with the lift and throws up no snow.
# Entry: the rider. Exit: 0; the next step when the time is over.
.section .text.LiftRideGetOn, "ax", @progbits
.globl LiftRideGetOn
LiftRideGetOn:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $a0, 0x5C($v0)
    jal CourseFactsFind
     nop
    jal BodyStraighten
     addu $a0, $s0, $zero
    lw $v0, 0xB8C($s0)
    beq $v0, $zero, 1f
     addiu $v0, $v0, -0x1
    j 2f
     sw $v0, 0xB8C($s0)
1:
    lbu $v0, 0xBBF($s0)
    li $v1, 0xB4
    sw $v1, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
2:
    lw $v0, 0xB8C($s0)
    slti $v0, $v0, 0x12
    beq $v0, $zero, 3f
     addiu $a1, $s0, 0x970
    lw $v0, 0xB84($s0)
    lui $a0, %hi(lift_dark_way)
    addiu $a0, $a0, %lo(lift_dark_way)
    addiu $a2, $s0, 0x44C
    ori $v0, $v0, 0x2000
    jal PointTurn
     sw $v0, 0xB84($s0)
3:
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0xD
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B6DB8 LiftRideGoUp
# WHAT IT DOES: The lift takes the rider up from the end of the course.
# HOW: Moves him the way he looks; 0x11 frames before the end his picture begins to go dark.
# Entry: the rider. Exit: 0; the next step when the time is over.
.section .text.LiftRideGoUp, "ax", @progbits
.globl LiftRideGoUp
LiftRideGoUp:
    addiu $sp, $sp, -0x48
    sw $s0, 0x40($sp)
    sw $ra, 0x44($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $a0, 0x5C($v0)
    jal CourseFactsFind
     nop
    jal BodyStraighten
     addu $a0, $s0, $zero
    lui $a0, %hi(lift_up_way)
    addiu $a0, $a0, %lo(lift_up_way)
    addiu $a1, $s0, 0x970
    jal PointTurn
     addiu $a2, $s0, 0x44C
    jal RiderMove
     addu $a0, $s0, $zero
    lw $v1, 0xB8C($s0)
    beq $v1, $zero, 1f
     addiu $v1, $v1, -0x1
    li $v0, 0x11
    bne $v1, $v0, 2f
     sw $v1, 0xB8C($s0)
    lbu $a0, 0xBB8($s0)
    li $a1, 0xFF
    jal ViewFadeById
     li $a2, 0x10
    j 3f
     addu $a0, $s0, $zero
1:
    lbu $v0, 0xBBF($s0)
    sb $zero, 0xBC0($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
2:
    addu $a0, $s0, $zero
3:
    jal RiderMoveOnce
     li $a1, 0xD
    addu $v0, $zero, $zero
    lw $ra, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 820B6E5C LiftRideComeOut
# WHAT IT DOES: The rider comes out at the top of the course and a new lap begins for him.
# HOW: The first time he is turned about and put behind the top, the lap is counted, his picture comes back, and a player is told when it is
#   the last lap. Then the lift goes on with him.
# Entry: the rider. Exit: 0; the next step when the time is over.
.section .text.LiftRideComeOut, "ax", @progbits
.globl LiftRideComeOut
LiftRideComeOut:
    addiu $sp, $sp, -0x58
    sw $s1, 0x44($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s2, 0x48($sp)
    jal SceneMemory
     sw $s0, 0x40($sp)
    addu $s3, $v0, $zero
    jal CourseFactsFind
     lbu $a0, 0x5C($s3)
    lbu $v1, 0xBC0($s1)
    bne $v1, $zero, 1f
     addu $s2, $v0, $zero
    lbu $v1, 0xBC0($s1)
    lbu $a2, 0xBC5($s1)
    addiu $s0, $s1, 0x970
    li $v0, 0x1000
    sh $v0, 0xA94($s1)
    lw $v0, 0xB84($s1)
    addu $a0, $s0, $zero
    li $a1, 0x1000
    sh $zero, 0xB9C($s1)
    sh $zero, 0xB94($s1)
    addiu $v1, $v1, 0x1
    addiu $a2, $a2, 0x1
    ori $v0, $v0, 0x200
    sw $v0, 0xB84($s1)
    sb $v1, 0xBC0($s1)
    jal TurnY
     sb $a2, 0xBC5($s1)
    lui $a0, %hi(lift_exit_place)
    addiu $a0, $a0, %lo(lift_exit_place)
    addu $a1, $s0, $zero
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v0, 0xC($s2)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x434($s1)
    lw $v0, 0x10($s2)
    lw $v1, 0x14($sp)
    addiu $a0, $s1, 0x440
    addu $v0, $v0, $v1
    sw $v0, 0x438($s1)
    lw $v0, 0x14($s2)
    lw $v1, 0x18($sp)
    addiu $a1, $s1, 0x434
    li $a2, 0xC
    addu $v0, $v0, $v1
    jal memcpy
     sw $v0, 0x43C($s1)
    lbu $a0, 0xBB8($s1)
    addu $a1, $zero, $zero
    li $a2, 0x10
    li $v0, 0x1
    sb $v0, 0xBC3($s1)
    li $v0, 0x32
    jal ViewFadeById
     sw $v0, 0xB8C($s1)
    lbu $v0, 0xBC7($s1)
    bne $v0, $zero, 1f
     nop
    lbu $v1, 0xBC5($s1)
    lbu $v0, 0x74($s3)
    bne $v1, $v0, 1f
     nop
    jal SlidingBannerMake
     lbu $a0, 0xBB8($s1)
1:
    jal BodyStraighten
     addu $a0, $s1, $zero
    lui $a0, %hi(lift_up_way)
    addiu $a0, $a0, %lo(lift_up_way)
    addiu $a1, $s1, 0x970
    jal PointTurn
     addiu $a2, $s1, 0x44C
    jal RiderMove
     addu $a0, $s1, $zero
    lw $v0, 0xB8C($s1)
    beq $v0, $zero, 2f
     addiu $v0, $v0, -0x1
    j 3f
     sw $v0, 0xB8C($s1)
2:
    lbu $v0, 0xBBF($s1)
    li $v1, 0x2C
    sw $v1, 0xB8C($s1)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s1)
3:
    addu $a0, $s1, $zero
    jal RiderMoveOnce
     li $a1, 0xD
    addu $v0, $zero, $zero
    lw $ra, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 820B6FE8 LiftRideGetOff
# WHAT IT DOES: The rider leaves the lift and rides again.
# HOW: Goes on for state_wait frames, then takes back what the lift had set and lets him go.
# Entry: the rider. Exit: 0.
.section .text.LiftRideGetOff, "ax", @progbits
.globl LiftRideGetOff
LiftRideGetOff:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $a0, 0x5C($v0)
    jal CourseFactsFind
     nop
    lui $a0, %hi(lift_dark_way)
    addiu $a0, $a0, %lo(lift_dark_way)
    addiu $a1, $s0, 0x970
    jal PointTurn
     addiu $a2, $s0, 0x44C
    jal RiderMove
     addu $a0, $s0, $zero
    jal BodyStraighten
     addu $a0, $s0, $zero
    lw $v0, 0xB8C($s0)
    beq $v0, $zero, 1f
     addiu $v0, $v0, -0x1
    j 2f
     sw $v0, 0xB8C($s0)
1:
    lw $v0, 0xB84($s0)
    addu $a0, $s0, $zero
    li $v1, -0x2381
    and $v0, $v0, $v1
    jal RiderRideOn
     sw $v0, 0xB84($s0)
2:
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0xD
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B7078 LiftRideCarrierCrouch
# WHAT IT DOES: The rider crouches before he jumps to the one who will carry him.
# HOW: Stands still for state_wait frames, then notes where he jumps from and how fast.
# Entry: the rider. Exit: 0; the next step, the place at 0x470, the climb state_speed.
.section .text.LiftRideCarrierCrouch, "ax", @progbits
.globl LiftRideCarrierCrouch
LiftRideCarrierCrouch:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x450($s0)
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addiu $v0, $v0, -0x6000
    jal RiderMove
     sw $v0, 0x450($s0)
    jal BodyStraighten
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x3
    lw $v0, 0xB8C($s0)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 1f
     sw $v0, 0xB8C($s0)
    lbu $v0, 0xBBF($s0)
    addiu $a0, $s0, 0x470
    addiu $a1, $s0, 0x434
    li $a2, 0xC
    sb $zero, 0xBC0($s0)
    addiu $v0, $v0, 0x1
    jal memcpy
     sb $v0, 0xBBF($s0)
    lui $v0, 0x3                         # 0x00030000
    sw $zero, 0x480($s0)
    sw $v0, 0x468($s0)
    sw $zero, 0xB8C($s0)
1:
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B7108 LiftRideCarrierJump
# WHAT IT DOES: The rider jumps on to the one who carries him.
# HOW: In 0x10 frames his height goes over from his own to that of the place carrier_x, more in each frame, and the jump is laid on top.
# Entry: the rider. Exit: 0; the next step when he is there.
.section .text.LiftRideCarrierJump, "ax", @progbits
.globl LiftRideCarrierJump
LiftRideCarrierJump:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0xB48($s0)
    lw $a1, 0x474($s0)
    lw $v1, 0xB8C($s0)
    subu $v0, $v0, $a1
    mult $v0, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 1f
     addiu $v0, $v0, 0xF
1:
    lw $v1, 0x480($s0)
    lw $a0, 0x468($s0)
    sra $v0, $v0, 4
    addu $v0, $v0, $a1
    sw $v0, 0x474($s0)
    lw $a1, 0x474($s0)
    lw $v0, 0xB8C($s0)
    addu $v1, $v1, $a0
    sw $v1, 0x480($s0)
    lw $v1, 0x468($s0)
    lw $a2, 0x480($s0)
    addu $a0, $s0, $zero
    addiu $v0, $v0, 0x1
    sw $v0, 0xB8C($s0)
    addiu $v1, $v1, -0x6000
    addu $a1, $a1, $a2
    sw $v1, 0x468($s0)
    jal BodyStraighten
     sw $a1, 0x438($s0)
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x4
    lw $v1, 0xB8C($s0)
    li $v0, 0x10
    bne $v1, $v0, 2f
     addu $v0, $zero, $zero
    lw $v0, 0xB84($s0)
    lbu $v1, 0xBBF($s0)
    addiu $a0, $s0, 0x434
    li $a1, 0x25
    sb $zero, 0xBC0($s0)
    addiu $v1, $v1, 0x1
    ori $v0, $v0, 0x2000
    sw $v0, 0xB84($s0)
    jal SoundAt
     sb $v1, 0xBBF($s0)
    addu $v0, $zero, $zero
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B71E4 LiftRideCarrierLand
# WHAT IT DOES: The rider lands on the one who carries him.
# HOW: Keeps to the place and the turn he is given until the landing has been shown.
# Entry: the rider. Exit: 0; the next step then.
.section .text.LiftRideCarrierLand, "ax", @progbits
.globl LiftRideCarrierLand
LiftRideCarrierLand:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $a0, 0xB4C($s0)
    lw $v0, 0xB44($s0)
    lw $v1, 0xB48($s0)
    lhu $a1, 0xB74($s0)
    sw $a0, 0x43C($s0)
    addu $a0, $s0, $zero
    sh $a1, 0xA8E($s0)
    li $a1, 0x5
    sw $v0, 0x434($s0)
    jal RiderMoveOnce
     sw $v1, 0x438($s0)
    beq $v0, $zero, 1f
     addu $v0, $zero, $zero
    lbu $v0, 0xBBF($s0)
    sb $zero, 0xBC0($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
    addu $v0, $zero, $zero
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B724C LiftRideCarrierGoUp
# WHAT IT DOES: The rider is carried to the top, where a new lap begins for him.
# HOW: The one who carries him says in shell_touched when the picture is to go dark and when they are at the top; then as LiftRideComeOut.
# Entry: the rider. Exit: 0; the next step at the top.
.section .text.LiftRideCarrierGoUp, "ax", @progbits
.globl LiftRideCarrierGoUp
LiftRideCarrierGoUp:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lw $v1, 0xB44($s0)
    lw $a0, 0xB48($s0)
    lw $a1, 0xB4C($s0)
    lbu $a3, 0xBCE($s0)
    lhu $a2, 0xB74($s0)
    addu $s1, $v0, $zero
    andi $v0, $a3, 0x8
    sw $v1, 0x434($s0)
    sw $a0, 0x438($s0)
    sw $a1, 0x43C($s0)
    beq $v0, $zero, 1f
     sh $a2, 0xA8E($s0)
    lbu $a0, 0xBB8($s0)
    li $a1, 0xFF
    li $a2, 0x10
    andi $v0, $a3, 0xF7
    jal ViewFadeById
     sb $v0, 0xBCE($s0)
1:
    lbu $v0, 0xBCE($s0)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 2f
     addiu $a0, $s0, 0x440
    li $v0, 0x1000
    sh $v0, 0xA94($s0)
    lbu $v0, 0xBBF($s0)
    lbu $a3, 0xBC5($s0)
    lw $v1, 0xB84($s0)
    addiu $a1, $s0, 0x434
    li $a2, 0xC
    sh $zero, 0xB9C($s0)
    sh $zero, 0xB94($s0)
    addiu $v0, $v0, 0x1
    addiu $a3, $a3, 0x1
    ori $v1, $v1, 0x200
    sb $v0, 0xBBF($s0)
    sw $v1, 0xB84($s0)
    jal memcpy
     sb $a3, 0xBC5($s0)
    lbu $a0, 0xBB8($s0)
    addu $a1, $zero, $zero
    li $a2, 0x10
    li $v0, 0x1
    jal ViewFadeById
     sb $v0, 0xBC3($s0)
    lbu $v0, 0xBC7($s0)
    bne $v0, $zero, 3f
     addu $a0, $s0, $zero
    lbu $v1, 0xBC5($s0)
    lbu $v0, 0x74($s1)
    bne $v1, $v0, 3f
     nop
    jal SlidingBannerMake
     lbu $a0, 0xBB8($s0)
2:
    addu $a0, $s0, $zero
3:
    jal RiderMoveOnce
     addu $a1, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B735C LiftRideCarrierGoOn
# WHAT IT DOES: The rider is carried on from the top until he is let go.
# HOW: Keeps to the place he is given and waits for the mark in shell_touched.
# Entry: the rider. Exit: 0; the next step then.
.section .text.LiftRideCarrierGoOn, "ax", @progbits
.globl LiftRideCarrierGoOn
LiftRideCarrierGoOn:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $a0, 0xB4C($s0)
    lw $v0, 0xB44($s0)
    lw $v1, 0xB48($s0)
    lhu $a1, 0xB74($s0)
    sw $a0, 0x43C($s0)
    addu $a0, $s0, $zero
    sh $a1, 0xA8E($s0)
    addu $a1, $zero, $zero
    sw $v0, 0x434($s0)
    jal RiderMoveOnce
     sw $v1, 0x438($s0)
    lbu $v0, 0xBCE($s0)
    andi $v0, $v0, 0x4
    beq $v0, $zero, 1f
     li $v1, 0x6
    lbu $v0, 0xBBF($s0)
    sw $v1, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
1:
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B73CC LiftRideCarrierCrouchOff
# WHAT IT DOES: The rider crouches to jump off the one who carries him.
# HOW: Keeps to the place he is given for state_wait frames.
# Entry: the rider. Exit: 0; the next step then.
.section .text.LiftRideCarrierCrouchOff, "ax", @progbits
.globl LiftRideCarrierCrouchOff
LiftRideCarrierCrouchOff:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $a0, 0xB4C($s0)
    lw $v0, 0xB44($s0)
    lw $v1, 0xB48($s0)
    lhu $a1, 0xB74($s0)
    sw $a0, 0x43C($s0)
    addu $a0, $s0, $zero
    sh $a1, 0xA8E($s0)
    li $a1, 0x3
    sw $v0, 0x434($s0)
    jal RiderMoveOnce
     sw $v1, 0x438($s0)
    lw $v0, 0xB8C($s0)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 1f
     sw $v0, 0xB8C($s0)
    lbu $v1, 0xBBF($s0)
    li $v0, 0xE
    sw $v0, 0xB8C($s0)
    sb $zero, 0xBC0($s0)
    addiu $v1, $v1, 0x1
    sb $v1, 0xBBF($s0)
1:
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B7444 LiftRideCarrierJumpOff
# WHAT IT DOES: The rider jumps off and rides again.
# HOW: Goes up and down the course at a set speed, falling; after state_wait frames what the lift had set is taken back.
# Entry: the rider. Exit: 0.
.section .text.LiftRideCarrierJumpOff, "ax", @progbits
.globl LiftRideCarrierJumpOff
LiftRideCarrierJumpOff:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBC0($s0)
    bne $v0, $zero, 1f
     lui $v1, 0xFFF8                      # 0xFFF80000
    lbu $v0, 0xBC0($s0)
    sw $v1, 0x454($s0)
    lui $v1, 0x3                         # 0x00030000
    sw $zero, 0x44C($s0)
    sw $v1, 0x450($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBC0($s0)
1:
    lw $v0, 0x450($s0)
    addu $a0, $s0, $zero
    addiu $v0, $v0, -0x6000
    jal RiderMove
     sw $v0, 0x450($s0)
    jal BodyStraighten
     addu $a0, $s0, $zero
    lw $v0, 0xB8C($s0)
    beq $v0, $zero, 2f
     addiu $v0, $v0, -0x1
    j 3f
     sw $v0, 0xB8C($s0)
2:
    lw $v0, 0xB84($s0)
    addu $a0, $s0, $zero
    li $v1, -0x2381
    and $v0, $v0, $v1
    jal RiderRideOn
     sw $v0, 0xB84($s0)
3:
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x4
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B74E4 LiftRideSpinWait
# WHAT IT DOES: The rider stands where he will be spun up.
# HOW: Waits state_wait frames, then starts what spins him and its sound.
# Entry: the rider. Exit: 0; the next step then.
.section .text.LiftRideSpinWait, "ax", @progbits
.globl LiftRideSpinWait
LiftRideSpinWait:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x450($s0)
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addiu $v0, $v0, -0x6000
    jal RiderMove
     sw $v0, 0x450($s0)
    jal BodyStraighten
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
    lw $v0, 0xB8C($s0)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 1f
     sw $v0, 0xB8C($s0)
    lbu $v0, 0xBBF($s0)
    addu $a0, $zero, $zero
    sb $zero, 0xBC0($s0)
    sw $zero, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    jal LightSheetMake
     sb $v0, 0xBBF($s0)
    addiu $a0, $s0, 0x434
    jal SoundAt
     li $a1, 0x26
1:
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B756C LiftRideSpinBegin
# WHAT IT DOES: The rider begins to spin, faster and faster.
# HOW: state_wait is the speed; it grows by 0x10 a frame up to 0x400.
# Entry: the rider. Exit: 0; the next step at full speed.
.section .text.LiftRideSpinBegin, "ax", @progbits
.globl LiftRideSpinBegin
LiftRideSpinBegin:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x450($s0)
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addiu $v0, $v0, -0x6000
    jal RiderMove
     sw $v0, 0x450($s0)
    jal BodyStraighten
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
    lw $a0, 0xB8C($s0)
    lhu $v0, 0xA94($s0)
    lw $v1, 0xB8C($s0)
    addu $v0, $v0, $a0
    addiu $v1, $v1, 0x10
    sh $v0, 0xA94($s0)
    li $v0, 0x400
    bne $v1, $v0, 1f
     sw $v1, 0xB8C($s0)
    lbu $v0, 0xBBF($s0)
    li $v1, 0xA
    sw $v1, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
1:
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B75F4 LiftRideSpinFull
# WHAT IT DOES: The rider spins at full speed before he is drawn out.
# HOW: After state_wait frames his width and height are set to 1 and the mark is set that has him drawn by them.
# Entry: the rider. Exit: 0; the next step then.
.section .text.LiftRideSpinFull, "ax", @progbits
.globl LiftRideSpinFull
LiftRideSpinFull:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lw $v1, 0x450($s0)
    addu $a0, $s0, $zero
    addu $s1, $v0, $zero
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addiu $v1, $v1, -0x6000
    jal RiderMove
     sw $v1, 0x450($s0)
    jal BodyStraighten
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
    lhu $v0, 0xA94($s0)
    lw $v1, 0xB8C($s0)
    addiu $v0, $v0, 0x400
    addiu $v1, $v1, -0x1
    sh $v0, 0xA94($s0)
    bne $v1, $zero, 1f
     sw $v1, 0xB8C($s0)
    lbu $v1, 0xBBF($s0)
    lw $a0, 0xB84($s0)
    li $v0, 0x2000
    sh $v0, 0xBA0($s0)
    sh $v0, 0xBA2($s0)
    li $v0, 0xA
    sw $v0, 0xB8C($s0)
    lui $v0, 0x80                        # 0x00800000
    addiu $v1, $v1, 0x1
    or $a0, $a0, $v0
    sb $v1, 0xBBF($s0)
    sw $a0, 0xB84($s0)
    lbu $v0, 0x63($s1)
    li $a1, 0x4E
    addiu $a0, $s0, 0x434
    andi $v0, $v0, 0x2
    jal SoundAt
     sb $v0, 0x63($s1)
1:
    addu $v0, $zero, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B76BC LiftRideSpinVanish
# WHAT IT DOES: The spinning rider is drawn out to a line and is gone.
# HOW: He gets thinner and taller by an eighth a frame; at no width at all his picture goes dark.
# Entry: the rider. Exit: 0; the next step then.
.section .text.LiftRideSpinVanish, "ax", @progbits
.globl LiftRideSpinVanish
LiftRideSpinVanish:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lw $v1, 0x450($s0)
    addu $a0, $s0, $zero
    addu $s1, $v0, $zero
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addiu $v1, $v1, -0x6000
    jal RiderMove
     sw $v1, 0x450($s0)
    jal BodyStraighten
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
    lhu $v0, 0xBA0($s0)
    lhu $v1, 0xBA2($s0)
    addiu $v0, $v0, -0x400
    sh $v0, 0xBA0($s0)
    lhu $v0, 0xA94($s0)
    lhu $a0, 0xBA0($s0)
    addiu $v1, $v1, 0x400
    sh $v1, 0xBA2($s0)
    addiu $v0, $v0, 0x400
    bne $a0, $zero, 1f
     sh $v0, 0xA94($s0)
    lbu $a0, 0xBB8($s0)
    lbu $v1, 0xBBF($s0)
    li $a1, 0xFF
    li $v0, 0x11
    li $a2, 0x10
    sw $v0, 0xB8C($s0)
    addiu $v1, $v1, 0x1
    jal ViewFadeById
     sb $v1, 0xBBF($s0)
    lbu $v0, 0x81($s1)
    li $a0, 0x1
    addiu $v0, $v0, 0x1
    jal LightSheetMake
     sb $v0, 0x81($s1)
1:
    addu $v0, $zero, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B7784 LiftRideSpinGone
# WHAT IT DOES: The gone rider waits for his picture to be dark.
# HOW: Counts state_wait down and counts him out of those on their way up.
# Entry: the rider. Exit: 0; the next step then.
.section .text.LiftRideSpinGone, "ax", @progbits
.globl LiftRideSpinGone
LiftRideSpinGone:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lw $v1, 0x450($s0)
    addu $a0, $s0, $zero
    addu $s1, $v0, $zero
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addiu $v1, $v1, -0x6000
    jal RiderMove
     sw $v1, 0x450($s0)
    jal BodyStraighten
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
    lhu $v0, 0xA94($s0)
    lw $v1, 0xB8C($s0)
    addiu $v0, $v0, 0x400
    addiu $v1, $v1, -0x1
    sh $v0, 0xA94($s0)
    bne $v1, $zero, 1f
     sw $v1, 0xB8C($s0)
    lbu $v0, 0xBBF($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
    lbu $v0, 0x80($s1)
    addiu $v0, $v0, -0x1
    sb $v0, 0x80($s1)
1:
    addu $v0, $zero, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B781C LiftRideSpinComeBack
# WHAT IT DOES: The spun rider comes back at the top, where a new lap begins for him.
# HOW: The first time as LiftRideComeOut, but on the very top; then he gets wider and lower by an eighth a frame until he is himself again.
# Entry: the rider. Exit: 0; the next step then.
.section .text.LiftRideSpinComeBack, "ax", @progbits
.globl LiftRideSpinComeBack
LiftRideSpinComeBack:
    addiu $sp, $sp, -0x50
    sw $s0, 0x40($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x4C($sp)
    sw $s2, 0x48($sp)
    jal SceneMemory
     sw $s1, 0x44($sp)
    addu $s2, $v0, $zero
    jal CourseFactsFind
     lbu $a0, 0x5C($s2)
    lbu $v1, 0xBC0($s0)
    bne $v1, $zero, 2f
     addu $s1, $v0, $zero
    lbu $v1, 0xBC0($s0)
    lbu $a2, 0xBC5($s0)
    li $v0, 0xE00
    sh $v0, 0xA94($s0)
    lw $v0, 0xB84($s0)
    addiu $a0, $s0, 0x970
    li $a1, 0xE00
    sh $zero, 0xB9C($s0)
    sh $zero, 0xB94($s0)
    addiu $v1, $v1, 0x1
    addiu $a2, $a2, 0x1
    ori $v0, $v0, 0x200
    sw $v0, 0xB84($s0)
    sb $v1, 0xBC0($s0)
    jal TurnY
     sb $a2, 0xBC5($s0)
    lw $v0, 0xC($s1)
    sw $v0, 0x434($s0)
    lw $v0, 0x10($s1)
    addiu $a0, $s0, 0x440
    sw $v0, 0x438($s0)
    lw $v0, 0x14($s1)
    addiu $a1, $s0, 0x434
    li $a2, 0xC
    jal memcpy
     sw $v0, 0x43C($s0)
    lbu $a0, 0xBB8($s0)
    addu $a1, $zero, $zero
    li $a2, 0x10
    li $v0, 0x2
    jal ViewFadeById
     sb $v0, 0xBC3($s0)
    lbu $v0, 0xBC7($s0)
    bne $v0, $zero, 1f
     addiu $a0, $s0, 0x434
    lbu $v1, 0xBC5($s0)
    lbu $v0, 0x74($s2)
    bne $v1, $v0, 1f
     nop
    jal SlidingBannerMake
     lbu $a0, 0xBB8($s0)
    addiu $a0, $s0, 0x434
1:
    jal SoundAt
     li $a1, 0x26
2:
    jal BodyStraighten
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
    lhu $v0, 0xBA0($s0)
    lhu $v1, 0xA94($s0)
    lhu $a0, 0xBA2($s0)
    addiu $v0, $v0, 0x400
    sh $v0, 0xBA0($s0)
    lhu $a1, 0xBA0($s0)
    li $v0, 0x400
    addiu $v1, $v1, 0x400
    addiu $a0, $a0, -0x400
    sw $v0, 0xB8C($s0)
    li $v0, 0x2000
    sh $v1, 0xA94($s0)
    bne $a1, $v0, 3f
     sh $a0, 0xBA2($s0)
    lui $a0, 0xFF7F                      # 0xFF7FFFFF
    lbu $v1, 0xBBF($s0)
    lw $v0, 0xB84($s0)
    ori $a0, $a0, 0xFFFF
    addiu $v1, $v1, 0x1
    and $v0, $v0, $a0
    sw $v0, 0xB84($s0)
    sb $v1, 0xBBF($s0)
3:
    lw $v1, 0xB84($s0)
    addu $v0, $zero, $zero
    lui $a0, 0x1                         # 0x00010000
    or $v1, $v1, $a0
    sw $v1, 0xB84($s0)
    lw $ra, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 820B7998 LiftRideSpinSlowDown
# WHAT IT DOES: The rider's spinning runs down.
# HOW: state_wait, the speed, falls by 0x10 a frame.
# Entry: the rider. Exit: 0; the next step when he stands.
.section .text.LiftRideSpinSlowDown, "ax", @progbits
.globl LiftRideSpinSlowDown
LiftRideSpinSlowDown:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $a0, $s0, $zero
    jal BodyStraighten
     addu $s1, $v0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
    lw $v0, 0xB8C($s0)
    lhu $v1, 0xA94($s0)
    lw $a0, 0xB8C($s0)
    addu $v1, $v1, $v0
    addiu $a0, $a0, -0x10
    sh $v1, 0xA94($s0)
    bne $a0, $zero, 1f
     sw $a0, 0xB8C($s0)
    lbu $v0, 0xBBF($s0)
    li $v1, 0x6
    sw $v1, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
    lbu $v0, 0x81($s1)
    addiu $v0, $v0, -0x1
    sb $v0, 0x81($s1)
1:
    lw $v1, 0xB84($s0)
    addu $v0, $zero, $zero
    lui $a0, 0x1                         # 0x00010000
    or $v1, $v1, $a0
    sw $v1, 0xB84($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B7A30 LiftRideSpinCrouch
# WHAT IT DOES: The rider crouches before he jumps down to the course.
# HOW: Counts state_wait down.
# Entry: the rider. Exit: 0; the next step then.
.section .text.LiftRideSpinCrouch, "ax", @progbits
.globl LiftRideSpinCrouch
LiftRideSpinCrouch:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal RiderMoveOnce
     li $a1, 0x3
    lw $v0, 0xB8C($s0)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 1f
     sw $v0, 0xB8C($s0)
    lbu $v1, 0xBBF($s0)
    li $v0, 0xE
    sw $v0, 0xB8C($s0)
    sb $zero, 0xBC0($s0)
    addiu $v1, $v1, 0x1
    sb $v1, 0xBBF($s0)
1:
    lw $v1, 0xB84($s0)
    addu $v0, $zero, $zero
    lui $a0, 0x1                         # 0x00010000
    or $v1, $v1, $a0
    sw $v1, 0xB84($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B7A94 LiftRideSpinJump
# WHAT IT DOES: The rider jumps down to the course and rides again.
# HOW: As LiftRideCarrierJumpOff, with the mark HELD set in each frame.
# Entry: the rider. Exit: 0.
.section .text.LiftRideSpinJump, "ax", @progbits
.globl LiftRideSpinJump
LiftRideSpinJump:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBC0($s0)
    bne $v0, $zero, 1f
     addu $a0, $s0, $zero
    lbu $v0, 0xBC0($s0)
    lui $v1, 0xFFF8                      # 0xFFF80000
    sw $v1, 0x454($s0)
    lui $v1, 0x3                         # 0x00030000
    sw $zero, 0x44C($s0)
    sw $v1, 0x450($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBC0($s0)
1:
    lw $v0, 0xB84($s0)
    lw $a1, 0x450($s0)
    lui $v1, 0x1                         # 0x00010000
    or $v0, $v0, $v1
    addiu $a1, $a1, -0x6000
    sw $v0, 0xB84($s0)
    jal RiderMove
     sw $a1, 0x450($s0)
    jal BodyStraighten
     addu $a0, $s0, $zero
    lw $v0, 0xB8C($s0)
    beq $v0, $zero, 2f
     addiu $v0, $v0, -0x1
    j 3f
     sw $v0, 0xB8C($s0)
2:
    lw $v0, 0xB84($s0)
    addu $a0, $s0, $zero
    li $v1, -0x2381
    and $v0, $v0, $v1
    jal RiderRideOn
     sw $v0, 0xB84($s0)
3:
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x4
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
