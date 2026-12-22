# The window with a note: it opens sideways, then down, shows a message until
# the button is pressed, and closes the same way back.

.set noreorder
.set noat
.set nomacro

# @routine 8000D090 NoteWindowReady
# WHAT IT DOES: Makes the note's text ready.
# HOW: Full light, the first palette; then the window opens.
# Entry: the note. Exit: nothing.
.section .text.NoteWindowReady, "ax", @progbits
.globl NoteWindowReady
NoteWindowReady:
    lw $v1, 0x28($a0)
    li $v0, 0xFF
    sh $v0, 0x20($a0)
    sh $v0, 0x22($a0)
    li $v0, 0x1
    sh $zero, 0x14($a0)
    sh $zero, 0x16($a0)
    sb $zero, 0x24($a0)
    sh $v0, 0xC($a0)
    jr $ra
     sw $v1, 0x1C($a0)

# @routine 8000D0BC NoteWindowWiden
# WHAT IT DOES: Opens the window sideways.
# HOW: A tile wider in each frame, while its light goes down to 0x40.
# Entry: the note. Exit: nothing.
.section .text.NoteWindowWiden, "ax", @progbits
.globl NoteWindowWiden
NoteWindowWiden:
    lw $v0, 0x34($a0)
    addiu $v0, $v0, 0x1
    sw $v0, 0x34($a0)
    slti $v0, $v0, 0xD
    bne $v0, $zero, 1f
     addiu $sp, $sp, -0x8
    li $v0, 0x2
    sh $v0, 0xC($a0)
1:
    lh $v0, 0x3C($a0)
    addu $v1, $v0, $zero
    slti $v0, $v0, 0x41
    bne $v0, $zero, 2f
     li $v0, 0x40
    addiu $v0, $v1, -0x10
2:
    sh $v0, 0x3C($a0)
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 8000D100 NoteWindowHeighten
# WHAT IT DOES: Opens the window down.
# HOW: A tile higher in each frame, while its light goes down to 0x40.
# Entry: the note. Exit: nothing.
.section .text.NoteWindowHeighten, "ax", @progbits
.globl NoteWindowHeighten
NoteWindowHeighten:
    lw $v0, 0x38($a0)
    addiu $v0, $v0, 0x1
    sw $v0, 0x38($a0)
    slti $v0, $v0, 0x6
    bne $v0, $zero, 1f
     addiu $sp, $sp, -0x8
    li $v0, 0x3
    sh $v0, 0xC($a0)
1:
    lh $v0, 0x3C($a0)
    addu $v1, $v0, $zero
    slti $v0, $v0, 0x41
    bne $v0, $zero, 2f
     li $v0, 0x40
    addiu $v0, $v1, -0x10
2:
    sh $v0, 0x3C($a0)
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 8000D144 NoteWindowRead
# WHAT IT DOES: Finds the message and waits for the button.
# HOW: Without a message the window ends at once; the button closes it.
# Entry: the note. Exit: the message.
.section .text.NoteWindowRead, "ax", @progbits
.globl NoteWindowRead
NoteWindowRead:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $a0, 0x8($s0)
    lh $a1, 0xE($s0)
    jal MessageFind
     lh $a2, 0x10($s0)
    addu $s1, $v0, $zero
    bnel $s1, $zero, 1f
     sw $s1, 0x18($s0)
    li $v0, 0x6
    sh $v0, 0xC($s0)
    sw $s1, 0x18($s0)
1:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 2f
     addu $v0, $s1, $zero
    jal SoundOnceFullLowEcho
     li $a0, 0x2D
    li $v0, 0x4
    sh $v0, 0xC($s0)
    addu $v0, $s1, $zero
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000D1BC NoteWindowLower
# WHAT IT DOES: Closes the window from below.
# HOW: A tile lower in each frame, while it fades.
# Entry: the note. Exit: nothing.
.section .text.NoteWindowLower, "ax", @progbits
.globl NoteWindowLower
NoteWindowLower:
    lw $v0, 0x38($a0)
    addiu $v0, $v0, -0x1
    sw $v0, 0x38($a0)
    slti $v0, $v0, 0x2
    beq $v0, $zero, 1f
     addiu $sp, $sp, -0x8
    li $v0, 0x5
    sh $v0, 0xC($a0)
1:
    lh $v0, 0x3E($a0)
    blez $v0, 2f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x10
    j 3f
     sh $v0, 0x3E($a0)
2:
    sh $zero, 0x3E($a0)
3:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 8000D200 NoteWindowNarrow
# WHAT IT DOES: Closes the window sideways.
# HOW: A tile narrower in each frame, while it fades.
# Entry: the note. Exit: nothing.
.section .text.NoteWindowNarrow, "ax", @progbits
.globl NoteWindowNarrow
NoteWindowNarrow:
    lw $v0, 0x34($a0)
    addiu $v0, $v0, -0x1
    sw $v0, 0x34($a0)
    slti $v0, $v0, 0x2
    beq $v0, $zero, 1f
     addiu $sp, $sp, -0x8
    li $v0, 0x6
    sh $v0, 0xC($a0)
