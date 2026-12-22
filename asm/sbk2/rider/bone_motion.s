# The motions of models with joints: each bone goes from key to key, a turn about
# an axis and a place to be at after so many frames. A model's own record of a bone
# comes in two kinds: Motion, which points at its key, and BoneMotion, which counts
# its keys. Every routine has a twin that changes left and right over.

.set noreorder
.set noat
.set nomacro

# @routine 8005DE60 MotionPlacesFind
# WHAT IT DOES: Finds the places in a file of motions.
# HOW: Its second word says where they are.
# Entry: the file. Exit: the places.
.section .text.MotionPlacesFind, "ax", @progbits
.globl MotionPlacesFind
MotionPlacesFind:
    lw $v0, 0x4($a0)
    jr $ra
     addu $v0, $a0, $v0

# @routine 8005DE6C MotionKeysFind
# WHAT IT DOES: Finds the keys of one bone in a motion.
# HOW: A motion begins with two halves, then has for each bone how far its keys are from the motion's start.
# Entry: the file, the motion, the bone. Exit: its first key.
.section .text.MotionKeysFind, "ax", @progbits
.globl MotionKeysFind
MotionKeysFind:
    sll $a1, $a1, 16
    sra $a1, $a1, 14
    addu $a1, $a1, $a0
    lw $v0, 0x8($a1)
    sll $a2, $a2, 16
    sra $a2, $a2, 15
    addu $a0, $a0, $v0
    addu $a2, $a2, $a0
    lhu $v0, 0x4($a2)
    jr $ra
     addu $v0, $a0, $v0

# @routine 8005DE98 MotionStart
# WHAT IT DOES: Starts a bone on a motion.
# HOW: Finds its places and keys and marks the first key as new.
# Entry: the file, the motion, the bone, the bone's record. Exit: the record.
.section .text.MotionStart, "ax", @progbits
.globl MotionStart
MotionStart:
    addiu $sp, $sp, -0x28
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    sw $s2, 0x18($sp)
    sw $ra, 0x20($sp)
    jal MotionPlacesFind
     addu $s2, $a3, $zero
    addu $a0, $s3, $zero
    sll $s0, $s0, 16
    sll $s1, $s1, 16
    sra $a1, $s0, 16
    sra $a2, $s1, 16
    jal MotionKeysFind
     sw $v0, 0x44($s2)
    sw $v0, 0x40($s2)
    lhu $v0, 0x0($v0)
    ori $v1, $zero, 0x8000
    addu $v0, $v0, $v1
    sh $v0, 0x48($s2)
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8005DF10 TurnAboutAxis
# WHAT IT DOES: Makes the matrix of a turn about any axis.
# HOW: The axis comes from two angles; the nine numbers are the usual ones of a turn about an axis of length 1.
# Entry: the two angles of the axis, the turn, where the matrix goes. Exit: the matrix; the place is left as it is.
.section .text.TurnAboutAxis, "ax", @progbits
.globl TurnAboutAxis
TurnAboutAxis:
    addiu $sp, $sp, -0x40
    sw $s0, 0x20($sp)
    addu $s0, $a1, $zero
    sw $s2, 0x28($sp)
    addu $s2, $a2, $zero
    sw $s3, 0x2C($sp)
    addu $s3, $a3, $zero
    sw $s1, 0x24($sp)
    subu $s1, $zero, $a0
    sll $s1, $s1, 16
    sra $s1, $s1, 16
    addu $a0, $s1, $zero
    sw $ra, 0x38($sp)
    sw $s5, 0x34($sp)
    jal Sine
     sw $s4, 0x30($sp)
    subu $s0, $zero, $s0
    sll $s0, $s0, 16
    sra $s0, $s0, 16
    addu $a0, $s0, $zero
    jal Sine
     addu $s5, $v0, $zero
    addu $a0, $s1, $zero
    jal Cosine
     addu $s1, $v0, $zero
    addu $a0, $s0, $zero
    jal Cosine
     addu $s0, $v0, $zero
    sll $s2, $s2, 16
    sra $s2, $s2, 16
    addu $a0, $s2, $zero
    jal Sine
     addu $s4, $v0, $zero
    addu $a0, $s2, $zero
    jal Cosine
     addu $s2, $v0, $zero
    nop
    mult $s5, $s1
    mflo $v1
    nop
    nop
    bgez $v1, 1f
     addu $a3, $v0, $zero
    addiu $v1, $v1, 0x1FFF
1:
    nop
    mult $s5, $s4
    mflo $v0
    sra $a2, $v1, 13
    sw $a2, 0x10($sp)
    bgez $v0, 2f
     sw $s0, 0x14($sp)
    addiu $v0, $v0, 0x1FFF
2:
    nop
    mult $a2, $s0
    mflo $v1
    sra $a0, $v0, 13
    sw $a0, 0x18($sp)
    li $v0, 0x2000
    bgez $v1, 3f
     subu $a1, $v0, $a3
    addiu $v1, $v1, 0x1FFF
3:
    sra $v0, $v1, 13
    mult $v0, $a1
    mflo $v0
    nop
    nop
    bltzl $v0, 4f
     addiu $v0, $v0, 0x1FFF
4:
    nop
    mult $s0, $a0
    mflo $v1
    nop
    nop
    bgez $v1, 5f
     sra $t2, $v0, 13
    addiu $v1, $v1, 0x1FFF
5:
    sra $v0, $v1, 13
    mult $v0, $a1
    mflo $v0
    nop
    nop
    bltzl $v0, 6f
     addiu $v0, $v0, 0x1FFF
6:
    nop
    mult $a0, $a2
    mflo $v1
    nop
    nop
    bgez $v1, 7f
     sra $t0, $v0, 13
    addiu $v1, $v1, 0x1FFF
7:
    sra $v0, $v1, 13
    mult $v0, $a1
    mflo $v0
    nop
    nop
    bltzl $v0, 8f
     addiu $v0, $v0, 0x1FFF
8:
    nop
    mult $a2, $a2
    mflo $v1
    nop
    nop
    bgez $v1, 9f
     sra $t1, $v0, 13
    addiu $v1, $v1, 0x1FFF
9:
    nop
    mult $a2, $s2
    mflo $a0
    nop
    nop
    bgez $a0, 10f
     sra $a1, $v1, 13
    addiu $a0, $a0, 0x1FFF
10:
    li $a2, 0x2000
    subu $v0, $a2, $a1
    mult $a3, $v0
    mflo $v0
    nop
    nop
    bgez $v0, 11f
     sra $v1, $a0, 13
    addiu $v0, $v0, 0x1FFF
11:
    sra $v0, $v0, 13
    addu $v0, $a1, $v0
    sh $v0, 0x0($s3)
    subu $v0, $t0, $v1
    sh $v0, 0xE($s3)
    addu $v0, $t0, $v1
    sh $v0, 0xA($s3)
    lw $v1, 0x14($sp)
    mult $v1, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 12f
     addiu $v0, $v0, 0x1FFF
12:
    nop
    mult $v1, $s2
    mflo $v1
    nop
    nop
    bgez $v1, 13f
     sra $a1, $v0, 13
    addiu $v1, $v1, 0x1FFF
13:
    subu $v0, $a2, $a1
    mult $a3, $v0
    mflo $v0
    nop
    nop
    bgez $v0, 14f
     sra $v1, $v1, 13
    addiu $v0, $v0, 0x1FFF
14:
    sra $v0, $v0, 13
    addu $v0, $a1, $v0
    sh $v0, 0x8($s3)
    addu $v0, $t1, $v1
    sh $v0, 0xC($s3)
    subu $v0, $t1, $v1
    sh $v0, 0x4($s3)
    lw $v1, 0x18($sp)
    mult $v1, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 15f
     addiu $v0, $v0, 0x1FFF
15:
    nop
    mult $v1, $s2
    mflo $v1
    nop
    nop
    bgez $v1, 16f
     sra $a1, $v0, 13
    addiu $v1, $v1, 0x1FFF
16:
    subu $v0, $a2, $a1
    mult $a3, $v0
    mflo $v0
    nop
    nop
    bgez $v0, 17f
     sra $v1, $v1, 13
    addiu $v0, $v0, 0x1FFF
17:
    sra $v0, $v0, 13
    addu $v0, $a1, $v0
    sh $v0, 0x10($s3)
    subu $v0, $t2, $v1
    sh $v0, 0x6($s3)
    addu $v0, $t2, $v1
    sh $v0, 0x2($s3)
    lw $ra, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8005E22C MotionStepOnce
