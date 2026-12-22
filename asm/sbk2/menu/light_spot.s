# A light in a cutscene that stands still, its picture flowing over it, for a
# number of frames.

.set noreorder
.set noat
.set nomacro

# @routine 860B5290 LightSpotMake
# WHAT IT DOES: Makes a light at a place.
# HOW: Makes its task and copies the place and turn.
# Entry: the view, the place and turn, how many frames it lasts, its kind. Exit: nothing.
.section .text.LightSpotMake, "ax", @progbits
.globl LightSpotMake
LightSpotMake:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s4, 0x20($sp)
    addu $s4, $a0, $zero
    lui $a0, %hi(LightSpotInit)
    addiu $a0, $a0, %lo(LightSpotInit)
    li $a1, 0x1
    sw $s3, 0x1C($sp)
    addu $s3, $a2, $zero
    addu $a2, $zero, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a3, $zero
    addu $a3, $zero, $zero
    sw $ra, 0x24($sp)
    jal TaskStart
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    li $a2, 0x20
    jal memcpy
     sh $s4, 0x54($s0)
    sh $s3, 0x56($s0)
    sh $s2, 0x58($s0)
1:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B5318 LightSpotInit
# WHAT IT DOES: Sets a light up: loads its shape, by its kind, and its pictures.
# HOW: The picture flows along one side only.
# Entry: the light. Exit: nothing.
.section .text.LightSpotInit, "ax", @progbits
.globl LightSpotInit
LightSpotInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(LightSpotFree)
    addiu $a0, $a0, %lo(LightSpotFree)
    sw $ra, 0x14($sp)
    jal TaskSetEnd
     nop
    lh $v1, 0x58($s0)
    beq $v1, $zero, 1f
     li $v0, 0x1
    beq $v1, $v0, 2f
     nop
1:
    lui $a0, 0x21                        # 0x00210000
    addiu $a0, $a0, 0x5120
    lui $a1, 0x21                        # 0x00210000
    jal LoadPlain
     addiu $a1, $a1, 0x51D0
    lui $a0, 0x66                        # 0x00660000
    addiu $a0, $a0, 0x36F0
    lui $a1, 0x66                        # 0x00660000
    addiu $a1, $a1, 0x37B0
    li $a2, 0x200
    jal LoadPacked
     sw $v0, 0x24($s0)
    sw $v0, 0x28($s0)
    lui $v0, %hi(light_spot_lists)
    addiu $v0, $v0, %lo(light_spot_lists)
    sw $zero, 0x2C($s0)
    sw $v0, 0x20($s0)
    j 3f
     sh $zero, 0x50($s0)
2:
    lui $a0, 0x21                        # 0x00210000
    addiu $a0, $a0, 0x51D0
    lui $a1, 0x21                        # 0x00210000
    jal LoadPlain
     addiu $a1, $a1, 0x5280
    lui $a0, 0x66                        # 0x00660000
    addiu $a0, $a0, 0x3BE0
    lui $a1, 0x66                        # 0x00660000
    addiu $a1, $a1, 0x3C90
    li $a2, 0x200
    jal LoadPacked
     sw $v0, 0x24($s0)
    sw $v0, 0x28($s0)
    lui $v0, %hi(light_spot_flat_lists)
    addiu $v0, $v0, %lo(light_spot_flat_lists)
    sw $v0, 0x20($s0)
    li $v0, 0x1
    sw $zero, 0x2C($s0)
    sh $v0, 0x50($s0)
3:
    lui $a0, 0x66                        # 0x00660000
    addiu $a0, $a0, 0x37B0
    lui $a1, 0x66                        # 0x00660000
    addiu $a1, $a1, 0x3BE0
    jal LoadPacked
     li $a2, 0x858
    lui $a0, %hi(LightSpotUpdate)
    addiu $a0, $a0, %lo(LightSpotUpdate)
    sw $v0, 0x3C($s0)
    li $v0, 0x10
    sh $zero, 0x44($s0)
    sh $zero, 0x46($s0)
    sh $zero, 0x48($s0)
    sh $v0, 0x4A($s0)
    sh $zero, 0x4C($s0)
    jal TaskSetStep
     sh $zero, 0x4E($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B5438 LightSpotUpdate
# WHAT IT DOES: Draws a light and lets its picture flow, until its frames are over.
# HOW: The picture's place goes round at 256.
# Entry: the light. Exit: nothing.
.section .text.LightSpotUpdate, "ax", @progbits
.globl LightSpotUpdate
LightSpotUpdate:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lh $v0, 0x56($s0)
    bne $v0, $zero, 1f
     nop
    jal TaskEnd
     nop
1:
    lhu $v0, 0x44($s0)
    lhu $a0, 0x48($s0)
    lhu $v1, 0x46($s0)
    lhu $a1, 0x4A($s0)
    addu $v0, $v0, $a0
    sh $v0, 0x44($s0)
    lbu $v0, 0x45($s0)
    addu $v1, $v1, $a1
    sh $v1, 0x46($s0)
    lbu $v1, 0x47($s0)
    lhu $a0, 0x54($s0)
    addu $a1, $s0, $zero
    sh $v0, 0x44($s0)
    jal SlidingAdd
     sh $v1, 0x46($s0)
    lhu $v0, 0x56($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x56($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B54B4 LightSpotFree
# WHAT IT DOES: Gives a light's memory back when its task ends.
# HOW: Frees the sheet, the pictures and the shapes.
# Entry: the light. Exit: nothing.
.section .text.LightSpotFree, "ax", @progbits
.globl LightSpotFree
LightSpotFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x3C($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x3C($s0)
    lw $a0, 0x24($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    sw $v0, 0x24($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
