# The shop menu's pictures. The first stands in a frame and serves the first
# two entries; the last drops over it when the cursor is on the way out.

.set noreorder
.set noat
.set nomacro

# @routine 8002CAD4 ShopMenuFirstPanelDraw
# WHAT IT DOES: Draws the shop menu's first panel: its picture and the frame
#   round it.
# HOW: The picture is 144 dots square: 16 tiles of 32 dots, two halves down
#   the right side, two along the foot and a corner. The parts of the frame
#   go round it, the straight ones eight to a side.
# Entry: o, the object. Exit: nothing.
.section .text.ShopMenuFirstPanelDraw, "ax", @progbits
.globl ShopMenuFirstPanelDraw
ShopMenuFirstPanelDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(shop_menu_panel_tiles)
    move $s0, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(shop_menu_panel_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s1, $zero
    move $s2, $zero
1:
    lh $a0, 0x4E($s4)
    jal MemoryAddress
     nop
    andi $t7, $s2, 0x3
    lh $t6, 0x18($s0)
    sll $t8, $t7, 5
    lhu $t7, 0x20($s0)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s0)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s1
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s2, 2f
     sra $t2, $s2, 2
    addiu $at, $s2, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFull
     move $a2, $v0
    addiu $s2, $s2, 0x1
    slti $at, $s2, 0x10
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x2
    move $s1, $zero
    move $s3, $zero
3:
    lh $a0, 0x4E($s4)
    jal MemoryAddress
     nop
    lhu $t7, 0x20($s0)
    lh $a0, 0x18($s0)
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    lh $t3, 0x1A($s0)
    addu $t8, $s5, $t6
    addu $t9, $t8, $s1
    lhu $a3, 0x20($t9)
    addiu $a0, $a0, 0x80
    addu $a1, $t3, $s3
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFull
     move $a2, $v0
    lh $a0, 0x4E($s4)
    jal MemoryAddress
     nop
    lhu $t7, 0x20($s0)
    lh $t2, 0x18($s0)
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    lh $a1, 0x1A($s0)
    addu $t8, $s5, $t6
    addu $t9, $t8, $s1
    lhu $a3, 0x24($t9)
    addu $a0, $t2, $s3
    addiu $a1, $a1, 0x80
    sll $t4, $a1, 16
    sll $t1, $a0, 16
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sra $a0, $t1, 16
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFull
     move $a2, $v0
    addiu $s3, $s3, 0x40
    slti $at, $s3, 0x80
    bne $at, $zero, 3b
     addiu $s1, $s1, 0x2
    lh $a0, 0x4E($s4)
    jal MemoryAddress
     nop
    lhu $t5, 0x20($s0)
    lh $a0, 0x18($s0)
    sll $t7, $t5, 2
    addu $t7, $t7, $t5
    sll $t7, $t7, 2
    addu $t7, $t7, $t5
    lh $a1, 0x1A($s0)
    sll $t7, $t7, 1
    addu $t6, $s5, $t7
    lhu $a3, 0x28($t6)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t3, $a1, 16
    sll $t2, $a0, 16
    li $t8, 0x100
    sw $t8, 0x14($sp)
    sra $a0, $t2, 16
    sra $a1, $t3, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFull
     move $a2, $v0
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, -0x4
    sll $t2, $a1, 16
    sll $t9, $a0, 16
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sra $a0, $t9, 16
    sra $a1, $t2, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x33
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, 0x8C
    sll $t6, $a1, 16
    sll $t5, $a0, 16
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sra $a0, $t5, 16
    sra $a1, $t6, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x38
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x8C
    addiu $a1, $a1, -0x4
    sll $t3, $a1, 16
    sll $t2, $a0, 16
    li $t5, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t5, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t3, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x35
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x8C
    addiu $a1, $a1, 0x8C
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t2, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t2, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x3A
    move $s1, $zero
    li $s2, 0x80
