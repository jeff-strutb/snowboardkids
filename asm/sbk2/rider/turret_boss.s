# The boss of course 3. He rides in a vehicle of three parts whose
# upper part turns to the first rider and shoots. When he is beaten the lower
# part bursts and the rest drops down.

.set noreorder
.set noat
.set nomacro

# @routine 8F0BB2B0 TurretBossRun
# WHAT IT DOES: Runs the boss for one frame.
# HOW: A player may ride him; then stick and buttons are read here. Chooses his top speed by the distance to the first
#   rider, so that he holds back when he is far ahead; every ghost that hangs on to him takes a quarter off. The speed
#   follows by 0x100 up or 0x80 down a frame. A hit that waits puts him in the hit state. His states then run until one
#   says it is done. At the end his parts and the places others touch him at are made.
# Entry: the rider. Exit: nothing.
.section .text.TurretBossRun, "ax", @progbits
.globl TurretBossRun
TurretBossRun:
    addiu $sp, $sp, -0x70
    sw $s3, 0x64($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x68($sp)
    sw $s2, 0x60($sp)
    sw $s1, 0x5C($sp)
    jal SceneMemory
     sw $s0, 0x58($sp)
    lbu $v1, 0xBC7($s3)
    beq $v1, $zero, 1f
     addu $s0, $v0, $zero
    jal ComputerAim
     addu $a0, $s3, $zero
    j 4f
     addiu $a0, $s3, 0x440
1:
    lbu $v0, 0xBB8($s3)
    lui $at, %hi(pads_stick_x)
    addu $at, $at, $v0
    lb $v0, %lo(pads_stick_x)($at)
    bltzl $v0, 2f
     addiu $v0, $v0, 0x3
2:
    lbu $v1, 0xBB8($s3)
    sra $v0, $v0, 2
    sb $v0, 0xB7A($s3)
    lui $v0, %hi(pads_stick_y)
    addu $v0, $v0, $v1
    lb $v0, %lo(pads_stick_y)($v0)
    bltzl $v0, 3f
     addiu $v0, $v0, 0x3
3:
    lhu $a0, 0xB7C($s3)
    lbu $v1, 0xBB8($s3)
    sra $v0, $v0, 2
    sb $v0, 0xB7B($s3)
    sll $v1, $v1, 2
    sh $a0, 0xB82($s3)
    lhu $v0, 0xB82($s3)
    lui $at, %hi(pads_held)
    addu $at, $at, $v1
    lw $v1, %lo(pads_held)($at)
    nor $v0, $zero, $v0
    sh $v1, 0xB7C($s3)
    and $v1, $v1, $v0
    sh $v1, 0xB7E($s3)
    addiu $a0, $s3, 0x440
4:
    addiu $a1, $s3, 0x434
    lw $v0, 0x434($s3)
    lw $t0, 0x440($s3)
    lw $v1, 0x438($s3)
    lw $t1, 0x444($s3)
    lw $a3, 0x43C($s3)
    lw $t2, 0x448($s3)
    li $a2, 0xC
    subu $v0, $v0, $t0
    subu $v1, $v1, $t1
    subu $a3, $a3, $t2
    sw $v0, 0x44C($s3)
    sw $v1, 0x450($s3)
    jal memcpy
     sw $a3, 0x454($s3)
    lw $v0, 0x10($s0)
    lw $t0, 0x434($s3)
    lw $a3, 0x438($s3)
    lw $v1, 0x43C($s3)
    lw $a0, 0x434($v0)
    lw $a1, 0x438($v0)
    lw $a2, 0x43C($v0)
    subu $a0, $t0, $a0
    subu $a1, $a3, $a1
    jal LengthOfLine
     subu $a2, $v1, $a2
    lbu $a0, 0xBC4($s3)
    lui $v1, 0x100                       # 0x01000000
    slt $v1, $v1, $v0
    sltiu $a0, $a0, 0x1
    and $a0, $a0, $v1
    beq $a0, $zero, 5f
     addu $a0, $zero, $zero
    jal RiderTopSpeed
     addu $a1, $zero, $zero
    j 6f
     lui $v1, 0xFFFC                      # 0xFFFC0000
5:
    jal RiderTopSpeed
     addu $a1, $zero, $zero
    lui $v1, 0x18                        # 0x00180000
6:
    addu $v0, $v0, $v1
    sw $v0, 0xAA4($s3)
    lw $v0, 0xAA4($s3)
    lui $v1, 0x18                        # 0x00180000
    slt $v0, $v1, $v0
    bnel $v0, $zero, 7f
     sw $v1, 0xAA4($s3)
7:
    lbu $v0, 0xBCF($s3)
    blez $v0, 9f
     addu $a0, $zero, $zero
    addu $a1, $v0, $zero
8:
    lw $v0, 0xAA4($s3)
    addiu $a0, $a0, 0x1
    sra $v1, $v0, 2
    subu $v0, $v0, $v1
    sw $v0, 0xAA4($s3)
    slt $v0, $a0, $a1
    bne $v0, $zero, 8b
     nop
9:
    lw $v0, 0xAA4($s3)
    lw $a3, 0xAA8($s3)
    subu $a2, $v0, $a3
    slti $v0, $a2, 0x101
    beql $v0, $zero, 10f
     li $a2, 0x100
10:
    slti $v0, $a2, -0x80
    bnel $v0, $zero, 11f
     li $a2, -0x80
11:
    lui $a0, 0xFFFB                      # 0xFFFBFFFF
    lw $v1, 0xB84($s3)
    lbu $a1, 0xBBD($s3)
    ori $a0, $a0, 0xFFFF
    addu $v0, $a3, $a2
    sw $v0, 0xAA8($s3)
    li $v0, 0x3
    and $v1, $v1, $a0
    beq $a1, $v0, 14f
     sw $v1, 0xB84($s3)
    lh $v1, 0xAC2($s3)
    beq $v1, $zero, 14f
     li $v0, 0x3D
    beq $v1, $v0, 12f
     li $v0, 0x3E
    bnel $v1, $v0, 15f
     sh $zero, 0xAC2($s3)
    li $v0, 0x2
    sb $v0, 0xBBD($s3)
    j 13f
     sb $zero, 0xBBE($s3)
12:
    li $v0, 0x2
    sb $v0, 0xBBD($s3)
    li $v0, 0x1
    sb $v0, 0xBBE($s3)
13:
    sb $zero, 0xBBF($s3)
    sb $zero, 0xBC0($s3)
    sw $zero, 0x474($s3)
14:
    sh $zero, 0xAC2($s3)
15:
    lui $s0, %hi(turret_boss_states)
    addiu $s0, $s0, %lo(turret_boss_states)
16:
    lbu $v0, 0xBBD($s3)
    sll $v0, $v0, 2
    addu $v0, $v0, $s0
    lw $v0, 0x0($v0)
    jalr $v0
     addu $a0, $s3, $zero
    bne $v0, $zero, 16b
     addiu $s2, $s3, 0x9B0
    lhu $a1, 0xA92($s3)
    jal TurnZ
     addu $a0, $s2, $zero
    lhu $a1, 0xA8E($s3)
    lhu $a2, 0xA90($s3)
    addiu $s0, $s3, 0x990
    jal TurnXY
     addu $a0, $s0, $zero
    lhu $a1, 0xA94($s3)
    addiu $s1, $s3, 0x970
    jal TurnY
     addu $a0, $s1, $zero
    addu $a0, $s2, $zero
    addu $a1, $s0, $zero
    jal XformJoin
     addiu $a2, $sp, 0x10
    addiu $a0, $sp, 0x10
    addu $a1, $s1, $zero
    addiu $s0, $sp, 0x30
    jal XformJoin
     addu $a2, $s0, $zero
    lw $v0, 0x44($sp)
    lw $v1, 0x984($s3)
    subu $v0, $v0, $v1
    sw $v0, 0x44($sp)
    lw $v0, 0x48($sp)
    lw $v1, 0x988($s3)
    lui $a0, %hi(turret_boss_middle)
    addiu $a0, $a0, %lo(turret_boss_middle)
    addu $a1, $s0, $zero
    subu $v0, $v0, $v1
    sw $v0, 0x48($sp)
    lw $v0, 0x4C($sp)
    lw $v1, 0x98C($s3)
    addiu $s0, $s3, 0xAD4
    addu $a2, $s0, $zero
    subu $v0, $v0, $v1
    jal PointThroughXform
     sw $v0, 0x4C($sp)
    addiu $a0, $s3, 0xB58
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0xC
    jal TouchAddTarget
     addiu $a0, $s3, 0xB50
    jal TurretBossPartsMake
     addu $a0, $s3, $zero
    lui $s0, %hi(turret_boss_touch_points)
    addiu $s0, $s0, %lo(turret_boss_touch_points)
    addu $a0, $s0, $zero
    addiu $a1, $s3, 0x38
    jal PointThroughXform
     addiu $a2, $s3, 0xAE4
    addiu $a0, $s0, 0xC
    addiu $a1, $s3, 0x74
    lw $v0, 0xAE4($s3)
    lw $t0, 0x984($s3)
    lw $v1, 0xAE8($s3)
    lw $t1, 0x988($s3)
    lw $a3, 0xAEC($s3)
    lw $t2, 0x98C($s3)
    addiu $a2, $s3, 0xAF0
    subu $v0, $v0, $t0
    subu $v1, $v1, $t1
    subu $a3, $a3, $t2
    sw $v0, 0xAE4($s3)
    sw $v1, 0xAE8($s3)
    jal PointThroughXform
     sw $a3, 0xAEC($s3)
    lw $v0, 0xAF0($s3)
    lw $a1, 0x984($s3)
    lw $v1, 0xAF4($s3)
    lw $a2, 0x988($s3)
    lw $a0, 0xAF8($s3)
    lw $a3, 0x98C($s3)
    subu $v0, $v0, $a1
    subu $v1, $v1, $a2
    subu $a0, $a0, $a3
    sw $v0, 0xAF0($s3)
    sw $v1, 0xAF4($s3)
    sw $a0, 0xAF8($s3)
    lw $ra, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 8F0BB66C TurretBossSetUp
# WHAT IT DOES: Puts the boss at the start of the course.
# HOW: Takes his column from a table by his number and the row from the first piece of ground, clears his transforms,
#   gives his three parts their models and sets his sizes and his strength of 10 hits.
# Entry: the rider. Exit: 1, so that racing begins in the same frame.
.section .text.TurretBossSetUp, "ax", @progbits
.globl TurretBossSetUp
TurretBossSetUp:
    addiu $sp, $sp, -0x48
    sw $s3, 0x3C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    addiu $s1, $s3, 0x970
    addu $a0, $s1, $zero
    lui $s0, %hi(identity_matrix)
    addiu $s0, $s0, %lo(identity_matrix)
    addu $a1, $s0, $zero
    li $a2, 0x20
    jal memcpy
     addu $s2, $v0, $zero
    addu $a0, $s1, $zero
    lhu $a1, 0xA94($s3)
    addu $s4, $zero, $zero
    jal TurnY
     addu $s1, $s3, $zero
    addiu $a0, $s3, 0x990
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    addiu $a0, $s3, 0x9B0
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    lbu $v0, 0xBB8($s3)
    addiu $s2, $s2, 0x30
    addu $a0, $s2, $zero
    addu $a1, $zero, $zero
    sll $v0, $v0, 2
    lui $at, %hi(turret_boss_starts)
    addu $at, $at, $v0
    lw $v0, %lo(turret_boss_starts)($at)
    addiu $a2, $sp, 0x10
    addiu $a3, $sp, 0x20
    jal GroundCellEnds
     sw $v0, 0x434($s3)
    addu $a0, $s3, $zero
    addu $a1, $s2, $zero
    addu $a2, $zero, $zero
    lw $v1, 0x18($sp)
    addiu $s0, $s3, 0x434
    addu $a3, $s0, $zero
    lui $v0, 0x20                        # 0x00200000
    addu $v1, $v1, $v0
    jal GroundFindCell
     sw $v1, 0x43C($s3)
    addu $a0, $s2, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    lui $a3, 0x10                        # 0x00100000
    jal GroundHeightGet
     sh $v0, 0xB94($s3)
    addiu $a0, $s3, 0x440
    addu $a1, $s0, $zero
    li $a2, 0xC
    jal memcpy
     sw $v0, 0x438($s3)
    li $v0, 0x1000
    sw $zero, 0x44C($s3)
    sw $zero, 0x450($s3)
    sw $zero, 0x454($s3)
    sh $v0, 0xA94($s3)
1:
    addiu $a0, $s1, 0x38
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lw $v0, 0x4($s3)
    sw $v0, 0x5C($s1)
    lw $v0, 0x8($s3)
    sw $zero, 0x64($s1)
    sw $v0, 0x60($s1)
    lbu $a0, 0xBB9($s3)
    lbu $a1, 0xBBA($s3)
    sll $s0, $s4, 4
    jal RiderListsFind
     addiu $s4, $s4, 0x1
    addu $v0, $v0, $s0
    sw $v0, 0x58($s1)
    slti $v0, $s4, 0x3
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x3C
    lui $v1, 0x1E                        # 0x001EC000
    lbu $a0, 0xBB8($s3)
    lbu $a1, 0xBC7($s3)
    ori $v1, $v1, 0xC000
    li $v0, 0x1
    sb $v0, 0xBBD($s3)
    lui $v0, 0x18                        # 0x00180000
    sw $v0, 0xB30($s3)
    li $v0, 0x2
    sb $v0, 0xBB4($s3)
    addiu $v0, $s3, 0x434
    sb $zero, 0xBBE($s3)
    sw $v1, 0xB2C($s3)
    sw $v1, 0xAE0($s3)
    sw $v0, 0xB54($s3)
    sw $v1, 0xB64($s3)
    bne $a1, $zero, 2f
     sb $a0, 0xB68($s3)
    lbu $a0, 0xBB8($s3)
    jal ChaseCameraMake
     nop
2:
    lw $v1, 0x1C($s3)
    li $v0, 0xA
    beq $v1, $zero, 3f
     sb $v0, 0xBDB($s3)
    lbu $v0, 0xBB8($s3)
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    lw $v0, 0x0($v0)
    addu $v0, $v1, $v0
    sw $v0, 0x28($s3)
3:
    li $v0, 0x1
    lw $ra, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8F0BB86C TurretBossRace
# WHAT IT DOES: Runs the boss's step while he races.
# HOW: Waiting, racing or rolling out, by rider_state_kind.
# Entry: the rider. Exit: 1 when his next state shall run at once.
.section .text.TurretBossRace, "ax", @progbits
.globl TurretBossRace
TurretBossRace:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0xBBE($a0)
    sll $v0, $v0, 2
    lui $at, %hi(turret_boss_race_steps)
    addu $at, $at, $v0
    lw $v0, %lo(turret_boss_race_steps)($at)
    jalr $v0
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8F0BB89C TurretBossWait
# WHAT IT DOES: Keeps the boss at the start until the race begins.
# HOW: Loses an eighth of his speed a frame, with his weight on; goes over to racing when the riders may go.
# Entry: the rider. Exit: 1 when racing begins, else 0.
.section .text.TurretBossWait, "ax", @progbits
.globl TurretBossWait
TurretBossWait:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x79($v0)
    bne $v0, $zero, 1f
     addu $a0, $s0, $zero
    jal RiderSetPart
     li $a1, 0x1
    j 4f
     li $v0, 0x1
1:
    lw $v1, 0x44C($s0)
    bgez $v1, 2f
     addu $v0, $v1, $zero
    addiu $v0, $v1, 0x7
2:
    lw $a1, 0x454($s0)
    sra $v0, $v0, 3
    subu $v0, $v1, $v0
    sw $v0, 0x44C($s0)
    bgez $a1, 3f
     addu $v1, $a1, $zero
    addiu $v1, $a1, 0x7
3:
    addu $a0, $s0, $zero
    lw $v0, 0x450($a0)
    sra $v1, $v1, 3
    subu $v1, $a1, $v1
    sw $v1, 0x454($a0)
    li $v1, -0x8000
    addu $v0, $v0, $v1
    jal RiderMove
     sw $v0, 0x450($a0)
    addu $v0, $zero, $zero
4:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8F0BB930 TurretBossRide
# WHAT IT DOES: Lets the boss race and shoot.
# HOW: Turns by at most 0x38 a frame to the point he makes for. On the ground he drops all speed to the side and gets
#   his push along his own axes; in the air he loses a 16th. rider_state_part is the step of his shooting: in 0 the upper part
#   follows the first rider in both directions and waits; then come three shots, 4 frames apart, with a swing to the
#   side between them, or one time in four a full swing of 32 frames with a shot every 4.
# Entry: the rider. Exit: 1 when another state shall run at once, else 0.
# @table 8F0BCC60 TurretBossRide_table
.section .text.TurretBossRide, "ax", @progbits
.globl TurretBossRide
TurretBossRide:
    addiu $sp, $sp, -0x58
    sw $s2, 0x48($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s1, 0x44($sp)
    jal SceneMemory
     sw $s0, 0x40($sp)
    lw $v1, 0xB84($s2)
    addu $s3, $v0, $zero
    lui $v0, 0x10                        # 0x00100000
    and $v0, $v1, $v0
    beq $v0, $zero, 1f
     addu $a0, $s2, $zero
    jal RiderSetState
     li $a1, 0x3
    j 35f
     li $v0, 0x1
1:
    lui $v0, 0x8                         # 0x00080000
    and $v0, $v1, $v0
    beq $v0, $zero, 2f
     nop
    jal RiderSetPart
     li $a1, 0x2
    j 35f
     li $v0, 0x1
2:
    lbu $v0, 0xBBF($s2)
    bne $v0, $zero, 5f
     nop
    lw $v0, 0x50($s3)
    sltiu $v0, $v0, 0x1E
    beq $v0, $zero, 3f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 2
    j 4f
     addiu $v0, $v0, 0x69
3:
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 1
4:
    sw $v0, 0xB8C($s2)
    lbu $v0, 0xBBF($s2)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s2)
5:
    lw $a0, 0xA7C($s2)
    lw $a1, 0xA84($s2)
    lw $a2, 0x434($s2)
    jal DirectionBetween
     lw $a3, 0x43C($s2)
    lhu $a0, 0xA94($s2)
    subu $v0, $v0, $a0
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 6f
     addu $a1, $v1, $zero
    ori $a1, $v1, 0xE000
6:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x39
    beql $v0, $zero, 7f
     li $a1, 0x38
7:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x38
    bnel $v0, $zero, 8f
     li $a1, -0x38
8:
    lw $v0, 0xB84($s2)
    addu $a1, $a0, $a1
    andi $v0, $v0, 0x1
    bne $v0, $zero, 10f
     sh $a1, 0xA94($s2)
    addiu $s0, $s2, 0x970
    addu $a0, $s0, $zero
    jal TurnY
     andi $a1, $a1, 0xFFFF
    addiu $a0, $s2, 0x990
    addu $a1, $s0, $zero
    jal TurnJoin
     addiu $a2, $sp, 0x10
    addiu $s1, $s2, 0x44C
    addu $a0, $s1, $zero
    addiu $a1, $sp, 0x10
    addiu $s0, $sp, 0x30
    jal PointTurnBack
     addu $a2, $s0, $zero
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    addu $a2, $s1, $zero
    jal PointTurn
     sw $zero, 0x30($sp)
    lui $a0, %hi(turret_boss_push)
    addiu $a0, $a0, %lo(turret_boss_push)
    addiu $a1, $sp, 0x10
    jal PointTurn
     addu $a2, $s0, $zero
    lw $v0, 0x34($sp)
    bgtzl $v0, 9f
     sw $zero, 0x34($sp)
9:
    lw $v0, 0x44C($s2)
    lw $v1, 0x30($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x44C($s2)
    lw $v0, 0x450($s2)
    lw $v1, 0x34($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x450($s2)
    lw $v0, 0x454($s2)
    lw $v1, 0x38($sp)
    j 13f
     addu $v0, $v0, $v1
10:
    lw $v1, 0x44C($s2)
    bgez $v1, 11f
     addu $v0, $v1, $zero
    addiu $v0, $v1, 0xF
11:
    lw $a0, 0x454($s2)
    sra $v0, $v0, 4
    subu $v0, $v1, $v0
    sw $v0, 0x44C($s2)
    bgez $a0, 12f
     addu $v0, $a0, $zero
    addiu $v0, $a0, 0xF
12:
    sra $v0, $v0, 4
    subu $v0, $a0, $v0
13:
    sw $v0, 0x454($s2)
    lw $v0, 0x450($s2)
    bgtzl $v0, 14f
     sw $zero, 0x450($s2)
14:
    lw $v0, 0x450($s2)
    addu $a0, $s2, $zero
    li $v1, -0x8000
    addu $v0, $v0, $v1
    jal RiderMove
     sw $v0, 0x450($s2)
    lbu $v1, 0xBC0($s2)
    sltiu $v0, $v1, 0x6
    beq $v0, $zero, 34f
     sll $v0, $v1, 2
    lui $at, %hi(TurretBossRide_table)
    addu $at, $at, $v0
    lw $v0, %lo(TurretBossRide_table)($at)
    jr $v0
     nop
15:
    jal TurretBossPartsMake
     addu $a0, $s2, $zero
    lw $a0, 0x10($s3)
    addiu $a1, $s2, 0x74
    addiu $a2, $sp, 0x30
    jal PointSeenFrom
     addiu $a0, $a0, 0x434
    lw $a0, 0x30($sp)
    lw $a1, 0x38($sp)
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1000
    bne $v0, $zero, 16f
     addu $a1, $v1, $zero
    ori $a1, $v1, 0xE000
16:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x81
    beql $v0, $zero, 17f
     li $a1, 0x80
17:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x80
    bnel $v0, $zero, 18f
     li $a1, -0x80
18:
    lhu $v0, 0xA9E($s2)
    addu $v0, $v0, $a1
    andi $v0, $v0, 0x1FFF
    sh $v0, 0xA9E($s2)
    lw $a0, 0x30($sp)
    jal LengthFlat
     lw $a1, 0x38($sp)
    lw $a0, 0x34($sp)
    jal DirectionOfLine
     subu $a1, $zero, $v0
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1000
    bne $v0, $zero, 19f
     addu $a1, $v1, $zero
    ori $a1, $v1, 0xE000
19:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x41
    beql $v0, $zero, 20f
     li $a1, 0x40
20:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x40
    bnel $v0, $zero, 21f
     li $a1, -0x40
21:
    lhu $v0, 0xA9C($s2)
    addu $v0, $v0, $a1
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1000
    bne $v0, $zero, 22f
     sh $v1, 0xA9C($s2)
    addiu $v0, $v1, -0x2000
    sh $v0, 0xA9C($s2)
22:
    lh $v0, 0xA9C($s2)
    slti $v0, $v0, 0x201
    bne $v0, $zero, 23f
     li $v0, 0x200
    sh $v0, 0xA9C($s2)
23:
    lh $v0, 0xA9C($s2)
    slti $v0, $v0, -0x200
    beq $v0, $zero, 24f
     li $v0, -0x200
    sh $v0, 0xA9C($s2)
24:
    lw $v0, 0xB8C($s2)
    bne $v0, $zero, 33f
     addiu $v0, $v0, -0x1
    lw $v0, 0x10($s3)
    lw $v0, 0xB88($v0)
    bne $v0, $zero, 35f
     addu $v0, $zero, $zero
    jal RandomNext
     nop
    andi $v0, $v0, 0x3
    bne $v0, $zero, 25f
     li $v0, 0x4
    li $v0, 0x20
    sw $v0, 0xB8C($s2)
    li $v0, 0x5
    j 34f
     sb $v0, 0xBC0($s2)
25:
    sw $v0, 0xB8C($s2)
    li $v0, 0x1
    j 34f
     sb $v0, 0xBC0($s2)
26:
    lhu $v0, 0xA9E($s2)
    lw $v1, 0xB8C($s2)
    addiu $v0, $v0, -0x100
    addiu $v1, $v1, -0x1
    sh $v0, 0xA9E($s2)
    bne $v1, $zero, 34f
     sw $v1, 0xB8C($s2)
    lbu $a1, 0xBB8($s2)
    li $a0, 0x2
    jal WeaponShotThrow
     addu $a2, $zero, $zero
    lbu $v0, 0xBC0($s2)
    li $v1, 0x4
    sw $v1, 0xB8C($s2)
    addiu $v0, $v0, 0x1
    j 34f
     sb $v0, 0xBC0($s2)
27:
    lhu $v0, 0xA9E($s2)
    lw $v1, 0xB8C($s2)
    addiu $v0, $v0, 0x100
    addiu $v1, $v1, -0x1
    sh $v0, 0xA9E($s2)
    bne $v1, $zero, 34f
     sw $v1, 0xB8C($s2)
    li $a0, 0x3
    lbu $a1, 0xBB8($s2)
    lbu $v1, 0xBC0($s2)
    addu $a2, $zero, $zero
    li $v0, 0x4
    sw $v0, 0xB8C($s2)
    addiu $v1, $v1, 0x1
    jal WeaponShotThrow
     sb $v1, 0xBC0($s2)
    j 35f
     addu $v0, $zero, $zero
28:
    lhu $v0, 0xA9E($s2)
    lw $v1, 0xB8C($s2)
    addiu $v0, $v0, 0x100
    addiu $v1, $v1, -0x1
    sh $v0, 0xA9E($s2)
    bne $v1, $zero, 34f
     sw $v1, 0xB8C($s2)
    lbu $a1, 0xBB8($s2)
    li $a0, 0x2
    jal WeaponShotThrow
     addu $a2, $zero, $zero
    sb $zero, 0xBC0($s2)
    lbu $v0, 0x86($s3)
    beq $v0, $zero, 29f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0xF
    j 33f
     addiu $v0, $v0, 0x8
29:
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 2
    j 33f
     addiu $v0, $v0, 0x3C
30:
    lw $v0, 0xB8C($s2)
    andi $v0, $v0, 0x3
    bne $v0, $zero, 31f
     li $a0, 0x3
    lbu $a1, 0xBB8($s2)
    jal WeaponShotThrow
     addu $a2, $zero, $zero
31:
    lhu $v0, 0xA9E($s2)
    lw $v1, 0xB8C($s2)
    addiu $v0, $v0, -0x100
    addiu $v1, $v1, -0x1
    sh $v0, 0xA9E($s2)
    bne $v1, $zero, 34f
     sw $v1, 0xB8C($s2)
    sb $zero, 0xBC0($s2)
    lbu $v0, 0x86($s3)
    beq $v0, $zero, 32f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0xF
    j 33f
     addiu $v0, $v0, 0x8
32:
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 2
    addiu $v0, $v0, 0x5A
33:
    sw $v0, 0xB8C($s2)
34:
    addu $v0, $zero, $zero
35:
    lw $ra, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x58
.section .rodata.TurretBossRide_table, "a", @progbits
TurretBossRide_table:
    .word 15b
    .word 26b
    .word 27b
    .word 28b
    .word 34b
    .word 30b

# @routine 8F0BBE68 TurretBossLevel
# WHAT IT DOES: Brings the boss's upper part back to level.
# HOW: By at most 0x80 a frame.
# Entry: the rider. Exit: nothing.
.section .text.TurretBossLevel, "ax", @progbits
.globl TurretBossLevel
TurretBossLevel:
    lhu $a2, 0xA9C($a0)
    subu $v1, $zero, $a2
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x1000
    bne $v0, $zero, 1f
     addu $a1, $v1, $zero
    addiu $a1, $v1, -0x2000
1:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x81
    beql $v0, $zero, 2f
     li $a1, 0x80
2:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x80
    bnel $v0, $zero, 3f
     li $a1, -0x80
3:
    addu $v0, $a2, $a1
    jr $ra
     sh $v0, 0xA9C($a0)

# @routine 8F0BBEBC TurretBossRollOut
# WHAT IT DOES: Lets the boss roll out behind the goal.
# HOW: Loses an eighth of his speed a frame, with his weight on, while his upper part goes round.
# Entry: the rider. Exit: 0.
.section .text.TurretBossRollOut, "ax", @progbits
.globl TurretBossRollOut
TurretBossRollOut:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal TurretBossLevel
     addu $s0, $a0, $zero
    lw $v1, 0x44C($s0)
    lhu $v0, 0xA9E($s0)
    addu $a0, $v1, $zero
    addiu $v0, $v0, -0x100
    bgez $v1, 1f
     sh $v0, 0xA9E($s0)
    addiu $a0, $v1, 0x7
1:
    lw $a1, 0x454($s0)
    sra $v0, $a0, 3
    subu $v0, $v1, $v0
    sw $v0, 0x44C($s0)
    bgez $a1, 2f
     addu $v1, $a1, $zero
    addiu $v1, $a1, 0x7
2:
    addu $a0, $s0, $zero
    lw $v0, 0x450($a0)
    sra $v1, $v1, 3
    subu $v1, $a1, $v1
    sw $v1, 0x454($a0)
    li $v1, -0x8000
    addu $v0, $v0, $v1
    jal RiderMove
     sw $v0, 0x450($a0)
    addu $v0, $zero, $zero
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8F0BBF40 TurretBossHit
# WHAT IT DOES: Runs the boss's step while a hit holds him.
# HOW: Squashed or thrown, by rider_state_kind.
# Entry: the rider. Exit: 1 when his next state shall run at once.
.section .text.TurretBossHit, "ax", @progbits
.globl TurretBossHit
TurretBossHit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0xBBE($a0)
    sll $v0, $v0, 2
    lui $at, %hi(turret_boss_hits)
    addu $at, $at, $v0
    lw $v0, %lo(turret_boss_hits)($at)
    jalr $v0
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8F0BBF70 TurretBossSquashed
# WHAT IT DOES: Holds the boss while he is squashed flat.
# HOW: The hit takes one of his 10 strengths. He stands still while a table of times and heights brings him up again.
#   Then he races on, or is beaten if his strength is gone.
# Entry: the rider. Exit: 0.
.section .text.TurretBossSquashed, "ax", @progbits
.globl TurretBossSquashed
TurretBossSquashed:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v1, 0xBBF($s0)
    bne $v1, $zero, 2f
     addiu $v1, $v1, 0x1
    lw $v0, 0x450($s0)
    sb $v1, 0xBBF($s0)
    li $v1, 0x1
    blez $v0, 1f
     sw $v1, 0xB8C($s0)
    sw $zero, 0x450($s0)
1:
    lw $v0, 0xB84($s0)
    lui $v1, 0x8                         # 0x00080000
    and $v0, $v0, $v1
    bne $v0, $zero, 2f
     nop
    lbu $v0, 0xBDB($s0)
    beq $v0, $zero, 2f
     addiu $v0, $v0, -0x1
    sb $v0, 0xBDB($s0)
2:
    lw $v0, 0xB8C($s0)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 3f
     sw $v0, 0xB8C($s0)
    lbu $v0, 0xBC0($s0)
    lbu $v1, 0xBC0($s0)
    sll $v0, $v0, 2
    lui $at, %hi(turret_boss_spring_back)
    addu $at, $at, $v0
    lh $v0, %lo(turret_boss_spring_back)($at)
    sll $v1, $v1, 2
    sw $v0, 0xB8C($s0)
    lbu $v0, 0xBC0($s0)
    lui $at, %hi(turret_boss_spring_back+0x2)
    addu $at, $at, $v1
    lhu $v1, %lo(turret_boss_spring_back+0x2)($at)
    addiu $v0, $v0, 0x1
    sb $v0, 0xBC0($s0)
    sh $v1, 0xB9E($s0)
3:
    lw $v1, 0x450($s0)
    li $v0, 0x10
    sw $v0, 0xB88($s0)
    li $v0, -0x8000
    addu $a0, $s0, $zero
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addu $v1, $v1, $v0
    jal RiderMove
     sw $v1, 0x450($s0)
    lw $v1, 0xB8C($s0)
    li $v0, -0x1
    bne $v1, $v0, 5f
     addu $v0, $zero, $zero
    lbu $v1, 0xBDB($s0)
    li $v0, 0x1
    sw $zero, 0xB88($s0)
    sb $v0, 0xBBD($s0)
    sb $v0, 0xBBE($s0)
    sb $zero, 0xBBF($s0)
    sb $zero, 0xBC0($s0)
    bne $v1, $zero, 4f
     sw $zero, 0x474($s0)
    lw $v0, 0xB84($s0)
    lui $v1, 0x10                        # 0x00100000
    or $v0, $v0, $v1
    sw $v0, 0xB84($s0)
4:
    addu $v0, $zero, $zero
5:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8F0BC094 TurretBossThrown
# WHAT IT DOES: A hit throws the boss's upper part up.
# HOW: The hit takes one of his 10 strengths. The part goes up at 0x80000 and falls by 0x8000 a frame, going round and
#   shooting every 5 frames. When it is back in its place he races on, or is beaten if his strength is gone.
# Entry: the rider. Exit: 0.
.section .text.TurretBossThrown, "ax", @progbits
.globl TurretBossThrown
TurretBossThrown:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 2f
     addu $a0, $s0, $zero
    lw $v1, 0xB84($s0)
    addiu $v0, $v0, 0x1
    lui $a0, 0x8                         # 0x00080000
    sb $v0, 0xBBF($s0)
    li $v0, 0x4
    sw $a0, 0x468($s0)
    and $v1, $v1, $a0
    bne $v1, $zero, 1f
     sw $v0, 0xB8C($s0)
    lbu $v0, 0xBDB($s0)
    beq $v0, $zero, 1f
     addiu $v0, $v0, -0x1
    sb $v0, 0xBDB($s0)
1:
    addu $a0, $s0, $zero
2:
    li $v0, 0x200
    sw $v0, 0xB88($s0)
    lw $v0, 0x450($s0)
    lw $v1, 0x468($s0)
    li $a1, -0x8000
    addu $v0, $v0, $a1
    addu $v1, $v1, $a1
    sw $v0, 0x450($s0)
    jal TurretBossLevel
     sw $v1, 0x468($s0)
    lhu $v0, 0xA9E($s0)
    lw $v1, 0xB8C($s0)
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addiu $v0, $v0, 0x100
    andi $v0, $v0, 0x1FFF
    bne $v1, $zero, 3f
     sh $v0, 0xA9E($s0)
    jal RandomNext
     nop
    andi $v0, $v0, 0x1
    lbu $a1, 0xBB8($s0)
    ori $a0, $v0, 0x2
    jal WeaponShotThrow
     addu $a2, $zero, $zero
    j 4f
     li $v0, 0x4
3:
    addiu $v0, $v1, -0x1
4:
    sw $v0, 0xB8C($s0)
    jal RiderMove
     addu $a0, $s0, $zero
    lw $v0, 0x474($s0)
    lw $v1, 0x468($s0)
    addu $v0, $v0, $v1
    bne $v0, $zero, 5f
     sw $v0, 0x474($s0)
    lbu $v1, 0xBDB($s0)
    li $v0, 0x1
    sw $zero, 0xB88($s0)
    sb $v0, 0xBBD($s0)
    sb $v0, 0xBBE($s0)
    sb $zero, 0xBBF($s0)
    sb $zero, 0xBC0($s0)
    bne $v1, $zero, 5f
     sw $zero, 0x474($s0)
    lw $v0, 0xB84($s0)
    lui $v1, 0x10                        # 0x00100000
    or $v0, $v0, $v1
    sw $v0, 0xB84($s0)
5:
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8F0BC1C0 TurretBossBeaten
# WHAT IT DOES: The boss is beaten and the lower part of his vehicle bursts.
# HOW: Drops him by the height of the lower part, starts five bursts round it and lets the rest spin slower and slower.
# Entry: the rider. Exit: 0.
.section .text.TurretBossBeaten, "ax", @progbits
.globl TurretBossBeaten
TurretBossBeaten:
    addiu $sp, $sp, -0x48
    sw $s3, 0x3C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    lbu $v0, 0xBBE($s3)
    bne $v0, $zero, 1f
     addiu $s1, $s3, 0x38
    addiu $v0, $v0, 0x1
    lui $s2, %hi(turret_boss_drops)
    addiu $s2, $s2, %lo(turret_boss_drops)
    addu $a0, $s2, $zero
    addu $a1, $s1, $zero
    addiu $a2, $sp, 0x10
    jal PointTurn
     sb $v0, 0xBBE($s3)
    lw $v0, 0x434($s3)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x434($s3)
    lw $v0, 0x438($s3)
    lw $v1, 0x14($sp)
    addiu $a0, $s3, 0x440
    addu $v0, $v0, $v1
    sw $v0, 0x438($s3)
    lw $v0, 0x43C($s3)
    lw $v1, 0x18($sp)
    addiu $a1, $s3, 0x434
    li $a2, 0xC
    addu $v0, $v0, $v1
    jal memcpy
     sw $v0, 0x43C($s3)
    addiu $a0, $s2, 0xC
    addu $a1, $s1, $zero
    lw $v1, 0xB84($s3)
    addiu $s0, $sp, 0x20
    addu $a2, $s0, $zero
    lui $v0, 0x20                        # 0x00200000
    or $v1, $v1, $v0
    jal PointThroughXform
     sw $v1, 0xB84($s3)
    jal BurstMakeSmoke
     addu $a0, $s0, $zero
    addiu $a0, $s2, 0x18
    addu $a1, $s1, $zero
    jal PointThroughXform
     addu $a2, $s0, $zero
    jal BurstMakeSmoke
     addu $a0, $s0, $zero
    addiu $a0, $s2, 0x24
    addu $a1, $s1, $zero
    jal PointThroughXform
     addu $a2, $s0, $zero
    jal BurstMakeSmoke
     addu $a0, $s0, $zero
    addiu $a0, $s2, 0x30
    addu $a1, $s1, $zero
    jal PointThroughXform
     addu $a2, $s0, $zero
    jal BurstMakeSmoke
     addu $a0, $s0, $zero
    addiu $a0, $s2, 0x3C
    addu $a1, $s1, $zero
    jal PointThroughXform
     addu $a2, $s0, $zero
    jal BurstMakeSmoke
     addu $a0, $s0, $zero
    li $v0, 0x100
    sw $v0, 0x468($s3)
1:
    lw $v1, 0x44C($s3)
    bgez $v1, 2f
     addu $v0, $v1, $zero
    addiu $v0, $v1, 0x7
2:
    lw $a1, 0x454($s3)
    sra $v0, $v0, 3
    subu $v0, $v1, $v0
    sw $v0, 0x44C($s3)
    bgez $a1, 3f
     addu $v0, $a1, $zero
    addiu $v0, $a1, 0x7
3:
    addu $a0, $s3, $zero
    lw $v1, 0x450($s3)
    sra $v0, $v0, 3
    subu $v0, $a1, $v0
    sw $v0, 0x454($s3)
    li $v0, -0x8000
    addu $v1, $v1, $v0
    jal TurretBossLevel
     sw $v1, 0x450($s3)
    lw $v1, 0x468($s3)
    lhu $v0, 0xA9E($s3)
    lw $a0, 0x468($s3)
    addu $v0, $v0, $v1
    beq $a0, $zero, 4f
     sh $v0, 0xA9E($s3)
    addiu $v0, $a0, -0x2
    sw $v0, 0x468($s3)
4:
    jal RiderMove
     addu $a0, $s3, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8F0BC378 TurretBossPlaceSettle
# WHAT IT DOES: Sets the boss's place against the course after all riders have moved.
# HOW: Keeps the place he is drawn at, finds his piece of ground, lets the walls push him back and reads the surface and
#   the light he is on.
# Entry: the rider. Exit: nothing.
.section .text.TurretBossPlaceSettle, "ax", @progbits
.globl TurretBossPlaceSettle
TurretBossPlaceSettle:
    addiu $sp, $sp, -0x78
    sw $s1, 0x6C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x74($sp)
    sw $s2, 0x70($sp)
    jal SceneMemory
     sw $s0, 0x68($sp)
    addiu $a0, $s1, 0x984
    addiu $s2, $s1, 0x434
    addu $a1, $s2, $zero
    li $a2, 0xC
    jal memcpy
     addu $s0, $v0, $zero
    addu $a0, $s1, $zero
    lhu $a2, 0xB94($s1)
    addiu $s0, $s0, 0x30
    addu $a1, $s0, $zero
    jal GroundFindCell
     addu $a3, $s2, $zero
    addu $a0, $s0, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s2, $zero
    lui $a3, 0x18                        # 0x00187000
    ori $a3, $a3, 0x7000
    sh $v0, 0xB94($s1)
    addiu $v0, $sp, 0x38
    jal GroundWallsPush
     sw $v0, 0x10($sp)
    lw $v0, 0x434($s1)
    lw $v1, 0x38($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x434($s1)
    lw $v0, 0x43C($s1)
    lw $v1, 0x40($sp)
    addu $a0, $s1, $zero
    addu $v0, $v0, $v1
    jal BossLayOnGround
     sw $v0, 0x43C($s1)
    lw $v0, 0xB84($s1)
    lui $v1, 0x1                         # 0x00010000
    and $v0, $v0, $v1
    beq $v0, $zero, 1f
     addu $a0, $s0, $zero
    j 2f
     sb $zero, 0xBC9($s1)
1:
    addu $a2, $s2, $zero
    lhu $a1, 0xB94($s1)
    addiu $a3, $s1, 0xBC9
    addiu $v0, $s1, 0xBCC
    jal GroundKindGet
     sw $v0, 0x10($sp)
    lbu $v0, 0xBC9($s1)
    lbu $v1, 0xBC9($s1)
    srl $v0, $v0, 4
    andi $v1, $v1, 0xF
    sb $v0, 0xBCA($s1)
    sb $v1, 0xBC9($s1)
2:
    lw $ra, 0x74($sp)
    lw $s2, 0x70($sp)
    lw $s1, 0x6C($sp)
    lw $s0, 0x68($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 8F0BC474 TurretBossPartsMake
# WHAT IT DOES: Makes the places of the boss's three parts.
# HOW: The lower part has his own turn, pressed flat while he is squashed. The upper part sits on it, turned by upper_pitch
#   and upper_turn and lifted by state_height, lower down when the lower part is gone. The third sits on the upper one.
# Entry: the rider. Exit: nothing.
.section .text.TurretBossPartsMake, "ax", @progbits
.globl TurretBossPartsMake
TurretBossPartsMake:
    addiu $sp, $sp, -0x90
    sw $s1, 0x84($sp)
    addu $s1, $a0, $zero
    addiu $a0, $s1, 0x990
    addiu $a1, $s1, 0x970
    sw $s0, 0x80($sp)
    addiu $s0, $s1, 0x9F0
    addu $a2, $s0, $zero
    sw $ra, 0x8C($sp)
    jal XformJoin
     sw $s2, 0x88($sp)
    addiu $a0, $s1, 0x9B0
    addu $a1, $s0, $zero
    addiu $s2, $s1, 0x950
    jal XformJoin
     addu $a2, $s2, $zero
    lw $v0, 0xB88($s1)
    andi $v0, $v0, 0x10
    beq $v0, $zero, 1f
     addiu $s0, $sp, 0x30
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    addu $a0, $s0, $zero
    lhu $v0, 0xB9E($s1)
    addu $a1, $s2, $zero
    addiu $a2, $s1, 0x38
    jal XformJoin
     sh $v0, 0x38($sp)
    j 2f
     nop
1:
    addiu $a0, $s1, 0x38
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0x20
2:
    lhu $a1, 0xA9C($s1)
    lhu $a2, 0xA9E($s1)
    jal TurnXY
     addiu $a0, $sp, 0x50
    sw $zero, 0x64($sp)
    sw $zero, 0x6C($sp)
    lw $v0, 0xB84($s1)
    lui $v1, 0x20                        # 0x00200000
    and $v0, $v0, $v1
    bne $v0, $zero, 3f
     lui $v0, 0x14                        # 0x00140000
    lui $v0, 0x3A                        # 0x003A0000
3:
    sw $v0, 0x68($sp)
    addiu $a0, $sp, 0x50
    addiu $a1, $s1, 0x38
    addiu $s0, $s1, 0x74
    jal XformJoin
     addu $a2, $s0, $zero
    lui $a3, %hi(ground_pull_x)
    addiu $a3, $a3, %lo(ground_pull_x)
    addiu $a0, $a3, -0x14
    lw $v0, 0x8C($s1)
    lw $v1, 0x474($s1)
    addu $a1, $s0, $zero
    addu $v0, $v0, $v1
    sw $v0, 0x8C($s1)
    lui $v0, 0x14                        # 0x00140000
    sw $zero, 0x0($a3)
    lui $at, %hi(ground_pull_y)
    sw $v0, %lo(ground_pull_y)($at)
    lui $at, %hi(ground_pull_z)
    sw $zero, %lo(ground_pull_z)($at)
    jal XformJoin
     addiu $a2, $s1, 0xB0
    lw $ra, 0x8C($sp)
    lw $s2, 0x88($sp)
    lw $s1, 0x84($sp)
    lw $s0, 0x80($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 8F0BC5A8 TurretBossDraw
# WHAT IT DOES: Draws the boss in the four views, runs the sound of his motor and throws up snow behind him.
# HOW: The lower part is left out once it is gone; on tinted ground he is drawn in the two colours of the light. The
#   motor is as loud as he is quick; it is silent while rider_flags has 0x10000 and while the race is paused. On the ground,
#   when he is quicker than 0x40000, snow comes up on both sides by a width of chance, on the first two kinds of
#   ground only.
# Entry: the rider. Exit: nothing.
.section .text.TurretBossDraw, "ax", @progbits
.globl TurretBossDraw
TurretBossDraw:
    addiu $sp, $sp, -0xA8
    sw $s2, 0x98($sp)
    addu $s2, $a0, $zero
    sw $ra, 0xA0($sp)
    sw $s3, 0x9C($sp)
    sw $s1, 0x94($sp)
    jal SceneMemory
     sw $s0, 0x90($sp)
    addu $a0, $s2, $zero
    jal TurretBossPartsMake
     addu $s1, $v0, $zero
    lbu $v0, 0xBCC($s2)
    srl $a0, $v0, 4
    bne $a0, $zero, 4f
     lui $v1, 0x20                        # 0x00200000
    lw $v0, 0xB84($s2)
    and $v0, $v0, $v1
    beq $v0, $zero, 2f
     addu $s0, $zero, $zero
    addu $a0, $s0, $zero
1:
    addiu $a1, $s2, 0x74
    jal ModelRowShow
     li $a2, 0x2
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 1b
     addu $a0, $s0, $zero
    j 8f
     nop
2:
    addu $a0, $s0, $zero
3:
    addiu $a1, $s2, 0x38
    jal ModelRowShow
     li $a2, 0x3
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    j 8f
     nop
4:
    lw $v0, 0xB84($s2)
    and $v0, $v0, $v1
    beq $v0, $zero, 6f
     sll $v1, $a0, 3
    lui $v0, %hi(rider_shades)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades)($v0)
    sb $v0, 0xA8($s2)
    lui $v0, %hi(rider_shades+0x1)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x1)($v0)
    sb $v0, 0xA9($s2)
    lui $v0, %hi(rider_shades+0x2)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x2)($v0)
    sb $v0, 0xAA($s2)
    lui $v0, %hi(rider_shades+0x4)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x4)($v0)
    sb $v0, 0xAC($s2)
    lui $v0, %hi(rider_shades+0x5)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x5)($v0)
    sb $v0, 0xAD($s2)
    lui $v0, %hi(rider_shades+0x6)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x6)($v0)
    addu $s0, $zero, $zero
    sb $v0, 0xAE($s2)
    addu $a0, $s0, $zero
