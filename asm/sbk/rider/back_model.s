# A model that hangs at a rider's back for a second.

.set noreorder
.set noat
.set nomacro

# @routine 80061B70 BackModelDraw
# WHAT IT DOES: Draws the model.
# HOW: One matrix a frame for all views.
# Entry: the model. Exit: nothing.
.section .text.BackModelDraw, "ax", @progbits
.globl BackModelDraw
BackModelDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x48
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a3, $a0
    li $t7, 0x1
    sb $t7, 0x6A($a0)
1:
    lbu $t8, 0x6A($a3)
    addiu $a0, $a3, 0x24
    beq $t8, $zero, 2f
     nop
    sb $zero, 0x6A($a3)
    jal MatrixMake
     sw $a3, 0x48($sp)
    lw $a3, 0x48($sp)
    nop
    sw $v0, 0x64($a3)
2:
    lw $t9, 0x64($a3)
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
    lw $t9, 0x64($a3)
    lui $t3, 0x200                       # 0x02000000
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    addiu $t3, $t3, 0x3538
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

# @routine 80061CA8 BackModelUpdate
# WHAT IT DOES: Keeps the model at the rider's body until its time is up.
# HOW: Places it by the eighth part of his model. Without bit 0x2000 in flags it
#   ends at once.
# Entry: the model. Exit: nothing.
.section .text.BackModelUpdate, "ax", @progbits
.globl BackModelUpdate
BackModelUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a3, $a0
    lhu $t6, 0x10($a3)
    lui $t9, %hi(riders)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 5
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addiu $t8, $t7, 0x174
    addiu $t9, $t9, %lo(riders)
    addu $a1, $t8, $t9
    sw $a3, 0x18($sp)
    addiu $a2, $a3, 0x24
    jal XformJoin
     addiu $a0, $a0, 0x44
    lui $t0, %hi(race_paused)
    lbu $t0, %lo(race_paused)($t0)
    lw $a3, 0x18($sp)
    bne $t0, $zero, 1f
     lui $t5, %hi(riders+0x2FC)
    lhu $t3, 0x10($a3)
    lh $t1, 0x68($a3)
    sll $t4, $t3, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 5
    addu $t4, $t4, $t3
    sll $t4, $t4, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 2
    addiu $t2, $t1, -0x1
    sh $t2, 0x68($a3)
    addu $t5, $t5, $t4
    lw $t5, %lo(riders+0x2FC)($t5)
    nop
    andi $t6, $t5, 0x2000
    bne $t6, $zero, 1f
     nop
    sh $zero, 0x68($a3)
1:
    lh $t7, 0x68($a3)
    lui $a0, %hi(scene_draw_list_3)
    bne $t7, $zero, 2f
     addiu $a0, $a0, %lo(scene_draw_list_3)
    jal ObjectFree
     move $a0, $a3
    b 3f
     lw $ra, 0x14($sp)
2:
    lui $a1, %hi(BackModelDraw)
    addiu $a1, $a1, %lo(BackModelDraw)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80061D90 BackModelInit
# WHAT IT DOES: Sets the model up. Nothing is known to reach it.
# HOW: Turned half round, 16 units up and 32 behind, for 60 frames.
# Entry: the model. Exit: nothing.
.section .text.BackModelInit, "ax", @progbits
.globl BackModelInit
BackModelInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x3C
    move $a2, $a0
    sh $t6, 0x68($a0)
    sw $a2, 0x18($sp)
    addiu $a0, $a0, 0x44
    jal TurnY
     li $a1, 0x800
    lw $a0, 0x18($sp)
    lui $t7, 0x10                        # 0x00100000
    lui $t8, 0xFFE0                      # 0xFFE00000
    lui $a1, %hi(BackModelUpdate)
    addiu $a1, $a1, %lo(BackModelUpdate)
    sw $zero, 0x58($a0)
    sw $t7, 0x5C($a0)
    jal ObjectSetUpdate
     sw $t8, 0x60($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
