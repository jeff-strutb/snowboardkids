# The window the board menu's text stands in, for a single player.

.set noreorder
.set noat
.set nomacro

# @routine 80025FA8 BoardBannerDraw
# WHAT IT DOES: Draws the text's window from four pieces.
# HOW: Two by two, 0x40 dots apart.
# Entry: the window. Exit: nothing.
.section .text.BoardBannerDraw, "ax", @progbits
.globl BoardBannerDraw
BoardBannerDraw:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    move $s0, $a0
    lui $a0, %hi(loaded_blocks+0x4A)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(loaded_blocks+0x4A)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x3
    lui $a0, %hi(loaded_blocks+0x4A)
    lh $a0, %lo(loaded_blocks+0x4A)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x40
    sll $t8, $a0, 16
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x4
    lui $a0, %hi(loaded_blocks+0x4A)
    lh $a0, %lo(loaded_blocks+0x4A)($a0)
    jal MemoryAddress
     nop
    lh $a1, 0x1A($s0)
    lh $a0, 0x18($s0)
    addiu $a1, $a1, 0x40
    sll $t2, $a1, 16
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a1, $t2, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x5
    lui $a0, %hi(loaded_blocks+0x4A)
    lh $a0, %lo(loaded_blocks+0x4A)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x40
    addiu $a1, $a1, 0x40
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x6
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800260E8 BoardBannerUpdate
# WHAT IT DOES: Moves the text's window in and out, and makes the text, the
#   frame on the list, the label and the marks once it stands.
# HOW: The menu's flow sends it out and calls it back; its own steps 2, 4 and 5
#   answer the flow. In the shop's board part one more object is made.
# Entry: the window. Exit: nothing; the flow's step is moved on.
# @table 800E0E58 BoardBannerUpdate_table
.section .text.BoardBannerUpdate, "ax", @progbits
.globl BoardBannerUpdate
BoardBannerUpdate:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x20($t6)
    li $at, 0x1
    bne $v0, $at, 1f
     move $a3, $a0
    li $t7, 0x2
    sb $t7, 0x1C($a0)
    lw $t8, 0x0($v1)
    nop
    lw $v0, 0x20($t8)
    nop
1:
    li $t0, 0x3
    bne $t0, $v0, 2f
     nop
    lbu $t9, 0x1C($a3)
    li $t1, 0x5
    slti $at, $t9, 0x5
    beq $at, $zero, 2f
     nop
    sb $t1, 0x1C($a3)
2:
    lbu $v0, 0x1C($a3)
    nop
    sltiu $at, $v0, 0x8
    beq $at, $zero, 14f
     sll $t2, $v0, 2
    lui $at, %hi(BoardBannerUpdate_table)
    addu $at, $at, $t2
    lw $t2, %lo(BoardBannerUpdate_table)($at)
    nop
    jr $t2
     nop
