# The boss of course 11. He has two forms: when his first strength is
# used up he bursts into a smaller one that fights on. He is a rider like the
# others, with twelve limbs of his own and fewer states.

.set noreorder
.set noat
.set nomacro

# @routine 8C0BB2B0 TwoFormBossRun
# WHAT IT DOES: Runs the boss for one frame.
# HOW: Chooses his top speed by the distance to the first rider, so that he holds back when he is far ahead.
#   The speed follows by 0x1000 up or 0x80 down a frame. A hit that waits puts him in the hit state. His states
#   then run until one says it is done. At the end his limbs and the places others touch him at are made.
# Entry: the rider. Exit: nothing.
.section .text.TwoFormBossRun, "ax", @progbits
.globl TwoFormBossRun
TwoFormBossRun:
    addiu $sp, $sp, -0x68
    sw $s3, 0x5C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x60($sp)
    sw $s2, 0x58($sp)
    sw $s1, 0x54($sp)
    jal SceneMemory
     sw $s0, 0x50($sp)
    addiu $a0, $s3, 0x440
    addiu $a1, $s3, 0x434
    lw $v1, 0x434($s3)
    lw $t1, 0x440($s3)
    lw $a3, 0x438($s3)
    lw $t2, 0x444($s3)
    lw $t0, 0x43C($s3)
    lw $t3, 0x448($s3)
    li $a2, 0xC
    addu $s0, $v0, $zero
    subu $v1, $v1, $t1
    subu $a3, $a3, $t2
    subu $t0, $t0, $t3
    sw $v1, 0x44C($s3)
    sw $a3, 0x450($s3)
    jal memcpy
     sw $t0, 0x454($s3)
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
    lbu $v1, 0xBC4($s3)
    addu $a0, $v0, $zero
    lui $v0, 0xE0                        # 0x00E00000
    slt $v0, $v0, $a0
    sltiu $v1, $v1, 0x1
    and $v1, $v1, $v0
    beq $v1, $zero, 2f
     lui $v1, 0x40                        # 0x00400000
    lw $v0, 0xB84($s3)
    and $v0, $v0, $v1
    beq $v0, $zero, 1f
     lui $v0, 0x8C0                       # 0x08C00000
    addu $a0, $zero, $zero
    jal RiderTopSpeed
     li $a1, 0x4
    j 3f
     li $v1, -0x8000
1:
    slt $v0, $v0, $a0
    bne $v0, $zero, 4f
     lui $v0, 0x7                         # 0x00070000
    addu $a0, $zero, $zero
    jal RiderTopSpeed
     addu $a1, $zero, $zero
    j 3f
     li $v1, -0x8000
2:
    addu $a0, $zero, $zero
    jal RiderTopSpeed
     li $a1, 0x8
    lui $v1, 0x1                         # 0x00018000
    ori $v1, $v1, 0x8000
3:
    addu $v0, $v0, $v1
4:
    sw $v0, 0xAA4($s3)
    lw $v0, 0xAA4($s3)
    lui $v1, 0x18                        # 0x00180000
    slt $v0, $v1, $v0
    bnel $v0, $zero, 5f
     sw $v1, 0xAA4($s3)
5:
    lw $v0, 0xAA4($s3)
    lw $a3, 0xAA8($s3)
    subu $a2, $v0, $a3
    slti $v0, $a2, 0x1001
    beql $v0, $zero, 6f
     li $a2, 0x1000
6:
    slti $v0, $a2, -0x80
    bnel $v0, $zero, 7f
     li $a2, -0x80
7:
    lui $a0, 0xFFFB                      # 0xFFFBFFFF
    lw $v1, 0xB84($s3)
    lbu $a1, 0xBBD($s3)
    ori $a0, $a0, 0xFFFF
    addu $v0, $a3, $a2
    sw $v0, 0xAA8($s3)
    li $v0, 0x3
    and $v1, $v1, $a0
    beq $a1, $v0, 8f
     sw $v1, 0xB84($s3)
    lh $v1, 0xAC2($s3)
    beq $v1, $zero, 8f
     li $v0, 0x3D
    bnel $v1, $v0, 9f
     sh $zero, 0xAC2($s3)
    lw $v0, 0xB84($s3)
    li $v1, 0x2
    sb $v1, 0xBBD($s3)
    lui $v1, 0x40                        # 0x00400000
    sb $zero, 0xBBE($s3)
    sb $zero, 0xBBF($s3)
    and $v0, $v0, $v1
    beq $v0, $zero, 8f
     sb $zero, 0xBC0($s3)
    li $v0, 0x1
    sb $v0, 0xBBE($s3)
8:
    sh $zero, 0xAC2($s3)
9:
    lui $s0, %hi(two_form_boss_states)
    addiu $s0, $s0, %lo(two_form_boss_states)
10:
    lbu $v0, 0xBBD($s3)
    sll $v0, $v0, 2
    addu $v0, $v0, $s0
    lw $v0, 0x0($v0)
    jalr $v0
     addu $a0, $s3, $zero
    bne $v0, $zero, 10b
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
    subu $v0, $v0, $v1
    sw $v0, 0x48($sp)
    lw $v0, 0x4C($sp)
    lw $v1, 0x98C($s3)
    subu $v0, $v0, $v1
    sw $v0, 0x4C($sp)
    lw $v0, 0xB84($s3)
    lui $v1, 0x40                        # 0x00400000
    and $v0, $v0, $v1
    lui $a0, %hi(two_form_boss_middle_first)
    addiu $a0, $a0, %lo(two_form_boss_middle_first)
    beq $v0, $zero, 11f
     addu $a1, $s0, $zero
    lui $a0, %hi(two_form_boss_middle_second)
    addiu $a0, $a0, %lo(two_form_boss_middle_second)
