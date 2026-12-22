# Two flashes that fly off together, as in draw/twin_flash.c, but larger and
# four times as slow.

.set noreorder
.set noat
.set nomacro

# @routine 8000CE20 TwinGlowLoad
# WHAT IT DOES: Loads the slow flashes.
# HOW: Both are as bright, by chance from 0x70 to 0x8F.
# Entry: the task's work. Exit: nothing.
.section .text.TwinGlowLoad, "ax", @progbits
.globl TwinGlowLoad
TwinGlowLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x64                        # 0x00640000
    addiu $a0, $a0, 0x7F90
    lui $a1, 0x65                        # 0x00650000
    addiu $a1, $a1, -0x7610
    sw $ra, 0x14($sp)
    jal LoadPacked
     li $a2, 0xF18
    sw $v0, 0x0($s0)
    lui $v0, %hi(twin_glow_corners)
    addiu $v0, $v0, %lo(twin_glow_corners)
    jal RandomNext
     sw $v0, 0x4($s0)
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x70
    sb $v0, 0x1E($s0)
    lw $v0, 0x4($s0)
    lbu $v1, 0x1E($s0)
    lui $a0, %hi(TwinGlowEnd)
    addiu $a0, $a0, %lo(TwinGlowEnd)
    sh $zero, 0x50($s0)
    sw $v0, 0x24($s0)
    jal TaskSetEnd
     sb $v1, 0x3E($s0)
    lui $a0, %hi(TwinGlowUpdate)
    jal TaskRunStep
     addiu $a0, $a0, %lo(TwinGlowUpdate)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000CEA4 TwinGlowUpdate
# WHAT IT DOES: Shows the two slow flashes for twenty frames.
# HOW: A new picture every four frames; from the second frame on they move.
# Entry: the task's work. Exit: nothing.
.section .text.TwinGlowUpdate, "ax", @progbits
.globl TwinGlowUpdate
TwinGlowUpdate:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lh $a2, 0x50($s0)
    bgez $a2, 1f
     addiu $s1, $s0, 0x4
    addiu $a2, $a2, 0x3
1:
    lw $a1, 0x0($s0)
    addu $a0, $s1, $zero
    jal WorldPictureSetFrame
     sra $a2, $a2, 2
    lw $v0, 0x14($s0)
    lw $v1, 0x18($s0)
    lbu $a2, 0x1C($s0)
    lbu $a3, 0x1D($s0)
    addu $a0, $zero, $zero
    addu $a1, $s1, $zero
    sw $v0, 0x34($s0)
    sw $v1, 0x38($s0)
    sb $a2, 0x3C($s0)
    jal SmallFadedPictureShow
     sb $a3, 0x3D($s0)
    addu $a0, $zero, $zero
    jal SmallFadedPictureShow
     addiu $a1, $s0, 0x24
    lh $v0, 0x50($s0)
    beq $v0, $zero, 3f
     nop
    addu $a1, $zero, $zero
    addu $a0, $s0, $zero
2:
    lw $v0, 0x8($a0)
    lw $v1, 0x44($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x8($a0)
    lw $v0, 0xC($a0)
    lw $v1, 0x48($s0)
    addu $v0, $v0, $v1
    sw $v0, 0xC($a0)
    lw $v0, 0x10($a0)
    lw $v1, 0x4C($s0)
    addiu $a1, $a1, 0x1
    addu $v0, $v0, $v1
    sw $v0, 0x10($a0)
    slti $v0, $a1, 0x2
    bne $v0, $zero, 2b
     addiu $a0, $a0, 0x20
3:
    lhu $v0, 0x50($s0)
    li $v1, 0x14
    addiu $v0, $v0, 0x1
    sh $v0, 0x50($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 4f
     nop
    jal TaskEnd
     nop
4:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000CFA0 TwinGlowEnd
# WHAT IT DOES: Gives back the slow flashes' sheet.
# HOW: Hands it on.
# Entry: the task's work. Exit: nothing.
.section .text.TwinGlowEnd, "ax", @progbits
.globl TwinGlowEnd
TwinGlowEnd:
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

# @routine 8000CFCC TwinGlowMake
# WHAT IT DOES: Makes two slow flashes.
# HOW: They go at half the speed that is given.
# Entry: the two places, the speed. Exit: nothing.
.section .text.TwinGlowMake, "ax", @progbits
.globl TwinGlowMake
TwinGlowMake:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    lui $a0, %hi(TwinGlowLoad)
    addiu $a0, $a0, %lo(TwinGlowLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    sw $ra, 0x20($sp)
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
    sh $zero, 0x54($s0)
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
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28
