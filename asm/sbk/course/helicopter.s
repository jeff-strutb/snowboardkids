# The helicopter that flies over two of the courses. Each stretch of its flight
# is a routine of its own that names the speeds it wants: turning rotor, climb,
# speed ahead and turn. Four small routines bring the present ones closer a
# step a frame, and HelicopterMove moves it. The laps start the stretches.

.set noreorder
.set noat
.set nomacro

# @routine 8005616C HelicopterDraw
# WHAT IT DOES: Draws the helicopter, body and rotor, when it can be seen.
# HOW: The body's matrix is its pitch, heading and bank at its place; the
#   rotor's is a turn about the upright and a lift, on top of that. Nothing
#   sets the flag that says they are made, so they are made at every call.
#   Both lists lie in segment 2.
# Entry: the object. Exit: nothing.
.section .text.HelicopterDraw, "ax", @progbits
.globl HelicopterDraw
HelicopterDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0xA8
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    sb $zero, 0x44($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x18
    beq $v0, $zero, 4f
     lw $ra, 0x1C($sp)
    lb $t7, 0x44($s0)
    nop
    bne $t7, $zero, 2f
     nop
    lh $a1, 0x36($s0)
    jal TurnY
     addiu $a0, $sp, 0x84
    lui $t8, 0x60                        # 0x00600000
    sw $zero, 0x98($sp)
    sw $t8, 0x9C($sp)
    sw $zero, 0xA0($sp)
    lh $a2, 0x2C($s0)
    lh $a3, 0x2E($s0)
    addiu $a2, $a2, 0x800
    sll $t9, $a2, 16
    lh $a1, 0x30($s0)
    sra $a2, $t9, 16
    jal TurnZXY
     addiu $a0, $sp, 0x64
    lw $t5, 0x18($s0)
    addiu $a0, $sp, 0x84
    sw $t5, 0x78($sp)
    lw $t6, 0x1C($s0)
    addiu $a1, $sp, 0x64
    sw $t6, 0x7C($sp)
    lw $t7, 0x20($s0)
    addiu $a2, $sp, 0x44
    jal XformJoin
     sw $t7, 0x80($sp)
    jal MatrixMake
     addiu $a0, $sp, 0x64
    sw $v0, 0x3C($s0)
    jal MatrixMake
     addiu $a0, $sp, 0x44
    sw $v0, 0x40($s0)
2:
    lw $t8, 0x40($s0)
    lui $a1, %hi(gfx_next)
    beq $t8, $zero, 3f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t4, 0xE700                      # 0xE7000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $t4, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0xBC00                      # 0xBC000806
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    ori $t6, $t6, 0x806
    lui $a0, %hi(course_things_model_block)
    sw $t6, 0x0($v1)
    lh $a0, %lo(course_things_model_block)($a0)
    jal MemoryAddress
     sw $v1, 0x38($sp)
    lw $a2, 0x38($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t8, 0xBC00                      # 0xBC000C06
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t8, $t8, 0xC06
    lui $a0, %hi(course_things_pictures_block)
    sw $t8, 0x0($v1)
    lh $a0, %lo(course_things_pictures_block)($a0)
    jal MemoryAddress
     sw $v1, 0x34($sp)
    lw $t1, 0x34($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($t1)
    lw $v1, 0x0($a1)
    lui $t2, 0x102                       # 0x01020040
    addiu $t9, $v1, 0x8
    ori $t2, $t2, 0x40
    sw $t9, 0x0($a1)
    sw $t2, 0x0($v1)
    lw $t4, 0x3C($s0)
    lui $t6, 0x200                       # 0x02000000
    sw $t4, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t3, 0x600                       # 0x06000000
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    addiu $t6, $t6, 0x28F0
    sw $t6, 0x4($v1)
    sw $t3, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t4, 0x200                       # 0x02000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $t2, 0x0($v1)
    lw $t8, 0x40($s0)
    addiu $t4, $t4, 0x2DB8
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $t4, 0x4($v1)
    sw $t3, 0x0($v1)
3:
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xA8

# @routine 80056348 HelicopterEaseRotor
# WHAT IT DOES: Brings the rotor's speed closer to the one wanted.
# HOW: By 4 a frame at most.
# Entry: the object, the speed wanted. Exit: nothing.
.section .text.HelicopterEaseRotor, "ax", @progbits
.globl HelicopterEaseRotor
HelicopterEaseRotor:
    sw $a1, 0x4($sp)
    lh $v1, 0x38($a0)
    nop
    subu $v0, $a1, $v1
    sll $t8, $v0, 16
    sra $v0, $t8, 16
    slti $at, $v0, 0x5
    bne $at, $zero, 1f
     slti $at, $v0, -0x4
    li $v0, 0x4
    slti $at, $v0, -0x4
1:
    beq $at, $zero, 2f
     addu $t0, $v1, $v0
    li $v0, -0x4
    addu $t0, $v1, $v0
2:
    jr $ra
     sh $t0, 0x38($a0)

# @routine 8005638C HelicopterEaseClimb
# WHAT IT DOES: Brings the climb closer to the one wanted.
# HOW: By 0x2000 a frame at most.
# Entry: the object, the climb wanted. Exit: nothing.
.section .text.HelicopterEaseClimb, "ax", @progbits
.globl HelicopterEaseClimb
HelicopterEaseClimb:
    lw $v1, 0x24($a0)
    nop
    subu $v0, $a1, $v1
    slti $at, $v0, 0x2001
    bne $at, $zero, 1f
     slti $at, $v0, -0x2000
    li $v0, 0x2000
    slti $at, $v0, -0x2000
1:
    beq $at, $zero, 2f
     addu $t6, $v1, $v0
    li $v0, -0x2000
    addu $t6, $v1, $v0
2:
    jr $ra
     sw $t6, 0x24($a0)

# @routine 800563C4 HelicopterEaseSpeed
# WHAT IT DOES: Brings the speed ahead closer to the one wanted and leans the
#   helicopter to suit.
# HOW: By 0x2000 a frame at most. Moving and not slowing down it leans on, up
#   to 0x800; else it comes back.
# Entry: the object, the speed wanted. Exit: nothing.
.section .text.HelicopterEaseSpeed, "ax", @progbits
.globl HelicopterEaseSpeed
HelicopterEaseSpeed:
    lw $v1, 0x28($a0)
    nop
    subu $v0, $a1, $v1
    slti $at, $v0, 0x2001
    bne $at, $zero, 1f
     slti $at, $v0, -0x2000
    li $v0, 0x2000
    slti $at, $v0, -0x2000
1:
    beq $at, $zero, 2f
     nop
    li $v0, -0x2000
2:
    bltz $v0, 3f
     nop
    beq $v1, $zero, 3f
     nop
    lh $a1, 0x32($a0)
    nop
    slti $at, $a1, 0x800
    beq $at, $zero, 4f
     addiu $t6, $a1, 0x28
    lw $v1, 0x28($a0)
    b 4f
     sh $t6, 0x32($a0)
3:
    lh $a1, 0x32($a0)
    nop
    beq $a1, $zero, 4f
     addiu $t7, $a1, -0x28
    lw $v1, 0x28($a0)
    sh $t7, 0x32($a0)
4:
    addu $t8, $v1, $v0
    jr $ra
     sw $t8, 0x28($a0)

# @routine 80056444 HelicopterEaseTurn
# WHAT IT DOES: Brings the turn closer to the one wanted and banks to suit.
# HOW: By 4 a frame at most; the bank goes an eighth of the way to twice the
#   turn, to the other side.
# Entry: the object, the turn wanted. Exit: nothing.
.section .text.HelicopterEaseTurn, "ax", @progbits
.globl HelicopterEaseTurn
HelicopterEaseTurn:
    sw $a1, 0x4($sp)
    lh $v1, 0x34($a0)
    nop
    subu $v0, $a1, $v1
    sll $t8, $v0, 16
    sra $v0, $t8, 16
    slti $at, $v0, 0x5
    bne $at, $zero, 1f
     slti $at, $v0, -0x4
    li $v0, 0x4
    slti $at, $v0, -0x4
1:
    beq $at, $zero, 2f
     addu $t0, $v1, $v0
    li $v0, -0x4
    addu $t0, $v1, $v0
2:
    sh $t0, 0x34($a0)
    lh $t1, 0x34($a0)
    lh $a1, 0x2E($a0)
    subu $t2, $zero, $t1
    sll $t3, $t2, 1
    subu $t4, $t3, $a1
    sra $t5, $t4, 3
    addu $t6, $a1, $t5
    jr $ra
     sh $t6, 0x2E($a0)

# @routine 800564A8 HelicopterMove
# WHAT IT DOES: Moves the helicopter by its speeds and has it drawn.
# HOW: Turns rotor and heading, climbs, and goes ahead along the heading by its
#   sine and cosine. The pitch follows the lean along a cosine.
# Entry: the object. Exit: nothing.
.section .text.HelicopterMove, "ax", @progbits
.globl HelicopterMove
HelicopterMove:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    lh $t6, 0x36($a0)
    lh $t7, 0x38($a0)
    lh $t9, 0x2C($a0)
    lh $t1, 0x34($a0)
    lw $t3, 0x1C($a0)
    lw $t4, 0x24($a0)
    addu $t8, $t6, $t7
    addu $t2, $t9, $t1
    addu $t5, $t3, $t4
    move $s0, $a0
    sh $t8, 0x36($a0)
    sh $t2, 0x2C($a0)
    sw $t5, 0x1C($a0)
    lh $a0, 0x2C($a0)
    jal Sine
     nop
    sw $v0, 0x24($sp)
    lh $a0, 0x2C($s0)
    jal Cosine
     nop
    sw $v0, 0x20($sp)
    lw $t6, 0x28($s0)
    lw $a3, 0x24($sp)
    subu $a1, $zero, $t6
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    addiu $t0, $s0, 0x18
    lw $t9, 0x0($t0)
    nop
    addu $t5, $v1, $t9
    sw $t5, 0x0($t0)
    lw $t6, 0x28($s0)
    lw $a3, 0x20($sp)
    subu $a1, $zero, $t6
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    addiu $a1, $s0, 0x20
    lw $t9, 0x0($a1)
    nop
    addu $t5, $v1, $t9
    sw $t5, 0x0($a1)
    lh $a0, 0x32($s0)
    nop
    addiu $a0, $a0, 0x400
    sll $t6, $a0, 16
    jal Sine
     sra $a0, $t6, 16
    addiu $t8, $v0, 0x1000
    bgez $t8, 1f
     sra $t9, $t8, 6
    addiu $at, $t8, 0x3F
    sra $t9, $at, 6
1:
    li $t2, 0x80
    subu $t3, $t2, $t9
    lui $a0, %hi(scene_draw_list_5)
    lui $a1, %hi(HelicopterDraw)
    sh $t3, 0x30($s0)
    addiu $a1, $a1, %lo(HelicopterDraw)
    addiu $a0, $a0, %lo(scene_draw_list_5)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800565E8 HelicopterThreeFlyThird
# WHAT IT DOES: Course 3, the last stretch: flies off level in a slow turn, for good.
# HOW: Speeds only.
# Entry: the object. Exit: nothing.
.section .text.HelicopterThreeFlyThird, "ax", @progbits
.globl HelicopterThreeFlyThird
HelicopterThreeFlyThird:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    move $s0, $a0
    jal HelicopterEaseRotor
     li $a1, 0x130
    move $a0, $s0
    jal HelicopterEaseClimb
     move $a1, $zero
    move $a0, $s0
    jal HelicopterEaseSpeed
     lui $a1, 0x10                        # 0x00100000
    move $a0, $s0
    jal HelicopterEaseTurn
     li $a1, 0xA
    jal HelicopterMove
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005663C HelicopterThreeAwaitThird
# WHAT IT DOES: Course 3: holds the helicopter ready for its last flight until the
#   first rider is on lap 2.
# HOW: Sets the place and speeds again each frame; nothing draws it meanwhile.
# Entry: the object. Exit: nothing.
.section .text.HelicopterThreeAwaitThird, "ax", @progbits
.globl HelicopterThreeAwaitThird
HelicopterThreeAwaitThird:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $t6, 0xB51A                      # 0xB51A13A3
    lui $t7, 0xD0E8                      # 0xD0E85B43
    lui $t8, 0x9A64                      # 0x9A645264
    ori $t6, $t6, 0x13A3
    ori $t7, $t7, 0x5B43
    ori $t8, $t8, 0x5264
    li $t9, 0x17A0
    li $t0, 0x130
    lui $t1, 0x10                        # 0x00100000
    sw $t6, 0x18($a0)
    sw $t7, 0x1C($a0)
    sw $t8, 0x20($a0)
    sh $zero, 0x30($a0)
    sh $t9, 0x2C($a0)
    sh $zero, 0x2E($a0)
    sh $t0, 0x38($a0)
    sh $zero, 0x34($a0)
    sw $zero, 0x24($a0)
    sw $t1, 0x28($a0)
    sh $zero, 0x3A($a0)
    lui $t2, %hi(riders+0x508)
    lb $t2, %lo(riders+0x508)($t2)
    li $at, 0x2
    bne $t2, $at, 1f
     lui $a1, %hi(HelicopterThreeFlyThird)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterThreeFlyThird)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800566C0 HelicopterThreeFlySecond
# WHAT IT DOES: Course 3: flies down and a little to the side until its time is up.
# HOW: Then HelicopterThreeAwaitThird takes it away.
# Entry: the object. Exit: nothing.
.section .text.HelicopterThreeFlySecond, "ax", @progbits
.globl HelicopterThreeFlySecond
HelicopterThreeFlySecond:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    move $s0, $a0
    jal HelicopterEaseRotor
     li $a1, 0x130
    move $a0, $s0
    jal HelicopterEaseClimb
     lui $a1, 0xFFFE                      # 0xFFFE0000
    move $a0, $s0
    jal HelicopterEaseSpeed
     lui $a1, 0x10                        # 0x00100000
    move $a0, $s0
    jal HelicopterEaseTurn
     li $a1, -0x3
    jal HelicopterMove
     move $a0, $s0
    lh $t6, 0x3A($s0)
    move $a0, $s0
    addiu $t7, $t6, -0x1
    sh $t7, 0x3A($s0)
    lh $t8, 0x3A($s0)
    lui $a1, %hi(HelicopterThreeAwaitThird)
    bne $t8, $zero, 1f
     lw $ra, 0x1C($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterThreeAwaitThird)
    lw $ra, 0x1C($sp)
1:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005673C HelicopterThreeAwaitSecond
# WHAT IT DOES: Course 3: holds the helicopter ready for its second flight until
#   the first rider is on lap 1.
# HOW: Sets the place and speeds again each frame; nothing draws it meanwhile.
# Entry: the object. Exit: nothing.
.section .text.HelicopterThreeAwaitSecond, "ax", @progbits
.globl HelicopterThreeAwaitSecond
HelicopterThreeAwaitSecond:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $t6, 0x5CA                       # 0x05CA84CF
    lui $t7, 0xD0                        # 0x00D0C976
    lui $t8, 0xFAA3                      # 0xFAA3DA4A
    ori $t6, $t6, 0x84CF
    ori $t7, $t7, 0xC976
    ori $t8, $t8, 0xDA4A
    li $t9, 0x15E0
    li $t0, 0x130
    lui $t1, 0x10                        # 0x00100000
    li $t2, 0x154
    sw $t6, 0x18($a0)
    sw $t7, 0x1C($a0)
    sw $t8, 0x20($a0)
    sh $zero, 0x30($a0)
    sh $t9, 0x2C($a0)
    sh $zero, 0x2E($a0)
    sh $t0, 0x38($a0)
    sh $zero, 0x34($a0)
    sw $zero, 0x24($a0)
    sw $t1, 0x28($a0)
    sh $t2, 0x3A($a0)
    lui $t3, %hi(riders+0x508)
    lb $t3, %lo(riders+0x508)($t3)
    li $at, 0x1
    bne $t3, $at, 1f
     lui $a1, %hi(HelicopterThreeFlySecond)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterThreeFlySecond)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800567C4 HelicopterThreeFlyOn
# WHAT IT DOES: Course 3: flies straight on until its time is up.
# HOW: Then HelicopterThreeAwaitSecond takes it away.
# Entry: the object. Exit: nothing.
.section .text.HelicopterThreeFlyOn, "ax", @progbits
.globl HelicopterThreeFlyOn
HelicopterThreeFlyOn:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    move $s0, $a0
    jal HelicopterEaseRotor
     li $a1, 0x130
    move $a0, $s0
    jal HelicopterEaseClimb
     move $a1, $zero
    move $a0, $s0
    jal HelicopterEaseSpeed
     lui $a1, 0x10                        # 0x00100000
    move $a0, $s0
    jal HelicopterEaseTurn
     move $a1, $zero
    jal HelicopterMove
     move $a0, $s0
    lh $t6, 0x3A($s0)
    move $a0, $s0
    addiu $t7, $t6, -0x1
    sh $t7, 0x3A($s0)
    lh $t8, 0x3A($s0)
    lui $a1, %hi(HelicopterThreeAwaitSecond)
    bne $t8, $zero, 1f
     lw $ra, 0x1C($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterThreeAwaitSecond)
    lw $ra, 0x1C($sp)
1:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80056840 HelicopterThreeFlyTurn
# WHAT IT DOES: Course 3: flies a sharp turn.
# HOW: For 42 frames, then straight on for 150.
# Entry: the object. Exit: nothing.
.section .text.HelicopterThreeFlyTurn, "ax", @progbits
.globl HelicopterThreeFlyTurn
HelicopterThreeFlyTurn:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    move $s0, $a0
    jal HelicopterEaseRotor
     li $a1, 0x130
    move $a0, $s0
    jal HelicopterEaseClimb
     move $a1, $zero
    move $a0, $s0
    jal HelicopterEaseSpeed
     lui $a1, 0x10                        # 0x00100000
    move $a0, $s0
    jal HelicopterEaseTurn
     li $a1, 0x30
    jal HelicopterMove
     move $a0, $s0
    lh $t6, 0x3A($s0)
    li $t9, 0x96
    addiu $t7, $t6, -0x1
    sh $t7, 0x3A($s0)
    lh $t8, 0x3A($s0)
    move $a0, $s0
    bne $t8, $zero, 1f
     lui $a1, %hi(HelicopterThreeFlyOn)
    sh $t9, 0x3A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterThreeFlyOn)
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800568C0 HelicopterThreeTakeOff
# WHAT IT DOES: Course 3: takes off, straight ahead and up.
# HOW: For 106 frames, then the turn. The timer counts before the move.
# Entry: the object. Exit: nothing.
.section .text.HelicopterThreeTakeOff, "ax", @progbits
.globl HelicopterThreeTakeOff
HelicopterThreeTakeOff:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    move $s0, $a0
    jal HelicopterEaseRotor
     li $a1, 0x130
    move $a0, $s0
    jal HelicopterEaseClimb
     lui $a1, 0x2                         # 0x00020000
    move $a0, $s0
    jal HelicopterEaseSpeed
     lui $a1, 0x10                        # 0x00100000
    move $a0, $s0
    jal HelicopterEaseTurn
     move $a1, $zero
    lh $t6, 0x3A($s0)
    move $a0, $s0
    addiu $t7, $t6, -0x1
    jal HelicopterMove
     sh $t7, 0x3A($s0)
    lh $t8, 0x3A($s0)
    li $t9, 0x2A
    bne $t8, $zero, 1f
     move $a0, $s0
    lui $a1, %hi(HelicopterThreeFlyTurn)
    sh $t9, 0x3A($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterThreeFlyTurn)
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80056940 HelicopterThreeStand
# WHAT IT DOES: Course 3: stands with its rotor gathering speed until the first
#   rider comes by.
# HOW: The rider's part of the course, path_piece, is to be 0x35.
# Entry: the object. Exit: nothing.
.section .text.HelicopterThreeStand, "ax", @progbits
.globl HelicopterThreeStand
HelicopterThreeStand:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal HelicopterEaseRotor
     li $a1, 0x130
    lw $a0, 0x18($sp)
    jal HelicopterMove
     nop
    lui $t6, %hi(riders+0x502)
    lh $t6, %lo(riders+0x502)($t6)
    lw $a0, 0x18($sp)
    li $at, 0x35
    bne $t6, $at, 1f
     li $t7, 0x6A
    lui $a1, %hi(HelicopterThreeTakeOff)
    sh $t7, 0x3A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterThreeTakeOff)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80056998 HelicopterThreeInit