1:
    lh $v0, 0x3E($a0)
    blez $v0, 2f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x10
    j 3f
     sh $v0, 0x3E($a0)
2:
    sh $zero, 0x3E($a0)
3:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 8000D244 NoteWindowOpen
# WHAT IT DOES: Opens a note.
# HOW: Loads the frame, the letters and the messages; the window is one tile large.
# Entry: the task's work, with the message's group set. Exit: nothing.
.section .text.NoteWindowOpen, "ax", @progbits
.globl NoteWindowOpen
NoteWindowOpen:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    sh $zero, 0xC($s0)
    jal CourseThingsLoadFirstSmall
     sh $zero, 0x10($s0)
    li $a0, 0x1
    jal LettersLoad
     sw $v0, 0x4($s0)
    li $a0, 0x2
    jal MessageFileLoad
     sw $v0, 0x28($s0)
    li $a0, 0x2C
    sw $v0, 0x8($s0)
    li $v0, 0x1
    sw $v0, 0x34($s0)
    sw $v0, 0x38($s0)
    li $v0, 0xFF
    sh $v0, 0x3C($s0)
    li $v0, 0xC0
    jal SoundOnceFullLowEcho
     sh $v0, 0x3E($s0)
    lui $a0, %hi(NoteWindowEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(NoteWindowEnd)
    lui $a0, %hi(NoteWindowUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(NoteWindowUpdate)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000D2C8 NoteWindowUpdate
# WHAT IT DOES: Runs a note and draws it.
# HOW: Each step has a routine of its own; the text is drawn only while it can be read. The scene is told when the note is gone.
# Entry: the task's work. Exit: nothing.
# @table 8009DDC0 NoteWindowUpdate_table
.section .text.NoteWindowUpdate, "ax", @progbits
.globl NoteWindowUpdate
NoteWindowUpdate:
    addiu $sp, $sp, -0x38
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    lh $v1, 0xC($s0)
    addu $s1, $zero, $zero
    sltiu $v0, $v1, 0x7
    beq $v0, $zero, 8f
     addu $s2, $zero, $zero
    sll $v0, $v1, 2
    lui $at, %hi(NoteWindowUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(NoteWindowUpdate_table)($at)
    jr $v0
     nop
1:
    jal NoteWindowReady
     addu $a0, $s0, $zero
    j 8f
     nop
2:
    jal NoteWindowWiden
     addu $a0, $s0, $zero
    j 8f
     nop
3:
    jal NoteWindowHeighten
     addu $a0, $s0, $zero
    j 8f
     nop
4:
    jal NoteWindowRead
     addu $a0, $s0, $zero
    addu $s1, $v0, $zero
    j 8f
     li $s2, 0x1
5:
    jal NoteWindowLower
     addu $a0, $s0, $zero
    j 8f
     nop
6:
    jal NoteWindowNarrow
     addu $a0, $s0, $zero
    j 8f
     nop
7:
    lw $v0, 0x0($s0)
    jal TaskEnd
     sb $zero, 0xFF7($v0)
    j 10f
     nop
8:
    lw $v0, 0x34($s0)
    lw $v1, 0x38($s0)
    sll $v0, $v0, 3
    subu $v0, $zero, $v0
    sll $v1, $v1, 3
    subu $v1, $zero, $v1
    sw $v0, 0x2C($s0)
    beq $s1, $zero, 9f
     sw $v1, 0x30($s0)
    lw $v0, 0x2C($s0)
    lw $a3, 0x30($s0)
    sh $v0, 0x14($s0)
    lh $a2, 0x14($s0)
    lbu $v0, 0x21($s0)
    sh $a3, 0x16($s0)
    sw $v0, 0x10($sp)
    lbu $v0, 0x23($s0)
    sw $v0, 0x14($sp)
    lbu $v1, 0x24($s0)
    li $v0, 0x1
    sw $v0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $v1, 0x18($sp)
    lw $a0, 0x1C($s0)
    lw $a1, 0x18($s0)
    sll $a3, $a3, 16
    jal LettersWrite
     sra $a3, $a3, 16
9:
    lh $a1, 0x2E($s0)
    lh $a2, 0x32($s0)
    lh $a3, 0x36($s0)
    lh $v0, 0x3A($s0)
    sw $s2, 0x14($sp)
    sw $v0, 0x10($sp)
    lbu $v0, 0x3D($s0)
    sw $v0, 0x18($sp)
    lbu $v1, 0x3F($s0)
    li $v0, 0x1
    sw $v0, 0x20($sp)
    sw $zero, 0x24($sp)
    sw $v1, 0x1C($sp)
    jal WindowFrameDraw
     lw $a0, 0x4($s0)
10:
    lw $ra, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38
.section .rodata.NoteWindowUpdate_table, "a", @progbits
NoteWindowUpdate_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b

# @routine 8000D448 NoteWindowEnd
# WHAT IT DOES: Gives back what the note loaded.
# HOW: The letters, the frame, the messages.
# Entry: the task's work. Exit: nothing.
.section .text.NoteWindowEnd, "ax", @progbits
.globl NoteWindowEnd
NoteWindowEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x28($s0)
    lw $a0, 0x4($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    lw $a0, 0x8($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0x8($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
