# The two models behind the title and the menus.

.set noreorder
.set noat
.set nomacro

# @routine 80055410 MenuSceneryDrawNear
# WHAT IT DOES: Draws the nearer model, turned, in the first view only.
# HOW: Segment 2 is set to the file with the shapes, 3 to the images.
# Entry: the scenery. Exit: nothing.
.section .text.MenuSceneryDrawNear, "ax", @progbits
.globl MenuSceneryDrawNear
MenuSceneryDrawNear:
    lui $t6, %hi(view_number)
    lbu $t6, %lo(view_number)($t6)
    addiu $sp, $sp, -0x58
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a2, $a0
    lh $a1, 0x18($a2)
    jal TurnY
     addiu $a0, $sp, 0x34
    sw $zero, 0x48($sp)
    sw $zero, 0x4C($sp)
    sw $zero, 0x50($sp)
    jal MatrixMake
     addiu $a0, $sp, 0x34
    beq $v0, $zero, 1f
     sw $v0, 0x30($sp)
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
    lui $a0, %hi(loaded_blocks+0x10)
    sw $t0, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     sw $v1, 0x28($sp)
    lw $a2, 0x28($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t2, 0xBC00                      # 0xBC000C06
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    ori $t2, $t2, 0xC06
    lui $a0, %hi(loaded_blocks+0x12)
    sw $t2, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x12)($a0)
    jal MemoryAddress
     sw $v1, 0x24($sp)
    lw $a3, 0x24($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a3)
    lw $v1, 0x0($a1)
    lui $t4, 0x102                       # 0x01020040
    addiu $t3, $v1, 0x8
    sw $t3, 0x0($a1)
    ori $t4, $t4, 0x40
    sw $t4, 0x0($v1)
    lw $t5, 0x30($sp)
    lui $t8, 0x200                       # 0x02000000
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a1)
    addiu $t8, $t8, 0xE48
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    lui $t7, 0x600                       # 0x06000000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x58
    jr $ra
     nop

# @routine 80055530 MenuSceneryDrawBack
# WHAT IT DOES: Draws the model behind, in the first view only.
# HOW: Segment 2 is set to the file with the shapes, 3 to the images.
# Entry: the scenery, not used. Exit: nothing.
.section .text.MenuSceneryDrawBack, "ax", @progbits
.globl MenuSceneryDrawBack
MenuSceneryDrawBack:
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
    lui $a0, %hi(loaded_blocks+0x10)
    sw $t0, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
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
    lui $a0, %hi(loaded_blocks+0x12)
    sw $t2, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x12)($a0)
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
    addiu $t8, $t8, 0xE70
    lui $t7, 0x600                       # 0x06000000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8005562C MenuSceneryUpdate
# WHAT IT DOES: Runs the scenery. It does not move.
# HOW: Asks for both models to be drawn, each on its layer.
# Entry: the scenery. Exit: nothing.
.section .text.MenuSceneryUpdate, "ax", @progbits
.globl MenuSceneryUpdate
MenuSceneryUpdate:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(background_draw_list)
    lui $a1, %hi(MenuSceneryDrawBack)
    addiu $a1, $a1, %lo(MenuSceneryDrawBack)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(background_draw_list)
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(MenuSceneryDrawNear)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(MenuSceneryDrawNear)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_1)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80055678 MenuSceneryInit
# WHAT IT DOES: Starts the scenery.
# HOW: The nearer model is turned by about a fifth of a full turn.
# Entry: the scenery. Exit: nothing.
.section .text.MenuSceneryInit, "ax", @progbits
.globl MenuSceneryInit
MenuSceneryInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x360
    lui $a1, %hi(MenuSceneryUpdate)
    sh $t6, 0x18($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(MenuSceneryUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
