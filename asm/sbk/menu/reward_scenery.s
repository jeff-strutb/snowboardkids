# The models around the riders in the reward scene: the stand with the cup and
# the pass, and what is behind.

.set noreorder
.set noat
.set nomacro

# @routine 80053B28 RewardSceneryDrawStand
# WHAT IT DOES: Draws the stand, copper, silver or gold, in the first view only.
# HOW: Segment 2 is set to the file with the shapes, 3 to the images.
# Entry: the object, arg which model. Exit: nothing.
.section .text.RewardSceneryDrawStand, "ax", @progbits
.globl RewardSceneryDrawStand
RewardSceneryDrawStand:
    lui $t6, %hi(view_number)
    lbu $t6, %lo(view_number)($t6)
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    bne $t6, $zero, 3f
     move $a3, $a0
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t1, 0xBC00                      # 0xBC000806
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    ori $t1, $t1, 0x806
    lui $a0, %hi(loaded_blocks+0x10)
    sw $t1, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    sw $a3, 0x28($sp)
    jal MemoryAddress
     sw $v1, 0x1C($sp)
    lw $a2, 0x1C($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t3, 0xBC00                      # 0xBC000C06
    addiu $t2, $v1, 0x8
    sw $t2, 0x0($a1)
    ori $t3, $t3, 0xC06
    lui $a0, %hi(loaded_blocks+0x12)
    sw $t3, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x12)($a0)
    jal MemoryAddress
     sw $v1, 0x18($sp)
    lw $t0, 0x18($sp)
    lw $a3, 0x28($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($t0)
    lw $v1, 0x0($a1)
    lui $t5, 0x102                       # 0x01020040
    addiu $t4, $v1, 0x8
    sw $t4, 0x0($a1)
    lui $t6, %hi(mtx_identity)
    addiu $t6, $t6, %lo(mtx_identity)
    ori $t5, $t5, 0x40
    sw $t5, 0x0($v1)
    sw $t6, 0x4($v1)
    lhu $a2, 0x10($a3)
    lui $a0, 0x600                       # 0x06000000
    bne $a2, $zero, 1f
     li $at, 0x1
    lw $v1, 0x0($a1)
    lui $t8, 0x200                       # 0x02000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    addiu $t8, $t8, 0x0
    sw $t8, 0x4($v1)
    sw $a0, 0x0($v1)
    lhu $a2, 0x10($a3)
    nop
1:
    bne $a2, $at, 2f
     lui $a0, 0x600                       # 0x06000000
    lw $v1, 0x0($a1)
    lui $t1, 0x200                       # 0x02000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    addiu $t1, $t1, 0x6C8
    sw $t1, 0x4($v1)
    sw $a0, 0x0($v1)
    lhu $a2, 0x10($a3)
    nop
2:
    li $at, 0x2
    bne $a2, $at, 3f
     lui $t3, 0x200                       # 0x02000000
    lw $v1, 0x0($a1)
    addiu $t3, $t3, 0xD78
    addiu $t2, $v1, 0x8
    sw $t2, 0x0($a1)
    sw $t3, 0x4($v1)
    sw $a0, 0x0($v1)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80053C90 RewardSceneryDrawBack
# WHAT IT DOES: Draws the background, in the first view only.
# HOW: Segment 2 is set to the file with the shapes, 3 to the images.
# Entry: the object, not used. Exit: nothing.
.section .text.RewardSceneryDrawBack, "ax", @progbits
.globl RewardSceneryDrawBack
RewardSceneryDrawBack:
    lui $t6, %hi(view_number)
    lbu $t6, %lo(view_number)($t6)
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     sw $a0, 0x28($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t0, 0xBC00                      # 0xBC000806
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    ori $t0, $t0, 0x806
    lui $a0, %hi(loaded_blocks+0x1C)
    sw $t0, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x1C)($a0)
    jal MemoryAddress
     sw $v1, 0x20($sp)
    lw $a2, 0x20($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t2, 0xBC00                      # 0xBC000C06
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    ori $t2, $t2, 0xC06
    lui $a0, %hi(loaded_blocks+0x24)
    sw $t2, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x24)($a0)
    jal MemoryAddress
     sw $v1, 0x1C($sp)
    lw $a3, 0x1C($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a3)
    lw $v1, 0x0($a1)
    lui $t4, 0x102                       # 0x01020040
    addiu $t3, $v1, 0x8
    sw $t3, 0x0($a1)
    lui $t5, %hi(mtx_identity)
    addiu $t5, $t5, %lo(mtx_identity)
    ori $t4, $t4, 0x40
    sw $t4, 0x0($v1)
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0x200                       # 0x02000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    addiu $t8, $t8, 0x58A8
    lui $t7, 0x600                       # 0x06000000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80053D8C RewardSceneryUpdate
# WHAT IT DOES: Runs the scenery.
# HOW: Asks for the background and the stand to be drawn, each on its layer.
# Entry: the object. Exit: nothing.
.section .text.RewardSceneryUpdate, "ax", @progbits
.globl RewardSceneryUpdate
RewardSceneryUpdate:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(background_draw_list)
    lui $a1, %hi(RewardSceneryDrawBack)
    addiu $a1, $a1, %lo(RewardSceneryDrawBack)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(background_draw_list)
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(RewardSceneryDrawStand)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(RewardSceneryDrawStand)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_1)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80053DD8 RewardSceneryInit
# WHAT IT DOES: Starts the scenery.
# HOW: It runs from the next frame on.
# Entry: the object. Exit: nothing.
.section .text.RewardSceneryInit, "ax", @progbits
.globl RewardSceneryInit
RewardSceneryInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(RewardSceneryUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(RewardSceneryUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
