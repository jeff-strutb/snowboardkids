# The window that saves the game to a Controller Pak: the save as a card
# ("game note"), the heading, the words that say what goes on, and the small
# picture with the choices beside it.

.set noreorder
.set noat
.set nomacro

# @routine 8002B560 SaveWindowCardDraw
# WHAT IT DOES: Draws the save as a card: player 1, the money, how far the
#   courses are open, and a medal for each of them.
# HOW: Three pictures make the card. One mark for each level, up to three,
#   lit when reached; then 6 to 9 courses by level, each dark or in its
#   medal's colour.
# Entry: o, the object. Exit: nothing.
.section .text.SaveWindowCardDraw, "ax", @progbits
.globl SaveWindowCardDraw
SaveWindowCardDraw:
    addiu $sp, $sp, -0x88
    sw $fp, 0x50($sp)
    lui $fp, %hi(loaded_blocks)
    sw $s5, 0x44($sp)
    move $s5, $a0
    addiu $fp, $fp, %lo(loaded_blocks)
    sw $ra, 0x54($sp)
    lh $a0, 0x42($fp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    jal MemoryAddress
     sw $s0, 0x30($sp)
    lh $a0, 0x18($s5)
    lh $a1, 0x1A($s5)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0xA
    lh $a0, 0x42($fp)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s5)
    lh $a1, 0x1A($s5)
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
     li $a3, 0xB
    lh $a0, 0x42($fp)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s5)
    lh $a1, 0x1A($s5)
    addiu $a0, $a0, 0x80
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
     li $a3, 0xC
    li $t6, 0x31
    sb $t6, 0x68($sp)
    sb $zero, 0x69($sp)
    lh $a1, 0x1A($s5)
    lh $a0, 0x18($s5)
    addiu $a1, $a1, 0x2
    addiu $a0, $a0, 0x32
    addiu $s0, $sp, 0x68
    sll $t7, $a0, 16
    sll $t9, $a1, 16
    li $t1, 0x100
    sw $t1, 0x10($sp)
    sra $a1, $t9, 16
    sra $a0, $t7, 16
    move $a2, $s0
    jal AsciiTextDraw
     move $a3, $zero
    lui $a2, %hi(riders+0xC)
    lw $a2, %lo(riders+0xC)($a2)
    lui $a1, %hi(D_800E0F30)
    addiu $a1, $a1, %lo(D_800E0F30)
    jal sprintf
     move $a0, $s0
    lh $a0, 0x18($s5)
    lh $a1, 0x1A($s5)
    addiu $a0, $a0, 0x44
    addiu $a1, $a1, 0x1B
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    li $t6, 0x100
    sw $t6, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    move $a2, $s0
    jal AsciiTextDraw
     move $a3, $zero
    lui $s7, %hi(save_records)
    addiu $s7, $s7, %lo(save_records)
    lbu $v0, 0x4C($s7)
    li $at, 0x3
    bne $v0, $at, 1f
     addiu $s6, $v0, 0x1
    b 1f
     li $s6, 0x3
1:
    blez $s6, 4f
     move $s2, $zero
    move $s0, $zero
    li $s4, 0x9
2:
    lbu $t7, 0x4C($s7)
    addiu $s3, $s2, 0x1
    slt $at, $t7, $s3
    beq $at, $zero, 3f
     li $s1, 0x100
    b 3f
     li $s1, 0x70
3:
    lh $a0, 0x42($fp)
    jal MemoryAddress
     nop
    lh $t8, 0x18($s5)
    lh $a1, 0x1A($s5)
    addu $a0, $t8, $s0
    addiu $a0, $a0, 0x4
    addiu $a1, $a1, 0x11
    sll $t1, $a1, 16
    sll $t9, $a0, 16
    li $t3, 0x20
    li $t4, 0x20
    subu $t5, $s4, $s2
    sw $t5, 0x20($sp)
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sra $a0, $t9, 16
    sra $a1, $t1, 16
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x19
    move $s2, $s3
    bne $s3, $s6, 2b
     addiu $s0, $s0, 0x10
    lbu $v0, 0x4C($s7)
    move $s2, $zero
