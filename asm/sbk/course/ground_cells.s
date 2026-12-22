# The ground under everything that moves: a chain of four-sided cells laid along
# the course, each split into triangles that carry the height and the kind of
# ground. Finds the cell a place lies in, keeps things off the walls, and gives
# the height.

.set noreorder
.set noat
.set nomacro

# @routine 8007D190 GroundInit
# WHAT IT DOES: Finds the parts of the course's ground data once it is loaded.
# HOW: Points, triangles and cells follow each other, each with its count in
#   front.
# Entry: nothing. Exit: ground_points, ground_triangles, ground_cells.
.section .text.GroundInit, "ax", @progbits
.globl GroundInit
GroundInit:
    addiu $sp, $sp, -0x18
    lui $a0, %hi(loaded_blocks+0x36)
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x36)($a0)
    jal MemoryAddress
     nop
    lui $a0, %hi(ground_points)
    addiu $a0, $a0, %lo(ground_points)
    addiu $t6, $v0, 0x2
    sw $t6, 0x0($a0)
    lhu $t7, 0x0($v0)
    lui $a1, %hi(ground_triangles)
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 1
    addu $v1, $t8, $t6
    addiu $a1, $a1, %lo(ground_triangles)
    addiu $t0, $v1, 0x2
    sw $t0, 0x0($a1)
    lhu $t1, 0x0($v1)
    lw $ra, 0x14($sp)
    sll $t2, $t1, 3
    addu $v1, $t2, $t0
    addiu $t4, $v1, 0x2
    lui $at, %hi(ground_cells)
    sw $t4, %lo(ground_cells)($at)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8007D200 GroundCellFind
# WHAT IT DOES: Finds the cell a place lies in, starting from where it was.
# HOW: Steps over the first side the place lies outside of, until it lies inside
#   all four or only walls are in the way. Which side is told by the sign of a
#   cross product in 64 bits.
# Entry: the cell to start from, x, z. Exit: the cell.
.section .text.GroundCellFind, "ax", @progbits
.globl GroundCellFind
GroundCellFind:
    addiu $sp, $sp, -0x70
    lui $t4, %hi(ground_cells)
    lw $t4, %lo(ground_cells)($t4)
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a1, 0x74($sp)
    sw $a2, 0x78($sp)
    sw $a0, 0x68($sp)
1:
    lw $s1, 0x68($sp)
    li $t5, 0x6
    sll $t6, $s1, 3
    subu $t6, $t6, $s1
    sll $s1, $t6, 2
    addu $v1, $t4, $s1
    lh $t7, 0x8($v1)
    lh $t6, 0xA($v1)
    multu $t7, $t5
    lui $v0, %hi(ground_points)
    lw $v0, %lo(ground_points)($v0)
    mflo $t8
    addu $t0, $v0, $t8
    lh $s2, 0x0($t0)
    multu $t6, $t5
    sll $t9, $s2, 17
    move $s2, $t9
    lh $t9, 0xC($v1)
    lh $s4, 0x4($t0)
    mflo $t7
    addu $t1, $v0, $t7
    lh $s3, 0x0($t1)
    multu $t9, $t5
    sll $t8, $s3, 17
    move $s3, $t8
    lh $t8, 0xE($v1)
    lh $s7, 0x4($t1)
    subu $a1, $s2, $s3
    sra $a0, $a1, 31
    mflo $t6
    addu $t2, $v0, $t6
    lh $s0, 0x0($t2)
    multu $t8, $t5
    sll $t8, $s7, 17
    move $s7, $t8
    lh $s5, 0x4($t2)
    lw $t8, 0x78($sp)
    sll $t7, $s0, 17
    move $s0, $t7
    sll $t7, $s4, 17
    subu $a3, $t8, $s7
    move $s4, $t7
    sra $a2, $a3, 31
    mflo $t9
    addu $t3, $v0, $t9
    lh $s6, 0x0($t3)
    lh $fp, 0x4($t3)
    sll $t6, $s6, 17
    move $s6, $t6
    sll $t9, $s5, 17
    sll $t6, $fp, 17
    move $s5, $t9
    jal __ll_mul
     move $fp, $t6
    lw $t7, 0x74($sp)
    subu $a1, $s4, $s7
    subu $a3, $t7, $s3
    sra $a2, $a3, 31
    sra $a0, $a1, 31
    sw $v0, 0x40($sp)
    jal __ll_mul
     sw $v1, 0x44($sp)
    lw $t6, 0x40($sp)
    lw $t7, 0x44($sp)
    subu $t8, $t6, $v0
    sltu $at, $t7, $v1
    subu $t8, $t8, $at
    bgtz $t8, 3f
     subu $a1, $s6, $s0
    bltz $t8, 2f
     lui $t4, %hi(ground_cells)
    b 4f
     lw $t8, 0x78($sp)
2:
    lw $t4, %lo(ground_cells)($t4)
    nop
    addu $t6, $t4, $s1
    lh $v0, 0x0($t6)
    nop
    bltz $v0, 4f
     lw $t8, 0x78($sp)
    b 1b
     sw $v0, 0x68($sp)
3:
    lw $t8, 0x78($sp)
4:
    sra $a0, $a1, 31
    subu $a3, $t8, $s5
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x74($sp)
    subu $a1, $fp, $s5
    subu $a3, $t7, $s0
    sra $a2, $a3, 31
    sra $a0, $a1, 31
    sw $v0, 0x40($sp)
    jal __ll_mul
     sw $v1, 0x44($sp)
    lw $t6, 0x40($sp)
    lw $t7, 0x44($sp)
    subu $t8, $t6, $v0
    sltu $at, $t7, $v1
    subu $t8, $t8, $at
    bgtz $t8, 6f
     subu $a1, $s0, $s2
    bltz $t8, 5f
     lui $t4, %hi(ground_cells)
    b 7f
     lw $t8, 0x78($sp)
5:
    lw $t4, %lo(ground_cells)($t4)
    nop
    addu $t6, $t4, $s1
    lh $v0, 0x2($t6)
    nop
    bltz $v0, 7f
     lw $t8, 0x78($sp)
    b 1b
     sw $v0, 0x68($sp)
6:
    lw $t8, 0x78($sp)
7:
    sra $a0, $a1, 31
    subu $a3, $t8, $s4
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x74($sp)
    subu $a1, $s5, $s4
    subu $a3, $t7, $s2
    sra $a2, $a3, 31
    sra $a0, $a1, 31
    sw $v0, 0x40($sp)
    jal __ll_mul
     sw $v1, 0x44($sp)
    lw $t6, 0x40($sp)
    lw $t7, 0x44($sp)
    subu $t8, $t6, $v0
    sltu $at, $t7, $v1
    subu $t8, $t8, $at
    bgtz $t8, 9f
     subu $a1, $s3, $s6
    bltz $t8, 8f
     lui $t4, %hi(ground_cells)
    b 10f
     lw $t8, 0x78($sp)
8:
    lw $t4, %lo(ground_cells)($t4)
    nop
    addu $t6, $t4, $s1
    lh $v0, 0x6($t6)
    nop
    bltz $v0, 10f
     lw $t8, 0x78($sp)
    b 1b
     sw $v0, 0x68($sp)
9:
    lw $t8, 0x78($sp)
10:
    sra $a0, $a1, 31
    subu $a3, $t8, $fp
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x74($sp)
    subu $a1, $s7, $fp
    subu $a3, $t7, $s6
    sra $a2, $a3, 31
    sra $a0, $a1, 31
    sw $v0, 0x40($sp)
    jal __ll_mul
     sw $v1, 0x44($sp)
    lw $t6, 0x40($sp)
    lw $t7, 0x44($sp)
    subu $t8, $t6, $v0
    sltu $at, $t7, $v1
    subu $t8, $t8, $at
    bgtz $t8, 12f
     lui $t4, %hi(ground_cells)
    bltz $t8, 11f
     nop
    b 13f
     lw $ra, 0x3C($sp)
11:
    lw $t4, %lo(ground_cells)($t4)
    nop
    addu $t6, $t4, $s1
    lh $v0, 0x4($t6)
    nop
    bltz $v0, 13f
     lw $ra, 0x3C($sp)
    b 1b
     sw $v0, 0x68($sp)
12:
    lw $ra, 0x3C($sp)
