# The list of designs in the paint shop: four at a time on the right, with the
# price of the one under the cursor.

.set noreorder
.set noat
.set nomacro

# @routine 8003253C PaintListStart
# WHAT IT DOES: Makes the list of designs, above the picture.
# HOW: Loads the sheet and sets up four designs and the line for the price.
# Entry: the task. Exit: nothing.
.section .text.PaintListStart, "ax", @progbits
.globl PaintListStart
PaintListStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lui $a0, 0x45                        # 0x00450000
    addiu $a0, $a0, 0x47D0
    addu $s1, $v0, $zero
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x71D0
    jal LoadPacked
     ori $a2, $zero, 0x9488
    addu $a3, $v0, $zero
    addu $a1, $zero, $zero
    li $t2, 0x60
    li $t1, -0x91
    li $a2, 0x400
    li $t0, 0xFF
    addu $a0, $s0, $zero
1:
    addu $v0, $s1, $a1
    sh $t2, 0x0($a0)
    sh $t1, 0x2($a0)
    lbu $v0, 0x784($v0)
    addu $v0, $s1, $v0
    lbu $v0, 0x788($v0)
    addu $v1, $s0, $a1
    addiu $a1, $a1, 0x1
    sh $a2, 0xA($a0)
    sh $a2, 0xC($a0)
    sh $zero, 0xE($a0)
    sh $t0, 0x10($a0)
    sb $zero, 0x13($a0)
    sb $zero, 0x12($a0)
    sb $zero, 0x14($a0)
    sw $a3, 0x4($a0)
    sh $v0, 0x8($a0)
    addiu $a0, $a0, 0x18
    slti $v0, $a1, 0x4
    bne $v0, $zero, 1b
     sb $zero, 0x84($v1)
    lui $a0, %hi(PaintListEnd)
    addiu $a0, $a0, %lo(PaintListEnd)
    li $v0, 0x58
    sh $v0, 0x78($s0)
    li $v0, -0x2A
    sh $v0, 0x7A($s0)
    addiu $v0, $s0, 0x88
    sh $zero, 0x7C($s0)
    jal TaskSetEnd
     sw $v0, 0x80($s0)
    lui $a0, %hi(PaintListDrop)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PaintListDrop)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80032628 PaintListDrop
# WHAT IT DOES: Lets the designs drop into their rows.
# HOW: 20 dots a frame, the last step as long as is left; then the shop is told by its timer.
# Entry: the task. Exit: the shop's timer, 1, at the end.
.section .text.PaintListDrop, "ax", @progbits
.globl PaintListDrop
PaintListDrop:
    addiu $sp, $sp, -0x30
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    addu $s4, $v0, $zero
    addu $s2, $zero, $zero
    lui $s1, %hi(paint_list_rows)
    addiu $s1, $s1, %lo(paint_list_rows)
    addiu $s3, $s0, 0x60
1:
    lh $a1, 0x2($s0)
    lh $a0, 0x0($s1)
    slt $v0, $a1, $a0
    beq $v0, $zero, 4f
     addu $v1, $a1, $zero
    subu $v0, $a0, $a1
    bgez $v0, 2f
     addu $a0, $v0, $zero
    subu $a0, $zero, $a0
2:
    sll $v0, $a0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x14
    bne $v0, $zero, 3f
     addu $v0, $v1, $a0
    addiu $v0, $v1, 0x14
3:
    sh $v0, 0x2($s0)
    addiu $s2, $s2, 0x1
4:
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawRow)
    addiu $a2, $a2, %lo(SheetSpriteDrawRow)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s0, $s0, 0x18
    slt $v0, $s0, $s3
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x2
    andi $v0, $s2, 0xFF
    bne $v0, $zero, 5f
     li $v0, 0x1
    lui $a0, %hi(PaintListChoose)
    addiu $a0, $a0, %lo(PaintListChoose)
    jal TaskSetStep
     sh $v0, 0x77C($s4)
5:
    lw $ra, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80032708 PaintListChoose
