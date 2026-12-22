# How the figures of the story scenes move: walking to a place, turning on the
# spot, sliding, circling, falling and growing. A scene's script starts one of
# these motions, and each frame runs a step of it.

.set noreorder
.set noat
.set nomacro

# @routine 860B6610 ActorMotionFrames
# WHAT IT DOES: Tells how many frames a figure's motion takes in all. Nothing is known to call it.
# HOW: Reads it.
# Entry: the motion. Exit: the frames.
.section .text.ActorMotionFrames, "ax", @progbits
.globl ActorMotionFrames
ActorMotionFrames:
    jr $ra
     lh $v0, 0x86($a0)

# @routine 860B6618 ActorTurnDistance
# WHAT IT DOES: Tells how far it is from one turn to another.
# HOW: Way 0 takes the shorter side, 1 always goes up, -1 always goes down; any other way gives the plain difference, 0 to 0x1FFF.
# Entry: the motion (not used), the way, the turn to reach, the turn to start at. Exit: the signed distance, 0x2000 for a full turn.
.section .text.ActorTurnDistance, "ax", @progbits
.globl ActorTurnDistance
ActorTurnDistance:
    andi $a2, $a2, 0x1FFF
    andi $a3, $a3, 0x1FFF
    subu $v0, $a2, $a3
    andi $a0, $v0, 0x1FFF
    addu $v1, $a0, $zero
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    beq $a1, $zero, 2f
     addu $t0, $v0, $zero
    bgtz $a1, 1f
     li $v0, 0x1
    li $v0, -0x1
    beql $a1, $v0, 4f
     slt $v0, $a2, $a3
    j 7f
     sll $v0, $v1, 16
1:
    beq $a1, $v0, 3f
     slt $v0, $a3, $a2
    j 7f
     sll $v0, $v1, 16
2:
    slti $v0, $a0, 0x1001
    bne $v0, $zero, 7f
     sll $v0, $v1, 16
    slt $v0, $a3, $a2
    bne $v0, $zero, 5f
     addiu $v0, $a3, 0x2000
    j 6f
     addu $v1, $t0, $zero
3:
    bne $v0, $zero, 6f
     addu $v1, $t0, $zero
    j 5f
     addiu $v0, $a3, -0x2000
4:
    bne $v0, $zero, 6f
     addu $v1, $t0, $zero
    addiu $v0, $a3, 0x2000
5:
    subu $v1, $a2, $v0
6:
    sll $v0, $v1, 16
7:
    jr $ra
     sra $v0, $v0, 16

