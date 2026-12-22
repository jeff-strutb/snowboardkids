# The menu of the skill games (speed, shot, trick) and the way back: its
# column of entries and the box under them for the help text.

.set noreorder
.set noat
.set nomacro

# @routine 80029200 SkillMenuEntriesDraw
# WHAT IT DOES: Draws the menu's entries, the chosen one flashing after it
#   was picked.
# HOW: One picture for each entry that has come in. The chosen
#   one is lit on every odd frame of the 7 after the pick, unless the menu is
#   being left.
# Entry: the object. Exit: nothing.
.section .text.SkillMenuEntriesDraw, "ax", @progbits
.globl SkillMenuEntriesDraw
SkillMenuEntriesDraw:
    addiu $sp, $sp, -0x58
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    sw $a0, 0x54($sp)
    lbu $t6, 0x26($a0)
    move $s4, $a0
    blez $t6, 3f
     move $s0, $zero
    lui $fp, %hi(loaded_blocks)
    lui $s7, %hi(skill_game)
    lui $s6, %hi(menu_cancelled)
    lui $s5, %hi(choice_blink)
    addiu $s5, $s5, %lo(choice_blink)
    addiu $s6, $s6, %lo(menu_cancelled)
    addiu $s7, $s7, %lo(skill_game)
    addiu $fp, $fp, %lo(loaded_blocks)
    move $s2, $zero
    move $s3, $a0
1:
    lbu $v0, 0x0($s5)
    move $s1, $zero
    blez $v0, 2f
     slti $at, $v0, 0x8
    beq $at, $zero, 2f
     nop
    lbu $t7, 0x0($s6)
    nop
    bne $t7, $zero, 2f
     nop
    lbu $t8, 0x0($s7)
    andi $t9, $v0, 0x1
    bne $s0, $t8, 2f
     nop
    beq $t9, $zero, 2f
     nop
    li $s1, 0xFF
2:
    lh $a0, 0x42($fp)
    jal MemoryAddress
     nop
    lh $t0, 0x22($s4)
    lh $a0, 0x18($s3)
    addiu $a3, $s0, 0xD
    addu $a1, $t0, $s2
    sll $t1, $a1, 16
    andi $t3, $a3, 0xFFFF
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    move $a3, $t3
    sra $a1, $t1, 16
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $t6, 0x54($sp)
    addiu $s0, $s0, 0x1
    lbu $t7, 0x26($t6)
    addiu $s2, $s2, 0x18
    slt $at, $s0, $t7
    bne $at, $zero, 1b
     addiu $s3, $s3, 0x2