11:
    jal PointThroughXform
     addiu $a2, $s3, 0xAD4
    addiu $a0, $s3, 0xB58
    addiu $a1, $s3, 0xAD4
    jal memcpy
     li $a2, 0xC
    jal TouchAddTarget
     addiu $a0, $s3, 0xB50
    jal TwoFormBossLimbsMake
     addu $a0, $s3, $zero
    lw $v0, 0xB84($s3)
    lui $v1, 0x40                        # 0x00400000
    and $v0, $v0, $v1
    beq $v0, $zero, 12f
     addiu $a1, $sp, 0x30
    lui $a0, %hi(two_form_boss_middle_second)
    addiu $a0, $a0, %lo(two_form_boss_middle_second)
    jal PointThroughXform
     addiu $a2, $s3, 0xAE4
    j 13f
     nop
12:
    lui $s0, %hi(two_form_boss_touch_points)
    addiu $s0, $s0, %lo(two_form_boss_touch_points)
    addu $a0, $s0, $zero
    addiu $a1, $s3, 0x38
    jal PointThroughXform
     addiu $a2, $s3, 0xAE4
    addiu $a0, $s0, 0xC
    addiu $a1, $s3, 0xB0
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
    addiu $a0, $s0, 0x18
    addiu $a1, $s3, 0x128
    lw $v0, 0xAF0($s3)
    lw $t0, 0x984($s3)
    lw $v1, 0xAF4($s3)
    lw $t1, 0x988($s3)
    lw $a3, 0xAF8($s3)
    lw $t2, 0x98C($s3)
    addiu $a2, $s3, 0xAFC
    subu $v0, $v0, $t0
    subu $v1, $v1, $t1
    subu $a3, $a3, $t2
    sw $v0, 0xAF0($s3)
    sw $v1, 0xAF4($s3)
    jal PointThroughXform
     sw $a3, 0xAF8($s3)
    lw $v0, 0xAFC($s3)
    lw $a1, 0x984($s3)
    lw $v1, 0xB00($s3)
    lw $a2, 0x988($s3)
    lw $a0, 0xB04($s3)
    lw $a3, 0x98C($s3)
    subu $v0, $v0, $a1
    subu $v1, $v1, $a2
    subu $a0, $a0, $a3
    sw $v0, 0xAFC($s3)
    sw $v1, 0xB00($s3)
    sw $a0, 0xB04($s3)
13:
    lw $ra, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8C0BB66C TwoFormBossSetUp
