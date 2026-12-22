# The block of ice around a frozen rider: grows, throws the others back, and
# goes to pieces when he is free.

.set noreorder
.set noat
.set nomacro

# @routine 8005F6A4 IceBlockDraw
# WHAT IT DOES: Draws the ice around a frozen rider.
# HOW: 16 units above his middle; one matrix a frame for all views.
# Entry: the ice. Exit: nothing.
.section .text.IceBlockDraw, "ax", @progbits
.globl IceBlockDraw
IceBlockDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x48
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a2, $a0
    li $t7, 0x1
    sb $t7, 0x4A($a0)
1:
    lbu $t8, 0x4A($a2)
    lui $t2, %hi(riders)
    beq $t8, $zero, 2f
     addiu $t2, $t2, %lo(riders)
    lhu $t9, 0x10($a2)
    sb $zero, 0x4A($a2)
    sll $t1, $t9, 2
    subu $t1, $t1, $t9
    sll $t1, $t1, 5
    addu $t1, $t1, $t9
    sll $t1, $t1, 2
    subu $t1, $t1, $t9
    sll $t1, $t1, 2
    addu $v0, $t1, $t2
    lw $t3, 0x28($v0)
    lui $at, 0x10                        # 0x00100000
    sw $t3, 0x38($a2)
    lw $t4, 0x2C($v0)
    addiu $a0, $a2, 0x24
    addu $t5, $t4, $at
    sw $t5, 0x3C($a2)
    lw $t6, 0x30($v0)
    nop
    sw $t6, 0x40($a2)
    jal MatrixMake
     sw $a2, 0x48($sp)
    lw $a2, 0x48($sp)
    nop
    sw $v0, 0x44($a2)
2:
    lw $t7, 0x44($a2)
    lui $a1, %hi(gfx_next)
    beq $t7, $zero, 3f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t2, 0xBC00                      # 0xBC000806
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    ori $t2, $t2, 0x806
    lui $a0, %hi(course_things_model_block)
    sw $t2, 0x0($v1)
    lh $a0, %lo(course_things_model_block)($a0)
    sw $a2, 0x48($sp)
    jal MemoryAddress
     sw $v1, 0x1C($sp)
    lw $a3, 0x1C($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a3)
    lw $v1, 0x0($a1)
    lui $t4, 0xBC00                      # 0xBC000C06
    addiu $t3, $v1, 0x8
    sw $t3, 0x0($a1)
    ori $t4, $t4, 0xC06
    lui $a0, %hi(course_things_pictures_block)
    sw $t4, 0x0($v1)
    lh $a0, %lo(course_things_pictures_block)($a0)
    jal MemoryAddress
     sw $v1, 0x18($sp)
    lw $t0, 0x18($sp)
    lw $a2, 0x48($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($t0)
    lw $v1, 0x0($a1)
    lui $t6, 0x102                       # 0x01020040
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    ori $t6, $t6, 0x40
    sw $t6, 0x0($v1)
    lw $t7, 0x44($a2)
    lui $t1, 0x200                       # 0x02000000
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    addiu $t1, $t1, 0x3870
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v1)
    sw $t1, 0x4($v1)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @routine 8005F828 IceBlockUpdate
# WHAT IT DOES: Keeps the ice on its rider while he is frozen, pushing the
#   others away; then breaks it.
# HOW: Every frame starts from no turn and scales it by grow / 64, up to 16
#   64ths. flags bit 0x100000 says he is still frozen; without it come eight
#   pieces, the sound of breaking, and the end.
# Entry: the ice. Exit: nothing.
.section .text.IceBlockUpdate, "ax", @progbits
.globl IceBlockUpdate
IceBlockUpdate:
    addiu $sp, $sp, -0x30
    lui $t6, %hi(xform_identity)
    sw $ra, 0x2C($sp)
    sw $s3, 0x28($sp)
    sw $s2, 0x24($sp)
    sw $s1, 0x20($sp)
    sw $s0, 0x1C($sp)
    addiu $t6, $t6, %lo(xform_identity)
    lw $at, 0x0($t6)
    lhu $t0, 0x10($a0)
    sw $at, 0x24($a0)
    lw $t9, 0x4($t6)
    sll $t1, $t0, 2
    sw $t9, 0x28($a0)
    lw $at, 0x8($t6)
    subu $t1, $t1, $t0
    sw $at, 0x2C($a0)
    lw $t9, 0xC($t6)
    sll $t1, $t1, 5
    sw $t9, 0x30($a0)
    lw $at, 0x10($t6)
    addu $t1, $t1, $t0
    sw $at, 0x34($a0)
    lw $t9, 0x14($t6)
    sll $t1, $t1, 2
    sw $t9, 0x38($a0)
    lw $at, 0x18($t6)
    lui $t2, %hi(riders)
    sw $at, 0x3C($a0)
    lw $t9, 0x1C($t6)
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    addiu $t2, $t2, %lo(riders)
    addu $v0, $t1, $t2
    sw $t9, 0x40($a0)
    lw $t3, 0x28($v0)
    move $s1, $a0
    sw $t3, 0x18($a0)
    lw $t4, 0x2C($v0)
    move $s0, $zero
    sw $t4, 0x1C($a0)
    lw $t5, 0x30($v0)
    lui $s2, 0xE                         # 0x000E0000
    lui $s3, 0xB                         # 0x000B0000
    sw $t5, 0x20($a0)