4:
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    lh $t3, 0x18($s0)
    lh $a1, 0x1A($s0)
    addu $a0, $t3, $s1
    addiu $a0, $a0, 0xC
    addiu $a1, $a1, -0x4
    sll $t7, $a1, 16
    sll $t4, $a0, 16
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sra $a0, $t4, 16
    sra $a1, $t7, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x34
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    lh $t0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addu $a0, $t0, $s1
    addiu $a0, $a0, 0xC
    addiu $a1, $a1, 0x8C
    sll $t3, $a1, 16
    sll $t2, $a0, 16
    li $t5, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t5, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t3, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x39
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $t9, 0x1A($s0)
    addiu $a0, $a0, -0x4
    addu $a1, $t9, $s1
    addiu $a1, $a1, 0xC
    sll $t0, $a1, 16
    sll $t6, $a0, 16
    li $t1, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t1, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t0, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x36
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $t7, 0x1A($s0)
    addiu $a0, $a0, 0x8C
    addu $a1, $t7, $s1
    addiu $a1, $a1, 0xC
    sll $t6, $a1, 16
    sll $t4, $a0, 16
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sra $a0, $t4, 16
    sra $a1, $t6, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x37
    addiu $s1, $s1, 0x10
    bne $s1, $s2, 4b
     nop
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8002CFAC ShopMenuFirstPanelUpdate
# WHAT IT DOES: Runs the panel of the first entry, the one with the frame,
#   and makes the captions when it is in place.
# HOW: Comes in from the right 0x20 a frame to x -8. As the cursor passes
#   over its entry it would go up or down, but its number is 0, so it stays
#   down. At rest it adds to the count that tells the menu everything is
#   still. It leaves to the right, then marks the menu as closed and frees
#   itself.
# Entry: o, the object. Exit: nothing.
# @table 800E0F80 ShopMenuFirstPanelUpdate_table
.section .text.ShopMenuFirstPanelUpdate, "ax", @progbits
.globl ShopMenuFirstPanelUpdate
ShopMenuFirstPanelUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v1, %hi(shop_menu_choice)
    lbu $v1, %lo(shop_menu_choice)($v1)
    lhu $a1, 0x20($a0)
    move $a3, $a0
    slt $at, $v1, $a1
    bne $at, $zero, 1f
     nop
    lbu $t6, 0x22($a0)
    nop
    beq $t6, $zero, 1f
     nop
    lh $t7, 0x1A($a0)
    li $at, -0x48
    beq $t7, $at, 1f
     li $t8, 0x2
    sb $t8, 0x22($a0)
    b 3f
     andi $v0, $t8, 0xFF
1:
    lbu $v0, 0x22($a3)
    slt $at, $v1, $a1
    beq $at, $zero, 2f
     nop
    beq $v0, $zero, 2f
     nop
    lh $t9, 0x1A($a3)
    li $at, -0x140
    beq $t9, $at, 2f
     li $t1, 0x1
    sb $t1, 0x22($a3)
    b 3f
     andi $v0, $t1, 0xFF
2:
    beq $v0, $zero, 3f
     slti $at, $v0, 0x4
    beq $at, $zero, 3f
     li $t0, 0x3
    sb $t0, 0x22($a3)
    andi $v0, $t0, 0xFF
3:
    sltiu $at, $v0, 0x6
    beq $at, $zero, 16f
     li $t0, 0x3
    sll $t2, $v0, 2
    lui $at, %hi(ShopMenuFirstPanelUpdate_table)
    addu $at, $at, $t2
    lw $t2, %lo(ShopMenuFirstPanelUpdate_table)($at)
    nop
    jr $t2
     nop
4:
    lh $t3, 0x18($a3)
    lbu $v1, 0x23($a3)
    addiu $t4, $t3, -0x20
    bne $v1, $zero, 5f
     sh $t4, 0x18($a3)
    lui $a0, %hi(ShopMenuHelpBoxInit)
    addiu $a0, $a0, %lo(ShopMenuHelpBoxInit)
    move $a1, $zero
    li $a2, 0x63
    jal ObjectMake
     sw $a3, 0x18($sp)
    lw $a3, 0x18($sp)
    li $t0, 0x3
    lbu $v1, 0x23($a3)
    nop