# WHAT IT DOES: Course 3: puts the helicopter on the ground, rotor still.
# HOW: Leaves speed as the empty object had it, 0.
# Entry: the object. Exit: nothing.
.section .text.HelicopterThreeInit, "ax", @progbits
.globl HelicopterThreeInit
HelicopterThreeInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $t6, 0xE6C4                      # 0xE6C45F50
    lui $t7, 0xED3C                      # 0xED3C9CFB
    lui $t8, 0xD14C                      # 0xD14CD682
    ori $t6, $t6, 0x5F50
    ori $t7, $t7, 0x9CFB
    ori $t8, $t8, 0xD682
    li $t9, 0x1610
    li $t0, 0x1E
    lui $a1, %hi(HelicopterThreeStand)
    sw $t6, 0x18($a0)
    sw $t7, 0x1C($a0)
    sw $t8, 0x20($a0)
    sh $zero, 0x30($a0)
    sh $t9, 0x2C($a0)
    sh $zero, 0x2E($a0)
    sh $zero, 0x38($a0)
    sh $zero, 0x34($a0)
    sw $zero, 0x24($a0)
    sh $t0, 0x3A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterThreeStand)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80056A04 HelicopterSixFly
# WHAT IT DOES: Course 6, the last stretch: flies off level in a turn, for good.
# HOW: Speeds only.
# Entry: the object. Exit: nothing.
.section .text.HelicopterSixFly, "ax", @progbits
.globl HelicopterSixFly
HelicopterSixFly:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    move $s0, $a0
    jal HelicopterEaseRotor
     li $a1, 0x130
    move $a0, $s0
    jal HelicopterEaseClimb
     move $a1, $zero
    move $a0, $s0
    jal HelicopterEaseSpeed
     lui $a1, 0x10                        # 0x00100000
    move $a0, $s0
    jal HelicopterEaseTurn
     li $a1, 0x18
    jal HelicopterMove
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80056A58 HelicopterSixPlaceInAir
# WHAT IT DOES: Course 6: puts the helicopter in the air for its last flight.
# HOW: Rotor from rest, full speed ahead at once.
# Entry: the object. Exit: nothing.
.section .text.HelicopterSixPlaceInAir, "ax", @progbits
.globl HelicopterSixPlaceInAir
HelicopterSixPlaceInAir:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $t6, 0xF049                      # 0xF049BD62
    lui $t7, 0xF0E8                      # 0xF0E87871
    lui $t8, 0xDA07                      # 0xDA07DE30
    ori $t6, $t6, 0xBD62
    ori $t7, $t7, 0x7871
    ori $t8, $t8, 0xDE30
    li $t9, 0x1070
    lui $t0, 0x10                        # 0x00100000
    li $t1, 0x1E
    lui $a1, %hi(HelicopterSixFly)
    sw $t6, 0x18($a0)
    sw $t7, 0x1C($a0)
    sw $t8, 0x20($a0)
    sh $zero, 0x30($a0)
    sh $t9, 0x2C($a0)
    sh $zero, 0x2E($a0)
    sh $zero, 0x38($a0)
    sh $zero, 0x34($a0)
    sw $zero, 0x24($a0)
    sw $t0, 0x28($a0)
    sh $t1, 0x3A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterSixFly)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80056ACC HelicopterSixStandFast
