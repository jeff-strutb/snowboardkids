# The small pictures that shots and riders leave in the air: a shot's trail,
# what a board throws up, the stars round a rider, the puff where a shot ends,
# and the flash over an item box.

.set noreorder
.set noat
.set nomacro

# @routine 80050460 ShotTrailInit
# WHAT IT DOES: Starts one puff of a shot's trail.
# HOW: Loads the sheet.
# Entry: the puff, its place, speed and picture already set. Exit: nothing.
.section .text.ShotTrailInit, "ax", @progbits
.globl ShotTrailInit
ShotTrailInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal EffectPicturesLoad
     addu $s0, $a0, $zero
    lui $a0, %hi(ShotTrailEnd)
    addiu $a0, $a0, %lo(ShotTrailEnd)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(ShotTrailSetUp)
    jal TaskRunStep
     addiu $a0, $a0, %lo(ShotTrailSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800504A0 ShotTrailSetUp
# WHAT IT DOES: Sets a trail's puff up a frame after it was made.
# HOW: Finds its picture and takes the first size.
# Entry: the puff. Exit: nothing.
.section .text.ShotTrailSetUp, "ax", @progbits
.globl ShotTrailSetUp
ShotTrailSetUp:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lw $a1, 0x0($s0)
    lw $a2, 0x30($s0)
    addiu $a0, $s0, 0x4
    jal WorldPictureSetFrame
     addu $s1, $v0, $zero
    li $v0, 0xE0
    sb $v0, 0x1E($s0)
    lw $v0, 0x44($s1)
    lui $a0, %hi(ShotTrailRun)
    addiu $a0, $a0, %lo(ShotTrailRun)
    sw $zero, 0x34($s0)
    addiu $v0, $v0, 0xFC0
    jal TaskRunStep
     sw $v0, 0x4($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80050504 ShotTrailRun
# WHAT IT DOES: Moves and draws a trail's puff.
# HOW: Each frame it takes the next size, moves on and is seen less. In its fourth frame it ends without being drawn.
# Entry: the puff. Exit: nothing.
.section .text.ShotTrailRun, "ax", @progbits
.globl ShotTrailRun
ShotTrailRun:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $v1, $v0, $zero
    lbu $v0, 0x76($v1)
    bne $v0, $zero, 2f
     addu $s0, $zero, $zero
    lw $v0, 0x34($s1)
    lw $v1, 0x44($v1)
    lw $a0, 0x34($s1)
    sll $v0, $v0, 6
    addiu $v0, $v0, 0xFC0
    addu $v1, $v1, $v0
    addiu $a0, $a0, 0x1
    li $v0, 0x4
    sw $v1, 0x4($s1)
    bne $a0, $v0, 1f
     sw $a0, 0x34($s1)
    jal TaskEnd
     nop
    j 4f
     nop
1:
    lbu $v0, 0x1E($s1)
    lw $v1, 0x8($s1)
    lw $a2, 0x24($s1)
    lw $a0, 0xC($s1)
    lw $a3, 0x28($s1)
    lw $a1, 0x10($s1)
    lw $t0, 0x2C($s1)
    addiu $v0, $v0, -0x30
    addu $v1, $v1, $a2
    addu $a0, $a0, $a3
    addu $a1, $a1, $t0
    sb $v0, 0x1E($s1)
    sw $v1, 0x8($s1)
    sw $a0, 0xC($s1)
    sw $a1, 0x10($s1)
    addu $s0, $zero, $zero
2:
    addu $a0, $s0, $zero
3:
    jal FadedPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
4:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800505D8 ShotTrailEnd
# WHAT IT DOES: Ends a trail's puff.
# HOW: Gives its sheet back.
# Entry: the puff. Exit: nothing.
.section .text.ShotTrailEnd, "ax", @progbits
.globl ShotTrailEnd
ShotTrailEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80050604 ShotTrailMake
# WHAT IT DOES: Leaves a puff of a shot's trail in the air.
# HOW: Makes its task; the puff goes half as fast as the shot.
# Entry: the place, the shot's speed, the picture. Exit: nothing.
.section .text.ShotTrailMake, "ax", @progbits
.globl ShotTrailMake
ShotTrailMake:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a2, $zero
    lui $a0, %hi(ShotTrailInit)
    addiu $a0, $a0, %lo(ShotTrailInit)
    li $a1, 0x2
    addu $a2, $zero, $zero
    li $a3, 0xDC
    sw $ra, 0x20($sp)
    jal TaskStart
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addiu $a0, $s0, 0x8
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0xC
    sw $s3, 0x30($s0)
    lw $v0, 0x0($s1)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x24($s0)
    lw $v0, 0x4($s1)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x28($s0)
    lw $v0, 0x8($s1)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x2C($s0)
1:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800506B4 BoardSprayInit
# WHAT IT DOES: Starts what a board throws up at its two ends.
# HOW: The side picks the size; how much of it is seen is drawn by lots.
# Entry: the spray, its places, speed, side and picture already set. Exit: nothing.
.section .text.BoardSprayInit, "ax", @progbits
.globl BoardSprayInit
BoardSprayInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    jal EffectPicturesLoad
     addu $s1, $v0, $zero
    lh $v1, 0x52($s0)
    sw $v0, 0x0($s0)
    lw $v0, 0x44($s1)
    sll $v1, $v1, 6
    addiu $v1, $v1, 0x1080
    addu $v0, $v0, $v1
    jal RandomNext
     sw $v0, 0x4($s0)
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x70
    sb $v0, 0x1E($s0)
    lw $v0, 0x4($s0)
    lbu $v1, 0x1E($s0)
    lui $a0, %hi(BoardSprayEnd)
    addiu $a0, $a0, %lo(BoardSprayEnd)
    sh $zero, 0x50($s0)
    sw $v0, 0x24($s0)
    jal TaskSetEnd
     sb $v1, 0x3E($s0)
    lui $a0, %hi(BoardSprayRun)
    jal TaskRunStep
     addiu $a0, $a0, %lo(BoardSprayRun)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80050740 BoardSprayRun
# WHAT IT DOES: Draws and moves what a board throws up.
# HOW: Both pictures are the same one; five follow each other, and then it ends. It starts to move in its second frame.
# Entry: the spray. Exit: nothing.
.section .text.BoardSprayRun, "ax", @progbits
.globl BoardSprayRun
BoardSprayRun:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addiu $a0, $s1, 0x4
    lh $v1, 0x54($s1)
    lh $a2, 0x50($s1)
    lw $a1, 0x0($s1)
    addu $s2, $v0, $zero
    jal WorldPictureSetFrame
     addu $a2, $v1, $a2
    lw $v0, 0x14($s1)
    lw $v1, 0x18($s1)
    lbu $a0, 0x1C($s1)
    lbu $a1, 0x1D($s1)
    addu $s0, $zero, $zero
    sw $v0, 0x34($s1)
    sw $v1, 0x38($s1)
    sb $a0, 0x3C($s1)
    sb $a1, 0x3D($s1)
    addu $a0, $s0, $zero
1:
    jal SmallFadedPictureShow
     addiu $a1, $s1, 0x4
    addu $a0, $s0, $zero
    jal SmallFadedPictureShow
     addiu $a1, $s1, 0x24
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 1b
     addu $a0, $s0, $zero
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 4f
     nop
    lh $v0, 0x50($s1)
    beq $v0, $zero, 3f
     nop
    addu $s0, $zero, $zero
    addu $a0, $s1, $zero
2:
    lw $v0, 0x8($a0)
    lw $v1, 0x44($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x8($a0)
    lw $v0, 0xC($a0)
    lw $v1, 0x48($s1)
    addu $v0, $v0, $v1
    sw $v0, 0xC($a0)
    lw $v0, 0x10($a0)
    lw $v1, 0x4C($s1)
    addiu $s0, $s0, 0x1
    addu $v0, $v0, $v1
    sw $v0, 0x10($a0)
    slti $v0, $s0, 0x2
    bne $v0, $zero, 2b
     addiu $a0, $a0, 0x20
3:
    lhu $v0, 0x50($s1)
    li $v1, 0x5
    addiu $v0, $v0, 0x1
    sh $v0, 0x50($s1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 4f
     nop
    jal TaskEnd
     nop
4:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80050864 BoardSprayEnd
# WHAT IT DOES: Ends what a board throws up.
# HOW: Gives its sheet back.
# Entry: the spray. Exit: nothing.
.section .text.BoardSprayEnd, "ax", @progbits
.globl BoardSprayEnd
BoardSprayEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80050890 BoardSprayMake
# WHAT IT DOES: Lets a board throw up what it rides on.
# HOW: Some kinds of ground throw nothing up. Else makes the task; the spray goes half as fast as the board.
# Entry: the places of the board's two ends, its speed, the side, the kind of ground. Exit: nothing.
.section .text.BoardSprayMake, "ax", @progbits
.globl BoardSprayMake
BoardSprayMake:
    addiu $sp, $sp, -0x30
    sw $s5, 0x24($sp)
    lw $s5, 0x40($sp)
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    sw $ra, 0x28($sp)
    sw $s4, 0x20($sp)
    sw $s0, 0x10($sp)
    lui $v1, %hi(ground_spray_pictures)
    addu $v1, $v1, $s5
    lbu $v1, %lo(ground_spray_pictures)($v1)
    li $v0, 0xFF
    beq $v1, $v0, 1f
     addu $s4, $a3, $zero
    lui $a0, %hi(BoardSprayInit)
    addiu $a0, $a0, %lo(BoardSprayInit)
    li $a1, 0x2
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xDD
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addiu $a0, $s0, 0x8
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0xC
    addiu $a0, $s0, 0x28
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0xC
    lui $v0, %hi(ground_spray_pictures)
    addu $v0, $v0, $s5
    lbu $v0, %lo(ground_spray_pictures)($v0)
    sh $s4, 0x52($s0)
    sh $v0, 0x54($s0)
    lw $v0, 0x0($s1)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x44($s0)
    lw $v0, 0x4($s1)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x48($s0)
    lw $v0, 0x8($s1)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x4C($s0)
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

# @routine 8005098C RiderPuffInit
# WHAT IT DOES: Starts a puff at a rider.
# HOW: Loads the sheet.
# Entry: the puff, its rider and picture already set. Exit: nothing.
.section .text.RiderPuffInit, "ax", @progbits
.globl RiderPuffInit
RiderPuffInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal EffectPicturesLoad
     addu $s0, $a0, $zero
    lui $a0, %hi(RiderPuffEnd)
    addiu $a0, $a0, %lo(RiderPuffEnd)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(RiderPuffSetUp)
    jal TaskRunStep
     addiu $a0, $a0, %lo(RiderPuffSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800509CC RiderPuffSetUp
# WHAT IT DOES: Sets a rider's puff to its place, a frame after it was made.
# HOW: Takes the rider's middle or a little over his feet, and moves it to the side by lots.
# Entry: the puff. Exit: nothing.
.section .text.RiderPuffSetUp, "ax", @progbits
.globl RiderPuffSetUp
RiderPuffSetUp:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lh $v0, 0x38($s0)
    bltz $v0, 1f
     addiu $a0, $s0, 0x8
    lw $a1, 0x34($s0)
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x4C
    j 2f
     nop
1:
    lw $a1, 0x34($s0)
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x434
    lw $v0, 0xC($s0)
    lui $v1, 0x8                         # 0x00080000
    addu $v0, $v0, $v1
    sw $v0, 0xC($s0)
2:
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    addiu $v0, $v0, -0x80
    sll $a0, $v0, 9
    sll $v0, $v0, 11
    lw $v1, 0x8($s0)
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v1, $v1, $v0
    jal RandomNext
     sw $v1, 0x8($s0)
    lw $a1, 0x0($s0)
    lh $a2, 0x24($s0)
    addiu $a0, $s0, 0x4
    andi $v0, $v0, 0xFF
    addiu $v0, $v0, -0x80
    sll $a3, $v0, 9
    sll $v0, $v0, 11
    lw $v1, 0x10($s0)
    addu $v0, $v0, $a3
    sll $v0, $v0, 1
    sh $zero, 0x26($s0)
    addu $v1, $v1, $v0
    jal WorldPictureSetFrame
     sw $v1, 0x10($s0)
    lui $a0, %hi(RiderPuffRun)
    jal TaskRunStep
     addiu $a0, $a0, %lo(RiderPuffRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80050AA8 RiderPuffRun
# WHAT IT DOES: Moves and draws a rider's puff.
# HOW: Every third frame its picture is set, though the picture's number goes up every fourth, so some stay longer than others. After fifteen frames it ends. One that can be seen through goes to another drawer.
# Entry: the puff. Exit: nothing.
.section .text.RiderPuffRun, "ax", @progbits
.globl RiderPuffRun
RiderPuffRun:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 3f
     lui $v1, 0x5555                      # 0x55555556
    lhu $v0, 0x26($s1)
    ori $v1, $v1, 0x5556
    sll $a2, $v0, 16
    sra $a0, $a2, 16
    mult $a0, $v1
    sra $v1, $a2, 31
    mfhi $t0
    subu $v1, $t0, $v1
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    subu $a0, $a0, $v0
    sll $a0, $a0, 16
    bne $a0, $zero, 1f
     addiu $a0, $s1, 0x4
    lh $v0, 0x24($s1)
    lw $a1, 0x0($s1)
    sra $a2, $a2, 18
    jal WorldPictureSetFrame
     addu $a2, $v0, $a2
1:
    lhu $v0, 0x26($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x26($s1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0xF
    bne $v0, $zero, 2f
     nop
    jal TaskEnd
     nop
2:
    lw $v0, 0x8($s1)
    lw $a1, 0x28($s1)
    lw $v1, 0xC($s1)
    lw $a2, 0x2C($s1)
    lw $a0, 0x10($s1)
    lw $a3, 0x30($s1)
    addu $v0, $v0, $a1
    addu $v1, $v1, $a2
    addu $a0, $a0, $a3
    sw $v0, 0x8($s1)
    sw $v1, 0xC($s1)
    sw $a0, 0x10($s1)
3:
    lbu $v1, 0x1E($s1)
    li $v0, 0xFF
    bne $v1, $v0, 5f
     addu $s0, $zero, $zero
    addu $a0, $s0, $zero
4:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
    j 7f
     nop
5:
    addu $a0, $s0, $zero
6:
    jal FadedPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 6b
     addu $a0, $s0, $zero
7:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80050BD4 RiderPuffEnd
# WHAT IT DOES: Ends a rider's puff.
# HOW: Gives its sheet back.
# Entry: the puff. Exit: nothing.
.section .text.RiderPuffEnd, "ax", @progbits
.globl RiderPuffEnd
RiderPuffEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80050C00 RiderPuffMakeStar
# WHAT IT DOES: Puts a star near a rider's middle.
# HOW: Makes a puff that stands still and cannot be seen through.
# Entry: the rider. Exit: nothing.
.section .text.RiderPuffMakeStar, "ax", @progbits
.globl RiderPuffMakeStar
RiderPuffMakeStar:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $s1, $v0, $zero
    lui $a0, %hi(RiderPuffInit)
    addiu $a0, $a0, %lo(RiderPuffInit)
    li $a1, 0x2
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xEA
    addu $v1, $v0, $zero
    beq $v1, $zero, 1f
     li $v0, 0x35
    sh $v0, 0x24($v1)
    li $v0, 0xFF
    sw $s0, 0x34($v1)
    sb $v0, 0x1E($v1)
    sw $zero, 0x28($v1)
    sw $zero, 0x2C($v1)
    sw $zero, 0x30($v1)
    sh $zero, 0x38($v1)
    lw $v0, 0x44($s1)
    addiu $v0, $v0, 0xFC0
    sw $v0, 0x4($v1)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80050C80 RiderPuffMakeGround
# WHAT IT DOES: Lets a rider whirl up what he slides over.
# HOW: Every other frame, where the ground throws anything up, makes a puff that goes half as fast as he.
# Entry: the rider, the kind of ground. Exit: nothing.
.section .text.RiderPuffMakeGround, "ax", @progbits
.globl RiderPuffMakeGround
RiderPuffMakeGround:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $ra, 0x1C($sp)
    jal SceneMemory
     sw $s2, 0x18($sp)
    lui $v1, %hi(ground_spray_pictures)
    addu $v1, $v1, $s1
    lbu $v1, %lo(ground_spray_pictures)($v1)
    addu $s2, $v0, $zero
    li $v0, 0xFF
    beq $v1, $v0, 1f
     nop
    lui $v0, %hi(frame_counter)
    lhu $v0, %lo(frame_counter)($v0)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 1f
     li $a1, 0x2
    lui $a0, %hi(RiderPuffInit)
    addiu $a0, $a0, %lo(RiderPuffInit)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xEA
    addu $a0, $v0, $zero
    beq $a0, $zero, 1f
     li $v0, 0x80
    sw $s0, 0x34($a0)
    lui $v1, %hi(ground_spray_pictures)
    addu $v1, $v1, $s1
    lbu $v1, %lo(ground_spray_pictures)($v1)
    sb $v0, 0x1E($a0)
    sh $v1, 0x24($a0)
    lw $v0, 0x44C($s0)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x28($a0)
    lw $v0, 0x450($s0)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x2C($a0)
    lw $v0, 0x454($s0)
    li $v1, -0x1
    sh $v1, 0x38($a0)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x30($a0)
    lw $v0, 0x44($s2)
    addiu $v0, $v0, 0x1440
    sw $v0, 0x4($a0)
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80050D70 ShotEndPuffInit
# WHAT IT DOES: Starts the puff where a shot ends.
# HOW: Loads the sheet.
# Entry: the puff, its place already set. Exit: nothing.
.section .text.ShotEndPuffInit, "ax", @progbits
.globl ShotEndPuffInit
ShotEndPuffInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal EffectPicturesLoad
     addu $s0, $a0, $zero
    lui $a0, %hi(ShotEndPuffEnd)
    addiu $a0, $a0, %lo(ShotEndPuffEnd)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(ShotEndPuffSetUp)
    jal TaskRunStep
     addiu $a0, $a0, %lo(ShotEndPuffSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80050DB0 ShotEndPuffSetUp
# WHAT IT DOES: Sets a shot's last puff up a frame after it was made.
# HOW: Finds its first picture and its size.
# Entry: the puff. Exit: nothing.
.section .text.ShotEndPuffSetUp, "ax", @progbits
.globl ShotEndPuffSetUp
ShotEndPuffSetUp:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $v1, 0x44($v0)
    lw $a1, 0x0($s0)
    li $v0, 0x40
    sw $v0, 0x24($s0)
    lw $a2, 0x24($s0)
    addiu $a0, $s0, 0x4
    sw $zero, 0x28($s0)
    addiu $v1, $v1, 0x12C0
    jal WorldPictureSetFrame
     sw $v1, 0x4($s0)
    lui $a0, %hi(ShotEndPuffRun)
    jal TaskRunStep
     addiu $a0, $a0, %lo(ShotEndPuffRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80050E08 ShotEndPuffRun
# WHAT IT DOES: Draws a shot's last puff.
# HOW: Five pictures of two frames each, then it ends.
# Entry: the puff. Exit: nothing.
.section .text.ShotEndPuffRun, "ax", @progbits
.globl ShotEndPuffRun
ShotEndPuffRun:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 2f
     addu $s0, $zero, $zero
    lw $a2, 0x28($s1)
    andi $v0, $a2, 0x1
    bne $v0, $zero, 1f
     addiu $a0, $s1, 0x4
    lw $v0, 0x24($s1)
    lw $a1, 0x0($s1)
    sra $a2, $a2, 1
    jal WorldPictureSetFrame
     addu $a2, $v0, $a2
1:
    lw $v0, 0x28($s1)
    addiu $v0, $v0, 0x1
    sw $v0, 0x28($s1)
    slti $v0, $v0, 0xA
    bne $v0, $zero, 2f
     addu $s0, $zero, $zero
    jal TaskEnd
     nop
2:
    addu $a0, $s0, $zero
3:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80050EA0 ShotEndPuffEnd
# WHAT IT DOES: Ends a shot's last puff.
# HOW: Gives its sheet back.
# Entry: the puff. Exit: nothing.
.section .text.ShotEndPuffEnd, "ax", @progbits
.globl ShotEndPuffEnd
ShotEndPuffEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80050ECC ShotEndPuffMake
# WHAT IT DOES: Shows a puff where a shot ends.
# HOW: Makes its task.
# Entry: the place. Exit: nothing.
.section .text.ShotEndPuffMake, "ax", @progbits
.globl ShotEndPuffMake
ShotEndPuffMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(ShotEndPuffInit)
    addiu $a0, $a0, %lo(ShotEndPuffInit)
    li $a1, 0x2
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xFA
    beq $v0, $zero, 1f
     addiu $a0, $v0, 0x8
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0xC
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80050F18 BoxFlashInit
# WHAT IT DOES: Starts the flash over the box of a thing just given.
# HOW: Loads the sheet and takes the first picture.
# Entry: the flash, its place, palette, view and size already set. Exit: nothing.
.section .text.BoxFlashInit, "ax", @progbits
.globl BoxFlashInit
BoxFlashInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal EffectPicturesLoad
     addu $s0, $a0, $zero
    lui $a0, %hi(BoxFlashEnd)
    addiu $a0, $a0, %lo(BoxFlashEnd)
    sw $v0, 0x4($s0)
    li $v0, 0x45
    sh $v0, 0x8($s0)
    jal TaskSetEnd
     sw $zero, 0x10($s0)
    lui $a0, %hi(BoxFlashRun)
    jal TaskRunStep
     addiu $a0, $a0, %lo(BoxFlashRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80050F64 BoxFlashRun
# WHAT IT DOES: Draws the flash over a box.
# HOW: Eight pictures of two frames each, then it ends.
# Entry: the flash. Exit: nothing.
.section .text.BoxFlashRun, "ax", @progbits
.globl BoxFlashRun
BoxFlashRun:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x10($s0)
    lw $v1, 0x10($s0)
    sra $v0, $v0, 1
    addiu $v0, $v0, 0x45
    addiu $v1, $v1, 0x1
    sh $v0, 0x8($s0)
    li $v0, 0x10
    bne $v1, $v0, 1f
     sw $v1, 0x10($s0)
    jal TaskEnd
     nop
1:
    lh $v0, 0x16($s0)
    bne $v0, $zero, 2f
     li $a1, 0x1
    lhu $a0, 0x14($s0)
    lui $a2, %hi(SheetSpriteDrawPalette)
    j 3f
     addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
2:
    lhu $a0, 0x14($s0)
    lui $a2, %hi(SheetSpriteDrawHalfPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawHalfPalette)
3:
    jal DrawAdd
     addu $a3, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80050FE0 BoxFlashEnd
# WHAT IT DOES: Ends the flash over a box.
# HOW: Gives its sheet back.
# Entry: the flash. Exit: nothing.
.section .text.BoxFlashEnd, "ax", @progbits
.globl BoxFlashEnd
BoxFlashEnd:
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

# @routine 8005100C BoxFlashMake
# WHAT IT DOES: Shows a flash over the box of a thing just given.
# HOW: Makes its task; items and shots have different palettes.
# Entry: the place on the screen, whether it is an item, the layer, whether it is half size. Exit: nothing.
.section .text.BoxFlashMake, "ax", @progbits
.globl BoxFlashMake
BoxFlashMake:
    addiu $sp, $sp, -0x28
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a3, $zero
    sw $s4, 0x20($sp)
    lw $s4, 0x38($sp)
    lui $a0, %hi(BoxFlashInit)
    addiu $a0, $a0, %lo(BoxFlashInit)
    li $a1, 0x2
    addu $a2, $zero, $zero
    sw $ra, 0x24($sp)
    jal TaskStart
     li $a3, 0xE6
    addu $v1, $v0, $zero
    beq $v1, $zero, 3f
     nop
    sh $s0, 0x0($v1)
    beq $s2, $zero, 1f
     sh $s1, 0x2($v1)
    j 2f
     li $v0, 0x11
1:
    li $v0, 0x10
2:
    sb $v0, 0xA($v1)
    sh $s3, 0x14($v1)
    sh $s4, 0x16($v1)
3:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800510A4 LongPuffsInit
# WHAT IT DOES: Starts the two long puffs one of the bosses leaves.
# HOW: As BoardSprayInit, with one size.
# Entry: the spray, its places and speed already set. Exit: nothing.
.section .text.LongPuffsInit, "ax", @progbits
.globl LongPuffsInit
LongPuffsInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    jal EffectPicturesLoad
     addu $s1, $v0, $zero
    sw $v0, 0x0($s0)
    lw $v0, 0x44($s1)
    addiu $v0, $v0, 0x1340
    jal RandomNext
     sw $v0, 0x4($s0)
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x70
    sb $v0, 0x1E($s0)
    lw $v0, 0x4($s0)
    lbu $v1, 0x1E($s0)
    lui $a0, %hi(LongPuffsEnd)
    addiu $a0, $a0, %lo(LongPuffsEnd)
    sh $zero, 0x50($s0)
    sw $v0, 0x24($s0)
    jal TaskSetEnd
     sb $v1, 0x3E($s0)
    lui $a0, %hi(LongPuffsRun)
    jal TaskRunStep
     addiu $a0, $a0, %lo(LongPuffsRun)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80051124 LongPuffsRun
# WHAT IT DOES: Draws and moves the two long puffs.
# HOW: As BoardSprayRun, with five pictures of four frames each.
# Entry: the spray. Exit: nothing.
.section .text.LongPuffsRun, "ax", @progbits
.globl LongPuffsRun
LongPuffsRun:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lh $a2, 0x50($s1)
    addu $s2, $v0, $zero
    bgez $a2, 1f
     addiu $a0, $s1, 0x4
    addiu $a2, $a2, 0x3
1:
    lw $a1, 0x0($s1)
    sra $a2, $a2, 2
    jal WorldPictureSetFrame
     addiu $a2, $a2, 0x8
    lw $v0, 0x14($s1)
    lw $v1, 0x18($s1)
    lbu $a0, 0x1C($s1)
    lbu $a1, 0x1D($s1)
    addu $s0, $zero, $zero
    sw $v0, 0x34($s1)
    sw $v1, 0x38($s1)
    sb $a0, 0x3C($s1)
    sb $a1, 0x3D($s1)
    addu $a0, $s0, $zero
2:
    jal SmallFadedPictureShow
     addiu $a1, $s1, 0x4
    addu $a0, $s0, $zero
    jal SmallFadedPictureShow
     addiu $a1, $s1, 0x24
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     addu $a0, $s0, $zero
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 5f
     nop
    lh $v0, 0x50($s1)
    beq $v0, $zero, 4f
     nop
    addu $s0, $zero, $zero
    addu $a0, $s1, $zero
3:
    lw $v0, 0x8($a0)
    lw $v1, 0x44($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x8($a0)
    lw $v0, 0xC($a0)
    lw $v1, 0x48($s1)
    addu $v0, $v0, $v1
    sw $v0, 0xC($a0)
    lw $v0, 0x10($a0)
    lw $v1, 0x4C($s1)
    addiu $s0, $s0, 0x1
    addu $v0, $v0, $v1
    sw $v0, 0x10($a0)
    slti $v0, $s0, 0x2
    bne $v0, $zero, 3b
     addiu $a0, $a0, 0x20
4:
    lhu $v0, 0x50($s1)
    li $v1, 0x14
    addiu $v0, $v0, 0x1
    sh $v0, 0x50($s1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 5f
     nop
    jal TaskEnd
     nop
5:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80051250 LongPuffsEnd
# WHAT IT DOES: Ends the two long puffs.
# HOW: Gives their sheet back.
# Entry: the spray. Exit: nothing.
.section .text.LongPuffsEnd, "ax", @progbits
.globl LongPuffsEnd
LongPuffsEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005127C LongPuffsMake
# WHAT IT DOES: Leaves two long puffs in the air.
# HOW: Makes their task; they go half as fast as what leaves them. The picture handed over is kept but not used.
# Entry: the two places, the speed, the picture. Exit: nothing.
.section .text.LongPuffsMake, "ax", @progbits
.globl LongPuffsMake
LongPuffsMake:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    sw $s4, 0x20($sp)
    addu $s4, $a3, $zero
    lui $a0, %hi(LongPuffsInit)
    addiu $a0, $a0, %lo(LongPuffsInit)
    li $a1, 0x2
    addu $a2, $zero, $zero
    li $a3, 0xDD
    sw $ra, 0x24($sp)
    jal TaskStart
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addiu $a0, $s0, 0x8
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0xC
    addiu $a0, $s0, 0x28
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0xC
    sh $s4, 0x54($s0)
    lw $v0, 0x0($s1)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x44($s0)
    lw $v0, 0x4($s1)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x48($s0)
    lw $v0, 0x8($s1)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x4C($s0)
1:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28
