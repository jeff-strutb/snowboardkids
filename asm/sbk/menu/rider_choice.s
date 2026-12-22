# What the screen shows on which the players choose their riders: the window
# with the question, the row of faces and the hands under it, a panel for
# each player with the rider's ways, and the mark that flies to the panel once
# a rider is taken.

.set noreorder
.set noat
.set nomacro

# @routine 800171F0 RiderBoxDraw
# WHAT IT DOES: Draws the window with its text: that a rider is to be chosen,
#   or whether this one is right, with the two answers and the hand.
# HOW: As QuestionBoxDraw. The lit answer is bright and the other dim, unless
#   the whole window is darker.
# Entry: the object. Exit: nothing.
.section .text.RiderBoxDraw, "ax", @progbits
.globl RiderBoxDraw
RiderBoxDraw:
    addiu $sp, $sp, -0x48
    sw $ra, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    lbu $t6, 0x20($a0)
    li $at, 0x3
    beq $t6, $at, 13f
     move $s2, $a0
    lui $s4, %hi(loaded_blocks)
    addiu $s4, $s4, %lo(loaded_blocks)
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t3, 0x1C($s2)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, -0x4
    sll $t9, $a1, 16
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    sra $a1, $t9, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x2
    jal SheetSpriteDrawLit
     sw $t3, 0x1C($sp)
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t0, 0x1C($s2)
    addiu $a0, $a0, 0xD4
    addiu $a1, $a1, -0x4
    sll $t6, $a1, 16
    sll $t4, $a0, 16
    sra $a0, $t4, 16
    sra $a1, $t6, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x4
    jal SheetSpriteDrawLit
     sw $t0, 0x1C($sp)
    move $s1, $zero
1:
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $t1, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t8, 0x1C($s2)
    addu $a0, $t1, $s1
    addiu $a1, $a1, -0x4
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x3
    jal SheetSpriteDrawLit
     sw $t8, 0x1C($sp)
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $t9, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t6, 0x1C($s2)
    addu $a0, $t9, $s1
    addiu $a1, $a1, 0x24
    sll $t2, $a1, 16
    sll $t0, $a0, 16
    sra $a0, $t0, 16
    sra $a1, $t2, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x8
    jal SheetSpriteDrawLit
     sw $t6, 0x1C($sp)
    addiu $s1, $s1, 0x10
    slti $at, $s1, 0xE0
    bne $at, $zero, 1b
     nop
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t3, 0x1C($s2)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, 0x24
    sll $t9, $a1, 16
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    sra $a1, $t9, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x7
    jal SheetSpriteDrawLit
     sw $t3, 0x1C($sp)
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t0, 0x1C($s2)
    addiu $a0, $a0, 0xD4
    addiu $a1, $a1, 0x24
    sll $t6, $a1, 16
    sll $t4, $a0, 16
    sra $a0, $t4, 16
    sra $a1, $t6, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x9
    jal SheetSpriteDrawLit
     sw $t0, 0x1C($sp)
    move $s1, $zero
    li $s3, 0xE0
2:
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $t3, 0x1A($s2)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t8, 0x1C($s2)
    addiu $a0, $a0, -0x4
    addu $a1, $t3, $s1
    sll $t4, $a1, 16
    sll $t1, $a0, 16
    sra $a0, $t1, 16
    sra $a1, $t4, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x5
    jal SheetSpriteDrawLit
     sw $t8, 0x1C($sp)
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $t1, 0x1A($s2)
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t6, 0x1C($s2)
    addiu $a0, $a0, 0xD4
    addu $a1, $t1, $s1
    sll $t2, $a1, 16
    sll $t9, $a0, 16
    sra $a0, $t9, 16
    sra $a1, $t2, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x6
    jal SheetSpriteDrawLit
     sw $t6, 0x1C($sp)
    move $s0, $zero
3:
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $t7, 0x18($s2)
    lh $t0, 0x1A($s2)
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t5, 0x1C($s2)
    addu $a0, $t7, $s0
    addu $a1, $t0, $s1
    sll $t1, $a1, 16
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    sra $a1, $t1, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0xB
    jal SheetSpriteDrawLit
     sw $t5, 0x1C($sp)
    addiu $s0, $s0, 0x10
    bne $s0, $s3, 3b
     nop
    addiu $s1, $s1, 0x10
    slti $at, $s1, 0x30
    bne $at, $zero, 2b
     nop
    lbu $t6, 0x20($s2)
    lui $t8, %hi(rider_box_texts)
    slti $at, $t6, 0x3
    beq $at, $zero, 4f
     addiu $t8, $t8, %lo(rider_box_texts)
    b 5f
     move $v0, $zero
4:
    li $v0, 0x1
5:
    sll $t7, $v0, 3
    lh $t9, 0x1C($s2)
    subu $t7, $t7, $v0
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    sll $t7, $t7, 3
    addu $a2, $t7, $t8
    sw $zero, 0x14($sp)
    move $a3, $zero
    jal TextDrawColour
     sw $t9, 0x10($sp)
    lbu $v0, 0x20($s2)
    li $at, 0x4
    bne $v0, $at, 12f
     li $at, 0x1
    lh $v0, 0x1C($s2)
    li $s1, 0x100
    beq $s1, $v0, 6f
     nop
    b 7f
     andi $s0, $v0, 0xFFFF
6:
    lbu $t0, 0x22($s2)
    li $s0, 0x100
    beq $t0, $zero, 7f
     nop
    b 7f
     li $s0, 0x60
7:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x4C
    addiu $a1, $a1, 0x10
    sll $t3, $a1, 16
    sll $t1, $a0, 16
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sra $a0, $t1, 16
    sra $a1, $t3, 16
    sw $zero, 0x20($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x17
    lh $v0, 0x1C($s2)
    nop
    slti $at, $v0, 0x60
    beq $at, $zero, 8f
     nop
    b 9f
     andi $s0, $v0, 0xFFFF
8:
    lbu $t7, 0x22($s2)
    li $s0, 0x60
    beq $t7, $zero, 9f
     nop
    b 9f
     li $s0, 0x100
9:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x4C
    addiu $a1, $a1, 0x20
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    sw $zero, 0x20($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x18
    lh $v0, 0x1C($s2)
    nop
    beq $s1, $v0, 10f
     nop
    b 11f
     andi $s0, $v0, 0xFFFF
10:
    lhu $s0, 0x1E($s2)
    nop
11:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $t6, 0x1A($s2)
    lbu $t7, 0x22($s2)
    addiu $a0, $a0, 0x4C
    sll $t8, $t7, 4
    addu $a1, $t6, $t8
    addiu $a1, $a1, 0x10
    sll $t9, $a1, 16
    sll $t4, $a0, 16
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sra $a0, $t4, 16
    sra $a1, $t9, 16
    sw $zero, 0x20($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x12
    lbu $v0, 0x20($s2)
    nop
    li $at, 0x1
12:
    bne $v0, $at, 14f
     lw $ra, 0x44($sp)
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x21($s2)
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    slti $t6, $a3, 0x8
    xori $t6, $t6, 0x1
    addiu $a3, $t6, 0x5
    addiu $a0, $a0, 0xD0
    addiu $a1, $a1, 0x20
    sll $t5, $a1, 16
    sll $t3, $a0, 16
    andi $t8, $a3, 0xFFFF
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    move $a3, $t8
    sra $a0, $t3, 16
    sra $a1, $t5, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
13:
    lw $ra, 0x44($sp)
14:
    lw $s0, 0x30($sp)
    lw $s1, 0x34($sp)
    lw $s2, 0x38($sp)
    lw $s3, 0x3C($sp)
    lw $s4, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 800177F8 RiderBoxUpdate
# WHAT IT DOES: Runs the window: fades it in and out and lets its button blink
#   or its hand glow. When it goes the first time it sends the panels down.
# HOW: The task changes the state through rider_menu and gives the brightness
#   and the glow to start from. The first frame of fading out is also its
#   last: it is away from the next frame on, however bright it was.
# Entry: the object. Exit: nothing; rider_menu, and 99 in scene_signal when it
#   goes.
# @table 800E0AB8 RiderBoxUpdate_table
.section .text.RiderBoxUpdate, "ax", @progbits
.globl RiderBoxUpdate
RiderBoxUpdate:
    addiu $sp, $sp, -0x18
    lui $a1, %hi(rider_menu)
    addiu $a1, $a1, %lo(rider_menu)
    sw $ra, 0x14($sp)
    lbu $t6, 0x20($a0)
    lbu $v0, 0x0($a1)
    move $a2, $a0
    beq $t6, $v0, 1f
     li $a3, 0x100
    sb $v0, 0x20($a0)
    lh $t7, 0x8($a1)
    nop
    sh $t7, 0x1C($a0)
    lbu $t8, 0xD($a1)
    nop
    sb $t8, 0x23($a0)
    lh $t9, 0xA($a1)
    nop
    sh $t9, 0x1E($a0)
1:
    lbu $v0, 0xC($a1)
    lbu $t0, 0x22($a2)
    nop
    beq $t0, $v0, 2f
     nop
    sb $v0, 0x22($a2)
2:
    lh $a0, 0x1C($a2)
    lbu $v1, 0x20($a2)
    beq $a3, $a0, 6f
     move $v0, $v1
    beq $v0, $zero, 6f
     li $at, 0x4
    beq $v0, $at, 3f
     addiu $t1, $a0, 0x30
    li $at, 0x1
    bne $v0, $at, 4f
     addiu $t3, $a0, -0x30
3:
    sh $t1, 0x1C($a2)
    lh $t2, 0x1C($a2)
    nop
    slti $at, $t2, 0x100
    bne $at, $zero, 5f
     nop
    b 5f
     sh $a3, 0x1C($a2)
4:
    sh $t3, 0x1C($a2)
    lh $t4, 0x1C($a2)
    nop
    bgtz $t4, 5f
     nop
    sh $zero, 0x1C($a2)
5:
    lbu $v1, 0x20($a2)
    b 13f
     nop
6:
    sltiu $at, $v0, 0x5
    beq $at, $zero, 13f
     sll $t5, $v0, 2
    lui $at, %hi(RiderBoxUpdate_table)
    addu $at, $at, $t5
    lw $t5, %lo(RiderBoxUpdate_table)($at)
    nop
    jr $t5
     nop
7:
    lbu $t6, 0x21($a2)
    lbu $v1, 0x20($a2)
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xF
    b 13f
     sb $t8, 0x21($a2)
8:
    addiu $t9, $a0, -0x25
    sh $t9, 0x1C($a2)
    lh $t0, 0x1C($a2)
    li $t1, 0x3
    bgtz $t0, 9f
     li $t2, 0x1
    sh $zero, 0x1C($a2)
9:
    sb $t1, 0x20($a2)
    sb $t2, 0x1($a1)
    li $t3, 0x63
    lui $at, %hi(scene_signal)
    sw $t3, %lo(scene_signal)($at)
    lbu $v1, 0x20($a2)
    b 13f
     nop
10:
    lbu $t4, 0x23($a2)
    nop
    slti $at, $t4, 0x10
    beq $at, $zero, 11f
     nop
    lh $t5, 0x1E($a2)
    nop
    addiu $t6, $t5, -0x9
    b 12f
     sh $t6, 0x1E($a2)
11:
    lh $t7, 0x1E($a2)
    nop
    addiu $t8, $t7, 0x9
    sh $t8, 0x1E($a2)
12:
    lbu $t9, 0x23($a2)
    lbu $v1, 0x20($a2)
    addiu $t0, $t9, 0x1
    andi $t1, $t0, 0x1F
    sb $t1, 0x23($a2)
13:
    lui $at, %hi(rider_menu)
    sb $v1, %lo(rider_menu)($at)
    lh $t2, 0x1C($a2)
    lui $at, %hi(rider_menu+0x8)
    sh $t2, %lo(rider_menu+0x8)($at)
    lbu $t3, 0x20($a2)
    li $at, 0x8
    beq $t3, $at, 14f
     lui $a0, %hi(front_draw_list)
    lui $a1, %hi(RiderBoxDraw)
    addiu $a1, $a1, %lo(RiderBoxDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
14:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.RiderBoxUpdate_table, "a", @progbits
RiderBoxUpdate_table:
    .word 13b
    .word 7b
    .word 8b
    .word 13b
    .word 10b

# @routine 800179D4 RiderBoxInit
# WHAT IT DOES: Sets the window up in the middle of the screen, still dark.
# HOW: Goes on with RiderBoxUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.RiderBoxInit, "ax", @progbits
.globl RiderBoxInit
RiderBoxInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x70
    li $t7, -0x1C
    lui $a1, %hi(RiderBoxUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x20($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(RiderBoxUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80017A10 RiderPanelsDraw
# WHAT IT DOES: Draws the four panels with the players' numbers.
# HOW: The places of those who do not play are dim, with a picture over them.
# Entry: the object. Exit: nothing.
.section .text.RiderPanelsDraw, "ax", @progbits
.globl RiderPanelsDraw
RiderPanelsDraw:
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
    li $s2, 0x100
    addiu $t7, $t6, -0x1
    slt $at, $t7, $s3
    beq $at, $zero, 2f
     nop
    b 2f
     li $s2, 0x50
2:
    lh $a0, 0x42($s6)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    addiu $s4, $s3, 0x1
    andi $s1, $s4, 0xFF
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sw $s1, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x23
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
    sw $s1, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x24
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
    sw $s1, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0xC
    lui $a1, %hi(D_800E0AB0)
    addiu $a1, $a1, %lo(D_800E0AB0)
    move $a0, $s7
    jal sprintf
     move $a2, $s4
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    addiu $a0, $a0, 0x32
    addiu $a1, $a1, 0x2
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    sw $s2, 0x10($sp)
    move $a2, $s7
    jal AsciiTextDraw
     move $a3, $zero
    li $at, 0x100
    beq $s2, $at, 3f
     li $at, 0x4
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    addiu $a0, $a0, 0x2
    addiu $a1, $a1, 0x14
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    li $t6, 0x20
    li $t7, 0x20
    li $t8, 0xF0
    sw $t8, 0x1C($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    sw $zero, 0x20($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x90
    li $at, 0x4
3:
    move $s3, $s4
    bne $s4, $at, 1b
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

# @routine 80017C34 RiderPanelsUpdate
# WHAT IT DOES: Moves the lower two panels down out of the way of the faces,
#   and then has the faces come in.
# HOW: 8 pixels a frame. The task changes the state through rider_menu. The
#   way out is run by ChosenMarksUpdate.
# Entry: the object. Exit: nothing; the state in rider_menu.
# @table 800E0ACC RiderPanelsUpdate_table
.section .text.RiderPanelsUpdate, "ax", @progbits
.globl RiderPanelsUpdate
RiderPanelsUpdate:
    addiu $sp, $sp, -0x18
    lui $t0, %hi(rider_menu)
    addiu $t0, $t0, %lo(rider_menu)
    sw $ra, 0x14($sp)
    lbu $v0, 0x30($a0)
    lbu $a1, 0x1($t0)
    lui $a3, %hi(menu_object_b)
    lw $a3, %lo(menu_object_b)($a3)
    move $a2, $a0
    beq $v0, $a1, 1f
     move $v1, $v0
    sb $a1, 0x30($a0)
    lhu $t6, 0x10($t0)
    andi $v0, $a1, 0xFF
    sh $t6, 0x28($a0)
    lhu $t7, 0x12($t0)
    move $v1, $v0
    sh $t7, 0x2A($a0)
1:
    sltiu $at, $v1, 0x5
    beq $at, $zero, 4f
     sll $t8, $v1, 2
    lui $at, %hi(RiderPanelsUpdate_table)
    addu $at, $at, $t8
    lw $t8, %lo(RiderPanelsUpdate_table)($at)
    nop
    jr $t8
     nop
2:
    lh $t2, 0x26($a2)
    lh $t9, 0x22($a2)
    addiu $t3, $t2, 0x8
    sh $t3, 0x26($a2)
    lh $t4, 0x26($a2)
    li $at, 0x24
    addiu $t1, $t9, 0x8
    bne $t4, $at, 3f
     sh $t1, 0x22($a2)
    li $t5, 0x2
    sb $t5, 0x30($a2)
    li $t6, 0x1
    sb $t6, 0x24($a3)
3:
    lbu $v0, 0x30($a2)
    nop
4:
    lui $at, %hi(rider_menu+0x1)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(RiderPanelsDraw)
    sb $v0, %lo(rider_menu+0x1)($at)
    addiu $a1, $a1, %lo(RiderPanelsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.RiderPanelsUpdate_table, "a", @progbits
RiderPanelsUpdate_table:
    .word 4b
    .word 2b
    .word 4b
    .word 4b
    .word 4b

# @routine 80017D08 RiderPanelsInit
# WHAT IT DOES: Sets the four panels up where the pak screen left them.
# HOW: Goes on with RiderPanelsUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.RiderPanelsInit, "ax", @progbits
.globl RiderPanelsInit
RiderPanelsInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v0, 0x4
    li $v1, -0x88
    li $a2, -0x60
    li $t6, 0x8C
    li $t7, 0x44
    lui $a1, %hi(RiderPanelsUpdate)
    sh $v1, 0x18($a0)
    sh $a2, 0x20($a0)
    sh $v1, 0x1A($a0)
    sh $v0, 0x22($a0)
    sh $v0, 0x1C($a0)
    sh $a2, 0x24($a0)
    sh $v0, 0x1E($a0)
    sh $v0, 0x26($a0)
    sh $t6, 0x28($a0)
    sh $t7, 0x2A($a0)
    sb $zero, 0x30($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(RiderPanelsUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80017D6C FaceRowDraw
# WHAT IT DOES: Draws the row of faces.
# HOW: A rider who is taken has his own dim picture; the others change between
#   two. The sixth stands to the left of the five when it is open.
# Entry: the object. Exit: nothing.
.section .text.FaceRowDraw, "ax", @progbits
.globl FaceRowDraw
FaceRowDraw:
    addiu $sp, $sp, -0x60
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lbu $t6, 0x24($a0)
    move $s3, $a0
    beq $t6, $zero, 13f
     move $s0, $zero
    lui $fp, %hi(loaded_blocks)
    lui $s5, %hi(player_count)
    lbu $s6, 0x4B($sp)
    lhu $s4, 0x4C($sp)
    addiu $s5, $s5, %lo(player_count)
    addiu $fp, $fp, %lo(loaded_blocks)
    move $s2, $zero
    li $s7, 0x60
1:
    lbu $a0, 0x0($s5)
    li $s1, 0x100
    blez $a0, 4f
     move $v1, $zero
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
2:
    lbu $t7, 0x5($v0)
    addiu $v1, $v1, 0x1
    bne $s0, $t7, 3f
     slt $at, $v1, $a0
    lbu $t8, 0x8($v0)
    nop
    beq $t8, $zero, 3f
     nop
    addiu $s4, $s0, 0x41
    andi $t9, $s4, 0xFFFF
    li $s1, 0x60
    move $s4, $t9
    b 4f
     li $s6, 0x1F
3:
    bne $at, $zero, 2b
     addiu $v0, $v0, 0x60C
4:
    beq $s7, $s1, 7f
     sll $t3, $s6, 1
    lbu $t0, 0x25($s3)
    li $s6, 0x21
    slti $at, $t0, 0xA
    beq $at, $zero, 5f
     addiu $s4, $s0, 0x3D
    addiu $s4, $s0, 0x37
    andi $t1, $s4, 0xFFFF
    b 6f
     move $s4, $t1
5:
    andi $t2, $s4, 0xFFFF
    move $s4, $t2
6:
    sll $t3, $s6, 1
7:
    addu $t4, $fp, $t3
    lh $a0, 0x0($t4)
    jal MemoryAddress
     nop
    lh $t5, 0x18($s3)
    lh $a1, 0x1A($s3)
    addu $a0, $t5, $s2
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    sw $s1, 0x14($sp)
    sw $zero, 0x10($sp)
    move $a2, $v0
    jal SheetSpriteDrawFull
     andi $a3, $s4, 0xFFFF
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x5
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x20
    lbu $t8, 0x22($s3)
    nop
    beq $t8, $zero, 14f
     lw $ra, 0x44($sp)
    lbu $a0, 0x0($s5)
    li $s1, 0x100
    blez $a0, 10f
     move $v1, $zero
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    li $a1, 0x5
8:
    lbu $t9, 0x5($v0)
    addiu $v1, $v1, 0x1
    bne $a1, $t9, 9f
     slt $at, $v1, $a0
    lbu $t0, 0x8($v0)
    nop
    beq $t0, $zero, 9f
     nop
    li $s1, 0x60
    li $s4, 0x46
    b 10f
     li $s6, 0x1F
9:
    bne $at, $zero, 8b
     addiu $v0, $v0, 0x60C
10:
    beq $s7, $s1, 12f
     sll $t2, $s6, 1
    lbu $t1, 0x25($s3)
    li $s6, 0x21
    slti $at, $t1, 0xA
    beq $at, $zero, 11f
     li $s4, 0x42
    b 11f
     li $s4, 0x3C
11:
    sll $t2, $s6, 1
12:
    addu $t3, $fp, $t2
    lh $a0, 0x0($t3)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $a1, 0x1A($s3)
    addiu $a0, $a0, -0x20
    sll $t4, $a0, 16
    sra $a0, $t4, 16
    sw $s1, 0x14($sp)
    sw $zero, 0x10($sp)
    move $a2, $v0
    jal SheetSpriteDrawFull
     andi $a3, $s4, 0xFFFF
13:
    lw $ra, 0x44($sp)
14:
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    lw $s5, 0x34($sp)
    lw $s6, 0x38($sp)
    lw $s7, 0x3C($sp)
    lw $fp, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 80017F94 FaceRowUpdate
# WHAT IT DOES: Brings the row of faces in from the right and then lets the
#   hands appear.
# HOW: 16 pixels a frame. The faces change every 10 frames.
# Entry: the object. Exit: nothing; the hands' state in rider_menu.
.section .text.FaceRowUpdate, "ax", @progbits
.globl FaceRowUpdate
FaceRowUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x24($a0)
    move $a2, $a0
    beq $v1, $zero, 4f
     move $v0, $v1
    li $at, 0x1
    beq $v0, $at, 1f
     li $at, 0x2
    beq $v0, $at, 3f
     li $t0, 0x1
    li $at, 0x3
    beq $v0, $at, 4f
     nop
    b 4f
     nop
1:
    lh $t6, 0x18($a2)
    lh $v0, 0x1C($a2)
    addiu $t7, $t6, -0x10
    sh $t7, 0x18($a2)
    lh $t8, 0x18($a2)
    li $t9, 0x2
    slt $at, $v0, $t8
    bne $at, $zero, 2f
     nop
    sb $t9, 0x24($a2)
    sh $v0, 0x18($a2)
2:
    lbu $v1, 0x24($a2)
    b 4f
     nop
3:
    lui $at, %hi(rider_menu+0x2)
    sb $t0, %lo(rider_menu+0x2)($at)
    lbu $v1, 0x24($a2)
    nop
4:
    beq $v1, $zero, 5f
     lui $a0, %hi(front_draw_list)
    lbu $t1, 0x25($a2)
    li $at, 0x14
    addiu $t2, $t1, 0x1
    div $zero, $t2, $at
    mfhi $t3
    sb $t3, 0x25($a2)
    nop
5:
    lui $a1, %hi(FaceRowDraw)
    addiu $a1, $a1, %lo(FaceRowDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80018060 FaceRowInit
# WHAT IT DOES: Sets the row of faces up, off the screen to the right.
# HOW: The sixth rider is shown when any player's game has him; the row then
#   stops 16 pixels further right. Goes on with FaceRowUpdate.
# Entry: the object. Exit: nothing; rider_menu says whether the sixth is shown.
.section .text.FaceRowInit, "ax", @progbits
.globl FaceRowInit
FaceRowInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(player_count)
    li $a2, -0x50
    li $t6, 0xB8
    li $t7, -0x10
    li $t8, -0x48
    li $t9, 0x12
    addiu $a1, $a1, %lo(player_count)
    sh $a2, 0x1C($a0)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1E($a0)
    sh $t9, 0x20($a0)
    sh $zero, 0x26($a0)
    sb $zero, 0x24($a0)
    sb $zero, 0x25($a0)
    sb $zero, 0x22($a0)
    sb $zero, 0x23($a0)
    lbu $t0, 0x0($a1)
    move $v0, $zero
    blez $t0, 2f
     lui $v1, %hi(save_records)
    addiu $v1, $v1, %lo(save_records)
1:
    lbu $t2, 0x4B($v1)
    lbu $t1, 0x22($a0)
    andi $t3, $t2, 0x1
    or $t5, $t1, $t3
    sb $t5, 0x22($a0)
    lui $at, %hi(rider_menu+0xE)
    sb $t5, %lo(rider_menu+0xE)($at)
    lbu $t6, 0x23($a0)
    lui $at, %hi(rider_menu+0xF)
    sb $t6, %lo(rider_menu+0xF)($at)
    lbu $t7, 0x0($a1)
    addiu $v0, $v0, 0x1
    slt $at, $v0, $t7
    bne $at, $zero, 1b
     addiu $v1, $v1, 0x78F8
2:
    lbu $t8, 0x22($a0)
    li $at, 0x1
    bne $t8, $at, 3f
     lui $a1, %hi(FaceRowUpdate)
    li $t9, -0x40
    b 4f
     sh $t9, 0x1C($a0)
3:
    sh $a2, 0x1C($a0)
4:
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FaceRowUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80018134 RiderHandsDraw
# WHAT IT DOES: Draws each player's hand under the face it points at.
# HOW: Full bright once the rider is taken, else glowing. Where hands share a
#   face each has a picture that leaves room for the others: it follows from
#   whether one of the first and third, and one of the second and fourth
#   player is there too.
# Entry: the object. Exit: nothing.
.section .text.RiderHandsDraw, "ax", @progbits
.globl RiderHandsDraw
RiderHandsDraw:
    addiu $sp, $sp, -0x58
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
    lbu $t6, 0x26($a0)
    move $fp, $a0
    beq $t6, $zero, 8f
     lui $v1, %hi(player_count)
    lbu $v1, %lo(player_count)($v1)
    move $s0, $zero
    blez $v1, 8f
     lui $s5, %hi(riders)
    lui $s6, %hi(rider_hand_sprites)
    lui $s1, %hi(menu_places)
    addiu $s1, $s1, %lo(menu_places)
    addiu $s6, $s6, %lo(rider_hand_sprites)
    addiu $s5, $s5, %lo(riders)
    move $s7, $a0
1:
    lbu $t7, 0x8($s5)
    move $s2, $zero
    move $s3, $zero
    beq $t7, $zero, 2f
     move $v0, $zero
    b 3f
     li $s4, 0x100
2:
    lhu $s4, 0x24($fp)
    nop
3:
    blez $v1, 7f
     lui $a0, %hi(menu_sprites_block)
4:
    beq $v0, $s0, 6f
     addu $t8, $s1, $s0
    addu $t0, $s1, $v0
    lb $t1, 0x0($t0)
    lb $t9, 0x0($t8)
    andi $t2, $v0, 0x1
    bne $t9, $t1, 6f
     nop
    bne $t2, $zero, 5f
     nop
    b 6f
     li $s2, 0x1
5:
    li $s3, 0x2
6:
    addiu $v0, $v0, 0x1
    slt $at, $v0, $v1
    bne $at, $zero, 4b
     nop
7:
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    sll $t3, $s2, 1
    addu $t4, $s6, $t3
    sll $t5, $s3, 1
    addu $t6, $t4, $t5
    lhu $a3, 0x0($t6)
    lh $a0, 0x18($s7)
    lh $a1, 0x20($fp)
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sw $zero, 0x20($sp)
    sw $s4, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDrawLit
     move $a2, $v0
    lui $v1, %hi(player_count)
    lbu $v1, %lo(player_count)($v1)
    addiu $s0, $s0, 0x1
    slt $at, $s0, $v1
    addiu $s5, $s5, 0x60C
    addiu $s6, $s6, 0x8
    bne $at, $zero, 1b
     addiu $s7, $s7, 0x2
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
     addiu $sp, $sp, 0x58

# @routine 800182A4 RiderHandsUpdate
# WHAT IT DOES: Puts each player's hand under the chosen face and lets the
#   hands glow.
# HOW: The faces are 32 apart; the sixth rider's hand is at the first place.
#   The brightness goes 16 frames down and 16 up.
# Entry: the object. Exit: nothing; the state in rider_menu.
.section .text.RiderHandsUpdate, "ax", @progbits
.globl RiderHandsUpdate
RiderHandsUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(rider_menu+0x2)
    lbu $a1, %lo(rider_menu+0x2)($a1)
    lbu $v0, 0x26($a0)
    move $a2, $a0
    beq $v0, $a1, 1f
     move $v1, $v0
    andi $v0, $a1, 0xFF
    move $v1, $v0
    sb $a1, 0x26($a0)
1:
    beq $v1, $zero, 9f
     lui $a0, %hi(player_count)
    lbu $a0, %lo(player_count)($a0)
    move $v0, $zero
    blez $a0, 6f
     lui $a1, %hi(riders)
    lui $a3, %hi(menu_places)
    addiu $a3, $a3, %lo(menu_places)
    addiu $a1, $a1, %lo(riders)
    li $t0, 0x5
2:
    lbu $v1, 0x5($a1)
    addu $t6, $a3, $v0
    slti $at, $v1, 0x5
    beq $at, $zero, 3f
     sll $t2, $v0, 1
    lb $t7, 0x0($t6)
    lh $t9, 0x22($a2)
    sll $t8, $t7, 5
    addu $t3, $a2, $t2
    addu $t1, $t8, $t9
    sh $t1, 0x18($t3)
    lui $a0, %hi(player_count)
    lbu $a0, %lo(player_count)($a0)
    b 5f
     addiu $v0, $v0, 0x1
3:
    bne $t0, $v1, 4f
     sll $t5, $v0, 1
    lh $t4, 0x22($a2)
    addu $t6, $a2, $t5
    lui $a0, %hi(player_count)
    sh $t4, 0x18($t6)
    lbu $a0, %lo(player_count)($a0)
    nop
4:
    addiu $v0, $v0, 0x1
5:
    slt $at, $v0, $a0
    bne $at, $zero, 2b
     addiu $a1, $a1, 0x60C
6:
    lbu $t7, 0x27($a2)
    nop
    slti $at, $t7, 0x10
    beq $at, $zero, 7f
     nop
    lh $t8, 0x24($a2)
    nop
    addiu $t9, $t8, -0x9
    b 8f
     sh $t9, 0x24($a2)
7:
    lh $t2, 0x24($a2)
    nop
    addiu $t1, $t2, 0x9
    sh $t1, 0x24($a2)
8:
    lbu $t3, 0x27($a2)
    lbu $v0, 0x26($a2)
    addiu $t5, $t3, 0x1
    andi $t4, $t5, 0x1F
    sb $t4, 0x27($a2)
9:
    lui $at, %hi(rider_menu+0x2)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(RiderHandsDraw)
    sb $v0, %lo(rider_menu+0x2)($at)
    addiu $a1, $a1, %lo(RiderHandsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800183DC RiderHandsInit
# WHAT IT DOES: Sets the hands up, not shown yet.
# HOW: 16 pixels further right when the games have the sixth rider and nothing
#   else of the extras. FaceRowInit looks at the one bit only, so with
#   more extras the hands are off by 16. Goes on with RiderHandsUpdate.
# Entry: the object. Exit: nothing.
.section .text.RiderHandsInit, "ax", @progbits
.globl RiderHandsInit
RiderHandsInit:
    lui $a2, %hi(player_count)
    addiu $a2, $a2, %lo(player_count)
    lbu $a3, 0x0($a2)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $v1, $zero
    blez $a3, 2f
     move $a1, $zero
    sll $t7, $a3, 4
    subu $t7, $t7, $a3
    sll $t7, $t7, 3
    addu $t7, $t7, $a3
    sll $t7, $t7, 5
    subu $t7, $t7, $a3
    lui $t6, %hi(save_records)
    addiu $v0, $t6, %lo(save_records)
    sll $t7, $t7, 3
    addu $a1, $t7, $v0
1:
    lbu $t8, 0x4B($v0)
    addiu $v0, $v0, 0x78F8
    sltu $at, $v0, $a1
    bne $at, $zero, 1b
     or $v1, $v1, $t8
    move $a1, $zero
2:
    li $at, 0x1
    bne $v1, $at, 3f
     li $t6, -0x18
    li $t9, -0x60
    b 4f
     sh $t9, 0x22($a0)
3:
    li $t0, -0x70
    sh $t0, 0x22($a0)
4:
    lbu $t1, 0x0($a2)
    lui $v0, %hi(menu_places)
    blez $t1, 6f
     li $t8, 0x100
    addiu $v0, $v0, %lo(menu_places)
    move $v1, $a0
5:
    lb $t2, 0x0($v0)
    lh $t4, 0x22($a0)
    sll $t3, $t2, 5
    addu $t5, $t3, $t4
    sh $t5, 0x18($v1)
    lbu $t7, 0x0($a2)
    addiu $a1, $a1, 0x1
    slt $at, $a1, $t7
    addiu $v0, $v0, 0x1
    bne $at, $zero, 5b
     addiu $v1, $v1, 0x2
6:
    lui $a1, %hi(RiderHandsUpdate)
    sh $t6, 0x20($a0)
    sb $zero, 0x26($a0)
    sh $t8, 0x24($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(RiderHandsUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800184C8 RiderFactsDraw
# WHAT IT DOES: Draws on each player's panel the rider the hand points at:
#   face, name, age, and three gifts in stars.
# HOW: Only once the hands are shown. A gift is a number of half stars. The
#   sixth rider's age is two question marks.
# Entry: the object. Exit: nothing.
.section .text.RiderFactsDraw, "ax", @progbits
.globl RiderFactsDraw
RiderFactsDraw:
    addiu $sp, $sp, -0x80
    lui $v0, %hi(board_levels_object)
    lw $v0, %lo(board_levels_object)($v0)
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
    lbu $t6, 0x26($v0)
    move $s4, $a0
    beq $t6, $zero, 24f
     lui $t7, %hi(player_count)
    lbu $t7, %lo(player_count)($t7)
    move $fp, $zero
    blez $t7, 24f
     lui $s3, %hi(riders)
    lui $s6, %hi(rider_gifts)
    lui $s5, %hi(loaded_blocks)
    addiu $s5, $s5, %lo(loaded_blocks)
    addiu $s6, $s6, %lo(rider_gifts)
    addiu $s3, $s3, %lo(riders)
    move $s2, $a0
    li $s7, 0x3
1:
    lbu $t8, 0x8($s3)
    move $s0, $zero
    bne $t8, $zero, 5f
     move $s1, $zero
    addu $v0, $s4, $fp
    lbu $t9, 0x2C($v0)
    li $v1, 0x21
    slti $at, $t9, 0xB
    bne $at, $zero, 2f
     li $t0, 0x1
    b 3f
     sb $t0, 0x30($v0)
2:
    sb $zero, 0x30($v0)
3:
    lbu $t1, 0x30($v0)
    nop
    beq $t1, $zero, 4f
     nop
    lbu $a3, 0x5($s3)
    nop
    addiu $a3, $a3, 0x3D
    andi $t2, $a3, 0xFFFF
    b 6f
     move $a3, $t2
4:
    lbu $a3, 0x5($s3)
    nop
    addiu $a3, $a3, 0x37
    andi $t3, $a3, 0xFFFF
    b 6f
     move $a3, $t3
5:
    lbu $a3, 0x5($s3)
    li $v1, 0x1F
    addiu $a3, $a3, 0x41
    andi $t4, $a3, 0xFFFF
    move $a3, $t4
6:
    sll $t5, $v1, 1
    addu $t6, $s5, $t5
    lh $a0, 0x0($t6)
    jal MemoryAddress
     sh $a3, 0x66($sp)
    lh $a0, 0x18($s2)
    lh $a1, 0x20($s2)
    addiu $a0, $a0, 0x6
    addiu $a1, $a1, 0xD
    sll $t9, $a1, 16
    sll $t7, $a0, 16
    lhu $a3, 0x66($sp)
    li $t1, 0x100
    sw $t1, 0x14($sp)
    sra $a0, $t7, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFull
     move $a2, $v0
    lh $a0, 0x3E($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x20($s2)
    lbu $a3, 0x5($s3)
    addiu $a0, $a0, 0x2
    addiu $a1, $a1, 0x28
    addiu $a3, $a3, 0x91
    andi $t6, $a3, 0xFFFF
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    move $a3, $t6
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lbu $v0, 0x5($s3)
    li $at, 0x5
    bne $v0, $at, 7f
     addiu $a0, $sp, 0x68
    li $t9, 0x3F
    li $t0, 0x3F
    sb $t9, 0x68($sp)
    sb $t0, 0x69($sp)
    b 8f
     sb $zero, 0x6A($sp)
7:
    sll $t1, $v0, 1
    lui $a2, %hi(rider_ages)
    addu $a2, $a2, $t1
    lhu $a2, %lo(rider_ages)($a2)
    lui $a1, %hi(D_800E0AB4)
    jal sprintf
     addiu $a1, $a1, %lo(D_800E0AB4)
8:
    lh $a0, 0x18($s2)
    lh $a1, 0x20($s2)
    addiu $a0, $a0, 0x70
    addiu $a1, $a1, 0xD
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    li $t6, 0x100
    sw $t6, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    addiu $a2, $sp, 0x68
    jal AsciiTextDraw
     move $a3, $zero
    lbu $t7, 0x5($s3)
    nop
    multu $t7, $s7
    mflo $t8
    addu $v0, $s6, $t8
    lbu $v1, 0x0($v0)
    nop
    bgez $v1, 9f
     sra $t9, $v1, 1
    addiu $at, $v1, 0x1
    sra $t9, $at, 1
9:
    blez $t9, 12f
     andi $t0, $v1, 0x1
10:
    lh $a0, 0x42($s5)
    jal MemoryAddress
     nop
    lh $t0, 0x18($s2)
    lh $a1, 0x20($s2)
    addu $a0, $t0, $s0
    addiu $a0, $a0, 0x5D
    addiu $a1, $a1, 0x16
    sll $t3, $a1, 16
    sll $t1, $a0, 16
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sra $a0, $t1, 16
    sra $a1, $t3, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x25
    lbu $t7, 0x5($s3)
    addiu $s1, $s1, 0x1
    multu $t7, $s7
    addiu $s0, $s0, 0xC
    mflo $t8
    addu $v0, $s6, $t8
    lbu $v1, 0x0($v0)
    nop
    bgez $v1, 11f
     sra $t9, $v1, 1
    addiu $at, $v1, 0x1
    sra $t9, $at, 1
11:
    slt $at, $s1, $t9
    bne $at, $zero, 10b
     nop
    move $s1, $zero
    andi $t0, $v1, 0x1
12:
    beq $t0, $zero, 13f
     nop
    lh $a0, 0x42($s5)
    jal MemoryAddress
     nop
    lh $t1, 0x18($s2)
    lh $a1, 0x20($s2)
    addu $a0, $t1, $s0
    addiu $a0, $a0, 0x5D
    addiu $a1, $a1, 0x16
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x26
    lbu $t8, 0x5($s3)
    nop
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    addu $v0, $s6, $t9
13:
    lbu $v1, 0x1($v0)
    move $s0, $zero
    bgez $v1, 14f
     sra $t0, $v1, 1
    addiu $at, $v1, 0x1
    sra $t0, $at, 1
14:
    blez $t0, 17f
     andi $t1, $v1, 0x1
15:
    lh $a0, 0x42($s5)
    jal MemoryAddress
     nop
    lh $t1, 0x18($s2)
    lh $a1, 0x20($s2)
    addu $a0, $t1, $s0
    addiu $a0, $a0, 0x5D
    addiu $a1, $a1, 0x22
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x25
    lbu $t8, 0x5($s3)
    addiu $s1, $s1, 0x1
    multu $t8, $s7
    addiu $s0, $s0, 0xC
    mflo $t9
    addu $v0, $s6, $t9
    lbu $v1, 0x1($v0)
    nop
    bgez $v1, 16f
     sra $t0, $v1, 1
    addiu $at, $v1, 0x1
    sra $t0, $at, 1
16:
    slt $at, $s1, $t0
    bne $at, $zero, 15b
     nop
    move $s1, $zero
    andi $t1, $v1, 0x1
17:
    beq $t1, $zero, 18f
     nop
    lh $a0, 0x42($s5)
    jal MemoryAddress
     nop
    lh $t2, 0x18($s2)
    lh $a1, 0x20($s2)
    addu $a0, $t2, $s0
    addiu $a0, $a0, 0x5D
    addiu $a1, $a1, 0x22
    sll $t5, $a1, 16
    sll $t3, $a0, 16
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sra $a0, $t3, 16
    sra $a1, $t5, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x26
    lbu $t9, 0x5($s3)
    nop
    sll $t0, $t9, 2
    subu $t0, $t0, $t9
    addu $v0, $s6, $t0
18:
    lbu $v1, 0x2($v0)
    move $s0, $zero
    bgez $v1, 19f
     sra $t1, $v1, 1
    addiu $at, $v1, 0x1
    sra $t1, $at, 1
19:
    blez $t1, 22f
     andi $t3, $v1, 0x1
20:
    lh $a0, 0x42($s5)
    jal MemoryAddress
     nop
    lh $t2, 0x18($s2)
    lh $a1, 0x20($s2)
    addu $a0, $t2, $s0
    addiu $a0, $a0, 0x5D
    addiu $a1, $a1, 0x2E
    sll $t5, $a1, 16
    sll $t3, $a0, 16
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sra $a0, $t3, 16
    sra $a1, $t5, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x25
    lbu $t9, 0x5($s3)
    addiu $s1, $s1, 0x1
    multu $t9, $s7
    addiu $s0, $s0, 0xC
    mflo $t0
    addu $t1, $s6, $t0
    lbu $v1, 0x2($t1)
    nop
    bgez $v1, 21f
     sra $t2, $v1, 1
    addiu $at, $v1, 0x1
    sra $t2, $at, 1
21:
    slt $at, $s1, $t2
    bne $at, $zero, 20b
     nop
    andi $t3, $v1, 0x1
22:
    beq $t3, $zero, 23f
     nop
    lh $a0, 0x42($s5)
    jal MemoryAddress
     nop
    lh $t4, 0x18($s2)
    lh $a1, 0x20($s2)
    addu $a0, $t4, $s0
    addiu $a0, $a0, 0x5D
    addiu $a1, $a1, 0x2E
    sll $t7, $a1, 16
    sll $t5, $a0, 16
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sra $a0, $t5, 16
    sra $a1, $t7, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x26
23:
    lui $t1, %hi(player_count)
    lbu $t1, %lo(player_count)($t1)
    addiu $fp, $fp, 0x1
    slt $at, $fp, $t1
    addiu $s3, $s3, 0x60C
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
24:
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
     addiu $sp, $sp, 0x80

# @routine 80018AA0 RiderFactsUpdate
# WHAT IT DOES: Keeps the riders' faces and facts on the panels.
# HOW: Copies the panels' places; the face changes over 20 frames until the
#   rider is taken.
# Entry: the object. Exit: nothing.
.section .text.RiderFactsUpdate, "ax", @progbits
.globl RiderFactsUpdate
RiderFactsUpdate:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    lui $v0, %hi(menu_object_c)
    move $s0, $a0
    lui $a3, %hi(riders)
    move $a2, $a0
    lw $a1, %lo(menu_object_c)($v0)
    sw $ra, 0x1C($sp)
    li $a0, 0x14
    addiu $a3, $a3, %lo(riders)
    move $v1, $zero
    li $t0, 0x4
1:
    lh $t6, 0x18($a1)
    addiu $a1, $a1, 0x2
    sh $t6, 0x18($a2)
    lh $t7, 0x1E($a1)
    addiu $a3, $a3, 0x60C
    sh $t7, 0x20($a2)
    lbu $t8, -0x604($a3)
    addu $v0, $s0, $v1
    bne $t8, $zero, 4f
     nop
    lbu $t9, 0x2C($v0)
    nop
    addiu $t1, $t9, 0x1
    div $zero, $t1, $a0
    bne $a0, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $a0, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $t1, $at, 3f
     nop
    break 6
3:
    mfhi $t2
    sb $t2, 0x2C($v0)
    nop
4:
    addiu $v1, $v1, 0x1
    bne $v1, $t0, 1b
     addiu $a2, $a2, 0x2
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(RiderFactsDraw)
    addiu $a1, $a1, %lo(RiderFactsDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80018B6C RiderFactsInit
# WHAT IT DOES: Sets the riders' faces and facts up.
# HOW: Goes on with RiderFactsUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.RiderFactsInit, "ax", @progbits
.globl RiderFactsInit
RiderFactsInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v0, -0x88
    li $v1, -0x60
    li $a2, 0x24
    li $a3, 0x4
    lui $a1, %hi(RiderFactsUpdate)
    sh $v0, 0x18($a0)
    sh $v1, 0x20($a0)
    sh $v0, 0x1A($a0)
    sh $a2, 0x22($a0)
    sh $a3, 0x1C($a0)
    sh $v1, 0x24($a0)
    sh $a3, 0x1E($a0)
    sh $a2, 0x26($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(RiderFactsUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80018BC0 ChosenMarksDraw
# WHAT IT DOES: Draws the mark of each player who has chosen a rider.
# HOW: At the size it has grown to.
# Entry: the object. Exit: nothing.
.section .text.ChosenMarksDraw, "ax", @progbits
.globl ChosenMarksDraw
ChosenMarksDraw:
    addiu $sp, $sp, -0x40
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    sw $s3, 0x34($sp)
    sw $s1, 0x2C($sp)
    move $s3, $a0
    sw $ra, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s2, 0x30($sp)
    sw $s0, 0x28($sp)
    blez $v0, 3f
     move $s1, $zero
    lui $s2, %hi(riders)
    lui $s4, %hi(loaded_blocks)
    addiu $s4, $s4, %lo(loaded_blocks)
    addiu $s2, $s2, %lo(riders)
1:
    lbu $t6, 0x8($s2)
    sll $t7, $s1, 1
    beq $t6, $zero, 2f
     nop
    lh $a0, 0x42($s4)
    jal MemoryAddress
     addu $s0, $s3, $t7
    lhu $v1, 0x40($s0)
    lh $a0, 0x18($s0)
    lh $a1, 0x20($s0)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    li $a3, 0xD
    sw $v1, 0x14($sp)
    jal SheetSpriteDraw
     sw $v1, 0x10($sp)
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    nop
2:
    addiu $s1, $s1, 0x1
    slt $at, $s1, $v0
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x60C
3:
    lw $ra, 0x3C($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80018C80 ChosenMarksUpdate
# WHAT IT DOES: Flies a mark from the rider just taken to the player's panel,
#   growing on its way; and in the end takes panels and marks off the screen.
# HOW: The way is a line drawn step by step: one along its longer side each
#   step, one along the other when the error passes the longer side; a
#   quarter of it a frame, one size more each 32nd. It ends early where the
#   mark belongs on the panel. The task starts it with state 1 in rider_menu.
#   The panels leave on their slope, 16 steps a frame, the way PakPanelsUpdate
#   brought them in, with the marks kept in place on them.
# Entry: the object. Exit: nothing; the marks' states in rider_menu, the
#   panels moved.
.section .text.ChosenMarksUpdate, "ax", @progbits
.globl ChosenMarksUpdate
ChosenMarksUpdate:
    addiu $sp, $sp, -0x28
    lui $t6, %hi(player_count)
    lbu $t6, %lo(player_count)($t6)
    lui $t0, %hi(menu_object_c)
    sw $s0, 0x14($sp)
    lw $t0, %lo(menu_object_c)($t0)
    sw $ra, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    move $a3, $a0
    move $t5, $a0
    blez $t6, 29f
     move $s0, $zero
    lui $s1, %hi(rider_menu)
    addiu $s1, $s1, %lo(rider_menu)
    move $t2, $a0
    li $s3, -0x1
    li $s2, 0x1
    li $ra, 0x3
    li $t4, 0x20
1:
    lbu $v0, 0x3($s1)
    lbu $a0, 0x68($t2)
    nop
    beq $v0, $a0, 2f
     move $v1, $a0
    andi $a0, $v0, 0xFF
    move $v1, $a0
    sb $v0, 0x68($t2)
2:
    beq $v1, $zero, 3f
     move $v0, $v1
    beq $v1, $s2, 4f
     sll $t7, $s0, 2
    li $at, 0x2
    beq $v1, $at, 14f
     sll $t3, $s0, 1
    lui $v1, %hi(player_count)
    lbu $v1, %lo(player_count)($v1)
    beq $v0, $ra, 27f
     nop
    b 28f
     addiu $s0, $s0, 0x1
3:
    lui $v1, %hi(player_count)
    lbu $v1, %lo(player_count)($v1)
    b 28f
     addiu $s0, $s0, 0x1
4:
    subu $t7, $t7, $s0
    sll $t7, $t7, 5
    addu $t7, $t7, $s0
    sll $t7, $t7, 2
    subu $t7, $t7, $s0
    sll $t7, $t7, 2
    lui $v1, %hi(riders+0x5)
    addu $v1, $v1, $t7
    lbu $v1, %lo(riders+0x5)($v1)
    sll $t3, $s0, 1
    slti $at, $v1, 0x5
    addu $a2, $t0, $t3
    beq $at, $zero, 5f
     addu $v0, $a3, $t3
    sll $t1, $v1, 5
    addiu $t1, $t1, -0x40
    sll $t8, $t1, 16
    b 6f
     sra $t1, $t8, 16
5:
    li $at, 0x5
    bne $v1, $at, 6f
     li $t1, 0x50
    b 6f
     li $t1, -0x70
6:
    lh $v1, 0x18($a2)
    lh $t9, 0x20($a2)
    addiu $t7, $v1, 0x38
    subu $t6, $t7, $t1
    sh $t6, 0x28($v0)
    lh $a0, 0x28($v0)
    addiu $t7, $t9, 0x20
    sh $t7, 0x30($v0)
    bgez $a0, 7f
     sh $s2, 0x48($v0)
    multu $a0, $s3
    sh $s3, 0x48($v0)
    mflo $t8
    sh $t8, 0x28($v0)
    nop
7:
    lh $a0, 0x30($v0)
    lui $v1, %hi(player_count)
    bgez $a0, 8f
     nop
    multu $a0, $s3
    mflo $t9
    sh $t9, 0x30($v0)
    nop
8:
    lh $t6, 0x28($v0)
    sb $zero, 0x60($t2)
    bgez $t6, 9f
     sra $t7, $t6, 5
    addiu $at, $t6, 0x1F
    sra $t7, $at, 5
9:
    sb $t7, 0x64($t2)
    lh $a0, 0x28($v0)
    lh $t9, 0x30($v0)
    bgez $a0, 10f
     sra $t8, $a0, 2
    addiu $at, $a0, 0x3
    sra $t8, $at, 2
10:
    slt $at, $a0, $t9
    beq $at, $zero, 13f
     sh $t8, 0x58($v0)
    li $t6, 0x1
    sb $t6, 0x60($t2)
    lh $t7, 0x30($v0)
    nop
    bgez $t7, 11f
     sra $t8, $t7, 5
    addiu $at, $t7, 0x1F
    sra $t8, $at, 5
11:
    sb $t8, 0x64($t2)
    lh $t9, 0x30($v0)
    nop
    bgez $t9, 12f
     sra $t6, $t9, 2
    addiu $at, $t9, 0x3
    sra $t6, $at, 2
12:
    sh $t6, 0x58($v0)
13:
    li $t7, -0x8
    sh $t1, 0x18($v0)
    sh $t7, 0x20($v0)
    sh $s2, 0x40($v0)
    sh $zero, 0x50($v0)
    li $t8, 0x2
    sb $t8, 0x68($t2)
    lbu $v1, %lo(player_count)($v1)
    b 27f
     andi $a0, $t8, 0xFF
14:
    andi $t9, $s0, 0x1
    move $t1, $zero
    beq $t9, $zero, 15f
     addu $v0, $a3, $t3
    sll $a1, $s2, 16
    sra $t6, $a1, 16
    b 16f
     move $a1, $t6
15:
    sll $a1, $s3, 16
    sra $t7, $a1, 16
    move $a1, $t7
16:
    lh $t8, 0x58($v0)
    addu $a2, $t0, $t3
    blez $t8, 26f
     nop
17:
    lbu $t9, 0x60($t2)
    nop
    beq $t9, $zero, 18f
     nop
    lh $t6, 0x20($v0)
    lh $t8, 0x38($v0)
    lh $t9, 0x28($v0)
    addu $t7, $t6, $a1
    addu $t6, $t8, $t9
    sh $t6, 0x38($v0)
    lh $v1, 0x38($v0)
    lh $a0, 0x30($v0)
    sh $t7, 0x20($v0)
    slt $at, $v1, $a0
    bne $at, $zero, 19f
     subu $t6, $v1, $a0
    lh $t7, 0x18($v0)
    lh $t8, 0x48($v0)
    sh $t6, 0x38($v0)
    addu $t9, $t7, $t8
    b 19f
     sh $t9, 0x18($v0)
18:
    lh $t7, 0x18($v0)
    lh $t8, 0x48($v0)
    lh $t6, 0x38($v0)
    addu $t9, $t7, $t8
    lh $t7, 0x30($v0)
    lh $a0, 0x28($v0)
    addu $t8, $t6, $t7
    sh $t8, 0x38($v0)
    lh $v1, 0x38($v0)
    sh $t9, 0x18($v0)
    slt $at, $v1, $a0
    bne $at, $zero, 19f
     subu $t7, $v1, $a0
    lh $t9, 0x20($v0)
    sh $t7, 0x38($v0)
    addu $t6, $t9, $a1
    sh $t6, 0x20($v0)
19:
    lh $t8, 0x50($v0)
    nop
    addiu $t9, $t8, 0x1
    sh $t9, 0x50($v0)
    lbu $t7, 0x64($t2)
    lh $t6, 0x50($v0)
    nop
    div $zero, $t6, $t7
    bne $t7, $zero, 20f
     nop
    break 7
20:
    li $at, -0x1
    bne $t7, $at, 21f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 21f
     nop
    break 6
21:
    mfhi $t8
    bne $t8, $zero, 22f
     nop
    lh $t9, 0x40($v0)
    nop
    addiu $t6, $t9, 0x1
    sh $t6, 0x40($v0)
22:
    lh $t7, 0x40($v0)
    nop
    slti $at, $t7, 0x21
    bne $at, $zero, 23f
     nop
    sh $t4, 0x40($v0)
23:
    lh $t9, 0x18($a2)
    lh $t8, 0x18($v0)
    addiu $t6, $t9, 0x38
    bne $t8, $t6, 25f
     addu $t9, $t5, $t3
    lh $t9, 0x20($a2)
    lh $t7, 0x20($v0)
    addiu $t8, $t9, 0x18
    bne $t7, $t8, 24f
     li $t6, 0x3
    sb $t6, 0x68($t2)
    sh $t4, 0x40($v0)
    lbu $a0, 0x68($t2)
    b 26f
     nop
24:
    addu $t9, $t5, $t3
25:
    lh $t7, 0x58($t9)
    addiu $t1, $t1, 0x1
    slt $at, $t1, $t7
    bne $at, $zero, 17b
     nop
    lbu $a0, 0x68($t2)
    nop
26:
    lui $v1, %hi(player_count)
    lbu $v1, %lo(player_count)($v1)
    nop
27:
    addiu $s0, $s0, 0x1
28:
    slt $at, $s0, $v1
    addiu $s1, $s1, 0x1
    addiu $t2, $t2, 0x1
    bne $at, $zero, 1b
     sb $a0, 0x2($s1)
29:
    lbu $t8, 0x30($t0)
    li $ra, 0x3
    bne $ra, $t8, 38f
     move $t1, $zero
    li $t4, 0x10
    li $t3, -0x114
    li $t2, 0x4
    move $v1, $zero
30:
    move $v0, $t0
    move $a0, $a3
31:
    slti $at, $v1, 0x2
    beq $at, $zero, 32f
     andi $t6, $v1, 0x1
    b 33f
     li $a1, -0x1
32:
    li $a1, 0x1
33:
    beq $t6, $zero, 34f
     li $a2, -0x1
    b 34f
     li $a2, 0x1
34:
    lh $t9, 0x18($v0)
    nop
    addu $t7, $t9, $a1
    bne $v1, $zero, 35f
     sh $t7, 0x18($v0)
    lhu $t8, 0x2C($t0)
    lhu $t6, 0x2A($t0)
    nop
    addu $t9, $t8, $t6
    sh $t9, 0x2C($t0)
35:
    lhu $t7, 0x2C($t0)
    lhu $t8, 0x28($t0)
    nop
    slt $at, $t7, $t8
    bne $at, $zero, 36f
     nop
    lh $t6, 0x20($v0)
    nop
    addu $t9, $t6, $a2
    bne $v1, $ra, 36f
     sh $t9, 0x20($v0)
    lhu $t7, 0x2C($t0)
    lhu $t8, 0x28($t0)
    nop
    subu $t6, $t7, $t8
    sh $t6, 0x2C($t0)
36:
    lh $t9, 0x18($v0)
    addiu $v1, $v1, 0x1
    addiu $t7, $t9, 0x38
    sh $t7, 0x18($a0)
    lh $t8, 0x20($v0)
    addiu $v0, $v0, 0x2
    addiu $t6, $t8, 0x18
    addiu $a0, $a0, 0x2
    bne $v1, $t2, 31b
     sh $t6, 0x1E($a0)
    lh $t9, 0x18($t0)
    addiu $t1, $t1, 0x1
    bne $t3, $t9, 37f
     li $t7, 0x4
    b 38f
     sb $t7, 0x30($t0)
37:
    bne $t1, $t4, 30b
     move $v1, $zero
38:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(ChosenMarksDraw)
    addiu $a1, $a1, %lo(ChosenMarksDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800191A0 ChosenMarksInit
# WHAT IT DOES: Starts the object of the chosen riders' marks.
# HOW: Goes on with ChosenMarksUpdate from the next frame.
# Entry: the object. Exit: nothing.
.section .text.ChosenMarksInit, "ax", @progbits
.globl ChosenMarksInit
ChosenMarksInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(ChosenMarksUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ChosenMarksUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