5:
    addiu $a1, $s2, 0x74
    jal LitModelShow
     li $a2, 0x2
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 5b
     addu $a0, $s0, $zero
    j 8f
     nop
6:
    lui $v0, %hi(rider_shades)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades)($v0)
    sb $v0, 0x6C($s2)
    lui $v0, %hi(rider_shades+0x1)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x1)($v0)
    sb $v0, 0x6D($s2)
    lui $v0, %hi(rider_shades+0x2)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x2)($v0)
    sb $v0, 0x6E($s2)
    lui $v0, %hi(rider_shades+0x4)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x4)($v0)
    sb $v0, 0x70($s2)
    lui $v0, %hi(rider_shades+0x5)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x5)($v0)
    sb $v0, 0x71($s2)
    lui $v0, %hi(rider_shades+0x6)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x6)($v0)
    addu $s0, $zero, $zero
    sb $v0, 0x72($s2)
    addu $a0, $s0, $zero
7:
    addiu $a1, $s2, 0x38
    jal LitModelShow
     li $a2, 0x3
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 7b
     addu $a0, $s0, $zero
8:
    lbu $v0, 0x76($s1)
    beq $v0, $zero, 9f
     lui $v1, 0x1                         # 0x00010000
    lbu $a0, 0xBB8($s2)
    jal MusicStopChannel
     addu $a1, $zero, $zero
    j 13f
     nop