1:
    lhu $t8, 0x10($s1)
    addiu $a0, $s1, 0x18
    beq $s0, $t8, 2f
     move $a1, $s2
    move $a2, $s3
    li $a3, 0x2
    jal TouchPushRider
     sw $s0, 0x10($sp)
2:
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x4
    bne $at, $zero, 1b
     nop
    lh $v0, 0x48($s1)
    lh $t7, 0x24($s1)
    lh $t0, 0x26($s1)
    multu $t7, $v0
    lh $t3, 0x28($s1)
    lh $t8, 0x2A($s1)
    lui $a0, %hi(scene_draw_list_7)
    lui $a1, %hi(IceBlockDraw)
    addiu $a1, $a1, %lo(IceBlockDraw)
    addiu $a0, $a0, %lo(scene_draw_list_7)
    move $s0, $zero
    li $s2, 0x8
    mflo $t6
    bgez $t6, 3f
     sra $t9, $t6, 6
    addiu $at, $t6, 0x3F
    sra $t9, $at, 6
3:
    multu $t0, $v0
    sh $t9, 0x24($s1)
    lh $t9, 0x2C($s1)
    mflo $t1
    bgez $t1, 4f
     sra $t2, $t1, 6
    addiu $at, $t1, 0x3F
    sra $t2, $at, 6
4:
    multu $t3, $v0
    sh $t2, 0x26($s1)
    lh $t2, 0x2E($s1)
    mflo $t4
    bgez $t4, 5f
     sra $t5, $t4, 6
    addiu $at, $t4, 0x3F
    sra $t5, $at, 6
5:
    multu $t8, $v0
    sh $t5, 0x28($s1)
    lh $t5, 0x30($s1)
    mflo $t7
    bgez $t7, 6f
     sra $t6, $t7, 6
    addiu $at, $t7, 0x3F
    sra $t6, $at, 6
6:
    multu $t9, $v0
    sh $t6, 0x2A($s1)
    lh $t6, 0x32($s1)
    mflo $t0
    bgez $t0, 7f
     sra $t1, $t0, 6
    addiu $at, $t0, 0x3F
    sra $t1, $at, 6
7:
    multu $t2, $v0
    sh $t1, 0x2C($s1)
    lh $t1, 0x34($s1)
    mflo $t3
    bgez $t3, 8f
     sra $t4, $t3, 6
    addiu $at, $t3, 0x3F
    sra $t4, $at, 6
8:
    multu $t5, $v0
    sh $t4, 0x2E($s1)
    addiu $t4, $v0, 0x2
    mflo $t8
    bgez $t8, 9f
     sra $t7, $t8, 6
    addiu $at, $t8, 0x3F
    sra $t7, $at, 6
9:
    multu $t6, $v0
    sh $t7, 0x30($s1)
    mflo $t9
    bgez $t9, 10f
     sra $t0, $t9, 6
    addiu $at, $t9, 0x3F
    sra $t0, $at, 6
10:
    multu $t1, $v0
    sh $t0, 0x32($s1)
    mflo $t2
    bgez $t2, 11f
     sra $t3, $t2, 6
    addiu $at, $t2, 0x3F
    sra $t3, $at, 6
11:
    li $at, 0x10
    beq $v0, $at, 12f
     sh $t3, 0x34($s1)
    sh $t4, 0x48($s1)
12:
    lhu $t5, 0x10($s1)
    lui $t7, %hi(riders+0x2FC)
    sll $t8, $t5, 2
    subu $t8, $t8, $t5
    sll $t8, $t8, 5
    addu $t8, $t8, $t5
    sll $t8, $t8, 2
    subu $t8, $t8, $t5
    sll $t8, $t8, 2
    addu $t7, $t7, $t8
    lw $t7, %lo(riders+0x2FC)($t7)
    nop
    sll $t6, $t7, 11
    bgez $t6, 13f
     nop
    jal DrawQueueAdd
     move $a2, $s1
    b 15f
     lw $ra, 0x2C($sp)
13:
    sll $a3, $s0, 16
14:
    sra $t9, $a3, 16
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    lw $a2, 0x20($s1)
    jal PieceMakeIce
     move $a3, $t9
    addiu $s0, $s0, 0x1
    bne $s0, $s2, 14b
     sll $a3, $s0, 16
    lhu $t0, 0x10($s1)
    lui $t3, %hi(riders)
    sll $t1, $t0, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 5
    addu $t1, $t1, $t0
    sll $t1, $t1, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    addiu $t2, $t1, 0x1C
    addiu $t3, $t3, %lo(riders)
    addu $a1, $t2, $t3
    li $a0, 0x15
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    jal ObjectFree
     move $a0, $s1
    lw $ra, 0x2C($sp)
15:
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    lw $s2, 0x24($sp)
    lw $s3, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8005FB30 IceBlockInit
# WHAT IT DOES: Starts the ice around the rider in arg.
# HOW: Small, with the sound of freezing.
# Entry: the ice. Exit: nothing.
.section .text.IceBlockInit, "ax", @progbits
.globl IceBlockInit
IceBlockInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    li $t6, 0x2
    sh $t6, 0x48($a0)
    move $t7, $a0
    lhu $t8, 0x10($t7)
    lui $t1, %hi(riders)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addiu $t0, $t9, 0x1C
    addiu $t1, $t1, %lo(riders)
    addu $a1, $t0, $t1
    li $a0, 0xF
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lw $a0, 0x18($sp)
    lui $a1, %hi(IceBlockUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(IceBlockUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
