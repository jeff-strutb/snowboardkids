# The shop: the rider who stands in its menu, and buying a board: its price,
# how the money goes, and "IS THIS OK?".

.set noreorder
.set noat
.set nomacro

# @routine 8002E5A4 ShopMenuRiderDraw
# WHAT IT DOES: Draws the rider's picture in the shop menu.
# HOW: Tile after tile at the places of a list; the end mark is x -1.
# Entry: o, the object. Exit: nothing.
.section .text.ShopMenuRiderDraw, "ax", @progbits
.globl ShopMenuRiderDraw
ShopMenuRiderDraw:
    addiu $sp, $sp, -0x40
    sw $ra, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lhu $t6, 0x1E($a0)
    lui $s3, %hi(shop_rider_tile_places)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addu $t7, $t7, $t6
    addiu $s3, $s3, %lo(shop_rider_tile_places)
    sll $t7, $t7, 2
    addu $t8, $s3, $t7
    lh $t9, 0x0($t8)
    li $s5, -0x1
    move $s0, $a0
    move $s4, $a0
    beq $s5, $t9, 2f
     move $s2, $zero
    lui $s6, %hi(loaded_blocks)
    addiu $s6, $s6, %lo(loaded_blocks)
    move $s1, $zero
1:
    lh $a0, 0x4E($s6)
    jal MemoryAddress
     nop
    lhu $t0, 0x1E($s0)
    lh $t4, 0x18($s0)
    sll $t1, $t0, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    addu $t1, $t1, $t0
    sll $t1, $t1, 2
    addu $t2, $s3, $t1
    addu $v1, $t2, $s1
    lh $t3, 0x0($v1)
    lhu $t1, 0x20($s0)
    lh $t8, 0x1A($s0)
    lh $t7, 0x2($v1)
    sw $zero, 0x10($sp)
    addu $a0, $t3, $t4
    lh $t3, 0x22($s0)
    addu $a3, $t1, $s2
    addu $a1, $t7, $t8
    sll $t9, $a1, 16
    andi $t2, $a3, 0xFFFF
    sll $t5, $a0, 16
    sra $a0, $t5, 16
    move $a3, $t2
    sra $a1, $t9, 16
    move $a2, $v0
    jal SheetSpriteDrawFull
     sw $t3, 0x14($sp)
    lhu $t4, 0x1E($s4)
    addiu $s1, $s1, 0x4
    sll $t5, $t4, 2
    subu $t5, $t5, $t4
    sll $t5, $t5, 2
    addu $t5, $t5, $t4
    sll $t5, $t5, 2
    addu $t6, $s3, $t5
    addu $t7, $t6, $s1
    lh $t8, 0x0($t7)
    addiu $s2, $s2, 0x1
    bne $s5, $t8, 1b
     nop
2:
    lw $ra, 0x3C($sp)
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    lw $s5, 0x34($sp)
    lw $s6, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8002E6E4 ShopMenuRiderUpdate
# WHAT IT DOES: Moves the rider into the shop menu.
# HOW: From the right 0x20 a frame to its place. Freed when the menu closes,
#   without a way out.
# Entry: o, the object. Exit: nothing.
.section .text.ShopMenuRiderUpdate, "ax", @progbits
.globl ShopMenuRiderUpdate
ShopMenuRiderUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v0, 0x24($a0)
    move $a2, $a0
    beq $v0, $zero, 1f
     li $a0, 0x1
    beq $v0, $a0, 3f
     lui $t0, %hi(riders+0x8)
    b 4f
     li $at, 0x2
1:
    lh $t6, 0x18($a2)
    lh $v0, 0x1C($a2)
    addiu $t7, $t6, -0x20
    sh $t7, 0x18($a2)
    lh $t8, 0x18($a2)
    li $t9, 0x1
    slt $at, $v0, $t8
    bne $at, $zero, 2f
     nop
    sh $v0, 0x18($a2)
    sb $t9, 0x24($a2)
2:
    lbu $v0, 0x24($a2)
    b 4f
     li $at, 0x2
3:
    lbu $t0, %lo(riders+0x8)($t0)
    li $t1, 0x2
    bne $a0, $t0, 4f
     li $at, 0x2
    sb $t1, 0x24($a2)
    andi $v0, $t1, 0xFF
    li $at, 0x2
4:
    bne $v0, $at, 5f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 6f
     lw $ra, 0x14($sp)
