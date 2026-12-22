# What a rider's body does in a frame: the move it plays, the models it wears and
# the way the stick points, turned into numbers the states can use.

.set noreorder
.set noat
.set nomacro

# @routine 8005D03C RiderSpeedLimit
# WHAT IT DOES: Keeps a rider's speed from going over his top speed.
# HOW: Takes the length of the speed; when it is over, all three parts are cut down alike.
# Entry: the rider. Exit: his speed, in speed_x, speed_y and speed_z.
.section .text.RiderSpeedLimit, "ax", @progbits
.globl RiderSpeedLimit
RiderSpeedLimit:
    addiu $sp, $sp, -0x38
    sw $s2, 0x30($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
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
    sw $t0, 0x20($sp)
    sw $t1, 0x24($sp)
    addu $t1, $a3, $a1
    sltu $v0, $t1, $a1
    addu $t0, $a2, $a0
    addu $t0, $t0, $v0
    addu $a0, $t0, $zero
    addu $a1, $t1, $zero
    lw $t0, 0x20($sp)
    lw $t1, 0x24($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    lw $a0, 0xAA4($s2)
    addu $v1, $v0, $zero
    slt $v0, $a0, $v1
    beq $v0, $zero, 1f
     addu $s1, $v1, $zero
    lw $v0, 0x44C($s2)
    mult $v0, $a0
    sra $s0, $v1, 31
    addu $a2, $s0, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    lw $a1, 0x450($s2)
    lw $a0, 0xAA4($s2)
    mult $a1, $a0
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $v1, 0x44C($s2)
    lw $a1, 0x454($s2)
    lw $a0, 0xAA4($s2)
    mult $a1, $a0
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $v1, 0x450($s2)
    sw $v1, 0x454($s2)
1:
    lw $ra, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8005D180 RiderMoveRepeat
# WHAT IT DOES: Plays a rider's move one frame on, over and over.
# HOW: When the rider has turned round, the move starts again on the other side. A new move starts all his bones.
#   Then each bone goes one frame on.
# Entry: the rider, the move. Exit: 1 in the last frame of the move.
.section .text.RiderMoveRepeat, "ax", @progbits
.globl RiderMoveRepeat
RiderMoveRepeat:
    addiu $sp, $sp, -0x40
    sw $s1, 0x2C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s0, 0x28($sp)
    lw $v1, 0xB84($s1)
    addu $s3, $zero, $zero
    andi $v0, $v1, 0x2
    beq $v0, $zero, 1f
     addu $a2, $a1, $zero
    andi $v0, $v1, 0x4
    bne $v0, $zero, 3f
     ori $v1, $zero, 0xFFFF
    lw $v0, 0xB84($s1)
    sh $v1, 0xA8C($s1)
    j 2f
     ori $v0, $v0, 0x4
1:
    andi $v0, $v1, 0x4
    beq $v0, $zero, 3f
     ori $v1, $zero, 0xFFFF
    lw $v0, 0xB84($s1)
    sh $v1, 0xA8C($s1)
    li $v1, -0x5
    and $v0, $v0, $v1
2:
    sw $v0, 0xB84($s1)
3:
    lhu $v1, 0xA8C($s1)
    sll $v0, $a2, 16
    sra $a1, $v0, 16
    beq $v1, $a1, 5f
     nop
    lw $a0, 0x0($s1)
    addu $s0, $zero, $zero
    jal MotionBoneCount
     sh $a2, 0xA8C($s1)
    sb $v0, 0xBB7($s1)
    andi $v0, $v0, 0xFF
    blez $v0, 5f
     nop
    li $s2, 0x488
4:
    lw $a0, 0x0($s1)
    lh $a1, 0xA8C($s1)
    sll $a2, $s0, 16
    sra $a2, $a2, 16
    jal BoneMotionStart
     addu $a3, $s1, $s2
    lbu $v0, 0xBB7($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 4b
     addiu $s2, $s2, 0x48
5:
    lw $v0, 0xB84($s1)
    andi $v0, $v0, 0x4
    beq $v0, $zero, 7f
     nop
    lbu $v0, 0xBB7($s1)
    blez $v0, 9f
     addu $s0, $zero, $zero
    li $s2, 0x488
6:
    lw $a0, 0x0($s1)
    lh $a1, 0xA8C($s1)
    sll $a2, $s0, 16
    sra $a2, $a2, 16
    addu $a3, $s1, $s2
    jal BoneStepRepeatMirrored
     addiu $s2, $s2, 0x48
    lbu $v1, 0xBB7($s1)
    addiu $s0, $s0, 0x1
    slt $v1, $s0, $v1
    bne $v1, $zero, 6b
     or $s3, $s3, $v0
    j 10f
     addu $v0, $s3, $zero
7:
    lbu $v0, 0xBB7($s1)
    blez $v0, 9f
     addu $s0, $zero, $zero
    li $s2, 0x488
8:
    lw $a0, 0x0($s1)
    lh $a1, 0xA8C($s1)
    sll $a2, $s0, 16
    sra $a2, $a2, 16
    addu $a3, $s1, $s2
    jal BoneStepRepeat
     addiu $s2, $s2, 0x48
    lbu $v1, 0xBB7($s1)
    addiu $s0, $s0, 0x1
    slt $v1, $s0, $v1
    bne $v1, $zero, 8b
     or $s3, $s3, $v0
9:
    addu $v0, $s3, $zero
10:
    lw $ra, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8005D308 RiderMoveOnce
# WHAT IT DOES: Plays a rider's move one frame on, once through.
# HOW: When the rider has turned round, the move starts again on the other side. A new move starts all his bones.
#   Then each bone goes one frame on. Only the last bone is asked whether the move is over.
# Entry: the rider, the move. Exit: 1 when the move is over.
.section .text.RiderMoveOnce, "ax", @progbits
.globl RiderMoveOnce
RiderMoveOnce:
    addiu $sp, $sp, -0x40
    sw $s1, 0x2C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s0, 0x28($sp)
    lw $v1, 0xB84($s1)
    andi $v0, $v1, 0x2
    beq $v0, $zero, 1f
     addu $a2, $a1, $zero
    andi $v0, $v1, 0x4
    bne $v0, $zero, 3f
     ori $v1, $zero, 0xFFFF
    lw $v0, 0xB84($s1)
    sh $v1, 0xA8C($s1)
    j 2f
     ori $v0, $v0, 0x4
1:
    andi $v0, $v1, 0x4
    beq $v0, $zero, 3f
     ori $v1, $zero, 0xFFFF
    lw $v0, 0xB84($s1)
    sh $v1, 0xA8C($s1)
    li $v1, -0x5
    and $v0, $v0, $v1
2:
    sw $v0, 0xB84($s1)
3:
    lhu $v1, 0xA8C($s1)
    sll $v0, $a2, 16
    sra $a1, $v0, 16
    beq $v1, $a1, 5f
     nop
    lw $a0, 0x0($s1)
    addu $s0, $zero, $zero
    jal MotionBoneCount
     sh $a2, 0xA8C($s1)
    sb $v0, 0xBB7($s1)
    andi $v0, $v0, 0xFF
    blez $v0, 5f
     nop
    li $s2, 0x488
4:
    lw $a0, 0x0($s1)
    lh $a1, 0xA8C($s1)
    sll $a2, $s0, 16
    sra $a2, $a2, 16
    jal BoneMotionStart
     addu $a3, $s1, $s2
    lbu $v0, 0xBB7($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 4b
     addiu $s2, $s2, 0x48
5:
    lw $v0, 0xB84($s1)
    andi $v0, $v0, 0x4
    beq $v0, $zero, 7f
     nop
    lbu $v0, 0xBB7($s1)
    blez $v0, 9f
     addu $s0, $zero, $zero
    li $s2, 0x488
6:
    lw $a0, 0x0($s1)
    lh $a1, 0xA8C($s1)
    sll $a2, $s0, 16
    sra $a2, $a2, 16
    addu $a3, $s1, $s2
    jal BoneStepOnceMirrored
     addiu $s2, $s2, 0x48
    lbu $v1, 0xBB7($s1)
    addiu $s0, $s0, 0x1
    slt $v1, $s0, $v1
    bne $v1, $zero, 6b
     addu $s3, $v0, $zero
    j 10f
     addu $v0, $s3, $zero
7:
    lbu $v0, 0xBB7($s1)
    blez $v0, 9f
     addu $s0, $zero, $zero
    li $s2, 0x488
8:
    lw $a0, 0x0($s1)
    lh $a1, 0xA8C($s1)
    sll $a2, $s0, 16
    sra $a2, $a2, 16
    addu $a3, $s1, $s2
    jal BoneStepOnce
     addiu $s2, $s2, 0x48
    lbu $v1, 0xBB7($s1)
    addiu $s0, $s0, 0x1
    slt $v1, $s0, $v1
    bne $v1, $zero, 8b
     addu $s3, $v0, $zero
9:
    addu $v0, $s3, $zero
10:
    lw $ra, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8005D48C RiderMovePart
# WHAT IT DOES: Puts a rider part of the way into a move, such as a lean that follows the stick.
# HOW: When the rider has turned round, the move starts again on the other side. A new move starts all his bones.
#   Then each bone is put that far on.
# Entry: the rider, the move, the part, in 512ths. Exit: his bones.
.section .text.RiderMovePart, "ax", @progbits
.globl RiderMovePart
RiderMovePart:
    addiu $sp, $sp, -0x48
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s0, 0x30($sp)
    lw $v1, 0xB84($s1)
    addu $a3, $a1, $zero
    andi $v0, $v1, 0x2
    beq $v0, $zero, 1f
     addu $s3, $a2, $zero
    andi $v0, $v1, 0x4
    bne $v0, $zero, 3f
     ori $v1, $zero, 0xFFFF
    lw $v0, 0xB84($s1)
    sh $v1, 0xA8C($s1)
    j 2f
     ori $v0, $v0, 0x4
1:
    andi $v0, $v1, 0x4
    beq $v0, $zero, 3f
     ori $v1, $zero, 0xFFFF
    lw $v0, 0xB84($s1)
    sh $v1, 0xA8C($s1)
    li $v1, -0x5
    and $v0, $v0, $v1
2:
    sw $v0, 0xB84($s1)
3:
    lhu $v1, 0xA8C($s1)
    sll $v0, $a3, 16
    sra $a1, $v0, 16
    beq $v1, $a1, 5f
     nop
    lw $a0, 0x0($s1)
    addu $s0, $zero, $zero
    jal MotionBoneCount
     sh $a3, 0xA8C($s1)
    sb $v0, 0xBB7($s1)
    andi $v0, $v0, 0xFF
    blez $v0, 5f
     nop
    li $s2, 0x488
4:
    lw $a0, 0x0($s1)
    lh $a1, 0xA8C($s1)
    sll $a2, $s0, 16
    sra $a2, $a2, 16
    jal BoneMotionStart
     addu $a3, $s1, $s2
    lbu $v0, 0xBB7($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 4b
     addiu $s2, $s2, 0x48
5:
    lw $v0, 0xB84($s1)
    andi $v0, $v0, 0x4
    beq $v0, $zero, 7f
     nop
    lbu $v0, 0xBB7($s1)
    blez $v0, 9f
     addu $s0, $zero, $zero
    andi $s3, $s3, 0xFFFF
    li $s2, 0x488
6:
    lh $a1, 0xA8C($s1)
    sw $s3, 0x10($sp)
    lw $a0, 0x0($s1)
    sll $a2, $s0, 16
    sra $a2, $a2, 16
    jal BonePartMirrored
     addu $a3, $s1, $s2
    lbu $v0, 0xBB7($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 6b
     addiu $s2, $s2, 0x48
    j 9f
     nop
7:
    lbu $v0, 0xBB7($s1)
    blez $v0, 9f
     addu $s0, $zero, $zero
    sll $v0, $s3, 16
    sra $s3, $v0, 16
    li $s2, 0x488
8:
    lh $a1, 0xA8C($s1)
    sw $s3, 0x10($sp)
    lw $a0, 0x0($s1)
    sll $a2, $s0, 16
    sra $a2, $a2, 16
    jal BonePart
     addu $a3, $s1, $s2
    lbu $v0, 0xBB7($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 8b
     addiu $s2, $s2, 0x48
9:
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8005D61C RiderModelsSet
# WHAT IT DOES: Gives a rider's parts their models for this frame.
# HOW: Each part takes its model, or that of the part on the other side when he stands the other way round. The head is
#   the one of the face he makes, if the heads are loaded.
# Entry: the rider. Exit: his parts' models, and what the head's model lies on in head_shapes and head_pictures.
.section .text.RiderModelsSet, "ax", @progbits
.globl RiderModelsSet
RiderModelsSet:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v1, 0x7A($v0)
    li $v0, 0xB
    bne $v1, $v0, 4f
     nop
    lw $v1, 0xB84($s1)
    andi $v0, $v1, 0x4
    beq $v0, $zero, 2f
     ori $v0, $v1, 0x8
    sw $v0, 0xB84($s1)
    addu $s0, $zero, $zero
    addu $s2, $s1, $zero
1:
    lbu $a0, 0xBB9($s1)
    jal RiderPlainListsFind
     lbu $a1, 0xBBA($s1)
    lui $v1, %hi(mirrored_parts)
    addu $v1, $v1, $s0
    lbu $v1, %lo(mirrored_parts)($v1)
    addiu $s0, $s0, 0x1
    sll $v1, $v1, 4
    addu $v0, $v0, $v1
    sw $v0, 0x58($s2)
    slti $v0, $s0, 0x10
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0x3C
    j 8f
     nop
2:
    li $v0, -0x9
    and $v0, $v1, $v0
    sw $v0, 0xB84($s1)
    addu $s0, $zero, $zero
    addu $s2, $s1, $zero
3:
    lbu $a0, 0xBB9($s1)
    jal RiderPlainListsFind
     lbu $a1, 0xBBA($s1)
    sll $v1, $s0, 4
    addu $v0, $v0, $v1
    sw $v0, 0x58($s2)
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x10
    bne $v0, $zero, 3b
     addiu $s2, $s2, 0x3C
    j 8f
     nop
4:
    lw $v1, 0xB84($s1)
    andi $v0, $v1, 0x4
    beq $v0, $zero, 6f
     ori $v0, $v1, 0x8
    sw $v0, 0xB84($s1)
    addu $s0, $zero, $zero
    addu $s2, $s1, $zero
5:
    lbu $a0, 0xBB9($s1)
    jal RiderListsFind
     lbu $a1, 0xBBA($s1)
    lui $v1, %hi(mirrored_parts)
    addu $v1, $v1, $s0
    lbu $v1, %lo(mirrored_parts)($v1)
    addiu $s0, $s0, 0x1
    sll $v1, $v1, 4
    addu $v0, $v0, $v1
    sw $v0, 0x58($s2)
    slti $v0, $s0, 0x10
    bne $v0, $zero, 5b
     addiu $s2, $s2, 0x3C
    j 8f
     nop
6:
    li $v0, -0x9
    and $v0, $v1, $v0
    sw $v0, 0xB84($s1)
    addu $s0, $zero, $zero
    addu $s2, $s1, $zero
7:
    lbu $a0, 0xBB9($s1)
    jal RiderListsFind
     lbu $a1, 0xBBA($s1)
    sll $v1, $s0, 4
    addu $v0, $v0, $v1
    sw $v0, 0x58($s2)
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x10
    bne $v0, $zero, 7b
     addiu $s2, $s2, 0x3C
8:
    lbu $v1, 0xBB9($s1)
    lbu $a0, 0xBE6($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    lui $v1, %hi(face_heads)
    addiu $v1, $v1, %lo(face_heads)
    addu $v0, $v0, $v1
    addu $v0, $v0, $a0
    lbu $s0, 0x0($v0)
    beq $s0, $zero, 9f
     nop
    lw $v1, 0x20($s1)
    bne $v1, $zero, 10f
     nop
9:
    lw $v0, 0x4($s1)
    lw $v1, 0x8($s1)
    sw $v0, 0x23C($s1)
    j 11f
     sw $v1, 0x240($s1)
10:
    lbu $a0, 0xBB9($s1)
    lbu $a1, 0xBBA($s1)
    lw $v0, 0x24($s1)
    sw $v1, 0x23C($s1)
    jal FaceListsFind
     sw $v0, 0x240($s1)
    sll $v1, $s0, 4
    addu $v0, $v0, $v1
    addiu $v0, $v0, -0x10
    sw $v0, 0x238($s1)
11:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005D804 RiderFaceSet
# WHAT IT DOES: Sets the face a rider makes.
# HOW: Stores it.
# Entry: the rider, the face, for how long. Exit: nothing.
.section .text.RiderFaceSet, "ax", @progbits
.globl RiderFaceSet
RiderFaceSet:
    sb $a1, 0xBE6($a0)
    jr $ra
     sb $a2, 0xBE7($a0)

# @routine 8005D810 RiderNothing
# WHAT IT DOES: Nothing; two of the rider's states still call it.
# HOW: It is empty.
# Entry: nothing. Exit: nothing.
.section .text.RiderNothing, "ax", @progbits
.globl RiderNothing
RiderNothing:
    jr $ra
     nop

# @routine 8005D818 RiderTrickDirection
# WHAT IT DOES: Tells which way a rider pushes for a trick.
# HOW: A person's stick must be all the way over: 0 and 1 are the sides, 2 and 3 up and down, 4 to 7 the corners. A
#   computer
#   rider's comes from a table, by his rider and the trick he has chosen.
# Entry: the rider. Exit: the direction, or -1 for none.
.section .text.RiderTrickDirection, "ax", @progbits
.globl RiderTrickDirection
RiderTrickDirection:
    lbu $v0, 0xBDA($a0)
    beq $v0, $zero, 1f
     li $a1, -0x1
    lbu $v0, 0xBDC($a0)
    andi $v1, $v0, 0x7
    beq $v1, $zero, 8f
     sll $v1, $v1, 3
    lui $v0, %hi(computer_trick_directions)
    addiu $v0, $v0, %lo(computer_trick_directions)
    lb $a0, 0xBB5($a0)
    addu $v1, $v1, $v0
    addu $v1, $v1, $a0
    j 9f
     lb $v0, 0x0($v1)
1:
    lb $v1, 0xB7B($a0)
    li $a3, 0x7
    li $a2, -0x7
    xori $v0, $v1, 0x7
    sltu $v0, $zero, $v0
    bne $v1, $a2, 2f
     subu $a1, $zero, $v0
    li $a1, 0x1
2:
    lb $v0, 0xB7A($a0)
    beql $v0, $a3, 3f
     li $a1, 0x2
3:
    beql $v0, $a2, 4f
     li $a1, 0x3
4:
    lhu $a0, 0xB7A($a0)
    li $v0, 0x707
    beql $a0, $v0, 5f
     li $a1, 0x4
5:
    ori $v0, $zero, 0xF907
    beql $a0, $v0, 6f
     li $a1, 0x5
6:
    li $v0, 0x7F9
    beql $a0, $v0, 7f
     li $a1, 0x6
7:
    ori $v0, $zero, 0xF9F9
    beql $a0, $v0, 8f
     li $a1, 0x7
8:
    sll $v0, $a1, 16
    sra $v0, $v0, 16
9:
    jr $ra
     nop

# @routine 8005D8C8 RiderStruggle
# WHAT IT DOES: Tells how hard a rider struggles to get free or up again in this frame.
# HOW: 1, and 1 more for each way the stick has come all the way over since the last frame and for button A or B. A
#   computer rider has 2 in one frame of four, by chance.
# Entry: the rider. Exit: how hard.
.section .text.RiderStruggle, "ax", @progbits
.globl RiderStruggle
RiderStruggle:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0xBDA($a0)
    beq $v0, $zero, 1f
     li $v1, 0x1
    jal RandomNext
     nop
    andi $v0, $v0, 0x3
    sltiu $v0, $v0, 0x1
    j 6f
     addiu $v1, $v0, 0x1
1:
    lb $a1, 0xB7A($a0)
    li $a3, 0x7
    bne $a1, $a3, 2f
     li $a2, -0x7
    lb $v0, 0xB80($a0)
    xori $v0, $v0, 0x7
    sltu $v0, $zero, $v0
    addiu $v1, $v0, 0x1
2:
    bne $a1, $a2, 3f
     nop
    lb $v0, 0xB80($a0)
    xor $v0, $v0, $a2
    sltu $v0, $zero, $v0
    addu $v1, $v1, $v0
3:
    lb $a1, 0xB7B($a0)
    bne $a1, $a3, 4f
     nop
    lb $v0, 0xB81($a0)
    xori $v0, $v0, 0x7
    sltu $v0, $zero, $v0
    addu $v1, $v1, $v0
4:
    bne $a1, $a2, 5f
     nop
    lb $v0, 0xB81($a0)
    xor $v0, $v0, $a1
    sltu $v0, $zero, $v0
    addu $v1, $v1, $v0
5:
    lh $v0, 0xB7E($a0)
    andi $v0, $v0, 0xC000
    sltu $v0, $zero, $v0
    addu $v1, $v1, $v0
6:
    sll $v0, $v1, 16
    lw $ra, 0x10($sp)
    sra $v0, $v0, 16
    jr $ra
     addiu $sp, $sp, 0x18