# WHAT IT DOES: Takes a bone one frame on in its motion, once through. Nothing is known to reach it.
# HOW: A new key first puts the bone where the key says at once. After that the turn and the way still to go are
#   shared out over the frames left; at the end the next key is taken.
# Entry: the bone's record. Exit: 1 when the motion is over.
.section .text.MotionStepOnce, "ax", @progbits
.globl MotionStepOnce
MotionStepOnce:
    addiu $sp, $sp, -0x40
    sw $s0, 0x38($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x3C($sp)
    lhu $a0, 0x48($s0)
    andi $v0, $a0, 0x8000
    beq $v0, $zero, 1f
     andi $v0, $a0, 0x7FFF
    lw $v1, 0x40($s0)
    sh $v0, 0x48($s0)
    lh $a0, 0x2($v1)
    lh $a1, 0x4($v1)
    lh $a2, 0x6($v1)
    jal TurnAboutAxis
     addu $a3, $s0, $zero
    lw $v0, 0x40($s0)
    lhu $v1, 0x8($v0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x0($v0)
    lw $v1, 0x40($s0)
    sll $v0, $v0, 10
    sw $v0, 0x14($s0)
    lhu $v1, 0x8($v1)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x2($v0)
    lw $v1, 0x40($s0)
    sll $v0, $v0, 10
    sw $v0, 0x18($s0)
    lhu $v1, 0x8($v1)
    lw $a1, 0x44($s0)
    li $a2, 0x20
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x4($v0)
    addiu $a0, $s0, 0x20
    addu $a1, $s0, $zero
    sll $v0, $v0, 10
    jal memcpy
     sw $v0, 0x1C($s0)
    lhu $v0, 0x48($s0)
    beq $v0, $zero, 12f
     addu $v0, $zero, $zero
    j 10f
     nop
1:
    andi $v1, $a0, 0xFFFF
    beq $v1, $zero, 12f
     li $v0, 0x1
    lhu $v0, 0x4A($s0)
    divu $zero, $v0, $v1
    bne $v1, $zero, 2f
     nop
    break 7
2:
    mflo $v1
    lw $a1, 0x40($s0)
    subu $a3, $v0, $v1
    sh $a3, 0x4A($s0)
    lh $v1, 0x6($a1)
    andi $v0, $a3, 0xFFFF
    beq $v1, $v0, 3f
     addu $a2, $v1, $zero
    lh $a0, 0x2($a1)
    lh $a1, 0x4($a1)
    subu $a2, $a2, $a3
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    jal TurnAboutAxis
     addiu $a3, $sp, 0x10
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    jal TurnJoin
     addiu $a2, $s0, 0x20
3:
    lw $v0, 0x40($s0)
    lhu $v1, 0x8($v0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x0($v0)
    lw $v1, 0x34($s0)
    lhu $a0, 0x48($s0)
    sll $v0, $v0, 10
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
    lw $a0, 0x40($s0)
    addu $v1, $v1, $v0
    sw $v1, 0x34($s0)
    lhu $v1, 0x8($a0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x2($v0)
    lw $v1, 0x38($s0)
    lhu $a0, 0x48($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $a0, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 7f
     nop
    break 6
7:
    mflo $v0
    lw $a0, 0x40($s0)
    addu $v1, $v1, $v0
    sw $v1, 0x38($s0)
    lhu $v1, 0x8($a0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x4($v0)
    lw $a0, 0x3C($s0)
    lhu $v1, 0x48($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    div $zero, $v0, $v1
    bne $v1, $zero, 8f
     nop
    break 7
8:
    li $at, -0x1
    bne $v1, $at, 9f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 9f
     nop
    break 6
9:
    mflo $v0
    lhu $v1, 0x48($s0)
    addiu $v1, $v1, -0x1
    sh $v1, 0x48($s0)
    andi $v1, $v1, 0xFFFF
    addu $a0, $a0, $v0
    bne $v1, $zero, 11f
     sw $a0, 0x3C($s0)
    lw $v0, 0x40($s0)
    addu $a0, $s0, $zero
    lhu $v0, 0x0($v0)
    addiu $a1, $s0, 0x20
    li $a2, 0x20
    jal memcpy
     sh $v0, 0x48($s0)
    lhu $v0, 0x48($s0)
    beq $v0, $zero, 12f
     li $v0, 0x1
10:
    lw $v0, 0x40($s0)
    addiu $v1, $v0, 0xA
    sw $v1, 0x40($s0)
    lhu $v0, 0x10($v0)
    sh $v0, 0x4A($s0)
11:
    addu $v0, $zero, $zero
12:
    lw $ra, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8005E500 MotionStepOnceMirrored
# WHAT IT DOES: Takes a bone one frame on in its motion, once through with left and right changed over. Nothing is
#   known to reach it.
# HOW: As MotionStepOnce, but the axis is seen in a mirror, the turn goes the other way and x is negative.
# Entry: the bone's record. Exit: 1 when the motion is over.
.section .text.MotionStepOnceMirrored, "ax", @progbits
.globl MotionStepOnceMirrored
MotionStepOnceMirrored:
    addiu $sp, $sp, -0x40
    sw $s0, 0x38($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x3C($sp)
    lhu $a0, 0x48($s0)
    andi $v0, $a0, 0x8000
    beq $v0, $zero, 1f
     andi $v0, $a0, 0x7FFF
    lw $v1, 0x40($s0)
    addu $a3, $s0, $zero
    sh $v0, 0x48($s0)
    lhu $a1, 0x4($v1)
    lh $a0, 0x2($v1)
    lhu $a2, 0x6($v1)
    subu $a1, $zero, $a1
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    subu $a2, $zero, $a2
    sll $a2, $a2, 16
    jal TurnAboutAxis
     sra $a2, $a2, 16
    lw $v0, 0x40($s0)
    lhu $v1, 0x8($v0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x0($v0)
    lw $v1, 0x40($s0)
    subu $v0, $zero, $v0
    sll $v0, $v0, 10
    sw $v0, 0x14($s0)
    lhu $v1, 0x8($v1)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x2($v0)
    lw $v1, 0x40($s0)
    sll $v0, $v0, 10
    sw $v0, 0x18($s0)
    lhu $v1, 0x8($v1)
    lw $a1, 0x44($s0)
    li $a2, 0x20
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x4($v0)
    addiu $a0, $s0, 0x20
    addu $a1, $s0, $zero
    sll $v0, $v0, 10
    jal memcpy
     sw $v0, 0x1C($s0)
    lhu $v0, 0x48($s0)
    beq $v0, $zero, 12f
     addu $v0, $zero, $zero
    j 10f
     nop
1:
    andi $v1, $a0, 0xFFFF
    beq $v1, $zero, 12f
     li $v0, 0x1
    lhu $v0, 0x4A($s0)
    divu $zero, $v0, $v1
    bne $v1, $zero, 2f
     nop
    break 7
2:
    mflo $v1
    lw $a1, 0x40($s0)
    subu $a2, $v0, $v1
    sh $a2, 0x4A($s0)
    lh $v1, 0x6($a1)
    andi $v0, $a2, 0xFFFF
    beq $v1, $v0, 3f
     addu $a3, $v1, $zero
    lh $a0, 0x2($a1)
    lhu $a1, 0x4($a1)
    subu $a2, $a2, $a3
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    addiu $a3, $sp, 0x10
    subu $a1, $zero, $a1
    sll $a1, $a1, 16
    jal TurnAboutAxis
     sra $a1, $a1, 16
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    jal TurnJoin
     addiu $a2, $s0, 0x20
3:
    lw $v0, 0x40($s0)
    lhu $v1, 0x8($v0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x0($v0)
    lw $v1, 0x34($s0)
    lhu $a0, 0x48($s0)
    subu $v0, $zero, $v0
    sll $v0, $v0, 10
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
    lw $a0, 0x40($s0)
    addu $v1, $v1, $v0
    sw $v1, 0x34($s0)
    lhu $v1, 0x8($a0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x2($v0)
    lw $v1, 0x38($s0)
    lhu $a0, 0x48($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $a0, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 7f
     nop
    break 6
7:
    mflo $v0
    lw $a0, 0x40($s0)
    addu $v1, $v1, $v0
    sw $v1, 0x38($s0)
    lhu $v1, 0x8($a0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x4($v0)
    lw $a0, 0x3C($s0)
    lhu $v1, 0x48($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    div $zero, $v0, $v1
    bne $v1, $zero, 8f
     nop
    break 7
8:
    li $at, -0x1
    bne $v1, $at, 9f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 9f
     nop
    break 6
9:
    mflo $v0
    lhu $v1, 0x48($s0)
    addiu $v1, $v1, -0x1
    sh $v1, 0x48($s0)
    andi $v1, $v1, 0xFFFF
    addu $a0, $a0, $v0
    bne $v1, $zero, 11f
     sw $a0, 0x3C($s0)
    lw $v0, 0x40($s0)
    addu $a0, $s0, $zero
    lhu $v0, 0x0($v0)
    addiu $a1, $s0, 0x20
    li $a2, 0x20
    jal memcpy
     sh $v0, 0x48($s0)
    lhu $v0, 0x48($s0)
    beq $v0, $zero, 12f
     li $v0, 0x1
10:
    lw $v0, 0x40($s0)
    addiu $v1, $v0, 0xA
    sw $v1, 0x40($s0)
    lhu $v0, 0x10($v0)
    sh $v0, 0x4A($s0)
11:
    addu $v0, $zero, $zero
12:
    lw $ra, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8005E800 MotionPart
# WHAT IT DOES: Puts a bone part of the way through a key.
# HOW: A new key is taken as the start and the one after it as the end; the turn and the place are taken in that part.
# Entry: the bone's record, the part, in 512ths. Exit: the record.
.section .text.MotionPart, "ax", @progbits
.globl MotionPart
MotionPart:
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s1, 0x34($sp)
    lhu $a0, 0x48($s0)
    andi $v0, $a0, 0x8000
    beq $v0, $zero, 1f
     addu $s1, $a1, $zero
    lw $v1, 0x40($s0)
    andi $v0, $a0, 0x7FFF
    sh $v0, 0x48($s0)
    lh $a0, 0x2($v1)
    lh $a1, 0x4($v1)
    lh $a2, 0x6($v1)
    jal TurnAboutAxis
     addu $a3, $s0, $zero
    lw $v0, 0x40($s0)
    lhu $v1, 0x8($v0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x0($v0)
    lw $v1, 0x40($s0)
    sll $v0, $v0, 10
    sw $v0, 0x14($s0)
    lhu $v1, 0x8($v1)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x2($v0)
    lw $v1, 0x40($s0)
    sll $v0, $v0, 10
    sw $v0, 0x18($s0)
    lhu $v1, 0x8($v1)
    lw $a1, 0x44($s0)
    li $a2, 0x20
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x4($v0)
    addiu $a0, $s0, 0x20
    addu $a1, $s0, $zero
    sll $v0, $v0, 10
    jal memcpy
     sw $v0, 0x1C($s0)
    lw $v1, 0x40($s0)
    addiu $v0, $v1, 0xA
    sw $v0, 0x40($s0)
    lhu $v0, 0x10($v1)
    sh $v0, 0x4A($s0)
1:
    lw $v0, 0x40($s0)
    lh $v0, 0x6($v0)
    andi $s1, $s1, 0xFFFF
    mult $v0, $s1
    mflo $v0
    nop
    nop
    bltzl $v0, 2f
     addiu $v0, $v0, 0x1FF
2:
    sra $a2, $v0, 9
    andi $v0, $a2, 0xFFFF
    beq $v0, $zero, 3f
     sh $a2, 0x4A($s0)
    lw $v0, 0x40($s0)
    sll $a2, $a2, 16
    lh $a0, 0x2($v0)
    lh $a1, 0x4($v0)
    sra $a2, $a2, 16
    jal TurnAboutAxis
     addiu $a3, $sp, 0x10
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    jal TurnJoin
     addiu $a2, $s0, 0x20
3:
    lw $v0, 0x40($s0)
    lhu $v1, 0x8($v0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x0($v0)
    lw $a0, 0x14($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    mult $v0, $s1
    mflo $v0
    nop
    nop
    bltzl $v0, 4f
     addiu $v0, $v0, 0x1FF
4:
    lw $v1, 0x40($s0)
    sra $v0, $v0, 9
    addu $v0, $v0, $a0
    sw $v0, 0x34($s0)
    lhu $v1, 0x8($v1)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x2($v0)
    lw $a0, 0x18($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    mult $v0, $s1
    mflo $v0
    nop
    nop
    bltzl $v0, 5f
     addiu $v0, $v0, 0x1FF
5:
    lw $v1, 0x40($s0)
    sra $v0, $v0, 9
    addu $v0, $v0, $a0
    sw $v0, 0x38($s0)
    lhu $v1, 0x8($v1)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x4($v0)
    lw $v1, 0x1C($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    mult $v0, $s1
    mflo $v0
    nop
    nop
    bltzl $v0, 6f
     addiu $v0, $v0, 0x1FF
6:
    sra $v0, $v0, 9
    addu $v0, $v0, $v1
    sw $v0, 0x3C($s0)
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8005EA44 MotionPartMirrored
# WHAT IT DOES: Puts a bone part of the way through a key with left and right changed over. Nothing is known to reach
#   it.
# HOW: As MotionPart, but the axis is seen in a mirror, the turn goes the other way and x is negative.
# Entry: the bone's record, the part, in 512ths. Exit: the record.
.section .text.MotionPartMirrored, "ax", @progbits
.globl MotionPartMirrored
MotionPartMirrored:
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s1, 0x34($sp)
    lhu $a0, 0x48($s0)
    andi $v0, $a0, 0x8000
    beq $v0, $zero, 1f
     addu $s1, $a1, $zero
    lw $v1, 0x40($s0)
    andi $v0, $a0, 0x7FFF
    addu $a3, $s0, $zero
    sh $v0, 0x48($s0)
    lhu $a1, 0x4($v1)
    lh $a0, 0x2($v1)
    lhu $a2, 0x6($v1)
    subu $a1, $zero, $a1
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    subu $a2, $zero, $a2
    sll $a2, $a2, 16
    jal TurnAboutAxis
     sra $a2, $a2, 16
    lw $v0, 0x40($s0)
    lhu $v1, 0x8($v0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x0($v0)
    lw $v1, 0x40($s0)
    subu $v0, $zero, $v0
    sll $v0, $v0, 10
    sw $v0, 0x14($s0)
    lhu $v1, 0x8($v1)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x2($v0)
    lw $v1, 0x40($s0)
    sll $v0, $v0, 10
    sw $v0, 0x18($s0)
    lhu $v1, 0x8($v1)
    lw $a1, 0x44($s0)
    li $a2, 0x20
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x4($v0)
    addiu $a0, $s0, 0x20
    addu $a1, $s0, $zero
    sll $v0, $v0, 10
    jal memcpy
     sw $v0, 0x1C($s0)
    lw $v1, 0x40($s0)
    addiu $v0, $v1, 0xA
    sw $v0, 0x40($s0)
    lhu $v0, 0x10($v1)
    sh $v0, 0x4A($s0)
1:
    lw $v0, 0x40($s0)
    lh $v0, 0x6($v0)
    andi $s1, $s1, 0xFFFF
    mult $v0, $s1
    mflo $v0
    nop
    nop
    bltzl $v0, 2f
     addiu $v0, $v0, 0x1FF
2:
    sra $a2, $v0, 9
    andi $v0, $a2, 0xFFFF
    beq $v0, $zero, 3f
     sh $a2, 0x4A($s0)
    lw $v0, 0x40($s0)
    subu $a2, $zero, $a2
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    lhu $a1, 0x4($v0)
    addiu $a3, $sp, 0x10
    lh $a0, 0x2($v0)
    subu $a1, $zero, $a1
    sll $a1, $a1, 16
    jal TurnAboutAxis
     sra $a1, $a1, 16
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    jal TurnJoin
     addiu $a2, $s0, 0x20
3:
    lw $v0, 0x40($s0)
    lhu $v1, 0x8($v0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x0($v0)
    lw $a0, 0x14($s0)
    subu $v0, $zero, $v0
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    mult $v0, $s1
    mflo $v0
    nop
    nop
    bltzl $v0, 4f
     addiu $v0, $v0, 0x1FF
4:
    lw $v1, 0x40($s0)
    sra $v0, $v0, 9
    addu $v0, $v0, $a0
    sw $v0, 0x34($s0)
    lhu $v1, 0x8($v1)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x2($v0)
    lw $a0, 0x18($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    mult $v0, $s1
    mflo $v0
    nop
    nop
    bltzl $v0, 5f
     addiu $v0, $v0, 0x1FF
5:
    lw $v1, 0x40($s0)
    sra $v0, $v0, 9
    addu $v0, $v0, $a0
    sw $v0, 0x38($s0)
    lhu $v1, 0x8($v1)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x4($v0)
    lw $v1, 0x1C($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    mult $v0, $s1
    mflo $v0
    nop
    nop
    bltzl $v0, 6f
     addiu $v0, $v0, 0x1FF
6:
    sra $v0, $v0, 9
    addu $v0, $v0, $v1
    sw $v0, 0x3C($s0)
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8005ECB8 MotionStepRepeat
# WHAT IT DOES: Takes a bone one frame on in its motion, over and over.
# HOW: Starts the motion again when its last key is through, then goes on as MotionStepOnce does.
# Entry: the file, the motion, the bone, its record. Exit: 1 in the last frame of the motion.
.section .text.MotionStepRepeat, "ax", @progbits
.globl MotionStepRepeat
MotionStepRepeat:
    addiu $sp, $sp, -0x40
    sw $s0, 0x38($sp)
    addu $s0, $a3, $zero
    sw $ra, 0x3C($sp)
    lhu $v0, 0x48($s0)
    sltiu $v0, $v0, 0x2
    beq $v0, $zero, 1f
     nop
    lw $v0, 0x40($s0)
    lhu $v0, 0x0($v0)
    bne $v0, $zero, 1f
     sll $a1, $a1, 16
    sra $a1, $a1, 16
    sll $a2, $a2, 16
    jal MotionStart
     sra $a2, $a2, 16
1:
    lhu $a0, 0x48($s0)
    andi $v0, $a0, 0x8000
    beq $v0, $zero, 2f
     andi $v0, $a0, 0x7FFF
    lw $v1, 0x40($s0)
    sh $v0, 0x48($s0)
    lh $a0, 0x2($v1)
    lh $a1, 0x4($v1)
    lh $a2, 0x6($v1)
    jal TurnAboutAxis
     addu $a3, $s0, $zero
    lw $v0, 0x40($s0)
    lhu $v1, 0x8($v0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x0($v0)
    lw $v1, 0x40($s0)
    sll $v0, $v0, 10
    sw $v0, 0x14($s0)
    lhu $v1, 0x8($v1)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x2($v0)
    lw $v1, 0x40($s0)
    sll $v0, $v0, 10
    sw $v0, 0x18($s0)
    lhu $v1, 0x8($v1)
    lw $a1, 0x44($s0)
    li $a2, 0x20
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x4($v0)
    addiu $a0, $s0, 0x20
    addu $a1, $s0, $zero
    sll $v0, $v0, 10
    j 11f
     sw $v0, 0x1C($s0)
2:
    andi $v1, $a0, 0xFFFF
    beq $v1, $zero, 12f
     nop
    lhu $v0, 0x4A($s0)
    divu $zero, $v0, $v1
    bne $v1, $zero, 3f
     nop
    break 7
3:
    mflo $v1
    lw $a1, 0x40($s0)
    subu $a3, $v0, $v1
    sh $a3, 0x4A($s0)
    lh $v1, 0x6($a1)
    andi $v0, $a3, 0xFFFF
    beq $v1, $v0, 4f
     addu $a2, $v1, $zero
    lh $a0, 0x2($a1)
    lh $a1, 0x4($a1)
    subu $a2, $a2, $a3
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    jal TurnAboutAxis
     addiu $a3, $sp, 0x10
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    jal TurnJoin
     addiu $a2, $s0, 0x20
4:
    lw $v0, 0x40($s0)
    lhu $v1, 0x8($v0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x0($v0)
    lw $v1, 0x34($s0)
    lhu $a0, 0x48($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $a0, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 6f
     nop
    break 6
6:
    mflo $v0
    lw $a0, 0x40($s0)
    addu $v1, $v1, $v0
    sw $v1, 0x34($s0)
    lhu $v1, 0x8($a0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x2($v0)
    lw $v1, 0x38($s0)
    lhu $a0, 0x48($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $a0, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 8f
     nop
    break 6
8:
    mflo $v0
    lw $a0, 0x40($s0)
    addu $v1, $v1, $v0
    sw $v1, 0x38($s0)
    lhu $v1, 0x8($a0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x4($v0)
    lw $a0, 0x3C($s0)
    lhu $v1, 0x48($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    div $zero, $v0, $v1
    bne $v1, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $v1, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 10f
     nop
    break 6
10:
    mflo $v0
    lhu $v1, 0x48($s0)
    addiu $v1, $v1, -0x1
    sh $v1, 0x48($s0)
    andi $v1, $v1, 0xFFFF
    addu $a0, $a0, $v0
    bne $v1, $zero, 12f
     sw $a0, 0x3C($s0)
    lw $v0, 0x40($s0)
    addu $a0, $s0, $zero
    lhu $v0, 0x0($v0)
    addiu $a1, $s0, 0x20
    li $a2, 0x20
    sh $v0, 0x48($s0)
11:
    jal memcpy
     nop
    lhu $v0, 0x48($s0)
    beq $v0, $zero, 12f
     nop
    lw $v0, 0x40($s0)
    addiu $v1, $v0, 0xA
    sw $v1, 0x40($s0)
    lhu $v0, 0x10($v0)
    sh $v0, 0x4A($s0)
12:
    lhu $a0, 0x48($s0)
    li $v1, 0x1
    bne $a0, $v1, 13f
     addu $v0, $zero, $zero
    lw $v0, 0x40($s0)
    lhu $v0, 0x0($v0)
    sltiu $v0, $v0, 0x1
13:
    lw $ra, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8005EFC4 MotionStepRepeatMirrored
# WHAT IT DOES: Takes a bone one frame on in its motion, over and over with left and right changed over. Nothing is
#   known to reach it.
# HOW: As MotionStepRepeat, but the axis is seen in a mirror, the turn goes the other way and x is negative.
# Entry: the file, the motion, the bone, its record. Exit: 1 in the last frame of the motion.
.section .text.MotionStepRepeatMirrored, "ax", @progbits
.globl MotionStepRepeatMirrored
MotionStepRepeatMirrored:
    addiu $sp, $sp, -0x40
    sw $s0, 0x38($sp)
    addu $s0, $a3, $zero
    sw $ra, 0x3C($sp)
    lhu $v0, 0x48($s0)
    sltiu $v0, $v0, 0x2
    beq $v0, $zero, 1f
     nop
    lw $v0, 0x40($s0)
    lhu $v0, 0x0($v0)
    bne $v0, $zero, 1f
     sll $a1, $a1, 16
    sra $a1, $a1, 16
    sll $a2, $a2, 16
    jal MotionStart
     sra $a2, $a2, 16
1:
    lhu $a0, 0x48($s0)
    andi $v0, $a0, 0x8000
    beq $v0, $zero, 2f
     andi $v0, $a0, 0x7FFF
    lw $v1, 0x40($s0)
    addu $a3, $s0, $zero
    sh $v0, 0x48($s0)
    lhu $a1, 0x4($v1)
    lh $a0, 0x2($v1)
    lhu $a2, 0x6($v1)
    subu $a1, $zero, $a1
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    subu $a2, $zero, $a2
    sll $a2, $a2, 16
    jal TurnAboutAxis
     sra $a2, $a2, 16
    lw $v0, 0x40($s0)
    lhu $v1, 0x8($v0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x0($v0)
    lw $v1, 0x40($s0)
    subu $v0, $zero, $v0
    sll $v0, $v0, 10
    sw $v0, 0x14($s0)
    lhu $v1, 0x8($v1)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x2($v0)
    lw $v1, 0x40($s0)
    sll $v0, $v0, 10
    sw $v0, 0x18($s0)
    lhu $v1, 0x8($v1)
    lw $a1, 0x44($s0)
    li $a2, 0x20
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x4($v0)
    addiu $a0, $s0, 0x20
    addu $a1, $s0, $zero
    sll $v0, $v0, 10
    j 11f
     sw $v0, 0x1C($s0)
2:
    andi $v1, $a0, 0xFFFF
    beq $v1, $zero, 12f
     nop
    lhu $v0, 0x4A($s0)
    divu $zero, $v0, $v1
    bne $v1, $zero, 3f
     nop
    break 7
3:
    mflo $v1
    lw $a1, 0x40($s0)
    subu $a2, $v0, $v1
    sh $a2, 0x4A($s0)
    lh $v1, 0x6($a1)
    andi $v0, $a2, 0xFFFF
    beq $v1, $v0, 4f
     addu $a3, $v1, $zero
    lh $a0, 0x2($a1)
    lhu $a1, 0x4($a1)
    subu $a2, $a2, $a3
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    addiu $a3, $sp, 0x10
    subu $a1, $zero, $a1
    sll $a1, $a1, 16
    jal TurnAboutAxis
     sra $a1, $a1, 16
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    jal TurnJoin
     addiu $a2, $s0, 0x20
4:
    lw $v0, 0x40($s0)
    lhu $v1, 0x8($v0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x0($v0)
    lw $v1, 0x34($s0)
    lhu $a0, 0x48($s0)
    subu $v0, $zero, $v0
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $a0, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 6f
     nop
    break 6
6:
    mflo $v0
    lw $a0, 0x40($s0)
    addu $v1, $v1, $v0
    sw $v1, 0x34($s0)
    lhu $v1, 0x8($a0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x2($v0)
    lw $v1, 0x38($s0)
    lhu $a0, 0x48($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $a0, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 8f
     nop
    break 6
8:
    mflo $v0
    lw $a0, 0x40($s0)
    addu $v1, $v1, $v0
    sw $v1, 0x38($s0)
    lhu $v1, 0x8($a0)
    lw $a0, 0x44($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x4($v0)
    lw $a0, 0x3C($s0)
    lhu $v1, 0x48($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    div $zero, $v0, $v1
    bne $v1, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $v1, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 10f
     nop
    break 6
10:
    mflo $v0
    lhu $v1, 0x48($s0)
    addiu $v1, $v1, -0x1
    sh $v1, 0x48($s0)
    andi $v1, $v1, 0xFFFF
    addu $a0, $a0, $v0
    bne $v1, $zero, 12f
     sw $a0, 0x3C($s0)
    lw $v0, 0x40($s0)
    addu $a0, $s0, $zero
    lhu $v0, 0x0($v0)
    addiu $a1, $s0, 0x20
    li $a2, 0x20
    sh $v0, 0x48($s0)
11:
    jal memcpy
     nop
    lhu $v0, 0x48($s0)
    beq $v0, $zero, 12f
     nop
    lw $v0, 0x40($s0)
    addiu $v1, $v0, 0xA
    sw $v1, 0x40($s0)
    lhu $v0, 0x10($v0)
    sh $v0, 0x4A($s0)
12:
    lhu $a0, 0x48($s0)
    li $v1, 0x1
    bne $a0, $v1, 13f
     addu $v0, $zero, $zero
    lw $v0, 0x40($s0)
    lhu $v0, 0x0($v0)
    sltiu $v0, $v0, 0x1
13:
    lw $ra, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8005F2FC BoneMotionStart
# WHAT IT DOES: Starts a bone on a motion.
# HOW: Goes to key 0 and marks it as new.
# Entry: the file, the motion, the bone, its record. Exit: the record.
.section .text.BoneMotionStart, "ax", @progbits
.globl BoneMotionStart
BoneMotionStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a3, $zero
    sll $a1, $a1, 16
    sll $a2, $a2, 16
    sra $a1, $a1, 16
    sra $a2, $a2, 16
    sw $ra, 0x14($sp)
    jal MotionKeysFind
     sh $zero, 0x44($s0)
    lhu $v0, 0x0($v0)
    ori $v1, $zero, 0x8000
    addu $v0, $v0, $v1
    sh $v0, 0x40($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005F344 BoneStepOnce
# WHAT IT DOES: Takes a bone one frame on in its motion, once through.
# HOW: A new key first puts the bone where the key says at once. After that the turn and the way still to go are
#   shared out over the frames left; at the end the next key is taken.
# Entry: the file, the motion, the bone, its record. Exit: 1 when the motion is over.
.section .text.BoneStepOnce, "ax", @progbits
.globl BoneStepOnce
BoneStepOnce:
    addiu $sp, $sp, -0x48
    sw $s0, 0x38($sp)
    addu $s0, $a0, $zero
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    sw $s1, 0x3C($sp)
    addu $s1, $a3, $zero
    sw $ra, 0x44($sp)
    jal MotionKeysFind
     sw $s2, 0x40($sp)
    addu $a0, $s0, $zero
    jal MotionPlacesFind
     addu $s0, $v0, $zero
    lhu $a0, 0x40($s1)
    addu $s2, $v0, $zero
    andi $v0, $a0, 0x8000
    beq $v0, $zero, 1f
     andi $v0, $a0, 0x7FFF
    lhu $v1, 0x44($s1)
    sh $v0, 0x40($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lh $a0, 0x2($v0)
    lh $a1, 0x4($v0)
    lh $a2, 0x6($v0)
    jal TurnAboutAxis
     addu $a3, $s1, $zero
    lhu $v1, 0x44($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lh $v0, 0x0($v0)
    lhu $v1, 0x44($s1)
    sll $v0, $v0, 10
    sw $v0, 0x14($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lh $v0, 0x2($v0)
    lhu $v1, 0x44($s1)
    sll $v0, $v0, 10
    sw $v0, 0x18($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    addiu $a0, $s1, 0x20
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lh $v0, 0x4($v0)
    addu $a1, $s1, $zero
    li $a2, 0x20
    sll $v0, $v0, 10
    jal memcpy
     sw $v0, 0x1C($s1)
    lhu $v0, 0x40($s1)
    beq $v0, $zero, 12f
     addu $v0, $zero, $zero
    j 10f
     nop
1:
    andi $v1, $a0, 0xFFFF
    beq $v1, $zero, 12f
     li $v0, 0x1
    lhu $v0, 0x42($s1)
    divu $zero, $v0, $v1
    bne $v1, $zero, 2f
     nop
    break 7
2:
    mflo $v1
    lhu $a0, 0x44($s1)
    subu $a3, $v0, $v1
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $a1, $v0, $s0
    sh $a3, 0x42($s1)
    lh $v1, 0x6($a1)
    andi $v0, $a3, 0xFFFF
    beq $v1, $v0, 3f
     addu $a2, $v1, $zero
    lh $a0, 0x2($a1)
    lh $a1, 0x4($a1)
    subu $a2, $a2, $a3
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    jal TurnAboutAxis
     addiu $a3, $sp, 0x10
    addu $a0, $s1, $zero
    addiu $a1, $sp, 0x10
    jal TurnJoin
     addiu $a2, $s1, 0x20
3:
    lhu $v1, 0x44($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lh $v0, 0x0($v0)
    lw $v1, 0x34($s1)
    lhu $a0, 0x40($s1)
    sll $v0, $v0, 10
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
    lhu $a0, 0x44($s1)
    addu $v1, $v1, $v0
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    sw $v1, 0x34($s1)
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lh $v0, 0x2($v0)
    lw $v1, 0x38($s1)
    lhu $a0, 0x40($s1)
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $a0, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 7f
     nop
    break 6
7:
    mflo $v0
    lhu $a0, 0x44($s1)
    addu $v1, $v1, $v0
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    sw $v1, 0x38($s1)
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lh $v0, 0x4($v0)
    lw $a0, 0x3C($s1)
    lhu $v1, 0x40($s1)
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    div $zero, $v0, $v1
    bne $v1, $zero, 8f
     nop
    break 7
8:
    li $at, -0x1
    bne $v1, $at, 9f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 9f
     nop
    break 6
9:
    mflo $v0
    lhu $v1, 0x40($s1)
    addiu $v1, $v1, -0x1
    sh $v1, 0x40($s1)
    andi $v1, $v1, 0xFFFF
    addu $a0, $a0, $v0
    bne $v1, $zero, 11f
     sw $a0, 0x3C($s1)
    lhu $v1, 0x44($s1)
    addu $a0, $s1, $zero
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v0, 0x0($v0)
    addiu $a1, $s1, 0x20
    li $a2, 0x20
    jal memcpy
     sh $v0, 0x40($s1)
    lhu $v0, 0x40($s1)
    beq $v0, $zero, 12f
     li $v0, 0x1
10:
    lhu $v0, 0x44($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x44($s1)
    andi $v0, $v0, 0xFFFF
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 1
    addu $v1, $v1, $s0
    lhu $v0, 0x6($v1)
    sh $v0, 0x42($s1)
11:
    addu $v0, $zero, $zero
12:
    lw $ra, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8005F6DC BoneStepOnceMirrored
# WHAT IT DOES: Takes a bone one frame on in its motion, once through with left and right changed over.
# HOW: As BoneStepOnce, but the axis is seen in a mirror, the turn goes the other way and x is negative.
# Entry: the file, the motion, the bone, its record. Exit: 1 when the motion is over.
.section .text.BoneStepOnceMirrored, "ax", @progbits
.globl BoneStepOnceMirrored
BoneStepOnceMirrored:
    addiu $sp, $sp, -0x48
    sw $s0, 0x38($sp)
    addu $s0, $a0, $zero
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    sw $s1, 0x3C($sp)
    addu $s1, $a3, $zero
    sw $ra, 0x44($sp)
    jal MotionKeysFind
     sw $s2, 0x40($sp)
    addu $a0, $s0, $zero
    jal MotionPlacesFind
     addu $s0, $v0, $zero
    lhu $a0, 0x40($s1)
    addu $s2, $v0, $zero
    andi $v0, $a0, 0x8000
    beq $v0, $zero, 1f
     andi $v0, $a0, 0x7FFF
    lhu $v1, 0x44($s1)
    addu $a3, $s1, $zero
    sh $v0, 0x40($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $a1, 0x4($v0)
    lh $a0, 0x2($v0)
    lhu $a2, 0x6($v0)
    subu $a1, $zero, $a1
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    subu $a2, $zero, $a2
    sll $a2, $a2, 16
    jal TurnAboutAxis
     sra $a2, $a2, 16
    lhu $v1, 0x44($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lh $v0, 0x0($v0)
    lhu $v1, 0x44($s1)
    subu $v0, $zero, $v0
    sll $v0, $v0, 10
    sw $v0, 0x14($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lh $v0, 0x2($v0)
    lhu $v1, 0x44($s1)
    sll $v0, $v0, 10
    sw $v0, 0x18($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    addiu $a0, $s1, 0x20
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lh $v0, 0x4($v0)
    addu $a1, $s1, $zero
    li $a2, 0x20
    sll $v0, $v0, 10
    jal memcpy
     sw $v0, 0x1C($s1)
    lhu $v0, 0x40($s1)
    beq $v0, $zero, 12f
     addu $v0, $zero, $zero
    j 10f
     nop
1:
    andi $v1, $a0, 0xFFFF
    beq $v1, $zero, 12f
     li $v0, 0x1
    lhu $v0, 0x42($s1)
    divu $zero, $v0, $v1
    bne $v1, $zero, 2f
     nop
    break 7
2:
    mflo $v1
    lhu $a0, 0x44($s1)
    subu $a2, $v0, $v1
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $a1, $v0, $s0
    sh $a2, 0x42($s1)
    lh $v1, 0x6($a1)
    andi $v0, $a2, 0xFFFF
    beq $v1, $v0, 3f
     addu $a3, $v1, $zero
    lh $a0, 0x2($a1)
    lhu $a1, 0x4($a1)
    subu $a2, $a2, $a3
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    addiu $a3, $sp, 0x10
    subu $a1, $zero, $a1
    sll $a1, $a1, 16
    jal TurnAboutAxis
     sra $a1, $a1, 16
    addu $a0, $s1, $zero
    addiu $a1, $sp, 0x10
    jal TurnJoin
     addiu $a2, $s1, 0x20
3:
    lhu $v1, 0x44($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lh $v0, 0x0($v0)
    lhu $a0, 0x40($s1)
    lw $v1, 0x34($s1)
    subu $v0, $zero, $v0
    sll $v0, $v0, 10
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
    lhu $a0, 0x44($s1)
    addu $v1, $v1, $v0
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    sw $v1, 0x34($s1)
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lh $v0, 0x2($v0)
    lw $v1, 0x38($s1)
    lhu $a0, 0x40($s1)
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $a0, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 7f
     nop
    break 6
7:
    mflo $v0
    lhu $a0, 0x44($s1)
    addu $v1, $v1, $v0
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    sw $v1, 0x38($s1)
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lh $v0, 0x4($v0)
    lw $a0, 0x3C($s1)
    lhu $v1, 0x40($s1)
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    div $zero, $v0, $v1
    bne $v1, $zero, 8f
     nop
    break 7
8:
    li $at, -0x1
    bne $v1, $at, 9f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 9f
     nop
    break 6
9:
    mflo $v0
    lhu $v1, 0x40($s1)
    addiu $v1, $v1, -0x1
    sh $v1, 0x40($s1)
    andi $v1, $v1, 0xFFFF
    addu $a0, $a0, $v0
    bne $v1, $zero, 11f
     sw $a0, 0x3C($s1)
    lhu $v1, 0x44($s1)
    addu $a0, $s1, $zero
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v0, 0x0($v0)
    addiu $a1, $s1, 0x20
    li $a2, 0x20
    jal memcpy
     sh $v0, 0x40($s1)
    lhu $v0, 0x40($s1)
    beq $v0, $zero, 12f
     li $v0, 0x1
10:
    lhu $v0, 0x44($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x44($s1)
    andi $v0, $v0, 0xFFFF
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 1
    addu $v1, $v1, $s0
    lhu $v0, 0x6($v1)
    sh $v0, 0x42($s1)
11:
    addu $v0, $zero, $zero
12:
    lw $ra, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8005FAA0 BonePart
# WHAT IT DOES: Puts a bone part of the way through a key.
# HOW: A new key is taken as the start and the one after it as the end; the turn and the place are taken in that part.
# Entry: the file, the motion, the bone, its record, the part, in 512ths. Exit: the record.
.section .text.BonePart, "ax", @progbits
.globl BonePart
BonePart:
    addiu $sp, $sp, -0x48
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    sw $s2, 0x38($sp)
    lw $s2, 0x58($sp)
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    sw $s1, 0x34($sp)
    addu $s1, $a3, $zero
    sw $ra, 0x40($sp)
    jal MotionKeysFind
     sw $s3, 0x3C($sp)
    addu $a0, $s0, $zero
    jal MotionPlacesFind
     addu $s0, $v0, $zero
    lhu $a0, 0x40($s1)
    addu $s3, $v0, $zero
    andi $v0, $a0, 0x8000
    beq $v0, $zero, 1f
     andi $v0, $a0, 0x7FFF
    lhu $v1, 0x44($s1)
    sh $v0, 0x40($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lh $a0, 0x2($v0)
    lh $a1, 0x4($v0)
    lh $a2, 0x6($v0)
    jal TurnAboutAxis
     addu $a3, $s1, $zero
    lhu $v1, 0x44($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lh $v0, 0x0($v0)
    lhu $v1, 0x44($s1)
    sll $v0, $v0, 10
    sw $v0, 0x14($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lh $v0, 0x2($v0)
    lhu $v1, 0x44($s1)
    sll $v0, $v0, 10
    sw $v0, 0x18($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    addiu $a0, $s1, 0x20
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lh $v0, 0x4($v0)
    addu $a1, $s1, $zero
    li $a2, 0x20
    sll $v0, $v0, 10
    jal memcpy
     sw $v0, 0x1C($s1)
    lhu $v1, 0x44($s1)
    addiu $v1, $v1, 0x1
    sh $v1, 0x44($s1)
    andi $v1, $v1, 0xFFFF
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v0, 0x6($v0)
    sh $v0, 0x42($s1)
1:
    lhu $v1, 0x44($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lh $v1, 0x6($v0)
    sll $v0, $s2, 16
    sra $s2, $v0, 16
    mult $v1, $s2
    mflo $v0
    nop
    nop
    bltzl $v0, 2f
     addiu $v0, $v0, 0x1FF
2:
    sra $a2, $v0, 9
    andi $v0, $a2, 0xFFFF
    beq $v0, $zero, 3f
     sh $a2, 0x42($s1)
    lhu $v0, 0x44($s1)
    sll $a2, $a2, 16
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 1
    addu $v1, $v1, $s0
    lh $a0, 0x2($v1)
    lh $a1, 0x4($v1)
    sra $a2, $a2, 16
    jal TurnAboutAxis
     addiu $a3, $sp, 0x10
    addu $a0, $s1, $zero
    addiu $a1, $sp, 0x10
    jal TurnJoin
     addiu $a2, $s1, 0x20
3:
    lhu $v1, 0x44($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lh $v0, 0x0($v0)
    lw $a0, 0x14($s1)
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    mult $v0, $s2
    mflo $v0
    nop
    nop
    bltzl $v0, 4f
     addiu $v0, $v0, 0x1FF
4:
    lhu $v1, 0x44($s1)
    sra $v0, $v0, 9
    addu $v0, $v0, $a0
    sw $v0, 0x34($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lh $v0, 0x2($v0)
    lw $a0, 0x18($s1)
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    mult $v0, $s2
    mflo $v0
    nop
    nop
    bltzl $v0, 5f
     addiu $v0, $v0, 0x1FF
5:
    lhu $v1, 0x44($s1)
    sra $v0, $v0, 9
    addu $v0, $v0, $a0
    sw $v0, 0x38($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lh $v0, 0x4($v0)
    lw $v1, 0x1C($s1)
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    mult $v0, $s2
    mflo $v0
    nop
    nop
    bltzl $v0, 6f
     addiu $v0, $v0, 0x1FF
6:
    sra $v0, $v0, 9
    addu $v0, $v0, $v1
    sw $v0, 0x3C($s1)
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8005FDAC BonePartMirrored
# WHAT IT DOES: Puts a bone part of the way through a key with left and right changed over.
# HOW: As BonePart, but the axis is seen in a mirror, the turn goes the other way and x is negative.
# Entry: the file, the motion, the bone, its record, the part, in 512ths. Exit: the record.
.section .text.BonePartMirrored, "ax", @progbits
.globl BonePartMirrored
BonePartMirrored:
    addiu $sp, $sp, -0x48
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    sw $s2, 0x38($sp)
    lhu $s2, 0x5A($sp)
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    sw $s1, 0x34($sp)
    addu $s1, $a3, $zero
    sw $ra, 0x40($sp)
    jal MotionKeysFind
     sw $s3, 0x3C($sp)
    addu $a0, $s0, $zero
    jal MotionPlacesFind
     addu $s0, $v0, $zero
    lhu $a0, 0x40($s1)
    addu $s3, $v0, $zero
    andi $v0, $a0, 0x8000
    beq $v0, $zero, 1f
     andi $v0, $a0, 0x7FFF
    lhu $v1, 0x44($s1)
    addu $a3, $s1, $zero
    sh $v0, 0x40($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $a1, 0x4($v0)
    lh $a0, 0x2($v0)
    lhu $a2, 0x6($v0)
    subu $a1, $zero, $a1
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    subu $a2, $zero, $a2
    sll $a2, $a2, 16
    jal TurnAboutAxis
     sra $a2, $a2, 16
    lhu $v1, 0x44($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lh $v0, 0x0($v0)
    lhu $v1, 0x44($s1)
    subu $v0, $zero, $v0
    sll $v0, $v0, 10
    sw $v0, 0x14($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lh $v0, 0x2($v0)
    lhu $v1, 0x44($s1)
    sll $v0, $v0, 10
    sw $v0, 0x18($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    addiu $a0, $s1, 0x20
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lh $v0, 0x4($v0)
    addu $a1, $s1, $zero
    li $a2, 0x20
    sll $v0, $v0, 10
    jal memcpy
     sw $v0, 0x1C($s1)
    lhu $v1, 0x44($s1)
    addiu $v1, $v1, 0x1
    sh $v1, 0x44($s1)
    andi $v1, $v1, 0xFFFF
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v0, 0x6($v0)
    sh $v0, 0x42($s1)
1:
    lhu $v1, 0x44($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lh $v0, 0x6($v0)
    andi $s2, $s2, 0xFFFF
    mult $v0, $s2
    mflo $v0
    nop
    nop
    bltzl $v0, 2f
     addiu $v0, $v0, 0x1FF
2:
    sra $a2, $v0, 9
    andi $v0, $a2, 0xFFFF
    beq $v0, $zero, 3f
     sh $a2, 0x42($s1)
    lhu $v1, 0x44($s1)
    subu $a2, $zero, $a2
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $a1, 0x4($v0)
    addiu $a3, $sp, 0x10
    lh $a0, 0x2($v0)
    subu $a1, $zero, $a1
    sll $a1, $a1, 16
    jal TurnAboutAxis
     sra $a1, $a1, 16
    addu $a0, $s1, $zero
    addiu $a1, $sp, 0x10
    jal TurnJoin
     addiu $a2, $s1, 0x20
3:
    lhu $v1, 0x44($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lh $v0, 0x0($v0)
    lw $a0, 0x14($s1)
    subu $v0, $zero, $v0
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    mult $v0, $s2
    mflo $v0
    nop
    nop
    bltzl $v0, 4f
     addiu $v0, $v0, 0x1FF
4:
    lhu $v1, 0x44($s1)
    sra $v0, $v0, 9
    addu $v0, $v0, $a0
    sw $v0, 0x34($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lh $v0, 0x2($v0)
    lw $a0, 0x18($s1)
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    mult $v0, $s2
    mflo $v0
    nop
    nop
    bltzl $v0, 5f
     addiu $v0, $v0, 0x1FF
5:
    lhu $v1, 0x44($s1)
    sra $v0, $v0, 9
    addu $v0, $v0, $a0
    sw $v0, 0x38($s1)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lh $v0, 0x4($v0)
    lw $v1, 0x1C($s1)
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    mult $v0, $s2
    mflo $v0
    nop
    nop
    bltzl $v0, 6f
     addiu $v0, $v0, 0x1FF
6:
    sra $v0, $v0, 9
    addu $v0, $v0, $v1
    sw $v0, 0x3C($s1)
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 800600E4 BoneStepRepeat
# WHAT IT DOES: Takes a bone one frame on in its motion, over and over.
# HOW: Starts the motion again when its last key is through, then goes on as BoneStepOnce does.
# Entry: the file, the motion, the bone, its record. Exit: 1 in the last frame of the motion.
.section .text.BoneStepRepeat, "ax", @progbits
.globl BoneStepRepeat
BoneStepRepeat:
    addiu $sp, $sp, -0x58
    sw $s1, 0x3C($sp)
    addu $s1, $a0, $zero
    sll $a1, $a1, 16
    sw $s3, 0x44($sp)
    sra $s3, $a1, 16
    addu $a1, $s3, $zero
    sll $a2, $a2, 16
    sw $s2, 0x40($sp)
    sra $s2, $a2, 16
    addu $a2, $s2, $zero
    sw $s0, 0x38($sp)
    addu $s0, $a3, $zero
    sw $ra, 0x50($sp)
    sw $s5, 0x4C($sp)
    jal MotionKeysFind
     sw $s4, 0x48($sp)
    addu $s4, $v0, $zero
    jal MotionPlacesFind
     addu $a0, $s1, $zero
    lhu $v1, 0x40($s0)
    sltiu $v1, $v1, 0x2
    beq $v1, $zero, 1f
     addu $s5, $v0, $zero
    lhu $v0, 0x44($s0)
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 1
    addu $v1, $v1, $s4
    lhu $v0, 0x0($v1)
    bne $v0, $zero, 1f
     addu $a0, $s1, $zero
    addu $a1, $s3, $zero
    addu $a2, $s2, $zero
    jal BoneMotionStart
     addu $a3, $s0, $zero
    addu $a0, $s1, $zero
    addu $a1, $s3, $zero
    jal MotionKeysFind
     addu $a2, $s2, $zero
    addu $s4, $v0, $zero
1:
    lhu $a0, 0x40($s0)
    andi $v0, $a0, 0x8000
    beq $v0, $zero, 2f
     andi $v0, $a0, 0x7FFF
    lhu $v1, 0x44($s0)
    sh $v0, 0x40($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lh $a0, 0x2($v0)
    lh $a1, 0x4($v0)
    lh $a2, 0x6($v0)
    jal TurnAboutAxis
     addu $a3, $s0, $zero
    lhu $v1, 0x44($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lh $v0, 0x0($v0)
    lhu $v1, 0x44($s0)
    sll $v0, $v0, 10
    sw $v0, 0x14($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lh $v0, 0x2($v0)
    lhu $v1, 0x44($s0)
    sll $v0, $v0, 10
    sw $v0, 0x18($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $v1, 0x8($v0)
    addiu $a0, $s0, 0x20
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lh $v0, 0x4($v0)
    addu $a1, $s0, $zero
    li $a2, 0x20
    sll $v0, $v0, 10
    j 11f
     sw $v0, 0x1C($s0)
2:
    andi $v1, $a0, 0xFFFF
    beq $v1, $zero, 12f
     nop
    lhu $v0, 0x42($s0)
    divu $zero, $v0, $v1
    bne $v1, $zero, 3f
     nop
    break 7
3:
    mflo $v1
    lhu $a0, 0x44($s0)
    subu $a3, $v0, $v1
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $a1, $v0, $s4
    sh $a3, 0x42($s0)
    lh $v1, 0x6($a1)
    andi $v0, $a3, 0xFFFF
    beq $v1, $v0, 4f
     addu $a2, $v1, $zero
    lh $a0, 0x2($a1)
    lh $a1, 0x4($a1)
    subu $a2, $a2, $a3
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    jal TurnAboutAxis
     addiu $a3, $sp, 0x10
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    jal TurnJoin
     addiu $a2, $s0, 0x20
4:
    lhu $v1, 0x44($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lh $v0, 0x0($v0)
    lw $v1, 0x34($s0)
    lhu $a0, 0x40($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $a0, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 6f
     nop
    break 6
6:
    mflo $v0
    lhu $a0, 0x44($s0)
    addu $v1, $v1, $v0
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    sw $v1, 0x34($s0)
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lh $v0, 0x2($v0)
    lw $v1, 0x38($s0)
    lhu $a0, 0x40($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $a0, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 8f
     nop
    break 6
8:
    mflo $v0
    lhu $a0, 0x44($s0)
    addu $v1, $v1, $v0
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    sw $v1, 0x38($s0)
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lh $v0, 0x4($v0)
    lw $a0, 0x3C($s0)
    lhu $v1, 0x40($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    div $zero, $v0, $v1
    bne $v1, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $v1, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 10f
     nop
    break 6
10:
    mflo $v0
    lhu $v1, 0x40($s0)
    addiu $v1, $v1, -0x1
    sh $v1, 0x40($s0)
    andi $v1, $v1, 0xFFFF
    addu $a0, $a0, $v0
    bne $v1, $zero, 12f
     sw $a0, 0x3C($s0)
    lhu $v1, 0x44($s0)
    addu $a0, $s0, $zero
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $v0, 0x0($v0)
    addiu $a1, $s0, 0x20
    li $a2, 0x20
    sh $v0, 0x40($s0)
11:
    jal memcpy
     nop
    lhu $v0, 0x40($s0)
    beq $v0, $zero, 12f
     nop
    lhu $v0, 0x44($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x44($s0)
    andi $v0, $v0, 0xFFFF
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 1
    addu $v1, $v1, $s4
    lhu $v0, 0x6($v1)
    sh $v0, 0x42($s0)
12:
    lhu $a0, 0x40($s0)
    li $v1, 0x1
    bne $a0, $v1, 13f
     addu $v0, $zero, $zero
    lhu $v0, 0x44($s0)
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 1
    addu $v1, $v1, $s4
    lhu $v0, 0x0($v1)
    sltiu $v0, $v0, 0x1
13:
    lw $ra, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80060504 BoneStepRepeatMirrored
# WHAT IT DOES: Takes a bone one frame on in its motion, over and over with left and right changed over.
# HOW: As BoneStepRepeat, but the axis is seen in a mirror, the turn goes the other way and x is negative.
# Entry: the file, the motion, the bone, its record. Exit: 1 in the last frame of the motion.
.section .text.BoneStepRepeatMirrored, "ax", @progbits
.globl BoneStepRepeatMirrored
BoneStepRepeatMirrored:
    addiu $sp, $sp, -0x58
    sw $s1, 0x3C($sp)
    addu $s1, $a0, $zero
    sll $a1, $a1, 16
    sw $s3, 0x44($sp)
    sra $s3, $a1, 16
    addu $a1, $s3, $zero
    sll $a2, $a2, 16
    sw $s2, 0x40($sp)
    sra $s2, $a2, 16
    addu $a2, $s2, $zero
    sw $s0, 0x38($sp)
    addu $s0, $a3, $zero
    sw $ra, 0x50($sp)
    sw $s5, 0x4C($sp)
    jal MotionKeysFind
     sw $s4, 0x48($sp)
    addu $s4, $v0, $zero
    jal MotionPlacesFind
     addu $a0, $s1, $zero
    lhu $v1, 0x40($s0)
    sltiu $v1, $v1, 0x2
    beq $v1, $zero, 1f
     addu $s5, $v0, $zero
    lhu $v0, 0x44($s0)
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 1
    addu $v1, $v1, $s4
    lhu $v0, 0x0($v1)
    bne $v0, $zero, 1f
     addu $a0, $s1, $zero
    addu $a1, $s3, $zero
    addu $a2, $s2, $zero
    jal BoneMotionStart
     addu $a3, $s0, $zero
    addu $a0, $s1, $zero
    addu $a1, $s3, $zero
    jal MotionKeysFind
     addu $a2, $s2, $zero
    addu $s4, $v0, $zero
1:
    lhu $a0, 0x40($s0)
    andi $v0, $a0, 0x8000
    beq $v0, $zero, 2f
     andi $v0, $a0, 0x7FFF
    lhu $v1, 0x44($s0)
    addu $a3, $s0, $zero
    sh $v0, 0x40($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $a1, 0x4($v0)
    lh $a0, 0x2($v0)
    lhu $a2, 0x6($v0)
    subu $a1, $zero, $a1
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    subu $a2, $zero, $a2
    sll $a2, $a2, 16
    jal TurnAboutAxis
     sra $a2, $a2, 16
    lhu $v1, 0x44($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lh $v0, 0x0($v0)
    lhu $v1, 0x44($s0)
    subu $v0, $zero, $v0
    sll $v0, $v0, 10
    sw $v0, 0x14($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lh $v0, 0x2($v0)
    lhu $v1, 0x44($s0)
    sll $v0, $v0, 10
    sw $v0, 0x18($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $v1, 0x8($v0)
    addiu $a0, $s0, 0x20
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lh $v0, 0x4($v0)
    addu $a1, $s0, $zero
    li $a2, 0x20
    sll $v0, $v0, 10
    j 11f
     sw $v0, 0x1C($s0)
2:
    andi $v1, $a0, 0xFFFF
    beq $v1, $zero, 12f
     nop
    lhu $v0, 0x42($s0)
    divu $zero, $v0, $v1
    bne $v1, $zero, 3f
     nop
    break 7
3:
    mflo $v1
    lhu $a0, 0x44($s0)
    subu $a2, $v0, $v1
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $a1, $v0, $s4
    sh $a2, 0x42($s0)
    lh $v1, 0x6($a1)
    andi $v0, $a2, 0xFFFF
    beq $v1, $v0, 4f
     addu $a3, $v1, $zero
    lh $a0, 0x2($a1)
    lhu $a1, 0x4($a1)
    subu $a2, $a2, $a3
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    addiu $a3, $sp, 0x10
    subu $a1, $zero, $a1
    sll $a1, $a1, 16
    jal TurnAboutAxis
     sra $a1, $a1, 16
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    jal TurnJoin
     addiu $a2, $s0, 0x20
4:
    lhu $v1, 0x44($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lh $v0, 0x0($v0)
    lhu $a0, 0x40($s0)
    lw $v1, 0x34($s0)
    subu $v0, $zero, $v0
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $a0, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 6f
     nop
    break 6
6:
    mflo $v0
    lhu $a0, 0x44($s0)
    addu $v1, $v1, $v0
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    sw $v1, 0x34($s0)
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lh $v0, 0x2($v0)
    lw $v1, 0x38($s0)
    lhu $a0, 0x40($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $v1
    div $zero, $v0, $a0
    bne $a0, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $a0, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 8f
     nop
    break 6
8:
    mflo $v0
    lhu $a0, 0x44($s0)
    addu $v1, $v1, $v0
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    sw $v1, 0x38($s0)
    lhu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lh $v0, 0x4($v0)
    lw $a0, 0x3C($s0)
    lhu $v1, 0x40($s0)
    sll $v0, $v0, 10
    subu $v0, $v0, $a0
    div $zero, $v0, $v1
    bne $v1, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $v1, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 10f
     nop
    break 6
10:
    mflo $v0
    lhu $v1, 0x40($s0)
    addiu $v1, $v1, -0x1
    sh $v1, 0x40($s0)
    andi $v1, $v1, 0xFFFF
    addu $a0, $a0, $v0
    bne $v1, $zero, 12f
     sw $a0, 0x3C($s0)
    lhu $v1, 0x44($s0)
    addu $a0, $s0, $zero
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $v0, 0x0($v0)
    addiu $a1, $s0, 0x20
    li $a2, 0x20
    sh $v0, 0x40($s0)
11:
    jal memcpy
     nop
    lhu $v0, 0x40($s0)
    beq $v0, $zero, 12f
     nop
    lhu $v0, 0x44($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x44($s0)
    andi $v0, $v0, 0xFFFF
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 1
    addu $v1, $v1, $s4
    lhu $v0, 0x6($v1)
    sh $v0, 0x42($s0)
12:
    lhu $a0, 0x40($s0)
    li $v1, 0x1
    bne $a0, $v1, 13f
     addu $v0, $zero, $zero
    lhu $v0, 0x44($s0)
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 1
    addu $v1, $v1, $s4
    lhu $v0, 0x0($v1)
    sltiu $v0, $v0, 0x1
13:
    lw $ra, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80060950 MotionLinksFind
# WHAT IT DOES: Finds how the bones of a motion hang together.
# HOW: The motion's second half says which of the file's links are its own.
# Entry: the file, the motion. Exit: its first link.
.section .text.MotionLinksFind, "ax", @progbits
.globl MotionLinksFind
MotionLinksFind:
    sll $a1, $a1, 16
    sra $a1, $a1, 14
    addu $a1, $a0, $a1
    lw $v0, 0x8($a1)
    lw $v1, 0x0($a0)
    addu $v0, $a0, $v0
    lhu $v0, 0x2($v0)
    addu $a0, $a0, $v1
    sll $v0, $v0, 1
    jr $ra
     addu $v0, $a0, $v0

# @routine 8006097C MotionBoneCount
# WHAT IT DOES: Tells how many bones a motion moves.
# HOW: Reads the motion's first half.
# Entry: the file, the motion. Exit: how many.
.section .text.MotionBoneCount, "ax", @progbits
.globl MotionBoneCount
MotionBoneCount:
    sll $a1, $a1, 16
    sra $a1, $a1, 14
    addu $a1, $a0, $a1
    lw $v0, 0x8($a1)
    addu $a0, $a0, $v0
    jr $ra
     lhu $v0, 0x0($a0)
