# The balloon a figure of the story scenes speaks in: it springs open, writes
# its text letter by letter, waits for a button after each page and closes.

.set noreorder
.set noat
.set nomacro

# @routine 860B93F0 BalloonStepOfSize
# WHAT IT DOES: Turns a size into the step a picture is drawn with.
# HOW: 0x4000000 divided by it, 0x4000 at most.
# Entry: the size, 0x10000 for 1. Exit: the step, 0x400 for 1.
.section .text.BalloonStepOfSize, "ax", @progbits
.globl BalloonStepOfSize
BalloonStepOfSize:
    beql $a0, $zero, 1f
     li $a0, 0x1
1:
    lui $v0, 0x400                       # 0x04000000
    div $zero, $v0, $a0
    bne $a0, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $a0, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 3f
     nop
    break 6
3:
    mflo $a0
    slti $v0, $a0, 0x4000
    nop
    beql $v0, $zero, 4f
     li $a0, 0x4000
4:
    jr $ra
     addu $v0, $a0, $zero

# @routine 860B9440 BalloonCornersFit
# WHAT IT DOES: Fits the balloon's four corners to its size.
# HOW: Each gets the steps of the size, and its distance from the middle is divided by them.
# Entry: the balloon. Exit: nothing.
.section .text.BalloonCornersFit, "ax", @progbits
.globl BalloonCornersFit
BalloonCornersFit:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $zero, $zero
    sw $s4, 0x20($sp)
    li $s4, 0x1
    sw $s2, 0x18($sp)
    addu $s2, $zero, $zero
    sw $s0, 0x10($sp)
    addu $s0, $s1, $zero
    sw $ra, 0x24($sp)
1:
    jal BalloonStepOfSize
     lw $a0, 0x74($s1)
    sh $v0, 0x1E($s0)
    jal BalloonStepOfSize
     lw $a0, 0x78($s1)
    lhu $v1, 0x1E($s0)
    bne $v1, $zero, 2f
     sh $v0, 0x20($s0)
    sh $s4, 0x1E($s0)
2:
    lhu $v0, 0x20($s0)
    beql $v0, $zero, 3f
     sh $s4, 0x20($s0)
3:
    lui $v1, %hi(balloon_corner_places)
    addu $v1, $v1, $s2
    lh $v1, %lo(balloon_corner_places)($v1)
    lhu $v0, 0x1E($s0)
    sll $v1, $v1, 10
    div $zero, $v1, $v0
    bne $v0, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $v0, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 5f
     nop
    break 6
5:
    mflo $v1
    lhu $v0, 0x10($s1)
    addu $v0, $v0, $v1
    sh $v0, 0x14($s0)
    lui $v0, %hi(balloon_corner_places+0x2)
    addu $v0, $v0, $s2
    lh $v0, %lo(balloon_corner_places+0x2)($v0)
    lhu $v1, 0x20($s0)
    sll $v0, $v0, 10
    div $zero, $v0, $v1
    bne $v1, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $v1, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 7f
     nop
    break 6
7:
    mflo $v0
    lhu $v1, 0x12($s1)
    addiu $s3, $s3, 0x1
    addiu $s2, $s2, 0x4
    addu $v1, $v1, $v0
    sh $v1, 0x16($s0)
    slti $v0, $s3, 0x4
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x18
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B956C BalloonPartsSetUp
# WHAT IT DOES: Sets up the balloon's corners, its text and the mark that asks for the button.
# HOW: The size starts at 0. The text's place is taken from corner i after the loop, which is one past the last: it reads the size, still 0, so the text stands right.
# Entry: the balloon. Exit: the next state.
.section .text.BalloonPartsSetUp, "ax", @progbits
.globl BalloonPartsSetUp
BalloonPartsSetUp:
    addu $t0, $a0, $zero
    addu $a1, $zero, $zero
    li $a3, 0xFF
    addu $a2, $zero, $zero
    sw $zero, 0x74($t0)
    sw $zero, 0x78($t0)
