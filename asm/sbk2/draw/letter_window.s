# A window of letters in rows and columns that others write into, with a
# blinking cursor. Part of a set of window routines that nothing is known to
# load.

.set noreorder
.set noat
.set nomacro

# @routine 950BB1F0 LetterWindowIsShown
# WHAT IT DOES: Tells whether a letter window is shown. Nothing is known to reach it.
# HOW: Reads its flag.
# Entry: the window. Exit: 0 or 1.
.section .text.LetterWindowIsShown, "ax", @progbits
.globl LetterWindowIsShown
LetterWindowIsShown:
    jr $ra
     lbu $v0, 0x28($a0)

# @routine 950BB1F8 LetterWindowMake
# WHAT IT DOES: Makes a letter window. Nothing is known to reach it.
# HOW: Fills in the record and starts its task; the rows are made when that first runs. The cursor is a star.
# Entry: the record, the view, place and size in letters. Exit: nothing.
.section .text.LetterWindowMake, "ax", @progbits
.globl LetterWindowMake
LetterWindowMake:
    addiu $sp, $sp, -0x30
    sw $s4, 0x20($sp)
    lhu $s4, 0x42($sp)
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a3, $zero
    sw $s5, 0x24($sp)
    lhu $s5, 0x46($sp)
    lui $a0, %hi(LetterWindowStart)
    addiu $a0, $a0, %lo(LetterWindowStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x28($sp)
    jal TaskStart
     li $a3, 0x65
    addu $v1, $v0, $zero
    beq $v1, $zero, 1f
     li $v0, 0x5
    sh $v0, 0x14($s0)
    addiu $v0, $s0, 0x1C
    sw $v0, 0x18($s0)
    li $v0, 0x2A
    sb $v0, 0x1C($s0)
    li $v0, 0x20
    sb $v0, 0x1E($s0)
    sb $v0, 0x1F($s0)
    sb $v0, 0x20($s0)
    sb $v0, 0x21($s0)
    sb $v0, 0x22($s0)
    li $v0, 0x1
    sw $s1, 0x0($s0)
    sh $s2, 0x8($s0)
    sh $s3, 0xA($s0)
    sh $s4, 0xC($s0)
    sh $s5, 0xE($s0)
    sh $zero, 0x10($s0)
    sh $zero, 0x12($s0)
    sb $zero, 0x1D($s0)
    sb $zero, 0x23($s0)
    sh $zero, 0x24($s0)
    sh $zero, 0x26($s0)
    sb $v0, 0x28($s0)
    sb $zero, 0x29($s0)
    sw $zero, 0x4($s0)
    sb $zero, 0x0($v1)
    sw $s0, 0x4($v1)
1:
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 950BB2E8 LetterWindowClose
# WHAT IT DOES: Closes a letter window. Nothing is known to reach it.
# HOW: The task ends in its next frame.
# Entry: the window. Exit: nothing.
.section .text.LetterWindowClose, "ax", @progbits
.globl LetterWindowClose
LetterWindowClose:
    li $v0, 0x1
    jr $ra
     sb $v0, 0x29($a0)

# @routine 950BB2F4 LetterWindowSetRowPalette
# WHAT IT DOES: Sets the palette of a row.
# HOW: The row is not checked.
# Entry: the window, the row, the palette. Exit: nothing.
.section .text.LetterWindowSetRowPalette, "ax", @progbits
.globl LetterWindowSetRowPalette
LetterWindowSetRowPalette:
    lw $a0, 0x4($a0)
    beq $a0, $zero, 1f
     sll $v1, $a1, 16
    sra $v1, $v1, 16
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    sh $a2, 0x4($v0)
1:
    jr $ra
     nop

# @routine 950BB320 LetterWindowPutLetter
# WHAT IT DOES: Writes one letter. Nothing is known to reach it.
# HOW: Outside the window nothing is written.
# Entry: the window, column and row, the letter. Exit: nothing.
.section .text.LetterWindowPutLetter, "ax", @progbits
.globl LetterWindowPutLetter
LetterWindowPutLetter:
    lw $t1, 0x4($a0)
    beq $t1, $zero, 1f
     sll $v0, $a1, 16
    sra $t0, $v0, 16
    bltz $t0, 1f
     sll $v0, $a2, 16
    lhu $v1, 0xC($a0)
    sra $a1, $v0, 16
    nor $v0, $zero, $a1
    srl $v0, $v0, 31
    slt $v1, $t0, $v1
    and $v1, $v1, $v0
    beq $v1, $zero, 1f
     nop
    lhu $v0, 0xE($a0)
    slt $v0, $a1, $v0
    beq $v0, $zero, 1f
     sll $v0, $a1, 1
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    addu $v0, $v0, $t1
    lw $v0, 0x8($v0)
    addu $v0, $v0, $t0
    sb $a3, 0x0($v0)
1:
    jr $ra
     nop

# @routine 950BB388 LetterWindowPutText
# WHAT IT DOES: Writes a text into a row.
# HOW: Stops at the end of the text or of the row. Column and row are not checked against going below 0.
# Entry: the window, column and row, the text. Exit: nothing.
.section .text.LetterWindowPutText, "ax", @progbits
.globl LetterWindowPutText
LetterWindowPutText:
    lw $t0, 0x4($a0)
    sll $a1, $a1, 16
    beq $t0, $zero, 2f
     sra $a1, $a1, 16
    lhu $v0, 0xC($a0)
    slt $v0, $a1, $v0
    beq $v0, $zero, 2f
     sll $v1, $a2, 16
    lhu $v0, 0xE($a0)
    sra $v1, $v1, 16
    slt $v0, $v1, $v0
    beq $v0, $zero, 2f
     sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lbu $v1, 0x0($a3)
    addu $v0, $v0, $t0
    beq $v1, $zero, 2f
     lw $v0, 0x8($v0)
    addu $a1, $a1, $v0
1:
    lbu $v0, 0x0($a1)
    beq $v0, $zero, 2f
     nop
    lbu $v0, 0x0($a3)
    addiu $a3, $a3, 0x1
    sb $v0, 0x0($a1)
    lbu $v0, 0x0($a3)
    bne $v0, $zero, 1b
     addiu $a1, $a1, 0x1
2:
    jr $ra
     nop

# @routine 950BB404 LetterWindowPutColouredText
# WHAT IT DOES: Writes a text into a row and gives the row a palette.
# HOW: The palette goes for the whole row.
# Entry: the window, column and row, the text, the palette. Exit: nothing.
.section .text.LetterWindowPutColouredText, "ax", @progbits
.globl LetterWindowPutColouredText
LetterWindowPutColouredText:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x4($s1)
    lhu $v1, 0x3A($sp)
    beq $v0, $zero, 1f
     addu $s3, $a3, $zero
    sll $s0, $a2, 16
    sra $s0, $s0, 16
    addu $a1, $s0, $zero
    jal LetterWindowSetRowPalette
     addu $a2, $v1, $zero
    addu $a0, $s1, $zero
    sll $a1, $s2, 16
    sra $a1, $a1, 16
    addu $a2, $s0, $zero
    jal LetterWindowPutText
     addu $a3, $s3, $zero
1:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 950BB47C LetterWindowFill
# WHAT IT DOES: Fills a rectangle of the window with one letter.
# HOW: Stops altogether at the first letter that would be outside, so a rectangle that is too wide gets only its
#   first row.
# Entry: the window, column and row, width and height, the letter. Exit: nothing.
.section .text.LetterWindowFill, "ax", @progbits
.globl LetterWindowFill
LetterWindowFill:
    lw $v0, 0x4($a0)
    lhu $t0, 0x12($sp)
    beq $v0, $zero, 4f
     lbu $t3, 0x17($sp)
    lhu $v1, 0xC($a0)
    sll $a1, $a1, 16
    sra $v0, $a1, 16
    slt $v0, $v0, $v1
    beq $v0, $zero, 4f
     nop
    lhu $v0, 0xE($a0)
    sll $v1, $a2, 16
    sra $v1, $v1, 16
    slt $v0, $v1, $v0
    beq $v0, $zero, 4f
     nop
    addu $a2, $t0, $v1
    slt $v0, $v1, $a2
    beq $v0, $zero, 4f
     sll $v0, $v1, 1
    andi $a3, $a3, 0xFFFF
    addu $t4, $a2, $zero
    addu $v0, $v0, $v1
    sll $t2, $v0, 2
1:
    lhu $v0, 0xE($a0)
    slt $v0, $v1, $v0
    beq $v0, $zero, 4f
     nop
    sra $a2, $a1, 16
    addu $t0, $a2, $a3
    slt $v0, $a2, $t0
    beql $v0, $zero, 3f
     addiu $v1, $v1, 0x1
    addu $t1, $t2, $zero
2:
    lhu $v0, 0xC($a0)
    slt $v0, $a2, $v0
    beq $v0, $zero, 4f
     nop
    lw $v0, 0x4($a0)
    addu $v0, $t1, $v0
    lw $v0, 0x8($v0)
    addu $v0, $v0, $a2
    addiu $a2, $a2, 0x1
    sb $t3, 0x0($v0)
    slt $v0, $a2, $t0
    bne $v0, $zero, 2b
     nop
    addiu $v1, $v1, 0x1
3:
    slt $v0, $v1, $t4
    bne $v0, $zero, 1b
     addiu $t2, $t2, 0xC
4:
    jr $ra
     nop

# @routine 950BB550 LetterWindowMoveCursor
# WHAT IT DOES: Moves the cursor. Nothing is known to reach it.
# HOW: Only once the rows are made.
# Entry: the window, column and row. Exit: nothing.
.section .text.LetterWindowMoveCursor, "ax", @progbits
.globl LetterWindowMoveCursor
LetterWindowMoveCursor:
    lw $v0, 0x4($a0)
    beq $v0, $zero, 1f
     nop
    sh $a1, 0x24($a0)
    sh $a2, 0x26($a0)
1:
    jr $ra
     nop

# @routine 950BB56C LetterWindowSetCursorPalette
# WHAT IT DOES: Sets the palette of the cursor. Nothing is known to reach it.
# HOW: Only once the rows are made.
# Entry: the window, the palette. Exit: nothing.
.section .text.LetterWindowSetCursorPalette, "ax", @progbits
.globl LetterWindowSetCursorPalette
LetterWindowSetCursorPalette:
    lw $v0, 0x4($a0)
    beq $v0, $zero, 1f
     andi $v0, $a1, 0xFF
    sh $v0, 0x14($a0)
1:
    jr $ra
     nop

# @routine 950BB584 LetterWindowSetCursorLetters
# WHAT IT DOES: Gives the cursor other letters. Nothing is known to reach it.
# HOW: Up to seven. A shorter text is copied without its end, so what stood behind it stays.
# Entry: the window, the text. Exit: nothing.
.section .text.LetterWindowSetCursorLetters, "ax", @progbits
.globl LetterWindowSetCursorLetters
LetterWindowSetCursorLetters:
    lw $v0, 0x4($a0)
    beq $v0, $zero, 2f
     nop
    addu $a2, $zero, $zero
1:
    lbu $v1, 0x0($a1)
    beq $v1, $zero, 2f
     addu $v0, $a0, $a2
    sb $v1, 0x1C($v0)
    addiu $a2, $a2, 0x1
    slti $v0, $a2, 0x7
    bne $v0, $zero, 1b
     addiu $a1, $a1, 0x1
    sb $zero, 0x23($a0)
2:
    jr $ra
     nop

# @routine 950BB5C0 LetterWindowSetShown
# WHAT IT DOES: Shows or hides a letter window. Nothing is known to reach it.
# HOW: Only once the rows are made.
# Entry: the window, 1 or 0. Exit: nothing.
.section .text.LetterWindowSetShown, "ax", @progbits
.globl LetterWindowSetShown
LetterWindowSetShown:
    lw $v0, 0x4($a0)
    bnel $v0, $zero, 1f
     sb $a1, 0x28($a0)
1:
    jr $ra
     nop

# @routine 950BB5D4 LetterWindowStart
# WHAT IT DOES: Makes the rows of a letter window.
# HOW: Each row gets its place on the screen and memory for its letters, all blank at first.
# Entry: the task. Exit: nothing.
.section .text.LetterWindowStart, "ax", @progbits
.globl LetterWindowStart
LetterWindowStart:
    addiu $sp, $sp, -0x38
    sw $ra, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lw $s0, 0x4($a0)
    lhu $v0, 0xE($s0)
    sll $a0, $v0, 1
    addu $a0, $a0, $v0
    jal TaskGetBlock
     sll $a0, $a0, 2
    lhu $v1, 0xE($s0)
    addu $s2, $zero, $zero
    blez $v1, 4f
     sw $v0, 0x4($s0)
    li $s3, 0x20
    addu $s1, $zero, $zero
1:
    lw $v1, 0x0($s0)
    lw $a0, 0x4($s0)
    lh $v0, 0x8($s0)
    lhu $v1, 0xA4($v1)
    addu $a0, $s1, $a0
    sll $v0, $v0, 3
    addu $v1, $v1, $v0
    sh $v1, 0x0($a0)
    lw $v1, 0x0($s0)
    lw $a0, 0x4($s0)
    lh $v0, 0xA($s0)
    lhu $v1, 0xA6($v1)
    addu $a0, $s1, $a0
    sll $v0, $v0, 3
    addu $v1, $v1, $v0
    sll $v0, $s2, 3
    addu $v1, $v1, $v0
    sh $v1, 0x2($a0)
    lw $v0, 0x4($s0)
    addu $v0, $s1, $v0
    sh $zero, 0x4($v0)
    lhu $a0, 0xC($s0)
    jal TaskGetBlock
     addiu $a0, $a0, 0x1
    lw $v1, 0x4($s0)
    addu $v1, $s1, $v1
    sw $v0, 0x8($v1)
    lhu $v0, 0xC($s0)
    blez $v0, 3f
     addu $v1, $zero, $zero
    addu $a0, $s1, $zero
2:
    lw $v0, 0x4($s0)
    addu $v0, $a0, $v0
    lw $v0, 0x8($v0)
    addu $v0, $v0, $v1
    sb $s3, 0x0($v0)
    lhu $v0, 0xC($s0)
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $v0
    bne $v0, $zero, 2b
     nop
3:
    lw $v0, 0x4($s0)
    lhu $v1, 0xC($s0)
    addu $v0, $s1, $v0
    lw $v0, 0x8($v0)
    addu $v0, $v0, $v1
    sb $zero, 0x0($v0)
    lhu $v0, 0xE($s0)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0xC
4:
    lui $a0, %hi(LetterWindowEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(LetterWindowEnd)
    lui $a0, %hi(LetterWindowDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LetterWindowDraw)
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 950BB720 LetterWindowDraw
# WHAT IT DOES: Draws a letter window.
# HOW: The cursor blinks, 8 frames on and 8 off. The rows keep the places they got at the start; the cursor follows
#   the view.
# Entry: the task. Exit: nothing.
.section .text.LetterWindowDraw, "ax", @progbits
.globl LetterWindowDraw
LetterWindowDraw:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $s0, 0x4($a0)
    lb $v1, 0x29($s0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    jal TaskEnd
     nop
    j 4f
     nop
1:
    lbu $v0, 0x28($s0)
    beq $v0, $zero, 4f
     nop
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    andi $v0, $v0, 0x8
    bne $v0, $zero, 2f
     li $a1, 0x7
    lh $v1, 0x8($s0)
    lh $v0, 0x24($s0)
    lw $a0, 0x0($s0)
    lh $a2, 0x26($s0)
    lw $a3, 0x0($s0)
    addu $v1, $v1, $v0
    lhu $v0, 0xA4($a0)
    lh $a0, 0xA($s0)
    sll $v1, $v1, 3
    addu $v0, $v0, $v1
    addu $a0, $a0, $a2
    sh $v0, 0x10($s0)
    lhu $v0, 0xA6($a3)
    lw $v1, 0x0($s0)
    sll $a0, $a0, 3
    addu $v0, $v0, $a0
    sh $v0, 0x12($s0)
    lhu $a0, 0x16($v1)
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    jal DrawAdd
     addiu $a3, $s0, 0x10
2:
    lhu $v0, 0xE($s0)
    blez $v0, 4f
     addu $s1, $zero, $zero
    addu $s2, $zero, $zero
3:
    lw $v0, 0x0($s0)
    li $a1, 0x7
    lw $a3, 0x4($s0)
    lhu $a0, 0x16($v0)
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    jal DrawAdd
     addu $a3, $a3, $s2
    lhu $v0, 0xE($s0)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 3b
     addiu $s2, $s2, 0xC
4:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 950BB82C LetterWindowEnd
# WHAT IT DOES: Gives back the memory of a letter window.
# HOW: Frees the letters of each row, then the rows.
# Entry: the task. Exit: nothing.
.section .text.LetterWindowEnd, "ax", @progbits
.globl LetterWindowEnd
LetterWindowEnd:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $s2, 0x4($a0)
    lhu $v0, 0xE($s2)
    blez $v0, 2f
     addu $s1, $zero, $zero
    addu $s0, $zero, $zero
1:
    lw $v0, 0x4($s2)
    addu $v0, $s0, $v0
    lw $a0, 0x8($v0)
    jal BlockFree
     addiu $s1, $s1, 0x1
    lw $v1, 0x4($s2)
    addu $v1, $s0, $v1
    sw $v0, 0x8($v1)
    lhu $v0, 0xE($s2)
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0xC
2:
    lw $a0, 0x4($s2)
    jal BlockFree
     nop
    sw $v0, 0x4($s2)
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28