# WHAT IT DOES: Shows the list while the player chooses; the design under the cursor turns round.
# HOW: The turn is a width that shrinks and grows and a mirrored half. Then the shop's state says whether the list closes, scrolls, or a design is taken.
# Entry: the task. Exit: nothing.
.section .text.PaintListChoose, "ax", @progbits
.globl PaintListChoose
PaintListChoose:
    addiu $sp, $sp, -0x30
    sw $s4, 0x20($sp)
    addu $s4, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s6, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s3, $v0, $zero
    addu $s1, $zero, $zero
    lui $s6, %hi(paint_turn_speeds)
    addiu $s6, $s6, %lo(paint_turn_speeds)
    li $s5, 0x400
    addu $s0, $s4, $zero
    addu $s2, $s4, $zero
1:
    lbu $v0, 0x799($s3)
    bne $v0, $s1, 5f
     li $v0, 0x80
    li $v0, 0xFF
    sh $v0, 0x10($s0)
    lhu $v0, 0x77C($s3)
    sltiu $v0, $v0, 0x5
    bne $v0, $zero, 7f
     li $a0, 0x8
    lbu $a0, 0x84($s2)
    sltiu $v0, $a0, 0x1E
    beq $v0, $zero, 2f
     lui $v1, 0x6666                      # 0x66660000
    lui $v0, 0xCCCC                      # 0xCCCCCCCD
    ori $v0, $v0, 0xCCCD
    multu $a0, $v0
    mfhi $t0
    srl $v0, $t0, 2
    andi $v0, $v0, 0x1FE
    addu $v0, $v0, $s6
    lhu $v1, 0x0($v0)
    lhu $v0, 0xC($s0)
    j 3f
     addu $v0, $v0, $v1
2:
    ori $v1, $v1, 0x6667
    addiu $v0, $a0, -0x1E
    mult $v0, $v1
    sra $v0, $v0, 31
    mfhi $t0
    sra $v1, $t0, 2
    subu $v1, $v1, $v0
    li $v0, 0x2
    subu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $v0, $v0, $s6
    lhu $v1, 0x0($v0)
    lhu $v0, 0xC($s0)
    subu $v0, $v0, $v1
3:
    sh $v0, 0xC($s0)
    lbu $v0, 0x84($s2)
    addiu $v0, $v0, 0x1
    andi $v1, $v0, 0xFF
    sb $v0, 0x84($s2)
    li $v0, 0x3C
    bne $v1, $v0, 4f
     li $v0, 0x1E
    j 6f
     sb $zero, 0x84($s2)
4:
    bne $v1, $v0, 7f
     li $a0, 0x8
    lbu $v0, 0x14($s0)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x1
    j 7f
     sb $v0, 0x14($s0)
5:
    sh $v0, 0x10($s0)
    sb $zero, 0x84($s2)
    sb $zero, 0x14($s0)
6:
    sh $s5, 0xC($s0)
    li $a0, 0x8
7:
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawRow)
    addiu $a2, $a2, %lo(SheetSpriteDrawRow)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s0, $s0, 0x18
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x4
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0x1
    lbu $v1, 0x79B($s3)
    li $v0, 0x11
    bne $v1, $v0, 9f
     addiu $a0, $s4, 0x48
    addu $s1, $zero, $zero
    li $a1, 0x80
    li $a0, 0x400
    addu $v1, $s4, $zero
8:
    addu $v0, $s3, $s1
    sh $a1, 0x10($v1)
    sh $a0, 0xC($v1)
    sb $zero, 0x14($v1)
    lbu $v0, 0x784($v0)
    addu $v0, $s3, $v0
    lbu $v0, 0x788($v0)
    addiu $s1, $s1, 0x1
    sh $v0, 0x8($v1)
    slti $v0, $s1, 0x4
    bne $v0, $zero, 8b
     addiu $v1, $v1, 0x18
    li $v0, 0x1
    lui $a0, %hi(PaintListClose)
    addiu $a0, $a0, %lo(PaintListClose)
    j 12f
     sb $v0, 0x84($s4)
9:
    li $v0, 0x13
    bne $v1, $v0, 11f
     li $v1, 0x400
    li $s1, 0x3
    addu $v0, $a0, $zero
10:
    sh $v1, 0xC($v0)
    addiu $s1, $s1, -0x1
    bgez $s1, 10b
     addiu $v0, $v0, -0x18
    lui $a0, %hi(PaintListScrollStart)
    j 12f
     addiu $a0, $a0, %lo(PaintListScrollStart)