1:
    lui $v0, %hi(balloon_corner_places)
    addu $v0, $v0, $a2
    lhu $v0, %lo(balloon_corner_places)($v0)
    lhu $v1, 0x10($t0)
    addu $v0, $v0, $v1
    sh $v0, 0x14($a0)
    lui $v0, %hi(balloon_corner_places+0x2)
    addu $v0, $v0, $a2
    lhu $v0, %lo(balloon_corner_places+0x2)($v0)
    lhu $v1, 0x12($t0)
    addu $v0, $v0, $v1
    sh $v0, 0x16($a0)
    lw $v1, 0x8($t0)
    addiu $v0, $a1, 0x64
    sh $v0, 0x1C($a0)
    sw $v1, 0x18($a0)
    lw $v0, 0x74($t0)
    sh $v0, 0x1E($a0)
    lw $v0, 0x78($t0)
    addiu $a2, $a2, 0x4
    addiu $a1, $a1, 0x1
    sh $zero, 0x22($a0)
    sh $a3, 0x24($a0)
    sb $zero, 0x26($a0)
    sb $zero, 0x27($a0)
    sb $a3, 0x28($a0)
    sh $v0, 0x20($a0)
    slti $v0, $a1, 0x4
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x18
    sll $v1, $a1, 1
    addu $v1, $v1, $a1
    sll $v1, $v1, 3
    addu $v1, $t0, $v1
    lhu $v0, 0x14($v1)
    lhu $a0, 0x10($t0)
    lhu $a3, 0x12($t0)
    lw $a2, 0x8($t0)
    addu $v0, $v0, $a0
    addiu $v0, $v0, -0x3C
    sh $v0, 0x8C($t0)
    lw $v0, 0xA0($t0)
    lhu $a1, 0x16($v1)
    lhu $v1, 0x10($t0)
    lhu $a0, 0x12($t0)
    sb $zero, 0x9C($t0)
    sb $zero, 0x9D($t0)
    sw $a2, 0xA8($t0)
    sw $v0, 0x94($t0)
    li $v0, 0xFF
    addiu $v1, $v1, 0x30
    addiu $a0, $a0, 0x4
    sh $v0, 0x98($t0)
    sh $v0, 0x9A($t0)
    li $v0, 0x68
    addu $a1, $a1, $a3
    addiu $a1, $a1, -0x20
    sh $v0, 0xAC($t0)
    li $v0, 0x1
    sh $v1, 0xA4($t0)
    sh $a0, 0xA6($t0)
    jr $ra
     sh $a1, 0x8E($t0)

# @routine 860B9680 BalloonOpenStart
# WHAT IT DOES: Starts the balloon opening.
# HOW: Sets how fast it grows and eases, and plays the sound.
# Entry: the balloon. Exit: the next state.
.section .text.BalloonOpenStart, "ax", @progbits
.globl BalloonOpenStart
BalloonOpenStart:
    addiu $sp, $sp, -0x18
    li $v0, 0x6600
    sw $ra, 0x10($sp)
    sw $v0, 0x80($a0)
    ori $v0, $zero, 0x8000
    jal BalloonCornersFit
     sw $v0, 0x7C($a0)
    jal SoundOnceFullLowEcho
     li $a0, 0x2C
    lw $ra, 0x10($sp)
    li $v0, 0x2
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B96B4 BalloonOpen
# WHAT IT DOES: Opens the balloon.
# HOW: Grows it in width until it is one and a half wide.
# Entry: the balloon. Exit: the next state.
.section .text.BalloonOpen, "ax", @progbits
.globl BalloonOpen
BalloonOpen:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    lw $v0, 0x74($a0)
    lw $v1, 0x80($a0)
    lui $a1, 0x1                         # 0x00018000
    ori $a1, $a1, 0x8000
    addu $v0, $v0, $v1
    sw $v0, 0x74($a0)
    slt $v0, $a1, $v0
    beq $v0, $zero, 1f
     li $s0, 0x2
    sw $a1, 0x74($a0)
    li $s0, 0x3
1:
    jal BalloonCornersFit
     nop
    addu $v0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B9708 BalloonSpringBack
