# The course's segments: how far along one a point lies, and the point on the
# racing line a rider should make for next.

.set noreorder
.set noat
.set nomacro

# @routine 800813F8 SegmentAlongGet
# WHAT IT DOES: Says how far along a segment a point lies.
# HOW: Turns the way from the segment's first corner to the point by the
#   segment's angle and keeps the part along it. Corners are kept 17 bits down.
# Entry: at, the segment; x, z, the point. Exit: the distance; the angle's sine
#   and cosine stay in segment_sine and segment_cosine.
.section .text.SegmentAlongGet, "ax", @progbits
.globl SegmentAlongGet
SegmentAlongGet:
    sll $t6, $a0, 3
    lui $t7, %hi(ground_cells)
    lw $t7, %lo(ground_cells)($t7)
    addiu $sp, $sp, -0x40
    subu $t6, $t6, $a0
    sll $a3, $t6, 2
    sw $ra, 0x14($sp)
    sw $a0, 0x40($sp)
    addu $v0, $t7, $a3
    lh $t9, 0x10($v0)
    lui $t8, %hi(ground_points)
    sll $t0, $t9, 2
    lw $t8, %lo(ground_points)($t8)
    subu $t0, $t0, $t9
    sll $t0, $t0, 1
    addu $v1, $t8, $t0
    lh $t1, 0x0($v1)
    nop
    sll $t2, $t1, 17
    subu $t3, $a1, $t2
    sw $t3, 0x38($sp)
    lh $t4, 0x4($v1)
    nop
    sll $t5, $t4, 17
    subu $t6, $a2, $t5
    sw $t6, 0x34($sp)
    lh $a0, 0x12($v0)
    jal Sine
     sw $a3, 0x1C($sp)
    lui $t7, %hi(ground_cells)
    lw $a3, 0x1C($sp)
    lw $t7, %lo(ground_cells)($t7)
    lui $at, %hi(segment_sine)
    sw $v0, %lo(segment_sine)($at)
    addu $t9, $t7, $a3
    lh $a0, 0x12($t9)
    jal Cosine
     nop
    lui $t8, %hi(segment_sine)
    lw $t8, %lo(segment_sine)($t8)
    lw $a3, 0x38($sp)
    lui $at, %hi(segment_cosine)
    subu $a1, $zero, $t8
    sw $v0, %lo(segment_cosine)($at)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lui $t2, %hi(segment_cosine)
    lw $a1, %lo(segment_cosine)($t2)
    lw $a3, 0x34($sp)
    sw $v0, 0x20($sp)
    sw $v1, 0x24($sp)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t5, 0x24($sp)
    lw $t4, 0x20($sp)
    addu $a1, $v1, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x40
    jr $ra
     move $v0, $v1

# @routine 80081508 SegmentCornerGet
# WHAT IT DOES: Gives a segment's first corner and the way it faces.
# HOW: The corner is scaled up by 17 bits, the angle's sign is turned.
# Entry: at, the segment; x, y, z, angle, where to put them. Exit: nothing.
.section .text.SegmentCornerGet, "ax", @progbits
.globl SegmentCornerGet
SegmentCornerGet:
    lui $t0, %hi(ground_cells)
    addiu $t0, $t0, %lo(ground_cells)
    sll $v0, $a0, 3
    lw $t7, 0x0($t0)
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $t8, $t7, $v0
    lh $t9, 0x10($t8)
    li $t1, 0x6
    multu $t9, $t1
    lui $v1, %hi(ground_points)
    addiu $v1, $v1, %lo(ground_points)
    lw $t6, 0x0($v1)
    mflo $t2
    addu $t3, $t6, $t2
    lh $t4, 0x0($t3)
    nop
    sll $t5, $t4, 17
    sw $t5, 0x0($a1)
    lw $t8, 0x0($t0)
    lw $t7, 0x0($v1)
    addu $t9, $t8, $v0
    lh $t6, 0x10($t9)
    nop
    multu $t6, $t1
    mflo $t2
    addu $t3, $t7, $t2
    lh $t4, 0x2($t3)
    nop
    sll $t5, $t4, 17
    sw $t5, 0x0($a2)
    lw $t9, 0x0($t0)
    lw $t8, 0x0($v1)
    addu $t6, $t9, $v0
    lh $t7, 0x10($t6)
    nop
    multu $t7, $t1
    mflo $t2
    addu $t3, $t8, $t2
    lh $t4, 0x4($t3)
    nop
    sll $t5, $t4, 17
    sw $t5, 0x0($a3)
    lw $t9, 0x0($t0)
    lw $t2, 0x10($sp)
    addu $t6, $t9, $v0
    lh $t7, 0x12($t6)
    nop
    subu $t8, $zero, $t7
    jr $ra
     sh $t8, 0x0($t2)

