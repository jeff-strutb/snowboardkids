# Turns that make something look at a place.

.set noreorder
.set noat
.set nomacro

# @routine 8006C654 XformLookAt
# WHAT IT DOES: Places a camera at one point so that it looks at another.
# HOW: The sines and cosines of slope and heading are the line's sides over its length, so no angle is needed; the turn is
#   the one about x, then y. A line without length, or one straight up, leaves what cannot be told unturned.
# Entry: where it stands, what it looks at, out. Exit: out is set.
.section .text.XformLookAt, "ax", @progbits
.globl XformLookAt
XformLookAt:
    addiu $sp, $sp, -0x58
    sw $fp, 0x50($sp)
    addu $fp, $a0, $zero
    sw $ra, 0x54($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    lw $v0, 0x0($a1)
    lw $v1, 0x0($fp)
    subu $v0, $v0, $v1
    mult $v0, $v0
    sw $v0, 0x10($sp)
    lw $v1, 0x4($a1)
    lw $a0, 0x4($fp)
    addu $s3, $a2, $zero
    subu $v1, $v1, $a0
    sw $v1, 0x14($sp)
    lw $v0, 0x8($a1)
    lw $v1, 0x8($fp)
    mfhi $a2
    mflo $a3
    subu $v0, $v0, $v1
    nop
    mult $v0, $v0
    mfhi $t0
    mflo $t1
    sw $t0, 0x28($sp)
    sw $t1, 0x2C($sp)
    lw $t0, 0x28($sp)
    lw $t1, 0x2C($sp)
    sw $v0, 0x18($sp)
    addu $a1, $a3, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a2, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    lw $v1, 0x14($sp)
    mult $v1, $v1
    mfhi $a0
    mflo $a1
    addu $s2, $v0, $zero
    nop
    mult $s2, $s2
    addu $s7, $zero, $zero
    li $s5, 0x2000
    addu $s6, $zero, $zero
    li $s4, 0x2000
    mfhi $t0
    mflo $t1
    sw $t0, 0x28($sp)
    sw $t1, 0x2C($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    addu $v1, $v0, $zero
    beq $v1, $zero, 1f
     nop
    lw $v0, 0x14($sp)
    mult $v0, $s5
    addu $s1, $v1, $zero
    sra $s0, $v1, 31
    mfhi $a0
    mflo $a1
    addu $a2, $s0, $zero
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    mult $s2, $s5
    addu $s7, $v1, $zero
    addu $a2, $s0, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    addu $s5, $v1, $zero
1:
    beq $s2, $zero, 2f
     addu $s1, $s2, $zero
    lw $v0, 0x10($sp)
    sra $s0, $s2, 31
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    addu $a1, $v0, $zero
    sra $a0, $v0, 31
    subu $a1, $zero, $a1
    subu $a0, $zero, $a0
    sltu $v0, $zero, $a1
    subu $a0, $a0, $v0
    sll $a0, $a0, 13
    srl $v0, $a1, 19
    or $a0, $a0, $v0
    jal __divdi3
     sll $a1, $a1, 13
    addu $s6, $v1, $zero
    lw $v0, 0x18($sp)
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    addu $a1, $v0, $zero
    sra $a0, $v0, 31
    subu $a1, $zero, $a1
    subu $a0, $zero, $a0
    sltu $v0, $zero, $a1
    subu $a0, $a0, $v0
    sll $a0, $a0, 13
    srl $v0, $a1, 19
    or $a0, $a0, $v0
    jal __divdi3
     sll $a1, $a1, 13
    addu $s4, $v1, $zero
2:
    nop
    mult $s7, $s6
    mflo $v1
    subu $v0, $zero, $s6
    sh $s4, 0x0($s3)
    sh $zero, 0x2($s3)
    bgez $v1, 3f
     sh $v0, 0x4($s3)
    addiu $v1, $v1, 0x1FFF
3:
    nop
    mult $s7, $s4
    mflo $a0
    sra $v0, $v1, 13
    sh $v0, 0x6($s3)
    bgez $a0, 4f
     sh $s5, 0x8($s3)
    addiu $a0, $a0, 0x1FFF
4:
    nop
    mult $s5, $s6
    mflo $v1
    sra $v0, $a0, 13
    nop
    bgez $v1, 5f
     sh $v0, 0xA($s3)
    addiu $v1, $v1, 0x1FFF
5:
    nop
    mult $s5, $s4
    mflo $a0
    sra $v0, $v1, 13
    sh $v0, 0xC($s3)
    subu $v0, $zero, $s7
    bgez $a0, 6f
     sh $v0, 0xE($s3)
    addiu $a0, $a0, 0x1FFF
6:
    sra $v0, $a0, 13
    sh $v0, 0x10($s3)
    addiu $a0, $s3, 0x14
    addu $a1, $fp, $zero
    jal memcpy
     li $a2, 0xC
    lw $ra, 0x54($sp)
    lw $fp, 0x50($sp)
    lw $s7, 0x4C($sp)
    lw $s6, 0x48($sp)
    lw $s5, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8006C8FC MirrorDirections
# WHAT IT DOES: Finds what a shiny model mirrors: which way it lies from the eye, and which way is up there.
# HOW: Turns the line from the model to the eye into the eye's own directions and makes a turn along it from its sides over
#   its length, as XformLookAt does. The two rows that come out, 0x2000 long, are what guLookAtReflect takes. Too far
#   away it is straight ahead.
# Entry: the eye, the model, where the six numbers go. Exit: they are set.
.section .text.MirrorDirections, "ax", @progbits
.globl MirrorDirections
MirrorDirections:
    addiu $sp, $sp, -0x118
    sw $fp, 0x110($sp)
    addu $fp, $a0, $zero
    sw $ra, 0x114($sp)
    sw $s7, 0x10C($sp)
    sw $s6, 0x108($sp)
    sw $s5, 0x104($sp)
    sw $s4, 0x100($sp)
    sw $s3, 0xFC($sp)
    sw $s2, 0xF8($sp)
    sw $s1, 0xF4($sp)
    sw $s0, 0xF0($sp)
    sw $a2, 0x94($sp)
    sw $a3, 0x9C($sp)
    lw $v1, 0x14($fp)
    lw $v0, 0x14($a1)
    subu $a2, $v1, $v0
    sw $a2, 0x70($sp)
    lw $v1, 0x18($fp)
    lw $v0, 0x18($a1)
    subu $s0, $v1, $v0
    sw $s0, 0x74($sp)
    lw $v1, 0x1C($fp)
    lw $v0, 0x1C($a1)
    lui $a0, 0x1000                      # 0x10000000
    subu $s1, $v1, $v0
    addu $v0, $a2, $a0
    lui $v1, 0x2000                      # 0x20000000
    sltu $v0, $v1, $v0
    bne $v0, $zero, 1f
     sw $s1, 0x78($sp)
    addu $v0, $s0, $a0
    sltu $v0, $v1, $v0
    bne $v0, $zero, 1f
     addu $v0, $s1, $a0
    sltu $v0, $v1, $v0
    beq $v0, $zero, 2f
     addu $s5, $a2, $zero
1:
    lw $t4, 0x12C($sp)
    lui $at, 0x4380                      # 256f
    mtc1 $at, $f0
    lui $at, 0xC380                      # -256f
    mtc1 $at, $f2
    sw $zero, 0x0($t4)
    lw $t5, 0x130($sp)
    swc1 $f0, 0x0($t5)
    lw $t4, 0x134($sp)
    sw $zero, 0x0($t4)
    lw $t5, 0x94($sp)
    sw $zero, 0x0($t5)
    lw $t4, 0x9C($sp)
    sw $zero, 0x0($t4)
    lw $t5, 0x128($sp)
    j 5f
     swc1 $f2, 0x0($t5)
2:
    lhu $a0, 0x0($fp)
    sra $s4, $a2, 31
    sll $a0, $a0, 16
    sra $v1, $a0, 16
    sra $v0, $a0, 31
    multu $v1, $s5
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v1, $s4
    mflo $t0
    nop
    nop
    mult $s5, $v0
    mflo $v0
    li $a2, 0x0
    li $a3, 0x2000
    addu $s7, $s0, $zero
    addu $a0, $a0, $t0
    jal __divdi3
     addu $a0, $a0, $v0
    lhu $a0, 0x2($fp)
    sra $s6, $s0, 31
    sll $a0, $a0, 16
    sra $t1, $a0, 16
    sra $t0, $a0, 31
    multu $t1, $s7
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s6
    mflo $t2
    nop
    nop
    mult $s7, $t0
    mflo $t0
    addu $s3, $s1, $zero
    sra $s2, $s1, 31
    li $a2, 0x0
    li $a3, 0x2000
    addu $s0, $v0, $zero
    addu $s1, $v1, $zero
    addu $a0, $a0, $t2
    jal __divdi3
     addu $a0, $a0, $t0
    lhu $a0, 0x4($fp)
    sll $a0, $a0, 16
    sra $t1, $a0, 16
    sra $t0, $a0, 31
    multu $t1, $s3
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s2
    mflo $t2
    nop
    nop
    mult $s3, $t0
    mflo $t0
    li $a2, 0x0
    li $a3, 0x2000
    addu $s0, $s1, $v1
    addu $a0, $a0, $t2
    jal __divdi3
     addu $a0, $a0, $t0
    addu $s0, $s0, $v1
    sw $s0, 0xA4($sp)
    sw $s0, 0x80($sp)
    lhu $a0, 0x6($fp)
    sll $a0, $a0, 16
    sra $v1, $a0, 16
    sra $v0, $a0, 31
    multu $v1, $s5
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v1, $s4
    mflo $t0
    nop
    nop
    mult $s5, $v0
    mflo $v0
    li $a2, 0x0
    li $a3, 0x2000
    addu $a0, $a0, $t0
    jal __divdi3
     addu $a0, $a0, $v0
    lhu $a0, 0x8($fp)
    sll $a0, $a0, 16
    sra $t1, $a0, 16
    sra $t0, $a0, 31
    multu $t1, $s7
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s6
    mflo $t2
    nop
    nop
    mult $s7, $t0
    mflo $t0
    li $a2, 0x0
    li $a3, 0x2000
    addu $s0, $v0, $zero
    addu $s1, $v1, $zero
    addu $a0, $a0, $t2
    jal __divdi3
     addu $a0, $a0, $t0
    lhu $a0, 0xA($fp)
    sll $a0, $a0, 16
    sra $t1, $a0, 16
    sra $t0, $a0, 31
    multu $t1, $s3
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s2
    mflo $t2
    nop
    nop
    mult $s3, $t0
    mflo $t0
    li $a2, 0x0
    li $a3, 0x2000
    addu $s0, $s1, $v1
    addu $a0, $a0, $t2
    jal __divdi3
     addu $a0, $a0, $t0
    addu $s0, $s0, $v1
    sw $s0, 0x84($sp)
    lhu $a0, 0xC($fp)
    sll $a0, $a0, 16
    sra $v1, $a0, 16
    sra $v0, $a0, 31
    multu $v1, $s5
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v1, $s4
    mflo $t0
    nop
    nop
    mult $s5, $v0
    mflo $v0
    li $a2, 0x0
    li $a3, 0x2000
    addu $a0, $a0, $t0
    jal __divdi3
     addu $a0, $a0, $v0
    lhu $a0, 0xE($fp)
    sll $a0, $a0, 16
    sra $t1, $a0, 16
    sra $t0, $a0, 31
    multu $t1, $s7
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s6
    mflo $t2
    nop
    nop
    mult $s7, $t0
    mflo $t0
    li $a2, 0x0
    li $a3, 0x2000
    addu $s0, $v0, $zero
    addu $s1, $v1, $zero
    addu $a0, $a0, $t2
    jal __divdi3
     addu $a0, $a0, $t0
    lhu $a0, 0x10($fp)
    sll $a0, $a0, 16
    sra $t1, $a0, 16
    sra $t0, $a0, 31
    multu $t1, $s3
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s2
    mflo $t2
    nop
    nop
    mult $s3, $t0
    mflo $t0
    li $a2, 0x0
    li $a3, 0x2000
    addu $s0, $s1, $v1
    addu $a0, $a0, $t2
    jal __divdi3
     addu $a0, $a0, $t0
    lw $t4, 0xA4($sp)
    lw $t5, 0xA4($sp)
    mult $t4, $t5
    mfhi $a0
    mflo $a1
    addu $s0, $s0, $v1
    nop
    mult $s0, $s0
    mfhi $t4
    mflo $t5
    sw $t4, 0xE8($sp)
    sw $t5, 0xEC($sp)
    lw $t4, 0xE8($sp)
    lw $t5, 0xEC($sp)
    sw $s0, 0x88($sp)
    addu $a1, $a1, $t5
    sltu $v0, $a1, $t5
    addu $a0, $a0, $t4
    jal SquareRootLong
     addu $a0, $a0, $v0
    addu $s6, $v0, $zero
    multu $s6, $s6
    lw $v0, 0x84($sp)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t4
    mflo $t5
    sw $t4, 0xE8($sp)
    sw $t5, 0xEC($sp)
    addu $a1, $a1, $t5
    sltu $v0, $a1, $t5
    addu $a0, $a0, $t4
    jal SquareRootLong
     addu $a0, $a0, $v0
    addiu $s3, $sp, 0x10
    addu $a0, $s3, $zero
    lui $s5, %hi(identity_matrix)
    addiu $s5, $s5, %lo(identity_matrix)
    addu $a1, $s5, $zero
    li $a2, 0x20
    jal memcpy
     addu $s4, $v0, $zero
    beq $s4, $zero, 3f
     li $s2, 0x2000
    lw $v0, 0x84($sp)
    mult $v0, $s2
    addu $s1, $s4, $zero
    addu $s0, $zero, $zero
    mfhi $a0
    mflo $a1
    addu $a2, $s0, $zero
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    multu $s6, $s2
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    sh $v1, 0x1E($sp)
    subu $v0, $zero, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sh $v0, 0x1A($sp)
    addu $v0, $v1, $zero
    sh $v0, 0x20($sp)
    sh $v0, 0x18($sp)
3:
    addiu $s4, $sp, 0x30
    addu $a0, $s4, $zero
    addu $a1, $s5, $zero
    jal memcpy
     li $a2, 0x20
    beq $s6, $zero, 4f
     li $s2, 0x2000
    lw $v0, 0x80($sp)
    mult $v0, $s2
    addu $s1, $s6, $zero
    addu $s0, $zero, $zero
    addu $a2, $s0, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    lw $a0, 0x88($sp)
    mult $a0, $s2
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    sh $v1, 0x3C($sp)
    subu $v0, $zero, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sh $v0, 0x34($sp)
    addu $v0, $v1, $zero
    sh $v0, 0x40($sp)
    sh $v0, 0x30($sp)
4:
    addu $a0, $s3, $zero
    addu $a1, $s4, $zero
    addiu $s0, $sp, 0x50
    jal TurnJoin
     addu $a2, $s0, $zero
    addu $a0, $fp, $zero
    addu $a1, $s0, $zero
    jal TurnJoin
     addu $a2, $s3, $zero
    lh $v0, 0x1C($sp)
    lw $t4, 0x94($sp)
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    swc1 $f0, 0x0($t4)
    lh $v0, 0x1E($sp)
    lw $t5, 0x9C($sp)
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    swc1 $f0, 0x0($t5)
    lh $v0, 0x20($sp)
    lw $t4, 0x128($sp)
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    swc1 $f0, 0x0($t4)
    lh $v0, 0x16($sp)
    lw $t5, 0x12C($sp)
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    swc1 $f0, 0x0($t5)
    lh $v0, 0x18($sp)
    lw $t4, 0x130($sp)
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    swc1 $f0, 0x0($t4)
    lh $v0, 0x1A($sp)
    lw $t5, 0x134($sp)
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    swc1 $f0, 0x0($t5)
5:
    lw $ra, 0x114($sp)
    lw $fp, 0x110($sp)
    lw $s7, 0x10C($sp)
    lw $s6, 0x108($sp)
    lw $s5, 0x104($sp)
    lw $s4, 0x100($sp)
    lw $s3, 0xFC($sp)
    lw $s2, 0xF8($sp)
    lw $s1, 0xF4($sp)
    lw $s0, 0xF0($sp)
    jr $ra
     addiu $sp, $sp, 0x118
