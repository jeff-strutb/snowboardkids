# The glitter that flies off to both sides when a board gets its new colour.

.set noreorder
.set noat
.set nomacro

# @routine 8002FC00 ShopColorSparksDraw
# WHAT IT DOES: Draws the twelve sparks.
# HOW: Six lie round the point that drifts right, the same six upside down
#   round the one that drifts left.
# Entry: o, the object. Exit: nothing.
.section .text.ShopColorSparksDraw, "ax", @progbits
.globl ShopColorSparksDraw
ShopColorSparksDraw:
    addiu $sp, $sp, -0x48
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s0, 0x28($sp)
    sw $s6, 0x40($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    lui $s0, %hi(shop_color_spark_places)
    lui $s3, %hi(loaded_blocks)
    lui $s4, %hi(D_800B7E58)
    lui $s5, %hi(D_800B7E70)
    move $s1, $a0
    sw $ra, 0x44($sp)
    addiu $s5, $s5, %lo(D_800B7E70)
    addiu $s4, $s4, %lo(D_800B7E58)
    addiu $s3, $s3, %lo(loaded_blocks)
    addiu $s0, $s0, %lo(shop_color_spark_places)
    move $s2, $a0
    li $s6, -0x1
1:
    sltu $at, $s0, $s4
    beq $at, $zero, 2f
     nop
    lh $a0, 0x38($s3)
    jal MemoryAddress
     nop
    lh $t6, 0x0($s0)
    lh $t7, 0x18($s1)
    lh $t0, 0x2($s0)
    lh $t1, 0x1C($s1)
    lhu $a3, 0x1E($s2)
    addu $a0, $t6, $t7
    addu $a1, $t0, $t1
    addiu $a1, $a1, -0x8
    addiu $a3, $a3, 0x39
    andi $t4, $a3, 0xFFFF
    sll $t2, $a1, 16
    sll $t8, $a0, 16
    li $t6, 0x20
    li $t5, 0x20
    sw $t5, 0x10($sp)
    sw $t6, 0x14($sp)
    sra $a0, $t8, 16
    sra $a1, $t2, 16
    move $a3, $t4
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    b 3f
     addiu $s0, $s0, 0x4
2:
    lh $a0, 0x38($s3)
    jal MemoryAddress
     nop
    lh $t1, -0x16($s0)
    lh $t2, 0x1C($s1)
    lh $t7, -0x18($s0)
    addu $t3, $t1, $t2
    multu $t3, $s6
    lh $t8, 0x1A($s1)
    lhu $a3, 0x1E($s2)
    addu $a0, $t7, $t8
    addiu $a3, $a3, 0x39
    andi $t6, $a3, 0xFFFF
    sll $t9, $a0, 16
    li $t8, 0x20
    li $t7, 0x20
    sw $t7, 0x10($sp)
    sw $t8, 0x14($sp)
    sra $a0, $t9, 16
    mflo $a1
    addiu $a1, $a1, -0x8
    sll $t4, $a1, 16
    sra $a1, $t4, 16
    move $a3, $t6
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    addiu $s0, $s0, 0x4
3:
    bne $s0, $s5, 1b
     addiu $s2, $s2, 0x2
    lw $ra, 0x44($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    lw $s5, 0x3C($sp)
    lw $s6, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8002FD70 ShopColorSparksUpdate
# WHAT IT DOES: Moves the sparks a dot apart each frame and gives each its
#   next picture.
# HOW: Their height is half of paint_view_height; when that is 0 they are freed.
# Entry: o, the object. Exit: nothing.
.section .text.ShopColorSparksUpdate, "ax", @progbits
.globl ShopColorSparksUpdate
ShopColorSparksUpdate:
    lui $t6, %hi(paint_view_height)
    lh $t6, %lo(paint_view_height)($t6)
    move $a2, $a0
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t8, 0x18($a2)
    lh $t0, 0x1A($a2)
    bgez $t6, 1f
     sra $t7, $t6, 1
    addiu $at, $t6, 0x1
    sra $t7, $at, 1
1:
    addiu $t9, $t8, 0x1
    addiu $t1, $t0, -0x1
    sh $t7, 0x1C($a2)
    sh $t9, 0x18($a2)
    sh $t1, 0x1A($a2)
    move $v0, $a2
    li $a0, 0xC
    move $a1, $zero
    li $v1, 0x6
2:
    lhu $t2, 0x1E($v0)
    lhu $t5, 0x20($v0)
    addiu $t3, $t2, 0x1
    div $zero, $t3, $v1
    addiu $t6, $t5, 0x1
    lhu $t8, 0x22($v0)
    lhu $t1, 0x24($v0)
    addiu $t9, $t8, 0x1
    addiu $t2, $t1, 0x1
    bne $v1, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v1, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t3, $at, 4f
     nop
    break 6
4:
    addiu $a1, $a1, 0x4
    addiu $v0, $v0, 0x8
    mfhi $t4
    sh $t4, 0x16($v0)
    nop
    div $zero, $t6, $v1
    bne $v1, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $v1, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 6f
     nop
    break 6
6:
    mfhi $t7
    sh $t7, 0x18($v0)
    nop
    div $zero, $t9, $v1
    bne $v1, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $v1, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 8f
     nop
    break 6
8:
    mfhi $t0
    sh $t0, 0x1A($v0)
    nop
    div $zero, $t2, $v1
    bne $v1, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $v1, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $t2, $at, 10f
     nop
    break 6
10:
    mfhi $t3
    sh $t3, 0x1C($v0)
    bne $a1, $a0, 2b
     nop
    lh $t4, 0x1C($a2)
    lui $a0, %hi(front_draw_list)
    bne $t4, $zero, 11f
     addiu $a0, $a0, %lo(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 12f
     lw $ra, 0x14($sp)
11:
    lui $a1, %hi(ShopColorSparksDraw)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(ShopColorSparksDraw)
    lw $ra, 0x14($sp)
12:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002FEF8 ShopColorSparksInit
# WHAT IT DOES: Starts the sparks round the new colour, each at a random
#   picture.
# HOW: Sets the record and hands over to ShopColorSparksUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.ShopColorSparksInit, "ax", @progbits
.globl ShopColorSparksInit
ShopColorSparksInit:
    addiu $sp, $sp, -0x30
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    li $t6, 0x5
    li $t7, 0x48
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    lui $t8, %hi(paint_view_height)
    lh $t8, %lo(paint_view_height)($t8)
    move $s2, $a0
    bgez $t8, 1f
     sra $t9, $t8, 1
    addiu $at, $t8, 0x1
    sra $t9, $at, 1
1:
    sh $t9, 0x1C($s2)
    move $s1, $s2
    move $s0, $zero
    li $s3, 0x6
    li $s4, 0xC
2:
    jal RandomDraw
     nop
    div $zero, $v0, $s3
    addiu $s0, $s0, 0x1
    bne $s3, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $s3, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 4f
     nop
    break 6
4:
    addiu $s1, $s1, 0x2
    mfhi $t0
    sh $t0, 0x1C($s1)
    bne $s0, $s4, 2b
     nop
    lui $a1, %hi(ShopColorSparksUpdate)
    addiu $a1, $a1, %lo(ShopColorSparksUpdate)
    jal ObjectSetUpdate
     move $a0, $s2
    lw $ra, 0x2C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30
