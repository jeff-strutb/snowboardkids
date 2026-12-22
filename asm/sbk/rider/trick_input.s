# What trick a rider asks for: the way the stick points as he leaves the
# ground, or one of his character's runs of turns of the stick.

.set noreorder
.set noat
.set nomacro

# @routine 800831C0 TrickRunFollow
# WHAT IT DOES: Follows one run of turns of the stick for a rider.
# HOW: Waits for the step's way, then for the stick to leave it, then goes to
#   the next step. A wrong way starts it again.
# Entry: run, its steps; the rider; slot, where he keeps his place in it.
#   Exit: the trick when the run is done, else 0.
.section .text.TrickRunFollow, "ax", @progbits
.globl TrickRunFollow
TrickRunFollow:
    sll $t6, $a2, 16
    sra $t7, $t6, 16
    sw $a2, 0x8($sp)
    sll $t1, $t7, 1
    lw $v0, 0x84($a1)
    addu $a3, $a1, $t1
    lh $t0, 0x2A8($a3)
    lui $at, 0xF                         # 0x000F0000
    and $t8, $v0, $at
    srl $v0, $t8, 16
    beq $t0, $zero, 1f
     move $v1, $t0
    li $at, 0x1
    beq $v1, $at, 4f
     nop
    b 7f
     move $v0, $zero
1:
    lh $t2, 0x2B4($a3)
    nop
    sll $t3, $t2, 2
    addu $v1, $a0, $t3
    lh $t4, 0x0($v1)
    nop
    beq $v0, $t4, 2f
     nop
    sh $zero, 0x2B4($a3)
    jr $ra
     move $v0, $zero
2:
    lh $a1, 0x2($v1)
    addiu $t5, $t0, 0x1
    beq $a1, $zero, 3f
     nop
    jr $ra
     move $v0, $a1
3:
    sh $t5, 0x2A8($a3)
4:
    lh $v1, 0x2B4($a3)
    nop
    sll $t6, $v1, 2
    addu $t7, $a0, $t6
    lh $t8, 0x0($t7)
    nop
    bne $v0, $t8, 5f
     nop
    jr $ra
     move $v0, $zero
5:
    bne $v0, $zero, 6f
     addiu $t9, $v1, 0x1
    jr $ra
     move $v0, $zero
6:
    sh $zero, 0x2A8($a3)
    sh $t9, 0x2B4($a3)
    move $v0, $zero
7:
    jr $ra
     nop

# @routine 80083298 TrickRunsClear
# WHAT IT DOES: Forgets every run of the stick a rider has begun.
# HOW: Clears the six places and the six marks.
# Entry: the rider. Exit: nothing.
.section .text.TrickRunsClear, "ax", @progbits
.globl TrickRunsClear
TrickRunsClear:
    sh $zero, 0x2A8($a0)
    sh $zero, 0x2AA($a0)
    sh $zero, 0x2AC($a0)
    sh $zero, 0x2AE($a0)
    sh $zero, 0x2B0($a0)
    sh $zero, 0x2B2($a0)
    sh $zero, 0x2B4($a0)
    sh $zero, 0x2B6($a0)
    sh $zero, 0x2B8($a0)
    sh $zero, 0x2BA($a0)
    sh $zero, 0x2BC($a0)
    jr $ra
     sh $zero, 0x2BE($a0)

# @routine 800832CC TrickInputRead
# WHAT IT DOES: Says which trick a rider asks for this frame.
# HOW: A computer rider draws one. For a player the stick's way gives 1 to 8,
#   then the character's runs are followed, and a finished one goes before it.
# Entry: the rider. Exit: the trick, 0 for none.
# @table 800E1850 TrickInputRead_table
.section .text.TrickInputRead, "ax", @progbits
.globl TrickInputRead
TrickInputRead:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lbu $t6, 0x4($a0)
    move $s0, $a0
    beq $t6, $zero, 1f
     move $v1, $zero
    jal RandomDraw
     nop
    lb $t7, 0x527($s0)
    nop
    and $v1, $v0, $t7
    b 40f
     move $v0, $v1
1:
    lb $a0, 0x91($s0)
    nop
    slti $at, $a0, 0x1E
    bne $at, $zero, 2f
     slti $at, $a0, -0x1D
    li $v1, 0x1
    slti $at, $a0, -0x1D
