# What the screen that checks the Controller Paks shows: a panel for each
# player with the money, the rank and the medals of the game on the pak, a
# window over it that says what the pak was found to be, and the two answers
# to a question.

.set noreorder
.set noat
.set nomacro

# @routine 80015CBC PakPanelsDraw
# WHAT IT DOES: Draws the four panels: the player's number and money.
# HOW: The places of those who do not play are dim, with a picture over them
#   instead of the money.
# Entry: the object. Exit: nothing.
.section .text.PakPanelsDraw, "ax", @progbits
.globl PakPanelsDraw
PakPanelsDraw:
    addiu $sp, $sp, -0x88
    sw $fp, 0x50($sp)
    sw $s6, 0x48($sp)
    sw $s7, 0x4C($sp)
    sw $s3, 0x3C($sp)
    sw $s0, 0x30($sp)
    lui $s6, %hi(loaded_blocks)
    lui $fp, %hi(player_count)
    sw $ra, 0x54($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    addiu $fp, $fp, %lo(player_count)
    addiu $s6, $s6, %lo(loaded_blocks)
    move $s0, $a0
    move $s3, $zero
    addiu $s7, $sp, 0x6C
1:
    lbu $t6, 0x0($fp)
    li $s1, 0x100
    addiu $t7, $t6, -0x1
    slt $at, $t7, $s3
    beq $at, $zero, 2f
     nop
    b 2f
     li $s1, 0x50
2:
    lh $a0, 0x42($s6)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    addiu $s5, $s3, 0x1
    andi $s2, $s5, 0xFF
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0xA
    lh $a0, 0x42($s6)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    addiu $a0, $a0, 0x40
    sll $t0, $a0, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sra $a0, $t0, 16
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0xB
    lh $a0, 0x42($s6)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    addiu $a0, $a0, 0x80
    sll $t4, $a0, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a0, $t4, 16
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0xC
    lui $a1, %hi(D_800E0A80)
    addiu $a1, $a1, %lo(D_800E0A80)
    move $a0, $s7
    jal sprintf
     move $a2, $s5
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    addiu $a0, $a0, 0x32
    addiu $a1, $a1, 0x2
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    sw $s1, 0x10($sp)
    move $a2, $s7
    jal AsciiTextDraw
     move $a3, $zero
    li $at, 0x100
    bne $s1, $at, 3f
     move $a0, $s7
    sll $t2, $s3, 2
    subu $t2, $t2, $s3
    sll $t2, $t2, 5
    addu $t2, $t2, $s3
    sll $t2, $t2, 2
    subu $t2, $t2, $s3
    sll $t2, $t2, 2
    lui $a2, %hi(riders+0xC)
    addu $a2, $a2, $t2
    lw $a2, %lo(riders+0xC)($a2)
    lui $a1, %hi(D_800E0A84)
    jal sprintf
     addiu $a1, $a1, %lo(D_800E0A84)
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    addiu $a0, $a0, 0x44
    addiu $a1, $a1, 0x1B
    sll $t5, $a1, 16
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    sra $a1, $t5, 16
    sw $s1, 0x10($sp)
    move $a2, $s7
    jal AsciiTextDraw
     move $a3, $zero
    b 4f
     li $at, 0x4
3:
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    addiu $a0, $a0, 0x2
    addiu $a1, $a1, 0x14
    sll $t9, $a1, 16
    sll $t7, $a0, 16
    li $t1, 0x20
    li $t2, 0x20
    li $t3, 0xF0
    sw $t3, 0x1C($sp)
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sra $a0, $t7, 16
    sra $a1, $t9, 16
    sw $zero, 0x20($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x90
    li $at, 0x4
4:
    move $s3, $s5
    bne $s5, $at, 1b
     addiu $s0, $s0, 0x2
    lw $ra, 0x54($sp)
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

# @routine 80015F4C PakPanelsUpdate
# WHAT IT DOES: Moves the four panels: in from the corners of the screen, and
#   later the lower two down out of the way.
# HOW: They come in on a slope, 16 steps a frame: one across each step, and
#   one down whenever the sum of the slope passes its width. The state and
#   the places are kept in pak_check_menu, pak_window_x and pak_window_y for the
#   other objects of the screen.
# Entry: the object. Exit: nothing; frees itself and clears scene_signal when
#   that is 99.
.section .text.PakPanelsUpdate, "ax", @progbits
.globl PakPanelsUpdate
PakPanelsUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(pak_panels_state)
    lbu $v0, %lo(pak_panels_state)($v0)
    lbu $a1, 0x30($a0)
    move $a2, $a0
    beq $a1, $v0, 1f
     move $v1, $a1
    andi $a1, $v0, 0xFF
    move $v1, $a1
    sb $v0, 0x30($a0)
1:
    beq $v1, $zero, 2f
     move $t3, $zero
    li $at, 0x1
    beq $v1, $at, 19f
     li $a3, 0x2
    beq $v1, $a3, 17f
     li $at, 0x24
    li $t0, 0x3
    beq $v1, $t0, 19f
     nop
    b 19f
     nop
2:
    li $t5, 0x10
    li $t4, -0x88
    li $t2, 0x4
    li $t1, -0x1
    li $t0, 0x3
    li $a3, 0x2
    move $v0, $zero
3:
    move $a1, $a2
4:
    slti $at, $v0, 0x2
    beq $at, $zero, 5f
     andi $t7, $v0, 0x1
    b 6f
     li $v1, 0x1
5:
    sll $v1, $t1, 16
    sra $t6, $v1, 16
    move $v1, $t6
6:
    beq $t7, $zero, 7f
     li $a0, 0x1
    sll $a0, $t1, 16
    sra $t8, $a0, 16
    b 7f
     move $a0, $t8
7:
    lh $t9, 0x18($a1)
    nop
    addu $t6, $t9, $v1
    bne $v0, $zero, 8f
     sh $t6, 0x18($a1)
    lhu $t7, 0x2C($a2)
    lhu $t8, 0x2A($a2)
    nop
    addu $t9, $t7, $t8
    sh $t9, 0x2C($a2)
8:
    lhu $t6, 0x2C($a2)
    lhu $t7, 0x28($a2)
    sll $v1, $t1, 16
    slt $at, $t6, $t7
    bne $at, $zero, 9f
     nop
    lh $t8, 0x20($a1)
    nop
    addu $t9, $t8, $a0
    bne $v0, $t0, 9f
     sh $t9, 0x20($a1)
    lhu $t6, 0x2C($a2)
    lhu $t7, 0x28($a2)
    nop
    subu $t8, $t6, $t7
    sh $t8, 0x2C($a2)
9:
    bgtz $v0, 10f
     addiu $t6, $v0, 0x1
    b 11f
     li $v1, 0x1
10:
    sra $t9, $v1, 16
    move $v1, $t9
11:
    andi $t7, $t6, 0x1
    beq $t7, $zero, 12f
     li $a0, 0x1
    sll $a0, $t1, 16
    sra $t8, $a0, 16
    b 12f
     move $a0, $t8
12:
    lh $t9, 0x1A($a1)
    nop
    addu $t6, $t9, $v1
    bne $v0, $t1, 13f
     sh $t6, 0x1A($a1)
    lhu $t7, 0x2C($a2)
    lhu $t8, 0x2A($a2)
    nop
    addu $t9, $t7, $t8
    sh $t9, 0x2C($a2)
13:
    lhu $t6, 0x2C($a2)
    lhu $t7, 0x28($a2)
    nop
    slt $at, $t6, $t7
    bne $at, $zero, 14f
     nop
    lh $t8, 0x22($a1)
    nop
    addu $t9, $t8, $a0
    bne $v0, $a3, 14f
     sh $t9, 0x22($a1)
    lhu $t6, 0x2C($a2)
    lhu $t7, 0x28($a2)
    nop
    subu $t8, $t6, $t7
    sh $t8, 0x2C($a2)
14:
    addiu $v0, $v0, 0x2
    bne $v0, $t2, 4b
     addiu $a1, $a1, 0x4
    lh $t9, 0x18($a2)
    addiu $t3, $t3, 0x1
    bne $t4, $t9, 15f
     li $t6, 0x1
    b 16f
     sb $t6, 0x30($a2)
15:
    bne $t3, $t5, 3b
     move $v0, $zero
16:
    lbu $a1, 0x30($a2)
    b 19f
     nop
17:
    lh $t7, 0x22($a2)
    lh $t9, 0x26($a2)
    addiu $t8, $t7, 0x10
    sh $t8, 0x22($a2)
    lh $t7, 0x22($a2)
    addiu $t6, $t9, 0x10
    bne $t7, $at, 18f
     sh $t6, 0x26($a2)
    li $t8, 0x3
    sb $t8, 0x30($a2)
18:
    lbu $a1, 0x30($a2)
    nop
19:
    lui $at, %hi(pak_panels_state)
    sb $a1, %lo(pak_panels_state)($at)
    lh $t9, 0x18($a2)
    lui $at, %hi(pak_window_x)
    sh $t9, %lo(pak_window_x)($at)
    lh $t6, 0x20($a2)
    lui $at, %hi(pak_window_y)
    sh $t6, %lo(pak_window_y)($at)
    lh $t7, 0x1A($a2)
    lui $at, %hi(pak_window_x+0x2)
    sh $t7, %lo(pak_window_x+0x2)($at)
    lh $t8, 0x22($a2)
    lui $at, %hi(pak_window_y+0x2)
    sh $t8, %lo(pak_window_y+0x2)($at)
    lh $t9, 0x1C($a2)
    lui $at, %hi(pak_window_x+0x4)
    sh $t9, %lo(pak_window_x+0x4)($at)
    lh $t6, 0x24($a2)
    lui $at, %hi(pak_window_y+0x4)
    sh $t6, %lo(pak_window_y+0x4)($at)
    lh $t7, 0x1E($a2)
    lui $at, %hi(pak_window_x+0x6)
    sh $t7, %lo(pak_window_x+0x6)($at)
    lh $t8, 0x26($a2)
    lui $at, %hi(pak_window_y+0x6)
    lui $t9, %hi(scene_signal)
    lw $t9, %lo(scene_signal)($t9)
    sh $t8, %lo(pak_window_y+0x6)($at)
    li $at, 0x63
    bne $t9, $at, 20f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    lui $at, %hi(scene_signal)
    b 21f
     sw $zero, %lo(scene_signal)($at)
20:
    lui $a1, %hi(PakPanelsDraw)
    addiu $a1, $a1, %lo(PakPanelsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
21:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001621C PakPanelsInit
# WHAT IT DOES: Sets the four panels up, each off a corner of the screen.
# HOW: Goes on with PakPanelsUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.PakPanelsInit, "ax", @progbits
.globl PakPanelsInit
PakPanelsInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v0, -0x114
    li $v1, -0xA4
    li $a2, 0x48
    li $a3, 0x90
    li $t6, 0x8C
    li $t7, 0x44
    lui $a1, %hi(PakPanelsUpdate)
    sh $v0, 0x18($a0)
    sh $v1, 0x20($a0)
    sh $v0, 0x1A($a0)
    sh $a2, 0x22($a0)
    sh $a3, 0x1C($a0)
    sh $v1, 0x24($a0)
    sh $a3, 0x1E($a0)
    sh $a2, 0x26($a0)
    sh $t6, 0x28($a0)
    sh $t7, 0x2A($a0)
    sb $zero, 0x30($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(PakPanelsUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80016284 PakRanksDraw
# WHAT IT DOES: Draws the rank and the medals of each player's game on the
#   panels.
# HOW: A row of stars, one more than the rank, the last one dim, but three at
#   the most. Under it a mark for each course the rank opens, six to nine, in
#   the colour of the medal, or dim without one.
# Entry: the object. Exit: nothing.
.section .text.PakRanksDraw, "ax", @progbits
.globl PakRanksDraw
PakRanksDraw:
    addiu $sp, $sp, -0x80
    lui $t6, %hi(player_count)
    lbu $t6, %lo(player_count)($t6)
    sw $s6, 0x48($sp)
    move $s6, $a0
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    blez $t6, 15f
     sw $zero, 0x78($sp)
    lui $t7, %hi(pak_findings)
    addiu $t7, $t7, %lo(pak_findings)
    sw $t7, 0x58($sp)
    sw $zero, 0x5C($sp)
1:
    lw $t8, 0x58($sp)
    lw $t0, 0x78($sp)
    lh $t9, 0x0($t8)
    li $at, 0x13
    beq $t9, $at, 14f
     sll $t1, $t0, 4
    subu $t1, $t1, $t0
    sll $t1, $t1, 3
    addu $t1, $t1, $t0
    sll $t1, $t1, 5
    subu $t1, $t1, $t0
    lui $t2, %hi(save_records)
    addiu $t2, $t2, %lo(save_records)
    sll $t1, $t1, 3
    addu $s3, $t1, $t2
    lbu $v0, 0x4C($s3)
    li $at, 0x3
    bne $v0, $at, 2f
     move $s4, $zero
    b 3f
     li $s7, 0x3
2:
    addiu $s7, $v0, 0x1
3:
    blez $s7, 7f
     li $at, 0x1
    lw $t3, 0x5C($sp)
    move $s0, $zero
    addu $s5, $s6, $t3
4:
    lbu $t4, 0x4C($s3)
    addiu $s2, $s4, 0x1
    slt $at, $t4, $s2
    beq $at, $zero, 5f
     lui $a0, %hi(menu_sprites_block)
    b 6f
     li $s1, 0x70
5:
    li $s1, 0x100
6:
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $t5, 0x18($s5)
    lh $t6, 0x28($s6)
    lh $t0, 0x20($s5)
    lh $t1, 0x2A($s6)
    addu $t7, $t5, $t6
    addu $a0, $t7, $s0
    li $t6, 0x9
    addu $a1, $t0, $t1
    sll $t2, $a1, 16
    subu $t7, $t6, $s4
    sll $t8, $a0, 16
    li $t5, 0x20
    li $t4, 0x20
    sw $t4, 0x10($sp)
    sw $t5, 0x14($sp)
    sra $a0, $t8, 16
    sw $t7, 0x20($sp)
    sra $a1, $t2, 16
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x19
    move $s4, $s2
    bne $s2, $s7, 4b
     addiu $s0, $s0, 0x10
    lbu $v0, 0x4C($s3)
    move $s4, $zero
    li $at, 0x1
7:
    bne $v0, $at, 8f
     li $s7, 0x6
    b 10f
     li $s7, 0x7
8:
    li $at, 0x2
    bne $v0, $at, 9f
     li $at, 0x3
    b 10f
     li $s7, 0x8
    li $at, 0x3
9:
    bne $v0, $at, 10f
     nop
    li $s7, 0x9
10:
    blez $s7, 14f
     lui $t0, %hi(save_records)
    lw $t8, 0x78($sp)
    lw $t1, 0x5C($sp)
    sll $t9, $t8, 4
    subu $t9, $t9, $t8
    sll $t9, $t9, 3
    addu $t9, $t9, $t8
    sll $t9, $t9, 5
    subu $t9, $t9, $t8
    sll $t9, $t9, 3
    addiu $t0, $t0, %lo(save_records)
    lui $s3, %hi(course_shown_order)
    addiu $s3, $s3, %lo(course_shown_order)
    addu $fp, $t9, $t0
    move $s2, $zero
    addu $s5, $s6, $t1
11:
    lh $t2, 0x0($s3)
    li $s1, 0x70
    addu $t3, $fp, $t2
    lbu $s0, 0x34($t3)
    lui $a0, %hi(menu_sprites_block)
    beq $s0, $zero, 12f
     nop
    li $s1, 0x100
    b 13f
     addiu $s0, $s0, 0x6
12:
    li $s0, 0x9
13:
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $t4, 0x18($s5)
    lh $t5, 0x2C($s6)
    lh $t9, 0x20($s5)
    lh $t0, 0x2E($s6)
    addu $t6, $t4, $t5
    addu $a0, $t6, $s2
    addiu $a3, $s4, 0x1A
    addu $a1, $t9, $t0
    sll $t1, $a1, 16
    andi $t3, $a3, 0xFFFF
    sll $t7, $a0, 16
    li $t5, 0x20
    li $t4, 0x20
    sw $t4, 0x10($sp)
    sw $t5, 0x14($sp)
    sra $a0, $t7, 16
    move $a3, $t3
    sra $a1, $t1, 16
    sw $s0, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDrawLit
     move $a2, $v0
    addiu $s4, $s4, 0x1
    addiu $s2, $s2, 0xE
    bne $s4, $s7, 11b
     addiu $s3, $s3, 0x2
14:
    lw $t6, 0x78($sp)
    lui $t2, %hi(player_count)
    lbu $t2, %lo(player_count)($t2)
    lw $t8, 0x5C($sp)
    lw $t0, 0x58($sp)
    addiu $t7, $t6, 0x1
    slt $at, $t7, $t2
    addiu $t9, $t8, 0x2
    addiu $t1, $t0, 0x2
    sw $t1, 0x58($sp)
    sw $t9, 0x5C($sp)
    bne $at, $zero, 1b
     sw $t7, 0x78($sp)
15:
    lw $ra, 0x54($sp)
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
     addiu $sp, $sp, 0x80

# @routine 80016560 PakRanksUpdate
# WHAT IT DOES: Keeps the ranks and medals on the panels and has them drawn.
# HOW: Copies the panels' places.
# Entry: the object. Exit: nothing.
.section .text.PakRanksUpdate, "ax", @progbits
.globl PakRanksUpdate
PakRanksUpdate:
    lui $t6, %hi(pak_window_x)
    lh $t6, %lo(pak_window_x)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $t7, %hi(pak_window_y)
    sh $t6, 0x18($a0)
    lh $t7, %lo(pak_window_y)($t7)
    lui $t8, %hi(pak_window_x+0x2)
    sh $t7, 0x20($a0)
    lh $t8, %lo(pak_window_x+0x2)($t8)
    lui $t9, %hi(pak_window_y+0x2)
    sh $t8, 0x1A($a0)
    lh $t9, %lo(pak_window_y+0x2)($t9)
    lui $t0, %hi(pak_window_x+0x4)
    sh $t9, 0x22($a0)
    lh $t0, %lo(pak_window_x+0x4)($t0)
    lui $t1, %hi(pak_window_y+0x4)
    sh $t0, 0x1C($a0)
    lh $t1, %lo(pak_window_y+0x4)($t1)
    lui $t2, %hi(pak_window_x+0x6)
    sh $t1, 0x24($a0)
    lh $t2, %lo(pak_window_x+0x6)($t2)
    lui $t3, %hi(pak_window_y+0x6)
    sh $t2, 0x1E($a0)
    lh $t3, %lo(pak_window_y+0x6)($t3)
    move $a2, $a0
    sh $t3, 0x26($a0)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PakRanksDraw)
    addiu $a1, $a1, %lo(PakRanksDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800165F0 PakRanksInit
# WHAT IT DOES: Sets the ranks and medals up.
# HOW: Goes on with PakRanksUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.PakRanksInit, "ax", @progbits
.globl PakRanksInit
PakRanksInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v0, -0x114
    li $v1, -0xA4
    li $a2, 0x48
    li $a3, 0x90
    li $t6, 0x4
    li $t7, 0x11
    li $t8, 0x2
    li $t9, 0x27
    lui $a1, %hi(PakRanksUpdate)
    sh $v0, 0x18($a0)
    sh $v1, 0x20($a0)
    sh $v0, 0x1A($a0)
    sh $a2, 0x22($a0)
    sh $a3, 0x1C($a0)
    sh $v1, 0x24($a0)
    sh $a3, 0x1E($a0)
    sh $a2, 0x26($a0)
    sh $t6, 0x28($a0)
    sh $t7, 0x2A($a0)
    sh $t8, 0x2C($a0)
    sh $t9, 0x2E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(PakRanksUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80016664 PakWindowsDraw
# WHAT IT DOES: Draws the players' windows with what was found about their
#   paks, and the A button where one is awaited.
# HOW: Two sprites make a window, the text follows from the finding. Only the
#   text fades; the window itself fades with it once the game goes on. A
#   player whose game was loaded has no window.
# Entry: the object. Exit: nothing.
.section .text.PakWindowsDraw, "ax", @progbits
.globl PakWindowsDraw
PakWindowsDraw:
    addiu $sp, $sp, -0x60
    lui $t6, %hi(menu_object_a)
    lui $t7, %hi(player_count)
    lw $t6, %lo(menu_object_a)($t6)
    lbu $t7, %lo(player_count)($t7)
    sw $s6, 0x48($sp)
    sw $s2, 0x38($sp)
    move $s2, $a0
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    move $s6, $zero
    blez $t7, 8f
     sw $t6, 0x58($sp)
    lui $s3, %hi(pak_findings)
    lui $s5, %hi(loaded_blocks)
    addiu $s5, $s5, %lo(loaded_blocks)
    addiu $s3, $s3, %lo(pak_findings)
    move $s4, $zero
    li $fp, 0x5
    li $s7, 0x8
1:
    lh $v0, 0x0($s3)
    nop
    beq $s7, $v0, 7f
     nop
    bne $fp, $v0, 2f
     addu $s0, $s2, $s4
    lhu $s1, 0x28($s0)
    b 3f
     lh $a0, 0x42($s5)
2:
    li $s1, 0x100
    lh $a0, 0x42($s5)
3:
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    addiu $a0, $a0, -0x2
    addiu $a1, $a1, 0xC
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    sw $zero, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x8
    lh $a0, 0x42($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    addiu $a0, $a0, 0x3E
    addiu $a1, $a1, 0xC
    sll $t6, $a1, 16
    sll $t4, $a0, 16
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sra $a0, $t4, 16
    sra $a1, $t6, 16
    sw $zero, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x9
    lh $v0, 0x0($s3)
    li $at, 0xA
    bne $v0, $at, 4f
     sll $t5, $v0, 2
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    lh $t4, 0x28($s0)
    addiu $a0, $a0, 0x2
    addiu $a1, $a1, 0x10
    sll $t2, $a1, 16
    sll $t0, $a0, 16
    lui $a2, %hi(pak_absent_text)
    addiu $a2, $a2, %lo(pak_absent_text)
    sra $a0, $t0, 16
    sra $a1, $t2, 16
    li $a3, 0x7
    jal AsciiTextDraw
     sw $t4, 0x10($sp)
    b 5f
     lh $t2, 0x28($s0)
4:
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    addu $t5, $t5, $v0
    sll $t5, $t5, 2
    lh $t1, 0x28($s0)
    subu $t5, $t5, $v0
    lui $t6, %hi(pak_window_texts)
    addiu $a0, $a0, 0x2
    addiu $a1, $a1, 0x10
    addiu $t6, $t6, %lo(pak_window_texts)
    sll $t5, $t5, 2
    sll $t9, $a1, 16
    sll $t7, $a0, 16
    addu $a2, $t5, $t6
    sra $a0, $t7, 16
    sra $a1, $t9, 16
    sw $zero, 0x14($sp)
    li $a3, 0x1
    jal TextDrawColour
     sw $t1, 0x10($sp)
    lh $t2, 0x28($s0)
5:
    li $at, 0x100
    bne $t2, $at, 7f
     nop
    lw $t3, 0x58($sp)
    nop
    lbu $t4, 0x1E($t3)
    nop
    bne $s7, $t4, 7f
     nop
    lh $v0, 0x0($s3)
    li $at, 0x4
    beq $v0, $at, 6f
     slti $at, $v0, 0x7
    bne $at, $zero, 7f
     li $at, 0x12
    beq $v0, $at, 7f
     lui $t5, %hi(menu_question_step)
    addu $t5, $t5, $s4
    lh $t5, %lo(menu_question_step)($t5)
    nop
    bne $t5, $zero, 7f
     nop
6:
    lh $a0, 0x42($s5)
    jal MemoryAddress
     nop
    lbu $a3, 0x30($s2)
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    slti $t0, $a3, 0x8
    xori $t0, $t0, 0x1
    addiu $a3, $t0, 0x5
    addiu $a0, $a0, 0x70
    addiu $a1, $a1, 0x20
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    andi $t1, $a3, 0xFFFF
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    move $a3, $t1
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
7:
    lui $t4, %hi(player_count)
    lbu $t4, %lo(player_count)($t4)
    addiu $s6, $s6, 0x1
    slt $at, $s6, $t4
    addiu $s4, $s4, 0x2
    bne $at, $zero, 1b
     addiu $s3, $s3, 0x2
8:
    lw $ra, 0x54($sp)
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
     addiu $sp, $sp, 0x60

# @routine 80016948 PakWindowsUpdate
# WHAT IT DOES: Keeps the windows on the panels, and fades a window's text out
#   and in again with a new one when the task asks for it.
# HOW: The state of each is kept in pak_check_menu, through which the task changes
#   it. When the text is dark the new finding takes effect.
# Entry: the object. Exit: nothing; frees itself once every window is closed
#   for good.
.section .text.PakWindowsUpdate, "ax", @progbits
.globl PakWindowsUpdate
PakWindowsUpdate:
    addiu $sp, $sp, -0x30
    sw $s3, 0x24($sp)
    lui $s3, %hi(player_count)
    addiu $s3, $s3, %lo(player_count)
    lbu $t6, 0x0($s3)
    lui $v1, %hi(menu_object_b)
    lw $v1, %lo(menu_object_b)($v1)
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    move $a3, $a0
    blez $t6, 9f
     move $t3, $zero
    lui $t2, %hi(pak_check_menu)
    lui $s1, %hi(pak_findings)
    lui $t4, %hi(pak_check_menu)
    addiu $t4, $t4, %lo(pak_check_menu)
    addiu $s1, $s1, %lo(pak_findings)
    addiu $t2, $t2, %lo(pak_check_menu)
    move $t0, $zero
    move $t1, $v1
    move $v0, $a0
    li $s4, 0x3
    li $s2, 0x100
    li $s0, 0x1
    li $ra, 0x2
    li $t5, 0x1
1:
    lh $t7, 0x18($t1)
    addiu $t3, $t3, 0x1
    sh $t7, 0x18($v0)
    lh $t8, 0x20($t1)
    addiu $t1, $t1, 0x2
    sh $t8, 0x20($v0)
    lbu $a2, 0x31($a0)
    lbu $v1, 0xE($t2)
    addu $t9, $t4, $t0
    beq $v1, $a2, 2f
     move $a1, $a2
    sb $v1, 0x31($a0)
    lhu $t6, 0x12($t9)
    nop
    sh $t6, 0x36($v0)
    lbu $a2, 0x31($a0)
    nop
    move $a1, $a2
2:
    beq $a1, $zero, 7f
     nop
    beq $a1, $t5, 3f
     nop
    beq $a1, $ra, 5f
     nop
    beq $a1, $s4, 7f
     nop
    b 8f
     lbu $t7, 0x0($s3)
3:
    lh $t7, 0x28($v0)
    nop
    addiu $t8, $t7, 0x26
    sh $t8, 0x28($v0)
    lh $t9, 0x28($v0)
    nop
    slti $at, $t9, 0x100
    bne $at, $zero, 4f
     nop
    sh $s2, 0x28($v0)
    sb $zero, 0x31($a0)
4:
    lbu $a2, 0x31($a0)
    b 8f
     lbu $t7, 0x0($s3)
5:
    lh $t6, 0x28($v0)
    nop
    addiu $t7, $t6, -0x26
    sh $t7, 0x28($v0)
    lh $t8, 0x28($v0)
    nop
    bgtz $t8, 6f
     nop
    sh $zero, 0x28($v0)
    sb $s0, 0x31($a0)
    lhu $t9, 0x36($v0)
    addu $t6, $s1, $t0
    sh $t9, 0x0($t6)
6:
    lbu $a2, 0x31($a0)
    nop
7:
    lbu $t7, 0x0($s3)
8:
    addiu $t0, $t0, 0x2
    slt $at, $t3, $t7
    addiu $t2, $t2, 0x1
    addiu $v0, $v0, 0x2
    addiu $a0, $a0, 0x1
    bne $at, $zero, 1b
     sb $a2, 0xD($t2)
9:
    lbu $t8, 0x30($a3)
    li $s4, 0x3
    addiu $t9, $t8, 0x1
    andi $t6, $t9, 0xF
    sb $t6, 0x30($a3)
    lbu $a1, 0x0($s3)
    move $v0, $zero
    blez $a1, 11f
     addu $v1, $a1, $a3
    move $a0, $a3
10:
    lbu $t7, 0x31($a0)
    addiu $a0, $a0, 0x1
    sltu $at, $a0, $v1
    bne $at, $zero, 10b
     addu $v0, $v0, $t7
11:
    multu $a1, $s4
    lui $a1, %hi(PakWindowsDraw)
    lui $a0, %hi(front_draw_list)
    addiu $a0, $a0, %lo(front_draw_list)
    addiu $a1, $a1, %lo(PakWindowsDraw)
    mflo $t8
    bne $v0, $t8, 12f
     nop
    jal ObjectFree
     move $a0, $a3
    b 13f
     lw $ra, 0x2C($sp)
12:
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x2C($sp)
13:
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80016B54 PakWindowsInit
# WHAT IT DOES: Sets the windows up on the panels, open.
# HOW: Goes on with PakWindowsUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.PakWindowsInit, "ax", @progbits
.globl PakWindowsInit
PakWindowsInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v1, -0x114
    li $a1, -0xA4
    li $a2, 0x48
    li $t0, 0x90
    lui $a3, %hi(player_count)
    addiu $a3, $a3, %lo(player_count)
    sh $v1, 0x18($a0)
    sh $a1, 0x20($a0)
    sh $v1, 0x1A($a0)
    sh $a2, 0x22($a0)
    sh $t0, 0x1C($a0)
    sh $a1, 0x24($a0)
    sh $t0, 0x1E($a0)
    sh $a2, 0x26($a0)
    lbu $t6, 0x0($a3)
    move $v1, $a0
    blez $t6, 2f
     move $v0, $zero
    move $a1, $a0
    li $a2, 0x100
1:
    sh $a2, 0x28($v1)
    sb $zero, 0x31($a1)
    lbu $t7, 0x0($a3)
    addiu $v0, $v0, 0x1
    slt $at, $v0, $t7
    addiu $v1, $v1, 0x2
    bne $at, $zero, 1b
     addiu $a1, $a1, 0x1
2:
    lui $a1, %hi(PakWindowsUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(PakWindowsUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80016BE8 PakAnswersDraw
# WHAT IT DOES: Draws the two answers to each player's question and the hand
#   beside the lit one, and passes the answer on when they have gone.
# HOW: The question's step is odd when the first answer is lit. Once the
#   answers are back in the panel the window is told to close and to open
#   with the answer's finding.
# Entry: the object. Exit: nothing; pak_check_menu and menu_question_step.
.section .text.PakAnswersDraw, "ax", @progbits
.globl PakAnswersDraw
PakAnswersDraw:
    addiu $sp, $sp, -0x58
    lui $v0, %hi(menu_object_a)
    lw $v0, %lo(menu_object_a)($v0)
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    lbu $t6, 0x1E($v0)
    li $at, 0x8
    bne $t6, $at, 9f
     lui $t7, %hi(player_count)
    lbu $t7, %lo(player_count)($t7)
    move $s5, $zero
    blez $t7, 9f
     move $s7, $zero
    lui $s6, %hi(pak_check_menu)
    lui $s2, %hi(menu_question_step)
    lui $fp, %hi(loaded_blocks)
    addiu $fp, $fp, %lo(loaded_blocks)
    addiu $s2, $s2, %lo(menu_question_step)
    addiu $s6, $s6, %lo(pak_check_menu)
    move $s1, $a0
1:
    lhu $v0, 0x6($s6)
    lhu $t8, 0x38($s1)
    lui $t9, %hi(pak_findings)
    beq $v0, $t8, 2f
     addiu $t9, $t9, %lo(pak_findings)
    sh $v0, 0x38($s1)
2:
    lh $v0, 0x0($s2)
    nop
    beq $v0, $zero, 7f
     andi $t0, $v0, 0x1
    bne $t0, $zero, 3f
     addu $s4, $s7, $t9
    b 4f
     li $s0, 0x100
3:
    li $s0, 0x60
4:
    lh $a0, 0x42($fp)
    jal MemoryAddress
     nop
    lh $t1, 0x0($s4)
    lh $a0, 0x18($s1)
    lh $a1, 0x28($s1)
    lui $a3, %hi(D_800B5A2F)
    sll $t2, $t1, 1
    addu $a3, $a3, $t2
    lbu $a3, %lo(D_800B5A2F)($a3)
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sw $zero, 0x20($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDrawLit
     move $a2, $v0
    li $at, 0x100
    bne $s0, $at, 5f
     li $s0, 0x100
    b 5f
     li $s0, 0x60
    li $s0, 0x100
5:
    lh $a0, 0x42($fp)
    jal MemoryAddress
     nop
    lh $t5, 0x0($s4)
    lh $a0, 0x18($s1)
    lh $a1, 0x20($s1)
    lui $a3, %hi(D_800B5A2E)
    sll $t6, $t5, 1
    addu $a3, $a3, $t6
    lbu $a3, %lo(D_800B5A2E)($a3)
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sw $zero, 0x20($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDrawLit
     move $a2, $v0
    lh $v0, 0x0($s2)
    li $at, 0x3
    beq $v0, $at, 6f
     li $at, 0x4
    bne $v0, $at, 7f
     nop
6:
    lh $a0, 0x42($fp)
    jal MemoryAddress
     nop
    lh $t1, 0x20($s1)
    lh $t9, 0x0($s2)
    lh $a0, 0x18($s1)
    li $t4, 0x20
    li $t5, 0x20
    sll $t0, $t9, 4
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a1, $t0, $t1
    lhu $t6, 0x40($s1)
    addiu $a1, $a1, -0x30
    sll $t2, $a1, 16
    addiu $t7, $s5, 0x7
    sw $t7, 0x20($sp)
    sra $a1, $t2, 16
    move $a2, $v0
    li $a3, 0x12
    jal SheetSpriteDrawLit
     sw $t6, 0x1C($sp)
    lh $v0, 0x0($s2)
    nop
7:
    lui $v1, %hi(player_count)
    lbu $v1, %lo(player_count)($v1)
    slti $at, $v0, 0x5
    bne $at, $zero, 8f
     addiu $s7, $s7, 0x2
    lh $t8, 0x30($s1)
    li $t0, 0x2
    bne $t8, $zero, 8f
     lui $at, %hi(pak_check_menu+0xE)
    lhu $t9, 0x38($s1)
    addu $at, $at, $s5
    sh $t9, 0x12($s6)
    sb $t0, %lo(pak_check_menu+0xE)($at)
    sh $zero, 0x0($s2)
8:
    addiu $s5, $s5, 0x1
    slt $at, $s5, $v1
    addiu $s6, $s6, 0x2
    addiu $s2, $s2, 0x2
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x2
9:
    lw $ra, 0x54($sp)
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
     addiu $sp, $sp, 0x58

# @routine 80016E40 PakAnswersUpdate
# WHAT IT DOES: Slides the answers out of the panels and back, and lets the
#   hand glow.
# HOW: 8 pixels a frame over 32. The second answer goes all the way, the first
#   one stops 16 earlier.
# Entry: the object. Exit: nothing; menu_question_step goes on to the choice when the
#   answers are out.
.section .text.PakAnswersUpdate, "ax", @progbits
.globl PakAnswersUpdate
PakAnswersUpdate:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    lui $s0, %hi(player_count)
    addiu $s0, $s0, %lo(player_count)
    lbu $t6, 0x0($s0)
    sw $ra, 0x1C($sp)
    move $a2, $a0
    blez $t6, 13f
     move $t0, $zero
    lui $t1, %hi(pak_check_menu)
    lui $a3, %hi(menu_question_step)
    addiu $a3, $a3, %lo(menu_question_step)
    addiu $t1, $t1, %lo(pak_check_menu)
    move $v0, $a0
    li $ra, 0x8
    li $t5, 0x100
    li $t4, 0x20
    li $t3, 0x4
    li $t2, 0x3
1:
    lhu $v1, 0x6($t1)
    lhu $t7, 0x38($v0)
    addiu $t0, $t0, 0x1
    beq $v1, $t7, 2f
     addiu $t1, $t1, 0x2
    sh $v1, 0x38($v0)
2:
    lh $v1, 0x0($a3)
    nop
    beq $v1, $zero, 8f
     nop
    beq $t2, $v1, 8f
     nop
    beq $t3, $v1, 8f
     slti $at, $v1, 0x5
    beq $at, $zero, 3f
     li $a0, -0x1
    b 3f
     li $a0, 0x1
3:
    lh $t8, 0x30($v0)
    sll $a1, $a0, 3
    addu $t9, $t8, $a1
    sh $t9, 0x30($v0)
    lh $v1, 0x30($v0)
    nop
    bne $t4, $v1, 4f
     nop
    lh $t6, 0x0($a3)
    nop
    addiu $t7, $t6, 0x2
    sh $t7, 0x0($a3)
    lh $v1, 0x30($v0)
    sh $zero, 0x48($v0)
    sh $t5, 0x40($v0)
4:
    bne $a1, $ra, 6f
     slti $at, $v1, 0x10
    slti $at, $v1, 0x18
    beq $at, $zero, 5f
     nop
    lh $t8, 0x20($v0)
    nop
    addiu $t9, $t8, 0x8
    sh $t9, 0x20($v0)
5:
    lh $t6, 0x28($v0)
    nop
    addiu $t7, $t6, 0x8
    sh $t7, 0x28($v0)
    lh $v1, 0x0($a3)
    b 8f
     nop
6:
    beq $at, $zero, 7f
     nop
    lh $t8, 0x20($v0)
    nop
    addiu $t9, $t8, -0x8
    sh $t9, 0x20($v0)
7:
    lh $t6, 0x28($v0)
    nop
    addiu $t7, $t6, -0x8
    sh $t7, 0x28($v0)
    lh $v1, 0x0($a3)
    nop
8:
    beq $t2, $v1, 9f
     nop
    bne $t3, $v1, 12f
     nop
9:
    lhu $t8, 0x48($v0)
    nop
    slti $at, $t8, 0x10
    beq $at, $zero, 10f
     nop
    lhu $t9, 0x40($v0)
    nop
    addiu $t6, $t9, -0x9
    b 11f
     sh $t6, 0x40($v0)
10:
    lhu $t7, 0x40($v0)
    nop
    addiu $t8, $t7, 0x9
    sh $t8, 0x40($v0)
11:
    lhu $t9, 0x48($v0)
    nop
    addiu $t6, $t9, 0x1
    andi $t7, $t6, 0x1F
    sh $t7, 0x48($v0)
12:
    lbu $t8, 0x0($s0)
    addiu $a3, $a3, 0x2
    slt $at, $t0, $t8
    bne $at, $zero, 1b
     addiu $v0, $v0, 0x2
13:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PakAnswersDraw)
    addiu $a1, $a1, %lo(PakAnswersDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80017014 PakAnswersInit
# WHAT IT DOES: Sets the answers up inside the four panels.
# HOW: Goes on with PakAnswersUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.PakAnswersInit, "ax", @progbits
.globl PakAnswersInit
PakAnswersInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v0, -0x34
    li $v1, 0x30
    li $a2, -0x70
    li $a3, 0x1C
    lui $a1, %hi(PakAnswersUpdate)
    sh $a2, 0x18($a0)
    sh $v0, 0x20($a0)
    sh $v0, 0x28($a0)
    sh $a2, 0x1A($a0)
    sh $v1, 0x22($a0)
    sh $v1, 0x2A($a0)
    sh $a3, 0x1C($a0)
    sh $v0, 0x24($a0)
    sh $v0, 0x2C($a0)
    sh $a3, 0x1E($a0)
    sh $v1, 0x26($a0)
    sh $v1, 0x2E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(PakAnswersUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
