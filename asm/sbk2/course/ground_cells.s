# The ground under everything that moves: a chain of four-sided cells laid along
# the course, each split into triangles that carry the height and the kind of
# ground. Finds the cell a place lies in, keeps things off the walls, and gives
# the height of the ground and of what hangs over it.

.set noreorder
.set noat
.set nomacro

# @routine 800609A0 GroundInit
# WHAT IT DOES: Finds the parts of a course's ground data once it is loaded.
# HOW: Points, triangles and cells follow each other, each with its count in front.
# Entry: the record, with where the data lies. Exit: the rest of the record.
.section .text.GroundInit, "ax", @progbits
.globl GroundInit
GroundInit:
    lw $v0, 0x0($a0)
    lhu $a1, 0x0($v0)
    addiu $v0, $v0, 0x2
    sw $v0, 0x4($a0)
    sll $v1, $a1, 1
    addu $v1, $v1, $a1
    sll $v1, $v1, 1
    addu $v0, $v0, $v1
    lhu $v1, 0x0($v0)
    addiu $v0, $v0, 0x2
    sw $v0, 0x8($a0)
    sll $v1, $v1, 3
    addu $v0, $v0, $v1
    lhu $v1, 0x0($v0)
    addiu $v0, $v0, 0x2
    sw $v0, 0xC($a0)
    jr $ra
     sh $v1, 0x10($a0)

# @routine 800609E8 GroundLineSide
# WHAT IT DOES: Tells on which side of a line a place lies, seen from above.
# HOW: The cross product of the line and the way to the place.
# Entry: the place, the line's two ends. Exit: above 0 on one side, below on the other, 0 on the line.
.section .text.GroundLineSide, "ax", @progbits
.globl GroundLineSide
GroundLineSide:
    addiu $sp, $sp, -0x8
    lw $v0, 0x18($sp)
    subu $a1, $a1, $a3
    subu $v0, $v0, $a2
    mult $v0, $a1
    lw $v0, 0x1C($sp)
    mfhi $t0
    mflo $t1
    subu $a0, $a0, $a2
    subu $v0, $v0, $a3
    mult $v0, $a0
    mfhi $t2
    mflo $t3
    sw $t2, 0x0($sp)
    sw $t3, 0x4($sp)
    sltu $a0, $t1, $t3
    subu $v1, $t1, $t3
    subu $v0, $t0, $t2
    subu $v0, $v0, $a0
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80060A3C GroundCellFind
# WHAT IT DOES: Finds the cell a place lies in, starting from where it was.
# HOW: Steps over any side the place lies beyond into the cell behind it, four cells at most. A wall stops it.
# Entry: the ground, the old cell, the place. Exit: the cell.
.section .text.GroundCellFind, "ax", @progbits
.globl GroundCellFind
GroundCellFind:
    addiu $sp, $sp, -0x80
    sw $s3, 0x64($sp)
    addu $s3, $a0, $zero
    sw $s4, 0x68($sp)
    addu $s4, $a2, $zero
    sw $s1, 0x5C($sp)
    addu $s1, $a1, $zero
    sw $s0, 0x58($sp)
    addu $s0, $zero, $zero
    sw $ra, 0x7C($sp)
    sw $fp, 0x78($sp)
    sw $s7, 0x74($sp)
    sw $s6, 0x70($sp)
    sw $s5, 0x6C($sp)
    sw $s2, 0x60($sp)