# WHAT IT DOES: Lets the balloon spring back to its width.
# HOW: Goes half the way each frame until the step is 0.
# Entry: the balloon. Exit: the next state.
.section .text.BalloonSpringBack, "ax", @progbits
.globl BalloonSpringBack
BalloonSpringBack:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $s0, 0x10($sp)
    lw $a1, 0x74($a0)
    lui $a2, 0x1                         # 0x00010000
    lw $v1, 0x7C($a0)
    subu $v0, $a2, $a1
    sra $v0, $v0, 8
    sra $v1, $v1, 8
    mult $v0, $v1
    mflo $v0
    nop
    nop
    beq $v0, $zero, 1f
     li $s0, 0x3
    addu $v0, $a1, $v0
    j 2f
     sw $v0, 0x74($a0)
1:
    sw $a2, 0x74($a0)
    li $s0, 0x4
2:
    jal BalloonCornersFit
     nop
    addu $v0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B9774 BalloonPageTake
# WHAT IT DOES: Takes the page to be written.
# HOW: Finds its text and goes on to writing. It would close when there is none, but the state is set again right after.
# Entry: the balloon. Exit: the text, or NULL.
.section .text.BalloonPageTake, "ax", @progbits
.globl BalloonPageTake
BalloonPageTake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $a0, 0xC($s0)
    lh $a1, 0x86($s0)
    jal MessageFind
     lh $a2, 0x88($s0)
    addu $v1, $v0, $zero
    bne $v1, $zero, 1f
     addu $v0, $v1, $zero
    li $v0, 0x6
    sh $v0, 0x84($s0)
    addu $v0, $v1, $zero