4:
    li $at, 0x1
    bne $v0, $at, 5f
     li $s6, 0x6
    b 7f
     li $s6, 0x7
5:
    li $at, 0x2
    bne $v0, $at, 6f
     li $at, 0x3
    b 7f
     li $s6, 0x8
    li $at, 0x3
6:
    bne $v0, $at, 7f
     nop
    li $s6, 0x9
7:
    blez $s6, 11f
     move $s3, $zero
    lui $s4, %hi(course_shown_order)
    addiu $s4, $s4, %lo(course_shown_order)
8:
    lh $t6, 0x0($s4)
    li $s1, 0x70
    addu $t7, $s7, $t6
    lbu $s0, 0x34($t7)
    nop
    beq $s0, $zero, 9f
     nop
    li $s1, 0x100
    b 10f
     addiu $s0, $s0, 0x6
9:
    li $s0, 0x9
10:
    lh $a0, 0x42($fp)
    jal MemoryAddress
     nop
    lh $t8, 0x18($s5)
    lh $a1, 0x1A($s5)
    addu $a0, $t8, $s3
    addiu $a0, $a0, 0x4
    addiu $a3, $s2, 0x1A
    addiu $a1, $a1, 0x27
    sll $t1, $a1, 16
    andi $t3, $a3, 0xFFFF
    sll $t9, $a0, 16
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a0, $t9, 16
    move $a3, $t3
    sra $a1, $t1, 16
    sw $s0, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDrawLit
     move $a2, $v0
    addiu $s2, $s2, 0x1
    addiu $s3, $s3, 0xE
    bne $s2, $s6, 8b
     addiu $s4, $s4, 0x2
11:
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

# @routine 8002B8B4 SaveWindowCardUpdate
# WHAT IT DOES: Moves the save card in, makes the rest of the window, and
#   moves the card out at the end.
# HOW: In from the right 0x20 a frame to x -0x44. Leaves when something is
#   being said and the frames after a pick are over.
# Entry: o, the object. Exit: nothing.
.section .text.SaveWindowCardUpdate, "ax", @progbits
.globl SaveWindowCardUpdate
SaveWindowCardUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x1C($a0)
    move $a3, $a0
    beq $v1, $zero, 1f
     move $v0, $v1
    li $at, 0x1
    beq $v1, $at, 3f
     lui $t1, %hi(pak_findings)
    li $at, 0x2
    beq $v0, $at, 4f
     li $at, 0x3
    beq $v0, $at, 7f
     li $at, 0x3
    b 7f
     li $at, 0x3
