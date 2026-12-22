# Tricks: the eight spins and flips of a jump, the grabs that go with them, and
# the points for both.

.set noreorder
.set noat
.set nomacro

# @routine 820B27FC TrickClear
# WHAT IT DOES: Forgets what a rider has won in its last jump.
# HOW: Clears the coins, the points, the kinds done and the count of spins, and the grab.
# Entry: the rider. Exit: nothing.
.section .text.TrickClear, "ax", @progbits
.globl TrickClear
TrickClear:
    sh $zero, 0xBAC($a0)
    sh $zero, 0xBAA($a0)
    sh $zero, 0xBAE($a0)
    sb $zero, 0xBB5($a0)
    sb $zero, 0xBD5($a0)
    jr $ra
     sb $zero, 0xBB6($a0)

# @routine 820B2818 TrickCountSpin
# WHAT IT DOES: Counts a spin.
# HOW: Each spin of a jump is worth more than the one before, up to the eighth. A kind not yet done in this jump is worth a little more,
#   and all eight kinds a lot, once.
# Entry: the rider, the kind. Exit: nothing.
.section .text.TrickCountSpin, "ax", @progbits
.globl TrickCountSpin
TrickCountSpin:
    addu $a2, $a0, $zero
    lb $v0, 0xBB5($a2)
    lhu $v1, 0xBAC($a2)
    sll $v0, $v0, 1
    lui $at, %hi(spin_coins)
    addu $at, $at, $v0
    lhu $v0, %lo(spin_coins)($at)
    lb $a0, 0xBB5($a2)
    addu $v1, $v1, $v0
    lhu $v0, 0xBAA($a2)
    sll $a0, $a0, 1
    sh $v1, 0xBAC($a2)
    lui $v1, %hi(spin_points)
    addu $v1, $v1, $a0
    lhu $v1, %lo(spin_points)($v1)
    lh $a0, 0xBAE($a2)
    addiu $sp, $sp, -0x8
    addu $v0, $v0, $v1
    addu $v1, $a0, $zero
    bne $a0, $zero, 1f
     sh $v0, 0xBAA($a2)
    li $v0, 0x1
    sllv $v0, $v0, $a1
    or $v0, $v1, $v0
    j 3f
     sh $v0, 0xBAE($a2)
1:
    sll $v0, $a1, 24
    sra $a1, $v0, 24
    srav $v0, $a0, $a1
    andi $v0, $v0, 0x1
    bne $v0, $zero, 2f
     nop
    lhu $v0, 0xBAC($a2)
    lhu $v1, 0xBAA($a2)
    addiu $v0, $v0, 0x64
    addiu $v1, $v1, 0xA
    sh $v0, 0xBAC($a2)
    sh $v1, 0xBAA($a2)
2:
    lhu $v0, 0xBAE($a2)
    li $v1, 0x1
    sllv $v1, $v1, $a1
    or $v0, $v0, $v1
    sh $v0, 0xBAE($a2)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    li $v1, 0xFF
    bne $v0, $v1, 3f
     nop
    lhu $v0, 0xBAC($a2)
    lhu $v1, 0xBAA($a2)
    lhu $a0, 0xBAE($a2)
    addiu $v0, $v0, 0x514
    addiu $v1, $v1, 0x235
    ori $a0, $a0, 0x100
    sh $v0, 0xBAC($a2)
    sh $v1, 0xBAA($a2)
    sh $a0, 0xBAE($a2)
3:
    lbu $v0, 0xBB5($a2)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBB5($a2)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    slti $v0, $v0, 0x8
    bne $v0, $zero, 4f
     li $v0, 0x7
    sb $v0, 0xBB5($a2)
4:
    lh $v0, 0xBAC($a2)
    slti $v0, $v0, 0x2710
    bne $v0, $zero, 5f
     li $v0, 0x270F
    sh $v0, 0xBAC($a2)
5:
    lh $v0, 0xBAA($a2)
    slti $v0, $v0, 0x3E8
    bne $v0, $zero, 6f
     li $v0, 0x3E7
    sh $v0, 0xBAA($a2)
6:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 820B2950 TrickCountGrab
# WHAT IT DOES: Counts a grab.
# HOW: As a spin, with four kinds and the same worth for each.
# Entry: the rider, the kind. Exit: nothing.
.section .text.TrickCountGrab, "ax", @progbits
.globl TrickCountGrab
TrickCountGrab:
    addiu $sp, $sp, -0x8
    addu $a2, $a0, $zero
    lhu $v0, 0xBAC($a2)
    lhu $v1, 0xBAA($a2)
    lb $a0, 0xBB6($a2)
    addiu $v0, $v0, 0x1E
    addiu $v1, $v1, 0x1
    sh $v1, 0xBAA($a2)
    addu $v1, $a0, $zero
    bne $a0, $zero, 1f
     sh $v0, 0xBAC($a2)
    li $v0, 0x1
    sllv $v0, $v0, $a1
    or $v0, $v1, $v0
    j 3f
     sb $v0, 0xBB6($a2)
