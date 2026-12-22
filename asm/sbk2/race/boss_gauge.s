# The row of ten marks that shows how much the second rider, the boss of the
# race, can still take.

.set noreorder
.set noat
.set nomacro

# @routine 8004E8BC BossGaugeInit
# WHAT IT DOES: Starts the boss's gauge.
# HOW: Reads the number from the second rider and gives all marks one sheet.
# Entry: the gauge, its character already set. Exit: nothing.
.section .text.BossGaugeInit, "ax", @progbits
.globl BossGaugeInit
BossGaugeInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $v0, 0x10($v0)
    lh $a0, 0x78($s0)
    lbu $v0, 0x17C3($v0)
    sh $zero, 0x7C($s0)
    jal TaskFileLoad
     sh $v0, 0x7A($s0)
    addu $a0, $zero, $zero
    li $a1, 0x58
    addu $v1, $s0, $zero
    sw $v0, 0x4($s0)
1:
    lw $v0, 0x4($s0)
    addiu $a0, $a0, 0x1
    sh $zero, 0x8($v1)
    sh $a1, 0x2($v1)
    sw $v0, 0x4($v1)
    slti $v0, $a0, 0xA
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0xC
    lui $a0, %hi(BossGaugeEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(BossGaugeEnd)
    lui $a0, %hi(BossGaugeRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BossGaugeRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004E940 BossGaugeRun
# WHAT IT DOES: Draws the boss's gauge and brings it to the boss's number.
# HOW: It falls by one a frame, and grows by one every five frames. The marks go from right to left.
# Entry: the gauge. Exit: nothing.
.section .text.BossGaugeRun, "ax", @progbits
.globl BossGaugeRun
BossGaugeRun:
    addiu $sp, $sp, -0x38
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lw $v0, 0x10($v0)
    lh $v1, 0x7A($s2)
    lbu $v0, 0x17C3($v0)
    subu $s1, $v0, $v1
    beq $s1, $zero, 4f
     li $s3, 0x40
    bgez $s1, 1f
     addiu $v0, $v1, -0x1
    sh $v0, 0x7A($s2)
    j 4f
     sh $zero, 0x7C($s2)
1:
    lh $v0, 0x7C($s2)
    bne $v0, $zero, 2f
     addu $a0, $v0, $zero
    addiu $v0, $v1, 0x1
    sh $v0, 0x7A($s2)
    j 3f
     li $v0, 0x4
2:
    addiu $v0, $a0, -0x1
3:
    sh $v0, 0x7C($s2)
    li $s3, 0x40
4:
    addu $s1, $zero, $zero
    li $s4, 0x2
    addu $s0, $s2, $zero
5:
    lh $v0, 0x7A($s2)
    slt $v0, $s1, $v0
    bnel $v0, $zero, 6f
     sh $zero, 0x8($s0)
    sh $s4, 0x8($s0)
6:
    sh $s3, 0x0($s0)
    addiu $s3, $s3, -0x10
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0xA
    bne $v0, $zero, 5b
     addiu $s0, $s0, 0xC
    lw $ra, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8004EA28 BossGaugeEnd
# WHAT IT DOES: Ends the boss's gauge.
# HOW: Gives the sheet back.
# Entry: the gauge. Exit: nothing.
.section .text.BossGaugeEnd, "ax", @progbits
.globl BossGaugeEnd
BossGaugeEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
