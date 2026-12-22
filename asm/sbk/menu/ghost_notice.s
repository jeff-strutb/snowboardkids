# The notice that a race could not be kept as a ghost.

.set noreorder
.set noat
.set nomacro

# @routine 800524D4 GhostNoticeDraw
# WHAT IT DOES: Writes the notice.
# HOW: In narrow letters.
# Entry: the object, not used. Exit: nothing.
.section .text.GhostNoticeDraw, "ax", @progbits
.globl GhostNoticeDraw
GhostNoticeDraw:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $a0, 0x28($sp)
    lui $a2, %hi(ghost_notice_text)
    li $t6, 0x100
    li $t7, 0x5
    li $t8, 0x28
    sw $t8, 0x18($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    addiu $a2, $a2, %lo(ghost_notice_text)
    li $a0, -0x78
    li $a1, -0x58
    jal TextDrawAlphabetColour
     li $a3, 0x1
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80052520 GhostNoticeUpdate
# WHAT IT DOES: Keeps the notice on the screen.
# HOW: Asks to be drawn each frame.
# Entry: the object. Exit: nothing.
.section .text.GhostNoticeUpdate, "ax", @progbits
.globl GhostNoticeUpdate
GhostNoticeUpdate:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(GhostNoticeDraw)
    addiu $a1, $a1, %lo(GhostNoticeDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
