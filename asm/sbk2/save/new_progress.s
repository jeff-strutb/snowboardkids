# The saved game as it is when a new one is begun.

.set noreorder
.set noat
.set nomacro

# @routine 800161F4 ProgressNew
# WHAT IT DOES: Makes a new game's progress.
# HOW: Clears all of it, opens the first course for the story and six for the other modes, and gives the first board of each of the three kinds.
# Entry: nothing. Exit: nothing.
.section .text.ProgressNew, "ax", @progbits
.globl ProgressNew
ProgressNew:
    addu $a0, $zero, $zero
1:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a0
    addiu $a0, $a0, 0x1
    sb $zero, 0x0($v0)
    slti $v0, $a0, 0x8
    bne $v0, $zero, 1b
     nop
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $a0, $zero, $zero
    sw $zero, 0x8($v0)
    sw $zero, 0xC($v0)
2:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a0
    sb $zero, 0x10($v0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a0
    addiu $a0, $a0, 0x1
    sb $zero, 0x20($v0)
    slti $v0, $a0, 0x10
    bne $v0, $zero, 2b
     li $a1, 0x5
    addu $a0, $zero, $zero
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    li $v0, 0x5
    sb $v0, 0x10($v1)
3:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a0
    sb $a1, 0x20($v0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a0
    addiu $a0, $a0, 0x1
    sb $a1, 0x24($v0)
    slti $v0, $a0, 0x3
    bne $v0, $zero, 3b
     nop
    addu $a0, $zero, $zero
4:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a0
    addiu $a0, $a0, 0x1
    sb $zero, 0x30($v0)
    slti $v0, $a0, 0x12
    bne $v0, $zero, 4b
     li $v0, 0x1
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    sb $v0, 0x30($v1)
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    li $v0, 0x2
    sb $v0, 0x33($v1)
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    addu $a0, $zero, $zero
    li $v0, 0x3
    sb $v0, 0x36($v1)
5:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a0
    addiu $a0, $a0, 0x1
    sb $zero, 0x42($v0)
    slti $v0, $a0, 0x9
    bne $v0, $zero, 5b
     nop
    addu $a0, $zero, $zero
6:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a0
    addiu $a0, $a0, 0x1
    sb $zero, 0x4B($v0)
    slti $v0, $a0, 0x3
    bne $v0, $zero, 6b
     nop
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    sb $zero, 0x4E($v0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    sb $zero, 0x4F($v0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    sb $zero, 0x50($v0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $a0, $zero, $zero
    sb $zero, 0x51($v0)
7:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a0
    addiu $a0, $a0, 0x1
    sb $zero, 0x52($v0)
    slti $v0, $a0, 0x8
    bne $v0, $zero, 7b
     nop
    jr $ra
     nop
