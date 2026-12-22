# How a rider stands on the ground: three points along his board are kept off
# the walls, and six points under it say how high it lies and how it tips.

.set noreorder
.set noat
.set nomacro

# @routine 80059E90 GroundFindCell
# WHAT IT DOES: Finds the ground cell under a point of a rider.
# HOW: One whose flag 0x100 is set stays with the cell he is known to be over.
# Entry: the rider, the ground, a cell near by, the point. Exit: the cell.
.section .text.GroundFindCell, "ax", @progbits
.globl GroundFindCell
GroundFindCell:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lw $v0, 0xB84($a0)
    andi $v0, $v0, 0x100
    beql $v0, $zero, 1f
     addu $a0, $a1, $zero
    lhu $v0, 0xB94($a0)
    j 2f
     nop
1:
    andi $a1, $a2, 0xFFFF
    jal GroundCellFind
     addu $a2, $a3, $zero
    andi $v0, $v0, 0xFFFF
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80059ED0 GroundKeepOffWalls
# WHAT IT DOES: Keeps a rider out of the walls.
# HOW: Tries the middle of him and both ends of his board, each with its own room; a push moves the points still to come and himself. With flag 0x20 the room of the middle grows from 7 to 16 over some frames, so that he is not thrown out at once. An end that only comes near an edge of the ground pushes him, and counts when it lies low.
# Entry: the rider. Exit: 0, or -1 when he ran into something.
.section .text.GroundKeepOffWalls, "ax", @progbits
.globl GroundKeepOffWalls
GroundKeepOffWalls:
    addiu $sp, $sp, -0xB8
    sw $s1, 0x94($sp)
    addu $s1, $a0, $zero
    sw $s5, 0xA4($sp)
    addu $s5, $zero, $zero
    sw $ra, 0xB0($sp)
    sw $s7, 0xAC($sp)
    sw $s6, 0xA8($sp)
    sw $s4, 0xA0($sp)
    sw $s3, 0x9C($sp)
    sw $s2, 0x98($sp)
    jal SceneMemory
     sw $s0, 0x90($sp)
    addiu $a0, $s1, 0x990
    addiu $a1, $s1, 0x970
    addiu $s0, $sp, 0x70
    addu $a2, $s0, $zero
    jal XformJoin
     addu $s4, $v0, $zero
    addiu $a0, $s1, 0x9B0
    addu $a1, $s0, $zero
    jal XformJoin
     addiu $a2, $sp, 0x50
    addu $s3, $zero, $zero
    addiu $s2, $sp, 0x28
    lui $s0, %hi(wall_points)
    addiu $s0, $s0, %lo(wall_points)
1:
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x50
    jal PointThroughXform
     addu $a2, $s2, $zero
    addiu $s2, $s2, 0xC
    addiu $s3, $s3, 0x1
    slti $v0, $s3, 0x3
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x10
    addu $s3, $zero, $zero
    addiu $s2, $s4, 0x30
    addiu $s7, $sp, 0x18
    addiu $s4, $sp, 0x28
    addu $s0, $s4, $zero
    addu $s6, $zero, $zero
2:
    addu $a0, $s1, $zero
    lhu $a2, 0xB94($s1)
    addu $a1, $s2, $zero
    jal GroundFindCell
     addu $a3, $s0, $zero
    bne $s3, $zero, 9f
     andi $a1, $v0, 0xFFFF
    lw $v0, 0xB84($s1)
    andi $v0, $v0, 0x20
    beql $v0, $zero, 4f
     sb $zero, 0xBC8($s1)
    lbu $v1, 0xBC8($s1)
    sltiu $v0, $v1, 0xA
    beq $v0, $zero, 3f
     addiu $v0, $v1, 0x1
    sb $v0, 0xBC8($s1)
3:
    lbu $a3, 0xBC8($s1)
    addu $a0, $s2, $zero
    addu $a2, $s4, $zero
    sw $s7, 0x10($sp)
    addiu $a3, $a3, 0x6
    jal GroundWallsPush
     sll $a3, $a3, 16
    lw $v1, 0xB84($s1)
    addu $a2, $v0, $zero
    li $v0, -0x21
    and $v1, $v1, $v0
    j 5f
     sw $v1, 0xB84($s1)
4:
    lui $a3, %hi(wall_points+0xC)
    lw $a3, %lo(wall_points+0xC)($a3)
    addu $a0, $s2, $zero
    addu $a2, $s4, $zero
    jal GroundWallsPush
     sw $s7, 0x10($sp)
    addu $a2, $v0, $zero
