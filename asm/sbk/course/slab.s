# The tilted slabs of a course: solid boards that a rider slides over when he
# comes from above and runs against when he comes from the side.

.set noreorder
.set noat
.set nomacro

# @routine 8006CCC0 SlabDraw
# WHAT IT DOES: Draws a slab.
# HOW: The matrix is made anew each frame though it never moves; it is drawn
#   in every view.
# Entry: the object. Exit: nothing.
.section .text.SlabDraw, "ax", @progbits
.globl SlabDraw
SlabDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x68
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    lhu $t7, 0x10($s0)
    li $a3, 0x1C
    multu $t7, $a3
    lui $v1, %hi(slab_places)
    addiu $v1, $v1, %lo(slab_places)
    addiu $a0, $sp, 0x44
    mflo $t8
    addu $v0, $v1, $t8
    lh $a1, 0x14($v0)
    lh $a2, 0x16($v0)
    jal TurnXY
     nop
    lhu $t9, 0x10($s0)
    li $a3, 0x1C
    multu $t9, $a3
    lui $v1, %hi(slab_places)
    addiu $v1, $v1, %lo(slab_places)
    addiu $a0, $sp, 0x44
    mflo $t0
    addu $t1, $v1, $t0
    lw $t2, 0x8($t1)
    nop
    sw $t2, 0x58($sp)
    lhu $t3, 0x10($s0)
    nop
    multu $t3, $a3
    mflo $t4
    addu $t5, $v1, $t4
    lw $t6, 0xC($t5)
    nop
    sw $t6, 0x5C($sp)
    lhu $t7, 0x10($s0)
    nop
    multu $t7, $a3
    mflo $t8
    addu $t9, $v1, $t8
    lw $t0, 0x10($t9)
    jal MatrixMake
     sw $t0, 0x60($sp)
    sw $v0, 0x18($s0)
1:
    lw $t1, 0x18($s0)
    lui $a1, %hi(gfx_next)
    beq $t1, $zero, 2f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t3, 0xE700                      # 0xE7000000
    addiu $t2, $v1, 0x8
    sw $t2, 0x0($a1)
    sw $t3, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t5, 0xBC00                      # 0xBC000806
    addiu $t4, $v1, 0x8
    sw $t4, 0x0($a1)
    ori $t5, $t5, 0x806
    lui $a0, %hi(loaded_blocks+0x10)
    sw $t5, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     sw $v1, 0x34($sp)
    lw $a2, 0x34($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t7, 0xBC00                      # 0xBC000C06
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    ori $t7, $t7, 0xC06
    lui $a0, %hi(loaded_blocks+0x12)
    sw $t7, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x12)($a0)
    jal MemoryAddress
     sw $v1, 0x30($sp)
    lw $a3, 0x30($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a3)
    lw $v1, 0x0($a1)
    lui $t9, 0x102                       # 0x01020040
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    ori $t9, $t9, 0x40
    sw $t9, 0x0($v1)
    lw $t0, 0x18($s0)
    lui $t2, 0x600                       # 0x06000000
    sw $t0, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    sw $t2, 0x0($v1)
    lw $t3, 0x44($s0)
    nop
    sw $t3, 0x4($v1)
2:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8006CE68 SlabTouchRider
# WHAT IT DOES: Lets a slab act on one rider.
# HOW: Turns the rider's place into the slab's own space. If bit 13 of flags
#   is clear and he is over the slab, down to 16 units under its top, he is
#   put on top and in the middle of it, bit 25 is set and the slab's slope is
#   given to him. Else both ends push him like posts, and beside the slab he
#   is moved out to the nearer side.
# Entry: the rider, the object. Exit: nothing.
.section .text.SlabTouchRider, "ax", @progbits
.globl SlabTouchRider
SlabTouchRider:
    addiu $sp, $sp, -0x90
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    move $s0, $a1
    move $s1, $a0
    bne $t6, $zero, 5f
     sw $ra, 0x1C($sp)
    lb $t7, 0x13($a0)
    addiu $a0, $sp, 0x58
    beq $t7, $zero, 5f
     lui $t0, %hi(slab_places)
    lhu $t8, 0x10($a1)
    addiu $t0, $t0, %lo(slab_places)
    sll $t9, $t8, 3
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $v0, $t9, $t0
    lh $a1, 0x14($v0)
    lh $a2, 0x16($v0)
    subu $a1, $zero, $a1
    subu $a2, $zero, $a2
    sll $t3, $a2, 16
    sll $t1, $a1, 16
    sra $a1, $t1, 16
    jal TurnYX
     sra $a2, $t3, 16
    lw $t5, 0x2FC($s1)
    nop
    andi $t6, $t5, 0x2000
    bne $t6, $zero, 1f
     nop
    lhu $t8, 0x10($s0)
    li $v1, 0x1C
    multu $t8, $v1
    lui $v0, %hi(slab_places)
    addiu $v0, $v0, %lo(slab_places)
    lw $t7, 0x1C($s1)
    addiu $a0, $sp, 0x58
    addiu $a1, $sp, 0x84
    addiu $a2, $sp, 0x78
    mflo $t9
    addu $t0, $v0, $t9
    lw $t1, 0x8($t0)
    nop
    subu $t2, $t7, $t1
    sw $t2, 0x84($sp)
    lhu $t4, 0x10($s0)
    lw $t3, 0x5C($s1)
    multu $t4, $v1
    mflo $t5
    addu $t6, $v0, $t5
    lw $t8, 0xC($t6)
    nop
    subu $t9, $t3, $t8
    sw $t9, 0x88($sp)
    lhu $t7, 0x10($s0)
    lw $t0, 0x24($s1)
    multu $t7, $v1
    mflo $t1
    addu $t2, $v0, $t1
    lw $t4, 0x10($t2)
    nop
    subu $t5, $t0, $t4
    jal TurnPoint
     sw $t5, 0x8C($sp)
    lw $v0, 0x40($s0)
    lw $t6, 0x80($sp)
    subu $t3, $zero, $v0
    slt $at, $t6, $t3
    bne $at, $zero, 1f
     slt $at, $v0, $t6
    bne $at, $zero, 1f
     lui $t9, 0xFFFD                      # 0xFFFD0000
    lw $v0, 0x38($s0)
    lw $t8, 0x78($sp)
    subu $t7, $t9, $v0
    slt $at, $t8, $t7
    bne $at, $zero, 1f
     lui $at, 0x3                         # 0x00030000
    addu $t1, $v0, $at
    slt $at, $t1, $t8
    bne $at, $zero, 1f
     nop
    lw $t2, 0x7C($sp)
    lui $at, 0xFFF0                      # 0xFFF00001
    ori $at, $at, 0x1
    slt $at, $t2, $at
    bne $at, $zero, 1f
     nop
    lw $v1, 0x3C($s0)
    subu $t4, $zero, $t8
    slt $at, $v1, $t2
    bne $at, $zero, 1f
     subu $t0, $v1, $t2
    sw $t0, 0x88($sp)
    sw $t4, 0x84($sp)
    sw $zero, 0x8C($sp)
    lhu $t5, 0x10($s0)
    lui $t6, %hi(slab_places)
    sll $t3, $t5, 3
    subu $t3, $t3, $t5
    sll $t3, $t3, 2
    addiu $t6, $t6, %lo(slab_places)
    addu $v0, $t3, $t6
    lh $a1, 0x14($v0)
    lh $a2, 0x16($v0)
    jal TurnXY
     addiu $a0, $sp, 0x58
    addiu $a0, $sp, 0x58
    addiu $a1, $sp, 0x84
    jal TurnPoint
     addiu $a2, $sp, 0x78
    lw $t9, 0x1C($s1)
    lw $t7, 0x78($sp)
    lw $t2, 0x5C($s1)
    addu $t1, $t9, $t7
    sw $t1, 0x1C($s1)
    lw $t0, 0x7C($sp)
    lw $t4, 0x24($s1)
    addu $t8, $t2, $t0
    sw $t8, 0x5C($s1)
    lw $t5, 0x80($sp)
    lw $t6, 0x2FC($s1)
    lui $at, 0x200                       # 0x02000000
    addu $t3, $t4, $t5
    or $t9, $t6, $at
    sw $t3, 0x24($s1)
    sw $t9, 0x2FC($s1)
    lhu $t7, 0x10($s0)
    li $v1, 0x1C
    multu $t7, $v1
    lui $v0, %hi(slab_places)
    addiu $v0, $v0, %lo(slab_places)
    mflo $t1
    addu $t2, $v0, $t1
    lh $t0, 0x16($t2)
    nop
    sh $t0, 0x332($s1)
    lhu $t8, 0x10($s0)
    nop
    multu $t8, $v1
    mflo $t4
    addu $t5, $v0, $t4
    lh $t3, 0x14($t5)
    b 5f
     sh $t3, 0x334($s1)
