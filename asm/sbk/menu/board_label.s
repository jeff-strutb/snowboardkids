# The label over the board menu for a single player.

.set noreorder
.set noat
.set nomacro

# @routine 80027408 BoardLabelDraw
# WHAT IT DOES: Draws the label.
# HOW: The shop's second part (shop_menu_choice is 1) has another one, on its own sheet.
# Entry: the label. Exit: nothing.
.section .text.BoardLabelDraw, "ax", @progbits
.globl BoardLabelDraw
BoardLabelDraw:
    lui $t6, %hi(shop_menu_choice)
    lbu $t6, %lo(shop_menu_choice)($t6)
    addiu $sp, $sp, -0x40
    li $at, 0x1
    sw $ra, 0x2C($sp)
    bne $t6, $at, 1f
     sw $a0, 0x40($sp)
    li $a3, 0x1
    b 2f
     li $v0, 0x27
1:
    move $a3, $zero
    li $v0, 0x21
2:
    sll $t7, $v0, 1
    lui $a0, %hi(loaded_blocks)
    addu $a0, $a0, $t7
    lh $a0, %lo(loaded_blocks)($a0)
    jal MemoryAddress
     sh $a3, 0x34($sp)
    lw $v1, 0x40($sp)
    li $t8, 0x20
    lh $a0, 0x18($v1)
    lh $a1, 0x1A($v1)
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $t8, 0x10($sp)
    lh $t0, 0x1C($v1)
    lhu $a3, 0x34($sp)
    sw $zero, 0x20($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     sw $t0, 0x1C($sp)
    lw $ra, 0x2C($sp)
    addiu $sp, $sp, 0x40
    jr $ra
     nop

# @routine 80027498 BoardLabelUpdate
# WHAT IT DOES: Fades the label in and moves it out to the right at the end.
# HOW: Steps by the first rider's menu_stage and the menu's flow.
# Entry: the label. Exit: nothing.
.section .text.BoardLabelUpdate, "ax", @progbits
.globl BoardLabelUpdate
BoardLabelUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x1E($a0)
    move $a2, $a0
    beq $v1, $zero, 1f
     move $v0, $v1
    li $at, 0x1
    beq $v1, $at, 3f
     lui $t1, %hi(riders+0x8)
    li $at, 0x2
    beq $v0, $at, 5f
     nop
    b 7f
     li $at, 0x2
1:
    lh $t6, 0x1C($a2)
    li $t9, 0x100
    addiu $t7, $t6, 0x26
    sh $t7, 0x1C($a2)
    lh $t8, 0x1C($a2)
    li $t0, 0x1
    slti $at, $t8, 0x100
    bne $at, $zero, 2f
     nop
    sh $t9, 0x1C($a2)
    sb $t0, 0x1E($a2)
2:
    lbu $v1, 0x1E($a2)
    b 7f
     li $at, 0x2
3:
    lbu $t1, %lo(riders+0x8)($t1)
    li $at, 0x3
    beq $t1, $at, 4f
     lui $t2, %hi(current_task)
    lw $t2, %lo(current_task)($t2)
    li $at, 0x9
    lw $t3, 0x20($t2)
    nop
    bne $t3, $at, 6f
4:
     li $t4, 0x2
    sb $t4, 0x1E($a2)
    b 6f
     andi $v1, $t4, 0xFF
5:
    lh $t5, 0x18($a2)
    lbu $v1, 0x1E($a2)
    addiu $t6, $t5, 0x20
    sh $t6, 0x18($a2)
6:
    li $at, 0x2
7:
    bne $v1, $at, 8f
     lui $a0, %hi(front_draw_list)
    lh $t7, 0x18($a2)
    nop
    slti $at, $t7, 0x94
    bne $at, $zero, 8f
     nop
    jal ObjectFree
     move $a0, $a2
    jal BoardMenuPartEnded
     li $a0, 0x7
    b 9f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(BoardLabelDraw)
    addiu $a1, $a1, %lo(BoardLabelDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800275A4 BoardLabelInit
# WHAT IT DOES: Starts the label, clear.
# HOW: Sets its place and state and hands it to BoardLabelUpdate.
# Entry: the object. Exit: nothing.
.section .text.BoardLabelInit, "ax", @progbits
.globl BoardLabelInit
BoardLabelInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x5C
    lui $a1, %hi(BoardLabelUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(BoardLabelUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
