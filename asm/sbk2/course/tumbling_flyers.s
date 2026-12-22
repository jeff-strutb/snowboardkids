# Things that fly tumbling across one course and burst where they end or where
# they meet a rider: single ones that cross it, and pairs that come at each
# other from two sides, turn off and burst or go on.

.set noreorder
.set noat
.set nomacro

# @routine 8A0BBF28 TumblingFlyerSetUp
# WHAT IT DOES: Sets up a flyer at the start of its way.
# HOW: Turns the way's speed and goes back by 120 steps from the place it shall come by. One alone flies 240 frames, one of a pair 120 until it turns off.
# Entry: the flyer, its way set. Exit: nothing.
.section .text.TumblingFlyerSetUp, "ax", @progbits
.globl TumblingFlyerSetUp
TumblingFlyerSetUp:
    addiu $sp, $sp, -0x60
    sw $s1, 0x54($sp)
    addu $s1, $a0, $zero
    li $a0, 0x8
    sw $ra, 0x58($sp)
    jal CourseLoadPlainFile
     sw $s0, 0x50($sp)
    li $a0, 0x8
    jal CourseLoadThirdFile
     sw $v0, 0x24($s1)
    li $a0, 0x8
    sw $v0, 0x28($s1)
    jal CourseThirdRecord
     sw $zero, 0x2C($s1)
    addiu $a0, $s1, 0x14
    lbu $v1, 0x4E($s1)
    li $a2, 0xC
    addiu $v0, $v0, 0x90
    sw $v0, 0x20($s1)
    lui $v0, %hi(tumbling_flyer_places)
    addiu $v0, $v0, %lo(tumbling_flyer_places)
    sll $a1, $v1, 1
    addu $a1, $a1, $v1
    sll $a1, $a1, 2
    jal memcpy
     addu $a1, $a1, $v0
    lbu $v0, 0x4E($s1)
    sll $v0, $v0, 1
    lui $a1, %hi(tumbling_flyer_turns)
    addu $a1, $a1, $v0
    lhu $a1, %lo(tumbling_flyer_turns)($a1)
    addiu $s0, $sp, 0x30
    jal TurnX
     addu $a0, $s0, $zero
    lbu $v0, 0x4E($s1)
    addu $a1, $s0, $zero
    addiu $a2, $s1, 0x3C
    sll $a0, $v0, 1
    addu $a0, $a0, $v0
    sll $a0, $a0, 2
    lui $v0, %hi(tumbling_flyer_speeds)
    addiu $v0, $v0, %lo(tumbling_flyer_speeds)
    jal PointTurn
     addu $a0, $a0, $v0
    lw $v1, 0x3C($s1)
    lui $a0, %hi(TumblingFlyerEnd)
    addiu $a0, $a0, %lo(TumblingFlyerEnd)
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    lw $v1, 0x14($s1)
    lw $a1, 0x40($s1)
    sll $v0, $v0, 3
    subu $v1, $v1, $v0
    sll $v0, $a1, 4
    subu $v0, $v0, $a1
    sw $v1, 0x14($s1)
    lw $v1, 0x18($s1)
    lw $a1, 0x44($s1)
    sll $v0, $v0, 3
    subu $v1, $v1, $v0
    sll $v0, $a1, 4
    sw $v1, 0x18($s1)
    lw $v1, 0x1C($s1)
    subu $v0, $v0, $a1
    sll $v0, $v0, 3
    subu $v1, $v1, $v0
    jal TaskSetEnd
     sw $v1, 0x1C($s1)
    lbu $v0, 0x4E($s1)
    sltiu $v0, $v0, 0x3
    beq $v0, $zero, 1f
     li $v0, 0xF0
    lui $a0, %hi(TumblingFlyerCross)
    addiu $a0, $a0, %lo(TumblingFlyerCross)
    j 2f
     sh $v0, 0x48($s1)
1:
    li $v0, 0x78
    sh $v0, 0x48($s1)
    lui $a0, %hi(TumblingFlyerMeet)
    addiu $a0, $a0, %lo(TumblingFlyerMeet)
2:
    jal TaskSetStep
     nop
    lw $ra, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 8A0BC084 TumblingFlyerCross
