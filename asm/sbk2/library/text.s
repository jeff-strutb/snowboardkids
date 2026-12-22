# Formatted text and strings.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 8007B9D0 strchr
.section .text.strchr, "ax", @progbits
.globl strchr
strchr:
    lbu $v1, 0x0($a0)
    andi $a1, $a1, 0xFF
    andi $v0, $v1, 0xFF
    beq $v0, $a1, 3f
     addu $v0, $a0, $zero
1:
    bne $v1, $zero, 2f
     addiu $a0, $a0, 0x1
    j 3f
     addu $v0, $zero, $zero
2:
    lbu $v1, 0x0($a0)
    bne $v1, $a1, 1b
     addu $v0, $a0, $zero
3:
    jr $ra
     nop

# @library 8007BA08 strlen
.section .text.strlen, "ax", @progbits
.globl strlen
strlen:
    lbu $v0, 0x0($a0)
    beq $v0, $zero, 2f
     addu $v1, $a0, $zero
    addiu $v1, $v1, 0x1
1:
    lbu $v0, 0x0($v1)
    bnel $v0, $zero, 1b
     addiu $v1, $v1, 0x1
2:
    jr $ra
     subu $v0, $v1, $a0

# @library 8007BA60 sprintf
.section .text.sprintf, "ax", @progbits
.globl sprintf
sprintf:
    sw $a1, 0x4($sp)
    sw $a2, 0x8($sp)
    sw $a3, 0xC($sp)
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addu $a2, $a1, $zero
    lui $a0, %hi(proutSprintf)
    addiu $a0, $a0, %lo(proutSprintf)
    addu $a1, $s0, $zero
    sw $ra, 0x14($sp)
    jal _Printf
     addiu $a3, $sp, 0x20
    addu $v1, $v0, $zero
    bltz $v1, 1f
     addu $v0, $s0, $v1
    sb $zero, 0x0($v0)
1:
    addu $v0, $v1, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007BAB8 proutSprintf
.section .text.proutSprintf, "ax", @progbits
.globl proutSprintf
proutSprintf:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    sw $ra, 0x18($sp)
    jal memcpy
     addu $s0, $a2, $zero
    addu $v0, $s1, $s0
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 80080680 _Printf
.section .text._Printf, "ax", @progbits
.globl _Printf
_Printf:
    addiu $sp, $sp, -0x88
    sw $s4, 0x78($sp)
    addu $s4, $a0, $zero
    sw $s3, 0x74($sp)
    addu $s3, $a1, $zero
    addu $a1, $a2, $zero
    sw $s5, 0x7C($sp)
    lui $s5, %hi(D_8009EFE8)
    addiu $s5, $s5, %lo(D_8009EFE8)
    sw $ra, 0x80($sp)
    sw $s2, 0x70($sp)
    sw $s1, 0x6C($sp)
    sw $s0, 0x68($sp)
    sw $a3, 0x94($sp)
    sw $zero, 0x3C($sp)
1:
    lbu $s1, 0x0($a1)
    j 3f
     addu $s2, $a1, $zero
2:
    lbu $s1, 0x0($s2)
3:
    andi $v0, $s1, 0xFF
    sltu $v1, $zero, $v0
    xori $v0, $v0, 0x25
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    bnel $v1, $zero, 2b
     addiu $s2, $s2, 0x1
    subu $s0, $s2, $a1
    blez $s0, 4f
     addu $a0, $s3, $zero
    jalr $s4
     addu $a2, $s0, $zero
    addu $s3, $v0, $zero
    beq $s3, $zero, 42f
     nop
    lw $v0, 0x3C($sp)
    addu $v0, $v0, $s0
    sw $v0, 0x3C($sp)
4:
    beq $s1, $zero, 42f
     addiu $s2, $s2, 0x1
    sw $zero, 0x40($sp)
    lui $s0, %hi(D_8009EFF0)
    addiu $s0, $s0, %lo(D_8009EFF0)
5:
    lbu $a1, 0x0($s2)
    jal strchr
     addu $a0, $s5, $zero
    beq $v0, $zero, 6f
     subu $v0, $v0, $s5
    sll $v0, $v0, 2
    addu $v0, $v0, $s0
    lw $v1, 0x40($sp)
    lw $v0, 0x0($v0)
    addiu $s2, $s2, 0x1
    or $v1, $v1, $v0
    j 5b
     sw $v1, 0x40($sp)
6:
    lbu $a0, 0x0($s2)
    li $v0, 0x2A
    andi $v1, $a0, 0xFF
    bne $v1, $v0, 8f
     addiu $v0, $a0, -0x30
    lw $v0, 0x94($sp)
    li $v1, -0x4
    addiu $v0, $v0, 0x3
    and $v0, $v0, $v1
    addiu $v1, $v0, 0x4
    sw $v1, 0x94($sp)
    lw $v0, 0x0($v0)
    bgez $v0, 7f
     sw $v0, 0x38($sp)
    lw $v1, 0x40($sp)
    subu $v0, $zero, $v0
    sw $v0, 0x38($sp)
    ori $v1, $v1, 0x4
    sw $v1, 0x40($sp)
7:
    j 11f
     addiu $s2, $s2, 0x1
8:
    sltiu $v0, $v0, 0xA
    beq $v0, $zero, 11f
     sw $zero, 0x38($sp)
9:
    lw $a0, 0x38($sp)
    slti $v0, $a0, 0x3E7
    beql $v0, $zero, 10f
     addiu $s2, $s2, 0x1
    sll $v0, $a0, 2
    lbu $v1, 0x0($s2)
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $v1
    addiu $v0, $v0, -0x30
    sw $v0, 0x38($sp)
    addiu $s2, $s2, 0x1
10:
    lbu $v0, 0x0($s2)
    addiu $v0, $v0, -0x30
    sltiu $v0, $v0, 0xA
    bne $v0, $zero, 9b
     nop
11:
    lbu $v1, 0x0($s2)
    li $v0, 0x2E
    beq $v1, $v0, 12f
     li $v0, -0x1
    j 16f
     sw $v0, 0x34($sp)
12:
    addiu $s2, $s2, 0x1
    lbu $a0, 0x0($s2)
    li $v0, 0x2A
    andi $v1, $a0, 0xFF
    bne $v1, $v0, 13f
     addiu $v0, $a0, -0x30
    lw $v1, 0x94($sp)
    li $v0, -0x4
    addiu $v1, $v1, 0x3
    and $v1, $v1, $v0
    addiu $v0, $v1, 0x4
    sw $v0, 0x94($sp)
    lw $v0, 0x0($v1)
    addiu $s2, $s2, 0x1
    j 16f
     sw $v0, 0x34($sp)
13:
    sltiu $v0, $v0, 0xA
    beq $v0, $zero, 16f
     sw $zero, 0x34($sp)
