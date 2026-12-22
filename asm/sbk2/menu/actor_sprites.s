# The actors that are pictures instead of models: one that drops small
# pictures, the butterfly and the flame of a bomb.

.set noreorder
.set noat
.set nomacro

# @routine 800061D0 ActorDropStart
# WHAT IT DOES: Starts a small picture that falls from an actor. Nothing is known to reach it.
# HOW: Picks a spot of 8 units around the point its maker set, and one of three colourings.
# Entry: the task. Exit: nothing.
.section .text.ActorDropStart, "ax", @progbits
.globl ActorDropStart
ActorDropStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addiu $s0, $s1, 0x4
    addu $a0, $s0, $zero
    sw $ra, 0x18($sp)
    jal SpriteOpen
     li $a1, 0x2
    addu $a0, $s0, $zero
    lui $a1, 0x1                         # 0x00010000
    li $a2, 0x1
    jal SpritePlay
     li $a3, -0x1
    jal RandomNext
     nop
    andi $s0, $v0, 0xFF
    jal RandomNext
     sll $s0, $s0, 11
    lui $v1, 0xFFFC                      # 0xFFFC0000
    addu $s0, $s0, $v1
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 11
    addu $v0, $v0, $v1
    sw $s0, 0x5C($s1)
    sw $zero, 0x60($s1)
    jal RandomNext
     sw $v0, 0x64($s1)
    andi $v0, $v0, 0xFF
    lui $v1, 0xAAAA                      # 0xAAAAAAAB
    ori $v1, $v1, 0xAAAB
    multu $v0, $v1
    lui $a0, %hi(ActorDropEnd)
    addiu $a0, $a0, %lo(ActorDropEnd)
    mfhi $t0
    srl $a1, $t0, 1
    sll $v1, $a1, 1
    addu $v1, $v1, $a1
    subu $v0, $v0, $v1
    andi $v0, $v0, 0xFF
    addiu $v0, $v0, 0x2
    jal TaskSetEnd
     sh $v0, 0x6A($s1)
    lui $a0, %hi(ActorDropUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ActorDropUpdate)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000629C ActorDropUpdate
