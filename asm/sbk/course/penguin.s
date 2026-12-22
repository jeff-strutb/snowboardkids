# A penguin that walks to and fro between two points of a course.

.set noreorder
.set noat
.set nomacro

# @routine 8006B228 PenguinDraw
# WHAT IT DOES: Draws the penguin, waddling.
# HOW: Once a frame, at the first view that sees it, the matrix is made: a
#   sine of the phase swings it left and right, one of twice the phase lifts
#   it. The model is made a quarter of its size.
# Entry: the object. Exit: nothing.
.section .text.PenguinDraw, "ax", @progbits
.globl PenguinDraw
PenguinDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0xA8
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    sh $zero, 0x44($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x18
    beq $v0, $zero, 4f
     lw $ra, 0x1C($sp)
    lh $t7, 0x44($s0)
    li $t8, 0x1
    bne $t7, $zero, 2f
     nop
    lh $a0, 0x40($s0)
    jal Sine
     sh $t8, 0x44($s0)
    lh $t9, 0x40($s0)
    sw $v0, 0xA4($sp)
    sll $t0, $t9, 17
    jal Sine
     sra $a0, $t0, 16
    lw $v1, 0xA4($sp)
    sw $v0, 0xA0($sp)
    lh $t3, 0x3E($s0)
    sra $t2, $v1, 4
    addu $a1, $t3, $t2
    addiu $a1, $a1, 0x800
    sll $t4, $a1, 16
    sra $a1, $t4, 16
    jal TurnY
     addiu $a0, $sp, 0x80
    lw $t6, 0x18($s0)
    lw $t8, 0xA0($sp)
    sw $t6, 0x94($sp)
    lw $t7, 0x1C($s0)
    addiu $t0, $t8, 0x1000
    sll $t1, $t0, 4
    lui $at, 0xA                         # 0x000A4000
    ori $at, $at, 0x4000
    addu $t2, $t7, $t1
    addu $t3, $t2, $at
    sw $t3, 0x98($sp)
    lw $t4, 0x20($s0)
    addiu $a0, $sp, 0x80
    jal XformQuarter
     sw $t4, 0x9C($sp)
    jal MatrixMake
     addiu $a0, $sp, 0x80
    sw $v0, 0x48($s0)
2:
    lw $t5, 0x48($s0)
    lui $a1, %hi(gfx_next)
    beq $t5, $zero, 3f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t0, 0xBC00                      # 0xBC000806
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    ori $t0, $t0, 0x806
    lui $a0, %hi(course_things_model_block)
    sw $t0, 0x0($v1)
    lh $a0, %lo(course_things_model_block)($a0)
    jal MemoryAddress
     sw $v1, 0x30($sp)
    lw $a2, 0x30($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t1, 0xBC00                      # 0xBC000C06
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t1, $t1, 0xC06
    lui $a0, %hi(course_things_pictures_block)
    sw $t1, 0x0($v1)
    lh $a0, %lo(course_things_pictures_block)($a0)
    jal MemoryAddress
     sw $v1, 0x2C($sp)
    lw $a3, 0x2C($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a3)
    lw $v1, 0x0($a1)
    lui $t3, 0x102                       # 0x01020040
    addiu $t2, $v1, 0x8
    sw $t2, 0x0($a1)
    ori $t3, $t3, 0x40
    sw $t3, 0x0($v1)
    lw $t4, 0x48($s0)
    lui $t8, 0x200                       # 0x02000000
    sw $t4, 0x4($v1)
    lw $v1, 0x0($a1)
    addiu $t8, $t8, 0x1D00
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v1)
    sw $t8, 0x4($v1)
3:
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xA8

# @routine 8006B3E0 PenguinWalk
# WHAT IT DOES: Walks the penguin to its point and back.
# HOW: Only while it is near a view. It turns toward the point, no more than
#   its limit a frame, goes on by its speed and stands on the ground. Within
#   3 units of the point it makes for the other one. Each time the phase
#   comes round, a random number of 0 to 3 may change its pace; 0 keeps it.
# Entry: the object. Exit: nothing.
.section .text.PenguinWalk, "ax", @progbits
.globl PenguinWalk
PenguinWalk:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x48
    sw $s0, 0x20($sp)
    move $s0, $a0
    bne $t6, $zero, 17f
     sw $ra, 0x24($sp)
    addiu $a0, $a0, 0x18
    jal ViewAnyNear
     sw $a0, 0x2C($sp)
    beq $v0, $zero, 17f
     nop
    lh $t7, 0x42($s0)
    nop
    beq $t7, $zero, 1f
     nop
    lw $a0, 0x18($s0)
    lw $a1, 0x20($s0)
    lw $a2, 0x24($s0)
    lw $a3, 0x2C($s0)
    jal DirectionBetween
     nop
    b 2f
     lh $a1, 0x3E($s0)
1:
    lw $a0, 0x18($s0)
    lw $a1, 0x20($s0)
    lw $a2, 0x30($s0)
    lw $a3, 0x38($s0)
    jal DirectionBetween
     nop
    lh $a1, 0x3E($s0)
2:
    nop
    subu $v1, $v0, $a1
    andi $t2, $v1, 0xFFF
    sll $t3, $t2, 16
    sra $t4, $t3, 16
    slti $at, $t4, 0x801
    bne $at, $zero, 3f
     move $v1, $t4
    addiu $v1, $t4, -0x1000
    sll $t5, $v1, 16
    sra $v1, $t5, 16
3:
    lh $v0, 0x4C($s0)
    nop
    slt $at, $v0, $v1
    beq $at, $zero, 4f
     subu $a0, $zero, $v0
    sll $v1, $v0, 16
    sra $t7, $v1, 16
    move $v1, $t7
4:
    slt $at, $v1, $a0
    beq $at, $zero, 5f
     addu $t9, $a1, $v1
    sll $v1, $a0, 16
    sra $t8, $v1, 16
    move $v1, $t8
    addu $t9, $a1, $v1
5:
    sh $t9, 0x3E($s0)
    lh $a0, 0x3E($s0)
    jal Sine
     nop
    lw $t1, 0x50($s0)
    lw $t0, 0x18($s0)
    subu $t2, $zero, $t1
    bgez $t2, 6f
     sra $t3, $t2, 12
    addiu $at, $t2, 0xFFF
    sra $t3, $at, 12
6:
    multu $v0, $t3
    lh $a0, 0x3E($s0)
    mflo $t4
    addu $t5, $t0, $t4
    jal Cosine
     sw $t5, 0x18($s0)
    lw $t7, 0x50($s0)
    lw $t6, 0x20($s0)
    subu $t8, $zero, $t7
    bgez $t8, 7f
     sra $t9, $t8, 12
    addiu $at, $t8, 0xFFF
    sra $t9, $at, 12
7:
    multu $v0, $t9
    lh $a0, 0x3C($s0)
    lw $a1, 0x18($s0)
    mflo $t1
    addu $a2, $t6, $t1
    jal GroundCellFind
     sw $a2, 0x20($s0)
    sh $v0, 0x3C($s0)
    lh $a0, 0x3C($s0)
    lw $a1, 0x18($s0)
    lw $a2, 0x20($s0)
    jal GroundHeight
     nop
    lh $t3, 0x42($s0)
    sw $v0, 0x1C($s0)
    beq $t3, $zero, 10f
     lui $a1, 0x4                         # 0x00040000
    lw $t0, 0x18($s0)
    lw $t4, 0x24($s0)
    lw $t5, 0x20($s0)
    lw $t7, 0x2C($s0)
    subu $v0, $t0, $t4
    bgez $v0, 8f
     subu $v1, $t5, $t7
    subu $v0, $zero, $v0
8:
    bgez $v1, 9f
     lui $a3, 0x3                         # 0x00030000
    subu $v1, $zero, $v1
9:
    slt $at, $v0, $a3
    beq $at, $zero, 13f
     slt $at, $v1, $a3
    beq $at, $zero, 14f
     lw $a0, 0x2C($sp)
    b 13f
     sh $zero, 0x42($s0)
10:
    lw $t8, 0x18($s0)
    lw $t9, 0x30($s0)
    lw $t6, 0x20($s0)
    lw $t1, 0x38($s0)
    subu $v0, $t8, $t9
    bgez $v0, 11f
     subu $v1, $t6, $t1
    subu $v0, $zero, $v0
11:
    bgez $v1, 12f
     lui $a3, 0x3                         # 0x00030000
    subu $v1, $zero, $v1
12:
    slt $at, $v0, $a3
    beq $at, $zero, 13f
     slt $at, $v1, $a3
    beq $at, $zero, 13f
     li $t2, 0x1
    sh $t2, 0x42($s0)
13:
    lw $a0, 0x2C($sp)
14:
    li $t3, 0x4
    sw $t3, 0x10($sp)
    jal TouchPushSlowRiders
     lui $a2, 0x5                         # 0x00050000
    lh $t0, 0x40($s0)
    lh $t4, 0x4E($s0)
    nop
    addu $t5, $t0, $t4
    sh $t5, 0x40($s0)
    lh $t7, 0x40($s0)
    nop
    bne $t7, $zero, 17f
     nop
    jal RandomDrawCourse
     nop
    andi $t9, $v0, 0x3
    sll $t6, $t9, 16
    sra $v1, $t6, 16
    li $at, 0x1
    bne $v1, $at, 15f
     lui $t2, 0x1                         # 0x00010000
    li $t3, 0x80
    li $t0, 0x10
    sw $t2, 0x50($s0)
    sh $t3, 0x4E($s0)
    sh $t0, 0x4C($s0)
15:
    li $at, 0x2
    bne $v1, $at, 16f
     lui $t4, 0x2                         # 0x00020000
    li $t5, 0x100
    li $t7, 0x20
    sw $t4, 0x50($s0)
    sh $t5, 0x4E($s0)
    sh $t7, 0x4C($s0)
16:
    li $at, 0x3
    bne $v1, $at, 17f
     lui $t8, 0x4                         # 0x00040000
    li $t9, 0x200
    li $t6, 0x40
    sw $t8, 0x50($s0)
    sh $t9, 0x4E($s0)
    sh $t6, 0x4C($s0)
17:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(PenguinDraw)
    addiu $a1, $a1, %lo(PenguinDraw)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8006B6C8 PenguinInit
# WHAT IT DOES: Puts the penguin on its first point, facing the second.
# HOW: It starts at the slowest pace, on the ground.
# Entry: the object. Exit: nothing.
.section .text.PenguinInit, "ax", @progbits
.globl PenguinInit
PenguinInit:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    bne $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    lw $a0, 0x24($a0)
    lw $a1, 0x2C($s0)
    lw $a2, 0x30($s0)
    lw $a3, 0x38($s0)
    jal DirectionBetween
     nop
    lw $at, 0x24($s0)
    lw $t8, 0x28($s0)
    lw $a2, 0x2C($s0)
    sw $at, 0x18($s0)
    li $t9, 0x10
    lui $t0, 0x1                         # 0x00010000
    li $t1, 0x80
    lw $a1, 0x18($s0)
    lh $a0, 0x3C($s0)
    sh $v0, 0x3E($s0)
    sh $t9, 0x4C($s0)
    sw $t0, 0x50($s0)
    sh $t1, 0x4E($s0)
    sw $t8, 0x1C($s0)
    jal GroundHeight
     sw $a2, 0x20($s0)
    lui $a1, %hi(PenguinWalk)
    sw $v0, 0x1C($s0)
    addiu $a1, $a1, %lo(PenguinWalk)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006B760 PenguinMake
# WHAT IT DOES: Makes a penguin that walks between two points.
# HOW: Takes an object and fills in the points and the course piece.
# Entry: the piece of the course, x and z of both points. Exit: nothing.
.section .text.PenguinMake, "ax", @progbits
.globl PenguinMake
PenguinMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    lui $a0, %hi(PenguinInit)
    sw $a3, 0x24($sp)
    addiu $a0, $a0, %lo(PenguinInit)
    li $a2, 0x64
    jal ObjectMake
     move $a1, $zero
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lw $t6, 0x1C($sp)
    nop
    sw $t6, 0x24($v0)
    lw $t7, 0x20($sp)
    nop
    sw $t7, 0x2C($v0)
    lw $t8, 0x24($sp)
    nop
    sw $t8, 0x30($v0)
    lw $t9, 0x28($sp)
    nop
    sw $t9, 0x38($v0)
    lh $t0, 0x1A($sp)
    nop
    sh $t0, 0x3C($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