11:
    lbu $v0, 0x799($s3)
    addu $v0, $s3, $v0
    lbu $v0, 0x784($v0)
    addu $v0, $s3, $v0
    lbu $v0, 0x788($v0)
    sll $v0, $v0, 1
    lui $a2, %hi(paint_prices)
    addu $a2, $a2, $v0
    lhu $a2, %lo(paint_prices)($a2)
    lui $a1, %hi(D_8009E480)
    addiu $a1, $a1, %lo(D_8009E480)
    jal sprintf
     addiu $a0, $s4, 0x88
    li $a0, 0x8
    li $a1, 0x7
    lbu $v1, 0x799($s3)
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    addiu $a3, $s4, 0x78
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addiu $v0, $v0, -0x2A
    jal DrawAdd
     sh $v0, 0x7A($s4)
    lbu $v1, 0x79B($s3)
    li $v0, 0x14
    bne $v1, $v0, 13f
     nop
    lui $a0, %hi(PaintListTaken)
    addiu $a0, $a0, %lo(PaintListTaken)
12:
    jal TaskSetStep
     nop
13:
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

# @routine 800329A8 PaintListTaken
# WHAT IT DOES: Shows the list while the player buys the design under the cursor.
# HOW: It stands still and flashes at first; when the shop goes back to the list the choosing goes on.
# Entry: the task. Exit: nothing.
.section .text.PaintListTaken, "ax", @progbits
.globl PaintListTaken
PaintListTaken:
    addiu $sp, $sp, -0x38
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s7, 0x2C($sp)
    sw $s6, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s2, $v0, $zero
    addu $s1, $zero, $zero
    li $s7, 0x400
    li $s4, 0xFF
    li $s6, 0x14
    li $s5, 0x80
    addu $s0, $s3, $zero
1:
    addu $v0, $s3, $s1
    sh $s7, 0xC($s0)
    sb $zero, 0x84($v0)
    lbu $v0, 0x799($s2)
    bnel $v0, $s1, 2f
     sh $s5, 0x10($s0)
    sh $s4, 0x10($s0)
    sb $zero, 0x13($s0)
    lbu $v0, 0x79B($s2)
    bne $v0, $s6, 3f
     li $a0, 0x8
    lhu $v0, 0x77C($s2)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 4f
     addu $a1, $zero, $zero
    j 4f
     sb $s4, 0x13($s0)
2:
    li $a0, 0x8
3:
    addu $a1, $zero, $zero
4:
    lui $a2, %hi(SheetSpriteDrawRow)
    addiu $a2, $a2, %lo(SheetSpriteDrawRow)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x4
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x18
    lbu $v0, 0x799($s2)
    addu $v0, $s2, $v0
    lbu $v0, 0x784($v0)
    addu $v0, $s2, $v0
    lbu $v0, 0x788($v0)
    sll $v0, $v0, 1
    lui $a2, %hi(paint_prices)
    addu $a2, $a2, $v0
    lhu $a2, %lo(paint_prices)($a2)
    lui $a1, %hi(D_8009E480)
    addiu $a1, $a1, %lo(D_8009E480)
    jal sprintf
     addiu $a0, $s3, 0x88
    li $a0, 0x8
    li $a1, 0x7
    lbu $v1, 0x799($s2)
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    addiu $a3, $s3, 0x78
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addiu $v0, $v0, -0x2A
    jal DrawAdd
     sh $v0, 0x7A($s3)
    lbu $v0, 0x79B($s2)
    sltiu $v0, $v0, 0x14
    beq $v0, $zero, 5f
     nop
    lui $a0, %hi(PaintListChoose)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PaintListChoose)
5:
    lw $ra, 0x30($sp)
    lw $s7, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80032B0C PaintListScrollStart
# WHAT IT DOES: Sets the list up for a scroll by one row.
# HOW: The designs already are the new ones, a row above or below their places.
# Entry: the task. Exit: nothing.
.section .text.PaintListScrollStart, "ax", @progbits
.globl PaintListScrollStart
PaintListScrollStart:
    addiu $sp, $sp, -0x28
    sw $s4, 0x20($sp)
    addu $s4, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s3, $v0, $zero
    lbu $v1, 0x79C($s3)
    li $v0, 0x1
    bne $v1, $v0, 1f
     li $a0, -0x61
    li $a0, -0x11
