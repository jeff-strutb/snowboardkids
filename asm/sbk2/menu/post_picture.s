# The post that is only a picture: a sprite with no model, which its action
# changes or turns over.

.set noreorder
.set noat
.set nomacro

# @routine 80008310 PostPictureStart
# WHAT IT DOES: Starts the post's picture.
# HOW: Loads its sheet and begins the first animation.
# Entry: the task's work. Exit: nothing.
.section .text.PostPictureStart, "ax", @progbits
.globl PostPictureStart
PostPictureStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    sb $zero, 0x50($s0)
    addiu $s0, $s0, 0x4
    addu $a0, $s0, $zero
    jal SpriteOpen
     li $a1, 0x9
    addu $a0, $s0, $zero
    lui $a1, 0x1                         # 0x00010000
    addu $a2, $zero, $zero
    jal SpritePlay
     li $a3, -0x1
    lui $a0, %hi(PostPictureEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(PostPictureEnd)
    lui $a0, %hi(PostPictureUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PostPictureUpdate)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80008370 PostPictureUpdate
# WHAT IT DOES: Draws the post.
# HOW: Actions 1 and 2 begin its first or second animation again in each frame, 3 turns the picture over, any other sets it right.
# Entry: the task's work. Exit: nothing.
.section .text.PostPictureUpdate, "ax", @progbits
.globl PostPictureUpdate
PostPictureUpdate:
    addiu $sp, $sp, -0x48
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    li $a1, 0x1
    li $v0, -0x1
    sb $a1, 0x28($sp)
    sb $v0, 0x29($sp)
    lw $v1, 0x0($s0)
    lb $v0, 0x3C($v1)
    li $a0, 0x1
    bne $v0, $a0, 1f
     nop
    jal TaskEnd
     nop
    j 6f
     nop
1:
    lb $v1, 0x3D($v1)
    beq $v1, $a0, 2f
     slti $v0, $v1, 0x2
    bnel $v0, $zero, 5f
     sb $zero, 0x50($s0)
    li $v0, 0x2
    beq $v1, $v0, 3f
     li $v0, 0x3
    beql $v1, $v0, 5f
     sb $a1, 0x50($s0)
    j 5f
     sb $zero, 0x50($s0)
2:
    addiu $a0, $s0, 0x4
    lui $a1, 0x1                         # 0x00010000
    j 4f
     addu $a2, $zero, $zero
3:
    addiu $a0, $s0, 0x4
    lui $a1, 0x1                         # 0x00010000
    li $a2, 0x1
4:
    jal SpritePlay
     li $a3, -0x1
5:
    lw $v0, 0x0($s0)
    addiu $s1, $s0, 0x4
    addu $a0, $s1, $zero
    lw $s3, 0x2C($v0)
    lw $s4, 0x30($v0)
    lw $s2, 0x34($v0)
    jal SpriteAdvance
     lui $a1, 0x1                         # 0x00010000
    lw $v1, 0x0($s0)
    lb $v0, 0x88($v1)
    beq $v0, $zero, 6f
     nop
    lb $v0, 0x3F($v1)
    beq $v0, $zero, 6f
     addu $a0, $s1, $zero
    lw $v0, 0x10($v1)
    lui $v1, 0x1                         # 0x00013333
    lhu $a1, 0x16($v0)
    ori $v1, $v1, 0x3333
    sw $s2, 0x10($sp)
    sw $v1, 0x14($sp)
    sw $v1, 0x18($sp)
    sw $zero, 0x1C($sp)
    lbu $v0, 0x50($s0)
    addu $a2, $s3, $zero
    addu $a3, $s4, $zero
    jal SpriteDraw
     sw $v0, 0x20($sp)
6:
    lw $ra, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 800084A8 PostPictureEnd
# WHAT IT DOES: Gives back the post's sheet when it ends.
# HOW: Hands the sprite on.
# Entry: the task's work. Exit: nothing.
.section .text.PostPictureEnd, "ax", @progbits
.globl PostPictureEnd
PostPictureEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x4
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
