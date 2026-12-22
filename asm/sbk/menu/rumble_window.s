# The window about the Rumble Pak: what each player's pad holds, the messages
# while it is looked for, and the question at the end.

.set noreorder
.set noat
.set nomacro

# @routine 800305B8 RumbleWindowDraw
# WHAT IT DOES: Draws the Rumble Pak window with what its state asks for: the
#   list of the four pads, or a message, and with it the answers or the button.
# HOW: The list needs more room, so its top is 8 higher and its bottom 8 lower
#   than the message's. A pad past the players is "NO ENTRY" and dim.
# Entry: self, the window. Exit: nothing.
.section .text.RumbleWindowDraw, "ax", @progbits
.globl RumbleWindowDraw
RumbleWindowDraw:
    addiu $sp, $sp, -0x80
    sw $ra, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    lbu $t6, 0x22($a0)
    li $at, 0x8
    bne $t6, $at, 1f
     move $s1, $a0
    b 2f
     li $s6, 0x8
1:
    move $s6, $zero
2:
    lui $s5, %hi(loaded_blocks)
    addiu $s5, $s5, %lo(loaded_blocks)
    lh $a0, 0x52($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s1)
    lh $t9, 0x1A($s1)
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sw $zero, 0x18($sp)
    subu $a1, $t9, $s6
    lh $t4, 0x1C($s1)
    addiu $a1, $a1, -0x4
    addiu $a0, $a0, -0x4
    sll $t7, $a0, 16
    sll $t0, $a1, 16
    sra $a1, $t0, 16
    sra $a0, $t7, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x2
    jal SheetSpriteDrawLit
     sw $t4, 0x1C($sp)
    lh $a0, 0x52($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s1)
    lh $t7, 0x1A($s1)
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sw $zero, 0x18($sp)
    subu $a1, $t7, $s6
    lh $t2, 0x1C($s1)
    addiu $a1, $a1, -0x4
    addiu $a0, $a0, 0xD4
    sll $t5, $a0, 16
    sll $t8, $a1, 16
    sra $a1, $t8, 16
    sra $a0, $t5, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x4
    jal SheetSpriteDrawLit
     sw $t2, 0x1C($sp)
    move $s2, $zero
3:
    lh $a0, 0x52($s5)
    jal MemoryAddress
     nop
    lh $t3, 0x18($s1)
    lh $t6, 0x1A($s1)
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sw $zero, 0x18($sp)
    subu $a1, $t6, $s6
    lh $t1, 0x1C($s1)
    addiu $a1, $a1, -0x4
    addu $a0, $t3, $s2
    sll $t4, $a0, 16
    sll $t7, $a1, 16
    sra $a1, $t7, 16
    sra $a0, $t4, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x3
    jal SheetSpriteDrawLit
     sw $t1, 0x1C($sp)
    lh $a0, 0x52($s5)
    jal MemoryAddress
     nop
    lh $t2, 0x18($s1)
    lh $t5, 0x1A($s1)
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a1, $t5, $s6
    lh $t0, 0x1C($s1)
    addiu $a1, $a1, 0x24
    addu $a0, $t2, $s2
    sll $t3, $a0, 16
    sll $t6, $a1, 16
    sra $a1, $t6, 16
    sra $a0, $t3, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x8
    jal SheetSpriteDrawLit
     sw $t0, 0x1C($sp)
    addiu $s2, $s2, 0x10
    slti $at, $s2, 0xE0
    bne $at, $zero, 3b
     nop
    lh $a0, 0x52($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s1)
    lh $t3, 0x1A($s1)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a1, $t3, $s6
    lh $t8, 0x1C($s1)
    addiu $a1, $a1, 0x24
    addiu $a0, $a0, -0x4
    sll $t1, $a0, 16
    sll $t4, $a1, 16
    sra $a1, $t4, 16
    sra $a0, $t1, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x7
    jal SheetSpriteDrawLit
     sw $t8, 0x1C($sp)
    lh $a0, 0x52($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s1)
    lh $t1, 0x1A($s1)
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a1, $t1, $s6
    lh $t6, 0x1C($s1)
    addiu $a1, $a1, 0x24
    addiu $a0, $a0, 0xD4
    sll $t9, $a0, 16
    sll $t2, $a1, 16
    sra $a1, $t2, 16
    sra $a0, $t9, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x9
    jal SheetSpriteDrawLit
     sw $t6, 0x1C($sp)
    move $s2, $zero
    li $s3, 0xE0