2:
    beq $at, $zero, 3f
     nop
    li $v1, 0x2
3:
    lb $v0, 0x90($s0)
    nop
    slti $at, $v0, 0x1E
    bne $at, $zero, 4f
     slti $at, $v0, -0x1D
    li $v1, 0x3
    slti $at, $v0, -0x1D
4:
    beq $at, $zero, 5f
     slti $at, $v0, 0x1A
    li $v1, 0x4
    slti $at, $v0, 0x1A
5:
    bne $at, $zero, 6f
     slti $at, $a0, 0x1A
    bne $at, $zero, 7f
     slti $at, $v0, -0x19
    li $v1, 0x5
6:
    slti $at, $v0, -0x19
7:
    beq $at, $zero, 8f
     slti $at, $a0, 0x1A
    bne $at, $zero, 9f
     slti $at, $v0, 0x1A
    li $v1, 0x6
8:
    slti $at, $v0, 0x1A
9:
    bne $at, $zero, 10f
     slti $at, $a0, -0x19
    beq $at, $zero, 11f
     slti $at, $v0, -0x19
    li $v1, 0x7
10:
    slti $at, $v0, -0x19
11:
    beq $at, $zero, 12f
     slti $at, $a0, -0x19
    beq $at, $zero, 12f
     nop
    li $v1, 0x8
12:
    lbu $t8, 0x10($s0)
    nop
    sltiu $at, $t8, 0x6
    beq $at, $zero, 39f
     sll $t8, $t8, 2
    lui $at, %hi(TrickInputRead_table)
    addu $at, $at, $t8
    lw $t8, %lo(TrickInputRead_table)($at)
    nop
    jr $t8
     nop
13:
    lui $a0, %hi(stick_run_character_0_trick_9)
    addiu $a0, $a0, %lo(stick_run_character_0_trick_9)
    move $a1, $s0
    move $a2, $zero
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 14f
     lui $a0, %hi(stick_run_character_0_trick_18)
    move $v1, $v0
14:
    addiu $a0, $a0, %lo(stick_run_character_0_trick_18)
    move $a1, $s0
    li $a2, 0x1
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 15f
     lui $a0, %hi(stick_run_character_0_trick_19)
    move $v1, $v0
15:
    addiu $a0, $a0, %lo(stick_run_character_0_trick_19)
    move $a1, $s0
    li $a2, 0x2
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 16f
     lui $a0, %hi(stick_run_character_0_trick_20)
    move $v1, $v0
16:
    addiu $a0, $a0, %lo(stick_run_character_0_trick_20)
    move $a1, $s0
    li $a2, 0x3
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 39f
     nop
    b 39f
     move $v1, $v0
17:
    lui $a0, %hi(stick_run_character_1_trick_21)
    addiu $a0, $a0, %lo(stick_run_character_1_trick_21)
    move $a1, $s0
    li $a2, 0x3
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 18f
     lui $a0, %hi(stick_run_character_1_trick_10)
    move $v1, $v0
18:
    addiu $a0, $a0, %lo(stick_run_character_1_trick_10)
    move $a1, $s0
    move $a2, $zero
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 19f
     lui $a0, %hi(stick_run_character_1_trick_11)
    move $v1, $v0
19:
    addiu $a0, $a0, %lo(stick_run_character_1_trick_11)
    move $a1, $s0
    li $a2, 0x1
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 20f
     lui $a0, %hi(stick_run_character_1_trick_12)
    move $v1, $v0
20:
    addiu $a0, $a0, %lo(stick_run_character_1_trick_12)
    move $a1, $s0
    li $a2, 0x2
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 21f
     lui $a0, %hi(stick_run_character_1_trick_22)
    move $v1, $v0
21:
    addiu $a0, $a0, %lo(stick_run_character_1_trick_22)
    move $a1, $s0
    li $a2, 0x4
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 22f
     lui $a0, %hi(stick_run_character_1_trick_23)
    move $v1, $v0
22:
    addiu $a0, $a0, %lo(stick_run_character_1_trick_23)
    move $a1, $s0
    li $a2, 0x5
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 39f
     nop
    b 39f
     move $v1, $v0