1:
    li $v1, 0x5
    sw $v0, 0x90($s0)
    sh $v1, 0x84($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B97C8 BalloonPageWrite
# WHAT IT DOES: Writes a page letter by letter and turns to the next one.
# HOW: Shows one code more each frame; codes that carry words are passed with them, and one of them gives the speaker a pose. The A button shows the rest of the page, then takes the next page; after the last one the balloon closes.
# Entry: the balloon. Exit: the text to draw, or NULL.
.section .text.BalloonPageWrite, "ax", @progbits
.globl BalloonPageWrite
BalloonPageWrite:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $a0, 0xC($s0)
    lh $a1, 0x86($s0)
    jal MessageFind
     lh $a2, 0x88($s0)
    lbu $a0, 0x9D($s0)
    addu $s1, $v0, $zero
    li $v0, 0x64
    andi $v1, $a0, 0xFF
    beq $v1, $v0, 8f
     sw $s1, 0x90($s0)
    sll $v0, $v1, 1
    addu $a3, $v0, $s1
    lhu $v1, 0x0($a3)
    ori $v0, $zero, 0xFFFF
    beq $v1, $v0, 6f
     ori $v0, $zero, 0xFFF1
    beq $v1, $v0, 2f
     nop
    slt $v0, $v0, $v1
    bne $v0, $zero, 1f
     ori $v0, $zero, 0xFFFC
    ori $v0, $zero, 0xFFF0
    beq $v1, $v0, 3f
     nop
    j 5f
     nop
1:
    beq $v1, $v0, 4f
     addiu $v0, $a0, 0x2
    ori $v0, $zero, 0xFFFD
    bne $v1, $v0, 5f
     nop
2:
    lbu $v0, 0x9D($s0)
    j 4f
     addiu $v0, $v0, 0x1
3:
    lw $a0, 0x4($s0)
    lh $a1, 0x2($a3)
    lh $a2, 0x6($a3)
    jal ActorPlayThen
     lb $a3, 0x5($a3)
    lbu $v0, 0x9D($s0)
    addiu $v0, $v0, 0x4
4:
    sb $v0, 0x9D($s0)
5:
    lbu $v0, 0x9D($s0)
    j 7f
     addiu $v0, $v0, 0x1
6:
    li $v0, 0x64
7:
    sb $v0, 0x9D($s0)
8:
    lw $v0, 0x0($s0)
    lb $v0, 0xFF7($v0)
    beq $v0, $zero, 12f
     li $v0, 0x6
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 13f
     li $v0, 0x64
    lbu $v1, 0x9D($s0)
    beq $v1, $v0, 9f
     li $v0, 0x64
    j 13f
     sb $v0, 0x9D($s0)
9:
    lhu $v0, 0x88($s0)
    lw $a0, 0xC($s0)
    lh $a1, 0x86($s0)
    addiu $v0, $v0, 0x1
    sll $a2, $v0, 16
    sra $a2, $a2, 16
    jal MessageFind
     sh $v0, 0x88($s0)
    addu $s1, $v0, $zero
    bne $s1, $zero, 10f
     nop
    lw $v0, 0x0($s0)
    j 11f
     sb $zero, 0xFF7($v0)
10:
    jal SoundOnceFullLowEcho
     li $a0, 0x2B
    li $v0, 0x4
    j 12f
     sb $zero, 0x9D($s0)
11:
    li $v0, 0x6
12:
    sh $v0, 0x84($s0)
13:
    addu $v0, $s1, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B993C BalloonSetUp
# WHAT IT DOES: Sets up a balloon's task.
# HOW: Loads the sheet, the letters and the texts.
# Entry: the balloon. Exit: nothing.
.section .text.BalloonSetUp, "ax", @progbits
.globl BalloonSetUp
BalloonSetUp:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addu $a0, $zero, $zero
    sw $ra, 0x14($sp)
    sh $zero, 0x84($s0)
    jal SpriteSheetLoad
     sh $zero, 0x88($s0)
    li $a0, 0x1
    jal LettersLoad
     sw $v0, 0x8($s0)
    addu $a0, $zero, $zero
    jal MessageFileLoad
     sw $v0, 0xA0($s0)
    lui $a0, %hi(BalloonEnd)
    addiu $a0, $a0, %lo(BalloonEnd)
    jal TaskSetEnd
     sw $v0, 0xC($s0)
    lui $a0, %hi(BalloonRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BalloonRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B99A0 BalloonRun
# WHAT IT DOES: Runs a balloon each frame.
# HOW: Runs its state, lets its height follow (a quarter of the way while it opens, 0x800 more a frame while it closes), then draws the text, the blinking mark once the page is all there, and the corners that are not too small.
# Entry: the balloon. Exit: nothing.
# @table 860BAE80 BalloonRun_table
.section .text.BalloonRun, "ax", @progbits
.globl BalloonRun
BalloonRun:
    addiu $sp, $sp, -0x28
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    lh $v1, 0x84($s0)
    addu $s1, $zero, $zero
    sltiu $v0, $v1, 0x9
    beq $v0, $zero, 17f
     addu $s2, $zero, $zero
    sll $v0, $v1, 2
    lui $at, %hi(BalloonRun_table)
    addu $at, $at, $v0
    lw $v0, %lo(BalloonRun_table)($at)
    jr $v0
     nop
1:
    jal BalloonPartsSetUp
     addu $a0, $s0, $zero
    j 16f
     sh $v0, 0x84($s0)
2:
    jal BalloonOpenStart
     addu $a0, $s0, $zero
    j 5f
     sh $v0, 0x84($s0)
3:
    jal BalloonOpen
     addu $a0, $s0, $zero
    j 5f
     sh $v0, 0x84($s0)
4:
    jal BalloonSpringBack
     addu $a0, $s0, $zero
    sh $v0, 0x84($s0)
5:
    j 16f
     li $s1, 0x1
6:
    jal BalloonPageTake
     addu $a0, $s0, $zero
    j 8f
     addu $s2, $v0, $zero
7:
    jal BalloonPageWrite
     addu $a0, $s0, $zero
    addu $s2, $v0, $zero
8:
    j 16f
     li $s1, 0x1
9:
    lw $v0, 0x74($s0)
    lw $v1, 0x80($s0)
    lui $s1, 0x1                         # 0x0001AAAA
    ori $s1, $s1, 0xAAAA
    addu $v0, $v0, $v1
    sw $v0, 0x74($s0)
    slt $v0, $s1, $v0
    beq $v0, $zero, 14f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2D
    li $v0, 0x7
    j 13f
     sw $s1, 0x74($s0)
10:
    lw $a0, 0x74($s0)
    li $v1, 0xA6
    subu $v0, $zero, $a0
    sra $v0, $v0, 8
    mult $v0, $v1
    mflo $v1
    ori $v0, $zero, 0xA666
    nop
    beq $v1, $zero, 11f
     sw $v0, 0x7C($s0)
    addu $v0, $a0, $v1
    j 12f
     sw $v0, 0x74($s0)
11:
    li $v0, 0x8
    sh $v0, 0x84($s0)
12:
    lw $v0, 0x74($s0)
    bgtz $v0, 14f
     li $v0, 0x8
    sw $zero, 0x74($s0)
13:
    sh $v0, 0x84($s0)
14:
    jal BalloonCornersFit
     addu $a0, $s0, $zero
    j 16f
     li $s1, 0x1
15:
    lw $v0, 0x0($s0)
    jal TaskEnd
     sb $zero, 0xFF7($v0)
16:
    lh $v1, 0x84($s0)
17:
    blez $v1, 22f
     slti $v0, $v1, 0x4
    bne $v0, $zero, 18f
     lui $a0, 0x1                         # 0x00010000
    slti $v0, $v1, 0x8
    beq $v0, $zero, 22f
     slti $v0, $v1, 0x6
    beq $v0, $zero, 20f
     nop
    j 22f
     nop
18:
    lw $v0, 0x78($s0)
    subu $v1, $a0, $v0
    bltzl $v1, 19f
     addiu $v1, $v1, 0x3
19:
    sra $v1, $v1, 2
    bne $v1, $zero, 21f
     addu $v0, $v0, $v1
    j 22f
     sw $a0, 0x78($s0)
20:
    lw $v0, 0x78($s0)
    addiu $v0, $v0, 0x800
21:
    sw $v0, 0x78($s0)
22:
    beq $s2, $zero, 25f
     li $v0, 0x64
    lbu $v1, 0x9D($s0)
    bnel $v1, $v0, 24f
     sh $zero, 0xB0($s0)
    lhu $v0, 0xB0($s0)
    andi $v0, $v0, 0x10
    bne $v0, $zero, 23f
     li $v0, 0x68
    li $v0, 0x69
23:
    sh $v0, 0xAC($s0)
    li $a0, 0x1
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addiu $a3, $s0, 0xA4
    lhu $v0, 0xB0($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0xB0($s0)
24:
    li $a0, 0x1
    addu $a1, $zero, $zero
    lui $a2, %hi(LettersDrawLineStart)
    addiu $a2, $a2, %lo(LettersDrawLineStart)
    jal DrawAdd
     addiu $a3, $s0, 0x8C
25:
    beq $s1, $zero, 28f
     addu $s3, $zero, $zero
    li $s2, 0x14
    addu $s1, $s0, $zero
26:
    lhu $v0, 0x1E($s1)
    sltiu $v0, $v0, 0x4000
    beq $v0, $zero, 27f
     li $a0, 0x1
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawScaledLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawScaledLit)
    jal DrawAdd
     addu $a3, $s0, $s2
27:
    addiu $s2, $s2, 0x18
    addiu $s3, $s3, 0x1
    slti $v0, $s3, 0x4
    bne $v0, $zero, 26b
     addiu $s1, $s1, 0x18
28:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28
.section .rodata.BalloonRun_table, "a", @progbits
BalloonRun_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 6b
    .word 7b
    .word 9b
    .word 10b
    .word 15b

# @routine 860B9C20 BalloonEnd
# WHAT IT DOES: Ends a balloon's task.
# HOW: Gives back the letters, the sheet and the texts.
# Entry: the balloon. Exit: nothing.
.section .text.BalloonEnd, "ax", @progbits
.globl BalloonEnd
BalloonEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0xA0($s0)
    lw $a0, 0x8($s0)
    jal BlockFree
     sw $v0, 0xA0($s0)
    lw $a0, 0xC($s0)
    jal BlockFree
     sw $v0, 0x8($s0)
    sw $v0, 0xC($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
