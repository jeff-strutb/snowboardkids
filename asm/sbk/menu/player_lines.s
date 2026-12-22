# How many play: the window that asks, the four lines to choose from, and the
# hand that points at one. The window also serves the pak screen after it.

.set noreorder
.set noat
.set nomacro

# @routine 80014600 QuestionBoxDraw
# WHAT IT DOES: Draws the window with its text, and the A button when it waits
#   for one.
# HOW: Corners, then the top and bottom edges, then the three rows with their
#   ends. The text follows from the state and from whether one plays or more.
# Entry: the object. Exit: nothing.
.section .text.QuestionBoxDraw, "ax", @progbits
.globl QuestionBoxDraw
QuestionBoxDraw:
    addiu $sp, $sp, -0x48
    sw $s4, 0x40($sp)
    lui $s4, %hi(loaded_blocks)
    sw $s2, 0x38($sp)
    move $s2, $a0
    addiu $s4, $s4, %lo(loaded_blocks)
    sw $ra, 0x44($sp)
    lh $a0, 0x52($s4)
    sw $s3, 0x3C($sp)
    sw $s1, 0x34($sp)
    jal MemoryAddress
     sw $s0, 0x30($sp)
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t2, 0x1C($s2)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, -0x4
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x2
    jal SheetSpriteDrawLit
     sw $t2, 0x1C($sp)
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t9, 0x1C($s2)
    addiu $a0, $a0, 0xD4
    addiu $a1, $a1, -0x4
    sll $t5, $a1, 16
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    sra $a1, $t5, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x4
    jal SheetSpriteDrawLit
     sw $t9, 0x1C($sp)
    move $s1, $zero
1:
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $t0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t7, 0x1C($s2)
    addu $a0, $t0, $s1
    addiu $a1, $a1, -0x4
    sll $t3, $a1, 16
    sll $t1, $a0, 16
    sra $a0, $t1, 16
    sra $a1, $t3, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x3
    jal SheetSpriteDrawLit
     sw $t7, 0x1C($sp)
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $t8, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t5, 0x1C($s2)
    addu $a0, $t8, $s1
    addiu $a1, $a1, 0x24
    sll $t1, $a1, 16
    sll $t9, $a0, 16
    sra $a0, $t9, 16
    sra $a1, $t1, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x8
    jal SheetSpriteDrawLit
     sw $t5, 0x1C($sp)
    addiu $s1, $s1, 0x10
    slti $at, $s1, 0xE0
    bne $at, $zero, 1b
     nop
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t2, 0x1C($s2)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, 0x24
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x7
    jal SheetSpriteDrawLit
     sw $t2, 0x1C($sp)
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t9, 0x1C($s2)
    addiu $a0, $a0, 0xD4
    addiu $a1, $a1, 0x24
    sll $t5, $a1, 16
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    sra $a1, $t5, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x9
    jal SheetSpriteDrawLit
     sw $t9, 0x1C($sp)
    move $s1, $zero
    li $s3, 0xE0
2:
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $t2, 0x1A($s2)
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t7, 0x1C($s2)
    addiu $a0, $a0, -0x4
    addu $a1, $t2, $s1
    sll $t3, $a1, 16
    sll $t0, $a0, 16
    sra $a0, $t0, 16
    sra $a1, $t3, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x5
    jal SheetSpriteDrawLit
     sw $t7, 0x1C($sp)
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $t0, 0x1A($s2)
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t5, 0x1C($s2)
    addiu $a0, $a0, 0xD4
    addu $a1, $t0, $s1
    sll $t1, $a1, 16
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    sra $a1, $t1, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x6
    jal SheetSpriteDrawLit
     sw $t5, 0x1C($sp)
    move $s0, $zero
3:
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $t6, 0x18($s2)
    lh $t9, 0x1A($s2)
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t4, 0x1C($s2)
    addu $a0, $t6, $s0
    addu $a1, $t9, $s1
    sll $t0, $a1, 16
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    sra $a1, $t0, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0xB
    jal SheetSpriteDrawLit
     sw $t4, 0x1C($sp)
    addiu $s0, $s0, 0x10
    bne $s0, $s3, 3b
     nop
    addiu $s1, $s1, 0x10
    slti $at, $s1, 0x30
    bne $at, $zero, 2b
     nop
    lbu $v0, 0x1E($s2)
    lui $t7, %hi(question_box_texts)
    slti $at, $v0, 0x3
    beq $at, $zero, 4f
     addiu $t7, $t7, %lo(question_box_texts)
    b 7f
     move $v1, $zero
4:
    slti $at, $v0, 0x5
    beq $at, $zero, 6f
     addiu $v1, $v0, -0x2
    lui $t5, %hi(player_count)
    lbu $t5, %lo(player_count)($t5)
    li $at, 0x1
    bne $t5, $at, 5f
     nop
    b 7f
     li $v1, 0x1
5:
    b 7f
     li $v1, 0x2
6:
    slti $at, $v1, 0x5
    bne $at, $zero, 8f
     sll $t6, $v1, 2
    li $v1, 0x4
7:
    sll $t6, $v1, 2
8:
    subu $t6, $t6, $v1
    sll $t6, $t6, 2
    lh $t8, 0x1C($s2)
    addu $t6, $t6, $v1
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    sll $t6, $t6, 3
    addu $a2, $t6, $t7
    sw $zero, 0x14($sp)
    move $a3, $zero
    jal TextDrawColour
     sw $t8, 0x10($sp)
    lbu $v0, 0x1E($s2)
    li $at, 0x1
    beq $v0, $at, 9f
     li $at, 0x6
    bne $v0, $at, 10f
     lw $ra, 0x44($sp)
9:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x1F($s2)
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    slti $t3, $a3, 0x8
    xori $t3, $t3, 0x1
    addiu $a3, $t3, 0x5
    addiu $a0, $a0, 0xD0
    addiu $a1, $a1, 0x20
    sll $t1, $a1, 16
    sll $t9, $a0, 16
    andi $t4, $a3, 0xFFFF
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    move $a3, $t4
    sra $a0, $t9, 16
    sra $a1, $t1, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $ra, 0x44($sp)
10:
    lw $s0, 0x30($sp)
    lw $s1, 0x34($sp)
    lw $s2, 0x38($sp)
    lw $s3, 0x3C($sp)
    lw $s4, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80014AA4 QuestionBoxUpdate
# WHAT IT DOES: Runs the window: it fades in and asks how many play, rises off
#   the screen while the lines come and go, sinks back for the pak screen,
#   and fades out in the end.
# HOW: The state and the brightness are kept in pak_check_menu as well, through
#   which the menu changes them. Fading takes every state but the first out;
#   at full brightness each state does its own work.
# Entry: the object. Exit: nothing; the state and brightness in pak_check_menu.
# @table 800E0A88 QuestionBoxUpdate_table
.section .text.QuestionBoxUpdate, "ax", @progbits
.globl QuestionBoxUpdate
QuestionBoxUpdate:
    addiu $sp, $sp, -0x18
    lui $a1, %hi(pak_check_menu)
    addiu $a1, $a1, %lo(pak_check_menu)
    sw $ra, 0x14($sp)
    lbu $v0, 0x1E($a0)
    lbu $v1, 0x0($a1)
    move $a3, $a0
    beq $v0, $v1, 1f
     nop
    sb $v1, 0x1E($a0)
    lh $t6, 0x2($a1)
    andi $v0, $v1, 0xFF
    sh $t6, 0x1C($a0)
1:
    lh $v1, 0x1C($a3)
    li $a0, 0x100
    beq $a0, $v1, 3f
     addiu $t0, $v0, -0x1
    bne $v0, $zero, 2f
     addiu $t9, $v1, -0x30
    addiu $t7, $v1, 0x20
    sh $t7, 0x1C($a3)
    lh $v1, 0x1C($a3)
    li $t8, 0x1
    bne $a0, $v1, 10f
     nop
    lh $v1, 0x1C($a3)
    b 10f
     sb $t8, 0x1E($a3)
2:
    sh $t9, 0x1C($a3)
    lh $v1, 0x1C($a3)
    nop
    bgtz $v1, 10f
     nop
    sh $zero, 0x1C($a3)
    lh $v1, 0x1C($a3)
    b 10f
     nop
