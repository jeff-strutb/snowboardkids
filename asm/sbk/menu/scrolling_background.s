# The tiled picture that slides past behind the menus.

.set noreorder
.set noat
.set nomacro

# @routine 80017078 MenuBackgroundDraw
# WHAT IT DOES: Draws the background.
# HOW: Tiles of 16 colours; it starts over at its own last column and row.
# Entry: the object. Exit: nothing.
.section .text.MenuBackgroundDraw, "ax", @progbits
.globl MenuBackgroundDraw
MenuBackgroundDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    move $t6, $a0
    lh $a2, 0x18($t6)
    lh $a3, 0x1A($t6)
    addiu $a0, $a0, 0x1C
    jal TileMapDraw
     move $a1, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800170AC MenuBackgroundUpdate
# WHAT IT DOES: Slides the background one pixel right and one up.
# HOW: The place goes left and down on a map of 768 by 512 pixels.
# Entry: the object. Exit: nothing.
.section .text.MenuBackgroundUpdate, "ax", @progbits
.globl MenuBackgroundUpdate
MenuBackgroundUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x1C($a0)
    move $a2, $a0
    addiu $t7, $t6, -0x1
    sh $t7, 0x1C($a0)
    lh $t8, 0x1C($a0)
    addiu $v0, $a2, 0x1C
    bgez $t8, 1f
     lui $a1, %hi(MenuBackgroundDraw)
    li $t9, 0x2FF
    sh $t9, 0x1C($a0)
1:
    lh $t0, 0x2($v0)
    lui $a0, %hi(back_draw_list)
    addiu $t1, $t0, 0x1
    andi $t2, $t1, 0x1FF
    sh $t2, 0x2($v0)
    addiu $a0, $a0, %lo(back_draw_list)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(MenuBackgroundDraw)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001710C MenuBackgroundInit
# WHAT IT DOES: Sets the background up from the file in slot 0x26.
# HOW: Goes on with MenuBackgroundUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.MenuBackgroundInit, "ax", @progbits
.globl MenuBackgroundInit
MenuBackgroundInit:
    move $a2, $a0
    addiu $sp, $sp, -0x18
    lui $a0, %hi(background_block)
    sw $ra, 0x14($sp)
    lh $a0, %lo(background_block)($a0)
    jal MemoryAddress
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    move $a1, $v0
    jal TileMapOpen
     addiu $a0, $a2, 0x1C
    lw $a0, 0x18($sp)
    lui $a1, %hi(MenuBackgroundUpdate)
    lh $t6, 0x24($a0)
    lh $t7, 0x26($a0)
    addiu $a1, $a1, %lo(MenuBackgroundUpdate)
    sh $t6, 0x18($a0)
    jal ObjectSetUpdate
     sh $t7, 0x1A($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80017168 TileMapOpen
# WHAT IT DOES: Makes a tile map ready to draw from its file.
# HOW: The sizes are copied, the three places in the file become pointers,
#   and the window is a little under the whole screen.
# Entry: the map to fill in, the file. Exit: nothing.
.section .text.TileMapOpen, "ax", @progbits
.globl TileMapOpen
TileMapOpen:
    sh $zero, 0x0($a0)
    sh $zero, 0x2($a0)
    lhu $t6, 0x0($a1)
    li $t0, -0x90
    sh $t6, 0x8($a0)
    lhu $t7, 0x2($a1)
    li $t1, -0x68
    sh $t7, 0xA($a0)
    lhu $t8, 0x4($a1)
    li $t2, 0x120
    sh $t8, 0x4($a0)
    lhu $t9, 0x6($a1)
    li $t3, 0xD0
    sh $t0, 0xC($a0)
    sh $t1, 0xE($a0)
    sh $t2, 0x10($a0)
    sh $t3, 0x12($a0)
    sh $t9, 0x6($a0)
    lhu $t4, 0xA($a1)
    addiu $t8, $a1, 0x10
    addu $t5, $t4, $a1
    sw $t5, 0x18($a0)
    lhu $t6, 0xE($a1)
    sw $t8, 0x1C($a0)
    addu $t7, $t6, $a1
    sw $t7, 0x14($a0)
    lhu $t9, 0xC($a1)
    li $t1, -0x1
    addu $t0, $t9, $a1
    sw $t0, 0x20($a0)
    jr $ra
     sh $t1, 0x24($a0)

# @routine 800171E8 MenuBackgroundNothing
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Returns.
# Entry: a number it does not use. Exit: nothing.
.section .text.MenuBackgroundNothing, "ax", @progbits
.globl MenuBackgroundNothing
MenuBackgroundNothing:
    jr $ra
     sw $a0, 0x0($sp)
