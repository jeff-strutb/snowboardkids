# The banner with the points of one trick, which slides across the screen.

.set noreorder
.set noat
.set nomacro

# @routine 8004FA20 TrickBannerInit
# WHAT IT DOES: Starts the banner with the points of one trick.
# HOW: Loads its picture and the numbers and writes the points.
# Entry: the banner, its points already set. Exit: nothing.
.section .text.TrickBannerInit, "ax", @progbits
.globl TrickBannerInit
TrickBannerInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    jal CourseThingsLoadFourthSmall
     nop
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    sw $v0, 0x4($s0)
    li $v0, -0x20
    sh $v0, 0x2($s0)
    li $v0, 0x2
    jal LoadPacked
     sh $v0, 0x8($s0)
    lw $a2, 0x18($s0)
    addiu $a0, $s0, 0x10
    lui $a1, %hi(D_8009E924)
    addiu $a1, $a1, %lo(D_8009E924)
    jal sprintf
     sw $v0, 0xC($s0)
    lui $a0, %hi(TrickBannerEnd)
    addiu $a0, $a0, %lo(TrickBannerEnd)
    li $v0, 0x1E
    sh $zero, 0x20($s0)
    jal TaskSetEnd
     sh $v0, 0x1E($s0)
    lui $a0, %hi(TrickBannerSlideIn)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TrickBannerSlideIn)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004FAB4 TrickBannerDraw
# WHAT IT DOES: Draws the banner with the points of one trick.
# HOW: The picture goes right and the number left by four points for each letter, so the two stand in the middle together.
# Entry: the banner. Exit: nothing.
.section .text.TrickBannerDraw, "ax", @progbits
.globl TrickBannerDraw
TrickBannerDraw:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s0, 0x20($sp)
    lbu $v0, 0x10($s1)
    beq $v0, $zero, 2f
     addu $s0, $zero, $zero
    addiu $s0, $s0, 0x1
1:
    addu $v0, $s1, $s0
    lbu $v0, 0x10($v0)
    bnel $v0, $zero, 1b
     addiu $s0, $s0, 0x1
2:
    sll $s0, $s0, 2
    addiu $s0, $s0, 0x10
    li $a0, 0x8
    li $a1, 0x6
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    lhu $v0, 0x1C($s1)
    addu $a3, $s1, $zero
    lh $v1, 0x1C($s1)
    addiu $v0, $v0, -0x28
    addu $v0, $s0, $v0
    subu $s0, $v1, $s0
    jal DrawAdd
     sh $v0, 0x0($s1)
    addiu $a0, $s1, 0x10
    sll $s0, $s0, 16
    sra $a1, $s0, 16
    lh $a2, 0x2($s1)
    lw $v1, 0xC($s1)
    li $a3, 0xFF
    li $v0, 0x8
    sw $v0, 0x14($sp)
    li $v0, 0x6
    sw $v0, 0x18($sp)
    jal MarkTextDraw
     sw $v1, 0x10($sp)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8004FB64 TrickBannerSlideIn
# WHAT IT DOES: Slides the trick's banner in from the right.
# HOW: Its way is one less the sine of a turn that grows, so it slows down as it comes to the middle.
# Entry: the banner. Exit: nothing.
.section .text.TrickBannerSlideIn, "ax", @progbits
.globl TrickBannerSlideIn
TrickBannerSlideIn:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v0, 0x20($s0)
    addiu $v0, $v0, 0x80
    sll $a0, $v0, 16
    sra $a0, $a0, 16
    jal Sine
     sh $v0, 0x20($s0)
    lui $a0, 0x6666                      # 0x66666667
    ori $a0, $a0, 0x6667
    li $v1, 0x2000
    subu $v1, $v1, $v0
    mult $v1, $a0
    lh $a0, 0x20($s0)
    sra $v1, $v1, 31
    mfhi $a1
    sra $v0, $a1, 3
    subu $v0, $v0, $v1
    sh $v0, 0x1C($s0)
    li $v0, 0x800
    bne $a0, $v0, 1f
     nop
    lui $a0, %hi(TrickBannerStand)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TrickBannerStand)
1:
    jal TrickBannerDraw
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004FBE8 TrickBannerStand
# WHAT IT DOES: Keeps the trick's banner in the middle for a while.
# HOW: Counts the frames.
# Entry: the banner. Exit: nothing.
.section .text.TrickBannerStand, "ax", @progbits
.globl TrickBannerStand
TrickBannerStand:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v0, 0x1E($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x1E($s0)
    sll $v0, $v0, 16
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(TrickBannerSlideOut)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TrickBannerSlideOut)
1:
    jal TrickBannerDraw
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004FC34 TrickBannerSlideOut
# WHAT IT DOES: Slides the trick's banner out to the left and ends it.
# HOW: As TrickBannerSlideIn, the other way round.
# Entry: the banner. Exit: nothing.
.section .text.TrickBannerSlideOut, "ax", @progbits
.globl TrickBannerSlideOut
TrickBannerSlideOut:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v0, 0x20($s0)
    addiu $v0, $v0, 0x80
    sll $a0, $v0, 16
    sra $a0, $a0, 16
    jal Sine
     sh $v0, 0x20($s0)
    lui $a0, 0x6666                      # 0x66666667
    ori $a0, $a0, 0x6667
    li $v1, 0x2000
    subu $v1, $v1, $v0
    mult $v1, $a0
    sra $v1, $v1, 31
    lh $a0, 0x20($s0)
    mfhi $a1
    sra $v0, $a1, 3
    subu $v0, $v0, $v1
    subu $v0, $zero, $v0
    sh $v0, 0x1C($s0)
    li $v0, 0x1000
    bne $a0, $v0, 1f
     nop
    jal TaskEnd
     nop
1:
    jal TrickBannerDraw
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004FCB8 TrickBannerEnd
# WHAT IT DOES: Ends the trick's banner.
# HOW: Gives its picture and the numbers back.
# Entry: the banner. Exit: nothing.
.section .text.TrickBannerEnd, "ax", @progbits
.globl TrickBannerEnd
TrickBannerEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0xC($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0xC($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004FCF0 TrickBannerMake
# WHAT IT DOES: Shows the points of one trick.
# HOW: Makes the banner's task.
# Entry: the points. Exit: nothing.
.section .text.TrickBannerMake, "ax", @progbits
.globl TrickBannerMake
TrickBannerMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(TrickBannerInit)
    addiu $a0, $a0, %lo(TrickBannerInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 1f
     sw $s0, 0x18($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