1:
    addu $s1, $zero, $zero
    addu $s2, $a0, $zero
    addu $s0, $s4, $zero
2:
    addu $v0, $s3, $s1
    sh $s2, 0x2($s0)
    lbu $v0, 0x784($v0)
    li $a0, 0x8
    addiu $s2, $s2, 0x28
    addu $v1, $s4, $s1
    addiu $s1, $s1, 0x1
    addu $a1, $zero, $zero
    addu $v0, $s3, $v0
    lbu $v0, 0x788($v0)
    lui $a2, %hi(SheetSpriteDrawRow)
    addiu $a2, $a2, %lo(SheetSpriteDrawRow)
    addu $a3, $s0, $zero
    sh $v0, 0x8($s0)
    jal DrawAdd
     sb $zero, 0x84($v1)
    slti $v0, $s1, 0x4
    bne $v0, $zero, 2b
     addiu $s0, $s0, 0x18
    lui $a0, %hi(PaintListScroll)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PaintListScroll)
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80032BCC PaintListScroll
# WHAT IT DOES: Scrolls the list by one row.
# HOW: Four steps of 10 dots; then the player may choose again.
# Entry: the task. Exit: the shop's state at the end.
.section .text.PaintListScroll, "ax", @progbits
.globl PaintListScroll
PaintListScroll:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s3, $v0, $zero
    addu $s0, $zero, $zero
    li $s4, 0x1
    addu $s1, $s2, $zero
1:
    addu $v0, $s2, $s0
    lbu $v1, 0x84($v0)
    addiu $v1, $v1, 0x1
    sb $v1, 0x84($v0)
    lbu $v0, 0x79C($s3)
    bne $v0, $s4, 2f
     nop
    lhu $v0, 0x2($s1)
    j 3f
     addiu $v0, $v0, -0xA
2:
    lhu $v0, 0x2($s1)
    addiu $v0, $v0, 0xA
3:
    sh $v0, 0x2($s1)
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawRow)
    addiu $a2, $a2, %lo(SheetSpriteDrawRow)
    jal DrawAdd
     addu $a3, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x18
    lbu $v1, 0x84($s2)
    li $v0, 0x4
    bne $v1, $v0, 5f
     li $v0, 0x10
    sb $v0, 0x79B($s3)
    li $s0, 0x3
    addiu $v0, $s2, 0x3
4:
    sb $zero, 0x84($v0)
    addiu $s0, $s0, -0x1
    bgez $s0, 4b
     addiu $v0, $v0, -0x1
    lui $a0, %hi(PaintListChoose)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PaintListChoose)
5:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80032CB4 PaintListClose
# WHAT IT DOES: Closes the list: the designs go up and out of the picture, taking one another along.
# HOW: The lowest starts; when it has come up to the next one that moves too. The task ends when the first is outside.
# Entry: the task. Exit: the shop's timer, 1, at the end.
.section .text.PaintListClose, "ax", @progbits
.globl PaintListClose
PaintListClose:
    addiu $sp, $sp, -0x30
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $s4, $v0, $zero
    addu $s2, $zero, $zero
    li $s3, 0x4
    li $s5, 0x3
    addu $s1, $s0, $zero
1:
    lbu $v0, 0x84($s0)
    subu $v0, $s3, $v0
    slt $v0, $s2, $v0
    bne $v0, $zero, 2f
     li $a0, 0x8
    lhu $v0, 0x2($s1)
    addiu $v0, $v0, -0x14
    beq $s2, $zero, 2f
     sh $v0, 0x2($s1)
    lbu $a1, 0x84($s0)
    andi $a0, $a1, 0xFF
    subu $v0, $s3, $a0
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 3
    addu $v1, $s0, $v1
    subu $a0, $s5, $a0
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 3
    addu $v0, $s0, $v0
    lh $v1, 0x2($v1)
    lh $v0, 0x2($v0)
    bne $v1, $v0, 2f
     li $a0, 0x8
    addiu $v0, $a1, 0x1
    sb $v0, 0x84($s0)