# WHAT IT DOES: Lets such a picture fall and draws it, until its time is over or its actor ends.
# HOW: Falls by 1.28 units a frame.
# Entry: the task. Exit: nothing.
.section .text.ActorDropUpdate, "ax", @progbits
.globl ActorDropUpdate
ActorDropUpdate:
    addiu $sp, $sp, -0x48
    sw $s0, 0x38($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s1, 0x3C($sp)
    lw $v0, 0x0($s0)
    lb $v1, 0x3C($v0)
    li $v0, 0x1
    beq $v1, $v0, 1f
     nop
    lh $v0, 0x68($s0)
    bgez $v0, 2f
     addu $v1, $v0, $zero
1:
    jal TaskEnd
     nop
    j 4f
     nop
2:
    addiu $v0, $v1, -0x1
    addiu $s1, $s0, 0x4
    addu $a0, $s1, $zero
    lui $a1, 0x1                         # 0x00010000
    jal SpriteAdvance
     sh $v0, 0x68($s0)
    lw $v1, 0x0($s0)
    lb $v0, 0x88($v1)
    beq $v0, $zero, 3f
     nop
    lb $v0, 0x3F($v1)
    beq $v0, $zero, 3f
     lui $a0, 0x1                         # 0x00010000
    lw $v0, 0x10($v1)
    lw $t1, 0x50($s0)
    lw $a2, 0x5C($s0)
    lw $t0, 0x54($s0)
    lw $v1, 0x64($s0)
    lw $a3, 0x60($s0)
    lhu $a1, 0x16($v0)
    lw $v0, 0x58($s0)
    ori $a0, $a0, 0x8000
    sw $a0, 0x14($sp)
    sw $a0, 0x18($sp)
    addu $a0, $s1, $zero
    sw $zero, 0x1C($sp)
    sw $zero, 0x20($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x10($sp)
    li $v0, 0xFF
    sw $v0, 0x24($sp)
    lh $v0, 0x6A($s0)
    addu $a2, $t1, $a2
    addu $a3, $t0, $a3
    jal SpriteDrawTinted
     sw $v0, 0x28($sp)
3:
    lw $v0, 0x60($s0)
    lui $v1, 0xFFFE                      # 0xFFFEB852
    ori $v1, $v1, 0xB852
    addu $v0, $v0, $v1
    sw $v0, 0x60($s0)
4:
    lw $ra, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80006398 ActorDropEnd
# WHAT IT DOES: Gives such a picture's memory back.
# HOW: Hands the sprite on.
# Entry: the task. Exit: nothing.
.section .text.ActorDropEnd, "ax", @progbits
.globl ActorDropEnd
ActorDropEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x4
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800063B4 ButterflyStart
# WHAT IT DOES: Starts the butterfly's own task.
# HOW: Loads its sprite; it starts at its actor and stands still.
# Entry: the task. Exit: nothing.
.section .text.ButterflyStart, "ax", @progbits
.globl ButterflyStart
ButterflyStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addiu $s1, $s0, 0x4
    addu $a0, $s1, $zero
    sw $ra, 0x18($sp)
    jal SpriteOpen
     li $a1, 0x2
    addu $a0, $s1, $zero
    lui $a1, 0x1                         # 0x00010000
    addu $a2, $zero, $zero
    jal SpritePlay
     li $a3, -0x1
    lui $a0, %hi(ButterflyEnd)
    addiu $a0, $a0, %lo(ButterflyEnd)
    lui $v0, 0x1                         # 0x00010000
    sw $v0, 0x50($s0)
    sw $zero, 0x5C($s0)
    sw $zero, 0x58($s0)
    sw $zero, 0x54($s0)
    sw $zero, 0x74($s0)
    sw $zero, 0x70($s0)
    sw $zero, 0x6C($s0)
    sw $zero, 0x80($s0)
    sw $zero, 0x7C($s0)
    sw $zero, 0x78($s0)
    sh $zero, 0x88($s0)
    sh $zero, 0x86($s0)
    sh $zero, 0x84($s0)
    sh $zero, 0x8A($s0)
    jal TaskSetEnd
     sb $zero, 0x8C($s0)
    lui $a0, %hi(ButterflyUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ButterflyUpdate)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80006458 ButterflyUpdate
# WHAT IT DOES: Lets the butterfly flutter around its actor and draws it, until the actor ends.
# HOW: Every 4 to 35 frames each axis takes a new goal within 6.4 units and the speed that leads there; the real speed follows that one by a quarter each frame, and the place stands still in the frame the goal changes. Signal 1 turns it to the other side, 2 and 3 choose its colours.
# Entry: the task. Exit: nothing.
.section .text.ButterflyUpdate, "ax", @progbits
.globl ButterflyUpdate
ButterflyUpdate:
    addiu $sp, $sp, -0x50
    sw $s1, 0x3C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x4C($sp)
    sw $s4, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s2, 0x40($sp)
    sw $s0, 0x38($sp)
    li $a1, 0x1
    li $v0, -0x1
    sb $a1, 0x30($sp)
    sb $v0, 0x31($sp)
    lw $v1, 0x0($s1)
    lb $v0, 0x3C($v1)
    li $a0, 0x1
    bne $v0, $a0, 1f
     nop
    jal TaskEnd
     nop
    j 24f
     nop
1:
    lb $v1, 0x3D($v1)
    beq $v1, $a0, 2f
     slti $v0, $v1, 0x2
    bnel $v0, $zero, 5f
     sb $zero, 0x8C($s1)
    li $v0, 0x2
    beq $v1, $v0, 3f
     li $v0, 0x3
    beq $v1, $v0, 4f
     li $v0, 0x1
    j 5f
     sb $zero, 0x8C($s1)
2:
    j 5f
     sb $a1, 0x8C($s1)
3:
    j 5f
     sh $zero, 0x8A($s1)
4:
    sh $v0, 0x8A($s1)
5:
    lh $v0, 0x84($s1)
    bgez $v0, 8f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x4
    jal RandomNext
     sh $v0, 0x84($s1)
    jal RandomNext
     addu $s0, $v0, $zero
    lui $v1, 0xA000                      # 0xA0000A01
    ori $v1, $v1, 0xA01
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 16
    mult $v0, $v1
    andi $s0, $s0, 0x1
    addiu $v1, $sp, 0x30
    addu $v1, $v1, $s0
    lb $a2, 0x0($v1)
    sra $v1, $v0, 31
    mfhi $t3
    addu $a0, $t3, $v0
    sra $a0, $a0, 18
    subu $a0, $a0, $v1
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $a1, $v1, 4
    addu $v1, $v1, $a1
    sll $v1, $v1, 2
    addu $v1, $v1, $a0
    sll $a0, $v1, 10
    subu $a0, $a0, $v1
    sll $a0, $a0, 1
    subu $v0, $v0, $a0
    mult $a2, $v0
    mflo $a2
    lw $v0, 0x54($s1)
    lh $v1, 0x84($s1)
    subu $v0, $a2, $v0
    div $zero, $v0, $v1
    bne $v1, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $v1, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 7f
     nop
    break 6
7:
    mflo $v0
    sw $a2, 0x60($s1)
    nop
    j 9f
     sw $v0, 0x78($s1)
8:
    lw $v0, 0x54($s1)
    lw $v1, 0x6C($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x54($s1)
9:
    lh $v0, 0x86($s1)
    bgez $v0, 12f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x4
    jal RandomNext
     sh $v0, 0x86($s1)
    jal RandomNext
     addu $s0, $v0, $zero
    lui $v1, 0xA000                      # 0xA0000A01
    ori $v1, $v1, 0xA01
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 16
    mult $v0, $v1
    andi $s0, $s0, 0x1
    addiu $v1, $sp, 0x30
    addu $v1, $v1, $s0
    lb $a2, 0x0($v1)
    sra $v1, $v0, 31
    mfhi $t3
    addu $a0, $t3, $v0
    sra $a0, $a0, 18
    subu $a0, $a0, $v1
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $a1, $v1, 4
    addu $v1, $v1, $a1
    sll $v1, $v1, 2
    addu $v1, $v1, $a0
    sll $a0, $v1, 10
    subu $a0, $a0, $v1
    sll $a0, $a0, 1
    subu $v0, $v0, $a0
    mult $a2, $v0
    mflo $a2
    lw $v0, 0x58($s1)
    lh $v1, 0x86($s1)
    subu $v0, $a2, $v0
    div $zero, $v0, $v1
    bne $v1, $zero, 10f
     nop
    break 7
10:
    li $at, -0x1
    bne $v1, $at, 11f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 11f
     nop
    break 6
11:
    mflo $v0
    sw $a2, 0x64($s1)
    nop
    j 13f
     sw $v0, 0x7C($s1)
12:
    lw $v0, 0x58($s1)
    lw $v1, 0x70($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x58($s1)
13:
    lh $v0, 0x88($s1)
    bgez $v0, 16f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x4
    jal RandomNext
     sh $v0, 0x88($s1)
    jal RandomNext
     addu $s0, $v0, $zero
    lui $v1, 0xA000                      # 0xA0000A01
    ori $v1, $v1, 0xA01
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 16
    mult $v0, $v1
    andi $s0, $s0, 0x1
    addiu $v1, $sp, 0x30
    addu $v1, $v1, $s0
    lb $a2, 0x0($v1)
    sra $v1, $v0, 31
    mfhi $t3
    addu $a0, $t3, $v0
    sra $a0, $a0, 18
    subu $a0, $a0, $v1
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $a1, $v1, 4
    addu $v1, $v1, $a1
    sll $v1, $v1, 2
    addu $v1, $v1, $a0
    sll $a0, $v1, 10
    subu $a0, $a0, $v1
    sll $a0, $a0, 1
    subu $v0, $v0, $a0
    mult $a2, $v0
    mflo $a2
    lw $v0, 0x5C($s1)
    lh $v1, 0x88($s1)
    subu $v0, $a2, $v0
    div $zero, $v0, $v1
    bne $v1, $zero, 14f
     nop
    break 7
14:
    li $at, -0x1
    bne $v1, $at, 15f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 15f
     nop
    break 6
15:
    mflo $v0
    sw $a2, 0x68($s1)
    nop
    j 17f
     sw $v0, 0x80($s1)
16:
    lw $v0, 0x5C($s1)
    lw $v1, 0x74($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x5C($s1)
17:
    lw $v0, 0x78($s1)
    lw $t0, 0x6C($s1)
    subu $a0, $v0, $t0
    bltzl $a0, 18f
     addiu $a0, $a0, 0x3
18:
    lw $v1, 0x7C($s1)
    lw $v0, 0x70($s1)
    subu $a1, $v1, $v0
    bgez $a1, 19f
     sra $a3, $a0, 2
    addiu $a1, $a1, 0x3
19:
    lw $v1, 0x80($s1)
    lw $v0, 0x74($s1)
    subu $a2, $v1, $v0
    bgez $a2, 20f
     sra $a1, $a1, 2
    addiu $a2, $a2, 0x3
20:
    lw $v0, 0x70($s1)
    lw $a0, 0x74($s1)
    addu $v1, $t0, $a3
    sw $v1, 0x6C($s1)
    sra $v1, $a2, 2
    addu $v0, $v0, $a1
    addu $a0, $a0, $v1
    sw $v0, 0x70($s1)
    bne $a3, $zero, 21f
     sw $a0, 0x74($s1)
    lw $v0, 0x78($s1)
    sw $v0, 0x6C($s1)
21:
    bne $a1, $zero, 22f
     nop
    lw $v0, 0x7C($s1)
    sw $v0, 0x70($s1)
22:
    bne $v1, $zero, 23f
     nop
    lw $v0, 0x80($s1)
    sw $v0, 0x74($s1)
23:
    lhu $a2, 0x84($s1)
    addiu $s4, $s1, 0x4
    addu $a0, $s4, $zero
    lui $a1, 0x1                         # 0x00010000
    lhu $v0, 0x86($s1)
    lhu $v1, 0x88($s1)
    lw $a3, 0x0($s1)
    lw $t0, 0x54($s1)
    addiu $a2, $a2, -0x1
    addiu $v0, $v0, -0x1
    addiu $v1, $v1, -0x1
    sh $a2, 0x84($s1)
    sh $v0, 0x86($s1)
    sh $v1, 0x88($s1)
    lw $t2, 0x2C($a3)
    lw $t1, 0x30($a3)
    lw $v1, 0x58($s1)
    lw $a2, 0x34($a3)
    lw $v0, 0x5C($s1)
    addu $s2, $t2, $t0
    addu $s3, $t1, $v1
    jal SpriteAdvance
     addu $s0, $a2, $v0
    lw $v1, 0x0($s1)
    lb $v0, 0x88($v1)
    beq $v0, $zero, 24f
     nop
    lb $v0, 0x3F($v1)
    beq $v0, $zero, 24f
     addu $a0, $s4, $zero
    lw $v0, 0x10($v1)
    lhu $a1, 0x16($v0)
    sw $s0, 0x10($sp)
    lw $v0, 0x50($s1)
    sw $v0, 0x14($sp)
    lw $v0, 0x50($s1)
    sw $zero, 0x1C($sp)
    sw $v0, 0x18($sp)
    lbu $v1, 0x8C($s1)
    li $v0, 0xFF
    sw $v0, 0x24($sp)
    sw $v1, 0x20($sp)
    lh $v0, 0x8A($s1)
    addu $a2, $s2, $zero
    addu $a3, $s3, $zero
    jal SpriteDrawTinted
     sw $v0, 0x28($sp)
24:
    lw $ra, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80006924 ButterflyEnd
# WHAT IT DOES: Gives the butterfly's memory back.
# HOW: Hands the sprite on.
# Entry: the task. Exit: nothing.
.section .text.ButterflyEnd, "ax", @progbits
.globl ButterflyEnd
ButterflyEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x4
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80006940 BombFlameStart
# WHAT IT DOES: Starts the flame of a bomb.
# HOW: The second kind of bomb has a sprite of its own.
# Entry: the task. Exit: nothing.
.section .text.BombFlameStart, "ax", @progbits
.globl BombFlameStart
BombFlameStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x0($s0)
    lh $v1, 0xC($v0)
    li $v0, 0x4F
    bne $v1, $v0, 1f
     addiu $a0, $s0, 0x4
    j 2f
     li $a1, 0x6
1:
    li $a1, 0x3
2:
    jal SpriteOpen
     nop
    addiu $a0, $s0, 0x4
    lui $a1, 0x1                         # 0x00010000
    addu $a2, $zero, $zero
    jal SpritePlay
     li $a3, -0x1
    lui $a0, %hi(BombFlameEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(BombFlameEnd)
    lui $a0, %hi(BombFlameUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BombFlameUpdate)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800069B4 BombFlameUpdate
# WHAT IT DOES: Plays a bomb's flame and draws it at its actor, until the actor ends.
# HOW: Has the two signs of ButterflyUpdate on its stack without using them.
# Entry: the task. Exit: nothing.
.section .text.BombFlameUpdate, "ax", @progbits
.globl BombFlameUpdate
BombFlameUpdate:
    addiu $sp, $sp, -0x48
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    li $v0, 0x1
    sb $v0, 0x28($sp)
    li $v0, -0x1
    sb $v0, 0x29($sp)
    lw $a2, 0x0($s0)
    lb $v1, 0x3C($a2)
    li $v0, 0x1
    bne $v1, $v0, 1f
     addiu $s1, $s0, 0x4
    jal TaskEnd
     nop
    j 2f
     nop
1:
    addu $a0, $s1, $zero
    lw $s3, 0x2C($a2)
    lw $s4, 0x30($a2)
    lw $s2, 0x34($a2)
    jal SpriteAdvance
     lui $a1, 0x1                         # 0x00010000
    lw $a0, 0x0($s0)
    lb $v0, 0x88($a0)
    beq $v0, $zero, 2f
     nop
    lb $v0, 0x3F($a0)
    beq $v0, $zero, 2f
     addu $a2, $s3, $zero
    lw $v0, 0x10($a0)
    addu $a0, $s1, $zero
    lhu $a1, 0x16($v0)
    addu $a3, $s4, $zero
    lui $v0, 0x1                         # 0x00010000
    sw $s2, 0x10($sp)
    sw $v0, 0x14($sp)
    sw $v0, 0x18($sp)
    sw $zero, 0x1C($sp)
    jal SpriteDraw
     sw $zero, 0x20($sp)
2:
    lw $ra, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80006A88 BombFlameEnd
# WHAT IT DOES: Gives the flame's memory back.
# HOW: Hands the sprite on.
# Entry: the task. Exit: nothing.
.section .text.BombFlameEnd, "ax", @progbits
.globl BombFlameEnd
BombFlameEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x4
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