14:
    lw $a0, 0x34($sp)
    slti $v0, $a0, 0x3E7
    beql $v0, $zero, 15f
     addiu $s2, $s2, 0x1
    sll $v0, $a0, 2
    lbu $v1, 0x0($s2)
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $v1
    addiu $v0, $v0, -0x30
    sw $v0, 0x34($sp)
    addiu $s2, $s2, 0x1
15:
    lbu $v0, 0x0($s2)
    addiu $v0, $v0, -0x30
    sltiu $v0, $v0, 0xA
    bne $v0, $zero, 14b
     nop
16:
    lbu $s0, 0x0($s2)
    lui $a0, %hi(D_8009F008)
    addiu $a0, $a0, %lo(D_8009F008)
    jal strchr
     addu $a1, $s0, $zero
    beq $v0, $zero, 17f
     addu $a1, $s0, $zero
    j 18f
     addiu $s2, $s2, 0x1
17:
    addu $a1, $zero, $zero
18:
    sb $a1, 0x44($sp)
    andi $a1, $a1, 0xFF
    li $v0, 0x6C
    bne $a1, $v0, 19f
     addiu $a0, $sp, 0x10
    lbu $v0, 0x0($s2)
    bne $v0, $a1, 19f
     li $v0, 0x4C
    sb $v0, 0x44($sp)
    addiu $s2, $s2, 0x1
    addiu $a0, $sp, 0x10
19:
    lbu $a2, 0x0($s2)
    addiu $a1, $sp, 0x94
    jal _Putfld
     addiu $a3, $sp, 0x48
    lw $v1, 0x1C($sp)
    lw $v0, 0x20($sp)
    addu $v1, $v1, $v0
    lw $v0, 0x24($sp)
    lw $a0, 0x28($sp)
    lw $a1, 0x2C($sp)
    addu $v1, $v1, $v0
    addu $v1, $v1, $a0
    addu $v1, $v1, $a1
    lw $a0, 0x30($sp)
    lw $a1, 0x38($sp)
    lw $v0, 0x40($sp)
    addu $v1, $v1, $a0
    subu $a1, $a1, $v1
    andi $v0, $v0, 0x4
    bne $v0, $zero, 23f
     sw $a1, 0x38($sp)
    blez $a1, 23f
     nop
    addu $s1, $a1, $zero
    sltiu $v0, $s1, 0x21
20:
    beq $v0, $zero, 21f
     li $s0, 0x20
    addu $s0, $s1, $zero
21:
    blezl $s0, 22f
     subu $s1, $s1, $s0
    addu $a0, $s3, $zero
    lui $a1, %hi(D_8009D1D0)
    addiu $a1, $a1, %lo(D_8009D1D0)
    jalr $s4
     addu $a2, $s0, $zero
    addu $s3, $v0, $zero
    beq $s3, $zero, 42f
     subu $s1, $s1, $s0
    lw $v0, 0x3C($sp)
    addu $v0, $v0, $s0
    sw $v0, 0x3C($sp)
22:
    bgtz $s1, 20b
     sltiu $v0, $s1, 0x21
