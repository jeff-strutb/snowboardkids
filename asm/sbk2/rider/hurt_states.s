# The hurt rider: what each kind of blow does to it, one routine for each, from
# the first frame till it is on its board again.

.set noreorder
.set noat
.set nomacro

# @routine 820B468C HurtRun
# WHAT IT DOES: Runs a hurt rider.
# HOW: Each kind of blow, and each stage after it, has its routine.
# Entry: the rider. Exit: true when the new step is to run in this frame too.
.section .text.HurtRun, "ax", @progbits
.globl HurtRun
HurtRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0xBBE($a0)
    sll $v0, $v0, 2
    lui $at, %hi(hurt_parts)
    addu $at, $at, $v0
    lw $v0, %lo(hurt_parts)($at)
    jalr $v0
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B46BC HurtByTrick
# WHAT IT DOES: Makes a rider fall that has landed in the middle of a trick.
# HOW: Puts it straight into the slide that a blow would lead to, with a cry, and ends the trick.
# Entry: the rider. Exit: nothing.
.section .text.HurtByTrick, "ax", @progbits
.globl HurtByTrick
HurtByTrick:
    addiu $sp, $sp, -0x18
    lui $a1, 0xFFFF                      # 0xFFFF2FFF
    sw $ra, 0x10($sp)
    lw $v1, 0xB84($a0)
    ori $a1, $a1, 0x2FFF
    li $v0, 0x2
    sb $v0, 0xBBD($a0)
    li $v0, 0x5
    sb $v0, 0xBBE($a0)
    sb $zero, 0xBBF($a0)
    sb $zero, 0xBC0($a0)
    sh $zero, 0xB9A($a0)
    sh $zero, 0xBA6($a0)
    sh $zero, 0xBA4($a0)
    and $v1, $v1, $a1
    jal VoiceOneOfTwo
     sw $v1, 0xB84($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B470C HurtShoved
# WHAT IT DOES: Shoves a rider.
# HOW: The first frame takes the speed of the blow, with stars where it came from. Then the rider slows down fast while it turns back to the
#   way the course goes. When the motion is over it rides on with half its speed limit.
# Entry: the rider. Exit: 0.
.section .text.HurtShoved, "ax", @progbits
.globl HurtShoved
HurtShoved:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    lbu $v1, 0xBBF($s0)
    bne $v1, $zero, 1f
     addu $s1, $v0, $zero
    lbu $v1, 0xBBF($s0)
    lw $a2, 0xAC8($s0)
    lw $a0, 0xAC8($s0)
    lw $a1, 0xAD0($s0)
    ori $v0, $zero, 0xFFFF
    sh $v0, 0xA8C($s0)
    lw $v0, 0xAD0($s0)
    sw $zero, 0xB88($s0)
    addiu $v1, $v1, 0x1
    subu $a0, $zero, $a0
    subu $a1, $zero, $a1
    sw $a2, 0x44C($s0)
    sw $v0, 0x454($s0)
    jal DirectionOfLine
     sb $v1, 0xBBF($s0)
    lw $a0, 0x48($s1)
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    addiu $a2, $sp, 0x10
    jal PointTurnY
     addiu $a0, $a0, 0xE4
    lw $v0, 0x10($sp)
    lw $v1, 0x434($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x10($sp)
    lw $v0, 0x18($sp)
    lw $v1, 0x43C($s0)
    addiu $a0, $s0, 0x434
    addu $v0, $v0, $v1
    sw $v0, 0x18($sp)
    lw $v0, 0x438($s0)
    li $a1, 0xD
    lui $v1, 0x10                        # 0x00100000
    addu $v0, $v0, $v1
    jal SoundAt
     sw $v0, 0x14($sp)
    jal ShotEndPuffMake
     addiu $a0, $sp, 0x10
1:
    jal CourseWayAt
     addu $a0, $s0, $zero
    lhu $a3, 0xA94($s0)
    subu $v0, $v0, $a3
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 2f
     addu $a2, $v1, $zero
    ori $a2, $v1, 0xE000
2:
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x101
    beql $v0, $zero, 3f
     li $a2, 0x100
3:
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x100
    bnel $v0, $zero, 4f
     li $a2, -0x100
4:
    lw $v1, 0x450($s0)
    lw $a1, 0x44C($s0)
    addu $a0, $s0, $zero
    addu $v0, $a3, $a2
    sh $v0, 0xA94($s0)
    addiu $v1, $v1, -0x6000
    sw $v1, 0x450($s0)
    lw $v1, 0x454($s0)
    sra $v0, $a1, 4
    subu $a1, $a1, $v0
    sw $a1, 0x44C($s0)
    sra $v0, $v1, 4
    subu $v1, $v1, $v0
    jal BodyStraightenInAir
     sw $v1, 0x454($s0)
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x8
    beq $v0, $zero, 5f
     addu $a0, $s0, $zero
    lw $v0, 0xAA8($s0)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    jal RiderRideOn
     sw $v0, 0xAA8($s0)
5:
    addu $a0, $s0, $zero
    li $a1, 0x3
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 820B48AC HurtShovedBack
# WHAT IT DOES: Shoves a rider the other way.
# HOW: As HurtShoved, with its own motion.
# Entry: the rider. Exit: 0.
.section .text.HurtShovedBack, "ax", @progbits
.globl HurtShovedBack
HurtShovedBack:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    lbu $v1, 0xBBF($s0)
    bne $v1, $zero, 1f
     addu $s1, $v0, $zero
    lbu $v1, 0xBBF($s0)
    lw $a2, 0xAC8($s0)
    lw $a0, 0xAC8($s0)
    lw $a1, 0xAD0($s0)
    ori $v0, $zero, 0xFFFF
    sh $v0, 0xA8C($s0)
    lw $v0, 0xAD0($s0)
    sw $zero, 0xB88($s0)
    addiu $v1, $v1, 0x1
    subu $a0, $zero, $a0
    subu $a1, $zero, $a1
    sw $a2, 0x44C($s0)
    sw $v0, 0x454($s0)
    jal DirectionOfLine
     sb $v1, 0xBBF($s0)
    lw $a0, 0x48($s1)
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    addiu $a2, $sp, 0x10
    jal PointTurnY
     addiu $a0, $a0, 0xE4
    lw $v0, 0x10($sp)
    lw $v1, 0x434($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x10($sp)
    lw $v0, 0x18($sp)
    lw $v1, 0x43C($s0)
    addiu $a0, $s0, 0x434
    addu $v0, $v0, $v1
    sw $v0, 0x18($sp)
    lw $v0, 0x438($s0)
    li $a1, 0xD
    lui $v1, 0x10                        # 0x00100000
    addu $v0, $v0, $v1
    jal SoundAt
     sw $v0, 0x14($sp)
    jal ShotEndPuffMake
     addiu $a0, $sp, 0x10
1:
    jal CourseWayAt
     addu $a0, $s0, $zero
    lhu $a3, 0xA94($s0)
    subu $v0, $v0, $a3
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 2f
     addu $a2, $v1, $zero
    ori $a2, $v1, 0xE000
2:
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x101
    beql $v0, $zero, 3f
     li $a2, 0x100
3:
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x100
    bnel $v0, $zero, 4f
     li $a2, -0x100
4:
    lw $v1, 0x450($s0)
    lw $a1, 0x44C($s0)
    addu $a0, $s0, $zero
    addu $v0, $a3, $a2
    sh $v0, 0xA94($s0)
    addiu $v1, $v1, -0x6000
    sw $v1, 0x450($s0)
    lw $v1, 0x454($s0)
    sra $v0, $a1, 4
    subu $a1, $a1, $v0
    sw $a1, 0x44C($s0)
    sra $v0, $v1, 4
    subu $v1, $v1, $v0
    jal BodyStraightenInAir
     sw $v1, 0x454($s0)
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x7
    beq $v0, $zero, 5f
     addu $a0, $s0, $zero
    lw $v0, 0xAA8($s0)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    jal RiderRideOn
     sw $v0, 0xAA8($s0)
5:
    addu $a0, $s0, $zero
    li $a1, 0x3
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 820B4A4C HurtThrown
# WHAT IT DOES: Throws a rider through the air.
# HOW: It keeps most of its speed and falls. On the ground again after the motion it lies there.
# Entry: the rider. Exit: 0.
.section .text.HurtThrown, "ax", @progbits
.globl HurtThrown
HurtThrown:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v1, 0xB84($s0)
    lw $a1, 0x450($s0)
    lw $a2, 0x44C($s0)
    li $v0, 0x1
    sw $v0, 0xB88($s0)
    ori $v1, $v1, 0x20
    addiu $a1, $a1, -0x6000
    sw $v1, 0xB84($s0)
    lw $v1, 0x454($s0)
    sra $v0, $a2, 6
    subu $a2, $a2, $v0
    sw $a1, 0x450($s0)
    sw $a2, 0x44C($s0)
    sra $v0, $v1, 6
    subu $v1, $v1, $v0
    jal BodyStraighten
     sw $v1, 0x454($s0)
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x9
    beq $v0, $zero, 1f
     addu $a0, $s0, $zero
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 1f
     nop
    jal RiderSetPart
     li $a1, 0x3
    addu $a0, $s0, $zero
1:
    lw $v0, 0xB84($a0)
    li $a1, 0x3
    lui $v1, 0x1                         # 0x00010000
    addu $a2, $zero, $zero
    or $v0, $v0, $v1
    jal RiderFaceSet
     sw $v0, 0xB84($a0)
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B4B08 HurtLie
# WHAT IT DOES: Lets a thrown rider lie.
# HOW: It hits the ground with a sound and a splash, once more each time it has left it, and is braked hard. After its frames, and slow
#   enough, it gets up.
# Entry: the rider. Exit: 0.
.section .text.HurtLie, "ax", @progbits
.globl HurtLie
HurtLie:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 1f
     li $v1, 0x14
    lbu $v0, 0xBBF($s0)
    sw $v1, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
1:
    lw $v0, 0xB84($s0)
    lw $v1, 0x450($s0)
    ori $v0, $v0, 0x60
    sw $v0, 0xB84($s0)
    lw $a0, 0xB84($s0)
    li $v0, 0x1
    addiu $v1, $v1, -0x6000
    sw $v0, 0xB88($s0)
    andi $a0, $a0, 0x1
    beq $a0, $zero, 2f
     sw $v1, 0x450($s0)
    lw $a0, 0x44C($s0)
    lw $v1, 0x454($s0)
    ori $v0, $zero, 0xFFFF
    sh $v0, 0xA8C($s0)
    li $v0, 0xA
    sw $v0, 0xB8C($s0)
    sb $zero, 0xBC0($s0)
    sra $v0, $a0, 5
    subu $a0, $a0, $v0
    sra $v0, $v1, 5
    subu $v1, $v1, $v0
    sw $a0, 0x44C($s0)
    j 4f
     sw $v1, 0x454($s0)
2:
    lbu $v0, 0xBC0($s0)
    bne $v0, $zero, 3f
     addu $a0, $s0, $zero
    addiu $v0, $v0, 0x1
    addu $a1, $zero, $zero
    jal RumbleStart
     sb $v0, 0xBC0($s0)
    addiu $a0, $s0, 0x434
    jal SoundAt
     li $a1, 0x25
    lbu $a1, 0xBCC($s0)
    addu $a0, $s0, $zero
    jal RiderRingMakeGround
     andi $a1, $a1, 0xF
    addu $a0, $s0, $zero
3:
    ori $a1, $zero, 0x8000
    ori $a2, $zero, 0x8000
    jal BoardFriction
     ori $a3, $zero, 0x8000
4:
    jal BodyStraighten
     addu $a0, $s0, $zero
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0xA
    beq $v0, $zero, 6f
     addu $a0, $s0, $zero
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    bnel $v0, $zero, 7f
     li $a1, 0x3
    lw $v0, 0xB8C($s0)
    bne $v0, $zero, 5f
     addiu $v0, $v0, -0x1
    lw $v0, 0x44C($s0)
    mult $v0, $v0
    lw $v0, 0x454($s0)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t0
    mflo $t1
    sw $t0, 0x10($sp)
    sw $t1, 0x14($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    lui $v1, 0x1                         # 0x0001FFFF
    ori $v1, $v1, 0xFFFF
    slt $v1, $v1, $v0
    bne $v1, $zero, 6f
     addu $a0, $s0, $zero
    sw $zero, 0xB88($s0)
    jal RiderSetPart
     li $a1, 0x4
    j 6f
     addu $a0, $s0, $zero
5:
    sw $v0, 0xB8C($s0)
    addu $a0, $s0, $zero
6:
    li $a1, 0x3
7:
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B4CB8 HurtGetUp
# WHAT IT DOES: Lets a rider get up.
# HOW: On the spot, turning back to the way the course goes. For fifteen frames it still lies as the ground does. After the motion it rides on.
# Entry: the rider. Exit: 0.
.section .text.HurtGetUp, "ax", @progbits
.globl HurtGetUp
HurtGetUp:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 1f
     li $v1, 0xF
    lbu $v0, 0xBBF($s0)
    lw $a0, 0x450($s0)
    sw $zero, 0xB88($s0)
    sw $v1, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    blez $a0, 1f
     sb $v0, 0xBBF($s0)
    sw $zero, 0x450($s0)
1:
    lw $v1, 0xB8C($s0)
    beq $v1, $zero, 2f
     addiu $v1, $v1, -0x1
    lw $v0, 0xB84($s0)
    sw $v1, 0xB8C($s0)
    ori $v0, $v0, 0x40
    sw $v0, 0xB84($s0)
2:
    jal CourseWayAt
     addu $a0, $s0, $zero
    lhu $a2, 0xA94($s0)
    subu $v0, $v0, $a2
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 3f
     addu $a1, $v1, $zero
    ori $a1, $v1, 0xE000
3:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x101
    beql $v0, $zero, 4f
     li $a1, 0x100
4:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x100
    bnel $v0, $zero, 5f
     li $a1, -0x100
5:
    lw $v1, 0x450($s0)
    addu $a0, $s0, $zero
    addu $v0, $a2, $a1
    sh $v0, 0xA94($s0)
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addiu $v1, $v1, -0x6000
    jal BodyStraighten
     sw $v1, 0x450($s0)
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0xB
    beq $v0, $zero, 6f
     addu $v0, $zero, $zero
    jal RiderRideOn
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
6:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B4DB8 HurtSlide
# WHAT IT DOES: Slides a fallen rider down the course.
# HOW: With little friction and the face the way it slides, and never quite to a stop. A moved stick or a pressed button shortens the thirty
#   frames. Then it is thrown once more before it lies.
# Entry: the rider. Exit: 0.
.section .text.HurtSlide, "ax", @progbits
.globl HurtSlide
HurtSlide:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 1f
     li $v1, 0x1E
    lbu $v0, 0xBBF($s0)
    sw $v1, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
1:
    lw $v0, 0xB84($s0)
    lw $v1, 0x450($s0)
    ori $v0, $v0, 0x60
    sw $v0, 0xB84($s0)
    lw $a0, 0xB84($s0)
    li $v0, 0x3
    addiu $v1, $v1, -0x6000
    sw $v0, 0xB88($s0)
    andi $a0, $a0, 0x1
    beq $a0, $zero, 2f
     sw $v1, 0x450($s0)
    lw $v0, 0x44C($s0)
    lw $a0, 0x454($s0)
    sra $v1, $v0, 5
    subu $v0, $v0, $v1
    sw $v0, 0x44C($s0)
    sra $v0, $a0, 5
    subu $a0, $a0, $v0
    j 3f
     sw $a0, 0x454($s0)
2:
    addu $a0, $s0, $zero
    li $a1, 0x100
    li $a2, 0x100
    jal BoardFriction
     li $a3, 0x100
    lbu $a1, 0xBCC($s0)
    addu $a0, $s0, $zero
    jal RiderPuffMakeGround
     andi $a1, $a1, 0xF
3:
    lw $a0, 0x44C($s0)
    lw $a1, 0x450($s0)
    jal LengthOfLine
     lw $a2, 0x454($s0)
    ori $v1, $zero, 0xFFFF
    slt $v1, $v1, $v0
    bne $v1, $zero, 6f
     nop
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 4f
     addiu $a2, $s0, 0x44C
    lhu $a1, 0xA94($s0)
    lui $a0, %hi(slide_least)
    addiu $a0, $a0, %lo(slide_least)
    addiu $a1, $a1, 0x1000
    sll $a1, $a1, 16
    j 5f
     sra $a1, $a1, 16
4:
    lh $a1, 0xA94($s0)
    lui $a0, %hi(slide_least)
    addiu $a0, $a0, %lo(slide_least)
5:
    jal PointTurnY
     nop
6:
    lw $a0, 0x44C($s0)
    lw $a1, 0x454($s0)
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    lw $v1, 0xB84($s0)
    andi $v1, $v1, 0x2
    beq $v1, $zero, 7f
     sh $v0, 0xA94($s0)
    addiu $v0, $v0, 0x1000
    sh $v0, 0xA94($s0)
7:
    jal BodyStraighten
     addu $a0, $s0, $zero
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     li $a1, 0xC
    lw $v0, 0xB8C($s0)
    bne $v0, $zero, 8f
     addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0x2
    j 10f
     addu $a0, $s0, $zero
8:
    jal RiderStruggle
     addu $a0, $s0, $zero
    lw $v1, 0xB8C($s0)
    subu $v1, $v1, $v0
    bgez $v1, 9f
     sw $v1, 0xB8C($s0)
    sw $zero, 0xB8C($s0)
9:
    addu $a0, $s0, $zero
10:
    li $a1, 0x3
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B4F5C HurtLoseBalance
# WHAT IT DOES: Lets a rider that has lost its balance slide until it falls.
# HOW: After ten frames on the ground it slides as a fallen one; on one kind of ground it never falls. The count is meant to start at 0 in the
#   first frame, but the test is the wrong way round: what is left of the count from before is used, and the start is put off for good.
# Entry: the rider. Exit: 0.
.section .text.HurtLoseBalance, "ax", @progbits
.globl HurtLoseBalance
HurtLoseBalance:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    beq $v0, $zero, 1f
     nop
    lbu $v0, 0xBBF($s0)
    sw $zero, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
1:
    lw $v0, 0xB84($s0)
    lw $a0, 0x450($s0)
    li $v1, 0x7
    sw $v1, 0xB88($s0)
    ori $v0, $v0, 0x60
    blez $a0, 2f
     sw $v0, 0xB84($s0)
    sw $zero, 0x450($s0)
2:
    lw $v0, 0x450($s0)
    lw $v1, 0xB84($s0)
    addiu $v0, $v0, -0x6000
    andi $v1, $v1, 0x1
    beq $v1, $zero, 3f
     sw $v0, 0x450($s0)
    lw $v0, 0x44C($s0)
    lw $a0, 0x454($s0)
    sra $v1, $v0, 5
    subu $v0, $v0, $v1
    sw $v0, 0x44C($s0)
    sra $v0, $a0, 5
    subu $a0, $a0, $v0
    j 4f
     sw $a0, 0x454($s0)
3:
    addu $a0, $s0, $zero
    li $a1, 0x100
    li $a2, 0x100
    jal BoardFriction
     li $a3, 0x100
    lbu $a1, 0xBCC($s0)
    addu $a0, $s0, $zero
    jal RiderPuffMakeGround
     andi $a1, $a1, 0xF
4:
    lw $a0, 0x44C($s0)
    lw $a1, 0x454($s0)
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    lw $v1, 0xB84($s0)
    andi $v1, $v1, 0x2
    beq $v1, $zero, 5f
     sh $v0, 0xA94($s0)
    addiu $v0, $v0, 0x1000
    sh $v0, 0xA94($s0)
5:
    jal BodyStraighten
     addu $a0, $s0, $zero
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     li $a1, 0xC
    lbu $v1, 0xBC9($s0)
    li $v0, 0x1
    beql $v1, $v0, 6f
     sw $zero, 0xB8C($s0)
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 7f
     addu $a0, $s0, $zero
    lw $v0, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    sw $v0, 0xB8C($s0)
    slti $v0, $v0, 0xB
    bne $v0, $zero, 8f
     li $a1, 0x3
    addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0x5
    j 7f
     addu $a0, $s0, $zero
6:
    addu $a0, $s0, $zero
7:
    li $a1, 0x3
8:
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B50C0 HurtThrownFar
# WHAT IT DOES: Throws a rider far.
# HOW: The blow gives the direction as well as the speed. Stars and a sound in the first frame, then as HurtThrown, but it lies longer after it.
# Entry: the rider. Exit: 0.
.section .text.HurtThrownFar, "ax", @progbits
.globl HurtThrownFar
HurtThrownFar:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    lbu $v1, 0xBBF($s0)
    bne $v1, $zero, 2f
     addu $s1, $v0, $zero
    addiu $v0, $v1, 0x1
    lhu $v1, 0xAC4($s0)
    addiu $a0, $s0, 0xAC8
    addiu $a2, $s0, 0x44C
    sb $v0, 0xBBF($s0)
    sll $a1, $v1, 16
    sra $a1, $a1, 16
    jal PointTurnY
     sh $v1, 0xA94($s0)
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 1f
     nop
    lhu $v0, 0xA94($s0)
    addiu $v0, $v0, 0x1000
    sh $v0, 0xA94($s0)
1:
    lw $a0, 0x48($s1)
    lh $a1, 0xA94($s0)
    addiu $a2, $sp, 0x10
    jal PointTurnY
     addiu $a0, $a0, 0xE4
    lw $v0, 0x10($sp)
    lw $v1, 0x434($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x10($sp)
    lw $v0, 0x18($sp)
    lw $v1, 0x43C($s0)
    addiu $a0, $s0, 0x434
    addu $v0, $v0, $v1
    sw $v0, 0x18($sp)
    lw $v0, 0x438($s0)
    li $a1, 0xD
    lui $v1, 0x14                        # 0x00140000
    addu $v0, $v0, $v1
    jal SoundAt
     sw $v0, 0x14($sp)
    jal ShotEndPuffMake
     addiu $a0, $sp, 0x10
2:
    lw $v1, 0xB84($s0)
    lw $a1, 0x450($s0)
    lw $a2, 0x44C($s0)
    addu $a0, $s0, $zero
    li $v0, 0x1
    sw $v0, 0xB88($s0)
    ori $v1, $v1, 0x20
    addiu $a1, $a1, -0x6000
    sw $v1, 0xB84($s0)
    lw $v1, 0x454($s0)
    sra $v0, $a2, 6
    subu $a2, $a2, $v0
    sw $a1, 0x450($s0)
    sw $a2, 0x44C($s0)
    sra $v0, $v1, 6
    subu $v1, $v1, $v0
    jal BodyStraighten
     sw $v1, 0x454($s0)
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0xE
    beq $v0, $zero, 3f
     addu $a0, $s0, $zero
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 4f
     li $a1, 0x3
    addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0x8
    addu $a0, $s0, $zero
3:
    li $a1, 0x3
4:
    lw $v0, 0xB84($a0)
    addu $a2, $zero, $zero
    lui $v1, 0x1                         # 0x00010000
    or $v0, $v0, $v1
    jal RiderFaceSet
     sw $v0, 0xB84($a0)
    addu $v0, $zero, $zero
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 820B5234 HurtLieLong
# WHAT IT DOES: Lets a rider lie that was thrown far.
# HOW: As HurtLie, but it gets up when its frames are over, however fast it still is.
# Entry: the rider. Exit: 0.
.section .text.HurtLieLong, "ax", @progbits
.globl HurtLieLong
HurtLieLong:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 1f
     li $v0, 0x14
    lbu $v1, 0xBBF($s0)
    sw $zero, 0x450($s0)
    sw $v0, 0xB8C($s0)
    addiu $v1, $v1, 0x1
    sb $v1, 0xBBF($s0)
1:
    lw $v0, 0xB84($s0)
    lw $v1, 0x450($s0)
    ori $v0, $v0, 0x60
    sw $v0, 0xB84($s0)
    lw $a0, 0xB84($s0)
    li $v0, 0x1
    addiu $v1, $v1, -0x6000
    sw $v0, 0xB88($s0)
    andi $a0, $a0, 0x1
    beq $a0, $zero, 2f
     sw $v1, 0x450($s0)
    lw $a0, 0x44C($s0)
    lw $v1, 0x454($s0)
    ori $v0, $zero, 0xFFFF
    sh $v0, 0xA8C($s0)
    li $v0, 0xA
    sw $v0, 0xB8C($s0)
    sb $zero, 0xBC0($s0)
    sra $v0, $a0, 5
    subu $a0, $a0, $v0
    sra $v0, $v1, 5
    subu $v1, $v1, $v0
    sw $a0, 0x44C($s0)
    j 4f
     sw $v1, 0x454($s0)
2:
    lbu $v0, 0xBC0($s0)
    bne $v0, $zero, 3f
     addu $a0, $s0, $zero
    addiu $v0, $v0, 0x1
    addu $a1, $zero, $zero
    jal RumbleStart
     sb $v0, 0xBC0($s0)
    addiu $a0, $s0, 0x434
    jal SoundAt
     li $a1, 0x25
    lbu $a1, 0xBCC($s0)
    addu $a0, $s0, $zero
    jal RiderRingMakeGround
     andi $a1, $a1, 0xF
    addu $a0, $s0, $zero
3:
    ori $a1, $zero, 0x8000
    ori $a2, $zero, 0x8000
    jal BoardFriction
     ori $a3, $zero, 0x8000
4:
    jal BodyStraighten
     addu $a0, $s0, $zero
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0xF
    beq $v0, $zero, 6f
     addu $a0, $s0, $zero
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    bnel $v0, $zero, 7f
     li $a1, 0x3
    lw $v0, 0xB8C($s0)
    bne $v0, $zero, 5f
     addiu $v0, $v0, -0x1
    sw $zero, 0xB88($s0)
    addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0xD
    j 6f
     addu $a0, $s0, $zero
5:
    sw $v0, 0xB8C($s0)
    addu $a0, $s0, $zero
6:
    li $a1, 0x3
7:
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B5394 HurtOffCourse
# WHAT IT DOES: Stops a rider that has left the course.
# HOW: Half its speed goes in each frame, and the friction is high. After the motion it lies.
# Entry: the rider. Exit: 0.
.section .text.HurtOffCourse, "ax", @progbits
.globl HurtOffCourse
HurtOffCourse:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 1f
     addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
    addiu $a0, $s0, 0x434
    jal SoundAt
     li $a1, 0xD
1:
    lw $v0, 0xB84($s0)
    lw $a0, 0x450($s0)
    li $v1, 0x8
    sw $v1, 0xB88($s0)
    ori $v0, $v0, 0x20
    blez $a0, 2f
     sw $v0, 0xB84($s0)
    sw $zero, 0x450($s0)
2:
    addu $a0, $s0, $zero
    lw $v0, 0x44C($s0)
    ori $a1, $zero, 0x8000
    ori $a2, $zero, 0x8000
    lw $v1, 0x454($s0)
    srl $a3, $v0, 31
    addu $v0, $v0, $a3
    sra $v0, $v0, 1
    srl $a3, $v1, 31
    sw $v0, 0x44C($s0)
    lw $v0, 0x450($s0)
    addu $v1, $v1, $a3
    sra $v1, $v1, 1
    ori $a3, $zero, 0x8000
    sw $v1, 0x454($s0)
    addiu $v0, $v0, -0x6000
    jal BoardFriction
     sw $v0, 0x450($s0)
    jal BodyStraighten
     addu $a0, $s0, $zero
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0xE
    beq $v0, $zero, 3f
     addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0xA
3:
    addu $a0, $s0, $zero
    li $a1, 0x3
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B5478 HurtOffCourseLie
# WHAT IT DOES: Lets a rider lie that has left the course.
# HOW: Its frames begin when the motion is over; then it is put back.
# Entry: the rider. Exit: 0.
.section .text.HurtOffCourseLie, "ax", @progbits
.globl HurtOffCourseLie
HurtOffCourseLie:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 1f
     li $v1, 0x14
    lbu $v0, 0xBBF($s0)
    lw $a0, 0xB84($s0)
    sw $zero, 0x450($s0)
    sw $v1, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    andi $a0, $a0, 0x1
    bne $a0, $zero, 1f
     sb $v0, 0xBBF($s0)
    addiu $a0, $s0, 0x434
    jal SoundAt
     li $a1, 0x25
    lbu $a1, 0xBCC($s0)
    addu $a0, $s0, $zero
    jal RiderRingMakeGround
     andi $a1, $a1, 0xF
1:
    lw $v0, 0xB84($s0)
    lw $a0, 0x450($s0)
    li $v1, 0x8
    sw $v1, 0xB88($s0)
    ori $v0, $v0, 0x60
    blez $a0, 2f
     sw $v0, 0xB84($s0)
    sw $zero, 0x450($s0)
2:
    addu $a0, $s0, $zero
    lw $v0, 0x44C($s0)
    ori $a1, $zero, 0x8000
    ori $a2, $zero, 0x8000
    lw $a3, 0x450($s0)
    lw $v1, 0x454($s0)
    srl $t0, $v0, 31
    addu $v0, $v0, $t0
    sra $v0, $v0, 1
    addiu $a3, $a3, -0x6000
    sw $v0, 0x44C($s0)
    srl $v0, $v1, 31
    addu $v1, $v1, $v0
    sra $v1, $v1, 1
    sw $a3, 0x450($s0)
    ori $a3, $zero, 0x8000
    jal BoardFriction
     sw $v1, 0x454($s0)
    jal BodyStraighten
     addu $a0, $s0, $zero
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0xF
    beq $v0, $zero, 4f
     addu $a0, $s0, $zero
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    bnel $v0, $zero, 5f
     li $a1, 0x3
    lw $v0, 0xB8C($s0)
    bne $v0, $zero, 3f
     addiu $v0, $v0, -0x1
    addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0xB
    j 4f
     addu $a0, $s0, $zero
3:
    sw $v0, 0xB8C($s0)
    addu $a0, $s0, $zero
4:
    li $a1, 0x3
5:
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B55B4 HurtPutBack
# WHAT IT DOES: Puts a rider back on the course.
# HOW: First it calls for help. Its picture then goes dark for sixteen frames and comes back when the rider hangs above the middle of the
#   piece of the course it was beside. Pieces where nobody may be put are passed over, one after the other.
# Entry: the rider. Exit: 0.
.section .text.HurtPutBack, "ax", @progbits
.globl HurtPutBack
HurtPutBack:
    addiu $sp, $sp, -0x80
    sw $s2, 0x68($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x7C($sp)
    sw $s6, 0x78($sp)
    sw $s5, 0x74($sp)
    sw $s4, 0x70($sp)
    sw $s3, 0x6C($sp)
    sw $s1, 0x64($sp)
    sw $s0, 0x60($sp)
    lw $v1, 0xB84($s2)
    lw $a1, 0x450($s2)
    li $v0, 0x8
    sw $v0, 0xB88($s2)
    sw $zero, 0x44C($s2)
    sw $zero, 0x454($s2)
    ori $v1, $v1, 0x60
    addiu $a1, $a1, -0x6000
    sw $v1, 0xB84($s2)
    jal BodyStraighten
     sw $a1, 0x450($s2)
    jal RiderMove
     addu $a0, $s2, $zero
    lbu $v0, 0xBBF($s2)
    bne $v0, $zero, 1f
     addu $a0, $s2, $zero
    jal RiderMoveOnce
     li $a1, 0x11
    beq $v0, $zero, 5f
     addu $a0, $s2, $zero
    lbu $v1, 0xBBF($s2)
    li $v0, 0x20
    sw $v0, 0xB8C($s2)
    addiu $v1, $v1, 0x1
    jal OverheadSignMake
     sb $v1, 0xBBF($s2)
    j 6f
     addu $a0, $s2, $zero
1:
    jal RiderMoveRepeat
     li $a1, 0x12
    lw $v0, 0xB8C($s2)
    li $v1, 0x10
    addiu $v0, $v0, -0x1
    bne $v0, $v1, 2f
     sw $v0, 0xB8C($s2)
    lbu $a0, 0xBB8($s2)
    li $a1, 0xFF
    jal ViewFadeById
     li $a2, 0x10
2:
    lw $v0, 0xB8C($s2)
    bne $v0, $zero, 6f
     addu $a0, $s2, $zero
    jal SceneMemory
     nop
    addu $s6, $v0, $zero
    addiu $v0, $s6, 0x30
    addu $a0, $v0, $zero
    lhu $a1, 0xB94($s2)
    addiu $a2, $sp, 0x18
    addiu $a3, $sp, 0x28
    addu $s3, $v0, $zero
    addiu $v0, $sp, 0x59
    jal GroundCellEnds
     addu $s5, $v0, $zero
    addu $s4, $v0, $zero
    lw $v0, 0x434($s2)
    lw $v1, 0x18($sp)
    addiu $s1, $sp, 0x38
    addu $a0, $s1, $zero
    subu $a1, $zero, $s4
    subu $v0, $v0, $v1
    sw $v0, 0x38($sp)
    lw $v0, 0x438($s2)
    lw $v1, 0x1C($sp)
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    subu $v0, $v0, $v1
    sw $v0, 0x3C($sp)
    lw $v0, 0x43C($s2)
    lw $v1, 0x20($sp)
    addiu $s0, $sp, 0x48
    addu $a2, $s0, $zero
    subu $v0, $v0, $v1
    jal PointTurnY
     sw $v0, 0x40($sp)
    addu $a0, $s0, $zero
    sll $a1, $s4, 16
    sra $a1, $a1, 16
    addu $a2, $s1, $zero
    jal PointTurnY
     sw $zero, 0x48($sp)
    lw $v0, 0x38($sp)
    lw $v1, 0x18($sp)
    lhu $a1, 0xB94($s2)
    addu $a0, $s3, $zero
    addu $v0, $v0, $v1
    sw $v0, 0x434($s2)
    lw $v0, 0x40($sp)
    lw $v1, 0x20($sp)
    addiu $s0, $s2, 0x434
    addu $a2, $s0, $zero
    addu $v0, $v0, $v1
    jal GroundCellFind
     sw $v0, 0x43C($s2)
    addu $a0, $s3, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    addiu $a3, $sp, 0x58
    sh $v0, 0xB94($s2)
3:
    jal GroundFloorKind
     sw $s5, 0x10($sp)
    lbu $a0, 0x58($sp)
    jal GroundKindGroup
     nop
    beq $v0, $zero, 4f
     addiu $a0, $s6, 0x30
    lhu $a1, 0xB94($s2)
    jal GroundCellNext
     addu $a0, $s3, $zero
    addu $a0, $s3, $zero
    andi $a1, $v0, 0xFFFF
    addiu $a2, $sp, 0x18
    addiu $a3, $sp, 0x28
    jal GroundCellEnds
     sh $v0, 0xB94($s2)
    addu $s4, $v0, $zero
    lui $a0, %hi(put_back_place)
    addiu $a0, $a0, %lo(put_back_place)
    sll $a1, $s4, 16
    sra $a1, $a1, 16
    jal PointTurnY
     addiu $a2, $sp, 0x38
    lw $v0, 0x18($sp)
    lw $v1, 0x38($sp)
    addu $a0, $s3, $zero
    addiu $a2, $s2, 0x434
    addu $v0, $v0, $v1
    sw $v0, 0x434($s2)
    lw $v0, 0x20($sp)
    lw $v1, 0x40($sp)
    lhu $a1, 0xB94($s2)
    addiu $a3, $sp, 0x58
    addu $v0, $v0, $v1
    j 3b
     sw $v0, 0x43C($s2)
4:
    lhu $a1, 0xB94($s2)
    lw $v1, 0xB84($s2)
    addiu $s0, $s2, 0x434
    addu $a2, $s0, $zero
    li $v0, 0x8
    sw $v0, 0xB88($s2)
    li $v0, -0x3
    and $v1, $v1, $v0
    jal GroundFloorHeight
     sw $v1, 0xB84($s2)
    addiu $a0, $s2, 0x440
    addu $a1, $s0, $zero
    li $a2, 0xC
    lui $v1, 0x60                        # 0x00600000
    addu $v0, $v0, $v1
    jal memcpy
     sw $v0, 0x438($s2)
    lbu $a0, 0xBB8($s2)
    addu $a1, $zero, $zero
    li $a2, 0x10
    addiu $v0, $s4, 0x1000
    sh $v0, 0xA94($s2)
    li $v0, 0x1
    sb $v0, 0xBC3($s2)
    li $v0, 0x1E
    sh $zero, 0xA8E($s2)
    sh $zero, 0xA90($s2)
    sh $zero, 0xA92($s2)
    jal ViewFadeById
     sw $v0, 0xB8C($s2)
    addu $a0, $s2, $zero
    jal RiderSetPart
     li $a1, 0xC
5:
    addu $a0, $s2, $zero
6:
    li $a1, 0x3
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x7C($sp)
    lw $s6, 0x78($sp)
    lw $s5, 0x74($sp)
    lw $s4, 0x70($sp)
    lw $s3, 0x6C($sp)
    lw $s2, 0x68($sp)
    lw $s1, 0x64($sp)
    lw $s0, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 820B58B8 HurtSetDown
# WHAT IT DOES: Sets a rider down that is put back on the course.
# HOW: It sinks evenly for its frames, then rides on.
# Entry: the rider. Exit: 1 when it rides on, else 0.
.section .text.HurtSetDown, "ax", @progbits
.globl HurtSetDown
HurtSetDown:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0xB8C($s0)
    addiu $v0, $v0, -0x1
    beq $v0, $zero, 1f
     sw $v0, 0xB8C($s0)
    lw $v0, 0x438($s0)
    li $v1, 0x8
    sw $v1, 0xB88($s0)
    lui $v1, 0xFFFF                      # 0xFFFF0000
    addu $v0, $v0, $v1
    jal BodyStraighten
     sw $v0, 0x438($s0)
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
    addu $a0, $s0, $zero
    li $a1, 0x3
    jal RiderFaceSet
     addu $a2, $zero, $zero
    j 2f
     addu $v0, $zero, $zero
1:
    sw $zero, 0xB88($s0)
    jal RiderRideOn
     addu $a0, $s0, $zero
    li $v0, 0x1
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B5938 HurtGetUpLate
# WHAT IT DOES: Lets a rider get up that was thrown far.
# HOW: As HurtGetUp, with its own motion, which starts without a passage.
# Entry: the rider. Exit: 0.
.section .text.HurtGetUpLate, "ax", @progbits
.globl HurtGetUpLate
HurtGetUpLate:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 2f
     li $v1, 0xF
    lbu $v0, 0xBBF($s0)
    lw $a0, 0x450($s0)
    sw $zero, 0xB88($s0)
    sw $v1, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    blez $a0, 1f
     sb $v0, 0xBBF($s0)
    sw $zero, 0x450($s0)
1:
    ori $v0, $zero, 0xFFFF
    sh $v0, 0xA8C($s0)
2:
    lw $v1, 0xB8C($s0)
    beq $v1, $zero, 3f
     addiu $v1, $v1, -0x1
    lw $v0, 0xB84($s0)
    sw $v1, 0xB8C($s0)
    ori $v0, $v0, 0x40
    sw $v0, 0xB84($s0)
3:
    jal CourseWayAt
     addu $a0, $s0, $zero
    lhu $a2, 0xA94($s0)
    subu $v0, $v0, $a2
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 4f
     addu $a1, $v1, $zero
    ori $a1, $v1, 0xE000
4:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x101
    beql $v0, $zero, 5f
     li $a1, 0x100
5:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x100
    bnel $v0, $zero, 6f
     li $a1, -0x100
6:
    lw $v1, 0x450($s0)
    addu $a0, $s0, $zero
    addu $v0, $a2, $a1
    sh $v0, 0xA94($s0)
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addiu $v1, $v1, -0x6000
    jal BodyStraighten
     sw $v1, 0x450($s0)
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x10
    beq $v0, $zero, 7f
     addu $v0, $zero, $zero
    jal RiderRideOn
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
7:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B5A40 HurtParachute
# WHAT IT DOES: Lets a rider float down on a parachute.
# HOW: Up at first, and the parachute opens at the top. From there it sinks slowly, a little faster when its player moves the stick or presses
#   something, and turns round and round. On the ground, after five frames, it gets up.
# Entry: the rider. Exit: 0.
.section .text.HurtParachute, "ax", @progbits
.globl HurtParachute
HurtParachute:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 1f
     addiu $v0, $v0, 0x1
    lw $v1, 0xB84($s0)
    sb $v0, 0xBBF($s0)
    lui $v0, 0xA                         # 0x000A0000
    sw $v0, 0x450($s0)
    li $v0, 0x20
    sw $v0, 0xB88($s0)
    li $v0, 0x5
    sw $v0, 0xB8C($s0)
    ori $v0, $zero, 0xFFFF
    sh $v0, 0xA8C($s0)
    ori $v1, $v1, 0x20
    sw $v1, 0xB84($s0)
1:
    lw $v1, 0x450($s0)
    blez $v1, 2f
     li $v0, -0x8000
    j 4f
     addu $v0, $v1, $v0
2:
    lbu $v1, 0xBBF($s0)
    li $v0, 0x1
    bne $v1, $v0, 3f
     nop
    jal LyingModelMake
     addu $a0, $s0, $zero
    beq $v0, $zero, 3f
     nop
    lbu $v0, 0xBBF($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
3:
    lw $v0, 0x450($s0)
    addu $a0, $s0, $zero
    addiu $v0, $v0, -0x800
    jal RiderStruggle
     sw $v0, 0x450($s0)
    li $v1, 0x1
    beq $v0, $v1, 5f
     nop
    lw $v0, 0x450($s0)
    addiu $v0, $v0, 0x100
4:
    sw $v0, 0x450($s0)
5:
    lw $v0, 0x44C($s0)
    addu $a0, $s0, $zero
    lw $a1, 0x454($s0)
    sra $v1, $v0, 6
    subu $v0, $v0, $v1
    sw $v0, 0x44C($s0)
    sra $v0, $a1, 6
    subu $a1, $a1, $v0
    jal BodyStraightenInAir
     sw $a1, 0x454($s0)
    lhu $v0, 0xA94($s0)
    addu $a0, $s0, $zero
    addiu $v0, $v0, 0x40
    jal RiderMoveFreely
     sh $v0, 0xA94($s0)
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x9
    lw $v0, 0xB8C($s0)
    beq $v0, $zero, 6f
     addiu $v0, $v0, -0x1
    bne $v0, $zero, 7f
     sw $v0, 0xB8C($s0)
6:
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 8f
     addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0x4
7:
    addu $a0, $s0, $zero
8:
    li $a1, 0x3
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B5B90 HurtHeld
# WHAT IT DOES: Holds a rider fast on the spot.
# HOW: Something is put round it. It drops out after thirty frames, sooner when its player moves the stick or presses something, and at once
#   when what holds it has gone.
# Entry: the rider. Exit: 0.
.section .text.HurtHeld, "ax", @progbits
.globl HurtHeld
HurtHeld:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 2f
     addiu $v0, $v0, 0x1
    lw $v1, 0x450($s0)
    blez $v1, 1f
     sb $v0, 0xBBF($s0)
    sw $zero, 0x450($s0)
1:
    addu $a0, $s0, $zero
    lw $v1, 0xB84($s0)
    lbu $a2, 0xBCE($s0)
    li $a1, 0xE
    li $v0, 0x40
    sw $v0, 0xB88($s0)
    li $v0, 0x1E
    sw $v0, 0xB8C($s0)
    ori $v0, $zero, 0xFFFF
    sh $v0, 0xA8C($s0)
    ori $v1, $v1, 0x20
    andi $a2, $a2, 0xFE
    sw $v1, 0xB84($s0)
    jal RiderMoveOnce
     sb $a2, 0xBCE($s0)
2:
    lbu $v1, 0xBBF($s0)
    li $v0, 0x1
    bne $v1, $v0, 3f
     nop
    jal EnclosingModelMake
     addu $a0, $s0, $zero
    lbu $v0, 0xBBF($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
3:
    lw $v0, 0x450($s0)
    addu $a0, $s0, $zero
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addiu $v0, $v0, -0x6000
    jal BodyStraighten
     sw $v0, 0x450($s0)
    jal RiderMoveFreely
     addu $a0, $s0, $zero
    lbu $v0, 0xBCE($s0)
    andi $v0, $v0, 0x1
    bnel $v0, $zero, 4f
     sw $zero, 0xB8C($s0)
4:
    lw $v0, 0xB8C($s0)
    bne $v0, $zero, 5f
     addu $a0, $s0, $zero
    jal RumbleStart
     li $a1, 0x4
    addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0x10
    j 7f
     addu $a0, $s0, $zero
5:
    jal RiderStruggle
     addu $a0, $s0, $zero
    lw $v1, 0xB8C($s0)
    subu $v1, $v1, $v0
    bgez $v1, 6f
     sw $v1, 0xB8C($s0)
    sw $zero, 0xB8C($s0)
6:
    addu $a0, $s0, $zero
7:
    li $a1, 0x3
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B5CB8 HurtDrop
# WHAT IT DOES: Drops a rider that was held or carried up.
# HOW: As HurtThrownFar after its first frame, but the ground has no say in the speed.
# Entry: the rider. Exit: 0.
.section .text.HurtDrop, "ax", @progbits
.globl HurtDrop
HurtDrop:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v1, 0xB84($s0)
    lw $a1, 0x450($s0)
    lw $a2, 0x44C($s0)
    li $v0, 0x1
    sw $v0, 0xB88($s0)
    ori $v1, $v1, 0x20
    addiu $a1, $a1, -0x6000
    sw $v1, 0xB84($s0)
    lw $v1, 0x454($s0)
    sra $v0, $a2, 6
    subu $a2, $a2, $v0
    sw $a1, 0x450($s0)
    sw $a2, 0x44C($s0)
    sra $v0, $v1, 6
    subu $v1, $v1, $v0
    jal BodyStraighten
     sw $v1, 0x454($s0)
    jal RiderMoveFreely
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0xE
    beq $v0, $zero, 1f
     addu $a0, $s0, $zero
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 2f
     li $a1, 0x3
    addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0x8
    addu $a0, $s0, $zero
1:
    li $a1, 0x3
2:
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B5D68 HurtWrapped
# WHAT IT DOES: Lets a rider go on with something wrapped round it.
# HOW: It slides down the course as usual but cannot steer. It is free after 120 frames, sooner when its player moves the stick or presses something.
# Entry: the rider. Exit: 0.
.section .text.HurtWrapped, "ax", @progbits
.globl HurtWrapped
HurtWrapped:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 1f
     li $v1, 0x78
    lbu $v0, 0xBBF($s0)
    sw $v1, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
1:
    lbu $v1, 0xBBF($s0)
    li $v0, 0x1
    bne $v1, $v0, 2f
     nop
    jal HeldModelMake
     addu $a0, $s0, $zero
    beq $v0, $zero, 2f
     nop
    lbu $v0, 0xBBF($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
2:
    lw $v1, 0x450($s0)
    lw $a1, 0xAB8($s0)
    addu $a0, $s0, $zero
    li $v0, 0x80
    sw $v0, 0xB88($s0)
    subu $v1, $v1, $a1
    jal BodyStraighten
     sw $v1, 0x450($s0)
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 3f
     addu $a0, $s0, $zero
    lw $v0, 0x44C($s0)
    lw $a0, 0x454($s0)
    sra $v1, $v0, 7
    subu $v0, $v0, $v1
    sw $v0, 0x44C($s0)
    sra $v0, $a0, 7
    subu $a0, $a0, $v0
    j 4f
     sw $a0, 0x454($s0)
3:
    lw $a3, 0xAB0($s0)
    li $a1, 0x200
    jal BoardFriction
     li $a2, 0x200
4:
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     addu $a1, $zero, $zero
    lw $v0, 0xB8C($s0)
    bne $v0, $zero, 5f
     addu $a0, $s0, $zero
    sw $zero, 0xB88($s0)
    jal RumbleStart
     li $a1, 0x4
    jal RiderRideOn
     addu $a0, $s0, $zero
    j 7f
     addu $v0, $zero, $zero
5:
    jal RiderStruggle
     addu $a0, $s0, $zero
    lw $v1, 0xB8C($s0)
    subu $v1, $v1, $v0
    bgez $v1, 6f
     sw $v1, 0xB8C($s0)
    sw $zero, 0xB8C($s0)
6:
    addu $v0, $zero, $zero
7:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B5E90 HurtSlideOn
# WHAT IT DOES: Slides a rider down the course that something has made fall.
# HOW: As HurtSlide, without the snow it throws up, and it may come to a stop.
# Entry: the rider. Exit: 0.
.section .text.HurtSlideOn, "ax", @progbits
.globl HurtSlideOn
HurtSlideOn:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 1f
     li $v1, 0x1E
    lbu $v0, 0xBBF($s0)
    sw $v1, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
1:
    lw $v0, 0xB84($s0)
    lw $v1, 0x450($s0)
    ori $v0, $v0, 0x60
    sw $v0, 0xB84($s0)
    lw $a0, 0xB84($s0)
    li $v0, 0x102
    addiu $v1, $v1, -0x6000
    sw $v0, 0xB88($s0)
    andi $a0, $a0, 0x1
    beq $a0, $zero, 2f
     sw $v1, 0x450($s0)
    lw $v0, 0x44C($s0)
    lw $a0, 0x454($s0)
    sra $v1, $v0, 5
    subu $v0, $v0, $v1
    sw $v0, 0x44C($s0)
    sra $v0, $a0, 5
    subu $a0, $a0, $v0
    j 3f
     sw $a0, 0x454($s0)
2:
    addu $a0, $s0, $zero
    li $a1, 0x100
    li $a2, 0x100
    jal BoardFriction
     li $a3, 0x100
3:
    lw $a0, 0x44C($s0)
    lw $a1, 0x454($s0)
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    lw $v1, 0xB84($s0)
    andi $v1, $v1, 0x2
    beq $v1, $zero, 4f
     sh $v0, 0xA94($s0)
    addiu $v0, $v0, 0x1000
    sh $v0, 0xA94($s0)
4:
    jal BodyStraighten
     addu $a0, $s0, $zero
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     li $a1, 0xC
    lw $v0, 0xB8C($s0)
    bne $v0, $zero, 5f
     addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0x2
    j 7f
     addu $a0, $s0, $zero
5:
    jal RiderStruggle
     addu $a0, $s0, $zero
    lw $v1, 0xB8C($s0)
    subu $v1, $v1, $v0
    bgez $v1, 6f
     sw $v1, 0xB8C($s0)
    sw $zero, 0xB8C($s0)
6:
    addu $a0, $s0, $zero
7:
    li $a1, 0x3
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B5FC4 HurtBlownAway
# WHAT IT DOES: Blows a rider away.
# HOW: The speed is the blow's, but no more than a limit, and high up. Bits of something fly off in about every second frame. On the ground
#   after the motion it slides on.
# Entry: the rider. Exit: 0.
.section .text.HurtBlownAway, "ax", @progbits
.globl HurtBlownAway
HurtBlownAway:
    addiu $sp, $sp, -0x38
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lbu $v1, 0xBBF($s2)
    bne $v1, $zero, 2f
     lui $a3, 0xFFFF                      # 0xFFFF0000
    lw $v0, 0xAC8($s2)
    sw $v0, 0x44C($s2)
    lw $v0, 0x44C($s2)
    mult $v0, $v0
    lw $v0, 0xAD0($s2)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    addiu $v1, $v1, 0x1
    mfhi $t0
    mflo $t1
    sw $t0, 0x18($sp)
    sw $t1, 0x1C($sp)
    sb $v1, 0xBBF($s2)
    sw $v0, 0x454($s2)
    lw $t0, 0x18($sp)
    lw $t1, 0x1C($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    addu $v1, $v0, $zero
    lui $s3, 0x6                         # 0x00060000
    slt $v0, $s3, $v1
    beq $v0, $zero, 1f
     addu $s1, $v1, $zero
    lw $v0, 0x44C($s2)
    mult $v0, $s3
    sra $s0, $v1, 31
    addu $a2, $s0, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    lw $a0, 0x454($s2)
    mult $a0, $s3
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $v1, 0x44C($s2)
    sw $v1, 0x454($s2)
1:
    lui $v0, 0x9                         # 0x00090000
    sw $v0, 0x450($s2)
    ori $v0, $zero, 0xFFFF
    sh $v0, 0xA8C($s2)
    lui $a3, 0xFFFF                      # 0xFFFF7000
2:
    ori $a3, $a3, 0x7000
    lw $v1, 0xB84($s2)
    lw $a1, 0x450($s2)
    lw $a2, 0x44C($s2)
    addu $a0, $s2, $zero
    li $v0, 0x200
    sw $v0, 0xB88($s2)
    ori $v1, $v1, 0x20
    addu $a1, $a1, $a3
    sw $v1, 0xB84($s2)
    lw $v1, 0x454($s2)
    sra $v0, $a2, 6
    subu $a2, $a2, $v0
    sw $a1, 0x450($s2)
    sw $a2, 0x44C($s2)
    sra $v0, $v1, 6
    subu $v1, $v1, $v0
    jal BodyStraighten
     sw $v1, 0x454($s2)
    jal RiderMoveFreely
     addu $a0, $s2, $zero
    addu $a0, $s2, $zero
    jal RiderMoveOnce
     li $a1, 0x9
    beq $v0, $zero, 3f
     nop
    lw $v0, 0xB84($s2)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 3f
     addu $a0, $s2, $zero
    jal RiderSetPart
     li $a1, 0x14
3:
    jal RandomNext
     nop
    andi $v0, $v0, 0x1
    beq $v0, $zero, 4f
     addu $a0, $s2, $zero
    jal RiderPuffMakeStar
     addu $a0, $s2, $zero
    addu $a0, $s2, $zero
4:
    li $a1, 0x3
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 820B6194 HurtBlownSlide
# WHAT IT DOES: Slides a rider down the course that was blown away.
# HOW: As HurtSlideOn, and the bits still fly.
# Entry: the rider. Exit: 0.
.section .text.HurtBlownSlide, "ax", @progbits
.globl HurtBlownSlide
HurtBlownSlide:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 1f
     li $v1, 0x1E
    lbu $v0, 0xBBF($s0)
    sw $v1, 0xB8C($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
1:
    lw $v0, 0xB84($s0)
    lw $v1, 0x450($s0)
    ori $v0, $v0, 0x60
    sw $v0, 0xB84($s0)
    lw $a0, 0xB84($s0)
    li $v0, 0x202
    addiu $v1, $v1, -0x6000
    sw $v0, 0xB88($s0)
    andi $a0, $a0, 0x1
    beq $a0, $zero, 2f
     sw $v1, 0x450($s0)
    lw $v0, 0x44C($s0)
    lw $a0, 0x454($s0)
    sra $v1, $v0, 5
    subu $v0, $v0, $v1
    sw $v0, 0x44C($s0)
    sra $v0, $a0, 5
    subu $a0, $a0, $v0
    j 3f
     sw $a0, 0x454($s0)
2:
    addu $a0, $s0, $zero
    li $a1, 0x100
    li $a2, 0x100
    jal BoardFriction
     li $a3, 0x100
3:
    lw $a0, 0x44C($s0)
    lw $a1, 0x454($s0)
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    lw $v1, 0xB84($s0)
    andi $v1, $v1, 0x2
    beq $v1, $zero, 4f
     sh $v0, 0xA94($s0)
    addiu $v0, $v0, 0x1000
    sh $v0, 0xA94($s0)
4:
    jal BodyStraighten
     addu $a0, $s0, $zero
    jal RiderMove
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     li $a1, 0xC
    lw $v0, 0xB8C($s0)
    bne $v0, $zero, 5f
     addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0x2
    j 6f
     nop
5:
    jal RiderStruggle
     addu $a0, $s0, $zero
    lw $v1, 0xB8C($s0)
    subu $v1, $v1, $v0
    bgez $v1, 6f
     sw $v1, 0xB8C($s0)
    sw $zero, 0xB8C($s0)
6:
    jal RandomNext
     nop
    andi $v0, $v0, 0x1
    beq $v0, $zero, 7f
     addu $a0, $s0, $zero
    jal RiderPuffMakeStar
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
7:
    li $a1, 0x3
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B62E4 HurtCarriedUp
# WHAT IT DOES: Carries a rider up into the air.
# HOW: Something takes hold of it, and it rises faster and faster, turning. Fast enough, it is let go and drops, and loses one of its two
#   items: either one when it has both.
# Entry: the rider. Exit: 0.
.section .text.HurtCarriedUp, "ax", @progbits
.globl HurtCarriedUp
HurtCarriedUp:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 1f
     addiu $v0, $v0, 0x1
    li $a1, 0xE
    sb $v0, 0xBBF($s0)
    ori $v0, $zero, 0x8000
    sw $v0, 0xB8C($s0)
    ori $v0, $zero, 0xFFFF
    jal RiderMoveOnce
     sh $v0, 0xA8C($s0)
1:
    lbu $v1, 0xBBF($s0)
    li $v0, 0x1
    bne $v1, $v0, 2f
     nop
    jal WhirlingModelMake
     addu $a0, $s0, $zero
    beq $v0, $zero, 2f
     nop
    lbu $v0, 0xBBF($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
2:
    lw $v1, 0xB84($s0)
    lw $a2, 0xB8C($s0)
    lw $a1, 0xB8C($s0)
    addu $a0, $s0, $zero
    li $v0, 0x400
    sw $v0, 0xB88($s0)
    ori $v0, $zero, 0x8000
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    ori $v1, $v1, 0x20
    addu $a1, $a1, $v0
    sw $v1, 0xB84($s0)
    sw $a2, 0x450($s0)
    jal BodyStraightenInAir
     sw $a1, 0xB8C($s0)
    lhu $v0, 0xA94($s0)
    addu $a0, $s0, $zero
    addiu $v0, $v0, 0x200
    jal RiderMoveFreely
     sh $v0, 0xA94($s0)
    lw $v1, 0xB8C($s0)
    lui $v0, 0x7                         # 0x0007FFFF
    ori $v0, $v0, 0xFFFF
    slt $v0, $v0, $v1
    beq $v0, $zero, 10f
     addu $a0, $s0, $zero
    lbu $v0, 0xBD4($s0)
    beq $v0, $zero, 4f
     nop
    lbu $v0, 0xBD2($s0)
    beq $v0, $zero, 6f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0x1
    beq $v0, $zero, 3f
     addiu $a0, $s0, 0x434
    lhu $a1, 0xB94($s0)
    lbu $v0, 0xBD2($s0)
    j 5f
     addiu $a2, $s0, 0x44C
3:
    lhu $a1, 0xB94($s0)
    lbu $v0, 0xBD4($s0)
    j 7f
     addiu $a2, $s0, 0x44C
4:
    lbu $v0, 0xBD2($s0)
    beq $v0, $zero, 6f
     addiu $a0, $s0, 0x434
    lhu $a1, 0xB94($s0)
    addiu $a2, $s0, 0x44C
5:
    addu $a3, $zero, $zero
    jal DroppedItemMake
     sw $v0, 0x10($sp)
    beq $v0, $zero, 9f
     addu $a0, $s0, $zero
    sb $zero, 0xBD2($s0)
    j 9f
     sb $zero, 0xBD3($s0)
6:
    lbu $v0, 0xBD4($s0)
    beq $v0, $zero, 8f
     addiu $a0, $s0, 0x434
    lhu $a1, 0xB94($s0)
    addiu $a2, $s0, 0x44C
7:
    li $a3, 0x1
    jal DroppedItemMake
     sw $v0, 0x10($sp)
    bnel $v0, $zero, 8f
     sb $zero, 0xBD4($s0)
8:
    addu $a0, $s0, $zero
9:
    jal RiderSetPart
     li $a1, 0x10
    addu $a0, $s0, $zero
10:
    li $a1, 0x3
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B6488 HurtFlattened
# WHAT IT DOES: Flattens a rider.
# HOW: A row of sizes, each with its frames, says how flat it is; a time of -1 ends it, and the rider gets up. Moving the stick or pressing
#   something shortens each.
# Entry: the rider. Exit: 0.
.section .text.HurtFlattened, "ax", @progbits
.globl HurtFlattened
HurtFlattened:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 1f
     addiu $v0, $v0, 0x1
    li $a1, 0xB
    sb $v0, 0xBBF($s0)
    ori $v0, $zero, 0xFFFF
    sw $zero, 0xB8C($s0)
    sw $zero, 0x450($s0)
    jal RiderMoveOnce
     sh $v0, 0xA8C($s0)
    addiu $a0, $s0, 0x434
    jal SoundAt
     li $a1, 0x34
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 1f
     addu $a0, $s0, $zero
    lbu $a1, 0xBCC($s0)
    jal RiderRingMakeGround
     andi $a1, $a1, 0xF
1:
    lw $v0, 0xB8C($s0)
    bne $v0, $zero, 2f
     nop
    lbu $v0, 0xBC0($s0)
    lbu $v1, 0xBC0($s0)
    sll $v0, $v0, 2
    lui $at, %hi(flat_sizes)
    addu $at, $at, $v0
    lh $v0, %lo(flat_sizes)($at)
    sll $v1, $v1, 2
    sw $v0, 0xB8C($s0)
    lbu $v0, 0xBC0($s0)
    lui $at, %hi(flat_sizes+0x2)
    addu $at, $at, $v1
    lhu $v1, %lo(flat_sizes+0x2)($at)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBC0($s0)
    j 3f
     sh $v1, 0xB9E($s0)
2:
    jal RiderStruggle
     addu $a0, $s0, $zero
    lw $v1, 0xB8C($s0)
    subu $v1, $v1, $v0
    bgez $v1, 3f
     sw $v1, 0xB8C($s0)
    sw $zero, 0xB8C($s0)
3:
    lw $v1, 0xB84($s0)
    lw $a1, 0x450($s0)
    addu $a0, $s0, $zero
    li $v0, 0x10
    sw $v0, 0xB88($s0)
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    ori $v1, $v1, 0x40
    addiu $a1, $a1, -0x6000
    sw $v1, 0xB84($s0)
    jal BodyStraighten
     sw $a1, 0x450($s0)
    jal RiderMoveFreely
     addu $a0, $s0, $zero
    lw $v1, 0xB8C($s0)
    li $v0, -0x1
    bne $v1, $v0, 4f
     addu $a0, $s0, $zero
    sw $zero, 0xB88($s0)
    jal RiderSetPart
     li $a1, 0x4
    addu $a0, $s0, $zero
4:
    li $a1, 0x3
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
