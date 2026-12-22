# The sign that drops down over a rider's head, changes, and goes up again.

.set noreorder
.set noat
.set nomacro

# @routine 80047EBC OverheadSignLoad
# WHAT IT DOES: Loads the sign's pictures.
# HOW: They come from the common picture file.
# Entry: the task. Exit: nothing.
.section .text.OverheadSignLoad, "ax", @progbits
.globl OverheadSignLoad
OverheadSignLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal CourseThingsLoadLargeFile
     addu $s0, $a0, $zero
    lui $a0, %hi(OverheadSignFree)
    addiu $a0, $a0, %lo(OverheadSignFree)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(OverheadSignBuild)
    jal TaskRunStep
     addiu $a0, $a0, %lo(OverheadSignBuild)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80047EFC OverheadSignBuild
# WHAT IT DOES: Puts the sign's three pieces together.
# HOW: Pictures 2, 3 and 4, each with corners of its own.
# Entry: the task. Exit: nothing.
.section .text.OverheadSignBuild, "ax", @progbits
.globl OverheadSignBuild
OverheadSignBuild:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addiu $a0, $s0, 0x4
    lw $a1, 0x0($s0)
    li $a2, 0x2
    jal WorldPictureSetFrame
     addu $s1, $v0, $zero
    lw $a1, 0x0($s0)
    addiu $a0, $s0, 0x24
    jal WorldPictureSetFrame
     li $a2, 0x3
    lw $a1, 0x0($s0)
    addiu $a0, $s0, 0x44
    jal WorldPictureSetFrame
     li $a2, 0x4
    lw $v0, 0x44($s1)
    addiu $v0, $v0, 0xC0
    sw $v0, 0x4($s0)
    lw $v0, 0x44($s1)
    addiu $v0, $v0, 0x100
    sw $v0, 0x24($s0)
    lw $v0, 0x44($s1)
    lui $a0, %hi(OverheadSignLower)
    addiu $a0, $a0, %lo(OverheadSignLower)
    sh $zero, 0x6A($s0)
    addiu $v0, $v0, 0x140
    jal TaskRunStep
     sw $v0, 0x44($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80047F90 OverheadSignLower
# WHAT IT DOES: The sign comes down over the rider.
# HOW: Its height follows a sine; in place its third piece changes to picture 5.
# Entry: the task. Exit: nothing.
.section .text.OverheadSignLower, "ax", @progbits
.globl OverheadSignLower
OverheadSignLower:
    addiu $sp, $sp, -0x28
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     li $v1, 0x800
    lhu $v0, 0x6A($s3)
    addiu $v0, $v0, 0x40
    sh $v0, 0x6A($s3)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 1f
     li $v0, 0x1E
    lw $a1, 0x0($s3)
    addiu $a0, $s3, 0x44
    li $a2, 0x5
    jal WorldPictureSetFrame
     sh $v0, 0x68($s3)
    lui $a0, %hi(OverheadSignHold)
    jal TaskSetStep
     addiu $a0, $a0, %lo(OverheadSignHold)
1:
    lh $a0, 0x6A($s3)
    jal Sine
     addu $s2, $zero, $zero
    li $v1, 0x2000
    subu $v1, $v1, $v0
    sll $v1, $v1, 10
    lui $v0, 0x19                        # 0x00190000
    addu $v1, $v1, $v0
    addu $a0, $s3, $zero
2:
    lw $v0, 0x64($s3)
    lw $v0, 0x434($v0)
    sw $v0, 0x8($a0)
    lw $v0, 0x64($s3)
    lw $v0, 0x438($v0)
    addu $v0, $v0, $v1
    sw $v0, 0xC($a0)
    lw $v0, 0x64($s3)
    lw $v0, 0x43C($v0)
    addiu $s2, $s2, 0x1
    sw $v0, 0x10($a0)
    slti $v0, $s2, 0x3
    bne $v0, $zero, 2b
     addiu $a0, $a0, 0x20
    addu $s2, $zero, $zero
    addu $s1, $zero, $zero
3:
    li $s0, 0x4
4:
    addu $a0, $s2, $zero
    jal WorldPictureShow
     addu $a1, $s3, $s0
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x3
    bne $v0, $zero, 4b
     addiu $s0, $s0, 0x20
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 3b
     addu $s1, $zero, $zero
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800480A8 OverheadSignHold
# WHAT IT DOES: The sign stays over the rider's head.
# HOW: Waits 30 frames, then its third piece goes back to picture 4.
# Entry: the task. Exit: nothing.
.section .text.OverheadSignHold, "ax", @progbits
.globl OverheadSignHold
OverheadSignHold:
    addiu $sp, $sp, -0x28
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     addu $s2, $zero, $zero
    lhu $v0, 0x68($s3)
    addiu $v0, $v0, -0x1
    sh $v0, 0x68($s3)
    sll $v0, $v0, 16
    bne $v0, $zero, 2f
     lui $a0, 0x19                        # 0x00190000
    lw $a1, 0x0($s3)
    addiu $a0, $s3, 0x44
    jal WorldPictureSetFrame
     li $a2, 0x4
    lui $a0, %hi(OverheadSignRaise)
    addiu $a0, $a0, %lo(OverheadSignRaise)
    jal TaskSetStep
     addu $s2, $zero, $zero
1:
    lui $a0, 0x19                        # 0x00190000
2:
    addu $v1, $s3, $zero
3:
    lw $v0, 0x64($s3)
    lw $v0, 0x434($v0)
    sw $v0, 0x8($v1)
    lw $v0, 0x64($s3)
    lw $v0, 0x438($v0)
    addu $v0, $v0, $a0
    sw $v0, 0xC($v1)
    lw $v0, 0x64($s3)
    lw $v0, 0x43C($v0)
    addiu $s2, $s2, 0x1
    sw $v0, 0x10($v1)
    slti $v0, $s2, 0x3
    bne $v0, $zero, 3b
     addiu $v1, $v1, 0x20
    addu $s2, $zero, $zero
    addu $s1, $zero, $zero
4:
    li $s0, 0x4
5:
    addu $a0, $s2, $zero
    jal WorldPictureShow
     addu $a1, $s3, $s0
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x3
    bne $v0, $zero, 5b
     addiu $s0, $s0, 0x20
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 4b
     addu $s1, $zero, $zero
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800481A0 OverheadSignRaise
# WHAT IT DOES: The sign goes up again and is gone.
# HOW: The sine runs back, over a longer way than it came.
# Entry: the task. Exit: nothing.
.section .text.OverheadSignRaise, "ax", @progbits
.globl OverheadSignRaise
OverheadSignRaise:
    addiu $sp, $sp, -0x28
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lhu $v0, 0x6A($s3)
    addiu $v0, $v0, -0x40
    sh $v0, 0x6A($s3)
    sll $v0, $v0, 16
    bne $v0, $zero, 1f
     nop
    jal TaskEnd
     nop
1:
    lh $a0, 0x6A($s3)
    jal Sine
     addu $s2, $zero, $zero
    li $v1, 0x2000
    subu $v1, $v1, $v0
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 8
    lui $v1, 0x19                        # 0x00190000
    addu $a0, $v0, $v1
    addu $v1, $s3, $zero
2:
    lw $v0, 0x64($s3)
    lw $v0, 0x434($v0)
    sw $v0, 0x8($v1)
    lw $v0, 0x64($s3)
    lw $v0, 0x438($v0)
    addu $v0, $v0, $a0
    sw $v0, 0xC($v1)
    lw $v0, 0x64($s3)
    lw $v0, 0x43C($v0)
    addiu $s2, $s2, 0x1
    sw $v0, 0x10($v1)
    slti $v0, $s2, 0x3
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x20
    addu $s2, $zero, $zero
    addu $s1, $zero, $zero
3:
    li $s0, 0x4
4:
    addu $a0, $s2, $zero
    jal WorldPictureShow
     addu $a1, $s3, $s0
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x3
    bne $v0, $zero, 4b
     addiu $s0, $s0, 0x20
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 3b
     addu $s1, $zero, $zero
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800482A4 OverheadSignFree
# WHAT IT DOES: Gives back the sign's pictures.
# HOW: Frees the file.
# Entry: the task. Exit: nothing.
.section .text.OverheadSignFree, "ax", @progbits
.globl OverheadSignFree
OverheadSignFree:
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

# @routine 800482D0 OverheadSignMake
# WHAT IT DOES: Hangs the sign over a rider.
# HOW: Makes its task.
# Entry: the rider. Exit: nothing.
.section .text.OverheadSignMake, "ax", @progbits
.globl OverheadSignMake
OverheadSignMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(OverheadSignLoad)
    addiu $a0, $a0, %lo(OverheadSignLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xD4
    bnel $v0, $zero, 1f
     sw $s0, 0x64($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
