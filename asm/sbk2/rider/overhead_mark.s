# The mark that shows over a rider somebody has an eye on.

.set noreorder
.set noat
.set nomacro

# @routine 800407E0 OverheadMarkInit
# WHAT IT DOES: Starts the mark over a rider.
# HOW: Loads its sheet and takes its corners from the race's file.
# Entry: its work. Exit: nothing.
.section .text.OverheadMarkInit, "ax", @progbits
.globl OverheadMarkInit
OverheadMarkInit:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    jal EffectPicturesLoad
     addu $s0, $v0, $zero
    sw $v0, 0x0($s1)
    lw $v0, 0x44($s0)
    lui $a0, %hi(OverheadMarkFree)
    addiu $a0, $a0, %lo(OverheadMarkFree)
    addiu $v0, $v0, 0x1380
    jal TaskSetEnd
     sw $v0, 0x4($s1)
    lui $a0, %hi(OverheadMarkWait)
    jal TaskRunStep
     addiu $a0, $a0, %lo(OverheadMarkWait)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004083C OverheadMarkWait
# WHAT IT DOES: Waits until the rider is to be marked.
# HOW: warnings says so.
# Entry: its work. Exit: nothing.
.section .text.OverheadMarkWait, "ax", @progbits
.globl OverheadMarkWait
OverheadMarkWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lw $v0, 0x24($a0)
    lbu $v0, 0xBDE($v0)
    beq $v0, $zero, 1f
     li $v0, 0x6
    sw $v0, 0x38($a0)
    lui $a0, %hi(OverheadMarkShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(OverheadMarkShow)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80040870 OverheadMarkShow
# WHAT IT DOES: Shows the mark over the rider, in the rider's own view.
# HOW: It stays six frames after warnings is clear again. With 2 or more in it the mark changes its colour every frame.
# Entry: its work. Exit: nothing.
.section .text.OverheadMarkShow, "ax", @progbits
.globl OverheadMarkShow
OverheadMarkShow:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x24($s1)
    lbu $v0, 0xBDE($v0)
    bne $v0, $zero, 1f
     li $v0, 0x6
    lw $v0, 0x38($s1)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 2f
     sw $v0, 0x38($s1)
    lui $a0, %hi(OverheadMarkWait)
    jal TaskSetStep
     addiu $a0, $a0, %lo(OverheadMarkWait)
    j 5f
     nop
1:
    sw $v0, 0x38($s1)
2:
    lw $a1, 0x24($s1)
    lui $a0, %hi(overhead_mark_offset)
    addiu $a0, $a0, %lo(overhead_mark_offset)
    addiu $a2, $s1, 0x8
    jal PointThroughXform
     addiu $a1, $a1, 0x9F0
    lw $v0, 0x24($s1)
    lbu $v0, 0xBDE($v0)
    sltiu $v0, $v0, 0x2
    bne $v0, $zero, 3f
     addiu $s0, $s1, 0x4
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 3f
     addu $a0, $s0, $zero
    lw $a1, 0x0($s1)
    li $a2, 0x60
    j 4f
     li $a3, 0x14
3:
    addu $a0, $s0, $zero
    lw $a1, 0x0($s1)
    li $a2, 0x60
    li $a3, 0x13
4:
    jal WorldPictureSetFrameColours
     nop
    lw $v0, 0x24($s1)
    lbu $a0, 0xBB8($v0)
    jal WorldPictureShow
     addu $a1, $s0, $zero
5:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80040948 OverheadMarkFree
# WHAT IT DOES: Gives the mark's sheet back when it ends.
# HOW: One block.
# Entry: its work. Exit: nothing.
.section .text.OverheadMarkFree, "ax", @progbits
.globl OverheadMarkFree
OverheadMarkFree:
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

# @routine 80040974 OverheadMarkMake
# WHAT IT DOES: Makes the mark over a rider.
# HOW: A task of kind 0.
# Entry: the rider. Exit: nothing.
.section .text.OverheadMarkMake, "ax", @progbits
.globl OverheadMarkMake
OverheadMarkMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(OverheadMarkInit)
    addiu $a0, $a0, %lo(OverheadMarkInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xF0
    bnel $v0, $zero, 1f
     sw $s0, 0x24($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