# WHAT IT DOES: Puts the boss at the start of the course.
# HOW: Takes his column from a table by his number and the row from the first piece of ground, clears his
#   transforms, gives his 12 limbs their models and sets the first pose, his sizes and his strength of 10 hits.
# Entry: the rider. Exit: 1, so that racing begins in the same frame.
.section .text.TwoFormBossSetUp, "ax", @progbits
.globl TwoFormBossSetUp
TwoFormBossSetUp:
    addiu $sp, $sp, -0x58
    sw $s2, 0x40($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x50($sp)
    sw $s5, 0x4C($sp)
    sw $s4, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s1, 0x3C($sp)
    jal SceneMemory
     sw $s0, 0x38($sp)
    addiu $s1, $s2, 0x970
    addu $a0, $s1, $zero
    lui $s0, %hi(identity_matrix)
    addiu $s0, $s0, %lo(identity_matrix)
    addu $a1, $s0, $zero
    li $a2, 0x20
    jal memcpy
     addu $s5, $v0, $zero
    addu $a0, $s1, $zero
    lhu $a1, 0xA94($s2)
    addu $s3, $zero, $zero
    jal TurnY
     addu $s4, $s2, $zero
    addiu $a0, $s2, 0x990
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    addiu $a0, $s2, 0x9B0
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    lbu $v0, 0xBB8($s2)
    addiu $s1, $s5, 0x30
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    sll $v0, $v0, 2
    lui $at, %hi(two_form_boss_starts)
    addu $at, $at, $v0
    lw $v0, %lo(two_form_boss_starts)($at)
    addiu $a2, $sp, 0x10
    addiu $a3, $sp, 0x20
    jal GroundCellEnds
     sw $v0, 0x434($s2)
    addu $a0, $s2, $zero
    addu $a1, $s1, $zero
    addu $a2, $zero, $zero
    lw $v1, 0x18($sp)
    addiu $s0, $s2, 0x434
    addu $a3, $s0, $zero
    lui $v0, 0x20                        # 0x00200000
    addu $v1, $v1, $v0
    jal GroundFindCell
     sw $v1, 0x43C($s2)
    addu $a0, $s1, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    lui $a3, 0x10                        # 0x00100000
    jal GroundHeightGet
     sh $v0, 0xB94($s2)
    addiu $a0, $s2, 0x440
    addu $a1, $s0, $zero
    li $a2, 0xC
    jal memcpy
     sw $v0, 0x438($s2)
    li $v0, 0x1000
    sw $zero, 0x44C($s2)
    sw $zero, 0x450($s2)
    sw $zero, 0x454($s2)
    sh $v0, 0xA94($s2)
1:
    addiu $a0, $s4, 0x38
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lw $v0, 0x4($s2)
    sw $v0, 0x5C($s4)
    lw $v0, 0x8($s2)
    sw $zero, 0x64($s4)
    sw $v0, 0x60($s4)
    lbu $a0, 0xBB9($s2)
    lbu $a1, 0xBBA($s2)
    sll $s0, $s3, 4
    jal RiderListsFind
     addiu $s3, $s3, 0x1
    addu $v0, $v0, $s0
    sw $v0, 0x58($s4)
    slti $v0, $s3, 0xC
    bne $v0, $zero, 1b
     addiu $s4, $s4, 0x3C
    sh $zero, 0xA8C($s2)
    lw $a0, 0x0($s2)
    addu $a1, $zero, $zero
    jal MotionBoneCount
     addu $s3, $zero, $zero
    sb $v0, 0xBB7($s2)
    andi $v0, $v0, 0xFF
    blez $v0, 3f
     lui $v1, 0x11                        # 0x00110000
    li $s0, 0x488
2:
    lw $a0, 0x0($s2)
    lh $a1, 0xA8C($s2)
    sll $a2, $s3, 16
    sra $a2, $a2, 16
    jal BoneMotionStart
     addu $a3, $s2, $s0
    lbu $v0, 0xBB7($s2)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 2b
     addiu $s0, $s0, 0x48
    lui $v1, 0x11                        # 0x0011C000
3:
    lbu $a0, 0xBB8($s2)
    lbu $a1, 0xBC7($s2)
    ori $v1, $v1, 0xC000
    li $v0, 0x1
    sb $v0, 0xBBD($s2)
    lui $v0, 0x24                        # 0x00240000
    sw $v0, 0xB2C($s2)
    li $v0, 0x3
    sb $v0, 0xBB4($s2)
    addiu $v0, $s2, 0x434
    sw $v0, 0xB54($s2)
    lui $v0, 0x15                        # 0x00150000
    sb $zero, 0xBBE($s2)
    sw $v1, 0xB30($s2)
    sw $v1, 0xB34($s2)
    sw $v0, 0xB64($s2)
    bne $a1, $zero, 4f
     sb $a0, 0xB68($s2)
    lbu $a0, 0xBB8($s2)
    jal ChaseCameraMake
     nop
4:
    lw $v0, 0x10($s5)
    lw $v0, 0xAA0($v0)
    lw $a0, 0x1C($s2)
    lui $v1, 0xFFFF                      # 0xFFFF0000
    addu $v0, $v0, $v1
    beq $a0, $zero, 5f
     sw $v0, 0xAA0($s2)
    lbu $v0, 0xBB8($s2)
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    lw $v0, 0x0($v0)
    addu $v0, $a0, $v0
    sw $v0, 0x28($s2)
5:
    li $v0, 0xA
    sb $v0, 0xBDB($s2)
    li $v0, 0x1
    lw $ra, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8C0BB8E0 TwoFormBossRace
# WHAT IT DOES: Runs the boss's step while he races.
# HOW: Waiting, racing or rolling out, by rider_state_kind.
# Entry: the rider. Exit: 1 when his next state shall run at once.
.section .text.TwoFormBossRace, "ax", @progbits
.globl TwoFormBossRace
TwoFormBossRace:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0xBBE($a0)
    sll $v0, $v0, 2
    lui $at, %hi(two_form_boss_race_steps)
    addu $at, $at, $v0
    lw $v0, %lo(two_form_boss_race_steps)($at)
    jalr $v0
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8C0BB910 TwoFormBossChange
# WHAT IT DOES: Gives the boss his second form.
# HOW: The models of the second form follow the twelve of the first. He gets smaller and has two places less to be
#   touched at.
# Entry: the rider. Exit: nothing.
.section .text.TwoFormBossChange, "ax", @progbits
.globl TwoFormBossChange
TwoFormBossChange:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $zero, $zero
    sw $s2, 0x18($sp)
    addu $s2, $s1, $zero
    sw $ra, 0x1C($sp)
1:
    lbu $a0, 0xBB9($s1)
    jal RiderListsFind
     lbu $a1, 0xBBA($s1)
    sll $v1, $s0, 4
    addu $v0, $v0, $v1
    addiu $v0, $v0, 0xC0
    sw $v0, 0x58($s2)
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0xC
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0x3C
    lw $v1, 0xB84($s1)
    lui $v0, 0x10                        # 0x00100000
    sw $v0, 0xAE0($s1)
    sw $v0, 0xB2C($s1)
    li $v0, 0x1
    sb $v0, 0xBB4($s1)
    lui $v0, 0x40                        # 0x00400000
    or $v1, $v1, $v0
    sw $v1, 0xB84($s1)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8C0BB998 TwoFormBossWait
# WHAT IT DOES: Keeps the boss at the start until the race begins.
# HOW: Loses an eighth of his speed a frame, with his weight on; goes over to racing when the riders may go.
# Entry: the rider. Exit: 1 when racing begins, else 0.
.section .text.TwoFormBossWait, "ax", @progbits
.globl TwoFormBossWait
TwoFormBossWait:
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
    j 6f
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
     addu $v0, $a1, $zero
    addiu $v0, $a1, 0x7
3:
    addu $a0, $s0, $zero
    lw $v1, 0x450($s0)
    sra $v0, $v0, 3
    subu $v0, $a1, $v0
    sw $v0, 0x454($s0)
    li $v0, -0x8000
    addu $v1, $v1, $v0
    jal RiderMove
     sw $v1, 0x450($s0)
    lw $v0, 0xB84($s0)
    lui $v1, 0x40                        # 0x00400000
    and $v0, $v0, $v1
    beq $v0, $zero, 4f
     addu $a0, $s0, $zero
    j 5f
     li $a1, 0x2
4:
    addu $a1, $zero, $zero
5:
    jal RiderMoveRepeat
     nop
    addu $v0, $zero, $zero
6:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8C0BBA54 TwoFormBossRide
# WHAT IT DOES: Lets the boss race and attack.
# HOW: Turns by at most 0x38 a frame to the point he makes for. On the ground he drops all speed to the side and gets
#   his push along his own axes; in the air he loses a 16th. His head follows the first rider. In the second form he
#   drops rocks when his wait is over. In the first he shoots one way at a rider within 0xE00000 and another way at
#   one further off; a near rider may get up to three more shots, 10 frames apart. A button of the second pad gives
#   him the second form at once, a thing left over from testing.
# Entry: the rider. Exit: 1 when another state shall run at once, else 0.
.section .text.TwoFormBossRide, "ax", @progbits
.globl TwoFormBossRide
TwoFormBossRide:
    addiu $sp, $sp, -0x68
    sw $s2, 0x58($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x60($sp)
    sw $s3, 0x5C($sp)
    sw $s1, 0x54($sp)
    jal SceneMemory
     sw $s0, 0x50($sp)
    lw $v1, 0xB84($s2)
    addu $s3, $v0, $zero
    lui $v0, 0x10                        # 0x00100000
    and $v0, $v1, $v0
    beq $v0, $zero, 1f
     addu $a0, $s2, $zero
    jal RiderSetState
     li $a1, 0x3
    j 38f
     li $v0, 0x1
1:
    lui $v0, 0x8                         # 0x00080000
    and $v0, $v1, $v0
    beq $v0, $zero, 2f
     nop
    jal RiderSetPart
     li $a1, 0x2
    j 38f
     li $v0, 0x1
2:
    lui $v0, %hi(second_pad_pressed)
    lw $v0, %lo(second_pad_pressed)($v0)
    andi $v0, $v0, 0x20
    beq $v0, $zero, 3f
     nop
    jal TwoFormBossChange
     addu $a0, $s2, $zero
3:
    lbu $v0, 0xBBF($s2)
    bne $v0, $zero, 7f
     addiu $v0, $v0, 0x1
    sb $v0, 0xBBF($s2)
    lw $v0, 0x50($s3)
    sltiu $v0, $v0, 0x1E
    beq $v0, $zero, 4f
     lui $v1, 0x40                        # 0x00400000
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 2
    j 6f
     addiu $v0, $v0, 0x5A
4:
    lw $v0, 0xB84($s2)
    and $v0, $v0, $v1
    beq $v0, $zero, 5f
     nop
    jal RandomNext
     nop
    j 6f
     andi $v0, $v0, 0xF
5:
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 1
6:
    sw $v0, 0xB8C($s2)
    sw $zero, 0xB90($s2)
7:
    lw $v0, 0xB84($s2)
    addu $a0, $s2, $zero
    lui $v1, 0x4                         # 0x00040000
    or $v0, $v0, $v1
    jal ComputerAim
     sw $v0, 0xB84($s2)
    lw $a0, 0xA7C($s2)
    lw $a1, 0xA84($s2)
    lw $a2, 0x434($s2)
    jal DirectionBetween
     lw $a3, 0x43C($s2)
    lhu $a0, 0xA94($s2)
    subu $v0, $v0, $a0
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 8f
     addu $a1, $v1, $zero
    ori $a1, $v1, 0xE000
8:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x39
    beql $v0, $zero, 9f
     li $a1, 0x38
9:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x38
    bnel $v0, $zero, 10f
     li $a1, -0x38
10:
    lw $v0, 0xB84($s2)
    addu $a1, $a0, $a1
    andi $v0, $v0, 0x1
    bne $v0, $zero, 12f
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
    lui $a0, %hi(two_form_boss_push)
    addiu $a0, $a0, %lo(two_form_boss_push)
    addiu $a1, $sp, 0x10
    jal PointTurn
     addu $a2, $s0, $zero
    lw $v0, 0x34($sp)
    bgtzl $v0, 11f
     sw $zero, 0x34($sp)
11:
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
    j 15f
     addu $v0, $v0, $v1
12:
    lw $v1, 0x44C($s2)
    bgez $v1, 13f
     addu $v0, $v1, $zero
    addiu $v0, $v1, 0xF
13:
    lw $a0, 0x454($s2)
    sra $v0, $v0, 4
    subu $v0, $v1, $v0
    sw $v0, 0x44C($s2)
    bgez $a0, 14f
     addu $v0, $a0, $zero
    addiu $v0, $a0, 0xF
14:
    sra $v0, $v0, 4
    subu $v0, $a0, $v0
15:
    sw $v0, 0x454($s2)
    lw $v0, 0x450($s2)
    bgtzl $v0, 16f
     sw $zero, 0x450($s2)
16:
    lw $v0, 0x450($s2)
    addu $a0, $s2, $zero
    lui $v1, 0xFFFF                      # 0xFFFF0000
    addu $v0, $v0, $v1
    jal RiderMove
     sw $v0, 0x450($s2)
    jal TwoFormBossLimbsMake
     addu $a0, $s2, $zero
    lw $a0, 0x10($s3)
    addiu $a1, $s2, 0x164
    addiu $a2, $sp, 0x40
    jal PointSeenFrom
     addiu $a0, $a0, 0x434
    lw $a0, 0x40($sp)
    lw $a1, 0x48($sp)
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1000
    bne $v0, $zero, 17f
     addu $a1, $v1, $zero
    ori $a1, $v1, 0xE000
17:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x81
    beql $v0, $zero, 18f
     li $a1, 0x80
18:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x80
    bnel $v0, $zero, 19f
     li $a1, -0x80
19:
    lhu $v0, 0xA9E($s2)
    lw $v1, 0xB84($s2)
    addu $v0, $v0, $a1
    sh $v0, 0xA9E($s2)
    lui $v0, 0x40                        # 0x00400000
    and $v1, $v1, $v0
    beq $v1, $zero, 23f
     addu $a0, $s2, $zero
    jal RiderMoveRepeat
     li $a1, 0x3
    bnel $v0, $zero, 20f
     sw $zero, 0xB90($s2)
20:
    lw $v0, 0xB90($s2)
    li $v1, 0x4
    addiu $v0, $v0, 0x1
    bne $v0, $v1, 21f
     sw $v0, 0xB90($s2)
    sw $zero, 0xB90($s2)
    addiu $a0, $s2, 0x434
    jal SoundAt
     li $a1, 0x4B
21:
    lw $v0, 0xB8C($s2)
    bne $v0, $zero, 37f
     addiu $v0, $v0, -0x1
    jal BossRockMake
     addu $a0, $s2, $zero
    lbu $v0, 0x86($s3)
    beq $v0, $zero, 22f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 1
    j 37f
     addiu $v0, $v0, 0x1E
22:
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    j 37f
     addiu $v0, $v0, 0x3C
23:
    jal RiderMoveRepeat
     li $a1, 0x1
    bnel $v0, $zero, 24f
     sw $zero, 0xB90($s2)
24:
    lw $v0, 0xB90($s2)
    addiu $v0, $v0, 0x1
    xori $v1, $v0, 0x4
    sltiu $v1, $v1, 0x1
    sw $v0, 0xB90($s2)
    xori $v0, $v0, 0xC
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 25f
     addiu $a0, $s2, 0x434
    jal SoundAt
     li $a1, 0x4A
25:
    lw $a2, 0x10($s3)
    lw $v0, 0xB88($a2)
    bne $v0, $zero, 38f
     addu $v0, $zero, $zero
    lw $v0, 0xB8C($s2)
    bnel $v0, $zero, 37f
     addiu $v0, $v0, -0x1
    lbu $a1, 0xBC0($s2)
    beq $a1, $zero, 30f
     li $v0, 0x2
    lbu $v1, 0xBBF($s2)
    bne $v1, $v0, 28f
     addiu $v0, $a1, -0x1
    lbu $a0, 0xBB8($s2)
    jal ArcingShotThrow
     sb $v0, 0xBC0($s2)
    beq $v0, $zero, 26f
     nop
    jal BackLightMake
     addu $a0, $s2, $zero
26:
    lbu $v0, 0xBC0($s2)
    bne $v0, $zero, 37f
     li $v0, 0xA
    lbu $v0, 0x86($s3)
    beq $v0, $zero, 27f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0xF
    j 37f
     addiu $v0, $v0, 0x8
27:
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 1
    j 37f
     addiu $v0, $v0, 0x1E
28:
    lbu $a0, 0xBB8($s2)
    jal RandomShotThrow
     sb $v0, 0xBC0($s2)
    beq $v0, $zero, 29f
     nop
    jal BackLightMake
     addu $a0, $s2, $zero
29:
    lbu $v0, 0xBC0($s2)
    bnel $v0, $zero, 37f
     li $v0, 0xA
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 1
    j 37f
     addiu $v0, $v0, 0x1E
30:
    lw $a3, 0x434($s2)
    lw $a0, 0x434($a2)
    lw $v1, 0x438($s2)
    lw $a1, 0x438($a2)
    lw $v0, 0x43C($s2)
    lw $a2, 0x43C($a2)
    subu $a0, $a3, $a0
    subu $a1, $v1, $a1
    jal LengthOfLine
     subu $a2, $v0, $a2
    lui $v1, 0xDF                        # 0x00DFFFFF
    ori $v1, $v1, 0xFFFF
    sltu $v1, $v1, $v0
    bne $v1, $zero, 34f
     nop
    jal ArcingShotThrow
     lbu $a0, 0xBB8($s2)
    beq $v0, $zero, 31f
     nop
    jal BackLightMake
     addu $a0, $s2, $zero
31:
    jal RandomNext
     nop
    andi $v0, $v0, 0x3
    beq $v0, $zero, 32f
     sb $v0, 0xBC0($s2)
    li $v0, 0x2
    sb $v0, 0xBBF($s2)
    j 37f
     li $v0, 0xA
32:
    lbu $v0, 0x86($s3)
    beq $v0, $zero, 33f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0xF
    j 37f
     addiu $v0, $v0, 0x8
33:
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 1
    j 37f
     addiu $v0, $v0, 0x3C
34:
    lbu $a0, 0xBB8($s2)
    jal RandomShotThrow
     nop
    beq $v0, $zero, 35f
     nop
    jal BackLightMake
     addu $a0, $s2, $zero
35:
    lbu $v0, 0x86($s3)
    beq $v0, $zero, 36f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0xF
    j 37f
     addiu $v0, $v0, 0x8
36:
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x3C
37:
    sw $v0, 0xB8C($s2)
    addu $v0, $zero, $zero
38:
    lw $ra, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8C0BC008 TwoFormBossRollOut
# WHAT IT DOES: Lets the boss roll out behind the goal.
# HOW: Loses an eighth of his speed a frame, with his weight on.
# Entry: the rider. Exit: 0.
.section .text.TwoFormBossRollOut, "ax", @progbits
.globl TwoFormBossRollOut
TwoFormBossRollOut:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $v1, 0x44C($s0)
    bgez $v1, 1f
     addu $v0, $v1, $zero
    addiu $v0, $v1, 0x7
1:
    lw $a1, 0x454($s0)
    sra $v0, $v0, 3
    subu $v0, $v1, $v0
    sw $v0, 0x44C($s0)
    bgez $a1, 2f
     addu $v0, $a1, $zero
    addiu $v0, $a1, 0x7
2:
    addu $a0, $s0, $zero
    lw $v1, 0x450($s0)
    sra $v0, $v0, 3
    subu $v0, $a1, $v0
    sw $v0, 0x454($s0)
    li $v0, -0x8000
    addu $v1, $v1, $v0
    jal RiderMove
     sw $v1, 0x450($s0)
    lw $v0, 0xB84($s0)
    lui $v1, 0x40                        # 0x00400000
    and $v0, $v0, $v1
    beq $v0, $zero, 3f
     addu $a0, $s0, $zero
    j 4f
     li $a1, 0x2
3:
    addu $a1, $zero, $zero
4:
    jal RiderMoveRepeat
     nop
    addu $v0, $zero, $zero
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8C0BC0A8 TwoFormBossHit
# WHAT IT DOES: Runs the boss's step while a hit holds him.
# HOW: One for each form, by rider_state_kind.
# Entry: the rider. Exit: 1 when his next state shall run at once.
.section .text.TwoFormBossHit, "ax", @progbits
.globl TwoFormBossHit
TwoFormBossHit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0xBBE($a0)
    sll $v0, $v0, 2
    lui $at, %hi(two_form_boss_hits)
    addu $at, $at, $v0
    lw $v0, %lo(two_form_boss_hits)($at)
    jalr $v0
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8C0BC0D8 TwoFormBossStagger
# WHAT IT DOES: A hit in the first form: he staggers on, loses pieces and may burst into the second form.
# HOW: The hit takes one of his 10 strengths. In frames 5 and 15 four pieces fly off. He steers and moves as when he
#   races. When the pose has run out he races on; if his strength is gone 30 pieces fly and the second form begins
#   with a strength of 3.
# Entry: the rider. Exit: 0.
.section .text.TwoFormBossStagger, "ax", @progbits
.globl TwoFormBossStagger
TwoFormBossStagger:
    addiu $sp, $sp, -0x60
    sw $s2, 0x58($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x5C($sp)
    sw $s1, 0x54($sp)
    jal SceneMemory
     sw $s0, 0x50($sp)
    lbu $v0, 0xBBF($s2)
    bne $v0, $zero, 2f
     ori $v0, $zero, 0xFFFF
    lbu $v1, 0xBBF($s2)
    lw $a0, 0xB84($s2)
    sh $v0, 0xA8C($s2)
    lui $v0, 0x8                         # 0x00080000
    sw $zero, 0xB8C($s2)
    addiu $v1, $v1, 0x1
    and $a0, $a0, $v0
    bne $a0, $zero, 2f
     sb $v1, 0xBBF($s2)
    lbu $v0, 0xBDB($s2)
    beq $v0, $zero, 1f
     addiu $v0, $v0, -0x1
    sb $v0, 0xBDB($s2)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 2f
     nop
1:
    addiu $a0, $s2, 0x434
    jal SoundAt
     li $a1, 0x4C
2:
    lw $v0, 0xB8C($s2)
    addiu $v0, $v0, 0x1
    xori $v1, $v0, 0x5
    sltiu $v1, $v1, 0x1
    sw $v0, 0xB8C($s2)
    xori $v0, $v0, 0xF
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 3f
     addu $a0, $s2, $zero
    jal BossPieceMake
     addu $a0, $s2, $zero
    jal BossPieceMake
     addu $a0, $s2, $zero
    jal BossPieceMake
     addu $a0, $s2, $zero
    jal BossPieceMake
     addu $a0, $s2, $zero
    addu $a0, $s2, $zero
3:
    li $v0, 0x200
    jal ComputerAim
     sw $v0, 0xB88($s2)
    lw $a0, 0xA7C($s2)
    lw $a1, 0xA84($s2)
    lw $a2, 0x434($s2)
    jal DirectionBetween
     lw $a3, 0x43C($s2)
    lhu $a0, 0xA94($s2)
    subu $v0, $v0, $a0
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 4f
     addu $a1, $v1, $zero
    ori $a1, $v1, 0xE000
4:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x39
    beql $v0, $zero, 5f
     li $a1, 0x38
5:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x38
    bnel $v0, $zero, 6f
     li $a1, -0x38
6:
    lw $v0, 0xB84($s2)
    addu $a1, $a0, $a1
    andi $v0, $v0, 0x1
    bne $v0, $zero, 8f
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
    lui $a0, %hi(two_form_boss_push)
    addiu $a0, $a0, %lo(two_form_boss_push)
    addiu $a1, $sp, 0x10
    jal PointTurn
     addu $a2, $s0, $zero
    lw $v0, 0x34($sp)
    bgtzl $v0, 7f
     sw $zero, 0x34($sp)
7:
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
    j 11f
     addu $v0, $v0, $v1
8:
    lw $v1, 0x44C($s2)
    bgez $v1, 9f
     addu $v0, $v1, $zero
    addiu $v0, $v1, 0xF
9:
    lw $a0, 0x454($s2)
    sra $v0, $v0, 4
    subu $v0, $v1, $v0
    sw $v0, 0x44C($s2)
    bgez $a0, 10f
     addu $v0, $a0, $zero
    addiu $v0, $a0, 0xF
10:
    sra $v0, $v0, 4
    subu $v0, $a0, $v0
11:
    sw $v0, 0x454($s2)
    lw $v0, 0x450($s2)
    bgtzl $v0, 12f
     sw $zero, 0x450($s2)
12:
    lw $v0, 0x450($s2)
    addu $a0, $s2, $zero
    lui $v1, 0xFFFF                      # 0xFFFF0000
    addu $v0, $v0, $v1
    jal RiderMove
     sw $v0, 0x450($s2)
    addu $a0, $s2, $zero
    jal RiderMoveOnce
     li $a1, 0x4
    beq $v0, $zero, 14f
     li $v0, 0x1
    lbu $v1, 0xBDB($s2)
    sw $zero, 0xB88($s2)
    sb $v0, 0xBBD($s2)
    sb $v0, 0xBBE($s2)
    sb $zero, 0xBBF($s2)
    bne $v1, $zero, 14f
     sb $zero, 0xBC0($s2)
    addu $s0, $zero, $zero
13:
    jal BossPieceMake
     addu $a0, $s2, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x1E
    bne $v0, $zero, 13b
     addiu $a1, $s2, 0x434
    addiu $s0, $sp, 0x30
    addu $a0, $s0, $zero
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x34($sp)
    lui $v1, 0x30                        # 0x00300000
    addu $v0, $v0, $v1
    sw $v0, 0x34($sp)
    lbu $a1, 0xBB8($s2)
    jal BlastBoomMakeForOwner
     addu $a0, $s0, $zero
    jal TwoFormBossChange
     addu $a0, $s2, $zero
    addu $a0, $s2, $zero
    li $a1, 0x2
    li $v0, 0x3
    jal RiderMoveRepeat
     sb $v0, 0xBDB($a0)
14:
    addu $v0, $zero, $zero
    lw $ra, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 8C0BC3B8 TwoFormBossThrown
# WHAT IT DOES: A hit in the second form throws him up.
# HOW: Goes straight up at 0x80000 and falls with his weight, dropping a rock every 16 frames. Back on the ground he
#   races on, or is beaten if his strength is gone.
# Entry: the rider. Exit: 0.
.section .text.TwoFormBossThrown, "ax", @progbits
.globl TwoFormBossThrown
TwoFormBossThrown:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v1, 0xBBF($s0)
    bne $v1, $zero, 1f
     addiu $v1, $v1, 0x1
    lw $v0, 0xB84($s0)
    sb $v1, 0xBBF($s0)
    lui $v1, 0x8                         # 0x00080000
    and $v0, $v0, $v1
    bne $v0, $zero, 1f
     sw $v1, 0x450($s0)
    lbu $v0, 0xBDB($s0)
    beq $v0, $zero, 1f
     addiu $v0, $v0, -0x1
    sb $v0, 0xBDB($s0)
1:
    lw $v1, 0x450($s0)
    addu $a0, $s0, $zero
    li $v0, 0x200
    sw $v0, 0xB88($s0)
    li $v0, -0x8000
    sw $zero, 0x44C($s0)
    sw $zero, 0x454($s0)
    addu $v1, $v1, $v0
    jal RiderMove
     sw $v1, 0x450($s0)
    addu $a0, $s0, $zero
    jal RiderMoveRepeat
     li $a1, 0x5
    lui $v0, %hi(frame_counter)
    lhu $v0, %lo(frame_counter)($v0)
    andi $v0, $v0, 0xF
    bne $v0, $zero, 2f
     nop
    jal BossRockMake
     addu $a0, $s0, $zero
2:
    lw $v0, 0x450($s0)
    bgez $v0, 4f
     addu $v0, $zero, $zero
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 4f
     addu $v0, $zero, $zero
    lbu $v1, 0xBDB($s0)
    li $v0, 0x1
    sw $zero, 0xB88($s0)
    sb $v0, 0xBBD($s0)
    sb $v0, 0xBBE($s0)
    sb $zero, 0xBBF($s0)
    bne $v1, $zero, 3f
     sb $zero, 0xBC0($s0)
    lw $v0, 0xB84($s0)
    lui $v1, 0x10                        # 0x00100000
    or $v0, $v0, $v1
    sw $v0, 0xB84($s0)
3:
    addu $v0, $zero, $zero
4:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8C0BC4AC TwoFormBossBeaten
# WHAT IT DOES: The boss is beaten.
# HOW: Falls down once and then keeps lying.
# Entry: the rider. Exit: 0.
.section .text.TwoFormBossBeaten, "ax", @progbits
.globl TwoFormBossBeaten
TwoFormBossBeaten:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $v0, 0x450($s0)
    addu $a0, $s0, $zero
    li $v1, -0x8000
    addu $v0, $v0, $v1
    jal RiderMove
     sw $v0, 0x450($s0)
    lbu $v0, 0xBBF($s0)
    bne $v0, $zero, 1f
     addu $a0, $s0, $zero
    jal RiderMoveOnce
     li $a1, 0x6
    beq $v0, $zero, 3f
     addu $v0, $zero, $zero
    lbu $v0, 0xBBF($s0)
    addiu $v0, $v0, 0x1
    j 2f
     sb $v0, 0xBBF($s0)
1:
    jal RiderMoveRepeat
     li $a1, 0x7
2:
    addu $v0, $zero, $zero
3:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8C0BC520 TwoFormBossPlaceSettle
# WHAT IT DOES: Sets the boss's place against the course after all riders have moved.
# HOW: Keeps the place he is drawn at, finds his piece of ground, lets the walls push him back and reads the surface and
#   the light he is on.
# Entry: the rider. Exit: nothing.
.section .text.TwoFormBossPlaceSettle, "ax", @progbits
.globl TwoFormBossPlaceSettle
TwoFormBossPlaceSettle:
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

# @routine 8C0BC61C TwoFormBossLimbsMake
# WHAT IT DOES: Makes the places of the boss's limbs.
# HOW: Goes down the list of joints of his pose: each limb's turn is taken on the limb it hangs on. Limbs that hang on
#   the body itself are pressed flat while he is squashed. At the end his head is turned by upper_turn.
# Entry: the rider. Exit: nothing.
.section .text.TwoFormBossLimbsMake, "ax", @progbits
.globl TwoFormBossLimbsMake
TwoFormBossLimbsMake:
    addiu $sp, $sp, -0x70
    sw $s3, 0x64($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x6C($sp)
    sw $s4, 0x68($sp)
    sw $s2, 0x60($sp)
    sw $s1, 0x5C($sp)
    sw $s0, 0x58($sp)
    lw $a0, 0x0($s3)
    lh $a1, 0xA8C($s3)
    jal MotionLinksFind
     addiu $s0, $s3, 0x9F0
    addiu $a0, $s3, 0x990
    addiu $a1, $s3, 0x970
    addu $a2, $s0, $zero
    jal XformJoin
     addu $s2, $v0, $zero
    addiu $a0, $s3, 0x9B0
    addu $a1, $s0, $zero
    jal XformJoin
     addiu $a2, $s3, 0x950
    lbu $v0, 0xBB7($s3)
    blez $v0, 6f
     addu $s1, $zero, $zero
    addiu $s4, $sp, 0x30
    addu $s0, $s2, $zero
1:
    lbu $v1, 0x1($s0)
    li $v0, 0xFF
    bne $v1, $v0, 3f
     sll $a1, $v1, 4
    lw $v0, 0xB88($s3)
    andi $v0, $v0, 0x10
    beq $v0, $zero, 2f
     addu $a0, $s4, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lhu $v0, 0xB9E($s3)
    sh $v0, 0x38($sp)
    lbu $v0, 0x0($s0)
    addu $a1, $s4, $zero
    addiu $a2, $sp, 0x10
    sll $a0, $v0, 3
    addu $a0, $a0, $v0
    sll $a0, $a0, 3
    addu $a0, $a0, $s3
    jal XformJoin
     addiu $a0, $a0, 0x4A8
    lbu $v0, 0x0($s0)
    addiu $a0, $sp, 0x10
    j 5f
     addiu $a1, $s3, 0x950
2:
    lbu $v0, 0x0($s0)
    j 4f
     addiu $a1, $s3, 0x950
3:
    lbu $v0, 0x0($s0)
    subu $a1, $a1, $v1
    sll $a1, $a1, 2
    addiu $a1, $a1, 0x38
    addu $a1, $s3, $a1
4:
    sll $a0, $v0, 3
    addu $a0, $a0, $v0
    sll $a0, $a0, 3
    addu $a0, $a0, $s3
    addiu $a0, $a0, 0x4A8
5:
    sll $a2, $v0, 4
    subu $a2, $a2, $v0
    sll $a2, $a2, 2
    addiu $a2, $a2, 0x38
    jal XformJoin
     addu $a2, $s3, $a2
    lbu $v0, 0xBB7($s3)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x2
6:
    addiu $s2, $sp, 0x10
    addu $a0, $s2, $zero
    addiu $s1, $s3, 0x164
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0x20
    lhu $a1, 0xA9E($s3)
    addiu $s0, $sp, 0x30
    jal TurnY
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    addu $a1, $s2, $zero
    jal TurnJoin
     addu $a2, $s1, $zero
    lw $ra, 0x6C($sp)
    lw $s4, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 8C0BC7A8 TwoFormBossDraw
# WHAT IT DOES: Draws the boss in the four views.
# HOW: Makes the limbs' places; when the ground gives him a tint he is drawn in its two colours.
# Entry: the rider. Exit: nothing.
.section .text.TwoFormBossDraw, "ax", @progbits
.globl TwoFormBossDraw
TwoFormBossDraw:
    addiu $sp, $sp, -0xB0
    sw $s1, 0xA4($sp)
    addu $s1, $a0, $zero
    sw $ra, 0xA8($sp)
    jal SceneMemory
     sw $s0, 0xA0($sp)
    jal TwoFormBossLimbsMake
     addu $a0, $s1, $zero
    lbu $v0, 0xBCC($s1)
    srl $v0, $v0, 4
    bne $v0, $zero, 2f
     sll $v1, $v0, 3
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
1:
    lbu $a2, 0xBB7($s1)
    addiu $a1, $s1, 0x38
    jal ModelRowShow
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 1b
     addu $a0, $s0, $zero
    j 4f
     nop
2:
    lui $v0, %hi(rider_shades)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades)($v0)
    sb $v0, 0x6C($s1)
    lui $v0, %hi(rider_shades+0x1)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x1)($v0)
    sb $v0, 0x6D($s1)
    lui $v0, %hi(rider_shades+0x2)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x2)($v0)
    sb $v0, 0x6E($s1)
    lui $v0, %hi(rider_shades+0x4)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x4)($v0)
    sb $v0, 0x70($s1)
    lui $v0, %hi(rider_shades+0x5)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x5)($v0)
    sb $v0, 0x71($s1)
    lui $v0, %hi(rider_shades+0x6)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x6)($v0)
    addu $s0, $zero, $zero
    sb $v0, 0x72($s1)
    addu $a0, $s0, $zero