23:
    lui $a0, %hi(stick_run_character_2_trick_24)
    addiu $a0, $a0, %lo(stick_run_character_2_trick_24)
    move $a1, $s0
    li $a2, 0x2
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 24f
     lui $a0, %hi(stick_run_character_2_trick_13)
    move $v1, $v0
24:
    addiu $a0, $a0, %lo(stick_run_character_2_trick_13)
    move $a1, $s0
    move $a2, $zero
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 25f
     lui $a0, %hi(stick_run_character_2_trick_14)
    move $v1, $v0
25:
    addiu $a0, $a0, %lo(stick_run_character_2_trick_14)
    move $a1, $s0
    li $a2, 0x1
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 26f
     lui $a0, %hi(stick_run_character_2_trick_25)
    move $v1, $v0
26:
    addiu $a0, $a0, %lo(stick_run_character_2_trick_25)
    move $a1, $s0
    li $a2, 0x3
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 27f
     lui $a0, %hi(stick_run_character_2_trick_26)
    move $v1, $v0
27:
    addiu $a0, $a0, %lo(stick_run_character_2_trick_26)
    move $a1, $s0
    li $a2, 0x4
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 39f
     nop
    b 39f
     move $v1, $v0
28:
    lui $a0, %hi(stick_run_character_3_trick_15)
    addiu $a0, $a0, %lo(stick_run_character_3_trick_15)
    move $a1, $s0
    move $a2, $zero
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 29f
     lui $a0, %hi(stick_run_character_3_trick_27)
    move $v1, $v0
29:
    addiu $a0, $a0, %lo(stick_run_character_3_trick_27)
    move $a1, $s0
    li $a2, 0x1
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 30f
     lui $a0, %hi(stick_run_character_3_trick_28)
    move $v1, $v0
30:
    addiu $a0, $a0, %lo(stick_run_character_3_trick_28)
    move $a1, $s0
    li $a2, 0x2
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 31f
     lui $a0, %hi(stick_run_character_3_trick_29)
    move $v1, $v0
31:
    addiu $a0, $a0, %lo(stick_run_character_3_trick_29)
    move $a1, $s0
    li $a2, 0x3
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 39f
     nop
    b 39f
     move $v1, $v0
32:
    lui $a0, %hi(stick_run_character_4_trick_16)
    addiu $a0, $a0, %lo(stick_run_character_4_trick_16)
    move $a1, $s0
    move $a2, $zero
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 33f
     lui $a0, %hi(stick_run_character_4_trick_30)
    move $v1, $v0
33:
    addiu $a0, $a0, %lo(stick_run_character_4_trick_30)
    move $a1, $s0
    li $a2, 0x1
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 34f
     lui $a0, %hi(stick_run_character_4_trick_31)
    move $v1, $v0
34:
    addiu $a0, $a0, %lo(stick_run_character_4_trick_31)
    move $a1, $s0
    li $a2, 0x2
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 39f
     nop
    b 39f
     move $v1, $v0
35:
    lui $a0, %hi(stick_run_character_5_trick_17)
    addiu $a0, $a0, %lo(stick_run_character_5_trick_17)
    move $a1, $s0
    move $a2, $zero
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 36f
     lui $a0, %hi(stick_run_character_5_trick_32)
    move $v1, $v0
36:
    addiu $a0, $a0, %lo(stick_run_character_5_trick_32)
    move $a1, $s0
    li $a2, 0x1
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 37f
     lui $a0, %hi(stick_run_character_5_trick_33)
    move $v1, $v0
37:
    addiu $a0, $a0, %lo(stick_run_character_5_trick_33)
    move $a1, $s0
    li $a2, 0x2
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 38f
     lui $a0, %hi(stick_run_character_5_trick_34)
    move $v1, $v0
38:
    addiu $a0, $a0, %lo(stick_run_character_5_trick_34)
    move $a1, $s0
    li $a2, 0x3
    jal TrickRunFollow
     sw $v1, 0x20($sp)
    lw $v1, 0x20($sp)
    beq $v0, $zero, 39f
     nop
    move $v1, $v0
39:
    move $v0, $v1
40:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28
.section .rodata.TrickInputRead_table, "a", @progbits
TrickInputRead_table:
    .word 13b
    .word 17b
    .word 23b
    .word 28b
    .word 32b
    .word 35b