4:
    lh $a0, 0x52($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s1)
    lh $t9, 0x1A($s1)
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t4, 0x1C($s1)
    addiu $a0, $a0, -0x4
    addu $a1, $t9, $s2
    sll $t0, $a1, 16
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    sra $a1, $t0, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x5
    jal SheetSpriteDrawLit
     sw $t4, 0x1C($sp)
    lh $a0, 0x52($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s1)
    lh $t7, 0x1A($s1)
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t2, 0x1C($s1)
    addiu $a0, $a0, 0xD4
    addu $a1, $t7, $s2
    sll $t8, $a1, 16
    sll $t5, $a0, 16
    sra $a0, $t5, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x6
    jal SheetSpriteDrawLit
     sw $t2, 0x1C($sp)
    move $s0, $zero
5:
    lh $a0, 0x52($s5)
    jal MemoryAddress
     nop
    lh $t3, 0x18($s1)
    lh $t6, 0x1A($s1)
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t1, 0x1C($s1)
    addu $a0, $t3, $s0
    addu $a1, $t6, $s2
    sll $t7, $a1, 16
    sll $t4, $a0, 16
    sra $a0, $t4, 16
    sra $a1, $t7, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0xB
    jal SheetSpriteDrawLit
     sw $t1, 0x1C($sp)
    addiu $s0, $s0, 0x10
    bne $s0, $s3, 5b
     nop
    addiu $s2, $s2, 0x10
    slti $at, $s2, 0x30
    bne $at, $zero, 4b
     nop
    lbu $t2, 0x22($s1)
    li $at, 0x8
    bne $t2, $at, 11f
     lui $t3, %hi(rumble_messages)
    move $v0, $zero
    move $s2, $zero
6:
    lui $t7, %hi(player_count)
    lbu $t7, %lo(player_count)($t7)
    ori $t3, $zero, 0xFFFC
    li $t4, 0x7
    addiu $s4, $v0, 0x1
    li $t5, 0x19
    ori $t6, $zero, 0xFFFF
    slt $at, $v0, $t7
    sh $t3, 0x60($sp)
    sh $t4, 0x62($sp)
    sh $s4, 0x64($sp)
    sh $t5, 0x66($sp)
    beq $at, $zero, 9f
     sh $t6, 0x68($sp)
    lui $t8, %hi(pad_has_rumble)
    addu $t8, $t8, $v0
    lbu $t8, %lo(pad_has_rumble)($t8)
    li $at, 0x1
    bne $t8, $at, 7f
     lui $s0, %hi(text_not_used)
    lui $s0, %hi(text_rumble_pak)
    b 8f
     addiu $s0, $s0, %lo(text_rumble_pak)
7:
    addiu $s0, $s0, %lo(text_not_used)
8:
    lhu $s3, 0x1C($s1)
    b 10f
     lh $t1, 0x1A($s1)
9:
    lui $s0, %hi(text_no_entry)
    addiu $s0, $s0, %lo(text_no_entry)
    li $s3, 0x60
    lh $t1, 0x1A($s1)
10:
    lh $a0, 0x18($s1)
    subu $t2, $t1, $s6
    addu $a1, $t2, $s2
    addiu $a0, $a0, 0x10
    sll $t9, $a0, 16
    sll $t3, $a1, 16
    sra $a1, $t3, 16
    sra $a0, $t9, 16
    sw $zero, 0x14($sp)
    sw $s3, 0x10($sp)
    addiu $a2, $sp, 0x60
    jal TextDrawColour
     move $a3, $zero
    lh $t7, 0x1A($s1)
    lh $a0, 0x18($s1)
    subu $t8, $t7, $s6
    addu $a1, $t8, $s2
    addiu $a0, $a0, 0x40
    sll $t5, $a0, 16
    sll $t9, $a1, 16
    sra $a1, $t9, 16
    sra $a0, $t5, 16
    sw $zero, 0x14($sp)
    sw $s3, 0x10($sp)
    move $a2, $s0
    jal TextDrawColour
     move $a3, $zero
    li $at, 0x4
    move $v0, $s4
    bne $s4, $at, 6b
     addiu $s2, $s2, 0x10
    b 12f
     lbu $v0, 0x22($s1)