1:
    lh $t6, 0x18($a3)
    li $t9, -0x44
    addiu $t7, $t6, -0x20
    sh $t7, 0x18($a3)
    lh $t8, 0x18($a3)
    li $t0, 0x1
    slti $at, $t8, -0x43
    beq $at, $zero, 2f
     lui $a0, %hi(SaveWindowPlateInit)
    sh $t9, 0x18($a3)
    sb $t0, 0x1C($a3)
    sw $a3, 0x18($sp)
    addiu $a0, $a0, %lo(SaveWindowPlateInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x62
    lui $at, %hi(menu_object_b)
    lui $a0, %hi(SaveWindowTitleInit)
    sw $v0, %lo(menu_object_b)($at)
    addiu $a0, $a0, %lo(SaveWindowTitleInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lw $a3, 0x18($sp)
    nop
2:
    lbu $v1, 0x1C($a3)
    b 7f
     li $at, 0x3
3:
    lh $t1, %lo(pak_findings)($t1)
    lui $t2, %hi(choice_blink)
    beq $t1, $zero, 7f
     li $at, 0x3
    lbu $t2, %lo(choice_blink)($t2)
    li $at, 0x14
    bne $t2, $at, 6f
     li $t3, 0x2
    sb $t3, 0x1C($a3)
    b 6f
     andi $v1, $t3, 0xFF
4:
    lh $t4, 0x18($a3)
    li $t7, 0x3
    addiu $t5, $t4, -0x20
    sh $t5, 0x18($a3)
    lh $t6, 0x18($a3)
    nop
    slti $at, $t6, -0x117
    beq $at, $zero, 5f
     nop
    sb $t7, 0x1C($a3)
5:
    lbu $v1, 0x1C($a3)
    nop
6:
    li $at, 0x3
7:
    bne $v1, $at, 8f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a3
    b 9f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(SaveWindowCardDraw)
    addiu $a1, $a1, %lo(SaveWindowCardDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002BA00 SaveWindowCardInit
# WHAT IT DOES: Starts the save card, right of the screen.
# HOW: Sets the record and hands over to SaveWindowCardUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.SaveWindowCardInit, "ax", @progbits
.globl SaveWindowCardInit
SaveWindowCardInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x90
    li $t7, -0x20
    lui $a1, %hi(SaveWindowCardUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SaveWindowCardUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002BA38 SaveWindowPlateDraw
# WHAT IT DOES: Draws the plate the words of the save window stand on.
# HOW: Two pictures side by side, as bright as the fade says; none while
#   nothing is said.
# Entry: o, the object. Exit: nothing.
.section .text.SaveWindowPlateDraw, "ax", @progbits
.globl SaveWindowPlateDraw
SaveWindowPlateDraw:
    lui $t6, %hi(pak_findings)
    lh $t6, %lo(pak_findings)($t6)
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    li $at, 0x8
    move $s0, $a0
    beq $t6, $at, 1f
     sw $ra, 0x34($sp)
    lh $t7, 0x1C($a0)
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     sh $t7, 0x3A($sp)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lhu $t4, 0x3A($sp)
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
    sw $zero, 0x18($sp)
    move $a2, $v0
    li $a3, 0x8
    jal SheetSpriteDrawLit
     sw $t4, 0x1C($sp)
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lhu $t1, 0x3A($sp)
    addiu $a0, $a0, 0x3E
    addiu $a1, $a1, 0xC
    sll $t7, $a1, 16
    sll $t5, $a0, 16
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sra $a0, $t5, 16
    sra $a1, $t7, 16
    sw $zero, 0x20($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    li $a3, 0x9
    jal SheetSpriteDrawLit
     sw $t1, 0x1C($sp)
1:
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8002BB24 SaveWindowPlateUpdate
# WHAT IT DOES: Fades the plate in, makes the words on it, and moves it out
#   at the end.
# HOW: Leaves when the window says it is finished and the frames after a pick
#   are over, 0x20 a frame to the left.
# Entry: o, the object. Exit: nothing.
# @table 800E0F34 SaveWindowPlateUpdate_table
.section .text.SaveWindowPlateUpdate, "ax", @progbits
.globl SaveWindowPlateUpdate
SaveWindowPlateUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v0, 0x1F($a0)
    move $a3, $a0
    sltiu $at, $v0, 0x5
    beq $at, $zero, 7f
     sll $t6, $v0, 2
    lui $at, %hi(SaveWindowPlateUpdate_table)
    addu $at, $at, $t6
    lw $t6, %lo(SaveWindowPlateUpdate_table)($at)
    nop
    jr $t6
     nop
1:
    lh $t7, 0x1C($a3)
    li $t0, 0x100
    addiu $t8, $t7, 0x26
    sh $t8, 0x1C($a3)
    lh $t9, 0x1C($a3)
    li $t1, 0x1
    slti $at, $t9, 0x100
    bne $at, $zero, 2f
     lui $a0, %hi(SaveWindowWordsInit)
    sh $t0, 0x1C($a3)
    sb $t1, 0x1F($a3)
    sw $a3, 0x18($sp)
    addiu $a0, $a0, %lo(SaveWindowWordsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $at, %hi(menu_object_c)
    lw $a3, 0x18($sp)
    sw $v0, %lo(menu_object_c)($at)
2:
    lbu $v0, 0x1F($a3)
    b 8f
     li $at, 0x4
3:
    li $t2, 0x2
    sb $t2, 0x1F($a3)
    b 7f
     andi $v0, $t2, 0xFF
4:
    lui $t3, %hi(pak_findings)
    lh $t3, %lo(pak_findings)($t3)
    li $at, 0x5
    bne $t3, $at, 7f
     lui $t4, %hi(choice_blink)
    lbu $t4, %lo(choice_blink)($t4)
    li $at, 0x14
    bne $t4, $at, 7f
     li $t5, 0x3
    sb $t5, 0x1F($a3)
    b 7f
     andi $v0, $t5, 0xFF
5:
    lh $t6, 0x18($a3)
    li $t9, 0x4
    addiu $t7, $t6, -0x20
    sh $t7, 0x18($a3)
    lh $t8, 0x18($a3)
    nop
    slti $at, $t8, -0x117
    beq $at, $zero, 6f
     nop
    sb $t9, 0x1F($a3)
6:
    lbu $v0, 0x1F($a3)
    nop
7:
    li $at, 0x4
8:
    bne $v0, $at, 9f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a3
    b 10f
     lw $ra, 0x14($sp)
9:
    lui $a1, %hi(SaveWindowPlateDraw)
    addiu $a1, $a1, %lo(SaveWindowPlateDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
10:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.SaveWindowPlateUpdate_table, "a", @progbits
SaveWindowPlateUpdate_table:
    .word 1b
    .word 3b
    .word 4b
    .word 5b
    .word 7b

# @routine 8002BC60 SaveWindowPlateInit
# WHAT IT DOES: Starts the plate for the words, dark.
# HOW: Sets the record and hands over to SaveWindowPlateUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.SaveWindowPlateInit, "ax", @progbits
.globl SaveWindowPlateInit
SaveWindowPlateInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x44
    li $t7, -0x1E
    lui $a1, %hi(SaveWindowPlateUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1F($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SaveWindowPlateUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002BC9C SaveWindowWordsDraw
# WHAT IT DOES: Draws what the save window says.
# HOW: A text from a table, 38 codes each. When it asks to insert a Pak or
#   tells of an error, no choices are open and the fade is done, a button
#   blinks beside it, one picture for 8 frames and another for 8.
# Entry: o, the object. Exit: nothing.
.section .text.SaveWindowWordsDraw, "ax", @progbits
.globl SaveWindowWordsDraw
SaveWindowWordsDraw:
    lui $v0, %hi(pak_findings)
    lh $v0, %lo(pak_findings)($v0)
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    li $at, 0x8
    move $s0, $a0
    beq $v0, $at, 2f
     sw $ra, 0x2C($sp)
    sll $t6, $v0, 2
    addu $t6, $t6, $v0
    sll $t6, $t6, 2
    lh $t8, 0x1C($s0)
    subu $t6, $t6, $v0
    lui $t7, %hi(save_window_texts)
    lh $a0, 0x18($a0)
    lh $a1, 0x1A($s0)
    addiu $t7, $t7, %lo(save_window_texts)
    sll $t6, $t6, 2
    addu $a2, $t6, $t7
    sw $zero, 0x14($sp)
    li $a3, 0x1
    jal TextDrawColour
     sw $t8, 0x10($sp)
    lui $v0, %hi(pak_findings)
    lh $v0, %lo(pak_findings)($v0)
    li $at, 0x4
    beq $v0, $at, 1f
     lui $t9, %hi(menu_question_step)
    slti $at, $v0, 0x7
    bne $at, $zero, 3f
     lw $ra, 0x2C($sp)
1:
    lh $t9, %lo(menu_question_step)($t9)
    nop
    bne $t9, $zero, 3f
     lw $ra, 0x2C($sp)
    lh $t0, 0x1C($s0)
    li $at, 0x100
    bne $t0, $at, 2f
     lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lbu $a3, 0x21($s0)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    slti $t5, $a3, 0x8
    xori $t5, $t5, 0x1
    addiu $a3, $t5, 0x5
    addiu $a0, $a0, 0x70
    addiu $a1, $a1, 0x10
    sll $t3, $a1, 16
    sll $t1, $a0, 16
    andi $t6, $a3, 0xFFFF
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    move $a3, $t6
    sra $a0, $t1, 16
    sra $a1, $t3, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
2:
    lw $ra, 0x2C($sp)
3:
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8002BDAC SaveWindowWordsUpdate
# WHAT IT DOES: Runs the words: fades them out and the next ones in, and
#   takes them away when saving is over.
# HOW: Its state is kept in a global too, which the choices set; a change
#   there is taken over first. When the old words are dark the new ones take
#   their place and the choices are closed.
# Entry: o, the object. Exit: nothing.
# @table 800E0F48 SaveWindowWordsUpdate_table
.section .text.SaveWindowWordsUpdate, "ax", @progbits
.globl SaveWindowWordsUpdate
SaveWindowWordsUpdate:
    addiu $sp, $sp, -0x18
    lui $a3, %hi(save_window_words_state)
    addiu $a3, $a3, %lo(save_window_words_state)
    sw $ra, 0x14($sp)
    lbu $v0, 0x20($a0)
    lbu $a1, 0x0($a3)
    move $a2, $a0
    beq $v0, $a1, 1f
     move $v1, $v0
    sb $a1, 0x20($a0)
    lh $t6, 0x2($a3)
    andi $v0, $a1, 0xFF
    sh $t6, 0x1C($a0)
    lhu $t7, 0x4($a3)
    move $v1, $v0
    sh $t7, 0x1E($a0)
1:
    sltiu $at, $v1, 0x5
    beq $at, $zero, 10f
     sll $t8, $v1, 2
    lui $at, %hi(SaveWindowWordsUpdate_table)
    addu $at, $at, $t8
    lw $t8, %lo(SaveWindowWordsUpdate_table)($at)
    nop
    jr $t8
     nop
2:
    li $t9, 0x1
    sb $t9, 0x20($a2)
    b 10f
     andi $v0, $t9, 0xFF
3:
    lui $t0, %hi(pak_findings)
    lh $t0, %lo(pak_findings)($t0)
    li $at, 0x5
    bne $t0, $at, 10f
     lui $t1, %hi(choice_blink)
    lbu $t1, %lo(choice_blink)($t1)
    li $at, 0x14
    bne $t1, $at, 10f
     li $t2, 0x4
    sb $t2, 0x20($a2)
    b 10f
     andi $v0, $t2, 0xFF
4:
    lh $t3, 0x1C($a2)
    li $t6, 0x100
    addiu $t4, $t3, 0x26
    sh $t4, 0x1C($a2)
    lh $t5, 0x1C($a2)
    li $t7, 0x1
    slti $at, $t5, 0x100
    bne $at, $zero, 5f
     nop
    sh $t6, 0x1C($a2)
    sb $t7, 0x20($a2)
5:
    lbu $v0, 0x20($a2)
    b 11f
     lbu $t7, 0x21($a2)
6:
    lh $t8, 0x1C($a2)
    li $t1, 0x2
    addiu $t9, $t8, -0x26
    sh $t9, 0x1C($a2)
    lh $t0, 0x1C($a2)
    lui $at, %hi(menu_question_step)
    bgtz $t0, 7f
     nop
    sh $zero, 0x1C($a2)
    sb $t1, 0x20($a2)
    sh $zero, %lo(menu_question_step)($at)
    lhu $t2, 0x1E($a2)
    lui $at, %hi(pak_findings)
    sh $t2, %lo(pak_findings)($at)
7:
    lbu $v0, 0x20($a2)
    b 11f
     lbu $t7, 0x21($a2)
8:
    lh $t3, 0x18($a2)
    li $t6, 0x5
    addiu $t4, $t3, -0x20
    sh $t4, 0x18($a2)
    lh $t5, 0x18($a2)
    nop
    slti $at, $t5, -0x117
    beq $at, $zero, 9f
     nop
    sb $t6, 0x20($a2)
9:
    lbu $v0, 0x20($a2)
    nop
10:
    lbu $t7, 0x21($a2)
11:
    lui $at, %hi(save_window_words_state)
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xF
    sb $t9, 0x21($a2)
    sb $v0, %lo(save_window_words_state)($at)
    lbu $t0, 0x20($a2)
    li $at, 0x5
    bne $t0, $at, 12f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 13f
     lw $ra, 0x14($sp)
12:
    lui $a1, %hi(SaveWindowWordsDraw)
    addiu $a1, $a1, %lo(SaveWindowWordsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
13:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.SaveWindowWordsUpdate_table, "a", @progbits
SaveWindowWordsUpdate_table:
    .word 2b
    .word 3b
    .word 4b
    .word 6b
    .word 8b

# @routine 8002BF54 SaveWindowWordsInit
# WHAT IT DOES: Starts the words of the save window at full brightness, in
#   the global state too.
# HOW: Sets the record and hands over to SaveWindowWordsUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.SaveWindowWordsInit, "ax", @progbits
.globl SaveWindowWordsInit
SaveWindowWordsInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v0, 0x100
    li $t6, -0x42
    li $t7, -0xE
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $v0, 0x1C($a0)
    lui $at, %hi(save_window_words_brightness)
    sh $v0, %lo(save_window_words_brightness)($at)
    lui $a1, %hi(SaveWindowWordsUpdate)
    sb $zero, 0x20($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SaveWindowWordsUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002BF9C SaveWindowChoicesDraw
# WHAT IT DOES: Draws the two choices of the save window with the cursor, and
#   when they have shut after a pick sets what comes next.
# HOW: The picture the cursor is on is full bright, the other one dark. The
#   cursor is on the upper choice in state 3 and on the lower in 4. Shut again,
#   the words are told to fade to the answer; answer 0 leaves them as they
#   are, and the window says 0 at once.
# Entry: o, the choices. Exit: the state of the words, pak_findings and
#   menu_question_step.
.section .text.SaveWindowChoicesDraw, "ax", @progbits
.globl SaveWindowChoicesDraw
SaveWindowChoicesDraw:
    lui $v0, %hi(menu_question_step)
    lh $v0, %lo(menu_question_step)($v0)
    addiu $sp, $sp, -0x48
    sw $s0, 0x30($sp)
    move $s0, $a0
    beq $v0, $zero, 6f
     sw $ra, 0x34($sp)
    andi $t6, $v0, 0x1
    bne $t6, $zero, 1f
     lui $a0, %hi(menu_sprites_block)
    b 2f
     li $v1, 0x100
1:
    li $v1, 0x60
2:
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     sh $v1, 0x3E($sp)
    lui $t7, %hi(pak_findings)
    lh $t7, %lo(pak_findings)($t7)
    lh $a0, 0x18($s0)
    lh $a1, 0x1C($s0)
    lui $a3, %hi(save_window_choice_pictures+0x1)
    sll $t8, $t7, 1
    lhu $v1, 0x3E($sp)
    addu $a3, $a3, $t8
    lbu $a3, %lo(save_window_choice_pictures+0x1)($a3)
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     sw $v1, 0x1C($sp)
    lhu $v1, 0x3E($sp)
    li $at, 0x100
    bne $v1, $at, 3f
     lui $a0, %hi(menu_sprites_block)
    b 4f
     li $v1, 0x60
3:
    li $v1, 0x100
4:
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     sh $v1, 0x3E($sp)
    lui $t1, %hi(pak_findings)
    lh $t1, %lo(pak_findings)($t1)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lui $a3, %hi(save_window_choice_pictures)
    sll $t2, $t1, 1
    lhu $v1, 0x3E($sp)
    addu $a3, $a3, $t2
    lbu $a3, %lo(save_window_choice_pictures)($a3)
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     sw $v1, 0x1C($sp)
    lui $v0, %hi(menu_question_step)
    lh $v0, %lo(menu_question_step)($v0)
    li $at, 0x3
    beq $v0, $at, 5f
     lui $a0, %hi(menu_sprites_block)
    li $at, 0x4
    bne $v0, $at, 7f
     slti $at, $v0, 0x5
5:
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $t7, 0x1A($s0)
    lui $t5, %hi(menu_question_step)
    lh $t5, %lo(menu_question_step)($t5)
    lh $a0, 0x18($s0)
    li $t0, 0x20
    li $t1, 0x20
    sll $t6, $t5, 4
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a1, $t6, $t7
    lhu $t2, 0x22($s0)
    addiu $a1, $a1, -0x30
    sll $t8, $a1, 16
    li $t3, 0x7
    sw $t3, 0x20($sp)
    sra $a1, $t8, 16
    move $a2, $v0
    li $a3, 0x12
    jal SheetSpriteDrawLit
     sw $t2, 0x1C($sp)
    lui $v0, %hi(menu_question_step)
    lh $v0, %lo(menu_question_step)($v0)
    nop
6:
    slti $at, $v0, 0x5
7:
    bne $at, $zero, 9f
     lw $ra, 0x34($sp)
    lh $t4, 0x1E($s0)
    lui $v0, %hi(save_window_words_state)
    bne $t4, $zero, 8f
     addiu $v0, $v0, %lo(save_window_words_state)
    lhu $t5, 0x20($s0)
    lui $at, %hi(save_window_words_next)
    sh $t5, %lo(save_window_words_next)($at)
    li $t6, 0x3
    sb $t6, 0x0($v0)
    lui $at, %hi(menu_question_step)
    sh $zero, %lo(menu_question_step)($at)
    lhu $t7, 0x20($s0)
    li $t8, 0x100
    bne $t7, $zero, 8f
     li $t9, 0x1
    sh $t8, 0x2($v0)
    sb $t9, 0x0($v0)
    lhu $t0, 0x20($s0)
    lui $at, %hi(pak_findings)
    sh $t0, %lo(pak_findings)($at)
8:
    lw $ra, 0x34($sp)
9:
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8002C18C SaveWindowChoicesUpdate
# WHAT IT DOES: Opens and shuts the two choices of the save window and lets
#   the cursor glow.
# HOW: They move apart 8 a frame below state 5 and together from state 5 on;
#   the lower one moves the whole way, the upper one only part of it. Fully
#   open, the state goes up by 2 and the cursor may move.
# Entry: o, the object. Exit: nothing.
.section .text.SaveWindowChoicesUpdate, "ax", @progbits
.globl SaveWindowChoicesUpdate
SaveWindowChoicesUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(save_window_answer)
    lhu $v0, %lo(save_window_answer)($v0)
    lhu $t6, 0x20($a0)
    move $a2, $a0
    beq $t6, $v0, 1f
     lui $a1, %hi(menu_question_step)
    sh $v0, 0x20($a0)
1:
    addiu $a1, $a1, %lo(menu_question_step)
    lh $v0, 0x0($a1)
    li $at, 0x3
    beq $v0, $zero, 7f
     nop
    beq $v0, $at, 7f
     li $at, 0x4
    beq $v0, $at, 7f
     slti $at, $v0, 0x5
    beq $at, $zero, 2f
     li $v1, -0x1
    b 2f
     li $v1, 0x1
2:
    lh $t7, 0x1E($a2)
    sll $a0, $v1, 3
    addu $t8, $t7, $a0
    sh $t8, 0x1E($a2)
    lh $v0, 0x1E($a2)
    li $at, 0x20
    bne $v0, $at, 3f
     li $at, 0x8
    lh $t9, 0x0($a1)
    li $t1, 0x100
    addiu $t0, $t9, 0x2
    sh $t0, 0x0($a1)
    lh $v0, 0x1E($a2)
    sh $zero, 0x24($a2)
    sh $t1, 0x22($a2)
    li $at, 0x8
3:
    bne $a0, $at, 5f
     slti $at, $v0, 0x18
    beq $at, $zero, 4f
     nop
    lh $t2, 0x1A($a2)
    nop
    addiu $t3, $t2, 0x8
    sh $t3, 0x1A($a2)
4:
    lh $t4, 0x1C($a2)
    lui $v0, %hi(menu_question_step)
    addiu $t5, $t4, 0x8
    sh $t5, 0x1C($a2)
    lh $v0, %lo(menu_question_step)($v0)
    b 8f
     li $at, 0x3
5:
    slti $at, $v0, 0x10
    beq $at, $zero, 6f
     nop
    lh $t6, 0x1A($a2)
    nop
    addiu $t7, $t6, -0x8
    sh $t7, 0x1A($a2)
6:
    lh $t8, 0x1C($a2)
    lui $v0, %hi(menu_question_step)
    addiu $t9, $t8, -0x8
    sh $t9, 0x1C($a2)
    lh $v0, %lo(menu_question_step)($v0)
    nop
7:
    li $at, 0x3
8:
    beq $v0, $at, 9f
     lui $a0, %hi(front_draw_list)
    li $at, 0x4
    bne $v0, $at, 12f
     nop
9:
    lhu $t0, 0x24($a2)
    nop
    slti $at, $t0, 0x10
    beq $at, $zero, 10f
     nop
    lhu $t1, 0x22($a2)
    nop
    addiu $t2, $t1, -0x9
    b 11f
     sh $t2, 0x22($a2)
10:
    lhu $t3, 0x22($a2)
    nop
    addiu $t4, $t3, 0x9
    sh $t4, 0x22($a2)
11:
    lhu $t5, 0x24($a2)
    nop
    addiu $t6, $t5, 0x1
    andi $t7, $t6, 0x1F
    sh $t7, 0x24($a2)
12:
    lui $a1, %hi(SaveWindowChoicesDraw)
    addiu $a1, $a1, %lo(SaveWindowChoicesDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002C318 SaveWindowChoicesInit
# WHAT IT DOES: Starts the two choices of the save window, shut. The rest of
#   the record is 0 already.
# HOW: Sets the record and hands over to SaveWindowChoicesUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.SaveWindowChoicesInit, "ax", @progbits
.globl SaveWindowChoicesInit
SaveWindowChoicesInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v0, 0xC
    li $t6, -0x28
    lui $a1, %hi(SaveWindowChoicesUpdate)
    sh $t6, 0x18($a0)
    sh $v0, 0x1A($a0)
    sh $v0, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SaveWindowChoicesUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002C350 SaveWindowTitleDraw
# WHAT IT DOES: Draws the heading of the save window, "DATA SAVE".
# HOW: As bright as the fade says.
# Entry: o, the object. Exit: nothing.
.section .text.SaveWindowTitleDraw, "ax", @progbits
.globl SaveWindowTitleDraw
SaveWindowTitleDraw:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $a0, 0x20($sp)
    move $t6, $a0
    lh $t7, 0x1C($t6)
    lh $a1, 0x1A($t6)
    lh $a0, 0x18($a0)
    lui $a2, %hi(save_window_title_text)
    addiu $a2, $a2, %lo(save_window_title_text)
    li $a3, 0x1
    jal TextDraw
     sw $t7, 0x10($sp)
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8002C390 SaveWindowTitleUpdate
# WHAT IT DOES: Fades the heading in and moves it out when saving is over.
# HOW: Leaves 0x20 a frame to the left when the window says it is finished
#   and the frames after a pick are over.
# Entry: o, the object. Exit: nothing.
.section .text.SaveWindowTitleUpdate, "ax", @progbits
.globl SaveWindowTitleUpdate
SaveWindowTitleUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x1E($a0)
    move $a2, $a0
    beq $v1, $zero, 1f
     move $v0, $v1
    li $at, 0x1
    beq $v1, $at, 3f
     lui $t1, %hi(pak_findings)
    li $at, 0x2
    beq $v0, $at, 4f
     nop
    b 7f
     li $at, 0x4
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
     li $at, 0x4
3:
    lh $t1, %lo(pak_findings)($t1)
    li $at, 0x5
    bne $t1, $at, 6f
     lui $t2, %hi(choice_blink)
    lbu $t2, %lo(choice_blink)($t2)
    li $at, 0x14
    bne $t2, $at, 6f
     li $t3, 0x2
    sb $t3, 0x1E($a2)
    b 6f
     andi $v1, $t3, 0xFF
4:
    lh $t4, 0x18($a2)
    li $t7, 0x4
    addiu $t5, $t4, -0x20
    sh $t5, 0x18($a2)
    lh $t6, 0x18($a2)
    nop
    slti $at, $t6, -0xD7
    beq $at, $zero, 5f
     nop
    sb $t7, 0x1E($a2)
5:
    lbu $v1, 0x1E($a2)
    nop
6:
    li $at, 0x4
7:
    bne $v1, $at, 8f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 9f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(SaveWindowTitleDraw)
    addiu $a1, $a1, %lo(SaveWindowTitleDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002C498 SaveWindowTitleInit
# WHAT IT DOES: Starts the heading of the save window, dark.
# HOW: Sets the record and hands over to SaveWindowTitleUpdate.
# Entry: o, a new object. Exit: nothing.
.section .text.SaveWindowTitleInit, "ax", @progbits
.globl SaveWindowTitleInit
SaveWindowTitleInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x24
    li $t7, -0x38
    lui $a1, %hi(SaveWindowTitleUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SaveWindowTitleUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
