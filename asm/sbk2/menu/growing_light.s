# A light in a cutscene that grows to its size, stays, and fades.

.set noreorder
.set noat
.set nomacro

# @routine 860B5500 GrowingLightMake
# WHAT IT DOES: Makes a light that grows at a place.
# HOW: Makes its task and copies the place and turn.
# Entry: the view, the place and turn, how many frames it lasts, its full size. Exit: nothing.
.section .text.GrowingLightMake, "ax", @progbits
.globl GrowingLightMake
GrowingLightMake:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s4, 0x20($sp)
    addu $s4, $a0, $zero
    lui $a0, %hi(GrowingLightInit)
    addiu $a0, $a0, %lo(GrowingLightInit)
    li $a1, 0x1
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    addu $a2, $zero, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a3, $zero
    addu $a3, $zero, $zero
    sw $ra, 0x24($sp)
    jal TaskStart
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addiu $a0, $s0, 0x54
    addu $a1, $s1, $zero
    li $a2, 0x20
    jal memcpy
     sh $s4, 0x74($s0)
    sh $s2, 0x76($s0)
    sw $zero, 0x78($s0)
    sw $s3, 0x7C($s0)
    sb $zero, 0x84($s0)
1:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B5590 GrowingLightInit
# WHAT IT DOES: Sets a growing light up: loads its shape and pictures.
# HOW: It is half clear from the start.
# Entry: the light. Exit: nothing.
.section .text.GrowingLightInit, "ax", @progbits
.globl GrowingLightInit
GrowingLightInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(GrowingLightFree)
    addiu $a0, $a0, %lo(GrowingLightFree)
    sw $ra, 0x14($sp)
    jal TaskSetEnd
     nop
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
    lui $a0, 0x66                        # 0x00660000
    addiu $a0, $a0, 0x37B0
    lui $a1, 0x66                        # 0x00660000
    addiu $a1, $a1, 0x3BE0
    li $a2, 0x858
    sw $v0, 0x28($s0)
    lui $v0, %hi(light_spot_flat_lists)
    addiu $v0, $v0, %lo(light_spot_flat_lists)
    sw $v0, 0x20($s0)
    li $v0, 0x1
    sh $v0, 0x50($s0)
    lui $v0, 0x80                        # 0x00800000
    sw $v0, 0x80($s0)
    li $v0, 0x80
    sw $zero, 0x2C($s0)
    jal LoadPacked
     sb $v0, 0x3B($s0)
    lui $a0, %hi(GrowingLightUpdate)
    addiu $a0, $a0, %lo(GrowingLightUpdate)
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

# @routine 860B5660 GrowingLightUpdate
# WHAT IT DOES: Grows a light, holds it until its frames are over, and fades it.
# HOW: Only its height grows. Its frames are counted from the start, so they may be over before it is full.
# Entry: the light. Exit: nothing.
.section .text.GrowingLightUpdate, "ax", @progbits
.globl GrowingLightUpdate
GrowingLightUpdate:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    lb $v1, 0x84($s0)
    li $v0, 0x1
    beq $v1, $v0, 3f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $v1, $zero, 2f
     nop
    j 5f
     nop
1:
    beql $v1, $v0, 4f
     lui $v1, 0xFFFA                      # 0xFFFA0000
    j 5f
     nop
2:
    lw $v0, 0x78($s0)
    lw $v1, 0x7C($s0)
    addiu $v0, $v0, 0x222
    sw $v0, 0x78($s0)
    slt $v0, $v1, $v0
    beq $v0, $zero, 5f
     li $v0, 0x1
    sw $v1, 0x78($s0)
    j 5f
     sb $v0, 0x84($s0)
3:
    lh $v0, 0x76($s0)
    bne $v0, $zero, 5f
     li $v0, 0x2
    j 5f
     sb $v0, 0x84($s0)
4:
    lw $v0, 0x80($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x80($s0)
    lw $v1, 0x80($s0)
    sra $v0, $v0, 16
    bgez $v1, 5f
     sb $v0, 0x3B($s0)
    jal TaskEnd
     sw $zero, 0x80($s0)
    j 6f
     nop
5:
    lhu $v0, 0x44($s0)
    lhu $a1, 0x48($s0)
    lhu $v1, 0x46($s0)
    lhu $a2, 0x4A($s0)
    addu $v0, $v0, $a1
    sh $v0, 0x44($s0)
    lbu $v0, 0x45($s0)
    addu $a0, $s0, $zero
    addu $v1, $v1, $a2
    sh $v1, 0x46($s0)
    lbu $v1, 0x47($s0)
    addiu $a1, $s0, 0x54
    li $a2, 0x20
    sh $v0, 0x44($s0)
    jal memcpy
     sh $v1, 0x46($s0)
    addu $a0, $s0, $zero
    lh $a2, 0x7A($s0)
    li $a1, 0x2000
    jal TurnScale
     li $a3, 0x2000
    lhu $a0, 0x74($s0)
    jal SlidingFadedAdd
     addu $a1, $s0, $zero
    lh $v0, 0x76($s0)
    blez $v0, 6f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x76($s0)
6:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B5794 GrowingLightFree
# WHAT IT DOES: Gives a growing light's memory back when its task ends.
# HOW: Frees the sheet, the pictures and the shapes.
# Entry: the light. Exit: nothing.
.section .text.GrowingLightFree, "ax", @progbits
.globl GrowingLightFree
GrowingLightFree:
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
