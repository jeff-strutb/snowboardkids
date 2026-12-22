# What stands round the shop menu's panels: the cursor, the shop's words, the
# title and the money.

.set noreorder
.set noat
.set nomacro

# @routine 8002DC58 ShopMenuCursorDraw
# WHAT IT DOES: Draws the menu's cursor on the chosen entry.
# HOW: The entries are 28 dots apart; it is as bright as its glow says. Not
#   drawn while hidden.
# Entry: o, the object. Exit: nothing.
.section .text.ShopMenuCursorDraw, "ax", @progbits
.globl ShopMenuCursorDraw
ShopMenuCursorDraw:
    addiu $sp, $sp, -0x30
    sw $ra, 0x2C($sp)
    sw $a0, 0x30($sp)
    lbu $t7, 0x1E($a0)
    li $at, 0x5
    beq $t7, $at, 1f
     lui $a0, %hi(loaded_blocks+0x4A)
    lh $a0, %lo(loaded_blocks+0x4A)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x30($sp)
    lui $t9, %hi(shop_menu_choice)
    lbu $t9, %lo(shop_menu_choice)($t9)
    lh $t8, 0x1A($v1)
    lh $a0, 0x18($v1)
    sll $t0, $t9, 3
    li $t3, 0x20
    li $t4, 0x20
    subu $t0, $t0, $t9
    sll $t0, $t0, 2
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t5, 0x1C($v1)
    addu $a1, $t8, $t0
    sll $t1, $a1, 16
    sra $a1, $t1, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x7
    jal SheetSpriteDrawLit
     sw $t5, 0x1C($sp)