1:
    lh $t6, 0x578($s1)
    nop
    bne $t6, $zero, 2f
     nop
    lw $a1, 0x38($s0)
    lui $at, 0x3                         # 0x00030000
    lh $a3, 0x0($s1)
    addiu $a0, $s0, 0x1C
    lui $a2, 0x12                        # 0x00120000
    jal TouchPushRiderOnly
     addu $a1, $a1, $at
    lw $a1, 0x38($s0)
    lui $at, 0x3                         # 0x00030000
    lh $a3, 0x0($s1)
    addiu $a0, $s0, 0x28
    lui $a2, 0x10                        # 0x00100000
    jal TouchPushRiderOnly
     addu $a1, $a1, $at
2:
    lhu $t7, 0x10($s0)
    li $v1, 0x1C
    multu $t7, $v1
    lui $v0, %hi(slab_places)
    addiu $v0, $v0, %lo(slab_places)
    lw $t9, 0x1C($s1)
    addiu $a0, $sp, 0x58
    addiu $a1, $sp, 0x84
    addiu $a2, $sp, 0x78
    mflo $t1
    addu $t2, $v0, $t1
    lw $t0, 0x8($t2)
    nop
    subu $t8, $t9, $t0
    sw $t8, 0x84($sp)
    lhu $t5, 0x10($s0)
    lw $t4, 0x5C($s1)
    multu $t5, $v1
    mflo $t3
    addu $t6, $v0, $t3
    lw $t7, 0xC($t6)
    nop
    subu $t1, $t4, $t7
    sw $t1, 0x88($sp)
    lhu $t9, 0x10($s0)
    lw $t2, 0x24($s1)
    multu $t9, $v1
    mflo $t0
    addu $t8, $v0, $t0
    lw $t5, 0x10($t8)
    nop
    subu $t3, $t2, $t5
    jal TurnPoint
     sw $t3, 0x8C($sp)
    lw $v0, 0x7C($sp)
    nop
    bgtz $v0, 5f
     lui $at, 0xFFEA                      # 0xFFEA0000
    slt $at, $v0, $at
    bne $at, $zero, 6f
     lw $ra, 0x1C($sp)
    lw $v0, 0x40($s0)
    lw $t6, 0x80($sp)
    subu $t4, $zero, $v0
    slt $at, $t6, $t4
    bne $at, $zero, 6f
     lw $ra, 0x1C($sp)
    lw $t7, 0x80($sp)
    lw $t1, 0x78($sp)
    slt $at, $v0, $t7
    bne $at, $zero, 5f
     lui $a2, 0xFFFD                      # 0xFFFD0000
    lw $v0, 0x38($s0)
    lw $a0, 0x280($s1)
    subu $t9, $zero, $v0
    subu $t0, $t9, $a0
    addu $t8, $t0, $a2
    slt $at, $t1, $t8
    bne $at, $zero, 5f
     addu $v1, $v0, $a0
    lw $t2, 0x78($sp)
    lui $at, 0x3                         # 0x00030000
    addu $a1, $v1, $at
    slt $at, $a1, $t2
    bne $at, $zero, 6f
     lw $ra, 0x1C($sp)
    lw $t5, 0x78($sp)
    move $v0, $zero
    bltz $t5, 3f
     subu $a0, $zero, $v1
    slt $at, $t5, $a1
    beq $at, $zero, 4f
     nop
    subu $v0, $v1, $t5
    lui $at, 0x3                         # 0x00030000
    b 4f
     addu $v0, $v0, $at