1:
    sll $v0, $a1, 24
    sra $a1, $v0, 24
    srav $v0, $a0, $a1
    andi $v0, $v0, 0x1
    bne $v0, $zero, 2f
     nop
    lhu $v0, 0xBAC($a2)
    lhu $v1, 0xBAA($a2)
    addiu $v0, $v0, 0x14
    addiu $v1, $v1, 0x1
    sh $v0, 0xBAC($a2)
    sh $v1, 0xBAA($a2)
2:
    lbu $v0, 0xBB6($a2)
    li $v1, 0x1
    sllv $v1, $v1, $a1
    or $v0, $v0, $v1
    sb $v0, 0xBB6($a2)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    li $v1, 0xF
    bne $v0, $v1, 3f
     nop
    lhu $v0, 0xBAC($a2)
    lhu $v1, 0xBAA($a2)
    lbu $a0, 0xBB6($a2)
    addiu $v0, $v0, 0x14
    addiu $v1, $v1, 0x3
    ori $a0, $a0, 0x10
    sh $v0, 0xBAC($a2)
    sh $v1, 0xBAA($a2)
    sb $a0, 0xBB6($a2)
3:
    lh $v0, 0xBAC($a2)
    slti $v0, $v0, 0x2710
    bne $v0, $zero, 4f
     li $v0, 0x270F
    sh $v0, 0xBAC($a2)
4:
    lh $v0, 0xBAA($a2)
    slti $v0, $v0, 0x3E8
    bne $v0, $zero, 5f
     li $v0, 0x3E7
    sh $v0, 0xBAA($a2)
5:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 820B2A3C JumpLeaveGround
# WHAT IT DOES: Waits for a rider that has jumped to leave the ground.
# HOW: It has three frames. In the air the chosen spin begins, or the free flight without one. In the air at the very first of them,
#   the jump counts as riding off an edge. Still on the ground after them, the rider rides on.
# Entry: the rider. Exit: true when another step is to run in this frame.
.section .text.JumpLeaveGround, "ax", @progbits
.globl JumpLeaveGround
JumpLeaveGround:
    addiu $sp, $sp, -0x60
    sw $s0, 0x58($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x5C($sp)
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    beql $v0, $zero, 3f
     addu $a0, $s0, $zero
    lbu $v0, 0xBC0($s0)
    sltiu $v0, $v0, 0x3
    beql $v0, $zero, 2f
     addu $a0, $s0, $zero
    jal TrickClear
     nop
    lb $v0, 0xBCD($s0)
    bgez $v0, 1f
     addu $v1, $v0, $zero
    lbu $v1, 0xBBF($s0)
    li $v0, 0x1
    sb $zero, 0xBC0($s0)
    addiu $v1, $v1, 0x1
    j 5f
     sb $v1, 0xBBF($s0)
1:
    addu $a0, $s0, $zero
    addiu $v0, $v1, 0x6
    sb $v0, 0xBBF($a0)
    jal VoiceOneOfThree
     sb $zero, 0xBC0($a0)
    j 5f
     li $v0, 0x1
2:
    jal RiderSetPart
     li $a1, 0x1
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
    lbu $v0, 0xBC0($s0)
    addiu $v0, $v0, -0x1
    sb $v0, 0xBC0($s0)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 4f
     addu $a0, $s0, $zero
    jal RiderSetPart
     addu $a1, $zero, $zero
    addu $a0, $s0, $zero
4:
    jal RiderMoveOnce
     li $a1, 0x3
    jal ItemUseUpdate
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
5:
    lw $ra, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 820B2B3C JumpSteer
# WHAT IT DOES: Steers a rider in the air and lets it use its weapons.
# HOW: Only outside of tricks: the stick turns the heading, a computer rider turns to its next point. In a spin it leaves a trail instead.
# Entry: the rider. Exit: nothing.
.section .text.JumpSteer, "ax", @progbits
.globl JumpSteer
JumpSteer:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v1, 0xB84($s0)
    andi $v0, $v1, 0x1000
    bne $v0, $zero, 6f
     andi $v0, $v1, 0x4000
    lbu $v0, 0xBDA($s0)
    beq $v0, $zero, 4f
     nop
    jal ComputerAim
     nop
    lw $a0, 0xA7C($s0)
    lw $a1, 0xA84($s0)
    lw $a2, 0x434($s0)
    jal DirectionBetween
     lw $a3, 0x43C($s0)
    lhu $a1, 0xA94($s0)
    subu $v0, $v0, $a1
    andi $a0, $v0, 0x1FFF
    slti $v0, $a0, 0x1001
    bne $v0, $zero, 1f
     addu $v1, $a0, $zero
    ori $v1, $a0, 0xE000
1:
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x41
    beql $v0, $zero, 2f
     li $v1, 0x40
2:
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x40
    bnel $v0, $zero, 3f
     li $v1, -0x40
3:
    addu $v0, $a1, $v1
    j 5f
     sh $v0, 0xA94($s0)
4:
    lb $v0, 0xB7A($s0)
    lhu $v1, 0xA94($s0)
    sll $v0, $v0, 2
    subu $v1, $v1, $v0
    sh $v1, 0xA94($s0)
5:
    jal ItemUseUpdate
     addu $a0, $s0, $zero
    j 7f
     nop
6:
    beq $v0, $zero, 7f
     nop
    jal BoardLightsMake
     addu $a0, $s0, $zero
7:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B2C18 JumpEnd
# WHAT IT DOES: Ends a jump when the rider is on the ground.
# HOW: In the middle of a trick it falls. Otherwise it gets the coins, shown and with a sound that goes with their number, and in the game of tricks
#   the points too. Modes without coins pay none, and past the goal nobody is paid.
# Entry: the rider. Exit: 1 when the jump is over, else 0.
.section .text.JumpEnd, "ax", @progbits
.globl JumpEnd
JumpEnd:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lw $v1, 0xB84($s0)
    addu $s1, $v0, $zero
    andi $v0, $v1, 0x1
    bne $v0, $zero, 14f
     addu $v0, $zero, $zero
    andi $v0, $v1, 0x1000
    beq $v0, $zero, 1f
     lui $v0, 0x8                         # 0x00080000
    jal HurtByTrick
     addu $a0, $s0, $zero
    j 14f
     li $v0, 0x1
1:
    and $v0, $v1, $v0
    bne $v0, $zero, 12f
     nop
    lbu $a0, 0x7A($s1)
    andi $v0, $a0, 0xFF
    sltu $v1, $zero, $v0
    xori $v0, $v0, 0x8
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    beq $v1, $zero, 2f
     addiu $v0, $a0, -0x9
    sltiu $v0, $v0, 0x2
    beql $v0, $zero, 2f
     sh $zero, 0xBAC($s0)
2:
    lh $a1, 0xBAC($s0)
    beq $a1, $zero, 7f
     nop
    jal PurseAddCoins
     addu $a0, $s0, $zero
    lbu $v0, 0xBC7($s0)
    bne $v0, $zero, 7f
     nop
    lbu $a0, 0xBB8($s0)
    jal CoinBannerMake
     lh $a1, 0xBAC($s0)
    lh $v1, 0xBAC($s0)
    slti $v0, $v1, 0x96
    xori $v0, $v0, 0x1
    subu $v0, $zero, $v0
    andi $v0, $v0, 0x11D
    ori $a0, $v0, 0x11C
    slti $v0, $v1, 0x12C
    beql $v0, $zero, 3f
     li $a0, 0x11E
3:
    slti $v0, $v1, 0x190
    beql $v0, $zero, 4f
     li $a0, 0x11F
4:
    slti $v0, $v1, 0x1F4
    beql $v0, $zero, 5f
     li $a0, 0x120
5:
    slti $v0, $v1, 0xBB8
    beql $v0, $zero, 6f
     li $a0, 0x121
6:
    jal SoundOnceFullEcho
     li $a1, 0x6
7:
    lbu $v1, 0x7A($s1)
    li $v0, 0x6
    bne $v1, $v0, 12f
     nop
    lh $a0, 0xBAA($s0)
    beq $a0, $zero, 12f
     nop
    jal TrickBannerMake
     nop
    lh $a1, 0xBAA($s0)
    jal PurseAddPoints
     addu $a0, $s0, $zero
    lh $v1, 0xBAA($s0)
    slti $v0, $v1, 0xF
    xori $v0, $v0, 0x1
    subu $v0, $zero, $v0
    andi $v0, $v0, 0x11D
    ori $a0, $v0, 0x11C
    slti $v0, $v1, 0x1E
    beql $v0, $zero, 8f
     li $a0, 0x11E
8:
    slti $v0, $v1, 0x37
    beql $v0, $zero, 9f
     li $a0, 0x11F
9:
    slti $v0, $v1, 0x5F
    beql $v0, $zero, 10f
     li $a0, 0x120
10:
    slti $v0, $v1, 0x3E7
    beql $v0, $zero, 11f
     li $a0, 0x121
11:
    jal SoundOnceFullEcho
     li $a1, 0x6
12:
    lh $v0, 0xBAE($s0)
    beq $v0, $zero, 13f
     addu $a0, $s0, $zero
    jal VoiceWhenFreeFourth
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    li $a1, 0x1
    jal RiderFaceSet
     li $a2, 0xF
    addu $a0, $s0, $zero
13:
    jal RiderSetPart
     li $a1, 0x3
    li $v0, 0x1
14:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B2DDC JumpMove
# WHAT IT DOES: Moves a rider through a jump.
# HOW: The air takes one part in 128 of the way on, the pull its share of the way up, and the board straightens out.
# Entry: the rider. Exit: nothing.
.section .text.JumpMove, "ax", @progbits
.globl JumpMove
JumpMove:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v1, 0x44C($s0)
    lw $a2, 0x450($s0)
    lw $a3, 0xAB8($s0)
    lw $a1, 0x454($s0)
    sra $v0, $v1, 7
    subu $v1, $v1, $v0
    subu $a2, $a2, $a3
    sra $v0, $a1, 7
    subu $a1, $a1, $v0
    sw $v1, 0x44C($s0)
    sw $a2, 0x450($s0)
    jal BodyStraightenInAir
     sw $a1, 0x454($s0)
    jal RiderMoveBoosted
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B2E38 JumpFly
# WHAT IT DOES: Flies a rider through a jump without a spin.
# HOW: The end of the jump, the way, the grabs, the steering.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.JumpFly, "ax", @progbits
.globl JumpFly
JumpFly:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal JumpEnd
     addu $s0, $a0, $zero
    bne $v0, $zero, 1f
     li $v0, 0x1
    jal JumpMove
     addu $a0, $s0, $zero
    jal GrabRun
     addu $a0, $s0, $zero
    jal JumpSteer
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B2E80 SpinBegin
# WHAT IT DOES: Begins a spin.
# HOW: From no turn at all at full speed, with a sound.
# Entry: the rider. Exit: nothing.
.section .text.SpinBegin, "ax", @progbits
.globl SpinBegin
SpinBegin:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v1, 0xBC0($s0)
    lw $a1, 0xB84($s0)
    li $v0, 0x200
    sw $v0, 0xB8C($s0)
    li $v0, -0x1
    sh $zero, 0xA96($s0)
    sh $zero, 0xA98($s0)
    sh $zero, 0xA9A($s0)
    sb $v0, 0xBCD($s0)
    addiu $v1, $v1, 0x1
    ori $a1, $a1, 0x4000
    sb $v1, 0xBC0($s0)
    jal RiderNothing
     sw $a1, 0xB84($s0)
    addiu $a0, $s0, 0x434
    jal SoundAt
     li $a1, 0xB
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B2EE4 SpinListen
# WHAT IT DOES: Begins a spin and listens for the next one.
# HOW: Letting go and pressing A again opens the choice; releasing it once more takes what the stick says, as long as the spin
#   still has its full speed. A computer rider chooses in every frame.
# Entry: the rider, the kind of spin. Exit: nothing.
.section .text.SpinListen, "ax", @progbits
.globl SpinListen
SpinListen:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lbu $a0, 0xBC0($s0)
    li $v0, 0x1
    andi $v1, $a0, 0xFF
    beq $v1, $v0, 3f
     addu $s1, $a1, $zero
    slti $v0, $v1, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $v1, $zero, 2f
     nop
    j 8f
     nop
1:
    beq $v1, $v0, 5f
     nop
    j 8f
     nop
2:
    jal SpinBegin
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    sll $a1, $s1, 24
    jal TrickCountSpin
     sra $a1, $a1, 24
    j 8f
     nop
3:
    lbu $v0, 0xBDA($s0)
    bne $v0, $zero, 4f
     addiu $v0, $a0, 0x1
    lh $v0, 0xB7C($s0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 8f
     addiu $v0, $a0, 0x1
4:
    j 8f
     sb $v0, 0xBC0($s0)
5:
    lbu $v0, 0xBDA($s0)
    bne $v0, $zero, 6f
     nop
    lh $v0, 0xB7C($s0)
    andi $v0, $v0, 0x8000
    bne $v0, $zero, 7f
     li $v0, 0x200
    lw $v1, 0xB8C($s0)
    bne $v1, $v0, 8f
     nop
6:
    jal RiderTrickDirection
     addu $a0, $s0, $zero
    j 8f
     sb $v0, 0xBCD($s0)
7:
    jal RiderTrickDirection
     addu $a0, $s0, $zero
8:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B2FD0 SpinFlip
# WHAT IT DOES: Turns a rider through spin 1 of a jump, a flip about the axis across the board.
# HOW: One full turn. Past the half it slows down when no other spin is chosen; at the end the chosen one begins at once.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.SpinFlip, "ax", @progbits
.globl SpinFlip
SpinFlip:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal JumpEnd
     addu $s0, $a0, $zero
    bne $v0, $zero, 5f
     li $v0, 0x1
    addu $a0, $s0, $zero
    jal SpinListen
     addu $a1, $zero, $zero
    jal JumpMove
     addu $a0, $s0, $zero
    lw $a0, 0xB8C($s0)
    beq $a0, $zero, 4f
     nop
    lh $v0, 0xA96($s0)
    slti $v0, $v0, 0x1001
    bne $v0, $zero, 1f
     li $v0, -0x1
    lb $v1, 0xBCD($s0)
    bne $v1, $v0, 1f
     addiu $v0, $a0, -0x22
    sw $v0, 0xB8C($s0)
1:
    lw $v1, 0xB8C($s0)
    lhu $v0, 0xA96($s0)
    addu $v0, $v0, $v1
    sh $v0, 0xA96($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x2000
    bne $v0, $zero, 3f
     nop
    lb $v0, 0xBCD($s0)
    sw $zero, 0xB8C($s0)
    bgez $v0, 2f
     addu $v1, $v0, $zero
    lw $v0, 0xB84($s0)
    li $v1, -0x4001
    and $v0, $v0, $v1
    j 4f
     sw $v0, 0xB84($s0)
2:
    addiu $v0, $v1, 0x6
    sb $v0, 0xBBF($s0)
    j 4f
     sb $zero, 0xBC0($s0)
3:
    jal BodyTumble
     addu $a0, $s0, $zero
4:
    jal GrabRun
     addu $a0, $s0, $zero
    jal JumpSteer
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B30B0 SpinFlipBack
# WHAT IT DOES: Turns a rider through spin 2 of a jump, the same flip the other way.
# HOW: As SpinFlip, with its own axes.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.SpinFlipBack, "ax", @progbits
.globl SpinFlipBack
SpinFlipBack:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal JumpEnd
     addu $s0, $a0, $zero
    bne $v0, $zero, 5f
     li $v0, 0x1
    addu $a0, $s0, $zero
    jal SpinListen
     li $a1, 0x1
    jal JumpMove
     addu $a0, $s0, $zero
    lw $a0, 0xB8C($s0)
    beq $a0, $zero, 4f
     nop
    lh $v0, 0xA96($s0)
    slti $v0, $v0, -0x1000
    beq $v0, $zero, 1f
     li $v0, -0x1
    lb $v1, 0xBCD($s0)
    bne $v1, $v0, 1f
     addiu $v0, $a0, -0x22
    sw $v0, 0xB8C($s0)
1:
    lw $v1, 0xB8C($s0)
    lhu $v0, 0xA96($s0)
    subu $v0, $v0, $v1
    sh $v0, 0xA96($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x1FFF
    beq $v0, $zero, 3f
     nop
    lb $v0, 0xBCD($s0)
    sw $zero, 0xB8C($s0)
    bgez $v0, 2f
     addu $v1, $v0, $zero
    lw $v0, 0xB84($s0)
    li $v1, -0x4001
    and $v0, $v0, $v1
    j 4f
     sw $v0, 0xB84($s0)
2:
    addiu $v0, $v1, 0x6
    sb $v0, 0xBBF($s0)
    j 4f
     sb $zero, 0xBC0($s0)
3:
    jal BodyTumble
     addu $a0, $s0, $zero
4:
    jal GrabRun
     addu $a0, $s0, $zero
    jal JumpSteer
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B3190 SpinTurn
# WHAT IT DOES: Turns a rider through spin 3 of a jump, a spin about the upright axis.
# HOW: As SpinFlip, with its own axes.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.SpinTurn, "ax", @progbits
.globl SpinTurn
SpinTurn:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal JumpEnd
     addu $s0, $a0, $zero
    bne $v0, $zero, 5f
     li $v0, 0x1
    addu $a0, $s0, $zero
    jal SpinListen
     li $a1, 0x2
    jal JumpMove
     addu $a0, $s0, $zero
    lw $a0, 0xB8C($s0)
    beq $a0, $zero, 4f
     nop
    lh $v0, 0xA98($s0)
    slti $v0, $v0, -0x1000
    beq $v0, $zero, 1f
     li $v0, -0x1
    lb $v1, 0xBCD($s0)
    bne $v1, $v0, 1f
     addiu $v0, $a0, -0x22
    sw $v0, 0xB8C($s0)
1:
    lw $v1, 0xB8C($s0)
    lhu $v0, 0xA98($s0)
    subu $v0, $v0, $v1
    sh $v0, 0xA98($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x1FFF
    beq $v0, $zero, 3f
     nop
    lb $v0, 0xBCD($s0)
    sw $zero, 0xB8C($s0)
    bgez $v0, 2f
     addu $v1, $v0, $zero
    lw $v0, 0xB84($s0)
    li $v1, -0x4001
    and $v0, $v0, $v1
    j 4f
     sw $v0, 0xB84($s0)
2:
    addiu $v0, $v1, 0x6
    sb $v0, 0xBBF($s0)
    j 4f
     sb $zero, 0xBC0($s0)
3:
    jal BodyTumble
     addu $a0, $s0, $zero
4:
    jal GrabRun
     addu $a0, $s0, $zero
    jal JumpSteer
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B3270 SpinTurnBack
# WHAT IT DOES: Turns a rider through spin 4 of a jump, the same spin the other way.
# HOW: As SpinFlip, with its own axes.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.SpinTurnBack, "ax", @progbits
.globl SpinTurnBack
SpinTurnBack:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal JumpEnd
     addu $s0, $a0, $zero
    bne $v0, $zero, 5f
     li $v0, 0x1
    addu $a0, $s0, $zero
    jal SpinListen
     li $a1, 0x3
    jal JumpMove
     addu $a0, $s0, $zero
    lw $a0, 0xB8C($s0)
    beq $a0, $zero, 4f
     nop
    lh $v0, 0xA98($s0)
    slti $v0, $v0, 0x1001
    bne $v0, $zero, 1f
     li $v0, -0x1
    lb $v1, 0xBCD($s0)
    bne $v1, $v0, 1f
     addiu $v0, $a0, -0x22
    sw $v0, 0xB8C($s0)
1:
    lw $v1, 0xB8C($s0)
    lhu $v0, 0xA98($s0)
    addu $v0, $v0, $v1
    sh $v0, 0xA98($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x2000
    bne $v0, $zero, 3f
     nop
    lb $v0, 0xBCD($s0)
    sw $zero, 0xB8C($s0)
    bgez $v0, 2f
     addu $v1, $v0, $zero
    lw $v0, 0xB84($s0)
    li $v1, -0x4001
    and $v0, $v0, $v1
    j 4f
     sw $v0, 0xB84($s0)
2:
    addiu $v0, $v1, 0x6
    sb $v0, 0xBBF($s0)
    j 4f
     sb $zero, 0xBC0($s0)
3:
    jal BodyTumble
     addu $a0, $s0, $zero
4:
    jal GrabRun
     addu $a0, $s0, $zero
    jal JumpSteer
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B3350 SpinBoth
# WHAT IT DOES: Turns a rider through spin 5 of a jump, flip and spin at once.
# HOW: As SpinFlip, with its own axes.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.SpinBoth, "ax", @progbits
.globl SpinBoth
SpinBoth:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal JumpEnd
     addu $s0, $a0, $zero
    bne $v0, $zero, 5f
     li $v0, 0x1
    addu $a0, $s0, $zero
    jal SpinListen
     li $a1, 0x4
    jal JumpMove
     addu $a0, $s0, $zero
    lw $a0, 0xB8C($s0)
    beq $a0, $zero, 4f
     nop
    lh $v0, 0xA96($s0)
    slti $v0, $v0, 0x1001
    bne $v0, $zero, 1f
     li $v0, -0x1
    lb $v1, 0xBCD($s0)
    bne $v1, $v0, 1f
     addiu $v0, $a0, -0x22
    sw $v0, 0xB8C($s0)
1:
    lw $v1, 0xB8C($s0)
    lhu $v0, 0xA96($s0)
    lw $a0, 0xB8C($s0)
    addu $v0, $v0, $v1
    sh $v0, 0xA96($s0)
    lhu $v0, 0xA98($s0)
    lh $v1, 0xA96($s0)
    subu $v0, $v0, $a0
    slti $v1, $v1, 0x2000
    bne $v1, $zero, 3f
     sh $v0, 0xA98($s0)
    lb $v0, 0xBCD($s0)
    sw $zero, 0xB8C($s0)
    bgez $v0, 2f
     addu $v1, $v0, $zero
    lw $v0, 0xB84($s0)
    li $v1, -0x4001
    and $v0, $v0, $v1
    j 4f
     sw $v0, 0xB84($s0)
2:
    addiu $v0, $v1, 0x6
    sb $v0, 0xBBF($s0)
    j 4f
     sb $zero, 0xBC0($s0)
3:
    jal BodyTumble
     addu $a0, $s0, $zero
4:
    jal GrabRun
     addu $a0, $s0, $zero
    jal JumpSteer
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B3438 SpinBothSecond
# WHAT IT DOES: Turns a rider through spin 6 of a jump, flip and spin at once, the second way.
# HOW: As SpinFlip, with its own axes.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.SpinBothSecond, "ax", @progbits
.globl SpinBothSecond
SpinBothSecond:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal JumpEnd
     addu $s0, $a0, $zero
    bne $v0, $zero, 5f
     li $v0, 0x1
    addu $a0, $s0, $zero
    jal SpinListen
     li $a1, 0x5
    jal JumpMove
     addu $a0, $s0, $zero
    lw $a0, 0xB8C($s0)
    beq $a0, $zero, 4f
     nop
    lh $v0, 0xA96($s0)
    slti $v0, $v0, 0x1001
    bne $v0, $zero, 1f
     li $v0, -0x1
    lb $v1, 0xBCD($s0)
    bne $v1, $v0, 1f
     addiu $v0, $a0, -0x22
    sw $v0, 0xB8C($s0)
1:
    lw $v1, 0xB8C($s0)
    lhu $v0, 0xA96($s0)
    lw $a0, 0xB8C($s0)
    addu $v0, $v0, $v1
    sh $v0, 0xA96($s0)
    lhu $v0, 0xA98($s0)
    lh $v1, 0xA96($s0)
    addu $v0, $v0, $a0
    slti $v1, $v1, 0x2000
    bne $v1, $zero, 3f
     sh $v0, 0xA98($s0)
    lb $v0, 0xBCD($s0)
    sw $zero, 0xB8C($s0)
    bgez $v0, 2f
     addu $v1, $v0, $zero
    lw $v0, 0xB84($s0)
    li $v1, -0x4001
    and $v0, $v0, $v1
    j 4f
     sw $v0, 0xB84($s0)
2:
    addiu $v0, $v1, 0x6
    sb $v0, 0xBBF($s0)
    j 4f
     sb $zero, 0xBC0($s0)
3:
    jal BodyTumble
     addu $a0, $s0, $zero
4:
    jal GrabRun
     addu $a0, $s0, $zero
    jal JumpSteer
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B3520 SpinBothThird
# WHAT IT DOES: Turns a rider through spin 7 of a jump, flip and spin at once, the third way.
# HOW: As SpinFlip, with its own axes.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.SpinBothThird, "ax", @progbits
.globl SpinBothThird
SpinBothThird:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal JumpEnd
     addu $s0, $a0, $zero
    bne $v0, $zero, 5f
     li $v0, 0x1
    addu $a0, $s0, $zero
    jal SpinListen
     li $a1, 0x6
    jal JumpMove
     addu $a0, $s0, $zero
    lw $a0, 0xB8C($s0)
    beq $a0, $zero, 4f
     nop
    lh $v0, 0xA96($s0)
    slti $v0, $v0, -0x1000
    beq $v0, $zero, 1f
     li $v0, -0x1
    lb $v1, 0xBCD($s0)
    bne $v1, $v0, 1f
     addiu $v0, $a0, -0x22
    sw $v0, 0xB8C($s0)
1:
    lw $v1, 0xB8C($s0)
    lhu $v0, 0xA96($s0)
    lw $a0, 0xB8C($s0)
    subu $v0, $v0, $v1
    sh $v0, 0xA96($s0)
    lhu $v0, 0xA98($s0)
    lh $v1, 0xA96($s0)
    subu $v0, $v0, $a0
    slti $v1, $v1, -0x1FFF
    beq $v1, $zero, 3f
     sh $v0, 0xA98($s0)
    lb $v0, 0xBCD($s0)
    sw $zero, 0xB8C($s0)
    bgez $v0, 2f
     addu $v1, $v0, $zero
    lw $v0, 0xB84($s0)
    li $v1, -0x4001
    and $v0, $v0, $v1
    j 4f
     sw $v0, 0xB84($s0)
2:
    addiu $v0, $v1, 0x6
    sb $v0, 0xBBF($s0)
    j 4f
     sb $zero, 0xBC0($s0)
3:
    jal BodyTumble
     addu $a0, $s0, $zero
4:
    jal GrabRun
     addu $a0, $s0, $zero
    jal JumpSteer
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B3608 SpinBothFourth
# WHAT IT DOES: Turns a rider through spin 8 of a jump, flip and spin at once, the fourth way.
# HOW: As SpinFlip, with its own axes.
# Entry: the rider. Exit: true when another part is to run in this frame.
.section .text.SpinBothFourth, "ax", @progbits
.globl SpinBothFourth
SpinBothFourth:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal JumpEnd
     addu $s0, $a0, $zero
    bne $v0, $zero, 5f
     li $v0, 0x1
    addu $a0, $s0, $zero
    jal SpinListen
     li $a1, 0x7
    jal JumpMove
     addu $a0, $s0, $zero
    lw $a0, 0xB8C($s0)
    beq $a0, $zero, 4f
     nop
    lh $v0, 0xA96($s0)
    slti $v0, $v0, -0x1000
    beq $v0, $zero, 1f
     li $v0, -0x1
    lb $v1, 0xBCD($s0)
    bne $v1, $v0, 1f
     addiu $v0, $a0, -0x22
    sw $v0, 0xB8C($s0)
1:
    lw $v1, 0xB8C($s0)
    lhu $v0, 0xA96($s0)
    lw $a0, 0xB8C($s0)
    subu $v0, $v0, $v1
    sh $v0, 0xA96($s0)
    lhu $v0, 0xA98($s0)
    lh $v1, 0xA96($s0)
    addu $v0, $v0, $a0
    slti $v1, $v1, -0x1FFF
    beq $v1, $zero, 3f
     sh $v0, 0xA98($s0)
    lb $v0, 0xBCD($s0)
    sw $zero, 0xB8C($s0)
    bgez $v0, 2f
     addu $v1, $v0, $zero
    lw $v0, 0xB84($s0)
    li $v1, -0x4001
    and $v0, $v0, $v1
    j 4f
     sw $v0, 0xB84($s0)
2:
    addiu $v0, $v1, 0x6
    sb $v0, 0xBBF($s0)
    j 4f
     sb $zero, 0xBC0($s0)
3:
    jal BodyTumble
     addu $a0, $s0, $zero
4:
    jal GrabRun
     addu $a0, $s0, $zero
    jal JumpSteer
     addu $a0, $s0, $zero
    addu $v0, $zero, $zero
5:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B36F0 GrabAsked
# WHAT IT DOES: Tells which grab a rider begins.
# HOW: By the trick button pressed in this frame; left and right change over when the board goes backwards. A computer rider's wish is
#   one kind only and is taken once.
# Entry: the rider. Exit: the grab's motion, 0 for none.
.section .text.GrabAsked, "ax", @progbits
.globl GrabAsked
GrabAsked:
    lhu $a1, 0xB7E($a0)
    andi $v0, $a1, 0x8
    sltu $v0, $zero, $v0
    subu $v0, $zero, $v0
    andi $v1, $v0, 0x17
    andi $v0, $a1, 0x4
    bnel $v0, $zero, 1f
     li $v1, 0x19
1:
    andi $v0, $a1, 0x1
    beq $v0, $zero, 2f
     nop
    lw $v0, 0xB84($a0)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 2f
     li $v1, 0x15
    li $v1, 0x13
2:
    lhu $v0, 0xB7E($a0)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 3f
     nop
    lw $v0, 0xB84($a0)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 3f
     li $v1, 0x13
    li $v1, 0x15
3:
    lbu $v0, 0xBDA($a0)
    beq $v0, $zero, 4f
     nop
    lbu $a1, 0xBDC($a0)
    andi $v0, $a1, 0x8
    beq $v0, $zero, 4f
     nop
    andi $v0, $a1, 0xF7
    sb $v0, 0xBDC($a0)
    li $v1, 0x15
4:
    jr $ra
     addu $v0, $v1, $zero

# @routine 820B3784 GrabRun
# WHAT IT DOES: Runs the grabs of a jump.
# HOW: The hand goes to the board, which counts when it is there, and back again. A grab asked for meanwhile follows. While a grab
#   or a spin goes on, the rider is marked as in a trick, and landing then is a fall.
# Entry: the rider. Exit: nothing.
.section .text.GrabRun, "ax", @progbits
.globl GrabRun
GrabRun:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $a0, 0xBD5($s0)
    li $v0, 0x1
    andi $v1, $a0, 0xFF
    beq $v1, $v0, 3f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $v1, $zero, 2f
     addiu $v0, $a0, 0x1
    j 13f
     nop
1:
    beq $v1, $v0, 5f
     li $v0, 0x3
    beq $v1, $v0, 10f
     nop
    j 13f
     nop
2:
    sb $v0, 0xBD5($s0)
    li $v0, 0x4
    sb $v0, 0xBD6($s0)
3:
    jal GrabAsked
     addu $a0, $s0, $zero
    addu $a0, $v0, $zero
    beq $a0, $zero, 4f
     nop
    lbu $v0, 0xBD5($s0)
    lw $v1, 0xB84($s0)
    sb $a0, 0xBD6($s0)
    sb $zero, 0xBD7($s0)
    addiu $v0, $v0, 0x1
    ori $v1, $v1, 0x8000
    sb $v0, 0xBD5($s0)
    sw $v1, 0xB84($s0)
4:
    lbu $a1, 0xBD6($s0)
    jal RiderMoveOnce
     addu $a0, $s0, $zero
    j 13f
     nop
5:
    lbu $a1, 0xBD6($s0)
    jal RiderMoveOnce
     addu $a0, $s0, $zero
    beq $v0, $zero, 12f
     li $v0, 0x17
    lbu $v1, 0xBD6($s0)
    bne $v1, $v0, 6f
     li $v0, 0x19
    addu $a0, $s0, $zero
    jal TrickCountGrab
     addu $a1, $zero, $zero
    lbu $v1, 0xBD6($s0)
    li $v0, 0x19
6:
    bne $v1, $v0, 7f
     addu $a0, $s0, $zero
    jal TrickCountGrab
     li $a1, 0x1
7:
    lbu $v1, 0xBD6($s0)
    li $v0, 0x15
    bne $v1, $v0, 8f
     li $v0, 0x13
    addu $a0, $s0, $zero
    jal TrickCountGrab
     li $a1, 0x2
    lbu $v1, 0xBD6($s0)
    li $v0, 0x13
8:
    bne $v1, $v0, 9f
     addu $a0, $s0, $zero
    jal TrickCountGrab
     li $a1, 0x3
9:
    lbu $v0, 0xBD5($s0)
    lbu $v1, 0xBD6($s0)
    addiu $v0, $v0, 0x1
    addiu $v1, $v1, 0x1
    sb $v0, 0xBD5($s0)
    j 12f
     sb $v1, 0xBD6($s0)
10:
    lbu $a1, 0xBD6($s0)
    jal RiderMoveOnce
     addu $a0, $s0, $zero
    beq $v0, $zero, 12f
     nop
    lbu $v0, 0xBD7($s0)
    beq $v0, $zero, 11f
     li $v0, 0x2
    lbu $v1, 0xBD7($s0)
    sb $v0, 0xBD5($s0)
    sb $zero, 0xBD7($s0)
    j 13f
     sb $v1, 0xBD6($s0)
11:
    lui $a0, 0xFFFF                      # 0xFFFF7FFF
    lw $v1, 0xB84($s0)
    ori $a0, $a0, 0x7FFF
    li $v0, 0x1
    sb $v0, 0xBD5($s0)
    and $v1, $v1, $a0
    sw $v1, 0xB84($s0)
12:
    jal GrabAsked
     addu $a0, $s0, $zero
    addu $a0, $v0, $zero
    bnel $a0, $zero, 13f
     sb $a0, 0xBD7($s0)
13:
    lw $v1, 0xB84($s0)
    andi $v0, $v1, 0xC000
    bne $v0, $zero, 14f
     ori $v0, $v1, 0x1000
    li $v0, -0x1001
    and $v0, $v1, $v0
14:
    sw $v0, 0xB84($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
