# A menu of three lines, the chosen one lit and framed.

.set noreorder
.set noat
.set nomacro

# @routine 80052034 ThreeChoiceDraw
# WHAT IT DOES: Draws the three lines.
# HOW: The chosen one has its own colours and a frame; once it is taken it
#   flickers, dim every other frame.
# Entry: the menu, not used. Exit: nothing.
.section .text.ThreeChoiceDraw, "ax", @progbits
.globl ThreeChoiceDraw
ThreeChoiceDraw:
    lui $t6, %hi(scene_signal)
    lw $t6, %lo(scene_signal)($t6)
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    bne $t6, $zero, 3f
     sw $a0, 0x20($sp)
    lui $t7, %hi(menu_answer)
    lbu $t7, %lo(menu_answer)($t7)
    lui $t8, %hi(frame_counter)
    beq $t7, $zero, 1f
     lui $a0, %hi(loaded_blocks+0x50)
    lh $t8, %lo(frame_counter)($t8)
    nop
    andi $t9, $t8, 0x1
    beq $t9, $zero, 2f
     nop
1:
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, -0x20
    move $a2, $v0
    jal SpriteDraw
     move $a3, $zero
    lui $a0, %hi(loaded_blocks+0x50)
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, -0x20
    move $a2, $v0
    jal SpriteDrawGlowing
     li $a3, 0x3
    b 4f
     nop
2:
    lui $a0, %hi(loaded_blocks+0x50)
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $t0, 0x1
    sw $t0, 0x10($sp)
    li $a0, -0x30
    li $a1, -0x20
    move $a2, $v0
    jal SpriteDrawRecoloured
     move $a3, $zero
    lui $a0, %hi(loaded_blocks+0x50)
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, -0x20
    move $a2, $v0
    jal SpriteDrawGlowing
     li $a3, 0x3
    b 4f
     nop
3:
    lui $a0, %hi(loaded_blocks+0x50)
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $t1, 0x1
    sw $t1, 0x10($sp)
    li $a0, -0x30
    li $a1, -0x20
    move $a2, $v0
    jal SpriteDrawRecoloured
     move $a3, $zero
4:
    lui $t2, %hi(scene_signal)
    lw $t2, %lo(scene_signal)($t2)
    li $at, 0x1
    bne $t2, $at, 7f
     lui $a0, %hi(loaded_blocks+0x50)
    lui $t3, %hi(menu_answer)
    lbu $t3, %lo(menu_answer)($t3)
    lui $t4, %hi(frame_counter)
    beq $t3, $zero, 5f
     lui $a0, %hi(loaded_blocks+0x50)
    lh $t4, %lo(frame_counter)($t4)
    nop
    andi $t5, $t4, 0x1
    beq $t5, $zero, 6f
     nop
5:
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, -0x8
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x1
    lui $a0, %hi(loaded_blocks+0x50)
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, -0x8
    move $a2, $v0
    jal SpriteDrawGlowing
     li $a3, 0x3
    b 8f
     nop
6:
    lui $a0, %hi(loaded_blocks+0x50)
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $t6, 0x1
    sw $t6, 0x10($sp)
    li $a0, -0x30
    li $a1, -0x8
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x1
    lui $a0, %hi(loaded_blocks+0x50)
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, -0x8
    move $a2, $v0
    jal SpriteDrawGlowing
     li $a3, 0x3
    b 8f
     nop
7:
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $t7, 0x1
    sw $t7, 0x10($sp)
    li $a0, -0x30
    li $a1, -0x8
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x1
8:
    lui $t8, %hi(scene_signal)
    lw $t8, %lo(scene_signal)($t8)
    li $at, 0x2
    bne $t8, $at, 11f
     lui $a0, %hi(loaded_blocks+0x50)
    lui $t9, %hi(menu_answer)
    lbu $t9, %lo(menu_answer)($t9)
    lui $t0, %hi(frame_counter)
    beq $t9, $zero, 9f
     lui $a0, %hi(loaded_blocks+0x50)
    lh $t0, %lo(frame_counter)($t0)
    nop
    andi $t1, $t0, 0x1
    beq $t1, $zero, 10f
     nop
9:
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, 0x10
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x2
    lui $a0, %hi(loaded_blocks+0x50)
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, 0x10
    move $a2, $v0
    jal SpriteDrawGlowing
     li $a3, 0x3
    b 12f
     lw $ra, 0x1C($sp)
10:
    lui $a0, %hi(loaded_blocks+0x50)
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $t2, 0x1
    sw $t2, 0x10($sp)
    li $a0, -0x30
    li $a1, 0x10
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x2
    lui $a0, %hi(loaded_blocks+0x50)
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, 0x10
    move $a2, $v0
    jal SpriteDrawGlowing
     li $a3, 0x3
    b 12f
     lw $ra, 0x1C($sp)
11:
    lh $a0, %lo(loaded_blocks+0x50)($a0)
    jal MemoryAddress
     nop
    li $t3, 0x1
    sw $t3, 0x10($sp)
    li $a0, -0x30
    li $a1, 0x10
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x2
    lw $ra, 0x1C($sp)
12:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80052364 ThreeChoiceUpdate
# WHAT IT DOES: Runs the menu's picture.
# HOW: Only asks to be drawn; the choosing is done elsewhere.
# Entry: the menu. Exit: nothing.
.section .text.ThreeChoiceUpdate, "ax", @progbits
.globl ThreeChoiceUpdate
ThreeChoiceUpdate:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(ThreeChoiceDraw)
    addiu $a1, $a1, %lo(ThreeChoiceDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80052394 ThreeChoiceInit
# WHAT IT DOES: Starts the menu's picture.
# HOW: It runs from the next frame on.
# Entry: the menu. Exit: nothing.
.section .text.ThreeChoiceInit, "ax", @progbits
.globl ThreeChoiceInit
ThreeChoiceInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(ThreeChoiceUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ThreeChoiceUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