13:
    lw $v0, 0x68($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 8007D548 GroundCellSearch
# WHAT IT DOES: Finds the cell a place lies in when nothing is known of it.
#   Nothing is known to reach it.
# HOW: Tries every cell of the course with the tests of GroundCellFind.
# Entry: x, z. Exit: the cell, or 0 when it lies in none.
.section .text.GroundCellSearch, "ax", @progbits
.globl GroundCellSearch
GroundCellSearch:
    addiu $sp, $sp, -0x80
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $t8, %hi(course_info+0x3E)
    sll $t7, $t6, 3
    addu $t7, $t7, $t6
    sll $t7, $t7, 3
    addu $t8, $t8, $t7
    lh $t8, %lo(course_info+0x3E)($t8)
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a0, 0x80($sp)
    sw $a1, 0x84($sp)
    bltz $t8, 14f
     sw $zero, 0x74($sp)
    sw $zero, 0x44($sp)
1:
    lui $t9, %hi(ground_cells)
    lw $t9, %lo(ground_cells)($t9)
    lw $t5, 0x44($sp)
    li $t4, 0x6
    addu $v1, $t9, $t5
    lh $t6, 0x8($v1)
    lh $t9, 0xA($v1)
    multu $t6, $t4
    lui $v0, %hi(ground_points)
    lw $v0, %lo(ground_points)($v0)
    move $s1, $zero
    mflo $t7
    addu $t0, $v0, $t7
    lh $t7, 0xC($v1)
    multu $t9, $t4
    lh $s2, 0x0($t0)
    lh $s4, 0x4($t0)
    sll $t8, $s2, 17
    move $s2, $t8
    mflo $t5
    addu $t1, $v0, $t5
    lh $t5, 0xE($v1)
    multu $t7, $t4
    lh $s3, 0x0($t1)
    lh $s7, 0x4($t1)
    sll $t6, $s3, 17
    move $s3, $t6
    subu $a1, $s2, $s3
    sra $a0, $a1, 31
    mflo $t8
    addu $t2, $v0, $t8
    lh $s0, 0x0($t2)
    multu $t5, $t4
    sll $t8, $s4, 17
    move $s4, $t8
    sll $t9, $s0, 17
    lh $s5, 0x4($t2)
    lw $t8, 0x84($sp)
    move $s0, $t9
    sll $t9, $s7, 17
    sll $t5, $s5, 17
    subu $a3, $t8, $t9
    move $s7, $t9
    move $s5, $t5
    mflo $t6
    addu $t3, $v0, $t6
    lh $s6, 0x0($t3)
    lh $fp, 0x4($t3)
    sll $t7, $s6, 17
    sll $t6, $fp, 17
    move $s6, $t7
    move $fp, $t6
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t6, 0x80($sp)
    subu $a1, $s4, $s7
    subu $a3, $t6, $s3
    sra $a2, $a3, 31
    sra $a0, $a1, 31
    sw $v0, 0x48($sp)
    jal __ll_mul
     sw $v1, 0x4C($sp)
    lw $t8, 0x48($sp)
    lw $t9, 0x4C($sp)
    subu $t6, $t8, $v0
    sltu $at, $t9, $v1
    subu $t6, $t6, $at
    bgtz $t6, 3f
     subu $a1, $s6, $s0
    bltz $t6, 2f
     nop
    b 4f
     lw $t8, 0x84($sp)
2:
    li $s1, 0x1
3:
    lw $t8, 0x84($sp)
4:
    sra $a0, $a1, 31
    subu $a3, $t8, $s5
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x80($sp)
    subu $a1, $fp, $s5
    subu $a3, $t7, $s0
    sra $a2, $a3, 31
    sra $a0, $a1, 31
    sw $v0, 0x48($sp)
    jal __ll_mul
     sw $v1, 0x4C($sp)
    lw $t8, 0x48($sp)
    lw $t9, 0x4C($sp)
    subu $t6, $t8, $v0
    sltu $at, $t9, $v1
    subu $t6, $t6, $at
    bgtz $t6, 6f
     subu $a1, $s0, $s2
    bltz $t6, 5f
     nop
    b 7f
     lw $t8, 0x84($sp)
5:
    li $s1, 0x1
6:
    lw $t8, 0x84($sp)
7:
    sra $a0, $a1, 31
    subu $a3, $t8, $s4
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x80($sp)
    subu $a1, $s5, $s4
    subu $a3, $t7, $s2
    sra $a2, $a3, 31
    sra $a0, $a1, 31
    sw $v0, 0x48($sp)
    jal __ll_mul
     sw $v1, 0x4C($sp)
    lw $t8, 0x48($sp)
    lw $t9, 0x4C($sp)
    subu $t6, $t8, $v0
    sltu $at, $t9, $v1
    subu $t6, $t6, $at
    bgtz $t6, 9f
     subu $a1, $s3, $s6
    bltz $t6, 8f
     nop
    b 10f
     lw $t8, 0x84($sp)
8:
    li $s1, 0x1
9:
    lw $t8, 0x84($sp)
10:
    sra $a0, $a1, 31
    subu $a3, $t8, $fp
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x80($sp)
    subu $a1, $s7, $fp
    subu $a3, $t7, $s6
    sra $a2, $a3, 31
    sra $a0, $a1, 31
    sw $v0, 0x48($sp)
    jal __ll_mul
     sw $v1, 0x4C($sp)
    lw $t8, 0x48($sp)
    lw $t9, 0x4C($sp)
    subu $t6, $t8, $v0
    sltu $at, $t9, $v1
    subu $t6, $t6, $at
    bgtz $t6, 12f
     lui $t9, %hi(course)
    bltz $t6, 11f
     nop
    b 12f
     nop
11:
    li $s1, 0x1
12:
    bne $s1, $zero, 13f
     lui $t7, %hi(course_info+0x3E)
    lw $v0, 0x74($sp)
    b 15f
     lw $ra, 0x3C($sp)
13:
    lh $t9, %lo(course)($t9)
    lw $v0, 0x74($sp)
    sll $t6, $t9, 3
    addu $t6, $t6, $t9
    sll $t6, $t6, 3
    addu $t7, $t7, $t6
    lh $t7, %lo(course_info+0x3E)($t7)
    lw $t5, 0x44($sp)
    addiu $v0, $v0, 0x1
    slt $at, $t7, $v0
    addiu $t8, $t5, 0x1C
    sw $t8, 0x44($sp)
    beq $at, $zero, 1b
     sw $v0, 0x74($sp)
14:
    move $v0, $zero
    lw $ra, 0x3C($sp)
15:
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 8007D87C WallPushSpeed
# WHAT IT DOES: Keeps a round thing off one straight wall and takes away the
#   speed that leads into it.
# HOW: Turns the place into the wall's axes. Nearer than its radius, the speed is
#   turned too, its part across the wall made to lead away, and turned back;
#   then the place is pushed out by what is missing.
# Entry: the speed x and z, the radius; the wall in wall_x and wall_z,
#   the place in wall_place_x and wall_place_z. Exit: the speed; pushed_x and
#   pushed_z the place.
.section .text.WallPushSpeed, "ax", @progbits
.globl WallPushSpeed
WallPushSpeed:
    addiu $sp, $sp, -0x80
    lui $t6, %hi(wall_x)
    lw $a3, %lo(wall_x)($t6)
    sw $a2, 0x88($sp)
    sw $ra, 0x14($sp)
    sw $a0, 0x80($sp)
    sw $a1, 0x84($sp)
    sra $a2, $a3, 31
    sw $a2, 0x48($sp)
    move $a0, $a2
    move $a1, $a3
    jal __ll_mul
     sw $a3, 0x4C($sp)
    lui $t7, %hi(wall_z)
    lw $a3, %lo(wall_z)($t7)
    sw $v0, 0x50($sp)
    sra $a2, $a3, 31
    sw $a2, 0x48($sp)
    move $a0, $a2
    sw $v1, 0x54($sp)
    sw $a3, 0x4C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t5, 0x54($sp)
    lw $t4, 0x50($sp)
    addu $a1, $v1, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t4
    lui $t6, %hi(wall_z)
    lw $a1, %lo(wall_z)($t6)
    sw $v0, 0x6C($sp)
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a3, 0x6C($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x48($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x4C($sp)
    lui $t7, %hi(wall_x)
    lw $a1, %lo(wall_x)($t7)
    sw $v1, 0x74($sp)
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a2, 0x48($sp)
    lw $a3, 0x4C($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t5, 0x74($sp)
    lui $t2, %hi(wall_place_x)
    lw $a3, %lo(wall_place_x)($t2)
    subu $a1, $zero, $t5
    sra $a0, $a1, 31
    sw $v1, 0x70($sp)
    sw $a0, 0x48($sp)
    sw $a1, 0x4C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x70($sp)
    lui $t7, %hi(wall_place_z)
    lw $a3, %lo(wall_place_z)($t7)
    sra $a0, $a1, 31
    sw $a0, 0x38($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $a1, 0x3C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lw $t0, 0x88($sp)
    lui $t1, %hi(wall_place_z)
    subu $t0, $zero, $t0
    addiu $t1, $t1, %lo(wall_place_z)
    slt $at, $t0, $v1
    beq $at, $zero, 2f
     sw $v1, 0x0($t1)
    lw $t2, 0x80($sp)
    lw $a0, 0x38($sp)
    lw $a3, 0x0($t2)
    lw $a1, 0x3C($sp)
    sw $t0, 0x34($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x74($sp)
    lw $t5, 0x84($sp)
    sra $a0, $a1, 31
    sw $a0, 0x28($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $a1, 0x2C($sp)
    lw $a3, 0x0($t5)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t3, 0x54($sp)
    lw $t2, 0x50($sp)
    addu $a1, $v1, $t3
    sltu $at, $a1, $t3
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t2
    lw $t4, 0x80($sp)
    sw $v1, 0x7C($sp)
    lw $a3, 0x0($t4)
    lw $a0, 0x48($sp)
    lw $a1, 0x4C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x84($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x0($t7)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    blez $v1, 1f
     move $t0, $v1
    subu $t0, $zero, $v1
1:
    lw $a3, 0x7C($sp)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    sw $t0, 0x78($sp)
    jal __ll_mul
     sw $a3, 0x24($sp)
    lw $a3, 0x78($sp)
    lw $a0, 0x28($sp)
    lw $a1, 0x2C($sp)
    sra $a2, $a3, 31
    sw $a2, 0x18($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    jal __ll_mul
     sw $a3, 0x1C($sp)
    lw $t8, 0x50($sp)
    lw $t9, 0x54($sp)
    subu $a0, $t8, $v0
    sltu $at, $t9, $v1
    subu $a0, $a0, $at
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     subu $a1, $t9, $v1
    lw $t2, 0x80($sp)
    nop
    sw $v1, 0x0($t2)
    lw $a3, 0x24($sp)
    lw $a2, 0x20($sp)
    lw $a1, 0x2C($sp)
    lw $a0, 0x28($sp)
    jal __ll_mul
     nop
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    lw $a2, 0x18($sp)
    lw $a3, 0x1C($sp)
    sw $v0, 0x50($sp)
    jal __ll_mul
     sw $v1, 0x54($sp)
    lw $t5, 0x54($sp)
    lw $t4, 0x50($sp)
    addu $a1, $v1, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    lw $t7, 0x84($sp)
    lui $t9, %hi(wall_place_z)
    sw $v1, 0x0($t7)
    lw $t9, %lo(wall_place_z)($t9)
    lw $t8, 0x34($sp)
    lui $t0, %hi(wall_z)
    addiu $t0, $t0, %lo(wall_z)
    lw $a1, 0x4C($sp)
    lw $a0, 0x48($sp)
    subu $a3, $t8, $t9
    sw $a3, 0x0($t0)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t4, %hi(pushed_x)
    lw $t4, %lo(pushed_x)($t4)
    lui $t3, %hi(wall_z)
    lw $a3, %lo(wall_z)($t3)
    lui $at, %hi(pushed_x)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    addu $t9, $v1, $t4
    sw $t9, %lo(pushed_x)($at)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t2, %hi(pushed_z)
    lw $t2, %lo(pushed_z)($t2)
    lui $at, %hi(pushed_z)
    addu $t7, $v1, $t2
    sw $t7, %lo(pushed_z)($at)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x80
    jr $ra
     nop

# @routine 8007DC38 GroundKindWallsPush
# WHAT IT DOES: Keeps a round thing in a cell off the walls of one kind, and
#   takes away the speed that leads into them.
# HOW: As GroundWallsPushSpeed, but only for the sides that carry the number of the
#   kind, kept negative in the cell.
# Entry: the cell, x, z, the radius, the kind of wall, where the push goes, the
#   speed x and z. Exit: the push and the speed.
.section .text.GroundKindWallsPush, "ax", @progbits
.globl GroundKindWallsPush
GroundKindWallsPush:
    addiu $sp, $sp, -0xB8
    lb $t6, 0xCB($sp)
    sll $t5, $a0, 3
    lui $t8, %hi(ground_cells)
    lw $t8, %lo(ground_cells)($t8)
    subu $t5, $t5, $a0
    sll $t5, $t5, 2
    subu $t7, $zero, $t6
    sw $ra, 0x14($sp)
    sw $a1, 0xBC($sp)
    sw $a2, 0xC0($sp)
    sw $a3, 0xC4($sp)
    sb $t7, 0xCB($sp)
    addu $t0, $t8, $t5
    lh $t9, 0x8($t0)
    li $t4, 0x6
    multu $t9, $t4
    lh $t9, 0xA($t0)
    lui $v0, %hi(ground_points)
    lw $v0, %lo(ground_points)($v0)
    lui $at, %hi(pushed_x)
    mflo $t6
    addu $v1, $v0, $t6
    lh $ra, 0x0($v1)
    multu $t9, $t4
    sll $t8, $ra, 17
    move $ra, $t8
    mflo $t6
    addu $t1, $v0, $t6
    lh $t8, 0x0($t1)
    nop
    sll $t9, $t8, 17
    sw $t9, 0xB0($sp)
    lh $t6, 0xC($t0)
    nop
    multu $t6, $t4
    mflo $t8
    addu $t2, $v0, $t8
    lh $t9, 0x0($t2)
    nop
    sll $t6, $t9, 17
    sw $t6, 0xAC($sp)
    lh $t8, 0xE($t0)
    nop
    multu $t8, $t4
    mflo $t9
    addu $t3, $v0, $t9
    lh $t6, 0x0($t3)
    nop
    sll $t8, $t6, 17
    sw $t8, 0xA8($sp)
    lh $t9, 0x4($v1)
    nop
    sll $t6, $t9, 17
    sw $t6, 0xA4($sp)
    lh $t8, 0x4($t1)
    nop
    sll $t9, $t8, 17
    sw $t9, 0xA0($sp)
    lh $t6, 0x4($t2)
    nop
    sll $t8, $t6, 17
    sw $t8, 0x9C($sp)
    lh $t9, 0x4($t3)
    sw $a1, %lo(pushed_x)($at)
    sll $t6, $t9, 17
    sw $t6, 0x98($sp)
    lui $at, %hi(pushed_z)
    sll $t6, $t7, 24
    sw $a2, %lo(pushed_z)($at)
    sra $t7, $t6, 24
    sw $ra, 0xB4($sp)
    sw $t5, 0x4C($sp)
    lh $t6, 0x0($t0)
    lui $at, %hi(wall_x)
    bne $t7, $t6, 1f
     lb $t7, 0xCB($sp)
    lw $t7, 0xB0($sp)
    lw $a0, 0xD4($sp)
    subu $t6, $t7, $ra
    sw $t6, %lo(wall_x)($at)
    lw $t6, 0xA4($sp)
    lw $t7, 0xA0($sp)
    lui $at, %hi(wall_z)
    subu $t7, $t7, $t6
    sw $t7, %lo(wall_z)($at)
    lw $t7, 0xA4($sp)
    lui $at, %hi(wall_place_x)
    subu $t6, $a1, $ra
    sw $t6, %lo(wall_place_x)($at)
    lui $at, %hi(wall_place_z)
    lw $a1, 0xD8($sp)
    sw $ra, 0xB4($sp)
    subu $t8, $a2, $t7
    sw $t8, %lo(wall_place_z)($at)
    jal WallPushSpeed
     move $a2, $a3
    lui $t6, %hi(ground_cells)
    lw $t6, %lo(ground_cells)($t6)
    lw $t9, 0x4C($sp)
    nop
    addu $t0, $t6, $t9
    lb $t7, 0xCB($sp)
1:
    lh $t8, 0x2($t0)
    lw $v0, 0xA8($sp)
    bne $t7, $t8, 2f
     lui $at, %hi(wall_x)
    lw $t6, 0xAC($sp)
    lw $v1, 0x98($sp)
    lw $t7, 0x9C($sp)
    subu $t9, $t6, $v0
    sw $t9, %lo(wall_x)($at)
    lui $t6, %hi(pushed_x)
    subu $t8, $t7, $v1
    lw $t6, %lo(pushed_x)($t6)
    lui $at, %hi(wall_z)
    sw $t8, %lo(wall_z)($at)
    lui $t7, %hi(pushed_z)
    lw $t7, %lo(pushed_z)($t7)
    lui $at, %hi(wall_place_x)
    subu $t9, $t6, $v0
    sw $t9, %lo(wall_place_x)($at)
    lui $at, %hi(wall_place_z)
    lw $a0, 0xD4($sp)
    lw $a1, 0xD8($sp)
    lw $a2, 0xC4($sp)
    subu $t8, $t7, $v1
    jal WallPushSpeed
     sw $t8, %lo(wall_place_z)($at)
    lui $t6, %hi(ground_cells)
    lw $t6, %lo(ground_cells)($t6)
    lw $t9, 0x4C($sp)
    nop
    addu $t0, $t6, $t9
2:
    lb $t7, 0xCB($sp)
    lh $t8, 0x4($t0)
    lui $v0, %hi(wall_x)
    bne $t7, $t8, 9f
     addiu $v0, $v0, %lo(wall_x)
    lw $v1, 0xB0($sp)
    lw $t6, 0xA8($sp)
    lw $t0, 0xA0($sp)
    lw $t7, 0x98($sp)
    subu $t9, $t6, $v1
    sw $t9, 0x0($v0)
    lui $t6, %hi(pushed_x)
    subu $t8, $t7, $t0
    lw $t6, %lo(pushed_x)($t6)
    lui $at, %hi(wall_z)
    sw $t8, %lo(wall_z)($at)
    lui $t7, %hi(pushed_z)
    lw $t7, %lo(pushed_z)($t7)
    lui $at, %hi(wall_place_x)
    subu $t9, $t6, $v1
    sw $t9, %lo(wall_place_x)($at)
    lui $at, %hi(wall_place_z)
    subu $t8, $t7, $t0
    sw $t8, %lo(wall_place_z)($at)
    lw $t6, 0x0($v0)
    nop
    sw $t6, 0x44($sp)
    lw $a3, 0x44($sp)
    sra $a2, $t6, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    jal __ll_mul
     move $a1, $a3
    lui $t8, %hi(wall_z)
    lw $a3, %lo(wall_z)($t8)
    sw $v0, 0x50($sp)
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v1, 0x54($sp)
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t8
    lui $t6, %hi(wall_z)
    lw $a1, %lo(wall_z)($t6)
    li $a2, 0x0
    li $a3, 0x1000
    sw $v0, 0x84($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a3, 0x84($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x44($sp)
    lui $t6, %hi(wall_x)
    lw $a1, %lo(wall_x)($t6)
    sw $v1, 0x8C($sp)
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lui $t8, %hi(wall_place_x)
    lw $a3, %lo(wall_place_x)($t8)
    sw $v1, 0x88($sp)
    move $a1, $v1
    sra $a0, $v1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x8C($sp)
    lui $t8, %hi(wall_place_z)
    lw $a3, %lo(wall_place_z)($t8)
    sra $a0, $a1, 31
    sw $a0, 0x40($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $a1, 0x44($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lw $t8, 0x8C($sp)
    lui $t7, %hi(wall_place_x)
    lw $a3, %lo(wall_place_x)($t7)
    subu $a1, $zero, $t8
    sra $a0, $a1, 31
    sw $v1, 0x80($sp)
    sw $a0, 0x38($sp)
    sw $a1, 0x3C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x88($sp)
    lui $t7, %hi(wall_place_z)
    lw $a3, %lo(wall_place_z)($t7)
    sra $a0, $a1, 31
    sw $a0, 0x30($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $a1, 0x34($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lui $t9, %hi(wall_x)
    lw $a3, %lo(wall_x)($t9)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    sw $v1, 0x7C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lui $t6, %hi(wall_z)
    lw $a3, %lo(wall_z)($t6)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lui $t7, %hi(ground_cells)
    lw $t7, %lo(ground_cells)($t7)
    lw $t6, 0x4C($sp)
    lw $t9, 0x80($sp)
    addu $t0, $t7, $t6
    lhu $a0, 0x1A($t0)
    nop
    andi $t8, $a0, 0x2
    beq $t8, $zero, 4f
     andi $t7, $a0, 0x8
    bgez $t9, 4f
     lui $t8, %hi(pushed_z)
    lui $t7, %hi(pushed_x)
    lw $t7, %lo(pushed_x)($t7)
    lw $t6, 0xB0($sp)
    lw $t8, %lo(pushed_z)($t8)
    lw $t9, 0xA0($sp)
    subu $a3, $t7, $t6
    sra $a2, $a3, 31
    subu $t7, $t8, $t9
    sw $t7, 0x7C($sp)
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x7C($sp)
    sw $v0, 0x50($sp)
    sra $a2, $a3, 31
    sw $a2, 0x38($sp)
    move $a0, $a2
    sw $v1, 0x54($sp)
    sw $a3, 0x3C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    lw $t8, 0xC4($sp)
    lw $a0, 0x40($sp)
    slt $at, $v0, $t8
    beq $at, $zero, 3f
     sra $a2, $t8, 31
    lw $a1, 0x44($sp)
    sw $a2, 0x30($sp)
    sw $t8, 0x34($sp)
    move $a3, $t8
    jal __ll_mul
     sw $v0, 0x84($sp)
    lw $a3, 0x84($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x44($sp)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    jal __ll_mul
     sw $v1, 0x80($sp)
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t7, 0x80($sp)
    lw $t8, 0xB0($sp)
    lui $at, %hi(pushed_x)
    addu $t9, $t7, $t8
    lw $t7, 0xA0($sp)
    sw $t9, %lo(pushed_x)($at)
    lui $at, %hi(pushed_z)
    addu $t8, $v1, $t7
    sw $t8, %lo(pushed_z)($at)
3:
    lui $t9, %hi(ground_cells)
    lw $t9, %lo(ground_cells)($t9)
    lw $t6, 0x4C($sp)
    b 9f
     addu $t0, $t9, $t6
4:
    beq $t7, $zero, 7f
     lw $v0, 0xC4($sp)
    lw $t9, 0x80($sp)
    lw $t7, 0xA8($sp)
    slt $at, $v1, $t9
    beq $at, $zero, 6f
     lui $t6, %hi(pushed_x)
    lw $t6, %lo(pushed_x)($t6)
    lui $t8, %hi(pushed_z)
    lw $t8, %lo(pushed_z)($t8)
    lw $t9, 0x98($sp)
    subu $a3, $t6, $t7
    sra $a2, $a3, 31
    subu $t6, $t8, $t9
    sw $t6, 0x7C($sp)
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x7C($sp)
    sw $v0, 0x50($sp)
    sra $a2, $a3, 31
    sw $a2, 0x38($sp)
    move $a0, $a2
    sw $v1, 0x54($sp)
    sw $a3, 0x3C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t8
    lw $t6, 0xC4($sp)
    lw $a0, 0x40($sp)
    slt $at, $v0, $t6
    beq $at, $zero, 5f
     sra $a2, $t6, 31
    lw $a1, 0x44($sp)
    sw $a2, 0x30($sp)
    sw $t6, 0x34($sp)
    move $a3, $t6
    jal __ll_mul
     sw $v0, 0x84($sp)
    lw $a3, 0x84($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x44($sp)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    jal __ll_mul
     sw $v1, 0x80($sp)
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t9, 0x80($sp)
    lw $t6, 0xA8($sp)
    lui $at, %hi(pushed_x)
    addu $t7, $t9, $t6
    lw $t9, 0x98($sp)
    sw $t7, %lo(pushed_x)($at)
    lui $at, %hi(pushed_z)
    addu $t6, $v1, $t9
    sw $t6, %lo(pushed_z)($at)
5:
    lui $t7, %hi(ground_cells)
    lw $t7, %lo(ground_cells)($t7)
    lw $t8, 0x4C($sp)
    b 9f
     addu $t0, $t7, $t8
6:
    lw $v0, 0xC4($sp)
7:
    lw $t9, 0x7C($sp)
    subu $v0, $zero, $v0
    slt $at, $v0, $t9
    beq $at, $zero, 10f
     lb $t7, 0xCB($sp)
    lw $t6, 0xD4($sp)
    lw $a0, 0x30($sp)
    lw $a3, 0x0($t6)
    lw $a1, 0x34($sp)
    sw $v0, 0x2C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t8, 0xD8($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x0($t8)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lw $t9, 0xD4($sp)
    sw $v1, 0x94($sp)
    lw $a3, 0x0($t9)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0xD8($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x0($t7)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    blez $v1, 8f
     move $t1, $v1
    subu $t1, $zero, $v1
8:
    lw $a3, 0x94($sp)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    sw $t1, 0x90($sp)
    jal __ll_mul
     sw $a3, 0x24($sp)
    lw $a3, 0x90($sp)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    sra $a2, $a3, 31
    sw $a2, 0x18($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    jal __ll_mul
     sw $a3, 0x1C($sp)
    lw $t8, 0x50($sp)
    lw $t9, 0x54($sp)
    subu $a0, $t8, $v0
    sltu $at, $t9, $v1
    subu $a0, $a0, $at
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     subu $a1, $t9, $v1
    lw $t7, 0xD4($sp)
    nop
    sw $v1, 0x0($t7)
    lw $a3, 0x24($sp)
    lw $a2, 0x20($sp)
    lw $a1, 0x44($sp)
    lw $a0, 0x40($sp)
    jal __ll_mul
     nop
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    lw $a2, 0x18($sp)
    lw $a3, 0x1C($sp)
    sw $v0, 0x50($sp)
    jal __ll_mul
     sw $v1, 0x54($sp)
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lw $t7, 0xD8($sp)
    lui $at, %hi(wall_z)
    sw $v1, 0x0($t7)
    lw $t9, 0x7C($sp)
    lw $t8, 0x2C($sp)
    lw $a1, 0x3C($sp)
    lw $a0, 0x38($sp)
    subu $a3, $t8, $t9
    sw $a3, %lo(wall_z)($at)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t7, %hi(pushed_x)
    lw $t7, %lo(pushed_x)($t7)
    lui $t9, %hi(wall_z)
    lw $a3, %lo(wall_z)($t9)
    lui $at, %hi(pushed_x)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    addu $t7, $v1, $t7
    sw $t7, %lo(pushed_x)($at)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t6, %hi(pushed_z)
    lw $t6, %lo(pushed_z)($t6)
    lui $t9, %hi(ground_cells)
    addu $t7, $v1, $t6
    lw $t6, 0x4C($sp)
    lw $t9, %lo(ground_cells)($t9)
    lui $at, %hi(pushed_z)
    sw $t7, %lo(pushed_z)($at)
    addu $t0, $t9, $t6
9:
    lb $t7, 0xCB($sp)
10:
    lh $t8, 0x6($t0)
    lw $v0, 0xAC($sp)
    bne $t7, $t8, 16f
     lui $at, %hi(wall_x)
    lw $t9, 0xB4($sp)
    lw $v1, 0x9C($sp)
    lw $t7, 0xA4($sp)
    subu $a3, $t9, $v0
    sw $a3, %lo(wall_x)($at)
    lui $at, %hi(wall_z)
    lui $t9, %hi(pushed_x)
    subu $t8, $t7, $v1
    lw $t9, %lo(pushed_x)($t9)
    sw $t8, %lo(wall_z)($at)
    lui $t8, %hi(pushed_z)
    lw $t8, %lo(pushed_z)($t8)
    lui $at, %hi(wall_place_x)
    subu $t7, $t9, $v0
    sw $t7, %lo(wall_place_x)($at)
    lui $at, %hi(wall_place_z)
    sra $a2, $a3, 31
    subu $t9, $t8, $v1
    sw $t9, %lo(wall_place_z)($at)
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lui $t7, %hi(wall_z)
    lw $a3, %lo(wall_z)($t7)
    sw $v0, 0x50($sp)
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v1, 0x54($sp)
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t8
    lui $t6, %hi(wall_z)
    lw $a1, %lo(wall_z)($t6)
    li $a2, 0x0
    li $a3, 0x1000
    sw $v0, 0x84($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a3, 0x84($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x44($sp)
    lui $t6, %hi(wall_x)
    lw $a1, %lo(wall_x)($t6)
    sw $v1, 0x8C($sp)
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lui $t8, %hi(wall_place_x)
    lw $a3, %lo(wall_place_x)($t8)
    sw $v1, 0x88($sp)
    move $a1, $v1
    sra $a0, $v1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x8C($sp)
    lui $t8, %hi(wall_place_z)
    lw $a3, %lo(wall_place_z)($t8)
    sra $a0, $a1, 31
    sw $a0, 0x40($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $a1, 0x44($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lw $t8, 0x8C($sp)
    lui $t7, %hi(wall_place_x)
    lw $a3, %lo(wall_place_x)($t7)
    subu $a1, $zero, $t8
    sra $a0, $a1, 31
    sw $v1, 0x80($sp)
    sw $a0, 0x38($sp)
    sw $a1, 0x3C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x88($sp)
    lui $t7, %hi(wall_place_z)
    lw $a3, %lo(wall_place_z)($t7)
    sra $a0, $a1, 31
    sw $a0, 0x30($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $a1, 0x34($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lui $t9, %hi(wall_x)
    lw $a3, %lo(wall_x)($t9)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    sw $v1, 0x7C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lui $t6, %hi(wall_z)
    lw $a3, %lo(wall_z)($t6)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lui $t7, %hi(ground_cells)
    lw $t7, %lo(ground_cells)($t7)
    lw $t6, 0x4C($sp)
    nop
    addu $t8, $t7, $t6
    lhu $a0, 0x1A($t8)
    lw $t7, 0x80($sp)
    andi $t9, $a0, 0x4
    beq $t9, $zero, 12f
     andi $t9, $a0, 0x1
    bgez $t7, 11f
     lui $t6, %hi(pushed_x)
    lw $t6, %lo(pushed_x)($t6)
    lw $t8, 0xAC($sp)
    lui $t9, %hi(pushed_z)
    lw $t9, %lo(pushed_z)($t9)
    lw $t7, 0x9C($sp)
    subu $a3, $t6, $t8
    sra $a2, $a3, 31
    subu $t6, $t9, $t7
    sw $t6, 0x7C($sp)
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x7C($sp)
    sw $v0, 0x50($sp)
    sra $a2, $a3, 31
    sw $a2, 0x38($sp)
    move $a0, $a2
    sw $v1, 0x54($sp)
    sw $a3, 0x3C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t8
    lw $t1, 0xC4($sp)
    lw $a0, 0x40($sp)
    slt $at, $v0, $t1
    beq $at, $zero, 16f
     sra $a2, $t1, 31
    lw $a1, 0x44($sp)
    sw $a2, 0x30($sp)
    sw $t1, 0x34($sp)
    move $a3, $t1
    jal __ll_mul
     sw $v0, 0x84($sp)
    lw $a3, 0x84($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x44($sp)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    jal __ll_mul
     sw $v1, 0x80($sp)
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t7, 0x80($sp)
    lw $t8, 0xAC($sp)
    lui $at, %hi(pushed_x)
    addu $t9, $t7, $t8
    lw $t7, 0x9C($sp)
    sw $t9, %lo(pushed_x)($at)
    lui $at, %hi(pushed_z)
    addu $t8, $v1, $t7
    b 16f
     sw $t8, %lo(pushed_z)($at)
11:
    andi $t9, $a0, 0x1
12:
    beq $t9, $zero, 14f
     lw $v0, 0xC4($sp)
    lw $t7, 0x80($sp)
    lw $t9, 0xB4($sp)
    slt $at, $v1, $t7
    beq $at, $zero, 13f
     lui $t8, %hi(pushed_x)
    lw $t8, %lo(pushed_x)($t8)
    lui $t6, %hi(pushed_z)
    lw $t6, %lo(pushed_z)($t6)
    lw $t7, 0xA4($sp)
    subu $a3, $t8, $t9
    sra $a2, $a3, 31
    subu $t8, $t6, $t7
    sw $t8, 0x7C($sp)
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x7C($sp)
    sw $v0, 0x50($sp)
    sra $a2, $a3, 31
    sw $a2, 0x38($sp)
    move $a0, $a2
    sw $v1, 0x54($sp)
    sw $a3, 0x3C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    lw $t1, 0xC4($sp)
    lw $a0, 0x40($sp)
    slt $at, $v0, $t1
    beq $at, $zero, 16f
     sra $a2, $t1, 31
    lw $a1, 0x44($sp)
    sw $a2, 0x30($sp)
    sw $t1, 0x34($sp)
    move $a3, $t1
    jal __ll_mul
     sw $v0, 0x84($sp)
    lw $a3, 0x84($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x44($sp)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    jal __ll_mul
     sw $v1, 0x80($sp)
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t9, 0x80($sp)
    lw $t6, 0xB4($sp)
    lui $at, %hi(pushed_x)
    addu $t7, $t9, $t6
    lw $t9, 0xA4($sp)
    sw $t7, %lo(pushed_x)($at)
    lui $at, %hi(pushed_z)
    addu $t6, $v1, $t9
    b 16f
     sw $t6, %lo(pushed_z)($at)
13:
    lw $v0, 0xC4($sp)
14:
    lw $t7, 0x7C($sp)
    subu $v0, $zero, $v0
    slt $at, $v0, $t7
    beq $at, $zero, 16f
     nop
    lw $t8, 0xD4($sp)
    lw $a0, 0x30($sp)
    lw $a3, 0x0($t8)
    lw $a1, 0x34($sp)
    sw $v0, 0x2C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t6, 0xD8($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x0($t6)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lw $t7, 0xD4($sp)
    sw $v1, 0x94($sp)
    lw $a3, 0x0($t7)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0xD8($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x0($t9)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    blez $v1, 15f
     move $t1, $v1
    subu $t1, $zero, $v1
15:
    lw $a3, 0x94($sp)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    sw $t1, 0x90($sp)
    jal __ll_mul
     sw $a3, 0x24($sp)
    lw $a3, 0x90($sp)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    sra $a2, $a3, 31
    sw $a2, 0x18($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    jal __ll_mul
     sw $a3, 0x1C($sp)
    lw $t6, 0x50($sp)
    lw $t7, 0x54($sp)
    subu $a0, $t6, $v0
    sltu $at, $t7, $v1
    subu $a0, $a0, $at
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     subu $a1, $t7, $v1
    lw $t9, 0xD4($sp)
    nop
    sw $v1, 0x0($t9)
    lw $a3, 0x24($sp)
    lw $a2, 0x20($sp)
    lw $a1, 0x44($sp)
    lw $a0, 0x40($sp)
    jal __ll_mul
     nop
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    lw $a2, 0x18($sp)
    lw $a3, 0x1C($sp)
    sw $v0, 0x50($sp)
    jal __ll_mul
     sw $v1, 0x54($sp)
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lw $t9, 0xD8($sp)
    lui $at, %hi(wall_z)
    sw $v1, 0x0($t9)
    lw $t7, 0x7C($sp)
    lw $t6, 0x2C($sp)
    lw $a1, 0x3C($sp)
    lw $a0, 0x38($sp)
    subu $a3, $t6, $t7
    sw $a3, %lo(wall_z)($at)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t9, %hi(pushed_x)
    lw $t9, %lo(pushed_x)($t9)
    lui $t7, %hi(wall_z)
    lw $a3, %lo(wall_z)($t7)
    lui $at, %hi(pushed_x)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    addu $t9, $v1, $t9
    sw $t9, %lo(pushed_x)($at)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t8, %hi(pushed_z)
    lw $t8, %lo(pushed_z)($t8)
    lui $at, %hi(pushed_z)
    addu $t9, $v1, $t8
    sw $t9, %lo(pushed_z)($at)
16:
    lui $t7, %hi(pushed_x)
    lw $t7, %lo(pushed_x)($t7)
    lw $t8, 0xBC($sp)
    lw $t6, 0xCC($sp)
    subu $t9, $t7, $t8
    sw $t9, 0x0($t6)
    lui $t7, %hi(pushed_z)
    lw $t7, %lo(pushed_z)($t7)
    lw $t8, 0xC0($sp)
    lw $t6, 0xD0($sp)
    subu $t9, $t7, $t8
    sw $t9, 0x0($t6)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0xB8
    jr $ra
     nop

# @routine 8007ECF4 GroundWallsPushSpeed
# WHAT IT DOES: Keeps a round thing in a cell off all its walls, and takes away
#   the speed that leads into them.
# HOW: The sides at the ends go to WallPushSpeed. The long sides may end in a
#   post: past the end of the wall the thing is pushed straight away from the
#   post instead, and keeps its speed. Each side starts from where the last one
#   pushed it to.
# Entry: the cell, x, z, the radius, where the push goes, the speed x and z.
#   Exit: the push and the speed.
.section .text.GroundWallsPushSpeed, "ax", @progbits
.globl GroundWallsPushSpeed
GroundWallsPushSpeed:
    addiu $sp, $sp, -0xB8
    sll $t5, $a0, 3
    lui $t6, %hi(ground_cells)
    lw $t6, %lo(ground_cells)($t6)
    subu $t5, $t5, $a0
    sll $t5, $t5, 2
    sw $ra, 0x14($sp)
    sw $a1, 0xBC($sp)
    sw $a2, 0xC0($sp)
    sw $a3, 0xC4($sp)
    addu $t0, $t6, $t5
    lh $t7, 0x8($t0)
    li $t4, 0x6
    multu $t7, $t4
    lh $t6, 0xA($t0)
    lui $v0, %hi(ground_points)
    lw $v0, %lo(ground_points)($v0)
    lui $at, %hi(pushed_x)
    mflo $t8
    addu $v1, $v0, $t8
    lh $ra, 0x0($v1)
    multu $t6, $t4
    sll $t9, $ra, 17
    move $ra, $t9
    mflo $t7
    addu $t1, $v0, $t7
    lh $t8, 0x0($t1)
    nop
    sll $t9, $t8, 17
    sw $t9, 0xB0($sp)
    lh $t6, 0xC($t0)
    nop
    multu $t6, $t4
    mflo $t7
    addu $t2, $v0, $t7
    lh $t8, 0x0($t2)
    nop
    sll $t9, $t8, 17
    sw $t9, 0xAC($sp)
    lh $t6, 0xE($t0)
    nop
    multu $t6, $t4
    mflo $t7
    addu $t3, $v0, $t7
    lh $t8, 0x0($t3)
    nop
    sll $t9, $t8, 17
    sw $t9, 0xA8($sp)
    lh $t6, 0x4($v1)
    nop
    sll $t7, $t6, 17
    sw $t7, 0xA4($sp)
    lh $t8, 0x4($t1)
    nop
    sll $t9, $t8, 17
    sw $t9, 0xA0($sp)
    lh $t6, 0x4($t2)
    nop
    sll $t7, $t6, 17
    sw $t7, 0x9C($sp)
    lh $t8, 0x4($t3)
    sw $a1, %lo(pushed_x)($at)
    lui $at, %hi(pushed_z)
    sll $t9, $t8, 17
    sw $t9, 0x98($sp)
    sw $a2, %lo(pushed_z)($at)
    sw $ra, 0xB4($sp)
    sw $t5, 0x4C($sp)
    lh $t8, 0x0($t0)
    lw $t9, 0xB0($sp)
    bgez $t8, 1f
     lui $at, %hi(wall_x)
    subu $t8, $t9, $ra
    sw $t8, %lo(wall_x)($at)
    lw $t8, 0xA4($sp)
    lw $t9, 0xA0($sp)
    lui $at, %hi(wall_z)
    subu $t9, $t9, $t8
    sw $t9, %lo(wall_z)($at)
    subu $t9, $a1, $ra
    lui $at, %hi(wall_place_x)
    sw $t9, %lo(wall_place_x)($at)
    lui $at, %hi(wall_place_z)
    lw $a1, 0xD4($sp)
    lw $a0, 0xD0($sp)
    sw $ra, 0xB4($sp)
    subu $t6, $a2, $t8
    sw $t6, %lo(wall_place_z)($at)
    jal WallPushSpeed
     move $a2, $a3
    lui $t9, %hi(ground_cells)
    lw $t9, %lo(ground_cells)($t9)
    lw $t7, 0x4C($sp)
    nop
    addu $t0, $t9, $t7
1:
    lh $t8, 0x2($t0)
    lw $v0, 0xA8($sp)
    bgez $t8, 2f
     lui $at, %hi(wall_x)
    lw $t6, 0xAC($sp)
    lw $v1, 0x98($sp)
    lw $t7, 0x9C($sp)
    subu $t9, $t6, $v0
    sw $t9, %lo(wall_x)($at)
    lui $t6, %hi(pushed_x)
    subu $t8, $t7, $v1
    lw $t6, %lo(pushed_x)($t6)
    lui $at, %hi(wall_z)
    sw $t8, %lo(wall_z)($at)
    lui $t7, %hi(pushed_z)
    lw $t7, %lo(pushed_z)($t7)
    lui $at, %hi(wall_place_x)
    subu $t9, $t6, $v0
    sw $t9, %lo(wall_place_x)($at)
    lui $at, %hi(wall_place_z)
    lw $a0, 0xD0($sp)
    lw $a1, 0xD4($sp)
    lw $a2, 0xC4($sp)
    subu $t8, $t7, $v1
    jal WallPushSpeed
     sw $t8, %lo(wall_place_z)($at)
    lui $t6, %hi(ground_cells)
    lw $t6, %lo(ground_cells)($t6)
    lw $t9, 0x4C($sp)
    nop
    addu $t0, $t6, $t9
2:
    lh $t7, 0x4($t0)
    lui $v0, %hi(wall_x)
    bgez $t7, 9f
     addiu $v0, $v0, %lo(wall_x)
    lw $v1, 0xB0($sp)
    lw $t8, 0xA8($sp)
    lw $t0, 0xA0($sp)
    lw $t9, 0x98($sp)
    subu $t6, $t8, $v1
    sw $t6, 0x0($v0)
    lui $t8, %hi(pushed_x)
    subu $t7, $t9, $t0
    lw $t8, %lo(pushed_x)($t8)
    lui $at, %hi(wall_z)
    sw $t7, %lo(wall_z)($at)
    lui $t9, %hi(pushed_z)
    lw $t9, %lo(pushed_z)($t9)
    lui $at, %hi(wall_place_x)
    subu $t6, $t8, $v1
    sw $t6, %lo(wall_place_x)($at)
    lui $at, %hi(wall_place_z)
    subu $t7, $t9, $t0
    sw $t7, %lo(wall_place_z)($at)
    lw $t8, 0x0($v0)
    nop
    sw $t8, 0x44($sp)
    lw $a3, 0x44($sp)
    sra $a2, $t8, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    jal __ll_mul
     move $a1, $a3
    lui $t6, %hi(wall_z)
    lw $a3, %lo(wall_z)($t6)
    sw $v0, 0x50($sp)
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v1, 0x54($sp)
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    lui $t8, %hi(wall_z)
    lw $a1, %lo(wall_z)($t8)
    li $a2, 0x0
    li $a3, 0x1000
    sw $v0, 0x84($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a3, 0x84($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x44($sp)
    lui $t8, %hi(wall_x)
    lw $a1, %lo(wall_x)($t8)
    sw $v1, 0x8C($sp)
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lui $t6, %hi(wall_place_x)
    lw $a3, %lo(wall_place_x)($t6)
    sw $v1, 0x88($sp)
    move $a1, $v1
    sra $a0, $v1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x8C($sp)
    lui $t6, %hi(wall_place_z)
    lw $a3, %lo(wall_place_z)($t6)
    sra $a0, $a1, 31
    sw $a0, 0x40($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $a1, 0x44($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lw $t6, 0x8C($sp)
    lui $t9, %hi(wall_place_x)
    lw $a3, %lo(wall_place_x)($t9)
    subu $a1, $zero, $t6
    sra $a0, $a1, 31
    sw $v1, 0x80($sp)
    sw $a0, 0x38($sp)
    sw $a1, 0x3C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x88($sp)
    lui $t9, %hi(wall_place_z)
    lw $a3, %lo(wall_place_z)($t9)
    sra $a0, $a1, 31
    sw $a0, 0x30($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $a1, 0x34($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lui $t7, %hi(wall_x)
    lw $a3, %lo(wall_x)($t7)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    sw $v1, 0x7C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lui $t8, %hi(wall_z)
    lw $a3, %lo(wall_z)($t8)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lui $t9, %hi(ground_cells)
    lw $t9, %lo(ground_cells)($t9)
    lw $t8, 0x4C($sp)
    lw $t7, 0x80($sp)
    addu $t0, $t9, $t8
    lhu $a0, 0x1A($t0)
    nop
    andi $t6, $a0, 0x2
    beq $t6, $zero, 4f
     andi $t9, $a0, 0x8
    bgez $t7, 4f
     lui $t6, %hi(pushed_z)
    lui $t9, %hi(pushed_x)
    lw $t9, %lo(pushed_x)($t9)
    lw $t8, 0xB0($sp)
    lw $t6, %lo(pushed_z)($t6)
    lw $t7, 0xA0($sp)
    subu $a3, $t9, $t8
    sra $a2, $a3, 31
    subu $t9, $t6, $t7
    sw $t9, 0x7C($sp)
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x7C($sp)
    sw $v0, 0x50($sp)
    sra $a2, $a3, 31
    sw $a2, 0x38($sp)
    move $a0, $a2
    sw $v1, 0x54($sp)
    sw $a3, 0x3C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t8
    lw $t6, 0xC4($sp)
    lw $a0, 0x40($sp)
    slt $at, $v0, $t6
    beq $at, $zero, 3f
     sra $a2, $t6, 31
    lw $a1, 0x44($sp)
    sw $a2, 0x30($sp)
    sw $t6, 0x34($sp)
    move $a3, $t6
    jal __ll_mul
     sw $v0, 0x84($sp)
    lw $a3, 0x84($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x44($sp)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    jal __ll_mul
     sw $v1, 0x80($sp)
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t9, 0x80($sp)
    lw $t6, 0xB0($sp)
    lui $at, %hi(pushed_x)
    addu $t7, $t9, $t6
    lw $t9, 0xA0($sp)
    sw $t7, %lo(pushed_x)($at)
    lui $at, %hi(pushed_z)
    addu $t6, $v1, $t9
    sw $t6, %lo(pushed_z)($at)
3:
    lui $t7, %hi(ground_cells)
    lw $t7, %lo(ground_cells)($t7)
    lw $t8, 0x4C($sp)
    b 9f
     addu $t0, $t7, $t8
4:
    beq $t9, $zero, 7f
     lw $v0, 0xC4($sp)
    lw $t7, 0x80($sp)
    lw $t9, 0xA8($sp)
    slt $at, $v1, $t7
    beq $at, $zero, 6f
     lui $t8, %hi(pushed_x)
    lw $t8, %lo(pushed_x)($t8)
    lui $t6, %hi(pushed_z)
    lw $t6, %lo(pushed_z)($t6)
    lw $t7, 0x98($sp)
    subu $a3, $t8, $t9
    sra $a2, $a3, 31
    subu $t8, $t6, $t7
    sw $t8, 0x7C($sp)
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x7C($sp)
    sw $v0, 0x50($sp)
    sra $a2, $a3, 31
    sw $a2, 0x38($sp)
    move $a0, $a2
    sw $v1, 0x54($sp)
    sw $a3, 0x3C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    lw $t8, 0xC4($sp)
    lw $a0, 0x40($sp)
    slt $at, $v0, $t8
    beq $at, $zero, 5f
     sra $a2, $t8, 31
    lw $a1, 0x44($sp)
    sw $a2, 0x30($sp)
    sw $t8, 0x34($sp)
    move $a3, $t8
    jal __ll_mul
     sw $v0, 0x84($sp)
    lw $a3, 0x84($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x44($sp)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    jal __ll_mul
     sw $v1, 0x80($sp)
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t7, 0x80($sp)
    lw $t8, 0xA8($sp)
    lui $at, %hi(pushed_x)
    addu $t9, $t7, $t8
    lw $t7, 0x98($sp)
    sw $t9, %lo(pushed_x)($at)
    lui $at, %hi(pushed_z)
    addu $t8, $v1, $t7
    sw $t8, %lo(pushed_z)($at)
5:
    lui $t9, %hi(ground_cells)
    lw $t9, %lo(ground_cells)($t9)
    lw $t6, 0x4C($sp)
    b 9f
     addu $t0, $t9, $t6
6:
    lw $v0, 0xC4($sp)
7:
    lw $t7, 0x7C($sp)
    subu $v0, $zero, $v0
    slt $at, $v0, $t7
    beq $at, $zero, 9f
     nop
    lw $t8, 0xD0($sp)
    lw $a0, 0x30($sp)
    lw $a3, 0x0($t8)
    lw $a1, 0x34($sp)
    sw $v0, 0x2C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t6, 0xD4($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x0($t6)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lw $t7, 0xD0($sp)
    sw $v1, 0x94($sp)
    lw $a3, 0x0($t7)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0xD4($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x0($t9)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    blez $v1, 8f
     move $t1, $v1
    subu $t1, $zero, $v1
8:
    lw $a3, 0x94($sp)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    sw $t1, 0x90($sp)
    jal __ll_mul
     sw $a3, 0x24($sp)
    lw $a3, 0x90($sp)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    sra $a2, $a3, 31
    sw $a2, 0x18($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    jal __ll_mul
     sw $a3, 0x1C($sp)
    lw $t6, 0x50($sp)
    lw $t7, 0x54($sp)
    subu $a0, $t6, $v0
    sltu $at, $t7, $v1
    subu $a0, $a0, $at
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     subu $a1, $t7, $v1
    lw $t9, 0xD0($sp)
    nop
    sw $v1, 0x0($t9)
    lw $a3, 0x24($sp)
    lw $a2, 0x20($sp)
    lw $a1, 0x44($sp)
    lw $a0, 0x40($sp)
    jal __ll_mul
     nop
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    lw $a2, 0x18($sp)
    lw $a3, 0x1C($sp)
    sw $v0, 0x50($sp)
    jal __ll_mul
     sw $v1, 0x54($sp)
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lw $t9, 0xD4($sp)
    lui $at, %hi(wall_z)
    sw $v1, 0x0($t9)
    lw $t7, 0x7C($sp)
    lw $t6, 0x2C($sp)
    lw $a1, 0x3C($sp)
    lw $a0, 0x38($sp)
    subu $a3, $t6, $t7
    sw $a3, %lo(wall_z)($at)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t9, %hi(pushed_x)
    lw $t9, %lo(pushed_x)($t9)
    lui $t7, %hi(wall_z)
    lw $a3, %lo(wall_z)($t7)
    lui $at, %hi(pushed_x)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    addu $t9, $v1, $t9
    sw $t9, %lo(pushed_x)($at)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t8, %hi(pushed_z)
    lw $t8, %lo(pushed_z)($t8)
    lui $t7, %hi(ground_cells)
    addu $t9, $v1, $t8
    lw $t8, 0x4C($sp)
    lw $t7, %lo(ground_cells)($t7)
    lui $at, %hi(pushed_z)
    sw $t9, %lo(pushed_z)($at)
    addu $t0, $t7, $t8
9:
    lh $t9, 0x6($t0)
    lw $v0, 0xAC($sp)
    bgez $t9, 15f
     lui $at, %hi(wall_x)
    lw $t6, 0xB4($sp)
    lw $v1, 0x9C($sp)
    lw $t8, 0xA4($sp)
    subu $a3, $t6, $v0
    sw $a3, %lo(wall_x)($at)
    lui $at, %hi(wall_z)
    lui $t6, %hi(pushed_x)
    subu $t9, $t8, $v1
    lw $t6, %lo(pushed_x)($t6)
    sw $t9, %lo(wall_z)($at)
    lui $t9, %hi(pushed_z)
    lw $t9, %lo(pushed_z)($t9)
    lui $at, %hi(wall_place_x)
    subu $t8, $t6, $v0
    sw $t8, %lo(wall_place_x)($at)
    lui $at, %hi(wall_place_z)
    sra $a2, $a3, 31
    subu $t6, $t9, $v1
    sw $t6, %lo(wall_place_z)($at)
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lui $t6, %hi(wall_z)
    lw $a3, %lo(wall_z)($t6)
    sw $v0, 0x50($sp)
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v1, 0x54($sp)
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    lui $t8, %hi(wall_z)
    lw $a1, %lo(wall_z)($t8)
    li $a2, 0x0
    li $a3, 0x1000
    sw $v0, 0x84($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a3, 0x84($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x44($sp)
    lui $t8, %hi(wall_x)
    lw $a1, %lo(wall_x)($t8)
    sw $v1, 0x8C($sp)
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lui $t6, %hi(wall_place_x)
    lw $a3, %lo(wall_place_x)($t6)
    sw $v1, 0x88($sp)
    move $a1, $v1
    sra $a0, $v1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x8C($sp)
    lui $t6, %hi(wall_place_z)
    lw $a3, %lo(wall_place_z)($t6)
    sra $a0, $a1, 31
    sw $a0, 0x40($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $a1, 0x44($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lw $t6, 0x8C($sp)
    lui $t9, %hi(wall_place_x)
    lw $a3, %lo(wall_place_x)($t9)
    subu $a1, $zero, $t6
    sra $a0, $a1, 31
    sw $v1, 0x80($sp)
    sw $a0, 0x38($sp)
    sw $a1, 0x3C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x88($sp)
    lui $t9, %hi(wall_place_z)
    lw $a3, %lo(wall_place_z)($t9)
    sra $a0, $a1, 31
    sw $a0, 0x30($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $a1, 0x34($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lui $t7, %hi(wall_x)
    lw $a3, %lo(wall_x)($t7)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    sw $v1, 0x7C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lui $t8, %hi(wall_z)
    lw $a3, %lo(wall_z)($t8)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lui $t9, %hi(ground_cells)
    lw $t9, %lo(ground_cells)($t9)
    lw $t8, 0x4C($sp)
    nop
    addu $t6, $t9, $t8
    lhu $a0, 0x1A($t6)
    lw $t9, 0x80($sp)
    andi $t7, $a0, 0x4
    beq $t7, $zero, 11f
     andi $t7, $a0, 0x1
    bgez $t9, 10f
     lui $t8, %hi(pushed_x)
    lw $t8, %lo(pushed_x)($t8)
    lw $t6, 0xAC($sp)
    lui $t7, %hi(pushed_z)
    lw $t7, %lo(pushed_z)($t7)
    lw $t9, 0x9C($sp)
    subu $a3, $t8, $t6
    sra $a2, $a3, 31
    subu $t8, $t7, $t9
    sw $t8, 0x7C($sp)
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x7C($sp)
    sw $v0, 0x50($sp)
    sra $a2, $a3, 31
    sw $a2, 0x38($sp)
    move $a0, $a2
    sw $v1, 0x54($sp)
    sw $a3, 0x3C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    lw $t1, 0xC4($sp)
    lw $a0, 0x40($sp)
    slt $at, $v0, $t1
    beq $at, $zero, 15f
     sra $a2, $t1, 31
    lw $a1, 0x44($sp)
    sw $a2, 0x30($sp)
    sw $t1, 0x34($sp)
    move $a3, $t1
    jal __ll_mul
     sw $v0, 0x84($sp)
    lw $a3, 0x84($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x44($sp)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    jal __ll_mul
     sw $v1, 0x80($sp)
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t9, 0x80($sp)
    lw $t6, 0xAC($sp)
    lui $at, %hi(pushed_x)
    addu $t7, $t9, $t6
    lw $t9, 0x9C($sp)
    sw $t7, %lo(pushed_x)($at)
    lui $at, %hi(pushed_z)
    addu $t6, $v1, $t9
    b 15f
     sw $t6, %lo(pushed_z)($at)
10:
    andi $t7, $a0, 0x1
11:
    beq $t7, $zero, 13f
     lw $v0, 0xC4($sp)
    lw $t9, 0x80($sp)
    lw $t7, 0xB4($sp)
    slt $at, $v1, $t9
    beq $at, $zero, 12f
     lui $t6, %hi(pushed_x)
    lw $t6, %lo(pushed_x)($t6)
    lui $t8, %hi(pushed_z)
    lw $t8, %lo(pushed_z)($t8)
    lw $t9, 0xA4($sp)
    subu $a3, $t6, $t7
    sra $a2, $a3, 31
    subu $t6, $t8, $t9
    sw $t6, 0x7C($sp)
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $a3, 0x44($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x7C($sp)
    sw $v0, 0x50($sp)
    sra $a2, $a3, 31
    sw $a2, 0x38($sp)
    move $a0, $a2
    sw $v1, 0x54($sp)
    sw $a3, 0x3C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t8
    lw $t1, 0xC4($sp)
    lw $a0, 0x40($sp)
    slt $at, $v0, $t1
    beq $at, $zero, 15f
     sra $a2, $t1, 31
    lw $a1, 0x44($sp)
    sw $a2, 0x30($sp)
    sw $t1, 0x34($sp)
    move $a3, $t1
    jal __ll_mul
     sw $v0, 0x84($sp)
    lw $a3, 0x84($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x44($sp)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    jal __ll_mul
     sw $v1, 0x80($sp)
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t7, 0x80($sp)
    lw $t8, 0xB4($sp)
    lui $at, %hi(pushed_x)
    addu $t9, $t7, $t8
    lw $t7, 0xA4($sp)
    sw $t9, %lo(pushed_x)($at)
    lui $at, %hi(pushed_z)
    addu $t8, $v1, $t7
    b 15f
     sw $t8, %lo(pushed_z)($at)
12:
    lw $v0, 0xC4($sp)
13:
    lw $t9, 0x7C($sp)
    subu $v0, $zero, $v0
    slt $at, $v0, $t9
    beq $at, $zero, 15f
     nop
    lw $t6, 0xD0($sp)
    lw $a0, 0x30($sp)
    lw $a3, 0x0($t6)
    lw $a1, 0x34($sp)
    sw $v0, 0x2C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t8, 0xD4($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x0($t8)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lw $t9, 0xD0($sp)
    sw $v1, 0x94($sp)
    lw $a3, 0x0($t9)
    lw $a0, 0x38($sp)
    lw $a1, 0x3C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0xD4($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    lw $a3, 0x0($t7)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x54($sp)
    lw $t6, 0x50($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    blez $v1, 14f
     move $t1, $v1
    subu $t1, $zero, $v1
14:
    lw $a3, 0x94($sp)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    sw $t1, 0x90($sp)
    jal __ll_mul
     sw $a3, 0x24($sp)
    lw $a3, 0x90($sp)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    sra $a2, $a3, 31
    sw $a2, 0x18($sp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    jal __ll_mul
     sw $a3, 0x1C($sp)
    lw $t8, 0x50($sp)
    lw $t9, 0x54($sp)
    subu $a0, $t8, $v0
    sltu $at, $t9, $v1
    subu $a0, $a0, $at
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     subu $a1, $t9, $v1
    lw $t7, 0xD0($sp)
    nop
    sw $v1, 0x0($t7)
    lw $a3, 0x24($sp)
    lw $a2, 0x20($sp)
    lw $a1, 0x44($sp)
    lw $a0, 0x40($sp)
    jal __ll_mul
     nop
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    lw $a2, 0x18($sp)
    lw $a3, 0x1C($sp)
    sw $v0, 0x50($sp)
    jal __ll_mul
     sw $v1, 0x54($sp)
    lw $t9, 0x54($sp)
    lw $t8, 0x50($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lw $t7, 0xD4($sp)
    lui $at, %hi(wall_z)
    sw $v1, 0x0($t7)
    lw $t9, 0x7C($sp)
    lw $t8, 0x2C($sp)
    lw $a1, 0x3C($sp)
    lw $a0, 0x38($sp)
    subu $a3, $t8, $t9
    sw $a3, %lo(wall_z)($at)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t7, %hi(pushed_x)
    lw $t7, %lo(pushed_x)($t7)
    lui $t9, %hi(wall_z)
    lw $a3, %lo(wall_z)($t9)
    lui $at, %hi(pushed_x)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    addu $t7, $v1, $t7
    sw $t7, %lo(pushed_x)($at)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t6, %hi(pushed_z)
    lw $t6, %lo(pushed_z)($t6)
    lui $at, %hi(pushed_z)
    addu $t7, $v1, $t6
    sw $t7, %lo(pushed_z)($at)
15:
    lui $t9, %hi(pushed_x)
    lw $t9, %lo(pushed_x)($t9)
    lw $t6, 0xBC($sp)
    lw $t8, 0xC8($sp)
    subu $t7, $t9, $t6
    sw $t7, 0x0($t8)
    lui $t9, %hi(pushed_z)
    lw $t9, %lo(pushed_z)($t9)
    lw $t6, 0xC0($sp)
    lw $t8, 0xCC($sp)
    subu $t7, $t9, $t6
    sw $t7, 0x0($t8)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0xB8
    jr $ra
     nop

# @routine 8007FD88 WallPush
# WHAT IT DOES: Keeps a round thing off one straight wall.
# HOW: WallPushSpeed without the speed.
# Entry: the radius; the wall and the place as there. Exit: pushed_x and
#   pushed_z the place.
.section .text.WallPush, "ax", @progbits
.globl WallPush
WallPush:
    lui $t6, %hi(wall_x)
    lw $a3, %lo(wall_x)($t6)
    addiu $sp, $sp, -0x50
    sw $ra, 0x14($sp)
    sw $a0, 0x50($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lui $t7, %hi(wall_z)
    lw $a3, %lo(wall_z)($t7)
    sw $v0, 0x28($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $v1, 0x2C($sp)
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t5, 0x2C($sp)
    lw $t4, 0x28($sp)
    addu $a1, $v1, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t4
    lui $t6, %hi(wall_z)
    lw $a1, %lo(wall_z)($t6)
    sw $v0, 0x44($sp)
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a3, 0x44($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x24($sp)
    lui $t7, %hi(wall_x)
    lw $a1, %lo(wall_x)($t7)
    sw $v1, 0x4C($sp)
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a2, 0x20($sp)
    lw $a3, 0x24($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t5, 0x4C($sp)
    lui $t2, %hi(wall_place_x)
    lw $a3, %lo(wall_place_x)($t2)
    subu $a1, $zero, $t5
    sra $a0, $a1, 31
    sw $v1, 0x48($sp)
    sw $a0, 0x20($sp)
    sw $a1, 0x24($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x48($sp)
    lui $t7, %hi(wall_place_z)
    lw $a3, %lo(wall_place_z)($t7)
    sra $a0, $a1, 31
    sw $a0, 0x18($sp)
    sw $v0, 0x28($sp)
    sw $v1, 0x2C($sp)
    sw $a1, 0x1C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x2C($sp)
    lw $t6, 0x28($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lw $t1, 0x50($sp)
    lui $a0, %hi(wall_place_z)
    subu $t1, $zero, $t1
    addiu $a0, $a0, %lo(wall_place_z)
    slt $at, $t1, $v1
    beq $at, $zero, 1f
     sw $v1, 0x0($a0)
    lui $v0, %hi(wall_z)
    addiu $v0, $v0, %lo(wall_z)
    subu $a3, $t1, $v1
    lw $a0, 0x20($sp)
    lw $a1, 0x24($sp)
    sw $a3, 0x0($v0)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t3, %hi(pushed_x)
    lw $t3, %lo(pushed_x)($t3)
    lui $t9, %hi(wall_z)
    lw $a3, %lo(wall_z)($t9)
    lui $at, %hi(pushed_x)
    lw $a0, 0x18($sp)
    lw $a1, 0x1C($sp)
    addu $t7, $v1, $t3
    sw $t7, %lo(pushed_x)($at)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t2, %hi(pushed_z)
    lw $t2, %lo(pushed_z)($t2)
    lui $at, %hi(pushed_z)
    addu $t7, $v1, $t2
    sw $t7, %lo(pushed_z)($at)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x50
    jr $ra
     nop

# @routine 8007FF88 GroundWallsPush
# WHAT IT DOES: Keeps a round thing in a cell off all its walls.
# HOW: GroundWallsPushSpeed without the speed.
# Entry: the cell, x, z, the radius, where the push goes. Exit: the push.
.section .text.GroundWallsPush, "ax", @progbits
.globl GroundWallsPush
GroundWallsPush:
    addiu $sp, $sp, -0x98
    sll $t5, $a0, 3
    lui $t6, %hi(ground_cells)
    lw $t6, %lo(ground_cells)($t6)
    subu $t5, $t5, $a0
    sll $t5, $t5, 2
    sw $ra, 0x14($sp)
    sw $a1, 0x9C($sp)
    sw $a2, 0xA0($sp)
    sw $a3, 0xA4($sp)
    addu $t0, $t6, $t5
    lh $t7, 0x8($t0)
    li $t4, 0x6
    multu $t7, $t4
    lh $t6, 0xA($t0)
    lui $v0, %hi(ground_points)
    lw $v0, %lo(ground_points)($v0)
    lui $at, %hi(pushed_x)
    move $a0, $a3
    mflo $t8
    addu $v1, $v0, $t8
    lh $ra, 0x0($v1)
    multu $t6, $t4
    sll $t9, $ra, 17
    move $ra, $t9
    mflo $t7
    addu $t1, $v0, $t7
    lh $t8, 0x0($t1)
    nop
    sll $t9, $t8, 17
    sw $t9, 0x90($sp)
    lh $t6, 0xC($t0)
    nop
    multu $t6, $t4
    mflo $t7
    addu $t2, $v0, $t7
    lh $t8, 0x0($t2)
    nop
    sll $t9, $t8, 17
    sw $t9, 0x8C($sp)
    lh $t6, 0xE($t0)
    nop
    multu $t6, $t4
    mflo $t7
    addu $t3, $v0, $t7
    lh $t8, 0x0($t3)
    nop
    sll $t9, $t8, 17
    sw $t9, 0x88($sp)
    lh $t6, 0x4($v1)
    nop
    sll $t7, $t6, 17
    sw $t7, 0x84($sp)
    lh $t8, 0x4($t1)
    nop
    sll $t9, $t8, 17
    sw $t9, 0x80($sp)
    lh $t6, 0x4($t2)
    nop
    sll $t7, $t6, 17
    sw $t7, 0x7C($sp)
    lh $t8, 0x4($t3)
    sw $a1, %lo(pushed_x)($at)
    lui $at, %hi(pushed_z)
    sll $t9, $t8, 17
    sw $t9, 0x78($sp)
    sw $a2, %lo(pushed_z)($at)
    sw $ra, 0x94($sp)
    sw $t5, 0x34($sp)
    lh $t8, 0x0($t0)
    lw $t9, 0x90($sp)
    bgez $t8, 1f
     lui $at, %hi(wall_x)
    subu $t8, $t9, $ra
    sw $t8, %lo(wall_x)($at)
    lw $t8, 0x84($sp)
    lw $t9, 0x80($sp)
    lui $at, %hi(wall_z)
    subu $t9, $t9, $t8
    sw $t9, %lo(wall_z)($at)
    subu $t9, $a1, $ra
    lui $at, %hi(wall_place_x)
    sw $t9, %lo(wall_place_x)($at)
    lui $at, %hi(wall_place_z)
    sw $ra, 0x94($sp)
    subu $t6, $a2, $t8
    jal WallPush
     sw $t6, %lo(wall_place_z)($at)
    lui $t9, %hi(ground_cells)
    lw $t9, %lo(ground_cells)($t9)
    lw $t7, 0x34($sp)
    nop
    addu $t0, $t9, $t7
1:
    lh $t8, 0x2($t0)
    lw $v0, 0x88($sp)
    bgez $t8, 2f
     lui $at, %hi(wall_x)
    lw $t6, 0x8C($sp)
    lw $v1, 0x78($sp)
    lw $t7, 0x7C($sp)
    subu $t9, $t6, $v0
    sw $t9, %lo(wall_x)($at)
    lui $t6, %hi(pushed_x)
    subu $t8, $t7, $v1
    lw $t6, %lo(pushed_x)($t6)
    lui $at, %hi(wall_z)
    sw $t8, %lo(wall_z)($at)
    lui $t7, %hi(pushed_z)
    lw $t7, %lo(pushed_z)($t7)
    lui $at, %hi(wall_place_x)
    subu $t9, $t6, $v0
    sw $t9, %lo(wall_place_x)($at)
    lui $at, %hi(wall_place_z)
    lw $a0, 0xA4($sp)
    subu $t8, $t7, $v1
    jal WallPush
     sw $t8, %lo(wall_place_z)($at)
    lui $t6, %hi(ground_cells)
    lw $t6, %lo(ground_cells)($t6)
    lw $t9, 0x34($sp)
    nop
    addu $t0, $t6, $t9
2:
    lh $t7, 0x4($t0)
    lui $v0, %hi(wall_x)
    bgez $t7, 8f
     addiu $v0, $v0, %lo(wall_x)
    lw $v1, 0x90($sp)
    lw $t8, 0x88($sp)
    lw $t0, 0x80($sp)
    lw $t9, 0x78($sp)
    subu $t6, $t8, $v1
    sw $t6, 0x0($v0)
    lui $t8, %hi(pushed_x)
    subu $t7, $t9, $t0
    lw $t8, %lo(pushed_x)($t8)
    lui $at, %hi(wall_z)
    sw $t7, %lo(wall_z)($at)
    lui $t9, %hi(pushed_z)
    lw $t9, %lo(pushed_z)($t9)
    lui $at, %hi(wall_place_x)
    subu $t6, $t8, $v1
    sw $t6, %lo(wall_place_x)($at)
    lui $at, %hi(wall_place_z)
    subu $t7, $t9, $t0
    sw $t7, %lo(wall_place_z)($at)
    lw $t8, 0x0($v0)
    nop
    sw $t8, 0x2C($sp)
    lw $a3, 0x2C($sp)
    sra $a2, $t8, 31
    sw $a2, 0x28($sp)
    move $a0, $a2
    jal __ll_mul
     move $a1, $a3
    lui $t6, %hi(wall_z)
    lw $a3, %lo(wall_z)($t6)
    sw $v0, 0x38($sp)
    sra $a2, $a3, 31
    sw $a2, 0x28($sp)
    move $a0, $a2
    sw $v1, 0x3C($sp)
    sw $a3, 0x2C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x3C($sp)
    lw $t6, 0x38($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    lui $t8, %hi(wall_z)
    lw $a1, %lo(wall_z)($t8)
    li $a2, 0x0
    li $a3, 0x1000
    sw $v0, 0x6C($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a3, 0x6C($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x28($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x2C($sp)
    lui $t8, %hi(wall_x)
    lw $a1, %lo(wall_x)($t8)
    sw $v1, 0x74($sp)
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a2, 0x28($sp)
    lw $a3, 0x2C($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lui $t6, %hi(wall_place_x)
    lw $a3, %lo(wall_place_x)($t6)
    sw $v1, 0x70($sp)
    move $a1, $v1
    sra $a0, $v1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x74($sp)
    lui $t6, %hi(wall_place_z)
    lw $a3, %lo(wall_place_z)($t6)
    sra $a0, $a1, 31
    sw $a0, 0x28($sp)
    sw $v0, 0x38($sp)
    sw $v1, 0x3C($sp)
    sw $a1, 0x2C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x3C($sp)
    lw $t8, 0x38($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lw $t6, 0x74($sp)
    lui $t9, %hi(wall_place_x)
    lw $a3, %lo(wall_place_x)($t9)
    subu $a1, $zero, $t6
    sra $a0, $a1, 31
    sw $v1, 0x68($sp)
    sw $a0, 0x20($sp)
    sw $a1, 0x24($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x70($sp)
    lui $t9, %hi(wall_place_z)
    lw $a3, %lo(wall_place_z)($t9)
    sra $a0, $a1, 31
    sw $a0, 0x18($sp)
    sw $v0, 0x38($sp)
    sw $v1, 0x3C($sp)
    sw $a1, 0x1C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x3C($sp)
    lw $t8, 0x38($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lui $t7, %hi(wall_x)
    lw $a3, %lo(wall_x)($t7)
    lw $a0, 0x18($sp)
    lw $a1, 0x1C($sp)
    sw $v1, 0x64($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lui $t8, %hi(wall_z)
    lw $a3, %lo(wall_z)($t8)
    lw $a0, 0x28($sp)
    lw $a1, 0x2C($sp)
    sw $v0, 0x38($sp)
    sw $v1, 0x3C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x3C($sp)
    lw $t6, 0x38($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lui $t9, %hi(ground_cells)
    lw $t9, %lo(ground_cells)($t9)
    lw $t8, 0x34($sp)
    lw $t7, 0x68($sp)
    addu $t0, $t9, $t8
    lhu $a0, 0x1A($t0)
    nop
    andi $t6, $a0, 0x2
    beq $t6, $zero, 4f
     andi $t9, $a0, 0x8
    bgez $t7, 4f
     lui $t6, %hi(pushed_z)
    lui $t9, %hi(pushed_x)
    lw $t9, %lo(pushed_x)($t9)
    lw $t8, 0x90($sp)
    lw $t6, %lo(pushed_z)($t6)
    lw $t7, 0x80($sp)
    subu $a3, $t9, $t8
    sra $a2, $a3, 31
    subu $t9, $t6, $t7
    sw $t9, 0x64($sp)
    sw $a2, 0x28($sp)
    move $a0, $a2
    sw $a3, 0x2C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x64($sp)
    sw $v0, 0x38($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $v1, 0x3C($sp)
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t9, 0x3C($sp)
    lw $t8, 0x38($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t8
    lw $t6, 0xA4($sp)
    lw $a0, 0x28($sp)
    slt $at, $v0, $t6
    beq $at, $zero, 3f
     sra $a2, $t6, 31
    lw $a1, 0x2C($sp)
    sw $a2, 0x18($sp)
    sw $t6, 0x1C($sp)
    move $a3, $t6
    jal __ll_mul
     sw $v0, 0x6C($sp)
    lw $a3, 0x6C($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x28($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x2C($sp)
    lw $a0, 0x20($sp)
    lw $a1, 0x24($sp)
    lw $a2, 0x18($sp)
    lw $a3, 0x1C($sp)
    jal __ll_mul
     sw $v1, 0x68($sp)
    lw $a2, 0x28($sp)
    lw $a3, 0x2C($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t9, 0x68($sp)
    lw $t6, 0x90($sp)
    lui $at, %hi(pushed_x)
    addu $t7, $t9, $t6
    lw $t9, 0x80($sp)
    sw $t7, %lo(pushed_x)($at)
    lui $at, %hi(pushed_z)
    addu $t6, $v1, $t9
    sw $t6, %lo(pushed_z)($at)
3:
    lui $t7, %hi(ground_cells)
    lw $t7, %lo(ground_cells)($t7)
    lw $t8, 0x34($sp)
    b 8f
     addu $t0, $t7, $t8
4:
    beq $t9, $zero, 7f
     lw $v0, 0xA4($sp)
    lw $t7, 0x68($sp)
    lw $t9, 0x88($sp)
    slt $at, $v1, $t7
    beq $at, $zero, 6f
     lui $t8, %hi(pushed_x)
    lw $t8, %lo(pushed_x)($t8)
    lui $t6, %hi(pushed_z)
    lw $t6, %lo(pushed_z)($t6)
    lw $t7, 0x78($sp)
    subu $a3, $t8, $t9
    sra $a2, $a3, 31
    subu $t8, $t6, $t7
    sw $t8, 0x64($sp)
    sw $a2, 0x28($sp)
    move $a0, $a2
    sw $a3, 0x2C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x64($sp)
    sw $v0, 0x38($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $v1, 0x3C($sp)
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x3C($sp)
    lw $t6, 0x38($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    lw $t8, 0xA4($sp)
    lw $a0, 0x28($sp)
    slt $at, $v0, $t8
    beq $at, $zero, 5f
     sra $a2, $t8, 31
    lw $a1, 0x2C($sp)
    sw $a2, 0x18($sp)
    sw $t8, 0x1C($sp)
    move $a3, $t8
    jal __ll_mul
     sw $v0, 0x6C($sp)
    lw $a3, 0x6C($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x28($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x2C($sp)
    lw $a0, 0x20($sp)
    lw $a1, 0x24($sp)
    lw $a2, 0x18($sp)
    lw $a3, 0x1C($sp)
    jal __ll_mul
     sw $v1, 0x68($sp)
    lw $a2, 0x28($sp)
    lw $a3, 0x2C($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t7, 0x68($sp)
    lw $t8, 0x88($sp)
    lui $at, %hi(pushed_x)
    addu $t9, $t7, $t8
    lw $t7, 0x78($sp)
    sw $t9, %lo(pushed_x)($at)
    lui $at, %hi(pushed_z)
    addu $t8, $v1, $t7
    sw $t8, %lo(pushed_z)($at)
5:
    lui $t9, %hi(ground_cells)
    lw $t9, %lo(ground_cells)($t9)
    lw $t6, 0x34($sp)
    b 8f
     addu $t0, $t9, $t6
6:
    lw $v0, 0xA4($sp)
7:
    lw $t7, 0x64($sp)
    subu $v0, $zero, $v0
    slt $at, $v0, $t7
    beq $at, $zero, 8f
     subu $t8, $v0, $t7
    lui $at, %hi(wall_z)
    sw $t8, %lo(wall_z)($at)
    lui $t9, %hi(wall_z)
    lw $a3, %lo(wall_z)($t9)
    lw $a0, 0x20($sp)
    lw $a1, 0x24($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t6, %hi(pushed_x)
    lw $t6, %lo(pushed_x)($t6)
    lui $t9, %hi(wall_z)
    lw $a3, %lo(wall_z)($t9)
    lui $at, %hi(pushed_x)
    lw $a0, 0x18($sp)
    lw $a1, 0x1C($sp)
    addu $t7, $v1, $t6
    sw $t7, %lo(pushed_x)($at)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t6, %hi(pushed_z)
    lw $t6, %lo(pushed_z)($t6)
    lui $t9, %hi(ground_cells)
    addu $t7, $v1, $t6
    lw $t6, 0x34($sp)
    lw $t9, %lo(ground_cells)($t9)
    lui $at, %hi(pushed_z)
    sw $t7, %lo(pushed_z)($at)
    addu $t0, $t9, $t6
8:
    lh $t7, 0x6($t0)
    lw $v0, 0x8C($sp)
    bgez $t7, 13f
     lui $at, %hi(wall_x)
    lw $t8, 0x94($sp)
    lw $v1, 0x7C($sp)
    lw $t6, 0x84($sp)
    subu $a3, $t8, $v0
    sw $a3, %lo(wall_x)($at)
    lui $at, %hi(wall_z)
    lui $t8, %hi(pushed_x)
    subu $t7, $t6, $v1
    lw $t8, %lo(pushed_x)($t8)
    sw $t7, %lo(wall_z)($at)
    lui $t7, %hi(pushed_z)
    lw $t7, %lo(pushed_z)($t7)
    lui $at, %hi(wall_place_x)
    subu $t6, $t8, $v0
    sw $t6, %lo(wall_place_x)($at)
    lui $at, %hi(wall_place_z)
    sra $a2, $a3, 31
    subu $t8, $t7, $v1
    sw $t8, %lo(wall_place_z)($at)
    sw $a2, 0x28($sp)
    move $a0, $a2
    sw $a3, 0x2C($sp)
    jal __ll_mul
     move $a1, $a3
    lui $t8, %hi(wall_z)
    lw $a3, %lo(wall_z)($t8)
    sw $v0, 0x38($sp)
    sra $a2, $a3, 31
    sw $a2, 0x28($sp)
    move $a0, $a2
    sw $v1, 0x3C($sp)
    sw $a3, 0x2C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t9, 0x3C($sp)
    lw $t8, 0x38($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t8
    lui $t6, %hi(wall_z)
    lw $a1, %lo(wall_z)($t6)
    li $a2, 0x0
    li $a3, 0x1000
    sw $v0, 0x6C($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a3, 0x6C($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x28($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x2C($sp)
    lui $t6, %hi(wall_x)
    lw $a1, %lo(wall_x)($t6)
    sw $v1, 0x74($sp)
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_mul
     sra $a0, $a1, 31
    lw $a2, 0x28($sp)
    lw $a3, 0x2C($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lui $t8, %hi(wall_place_x)
    lw $a3, %lo(wall_place_x)($t8)
    sw $v1, 0x70($sp)
    move $a1, $v1
    sra $a0, $v1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x74($sp)
    lui $t8, %hi(wall_place_z)
    lw $a3, %lo(wall_place_z)($t8)
    sra $a0, $a1, 31
    sw $a0, 0x28($sp)
    sw $v0, 0x38($sp)
    sw $v1, 0x3C($sp)
    sw $a1, 0x2C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x3C($sp)
    lw $t6, 0x38($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lw $t8, 0x74($sp)
    lui $t7, %hi(wall_place_x)
    lw $a3, %lo(wall_place_x)($t7)
    subu $a1, $zero, $t8
    sra $a0, $a1, 31
    sw $v1, 0x68($sp)
    sw $a0, 0x20($sp)
    sw $a1, 0x24($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a1, 0x70($sp)
    lui $t7, %hi(wall_place_z)
    lw $a3, %lo(wall_place_z)($t7)
    sra $a0, $a1, 31
    sw $a0, 0x18($sp)
    sw $v0, 0x38($sp)
    sw $v1, 0x3C($sp)
    sw $a1, 0x1C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t7, 0x3C($sp)
    lw $t6, 0x38($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t6
    lui $t9, %hi(wall_x)
    lw $a3, %lo(wall_x)($t9)
    lw $a0, 0x18($sp)
    lw $a1, 0x1C($sp)
    sw $v1, 0x64($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lui $t6, %hi(wall_z)
    lw $a3, %lo(wall_z)($t6)
    lw $a0, 0x28($sp)
    lw $a1, 0x2C($sp)
    sw $v0, 0x38($sp)
    sw $v1, 0x3C($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t9, 0x3C($sp)
    lw $t8, 0x38($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t8
    lui $t7, %hi(ground_cells)
    lw $t7, %lo(ground_cells)($t7)
    lw $t6, 0x34($sp)
    nop
    addu $t8, $t7, $t6
    lhu $a0, 0x1A($t8)
    lw $t7, 0x68($sp)
    andi $t9, $a0, 0x4
    beq $t9, $zero, 10f
     andi $t9, $a0, 0x1
    bgez $t7, 9f
     lui $t6, %hi(pushed_x)
    lw $t6, %lo(pushed_x)($t6)
    lw $t8, 0x8C($sp)
    lui $t9, %hi(pushed_z)
    lw $t9, %lo(pushed_z)($t9)
    lw $t7, 0x7C($sp)
    subu $a3, $t6, $t8
    sra $a2, $a3, 31
    subu $t6, $t9, $t7
    sw $t6, 0x64($sp)
    sw $a2, 0x28($sp)
    move $a0, $a2
    sw $a3, 0x2C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x64($sp)
    sw $v0, 0x38($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $v1, 0x3C($sp)
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t9, 0x3C($sp)
    lw $t8, 0x38($sp)
    addu $a1, $v1, $t9
    sltu $at, $a1, $t9
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t8
    lw $t1, 0xA4($sp)
    lw $a0, 0x28($sp)
    slt $at, $v0, $t1
    beq $at, $zero, 13f
     sra $a2, $t1, 31
    lw $a1, 0x2C($sp)
    sw $a2, 0x18($sp)
    sw $t1, 0x1C($sp)
    move $a3, $t1
    jal __ll_mul
     sw $v0, 0x6C($sp)
    lw $a3, 0x6C($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x28($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x2C($sp)
    lw $a0, 0x20($sp)
    lw $a1, 0x24($sp)
    lw $a2, 0x18($sp)
    lw $a3, 0x1C($sp)
    jal __ll_mul
     sw $v1, 0x68($sp)
    lw $a2, 0x28($sp)
    lw $a3, 0x2C($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t7, 0x68($sp)
    lw $t8, 0x8C($sp)
    lui $at, %hi(pushed_x)
    addu $t9, $t7, $t8
    lw $t7, 0x7C($sp)
    sw $t9, %lo(pushed_x)($at)
    lui $at, %hi(pushed_z)
    addu $t8, $v1, $t7
    b 13f
     sw $t8, %lo(pushed_z)($at)
9:
    andi $t9, $a0, 0x1
10:
    beq $t9, $zero, 12f
     lw $v0, 0xA4($sp)
    lw $t7, 0x68($sp)
    lw $t9, 0x94($sp)
    slt $at, $v1, $t7
    beq $at, $zero, 11f
     lui $t8, %hi(pushed_x)
    lw $t8, %lo(pushed_x)($t8)
    lui $t6, %hi(pushed_z)
    lw $t6, %lo(pushed_z)($t6)
    lw $t7, 0x84($sp)
    subu $a3, $t8, $t9
    sra $a2, $a3, 31
    subu $t8, $t6, $t7
    sw $t8, 0x64($sp)
    sw $a2, 0x28($sp)
    move $a0, $a2
    sw $a3, 0x2C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x64($sp)
    sw $v0, 0x38($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $v1, 0x3C($sp)
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x3C($sp)
    lw $t6, 0x38($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    lw $t1, 0xA4($sp)
    lw $a0, 0x28($sp)
    slt $at, $v0, $t1
    beq $at, $zero, 13f
     sra $a2, $t1, 31
    lw $a1, 0x2C($sp)
    sw $a2, 0x18($sp)
    sw $t1, 0x1C($sp)
    move $a3, $t1
    jal __ll_mul
     sw $v0, 0x6C($sp)
    lw $a3, 0x6C($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x28($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x2C($sp)
    lw $a0, 0x20($sp)
    lw $a1, 0x24($sp)
    lw $a2, 0x18($sp)
    lw $a3, 0x1C($sp)
    jal __ll_mul
     sw $v1, 0x68($sp)
    lw $a2, 0x28($sp)
    lw $a3, 0x2C($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t9, 0x68($sp)
    lw $t6, 0x94($sp)
    lui $at, %hi(pushed_x)
    addu $t7, $t9, $t6
    lw $t9, 0x84($sp)
    sw $t7, %lo(pushed_x)($at)
    lui $at, %hi(pushed_z)
    addu $t6, $v1, $t9
    b 13f
     sw $t6, %lo(pushed_z)($at)
11:
    lw $v0, 0xA4($sp)
12:
    lw $v1, 0x64($sp)
    subu $v0, $zero, $v0
    slt $at, $v0, $v1
    beq $at, $zero, 13f
     subu $t7, $v0, $v1
    lui $at, %hi(wall_z)
    sw $t7, %lo(wall_z)($at)
    lui $t8, %hi(wall_z)
    lw $a3, %lo(wall_z)($t8)
    lw $a0, 0x20($sp)
    lw $a1, 0x24($sp)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t9, %hi(pushed_x)
    lw $t9, %lo(pushed_x)($t9)
    lui $t7, %hi(wall_z)
    lw $a3, %lo(wall_z)($t7)
    lui $at, %hi(pushed_x)
    lw $a0, 0x18($sp)
    lw $a1, 0x1C($sp)
    addu $t9, $v1, $t9
    sw $t9, %lo(pushed_x)($at)
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t8, %hi(pushed_z)
    lw $t8, %lo(pushed_z)($t8)
    lui $at, %hi(pushed_z)
    addu $t9, $v1, $t8
    sw $t9, %lo(pushed_z)($at)
13:
    lui $t7, %hi(pushed_x)
    lw $t7, %lo(pushed_x)($t7)
    lw $t8, 0x9C($sp)
    lw $t6, 0xA8($sp)
    subu $t9, $t7, $t8
    sw $t9, 0x0($t6)
    lui $t7, %hi(pushed_z)
    lw $t7, %lo(pushed_z)($t7)
    lw $t8, 0xA0($sp)
    lw $t6, 0xAC($sp)
    subu $t9, $t7, $t8
    sw $t9, 0x0($t6)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x98
    jr $ra
     nop

# @routine 80080CC4 GroundHeight
# WHAT IT DOES: Gives the height of the ground at a place in a cell.
# HOW: Takes the first of the cell's triangles the place is not outside of: two
#   sides are tried, or one for the second of a pair, the third never. The
#   height comes from the plane through the three points: the cross product of
#   two sides, small numbers, against the way from the first point.
# Entry: the cell, x, z. Exit: the height, or NO_GROUND.
.section .text.GroundHeight, "ax", @progbits
.globl GroundHeight
GroundHeight:
    addiu $sp, $sp, -0x80
    sll $t6, $a0, 3
    subu $t6, $t6, $a0
    lui $t7, %hi(ground_cells)
    lw $t7, %lo(ground_cells)($t7)
    sll $t6, $t6, 2
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a1, 0x84($sp)
    sw $a2, 0x88($sp)
    sw $t6, 0x44($sp)
    addu $v0, $t7, $t6
    lhu $s7, 0x14($v0)
    lhu $t9, 0x16($v0)
    lui $fp, %hi(ground_triangles)
    slt $at, $s7, $t9
    beq $at, $zero, 6f
     sll $s5, $s7, 3
    lui $s6, %hi(ground_points)
    addiu $s6, $s6, %lo(ground_points)
    addiu $fp, $fp, %lo(ground_triangles)
    li $s4, 0x6
1:
    lw $t4, 0x0($fp)
    nop
    addu $s1, $t4, $s5
    lbu $t5, 0x7($s1)
    nop
    bne $t5, $zero, 3f
     nop
    lhu $t6, 0x0($s1)
    lhu $t8, 0x2($s1)
    multu $t6, $s4
    lw $s0, 0x0($s6)
    mflo $t7
    addu $s3, $s0, $t7
    lh $t7, 0x0($s3)
    multu $t8, $s4
    sll $t8, $t7, 17
    mflo $t9
    addu $t4, $s0, $t9
    lh $t5, 0x0($t4)
    lw $t4, 0x88($sp)
    sll $t6, $t5, 17
    lh $t5, 0x4($s3)
    subu $a1, $t6, $t8
    sll $t7, $t5, 17
    subu $a3, $t4, $t7
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t8, 0x0($fp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    addu $s1, $t8, $s5
    lhu $t9, 0x0($s1)
    lhu $t4, 0x2($s1)
    multu $t9, $s4
    lw $s0, 0x0($s6)
    mflo $t5
    addu $s3, $s0, $t5
    lh $t5, 0x4($s3)
    multu $t4, $s4
    sll $t4, $t5, 17
    mflo $t7
    addu $t6, $s0, $t7
    lh $t8, 0x4($t6)
    lw $t6, 0x84($sp)
    sll $t9, $t8, 17
    lh $t8, 0x0($s3)
    subu $a1, $t9, $t4
    sll $t5, $t8, 17
    subu $a3, $t6, $t5
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t4, 0x50($sp)
    lw $t5, 0x54($sp)
    subu $t8, $t4, $v0
    sltu $at, $t5, $v1
    subu $t8, $t8, $at
    bltz $t8, 5f
     nop
    bgtz $t8, 2f
     nop
2:
    lw $t7, 0x0($fp)
    nop
    addu $s1, $t7, $s5
3:
    lhu $t6, 0x2($s1)
    lhu $t5, 0x4($s1)
    multu $t6, $s4
    lw $s0, 0x0($s6)
    mflo $t4
    addu $s2, $s0, $t4
    lh $t4, 0x0($s2)
    multu $t5, $s4
    sll $t5, $t4, 17
    mflo $t8
    addu $t9, $s0, $t8
    lh $t7, 0x0($t9)
    lw $t9, 0x88($sp)
    sll $t6, $t7, 17
    lh $t7, 0x4($s2)
    subu $a1, $t6, $t5
    sll $t4, $t7, 17
    subu $a3, $t9, $t4
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t5, 0x0($fp)
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    addu $s1, $t5, $s5
    lhu $t8, 0x2($s1)
    lhu $t9, 0x4($s1)
    multu $t8, $s4
    lw $s0, 0x0($s6)
    mflo $t7
    addu $s2, $s0, $t7
    lh $t7, 0x4($s2)
    multu $t9, $s4
    sll $t9, $t7, 17
    mflo $t4
    addu $t6, $s0, $t4
    lh $t5, 0x4($t6)
    lw $t6, 0x84($sp)
    sll $t8, $t5, 17
    lh $t5, 0x0($s2)
    subu $a1, $t8, $t9
    sll $t7, $t5, 17
    subu $a3, $t6, $t7
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t4, 0x50($sp)
    lw $t5, 0x54($sp)
    subu $t6, $t4, $v0
    sltu $at, $t5, $v1
    subu $t6, $t6, $at
    bltz $t6, 5f
     nop
    bgtz $t6, 4f
     nop
4:
    lw $t9, 0x0($fp)
    lw $s0, 0x0($s6)
    addu $s1, $t9, $s5
    lhu $t8, 0x4($s1)
    lhu $t5, 0x0($s1)
    multu $t8, $s4
    mflo $t4
    addu $a0, $s0, $t4
    lh $t7, 0x0($a0)
    multu $t5, $s4
    lh $t4, 0x2($a0)
    mflo $t6
    addu $s3, $s0, $t6
    lh $v0, 0x0($s3)
    lh $v1, 0x4($s3)
    subu $s7, $t7, $v0
    lh $t7, 0x4($a0)
    sll $t9, $s7, 16
    sra $s7, $t9, 16
    lh $a1, 0x2($s3)
    subu $t9, $t7, $v1
    sh $t9, 0x76($sp)
    lhu $t8, 0x2($s1)
    subu $t0, $t4, $a1
    multu $t8, $s4
    sll $t5, $t0, 16
    sra $t0, $t5, 16
    sll $t8, $v1, 17
    mflo $t4
    addu $s2, $s0, $t4
    lh $t5, 0x0($s2)
    lh $s0, 0x76($sp)
    subu $t6, $t5, $v0
    sh $t6, 0x74($sp)
    lh $t4, 0x4($s2)
    lh $t7, 0x2($s2)
    subu $t5, $t4, $v1
    sh $t5, 0x70($sp)
    lh $s2, 0x70($sp)
    subu $t1, $t7, $a1
    multu $t0, $s2
    sll $t9, $t1, 16
    sra $t1, $t9, 16
    lw $t6, 0x84($sp)
    lw $t9, 0x88($sp)
    sll $t7, $v0, 17
    lh $s1, 0x74($sp)
    subu $a3, $t6, $t7
    subu $t3, $t9, $t8
    sw $t3, 0x58($sp)
    sra $a2, $a3, 31
    sh $t1, 0x72($sp)
    mflo $t4
    sh $t0, 0x78($sp)
    nop
    multu $s0, $t1
    mflo $t5
    subu $a1, $t4, $t5
    jal __ll_mul
     sra $a0, $a1, 31
    lh $t1, 0x72($sp)
    lh $t0, 0x78($sp)
    multu $s7, $t1
    lw $a3, 0x58($sp)
    sw $v0, 0x48($sp)
    sw $v1, 0x4C($sp)
    sra $a2, $a3, 31
    mflo $t7
    nop
    nop
    multu $t0, $s1
    mflo $t9
    subu $a1, $t7, $t9
    jal __ll_mul
     sra $a0, $a1, 31
    multu $s0, $s1
    lw $t4, 0x48($sp)
    lw $t5, 0x4C($sp)
    nor $t6, $t4, $zero
    sltiu $at, $t5, 0x1
    addu $t6, $t6, $at
    subu $t7, $zero, $t5
    sltu $at, $t7, $v1
    subu $a0, $t6, $v0
    subu $a0, $a0, $at
    subu $a1, $t7, $v1
    mflo $t9
    nop
    nop
    multu $s7, $s2
    mflo $t8
    subu $a3, $t9, $t8
    jal __ll_div
     sra $a2, $a3, 31
    lw $t6, 0x0($fp)
    lw $t5, 0x0($s6)
    addu $t7, $t6, $s5
    lhu $t9, 0x0($t7)
    nop
    multu $t9, $s4
    mflo $t8
    addu $t4, $t5, $t8
    lh $t6, 0x2($t4)
    nop
    sll $t7, $t6, 17
    b 7f
     addu $v0, $v1, $t7
5:
    lui $t5, %hi(ground_cells)
    lw $t5, %lo(ground_cells)($t5)
    lw $t8, 0x44($sp)
    addiu $s7, $s7, 0x1
    addu $t4, $t5, $t8
    lhu $t6, 0x16($t4)
    addiu $s5, $s5, 0x8
    slt $at, $s7, $t6
    bne $at, $zero, 1b
     nop
6:
    lui $v0, 0xC000                      # 0xC0000000
7:
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 80081124 GroundKind
# WHAT IT DOES: Gives the kind of ground at a place in a cell.
# HOW: The search of GroundHeight, its locals and all, though only the counter
#   is used here.
# Entry: the cell, x, z. Exit: the triangle's kind, or 0 when there is none.
.section .text.GroundKind, "ax", @progbits
.globl GroundKind
GroundKind:
    addiu $sp, $sp, -0x78
    sll $t6, $a0, 3
    subu $t6, $t6, $a0
    lui $t7, %hi(ground_cells)
    lw $t7, %lo(ground_cells)($t7)
    sll $t6, $t6, 2
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a1, 0x7C($sp)
    sw $t6, 0x44($sp)
    addu $v0, $t7, $t6
    lhu $s6, 0x14($v0)
    lhu $t9, 0x16($v0)
    move $fp, $a2
    slt $at, $s6, $t9
    beq $at, $zero, 6f
     sll $s4, $s6, 3
    lui $s7, %hi(ground_triangles)
    lui $s5, %hi(ground_points)
    addiu $s5, $s5, %lo(ground_points)
    addiu $s7, $s7, %lo(ground_triangles)
    li $s3, 0x6
1:
    lw $t0, 0x0($s7)
    nop
    addu $s1, $t0, $s4
    lbu $t1, 0x7($s1)
    nop
    bne $t1, $zero, 3f
     nop
    lhu $t2, 0x0($s1)
    lhu $t4, 0x2($s1)
    multu $t2, $s3
    lw $s0, 0x0($s5)
    mflo $t3
    addu $s2, $s0, $t3
    lh $t9, 0x0($s2)
    multu $t4, $s3
    lh $t2, 0x4($s2)
    sll $t0, $t9, 17
    sll $t3, $t2, 17
    subu $a3, $fp, $t3
    sra $a2, $a3, 31
    mflo $t5
    addu $t6, $s0, $t5
    lh $t7, 0x0($t6)
    nop
    sll $t8, $t7, 17
    subu $a1, $t8, $t0
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t5, 0x0($s7)
    sw $v0, 0x48($sp)
    sw $v1, 0x4C($sp)
    addu $s1, $t5, $s4
    lhu $t6, 0x0($s1)
    lhu $t9, 0x2($s1)
    multu $t6, $s3
    lw $s0, 0x0($s5)
    lw $t6, 0x7C($sp)
    mflo $t7
    addu $s2, $s0, $t7
    lh $t3, 0x4($s2)
    multu $t9, $s3
    lh $t7, 0x0($s2)
    sll $t4, $t3, 17
    sll $t9, $t7, 17
    subu $a3, $t6, $t9
    sra $a2, $a3, 31
    mflo $t8
    addu $t0, $s0, $t8
    lh $t1, 0x4($t0)
    nop
    sll $t2, $t1, 17
    subu $a1, $t2, $t4
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t0, 0x48($sp)
    lw $t1, 0x4C($sp)
    subu $t2, $t0, $v0
    sltu $at, $t1, $v1
    subu $t2, $t2, $at
    bltz $t2, 5f
     nop
    bgtz $t2, 2f
     nop
2:
    lw $t4, 0x0($s7)
    nop
    addu $s1, $t4, $s4
3:
    lhu $t5, 0x2($s1)
    lhu $t6, 0x4($s1)
    multu $t5, $s3
    lw $s0, 0x0($s5)
    mflo $t7
    addu $s2, $s0, $t7
    lh $t2, 0x0($s2)
    multu $t6, $s3
    lh $t5, 0x4($s2)
    sll $t3, $t2, 17
    sll $t7, $t5, 17
    subu $a3, $fp, $t7
    sra $a2, $a3, 31
    mflo $t9
    addu $t8, $s0, $t9
    lh $t0, 0x0($t8)
    nop
    sll $t1, $t0, 17
    subu $a1, $t1, $t3
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t9, 0x0($s7)
    sw $v0, 0x48($sp)
    sw $v1, 0x4C($sp)
    addu $s1, $t9, $s4
    lhu $t8, 0x2($s1)
    lhu $t2, 0x4($s1)
    multu $t8, $s3
    lw $s0, 0x0($s5)
    lw $t8, 0x7C($sp)
    mflo $t0
    addu $s2, $s0, $t0
    lh $t7, 0x4($s2)
    multu $t2, $s3
    lh $t0, 0x0($s2)
    sll $t6, $t7, 17
    sll $t2, $t0, 17
    subu $a3, $t8, $t2
    sra $a2, $a3, 31
    mflo $t1
    addu $t3, $s0, $t1
    lh $t4, 0x4($t3)
    nop
    sll $t5, $t4, 17
    subu $a1, $t5, $t6
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t4, 0x48($sp)
    lw $t5, 0x4C($sp)
    subu $t6, $t4, $v0
    sltu $at, $t5, $v1
    subu $t6, $t6, $at
    bltz $t6, 5f
     nop
    bgtz $t6, 4f
     nop
4:
    lw $t3, 0x0($s7)
    nop
    addu $t9, $t3, $s4
    lb $v0, 0x6($t9)
    b 7f
     lw $ra, 0x3C($sp)
5:
    lui $t0, %hi(ground_cells)
    lw $t0, %lo(ground_cells)($t0)
    lw $t8, 0x44($sp)
    addiu $s6, $s6, 0x1
    addu $t2, $t0, $t8
    lhu $t1, 0x16($t2)
    addiu $s4, $s4, 0x8
    slt $at, $s6, $t1
    bne $at, $zero, 1b
     nop
6:
    move $v0, $zero
    lw $ra, 0x3C($sp)
7:
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x78