11:
    lhu $t1, 0x24($s1)
    lh $t4, 0x1C($s1)
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 2
    lh $a0, 0x18($s1)
    lh $a1, 0x1A($s1)
    addu $t2, $t2, $t1
    sll $t2, $t2, 3
    addiu $t3, $t3, %lo(rumble_messages)
    addu $a2, $t2, $t3
    sw $zero, 0x14($sp)
    move $a3, $zero
    jal TextDrawColour
     sw $t4, 0x10($sp)
    lbu $v0, 0x22($s1)
12:
    li $at, 0x9
    bne $v0, $at, 15f
     lui $s0, %hi(rumble_order)
    addiu $s0, $s0, %lo(rumble_order)
    lbu $t5, 0x9($s0)
    li $s3, 0x60
    bne $t5, $zero, 13f
     nop
    b 13f
     li $s3, 0x100
13:
    lh $a0, 0x42($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s1)
    lh $a1, 0x1A($s1)
    addiu $a0, $a0, 0x4C
    addiu $a1, $a1, 0x10
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x17
    li $at, 0x100
    bne $s3, $at, 14f
     li $s3, 0x100
    b 14f
     li $s3, 0x60
    li $s3, 0x100
14:
    lh $a0, 0x42($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s1)
    lh $a1, 0x1A($s1)
    addiu $a0, $a0, 0x4C
    addiu $a1, $a1, 0x20
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    sw $zero, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x18
    lh $a0, 0x42($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s1)
    lh $t0, 0x1A($s1)
    lbu $t1, 0x9($s0)
    li $t5, 0x20
    li $t6, 0x20
    sll $t2, $t1, 4
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a1, $t0, $t2
    lh $t7, 0x1E($s1)
    addiu $a1, $a1, 0x10
    addiu $a0, $a0, 0x4C
    sll $t8, $a0, 16
    sll $t3, $a1, 16
    sra $a1, $t3, 16
    sra $a0, $t8, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x12
    jal SheetSpriteDrawLit
     sw $t7, 0x1C($sp)
    lbu $v0, 0x22($s1)
    nop
15:
    li $at, 0x1
    beq $v0, $at, 16f
     li $at, 0x3
    beq $v0, $at, 16f
     li $at, 0x8
    bne $v0, $at, 17f
     lw $ra, 0x4C($sp)
16:
    lh $a0, 0x42($s5)
    jal MemoryAddress
     nop
    lhu $a3, 0x20($s1)
    lh $a0, 0x18($s1)
    lh $t1, 0x1A($s1)
    slti $t3, $a3, 0x8
    xori $t3, $t3, 0x1
    addu $a1, $t1, $s6
    addiu $a1, $a1, 0x20
    addiu $a3, $t3, 0x5
    addiu $a0, $a0, 0xD0
    sll $t8, $a0, 16
    andi $t4, $a3, 0xFFFF
    sll $t0, $a1, 16
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sra $a1, $t0, 16
    move $a3, $t4
    sra $a0, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $ra, 0x4C($sp)
17:
    lw $s0, 0x30($sp)
    lw $s1, 0x34($sp)
    lw $s2, 0x38($sp)
    lw $s3, 0x3C($sp)
    lw $s4, 0x40($sp)
    lw $s5, 0x44($sp)
    lw $s6, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 80030CC4 RumbleWindowRun
# WHAT IT DOES: Runs the Rumble Pak window: takes the screen's orders, fades in
#   and out, and keeps the button blinking or the cursor glowing.
# HOW: The state is copied from rumble_order when it differs and written back at
#   the end, so the fades can go on to the next state by themselves. State 5
#   removes the window.
# Entry: self, the window. Exit: rumble_order.state, the state it is in now.
# @table 800E1020 RumbleWindowRun_table
.section .text.RumbleWindowRun, "ax", @progbits
.globl RumbleWindowRun
RumbleWindowRun:
    addiu $sp, $sp, -0x18
    lui $a3, %hi(rumble_order)
    addiu $a3, $a3, %lo(rumble_order)
    sw $ra, 0x14($sp)
    lbu $v0, 0x22($a0)
    lbu $a1, 0x2($a3)
    move $a2, $a0
    beq $v0, $a1, 1f
     move $v1, $v0
    sb $a1, 0x22($a0)
    lhu $t6, 0x4($a3)
    li $t7, 0x100
    andi $v0, $a1, 0xFF
    sh $zero, 0x20($a0)
    move $v1, $v0
    sh $t7, 0x1E($a0)
    sh $t6, 0x24($a0)
