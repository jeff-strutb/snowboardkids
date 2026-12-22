# Formatted text and strings.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 800A3500 proutSprintf
.section .text.proutSprintf, "ax", @progbits
.globl proutSprintf
proutSprintf:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal memcpy
     sw $a2, 0x20($sp)
    lw $ra, 0x14($sp)
    lw $t6, 0x20($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     addu $v0, $v0, $t6

# @library 800A3524 sprintf
.section .text.sprintf, "ax", @progbits
.globl sprintf
sprintf:
    addiu $sp, $sp, -0x20
    sw $a0, 0x20($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x24($sp)
    sw $a2, 0x28($sp)
    sw $a3, 0x2C($sp)
    lui $a0, %hi(proutSprintf)
    addiu $a0, $a0, %lo(proutSprintf)
    addiu $a3, $sp, 0x28
    lw $a2, 0x24($sp)
    jal _Printf
     lw $a1, 0x20($sp)
    bltz $v0, 1f
     move $v1, $v0
    lw $t6, 0x20($sp)
    addu $t7, $t6, $v0
    sb $zero, 0x0($t7)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    move $v0, $v1
    jr $ra
     nop

# @library 800A3580 rmonPrintf
.section .text.rmonPrintf, "ax", @progbits
.globl rmonPrintf
rmonPrintf:
    addiu $sp, $sp, -0x8
    sw $a0, 0x8($sp)
    sw $a1, 0xC($sp)
    sw $a2, 0x10($sp)
    sw $a3, 0x14($sp)
    jr $ra
     addiu $sp, $sp, 0x8

# @library 800A359C osSyncPrintf
.section .text.osSyncPrintf, "ax", @progbits
.globl osSyncPrintf
osSyncPrintf:
    addiu $sp, $sp, -0x8
    sw $a0, 0x8($sp)
    sw $a1, 0xC($sp)
    sw $a2, 0x10($sp)
    sw $a3, 0x14($sp)
    jr $ra
     addiu $sp, $sp, 0x8

# @library 800A9920 _Printf
.section .text._Printf, "ax", @progbits
.globl _Printf
_Printf:
    addiu $sp, $sp, -0xD8
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $fp, 0x38($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $a3, 0xE4($sp)
    lui $s5, %hi(D_800E00F4)
    lui $s6, %hi(D_800E1C34)
    lui $s7, %hi(D_800E00D0)
    move $a3, $a2
    move $s3, $a1
    move $s4, $a0
    sw $ra, 0x3C($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a2, 0xE0($sp)
    sw $zero, 0xCC($sp)
    addiu $s7, $s7, %lo(D_800E00D0)
    addiu $s6, $s6, %lo(D_800E1C34)
    addiu $s5, $s5, %lo(D_800E00F4)
    li $fp, 0xA
1:
    lbu $v0, 0x0($a3)
    move $s2, $a3
    li $v1, 0x25
    beq $v0, $zero, 3f
     move $s0, $v0
    beql $v1, $v0, 4f
     subu $v0, $s2, $a3
    lbu $v0, 0x1($s2)
2:
    addiu $s2, $s2, 0x1
    beq $v0, $zero, 3f
     move $s0, $v0
    bnel $v1, $v0, 2b
     lbu $v0, 0x1($s2)
3:
    subu $v0, $s2, $a3
4:
    blez $v0, 6f
     move $a0, $s3
    move $a1, $a3
    move $s1, $v0
    jalr $s4
     move $a2, $v0
    beq $v0, $zero, 5f
     move $s3, $v0
    lw $t6, 0xCC($sp)
    addu $t7, $t6, $s1
    b 6f
     sw $t7, 0xCC($sp)
5:
    b 61f
     lw $v0, 0xCC($sp)
6:
    bne $s0, $zero, 7f
     addiu $s2, $s2, 0x1
    b 61f
     lw $v0, 0xCC($sp)
7:
    sw $zero, 0xD0($sp)
    lbu $a1, 0x0($s2)
    jal strchr
     move $a0, $s6
    beq $v0, $zero, 9f
     move $s0, $v0
8:
    subu $t9, $s0, $s6
    sll $t6, $t9, 2
    lui $t7, %hi(D_800E1C3C)
    addu $t7, $t7, $t6
    lw $t7, %lo(D_800E1C3C)($t7)
    lw $t8, 0xD0($sp)
    addiu $s2, $s2, 0x1
    move $a0, $s6
    or $t9, $t8, $t7
    sw $t9, 0xD0($sp)
    jal strchr
     lbu $a1, 0x0($s2)
    bne $v0, $zero, 8b
     move $s0, $v0
9:
    lbu $t6, 0x0($s2)
    li $v0, 0x2A
    lw $t8, 0xE4($sp)
    bne $v0, $t6, 11f
     lui $a0, %hi(D_800E1C30)
    addiu $t7, $t8, 0x3
    li $at, -0x4
    and $t9, $t7, $at
    addiu $t6, $t9, 0x4
    sw $t6, 0xE4($sp)
    lw $t8, 0x0($t9)
    addiu $s2, $s2, 0x1
    bgez $t8, 10f
     sw $t8, 0xC8($sp)
    lw $t6, 0xD0($sp)
    subu $t7, $zero, $t8
    sw $t7, 0xC8($sp)
    ori $t9, $t6, 0x4
    sw $t9, 0xD0($sp)
10:
    b 14f
     lbu $a1, 0x0($s2)
11:
    sw $zero, 0xC8($sp)
    lbu $a1, 0x0($s2)
    slti $at, $a1, 0x30
    bne $at, $zero, 14f
     slti $at, $a1, 0x3A
    beql $at, $zero, 15f
     li $at, 0x2E
    lw $t8, 0xC8($sp)
12:
    slti $at, $t8, 0x3E7
    beql $at, $zero, 13f
     lbu $a1, 0x1($s2)
    multu $t8, $fp
    mflo $t7
    addu $t6, $a1, $t7
    addiu $t9, $t6, -0x30
    sw $t9, 0xC8($sp)
    lbu $a1, 0x1($s2)
13:
    addiu $s2, $s2, 0x1
    slti $at, $a1, 0x30
    bne $at, $zero, 14f
     slti $at, $a1, 0x3A
    bnel $at, $zero, 12b
     lw $t8, 0xC8($sp)
14:
    li $at, 0x2E
15:
    beq $a1, $at, 16f
     li $t8, -0x1
    sw $t8, 0xC4($sp)
    b 20f
     lbu $a1, 0x0($s2)
16:
    lbu $t7, 0x1($s2)
    lw $t6, 0xE4($sp)
    addiu $s2, $s2, 0x1
    bne $v0, $t7, 17f
     addiu $t9, $t6, 0x3
    li $at, -0x4
    and $t8, $t9, $at
    addiu $t7, $t8, 0x4
    sw $t7, 0xE4($sp)
    lw $t6, 0x0($t8)
    addiu $s2, $s2, 0x1
    sw $t6, 0xC4($sp)
    b 20f
     lbu $a1, 0x0($s2)
17:
    sw $zero, 0xC4($sp)
    lbu $a1, 0x0($s2)
    slti $at, $a1, 0x30
    bne $at, $zero, 20f
     slti $at, $a1, 0x3A
    beq $at, $zero, 20f
     nop
    lw $t9, 0xC4($sp)
18:
    slti $at, $t9, 0x3E7
    beql $at, $zero, 19f
     lbu $a1, 0x1($s2)
    multu $t9, $fp
    mflo $t7
    addu $t8, $a1, $t7
    addiu $t6, $t8, -0x30
    sw $t6, 0xC4($sp)
    lbu $a1, 0x1($s2)
19:
    addiu $s2, $s2, 0x1
    slti $at, $a1, 0x30
    bne $at, $zero, 20f
     slti $at, $a1, 0x3A
    bnel $at, $zero, 18b
     lw $t9, 0xC4($sp)
20:
    jal strchr
     addiu $a0, $a0, %lo(D_800E1C30)
    beq $v0, $zero, 21f
     addiu $s0, $sp, 0xA0
    lbu $t9, 0x0($s2)
    addiu $s2, $s2, 0x1
    b 22f
     sb $t9, 0xD4($sp)
21:
    sb $zero, 0xD4($sp)
22:
    lbu $t7, 0xD4($sp)
    li $v0, 0x6C
    addiu $a2, $sp, 0xE4
    bne $v0, $t7, 23f
     addiu $a3, $sp, 0x74
    lbu $t8, 0x0($s2)
    li $t6, 0x4C
    bne $v0, $t8, 23f
     nop
    sb $t6, 0xD4($sp)
    addiu $s2, $s2, 0x1
23:
    jal func_800A92B0
     lbu $a1, 0x0($s2)
    lw $t9, 0xC8($sp)
    lw $t7, 0xAC($sp)
    lw $t6, 0xB0($sp)
    subu $t8, $t9, $t7
    lw $t7, 0xB4($sp)
    subu $t9, $t8, $t6
    lw $t6, 0xB8($sp)
    subu $t8, $t9, $t7
    lw $t7, 0xBC($sp)
    subu $t9, $t8, $t6
    lw $t6, 0xC0($sp)
    subu $t8, $t9, $t7
    lw $t7, 0xD0($sp)
    subu $t9, $t8, $t6
    sw $t9, 0xC8($sp)
    andi $t8, $t7, 0x4
    bne $t8, $zero, 28f
     slt $t6, $zero, $t9
    beql $t6, $zero, 29f
     lw $t9, 0xAC($sp)
    beq $t6, $zero, 28f
     move $s1, $t9
    sltiu $at, $s1, 0x21
24:
    bne $at, $zero, 25f
     move $s0, $s1
    b 25f
     li $s0, 0x20
25:
    blez $s0, 27f
     move $a0, $s3
    move $a1, $s7
    jalr $s4
     move $a2, $s0
    beq $v0, $zero, 26f
     move $s3, $v0
    lw $t7, 0xCC($sp)
    addu $t8, $t7, $s0
    b 27f
     sw $t8, 0xCC($sp)
26:
    b 61f
     lw $v0, 0xCC($sp)
27:
    subu $s1, $s1, $s0
    bgtzl $s1, 24b
     sltiu $at, $s1, 0x21
28:
    lw $t9, 0xAC($sp)
29:
    move $a0, $s3
    addiu $a1, $sp, 0x74
    blezl $t9, 32f
     lw $t9, 0xB0($sp)
    jalr $s4
     move $a2, $t9
    beq $v0, $zero, 30f
     move $s3, $v0
    lw $t6, 0xCC($sp)
    lw $t7, 0xAC($sp)
    addu $t8, $t6, $t7
    b 31f
     sw $t8, 0xCC($sp)
30:
    b 61f
     lw $v0, 0xCC($sp)
31:
    lw $t9, 0xB0($sp)
32:
    slt $t6, $zero, $t9
    beql $t6, $zero, 38f
     lw $t9, 0xB4($sp)
    beq $t6, $zero, 37f
     move $s1, $t9
    sltiu $at, $s1, 0x21
33:
    bne $at, $zero, 34f
     move $s0, $s1
    b 34f
     li $s0, 0x20
34:
    blez $s0, 36f
     move $a0, $s3
    move $a1, $s5
    jalr $s4
     move $a2, $s0
    beq $v0, $zero, 35f
     move $s3, $v0
    lw $t7, 0xCC($sp)
    addu $t8, $t7, $s0
    b 36f
     sw $t8, 0xCC($sp)
35:
    b 61f
     lw $v0, 0xCC($sp)
36:
    subu $s1, $s1, $s0
    bgtzl $s1, 33b
     sltiu $at, $s1, 0x21
37:
    lw $t9, 0xB4($sp)
38:
    move $a0, $s3
    lw $a1, 0xA8($sp)
    blezl $t9, 41f
     lw $t9, 0xB8($sp)
    jalr $s4
     move $a2, $t9
    beq $v0, $zero, 39f
     move $s3, $v0
    lw $t6, 0xCC($sp)
    lw $t7, 0xB4($sp)
    addu $t8, $t6, $t7
    b 40f
     sw $t8, 0xCC($sp)
39:
    b 61f
     lw $v0, 0xCC($sp)
40:
    lw $t9, 0xB8($sp)
41:
    slt $t6, $zero, $t9
    beql $t6, $zero, 47f
     lw $t9, 0xBC($sp)
    beq $t6, $zero, 46f
     move $s1, $t9
    sltiu $at, $s1, 0x21
42:
    bne $at, $zero, 43f
     move $s0, $s1
    b 43f
     li $s0, 0x20
43:
    blez $s0, 45f
     move $a0, $s3
    move $a1, $s5
    jalr $s4
     move $a2, $s0
    beq $v0, $zero, 44f
     move $s3, $v0
    lw $t7, 0xCC($sp)
    addu $t8, $t7, $s0
    b 45f
     sw $t8, 0xCC($sp)
44:
    b 61f
     lw $v0, 0xCC($sp)
45:
    subu $s1, $s1, $s0
    bgtzl $s1, 42b
     sltiu $at, $s1, 0x21
46:
    lw $t9, 0xBC($sp)
47:
    move $a0, $s3
    lw $t6, 0xA8($sp)
    blez $t9, 49f
     lw $t7, 0xB4($sp)
    addu $a1, $t6, $t7
    jalr $s4
     move $a2, $t9
    beq $v0, $zero, 48f
     move $s3, $v0
    lw $t8, 0xCC($sp)
    lw $t6, 0xBC($sp)
    addu $t7, $t8, $t6
    b 49f
     sw $t7, 0xCC($sp)
48:
    b 61f
     lw $v0, 0xCC($sp)
49:
    lw $t9, 0xC0($sp)
    slt $t8, $zero, $t9
    beql $t8, $zero, 55f
     lw $t9, 0xD0($sp)
    beq $t8, $zero, 54f
     move $s1, $t9
    sltiu $at, $s1, 0x21
50:
    bne $at, $zero, 51f
     move $s0, $s1
    b 51f
     li $s0, 0x20
51:
    blez $s0, 53f
     move $a0, $s3
    move $a1, $s5
    jalr $s4
     move $a2, $s0
    beq $v0, $zero, 52f
     move $s3, $v0
    lw $t6, 0xCC($sp)
    addu $t7, $t6, $s0
    b 53f
     sw $t7, 0xCC($sp)
52:
    b 61f
     lw $v0, 0xCC($sp)
53:
    subu $s1, $s1, $s0
    bgtzl $s1, 50b
     sltiu $at, $s1, 0x21
54:
    lw $t9, 0xD0($sp)
55:
    lw $t6, 0xC8($sp)
    andi $t8, $t9, 0x4
    beq $t8, $zero, 60f
     slt $t7, $zero, $t6
    beq $t7, $zero, 60f
     nop
    beq $t7, $zero, 60f
     move $s1, $t6
    sltiu $at, $s1, 0x21
56:
    bne $at, $zero, 57f
     move $s0, $s1
    b 57f
     li $s0, 0x20
57:
    blez $s0, 59f
     move $a0, $s3
    move $a1, $s7
    jalr $s4
     move $a2, $s0
    beq $v0, $zero, 58f
     move $s3, $v0
    lw $t9, 0xCC($sp)
    addu $t8, $t9, $s0
    b 59f
     sw $t8, 0xCC($sp)
58:
    b 61f
     lw $v0, 0xCC($sp)
59:
    subu $s1, $s1, $s0
    bgtzl $s1, 56b
     sltiu $at, $s1, 0x21
60:
    b 1b
     addiu $a3, $s2, 0x1
61:
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0xD8

# @library 800A9F9C strlen
.section .text.strlen, "ax", @progbits
.globl strlen
strlen:
    lbu $t6, 0x0($a0)
    move $v1, $a0
    beq $t6, $zero, 2f
     nop
    lbu $t7, 0x1($v1)
1:
    addiu $v1, $v1, 0x1
    bnel $t7, $zero, 1b
     lbu $t7, 0x1($v1)
2:
    jr $ra
     subu $v0, $v1, $a0

# @library 800A9FC4 strchr
.section .text.strchr, "ax", @progbits
.globl strchr
strchr:
    lbu $v1, 0x0($a0)
    andi $t6, $a1, 0xFF
    andi $v0, $a1, 0xFF
    beql $t6, $v1, 3f
     move $v0, $a0
1:
    bnel $v1, $zero, 2f
     lbu $v1, 0x1($a0)
    jr $ra
     move $v0, $zero
    lbu $v1, 0x1($a0)
2:
    addiu $a0, $a0, 0x1
    bne $v0, $v1, 1b
     nop
    move $v0, $a0
3:
    jr $ra
     nop