# @routine 800815D4 SegmentAimFind
# WHAT IT DOES: Finds the point ahead a computer rider steers for.
# HOW: Steps LOOK_AHEAD further along the segment (forward in the stretch that
#   the course's record names and in two segments of course 3, else the other
#   way), finds the segment that point is in, and there moves it sideways to
#   the line ComputerLaneFollow gives. In the end segment it is a fixed point.
# Entry: at, x, z, the rider's segment and place; out_x, out_z, where to put
#   the point; line, side, handed to ComputerLaneFollow. Exit: nothing.
.section .text.SegmentAimFind, "ax", @progbits
.globl SegmentAimFind
SegmentAimFind:
    lui $t1, %hi(course)
    addiu $t1, $t1, %lo(course)
    lh $t6, 0x0($t1)
    li $t2, 0x48
    multu $t6, $t2
    lui $v1, %hi(course_info)
    addiu $v1, $v1, %lo(course_info)
    addiu $sp, $sp, -0x68
    sw $s0, 0x18($sp)
    sll $v0, $a0, 3
    move $s0, $a3
    sw $ra, 0x1C($sp)
    sw $a0, 0x68($sp)
    sw $a1, 0x6C($sp)
    sw $a2, 0x70($sp)
    subu $v0, $v0, $a0
    mflo $t7
    addu $t0, $v1, $t7
    lh $t9, 0x0($t0)
    lui $t3, %hi(ground_cells)
    beq $a0, $t9, 5f
     nop
    lw $t3, %lo(ground_cells)($t3)
    sll $v0, $v0, 2
    addu $t4, $t3, $v0
    lh $a0, 0x12($t4)
    jal Sine
     sw $v0, 0x34($sp)
    lui $t5, %hi(ground_cells)
    lw $t5, %lo(ground_cells)($t5)
    lw $t6, 0x34($sp)
    lui $at, %hi(segment_sine)
    sw $v0, %lo(segment_sine)($at)
    addu $t7, $t5, $t6
    lh $a0, 0x12($t7)
    jal Cosine
     nop
    lui $t9, %hi(ground_cells)
    lw $t9, %lo(ground_cells)($t9)
    lw $t8, 0x34($sp)
    lui $at, %hi(segment_cosine)
    sw $v0, %lo(segment_cosine)($at)
    addu $t3, $t9, $t8
    lh $t4, 0x10($t3)
    lui $t6, %hi(ground_points)
    sll $t5, $t4, 2
    lw $t6, %lo(ground_points)($t6)
    subu $t5, $t5, $t4
    sll $t5, $t5, 1
    addu $t0, $t6, $t5
    lh $t9, 0x0($t0)
    lh $t4, 0x4($t0)
    lui $t5, %hi(segment_sine)
    lw $t7, 0x6C($sp)
    lw $t3, 0x70($sp)
    lw $t5, %lo(segment_sine)($t5)
    sll $t8, $t9, 17
    sll $t6, $t4, 17
    subu $a3, $t7, $t8
    subu $t1, $t3, $t6
    subu $a1, $zero, $t5
    sra $a0, $a1, 31
    sw $t1, 0x5C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lui $t7, %hi(segment_cosine)
    lw $a1, %lo(segment_cosine)($t7)
    lw $a3, 0x5C($sp)
    sw $v0, 0x40($sp)
    sw $v1, 0x44($sp)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x44($sp)
    lw $t8, 0x40($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lui $a0, %hi(course)
    lh $a0, %lo(course)($a0)
    lui $t3, %hi(course_info)
    sll $t4, $a0, 3
    addu $t4, $t4, $a0
    sll $t4, $t4, 3
    addiu $t3, $t3, %lo(course_info)
    addu $t0, $t4, $t3
    lw $t2, 0x68($sp)
    lh $t6, 0x38($t0)
    move $t1, $v1
    slt $at, $t2, $t6
    bne $at, $zero, 1f
     li $at, 0x3
    lh $t5, 0x3A($t0)
    lui $t7, %hi(segment_sine)
    slt $at, $t5, $t2
    bne $at, $zero, 1f
     li $at, 0x3
    lw $t7, %lo(segment_sine)($t7)
    lui $at, 0xC0                        # 0x00C00000
    addu $a3, $v1, $at
    sra $a2, $a3, 31
    subu $a1, $zero, $t7
    sra $a0, $a1, 31
    sw $a2, 0x28($sp)
    jal __ll_mul
     sw $a3, 0x2C($sp)
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v1, 0x0($s0)
    lui $t3, %hi(segment_cosine)
    lw $a1, %lo(segment_cosine)($t3)
    lw $a3, 0x2C($sp)
    lw $a2, 0x28($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a3, 0x78($sp)
    b 4f
     sw $v1, 0x0($a3)
    li $at, 0x3
1:
    bne $a0, $at, 3f
     lui $t8, %hi(segment_sine)
    li $at, 0x11D
    beq $t2, $at, 2f
     lui $t7, %hi(segment_sine)
    li $at, 0x11E
    bne $t2, $at, 3f
     nop
2:
    lw $t7, %lo(segment_sine)($t7)
    lui $at, 0xC0                        # 0x00C00000
    addu $a3, $t1, $at
    sra $a2, $a3, 31
    subu $a1, $zero, $t7
    sra $a0, $a1, 31
    sw $a2, 0x28($sp)
    jal __ll_mul
     sw $a3, 0x2C($sp)
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v1, 0x0($s0)
    lui $t3, %hi(segment_cosine)
    lw $a1, %lo(segment_cosine)($t3)
    lw $a3, 0x2C($sp)
    lw $a2, 0x28($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a3, 0x78($sp)
    b 4f
     sw $v1, 0x0($a3)
3:
    lw $t8, %lo(segment_sine)($t8)
    lui $at, 0xFF40                      # 0xFF400000
    addu $a3, $t1, $at
    sra $a2, $a3, 31
    subu $a1, $zero, $t8
    sra $a0, $a1, 31
    sw $a2, 0x28($sp)
    jal __ll_mul
     sw $a3, 0x2C($sp)
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v1, 0x0($s0)
    lui $t9, %hi(segment_cosine)
    lw $a1, %lo(segment_cosine)($t9)
    lw $a3, 0x2C($sp)
    lw $a2, 0x28($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a3, 0x78($sp)
    nop
    sw $v1, 0x0($a3)
4:
    lui $v0, %hi(ground_cells)
    addiu $v0, $v0, %lo(ground_cells)
    lw $t1, 0x34($sp)
    lw $t6, 0x0($v0)
    li $t0, 0x6
    addu $t7, $t6, $t1
    lh $t5, 0x10($t7)
    lui $v1, %hi(ground_points)
    multu $t5, $t0
    addiu $v1, $v1, %lo(ground_points)
    lw $t4, 0x0($v1)
    lw $t7, 0x0($s0)
    mflo $t9
    addu $t3, $t4, $t9
    lh $t8, 0x0($t3)
    nop
    sll $t6, $t8, 17
    addu $t5, $t7, $t6
    sw $t5, 0x0($s0)
    lw $t9, 0x0($v0)
    lw $t4, 0x0($v1)
    addu $t3, $t9, $t1
    lh $t8, 0x10($t3)
    lw $t3, 0x0($a3)
    multu $t8, $t0
    mflo $t7
    addu $t6, $t4, $t7
    lh $t5, 0x4($t6)
    nop
    sll $t9, $t5, 17
    addu $a2, $t3, $t9
    sw $a2, 0x0($a3)
    lw $a1, 0x0($s0)
    lw $a0, 0x68($sp)
    jal GroundCellFind
     nop
    sll $t7, $v0, 16
    sra $t6, $t7, 16
    sll $t5, $t6, 3
    lui $t4, %hi(ground_cells)
    lw $t4, %lo(ground_cells)($t4)
    subu $t5, $t5, $t6
    sll $t5, $t5, 2
    sh $v0, 0x52($sp)
    addu $t3, $t4, $t5
    lh $a0, 0x12($t3)
    jal Sine
     nop
    lh $a1, 0x52($sp)
    lui $t8, %hi(ground_cells)
    sll $t9, $a1, 3
    lw $t8, %lo(ground_cells)($t8)
    subu $t9, $t9, $a1
    lui $at, %hi(segment_sine)
    sll $a1, $t9, 2
    sw $v0, %lo(segment_sine)($at)
    addu $t7, $t8, $a1
    lh $a0, 0x12($t7)
    jal Cosine
     sw $a1, 0x3C($sp)
    lui $t6, %hi(ground_cells)
    lw $t6, %lo(ground_cells)($t6)
    lw $t4, 0x3C($sp)
    lui $at, %hi(segment_cosine)
    sw $v0, %lo(segment_cosine)($at)
    addu $t5, $t6, $t4
    lh $t3, 0x10($t5)
    lui $t8, %hi(ground_points)
    sll $t9, $t3, 2
    lw $t8, %lo(ground_points)($t8)
    subu $t9, $t9, $t3
    sll $t9, $t9, 1
    addu $a3, $t8, $t9
    lw $t5, 0x78($sp)
    lh $t6, 0x0($a3)
    lh $t8, 0x4($a3)
    lw $t7, 0x0($s0)
    lw $t3, 0x0($t5)
    sll $t4, $t6, 17
    sll $t9, $t8, 17
    lw $a0, 0x7C($sp)
    lh $a1, 0x52($sp)
    lw $a2, 0x80($sp)
    subu $t2, $t7, $t4
    subu $t1, $t3, $t9
    sw $t1, 0x5C($sp)
    jal ComputerLaneFollow
     sw $t2, 0x60($sp)
    lui $t6, %hi(segment_sine)
    lw $t6, %lo(segment_sine)($t6)
    lw $a3, 0x60($sp)
    subu $a1, $zero, $t6
    sw $v0, 0x54($sp)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lui $t4, %hi(segment_cosine)
    lw $a1, %lo(segment_cosine)($t4)
    lw $a3, 0x5C($sp)
    sw $v0, 0x40($sp)
    sw $v1, 0x44($sp)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x44($sp)
    lw $t8, 0x40($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lw $a3, 0x54($sp)
    lui $t3, %hi(segment_cosine)
    lw $a1, %lo(segment_cosine)($t3)
    sra $a2, $a3, 31
    sw $v1, 0x58($sp)
    sw $a2, 0x28($sp)
    sw $a3, 0x2C($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lui $t7, %hi(segment_sine)
    lw $t7, %lo(segment_sine)($t7)
    lw $a3, 0x58($sp)
    subu $a1, $zero, $t7
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    sra $a0, $a1, 31
    sw $v0, 0x40($sp)
    sw $v1, 0x44($sp)
    jal __ll_mul
     sw $a3, 0x24($sp)
    lw $t5, 0x44($sp)
    lw $t4, 0x40($sp)
    addu $a1, $v1, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    sw $v1, 0x0($s0)
    lui $t8, %hi(segment_sine)
    lw $a1, %lo(segment_sine)($t8)
    lw $a3, 0x2C($sp)
    lw $a2, 0x28($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lui $t9, %hi(segment_cosine)
    lw $a1, %lo(segment_cosine)($t9)
    lw $a2, 0x20($sp)
    lw $a3, 0x24($sp)
    sw $v0, 0x40($sp)
    sw $v1, 0x44($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t7, 0x44($sp)
    lw $t6, 0x40($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lw $a1, 0x78($sp)
    lw $a0, 0x3C($sp)
    lui $t3, %hi(ground_cells)
    sw $v1, 0x0($a1)
    lw $t3, %lo(ground_cells)($t3)
    lui $t5, %hi(ground_points)
    addu $t8, $t3, $a0
    lh $t9, 0x10($t8)
    lw $t5, %lo(ground_points)($t5)
    sll $t6, $t9, 2
    subu $t6, $t6, $t9
    sll $t6, $t6, 1
    addu $t7, $t5, $t6
    lh $t4, 0x0($t7)
    lw $t8, 0x0($s0)
    sll $t3, $t4, 17
    addu $t9, $t8, $t3
    sw $t9, 0x0($s0)
    lui $t6, %hi(ground_cells)
    lw $t6, %lo(ground_cells)($t6)
    lui $t5, %hi(ground_points)
    addu $t7, $t6, $a0
    lh $t4, 0x10($t7)
    lw $t5, %lo(ground_points)($t5)
    sll $t8, $t4, 2
    subu $t8, $t8, $t4
    sll $t8, $t8, 1
    addu $t3, $t5, $t8
    lh $t9, 0x4($t3)
    lw $t7, 0x0($a1)
    sll $t6, $t9, 17
    addu $t4, $t7, $t6
    b 6f
     sw $t4, 0x0($a1)
5:
    lw $t5, 0x18($t0)
    nop
    sw $t5, 0x0($s0)
    lh $t8, 0x0($t1)
    lw $t6, 0x78($sp)
    multu $t8, $t2
    mflo $t3
    addu $t9, $v1, $t3
    lw $t7, 0x1C($t9)
    nop
    sw $t7, 0x0($t6)
6:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 80081C44 SegmentEntryFind
# WHAT IT DOES: Finds the place on a racing line where it enters a segment.
#   Nothing is known to reach it.
# HOW: Steps sideways from the segment's first corner as far as ComputerLaneOffset
#   says; in the end segment it is a fixed point.
# Entry: at, the segment; x, z, where to put the place; line, handed to
#   ComputerLaneOffset. Exit: nothing.
.section .text.SegmentEntryFind, "ax", @progbits
.globl SegmentEntryFind
SegmentEntryFind:
    lui $t0, %hi(course)
    addiu $t0, $t0, %lo(course)
    lh $t6, 0x0($t0)
    li $t1, 0x48
    multu $t6, $t1
    addiu $sp, $sp, -0x38
    lui $v1, %hi(course_info)
    addiu $v1, $v1, %lo(course_info)
    sw $s0, 0x18($sp)
    sll $s0, $a0, 3
    sw $ra, 0x1C($sp)
    sw $a0, 0x38($sp)
    sw $a1, 0x3C($sp)
    sw $a2, 0x40($sp)
    sw $a3, 0x44($sp)
    subu $s0, $s0, $a0
    mflo $t7
    addu $v0, $v1, $t7
    lh $t9, 0x0($v0)
    lui $t2, %hi(ground_cells)
    beq $a0, $t9, 1f
     nop
    lw $t2, %lo(ground_cells)($t2)
    sll $s0, $s0, 2
    addu $t3, $t2, $s0
    lh $a0, 0x12($t3)
    jal Sine
     nop
    lui $t4, %hi(ground_cells)
    lw $t4, %lo(ground_cells)($t4)
    lui $at, %hi(segment_sine)
    sw $v0, %lo(segment_sine)($at)
    addu $t5, $t4, $s0
    lh $a0, 0x12($t5)
    jal Cosine
     nop
    lui $at, %hi(segment_cosine)
    lw $a0, 0x44($sp)
    lw $a1, 0x38($sp)
    jal ComputerLaneOffset
     sw $v0, %lo(segment_cosine)($at)
    lui $t6, %hi(segment_cosine)
    lw $a1, %lo(segment_cosine)($t6)
    sw $v0, 0x24($sp)
    move $a3, $v0
    sra $a2, $v0, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t9, 0x3C($sp)
    lui $t8, %hi(segment_sine)
    sw $v1, 0x0($t9)
    lw $a3, 0x24($sp)
    lw $a1, %lo(segment_sine)($t8)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a2, 0x40($sp)
    lui $a3, %hi(ground_cells)
    addiu $a3, $a3, %lo(ground_cells)
    sw $v1, 0x0($a2)
    lw $t5, 0x0($a3)
    li $a1, 0x6
    addu $t6, $t5, $s0
    lh $t7, 0x10($t6)
    lui $a0, %hi(ground_points)
    multu $t7, $a1
    addiu $a0, $a0, %lo(ground_points)
    lw $t4, 0x0($a0)
    lw $t5, 0x3C($sp)
    nop
    lw $t6, 0x0($t5)
    mflo $t9
    addu $t8, $t4, $t9
    lh $t2, 0x0($t8)
    nop
    sll $t3, $t2, 17
    addu $t7, $t6, $t3
    sw $t7, 0x0($t5)
    lw $t9, 0x0($a3)
    lw $t4, 0x0($a0)
    addu $t8, $t9, $s0
    lh $t2, 0x10($t8)
    lw $t9, 0x0($a2)
    multu $t2, $a1
    mflo $t6
    addu $t3, $t4, $t6
    lh $t7, 0x4($t3)
    nop
    sll $t5, $t7, 17
    addu $t8, $t9, $t5
    b 2f
     sw $t8, 0x0($a2)
1:
    lw $t2, 0x40($v0)
    lw $t4, 0x3C($sp)
    nop
    sw $t2, 0x0($t4)
    lh $t6, 0x0($t0)
    lw $t5, 0x40($sp)
    multu $t6, $t1
    mflo $t3
    addu $t7, $v1, $t3
    lw $t9, 0x44($t7)
    nop
    sw $t9, 0x0($t5)
2:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80081E1C SegmentNextGet
# WHAT IT DOES: Gives the segment after a segment. Nothing is known to reach it.
# HOW: Reads it from the segment's record.
# Entry: at, the segment. Exit: the next one.
.section .text.SegmentNextGet, "ax", @progbits
.globl SegmentNextGet
SegmentNextGet:
    lui $t6, %hi(ground_cells)
    sll $t7, $a0, 3
    lw $t6, %lo(ground_cells)($t6)
    subu $t7, $t7, $a0
    sll $t7, $t7, 2
    addu $t8, $t6, $t7
    lh $v0, 0x2($t8)
    jr $ra
     nop