# WHAT IT DOES: Course 6: stands with its rotor gathering speed until the first
#   rider is on lap 2.
# HOW: Then HelicopterSixPlaceInAir takes it to where it flies.
# Entry: the object. Exit: nothing.
.section .text.HelicopterSixStandFast, "ax", @progbits
.globl HelicopterSixStandFast
HelicopterSixStandFast:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal HelicopterEaseRotor
     li $a1, 0x130
    lw $a0, 0x18($sp)
    jal HelicopterMove
     nop
    lui $t6, %hi(riders+0x508)
    lb $t6, %lo(riders+0x508)($t6)
    li $at, 0x2
    bne $t6, $at, 1f
     lui $a1, %hi(HelicopterSixPlaceInAir)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterSixPlaceInAir)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80056B1C HelicopterSixPlaceAgain
# WHAT IT DOES: Course 6: puts the helicopter back on the ground, rotor still.
# HOW: As HelicopterSixInit did, a little higher.
# Entry: the object. Exit: nothing.
.section .text.HelicopterSixPlaceAgain, "ax", @progbits
.globl HelicopterSixPlaceAgain
HelicopterSixPlaceAgain:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $t6, 0xAB4F                      # 0xAB4FC576
    lui $t7, 0xE13F                      # 0xE13FBC73
    lui $t8, 0xD2B2                      # 0xD2B26423
    ori $t6, $t6, 0xC576
    ori $t7, $t7, 0xBC73
    ori $t8, $t8, 0x6423
    li $t9, 0xDF0
    li $t0, 0x1E
    lui $a1, %hi(HelicopterSixStandFast)
    sw $t6, 0x18($a0)
    sw $t7, 0x1C($a0)
    sw $t8, 0x20($a0)
    sh $zero, 0x30($a0)
    sh $t9, 0x2C($a0)
    sh $zero, 0x2E($a0)
    sh $zero, 0x38($a0)
    sh $zero, 0x34($a0)
    sw $zero, 0x24($a0)
    sh $t0, 0x3A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterSixStandFast)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80056B88 HelicopterSixStandSlow