3:
    lh $t3, 0x18($a3)
    nop
    addiu $t4, $t3, 0x20
    sh $t4, 0x18($a3)
    lh $t5, 0x18($a3)
    nop
    slti $at, $t5, -0x88
    bne $at, $zero, 4f
     li $t6, -0x88
    li $t7, 0x1
    sh $t6, 0x18($a3)
    sb $t7, 0x1C($a3)
    lui $a0, %hi(BoardCursorInit)
    addiu $a0, $a0, %lo(BoardCursorInit)
    sw $a3, 0x18($sp)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $at, %hi(menu_object_a)
    lui $a0, %hi(BoardLabelInit)
    sw $v0, %lo(menu_object_a)($at)
    addiu $a0, $a0, %lo(BoardLabelInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $a0, %hi(BoardTextInit)
    addiu $a0, $a0, %lo(BoardTextInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x61
    lui $a0, %hi(BoardStatsInit)
    addiu $a0, $a0, %lo(BoardStatsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $t8, %hi(menu_mode)
    lbu $t8, %lo(menu_mode)($t8)
    lw $a3, 0x18($sp)
    li $at, 0x3
    bne $t8, $at, 4f
     lui $t9, %hi(shop_menu_choice)
    lbu $t9, %lo(shop_menu_choice)($t9)
    lui $a0, %hi(ShopBoardsMoneyInit)
    bne $t9, $zero, 4f
     addiu $a0, $a0, %lo(ShopBoardsMoneyInit)
    move $a1, $zero
    li $a2, 0x63
    jal ObjectMake
     sw $a3, 0x18($sp)
    lw $a3, 0x18($sp)
    nop
4:
    lbu $v0, 0x1C($a3)
    b 14f
     li $t0, 0x3
5:
    lui $t1, %hi(riders+0x8)
    lbu $t1, %lo(riders+0x8)($t1)
    li $t2, 0x2
    bne $t0, $t1, 14f
     nop
    sb $t2, 0x1C($a3)
    b 14f
     andi $v0, $t2, 0xFF
6:
    lh $t3, 0x18($a3)
    nop
    addiu $t4, $t3, -0x20
    sh $t4, 0x18($a3)
    lh $t5, 0x18($a3)
    nop
    slti $at, $t5, -0x10D
    beq $at, $zero, 8f
     nop
    lw $t6, 0x0($v1)
    li $t8, 0x4
    lw $t7, 0x20($t6)
    li $t9, 0x2
    beq $t7, $zero, 7f
     li $t2, 0x3
    sb $t8, 0x1C($a3)
    lw $t1, 0x0($v1)
    b 8f
     sw $t9, 0x20($t1)
    li $t2, 0x3
7:
    sb $t2, 0x1C($a3)
8:
    lbu $v0, 0x1C($a3)
    b 14f
     nop
9:
    lw $t3, 0x0($v1)
    li $at, 0x9
    lw $t4, 0x20($t3)
    li $t5, 0x3
    bne $t4, $at, 14f
     nop
    sb $t5, 0x1C($a3)
    b 14f
     andi $v0, $t5, 0xFF
10:
    lh $t6, 0x18($a3)
    li $t9, -0x88
    addiu $t7, $t6, 0x20
    sh $t7, 0x18($a3)
    lh $t8, 0x18($a3)
    li $t1, 0x6
    slti $at, $t8, -0x88
    bne $at, $zero, 11f
     nop
    sh $t9, 0x18($a3)
    sb $t1, 0x1C($a3)
11:
    lbu $v0, 0x1C($a3)
    b 14f
     nop
12:
    lw $t3, 0x0($v1)
    li $t2, 0x4
    li $t4, 0x7
    sw $t2, 0x20($t3)
    sb $t4, 0x1C($a3)
    b 14f
     andi $v0, $t4, 0xFF
13:
    lw $t6, 0x0($v1)
    li $t5, 0x5
    li $t7, 0x1
    sw $t5, 0x20($t6)
    sb $t7, 0x1C($a3)
    andi $v0, $t7, 0xFF
14:
    bne $t0, $v0, 15f
     nop
    jal ObjectFree
     move $a0, $a3
    jal BoardMenuPartEnded
     li $a0, 0x4
    b 16f
     lw $ra, 0x14($sp)
15:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(BoardBannerDraw)
    addiu $a1, $a1, %lo(BoardBannerDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
16:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.BoardBannerUpdate_table, "a", @progbits
BoardBannerUpdate_table:
    .word 3b
    .word 5b
    .word 6b
    .word 14b
    .word 9b
    .word 10b
    .word 12b
    .word 13b

# @routine 800263A4 BoardBannerInit
# WHAT IT DOES: Starts the text's window, out at the left.
# HOW: Sets its place; its state is 0 already.
# Entry: the object. Exit: nothing.
.section .text.BoardBannerInit, "ax", @progbits
.globl BoardBannerInit
BoardBannerInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x108
    li $t7, 0x8
    lui $a1, %hi(BoardBannerUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(BoardBannerUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
