# Two flashes that fly off together from two places: a short one of five
# frames.

.set noreorder
.set noat
.set nomacro

# @routine 8000CAF0 TwinFlashLoad
# WHAT IT DOES: Loads the flashes.
# HOW: The corners are chosen by the kind; both are as bright, by chance from 0x70 to 0x8F.
# Entry: the task's work. Exit: nothing.
.section .text.TwinFlashLoad, "ax", @progbits
.globl TwinFlashLoad
TwinFlashLoad:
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
    lui $a0, 0x4A                        # 0x004A0000
    addiu $a0, $a0, -0x4BE0
    lui $a1, 0x4A                        # 0x004A0000
    addiu $a1, $a1, -0x4B00
    li $a2, 0x240
    jal LoadPacked
     sw $v0, 0x0($s0)
    lh $v1, 0x56($s0)
    sw $v0, 0x4($s0)
    sll $v1, $v1, 6
    addu $v0, $v0, $v1
    jal RandomNext
     sw $v0, 0x8($s0)
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x70
    sb $v0, 0x22($s0)
    lw $v0, 0x8($s0)
    lbu $v1, 0x22($s0)
    lui $a0, %hi(TwinFlashEnd)
    addiu $a0, $a0, %lo(TwinFlashEnd)
    sh $zero, 0x54($s0)
    sw $v0, 0x28($s0)
    jal TaskSetEnd
     sb $v1, 0x42($s0)
    lui $a0, %hi(TwinFlashUpdate)
    jal TaskRunStep
     addiu $a0, $a0, %lo(TwinFlashUpdate)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000CB94 TwinFlashUpdate
# WHAT IT DOES: Shows the two flashes for five frames.
# HOW: A new picture in each frame; from the second one on they move.
# Entry: the task's work. Exit: nothing.
.section .text.TwinFlashUpdate, "ax", @progbits
.globl TwinFlashUpdate
TwinFlashUpdate:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $a1, 0x0($s1)
    lh $a2, 0x54($s1)
    addiu $s0, $s1, 0x8
    jal WorldPictureSetFrame
     addu $a0, $s0, $zero
    lw $v0, 0x18($s1)
    lw $v1, 0x1C($s1)
    lbu $a2, 0x20($s1)
    lbu $a3, 0x21($s1)
    addu $a0, $zero, $zero
    addu $a1, $s0, $zero
    sw $v0, 0x38($s1)
    sw $v1, 0x3C($s1)
    sb $a2, 0x40($s1)
    jal SmallFadedPictureShow
     sb $a3, 0x41($s1)
    addu $a0, $zero, $zero
    jal SmallFadedPictureShow
     addiu $a1, $s1, 0x28
    lh $v0, 0x54($s1)
    beq $v0, $zero, 2f
     nop
    addu $a1, $zero, $zero
    addu $a0, $s1, $zero
1:
    lw $v0, 0xC($a0)
    lw $v1, 0x48($s1)
    addu $v0, $v0, $v1
    sw $v0, 0xC($a0)
    lw $v0, 0x10($a0)
    lw $v1, 0x4C($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x10($a0)
    lw $v0, 0x14($a0)
    lw $v1, 0x50($s1)
    addiu $a1, $a1, 0x1
    addu $v0, $v0, $v1
    sw $v0, 0x14($a0)
    slti $v0, $a1, 0x2
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x20
2:
    lhu $v0, 0x54($s1)
    li $v1, 0x5
    addiu $v0, $v0, 0x1
    sh $v0, 0x54($s1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 3f
     nop
    jal TaskEnd
     nop
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000CC84 TwinFlashEnd
# WHAT IT DOES: Gives back the flashes' files.
# HOW: The corners, then the sheet.
# Entry: the task's work. Exit: nothing.
.section .text.TwinFlashEnd, "ax", @progbits
.globl TwinFlashEnd
TwinFlashEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0x0($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000CCBC TwinFlashMake
# WHAT IT DOES: Makes two flashes.
# HOW: They go at half the speed that is given.
# Entry: the two places, the speed, the kind. Exit: nothing.
.section .text.TwinFlashMake, "ax", @progbits
.globl TwinFlashMake
TwinFlashMake:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    sw $s4, 0x20($sp)
    addu $s4, $a3, $zero
    lui $a0, %hi(TwinFlashLoad)
    addiu $a0, $a0, %lo(TwinFlashLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    sw $ra, 0x24($sp)
    jal TaskStart
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addiu $a0, $s0, 0xC
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0xC
    addiu $a0, $s0, 0x2C
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0xC
    sh $s4, 0x56($s0)
    lw $v0, 0x0($s1)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x48($s0)
    lw $v0, 0x4($s1)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x4C($s0)
    lw $v0, 0x8($s1)
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $v0, 0x50($s0)
1:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000CD88 FlashSheetLoad
# WHAT IT DOES: Loads the flashes' sheet ahead, for a figure that will need it.
# HOW: The same file is not loaded twice.
# Entry: nothing. Exit: the sheet.
.section .text.FlashSheetLoad, "ax", @progbits
.globl FlashSheetLoad
FlashSheetLoad:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, 0x64                        # 0x00640000
    addiu $a0, $a0, 0x7F90
    lui $a1, 0x65                        # 0x00650000
    addiu $a1, $a1, -0x7610
    jal LoadPacked
     li $a2, 0xF18
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000CDB4 FlashCornersLoad
# WHAT IT DOES: Loads the flashes' corners ahead, for a figure that will need them.
# HOW: The same file is not loaded twice.
# Entry: nothing. Exit: the corners.
.section .text.FlashCornersLoad, "ax", @progbits
.globl FlashCornersLoad
FlashCornersLoad:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, 0x4A                        # 0x004A0000
    addiu $a0, $a0, -0x4BE0
    lui $a1, 0x4A                        # 0x004A0000
    addiu $a1, $a1, -0x4B00
    jal LoadPacked
     li $a2, 0x240
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000CDE0 FlashSheetFree
# WHAT IT DOES: Gives back the sheet of FlashSheetLoad.
# HOW: Hands it on.
# Entry: the sheet. Exit: NULL, to be stored in its place.
.section .text.FlashSheetFree, "ax", @progbits
.globl FlashSheetFree
FlashSheetFree:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal BlockFree
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000CDFC FlashCornersFree
# WHAT IT DOES: Gives back the corners of FlashCornersLoad.
# HOW: Hands them on.
# Entry: the corners. Exit: NULL, to be stored in their place.
.section .text.FlashCornersFree, "ax", @progbits
.globl FlashCornersFree
FlashCornersFree:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal BlockFree
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