9:
    lw $v0, 0xB84($s2)
    and $v0, $v0, $v1
    bne $v0, $zero, 11f
     nop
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
    mfhi $t0
    mflo $t1
    sw $t0, 0x88($sp)
    sw $t1, 0x8C($sp)
    addu $t1, $a3, $a1
    sltu $v0, $t1, $a1
    addu $t0, $a2, $a0
    addu $t0, $t0, $v0
    addu $a0, $t0, $zero
    addu $a1, $t1, $zero
    lw $t0, 0x88($sp)
    lw $t1, 0x8C($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    sra $v1, $v0, 12
    slti $v0, $v1, 0x81
    beql $v0, $zero, 10f
     li $v1, 0x80
10:
    addiu $a0, $s2, 0x434
    li $a1, 0x1
    lbu $v0, 0xBB8($s2)
    addu $a2, $zero, $zero
    li $a3, 0x2
    sw $v1, 0x14($sp)
    jal SoundAtPitchedWithVolume
     sw $v0, 0x10($sp)
    j 12f
     nop
11:
    lbu $a0, 0xBB8($s2)
    jal MusicStopChannel
     addu $a1, $zero, $zero
12:
    lw $v0, 0xB84($s2)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 13f
     nop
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
    mfhi $t0
    mflo $t1
    sw $t0, 0x88($sp)
    sw $t1, 0x8C($sp)
    addu $t1, $a3, $a1
    sltu $v0, $t1, $a1
    addu $t0, $a2, $a0
    addu $t0, $t0, $v0
    addu $a0, $t0, $zero
    addu $a1, $t1, $zero
    lw $t0, 0x88($sp)
    lw $t1, 0x8C($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    lui $v1, 0x4                         # 0x00040000
    slt $v1, $v1, $v0
    beq $v1, $zero, 13f
     nop
    lw $a0, 0x44C($s2)
    lw $a1, 0x454($s2)
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    jal RandomNext
     addu $s0, $v0, $zero
    addiu $s1, $sp, 0x58
    addu $a0, $s1, $zero
    sll $s0, $s0, 16
    sra $s0, $s0, 16
    addu $a1, $s0, $zero
    addiu $s3, $sp, 0x68
    addu $a2, $s3, $zero
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 13
    sw $v0, 0x58($sp)
    sw $zero, 0x60($sp)
    jal PointTurnY
     sw $zero, 0x5C($sp)
    jal RandomNext
     nop
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    addiu $s0, $sp, 0x78
    addu $a2, $s0, $zero
    andi $v0, $v0, 0xFF
    subu $v0, $zero, $v0
    sll $v0, $v0, 13
    jal PointTurnY
     sw $v0, 0x58($sp)
    lw $v0, 0x68($sp)
    lw $v1, 0x434($s2)
    addu $v0, $v0, $v1
    sw $v0, 0x68($sp)
    lw $v0, 0x6C($sp)
    lw $v1, 0x438($s2)
    addu $v0, $v0, $v1
    sw $v0, 0x6C($sp)
    lw $v0, 0x70($sp)
    lw $v1, 0x43C($s2)
    addu $v0, $v0, $v1
    sw $v0, 0x70($sp)
    lw $v0, 0x78($sp)
    lw $v1, 0x434($s2)
    addu $v0, $v0, $v1
    sw $v0, 0x78($sp)
    lw $v0, 0x7C($sp)
    lw $v1, 0x438($s2)
    addu $v0, $v0, $v1
    sw $v0, 0x7C($sp)
    lw $v0, 0x80($sp)
    lw $v1, 0x43C($s2)
    addu $v0, $v0, $v1
    sw $v0, 0x80($sp)
    lbu $v0, 0xBCC($s2)
    andi $v0, $v0, 0xF
    bltz $v0, 13f
     slti $v0, $v0, 0x2
    beq $v0, $zero, 13f
     addu $a0, $s3, $zero
    addu $a1, $s0, $zero
    addiu $a2, $s2, 0x44C
    jal LongPuffsMake
     addu $a3, $zero, $zero
13:
    lw $ra, 0xA0($sp)
    lw $s3, 0x9C($sp)
    lw $s2, 0x98($sp)
    lw $s1, 0x94($sp)
    lw $s0, 0x90($sp)
    jr $ra
     addiu $sp, $sp, 0xA8

# @routine 8F0BCA10 TurretBossShadow
# WHAT IT DOES: Lays the boss's shadow on the ground and draws it in the four views.
# HOW: Nine points round him are each set to the height of the ground below them.
# Entry: the rider. Exit: nothing.
.section .text.TurretBossShadow, "ax", @progbits
.globl TurretBossShadow
TurretBossShadow:
    addiu $sp, $sp, -0x30
    sw $s4, 0x20($sp)
    addu $s4, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s1, $zero, $zero
    addiu $s5, $v0, 0x30
    li $s3, 0xA10
    addu $s2, $s4, $zero
1:
    lw $v0, 0x984($s4)
    lui $v1, %hi(turret_boss_shadow_points-0xA10)
    addu $v1, $v1, $s3
    lw $v1, %lo(turret_boss_shadow_points-0xA10)($v1)
    addu $a0, $s4, $zero
    addu $a1, $s5, $zero
    addu $v0, $v0, $v1
    sw $v0, 0xA10($s2)
    lw $v0, 0x98C($s4)
    lui $v1, %hi(D_8F0BCBF0-0xA10)
    addu $v1, $v1, $s3
    lw $v1, %lo(D_8F0BCBF0-0xA10)($v1)
    addu $s0, $s4, $s3
    addu $a3, $s0, $zero
    addu $v0, $v0, $v1
    sw $v0, 0xA18($s2)
    lhu $a2, 0xB94($s4)
    addiu $s1, $s1, 0x1
    jal GroundFindCell
     addiu $s3, $s3, 0xC
    addu $a0, $s5, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    sw $v0, 0xA14($s2)
    slti $v0, $s1, 0x9
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0xC
    li $v0, 0x1
    sb $v0, 0xBC1($s4)
    addu $s1, $zero, $zero
    andi $a0, $s1, 0xFFFF
2:
    li $a1, 0x1
    lui $a2, %hi(RiderShadowDraw)
    addiu $a2, $a2, %lo(RiderShadowDraw)
    jal DrawAdd
     addu $a3, $s4, $zero
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x4
    bne $v0, $zero, 2b
     andi $a0, $s1, 0xFFFF
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30