5:
    slti $v0, $s3, 0x3
    beq $v0, $zero, 7f
     addu $a1, $s3, $zero
    sll $v0, $s3, 1
    addu $v0, $v0, $s3
    sll $v0, $v0, 2
    addu $a0, $v0, $s4
6:
    lw $v0, 0x0($a0)
    lw $v1, 0x18($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x0($a0)
    lw $v0, 0x8($a0)
    lw $v1, 0x20($sp)
    addiu $a1, $a1, 0x1
    addu $v0, $v0, $v1
    sw $v0, 0x8($a0)
    slti $v0, $a1, 0x3
    bne $v0, $zero, 6b
     addiu $a0, $a0, 0xC
7:
    lw $v0, 0x434($s1)
    lw $v1, 0x18($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x434($s1)
    lw $v0, 0x43C($s1)
    lw $v1, 0x20($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x43C($s1)
    li $v0, -0x1
    beql $a2, $v0, 8f
     li $s5, -0x1
8:
    li $v0, -0x2
    bnel $a2, $v0, 17f
     addiu $s0, $s0, 0xC
    addu $a0, $s1, $zero
    lhu $a2, 0xB94($s1)
    addu $a1, $s2, $zero
    jal GroundFindCell
     addu $a3, $s0, $zero
    addu $a0, $s2, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    lw $v1, 0x4($s0)
    lui $a0, 0x10                        # 0x00100000
    addu $v0, $v0, $a0
    slt $v1, $v1, $v0
    bnel $v1, $zero, 16f
     li $s5, -0x1
    j 17f
     addiu $s0, $s0, 0xC
9:
    lui $a3, %hi(wall_points+0xC)
    addu $a3, $a3, $s6
    lw $a3, %lo(wall_points+0xC)($a3)
    addu $a0, $s2, $zero
    addu $a2, $s0, $zero
    jal GroundWallsPush
     sw $s7, 0x10($sp)
    addu $a2, $v0, $zero
    li $v0, -0x1
    bne $a2, $v0, 12f
     li $v0, -0x2
    li $s5, -0x1
    slti $v0, $s3, 0x3
    beq $v0, $zero, 11f
     addu $a1, $s3, $zero
    sll $v0, $s3, 1
    addu $v0, $v0, $s3
    sll $v0, $v0, 2
    addu $a0, $v0, $s4
10:
    lw $v0, 0x0($a0)
    lw $v1, 0x18($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x0($a0)
    lw $v0, 0x8($a0)
    lw $v1, 0x20($sp)
    addiu $a1, $a1, 0x1
    addu $v0, $v0, $v1
    sw $v0, 0x8($a0)
    slti $v0, $a1, 0x3
    bne $v0, $zero, 10b
     addiu $a0, $a0, 0xC
11:
    lw $v0, 0x434($s1)
    lw $v1, 0x18($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x434($s1)
    lw $v0, 0x43C($s1)
    lw $v1, 0x20($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x43C($s1)
    li $v0, -0x2
12:
    bnel $a2, $v0, 17f
     addiu $s0, $s0, 0xC
    addu $a0, $s1, $zero
    lhu $a2, 0xB94($s1)
    addu $a1, $s2, $zero
    jal GroundFindCell
     addu $a3, $s0, $zero
    addu $a0, $s2, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    lw $v1, 0x4($s0)
    lui $a0, 0x10                        # 0x00100000
    addu $v0, $v0, $a0
    slt $v1, $v1, $v0
    bnel $v1, $zero, 13f
     li $s5, -0x1
13:
    slti $v0, $s3, 0x3
    beq $v0, $zero, 15f
     addu $a1, $s3, $zero
    sll $v0, $s3, 1
    addu $v0, $v0, $s3
    sll $v0, $v0, 2
    addu $a0, $v0, $s4
14:
    lw $v0, 0x0($a0)
    lw $v1, 0x18($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x0($a0)
    lw $v0, 0x8($a0)
    lw $v1, 0x20($sp)
    addiu $a1, $a1, 0x1
    addu $v0, $v0, $v1
    sw $v0, 0x8($a0)
    slti $v0, $a1, 0x3
    bne $v0, $zero, 14b
     addiu $a0, $a0, 0xC
15:
    lw $v0, 0x434($s1)
    lw $v1, 0x18($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x434($s1)
    lw $v0, 0x43C($s1)
    lw $v1, 0x20($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x43C($s1)
16:
    addiu $s0, $s0, 0xC
17:
    addiu $s3, $s3, 0x1
    slti $v0, $s3, 0x3
    bne $v0, $zero, 2b
     addiu $s6, $s6, 0x10
    addu $v0, $s5, $zero
    lw $ra, 0xB0($sp)
    lw $s7, 0xAC($sp)
    lw $s6, 0xA8($sp)
    lw $s5, 0xA4($sp)
    lw $s4, 0xA0($sp)
    lw $s3, 0x9C($sp)
    lw $s2, 0x98($sp)
    lw $s1, 0x94($sp)
    lw $s0, 0x90($sp)
    jr $ra
     addiu $sp, $sp, 0xB8

# @routine 8005A26C GroundLayRider
# WHAT IT DOES: Lays a rider on the ground.
# HOW: With flag 0x40, once, leans him as the ground lies at his sides. Then up to three times: finds the ground under four points, lifts a pair whose one end is below it, and tips him so that they fit. After that he is raised by what is still missing, and the ground's normals under all six points that are near it are added up and brought to length 1. He is in the air (flag 1) unless points of two different pairs touch.
# Entry: the rider. Exit: nothing; his place, his angles, ground_normal_x to ground_normal_z and flag 1.
.section .text.GroundLayRider, "ax", @progbits
.globl GroundLayRider
GroundLayRider:
    addiu $sp, $sp, -0x150
    sw $s4, 0x138($sp)
    addu $s4, $a0, $zero
    sw $ra, 0x14C($sp)
    sw $fp, 0x148($sp)
    sw $s7, 0x144($sp)
    sw $s6, 0x140($sp)
    sw $s5, 0x13C($sp)
    sw $s3, 0x134($sp)
    sw $s2, 0x130($sp)
    sw $s1, 0x12C($sp)
    jal SceneMemory
     sw $s0, 0x128($sp)
    addiu $a0, $s4, 0x990
    addiu $a1, $s4, 0x970
    addiu $s0, $sp, 0xE0
    addu $a2, $s0, $zero
    jal XformJoin
     sw $v0, 0x104($sp)
    addiu $a0, $s4, 0x9B0
    addu $a1, $s0, $zero
    jal XformJoin
     addiu $a2, $sp, 0xC0
    lw $v1, 0xB84($s4)
    andi $v0, $v1, 0x40
    beq $v0, $zero, 4f
     li $v0, -0x41
    and $v0, $v1, $v0
    sw $v0, 0xB84($s4)
    addu $s1, $zero, $zero
    addiu $s2, $sp, 0x30
    lui $s0, %hi(lean_points)
    addiu $s0, $s0, %lo(lean_points)
1:
    addu $a0, $s0, $zero
    addiu $a1, $s4, 0x970
    jal PointThroughXform
     addu $a2, $s2, $zero
    addiu $s2, $s2, 0xC
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x2
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0xC
    addu $s1, $zero, $zero
    lw $t4, 0x104($sp)
    addiu $s2, $sp, 0x18
    addiu $s0, $sp, 0x30
    addiu $s3, $t4, 0x30
2:
    addu $a0, $s4, $zero
    addu $a1, $s3, $zero
    lhu $a2, 0xB94($s4)
    addu $a3, $s0, $zero
    jal GroundFindCell
     addiu $s1, $s1, 0x1
    addu $a0, $s3, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    sw $v0, 0x0($s2)
    addiu $s2, $s2, 0x4
    slti $v0, $s1, 0x2
    bne $v0, $zero, 2b
     addiu $s0, $s0, 0xC
    lw $v0, 0x1C($sp)
    lw $a0, 0x18($sp)
    lui $a1, 0xFFF4                      # 0xFFF40000
    jal DirectionOfLine
     subu $a0, $v0, $a0
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1001
    bne $v0, $zero, 3f
     sh $v1, 0xA92($s4)
    addiu $v0, $v1, -0x2000
    sh $v0, 0xA92($s4)
3:
    lhu $a1, 0xA92($s4)
    addiu $s0, $s4, 0x9B0
    jal TurnZ
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0xE0
    jal XformJoin
     addiu $a2, $sp, 0xC0
4:
    lw $t4, 0x104($sp)
    addu $s7, $zero, $zero
    addiu $t5, $sp, 0x30
    sw $t5, 0x10C($sp)
    addiu $s6, $t4, 0x30
5:
    lhu $fp, 0xA8E($s4)
    addu $s5, $zero, $zero
    addu $s1, $zero, $zero
    addiu $s3, $sp, 0x18
    lw $s0, 0x10C($sp)
    lui $s2, %hi(ground_points)
    addiu $s2, $s2, %lo(ground_points)
6:
    addu $a0, $s2, $zero
    addiu $a1, $sp, 0xC0
    jal PointThroughXform
     addu $a2, $s0, $zero
    addu $a0, $s4, $zero
    addu $a1, $s6, $zero
    lhu $a2, 0xB94($s4)
    addu $a3, $s0, $zero
    addiu $s2, $s2, 0xC
    jal GroundFindCell
     addiu $s1, $s1, 0x1
    addu $a0, $s6, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    sw $v0, 0x0($s3)
    addiu $s3, $s3, 0x4
    slti $v0, $s1, 0x4
    bne $v0, $zero, 6b
     addiu $s0, $s0, 0xC
    lw $a1, 0x34($sp)
    lw $a0, 0x18($sp)
    slt $v0, $a1, $a0
    beq $v0, $zero, 7f
     subu $v0, $a0, $a1
    lw $v1, 0x40($sp)
    li $s5, 0x1
    sw $a0, 0x34($sp)
    addu $v1, $v1, $v0
    sw $v1, 0x40($sp)
7:
    lw $a1, 0x40($sp)
    lw $a0, 0x1C($sp)
    slt $v0, $a1, $a0
    beq $v0, $zero, 8f
     subu $v0, $a0, $a1
    lw $v1, 0x34($sp)
    li $s5, 0x1
    addu $v1, $v1, $v0
    sw $v1, 0x34($sp)
8:
    lw $a1, 0x4C($sp)
    lw $a0, 0x20($sp)
    slt $v0, $a1, $a0
    beq $v0, $zero, 9f
     subu $v0, $a0, $a1
    lw $v1, 0x58($sp)
    li $s5, 0x1
    sw $a0, 0x4C($sp)
    addu $v1, $v1, $v0
    sw $v1, 0x58($sp)
9:
    lw $a1, 0x58($sp)
    lw $a0, 0x24($sp)
    slt $v0, $a1, $a0
    beq $v0, $zero, 10f
     subu $v0, $a0, $a1
    lw $v1, 0x4C($sp)
    li $s5, 0x1
    addu $v1, $v1, $v0
    sw $v1, 0x4C($sp)
10:
    sll $v0, $s5, 16
    beql $v0, $zero, 12f
     addu $s7, $zero, $zero
    lw $v0, 0x48($sp)
    lw $v1, 0x30($sp)
    subu $v0, $v0, $v1
    mult $v0, $v0
    lw $v0, 0x50($sp)
    lw $v1, 0x38($sp)
    mfhi $a0
    mflo $a1
    subu $v0, $v0, $v1
    nop
    mult $v0, $v0
    mfhi $t4
    mflo $t5
    sw $t4, 0x120($sp)
    sw $t5, 0x124($sp)
    addu $a1, $a1, $t5
    sltu $v0, $a1, $t5
    addu $a0, $a0, $t4
    jal SquareRootLong
     addu $a0, $a0, $v0
    lw $v1, 0x34($sp)
    lw $a0, 0x4C($sp)
    subu $a1, $zero, $v0
    jal DirectionOfLine
     subu $a0, $v1, $a0
    addiu $s0, $s4, 0x990
    lhu $a2, 0xA90($s4)
    addu $a0, $s0, $zero
    andi $a1, $v0, 0xFFFF
    jal TurnXY
     sh $v0, 0xA8E($s4)
    addu $a0, $s0, $zero
    addiu $a1, $s4, 0x970
    addiu $s0, $sp, 0xE0
    jal XformJoin
     addu $a2, $s0, $zero
    addiu $a0, $s4, 0x9B0
    addu $a1, $s0, $zero
    jal XformJoin
     addiu $a2, $sp, 0xC0
    lh $v1, 0xA8E($s4)
    sll $v0, $fp, 16
    sra $v0, $v0, 16
    beq $v1, $v0, 11f
     addiu $s7, $s7, 0x1
    slti $v0, $s7, 0x3
    bne $v0, $zero, 5b
     nop
11:
    addu $s7, $zero, $zero
12:
    addu $s1, $zero, $zero
    lw $t4, 0x104($sp)
    addiu $s5, $sp, 0x18
    addiu $s3, $sp, 0x78
    addiu $s0, $sp, 0x30
    lui $s2, %hi(ground_points)
    addiu $s2, $s2, %lo(ground_points)
    addiu $s6, $t4, 0x30
13:
    addu $a0, $s2, $zero
    addiu $a1, $sp, 0xC0
    jal PointThroughXform
     addu $a2, $s0, $zero
    addu $a0, $s4, $zero
    lhu $a2, 0xB94($s4)
    addu $a1, $s6, $zero
    jal GroundFindCell
     addu $a3, $s0, $zero
    addu $a0, $s6, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    lui $a3, 0x10                        # 0x00100000
    jal GroundHeightAndNormal
     sw $s3, 0x10($sp)
    addu $v1, $v0, $zero
    sw $v1, 0x0($s5)
    lw $v0, 0x4($s0)
    addu $a0, $v0, $s7
    slt $v0, $a0, $v1
    beq $v0, $zero, 14f
     subu $v0, $v1, $a0
    addu $s7, $s7, $v0
14:
    addiu $s5, $s5, 0x4
    addiu $s3, $s3, 0xC
    addiu $s0, $s0, 0xC
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x4
    bne $v0, $zero, 13b
     addiu $s2, $s2, 0xC
    li $s1, 0x4
    lw $t5, 0x104($sp)
    addiu $s5, $sp, 0x28
    addiu $s3, $sp, 0xA8
    addiu $s0, $sp, 0x60
    lui $s2, %hi(ground_points+0x30)
    addiu $s2, $s2, %lo(ground_points+0x30)
    addiu $s6, $t5, 0x30
15:
    addu $a0, $s2, $zero
    addiu $a1, $sp, 0xC0
    jal PointThroughXform
     addu $a2, $s0, $zero
    addu $a0, $s4, $zero
    addu $a1, $s6, $zero
    lhu $a2, 0xB94($s4)
    addu $a3, $s0, $zero
    addiu $s2, $s2, 0xC
    jal GroundFindCell
     addiu $s1, $s1, 0x1
    addu $a0, $s6, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    lui $a3, 0x10                        # 0x00100000
    jal GroundHeightAndNormal
     sw $s3, 0x10($sp)
    sw $v0, 0x0($s5)
    addiu $s5, $s5, 0x4
    addiu $s3, $s3, 0xC
    slti $v0, $s1, 0x6
    bne $v0, $zero, 15b
     addiu $s0, $s0, 0xC
    addu $s5, $zero, $zero
    addu $s1, $zero, $zero
    lui $t1, 0x2                         # 0x00023FFF
    ori $t1, $t1, 0x3FFF
    li $t2, 0x1
    addiu $a2, $sp, 0x78
    addiu $t0, $sp, 0x18
    addiu $a3, $sp, 0x30
    sw $zero, 0x458($s4)
    sw $zero, 0x45C($s4)
    sw $zero, 0x460($s4)
16:
    lw $a0, 0x4($a3)
    lw $v0, 0x0($t0)
    lh $v1, 0xE8($sp)
    subu $a0, $a0, $v0
    andi $v0, $a0, 0xFFFF
    mult $v0, $v1
    mflo $a1
    sra $v0, $a0, 16
    sll $v1, $v1, 3
    mult $v0, $v1
    mflo $a0
    nop
    nop
    bltzl $a1, 17f
     addiu $a1, $a1, 0x1FFF
17:
    sra $v0, $a1, 13
    addu $a0, $a0, $v0
    slt $v0, $t1, $a0
    bnel $v0, $zero, 18f
     addiu $a2, $a2, 0xC
    lw $v0, 0x458($s4)
    lw $v1, 0x0($a2)
    addu $v0, $v0, $v1
    sw $v0, 0x458($s4)
    lw $v0, 0x45C($s4)
    lw $v1, 0x4($a2)
    addu $v0, $v0, $v1
    lw $v1, 0x460($s4)
    sw $v0, 0x45C($s4)
    lw $a0, 0x8($a2)
    sllv $v0, $t2, $s1
    or $s5, $s5, $v0
    addu $v1, $v1, $a0
    sw $v1, 0x460($s4)
    addiu $a2, $a2, 0xC
18:
    addiu $t0, $t0, 0x4
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x6
    bne $v0, $zero, 16b
     addiu $a3, $a3, 0xC
    lw $v0, 0xB84($s4)
    ori $v0, $v0, 0x1
    sw $v0, 0xB84($s4)
    andi $v0, $s5, 0x3
    beq $v0, $zero, 19f
     andi $v0, $s5, 0x3C
    bne $v0, $zero, 20f
     nop
19:
    andi $v0, $s5, 0x30
    beq $v0, $zero, 22f
     andi $v0, $s5, 0xC
    beq $v0, $zero, 23f
     li $v0, 0x2000
20:
    lw $v0, 0xB84($s4)
    li $v1, -0x2
    and $v0, $v0, $v1
    blez $s7, 21f
     sw $v0, 0xB84($s4)
    lw $v0, 0x438($s4)
    addu $v0, $v0, $s7
    sw $v0, 0x438($s4)
21:
    lw $v0, 0x458($s4)
    mult $v0, $v0
    lw $v0, 0x45C($s4)
    mfhi $a2
    mflo $a3
    nop
    nop
    mult $v0, $v0
    lw $v0, 0x460($s4)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t4
    mflo $t5
    sw $t4, 0x120($sp)
    sw $t5, 0x124($sp)
    addu $t5, $a3, $a1
    sltu $v0, $t5, $a1
    addu $t4, $a2, $a0
    addu $t4, $t4, $v0
    addu $a0, $t4, $zero
    addu $a1, $t5, $zero
    lw $t4, 0x120($sp)
    lw $t5, 0x124($sp)
    addu $a1, $a1, $t5
    sltu $v0, $a1, $t5
    addu $a0, $a0, $t4
    jal SquareRootLong
     addu $a0, $a0, $v0
    lw $v1, 0x458($s4)
    li $s2, 0x2000
    mult $v1, $s2
    addu $s1, $v0, $zero
    mfhi $t4
    mflo $t5
    sw $t4, 0x120($sp)
    sw $t5, 0x124($sp)
    lw $a0, 0x120($sp)
    lw $a1, 0x124($sp)
    sra $s0, $v0, 31
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    lw $a0, 0x45C($s4)
    mult $a0, $s2
    mfhi $t4
    mflo $t5
    sw $t4, 0x120($sp)
    sw $t5, 0x124($sp)
    sw $v1, 0x458($s4)
    lw $a0, 0x120($sp)
    lw $a1, 0x124($sp)
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    lw $a0, 0x460($s4)
    mult $a0, $s2
    mfhi $t4
    mflo $t5
    sw $t4, 0x120($sp)
    sw $t5, 0x124($sp)
    sw $v1, 0x45C($s4)
    lw $a0, 0x120($sp)
    lw $a1, 0x124($sp)
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    j 24f
     sw $v1, 0x460($s4)
22:
    li $v0, 0x2000
23:
    sw $zero, 0x458($s4)
    sw $v0, 0x45C($s4)
    sw $zero, 0x460($s4)
24:
    lw $ra, 0x14C($sp)
    lw $fp, 0x148($sp)
    lw $s7, 0x144($sp)
    lw $s6, 0x140($sp)
    lw $s5, 0x13C($sp)
    lw $s4, 0x138($sp)
    lw $s3, 0x134($sp)
    lw $s2, 0x130($sp)
    lw $s1, 0x12C($sp)
    lw $s0, 0x128($sp)
    jr $ra
     addiu $sp, $sp, 0x150

# @routine 8005A930 GroundKeepBelowCeiling
# WHAT IT DOES: Notes the ground cell a rider is over and keeps him from flying too high.
# HOW: Finds the cell anew and the ceiling over it.
# Entry: the rider. Exit: nothing.
.section .text.GroundKeepBelowCeiling, "ax", @progbits
.globl GroundKeepBelowCeiling
GroundKeepBelowCeiling:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $a0, $s2, $zero
    addiu $s0, $v0, 0x30
    addu $a1, $s0, $zero
    lhu $a2, 0xB94($s2)
    addiu $s1, $s2, 0x434
    jal GroundFindCell
     addu $a3, $s1, $zero
    addu $a0, $s0, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s1, $zero
    lui $a3, 0x20                        # 0x00200000
    jal GroundRoomAbove
     sh $v0, 0xB94($s2)
    lw $v1, 0x438($s2)
    slt $v1, $v0, $v1
    bnel $v1, $zero, 1f
     sw $v0, 0x438($s2)
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
