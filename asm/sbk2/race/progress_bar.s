# The bar at the edge of the screen on which small heads show how far each
# rider has come.

.set noreorder
.set noat
.set nomacro

# @routine 8004CDC0 ProgressBarInit
# WHAT IT DOES: Starts the bar that shows how far each rider has come.
# HOW: Puts it at the edge, or in the middle when there are more than two views, and loads a head for each rider.
# Entry: the bar. Exit: nothing.
.section .text.ProgressBarInit, "ax", @progbits
.globl ProgressBarInit
ProgressBarInit:
    addiu $sp, $sp, -0x30
    sw $s3, 0x24($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    jal EffectPicturesLoad
     addu $s4, $v0, $zero
    sw $v0, 0x4($s3)
    li $v0, 0x1
    sh $v0, 0x8($s3)
    lbu $v0, 0x5F($s4)
    sltiu $v0, $v0, 0x3
    beql $v0, $zero, 1f
     li $v0, -0x4
    li $v0, 0x78
1:
    sh $v0, 0x0($s3)
    li $v0, -0x48
    sh $v0, 0x2($s3)
    li $s1, 0x3
    addiu $v0, $s3, 0x3C
2:
    sw $zero, 0x10($v0)
    addiu $s1, $s1, -0x1
    bgez $s1, 2b
     addiu $v0, $v0, -0x14
    lbu $v0, 0x5E($s4)
    blez $v0, 4f
     addu $s1, $zero, $zero
    addu $s0, $s3, $zero
    addu $s2, $zero, $zero
3:
    lw $v0, 0x10($s4)
    addu $v0, $s2, $v0
    lbu $a0, 0xBB9($v0)
    jal TaskFileLoad
     addiu $s1, $s1, 0x1
    sw $v0, 0x10($s0)
    lhu $v0, 0x0($s3)
    sb $zero, 0x18($s0)
    sb $zero, 0x19($s0)
    sb $zero, 0x1A($s0)
    sh $zero, 0x1C($s0)
    addiu $v0, $v0, -0x4
    sh $v0, 0xC($s0)
    lbu $v0, 0x5E($s4)
    addiu $s2, $s2, 0xBE8
    slt $v0, $s1, $v0
    bne $v0, $zero, 3b
     addiu $s0, $s0, 0x14
4:
    lui $a0, %hi(ProgressBarEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(ProgressBarEnd)
    lui $a0, %hi(ProgressBarRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ProgressBarRun)
    lw $ra, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8004CEC4 ProgressBarRun
# WHAT IT DOES: Moves the heads down the bar and draws them.
# HOW: A head goes to where its rider is by at most four points a frame. When the rider falls the head falls over in two steps, and gets up again the same way.
# Entry: the bar. Exit: nothing.
.section .text.ProgressBarRun, "ax", @progbits
.globl ProgressBarRun
ProgressBarRun:
    addiu $sp, $sp, -0x40
    sw $s2, 0x30($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s1, 0x2C($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    addu $s1, $v0, $zero
    lbu $v0, 0x5E($s1)
    blez $v0, 12f
     addu $s0, $zero, $zero
    li $s4, 0x1
    li $s3, 0x2
    addu $v0, $s1, $s0
1:
    lbu $a1, 0x64($v0)
    lw $a0, 0x10($s1)
    sll $v1, $a1, 1
    addu $v1, $v1, $a1
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a2, $a0, $v0
    lh $v0, 0xB98($a2)
    li $v1, 0x2000
    subu $v1, $v1, $v0
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    subu $v0, $v0, $v1
    sll $v1, $v0, 2
    sll $v0, $a1, 2
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xC
    bgez $v1, 2f
     addu $a3, $s2, $v0
    addiu $v1, $v1, 0x1FFF
2:
    lh $v0, 0x10($a3)
    sra $v1, $v1, 13
    subu $v1, $v1, $v0
    addu $a1, $v0, $zero
    slti $v0, $v1, -0x4
    bnel $v0, $zero, 3f
     li $v1, -0x4
3:
    slti $v0, $v1, 0x5
    beql $v0, $zero, 4f
     li $v1, 0x4
4:
    lb $a0, 0xD($a3)
    addu $v0, $a1, $v1
    sh $v0, 0x10($a3)
    beq $a0, $s4, 7f
     addu $v1, $a0, $zero
    slti $v0, $a0, 0x2
    beq $v0, $zero, 5f
     nop
    beq $a0, $zero, 6f
     nop
    j 10f
     nop
5:
    beq $a0, $s3, 8f
     li $v0, 0x3
    beq $a0, $v0, 9f
     nop
    j 10f
     nop
6:
    lw $v0, 0xB88($a2)
    andi $v0, $v0, 0x10
    beq $v0, $zero, 10f
     addiu $v0, $v1, 0x1
    sb $v0, 0xD($a3)
7:
    lbu $v0, 0xC($a3)
    addiu $v0, $v0, 0x1
    sb $v0, 0xC($a3)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    bne $v0, $s3, 10f
     nop
    lbu $v0, 0xD($a3)
    addiu $v0, $v0, 0x1
    j 10f
     sb $v0, 0xD($a3)
8:
    lw $v0, 0xB88($a2)
    andi $v0, $v0, 0x10
    bne $v0, $zero, 10f
     addiu $v0, $v1, 0x1
    sb $v0, 0xD($a3)
9:
    lbu $v0, 0xC($a3)
    addiu $v0, $v0, -0x1
    sb $v0, 0xC($a3)
    sll $v0, $v0, 24
    beql $v0, $zero, 10f
     sb $zero, 0xD($a3)
10:
    lbu $v1, 0xC($a3)
    lhu $v0, 0x10($a3)
    lhu $a0, 0x2($s2)
    sll $v1, $v1, 24
    sra $v1, $v1, 24
    addu $v0, $v0, $a0
    addiu $v0, $v0, -0x4
    sh $v0, 0x2($a3)
    sh $v1, 0x8($a3)
    lbu $v0, 0xBCF($a2)
    beql $v0, $zero, 11f
     sb $zero, 0xA($a3)
    sb $s4, 0xA($a3)
11:
    li $a0, 0xC
    lui $a2, %hi(SheetSpriteDrawPalette)
    addiu $a2, $a2, %lo(SheetSpriteDrawPalette)
    jal DrawAdd
     addu $a1, $zero, $zero
    lbu $v0, 0x5E($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     addu $v0, $s1, $s0
12:
    li $a0, 0xC
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s2, $zero
    lw $ra, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8004D0D0 ProgressBarEnd
# WHAT IT DOES: Ends the bar that shows how far each rider has come.
# HOW: Gives the heads and the bar's picture back.
# Entry: the bar. Exit: nothing.
.section .text.ProgressBarEnd, "ax", @progbits
.globl ProgressBarEnd
ProgressBarEnd:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $zero, $zero
    sw $s0, 0x10($sp)
    addu $s0, $s2, $zero
    sw $ra, 0x1C($sp)
1:
    lw $a0, 0x10($s0)
    jal BlockFree
     addiu $s1, $s1, 0x1
    sw $v0, 0x10($s0)
    slti $v0, $s1, 0x4
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x14
    lw $a0, 0x4($s2)
    jal BlockFree
     nop
    sw $v0, 0x4($s2)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