# WHAT IT DOES: Flies a flyer to the end of its way.
# HOW: It vanishes when its time is over and bursts on a rider within 0x300000.
# Entry: the flyer. Exit: nothing.
.section .text.TumblingFlyerCross, "ax", @progbits
.globl TumblingFlyerCross
TumblingFlyerCross:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 3f
     nop
    lw $v1, 0x14($s1)
    lw $a2, 0x3C($s1)
    lw $a0, 0x18($s1)
    lw $a3, 0x40($s1)
    lw $a1, 0x1C($s1)
    lw $t0, 0x44($s1)
    lhu $v0, 0x48($s1)
    addu $v1, $v1, $a2
    addu $a0, $a0, $a3
    addu $a1, $a1, $t0
    addiu $v0, $v0, -0x1
    sh $v0, 0x48($s1)
    sll $v0, $v0, 16
    sw $v1, 0x14($s1)
    sw $a0, 0x18($s1)
    bne $v0, $zero, 1f
     sw $a1, 0x1C($s1)
    jal TaskEnd
     nop
    j 5f
     nop
1:
    addiu $s0, $s1, 0x14
    addu $a0, $s0, $zero
    li $a1, -0x1
    jal TouchBurst
     lui $a2, 0x30                        # 0x00300000
    beq $v0, $zero, 2f
     nop
    jal BlastBoomMakeForAll
     addu $a0, $s0, $zero
    jal TaskEnd
     nop
2:
    lbu $v0, 0x4E($s1)
    lhu $v1, 0x4A($s1)
    sll $v0, $v0, 1
    lui $at, %hi(tumbling_flyer_pitch_steps)
    addu $at, $at, $v0
    lhu $v0, %lo(tumbling_flyer_pitch_steps)($at)
    lbu $a0, 0x4E($s1)
    addu $v1, $v1, $v0
    lhu $v0, 0x4C($s1)
    sll $a0, $a0, 1
    sh $v1, 0x4A($s1)
    lui $v1, %hi(tumbling_flyer_turn_steps)
    addu $v1, $v1, $a0
    lhu $v1, %lo(tumbling_flyer_turn_steps)($v1)
    addu $v0, $v0, $v1
    sh $v0, 0x4C($s1)
3:
    lhu $a1, 0x4A($s1)
    lhu $a2, 0x4C($s1)
    addu $a0, $s1, $zero
    jal TurnXY
     addu $s0, $zero, $zero
    addu $a0, $s0, $zero
4:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
5:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8A0BC1AC TumblingFlyerMeet
# WHAT IT DOES: Flies one of a pair to where the two meet, and decides how it goes on.
# HOW: At the end of its time ways 3 and 5 turn off and fly on for 120 frames, ways 4 and 6 turn towards each other and burst 10 frames later, 7 and 8 burst at once. A new course begins in the same frame. It pushes riders but does not burst on them here.
# Entry: the flyer. Exit: nothing.
# @table 8A0BCBC0 TumblingFlyerMeet_table
.section .text.TumblingFlyerMeet, "ax", @progbits
.globl TumblingFlyerMeet
TumblingFlyerMeet:
    addiu $sp, $sp, -0x40
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x38($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 11f
     nop
    lh $v0, 0x48($s1)
    beq $v0, $zero, 1f
     nop
    lw $v1, 0x14($s1)
    lw $a3, 0x3C($s1)
    lw $a0, 0x18($s1)
    lw $t0, 0x40($s1)
    lhu $a1, 0x48($s1)
    lw $v0, 0x1C($s1)
    lw $a2, 0x44($s1)
    addiu $a1, $a1, -0x1
    addu $v1, $v1, $a3
    addu $a0, $a0, $t0
    addu $v0, $v0, $a2
    sw $v1, 0x14($s1)
    sw $a0, 0x18($s1)
    sw $v0, 0x1C($s1)
    j 9f
     sh $a1, 0x48($s1)
1:
    lbu $v0, 0x4E($s1)
    addiu $v1, $v0, -0x3
    sltiu $v0, $v1, 0x6
    beq $v0, $zero, 9f
     sll $v0, $v1, 2
    lui $at, %hi(TumblingFlyerMeet_table)
    addu $at, $at, $v0
    lw $v0, %lo(TumblingFlyerMeet_table)($at)
    jr $v0
     nop
2:
    addiu $a0, $sp, 0x10
    jal TurnX
     ori $a1, $zero, 0xF300
    lbu $v0, 0x4E($s1)
    addiu $a1, $sp, 0x10
    addiu $a2, $s1, 0x3C
    sll $a0, $v0, 1
    addu $a0, $a0, $v0
    sll $a0, $a0, 2
    lui $v0, %hi(tumbling_flyer_speeds)
    addiu $v0, $v0, %lo(tumbling_flyer_speeds)
    jal PointTurn
     addu $a0, $a0, $v0
    lui $a0, %hi(TumblingFlyerCross)
    addiu $a0, $a0, %lo(TumblingFlyerCross)
    j 7f
     li $v0, 0x78
3:
    addiu $a0, $sp, 0x10
    j 6f
     li $a1, 0xE00
4:
    addiu $a0, $sp, 0x10
    jal TurnX
     ori $a1, $zero, 0xFC00
    lbu $v0, 0x4E($s1)
    addiu $a1, $sp, 0x10
    addiu $a2, $s1, 0x3C
    sll $a0, $v0, 1
    addu $a0, $a0, $v0
    sll $a0, $a0, 2
    lui $v0, %hi(tumbling_flyer_speeds)
    addiu $v0, $v0, %lo(tumbling_flyer_speeds)
    jal PointTurn
     addu $a0, $a0, $v0
    lui $a0, %hi(TumblingFlyerCross)
    addiu $a0, $a0, %lo(TumblingFlyerCross)
    j 7f
     li $v0, 0x78
5:
    addiu $a0, $sp, 0x10
    addu $a1, $zero, $zero
6:
    jal TurnX
     nop
    lbu $v0, 0x4E($s1)
    addiu $a1, $sp, 0x10
    addiu $a2, $s1, 0x3C
    sll $a0, $v0, 1
    addu $a0, $a0, $v0
    sll $a0, $a0, 2
    lui $v0, %hi(tumbling_flyer_speeds)
    addiu $v0, $v0, %lo(tumbling_flyer_speeds)
    jal PointTurn
     addu $a0, $a0, $v0
    lui $a0, %hi(TumblingFlyerBurst)
    addiu $a0, $a0, %lo(TumblingFlyerBurst)
    li $v0, 0xA
7:
    jal TaskRunStep
     sh $v0, 0x48($s1)
    j 10f
     addiu $a0, $s1, 0x14
8:
    jal BlastBoomMakeForAll
     addiu $a0, $s1, 0x14
    jal TaskEnd
     nop
9:
    addiu $a0, $s1, 0x14
10:
    li $a1, -0x1
    jal TouchBurst
     lui $a2, 0x30                        # 0x00300000
    lbu $v0, 0x4E($s1)
    lhu $v1, 0x4A($s1)
    sll $v0, $v0, 1
    lui $at, %hi(tumbling_flyer_pitch_steps)
    addu $at, $at, $v0
    lhu $v0, %lo(tumbling_flyer_pitch_steps)($at)
    lbu $a0, 0x4E($s1)
    addu $v1, $v1, $v0
    lhu $v0, 0x4C($s1)
    sll $a0, $a0, 1
    sh $v1, 0x4A($s1)
    lui $v1, %hi(tumbling_flyer_turn_steps)
    addu $v1, $v1, $a0
    lhu $v1, %lo(tumbling_flyer_turn_steps)($v1)
    addu $v0, $v0, $v1
    sh $v0, 0x4C($s1)
11:
    lhu $a1, 0x4A($s1)
    lhu $a2, 0x4C($s1)
    addu $a0, $s1, $zero
    jal TurnXY
     addu $s0, $zero, $zero
    addu $a0, $s0, $zero
12:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 12b
     addu $a0, $s0, $zero
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40
.section .rodata.TumblingFlyerMeet_table, "a", @progbits
TumblingFlyerMeet_table:
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 8b
    .word 8b

# @routine 8A0BC3D0 TumblingFlyerBurst
# WHAT IT DOES: Flies one of a pair to where it bursts.
# HOW: It bursts when its time is over or on a rider within 0x300000.
# Entry: the flyer. Exit: nothing.
.section .text.TumblingFlyerBurst, "ax", @progbits
.globl TumblingFlyerBurst
TumblingFlyerBurst:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 4f
     nop
    lw $v1, 0x14($s1)
    lw $a2, 0x3C($s1)
    lw $a0, 0x18($s1)
    lw $a3, 0x40($s1)
    lw $a1, 0x1C($s1)
    lw $t0, 0x44($s1)
    lhu $v0, 0x48($s1)
    addu $v1, $v1, $a2
    addu $a0, $a0, $a3
    addu $a1, $a1, $t0
    addiu $v0, $v0, -0x1
    sh $v0, 0x48($s1)
    sll $v0, $v0, 16
    sw $v1, 0x14($s1)
    sw $a0, 0x18($s1)
    bne $v0, $zero, 1f
     sw $a1, 0x1C($s1)
    j 2f
     addiu $a0, $s1, 0x14
1:
    addiu $s0, $s1, 0x14
    addu $a0, $s0, $zero
    li $a1, -0x1
    jal TouchBurst
     lui $a2, 0x30                        # 0x00300000
    beq $v0, $zero, 3f
     addu $a0, $s0, $zero
2:
    jal BlastBoomMakeForAll
     nop
    jal TaskEnd
     nop
3:
    lbu $v0, 0x4E($s1)
    lhu $v1, 0x4A($s1)
    sll $v0, $v0, 1
    lui $at, %hi(tumbling_flyer_pitch_steps)
    addu $at, $at, $v0
    lhu $v0, %lo(tumbling_flyer_pitch_steps)($at)
    lbu $a0, 0x4E($s1)
    addu $v1, $v1, $v0
    lhu $v0, 0x4C($s1)
    sll $a0, $a0, 1
    sh $v1, 0x4A($s1)
    lui $v1, %hi(tumbling_flyer_turn_steps)
    addu $v1, $v1, $a0
    lhu $v1, %lo(tumbling_flyer_turn_steps)($v1)
    addu $v0, $v0, $v1
    sh $v0, 0x4C($s1)
4:
    lhu $a1, 0x4A($s1)
    lhu $a2, 0x4C($s1)
    addu $a0, $s1, $zero
    jal TurnXY
     addu $s0, $zero, $zero
    addu $a0, $s0, $zero
5:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 5b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8A0BC4F0 TumblingFlyerEnd
# WHAT IT DOES: Ends a flyer.
# HOW: Gives the model's two files back.
# Entry: the task. Exit: nothing.
.section .text.TumblingFlyerEnd, "ax", @progbits
.globl TumblingFlyerEnd
TumblingFlyerEnd:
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

# @routine 8A0BC528 TumblingFlyerMakerSetUp
# WHAT IT DOES: Sets up the task that sends the flyers.
# HOW: The first round is 240 frames long.
# Entry: the task. Exit: nothing.
.section .text.TumblingFlyerMakerSetUp, "ax", @progbits
.globl TumblingFlyerMakerSetUp
TumblingFlyerMakerSetUp:
    addiu $sp, $sp, -0x18
    li $v0, 0xF0
    sw $ra, 0x10($sp)
    sh $v0, 0x0($a0)
    lui $a0, %hi(TumblingFlyerMakerRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TumblingFlyerMakerRun)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8A0BC550 TumblingFlyerMakerRun
# WHAT IT DOES: Sends the flyers, round after round.
# HOW: 120 frames before the end of a round one flies alone on one of three ways; at the end a pair comes on one of three, if two more tasks can be had. A round is 240 to 271 frames long.
# Entry: the task. Exit: nothing.
.section .text.TumblingFlyerMakerRun, "ax", @progbits
.globl TumblingFlyerMakerRun
TumblingFlyerMakerRun:
    addiu $sp, $sp, -0x28
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 4f
     li $v1, 0x78
    lhu $v0, 0x0($s3)
    addiu $v0, $v0, -0x1
    sh $v0, 0x0($s3)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 1f
     addu $a1, $zero, $zero
    lui $a0, %hi(TumblingFlyerSetUp)
    addiu $a0, $a0, %lo(TumblingFlyerSetUp)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xC8
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    lui $v1, 0xAAAA                      # 0xAAAAAAAB
    ori $v1, $v1, 0xAAAB
    multu $v0, $v1
    mfhi $t1
    srl $a0, $t1, 1
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    subu $v0, $v0, $v1
    sb $v0, 0x4E($s0)
1:
    lh $v0, 0x0($s3)
    bne $v0, $zero, 4f
     nop
    jal TaskRoom
     addu $a0, $zero, $zero
    slti $v0, $v0, 0x2
    bne $v0, $zero, 3f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    lui $v1, 0xAAAA                      # 0xAAAAAAAB
    ori $v1, $v1, 0xAAAB
    multu $v0, $v1
    lui $s4, %hi(TumblingFlyerSetUp)
    addiu $s4, $s4, %lo(TumblingFlyerSetUp)
    addu $a0, $s4, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0xC8
    mfhi $t1
    srl $t0, $t1, 1
    sll $v1, $t0, 1
    addu $v1, $v1, $t0
    subu $v0, $v0, $v1
    andi $v0, $v0, 0xFF
    jal TaskStart
     sll $s2, $v0, 1
    addu $s0, $v0, $zero
    beq $s0, $zero, 2f
     addiu $s1, $s2, 0x3
    sb $s1, 0x4E($s0)
2:
    addu $a0, $s4, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xC8
    addu $s0, $v0, $zero
    beq $s0, $zero, 3f
     addiu $v0, $s2, 0x4
    sb $v0, 0x4E($s0)
3:
    jal RandomNext
     nop
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0xF0
    sh $v0, 0x0($s3)
4:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28
