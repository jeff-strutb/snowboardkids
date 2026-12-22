# The snowmen that stand along a course in the shooting game.

.set noreorder
.set noat
.set nomacro

# @routine 80065FD8 TargetSnowmenDraw
# WHAT IT DOES: Draws the snowmen that still stand and are near the view.
# HOW: Names the model and its textures once, before the first of them.
# Entry: the snowmen. Exit: nothing.
.section .text.TargetSnowmenDraw, "ax", @progbits
.globl TargetSnowmenDraw
TargetSnowmenDraw:
    addiu $sp, $sp, -0x40
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    sw $s4, 0x28($sp)
    lui $s4, %hi(target_snowman_lists)
    sll $t7, $t6, 2
    addu $s4, $s4, $t7
    lw $s4, %lo(target_snowman_lists)($s4)
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a0, 0x40($sp)
    lh $v0, 0x0($s4)
    li $at, -0x1
    li $fp, 0x1
    beq $v0, $at, 4f
     move $s6, $zero
    lui $s7, %hi(loaded_blocks)
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    addiu $s7, $s7, %lo(loaded_blocks)
1:
    beq $v0, $zero, 3f
     nop
    jal ViewDrawsPoint
     addiu $a0, $s4, 0x4
    beq $v0, $zero, 3f
     lui $s5, 0x200                       # 0x02000000
    beq $fp, $zero, 2f
     addiu $s5, $s5, 0x19C0
    lw $s0, 0x0($s1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $s0, 0x8
    sw $t8, 0x0($s1)
    sw $zero, 0x4($s0)
    sw $t9, 0x0($s0)
    lw $s2, 0x0($s1)
    lui $t1, 0xBC00                      # 0xBC000806
    addiu $t0, $s2, 0x8
    sw $t0, 0x0($s1)
    ori $t1, $t1, 0x806
    sw $t1, 0x0($s2)
    lh $a0, 0x14($s7)
    jal MemoryAddress
     move $fp, $zero
    sw $v0, 0x4($s2)
    lw $s3, 0x0($s1)
    lui $t3, 0xBC00                      # 0xBC000C06
    addiu $t2, $s3, 0x8
    sw $t2, 0x0($s1)
    ori $t3, $t3, 0xC06
    sw $t3, 0x0($s3)
    lh $a0, 0x16($s7)
    jal MemoryAddress
     nop
    sw $v0, 0x4($s3)
2:
    lw $s0, 0x0($s1)
    lui $t5, 0x102                       # 0x01020040
    addiu $t4, $s0, 0x8
    sw $t4, 0x0($s1)
    ori $t5, $t5, 0x40
    sw $t5, 0x0($s0)
    lw $t6, 0x40($sp)
    sll $t8, $s6, 6
    lw $t7, 0x18($t6)
    lui $t1, 0x600                       # 0x06000000
    addu $t9, $t7, $t8
    sw $t9, 0x4($s0)
    lw $s0, 0x0($s1)
    nop
    addiu $t0, $s0, 0x8
    sw $t0, 0x0($s1)
    sw $s5, 0x4($s0)
    sw $t1, 0x0($s0)
3:
    lh $v0, 0x14($s4)
    li $at, -0x1
    addiu $s4, $s4, 0x14
    bne $v0, $at, 1b
     addiu $s6, $s6, 0x1
4:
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
     addiu $sp, $sp, 0x40

# @routine 80066158 TargetSnowmenUpdate
# WHAT IT DOES: Makes the snowmen solid and has the first rider's shots knock
#   them down, in a pause too.
# HOW: For each that stands goes through the shots under way (a list from
#   shots); one whose ball touches the snowman's, 14 units up, is spent, the
#   snowman flies into eight pieces and the count goes up. Tests the box before
#   the distance.
# Entry: the snowmen. Exit: first_rider_targets_hit.
.section .text.TargetSnowmenUpdate, "ax", @progbits
.globl TargetSnowmenUpdate
TargetSnowmenUpdate:
    addiu $sp, $sp, -0x90
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    sw $s4, 0x28($sp)
    lui $s4, %hi(target_snowman_lists)
    sll $t7, $t6, 2
    addu $s4, $s4, $t7
    lw $s4, %lo(target_snowman_lists)($s4)
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a0, 0x90($sp)
    lh $v0, 0x0($s4)
    li $at, -0x1
    beq $v0, $at, 6f
     lui $s7, 0x7                         # 0x00070000
    li $fp, 0x8
    lui $s6, 0xFFF2                      # 0xFFF20000
    lui $s5, 0xE                         # 0x000E0000
1:
    beq $v0, $zero, 5f
     addiu $a0, $s4, 0x4
    move $a1, $s5
    lui $a2, 0x10                        # 0x00100000
    jal TouchPushRiders
     li $a3, 0x2
    lui $s1, %hi(riders+0x50C)
    lw $s1, %lo(riders+0x50C)($s1)
    nop
    beq $s1, $zero, 5f
     nop
2:
    lb $t8, 0x14($s1)
    nop
    bne $t8, $zero, 4f
     nop
    lw $t9, 0x10($s1)
    lw $t0, 0x4($s1)
    lw $t1, 0x4($s4)
    addu $s2, $t9, $s5
    subu $s3, $t0, $t1
    slt $at, $s3, $s2
    beq $at, $zero, 4f
     subu $v0, $zero, $s2
    slt $at, $v0, $s3
    beq $at, $zero, 4f
     nop
    lw $t2, 0x8($s1)
    lw $t3, 0x8($s4)
    nop
    subu $t4, $t2, $t3
    addu $v1, $t4, $s6
    slt $at, $v1, $s2
    beq $at, $zero, 4f
     slt $at, $v0, $v1
    beq $at, $zero, 4f
     nop
    lw $t5, 0xC($s1)
    lw $t6, 0xC($s4)
    nop
    subu $s0, $t5, $t6
    slt $at, $s0, $s2
    beq $at, $zero, 4f
     slt $at, $v0, $s0
    beq $at, $zero, 4f
     sra $a2, $v1, 31
    sw $a2, 0x40($sp)
    sw $v1, 0x44($sp)
    move $a0, $a2
    move $a1, $v1
    jal __ll_mul
     move $a3, $v1
    sra $a2, $s3, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $s3, 0x44($sp)
    move $a1, $s3
    jal __ll_mul
     move $a3, $s3
    sra $a2, $s0, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v0, 0x58($sp)
    sw $v1, 0x5C($sp)
    sw $s0, 0x44($sp)
    move $a1, $s0
    jal __ll_mul
     move $a3, $s0
    lw $t1, 0x5C($sp)
    lw $t5, 0x54($sp)
    addu $t3, $v1, $t1
    sltu $at, $t3, $t1
    lw $t0, 0x58($sp)
    addu $t2, $at, $v0
    addu $a1, $t3, $t5
    lw $t4, 0x50($sp)
    sltu $at, $a1, $t5
    addu $t2, $t2, $t0
    addu $a0, $at, $t2
    jal SquareRoot
     addu $a0, $a0, $t4
    slt $at, $v0, $s2
    beq $at, $zero, 4f
     li $t6, 0x1
    sb $t6, 0x14($s1)
    move $s0, $zero
3:
    lw $t7, 0x8($s4)
    sll $a3, $s0, 16
    sra $t8, $a3, 16
    lw $a0, 0x4($s4)
    lw $a2, 0xC($s4)
    move $a3, $t8
    jal PieceMakeSnow
     addu $a1, $t7, $s7
    addiu $s0, $s0, 0x1
    bne $s0, $fp, 3b
     nop
    sh $zero, 0x0($s4)
    lui $t9, %hi(first_rider_targets_hit)
    lh $t9, %lo(first_rider_targets_hit)($t9)
    lui $at, %hi(first_rider_targets_hit)
    addiu $t0, $t9, 0x1
    b 5f
     sh $t0, %lo(first_rider_targets_hit)($at)
4:
    lw $s1, 0x0($s1)
    nop
    bne $s1, $zero, 2b
     nop
5:
    lh $v0, 0x14($s4)
    li $at, -0x1
    bne $v0, $at, 1b
     addiu $s4, $s4, 0x14
6:
    lui $a0, %hi(scene_draw_list_2)
    lui $a1, %hi(TargetSnowmenDraw)
    lw $a2, 0x90($sp)
    addiu $a1, $a1, %lo(TargetSnowmenDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_2)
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
     addiu $sp, $sp, 0x90

# @routine 800663C8 TargetSnowmenReset
# WHAT IT DOES: Stands all snowmen up and makes their matrices.
# HOW: A twelfth of the model's size, each facing its way; written out of the
#   cache for the RSP.
# Entry: the snowmen. Exit: nothing.
.section .text.TargetSnowmenReset, "ax", @progbits
.globl TargetSnowmenReset
TargetSnowmenReset:
    addiu $sp, $sp, -0x70
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    sw $s1, 0x1C($sp)
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    lui $s1, %hi(target_snowman_lists)
    sll $t7, $t6, 2
    lh $v0, 0x1C($a0)
    addu $s1, $s1, $t7
    lw $s1, %lo(target_snowman_lists)($s1)
    move $s5, $a0
    move $s4, $a0
    blez $v0, 20f
     move $s2, $zero
    li $s6, 0x1
    addiu $s3, $sp, 0x50
    li $s0, 0xC
1:
    lh $a1, 0x10($s1)
    jal TurnY
     move $a0, $s3
    lh $t8, 0x50($sp)
    lh $t0, 0x52($sp)
    div $zero, $t8, $s0
    lh $t2, 0x54($sp)
    lh $t4, 0x56($sp)
    lh $t6, 0x58($sp)
    bne $s0, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $s0, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 3f
     nop
    break 6
3:
    lh $t8, 0x5A($sp)
    move $a0, $s3
    mflo $t9
    sh $t9, 0x50($sp)
    nop
    div $zero, $t0, $s0
    bne $s0, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $s0, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $t0, $at, 5f
     nop
    break 6
5:
    lh $t0, 0x5C($sp)
    mflo $t1
    sh $t1, 0x52($sp)
    nop
    div $zero, $t2, $s0
    bne $s0, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $s0, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $t2, $at, 7f
     nop
    break 6
7:
    lh $t2, 0x5E($sp)
    mflo $t3
    sh $t3, 0x54($sp)
    nop
    div $zero, $t4, $s0
    bne $s0, $zero, 8f
     nop
    break 7
8:
    li $at, -0x1
    bne $s0, $at, 9f
     lui $at, 0x8000                      # 0x80000000
    bne $t4, $at, 9f
     nop
    break 6
9:
    lh $t4, 0x60($sp)
    mflo $t5
    sh $t5, 0x56($sp)
    nop
    div $zero, $t6, $s0
    bne $s0, $zero, 10f
     nop
    break 7
10:
    li $at, -0x1
    bne $s0, $at, 11f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 11f
     nop
    break 6
11:
    mflo $t7
    sh $t7, 0x58($sp)
    nop
    div $zero, $t8, $s0
    bne $s0, $zero, 12f
     nop
    break 7
12:
    li $at, -0x1
    bne $s0, $at, 13f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 13f
     nop
    break 6
13:
    mflo $t9
    sh $t9, 0x5A($sp)
    nop
    div $zero, $t0, $s0
    bne $s0, $zero, 14f
     nop
    break 7
14:
    li $at, -0x1
    bne $s0, $at, 15f
     lui $at, 0x8000                      # 0x80000000
    bne $t0, $at, 15f
     nop
    break 6
15:
    sll $t0, $s2, 6
    mflo $t1
    sh $t1, 0x5C($sp)
    nop
    div $zero, $t2, $s0
    bne $s0, $zero, 16f
     nop
    break 7
16:
    li $at, -0x1
    bne $s0, $at, 17f
     lui $at, 0x8000                      # 0x80000000
    bne $t2, $at, 17f
     nop
    break 6
17:
    mflo $t3
    sh $t3, 0x5E($sp)
    nop
    div $zero, $t4, $s0
    bne $s0, $zero, 18f
     nop
    break 7
18:
    li $at, -0x1
    bne $s0, $at, 19f
     lui $at, 0x8000                      # 0x80000000
    bne $t4, $at, 19f
     nop
    break 6
19:
    mflo $t5
    sh $t5, 0x60($sp)
    lw $t6, 0x4($s1)
    nop
    sw $t6, 0x64($sp)
    lw $t7, 0x8($s1)
    nop
    sw $t7, 0x68($sp)
    lw $t8, 0xC($s1)
    nop
    sw $t8, 0x6C($sp)
    lw $t9, 0x18($s5)
    jal MatrixFromXform
     addu $a1, $t9, $t0
    sh $s6, 0x0($s1)
    lh $t1, 0x1C($s4)
    addiu $s2, $s2, 0x1
    slt $at, $s2, $t1
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x14
    lh $v0, 0x1C($s5)
    nop
20:
    lw $a0, 0x18($s5)
    jal osWritebackDCache
     sll $a1, $v0, 6
    lw $ra, 0x34($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 800666B0 TargetSnowmenInit
# WHAT IT DOES: Sets a course's snowmen up.
# HOW: Counts them and gets memory for their matrices. A course with none keeps
#   coming here every frame, to no effect.
# Entry: the snowmen. Exit: how many there are, in target_count too.
.section .text.TargetSnowmenInit, "ax", @progbits
.globl TargetSnowmenInit
TargetSnowmenInit:
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $v0, %hi(target_snowman_lists)
    sll $t7, $t6, 2
    addiu $sp, $sp, -0x18
    addu $v0, $v0, $t7
    lw $v0, %lo(target_snowman_lists)($v0)
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lh $t8, 0x0($v0)
    li $a1, -0x1
    beq $a1, $t8, 2f
     move $v1, $zero
1:
    lh $t9, 0x14($v0)
    addiu $v1, $v1, 0x1
    bne $a1, $t9, 1b
     addiu $v0, $v0, 0x14
2:
    lw $t0, 0x18($sp)
    lui $at, %hi(target_count)
    sh $v1, %lo(target_count)($at)
    beq $v1, $zero, 3f
     sh $v1, 0x1C($t0)
    jal MemoryTake
     sll $a0, $v1, 6
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x4C($v1)
    lh $a0, 0x4C($v1)
    jal MemoryAddress
     nop
    lw $a0, 0x18($sp)
    jal TargetSnowmenReset
     sw $v0, 0x18($a0)
    lw $a0, 0x18($sp)
    lui $a1, %hi(TargetSnowmenUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(TargetSnowmenUpdate)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
