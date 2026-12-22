# The snowman a rider is turned into: it stands round him until he is free,
# then flies to pieces.

.set noreorder
.set noat
.set nomacro

# @routine 80061484 SnowmanShellDraw
# WHAT IT DOES: Draws the snowman round a rider.
# HOW: One matrix a frame for all views.
# Entry: the snowman. Exit: nothing.
.section .text.SnowmanShellDraw, "ax", @progbits
.globl SnowmanShellDraw
SnowmanShellDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x48
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a3, $a0
    li $t7, 0x1
    sb $t7, 0x4A($a0)
1:
    lbu $t8, 0x4A($a3)
    addiu $a0, $a3, 0x24
    beq $t8, $zero, 2f
     nop
    sb $zero, 0x4A($a3)
    jal MatrixMake
     sw $a3, 0x48($sp)
    lw $a3, 0x48($sp)
    nop
    sw $v0, 0x44($a3)
2:
    lw $t9, 0x44($a3)
    lui $a1, %hi(gfx_next)
    beq $t9, $zero, 3f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t2, 0xE700                      # 0xE7000000
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    sw $t2, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t4, 0xBC00                      # 0xBC000806
    addiu $t3, $v1, 0x8
    sw $t3, 0x0($a1)
    ori $t4, $t4, 0x806
    lui $a0, %hi(course_things_model_block)
    sw $t4, 0x0($v1)
    lh $a0, %lo(course_things_model_block)($a0)
    sw $a3, 0x48($sp)
    jal MemoryAddress
     sw $v1, 0x1C($sp)
    lw $a2, 0x1C($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t6, 0xBC00                      # 0xBC000C06
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    ori $t6, $t6, 0xC06
    lui $a0, %hi(course_things_pictures_block)
    sw $t6, 0x0($v1)
    lh $a0, %lo(course_things_pictures_block)($a0)
    jal MemoryAddress
     sw $v1, 0x18($sp)
    lw $t0, 0x18($sp)
    lw $a3, 0x48($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($t0)
    lw $v1, 0x0($a1)
    lui $t8, 0x102                       # 0x01020040
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t8, $t8, 0x40
    sw $t8, 0x0($v1)
    lw $t9, 0x44($a3)
    lui $t3, 0x200                       # 0x02000000
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    addiu $t3, $t3, 0x19C0
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    lui $t2, 0x600                       # 0x06000000
    sw $t2, 0x0($v1)
    sw $t3, 0x4($v1)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @routine 800615BC SnowmanShellUpdate
# WHAT IT DOES: Keeps the snowman round its rider; breaks it when he is free.
# HOW: Takes the first of the rider's own turns and places at a quarter of the
#   size. Without bit 0x400000 in flags come the sound, eight pieces of snow and
#   the end.
# Entry: the snowman. Exit: nothing.
.section .text.SnowmanShellUpdate, "ax", @progbits
.globl SnowmanShellUpdate
SnowmanShellUpdate:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lhu $t6, 0x10($a0)
    li $a1, 0x60C
    multu $t6, $a1
    lui $v1, %hi(riders)
    addiu $v1, $v1, %lo(riders)
    move $s1, $a0
    li $a2, 0x7F
    mflo $t7
    addu $t8, $v1, $t7
    lw $at, 0x94($t8)
    nop
    sw $at, 0x24($a0)
    lw $t1, 0x98($t8)
    lh $t2, 0x24($a0)
    sw $t1, 0x28($a0)
    lw $at, 0x9C($t8)
    nop
    sw $at, 0x2C($a0)
    lw $t1, 0xA0($t8)
    nop
    sw $t1, 0x30($a0)
    lw $at, 0xA4($t8)
    nop
    sw $at, 0x34($a0)
    lw $t1, 0xA8($t8)
    nop
    sw $t1, 0x38($a0)
    lw $at, 0xAC($t8)
    nop
    sw $at, 0x3C($a0)
    lw $t1, 0xB0($t8)
    nop
    sw $t1, 0x40($a0)
    lh $t4, 0x26($s1)
    bgez $t2, 1f
     sra $t3, $t2, 2
    addiu $at, $t2, 0x3
    sra $t3, $at, 2
1:
    lh $t6, 0x28($s1)
    lh $t0, 0x2A($s1)
    lh $t8, 0x2C($s1)
    lh $t2, 0x2E($s1)
    sh $t3, 0x24($s1)
    bgez $t4, 2f
     sra $t5, $t4, 2
    addiu $at, $t4, 0x3
    sra $t5, $at, 2
2:
    lh $t4, 0x30($s1)
    sh $t5, 0x26($s1)
    bgez $t6, 3f
     sra $t7, $t6, 2
    addiu $at, $t6, 0x3
    sra $t7, $at, 2
3:
    lh $t6, 0x32($s1)
    sh $t7, 0x28($s1)
    bgez $t0, 4f
     sra $t9, $t0, 2
    addiu $at, $t0, 0x3
    sra $t9, $at, 2
4:
    lh $t0, 0x34($s1)
    sh $t9, 0x2A($s1)
    bgez $t8, 5f
     sra $t1, $t8, 2
    addiu $at, $t8, 0x3
    sra $t1, $at, 2
5:
    lhu $t8, 0x10($s1)
    sh $t1, 0x2C($s1)
    multu $t8, $a1
    li $a0, 0x11
    bgez $t2, 6f
     sra $t3, $t2, 2
    addiu $at, $t2, 0x3
    sra $t3, $at, 2
6:
    sh $t3, 0x2E($s1)
    bgez $t4, 7f
     sra $t5, $t4, 2
    addiu $at, $t4, 0x3
    sra $t5, $at, 2
7:
    mflo $t1
    sh $t5, 0x30($s1)
    bgez $t6, 8f
     sra $t7, $t6, 2
    addiu $at, $t6, 0x3
    sra $t7, $at, 2
8:
    sh $t7, 0x32($s1)
    bgez $t0, 9f
     sra $t9, $t0, 2
    addiu $at, $t0, 0x3
    sra $t9, $at, 2
9:
    sh $t9, 0x34($s1)
    addu $v0, $v1, $t1
    lw $t2, 0x2FC($v0)
    addiu $a1, $v0, 0x1C
    sll $t3, $t2, 9
    bgez $t3, 10f
     nop
    lui $a0, %hi(scene_draw_list_3)
    lui $a1, %hi(SnowmanShellDraw)
    addiu $a1, $a1, %lo(SnowmanShellDraw)
    addiu $a0, $a0, %lo(scene_draw_list_3)
    jal DrawQueueAdd
     move $a2, $s1
    b 12f
     lw $ra, 0x24($sp)
10:
    jal SoundRequestOnce
     li $a3, 0x32
    move $s0, $zero
    li $s2, 0x8
    sll $a3, $s0, 16
11:
    sra $t4, $a3, 16
    lw $a0, 0x38($s1)
    lw $a1, 0x3C($s1)
    lw $a2, 0x40($s1)
    jal PieceMakeSnow
     move $a3, $t4
    addiu $s0, $s0, 0x1
    bne $s0, $s2, 11b
     sll $a3, $s0, 16
    jal ObjectFree
     move $a0, $s1
    lw $ra, 0x24($sp)
12:
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800617C8 SnowmanShellInit
# WHAT IT DOES: Starts the snowman round the rider in arg.
# HOW: Goes straight on to SnowmanShellUpdate.
# Entry: the snowman. Exit: nothing.
.section .text.SnowmanShellInit, "ax", @progbits
.globl SnowmanShellInit
SnowmanShellInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(SnowmanShellUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SnowmanShellUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