3:
    lw $ra, 0x4C($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    lw $s5, 0x3C($sp)
    lw $s6, 0x40($sp)
    lw $s7, 0x44($sp)
    lw $fp, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80029344 SkillMenuEntriesUpdate
# WHAT IT DOES: Moves the menu's entries: in one after the other, and out
#   together.
# HOW: Each entry slides 0x10 a frame to x -0x7C. Every second frame another
#   one starts, up to 4. When none moved, the rest of the menu is made. Once
#   the menu closes all go left 0x20 a frame. All five places are moved,
#   though only 4 are used.
# Entry: the object. Exit: nothing.
.section .text.SkillMenuEntriesUpdate, "ax", @progbits
.globl SkillMenuEntriesUpdate
SkillMenuEntriesUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x24($a0)
    move $a3, $a0
    move $t0, $a0
    beq $v1, $zero, 1f
     move $v0, $v1
    li $a0, 0x1
    beq $v1, $a0, 7f
     lui $t7, %hi(riders+0x8)
    li $at, 0x2
    beq $v0, $at, 8f
     li $a0, 0x1
    li $at, 0x3
    beq $v0, $at, 11f
     li $at, 0x3
    b 11f
     li $at, 0x3
1:
    lbu $t6, 0x26($a3)
    move $a1, $zero
    blez $t6, 4f
     move $a0, $zero
    move $v0, $a3
    li $a2, -0x7C
2:
    lh $v1, 0x18($v0)
    nop
    slti $at, $v1, -0x7C
    beq $at, $zero, 3f
     addiu $t7, $v1, 0x10
    sh $t7, 0x18($v0)
    lh $t8, 0x18($v0)
    addiu $a1, $a1, 0x1
    slti $at, $t8, -0x7C
    bne $at, $zero, 3f
     nop
    sh $a2, 0x18($v0)
3:
    lbu $t9, 0x26($t0)
    addiu $a0, $a0, 0x1
    slt $at, $a0, $t9
    bne $at, $zero, 2b
     addiu $v0, $v0, 0x2
4:
    lbu $t1, 0x25($a3)
    li $t6, 0x1
    addiu $t3, $t1, 0x1
    andi $t4, $t3, 0x1
    bne $t4, $zero, 5f
     sb $t3, 0x25($a3)
    lbu $v0, 0x26($a3)
    nop
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     addiu $t5, $v0, 0x1
    sb $t5, 0x26($a3)
5:
    bne $a1, $zero, 6f
     lui $a0, %hi(SkillMenuFirstPanelInit)
    sb $t6, 0x24($a3)
    sw $a3, 0x18($sp)
    addiu $a0, $a0, %lo(SkillMenuFirstPanelInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x5F
    lui $a0, %hi(SkillMenuSecondPanelInit)
    addiu $a0, $a0, %lo(SkillMenuSecondPanelInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x60
    lui $a0, %hi(SkillMenuThirdPanelInit)
    addiu $a0, $a0, %lo(SkillMenuThirdPanelInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x61
    lui $a0, %hi(SkillMenuBackPanelInit)
    addiu $a0, $a0, %lo(SkillMenuBackPanelInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lw $a3, 0x18($sp)
    nop
6:
    lbu $v1, 0x24($a3)
    b 11f
     li $at, 0x3
7:
    lbu $t7, %lo(riders+0x8)($t7)
    li $t8, 0x2
    bne $a0, $t7, 11f
     li $at, 0x3
    sb $t8, 0x24($a3)
    b 10f
     andi $v1, $t8, 0xFF
8:
    lh $t9, 0x18($a3)
    sll $t2, $a0, 1
    addiu $t1, $t9, -0x20
    sh $t1, 0x18($a3)
    addu $v0, $a3, $t2
    lh $t5, 0x1A($v0)
    lh $t7, 0x1C($v0)
    lh $t9, 0x1E($v0)
    lh $t3, 0x18($v0)
    addiu $t6, $t5, -0x20
    addiu $t8, $t7, -0x20
    addiu $t1, $t9, -0x20
    addiu $t4, $t3, -0x20
    sh $t1, 0x1E($v0)
    sh $t8, 0x1C($v0)
    sh $t6, 0x1A($v0)
    sh $t4, 0x18($v0)
    lh $t2, 0x18($a3)
    li $t3, 0x3
    slti $at, $t2, -0x103
    beq $at, $zero, 9f
     nop
    sb $t3, 0x24($a3)
9:
    lbu $v1, 0x24($a3)
    nop
10:
    li $at, 0x3
11:
    bne $v1, $at, 12f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a3
    b 13f
     lw $ra, 0x14($sp)
12:
    lui $a1, %hi(SkillMenuEntriesDraw)
    addiu $a1, $a1, %lo(SkillMenuEntriesDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
13:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80029548 SkillMenuEntriesInit
# WHAT IT DOES: Starts the skill menu's column of entries, all left of the
#   screen.
# HOW: Sets the record and hands over to SkillMenuEntriesUpdate. Only four of the five
#   places are set, as many as there are entries.
# Entry: o, a new object. Exit: nothing.
.section .text.SkillMenuEntriesInit, "ax", @progbits
.globl SkillMenuEntriesInit
SkillMenuEntriesInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v1, -0x104
    li $t6, -0x58
    li $t7, 0x1
    lui $a1, %hi(SkillMenuEntriesUpdate)
    sh $v1, 0x18($a0)
    sh $v1, 0x1A($a0)
    sh $v1, 0x1C($a0)
    sh $v1, 0x1E($a0)
    sh $t6, 0x22($a0)
    sb $zero, 0x25($a0)
    sb $t7, 0x26($a0)
    sb $zero, 0x24($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SkillMenuEntriesUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80029598 SkillMenuHelpBoxDraw
# WHAT IT DOES: Draws the box the help text stands in.
# HOW: Four pictures of 64 by 64 dots, two by two.
# Entry: o, the object. Exit: nothing.
.section .text.SkillMenuHelpBoxDraw, "ax", @progbits
.globl SkillMenuHelpBoxDraw
SkillMenuHelpBoxDraw:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    move $s0, $a0
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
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
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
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
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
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
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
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

# @routine 800296D8 SkillMenuHelpBoxUpdate
# WHAT IT DOES: Moves the help box in from the left and out again.
# HOW: In by 0x20 a frame to x -0x88, still while the menu is open, out by
#   0x20 a frame when it closes.
# Entry: o, the object. Exit: nothing.
.section .text.SkillMenuHelpBoxUpdate, "ax", @progbits
.globl SkillMenuHelpBoxUpdate
SkillMenuHelpBoxUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x1C($a0)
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
    lh $t6, 0x18($a2)
    li $t9, -0x88
    addiu $t7, $t6, 0x20
    sh $t7, 0x18($a2)
    lh $t8, 0x18($a2)
    li $t0, 0x1
    slti $at, $t8, -0x88
    bne $at, $zero, 2f
     nop
    sh $t9, 0x18($a2)
    sb $t0, 0x1C($a2)
2:
    lbu $v1, 0x1C($a2)
    b 7f
     li $at, 0x3
3:
    lbu $t1, %lo(riders+0x8)($t1)
    li $t2, 0x2
    bne $a0, $t1, 7f
     li $at, 0x3
    sb $t2, 0x1C($a2)
    b 6f
     andi $v1, $t2, 0xFF
4:
    lh $t3, 0x18($a2)
    li $t6, 0x3
    addiu $t4, $t3, -0x20
    sh $t4, 0x18($a2)
    lh $t5, 0x18($a2)
    nop
    slti $at, $t5, -0x10D
    beq $at, $zero, 5f
     nop
    sb $t6, 0x1C($a2)
5:
    lbu $v1, 0x1C($a2)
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
    lui $a1, %hi(SkillMenuHelpBoxDraw)
    addiu $a1, $a1, %lo(SkillMenuHelpBoxDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800297D8 SkillMenuHelpBoxInit
# WHAT IT DOES: Starts the help box of the skill menu left of the screen. Its
#   state is 0 already: new objects are cleared.
# HOW: Sets the record and hands over to SkillMenuHelpBoxUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.SkillMenuHelpBoxInit, "ax", @progbits
.globl SkillMenuHelpBoxInit
SkillMenuHelpBoxInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x108
    li $t7, 0x8
    lui $a1, %hi(SkillMenuHelpBoxUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SkillMenuHelpBoxUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