3:
    lbu $a2, 0xBB7($s1)
    addiu $a1, $s1, 0x38
    jal LitModelShow
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
4:
    lw $ra, 0xA8($sp)
    lw $s1, 0xA4($sp)
    lw $s0, 0xA0($sp)
    jr $ra
     addiu $sp, $sp, 0xB0

# @routine 8C0BC89C TwoFormBossShadow
# WHAT IT DOES: Lays the boss's shadow on the ground and draws it in the four views.
# HOW: Nine points round him are each set to the height of the ground below them; each form has its own nine.
# Entry: the rider. Exit: nothing.
.section .text.TwoFormBossShadow, "ax", @progbits
.globl TwoFormBossShadow
TwoFormBossShadow:
    addiu $sp, $sp, -0x30
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s6, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s2, $zero, $zero
    lui $s6, 0x40                        # 0x00400000
    addiu $s5, $v0, 0x30
    addu $s4, $s1, $zero
    li $s3, 0xA10
1:
    lw $v0, 0xB84($s1)
    and $v0, $v0, $s6
    beq $v0, $zero, 2f
     nop
    lw $v0, 0x984($s1)
    lui $v1, %hi(two_form_boss_shadow_second-0xA10)
    addu $v1, $v1, $s3
    lw $v1, %lo(two_form_boss_shadow_second-0xA10)($v1)
    addu $v0, $v0, $v1
    sw $v0, 0xA10($s4)
    lw $v0, 0x98C($s1)
    lui $v1, %hi(D_8C0BCAD8-0xA10)
    addu $v1, $v1, $s3
    lw $v1, %lo(D_8C0BCAD8-0xA10)($v1)
    j 3f
     addu $v0, $v0, $v1