5:
    lui $a1, %hi(ShopMenuRiderDraw)
    addiu $a1, $a1, %lo(ShopMenuRiderDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
6:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002E798 ShopMenuRiderInit
# WHAT IT DOES: Starts the first player's rider for the shop menu, right of
#   the screen.
# HOW: Sets the record and hands over to ShopMenuRiderUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.ShopMenuRiderInit, "ax", @progbits
.globl ShopMenuRiderInit
ShopMenuRiderInit:
    lui $t6, %hi(riders+0x5)
    lbu $t6, %lo(riders+0x5)($t6)
    addiu $sp, $sp, -0x18
    andi $t7, $t6, 0xFFFF
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    lui $t0, %hi(shop_rider_pictures)
    sw $ra, 0x14($sp)
    addiu $t0, $t0, %lo(shop_rider_pictures)
    sll $t9, $t8, 1
    addu $v0, $t9, $t0
    sh $t6, 0x1E($a0)
    lh $t1, 0x0($v0)
    li $t2, 0x94
    sh $t2, 0x18($a0)
    sh $t1, 0x1C($a0)
    lh $t3, 0x2($v0)
    li $t5, 0x100
    sh $t3, 0x1A($a0)
    lh $t4, 0x4($v0)
    lui $a1, %hi(ShopMenuRiderUpdate)
    sh $t5, 0x22($a0)
    sb $zero, 0x24($a0)
    addiu $a1, $a1, %lo(ShopMenuRiderUpdate)
    jal ObjectSetUpdate
     sh $t4, 0x20($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002E810 ShopPriceDraw
# WHAT IT DOES: Draws the price of the board in view, or a sign when it is
#   owned.
# HOW: The box is as wide as the sum: over 100000, over 10000 or less. The
#   sum is in another colour when the money is too short, but not while it is
#   being paid. The sum shown is what is left to pay.
# Entry: o, the object. Exit: nothing.
.section .text.ShopPriceDraw, "ax", @progbits
.globl ShopPriceDraw
ShopPriceDraw:
    lui $v0, %hi(riders+0x6)
    lbu $v0, %lo(riders+0x6)($v0)
    lui $t6, %hi(board_colors)
    addu $t6, $t6, $v0
    lb $t6, %lo(board_colors)($t6)
    addiu $sp, $sp, -0x58
    sw $s0, 0x30($sp)
    li $at, -0x1
    move $s0, $a0
    bne $t6, $at, 7f
     sw $ra, 0x34($sp)
    sll $t7, $v0, 2
    lui $v1, %hi(board_prices)
    addu $v1, $v1, $t7
    lw $v1, %lo(board_prices)($v1)
    lui $at, 0x1                         # 0x000186A0
    ori $at, $at, 0x86A0
    sltu $at, $v1, $at
    bne $at, $zero, 1f
     li $t8, 0x4000
    sh $t8, 0x4A($sp)
    sh $zero, 0x48($sp)
    lw $a2, 0x20($s0)
    lui $a1, %hi(D_800E0F68)
    addiu $a1, $a1, %lo(D_800E0F68)
    jal sprintf
     addiu $a0, $sp, 0x4C
    b 3f
     lhu $v1, 0x48($sp)
1:
    sltiu $at, $v1, 0x2710
    bne $at, $zero, 2f
     li $t1, 0x3000
    li $t9, 0x3800
    li $t0, 0x4
    sh $t9, 0x4A($sp)
    sh $t0, 0x48($sp)
    lw $a2, 0x20($s0)
    lui $a1, %hi(D_800E0F70)
    addiu $a1, $a1, %lo(D_800E0F70)
    jal sprintf
     addiu $a0, $sp, 0x4C
    b 3f
     lhu $v1, 0x48($sp)
2:
    li $t2, 0x8
    sh $t1, 0x4A($sp)
    sh $t2, 0x48($sp)
    lw $a2, 0x20($s0)
    lui $a1, %hi(D_800E0F78)
    addiu $a1, $a1, %lo(D_800E0F78)
    jal sprintf
     addiu $a0, $sp, 0x4C
    lhu $v1, 0x48($sp)
3:
    lh $t3, 0x18($s0)
    lh $a1, 0x1A($s0)
    addu $a0, $t3, $v1
    sll $t4, $a0, 16
    lhu $a2, 0x4A($sp)
    sra $a0, $t4, 16
    li $a3, 0x2000
    jal MenuShadeBoxDraw
     sw $v1, 0x3C($sp)
    lui $t7, %hi(riders+0x6)
    lbu $t7, %lo(riders+0x6)($t7)
    lui $t9, %hi(board_prices)
    sll $t8, $t7, 2
    addu $t9, $t9, $t8
    lui $t6, %hi(riders+0xC)
    lw $t6, %lo(riders+0xC)($t6)
    lw $t9, %lo(board_prices)($t9)
    lw $v1, 0x3C($sp)
    sltu $at, $t6, $t9
    beq $at, $zero, 4f
     addiu $a2, $sp, 0x4C
    b 5f
     li $v0, 0x1
4:
    move $v0, $zero
5:
    lbu $t0, 0x24($s0)
    li $at, 0x2
    bne $t0, $at, 6f
     nop
    move $v0, $zero
6:
    lh $t1, 0x18($s0)
    lh $a1, 0x1A($s0)
    addu $a0, $t1, $v1
    lh $t7, 0x1C($s0)
    addiu $a0, $a0, 0x4
    addiu $a1, $a1, 0x4
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    andi $a3, $v0, 0xFF
    jal AsciiTextDraw
     sw $t7, 0x10($sp)
    b 8f
     lw $ra, 0x34($sp)
7:
    lui $a0, %hi(ending_front_block)
    lh $a0, %lo(ending_front_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    li $t8, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t8, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t9, 0x1C($s0)
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x6
    jal SheetSpriteDrawLit
     sw $t9, 0x1C($sp)
    lw $ra, 0x34($sp)
8:
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8002E9E4 ShopPriceUpdate
# WHAT IT DOES: Runs the price: fades it in, takes the money when the answer
#   is yes, hands over the board.
# HOW: Each frame 500 G go from the money and from what is left, 5000 with A
#   held, and the rest at once when it is under 100. Bug: with A not held a
#   rest between 100 and 499 is overpaid, and the sum left wraps below 0;
#   every price is a multiple of 500. 20 frames after the last G the menu is
#   told. A case without a break: while it waits for the close it moves out
#   already. Freed too when the player's half of the shop is left (5 or more,
#   but 9).
# Entry: o, the object. Exit: the money, the board's colour, the answer.
# @table 800E0FE8 ShopPriceUpdate_table
.section .text.ShopPriceUpdate, "ax", @progbits
.globl ShopPriceUpdate
ShopPriceUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $t6, 0x24($a0)
    move $a2, $a0
    sltiu $at, $t6, 0x6
    beq $at, $zero, 10f
     sll $t6, $t6, 2
    lui $at, %hi(ShopPriceUpdate_table)
    addu $at, $at, $t6
    lw $t6, %lo(ShopPriceUpdate_table)($at)
    nop
    jr $t6
     nop
1:
    lh $t7, 0x1C($a2)
    li $t0, 0x100
    addiu $t8, $t7, 0x26
    sh $t8, 0x1C($a2)
    lh $t9, 0x1C($a2)
    li $t1, 0x1
    slti $at, $t9, 0x100
    bne $at, $zero, 10f
     nop
    sh $t0, 0x1C($a2)
    b 10f
     sb $t1, 0x24($a2)
2:
    lui $a1, %hi(riders)
    addiu $a1, $a1, %lo(riders)
    lbu $t2, 0x6($a1)
    lui $t4, %hi(board_prices)
    sll $t3, $t2, 2
    addu $t4, $t4, $t3
    lw $t4, %lo(board_prices)($t4)
    lui $t5, %hi(current_task)
    sw $t4, 0x20($a2)
    lw $t5, %lo(current_task)($t5)
    li $t7, 0x2
    lw $t6, 0x1C($t5)
    nop
    slti $at, $t6, 0x2
    bne $at, $zero, 10f
     nop
    b 10f
     sb $t7, 0x24($a2)
3:
    lw $v1, 0x20($a2)
    lui $a1, %hi(riders)
    sltiu $at, $v1, 0x64
    beq $at, $zero, 4f
     addiu $a1, $a1, %lo(riders)
    b 6f
     andi $a0, $v1, 0xFFFF
4:
    lui $t8, %hi(buttons_held)
    lw $t8, %lo(buttons_held)($t8)
    sltiu $at, $v1, 0x1388
    andi $t9, $t8, 0x8000
    beq $t9, $zero, 6f
     li $a0, 0x1F4
    beq $at, $zero, 5f
     nop
    b 6f
     andi $a0, $v1, 0xFFFF
5:
    b 6f
     li $a0, 0x1388
6:
    subu $t0, $v1, $a0
    sw $t0, 0x20($a2)
    lw $t1, 0xC($a1)
    li $t4, 0x3
    subu $t2, $t1, $a0
    sw $t2, 0xC($a1)
    lw $t3, 0x20($a2)
    li $t5, 0x9
    bne $t3, $zero, 10f
     nop
    sb $t4, 0x24($a2)
    lbu $t6, 0x6($a1)
    lui $at, %hi(board_colors)
    addu $at, $at, $t6
    b 10f
     sb $t5, %lo(board_colors)($at)
7:
    lbu $t7, 0x25($a2)
    li $t0, 0x4
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFF
    slti $at, $t9, 0x14
    bne $at, $zero, 10f
     sb $t8, 0x25($a2)
    sb $zero, 0x25($a2)
    sb $t0, 0x24($a2)
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    nop
    lw $t1, 0x1C($v0)
    nop
    addiu $t2, $t1, 0x2
    b 10f
     sw $t2, 0x1C($v0)
8:
    lui $a1, %hi(riders)
    addiu $a1, $a1, %lo(riders)
    lbu $t3, 0x8($a1)
    li $at, 0x3
    bne $t3, $at, 9f
     li $t4, 0x5
    sb $t4, 0x24($a2)
9:
    lh $t5, 0x18($a2)
    li $t8, 0x6
    addiu $t6, $t5, 0x20
    sh $t6, 0x18($a2)
    lh $t7, 0x18($a2)
    nop
    slti $at, $t7, 0x94
    bne $at, $zero, 10f
     nop
    sb $t8, 0x24($a2)
10:
    lui $v0, %hi(menu_question_step)
    lh $v0, %lo(menu_question_step)($v0)
    nop
    slti $at, $v0, 0x5
    bne $at, $zero, 11f
     li $at, 0x9
    bne $v0, $at, 12f
     nop
11:
    lbu $t9, 0x24($a2)
    li $at, 0x6
    bne $t9, $at, 13f
     lui $a0, %hi(front_draw_list)
12:
    jal ObjectFree
     move $a0, $a2
    b 14f
     lw $ra, 0x14($sp)
13:
    lui $a1, %hi(ShopPriceDraw)
    addiu $a1, $a1, %lo(ShopPriceDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
14:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.ShopPriceUpdate_table, "a", @progbits
ShopPriceUpdate_table:
    .word 1b
    .word 2b
    .word 3b
    .word 7b
    .word 8b
    .word 9b

# @routine 8002EC04 ShopPriceInit
# WHAT IT DOES: Starts the price of the board in view, dark.
# HOW: Sets the record and hands over to ShopPriceUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.ShopPriceInit, "ax", @progbits
.globl ShopPriceInit
ShopPriceInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x20
    li $t7, -0x8
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    lui $t8, %hi(riders+0x6)
    lbu $t8, %lo(riders+0x6)($t8)
    lui $t0, %hi(board_prices)
    sll $t9, $t8, 2
    addu $t0, $t0, $t9
    lw $t0, %lo(board_prices)($t0)
    lui $a1, %hi(ShopPriceUpdate)
    sh $zero, 0x1C($a0)
    sb $zero, 0x24($a0)
    addiu $a1, $a1, %lo(ShopPriceUpdate)
    jal ObjectSetUpdate
     sw $t0, 0x20($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002EC5C ShopConfirmDraw
# WHAT IT DOES: Draws the question "IS THIS OK?" with yes, no and the cursor.
# HOW: Four pictures make the box. The answer the cursor is on is full
#   bright, the other dark.
# Entry: o, the object. Exit: nothing.
.section .text.ShopConfirmDraw, "ax", @progbits
.globl ShopConfirmDraw
ShopConfirmDraw:
    addiu $sp, $sp, -0x48
    sw $s1, 0x30($sp)
    lui $s1, %hi(loaded_blocks)
    sw $s0, 0x2C($sp)
    move $s0, $a0
    addiu $s1, $s1, %lo(loaded_blocks)
    sw $ra, 0x34($sp)
    lh $a0, 0x48($s1)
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
     move $a3, $zero
    lh $a0, 0x48($s1)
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
     li $a3, 0x1
    lh $a0, 0x48($s1)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x78
    sll $t2, $a0, 16
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a0, $t2, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x1
    lh $a0, 0x48($s1)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0xB0
    sll $t6, $a0, 16
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sra $a0, $t6, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x2
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x30
    addiu $a1, $a1, 0x4
    sll $t2, $a1, 16
    sll $t0, $a0, 16
    lui $a2, %hi(shop_confirm_text)
    li $t4, 0x100
    sw $t4, 0x10($sp)
    addiu $a2, $a2, %lo(shop_confirm_text)
    sra $a0, $t0, 16
    sra $a1, $t2, 16
    sw $zero, 0x14($sp)
    jal TextDrawColour
     move $a3, $zero
    lw $t5, 0x20($s0)
    li $v1, 0x60
    bne $t5, $zero, 1f
     nop
    b 1f
     li $v1, 0x100
1:
    lh $a0, 0x48($s1)
    jal MemoryAddress
     sh $v1, 0x3A($sp)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lhu $v1, 0x3A($sp)
    addiu $a0, $a0, 0x50
    addiu $a1, $a1, 0x14
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    li $a3, 0x17
    jal SheetSpriteDrawLit
     sw $v1, 0x1C($sp)
    lhu $v1, 0x3A($sp)
    li $at, 0x100
    bne $v1, $at, 2f
     li $v1, 0x100
    b 2f
     li $v1, 0x60
    li $v1, 0x100
2:
    lh $a0, 0x48($s1)
    jal MemoryAddress
     sh $v1, 0x3A($sp)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lhu $v1, 0x3A($sp)
    addiu $a0, $a0, 0x50
    addiu $a1, $a1, 0x24
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    sw $zero, 0x20($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    li $a3, 0x18
    jal SheetSpriteDrawLit
     sw $v1, 0x1C($sp)
    lh $a0, 0x48($s1)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $t0, 0x1A($s0)
    lw $t1, 0x20($s0)
    li $t5, 0x20
    li $t6, 0x20
    sll $t2, $t1, 4
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a1, $t0, $t2
    lh $t7, 0x1C($s0)
    addiu $a1, $a1, 0x14
    addiu $a0, $a0, 0x50
    sll $t8, $a0, 16
    sll $t3, $a1, 16
    sra $a1, $t3, 16
    sra $a0, $t8, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x12
    jal SheetSpriteDrawLit
     sw $t7, 0x1C($sp)
    lw $ra, 0x34($sp)
    lw $s0, 0x2C($sp)
    lw $s1, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8002EF14 ShopConfirmUpdate
# WHAT IT DOES: Runs the question: takes over the answer the cursor is on and
#   lets the cursor glow.
# HOW: Goes when scene_signal is 1, and sets that back to 0.
# Entry: o, the object. Exit: nothing.
.section .text.ShopConfirmUpdate, "ax", @progbits
.globl ShopConfirmUpdate
ShopConfirmUpdate:
    addiu $sp, $sp, -0x18
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    sw $ra, 0x14($sp)
    lhu $t8, 0x1E($a0)
    lw $t7, 0x1C($t6)
    slti $at, $t8, 0x10
    move $a2, $a0
    beq $at, $zero, 1f
     sw $t7, 0x20($a0)
    lh $t9, 0x1C($a0)
    nop
    addiu $t0, $t9, -0x9
    b 2f
     sh $t0, 0x1C($a0)
1:
    lh $t1, 0x1C($a2)
    nop
    addiu $t2, $t1, 0x9
    sh $t2, 0x1C($a2)
2:
    lhu $t3, 0x1E($a2)
    lui $t6, %hi(scene_signal)
    addiu $t4, $t3, 0x1
    andi $t5, $t4, 0x1F
    sh $t5, 0x1E($a2)
    lw $t6, %lo(scene_signal)($t6)
    li $at, 0x1
    bne $t6, $at, 3f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    lui $at, %hi(scene_signal)
    b 4f
     sw $zero, %lo(scene_signal)($at)
3:
    lui $a1, %hi(ShopConfirmDraw)
    addiu $a1, $a1, %lo(ShopConfirmDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
4:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002EFB8 ShopConfirmInit
# WHAT IT DOES: Starts the question "IS THIS OK?".
# HOW: Sets the record and hands over to ShopConfirmUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.ShopConfirmInit, "ax", @progbits
.globl ShopConfirmInit
ShopConfirmInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x76
    li $t7, -0x40
    li $t8, 0x100
    lui $a1, %hi(ShopConfirmUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sw $zero, 0x20($a0)
    sh $t8, 0x1C($a0)
    sh $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ShopConfirmUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
