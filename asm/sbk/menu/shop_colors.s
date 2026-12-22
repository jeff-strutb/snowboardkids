# Changing a board's colour in the shop: two pages of seven colours and the
# three entries under them, and the picture of the chosen colour.

.set noreorder
.set noat
.set nomacro

# @routine 8002EFFC ShopColorListDraw
# WHAT IT DOES: Draws the list of colours: seven entries with their numbers,
#   the three under them, and the cursor.
# HOW: The numbers run on over the pages, 1 to 14, with a blank for a missing
#   ten. The entries are 19 dots apart. The cursor follows the first entry
#   instead of the place where the list stops once the list leaves.
# Entry: o, the object. Exit: nothing.
.section .text.ShopColorListDraw, "ax", @progbits
.globl ShopColorListDraw
ShopColorListDraw:
    addiu $sp, $sp, -0x88
    sw $fp, 0x50($sp)
    sw $s6, 0x48($sp)
    sw $s4, 0x40($sp)
    sw $s7, 0x4C($sp)
    sw $s5, 0x44($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    lui $s4, %hi(shop_color_entry_pictures)
    lui $s6, %hi(shop_color_page)
    lui $fp, %hi(loaded_blocks)
    move $s3, $a0
    sw $ra, 0x54($sp)
    addiu $fp, $fp, %lo(loaded_blocks)
    addiu $s6, $s6, %lo(shop_color_page)
    addiu $s4, $s4, %lo(shop_color_entry_pictures)
    move $s0, $zero
    move $s1, $zero
    move $s2, $a0
    li $s5, 0xA
    li $s7, 0x7
1:
    lh $a0, 0x4E($fp)
    jal MemoryAddress
     nop
    lbu $t9, 0x0($s6)
    lh $t6, 0x2C($s3)
    multu $t9, $s7
    lh $a0, 0x18($s2)
    addu $a1, $t6, $s1
    sll $t7, $a1, 16
    li $t3, 0x20
    li $t4, 0x20
    sra $a1, $t7, 16
    move $a2, $v0
    mflo $t0
    sll $t1, $t0, 1
    addu $t2, $s4, $t1
    lhu $a3, 0x0($t2)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    sw $t4, 0x14($sp)
    jal SheetSpriteDraw
     sw $t3, 0x10($sp)
    lbu $t5, 0x0($s6)
    nop
    multu $t5, $s7
    mflo $t6
    addu $v1, $t6, $s0
    addiu $v1, $v1, 0x1
    div $zero, $v1, $s5
    bne $s5, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $s5, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 3f
     nop
    break 6
3:
    mflo $v0
    bne $v0, $zero, 4f
     nop
    ori $t7, $zero, 0xFFFE
    b 5f
     sh $t7, 0x70($sp)
4:
    sh $v0, 0x70($sp)
5:
    div $zero, $v1, $s5
    ori $t9, $zero, 0xFFFF
    sh $t9, 0x74($sp)
    bne $s5, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $s5, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 7f
     nop
    break 6
7:
    li $t5, 0x100
    addiu $a2, $sp, 0x70
    li $a3, 0x1
    mfhi $t8
    sh $t8, 0x72($sp)
    lh $t2, 0x2C($s3)
    lh $a0, 0x18($s2)
    addu $a1, $t2, $s1
    addiu $a0, $a0, -0x12
    sll $t0, $a0, 16
    sll $t3, $a1, 16
    sra $a1, $t3, 16
    sra $a0, $t0, 16
    jal TextDraw
     sw $t5, 0x10($sp)
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x7
    addiu $s1, $s1, 0x13
    addiu $s4, $s4, 0x2
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    li $s0, 0x7
    li $s1, 0x85
    addiu $s2, $s3, 0xE
8:
    lh $a0, 0x4E($fp)
    jal MemoryAddress
     nop
    lh $t6, 0x2C($s3)
    lh $a0, 0x18($s2)
    addu $a1, $t6, $s1
    sll $t7, $a1, 16
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sra $a1, $t7, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     andi $a3, $s0, 0xFFFF
    addiu $s0, $s0, 0x1
    addiu $s1, $s1, 0x13
    bne $s0, $s5, 8b
     addiu $s2, $s2, 0x2
    lbu $v0, 0x38($s3)
    lui $t1, %hi(shop_color_cursor_hidden)
    beq $v0, $zero, 11f
     lw $ra, 0x54($sp)
    lbu $t1, %lo(shop_color_cursor_hidden)($t1)
    slti $at, $v0, 0x5
    bne $t1, $zero, 11f
     lw $ra, 0x54($sp)
    beq $at, $zero, 9f
     nop
    lh $s0, 0x2E($s3)
    b 10f
     lh $a0, 0x4A($fp)
9:
    lh $s0, 0x18($s3)
    nop
    lh $a0, 0x4A($fp)
10:
    jal MemoryAddress
     nop
    lui $t4, %hi(shop_color_cursor)
    lbu $t4, %lo(shop_color_cursor)($t4)
    lh $t3, 0x2C($s3)
    sll $t5, $t4, 2
    addu $t5, $t5, $t4
    sll $t5, $t5, 2
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sw $zero, 0x18($sp)
    subu $t5, $t5, $t4
    lh $t0, 0x30($s3)
    sll $a0, $s0, 16
    addu $a1, $t3, $t5
    sll $t6, $a1, 16
    sra $t2, $a0, 16
    move $a0, $t2
    sra $a1, $t6, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x12
    jal SheetSpriteDrawLit
     sw $t0, 0x1C($sp)
    lw $ra, 0x54($sp)
11:
    lw $s0, 0x30($sp)
    lw $s1, 0x34($sp)
    lw $s2, 0x38($sp)
    lw $s3, 0x3C($sp)
    lw $s4, 0x40($sp)
    lw $s5, 0x44($sp)
    lw $s6, 0x48($sp)
    lw $s7, 0x4C($sp)
    lw $fp, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 8002F2C8 ShopColorListUpdate
# WHAT IT DOES: Runs the list of colours: in, the cursor, turning the page,
#   out.
# HOW: Its state is kept in a global too, which the menu sets; a change there
#   is taken over first. The entries come in one after the other, every
#   second frame, and the tenth brings the picture of the colour with it. To
#   turn the page the seven colours go out to the left, the page changes, and
#   they come back.
# Entry: o, the object. Exit: nothing.
# @table 800E1000 ShopColorListUpdate_table
.section .text.ShopColorListUpdate, "ax", @progbits
.globl ShopColorListUpdate
ShopColorListUpdate:
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    lui $a1, %hi(shop_color_list_state)
    lbu $a1, %lo(shop_color_list_state)($a1)
    lbu $v0, 0x38($a0)
    move $a3, $a0
    move $a2, $a0
    beq $v0, $a1, 1f
     move $v1, $v0
    andi $v0, $a1, 0xFF
    move $v1, $v0
    sb $a1, 0x38($a0)
1:
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    li $at, 0x3
    lw $a0, 0x20($t6)
    nop
    beq $a0, $at, 2f
     li $at, 0x9
    bne $a0, $at, 3f
2:
     slti $at, $v1, 0x5
    beq $at, $zero, 3f
     li $a0, 0x100
    li $t7, 0x5
    andi $v0, $t7, 0xFF
    sb $t7, 0x38($a3)
    move $v1, $v0
    sh $a0, 0x30($a3)
3:
    sltiu $at, $v1, 0x8
    beq $at, $zero, 35f
     li $a0, 0x100
    sll $t8, $v1, 2
    lui $at, %hi(ShopColorListUpdate_table)
    addu $at, $at, $t8
    lw $t8, %lo(ShopColorListUpdate_table)($at)
    nop
    jr $t8
     nop
4:
    lhu $t9, 0x36($a3)
    move $t0, $zero
    blez $t9, 7f
     move $a1, $zero
    move $v0, $a3
5:
    lh $a0, 0x18($v0)
    lh $t1, 0x2E($a3)
    addiu $t2, $a0, 0x10
    slt $at, $a0, $t1
    beq $at, $zero, 6f
     nop
    sh $t2, 0x18($v0)
    lh $t3, 0x18($v0)
    lh $v1, 0x2E($a3)
    addiu $t0, $t0, 0x1
    slt $at, $t3, $v1
    bne $at, $zero, 6f
     nop
    sh $v1, 0x18($v0)
6:
    lhu $t4, 0x36($a2)
    addiu $a1, $a1, 0x1
    slt $at, $a1, $t4
    bne $at, $zero, 5b
     addiu $v0, $v0, 0x2
7:
    lhu $t5, 0x34($a3)
    nop
    addiu $t7, $t5, 0x1
    andi $t8, $t7, 0x1
    bne $t8, $zero, 8f
     sh $t7, 0x34($a3)
    lhu $v0, 0x36($a3)
    li $v1, 0xA
    slti $at, $v0, 0xA
    beq $at, $zero, 8f
     addiu $t9, $v0, 0x1
    andi $t1, $t9, 0xFFFF
    bne $v1, $t1, 8f
     sh $t9, 0x36($a3)
    lui $a0, %hi(ShopColorPictureInit)
    addiu $a0, $a0, %lo(ShopColorPictureInit)
    move $a1, $zero
    li $a2, 0x63
    sw $a3, 0x28($sp)
    jal ObjectMake
     sw $t0, 0x1C($sp)
    lw $a3, 0x28($sp)
    lw $t0, 0x1C($sp)
    nop
8:
    bne $t0, $zero, 9f
     li $t2, 0x1
    sb $t2, 0x38($a3)
9:
    lbu $v0, 0x38($a3)
    b 35f
     move $v1, $v0
10:
    lh $t3, 0x30($a3)
    li $t6, 0x2
    addiu $t4, $t3, 0x26
    sh $t4, 0x30($a3)
    lh $t5, 0x30($a3)
    nop
    slti $at, $t5, 0x100
    bne $at, $zero, 11f
     nop
    sh $a0, 0x30($a3)
    sb $t6, 0x38($a3)
11:
    lbu $v0, 0x38($a3)
    b 35f
     move $v1, $v0
12:
    lh $t7, 0x18($a3)
    li $a0, 0x3
    addiu $t8, $t7, -0x20
    sh $t8, 0x18($a3)
    lh $t9, 0x18($a3)
    move $a1, $a3
    slti $at, $t9, -0x117
    beq $at, $zero, 13f
     sll $t7, $a0, 1
    li $v1, -0x118
    sh $v1, 0x18($a1)
13:
    lh $t1, 0x1A($a1)
    li $v1, -0x118
    addiu $t2, $t1, -0x20
    sh $t2, 0x1A($a1)
    lh $t3, 0x1A($a1)
    addu $v0, $a3, $t7
    slti $at, $t3, -0x117
    beq $at, $zero, 14f
     nop
    sh $v1, 0x1A($a1)
14:
    lh $t4, 0x1C($a1)
    nop
    addiu $t5, $t4, -0x20
    sh $t5, 0x1C($a1)
    lh $t6, 0x1C($a1)
    nop
    slti $at, $t6, -0x117
    beq $at, $zero, 15f
     nop
    sh $v1, 0x1C($a1)
15:
    lh $t8, 0x18($v0)
    nop
    addiu $t9, $t8, -0x20
    sh $t9, 0x18($v0)
    lh $t1, 0x18($v0)
    nop
    slti $at, $t1, -0x117
    beq $at, $zero, 16f
     nop
    sh $v1, 0x18($v0)
16:
    lh $t2, 0x1A($v0)
    nop
    addiu $t3, $t2, -0x20
    sh $t3, 0x1A($v0)
    lh $t4, 0x1A($v0)
    li $t3, 0x4
    slti $at, $t4, -0x117
    beq $at, $zero, 17f
     nop
    sh $v1, 0x1A($v0)
17:
    lh $t5, 0x1C($v0)
    nop
    addiu $t6, $t5, -0x20
    sh $t6, 0x1C($v0)
    lh $t7, 0x1C($v0)
    nop
    slti $at, $t7, -0x117
    beq $at, $zero, 18f
     nop
    sh $v1, 0x1C($v0)
18:
    lh $t8, 0x1E($v0)
    nop
    addiu $t9, $t8, -0x20
    sh $t9, 0x1E($v0)
    lh $t1, 0x1E($v0)
    nop
    slti $at, $t1, -0x117
    beq $at, $zero, 19f
     nop
    sh $v1, 0x1E($v0)
19:
    lh $t2, 0x18($a3)
    lui $v0, %hi(shop_color_page)
    bne $v1, $t2, 21f
     addiu $v0, $v0, %lo(shop_color_page)
    sb $t3, 0x38($a3)
    lbu $t4, 0x0($v0)
    nop
    addiu $t5, $t4, 0x1
    bgez $t5, 20f
     andi $t6, $t5, 0x1
    beq $t6, $zero, 20f
     nop
    addiu $t6, $t6, -0x2
20:
    sb $t6, 0x0($v0)
21:
    lbu $v0, 0x38($a3)
    b 35f
     move $v1, $v0
22:
    lh $t7, 0x18($a3)
    lh $v1, 0x2E($a3)
    addiu $t8, $t7, 0x20
    sh $t8, 0x18($a3)
    lh $t9, 0x18($a3)
    move $a1, $a3
    slt $at, $t9, $v1
    bne $at, $zero, 23f
     li $a0, 0x3
    sh $v1, 0x18($a1)
23:
    lh $t1, 0x1A($a1)
    sll $t7, $a0, 1
    addiu $t2, $t1, 0x20
    sh $t2, 0x1A($a1)
    lh $t3, 0x1A($a1)
    lh $v1, 0x2E($a3)
    addu $v0, $a3, $t7
    slt $at, $t3, $v1
    bne $at, $zero, 24f
     nop
    sh $v1, 0x1A($a1)
24:
    lh $t4, 0x1C($a1)
    nop
    addiu $t5, $t4, 0x20
    sh $t5, 0x1C($a1)
    lh $t6, 0x1C($a1)
    lh $v1, 0x2E($a3)
    nop
    slt $at, $t6, $v1
    bne $at, $zero, 25f
     nop
    sh $v1, 0x1C($a1)
25:
    lh $t8, 0x18($v0)
    nop
    addiu $t9, $t8, 0x20
    sh $t9, 0x18($v0)
    lh $t1, 0x18($v0)
    lh $v1, 0x2E($a3)
    nop
    slt $at, $t1, $v1
    bne $at, $zero, 26f
     nop
    sh $v1, 0x18($v0)
26:
    lh $t2, 0x1A($v0)
    nop
    addiu $t3, $t2, 0x20
    sh $t3, 0x1A($v0)
    lh $t4, 0x1A($v0)
    lh $v1, 0x2E($a3)
    li $t3, 0x2
    slt $at, $t4, $v1
    bne $at, $zero, 27f
     nop
    sh $v1, 0x1A($v0)
27:
    lh $t5, 0x1C($v0)
    nop
    addiu $t6, $t5, 0x20
    sh $t6, 0x1C($v0)
    lh $t7, 0x1C($v0)
    lh $v1, 0x2E($a3)
    nop
    slt $at, $t7, $v1
    bne $at, $zero, 28f
     nop
    sh $v1, 0x1C($v0)
28:
    lh $t8, 0x1E($v0)
    nop
    addiu $t9, $t8, 0x20
    sh $t9, 0x1E($v0)
    lh $t1, 0x1E($v0)
    lh $v1, 0x2E($a3)
    nop
    slt $at, $t1, $v1
    bne $at, $zero, 29f
     nop
    sh $v1, 0x1E($v0)
    lh $v1, 0x2E($a3)
    nop
29:
    lh $t2, 0x18($a3)
    nop
    bne $v1, $t2, 30f
     nop
    sb $t3, 0x38($a3)
30:
    lbu $v0, 0x38($a3)
    b 35f
     move $v1, $v0
31:
    lh $t4, 0x18($a3)
    lh $t6, 0x1A($a3)
    addiu $t5, $t4, -0x20
    addiu $t7, $t6, -0x20
    sh $t7, 0x1A($a3)
    sh $t5, 0x18($a3)
    li $a0, 0x2
    addiu $v0, $a3, 0x4
    li $v1, 0xA
32:
    lh $t1, 0x1A($v0)
    lh $t3, 0x1C($v0)
    lh $t5, 0x1E($v0)
    lh $t8, 0x18($v0)
    addiu $a0, $a0, 0x4
    addiu $t2, $t1, -0x20
    addiu $t4, $t3, -0x20
    addiu $t6, $t5, -0x20
    addiu $t9, $t8, -0x20
    sh $t6, 0x1E($v0)
    sh $t4, 0x1C($v0)
    sh $t2, 0x1A($v0)
    addiu $v0, $v0, 0x8
    bne $a0, $v1, 32b
     sh $t9, 0x10($v0)
    lh $t7, 0x18($a3)
    li $t8, 0x7
    slti $at, $t7, -0x117
    beq $at, $zero, 33f
     nop
    sb $t8, 0x38($a3)
33:
    lbu $v0, 0x38($a3)
    b 35f
     move $v1, $v0
34:
    lbu $v0, 0x38($a3)
    sh $a0, 0x30($a3)
    sh $zero, 0x32($a3)
    move $v1, $v0
35:
    slti $at, $v1, 0x2
    bne $at, $zero, 38f
     lui $a0, %hi(front_draw_list)
    slti $at, $v1, 0x5
    beq $at, $zero, 38f
     nop
    lhu $t9, 0x32($a3)
    lh $v0, 0x30($a3)
    slti $at, $t9, 0x10
    beq $at, $zero, 36f
     addiu $t2, $v0, 0x9
    addiu $t1, $v0, -0x9
    b 37f
     sh $t1, 0x30($a3)
36:
    sh $t2, 0x30($a3)
37:
    lhu $t3, 0x32($a3)
    lbu $v0, 0x38($a3)
    addiu $t4, $t3, 0x1
    andi $t5, $t4, 0x1F
    sh $t5, 0x32($a3)
38:
    lui $at, %hi(shop_color_list_state)
    sb $v0, %lo(shop_color_list_state)($at)
    lbu $t6, 0x38($a3)
    li $at, 0x7
    bne $t6, $at, 39f
     addiu $a0, $a0, %lo(front_draw_list)
    jal ObjectFree
     move $a0, $a3
    b 40f
     lw $ra, 0x14($sp)
39:
    lui $a1, %hi(ShopColorListDraw)
    addiu $a1, $a1, %lo(ShopColorListDraw)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
40:
    addiu $sp, $sp, 0x28
    jr $ra
     nop
.section .rodata.ShopColorListUpdate_table, "a", @progbits
ShopColorListUpdate_table:
    .word 4b
    .word 10b
    .word 35b
    .word 12b
    .word 22b
    .word 31b
    .word 34b
    .word 35b

# @routine 8002F854 ShopColorListInit
# WHAT IT DOES: Starts the list of colours, all left of the screen.
# HOW: Sets the record and hands over to ShopColorListUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.ShopColorListInit, "ax", @progbits
.globl ShopColorListInit
ShopColorListInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v1, -0xFC
    move $a2, $a0
    sh $v1, 0x18($a0)
    sh $v1, 0x1A($a0)
    li $a0, 0x2
    addiu $v0, $a2, 0x4
    li $a1, 0xA
1:
    addiu $a0, $a0, 0x4
    sh $v1, 0x1A($v0)
    sh $v1, 0x1C($v0)
    sh $v1, 0x1E($v0)
    addiu $v0, $v0, 0x8
    bne $a0, $a1, 1b
     sh $v1, 0x10($v0)
    li $t6, -0x7C
    li $t7, -0x5C
    li $t8, 0x1
    lui $a1, %hi(ShopColorListUpdate)
    sh $t6, 0x2E($a2)
    sh $t7, 0x2C($a2)
    sh $zero, 0x32($a2)
    sh $zero, 0x34($a2)
    sh $t8, 0x36($a2)
    sh $zero, 0x30($a2)
    sb $zero, 0x38($a2)
    addiu $a1, $a1, %lo(ShopColorListUpdate)
    jal ObjectSetUpdate
     move $a0, $a2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002F8DC ShopColorPictureDraw
# WHAT IT DOES: Draws the picture of the colour the cursor is on, in its
#   frame.
# HOW: The picture is 128 by 28 dots, drawn as two halves; below the colours
#   the last one of the page stays. The right half of the frame is mirrored.
# Entry: o, the object. Exit: nothing.
.section .text.ShopColorPictureDraw, "ax", @progbits
.globl ShopColorPictureDraw
ShopColorPictureDraw:
    lui $v0, %hi(shop_color_cursor)
    lbu $v0, %lo(shop_color_cursor)($v0)
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    slti $at, $v0, 0x7
    move $s0, $a0
    beq $at, $zero, 1f
     sw $ra, 0x34($sp)
    lui $t6, %hi(shop_color_page)
    lbu $t6, %lo(shop_color_page)($t6)
    sll $t9, $v0, 1
    sll $t7, $t6, 3
    subu $t7, $t7, $t6
    sll $t8, $t7, 1
    addu $t0, $t8, $t9
    lui $t1, %hi(shop_page_colors)
    addu $t1, $t1, $t0
    lhu $t1, %lo(shop_page_colors)($t1)
    b 2f
     sh $t1, 0x3A($sp)
1:
    lui $t2, %hi(shop_color_page)
    lbu $t2, %lo(shop_color_page)($t2)
    lui $t5, %hi(shop_page_colors+0xC)
    sll $t3, $t2, 3
    subu $t3, $t3, $t2
    sll $t4, $t3, 1
    addu $t5, $t5, $t4
    lhu $t5, %lo(shop_page_colors+0xC)($t5)
    nop
    sh $t5, 0x3A($sp)
2:
    lui $a0, %hi(loaded_blocks+0x1A)
    lh $a0, %lo(loaded_blocks+0x1A)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lhu $a3, 0x3A($sp)
    li $t6, 0x40
    li $t7, 0x1C
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x24($sp)
    sw $t8, 0x20($sp)
    sw $t7, 0x1C($sp)
    sw $t6, 0x18($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawPart
     move $a2, $v0
    lui $a0, %hi(loaded_blocks+0x1A)
    lh $a0, %lo(loaded_blocks+0x1A)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x40
    sll $t0, $a0, 16
    lhu $a3, 0x3A($sp)
    li $t2, 0x1C
    li $t3, 0x40
    li $t4, 0x1C
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x24($sp)
    sw $t5, 0x20($sp)
    sw $t4, 0x1C($sp)
    sw $t3, 0x18($sp)
    sw $t2, 0x14($sp)
    sra $a0, $t0, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawPart
     move $a2, $v0
    lui $a0, %hi(ending_front_block)
    lh $a0, %lo(ending_front_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, -0x1
    sll $t9, $a1, 16
    sll $t7, $a0, 16
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sra $a0, $t7, 16
    sra $a1, $t9, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0xA
    lui $a0, %hi(ending_front_block)
    lh $a0, %lo(ending_front_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x3C
    addiu $a1, $a1, -0x1
    sll $t5, $a1, 16
    sll $t3, $a0, 16
    li $t7, 0x20
    li $t8, 0x20
    li $t9, 0x1
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sra $a0, $t3, 16
    sra $a1, $t5, 16
    sw $zero, 0x1C($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0xB
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8002FAB8 ShopColorPictureUpdate
# WHAT IT DOES: Moves the colour's picture in from the right and out again.
# HOW: To x 4, 0x20 a frame. Leaves when a colour was taken or the player
#   goes back; out of sight it stays one frame more, then is freed.
# Entry: o, the object. Exit: nothing.
.section .text.ShopColorPictureUpdate, "ax", @progbits
.globl ShopColorPictureUpdate
ShopColorPictureUpdate:
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x20($t6)
    li $a1, 0x3
    beq $a1, $v0, 1f
     move $a2, $a0
    li $at, 0x9
    bne $v0, $at, 2f
1:
     li $t7, 0x2
    sb $t7, 0x1C($a2)
2:
    lbu $v1, 0x1C($a2)
    li $at, 0x1
    beq $v1, $zero, 3f
     move $v0, $v1
    beq $v1, $at, 8f
     li $at, 0x2
    beq $v0, $at, 5f
     nop
    beq $v0, $a1, 7f
     li $t7, 0x4
    b 9f
     li $at, 0x4
3:
    lh $t8, 0x18($a2)
    li $t1, 0x4
    addiu $t9, $t8, -0x20
    sh $t9, 0x18($a2)
    lh $t0, 0x18($a2)
    li $t2, 0x1
    slti $at, $t0, 0x5
    beq $at, $zero, 4f
     nop
    sh $t1, 0x18($a2)
    sb $t2, 0x1C($a2)
4:
    lbu $v1, 0x1C($a2)
    b 9f
     li $at, 0x4
5:
    lh $t3, 0x18($a2)
    li $t6, 0x3
    addiu $t4, $t3, 0x20
    sh $t4, 0x18($a2)
    lh $t5, 0x18($a2)
    nop
    slti $at, $t5, 0x90
    bne $at, $zero, 6f
     nop
    sb $t6, 0x1C($a2)
6:
    lbu $v1, 0x1C($a2)
    b 9f
     li $at, 0x4
7:
    sb $t7, 0x1C($a2)
    andi $v1, $t7, 0xFF
8:
    li $at, 0x4
9:
    bne $v1, $at, 10f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 11f
     lw $ra, 0x14($sp)
10:
    lui $a1, %hi(ShopColorPictureDraw)
    addiu $a1, $a1, %lo(ShopColorPictureDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
11:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002FBC8 ShopColorPictureInit
# WHAT IT DOES: Starts the colour's picture, right of the screen.
# HOW: Sets the record and hands over to ShopColorPictureUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.ShopColorPictureInit, "ax", @progbits
.globl ShopColorPictureInit
ShopColorPictureInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x90
    li $t7, 0x44
    lui $a1, %hi(ShopColorPictureUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ShopColorPictureUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