3:
    lw $t6, 0x78($sp)
    addu $t3, $a0, $a2
    slt $at, $t3, $t6
    beq $at, $zero, 4f
     subu $t4, $a0, $t6
    addu $v0, $t4, $a2
4:
    beq $v0, $zero, 5f
     addiu $a0, $sp, 0x58
    lhu $t7, 0x10($s0)
    lui $a1, %hi(slab_places+0x16)
    sll $t9, $t7, 3
    subu $t9, $t9, $t7
    sll $t9, $t9, 2
    addu $a1, $a1, $t9
    lh $a1, %lo(slab_places+0x16)($a1)
    jal TurnY
     sw $v0, 0x44($sp)
    lw $v0, 0x44($sp)
    sw $zero, 0x88($sp)
    sw $zero, 0x8C($sp)
    addiu $a0, $sp, 0x58
    addiu $a1, $sp, 0x84
    addiu $a2, $sp, 0x78
    jal TurnPoint
     sw $v0, 0x84($sp)
    lw $t0, 0x1C($s1)
    lw $t1, 0x78($sp)
    lw $t2, 0x24($s1)
    addu $t8, $t0, $t1
    sw $t8, 0x1C($s1)
    lw $t5, 0x80($sp)
    nop
    addu $t3, $t2, $t5
    sw $t3, 0x24($s1)
5:
    lw $ra, 0x1C($sp)
6:
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 8006D2D0 SlabUpdate
# WHAT IT DOES: Tries a slab on every rider in the race and has it drawn.
# HOW: The four riders one by one, those with takes_part set.
# Entry: the object. Exit: nothing.
.section .text.SlabUpdate, "ax", @progbits
.globl SlabUpdate
SlabUpdate:
    lui $a2, %hi(riders)
    addiu $a2, $a2, %lo(riders)
    lb $t6, 0x13($a2)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    move $a0, $a2
    jal SlabTouchRider
     move $a1, $s0
    lui $a2, %hi(riders)
    addiu $a2, $a2, %lo(riders)
1:
    lb $t7, 0x61F($a2)
    lui $a0, %hi(riders+0x60C)
    beq $t7, $zero, 2f
     addiu $a0, $a0, %lo(riders+0x60C)
    jal SlabTouchRider
     move $a1, $s0
    lui $a2, %hi(riders)
    addiu $a2, $a2, %lo(riders)
2:
    lb $t8, 0xC2B($a2)
    lui $a0, %hi(riders+0xC18)
    beq $t8, $zero, 3f
     addiu $a0, $a0, %lo(riders+0xC18)
    jal SlabTouchRider
     move $a1, $s0
    lui $a2, %hi(riders)
    addiu $a2, $a2, %lo(riders)
3:
    lb $t9, 0x1237($a2)
    lui $a0, %hi(riders+0x1224)
    beq $t9, $zero, 4f
     addiu $a0, $a0, %lo(riders+0x1224)
    jal SlabTouchRider
     move $a1, $s0
4:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(SlabDraw)
    addiu $a1, $a1, %lo(SlabDraw)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006D384 SlabInit
