# The skill menu's pictures, one for each entry. The first stands in a frame;
# the others drop over it as the cursor goes down the entries.

.set noreorder
.set noat
.set nomacro

# @routine 8002980C SkillMenuFirstPanelDraw
# WHAT IT DOES: Draws the skill menu's first panel: its picture and the frame
#   round it.
# HOW: The picture is 144 dots square: 16 tiles of 32 dots, two halves down
#   the right side, two along the foot and a corner. The parts of the frame
#   go round it, the straight ones eight to a side.
# Entry: o, the object. Exit: nothing.
.section .text.SkillMenuFirstPanelDraw, "ax", @progbits
.globl SkillMenuFirstPanelDraw
SkillMenuFirstPanelDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(skill_menu_panel_tiles)
    move $s0, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(skill_menu_panel_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s1, $zero
    move $s2, $zero
1:
    lh $a0, 0x4A($s4)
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
    lh $a0, 0x4A($s4)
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
    lh $a0, 0x4A($s4)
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
    lh $a0, 0x4A($s4)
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
    lh $a0, 0x42($s4)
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
    lh $a0, 0x42($s4)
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
    lh $a0, 0x42($s4)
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
    lh $a0, 0x42($s4)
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
    lh $a0, 0x42($s4)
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
    lh $a0, 0x42($s4)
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
    lh $a0, 0x42($s4)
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
    lh $a0, 0x42($s4)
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

# @routine 80029CE4 SkillMenuFirstPanelUpdate
# WHAT IT DOES: Runs the panel of the first entry, the one with the frame,
#   and makes the captions when it is in place.
# HOW: Comes in from the right 0x20 a frame to x -8. As the cursor passes
#   over its entry it would go up or down, but its number is 0, so it stays
#   down. At rest it adds to the count that tells the menu everything is
#   still. It leaves to the right, then marks the menu as closed and frees
#   itself.
# Entry: o, the object. Exit: nothing.
# @table 800E0EA8 SkillMenuFirstPanelUpdate_table
.section .text.SkillMenuFirstPanelUpdate, "ax", @progbits
.globl SkillMenuFirstPanelUpdate
SkillMenuFirstPanelUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v1, %hi(skill_game)
    lbu $v1, %lo(skill_game)($v1)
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
    lui $at, %hi(SkillMenuFirstPanelUpdate_table)
    addu $at, $at, $t2
    lw $t2, %lo(SkillMenuFirstPanelUpdate_table)($at)
    nop
    jr $t2
     nop
4:
    lh $t3, 0x18($a3)
    lbu $v1, 0x23($a3)
    addiu $t4, $t3, -0x20
    bne $v1, $zero, 5f
     sh $t4, 0x18($a3)
    lui $a0, %hi(SkillMenuHelpBoxInit)
    addiu $a0, $a0, %lo(SkillMenuHelpBoxInit)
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
    lui $a0, %hi(SkillMenuCursorInit)
    addiu $a0, $a0, %lo(SkillMenuCursorInit)
    sw $a3, 0x18($sp)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $at, %hi(menu_object_a)
    lui $a0, %hi(SkillMenuHelpTextInit)
    sw $v0, %lo(menu_object_a)($at)
    addiu $a0, $a0, %lo(SkillMenuHelpTextInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(SkillMenuTitleInit)
    addiu $a0, $a0, %lo(SkillMenuTitleInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(SkillMenuMoneyInit)
    addiu $a0, $a0, %lo(SkillMenuMoneyInit)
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
    lui $a1, %hi(SkillMenuFirstPanelDraw)
    addiu $a1, $a1, %lo(SkillMenuFirstPanelDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
19:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.SkillMenuFirstPanelUpdate_table, "a", @progbits
SkillMenuFirstPanelUpdate_table:
    .word 4b
    .word 7b
    .word 9b
    .word 11b
    .word 13b
    .word 15b

# @routine 80029FB8 SkillMenuFirstPanelInit
# WHAT IT DOES: Starts the first entry's panel, right of the screen.
# HOW: Sets the record and hands over to SkillMenuFirstPanelUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.SkillMenuFirstPanelInit, "ax", @progbits
.globl SkillMenuFirstPanelInit
SkillMenuFirstPanelInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x94
    li $t7, -0x48
    li $t8, -0x8
    li $t9, -0x74
    lui $a1, %hi(SkillMenuFirstPanelUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sh $t9, 0x1E($a0)
    sh $zero, 0x20($a0)
    sb $zero, 0x23($a0)
    sb $zero, 0x22($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SkillMenuFirstPanelUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002A008 SkillMenuSecondPanelDraw
# WHAT IT DOES: Draws the picture of the skill menu's second entry.
# HOW: The picture is 144 dots square: 16 tiles of 32 dots, two halves down
#   the right side, two along the foot and a corner. It is cut off at the
#   edges of the first panel's place.
# Entry: o, the object. Exit: nothing.
.section .text.SkillMenuSecondPanelDraw, "ax", @progbits
.globl SkillMenuSecondPanelDraw
SkillMenuSecondPanelDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(skill_menu_panel_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(skill_menu_panel_tiles)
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

# @routine 8002A27C SkillMenuSecondPanelUpdate
# WHAT IT DOES: Runs the panel of a later entry, which lies over the ones
#   before it.
# HOW: It is down while the cursor is on its entry or below it, else up out
#   of sight, moving 0x24 a frame. At rest it adds to the count that tells
#   the menu everything is still. When the menu closes it goes at once if it
#   is up, else out to the right.
# Entry: o, the object. Exit: nothing.
# @table 800E0EC0 SkillMenuSecondPanelUpdate_table
.section .text.SkillMenuSecondPanelUpdate, "ax", @progbits
.globl SkillMenuSecondPanelUpdate
SkillMenuSecondPanelUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(skill_game)
    lbu $v0, %lo(skill_game)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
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
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 15f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(SkillMenuSecondPanelUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(SkillMenuSecondPanelUpdate_table)($at)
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
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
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
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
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
     sb $t3, 0x1E($a2)
11:
    sb $t4, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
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
    sb $t8, 0x1E($a2)
14:
    lbu $v0, 0x1E($a2)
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
    lui $a1, %hi(SkillMenuSecondPanelDraw)
    addiu $a1, $a1, %lo(SkillMenuSecondPanelDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
18:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.SkillMenuSecondPanelUpdate_table, "a", @progbits
SkillMenuSecondPanelUpdate_table:
    .word 15b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 15b

# @routine 8002A458 SkillMenuSecondPanelInit
# WHAT IT DOES: Starts the second entry's panel, out of sight above.
# HOW: Sets the record and hands over to SkillMenuSecondPanelUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.SkillMenuSecondPanelInit, "ax", @progbits
.globl SkillMenuSecondPanelInit
SkillMenuSecondPanelInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x1
    lui $a1, %hi(SkillMenuSecondPanelUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SkillMenuSecondPanelUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002A49C SkillMenuThirdPanelDraw
# WHAT IT DOES: Draws the picture of the skill menu's third entry.
# HOW: The picture is 144 dots square: 16 tiles of 32 dots, two halves down
#   the right side, two along the foot and a corner. It is cut off at the
#   edges of the first panel's place.
# Entry: o, the object. Exit: nothing.
.section .text.SkillMenuThirdPanelDraw, "ax", @progbits
.globl SkillMenuThirdPanelDraw
SkillMenuThirdPanelDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(skill_menu_panel_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(skill_menu_panel_tiles)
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

# @routine 8002A710 SkillMenuThirdPanelUpdate
# WHAT IT DOES: Runs the panel of a later entry, which lies over the ones
#   before it.
# HOW: It is down while the cursor is on its entry or below it, else up out
#   of sight, moving 0x24 a frame. At rest it adds to the count that tells
#   the menu everything is still. When the menu closes it goes at once if it
#   is up, else out to the right.
# Entry: o, the object. Exit: nothing.
# @table 800E0ED8 SkillMenuThirdPanelUpdate_table
.section .text.SkillMenuThirdPanelUpdate, "ax", @progbits
.globl SkillMenuThirdPanelUpdate
SkillMenuThirdPanelUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(skill_game)
    lbu $v0, %lo(skill_game)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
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
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 15f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(SkillMenuThirdPanelUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(SkillMenuThirdPanelUpdate_table)($at)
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
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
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
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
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
     sb $t3, 0x1E($a2)
11:
    sb $t4, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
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
    sb $t8, 0x1E($a2)
14:
    lbu $v0, 0x1E($a2)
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
    lui $a1, %hi(SkillMenuThirdPanelDraw)
    addiu $a1, $a1, %lo(SkillMenuThirdPanelDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
18:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.SkillMenuThirdPanelUpdate_table, "a", @progbits
SkillMenuThirdPanelUpdate_table:
    .word 15b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 15b

# @routine 8002A8EC SkillMenuThirdPanelInit
# WHAT IT DOES: Starts the third entry's panel, out of sight above.
# HOW: Sets the record and hands over to SkillMenuThirdPanelUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.SkillMenuThirdPanelInit, "ax", @progbits
.globl SkillMenuThirdPanelInit
SkillMenuThirdPanelInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x2
    lui $a1, %hi(SkillMenuThirdPanelUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SkillMenuThirdPanelUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002A930 SkillMenuBackPanelDraw
# WHAT IT DOES: Draws the picture of the skill menu's last entry, the way
#   back.
# HOW: The picture is 144 dots square: 16 tiles of 32 dots, two halves down
#   the right side, two along the foot and a corner. It is cut off at the
#   edges of the first panel's place.
# Entry: o, the object. Exit: nothing.
.section .text.SkillMenuBackPanelDraw, "ax", @progbits
.globl SkillMenuBackPanelDraw
SkillMenuBackPanelDraw:
    addiu $sp, $sp, -0x40
    sw $s4, 0x38($sp)
    sw $s1, 0x2C($sp)
    sw $s3, 0x34($sp)
    sw $s0, 0x28($sp)
    lui $s1, %hi(skill_menu_panel_tiles)
    lui $s4, %hi(loaded_blocks)
    move $s3, $a0
    sw $ra, 0x3C($sp)
    sw $s2, 0x30($sp)
    addiu $s4, $s4, %lo(loaded_blocks)
    addiu $s1, $s1, %lo(skill_menu_panel_tiles)
    move $s0, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $t6, 0x18($s3)
    andi $t7, $s0, 0x3
    lh $t1, 0x1A($s3)
    sll $t8, $t7, 5
    addu $a0, $t6, $t8
    sll $t9, $a0, 16
    sra $t0, $t9, 16
    li $t8, 0x49
    li $t6, 0xA0
    li $t7, 0x100
    lhu $a3, 0x7E($s1)
    sw $t7, 0x14($sp)
    sw $t6, 0x18($sp)
    sw $t8, 0x1C($sp)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x2
    lui $s1, %hi(skill_menu_panel_tiles)
    addiu $s1, $s1, %lo(skill_menu_panel_tiles)
    move $s2, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $t2, 0x1A($s3)
    addiu $a0, $a0, 0x80
    addu $a1, $t2, $s2
    sll $t1, $a1, 16
    sll $t9, $a0, 16
    lhu $a3, 0x9E($s1)
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t9, 16
    sra $a1, $t1, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $t6, 0x18($s3)
    lh $a1, 0x1A($s3)
    addu $a0, $t6, $s2
    addiu $a1, $a1, 0x80
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    lhu $a3, 0xA2($s1)
    li $t1, 0x100
    li $t3, 0xA0
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t3, 0x18($sp)
    sw $t1, 0x14($sp)
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s2, $s2, 0x40
    bne $s2, $s0, 3b
     addiu $s1, $s1, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $a1, 0x1A($s3)
    lui $a3, %hi(skill_menu_panel_tiles+0xA6)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t6, $a1, 16
    sll $t5, $a0, 16
    lhu $a3, %lo(skill_menu_panel_tiles+0xA6)($a3)
    li $t9, 0x100
    li $t0, 0xA0
    li $t2, 0x49
    sw $t2, 0x1C($sp)
    sw $t0, 0x18($sp)
    sw $t9, 0x14($sp)
    sra $a0, $t5, 16
    sra $a1, $t6, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8002AB24 SkillMenuBackPanelUpdate
# WHAT IT DOES: Runs the last entry's panel, a sign that drops and bounces.
# HOW: Down only while the cursor is on the last entry. When it lands it
#   jumps 8 up and back, then half as far each time until that is nothing.
#   Else as the other panels.
# Entry: o, the object. Exit: nothing.
# @table 800E0EF0 SkillMenuBackPanelUpdate_table
.section .text.SkillMenuBackPanelUpdate, "ax", @progbits
.globl SkillMenuBackPanelUpdate
SkillMenuBackPanelUpdate:
    lui $v1, %hi(skill_game)
    lbu $v1, %lo(skill_game)($v1)
    addiu $sp, $sp, -0x18
    li $a1, 0x3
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
    beq $at, $zero, 19f
     li $v1, 0x3
    sll $t1, $v0, 2
    lui $at, %hi(SkillMenuBackPanelUpdate_table)
    addu $at, $at, $t1
    lw $t1, %lo(SkillMenuBackPanelUpdate_table)($at)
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
    b 20f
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
    b 20f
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
    bne $t4, $at, 11f
     nop
    lh $t5, 0x1A($a2)
    li $at, -0x140
    bne $t5, $at, 10f
     li $t7, 0x4
    li $t6, 0x5
    b 11f
     sb $t6, 0x20($a2)
10:
    sb $t7, 0x20($a2)
11:
    lbu $v0, 0x20($a2)
    b 20f
     li $at, 0x5
12:
    lh $t8, 0x18($a2)
    li $t1, 0x5
    addiu $t9, $t8, 0x20
    sh $t9, 0x18($a2)
    lh $t0, 0x18($a2)
    nop
    slti $at, $t0, 0xA0
    bne $at, $zero, 13f
     nop
    sb $t1, 0x20($a2)
13:
    lbu $v0, 0x20($a2)
    b 20f
     li $at, 0x5
14:
    lh $t2, 0x1A($a2)
    lhu $t3, 0x1E($a2)
    li $t5, 0x7
    subu $t4, $t2, $t3
    sh $t4, 0x1A($a2)
    sb $t5, 0x20($a2)
    b 19f
     andi $v0, $t5, 0xFF
15:
    lhu $v0, 0x1E($a2)
    lh $t6, 0x1A($a2)
    li $t0, 0x6
    addu $t7, $t6, $v0
    sh $t7, 0x1A($a2)
    bgez $v0, 16f
     sra $t8, $v0, 1
    addiu $at, $v0, 0x1
    sra $t8, $at, 1
16:
    andi $t9, $t8, 0xFFFF
    bne $t9, $zero, 17f
     sh $t8, 0x1E($a2)
    b 18f
     sb $v1, 0x20($a2)
17:
    sb $t0, 0x20($a2)
18:
    lbu $v0, 0x20($a2)
    nop
19:
    li $at, 0x5
20:
    bne $v0, $at, 21f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 22f
     lw $ra, 0x14($sp)
21:
    lui $a1, %hi(SkillMenuBackPanelDraw)
    addiu $a1, $a1, %lo(SkillMenuBackPanelDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
22:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.SkillMenuBackPanelUpdate_table, "a", @progbits
SkillMenuBackPanelUpdate_table:
    .word 19b
    .word 5b
    .word 7b
    .word 9b
    .word 12b
    .word 19b
    .word 14b
    .word 15b

# @routine 8002AD74 SkillMenuBackPanelInit
# WHAT IT DOES: Starts the last entry's panel, out of sight above. The panel
#   number it sets, 2, is not used.
# HOW: Sets the record and hands over to SkillMenuBackPanelUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.SkillMenuBackPanelInit, "ax", @progbits
.globl SkillMenuBackPanelInit
SkillMenuBackPanelInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x2
    lui $a1, %hi(SkillMenuBackPanelUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x21($a0)
    sb $zero, 0x20($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SkillMenuBackPanelUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