1:
    sltiu $at, $v1, 0xA
    beq $at, $zero, 15f
     sll $t8, $v1, 2
    lui $at, %hi(RumbleWindowRun_table)
    addu $at, $at, $t8
    lw $t8, %lo(RumbleWindowRun_table)($at)
    nop
    jr $t8
     nop
2:
    lh $t9, 0x1C($a2)
    li $t2, 0x100
    addiu $t0, $t9, 0x28
    sh $t0, 0x1C($a2)
    lh $t1, 0x1C($a2)
    nop
    slti $at, $t1, 0x100
    bne $at, $zero, 4f
     nop
    sh $t2, 0x1C($a2)
    lbu $t3, 0x8($a3)
    li $at, 0x1
    bne $t3, $at, 3f
     li $t5, 0x1
    li $t4, 0x3
    b 4f
     sb $t4, 0x22($a2)
3:
    sb $t5, 0x22($a2)
4:
    lbu $v0, 0x22($a2)
    b 15f
     nop
5:
    lhu $t6, 0x20($a2)
    lbu $v0, 0x22($a2)
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xF
    b 15f
     sh $t8, 0x20($a2)
6:
    lbu $v0, 0x22($a2)
    b 15f
     sh $zero, 0x20($a2)
7:
    lhu $t9, 0x20($a2)
    lbu $v0, 0x22($a2)
    addiu $t0, $t9, 0x1
    andi $t1, $t0, 0xF
    b 15f
     sh $t1, 0x20($a2)
8:
    lh $t2, 0x1C($a2)
    li $t5, 0x5
    addiu $t3, $t2, -0x28
    sh $t3, 0x1C($a2)
    lh $t4, 0x1C($a2)
    nop
    bgtz $t4, 9f
     nop
    sh $zero, 0x1C($a2)
    sb $t5, 0x22($a2)
9:
    lbu $v0, 0x22($a2)
    b 15f
     nop
10:
    lbu $v0, 0x22($a2)
    b 15f
     sh $zero, 0x20($a2)
11:
    lhu $t6, 0x20($a2)
    lbu $v0, 0x22($a2)
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xF
    b 15f
     sh $t8, 0x20($a2)
12:
    lhu $t9, 0x20($a2)
    nop
    slti $at, $t9, 0x10
    beq $at, $zero, 13f
     nop
    lh $t0, 0x1E($a2)
    nop
    addiu $t1, $t0, -0x9
    b 14f
     sh $t1, 0x1E($a2)
13:
    lh $t2, 0x1E($a2)
    nop
    addiu $t3, $t2, 0x9
    sh $t3, 0x1E($a2)
14:
    lhu $t4, 0x20($a2)
    lbu $v0, 0x22($a2)
    addiu $t5, $t4, 0x1
    andi $t6, $t5, 0x1F
    sh $t6, 0x20($a2)
15:
    lui $at, %hi(rumble_order+0x2)
    sb $v0, %lo(rumble_order+0x2)($at)
    lbu $t7, 0x22($a2)
    li $at, 0x5
    bne $t7, $at, 16f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 17f
     lw $ra, 0x14($sp)
16:
    lui $a1, %hi(RumbleWindowDraw)
    addiu $a1, $a1, %lo(RumbleWindowDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
17:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.RumbleWindowRun_table, "a", @progbits
RumbleWindowRun_table:
    .word 2b
    .word 5b
    .word 6b
    .word 7b
    .word 8b
    .word 15b
    .word 15b
    .word 10b
    .word 11b
    .word 12b

# @routine 80030EA8 RumbleWindowInit
# WHAT IT DOES: Sets the Rumble Pak window up, dark until it is told to open.
# HOW: Its place and state 6, in which it only waits.
# Entry: self, the window. Exit: nothing.
.section .text.RumbleWindowInit, "ax", @progbits
.globl RumbleWindowInit
RumbleWindowInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x70
    li $t7, -0x1C
    li $t8, 0x6
    lui $a1, %hi(RumbleWindowRun)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $t8, 0x22($a0)
    sh $zero, 0x1C($a0)
    sh $zero, 0x20($a0)
    sh $zero, 0x24($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(RumbleWindowRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
