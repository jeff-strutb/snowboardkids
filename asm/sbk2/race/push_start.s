# The words that ask for START during a demo.

.set noreorder
.set noat
.set nomacro

# @routine 80040D80 PushStartInit
# WHAT IT DOES: Starts the words that ask for START.
# HOW: The plain ones need no files; the others load a sheet and letters and start to pulse.
# Entry: its work. Exit: nothing.
.section .text.PushStartInit, "ax", @progbits
.globl PushStartInit
PushStartInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lh $v0, 0xA($s0)
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(PushStartShowPlain)
    addiu $a0, $a0, %lo(PushStartShowPlain)
    sw $zero, 0x0($s0)
    j 2f
     sw $zero, 0x4($s0)
1:
    jal LettersLoad
     li $a0, 0x1
    jal CourseThingsLoadFirstSmall
     sw $v0, 0x4($s0)
    lui $a0, %hi(PushStartShowPulsing)
    addiu $a0, $a0, %lo(PushStartShowPulsing)
    sw $v0, 0x0($s0)
    li $v0, 0x80
    sh $v0, 0x10($s0)
    li $v0, -0x8
    sh $v0, 0x12($s0)
2:
    jal TaskSetStep
     nop
    lui $a0, %hi(PushStartFree)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(PushStartFree)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80040E00 PushStartShowPlain
# WHAT IT DOES: Shows PUSH START BUTTON in the plain letters.
# HOW: On for eight frames, off for eight.
# Entry: its work. Exit: nothing.
.section .text.PushStartShowPlain, "ax", @progbits
.globl PushStartShowPlain
PushStartShowPlain:
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    addiu $sp, $sp, -0x20
    andi $v0, $v0, 0x8
    beq $v0, $zero, 1f
     sw $ra, 0x18($sp)
    lh $v0, 0xC($a0)
    lh $a1, 0x8($a0)
    addu $a2, $zero, $zero
    sw $v0, 0x10($sp)
    lh $v0, 0xE($a0)
    lui $a3, %hi(D_8009E7AC)
    addiu $a3, $a3, %lo(D_8009E7AC)
    li $a0, -0x44
    jal SmallLettersShow
     sw $v0, 0x14($sp)
1:
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80040E4C PushStartShowPulsing
# WHAT IT DOES: Shows the words in the letters of the sheet, over a bar that pulses.
# HOW: The bar's alpha goes between 0x20 and 0x80 by 8 a frame.
# Entry: its work. Exit: nothing.
.section .text.PushStartShowPulsing, "ax", @progbits
.globl PushStartShowPulsing
PushStartShowPulsing:
    addiu $sp, $sp, -0x48
    sw $s0, 0x38($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s1, 0x3C($sp)
    lh $a3, 0x8($s0)
    li $s1, 0xFF
    sw $s1, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $zero, 0x18($sp)
    lbu $v0, 0xD($s0)
    sw $v0, 0x1C($sp)
    lbu $v0, 0xF($s0)
    sw $v0, 0x20($sp)
    lw $a0, 0x4($s0)
    lui $a1, %hi(push_start_letters)
    addiu $a1, $a1, %lo(push_start_letters)
    jal LettersWrite
     li $a2, -0x68
    lhu $v0, 0x10($s0)
    lhu $v1, 0x12($s0)
    addu $v0, $v0, $v1
    sh $v0, 0x10($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    li $v1, 0x20
    bne $v0, $v1, 1f
     li $v0, 0x8
    sh $v0, 0x12($s0)
1:
    lh $v1, 0x10($s0)
    li $v0, 0x80
    bne $v1, $v0, 2f
     li $v0, -0x8
    sh $v0, 0x12($s0)
2:
    lh $a2, 0x8($s0)
    li $v0, 0x2
    sw $v0, 0x10($sp)
    sw $zero, 0x14($sp)
    lbu $v1, 0x11($s0)
    li $v0, 0xC0
    sw $s1, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    sw $v0, 0x28($sp)
    sw $v1, 0x18($sp)
    lbu $v0, 0xD($s0)
    sw $v0, 0x2C($sp)
    lbu $v0, 0xF($s0)
    sw $v0, 0x30($sp)
    lw $a0, 0x0($s0)
    li $a1, -0x68
    jal WindowFrameDrawColour
     li $a3, 0xD
    lw $ra, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80040F34 PushStartFree
# WHAT IT DOES: Gives the files of the words back when they end.
# HOW: Two blocks; the plain words have none.
# Entry: its work. Exit: nothing.
.section .text.PushStartFree, "ax", @progbits
.globl PushStartFree
PushStartFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    lw $a0, 0x4($s0)
    jal BlockFree
     sw $v0, 0x0($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80040F6C PushStartMake
# WHAT IT DOES: Makes the words that ask for START.
# HOW: With optional set they are left out where the plain letters are wanted.
# Entry: whether they are optional, their height, the task's kind and id, the view, the layer. Exit: nothing.
.section .text.PushStartMake, "ax", @progbits
.globl PushStartMake
PushStartMake:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    lhu $s1, 0x32($sp)
    sw $s2, 0x18($sp)
    lhu $s2, 0x36($sp)
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sll $a0, $a0, 16
    beq $a0, $zero, 1f
     sw $ra, 0x1C($sp)
    lui $v0, %hi(pads_present)
    lbu $v0, %lo(pads_present)($v0)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 4f
     nop
1:
    lui $a0, %hi(PushStartInit)
    addiu $a0, $a0, %lo(PushStartInit)
    andi $a1, $a2, 0xFF
    andi $a2, $a3, 0xFF
    jal TaskStart
     li $a3, 0xC8
    addu $v1, $v0, $zero
    beq $v1, $zero, 4f
     nop
    lui $v0, %hi(pads_present)
    lbu $v0, %lo(pads_present)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 2f
     li $v0, 0x1
    j 3f
     sh $zero, 0xA($v1)
2:
    sh $v0, 0xA($v1)
3:
    sh $s0, 0x8($v1)
    sh $s1, 0xC($v1)
    sh $s2, 0xE($v1)
4:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
