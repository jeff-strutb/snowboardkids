# The four pictures in the corners around the guide's text page.

.set noreorder
.set noat
.set nomacro

# @routine 800523B8 CornerMarksDraw
# WHAT IT DOES: Draws the four corners.
# HOW: Images 6 to 9.
# Entry: the object, not used. Exit: nothing.
.section .text.CornerMarksDraw, "ax", @progbits
.globl CornerMarksDraw
CornerMarksDraw:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    lui $a0, %hi(loaded_blocks+0xC)
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0xC)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x84
    li $a1, -0x64
    move $a2, $v0
    jal SpriteDrawDark
     li $a3, 0x6
    lui $a0, %hi(loaded_blocks+0xC)
    lh $a0, %lo(loaded_blocks+0xC)($a0)
    jal MemoryAddress
     nop
    li $a0, 0x74
    li $a1, -0x64
    move $a2, $v0
    jal SpriteDrawDark
     li $a3, 0x7
    lui $a0, %hi(loaded_blocks+0xC)
    lh $a0, %lo(loaded_blocks+0xC)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x84
    li $a1, 0x4
    move $a2, $v0
    jal SpriteDrawDark
     li $a3, 0x8
    lui $a0, %hi(loaded_blocks+0xC)
    lh $a0, %lo(loaded_blocks+0xC)($a0)
    jal MemoryAddress
     nop
    li $a0, 0x74
    li $a1, 0x4
    move $a2, $v0
    jal SpriteDrawDark
     li $a3, 0x9
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80052464 CornerMarksUpdate
# WHAT IT DOES: Keeps the corners until the page is closed.
# HOW: Then frees itself.
# Entry: the object. Exit: nothing.
.section .text.CornerMarksUpdate, "ax", @progbits
.globl CornerMarksUpdate
CornerMarksUpdate:
    lui $t6, %hi(menu_answer)
    lbu $t6, %lo(menu_answer)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a2, $a0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(CornerMarksDraw)
    addiu $a1, $a1, %lo(CornerMarksDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    b 2f
     lw $ra, 0x14($sp)
1:
    jal ObjectFree
     move $a0, $a2
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800524B0 CornerMarksInit
# WHAT IT DOES: Starts the corners.
# HOW: They run from the next frame on.
# Entry: the object. Exit: nothing.
.section .text.CornerMarksInit, "ax", @progbits
.globl CornerMarksInit
CornerMarksInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(CornerMarksUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CornerMarksUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
