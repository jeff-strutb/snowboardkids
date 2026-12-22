# What stands round the skill menu's panels: the cursor, the help text, the
# title and the money.

.set noreorder
.set noat
.set nomacro

# @routine 8002ADB8 SkillMenuCursorDraw
# WHAT IT DOES: Draws the menu's cursor on the chosen entry.
# HOW: The entries are 24 dots apart; it is as bright as its glow says.
# Entry: o, the object. Exit: nothing.
.section .text.SkillMenuCursorDraw, "ax", @progbits
.globl SkillMenuCursorDraw
SkillMenuCursorDraw:
    addiu $sp, $sp, -0x30
    sw $a0, 0x30($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x30($sp)
    lui $t7, %hi(skill_game)
    lbu $t7, %lo(skill_game)($t7)
    lh $t6, 0x1A($v1)
    lh $a0, 0x18($v1)
    sll $t8, $t7, 2
    li $t1, 0x20
    li $t2, 0x20
    subu $t8, $t8, $t7
    sll $t8, $t8, 3
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t3, 0x1C($v1)
    addu $a1, $t6, $t8
    sll $t9, $a1, 16
    sra $a1, $t9, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x7
    jal SheetSpriteDrawLit
     sw $t3, 0x1C($sp)
    lw $ra, 0x2C($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 8002AE3C SkillMenuCursorUpdate
# WHAT IT DOES: Runs the menu's cursor: fades it in, lets it glow, takes it
#   out.
# HOW: Its state is kept in a global too, which the menu sets when an entry
#   is picked; a change there is taken over first. The glow goes 9 darker for
#   16 frames and 9 brighter for 16.
# Entry: o, the object. Exit: nothing.
# @table 800E0F10 SkillMenuCursorUpdate_table
.section .text.SkillMenuCursorUpdate, "ax", @progbits
.globl SkillMenuCursorUpdate
SkillMenuCursorUpdate:
    addiu $sp, $sp, -0x18
    lui $a3, %hi(skill_menu_cursor_brightness)
    addiu $a3, $a3, %lo(skill_menu_cursor_brightness)
    sw $ra, 0x14($sp)
    lbu $v0, 0x1E($a0)
    lbu $a1, 0x2($a3)
    move $a2, $a0
    beq $v0, $a1, 1f
     move $v1, $v0
    sb $a1, 0x1E($a0)
    lh $t6, 0x0($a3)
    andi $v0, $a1, 0xFF
    move $v1, $v0
    sh $t6, 0x1C($a0)
1:
    sltiu $at, $v1, 0x5
    beq $at, $zero, 10f
     sll $t7, $v1, 2
    lui $at, %hi(SkillMenuCursorUpdate_table)
    addu $at, $at, $t7
    lw $t7, %lo(SkillMenuCursorUpdate_table)($at)
    nop
    jr $t7
     nop
2:
    lh $t8, 0x1C($a2)
    li $t1, 0x100
    addiu $t9, $t8, 0x26
    sh $t9, 0x1C($a2)
    lh $t0, 0x1C($a2)
    li $t2, 0x1
    slti $at, $t0, 0x100
    bne $at, $zero, 3f
     nop
    sh $t1, 0x1C($a2)
    sb $t2, 0x1E($a2)
3:
    lbu $v0, 0x1E($a2)
    b 10f
     nop
4:
    lbu $t3, 0x1F($a2)
    nop
    slti $at, $t3, 0x10
    beq $at, $zero, 5f
     nop
    lh $t4, 0x1C($a2)
    nop
    addiu $t5, $t4, -0x9
    b 6f
     sh $t5, 0x1C($a2)
5:
    lh $t6, 0x1C($a2)
    nop
    addiu $t7, $t6, 0x9
    sh $t7, 0x1C($a2)
6:
    lbu $t8, 0x1F($a2)
    lbu $v0, 0x1E($a2)
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0x1F
    b 10f
     sb $t0, 0x1F($a2)
7:
    lui $t1, %hi(riders+0x8)
    lbu $t1, %lo(riders+0x8)($t1)
    li $at, 0x1
    bne $t1, $at, 10f
     li $t2, 0x3
    sb $t2, 0x1E($a2)
    b 10f
     andi $v0, $t2, 0xFF
8:
    lh $t3, 0x18($a2)
    li $t6, 0x4
    addiu $t4, $t3, -0x20
    sh $t4, 0x18($a2)
    lh $t5, 0x18($a2)
    nop
    slti $at, $t5, -0xEF
    beq $at, $zero, 9f
     nop
    sb $t6, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    nop
10:
    lui $at, %hi(skill_menu_cursor_state)
    sb $v0, %lo(skill_menu_cursor_state)($at)
    lbu $t7, 0x1E($a2)
    li $at, 0x4
    bne $t7, $at, 11f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 12f
     lw $ra, 0x14($sp)
11:
    lui $a1, %hi(SkillMenuCursorDraw)
    addiu $a1, $a1, %lo(SkillMenuCursorDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
12:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.SkillMenuCursorUpdate_table, "a", @progbits
SkillMenuCursorUpdate_table:
    .word 2b
    .word 4b
    .word 7b
    .word 8b
    .word 10b

# @routine 8002AFB8 SkillMenuCursorInit
# WHAT IT DOES: Starts the menu's cursor, dark.
# HOW: Sets the record and hands over to SkillMenuCursorUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.SkillMenuCursorInit, "ax", @progbits
.globl SkillMenuCursorInit
SkillMenuCursorInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x7C
    li $t7, -0x58
    lui $a1, %hi(SkillMenuCursorUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    sb $zero, 0x1F($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SkillMenuCursorUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002AFF8 SkillMenuHelpTextDraw
# WHAT IT DOES: Draws the help text of the chosen entry of the skill menu.
# HOW: From a table of texts, 70 codes for each entry.
# Entry: o, the object. Exit: nothing.
.section .text.SkillMenuHelpTextDraw, "ax", @progbits
.globl SkillMenuHelpTextDraw
SkillMenuHelpTextDraw:
    lui $t6, %hi(skill_game)
    lbu $t6, %lo(skill_game)($t6)
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $a0, 0x20($sp)
    move $t9, $a0
    sll $t7, $t6, 3
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    lh $t0, 0x1C($t9)
    lui $t8, %hi(skill_menu_help_texts)
    lh $a1, 0x1A($t9)
    lh $a0, 0x18($a0)
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addiu $t8, $t8, %lo(skill_menu_help_texts)
    addu $a2, $t7, $t8
    sw $zero, 0x14($sp)
    li $a3, 0x1
    jal TextDrawColour
     sw $t0, 0x10($sp)
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8002B05C SkillMenuHelpTextUpdate
# WHAT IT DOES: Runs the skill menu's help text.
# HOW: Brightens by 0x26 a frame up to 0x100, waits until the menu says it is
#   closing, then moves 0x20 a frame until it is off the screen and frees
#   itself.
# Entry: o, the object. Exit: nothing.
.section .text.SkillMenuHelpTextUpdate, "ax", @progbits
.globl SkillMenuHelpTextUpdate
SkillMenuHelpTextUpdate:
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
    bne $v1, $at, 8f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 9f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(SkillMenuHelpTextDraw)
    addiu $a1, $a1, %lo(SkillMenuHelpTextDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002B15C SkillMenuHelpTextInit
# WHAT IT DOES: Starts the skill menu's help text, dark.
# HOW: Sets the record and hands over to SkillMenuHelpTextUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.SkillMenuHelpTextInit, "ax", @progbits
.globl SkillMenuHelpTextInit
SkillMenuHelpTextInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x84
    li $t7, 0xC
    lui $a1, %hi(SkillMenuHelpTextUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SkillMenuHelpTextUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002B198 SkillMenuTitleDraw
# WHAT IT DOES: Draws the skill menu's title.
# HOW: One picture, as bright as the fade says.
# Entry: o, the object. Exit: nothing.
.section .text.SkillMenuTitleDraw, "ax", @progbits
.globl SkillMenuTitleDraw
SkillMenuTitleDraw:
    addiu $sp, $sp, -0x30
    sw $a0, 0x30($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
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
    li $a3, 0x2
    jal SheetSpriteDrawLit
     sw $t8, 0x1C($sp)
    lw $ra, 0x2C($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 8002B1FC SkillMenuTitleUpdate
# WHAT IT DOES: Runs the skill menu's title.
# HOW: Brightens by 0x26 a frame up to 0x100, waits until the menu says it is
#   closing, then moves 0x20 a frame until it is off the screen and frees
#   itself.
# Entry: o, the object. Exit: nothing.
.section .text.SkillMenuTitleUpdate, "ax", @progbits
.globl SkillMenuTitleUpdate
SkillMenuTitleUpdate:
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
    lui $a1, %hi(SkillMenuTitleDraw)
    addiu $a1, $a1, %lo(SkillMenuTitleDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002B2FC SkillMenuTitleInit
# WHAT IT DOES: Starts the skill menu's title, dark.
# HOW: Sets the record and hands over to SkillMenuTitleUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.SkillMenuTitleInit, "ax", @progbits
.globl SkillMenuTitleInit
SkillMenuTitleInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x5C
    lui $a1, %hi(SkillMenuTitleUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SkillMenuTitleUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002B338 SkillMenuMoneyDraw
# WHAT IT DOES: Draws the money the player has.
# HOW: A dark box, its heading, and the sum in six places with a G. Left out
#   while the cursor is on the way back.
# Entry: o, the object. Exit: nothing.
.section .text.SkillMenuMoneyDraw, "ax", @progbits
.globl SkillMenuMoneyDraw
SkillMenuMoneyDraw:
    lui $t6, %hi(skill_game)
    lbu $t6, %lo(skill_game)($t6)
    addiu $sp, $sp, -0x58
    sw $s0, 0x30($sp)
    li $at, 0x3
    move $s0, $a0
    beq $t6, $at, 1f
     sw $ra, 0x34($sp)
    lh $a0, 0x18($a0)
    lh $a1, 0x1A($s0)
    li $a2, 0x5000
    jal MenuShadeBoxDraw
     li $a3, 0x4000
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t3, 0x1C($s0)
    addiu $a0, $a0, 0x8
    addiu $a1, $a1, 0x4
    sll $t9, $a1, 16
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    sra $a1, $t9, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x11
    jal SheetSpriteDrawLit
     sw $t3, 0x1C($sp)
    lui $a2, %hi(riders+0xC)
    lw $a2, %lo(riders+0xC)($a2)
    lui $a1, %hi(D_800E0EA0)
    addiu $a1, $a1, %lo(D_800E0EA0)
    jal sprintf
     addiu $a0, $sp, 0x40
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lh $t8, 0x1C($s0)
    addiu $a0, $a0, 0x10
    addiu $a1, $a1, 0x10
    sll $t6, $a1, 16
    sll $t4, $a0, 16
    sra $a0, $t4, 16
    sra $a1, $t6, 16
    addiu $a2, $sp, 0x40
    move $a3, $zero
    jal AsciiTextDraw
     sw $t8, 0x10($sp)
1:
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8002B424 SkillMenuMoneyUpdate
# WHAT IT DOES: Runs the money shown in the skill menu.
# HOW: Brightens by 0x26 a frame up to 0x100, waits until the menu says it is
#   closing, then moves 0x20 a frame until it is off the screen and frees
#   itself.
# Entry: o, the object. Exit: nothing.
.section .text.SkillMenuMoneyUpdate, "ax", @progbits
.globl SkillMenuMoneyUpdate
SkillMenuMoneyUpdate:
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
    lui $a1, %hi(SkillMenuMoneyDraw)
    addiu $a1, $a1, %lo(SkillMenuMoneyDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002B524 SkillMenuMoneyInit
# WHAT IT DOES: Starts the money shown in the skill menu, dark.
# HOW: Sets the record and hands over to SkillMenuMoneyUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.SkillMenuMoneyInit, "ax", @progbits
.globl SkillMenuMoneyInit
SkillMenuMoneyInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x30
    li $t7, 0x40
    lui $a1, %hi(SkillMenuMoneyUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SkillMenuMoneyUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
