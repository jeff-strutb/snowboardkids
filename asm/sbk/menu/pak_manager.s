# The screen that lists the notes on a Controller Pak and erases them: its
# buttons, the list, the free space, the backgrounds, and its two windows.

.set noreorder
.set noat
.set nomacro

# @routine 80030EF0 PakJobButtonsDraw
# WHAT IT DOES: Draws the two buttons at the top of the pak screen.
# HOW: The chosen one is bright, the other half as bright, and the glowing
#   cursor lies over the chosen one.
# Entry: self, the row of buttons. Exit: nothing.
.section .text.PakJobButtonsDraw, "ax", @progbits
.globl PakJobButtonsDraw
PakJobButtonsDraw:
    lui $t6, %hi(pak_screen)
    lbu $t6, %lo(pak_screen)($t6)
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    move $s0, $a0
    bne $t6, $zero, 1f
     sw $ra, 0x34($sp)
    b 2f
     li $v1, 0x100
1:
    li $v1, 0x80
2:
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     sh $v1, 0x3A($sp)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lhu $v1, 0x3A($sp)
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    li $a3, 0x1
    jal SheetSpriteDrawLit
     sw $v1, 0x1C($sp)
    lhu $v1, 0x3A($sp)
    li $at, 0x100
    bne $v1, $at, 3f
     lui $a0, %hi(menu_sprites_block)
    b 4f
     li $v1, 0x80
3:
    li $v1, 0x100