# @routine 860B66B4 ActorMotionClear
# WHAT IT DOES: Clears a figure's motion.
# HOW: Everything to 0, the size to 1, the shape to no turn.
# Entry: the motion. Exit: nothing.
.section .text.ActorMotionClear, "ax", @progbits
.globl ActorMotionClear
ActorMotionClear:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a0, $s0, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    sw $ra, 0x14($sp)
    jal memcpy
     li $a2, 0x20
    lui $v0, 0x1                         # 0x00010000
    sb $zero, 0x0($s0)
    sw $zero, 0x24($s0)
    sw $zero, 0x28($s0)
    sw $zero, 0x2C($s0)
    sw $zero, 0x30($s0)
    sw $zero, 0x34($s0)
    sw $zero, 0x38($s0)
    sw $zero, 0x3C($s0)
    sw $zero, 0x40($s0)
    sw $zero, 0x44($s0)
    sw $v0, 0x54($s0)
    sw $v0, 0x58($s0)
    sw $v0, 0x5C($s0)
    sw $v0, 0x60($s0)
    sw $v0, 0x64($s0)
    sw $v0, 0x68($s0)
    sw $zero, 0x6C($s0)
    sw $zero, 0x70($s0)
    sw $zero, 0x74($s0)
    sh $zero, 0x78($s0)
    sh $zero, 0x7A($s0)
    sh $zero, 0x7C($s0)
    sh $zero, 0x84($s0)
    sh $zero, 0x86($s0)
    sh $zero, 0x80($s0)
    sh $zero, 0x82($s0)
    sb $zero, 0x1($s0)
    sh $zero, 0x88($s0)
    sh $zero, 0x8E($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B6760 ActorShapeMake
# WHAT IT DOES: Makes the matrix a figure is drawn with from its turns, size and place.
# HOW: Roll, then turn, then pitch, all under the scale. While it leans in a slide the lean takes the roll's place, on the side it turns to.
# Entry: the motion. Exit: nothing; motion->shape is set.
.section .text.ActorShapeMake, "ax", @progbits
.globl ActorShapeMake
ActorShapeMake:
    addiu $sp, $sp, -0xE8
    sw $s2, 0xE0($sp)
    addu $s2, $a0, $zero
    addiu $a0, $sp, 0x10
    sw $s0, 0xD8($sp)
    lui $s0, %hi(identity_matrix)
    addiu $s0, $s0, %lo(identity_matrix)
    addu $a1, $s0, $zero
    li $a2, 0x20
    sw $ra, 0xE4($sp)
    jal memcpy
     sw $s1, 0xDC($sp)
    addiu $a0, $sp, 0x30
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    addiu $a0, $sp, 0x50
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    addiu $a0, $sp, 0x70
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    addiu $a0, $sp, 0x90
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    addiu $a0, $sp, 0xB0
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    lh $v0, 0x8E($s2)
    addu $a1, $zero, $zero
    beq $v0, $zero, 2f
     addu $v1, $v0, $zero
    lh $v0, 0x8A($s2)
    bgez $v0, 1f
     nop
    j 3f
     addu $a1, $v1, $zero
1:
    bgtzl $v0, 3f
     subu $a1, $zero, $v1
    j 4f
     addiu $s0, $sp, 0x30
2:
    lhu $a1, 0x82($s2)
3:
    addiu $s0, $sp, 0x30
4:
    addu $a0, $s0, $zero
    jal TurnZ
     andi $a1, $a1, 0xFFFF
    lhu $a1, 0x78($s2)
    jal TurnY
     addiu $a0, $sp, 0x10
    lhu $a1, 0x80($s2)
    addiu $s1, $sp, 0x50
    jal TurnX
     addu $a0, $s1, $zero
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    addiu $s0, $sp, 0x90
    jal XformJoin
     addu $a2, $s0, $zero
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    addiu $s1, $sp, 0x70
    jal XformJoin
     addu $a2, $s1, $zero
    lw $v0, 0x54($s2)
    bgez $v0, 5f
     addiu $s0, $sp, 0xB0
    addiu $v0, $v0, 0x7
5:
    lw $v1, 0x58($s2)
    sll $v0, $v0, 13
    bgez $v1, 6f
     sra $a1, $v0, 16
    addiu $v1, $v1, 0x7
6:
    lw $a3, 0x5C($s2)
    sll $v0, $v1, 13
    bgez $a3, 7f
     sra $a2, $v0, 16
    addiu $a3, $a3, 0x7
7:
    addu $a0, $s0, $zero
    sll $a3, $a3, 13
    jal TurnScale
     sra $a3, $a3, 16
    addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    jal XformJoin
     addiu $a2, $s2, 0x4
    lw $v0, 0x24($s2)
    lw $v1, 0x28($s2)
    lw $a0, 0x2C($s2)
    sw $v0, 0x18($s2)
    sw $v1, 0x1C($s2)
    sw $a0, 0x20($s2)
    lw $ra, 0xE4($sp)
    lw $s2, 0xE0($sp)
    lw $s1, 0xDC($sp)
    lw $s0, 0xD8($sp)
    jr $ra
     addiu $sp, $sp, 0xE8

# @routine 860B68F4 ActorSizeSet
# WHAT IT DOES: Gives a figure a size at once. Nothing is known to call it.
# HOW: Sets the size and the size it grows to.
# Entry: the motion, the size along x, y and z, 0x10000 for 1. Exit: nothing.
.section .text.ActorSizeSet, "ax", @progbits
.globl ActorSizeSet
ActorSizeSet:
    sw $a1, 0x60($a0)
    sw $a1, 0x54($a0)
    sw $a2, 0x64($a0)
    sw $a2, 0x58($a0)
    sw $a3, 0x68($a0)
    jr $ra
     sw $a3, 0x5C($a0)

# @routine 860B6910 ActorMoveByPad
# WHAT IT DOES: Lets a controller move a figure about, as someone building a scene would. Nothing is known to call it.
# HOW: The stick moves it as seen from the view. With Z it turns, with R it rises, with L it tilts; Z and R put height and tilt back, L, R and Z turn it by a quarter.
# Entry: the motion, the view. Exit: nothing.
.section .text.ActorMoveByPad, "ax", @progbits
.globl ActorMoveByPad
ActorMoveByPad:
    lui $v0, %hi(pads_held)
    lw $v0, %lo(pads_held)($v0)
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    li $v1, 0x30
    andi $v0, $v0, 0x30
    bne $v0, $v1, 1f
     sw $ra, 0x18($sp)
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x2000
    beq $v0, $zero, 1f
     nop
    lhu $v0, 0x78($s1)
    addiu $v0, $v0, 0x800
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x78($s1)
    j 6f
     sh $v0, 0x7A($s1)
1:
    lui $a0, %hi(pads_held)
    lw $a0, %lo(pads_held)($a0)
    li $v0, 0x2010
    andi $v1, $a0, 0x2010
    bne $v1, $v0, 2f
     andi $v0, $a0, 0x2000
    sw $zero, 0x28($s1)
    sh $zero, 0x80($s1)
    j 6f
     sh $zero, 0x82($s1)
2:
    beq $v0, $zero, 3f
     andi $v0, $a0, 0x10
    lui $v0, %hi(pads_stick_x)
    lb $v0, %lo(pads_stick_x)($v0)
    lhu $v1, 0x78($s1)
    sll $v0, $v0, 2
    subu $v1, $v1, $v0
    j 6f
     sh $v1, 0x78($s1)
3:
    beq $v0, $zero, 4f
     andi $v0, $a0, 0x20
    lui $v0, %hi(pads_stick_y)
    lb $v0, %lo(pads_stick_y)($v0)
    lw $v1, 0x28($s1)
    sll $v0, $v0, 12
    addu $v1, $v1, $v0
    j 6f
     sw $v1, 0x28($s1)
4:
    beq $v0, $zero, 5f
     nop
    lui $v0, %hi(pads_stick_y)
    lb $v0, %lo(pads_stick_y)($v0)
    lhu $v1, 0x80($s1)
    sll $v0, $v0, 2
    addu $v1, $v1, $v0
    sh $v1, 0x80($s1)
    lui $v0, %hi(pads_stick_x)
    lb $v0, %lo(pads_stick_x)($v0)
    lhu $v1, 0x82($s1)
    sll $v0, $v0, 2
    addu $v1, $v1, $v0
    j 6f
     sh $v1, 0x82($s1)
5:
    lh $a0, 0x22($s0)
    jal Sine
     nop
    lh $a0, 0x22($s0)
    jal Cosine
     sll $s0, $v0, 2
    lui $a0, %hi(pads_stick_x)
    lb $a0, %lo(pads_stick_x)($a0)
    sll $v0, $v0, 2
    sra $v0, $v0, 8
    sll $a0, $a0, 4
    mult $v0, $a0
    mflo $a1
    lui $v1, %hi(pads_stick_y)
    lb $v1, %lo(pads_stick_y)($v1)
    sra $s0, $s0, 8
    subu $v1, $zero, $v1
    sll $v1, $v1, 4
    mult $s0, $v1
    mflo $a2
    subu $s0, $zero, $s0
    nop
    mult $s0, $a0
    mflo $s0
    nop
    nop
    mult $v0, $v1
    mflo $v0
    lw $v1, 0x24($s1)
    lw $a0, 0x2C($s1)
    addu $a1, $a1, $a2
    addu $v1, $v1, $a1
    addu $s0, $s0, $v0
    addu $a0, $a0, $s0
    sw $v1, 0x24($s1)
    sw $a0, 0x2C($s1)
6:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B6AB8 ActorTurnStart
# WHAT IT DOES: Sets a figure turning the short way to where it shall look.
# HOW: Pace 0 turns 0x100 a frame, pace 1 0xAA. The turn is put one step back, as the frame's step adds the spin first. Pace 2 leaves the step without a value.
# Entry: the motion, the pace. Exit: nothing.
.section .text.ActorTurnStart, "ax", @progbits
.globl ActorTurnStart
ActorTurnStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    lh $a2, 0x7A($s1)
    lh $a3, 0x78($s1)
    jal ActorTurnDistance
     addu $a1, $zero, $zero
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    sll $s0, $s0, 16
    sra $s0, $s0, 16
    li $v0, 0x1
    beq $s0, $v0, 1f
     slti $v0, $s0, 0x2
    beq $v0, $zero, 2f
     nop
    beql $s0, $zero, 2f
     li $s2, 0x100
    j 2f
     nop
1:
    li $s2, 0xAA
2:
    blez $v1, 3f
     nop
    lhu $v0, 0x78($s1)
    sh $s2, 0x7C($s1)
    subu $v0, $v0, $s2
    j 4f
     sh $v0, 0x78($s1)
3:
    bgezl $v1, 4f
     sh $zero, 0x7C($s1)
    lhu $v0, 0x78($s1)
    subu $v1, $zero, $s2
    sh $v1, 0x7C($s1)
    addu $v0, $v0, $s2
    sh $v0, 0x78($s1)
4:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B6B6C ActorTurnStartSlow
# WHAT IT DOES: Sets a figure turning the short way at the slower pace. Nothing is known to call it.
# HOW: As ActorTurnStart with pace 1.
# Entry: the motion. Exit: nothing.
.section .text.ActorTurnStartSlow, "ax", @progbits
.globl ActorTurnStartSlow
ActorTurnStartSlow:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lh $a2, 0x7A($s0)
    lh $a3, 0x78($s0)
    jal ActorTurnDistance
     addu $a1, $zero, $zero
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    blez $v0, 1f
     li $v1, 0xAA
    lhu $v0, 0x78($s0)
    sh $v1, 0x7C($s0)
    addiu $v0, $v0, -0xAA
    j 2f
     sh $v0, 0x78($s0)
1:
    bgezl $v0, 2f
     sh $zero, 0x7C($s0)
    lhu $v0, 0x78($s0)
    li $v1, -0xAA
    sh $v1, 0x7C($s0)
    addiu $v0, $v0, 0xAA
    sh $v0, 0x78($s0)
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B6BDC ActorPutUpright
# WHAT IT DOES: Puts a figure at a place, upright.
# HOW: ActorPut with no pitch and no roll.
# Entry: the motion, the place, the turn. Exit: nothing.
.section .text.ActorPutUpright, "ax", @progbits
.globl ActorPutUpright
ActorPutUpright:
    addiu $sp, $sp, -0x28
    lh $v0, 0x3A($sp)
    sw $ra, 0x20($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal ActorPut
     sw $v0, 0x10($sp)
    lw $ra, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B6C04 ActorPut
# WHAT IT DOES: Puts a figure at a place, at rest.
# HOW: Place and goal are the same, speeds and frames are cleared; its size stays.
# Entry: the motion, the place, the turn, the pitch, the roll. Exit: nothing.
.section .text.ActorPut, "ax", @progbits
.globl ActorPut
ActorPut:
    addiu $sp, $sp, -0x18
    lw $v0, 0x28($sp)
    lhu $v1, 0x2E($sp)
    lhu $t0, 0x32($sp)
    sw $ra, 0x10($sp)
    sw $a1, 0x24($a0)
    sw $a1, 0x30($a0)
    addu $a1, $zero, $zero
    sb $zero, 0x0($a0)
    sw $a2, 0x28($a0)
    sw $a3, 0x2C($a0)
    sw $a2, 0x34($a0)
    sw $a3, 0x38($a0)
    sw $zero, 0x3C($a0)
    sw $zero, 0x40($a0)
    sw $zero, 0x44($a0)
    sw $zero, 0x6C($a0)
    sw $zero, 0x70($a0)
    sw $zero, 0x74($a0)
    sh $zero, 0x7C($a0)
    sh $zero, 0x84($a0)
    sh $zero, 0x86($a0)
    sb $zero, 0x1($a0)
    sh $zero, 0x88($a0)
    sh $zero, 0x8E($a0)
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x78($a0)
    sh $v0, 0x7A($a0)
    sh $v1, 0x80($a0)
    jal ActorTurnStart
     sh $t0, 0x82($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B6C8C ActorWalkEvenly
# WHAT IT DOES: Sends a figure walking to a place. Nothing is known to call it.
# HOW: ActorWalkTo at an even speed.
# Entry: the motion, the model, the place, the frames, the turn when the place is where it stands. Exit: nothing.
.section .text.ActorWalkEvenly, "ax", @progbits
.globl ActorWalkEvenly
ActorWalkEvenly:
    addiu $sp, $sp, -0x30
    lw $t1, 0x40($sp)
    lw $v1, 0x44($sp)
    lw $t0, 0x48($sp)
    li $v0, 0x1
    sw $ra, 0x28($sp)
    sw $zero, 0x1C($sp)
    sw $v0, 0x20($sp)
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    sll $t0, $t0, 16
    sra $t0, $t0, 16
    sw $t1, 0x10($sp)
    sw $v1, 0x14($sp)
    jal ActorWalkTo
     sw $t0, 0x18($sp)
    lw $ra, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B6CD8 ActorWalkTo
# WHAT IT DOES: Sends a figure to a place in a number of frames, looking the way it goes.
# HOW: One frame more than asked, at least 1. How 0 walks at an even speed; how 1 only sets the wished speed, which the real one then follows. A turn of more than a third of the circle is halved by a jump of half a turn, which the caller hides with a turning pose.
# Entry: the motion, the model (not used), the place, the frames, the turn to take when the place is where it stands, how, and how slowly the speed follows. Exit: 0, or 1 or 2 when it was turned round, for the side.
.section .text.ActorWalkTo, "ax", @progbits
.globl ActorWalkTo
ActorWalkTo:
    addiu $sp, $sp, -0x20
    lw $v0, 0x34($sp)
    lw $t1, 0x3C($sp)
    lw $v1, 0x30($sp)
    lhu $t3, 0x3A($sp)
    lbu $t2, 0x43($sp)
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $zero, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    addiu $v0, $v0, 0x1
    addu $t0, $v0, $zero
    sll $v0, $v0, 16
    bgtz $v0, 1f
     addu $s2, $t1, $zero
    li $t0, 0x1
1:
    sw $a2, 0x30($s0)
    sw $a3, 0x34($s0)
    lw $a3, 0x30($s0)
    lw $a1, 0x24($s0)
    lw $a2, 0x34($s0)
    sw $v1, 0x38($s0)
    lw $v1, 0x28($s0)
    lw $a0, 0x38($s0)
    lw $v0, 0x2C($s0)
    sh $t0, 0x84($s0)
    sh $t0, 0x86($s0)
    subu $a3, $a3, $a1
    subu $a1, $a2, $v1
    subu $a2, $a0, $v0
    sll $v0, $t1, 24
    sra $v1, $v0, 24
    bne $v1, $zero, 8f
     sh $zero, 0x8E($s0)
    sll $v0, $t0, 16
    sra $v0, $v0, 16
    div $zero, $a3, $v0
    bne $v0, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $v0, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $a3, $at, 3f
     nop
    break 6
3:
    mflo $a0
    nop
    nop
    div $zero, $a1, $v0
    bne $v0, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $v0, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 5f
     nop
    break 6
5:
    mflo $a1
    nop
    nop
    div $zero, $a2, $v0
    bne $v0, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $v0, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 7f
     nop
    break 6
7:
    mflo $v0
    li $v1, 0x1
    sb $v1, 0x0($s0)
    sw $a0, 0x3C($s0)
    sw $a1, 0x40($s0)
    j 15f
     sw $v0, 0x44($s0)
8:
    li $v0, 0x1
    bne $v1, $v0, 16f
     sltiu $v0, $a3, 0x1
    sll $v0, $t0, 16
    sra $v0, $v0, 16
    div $zero, $a3, $v0
    bne $v0, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $v0, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $a3, $at, 10f
     nop
    break 6
10:
    mflo $a0
    nop
    nop
    div $zero, $a1, $v0
    bne $v0, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $v0, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 12f
     nop
    break 6
12:
    mflo $a1
    nop
    nop
    div $zero, $a2, $v0
    bne $v0, $zero, 13f
     nop
    break 7
13:
    li $at, -0x1
    bne $v0, $at, 14f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 14f
     nop
    break 6
14:
    mflo $v0
    li $v1, 0x5
    sb $v1, 0x0($s0)
    sb $t2, 0x3($s0)
    sw $a0, 0x48($s0)
    sw $a1, 0x4C($s0)
    sw $v0, 0x50($s0)
15:
    sltiu $v0, $a3, 0x1
16:
    sltiu $v1, $a2, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 17f
     addu $a0, $a3, $zero
    j 18f
     sh $t3, 0x7A($s0)
17:
    jal DirectionOfLine
     addu $a1, $a2, $zero
    addiu $v0, $v0, 0x1000
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x7A($s0)
18:
    lh $a2, 0x7A($s0)
    lh $a3, 0x78($s0)
    addu $a0, $s0, $zero
    jal ActorTurnDistance
     addu $a1, $zero, $zero
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    bgez $v1, 19f
     addu $v0, $v1, $zero
    subu $v0, $zero, $v0
19:
    slti $v0, $v0, 0xAAB
    bne $v0, $zero, 20f
     addu $a0, $s0, $zero
    lhu $v0, 0x78($s0)
    li $s1, 0x2
    addiu $v0, $v0, 0x1000
    andi $v0, $v0, 0x1FFF
    blez $v1, 20f
     sh $v0, 0x78($s0)
    li $s1, 0x1
    addu $a0, $s0, $zero
20:
    jal ActorTurnStart
     addu $a1, $zero, $zero
    sll $v0, $s2, 24
    sra $v0, $v0, 24
    li $v1, 0x1
    bne $v0, $v1, 21f
     addu $v0, $s1, $zero
    lhu $v0, 0x7C($s0)
    sh $zero, 0x7C($s0)
    sh $v0, 0x7E($s0)
    addu $v0, $s1, $zero
21:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B6FA4 ActorWalkTurning
# WHAT IT DOES: Sends a figure to a place while it turns evenly to a given way.
# HOW: Way and turn are each shared out over the frames, one more than asked.
# Entry: the motion, the model (not used), the place, the frames, the turn at the end. Exit: 0.
.section .text.ActorWalkTurning, "ax", @progbits
.globl ActorWalkTurning
ActorWalkTurning:
    addiu $sp, $sp, -0x20
    lw $v0, 0x34($sp)
    lw $t1, 0x38($sp)
    lw $v1, 0x30($sp)
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    addiu $v0, $v0, 0x1
    addu $t0, $v0, $zero
    sll $v0, $v0, 16
    bgtz $v0, 1f
     addu $t2, $t1, $zero
    li $t0, 0x1
1:
    sw $a2, 0x30($s1)
    lw $a1, 0x30($s1)
    lw $v0, 0x24($s1)
    sll $s0, $t0, 16
    sra $s0, $s0, 16
    subu $a1, $a1, $v0
    div $zero, $a1, $s0
    bne $s0, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $s0, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 3f
     nop
    break 6
3:
    mflo $a1
    sw $a3, 0x34($s1)
    lw $a0, 0x34($s1)
    lw $v0, 0x28($s1)
    subu $a0, $a0, $v0
    div $zero, $a0, $s0
    bne $s0, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $s0, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $a0, $at, 5f
     nop
    break 6
5:
    mflo $a0
    sw $v1, 0x38($s1)
    lw $v1, 0x38($s1)
    lw $v0, 0x2C($s1)
    subu $v1, $v1, $v0
    div $zero, $v1, $s0
    bne $s0, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $s0, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 7f
     nop
    break 6
7:
    mflo $v1
    lh $a3, 0x78($s1)
    sll $a2, $t1, 16
    sra $a2, $a2, 16
    sh $t0, 0x84($s1)
    sh $t0, 0x86($s1)
    sh $zero, 0x8E($s1)
    sh $t2, 0x7A($s1)
    li $v0, 0x1
    sb $v0, 0x0($s1)
    sw $a1, 0x3C($s1)
    addu $a1, $zero, $zero
    sw $a0, 0x40($s1)
    addu $a0, $s1, $zero
    jal ActorTurnDistance
     sw $v1, 0x44($s1)
    sll $v1, $v0, 16
    sra $v1, $v1, 16
    div $zero, $v1, $s0
    bne $s0, $zero, 8f
     nop
    break 7
8:
    li $at, -0x1
    bne $s0, $at, 9f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 9f
     nop
    break 6
9:
    mflo $v1
    addu $v0, $zero, $zero
    sh $v1, 0x7C($s1)
    sh $v1, 0x7E($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B7128 ActorWalkAndSlide
# WHAT IT DOES: Sends a figure to a place where it slides round to look a last way.
# HOW: It walks as in ActorWalkTo with the slower pace, and the last turn is planned at 0x55 a frame: last_frames before the end it begins.
# Entry: the motion, the model (not used), the place, the frames, the last way, the pose, whether turning has its own pose, how it slows down. Exit: nothing.
.section .text.ActorWalkAndSlide, "ax", @progbits
.globl ActorWalkAndSlide
ActorWalkAndSlide:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lw $v0, 0x2C($sp)
    lw $a0, 0x28($sp)
    lhu $t2, 0x32($sp)
    lhu $t3, 0x36($sp)
    lbu $t4, 0x3B($sp)
    lbu $t5, 0x3F($sp)
    addiu $v0, $v0, 0x1
    addu $t0, $v0, $zero
    sll $v0, $v0, 16
    bgtz $v0, 1f
     sw $ra, 0x14($sp)
    li $t0, 0x1
1:
    sw $a2, 0x30($s0)
    lw $v1, 0x30($s0)
    lw $v0, 0x24($s0)
    subu $t1, $v1, $v0
    sll $v1, $t0, 16
    sra $v1, $v1, 16
    div $zero, $t1, $v1
    bne $v1, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $v1, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $t1, $at, 3f
     nop
    break 6
3:
    mflo $a2
    sw $a3, 0x34($s0)
    lw $a1, 0x34($s0)
    lw $v0, 0x28($s0)
    subu $a1, $a1, $v0
    div $zero, $a1, $v1
    bne $v1, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $v1, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 5f
     nop
    break 6
5:
    mflo $a1
    sw $a0, 0x38($s0)
    lw $a0, 0x38($s0)
    lw $v0, 0x2C($s0)
    subu $a3, $a0, $v0
    div $zero, $a3, $v1
    bne $v1, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $v1, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $a3, $at, 7f
     nop
    break 6
7:
    mflo $v1
    sb $zero, 0x1($s0)
    sh $t0, 0x84($s0)
    sh $t0, 0x86($s0)
    sh $t2, 0x88($s0)
    sh $zero, 0x8E($s0)
    sh $t3, 0x90($s0)
    sb $t4, 0x2($s0)
    sb $t5, 0xA4($s0)
    li $v0, 0x3
    sb $v0, 0x0($s0)
    sltiu $v0, $t1, 0x1
    sw $a2, 0x3C($s0)
    sw $a1, 0x40($s0)
    sw $v1, 0x44($s0)
    sltiu $v1, $a3, 0x1
    and $v0, $v0, $v1
    bne $v0, $zero, 8f
     addu $a0, $t1, $zero
    jal DirectionOfLine
     addu $a1, $a3, $zero
    addiu $v0, $v0, 0x1000
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x7A($s0)
8:
    lh $a2, 0x7A($s0)
    lh $a3, 0x78($s0)
    addu $a0, $s0, $zero
    jal ActorTurnDistance
     addu $a1, $zero, $zero
    addu $a0, $s0, $zero
    jal ActorTurnStart
     li $a1, 0x1
    lh $a2, 0x88($s0)
    lh $a3, 0x7A($s0)
    addu $a0, $s0, $zero
    jal ActorTurnDistance
     addu $a1, $zero, $zero
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    bgez $v1, 9f
     addu $v0, $v1, $zero
    subu $v0, $zero, $v0
9:
    slti $v0, $v0, 0x1001
    bne $v0, $zero, 10f
     nop
    lh $v1, 0x78($s0)
    lh $v0, 0x7A($s0)
    subu $v1, $v1, $v0
10:
    blez $v1, 12f
     lui $v0, 0x6060                      # 0x60606061
    ori $v0, $v0, 0x6061
    bltzl $v1, 11f
     subu $v1, $zero, $v1
11:
    nop
    mult $v1, $v0
    j 14f
     li $v0, 0x55
12:
    bgezl $v1, 15f
     sh $zero, 0x8C($s0)
    lui $v0, 0x6060                      # 0x60606061
    ori $v0, $v0, 0x6061
    bltzl $v1, 13f
     subu $v1, $zero, $v1
13:
    nop
    mult $v1, $v0
    li $v0, -0x55
14:
    sra $v1, $v1, 31
    sh $v0, 0x8A($s0)
    mfhi $t6
    sra $v0, $t6, 5
    subu $v0, $v0, $v1
    sh $v0, 0x8C($s0)
15:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B734C ActorTurnTo
# WHAT IT DOES: Turns a figure on the spot, the short way.
# HOW: The frames follow from the distance and the pace. A large turn starts from half a turn on, as in ActorWalkTo, but the frames still count the whole of it.
# Entry: the motion, the model (not used), the turn. Exit: 0, or 1 or 2 when it was turned round, for the side.
.section .text.ActorTurnTo, "ax", @progbits
.globl ActorTurnTo
ActorTurnTo:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $zero, $zero
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    lh $a3, 0x78($s0)
    addu $a1, $zero, $zero
    li $v0, 0x4
    sh $a2, 0x7A($s0)
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    sb $v0, 0x0($s0)
    sw $zero, 0x3C($s0)
    sw $zero, 0x40($s0)
    jal ActorTurnDistance
     sw $zero, 0x44($s0)
    sll $v0, $v0, 16
    sra $s1, $v0, 16
    bgez $s1, 1f
     addu $v0, $s1, $zero
    subu $v0, $zero, $v0
1:
    slti $v0, $v0, 0xAAB
    bne $v0, $zero, 2f
     addu $a0, $s0, $zero
    lhu $v0, 0x78($s0)
    li $s2, 0x2
    addiu $v0, $v0, 0x1000
    andi $v0, $v0, 0x1FFF
    blez $s1, 2f
     sh $v0, 0x78($s0)
    li $s2, 0x1
    addu $a0, $s0, $zero
2:
    jal ActorTurnStart
     addu $a1, $zero, $zero
    lh $v1, 0x7C($s0)
    beql $v1, $zero, 7f
     sh $zero, 0x84($s0)
    bgez $s1, 3f
     addu $v0, $s1, $zero
    subu $v0, $zero, $v0
3:
    bltzl $v1, 4f
     subu $v1, $zero, $v1
4:
    div $zero, $v0, $v1
    bne $v1, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $v1, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 6f
     nop
    break 6
6:
    mflo $v0
    sh $v0, 0x84($s0)
7:
    lhu $v1, 0x84($s0)
    addu $v0, $s2, $zero
    sh $v1, 0x86($s0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B7450 ActorTurnInFrames
# WHAT IT DOES: Turns a figure on the spot in a number of frames, on a chosen side.
# HOW: A large turn starts from half a turn on. The spin is held to 0x100 a frame and the frames made longer for it.
# Entry: the motion, the model (not used), the turn, the way as in ActorTurnDistance, the frames. Exit: 0, or 1 or 2 when it was turned round, for the side.
.section .text.ActorTurnInFrames, "ax", @progbits
.globl ActorTurnInFrames
ActorTurnInFrames:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addu $v1, $a2, $zero
    sw $s2, 0x18($sp)
    addu $s2, $zero, $zero
    sll $a1, $a3, 16
    sra $a1, $a1, 16
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    lh $a3, 0x78($s0)
    lhu $s1, 0x32($sp)
    sll $a2, $v1, 16
    sra $a2, $a2, 16
    li $v0, 0x4
    sb $v0, 0x0($s0)
    sw $zero, 0x3C($s0)
    sw $zero, 0x40($s0)
    sw $zero, 0x44($s0)
    jal ActorTurnDistance
     sh $v1, 0x7A($s0)
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    bgez $v1, 1f
     addu $v0, $v1, $zero
    subu $v0, $zero, $v0
1:
    slti $v0, $v0, 0xAAB
    bne $v0, $zero, 2f
     nop
    lhu $v0, 0x78($s0)
    li $s2, 0x2
    addiu $v0, $v0, 0x1000
    andi $v0, $v0, 0x1FFF
    blez $v1, 2f
     sh $v0, 0x78($s0)
    li $s2, 0x1
2:
    lh $a2, 0x7A($s0)
    lh $a3, 0x78($s0)
    addu $a0, $s0, $zero
    jal ActorTurnDistance
     addu $a1, $zero, $zero
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    sll $v0, $s1, 16
    sra $v0, $v0, 16
    sh $s1, 0x84($s0)
    beq $v0, $zero, 10f
     sh $s1, 0x86($s0)
    div $zero, $a1, $v0
    bne $v0, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v0, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 4f
     nop
    break 6
4:
    mflo $v0
    sh $v0, 0x7C($s0)
    sll $a0, $v0, 16
    sra $v1, $a0, 16
    bgez $v1, 5f
     addu $v0, $v1, $zero
    subu $v0, $zero, $v0
5:
    slti $v0, $v0, 0x101
    bnel $v0, $zero, 12f
     addu $v0, $s2, $zero
    beq $v1, $zero, 6f
     sra $v0, $a0, 31
    li $v1, -0x100
    and $v0, $v0, $v1
    j 7f
     ori $v0, $v0, 0x100
6:
    addu $v0, $zero, $zero
7:
    sh $v0, 0x7C($s0)
    bgez $a1, 8f
     addu $v0, $a1, $zero
    subu $v0, $zero, $v0
8:
    bltzl $v0, 9f
     addiu $v0, $v0, 0xFF
9:
    sra $v0, $v0, 8
    sh $v0, 0x84($s0)
    j 11f
     sh $v0, 0x86($s0)
10:
    sh $zero, 0x7C($s0)
11:
    addu $v0, $s2, $zero
12:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B75C4 ActorSpin
# WHAT IT DOES: Lets a figure spin on the spot for some frames.
# HOW: The spin is the pace times the way, 1 or -1.
# Entry: the motion, the model (not used), the turn, the way, the frames, the pace. Exit: 0.
.section .text.ActorSpin, "ax", @progbits
.globl ActorSpin
ActorSpin:
    lw $v0, 0x10($sp)
    lw $a1, 0x14($sp)
    li $v1, 0xB
    sb $v1, 0x0($a0)
    sw $zero, 0x3C($a0)
    sw $zero, 0x40($a0)
    sw $zero, 0x44($a0)
    sh $a2, 0x7A($a0)
    addu $v1, $v0, $zero
    sll $v0, $v0, 16
    sh $v1, 0x84($a0)
    beq $v0, $zero, 1f
     sh $v1, 0x86($a0)
    nop
    mult $a1, $a3
    mflo $v0
    nop
    nop
    j 2f
     sh $v0, 0x7C($a0)
1:
    sh $zero, 0x7C($a0)
2:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B7620 ActorCircle
# WHAT IT DOES: Lets a figure go round the middle of the scene.
# HOW: Its angle comes from where it stands and the radius from one side divided by the sine or cosine of it, whichever is not 0. It looks a quarter turn off, the way it goes.
# Entry: the motion, the step of the angle, the frames, -1 for no end, a mode that is only kept. Exit: nothing.
.section .text.ActorCircle, "ax", @progbits
.globl ActorCircle
ActorCircle:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $a0, 0x24($s0)
    sw $a1, 0x94($s0)
    lw $a1, 0x2C($s0)
    li $v0, 0x6
    sb $v0, 0x0($s0)
    sh $a3, 0x92($s0)
    sh $a2, 0x84($s0)
    jal DirectionOfLine
     sh $a2, 0x86($s0)
    sll $a0, $v0, 16
    sra $a0, $a0, 16
    addiu $a0, $a0, 0x1000
    andi $a0, $a0, 0x1FFF
    jal Cosine
     sw $a0, 0x9C($s0)
    sll $v1, $v0, 2
    bne $v1, $zero, 4f
     sra $v1, $v1, 8
    lh $a0, 0x9E($s0)
    jal Sine
     nop
    lw $v1, 0x24($s0)
    sll $v0, $v0, 2
    sra $v0, $v0, 8
    sll $v1, $v1, 8
    div $zero, $v1, $v0
    bne $v0, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v0, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 2f
     nop
    break 6
2:
    mflo $v1
    nop
    nop
    bltzl $v1, 3f
     subu $v1, $zero, $v1
3:
    j 8f
     sw $v1, 0x98($s0)
4:
    lw $v0, 0x2C($s0)
    sll $v0, $v0, 8
    div $zero, $v0, $v1
    bne $v1, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $v1, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 6f
     nop
    break 6
6:
    mflo $v0
    nop
    nop
    bltzl $v0, 7f
     subu $v0, $zero, $v0
7:
    sw $v0, 0x98($s0)
8:
    lw $v0, 0x94($s0)
    blez $v0, 9f
     nop
    lw $v0, 0x9C($s0)
    j 10f
     addiu $v0, $v0, 0x800
9:
    bgez $v0, 11f
     nop
    lw $v0, 0x9C($s0)
    addiu $v0, $v0, -0x800
10:
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x7A($s0)
11:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B7760 ActorGrowX
# WHAT IT DOES: Lets a figure grow or shrink along x.
# HOW: Shares the difference out over the frames, or sets it at once.
# Entry: the motion, the size, the frames. Exit: nothing.
.section .text.ActorGrowX, "ax", @progbits
.globl ActorGrowX
ActorGrowX:
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    blezl $a2, 3f
     sw $a1, 0x54($a0)
    lw $v0, 0x54($a0)
    subu $v0, $a1, $v0
    div $zero, $v0, $a2
    bne $a2, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $a2, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 2f
     nop
    break 6
2:
    mflo $v0
    sw $a1, 0x60($a0)
    nop
    j 4f
     sw $v0, 0x6C($a0)
3:
    sw $a1, 0x60($a0)
    sw $zero, 0x6C($a0)
4:
    jr $ra
     nop

# @routine 860B77C4 ActorGrowY
# WHAT IT DOES: Lets a figure grow or shrink along y.
# HOW: As ActorGrowX.
# Entry: the motion, the size, the frames. Exit: nothing.
.section .text.ActorGrowY, "ax", @progbits
.globl ActorGrowY
ActorGrowY:
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    blezl $a2, 3f
     sw $a1, 0x58($a0)
    lw $v0, 0x58($a0)
    subu $v0, $a1, $v0
    div $zero, $v0, $a2
    bne $a2, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $a2, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 2f
     nop
    break 6
2:
    mflo $v0
    sw $a1, 0x64($a0)
    nop
    j 4f
     sw $v0, 0x70($a0)
3:
    sw $a1, 0x64($a0)
    sw $zero, 0x70($a0)
4:
    jr $ra
     nop

# @routine 860B7828 ActorGrowZ
# WHAT IT DOES: Lets a figure grow or shrink along z.
# HOW: As ActorGrowX.
# Entry: the motion, the size, the frames. Exit: nothing.
.section .text.ActorGrowZ, "ax", @progbits
.globl ActorGrowZ
ActorGrowZ:
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    blezl $a2, 3f
     sw $a1, 0x5C($a0)
    lw $v0, 0x5C($a0)
    subu $v0, $a1, $v0
    div $zero, $v0, $a2
    bne $a2, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $a2, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 2f
     nop
    break 6
2:
    mflo $v0
    sw $a1, 0x68($a0)
    nop
    j 4f
     sw $v0, 0x74($a0)
3:
    sw $a1, 0x68($a0)
    sw $zero, 0x74($a0)
4:
    jr $ra
     nop

# @routine 860B788C ActorJump
# WHAT IT DOES: Lets a figure jump the way it looks.
# HOW: The speed is split by the turn; the climb and its pull are given.
# Entry: the motion, the speed, the climb, the pull. Exit: nothing.
.section .text.ActorJump, "ax", @progbits
.globl ActorJump
ActorJump:
    addiu $sp, $sp, -0x28
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    lh $a0, 0x78($s0)
    addu $s3, $a3, $zero
    li $v0, 0x7
    jal Sine
     sb $v0, 0x0($s0)
    sra $s1, $s1, 8
    sra $v0, $v0, 4
    mult $s1, $v0
    mflo $v0
    lh $a0, 0x78($s0)
    sw $s2, 0x40($s0)
    jal Cosine
     sw $v0, 0x3C($s0)
    sra $v0, $v0, 4
    mult $s1, $v0
    mflo $s1
    sw $s3, 0xA0($s0)
    sw $s1, 0x44($s0)
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B7914 ActorWalkBackward
# WHAT IT DOES: Sends a figure to a place walking backward.
# HOW: As an even walk, but it looks away from where it goes.
# Entry: the motion, the place, the frames. Exit: nothing.
.section .text.ActorWalkBackward, "ax", @progbits
.globl ActorWalkBackward
ActorWalkBackward:
    addiu $sp, $sp, -0x18
    lw $v0, 0x28($sp)
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addu $a0, $a2, $zero
    addiu $v0, $v0, 0x1
    addu $t0, $v0, $zero
    sll $v0, $v0, 16
    bgtz $v0, 1f
     sw $ra, 0x14($sp)
    li $t0, 0x1
1:
    sw $a1, 0x30($s0)
    lw $v1, 0x30($s0)
    lw $v0, 0x24($s0)
    subu $t1, $v1, $v0
    sll $v1, $t0, 16
    sra $v1, $v1, 16
    div $zero, $t1, $v1
    bne $v1, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $v1, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $t1, $at, 3f
     nop
    break 6
3:
    mflo $a2
    sw $a0, 0x34($s0)
    lw $a1, 0x34($s0)
    lw $v0, 0x28($s0)
    subu $a1, $a1, $v0
    div $zero, $a1, $v1
    bne $v1, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $v1, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 5f
     nop
    break 6
5:
    mflo $a1
    sw $a3, 0x38($s0)
    lw $a0, 0x38($s0)
    lw $v0, 0x2C($s0)
    subu $a3, $a0, $v0
    div $zero, $a3, $v1
    bne $v1, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $v1, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $a3, $at, 7f
     nop
    break 6
7:
    mflo $v1
    sh $t0, 0x84($s0)
    sh $t0, 0x86($s0)
    sh $zero, 0x8E($s0)
    li $v0, 0x8
    sb $v0, 0x0($s0)
    sltiu $v0, $t1, 0x1
    sw $a2, 0x3C($s0)
    sw $a1, 0x40($s0)
    sw $v1, 0x44($s0)
    sltiu $v1, $a3, 0x1
    and $v0, $v0, $v1
    bne $v0, $zero, 8f
     addu $a0, $s0, $zero
    addu $a0, $t1, $zero
    jal DirectionOfLine
     addu $a1, $a3, $zero
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x7A($s0)
    addu $a0, $s0, $zero
8:
    jal ActorTurnStart
     addu $a1, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B7A60 ActorSlideTo
# WHAT IT DOES: Slides a figure to a place without turning it.
# HOW: An even walk whose turn goal is the turn it has.
# Entry: the motion, the model (not used), the place, the frames. Exit: nothing.
.section .text.ActorSlideTo, "ax", @progbits
.globl ActorSlideTo
ActorSlideTo:
    lw $v0, 0x14($sp)
    addu $t0, $a0, $zero
    lw $a0, 0x10($sp)
    addiu $v0, $v0, 0x1
    addu $t1, $v0, $zero
    sll $v0, $v0, 16
    blezl $v0, 1f
     li $t1, 0x1
1:
    sw $a2, 0x30($t0)
    lw $a2, 0x30($t0)
    lw $v0, 0x24($t0)
    subu $a2, $a2, $v0
    sll $v0, $t1, 16
    sra $v0, $v0, 16
    div $zero, $a2, $v0
    bne $v0, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $v0, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 3f
     nop
    break 6
3:
    mflo $a2
    sw $a3, 0x34($t0)
    lw $a1, 0x34($t0)
    lw $v1, 0x28($t0)
    subu $a1, $a1, $v1
    div $zero, $a1, $v0
    bne $v0, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $v0, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 5f
     nop
    break 6
5:
    mflo $a1
    sw $a0, 0x38($t0)
    lw $a0, 0x38($t0)
    lw $v1, 0x2C($t0)
    subu $a0, $a0, $v1
    div $zero, $a0, $v0
    bne $v0, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $v0, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $a0, $at, 7f
     nop
    break 6
7:
    mflo $a0
    lhu $v1, 0x78($t0)
    sh $t1, 0x84($t0)
    sh $t1, 0x86($t0)
    sh $zero, 0x8E($t0)
    sh $zero, 0x7C($t0)
    sh $zero, 0x7E($t0)
    li $v0, 0x1
    sb $v0, 0x0($t0)
    sh $v1, 0x7A($t0)
    sw $a2, 0x3C($t0)
    sw $a1, 0x40($t0)
    jr $ra
     sw $a0, 0x44($t0)

# @routine 860B7B70 ActorThrow
# WHAT IT DOES: Throws a figure to a place in an arc.
# HOW: x and z are shared out over the frames; the climb and the pull that bends it are given.
# Entry: the motion, the place, the frames, the climb, the pull. Exit: nothing.
.section .text.ActorThrow, "ax", @progbits
.globl ActorThrow
ActorThrow:
    addu $t0, $a0, $zero
    addu $a0, $a2, $zero
    lw $t1, 0x10($sp)
    sll $a2, $a2, 16
    beql $a2, $zero, 1f
     li $a0, 0x1
1:
    li $v0, 0xA
    sh $a0, 0x86($t0)
    sh $a0, 0x84($t0)
    sb $v0, 0x0($t0)
    lw $v0, 0x0($a1)
    lw $v1, 0x24($t0)
    sw $v0, 0x30($t0)
    lw $v0, 0x4($a1)
    sw $v0, 0x34($t0)
    lw $v0, 0x8($a1)
    sw $v0, 0x38($t0)
    lw $v0, 0x0($a1)
    sll $a0, $a0, 16
    sra $a0, $a0, 16
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $a0, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 3f
     nop
    break 6
3:
    mflo $v0
    lw $v1, 0x2C($t0)
    sw $a3, 0x40($t0)
    sw $a3, 0x4C($t0)
    sw $v0, 0x3C($t0)
    sw $v0, 0x48($t0)
    lw $v0, 0x8($a1)
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $a0, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 5f
     nop
    break 6
5:
    mflo $v0
    sw $t1, 0xA0($t0)
    sw $v0, 0x44($t0)
    jr $ra
     sw $v0, 0x50($t0)

# @routine 860B7C48 ActorSnowFly
# WHAT IT DOES: Lets the snow fly up where a moving figure's board touches it.
# HOW: The faster it goes the more, up to 8. One flake starts between the two front corners of the board and one between the rear ones, or both at one end in the two sliding poses. A figure on foot, one that is hidden or one above the ground leaves none; boards of some kinds have flakes of their own.
# Entry: the motion, the model. Exit: 0.
.section .text.ActorSnowFly, "ax", @progbits
.globl ActorSnowFly
ActorSnowFly:
    addiu $sp, $sp, -0xD0
    sw $s5, 0xBC($sp)
    addu $s5, $a0, $zero
    sw $s3, 0xB4($sp)
    addu $s3, $a1, $zero
    sw $s6, 0xC0($sp)
    li $s6, 0x1
    sw $ra, 0xC8($sp)
    sw $s7, 0xC4($sp)
    sw $s4, 0xB8($sp)
    sw $s2, 0xB0($sp)
    sw $s1, 0xAC($sp)
    sw $s0, 0xA8($sp)
    lh $v1, 0xC($s3)
    li $v0, 0x12
    bne $v1, $v0, 2f
     addu $s7, $zero, $zero
    lb $v0, 0x3D($s3)
    bne $v0, $s6, 2f
     addu $s2, $zero, $zero
    addiu $s1, $sp, 0x30
    lui $s0, %hi(long_board_corners)
    addiu $s0, $s0, %lo(long_board_corners)
1:
    addu $a0, $s0, $zero
    addiu $a1, $s3, 0x18
    jal PointThroughXform
     addu $a2, $s1, $zero
    addiu $s1, $s1, 0xC
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0xC
    j 8f
     nop
2:
    jal ActorHasBoard
     addu $a0, $s3, $zero
    bne $v0, $zero, 6f
     addu $s2, $zero, $zero
    lh $a0, 0xC($s3)
    xori $v1, $a0, 0xA
    sltu $v1, $zero, $v1
    xori $v0, $a0, 0x3D
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    beq $v1, $zero, 3f
     li $v0, 0x3C
    beq $a0, $v0, 3f
     nop
    j 4f
     addu $s6, $zero, $zero
3:
    lw $v0, 0x110($s3)
    andi $v0, $v0, 0x1
    subu $v0, $zero, $v0
    and $s6, $s6, $v0
4:
    addiu $a0, $sp, 0x10
    addiu $a1, $s3, 0x18
    jal memcpy
     li $a2, 0x20
    addu $s2, $zero, $zero
    addiu $s1, $sp, 0x30
    lui $s0, %hi(board_corners)
    addiu $s0, $s0, %lo(board_corners)
5:
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    jal PointThroughXform
     addu $a2, $s1, $zero
    addiu $s1, $s1, 0xC
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 5b
     addiu $s0, $s0, 0xC
    j 8f
     nop
6:
    addiu $s1, $sp, 0x30
    lui $s0, %hi(board_corners)
    addiu $s0, $s0, %lo(board_corners)
    addu $a0, $s0, $zero
7:
    addu $a2, $s1, $zero
    addiu $s1, $s1, 0xC
    lw $a1, 0x0($s3)
    addiu $s0, $s0, 0xC
    addiu $s2, $s2, 0x1
    jal PointThroughXform
     addiu $a1, $a1, 0x3C0
    slti $v0, $s2, 0x4
    bnel $v0, $zero, 7b
     addu $a0, $s0, $zero
8:
    lw $v0, 0x3C($s5)
    mult $v0, $v0
    lw $v0, 0x40($s5)
    mfhi $a2
    mflo $a3
    nop
    nop
    mult $v0, $v0
    lw $v0, 0x44($s5)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t0
    mflo $t1
    sw $t0, 0xA0($sp)
    sw $t1, 0xA4($sp)
    addu $t1, $a3, $a1
    sltu $v0, $t1, $a1
    addu $t0, $a2, $a0
    addu $t0, $t0, $v0
    addu $a0, $t0, $zero
    addu $a1, $t1, $zero
    lw $t0, 0xA0($sp)
    lw $t1, 0xA4($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    sra $s4, $v0, 15
    beq $s4, $zero, 22f
     addu $v0, $zero, $zero
    addiu $s4, $s4, -0x1
    slti $v0, $s4, 0x9
    beql $v0, $zero, 9f
     li $s4, 0x8
9:
    lh $a0, 0xC($s3)
    xori $v1, $a0, 0xA
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0x3D
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bne $v1, $zero, 10f
     li $v0, 0x3C
    beq $a0, $v0, 10f
     li $v0, 0x12
    bne $a0, $v0, 11f
     li $v0, 0x1
    lb $v1, 0x3D($s3)
    bne $v1, $v0, 11f
     nop
10:
    lw $v1, 0x28($s5)
    lui $v0, 0x1                         # 0x00019998
    ori $v0, $v0, 0x9998
    slt $v0, $v0, $v1
    beq $v0, $zero, 14f
     nop
    j 17f
     nop
11:
    lh $v1, 0x16($s3)
    li $v0, 0x78
    bne $v1, $v0, 12f
     li $v0, 0x77
    jal RandomNext
     nop
    lw $v1, 0x30($sp)
    lw $s0, 0x3C($sp)
    andi $s2, $v0, 0xFF
    subu $v1, $v1, $s0
    mult $v1, $s2
    li $a2, 0x0
    li $a3, 0xFF
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    lw $a0, 0x34($sp)
    lw $s1, 0x40($sp)
    subu $a0, $a0, $s1
    mult $a0, $s2
    li $a2, 0x0
    li $a3, 0xFF
    addu $s0, $s0, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s0, 0x60($sp)
    lw $a0, 0x38($sp)
    lw $s0, 0x44($sp)
    subu $a0, $a0, $s0
    mult $a0, $s2
    li $a2, 0x0
    li $a3, 0xFF
    addu $s1, $s1, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s1, 0x64($sp)
    addu $s0, $s0, $v1
    jal RandomNext
     sw $s0, 0x68($sp)
    lw $v1, 0x30($sp)
    lw $s0, 0x3C($sp)
    andi $s2, $v0, 0xFF
    subu $v1, $v1, $s0
    mult $v1, $s2
    li $a2, 0x0
    li $a3, 0xFF
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    lw $a0, 0x34($sp)
    lw $s1, 0x40($sp)
    subu $a0, $a0, $s1
    mult $a0, $s2
    li $a2, 0x0
    li $a3, 0xFF
    addu $s0, $s0, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s0, 0x70($sp)
    lw $a0, 0x38($sp)
    lw $s0, 0x44($sp)
    j 16f
     subu $a0, $a0, $s0
12:
    bne $v1, $v0, 13f
     lui $v0, 0x1                         # 0x00010000
    jal RandomNext
     nop
    lw $v1, 0x48($sp)
    lw $s0, 0x54($sp)
    andi $s2, $v0, 0xFF
    subu $v1, $v1, $s0
    mult $v1, $s2
    li $a2, 0x0
    li $a3, 0xFF
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    lw $a0, 0x4C($sp)
    lw $s1, 0x58($sp)
    subu $a0, $a0, $s1
    mult $a0, $s2
    li $a2, 0x0
    li $a3, 0xFF
    addu $s0, $s0, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s0, 0x60($sp)
    lw $a0, 0x50($sp)
    lw $s0, 0x5C($sp)
    j 15f
     subu $a0, $a0, $s0
13:
    lw $v1, 0x28($s5)
    ori $v0, $v0, 0x9998
    slt $v0, $v0, $v1
    bnel $v0, $zero, 17f
     addu $s6, $zero, $zero
14:
    jal RandomNext
     nop
    lw $v1, 0x30($sp)
    lw $s0, 0x3C($sp)
    andi $s2, $v0, 0xFF
    subu $v1, $v1, $s0
    mult $v1, $s2
    li $a2, 0x0
    li $a3, 0xFF
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    lw $a0, 0x34($sp)
    lw $s1, 0x40($sp)
    subu $a0, $a0, $s1
    mult $a0, $s2
    li $a2, 0x0
    li $a3, 0xFF
    addu $s0, $s0, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s0, 0x60($sp)
    lw $a0, 0x38($sp)
    lw $s0, 0x44($sp)
    subu $a0, $a0, $s0
15:
    nop
    mult $a0, $s2
    li $a2, 0x0
    li $a3, 0xFF
    addu $s1, $s1, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s1, 0x64($sp)
    addu $s0, $s0, $v1
    jal RandomNext
     sw $s0, 0x68($sp)
    lw $v1, 0x48($sp)
    lw $s0, 0x54($sp)
    andi $s2, $v0, 0xFF
    subu $v1, $v1, $s0
    mult $v1, $s2
    li $a2, 0x0
    li $a3, 0xFF
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    lw $a0, 0x4C($sp)
    lw $s1, 0x58($sp)
    subu $a0, $a0, $s1
    mult $a0, $s2
    li $a2, 0x0
    li $a3, 0xFF
    addu $s0, $s0, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s0, 0x70($sp)
    lw $a0, 0x50($sp)
    lw $s0, 0x5C($sp)
    subu $a0, $a0, $s0
16:
    nop
    mult $a0, $s2
    li $a2, 0x0
    li $a3, 0xFF
    addu $s1, $s1, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s1, 0x74($sp)
    addu $s0, $s0, $v1
    sw $s0, 0x78($sp)
17:
    beq $s6, $zero, 22f
     addu $v0, $zero, $zero
    lb $v0, 0x3F($s3)
    beq $v0, $zero, 22f
     addu $v0, $zero, $zero
    lw $v0, 0x3C($s5)
    sw $v0, 0x80($sp)
    lw $v0, 0x40($s5)
    sw $v0, 0x84($sp)
    lw $v0, 0x44($s5)
    sw $v0, 0x88($sp)
    lh $a0, 0xC($s3)
    xori $v1, $a0, 0xA
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0x3D
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bnel $v1, $zero, 19f
     addiu $a0, $sp, 0x60
    li $v0, 0x3C
    beq $a0, $v0, 18f
     li $v0, 0x12
    bne $a0, $v0, 20f
     addiu $a0, $sp, 0x60
    lb $v1, 0x3D($s3)
    li $v0, 0x1
    bne $v1, $v0, 21f
     addiu $a1, $sp, 0x70
18:
    addiu $a0, $sp, 0x60
19:
    addiu $a1, $sp, 0x70
    addiu $a2, $sp, 0x80
    jal TwinGlowMake
     addu $a3, $s4, $zero
    j 22f
     addu $v0, $zero, $zero
20:
    addiu $a1, $sp, 0x70
21:
    addiu $a2, $sp, 0x80
    jal TwinFlashMake
     addu $a3, $s4, $zero
    addu $v0, $zero, $zero
22:
    lw $ra, 0xC8($sp)
    lw $s7, 0xC4($sp)
    lw $s6, 0xC0($sp)
    lw $s5, 0xBC($sp)
    lw $s4, 0xB8($sp)
    lw $s3, 0xB4($sp)
    lw $s2, 0xB0($sp)
    lw $s1, 0xAC($sp)
    lw $s0, 0xA8($sp)
    jr $ra
     addiu $sp, $sp, 0xD0

# @routine 860B826C ActorWalkStep
# WHAT IT DOES: One frame of a walk or a turn on the spot.
# HOW: Adds speed and spin; the turn stops where it shall look, when it would go past it. At the end the speeds are cleared and the next pose is taken, if it does not repeat.
# Entry: the motion, the model. Exit: 1 while it moves, 0 at the end.
.section .text.ActorWalkStep, "ax", @progbits
.globl ActorWalkStep
ActorWalkStep:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    lh $v0, 0x84($s0)
    addu $s1, $a1, $zero
    blez $v0, 5f
     addu $s2, $zero, $zero
    lw $v0, 0x24($s0)
    lw $t0, 0x3C($s0)
    lw $v1, 0x28($s0)
    lw $t1, 0x40($s0)
    lw $a2, 0x2C($s0)
    lw $t2, 0x44($s0)
    lhu $a3, 0x78($s0)
    lhu $t3, 0x7C($s0)
    addu $a1, $zero, $zero
    addu $v0, $v0, $t0
    addu $a2, $a2, $t2
    sw $a2, 0x2C($s0)
    lh $a2, 0x7A($s0)
    addu $v1, $v1, $t1
    addu $a3, $a3, $t3
    sh $a3, 0x78($s0)
    sll $a3, $a3, 16
    sra $a3, $a3, 16
    sw $v0, 0x24($s0)
    jal ActorTurnDistance
     sw $v1, 0x28($s0)
    lh $a0, 0x7C($s0)
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    srl $v0, $a1, 31
    slt $v1, $zero, $a0
    and $v1, $v1, $v0
    bne $v1, $zero, 1f
     srl $v0, $a0, 31
    slt $v1, $zero, $a1
    and $v0, $v0, $v1
    beq $v0, $zero, 2f
     nop
1:
    lhu $v0, 0x7A($s0)
    j 3f
     sh $zero, 0x7C($s0)
2:
    bne $a0, $zero, 4f
     nop
    lhu $v0, 0x7A($s0)
3:
    sh $v0, 0x78($s0)
4:
    lhu $v0, 0x84($s0)
    li $s2, 0x1
    addiu $v0, $v0, -0x1
    j 6f
     sh $v0, 0x84($s0)
5:
    lhu $v0, 0x7A($s0)
    sw $zero, 0x3C($s0)
    sw $zero, 0x40($s0)
    sw $zero, 0x44($s0)
    sh $zero, 0x7C($s0)
    sh $v0, 0x78($s0)
    lh $a1, 0x38($s1)
    li $v0, -0x1
    beql $a1, $v0, 6f
     sb $zero, 0x0($s0)
    lb $v0, 0x3E($s1)
    bgtzl $v0, 6f
     sb $zero, 0x0($s0)
    jal ActorPlay
     addu $a0, $s1, $zero
    sb $zero, 0x0($s0)
6:
    addu $a0, $s0, $zero
    jal ActorSnowFly
     addu $a1, $s1, $zero
    or $v0, $s2, $v0
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B83B8 ActorSpinStep
# WHAT IT DOES: One frame of a spin on the spot.
# HOW: Adds the spin until the frames are over; it then looks wherever it came to.
# Entry: the motion, the model. Exit: 1 while it spins, 0 at the end.
.section .text.ActorSpinStep, "ax", @progbits
.globl ActorSpinStep
ActorSpinStep:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lh $v0, 0x84($s0)
    addu $a0, $a1, $zero
    blez $v0, 1f
     addu $s1, $zero, $zero
    lhu $v0, 0x78($s0)
    lhu $v1, 0x84($s0)
    lhu $a0, 0x7C($s0)
    li $s1, 0x1
    addiu $v1, $v1, -0x1
    addu $v0, $v0, $a0
    sh $v0, 0x78($s0)
    j 2f
     sh $v1, 0x84($s0)
1:
    sh $zero, 0x7C($s0)
    lh $a1, 0x38($a0)
    li $v0, -0x1
    beql $a1, $v0, 2f
     sb $zero, 0x0($s0)
    lb $v0, 0x3E($a0)
    bgtzl $v0, 2f
     sb $zero, 0x0($s0)
    jal ActorPlay
     nop
    sb $zero, 0x0($s0)
2:
    lhu $v0, 0x78($s0)
    sh $v0, 0x7A($s0)
    addu $v0, $s1, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B844C ActorSlideStep
# WHAT IT DOES: One frame of a walk that ends in a slide round.
# HOW: Phase 0 walks until only the frames of the last turn are left. Phase 1 turns by the last spin and leans into it, up to 0x200, and stands up in the last 5 frames. The speed falls by a 32nd a frame in the last 5, or by a 12th in the last 19. The poses 0x77 and 0x78 are the slides to either side, 0x71 the turning step.
# Entry: the motion, the model. Exit: 1 while it moves, 0 at the end.
.section .text.ActorSlideStep, "ax", @progbits
.globl ActorSlideStep
ActorSlideStep:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x24($sp)
    addu $s1, $a1, $zero
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    lw $v0, 0x24($s0)
    lw $a1, 0x3C($s0)
    lw $v1, 0x28($s0)
    lw $a2, 0x40($s0)
    lw $a0, 0x2C($s0)
    lw $a3, 0x44($s0)
    lb $t0, 0x1($s0)
    addu $s2, $zero, $zero
    addu $v0, $v0, $a1
    addu $v1, $v1, $a2
    addu $a0, $a0, $a3
    sw $v0, 0x24($s0)
    sw $v1, 0x28($s0)
    beq $t0, $zero, 1f
     sw $a0, 0x2C($s0)
    li $v0, 0x1
    beq $t0, $v0, 7f
     nop
    j 14f
     nop
1:
    lh $v1, 0x84($s0)
    lh $v0, 0x8C($s0)
    slt $v0, $v0, $v1
    beq $v0, $zero, 5f
     addu $a0, $s0, $zero
    lhu $v0, 0x78($s0)
    lhu $v1, 0x7C($s0)
    addu $a1, $zero, $zero
    lh $a2, 0x7A($s0)
    addu $v0, $v0, $v1
    sll $a3, $v0, 16
    sra $a3, $a3, 16
    jal ActorTurnDistance
     sh $v0, 0x78($s0)
    lh $a0, 0x7C($s0)
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    srl $v0, $a1, 31
    slt $v1, $zero, $a0
    and $v1, $v1, $v0
    bne $v1, $zero, 2f
     srl $v0, $a0, 31
    slt $v1, $zero, $a1
    and $v0, $v0, $v1
    beq $v0, $zero, 3f
     nop
2:
    lhu $v0, 0x7A($s0)
    sh $zero, 0x7C($s0)
    j 4f
     sh $v0, 0x78($s0)
3:
    bne $a0, $zero, 4f
     nop
    lhu $v0, 0x8E($s0)
    lhu $v1, 0x7A($s0)
    addiu $v0, $v0, -0x40
    sh $v0, 0x8E($s0)
    sll $v0, $v0, 16
    bgez $v0, 4f
     sh $v1, 0x78($s0)
    sh $zero, 0x8E($s0)
4:
    lhu $v0, 0x84($s0)
    addiu $v0, $v0, -0x1
    j 6f
     sh $v0, 0x84($s0)
5:
    lhu $v1, 0x7A($s0)
    li $v0, 0x1
    sb $v0, 0x1($s0)
    sh $v1, 0x78($s0)
6:
    j 14f
     li $s2, 0x1
7:
    lh $v0, 0x84($s0)
    blez $v0, 13f
     addu $a0, $s0, $zero
    lhu $v0, 0x78($s0)
    lhu $v1, 0x8A($s0)
    addu $a1, $zero, $zero
    lh $a2, 0x88($s0)
    addu $v0, $v0, $v1
    sll $a3, $v0, 16
    sra $a3, $a3, 16
    jal ActorTurnDistance
     sh $v0, 0x78($s0)
    lh $a1, 0x8A($s0)
    sll $v0, $v0, 16
    sra $a0, $v0, 16
    srl $v0, $a0, 31
    slt $v1, $zero, $a1
    and $v1, $v1, $v0
    bne $v1, $zero, 8f
     srl $v0, $a1, 31
    slt $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 9f
     nop
8:
    lhu $v0, 0x88($s0)
    sh $zero, 0x8A($s0)
    j 12f
     sh $v0, 0x78($s0)
9:
    lh $v0, 0x84($s0)
    slti $v0, $v0, 0x6
    beq $v0, $zero, 11f
     nop
    lh $v0, 0x8E($s0)
    subu $v1, $zero, $v0
    bgez $v1, 10f
     addu $a0, $v0, $zero
    addiu $v1, $v1, 0x1F
10:
    sra $v0, $v1, 5
    addu $v0, $a0, $v0
    sh $v0, 0x8E($s0)
    sll $v0, $v0, 16
    bltzl $v0, 12f
     sh $zero, 0x8E($s0)
    j 12f
     nop
11:
    lhu $v0, 0x8E($s0)
    addiu $v0, $v0, 0x20
    sh $v0, 0x8E($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x201
    bne $v0, $zero, 12f
     li $v0, 0x200
    sh $v0, 0x8E($s0)
12:
    lhu $v0, 0x84($s0)
    li $s2, 0x1
    addiu $v0, $v0, -0x1
    j 14f
     sh $v0, 0x84($s0)
13:
    lhu $v1, 0x88($s0)
    li $v0, 0x9
    sb $v0, 0x0($s0)
    sh $v1, 0x78($s0)
    sh $v1, 0x7A($s0)
14:
    lb $v1, 0xA4($s0)
    beq $v1, $zero, 15f
     li $v0, 0x1
    beq $v1, $v0, 19f
     nop
    j 20f
     nop
15:
    lh $v0, 0x84($s0)
    slti $v0, $v0, 0x6
    beq $v0, $zero, 20f
     nop
    lw $v1, 0x3C($s0)
    subu $v0, $zero, $v1
    bltzl $v0, 16f
     addiu $v0, $v0, 0x1F
16:
    lw $a0, 0x40($s0)
    sra $v0, $v0, 5
    addu $v0, $v1, $v0
    sw $v0, 0x3C($s0)
    subu $v0, $zero, $a0
    bltzl $v0, 17f
     addiu $v0, $v0, 0x1F
17:
    lw $v1, 0x44($s0)
    sra $v0, $v0, 5
    addu $v0, $a0, $v0
    sw $v0, 0x40($s0)
    subu $v0, $zero, $v1
    bltzl $v0, 18f
     addiu $v0, $v0, 0x1F
18:
    sra $v0, $v0, 5
    addu $v0, $v1, $v0
    j 20f
     sw $v0, 0x44($s0)
19:
    lh $v0, 0x84($s0)
    slti $v0, $v0, 0x14
    beq $v0, $zero, 20f
     lui $a1, 0x2AAA                      # 0x2AAAAAAB
    lw $a3, 0x3C($s0)
    ori $a1, $a1, 0xAAAB
    subu $v1, $zero, $a3
    mult $v1, $a1
    lw $t0, 0x40($s0)
    mfhi $t4
    subu $a0, $zero, $t0
    nop
    mult $a0, $a1
    lw $t1, 0x44($s0)
    subu $a2, $zero, $t1
    mfhi $t2
    sra $v1, $v1, 31
    sra $v0, $t4, 1
    mult $a2, $a1
    subu $v0, $v0, $v1
    addu $a3, $a3, $v0
    sra $a0, $a0, 31
    sw $a3, 0x3C($s0)
    sra $v0, $t2, 1
    subu $v0, $v0, $a0
    addu $t0, $t0, $v0
    sra $a2, $a2, 31
    sw $t0, 0x40($s0)
    mfhi $t4
    sra $v0, $t4, 1
    subu $v0, $v0, $a2
    addu $t1, $t1, $v0
    sw $t1, 0x44($s0)
20:
    lh $v0, 0x8E($s0)
    beq $v0, $zero, 22f
     nop
    lb $v1, 0x1($s0)
    beq $v1, $zero, 23f
     li $v0, 0x1
    bne $v1, $v0, 27f
     addu $a0, $s0, $zero
    lh $v0, 0x8A($s0)
    bgez $v0, 21f
     addu $a0, $s1, $zero
    lh $a2, 0x38($s1)
    lb $a3, 0x3E($s1)
    lh $v0, 0x3A($s1)
    j 25f
     li $a1, 0x77
21:
    blez $v0, 26f
     li $a1, 0x78
    lh $a2, 0x38($s1)
    lb $a3, 0x3E($s1)
    j 25f
     lh $v0, 0x3A($s1)
22:
    lh $v0, 0x7C($s0)
    beq $v0, $zero, 23f
     nop
    lb $v0, 0x2($s0)
    beq $v0, $zero, 26f
     addu $a0, $s1, $zero
    lh $a2, 0x38($s1)
    lb $a3, 0x3E($s1)
    lh $v0, 0x3A($s1)
    j 25f
     li $a1, 0x71
23:
    lh $v1, 0x16($s1)
    li $v0, 0x71
    bne $v1, $v0, 24f
     nop
    lb $v0, 0x95($s1)
    beq $v0, $zero, 27f
     addu $a0, $s0, $zero
24:
    lh $a1, 0x90($s0)
    lh $a2, 0x38($s1)
    lb $a3, 0x3E($s1)
    lh $v0, 0x3A($s1)
    addu $a0, $s1, $zero
25:
    jal ActorPlayChain
     sw $v0, 0x10($sp)
26:
    addu $a0, $s0, $zero
27:
    jal ActorSnowFly
     addu $a1, $s1, $zero
    or $v0, $s2, $v0
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B8874 ActorGlideStep
# WHAT IT DOES: One frame of a glide, which starts and stops softly.
# HOW: The speed goes a part of the way to the wished speed, the spin a 32nd. When the frames are over the wished speed is 0, and it rests once every speed is below 0x2000.
# Entry: the motion, the model. Exit: 1 while it moves, 0 at the end.
.section .text.ActorGlideStep, "ax", @progbits
.globl ActorGlideStep
ActorGlideStep:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x24($sp)
    lh $v0, 0x84($s0)
    bne $v0, $zero, 5f
     addu $a0, $a1, $zero
    lw $v0, 0x3C($s0)
    sw $zero, 0x50($s0)
    sw $zero, 0x4C($s0)
    bltzl $v0, 1f
     subu $v0, $zero, $v0
1:
    slti $v0, $v0, 0x2000
    beq $v0, $zero, 5f
     sw $zero, 0x48($s0)
    lw $v0, 0x40($s0)
    bltzl $v0, 2f
     subu $v0, $zero, $v0
2:
    slti $v0, $v0, 0x2000
    beq $v0, $zero, 5f
     nop
    lw $v0, 0x44($s0)
    bltzl $v0, 3f
     subu $v0, $zero, $v0
3:
    slti $v0, $v0, 0x2000
    beq $v0, $zero, 5f
     li $v0, -0x1
    lh $a1, 0x38($a0)
    beql $a1, $v0, 4f
     sb $zero, 0x0($s0)
    lb $v0, 0x3E($a0)
    bgtzl $v0, 4f
     sb $zero, 0x0($s0)
    jal ActorPlay
     nop
    sb $zero, 0x0($s0)
4:
    j 18f
     addu $v0, $zero, $zero
5:
    lw $a2, 0x48($s0)
    lw $t0, 0x3C($s0)
    lb $v0, 0x3($s0)
    subu $a2, $a2, $t0
    div $zero, $a2, $v0
    bne $v0, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $v0, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 7f
     nop
    break 6
7:
    mflo $a2
    lw $a0, 0x4C($s0)
    lw $a3, 0x40($s0)
    lb $v0, 0x3($s0)
    subu $a0, $a0, $a3
    div $zero, $a0, $v0
    bne $v0, $zero, 8f
     nop
    break 7
8:
    li $at, -0x1
    bne $v0, $at, 9f
     lui $at, 0x8000                      # 0x80000000
    bne $a0, $at, 9f
     nop
    break 6
9:
    mflo $a0
    lw $v1, 0x50($s0)
    lw $a1, 0x44($s0)
    lb $v0, 0x3($s0)
    subu $v1, $v1, $a1
    div $zero, $v1, $v0
    bne $v0, $zero, 10f
     nop
    break 7
10:
    li $at, -0x1
    bne $v0, $at, 11f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 11f
     nop
    break 6
11:
    mflo $v1
    lh $t1, 0x7C($s0)
    lh $v0, 0x7E($s0)
    subu $v0, $v0, $t1
    addu $t0, $t0, $a2
    sw $t0, 0x3C($s0)
    addu $a3, $a3, $a0
    sw $a3, 0x40($s0)
    addu $a1, $a1, $v1
    bgez $v0, 12f
     sw $a1, 0x44($s0)
    addiu $v0, $v0, 0x1F
12:
    addu $a0, $s0, $zero
    sra $v0, $v0, 5
    addu $v0, $t1, $v0
    sh $v0, 0x7C($s0)
    lw $v0, 0x24($s0)
    lw $t0, 0x3C($s0)
    lw $v1, 0x28($s0)
    lw $t1, 0x40($s0)
    lw $a2, 0x2C($s0)
    lw $t2, 0x44($s0)
    lhu $a3, 0x78($s0)
    lhu $t3, 0x7C($s0)
    addu $a1, $zero, $zero
    addu $v0, $v0, $t0
    addu $a2, $a2, $t2
    sw $a2, 0x2C($s0)
    lh $a2, 0x7A($s0)
    addu $v1, $v1, $t1
    addu $a3, $a3, $t3
    sh $a3, 0x78($s0)
    sll $a3, $a3, 16
    sra $a3, $a3, 16
    sw $v0, 0x24($s0)
    jal ActorTurnDistance
     sw $v1, 0x28($s0)
    lh $a0, 0x7C($s0)
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    srl $v0, $a1, 31
    slt $v1, $zero, $a0
    and $v1, $v1, $v0
    bne $v1, $zero, 13f
     srl $v0, $a0, 31
    slt $v1, $zero, $a1
    and $v0, $v0, $v1
    beq $v0, $zero, 14f
     nop
13:
    lhu $v0, 0x7A($s0)
    j 15f
     sh $zero, 0x7C($s0)
14:
    bne $a0, $zero, 16f
     nop
    lhu $v0, 0x7A($s0)
15:
    sh $v0, 0x78($s0)
16:
    lh $v0, 0x84($s0)
    blez $v0, 17f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x84($s0)
17:
    li $v0, 0x1
18:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B8AC4 ActorCircleStep
# WHAT IT DOES: One frame of going round the middle of the scene.
# HOW: Steps the angle, puts the figure on the circle and lets it look along it. All_frames of -1 goes on for ever.
# Entry: the motion, the model. Exit: 1.
.section .text.ActorCircleStep, "ax", @progbits
.globl ActorCircleStep
ActorCircleStep:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x84($s1)
    bgtz $v0, 1f
     addu $a0, $a1, $zero
    lh $v0, 0x86($s1)
    li $v1, -0x1
    bne $v0, $v1, 7f
     nop
1:
    lw $v0, 0x9C($s1)
    lw $v1, 0x94($s1)
    addu $v0, $v0, $v1
    sll $a0, $v0, 16
    sra $a0, $a0, 16
    jal Cosine
     sw $v0, 0x9C($s1)
    lh $a0, 0x9E($s1)
    jal Sine
     sll $s0, $v0, 2
    lw $v1, 0x98($s1)
    sra $s0, $s0, 8
    sra $v1, $v1, 8
    mult $s0, $v1
    mflo $s0
    lw $v1, 0x98($s1)
    sll $v0, $v0, 2
    sra $v0, $v0, 8
    sra $v1, $v1, 8
    mult $v0, $v1
    mflo $v0
    lw $v1, 0x94($s1)
    sw $s0, 0x2C($s1)
    blez $v1, 2f
     sw $v0, 0x24($s1)
    lw $v0, 0x9C($s1)
    j 3f
     addiu $v0, $v0, 0x800
2:
    bgez $v1, 4f
     nop
    lw $v0, 0x9C($s1)
    addiu $v0, $v0, -0x800
3:
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x7A($s1)
4:
    lhu $a3, 0x78($s1)
    lhu $v0, 0x7C($s1)
    addu $a0, $s1, $zero
    lh $a2, 0x7A($s1)
    addu $a1, $zero, $zero
    addu $a3, $a3, $v0
    sh $a3, 0x78($s1)
    sll $a3, $a3, 16
    jal ActorTurnDistance
     sra $a3, $a3, 16
    lh $a0, 0x7C($s1)
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    srl $v1, $a1, 31
    slt $v0, $zero, $a0
    and $v0, $v0, $v1
    bne $v0, $zero, 5f
     srl $v0, $a0, 31
    slt $v1, $zero, $a1
    and $v0, $v0, $v1
    beq $v0, $zero, 6f
     nop
5:
    lhu $v0, 0x7A($s1)
    sh $zero, 0x7C($s1)
    j 8f
     sh $v0, 0x78($s1)
6:
    bne $a0, $zero, 8f
     nop
    lhu $v0, 0x7A($s1)
    j 8f
     sh $v0, 0x78($s1)
7:
    lh $a1, 0x38($a0)
    beql $a1, $v1, 8f
     sb $zero, 0x0($s1)
    jal ActorPlay
     nop
    sb $zero, 0x0($s1)
8:
    lh $v0, 0x84($s1)
    blez $v0, 9f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x84($s1)
9:
    li $v0, 0x1
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B8C3C ActorGrowStep
# WHAT IT DOES: One frame of growing or shrinking.
# HOW: Each of the three sizes steps to its goal and stops there.
# Entry: the motion, the model (not used). Exit: nothing.
.section .text.ActorGrowStep, "ax", @progbits
.globl ActorGrowStep
ActorGrowStep:
    lw $v1, 0x6C($a0)
    blez $v1, 1f
     nop
    lw $v0, 0x54($a0)
    lw $a1, 0x60($a0)
    addu $v0, $v0, $v1
    sw $v0, 0x54($a0)
    j 2f
     slt $v0, $a1, $v0
1:
    bgez $v1, 3f
     nop
    lw $v0, 0x54($a0)
    lw $a1, 0x60($a0)
    addu $v0, $v0, $v1
    sw $v0, 0x54($a0)
    slt $v0, $v0, $a1
2:
    beq $v0, $zero, 3f
     nop
    sw $a1, 0x54($a0)
    sw $zero, 0x6C($a0)
3:
    lw $v1, 0x70($a0)
    blez $v1, 4f
     nop
    lw $v0, 0x58($a0)
    lw $a1, 0x64($a0)
    addu $v0, $v0, $v1
    sw $v0, 0x58($a0)
    j 5f
     slt $v0, $a1, $v0
4:
    bgez $v1, 6f
     nop
    lw $v0, 0x58($a0)
    lw $a1, 0x64($a0)
    addu $v0, $v0, $v1
    sw $v0, 0x58($a0)
    slt $v0, $v0, $a1
5:
    beq $v0, $zero, 6f
     nop
    sw $a1, 0x58($a0)
    sw $zero, 0x70($a0)
6:
    lw $v1, 0x74($a0)
    blez $v1, 7f
     nop
    lw $v0, 0x5C($a0)
    lw $a1, 0x68($a0)
    addu $v0, $v0, $v1
    sw $v0, 0x5C($a0)
    j 8f
     slt $v0, $a1, $v0
7:
    bgez $v1, 9f
     nop
    lw $v0, 0x5C($a0)
    lw $a1, 0x68($a0)
    addu $v0, $v0, $v1
    sw $v0, 0x5C($a0)
    slt $v0, $v0, $a1
8:
    beq $v0, $zero, 9f
     nop
    sw $a1, 0x5C($a0)
    sw $zero, 0x74($a0)
9:
    jr $ra
     nop

# @routine 860B8D34 ActorJumpStep
# WHAT IT DOES: One frame of a jump.
# HOW: Adds the speed and the pull; it stands still where it comes down to height 0. The state stays.
# Entry: the motion, the model (not used). Exit: 1.
.section .text.ActorJumpStep, "ax", @progbits
.globl ActorJumpStep
ActorJumpStep:
    addu $t1, $a0, $zero
    lw $v0, 0x24($t1)
    lw $a1, 0x3C($t1)
    lw $v1, 0x28($t1)
    lw $a2, 0x40($t1)
    lw $a0, 0x2C($t1)
    lw $a3, 0x44($t1)
    lw $t0, 0x40($t1)
    addu $v0, $v0, $a1
    addu $v1, $v1, $a2
    addu $a0, $a0, $a3
    sw $v0, 0x24($t1)
    sw $v1, 0x28($t1)
    bgez $t0, 1f
     sw $a0, 0x2C($t1)
    lw $v0, 0x28($t1)
    bgez $v0, 1f
     nop
    sw $zero, 0x3C($t1)
    sw $zero, 0x40($t1)
    sw $zero, 0x44($t1)
    sw $zero, 0x28($t1)
    sw $zero, 0xA0($t1)
1:
    lw $v0, 0x40($t1)
    lw $v1, 0xA0($t1)
    addu $v0, $v0, $v1
    sw $v0, 0x40($t1)
    jr $ra
     li $v0, 0x1

# @routine 860B8DA8 ActorThrownStep
# WHAT IT DOES: One frame of being thrown.
# HOW: As a jump, but on the ground it goes on along x and z until the frames are over.
# Entry: the motion, the model (not used). Exit: 1.
.section .text.ActorThrownStep, "ax", @progbits
.globl ActorThrownStep
ActorThrownStep:
    addiu $sp, $sp, -0x8
    addu $t1, $a0, $zero
    lw $v0, 0x24($t1)
    lw $a1, 0x3C($t1)
    lw $v1, 0x28($t1)
    lw $a2, 0x40($t1)
    lw $a0, 0x2C($t1)
    lw $a3, 0x44($t1)
    lw $t0, 0x40($t1)
    addu $v0, $v0, $a1
    addu $v1, $v1, $a2
    addu $a0, $a0, $a3
    sw $v0, 0x24($t1)
    sw $v1, 0x28($t1)
    bgez $t0, 1f
     sw $a0, 0x2C($t1)
    lw $v0, 0x28($t1)
    bgez $v0, 1f
     nop
    sw $zero, 0x40($t1)
    sw $zero, 0x28($t1)
    sw $zero, 0xA0($t1)
1:
    lw $v0, 0x40($t1)
    lw $v1, 0xA0($t1)
    lh $a0, 0x84($t1)
    addu $v0, $v0, $v1
    sw $v0, 0x40($t1)
    bne $a0, $zero, 2f
     addu $v0, $a0, $zero
    j 3f
     sb $zero, 0x0($t1)
2:
    addiu $v0, $v0, -0x1
    sh $v0, 0x84($t1)
3:
    li $v0, 0x1
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 860B8E38 ActorMotionRun
# WHAT IT DOES: Runs one frame of whatever a figure is doing.
# HOW: Calls the step of its state, then lets it grow. At rest it stops at once and stands up from its lean by a sixth a frame; settling does the same and then takes the pose of standing.
# Entry: the motion, the model. Exit: 1 while it moves; a spin and settling count as rest.
# @table 860BAE50 ActorMotionRun_table
.section .text.ActorMotionRun, "ax", @progbits
.globl ActorMotionRun
ActorMotionRun:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    lb $v1, 0x0($s0)
    addu $s1, $a1, $zero
    sltiu $v0, $v1, 0xC
    beq $v0, $zero, 10f
     addu $s2, $zero, $zero
    sll $v0, $v1, 2
    lui $at, %hi(ActorMotionRun_table)
    addu $at, $at, $v0
    lw $v0, %lo(ActorMotionRun_table)($at)
    jr $v0
     nop
1:
    addu $a0, $s0, $zero
    jal ActorWalkStep
     addu $a1, $s1, $zero
    j 11f
     addu $s2, $v0, $zero
2:
    addu $a0, $s0, $zero
    jal ActorSlideStep
     addu $a1, $s1, $zero
    j 11f
     addu $s2, $v0, $zero
3:
    addu $a0, $s0, $zero
    jal ActorGlideStep
     addu $a1, $s1, $zero
    j 11f
     addu $s2, $v0, $zero
4:
    addu $a0, $s0, $zero
    jal ActorCircleStep
     addu $a1, $s1, $zero
    j 11f
     addu $s2, $v0, $zero
5:
    addu $a0, $s0, $zero
    jal ActorJumpStep
     addu $a1, $s1, $zero
    j 11f
     addu $s2, $v0, $zero
6:
    lh $v1, 0x8E($s0)
    lui $a0, 0x2AAA                      # 0x2AAAAAAB
    ori $a0, $a0, 0xAAAB
    sll $v0, $v1, 8
    subu $v0, $zero, $v0
    mult $v0, $a0
    lhu $a0, 0x7A($s0)
    sw $zero, 0x3C($s0)
    sw $zero, 0x40($s0)
    sw $zero, 0x44($s0)
    sh $zero, 0x7C($s0)
    sra $v0, $v0, 31
    sh $a0, 0x78($s0)
    mfhi $t0
    subu $v0, $t0, $v0
    sra $v0, $v0, 8
    addu $v1, $v1, $v0
    sh $v1, 0x8E($s0)
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    slti $v1, $v1, 0xA
    bnel $v1, $zero, 7f
     sh $zero, 0x8E($s0)
7:
    lh $v0, 0x8E($s0)
    bne $v0, $zero, 12f
     addu $a0, $s0, $zero
    beq $s1, $zero, 11f
     addu $a0, $s1, $zero
    lh $a2, 0x38($s1)
    li $a1, 0x79
    jal ActorPlayThen
     li $a3, 0x1
    j 11f
     sb $zero, 0x0($s0)
8:
    addu $a0, $s0, $zero
    jal ActorThrownStep
     addu $a1, $s1, $zero
    j 11f
     addu $s2, $v0, $zero
9:
    addu $a0, $s0, $zero
    jal ActorSpinStep
     addu $a1, $s1, $zero
    j 12f
     addu $a0, $s0, $zero
10:
    lh $v1, 0x8E($s0)
    lui $a0, 0x2AAA                      # 0x2AAAAAAB
    ori $a0, $a0, 0xAAAB
    sll $v0, $v1, 8
    subu $v0, $zero, $v0
    mult $v0, $a0
    lhu $a0, 0x7A($s0)
    sw $zero, 0x3C($s0)
    sw $zero, 0x40($s0)
    sw $zero, 0x44($s0)
    sh $zero, 0x7C($s0)
    sra $v0, $v0, 31
    sh $a0, 0x78($s0)
    mfhi $t0
    subu $v0, $t0, $v0
    sra $v0, $v0, 8
    addu $v1, $v1, $v0
    sh $v1, 0x8E($s0)
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    slti $v1, $v1, 0xA
    bnel $v1, $zero, 11f
     sh $zero, 0x8E($s0)
11:
    addu $a0, $s0, $zero
12:
    jal ActorGrowStep
     addu $a1, $s1, $zero
    sll $v0, $s2, 16
    sra $v0, $v0, 16
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30
.section .rodata.ActorMotionRun_table, "a", @progbits
ActorMotionRun_table:
    .word 10b
    .word 1b
    .word 1b
    .word 2b
    .word 1b
    .word 3b
    .word 4b
    .word 5b
    .word 1b
    .word 6b
    .word 8b
    .word 9b
