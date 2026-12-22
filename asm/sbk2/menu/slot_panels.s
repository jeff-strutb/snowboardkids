# The other things on the screen where a saved game is picked: the boards with
# the money, the sliding arrows, the question window and its pointer.

.set noreorder
.set noat
.set nomacro

# @routine 8003466C SlotMoneyInit
# WHAT IT DOES: Starts the four slots' money: a coin and an amount each.
# HOW: Loads the coin's pictures, drawn at a third of their size, and sets up both parts of each slot.
# Entry: the coins and amounts. Exit: nothing.
.section .text.SlotMoneyInit, "ax", @progbits
.globl SlotMoneyInit
SlotMoneyInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6670
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6950
    li $a2, 0x388
    sw $ra, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    lui $a0, %hi(SlotMoneyEnd)
    addiu $a0, $a0, %lo(SlotMoneyEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    addu $a1, $zero, $zero
    li $t4, 0x18
    li $t3, 0xC
    li $t0, 0xFF
    li $t2, 0x5C
    li $t1, 0x10
    li $a3, 0x555
    addu $v1, $s0, $zero
    li $a2, 0x80
    addu $a0, $v1, $zero
1:
    addu $v0, $s0, $a2
    sh $t4, 0x50($a0)
    sh $t3, 0x52($a0)
    sh $zero, 0x54($a0)
    sh $t0, 0x56($a0)
    sw $v0, 0x58($a0)
    sh $t2, 0x0($v1)
    sh $t1, 0x2($v1)
    sw $s1, 0x4($v1)
    sh $zero, 0x8($v1)
    sh $a3, 0xA($v1)
    sh $a3, 0xC($v1)
    sh $zero, 0xE($v1)
    sh $t0, 0x10($v1)
    sb $zero, 0x13($v1)
    sb $zero, 0x12($v1)
    addiu $v1, $v1, 0x14
    addiu $a2, $a2, 0xA
    addu $v0, $s0, $a1
    addiu $a1, $a1, 0x1
    sb $zero, 0xA8($v0)
    slti $v0, $a1, 0x4
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0xC
    lui $a0, %hi(SlotMoneyDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SlotMoneyDraw)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80034750 SlotMoneyDraw
# WHAT IT DOES: Draws the money of every slot in use.
# HOW: The picked slot's coin turns, a picture every second frame; a chosen slot flashes. The other
#      slots are dim, all but the last. The picked slot's amount is left out in state 24.
# Entry: the coins and amounts. Exit: nothing.
.section .text.SlotMoneyDraw, "ax", @progbits
.globl SlotMoneyDraw
SlotMoneyDraw:
    addiu $sp, $sp, -0x48
    sw $s6, 0x38($sp)
    addu $s6, $a0, $zero
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s3, $zero, $zero
    li $s7, 0xFF
    addu $s0, $s6, $zero
    li $s5, 0x9
    li $v1, 0x50
    addu $s2, $v0, $zero
    li $fp, 0x80
    addu $s4, $s6, $zero
    addu $s1, $s6, $zero
    sw $v1, 0x14($sp)
    sw $s2, 0x1C($sp)
1:
    addu $v0, $s2, $s3
    lbu $v0, 0xACE($v0)
    beql $v0, $zero, 10f
     addiu $s0, $s0, 0x14
    lhu $v0, 0xAC6($s2)
    sltiu $v0, $v0, 0x32
    bne $v0, $zero, 2f
     li $v1, 0x1D
    sh $v1, 0x50($s1)
    li $v1, 0x60
    sh $v1, 0x56($s1)
    sh $zero, 0x8($s0)
    j 7f
     sh $v1, 0x10($s0)
2:
    lbu $v0, 0xAC8($s2)
    bne $s3, $v0, 4f
     slti $v0, $s3, 0x3
    li $v1, 0x18
    sh $v1, 0x50($s1)
    sh $s7, 0x56($s1)
    sh $s7, 0x10($s0)
    lhu $v0, 0xAC6($s2)
    sltiu $v0, $v0, 0x2
    beq $v0, $zero, 3f
     li $v1, 0x2
    lbu $v0, 0xA8($s4)
    addiu $v0, $v0, 0x1
    sb $v0, 0xA8($s4)
    andi $v0, $v0, 0xFF
    bne $v0, $v1, 7f
     nop
    sb $zero, 0xA8($s4)
    lhu $v0, 0x8($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x8($s0)
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0x6
    beql $v0, $zero, 7f
     sh $zero, 0x8($s0)
    j 7f
     nop
3:
    sh $zero, 0x8($s0)
    sb $zero, 0x13($s0)
    sh $zero, 0x54($s1)
    lhu $v0, 0xAC6($s2)
    bne $v0, $v1, 7f
     nop
    lhu $v0, 0xAC4($s2)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 7f
     nop
    sb $s7, 0x13($s0)
    j 7f
     sh $s7, 0x54($s1)
4:
    beq $v0, $zero, 5f
     li $v1, 0x1D
    sh $v1, 0x50($s1)
    li $v1, 0x60
    sh $v1, 0x56($s1)
    sh $zero, 0x8($s0)
    j 6f
     sh $v1, 0x10($s0)
5:
    li $v0, 0x17
    sh $v0, 0x50($s1)
    sh $s7, 0x56($s1)
    sh $zero, 0x8($s0)
    sh $s7, 0x10($s0)
6:
    sb $zero, 0xA8($s4)
7:
    lw $v1, 0x1C($sp)
    lw $a2, 0x944($v1)
    lui $a1, %hi(D_8009E48C)
    addiu $a1, $a1, %lo(D_8009E48C)
    jal sprintf
     addu $a0, $s6, $fp
    lhu $v0, 0xAC6($s2)
    li $v1, 0x18
    bne $v0, $v1, 8f
     andi $a0, $s5, 0xFFFF
    lbu $v0, 0xAC8($s2)
    beq $v0, $s3, 9f
     addu $a1, $zero, $zero
8:
    lw $v1, 0x14($sp)
    li $a1, 0x7
    lui $a2, %hi(SmallLettersDrawDark)
    addiu $a2, $a2, %lo(SmallLettersDrawDark)
    jal DrawAdd
     addu $a3, $s6, $v1
    andi $a0, $s5, 0xFFFF
    addu $a1, $zero, $zero
9:
    lui $a2, %hi(SheetSpriteDrawScaledLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawScaledLit)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s0, $s0, 0x14
10:
    addiu $s5, $s5, 0x1
    lw $v1, 0x14($sp)
    addiu $fp, $fp, 0xA
    addiu $s4, $s4, 0x1
    addiu $s1, $s1, 0xC
    addiu $v1, $v1, 0xC
    sw $v1, 0x14($sp)
    lw $v1, 0x1C($sp)
    addiu $s3, $s3, 0x1
    slti $v0, $s3, 0x4
    addiu $v1, $v1, 0x5C
    bne $v0, $zero, 1b
     sw $v1, 0x1C($sp)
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

# @routine 8003498C SlotMoneyEnd
# WHAT IT DOES: Ends the money.
# HOW: Gives the coin's pictures back.
# Entry: the coins and amounts. Exit: nothing.
.section .text.SlotMoneyEnd, "ax", @progbits
.globl SlotMoneyEnd
SlotMoneyEnd:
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

# @routine 800349B8 SlotWaitPictureInit
# WHAT IT DOES: Starts the picture that is up while the screen waits.
# HOW: Loads it and puts it near the middle.
# Entry: the picture. Exit: nothing.
.section .text.SlotWaitPictureInit, "ax", @progbits
.globl SlotWaitPictureInit
SlotWaitPictureInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x5E30
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5280
    li $a2, 0x1B48
    sw $ra, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    lui $a0, %hi(SlotWaitPictureEnd)
    addiu $a0, $a0, %lo(SlotWaitPictureEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a0, %hi(SlotWaitPictureDraw)
    addiu $a0, $a0, %lo(SlotWaitPictureDraw)
    li $v0, -0x2C
    sh $v0, 0x0($s0)
    li $v0, -0x14
    sh $v0, 0x2($s0)
    li $v0, 0xD
    sh $v0, 0x8($s0)
    jal TaskSetStep
     sw $s1, 0x4($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80034A30 SlotWaitPictureDraw
# WHAT IT DOES: Draws the picture in the states that wait.
# HOW: Those are 3, 60 and 23.
# Entry: the picture. Exit: nothing.
.section .text.SlotWaitPictureDraw, "ax", @progbits
.globl SlotWaitPictureDraw
SlotWaitPictureDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lhu $a0, 0xAC6($v0)
    xori $v1, $a0, 0x3
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0x3C
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bnel $v1, $zero, 1f
     li $a0, 0x8
    li $v0, 0x17
    bne $a0, $v0, 2f
     li $a0, 0x8
1:
    li $a1, 0x7
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80034A94 SlotWaitPictureEnd
# WHAT IT DOES: Ends the picture.
# HOW: Gives it back.
# Entry: the picture. Exit: nothing.
.section .text.SlotWaitPictureEnd, "ax", @progbits
.globl SlotWaitPictureEnd
SlotWaitPictureEnd:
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

# @routine 80034AC0 SlotSparksInit
# WHAT IT DOES: Starts the four sparks at one side of the slot that slides in.
# HOW: Their places go by the slide and by the slot, with a small offset each.
# Entry: the sparks, with their side set. Exit: nothing.
.section .text.SlotSparksInit, "ax", @progbits
.globl SlotSparksInit
SlotSparksInit:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lui $a0, 0x45                        # 0x00450000
    addiu $a0, $a0, 0x47D0
    addu $s0, $v0, $zero
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x71D0
    jal LoadPacked
     ori $a2, $zero, 0x9488
    lui $a0, %hi(SlotSparksEnd)
    addiu $a0, $a0, %lo(SlotSparksEnd)
    jal TaskSetEnd
     addu $s2, $v0, $zero
    sb $zero, 0x49($s1)
    lhu $v0, 0xABC($s0)
    lbu $v1, 0xAC8($s0)
    addiu $a0, $v0, -0x6
    addu $t0, $a0, $zero
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    lbu $v1, 0x48($s1)
    sll $v0, $v0, 3
    bne $v1, $zero, 1f
     addiu $t1, $v0, -0x3C
    sll $v0, $a0, 16
    sra $v0, $v0, 16
    subu $t0, $zero, $v0
1:
    addu $a1, $zero, $zero
    li $t2, 0x12
    lui $a3, %hi(slot_arrows_y)
    addiu $a3, $a3, %lo(slot_arrows_y)
    addu $a0, $s1, $zero
    lui $a2, %hi(slot_arrows_x)
    addiu $a2, $a2, %lo(slot_arrows_x)
2:
    lhu $v0, 0x0($a2)
    addu $v0, $t0, $v0
    sh $v0, 0x0($a0)
    lhu $v0, 0x0($a3)
    addu $v1, $a1, $zero
    addu $v0, $t1, $v0
    bgez $a1, 3f
     sh $v0, 0x2($a0)
    addiu $v1, $a1, 0x7
3:
    addiu $a3, $a3, 0x2
    sra $v0, $v1, 3
    sll $v0, $v0, 3
    subu $v0, $a1, $v0
    addiu $v0, $v0, 0x10
    sh $v0, 0x8($a0)
    sb $t2, 0xA($a0)
    sw $s2, 0x4($a0)
    addiu $a0, $a0, 0xC
    addiu $a1, $a1, 0x1
    slti $v0, $a1, 0x4
    bne $v0, $zero, 2b
     addiu $a2, $a2, 0x2
    lui $a0, %hi(SlotSparksDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SlotSparksDraw)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80034BD8 SlotSparksDraw
# WHAT IT DOES: Moves the sparks along with the slide and draws them.
# HOW: Each goes through eight pictures, one every second frame. When the slide is over they end.
# Entry: the sparks. Exit: nothing.
.section .text.SlotSparksDraw, "ax", @progbits
.globl SlotSparksDraw
SlotSparksDraw:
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
    lh $a0, 0xABC($v0)
    beq $a0, $zero, 4f
     addu $v1, $a0, $zero
    lbu $v0, 0x48($s2)
    bne $v0, $zero, 1f
     addu $s3, $v1, $zero
    subu $s3, $zero, $a0
1:
    li $s5, 0x10
    addu $s0, $s2, $zero
    lbu $v0, 0x49($s2)
    lui $s1, %hi(slot_arrows_x)
    addiu $s1, $s1, %lo(slot_arrows_x)
    addiu $s4, $s0, 0x30
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x1
    sb $v0, 0x49($s2)
2:
    lhu $v0, 0x0($s1)
    addu $v0, $s3, $v0
    sh $v0, 0x0($s0)
    lbu $v0, 0x49($s2)
    bne $v0, $zero, 3f
     li $a0, 0x8
    lhu $v0, 0x8($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x8($s0)
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0x18
    beql $v0, $zero, 3f
     sh $s5, 0x8($s0)
    li $a0, 0x8
3:
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s0, $s0, 0xC
    slt $v0, $s0, $s4
    bne $v0, $zero, 2b
     addiu $s1, $s1, 0x2
    j 5f
     nop
4:
    jal TaskEnd
     nop
5:
    lw $ra, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80034CD0 SlotSparksEnd
# WHAT IT DOES: Ends the sparks.
# HOW: Gives their pictures back.
# Entry: the sparks. Exit: nothing.
.section .text.SlotSparksEnd, "ax", @progbits
.globl SlotSparksEnd
SlotSparksEnd:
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

# @routine 80034CFC SlotQuestionInit
# WHAT IT DOES: Starts the window for questions and failures.
# HOW: Loads the window's paper and the letters.
# Entry: the window. Exit: nothing.
.section .text.SlotQuestionInit, "ax", @progbits
.globl SlotQuestionInit
SlotQuestionInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    jal CourseThingsLoadFirstSmall
     nop
    li $a0, 0x1
    jal LettersLoad
     sw $v0, 0x0($s0)
    lui $a0, %hi(SlotQuestionEnd)
    addiu $a0, $a0, %lo(SlotQuestionEnd)
    jal TaskSetEnd
     sw $v0, 0x4($s0)
    lui $a0, %hi(SlotQuestionDraw)
    addiu $a0, $a0, %lo(SlotQuestionDraw)
    sh $zero, 0x8($s0)
    jal TaskSetStep
     sh $zero, 0xA($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80034D58 SlotQuestionDraw
# WHAT IT DOES: Draws the window and what it says from state 50 on.
# HOW: The window opens from the middle with the scene's rows and columns. Questions 0 to 7 have a
#      heading and two or three answers, question 10 two answers without one, and the numbers between
#      say what went wrong. The answer pointed at is bright and flashes in state 52.
# Entry: the window. Exit: nothing.
.section .text.SlotQuestionDraw, "ax", @progbits
.globl SlotQuestionDraw
SlotQuestionDraw:
    addiu $sp, $sp, -0x58
    sw $s4, 0x40($sp)
    addu $s4, $a0, $zero
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    addu $s1, $v0, $zero
    lhu $v0, 0xAC6($s1)
    sltiu $v0, $v0, 0x32
    bne $v0, $zero, 11f
     li $v0, 0xA
    lbu $v1, 0xAD5($s1)
    bne $v1, $v0, 1f
     nop
    lbu $v1, 0xAD4($s1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    j 2f
     sll $v0, $v0, 3
1:
    lbu $v0, 0xAD4($s1)
    sll $v0, $v0, 4
2:
    subu $v0, $zero, $v0
    sh $v0, 0x8($s4)
    lbu $a2, 0xAD4($s1)
    lh $a1, 0x8($s4)
    sll $a2, $a2, 3
    subu $a2, $zero, $a2
    sh $a2, 0xA($s4)
    lbu $a3, 0xAD3($s1)
    lbu $v1, 0xAD4($s1)
    li $v0, 0x60
    li $s0, 0x8
    sw $v0, 0x18($sp)
    li $v0, 0xB0
    sw $zero, 0x14($sp)
    sw $v0, 0x1C($sp)
    sw $s0, 0x20($sp)
    sw $zero, 0x24($sp)
    sw $v1, 0x10($sp)
    jal WindowFrameDraw
     lw $a0, 0x0($s4)
    lhu $v0, 0xAC6($s1)
    addiu $v0, $v0, -0x33
    sltiu $v0, $v0, 0x4
    beq $v0, $zero, 11f
     nop
    lbu $a1, 0xAD5($s1)
    sltiu $v0, $a1, 0x8
    beq $v0, $zero, 6f
     li $v0, 0xFF
    sw $v0, 0x10($sp)
    sw $v0, 0x14($sp)
    li $v0, 0x5
    sw $v0, 0x18($sp)
    li $v0, 0x7
    sw $s0, 0x1C($sp)
    sw $v0, 0x20($sp)
    lw $a0, 0x4($s4)
    lui $a1, %hi(slot_window_title)
    addiu $a1, $a1, %lo(slot_window_title)
    li $a2, -0x24
    jal LettersWrite
     li $a3, -0x30
    lbu $v0, 0xAD5($s1)
    xori $v0, $v0, 0x2
    sltu $v0, $zero, $v0
    subu $v0, $zero, $v0
    andi $v0, $v0, 0x3
    ori $s3, $v0, 0x2
    beq $s3, $zero, 11f
     addu $s0, $zero, $zero
    li $fp, 0x34
    lui $s7, %hi(slot_window_texts)
    addiu $s7, $s7, %lo(slot_window_texts)
    li $s6, 0xFF
    li $s5, 0x8
    lui $s2, 0xFFF0                      # 0xFFF00000
3:
    lbu $v0, 0xAD6($s1)
    bne $v0, $s0, 4f
     li $a1, 0x5
    lhu $v0, 0xAC6($s1)
    bne $v0, $fp, 5f
     li $a0, 0xFF
    lhu $v0, 0xAC4($s1)
    andi $v0, $v0, 0x1
    subu $v0, $zero, $v0
    andi $v0, $v0, 0xFF
    j 5f
     ori $a1, $v0, 0x5
4:
    li $a0, 0x60
5:
    lbu $v1, 0xAD5($s1)
    li $v0, 0x7
    sw $a0, 0x10($sp)
    sw $s6, 0x14($sp)
    sw $a1, 0x18($sp)
    sw $s5, 0x1C($sp)
    sw $v0, 0x20($sp)
    lw $a0, 0x4($s4)
    li $a2, -0x40
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    addu $v0, $v0, $s0
    sll $v0, $v0, 2
    addu $v0, $v0, $s7
    lw $a1, 0x0($v0)
    sra $a3, $s2, 16
    jal LettersWrite
     addiu $s0, $s0, 0x1
    lui $v0, 0x18                        # 0x00180000
    addu $s2, $s2, $v0
    slt $v0, $s0, $s3
    beq $v0, $zero, 11f
     nop
    j 3b
     nop
6:
    li $v0, 0xA
    bne $a1, $v0, 10f
     li $v0, 0xFF
    addu $s0, $zero, $zero
    li $fp, 0x34
    li $s7, 0xFF
    li $s6, 0x8
    li $s5, 0x7
    lui $s3, %hi(slot_window_answers)
    addiu $s3, $s3, %lo(slot_window_answers)
    lui $s2, 0xFFF0                      # 0xFFF00000
7:
    lbu $v0, 0xAD6($s1)
    bne $v0, $s0, 8f
     li $a1, 0x5
    lhu $v0, 0xAC6($s1)
    bne $v0, $fp, 9f
     li $a0, 0xFF
    lhu $v0, 0xAC4($s1)
    andi $v0, $v0, 0x1
    subu $v0, $zero, $v0
    andi $v0, $v0, 0xFF
    j 9f
     ori $a1, $v0, 0x5
8:
    li $a0, 0x60
9:
    sw $a0, 0x10($sp)
    sw $s7, 0x14($sp)
    sw $a1, 0x18($sp)
    sw $s6, 0x1C($sp)
    sw $s5, 0x20($sp)
    lw $a0, 0x4($s4)
    lw $a1, 0x0($s3)
    li $a2, -0x40
    sra $a3, $s2, 16
    addiu $s3, $s3, 0x4
    jal LettersWrite
     addiu $s0, $s0, 0x1
    lui $v0, 0x18                        # 0x00180000
    addu $s2, $s2, $v0
    slti $v0, $s0, 0x2
    beq $v0, $zero, 11f
     nop
    j 7b
     nop
10:
    lbu $v1, 0xACD($s1)
    sw $v0, 0x10($sp)
    sw $v0, 0x14($sp)
    li $v0, 0x5
    sw $v0, 0x18($sp)
    li $v0, 0x7
    sw $s0, 0x1C($sp)
    sw $v0, 0x20($sp)
    lw $a0, 0x4($s4)
    sll $v0, $a1, 2
    lui $a1, %hi(slot_window_texts)
    addu $a1, $a1, $v0
    lw $a1, %lo(slot_window_texts)($a1)
    li $a3, -0x20
    li $v0, -0x58
    li $a2, -0x60
    xori $v1, $v1, 0x62
    sltu $v1, $zero, $v1
    subu $v1, $zero, $v1
    and $v1, $v1, $v0
    jal LettersWrite
     or $a2, $v1, $a2
11:
    lw $ra, 0x54($sp)
    lw $fp, 0x50($sp)
    lw $s7, 0x4C($sp)
    lw $s6, 0x48($sp)
    lw $s5, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80035074 SlotQuestionEnd
# WHAT IT DOES: Ends the window.
# HOW: Gives the paper and the letters back.
# Entry: the window. Exit: nothing.
.section .text.SlotQuestionEnd, "ax", @progbits
.globl SlotQuestionEnd
SlotQuestionEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    lw $a0, 0x4($s0)
    jal BlockFree
     sw $v0, 0x0($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800350AC SlotPointerInit
# WHAT IT DOES: Starts the pointer beside the window's answers.
# HOW: Loads the screen's pictures and sets it up.
# Entry: the pointer. Exit: nothing.
.section .text.SlotPointerInit, "ax", @progbits
.globl SlotPointerInit
SlotPointerInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x6CF0
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x6200
    li $a2, 0x2278
    sw $ra, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    lui $a0, %hi(SlotPointerEnd)
    addiu $a0, $a0, %lo(SlotPointerEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a0, %hi(SlotPointerDraw)
    addiu $a0, $a0, %lo(SlotPointerDraw)
    li $v0, -0x52
    sh $v0, 0x0($s0)
    li $v0, -0x14
    sh $v0, 0x2($s0)
    li $v0, 0xA
    sh $v0, 0x8($s0)
    li $v0, 0xFF
    sb $zero, 0x10($s0)
    sb $zero, 0x11($s0)
    sw $s1, 0x4($s0)
    sh $v0, 0xA($s0)
    sb $zero, 0xD($s0)
    jal TaskSetStep
     sb $zero, 0xC($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003513C SlotPointerDraw
# WHAT IT DOES: Draws the pointer at the answer in states 51 and 52.
# HOW: In state 51 it changes its picture every fourth frame, in state 52 it flashes.
# Entry: the pointer. Exit: nothing.
.section .text.SlotPointerDraw, "ax", @progbits
.globl SlotPointerDraw
SlotPointerDraw:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $s1, $v0, $zero
    lhu $v0, 0xAC6($s1)
    addiu $v0, $v0, -0x33
    sltiu $v0, $v0, 0x2
    beq $v0, $zero, 3f
     li $v0, 0xA
    lbu $v1, 0xAD6($s1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addiu $v0, $v0, -0x14
    sh $v0, 0x2($s0)
    lhu $v1, 0xAC6($s1)
    li $v0, 0x34
    bnel $v1, $v0, 2f
     sb $zero, 0xD($s0)
    lhu $v0, 0xAC4($s1)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1f
     li $v0, 0xFF
    j 2f
     sb $v0, 0xD($s0)
1:
    sb $zero, 0xD($s0)
2:
    li $a0, 0x8
    li $a1, 0x1
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s0, $zero
    lhu $v1, 0xAC6($s1)
    li $v0, 0x33
    bne $v1, $v0, 3f
     li $v0, 0xA
    lbu $v0, 0x11($s0)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x3
    bne $v0, $zero, 4f
     sb $v0, 0x11($s0)
    lbu $v0, 0x10($s0)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x3
    sb $v0, 0x10($s0)
    sll $v0, $v0, 1
    lui $at, %hi(slot_hand_pictures)
    addu $at, $at, $v0
    lhu $v0, %lo(slot_hand_pictures)($at)
    j 4f
     sh $v0, 0x8($s0)
3:
    sb $zero, 0x11($s0)
    sb $zero, 0x10($s0)
    sh $v0, 0x8($s0)
4:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80035234 SlotPointerEnd
# WHAT IT DOES: Ends the pointer.
# HOW: Gives the pictures back.
# Entry: the pointer. Exit: nothing.
.section .text.SlotPointerEnd, "ax", @progbits
.globl SlotPointerEnd
SlotPointerEnd:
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