4:
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     sh $v1, 0x3A($sp)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lhu $v1, 0x3A($sp)
    addiu $a0, $a0, 0x70
    sll $t9, $a0, 16
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sra $a0, $t9, 16
    sw $zero, 0x20($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    li $a3, 0x2
    jal SheetSpriteDrawLit
     sw $v1, 0x1C($sp)
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lui $t4, %hi(pak_screen)
    lbu $t4, %lo(pak_screen)($t4)
    lh $t3, 0x18($s0)
    lh $a1, 0x1A($s0)
    sll $t5, $t4, 3
    li $t8, 0x20
    li $t9, 0x20
    subu $t5, $t5, $t4
    sll $t5, $t5, 4
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t0, 0x1C($s0)
    addu $a0, $t3, $t5
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x5
    jal SheetSpriteDrawLit
     sw $t0, 0x1C($sp)
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80031038 PakJobButtonsRun
# WHAT IT DOES: Runs the top buttons: their cursor glows while the player picks
#   between them and holds still once he is past them.
# HOW: The brightness falls for 16 frames and rises for 16.
# Entry: self, the row of buttons. Exit: nothing.
.section .text.PakJobButtonsRun, "ax", @progbits
.globl PakJobButtonsRun
PakJobButtonsRun:
    lui $v0, %hi(pak_screen+0x3)
    lbu $v0, %lo(pak_screen+0x3)($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    beq $v0, $zero, 1f
     move $a2, $a0
    li $at, 0x1
    beq $v0, $at, 4f
     li $t4, 0x100
    li $at, 0x2
    beq $v0, $at, 4f
     nop
    b 5f
     nop
1:
    lhu $t6, 0x1E($a2)
    nop
    slti $at, $t6, 0x10
    beq $at, $zero, 2f
     nop
    lh $t7, 0x1C($a2)
    nop
    addiu $t8, $t7, -0x8
    b 3f
     sh $t8, 0x1C($a2)
2:
    lh $t9, 0x1C($a2)
    nop
    addiu $t0, $t9, 0x8
    sh $t0, 0x1C($a2)
3:
    lhu $t1, 0x1E($a2)
    nop
    addiu $t2, $t1, 0x1
    andi $t3, $t2, 0x1F
    b 5f
     sh $t3, 0x1E($a2)
4:
    sh $t4, 0x1C($a2)
    sh $zero, 0x1E($a2)
5:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PakJobButtonsDraw)
    addiu $a1, $a1, %lo(PakJobButtonsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800310EC PakJobButtonsInit
# WHAT IT DOES: Sets the top buttons up.
# HOW: Their place and full brightness.
# Entry: self, the row of buttons. Exit: nothing.
.section .text.PakJobButtonsInit, "ax", @progbits
.globl PakJobButtonsInit
PakJobButtonsInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x68
    li $t7, -0x44
    li $t8, 0x100
    lui $a1, %hi(PakJobButtonsRun)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sh $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(PakJobButtonsRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003112C PakReplyButtonsDraw
# WHAT IT DOES: Draws the two buttons at the bottom of the pak screen.
# HOW: Both are half bright until the player gets to them; then the chosen one
#   is bright and has the cursor over it.
# Entry: self, the row of buttons. Exit: nothing.
.section .text.PakReplyButtonsDraw, "ax", @progbits
.globl PakReplyButtonsDraw
PakReplyButtonsDraw:
    lui $v0, %hi(pak_screen)
    addiu $v0, $v0, %lo(pak_screen)
    lbu $t6, 0x3($v0)
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    li $at, 0x2
    move $s0, $a0
    bne $t6, $at, 2f
     sw $ra, 0x34($sp)
    lbu $t7, 0x2($v0)
    li $t0, 0x80
    bne $t7, $zero, 1f
     li $v1, 0x80
    b 3f
     li $v1, 0x100
1:
    b 3f
     li $t0, 0x100
2:
    li $v1, 0x80
    li $t0, 0x80
3:
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    sh $v1, 0x3A($sp)
    jal MemoryAddress
     sh $t0, 0x38($sp)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lhu $v1, 0x3A($sp)
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    li $a3, 0x3
    jal SheetSpriteDrawLit
     sw $v1, 0x1C($sp)
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lhu $t0, 0x38($sp)
    addiu $a0, $a0, 0x70
    sll $t1, $a0, 16
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sra $a0, $t1, 16
    sw $zero, 0x20($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    li $a3, 0x4
    jal SheetSpriteDrawLit
     sw $t0, 0x1C($sp)
    lui $t5, %hi(pak_screen+0x3)
    lbu $t5, %lo(pak_screen+0x3)($t5)
    li $at, 0x2
    bne $t5, $at, 4f
     lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lui $t7, %hi(pak_screen+0x2)
    lbu $t7, %lo(pak_screen+0x2)($t7)
    lh $t6, 0x18($s0)
    lh $a1, 0x1A($s0)
    sll $t8, $t7, 3
    li $t2, 0x20
    li $t3, 0x20
    subu $t8, $t8, $t7
    sll $t8, $t8, 4
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t4, 0x1C($s0)
    addu $a0, $t6, $t8
    sll $t9, $a0, 16
    sra $a0, $t9, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x5
    jal SheetSpriteDrawLit
     sw $t4, 0x1C($sp)
4:
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80031294 PakReplyButtonsRun
# WHAT IT DOES: Runs the bottom buttons: their cursor glows while the player
#   picks between them.
# HOW: The brightness falls for 16 frames and rises for 16.
# Entry: self, the row of buttons. Exit: nothing.
.section .text.PakReplyButtonsRun, "ax", @progbits
.globl PakReplyButtonsRun
PakReplyButtonsRun:
    lui $v0, %hi(pak_screen+0x3)
    lbu $v0, %lo(pak_screen+0x3)($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    beq $v0, $zero, 3f
     move $a2, $a0
    li $at, 0x1
    beq $v0, $at, 3f
     li $at, 0x2
    bne $v0, $at, 3f
     nop
    lhu $t6, 0x1E($a0)
    nop
    slti $at, $t6, 0x10
    beq $at, $zero, 1f
     nop
    lh $t7, 0x1C($a0)
    nop
    addiu $t8, $t7, -0x8
    b 2f
     sh $t8, 0x1C($a0)
1:
    lh $t9, 0x1C($a2)
    nop
    addiu $t0, $t9, 0x8
    sh $t0, 0x1C($a2)
2:
    lhu $t1, 0x1E($a2)
    nop
    addiu $t2, $t1, 0x1
    andi $t3, $t2, 0x1F
    sh $t3, 0x1E($a2)
3:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PakReplyButtonsDraw)
    addiu $a1, $a1, %lo(PakReplyButtonsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80031330 PakReplyButtonsInit
# WHAT IT DOES: Sets the bottom buttons up.
# HOW: Their place and full brightness.
# Entry: self, the row of buttons. Exit: nothing.
.section .text.PakReplyButtonsInit, "ax", @progbits
.globl PakReplyButtonsInit
PakReplyButtonsInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x68
    li $t7, 0x48
    li $t8, 0x100
    lui $a1, %hi(PakReplyButtonsRun)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sh $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(PakReplyButtonsRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80031370 PakSpaceDraw
# WHAT IT DOES: Draws how many notes and how many pages the pak has room for.
# HOW: Fills a text with spaces and writes the digits into it from the last
#   place back: two places for the notes, three for the pages.
# Entry: self, the count. Exit: nothing.
.section .text.PakSpaceDraw, "ax", @progbits
.globl PakSpaceDraw
PakSpaceDraw:
    addiu $sp, $sp, -0x40
    sw $ra, 0x1C($sp)
    sw $a0, 0x40($sp)
    addiu $v0, $sp, 0x34
    addiu $v1, $sp, 0x3C
    ori $t1, $zero, 0xFFFE
1:
    addiu $v0, $v0, 0x2
    sltu $at, $v0, $v1
    bne $at, $zero, 1b
     sh $t1, -0x2($v0)
    lui $v0, %hi(pak_free_notes)
    lw $v0, %lo(pak_free_notes)($v0)
    move $a0, $zero
    addiu $v1, $sp, 0x36
    li $t0, 0xA
2:
    div $zero, $v0, $t0
    bne $t0, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $t0, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 4f
     nop
    break 6
4:
    addiu $v1, $v1, -0x2
    mfhi $t6
    mflo $v0
    sh $t6, 0x2($v1)
    bne $v0, $zero, 2b
     nop
    lw $t8, 0x40($sp)
    ori $t7, $zero, 0xFFFF
    sh $t7, 0x38($sp)
    lh $a1, 0x1A($t8)
    lh $a0, 0x18($t8)
    li $t9, 0x100
    li $t3, 0x8
    sw $t3, 0x14($sp)
    sw $t9, 0x10($sp)
    addiu $a2, $sp, 0x34
    jal TextDrawColour
     li $a3, 0x1
    lw $t2, 0x40($sp)
    li $t0, 0xA
    ori $t1, $zero, 0xFFFE
    addiu $v0, $sp, 0x34
    addiu $v1, $sp, 0x3C
5:
    addiu $v0, $v0, 0x2
    sltu $at, $v0, $v1
    bne $at, $zero, 5b
     sh $t1, -0x2($v0)
    lui $v0, %hi(pak_free_bytes)
    lw $v0, %lo(pak_free_bytes)($v0)
    move $a0, $zero
    bgez $v0, 6f
     sra $t4, $v0, 8
    addiu $at, $v0, 0xFF
    sra $t4, $at, 8
6:
    move $v0, $t4
    addiu $v1, $sp, 0x38
7:
    div $zero, $v0, $t0
    bne $t0, $zero, 8f
     nop
    break 7
8:
    li $at, -0x1
    bne $t0, $at, 9f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 9f
     nop
    break 6
9:
    addiu $v1, $v1, -0x2
    mfhi $t5
    mflo $v0
    sh $t5, 0x2($v1)
    bne $v0, $zero, 7b
     nop
    ori $t6, $zero, 0xFFFF
    sh $t6, 0x3A($sp)
    lh $a1, 0x1E($t2)
    lh $a0, 0x1C($t2)
    li $t7, 0x100
    li $t8, 0x8
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    addiu $a2, $sp, 0x34
    jal TextDrawColour
     li $a3, 0x1
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x40
    jr $ra
     nop

# @routine 800314E0 PakSpaceRun
# WHAT IT DOES: Has the free space drawn each frame.
# HOW: Puts it on the drawing list.
# Entry: self, the count. Exit: nothing.
.section .text.PakSpaceRun, "ax", @progbits
.globl PakSpaceRun
PakSpaceRun:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PakSpaceDraw)
    addiu $a1, $a1, %lo(PakSpaceDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80031510 PakSpaceInit
# WHAT IT DOES: Sets the count of free space up.
# HOW: The places of its two numbers, on one line.
# Entry: self, the count. Exit: nothing.
.section .text.PakSpaceInit, "ax", @progbits
.globl PakSpaceInit
PakSpaceInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v0, 0x34
    li $t6, -0x24
    li $t7, 0x5C
    lui $a1, %hi(PakSpaceRun)
    sh $t6, 0x18($a0)
    sh $v0, 0x1A($a0)
    sh $t7, 0x1C($a0)
    sh $v0, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(PakSpaceRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80031550 PakNoteListDraw
# WHAT IT DOES: Draws five of the pak's notes: number, name, game code, company
#   code and size in pages, and the cursor.
# HOW: The first note on show is the chosen one less the cursor's row. The
#   pak's own letters lie 16 past the font's; what is not a digit or a capital
#   in a code is a space. An extension letter goes behind a point after the
#   name. The chosen note is bright while the player picks one.
# Entry: self, the list. Exit: nothing.
.section .text.PakNoteListDraw, "ax", @progbits
.globl PakNoteListDraw
PakNoteListDraw:
    addiu $sp, $sp, -0xD8
    lui $a1, %hi(pak_screen)
    addiu $a1, $a1, %lo(pak_screen)
    lbu $v0, 0x4($a1)
    sw $s4, 0x40($sp)
    move $s4, $a0
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    bne $v0, $zero, 1f
     sw $s0, 0x30($sp)
    lbu $fp, 0x1($a1)
    b 4f
     move $s6, $zero
1:
    li $at, 0x4
    bne $v0, $at, 2f
     nop
    lbu $fp, 0x1($a1)
    nop
    addiu $fp, $fp, -0x4
    andi $t6, $fp, 0xFFFF
    b 3f
     move $fp, $t6
2:
    lbu $t7, 0x1($a1)
    nop
    subu $fp, $t7, $v0
    andi $t8, $fp, 0xFFFF
    move $fp, $t8
3:
    move $s6, $zero
4:
    addiu $s3, $sp, 0xB6
    addiu $s2, $sp, 0x84
    li $s1, 0xA
    ori $s0, $zero, 0xFFFE
5:
    lui $a1, %hi(pak_screen)
    addiu $a1, $a1, %lo(pak_screen)
    lbu $t9, 0x3($a1)
    li $s5, 0xE0
    bgtz $t9, 6f
     move $v1, $zero
    b 7f
     move $v0, $fp
6:
    lbu $t0, 0x1($a1)
    move $v0, $fp
    bne $t0, $fp, 7f
     li $s5, 0xE0
    b 7f
     li $s5, 0x100
7:
    slti $at, $v0, 0x9
    beq $at, $zero, 8f
     addiu $t2, $v0, 0x1
    sh $s0, 0xB0($sp)
    b 9f
     li $v1, -0x4
8:
    li $t1, 0x1
    sh $t1, 0xB0($sp)
9:
    div $zero, $t2, $s1
    ori $t4, $zero, 0xFFFF
    sh $t4, 0xB4($sp)
    bne $s1, $zero, 10f
     nop
    break 7
10:
    li $at, -0x1
    bne $s1, $at, 11f
     lui $at, 0x8000                      # 0x80000000
    bne $t2, $at, 11f
     nop
    break 6
11:
    li $t1, 0x8
    addiu $a2, $sp, 0xB0
    li $a3, 0x1
    mfhi $t3
    sh $t3, 0xB2($sp)
    lh $t8, 0x1A($s4)
    lh $t5, 0x18($s4)
    addu $a1, $t8, $s6
    addu $a0, $t5, $v1
    sll $t6, $a0, 16
    sll $t9, $a1, 16
    sra $a1, $t9, 16
    sra $a0, $t6, 16
    sw $t1, 0x14($sp)
    jal TextDrawColour
     sw $s5, 0x10($sp)
    lui $t3, %hi(pak_notes)
    addiu $t3, $t3, %lo(pak_notes)
    sll $t2, $fp, 5
    addu $s7, $t2, $t3
    lhu $t4, 0x8($s7)
    move $a1, $zero
    beq $t4, $zero, 34f
     nop
    sll $t5, $fp, 5
    move $a3, $zero
    addu $a2, $t5, $t3
    addiu $a0, $sp, 0x88
12:
    lbu $v1, 0xE($a2)
    addiu $a2, $a2, 0x1
    bne $v1, $zero, 13f
     slti $at, $v1, 0x10
    bne $a3, $zero, 13f
     nop
    move $a3, $a1
13:
    beq $at, $zero, 14f
     addiu $a1, $a1, 0x1
    b 15f
     sh $s0, 0x0($a0)
14:
    addiu $t6, $v1, -0x10
    sh $t6, 0x0($a0)
15:
    slti $at, $a1, 0x10
    bne $at, $zero, 12b
     addiu $a0, $a0, 0x2
    lbu $v1, 0xA($s7)
    sh $s0, 0xA8($sp)
    beq $v1, $zero, 17f
     sh $s0, 0xAA($sp)
    bne $a3, $zero, 16f
     addiu $t8, $sp, 0x88
    li $a3, 0x10
16:
    sll $t7, $a3, 1
    addu $v0, $t7, $t8
    li $t9, 0x2C
    addiu $t0, $v1, -0x10
    sh $t9, 0x0($v0)
    sh $t0, 0x2($v0)
17:
    ori $t1, $zero, 0xFFFF
    sh $t1, 0xAC($sp)
    lh $t2, 0x1E($s4)
    lh $a0, 0x1C($s4)
    addu $a1, $t2, $s6
    sll $t4, $a1, 16
    li $t3, 0x8
    sw $t3, 0x14($sp)
    sra $a1, $t4, 16
    sw $s5, 0x10($sp)
    addiu $a2, $sp, 0x88
    jal TextDrawColour
     li $a3, 0x1
    lw $a3, 0x4($s7)
    li $a2, 0x18
    addiu $a0, $sp, 0x7C
18:
    srlv $t7, $a3, $a2
    andi $t8, $t7, 0xFF
    slti $at, $t8, 0x30
    bne $at, $zero, 19f
     move $v1, $t8
    slti $at, $t8, 0x5B
    bne $at, $zero, 20f
     slti $at, $v1, 0x41
19:
    b 23f
     sh $s0, 0x0($a0)
    slti $at, $v1, 0x41
20:
    bne $at, $zero, 21f
     addiu $t9, $v1, -0x37
    b 23f
     sh $t9, 0x0($a0)
21:
    slti $at, $v1, 0x3A
    bne $at, $zero, 22f
     addiu $t0, $v1, -0x30
    b 23f
     sh $s0, 0x0($a0)
22:
    sh $t0, 0x0($a0)
23:
    addiu $a0, $a0, 0x2
    sltu $at, $a0, $s2
    bne $at, $zero, 18b
     addiu $a2, $a2, -0x8
    ori $t1, $zero, 0xFFFF
    sh $t1, 0x84($sp)
    lh $t2, 0x22($s4)
    lh $a0, 0x20($s4)
    addu $a1, $t2, $s6
    sll $t4, $a1, 16
    li $t3, 0x8
    sw $t3, 0x14($sp)
    sra $a1, $t4, 16
    sw $s5, 0x10($sp)
    addiu $a2, $sp, 0x7C
    jal TextDrawColour
     li $a3, 0x1
    lhu $a3, 0x8($s7)
    addiu $a0, $sp, 0x7C
    li $a2, 0x8
24:
    srav $t7, $a3, $a2
    andi $t8, $t7, 0xFF
    slti $at, $t8, 0x30
    bne $at, $zero, 25f
     move $v1, $t8
    slti $at, $t8, 0x5B
    bne $at, $zero, 26f
     slti $at, $v1, 0x41
25:
    b 29f
     sh $s0, 0x0($a0)
    slti $at, $v1, 0x41
26:
    bne $at, $zero, 27f
     addiu $t9, $v1, -0x37
    b 29f
     sh $t9, 0x0($a0)
27:
    slti $at, $v1, 0x3A
    bne $at, $zero, 28f
     addiu $t0, $v1, -0x30
    b 29f
     sh $s0, 0x0($a0)
28:
    sh $t0, 0x0($a0)
29:
    addiu $a2, $a2, -0x8
    slti $at, $a2, -0x7
    beq $at, $zero, 24b
     addiu $a0, $a0, 0x2
    ori $t1, $zero, 0xFFFF
    sh $t1, 0x80($sp)
    lh $t2, 0x26($s4)
    lh $a0, 0x24($s4)
    addu $a1, $t2, $s6
    sll $t4, $a1, 16
    li $t3, 0x8
    sw $t3, 0x14($sp)
    sra $a1, $t4, 16
    sw $s5, 0x10($sp)
    addiu $a2, $sp, 0x7C
    jal TextDrawColour
     li $a3, 0x1
    move $a1, $zero
    addiu $v0, $sp, 0xB0
30:
    addiu $v0, $v0, 0x2
    sltu $at, $v0, $s3
    bne $at, $zero, 30b
     sh $s0, -0x2($v0)
    lw $v0, 0x0($s7)
    move $a0, $zero
    srl $t6, $v0, 8
    move $v0, $t6
    addiu $v1, $sp, 0xB4
31:
    div $zero, $v0, $s1
    addiu $v1, $v1, -0x2
    bne $s1, $zero, 32f
     nop
    break 7
32:
    li $at, -0x1
    bne $s1, $at, 33f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 33f
     nop
    break 6
33:
    mfhi $t7
    mflo $v0
    sh $t7, 0x2($v1)
    bne $v0, $zero, 31b
     nop
    ori $t8, $zero, 0xFFFF
    sh $t8, 0xB6($sp)
    lh $t9, 0x2A($s4)
    lh $a0, 0x28($s4)
    addu $a1, $t9, $s6
    sll $t0, $a1, 16
    li $t2, 0x8
    sw $t2, 0x14($sp)
    sra $a1, $t0, 16
    sw $s5, 0x10($sp)
    addiu $a2, $sp, 0xB0
    jal TextDrawColour
     li $a3, 0x1
34:
    addiu $fp, $fp, 0x1
    addiu $s6, $s6, 0x10
    li $at, 0x50
    andi $t4, $fp, 0xFFFF
    bne $s6, $at, 5b
     move $fp, $t4
    lui $t5, %hi(pak_screen+0x3)
    lbu $t5, %lo(pak_screen+0x3)($t5)
    lui $s0, %hi(loaded_blocks)
    beq $t5, $zero, 35f
     addiu $s0, $s0, %lo(loaded_blocks)
    lh $a0, 0x42($s0)
    jal MemoryAddress
     nop
    lh $t3, 0x2E($s4)
    lh $a0, 0x2C($s4)
    lui $t6, %hi(pak_screen+0x4)
    lbu $t6, %lo(pak_screen+0x4)($t6)
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sw $zero, 0x18($sp)
    sll $t7, $t6, 4
    lh $t2, 0x30($s4)
    addu $a1, $t3, $t7
    sll $t8, $a1, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x6
    jal SheetSpriteDrawLit
     sw $t2, 0x1C($sp)
    lh $a0, 0x42($s0)
    jal MemoryAddress
     nop
    lh $a0, 0x2C($s4)
    lh $t6, 0x2E($s4)
    lui $t3, %hi(pak_screen+0x4)
    lbu $t3, %lo(pak_screen+0x4)($t3)
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sw $zero, 0x18($sp)
    sll $t7, $t3, 4
    lh $t2, 0x30($s4)
    addiu $a0, $a0, 0x80
    addu $a1, $t6, $t7
    sll $t8, $a1, 16
    sll $t4, $a0, 16
    sra $a0, $t4, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x7
    jal SheetSpriteDrawLit
     sw $t2, 0x1C($sp)
35:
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
     addiu $sp, $sp, 0xD8

# @routine 80031A88 PakNoteListRun
# WHAT IT DOES: Runs the list of notes: its cursor glows while the player picks
#   a note and holds still otherwise.
# HOW: The brightness falls for 16 frames and rises for 16.
# Entry: self, the list. Exit: nothing.
.section .text.PakNoteListRun, "ax", @progbits
.globl PakNoteListRun
PakNoteListRun:
    lui $t6, %hi(pak_screen+0x3)
    lbu $t6, %lo(pak_screen+0x3)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x1
    sw $ra, 0x14($sp)
    bne $t6, $at, 3f
     move $a2, $a0
    lhu $t7, 0x32($a0)
    nop
    slti $at, $t7, 0x10
    beq $at, $zero, 1f
     nop
    lh $t8, 0x30($a0)
    nop
    addiu $t9, $t8, -0x9
    b 2f
     sh $t9, 0x30($a0)
1:
    lh $t0, 0x30($a2)
    nop
    addiu $t1, $t0, 0x9
    sh $t1, 0x30($a2)
2:
    lhu $t2, 0x32($a2)
    nop
    addiu $t3, $t2, 0x1
    andi $t4, $t3, 0x1F
    b 4f
     sh $t4, 0x32($a2)
3:
    li $t5, 0x100
    sh $t5, 0x30($a2)
    sh $zero, 0x32($a2)
4:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PakNoteListDraw)
    addiu $a1, $a1, %lo(PakNoteListDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80031B24 PakNoteListInit
# WHAT IT DOES: Sets the list of notes up.
# HOW: The places of its columns on the first row, and the cursor's.
# Entry: self, the list. Exit: nothing.
.section .text.PakNoteListInit, "ax", @progbits
.globl PakNoteListInit
PakNoteListInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v0, -0x20
    li $v1, -0x84
    li $t6, -0x6A
    li $t7, 0x2C
    li $t8, 0x54
    li $t9, 0x69
    li $t0, -0x1F
    li $t1, 0x100
    lui $a1, %hi(PakNoteListRun)
    sh $v1, 0x18($a0)
    sh $v0, 0x1A($a0)
    sh $t6, 0x1C($a0)
    sh $v0, 0x1E($a0)
    sh $t7, 0x20($a0)
    sh $v0, 0x22($a0)
    sh $t8, 0x24($a0)
    sh $v0, 0x26($a0)
    sh $t9, 0x28($a0)
    sh $v0, 0x2A($a0)
    sh $v1, 0x2C($a0)
    sh $t0, 0x2E($a0)
    sh $t1, 0x30($a0)
    sh $zero, 0x32($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(PakNoteListRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80031BA0 PakBackdropDraw
# WHAT IT DOES: Draws the pak screen's background.
# HOW: Hands its tiles to TileMapDraw.
# Entry: self, the background. Exit: nothing.
.section .text.PakBackdropDraw, "ax", @progbits
.globl PakBackdropDraw
PakBackdropDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    move $t6, $a0
    lh $a2, 0x18($t6)
    lh $a3, 0x1A($t6)
    addiu $a0, $a0, 0x1C
    jal TileMapDraw
     move $a1, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80031BD4 PakBackdropRun
# WHAT IT DOES: Has the background drawn each frame.
# HOW: Puts it on the backgrounds' drawing list.
# Entry: self, the background. Exit: nothing.
.section .text.PakBackdropRun, "ax", @progbits
.globl PakBackdropRun
PakBackdropRun:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(back_draw_list)
    lui $a1, %hi(PakBackdropDraw)
    addiu $a1, $a1, %lo(PakBackdropDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(back_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80031C04 PakBackdropInit
# WHAT IT DOES: Sets the pak screen's background up.
# HOW: Reads the loaded picture's layout and moves it 16 across and down.
# Entry: self, the background. Exit: nothing.
.section .text.PakBackdropInit, "ax", @progbits
.globl PakBackdropInit
PakBackdropInit:
    move $a2, $a0
    addiu $sp, $sp, -0x18
    lui $a0, %hi(background_block)
    sw $ra, 0x14($sp)
    lh $a0, %lo(background_block)($a0)
    jal MemoryAddress
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    move $a1, $v0
    jal TileMapOpen
     addiu $a0, $a2, 0x1C
    lw $a0, 0x18($sp)
    li $v0, 0x10
    lh $t6, 0x24($a0)
    lh $t7, 0x26($a0)
    lui $a1, %hi(PakBackdropRun)
    addiu $a1, $a1, %lo(PakBackdropRun)
    sh $v0, 0x1C($a0)
    sh $v0, 0x1E($a0)
    sh $t6, 0x18($a0)
    jal ObjectSetUpdate
     sh $t7, 0x1A($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80031C6C LonePictureDraw
# WHAT IT DOES: Draws the background of the screen LogoOpen makes.
# HOW: Hands its tiles to TileMapDraw, with 1 where the pak screen has 0.
# Entry: self, the background. Exit: nothing.
.section .text.LonePictureDraw, "ax", @progbits
.globl LonePictureDraw
LonePictureDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    move $t6, $a0
    lh $a2, 0x18($t6)
    lh $a3, 0x1A($t6)
    addiu $a0, $a0, 0x1C
    jal TileMapDraw
     li $a1, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80031CA0 LonePictureRun
# WHAT IT DOES: Has that background drawn each frame.
# HOW: Puts it on the backgrounds' drawing list.
# Entry: self, the background. Exit: nothing.
.section .text.LonePictureRun, "ax", @progbits
.globl LonePictureRun
LonePictureRun:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(back_draw_list)
    lui $a1, %hi(LonePictureDraw)
    addiu $a1, $a1, %lo(LonePictureDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(back_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80031CD0 LonePictureInit
# WHAT IT DOES: Sets the background of the screen LogoOpen makes up.
# HOW: Reads the loaded picture's layout and moves it 16 across and 32 down.
# Entry: self, the background. Exit: nothing.
.section .text.LonePictureInit, "ax", @progbits
.globl LonePictureInit
LonePictureInit:
    move $a2, $a0
    addiu $sp, $sp, -0x18
    lui $a0, %hi(background_block)
    sw $ra, 0x14($sp)
    lh $a0, %lo(background_block)($a0)
    jal MemoryAddress
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    move $a1, $v0
    jal TileMapOpen
     addiu $a0, $a2, 0x1C
    lw $a0, 0x18($sp)
    li $t6, 0x10
    lh $t8, 0x24($a0)
    lh $t9, 0x26($a0)
    li $t7, 0x20
    lui $a1, %hi(LonePictureRun)
    addiu $a1, $a1, %lo(LonePictureRun)
    sh $t6, 0x1C($a0)
    sh $t7, 0x1E($a0)
    sh $t8, 0x18($a0)
    jal ObjectSetUpdate
     sh $t9, 0x1A($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80031D3C EraseFailedDraw
# WHAT IT DOES: Draws the window that says "COULD NOT ERASE THE NOTE."
# HOW: Its frame is four wide tiles of one sheet. The button to press blinks
#   once the window is open.
# Entry: self, the window. Exit: nothing.
.section .text.EraseFailedDraw, "ax", @progbits
.globl EraseFailedDraw
EraseFailedDraw:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    move $s0, $a0
    lui $a0, %hi(loaded_blocks+0x48)
    sw $ra, 0x34($sp)
    lh $a0, %lo(loaded_blocks+0x48)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t8, 0x1C($s0)
    sw $zero, 0x20($sp)
    move $a2, $v0
    move $a3, $zero
    jal SheetSpriteDrawLit
     sw $t8, 0x1C($sp)
    lui $a0, %hi(loaded_blocks+0x48)
    lh $a0, %lo(loaded_blocks+0x48)($a0)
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
    addiu $a0, $a0, 0x40
    sll $t9, $a0, 16
    sra $a0, $t9, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x1
    jal SheetSpriteDrawLit
     sw $t3, 0x1C($sp)
    lui $a0, %hi(loaded_blocks+0x48)
    lh $a0, %lo(loaded_blocks+0x48)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t8, 0x1C($s0)
    addiu $a0, $a0, 0x78
    sll $t4, $a0, 16
    sra $a0, $t4, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x1
    jal SheetSpriteDrawLit
     sw $t8, 0x1C($sp)
    lui $a0, %hi(loaded_blocks+0x48)
    lh $a0, %lo(loaded_blocks+0x48)($a0)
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
    addiu $a0, $a0, 0xB0
    sll $t9, $a0, 16
    sra $a0, $t9, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x2
    jal SheetSpriteDrawLit
     sw $t3, 0x1C($sp)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lh $t8, 0x1C($s0)
    addiu $a0, $a0, 0x4
    addiu $a1, $a1, 0x4
    sll $t6, $a1, 16
    sll $t4, $a0, 16
    lui $a2, %hi(text_could_not_erase)
    addiu $a2, $a2, %lo(text_could_not_erase)
    sra $a0, $t4, 16
    sra $a1, $t6, 16
    sw $zero, 0x14($sp)
    move $a3, $zero
    jal TextDrawColour
     sw $t8, 0x10($sp)
    lbu $t9, 0x20($s0)
    li $at, 0x1
    bne $t9, $at, 1f
     lui $a0, %hi(loaded_blocks+0x48)
    lh $a0, %lo(loaded_blocks+0x48)($a0)
    jal MemoryAddress
     nop
    lhu $a3, 0x1E($s0)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    slti $t4, $a3, 0x8
    xori $t4, $t4, 0x1
    addiu $a3, $t4, 0x5
    addiu $a0, $a0, 0xD4
    addiu $a1, $a1, 0x24
    sll $t2, $a1, 16
    sll $t0, $a0, 16
    andi $t5, $a3, 0xFFFF
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    move $a3, $t5
    sra $a0, $t0, 16
    sra $a1, $t2, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
1:
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80031F40 EraseFailedRun
# WHAT IT DOES: Runs the "COULD NOT ERASE THE NOTE." window: fades it in, lets
#   its button blink, and fades it out when the screen says so.
# HOW: The state is copied from erase_failed_state when it differs and written back at
#   the end. State 3 removes the window.
# Entry: self, the window. Exit: erase_failed_state, the state it is in now.
.section .text.EraseFailedRun, "ax", @progbits
.globl EraseFailedRun
EraseFailedRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(erase_failed_state)
    lbu $v0, %lo(erase_failed_state)($v0)
    lbu $v1, 0x20($a0)
    move $a2, $a0
    beq $v1, $v0, 1f
     move $a1, $v1
    andi $v1, $v0, 0xFF
    move $a1, $v1
    sb $v0, 0x20($a0)
1:
    beq $a1, $zero, 2f
     li $at, 0x1
    beq $a1, $at, 4f
     li $at, 0x2
    beq $a1, $at, 5f
     li $at, 0x3
    beq $a1, $at, 7f
     nop
    b 7f
     nop
2:
    lh $t6, 0x1C($a2)
    li $t9, 0x100
    addiu $t7, $t6, 0x28
    sh $t7, 0x1C($a2)
    lh $t8, 0x1C($a2)
    li $t0, 0x1
    slti $at, $t8, 0x100
    bne $at, $zero, 3f
     nop
    sh $t9, 0x1C($a2)
    sb $t0, 0x20($a2)
3:
    lbu $v1, 0x20($a2)
    b 7f
     nop
4:
    lhu $t1, 0x1E($a2)
    lbu $v1, 0x20($a2)
    addiu $t2, $t1, 0x1
    andi $t3, $t2, 0xF
    b 7f
     sh $t3, 0x1E($a2)
5:
    lh $t4, 0x1C($a2)
    li $t7, 0x3
    addiu $t5, $t4, -0x28
    sh $t5, 0x1C($a2)
    lh $t6, 0x1C($a2)
    nop
    bgtz $t6, 6f
     nop
    sh $zero, 0x1C($a2)
    sb $t7, 0x20($a2)
6:
    lbu $v1, 0x20($a2)
    nop
7:
    lui $at, %hi(erase_failed_state)
    sb $v1, %lo(erase_failed_state)($at)
    lbu $t8, 0x20($a2)
    li $at, 0x3
    bne $t8, $at, 8f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 9f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(EraseFailedDraw)
    addiu $a1, $a1, %lo(EraseFailedDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003205C EraseFailedInit
# WHAT IT DOES: Sets the "COULD NOT ERASE THE NOTE." window up.
# HOW: Its place, dark and opening.
# Entry: self, the window. Exit: nothing.
.section .text.EraseFailedInit, "ax", @progbits
.globl EraseFailedInit
EraseFailedInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x70
    li $t7, -0x1C
    lui $a1, %hi(EraseFailedRun)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $zero, 0x20($a0)
    sh $zero, 0x1C($a0)
    sh $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EraseFailedRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003209C EraseSureDraw
# WHAT IT DOES: Draws the "ARE YOU SURE?" window, its two answers and the cursor.
# HOW: Corners first, then the top and bottom edges column by column, then the
#   middle row by row. The answer under the cursor is bright, the other dim.
# Entry: self, the window. Exit: nothing.
.section .text.EraseSureDraw, "ax", @progbits
.globl EraseSureDraw
EraseSureDraw:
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
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x2
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x90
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
    move $s1, $zero
1:
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $t2, 0x18($s2)
    lh $a1, 0x1A($s2)
    addu $a0, $t2, $s1
    addiu $a0, $a0, 0x10
    sll $t3, $a0, 16
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sra $a0, $t3, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x3
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $t7, 0x18($s2)
    lh $a1, 0x1A($s2)
    addu $a0, $t7, $s1
    addiu $a0, $a0, 0x10
    addiu $a1, $a1, 0x30
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x8
    addiu $s1, $s1, 0x10
    slti $at, $s1, 0x80
    bne $at, $zero, 1b
     nop
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a1, 0x1A($s2)
    lh $a0, 0x18($s2)
    addiu $a1, $a1, 0x30
    sll $t4, $a1, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a1, $t4, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x7
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x90
    addiu $a1, $a1, 0x30
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x9
    move $s1, $zero
    li $s3, 0x80
2:
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $t4, 0x1A($s2)
    lh $a0, 0x18($s2)
    addu $a1, $t4, $s1
    addiu $a1, $a1, 0x10
    sll $t5, $a1, 16
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sra $a1, $t5, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x5
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $t1, 0x1A($s2)
    addiu $a0, $a0, 0x90
    addu $a1, $t1, $s1
    addiu $a1, $a1, 0x10
    sll $t2, $a1, 16
    sll $t9, $a0, 16
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a0, $t9, 16
    sra $a1, $t2, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x6
    move $s0, $zero
3:
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $t6, 0x18($s2)
    lh $t9, 0x1A($s2)
    addu $a0, $t6, $s0
    addu $a1, $t9, $s1
    addiu $a1, $a1, 0x10
    addiu $a0, $a0, 0x10
    sll $t7, $a0, 16
    sll $t0, $a1, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sra $a1, $t0, 16
    sra $a0, $t7, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0xB
    addiu $s0, $s0, 0x10
    bne $s0, $s3, 3b
     nop
    addiu $s1, $s1, 0x10
    li $at, 0x20
    bne $s1, $at, 2b
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x1C
    addiu $a1, $a1, 0x4
    sll $t6, $a1, 16
    sll $t4, $a0, 16
    lui $a2, %hi(text_are_you_sure)
    li $t8, 0x100
    sw $t8, 0x10($sp)
    addiu $a2, $a2, %lo(text_are_you_sure)
    sra $a0, $t4, 16
    sra $a1, $t6, 16
    sw $zero, 0x14($sp)
    jal TextDrawColour
     li $a3, 0x1
    lhu $t9, 0x1E($s2)
    li $s0, 0x60
    bne $t9, $zero, 4f
     nop
    b 4f
     li $s0, 0x100
4:
    lh $a0, 0x48($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x2C
    addiu $a1, $a1, 0x18
    sll $t2, $a1, 16
    sll $t0, $a0, 16
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a0, $t0, 16
    sra $a1, $t2, 16
    sw $zero, 0x20($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x17
    li $at, 0x100
    bne $s0, $at, 5f
     li $s0, 0x100
    b 5f
     li $s0, 0x60
    li $s0, 0x100
5:
    lh $a0, 0x48($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x2C
    addiu $a1, $a1, 0x28
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x18
    lh $a0, 0x48($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $t4, 0x1A($s2)
    lhu $t5, 0x1E($s2)
    li $t9, 0x20
    li $t0, 0x20
    sll $t6, $t5, 4
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a1, $t4, $t6
    lhu $t1, 0x1C($s2)
    addiu $a1, $a1, 0x18
    addiu $a0, $a0, 0x2C
    sll $t2, $a0, 16
    sll $t7, $a1, 16
    sra $a1, $t7, 16
    sra $a0, $t2, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x12
    jal SheetSpriteDrawLit
     sw $t1, 0x1C($sp)
    lw $ra, 0x44($sp)
    lw $s0, 0x30($sp)
    lw $s1, 0x34($sp)
    lw $s2, 0x38($sp)
    lw $s3, 0x3C($sp)
    lw $s4, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80032534 EraseSureRun
# WHAT IT DOES: Runs the "ARE YOU SURE?" window: follows the player's answer and
#   makes the cursor glow until the screen leaves the question.
# HOW: The brightness falls for 16 frames and rises for 16. The window goes as
#   soon as pak_screen.part is not 3.
# Entry: self, the window. Exit: nothing.
.section .text.EraseSureRun, "ax", @progbits
.globl EraseSureRun
EraseSureRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(pak_screen)
    lbu $t7, 0x20($a0)
    addiu $v0, $v0, %lo(pak_screen)
    lbu $t6, 0x2($v0)
    slti $at, $t7, 0x10
    move $a2, $a0
    beq $at, $zero, 1f
     sh $t6, 0x1E($a0)
    lhu $t8, 0x1C($a0)
    nop
    addiu $t9, $t8, -0x9
    b 2f
     sh $t9, 0x1C($a0)
1:
    lhu $t0, 0x1C($a2)
    nop
    addiu $t1, $t0, 0x9
    sh $t1, 0x1C($a2)
2:
    lbu $t2, 0x20($a2)
    li $at, 0x3
    addiu $t3, $t2, 0x1
    andi $t4, $t3, 0x1F
    sb $t4, 0x20($a2)
    lbu $t5, 0x3($v0)
    lui $a0, %hi(front_draw_list)
    beq $t5, $at, 3f
     addiu $a0, $a0, %lo(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 4f
     lw $ra, 0x14($sp)
3:
    lui $a1, %hi(EraseSureDraw)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(EraseSureDraw)
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800325D0 EraseSureInit
# WHAT IT DOES: Sets the "ARE YOU SURE?" window up.
# HOW: Its place, the cursor on the second answer, full brightness.
# Entry: self, the window. Exit: nothing.
.section .text.EraseSureInit, "ax", @progbits
.globl EraseSureInit
EraseSureInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x54
    li $t7, -0x20
    li $t8, 0x100
    li $t9, 0x1
    lui $a1, %hi(EraseSureRun)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sh $t9, 0x1E($a0)
    sb $zero, 0x20($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EraseSureRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
