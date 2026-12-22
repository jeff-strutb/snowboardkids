# Where a computer's rider steers to, and what he does on the way. A course is a
# chain of segments; a rider keeps to a lane of it, and a table made for the
# course may tell him for each segment which way to take, in which lane, and
# whether something is to be done there.

.set noreorder
.set noat
.set nomacro

# @routine 820B9B90 ComputerAim
# WHAT IT DOES: Finds the point a computer's rider steers to: LOOK_AHEAD along his lane from where he is.
# HOW: His place is laid square on to the line of his lane in this segment. From there the ends of the segments are gone through until one
#   lies far enough, and the point found is laid on the line of that segment. On the last segment he steers to the lift. The three
#   questions which way to go follow one another, and each looks at the segment the one before has led to: a turn to the left on to a segment
#   with a way of its own takes two steps at once.
# Entry: the rider. Exit: nothing; the point in aim_x and aim_z.
.section .text.ComputerAim, "ax", @progbits
.globl ComputerAim
ComputerAim:
    addiu $sp, $sp, -0x88
    sw $s4, 0x78($sp)
    addu $s4, $a0, $zero
    sw $ra, 0x80($sp)
    sw $s5, 0x7C($sp)
    sw $s3, 0x74($sp)
    sw $s2, 0x70($sp)
    sw $s1, 0x6C($sp)
    jal SceneMemory
     sw $s0, 0x68($sp)
    lhu $s2, 0xB94($s4)
    addu $a0, $v0, $zero
    lw $v0, 0x3C($a0)
    sll $v1, $s2, 3
    addu $v1, $v1, $s2
    sll $v1, $v1, 2
    addu $v1, $v1, $v0
    lh $v0, 0x0($v1)
    bgez $v0, 2f
     addiu $s5, $a0, 0x30
    lbu $a0, 0x5C($a0)
    jal CourseFactsFind
     nop
    lw $v1, 0x0($v0)
    sw $v1, 0xA7C($s4)
    lw $v0, 0x4($v0)
    j 10f
     sw $v0, 0xA84($s4)
1:
    lw $v0, 0x10($sp)
    mult $v0, $s3
    addu $s1, $v1, $zero
    sra $s0, $v1, 31
    addu $a2, $s0, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    lw $a0, 0x18($sp)
    mult $a0, $s3
    addu $a2, $s0, $zero
    addu $a3, $s1, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $v1, 0x10($sp)
    j 8f
     sw $v1, 0x18($sp)
2:
    addu $a0, $s4, $zero
    addu $a1, $s5, $zero
    sll $s0, $s2, 16
    sra $s0, $s0, 16
    addu $a2, $s0, $zero
    jal ComputerLaneStart
     addiu $a3, $sp, 0x20
    addu $a0, $s4, $zero
    addu $a1, $s5, $zero
    addu $a2, $s0, $zero
    jal ComputerLaneEnd
     addiu $a3, $sp, 0x30
    lw $a0, 0x30($sp)
    lw $v0, 0x434($s4)
    lw $a2, 0x20($sp)
    lw $a3, 0x28($sp)
    subu $v0, $v0, $a2
    sw $v0, 0x50($sp)
    lw $v0, 0x43C($s4)
    lw $a1, 0x38($sp)
    subu $v0, $v0, $a3
    jal DirectionBetween
     sw $v0, 0x58($sp)
    addu $s3, $v0, $zero
    addiu $s1, $sp, 0x50
    addu $a0, $s1, $zero
    subu $a1, $zero, $s3
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    addiu $s0, $sp, 0x40
    jal PointTurnY
     addu $a2, $s0, $zero
    addu $a0, $s0, $zero
    sll $a1, $s3, 16
    sra $a1, $a1, 16
    addu $a2, $s1, $zero
    jal PointTurnY
     sw $zero, 0x40($sp)
    lw $v0, 0x50($sp)
    lw $a0, 0x20($sp)
    lw $v1, 0x58($sp)
    lw $a1, 0x28($sp)
    lui $s3, 0xA0                        # 0x00A00000
    addu $v0, $v0, $a0
    addu $v1, $v1, $a1
    sw $v0, 0x50($sp)
    sw $v1, 0x58($sp)