# WHAT IT DOES: Sets up a slab.
# HOW: Copies its entry of the table and works out its two ends, each taken
#   16 units lower.
# Entry: the object; its arg is the number of the slab. Exit: nothing.
.section .text.SlabInit, "ax", @progbits
.globl SlabInit
SlabInit:
    addiu $sp, $sp, -0x60
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lhu $t6, 0x10($a0)
    lui $t8, %hi(slab_places)
    sll $t7, $t6, 3
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addiu $t8, $t8, %lo(slab_places)
    addu $v0, $t7, $t8
    lh $t9, 0x14($v0)
    move $s0, $a0
    sh $t9, 0x34($a0)
    lh $t0, 0x16($v0)
    nop
    sh $t0, 0x36($a0)
    lh $t1, 0x0($v0)
    nop
    sll $t2, $t1, 16
    sw $t2, 0x38($a0)
    lh $t3, 0x2($v0)
    nop
    sll $t4, $t3, 16
    sw $t4, 0x3C($a0)
    lh $t5, 0x4($v0)
    nop
    sll $t6, $t5, 16
    sw $t6, 0x40($a0)
    lw $t7, 0x18($v0)
    nop
    sw $t7, 0x44($a0)
    lh $a2, 0x36($s0)
    lh $a1, 0x34($s0)
    jal TurnXY
     addiu $a0, $sp, 0x3C
    sw $zero, 0x34($sp)
    sw $zero, 0x30($sp)
    lw $t8, 0x40($s0)
    addiu $a0, $sp, 0x3C
    addiu $a1, $sp, 0x30
    addiu $a2, $sp, 0x24
    jal TurnPoint
     sw $t8, 0x38($sp)
    lhu $t9, 0x10($s0)
    lui $t1, %hi(slab_places)
    sll $t0, $t9, 3
    subu $t0, $t0, $t9
    sll $t0, $t0, 2
    addiu $t1, $t1, %lo(slab_places)
    addu $v0, $t0, $t1
    lw $t2, 0x8($v0)
    lw $t3, 0x24($sp)
    lui $at, 0xFFF0                      # 0xFFF00000
    addu $t4, $t2, $t3
    sw $t4, 0x1C($s0)
    lw $t6, 0x28($sp)
    lw $t5, 0xC($v0)
    addiu $a0, $sp, 0x3C
    addu $t7, $t5, $t6
    addu $t8, $t7, $at
    sw $t8, 0x20($s0)
    lw $t0, 0x2C($sp)
    lw $t9, 0x10($v0)
    addiu $a1, $sp, 0x30
    addu $t1, $t9, $t0
    sw $t1, 0x24($s0)
    sw $zero, 0x30($sp)
    sw $zero, 0x34($sp)
    lw $t2, 0x40($s0)
    addiu $a2, $sp, 0x24
    subu $t3, $zero, $t2
    jal TurnPoint
     sw $t3, 0x38($sp)
    lhu $t4, 0x10($s0)
    lui $t6, %hi(slab_places)
    sll $t5, $t4, 3
    subu $t5, $t5, $t4
    sll $t5, $t5, 2
    addiu $t6, $t6, %lo(slab_places)
    addu $v0, $t5, $t6
    lw $t7, 0x8($v0)
    lw $t8, 0x24($sp)
    lui $at, 0xFFF0                      # 0xFFF00000
    addu $t9, $t7, $t8
    sw $t9, 0x28($s0)
    lw $t1, 0x28($sp)
    lw $t0, 0xC($v0)
    lui $a1, %hi(SlabUpdate)
    addu $t2, $t0, $t1
    addu $t3, $t2, $at
    sw $t3, 0x2C($s0)
    lw $t5, 0x2C($sp)
    lw $t4, 0x10($v0)
    addiu $a1, $a1, %lo(SlabUpdate)
    addu $t6, $t4, $t5
    sw $t6, 0x30($s0)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x60