1:
    lw $ra, 0x2C($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 8002DCE8 ShopMenuCursorUpdate
# WHAT IT DOES: Runs the menu's cursor: fades it in, lets it glow, takes it
#   out.
# HOW: Its state is kept in a global too, which the menu sets when an entry
#   is picked; a change there is taken over first. The glow goes 9 darker for
#   16 frames and 9 brighter for 16.
# Entry: o, the object. Exit: nothing.
# @table 800E0FD0 ShopMenuCursorUpdate_table
.section .text.ShopMenuCursorUpdate, "ax", @progbits
.globl ShopMenuCursorUpdate
ShopMenuCursorUpdate:
    addiu $sp, $sp, -0x18
    lui $a3, %hi(board_menu)
    addiu $a3, $a3, %lo(board_menu)
    sw $ra, 0x14($sp)
    lbu $v0, 0x1E($a0)
    lbu $a1, 0x28($a3)
    move $a2, $a0
    beq $v0, $a1, 1f
     move $v1, $v0
    sb $a1, 0x1E($a0)
    lh $t6, 0x2A($a3)
    andi $v0, $a1, 0xFF
    sh $t6, 0x1C($a0)
    lh $t7, 0x2C($a3)
    move $v1, $v0
    sb $t7, 0x1F($a0)
1:
    sltiu $at, $v1, 0x6
    beq $at, $zero, 10f
     sll $t8, $v1, 2
    lui $at, %hi(ShopMenuCursorUpdate_table)
    addu $at, $at, $t8
    lw $t8, %lo(ShopMenuCursorUpdate_table)($at)
    nop
    jr $t8
     nop
2:
    lh $t9, 0x1C($a2)
    li $t2, 0x100
    addiu $t0, $t9, 0x26
    sh $t0, 0x1C($a2)
    lh $t1, 0x1C($a2)
    li $t3, 0x1
    slti $at, $t1, 0x100
    bne $at, $zero, 3f
     nop
    sh $t2, 0x1C($a2)
    sb $t3, 0x1E($a2)
3:
    lbu $v0, 0x1E($a2)
    b 10f
     nop
4:
    lbu $t4, 0x1F($a2)
    nop
    slti $at, $t4, 0x10
    beq $at, $zero, 5f
     nop
    lh $t5, 0x1C($a2)
    nop
    addiu $t6, $t5, -0x9
    b 6f
     sh $t6, 0x1C($a2)
5:
    lh $t7, 0x1C($a2)
    nop
    addiu $t8, $t7, 0x9
    sh $t8, 0x1C($a2)
6:
    lbu $t9, 0x1F($a2)
    lbu $v0, 0x1E($a2)
    addiu $t0, $t9, 0x1
    andi $t1, $t0, 0x1F
    b 10f
     sb $t1, 0x1F($a2)
7:
    lui $t2, %hi(riders+0x8)
    lbu $t2, %lo(riders+0x8)($t2)
    li $at, 0x1
    bne $t2, $at, 10f
     li $t3, 0x3
    sb $t3, 0x1E($a2)
    b 10f
     andi $v0, $t3, 0xFF
8:
    lh $t4, 0x18($a2)
    li $t7, 0x4
    addiu $t5, $t4, -0x20
    sh $t5, 0x18($a2)
    lh $t6, 0x18($a2)
    nop
    slti $at, $t6, -0xEF
    beq $at, $zero, 9f
     nop
    sb $t7, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    nop
10:
    lui $at, %hi(shop_menu_cursor_state)
    sb $v0, %lo(shop_menu_cursor_state)($at)
    lbu $t8, 0x1E($a2)
    li $at, 0x4
    bne $t8, $at, 11f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 12f
     lw $ra, 0x14($sp)
11:
    lui $a1, %hi(ShopMenuCursorDraw)
    addiu $a1, $a1, %lo(ShopMenuCursorDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
12:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.ShopMenuCursorUpdate_table, "a", @progbits
ShopMenuCursorUpdate_table:
    .word 2b
    .word 4b
    .word 7b
    .word 8b
    .word 10b
    .word 10b

# @routine 8002DE6C ShopMenuCursorInit
# WHAT IT DOES: Starts the menu's cursor, dark.
# HOW: Sets the record and hands over to ShopMenuCursorUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.ShopMenuCursorInit, "ax", @progbits
.globl ShopMenuCursorInit
ShopMenuCursorInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x7C
    li $t7, -0x50
    lui $a1, %hi(ShopMenuCursorUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    sb $zero, 0x1F($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ShopMenuCursorUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002DEAC ShopMenuWordsDraw
# WHAT IT DOES: Draws what the shop says: welcome, the greeting after it, or
#   about the chosen entry.
# HOW: Welcome until the first move of the cursor or the first visit to the
#   menu is over, then the greeting while it is due, else the text of the
#   entry, 70 codes each.
# Entry: o, the object. Exit: nothing.
.section .text.ShopMenuWordsDraw, "ax", @progbits
.globl ShopMenuWordsDraw
ShopMenuWordsDraw:
    lui $t6, %hi(shop_welcome_said)
    lbu $t6, %lo(shop_welcome_said)($t6)
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    bne $t6, $zero, 1f
     sw $a0, 0x20($sp)
    b 3f
     li $v0, 0x3
1:
    lui $t7, %hi(shop_greeting_due)
    lbu $t7, %lo(shop_greeting_due)($t7)
    li $at, 0x1
    bne $t7, $at, 2f
     lui $v0, %hi(shop_menu_choice)
    b 3f
     li $v0, 0x4
2:
    lbu $v0, %lo(shop_menu_choice)($v0)
    nop
3:
    lw $t8, 0x20($sp)
    sll $t9, $v0, 3
    addu $t9, $t9, $v0
    sll $t9, $t9, 2
    lh $t1, 0x1C($t8)
    subu $t9, $t9, $v0
    lui $t0, %hi(shop_menu_texts)
    lh $a0, 0x18($t8)
    lh $a1, 0x1A($t8)
    addiu $t0, $t0, %lo(shop_menu_texts)
    sll $t9, $t9, 2
    addu $a2, $t9, $t0
    sw $zero, 0x14($sp)
    li $a3, 0x1
    jal TextDrawColour
     sw $t1, 0x10($sp)
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8002DF40 ShopMenuWordsUpdate
# WHAT IT DOES: Runs the shop's words.
# HOW: Brightens by 0x26 a frame up to 0x100, waits until the menu says it is
#   closing, then moves 0x20 a frame until it is off the screen and frees
#   itself.
# Entry: o, the object. Exit: nothing.
.section .text.ShopMenuWordsUpdate, "ax", @progbits
.globl ShopMenuWordsUpdate
ShopMenuWordsUpdate:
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
    beq $v0, $at, 4f
     li $at, 0x3
    beq $v0, $at, 7f
     li $at, 0x3
    b 7f
     li $at, 0x3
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
     li $at, 0x3
3:
    lbu $t1, %lo(riders+0x8)($t1)
    li $at, 0x1
    bne $t1, $at, 6f
     li $t2, 0x2
    sb $t2, 0x1E($a2)
    b 6f
     andi $v1, $t2, 0xFF
4:
    lh $t3, 0x18($a2)
    li $t6, 0x3
    addiu $t4, $t3, -0x20
    sh $t4, 0x18($a2)
    lh $t5, 0x18($a2)
    nop
    slti $at, $t5, -0xFF
    beq $at, $zero, 5f
     nop
    sb $t6, 0x1E($a2)
5:
    lbu $v1, 0x1E($a2)
    nop
6:
    li $at, 0x3
7:
    bne $v1, $at, 9f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    lui $v0, %hi(shop_welcome_said)
    addiu $v0, $v0, %lo(shop_welcome_said)
    lbu $t7, 0x0($v0)
    li $t8, 0x1
    bne $t7, $zero, 8f
     nop
    sb $t8, 0x0($v0)
8:
    lui $v0, %hi(shop_greeting_due)
    addiu $v0, $v0, %lo(shop_greeting_due)
    lbu $t9, 0x0($v0)
    li $at, 0x1
    bne $t9, $at, 11f
     lw $ra, 0x14($sp)
    b 10f
     sb $zero, 0x0($v0)
9:
    lui $a1, %hi(ShopMenuWordsDraw)
    addiu $a1, $a1, %lo(ShopMenuWordsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
10:
    lw $ra, 0x14($sp)
11:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002E074 ShopMenuWordsInit
# WHAT IT DOES: Starts the shop's words, dark.
# HOW: Sets the record and hands over to ShopMenuWordsUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.ShopMenuWordsInit, "ax", @progbits
.globl ShopMenuWordsInit
ShopMenuWordsInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x84
    li $t7, 0xC
    lui $a1, %hi(ShopMenuWordsUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ShopMenuWordsUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002E0B0 ShopMenuTitleDraw
# WHAT IT DOES: Draws the shop menu's title.
# HOW: One picture, as bright as the fade says.
# Entry: o, the object. Exit: nothing.
.section .text.ShopMenuTitleDraw, "ax", @progbits
.globl ShopMenuTitleDraw
ShopMenuTitleDraw:
    addiu $sp, $sp, -0x30
    sw $a0, 0x30($sp)
    lui $a0, %hi(ending_front_block)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(ending_front_block)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x30($sp)
    li $t6, 0x20
    lh $a0, 0x18($v1)
    lh $a1, 0x1A($v1)
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $zero, 0x18($sp)
    sw $t6, 0x10($sp)
    lh $t8, 0x1C($v1)
    sw $zero, 0x20($sp)
    move $a2, $v0
    move $a3, $zero
    jal SheetSpriteDrawLit
     sw $t8, 0x1C($sp)
    lw $ra, 0x2C($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 8002E114 ShopMenuTitleUpdate
# WHAT IT DOES: Runs the shop menu's title.
# HOW: Brightens by 0x26 a frame up to 0x100, waits until the menu says it is
#   closing, then moves 0x20 a frame until it is off the screen and frees
#   itself.
# Entry: o, the object. Exit: nothing.
.section .text.ShopMenuTitleUpdate, "ax", @progbits
.globl ShopMenuTitleUpdate
ShopMenuTitleUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x1E($a0)
    move $a2, $a0
    beq $v1, $zero, 1f
     move $v0, $v1
    li $a0, 0x1
    beq $v1, $a0, 3f
     lui $t1, %hi(riders+0x8)
    li $at, 0x2
    beq $v0, $at, 4f
     li $at, 0x3
    beq $v0, $at, 7f
     li $at, 0x3
    b 7f
     li $at, 0x3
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
     li $at, 0x3
3:
    lbu $t1, %lo(riders+0x8)($t1)
    li $t2, 0x2
    bne $a0, $t1, 7f
     li $at, 0x3
    sb $t2, 0x1E($a2)
    b 6f
     andi $v1, $t2, 0xFF
4:
    lh $t3, 0x18($a2)
    li $t6, 0x3
    addiu $t4, $t3, 0x20
    sh $t4, 0x18($a2)
    lh $t5, 0x18($a2)
    nop
    slti $at, $t5, 0xA0
    bne $at, $zero, 5f
     nop
    sb $t6, 0x1E($a2)
5:
    lbu $v1, 0x1E($a2)
    nop
6:
    li $at, 0x3
7:
    bne $v1, $at, 8f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 9f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(ShopMenuTitleDraw)
    addiu $a1, $a1, %lo(ShopMenuTitleDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002E214 ShopMenuTitleInit
# WHAT IT DOES: Starts the shop menu's title, dark.
# HOW: Sets the record and hands over to ShopMenuTitleUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.ShopMenuTitleInit, "ax", @progbits
.globl ShopMenuTitleInit
ShopMenuTitleInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x5C
    lui $a1, %hi(ShopMenuTitleUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ShopMenuTitleUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002E250 ShopMoneyDraw
# WHAT IT DOES: Draws the money the player has.
# HOW: A dark box, its heading, and the sum in six places with a G.
# Entry: o, the object. Exit: nothing.
.section .text.ShopMoneyDraw, "ax", @progbits
.globl ShopMoneyDraw
ShopMoneyDraw:
    addiu $sp, $sp, -0x58
    sw $s0, 0x30($sp)
    move $s0, $a0
    sw $ra, 0x34($sp)
    lh $a1, 0x1A($s0)
    lh $a0, 0x18($a0)
    li $a2, 0x5000
    jal MenuShadeBoxDraw
     li $a3, 0x4000
    lui $a0, %hi(loaded_blocks+0x4A)
    lh $a0, %lo(loaded_blocks+0x4A)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t2, 0x1C($s0)
    addiu $a0, $a0, 0x8
    addiu $a1, $a1, 0x4
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x11
    jal SheetSpriteDrawLit
     sw $t2, 0x1C($sp)
    lui $a2, %hi(riders+0xC)
    lw $a2, %lo(riders+0xC)($a2)
    lui $a1, %hi(D_800E0F60)
    addiu $a1, $a1, %lo(D_800E0F60)
    jal sprintf
     addiu $a0, $sp, 0x40
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lh $t7, 0x1C($s0)
    addiu $a0, $a0, 0x10
    addiu $a1, $a1, 0x10
    sll $t5, $a1, 16
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    sra $a1, $t5, 16
    addiu $a2, $sp, 0x40
    move $a3, $zero
    jal AsciiTextDraw
     sw $t7, 0x10($sp)
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8002E32C ShopMenuMoneyUpdate
# WHAT IT DOES: Runs the money shown in the shop's menu.
# HOW: Brightens by 0x26 a frame up to 0x100, waits until the menu says it is
#   closing, then moves 0x20 a frame until it is off the screen and frees
#   itself.
# Entry: o, the object. Exit: nothing.
.section .text.ShopMenuMoneyUpdate, "ax", @progbits
.globl ShopMenuMoneyUpdate
ShopMenuMoneyUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x1E($a0)
    move $a2, $a0
    beq $v1, $zero, 1f
     move $v0, $v1
    li $a0, 0x1
    beq $v1, $a0, 3f
     lui $t1, %hi(riders+0x8)
    li $at, 0x2
    beq $v0, $at, 4f
     li $at, 0x3
    beq $v0, $at, 7f
     li $at, 0x3
    b 7f
     li $at, 0x3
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
     li $at, 0x3
3:
    lbu $t1, %lo(riders+0x8)($t1)
    li $t2, 0x2
    bne $a0, $t1, 7f
     li $at, 0x3
    sb $t2, 0x1E($a2)
    b 6f
     andi $v1, $t2, 0xFF
4:
    lh $t3, 0x18($a2)
    li $t6, 0x3
    addiu $t4, $t3, 0x20
    sh $t4, 0x18($a2)
    lh $t5, 0x18($a2)
    nop
    slti $at, $t5, 0xA0
    bne $at, $zero, 5f
     nop
    sb $t6, 0x1E($a2)
5:
    lbu $v1, 0x1E($a2)
    nop
6:
    li $at, 0x3
7:
    bne $v1, $at, 8f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 9f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(ShopMoneyDraw)
    addiu $a1, $a1, %lo(ShopMoneyDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002E42C ShopMenuMoneyInit
# WHAT IT DOES: Starts the money shown in the shop's menu, dark.
# HOW: Sets the record and hands over to ShopMenuMoneyUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.ShopMenuMoneyInit, "ax", @progbits
.globl ShopMenuMoneyInit
ShopMenuMoneyInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x30
    li $t7, 0x40
    lui $a1, %hi(ShopMenuMoneyUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ShopMenuMoneyUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002E468 ShopBoardsMoneyUpdate
# WHAT IT DOES: Runs the money shown while a board is chosen.
# HOW: Brightens by 0x26 a frame up to 0x100, waits until the menu's state is
#   3, then moves 0x20 a frame until it is off the screen and frees itself.
# Entry: o, the object. Exit: nothing.
.section .text.ShopBoardsMoneyUpdate, "ax", @progbits
.globl ShopBoardsMoneyUpdate
ShopBoardsMoneyUpdate:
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
    beq $v0, $at, 4f
     li $at, 0x3
    beq $v0, $at, 7f
     li $at, 0x3
    b 7f
     li $at, 0x3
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
     li $at, 0x3
3:
    lbu $t1, %lo(riders+0x8)($t1)
    li $at, 0x3
    bne $t1, $at, 6f
     li $t2, 0x2
    sb $t2, 0x1E($a2)
    b 6f
     andi $v1, $t2, 0xFF
4:
    lh $t3, 0x18($a2)
    li $t6, 0x3
    addiu $t4, $t3, 0x20
    sh $t4, 0x18($a2)
    lh $t5, 0x18($a2)
    nop
    slti $at, $t5, 0xA0
    bne $at, $zero, 5f
     nop
    sb $t6, 0x1E($a2)
5:
    lbu $v1, 0x1E($a2)
    nop
6:
    li $at, 0x3
7:
    bne $v1, $at, 8f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 9f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(ShopMoneyDraw)
    addiu $a1, $a1, %lo(ShopMoneyDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002E568 ShopBoardsMoneyInit
# WHAT IT DOES: Starts the money shown while a board is chosen, dark.
# HOW: Sets the record and hands over to ShopBoardsMoneyUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.ShopBoardsMoneyInit, "ax", @progbits
.globl ShopBoardsMoneyInit
ShopBoardsMoneyInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x30
    li $t7, 0x40
    lui $a1, %hi(ShopBoardsMoneyUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ShopBoardsMoneyUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