3:
    addu $a0, $s4, $zero
4:
    addu $a1, $s5, $zero
5:
    sll $a2, $s2, 16
    sra $a2, $a2, 16
    jal ComputerLaneEnd
     addiu $a3, $sp, 0x30
    lw $a0, 0x30($sp)
    lw $v0, 0x50($sp)
    lw $a1, 0x38($sp)
    lw $v1, 0x58($sp)
    subu $a0, $a0, $v0
    subu $a1, $a1, $v1
    sw $a0, 0x10($sp)
    jal LengthFlat
     sw $a1, 0x18($sp)
    addu $v1, $v0, $zero
    slt $v0, $s3, $v1
    bne $v0, $zero, 1b
     sll $v0, $s2, 3
    lw $a2, 0xC($s5)
    addu $v0, $v0, $s2
    sll $v0, $v0, 2
    addu $a1, $v0, $a2
    lh $v0, 0x0($a1)
    bltz $v0, 9f
     addu $a0, $s4, $zero
    lw $a0, 0x28($s4)
    beql $a0, $zero, 3b
     addu $s2, $v0, $zero
    sll $v0, $s2, 2
    addu $v0, $v0, $a0
    lb $v1, 0x0($v0)
    li $v0, -0x1
    bne $v1, $v0, 6f
     sll $v0, $s2, 2
    lh $s2, 0x6($a1)
    sll $v0, $s2, 2
6:
    addu $v0, $v0, $a0
    lb $v0, 0x0($v0)
    bne $v0, $zero, 7f
     sll $v0, $s2, 2
    sll $v0, $s2, 3
    addu $v0, $v0, $s2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    lh $s2, 0x0($v0)
    sll $v0, $s2, 2
7:
    addu $v0, $v0, $a0
    lb $v1, 0x0($v0)
    li $v0, 0x1
    bne $v1, $v0, 4b
     addu $a0, $s4, $zero
    sll $v0, $s2, 3
    addu $v0, $v0, $s2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    lh $s2, 0x4($v0)
    j 5b
     addu $a1, $s5, $zero
8:
    addu $a0, $s4, $zero
9:
    addu $a1, $s5, $zero
    sll $a2, $s2, 16
    sra $a2, $a2, 16
    lw $v0, 0x10($sp)
    lw $t0, 0x50($sp)
    lw $v1, 0x18($sp)
    lw $t1, 0x58($sp)
    addiu $a3, $sp, 0x20
    addu $v0, $v0, $t0
    addu $v1, $v1, $t1
    sw $v0, 0x10($sp)
    jal ComputerLaneStart
     sw $v1, 0x18($sp)
    lw $a2, 0x20($sp)
    lw $a0, 0x30($sp)
    lw $a3, 0x28($sp)
    lw $v0, 0x10($sp)
    lw $v1, 0x18($sp)
    lw $a1, 0x38($sp)
    subu $v0, $v0, $a2
    subu $v1, $v1, $a3
    sw $v0, 0x10($sp)
    jal DirectionBetween
     sw $v1, 0x18($sp)
    addu $s3, $v0, $zero
    addiu $a0, $sp, 0x10
    subu $a1, $zero, $s3
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    addiu $s0, $sp, 0x40
    jal PointTurnY
     addu $a2, $s0, $zero
    addu $a0, $s0, $zero
    sll $a1, $s3, 16
    sra $a1, $a1, 16
    addiu $a2, $sp, 0x10
    jal PointTurnY
     sw $zero, 0x40($sp)
    lw $v1, 0x10($sp)
    lw $a0, 0x20($sp)
    lw $v0, 0x18($sp)
    lw $a1, 0x28($sp)
    addu $v1, $v1, $a0
    addu $v0, $v0, $a1
    sw $v1, 0x10($sp)
    sw $v0, 0x18($sp)
    sw $v1, 0xA7C($s4)
    lw $v0, 0x18($sp)
    sw $v0, 0xA84($s4)
