# Small pictures that fall over a rider's view: they swing from side to side
# or drift, one new one every other frame.

.set noreorder
.set noat
.set nomacro

# @routine 8004E134 FallingPictureInit
# WHAT IT DOES: Starts one of the small pictures that fall.
# HOW: Draws lots for whether it swings or drifts, where it starts at the top, how fast it falls and which of five palettes it has.
# Entry: the picture, its view and size already set. Exit: nothing.
.section .text.FallingPictureInit, "ax", @progbits
.globl FallingPictureInit
FallingPictureInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal CourseThingsLoadLargeFile
     addu $s0, $a0, $zero
    jal RandomNext
     sw $v0, 0x4($s0)
    andi $v1, $v0, 0x1
    beq $v1, $zero, 1f
     li $v0, 0x1
    beq $v1, $v0, 4f
     nop
    j 8f
     nop
1:
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    addiu $v0, $v0, -0x80
    sll $v0, $v0, 4
    sh $v0, 0x12($s0)
    li $v0, -0x780
    jal RandomNext
     sh $v0, 0x14($s0)
    andi $v0, $v0, 0xF
    jal RandomNext
     sh $v0, 0x16($s0)
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 4
    jal RandomNext
     sh $v0, 0x1C($s0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 2f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0x7
    j 3f
     ori $v0, $v0, 0x40
2:
    jal RandomNext
     nop
    andi $v0, $v0, 0x7
    ori $v0, $v0, 0x20
3:
    lui $a0, %hi(FallingPictureSwing)
    addiu $a0, $a0, %lo(FallingPictureSwing)
    j 7f
     sh $v0, 0x1A($s0)
4:
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    addiu $v0, $v0, -0x80
    sll $v0, $v0, 4
    sh $v0, 0x12($s0)
    li $v0, -0x780
    jal RandomNext
     sh $v0, 0x14($s0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 5f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0x7
    j 6f
     addiu $v0, $v0, 0x3C
5:
    jal RandomNext
     nop
    andi $v0, $v0, 0x7
    addiu $v0, $v0, 0x22
6:
    jal RandomNext
     sh $v0, 0x1A($s0)
    andi $v0, $v0, 0x1
    addiu $v0, $v0, -0x1
    jal RandomNext
     sh $v0, 0x1C($s0)
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 3
    subu $v0, $zero, $v0
    andi $v0, $v0, 0xF
    jal RandomNext
     sh $v0, 0x18($s0)
    andi $v0, $v0, 0xF
    sh $v0, 0x1E($s0)
    lui $a0, %hi(FallingPictureDrift)
    addiu $a0, $a0, %lo(FallingPictureDrift)
7:
    jal TaskSetStep
     nop
8:
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    lui $v1, 0xCCCC                      # 0xCCCCCCCD
    ori $v1, $v1, 0xCCCD
    multu $v0, $v1
    lui $a0, %hi(FallingPictureEnd)
    addiu $a0, $a0, %lo(FallingPictureEnd)
    mfhi $a2
    srl $a1, $a2, 2
    sll $v1, $a1, 2
    addu $v1, $v1, $a1
    subu $v0, $v0, $v1
    addiu $v0, $v0, 0xC
    jal TaskSetEnd
     sb $v0, 0xA($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004E2D8 FallingPictureDrift
# WHAT IT DOES: Moves a small picture that drifts.
# HOW: It gets faster to one side, then slower until it stands, and goes to the other side for a time drawn by lots. Below the screen it ends.
# Entry: the picture. Exit: nothing.
.section .text.FallingPictureDrift, "ax", @progbits
.globl FallingPictureDrift
FallingPictureDrift:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lh $v0, 0x1C($s0)
    bltz $v0, 2f
     nop
    lh $v0, 0x1E($s0)
    beq $v0, $zero, 1f
     nop
    lhu $v1, 0x1E($s0)
    lhu $v0, 0x18($s0)
    addiu $v1, $v1, -0x1
    j 3f
     addiu $v0, $v0, 0x3
1:
    lhu $v0, 0x18($s0)
    addiu $v0, $v0, -0x3
    sh $v0, 0x18($s0)
    sll $v0, $v0, 16
    bne $v0, $zero, 6f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x10
    sh $v0, 0x1E($s0)
    j 5f
     li $v0, -0x1
2:
    lh $v0, 0x1E($s0)
    beq $v0, $zero, 4f
     nop
    lhu $v1, 0x1E($s0)
    lhu $v0, 0x18($s0)
    addiu $v1, $v1, -0x1
    addiu $v0, $v0, -0x3
3:
    sh $v0, 0x18($s0)
    j 6f
     sh $v1, 0x1E($s0)
4:
    lhu $v0, 0x18($s0)
    addiu $v0, $v0, 0x3
    sh $v0, 0x18($s0)
    sll $v0, $v0, 16
    bne $v0, $zero, 6f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x10
    sh $v0, 0x1E($s0)
    li $v0, 0x1
5:
    sh $v0, 0x1C($s0)
6:
    lhu $v1, 0x12($s0)
    lhu $a0, 0x18($s0)
    lhu $v0, 0x14($s0)
    lhu $a1, 0x1A($s0)
    addu $v1, $v1, $a0
    addu $v0, $v0, $a1
    sh $v0, 0x14($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x6E1
    bne $v0, $zero, 7f
     sh $v1, 0x12($s0)
    jal TaskEnd
     nop
7:
    lh $v0, 0xE($s0)
    beq $v0, $zero, 8f
     nop
    jal FallingPictureDrawHalf
     addu $a0, $s0, $zero
    j 9f
     nop
8:
    jal FallingPictureDrawFull
     addu $a0, $s0, $zero
9:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004E410 FallingPictureSwing
# WHAT IT DOES: Moves a small picture that swings.
# HOW: The sine of its turn moves it to the side; at each end of the swing the reach is drawn by lots again. Below the screen it ends.
# Entry: the picture. Exit: nothing.
.section .text.FallingPictureSwing, "ax", @progbits
.globl FallingPictureSwing
FallingPictureSwing:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $a0, 0x1C($s0)
    lhu $v0, 0x14($s0)
    lhu $v1, 0x1A($s0)
    addiu $a0, $a0, 0x20
    andi $a0, $a0, 0x1FFF
    addu $v0, $v0, $v1
    sh $v0, 0x14($s0)
    jal Sine
     sh $a0, 0x1C($s0)
    lh $v1, 0x16($s0)
    addiu $v1, $v1, 0x30
    mult $v0, $v1
    mflo $a0
    nop
    nop
    bltzl $a0, 1f
     addiu $a0, $a0, 0x1FFF
1:
    lhu $v0, 0x12($s0)
    lh $v1, 0x1C($s0)
    sra $a0, $a0, 13
    addu $v0, $v0, $a0
    sh $v0, 0x12($s0)
    sltiu $v0, $v1, 0x1
    xori $v1, $v1, 0x1000
    sltiu $v1, $v1, 0x1
    or $v0, $v0, $v1
    beq $v0, $zero, 2f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0xF
    sh $v0, 0x16($s0)
2:
    lh $v0, 0x14($s0)
    slti $v0, $v0, 0x6E1
    bne $v0, $zero, 3f
     nop
    jal TaskEnd
     nop
3:
    lh $v0, 0xE($s0)
    beq $v0, $zero, 4f
     nop
    jal FallingPictureDrawHalf
     addu $a0, $s0, $zero
    j 5f
     nop
4:
    jal FallingPictureDrawFull
     addu $a0, $s0, $zero
5:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004E4EC FallingPictureDrawFull
# WHAT IT DOES: Draws a small picture that falls, in full size.
# HOW: Four pictures follow each other; courses 3 and 8 have others.
# Entry: the picture. Exit: nothing.
.section .text.FallingPictureDrawFull, "ax", @progbits
.globl FallingPictureDrawFull
FallingPictureDrawFull:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lhu $v1, 0x10($s0)
    addiu $v1, $v1, 0x1
    andi $v1, $v1, 0x3
    sh $v1, 0x10($s0)
    lbu $a0, 0x5C($v0)
    li $v0, 0x3
    beq $a0, $v0, 1f
     li $v0, 0x8
    bne $a0, $v0, 2f
     addiu $v0, $v1, 0x17
1:
    addiu $v0, $v1, 0x26
2:
    sh $v0, 0x8($s0)
    lhu $v0, 0x12($s0)
    lhu $v1, 0x14($s0)
    lhu $a0, 0xC($s0)
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    addu $a3, $s0, $zero
    sll $v0, $v0, 16
    sra $v0, $v0, 20
    sll $v1, $v1, 16
    sra $v1, $v1, 20
    addiu $a0, $a0, 0x8
    andi $a0, $a0, 0xFFFF
    sh $v0, 0x0($s0)
    jal DrawAdd
     sh $v1, 0x2($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004E580 FallingPictureDrawHalf
# WHAT IT DOES: Draws a small picture that falls, in half size.
# HOW: As FallingPictureDrawFull, with half the way and the drawer for half size.
# Entry: the picture. Exit: nothing.
.section .text.FallingPictureDrawHalf, "ax", @progbits
.globl FallingPictureDrawHalf
FallingPictureDrawHalf:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lhu $v1, 0x10($s0)
    addiu $v1, $v1, 0x1
    andi $v1, $v1, 0x3
    sh $v1, 0x10($s0)
    lbu $a0, 0x5C($v0)
    li $v0, 0x3
    beq $a0, $v0, 1f
     li $v0, 0x8
    bne $a0, $v0, 2f
     addiu $v0, $v1, 0x17
1:
    addiu $v0, $v1, 0x26
2:
    sh $v0, 0x8($s0)
    lhu $v0, 0x12($s0)
    lhu $v1, 0x14($s0)
    lhu $a0, 0xC($s0)
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawHalfPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawHalfPalette)
    addu $a3, $s0, $zero
    sll $v0, $v0, 16
    sra $v0, $v0, 21
    sll $v1, $v1, 16
    sra $v1, $v1, 21
    addiu $a0, $a0, 0x8
    andi $a0, $a0, 0xFFFF
    sh $v0, 0x0($s0)
    jal DrawAdd
     sh $v1, 0x2($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004E614 FallingPictureEnd
# WHAT IT DOES: Ends one of the small pictures that fall.
# HOW: Gives its sheet back.
# Entry: the picture. Exit: nothing.
.section .text.FallingPictureEnd, "ax", @progbits
.globl FallingPictureEnd
FallingPictureEnd:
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

# @routine 8004E640 FallingPictureMakerRun
# WHAT IT DOES: Makes a new falling picture every other frame.
# HOW: Hands its view and size on.
# Entry: the maker. Exit: nothing.
.section .text.FallingPictureMakerRun, "ax", @progbits
.globl FallingPictureMakerRun
FallingPictureMakerRun:
    lui $v0, %hi(frame_counter)
    lhu $v0, %lo(frame_counter)($v0)
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(FallingPictureInit)
    addiu $a0, $a0, %lo(FallingPictureInit)
    li $a1, 0x2
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xE6
    addu $v1, $v0, $zero
    beq $v1, $zero, 1f
     nop
    lhu $v0, 0x0($s0)
    sh $v0, 0xC($v1)
    lhu $v0, 0x2($s0)
    sh $v0, 0xE($v1)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004E6A4 FallingPictureMakerMake
# WHAT IT DOES: Lets small pictures fall over a rider's view.
# HOW: Makes the task that makes them.
# Entry: the view, whether they are half size. Exit: nothing.
.section .text.FallingPictureMakerMake, "ax", @progbits
.globl FallingPictureMakerMake
FallingPictureMakerMake:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    lui $a0, %hi(FallingPictureMakerRun)
    addiu $a0, $a0, %lo(FallingPictureMakerRun)
    li $a1, 0x1
    addu $a2, $zero, $zero
    sw $ra, 0x18($sp)
    jal TaskStart
     li $a3, 0xE5
    beq $v0, $zero, 1f
     nop
    sh $s0, 0x0($v0)
    sh $s1, 0x2($v0)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
