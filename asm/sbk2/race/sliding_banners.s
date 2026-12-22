# The banners that come in over a rider's view: the one that slides across it,
# the still ones with a sound of their own, and the coins he is given.

.set noreorder
.set noat
.set nomacro

# @routine 8004D134 SlidingBannerInit
# WHAT IT DOES: Starts the banner that slides across a rider's view.
# HOW: Loads its picture, plays its sound and sets how long it stands in the middle.
# Entry: the banner, its view already set. Exit: nothing.
.section .text.SlidingBannerInit, "ax", @progbits
.globl SlidingBannerInit
SlidingBannerInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal CourseThingsLoadLargeFile
     addu $s0, $a0, $zero
    li $a0, 0x11B
    sw $v0, 0x4($s0)
    li $v0, 0xD
    li $a1, 0x6
    jal SoundOnceFullEcho
     sh $v0, 0x8($s0)
    lui $a0, %hi(SlidingBannerEnd)
    addiu $a0, $a0, %lo(SlidingBannerEnd)
    li $v0, 0x2D
    sw $v0, 0x10($s0)
    li $v0, -0x8
    sw $zero, 0x14($s0)
    jal TaskSetEnd
     sh $v0, 0x2($s0)
    lui $a0, %hi(SlidingBannerSlideIn)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SlidingBannerSlideIn)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004D19C SlidingBannerSlideIn
# WHAT IT DOES: Slides the banner in from the right.
# HOW: Its way is one less the sine of a turn that grows, so it slows down as it comes to the middle.
# Entry: the banner. Exit: nothing.
.section .text.SlidingBannerSlideIn, "ax", @progbits
.globl SlidingBannerSlideIn
SlidingBannerSlideIn:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x14($s0)
    addiu $v0, $v0, 0x80
    sll $a0, $v0, 16
    sra $a0, $a0, 16
    jal Sine
     sw $v0, 0x14($s0)
    lui $a0, 0x6666                      # 0x66666667
    ori $a0, $a0, 0x6667
    li $v1, 0x2000
    subu $v1, $v1, $v0
    mult $v1, $a0
    sra $v1, $v1, 31
    lw $a0, 0x14($s0)
    mfhi $t0
    sra $v0, $t0, 3
    subu $v0, $v0, $v1
    addiu $v0, $v0, -0x38
    sh $v0, 0x0($s0)
    li $v0, 0x800
    bne $a0, $v0, 1f
     nop
    lui $a0, %hi(SlidingBannerStand)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SlidingBannerStand)
1:
    lw $a0, 0xC($s0)
    li $a1, 0x6
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    addu $a3, $s0, $zero
    addiu $a0, $a0, 0x8
    jal DrawAdd
     andi $a0, $a0, 0xFFFF
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004D23C SlidingBannerStand
# WHAT IT DOES: Keeps the banner in the middle for a while.
# HOW: Counts the frames.
# Entry: the banner. Exit: nothing.
.section .text.SlidingBannerStand, "ax", @progbits
.globl SlidingBannerStand
SlidingBannerStand:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x10($s0)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 1f
     sw $v0, 0x10($s0)
    lui $a0, %hi(SlidingBannerSlideOut)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SlidingBannerSlideOut)
1:
    lw $a0, 0xC($s0)
    li $a1, 0x6
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    addu $a3, $s0, $zero
    addiu $a0, $a0, 0x8
    jal DrawAdd
     andi $a0, $a0, 0xFFFF
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004D298 SlidingBannerSlideOut
# WHAT IT DOES: Slides the banner out to the left and ends it.
# HOW: As SlidingBannerSlideIn, the other way round.
# Entry: the banner. Exit: nothing.
.section .text.SlidingBannerSlideOut, "ax", @progbits
.globl SlidingBannerSlideOut
SlidingBannerSlideOut:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x14($s0)
    addiu $v0, $v0, 0x80
    sll $a0, $v0, 16
    sra $a0, $a0, 16
    jal Sine
     sw $v0, 0x14($s0)
    lui $a0, 0x6666                      # 0x66666667
    ori $a0, $a0, 0x6667
    li $v1, 0x2000
    subu $v1, $v1, $v0
    mult $v1, $a0
    sra $v1, $v1, 31
    mfhi $t0
    sra $v0, $t0, 3
    subu $v0, $v0, $v1
    lw $v1, 0x14($s0)
    subu $v0, $zero, $v0
    addiu $v0, $v0, -0x38
    sh $v0, 0x0($s0)
    li $v0, 0x1000
    bne $v1, $v0, 1f
     nop
    jal TaskEnd
     nop