2:
    lw $v0, 0x984($s1)
    lui $v1, %hi(two_form_boss_shadow_first-0xA10)
    addu $v1, $v1, $s3
    lw $v1, %lo(two_form_boss_shadow_first-0xA10)($v1)
    addu $v0, $v0, $v1
    sw $v0, 0xA10($s4)
    lw $v0, 0x98C($s1)
    lui $v1, %hi(D_8C0BCA6C-0xA10)
    addu $v1, $v1, $s3
    lw $v1, %lo(D_8C0BCA6C-0xA10)($v1)
    addu $v0, $v0, $v1
3:
    sw $v0, 0xA18($s4)
    addu $a0, $s1, $zero
    addu $a1, $s5, $zero
    lhu $a2, 0xB94($s1)
    addu $s0, $s1, $s3
    addu $a3, $s0, $zero
    addiu $s3, $s3, 0xC
    jal GroundFindCell
     addiu $s2, $s2, 0x1
    addu $a0, $s5, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    sw $v0, 0xA14($s4)
    slti $v0, $s2, 0x9
    bne $v0, $zero, 1b
     addiu $s4, $s4, 0xC
    li $v0, 0x1
    sb $v0, 0xBC1($s1)
    addu $s2, $zero, $zero
    andi $a0, $s2, 0xFFFF
4:
    li $a1, 0x1
    lui $a2, %hi(RiderShadowDraw)
    addiu $a2, $a2, %lo(RiderShadowDraw)
    jal DrawAdd
     addu $a3, $s1, $zero
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 4b
     andi $a0, $s2, 0xFFFF
    lw $ra, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30
