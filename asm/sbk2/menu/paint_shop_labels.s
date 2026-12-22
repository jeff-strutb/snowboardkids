# The signs in the paint shop: the arrows, the kind and the level of the board
# on show, and the question at the end.

.set noreorder
.set noat
.set nomacro

# @routine 80031D40 PaintShopArrowsStart
# WHAT IT DOES: Makes the two arrows beside the board on show.
# HOW: Loads the sheet and places both.
# Entry: the task. Exit: nothing.
.section .text.PaintShopArrowsStart, "ax", @progbits
.globl PaintShopArrowsStart
PaintShopArrowsStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    ori $a2, $zero, 0x8A08
    sw $ra, 0x18($sp)
    jal LoadPacked
     sw $s0, 0x10($sp)
    lui $a0, %hi(PaintShopArrowsEnd)
    addiu $a0, $a0, %lo(PaintShopArrowsEnd)
    jal TaskSetEnd
     addu $s0, $v0, $zero
    addu $a0, $zero, $zero
    li $a3, -0x18
    li $a2, 0xFF
    addu $v1, $s1, $zero
    li $a1, -0x30
1:
    sh $a1, 0x0($v1)
    sh $a3, 0x2($v1)
    sh $a0, 0x8($v1)
    sw $s0, 0x4($v1)
    sh $a2, 0xA($v1)
    sb $zero, 0xD($v1)
    sb $zero, 0xC($v1)
    addiu $v1, $v1, 0x10
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x2
    bne $v0, $zero, 1b
     addiu $a1, $a1, 0x50
    lui $a0, %hi(PaintShopArrowsDraw)
    addiu $a0, $a0, %lo(PaintShopArrowsDraw)
    jal TaskSetStep
     sb $zero, 0x20($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80031DE4 PaintShopArrowsDraw
# WHAT IT DOES: Draws the arrows, which fade out and in while the kind or the level is chosen.
# HOW: They stand in the line of what is chosen. They were meant to flash once it is taken, but the test asks for two states at once and is never true.
# Entry: the task. Exit: nothing.
.section .text.PaintShopArrowsDraw, "ax", @progbits
.globl PaintShopArrowsDraw
PaintShopArrowsDraw:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s1, $v0, $zero
    lbu $v0, 0x79B($s1)
    sltiu $v0, $v0, 0xF
    beq $v0, $zero, 8f
     li $s4, 0xFF
    li $s3, 0x8
    addu $s0, $s2, $zero
1:
    lbu $v0, 0x79B($s1)
    xori $v1, $v0, 0x2
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x5
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beql $v1, $zero, 3f
     sb $zero, 0x20($s2)
    lbu $v0, 0x20($s2)
    sltiu $v0, $v0, 0x10
    beq $v0, $zero, 2f
     nop
    lhu $v0, 0xA($s0)
    addiu $v0, $v0, -0x8
    j 4f
     sh $v0, 0xA($s0)
2:
    lhu $v0, 0xA($s0)
    addiu $v0, $v0, 0x8
    j 4f
     sh $v0, 0xA($s0)
3:
    sh $s4, 0xA($s0)
    lbu $v0, 0x79B($s1)
    xori $v1, $v0, 0x4
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x7
    sltiu $v0, $v0, 0x1
    and $v1, $v1, $v0
    beq $v1, $zero, 4f
     nop
    lhu $v0, 0x77C($s1)
    andi $v0, $v0, 0x1
    beql $v0, $zero, 4f
     sb $zero, 0xD($s0)
    sb $s4, 0xD($s0)
4:
    lbu $v0, 0x79B($s1)
    sltiu $v0, $v0, 0x5
    bne $v0, $zero, 5f
     li $v0, -0x18
    j 6f
     sh $s3, 0x2($s0)
5:
    sh $v0, 0x2($s0)
6:
    lbu $v1, 0x79B($s1)
    li $v0, 0x3
    bne $v1, $v0, 7f
     li $a0, 0x8
    lb $v0, 0x79D($s1)
    bltzl $v0, 7f
     sh $s3, 0x2($s0)
    li $a0, 0x8
7:
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s0, $s0, 0x10
    addiu $v0, $s2, 0x20
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     nop
    lbu $a0, 0x79B($s1)
    xori $v1, $a0, 0x4
    sltu $v1, $zero, $v1
    xori $v0, $a0, 0x7
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    beq $v1, $zero, 8f
     li $v0, 0x3
    beq $a0, $v0, 8f
     nop
    lbu $v0, 0x20($s2)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x1F
    sb $v0, 0x20($s2)
8:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80031F68 PaintShopArrowsEnd
# WHAT IT DOES: Gives back the file the arrows used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.PaintShopArrowsEnd, "ax", @progbits
.globl PaintShopArrowsEnd
PaintShopArrowsEnd:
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

# @routine 80031F94 PaintShopKindStart
# WHAT IT DOES: Makes the name of the kind of board on show.
# HOW: Loads the sheet and places it in the upper line.
# Entry: the task. Exit: nothing.
.section .text.PaintShopKindStart, "ax", @progbits
.globl PaintShopKindStart
PaintShopKindStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    jal LoadPacked
     ori $a2, $zero, 0x8A08
    lui $a0, %hi(PaintShopKindEnd)
    addiu $a0, $a0, %lo(PaintShopKindEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a0, %hi(PaintShopKindDraw)
    addiu $a0, $a0, %lo(PaintShopKindDraw)
    li $v0, -0x1C
    sh $v0, 0x0($s0)
    li $v0, -0x18
    sh $v0, 0x2($s0)
    li $v0, 0x1D
    sh $v0, 0x8($s0)
    li $v0, 0xFF
    sh $v0, 0xA($s0)
    sb $zero, 0xC($s0)
    sb $zero, 0xD($s0)
    jal TaskSetStep
     sw $s1, 0x4($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80032020 PaintShopKindDraw
# WHAT IT DOES: Draws the kind of the board on show, unless the boards slide.
# HOW: Once the kind is taken it flashes in every other frame.
# Entry: the task. Exit: nothing.
.section .text.PaintShopKindDraw, "ax", @progbits
.globl PaintShopKindDraw
PaintShopKindDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a0, $v0, $zero
    lbu $v1, 0x79B($a0)
    sltiu $v0, $v1, 0xF
    beq $v0, $zero, 4f
     li $v0, 0x3
    beq $v1, $v0, 4f
     nop
    lbu $v0, 0x7A1($a0)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    addiu $v0, $v0, 0x1D
    sh $v0, 0x8($s0)
    lbu $v1, 0x79B($a0)
    li $v0, 0x4
    bnel $v1, $v0, 3f
     li $a0, 0x8
    lhu $v0, 0x77C($a0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1f
     li $v0, 0xFF
    j 2f
     sb $v0, 0xD($s0)
1:
    sb $zero, 0xD($s0)
2:
    li $a0, 0x8
3:
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s0, $zero
4:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800320B8 PaintShopKindEnd
# WHAT IT DOES: Gives back the file the kind used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.PaintShopKindEnd, "ax", @progbits
.globl PaintShopKindEnd
PaintShopKindEnd:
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

# @routine 800320E4 PaintShopLevelStart
# WHAT IT DOES: Makes the level of the board on show.
# HOW: Loads the sheet and places it in the lower line.
# Entry: the task. Exit: nothing.
.section .text.PaintShopLevelStart, "ax", @progbits
.globl PaintShopLevelStart
PaintShopLevelStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    jal LoadPacked
     ori $a2, $zero, 0x8A08
    lui $a0, %hi(PaintShopLevelEnd)
    addiu $a0, $a0, %lo(PaintShopLevelEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a0, %hi(PaintShopLevelDraw)
    addiu $a0, $a0, %lo(PaintShopLevelDraw)
    li $v0, -0x8
    sh $v0, 0x0($s0)
    li $v0, 0x8
    sh $v0, 0x2($s0)
    li $v0, 0x24
    sh $v0, 0x8($s0)
    li $v0, 0xFF
    sh $v0, 0xA($s0)
    sb $zero, 0xC($s0)
    sb $zero, 0xD($s0)
    jal TaskSetStep
     sw $s1, 0x4($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80032170 PaintShopLevelDraw
# WHAT IT DOES: Draws the level of the board on show, once the kind is chosen and unless the level changes.
# HOW: Once the level is taken it flashes in every other frame.
# Entry: the task. Exit: nothing.
.section .text.PaintShopLevelDraw, "ax", @progbits
.globl PaintShopLevelDraw
PaintShopLevelDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a1, $v0, $zero
    lbu $a0, 0x79B($a1)
    sltiu $v0, $a0, 0xF
    beq $v0, $zero, 4f
     sltiu $v1, $a0, 0x5
    xori $v1, $v1, 0x1
    xori $v0, $a0, 0x6
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    beq $v1, $zero, 4f
     nop
    lbu $v0, 0x7A2($a1)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    addiu $v0, $v0, 0x24
    sh $v0, 0x8($s0)
    lbu $v1, 0x79B($a1)
    li $v0, 0x7
    bnel $v1, $v0, 3f
     li $a0, 0x8
    lhu $v0, 0x77C($a1)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1f
     li $v0, 0xFF
    j 2f
     sb $v0, 0xD($s0)
1:
    sb $zero, 0xD($s0)
2:
    li $a0, 0x8
3:
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s0, $zero
4:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80032218 PaintShopLevelEnd
# WHAT IT DOES: Gives back the file the level used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.PaintShopLevelEnd, "ax", @progbits
.globl PaintShopLevelEnd
PaintShopLevelEnd:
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

# @routine 80032244 PaintShopQuestionStart
# WHAT IT DOES: Makes the sign that asks whether to buy the design.
# HOW: Loads its sheet and places it.
# Entry: the task. Exit: nothing.
.section .text.PaintShopQuestionStart, "ax", @progbits
.globl PaintShopQuestionStart
PaintShopQuestionStart:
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
    lui $a0, %hi(PaintShopQuestionEnd)
    addiu $a0, $a0, %lo(PaintShopQuestionEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a0, %hi(PaintShopQuestionDraw)
    addiu $a0, $a0, %lo(PaintShopQuestionDraw)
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

# @routine 800322BC PaintShopQuestionDraw
# WHAT IT DOES: Draws the sign that asks whether to buy the design, while the shop asks.
# HOW: Looks at the shop's state.
# Entry: the task. Exit: nothing.
.section .text.PaintShopQuestionDraw, "ax", @progbits
.globl PaintShopQuestionDraw
PaintShopQuestionDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x79B($v0)
    li $v0, 0x19
    bne $v1, $v0, 1f
     li $a0, 0x8
    li $a1, 0x7
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80032304 PaintShopQuestionEnd
# WHAT IT DOES: Gives back the file the sign used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.PaintShopQuestionEnd, "ax", @progbits
.globl PaintShopQuestionEnd
PaintShopQuestionEnd:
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