10:
    lw $ra, 0x80($sp)
    lw $s5, 0x7C($sp)
    lw $s4, 0x78($sp)
    lw $s3, 0x74($sp)
    lw $s2, 0x70($sp)
    lw $s1, 0x6C($sp)
    lw $s0, 0x68($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 820B9EF0 ComputerLaneEnd
# WHAT IT DOES: Gives the point where a rider's lane leaves a segment.
# HOW: With the course's table the lane is the one it names; where the table turns off, the point is taken across the start of the segment
#   turned to. Without the table each rider has a lane of his own by his number. A lane below 0 lies on the other side.
# Entry: the rider, the ground, the segment, where to put the point. Exit: nothing; x and z there, y not touched.
.section .text.ComputerLaneEnd, "ax", @progbits
.globl ComputerLaneEnd
ComputerLaneEnd:
    addu $t0, $a1, $zero
    lw $a1, 0x28($a0)
    beq $a1, $zero, 13f
     addu $t1, $zero, $zero
    sll $v0, $a2, 16
    sra $a0, $v0, 16
    sll $v0, $a0, 2
    addu $v0, $v0, $a1
    lb $v1, 0x0($v0)
    lbu $t1, 0x2($v0)
    beql $v1, $zero, 6f
     sll $v0, $t1, 24
    bgtz $v1, 1f
     li $v0, 0x1
    li $v0, -0x1
    beq $v1, $v0, 2f
     sll $v0, $a0, 3
    j 25f
     nop
1:
    beq $v1, $v0, 9f
     sll $v0, $a0, 3
    j 25f
     nop
2:
    lw $a1, 0xC($t0)
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v0, $v0, $a1
    lhu $v1, 0x6($v0)
    sll $v0, $t1, 24
    sra $a2, $v0, 24
    bltz $a2, 4f
     sll $v1, $v1, 16
    sra $v1, $v1, 16
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $t1, $v0, 2
    addu $a0, $t1, $a1
    lhu $v1, 0x1E($a0)
    lw $a1, 0x4($t0)
    lhu $a0, 0x1C($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v1, 0x0($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a0, 0x0($v0)
    subu $v1, $v1, $a0
    mult $v1, $a2
    mflo $v0
    nop
    nop
    bltzl $v0, 3f
     addiu $v0, $v0, 0x1F
3:
    sra $v0, $v0, 5
    addu $v0, $v0, $a0
    sll $v0, $v0, 16
    sw $v0, 0x0($a3)
    lw $v1, 0xC($t0)
    addu $v1, $t1, $v1
    lhu $a0, 0x1E($v1)
    lw $a1, 0x4($t0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    lhu $a0, 0x1C($v1)
    j 22f
     sll $v0, $v0, 1
4:
    sra $v1, $v1, 16
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $t2, $v0, 2
    addu $a0, $t2, $a1
    lhu $v1, 0x1A($a0)
    lw $a1, 0x4($t0)
    lhu $a0, 0x1C($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v1, 0x0($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a0, 0x0($v0)
    subu $v0, $zero, $t1
    sll $v0, $v0, 24
    sra $a2, $v0, 24
    subu $v1, $v1, $a0
    mult $v1, $a2
    mflo $v0
    nop
    nop
    bltzl $v0, 5f
     addiu $v0, $v0, 0x1F
5:
    sra $v0, $v0, 5
    addu $v0, $v0, $a0
    sll $v0, $v0, 16
    sw $v0, 0x0($a3)
    lw $v1, 0xC($t0)
    addu $v1, $t2, $v1
    lhu $a0, 0x1A($v1)
    lw $a1, 0x4($t0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    lhu $a0, 0x1C($v1)
    j 22f
     sll $v0, $v0, 1
6:
    sra $a2, $v0, 24
    bltz $a2, 8f
     sll $v0, $a0, 3
    lw $v1, 0xC($t0)
    addu $v0, $v0, $a0
    sll $t1, $v0, 2
    addu $v1, $t1, $v1
    lhu $a0, 0x18($v1)
    lw $a1, 0x4($t0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    lhu $a0, 0x16($v1)
    addu $v0, $v0, $a1
    lh $v1, 0x0($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a0, 0x0($v0)
    subu $v1, $v1, $a0
    mult $v1, $a2
    mflo $v0
    nop
    nop
    bltzl $v0, 7f
     addiu $v0, $v0, 0x1F
7:
    sra $v0, $v0, 5
    addu $v0, $v0, $a0
    sll $v0, $v0, 16
    sw $v0, 0x0($a3)
    lw $v1, 0xC($t0)
    addu $v1, $t1, $v1
    j 21f
     lhu $a0, 0x18($v1)
8:
    lw $v1, 0xC($t0)
    addu $v0, $v0, $a0
    sll $t2, $v0, 2
    addu $v1, $t2, $v1
    lhu $a0, 0x14($v1)
    lw $a1, 0x4($t0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    lhu $a0, 0x16($v1)
    j 19f
     sll $v0, $v0, 1
9:
    lw $a1, 0xC($t0)
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v0, $v0, $a1
    lhu $v1, 0x4($v0)
    sll $v0, $t1, 24
    sra $a2, $v0, 24
    bltz $a2, 11f
     sll $v1, $v1, 16
    sra $v1, $v1, 16
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $t1, $v0, 2
    addu $a0, $t1, $a1
    lhu $v1, 0x1E($a0)
    lw $a1, 0x4($t0)
    lhu $a0, 0x1C($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v1, 0x0($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a0, 0x0($v0)
    subu $v1, $v1, $a0
    mult $v1, $a2
    mflo $v0
    nop
    nop
    bltzl $v0, 10f
     addiu $v0, $v0, 0x1F
10:
    sra $v0, $v0, 5
    addu $v0, $v0, $a0
    sll $v0, $v0, 16
    sw $v0, 0x0($a3)
    lw $v1, 0xC($t0)
    addu $v1, $t1, $v1
    lhu $a0, 0x1E($v1)
    lw $a1, 0x4($t0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    lhu $a0, 0x1C($v1)
    j 22f
     sll $v0, $v0, 1
11:
    sra $v1, $v1, 16
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $t2, $v0, 2
    addu $a0, $t2, $a1
    lhu $v1, 0x1A($a0)
    lw $a1, 0x4($t0)
    lhu $a0, 0x1C($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v1, 0x0($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a0, 0x0($v0)
    subu $v0, $zero, $t1
    sll $v0, $v0, 24
    sra $a2, $v0, 24
    subu $v1, $v1, $a0
    mult $v1, $a2
    mflo $v0
    nop
    nop
    bltzl $v0, 12f
     addiu $v0, $v0, 0x1F
12:
    sra $v0, $v0, 5
    addu $v0, $v0, $a0
    sll $v0, $v0, 16
    sw $v0, 0x0($a3)
    lw $v1, 0xC($t0)
    addu $v1, $t2, $v1
    lhu $a0, 0x1A($v1)
    lw $a1, 0x4($t0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    lhu $a0, 0x1C($v1)
    j 22f
     sll $v0, $v0, 1
13:
    lbu $a0, 0xBB8($a0)
    li $v0, 0x1
    beql $a0, $v0, 14f
     li $t1, 0x3
14:
    li $v0, 0x2
    beql $a0, $v0, 15f
     li $t1, -0xA
15:
    li $v0, 0x3
    beql $a0, $v0, 16f
     li $t1, 0xA
16:
    sll $v0, $t1, 24
    sra $t2, $v0, 24
    bltz $t2, 18f
     sll $v1, $a2, 16
    sra $v1, $v1, 16
    lw $a0, 0xC($t0)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $a2, $v0, 2
    addu $a0, $a2, $a0
    lhu $v1, 0x18($a0)
    lw $a1, 0x4($t0)
    lhu $a0, 0x16($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v1, 0x0($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a0, 0x0($v0)
    subu $v1, $v1, $a0
    mult $v1, $t2
    mflo $v0
    nop
    nop
    bltzl $v0, 17f
     addiu $v0, $v0, 0x1F
17:
    sra $v0, $v0, 5
    addu $v0, $v0, $a0
    sll $v0, $v0, 16
    sw $v0, 0x0($a3)
    lw $v1, 0xC($t0)
    addu $v1, $a2, $v1
    lhu $a0, 0x18($v1)
    lw $a1, 0x4($t0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    lhu $a0, 0x16($v1)
    addu $v0, $v0, $a1
    lh $v1, 0x4($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a0, 0x4($v0)
    subu $v1, $v1, $a0
    mult $v1, $t2
    mflo $v0
    j 23f
     nop
18:
    sra $v1, $v1, 16
    lw $a0, 0xC($t0)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $t2, $v0, 2
    addu $a0, $t2, $a0
    lhu $v1, 0x14($a0)
    lw $a1, 0x4($t0)
    lhu $a0, 0x16($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
19:
    addu $v0, $v0, $a1
    lh $v1, 0x0($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a0, 0x0($v0)
    subu $v0, $zero, $t1
    sll $v0, $v0, 24
    sra $a2, $v0, 24
    subu $v1, $v1, $a0
    mult $v1, $a2
    mflo $v0
    nop
    nop
    bltzl $v0, 20f
     addiu $v0, $v0, 0x1F
20:
    sra $v0, $v0, 5
    addu $v0, $v0, $a0
    sll $v0, $v0, 16
    sw $v0, 0x0($a3)
    lw $v1, 0xC($t0)
    addu $v1, $t2, $v1
    lhu $a0, 0x14($v1)
21:
    lw $a1, 0x4($t0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    lhu $a0, 0x16($v1)
22:
    addu $v0, $v0, $a1
    lh $v1, 0x4($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a0, 0x4($v0)
    subu $v1, $v1, $a0
    mult $v1, $a2
    mflo $v0
    nop
    nop
23:
    bltzl $v0, 24f
     addiu $v0, $v0, 0x1F
24:
    sra $v0, $v0, 5
    addu $v0, $v0, $a0
    sll $v0, $v0, 16
    sw $v0, 0x8($a3)
25:
    jr $ra
     nop

# @routine 820BA4B8 ComputerLaneStart
# WHAT IT DOES: Gives the point where a rider's lane enters a segment.
# HOW: The lane is the one the course's table names, or without the table the rider's own.
# Entry: the rider, the ground, the segment, where to put the point. Exit: nothing; x and z there, y not touched.
.section .text.ComputerLaneStart, "ax", @progbits
.globl ComputerLaneStart
ComputerLaneStart:
    addu $t1, $a1, $zero
    lw $a1, 0x28($a0)
    addu $t0, $zero, $zero
    beq $a1, $zero, 1f
     addu $v1, $a2, $zero
    sll $v0, $a2, 16
    sra $v0, $v0, 14
    addu $v0, $v0, $a1
    lbu $t0, 0x1($v0)
    j 5f
     sll $v0, $t0, 24
1:
    lbu $a0, 0xBB8($a0)
    li $v0, 0x1
    beql $a0, $v0, 2f
     li $t0, 0x3
2:
    li $v0, 0x2
    beql $a0, $v0, 3f
     li $t0, -0xA
3:
    li $v0, 0x3
    beql $a0, $v0, 4f
     li $t0, 0xA
4:
    sll $v0, $t0, 24
5:
    sra $a2, $v0, 24
    bltz $a2, 7f
     sll $v1, $v1, 16
    sra $v1, $v1, 16
    lw $a0, 0xC($t1)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $t0, $v0, 2
    addu $a0, $t0, $a0
    lhu $v1, 0x1E($a0)
    lw $a1, 0x4($t1)
    lhu $a0, 0x1C($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v1, 0x0($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a0, 0x0($v0)
    subu $v1, $v1, $a0
    mult $v1, $a2
    mflo $v0
    nop
    nop
    bltzl $v0, 6f
     addiu $v0, $v0, 0x1F
6:
    sra $v0, $v0, 5
    addu $v0, $v0, $a0
    sll $v0, $v0, 16
    sw $v0, 0x0($a3)
    lw $v1, 0xC($t1)
    addu $v1, $t0, $v1
    j 9f
     lhu $a0, 0x1E($v1)
7:
    sra $v1, $v1, 16
    lw $a0, 0xC($t1)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $t2, $v0, 2
    addu $a0, $t2, $a0
    lhu $v1, 0x1A($a0)
    lw $a1, 0x4($t1)
    lhu $a0, 0x1C($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v1, 0x0($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a0, 0x0($v0)
    subu $v0, $zero, $t0
    sll $v0, $v0, 24
    sra $a2, $v0, 24
    subu $v1, $v1, $a0
    mult $v1, $a2
    mflo $v0
    nop
    nop
    bltzl $v0, 8f
     addiu $v0, $v0, 0x1F
8:
    sra $v0, $v0, 5
    addu $v0, $v0, $a0
    sll $v0, $v0, 16
    sw $v0, 0x0($a3)
    lw $v1, 0xC($t1)
    addu $v1, $t2, $v1
    lhu $a0, 0x1A($v1)
9:
    lw $a1, 0x4($t1)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    lhu $a0, 0x1C($v1)
    addu $v0, $v0, $a1
    lh $v1, 0x4($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a0, 0x4($v0)
    subu $v1, $v1, $a0
    mult $v1, $a2
    mflo $v0
    nop
    nop
    bltzl $v0, 10f
     addiu $v0, $v0, 0x1F
10:
    sra $v0, $v0, 5
    addu $v0, $v0, $a0
    sll $v0, $v0, 16
    jr $ra
     sw $v0, 0x8($a3)

# @routine 820BA694 ComputerChooseDeed
# WHAT IT DOES: Tells what a computer's rider is to do now: the deed the course's table has for this place, the use of what he holds, or nothing.
# HOW: A deed counts once he is within six times top_speed of the segment's end, measured square to the line across it. Else, when he holds
#   something ready, chance decides in each frame whether it is used: by the course, or 3 times in 4 in a race with a boss. One who cannot
#   be chosen in the menu always uses it. In the lesson nothing is used.
# Entry: the rider. Exit: the deed, 0 for none; item_decided is 1 once the item's use is settled.
.section .text.ComputerChooseDeed, "ax", @progbits
.globl ComputerChooseDeed
ComputerChooseDeed:
    addiu $sp, $sp, -0x38
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x30($sp)
    jal SceneMemory
     sw $s1, 0x2C($sp)
    lw $v1, 0x28($s0)
    beq $v1, $zero, 5f
     addu $s1, $v0, $zero
    lhu $a0, 0xB94($s0)
    sll $v0, $a0, 2
    addu $v0, $v0, $v1
    lb $v0, 0x3($v0)
    beq $v0, $zero, 5f
     sll $v1, $a0, 3
    lw $v0, 0x3C($s1)
    addu $v1, $v1, $a0
    sll $v1, $v1, 2
    addu $v1, $v1, $v0
    lhu $a0, 0x14($v1)
    lw $a1, 0x34($s1)
    lhu $v1, 0x18($v1)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a2, 0x0($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x0($v0)
    subu $a2, $a2, $v0
    sw $a2, 0x10($sp)
    lhu $v0, 0xB94($s0)
    lw $a0, 0x3C($s1)
    sll $v1, $v0, 3
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    addu $v1, $v1, $a0
    lhu $a0, 0x14($v1)
    lw $a1, 0x34($s1)
    mult $a2, $a2
    mflo $a2
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    lhu $a0, 0x18($v1)
    addu $v0, $v0, $a1
    lh $v1, 0x4($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x4($v0)
    subu $v1, $v1, $v0
    mult $v1, $v1
    mflo $v0
    sw $v1, 0x18($sp)
    addu $a2, $a2, $v0
    addu $a1, $a2, $zero
    jal SquareRootLong
     sra $a0, $a2, 31
    lw $a1, 0x10($sp)
    addu $v1, $v0, $zero
    sll $a1, $a1, 13
    div $zero, $a1, $v1
    bne $v1, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v1, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 2f
     nop
    break 6
2:
    mflo $a1
    lw $t0, 0x18($sp)
    sll $t0, $t0, 13
    div $zero, $t0, $v1
    bne $v1, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v1, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t0, $at, 4f
     nop
    break 6
4:
    mflo $t0
    lhu $v1, 0xB94($s0)
    lw $a0, 0x3C($s1)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    lhu $v1, 0x14($v0)
    lw $a0, 0x34($s1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $v0, 0x0($v0)
    lw $t2, 0x434($s0)
    sll $v0, $v0, 16
    subu $t2, $t2, $v0
    sw $t2, 0x10($sp)
    lhu $v1, 0xB94($s0)
    lw $a0, 0x3C($s1)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    lhu $v1, 0x14($v0)
    lw $a0, 0x34($s1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    lh $a0, 0x4($v0)
    lw $t1, 0x43C($s0)
    sll $a0, $a0, 16
    subu $t1, $t1, $a0
    addu $v1, $t1, $zero
    sra $v0, $t1, 31
    sll $a1, $a1, 16
    sra $a3, $a1, 16
    sra $a2, $a1, 31
    multu $a3, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $a3, $v0
    mflo $t3
    nop
    nop
    mult $v1, $a2
    mflo $a2
    sll $t0, $t0, 16
    sra $t0, $t0, 16
    subu $t0, $zero, $t0
    mult $t0, $t2
    sw $t1, 0x18($sp)
    addu $a0, $a0, $t3
    mfhi $t4
    mflo $t5
    sw $t4, 0x20($sp)
    sw $t5, 0x24($sp)
    lw $t4, 0x20($sp)
    lw $t5, 0x24($sp)
    addu $a0, $a0, $a2
    li $a2, 0x0
    li $a3, 0x2000
    addu $t5, $t5, $a1
    sltu $v0, $t5, $a1
    addu $t4, $t4, $a0
    addu $t4, $t4, $v0
    addu $a0, $t4, $zero
    jal __divdi3
     addu $a1, $t5, $zero
    lw $a0, 0xAA8($s0)
    subu $v1, $zero, $v1
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    slt $v0, $v1, $v0
    beq $v0, $zero, 5f
     nop
    lhu $v0, 0xB94($s0)
    lw $v1, 0x28($s0)
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    j 9f
     lb $v0, 0x3($v0)
5:
    lbu $v0, 0xBDE($s0)
    andi $v0, $v0, 0x8
    beql $v0, $zero, 6f
     sb $zero, 0xBE5($s0)
6:
    lbu $v0, 0x86($s1)
    beq $v0, $zero, 7f
     li $v0, 0x9
    lbu $v0, 0xBE5($s0)
    bne $v0, $zero, 9f
     addu $v0, $zero, $zero
    lbu $v0, 0xBDE($s0)
    andi $v0, $v0, 0x8
    beq $v0, $zero, 9f
     addu $v0, $zero, $zero
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    sltiu $v0, $v0, 0xC0
    beql $v0, $zero, 9f
     addu $v0, $zero, $zero
    j 8f
     li $v0, 0x1
7:
    lbu $v1, 0x7A($s1)
    beq $v1, $v0, 9f
     addu $v0, $zero, $zero
    lbu $v0, 0xBE5($s0)
    bne $v0, $zero, 9f
     addu $v0, $zero, $zero
    lbu $v0, 0xBDE($s0)
    andi $v0, $v0, 0x8
    beq $v0, $zero, 9f
     addu $v0, $zero, $zero
    jal RandomNext
     nop
    lbu $v1, 0x5C($s1)
    lui $at, %hi(computer_item_odds)
    addu $at, $at, $v1
    lbu $v1, %lo(computer_item_odds)($at)
    andi $v0, $v0, 0xFF
    sltu $v0, $v0, $v1
    bne $v0, $zero, 8f
     li $v0, 0x1
    lbu $v0, 0xBB9($s0)
    sltiu $v0, $v0, 0x6
    bnel $v0, $zero, 9f
     addu $v0, $zero, $zero
    li $v0, 0x1
8:
    sb $v0, 0xBE5($s0)
    li $v0, 0x8
9:
    lw $ra, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38
