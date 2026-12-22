# What is drawn flat on the screen where riders and boards are chosen: the
# names and marks of the boards, their qualities as bars, letters and numbers,
# the arrows, the entries, the pictures of the riders and the background.

.set noreorder
.set noat
.set nomacro

# @routine 8002529C QualityBarsInit
# WHAT IT DOES: Sets up the bars that show a board's three qualities: the task's first run.
# HOW: Puts them in a column at the place for the number of players, at half the size for one player, each with a color of its own and no width yet.
# Entry: the task, with its player. Exit: nothing.
.section .text.QualityBarsInit, "ax", @progbits
.globl QualityBarsInit
QualityBarsInit:
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    ori $a2, $zero, 0x8A08
    sw $ra, 0x38($sp)
    jal LoadPacked
     sw $s1, 0x34($sp)
    lui $a0, %hi(QualityBarsEnd)
    addiu $a0, $a0, %lo(QualityBarsEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    addu $a0, $s1, $zero
    li $a1, 0xB
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    lui $t3, %hi(quality_bar_places)
    addu $t3, $t3, $v0
    lhu $t3, %lo(quality_bar_places)($t3)
    lui $t1, %hi(quality_bar_places+0x2)
    addu $t1, $t1, $v0
    lhu $t1, %lo(quality_bar_places+0x2)($t1)
    lui $a0, %hi(quality_bar_places+0x4)
    addu $a0, $a0, $v0
    lhu $a0, %lo(quality_bar_places+0x4)($a0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     li $t0, 0x400
    li $t0, 0x200
    j 2f
     li $a3, 0x200
1:
    li $a3, 0x400
2:
    addu $a2, $zero, $zero
    sll $v0, $a0, 16
    sra $t2, $v0, 16
    li $t4, 0xB
    lui $a1, %hi(quality_bar_colors)
    addiu $a1, $a1, %lo(quality_bar_colors)
    addu $a0, $t1, $zero
    addu $v1, $s0, $zero
3:
    sh $t3, 0x0($v1)
    sh $a0, 0x2($v1)
    sh $t4, 0x8($v1)
    lbu $v0, 0x1($a1)
    addiu $a1, $a1, 0x2
    sb $zero, 0x12($v1)
    sh $t0, 0xA($v1)
    sh $a3, 0xC($v1)
    sw $s1, 0x4($v1)
    sh $zero, 0xE($v1)
    addiu $v0, $v0, 0x1
    sb $v0, 0x13($v1)
    lhu $v0, 0x1A($sp)
    addu $a0, $a0, $t2
    addiu $a2, $a2, 0x1
    sh $v0, 0x10($v1)
    slti $v0, $a2, 0x3
    bne $v0, $zero, 3b
     addiu $v1, $v1, 0x14
    lui $a0, %hi(QualityBarsWait)
    addiu $a0, $a0, %lo(QualityBarsWait)
    li $v0, 0x1
    sb $v0, 0x50($s0)
    li $v0, 0x8
    sb $zero, 0x51($s0)
    jal TaskSetStep
     sb $v0, 0x53($s0)
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 800253E0 QualityBarsWait
# WHAT IT DOES: Waits a few frames before the bars grow.
# HOW: Counts down.
# Entry: the task. Exit: nothing.
.section .text.QualityBarsWait, "ax", @progbits
.globl QualityBarsWait
QualityBarsWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0x53($a0)
    addiu $v0, $v0, -0x1
    sb $v0, 0x53($a0)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(QualityBarsGrow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(QualityBarsGrow)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80025418 QualityBarsGrow
# WHAT IT DOES: Lets the quality bars grow to the length for the board.
# HOW: Each grows by 8 a frame, by 12 from 16 on. The second and third start four frames after the one before. When none grows any more, or the board is changed, they follow the board at once.
# Entry: the task. Exit: nothing.
.section .text.QualityBarsGrow, "ax", @progbits
.globl QualityBarsGrow
QualityBarsGrow:
    addiu $sp, $sp, -0x30
    sw $s2, 0x20($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    addu $a2, $zero, $zero
    lbu $v1, 0x50($s2)
    addu $s0, $zero, $zero
    blez $v1, 4f
     addu $s3, $v0, $zero
    lui $t0, %hi(board_qualities)
    addiu $t0, $t0, %lo(board_qualities)
    lui $a3, %hi(quality_bar_lengths)
    addiu $a3, $a3, %lo(quality_bar_lengths)
    addu $a1, $s2, $zero
1:
    lbu $v0, 0x52($s2)
    addu $v0, $s3, $v0
    lbu $a0, 0x18A8($v0)
    lbu $v1, 0x18B0($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    addu $v1, $v1, $v0
    andi $v1, $v1, 0xFF
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    addu $v0, $v0, $s0
    addu $v0, $v0, $t0
    lbu $v0, 0x0($v0)
    lhu $a0, 0xE($a1)
    sll $v0, $v0, 1
    addu $v0, $v0, $a3
    lh $v0, 0x0($v0)
    andi $v1, $a0, 0xFFFF
    slt $v0, $v1, $v0
    beq $v0, $zero, 3f
     sltiu $v0, $v1, 0x10
    bne $v0, $zero, 2f
     addiu $v0, $a0, 0x8
    addiu $v0, $a0, 0xC
2:
    sh $v0, 0xE($a1)
    addiu $a2, $a2, 0x1
3:
    lbu $v0, 0x50($s2)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     addiu $a1, $a1, 0x14
4:
    lbu $v0, 0x50($s2)
    sltiu $v0, $v0, 0x3
    beq $v0, $zero, 5f
     nop
    lbu $v0, 0x51($s2)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x3
    bne $v0, $zero, 6f
     sb $v0, 0x51($s2)
    lbu $v0, 0x50($s2)
    addiu $v0, $v0, 0x1
    j 6f
     sb $v0, 0x50($s2)
5:
    bne $a2, $zero, 7f
     addu $s0, $zero, $zero
    lui $a0, %hi(QualityBarsFollow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(QualityBarsFollow)
6:
    addu $s0, $zero, $zero
7:
    addu $s1, $s2, $zero
8:
    lbu $a0, 0x52($s2)
    addu $a3, $s1, $zero
    addiu $s1, $s1, 0x14
    addiu $s0, $s0, 0x1
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawPart)
    addiu $a2, $a2, %lo(SheetSpriteDrawPart)
    jal DrawAdd
     addiu $a0, $a0, 0x8
    slti $v0, $s0, 0x3
    bne $v0, $zero, 8b
     nop
    lbu $v0, 0x52($s2)
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lhu $v1, 0x1898($v0)
    li $v0, 0x9
    bne $v1, $v0, 9f
     nop
    lui $a0, %hi(QualityBarsFollow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(QualityBarsFollow)
9:
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800255A0 QualityBarsFollow
# WHAT IT DOES: Draws the quality bars of the board in the window.
# HOW: Sets the length of each from the board's qualities.
# Entry: the task. Exit: nothing.
.section .text.QualityBarsFollow, "ax", @progbits
.globl QualityBarsFollow
QualityBarsFollow:
    addiu $sp, $sp, -0x30
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s3, $v0, $zero
    addu $s1, $zero, $zero
    lui $s5, %hi(board_qualities)
    addiu $s5, $s5, %lo(board_qualities)
    lui $s4, %hi(quality_bar_lengths)
    addiu $s4, $s4, %lo(quality_bar_lengths)
    addu $s0, $s2, $zero
1:
    lbu $v0, 0x52($s2)
    addu $v0, $s3, $v0
    lbu $a0, 0x18A8($v0)
    lbu $v1, 0x18B0($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    addu $v1, $v1, $v0
    andi $v1, $v1, 0xFF
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    addu $v0, $v0, $s1
    addu $v0, $v0, $s5
    lbu $v0, 0x0($v0)
    addu $a3, $s0, $zero
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $v0, 0x0($v0)
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawPart)
    addiu $a2, $a2, %lo(SheetSpriteDrawPart)
    sh $v0, 0xE($s0)
    lbu $a0, 0x52($s2)
    addiu $s1, $s1, 0x1
    addiu $s0, $s0, 0x14
    jal DrawAdd
     addiu $a0, $a0, 0x8
    slti $v0, $s1, 0x3
    bne $v0, $zero, 1b
     nop
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8002567C QualityBarsEnd
# WHAT IT DOES: Gives the bars' pictures back when their task ends.
# HOW: Frees the sheet they share.
# Entry: the task. Exit: nothing.
.section .text.QualityBarsEnd, "ax", @progbits
.globl QualityBarsEnd
QualityBarsEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800256A8 QualityMarksInit
# WHAT IT DOES: Sets up the marks for the three qualities of the board a player has now: the task's first run.
# HOW: Two qualities share a picture, five pictures in all; there is a larger set for one player.
# Entry: the task, with its player. Exit: nothing.
.section .text.QualityMarksInit, "ax", @progbits
.globl QualityMarksInit
QualityMarksInit:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    ori $a2, $zero, 0x8A08
    sw $ra, 0x28($sp)
    jal LoadPacked
     sw $s1, 0x24($sp)
    lui $a0, %hi(QualityMarksEnd)
    addiu $a0, $a0, %lo(QualityMarksEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     li $t0, 0xC
    li $t0, 0x11
1:
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    lui $t3, %hi(quality_mark_places)
    addu $t3, $t3, $v0
    lhu $t3, %lo(quality_mark_places)($t3)
    addu $a2, $zero, $zero
    lui $t2, %hi(quality_mark_places+0x4)
    addu $t2, $t2, $v0
    lh $t2, %lo(quality_mark_places+0x4)($t2)
    lui $t1, %hi(board_qualities)
    addiu $t1, $t1, %lo(board_qualities)
    lui $t4, 0xBA2E                      # 0xBA2E8BA3
    ori $t4, $t4, 0x8BA3
    lui $a3, %hi(quality_mark_places+0x2)
    addu $a3, $a3, $v0
    lhu $a3, %lo(quality_mark_places+0x2)($a3)
    addu $a1, $s0, $zero
2:
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    sh $t3, 0x0($a1)
    sh $a3, 0x2($a1)
    lbu $v0, 0x24($s0)
    addu $v0, $a0, $v0
    lbu $v1, 0xD($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    addu $v0, $v0, $a2
    addu $v0, $v0, $t1
    lbu $v0, 0x0($v0)
    addiu $v0, $v0, -0x1
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    addu $v0, $t0, $v0
    sh $v0, 0x8($a1)
    lbu $v0, 0x24($s0)
    addu $a0, $a0, $v0
    lbu $v1, 0xD($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    addu $v0, $v0, $a2
    addu $v0, $v0, $t1
    lbu $v1, 0x0($v0)
    addiu $v1, $v1, -0x1
    srl $v0, $v1, 31
    addu $v1, $v1, $v0
    sra $v1, $v1, 1
    addiu $v1, $v1, 0x7
    andi $v1, $v1, 0xFF
    multu $v1, $t4
    addu $a3, $a3, $t2
    addiu $a2, $a2, 0x1
    sw $s1, 0x4($a1)
    mfhi $t5
    srl $a0, $t5, 3
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    subu $v0, $v0, $a0
    subu $v1, $v1, $v0
    sb $v1, 0xA($a1)
    slti $v0, $a2, 0x3
    bne $v0, $zero, 2b
     addiu $a1, $a1, 0xC
    lui $a0, %hi(QualityMarksDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(QualityMarksDraw)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80025824 QualityMarksDraw
# WHAT IT DOES: Draws the marks of a board's qualities.
# HOW: When the player goes to choose a board they all become the mark for one that is not known yet.
# Entry: the task. Exit: nothing.
.section .text.QualityMarksDraw, "ax", @progbits
.globl QualityMarksDraw
QualityMarksDraw:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s3, $v0, $zero
    addu $s0, $zero, $zero
    addu $s1, $s2, $zero
1:
    lbu $a0, 0x24($s2)
    addu $a3, $s1, $zero
    addiu $s1, $s1, 0xC
    addiu $s0, $s0, 0x1
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    jal DrawAdd
     addiu $a0, $a0, 0x8
    slti $v0, $s0, 0x3
    bne $v0, $zero, 1b
     nop
    lbu $v0, 0x24($s2)
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lhu $v1, 0x1898($v0)
    li $v0, 0x3
    bne $v1, $v0, 4f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    li $v0, 0x1
    bne $v1, $v0, 2f
     li $a1, 0xD
    li $a1, 0x12
2:
    addu $s0, $zero, $zero
    li $v1, 0x8
    addu $a0, $s2, $zero
3:
    sh $a1, 0x8($a0)
    sb $v1, 0xA($a0)
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x3
    bne $v0, $zero, 3b
     addiu $a0, $a0, 0xC
    lui $a0, %hi(QualityMarksUnknown)
    jal TaskSetStep
     addiu $a0, $a0, %lo(QualityMarksUnknown)
4:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80025904 QualityMarksUnknown
# WHAT IT DOES: Draws the marks while a player looks among the boards.
# HOW: When a board is taken they show its qualities; when the player goes back they show those of the board in the window.
# Entry: the task. Exit: nothing.
.section .text.QualityMarksUnknown, "ax", @progbits
.globl QualityMarksUnknown
QualityMarksUnknown:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s3, $v0, $zero
    addu $s1, $zero, $zero
    addu $s0, $s2, $zero
1:
    lbu $a0, 0x24($s2)
    addu $a3, $s0, $zero
    addiu $s0, $s0, 0xC
    addiu $s1, $s1, 0x1
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    jal DrawAdd
     addiu $a0, $a0, 0x8
    slti $v0, $s1, 0x3
    bne $v0, $zero, 1b
     nop
    lbu $a0, 0x24($s2)
    sll $v0, $a0, 1
    addu $v0, $v0, $s3
    lhu $v1, 0x1898($v0)
    li $v0, 0xA
    bne $v1, $v0, 2f
     sltiu $v0, $v1, 0x3
    lui $a0, %hi(QualityMarksTaken)
    j 5f
     addiu $a0, $a0, %lo(QualityMarksTaken)
2:
    beq $v0, $zero, 6f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    li $v0, 0x1
    bne $v1, $v0, 3f
     li $a2, 0xC
    li $a2, 0x11
3:
    addu $s1, $zero, $zero
    lui $t1, %hi(board_qualities)
    addiu $t1, $t1, %lo(board_qualities)
    lui $t0, 0xBA2E                      # 0xBA2E8BA3
    ori $t0, $t0, 0x8BA3
    addu $v0, $s3, $a0
    lbu $a0, 0x18A8($v0)
    addu $a1, $s2, $zero
    lbu $v1, 0x18B0($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    addu $v1, $v1, $v0
    andi $v1, $v1, 0xFF
    sll $v0, $v1, 1
    addu $a3, $v0, $v1
4:
    addu $a0, $a3, $s1
    addu $a0, $a0, $t1
    lbu $v0, 0x0($a0)
    addiu $v0, $v0, -0x1
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    addu $v0, $a2, $v0
    sh $v0, 0x8($a1)
    lbu $v1, 0x0($a0)
    addiu $v1, $v1, -0x1
    srl $v0, $v1, 31
    addu $v1, $v1, $v0
    sra $v1, $v1, 1
    addiu $v1, $v1, 0x7
    andi $v1, $v1, 0xFF
    multu $v1, $t0
    addiu $s1, $s1, 0x1
    mfhi $t2
    srl $a0, $t2, 3
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    subu $v0, $v0, $a0
    subu $v1, $v1, $v0
    sb $v1, 0xA($a1)
    slti $v0, $s1, 0x3
    bne $v0, $zero, 4b
     addiu $a1, $a1, 0xC
    lui $a0, %hi(QualityMarksDraw)
    addiu $a0, $a0, %lo(QualityMarksDraw)
5:
    jal TaskSetStep
     nop
6:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80025A88 QualityMarksTaken
# WHAT IT DOES: Draws the marks for the board that has been taken, while its owner may still change it.
# HOW: Sets them each frame from the board in the window; back at the kinds they become the mark for one that is not known yet.
# Entry: the task. Exit: nothing.
.section .text.QualityMarksTaken, "ax", @progbits
.globl QualityMarksTaken
QualityMarksTaken:
    addiu $sp, $sp, -0x30
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s6, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v1, 0x8($v1)
    addu $s5, $v0, $zero
    li $v0, 0x1
    bne $v1, $v0, 1f
     li $s2, 0xC
    li $s2, 0x11
1:
    lbu $v0, 0x24($s3)
    addu $s0, $zero, $zero
    lui $s6, %hi(board_qualities)
    addiu $s6, $s6, %lo(board_qualities)
    addu $v0, $s5, $v0
    lbu $a0, 0x18A8($v0)
    addu $s1, $s3, $zero
    lbu $v1, 0x18B0($v0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    addu $v1, $v1, $v0
    andi $v1, $v1, 0xFF
    sll $v0, $v1, 1
    addu $s4, $v0, $v1
    addu $a0, $s4, $s0
2:
    addu $a0, $a0, $s6
    lbu $v0, 0x0($a0)
    addiu $v0, $v0, -0x1
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    addu $v0, $s2, $v0
    sh $v0, 0x8($s1)
    lbu $v1, 0x0($a0)
    addiu $v1, $v1, -0x1
    srl $v0, $v1, 31
    addu $v1, $v1, $v0
    sra $v1, $v1, 1
    addiu $v1, $v1, 0x7
    andi $v1, $v1, 0xFF
    lui $v0, 0xBA2E                      # 0xBA2E8BA3
    ori $v0, $v0, 0x8BA3
    multu $v1, $v0
    addiu $s0, $s0, 0x1
    addu $a3, $s1, $zero
    addu $a1, $zero, $zero
    mfhi $t0
    srl $a0, $t0, 3
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    subu $v0, $v0, $a0
    subu $v1, $v1, $v0
    sb $v1, 0xA($s1)
    lbu $a0, 0x24($s3)
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    addiu $s1, $s1, 0xC
    jal DrawAdd
     addiu $a0, $a0, 0x8
    slti $v0, $s0, 0x3
    bnel $v0, $zero, 2b
     addu $a0, $s4, $s0
    lbu $v0, 0x24($s3)
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lhu $v1, 0x1898($v0)
    li $v0, 0x3
    bne $v1, $v0, 5f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    li $v0, 0x1
    bne $v1, $v0, 3f
     li $s2, 0xD
    li $s2, 0x12
3:
    addu $s0, $zero, $zero
    li $v1, 0x8
    addu $a0, $s3, $zero
4:
    sh $s2, 0x8($a0)
    sb $v1, 0xA($a0)
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x3
    bne $v0, $zero, 4b
     addiu $a0, $a0, 0xC
    lui $a0, %hi(QualityMarksUnknown)
    jal TaskSetStep
     addiu $a0, $a0, %lo(QualityMarksUnknown)
5:
    lw $ra, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80025C38 QualityMarksEnd
# WHAT IT DOES: Gives the marks' pictures back when their task ends.
# HOW: Frees the sheet they share.
# Entry: the task. Exit: nothing.
.section .text.QualityMarksEnd, "ax", @progbits
.globl QualityMarksEnd
QualityMarksEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80025C64 ChoiceEntriesInit
# WHAT IT DOES: Sets up the entries a player goes through: the task's first run.
# HOW: Three of them in a row at the place for the number of players; two others in the game with a story.
# Entry: the task, with its player. Exit: nothing.
.section .text.ChoiceEntriesInit, "ax", @progbits
.globl ChoiceEntriesInit
ChoiceEntriesInit:
    addiu $sp, $sp, -0x38
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    ori $a2, $zero, 0x8A08
    sw $ra, 0x30($sp)
    jal LoadPacked
     sw $s1, 0x2C($sp)
    lui $a0, %hi(ChoiceEntriesEnd)
    addiu $a0, $a0, %lo(ChoiceEntriesEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     li $a3, 0x8
    li $a3, 0x5
1:
    li $v0, 0x3
    sb $v0, 0x33($s0)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x4($v1)
    bne $v0, $zero, 2f
     li $v0, 0x2
    lui $a1, %hi(choice_story_entry_place)
    lhu $a1, %lo(choice_story_entry_place)($a1)
    lui $a2, %hi(quality_mark_places)
    lhu $a2, %lo(quality_mark_places)($a2)
    lui $v1, %hi(quality_mark_places+0x2)
    lhu $v1, %lo(quality_mark_places+0x2)($v1)
    li $a3, 0x6
    j 3f
     sb $v0, 0x33($s0)
2:
    lbu $v1, 0x8($v1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    lui $a1, %hi(choice_entry_places)
    addu $a1, $a1, $v0
    lhu $a1, %lo(choice_entry_places)($a1)
    lui $a2, %hi(choice_entry_places+0x2)
    addu $a2, $a2, $v0
    lhu $a2, %lo(choice_entry_places+0x2)($a2)
    lui $v1, %hi(choice_entry_places+0x4)
    addu $v1, $v1, $v0
    lhu $v1, %lo(choice_entry_places+0x4)($v1)
3:
    lbu $v0, 0x33($s0)
    blez $v0, 5f
     addu $a0, $zero, $zero
    sll $v0, $v1, 16
    sra $t0, $v0, 16
    li $t1, 0xFF
    addu $v1, $s0, $zero
4:
    addu $v0, $a3, $a0
    sh $a1, 0x0($v1)
    sh $a2, 0x2($v1)
    sh $v0, 0x8($v1)
    sb $zero, 0xD($v1)
    sb $zero, 0xC($v1)
    sh $t1, 0xA($v1)
    sw $s1, 0x4($v1)
    addiu $v1, $v1, 0x10
    addu $v0, $s0, $a0
    sb $zero, 0x30($v0)
    lbu $v0, 0x33($s0)
    addiu $a0, $a0, 0x1
    slt $v0, $a0, $v0
    bne $v0, $zero, 4b
     addu $a1, $a1, $t0
5:
    lui $a0, %hi(ChoiceEntriesDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ChoiceEntriesDraw)
    lw $ra, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80025DAC ChoiceEntriesDraw
# WHAT IT DOES: Draws the entries, with the one a player is at blinking.
# HOW: That one fades down and up again in 32 frames while the choice is open, the others are half seen.
# Entry: the task. Exit: nothing.
.section .text.ChoiceEntriesDraw, "ax", @progbits
.globl ChoiceEntriesDraw
ChoiceEntriesDraw:
    addiu $sp, $sp, -0x38
    sw $s2, 0x20($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lbu $v1, 0x33($s2)
    addu $s3, $zero, $zero
    blez $v1, 7f
     addu $s4, $v0, $zero
    li $s5, 0xFF
    addu $s1, $s2, $zero
    addu $s0, $s2, $zero
1:
    lbu $v1, 0x34($s2)
    addu $v0, $s4, $v1
    lbu $v0, 0x18D2($v0)
    bne $v0, $s3, 5f
     li $v0, 0x50
    sll $v0, $v1, 1
    addu $v0, $v0, $s4
    lhu $v0, 0x1898($v0)
    bnel $v0, $zero, 4f
     sb $zero, 0x30($s0)
    lbu $v0, 0x30($s0)
    addiu $v0, $v0, 0x1
    andi $v1, $v0, 0xFF
    sb $v0, 0x30($s0)
    sltiu $v0, $v1, 0x11
    beq $v0, $zero, 2f
     sll $v0, $v1, 3
    j 3f
     subu $v0, $s5, $v0
2:
    addiu $v0, $v0, -0x1
3:
    sh $v0, 0xA($s1)
    lbu $v0, 0x30($s0)
    andi $v0, $v0, 0x1F
    j 6f
     sb $v0, 0x30($s0)
4:
    j 6f
     sh $s5, 0xA($s1)
5:
    sh $v0, 0xA($s1)
    sb $zero, 0x30($s0)
6:
    lbu $a0, 0x34($s2)
    addu $a3, $s1, $zero
    addiu $s1, $s1, 0x10
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addiu $a0, $a0, 0xC
    lbu $v0, 0x33($s2)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x1
7:
    lbu $v0, 0x34($s2)
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $v1, 0x1898($v0)
    li $v0, 0x2
    bne $v1, $v0, 8f
     nop
    lui $a0, %hi(ChoiceEntriesFlash)
    jal TaskRunStep
     addiu $a0, $a0, %lo(ChoiceEntriesFlash)
8:
    lw $ra, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80025EE4 ChoiceEntriesFlash
# WHAT IT DOES: Draws the entries after one was taken, with that one flashing.
# HOW: It glows every other frame, by the player's timer.
# Entry: the task. Exit: nothing.
.section .text.ChoiceEntriesFlash, "ax", @progbits
.globl ChoiceEntriesFlash
ChoiceEntriesFlash:
    addiu $sp, $sp, -0x38
    sw $s2, 0x20($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lbu $v1, 0x33($s2)
    addu $s1, $zero, $zero
    blez $v1, 4f
     addu $s3, $v0, $zero
    li $s4, 0xFF
    li $s6, 0x50
    addu $s0, $s2, $zero
1:
    addu $v0, $s2, $s1
    sb $zero, 0x30($v0)
    lbu $v0, 0x34($s2)
    addu $v0, $s3, $v0
    lbu $v0, 0x18D2($v0)
    bnel $v0, $s1, 3f
     sh $s6, 0xA($s0)
    sh $s4, 0xA($s0)
    lbu $v0, 0x34($s2)
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lhu $v0, 0x18A0($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 2f
     addu $s5, $s1, $zero
    j 3f
     sb $s4, 0xD($s0)
2:
    sb $zero, 0xD($s0)
3:
    lbu $a0, 0x34($s2)
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    addu $a3, $s0, $zero
    jal DrawAdd
     addiu $a0, $a0, 0xC
    lbu $v0, 0x33($s2)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x10
4:
    lbu $v0, 0x34($s2)
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lhu $v1, 0x1898($v0)
    li $v0, 0x2
    beq $v1, $v0, 5f
     sll $v0, $s5, 4
    addu $v0, $s2, $v0
    lui $a0, %hi(ChoiceEntriesDraw)
    addiu $a0, $a0, %lo(ChoiceEntriesDraw)
    jal TaskRunStep
     sb $zero, 0xD($v0)
5:
    lw $ra, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80025FFC ChoiceEntriesEnd
# WHAT IT DOES: Gives the entries' pictures back when their task ends.
# HOW: Frees the sheet they share.
# Entry: the task. Exit: nothing.
.section .text.ChoiceEntriesEnd, "ax", @progbits
.globl ChoiceEntriesEnd
ChoiceEntriesEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80026028 QualityNamesInit
# WHAT IT DOES: Sets up the names of the three qualities: the task's first run.
# HOW: Puts them in a column at the place for the number of players.
# Entry: the task. Exit: nothing.
.section .text.QualityNamesInit, "ax", @progbits
.globl QualityNamesInit
QualityNamesInit:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    ori $a2, $zero, 0x8A08
    sw $ra, 0x28($sp)
    jal LoadPacked
     sw $s1, 0x24($sp)
    lui $a0, %hi(QualityNamesEnd)
    addiu $a0, $a0, %lo(QualityNamesEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    addu $a0, $zero, $zero
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    lui $a2, %hi(quality_name_places)
    addu $a2, $a2, $v0
    lhu $a2, %lo(quality_name_places)($a2)
    lui $a1, %hi(quality_name_places+0x4)
    addu $a1, $a1, $v0
    lh $a1, %lo(quality_name_places+0x4)($a1)
    lui $v1, %hi(quality_name_places+0x2)
    addu $v1, $v1, $v0
    lhu $v1, %lo(quality_name_places+0x2)($v1)
1:
    sh $v1, 0x2($s0)
    addu $v1, $v1, $a1
    addiu $v0, $a0, 0x2
    sh $a2, 0x0($s0)
    sh $v0, 0x8($s0)
    sw $s1, 0x4($s0)
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x3
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0xC
    lui $a0, %hi(QualityNamesDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(QualityNamesDraw)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800260EC QualityNamesDraw
# WHAT IT DOES: Draws the names of the qualities in every player's window.
# HOW: The same three in each window's view.
# Entry: the task. Exit: nothing.
.section .text.QualityNamesDraw, "ax", @progbits
.globl QualityNamesDraw
QualityNamesDraw:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $sp, $sp, -0x30
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lbu $v0, 0x8($v0)
    addu $s4, $a0, $zero
    blez $v0, 3f
     addu $s2, $zero, $zero
    addu $s1, $zero, $zero
1:
    addiu $s3, $s2, 0x8
    addu $s0, $s4, $zero
2:
    andi $a0, $s3, 0xFFFF
    li $a1, 0x7
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x3
    bne $v0, $zero, 2b
     addiu $s0, $s0, 0xC
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addu $s1, $zero, $zero
3:
    lw $ra, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80026190 QualityNamesEnd
# WHAT IT DOES: Gives the names' pictures back when their task ends.
# HOW: Frees the sheet they share.
# Entry: the task. Exit: nothing.
.section .text.QualityNamesEnd, "ax", @progbits
.globl QualityNamesEnd
QualityNamesEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800261BC BoardArrowsInit
# WHAT IT DOES: Sets up the arrows with which kinds and boards are changed: the task's first run.
# HOW: Two for each player, at the places for the number of players.
# Entry: the task. Exit: nothing.
.section .text.BoardArrowsInit, "ax", @progbits
.globl BoardArrowsInit
BoardArrowsInit:
    addiu $sp, $sp, -0x38
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x30($sp)
    jal SceneMemory
     sw $s1, 0x2C($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    jal LoadPacked
     ori $a2, $zero, 0x8A08
    lui $a0, %hi(BoardArrowsEnd)
    addiu $a0, $a0, %lo(BoardArrowsEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    lui $t2, %hi(board_arrow_places)
    addu $t2, $t2, $v0
    lhu $t2, %lo(board_arrow_places)($t2)
    lui $t0, %hi(board_arrow_places+0x2)
    addu $t0, $t0, $v0
    lhu $t0, %lo(board_arrow_places+0x2)($t0)
    lui $at, %hi(board_arrow_places+0x4)
    addu $at, $at, $v0
    lhu $v0, %lo(board_arrow_places+0x4)($at)
    beq $v1, $zero, 3f
     addu $a1, $zero, $zero
    sll $v0, $v0, 16
    sra $a3, $v0, 16
    li $t1, 0xFF
    addu $v1, $zero, $zero
1:
    sll $a2, $a1, 1
    addu $a0, $t2, $zero
2:
    addu $v0, $a2, $v1
    sll $v0, $v0, 4
    addu $v0, $s0, $v0
    sh $a0, 0x0($v0)
    sh $v1, 0x8($v0)
    addiu $v1, $v1, 0x1
    sh $t0, 0x2($v0)
    sw $s1, 0x4($v0)
    sh $t1, 0xA($v0)
    sb $zero, 0xD($v0)
    sb $zero, 0xC($v0)
    slti $v0, $v1, 0x2
    bne $v0, $zero, 2b
     addu $a0, $a0, $a3
    addu $v0, $s0, $a1
    sb $zero, 0x80($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $a1, $a1, 0x1
    slt $v0, $a1, $v0
    bne $v0, $zero, 1b
     addu $v1, $zero, $zero
3:
    lui $a0, %hi(BoardArrowsDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardArrowsDraw)
    lw $ra, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 800262D4 BoardArrowsDraw
# WHAT IT DOES: Draws the arrows of the players who are choosing a kind or a board.
# HOW: They blink in 32 frames, and stand lower for the board than for the kind. They stay lit during a move, and also when the kind holds one board only. That last mark is not set back between players, so it holds for the ones after too.
# Entry: the task. Exit: nothing.
.section .text.BoardArrowsDraw, "ax", @progbits
.globl BoardArrowsDraw
BoardArrowsDraw:
    addiu $sp, $sp, -0x68
    sw $s3, 0x4C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x64($sp)
    sw $fp, 0x60($sp)
    sw $s7, 0x5C($sp)
    sw $s6, 0x58($sp)
    sw $s5, 0x54($sp)
    sw $s4, 0x50($sp)
    sw $s2, 0x48($sp)
    sw $s1, 0x44($sp)
    jal SceneMemory
     sw $s0, 0x40($sp)
    lui $a1, %hi(session)
    lw $a1, %lo(session)($a1)
    lbu $v1, 0x8($a1)
    li $fp, 0x1
    addu $s5, $zero, $zero
    blez $v1, 12f
     sw $v0, 0x14($sp)
    li $t2, 0xFF
    addu $s1, $s3, $zero
    lw $s7, 0x14($sp)
    li $t3, 0x10
    addu $s6, $zero, $zero
    sw $t3, 0x24($sp)
    sw $s1, 0x2C($sp)
1:
    lhu $a0, 0x1898($s7)
    addiu $v0, $a0, -0x3
    sltiu $v0, $v0, 0x8
    beql $v0, $zero, 10f
     sb $zero, 0x80($s1)
    lbu $v0, 0x8($a1)
    lui $t3, %hi(board_arrow_places+0x2)
    addiu $t3, $t3, %lo(board_arrow_places+0x2)
    sll $v1, $v0, 1
    addu $v0, $v1, $v0
    sll $v0, $v0, 1
    addu $v0, $v0, $t3
    lhu $s4, 0x0($v0)
    sltiu $v0, $a0, 0x6
    bne $v0, $zero, 2f
     addu $t1, $s7, $zero
    lw $t3, 0x14($sp)
    lui $at, %hi(board_arrow_drops)
    addu $at, $at, $v1
    lhu $v1, %lo(board_arrow_drops)($at)
    addu $v0, $t3, $s5
    lbu $a0, 0x18A8($v0)
    addu $s4, $s4, $v1
    jal RiderBoardsCount
     sw $t2, 0x38($sp)
    xori $v0, $v0, 0x1
    sltu $v0, $zero, $v0
    subu $v0, $zero, $v0
    and $fp, $fp, $v0
    lw $t2, 0x38($sp)
    addu $t1, $s7, $zero
2:
    addu $s2, $s1, $zero
    lbu $v0, 0x80($s1)
    addu $s0, $s6, $zero
    addiu $t0, $s6, 0x2
    addiu $v0, $v0, 0x1
    sb $v0, 0x80($s1)
    sll $v0, $s0, 4
3:
    addu $a0, $s3, $v0
    sh $s4, 0x2($a0)
    lhu $v0, 0x1898($t1)
    xori $v1, $v0, 0x4
    sltu $v1, $zero, $v1
    xori $v0, $v0, 0x9
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    beq $v1, $zero, 6f
     andi $v0, $fp, 0xFF
    beq $v0, $zero, 7f
     sll $v0, $s0, 4
    lbu $v0, 0x80($s2)
    sltiu $v0, $v0, 0x11
    beq $v0, $zero, 4f
     nop
    lhu $v0, 0xA($a0)
    j 5f
     addiu $v0, $v0, -0x8
4:
    lhu $v0, 0xA($a0)
    addiu $v0, $v0, 0x8
5:
    sh $v0, 0xA($a0)
    lbu $v1, 0x80($s2)
    li $v0, 0x20
    bne $v1, $v0, 9f
     addiu $a0, $s5, 0xC
    sll $v0, $s0, 4
    j 8f
     addu $v0, $s3, $v0
6:
    sll $v0, $s0, 4
7:
    addu $v0, $s3, $v0
    sb $zero, 0x80($s2)
8:
    sh $t2, 0xA($v0)
    addiu $a0, $s5, 0xC
9:
    andi $a0, $a0, 0xFFFF
    sll $a3, $s0, 4
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    addu $a3, $s3, $a3
    sw $t0, 0x30($sp)
    sw $t1, 0x34($sp)
    jal DrawAdd
     sw $t2, 0x38($sp)
    addiu $s0, $s0, 0x1
    lw $t0, 0x30($sp)
    lw $t1, 0x34($sp)
    lw $t2, 0x38($sp)
    slt $v0, $s0, $t0
    bne $v0, $zero, 3b
     sll $v0, $s0, 4
    j 11f
     nop
10:
    lw $t3, 0x2C($sp)
    sh $t2, 0xA($t3)
    lw $t3, 0x24($sp)
    addu $v0, $s3, $t3
    sh $t2, 0xA($v0)
11:
    lw $t3, 0x24($sp)
    lbu $v0, 0x80($s1)
    addiu $t3, $t3, 0x20
    sw $t3, 0x24($sp)
    lw $t3, 0x2C($sp)
    andi $v0, $v0, 0x1F
    addiu $t3, $t3, 0x20
    sw $t3, 0x2C($sp)
    sb $v0, 0x80($s1)
    lui $a1, %hi(session)
    lw $a1, %lo(session)($a1)
    addiu $s7, $s7, 0x2
    addiu $s6, $s6, 0x2
    lbu $v0, 0x8($a1)
    addiu $s5, $s5, 0x1
    slt $v0, $s5, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x1
12:
    lw $ra, 0x64($sp)
    lw $fp, 0x60($sp)
    lw $s7, 0x5C($sp)
    lw $s6, 0x58($sp)
    lw $s5, 0x54($sp)
    lw $s4, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 80026538 BoardArrowsEnd
# WHAT IT DOES: Gives the arrows' pictures back when their task ends.
# HOW: Frees the sheet they share.
# Entry: the task. Exit: nothing.
.section .text.BoardArrowsEnd, "ax", @progbits
.globl BoardArrowsEnd
BoardArrowsEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80026564 ColorArrowsInit
# WHAT IT DOES: Sets up the arrows with which a rider's color is changed: the task's first run.
# HOW: Two for each player, at the places for the number of players.
# Entry: the task. Exit: nothing.
.section .text.ColorArrowsInit, "ax", @progbits
.globl ColorArrowsInit
ColorArrowsInit:
    addiu $sp, $sp, -0x38
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x30($sp)
    jal SceneMemory
     sw $s1, 0x2C($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    jal LoadPacked
     ori $a2, $zero, 0x8A08
    lui $a0, %hi(ColorArrowsEnd)
    addiu $a0, $a0, %lo(ColorArrowsEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    lui $t2, %hi(color_arrow_places)
    addu $t2, $t2, $v0
    lhu $t2, %lo(color_arrow_places)($t2)
    lui $t0, %hi(color_arrow_places+0x2)
    addu $t0, $t0, $v0
    lhu $t0, %lo(color_arrow_places+0x2)($t0)
    lui $at, %hi(color_arrow_places+0x4)
    addu $at, $at, $v0
    lhu $v0, %lo(color_arrow_places+0x4)($at)
    beq $v1, $zero, 3f
     addu $a1, $zero, $zero
    sll $v0, $v0, 16
    sra $a3, $v0, 16
    li $t1, 0xFF
    addu $v0, $s0, $a1
1:
    sb $zero, 0x80($v0)
    addu $v1, $zero, $zero
    sll $a2, $a1, 1
    addu $a0, $t2, $zero
2:
    addu $v0, $a2, $v1
    sll $v0, $v0, 4
    addu $v0, $s0, $v0
    sh $a0, 0x0($v0)
    sh $v1, 0x8($v0)
    addiu $v1, $v1, 0x1
    sh $t0, 0x2($v0)
    sw $s1, 0x4($v0)
    sh $t1, 0xA($v0)
    sb $zero, 0xD($v0)
    sb $zero, 0xC($v0)
    slti $v0, $v1, 0x2
    bne $v0, $zero, 2b
     addu $a0, $a0, $a3
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $a1, $a1, 0x1
    slt $v0, $a1, $v0
    bne $v0, $zero, 1b
     addu $v0, $s0, $a1
3:
    lui $a0, %hi(ColorArrowsDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ColorArrowsDraw)
    lw $ra, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8002667C ColorArrowsDraw
# WHAT IT DOES: Draws the arrows of the players who are choosing a color.
# HOW: They blink in 32 frames and stay lit while the rider changes.
# Entry: the task. Exit: nothing.
.section .text.ColorArrowsDraw, "ax", @progbits
.globl ColorArrowsDraw
ColorArrowsDraw:
    addiu $sp, $sp, -0x50
    sw $s2, 0x30($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s1, 0x2C($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v1, 0x8($v1)
    blez $v1, 10f
     addu $s4, $zero, $zero
    li $fp, 0xFF
    addu $s1, $s2, $zero
    li $t2, 0x10
    addu $t1, $s1, $zero
    addu $s6, $v0, $zero
    addu $s5, $zero, $zero
1:
    lhu $v0, 0x1898($s6)
    addiu $v0, $v0, -0xF
    sltiu $v0, $v0, 0x3
    beq $v0, $zero, 8f
     addu $t0, $s6, $zero
    addu $s3, $s1, $zero
    lbu $v0, 0x80($s1)
    addu $s0, $s5, $zero
    addiu $s7, $s5, 0x2
    addiu $v0, $v0, 0x1
    sb $v0, 0x80($s1)
2:
    lhu $v1, 0x1898($t0)
    li $v0, 0x10
    beq $v1, $v0, 5f
     sll $v0, $s0, 4
    lbu $v0, 0x80($s3)
    sltiu $v0, $v0, 0x11
    beq $v0, $zero, 3f
     sll $v1, $s0, 4
    addu $v1, $s2, $v1
    lhu $v0, 0xA($v1)
    j 4f
     addiu $v0, $v0, -0x8
3:
    addu $v1, $s2, $v1
    lhu $v0, 0xA($v1)
    addiu $v0, $v0, 0x8
4:
    sh $v0, 0xA($v1)
    lbu $v1, 0x80($s3)
    li $v0, 0x20
    bne $v1, $v0, 7f
     addiu $a0, $s4, 0xC
    sll $v0, $s0, 4
    j 6f
     addu $v0, $s2, $v0
5:
    addu $v0, $s2, $v0
    sb $zero, 0x80($s3)
6:
    sh $fp, 0xA($v0)
    addiu $a0, $s4, 0xC
7:
    sll $a3, $s0, 4
    andi $a0, $a0, 0xFFFF
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    addu $a3, $s2, $a3
    sw $t0, 0x18($sp)
    sw $t1, 0x1C($sp)
    jal DrawAdd
     sw $t2, 0x20($sp)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $s7
    lw $t0, 0x18($sp)
    lw $t1, 0x1C($sp)
    beq $v0, $zero, 9f
     lw $t2, 0x20($sp)
    j 2b
     nop
8:
    addu $v0, $s2, $t2
    sb $zero, 0x80($s1)
    sh $fp, 0xA($t1)
    sh $fp, 0xA($v0)
9:
    lbu $v0, 0x80($s1)
    addiu $t2, $t2, 0x20
    addiu $t1, $t1, 0x20
    andi $v0, $v0, 0x1F
    sb $v0, 0x80($s1)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $s6, $s6, 0x2
    addiu $s5, $s5, 0x2
    lbu $v0, 0x8($v0)
    addiu $s4, $s4, 0x1
    slt $v0, $s4, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x1
10:
    lw $ra, 0x4C($sp)
    lw $fp, 0x48($sp)
    lw $s7, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80026834 ColorArrowsEnd
# WHAT IT DOES: Gives the arrows' pictures back when their task ends.
# HOW: Frees the sheet they share.
# Entry: the task. Exit: nothing.
.section .text.ColorArrowsEnd, "ax", @progbits
.globl ColorArrowsEnd
ColorArrowsEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80026860 BoardKindNamesInit
# WHAT IT DOES: Sets up the name of the kind of board each player has: the task's first run.
# HOW: A board that stands alone has a picture of its own name instead, set by its width. The place moved for one player's lone board stays moved for the players after.
# Entry: the task. Exit: nothing.
.section .text.BoardKindNamesInit, "ax", @progbits
.globl BoardKindNamesInit
BoardKindNamesInit:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    addu $s2, $v0, $zero
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    jal LoadPacked
     ori $a2, $zero, 0x8A08
    lui $a0, %hi(BoardKindNamesEnd)
    addiu $a0, $a0, %lo(BoardKindNamesEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    lbu $v1, 0x8($a0)
    sll $v0, $v1, 2
    lui $a3, %hi(board_kind_taken_places)
    addu $a3, $a3, $v0
    lhu $a3, %lo(board_kind_taken_places)($a3)
    lui $t1, %hi(board_kind_taken_places+0x2)
    addu $t1, $t1, $v0
    lhu $t1, %lo(board_kind_taken_places+0x2)($t1)
    beq $v1, $zero, 7f
     addu $a2, $zero, $zero
    li $t5, 0x3
    li $t0, 0x1
    lui $t4, %hi(board_name_taken_places)
    addiu $t4, $t4, %lo(board_name_taken_places)
    lui $t3, %hi(lone_board_name_halves)
    addiu $t3, $t3, %lo(lone_board_name_halves)
    li $t2, 0xFF
    addu $a1, $s0, $zero
1:
    addu $v0, $s2, $a2
    lbu $v1, 0x18A8($v0)
    bne $v1, $t5, 4f
     nop
    lbu $v1, 0x8($a0)
    bne $v1, $t0, 2f
     addu $v0, $a0, $a2
    lbu $v0, 0xD($v0)
    addiu $a3, $a3, 0x18
    j 3f
     addiu $a0, $v0, 0x30
2:
    lbu $a0, 0xD($v0)
    sll $v1, $v1, 2
    addu $v1, $v1, $t4
    lhu $v1, 0x0($v1)
    sll $v0, $a0, 1
    addu $v0, $v0, $t3
    lhu $v0, 0x0($v0)
    addiu $a0, $a0, 0x23
    subu $a3, $v1, $v0
3:
    j 6f
     sh $a0, 0x8($a1)
4:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    bne $v0, $t0, 5f
     li $a0, 0x1D
    li $a0, 0x36
5:
    addu $v0, $v1, $a0
    sh $v0, 0x8($a1)
6:
    sb $zero, 0xD($a1)
    sb $zero, 0xC($a1)
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    sh $a3, 0x0($a1)
    sh $t1, 0x2($a1)
    sh $t2, 0xA($a1)
    sw $s1, 0x4($a1)
    lbu $v0, 0x8($a0)
    addiu $a2, $a2, 0x1
    slt $v0, $a2, $v0
    bne $v0, $zero, 1b
     addiu $a1, $a1, 0x10
7:
    lui $a0, %hi(BoardKindNamesDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardKindNamesDraw)
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800269C8 BoardKindNamesDraw
# WHAT IT DOES: Draws the name of each player's kind of board.
# HOW: While a kind is chosen the name in the window's middle, before and after it the taken one; none during a move. It flashes every other frame once the kind is taken.
# Entry: the task. Exit: nothing.
.section .text.BoardKindNamesDraw, "ax", @progbits
.globl BoardKindNamesDraw
BoardKindNamesDraw:
    addiu $sp, $sp, -0x40
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lui $t0, %hi(session)
    lw $t0, %lo(session)($t0)
    lbu $v1, 0x8($t0)
    blez $v1, 12f
     addu $s2, $zero, $zero
    lui $s6, %hi(board_kind_taken_places)
    addiu $s6, $s6, %lo(board_kind_taken_places)
    addiu $fp, $s6, 0x2
    li $s4, 0x1
    lui $s5, %hi(board_kind_choice_places)
    addiu $s5, $s5, %lo(board_kind_choice_places)
    addiu $s7, $s5, 0x2
    addu $s1, $v0, $zero
    addu $s3, $s1, $zero
1:
    lhu $a0, 0x1898($s1)
    li $v0, 0x4
    andi $v1, $a0, 0xFFFF
    beq $v1, $v0, 11f
     addiu $v0, $a0, -0x3
    sltiu $v0, $v0, 0x8
    bne $v0, $zero, 6f
     nop
    lbu $a2, 0x8($t0)
    sll $a1, $a2, 2
    addu $v0, $a1, $s6
    lhu $a3, 0x0($v0)
    addu $v0, $t0, $s2
    lbu $a0, 0xD($v0)
    addu $v0, $a1, $fp
    lhu $t0, 0x0($v0)
    andi $v1, $a0, 0xFF
    sltiu $v0, $v1, 0x9
    bne $v0, $zero, 4f
     nop
    bne $a2, $s4, 2f
     sll $v0, $v1, 1
    addiu $a0, $a0, 0x30
    j 3f
     addiu $a3, $a3, 0x18
2:
    lui $v1, %hi(board_name_taken_places)
    addu $v1, $v1, $a1
    lhu $v1, %lo(board_name_taken_places)($v1)
    lui $at, %hi(lone_board_name_halves)
    addu $at, $at, $v0
    lhu $v0, %lo(lone_board_name_halves)($at)
    addiu $a0, $a0, 0x23
    subu $a3, $v1, $v0
3:
    j 8f
     sh $a0, 0x8($s0)
4:
    bne $a2, $s4, 5f
     li $a0, 0x1D
    li $a0, 0x36
5:
    lbu $v0, 0x18A8($s3)
    j 7f
     addu $v0, $a0, $v0
6:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    sll $v1, $v1, 2
    addu $v0, $v1, $s5
    lhu $a3, 0x0($v0)
    addu $v1, $v1, $s7
    lbu $v0, 0x18A8($s3)
    lhu $t0, 0x0($v1)
    addiu $v0, $v0, 0x1D
7:
    sh $v0, 0x8($s0)
8:
    sh $a3, 0x0($s0)
    sh $t0, 0x2($s0)
    lhu $v0, 0x1898($s1)
    addiu $v0, $v0, -0x5
    sltiu $v0, $v0, 0x2
    beql $v0, $zero, 10f
     sb $zero, 0xD($s0)
    lhu $v0, 0x18A0($s1)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 9f
     li $v0, 0xFF
    j 10f
     sb $v0, 0xD($s0)
9:
    sb $zero, 0xD($s0)
10:
    addiu $a0, $s2, 0xC
    andi $a0, $a0, 0xFFFF
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s0, $zero
11:
    lui $t0, %hi(session)
    lw $t0, %lo(session)($t0)
    addiu $s0, $s0, 0x10
    addiu $s1, $s1, 0x2
    lbu $v0, 0x8($t0)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addiu $s3, $s3, 0x1
12:
    lw $ra, 0x3C($sp)
    lw $fp, 0x38($sp)
    lw $s7, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80026BAC BoardKindNamesEnd
# WHAT IT DOES: Gives the kinds' pictures back when their task ends.
# HOW: Frees the sheet they share.
# Entry: the task. Exit: nothing.
.section .text.BoardKindNamesEnd, "ax", @progbits
.globl BoardKindNamesEnd
BoardKindNamesEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80026BD8 BoardNamesInit
# WHAT IT DOES: Sets up the name of the board each player has: the task's first run.
# HOW: One picture stands for all the boards that stand alone. For one player there is a plate behind the name too.
# Entry: the task. Exit: nothing.
.section .text.BoardNamesInit, "ax", @progbits
.globl BoardNamesInit
BoardNamesInit:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    addu $s2, $v0, $zero
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    jal LoadPacked
     ori $a2, $zero, 0x8A08
    lui $a0, %hi(BoardNamesEnd)
    addiu $a0, $a0, %lo(BoardNamesEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a1, %hi(session)
    lw $a1, %lo(session)($a1)
    lbu $v1, 0x8($a1)
    sll $v0, $v1, 2
    lui $t0, %hi(board_name_taken_places)
    addu $t0, $t0, $v0
    lhu $t0, %lo(board_name_taken_places)($t0)
    lui $a3, %hi(board_name_taken_places+0x2)
    addu $a3, $a3, $v0
    lhu $a3, %lo(board_name_taken_places+0x2)($a3)
    beq $v1, $zero, 5f
     addu $a2, $zero, $zero
    li $t2, 0x1
    li $t1, 0xFF
    addu $v1, $s0, $zero
1:
    addu $v0, $a1, $a2
    lbu $v0, 0xD($v0)
    sltiu $v0, $v0, 0x9
    bne $v0, $zero, 2f
     nop
    j 4f
     li $a0, 0x35
2:
    lbu $v0, 0x8($a1)
    bne $v0, $t2, 3f
     li $a0, 0x24
    li $a0, 0x43
3:
    addu $v0, $s2, $a2
    lbu $v0, 0x18B0($v0)
    addu $a0, $a0, $v0
4:
    sb $zero, 0xD($v1)
    sb $zero, 0xC($v1)
    lui $a1, %hi(session)
    lw $a1, %lo(session)($a1)
    sh $t0, 0x0($v1)
    sh $a3, 0x2($v1)
    sh $t1, 0xA($v1)
    sh $a0, 0x8($v1)
    sw $s1, 0x4($v1)
    lbu $v0, 0x8($a1)
    addiu $a2, $a2, 0x1
    slt $v0, $a2, $v0
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0x10
5:
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    lbu $v1, 0x8($a0)
    li $v0, 0x1
    bne $v1, $v0, 6f
     li $v0, 0x38
    sh $v0, 0x40($s0)
    li $v0, -0x58
    sh $v0, 0x42($s0)
    li $v0, 0x42
    sw $s1, 0x44($s0)
    sh $v0, 0x48($s0)
    lbu $v0, 0xD($a0)
    sltiu $v0, $v0, 0x9
    bne $v0, $zero, 6f
     li $v0, 0x50
    sh $v0, 0x40($s0)
6:
    lui $a0, %hi(BoardNamesDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardNamesDraw)
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80026D34 BoardNamesDraw
# WHAT IT DOES: Draws the name of each player's board, where there is one to show.
# HOW: While a board is chosen the name in the window's middle, else the taken one, which has the plate behind it when it stands at the screen's top. It flashes every other frame once the board is taken.
# Entry: the task. Exit: nothing.
.section .text.BoardNamesDraw, "ax", @progbits
.globl BoardNamesDraw
BoardNamesDraw:
    addiu $sp, $sp, -0x40
    sw $s6, 0x30($sp)
    addu $s6, $a0, $zero
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v1, 0x8($v1)
    blez $v1, 13f
     addu $s4, $zero, $zero
    lui $fp, %hi(board_name_taken_places)
    addiu $fp, $fp, %lo(board_name_taken_places)
    lui $s7, %hi(board_name_choice_places)
    addiu $s7, $s7, %lo(board_name_choice_places)
    addu $s1, $s6, $zero
    li $s5, 0xC
    addu $s3, $v0, $zero
    addu $s2, $s3, $zero
1:
    lhu $a1, 0x1898($s3)
    andi $a0, $a1, 0xFFFF
    sltiu $v1, $a0, 0x3
    xori $v0, $a0, 0xA
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bne $v1, $zero, 2f
     addiu $v0, $a1, -0x3
    xori $v1, $a0, 0x6
    sltiu $v1, $v1, 0x1
    sltiu $v0, $a0, 0xB
    xori $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 12f
     addiu $v0, $a1, -0x3
2:
    sltiu $v0, $v0, 0x8
    bne $v0, $zero, 4f
     nop
    lui $a1, %hi(session)
    lw $a1, %lo(session)($a1)
    lbu $a0, 0x8($a1)
    lui $t0, %hi(board_name_taken_places+0x2)
    addiu $t0, $t0, %lo(board_name_taken_places+0x2)
    sll $v1, $a0, 2
    addu $v0, $v1, $t0
    lhu $a2, 0x0($v0)
    addu $v1, $v1, $fp
    lhu $v1, 0x0($v1)
    li $v0, 0x1
    bnel $a0, $v0, 3f
     addu $v0, $a1, $s4
    lbu $v0, 0x18B0($s2)
    j 6f
     addiu $v0, $v0, 0x43
3:
    lbu $v0, 0xD($v0)
    sltiu $v0, $v0, 0x9
    beq $v0, $zero, 6f
     li $v0, 0x35
    lbu $v0, 0x18B0($s2)
    j 6f
     addiu $v0, $v0, 0x24
4:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    lui $t0, %hi(board_name_choice_places+0x2)
    addiu $t0, $t0, %lo(board_name_choice_places+0x2)
    lbu $v1, 0x18A8($s2)
    sll $a1, $v0, 2
    addu $v0, $a1, $t0
    lhu $a2, 0x0($v0)
    addu $v0, $a1, $s7
    lhu $a0, 0x0($v0)
    li $v0, 0x3
    bne $v1, $v0, 5f
     addu $v1, $a0, $zero
    lbu $v0, 0x18B0($s2)
    lui $v1, %hi(board_kind_choice_places)
    addu $v1, $v1, $a1
    lhu $v1, %lo(board_kind_choice_places)($v1)
    j 6f
     addiu $v0, $v0, 0x2C
5:
    lbu $v0, 0x18B0($s2)
    addiu $v0, $v0, 0x24
6:
    sh $v1, 0x0($s1)
    sh $a2, 0x2($s1)
    sh $v0, 0x8($s1)
    lhu $v1, 0x1898($s3)
    li $v0, 0x6
    bnel $v1, $v0, 8f
     sb $zero, 0xD($s1)
    lhu $v0, 0x18A0($s3)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 7f
     li $v0, 0xFF
    j 8f
     sb $v0, 0xD($s1)
7:
    sb $zero, 0xD($s1)
8:
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    li $v1, -0x58
    bne $v0, $v1, 10f
     andi $a0, $s5, 0xFFFF
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v0, $v0, $s4
    lbu $v0, 0xD($v0)
    sltiu $v0, $v0, 0x9
    beq $v0, $zero, 9f
     andi $s0, $s5, 0xFFFF
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s1, $zero
    li $v0, 0x38
    sh $v0, 0x40($s6)
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    j 11f
     addiu $a3, $s6, 0x40
9:
    li $v0, 0x50
    sh $v0, 0x40($s6)
    andi $a0, $s5, 0xFFFF
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    j 11f
     addiu $a3, $s6, 0x40
10:
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    addu $a3, $s1, $zero
11:
    jal DrawAdd
     nop
12:
    addiu $s1, $s1, 0x10
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $s5, $s5, 0x1
    addiu $s3, $s3, 0x2
    lbu $v0, 0x8($v0)
    addiu $s4, $s4, 0x1
    slt $v0, $s4, $v0
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0x1
13:
    lw $ra, 0x3C($sp)
    lw $fp, 0x38($sp)
    lw $s7, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80026FC8 BoardNamesEnd
# WHAT IT DOES: Gives the names' pictures back when their task ends.
# HOW: Frees the sheet they share.
# Entry: the task. Exit: nothing.
.section .text.BoardNamesEnd, "ax", @progbits
.globl BoardNamesEnd
BoardNamesEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80026FF4 WindowMarksInit
# WHAT IT DOES: Sets up the marks that tell the players' windows apart: the task's first run.
# HOW: One for each player, all at the same place in their windows; a smaller set for three and four players.
# Entry: the task. Exit: nothing.
.section .text.WindowMarksInit, "ax", @progbits
.globl WindowMarksInit
WindowMarksInit:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x5E30
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5280
    li $a2, 0x1B48
    sw $ra, 0x28($sp)
    jal LoadPacked
     sw $s0, 0x20($sp)
    lui $a0, %hi(WindowMarksEnd)
    addiu $a0, $a0, %lo(WindowMarksEnd)
    jal TaskSetEnd
     addu $s0, $v0, $zero
    lui $a2, %hi(session)
    lw $a2, %lo(session)($a2)
    lbu $v0, 0x8($a2)
    sltiu $v1, $v0, 0x3
    xori $v1, $v1, 0x1
    sll $t0, $v1, 3
    sll $v1, $v0, 2
    lui $a3, %hi(window_mark_places)
    addu $a3, $a3, $v1
    lhu $a3, %lo(window_mark_places)($a3)
    lui $at, %hi(window_mark_places+0x2)
    addu $at, $at, $v1
    lhu $v1, %lo(window_mark_places+0x2)($at)
    beq $v0, $zero, 2f
     addu $a1, $zero, $zero
    addu $a0, $s1, $zero
1:
    addu $v0, $t0, $a1
    sh $a3, 0x0($a0)
    sh $v1, 0x2($a0)
    sh $v0, 0x8($a0)
    sw $s0, 0x4($a0)
    lbu $v0, 0x8($a2)
    addiu $a1, $a1, 0x1
    slt $v0, $a1, $v0
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0xC
2:
    lui $a0, %hi(WindowMarksDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(WindowMarksDraw)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800270B8 WindowMarksDraw
# WHAT IT DOES: Draws each player's mark in the player's window.
# HOW: One in each view.
# Entry: the task. Exit: nothing.
.section .text.WindowMarksDraw, "ax", @progbits
.globl WindowMarksDraw
WindowMarksDraw:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $sp, $sp, -0x28
    sw $ra, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lbu $v0, 0x8($v0)
    blez $v0, 2f
     addu $s0, $zero, $zero
    addu $s1, $a0, $zero
1:
    addiu $a0, $s0, 0xC
    andi $a0, $a0, 0xFFFF
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s1, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0xC
2:
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8002712C WindowMarksEnd
# WHAT IT DOES: Gives the marks' pictures back when their task ends.
# HOW: Frees the sheet they share.
# Entry: the task. Exit: nothing.
.section .text.WindowMarksEnd, "ax", @progbits
.globl WindowMarksEnd
WindowMarksEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80027158 BoardKindPictureInit
# WHAT IT DOES: Sets up a picture for the first player's kind of board: the task's first run. Nothing is known to reach it.
# HOW: Loads the sheet and takes the picture by the kind.
# Entry: the task. Exit: nothing.
.section .text.BoardKindPictureInit, "ax", @progbits
.globl BoardKindPictureInit
BoardKindPictureInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    addu $s2, $v0, $zero
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    jal LoadPacked
     ori $a2, $zero, 0x8A08
    lui $a0, %hi(BoardKindPictureEnd)
    addiu $a0, $a0, %lo(BoardKindPictureEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    li $v0, -0x20
    sh $v0, 0x0($s0)
    li $v0, 0x8
    sh $v0, 0x2($s0)
    lbu $v0, 0x18A8($s2)
    lui $a0, %hi(BoardKindPictureDraw)
    addiu $a0, $a0, %lo(BoardKindPictureDraw)
    sw $s1, 0x4($s0)
    addiu $v0, $v0, 0x16
    jal TaskSetStep
     sh $v0, 0x8($s0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800271E4 BoardKindPictureDraw
# WHAT IT DOES: Draws the picture of the kind while the first player chooses one.
# HOW: Follows the kind.
# Entry: the task. Exit: nothing.
.section .text.BoardKindPictureDraw, "ax", @progbits
.globl BoardKindPictureDraw
BoardKindPictureDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a0, $v0, $zero
    lhu $v1, 0x1898($a0)
    li $v0, 0x3
    bne $v1, $v0, 1f
     addu $a1, $zero, $zero
    lbu $v0, 0x18A8($a0)
    li $a0, 0xC
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    addu $a3, $s0, $zero
    addiu $v0, $v0, 0x16
    jal DrawAdd
     sh $v0, 0x8($s0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002723C BoardKindPictureEnd
# WHAT IT DOES: Gives the picture of the kind back when its task ends.
# HOW: Frees the sheet.
# Entry: the task. Exit: nothing.
.section .text.BoardKindPictureEnd, "ax", @progbits
.globl BoardKindPictureEnd
BoardKindPictureEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80027268 DropWindowInit
# WHAT IT DOES: Sets up the window that comes down over a player's own: the task's first run.
# HOW: It is made of three parts for two players and of two for others.
# Entry: the task, with its player. Exit: nothing.
.section .text.DropWindowInit, "ax", @progbits
.globl DropWindowInit
DropWindowInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    sw $ra, 0x1C($sp)
    jal LoadPacked
     ori $a2, $zero, 0x8A08
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v1, 0x8($v1)
    addu $a1, $zero, $zero
    xori $v1, $v1, 0x2
    sltiu $v1, $v1, 0x1
    subu $v1, $zero, $v1
    andi $v1, $v1, 0x3
    ori $v1, $v1, 0x2
    beq $v1, $zero, 2f
     addu $a2, $v0, $zero
    addu $a0, $s0, $zero
1:
    sw $a2, 0x4($a0)
    addiu $a1, $a1, 0x1
    slt $v0, $a1, $v1
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0xC
2:
    lui $a0, %hi(DropWindowEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(DropWindowEnd)
    lui $a0, %hi(DropWindowWait)
    jal TaskSetStep
     addiu $a0, $a0, %lo(DropWindowWait)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800272FC DropWindowWait
# WHAT IT DOES: Waits until the window is called for.
# HOW: Watches the player's state.
# Entry: the task. Exit: nothing.
.section .text.DropWindowWait, "ax", @progbits
.globl DropWindowWait
DropWindowWait:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x24($s0)
    sll $v1, $v1, 1
    addu $v1, $v1, $v0
    lhu $v1, 0x1898($v1)
    li $v0, 0x1A
    bne $v1, $v0, 1f
     nop
    lui $a0, %hi(DropWindowPlace)
    jal TaskRunStep
     addiu $a0, $a0, %lo(DropWindowPlace)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80027348 DropWindowPlace
# WHAT IT DOES: Puts the parts of the window above the player's own.
# HOW: One below the other for two players, side by side for others.
# Entry: the task. Exit: nothing.
.section .text.DropWindowPlace, "ax", @progbits
.globl DropWindowPlace
DropWindowPlace:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    lbu $v1, 0x8($v0)
    li $v0, 0x2
    bne $v1, $v0, 1f
     li $t4, -0x38
    li $t4, -0x58
    li $t3, -0x64
    addu $a2, $zero, $zero
    li $v0, 0x10
    li $t0, 0x27
    j 2f
     li $a1, 0x3
1:
    li $t3, -0x5C
    li $a2, 0x38
    addu $v0, $zero, $zero
    li $t0, 0x2A
    li $a1, 0x2
2:
    andi $a3, $a1, 0xFF
    blez $a3, 4f
     addu $v1, $zero, $zero
    addu $t2, $a2, $zero
    sll $v0, $v0, 16
    sra $t1, $v0, 16
    li $t5, 0xC
    addu $a2, $t3, $zero
    addu $a1, $t4, $zero
3:
    sh $a2, 0x2($a0)
    addu $a2, $a2, $t1
    addu $v0, $t0, $v1
    sh $a1, 0x0($a0)
    sh $v0, 0x8($a0)
    sb $t5, 0xA($a0)
    addiu $a0, $a0, 0xC
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $a3
    bne $v0, $zero, 3b
     addu $a1, $a1, $t2
4:
    lui $a0, %hi(DropWindowComeDown)
    jal TaskSetStep
     addiu $a0, $a0, %lo(DropWindowComeDown)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80027400 DropWindowComeDown
# WHAT IT DOES: Lets the window come down and holds it there.
# HOW: Moves the parts while the player's state says so, and moves the state on when they are in place. When the player is through with it, it goes up again.
# Entry: the task. Exit: nothing.
.section .text.DropWindowComeDown, "ax", @progbits
.globl DropWindowComeDown
DropWindowComeDown:
    addiu $sp, $sp, -0x38
    sw $s3, 0x24($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v1, 0x8($v1)
    addu $s5, $v0, $zero
    li $v0, 0x2
    bne $v1, $v0, 1f
     li $s6, -0x10
    li $s6, -0x14
    li $s2, 0x14
    j 2f
     li $v1, 0x3
1:
    li $s2, 0x13
    li $v1, 0x2
2:
    lbu $v0, 0x24($s3)
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lhu $v0, 0x1898($v0)
    xori $v0, $v0, 0x1A
    sltiu $v0, $v0, 0x1
    subu $v0, $zero, $v0
    and $s2, $s2, $v0
    andi $v0, $v1, 0xFF
    blez $v0, 4f
     addu $s1, $zero, $zero
    addu $s4, $v0, $zero
    addu $s0, $s3, $zero
3:
    lhu $v0, 0x2($s0)
    addiu $s1, $s1, 0x1
    addu $a3, $s0, $zero
    addu $a1, $zero, $zero
    addu $v0, $v0, $s2
    sh $v0, 0x2($s0)
    lbu $a0, 0x24($s3)
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    addiu $s0, $s0, 0xC
    jal DrawAdd
     addiu $a0, $a0, 0xC
    slt $v0, $s1, $s4
    bne $v0, $zero, 3b
     nop
4:
    lbu $v0, 0x24($s3)
    sll $v0, $v0, 1
    addu $a0, $v0, $s5
    lhu $v1, 0x1898($a0)
    li $v0, 0x1A
    bne $v1, $v0, 5f
     li $v0, 0x1E
    lh $v1, 0x2($s3)
    sll $v0, $s6, 16
    sra $v0, $v0, 16
    bne $v1, $v0, 6f
     li $v0, 0x1B
    j 6f
     sh $v0, 0x1898($a0)
5:
    bne $v1, $v0, 6f
     nop
    lui $a0, %hi(DropWindowGoUp)
    jal TaskSetStep
     addiu $a0, $a0, %lo(DropWindowGoUp)
6:
    lw $ra, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80027544 DropWindowGoUp
# WHAT IT DOES: Lets the window go up again.
# HOW: Moves the parts until they are out of sight, then opens the player's choice.
# Entry: the task. Exit: nothing.
.section .text.DropWindowGoUp, "ax", @progbits
.globl DropWindowGoUp
DropWindowGoUp:
    addiu $sp, $sp, -0x38
    sw $s3, 0x24($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v1, 0x8($v1)
    addu $s6, $v0, $zero
    li $v0, 0x2
    bne $v1, $v0, 1f
     li $s5, -0x5C
    li $s5, -0x64
    li $v0, 0x3
    j 2f
     li $s2, -0x14
1:
    li $v0, 0x2
    li $s2, -0x13
2:
    andi $v0, $v0, 0xFF
    blez $v0, 4f
     addu $s1, $zero, $zero
    addu $s4, $v0, $zero
    addu $s0, $s3, $zero
3:
    lhu $v0, 0x2($s0)
    addiu $s1, $s1, 0x1
    addu $a3, $s0, $zero
    addu $a1, $zero, $zero
    addu $v0, $v0, $s2
    sh $v0, 0x2($s0)
    lbu $a0, 0x24($s3)
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    addiu $s0, $s0, 0xC
    jal DrawAdd
     addiu $a0, $a0, 0xC
    slt $v0, $s1, $s4
    bne $v0, $zero, 3b
     nop
4:
    lh $v1, 0x2($s3)
    sll $v0, $s5, 16
    sra $v0, $v0, 16
    bne $v1, $v0, 5f
     nop
    lbu $v0, 0x24($s3)
    lui $a0, %hi(DropWindowWait)
    addiu $a0, $a0, %lo(DropWindowWait)
    sll $v0, $v0, 1
    addu $v0, $v0, $s6
    jal TaskSetStep
     sh $zero, 0x1898($v0)
5:
    lw $ra, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8002764C DropWindowEnd
# WHAT IT DOES: Gives the window's pictures back when its task ends.
# HOW: Frees the sheet its parts share.
# Entry: the task. Exit: nothing.
.section .text.DropWindowEnd, "ax", @progbits
.globl DropWindowEnd
DropWindowEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80027678 QualityNumbersInit
# WHAT IT DOES: Sets up the numbers for a board's three qualities: the task's first run.
# HOW: Two pictures of digits each for one player, a line of text each for more. The first digit holds the sheet in either case, for its giving back.
# Entry: the task, with its player. Exit: nothing.
.section .text.QualityNumbersInit, "ax", @progbits
.globl QualityNumbersInit
QualityNumbersInit:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    addu $a0, $zero, $zero
    sw $ra, 0x20($sp)
    jal LettersLoad
     sw $s0, 0x18($sp)
    lui $a0, %hi(QualityNumbersEnd)
    addiu $a0, $a0, %lo(QualityNumbersEnd)
    jal TaskSetEnd
     addu $s0, $v0, $zero
    li $t6, 0x1
    lui $v0, %hi(quality_number_places+0x4)
    addiu $v0, $v0, %lo(quality_number_places+0x4)
    addiu $t3, $v0, -0x4
    addiu $t2, $v0, -0x2
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    addu $t0, $zero, $zero
    addu $a3, $s1, $zero
    lbu $v1, 0x8($a0)
    li $t1, 0xC
    addu $a1, $a3, $zero
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    lui $at, %hi(quality_number_places+0x4)
    addu $at, $at, $v0
    lhu $v0, %lo(quality_number_places+0x4)($at)
    addiu $t5, $a1, 0x48
    addu $a2, $a0, $zero
    sw $s0, 0x4($s1)
    sll $v0, $v0, 16
    sra $t4, $v0, 16
1:
    lbu $v1, 0x8($a2)
    bne $v1, $t6, 2f
     sll $v0, $v1, 1
    lhu $v0, 0x6($t3)
    sh $v0, 0x0($a1)
    lbu $v1, 0x8($a2)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $t3
    lhu $v0, 0x0($v0)
    addu $a0, $s1, $t1
    addiu $v0, $v0, 0x8
    sh $v0, 0x0($a0)
    lbu $v1, 0x8($a2)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $t2
    lhu $v0, 0x0($v0)
    addu $v0, $v0, $t0
    sh $v0, 0x2($a1)
    lbu $v1, 0x8($a2)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $t2
    lhu $v0, 0x0($v0)
    addu $v0, $v0, $t0
    sh $v0, 0x2($a0)
    sw $s0, 0x4($a1)
    j 3f
     sw $s0, 0x4($a0)
2:
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $t3
    lhu $v0, 0x0($v0)
    sh $v0, 0x48($a3)
    lbu $v1, 0x8($a2)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $t2
    lhu $v0, 0x0($v0)
    sh $zero, 0x4C($a3)
    addu $v0, $v0, $t0
    sh $v0, 0x4A($a3)
3:
    addu $t0, $t0, $t4
    addiu $a3, $a3, 0xC
    addiu $a1, $a1, 0x18
    slt $v0, $a1, $t5
    bne $v0, $zero, 1b
     addiu $t1, $t1, 0x18
    lui $a0, %hi(QualityNumbersDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(QualityNumbersDraw)
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800277F4 QualityNumbersDraw
# WHAT IT DOES: Draws the numbers for the qualities of the board in the window; none while a kind is being chosen.
# HOW: Writes each as two places, then draws the digits one by one or the text as a line.
# Entry: the task. Exit: nothing.
.section .text.QualityNumbersDraw, "ax", @progbits
.globl QualityNumbersDraw
QualityNumbersDraw:
    addiu $sp, $sp, -0x48
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lbu $v1, 0x75($s2)
    addu $a1, $v0, $v1
    lbu $a2, 0x18A8($a1)
    lbu $a1, 0x18B0($a1)
    sll $v1, $v1, 1
    addu $v1, $v1, $v0
    lhu $v0, 0x1898($v1)
    sll $a0, $a2, 1
    addu $a0, $a0, $a2
    addiu $v0, $v0, -0x3
    sltiu $v0, $v0, 0x2
    bne $v0, $zero, 6f
     addu $a1, $a1, $a0
    addu $s4, $zero, $zero
    sll $v0, $a1, 1
    addu $v0, $v0, $a1
    li $t0, 0x48
    addu $fp, $s2, $zero
    addu $s7, $s2, $zero
    addu $s6, $zero, $zero
    li $s5, 0x6C
    sw $v0, 0x14($sp)
    sw $t0, 0x1C($sp)
1:
    lw $t0, 0x14($sp)
    addu $s0, $s2, $s5
    addu $v0, $t0, $s4
    lui $t0, %hi(board_qualities)
    addiu $t0, $t0, %lo(board_qualities)
    addu $v0, $v0, $t0
    lbu $a2, 0x0($v0)
    lui $a1, %hi(D_8009E288)
    addiu $a1, $a1, %lo(D_8009E288)
    jal sprintf
     addu $a0, $s0, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    li $v0, 0x1
    bne $v1, $v0, 4f
     li $a1, 0x7
    addu $s0, $zero, $zero
    addu $s3, $s6, $zero
    addiu $s1, $s7, 0x6C
2:
    lbu $v1, 0x0($s1)
    li $t0, 0x20
    beql $v1, $t0, 3f
     addiu $s0, $s0, 0x1
    addu $v0, $s3, $s0
    sll $a3, $v0, 1
    addu $a3, $a3, $v0
    sll $a3, $a3, 2
    addu $a3, $s2, $a3
    addiu $v0, $v1, -0x30
    sh $v0, 0x8($a3)
    lbu $a0, 0x75($s2)
    li $a1, 0x7
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addiu $a0, $a0, 0x8
    addiu $s0, $s0, 0x1
3:
    slti $v0, $s0, 0x2
    bne $v0, $zero, 2b
     addiu $s1, $s1, 0x1
    j 5f
     nop
4:
    sw $s0, 0x50($fp)
    lw $t0, 0x1C($sp)
    lbu $a0, 0x75($s2)
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    addu $a3, $s2, $t0
    jal DrawAdd
     addiu $a0, $a0, 0x8
5:
    lw $t0, 0x1C($sp)
    addiu $fp, $fp, 0xC
    addiu $s7, $s7, 0x3
    addiu $s6, $s6, 0x2
    addiu $s5, $s5, 0x3
    addiu $s4, $s4, 0x1
    slti $v0, $s4, 0x3
    addiu $t0, $t0, 0xC
    bne $v0, $zero, 1b
     sw $t0, 0x1C($sp)
6:
    lw $ra, 0x44($sp)
    lw $fp, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 800279A8 QualityNumbersEnd
# WHAT IT DOES: Gives the digits' pictures back when their task ends.
# HOW: Frees the sheet they share.
# Entry: the task. Exit: nothing.
.section .text.QualityNumbersEnd, "ax", @progbits
.globl QualityNumbersEnd
QualityNumbersEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800279D4 ChoiceBackgroundInit
# WHAT IT DOES: Loads the background of the screen: the task's first run.
# HOW: Holds its file.
# Entry: the task. Exit: nothing.
.section .text.ChoiceBackgroundInit, "ax", @progbits
.globl ChoiceBackgroundInit
ChoiceBackgroundInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x71D0
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x6CF0
    sw $ra, 0x14($sp)
    jal LoadPacked
     li $a2, 0xAE0
    lui $a0, %hi(ChoiceBackgroundEnd)
    addiu $a0, $a0, %lo(ChoiceBackgroundEnd)
    jal TaskSetEnd
     sw $v0, 0x2C($s0)
    lui $a0, %hi(ChoiceBackgroundSetUp)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ChoiceBackgroundSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80027A28 ChoiceBackgroundSetUp
# WHAT IT DOES: Sets the background up once its file is there.
# HOW: Has its record filled in from the file.
# Entry: the task. Exit: nothing.
.section .text.ChoiceBackgroundSetUp, "ax", @progbits
.globl ChoiceBackgroundSetUp
ChoiceBackgroundSetUp:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal TileMapInit
     lw $a1, 0x2C($a0)
    lui $a0, %hi(ChoiceBackgroundSlide)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ChoiceBackgroundSlide)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80027A50 ChoiceBackgroundSlide
# WHAT IT DOES: Draws the background, sliding.
# HOW: Moves it one to the right and down each frame, round in 1024.
# Entry: the task. Exit: nothing.
.section .text.ChoiceBackgroundSlide, "ax", @progbits
.globl ChoiceBackgroundSlide
ChoiceBackgroundSlide:
    addiu $sp, $sp, -0x18
    addu $a3, $a0, $zero
    sw $ra, 0x10($sp)
    lhu $v0, 0x0($a3)
    lhu $v1, 0x2($a3)
    li $a0, 0x7
    addiu $v0, $v0, 0x1
    sh $v0, 0x0($a3)
    lhu $v0, 0x0($a3)
    addu $a1, $zero, $zero
    addiu $v1, $v1, 0x1
    sh $v1, 0x2($a3)
    lhu $v1, 0x2($a3)
    lui $a2, %hi(TileMapDraw)
    addiu $a2, $a2, %lo(TileMapDraw)
    andi $v0, $v0, 0x3FF
    andi $v1, $v1, 0x3FF
    sh $v0, 0x0($a3)
    jal DrawAdd
     sh $v1, 0x2($a3)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80027AAC ChoiceBackgroundEnd
# WHAT IT DOES: Gives the background's file back when its task ends.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.ChoiceBackgroundEnd, "ax", @progbits
.globl ChoiceBackgroundEnd
ChoiceBackgroundEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x2C($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80027AD8 MiddlePictureInit
# WHAT IT DOES: Sets up a picture in the middle of the screen, three quarters of the size and half seen: the task's first run. Nothing is known to reach it.
# HOW: Loads the sheet and sets the picture's record.
# Entry: the task. Exit: nothing.
.section .text.MiddlePictureInit, "ax", @progbits
.globl MiddlePictureInit
MiddlePictureInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    ori $a2, $zero, 0x8A08
    sw $ra, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    lui $a0, %hi(MiddlePictureEnd)
    addiu $a0, $a0, %lo(MiddlePictureEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a0, %hi(MiddlePictureDraw)
    addiu $a0, $a0, %lo(MiddlePictureDraw)
    li $v0, 0x6
    sh $v0, 0x8($s0)
    li $v0, 0x300
    sh $v0, 0xA($s0)
    sh $v0, 0xC($s0)
    li $v0, 0xFF
    sh $v0, 0x10($s0)
    li $v0, 0x80
    sh $zero, 0x0($s0)
    sh $zero, 0x2($s0)
    sh $zero, 0xE($s0)
    sb $zero, 0x13($s0)
    sb $zero, 0x12($s0)
    sb $v0, 0x14($s0)
    jal TaskSetStep
     sw $s1, 0x4($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80027B70 MiddlePictureDraw
# WHAT IT DOES: Draws the picture in the middle of the screen.
# HOW: Hands its record to the drawing.
# Entry: the task. Exit: nothing.
.section .text.MiddlePictureDraw, "ax", @progbits
.globl MiddlePictureDraw
MiddlePictureDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a3, $a0, $zero
    li $a0, 0xC
    lui $a2, %hi(SheetSpriteDrawScaledFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawScaledFaded)
    jal DrawAdd
     li $a1, 0x7
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80027B9C MiddlePictureEnd
# WHAT IT DOES: Gives the picture in the middle back when its task ends.
# HOW: Frees the sheet.
# Entry: the task. Exit: nothing.
.section .text.MiddlePictureEnd, "ax", @progbits
.globl MiddlePictureEnd
MiddlePictureEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80027BC8 ChoiceBoardSetLight
# WHAT IT DOES: Sets the light on a player's board to that of the player's window.
# HOW: Dim for 1; for 0 bright with a shaded side; bright all over for any other.
# Entry: the board's task, the player. Exit: nothing.
.section .text.ChoiceBoardSetLight, "ax", @progbits
.globl ChoiceBoardSetLight
ChoiceBoardSetLight:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    sw $ra, 0x18($sp)
    jal SceneMemory
     addu $s0, $a1, $zero
    andi $s0, $s0, 0xFF
    addu $v0, $v0, $s0
    lbu $v1, 0x18C8($v0)
    li $v0, 0x1
    beq $v1, $v0, 1f
     li $v0, 0x50
    bne $v1, $zero, 1f
     li $v0, 0xFF
    sb $v0, 0x34($s1)
    sb $v0, 0x35($s1)
    sb $v0, 0x36($s1)
    j 2f
     li $v0, 0x80
1:
    sb $v0, 0x34($s1)
    sb $v0, 0x35($s1)
    sb $v0, 0x36($s1)
2:
    sb $v0, 0x38($s1)
    sb $v0, 0x39($s1)
    sb $v0, 0x3A($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80027C44 BoardFirstQuality
# WHAT IT DOES: Tells a board's first quality.
# HOW: Reads it from the table of three for each board.
# Entry: the board. Exit: 1 to 10.
.section .text.BoardFirstQuality, "ax", @progbits
.globl BoardFirstQuality
BoardFirstQuality:
    andi $a0, $a0, 0xFF
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    lui $at, %hi(board_qualities)
    addu $at, $at, $v0
    jr $ra
     lbu $v0, %lo(board_qualities)($at)

# @routine 80027C60 BoardSecondQuality
# WHAT IT DOES: Tells a board's second quality.
# HOW: Reads it from the table of three for each board.
# Entry: the board. Exit: 1 to 10.
.section .text.BoardSecondQuality, "ax", @progbits
.globl BoardSecondQuality
BoardSecondQuality:
    andi $a0, $a0, 0xFF
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    lui $at, %hi(D_8008DD8D)
    addu $at, $at, $v0
    jr $ra
     lbu $v0, %lo(D_8008DD8D)($at)

# @routine 80027C7C BoardThirdQuality
# WHAT IT DOES: Tells a board's third quality.
# HOW: Reads it from the table of three for each board.
# Entry: the board. Exit: 1 to 10.
.section .text.BoardThirdQuality, "ax", @progbits
.globl BoardThirdQuality
BoardThirdQuality:
    andi $a0, $a0, 0xFF
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    lui $at, %hi(D_8008DD8E)
    addu $at, $at, $v0
    jr $ra
     lbu $v0, %lo(D_8008DD8E)($at)