5:
    lh $t6, 0x18($a3)
    addiu $t5, $v1, 0x1
    slti $at, $t6, -0x7
    beq $at, $zero, 6f
     sb $t5, 0x23($a3)
    li $t7, -0x8
    sh $t7, 0x18($a3)
    sb $t0, 0x22($a3)
    lui $a0, %hi(ShopMenuWordsInit)
    addiu $a0, $a0, %lo(ShopMenuWordsInit)
    sw $a3, 0x18($sp)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(ShopMenuCursorInit)
    addiu $a0, $a0, %lo(ShopMenuCursorInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $at, %hi(menu_object_a)
    lui $a0, %hi(ShopMenuTitleInit)
    sw $v0, %lo(menu_object_a)($at)
    addiu $a0, $a0, %lo(ShopMenuTitleInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(ShopMenuRiderInit)
    addiu $a0, $a0, %lo(ShopMenuRiderInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x60
    lui $a0, %hi(ShopMenuMoneyInit)
    addiu $a0, $a0, %lo(ShopMenuMoneyInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lw $a3, 0x18($sp)
    nop
6:
    lbu $v0, 0x22($a3)
    b 17f
     li $at, 0x5
7:
    lh $t8, 0x1A($a3)
    li $t2, -0x140
    addiu $t9, $t8, -0x24
    sh $t9, 0x1A($a3)
    lh $t1, 0x1A($a3)
    nop
    slti $at, $t1, -0x13F
    beq $at, $zero, 8f
     nop
    sh $t2, 0x1A($a3)
    sb $t0, 0x22($a3)
8:
    lbu $v0, 0x22($a3)
    b 17f
     li $at, 0x5
9:
    lh $t3, 0x1A($a3)
    li $t6, -0x48
    addiu $t4, $t3, 0x24
    sh $t4, 0x1A($a3)
    lh $t5, 0x1A($a3)
    nop
    slti $at, $t5, -0x48
    bne $at, $zero, 10f
     nop
    sh $t6, 0x1A($a3)
    sb $t0, 0x22($a3)
10:
    lbu $v0, 0x22($a3)
    b 17f
     li $at, 0x5
11:
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t7, 0x0($v0)
    lui $t9, %hi(riders+0x8)
    addiu $t8, $t7, 0x1
    sw $t8, 0x0($v0)
    lbu $t9, %lo(riders+0x8)($t9)
    li $at, 0x1
    bne $t9, $at, 12f
     li $t1, 0x4
    sb $t1, 0x22($a3)
12:
    lbu $v0, 0x22($a3)
    b 17f
     li $at, 0x5
13:
    lh $t2, 0x18($a3)
    li $t5, 0x5
    addiu $t3, $t2, 0x20
    sh $t3, 0x18($a3)
    lh $t4, 0x18($a3)
    nop
    slti $at, $t4, 0xA0
    bne $at, $zero, 14f
     nop
    sb $t5, 0x22($a3)
14:
    lbu $v0, 0x22($a3)
    b 17f
     li $at, 0x5
15:
    li $t6, 0x2
    lui $at, %hi(riders+0x8)
    sb $t6, %lo(riders+0x8)($at)
    lbu $v0, 0x22($a3)
    nop
16:
    li $at, 0x5
17:
    bne $v0, $at, 18f
     lui $t7, %hi(riders+0x8)
    lbu $t7, %lo(riders+0x8)($t7)
    li $at, 0x2
    bne $t7, $at, 18f
     nop
    jal ObjectFree
     move $a0, $a3
    b 19f
     lw $ra, 0x14($sp)
18:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(ShopMenuFirstPanelDraw)
    addiu $a1, $a1, %lo(ShopMenuFirstPanelDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
19:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.ShopMenuFirstPanelUpdate_table, "a", @progbits
ShopMenuFirstPanelUpdate_table:
    .word 4b
    .word 7b
    .word 9b
    .word 11b
    .word 13b
    .word 15b

# @routine 8002D294 ShopMenuFirstPanelInit
# WHAT IT DOES: Starts the first entry's panel, right of the screen.
# HOW: Sets the record and hands over to ShopMenuFirstPanelUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.ShopMenuFirstPanelInit, "ax", @progbits
.globl ShopMenuFirstPanelInit
ShopMenuFirstPanelInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x94
    li $t7, -0x48
    li $t8, -0x8
    li $t9, -0x74
    lui $a1, %hi(ShopMenuFirstPanelUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sh $t9, 0x1E($a0)
    sh $zero, 0x20($a0)
    sb $zero, 0x23($a0)
    sb $zero, 0x22($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ShopMenuFirstPanelUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002D2E4 ShopMenuMiddlePanelDraw
# WHAT IT DOES: Draws the picture of a panel between the first and the last,
#   which the shop does not have.
# HOW: The picture is 144 dots square: 16 tiles of 32 dots, two halves down
#   the right side, two along the foot and a corner. It is cut off at the
#   edges of the first panel's place.
# Entry: o, the object. Exit: nothing.
.section .text.ShopMenuMiddlePanelDraw, "ax", @progbits
.globl ShopMenuMiddlePanelDraw
ShopMenuMiddlePanelDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(shop_menu_panel_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(shop_menu_panel_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, 0x20($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, 0x24($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, 0x28($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8002D558 ShopMenuMiddlePanelUpdate
# WHAT IT DOES: Runs the panel of a later entry, which lies over the ones
#   before it.
# HOW: It is down while the cursor is on its entry or below it, else up out
#   of sight, moving 0x24 a frame. At rest it adds to the count that tells
#   the menu everything is still. When the menu closes it goes at once if it
#   is up, else out to the right.
# Entry: o, the object. Exit: nothing.
# @table 800E0F98 ShopMenuMiddlePanelUpdate_table
.section .text.ShopMenuMiddlePanelUpdate, "ax", @progbits
.globl ShopMenuMiddlePanelUpdate
ShopMenuMiddlePanelUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(shop_menu_choice)
    lbu $v0, %lo(shop_menu_choice)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x20($a0)
    b 4f
     andi $v0, $t7, 0xFF
1:
    slt $at, $v0, $v1
2:
    beq $at, $zero, 3f
     nop
    lh $t8, 0x1A($a2)
    li $at, -0x140
    beq $t8, $at, 3f
     li $t9, 0x1
    sb $t9, 0x20($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x20($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x20($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 15f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(ShopMenuMiddlePanelUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(ShopMenuMiddlePanelUpdate_table)($at)
    nop
    jr $t0
     nop
6:
    lh $t1, 0x1A($a2)
    li $t4, -0x140
    addiu $t2, $t1, -0x24
    sh $t2, 0x1A($a2)
    lh $t3, 0x1A($a2)
    nop
    slti $at, $t3, -0x13F
    beq $at, $zero, 7f
     nop
    sh $t4, 0x1A($a2)
    sb $v1, 0x20($a2)
7:
    lbu $v0, 0x20($a2)
    b 16f
     li $at, 0x5
8:
    lh $t5, 0x1A($a2)
    li $t8, -0x48
    addiu $t6, $t5, 0x24
    sh $t6, 0x1A($a2)
    lh $t7, 0x1A($a2)
    nop
    slti $at, $t7, -0x48
    bne $at, $zero, 9f
     nop
    sh $t8, 0x1A($a2)
    sb $v1, 0x20($a2)
9:
    lbu $v0, 0x20($a2)
    b 16f
     li $at, 0x5
10:
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t9, 0x0($v0)
    lui $t1, %hi(riders+0x8)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($v0)
    lbu $t1, %lo(riders+0x8)($t1)
    li $at, 0x1
    bne $t1, $at, 12f
     nop
    lh $t2, 0x1A($a2)
    li $at, -0x140
    bne $t2, $at, 11f
     li $t4, 0x4
    li $t3, 0x5
    b 12f
     sb $t3, 0x20($a2)
11:
    sb $t4, 0x20($a2)
12:
    lbu $v0, 0x20($a2)
    b 16f
     li $at, 0x5
13:
    lh $t5, 0x18($a2)
    li $t8, 0x5
    addiu $t6, $t5, 0x20
    sh $t6, 0x18($a2)
    lh $t7, 0x18($a2)
    nop
    slti $at, $t7, 0xA0
    bne $at, $zero, 14f
     nop
    sb $t8, 0x20($a2)
14:
    lbu $v0, 0x20($a2)
    nop
15:
    li $at, 0x5
16:
    bne $v0, $at, 17f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 18f
     lw $ra, 0x14($sp)
17:
    lui $a1, %hi(ShopMenuMiddlePanelDraw)
    addiu $a1, $a1, %lo(ShopMenuMiddlePanelDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
18:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.ShopMenuMiddlePanelUpdate_table, "a", @progbits
ShopMenuMiddlePanelUpdate_table:
    .word 15b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 15b

# @routine 8002D734 ShopMenuMiddlePanelInit
# WHAT IT DOES: Starts a panel for the second entry, out of sight above.
#   Nothing is known to reach it.
# HOW: Sets the record and hands over to ShopMenuMiddlePanelUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.ShopMenuMiddlePanelInit, "ax", @progbits
.globl ShopMenuMiddlePanelInit
ShopMenuMiddlePanelInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x1
    lui $a1, %hi(ShopMenuMiddlePanelUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x21($a0)
    sb $zero, 0x20($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ShopMenuMiddlePanelUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002D778 ShopMenuLeavePanelDraw
# WHAT IT DOES: Draws the picture of the shop menu's last entry, the way out.
# HOW: The picture is 144 dots square: 16 tiles of 32 dots, two halves down
#   the right side, two along the foot and a corner. It is cut off at the
#   edges of the first panel's place.
# Entry: o, the object. Exit: nothing.
.section .text.ShopMenuLeavePanelDraw, "ax", @progbits
.globl ShopMenuLeavePanelDraw
ShopMenuLeavePanelDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(shop_menu_panel_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(shop_menu_panel_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, -0x2A($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, -0xA($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, -0x6($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x4A($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, -0x2($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8002D9EC ShopMenuLeavePanelUpdate
# WHAT IT DOES: Runs the last entry's panel, a sign that drops and bounces.
# HOW: Down only while the cursor is on the last entry. When it lands it
#   jumps 8 up and back, then half as far each time until that is nothing.
#   When the menu closes it goes right until x is 0x94 and is freed.
# Entry: o, the object. Exit: nothing.
# @table 800E0FB0 ShopMenuLeavePanelUpdate_table
.section .text.ShopMenuLeavePanelUpdate, "ax", @progbits
.globl ShopMenuLeavePanelUpdate
ShopMenuLeavePanelUpdate:
    lui $v1, %hi(shop_menu_choice)
    lbu $v1, %lo(shop_menu_choice)($v1)
    addiu $sp, $sp, -0x18
    li $a1, 0x2
    sw $ra, 0x14($sp)
    bne $a1, $v1, 1f
     move $a2, $a0
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     nop
    lbu $t7, 0x20($a0)
    li $t8, 0x2
    slti $at, $t7, 0x6
    beq $at, $zero, 1f
     andi $v0, $t8, 0xFF
    b 4f
     sb $t8, 0x20($a0)
1:
    lbu $v0, 0x20($a2)
    beq $a1, $v1, 3f
     slti $at, $v0, 0x4
    lh $t9, 0x1A($a2)
    li $at, -0x140
    beq $t9, $at, 2f
     slti $at, $v0, 0x6
    beq $at, $zero, 2f
     li $t0, 0x1
    sb $t0, 0x20($a2)
    b 4f
     andi $v0, $t0, 0xFF
2:
    slti $at, $v0, 0x4
3:
    beq $at, $zero, 4f
     li $v1, 0x3
    sb $v1, 0x20($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x8
    beq $at, $zero, 17f
     li $v1, 0x3
    sll $t1, $v0, 2
    lui $at, %hi(ShopMenuLeavePanelUpdate_table)
    addu $at, $at, $t1
    lw $t1, %lo(ShopMenuLeavePanelUpdate_table)($at)
    nop
    jr $t1
     nop
5:
    lh $t2, 0x1A($a2)
    li $t5, -0x140
    addiu $t3, $t2, -0x24
    sh $t3, 0x1A($a2)
    lh $t4, 0x1A($a2)
    nop
    slti $at, $t4, -0x13F
    beq $at, $zero, 6f
     nop
    sh $t5, 0x1A($a2)
    sb $v1, 0x20($a2)
6:
    lbu $v0, 0x20($a2)
    b 18f
     li $at, 0x5
7:
    lh $t6, 0x1A($a2)
    li $t9, -0x48
    addiu $t7, $t6, 0x24
    sh $t7, 0x1A($a2)
    lh $t8, 0x1A($a2)
    li $t0, 0x6
    slti $at, $t8, -0x48
    bne $at, $zero, 8f
     li $t1, 0x8
    sh $t9, 0x1A($a2)
    sb $t0, 0x20($a2)
    sh $t1, 0x1E($a2)
8:
    lbu $v0, 0x20($a2)
    b 18f
     li $at, 0x5
9:
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t2, 0x0($v0)
    lui $t4, %hi(riders+0x8)
    addiu $t3, $t2, 0x1
    sw $t3, 0x0($v0)
    lbu $t4, %lo(riders+0x8)($t4)
    li $at, 0x1
    bne $t4, $at, 10f
     li $t5, 0x5
    sb $t5, 0x20($a2)
10:
    lbu $v0, 0x20($a2)
    b 18f
     li $at, 0x5
11:
    lh $t6, 0x18($a2)
    lbu $v0, 0x20($a2)
    addiu $t7, $t6, 0x20
    b 17f
     sh $t7, 0x18($a2)
12:
    lh $t8, 0x1A($a2)
    lhu $t9, 0x1E($a2)
    li $t1, 0x7
    subu $t0, $t8, $t9
    sh $t0, 0x1A($a2)
    sb $t1, 0x20($a2)
    b 17f
     andi $v0, $t1, 0xFF
13:
    lhu $v0, 0x1E($a2)
    lh $t2, 0x1A($a2)
    li $t6, 0x6
    addu $t3, $t2, $v0
    sh $t3, 0x1A($a2)
    bgez $v0, 14f
     sra $t4, $v0, 1
    addiu $at, $v0, 0x1
    sra $t4, $at, 1
14:
    andi $t5, $t4, 0xFFFF
    bne $t5, $zero, 15f
     sh $t4, 0x1E($a2)
    b 16f
     sb $v1, 0x20($a2)
15:
    sb $t6, 0x20($a2)
16:
    lbu $v0, 0x20($a2)
    nop
17:
    li $at, 0x5
18:
    bne $v0, $at, 19f
     lui $a0, %hi(front_draw_list)
    lh $t7, 0x18($a2)
    nop
    slti $at, $t7, 0x94
    bne $at, $zero, 19f
     nop
    jal ObjectFree
     move $a0, $a2
    b 20f
     lw $ra, 0x14($sp)
19:
    lui $a1, %hi(ShopMenuLeavePanelDraw)
    addiu $a1, $a1, %lo(ShopMenuLeavePanelDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
20:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.ShopMenuLeavePanelUpdate_table, "a", @progbits
ShopMenuLeavePanelUpdate_table:
    .word 17b
    .word 5b
    .word 7b
    .word 9b
    .word 17b
    .word 11b
    .word 12b
    .word 13b

# @routine 8002DC14 ShopMenuLeavePanelInit
# WHAT IT DOES: Starts the last entry's panel, out of sight above.
# HOW: Sets the record and hands over to ShopMenuLeavePanelUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.ShopMenuLeavePanelInit, "ax", @progbits
.globl ShopMenuLeavePanelInit
ShopMenuLeavePanelInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x2
    lui $a1, %hi(ShopMenuLeavePanelUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x21($a0)
    sb $zero, 0x20($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ShopMenuLeavePanelUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
