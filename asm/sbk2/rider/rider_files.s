# What a rider needs from the ROM: loaded before a race and given back after it.

.set noreorder
.set noat
.set nomacro

# @routine 820B99E0 RiderFilesLoad
# WHAT IT DOES: Loads the files of a rider: his body, his board and their pictures.
# HOW: By who he is, his clothes, his board and its colour; those who can be chosen have two more. A computer rider gets the lines he is to
#   ride on this course, and one more file goes by replay_number when input_kind asks for it.
# Entry: the rider. Exit: nothing; the files in the rider.
.section .text.RiderFilesLoad, "ax", @progbits
.globl RiderFilesLoad
RiderFilesLoad:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lbu $a0, 0xBB9($s0)
    lbu $a1, 0xBBA($s0)
    jal RiderModelsLoad
     addu $s1, $v0, $zero
    lbu $a0, 0xBB9($s0)
    lbu $a1, 0xBBA($s0)
    jal RiderPicturesLoad
     sw $v0, 0x4($s0)
    lbu $a0, 0xBB9($s0)
    jal RiderMotionsLoad
     sw $v0, 0x8($s0)
    lbu $a0, 0xBB9($s0)
    sw $v0, 0x0($s0)
    sltiu $v0, $a0, 0x6
    beq $v0, $zero, 1f
     nop
    jal FaceModelsLoad
     lbu $a1, 0xBBA($s0)
    lbu $a0, 0xBB9($s0)
    lbu $a1, 0xBBA($s0)
    jal FacePicturesLoad
     sw $v0, 0x20($s0)
    sw $v0, 0x24($s0)
1:
    jal BoardModelLoad
     lbu $a0, 0xBBB($s0)
    lbu $a0, 0xBBB($s0)
    jal BoardPicturesLoad
     sw $v0, 0xC($s0)
    lbu $v1, 0xBBB($s0)
    sltiu $v1, $v1, 0x9
    beq $v1, $zero, 2f
     sw $v0, 0x10($s0)
    lbu $a0, 0xBBC($s0)
    jal BoardPaintLoad
     nop
    j 3f
     sw $v0, 0x14($s0)
2:
    sw $zero, 0x14($s0)
3:
    jal EffectPicturesLoad
     nop
    lbu $v1, 0xBC7($s0)
    beq $v1, $zero, 4f
     sw $v0, 0x18($s0)
    lbu $a0, 0x5C($s1)
    jal CourseRiderFileLoad
     nop
    sw $v0, 0x1C($s0)
4:
    lbu $v0, 0xBE3($s0)
    beq $v0, $zero, 5f
     nop
    jal RiderExtraFileLoad
     lbu $a0, 0xBE4($s0)
    sw $v0, 0x2C($s0)
5:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 820B9AE0 RiderFilesFree
# WHAT IT DOES: Gives a rider's files back.
# HOW: One after the other; those never loaded are 0, which is allowed.
# Entry: the rider. Exit: nothing.
.section .text.RiderFilesFree, "ax", @progbits
.globl RiderFilesFree
RiderFilesFree:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x34($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0x8($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    lw $a0, 0x0($s0)
    jal BlockFree
     sw $v0, 0x8($s0)
    lw $a0, 0x20($s0)
    jal BlockFree
     sw $v0, 0x0($s0)
    lw $a0, 0x24($s0)
    jal BlockFree
     sw $v0, 0x20($s0)
    lw $a0, 0xC($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    lw $a0, 0x10($s0)
    jal BlockFree
     sw $v0, 0xC($s0)
    lw $a0, 0x14($s0)
    jal BlockFree
     sw $v0, 0x10($s0)
    lw $a0, 0x18($s0)
    jal BlockFree
     sw $v0, 0x14($s0)
    lw $a0, 0x1C($s0)
    jal BlockFree
     sw $v0, 0x18($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x1C($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38