1:
    andi $v1, $s1, 0xFFFF
    lw $a0, 0xC($s3)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $s2, $v0, 2
    addu $a0, $s2, $a0
    lhu $v1, 0x14($a0)
    lw $a1, 0x4($s3)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lhu $v1, 0x18($a0)
    lh $a0, 0x0($v0)
    lh $a2, 0x4($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v1, 0x0($v0)
    lh $v0, 0x4($v0)
    sll $a0, $a0, 16
    sll $a2, $a2, 16
    sw $a0, 0x1C($sp)
    sw $a0, 0x10($sp)
    sw $a2, 0x2C($sp)
    sw $a2, 0x14($sp)
    lw $a0, 0x0($s4)
    lw $a1, 0x8($s4)
    sll $v1, $v1, 16
    sw $v1, 0x24($sp)
    lw $a2, 0x24($sp)
    sll $v0, $v0, 16
    sw $v0, 0x34($sp)
    jal GroundLineSide
     lw $a3, 0x34($sp)
    bgtz $v0, 2f
     nop
    bnel $v0, $zero, 3f
     andi $v1, $s1, 0xFFFF
    beql $v1, $zero, 3f
     andi $v1, $s1, 0xFFFF
2:
    lw $v0, 0xC($s3)
    addu $v0, $s2, $v0
    lh $v0, 0x0($v0)
    bgez $v0, 10f
     addu $v1, $v0, $zero
    andi $v1, $s1, 0xFFFF
3:
    lw $a0, 0xC($s3)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $s6, $v0, 2
    addu $a0, $s6, $a0
    lhu $v1, 0x1A($a0)
    lw $a1, 0x4($s3)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lhu $v1, 0x1E($a0)
    lh $a2, 0x0($v0)
    lh $a3, 0x4($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v1, 0x0($v0)
    lh $v0, 0x4($v0)
    sll $fp, $a2, 16
    addu $a2, $fp, $zero
    sll $s5, $v1, 16
    sll $s2, $v0, 16
    sw $s5, 0x10($sp)
    sw $s2, 0x14($sp)
    lw $a0, 0x0($s4)
    lw $a1, 0x8($s4)
    sll $s7, $a3, 16
    jal GroundLineSide
     addu $a3, $s7, $zero
    bgtz $v0, 4f
     nop
    bne $v0, $zero, 5f
     nop
    beq $v1, $zero, 5f
     nop
4:
    lw $v0, 0xC($s3)
    addu $v0, $s6, $v0
    lh $v0, 0x2($v0)
    bgez $v0, 10f
     addu $v1, $v0, $zero
5:
    lw $t0, 0x24($sp)
    sw $t0, 0x10($sp)
    lw $t0, 0x34($sp)
    sw $t0, 0x14($sp)
    lw $a0, 0x0($s4)
    lw $a1, 0x8($s4)
    addu $a2, $s5, $zero
    jal GroundLineSide
     addu $a3, $s2, $zero
    bgtzl $v0, 6f
     andi $v1, $s1, 0xFFFF
    bnel $v0, $zero, 8f
     sw $fp, 0x10($sp)
    beq $v1, $zero, 7f
     andi $v1, $s1, 0xFFFF
6:
    lw $a0, 0xC($s3)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    lh $v0, 0x4($v0)
    bgez $v0, 10f
     addu $v1, $v0, $zero
7:
    sw $fp, 0x10($sp)
8:
    sw $s7, 0x14($sp)
    lw $a0, 0x0($s4)
    lw $a1, 0x8($s4)
    lw $a2, 0x1C($sp)
    jal GroundLineSide
     lw $a3, 0x2C($sp)
    bgtzl $v0, 9f
     andi $v1, $s1, 0xFFFF
    bne $v0, $zero, 12f
     andi $v0, $s1, 0xFFFF
    beq $v1, $zero, 12f
     andi $v1, $s1, 0xFFFF
9:
    lw $a0, 0xC($s3)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    lh $v0, 0x6($v0)
    bltz $v0, 11f
     addu $v1, $v0, $zero
10:
    addiu $s0, $s0, 0x1
    sll $v0, $s0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x4
    bne $v0, $zero, 1b
     addu $s1, $v1, $zero
11:
    andi $v0, $s1, 0xFFFF
12:
    lw $ra, 0x7C($sp)
    lw $fp, 0x78($sp)
    lw $s7, 0x74($sp)
    lw $s6, 0x70($sp)
    lw $s5, 0x6C($sp)
    lw $s4, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 80060CDC GroundWallsPush
# WHAT IT DOES: Keeps a round thing in a cell off the walls.
# HOW: Tries the four sides that have no cell behind them. One that is nearer than the thing's radius pushes it off
#   straight; at sides 2 and 3 the ends of the wall count as round. When something has pushed, all is tried once more.
# Entry: the ground, the cell, the place, the radius, where the push goes. Exit: the push in x and z; the wall that
#   pushed last, as the number behind that side, or 0.
.section .text.GroundWallsPush, "ax", @progbits
.globl GroundWallsPush
GroundWallsPush:
    addiu $sp, $sp, -0x108
    sw $ra, 0x104($sp)
    sw $fp, 0x100($sp)
    sw $s7, 0xFC($sp)
    sw $s6, 0xF8($sp)
    sw $s5, 0xF4($sp)
    sw $s4, 0xF0($sp)
    sw $s3, 0xEC($sp)
    sw $s2, 0xE8($sp)
    sw $s1, 0xE4($sp)
    sw $s0, 0xE0($sp)
    sw $a0, 0x24($sp)
    sh $a1, 0x2E($sp)
    sh $zero, 0x7E($sp)
    sw $a2, 0x34($sp)
    lw $v0, 0x0($a2)
    lw $t6, 0x34($sp)
    mult $a3, $a3
    sw $zero, 0x8C($sp)
    sw $v0, 0x10($sp)
    lw $v0, 0x8($t6)
    subu $t7, $zero, $a3
    sw $t7, 0x9C($sp)
    sw $v0, 0x18($sp)
    mfhi $t6
    mflo $t7
    sw $t6, 0xC0($sp)
    sw $t7, 0xC4($sp)
1:
    lw $t6, 0x24($sp)
    lhu $s3, 0x2E($sp)
    lw $a1, 0xC($t6)
    sll $v0, $s3, 3
    addu $v0, $v0, $s3
    sll $v0, $v0, 2
    sw $v0, 0x94($sp)
    addu $a1, $v0, $a1
    lhu $v1, 0x1A($a1)
    sh $zero, 0x86($sp)
    lw $a2, 0x4($t6)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a2
    lh $a0, 0x0($v0)
    lh $v0, 0x4($v0)
    lhu $v1, 0x1E($a1)
    sll $a0, $a0, 16
    sll $v0, $v0, 16
    sw $v0, 0x64($sp)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a2
    sw $a0, 0x44($sp)
    lh $v1, 0x0($v0)
    lh $v0, 0x4($v0)
    lh $a0, 0x2($a1)
    sll $v1, $v1, 16
    sll $v0, $v0, 16
    sw $v1, 0x4C($sp)
    bgez $a0, 2f
     sw $v0, 0x6C($sp)
    lw $t7, 0x44($sp)
    subu $s2, $v1, $t7
    mult $s2, $s2
    lw $t6, 0x64($sp)
    mfhi $a0
    mflo $a1
    subu $s0, $v0, $t6
    nop
    mult $s0, $s0
    lw $v0, 0x10($sp)
    lw $v1, 0x18($sp)
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $t6, 0x44($sp)
    lw $t7, 0x64($sp)
    subu $v0, $v0, $t6
    subu $s7, $v1, $t7
    lw $t6, 0xD8($sp)
    lw $t7, 0xDC($sp)
    sw $v0, 0x74($sp)
    addu $a1, $a1, $t7
    sltu $v0, $a1, $t7
    addu $a0, $a0, $t6
    jal SquareRootLong
     addu $a0, $a0, $v0
    li $t6, 0x2000
    mult $s0, $t6
    addu $s6, $v0, $zero
    addu $s1, $s6, $zero
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $a0, 0xD8($sp)
    lw $a1, 0xDC($sp)
    sra $s0, $s6, 31
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    li $t6, 0x2000
    mult $s2, $t6
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $a0, 0xD8($sp)
    lw $a1, 0xDC($sp)
    addu $fp, $v1, $zero
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    addu $t1, $s7, $zero
    sra $t0, $s7, 31
    sll $v0, $v1, 16
    sra $s5, $v0, 16
    sra $s4, $v0, 31
    multu $t1, $s5
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s4
    mflo $t2
    nop
    nop
    mult $s5, $t0
    mflo $t0
    sll $v0, $fp, 16
    lw $t6, 0x74($sp)
    sra $v0, $v0, 16
    subu $s0, $zero, $v0
    mult $t6, $s0
    li $a2, 0x0
    li $a3, 0x2000
    addu $a0, $a0, $t2
    addu $a0, $a0, $t0
    mfhi $v0
    mflo $v1
    addu $t7, $v1, $a1
    sltu $t0, $t7, $a1
    addu $t6, $v0, $a0
    addu $t6, $t6, $t0
    addu $a0, $t6, $zero
    jal __divdi3
     addu $a1, $t7, $zero
    lw $t7, 0x9C($sp)
    addu $s2, $v1, $zero
    slt $v0, $t7, $s2
    beq $v0, $zero, 2f
     subu $s2, $t7, $s2
    nop
    mult $s2, $s0
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $t6, 0x24($sp)
    lw $t7, 0x94($sp)
    lw $v0, 0xC($t6)
    lw $a0, 0xD8($sp)
    lw $a1, 0xDC($sp)
    addu $v0, $t7, $v0
    lh $v0, 0x2($v0)
    li $a2, 0x0
    li $a3, 0x2000
    jal __divdi3
     sw $v0, 0x8C($sp)
    addu $t1, $s2, $zero
    sra $t0, $s2, 31
    multu $t1, $s5
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s4
    mflo $t3
    nop
    nop
    mult $s5, $t0
    mflo $t0
    li $t6, 0x1
    lw $t2, 0x10($sp)
    li $a2, 0x0
    li $a3, 0x2000
    sh $t6, 0x86($sp)
    addu $t2, $t2, $v1
    sw $t2, 0x10($sp)
    addu $a0, $a0, $t3
    jal __divdi3
     addu $a0, $a0, $t0
    lw $a0, 0x24($sp)
    lw $a3, 0x18($sp)
    addu $a1, $s3, $zero
    addiu $a2, $sp, 0x10
    addu $a3, $a3, $v1
    jal GroundCellFind
     sw $a3, 0x18($sp)
    sh $v0, 0x2E($sp)
2:
    lhu $t7, 0x2E($sp)
    lw $t6, 0x24($sp)
    sw $t7, 0xA4($sp)
    lw $a1, 0xC($t6)
    sll $v0, $t7, 3
    addu $v0, $v0, $t7
    sll $v0, $v0, 2
    sw $v0, 0xAC($sp)
    addu $a1, $v0, $a1
    lhu $v1, 0x14($a1)
    lw $a2, 0x4($t6)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a2
    lh $a0, 0x0($v0)
    lh $v0, 0x4($v0)
    lhu $v1, 0x18($a1)
    sll $a0, $a0, 16
    sll $v0, $v0, 16
    sw $v0, 0x54($sp)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a2
    sw $a0, 0x3C($sp)
    lh $v1, 0x0($v0)
    lh $v0, 0x4($v0)
    lh $a0, 0x0($a1)
    sll $s3, $v1, 16
    sll $v0, $v0, 16
    bgez $a0, 3f
     sw $v0, 0x5C($sp)
    lw $t7, 0x3C($sp)
    subu $s2, $t7, $s3
    mult $s2, $s2
    lw $t6, 0x54($sp)
    mfhi $a0
    mflo $a1
    subu $s0, $t6, $v0
    nop
    mult $s0, $s0
    lw $v1, 0x18($sp)
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $t6, 0x5C($sp)
    lw $v0, 0x10($sp)
    subu $s7, $v1, $t6
    lw $t6, 0xD8($sp)
    lw $t7, 0xDC($sp)
    subu $v0, $v0, $s3
    sw $v0, 0x74($sp)
    addu $a1, $a1, $t7
    sltu $v0, $a1, $t7
    addu $a0, $a0, $t6
    jal SquareRootLong
     addu $a0, $a0, $v0
    li $t6, 0x2000
    mult $s0, $t6
    addu $s6, $v0, $zero
    addu $s1, $s6, $zero
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $a0, 0xD8($sp)
    lw $a1, 0xDC($sp)
    sra $s0, $s6, 31
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    li $t6, 0x2000
    mult $s2, $t6
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $a0, 0xD8($sp)
    lw $a1, 0xDC($sp)
    addu $fp, $v1, $zero
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    addu $t1, $s7, $zero
    sra $t0, $s7, 31
    sll $v0, $v1, 16
    sra $s5, $v0, 16
    sra $s4, $v0, 31
    multu $t1, $s5
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s4
    mflo $t2
    nop
    nop
    mult $s5, $t0
    mflo $t0
    sll $v0, $fp, 16
    lw $t6, 0x74($sp)
    sra $v0, $v0, 16
    subu $s0, $zero, $v0
    mult $t6, $s0
    li $a2, 0x0
    li $a3, 0x2000
    addu $a0, $a0, $t2
    addu $a0, $a0, $t0
    mfhi $v0
    mflo $v1
    addu $t7, $v1, $a1
    sltu $t0, $t7, $a1
    addu $t6, $v0, $a0
    addu $t6, $t6, $t0
    addu $a0, $t6, $zero
    jal __divdi3
     addu $a1, $t7, $zero
    lw $t7, 0x9C($sp)
    addu $s2, $v1, $zero
    slt $v0, $t7, $s2
    beq $v0, $zero, 3f
     subu $s2, $t7, $s2
    nop
    mult $s2, $s0
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $t6, 0x24($sp)
    lw $t7, 0xAC($sp)
    lw $v0, 0xC($t6)
    lw $a0, 0xD8($sp)
    lw $a1, 0xDC($sp)
    addu $v0, $t7, $v0
    lh $v0, 0x0($v0)
    li $a2, 0x0
    li $a3, 0x2000
    jal __divdi3
     sw $v0, 0x8C($sp)
    addu $t1, $s2, $zero
    sra $t0, $s2, 31
    multu $t1, $s5
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s4
    mflo $t3
    nop
    nop
    mult $s5, $t0
    mflo $t0
    li $t6, 0x1
    lw $t2, 0x10($sp)
    li $a2, 0x0
    li $a3, 0x2000
    sh $t6, 0x86($sp)
    addu $t2, $t2, $v1
    sw $t2, 0x10($sp)
    addu $a0, $a0, $t3
    jal __divdi3
     addu $a0, $a0, $t0
    lw $a0, 0x24($sp)
    lw $a3, 0x18($sp)
    lw $a1, 0xA4($sp)
    addiu $a2, $sp, 0x10
    addu $a3, $a3, $v1
    jal GroundCellFind
     sw $a3, 0x18($sp)
    sh $v0, 0x2E($sp)
3:
    lhu $t7, 0x2E($sp)
    lw $t6, 0x24($sp)
    sw $t7, 0xB4($sp)
    lw $v0, 0xC($t6)
    sll $v1, $t7, 3
    addu $v1, $v1, $t7
    sll $v1, $v1, 2
    sw $v1, 0xBC($sp)
    addu $v0, $v1, $v0
    lh $v0, 0x4($v0)
    bgez $v0, 7f
     nop
    lw $t7, 0x4C($sp)
    subu $s2, $s3, $t7
    mult $s2, $s2
    lw $t6, 0x5C($sp)
    lw $t7, 0x6C($sp)
    mfhi $a0
    mflo $a1
    subu $s0, $t6, $t7
    nop
    mult $s0, $s0
    lw $v0, 0x10($sp)
    lw $v1, 0x18($sp)
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $t6, 0x4C($sp)
    lw $t7, 0x6C($sp)
    subu $v0, $v0, $t6
    subu $s7, $v1, $t7
    lw $t6, 0xD8($sp)
    lw $t7, 0xDC($sp)
    sw $v0, 0x74($sp)
    addu $a1, $a1, $t7
    sltu $v0, $a1, $t7
    addu $a0, $a0, $t6
    jal SquareRootLong
     addu $a0, $a0, $v0
    li $t6, 0x2000
    mult $s0, $t6
    addu $s6, $v0, $zero
    addu $s1, $s6, $zero
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $a0, 0xD8($sp)
    lw $a1, 0xDC($sp)
    sra $s0, $s6, 31
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    li $t6, 0x2000
    mult $s2, $t6
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $a0, 0xD8($sp)
    lw $a1, 0xDC($sp)
    addu $fp, $v1, $zero
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    lw $t3, 0x74($sp)
    sll $v0, $v1, 16
    sra $s5, $v0, 16
    sra $s4, $v0, 31
    sra $t2, $t3, 31
    multu $t3, $s5
    addu $s3, $s7, $zero
    sra $s2, $s7, 31
    sll $a2, $fp, 16
    sra $s0, $a2, 16
    mfhi $a0
    mflo $a1
    addu $v1, $s0, $zero
    sra $v0, $a2, 31
    multu $s3, $v1
    mfhi $t0
    mflo $t1
    nop
    nop
    mult $t3, $s4
    mflo $t4
    nop
    nop
    mult $s5, $t2
    mflo $t2
    nop
    nop
    mult $s3, $v0
    mflo $t5
    nop
    nop
    mult $v1, $s2
    mflo $v0
    li $a2, 0x0
    li $a3, 0x2000
    addu $a0, $a0, $t4
    addu $a0, $a0, $t2
    addu $t0, $t0, $t5
    addu $t0, $t0, $v0
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal __divdi3
     addu $a0, $a0, $v0
    nop
    multu $s3, $s5
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $s3, $s4
    mflo $t2
    nop
    nop
    mult $s5, $s2
    mflo $s2
    lw $t6, 0x74($sp)
    subu $s7, $zero, $s0
    mult $t6, $s7
    addu $s0, $v1, $zero
    li $a2, 0x0
    li $a3, 0x2000
    addu $a0, $a0, $t2
    addu $a0, $a0, $s2
    mfhi $t0
    mflo $t1
    addu $t7, $t1, $a1
    sltu $v0, $t7, $a1
    addu $t6, $t0, $a0
    addu $t6, $t6, $v0
    addu $a0, $t6, $zero
    jal __divdi3
     addu $a1, $t7, $zero
    lw $t7, 0x9C($sp)
    addu $s2, $v1, $zero
    slt $v0, $t7, $s2
    beq $v0, $zero, 7f
     slt $v0, $zero, $s0
    slt $v1, $s0, $s6
    and $v0, $v0, $v1
    bne $v0, $zero, 6f
     nop
    bgez $s2, 6f
     nop
    bgez $s0, 4f
     subu $v0, $s6, $s0
    j 5f
     mult $s0, $s0
4:
    nop
    mult $v0, $v0
5:
    mfhi $v0
    mflo $v1
    nop
    nop
    mult $s2, $s2
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    addu $a3, $v1, $t7
    sltu $a0, $a3, $t7
    addu $a2, $v0, $t6
    addu $a2, $a2, $a0
    lw $t6, 0xC0($sp)
    slt $v0, $a2, $t6
    bne $v0, $zero, 6f
     nop
    bne $t6, $a2, 7f
     nop
    lw $t7, 0xC4($sp)
    sltu $v0, $a3, $t7
    beq $v0, $zero, 7f
     nop
6:
    lw $t6, 0x9C($sp)
    subu $s2, $t6, $s2
    mult $s2, $s7
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $t6, 0x24($sp)
    lw $t7, 0xBC($sp)
    lw $v0, 0xC($t6)
    lw $a0, 0xD8($sp)
    lw $a1, 0xDC($sp)
    addu $v0, $t7, $v0
    lh $v0, 0x4($v0)
    li $a2, 0x0
    li $a3, 0x2000
    jal __divdi3
     sw $v0, 0x8C($sp)
    addu $t1, $s2, $zero
    sra $t0, $s2, 31
    multu $t1, $s5
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s4
    mflo $t3
    nop
    nop
    mult $s5, $t0
    mflo $t0
    li $t6, 0x1
    lw $t2, 0x10($sp)
    li $a2, 0x0
    li $a3, 0x2000
    sh $t6, 0x86($sp)
    addu $t2, $t2, $v1
    sw $t2, 0x10($sp)
    addu $a0, $a0, $t3
    jal __divdi3
     addu $a0, $a0, $t0
    lw $a0, 0x24($sp)
    lw $a3, 0x18($sp)
    lw $a1, 0xB4($sp)
    addiu $a2, $sp, 0x10
    addu $a3, $a3, $v1
    jal GroundCellFind
     sw $a3, 0x18($sp)
    sh $v0, 0x2E($sp)
7:
    lhu $t7, 0x2E($sp)
    lw $t6, 0x24($sp)
    sw $t7, 0xCC($sp)
    lw $v0, 0xC($t6)
    sll $v1, $t7, 3
    addu $v1, $v1, $t7
    sll $v1, $v1, 2
    sw $v1, 0xD4($sp)
    addu $v0, $v1, $v0
    lh $v0, 0x6($v0)
    bgez $v0, 11f
     nop
    lw $t7, 0x44($sp)
    lw $t6, 0x3C($sp)
    subu $s2, $t7, $t6
    mult $s2, $s2
    lw $t6, 0x64($sp)
    lw $t7, 0x54($sp)
    mfhi $a0
    mflo $a1
    subu $s0, $t6, $t7
    nop
    mult $s0, $s0
    lw $v0, 0x10($sp)
    lw $v1, 0x18($sp)
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $t6, 0x3C($sp)
    lw $t7, 0x54($sp)
    subu $v0, $v0, $t6
    subu $s7, $v1, $t7
    lw $t6, 0xD8($sp)
    lw $t7, 0xDC($sp)
    sw $v0, 0x74($sp)
    addu $a1, $a1, $t7
    sltu $v0, $a1, $t7
    addu $a0, $a0, $t6
    jal SquareRootLong
     addu $a0, $a0, $v0
    li $t6, 0x2000
    mult $s0, $t6
    addu $s6, $v0, $zero
    addu $s1, $s6, $zero
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $a0, 0xD8($sp)
    lw $a1, 0xDC($sp)
    sra $s0, $s6, 31
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    li $t6, 0x2000
    mult $s2, $t6
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $a0, 0xD8($sp)
    lw $a1, 0xDC($sp)
    addu $fp, $v1, $zero
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    lw $t3, 0x74($sp)
    sll $v0, $v1, 16
    sra $s5, $v0, 16
    sra $s4, $v0, 31
    sra $t2, $t3, 31
    multu $t3, $s5
    addu $s3, $s7, $zero
    sra $s2, $s7, 31
    sll $a2, $fp, 16
    sra $s0, $a2, 16
    mfhi $a0
    mflo $a1
    addu $v1, $s0, $zero
    sra $v0, $a2, 31
    multu $s3, $v1
    mfhi $t0
    mflo $t1
    nop
    nop
    mult $t3, $s4
    mflo $t4
    nop
    nop
    mult $s5, $t2
    mflo $t2
    nop
    nop
    mult $s3, $v0
    mflo $t5
    nop
    nop
    mult $v1, $s2
    mflo $v0
    li $a2, 0x0
    li $a3, 0x2000
    addu $a0, $a0, $t4
    addu $a0, $a0, $t2
    addu $t0, $t0, $t5
    addu $t0, $t0, $v0
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal __divdi3
     addu $a0, $a0, $v0
    nop
    multu $s3, $s5
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $s3, $s4
    mflo $t2
    nop
    nop
    mult $s5, $s2
    mflo $s2
    lw $t6, 0x74($sp)
    subu $s7, $zero, $s0
    mult $t6, $s7
    addu $s0, $v1, $zero
    li $a2, 0x0
    li $a3, 0x2000
    addu $a0, $a0, $t2
    addu $a0, $a0, $s2
    mfhi $t0
    mflo $t1
    addu $t7, $t1, $a1
    sltu $v0, $t7, $a1
    addu $t6, $t0, $a0
    addu $t6, $t6, $v0
    addu $a0, $t6, $zero
    jal __divdi3
     addu $a1, $t7, $zero
    lw $t7, 0x9C($sp)
    addu $s2, $v1, $zero
    slt $v0, $t7, $s2
    beq $v0, $zero, 11f
     slt $v0, $zero, $s0
    slt $v1, $s0, $s6
    and $v0, $v0, $v1
    bne $v0, $zero, 10f
     nop
    bgez $s2, 10f
     nop
    bgez $s0, 8f
     subu $v0, $s6, $s0
    j 9f
     mult $s0, $s0
8:
    nop
    mult $v0, $v0
9:
    mfhi $v0
    mflo $v1
    nop
    nop
    mult $s2, $s2
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    addu $a3, $v1, $t7
    sltu $a0, $a3, $t7
    addu $a2, $v0, $t6
    addu $a2, $a2, $a0
    lw $t6, 0xC0($sp)
    slt $v0, $a2, $t6
    bne $v0, $zero, 10f
     nop
    bne $t6, $a2, 11f
     nop
    lw $t7, 0xC4($sp)
    sltu $v0, $a3, $t7
    beq $v0, $zero, 11f
     nop
10:
    lw $t6, 0x9C($sp)
    subu $s2, $t6, $s2
    mult $s2, $s7
    mfhi $t6
    mflo $t7
    sw $t6, 0xD8($sp)
    sw $t7, 0xDC($sp)
    lw $t6, 0x24($sp)
    lw $t7, 0xD4($sp)
    lw $v0, 0xC($t6)
    lw $a0, 0xD8($sp)
    lw $a1, 0xDC($sp)
    addu $v0, $t7, $v0
    lh $v0, 0x6($v0)
    li $a2, 0x0
    li $a3, 0x2000
    jal __divdi3
     sw $v0, 0x8C($sp)
    addu $t1, $s2, $zero
    sra $t0, $s2, 31
    multu $t1, $s5
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $t1, $s4
    mflo $t3
    nop
    nop
    mult $s5, $t0
    mflo $t0
    li $t6, 0x1
    lw $t2, 0x10($sp)
    li $a2, 0x0
    li $a3, 0x2000
    sh $t6, 0x86($sp)
    addu $t2, $t2, $v1
    sw $t2, 0x10($sp)
    addu $a0, $a0, $t3
    jal __divdi3
     addu $a0, $a0, $t0
    lw $a0, 0x24($sp)
    lw $a3, 0x18($sp)
    lw $a1, 0xCC($sp)
    addiu $a2, $sp, 0x10
    addu $a3, $a3, $v1
    jal GroundCellFind
     sw $a3, 0x18($sp)
    sh $v0, 0x2E($sp)
11:
    lhu $t7, 0x7E($sp)
    lhu $t6, 0x86($sp)
    addiu $v0, $t7, 0x1
    xori $v1, $t6, 0x1
    sh $v0, 0x7E($sp)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    xori $v0, $v0, 0x2
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 1b
     nop
    lw $t7, 0x34($sp)
    lw $v0, 0x10($sp)
    lw $v1, 0x0($t7)
    lw $t6, 0x118($sp)
    subu $v0, $v0, $v1
    sw $v0, 0x0($t6)
    lw $v1, 0x18($sp)
    lw $a0, 0x8($t7)
    lw $v0, 0x8C($sp)
    subu $v1, $v1, $a0
    sw $v1, 0x8($t6)
    lw $ra, 0x104($sp)
    lw $fp, 0x100($sp)
    lw $s7, 0xFC($sp)
    lw $s6, 0xF8($sp)
    lw $s5, 0xF4($sp)
    lw $s4, 0xF0($sp)
    lw $s3, 0xEC($sp)
    lw $s2, 0xE8($sp)
    lw $s1, 0xE4($sp)
    lw $s0, 0xE0($sp)
    jr $ra
     addiu $sp, $sp, 0x108

# @routine 80061A64 GroundFloorHeight
# WHAT IT DOES: Gives the height of the ground at a place in a cell.
# HOW: Finds the triangle under it and takes the height of that plane. Edges that were tried with the triangle before
#   are passed over.
# Entry: the ground, the cell, the place. Exit: the height; NO_GROUND when there is none.
.section .text.GroundFloorHeight, "ax", @progbits
.globl GroundFloorHeight
GroundFloorHeight:
    addiu $sp, $sp, -0x60
    sw $s0, 0x38($sp)
    addu $s0, $a0, $zero
    andi $a1, $a1, 0xFFFF
    sw $ra, 0x5C($sp)
    sw $fp, 0x58($sp)
    sw $s7, 0x54($sp)
    sw $s6, 0x50($sp)
    sw $s5, 0x4C($sp)
    sw $s4, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s2, 0x40($sp)
    sw $s1, 0x3C($sp)
    lw $v0, 0xC($s0)
    sll $v1, $a1, 3
    addu $v1, $v1, $a1
    sll $v1, $v1, 2
    addu $v0, $v1, $v0
    lhu $t4, 0xC($v0)
    sw $t4, 0x1C($sp)
    lhu $v0, 0xE($v0)
    addu $s2, $a2, $zero
    sll $fp, $t4, 3
    addu $v0, $t4, $v0
    slt $v0, $t4, $v0
    beq $v0, $zero, 5f
     sw $v1, 0x24($sp)
1:
    lw $a0, 0x8($s0)
    addu $a0, $fp, $a0
    lhu $v1, 0x0($a0)
    lw $a1, 0x4($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lhu $v1, 0x2($a0)
    lh $s7, 0x0($v0)
    lh $s6, 0x4($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lhu $v1, 0x4($a0)
    lh $s5, 0x0($v0)
    lh $s4, 0x4($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lbu $v1, 0x6($a0)
    lh $s3, 0x0($v0)
    lh $s1, 0x4($v0)
    andi $v1, $v1, 0x1
    bne $v1, $zero, 2f
     sll $v0, $s5, 16
    sw $v0, 0x10($sp)
    sll $v0, $s4, 16
    sw $v0, 0x14($sp)
    lw $a0, 0x0($s2)
    lw $a1, 0x8($s2)
    sll $a2, $s7, 16
    jal GroundLineSide
     sll $a3, $s6, 16
    bltz $v0, 4f
     nop
2:
    lw $v0, 0x8($s0)
    addu $v0, $fp, $v0
    lbu $v0, 0x6($v0)
    andi $v0, $v0, 0x2
    bne $v0, $zero, 3f
     sll $t0, $s7, 16
    sll $v0, $s3, 16
    sw $v0, 0x10($sp)
    sll $v0, $s1, 16
    sw $v0, 0x14($sp)
    lw $a0, 0x0($s2)
    lw $a1, 0x8($s2)
    sll $a2, $s5, 16
    jal GroundLineSide
     sll $a3, $s4, 16
    bltz $v0, 4f
     sll $t0, $s7, 16
3:
    sll $t3, $s6, 16
    sw $t0, 0x10($sp)
    sw $t3, 0x14($sp)
    lw $a0, 0x0($s2)
    lw $a1, 0x8($s2)
    sll $a2, $s3, 16
    sll $a3, $s1, 16
    sw $t0, 0x28($sp)
    jal GroundLineSide
     sw $t3, 0x2C($sp)
    lw $t0, 0x28($sp)
    lw $t3, 0x2C($sp)
    bltz $v0, 4f
     subu $s4, $s4, $s6
    lw $a0, 0x8($s0)
    addu $a0, $fp, $a0
    lhu $v1, 0x0($a0)
    lw $a3, 0x4($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    lhu $v1, 0x4($a0)
    addu $v0, $v0, $a3
    lh $s0, 0x2($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a3
    lh $a1, 0x2($v0)
    lhu $v1, 0x2($a0)
    subu $a1, $a1, $s0
    mult $a1, $s4
    mflo $a2
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a3
    lh $v1, 0x2($v0)
    subu $s1, $s1, $s6
    subu $v1, $v1, $s0
    mult $s1, $v1
    mflo $a3
    subu $s5, $s5, $s7
    nop
    mult $s1, $s5
    mflo $a0
    subu $s3, $s3, $s7
    nop
    mult $s3, $s4
    mflo $t2
    nop
    nop
    mult $s3, $v1
    mflo $v1
    nop
    nop
    mult $a1, $s5
    mflo $a1
    lw $v0, 0x0($s2)
    subu $s7, $v0, $t0
    subu $a2, $a2, $a3
    mult $a2, $s7
    lw $v0, 0x8($s2)
    mfhi $t0
    mflo $t1
    subu $s6, $v0, $t3
    subu $v1, $v1, $a1
    mult $v1, $s6
    subu $a0, $a0, $t2
    addu $a3, $a0, $zero
    sra $a2, $a0, 31
    subu $a1, $zero, $t1
    subu $a0, $zero, $t0
    sltu $v0, $zero, $a1
    subu $a0, $a0, $v0
    mfhi $t4
    mflo $t5
    sw $t4, 0x30($sp)
    sw $t5, 0x34($sp)
    sltu $v0, $a1, $t5
    subu $a1, $a1, $t5
    subu $a0, $a0, $t4
    jal __divdi3
     subu $a0, $a0, $v0
    sll $s0, $s0, 16
    j 6f
     addu $v0, $v1, $s0
4:
    lw $v0, 0xC($s0)
    lw $t4, 0x24($sp)
    lw $t5, 0x1C($sp)
    addu $v0, $t4, $v0
    lhu $v1, 0xC($v0)
    lhu $v0, 0xE($v0)
    addiu $fp, $fp, 0x8
    addiu $t5, $t5, 0x1
    addu $v1, $v1, $v0
    slt $v1, $t5, $v1
    bne $v1, $zero, 1b
     sw $t5, 0x1C($sp)
5:
    lui $v0, 0xC180                      # 0xC1800000
6:
    lw $ra, 0x5C($sp)
    lw $fp, 0x58($sp)
    lw $s7, 0x54($sp)
    lw $s6, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 80061D6C GroundFloorPlane
# WHAT IT DOES: Gives the height of the ground at a place in a cell, and which way the ground faces there.
# HOW: As GroundFloorHeight; the direction is the plane's normal, as long as the triangle is large.
# Entry: the ground, the cell, the place, where the direction goes. Exit: the height, the direction; NO_GROUND, and no
#   direction, when there is none.
.section .text.GroundFloorPlane, "ax", @progbits
.globl GroundFloorPlane
GroundFloorPlane:
    addiu $sp, $sp, -0x68
    sw $s6, 0x58($sp)
    addu $s6, $a0, $zero
    andi $a1, $a1, 0xFFFF
    sw $ra, 0x64($sp)
    sw $fp, 0x60($sp)
    sw $s7, 0x5C($sp)
    sw $s5, 0x54($sp)
    sw $s4, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s2, 0x48($sp)
    sw $s1, 0x44($sp)
    sw $s0, 0x40($sp)
    lw $v0, 0xC($s6)
    sll $v1, $a1, 3
    addu $v1, $v1, $a1
    sll $v1, $v1, 2
    addu $v0, $v1, $v0
    lhu $fp, 0xC($v0)
    sw $a3, 0x1C($sp)
    sll $t6, $fp, 3
    sw $t6, 0x2C($sp)
    lhu $v0, 0xE($v0)
    addu $s1, $a2, $zero
    addu $v0, $fp, $v0
    slt $v0, $fp, $v0
    beq $v0, $zero, 5f
     sw $v1, 0x24($sp)
1:
    lw $a0, 0x8($s6)
    lw $t7, 0x2C($sp)
    addu $a0, $t7, $a0
    lhu $v1, 0x0($a0)
    lw $a1, 0x4($s6)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lhu $v1, 0x2($a0)
    lh $s7, 0x0($v0)
    lh $s5, 0x4($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lhu $v1, 0x4($a0)
    lh $s4, 0x0($v0)
    lh $s3, 0x4($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lbu $v1, 0x6($a0)
    lh $s2, 0x0($v0)
    lh $s0, 0x4($v0)
    andi $v1, $v1, 0x1
    bne $v1, $zero, 2f
     sll $v0, $s4, 16
    sw $v0, 0x10($sp)
    sll $v0, $s3, 16
    sw $v0, 0x14($sp)
    lw $a0, 0x0($s1)
    lw $a1, 0x8($s1)
    sll $a2, $s7, 16
    jal GroundLineSide
     sll $a3, $s5, 16
    bltz $v0, 4f
     nop
2:
    lw $v0, 0x8($s6)
    lw $t6, 0x2C($sp)
    addu $v0, $t6, $v0
    lbu $v0, 0x6($v0)
    andi $v0, $v0, 0x2
    bne $v0, $zero, 3f
     sll $t2, $s7, 16
    sll $v0, $s2, 16
    sw $v0, 0x10($sp)
    sll $v0, $s0, 16
    sw $v0, 0x14($sp)
    lw $a0, 0x0($s1)
    lw $a1, 0x8($s1)
    sll $a2, $s4, 16
    jal GroundLineSide
     sll $a3, $s3, 16
    bltz $v0, 4f
     sll $t2, $s7, 16
3:
    sll $t4, $s5, 16
    sw $t2, 0x10($sp)
    sw $t4, 0x14($sp)
    lw $a0, 0x0($s1)
    lw $a1, 0x8($s1)
    sll $a2, $s2, 16
    sll $a3, $s0, 16
    sw $t2, 0x30($sp)
    jal GroundLineSide
     sw $t4, 0x34($sp)
    lw $t2, 0x30($sp)
    lw $t4, 0x34($sp)
    bltz $v0, 4f
     subu $s3, $s3, $s5
    lw $a0, 0x8($s6)
    lw $t7, 0x2C($sp)
    addu $a0, $t7, $a0
    lhu $v1, 0x0($a0)
    lw $a1, 0x4($s6)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    lhu $v1, 0x4($a0)
    addu $v0, $v0, $a1
    lh $t0, 0x2($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a2, 0x2($v0)
    lhu $v1, 0x2($a0)
    subu $a2, $a2, $t0
    mult $a2, $s3
    mflo $a3
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v1, 0x2($v0)
    subu $s0, $s0, $s5
    subu $v1, $v1, $t0
    mult $s0, $v1
    mflo $v0
    subu $s4, $s4, $s7
    nop
    mult $s0, $s4
    mflo $a0
    subu $s2, $s2, $s7
    nop
    mult $s2, $s3
    mflo $t1
    nop
    nop
    mult $s2, $v1
    mflo $v1
    nop
    nop
    mult $a2, $s4
    mflo $a2
    lw $t6, 0x1C($sp)
    lw $a1, 0x0($s1)
    lw $t0, 0x8($s1)
    subu $a3, $a3, $v0
    sw $a3, 0x0($t6)
    lw $v0, 0x0($t6)
    subu $s7, $a1, $t2
    mult $v0, $s7
    mfhi $t2
    mflo $t3
    subu $s5, $t0, $t4
    subu $v1, $v1, $a2
    mult $v1, $s5
    subu $a0, $a0, $t1
    sw $a0, 0x4($t6)
    mfhi $t6
    mflo $t7
    sw $t6, 0x38($sp)
    sw $t7, 0x3C($sp)
    lw $t6, 0x1C($sp)
    lw $a2, 0x4($t6)
    subu $a1, $zero, $t3
    subu $a0, $zero, $t2
    sltu $v0, $zero, $a1
    subu $a0, $a0, $v0
    sw $v1, 0x8($t6)
    lw $t6, 0x38($sp)
    lw $t7, 0x3C($sp)
    addu $a3, $a2, $zero
    sra $a2, $a2, 31
    sltu $v0, $a1, $t7
    subu $a1, $a1, $t7
    subu $a0, $a0, $t6
    jal __divdi3
     subu $a0, $a0, $v0
    lw $a0, 0x8($s6)
    lw $t7, 0x2C($sp)
    addu $a0, $t7, $a0
    lhu $a1, 0x0($a0)
    lw $a2, 0x4($s6)
    sll $a0, $a1, 1
    addu $a0, $a0, $a1
    sll $a0, $a0, 1
    addu $a0, $a0, $a2
    lh $a0, 0x2($a0)
    sll $a0, $a0, 16
    j 6f
     addu $v0, $v1, $a0
4:
    lw $v0, 0xC($s6)
    lw $t6, 0x24($sp)
    lw $t7, 0x2C($sp)
    addu $v0, $t6, $v0
    lhu $v1, 0xC($v0)
    lhu $v0, 0xE($v0)
    addiu $fp, $fp, 0x1
    addiu $t7, $t7, 0x8
    addu $v1, $v1, $v0
    slt $v1, $fp, $v1
    bne $v1, $zero, 1b
     sw $t7, 0x2C($sp)
5:
    lui $v0, 0xC180                      # 0xC1800000
6:
    lw $ra, 0x64($sp)
    lw $fp, 0x60($sp)
    lw $s7, 0x5C($sp)
    lw $s6, 0x58($sp)
    lw $s5, 0x54($sp)
    lw $s4, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 800620D0 GroundCellAlong
# WHAT IT DOES: Tells how far along the course a place lies in its cell.
# HOW: Measures it from the middle of side 1 along the line to the middle of side 0, in whole numbers.
# Entry: the ground, the cell, the place. Exit: the distance.
.section .text.GroundCellAlong, "ax", @progbits
.globl GroundCellAlong
GroundCellAlong:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    andi $a1, $a1, 0xFFFF
    sw $ra, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0xC($s1)
    sll $s0, $a1, 3
    addu $s0, $s0, $a1
    sll $s0, $s0, 2
    addu $v0, $s0, $v0
    lhu $a0, 0x16($v0)
    lw $a3, 0x4($s1)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v1, $v1, 1
    lhu $a0, 0x1C($v0)
    addu $v1, $v1, $a3
    lh $a1, 0x0($v1)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a3
    lh $a0, 0x0($v0)
    subu $s4, $a1, $a0
    mult $s4, $s4
    mflo $a3
    lh $v1, 0x4($v1)
    lh $v0, 0x4($v0)
    subu $s3, $v1, $v0
    mult $s3, $s3
    mflo $v0
    addu $s2, $a2, $zero
    addu $a3, $a3, $v0
    addu $a1, $a3, $zero
    jal SquareRootLong
     sra $a0, $a3, 31
    sll $a1, $s4, 13
    div $zero, $a1, $v0
    bne $v0, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v0, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 2f
     nop
    break 6
2:
    mflo $a1
    sll $a0, $s3, 13
    nop
    div $zero, $a0, $v0
    bne $v0, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v0, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $a0, $at, 4f
     nop
    break 6
4:
    mflo $a0
    lw $v0, 0xC($s1)
    addu $s0, $s0, $v0
    lhu $v1, 0x1C($s0)
    lh $a3, 0x0($s2)
    lw $a2, 0x4($s1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a2
    lh $v1, 0x0($v0)
    subu $s4, $a3, $v1
    mult $a1, $s4
    mflo $a1
    lh $v0, 0x4($v0)
    lh $v1, 0x8($s2)
    subu $s3, $v1, $v0
    mult $a0, $s3
    mflo $a0
    addu $v0, $a1, $a0
    nop
    bltzl $v0, 5f
     addiu $v0, $v0, 0x1FFF
5:
    sll $v0, $v0, 3
    sra $v0, $v0, 16
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80062254 GroundCellNumber
# WHAT IT DOES: Gives the number a cell holds at 0A, by which its place in the course is known.
# HOW: Reads it.
# Entry: the ground, the cell. Exit: the number.
.section .text.GroundCellNumber, "ax", @progbits
.globl GroundCellNumber
GroundCellNumber:
    andi $a1, $a1, 0xFFFF
    lw $v1, 0xC($a0)
    sll $v0, $a1, 3
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    jr $ra
     lh $v0, 0xA($v0)

# @routine 80062274 GroundRoofRoom
# WHAT IT DOES: Tells how much room there is above a height at a place in a cell.
# HOW: Finds the triangle that hangs over the place, whose corners go the other way round, and takes the height of that
#   plane.
# Entry: the ground, the cell, the place, the height. Exit: the room; NO_ROOF less the height when nothing hangs there.
.section .text.GroundRoofRoom, "ax", @progbits
.globl GroundRoofRoom
GroundRoofRoom:
    addiu $sp, $sp, -0x90
    andi $a1, $a1, 0xFFFF
    sw $ra, 0x8C($sp)
    sw $fp, 0x88($sp)
    sw $s7, 0x84($sp)
    sw $s6, 0x80($sp)
    sw $s5, 0x7C($sp)
    sw $s4, 0x78($sp)
    sw $s3, 0x74($sp)
    sw $s2, 0x70($sp)
    sw $s1, 0x6C($sp)
    sw $s0, 0x68($sp)
    sw $a0, 0x1C($sp)
    lw $v0, 0xC($a0)
    sll $v1, $a1, 3
    addu $v1, $v1, $a1
    sll $v1, $v1, 2
    addu $v0, $v1, $v0
    lhu $t4, 0x10($v0)
    sw $a3, 0x24($sp)
    sw $t4, 0x2C($sp)
    lhu $v0, 0x12($v0)
    addu $s3, $a2, $zero
    addu $v0, $t4, $v0
    slt $v0, $t4, $v0
    beq $v0, $zero, 3f
     sw $v1, 0x44($sp)
1:
    lw $t5, 0x1C($sp)
    lw $t4, 0x2C($sp)
    lw $a0, 0x8($t5)
    sll $t4, $t4, 3
    sw $t4, 0x4C($sp)
    addu $a0, $t4, $a0
    lhu $v1, 0x0($a0)
    lw $a1, 0x4($t5)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $t5, 0x0($v0)
    lhu $v1, 0x4($a0)
    sw $t5, 0x34($sp)
    lh $v0, 0x4($v0)
    sll $t4, $t5, 16
    sw $v0, 0x3C($sp)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lhu $v1, 0x2($a0)
    lh $fp, 0x0($v0)
    lh $s7, 0x4($v0)
    lw $t5, 0x3C($sp)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $s6, 0x0($v0)
    lh $s5, 0x4($v0)
    sll $s4, $fp, 16
    sll $s2, $s7, 16
    sw $s4, 0x10($sp)
    sw $s2, 0x14($sp)
    lw $a0, 0x0($s3)
    lw $a1, 0x8($s3)
    sw $t4, 0x54($sp)
    lw $a2, 0x54($sp)
    sll $t5, $t5, 16
    sw $t5, 0x5C($sp)
    jal GroundLineSide
     lw $a3, 0x5C($sp)
    bltz $v0, 2f
     sll $s1, $s6, 16
    sll $s0, $s5, 16
    sw $s1, 0x10($sp)
    sw $s0, 0x14($sp)
    lw $a0, 0x0($s3)
    lw $a1, 0x8($s3)
    addu $a2, $s4, $zero
    jal GroundLineSide
     addu $a3, $s2, $zero
    bltz $v0, 2f
     addu $a2, $s1, $zero
    lw $t4, 0x54($sp)
    lw $t5, 0x5C($sp)
    sw $t4, 0x10($sp)
    sw $t5, 0x14($sp)
    lw $a0, 0x0($s3)
    lw $a1, 0x8($s3)
    jal GroundLineSide
     addu $a3, $s0, $zero
    bltz $v0, 2f
     nop
    lw $t4, 0x1C($sp)
    lw $t5, 0x4C($sp)
    lw $a0, 0x8($t4)
    addu $a0, $t5, $a0
    lhu $v1, 0x0($a0)
    lw $a3, 0x4($t4)
    lw $t4, 0x3C($sp)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    lhu $v1, 0x2($a0)
    addu $v0, $v0, $a3
    lh $s0, 0x2($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a3
    lh $a1, 0x2($v0)
    subu $s7, $s7, $t4
    lhu $v1, 0x4($a0)
    subu $a1, $a1, $s0
    mult $a1, $s7
    mflo $a2
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a3
    lh $v1, 0x2($v0)
    subu $s5, $s5, $t4
    subu $v1, $v1, $s0
    mult $s5, $v1
    mflo $a3
    lw $t4, 0x34($sp)
    subu $fp, $fp, $t4
    mult $s5, $fp
    mflo $a0
    subu $s6, $s6, $t4
    nop
    mult $s6, $s7
    mflo $t2
    nop
    nop
    mult $s6, $v1
    mflo $v1
    nop
    nop
    mult $a1, $fp
    mflo $a1
    lw $t4, 0x54($sp)
    lw $v0, 0x0($s3)
    subu $v0, $v0, $t4
    sw $v0, 0x34($sp)
    subu $a2, $a2, $a3
    mult $a2, $v0
    lw $t4, 0x5C($sp)
    lw $v0, 0x8($s3)
    subu $v1, $v1, $a1
    subu $v0, $v0, $t4
    mfhi $t0
    mflo $t1
    addu $t4, $v0, $zero
    sw $v0, 0x3C($sp)
    mult $v1, $t4
    subu $a0, $a0, $t2
    addu $a3, $a0, $zero
    sra $a2, $a0, 31
    subu $a1, $zero, $t1
    subu $a0, $zero, $t0
    sltu $v0, $zero, $a1
    subu $a0, $a0, $v0
    mfhi $t4
    mflo $t5
    sw $t4, 0x60($sp)
    sw $t5, 0x64($sp)
    sltu $v0, $a1, $t5
    subu $a1, $a1, $t5
    subu $a0, $a0, $t4
    jal __divdi3
     subu $a0, $a0, $v0
    lw $t5, 0x24($sp)
    sll $s0, $s0, 16
    addu $s0, $s0, $v1
    j 4f
     subu $v0, $s0, $t5
2:
    lw $t4, 0x1C($sp)
    lw $t5, 0x44($sp)
    lw $v0, 0xC($t4)
    lw $t4, 0x2C($sp)
    addu $v0, $t5, $v0
    lhu $v1, 0x10($v0)
    lhu $v0, 0x12($v0)
    addiu $t4, $t4, 0x1
    addu $v1, $v1, $v0
    slt $v1, $t4, $v1
    bne $v1, $zero, 1b
     sw $t4, 0x2C($sp)
3:
    lw $t4, 0x24($sp)
    lui $t5, 0x3E80                      # 0x3E800000
    subu $v0, $t5, $t4
4:
    lw $ra, 0x8C($sp)
    lw $fp, 0x88($sp)
    lw $s7, 0x84($sp)
    lw $s6, 0x80($sp)
    lw $s5, 0x7C($sp)
    lw $s4, 0x78($sp)
    lw $s3, 0x74($sp)
    lw $s2, 0x70($sp)
    lw $s1, 0x6C($sp)
    lw $s0, 0x68($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 800625A4 GroundChainEnd
# WHAT IT DOES: Gives the far end of the chain of cells: its place, and the way the course goes there.
# HOW: Goes from cell 0 over side 0 until a wall comes. The angle is that from the middle of side 0 to that of side 1,
#   less a quarter turn.
# Entry: the ground, where the place goes. Exit: the place, the angle.
.section .text.GroundChainEnd, "ax", @progbits
.globl GroundChainEnd
GroundChainEnd:
    addiu $sp, $sp, -0x18
    addu $a2, $a0, $zero
    addu $a3, $a1, $zero
    addu $v1, $zero, $zero
    sw $ra, 0x10($sp)
    lw $a1, 0xC($a2)
1:
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $a1
    lh $v0, 0x0($v0)
    bltz $v0, 2f
     sll $a0, $v1, 3
    j 1b
     addu $v1, $v0, $zero
2:
    addu $a0, $a0, $v1
    sll $a0, $a0, 2
    addu $v0, $a0, $a1
    lhu $v1, 0x1C($v0)
    lw $a1, 0x4($a2)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x0($v0)
    sll $v0, $v0, 16
    sw $v0, 0x0($a3)
    lw $v0, 0xC($a2)
    addu $v0, $a0, $v0
    lhu $v1, 0x1C($v0)
    lw $a1, 0x4($a2)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x2($v0)
    sll $v0, $v0, 16
    sw $v0, 0x4($a3)
    lw $v0, 0xC($a2)
    addu $v0, $a0, $v0
    lhu $v1, 0x1C($v0)
    lw $a1, 0x4($a2)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x4($v0)
    sll $v0, $v0, 16
    sw $v0, 0x8($a3)
    lw $v0, 0xC($a2)
    addu $a0, $a0, $v0
    lhu $v0, 0x16($a0)
    lw $a1, 0x4($a2)
    lhu $a0, 0x1C($a0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 1
    addu $v1, $v1, $a1
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a0, 0x0($v1)
    lh $a1, 0x4($v1)
    lh $a2, 0x0($v0)
    jal DirectionBetween
     lh $a3, 0x4($v0)
    addiu $v0, $v0, -0x1000
    lw $ra, 0x10($sp)
    andi $v0, $v0, 0xFFFF
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800626C4 GroundCellSearch
# WHAT IT DOES: Finds the cell a place lies in when nothing is known of it. Nothing is known to reach it.
# HOW: Tries them all in turn. The count is read from the data again.
# Entry: the ground, the place. Exit: the cell; 0 when it lies in none.
.section .text.GroundCellSearch, "ax", @progbits
.globl GroundCellSearch
GroundCellSearch:
    addiu $sp, $sp, -0x58
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    sw $a0, 0x1C($sp)
    lw $v1, 0x0($a0)
    lhu $v1, 0x0($v1)
    lw $a0, 0x4($a0)
    lw $t4, 0x1C($sp)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v1, $a0, $v0
    lhu $v0, 0x0($v1)
    lw $v1, 0x8($t4)
    addu $s0, $a1, $zero
    sh $zero, 0x26($sp)
    sll $v0, $v0, 3
    addu $v1, $v1, $v0
    lhu $v1, 0x0($v1)
    sw $v1, 0x2C($sp)
1:
    lhu $t4, 0x26($sp)
    sll $v0, $t4, 16
    lw $t4, 0x1C($sp)
    sra $v0, $v0, 16
    sll $a0, $v0, 3
    lw $v1, 0xC($t4)
    addu $a0, $a0, $v0
    sll $a0, $a0, 2
    addu $a0, $a0, $v1
    lhu $v1, 0x14($a0)
    lw $a1, 0x4($t4)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lhu $v1, 0x18($a0)
    lh $a3, 0x0($v0)
    lh $t3, 0x4($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lhu $v1, 0x1A($a0)
    lh $a2, 0x0($v0)
    lh $t2, 0x4($v0)
    sll $fp, $a3, 16
    sll $s7, $t3, 16
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lhu $v1, 0x1E($a0)
    lh $t0, 0x0($v0)
    lh $t1, 0x4($v0)
    sll $s4, $a2, 16
    addu $a2, $s4, $zero
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v1, 0x0($v0)
    lh $v0, 0x4($v0)
    sll $s3, $t2, 16
    addu $a3, $s3, $zero
    sw $fp, 0x10($sp)
    sw $s7, 0x14($sp)
    lw $a0, 0x0($s0)
    lw $a1, 0x8($s0)
    sll $s5, $t0, 16
    sll $s6, $t1, 16
    sll $s1, $v1, 16
    jal GroundLineSide
     sll $s2, $v0, 16
    bgtz $v0, 5f
     nop
    bnel $v0, $zero, 2f
     sw $s1, 0x10($sp)
    bne $v1, $zero, 5f
     nop
    sw $s1, 0x10($sp)
2:
    sw $s2, 0x14($sp)
    lw $a0, 0x0($s0)
    lw $a1, 0x8($s0)
    addu $a2, $s5, $zero
    jal GroundLineSide
     addu $a3, $s6, $zero
    bgtz $v0, 5f
     nop
    bnel $v0, $zero, 3f
     sw $s4, 0x10($sp)
    bne $v1, $zero, 5f
     nop
    sw $s4, 0x10($sp)
3:
    sw $s3, 0x14($sp)
    lw $a0, 0x0($s0)
    lw $a1, 0x8($s0)
    addu $a2, $s1, $zero
    jal GroundLineSide
     addu $a3, $s2, $zero
    bgtz $v0, 5f
     nop
    bnel $v0, $zero, 4f
     sw $s5, 0x10($sp)
    bne $v1, $zero, 5f
     nop
    sw $s5, 0x10($sp)
4:
    sw $s6, 0x14($sp)
    lw $a0, 0x0($s0)
    lw $a1, 0x8($s0)
    addu $a2, $fp, $zero
    jal GroundLineSide
     addu $a3, $s7, $zero
    bgtz $v0, 5f
     nop
    bne $v0, $zero, 6f
     nop
    beq $v1, $zero, 6f
     nop
5:
    lhu $t4, 0x26($sp)
    addiu $v0, $t4, 0x1
    lw $t4, 0x2C($sp)
    sh $v0, 0x26($sp)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $t4, 1b
     addu $v0, $zero, $zero
    j 7f
     nop
6:
    lhu $v0, 0x26($sp)
7:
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

# @routine 80062918 GroundFloorKind
# WHAT IT DOES: Gives the kind of ground at a place in a cell.
# HOW: Finds the triangle under it as GroundFloorHeight does.
# Entry: the ground, the cell, the place, where the kind and the triangle's other mark go. Exit: both; they are left as
#   they are when no triangle lies there.
.section .text.GroundFloorKind, "ax", @progbits
.globl GroundFloorKind
GroundFloorKind:
    addiu $sp, $sp, -0x58
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    andi $a1, $a1, 0xFFFF
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s0, 0x30($sp)
    lw $v0, 0xC($s1)
    sll $v1, $a1, 3
    addu $v1, $v1, $a1
    sll $v1, $v1, 2
    addu $v0, $v1, $v0
    lhu $s3, 0xC($v0)
    sw $a3, 0x1C($sp)
    lhu $v0, 0xE($v0)
    addu $s0, $a2, $zero
    sw $v1, 0x2C($sp)
    addu $v0, $s3, $v0
    slt $v0, $s3, $v0
    beq $v0, $zero, 5f
     sll $s2, $s3, 3
1:
    lw $a0, 0x8($s1)
    addu $a0, $s2, $a0
    lhu $v1, 0x0($a0)
    lw $a1, 0x4($s1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $fp, 0x0($v0)
    lh $v0, 0x4($v0)
    lhu $v1, 0x2($a0)
    sw $v0, 0x24($sp)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lhu $v1, 0x4($a0)
    lh $s4, 0x0($v0)
    lh $s5, 0x4($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lbu $v1, 0x6($a0)
    lh $s6, 0x0($v0)
    lh $s7, 0x4($v0)
    andi $v1, $v1, 0x1
    bne $v1, $zero, 2f
     sll $v0, $s4, 16
    sw $v0, 0x10($sp)
    sll $v0, $s5, 16
    sw $v0, 0x14($sp)
    lw $a0, 0x0($s0)
    lw $t0, 0x24($sp)
    lw $a1, 0x8($s0)
    sll $a2, $fp, 16
    jal GroundLineSide
     sll $a3, $t0, 16
    bltz $v0, 4f
     nop
2:
    lw $v0, 0x8($s1)
    addu $v0, $s2, $v0
    lbu $v0, 0x6($v0)
    andi $v0, $v0, 0x2
    bne $v0, $zero, 3f
     sll $v0, $s6, 16
    sw $v0, 0x10($sp)
    sll $v0, $s7, 16
    sw $v0, 0x14($sp)
    lw $a0, 0x0($s0)
    lw $a1, 0x8($s0)
    sll $a2, $s4, 16
    jal GroundLineSide
     sll $a3, $s5, 16
    bltz $v0, 4f
     nop
3:
    lw $t0, 0x24($sp)
    sll $v0, $fp, 16
    sw $v0, 0x10($sp)
    sll $v0, $t0, 16
    sw $v0, 0x14($sp)
    lw $a0, 0x0($s0)
    lw $a1, 0x8($s0)
    sll $a2, $s6, 16
    jal GroundLineSide
     sll $a3, $s7, 16
    bltz $v0, 4f
     nop
    lw $v0, 0x8($s1)
    addu $v0, $s2, $v0
    lbu $v0, 0x6($v0)
    lw $t0, 0x1C($sp)
    srl $v0, $v0, 2
    sb $v0, 0x0($t0)
    lw $v0, 0x8($s1)
    lw $t0, 0x68($sp)
    addu $v0, $s2, $v0
    lbu $v0, 0x7($v0)
    j 5f
     sb $v0, 0x0($t0)
4:
    lw $v0, 0xC($s1)
    lw $t0, 0x2C($sp)
    addu $v0, $t0, $v0
    lhu $v1, 0xC($v0)
    lhu $v0, 0xE($v0)
    addiu $s3, $s3, 0x1
    addu $v1, $v1, $v0
    slt $v1, $s3, $v1
    bne $v1, $zero, 1b
     addiu $s2, $s2, 0x8
5:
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

# @routine 80062B1C GroundCellEnds
# WHAT IT DOES: Gives the two ends of a cell and the way the course goes there.
# HOW: The middles of sides 0 and 1; the angle is that from the first to the second, less a quarter turn.
# Entry: the ground, the cell, where the two places go. Exit: the places, the angle.
.section .text.GroundCellEnds, "ax", @progbits
.globl GroundCellEnds
GroundCellEnds:
    addiu $sp, $sp, -0x18
    andi $a1, $a1, 0xFFFF
    sw $ra, 0x10($sp)
    lw $v0, 0xC($a0)
    sll $t0, $a1, 3
    addu $t0, $t0, $a1
    sll $t0, $t0, 2
    addu $v0, $t0, $v0
    lhu $v1, 0x16($v0)
    lw $a1, 0x4($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x0($v0)
    sll $v0, $v0, 16
    sw $v0, 0x0($a2)
    lw $v0, 0xC($a0)
    addu $v0, $t0, $v0
    lhu $v1, 0x16($v0)
    lw $a1, 0x4($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x2($v0)
    sll $v0, $v0, 16
    sw $v0, 0x4($a2)
    lw $v0, 0xC($a0)
    addu $v0, $t0, $v0
    lhu $v1, 0x16($v0)
    lw $a1, 0x4($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x4($v0)
    sll $v0, $v0, 16
    sw $v0, 0x8($a2)
    lw $v0, 0xC($a0)
    addu $v0, $t0, $v0
    lhu $v1, 0x1C($v0)
    lw $a1, 0x4($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x0($v0)
    sll $v0, $v0, 16
    sw $v0, 0x0($a3)
    lw $v0, 0xC($a0)
    addu $v0, $t0, $v0
    lhu $v1, 0x1C($v0)
    lw $a1, 0x4($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x2($v0)
    sll $v0, $v0, 16
    sw $v0, 0x4($a3)
    lw $v0, 0xC($a0)
    addu $v0, $t0, $v0
    lhu $v1, 0x1C($v0)
    lw $a1, 0x4($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $v0, 0x4($v0)
    sll $v0, $v0, 16
    sw $v0, 0x8($a3)
    lw $v0, 0xC($a0)
    addu $t0, $t0, $v0
    lhu $v0, 0x16($t0)
    lw $a1, 0x4($a0)
    lhu $a0, 0x1C($t0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 1
    addu $v1, $v1, $a1
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lh $a0, 0x0($v1)
    lh $a1, 0x4($v1)
    lh $a2, 0x0($v0)
    jal DirectionBetween
     lh $a3, 0x4($v0)
    addiu $v0, $v0, -0x1000
    lw $ra, 0x10($sp)
    andi $v0, $v0, 0xFFFF
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80062C98 GroundCellNext
# WHAT IT DOES: Gives the next cell along the course.
# HOW: The one behind side 0; at the end of the course, the cell itself.
# Entry: the ground, the cell. Exit: the next one.
.section .text.GroundCellNext, "ax", @progbits
.globl GroundCellNext
GroundCellNext:
    andi $v1, $a1, 0xFFFF
    lw $a0, 0xC($a0)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    lh $v0, 0x0($v0)
    addiu $sp, $sp, -0x8
    bltz $v0, 1f
     addu $v1, $v0, $zero
    addu $a1, $v1, $zero
1:
    andi $v0, $a1, 0xFFFF
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80062CD0 GroundKindGroup
# WHAT IT DOES: Tells how a kind of ground behaves.
# HOW: Kinds 1 and 2 behave alike, as 1; the others as themselves.
# Entry: the kind; only its low four bits count. Exit: how it behaves.
.section .text.GroundKindGroup, "ax", @progbits
.globl GroundKindGroup
GroundKindGroup:
    andi $a0, $a0, 0xF
    li $v0, 0x1
    beq $a0, $v0, 1f
     li $v1, 0x2
    bnel $a0, $v1, 1f
     addu $v0, $a0, $zero
1:
    jr $ra
     nop
