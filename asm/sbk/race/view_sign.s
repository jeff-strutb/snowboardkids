# A sign in the middle of one player's part of the screen.

.set noreorder
.set noat
.set nomacro

# @routine 8006A7BC ViewSignDraw
# WHAT IT DOES: Draws the sign, picture 0x41, in its own view only.
# HOW: Every view asks; the others draw nothing.
# Entry: the object; its arg is the number of the view. Exit: nothing.
.section .text.ViewSignDraw, "ax", @progbits
.globl ViewSignDraw
ViewSignDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $t7, %hi(view_number)
    lbu $t7, %lo(view_number)($t7)
    lhu $t6, 0x10($a0)
    lui $a0, %hi(loaded_blocks+0x38)
    bne $t6, $t7, 1f
     lw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, -0xC
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x41
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006A80C ViewSignUpdate
# WHAT IT DOES: Shows the sign until bit 3 of the race's flags is set.
# HOW: Then the object is removed.
# Entry: the object. Exit: nothing.
.section .text.ViewSignUpdate, "ax", @progbits
.globl ViewSignUpdate
ViewSignUpdate:
    lui $t6, %hi(scene_signal)
    lw $t6, %lo(scene_signal)($t6)
    addiu $sp, $sp, -0x18
    andi $t7, $t6, 0x8
    sw $ra, 0x14($sp)
    beq $t7, $zero, 1f
     move $a2, $a0
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(ViewSignDraw)
    addiu $a1, $a1, %lo(ViewSignDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006A85C ViewSignInit
# WHAT IT DOES: Sets up the sign, with sound 0x52.
# HOW: Plays the sound once and changes the update.
# Entry: the object. Exit: nothing.
.section .text.ViewSignInit, "ax", @progbits
.globl ViewSignInit
ViewSignInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    li $a0, 0x52
    jal SoundPlay
     li $a1, 0x5A
    lw $a0, 0x18($sp)
    lui $a1, %hi(ViewSignUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ViewSignUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