3:
    sltiu $at, $t0, 0x8
    beq $at, $zero, 10f
     sll $t0, $t0, 2
    lui $at, %hi(QuestionBoxUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(QuestionBoxUpdate_table)($at)
    nop
    jr $t0
     nop
4:
    lbu $t1, 0x1F($a3)
    lh $v1, 0x1C($a3)
    addiu $t2, $t1, 0x1
    andi $t3, $t2, 0xF
    b 10f
     sb $t3, 0x1F($a3)
5:
    lh $t4, 0x1A($a3)
    li $at, -0x5C
    addiu $t5, $t4, -0x10
    sh $t5, 0x1A($a3)
    lh $t6, 0x1A($a3)
    lui $a0, %hi(OnePlayerLineInit)
    bne $t6, $at, 6f
     addiu $a0, $a0, %lo(OnePlayerLineInit)
    move $a1, $zero
    li $a2, 0x63
    jal ObjectMake
     sw $a3, 0x18($sp)
    lw $a3, 0x18($sp)
    li $a0, 0x1
    li $a1, 0x32
    jal SoundPlay
     sw $v0, 0x20($a3)
    lw $a3, 0x18($sp)
    li $t7, 0x3
    sb $t7, 0x1E($a3)
6:
    lh $v1, 0x1C($a3)
    b 10f
     nop
7:
    lui $t8, %hi(current_task)
    lw $t8, %lo(current_task)($t8)
    li $at, 0x2
    lw $t9, 0x1C($t8)
    li $t0, 0x4
    bne $t9, $at, 10f
     nop
    lh $v1, 0x1C($a3)
    b 10f
     sb $t0, 0x1E($a3)
8:
    lh $t1, 0x1A($a3)
    li $at, -0x1C
    addiu $t2, $t1, 0x10
    sh $t2, 0x1A($a3)
    lh $t3, 0x1A($a3)
    li $t4, 0x5
    bne $t3, $at, 9f
     nop
    sb $t4, 0x1E($a3)
9:
    lh $v1, 0x1C($a3)
    nop
10:
    bne $v1, $zero, 11f
     li $t5, 0x8
    sb $t5, 0x1E($a3)
11:
    lbu $t6, 0x1E($a3)
    lui $at, %hi(pak_check_menu)
    sb $t6, %lo(pak_check_menu)($at)
    lh $t7, 0x1C($a3)
    lui $at, %hi(pak_check_menu+0x2)
    sh $t7, %lo(pak_check_menu+0x2)($at)
    lbu $t8, 0x1E($a3)
    li $at, 0x8
    beq $t8, $at, 12f
     lui $a0, %hi(front_draw_list)
    lui $a1, %hi(QuestionBoxDraw)
    addiu $a1, $a1, %lo(QuestionBoxDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
12:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.QuestionBoxUpdate_table, "a", @progbits
QuestionBoxUpdate_table:
    .word 4b
    .word 5b
    .word 7b
    .word 8b
    .word 10b
    .word 4b
    .word 10b
    .word 10b

# @routine 80014C7C QuestionBoxInit
# WHAT IT DOES: Sets the window up in the middle of the screen, still dark.
# HOW: Goes on with QuestionBoxUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.QuestionBoxInit, "ax", @progbits
.globl QuestionBoxInit
QuestionBoxInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x70
    li $t7, -0x1C
    lui $a1, %hi(QuestionBoxUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(QuestionBoxUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80014CB8 OnePlayerLineDraw
# WHAT IT DOES: Draws the line for one player.
# HOW: The plate, the number, the words and one head. The number is at three quarters
#   size while the line arrives, then full size when it is the one pointed
#   at, and half size and dim when it is not. The chosen line blinks by
#   leaving out all but the heads every other frame.
# Entry: the object. Exit: nothing.
.section .text.OnePlayerLineDraw, "ax", @progbits
.globl OnePlayerLineDraw
OnePlayerLineDraw:
    addiu $sp, $sp, -0x48
    sw $ra, 0x34($sp)
    sw $s1, 0x30($sp)
    sw $s0, 0x2C($sp)
    lbu $t6, 0x1C($a0)
    move $s0, $a0
    bne $t6, $zero, 1f
     lui $v0, %hi(choice_blink)
    li $s1, 0x100
    li $t0, 0x18
    li $t1, 0x10
    b 3f
     move $t2, $zero
1:
    lui $t7, %hi(player_count)
    lbu $t7, %lo(player_count)($t7)
    li $at, 0x1
    bne $t7, $at, 2f
     li $s1, 0x60
    li $s1, 0x100
    li $t0, 0x20
    li $t1, 0xC
    b 3f
     li $t2, 0x8
2:
    li $t0, 0x10
    li $t1, 0x14
    li $t2, -0x4
3:
    lbu $v0, %lo(choice_blink)($v0)
    lui $a0, %hi(menu_sprites_block)
    beq $v0, $zero, 4f
     andi $t8, $v0, 0x1
    bne $t8, $zero, 4f
     lui $t9, %hi(player_count)
    lbu $t9, %lo(player_count)($t9)
    li $at, 0x1
    beq $t9, $at, 7f
     nop
4:
    lh $a0, %lo(menu_sprites_block)($a0)
    sh $t0, 0x40($sp)
    sh $t1, 0x3E($sp)
    jal MemoryAddress
     sh $t2, 0x3C($sp)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sw $zero, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x3
    lh $t0, 0x40($sp)
    lh $t1, 0x3E($sp)
    lh $t2, 0x3C($sp)
    li $at, 0x20
    bne $t0, $at, 5f
     lui $a0, %hi(loaded_blocks+0x3E)
    lui $a0, %hi(loaded_blocks+0x3E)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    sh $t0, 0x40($sp)
    sh $t1, 0x3E($sp)
    jal MemoryAddress
     sh $t2, 0x3C($sp)
    lh $t5, 0x18($s0)
    lh $t8, 0x1A($s0)
    lh $t1, 0x3E($sp)
    lh $t2, 0x3C($sp)
    lh $t0, 0x40($sp)
    addu $a0, $t5, $t1
    subu $a1, $t8, $t2
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    andi $v1, $t0, 0xFFFF
    sw $v1, 0x10($sp)
    sw $v1, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     move $a3, $zero
    b 6f
     lh $a0, 0x18($s0)
5:
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    sh $t1, 0x3E($sp)
    jal MemoryAddress
     sh $t2, 0x3C($sp)
    lh $t1, 0x3E($sp)
    lh $t2, 0x3C($sp)
    lh $t4, 0x18($s0)
    lh $t7, 0x1A($s0)
    addu $a0, $t4, $t1
    subu $a1, $t7, $t2
    sll $t8, $a1, 16
    sll $t5, $a0, 16
    sra $a0, $t5, 16
    sra $a1, $t8, 16
    sw $s1, 0x10($sp)
    move $a2, $v0
    jal SheetSpriteDrawHalfLit
     move $a3, $zero
    lh $a0, 0x18($s0)
6:
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x30
    addiu $a1, $a1, 0x4
    sll $t5, $a1, 16
    sll $t3, $a0, 16
    lui $a2, %hi(one_player_text)
    addiu $a2, $a2, %lo(one_player_text)
    sra $a0, $t3, 16
    sra $a1, $t5, 16
    sw $s1, 0x10($sp)
    jal TextDraw
     li $a3, 0x1
7:
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x80
    sll $t7, $a0, 16
    li $t9, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t9, 0x10($sp)
    sra $a0, $t7, 16
    sw $zero, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x7
    lw $ra, 0x34($sp)
    lw $s0, 0x2C($sp)
    lw $s1, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80014EF0 OnePlayerLineUpdate
# WHAT IT DOES: The first line: it comes in from the right and stands, and
#   once a line has been chosen goes out to the left.
# HOW: 32 pixels a frame. On its way in it makes the line below, on its way
#   out it sends it after, each two frames behind. When the chosen line is
#   this one or the next, scene_signal lets the hand leave with it.
# Entry: the object. Exit: nothing; scene_signal.
.section .text.OnePlayerLineUpdate, "ax", @progbits
.globl OnePlayerLineUpdate
OnePlayerLineUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v0, 0x1C($a0)
    move $a3, $a0
    beq $v0, $zero, 1f
     li $v1, 0x1
    beq $v0, $v1, 3f
     lui $t9, %hi(choice_blink)
    li $a0, 0x2
    beq $v0, $a0, 5f
     nop
    lh $v1, 0x18($a3)
    b 8f
     slti $at, $v1, -0x108
1:
    lh $t6, 0x18($a3)
    li $at, 0x70
    addiu $t7, $t6, -0x20
    sh $t7, 0x18($a3)
    lh $v1, 0x18($a3)
    lui $a0, %hi(TwoPlayerLineInit)
    bne $v1, $at, 2f
     addiu $a0, $a0, %lo(TwoPlayerLineInit)
    move $a1, $zero
    li $a2, 0x63
    jal ObjectMake
     sw $a3, 0x18($sp)
    lw $a3, 0x18($sp)
    li $a0, 0x1
    li $a1, 0x32
    jal SoundPlay
     sw $v0, 0x20($a3)
    lw $a3, 0x18($sp)
    nop
    lh $v1, 0x18($a3)
    nop
2:
    li $at, -0x50
    bne $v1, $at, 7f
     li $t8, 0x1
    lh $v1, 0x18($a3)
    b 7f
     sb $t8, 0x1C($a3)
3:
    lbu $t9, %lo(choice_blink)($t9)
    li $at, 0x13
    bne $t9, $at, 4f
     li $t0, 0x2
    sb $t0, 0x1C($a3)
    lui $t1, %hi(player_count)
    lbu $t1, %lo(player_count)($t1)
    lui $at, %hi(scene_signal)
    bne $v1, $t1, 4f
     nop
    sw $v1, %lo(scene_signal)($at)
4:
    lh $v1, 0x18($a3)
    b 8f
     slti $at, $v1, -0x108
5:
    lh $t2, 0x18($a3)
    li $at, -0x70
    addiu $t3, $t2, -0x20
    sh $t3, 0x18($a3)
    lh $t4, 0x18($a3)
    li $t5, 0x2
    bne $t4, $at, 6f
     nop
    lw $v0, 0x20($a3)
    lui $t6, %hi(player_count)
    sb $t5, 0x1C($v0)
    lbu $t6, %lo(player_count)($t6)
    lui $at, %hi(scene_signal)
    bne $a0, $t6, 6f
     nop
    sw $v1, %lo(scene_signal)($at)
6:
    lh $v1, 0x18($a3)
    nop
7:
    slti $at, $v1, -0x108
8:
    beq $at, $zero, 9f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a3
    b 10f
     lw $ra, 0x14($sp)
9:
    lui $a1, %hi(OnePlayerLineDraw)
    addiu $a1, $a1, %lo(OnePlayerLineDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
10:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80015054 OnePlayerLineInit
# WHAT IT DOES: Sets the first line up, off the screen to the right.
# HOW: Goes on with OnePlayerLineUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.OnePlayerLineInit, "ax", @progbits
.globl OnePlayerLineInit
OnePlayerLineInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x90
    li $t7, -0x18
    lui $a1, %hi(OnePlayerLineUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(OnePlayerLineUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001508C TwoPlayerLineDraw
# WHAT IT DOES: Draws the line for two players.
# HOW: As OnePlayerLineDraw, with two heads. The number is at three quarters
#   size while the line arrives, then full size when it is the one pointed
#   at, and half size and dim when it is not. The chosen line blinks by
#   leaving out all but the heads every other frame.
# Entry: the object. Exit: nothing.
.section .text.TwoPlayerLineDraw, "ax", @progbits
.globl TwoPlayerLineDraw
TwoPlayerLineDraw:
    addiu $sp, $sp, -0x58
    sw $ra, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    lbu $t6, 0x1C($a0)
    move $s2, $a0
    bne $t6, $zero, 1f
     lui $v0, %hi(choice_blink)
    li $s3, 0x100
    li $s0, 0x18
    li $s1, 0x10
    b 3f
     move $t0, $zero
1:
    lui $t7, %hi(player_count)
    lbu $t7, %lo(player_count)($t7)
    li $at, 0x2
    bne $t7, $at, 2f
     li $s3, 0x60
    li $s3, 0x100
    li $s0, 0x20
    li $s1, 0xC
    b 3f
     li $t0, 0x8
2:
    li $s0, 0x10
    li $s1, 0x14
    li $t0, -0x4
3:
    lbu $v0, %lo(choice_blink)($v0)
    lui $s4, %hi(loaded_blocks)
    beq $v0, $zero, 4f
     andi $t8, $v0, 0x1
    bne $t8, $zero, 4f
     lui $t9, %hi(player_count)
    lbu $t9, %lo(player_count)($t9)
    li $at, 0x2
    beq $t9, $at, 7f
4:
     addiu $s4, $s4, %lo(loaded_blocks)
    lh $a0, 0x42($s4)
    jal MemoryAddress
     sh $t0, 0x4C($sp)
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t1, 0x20
    li $t2, 0x20
    li $t3, 0x2
    sw $t3, 0x20($sp)
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x3
    lh $t0, 0x4C($sp)
    li $at, 0x20
    bne $s0, $at, 5f
     nop
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     sh $t0, 0x4C($sp)
    lh $t4, 0x18($s2)
    lh $t7, 0x1A($s2)
    lh $t0, 0x4C($sp)
    addu $a0, $t4, $s1
    subu $a1, $t7, $t0
    sll $t8, $a1, 16
    sll $t5, $a0, 16
    andi $v1, $s0, 0xFFFF
    sw $v1, 0x10($sp)
    sw $v1, 0x14($sp)
    sra $a0, $t5, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x1
    b 6f
     lh $a0, 0x18($s2)
5:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     sh $t0, 0x4C($sp)
    lh $t0, 0x4C($sp)
    lh $t1, 0x18($s2)
    lh $t4, 0x1A($s2)
    addu $a0, $t1, $s1
    subu $a1, $t4, $t0
    sll $t5, $a1, 16
    sll $t2, $a0, 16
    sra $a0, $t2, 16
    sra $a1, $t5, 16
    sw $s3, 0x10($sp)
    move $a2, $v0
    jal SheetSpriteDrawHalfLit
     li $a3, 0x1
    lh $a0, 0x18($s2)
6:
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x30
    addiu $a1, $a1, 0x4
    sll $t9, $a1, 16
    sll $t7, $a0, 16
    lui $a2, %hi(two_player_text)
    addiu $a2, $a2, %lo(two_player_text)
    sra $a0, $t7, 16
    sra $a1, $t9, 16
    sw $s3, 0x10($sp)
    jal TextDraw
     li $a3, 0x1
7:
    lui $s4, %hi(loaded_blocks)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    li $s1, 0x28
8:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $t2, 0x18($s2)
    lh $a1, 0x1A($s2)
    addu $a0, $t2, $s0
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sra $a0, $t3, 16
    sw $zero, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x7
    addiu $s0, $s0, 0x14
    bne $s0, $s1, 8b
     nop
    lw $ra, 0x44($sp)
    lw $s0, 0x30($sp)
    lw $s1, 0x34($sp)
    lw $s2, 0x38($sp)
    lw $s3, 0x3C($sp)
    lw $s4, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 800152D0 TwoPlayerLineUpdate
# WHAT IT DOES: The second line: it comes in from the right, stands
#   until the one above has left, and follows it.
# HOW: 32 pixels a frame. On its way in it makes the line below, on its way
#   out it sends it after, each two frames behind. When the chosen line is
#   the next, scene_signal lets the hand leave with it.
# Entry: the object. Exit: nothing; scene_signal.
.section .text.TwoPlayerLineUpdate, "ax", @progbits
.globl TwoPlayerLineUpdate
TwoPlayerLineUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v0, 0x1C($a0)
    move $a3, $a0
    beq $v0, $zero, 1f
     li $v1, 0x1
    beq $v0, $v1, 3f
     li $at, 0x2
    beq $v0, $at, 4f
     nop
    lh $v1, 0x18($a0)
    b 7f
     slti $at, $v1, -0x108
1:
    lh $t6, 0x18($a3)
    li $at, 0x70
    addiu $t7, $t6, -0x20
    sh $t7, 0x18($a3)
    lh $v1, 0x18($a3)
    lui $a0, %hi(ThreePlayerLineInit)
    bne $v1, $at, 2f
     addiu $a0, $a0, %lo(ThreePlayerLineInit)
    move $a1, $zero
    li $a2, 0x63
    jal ObjectMake
     sw $a3, 0x18($sp)
    lw $a3, 0x18($sp)
    li $a0, 0x1
    li $a1, 0x32
    jal SoundPlay
     sw $v0, 0x20($a3)
    lw $a3, 0x18($sp)
    nop
    lh $v1, 0x18($a3)
    nop
2:
    li $at, -0x50
    bne $v1, $at, 6f
     li $t8, 0x1
    lh $v1, 0x18($a3)
    b 6f
     sb $t8, 0x1C($a3)
3:
    lh $v1, 0x18($a3)
    b 7f
     slti $at, $v1, -0x108
4:
    lh $t9, 0x18($a3)
    li $at, -0x70
    addiu $t0, $t9, -0x20
    sh $t0, 0x18($a3)
    lh $t1, 0x18($a3)
    li $t2, 0x2
    bne $t1, $at, 5f
     nop
    lw $v0, 0x20($a3)
    lui $t3, %hi(player_count)
    sb $t2, 0x1C($v0)
    lbu $t3, %lo(player_count)($t3)
    li $at, 0x3
    bne $t3, $at, 5f
     lui $at, %hi(scene_signal)
    sw $v1, %lo(scene_signal)($at)
5:
    lh $v1, 0x18($a3)
    nop
6:
    slti $at, $v1, -0x108
7:
    beq $at, $zero, 8f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a3
    b 9f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(TwoPlayerLineDraw)
    addiu $a1, $a1, %lo(TwoPlayerLineDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80015404 TwoPlayerLineInit
# WHAT IT DOES: Sets the second line up, off the screen to the right.
# HOW: Goes on with TwoPlayerLineUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.TwoPlayerLineInit, "ax", @progbits
.globl TwoPlayerLineInit
TwoPlayerLineInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x90
    li $t7, 0x8
    lui $a1, %hi(TwoPlayerLineUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(TwoPlayerLineUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001543C ThreePlayerLineDraw
# WHAT IT DOES: Draws the line for three players.
# HOW: As OnePlayerLineDraw, with three heads. The number is at three quarters
#   size while the line arrives, then full size when it is the one pointed
#   at, and half size and dim when it is not. The chosen line blinks by
#   leaving out all but the heads every other frame.
# Entry: the object. Exit: nothing.
.section .text.ThreePlayerLineDraw, "ax", @progbits
.globl ThreePlayerLineDraw
ThreePlayerLineDraw:
    addiu $sp, $sp, -0x58
    sw $ra, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    lbu $t6, 0x1C($a0)
    move $s2, $a0
    bne $t6, $zero, 1f
     lui $v0, %hi(choice_blink)
    li $s3, 0x100
    li $s0, 0x18
    li $s1, 0x10
    b 3f
     move $t0, $zero
1:
    lui $t7, %hi(player_count)
    lbu $t7, %lo(player_count)($t7)
    li $at, 0x3
    bne $t7, $at, 2f
     li $s3, 0x60
    li $s3, 0x100
    li $s0, 0x20
    li $s1, 0xC
    b 3f
     li $t0, 0x8
2:
    li $s0, 0x10
    li $s1, 0x14
    li $t0, -0x4
3:
    lbu $v0, %lo(choice_blink)($v0)
    lui $s4, %hi(loaded_blocks)
    beq $v0, $zero, 4f
     andi $t8, $v0, 0x1
    bne $t8, $zero, 4f
     lui $t9, %hi(player_count)
    lbu $t9, %lo(player_count)($t9)
    li $at, 0x3
    beq $t9, $at, 7f
4:
     addiu $s4, $s4, %lo(loaded_blocks)
    lh $a0, 0x42($s4)
    jal MemoryAddress
     sh $t0, 0x4C($sp)
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t1, 0x20
    li $t2, 0x20
    li $t3, 0x3
    sw $t3, 0x20($sp)
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x3
    lh $t0, 0x4C($sp)
    li $at, 0x20
    bne $s0, $at, 5f
     nop
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     sh $t0, 0x4C($sp)
    lh $t4, 0x18($s2)
    lh $t7, 0x1A($s2)
    lh $t0, 0x4C($sp)
    addu $a0, $t4, $s1
    subu $a1, $t7, $t0
    sll $t8, $a1, 16
    sll $t5, $a0, 16
    andi $v1, $s0, 0xFFFF
    sw $v1, 0x10($sp)
    sw $v1, 0x14($sp)
    sra $a0, $t5, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x2
    b 6f
     lh $a0, 0x18($s2)
5:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     sh $t0, 0x4C($sp)
    lh $t0, 0x4C($sp)
    lh $t1, 0x18($s2)
    lh $t4, 0x1A($s2)
    addu $a0, $t1, $s1
    subu $a1, $t4, $t0
    sll $t5, $a1, 16
    sll $t2, $a0, 16
    sra $a0, $t2, 16
    sra $a1, $t5, 16
    sw $s3, 0x10($sp)
    move $a2, $v0
    jal SheetSpriteDrawHalfLit
     li $a3, 0x2
    lh $a0, 0x18($s2)
6:
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x30
    addiu $a1, $a1, 0x4
    sll $t9, $a1, 16
    sll $t7, $a0, 16
    lui $a2, %hi(three_player_text)
    addiu $a2, $a2, %lo(three_player_text)
    sra $a0, $t7, 16
    sra $a1, $t9, 16
    sw $s3, 0x10($sp)
    jal TextDraw
     li $a3, 0x1
7:
    lui $s4, %hi(loaded_blocks)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    li $s1, 0x3C
8:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $t2, 0x18($s2)
    lh $a1, 0x1A($s2)
    addu $a0, $t2, $s0
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sra $a0, $t3, 16
    sw $zero, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x7
    addiu $s0, $s0, 0x14
    bne $s0, $s1, 8b
     nop
    lw $ra, 0x44($sp)
    lw $s0, 0x30($sp)
    lw $s1, 0x34($sp)
    lw $s2, 0x38($sp)
    lw $s3, 0x3C($sp)
    lw $s4, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80015680 ThreePlayerLineUpdate
# WHAT IT DOES: The third line: it comes in from the right, stands
#   until the one above has left, and follows it.
# HOW: 32 pixels a frame. On its way in it makes the line below, on its way
#   out it sends it after, each two frames behind. When the chosen line is
#   the next, scene_signal lets the hand leave with it.
# Entry: the object. Exit: nothing; scene_signal.
.section .text.ThreePlayerLineUpdate, "ax", @progbits
.globl ThreePlayerLineUpdate
ThreePlayerLineUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v0, 0x1C($a0)
    move $a3, $a0
    beq $v0, $zero, 1f
     li $v1, 0x1
    beq $v0, $v1, 3f
     li $at, 0x2
    beq $v0, $at, 4f
     nop
    lh $v1, 0x18($a0)
    b 7f
     slti $at, $v1, -0x108
1:
    lh $t6, 0x18($a3)
    li $at, 0x70
    addiu $t7, $t6, -0x20
    sh $t7, 0x18($a3)
    lh $v1, 0x18($a3)
    lui $a0, %hi(FourPlayerLineInit)
    bne $v1, $at, 2f
     addiu $a0, $a0, %lo(FourPlayerLineInit)
    move $a1, $zero
    li $a2, 0x63
    jal ObjectMake
     sw $a3, 0x18($sp)
    lw $a3, 0x18($sp)
    li $a0, 0x1
    li $a1, 0x32
    jal SoundPlay
     sw $v0, 0x20($a3)
    lw $a3, 0x18($sp)
    nop
    lh $v1, 0x18($a3)
    nop
2:
    li $at, -0x50
    bne $v1, $at, 6f
     li $t8, 0x1
    lh $v1, 0x18($a3)
    b 6f
     sb $t8, 0x1C($a3)
3:
    lh $v1, 0x18($a3)
    b 7f
     slti $at, $v1, -0x108
4:
    lh $t9, 0x18($a3)
    li $at, -0x70
    addiu $t0, $t9, -0x20
    sh $t0, 0x18($a3)
    lh $t1, 0x18($a3)
    li $t2, 0x2
    bne $t1, $at, 5f
     nop
    lw $v0, 0x20($a3)
    lui $t3, %hi(player_count)
    sb $t2, 0x1C($v0)
    lbu $t3, %lo(player_count)($t3)
    li $at, 0x4
    bne $t3, $at, 5f
     lui $at, %hi(scene_signal)
    sw $v1, %lo(scene_signal)($at)
5:
    lh $v1, 0x18($a3)
    nop
6:
    slti $at, $v1, -0x108
7:
    beq $at, $zero, 8f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a3
    b 9f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(ThreePlayerLineDraw)
    addiu $a1, $a1, %lo(ThreePlayerLineDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800157B4 ThreePlayerLineInit
# WHAT IT DOES: Sets the third line up, off the screen to the right.
# HOW: Goes on with ThreePlayerLineUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.ThreePlayerLineInit, "ax", @progbits
.globl ThreePlayerLineInit
ThreePlayerLineInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x90
    li $t7, 0x28
    lui $a1, %hi(ThreePlayerLineUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ThreePlayerLineUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800157EC FourPlayerLineDraw
# WHAT IT DOES: Draws the line for four players.
# HOW: As OnePlayerLineDraw, with four heads. The number is at three quarters
#   size while the line arrives, then full size when it is the one pointed
#   at, and half size and dim when it is not. The chosen line blinks by
#   leaving out all but the heads every other frame.
# Entry: the object. Exit: nothing.
.section .text.FourPlayerLineDraw, "ax", @progbits
.globl FourPlayerLineDraw
FourPlayerLineDraw:
    addiu $sp, $sp, -0x58
    sw $ra, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    lbu $t6, 0x1C($a0)
    move $s2, $a0
    bne $t6, $zero, 1f
     lui $v0, %hi(choice_blink)
    li $s3, 0x100
    li $s0, 0x18
    li $s1, 0x10
    b 3f
     move $t0, $zero
1:
    lui $t7, %hi(player_count)
    lbu $t7, %lo(player_count)($t7)
    li $at, 0x4
    bne $t7, $at, 2f
     li $s3, 0x60
    li $s3, 0x100
    li $s0, 0x20
    li $s1, 0xC
    b 3f
     li $t0, 0x8
2:
    li $s0, 0x10
    li $s1, 0x14
    li $t0, -0x4
3:
    lbu $v0, %lo(choice_blink)($v0)
    lui $s4, %hi(loaded_blocks)
    beq $v0, $zero, 4f
     andi $t8, $v0, 0x1
    bne $t8, $zero, 4f
     lui $t9, %hi(player_count)
    lbu $t9, %lo(player_count)($t9)
    li $at, 0x4
    beq $t9, $at, 7f
4:
     addiu $s4, $s4, %lo(loaded_blocks)
    lh $a0, 0x42($s4)
    jal MemoryAddress
     sh $t0, 0x4C($sp)
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t1, 0x20
    li $t2, 0x20
    li $t3, 0x4
    sw $t3, 0x20($sp)
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x3
    lh $t0, 0x4C($sp)
    li $at, 0x20
    bne $s0, $at, 5f
     nop
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     sh $t0, 0x4C($sp)
    lh $t4, 0x18($s2)
    lh $t7, 0x1A($s2)
    lh $t0, 0x4C($sp)
    addu $a0, $t4, $s1
    subu $a1, $t7, $t0
    sll $t8, $a1, 16
    sll $t5, $a0, 16
    andi $v1, $s0, 0xFFFF
    sw $v1, 0x10($sp)
    sw $v1, 0x14($sp)
    sra $a0, $t5, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x3
    b 6f
     lh $a0, 0x18($s2)
5:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     sh $t0, 0x4C($sp)
    lh $t0, 0x4C($sp)
    lh $t1, 0x18($s2)
    lh $t4, 0x1A($s2)
    addu $a0, $t1, $s1
    subu $a1, $t4, $t0
    sll $t5, $a1, 16
    sll $t2, $a0, 16
    sra $a0, $t2, 16
    sra $a1, $t5, 16
    sw $s3, 0x10($sp)
    move $a2, $v0
    jal SheetSpriteDrawHalfLit
     li $a3, 0x3
    lh $a0, 0x18($s2)
6:
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x30
    addiu $a1, $a1, 0x4
    sll $t9, $a1, 16
    sll $t7, $a0, 16
    lui $a2, %hi(four_player_text)
    addiu $a2, $a2, %lo(four_player_text)
    sra $a0, $t7, 16
    sra $a1, $t9, 16
    sw $s3, 0x10($sp)
    jal TextDraw
     li $a3, 0x1
7:
    lui $s4, %hi(loaded_blocks)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    li $s1, 0x50
8:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $t2, 0x18($s2)
    lh $a1, 0x1A($s2)
    addu $a0, $t2, $s0
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sra $a0, $t3, 16
    sw $zero, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x7
    addiu $s0, $s0, 0x14
    bne $s0, $s1, 8b
     nop
    lw $ra, 0x44($sp)
    lw $s0, 0x30($sp)
    lw $s1, 0x34($sp)
    lw $s2, 0x38($sp)
    lw $s3, 0x3C($sp)
    lw $s4, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80015A30 FourPlayerLineUpdate
# WHAT IT DOES: The fourth line: as the third, but it makes the hand once it
#   stands, and tells the menu when it has left.
# HOW: 32 pixels a frame.
# Entry: the object. Exit: nothing; the task's step.
.section .text.FourPlayerLineUpdate, "ax", @progbits
.globl FourPlayerLineUpdate
FourPlayerLineUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v0, 0x1C($a0)
    move $a3, $a0
    beq $v0, $zero, 1f
     li $at, 0x1
    beq $v0, $at, 2f
     li $at, 0x2
    beq $v0, $at, 3f
     nop
    lh $v0, 0x18($a0)
    b 5f
     slti $at, $v0, -0x108
1:
    lh $t6, 0x18($a3)
    li $at, -0x50
    addiu $t7, $t6, -0x20
    sh $t7, 0x18($a3)
    lh $v0, 0x18($a3)
    li $t8, 0x1
    bne $v0, $at, 4f
     lui $a0, %hi(PlayerHandInit)
    sb $t8, 0x1C($a3)
    sw $a3, 0x18($sp)
    addiu $a0, $a0, %lo(PlayerHandInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lw $a3, 0x18($sp)
    nop
    lh $v0, 0x18($a3)
    b 5f
     slti $at, $v0, -0x108
2:
    lh $v0, 0x18($a3)
    b 5f
     slti $at, $v0, -0x108
3:
    lh $t9, 0x18($a3)
    nop
    addiu $t0, $t9, -0x20
    sh $t0, 0x18($a3)
    lh $v0, 0x18($a3)
    nop
4:
    slti $at, $v0, -0x108
5:
    beq $at, $zero, 6f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a3
    lui $t2, %hi(current_task)
    lw $t2, %lo(current_task)($t2)
    li $t1, 0x2
    b 7f
     sw $t1, 0x1C($t2)
6:
    lui $a1, %hi(FourPlayerLineDraw)
    addiu $a1, $a1, %lo(FourPlayerLineDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
7:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80015B20 FourPlayerLineInit
# WHAT IT DOES: Sets the fourth line up, off the screen to the right.
# HOW: Goes on with FourPlayerLineUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.FourPlayerLineInit, "ax", @progbits
.globl FourPlayerLineInit
FourPlayerLineInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x90
    li $t7, 0x48
    lui $a1, %hi(FourPlayerLineUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FourPlayerLineUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80015B58 PlayerHandDraw
# WHAT IT DOES: Draws the hand beside the line for as many as play.
# HOW: The lines are 32 apart.
# Entry: the object. Exit: nothing.
.section .text.PlayerHandDraw, "ax", @progbits
.globl PlayerHandDraw
PlayerHandDraw:
    addiu $sp, $sp, -0x30
    sw $a0, 0x30($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x30($sp)
    lui $t7, %hi(player_count)
    lh $t6, 0x1A($v1)
    lbu $t7, %lo(player_count)($t7)
    lh $a0, 0x18($v1)
    li $t1, 0x20
    li $t2, 0x20
    sll $t8, $t7, 5
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a1, $t6, $t8
    lhu $t3, 0x1C($v1)
    addiu $a1, $a1, -0x20
    sll $t9, $a1, 16
    sra $a1, $t9, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x4
    jal SheetSpriteDrawLit
     sw $t3, 0x1C($sp)
    lw $ra, 0x2C($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 80015BD8 PlayerHandUpdate
# WHAT IT DOES: Fades the hand in, tells the menu that a line may be chosen,
#   and takes the hand out to the left with the chosen line.
# HOW: scene_signal says when that line leaves.
# Entry: the object. Exit: nothing; the task's step.
.section .text.PlayerHandUpdate, "ax", @progbits
.globl PlayerHandUpdate
PlayerHandUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $v0, 0x1C($a0)
    li $at, 0x100
    beq $v0, $at, 1f
     move $a2, $a0
    addiu $t6, $v0, 0x28
    andi $t7, $t6, 0xFFFF
    slti $at, $t7, 0x100
    bne $at, $zero, 2f
     sh $t6, 0x1C($a0)
    li $t8, 0x100
    sh $t8, 0x1C($a0)
    lui $t0, %hi(current_task)
    lw $t0, %lo(current_task)($t0)
    li $t9, 0x1
    b 2f
     sw $t9, 0x1C($t0)
1:
    lui $t1, %hi(scene_signal)
    lw $t1, %lo(scene_signal)($t1)
    nop
    beq $t1, $zero, 2f
     nop
    lh $t2, 0x18($a2)
    nop
    addiu $t3, $t2, -0x20
    sh $t3, 0x18($a2)
2:
    lh $t4, 0x18($a2)
    lui $a0, %hi(front_draw_list)
    slti $at, $t4, -0x90
    beq $at, $zero, 3f
     addiu $a0, $a0, %lo(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 4f
     lw $ra, 0x14($sp)
3:
    lui $a1, %hi(PlayerHandDraw)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(PlayerHandDraw)
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80015C84 PlayerHandInit
# WHAT IT DOES: Sets the hand up beside the lines, still dark.
# HOW: Goes on with PlayerHandUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.PlayerHandInit, "ax", @progbits
.globl PlayerHandInit
PlayerHandInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x68
    li $t7, -0x14
    lui $a1, %hi(PlayerHandUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(PlayerHandUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
