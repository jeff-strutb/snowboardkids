# The trail of a trick in a cutscene: pairs of pictures left in the air at
# both ends of an actor's board, which fade within eight frames.

.set noreorder
.set noat
.set nomacro

# @routine 860B4FC0 TrickTrailInit
# WHAT IT DOES: Sets a piece of a trail up at both ends of the board.
# HOW: Works out where the ends are, from the figure, and keeps that.
# Entry: the trail. Exit: nothing.
.section .text.TrickTrailInit, "ax", @progbits
.globl TrickTrailInit
TrickTrailInit:
    addiu $sp, $sp, -0x28
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x64                        # 0x00640000
    addiu $a0, $a0, 0x6DF0
    lui $a1, 0x64                        # 0x00640000
    addiu $a1, $a1, 0x7740
    li $a2, 0x1188
    sw $s4, 0x20($sp)
    addu $s4, $zero, $zero
    sw $s1, 0x14($sp)
    addu $s1, $s0, $zero
    sw $ra, 0x24($sp)
    sw $s3, 0x1C($sp)
    jal LoadPacked
     sw $s2, 0x18($sp)
    lui $v1, %hi(trick_trail_corners)
    addiu $v1, $v1, %lo(trick_trail_corners)
    sw $v1, 0x8($s0)
    li $v1, 0xFF
    sb $v1, 0x22($s0)
    lw $v1, 0x8($s0)
    lbu $a0, 0x22($s0)
    li $s3, 0x48
    lui $s2, %hi(trick_trail_ends)
    addiu $s2, $s2, %lo(trick_trail_ends)
    sw $v0, 0x4($s0)
    sw $v1, 0x28($s0)
    sb $a0, 0x42($s0)
1:
    lw $v0, 0x0($s0)
    lw $a1, 0x0($v0)
    addu $a0, $s2, $zero
    addu $a2, $s0, $s3
    jal PointThroughXform
     addiu $a1, $a1, 0x3C0
    lw $v1, 0x0($s0)
    lw $v0, 0x48($s1)
    lw $v1, 0x2C($v1)
    subu $v0, $v0, $v1
    sw $v0, 0x48($s1)
    lw $v1, 0x0($s0)
    lw $v0, 0x4C($s1)
    lw $v1, 0x30($v1)
    subu $v0, $v0, $v1
    sw $v0, 0x4C($s1)
    lw $v1, 0x0($s0)
    addiu $s3, $s3, 0xC
    lw $v0, 0x50($s1)
    lw $v1, 0x34($v1)
    addiu $s2, $s2, 0xC
    addiu $s4, $s4, 0x1
    subu $v0, $v0, $v1
    sw $v0, 0x50($s1)
    slti $v0, $s4, 0x2
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0xC
    lhu $v0, 0x62($s0)
    lui $a0, %hi(TrickTrailFree)
    addiu $a0, $a0, %lo(TrickTrailFree)
    sh $zero, 0x60($s0)
    jal TaskSetEnd
     sh $v0, 0x62($s0)
    lui $a0, %hi(TrickTrailUpdate)
    jal TaskRunStep
     addiu $a0, $a0, %lo(TrickTrailUpdate)
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B50E4 TrickTrailUpdate
# WHAT IT DOES: Draws a piece of a trail and fades it, with a new picture each frame.
# HOW: Its ends stay where they were, seen from the figure. It ends after eight frames.
# Entry: the trail. Exit: nothing.
.section .text.TrickTrailUpdate, "ax", @progbits
.globl TrickTrailUpdate
TrickTrailUpdate:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $a1, 0x4($s0)
    lh $a2, 0x60($s0)
    lh $a3, 0x62($s0)
    addiu $s1, $s0, 0x8
    jal WorldPictureSetFrameColours
     addu $a0, $s1, $zero
    lw $v0, 0x18($s0)
    lw $v1, 0x1C($s0)
    lbu $a0, 0x20($s0)
    lbu $a1, 0x21($s0)
    lw $a2, 0x0($s0)
    sw $v0, 0x38($s0)
    lw $v0, 0x48($s0)
    sw $v1, 0x3C($s0)
    sb $a0, 0x40($s0)
    sb $a1, 0x41($s0)
    lw $v1, 0x2C($a2)
    lw $a0, 0x0($s0)
    addu $v0, $v0, $v1
    sw $v0, 0xC($s0)
    lw $v0, 0x4C($s0)
    lw $v1, 0x30($a0)
    lw $a0, 0x0($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x10($s0)
    lw $v0, 0x50($s0)
    lw $v1, 0x34($a0)
    lw $a0, 0x0($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s0)
    lw $v0, 0x54($s0)
    lw $v1, 0x2C($a0)
    lw $a0, 0x0($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x2C($s0)
    lw $v0, 0x58($s0)
    lw $v1, 0x30($a0)
    lw $a0, 0x0($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x30($s0)
    lw $v0, 0x5C($s0)
    lw $v1, 0x34($a0)
    addu $a1, $s1, $zero
    addu $a0, $zero, $zero
    addu $v0, $v0, $v1
    jal SmallFadedPictureShow
     sw $v0, 0x34($s0)
    addu $a0, $zero, $zero
    jal SmallFadedPictureShow
     addiu $a1, $s0, 0x28
    lbu $v1, 0x22($s0)
    lbu $a0, 0x42($s0)
    lhu $v0, 0x60($s0)
    addiu $v1, $v1, -0x14
    addiu $a0, $a0, -0x14
    addiu $v0, $v0, 0x1
    sh $v0, 0x60($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    sb $v1, 0x22($s0)
    li $v1, 0x8
    bne $v0, $v1, 1f
     sb $a0, 0x42($s0)
    jal TaskEnd
     nop
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B5210 TrickTrailFree
# WHAT IT DOES: Gives a trail's pictures back when its task ends.
# HOW: Frees the sheet.
# Entry: the trail. Exit: nothing.
.section .text.TrickTrailFree, "ax", @progbits
.globl TrickTrailFree
TrickTrailFree:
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

# @routine 860B523C TrickTrailMake
# WHAT IT DOES: Leaves one piece of a trail behind a figure.
# HOW: Makes its task.
# Entry: the figure, which kind of pictures. Exit: nothing.
.section .text.TrickTrailMake, "ax", @progbits
.globl TrickTrailMake
TrickTrailMake:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    lui $a0, %hi(TrickTrailInit)
    addiu $a0, $a0, %lo(TrickTrailInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    sw $ra, 0x18($sp)
    jal TaskStart
     li $a3, 0x64
    beq $v0, $zero, 1f
     nop
    sw $s0, 0x0($v0)
    sh $s1, 0x62($v0)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