1:
    lw $a0, 0xC($s0)
    li $a1, 0x6
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    addu $a3, $s0, $zero
    addiu $a0, $a0, 0x8
    jal DrawAdd
     andi $a0, $a0, 0xFFFF
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004D338 SlidingBannerEnd
# WHAT IT DOES: Ends the sliding banner.
# HOW: Gives its picture back.
# Entry: the banner. Exit: nothing.
.section .text.SlidingBannerEnd, "ax", @progbits
.globl SlidingBannerEnd
SlidingBannerEnd:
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

# @routine 8004D364 SlidingBannerMake
# WHAT IT DOES: Shows the banner that slides across a rider's view.
# HOW: Makes its task.
# Entry: the view. Exit: nothing.
.section .text.SlidingBannerMake, "ax", @progbits
.globl SlidingBannerMake
SlidingBannerMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(SlidingBannerInit)
    addiu $a0, $a0, %lo(SlidingBannerInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 1f
     sw $s0, 0xC($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004D3A4 StillBannerInit
# WHAT IT DOES: Starts a still banner.
# HOW: Loads its picture.
# Entry: the banner, its view and picture already set. Exit: nothing.
.section .text.StillBannerInit, "ax", @progbits
.globl StillBannerInit
StillBannerInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal CourseThingsLoadLargeFile
     addu $s0, $a0, $zero
    lui $a0, %hi(StillBannerEnd)
    addiu $a0, $a0, %lo(StillBannerEnd)
    jal TaskSetEnd
     sw $v0, 0x4($s0)
    lui $a0, %hi(StillBannerShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(StillBannerShow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004D3E4 StillBannerShow
# WHAT IT DOES: Shows a still banner in the middle of a rider's view.
# HOW: Asks for the picture's size and puts it half of that to the left and up.
# Entry: the banner. Exit: nothing.
.section .text.StillBannerShow, "ax", @progbits
.globl StillBannerShow
StillBannerShow:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x24($sp)
    lw $a0, 0x4($s0)
    lhu $a1, 0x8($s0)
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lhu $v0, 0x18($sp)
    li $a1, 0x6
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    lw $a0, 0xC($s0)
    addu $a3, $s0, $zero
    subu $v0, $zero, $v0
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sh $v0, 0x0($s0)
    lhu $v0, 0x1A($sp)
    addiu $a0, $a0, 0x8
    andi $a0, $a0, 0xFFFF
    subu $v0, $zero, $v0
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    jal DrawAdd
     sh $v0, 0x2($s0)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8004D464 StillBannerEnd
# WHAT IT DOES: Ends a still banner.
# HOW: Gives its picture back.
# Entry: the banner. Exit: nothing.
.section .text.StillBannerEnd, "ax", @progbits
.globl StillBannerEnd
StillBannerEnd:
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

# @routine 8004D490 StillBannerMake
# WHAT IT DOES: Shows one of four still banners in a rider's view.
# HOW: Makes its task, takes the picture from a table and plays the sound that goes with it.
# Entry: the view, which banner. Exit: nothing.
.section .text.StillBannerMake, "ax", @progbits
.globl StillBannerMake
StillBannerMake:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    lui $a0, %hi(StillBannerInit)
    addiu $a0, $a0, %lo(StillBannerInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    sw $ra, 0x18($sp)
    jal TaskStart
     li $a3, 0xE6
    addu $v1, $v0, $zero
    beq $v1, $zero, 5f
     nop
    sw $s1, 0xC($v1)
    lui $v0, %hi(still_banner_pictures)
    addu $v0, $v0, $s0
    lbu $v0, %lo(still_banner_pictures)($v0)
    sh $v0, 0x8($v1)
    li $v0, 0x1
    beq $s0, $v0, 2f
     slti $v0, $s0, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $s0, $zero, 4f
     li $a0, 0x118
    j 5f
     nop
1:
    beq $s0, $v0, 3f
     li $v0, 0x3
    beq $s0, $v0, 4f
     li $a0, 0x134
    j 5f
     nop
2:
    j 4f
     li $a0, 0x119
3:
    li $a0, 0x11A
4:
    jal SoundOnceFullEcho
     li $a1, 0x6
5:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004D544 CoinBannerInit
# WHAT IT DOES: Starts the banner that shows how many coins a rider is given.
# HOW: With one view it is large and writes with number pictures, else small letters do.
# Entry: the banner, its view and amount already set. Exit: nothing.
.section .text.CoinBannerInit, "ax", @progbits
.globl CoinBannerInit
CoinBannerInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x5F($v0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     li $v0, 0x1
    j 2f
     sh $zero, 0x2E($s0)
1:
    sh $v0, 0x2E($s0)
2:
    jal CourseThingsLoadLargeFile
     nop
    lh $v1, 0x2E($s0)
    bne $v1, $zero, 3f
     sw $v0, 0x4($s0)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    li $v0, -0x20
    sh $v0, 0x2($s0)
    li $v0, 0xF
    jal LoadPacked
     sh $v0, 0x8($s0)
    lw $a2, 0x18($s0)
    addiu $a0, $s0, 0x10
    lui $a1, %hi(D_8009E884)
    addiu $a1, $a1, %lo(D_8009E884)
    j 4f
     sw $v0, 0xC($s0)
3:
    lw $a2, 0x18($s0)
    addiu $a0, $s0, 0x10
    li $v0, -0x18
    sh $v0, 0x2($s0)
    lhu $v1, 0x2($s0)
    lui $a1, %hi(D_8009E88C)
    addiu $a1, $a1, %lo(D_8009E88C)
    li $v0, 0x10
    sh $v0, 0x8($s0)
    li $v0, 0x4
    sw $zero, 0xC($s0)
    sh $v0, 0x20($s0)
    sw $a0, 0x24($s0)
    sh $v1, 0x1E($s0)
4:
    jal sprintf
     nop
    lui $a0, %hi(CoinBannerEnd)
    addiu $a0, $a0, %lo(CoinBannerEnd)
    li $v0, 0x1E
    sh $zero, 0x2C($s0)
    jal TaskSetEnd
     sh $v0, 0x2A($s0)
    lui $a0, %hi(CoinBannerSlideIn)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CoinBannerSlideIn)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004D63C CoinBannerDraw
# WHAT IT DOES: Draws the banner that shows how many coins a rider is given.
# HOW: The amount stands 0x38 points right of the picture's edge.
# Entry: the banner. Exit: nothing.
.section .text.CoinBannerDraw, "ax", @progbits
.globl CoinBannerDraw
CoinBannerDraw:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    li $a1, 0x6
    sw $ra, 0x24($sp)
    lhu $a0, 0x28($s0)
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    addu $a3, $s0, $zero
    addiu $a0, $a0, 0x8
    jal DrawAdd
     andi $a0, $a0, 0xFFFF
    lh $v0, 0x2E($s0)
    bne $v0, $zero, 1f
     li $a1, 0x6
    lhu $a1, 0x0($s0)
    addiu $a0, $s0, 0x10
    li $a3, 0xFF
    lh $a2, 0x2($s0)
    lw $v0, 0xC($s0)
    li $v1, 0x6
    addiu $a1, $a1, 0x38
    sw $v0, 0x10($sp)
    lhu $v0, 0x28($s0)
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    sw $v1, 0x18($sp)
    addiu $v0, $v0, 0x8
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    jal MarkTextDraw
     sw $v0, 0x14($sp)
    j 2f
     nop
1:
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    lhu $a0, 0x28($s0)
    addiu $a3, $s0, 0x1C
    lhu $v0, 0x0($s0)
    addiu $a0, $a0, 0x8
    andi $a0, $a0, 0xFFFF
    addiu $v0, $v0, 0x38
    jal DrawAdd
     sh $v0, 0x1C($s0)
2:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8004D6FC CoinBannerSlideIn
# WHAT IT DOES: Slides the coins' banner in from the right.
# HOW: As SlidingBannerSlideIn.
# Entry: the banner. Exit: nothing.
.section .text.CoinBannerSlideIn, "ax", @progbits
.globl CoinBannerSlideIn
CoinBannerSlideIn:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v0, 0x2C($s0)
    addiu $v0, $v0, 0x80
    sll $a0, $v0, 16
    sra $a0, $a0, 16
    jal Sine
     sh $v0, 0x2C($s0)
    lui $a0, 0x6666                      # 0x66666667
    ori $a0, $a0, 0x6667
    li $v1, 0x2000
    subu $v1, $v1, $v0
    mult $v1, $a0
    sra $v1, $v1, 31
    lh $a0, 0x2C($s0)
    mfhi $a1
    sra $v0, $a1, 3
    subu $v0, $v0, $v1
    addiu $v0, $v0, -0x30
    sh $v0, 0x0($s0)
    li $v0, 0x800
    bne $a0, $v0, 1f
     nop
    lui $a0, %hi(CoinBannerStand)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CoinBannerStand)
1:
    jal CoinBannerDraw
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004D784 CoinBannerStand
# WHAT IT DOES: Keeps the coins' banner in the middle for a while.
# HOW: Counts the frames.
# Entry: the banner. Exit: nothing.
.section .text.CoinBannerStand, "ax", @progbits
.globl CoinBannerStand
CoinBannerStand:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v0, 0x2A($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x2A($s0)
    sll $v0, $v0, 16
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(CoinBannerSlideOut)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CoinBannerSlideOut)
1:
    jal CoinBannerDraw
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004D7D0 CoinBannerSlideOut
# WHAT IT DOES: Slides the coins' banner out to the left and ends it.
# HOW: As SlidingBannerSlideOut.
# Entry: the banner. Exit: nothing.
.section .text.CoinBannerSlideOut, "ax", @progbits
.globl CoinBannerSlideOut
CoinBannerSlideOut:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v0, 0x2C($s0)
    addiu $v0, $v0, 0x80
    sll $a0, $v0, 16
    sra $a0, $a0, 16
    jal Sine
     sh $v0, 0x2C($s0)
    lui $a0, 0x6666                      # 0x66666667
    ori $a0, $a0, 0x6667
    li $v1, 0x2000
    subu $v1, $v1, $v0
    mult $v1, $a0
    sra $v1, $v1, 31
    mfhi $a1
    sra $v0, $a1, 3
    subu $v0, $v0, $v1
    lh $v1, 0x2C($s0)
    subu $v0, $zero, $v0
    addiu $v0, $v0, -0x30
    sh $v0, 0x0($s0)
    li $v0, 0x1000
    bne $v1, $v0, 1f
     nop
    jal TaskEnd
     nop
1:
    jal CoinBannerDraw
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004D858 CoinBannerEnd
# WHAT IT DOES: Ends the coins' banner.
# HOW: Gives its picture and the letters back.
# Entry: the banner. Exit: nothing.
.section .text.CoinBannerEnd, "ax", @progbits
.globl CoinBannerEnd
CoinBannerEnd:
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

# @routine 8004D890 CoinBannerMake
# WHAT IT DOES: Shows how many coins a rider is given.
# HOW: Makes the banner's task.
# Entry: the view, the amount. Exit: nothing.
.section .text.CoinBannerMake, "ax", @progbits
.globl CoinBannerMake
CoinBannerMake:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    lui $a0, %hi(CoinBannerInit)
    addiu $a0, $a0, %lo(CoinBannerInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x18($sp)
    jal TaskStart
     li $a3, 0xE6
    beq $v0, $zero, 1f
     nop
    sh $s0, 0x28($v0)
    sw $s1, 0x18($v0)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