23:
    lw $a2, 0x1C($sp)
    blez $a2, 24f
     addu $a0, $s3, $zero
    jalr $s4
     addiu $a1, $sp, 0x48
    addu $s3, $v0, $zero
    beq $s3, $zero, 42f
     nop
    lw $v0, 0x3C($sp)
    lw $v1, 0x1C($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x3C($sp)
24:
    lw $v0, 0x20($sp)
    blez $v0, 28f
     nop
    addu $s1, $v0, $zero
    sltiu $v0, $s1, 0x21
25:
    beq $v0, $zero, 26f
     li $s0, 0x20
    addu $s0, $s1, $zero
26:
    blezl $s0, 27f
     subu $s1, $s1, $s0
    addu $a0, $s3, $zero
    lui $a1, %hi(D_8009D1F4)
    addiu $a1, $a1, %lo(D_8009D1F4)
    jalr $s4
     addu $a2, $s0, $zero
    addu $s3, $v0, $zero
    beq $s3, $zero, 42f
     subu $s1, $s1, $s0
    lw $v0, 0x3C($sp)
    addu $v0, $v0, $s0
    sw $v0, 0x3C($sp)
27:
    bgtz $s1, 25b
     sltiu $v0, $s1, 0x21
28:
    lw $a2, 0x24($sp)
    blez $a2, 29f
     nop
    lw $a1, 0x18($sp)
    jalr $s4
     addu $a0, $s3, $zero
    addu $s3, $v0, $zero
    beq $s3, $zero, 42f
     nop
    lw $v0, 0x3C($sp)
    lw $v1, 0x24($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x3C($sp)
29:
    lw $v0, 0x28($sp)
    blez $v0, 33f
     nop
    addu $s1, $v0, $zero
    sltiu $v0, $s1, 0x21
30:
    beq $v0, $zero, 31f
     li $s0, 0x20
    addu $s0, $s1, $zero
31:
    blezl $s0, 32f
     subu $s1, $s1, $s0
    addu $a0, $s3, $zero
    lui $a1, %hi(D_8009D1F4)
    addiu $a1, $a1, %lo(D_8009D1F4)
    jalr $s4
     addu $a2, $s0, $zero
    addu $s3, $v0, $zero
    beq $s3, $zero, 42f
     subu $s1, $s1, $s0
    lw $v0, 0x3C($sp)
    addu $v0, $v0, $s0
    sw $v0, 0x3C($sp)
32:
    bgtz $s1, 30b
     sltiu $v0, $s1, 0x21
33:
    lw $a2, 0x2C($sp)
    blez $a2, 34f
     addu $a0, $s3, $zero
    lw $v0, 0x18($sp)
    lw $a1, 0x24($sp)
    jalr $s4
     addu $a1, $v0, $a1
    addu $s3, $v0, $zero
    beq $s3, $zero, 42f
     nop
    lw $v0, 0x3C($sp)
    lw $v1, 0x2C($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x3C($sp)
34:
    lw $v0, 0x30($sp)
    blez $v0, 38f
     nop
    addu $s1, $v0, $zero
    sltiu $v0, $s1, 0x21
35:
    beq $v0, $zero, 36f
     li $s0, 0x20
    addu $s0, $s1, $zero
36:
    blezl $s0, 37f
     subu $s1, $s1, $s0
    addu $a0, $s3, $zero
    lui $a1, %hi(D_8009D1F4)
    addiu $a1, $a1, %lo(D_8009D1F4)
    jalr $s4
     addu $a2, $s0, $zero
    addu $s3, $v0, $zero
    beq $s3, $zero, 42f
     subu $s1, $s1, $s0
    lw $v0, 0x3C($sp)
    addu $v0, $v0, $s0
    sw $v0, 0x3C($sp)
37:
    bgtz $s1, 35b
     sltiu $v0, $s1, 0x21
38:
    lw $v0, 0x40($sp)
    andi $v0, $v0, 0x4
    beq $v0, $zero, 1b
     addiu $a1, $s2, 0x1
    lw $v0, 0x38($sp)
    blez $v0, 1b
     addu $s1, $v0, $zero
    sltiu $v0, $s1, 0x21
39:
    beq $v0, $zero, 40f
     li $s0, 0x20
    addu $s0, $s1, $zero
40:
    blezl $s0, 41f
     subu $s1, $s1, $s0
    addu $a0, $s3, $zero
    lui $a1, %hi(D_8009D1D0)
    addiu $a1, $a1, %lo(D_8009D1D0)
    jalr $s4
     addu $a2, $s0, $zero
    addu $s3, $v0, $zero
    beq $s3, $zero, 42f
     subu $s1, $s1, $s0
    lw $v0, 0x3C($sp)
    addu $v0, $v0, $s0
    sw $v0, 0x3C($sp)
41:
    bgtz $s1, 39b
     sltiu $v0, $s1, 0x21
    j 1b
     addiu $a1, $s2, 0x1
42:
    lw $v0, 0x3C($sp)
    lw $ra, 0x80($sp)
    lw $s5, 0x7C($sp)
    lw $s4, 0x78($sp)
    lw $s3, 0x74($sp)
    lw $s2, 0x70($sp)
    lw $s1, 0x6C($sp)
    lw $s0, 0x68($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @library 80080BF0 _Putfld
# @table 8009F010 _Putfld_table
.section .text._Putfld, "ax", @progbits
.globl _Putfld
_Putfld:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addu $t0, $a1, $zero
    addu $t1, $a3, $zero
    andi $v0, $a2, 0xFF
    addiu $v1, $v0, -0x25
    sltiu $v0, $v1, 0x54
    sw $ra, 0x14($sp)
    sw $zero, 0x20($s0)
    sw $zero, 0x1C($s0)
    sw $zero, 0x18($s0)
    sw $zero, 0x14($s0)
    sw $zero, 0x10($s0)
    beq $v0, $zero, 27f
     sw $zero, 0xC($s0)
    sll $v0, $v1, 2
    lui $at, %hi(_Putfld_table)
    addu $at, $at, $v0
    lw $v0, %lo(_Putfld_table)($at)
    jr $v0
     nop
1:
    lw $a0, 0xC($s0)
    addiu $v0, $a0, 0x1
    sw $v0, 0xC($s0)
    lw $v0, 0x0($t0)
    li $v1, -0x4
    addiu $v0, $v0, 0x3
    and $v0, $v0, $v1
    addiu $v1, $v0, 0x4
    sw $v1, 0x0($t0)
    lw $v0, 0x0($v0)
    addu $a0, $t1, $a0
    j 28f
     sb $v0, 0x0($a0)
2:
    lbu $v1, 0x34($s0)
    li $v0, 0x6C
    beq $v1, $v0, 3f
     li $v0, 0x4C
    bne $v1, $v0, 3f
     li $v1, -0x8
    lw $v0, 0x0($t0)
    addiu $v0, $v0, 0x7
    and $v0, $v0, $v1
    addiu $v1, $v0, 0x8
    sw $v1, 0x0($t0)
    lw $v1, 0x4($v0)
    j 4f
     lw $v0, 0x0($v0)
3:
    lw $v0, 0x0($t0)
    li $v1, -0x4
    addiu $v0, $v0, 0x3
    and $v0, $v0, $v1
    addiu $v1, $v0, 0x4
    sw $v1, 0x0($t0)
    lw $v0, 0x0($v0)
    addu $v1, $v0, $zero
    sra $v0, $v0, 31
4:
    sw $v0, 0x0($s0)
    sw $v1, 0x4($s0)
    lbu $v1, 0x34($s0)
    li $v0, 0x68
    bne $v1, $v0, 5f
     nop
    lw $v0, 0x0($s0)
    lw $v1, 0x4($s0)
    sll $v0, $v1, 16
    sra $a1, $v0, 16
    sra $a0, $v0, 31
    sw $a0, 0x0($s0)
    sw $a1, 0x4($s0)
5:
    lw $v0, 0x0($s0)
    bgez $v0, 6f
     nop
    lw $v0, 0xC($s0)
    addiu $v1, $v0, 0x1
    addu $v0, $t1, $v0
    sw $v1, 0xC($s0)
    j 8f
     li $v1, 0x2D
6:
    lw $v1, 0x30($s0)
    andi $v0, $v1, 0x2
    beq $v0, $zero, 7f
     andi $v0, $v1, 0x1
    lw $v0, 0xC($s0)
    addiu $v1, $v0, 0x1
    addu $v0, $t1, $v0
    sw $v1, 0xC($s0)
    j 8f
     li $v1, 0x2B
7:
    beq $v0, $zero, 15f
     nop
    lw $v0, 0xC($s0)
    addiu $v1, $v0, 0x1
    addu $v0, $t1, $v0
    sw $v1, 0xC($s0)
    li $v1, 0x20
8:
    j 15f
     sb $v1, 0x0($v0)
9:
    lbu $v1, 0x34($s0)
    li $v0, 0x6C
    beq $v1, $v0, 10f
     li $v0, 0x4C
    bne $v1, $v0, 10f
     li $v1, -0x8
    lw $v0, 0x0($t0)
    addiu $v0, $v0, 0x7
    and $v0, $v0, $v1
    addiu $v1, $v0, 0x8
    sw $v1, 0x0($t0)
    lw $v1, 0x4($v0)
    j 11f
     lw $v0, 0x0($v0)
10:
    lw $v0, 0x0($t0)
    li $v1, -0x4
    addiu $v0, $v0, 0x3
    and $v0, $v0, $v1
    addiu $v1, $v0, 0x4
    sw $v1, 0x0($t0)
    lw $v0, 0x0($v0)
    addu $v1, $v0, $zero
    sra $v0, $v0, 31
11:
    sw $v0, 0x0($s0)
    sw $v1, 0x4($s0)
    lbu $v1, 0x34($s0)
    li $v0, 0x68
    bne $v1, $v0, 12f
     addu $v0, $zero, $zero
    lhu $v1, 0x6($s0)
    j 13f
     nop
12:
    bne $v1, $zero, 14f
     nop
    lw $v1, 0x4($s0)
13:
    sw $v0, 0x0($s0)
    sw $v1, 0x4($s0)
14:
    lw $v0, 0x30($s0)
    andi $v0, $v0, 0x8
    beq $v0, $zero, 15f
     nop
    lw $v0, 0xC($s0)
    addiu $v1, $v0, 0x1
    addu $v0, $t1, $v0
    sw $v1, 0xC($s0)
    li $v1, 0x30
    sb $v1, 0x0($v0)
    andi $v0, $a2, 0xFF
    xori $v1, $v0, 0x78
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x58
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 15f
     nop
    lw $v0, 0xC($s0)
    addiu $v1, $v0, 0x1
    addu $v0, $t1, $v0
    sw $v1, 0xC($s0)
    sb $a2, 0x0($v0)
15:
    lw $v0, 0xC($s0)
    addu $a0, $s0, $zero
    andi $a1, $a2, 0xFF
    addu $v0, $t1, $v0
    jal _Litob
     sw $v0, 0x8($a0)
    j 28f
     nop
16:
    lw $v0, 0x0($t0)
    li $v1, -0x8
    addiu $v0, $v0, 0x7
    and $v0, $v0, $v1
    addiu $v1, $v0, 0x8
    sw $v1, 0x0($t0)
    ldc1 $f0, 0x0($v0)
    sdc1 $f0, 0x0($s0)
    lhu $v0, 0x0($s0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 17f
     nop
    lw $v0, 0xC($s0)
    addiu $v1, $v0, 0x1
    addu $v0, $t1, $v0
    sw $v1, 0xC($s0)
    j 19f
     li $v1, 0x2D
17:
    lw $v1, 0x30($s0)
    andi $v0, $v1, 0x2
    beq $v0, $zero, 18f
     andi $v0, $v1, 0x1
    lw $v0, 0xC($s0)
    addiu $v1, $v0, 0x1
    addu $v0, $t1, $v0
    sw $v1, 0xC($s0)
    j 19f
     li $v1, 0x2B
18:
    beq $v0, $zero, 20f
     nop
    lw $v0, 0xC($s0)
    addiu $v1, $v0, 0x1
    addu $v0, $t1, $v0
    sw $v1, 0xC($s0)
    li $v1, 0x20
19:
    sb $v1, 0x0($v0)
20:
    lw $v0, 0xC($s0)
    addu $a0, $s0, $zero
    andi $a1, $a2, 0xFF
    addu $v0, $t1, $v0
    jal _Ldtob
     sw $v0, 0x8($a0)
    j 28f
     nop
21:
    lbu $v1, 0x34($s0)
    li $v0, 0x68
    bne $v1, $v0, 22f
     li $v0, 0x6C
    lw $v0, 0x0($t0)
    li $v1, -0x4
    addiu $v0, $v0, 0x3
    and $v0, $v0, $v1
    addiu $v1, $v0, 0x4
    sw $v1, 0x0($t0)
    lw $v1, 0x0($v0)
    lw $v0, 0x2C($s0)
    j 28f
     sh $v0, 0x0($v1)
22:
    beq $v1, $v0, 23f
     li $v0, 0x4C
    bne $v1, $v0, 23f
     li $v0, -0x4
    lw $a0, 0x0($t0)
    addiu $a0, $a0, 0x3
    and $a0, $a0, $v0
    addiu $v0, $a0, 0x4
    sw $v0, 0x0($t0)
    lw $v0, 0x2C($s0)
    lw $a0, 0x0($a0)
    addu $v1, $v0, $zero
    addu $v0, $zero, $zero
    sw $v0, 0x0($a0)
    j 28f
     sw $v1, 0x4($a0)
23:
    lw $v0, 0x0($t0)
    li $v1, -0x4
    addiu $v0, $v0, 0x3
    and $v0, $v0, $v1
    addiu $v1, $v0, 0x4
    sw $v1, 0x0($t0)
    lw $v1, 0x0($v0)
    lw $v0, 0x2C($s0)
    j 28f
     sw $v0, 0x0($v1)
24:
    lw $a0, 0x0($t0)
    li $a1, -0x4
    addiu $a0, $a0, 0x3
    and $a0, $a0, $a1
    addiu $a1, $a0, 0x4
    sw $a1, 0x0($t0)
    lw $a3, 0x0($a0)
    addu $a0, $s0, $zero
    li $a1, 0x78
    lw $a2, 0xC($a0)
    addu $v1, $a3, $zero
    sra $v0, $a3, 31
    addu $a2, $t1, $a2
    sw $v0, 0x0($a0)
    sw $v1, 0x4($a0)
    jal _Litob
     sw $a2, 0x8($a0)
    j 28f
     nop
25:
    lw $v0, 0x0($t0)
    li $v1, -0x4
    addiu $v0, $v0, 0x3
    and $v0, $v0, $v1
    addiu $v1, $v0, 0x4
    sw $v1, 0x0($t0)
    lw $a0, 0x0($v0)
    jal strlen
     sw $a0, 0x8($s0)
    lw $v1, 0x24($s0)
    bltz $v1, 28f
     sw $v0, 0x14($s0)
    slt $v0, $v1, $v0
    bnel $v0, $zero, 28f
     sw $v1, 0x14($s0)
    j 28f
     nop
26:
    lw $v0, 0xC($s0)
    addiu $v1, $v0, 0x1
    addu $v0, $t1, $v0
    sw $v1, 0xC($s0)
    li $v1, 0x25
    j 28f
     sb $v1, 0x0($v0)
27:
    lw $v0, 0xC($s0)
    addiu $v1, $v0, 0x1
    addu $v0, $t1, $v0
    sw $v1, 0xC($s0)
    sb $a2, 0x0($v0)
28:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
.section .rodata._Putfld_table, "a", @progbits
_Putfld_table:
    .word 26b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 16b
    .word 27b
    .word 16b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 9b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 1b
    .word 2b
    .word 16b
    .word 16b
    .word 16b
    .word 27b
    .word 2b
    .word 27b
    .word 27b
    .word 27b
    .word 27b
    .word 21b
    .word 9b
    .word 24b
    .word 27b
    .word 27b
    .word 25b
    .word 27b
    .word 9b
    .word 27b
    .word 27b
    .word 9b

# @library 80083390 _Litob
.section .text._Litob, "ax", @progbits
.globl _Litob
_Litob:
    addiu $sp, $sp, -0x60
    sw $s1, 0x44($sp)
    addu $s1, $a0, $zero
    sw $s6, 0x58($sp)
    lui $s6, %hi(D_8009D240)
    addiu $s6, $s6, %lo(D_8009D240)
    andi $a0, $a1, 0xFF
    li $v0, 0x58
    sw $ra, 0x5C($sp)
    sw $s5, 0x54($sp)
    sw $s4, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s2, 0x48($sp)
    bne $a0, $v0, 1f
     sw $s0, 0x40($sp)
    lui $s6, %hi(D_8009D254)
    addiu $s6, $s6, %lo(D_8009D254)
1:
    li $v0, 0x6F
    beq $a0, $v0, 2f
     xori $v1, $a0, 0x78
    sltu $v1, $zero, $v1
    xori $v0, $a0, 0x58
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    beq $v1, $zero, 3f
     li $s3, 0x10
    j 3f
     li $s3, 0xA
2:
    li $s3, 0x8
3:
    lw $s4, 0x0($s1)
    lw $s5, 0x4($s1)
    andi $v0, $a1, 0xFF
    xori $v1, $v0, 0x64
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x69
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 4f
     li $s2, 0x18
    lw $v0, 0x0($s1)
    bgez $v0, 4f
     nop
    subu $s5, $zero, $s5
    subu $s4, $zero, $s4
    sltu $v0, $zero, $s5
    subu $s4, $s4, $v0
4:
    bnel $s4, $zero, 5f
     addiu $s2, $s2, -0x1
    bnel $s5, $zero, 5f
     addiu $s2, $s2, -0x1
    lw $v0, 0x24($s1)
    beq $v0, $zero, 6f
     addu $a3, $s3, $zero
    addiu $s2, $s2, -0x1
5:
    addu $a3, $s3, $zero
    addu $a2, $zero, $zero
    addu $a0, $s4, $zero
    addu $a1, $s5, $zero
    addiu $s0, $sp, 0x18
    jal __umoddi3
     addu $s0, $s0, $s2
    addu $v0, $s6, $v1
    lbu $v0, 0x0($v0)
    sb $v0, 0x0($s0)
    addu $a3, $s3, $zero
6:
    addu $a2, $zero, $zero
    addu $a0, $s4, $zero
    jal __udivdi3
     addu $a1, $s5, $zero
    sw $v0, 0x0($s1)
    sw $v1, 0x4($s1)
    addiu $v0, $sp, 0x18
    addu $s0, $s2, $v0
7:
    lw $v0, 0x0($s1)
    bgtz $v0, 8f
     addu $v1, $zero, $zero
    bne $v0, $zero, 9f
     slt $v0, $zero, $s2
    lw $v0, 0x4($s1)
    beq $v0, $zero, 9f
     slt $v0, $zero, $s2
8:
    li $v1, 0x1
    slt $v0, $zero, $s2
9:
    and $v0, $v1, $v0
    beq $v0, $zero, 10f
     addu $v1, $s3, $zero
    lw $a2, 0x0($s1)
    lw $a3, 0x4($s1)
    sra $v0, $s3, 31
    sw $v0, 0x10($sp)
    sw $v1, 0x14($sp)
    jal lldiv
     addiu $a0, $sp, 0x30
    lw $v0, 0x30($sp)
    lw $v1, 0x34($sp)
    sw $v0, 0x0($s1)
    sw $v1, 0x4($s1)
    lw $v0, 0x38($sp)
    lw $v1, 0x3C($sp)
    addu $v0, $s6, $v1
    lbu $v0, 0x0($v0)
    addiu $s0, $s0, -0x1
    addiu $s2, $s2, -0x1
    j 7b
     sb $v0, 0x0($s0)
10:
    lw $a0, 0x8($s1)
    addiu $a1, $sp, 0x18
    addu $a1, $a1, $s2
    li $a2, 0x18
    subu $a2, $a2, $s2
    jal memcpy
     sw $a2, 0x14($s1)
    lw $a0, 0x14($s1)
    lw $v1, 0x24($s1)
    slt $v0, $a0, $v1
    beq $v0, $zero, 11f
     subu $v0, $v1, $a0
    sw $v0, 0x10($s1)
11:
    lw $v0, 0x24($s1)
    bgez $v0, 12f
     li $v1, 0x10
    lw $v0, 0x30($s1)
    andi $v0, $v0, 0x14
    bne $v0, $v1, 12f
     nop
    lw $v0, 0x28($s1)
    lw $v1, 0xC($s1)
    lw $a1, 0x10($s1)
    lw $a0, 0x14($s1)
    subu $v0, $v0, $v1
    subu $v0, $v0, $a1
    subu $s2, $v0, $a0
    blez $s2, 12f
     addu $v0, $a1, $s2
    sw $v0, 0x10($s1)
12:
    lw $ra, 0x5C($sp)
    lw $s6, 0x58($sp)
    lw $s5, 0x54($sp)
    lw $s4, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @library 800835E0 _Ldtob
.section .text._Ldtob, "ax", @progbits
.globl _Ldtob
_Ldtob:
    addiu $sp, $sp, -0x80
    sw $s3, 0x54($sp)
    addu $s3, $a0, $zero
    sw $s1, 0x4C($sp)
    addiu $s1, $sp, 0x18
    sw $ra, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s4, 0x58($sp)
    sw $s2, 0x50($sp)
    sw $s0, 0x48($sp)
    sdc1 $f24, 0x78($sp)
    sdc1 $f22, 0x70($sp)
    sdc1 $f20, 0x68($sp)
    lw $v0, 0x24($s3)
    ldc1 $f20, 0x0($s3)
    bgez $v0, 1f
     addu $s5, $a1, $zero
    j 2f
     li $v0, 0x6
1:
    bne $v0, $zero, 3f
     addiu $a0, $sp, 0x38
    andi $v0, $s5, 0xFF
    xori $v1, $v0, 0x67
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x47
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 3f
     li $v0, 0x1
2:
    sw $v0, 0x24($s3)
    addiu $a0, $sp, 0x38
3:
    jal _Ldunscale
     addu $a1, $s3, $zero
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    blez $v1, 5f
     li $v0, 0x2
    lui $a2, %hi(D_8009F1CC)
    addiu $a2, $a2, %lo(D_8009F1CC)
    lw $a3, 0x8($s3)
    bne $v1, $v0, 4f
     li $v0, 0x3
    lui $a2, %hi(D_8009F1C8)
    addiu $a2, $a2, %lo(D_8009F1C8)
4:
    sw $v0, 0x14($s3)
    lb $v0, 0x0($a2)
    lb $v1, 0x1($a2)
    lb $a0, 0x2($a2)
    sb $v0, 0x0($a3)
    sb $v1, 0x1($a3)
    j 36f
     sb $a0, 0x2($a3)
5:
    bne $v1, $zero, 6f
     addu $a3, $zero, $zero
    j 34f
     sh $zero, 0x38($sp)
6:
    mtc1 $zero, $f0
    mtc1 $zero, $f1
    nop
    c.lt.d $f20, $f0
    nop
    nop
    bc1tl 7f
     neg.d $f20, $f20
7:
    lh $v1, 0x38($sp)
    li $v0, 0x7597
    mult $v1, $v0
    mflo $v1
    lui $v0, 0x14F8                      # 0x14F8B589
    ori $v0, $v0, 0xB589
    mult $v1, $v0
    sra $v1, $v1, 31
    mfhi $t0
    sra $v0, $t0, 13
    subu $v0, $v0, $v1
    addiu $v1, $v0, -0x4
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    bgez $v0, 10f
     sh $v1, 0x38($sp)
    subu $v0, $zero, $v0
    addiu $v0, $v0, 0x3
    li $v1, -0x4
    and $v1, $v0, $v1
    subu $v0, $zero, $v1
    blez $v1, 14f
     sh $v0, 0x38($sp)
    lui $a0, %hi(D_8009F180)
    addiu $a0, $a0, %lo(D_8009F180)
8:
    andi $v0, $v1, 0x1
    beq $v0, $zero, 9f
     sra $v1, $v1, 1
    ldc1 $f0, 0x0($a0)
    mul.d $f20, $f20, $f0
9:
    bgtz $v1, 8b
     addiu $a0, $a0, 0x8
    j 14f
     nop
10:
    blez $v0, 14f
     li $v0, -0x4
    lui $at, %hi(D_8009F1D0)
    ldc1 $f2, %lo(D_8009F1D0)($at)       # 1.0
    and $v0, $v1, $v0
    sll $v1, $v0, 16
    sra $v1, $v1, 16
    blez $v1, 13f
     sh $v0, 0x38($sp)
    lui $a0, %hi(D_8009F180)
    addiu $a0, $a0, %lo(D_8009F180)
11:
    andi $v0, $v1, 0x1
    beq $v0, $zero, 12f
     sra $v1, $v1, 1
    ldc1 $f0, 0x0($a0)
    mul.d $f2, $f2, $f0
12:
    bgtz $v1, 11b
     addiu $a0, $a0, 0x8
13:
    div.d $f20, $f20, $f2
14:
    lw $a0, 0x24($s3)
    andi $v1, $s5, 0xFF
    li $v0, 0x66
    bne $v1, $v0, 15f
     addiu $s2, $a0, 0x6
    lh $v1, 0x38($sp)
    addiu $v0, $a0, 0xA
    addu $s2, $v0, $v1
15:
    slti $v0, $s2, 0x14
    beql $v0, $zero, 16f
     li $s2, 0x13
16:
    li $v0, 0x30
    sb $v0, 0x0($s1)
    addiu $s1, $s1, 0x1
    mtc1 $zero, $f24
    mtc1 $zero, $f25
    lui $at, %hi(D_8009F1D8)
    ldc1 $f22, %lo(D_8009F1D8)($at)      # 100000000.0
    li $s4, 0x30
17:
    c.lt.d $f24, $f20
    li $v1, 0x1
    nop
    bc1t 18f
     slt $v0, $zero, $s2
    addu $v1, $zero, $zero
18:
    and $v0, $v0, $v1
    beq $v0, $zero, 24f
     addiu $s2, $s2, -0x8
    trunc.w.d $f0, $f20
    mfc1 $a1, $f0
    nop
    blez $s2, 19f
     addiu $s1, $s1, 0x8
    mtc1 $a1, $f0
    nop
    cvt.d.w $f0, $f0
    sub.d $f0, $f20, $f0
    mul.d $f20, $f0, $f22
19:
    blez $a1, 22f
     li $s0, 0x8
    addiu $s0, $s0, -0x1
20:
    bltz $s0, 22f
     addiu $a0, $sp, 0x40
    jal div
     li $a2, 0xA
    lw $v0, 0x44($sp)
    addiu $s1, $s1, -0x1
    addiu $v0, $v0, 0x30
    sb $v0, 0x0($s1)
    lw $a1, 0x40($sp)
    bgtz $a1, 20b
     addiu $s0, $s0, -0x1
    j 23f
     nop
21:
    sb $s4, 0x0($s1)
22:
    addiu $s0, $s0, -0x1
23:
    bgezl $s0, 21b
     addiu $s1, $s1, -0x1
    j 17b
     addiu $s1, $s1, 0x8
24:
    addiu $v1, $s1, -0x1
    addiu $v0, $sp, 0x18
    subu $s2, $v1, $v0
    lhu $v0, 0x38($sp)
    lbu $v1, 0x19($sp)
    addiu $v0, $v0, 0x7
    sh $v0, 0x38($sp)
    li $v0, 0x30
    bne $v1, $v0, 26f
     addiu $s1, $sp, 0x19
    li $v1, 0x30
25:
    lhu $v0, 0x38($sp)
    addiu $s1, $s1, 0x1
    addiu $v0, $v0, -0x1
    sh $v0, 0x38($sp)
    lbu $v0, 0x0($s1)
    beq $v0, $v1, 25b
     addiu $s2, $s2, -0x1
26:
    lw $a1, 0x24($s3)
    andi $a0, $s5, 0xFF
    li $v0, 0x66
    bne $a0, $v0, 27f
     xori $v1, $a0, 0x65
    lh $v1, 0x38($sp)
    addiu $v0, $a1, 0x1
    j 28f
     addu $a3, $v0, $v1
27:
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0x45
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    addu $a3, $a1, $v1
28:
    sll $v0, $a3, 16
    sra $v0, $v0, 16
    slt $v0, $s2, $v0
    bnel $v0, $zero, 29f
     addu $a3, $s2, $zero
29:
    sll $v0, $a3, 16
    sra $a0, $v0, 16
    blez $a0, 34f
     slt $v0, $a0, $s2
    beq $v0, $zero, 30f
     li $v1, 0x30
    addu $v0, $s1, $a0
    lbu $v0, 0x0($v0)
    sltiu $v0, $v0, 0x35
    xori $v0, $v0, 0x1
    subu $v0, $zero, $v0
    andi $v0, $v0, 0x39
    ori $v1, $v0, 0x30
30:
    addiu $a1, $a0, -0x1
    addu $a0, $s1, $a1
    lbu $v0, 0x0($a0)
    andi $a2, $v1, 0xFF
    bnel $v0, $a2, 32f
     andi $v1, $v1, 0xFF
31:
    addiu $a0, $a0, -0x1
    lbu $v0, 0x0($a0)
    addiu $a3, $a3, -0x1
    beq $v0, $a2, 31b
     addiu $a1, $a1, -0x1
    andi $v1, $v1, 0xFF
32:
    li $v0, 0x39
    bne $v1, $v0, 33f
     addu $v1, $s1, $a1
    lbu $v0, 0x0($v1)
    addiu $v0, $v0, 0x1
    sb $v0, 0x0($v1)
33:
    bgez $a1, 35f
     addu $a0, $s3, $zero
    lhu $v0, 0x38($sp)
    addiu $s1, $s1, -0x1
    addiu $a3, $a3, 0x1
    addiu $v0, $v0, 0x1
    sh $v0, 0x38($sp)
34:
    addu $a0, $s3, $zero
35:
    lh $v0, 0x38($sp)
    andi $a1, $s5, 0xFF
    addu $a2, $s1, $zero
    sll $a3, $a3, 16
    sra $a3, $a3, 16
    jal _Genld
     sw $v0, 0x10($sp)
36:
    lw $ra, 0x60($sp)
    lw $s5, 0x5C($sp)
    lw $s4, 0x58($sp)
    lw $s3, 0x54($sp)
    lw $s2, 0x50($sp)
    lw $s1, 0x4C($sp)
    lw $s0, 0x48($sp)
    ldc1 $f24, 0x78($sp)
    ldc1 $f22, 0x70($sp)
    ldc1 $f20, 0x68($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @library 80083A20 _Ldunscale
.section .text._Ldunscale, "ax", @progbits
.globl _Ldunscale
_Ldunscale:
    lhu $v1, 0x0($a1)
    andi $v0, $v1, 0x7FF0
    srl $a3, $v0, 4
    addu $a2, $a3, $zero
    li $v0, 0x7FF
    bne $a2, $v0, 1f
     addu $t0, $a1, $zero
    sh $zero, 0x0($a0)
    lhu $v0, 0x0($a1)
    andi $v0, $v0, 0xF
    bne $v0, $zero, 4f
     li $v0, 0x2
    lhu $v0, 0x2($a1)
    bne $v0, $zero, 4f
     li $v0, 0x2
    lhu $v0, 0x4($a1)
    bne $v0, $zero, 4f
     li $v0, 0x2
    lhu $v0, 0x6($a1)
    bne $v0, $zero, 4f
     li $v0, 0x2
    j 4f
     li $v0, 0x1
1:
    blez $a2, 2f
     li $v0, -0x1
    andi $v1, $v1, 0x800F
    ori $v1, $v1, 0x3FF0
    sh $v1, 0x0($t0)
    addiu $v1, $a3, -0x3FE
    j 4f
     sh $v1, 0x0($a0)
2:
    bltz $a2, 3f
     addu $v0, $zero, $zero
    j 4f
     sh $zero, 0x0($a0)
3:
    li $v0, 0x2
4:
    jr $ra
     nop

# @library 80083AB8 _Genld
.section .text._Genld, "ax", @progbits
.globl _Genld
_Genld:
    addiu $sp, $sp, -0x30
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    lw $a1, 0x40($sp)
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    sw $s5, 0x24($sp)
    addu $s5, $a3, $zero
    sll $a3, $a3, 16
    sw $ra, 0x28($sp)
    sw $s4, 0x20($sp)
    sw $s0, 0x10($sp)
    bgtz $a3, 1f
     addu $s4, $a1, $zero
    li $s5, 0x1
    lui $s2, %hi(D_8009F1E0)
    addiu $s2, $s2, %lo(D_8009F1E0)
1:
    andi $a0, $s3, 0xFF
    li $a2, 0x66
    beq $a0, $a2, 2f
     xori $v1, $a0, 0x67
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0x47
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 19f
     sll $v0, $a1, 16
    sra $v1, $v0, 16
    slti $v0, $v1, -0x4
    bne $v0, $zero, 16f
     andi $v0, $s3, 0xFF
    lw $v0, 0x24($s1)
    slt $v0, $v1, $v0
    beq $v0, $zero, 16f
     andi $v0, $s3, 0xFF
2:
    beq $a0, $a2, 4f
     addiu $s4, $a1, 0x1
    lw $v0, 0x30($s1)
    andi $v0, $v0, 0x8
    bne $v0, $zero, 3f
     sll $v1, $s5, 16
    lw $v0, 0x24($s1)
    sra $v1, $v1, 16
    slt $v0, $v1, $v0
    bnel $v0, $zero, 3f
     sw $v1, 0x24($s1)
3:
    lw $v1, 0x24($s1)
    sll $v0, $s4, 16
    sra $v0, $v0, 16
    subu $v1, $v1, $v0
    bgez $v1, 4f
     sw $v1, 0x24($s1)
    sw $zero, 0x24($s1)
4:
    sll $v0, $s4, 16
    sra $s3, $v0, 16
    bgtz $s3, 9f
     sll $v0, $s5, 16
    lw $a0, 0x14($s1)
    lw $v1, 0x8($s1)
    addiu $v0, $a0, 0x1
    addu $v1, $v1, $a0
    sw $v0, 0x14($s1)
    li $v0, 0x30
    sb $v0, 0x0($v1)
    lw $v0, 0x24($s1)
    bgtz $v0, 5f
     nop
    lw $v0, 0x30($s1)
    andi $v0, $v0, 0x8
    beq $v0, $zero, 6f
     sll $v0, $s4, 16
5:
    lw $a0, 0x14($s1)
    lw $v1, 0x8($s1)
    addiu $v0, $a0, 0x1
    addu $v1, $v1, $a0
    sw $v0, 0x14($s1)
    li $v0, 0x2E
    sb $v0, 0x0($v1)
    sll $v0, $s4, 16
6:
    lw $v1, 0x24($s1)
    sra $v0, $v0, 16
    subu $v0, $zero, $v0
    slt $v0, $v1, $v0
    bnel $v0, $zero, 7f
     subu $s4, $zero, $v1
7:
    sll $v0, $s4, 16
    lw $a0, 0x24($s1)
    sra $v0, $v0, 16
    subu $v1, $zero, $v0
    sw $v1, 0x18($s1)
    addu $a0, $a0, $v0
    sll $v0, $s5, 16
    sra $v0, $v0, 16
    slt $v0, $a0, $v0
    beq $v0, $zero, 8f
     sw $a0, 0x24($s1)
    addu $s5, $a0, $zero
8:
    addu $a1, $s2, $zero
    lw $v0, 0x8($s1)
    lw $a0, 0x14($s1)
    sll $s0, $s5, 16
    sra $s0, $s0, 16
    addu $a2, $s0, $zero
    sw $s0, 0x1C($s1)
    jal memcpy
     addu $a0, $v0, $a0
    lw $v0, 0x24($s1)
    subu $v0, $v0, $s0
    j 28f
     sw $v0, 0x20($s1)
9:
    sra $s0, $v0, 16
    slt $v0, $s0, $s3
    beq $v0, $zero, 12f
     addu $a1, $s2, $zero
    lw $v0, 0x8($s1)
    lw $a0, 0x14($s1)
    addu $a2, $s0, $zero
    jal memcpy
     addu $a0, $v0, $a0
    lw $v1, 0x14($s1)
    lw $a0, 0x24($s1)
    subu $v0, $s3, $s0
    sw $v0, 0x18($s1)
    addu $v1, $v1, $s0
    bgtz $a0, 10f
     sw $v1, 0x14($s1)
    lw $v0, 0x30($s1)
    andi $v0, $v0, 0x8
    beq $v0, $zero, 11f
     nop
10:
    lw $v0, 0x8($s1)
    lw $v1, 0x14($s1)
    addu $v0, $v0, $v1
    li $v1, 0x2E
    sb $v1, 0x0($v0)
    lw $v0, 0x1C($s1)
    addiu $v0, $v0, 0x1
    sw $v0, 0x1C($s1)
11:
    lw $v0, 0x24($s1)
    j 28f
     sw $v0, 0x20($s1)
12:
    lw $v0, 0x8($s1)
    lw $a0, 0x14($s1)
    addu $a2, $s3, $zero
    jal memcpy
     addu $a0, $v0, $a0
    lw $v0, 0x14($s1)
    lw $v1, 0x24($s1)
    subu $s5, $s5, $s4
    addu $a2, $v0, $s3
    bgtz $v1, 13f
     sw $a2, 0x14($s1)
    lw $v0, 0x30($s1)
    andi $v0, $v0, 0x8
    beq $v0, $zero, 14f
     nop
13:
    lw $v0, 0x8($s1)
    addiu $v1, $a2, 0x1
    sw $v1, 0x14($s1)
    li $v1, 0x2E
    addu $v0, $v0, $a2
    sb $v1, 0x0($v0)
14:
    lw $v1, 0x24($s1)
    sll $v0, $s5, 16
    sra $v0, $v0, 16
    slt $v0, $v1, $v0
    bnel $v0, $zero, 15f
     addu $s5, $v1, $zero
15:
    sll $a1, $s4, 16
    sra $a1, $a1, 16
    addu $a1, $s2, $a1
    lw $v0, 0x8($s1)
    lw $a0, 0x14($s1)
    sll $s0, $s5, 16
    sra $s0, $s0, 16
    addu $a2, $s0, $zero
    jal memcpy
     addu $a0, $v0, $a0
    lw $v0, 0x14($s1)
    lw $v1, 0x24($s1)
    addu $v0, $v0, $s0
    subu $v1, $v1, $s0
    sw $v0, 0x14($s1)
    j 28f
     sw $v1, 0x18($s1)
16:
    xori $v1, $v0, 0x67
    sltiu $a0, $v1, 0x1
    xori $v0, $v0, 0x47
    sltiu $v0, $v0, 0x1
    or $v0, $a0, $v0
    beq $v0, $zero, 19f
     sll $v1, $s5, 16
    lw $v0, 0x24($s1)
    sra $v1, $v1, 16
    slt $v0, $v1, $v0
    bnel $v0, $zero, 17f
     sw $v1, 0x24($s1)
17:
    lw $v0, 0x24($s1)
    addiu $v0, $v0, -0x1
    bgez $v0, 18f
     sw $v0, 0x24($s1)
    sw $zero, 0x24($s1)
18:
    subu $v0, $zero, $a0
    andi $v0, $v0, 0x65
    ori $s3, $v0, 0x45
19:
    lw $a0, 0x14($s1)
    addiu $v0, $a0, 0x1
    sw $v0, 0x14($s1)
    lw $v0, 0x8($s1)
    lbu $v1, 0x0($s2)
    addu $v0, $v0, $a0
    sb $v1, 0x0($v0)
    lw $v0, 0x24($s1)
    bgtz $v0, 20f
     addiu $s2, $s2, 0x1
    lw $v0, 0x30($s1)
    andi $v0, $v0, 0x8
    beq $v0, $zero, 21f
     nop
20:
    lw $a0, 0x14($s1)
    lw $v1, 0x8($s1)
    addiu $v0, $a0, 0x1
    addu $v1, $v1, $a0
    sw $v0, 0x14($s1)
    li $v0, 0x2E
    sb $v0, 0x0($v1)
21:
    lw $v1, 0x24($s1)
    blez $v1, 23f
     addiu $v0, $s5, -0x1
    addu $s5, $v0, $zero
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slt $v0, $v1, $v0
    bnel $v0, $zero, 22f
     addu $s5, $v1, $zero
22:
    addu $a1, $s2, $zero
    lw $v0, 0x8($s1)
    lw $a0, 0x14($s1)
    sll $s0, $s5, 16
    sra $s0, $s0, 16
    addu $a2, $s0, $zero
    jal memcpy
     addu $a0, $v0, $a0
    lw $v0, 0x14($s1)
    lw $v1, 0x24($s1)
    addu $v0, $v0, $s0
    subu $v1, $v1, $s0
    sw $v0, 0x14($s1)
    sw $v1, 0x18($s1)
23:
    lw $v0, 0x8($s1)
    lw $v1, 0x14($s1)
    addu $s2, $v0, $v1
    sb $s3, 0x0($s2)
    sll $v0, $s4, 16
    bltz $v0, 24f
     addiu $s2, $s2, 0x1
    li $v0, 0x2B
    sb $v0, 0x0($s2)
    j 25f
     addiu $s2, $s2, 0x1
24:
    li $v0, 0x2D
    sb $v0, 0x0($s2)
    addiu $s2, $s2, 0x1
    subu $s4, $zero, $s4
25:
    sll $a1, $s4, 16
    sra $a0, $a1, 16
    slti $v0, $a0, 0x64
    bne $v0, $zero, 27f
     lui $v1, 0x6666                      # 0x66660000
    slti $v0, $a0, 0x3E8
    bne $v0, $zero, 26f
     lui $v1, 0x51EB                      # 0x51EB0000
    lui $v0, 0x1062                      # 0x10624DD3
    ori $v0, $v0, 0x4DD3
    mult $a0, $v0
    sra $v0, $a1, 31
    mfhi $t0
    sra $v1, $t0, 6
    subu $v1, $v1, $v0
    addiu $v0, $v1, 0x30
    sb $v0, 0x0($s2)
    addiu $s2, $s2, 0x1
    sll $v0, $v1, 5
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    subu $s4, $a0, $v0
    lui $v1, 0x51EB                      # 0x51EB851F
26:
    ori $v1, $v1, 0x851F
    sll $v0, $s4, 16
    sra $a0, $v0, 16
    mult $a0, $v1
    sra $v0, $v0, 31
    mfhi $t0
    sra $v1, $t0, 5
    subu $v1, $v1, $v0
    addiu $v0, $v1, 0x30
    sb $v0, 0x0($s2)
    addiu $s2, $s2, 0x1
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    subu $s4, $a0, $v0
    lui $v1, 0x6666                      # 0x66666667
27:
    ori $v1, $v1, 0x6667
    sll $v0, $s4, 16
    sra $a0, $v0, 16
    mult $a0, $v1
    sra $v0, $v0, 31
    mfhi $t0
    sra $v1, $t0, 2
    subu $v1, $v1, $v0
    addiu $v0, $v1, 0x30
    sb $v0, 0x0($s2)
    addiu $s2, $s2, 0x1
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    subu $a0, $a0, $v0
    addiu $a0, $a0, 0x30
    sb $a0, 0x0($s2)
    lw $v0, 0x8($s1)
    lw $v1, 0x14($s1)
    addiu $s2, $s2, 0x1
    addu $v0, $v0, $v1
    subu $v0, $s2, $v0
    sw $v0, 0x1C($s1)
28:
    lw $v0, 0x30($s1)
    li $v1, 0x10
    andi $v0, $v0, 0x14
    bne $v0, $v1, 29f
     nop
    lw $v0, 0xC($s1)
    lw $v1, 0x14($s1)
    lw $a0, 0x18($s1)
    addu $v0, $v0, $v1
    addu $v0, $v0, $a0
    lw $v1, 0x1C($s1)
    lw $a0, 0x20($s1)
    lw $a1, 0x28($s1)
    addu $v0, $v0, $v1
    addu $v1, $v0, $a0
    slt $v0, $v1, $a1
    beq $v0, $zero, 29f
     subu $v0, $a1, $v1
    sw $v0, 0x10($s1)
29:
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30