# WHAT IT DOES: Course 6: stands with its rotor turning slowly until the first
#   rider is on lap 1.
# HOW: Then HelicopterSixPlaceAgain.
# Entry: the object. Exit: nothing.
.section .text.HelicopterSixStandSlow, "ax", @progbits
.globl HelicopterSixStandSlow
HelicopterSixStandSlow:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal HelicopterEaseRotor
     li $a1, 0x30
    lw $a0, 0x18($sp)
    jal HelicopterMove
     nop
    lui $t6, %hi(riders+0x508)
    lb $t6, %lo(riders+0x508)($t6)
    li $at, 0x1
    bne $t6, $at, 1f
     lui $a1, %hi(HelicopterSixPlaceAgain)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterSixPlaceAgain)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80056BD8 HelicopterSixInit
# WHAT IT DOES: Course 6: puts the helicopter on the ground, rotor still.
# HOW: Leaves speed as the empty object had it, 0.
# Entry: the object. Exit: nothing.
.section .text.HelicopterSixInit, "ax", @progbits
.globl HelicopterSixInit
HelicopterSixInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $t6, 0xAB4F                      # 0xAB4FC576
    lui $t7, 0xE0CE                      # 0xE0CEDC73
    lui $t8, 0xD2B2                      # 0xD2B26423
    ori $t6, $t6, 0xC576
    ori $t7, $t7, 0xDC73
    ori $t8, $t8, 0x6423
    li $t9, 0xDF0
    li $t0, 0x1E
    lui $a1, %hi(HelicopterSixStandSlow)
    sw $t6, 0x18($a0)
    sw $t7, 0x1C($a0)
    sw $t8, 0x20($a0)
    sh $zero, 0x30($a0)
    sh $t9, 0x2C($a0)
    sh $zero, 0x2E($a0)
    sh $zero, 0x38($a0)
    sh $zero, 0x34($a0)
    sw $zero, 0x24($a0)
    sh $t0, 0x3A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterSixStandSlow)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80056C44 HelicopterInit
# WHAT IT DOES: Starts the helicopter of courses 3 and 6.
# HOW: On another course nothing follows and the object idles.
# Entry: the object. Exit: nothing.
.section .text.HelicopterInit, "ax", @progbits
.globl HelicopterInit
HelicopterInit:
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    addiu $sp, $sp, -0x18
    li $at, 0x3
    sw $ra, 0x14($sp)
    bne $v0, $at, 1f
     sw $a0, 0x18($sp)
    lui $a1, %hi(HelicopterThreeInit)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterThreeInit)
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    nop
1:
    li $at, 0x6
    bne $v0, $at, 2f
     lui $a1, %hi(HelicopterSixInit)
    lw $a0, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HelicopterSixInit)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
