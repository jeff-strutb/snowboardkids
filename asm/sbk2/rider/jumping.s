# Turning round on the board, landing, and the jump up to the choice of a
# trick. The first and the last go in steps, each with its routine.

.set noreorder
.set noat
.set nomacro

# @routine 820B1FCC TurnRoundRun
# WHAT IT DOES: Turns a rider round on its board, so that the other end is ahead.
# HOW: Each step has its routine.
# Entry: the rider. Exit: true when the new step is to run in this frame too.
.section .text.TurnRoundRun, "ax", @progbits
.globl TurnRoundRun
TurnRoundRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0xBBF($a0)
    sll $v0, $v0, 2
    lui $at, %hi(turn_round_steps)
    addu $at, $at, $v0
    lw $v0, %lo(turn_round_steps)($at)
    jalr $v0
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B1FFC TurnRoundBegin
# WHAT IT DOES: Begins the turn round.
# HOW: Two frames of straightening out come first.
# Entry: the rider. Exit: 1, go on at once.
.section .text.TurnRoundBegin, "ax", @progbits
.globl TurnRoundBegin
TurnRoundBegin:
    lbu $v0, 0xBBF($a0)
    li $v1, 0x2
    sw $v1, 0xB8C($a0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($a0)
    jr $ra
     li $v0, 0x1

# @routine 820B2018 TurnRoundStraighten
# WHAT IT DOES: Straightens a rider out before it turns round.
# HOW: Rides on without steering for the frames that were set.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.TurnRoundStraighten, "ax", @progbits
.globl TurnRoundStraighten
TurnRoundStraighten:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    lw $v0, 0xB84($s0)
    lui $v1, 0x2                         # 0x00020000
    and $v0, $v0, $v1
    bne $v0, $zero, 2f
     li $a1, 0x6
    jal GoalReachLap
     addu $a0, $s0, $zero
    beq $v0, $zero, 1f
     nop
    jal LiftTakeRider
     addu $a0, $s0, $zero
    j 9f
     li $v0, 0x1
1:
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 3f
     li $a1, 0x1
    addu $a0, $s0, $zero
2:
    jal RiderSetPart
     nop
    j 9f
     li $v0, 0x1
3:
    lw $v0, 0x450($s0)
    lw $v1, 0xAB8($s0)
    addu $a0, $s0, $zero
    subu $v0, $v0, $v1
    jal BodyStraighten
     sw $v0, 0x450($s0)
    addu $a0, $s0, $zero
    lw $a3, 0xAB0($s0)
    li $a1, 0x200
    jal BoardFriction
     li $a2, 0x200
    jal RiderMoveBoosted
     addu $a0, $s0, $zero
    lh $v0, 0xA92($s0)
    bltz $v0, 5f
     addu $v1, $v0, $zero
    slti $v0, $v0, 0x401
    beql $v0, $zero, 4f
     li $v1, 0x400
4:
    addu $a0, $s0, $zero
    j 7f
     li $a1, 0x2
5:
    subu $v0, $zero, $v1
    addu $v1, $v0, $zero
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x401
    beql $v0, $zero, 6f
     li $v1, 0x400
6:
    addu $a0, $s0, $zero
    li $a1, 0x1
7:
    sll $v0, $v1, 16
    sra $a2, $v0, 16
    srl $v0, $v0, 31
    addu $a2, $a2, $v0
    jal RiderMovePart
     sra $a2, $a2, 1
    lw $v0, 0xB8C($s0)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 8f
     sw $v0, 0xB8C($s0)
    lbu $v0, 0xBBF($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
8:
    jal ItemUseUpdate
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
9:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B214C TurnRoundSwap
# WHAT IT DOES: Makes the other end of the board the one that is ahead.
# HOW: Changes the mark over; the motion that shows it comes next.
# Entry: the rider. Exit: 1, go on at once.
.section .text.TurnRoundSwap, "ax", @progbits
.globl TurnRoundSwap
TurnRoundSwap:
    lbu $v0, 0xBBF($a0)
    lw $v1, 0xB84($a0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($a0)
    andi $v0, $v1, 0x2
    beql $v0, $zero, 1f
     ori $v0, $v1, 0x2
    li $v0, -0x3
    and $v0, $v1, $v0
1:
    sw $v0, 0xB84($a0)
    jr $ra
     li $v0, 0x1

# @routine 820B217C TurnRoundShow
# WHAT IT DOES: Shows the turn round.
# HOW: Rides on without steering till the motion is over. The next turn round has to wait six frames.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.TurnRoundShow, "ax", @progbits
.globl TurnRoundShow
TurnRoundShow:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0xB84($s0)
    lui $v1, 0x2                         # 0x00020000
    and $v0, $v0, $v1
    bne $v0, $zero, 2f
     li $a1, 0x6
    jal GoalReachLap
     addu $a0, $s0, $zero
    beq $v0, $zero, 1f
     nop
    jal LiftTakeRider
     addu $a0, $s0, $zero
    j 5f
     li $v0, 0x1
1:
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 3f
     addu $a0, $s0, $zero
    li $a1, 0x1
2:
    jal RiderSetPart
     nop
    j 5f
     li $v0, 0x1
3:
    lw $v0, 0x450($s0)
    lw $v1, 0xAB8($s0)
    subu $v0, $v0, $v1
    jal BodyStraighten
     sw $v0, 0x450($s0)
    addu $a0, $s0, $zero
    lw $a3, 0xAB0($s0)
    li $a1, 0x200
    jal BoardFriction
     li $a2, 0x200
    jal RiderMoveBoosted
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x6
    beq $v0, $zero, 4f
     li $v0, 0x6
    sb $v0, 0xBC2($s0)
    addu $a0, $s0, $zero
    jal RiderSetPart
     addu $a1, $zero, $zero
4:
    jal ItemUseUpdate
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
5:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B2254 RideLand
# WHAT IT DOES: Lands a rider after a while in the air.
# HOW: The first frame shakes the controller and makes the sound of the ground it lands on, on one kind with a splash. The motion of
#   landing follows without steering. What cuts it short makes the plain sound and the shake as well.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.RideLand, "ax", @progbits
.globl RideLand
RideLand:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0xB84($s0)
    lui $v1, 0x2                         # 0x00020000
    and $v0, $v0, $v1
    bne $v0, $zero, 2f
     li $a1, 0x6
    jal GoalReachLap
     addu $a0, $s0, $zero
    beq $v0, $zero, 1f
     nop
    jal LiftTakeRider
     addu $a0, $s0, $zero
    j 3f
     addu $a0, $s0, $zero
1:
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 4f
     li $a1, 0x1
    addu $a0, $s0, $zero
2:
    jal RiderSetPart
     nop
    addu $a0, $s0, $zero
3:
    jal RumbleStart
     addu $a1, $zero, $zero
    addiu $a0, $s0, 0x434
    jal SoundAt
     li $a1, 0x25
    j 10f
     li $v0, 0x1
4:
    lw $v0, 0x450($s0)
    lw $v1, 0xAB8($s0)
    addu $a0, $s0, $zero
    subu $v0, $v0, $v1
    jal BodyStraighten
     sw $v0, 0x450($s0)
    addu $a0, $s0, $zero
    lw $a3, 0xAB0($s0)
    li $a1, 0x200
    jal BoardFriction
     li $a2, 0x200
    jal RiderMoveBoosted
     addu $a0, $s0, $zero
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 8f
     addu $a0, $s0, $zero
    addiu $v0, $v0, 0x1
    addu $a1, $zero, $zero
    jal RumbleStart
     sb $v0, 0xBBF($s0)
    lbu $v0, 0xBCC($s0)
    li $v1, 0x7
    andi $v0, $v0, 0xF
    bne $v0, $v1, 5f
     addiu $a0, $s0, 0x434
    jal SoundAt
     li $a1, 0x29
5:
    lbu $v0, 0xBCC($s0)
    li $v1, 0x3
    andi $v0, $v0, 0xF
    bne $v0, $v1, 6f
     addiu $a0, $s0, 0x434
    jal RiderRingMakeLight
     addu $a0, $s0, $zero
    addiu $a0, $s0, 0x434
    j 7f
     li $a1, 0xF
6:
    li $a1, 0x25
7:
    jal SoundAt
     nop
    addu $a0, $s0, $zero
8:
    jal RiderMoveOnce
     li $a1, 0x5
    beq $v0, $zero, 9f
     addu $a0, $s0, $zero
    jal RiderSetPart
     addu $a1, $zero, $zero
9:
    jal ItemUseUpdate
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
10:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B23AC JumpRun
# WHAT IT DOES: Takes a rider through a jump and the tricks in it.
# HOW: Each step has its routine.
# Entry: the rider. Exit: true when the new step is to run in this frame too.
.section .text.JumpRun, "ax", @progbits
.globl JumpRun
JumpRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0xBBF($a0)
    sll $v0, $v0, 2
    lui $at, %hi(jump_steps)
    addu $at, $at, $v0
    lw $v0, %lo(jump_steps)($at)
    jalr $v0
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B23DC JumpBegin
# WHAT IT DOES: Begins a jump.
# HOW: Puts the board's tilt into the heading, forgets the last trick and gives the crouch four frames at least.
# Entry: the rider. Exit: 1, go on at once.
.section .text.JumpBegin, "ax", @progbits
.globl JumpBegin
JumpBegin:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v1, 0xBBF($s0)
    lhu $a0, 0xA94($s0)
    lhu $a1, 0xA90($s0)
    li $v0, 0x4
    sw $v0, 0xB8C($s0)
    sh $zero, 0xA90($s0)
    addiu $v1, $v1, 0x1
    addu $a0, $a0, $a1
    sh $a0, 0xA94($s0)
    addu $a0, $s0, $zero
    jal RiderNothing
     sb $v1, 0xBBF($s0)
    li $v0, 0x1
    li $v1, -0x1
    sb $zero, 0xBB5($s0)
    sb $v1, 0xBCD($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B243C JumpCrouch
# WHAT IT DOES: Lets a rider crouch for a jump.
# HOW: Notes whether A was let go; the jump comes when the frames are over. The stick is read for a trick, but the answer
#   is thrown away.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.JumpCrouch, "ax", @progbits
.globl JumpCrouch
JumpCrouch:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0xB84($s0)
    lui $v1, 0x2                         # 0x00020000
    and $v0, $v0, $v1
    bne $v0, $zero, 2f
     li $a1, 0x6
    jal GoalReachLap
     addu $a0, $s0, $zero
    beq $v0, $zero, 1f
     nop
    jal LiftTakeRider
     addu $a0, $s0, $zero
    j 7f
     li $v0, 0x1
1:
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 3f
     addu $a0, $s0, $zero
    li $a1, 0x1
2:
    jal RiderSetPart
     nop
    j 7f
     li $v0, 0x1
3:
    lw $v0, 0x450($s0)
    lw $v1, 0xAB8($s0)
    subu $v0, $v0, $v1
    jal BodyStraighten
     sw $v0, 0x450($s0)
    addu $a0, $s0, $zero
    lw $a3, 0xAB0($s0)
    li $a1, 0x200
    jal BoardFriction
     li $a2, 0x200
    addu $a0, $s0, $zero
    jal RiderMoveBoosted
     addu $s1, $v0, $zero
    lh $v0, 0xB7C($s0)
    andi $v0, $v0, 0x8000
    bne $v0, $zero, 4f
     li $v0, 0x1
    sb $v0, 0xBC0($s0)
4:
    jal RiderTrickDirection
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x3
    lw $v0, 0xB8C($s0)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 5f
     sw $v0, 0xB8C($s0)
    lbu $v0, 0xBBF($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
5:
    addu $a0, $s0, $zero
    jal RideMustTurnRound
     addu $a1, $s1, $zero
    beq $v0, $zero, 6f
     addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0x2
6:
    jal ItemUseUpdate
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
7:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B255C JumpGather
# WHAT IT DOES: Gathers strength for a jump while A is held.
# HOW: The strength grows each frame up to its full amount. Letting go starts the jump; only from a full one does the stick pick
#   a trick. A computer rider that wants a trick has full strength at once.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.JumpGather, "ax", @progbits
.globl JumpGather
JumpGather:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0xB84($s0)
    lui $v1, 0x2                         # 0x00020000
    and $v0, $v0, $v1
    bne $v0, $zero, 2f
     li $a1, 0x6
    jal GoalReachLap
     addu $a0, $s0, $zero
    beq $v0, $zero, 1f
     nop
    jal LiftTakeRider
     addu $a0, $s0, $zero
    j 9f
     li $v0, 0x1
1:
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 3f
     addu $a0, $s0, $zero
    li $a1, 0x1
2:
    jal RiderSetPart
     nop
    j 9f
     li $v0, 0x1
3:
    lw $v0, 0x450($s0)
    lw $v1, 0xAB8($s0)
    subu $v0, $v0, $v1
    jal BodyStraighten
     sw $v0, 0x450($s0)
    addu $a0, $s0, $zero
    lw $a3, 0xAB0($s0)
    li $a1, 0x200
    jal BoardFriction
     li $a2, 0x200
    addu $a0, $s0, $zero
    jal RiderMoveBoosted
     addu $s1, $v0, $zero
    lh $v0, 0xB7C($s0)
    andi $v0, $v0, 0x8000
    bne $v0, $zero, 5f
     nop
    lbu $v0, 0xBDA($s0)
    beq $v0, $zero, 4f
     nop
    lbu $v0, 0xBDC($s0)
    beq $v0, $zero, 4f
     lui $v0, 0x1                         # 0x00010000
    sw $v0, 0xB8C($s0)
4:
    lw $v1, 0xB8C($s0)
    li $v0, 0x1
    sb $v0, 0xBC0($s0)
    ori $v0, $zero, 0xFFFF
    slt $v0, $v0, $v1
    beq $v0, $zero, 6f
     nop
    jal RiderTrickDirection
     addu $a0, $s0, $zero
    j 6f
     sb $v0, 0xBCD($s0)
5:
    jal RiderTrickDirection
     addu $a0, $s0, $zero
    lw $v1, 0xB8C($s0)
    ori $v0, $zero, 0xFFFF
    slt $v0, $v0, $v1
    bne $v0, $zero, 6f
     addiu $v0, $v1, 0x4000
    sw $v0, 0xB8C($s0)
6:
    lbu $v0, 0xBC0($s0)
    beq $v0, $zero, 7f
     addu $a0, $s0, $zero
    lbu $v0, 0xBBF($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s0)
7:
    jal RiderMoveOnce
     li $a1, 0x3
    addu $a0, $s0, $zero
    jal RideMustTurnRound
     addu $a1, $s1, $zero
    beq $v0, $zero, 8f
     addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0x2
8:
    jal ItemUseUpdate
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
9:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B26D0 JumpTakeOff
# WHAT IT DOES: Takes off.
# HOW: Up by the gathered strength and the rider's own, and a little along the board, twice as much with the stick straight up or for a
#   computer rider without a trick. The push is turned the way the rider is tilted and added to the speed.
# Entry: the rider. Exit: 1, go on at once.
.section .text.JumpTakeOff, "ax", @progbits
.globl JumpTakeOff
JumpTakeOff:
    addiu $sp, $sp, -0x70
    sw $s1, 0x64($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x68($sp)
    sw $s0, 0x60($sp)
    lbu $v1, 0xBBF($s1)
    lw $a0, 0xB8C($s1)
    lw $a1, 0xABC($s1)
    li $v0, 0x3
    sb $v0, 0xBC0($s1)
    addiu $v1, $v1, 0x1
    addu $a0, $a0, $a1
    sb $v1, 0xBBF($s1)
    lui $at, %hi(jump_push+0x4)
    sw $a0, %lo(jump_push+0x4)($at)
    lw $v0, 0xB84($s1)
    andi $v0, $v0, 0x2
    bne $v0, $zero, 1f
     lui $v0, 0xFFFE                      # 0xFFFE0000
    lui $v0, 0x2                         # 0x00020000
1:
    lui $at, %hi(jump_push+0x8)
    sw $v0, %lo(jump_push+0x8)($at)
    lbu $v0, 0xBDA($s1)
    beq $v0, $zero, 2f
     li $v0, 0x7
    lbu $v0, 0xBDC($s1)
    bne $v0, $zero, 4f
     addiu $a0, $s1, 0x990
    lh $v0, 0xB98($s1)
    beq $v0, $zero, 5f
     addiu $a1, $s1, 0x970
    j 3f
     nop
2:
    lhu $v1, 0xB7A($s1)
    bne $v1, $v0, 4f
     addiu $a0, $s1, 0x990
3:
    lui $v1, %hi(jump_push+0x8)
    addiu $v1, $v1, %lo(jump_push+0x8)
    lw $v0, 0x0($v1)
    sll $v0, $v0, 1
    sw $v0, 0x0($v1)
    addiu $a0, $s1, 0x990
4:
    addiu $a1, $s1, 0x970
5:
    jal TurnJoin
     addiu $a2, $sp, 0x10
    addiu $a0, $s1, 0x9B0
    addiu $a1, $sp, 0x10
    addiu $s0, $sp, 0x30
    jal TurnJoin
     addu $a2, $s0, $zero
    lui $a0, %hi(jump_push)
    addiu $a0, $a0, %lo(jump_push)
    addu $a1, $s0, $zero
    jal PointTurn
     addiu $a2, $sp, 0x50
    lw $v0, 0x44C($s1)
    lw $v1, 0x50($sp)
    lw $a0, 0xAB8($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x44C($s1)
    lw $v1, 0x54($sp)
    lw $v0, 0x450($s1)
    addu $v1, $v1, $a0
    addu $v0, $v0, $v1
    sw $v0, 0x450($s1)
    lw $v0, 0x454($s1)
    lw $v1, 0x58($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x454($s1)
    li $v0, 0x1
    lw $ra, 0x68($sp)
    lw $s1, 0x64($sp)
    lw $s0, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x70
