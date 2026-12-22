# Models that stand at fixed places of a course (trees, posts, houses): one
# object holds a whole list of them.

.set noreorder
.set noat
.set nomacro

# @routine 80066760 PlacedModelsDraw
# WHAT IT DOES: Draws the models of a list that can be seen.
# HOW: Walks the list up to model -1 and skips what is outside the view. The
#   segments of the things' files are set only before the first model drawn.
# Entry: the object. Exit: nothing.
.section .text.PlacedModelsDraw, "ax", @progbits
.globl PlacedModelsDraw
PlacedModelsDraw:
    addiu $sp, $sp, -0x40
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
    sw $a0, 0x40($sp)
    lhu $t7, 0x10($a0)
    lui $s4, %hi(placed_model_lists)
    sll $t8, $t7, 2
    addu $s4, $s4, $t8
    lw $s4, %lo(placed_model_lists)($s4)
    li $at, -0x1
    lh $t9, 0x0($s4)
    li $s7, 0x1
    beq $t9, $at, 4f
     move $s5, $zero
    lui $s6, %hi(loaded_blocks)
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    addiu $s6, $s6, %lo(loaded_blocks)
    lui $fp, 0xE700                      # 0xE7000000
1:
    jal ViewDrawsPoint
     addiu $a0, $s4, 0x4
    beq $v0, $zero, 3f
     nop
    beq $s7, $zero, 2f
     nop
    lw $s0, 0x0($s1)
    lui $t2, 0xBC00                      # 0xBC000806
    addiu $t0, $s0, 0x8
    sw $t0, 0x0($s1)
    sw $zero, 0x4($s0)
    sw $fp, 0x0($s0)
    lw $s2, 0x0($s1)
    ori $t2, $t2, 0x806
    addiu $t1, $s2, 0x8
    sw $t1, 0x0($s1)
    sw $t2, 0x0($s2)
    lh $a0, 0x14($s6)
    jal MemoryAddress
     move $s7, $zero
    sw $v0, 0x4($s2)
    lw $s3, 0x0($s1)
    lui $t4, 0xBC00                      # 0xBC000C06
    addiu $t3, $s3, 0x8
    sw $t3, 0x0($s1)
    ori $t4, $t4, 0xC06
    sw $t4, 0x0($s3)
    lh $a0, 0x16($s6)
    jal MemoryAddress
     nop
    sw $v0, 0x4($s3)
2:
    lw $s0, 0x0($s1)
    lui $t6, 0x102                       # 0x01020040
    addiu $t5, $s0, 0x8
    sw $t5, 0x0($s1)
    ori $t6, $t6, 0x40
    sw $t6, 0x0($s0)
    lw $t7, 0x40($sp)
    sll $t9, $s5, 6
    lw $t8, 0x18($t7)
    lui $t2, 0x600                       # 0x06000000
    addu $t0, $t8, $t9
    sw $t0, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $t5, %hi(thing_models)
    addiu $t1, $s0, 0x8
    sw $t1, 0x0($s1)
    sw $t2, 0x0($s0)
    lh $t3, 0x0($s4)
    nop
    sll $t4, $t3, 2
    addu $t5, $t5, $t4
    lw $t5, %lo(thing_models)($t5)
    nop
    sw $t5, 0x4($s0)
3:
    lh $t6, 0x14($s4)
    li $at, -0x1
    addiu $s4, $s4, 0x14
    bne $t6, $at, 1b
     addiu $s5, $s5, 0x1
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

# @routine 800668EC PlacedModelsUpdate
# WHAT IT DOES: Keeps the riders out of the models and has them drawn.
# HOW: Each model near a view pushes riders away with a radius of 0x1C0000
#   and a height of 0x480000.
# Entry: the object. Exit: nothing.
.section .text.PlacedModelsUpdate, "ax", @progbits
.globl PlacedModelsUpdate
PlacedModelsUpdate:
    addiu $sp, $sp, -0x30
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a0, 0x30($sp)
    lhu $t7, 0x10($a0)
    lui $s1, %hi(placed_model_lists)
    sll $t8, $t7, 2
    addu $s1, $s1, $t8
    lw $s1, %lo(placed_model_lists)($s1)
    li $s4, -0x1
    lh $t9, 0x0($s1)
    lui $s2, 0x1C                        # 0x001C0000
    beq $s4, $t9, 3f
     lui $s3, 0x48                        # 0x00480000
    addiu $s0, $s1, 0x4
1:
    jal ViewAnyNear
     move $a0, $s0
    beq $v0, $zero, 2f
     move $a0, $s0
    move $a1, $s2
    move $a2, $s3
    jal TouchPushRiders
     li $a3, 0x2
2:
    lh $t0, 0x14($s1)
    addiu $s1, $s1, 0x14
    bne $s4, $t0, 1b
     addiu $s0, $s1, 0x4
3:
    lui $a0, %hi(scene_draw_list_2)
    lui $a1, %hi(PlacedModelsDraw)
    lw $a2, 0x30($sp)
    addiu $a1, $a1, %lo(PlacedModelsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_2)
    lw $ra, 0x2C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800669A0 PlacedModelsInit
# WHAT IT DOES: Sets up a list of standing models.
# HOW: Counts the list, takes memory for one matrix each and works them out
#   once, for the models never move.
# Entry: the object; its arg is the number of the list. Exit: nothing.
.section .text.PlacedModelsInit, "ax", @progbits
.globl PlacedModelsInit
PlacedModelsInit:
    addiu $sp, $sp, -0x68
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lhu $t6, 0x10($a0)
    lui $v1, %hi(placed_model_lists)
    sll $t7, $t6, 2
    addu $v1, $v1, $t7
    lw $v1, %lo(placed_model_lists)($v1)
    li $v0, -0x1
    lh $t8, 0x0($v1)
    move $s4, $a0
    move $s3, $zero
    beq $v0, $t8, 2f
     move $s0, $v1
1:
    lh $t9, 0x14($s0)
    addiu $s3, $s3, 0x1
    bne $v0, $t9, 1b
     addiu $s0, $s0, 0x14
2:
    beq $s3, $zero, 5f
     move $s0, $v1
    sll $a0, $s3, 6
    jal MemoryTake
     sw $a0, 0x30($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x46($v1)
    lh $a0, 0x46($v1)
    jal MemoryAddress
     nop
    sw $v0, 0x18($s4)
    blez $s3, 4f
     move $s1, $zero
    addiu $s2, $sp, 0x38
3:
    lh $a1, 0x10($s0)
    jal TurnY
     move $a0, $s2
    lw $t0, 0x4($s0)
    sll $t4, $s1, 6
    sw $t0, 0x4C($sp)
    lw $t1, 0x8($s0)
    move $a0, $s2
    sw $t1, 0x50($sp)
    lw $t2, 0xC($s0)
    nop
    sw $t2, 0x54($sp)
    lw $t3, 0x18($s4)
    jal MatrixFromXform
     addu $a1, $t3, $t4
    addiu $s1, $s1, 0x1
    bne $s1, $s3, 3b
     addiu $s0, $s0, 0x14
4:
    lw $a0, 0x18($s4)
    lw $a1, 0x30($sp)
    jal osWritebackDCache
     nop
5:
    lui $a1, %hi(PlacedModelsUpdate)
    addiu $a1, $a1, %lo(PlacedModelsUpdate)
    jal ObjectSetUpdate
     move $a0, $s4
    lw $ra, 0x2C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x68
