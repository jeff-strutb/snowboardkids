# What a rider does past the goal: it slides to a stop, waits for the race to
# be over, and is glad or sad about it.

.set noreorder
.set noat
.set nomacro

# @routine 820B3950 PastGoalRun
# WHAT IT DOES: Runs a rider that is past the goal.
# HOW: Each step has its routine.
# Entry: the rider. Exit: true when the new step is to run in this frame too.
.section .text.PastGoalRun, "ax", @progbits
.globl PastGoalRun
PastGoalRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0xBBF($a0)
    sll $v0, $v0, 2
    lui $at, %hi(past_goal_steps)
    addu $at, $at, $v0
    lw $v0, %lo(past_goal_steps)($at)
    jalr $v0
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 820B3980 PastGoalSlide
# WHAT IT DOES: Lets a rider slide to a stop past the goal.
# HOW: Strong friction on the ground, and the rider swings round to stand across the way it slides, the more the faster it is. Slow
#   enough and on the ground, it goes on to waiting. The turning would stop for good when it comes to nothing, but the mark for that is set to 0, which it is already.
# Entry: the rider. Exit: true when the next step is to run in this frame.
.section .text.PastGoalSlide, "ax", @progbits
.globl PastGoalSlide
PastGoalSlide:
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s1, 0x34($sp)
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
    sw $t0, 0x28($sp)
    sw $t1, 0x2C($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    addu $s1, $v0, $zero
    li $v0, 0x7FFF
    slt $v0, $v0, $s1
    bne $v0, $zero, 1f
     nop
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 2f
     li $v0, 0x1
    lbu $v1, 0xBBF($s0)
    addiu $v1, $v1, 0x1
    j 25f
     sb $v1, 0xBBF($s0)
1:
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 3f
     nop
2:
    lw $v0, 0x44C($s0)
    addu $a0, $s0, $zero
    lw $a1, 0x454($s0)
    sra $v1, $v0, 5
    subu $v0, $v0, $v1
    sw $v0, 0x44C($s0)
    sra $v0, $a1, 5
    subu $a1, $a1, $v0
    jal BodyStraightenInAir
     sw $a1, 0x454($s0)
    j 19f
     nop
3:
    lhu $v0, 0xA90($s0)
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 4f
     sh $v1, 0xA90($s0)
    addiu $v0, $v1, -0x2000
    sh $v0, 0xA90($s0)
4:
    lh $v0, 0xA90($s0)
    subu $v1, $zero, $v0
    addu $a0, $v0, $zero
    slti $v0, $v1, 0x81
    beql $v0, $zero, 5f
     li $v1, 0x80
5:
    slti $v0, $v1, -0x80
    bnel $v0, $zero, 6f
     li $v1, -0x80
6:
    lw $a3, 0x9A4($s0)
    addu $v0, $a0, $v1
    sh $v0, 0xA90($s0)
    ori $v0, $zero, 0x8000
    subu $v1, $zero, $a3
    slt $v0, $v0, $v1
    bnel $v0, $zero, 7f
     ori $v1, $zero, 0x8000
7:
    slti $v0, $v1, -0x8000
    bnel $v0, $zero, 8f
     li $v1, -0x8000
8:
    addu $a0, $s0, $zero
    li $a1, 0x7000
    li $a2, 0x7000
    addu $v0, $a3, $v1
    li $a3, 0x7000
    jal BoardFriction
     sw $v0, 0x9A4($s0)
    lhu $a1, 0xA94($s0)
    addiu $a0, $s0, 0x44C
    addiu $a2, $sp, 0x10
    subu $a1, $zero, $a1
    sll $a1, $a1, 16
    jal PointTurnY
     sra $a1, $a1, 16
    lw $v0, 0x10($sp)
    sra $v0, $v0, 8
    sw $v0, 0x10($sp)
    slti $v0, $v0, 0x401
    bne $v0, $zero, 9f
     li $v0, 0x400
    sw $v0, 0x10($sp)
9:
    lw $v0, 0x10($sp)
    slti $v0, $v0, -0x400
    beq $v0, $zero, 10f
     li $v0, -0x400
    sw $v0, 0x10($sp)
10:
    lh $v1, 0xA92($s0)
    lw $v0, 0x10($sp)
    subu $v0, $v0, $v1
    sw $v0, 0x10($sp)
    slti $v0, $v0, 0x51
    bne $v0, $zero, 11f
     li $v0, 0x50
    sw $v0, 0x10($sp)
11:
    lw $v0, 0x10($sp)
    slti $v0, $v0, -0x50
    beq $v0, $zero, 12f
     li $v0, -0x50
    sw $v0, 0x10($sp)
12:
    lw $v1, 0x10($sp)
    lhu $v0, 0xA92($s0)
    addu $v0, $v0, $v1
    sh $v0, 0xA92($s0)
    addiu $v0, $v0, 0x7
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0xF
    bnel $v0, $zero, 13f
     sh $zero, 0xA92($s0)
13:
    lbu $v0, 0xBC0($s0)
    bne $v0, $zero, 19f
     nop
    lw $a0, 0x44C($s0)
    lw $a1, 0x454($s0)
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    lhu $a1, 0xA94($s0)
    addiu $v0, $v0, -0x800
    subu $v0, $v0, $a1
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 14f
     addu $a0, $v1, $zero
    ori $a0, $v1, 0xE000
14:
    sll $v0, $a0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x101
    beql $v0, $zero, 15f
     li $a0, 0x100
15:
    sll $v0, $a0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x100
    bnel $v0, $zero, 16f
     li $a0, -0x100
16:
    lui $v0, 0x8                         # 0x00080000
    slt $v0, $v0, $s1
    bnel $v0, $zero, 17f
     lui $s1, 0x8                         # 0x00080000
17:
    sll $v0, $a0, 16
    sra $v0, $v0, 16
    mult $v0, $s1
    mflo $v1
    nop
    nop
    bgezl $v1, 18f
     sra $v1, $v1, 19
    lui $v0, 0x7                         # 0x0007FFFF
    ori $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sra $v1, $v1, 19
18:
    addu $v0, $a1, $v1
    bne $v1, $zero, 19f
     sh $v0, 0xA94($s0)
    sb $zero, 0xBC0($s0)
19:
    lw $v0, 0x450($s0)
    addu $a0, $s0, $zero
    addiu $v0, $v0, -0x6000
    jal RiderMove
     sw $v0, 0x450($s0)
    lh $v1, 0xA92($s0)
    bne $v1, $zero, 20f
     addu $a0, $s0, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
    j 25f
     addu $v0, $zero, $zero
20:
    blez $v1, 22f
     slti $v0, $v1, 0x401
    beql $v0, $zero, 21f
     li $v1, 0x400
21:
    addu $a0, $s0, $zero
    j 24f
     li $a1, 0x2
22:
    subu $v1, $zero, $v1
    slti $v0, $v1, 0x401
    beql $v0, $zero, 23f
     li $v1, 0x400
23:
    addu $a0, $s0, $zero
    li $a1, 0x1
24:
    srl $a2, $v1, 31
    addu $a2, $v1, $a2
    jal RiderMovePart
     sra $a2, $a2, 1
    addu $v0, $zero, $zero
25:
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 820B3CBC PastGoalWait
# WHAT IT DOES: Lets a rider wait past the goal for the race to be over.
# HOW: Then what counts is what the mode asks for: the first place, the boss beaten, not to have lost, all the targets, or enough points.
# Entry: the rider. Exit: 0.
# @table 820BB1B0 PastGoalWait_table
.section .text.PastGoalWait, "ax", @progbits
.globl PastGoalWait
PastGoalWait:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lw $v1, 0x450($s1)
    addu $a0, $s1, $zero
    addu $s0, $v0, $zero
    sw $zero, 0x44C($s1)
    sw $zero, 0x454($s1)
    addiu $v1, $v1, -0x6000
    jal BodyStraighten
     sw $v1, 0x450($s1)
    jal RiderMove
     addu $a0, $s1, $zero
    addu $a0, $s1, $zero
    jal RiderMoveRepeat
     addu $a1, $zero, $zero
    lbu $v0, 0x7B($s0)
    beq $v0, $zero, 8f
     addu $s2, $zero, $zero
    lbu $v1, 0x7A($s0)
    sltiu $v0, $v1, 0xA
    beq $v0, $zero, 6f
     sll $v0, $v1, 2
    lui $at, %hi(PastGoalWait_table)
    addu $at, $at, $v0
    lw $v0, %lo(PastGoalWait_table)($at)
    jr $v0
     nop
1:
    lbu $v0, 0xBC4($s1)
    bne $v0, $zero, 6f
     nop
    j 6f
     li $s2, 0x1
2:
    lw $v0, 0x10($s0)
    lw $v0, 0x176C($v0)
    lui $v1, 0x10                        # 0x00100000
    and $v0, $v0, $v1
    beq $v0, $zero, 6f
     nop
    j 6f
     li $s2, 0x1
3:
    lbu $v0, 0x7D($s0)
    bne $v0, $zero, 6f
     nop
    j 6f
     li $s2, 0x1
4:
    lbu $v0, 0x7D($s0)
    bne $v0, $zero, 6f
     li $v0, 0x14
    lbu $v1, 0x5A($s0)
    bne $v1, $v0, 6f
     nop
    j 6f
     li $s2, 0x1
5:
    lbu $v0, 0x7D($s0)
    bne $v0, $zero, 6f
     nop
    lw $v0, 0xB70($s1)
    slti $v0, $v0, 0x12C
    beql $v0, $zero, 6f
     li $s2, 0x1
6:
    bne $s2, $zero, 7f
     li $v0, 0x2
    li $v0, 0x3
7:
    sb $v0, 0xBBF($s1)
    sb $zero, 0xBC0($s1)
8:
    addu $v0, $zero, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
.section .rodata.PastGoalWait_table, "a", @progbits
PastGoalWait_table:
    .word 1b
    .word 1b
    .word 2b
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 1b
    .word 1b

# @routine 820B3DF0 PastGoalGlad
# WHAT IT DOES: Shows that a rider is glad to have won.
# HOW: One motion and a cheer, then a rest of 20 frames and another motion, over and over. The body's size grows meanwhile, up to a limit,
#   since it stands up.
# Entry: the rider. Exit: 0.
# @table 820BB1D8 PastGoalGlad_table
.section .text.PastGoalGlad, "ax", @progbits
.globl PastGoalGlad
PastGoalGlad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x450($s0)
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addiu $v0, $v0, -0x6000
    jal BodyStraighten
     sw $v0, 0x450($s0)
    jal RiderMove
     addu $a0, $s0, $zero
    lw $v1, 0xAE0($s0)
    lui $v0, 0xD                         # 0x000DFFFF
    ori $v0, $v0, 0xFFFF
    slt $v0, $v0, $v1
    bne $v0, $zero, 1f
     ori $v0, $zero, 0x8000
    addu $v0, $v1, $v0
    sw $v0, 0xAE0($s0)
1:
    lbu $v1, 0xBC0($s0)
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 9f
     sll $v0, $v1, 2
    lui $at, %hi(PastGoalGlad_table)
    addu $at, $at, $v0
    lw $v0, %lo(PastGoalGlad_table)($at)
    jr $v0
     nop
2:
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x1B
    beq $v0, $zero, 9f
     addu $a0, $s0, $zero
    lbu $v0, 0xBC0($s0)
    addiu $v0, $v0, 0x1
    jal VoiceWhenFreeSeventh
     sb $v0, 0xBC0($s0)
    j 10f
     addu $a0, $s0, $zero
3:
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x1D
    beq $v0, $zero, 9f
     li $v1, 0x14
    lbu $v0, 0xBC0($s0)
    j 7f
     sw $v1, 0xB8C($s0)
4:
    lw $v0, 0xB8C($s0)
    beq $v0, $zero, 6f
     addiu $v0, $v0, -0x1
    j 9f
     sw $v0, 0xB8C($s0)
5:
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x1C
    beq $v0, $zero, 10f
     addu $a0, $s0, $zero
6:
    lbu $v0, 0xBC0($s0)
7:
    addiu $v0, $v0, 0x1
    j 9f
     sb $v0, 0xBC0($s0)
8:
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x1D
    beq $v0, $zero, 9f
     li $v0, 0x2
    sb $v0, 0xBC0($s0)
    li $v0, 0x14
    sw $v0, 0xB8C($s0)
9:
    addu $a0, $s0, $zero
10:
    li $a1, 0x1
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
.section .rodata.PastGoalGlad_table, "a", @progbits
PastGoalGlad_table:
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 8b

# @routine 820B3F2C PastGoalSad
# WHAT IT DOES: Shows that a rider is sad to have lost.
# HOW: One motion, then a rest of 20 frames and another motion, over and over. Its size grows as in PastGoalGlad, and it is tilted as the ground is.
# Entry: the rider. Exit: 0.
# @table 820BB1F0 PastGoalSad_table
.section .text.PastGoalSad, "ax", @progbits
.globl PastGoalSad
PastGoalSad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0xB84($s0)
    lw $v1, 0x450($s0)
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    ori $v0, $v0, 0x60
    addiu $v1, $v1, -0x6000
    sw $v0, 0xB84($s0)
    jal BodyStraighten
     sw $v1, 0x450($s0)
    jal RiderMove
     addu $a0, $s0, $zero
    lw $v1, 0xAE0($s0)
    lui $v0, 0xD                         # 0x000DFFFF
    ori $v0, $v0, 0xFFFF
    slt $v0, $v0, $v1
    bne $v0, $zero, 1f
     ori $v0, $zero, 0x8000
    addu $v0, $v1, $v0
    sw $v0, 0xAE0($s0)
1:
    lbu $v1, 0xBC0($s0)
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 10f
     sll $v0, $v1, 2
    lui $at, %hi(PastGoalSad_table)
    addu $at, $at, $v0
    lw $v0, %lo(PastGoalSad_table)($at)
    jr $v0
     nop
2:
    addu $a0, $s0, $zero
    j 6f
     li $a1, 0x1E
3:
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x20
    beq $v0, $zero, 10f
     li $v1, 0x14
    lbu $v0, 0xBC0($s0)
    j 8f
     sw $v1, 0xB8C($s0)
4:
    lw $v0, 0xB8C($s0)
    beq $v0, $zero, 7f
     addiu $v0, $v0, -0x1
    j 10f
     sw $v0, 0xB8C($s0)
5:
    addu $a0, $s0, $zero
    li $a1, 0x1F
6:
    jal RiderMoveOnce
     nop
    beq $v0, $zero, 11f
     addu $a0, $s0, $zero
7:
    lbu $v0, 0xBC0($s0)
8:
    addiu $v0, $v0, 0x1
    j 10f
     sb $v0, 0xBC0($s0)
9:
    addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x20
    beq $v0, $zero, 10f
     li $v0, 0x2
    sb $v0, 0xBC0($s0)
    li $v0, 0x14
    sw $v0, 0xB8C($s0)
10:
    addu $a0, $s0, $zero
11:
    li $a1, 0x4
    jal RiderFaceSet
     addu $a2, $zero, $zero
    addu $v0, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
.section .rodata.PastGoalSad_table, "a", @progbits
PastGoalSad_table:
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 9b
