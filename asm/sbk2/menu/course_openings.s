# Which courses the story opens next.

.set noreorder
.set noat
.set nomacro

# @routine 80015254 CourseOpenNext
# WHAT IT DOES: Opens the courses that the races won so far have earned.
# HOW: Finds the first closed one of twelve. The first of each group of four needs all before it won, the last of a group the one before it won,
#      the others only that the one before has been run. Course 1 brings the three extra ones with it, and course 10 needs those too.
#      What is open is then marked as one that may be chosen outside the story.
# Entry: nothing. Exit: nothing.
.section .text.CourseOpenNext, "ax", @progbits
.globl CourseOpenNext
CourseOpenNext:
    addiu $sp, $sp, -0x8
    addu $v1, $zero, $zero
    lui $a0, %hi(saved_game)
    lw $a0, %lo(saved_game)($a0)
    addu $v0, $a0, $v1
1:
    lbu $v0, 0x10($v0)
    beql $v0, $zero, 2f
     addu $t0, $v1, $zero
    addiu $v1, $v1, 0x1
    slti $v0, $v1, 0xC
    bne $v0, $zero, 1b
     addu $v0, $a0, $v1
2:
    li $v0, 0xC
    beq $v1, $v0, 20f
     andi $a1, $t0, 0xFF
    li $v0, 0xA
    bne $a1, $v0, 7f
     addu $a2, $a1, $zero
    addu $a0, $zero, $zero
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    li $a1, 0x1
    addu $v0, $v1, $a0
3:
    lbu $v0, 0x10($v0)
    bne $v0, $a1, 4f
     andi $v0, $t0, 0xFF
    addiu $a0, $a0, 0x1
    slt $v0, $a0, $a2
    bne $v0, $zero, 3b
     addu $v0, $v1, $a0
    andi $v0, $t0, 0xFF
4:
    bne $a0, $v0, 17f
     addu $v1, $zero, $zero
    li $a0, 0xC
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    li $a1, 0x1
    addu $v0, $v1, $a0
5:
    lbu $v0, 0x10($v0)
    bne $v0, $a1, 6f
     li $v0, 0xF
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0xF
    bne $v0, $zero, 5b
     addu $v0, $v1, $a0
    li $v0, 0xF
6:
    bnel $a0, $v0, 17f
     addu $v1, $zero, $zero
    andi $v0, $t0, 0xFF
    addu $v0, $v1, $v0
    li $v1, 0x5
    j 16f
     sb $v1, 0x10($v0)
7:
    xori $v1, $a1, 0x4
    sltiu $v1, $v1, 0x1
    xori $v0, $a1, 0x8
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beql $v1, $zero, 11f
     xori $v1, $a1, 0x3
    beq $a1, $zero, 9f
     addu $a0, $zero, $zero
    lui $a2, %hi(saved_game)
    lw $a2, %lo(saved_game)($a2)
    li $a3, 0x1
    addu $v1, $a1, $zero
    addu $v0, $a2, $a0
8:
    lbu $v0, 0x10($v0)
    bne $v0, $a3, 10f
     andi $v0, $t0, 0xFF
    addiu $a0, $a0, 0x1
    slt $v0, $a0, $v1
    bne $v0, $zero, 8b
     addu $v0, $a2, $a0
9:
    andi $v0, $t0, 0xFF
10:
    bne $a0, $v0, 17f
     addu $v1, $zero, $zero
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    li $v1, 0x5
    addu $v0, $v0, $a0
    j 16f
     sb $v1, 0x10($v0)
11:
    sltiu $v1, $v1, 0x1
    xori $v0, $a1, 0x7
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bne $v1, $zero, 12f
     li $v0, 0xB
    bne $a1, $v0, 13f
     addiu $v0, $t0, -0x1
12:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $a0, $v0, $a1
    lbu $v1, 0xF($a0)
    li $v0, 0x1
    bne $v1, $v0, 17f
     addu $v1, $zero, $zero
    li $v0, 0x5
    j 17f
     sb $v0, 0x10($a0)
13:
    andi $v0, $v0, 0xFF
    sltiu $v0, $v0, 0x2
    xori $v1, $a1, 0x5
    sltiu $v1, $v1, 0x1
    or $v0, $v0, $v1
    bne $v0, $zero, 14f
     xori $v1, $a1, 0x6
    sltiu $v1, $v1, 0x1
    xori $v0, $a1, 0x9
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 17f
     addu $v1, $zero, $zero
14:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $a0, $v0, $a1
    lbu $v1, 0xF($a0)
    li $v0, 0x5
    beq $v1, $v0, 16f
     li $v0, 0x5
    sb $v0, 0x10($a0)
    li $v0, 0x1
    bne $a1, $v0, 17f
     addu $v1, $zero, $zero
    li $a0, 0xC
    li $v1, 0x5
15:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a0
    addiu $a0, $a0, 0x1
    sb $v1, 0x10($v0)
    slti $v0, $a0, 0xF
    bne $v0, $zero, 15b
     nop
16:
    addu $v1, $zero, $zero
17:
    li $a1, 0x1
18:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $a0, $v0, $v1
    lbu $v0, 0x10($a0)
    bnel $v0, $zero, 19f
     sb $a1, 0x20($a0)
19:
    addiu $v1, $v1, 0x1
    slti $v0, $v1, 0xF
    bne $v0, $zero, 18b
     nop
20:
    jr $ra
     addiu $sp, $sp, 0x8