2:
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawRow)
    addiu $a2, $a2, %lo(SheetSpriteDrawRow)
    jal DrawAdd
     addu $a3, $s1, $zero
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x18
    lh $v0, 0x2($s0)
    slti $v0, $v0, -0x88
    beq $v0, $zero, 3f
     li $v0, 0x1
    jal TaskEnd
     sh $v0, 0x77C($s4)
3:
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80032DBC PaintListEnd
# WHAT IT DOES: Gives back the file the list used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.PaintListEnd, "ax", @progbits
.globl PaintListEnd
PaintListEnd:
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

# @routine 80032DE8 PaintListLeaverStart
# WHAT IT DOES: Makes the design that leaves the list when it scrolls.
# HOW: Starts in the first or the last row, by the way the list goes.
# Entry: the task. Exit: nothing.
.section .text.PaintListLeaverStart, "ax", @progbits
.globl PaintListLeaverStart
PaintListLeaverStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lui $a0, 0x45                        # 0x00450000
    addiu $a0, $a0, 0x47D0
    addu $s0, $v0, $zero
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x71D0
    jal LoadPacked
     ori $a2, $zero, 0x9488
    li $v1, 0x60
    sh $v1, 0x0($s1)
    lbu $v1, 0x7A0($s0)
    addu $v1, $s0, $v1
    lbu $a0, 0x788($v1)
    li $v1, 0x400
    sh $v1, 0xA($s1)
    sh $v1, 0xC($s1)
    li $v1, 0x80
    sh $zero, 0xE($s1)
    sh $v1, 0x10($s1)
    sb $zero, 0x13($s1)
    sb $zero, 0x12($s1)
    sb $zero, 0x14($s1)
    sw $v0, 0x4($s1)
    sb $zero, 0x84($s1)
    sh $a0, 0x8($s1)
    lbu $v1, 0x79C($s0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     li $v0, 0x3F
    li $v0, -0x39
1:
    lui $a0, %hi(PaintListLeaverEnd)
    addiu $a0, $a0, %lo(PaintListLeaverEnd)
    jal TaskSetEnd
     sh $v0, 0x2($s1)
    lui $a0, %hi(PaintListLeaverShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PaintListLeaverShow)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80032EA4 PaintListLeaverShow
# WHAT IT DOES: Shows the leaving design for one frame where it was.
# HOW: So that it goes together with the list.
# Entry: the task. Exit: nothing.
.section .text.PaintListLeaverShow, "ax", @progbits
.globl PaintListLeaverShow
PaintListLeaverShow:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a3, $a0, $zero
    li $a0, 0x8
    lui $a2, %hi(SheetSpriteDrawRow)
    addiu $a2, $a2, %lo(SheetSpriteDrawRow)
    jal DrawAdd
     addu $a1, $zero, $zero
    lui $a0, %hi(PaintListLeaverMove)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PaintListLeaverMove)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80032EDC PaintListLeaverMove
# WHAT IT DOES: Moves the leaving design out.
# HOW: Four steps of 20 dots, twice as fast as the list; then the task ends.
# Entry: the task. Exit: nothing.
.section .text.PaintListLeaverMove, "ax", @progbits
.globl PaintListLeaverMove
PaintListLeaverMove:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x84($s0)
    addiu $v1, $v1, 0x1
    sb $v1, 0x84($s0)
    lbu $v1, 0x79C($v0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    lhu $v0, 0x2($s0)
    j 2f
     addiu $v0, $v0, -0x14
1:
    lhu $v0, 0x2($s0)
    addiu $v0, $v0, 0x14
2:
    sh $v0, 0x2($s0)
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawRow)
    addiu $a2, $a2, %lo(SheetSpriteDrawRow)
    jal DrawAdd
     addu $a3, $s0, $zero
    lbu $v1, 0x84($s0)
    li $v0, 0x4
    bne $v1, $v0, 3f
     nop
    jal TaskEnd
     nop
3:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80032F64 PaintListLeaverEnd
# WHAT IT DOES: Gives back the file the leaving design used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.PaintListLeaverEnd, "ax", @progbits
.globl PaintListLeaverEnd
PaintListLeaverEnd:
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
