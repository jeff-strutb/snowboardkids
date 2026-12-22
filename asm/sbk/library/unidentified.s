# Library routines not yet matched with one of Nintendo's names.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 800A1CF0 func_800A1CF0
.section .text.func_800A1CF0, "ax", @progbits
.globl func_800A1CF0
func_800A1CF0:
    addiu $sp, $sp, -0x20
    sw $a1, 0x24($sp)
    sw $a3, 0x2C($sp)
    lw $t8, 0x2C($sp)
    lw $t6, 0x24($sp)
    sw $ra, 0x14($sp)
    sw $a0, 0x20($sp)
    sw $a2, 0x28($sp)
    lbu $t9, 0x0($t8)
    lbu $t7, 0x0($t6)
    beq $t7, $t9, 1f
     nop
    sb $t9, 0x0($t6)
    lw $t0, 0x24($sp)
    lw $a1, 0x28($sp)
    lw $a0, 0x20($sp)
    move $a2, $zero
    jal func_800A84BC
     lbu $a3, 0x0($t0)
    sw $v0, 0x1C($sp)
    lw $t1, 0x1C($sp)
    beq $t1, $zero, 1f
     nop
    b 5f
     move $v0, $t1
1:
    lw $t2, 0x2C($sp)
    lw $t3, 0x28($sp)
    lbu $t4, 0x1($t2)
    sll $t5, $t4, 1
    addu $t8, $t3, $t5
    lhu $at, 0x0($t8)
    sh $at, 0x0($t2)
    lw $t1, 0x20($sp)
    lw $t6, 0x2C($sp)
    lw $t4, 0x60($t1)
    lhu $t0, 0x0($t6)
    slt $at, $t0, $t4
    bne $at, $zero, 2f
     nop
    lbu $t3, 0x0($t6)
    lbu $t5, 0x64($t1)
    slt $at, $t3, $t5
    beq $at, $zero, 2f
     nop
    lbu $t7, 0x1($t6)
    blez $t7, 2f
     slti $at, $t7, 0x80
    bne $at, $zero, 4f
     nop
2:
    lw $t2, 0x2C($sp)
    li $at, 0x1
    lhu $t8, 0x0($t2)
    bne $t8, $at, 3f
     nop
    b 5f
     li $v0, 0x5
3:
    b 5f
     li $v0, 0x3
4:
    move $v0, $zero
5:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @library 800A2674 func_800A2674
.section .text.func_800A2674, "ax", @progbits
.globl func_800A2674
func_800A2674:
    addiu $sp, $sp, -0x50
    lbu $t6, 0x63($sp)
    sw $ra, 0x14($sp)
    sw $a0, 0x50($sp)
    sw $a1, 0x54($sp)
    sw $a2, 0x58($sp)
    sw $a3, 0x5C($sp)
    blez $t6, 1f
     sw $zero, 0x1C($sp)
    li $t7, 0x1
    b 2f
     sw $t7, 0x18($sp)
1:
    lw $t8, 0x50($sp)
    lw $t9, 0x60($t8)
    sw $t9, 0x18($sp)
2:
    lw $t0, 0x18($sp)
    slti $at, $t0, 0x80
    beq $at, $zero, 4f
     sw $t0, 0x4C($sp)
3:
    lw $t2, 0x4C($sp)
    lw $t1, 0x54($sp)
    li $at, 0x3
    sll $t3, $t2, 1
    addu $t4, $t1, $t3
    lhu $t5, 0x0($t4)
    beq $t5, $at, 4f
     nop
    lw $t6, 0x4C($sp)
    addiu $t7, $t6, 0x1
    slti $at, $t7, 0x80
    bne $at, $zero, 3b
     sw $t7, 0x4C($sp)
4:
    lw $t8, 0x4C($sp)
    li $at, 0x80
    bne $t8, $at, 5f
     nop
    lw $t0, 0x5C($sp)
    li $t9, -0x1
    sw $t9, 0x0($t0)
    b 12f
     lw $v0, 0x1C($sp)
5:
    sw $zero, 0x20($sp)
6:
    lw $t2, 0x20($sp)
    addu $t1, $sp, $t2
    sb $zero, 0x24($t1)
    lw $t3, 0x20($sp)
    addiu $t4, $t3, 0x1
    slti $at, $t4, 0x20
    bne $at, $zero, 6b
     sw $t4, 0x20($sp)
    lw $t5, 0x4C($sp)
    lw $t7, 0x64($sp)
    li $t6, 0x1
    sw $t5, 0x48($sp)
    sw $t6, 0x0($t7)
    lw $t8, 0x4C($sp)
    lw $t2, 0x64($sp)
    lw $t0, 0x58($sp)
    addiu $t9, $t8, 0x1
    sw $t9, 0x4C($sp)
    sw $t8, 0x44($sp)
    lw $t1, 0x0($t2)
    slt $at, $t1, $t0
    beq $at, $zero, 10f
     slti $at, $t9, 0x80
    beq $at, $zero, 10f
     nop
7:
    lw $t4, 0x4C($sp)
    lw $t3, 0x54($sp)
    li $at, 0x3
    sll $t5, $t4, 1
    addu $t6, $t3, $t5
    lhu $t7, 0x0($t6)
    bne $t7, $at, 9f
     nop
    lw $t2, 0x44($sp)
    lbu $t8, 0x63($sp)
    addiu $a2, $sp, 0x24
    sll $t0, $t2, 1
    addu $t1, $t3, $t0
    sb $t8, 0x0($t1)
    lw $t5, 0x44($sp)
    lw $t4, 0x54($sp)
    lw $t9, 0x4C($sp)
    sll $t6, $t5, 1
    addu $t7, $t4, $t6
    sb $t9, 0x1($t7)
    lbu $a3, 0x63($sp)
    lw $a1, 0x44($sp)
    jal func_800A28D8
     lw $a0, 0x50($sp)
    sw $v0, 0x1C($sp)
    lw $t2, 0x1C($sp)
    beq $t2, $zero, 8f
     nop
    b 12f
     move $v0, $t2
8:
    lw $t3, 0x4C($sp)
    lw $t0, 0x64($sp)
    sw $t3, 0x44($sp)
    lw $t8, 0x0($t0)
    addiu $t1, $t8, 0x1
    sw $t1, 0x0($t0)
9:
    lw $t5, 0x4C($sp)
    lw $t9, 0x64($sp)
    lw $t6, 0x58($sp)
    addiu $t4, $t5, 0x1
    sw $t4, 0x4C($sp)
    lw $t7, 0x0($t9)
    slt $at, $t7, $t6
    beq $at, $zero, 10f
     nop
    lw $t2, 0x4C($sp)
    slti $at, $t2, 0x80
    bne $at, $zero, 7b
     nop
10:
    lw $t3, 0x48($sp)
    lw $t8, 0x5C($sp)
    li $at, 0x80
    sw $t3, 0x0($t8)
    lw $t1, 0x4C($sp)
    bne $t1, $at, 11f
     nop
    lw $t5, 0x64($sp)
    lw $t0, 0x58($sp)
    lw $t4, 0x0($t5)
    slt $at, $t4, $t0
    beq $at, $zero, 11f
     nop
    lw $t9, 0x44($sp)
    lw $t6, 0x68($sp)
    sw $t9, 0x0($t6)
    b 12f
     lw $v0, 0x1C($sp)
11:
    lw $t3, 0x44($sp)
    lw $t2, 0x54($sp)
    li $t7, 0x1
    sll $t8, $t3, 1
    addu $t1, $t2, $t8
    sh $t7, 0x0($t1)
    lbu $a3, 0x63($sp)
    lw $a1, 0x44($sp)
    lw $a0, 0x50($sp)
    jal func_800A28D8
     addiu $a2, $sp, 0x24
    lw $t5, 0x68($sp)
    sw $v0, 0x1C($sp)
    sw $zero, 0x0($t5)
    lw $v0, 0x1C($sp)
12:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x50
    jr $ra
     nop

# @library 800A28D8 func_800A28D8
.section .text.func_800A28D8, "ax", @progbits
.globl func_800A28D8
func_800A28D8:
    addiu $sp, $sp, -0x28
    sw $a0, 0x28($sp)
    sw $a3, 0x34($sp)
    lbu $t6, 0x37($sp)
    lw $t7, 0x28($sp)
    sw $ra, 0x1C($sp)
    sw $a1, 0x2C($sp)
    sw $a2, 0x30($sp)
    sw $zero, 0x20($sp)
    sb $t6, 0x65($t7)
    jal func_800A87DC
     lw $a0, 0x28($sp)
    sw $v0, 0x20($sp)
    lw $t8, 0x20($sp)
    beq $t8, $zero, 1f
     nop
    b 4f
     move $v0, $t8
1:
    sw $zero, 0x24($sp)
2:
    lw $t9, 0x28($sp)
    lw $t0, 0x2C($sp)
    lw $t2, 0x24($sp)
    lw $a0, 0x4($t9)
    lw $a1, 0x8($t9)
    sll $t1, $t0, 3
    sw $zero, 0x10($sp)
    lw $a3, 0x30($sp)
    jal func_800A72D0
     addu $a2, $t1, $t2
    sw $v0, 0x20($sp)
    lw $t3, 0x20($sp)
    bne $t3, $zero, 3f
     nop
    lw $t4, 0x24($sp)
    addiu $t5, $t4, 0x1
    slti $at, $t5, 0x8
    bne $at, $zero, 2b
     sw $t5, 0x24($sp)
3:
    lw $t6, 0x28($sp)
    sb $zero, 0x65($t6)
    jal func_800A87DC
     lw $a0, 0x28($sp)
    sw $v0, 0x20($sp)
    lw $v0, 0x20($sp)
4:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800A31D0 func_800A31D0
.section .text.func_800A31D0, "ax", @progbits
.globl func_800A31D0
func_800A31D0:
    addiu $sp, $sp, -0x28
    sw $a2, 0x30($sp)
    lbu $t8, 0x33($sp)
    sw $a1, 0x2C($sp)
    lw $t7, 0x2C($sp)
    sll $t9, $t8, 1
    sw $ra, 0x14($sp)
    sw $a0, 0x28($sp)
    sw $a3, 0x34($sp)
    sw $zero, 0x1C($sp)
    addu $t0, $t7, $t9
    lhu $at, 0x0($t0)
    addiu $t6, $sp, 0x24
    sh $at, 0x0($t6)
    lhu $t4, 0x24($sp)
    li $at, 0x1
    beq $t4, $at, 2f
     nop
    lbu $t5, 0x24($sp)
    blez $t5, 1f
     nop
    li $t8, 0x1
    b 4f
     sw $t8, 0x18($sp)
1:
    lw $t7, 0x28($sp)
    lw $t9, 0x60($t7)
    b 4f
     sw $t9, 0x18($sp)
2:
    lbu $t2, 0x3B($sp)
    blez $t2, 3f
     nop
    li $t1, 0x1
    b 4f
     sw $t1, 0x18($sp)
3:
    lw $t6, 0x28($sp)
    lw $t0, 0x60($t6)
    sw $t0, 0x18($sp)
4:
    lbu $t3, 0x25($sp)
    lw $t4, 0x18($sp)
    slt $at, $t3, $t4
    beq $at, $zero, 5f
     nop
    lhu $t5, 0x24($sp)
    li $at, 0x1
    beq $t5, $at, 5f
     nop
    b 13f
     li $v0, 0x3
5:
    addiu $t7, $sp, 0x24
    lhu $at, 0x0($t7)
    lw $t8, 0x3C($sp)
    sh $at, 0x0($t8)
    lw $t1, 0x40($sp)
    li $at, 0x1
    bne $t1, $at, 6f
     nop
    lbu $t3, 0x33($sp)
    lw $t0, 0x2C($sp)
    li $t6, 0x3
    sll $t4, $t3, 1
    addu $t5, $t0, $t4
    sh $t6, 0x0($t5)
6:
    lw $a0, 0x28($sp)
    lbu $a1, 0x33($sp)
    lw $a2, 0x34($sp)
    jal func_800A3408
     lbu $a3, 0x3B($sp)
    sw $v0, 0x1C($sp)
    lw $t9, 0x1C($sp)
    beq $t9, $zero, 7f
     nop
    b 13f
     move $v0, $t9
7:
    lhu $t8, 0x24($sp)
    li $at, 0x1
    bne $t8, $at, 8f
     nop
    b 13f
     move $v0, $zero
8:
    lw $t2, 0x28($sp)
    lhu $t7, 0x24($sp)
    lw $t1, 0x60($t2)
    slt $at, $t7, $t1
    bne $at, $zero, 11f
     nop
9:
    lbu $t6, 0x25($sp)
    lhu $t3, 0x24($sp)
    lw $t4, 0x2C($sp)
    sll $t5, $t6, 1
    sh $t3, 0x20($sp)
    addu $t9, $t4, $t5
    lhu $at, 0x0($t9)
    addiu $t0, $sp, 0x24
    li $t7, 0x3
    sh $at, 0x0($t0)
    lbu $t3, 0x21($sp)
    lw $t1, 0x2C($sp)
    sll $t6, $t3, 1
    addu $t4, $t1, $t6
    sh $t7, 0x0($t4)
    lbu $a3, 0x3B($sp)
    lw $a2, 0x34($sp)
    lbu $a1, 0x21($sp)
    jal func_800A3408
     lw $a0, 0x28($sp)
    sw $v0, 0x1C($sp)
    lw $t5, 0x1C($sp)
    beq $t5, $zero, 10f
     nop
    b 13f
     move $v0, $t5
10:
    lbu $t8, 0x24($sp)
    lbu $t0, 0x3B($sp)
    bne $t8, $t0, 11f
     nop
    lw $t2, 0x28($sp)
    lhu $t9, 0x24($sp)
    lw $t3, 0x60($t2)
    slt $at, $t9, $t3
    beq $at, $zero, 9b
     nop
11:
    lw $t6, 0x28($sp)
    lhu $t1, 0x24($sp)
    lw $t7, 0x60($t6)
    slt $at, $t1, $t7
    bne $at, $zero, 12f
     nop
    lbu $t8, 0x25($sp)
    lw $t5, 0x2C($sp)
    li $t4, 0x3
    sll $t0, $t8, 1
    addu $t2, $t5, $t0
    sh $t4, 0x0($t2)
12:
    addiu $t3, $sp, 0x24
    lhu $at, 0x0($t3)
    lw $t9, 0x3C($sp)
    move $v0, $zero
    sh $at, 0x0($t9)
13:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800A3408 func_800A3408
.section .text.func_800A3408, "ax", @progbits
.globl func_800A3408
func_800A3408:
    addiu $sp, $sp, -0x40
    sw $a0, 0x40($sp)
    sw $a3, 0x4C($sp)
    lbu $t6, 0x4F($sp)
    lw $t7, 0x40($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x44($sp)
    sw $a2, 0x48($sp)
    sw $zero, 0x38($sp)
    sb $t6, 0x65($t7)
    jal func_800A87DC
     lw $a0, 0x40($sp)
    sw $v0, 0x38($sp)
    lw $t8, 0x38($sp)
    beq $t8, $zero, 1f
     nop
    b 4f
     move $v0, $t8
1:
    sw $zero, 0x3C($sp)
2:
    lbu $t0, 0x47($sp)
    lw $t9, 0x40($sp)
    lw $t2, 0x3C($sp)
    sll $t1, $t0, 3
    addiu $a3, $sp, 0x18
    lw $a0, 0x4($t9)
    lw $a1, 0x8($t9)
    jal func_800A7650
     addu $a2, $t1, $t2
    sw $v0, 0x38($sp)
    lw $t3, 0x38($sp)
    beq $t3, $zero, 3f
     nop
    lw $t4, 0x40($sp)
    sb $zero, 0x65($t4)
    jal func_800A87DC
     lw $a0, 0x40($sp)
    b 4f
     lw $v0, 0x38($sp)
3:
    addiu $a0, $sp, 0x18
    jal func_800A7AF0
     li $a1, 0x20
    lw $t5, 0x48($sp)
    lhu $t6, 0x0($t5)
    addu $t7, $v0, $t6
    sh $t7, 0x0($t5)
    lw $t8, 0x3C($sp)
    addiu $t9, $t8, 0x1
    slti $at, $t9, 0x8
    bne $at, $zero, 2b
     sw $t9, 0x3C($sp)
    lw $t0, 0x40($sp)
    sb $zero, 0x65($t0)
    jal func_800A87DC
     lw $a0, 0x40($sp)
    sw $v0, 0x38($sp)
    lw $v0, 0x38($sp)
4:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x40
    jr $ra
     nop

# @library 800A4EE0 alHeapInit
.section .text.alHeapInit, "ax", @progbits
.globl alHeapInit
alHeapInit:
    li $v1, 0x10
    andi $t6, $a1, 0xF
    subu $v0, $v1, $t6
    beq $v1, $v0, 1f
     addu $t7, $a1, $v0
    b 2f
     sw $t7, 0x0($a0)
1:
    sw $a1, 0x0($a0)
2:
    lw $t8, 0x0($a0)
    sw $a2, 0x8($a0)
    sw $zero, 0xC($a0)
    jr $ra
     sw $t8, 0x4($a0)

# @library 800A4F20 alHeapDBAlloc
.section .text.alHeapDBAlloc, "ax", @progbits
.globl alHeapDBAlloc
alHeapDBAlloc:
    lw $t6, 0x10($sp)
    sw $a0, 0x0($sp)
    sw $a1, 0x4($sp)
    multu $a3, $t6
    lw $t9, 0x8($a2)
    lw $t8, 0x0($a2)
    lw $a0, 0x4($a2)
    li $at, -0x10
    addu $t0, $t8, $t9
    move $v1, $zero
    mflo $v0
    addiu $v0, $v0, 0xF
    and $t7, $v0, $at
    addu $t1, $a0, $t7
    sltu $at, $t0, $t1
    bne $at, $zero, 1f
     addu $t2, $a0, $t7
    move $v1, $a0
    sw $t2, 0x4($a2)
1:
    jr $ra
     move $v0, $v1

# @library 800A4F80 alSynAddPlayer
.section .text.alSynAddPlayer, "ax", @progbits
.globl alSynAddPlayer
alSynAddPlayer:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    li $a0, 0x1
    jal osSetIntMask
     sw $a1, 0x1C($sp)
    lw $a2, 0x18($sp)
    lw $a1, 0x1C($sp)
    move $a0, $v0
    lw $t6, 0x20($a2)
    sw $t6, 0x10($a1)
    lw $t7, 0x0($a2)
    sw $t7, 0x0($a1)
    jal osSetIntMask
     sw $a1, 0x0($a2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800A4FD0 func_800A4FD0
.section .text.func_800A4FD0, "ax", @progbits
.globl func_800A4FD0
func_800A4FD0:
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    sw $a2, 0x30($sp)
    lw $a3, 0x14($a0)
    sll $t6, $a2, 16
    sra $a2, $t6, 16
    move $t0, $a0
    beq $a3, $zero, 1f
     move $v1, $zero
    sw $a3, 0x0($a1)
    sw $t0, 0x28($sp)
    sw $a3, 0x24($sp)
    sw $zero, 0x1C($sp)
    jal alUnlink
     move $a0, $a3
    lw $t0, 0x28($sp)
    lw $a0, 0x24($sp)
    jal alLink
     addiu $a1, $t0, 0xC
    b 5f
     lw $v1, 0x1C($sp)
1:
    lw $a3, 0x4($t0)
    beq $a3, $zero, 2f
     move $a0, $a3
    sw $a3, 0x0($a1)
    sw $t0, 0x28($sp)
    sw $a3, 0x24($sp)
    jal alUnlink
     sw $v1, 0x1C($sp)
    lw $t0, 0x28($sp)
    lw $a0, 0x24($sp)
    jal alLink
     addiu $a1, $t0, 0xC
    b 5f
     lw $v1, 0x1C($sp)
2:
    lw $a3, 0xC($t0)
    beql $a3, $zero, 6f
     lw $ra, 0x14($sp)
    lw $t8, 0x8($a3)
3:
    lh $t9, 0x16($t8)
    slt $at, $a2, $t9
    bnel $at, $zero, 4f
     lw $a3, 0x0($a3)
    lw $t1, 0xD8($a3)
    bnel $t1, $zero, 4f
     lw $a3, 0x0($a3)
    sw $a3, 0x0($a1)
    lw $t2, 0x8($a3)
    li $v1, 0x1
    lh $a2, 0x16($t2)
    lw $a3, 0x0($a3)
4:
    bnel $a3, $zero, 3b
     lw $t8, 0x8($a3)
5:
    lw $ra, 0x14($sp)
6:
    addiu $sp, $sp, 0x28
    move $v0, $v1
    jr $ra
     nop

# @library 800A50B8 alSynAllocVoice
.section .text.alSynAllocVoice, "ax", @progbits
.globl alSynAllocVoice
alSynAllocVoice:
    addiu $sp, $sp, -0x30
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a0, 0x30($sp)
    sw $zero, 0x2C($sp)
    lh $t6, 0x0($a2)
    move $s0, $a1
    sh $t6, 0x16($a1)
    lbu $t7, 0x4($a2)
    sw $zero, 0xC($a1)
    sh $t7, 0x1A($a1)
    lh $t8, 0x2($a2)
    sh $zero, 0x14($a1)
    sw $zero, 0x8($a1)
    sh $t8, 0x18($a1)
    lh $a2, 0x0($a2)
    lw $a0, 0x30($sp)
    jal func_800A4FD0
     addiu $a1, $sp, 0x2C
    lw $t9, 0x2C($sp)
    beql $t9, $zero, 4f
     lw $v0, 0x2C($sp)
    beq $v0, $zero, 1f
     lw $a0, 0xC($t9)
    li $t0, 0x200
    sw $t0, 0xD8($t9)
    lw $t1, 0x2C($sp)
    lw $t2, 0x8($t1)
    sw $zero, 0x8($t2)
    jal func_800A5BA0
     sw $a0, 0x28($sp)
    lw $t3, 0x30($sp)
    lw $a0, 0x28($sp)
    li $t5, 0xB
    lw $t4, 0x1C($t3)
    sh $t5, 0x8($v0)
    sw $zero, 0xC($v0)
    sw $t4, 0x4($v0)
    lw $t6, 0x2C($sp)
    li $a1, 0x3
    move $a2, $v0
    lw $t7, 0xD8($t6)
    addiu $t8, $t7, -0x40
    sw $t8, 0x10($v0)
    lw $t9, 0x8($a0)
    jalr $t9
     nop
    jal func_800A5BA0
     nop
    lw $a0, 0x28($sp)
    beq $v0, $zero, 2f
     move $a2, $v0
    lw $t0, 0x30($sp)
    lw $t2, 0x2C($sp)
    li $t5, 0xF
    lw $t1, 0x1C($t0)
    lw $t3, 0xD8($t2)
    sh $t5, 0x8($v0)
    sw $zero, 0x0($v0)
    addu $t4, $t1, $t3
    sw $t4, 0x4($v0)
    lw $t9, 0x8($a0)
    li $a1, 0x3
    jalr $t9
     nop
    b 3f
     lw $t7, 0x2C($sp)
1:
    lw $t6, 0x2C($sp)
    sw $zero, 0xD8($t6)
2:
    lw $t7, 0x2C($sp)
3:
    sw $s0, 0x8($t7)
    lw $t8, 0x2C($sp)
    sw $t8, 0x8($s0)
    lw $v0, 0x2C($sp)
4:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    sltu $t0, $zero, $v0
    move $v0, $t0
    jr $ra
     addiu $sp, $sp, 0x30

# @library 800A5200 alSynStopVoice
.section .text.alSynStopVoice, "ax", @progbits
.globl alSynStopVoice
alSynStopVoice:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lw $t6, 0x8($a1)
    beql $t6, $zero, 2f
     lw $ra, 0x14($sp)
    jal func_800A5BA0
     sw $a1, 0x1C($sp)
    lw $a3, 0x1C($sp)
    beq $v0, $zero, 1f
     move $a2, $v0
    lw $t7, 0x18($sp)
    lw $t9, 0x8($a3)
    li $t2, 0xF
    lw $t8, 0x1C($t7)
    lw $t0, 0xD8($t9)
    sh $t2, 0x8($v0)
    sw $zero, 0x0($v0)
    addu $t1, $t8, $t0
    sw $t1, 0x4($v0)
    lw $t3, 0x8($a3)
    li $a1, 0x3
    lw $a0, 0xC($t3)
    lw $t9, 0x8($a0)
    jalr $t9
     nop
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800A5280 alSynStartVoice
.section .text.alSynStartVoice, "ax", @progbits
.globl alSynStartVoice
alSynStartVoice:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    sw $a2, 0x20($sp)
    lw $t6, 0x8($a1)
    beql $t6, $zero, 2f
     lw $ra, 0x14($sp)
    jal func_800A5BA0
     sw $a1, 0x1C($sp)
    lw $a3, 0x1C($sp)
    beq $v0, $zero, 1f
     move $a2, $v0
    lw $t7, 0x18($sp)
    lw $t9, 0x8($a3)
    li $t2, 0xE
    lw $t8, 0x1C($t7)
    lw $t0, 0xD8($t9)
    sh $t2, 0x8($v0)
    li $a1, 0x3
    addu $t1, $t8, $t0
    sw $t1, 0x4($v0)
    lw $t3, 0x20($sp)
    sw $zero, 0x0($v0)
    sw $t3, 0xC($v0)
    lh $t4, 0x1A($a3)
    sh $t4, 0xA($v0)
    lw $t5, 0x8($a3)
    lw $a0, 0xC($t5)
    lw $t9, 0x8($a0)
    jalr $t9
     nop
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800A5310 alSynSetFXMix
.section .text.alSynSetFXMix, "ax", @progbits
.globl alSynSetFXMix
alSynSetFXMix:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    sw $a2, 0x20($sp)
    lw $t6, 0x8($a1)
    beql $t6, $zero, 4f
     lw $ra, 0x14($sp)
    jal func_800A5BA0
     sw $a1, 0x1C($sp)
    lw $a3, 0x1C($sp)
    beq $v0, $zero, 3f
     move $a2, $v0
    lw $t7, 0x18($sp)
    lw $t9, 0x8($a3)
    li $t2, 0x10
    lw $t8, 0x1C($t7)
    lw $t0, 0xD8($t9)
    sh $t2, 0x8($v0)
    addu $t1, $t8, $t0
    sw $t1, 0x4($v0)
    lbu $v1, 0x23($sp)
    bgez $v1, 1f
     subu $t3, $zero, $v1
    b 2f
     sw $t3, 0xC($v0)
1:
    sw $v1, 0xC($v0)
2:
    sw $zero, 0x0($a2)
    lw $t4, 0x8($a3)
    li $a1, 0x3
    lw $a0, 0xC($t4)
    lw $t9, 0x8($a0)
    jalr $t9
     nop
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800A53B0 alSynSetVol
.section .text.alSynSetVol, "ax", @progbits
.globl alSynSetVol
alSynSetVol:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    sw $a1, 0x24($sp)
    sw $a2, 0x28($sp)
    sw $a3, 0x2C($sp)
    lw $t7, 0x8($a1)
    beql $t7, $zero, 2f
     lw $ra, 0x14($sp)
    jal func_800A5BA0
     sw $a0, 0x20($sp)
    beq $v0, $zero, 1f
     lw $a0, 0x20($sp)
    lw $t9, 0x24($sp)
    lw $t8, 0x1C($a0)
    li $t3, 0xB
    lw $t0, 0x8($t9)
    lw $t1, 0xD8($t0)
    sh $t3, 0x8($v0)
    addu $t2, $t8, $t1
    sw $t2, 0x4($v0)
    lh $t4, 0x2A($sp)
    sw $t4, 0xC($v0)
    sw $v0, 0x1C($sp)
    jal func_800A5A98
     lw $a1, 0x2C($sp)
    lw $a2, 0x1C($sp)
    li $a1, 0x3
    sw $v0, 0x10($a2)
    sw $zero, 0x0($a2)
    lw $t5, 0x24($sp)
    lw $t6, 0x8($t5)
    lw $a0, 0xC($t6)
    lw $t9, 0x8($a0)
    jalr $t9
     nop
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @library 800A5450 alSynSetPan
.section .text.alSynSetPan, "ax", @progbits
.globl alSynSetPan
alSynSetPan:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    sw $a2, 0x20($sp)
    lw $t6, 0x8($a1)
    beql $t6, $zero, 2f
     lw $ra, 0x14($sp)
    jal func_800A5BA0
     sw $a1, 0x1C($sp)
    lw $a3, 0x1C($sp)
    beq $v0, $zero, 1f
     move $a2, $v0
    lw $t7, 0x18($sp)
    lw $t9, 0x8($a3)
    li $t2, 0xC
    lw $t8, 0x1C($t7)
    lw $t0, 0xD8($t9)
    sh $t2, 0x8($v0)
    li $a1, 0x3
    addu $t1, $t8, $t0
    sw $t1, 0x4($v0)
    lbu $t3, 0x23($sp)
    sw $zero, 0x0($v0)
    sw $t3, 0xC($v0)
    lw $t4, 0x8($a3)
    lw $a0, 0xC($t4)
    lw $t9, 0x8($a0)
    jalr $t9
     nop
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800A54E0 alSynSetPitch
.section .text.alSynSetPitch, "ax", @progbits
.globl alSynSetPitch
alSynSetPitch:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    sw $a2, 0x20($sp)
    lw $t6, 0x8($a1)
    beql $t6, $zero, 2f
     lw $ra, 0x14($sp)
    jal func_800A5BA0
     sw $a1, 0x1C($sp)
    lw $a3, 0x1C($sp)
    beq $v0, $zero, 1f
     move $a2, $v0
    lw $t7, 0x18($sp)
    lw $t9, 0x8($a3)
    li $t2, 0x7
    lw $t8, 0x1C($t7)
    lw $t0, 0xD8($t9)
    sh $t2, 0x8($v0)
    li $a1, 0x3
    addu $t1, $t8, $t0
    sw $t1, 0x4($v0)
    lwc1 $f4, 0x20($sp)
    sw $zero, 0x0($v0)
    swc1 $f4, 0xC($v0)
    lw $t3, 0x8($a3)
    lw $a0, 0xC($t3)
    lw $t9, 0x8($a0)
    jalr $t9
     nop
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800A5890 alUnlink
.section .text.alUnlink, "ax", @progbits
.globl alUnlink
alUnlink:
    lw $v0, 0x0($a0)
    beql $v0, $zero, 1f
     lw $v0, 0x4($a0)
    lw $t6, 0x4($a0)
    sw $t6, 0x4($v0)
    lw $v0, 0x4($a0)
1:
    beq $v0, $zero, 2f
     nop
    lw $t7, 0x0($a0)
    sw $t7, 0x0($v0)
2:
    jr $ra
     nop

# @library 800A58C0 alLink
.section .text.alLink, "ax", @progbits
.globl alLink
alLink:
    lw $t6, 0x0($a1)
    sw $a1, 0x4($a0)
    sw $t6, 0x0($a0)
    lw $v0, 0x0($a1)
    beq $v0, $zero, 1f
     nop
    sw $a0, 0x4($v0)
1:
    jr $ra
     sw $a0, 0x0($a1)

# @library 800A58E4 alClose
.section .text.alClose, "ax", @progbits
.globl alClose
alClose:
    lui $t6, %hi(D_800E0060)
    lw $t6, %lo(D_800E0060)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    beql $t6, $zero, 1f
     lw $ra, 0x14($sp)
    jal func_800ABF80
     nop
    lui $at, %hi(D_800E0060)
    sw $zero, %lo(D_800E0060)($at)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800A591C alInit
.section .text.alInit, "ax", @progbits
.globl alInit
alInit:
    lui $v0, %hi(D_800E0060)
    addiu $v0, $v0, %lo(D_800E0060)
    lw $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bnel $t6, $zero, 1f
     lw $ra, 0x14($sp)
    jal func_800A5E70
     sw $a0, 0x0($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800A5A90 func_800A5A90
.section .text.func_800A5A90, "ax", @progbits
.globl func_800A5A90
func_800A5A90:
    jr $ra
     nop

# @library 800A5A98 func_800A5A98
.section .text.func_800A5A98, "ax", @progbits
.globl func_800A5A98
func_800A5A98:
    lw $t6, 0x44($a0)
    mtc1 $a1, $f4
    lui $at, %hi(D_800E1BD0)
    mtc1 $t6, $f8
    cvt.s.w $f6, $f4
    ldc1 $f4, %lo(D_800E1BD0)($at)
    lui $at, 0x3FE0                      # 0.5, a double
    mtc1 $at, $f7
    li $at, -0x10
    cvt.s.w $f10, $f8
    mul.s $f16, $f6, $f10
    mtc1 $zero, $f6
    cvt.d.s $f18, $f16
    div.d $f8, $f18, $f4
    add.d $f10, $f8, $f6
    cvt.s.d $f0, $f10
    trunc.w.s $f16, $f0
    mfc1 $v0, $f16
    nop
    and $t8, $v0, $at
    jr $ra
     move $v0, $t8

# @library 800A5AF0 func_800A5AF0
.section .text.func_800A5AF0, "ax", @progbits
.globl func_800A5AF0
func_800A5AF0:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    sw $a1, 0x1C($sp)
    jal alUnlink
     move $a0, $a1
    lw $a1, 0x18($sp)
    lw $a0, 0x1C($sp)
    jal alLink
     addiu $a1, $a1, 0x14
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800A5B28 func_800A5B28
.section .text.func_800A5B28, "ax", @progbits
.globl func_800A5B28
func_800A5B28:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $s0, 0x14($a0)
    move $s1, $a0
    addiu $s2, $a0, 0x4
    beql $s0, $zero, 2f
     lw $ra, 0x24($sp)
1:
    jal alUnlink
     move $a0, $s0
    move $a0, $s0
    jal alLink
     move $a1, $s2
    lw $s0, 0x14($s1)
    bne $s0, $zero, 1b
     nop
    lw $ra, 0x24($sp)
2:
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 800A5B88 func_800A5B88
.section .text.func_800A5B88, "ax", @progbits
.globl func_800A5B88
func_800A5B88:
    lui $v0, %hi(D_800E0060)
    lw $v0, %lo(D_800E0060)($v0)
    lw $t6, 0x2C($v0)
    sw $t6, 0x0($a0)
    jr $ra
     sw $a0, 0x2C($v0)

# @library 800A5BA0 func_800A5BA0
.section .text.func_800A5BA0, "ax", @progbits
.globl func_800A5BA0
func_800A5BA0:
    lui $v0, %hi(D_800E0060)
    lw $v0, %lo(D_800E0060)($v0)
    move $v1, $zero
    lw $a0, 0x2C($v0)
    beq $a0, $zero, 1f
     nop
    lw $t6, 0x0($a0)
    move $v1, $a0
    sw $t6, 0x2C($v0)
    sw $zero, 0x0($a0)
1:
    jr $ra
     move $v0, $v1

# @library 800A5BD0 func_800A5BD0
.section .text.func_800A5BD0, "ax", @progbits
.globl func_800A5BD0
func_800A5BD0:
    jr $ra
     nop

# @library 800A5BD8 alAudioFrame
.section .text.alAudioFrame, "ax", @progbits
.globl alAudioFrame
alAudioFrame:
    addiu $sp, $sp, -0xB8
    sw $s1, 0x30($sp)
    lui $s1, %hi(D_800E0060)
    lw $s1, %lo(D_800E0060)($s1)
    sw $ra, 0x4C($sp)
    sw $s7, 0x48($sp)
    sw $s6, 0x44($sp)
    sw $s5, 0x40($sp)
    sw $s4, 0x3C($sp)
    sw $s3, 0x38($sp)
    sw $s2, 0x34($sp)
    sw $s0, 0x2C($sp)
    sdc1 $f22, 0x20($sp)
    sdc1 $f20, 0x18($sp)
    sw $a0, 0xB8($sp)
    sw $a1, 0xBC($sp)
    sh $zero, 0xAA($sp)
    lw $t7, 0x0($s1)
    move $s3, $a3
    move $s4, $a0
    bne $t7, $zero, 1f
     move $s5, $a2
    sw $zero, 0x0($a1)
    b 13f
     move $v0, $a0
1:
    sw $zero, 0xB4($sp)
    lw $v0, 0x0($s1)
    lui $v1, 0x7FFF                      # 0x7FFFFFFF
    ori $v1, $v1, 0xFFFF
    beq $v0, $zero, 4f
     li $s2, -0x10
    lw $a0, 0x20($s1)
    lw $t9, 0x10($v0)
2:
    subu $t0, $t9, $a0
    slt $at, $t0, $v1
    beql $at, $zero, 3f
     lw $v0, 0x0($v0)
    sw $v0, 0xB4($sp)
    lw $t1, 0x10($v0)
    lw $a0, 0x20($s1)
    subu $v1, $t1, $a0
    lw $v0, 0x0($v0)
3:
    bnel $v0, $zero, 2b
     lw $t9, 0x10($v0)
4:
    lw $t2, 0xB4($sp)
    lw $a0, 0x20($s1)
    lw $v0, 0x10($t2)
    subu $t3, $v0, $a0
    slt $at, $t3, $s3
    beq $at, $zero, 9f
     sw $v0, 0x1C($s1)
    lui $at, 0x3FE0                      # 0.5, a double
    mtc1 $at, $f23
    lui $at, %hi(D_800E1BD8)
    mtc1 $zero, $f22
    ldc1 $f20, %lo(D_800E1BD8)($at)
5:
    lw $t4, 0x1C($s1)
    lui $s0, 0x7FFF                      # 0x7FFFFFFF
    ori $s0, $s0, 0xFFFF
    and $t5, $t4, $s2
    sw $t5, 0x1C($s1)
    lw $a0, 0xB4($sp)
    lw $t9, 0x8($a0)
    jalr $t9
     nop
    lw $t8, 0x44($s1)
    mtc1 $v0, $f4
    lw $t0, 0xB4($sp)
    mtc1 $t8, $f8
    cvt.s.w $f6, $f4
    lw $t1, 0x10($t0)
    cvt.s.w $f10, $f8
    mul.s $f16, $f6, $f10
    cvt.d.s $f18, $f16
    div.d $f4, $f18, $f20
    add.d $f8, $f4, $f22
    cvt.s.d $f0, $f8
    trunc.w.s $f6, $f0
    mfc1 $v0, $f6
    nop
    addu $t2, $t1, $v0
    sw $t2, 0x10($t0)
    sw $zero, 0xB4($sp)
    lw $v1, 0x0($s1)
    beql $v1, $zero, 8f
     lw $t7, 0xB4($sp)
    lw $a0, 0x20($s1)
    lw $t3, 0x10($v1)
6:
    subu $t4, $t3, $a0
    slt $at, $t4, $s0
    beql $at, $zero, 7f
     lw $v1, 0x0($v1)
    sw $v1, 0xB4($sp)
    lw $t5, 0x10($v1)
    lw $a0, 0x20($s1)
    subu $s0, $t5, $a0
    lw $v1, 0x0($v1)
7:
    bnel $v1, $zero, 6b
     lw $t3, 0x10($v1)
    lw $t7, 0xB4($sp)
8:
    lw $a0, 0x20($s1)
    lw $v0, 0x10($t7)
    subu $t9, $v0, $a0
    slt $at, $t9, $s3
    bne $at, $zero, 5b
     sw $v0, 0x1C($s1)
9:
    lw $t8, 0x1C($s1)
    li $s2, -0x10
    addiu $s7, $sp, 0xAA
    and $t6, $t8, $s2
    blez $s3, 12f
     sw $t6, 0x1C($s1)
    lui $s6, 0x700                       # 0x07000000
10:
    lw $v0, 0x48($s1)
    move $s0, $s3
    slt $at, $v0, $s3
    beq $at, $zero, 11f
     nop
    b 11f
     move $s0, $v0
11:
    sw $s6, 0x0($s4)
    sw $zero, 0x4($s4)
    lw $s2, 0x38($s1)
    li $a1, 0x6
    move $a2, $s5
    lw $t9, 0x8($s2)
    move $a0, $s2
    jalr $t9
     nop
    lw $a3, 0x20($s1)
    addiu $t1, $s4, 0x8
    sw $t1, 0x10($sp)
    lw $t9, 0x4($s2)
    move $a0, $s2
    move $a1, $s7
    jalr $t9
     move $a2, $s0
    lw $t3, 0x20($s1)
    subu $s3, $s3, $s0
    sll $t0, $s0, 2
    addu $t4, $t3, $s0
    move $s4, $v0
    addu $s5, $s5, $t0
    bgtz $s3, 10b
     sw $t4, 0x20($s1)
12:
    lw $t5, 0xB8($sp)
    lw $t6, 0xBC($sp)
    move $a0, $s1
    subu $t7, $s4, $t5
    sra $t8, $t7, 3
    jal func_800A5B28
     sw $t8, 0x0($t6)
    move $v0, $s4
13:
    lw $ra, 0x4C($sp)
    ldc1 $f20, 0x18($sp)
    ldc1 $f22, 0x20($sp)
    lw $s0, 0x2C($sp)
    lw $s1, 0x30($sp)
    lw $s2, 0x34($sp)
    lw $s3, 0x38($sp)
    lw $s4, 0x3C($sp)
    lw $s5, 0x40($sp)
    lw $s6, 0x44($sp)
    lw $s7, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0xB8

# @library 800A5E70 func_800A5E70
.section .text.func_800A5E70, "ax", @progbits
.globl func_800A5E70
func_800A5E70:
    addiu $sp, $sp, -0x78
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lw $s7, 0x14($a1)
    sw $zero, 0x0($a0)
    lw $t6, 0x4($a1)
    sw $zero, 0x20($a0)
    sw $zero, 0x1C($a0)
    sw $t6, 0x3C($a0)
    lw $t7, 0x18($a1)
    li $t8, 0xA0
    sw $t8, 0x48($a0)
    sw $t7, 0x44($a0)
    lw $t9, 0x10($a1)
    move $s6, $a0
    move $fp, $a1
    li $t0, 0x1C
    sw $t9, 0x24($a0)
    sw $t0, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    li $a3, 0x1
    jal alHeapDBAlloc
     move $a2, $s7
    sw $v0, 0x5C($sp)
    jal func_800AC080
     move $a0, $v0
    lw $t1, 0x5C($sp)
    li $t2, 0x4C
    move $a0, $zero
    sw $t1, 0x38($s6)
    sw $t2, 0x10($sp)
    move $a1, $zero
    move $a2, $s7
    jal alHeapDBAlloc
     li $a3, 0x1
    li $t3, 0x1
    sw $v0, 0x34($s6)
    sw $t3, 0x40($s6)
    lw $a3, 0x4($fp)
    li $t4, 0x4
    sw $t4, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    jal alHeapDBAlloc
     move $a2, $s7
    lw $a0, 0x34($s6)
    move $a1, $v0
    jal func_800AC118
     lw $a2, 0x4($fp)
    li $t5, 0x20
    sw $t5, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    move $a2, $s7
    jal alHeapDBAlloc
     li $a3, 0x1
    sw $v0, 0x30($s6)
    lw $a3, 0x4($fp)
    li $t6, 0x4
    sw $t6, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    jal alHeapDBAlloc
     move $a2, $s7
    lw $a0, 0x30($s6)
    move $a1, $v0
    jal func_800AC0C4
     lw $a2, 0x4($fp)
    lbu $t7, 0x1C($fp)
    move $a0, $s6
    move $a2, $fp
    beq $t7, $zero, 1f
     li $a1, 0x2
    move $a1, $zero
    jal func_800AC820
     move $a3, $s7
    b 2f
     sw $zero, 0x4($s6)
1:
    lw $a0, 0x30($s6)
    jal func_800AC8C0
     lw $a2, 0x34($s6)
    sw $zero, 0x4($s6)
2:
    sw $zero, 0x8($s6)
    sw $zero, 0x14($s6)
    sw $zero, 0x18($s6)
    sw $zero, 0xC($s6)
    sw $zero, 0x10($s6)
    lw $a3, 0x4($fp)
    li $t8, 0xDC
    sw $t8, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    jal alHeapDBAlloc
     move $a2, $s7
    lw $t9, 0x4($fp)
    move $s4, $zero
    move $s0, $v0
    blez $t9, 4f
     addiu $a1, $s6, 0x4
    addiu $s1, $v0, 0x8C
    addiu $s2, $v0, 0x58
    addiu $s3, $v0, 0x10
    sw $a1, 0x48($sp)
3:
    lw $a1, 0x48($sp)
    move $s5, $s0
    jal alLink
     move $a0, $s0
    sw $zero, 0x8($s0)
    lw $a1, 0x24($s6)
    move $a0, $s3
    jal func_800AC1F4
     move $a2, $s7
    move $a0, $s3
    li $a1, 0x1
    jal func_800ACA10
     move $a2, $zero
    move $a0, $s2
    jal func_800AC16C
     move $a1, $s7
    move $a0, $s2
    li $a1, 0x1
    jal func_800AD560
     move $a2, $s3
    move $a0, $s1
    jal func_800AC29C
     move $a1, $s7
    move $a0, $s1
    li $a1, 0x1
    jal func_800AD974
     move $a2, $s2
    lw $a0, 0x34($s6)
    li $a1, 0x2
    jal func_800AE4C0
     move $a2, $s1
    addiu $t0, $s5, 0x8C
    sw $t0, 0xC($s5)
    lw $t1, 0x4($fp)
    addiu $s4, $s4, 0x1
    addiu $s0, $s0, 0xDC
    slt $at, $s4, $t1
    addiu $s1, $s1, 0xDC
    addiu $s2, $s2, 0xDC
    bne $at, $zero, 3b
     addiu $s3, $s3, 0xDC
    move $s4, $zero
4:
    lw $a0, 0x5C($sp)
    li $a1, 0x1
    jal func_800AE5D0
     lw $a2, 0x30($s6)
    lw $a3, 0x8($fp)
    li $t2, 0x1C
    sw $t2, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    jal alHeapDBAlloc
     move $a2, $s7
    sw $zero, 0x2C($s6)
    lw $t3, 0x8($fp)
    move $v1, $v0
    blezl $t3, 6f
     sw $s7, 0x28($s6)
    lw $t4, 0x2C($s6)
5:
    addiu $s4, $s4, 0x1
    sw $t4, 0x0($v1)
    sw $v1, 0x2C($s6)
    lw $t5, 0x8($fp)
    addiu $v1, $v1, 0x1C
    slt $at, $s4, $t5
    bnel $at, $zero, 5b
     lw $t4, 0x2C($s6)
    sw $s7, 0x28($s6)
6:
    lw $ra, 0x44($sp)
    lw $fp, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @library 800A64D0 func_800A64D0
.section .text.func_800A64D0, "ax", @progbits
.globl func_800A64D0
func_800A64D0:
    lui $k0, %hi(func_800A64E0)
    addiu $k0, $k0, %lo(func_800A64E0)
    jr $k0
     nop

# @library 800A64E0 func_800A64E0
.section .text.func_800A64E0, "ax", @progbits
.globl func_800A64E0
func_800A64E0:
    lui $k0, %hi(D_8015F2D0)
    addiu $k0, $k0, %lo(D_8015F2D0)
    sd $at, 0x20($k0)
    mfc0 $k1, $12                        # Status
    sw $k1, 0x118($k0)
    li $at, -0x4
    and $k1, $k1, $at
    mtc0 $k1, $12                        # Status
    sd $t0, 0x58($k0)
    sd $t1, 0x60($k0)
    sd $t2, 0x68($k0)
    sw $zero, 0x18($k0)
    mfc0 $t0, $13                        # Cause
    move $t0, $k0
    lui $k0, %hi(D_800E0090)
    lw $k0, %lo(D_800E0090)($k0)
    ld $t1, 0x20($t0)
    sd $t1, 0x20($k0)
    ld $t1, 0x118($t0)
    sd $t1, 0x118($k0)
    ld $t1, 0x58($t0)
    sd $t1, 0x58($k0)
    ld $t1, 0x60($t0)
    sd $t1, 0x60($k0)
    ld $t1, 0x68($t0)
    sd $t1, 0x68($k0)
    lw $k1, 0x118($k0)
    mflo $t0
    sd $t0, 0x108($k0)
    mfhi $t0
    andi $t1, $k1, 0xFF00
    sd $v0, 0x28($k0)
    sd $v1, 0x30($k0)
    sd $a0, 0x38($k0)
    sd $a1, 0x40($k0)
    sd $a2, 0x48($k0)
    sd $a3, 0x50($k0)
    sd $t3, 0x70($k0)
    sd $t4, 0x78($k0)
    sd $t5, 0x80($k0)
    sd $t6, 0x88($k0)
    sd $t7, 0x90($k0)
    sd $s0, 0x98($k0)
    sd $s1, 0xA0($k0)
    sd $s2, 0xA8($k0)
    sd $s3, 0xB0($k0)
    sd $s4, 0xB8($k0)
    sd $s5, 0xC0($k0)
    sd $s6, 0xC8($k0)
    sd $s7, 0xD0($k0)
    sd $t8, 0xD8($k0)
    sd $t9, 0xE0($k0)
    sd $gp, 0xE8($k0)
    sd $sp, 0xF0($k0)
    sd $fp, 0xF8($k0)
    sd $ra, 0x100($k0)
    beq $t1, $zero, 1f
     sd $t0, 0x110($k0)
    lui $t0, %hi(D_800DF2E0)
    addiu $t0, $t0, %lo(D_800DF2E0)
    lw $t0, 0x0($t0)
    li $at, -0x1
    xor $t2, $t0, $at
    lui $at, 0xFFFF                      # 0xFFFF00FF
    andi $t2, $t2, 0xFF00
    ori $at, $at, 0xFF
    or $t4, $t1, $t2
    and $t3, $k1, $at
    andi $t0, $t0, 0xFF00
    or $t3, $t3, $t4
    and $t1, $t1, $t0
    and $k1, $k1, $at
    sw $t3, 0x118($k0)
    or $k1, $k1, $t1
1:
    lui $t1, %hi(MI_INTR_MASK_REG)
    lw $t1, %lo(MI_INTR_MASK_REG)($t1)
    beq $t1, $zero, 2f
     nop
    lui $t0, %hi(D_800DF2E0)
    addiu $t0, $t0, %lo(D_800DF2E0)
    lw $t0, 0x0($t0)
    lw $t4, 0x128($k0)
    li $at, -0x1
    srl $t0, $t0, 16
    xor $t0, $t0, $at
    andi $t0, $t0, 0x3F
    and $t0, $t0, $t4
    or $t1, $t1, $t0
2:
    sw $t1, 0x128($k0)
    mfc0 $t0, $14                        # EPC
    sw $t0, 0x11C($k0)
    lw $t0, 0x18($k0)
    beq $t0, $zero, 3f
     nop
    cfc1 $t0, $31
    nop
    sw $t0, 0x12C($k0)
    sdc1 $f0, 0x130($k0)
    sdc1 $f2, 0x138($k0)
    sdc1 $f4, 0x140($k0)
    sdc1 $f6, 0x148($k0)
    sdc1 $f8, 0x150($k0)
    sdc1 $f10, 0x158($k0)
    sdc1 $f12, 0x160($k0)
    sdc1 $f14, 0x168($k0)
    sdc1 $f16, 0x170($k0)
    sdc1 $f18, 0x178($k0)
    sdc1 $f20, 0x180($k0)
    sdc1 $f22, 0x188($k0)
    sdc1 $f24, 0x190($k0)
    sdc1 $f26, 0x198($k0)
    sdc1 $f28, 0x1A0($k0)
    sdc1 $f30, 0x1A8($k0)
3:
    mfc0 $t0, $13                        # Cause
    sw $t0, 0x120($k0)
    li $t1, 0x2
    sh $t1, 0x10($k0)
    andi $t1, $t0, 0x7C
    li $t2, 0x24
    beq $t1, $t2, 15f
     nop
    li $t2, 0x2C
    beq $t1, $t2, func_800A6A14_plus_B4
     nop
    li $t2, 0x0
    bne $t1, $t2, 18f
     nop
    and $s0, $k1, $t0
4:
    andi $t1, $s0, 0xFF00
    srl $t2, $t1, 12
    bne $t2, $zero, 5f
     nop
    srl $t2, $t1, 8
    addi $t2, $t2, 0x10
5:
    lui $at, %hi(D_800E1BE0)
    addu $at, $at, $t2
    lbu $t2, %lo(D_800E1BE0)($at)
    lui $at, %hi(D_800E1C00)
    addu $at, $at, $t2
    lw $t2, %lo(D_800E1C00)($at)
    jr $t2
     nop
    li $at, -0x2001
    b 4b
     and $s0, $s0, $at
    li $at, -0x4001
    b 4b
     and $s0, $s0, $at
    mfc0 $t1, $11                        # Compare
    mtc0 $t1, $11                        # Compare
    jal func_800A6A14
     li $a0, 0x18
    lui $at, 0xFFFF                      # 0xFFFF7FFF
    ori $at, $at, 0x7FFF
    b 4b
     and $s0, $s0, $at
    li $at, -0x801
    and $s0, $s0, $at
    li $t2, 0x4
    lui $at, %hi(D_800E00B0)
    addu $at, $at, $t2
    lw $t2, %lo(D_800E00B0)($at)
    lui $sp, %hi(D_8015F480)
    addiu $sp, $sp, %lo(D_8015F480)
    li $a0, 0x10
    beq $t2, $zero, 6f
     addiu $sp, $sp, 0xFF0
    jalr $t2
     nop
    beq $v0, $zero, 6f
     li $a0, 0x10
    b 16f
     nop
6:
    jal func_800A6A14
     nop
    b 4b
     nop
    lui $t0, %hi(D_800DF2E0)
    addiu $t0, $t0, %lo(D_800DF2E0)
    lw $t0, 0x0($t0)
    lui $s1, %hi(MI_INTR_REG)
    lw $s1, %lo(MI_INTR_REG)($s1)
    srl $t0, $t0, 16
    and $s1, $s1, $t0
    andi $t1, $s1, 0x1
    beq $t1, $zero, 8f
     nop
    lui $t4, %hi(SP_STATUS_REG)
    lw $t4, %lo(SP_STATUS_REG)($t4)
    li $t1, 0x8
    lui $at, %hi(SP_STATUS_REG)
    andi $t4, $t4, 0x300
    andi $s1, $s1, 0x3E
    beq $t4, $zero, 7f
     sw $t1, %lo(SP_STATUS_REG)($at)
    jal func_800A6A14
     li $a0, 0x20
    beq $s1, $zero, 13f
     nop
    b 8f
     nop
7:
    jal func_800A6A14
     li $a0, 0x58
    beq $s1, $zero, 13f
     nop
8:
    andi $t1, $s1, 0x8
    beq $t1, $zero, 9f
     lui $at, %hi(VI_CURRENT_REG)
    andi $s1, $s1, 0x37
    sw $zero, %lo(VI_CURRENT_REG)($at)
    jal func_800A6A14
     li $a0, 0x38
    beq $s1, $zero, 13f
     nop
9:
    andi $t1, $s1, 0x4
    beq $t1, $zero, 10f
     nop
    li $t1, 0x1
    lui $at, %hi(AI_STATUS_REG)
    andi $s1, $s1, 0x3B
    sw $t1, %lo(AI_STATUS_REG)($at)
    jal func_800A6A14
     li $a0, 0x30
    beq $s1, $zero, 13f
     nop
10:
    andi $t1, $s1, 0x2
    beq $t1, $zero, 11f
     lui $at, %hi(SI_STATUS_REG)
    andi $s1, $s1, 0x3D
    sw $zero, %lo(SI_STATUS_REG)($at)
    jal func_800A6A14
     li $a0, 0x28
    beq $s1, $zero, 13f
     nop
11:
    andi $t1, $s1, 0x10
    beq $t1, $zero, 12f
     nop
    li $t1, 0x2
    lui $at, %hi(PI_STATUS_REG)
    andi $s1, $s1, 0x2F
    sw $t1, %lo(PI_STATUS_REG)($at)
    jal func_800A6A14
     li $a0, 0x40
    beq $s1, $zero, 13f
     nop
12:
    andi $t1, $s1, 0x20
    beq $t1, $zero, 13f
     nop
    li $t1, 0x800
    lui $at, %hi(MI_MODE_REG)
    andi $s1, $s1, 0x1F
    sw $t1, %lo(MI_MODE_REG)($at)
    jal func_800A6A14
     li $a0, 0x48
13:
    li $at, -0x401
    b 4b
     and $s0, $s0, $at
    lw $k1, 0x118($k0)
    li $at, -0x1001
    lui $t1, %hi(D_800DF2DC)
    and $k1, $k1, $at
    sw $k1, 0x118($k0)
    addiu $t1, $t1, %lo(D_800DF2DC)
    lw $t2, 0x0($t1)
    beq $t2, $zero, 14f
     li $at, -0x1001
    b 16f
     and $s0, $s0, $at
14:
    li $t2, 0x1
    sw $t2, 0x0($t1)
    jal func_800A6A14
     li $a0, 0x70
    lui $t2, %hi(D_800E0088)
    lw $t2, %lo(D_800E0088)($t2)
    li $at, -0x1001
    and $s0, $s0, $at
    lw $k1, 0x118($t2)
    and $k1, $k1, $at
    b 16f
     sw $k1, 0x118($t2)
    li $at, -0x201
    and $t0, $t0, $at
    mtc0 $t0, $13                        # Cause
    jal func_800A6A14
     li $a0, 0x8
    li $at, -0x201
    b 4b
     and $s0, $s0, $at
    li $at, -0x101
    and $t0, $t0, $at
    mtc0 $t0, $13                        # Cause
    jal func_800A6A14
     li $a0, 0x0
    li $at, -0x101
    b 4b
     and $s0, $s0, $at
15:
    li $t1, 0x1
    sh $t1, 0x12($k0)
    jal func_800A6A14
     li $a0, 0x50
    b 16f
     nop
16:
    lui $t2, %hi(D_800E0088)
    lw $t2, %lo(D_800E0088)($t2)
    lw $t1, 0x4($k0)
    lw $t3, 0x4($t2)
    slt $at, $t1, $t3
    beq $at, $zero, 17f
     nop
    lui $a0, %hi(D_800E0088)
    move $a1, $k0
    jal __osEnqueueThread
     addiu $a0, $a0, %lo(D_800E0088)
    j func_800A6C54
     nop
.globl func_800A64E0_plus_4EC
func_800A64E0_plus_4EC:
17:
    lui $t1, %hi(D_800E0088)
    addiu $t1, $t1, %lo(D_800E0088)
    lw $t2, 0x0($t1)
    sw $t2, 0x0($k0)
    j func_800A6C54
     sw $k0, 0x0($t1)
.globl func_800A64E0_plus_504
func_800A64E0_plus_504:
18:
    lui $at, %hi(D_800E0094)
    sw $k0, %lo(D_800E0094)($at)
    li $t1, 0x1
    sh $t1, 0x10($k0)
    li $t1, 0x2
    sh $t1, 0x12($k0)
    mfc0 $t2, $8                         # BadVAddr
    sw $t2, 0x124($k0)
    jal func_800A6A14
     li $a0, 0x60
    j func_800A6C54
     nop

# @library 800A6A14 func_800A6A14
.section .text.func_800A6A14, "ax", @progbits
.globl func_800A6A14
func_800A6A14:
    lui $t2, %hi(D_8015C980)
    addiu $t2, $t2, %lo(D_8015C980)
    addu $t2, $t2, $a0
    lw $t1, 0x0($t2)
    move $s2, $ra
    beq $t1, $zero, 3f
     nop
    lw $t3, 0x8($t1)
    lw $t4, 0x10($t1)
    slt $at, $t3, $t4
    beq $at, $zero, 3f
     nop
    lw $t5, 0xC($t1)
    addu $t5, $t5, $t3
    div $zero, $t5, $t4
    bne $t4, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $t4, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $t5, $at, 2f
     nop
    break 6
2:
    lw $t4, 0x14($t1)
    mfhi $t5
    sll $t5, $t5, 2
    addu $t4, $t4, $t5
    lw $t5, 0x4($t2)
    addiu $t2, $t3, 0x1
    sw $t5, 0x0($t4)
    sw $t2, 0x8($t1)
    lw $t2, 0x0($t1)
    lw $t3, 0x0($t2)
    beq $t3, $zero, 3f
     nop
    jal __osPopThread
     move $a0, $t1
    move $t2, $v0
    lui $a0, %hi(D_800E0088)
    move $a1, $t2
    jal __osEnqueueThread
     addiu $a0, $a0, %lo(D_800E0088)
3:
    jr $s2
     nop
.globl func_800A6A14_plus_B4
func_800A6A14_plus_B4:
    lui $at, 0x3000                      # 0x30000000
    and $t1, $t0, $at
    srl $t1, $t1, 28
    li $t2, 0x1
    bne $t1, $t2, func_800A64E0_plus_504
     nop
    lw $k1, 0x118($k0)
    lui $at, 0x2000                      # 0x20000000
    li $t1, 0x1
    or $k1, $k1, $at
    sw $t1, 0x18($k0)
    b func_800A64E0_plus_4EC
     sw $k1, 0x118($k0)

# @library 800A6C54 func_800A6C54
.section .text.func_800A6C54, "ax", @progbits
.globl func_800A6C54
func_800A6C54:
    lui $a0, %hi(D_800E0088)
    jal __osPopThread
     addiu $a0, $a0, %lo(D_800E0088)
    lui $at, %hi(D_800E0090)
    sw $v0, %lo(D_800E0090)($at)
    li $t0, 0x4
    sh $t0, 0x10($v0)
    move $k0, $v0
    lui $t0, %hi(D_800DF2E0)
    lw $k1, 0x118($k0)
    addiu $t0, $t0, %lo(D_800DF2E0)
    lw $t0, 0x0($t0)
    lui $at, 0xFFFF                      # 0xFFFF00FF
    andi $t1, $k1, 0xFF00
    ori $at, $at, 0xFF
    andi $t0, $t0, 0xFF00
    and $t1, $t1, $t0
    and $k1, $k1, $at
    or $k1, $k1, $t1
    mtc0 $k1, $12                        # Status
    ld $k1, 0x108($k0)
    ld $at, 0x20($k0)
    ld $v0, 0x28($k0)
    mtlo $k1
    ld $k1, 0x110($k0)
    ld $v1, 0x30($k0)
    ld $a0, 0x38($k0)
    ld $a1, 0x40($k0)
    ld $a2, 0x48($k0)
    ld $a3, 0x50($k0)
    ld $t0, 0x58($k0)
    ld $t1, 0x60($k0)
    ld $t2, 0x68($k0)
    ld $t3, 0x70($k0)
    ld $t4, 0x78($k0)
    ld $t5, 0x80($k0)
    ld $t6, 0x88($k0)
    ld $t7, 0x90($k0)
    ld $s0, 0x98($k0)
    ld $s1, 0xA0($k0)
    ld $s2, 0xA8($k0)
    ld $s3, 0xB0($k0)
    ld $s4, 0xB8($k0)
    ld $s5, 0xC0($k0)
    ld $s6, 0xC8($k0)
    ld $s7, 0xD0($k0)
    ld $t8, 0xD8($k0)
    ld $t9, 0xE0($k0)
    ld $gp, 0xE8($k0)
    mthi $k1
    ld $sp, 0xF0($k0)
    ld $fp, 0xF8($k0)
    ld $ra, 0x100($k0)
    lw $k1, 0x11C($k0)
    mtc0 $k1, $14                        # EPC
    lw $k1, 0x18($k0)
    beq $k1, $zero, 1f
     nop
    lw $k1, 0x12C($k0)
    ctc1 $k1, $31
    ldc1 $f0, 0x130($k0)
    ldc1 $f2, 0x138($k0)
    ldc1 $f4, 0x140($k0)
    ldc1 $f6, 0x148($k0)
    ldc1 $f8, 0x150($k0)
    ldc1 $f10, 0x158($k0)
    ldc1 $f12, 0x160($k0)
    ldc1 $f14, 0x168($k0)
    ldc1 $f16, 0x170($k0)
    ldc1 $f18, 0x178($k0)
    ldc1 $f20, 0x180($k0)
    ldc1 $f22, 0x188($k0)
    ldc1 $f24, 0x190($k0)
    ldc1 $f26, 0x198($k0)
    ldc1 $f28, 0x1A0($k0)
    ldc1 $f30, 0x1A8($k0)
1:
    lw $k1, 0x128($k0)
    lui $k0, %hi(D_800DF2E0)
    addiu $k0, $k0, %lo(D_800DF2E0)
    lw $k0, 0x0($k0)
    srl $k0, $k0, 16
    and $k1, $k1, $k0
    sll $k1, $k1, 1
    lui $k0, %hi(D_800E1B00)
    addiu $k0, $k0, %lo(D_800E1B00)
    addu $k1, $k1, $k0
    lhu $k1, 0x0($k1)
    lui $k0, %hi(MI_INTR_MASK_REG)
    addiu $k0, $k0, %lo(MI_INTR_MASK_REG)
    sw $k1, 0x0($k0)
    nop
    nop
    nop
    nop
    eret

# @library 800A6DD0 func_800A6DD0
.section .text.func_800A6DD0, "ax", @progbits
.globl func_800A6DD0
func_800A6DD0:
    jal func_800AEF40
     move $a0, $zero
    nop
    nop
    addiu $sp, $sp, -0x40
    sw $ra, 0x14($sp)
    li $t6, 0x3
    sw $a0, 0x40($sp)
    sw $a1, 0x44($sp)
    sw $zero, 0x3C($sp)
    sb $zero, 0x1F($sp)
    jal __osSiGetAccess
     sw $t6, 0x18($sp)
1:
    jal func_800A6F80
     move $a0, $zero
    lui $a1, %hi(D_8015F130)
    addiu $a1, $a1, %lo(D_8015F130)
    jal __osSiRawStartDma
     li $a0, 0x1
    sw $v0, 0x3C($sp)
    lw $a0, 0x40($sp)
    addiu $a1, $sp, 0x38
    jal osRecvMesg
     li $a2, 0x1
    lui $a1, %hi(D_8015F130)
    addiu $a1, $a1, %lo(D_8015F130)
    jal __osSiRawStartDma
     move $a0, $zero
    sw $v0, 0x3C($sp)
    lw $a0, 0x40($sp)
    addiu $a1, $sp, 0x38
    jal osRecvMesg
     li $a2, 0x1
    addiu $a0, $sp, 0x37
    jal func_800A707C
     addiu $a1, $sp, 0x24
    lui $t7, %hi(D_8015CA41)
    lbu $t7, %lo(D_8015CA41)($t7)
    sw $zero, 0x20($sp)
    blez $t7, 4f
     nop
2:
    lw $t8, 0x20($sp)
    sll $t9, $t8, 2
    addu $t0, $sp, $t9
    lbu $t0, 0x26($t0)
    andi $t1, $t0, 0x4
    bne $t1, $zero, 3f
     nop
    lw $t2, 0x18($sp)
    addiu $t3, $t2, -0x1
    b 4f
     sw $t3, 0x18($sp)
3:
    lw $t4, 0x20($sp)
    lui $t6, %hi(D_8015CA41)
    lbu $t6, %lo(D_8015CA41)($t6)
    addiu $t5, $t4, 0x1
    sw $t5, 0x20($sp)
    slt $at, $t5, $t6
    bne $at, $zero, 2b
     nop
4:
    lui $t7, %hi(D_8015CA41)
    lbu $t7, %lo(D_8015CA41)($t7)
    lw $t8, 0x20($sp)
    bne $t7, $t8, 5f
     nop
    sw $zero, 0x18($sp)
5:
    lw $t9, 0x18($sp)
    bgtz $t9, 1b
     nop
    lui $t0, %hi(D_8015CA41)
    lbu $t0, %lo(D_8015CA41)($t0)
    sw $zero, 0x20($sp)
    blez $t0, 8f
     nop
6:
    lw $t1, 0x20($sp)
    addiu $t3, $sp, 0x24
    sll $t2, $t1, 2
    addu $t4, $t2, $t3
    lbu $t5, 0x3($t4)
    bne $t5, $zero, 7f
     nop
    lbu $t6, 0x2($t4)
    andi $t7, $t6, 0x1
    beq $t7, $zero, 7f
     nop
    lbu $t8, 0x1F($sp)
    li $t9, 0x1
    sllv $t0, $t9, $t1
    or $t2, $t8, $t0
    sb $t2, 0x1F($sp)
7:
    lw $t3, 0x20($sp)
    lui $t4, %hi(D_8015CA41)
    lbu $t4, %lo(D_8015CA41)($t4)
    addiu $t5, $t3, 0x1
    sw $t5, 0x20($sp)
    slt $at, $t5, $t4
    bne $at, $zero, 6b
     nop
8:
    jal __osSiRelAccess
     nop
    lbu $t6, 0x1F($sp)
    lw $t7, 0x44($sp)
    sb $t6, 0x0($t7)
    lw $ra, 0x14($sp)
    lw $v0, 0x3C($sp)
    addiu $sp, $sp, 0x40
    jr $ra
     nop

# @library 800A6F80 func_800A6F80
.section .text.func_800A6F80, "ax", @progbits
.globl func_800A6F80
func_800A6F80:
    addiu $sp, $sp, -0x10
    andi $a0, $a0, 0xFF
    lui $at, %hi(D_8015CA40)
    sb $a0, %lo(D_8015CA40)($at)
    sw $zero, 0x0($sp)
1:
    lw $t6, 0x0($sp)
    lw $t8, 0x0($sp)
    lui $at, %hi(D_8015F130)
    sll $t7, $t6, 2
    addu $at, $at, $t7
    sw $zero, %lo(D_8015F130)($at)
    addiu $t9, $t8, 0x1
    slti $at, $t9, 0x10
    bne $at, $zero, 1b
     sw $t9, 0x0($sp)
    lui $t9, %hi(D_8015CA41)
    lbu $t9, %lo(D_8015CA41)($t9)
    lui $t1, %hi(D_8015F130)
    li $t0, 0x1
    lui $at, %hi(D_8015F16C)
    addiu $t1, $t1, %lo(D_8015F130)
    li $t2, 0xFF
    li $t3, 0x1
    li $t4, 0x3
    li $t5, 0xFF
    li $t6, 0xFF
    li $t7, 0xFF
    li $t8, 0xFF
    sw $t0, %lo(D_8015F16C)($at)
    sw $t1, 0xC($sp)
    sb $t2, 0x4($sp)
    sb $t3, 0x5($sp)
    sb $t4, 0x6($sp)
    sb $a0, 0x7($sp)
    sb $t5, 0x8($sp)
    sb $t6, 0x9($sp)
    sb $t7, 0xA($sp)
    sb $t8, 0xB($sp)
    blez $t9, 3f
     sw $zero, 0x0($sp)
2:
    addiu $t1, $sp, 0x4
    lw $at, 0x0($t1)
    lw $t0, 0xC($sp)
    lui $t8, %hi(D_8015CA41)
    swl $at, 0x0($t0)
    swr $at, 0x3($t0)
    lw $t3, 0x4($t1)
    swl $t3, 0x4($t0)
    swr $t3, 0x7($t0)
    lw $t6, 0x0($sp)
    lbu $t8, %lo(D_8015CA41)($t8)
    lw $t4, 0xC($sp)
    addiu $t7, $t6, 0x1
    slt $at, $t7, $t8
    addiu $t5, $t4, 0x8
    sw $t7, 0x0($sp)
    bne $at, $zero, 2b
     sw $t5, 0xC($sp)
3:
    lw $t2, 0xC($sp)
    li $t9, 0xFE
    addiu $sp, $sp, 0x10
    jr $ra
     sb $t9, 0x0($t2)

# @library 800A707C func_800A707C
.section .text.func_800A707C, "ax", @progbits
.globl func_800A707C
func_800A707C:
    lui $t7, %hi(D_8015CA41)
    lbu $t7, %lo(D_8015CA41)($t7)
    addiu $sp, $sp, -0x18
    lui $t6, %hi(D_8015F130)
    addiu $t6, $t6, %lo(D_8015F130)
    sb $zero, 0x7($sp)
    sw $t6, 0x14($sp)
    blez $t7, 3f
     sw $zero, 0x8($sp)
1:
    lw $t9, 0x14($sp)
    addiu $t8, $sp, 0xC
    lwl $at, 0x0($t9)
    lwr $at, 0x3($t9)
    sw $at, 0x0($t8)
    lwl $t1, 0x4($t9)
    lwr $t1, 0x7($t9)
    sw $t1, 0x4($t8)
    lbu $t2, 0xE($sp)
    andi $t3, $t2, 0xC0
    sra $t4, $t3, 4
    sb $t4, 0x3($a1)
    lbu $t5, 0x3($a1)
    bne $t5, $zero, 2f
     nop
    lbu $t6, 0x11($sp)
    lbu $t0, 0x10($sp)
    li $t3, 0x1
    sll $t7, $t6, 8
    or $t8, $t7, $t0
    sh $t8, 0x0($a1)
    lbu $t9, 0x12($sp)
    sb $t9, 0x2($a1)
    lw $t2, 0x8($sp)
    lbu $t1, 0x7($sp)
    sllv $t4, $t3, $t2
    or $t5, $t1, $t4
    sb $t5, 0x7($sp)
2:
    lw $t6, 0x8($sp)
    lui $t9, %hi(D_8015CA41)
    lbu $t9, %lo(D_8015CA41)($t9)
    lw $t0, 0x14($sp)
    addiu $t7, $t6, 0x1
    slt $at, $t7, $t9
    addiu $t8, $t0, 0x8
    sw $t8, 0x14($sp)
    sw $t7, 0x8($sp)
    bne $at, $zero, 1b
     addiu $a1, $a1, 0x4
3:
    lbu $t3, 0x7($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     sb $t3, 0x0($a0)

# @library 800A7150 func_800A7150
.section .text.func_800A7150, "ax", @progbits
.globl func_800A7150
func_800A7150:
    addiu $sp, $sp, -0x10
    andi $a0, $a0, 0xFFFF
    sb $zero, 0xF($sp)
    sw $zero, 0x8($sp)
1:
    lbu $t6, 0xF($sp)
    andi $t7, $t6, 0x10
    beq $t7, $zero, 2f
     nop
    li $t8, 0x15
    b 3f
     sb $t8, 0xE($sp)
2:
    sb $zero, 0xE($sp)
3:
    lbu $t9, 0xF($sp)
    andi $t1, $a0, 0x400
    sll $t0, $t9, 1
    beq $t1, $zero, 4f
     sb $t0, 0xF($sp)
    b 5f
     li $a1, 0x1
4:
    move $a1, $zero
5:
    lbu $t2, 0xF($sp)
    lw $t0, 0x8($sp)
    lbu $t7, 0xE($sp)
    andi $t3, $a1, 0xFF
    sll $t5, $a0, 1
    or $t4, $t2, $t3
    move $a0, $t5
    andi $t8, $t4, 0xFF
    addiu $t1, $t0, 0x1
    slti $at, $t1, 0x10
    sb $t4, 0xF($sp)
    andi $t6, $a0, 0xFFFF
    xor $t9, $t8, $t7
    sw $t1, 0x8($sp)
    move $a0, $t6
    bne $at, $zero, 1b
     sb $t9, 0xF($sp)
    lbu $v0, 0xF($sp)
    addiu $sp, $sp, 0x10
    andi $t2, $v0, 0x1F
    move $v0, $t2
    andi $t3, $v0, 0xFF
    jr $ra
     move $v0, $t3

# @library 800A7200 func_800A7200
.section .text.func_800A7200, "ax", @progbits
.globl func_800A7200
func_800A7200:
    addiu $sp, $sp, -0x10
    sb $zero, 0xF($sp)
    sw $zero, 0x8($sp)
1:
    li $t6, 0x7
    sw $t6, 0x4($sp)
2:
    lbu $t7, 0xF($sp)
    andi $t8, $t7, 0x80
    beq $t8, $zero, 3f
     nop
    li $t9, 0x85
    b 4f
     sb $t9, 0xE($sp)
3:
    sb $zero, 0xE($sp)
4:
    lbu $t0, 0xF($sp)
    lw $t2, 0x8($sp)
    li $at, 0x20
    sll $t1, $t0, 1
    bne $t2, $at, 5f
     sb $t1, 0xF($sp)
    andi $t3, $t1, 0xFF
    b 8f
     sb $t3, 0xF($sp)
5:
    lw $t5, 0x4($sp)
    lbu $t4, 0x0($a0)
    li $t6, 0x1
    sllv $t7, $t6, $t5
    and $t8, $t4, $t7
    beq $t8, $zero, 6f
     nop
    b 7f
     li $a1, 0x1
6:
    move $a1, $zero
7:
    lbu $t9, 0xF($sp)
    or $t0, $t9, $a1
    sb $t0, 0xF($sp)
8:
    lw $t6, 0x4($sp)
    lbu $t2, 0xF($sp)
    lbu $t1, 0xE($sp)
    addiu $t5, $t6, -0x1
    sw $t5, 0x4($sp)
    xor $t3, $t2, $t1
    bgez $t5, 2b
     sb $t3, 0xF($sp)
    lw $t4, 0x8($sp)
    addiu $a0, $a0, 0x1
    addiu $t7, $t4, 0x1
    slti $at, $t7, 0x21
    bne $at, $zero, 1b
     sw $t7, 0x8($sp)
    lbu $v0, 0xF($sp)
    jr $ra
     addiu $sp, $sp, 0x10

# @library 800A72D0 func_800A72D0
.section .text.func_800A72D0, "ax", @progbits
.globl func_800A72D0
func_800A72D0:
    addiu $sp, $sp, -0x60
    lw $t8, 0x70($sp)
    lui $t6, %hi(D_8015F130)
    addiu $t6, $t6, %lo(D_8015F130)
    li $t7, 0x2
    li $at, 0x1
    sw $ra, 0x1C($sp)
    sw $a0, 0x60($sp)
    sw $a1, 0x64($sp)
    sw $a2, 0x68($sp)
    sw $a3, 0x6C($sp)
    sw $s0, 0x18($sp)
    sw $zero, 0x5C($sp)
    sw $t6, 0x54($sp)
    beq $t8, $at, 1f
     sw $t7, 0x28($sp)
    lhu $t9, 0x6A($sp)
    slti $at, $t9, 0x7
    beq $at, $zero, 1f
     nop
    beq $t9, $zero, 1f
     nop
    b 10f
     move $v0, $zero
1:
    jal __osSiGetAccess
     nop
    li $t0, 0x3
    lui $at, %hi(D_8015CA40)
    sb $t0, %lo(D_8015CA40)($at)
    lw $a0, 0x64($sp)
    lhu $a1, 0x6A($sp)
    jal func_800A74D4
     lw $a2, 0x6C($sp)
    lui $a1, %hi(D_8015F130)
    addiu $a1, $a1, %lo(D_8015F130)
    jal __osSiRawStartDma
     li $a0, 0x1
    sw $v0, 0x5C($sp)
    lw $a0, 0x60($sp)
    move $a1, $zero
    jal osRecvMesg
     li $a2, 0x1
2:
    lui $a1, %hi(D_8015F130)
    addiu $a1, $a1, %lo(D_8015F130)
    jal __osSiRawStartDma
     move $a0, $zero
    sw $v0, 0x5C($sp)
    lw $a0, 0x60($sp)
    move $a1, $zero
    jal osRecvMesg
     li $a2, 0x1
    lw $t2, 0x64($sp)
    lui $t1, %hi(D_8015F130)
    addiu $t1, $t1, %lo(D_8015F130)
    beq $t2, $zero, 4f
     sw $t1, 0x54($sp)
    blez $t2, 4f
     sw $zero, 0x58($sp)
3:
    lw $t5, 0x58($sp)
    lw $t7, 0x64($sp)
    lw $t3, 0x54($sp)
    addiu $t6, $t5, 0x1
    slt $at, $t6, $t7
    addiu $t4, $t3, 0x1
    sw $t6, 0x58($sp)
    bne $at, $zero, 3b
     sw $t4, 0x54($sp)
4:
    lw $t9, 0x54($sp)
    addiu $t8, $sp, 0x2C
    addiu $t1, $t9, 0x24
5:
    lwl $at, 0x0($t9)
    lwr $at, 0x3($t9)
    addiu $t9, $t9, 0xC
    addiu $t8, $t8, 0xC
    sw $at, -0xC($t8)
    lwl $at, -0x8($t9)
    lwr $at, -0x5($t9)
    sw $at, -0x8($t8)
    lwl $at, -0x4($t9)
    lwr $at, -0x1($t9)
    bne $t9, $t1, 5b
     sw $at, -0x4($t8)
    lwl $at, 0x0($t9)
    lwr $at, 0x3($t9)
    sw $at, 0x0($t8)
    lbu $t2, 0x2E($sp)
    andi $t3, $t2, 0xC0
    sra $t4, $t3, 4
    bne $t4, $zero, 7f
     sw $t4, 0x5C($sp)
    jal func_800A7200
     lw $a0, 0x6C($sp)
    lbu $t5, 0x52($sp)
    beq $v0, $t5, 8f
     nop
    lw $a0, 0x60($sp)
    jal func_800A79E0
     lw $a1, 0x64($sp)
    sw $v0, 0x5C($sp)
    lw $t6, 0x5C($sp)
    beq $t6, $zero, 6f
     nop
    jal __osSiRelAccess
     nop
    b 10f
     lw $v0, 0x5C($sp)
6:
    li $t7, 0x4
    b 8f
     sw $t7, 0x5C($sp)
7:
    li $t0, 0x1
    sw $t0, 0x5C($sp)
8:
    lw $t1, 0x5C($sp)
    li $at, 0x4
    bne $t1, $at, 9f
     nop
    lw $t9, 0x28($sp)
    slti $s0, $t9, 0x0
    xori $s0, $s0, 0x1
    addiu $t8, $t9, -0x1
    bne $s0, $zero, 2b
     sw $t8, 0x28($sp)
9:
    jal __osSiRelAccess
     nop
    lw $v0, 0x5C($sp)
10:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x60
    jr $ra
     nop

# @library 800A74D4 func_800A74D4
.section .text.func_800A74D4, "ax", @progbits
.globl func_800A74D4
func_800A74D4:
    addiu $sp, $sp, -0x48
    lui $t6, %hi(D_8015F130)
    addiu $t6, $t6, %lo(D_8015F130)
    sw $ra, 0x14($sp)
    sw $a0, 0x48($sp)
    sw $a1, 0x4C($sp)
    sw $a2, 0x50($sp)
    sw $t6, 0x44($sp)
    sw $zero, 0x18($sp)
1:
    lw $t7, 0x18($sp)
    lw $t9, 0x18($sp)
    lui $at, %hi(D_8015F130)
    sll $t8, $t7, 2
    addu $at, $at, $t8
    sw $zero, %lo(D_8015F130)($at)
    addiu $t0, $t9, 0x1
    slti $at, $t0, 0x10
    bne $at, $zero, 1b
     sw $t0, 0x18($sp)
    li $t1, 0x1
    lui $at, %hi(D_8015F16C)
    li $t2, 0xFF
    li $t3, 0x23
    li $t4, 0x1
    li $t5, 0x3
    sw $t1, %lo(D_8015F16C)($at)
    sb $t2, 0x1C($sp)
    sb $t3, 0x1D($sp)
    sb $t4, 0x1E($sp)
    sb $t5, 0x1F($sp)
    jal func_800A7150
     lhu $a0, 0x4E($sp)
    lhu $t6, 0x4E($sp)
    li $t9, 0xFF
    sb $t9, 0x42($sp)
    sll $t7, $t6, 5
    or $t8, $v0, $t7
    sh $t8, 0x20($sp)
    sw $zero, 0x18($sp)
2:
    lw $t0, 0x50($sp)
    lw $t2, 0x18($sp)
    lbu $t1, 0x0($t0)
    addu $t3, $sp, $t2
    sb $t1, 0x22($t3)
    lw $t6, 0x18($sp)
    lw $t4, 0x50($sp)
    addiu $t7, $t6, 0x1
    slti $at, $t7, 0x20
    addiu $t5, $t4, 0x1
    sw $t7, 0x18($sp)
    bne $at, $zero, 2b
     sw $t5, 0x50($sp)
    lw $t8, 0x48($sp)
    beq $t8, $zero, 4f
     nop
    blez $t8, 4f
     sw $zero, 0x18($sp)
3:
    lw $t9, 0x44($sp)
    sb $zero, 0x0($t9)
    lw $t2, 0x18($sp)
    lw $t4, 0x48($sp)
    lw $t0, 0x44($sp)
    addiu $t3, $t2, 0x1
    slt $at, $t3, $t4
    addiu $t1, $t0, 0x1
    sw $t3, 0x18($sp)
    bne $at, $zero, 3b
     sw $t1, 0x44($sp)
4:
    addiu $t6, $sp, 0x1C
    addiu $t8, $t6, 0x24
    lw $t5, 0x44($sp)
5:
    lw $at, 0x0($t6)
    addiu $t6, $t6, 0xC
    addiu $t5, $t5, 0xC
    swl $at, -0xC($t5)
    swr $at, -0x9($t5)
    lw $at, -0x8($t6)
    swl $at, -0x8($t5)
    swr $at, -0x5($t5)
    lw $at, -0x4($t6)
    swl $at, -0x4($t5)
    bne $t6, $t8, 5b
     swr $at, -0x1($t5)
    lw $at, 0x0($t6)
    li $t1, 0xFE
    swl $at, 0x0($t5)
    swr $at, 0x3($t5)
    lw $t9, 0x44($sp)
    addiu $t0, $t9, 0x28
    sw $t0, 0x44($sp)
    sb $t1, 0x0($t0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @library 800A7650 func_800A7650
.section .text.func_800A7650, "ax", @progbits
.globl func_800A7650
func_800A7650:
    addiu $sp, $sp, -0x60
    lui $t6, %hi(D_8015F130)
    sw $ra, 0x1C($sp)
    addiu $t6, $t6, %lo(D_8015F130)
    li $t7, 0x2
    sw $a0, 0x60($sp)
    sw $a1, 0x64($sp)
    sw $a2, 0x68($sp)
    sw $a3, 0x6C($sp)
    sw $s0, 0x18($sp)
    sw $zero, 0x5C($sp)
    sw $t6, 0x54($sp)
    jal __osSiGetAccess
     sw $t7, 0x28($sp)
    li $t8, 0x2
    lui $at, %hi(D_8015CA40)
    sb $t8, %lo(D_8015CA40)($at)
    lw $a0, 0x64($sp)
    jal func_800A786C
     lhu $a1, 0x6A($sp)
    lui $a1, %hi(D_8015F130)
    addiu $a1, $a1, %lo(D_8015F130)
    jal __osSiRawStartDma
     li $a0, 0x1
    sw $v0, 0x5C($sp)
    lw $a0, 0x60($sp)
    move $a1, $zero
    jal osRecvMesg
     li $a2, 0x1
1:
    lui $a1, %hi(D_8015F130)
    addiu $a1, $a1, %lo(D_8015F130)
    jal __osSiRawStartDma
     move $a0, $zero
    sw $v0, 0x5C($sp)
    lw $a0, 0x60($sp)
    move $a1, $zero
    jal osRecvMesg
     li $a2, 0x1
    lw $t0, 0x64($sp)
    lui $t9, %hi(D_8015F130)
    addiu $t9, $t9, %lo(D_8015F130)
    beq $t0, $zero, 3f
     sw $t9, 0x54($sp)
    blez $t0, 3f
     sw $zero, 0x58($sp)
2:
    lw $t3, 0x58($sp)
    lw $t5, 0x64($sp)
    lw $t1, 0x54($sp)
    addiu $t4, $t3, 0x1
    slt $at, $t4, $t5
    addiu $t2, $t1, 0x1
    sw $t4, 0x58($sp)
    bne $at, $zero, 2b
     sw $t2, 0x54($sp)
3:
    lw $t7, 0x54($sp)
    addiu $t6, $sp, 0x2C
    addiu $t9, $t7, 0x24
4:
    lwl $at, 0x0($t7)
    lwr $at, 0x3($t7)
    addiu $t7, $t7, 0xC
    addiu $t6, $t6, 0xC
    sw $at, -0xC($t6)
    lwl $at, -0x8($t7)
    lwr $at, -0x5($t7)
    sw $at, -0x8($t6)
    lwl $at, -0x4($t7)
    lwr $at, -0x1($t7)
    bne $t7, $t9, 4b
     sw $at, -0x4($t6)
    lwl $at, 0x0($t7)
    lwr $at, 0x3($t7)
    sw $at, 0x0($t6)
    lbu $t0, 0x2E($sp)
    andi $t1, $t0, 0xC0
    sra $t2, $t1, 4
    bne $t2, $zero, 8f
     sw $t2, 0x5C($sp)
    addiu $a0, $sp, 0x2C
    jal func_800A7200
     addiu $a0, $a0, 0x6
    sb $v0, 0x27($sp)
    lbu $t3, 0x27($sp)
    lbu $t4, 0x52($sp)
    beq $t3, $t4, 6f
     nop
    lw $a0, 0x60($sp)
    jal func_800A79E0
     lw $a1, 0x64($sp)
    sw $v0, 0x5C($sp)
    lw $t5, 0x5C($sp)
    beq $t5, $zero, 5f
     nop
    jal __osSiRelAccess
     nop
    b 11f
     lw $v0, 0x5C($sp)
5:
    li $t8, 0x4
    b 9f
     sw $t8, 0x5C($sp)
6:
    sw $zero, 0x58($sp)
7:
    lw $t9, 0x58($sp)
    lw $t6, 0x6C($sp)
    addu $t7, $sp, $t9
    lbu $t7, 0x32($t7)
    sb $t7, 0x0($t6)
    lw $t2, 0x58($sp)
    lw $t0, 0x6C($sp)
    addiu $t3, $t2, 0x1
    slti $at, $t3, 0x20
    addiu $t1, $t0, 0x1
    sw $t3, 0x58($sp)
    bne $at, $zero, 7b
     sw $t1, 0x6C($sp)
    b 9f
     nop
8:
    li $t4, 0x1
    sw $t4, 0x5C($sp)
9:
    lw $t5, 0x5C($sp)
    li $at, 0x4
    bne $t5, $at, 10f
     nop
    lw $t8, 0x28($sp)
    slti $s0, $t8, 0x0
    xori $s0, $s0, 0x1
    addiu $t9, $t8, -0x1
    bne $s0, $zero, 1b
     sw $t9, 0x28($sp)
10:
    jal __osSiRelAccess
     nop
    lw $v0, 0x5C($sp)
11:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x60
    jr $ra
     nop

# @library 800A786C func_800A786C
.section .text.func_800A786C, "ax", @progbits
.globl func_800A786C
func_800A786C:
    addiu $sp, $sp, -0x48
    lui $t6, %hi(D_8015F130)
    addiu $t6, $t6, %lo(D_8015F130)
    sw $ra, 0x14($sp)
    sw $a0, 0x48($sp)
    sw $a1, 0x4C($sp)
    sw $t6, 0x44($sp)
    sw $zero, 0x18($sp)
1:
    lw $t7, 0x18($sp)
    lw $t9, 0x18($sp)
    lui $at, %hi(D_8015F130)
    sll $t8, $t7, 2
    addu $at, $at, $t8
    sw $zero, %lo(D_8015F130)($at)
    addiu $t0, $t9, 0x1
    slti $at, $t0, 0x10
    bne $at, $zero, 1b
     sw $t0, 0x18($sp)
    li $t1, 0x1
    lui $at, %hi(D_8015F16C)
    li $t2, 0xFF
    li $t3, 0x3
    li $t4, 0x21
    li $t5, 0x2
    sw $t1, %lo(D_8015F16C)($at)
    sb $t2, 0x1C($sp)
    sb $t3, 0x1D($sp)
    sb $t4, 0x1E($sp)
    sb $t5, 0x1F($sp)
    jal func_800A7150
     lhu $a0, 0x4E($sp)
    lhu $t6, 0x4E($sp)
    li $t9, 0xFF
    sb $t9, 0x42($sp)
    sll $t7, $t6, 5
    or $t8, $v0, $t7
    sh $t8, 0x20($sp)
    sw $zero, 0x18($sp)
2:
    lw $t1, 0x18($sp)
    li $t0, 0xFF
    addu $t2, $sp, $t1
    sb $t0, 0x22($t2)
    lw $t3, 0x18($sp)
    addiu $t4, $t3, 0x1
    slti $at, $t4, 0x20
    bne $at, $zero, 2b
     sw $t4, 0x18($sp)
    lw $t5, 0x48($sp)
    beq $t5, $zero, 4f
     nop
    blez $t5, 4f
     sw $zero, 0x18($sp)
3:
    lw $t6, 0x44($sp)
    sb $zero, 0x0($t6)
    lw $t9, 0x18($sp)
    lw $t1, 0x48($sp)
    lw $t7, 0x44($sp)
    addiu $t0, $t9, 0x1
    slt $at, $t0, $t1
    addiu $t8, $t7, 0x1
    sw $t0, 0x18($sp)
    bne $at, $zero, 3b
     sw $t8, 0x44($sp)
4:
    addiu $t3, $sp, 0x1C
    addiu $t5, $t3, 0x24
    lw $t2, 0x44($sp)
5:
    lw $at, 0x0($t3)
    addiu $t3, $t3, 0xC
    addiu $t2, $t2, 0xC
    swl $at, -0xC($t2)
    swr $at, -0x9($t2)
    lw $at, -0x8($t3)
    swl $at, -0x8($t2)
    swr $at, -0x5($t2)
    lw $at, -0x4($t3)
    swl $at, -0x4($t2)
    bne $t3, $t5, 5b
     swr $at, -0x1($t2)
    lw $at, 0x0($t3)
    li $t8, 0xFE
    swl $at, 0x0($t2)
    swr $at, 0x3($t2)
    lw $t6, 0x44($sp)
    addiu $t7, $t6, 0x28
    sw $t7, 0x44($sp)
    sb $t8, 0x0($t7)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @library 800A79E0 func_800A79E0
.section .text.func_800A79E0, "ax", @progbits
.globl func_800A79E0
func_800A79E0:
    addiu $sp, $sp, -0x38
    sw $ra, 0x14($sp)
    sw $a0, 0x38($sp)
    sw $a1, 0x3C($sp)
    sw $zero, 0x34($sp)
    jal func_800A6F80
     move $a0, $zero
    lui $a1, %hi(D_8015F130)
    addiu $a1, $a1, %lo(D_8015F130)
    jal __osSiRawStartDma
     li $a0, 0x1
    sw $v0, 0x34($sp)
    lw $a0, 0x38($sp)
    addiu $a1, $sp, 0x30
    jal osRecvMesg
     li $a2, 0x1
    lui $a1, %hi(D_8015F130)
    addiu $a1, $a1, %lo(D_8015F130)
    jal __osSiRawStartDma
     move $a0, $zero
    sw $v0, 0x34($sp)
    lw $a0, 0x38($sp)
    addiu $a1, $sp, 0x30
    jal osRecvMesg
     li $a2, 0x1
    addiu $a0, $sp, 0x2F
    jal func_800A707C
     addiu $a1, $sp, 0x1C
    lw $t6, 0x3C($sp)
    sll $t7, $t6, 2
    addu $t8, $sp, $t7
    lbu $t8, 0x1E($t8)
    andi $t9, $t8, 0x1
    beq $t9, $zero, 1f
     nop
    andi $t0, $t8, 0x2
    beq $t0, $zero, 1f
     nop
    b 5f
     li $v0, 0x2
1:
    lw $t1, 0x3C($sp)
    addiu $t3, $sp, 0x1C
    sll $t2, $t1, 2
    addu $t4, $t2, $t3
    lbu $t5, 0x3($t4)
    bne $t5, $zero, 2f
     nop
    lbu $t6, 0x2($t4)
    andi $t7, $t6, 0x1
    bne $t7, $zero, 3f
     nop
2:
    b 5f
     li $v0, 0x1
3:
    lw $t9, 0x3C($sp)
    sll $t8, $t9, 2
    addu $t0, $sp, $t8
    lbu $t0, 0x1E($t0)
    andi $t1, $t0, 0x4
    beq $t1, $zero, 4f
     nop
    b 5f
     li $v0, 0x4
4:
    lw $v0, 0x34($sp)
5:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x38
    jr $ra
     nop

# @library 800A7AF0 func_800A7AF0
.section .text.func_800A7AF0, "ax", @progbits
.globl func_800A7AF0
func_800A7AF0:
    addiu $sp, $sp, -0x10
    sw $zero, 0x8($sp)
    sw $a0, 0x4($sp)
    blez $a1, 2f
     sw $zero, 0xC($sp)
1:
    lw $t7, 0x4($sp)
    lw $t6, 0x8($sp)
    lw $t3, 0xC($sp)
    lbu $t8, 0x0($t7)
    addiu $t0, $t7, 0x1
    addiu $t4, $t3, 0x1
    addu $t9, $t6, $t8
    sw $t9, 0x8($sp)
    lw $t1, 0x8($sp)
    slt $at, $t4, $a1
    sw $t4, 0xC($sp)
    andi $t2, $t1, 0xFFFF
    sw $t0, 0x4($sp)
    bne $at, $zero, 1b
     sw $t2, 0x8($sp)
2:
    lhu $v0, 0xA($sp)
    jr $ra
     addiu $sp, $sp, 0x10

# @library 800A7B4C func_800A7B4C
.section .text.func_800A7B4C, "ax", @progbits
.globl func_800A7B4C
func_800A7B4C:
    addiu $sp, $sp, -0x8
    sh $zero, 0x6($sp)
    sh $zero, 0x0($a2)
    lhu $t6, 0x0($a2)
    sh $t6, 0x0($a1)
    sw $zero, 0x0($sp)
1:
    lw $t7, 0x0($sp)
    addu $t8, $a0, $t7
    lhu $t9, 0x0($t8)
    sh $t9, 0x6($sp)
    lhu $t0, 0x0($a1)
    addu $t1, $t0, $t9
    sh $t1, 0x0($a1)
    lhu $t3, 0x6($sp)
    lhu $t2, 0x0($a2)
    nor $t4, $t3, $zero
    addu $t5, $t2, $t4
    sh $t5, 0x0($a2)
    lw $t6, 0x0($sp)
    addiu $t7, $t6, 0x2
    sltiu $at, $t7, 0x1C
    bne $at, $zero, 1b
     sw $t7, 0x0($sp)
    move $v0, $zero
    jr $ra
     addiu $sp, $sp, 0x8

# @library 800A7BB4 func_800A7BB4
.section .text.func_800A7BB4, "ax", @progbits
.globl func_800A7BB4
func_800A7BB4:
    addiu $sp, $sp, -0x78
    sw $a0, 0x78($sp)
    lw $t6, 0x78($sp)
    sw $ra, 0x1C($sp)
    sw $a1, 0x7C($sp)
    sw $a2, 0x80($sp)
    sw $zero, 0x74($sp)
    sb $zero, 0x33($sp)
    lbu $t7, 0x65($t6)
    beq $t7, $zero, 1f
     nop
    sb $zero, 0x65($t6)
    jal func_800A87DC
     lw $a0, 0x78($sp)
    sw $v0, 0x74($sp)
    lw $t8, 0x74($sp)
    beq $t8, $zero, 1f
     nop
    b 22f
     move $v0, $t8
1:
    lw $t0, 0x80($sp)
    li $t9, -0x1
    jal func_800ABB40
     sw $t9, 0x0($t0)
    lw $t1, 0x80($sp)
    sw $v0, 0x4($t1)
    lw $t2, 0x7C($sp)
    lw $t3, 0x80($sp)
    lw $t4, 0x8($t2)
    lw $t5, 0xC($t2)
    sw $t4, 0x8($t3)
    sw $t5, 0xC($t3)
    lw $t7, 0x7C($sp)
    lw $t8, 0x80($sp)
    lw $t6, 0x10($t7)
    lw $t7, 0x14($t7)
    sw $t6, 0x10($t8)
    sw $t7, 0x14($t8)
    sw $zero, 0x28($sp)
2:
    lw $t9, 0x28($sp)
    lw $t0, 0x78($sp)
    sb $t9, 0x65($t0)
    jal func_800A87DC
     lw $a0, 0x78($sp)
    sw $v0, 0x74($sp)
    lw $t1, 0x74($sp)
    beq $t1, $zero, 3f
     nop
    b 22f
     move $v0, $t1
3:
    lw $t2, 0x78($sp)
    move $a2, $zero
    addiu $a3, $sp, 0x54
    lw $a0, 0x4($t2)
    jal func_800A7650
     lw $a1, 0x8($t2)
    sw $v0, 0x74($sp)
    lw $t4, 0x74($sp)
    beq $t4, $zero, 4f
     nop
    b 22f
     move $v0, $t4
4:
    lw $t5, 0x28($sp)
    addiu $t6, $sp, 0x54
    li $t7, 0x1
    ori $t3, $t5, 0x80
    sb $t3, 0x0($t6)
    sw $t7, 0x2C($sp)
5:
    lw $t8, 0x2C($sp)
    addiu $t9, $sp, 0x54
    addu $t0, $t8, $t9
    lbu $t1, 0x0($t0)
    nor $t2, $t1, $zero
    sb $t2, 0x0($t0)
    lw $t4, 0x2C($sp)
    addiu $t5, $t4, 0x1
    slti $at, $t5, 0x20
    bne $at, $zero, 5b
     sw $t5, 0x2C($sp)
    lw $t3, 0x78($sp)
    move $a2, $zero
    addiu $a3, $sp, 0x54
    lw $a0, 0x4($t3)
    lw $a1, 0x8($t3)
    jal func_800A72D0
     sw $zero, 0x10($sp)
    sw $v0, 0x74($sp)
    lw $t6, 0x74($sp)
    beq $t6, $zero, 6f
     nop
    b 22f
     move $v0, $t6
6:
    lw $t7, 0x78($sp)
    move $a2, $zero
    addiu $a3, $sp, 0x34
    lw $a0, 0x4($t7)
    jal func_800A7650
     lw $a1, 0x8($t7)
    sw $v0, 0x74($sp)
    lw $t8, 0x74($sp)
    beq $t8, $zero, 7f
     nop
    b 22f
     move $v0, $t8
7:
    sw $zero, 0x2C($sp)
8:
    lw $t9, 0x2C($sp)
    addu $t1, $sp, $t9
    addu $t2, $sp, $t9
    lbu $t2, 0x34($t2)
    lbu $t1, 0x54($t1)
    bne $t1, $t2, 9f
     nop
    lw $t0, 0x2C($sp)
    addiu $t4, $t0, 0x1
    slti $at, $t4, 0x20
    bne $at, $zero, 8b
     sw $t4, 0x2C($sp)
9:
    lw $t5, 0x2C($sp)
    li $at, 0x20
    bne $t5, $at, 13f
     nop
    lw $t3, 0x28($sp)
    blez $t3, 12f
     nop
    lw $t6, 0x78($sp)
    sb $zero, 0x65($t6)
    jal func_800A87DC
     lw $a0, 0x78($sp)
    sw $v0, 0x74($sp)
    lw $t7, 0x74($sp)
    beq $t7, $zero, 10f
     nop
    b 22f
     move $v0, $t7
10:
    lw $t8, 0x78($sp)
    move $a2, $zero
    addiu $a3, $sp, 0x54
    lw $a0, 0x4($t8)
    jal func_800A7650
     lw $a1, 0x8($t8)
    sw $v0, 0x74($sp)
    lw $t9, 0x74($sp)
    beq $t9, $zero, 11f
     nop
    b 22f
     move $v0, $t9
11:
    addiu $t1, $sp, 0x54
    lbu $t2, 0x0($t1)
    li $at, 0x80
    bne $t2, $at, 13f
     nop
12:
    lw $t0, 0x28($sp)
    addiu $t4, $t0, 0x1
    sw $t4, 0x28($sp)
    lw $t5, 0x28($sp)
    slti $at, $t5, 0x3E
    bne $at, $zero, 2b
     nop
13:
    lw $t3, 0x78($sp)
    sb $zero, 0x65($t3)
    jal func_800A87DC
     lw $a0, 0x78($sp)
    sw $v0, 0x74($sp)
    lw $t6, 0x74($sp)
    beq $t6, $zero, 14f
     nop
    b 22f
     move $v0, $t6
14:
    lw $t7, 0x28($sp)
    blez $t7, 15f
     nop
    li $t8, 0x1
    b 16f
     sb $t8, 0x33($sp)
15:
    sb $zero, 0x33($sp)
16:
    lw $t9, 0x7C($sp)
    lbu $t0, 0x33($sp)
    lw $t5, 0x80($sp)
    lhu $t1, 0x18($t9)
    andi $t2, $t1, 0xFFFE
    or $t4, $t2, $t0
    sh $t4, 0x18($t5)
    lw $t6, 0x80($sp)
    lw $t3, 0x28($sp)
    sb $t3, 0x1A($t6)
    lw $t7, 0x7C($sp)
    lw $t9, 0x80($sp)
    lbu $t8, 0x1B($t7)
    sb $t8, 0x1B($t9)
    lw $t1, 0x80($sp)
    move $a0, $t1
    addiu $a1, $t1, 0x1C
    jal func_800A7B4C
     addiu $a2, $t1, 0x1E
    li $t2, 0x1
    addiu $t0, $sp, 0x20
    sh $t2, 0x0($t0)
    li $t4, 0x3
    addiu $t5, $sp, 0x20
    sh $t4, 0x2($t5)
    li $t3, 0x4
    addiu $t6, $sp, 0x20
    sh $t3, 0x4($t6)
    li $t7, 0x6
    addiu $t8, $sp, 0x20
    sh $t7, 0x6($t8)
    sw $zero, 0x2C($sp)
17:
    lw $t1, 0x2C($sp)
    lw $t9, 0x78($sp)
    li $t0, 0x1
    sll $t2, $t1, 1
    addu $a2, $sp, $t2
    lhu $a2, 0x20($a2)
    lw $a0, 0x4($t9)
    lw $a1, 0x8($t9)
    sw $t0, 0x10($sp)
    jal func_800A72D0
     lw $a3, 0x80($sp)
    sw $v0, 0x74($sp)
    lw $t4, 0x74($sp)
    beq $t4, $zero, 18f
     nop
    b 22f
     move $v0, $t4
18:
    lw $t5, 0x2C($sp)
    addiu $t3, $t5, 0x1
    slti $at, $t3, 0x4
    bne $at, $zero, 17b
     sw $t3, 0x2C($sp)
    lw $t6, 0x78($sp)
    li $a2, 0x1
    addiu $a3, $sp, 0x54
    lw $a0, 0x4($t6)
    jal func_800A7650
     lw $a1, 0x8($t6)
    sw $v0, 0x74($sp)
    lw $t7, 0x74($sp)
    beq $t7, $zero, 19f
     nop
    b 22f
     move $v0, $t7
19:
    sw $zero, 0x2C($sp)
20:
    lw $t9, 0x2C($sp)
    lw $t8, 0x80($sp)
    addu $t0, $sp, $t9
    addu $t1, $t8, $t9
    lbu $t2, 0x0($t1)
    lbu $t0, 0x54($t0)
    beq $t2, $t0, 21f
     nop
    b 22f
     li $v0, 0xA
21:
    lw $t4, 0x2C($sp)
    addiu $t5, $t4, 0x1
    slti $at, $t5, 0x20
    bne $at, $zero, 20b
     sw $t5, 0x2C($sp)
    move $v0, $zero
22:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x78
    jr $ra
     nop

# @library 800A7FCC func_800A7FCC
.section .text.func_800A7FCC, "ax", @progbits
.globl func_800A7FCC
func_800A7FCC:
    addiu $sp, $sp, -0x38
    sw $a0, 0x38($sp)
    lw $t6, 0x38($sp)
    sw $ra, 0x1C($sp)
    sw $a1, 0x3C($sp)
    sw $zero, 0x2C($sp)
    lbu $t7, 0x65($t6)
    beq $t7, $zero, 1f
     nop
    sb $zero, 0x65($t6)
    jal func_800A87DC
     lw $a0, 0x38($sp)
    sw $v0, 0x2C($sp)
    lw $t8, 0x2C($sp)
    beq $t8, $zero, 1f
     nop
    b 9f
     move $v0, $t8
1:
    li $t9, 0x1
    addiu $t0, $sp, 0x30
    sh $t9, 0x0($t0)
    li $t1, 0x3
    addiu $t2, $sp, 0x30
    sh $t1, 0x2($t2)
    li $t3, 0x4
    addiu $t4, $sp, 0x30
    sh $t3, 0x4($t4)
    li $t5, 0x6
    addiu $t7, $sp, 0x30
    sh $t5, 0x6($t7)
    li $t6, 0x1
    sw $t6, 0x24($sp)
2:
    lw $t9, 0x24($sp)
    lw $t8, 0x38($sp)
    lw $a3, 0x3C($sp)
    sll $t0, $t9, 1
    addu $a2, $sp, $t0
    lhu $a2, 0x30($a2)
    lw $a0, 0x4($t8)
    jal func_800A7650
     lw $a1, 0x8($t8)
    sw $v0, 0x2C($sp)
    lw $t1, 0x2C($sp)
    beq $t1, $zero, 3f
     nop
    b 9f
     move $v0, $t1
3:
    lw $a0, 0x3C($sp)
    addiu $a1, $sp, 0x2A
    jal func_800A7B4C
     addiu $a2, $sp, 0x28
    lw $t2, 0x3C($sp)
    lhu $t4, 0x2A($sp)
    lhu $t3, 0x1C($t2)
    bne $t3, $t4, 4f
     nop
    lhu $t5, 0x1E($t2)
    lhu $t7, 0x28($sp)
    beq $t5, $t7, 5f
     nop
4:
    lw $t6, 0x24($sp)
    addiu $t8, $t6, 0x1
    slti $at, $t8, 0x4
    bne $at, $zero, 2b
     sw $t8, 0x24($sp)
5:
    lw $t9, 0x24($sp)
    li $at, 0x4
    bne $t9, $at, 6f
     nop
    b 9f
     li $v0, 0xA
6:
    sw $zero, 0x20($sp)
7:
    lw $t0, 0x20($sp)
    lw $t1, 0x24($sp)
    beq $t0, $t1, 8f
     nop
    lw $t3, 0x38($sp)
    sll $t4, $t0, 1
    addu $a2, $sp, $t4
    lhu $a2, 0x30($a2)
    li $t2, 0x1
    lw $a0, 0x4($t3)
    lw $a1, 0x8($t3)
    sw $t2, 0x10($sp)
    jal func_800A72D0
     lw $a3, 0x3C($sp)
    sw $v0, 0x2C($sp)
    lw $t5, 0x2C($sp)
    beq $t5, $zero, 8f
     nop
    b 9f
     move $v0, $t5
8:
    lw $t7, 0x20($sp)
    addiu $t6, $t7, 0x1
    slti $at, $t6, 0x4
    bne $at, $zero, 7b
     sw $t6, 0x20($sp)
    move $v0, $zero
9:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x38
    jr $ra
     nop

# @library 800A8164 func_800A8164
.section .text.func_800A8164, "ax", @progbits
.globl func_800A8164
func_800A8164:
    addiu $sp, $sp, -0x68
    sw $a0, 0x68($sp)
    lw $t6, 0x68($sp)
    sw $ra, 0x14($sp)
    lbu $t7, 0x65($t6)
    beq $t7, $zero, 1f
     nop
    sb $zero, 0x65($t6)
    jal func_800A87DC
     lw $a0, 0x68($sp)
    sw $v0, 0x1C($sp)
    lw $t8, 0x1C($sp)
    beq $t8, $zero, 1f
     nop
    b 11f
     move $v0, $t8
1:
    lw $t9, 0x68($sp)
    li $a2, 0x1
    addiu $a3, $sp, 0x40
    lw $a0, 0x4($t9)
    jal func_800A7650
     lw $a1, 0x8($t9)
    sw $v0, 0x1C($sp)
    lw $t0, 0x1C($sp)
    beq $t0, $zero, 2f
     nop
    b 11f
     move $v0, $t0
2:
    addiu $a0, $sp, 0x40
    addiu $a1, $sp, 0x62
    jal func_800A7B4C
     addiu $a2, $sp, 0x60
    addiu $t1, $sp, 0x40
    sw $t1, 0x18($sp)
    lhu $t2, 0x1C($t1)
    lhu $t3, 0x62($sp)
    bne $t2, $t3, 3f
     nop
    lhu $t4, 0x1E($t1)
    lhu $t5, 0x60($sp)
    beq $t4, $t5, 6f
     nop
3:
    lw $a0, 0x68($sp)
    jal func_800A7FCC
     lw $a1, 0x18($sp)
    sw $v0, 0x1C($sp)
    lw $t7, 0x1C($sp)
    li $at, 0xA
    bne $t7, $at, 5f
     nop
    lw $a0, 0x68($sp)
    lw $a1, 0x18($sp)
    jal func_800A7BB4
     addiu $a2, $sp, 0x20
    sw $v0, 0x1C($sp)
    lw $t6, 0x1C($sp)
    beq $t6, $zero, 4f
     nop
    b 11f
     move $v0, $t6
4:
    addiu $t8, $sp, 0x20
    b 6f
     sw $t8, 0x18($sp)
5:
    lw $t9, 0x1C($sp)
    beq $t9, $zero, 6f
     nop
    b 11f
     move $v0, $t9
6:
    lw $t0, 0x18($sp)
    lhu $t2, 0x18($t0)
    andi $t3, $t2, 0x1
    bne $t3, $zero, 8f
     nop
    lw $a0, 0x68($sp)
    move $a1, $t0
    jal func_800A7BB4
     addiu $a2, $sp, 0x20
    sw $v0, 0x1C($sp)
    lw $t1, 0x1C($sp)
    beq $t1, $zero, 7f
     nop
    b 11f
     move $v0, $t1
7:
    addiu $t4, $sp, 0x20
    sw $t4, 0x18($sp)
    lhu $t5, 0x18($t4)
    andi $t7, $t5, 0x1
    bne $t7, $zero, 8f
     nop
    b 11f
     li $v0, 0xB
8:
    sw $zero, 0x64($sp)
9:
    lw $t6, 0x18($sp)
    lw $t8, 0x64($sp)
    lw $t3, 0x68($sp)
    addu $t9, $t6, $t8
    lbu $t2, 0x0($t9)
    addu $t0, $t3, $t8
    sb $t2, 0xC($t0)
    lw $t1, 0x64($sp)
    addiu $t4, $t1, 0x1
    slti $at, $t4, 0x20
    bne $at, $zero, 9b
     sw $t4, 0x64($sp)
    lw $t5, 0x18($sp)
    lw $t6, 0x68($sp)
    li $a2, 0x7
    lbu $t7, 0x1B($t5)
    li $t5, 0x10
    sw $t7, 0x4C($t6)
    lw $t9, 0x18($sp)
    lw $t8, 0x68($sp)
    li $t6, 0x8
    lbu $t3, 0x1A($t9)
    sb $t3, 0x64($t8)
    lw $t2, 0x68($sp)
    lbu $t0, 0x64($t2)
    sll $t1, $t0, 1
    addiu $t4, $t1, 0x3
    sw $t4, 0x60($t2)
    lw $t7, 0x68($sp)
    sw $t5, 0x50($t7)
    lw $t9, 0x68($sp)
    sw $t6, 0x54($t9)
    lw $t3, 0x68($sp)
    lbu $t8, 0x64($t3)
    sll $t0, $t8, 3
    addiu $t1, $t0, 0x8
    sw $t1, 0x58($t3)
    lw $t4, 0x68($sp)
    lbu $t5, 0x64($t4)
    lw $t2, 0x58($t4)
    sll $t7, $t5, 3
    addu $t6, $t2, $t7
    sw $t6, 0x5C($t4)
    lw $t9, 0x68($sp)
    lw $a0, 0x4($t9)
    lw $a1, 0x8($t9)
    jal func_800A7650
     addiu $a3, $t9, 0x2C
    sw $v0, 0x1C($sp)
    lw $t8, 0x1C($sp)
    beq $t8, $zero, 10f
     nop
    b 11f
     move $v0, $t8
10:
    move $v0, $zero
11:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x68
    jr $ra
     nop

# @library 800A83C0 func_800A83C0
.section .text.func_800A83C0, "ax", @progbits
.globl func_800A83C0
func_800A83C0:
    addiu $sp, $sp, -0x40
    sw $a0, 0x40($sp)
    lw $t6, 0x40($sp)
    sw $ra, 0x14($sp)
    lbu $t7, 0x65($t6)
    beq $t7, $zero, 1f
     nop
    sb $zero, 0x65($t6)
    jal func_800A87DC
     lw $a0, 0x40($sp)
    sw $v0, 0x18($sp)
    lw $t8, 0x18($sp)
    beq $t8, $zero, 1f
     nop
    b 6f
     move $v0, $t8
1:
    lw $t9, 0x40($sp)
    li $a2, 0x1
    addiu $a3, $sp, 0x1C
    lw $a0, 0x4($t9)
    jal func_800A7650
     lw $a1, 0x8($t9)
    sw $v0, 0x18($sp)
    lw $t0, 0x18($sp)
    beq $t0, $zero, 3f
     li $at, 0x2
    beq $t0, $at, 2f
     nop
    b 6f
     move $v0, $t0
2:
    lw $t1, 0x40($sp)
    li $a2, 0x1
    addiu $a3, $sp, 0x1C
    lw $a0, 0x4($t1)
    jal func_800A7650
     lw $a1, 0x8($t1)
    sw $v0, 0x18($sp)
    lw $t2, 0x18($sp)
    beq $t2, $zero, 3f
     nop
    b 6f
     move $v0, $t2
3:
    sw $zero, 0x3C($sp)
4:
    lw $t3, 0x3C($sp)
    lw $t5, 0x40($sp)
    addu $t4, $sp, $t3
    addu $t7, $t5, $t3
    lbu $t6, 0xC($t7)
    lbu $t4, 0x1C($t4)
    beq $t4, $t6, 5f
     nop
    b 6f
     li $v0, 0x2
5:
    lw $t8, 0x3C($sp)
    addiu $t9, $t8, 0x1
    slti $at, $t9, 0x20
    bne $at, $zero, 4b
     sw $t9, 0x3C($sp)
    move $v0, $zero
6:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x40
    jr $ra
     nop

# @library 800A84BC func_800A84BC
.section .text.func_800A84BC, "ax", @progbits
.globl func_800A84BC
func_800A84BC:
    addiu $sp, $sp, -0x38
    sw $a0, 0x38($sp)
    lw $t6, 0x38($sp)
    sw $ra, 0x1C($sp)
    sw $a1, 0x3C($sp)
    sw $a2, 0x40($sp)
    sw $a3, 0x44($sp)
    lbu $t7, 0x65($t6)
    beq $t7, $zero, 1f
     nop
    sb $zero, 0x65($t6)
    jal func_800A87DC
     lw $a0, 0x38($sp)
    sw $v0, 0x2C($sp)
    lw $t8, 0x2C($sp)
    beq $t8, $zero, 1f
     nop
    b 15f
     move $v0, $t8
1:
    lbu $t9, 0x47($sp)
    blez $t9, 2f
     nop
    li $t0, 0x1
    b 3f
     sw $t0, 0x28($sp)
2:
    lw $t1, 0x38($sp)
    lw $t2, 0x60($t1)
    sw $t2, 0x28($sp)
3:
    lbu $t3, 0x43($sp)
    li $at, 0x1
    bne $t3, $at, 4f
     nop
    lw $t5, 0x28($sp)
    lw $t4, 0x3C($sp)
    subu $a1, $zero, $t5
    sll $t6, $a1, 1
    move $a1, $t6
    sll $t7, $t5, 1
    addiu $a1, $a1, 0x100
    jal func_800A7AF0
     addu $a0, $t4, $t7
    lw $t8, 0x3C($sp)
    sb $v0, 0x1($t8)
4:
    sw $zero, 0x30($sp)
5:
    lw $t0, 0x30($sp)
    lw $t9, 0x3C($sp)
    lbu $t3, 0x43($sp)
    sll $t1, $t0, 5
    li $at, 0x1
    addu $t2, $t9, $t1
    bne $t3, $at, 6f
     sw $t2, 0x24($sp)
    lw $t4, 0x38($sp)
    lbu $t5, 0x47($sp)
    move $a3, $t2
    lw $t7, 0x54($t4)
    sll $t6, $t5, 3
    lw $a0, 0x4($t4)
    lw $a1, 0x8($t4)
    addu $t8, $t7, $t6
    addu $a2, $t8, $t0
    jal func_800A72D0
     sw $zero, 0x10($sp)
    lw $t9, 0x38($sp)
    lbu $t3, 0x47($sp)
    sw $v0, 0x2C($sp)
    lw $t1, 0x58($t9)
    lw $t7, 0x30($sp)
    sll $t4, $t3, 3
    lw $a1, 0x8($t9)
    lw $a0, 0x4($t9)
    addu $t5, $t1, $t4
    sw $zero, 0x10($sp)
    lw $a3, 0x24($sp)
    jal func_800A72D0
     addu $a2, $t5, $t7
    b 7f
     sw $v0, 0x2C($sp)
6:
    lw $t6, 0x38($sp)
    lbu $t0, 0x47($sp)
    lw $t3, 0x30($sp)
    lw $t8, 0x54($t6)
    sll $t2, $t0, 3
    lw $a3, 0x24($sp)
    addu $t9, $t8, $t2
    lw $a0, 0x4($t6)
    lw $a1, 0x8($t6)
    jal func_800A7650
     addu $a2, $t9, $t3
    sw $v0, 0x2C($sp)
7:
    lw $t1, 0x2C($sp)
    beq $t1, $zero, 8f
     nop
    b 15f
     move $v0, $t1
8:
    lw $t4, 0x30($sp)
    addiu $t5, $t4, 0x1
    slti $at, $t5, 0x8
    bne $at, $zero, 5b
     sw $t5, 0x30($sp)
    lbu $t7, 0x43($sp)
    bne $t7, $zero, 14f
     nop
    lw $t0, 0x28($sp)
    lw $t6, 0x3C($sp)
    subu $a1, $zero, $t0
    sll $t2, $a1, 1
    move $a1, $t2
    sll $t8, $t0, 1
    addiu $a1, $a1, 0x100
    jal func_800A7AF0
     addu $a0, $t6, $t8
    lw $t9, 0x3C($sp)
    sb $v0, 0x37($sp)
    lbu $t1, 0x37($sp)
    lbu $t3, 0x1($t9)
    beq $t3, $t1, 12f
     nop
    sw $zero, 0x30($sp)
9:
    lw $t5, 0x30($sp)
    lw $t4, 0x3C($sp)
    lw $t8, 0x38($sp)
    sll $t7, $t5, 5
    addu $t6, $t4, $t7
    lbu $t2, 0x47($sp)
    sw $t6, 0x24($sp)
    lw $t0, 0x58($t8)
    sll $t9, $t2, 3
    move $a3, $t6
    addu $t3, $t0, $t9
    addu $a2, $t3, $t5
    lw $a1, 0x8($t8)
    jal func_800A7650
     lw $a0, 0x4($t8)
    lw $t1, 0x30($sp)
    sw $v0, 0x2C($sp)
    addiu $t4, $t1, 0x1
    slti $at, $t4, 0x8
    bne $at, $zero, 9b
     sw $t4, 0x30($sp)
    lw $t7, 0x3C($sp)
    lbu $t2, 0x37($sp)
    lbu $t8, 0x1($t7)
    beq $t8, $t2, 10f
     nop
    b 15f
     li $v0, 0x3
10:
    sw $zero, 0x30($sp)
11:
    lw $t9, 0x30($sp)
    lw $t0, 0x3C($sp)
    lw $t6, 0x38($sp)
    sll $t3, $t9, 5
    addu $t5, $t0, $t3
    lbu $t4, 0x47($sp)
    sw $t5, 0x24($sp)
    lw $t1, 0x54($t6)
    sll $t7, $t4, 3
    lw $a1, 0x8($t6)
    lw $a0, 0x4($t6)
    addu $t8, $t1, $t7
    sw $zero, 0x10($sp)
    move $a3, $t5
    jal func_800A72D0
     addu $a2, $t8, $t9
    lw $t2, 0x30($sp)
    sw $v0, 0x2C($sp)
    addiu $t0, $t2, 0x1
    slti $at, $t0, 0x8
    bne $at, $zero, 11b
     sw $t0, 0x30($sp)
    b 14f
     nop
12:
    sw $zero, 0x30($sp)
13:
    lw $t6, 0x30($sp)
    lw $t3, 0x3C($sp)
    lw $t7, 0x38($sp)
    sll $t4, $t6, 5
    addu $t1, $t3, $t4
    lbu $t9, 0x47($sp)
    sw $t1, 0x24($sp)
    lw $t8, 0x58($t7)
    sll $t5, $t9, 3
    lw $a1, 0x8($t7)
    lw $a0, 0x4($t7)
    addu $t2, $t8, $t5
    sw $zero, 0x10($sp)
    move $a3, $t1
    jal func_800A72D0
     addu $a2, $t2, $t6
    lw $t0, 0x30($sp)
    sw $v0, 0x2C($sp)
    addiu $t3, $t0, 0x1
    slti $at, $t3, 0x8
    bne $at, $zero, 13b
     sw $t3, 0x30($sp)
14:
    move $v0, $zero
15:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x38
    jr $ra
     nop

# @library 800A87DC func_800A87DC
.section .text.func_800A87DC, "ax", @progbits
.globl func_800A87DC
func_800A87DC:
    addiu $sp, $sp, -0x48
    sw $ra, 0x1C($sp)
    sw $a0, 0x48($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
1:
    lw $t6, 0x48($sp)
    lw $t8, 0x24($sp)
    lbu $t7, 0x65($t6)
    addu $t9, $sp, $t8
    sb $t7, 0x28($t9)
    lw $t0, 0x24($sp)
    addiu $t1, $t0, 0x1
    slti $at, $t1, 0x20
    bne $at, $zero, 1b
     sw $t1, 0x24($sp)
    lw $t2, 0x48($sp)
    li $a2, 0x400
    addiu $a3, $sp, 0x28
    lw $a0, 0x4($t2)
    lw $a1, 0x8($t2)
    jal func_800A72D0
     sw $zero, 0x10($sp)
    lw $ra, 0x1C($sp)
    sw $v0, 0x20($sp)
    lw $v0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @library 800A8F14 func_800A8F14
.section .text.func_800A8F14, "ax", @progbits
.globl func_800A8F14
func_800A8F14:
    addiu $sp, $sp, -0x130
    sw $ra, 0x14($sp)
    sw $a0, 0x130($sp)
    sw $a1, 0x134($sp)
    sw $zero, 0x12C($sp)
1:
    lw $t6, 0x134($sp)
    lw $t7, 0x12C($sp)
    addu $t8, $t6, $t7
    sb $zero, 0x101($t8)
    lw $t9, 0x12C($sp)
    addiu $t0, $t9, 0x1
    slti $at, $t0, 0x100
    bne $at, $zero, 1b
     sw $t0, 0x12C($sp)
    lw $t2, 0x134($sp)
    li $t1, 0xFF
    sb $t1, 0x100($t2)
    lw $t3, 0x130($sp)
    sb $zero, 0x123($sp)
    lbu $t4, 0x64($t3)
    blez $t4, 12f
     nop
2:
    lbu $t5, 0x123($sp)
    blez $t5, 3f
     nop
    li $t6, 0x1
    b 4f
     sw $t6, 0x124($sp)
3:
    lw $t7, 0x130($sp)
    lw $t8, 0x60($t7)
    sw $t8, 0x124($sp)
4:
    lw $a0, 0x130($sp)
    addiu $a1, $sp, 0x20
    move $a2, $zero
    jal func_800A84BC
     lbu $a3, 0x123($sp)
    sw $v0, 0x1C($sp)
    lw $t9, 0x1C($sp)
    beq $t9, $zero, 5f
     li $at, 0x3
    beq $t9, $at, 5f
     nop
    b 13f
     move $v0, $t9
5:
    lw $t0, 0x124($sp)
    slti $at, $t0, 0x80
    beq $at, $zero, 11f
     sw $t0, 0x12C($sp)
6:
    lw $t2, 0x12C($sp)
    addiu $t4, $sp, 0x20
    addiu $t1, $sp, 0x120
    sll $t3, $t2, 1
    addu $t5, $t3, $t4
    lhu $at, 0x0($t5)
    sh $at, 0x0($t1)
    lw $t9, 0x130($sp)
    lhu $t8, 0x120($sp)
    lw $t0, 0x60($t9)
    slt $at, $t8, $t0
    bne $at, $zero, 10f
     nop
    lbu $t2, 0x120($sp)
    lbu $t3, 0x123($sp)
    beq $t2, $t3, 10f
     nop
    lbu $t4, 0x121($sp)
    lw $t9, 0x134($sp)
    bgez $t4, 7f
     sra $t6, $t4, 2
    addiu $at, $t4, 0x3
    sra $t6, $at, 2
7:
    bgez $t2, 8f
     andi $t1, $t2, 0x7
    beq $t1, $zero, 8f
     nop
    addiu $t1, $t1, -0x8
8:
    sll $t5, $t1, 5
    addu $t7, $t6, $t5
    sw $t7, 0x128($sp)
    addu $t8, $t9, $t7
    lbu $t0, 0x101($t8)
    bgez $t3, 9f
     andi $t4, $t3, 0x7
    beq $t4, $zero, 9f
     nop
    addiu $t4, $t4, -0x8
9:
    li $t2, 0x1
    sllv $t1, $t2, $t4
    or $t6, $t0, $t1
    sb $t6, 0x101($t8)
10:
    lw $t5, 0x12C($sp)
    addiu $t9, $t5, 0x1
    slti $at, $t9, 0x80
    bne $at, $zero, 6b
     sw $t9, 0x12C($sp)
11:
    lbu $t7, 0x123($sp)
    lw $t4, 0x130($sp)
    addiu $t3, $t7, 0x1
    sb $t3, 0x123($sp)
    lbu $t0, 0x64($t4)
    andi $t2, $t3, 0xFF
    slt $at, $t2, $t0
    bne $at, $zero, 2b
     nop
12:
    move $v0, $zero
13:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x130
    jr $ra
     nop

# @library 800A90C8 func_800A90C8
.section .text.func_800A90C8, "ax", @progbits
.globl func_800A90C8
func_800A90C8:
    addiu $sp, $sp, -0x30
    sw $a1, 0x34($sp)
    lbu $t8, 0x34($sp)
    lbu $t6, 0x35($sp)
    sw $a0, 0x30($sp)
    lw $t2, 0x30($sp)
    sw $ra, 0x14($sp)
    sw $a2, 0x38($sp)
    sw $zero, 0x24($sp)
    sw $zero, 0x18($sp)
    bgez $t6, 1f
     sra $t7, $t6, 2
    addiu $at, $t6, 0x3
    sra $t7, $at, 2
1:
    bgez $t8, 2f
     andi $t9, $t8, 0x7
    beq $t9, $zero, 2f
     nop
    addiu $t9, $t9, -0x8
2:
    sll $t0, $t9, 5
    addu $t1, $t7, $t0
    sw $t1, 0x28($sp)
    sb $zero, 0x23($sp)
    lbu $t3, 0x64($t2)
    blez $t3, 14f
     nop
3:
    lbu $t4, 0x23($sp)
    blez $t4, 4f
     nop
    li $t5, 0x1
    b 5f
     sw $t5, 0x1C($sp)
4:
    lw $t6, 0x30($sp)
    lw $t8, 0x60($t6)
    sw $t8, 0x1C($sp)
5:
    lbu $t9, 0x23($sp)
    lbu $t7, 0x34($sp)
    beq $t9, $t7, 7f
     nop
    lw $t0, 0x38($sp)
    lw $t1, 0x28($sp)
    li $t5, 0x1
    addu $t2, $t0, $t1
    lbu $t3, 0x101($t2)
    bgez $t9, 6f
     andi $t4, $t9, 0x7
    beq $t4, $zero, 6f
     nop
    addiu $t4, $t4, -0x8
6:
    sllv $t6, $t5, $t4
    and $t8, $t3, $t6
    beq $t8, $zero, 13f
     nop
7:
    lw $t0, 0x38($sp)
    lbu $t7, 0x23($sp)
    lbu $t1, 0x100($t0)
    beq $t7, $t1, 9f
     nop
    lw $a0, 0x30($sp)
    move $a1, $t0
    move $a2, $zero
    jal func_800A84BC
     move $a3, $t7
    sw $v0, 0x18($sp)
    lw $t2, 0x18($sp)
    beq $t2, $zero, 8f
     li $at, 0x3
    beq $t2, $at, 8f
     nop
    b 15f
     move $v0, $t2
8:
    lbu $t9, 0x23($sp)
    lw $t5, 0x38($sp)
    sb $t9, 0x100($t5)
9:
    lw $t3, 0x24($sp)
    lw $t4, 0x1C($sp)
    slti $at, $t3, 0x2
    beq $at, $zero, 12f
     sw $t4, 0x2C($sp)
    slti $at, $t4, 0x80
    beq $at, $zero, 12f
     nop
10:
    lw $t8, 0x2C($sp)
    lw $t6, 0x38($sp)
    lhu $t2, 0x34($sp)
    sll $t1, $t8, 1
    addu $t0, $t6, $t1
    lhu $t7, 0x0($t0)
    bne $t7, $t2, 11f
     nop
    lw $t9, 0x24($sp)
    addiu $t5, $t9, 0x1
    sw $t5, 0x24($sp)
11:
    lw $t3, 0x2C($sp)
    lw $t8, 0x24($sp)
    addiu $t4, $t3, 0x1
    slti $at, $t8, 0x2
    beq $at, $zero, 12f
     sw $t4, 0x2C($sp)
    slti $at, $t4, 0x80
    bne $at, $zero, 10b
     nop
12:
    lw $t6, 0x24($sp)
    slti $at, $t6, 0x2
    bne $at, $zero, 13f
     nop
    b 15f
     li $v0, 0x2
13:
    lbu $t1, 0x23($sp)
    lw $t2, 0x30($sp)
    addiu $t0, $t1, 0x1
    sb $t0, 0x23($sp)
    lbu $t9, 0x64($t2)
    andi $t7, $t0, 0xFF
    slt $at, $t7, $t9
    bne $at, $zero, 3b
     nop
14:
    lw $v0, 0x24($sp)
15:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @library 800A92B0 func_800A92B0
# @table 800E1C54 func_800A92B0_table
.section .text.func_800A92B0, "ax", @progbits
.globl func_800A92B0
func_800A92B0:
    addiu $sp, $sp, -0x18
    sw $a1, 0x20($sp)
    sw $ra, 0x14($sp)
    andi $t6, $a1, 0xFF
    slti $at, $t6, 0x26
    move $a1, $t6
    sw $zero, 0xC($s0)
    sw $zero, 0x10($s0)
    sw $zero, 0x14($s0)
    sw $zero, 0x18($s0)
    sw $zero, 0x1C($s0)
    sw $zero, 0x20($s0)
    bne $at, $zero, 1f
     move $v1, $t6
    addiu $t7, $t6, -0x45
    sltiu $at, $t7, 0x34
    beq $at, $zero, 44f
     sll $t7, $t7, 2
    lui $at, %hi(func_800A92B0_table)
    addu $at, $at, $t7
    lw $t7, %lo(func_800A92B0_table)($at)
    jr $t7
     nop
1:
    li $at, 0x25
    beql $v1, $at, 43f
     lw $t8, 0xC($s0)
    b 45f
     lw $t6, 0xC($s0)
2:
    lw $t8, 0x0($a2)
    li $at, -0x4
    addiu $t9, $t8, 0x3
    and $t6, $t9, $at
    addiu $t7, $t6, 0x4
    sw $t7, 0x0($a2)
    lw $t6, 0xC($s0)
    lw $t9, -0x4($t7)
    addu $t7, $a3, $t6
    sb $t9, 0x0($t7)
    lw $t8, 0xC($s0)
    addiu $t6, $t8, 0x1
    b 46f
     sw $t6, 0xC($s0)
3:
    lbu $v0, 0x34($s0)
    li $at, 0x6C
    bnel $v0, $at, 4f
     li $at, 0x4C
    lw $t9, 0x0($a2)
    li $at, -0x4
    addiu $t7, $t9, 0x3
    and $t8, $t7, $at
    addiu $t6, $t8, 0x4
    sw $t6, 0x0($a2)
    lw $t7, -0x4($t6)
    sra $t8, $t7, 31
    sw $t8, 0x0($s0)
    b 6f
     sw $t7, 0x4($s0)
    li $at, 0x4C
4:
    bnel $v0, $at, 5f
     lw $t7, 0x0($a2)
    lw $t6, 0x0($a2)
    li $at, -0x8
    addiu $t7, $t6, 0x7
    and $t8, $t7, $at
    addiu $t9, $t8, 0x8
    sw $t9, 0x0($a2)
    lw $t8, -0x8($t9)
    lw $t9, -0x4($t9)
    sw $t8, 0x0($s0)
    b 6f
     sw $t9, 0x4($s0)
    lw $t7, 0x0($a2)
5:
    li $at, -0x4
    addiu $t6, $t7, 0x3
    and $t8, $t6, $at
    addiu $t9, $t8, 0x4
    sw $t9, 0x0($a2)
    lw $t6, -0x4($t9)
    sra $t8, $t6, 31
    sw $t8, 0x0($s0)
    sw $t6, 0x4($s0)
6:
    lbu $t7, 0x34($s0)
    li $at, 0x68
    bnel $t7, $at, 7f
     lw $t6, 0x0($s0)
    lw $t7, 0x4($s0)
    sll $t9, $t7, 16
    sra $t6, $t9, 16
    sra $t8, $t6, 31
    sw $t8, 0x0($s0)
    sw $t6, 0x4($s0)
    lw $t6, 0x0($s0)
7:
    bgtzl $t6, 9f
     lw $v0, 0x30($s0)
    bltzl $t6, 8f
     lw $t9, 0xC($s0)
    b 9f
     lw $v0, 0x30($s0)
    lw $t9, 0xC($s0)
8:
    li $t8, 0x2D
    addu $t6, $a3, $t9
    sb $t8, 0x0($t6)
    lw $t7, 0xC($s0)
    addiu $t9, $t7, 0x1
    b 11f
     sw $t9, 0xC($s0)
    lw $v0, 0x30($s0)
9:
    andi $t8, $v0, 0x2
    beq $t8, $zero, 10f
     andi $t6, $v0, 0x1
    lw $t7, 0xC($s0)
    li $t6, 0x2B
    addu $t9, $a3, $t7
    sb $t6, 0x0($t9)
    lw $t8, 0xC($s0)
    addiu $t7, $t8, 0x1
    b 11f
     sw $t7, 0xC($s0)
10:
    beql $t6, $zero, 12f
     lw $t9, 0xC($s0)
    lw $t8, 0xC($s0)
    li $t9, 0x20
    addu $t7, $a3, $t8
    sb $t9, 0x0($t7)
    lw $t6, 0xC($s0)
    addiu $t8, $t6, 0x1
    sw $t8, 0xC($s0)
11:
    lw $t9, 0xC($s0)
12:
    move $a0, $s0
    addu $t7, $t9, $a3
    jal func_800AF040
     sw $t7, 0x8($s0)
    b 47f
     lw $ra, 0x14($sp)
13:
    lbu $v0, 0x34($s0)
    li $at, 0x6C
    bnel $v0, $at, 14f
     li $at, 0x4C
    lw $t6, 0x0($a2)
    li $at, -0x4
    addiu $t8, $t6, 0x3
    and $t9, $t8, $at
    addiu $t7, $t9, 0x4
    sw $t7, 0x0($a2)
    lw $t8, -0x4($t7)
    sra $t6, $t8, 31
    sw $t6, 0x0($s0)
    b 16f
     sw $t8, 0x4($s0)
    li $at, 0x4C
14:
    bnel $v0, $at, 15f
     lw $t6, 0x0($a2)
    lw $t9, 0x0($a2)
    li $at, -0x8
    addiu $t8, $t9, 0x7
    and $t6, $t8, $at
    addiu $t7, $t6, 0x8
    sw $t7, 0x0($a2)
    lw $t9, -0x4($t7)
    lw $t8, -0x8($t7)
    sw $t9, 0x4($s0)
    b 16f
     sw $t8, 0x0($s0)
    lw $t6, 0x0($a2)
15:
    li $at, -0x4
    addiu $t7, $t6, 0x3
    and $t8, $t7, $at
    addiu $t9, $t8, 0x4
    sw $t9, 0x0($a2)
    lw $t7, -0x4($t9)
    sra $t8, $t7, 31
    sw $t8, 0x0($s0)
    sw $t7, 0x4($s0)
16:
    lbu $v0, 0x34($s0)
    li $at, 0x68
    bne $v0, $at, 17f
     nop
    lw $t7, 0x4($s0)
    li $t6, 0x0
    sw $t6, 0x0($s0)
    andi $t9, $t7, 0xFFFF
    b 18f
     sw $t9, 0x4($s0)
17:
    bnel $v0, $zero, 19f
     lw $t7, 0x30($s0)
    lw $t9, 0x4($s0)
    li $t8, 0x0
    sw $t8, 0x0($s0)
    sw $t9, 0x4($s0)
18:
    lw $t7, 0x30($s0)
19:
    andi $t6, $t7, 0x8
    beql $t6, $zero, 21f
     lw $t8, 0xC($s0)
    lw $t9, 0xC($s0)
    li $t8, 0x30
    li $at, 0x78
    addu $t7, $a3, $t9
    sb $t8, 0x0($t7)
    lw $t6, 0xC($s0)
    addiu $t9, $t6, 0x1
    beq $v1, $at, 20f
     sw $t9, 0xC($s0)
    li $at, 0x58
    bnel $v1, $at, 21f
     lw $t8, 0xC($s0)
20:
    lw $t8, 0xC($s0)
    addu $t7, $a3, $t8
    sb $a1, 0x0($t7)
    lw $t6, 0xC($s0)
    addiu $t9, $t6, 0x1
    sw $t9, 0xC($s0)
    lw $t8, 0xC($s0)
21:
    move $a0, $s0
    addu $t7, $t8, $a3
    jal func_800AF040
     sw $t7, 0x8($s0)
    b 47f
     lw $ra, 0x14($sp)
22:
    lbu $t6, 0x34($s0)
    li $at, 0x4C
    bnel $t6, $at, 27f
     lw $v0, 0x0($a2)
    lw $v0, 0x0($a2)
    andi $t9, $v0, 0x1
    beq $t9, $zero, 23f
     move $v1, $v0
    addiu $t8, $v1, 0x7
    sw $t8, 0x0($a2)
    b 26f
     addiu $v0, $t8, -0x16
23:
    andi $t7, $v1, 0x2
    beq $t7, $zero, 24f
     addiu $t9, $v0, 0x7
    addiu $t6, $v1, 0xA
    sw $t6, 0x0($a2)
    b 25f
     addiu $a0, $t6, -0x28
24:
    li $at, -0x8
    and $t8, $t9, $at
    addiu $a0, $t8, 0x8
    sw $a0, 0x0($a2)
25:
    move $v0, $a0
26:
    ldc1 $f4, -0x8($v0)
    b 32f
     sdc1 $f4, 0x0($s0)
    lw $v0, 0x0($a2)
27:
    andi $t6, $v0, 0x1
    beq $t6, $zero, 28f
     move $v1, $v0
    addiu $t9, $v1, 0x7
    sw $t9, 0x0($a2)
    b 31f
     addiu $v0, $t9, -0x16
28:
    andi $t8, $v1, 0x2
    beq $t8, $zero, 29f
     addiu $t6, $v0, 0x7
    addiu $t7, $v1, 0xA
    sw $t7, 0x0($a2)
    b 30f
     addiu $a0, $t7, -0x28
29:
    li $at, -0x8
    and $t9, $t6, $at
    addiu $a0, $t9, 0x8
    sw $a0, 0x0($a2)
30:
    move $v0, $a0
31:
    ldc1 $f6, -0x8($v0)
    sdc1 $f6, 0x0($s0)
32:
    lhu $t7, 0x0($s0)
    andi $t6, $t7, 0x8000
    beql $t6, $zero, 33f
     lw $v0, 0x30($s0)
    lw $t8, 0xC($s0)
    li $t9, 0x2D
    addu $t7, $a3, $t8
    sb $t9, 0x0($t7)
    lw $t6, 0xC($s0)
    addiu $t8, $t6, 0x1
    b 35f
     sw $t8, 0xC($s0)
    lw $v0, 0x30($s0)
33:
    andi $t9, $v0, 0x2
    beq $t9, $zero, 34f
     andi $t7, $v0, 0x1
    lw $t6, 0xC($s0)
    li $t7, 0x2B
    addu $t8, $a3, $t6
    sb $t7, 0x0($t8)
    lw $t9, 0xC($s0)
    addiu $t6, $t9, 0x1
    b 35f
     sw $t6, 0xC($s0)
34:
    beql $t7, $zero, 36f
     lw $t8, 0xC($s0)
    lw $t9, 0xC($s0)
    li $t8, 0x20
    addu $t6, $a3, $t9
    sb $t8, 0x0($t6)
    lw $t7, 0xC($s0)
    addiu $t9, $t7, 0x1
    sw $t9, 0xC($s0)
35:
    lw $t8, 0xC($s0)
36:
    move $a0, $s0
    addu $t6, $t8, $a3
    jal func_800AF850
     sw $t6, 0x8($s0)
    b 47f
     lw $ra, 0x14($sp)
37:
    lbu $v0, 0x34($s0)
    li $at, 0x68
    bnel $v0, $at, 38f
     li $at, 0x6C
    lw $t7, 0x0($a2)
    li $at, -0x4
    addiu $t9, $t7, 0x3
    and $t8, $t9, $at
    addiu $t6, $t8, 0x4
    sw $t6, 0x0($a2)
    lw $t9, -0x4($t6)
    lw $t7, 0x2C($s0)
    b 46f
     sh $t7, 0x0($t9)
    li $at, 0x6C
38:
    bnel $v0, $at, 39f
     li $at, 0x4C
    lw $t8, 0x0($a2)
    li $at, -0x4
    addiu $t6, $t8, 0x3
    and $t7, $t6, $at
    addiu $t9, $t7, 0x4
    sw $t9, 0x0($a2)
    lw $t6, -0x4($t9)
    lw $t8, 0x2C($s0)
    b 46f
     sw $t8, 0x0($t6)
    li $at, 0x4C
39:
    bnel $v0, $at, 40f
     lw $t7, 0x0($a2)
    lw $t7, 0x0($a2)
    li $at, -0x4
    addiu $t9, $t7, 0x3
    and $t8, $t9, $at
    addiu $t6, $t8, 0x4
    sw $t6, 0x0($a2)
    lw $t6, -0x4($t6)
    lw $t7, 0x2C($s0)
    li $t8, 0x0
    sw $t8, 0x0($t6)
    b 46f
     sw $t7, 0x4($t6)
    lw $t7, 0x0($a2)
40:
    li $at, -0x4
    addiu $t8, $t7, 0x3
    and $t9, $t8, $at
    addiu $t6, $t9, 0x4
    sw $t6, 0x0($a2)
    lw $t8, -0x4($t6)
    lw $t7, 0x2C($s0)
    b 46f
     sw $t7, 0x0($t8)
41:
    lw $t9, 0x0($a2)
    li $at, -0x4
    move $a0, $s0
    addiu $t6, $t9, 0x3
    and $t7, $t6, $at
    addiu $t8, $t7, 0x4
    sw $t8, 0x0($a2)
    lw $t6, -0x4($t8)
    lw $t7, 0xC($s0)
    li $a1, 0x78
    sra $t8, $t6, 31
    sw $t6, 0x4($s0)
    addu $t6, $t7, $a3
    sw $t8, 0x0($s0)
    jal func_800AF040
     sw $t6, 0x8($s0)
    b 47f
     lw $ra, 0x14($sp)
42:
    lw $t8, 0x0($a2)
    li $at, -0x4
    addiu $t9, $t8, 0x3
    and $t7, $t9, $at
    addiu $t6, $t7, 0x4
    sw $t6, 0x0($a2)
    lw $a0, -0x4($t6)
    jal strlen
     sw $a0, 0x8($s0)
    lw $v1, 0x24($s0)
    sw $v0, 0x14($s0)
    bltz $v1, 46f
     slt $at, $v1, $v0
    beql $at, $zero, 47f
     lw $ra, 0x14($sp)
    b 46f
     sw $v1, 0x14($s0)
    lw $t8, 0xC($s0)
43:
    li $t6, 0x25
    addu $t9, $a3, $t8
    sb $t6, 0x0($t9)
    lw $t7, 0xC($s0)
    addiu $t8, $t7, 0x1
    b 46f
     sw $t8, 0xC($s0)
44:
    lw $t6, 0xC($s0)
45:
    addu $t9, $a3, $t6
    sb $a1, 0x0($t9)
    lw $t7, 0xC($s0)
    addiu $t8, $t7, 0x1
    sw $t8, 0xC($s0)
46:
    lw $ra, 0x14($sp)
47:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.func_800A92B0_table, "a", @progbits
func_800A92B0_table:
    .word 22b
    .word 44b
    .word 22b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 13b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 2b
    .word 3b
    .word 22b
    .word 22b
    .word 22b
    .word 44b
    .word 3b
    .word 44b
    .word 44b
    .word 44b
    .word 44b
    .word 37b
    .word 13b
    .word 41b
    .word 44b
    .word 44b
    .word 42b
    .word 44b
    .word 13b
    .word 44b
    .word 44b
    .word 13b

# @library 800AA400 func_800AA400
.section .text.func_800AA400, "ax", @progbits
.globl func_800AA400
func_800AA400:
    mfc0 $v0, $12                        # Status
    jr $ra
     nop

# @library 800AA6A0 func_800AA6A0
.section .text.func_800AA6A0, "ax", @progbits
.globl func_800AA6A0
func_800AA6A0:
    lui $t6, %hi(D_8015F17C)
    lw $t6, %lo(D_8015F17C)($t6)
    addiu $sp, $sp, -0x20
    lui $at, 0xB000                      # 0xB0000000
    sw $ra, 0x14($sp)
    bne $t6, $at, 1f
     sw $zero, 0x1C($sp)
    lui $v0, %hi(D_8015F170)
    b 2f
     addiu $v0, $v0, %lo(D_8015F170)
1:
    lui $at, %hi(D_8015F174)
    sb $zero, %lo(D_8015F174)($at)
    lui $at, %hi(D_8015F17C)
    lui $t7, 0xB000                      # 0xB0000000
    sw $t7, %lo(D_8015F17C)($at)
    move $a0, $zero
    jal osPiReadIo
     addiu $a1, $sp, 0x1C
    lw $t8, 0x1C($sp)
    lui $at, %hi(D_8015F175)
    lui $a0, %hi(D_8015F170)
    andi $t9, $t8, 0xFF
    sb $t9, %lo(D_8015F175)($at)
    srl $t0, $t8, 8
    andi $t1, $t0, 0xFF
    lui $at, %hi(D_8015F178)
    sb $t1, %lo(D_8015F178)($at)
    lui $at, %hi(D_8015F177)
    srl $t2, $t8, 16
    srl $t4, $t8, 20
    andi $t3, $t2, 0xF
    andi $t5, $t4, 0xF
    sb $t3, %lo(D_8015F176)($at)
    sb $t5, %lo(D_8015F177)($at)
    lui $at, %hi(D_8015F179)
    addiu $a0, $a0, %lo(D_8015F170)
    sb $zero, %lo(D_8015F179)($at)
    addiu $a0, $a0, 0x14
    jal bzero
     li $a1, 0x60
    jal __osDisableInt
     nop
    lui $t6, %hi(D_800DF30C)
    lw $t6, %lo(D_800DF30C)($t6)
    lui $at, %hi(D_8015F170)
    lui $t7, %hi(D_8015F170)
    sw $t6, %lo(D_8015F170)($at)
    sw $v0, 0x18($sp)
    lui $at, %hi(D_800DF30C)
    addiu $t7, $t7, %lo(D_8015F170)
    sw $t7, %lo(D_800DF30C)($at)
    jal __osRestoreInt
     lw $a0, 0x18($sp)
    lui $v0, %hi(D_8015F170)
    addiu $v0, $v0, %lo(D_8015F170)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @library 800AA790 func_800AA790
.section .text.func_800AA790, "ax", @progbits
.globl func_800AA790
func_800AA790:
    li $t6, 0x2
    lui $at, %hi(D_8015F1F4)
    sb $t6, %lo(D_8015F1F4)($at)
    lui $at, %hi(D_8015F1FC)
    lui $t7, 0xA500                      # 0xA5000000
    sw $t7, %lo(D_8015F1FC)($at)
    lui $at, %hi(D_8015F1F5)
    li $t8, 0x3
    sb $t8, %lo(D_8015F1F5)($at)
    lui $at, %hi(D_8015F1F8)
    li $t9, 0x6
    sb $t9, %lo(D_8015F1F8)($at)
    lui $at, %hi(D_8015F1F7)
    li $t0, 0x6
    li $t1, 0x2
    sb $t0, %lo(D_8015F1F6)($at)
    sb $t1, %lo(D_8015F1F7)($at)
    addiu $sp, $sp, -0x20
    lui $at, %hi(D_8015F1F9)
    li $t2, 0x1
    sw $ra, 0x14($sp)
    sb $t2, %lo(D_8015F1F9)($at)
    li $t3, 0x3
    lui $t4, %hi(PI_BSD_DOM2_LAT_REG)
    sw $t3, %lo(PI_BSD_DOM2_LAT_REG)($t4)
    lui $t5, %hi(D_8015F1F8)
    lbu $t5, %lo(D_8015F1F8)($t5)
    lui $t6, %hi(PI_BSD_DOM2_PWD_REG)
    lui $t7, %hi(D_8015F1F6)
    sw $t5, %lo(PI_BSD_DOM2_PWD_REG)($t6)
    lbu $t7, %lo(D_8015F1F6)($t7)
    lui $t8, %hi(PI_BSD_DOM2_PGS_REG)
    lui $t9, %hi(D_8015F1F7)
    sw $t7, %lo(PI_BSD_DOM2_PGS_REG)($t8)
    lbu $t9, %lo(D_8015F1F7)($t9)
    lui $a0, %hi(D_8015F1F0)
    lui $t0, %hi(PI_BSD_DOM2_RLS_REG)
    addiu $a0, $a0, %lo(D_8015F1F0)
    addiu $a0, $a0, 0x14
    li $a1, 0x60
    jal bzero
     sw $t9, %lo(PI_BSD_DOM2_RLS_REG)($t0)
    jal __osDisableInt
     nop
    lui $t1, %hi(D_800DF30C)
    lw $t1, %lo(D_800DF30C)($t1)
    lui $at, %hi(D_8015F1F0)
    lui $t2, %hi(D_8015F1F0)
    sw $t1, %lo(D_8015F1F0)($at)
    lui $at, %hi(D_800DF30C)
    addiu $t2, $t2, %lo(D_8015F1F0)
    sw $t2, %lo(D_800DF30C)($at)
    sw $v0, 0x1C($sp)
    lui $at, %hi(D_8015F264)
    sw $t2, %lo(D_8015F264)($at)
    jal __osRestoreInt
     lw $a0, 0x1C($sp)
    lw $ra, 0x14($sp)
    lui $v0, %hi(D_8015F1F0)
    addiu $v0, $v0, %lo(D_8015F1F0)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 800ABB40 func_800ABB40
.section .text.func_800ABB40, "ax", @progbits
.globl func_800ABB40
func_800ABB40:
    mfc0 $v0, $9                         # Count
    jr $ra
     nop

# @library 800ABF80 func_800ABF80
.section .text.func_800ABF80, "ax", @progbits
.globl func_800ABF80
func_800ABF80:
    jr $ra
     sw $zero, 0x0($a0)

# @library 800AC080 func_800AC080
.section .text.func_800AC080, "ax", @progbits
.globl func_800AC080
func_800AC080:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(func_800AE604)
    lui $a2, %hi(func_800AE5D0)
    addiu $a2, $a2, %lo(func_800AE5D0)
    addiu $a1, $a1, %lo(func_800AE604)
    sw $a0, 0x18($sp)
    jal func_800AFF50
     li $a3, 0x3
    lw $a0, 0x18($sp)
    li $t6, 0x1
    sw $zero, 0x14($a0)
    sw $t6, 0x18($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800AC0C4 func_800AC0C4
.section .text.func_800AC0C4, "ax", @progbits
.globl func_800AC0C4
func_800AC0C4:
    addiu $sp, $sp, -0x18
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    sw $ra, 0x14($sp)
    lui $a2, %hi(func_800AC8C0)
    lui $a1, %hi(func_800AC8F0)
    addiu $a1, $a1, %lo(func_800AC8F0)
    addiu $a2, $a2, %lo(func_800AC8C0)
    sw $a0, 0x18($sp)
    jal func_800AFF50
     li $a3, 0x7
    lw $a0, 0x18($sp)
    sw $zero, 0x14($a0)
    lw $t6, 0x20($sp)
    sw $t6, 0x18($a0)
    lw $t7, 0x1C($sp)
    sw $t7, 0x1C($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800AC118 func_800AC118
.section .text.func_800AC118, "ax", @progbits
.globl func_800AC118
func_800AC118:
    addiu $sp, $sp, -0x18
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    sw $ra, 0x14($sp)
    lui $a2, %hi(func_800AE4C0)
    lui $a1, %hi(func_800AE4F0)
    addiu $a1, $a1, %lo(func_800AE4F0)
    addiu $a2, $a2, %lo(func_800AE4C0)
    sw $a0, 0x18($sp)
    jal func_800AFF50
     li $a3, 0x6
    lw $a0, 0x18($sp)
    sw $zero, 0x14($a0)
    lw $t6, 0x20($sp)
    sw $t6, 0x18($a0)
    lw $t7, 0x1C($sp)
    sw $t7, 0x1C($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800AC16C func_800AC16C
.section .text.func_800AC16C, "ax", @progbits
.globl func_800AC16C
func_800AC16C:
    addiu $sp, $sp, -0x20
    sw $a1, 0x24($sp)
    sw $ra, 0x1C($sp)
    lui $a1, %hi(func_800AD64C)
    lui $a2, %hi(func_800AD560)
    addiu $a2, $a2, %lo(func_800AD560)
    addiu $a1, $a1, %lo(func_800AD64C)
    sw $a0, 0x20($sp)
    jal func_800AFF50
     li $a3, 0x1
    li $t6, 0x20
    sw $t6, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    lw $a2, 0x24($sp)
    jal alHeapDBAlloc
     li $a3, 0x1
    lw $t0, 0x20($sp)
    lui $at, 0x3F80                      # 1f
    mtc1 $zero, $f4
    mtc1 $at, $f6
    li $t7, 0x1
    sw $v0, 0x14($t0)
    sw $t7, 0x24($t0)
    sw $zero, 0x30($t0)
    sw $zero, 0x1C($t0)
    sw $zero, 0x28($t0)
    sw $zero, 0x2C($t0)
    swc1 $f4, 0x20($t0)
    swc1 $f6, 0x18($t0)
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @library 800AC1F4 func_800AC1F4
.section .text.func_800AC1F4, "ax", @progbits
.globl func_800AC1F4
func_800AC1F4:
    addiu $sp, $sp, -0x28
    sw $a1, 0x2C($sp)
    sw $a2, 0x30($sp)
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lui $a2, %hi(func_800ACA10)
    lui $a1, %hi(func_800AD0BC)
    move $s0, $a0
    addiu $a1, $a1, %lo(func_800AD0BC)
    addiu $a2, $a2, %lo(func_800ACA10)
    jal func_800AFF50
     move $a3, $zero
    li $t6, 0x20
    sw $t6, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    lw $a2, 0x30($sp)
    jal alHeapDBAlloc
     li $a3, 0x1
    sw $v0, 0x14($s0)
    li $t7, 0x20
    sw $t7, 0x10($sp)
    lw $a2, 0x30($sp)
    move $a0, $zero
    move $a1, $zero
    jal alHeapDBAlloc
     li $a3, 0x1
    sw $v0, 0x18($s0)
    lw $t9, 0x2C($sp)
    addiu $a0, $s0, 0x34
    jalr $t9
     nop
    li $t8, 0x1
    sw $v0, 0x30($s0)
    sw $zero, 0x3C($s0)
    sw $t8, 0x40($s0)
    sw $zero, 0x44($s0)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800AC29C func_800AC29C
.section .text.func_800AC29C, "ax", @progbits
.globl func_800AC29C
func_800AC29C:
    addiu $sp, $sp, -0x20
    sw $a1, 0x24($sp)
    sw $ra, 0x1C($sp)
    lui $a1, %hi(func_800ADF6C)
    lui $a2, %hi(func_800AD974)
    addiu $a2, $a2, %lo(func_800AD974)
    addiu $a1, $a1, %lo(func_800ADF6C)
    sw $a0, 0x20($sp)
    jal func_800AFF50
     li $a3, 0x4
    li $t6, 0x50
    sw $t6, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    lw $a2, 0x24($sp)
    jal alHeapDBAlloc
     li $a3, 0x1
    lw $t0, 0x20($sp)
    li $v1, 0x1
    sw $v0, 0x14($t0)
    sw $v1, 0x38($t0)
    sw $zero, 0x48($t0)
    sh $v1, 0x1A($t0)
    sh $v1, 0x28($t0)
    sh $v1, 0x2E($t0)
    sh $v1, 0x1C($t0)
    sh $v1, 0x1E($t0)
    sh $zero, 0x20($t0)
    sh $zero, 0x22($t0)
    sh $v1, 0x26($t0)
    sh $zero, 0x24($t0)
    sw $zero, 0x30($t0)
    sw $zero, 0x34($t0)
    sh $zero, 0x18($t0)
    sw $zero, 0x3C($t0)
    sw $zero, 0x40($t0)
    sw $zero, 0x44($t0)
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @library 800AC340 func_800AC340
.section .text.func_800AC340, "ax", @progbits
.globl func_800AC340
func_800AC340:
    lh $v0, 0x0($a0)
    li $t9, 0x4000
    li $t1, 0x1
    sll $t6, $v0, 14
    sra $v1, $t6, 15
    sll $t7, $v1, 16
    sra $v1, $t7, 16
    subu $t0, $t9, $v1
    sh $t0, 0x2($a0)
    sw $t1, 0x2C($a0)
    move $a1, $zero
    move $a2, $a0
1:
    addiu $a1, $a1, 0x1
    slti $at, $a1, 0x8
    addiu $a2, $a2, 0x2
    bne $at, $zero, 1b
     sh $zero, 0x6($a2)
    mtc1 $v1, $f4
    lui $at, 0x40D0                      # 16384.0, a double
    mtc1 $at, $f13
    cvt.d.w $f6, $f4
    mtc1 $zero, $f12
    addiu $a1, $a1, 0x1
    slti $at, $a1, 0x10
    sh $v1, 0x8($a2)
    div.d $f2, $f6, $f12
    addiu $a2, $a2, 0x2
    beq $at, $zero, 3f
     mov.d $f0, $f2
2:
    mul.d $f0, $f0, $f2
    addiu $a1, $a1, 0x1
    slti $at, $a1, 0x10
    addiu $a2, $a2, 0x2
    mul.d $f8, $f0, $f12
    trunc.w.d $f10, $f8
    mfc1 $t3, $f10
    bne $at, $zero, 2b
     sh $t3, 0x6($a2)
3:
    jr $ra
     nop

# @library 800AC3E0 func_800AC3E0
# @table 800E1DB0 func_800AC3E0_table
.section .text.func_800AC3E0, "ax", @progbits
.globl func_800AC3E0
func_800AC3E0:
    addiu $sp, $sp, -0x68
    sw $s6, 0x58($sp)
    move $s6, $a2
    sw $ra, 0x64($sp)
    sw $s5, 0x54($sp)
    sw $a1, 0x6C($sp)
    lui $a2, %hi(func_800B0864)
    move $s5, $a0
    sw $fp, 0x60($sp)
    sw $s7, 0x5C($sp)
    sw $s4, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s2, 0x48($sp)
    sw $s1, 0x44($sp)
    sw $s0, 0x40($sp)
    sdc1 $f26, 0x38($sp)
    sdc1 $f24, 0x30($sp)
    sdc1 $f22, 0x28($sp)
    sdc1 $f20, 0x20($sp)
    addiu $a2, $a2, %lo(func_800B0864)
    move $a1, $zero
    jal func_800AFF50
     li $a3, 0x5
    lw $v0, 0x6C($sp)
    lui $t6, %hi(func_800B087C)
    lui $t7, %hi(func_800B0608)
    addiu $t6, $t6, %lo(func_800B087C)
    addiu $t7, $t7, %lo(func_800B0608)
    sw $t6, 0x4($s5)
    sw $t7, 0x28($s5)
    lbu $t8, 0x1C($v0)
    lui $s3, %hi(D_800E0318)
    addiu $s3, $s3, %lo(D_800E0318)
    addiu $t9, $t8, -0x1
    sltiu $at, $t9, 0x6
    beq $at, $zero, 7f
     sll $t9, $t9, 2
    lui $at, %hi(func_800AC3E0_table)
    addu $at, $at, $t9
    lw $t9, %lo(func_800AC3E0_table)($at)
    jr $t9
     nop
1:
    lui $s3, %hi(D_800E01B0)
    b 7f
     addiu $s3, $s3, %lo(D_800E01B0)
2:
    lui $s3, %hi(D_800E0218)
    b 7f
     addiu $s3, $s3, %lo(D_800E0218)
3:
    lui $s3, %hi(D_800E02A0)
    b 7f
     addiu $s3, $s3, %lo(D_800E02A0)
4:
    lui $s3, %hi(D_800E02C8)
    b 7f
     addiu $s3, $s3, %lo(D_800E02C8)
5:
    lui $s3, %hi(D_800E02F0)
    b 7f
     addiu $s3, $s3, %lo(D_800E02F0)
6:
    b 7f
     lw $s3, 0x20($v0)
7:
    lw $t0, 0x0($s3)
    li $t2, 0x28
    li $s1, 0x2
    sb $t0, 0x24($s5)
    lw $t1, 0x4($s3)
    move $a0, $zero
    move $a1, $zero
    sw $t1, 0x1C($s5)
    sw $t2, 0x10($sp)
    move $a2, $s6
    jal alHeapDBAlloc
     andi $a3, $t0, 0xFF
    sw $v0, 0x20($s5)
    lw $a3, 0x1C($s5)
    li $t3, 0x2
    sw $t3, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    jal alHeapDBAlloc
     move $a2, $s6
    lw $t4, 0x1C($s5)
    sw $v0, 0x14($s5)
    sw $v0, 0x18($s5)
    beq $t4, $zero, 9f
     move $v1, $zero
    lw $t5, 0x14($s5)
8:
    sll $t6, $v1, 1
    addiu $v1, $v1, 0x1
    addu $t7, $t5, $t6
    sh $zero, 0x0($t7)
    lw $t9, 0x1C($s5)
    andi $t8, $v1, 0xFFFF
    move $v1, $t8
    sltu $at, $t8, $t9
    bnel $at, $zero, 8b
     lw $t5, 0x14($s5)
9:
    lbu $t0, 0x24($s5)
    move $s4, $zero
    lui $at, 0x3F80                      # 1f
    blez $t0, 16f
     li $fp, 0x1
    mtc1 $at, $f24
    lui $at, 0x447A                      # 1000f
    mtc1 $at, $f22
    lui $at, %hi(D_800E1DC8)
    mtc1 $zero, $f26
    ldc1 $f20, %lo(D_800E1DC8)($at)
    li $s7, 0x28
10:
    multu $s4, $s7
    sll $t3, $s1, 2
    lw $t1, 0x20($s5)
    addu $t4, $s3, $t3
    lw $t5, 0x0($t4)
    addiu $s1, $s1, 0x1
    andi $t6, $s1, 0xFFFF
    sll $t7, $t6, 2
    addu $t8, $s3, $t7
    addiu $s1, $t6, 0x1
    mflo $t2
    addu $s0, $t1, $t2
    sw $t5, 0x0($s0)
    lw $t9, 0x0($t8)
    andi $t0, $s1, 0xFFFF
    sll $t1, $t0, 2
    addu $t2, $s3, $t1
    sw $t9, 0x4($s0)
    lw $t3, 0x0($t2)
    addiu $s1, $t0, 0x1
    andi $t4, $s1, 0xFFFF
    sll $t5, $t4, 2
    addu $t6, $s3, $t5
    sh $t3, 0xA($s0)
    lw $t7, 0x0($t6)
    addiu $s1, $t4, 0x1
    andi $t8, $s1, 0xFFFF
    sll $t9, $t8, 2
    addu $t0, $s3, $t9
    sh $t7, 0x8($s0)
    lw $t1, 0x0($t0)
    addiu $s1, $t8, 0x1
    andi $t2, $s1, 0xFFFF
    sll $t3, $t2, 2
    addu $t4, $s3, $t3
    sh $t1, 0xC($s0)
    lw $v0, 0x0($t4)
    move $s1, $t2
    move $t0, $s1
    beq $v0, $zero, 12f
     addiu $s1, $t0, 0x2
    mtc1 $v0, $f4
    lw $t5, 0x6C($sp)
    lw $t8, 0x4($s0)
    cvt.s.w $f6, $f4
    lw $t6, 0x18($t5)
    lw $t9, 0x0($s0)
    addiu $s1, $t2, 0x1
    mtc1 $t6, $f16
    andi $t7, $s1, 0xFFFF
    div.s $f8, $f6, $f22
    subu $t0, $t8, $t9
    move $s1, $t7
    sll $t1, $s1, 2
    cvt.d.w $f18, $f16
    addu $t2, $s3, $t1
    lui $at, 0x41F0                      # 0x41F00000
    cvt.d.s $f0, $f8
    mtc1 $t0, $f8
    add.d $f10, $f0, $f0
    cvt.d.w $f16, $f8
    div.d $f4, $f10, $f18
    cvt.s.d $f6, $f4
    bgez $t0, 11f
     swc1 $f6, 0x10($s0)
    mtc1 $at, $f11
    mtc1 $zero, $f10
    nop
    add.d $f16, $f16, $f10
11:
    lw $t3, 0x0($t2)
    addiu $s1, $s1, 0x1
    andi $t4, $s1, 0xFFFF
    mtc1 $t3, $f18
    swc1 $f24, 0x14($s0)
    sw $zero, 0x18($s0)
    cvt.s.w $f4, $f18
    li $t5, 0x34
    move $s1, $t4
    move $a0, $zero
    move $a1, $zero
    move $a2, $s6
    cvt.d.s $f6, $f4
    move $a3, $fp
    div.d $f8, $f6, $f20
    mul.d $f10, $f8, $f16
    cvt.s.d $f18, $f10
    swc1 $f18, 0x1C($s0)
    jal alHeapDBAlloc
     sw $t5, 0x10($sp)
    sw $v0, 0x24($s0)
    li $t6, 0x20
    sw $t6, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    move $a2, $s6
    jal alHeapDBAlloc
     move $a3, $fp
    lw $t7, 0x24($s0)
    sw $v0, 0x14($t7)
    lw $t8, 0x24($s0)
    swc1 $f26, 0x20($t8)
    lw $t9, 0x24($s0)
    b 13f
     sw $fp, 0x24($t9)
12:
    andi $t1, $s1, 0xFFFF
    sw $zero, 0x24($s0)
    move $s1, $t1
13:
    sll $t2, $s1, 2
    addu $s2, $s3, $t2
    lw $t3, 0x0($s2)
    move $a0, $zero
    move $a1, $zero
    beq $t3, $zero, 14f
     move $a2, $s6
    li $t4, 0x30
    sw $t4, 0x10($sp)
    jal alHeapDBAlloc
     move $a3, $fp
    sw $v0, 0x20($s0)
    li $t5, 0x8
    sw $t5, 0x10($sp)
    move $a0, $zero
    move $a1, $zero
    move $a2, $s6
    jal alHeapDBAlloc
     move $a3, $fp
    lw $t6, 0x20($s0)
    addiu $s1, $s1, 0x1
    andi $t9, $s1, 0xFFFF
    sw $v0, 0x28($t6)
    lw $t8, 0x20($s0)
    lw $t7, 0x0($s2)
    move $s1, $t9
    sh $t7, 0x0($t8)
    jal func_800AC340
     lw $a0, 0x20($s0)
    b 15f
     lbu $t2, 0x24($s5)
14:
    addiu $s1, $s1, 0x1
    andi $t0, $s1, 0xFFFF
    sw $zero, 0x20($s0)
    move $s1, $t0
    lbu $t2, 0x24($s5)
15:
    addiu $s4, $s4, 0x1
    andi $t1, $s4, 0xFFFF
    slt $at, $t1, $t2
    bne $at, $zero, 10b
     move $s4, $t1
16:
    lw $ra, 0x64($sp)
    ldc1 $f20, 0x20($sp)
    ldc1 $f22, 0x28($sp)
    ldc1 $f24, 0x30($sp)
    ldc1 $f26, 0x38($sp)
    lw $s0, 0x40($sp)
    lw $s1, 0x44($sp)
    lw $s2, 0x48($sp)
    lw $s3, 0x4C($sp)
    lw $s4, 0x50($sp)
    lw $s5, 0x54($sp)
    lw $s6, 0x58($sp)
    lw $s7, 0x5C($sp)
    lw $fp, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x68
.section .rodata.func_800AC3E0_table, "a", @progbits
func_800AC3E0_table:
    .word 1b
    .word 2b
    .word 4b
    .word 5b
    .word 3b
    .word 6b

# @library 800AC820 func_800AC820
.section .text.func_800AC820, "ax", @progbits
.globl func_800AC820
func_800AC820:
    addiu $sp, $sp, -0x20
    sll $t0, $a1, 16
    sra $t6, $t0, 16
    sw $s1, 0x18($sp)
    sll $s1, $t6, 2
    sw $ra, 0x1C($sp)
    sw $s0, 0x14($sp)
    sw $a1, 0x24($sp)
    addu $s1, $s1, $t6
    lw $t7, 0x34($a0)
    sll $s1, $s1, 2
    subu $s1, $s1, $t6
    move $s0, $a0
    sll $s1, $s1, 2
    move $a1, $a2
    addu $a0, $t7, $s1
    addiu $a0, $a0, 0x20
    jal func_800AC3E0
     move $a2, $a3
    lw $t8, 0x34($s0)
    li $a1, 0x1
    addu $a2, $t8, $s1
    jal func_800B0864
     addiu $a0, $a2, 0x20
    lw $t9, 0x34($s0)
    lw $a0, 0x30($s0)
    li $a1, 0x2
    addu $a2, $t9, $s1
    jal func_800AC8C0
     addiu $a2, $a2, 0x20
    lw $t2, 0x34($s0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    addu $v0, $t2, $s1
    lw $s1, 0x18($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     addiu $v0, $v0, 0x20

# @library 800AC8C0 func_800AC8C0
.section .text.func_800AC8C0, "ax", @progbits
.globl func_800AC8C0
func_800AC8C0:
    li $at, 0x2
    bne $a1, $at, 1f
     lw $v0, 0x1C($a0)
    lw $t6, 0x14($a0)
    sll $t7, $t6, 2
    addu $t8, $v0, $t7
    sw $a2, 0x0($t8)
    lw $t9, 0x14($a0)
    addiu $t0, $t9, 0x1
    sw $t0, 0x14($a0)
1:
    jr $ra
     move $v0, $zero

# @library 800AC8F0 func_800AC8F0
.section .text.func_800AC8F0, "ax", @progbits
.globl func_800AC8F0
func_800AC8F0:
    addiu $sp, $sp, -0x48
    lw $t0, 0x58($sp)
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lw $v1, 0x1C($a0)
    lui $t6, 0x200                       # 0x02000440
    sll $v0, $a2, 1
    lui $t7, 0x200                       # 0x02000580
    ori $t6, $t6, 0x440
    ori $t7, $t7, 0x580
    sw $t6, 0x0($t0)
    sw $v0, 0x4($t0)
    sw $t7, 0x8($t0)
    sw $v0, 0xC($t0)
    lw $t8, 0x14($a0)
    move $s5, $a2
    move $s7, $a1
    move $fp, $a3
    move $s4, $a0
    move $s0, $zero
    blez $t8, 2f
     addiu $s3, $t0, 0x10
    lui $s2, 0xC00                       # 0x0C007FFF
    ori $s2, $s2, 0x7FFF
    move $s1, $v1
    andi $s6, $v0, 0xFFFF
1:
    lw $a0, 0x0($s1)
    sw $s3, 0x10($sp)
    move $a1, $s7
    lw $t9, 0x4($a0)
    move $a2, $s5
    move $a3, $fp
    jalr $t9
     nop
    lui $t2, 0x6C0                       # 0x06C00440
    lui $t3, 0x800                       # 0x08000580
    lui $t1, 0x800                       # 0x08000000
    ori $t2, $t2, 0x440
    ori $t3, $t3, 0x580
    sw $t1, 0x0($v0)
    sw $s6, 0x4($v0)
    sw $t2, 0xC($v0)
    sw $s2, 0x8($v0)
    sw $t3, 0x14($v0)
    sw $s2, 0x10($v0)
    lw $t4, 0x14($s4)
    addiu $s0, $s0, 0x1
    addiu $s1, $s1, 0x4
    slt $at, $s0, $t4
    bne $at, $zero, 1b
     addiu $s3, $v0, 0x18
2:
    lw $ra, 0x44($sp)
    move $v0, $s3
    lw $s3, 0x2C($sp)
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s4, 0x30($sp)
    lw $s5, 0x34($sp)
    lw $s6, 0x38($sp)
    lw $s7, 0x3C($sp)
    lw $fp, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @library 800ACA10 func_800ACA10
.section .text.func_800ACA10, "ax", @progbits
.globl func_800ACA10
func_800ACA10:
    addiu $sp, $sp, -0x18
    li $at, 0x4
    sw $ra, 0x14($sp)
    beq $a1, $at, 7f
     move $a3, $a0
    li $at, 0x5
    bnel $a1, $at, 10f
     lw $ra, 0x14($sp)
    sw $a2, 0x28($a0)
    lw $t6, 0x0($a2)
    sw $zero, 0x38($a0)
    lui $t7, %hi(func_800AD0BC)
    sw $t6, 0x44($a0)
    lbu $v0, 0x8($a2)
    beql $v0, $zero, 1f
     lw $v0, 0x28($a3)
    li $a0, 0x1
    beq $v0, $a0, 5f
     lui $t0, %hi(func_800ACBE4)
    b 10f
     lw $ra, 0x14($sp)
    lw $v0, 0x28($a3)
1:
    addiu $t7, $t7, %lo(func_800AD0BC)
    sw $t7, 0x4($a3)
    lw $t8, 0x4($v0)
    li $a1, 0x9
    div $zero, $t8, $a1
    mflo $t9
    bne $a1, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $a1, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 3f
     nop
    break 6
3:
    multu $t9, $a1
    mflo $t0
    sw $t0, 0x4($v0)
    lw $v0, 0x28($a3)
    lw $a0, 0x10($v0)
    lw $t1, 0x0($a0)
    lw $t3, 0x4($a0)
    sll $t2, $t1, 4
    multu $t2, $t3
    mflo $t4
    sw $t4, 0x2C($a3)
    lw $v1, 0xC($v0)
    beql $v1, $zero, 4f
     sw $zero, 0x24($a3)
    lw $t5, 0x0($v1)
    lw $a1, 0x18($a3)
    li $a2, 0x20
    sw $t5, 0x1C($a3)
    lw $t6, 0xC($v0)
    lw $t7, 0x4($t6)
    sw $t7, 0x20($a3)
    lw $t8, 0xC($v0)
    lw $t9, 0x8($t8)
    sw $t9, 0x24($a3)
    lw $a0, 0xC($v0)
    jal func_800B0BC0
     addiu $a0, $a0, 0xC
    b 10f
     lw $ra, 0x14($sp)
    sw $zero, 0x24($a3)
4:
    sw $zero, 0x20($a3)
    b 9f
     sw $zero, 0x1C($a3)
5:
    lw $v0, 0x28($a3)
    addiu $t0, $t0, %lo(func_800ACBE4)
    sw $t0, 0x4($a3)
    lw $v1, 0xC($v0)
    beql $v1, $zero, 6f
     sw $zero, 0x24($a3)
    lw $t1, 0x0($v1)
    sw $t1, 0x1C($a3)
    lw $t2, 0xC($v0)
    lw $t3, 0x4($t2)
    sw $t3, 0x20($a3)
    lw $t4, 0xC($v0)
    lw $t5, 0x8($t4)
    b 9f
     sw $t5, 0x24($a3)
    sw $zero, 0x24($a3)
6:
    sw $zero, 0x20($a3)
    b 9f
     sw $zero, 0x1C($a3)
7:
    lw $v0, 0x28($a3)
    li $a0, 0x1
    sw $zero, 0x3C($a3)
    sw $a0, 0x40($a3)
    beq $v0, $zero, 9f
     sw $zero, 0x38($a3)
    lw $t6, 0x0($v0)
    sw $t6, 0x44($a3)
    lbu $v1, 0x8($v0)
    bne $v1, $zero, 8f
     nop
    lw $v1, 0xC($v0)
    beql $v1, $zero, 10f
     lw $ra, 0x14($sp)
    lw $t7, 0x8($v1)
    b 9f
     sw $t7, 0x24($a3)
8:
    bnel $a0, $v1, 10f
     lw $ra, 0x14($sp)
    lw $v1, 0xC($v0)
    beql $v1, $zero, 10f
     lw $ra, 0x14($sp)
    lw $t8, 0x8($v1)
    sw $t8, 0x24($a3)
9:
    lw $ra, 0x14($sp)
10:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800ACBE4 func_800ACBE4
.section .text.func_800ACBE4, "ax", @progbits
.globl func_800ACBE4
func_800ACBE4:
    addiu $sp, $sp, -0x50
    lw $t0, 0x60($sp)
    sw $s3, 0x20($sp)
    sw $s0, 0x14($sp)
    move $s0, $a0
    move $s3, $a2
    sw $ra, 0x24($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $a3, 0x5C($sp)
    move $t2, $a1
    bne $a2, $zero, 1f
     move $t1, $t0
    b 19f
     move $v0, $t0
1:
    lw $v0, 0x38($s0)
    lw $v1, 0x20($s0)
    addu $t6, $v0, $s3
    sltu $at, $v1, $t6
    beql $at, $zero, 12f
     lw $v0, 0x28($s0)
    lw $t7, 0x24($s0)
    subu $s2, $v1, $v0
    beql $t7, $zero, 12f
     lw $v0, 0x28($s0)
    blez $s2, 2f
     sll $s1, $s2, 1
    lw $a0, 0x44($s0)
    lw $a2, 0x34($s0)
    sw $t2, 0x54($sp)
    lw $t9, 0x30($s0)
    move $a1, $s1
    jalr $t9
     nop
    lw $t2, 0x54($sp)
    andi $a2, $v0, 0x7
    lw $t0, 0x60($sp)
    lh $t8, 0x0($t2)
    addu $a3, $s1, $a2
    andi $t5, $a3, 0x7
    subu $t6, $a3, $t5
    lui $at, 0x800                       # 0x08000000
    andi $t3, $t8, 0xFFFF
    or $t4, $t3, $at
    addiu $t7, $t6, 0x8
    addiu $t1, $t0, 0x8
    andi $t9, $t7, 0xFFFF
    move $a0, $t1
    subu $t3, $v0, $a2
    lui $t8, 0x400                       # 0x04000000
    sw $t9, 0x4($t0)
    sw $t4, 0x0($t0)
    sw $t3, 0x4($a0)
    sw $t8, 0x0($a0)
    b 3f
     addiu $t1, $t1, 0x8
2:
    move $a2, $zero
3:
    lh $t4, 0x0($t2)
    slt $at, $s2, $s3
    addu $t5, $t4, $a2
    sh $t5, 0x0($t2)
    lw $t6, 0x28($s0)
    lw $v0, 0x1C($s0)
    lw $t7, 0x0($t6)
    sll $t9, $v0, 1
    sw $v0, 0x38($s0)
    addu $t8, $t7, $t9
    sw $t8, 0x44($s0)
    beq $at, $zero, 11f
     lh $t0, 0x0($t2)
    lw $v0, 0x24($s0)
4:
    li $at, -0x1
    addu $t0, $t0, $s1
    beq $v0, $at, 5f
     subu $s3, $s3, $s2
    beq $v0, $zero, 5f
     addiu $t3, $v0, -0x1
    sw $t3, 0x24($s0)
5:
    lw $t4, 0x20($s0)
    lw $t5, 0x1C($s0)
    subu $v0, $t4, $t5
    sltu $at, $s3, $v0
    beq $at, $zero, 6f
     move $s2, $v0
    b 6f
     move $s2, $s3
6:
    lw $a0, 0x44($s0)
    lw $a2, 0x34($s0)
    sw $t1, 0x4C($sp)
    sw $t0, 0x2C($sp)
    lw $t9, 0x30($s0)
    sll $s1, $s2, 1
    move $a1, $s1
    jalr $t9
     nop
    lw $t0, 0x2C($sp)
    andi $a1, $v0, 0x7
    lw $t1, 0x4C($sp)
    andi $v1, $t0, 0x7
    beq $v1, $zero, 7f
     addu $a3, $s1, $a1
    li $t6, 0x8
    b 8f
     subu $a2, $t6, $v1
7:
    move $a2, $zero
8:
    addu $t7, $t0, $a2
    andi $t4, $a3, 0x7
    subu $t5, $a3, $t4
    andi $t8, $t7, 0xFFFF
    move $v1, $t1
    lui $at, 0x800                       # 0x08000000
    or $t3, $t8, $at
    addiu $t1, $t1, 0x8
    addiu $t9, $t5, 0x8
    andi $t6, $t9, 0xFFFF
    move $a0, $t1
    sw $t6, 0x4($v1)
    sw $t3, 0x0($v1)
    subu $t8, $v0, $a1
    lui $t7, 0x400                       # 0x04000000
    sw $t7, 0x0($a0)
    sw $t8, 0x4($a0)
    bne $a1, $zero, 9f
     addiu $t1, $t1, 0x8
    beq $a2, $zero, 10f
9:
     addu $t3, $t0, $a1
    lui $at, 0xFF                        # 0x00FFFFFF
    ori $at, $at, 0xFFFF
    addu $t4, $t3, $a2
    and $t5, $t4, $at
    move $v0, $t1
    lui $at, 0xA00                       # 0x0A000000
    sll $t7, $t0, 16
    andi $t8, $s1, 0xFFFF
    or $t3, $t7, $t8
    or $t9, $t5, $at
    sw $t9, 0x0($v0)
    sw $t3, 0x4($v0)
    addiu $t1, $t1, 0x8
10:
    slt $at, $s2, $s3
    bnel $at, $zero, 4b
     lw $v0, 0x24($s0)
11:
    lw $t4, 0x38($s0)
    lw $t9, 0x44($s0)
    sll $t6, $s3, 1
    addu $t5, $t4, $s3
    addu $t7, $t9, $t6
    sw $t5, 0x38($s0)
    sw $t7, 0x44($s0)
    b 19f
     move $v0, $t1
    lw $v0, 0x28($s0)
12:
    lw $a0, 0x44($s0)
    sll $s1, $s3, 1
    lw $t8, 0x0($v0)
    lw $t4, 0x4($v0)
    addu $v1, $a0, $s1
    subu $t3, $v1, $t8
    subu $s2, $t3, $t4
    bgezl $s2, 13f
     slt $at, $s1, $s2
    move $s2, $zero
    slt $at, $s1, $s2
13:
    beql $at, $zero, 14f
     slt $at, $s2, $s1
    move $s2, $s1
    slt $at, $s2, $s1
14:
    beql $at, $zero, 16f
     sw $v1, 0x44($s0)
    blez $s3, 15f
     move $a2, $zero
    lw $a2, 0x34($s0)
    subu $a1, $s1, $s2
    sw $a1, 0x48($sp)
    sw $t2, 0x54($sp)
    lw $t9, 0x30($s0)
    jalr $t9
     nop
    lw $t2, 0x54($sp)
    lw $a3, 0x48($sp)
    andi $a2, $v0, 0x7
    lh $t5, 0x0($t2)
    lw $t0, 0x60($sp)
    addu $a3, $a3, $a2
    andi $t8, $a3, 0x7
    subu $t3, $a3, $t8
    lui $at, 0x800                       # 0x08000000
    andi $t6, $t5, 0xFFFF
    or $t7, $t6, $at
    addiu $t4, $t3, 0x8
    addiu $t1, $t0, 0x8
    andi $t9, $t4, 0xFFFF
    move $a0, $t1
    subu $t6, $v0, $a2
    lui $t5, 0x400                       # 0x04000000
    sw $t9, 0x4($t0)
    sw $t7, 0x0($t0)
    sw $t6, 0x4($a0)
    sw $t5, 0x0($a0)
    b 15f
     addiu $t1, $t1, 0x8
15:
    lh $t7, 0x0($t2)
    addu $t8, $t7, $a2
    sh $t8, 0x0($t2)
    lw $t3, 0x38($s0)
    lw $t9, 0x44($s0)
    addu $t4, $t3, $s3
    addu $t5, $t9, $s1
    sw $t4, 0x38($s0)
    b 16f
     sw $t5, 0x44($s0)
    sw $v1, 0x44($s0)
16:
    beq $s2, $zero, 18f
     subu $v1, $s1, $s2
    bgez $v1, 17f
     move $v0, $t1
    move $v1, $zero
17:
    lh $t6, 0x0($t2)
    lui $at, 0xFF                        # 0x00FFFFFF
    ori $at, $at, 0xFFFF
    addu $t7, $t6, $v1
    and $t8, $t7, $at
    lui $at, 0x200                       # 0x02000000
    or $t3, $t8, $at
    sw $t3, 0x0($v0)
    sw $s2, 0x4($v0)
    addiu $t1, $t1, 0x8
18:
    move $v0, $t1
19:
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @library 800ACF90 func_800ACF90
.section .text.func_800ACF90, "ax", @progbits
.globl func_800ACF90
func_800ACF90:
    addiu $sp, $sp, -0x18
    sw $s3, 0x2C($sp)
    sw $s5, 0x28($sp)
    sll $t6, $s3, 16
    sll $t8, $s5, 16
    sra $s5, $t8, 16
    sra $s3, $t6, 16
    blez $s1, 1f
     sw $ra, 0x14($sp)
    lw $t9, 0x30($s2)
    lw $a0, 0x44($s2)
    move $a1, $s1
    jalr $t9
     lw $a2, 0x34($s2)
    andi $a2, $v0, 0x7
    addu $s1, $s1, $a2
    andi $t6, $s3, 0xFFFF
    lui $at, 0x800                       # 0x08000000
    or $t7, $t6, $at
    andi $t8, $s1, 0x7
    move $a0, $s0
    subu $t9, $s1, $t8
    addiu $t6, $t9, 0x8
    sw $t7, 0x0($a0)
    addiu $s0, $s0, 0x8
    andi $t7, $t6, 0xFFFF
    move $a1, $s0
    sw $t7, 0x4($a0)
    subu $t9, $v0, $a2
    lui $t8, 0x400                       # 0x04000000
    sw $t8, 0x0($a1)
    sw $t9, 0x4($a1)
    b 2f
     addiu $s0, $s0, 0x8
1:
    move $a2, $zero
2:
    andi $t6, $s4, 0x2
    beq $t6, $zero, 3f
     move $v0, $s0
    lui $t7, 0xF00                       # 0x0F000000
    sw $t7, 0x0($v0)
    lw $t8, 0x18($s2)
    lui $at, 0x1FFF                      # 0x1FFFFFFF
    ori $at, $at, 0xFFFF
    and $t9, $t8, $at
    sw $t9, 0x4($v0)
    addiu $s0, $s0, 0x8
3:
    addu $t6, $s3, $a2
    andi $t7, $t6, 0xFFFF
    lui $at, 0x800                       # 0x08000000
    or $t8, $t7, $at
    move $v1, $s0
    sw $t8, 0x0($v1)
    sll $t7, $s6, 1
    andi $t8, $t7, 0xFFFF
    sll $t6, $s5, 16
    or $t9, $t6, $t8
    andi $t7, $s4, 0xFF
    addiu $s0, $s0, 0x8
    sll $t6, $t7, 16
    lui $at, 0x100                       # 0x01000000
    sw $t9, 0x4($v1)
    or $t8, $t6, $at
    move $a0, $s0
    sw $t8, 0x0($a0)
    lw $t9, 0x14($s2)
    lui $at, 0x1FFF                      # 0x1FFFFFFF
    ori $at, $at, 0xFFFF
    and $t7, $t9, $at
    sw $t7, 0x4($a0)
    sw $zero, 0x40($s2)
    lw $ra, 0x14($sp)
    addiu $s0, $s0, 0x8
    move $v0, $s0
    jr $ra
     addiu $sp, $sp, 0x18

# @library 800AD0BC func_800AD0BC
.section .text.func_800AD0BC, "ax", @progbits
.globl func_800AD0BC
func_800AD0BC:
    addiu $sp, $sp, -0xB0
    sw $s7, 0x44($sp)
    sw $a3, 0xBC($sp)
    move $a3, $a1
    move $s7, $a0
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    sw $a1, 0xB4($sp)
    move $t0, $a2
    bne $a2, $zero, 1f
     move $t5, $zero
    b 24f
     lw $v0, 0xC0($sp)
1:
    lw $t6, 0x2C($s7)
    lui $at, 0xFF                        # 0x00FFFFFF
    ori $at, $at, 0xFFFF
    lw $a1, 0xC0($sp)
    and $t7, $t6, $at
    lui $at, 0xB00                       # 0x0B000000
    or $t8, $t7, $at
    sw $t8, 0x0($a1)
    lw $t9, 0x28($s7)
    lui $at, 0x1FFF                      # 0x1FFFFFFF
    ori $at, $at, 0xFFFF
    lw $t6, 0x10($t9)
    addiu $t2, $a1, 0x8
    move $a2, $zero
    addiu $t7, $t6, 0x8
    and $t8, $t7, $at
    sw $t8, 0x4($a1)
    lw $v1, 0x38($s7)
    lw $a0, 0x20($s7)
    move $a1, $t0
    addu $t9, $v1, $t0
    sltu $t1, $a0, $t9
    beq $t1, $zero, 2f
     li $t7, 0x10
    lw $t1, 0x24($s7)
    sltu $t6, $zero, $t1
    move $t1, $t6
2:
    beq $t1, $zero, 3f
     li $at, 0x9
    b 3f
     subu $a1, $a0, $v1
3:
    lw $v1, 0x3C($s7)
    move $s0, $t2
    move $s2, $s7
    beq $v1, $zero, 4f
     move $s3, $zero
    b 4f
     subu $a2, $t7, $v1
4:
    subu $a0, $a1, $a2
    bgez $a0, 5f
     nop
    move $a0, $zero
5:
    beq $t1, $zero, 14f
     addiu $fp, $a0, 0xF
    addiu $fp, $a0, 0xF
    sra $t8, $fp, 4
    lh $s5, 0x0($a3)
    lw $s4, 0x40($s7)
    sll $t1, $t8, 3
    addu $t1, $t1, $t8
    move $s1, $t1
    sw $t1, 0x5C($sp)
    sw $t0, 0xB8($sp)
    sw $a3, 0xB4($sp)
    sw $a1, 0x8C($sp)
    move $fp, $t8
    jal func_800ACF90
     move $s6, $a0
    lw $v1, 0x3C($s7)
    lw $a1, 0x8C($sp)
    lw $a3, 0xB4($sp)
    lw $t0, 0xB8($sp)
    lw $t1, 0x5C($sp)
    beq $v1, $zero, 6f
     move $t2, $v0
    lh $t9, 0x0($a3)
    sll $t6, $v1, 1
    addu $t7, $t9, $t6
    b 7f
     sh $t7, 0x0($a3)
6:
    lh $t8, 0x0($a3)
    addiu $t9, $t8, 0x20
    sh $t9, 0x0($a3)
7:
    lw $v0, 0x1C($s7)
    lw $t7, 0x28($s7)
    slt $at, $a1, $t0
    andi $t6, $v0, 0xF
    sw $t6, 0x3C($s7)
    lw $t8, 0x0($t7)
    srl $t9, $v0, 4
    sll $t6, $t9, 3
    addu $t6, $t6, $t9
    addu $t7, $t8, $t6
    addiu $t9, $t7, 0x9
    sw $t9, 0x44($s7)
    sw $v0, 0x38($s7)
    beq $at, $zero, 13f
     lh $a2, 0x0($a3)
    sll $v1, $a1, 1
8:
    addiu $t8, $fp, 0x1
    sll $t6, $t8, 5
    lw $v0, 0x24($s7)
    addu $a3, $t6, $a2
    li $at, -0x20
    and $t7, $a3, $at
    li $at, -0x1
    subu $t0, $t0, $a1
    move $a3, $t7
    beq $v0, $at, 9f
     addu $a2, $a2, $v1
    beq $v0, $zero, 9f
     addiu $t9, $v0, -0x1
    sw $t9, 0x24($s7)
9:
    lw $t8, 0x20($s7)
    lw $t6, 0x1C($s7)
    move $s0, $t2
    move $s2, $s7
    subu $v0, $t8, $t6
    sltu $at, $t0, $v0
    beq $at, $zero, 10f
     sll $s5, $a3, 16
    b 11f
     move $a1, $t0
10:
    move $a1, $v0
11:
    lw $t7, 0x3C($s7)
    sra $t8, $s5, 16
    move $s5, $t8
    addu $a0, $a1, $t7
    addiu $a0, $a0, -0x10
    bgez $a0, 12f
     move $s3, $zero
    move $a0, $zero
12:
    lw $s4, 0x40($s7)
    addiu $fp, $a0, 0xF
    sra $t9, $fp, 4
    sll $t1, $t9, 3
    addu $t1, $t1, $t9
    ori $t6, $s4, 0x2
    move $s4, $t6
    move $s1, $t1
    sw $t1, 0x5C($sp)
    move $fp, $t9
    sw $t0, 0xB8($sp)
    sw $a3, 0x88($sp)
    sw $a2, 0x80($sp)
    sw $a1, 0x8C($sp)
    jal func_800ACF90
     move $s6, $a0
    lw $t7, 0x3C($s7)
    lw $a3, 0x88($sp)
    lui $at, 0xFF                        # 0x00FFFFFF
    sll $t9, $t7, 1
    ori $at, $at, 0xFFFF
    addu $t8, $t9, $a3
    and $t6, $t8, $at
    lw $a1, 0x8C($sp)
    lui $at, 0xA00                       # 0x0A000000
    lw $a2, 0x80($sp)
    or $t7, $t6, $at
    lw $t0, 0xB8($sp)
    lw $t1, 0x5C($sp)
    sll $v1, $a1, 1
    andi $t6, $v1, 0xFFFF
    sw $t7, 0x0($v0)
    sll $t8, $a2, 16
    or $t7, $t8, $t6
    slt $at, $a1, $t0
    sw $t7, 0x4($v0)
    bne $at, $zero, 8b
     addiu $t2, $v0, 0x8
13:
    lw $t9, 0x3C($s7)
    lw $t7, 0x38($s7)
    move $v0, $t2
    addu $t8, $t9, $t0
    andi $t6, $t8, 0xF
    lw $t8, 0x44($s7)
    sw $t6, 0x3C($s7)
    addu $t9, $t7, $t0
    addu $t6, $t8, $t1
    sw $t9, 0x38($s7)
    b 24f
     sw $t6, 0x44($s7)
14:
    lw $v0, 0x28($s7)
    sra $t7, $fp, 4
    lw $t9, 0x44($s7)
    sll $t1, $t7, 3
    lw $t8, 0x0($v0)
    addu $t1, $t1, $t7
    move $fp, $t7
    lw $t7, 0x4($v0)
    addu $t3, $t9, $t1
    subu $t6, $t3, $t8
    subu $v1, $t6, $t7
    bgez $v1, 15f
     sll $a1, $fp, 4
    move $v1, $zero
15:
    div $zero, $v1, $at
    mflo $v0
    sll $a0, $v0, 4
    addu $t4, $a1, $a2
    slt $at, $t4, $a0
    beq $at, $zero, 16f
     move $s0, $t2
    move $a0, $t4
16:
    andi $t8, $a0, 0xF
    subu $t6, $a0, $t8
    slt $at, $t6, $t0
    beq $at, $zero, 19f
     subu $a2, $t1, $v1
    lh $s5, 0x0($a3)
    lw $s4, 0x40($s7)
    li $t5, 0x1
    sw $t5, 0x7C($sp)
    sw $t4, 0x50($sp)
    sw $t1, 0x5C($sp)
    sw $t0, 0xB8($sp)
    sw $a3, 0xB4($sp)
    sw $a0, 0x90($sp)
    move $s2, $s7
    subu $s6, $a1, $a0
    move $s1, $a2
    jal func_800ACF90
     move $s3, $zero
    lw $v1, 0x3C($s7)
    lw $a0, 0x90($sp)
    lw $a3, 0xB4($sp)
    lw $t0, 0xB8($sp)
    lw $t1, 0x5C($sp)
    lw $t4, 0x50($sp)
    lw $t5, 0x7C($sp)
    beq $v1, $zero, 17f
     move $t2, $v0
    lh $t7, 0x0($a3)
    sll $t9, $v1, 1
    addu $t8, $t7, $t9
    b 18f
     sh $t8, 0x0($a3)
17:
    lh $t6, 0x0($a3)
    addiu $t7, $t6, 0x20
    sh $t7, 0x0($a3)
18:
    lw $t9, 0x3C($s7)
    lw $t7, 0x38($s7)
    addu $t8, $t9, $t0
    andi $t6, $t8, 0xF
    lw $t8, 0x44($s7)
    sw $t6, 0x3C($s7)
    addu $t9, $t7, $t0
    addu $t6, $t8, $t1
    sw $t9, 0x38($s7)
    b 20f
     sw $t6, 0x44($s7)
19:
    sw $zero, 0x3C($s7)
    sw $t3, 0x44($s7)
20:
    beq $a0, $zero, 23f
     move $v0, $t2
    beq $t5, $zero, 21f
     sw $zero, 0x3C($s7)
    subu $v1, $t4, $a0
    sll $t7, $v1, 1
    b 22f
     move $v1, $t7
21:
    move $v1, $zero
22:
    lh $t9, 0x0($a3)
    lui $at, 0xFF                        # 0x00FFFFFF
    ori $at, $at, 0xFFFF
    addu $t8, $t9, $v1
    and $t6, $t8, $at
    lui $at, 0x200                       # 0x02000000
    or $t7, $t6, $at
    sll $t9, $a0, 1
    sw $t9, 0x4($v0)
    sw $t7, 0x0($v0)
    addiu $t2, $t2, 0x8
23:
    move $v0, $t2
24:
    lw $ra, 0x4C($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    lw $s5, 0x3C($sp)
    lw $s6, 0x40($sp)
    lw $s7, 0x44($sp)
    lw $fp, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0xB0

# @library 800AD560 func_800AD560
# @table 800E1DD0 func_800AD560_table
.section .text.func_800AD560, "ax", @progbits
.globl func_800AD560
func_800AD560:
    addiu $t6, $a1, -0x1
    addiu $sp, $sp, -0x28
    sltiu $at, $t6, 0x9
    sw $ra, 0x14($sp)
    beq $at, $zero, 6f
     move $a3, $a0
    sll $t6, $t6, 2
    lui $at, %hi(func_800AD560_table)
    addu $at, $at, $t6
    lw $t6, %lo(func_800AD560_table)($at)
    jr $t6
     nop
1:
    b 7f
     sw $a2, 0x0($a3)
2:
    lw $a0, 0x0($a3)
    mtc1 $zero, $f4
    li $t7, 0x1
    sw $t7, 0x24($a3)
    sw $zero, 0x30($a3)
    sw $zero, 0x1C($a3)
    beq $a0, $zero, 7f
     swc1 $f4, 0x20($a3)
    lw $t9, 0x8($a0)
    li $a1, 0x4
    move $a2, $zero
    jalr $t9
     nop
    b 8f
     lw $ra, 0x14($sp)
3:
    lw $a0, 0x0($a3)
    li $t8, 0x1
    sw $t8, 0x30($a3)
    beql $a0, $zero, 8f
     lw $ra, 0x14($sp)
    lw $t9, 0x8($a0)
    li $a1, 0x9
    move $a2, $zero
    jalr $t9
     nop
    b 8f
     lw $ra, 0x14($sp)
4:
    sw $a2, 0x1C($sp)
    lwc1 $f6, 0x1C($sp)
    b 7f
     swc1 $f6, 0x18($a3)
5:
    li $t0, 0x1
    b 7f
     sw $t0, 0x1C($a3)
6:
    lw $a0, 0x0($a3)
    beql $a0, $zero, 8f
     lw $ra, 0x14($sp)
    lw $t9, 0x8($a0)
    jalr $t9
     nop
7:
    lw $ra, 0x14($sp)
8:
    addiu $sp, $sp, 0x28
    move $v0, $zero
    jr $ra
     nop
.section .rodata.func_800AD560_table, "a", @progbits
func_800AD560_table:
    .word 1b
    .word 6b
    .word 6b
    .word 2b
    .word 6b
    .word 6b
    .word 4b
    .word 5b
    .word 3b

# @library 800AD64C func_800AD64C
.section .text.func_800AD64C, "ax", @progbits
.globl func_800AD64C
func_800AD64C:
    addiu $sp, $sp, -0x50
    sw $ra, 0x1C($sp)
    sw $a1, 0x54($sp)
    lw $t1, 0x0($a0)
    li $t6, 0x140
    move $t0, $a0
    move $t2, $a2
    bne $a2, $zero, 1f
     sh $t6, 0x46($sp)
    b 5f
     lw $v0, 0x60($sp)
1:
    lw $t7, 0x1C($t0)
    lw $t8, 0x60($sp)
    beql $t7, $zero, 2f
     lwc1 $f2, 0x18($t0)
    sw $t8, 0x10($sp)
    sw $t2, 0x58($sp)
    lw $t9, 0x4($t1)
    move $a0, $t1
    addiu $a1, $sp, 0x46
    jalr $t9
     move $a2, $t2
    lh $t3, 0x46($sp)
    lui $at, 0xFF                        # 0x00FFFFFF
    ori $at, $at, 0xFFFF
    and $t4, $t3, $at
    lui $at, 0xA00                       # 0x0A000000
    lw $t2, 0x58($sp)
    or $t5, $t4, $at
    sw $t5, 0x0($v0)
    lw $t6, 0x54($sp)
    sll $t3, $t2, 1
    andi $t4, $t3, 0xFFFF
    lh $t8, 0x0($t6)
    addiu $a1, $v0, 0x8
    sll $t9, $t8, 16
    or $t5, $t9, $t4
    b 4f
     sw $t5, 0x4($v0)
    lwc1 $f2, 0x18($t0)
2:
    lui $at, %hi(D_800E1DF8)
    ldc1 $f4, %lo(D_800E1DF8)($at)
    cvt.d.s $f6, $f2
    lui $at, %hi(D_800E1E00)
    c.lt.d $f4, $f6
    nop
    bc1fl 3f
     lui $at, 0x4700                      # 0x47000000
    lwc1 $f8, %lo(D_800E1E00)($at)
    swc1 $f8, 0x18($t0)
    lwc1 $f2, 0x18($t0)
    lui $at, 0x4700                      # 32768f
3:
    mtc1 $at, $f12
    move $a0, $t1
    addiu $a1, $sp, 0x46
    mul.s $f10, $f2, $f12
    trunc.w.s $f16, $f10
    mfc1 $t7, $f16
    mtc1 $t2, $f16
    mtc1 $t7, $f18
    nop
    cvt.s.w $f4, $f18
    cvt.s.w $f18, $f16
    swc1 $f4, 0x18($t0)
    lwc1 $f6, 0x18($t0)
    div.s $f8, $f6, $f12
    lwc1 $f6, 0x20($t0)
    swc1 $f8, 0x18($t0)
    lwc1 $f10, 0x18($t0)
    mul.s $f4, $f10, $f18
    add.s $f0, $f6, $f4
    trunc.w.s $f8, $f0
    mfc1 $a2, $f8
    nop
    mtc1 $a2, $f16
    nop
    cvt.s.w $f10, $f16
    sub.s $f18, $f0, $f10
    swc1 $f18, 0x20($t0)
    lw $t3, 0x60($sp)
    sw $t2, 0x58($sp)
    sw $t0, 0x50($sp)
    sw $t3, 0x10($sp)
    lw $t9, 0x4($t1)
    jalr $t9
     nop
    lw $t0, 0x50($sp)
    lh $t5, 0x46($sp)
    lui $at, 0x4700                      # 32768f
    mtc1 $at, $f4
    lwc1 $f6, 0x18($t0)
    lui $at, 0x800                       # 0x08000000
    andi $t6, $t5, 0xFFFF
    lw $t2, 0x58($sp)
    or $t7, $t6, $at
    sw $t7, 0x0($v0)
    lw $t8, 0x54($sp)
    mul.s $f8, $f6, $f4
    sll $t5, $t2, 1
    lh $t9, 0x0($t8)
    andi $t6, $t5, 0xFFFF
    addiu $t8, $v0, 0x8
    sll $t4, $t9, 16
    or $t7, $t4, $t6
    trunc.w.s $f16, $f8
    sw $t7, 0x4($v0)
    sw $t8, 0x28($sp)
    lw $t3, 0x24($t0)
    mfc1 $v1, $f16
    lui $at, 0x500                       # 0x05000000
    andi $t9, $t3, 0xFF
    sll $t5, $t9, 16
    or $t4, $t5, $at
    andi $t6, $v1, 0xFFFF
    or $t7, $t4, $t6
    sw $t7, 0x8($v0)
    addiu $a1, $v0, 0x10
    lw $a0, 0x14($t0)
    jal osVirtualToPhysical
     sw $a1, 0x48($sp)
    lw $t8, 0x28($sp)
    lw $t0, 0x50($sp)
    lw $a1, 0x48($sp)
    sw $v0, 0x4($t8)
    sw $zero, 0x24($t0)
4:
    move $v0, $a1
5:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x50
    jr $ra
     nop

# @library 800AD860 func_800AD860
.section .text.func_800AD860, "ax", @progbits
.globl func_800AD860
func_800AD860:
    beq $a2, $zero, 1f
     li $t6, 0x1
    sllv $t7, $t6, $a2
    mtc1 $t7, $f4
    nop
    cvt.d.w $f6, $f4
    mul.d $f12, $f12, $f6
    nop
1:
    jr $ra
     mov.d $f0, $f12

# @library 800AD888 func_800AD888
.section .text.func_800AD888, "ax", @progbits
.globl func_800AD888
func_800AD888:
    mtc1 $zero, $f3
    mtc1 $zero, $f2
    sw $zero, 0x0($a2)
    lui $at, 0x3FF0                      # 0x3FF00000
    c.eq.d $f12, $f2
    nop
    bc1fl 1f
     c.lt.d $f2, $f12
    jr $ra
     mov.d $f0, $f12
    c.lt.d $f2, $f12
1:
    mtc1 $at, $f15
    mtc1 $zero, $f14
    lui $at, 0x3FE0                      # 0x3FE00000
    bc1fl 2f
     neg.d $f0, $f12
    b 2f
     mov.d $f0, $f12
    neg.d $f0, $f12
2:
    c.le.d $f14, $f0
    nop
    bc1fl 4f
     lui $at, 0x3FE0                      # 0.5, a double
    mtc1 $at, $f17
    mtc1 $zero, $f16
    nop
3:
    mul.d $f0, $f0, $f16
    lw $t6, 0x0($a2)
    addiu $t7, $t6, 0x1
    sw $t7, 0x0($a2)
    c.le.d $f14, $f0
    nop
    bc1t 3b
     nop
    lui $at, 0x3FE0                      # 0.5, a double
4:
    mtc1 $at, $f17
    mtc1 $zero, $f16
    nop
    c.lt.d $f0, $f16
    nop
    bc1fl 6f
     c.lt.d $f2, $f12
    add.d $f0, $f0, $f0
5:
    lw $t8, 0x0($a2)
    c.lt.d $f0, $f16
    addiu $t9, $t8, -0x1
    sw $t9, 0x0($a2)
    bc1tl 5b
     add.d $f0, $f0, $f0
    c.lt.d $f2, $f12
6:
    nop
    bc1fl 7f
     neg.d $f2, $f0
    b 7f
     mov.d $f2, $f0
    neg.d $f2, $f0
7:
    mov.d $f0, $f2
    jr $ra
     nop

# @library 800AD974 func_800AD974
.section .text.func_800AD974, "ax", @progbits
.globl func_800AD974
func_800AD974:
    addiu $sp, $sp, -0x18
    li $v0, 0x1
    sw $ra, 0x14($sp)
    beq $a1, $v0, 5f
     move $a3, $a0
    li $at, 0x3
    beq $a1, $at, 1f
     li $at, 0x4
    beq $a1, $at, 3f
     li $at, 0x9
    beql $a1, $at, 4f
     lw $a0, 0x0($a3)
    b 6f
     lw $a0, 0x0($a3)
1:
    lw $v0, 0x40($a3)
    beql $v0, $zero, 2f
     sw $a2, 0x3C($a3)
    b 2f
     sw $a2, 0x0($v0)
    sw $a2, 0x3C($a3)
2:
    b 7f
     sw $a2, 0x40($a3)
3:
    lw $a0, 0x0($a3)
    sw $v0, 0x38($a3)
    sw $zero, 0x48($a3)
    beq $a0, $zero, 7f
     sh $v0, 0x1A($a3)
    lw $t9, 0x8($a0)
    li $a1, 0x4
    jalr $t9
     nop
    b 8f
     lw $ra, 0x14($sp)
    lw $a0, 0x0($a3)
4:
    sw $v0, 0x48($a3)
    beql $a0, $zero, 8f
     lw $ra, 0x14($sp)
    lw $t9, 0x8($a0)
    li $a1, 0x9
    jalr $t9
     nop
    b 8f
     lw $ra, 0x14($sp)
5:
    b 7f
     sw $a2, 0x0($a3)
    lw $a0, 0x0($a3)
6:
    beql $a0, $zero, 8f
     lw $ra, 0x14($sp)
    lw $t9, 0x8($a0)
    jalr $t9
     nop
7:
    lw $ra, 0x14($sp)
8:
    addiu $sp, $sp, 0x18
    move $v0, $zero
    jr $ra
     nop

# @library 800ADA54 func_800ADA54
.section .text.func_800ADA54, "ax", @progbits
.globl func_800ADA54
func_800ADA54:
    addiu $sp, $sp, -0xE8
    bne $a0, $zero, 2f
     sw $ra, 0x14($sp)
    c.le.d $f16, $f14
    ori $t6, $zero, 0xFFFF
    move $v0, $zero
    bc1f 1f
     nop
    sh $t6, 0x0($s1)
    b 8f
     li $v0, 0x7FFF
1:
    b 8f
     sh $zero, 0x0($s1)
2:
    lui $at, 0x3FF0                      # 1.0, a double
    mtc1 $at, $f23
    mtc1 $zero, $f22
    mtc1 $zero, $f5
    mtc1 $zero, $f4
    c.lt.d $f14, $f22
    addiu $s2, $sp, 0x68
    lui $t7, %hi(D_800E0440)
    addiu $t7, $t7, %lo(D_800E0440)
    bc1f 3f
     move $t6, $s2
    mov.d $f14, $f22
3:
    c.le.d $f16, $f4
    lui $at, 0x3FF0                      # 1.0, a double
    addiu $t9, $t7, 0x3C
    bc1f 4f
     nop
    mtc1 $at, $f17
    mtc1 $zero, $f16
    nop
4:
    lw $at, 0x0($t7)
    addiu $t7, $t7, 0xC
    addiu $t6, $t6, 0xC
    sw $at, -0xC($t6)
    lw $at, -0x8($t7)
    sw $at, -0x8($t6)
    lw $at, -0x4($t7)
    bne $t7, $t9, 4b
     sw $at, -0x4($t6)
    mtc1 $a0, $f8
    lui $t8, 0x4000                      # 2f
    mtc1 $t8, $f6
    cvt.d.w $f10, $f8
    lw $at, 0x0($t7)
    addiu $a2, $sp, 0xB0
    cvt.d.w $f20, $f6
    sw $at, 0x0($t6)
    div.d $f4, $f22, $f10
    div.d $f12, $f14, $f16
    mul.d $f2, $f4, $f20
    trunc.w.d $f6, $f2
    mfc1 $s0, $f6
    jal func_800AD888
     nop
    li $t7, 0x10
    mtc1 $t7, $f8
    lw $t6, 0xB0($sp)
    lui $at, %hi(D_800E1E10)
    cvt.d.w $f10, $f8
    mtc1 $t6, $f8
    mul.d $f2, $f0, $f10
    cvt.d.w $f10, $f8
    ldc1 $f8, %lo(D_800E1E10)($at)
    lui $at, 0x3FF0                      # 0x3FF00000
    trunc.w.d $f4, $f2
    mov.d $f2, $f22
    mfc1 $t8, $f4
    nop
    sll $t9, $t8, 3
    addu $t7, $s2, $t9
    ldc1 $f6, -0x40($t7)
    add.d $f4, $f6, $f10
    mtc1 $zero, $f6
    mtc1 $at, $f7
    mul.d $f12, $f4, $f8
    nop
    mul.d $f14, $f6, $f20
    div.d $f12, $f12, $f14
    beq $s0, $zero, 7f
     add.d $f0, $f22, $f12
5:
    andi $t8, $s0, 0x1
    beq $t8, $zero, 6f
     sra $t9, $s0, 1
    mul.d $f2, $f2, $f0
    nop
6:
    mul.d $f0, $f0, $f0
    bne $t9, $zero, 5b
     move $s0, $t9
7:
    mul.d $f0, $f2, $f2
    lui $at, %hi(D_800E1E18)
    mul.d $f12, $f0, $f0
    nop
    mul.d $f2, $f12, $f12
    trunc.w.d $f10, $f2
    mfc1 $v1, $f10
    nop
    sll $t6, $v1, 16
    sra $v0, $t6, 16
    mtc1 $v0, $f4
    nop
    cvt.s.w $f8, $f4
    ldc1 $f4, %lo(D_800E1E18)($at)
    cvt.d.s $f6, $f8
    sub.d $f10, $f2, $f6
    mul.d $f8, $f10, $f4
    trunc.w.d $f6, $f8
    mfc1 $t7, $f6
    nop
    sh $t7, 0x0($s1)
8:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0xE8
    jr $ra
     nop

# @library 800ADC24 func_800ADC24
.section .text.func_800ADC24, "ax", @progbits
.globl func_800ADC24
func_800ADC24:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    lw $t6, 0x48($s3)
    li $at, 0x1
    lw $a0, 0x0($s3)
    bne $t6, $at, 1f
     nop
    bnel $s5, $zero, 2f
     sw $t0, 0x10($sp)
1:
    b 5f
     move $v0, $t0
    sw $t0, 0x10($sp)
2:
    lw $t9, 0x4($a0)
    move $a1, $s6
    move $a2, $s5
    jalr $t9
     nop
    lh $t7, 0x0($s6)
    lui $at, 0x800                       # 0x08000000
    sll $s7, $s5, 1
    andi $t8, $t7, 0xFFFF
    or $t6, $t8, $at
    sw $t6, 0x0($v0)
    lh $t9, 0x0($s0)
    lui $at, 0x808                       # 0x08080000
    addiu $s4, $v0, 0x10
    addiu $t8, $t9, 0x440
    sll $t6, $t8, 16
    andi $t9, $s7, 0xFFFF
    or $t7, $t6, $t9
    sw $t7, 0x4($v0)
    lh $t8, 0x0($s0)
    addiu $t6, $t8, 0x580
    andi $t9, $t6, 0xFFFF
    or $t7, $t9, $at
    sw $t7, 0x8($v0)
    lh $v1, 0x0($s0)
    move $s0, $s4
    addiu $t8, $v1, 0x800
    andi $t6, $t8, 0xFFFF
    addiu $t7, $v1, 0x6C0
    sll $t8, $t7, 16
    or $t9, $t6, $t8
    sw $t9, 0xC($v0)
    lw $t7, 0x38($s3)
    lui $t9, %hi(D_800E0340)
    beql $t7, $zero, 3f
     lui $t7, 0x308                       # 0x03080000
    lh $t6, 0x18($s3)
    sw $zero, 0x38($s3)
    lh $t7, 0x1A($s3)
    sll $t8, $t6, 1
    addu $t9, $t9, $t8
    lh $t9, %lo(D_800E0340)($t9)
    lw $a0, 0x34($s3)
    addiu $s1, $s3, 0x24
    multu $t9, $t7
    lh $t9, 0x1C($s3)
    mtc1 $t9, $f4
    nop
    cvt.d.w $f16, $f4
    mflo $t6
    sra $t8, $t6, 15
    sh $t8, 0x28($s3)
    lh $t7, 0x28($s3)
    mtc1 $t7, $f6
    jal func_800ADA54
     cvt.d.w $f14, $f6
    lh $t6, 0x18($s3)
    lui $t7, %hi(D_800E043E)
    sh $v0, 0x26($s3)
    sll $t8, $t6, 1
    subu $t9, $zero, $t8
    addu $t7, $t7, $t9
    lh $t7, %lo(D_800E043E)($t7)
    lh $t6, 0x1A($s3)
    lw $a0, 0x34($s3)
    addiu $s1, $s3, 0x2A
    multu $t7, $t6
    lh $t7, 0x1E($s3)
    mtc1 $t7, $f8
    nop
    cvt.d.w $f16, $f8
    mflo $t8
    sra $t9, $t8, 15
    sh $t9, 0x2E($s3)
    lh $t6, 0x2E($s3)
    mtc1 $t6, $f10
    jal func_800ADA54
     cvt.d.w $f14, $f10
    lh $t8, 0x1C($s3)
    sh $v0, 0x2C($s3)
    move $v1, $s4
    lui $at, 0x906                       # 0x09060000
    andi $t9, $t8, 0xFFFF
    or $t7, $t9, $at
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v1)
    lh $t6, 0x1E($s3)
    addiu $s4, $s4, 0x8
    move $a0, $s4
    lui $at, 0x904                       # 0x09040000
    andi $t8, $t6, 0xFFFF
    or $t9, $t8, $at
    sw $t9, 0x0($a0)
    sw $zero, 0x4($a0)
    lh $t7, 0x28($s3)
    addiu $s4, $s4, 0x8
    lui $at, 0x902                       # 0x09020000
    andi $t6, $t7, 0xFFFF
    or $t8, $t6, $at
    move $a1, $s4
    sw $t8, 0x0($a1)
    lh $t7, 0x26($s3)
    lhu $t9, 0x24($s3)
    addiu $s4, $s4, 0x8
    sll $t6, $t7, 16
    or $t7, $t6, $t9
    sw $t7, 0x4($a1)
    lh $t8, 0x2E($s3)
    lui $at, 0x900                       # 0x09000000
    move $a2, $s4
    andi $t6, $t8, 0xFFFF
    or $t9, $t6, $at
    sw $t9, 0x0($a2)
    lh $t8, 0x2C($s3)
    lhu $t7, 0x2A($s3)
    addiu $s4, $s4, 0x8
    sll $t6, $t8, 16
    or $t8, $t6, $t7
    sw $t8, 0x4($a2)
    lh $t9, 0x20($s3)
    lui $at, 0x908                       # 0x09080000
    move $v0, $s4
    andi $t6, $t9, 0xFFFF
    or $t7, $t6, $at
    sw $t7, 0x0($v0)
    lh $t8, 0x22($s3)
    addiu $s4, $s4, 0x8
    move $s0, $s4
    andi $t9, $t8, 0xFFFF
    sw $t9, 0x4($v0)
    lui $t6, 0x309                       # 0x03090000
    sw $t6, 0x0($s0)
    lw $a0, 0x14($s3)
    jal osVirtualToPhysical
     addiu $s4, $s4, 0x8
    b 4f
     sw $v0, 0x4($s0)
    lui $t7, 0x308                       # 0x03080000
3:
    sw $t7, 0x0($s0)
    lw $a0, 0x14($s3)
    jal osVirtualToPhysical
     addiu $s4, $s4, 0x8
    sw $v0, 0x4($s0)
4:
    lh $t8, 0x0($s6)
    move $v0, $s4
    addu $t9, $t8, $s7
    sh $t9, 0x0($s6)
    lw $t6, 0x30($s3)
    addu $t7, $t6, $s5
    sw $t7, 0x30($s3)
5:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @library 800ADEBC func_800ADEBC
.section .text.func_800ADEBC, "ax", @progbits
.globl func_800ADEBC
func_800ADEBC:
    sw $a1, 0x8($sp)
    sll $t6, $a1, 16
    sw $a2, 0xC($sp)
    andi $t8, $a2, 0xFFFF
    sra $t9, $a0, 3
    move $a2, $t8
    sra $a1, $t6, 16
    bne $t9, $zero, 1f
     move $a0, $t9
    jr $ra
     mov.s $f0, $f12
1:
    sll $t6, $a1, 16
    mtc1 $t6, $f4
    mtc1 $a2, $f8
    move $v0, $zero
    cvt.s.w $f6, $f4
    bgez $a2, 2f
     cvt.s.w $f10, $f8
    lui $at, 0x4F80                      # 4.2949673e+09f
    mtc1 $at, $f4
    nop
    add.s $f10, $f10, $f4
2:
    lui $at, 0x4780                      # 65536f
    add.s $f8, $f6, $f10
    mtc1 $at, $f4
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f2
    li $v1, 0x20
    div.s $f0, $f8, $f4
    andi $t7, $a0, 0x1
3:
    beq $t7, $zero, 4f
     sra $t8, $a0, 1
    mul.s $f2, $f2, $f0
    nop
4:
    beq $t8, $zero, 5f
     move $a0, $t8
    addiu $v0, $v0, 0x1
    mul.s $f0, $f0, $f0
    bnel $v0, $v1, 3b
     andi $t7, $a0, 0x1
5:
    mul.s $f0, $f12, $f2
    nop
    jr $ra
     nop

# @library 800ADF6C func_800ADF6C
# @table 800E1E20 func_800ADF6C_table
.section .text.func_800ADF6C, "ax", @progbits
.globl func_800ADF6C
func_800ADF6C:
    addiu $sp, $sp, -0xA8
    lw $t6, 0xB8($sp)
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    sdc1 $f22, 0x28($sp)
    sdc1 $f20, 0x20($sp)
    sw $a1, 0xAC($sp)
    sw $a2, 0xB0($sp)
    sw $a3, 0xB4($sp)
    sw $a0, 0xA0($sp)
    sw $a3, 0x94($sp)
    sh $zero, 0x8E($sp)
    sh $zero, 0x9E($sp)
    sw $t6, 0xA4($sp)
    lw $t8, 0x3C($a0)
    move $fp, $a0
    li $s1, 0x1
    beql $t8, $zero, 23f
     move $s3, $fp
    lw $v1, 0x3C($fp)
1:
    lw $v0, 0x94($sp)
    lw $t8, 0xB0($sp)
    lw $t9, 0x4($v1)
    subu $t7, $t9, $v0
    slt $at, $t8, $t7
    sw $t7, 0x60($sp)
    bne $at, $zero, 22f
     sw $t9, 0x94($sp)
    lhu $t9, 0x8($v1)
    sltiu $at, $t9, 0x11
    beq $at, $zero, 18f
     sll $t9, $t9, 2
    lui $at, %hi(func_800ADF6C_table)
    addu $at, $at, $t9
    lw $t9, %lo(func_800ADF6C_table)($at)
    jr $t9
     nop
2:
    lh $t6, 0xA($v1)
    move $s0, $v1
    beql $t6, $zero, 3f
     lw $t9, 0x8($fp)
    lw $t9, 0x8($fp)
    move $a0, $fp
    li $a1, 0x8
    jalr $t9
     move $a2, $zero
    lw $t9, 0x8($fp)
3:
    move $a0, $fp
    li $a1, 0x5
    jalr $t9
     lw $a2, 0x18($s0)
    lw $t9, 0x8($fp)
    move $a0, $fp
    li $a1, 0x9
    jalr $t9
     move $a2, $zero
    sw $s1, 0x38($fp)
    sw $zero, 0x30($fp)
    lw $t8, 0x14($s0)
    sw $t8, 0x34($fp)
    lh $v1, 0x10($s0)
    multu $v1, $v1
    mflo $a0
    sra $t7, $a0, 15
    sh $t7, 0x1A($fp)
    lbu $t6, 0x12($s0)
    lui $t7, %hi(D_800E0340)
    sh $t6, 0x18($fp)
    lbu $t9, 0x13($s0)
    sll $t8, $t9, 1
    addu $t7, $t7, $t8
    lh $t7, %lo(D_800E0340)($t7)
    sh $t7, 0x20($fp)
    lbu $t6, 0x13($s0)
    lui $t7, %hi(D_800E043E)
    sll $t9, $t6, 1
    subu $t8, $zero, $t9
    addu $t7, $t7, $t8
    lh $t7, %lo(D_800E043E)($t7)
    sh $t7, 0x22($fp)
    lw $t6, 0x14($s0)
    beql $t6, $zero, 4f
     lh $v0, 0x18($fp)
    sh $s1, 0x1C($fp)
    b 5f
     sh $s1, 0x1E($fp)
    lh $v0, 0x18($fp)
4:
    lui $t8, %hi(D_800E0340)
    lh $v1, 0x1A($fp)
    sll $t9, $v0, 1
    addu $t8, $t8, $t9
    lh $t8, %lo(D_800E0340)($t8)
    subu $t9, $zero, $t9
    multu $t8, $v1
    lui $t8, %hi(D_800E043E)
    addu $t8, $t8, $t9
    mflo $t7
    sra $t6, $t7, 15
    sh $t6, 0x1C($fp)
    lh $t8, %lo(D_800E043E)($t8)
    multu $t8, $v1
    mflo $t7
    sra $t6, $t7, 15
    sh $t6, 0x1E($fp)
5:
    lw $t9, 0x0($fp)
    beql $t9, $zero, 20f
     lw $t8, 0x60($sp)
    lwc1 $f4, 0xC($s0)
    li $a1, 0x7
    swc1 $f4, 0x74($sp)
    lw $a0, 0x0($fp)
    lw $a2, 0x74($sp)
    lw $t9, 0x8($a0)
    jalr $t9
     nop
    b 20f
     lw $t8, 0x60($sp)
6:
    move $s3, $fp
    addiu $s6, $sp, 0x9E
    addiu $s0, $sp, 0x8E
    lw $s5, 0x60($sp)
    lw $a3, 0xB4($sp)
    jal func_800ADC24
     lw $t0, 0xA4($sp)
    sw $v0, 0xA4($sp)
    lw $a0, 0x34($fp)
    lw $a3, 0x30($fp)
    li $s1, 0x1
    slt $at, $a3, $a0
    bnel $at, $zero, 7f
     lh $t6, 0x1C($fp)
    lh $v0, 0x18($fp)
    lui $t7, %hi(D_800E0340)
    lh $v1, 0x1A($fp)
    sll $t8, $v0, 1
    addu $t7, $t7, $t8
    lh $t7, %lo(D_800E0340)($t7)
    subu $t8, $zero, $t8
    multu $t7, $v1
    lui $t7, %hi(D_800E043E)
    addu $t7, $t7, $t8
    mflo $t6
    sra $t9, $t6, 15
    sh $t9, 0x28($fp)
    lh $t7, %lo(D_800E043E)($t7)
    lh $t8, 0x28($fp)
    sw $a0, 0x30($fp)
    multu $t7, $v1
    sh $t8, 0x1C($fp)
    mflo $t6
    sra $t9, $t6, 15
    sh $t9, 0x2E($fp)
    lh $t7, 0x2E($fp)
    b 8f
     sh $t7, 0x1E($fp)
    lh $t6, 0x1C($fp)
7:
    move $a0, $a3
    lh $a1, 0x26($fp)
    mtc1 $t6, $f6
    lhu $a2, 0x24($fp)
    jal func_800ADEBC
     cvt.s.w $f12, $f6
    trunc.w.s $f8, $f0
    lh $t7, 0x1E($fp)
    lw $a0, 0x30($fp)
    lh $a1, 0x2C($fp)
    mfc1 $t8, $f8
    mtc1 $t7, $f10
    lhu $a2, 0x2A($fp)
    sh $t8, 0x1C($fp)
    jal func_800ADEBC
     cvt.s.w $f12, $f10
    trunc.w.s $f4, $f0
    mfc1 $t9, $f4
    nop
    sh $t9, 0x1E($fp)
8:
    lh $t8, 0x1C($fp)
    bnel $t8, $zero, 9f
     lh $t7, 0x1E($fp)
    sh $s1, 0x1C($fp)
    lh $t7, 0x1E($fp)
9:
    bnel $t7, $zero, 10f
     lw $v1, 0x3C($fp)
    sh $s1, 0x1E($fp)
    lw $v1, 0x3C($fp)
10:
    li $at, 0xC
    lh $a0, 0x8($v1)
    bnel $a0, $at, 11f
     li $at, 0xB
    lw $t6, 0xC($v1)
    sh $t6, 0x18($fp)
    lh $a0, 0x8($v1)
    li $at, 0xB
11:
    bnel $a0, $at, 12f
     li $at, 0x10
    sw $zero, 0x30($fp)
    lw $v0, 0xC($v1)
    multu $v0, $v0
    mflo $v0
    sra $t9, $v0, 15
    sh $t9, 0x1A($fp)
    lw $t8, 0x10($v1)
    sw $t8, 0x34($fp)
    lh $a0, 0x8($v1)
    li $at, 0x10
12:
    bne $a0, $at, 13f
     nop
    lw $t7, 0xC($v1)
    lui $t9, %hi(D_800E0340)
    sll $t6, $t7, 1
    addu $t9, $t9, $t6
    lh $t9, %lo(D_800E0340)($t9)
    sh $t9, 0x20($fp)
    lw $t8, 0xC($v1)
    lui $t9, %hi(D_800E043E)
    sll $t7, $t8, 1
    subu $t6, $zero, $t7
    addu $t9, $t9, $t6
    lh $t9, %lo(D_800E043E)($t9)
    sh $t9, 0x22($fp)
13:
    b 19f
     sw $s1, 0x38($fp)
14:
    lh $t8, 0xA($v1)
    move $s0, $v1
    beql $t8, $zero, 15f
     lw $t9, 0x8($fp)
    lw $t9, 0x8($fp)
    move $a0, $fp
    li $a1, 0x8
    jalr $t9
     move $a2, $zero
    lw $t9, 0x8($fp)
15:
    move $a0, $fp
    li $a1, 0x5
    jalr $t9
     lw $a2, 0xC($s0)
    lw $t9, 0x8($fp)
    move $a0, $fp
    li $a1, 0x9
    jalr $t9
     move $a2, $zero
    b 20f
     lw $t8, 0x60($sp)
16:
    move $s3, $fp
    addiu $s6, $sp, 0x9E
    addiu $s0, $sp, 0x8E
    lw $s5, 0x60($sp)
    lw $a3, 0xB4($sp)
    jal func_800ADC24
     lw $t0, 0xA4($sp)
    sw $v0, 0xA4($sp)
    lw $t9, 0x8($fp)
    li $s1, 0x1
    move $a0, $fp
    li $a1, 0x4
    jalr $t9
     move $a2, $zero
    b 20f
     lw $t8, 0x60($sp)
17:
    lw $t7, 0xC($v1)
    lui $a0, %hi(D_800E0060)
    lw $a0, %lo(D_800E0060)($a0)
    sw $zero, 0xD8($t7)
    jal func_800A5AF0
     lw $a1, 0xC($v1)
    b 20f
     lw $t8, 0x60($sp)
18:
    move $s3, $fp
    addiu $s6, $sp, 0x9E
    addiu $s0, $sp, 0x8E
    lw $s5, 0x60($sp)
    lw $a3, 0xB4($sp)
    jal func_800ADC24
     lw $t0, 0xA4($sp)
    sw $v0, 0xA4($sp)
    lw $t9, 0x8($fp)
    lw $v1, 0x3C($fp)
    li $s1, 0x1
    move $a0, $fp
    lh $a1, 0x8($v1)
    jalr $t9
     lw $a2, 0xC($v1)
19:
    lw $t8, 0x60($sp)
20:
    lh $t6, 0x8E($sp)
    sll $t7, $t8, 1
    addu $t9, $t6, $t7
    lw $t6, 0xB0($sp)
    sh $t9, 0x8E($sp)
    subu $t7, $t6, $t8
    sw $t7, 0xB0($sp)
    lw $a0, 0x3C($fp)
    lw $t9, 0x0($a0)
    bne $t9, $zero, 21f
     sw $t9, 0x3C($fp)
    sw $zero, 0x40($fp)
21:
    jal func_800A5B88
     nop
    lw $t8, 0xA0($sp)
    lw $t7, 0x3C($t8)
    bnel $t7, $zero, 1b
     lw $v1, 0x3C($fp)
22:
    move $s3, $fp
23:
    addiu $s6, $sp, 0x9E
    addiu $s0, $sp, 0x8E
    lw $s5, 0xB0($sp)
    lw $a3, 0xB4($sp)
    jal func_800ADC24
     lw $t0, 0xA4($sp)
    sw $v0, 0xA4($sp)
    lw $t9, 0x30($fp)
    lw $a0, 0x34($fp)
    slt $at, $a0, $t9
    beql $at, $zero, 24f
     lw $ra, 0x54($sp)
    sw $a0, 0x30($fp)
    lw $ra, 0x54($sp)
24:
    lw $v0, 0xA4($sp)
    ldc1 $f20, 0x20($sp)
    ldc1 $f22, 0x28($sp)
    lw $s0, 0x30($sp)
    lw $s1, 0x34($sp)
    lw $s2, 0x38($sp)
    lw $s3, 0x3C($sp)
    lw $s4, 0x40($sp)
    lw $s5, 0x44($sp)
    lw $s6, 0x48($sp)
    lw $s7, 0x4C($sp)
    lw $fp, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0xA8
.section .rodata.func_800ADF6C_table, "a", @progbits
func_800ADF6C_table:
    .word 17b
    .word 18b
    .word 18b
    .word 18b
    .word 18b
    .word 18b
    .word 18b
    .word 18b
    .word 18b
    .word 18b
    .word 18b
    .word 6b
    .word 6b
    .word 2b
    .word 14b
    .word 16b
    .word 6b

# @library 800AE4C0 func_800AE4C0
.section .text.func_800AE4C0, "ax", @progbits
.globl func_800AE4C0
func_800AE4C0:
    li $at, 0x2
    bne $a1, $at, 1f
     lw $v0, 0x1C($a0)
    lw $t6, 0x14($a0)
    sll $t7, $t6, 2
    addu $t8, $v0, $t7
    sw $a2, 0x0($t8)
    lw $t9, 0x14($a0)
    addiu $t0, $t9, 0x1
    sw $t0, 0x14($a0)
1:
    jr $ra
     move $v0, $zero

# @library 800AE4F0 func_800AE4F0
.section .text.func_800AE4F0, "ax", @progbits
.globl func_800AE4F0
func_800AE4F0:
    addiu $sp, $sp, -0x40
    lw $t0, 0x50($sp)
    sw $ra, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lw $v1, 0x1C($a0)
    lui $t6, 0x200                       # 0x020006C0
    sll $v0, $a2, 1
    lui $t7, 0x200                       # 0x02000800
    ori $t6, $t6, 0x6C0
    ori $t7, $t7, 0x800
    sw $t6, 0x0($t0)
    sw $v0, 0x4($t0)
    sw $t7, 0x8($t0)
    sw $v0, 0xC($t0)
    lw $t8, 0x14($a0)
    move $s4, $a2
    move $s5, $a1
    move $s6, $a3
    move $s3, $a0
    move $s0, $zero
    blez $t8, 2f
     addiu $s2, $t0, 0x10
    move $s1, $v1
1:
    lw $a0, 0x0($s1)
    sw $s2, 0x10($sp)
    move $a1, $s5
    lw $t9, 0x4($a0)
    move $a2, $s4
    move $a3, $s6
    jalr $t9
     nop
    lw $t1, 0x14($s3)
    addiu $s0, $s0, 0x1
    addiu $s1, $s1, 0x4
    slt $at, $s0, $t1
    bne $at, $zero, 1b
     move $s2, $v0
2:
    lw $ra, 0x3C($sp)
    move $v0, $s2
    lw $s2, 0x28($sp)
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    lw $s5, 0x34($sp)
    lw $s6, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @library 800AE5D0 func_800AE5D0
.section .text.func_800AE5D0, "ax", @progbits
.globl func_800AE5D0
func_800AE5D0:
    li $at, 0x1
    beq $a1, $at, 1f
     move $v0, $zero
    li $at, 0x6
    beql $a1, $at, 2f
     sw $a2, 0x14($a0)
    jr $ra
     move $v0, $zero
1:
    jr $ra
     sw $a2, 0x0($a0)
    sw $a2, 0x14($a0)
2:
    jr $ra
     move $v0, $zero

# @library 800AE604 func_800AE604
.section .text.func_800AE604, "ax", @progbits
.globl func_800AE604
func_800AE604:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $a0, 0x20($sp)
    lw $a0, 0x0($a0)
    lw $t7, 0x30($sp)
    sw $a2, 0x28($sp)
    sw $t7, 0x10($sp)
    lw $t9, 0x4($a0)
    jalr $t9
     nop
    lw $a2, 0x28($sp)
    lui $v1, 0x800                       # 0x08000000
    lui $t2, 0x440                       # 0x04400580
    sll $t8, $a2, 1
    sll $t3, $a2, 2
    andi $t0, $t8, 0xFFFF
    ori $t2, $t2, 0x580
    lui $t1, 0xD00                       # 0x0D000000
    andi $t4, $t3, 0xFFFF
    lui $t5, 0x600                       # 0x06000000
    sw $t0, 0x4($v0)
    sw $v1, 0x0($v0)
    sw $t1, 0x8($v0)
    sw $t2, 0xC($v0)
    sw $t4, 0x14($v0)
    sw $v1, 0x10($v0)
    sw $t5, 0x18($v0)
    lw $t6, 0x20($sp)
    addiu $v0, $v0, 0x20
    lw $t7, 0x14($t6)
    sw $t7, -0x4($v0)
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @library 800AE6C0 func_800AE6C0
.section .text.func_800AE6C0, "ax", @progbits
.globl func_800AE6C0
func_800AE6C0:
    lui $t6, %hi(D_8015F264)
    lw $t6, %lo(D_8015F264)($t6)
    addiu $sp, $sp, -0x40
    sw $ra, 0x1C($sp)
    addiu $t7, $t6, 0x14
    sw $zero, 0x3C($sp)
    sw $t7, 0x30($sp)
    lhu $t8, 0x1A($t6)
    lui $t2, %hi(PI_STATUS_REG)
    sll $t9, $t8, 3
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t0, $t7, $t9
    addiu $t1, $t0, 0x18
    sw $t1, 0x2C($sp)
    lw $t3, %lo(PI_STATUS_REG)($t2)
    sw $t3, 0x38($sp)
    lw $t4, 0x38($sp)
    andi $t5, $t4, 0x1
    beq $t5, $zero, 1f
     nop
    lui $t6, %hi(D_800DF2E0)
    lw $t6, %lo(D_800DF2E0)($t6)
    li $at, -0x801
    li $t7, 0x1D
    and $t8, $t6, $at
    lui $at, %hi(D_800DF2E0)
    sw $t8, %lo(D_800DF2E0)($at)
    jal func_800AEE4C
     sw $t7, 0x18($t0)
    b 33f
     li $v0, 0x1
1:
    lui $t9, %hi(PI_STATUS_REG)
    lw $t1, %lo(PI_STATUS_REG)($t9)
    sw $t1, 0x38($sp)
    lw $t2, 0x38($sp)
    andi $t3, $t2, 0x3
    beq $t3, $zero, 3f
     nop
2:
    lui $t4, %hi(PI_STATUS_REG)
    lw $t5, %lo(PI_STATUS_REG)($t4)
    sw $t5, 0x38($sp)
    lw $t6, 0x38($sp)
    andi $t8, $t6, 0x3
    bne $t8, $zero, 2b
     nop
3:
    lui $t7, %hi(ASIC_STATUS_REG)
    lw $t0, %lo(ASIC_STATUS_REG)($t7)
    lui $at, 0x200                       # 0x02000000
    sw $t0, 0x3C($sp)
    lw $t9, 0x3C($sp)
    and $t1, $t9, $at
    beq $t1, $zero, 6f
     nop
    lui $t2, %hi(PI_STATUS_REG)
    lw $t3, %lo(PI_STATUS_REG)($t2)
    sw $t3, 0x38($sp)
    lw $t4, 0x38($sp)
    andi $t5, $t4, 0x3
    beq $t5, $zero, 5f
     nop
4:
    lui $t6, %hi(PI_STATUS_REG)
    lw $t8, %lo(PI_STATUS_REG)($t6)
    sw $t8, 0x38($sp)
    lw $t7, 0x38($sp)
    andi $t0, $t7, 0x3
    bne $t0, $zero, 4b
     nop
5:
    lw $t9, 0x30($sp)
    lui $at, 0x100                       # 0x01000000
    lui $t3, %hi(ASIC_BM_STATUS_REG)
    lw $t1, 0x10($t9)
    move $v0, $zero
    or $t2, $t1, $at
    sw $t2, %lo(ASIC_BM_STATUS_REG)($t3)
    lw $t4, 0x2C($sp)
    b 33f
     sw $zero, 0x0($t4)
6:
    lw $t5, 0x30($sp)
    li $at, 0x2
    lw $t6, 0x0($t5)
    bne $t6, $at, 7f
     nop
    b 33f
     li $v0, 0x1
7:
    lw $t8, 0x3C($sp)
    lui $at, 0x800                       # 0x08000000
    and $t7, $t8, $at
    beq $t7, $zero, 10f
     nop
    lui $t0, %hi(PI_STATUS_REG)
    lw $t9, %lo(PI_STATUS_REG)($t0)
    sw $t9, 0x38($sp)
    lw $t1, 0x38($sp)
    andi $t2, $t1, 0x3
    beq $t2, $zero, 9f
     nop
8:
    lui $t3, %hi(PI_STATUS_REG)
    lw $t4, %lo(PI_STATUS_REG)($t3)
    sw $t4, 0x38($sp)
    lw $t5, 0x38($sp)
    andi $t6, $t5, 0x3
    bne $t6, $zero, 8b
     nop
9:
    lui $t8, %hi(ASIC_STATUS_REG)
    lw $t7, %lo(ASIC_STATUS_REG)($t8)
    lw $t9, 0x2C($sp)
    li $t0, 0x16
    sw $t7, 0x3C($sp)
    jal func_800AEE4C
     sw $t0, 0x0($t9)
    li $t1, 0x2
    lui $t2, %hi(PI_STATUS_REG)
    sw $t1, %lo(PI_STATUS_REG)($t2)
    lui $t3, %hi(D_800DF2E0)
    lw $t3, %lo(D_800DF2E0)($t3)
    lui $at, 0x10                        # 0x00100401
    ori $at, $at, 0x401
    or $t4, $t3, $at
    lui $at, %hi(D_800DF2E0)
    sw $t4, %lo(D_800DF2E0)($at)
    b 33f
     li $v0, 0x1
10:
    lw $t5, 0x30($sp)
    li $at, 0x1
    lw $t6, 0x0($t5)
    bne $t6, $at, 13f
     nop
    lw $t8, 0x3C($sp)
    lui $at, 0x4000                      # 0x40000000
    and $t7, $t8, $at
    bne $t7, $zero, 12f
     nop
    lhu $t1, 0x4($t5)
    lw $t0, 0x8($t5)
    sll $t2, $t1, 2
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    addu $t2, $t2, $t1
    addiu $t9, $t0, 0x1
    beq $t9, $t2, 11f
     nop
    lw $t4, 0x2C($sp)
    li $t3, 0x18
    jal func_800AED64
     sw $t3, 0x0($t4)
    b 33f
     li $v0, 0x1
11:
    li $t6, 0x2
    lui $t8, %hi(PI_STATUS_REG)
    sw $t6, %lo(PI_STATUS_REG)($t8)
    lui $t7, %hi(D_800DF2E0)
    lw $t7, %lo(D_800DF2E0)($t7)
    lui $at, 0x10                        # 0x00100401
    ori $at, $at, 0x401
    or $t0, $t7, $at
    lw $t5, 0x2C($sp)
    lui $at, %hi(D_800DF2E0)
    sw $t0, %lo(D_800DF2E0)($at)
    jal func_800AEE4C
     sw $zero, 0x0($t5)
    b 33f
     li $v0, 0x1
12:
    lw $t1, 0x2C($sp)
    lui $a0, %hi(D_8015F264)
    lui $a2, 0x500                       # 0x05000400
    lw $t9, 0x4($t1)
    lw $t2, 0xC($t1)
    ori $a2, $a2, 0x400
    li $a1, 0x1
    addu $t3, $t9, $t2
    sw $t3, 0x4($t1)
    lw $t4, 0x30($sp)
    lw $t6, 0x8($t4)
    addiu $t8, $t6, 0x1
    sw $t8, 0x8($t4)
    lw $t7, 0x2C($sp)
    lw $a0, %lo(D_8015F264)($a0)
    lw $t0, 0xC($t7)
    lw $a3, 0x4($t7)
    jal osEPiRawStartDma
     sw $t0, 0x10($sp)
    b 33f
     li $v0, 0x1
13:
    lw $t5, 0x30($sp)
    lw $t9, 0x0($t5)
    bne $t9, $zero, 32f
     nop
    lhu $t2, 0x4($t5)
    li $at, 0x3
    bne $t2, $at, 15f
     nop
    lw $t1, 0x2C($sp)
    lw $t3, 0x8($t5)
    lw $t6, 0x10($t1)
    addiu $t8, $t6, 0x11
    slt $at, $t8, $t3
    beq $at, $zero, 14f
     nop
    jal func_800AED64
     sw $zero, 0x0($t1)
    b 33f
     li $v0, 0x1
14:
    lw $t4, 0x3C($sp)
    lui $at, 0x4000                      # 0x40000000
    and $t7, $t4, $at
    bne $t7, $zero, 16f
     nop
    lw $t9, 0x2C($sp)
    li $t0, 0x17
    jal func_800AED64
     sw $t0, 0x0($t9)
    b 33f
     li $v0, 0x1
15:
    lw $t2, 0x2C($sp)
    lw $t5, 0x4($t2)
    lw $t6, 0xC($t2)
    addu $t3, $t5, $t6
    sw $t3, 0x4($t2)
16:
    lui $t8, %hi(ASIC_BM_STATUS_REG)
    lw $t1, %lo(ASIC_BM_STATUS_REG)($t8)
    lui $at, 0x20                        # 0x00200000
    sw $t1, 0x34($sp)
    lw $t4, 0x34($sp)
    and $t7, $t4, $at
    beq $t7, $zero, 17f
     lui $at, 0x40                        # 0x00400000
    and $t0, $t4, $at
    bne $t0, $zero, 18f
     nop
17:
    lw $t9, 0x34($sp)
    lui $at, 0x200                       # 0x02000000
    and $t5, $t9, $at
    beq $t5, $zero, 22f
     nop
18:
    lw $t6, 0x2C($sp)
    lw $t3, 0x10($t6)
    sltiu $at, $t3, 0x4
    bne $at, $zero, 20f
     nop
    lw $t2, 0x30($sp)
    li $at, 0x3
    lhu $t8, 0x4($t2)
    bne $t8, $at, 19f
     nop
    lw $t1, 0x8($t2)
    slti $at, $t1, 0x53
    bne $at, $zero, 21f
     nop
19:
    lw $t4, 0x2C($sp)
    li $t7, 0x17
    jal func_800AED64
     sw $t7, 0x0($t4)
    b 33f
     li $v0, 0x1
20:
    lw $t0, 0x2C($sp)
    lw $t5, 0x30($sp)
    lw $t9, 0x10($t0)
    sw $t9, 0x28($sp)
    lw $t6, 0x8($t5)
    sll $t8, $t9, 2
    addu $t2, $t0, $t8
    addiu $t3, $t6, 0x1
    sw $t3, 0x14($t2)
21:
    lw $t1, 0x2C($sp)
    lw $t7, 0x10($t1)
    addiu $t4, $t7, 0x1
    sw $t4, 0x10($t1)
22:
    lw $t5, 0x3C($sp)
    lui $at, 0x1000                      # 0x10000000
    and $t6, $t5, $at
    beq $t6, $zero, 26f
     nop
    lw $t9, 0x30($sp)
    li $at, 0x57
    lw $t0, 0x8($t9)
    beq $t0, $at, 23f
     nop
    lw $t3, 0x2C($sp)
    li $t8, 0x18
    jal func_800AED64
     sw $t8, 0x0($t3)
23:
    lw $t2, 0x30($sp)
    li $at, 0x2
    lhu $t7, 0x4($t2)
    bne $t7, $at, 24f
     nop
    lhu $t4, 0x6($t2)
    bne $t4, $zero, 24f
     nop
    li $t1, 0x1
    sh $t1, 0x6($t2)
    lw $t6, 0x30($sp)
    li $t5, -0x1
    li $t7, 0x16
    sw $t5, 0x8($t6)
    lw $t9, 0x30($sp)
    lw $t0, 0x40($t9)
    lw $t8, 0x48($t9)
    subu $t3, $t0, $t8
    sw $t3, 0x40($t9)
    lw $t4, 0x2C($sp)
    b 25f
     sw $t7, 0x0($t4)
24:
    li $t1, 0x2
    lui $t2, %hi(PI_STATUS_REG)
    sw $t1, %lo(PI_STATUS_REG)($t2)
    lui $t5, %hi(D_800DF2E0)
    lw $t5, %lo(D_800DF2E0)($t5)
    lui $at, 0x10                        # 0x00100401
    ori $at, $at, 0x401
    lw $t8, 0x30($sp)
    or $t6, $t5, $at
    lui $at, %hi(D_800DF2E0)
    sw $t6, %lo(D_800DF2E0)($at)
    li $t0, 0x2
    sw $t0, 0x0($t8)
    lw $t3, 0x2C($sp)
    sw $zero, 0x0($t3)
25:
    lw $t9, 0x2C($sp)
    lui $a0, %hi(D_8015F264)
    lw $a0, %lo(D_8015F264)($a0)
    lw $t7, 0xC($t9)
    lw $a3, 0x8($t9)
    move $a1, $zero
    sll $t4, $t7, 2
    sw $t4, 0x10($sp)
    jal osEPiRawStartDma
     lui $a2, 0x500                       # 0x05000000
    b 33f
     li $v0, 0x1
26:
    lw $t1, 0x30($sp)
    li $at, -0x1
    lw $t2, 0x8($t1)
    bne $t2, $at, 28f
     nop
    lhu $t5, 0x4($t1)
    li $at, 0x2
    bne $t5, $at, 28f
     nop
    lhu $t6, 0x6($t1)
    li $at, 0x1
    bne $t6, $at, 28f
     nop
    addiu $t0, $t1, 0x18
    sw $t0, 0x24($sp)
    lw $t8, 0x28($t1)
    bne $t8, $zero, 27f
     nop
    lw $t3, 0x20($t1)
    lw $t9, 0x0($t3)
    lw $t7, 0x4($t3)
    lw $t2, 0x8($t3)
    lw $t6, 0xC($t3)
    or $t4, $t9, $t7
    or $t5, $t4, $t2
    or $t0, $t6, $t5
    beq $t0, $zero, 27f
     nop
    li $t8, 0x18
    jal func_800AED64
     sw $t8, 0x18($t1)
    b 33f
     li $v0, 0x1
27:
    lw $t9, 0x24($sp)
    jal func_800AEE4C
     sw $zero, 0x0($t9)
28:
    lw $t7, 0x30($sp)
    lui $at, 0x4000                      # 0x40000000
    lw $t4, 0x8($t7)
    addiu $t2, $t4, 0x1
    sw $t2, 0x8($t7)
    lw $t3, 0x3C($sp)
    and $t6, $t3, $at
    beq $t6, $zero, 30f
     nop
    lw $t5, 0x30($sp)
    lw $t0, 0x8($t5)
    slti $at, $t0, 0x55
    bne $at, $zero, 29f
     nop
    lw $t1, 0x2C($sp)
    li $t8, 0x18
    jal func_800AED64
     sw $t8, 0x0($t1)
    b 33f
     li $v0, 0x1
29:
    lw $t9, 0x2C($sp)
    lui $a0, %hi(D_8015F264)
    lui $a2, 0x500                       # 0x05000400
    lw $t4, 0xC($t9)
    lw $a3, 0x4($t9)
    ori $a2, $a2, 0x400
    lw $a0, %lo(D_8015F264)($a0)
    move $a1, $zero
    jal osEPiRawStartDma
     sw $t4, 0x10($sp)
    lw $t2, 0x2C($sp)
    li $v0, 0x1
    b 33f
     sw $zero, 0x0($t2)
30:
    lw $t7, 0x30($sp)
    lw $t3, 0x8($t7)
    slti $at, $t3, 0x55
    beq $at, $zero, 31f
     nop
    lw $t5, 0x2C($sp)
    li $t6, 0x18
    jal func_800AED64
     sw $t6, 0x0($t5)
    b 33f
     li $v0, 0x1
31:
    b 33f
     li $v0, 0x1
32:
    lw $t8, 0x2C($sp)
    li $t0, 0x4
    jal func_800AED64
     sw $t0, 0x0($t8)
    li $v0, 0x1
33:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x40
    jr $ra
     nop

# @library 800AED64 func_800AED64
.section .text.func_800AED64, "ax", @progbits
.globl func_800AED64
func_800AED64:
    lui $t6, %hi(D_8015F264)
    lw $t6, %lo(D_8015F264)($t6)
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    addiu $t7, $t6, 0x14
    sw $t7, 0x1C($sp)
    lui $t8, %hi(PI_STATUS_REG)
    lw $t9, %lo(PI_STATUS_REG)($t8)
    sw $t9, 0x18($sp)
    lw $t0, 0x18($sp)
    andi $t1, $t0, 0x3
    beq $t1, $zero, 2f
     nop
1:
    lui $t2, %hi(PI_STATUS_REG)
    lw $t3, %lo(PI_STATUS_REG)($t2)
    sw $t3, 0x18($sp)
    lw $t4, 0x18($sp)
    andi $t5, $t4, 0x3
    bne $t5, $zero, 1b
     nop
2:
    lw $t6, 0x1C($sp)
    lui $at, 0x1000                      # 0x10000000
    lui $t9, %hi(ASIC_BM_STATUS_REG)
    lw $t7, 0x10($t6)
    lui $t0, %hi(PI_STATUS_REG)
    or $t8, $t7, $at
    sw $t8, %lo(ASIC_BM_STATUS_REG)($t9)
    lw $t1, %lo(PI_STATUS_REG)($t0)
    sw $t1, 0x18($sp)
    lw $t2, 0x18($sp)
    andi $t3, $t2, 0x3
    beq $t3, $zero, 4f
     nop
3:
    lui $t4, %hi(PI_STATUS_REG)
    lw $t5, %lo(PI_STATUS_REG)($t4)
    sw $t5, 0x18($sp)
    lw $t6, 0x18($sp)
    andi $t7, $t6, 0x3
    bne $t7, $zero, 3b
     nop
4:
    lw $t8, 0x1C($sp)
    lui $t0, %hi(ASIC_BM_STATUS_REG)
    lw $t9, 0x10($t8)
    jal func_800AEE4C
     sw $t9, %lo(ASIC_BM_STATUS_REG)($t0)
    li $t1, 0x2
    lui $t2, %hi(PI_STATUS_REG)
    sw $t1, %lo(PI_STATUS_REG)($t2)
    lui $t3, %hi(D_800DF2E0)
    lw $t3, %lo(D_800DF2E0)($t3)
    lui $at, 0x10                        # 0x00100401
    lw $ra, 0x14($sp)
    ori $at, $at, 0x401
    or $t4, $t3, $at
    lui $at, %hi(D_800DF2E0)
    sw $t4, %lo(D_800DF2E0)($at)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 800AEE4C func_800AEE4C
.section .text.func_800AEE4C, "ax", @progbits
.globl func_800AEE4C
func_800AEE4C:
    addiu $sp, $sp, -0x30
    lui $t6, %hi(D_8015C980)
    addiu $t6, $t6, %lo(D_8015C980)
    addiu $t7, $t6, 0x40
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $t7, 0x2C($sp)
    lw $t8, 0x40($t6)
    beq $t8, $zero, 3f
     sw $t8, 0x28($sp)
    lw $t9, 0x8($t8)
    lw $t0, 0x10($t8)
    slt $at, $t9, $t0
    beq $at, $zero, 3f
     nop
    lw $t1, 0x28($sp)
    lw $t6, 0x2C($sp)
    lw $t2, 0xC($t1)
    lw $t3, 0x8($t1)
    lw $t5, 0x10($t1)
    addu $t4, $t2, $t3
    div $zero, $t4, $t5
    mfhi $t7
    sw $t7, 0x24($sp)
    lw $t0, 0x14($t1)
    lw $t8, 0x4($t6)
    sll $t9, $t7, 2
    addu $t2, $t0, $t9
    sw $t8, 0x0($t2)
    lw $t3, 0x28($sp)
    bne $t5, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $t5, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $t4, $at, 2f
     nop
    break 6
2:
    lw $t4, 0x8($t3)
    addiu $t5, $t4, 0x1
    sw $t5, 0x8($t3)
    lw $t6, 0x28($sp)
    lw $t7, 0x0($t6)
    lw $t1, 0x0($t7)
    beq $t1, $zero, 3f
     nop
    jal __osPopThread
     move $a0, $t6
    move $s0, $v0
    lui $a0, %hi(D_800E0088)
    addiu $a0, $a0, %lo(D_800E0088)
    jal __osEnqueueThread
     move $a1, $s0
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @library 800AEF40 func_800AEF40
.section .text.func_800AEF40, "ax", @progbits
.globl func_800AEF40
func_800AEF40:
    addiu $sp, $sp, -0x38
    sw $ra, 0x24($sp)
    sw $a0, 0x38($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal __osDisableInt
     sw $s0, 0x18($sp)
    lw $t6, 0x38($sp)
    move $s0, $v0
    bne $t6, $zero, 1f
     nop
    lui $t7, %hi(D_800E0090)
    lw $t7, %lo(D_800E0090)($t7)
    b 2f
     sw $t7, 0x38($sp)
1:
    lw $t8, 0x38($sp)
    li $at, 0x1
    lhu $t9, 0x10($t8)
    beq $t9, $at, 2f
     nop
    lw $a0, 0x8($t8)
    jal __osDequeueThread
     move $a1, $t8
2:
    lui $t0, %hi(D_800E008C)
    lw $t0, %lo(D_800E008C)($t0)
    lw $t1, 0x38($sp)
    bne $t0, $t1, 3f
     nop
    lw $t2, 0xC($t0)
    lui $at, %hi(D_800E008C)
    b 6f
     sw $t2, %lo(D_800E008C)($at)
3:
    lui $s1, %hi(D_800E008C)
    lw $s1, %lo(D_800E008C)($s1)
    lw $s2, 0xC($s1)
    beq $s2, $zero, 6f
     nop
4:
    lw $t3, 0x38($sp)
    bne $s2, $t3, 5f
     nop
    lw $t4, 0xC($t3)
    b 6f
     sw $t4, 0xC($s1)
5:
    move $s1, $s2
    lw $s2, 0xC($s1)
    bne $s2, $zero, 4b
     nop
6:
    lui $t6, %hi(D_800E0090)
    lw $t6, %lo(D_800E0090)($t6)
    lw $t5, 0x38($sp)
    bne $t5, $t6, 7f
     nop
    jal func_800A6C54
     nop
7:
    jal __osRestoreInt
     move $a0, $s0
    lw $ra, 0x24($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @library 800AF040 func_800AF040
.section .text.func_800AF040, "ax", @progbits
.globl func_800AF040
func_800AF040:
    addiu $sp, $sp, -0x90
    sw $s1, 0x20($sp)
    andi $v0, $a1, 0xFF
    li $v1, 0x58
    move $s1, $a0
    sw $ra, 0x2C($sp)
    sw $s3, 0x28($sp)
    sw $s2, 0x24($sp)
    sw $s0, 0x1C($sp)
    bne $v1, $v0, 1f
     sw $a1, 0x94($sp)
    lui $s3, %hi(D_800E0494)
    b 2f
     addiu $s3, $s3, %lo(D_800E0494)
1:
    lui $s3, %hi(D_800E0480)
    addiu $s3, $s3, %lo(D_800E0480)
2:
    li $at, 0x6F
    bne $v0, $at, 3f
     li $s0, 0x18
    b 5f
     li $t1, 0x8
3:
    li $at, 0x78
    beq $v0, $at, 4f
     li $t0, 0x10
    beq $v1, $v0, 4f
     nop
    b 4f
     li $t0, 0xA
4:
    move $t1, $t0
5:
    lw $t8, 0x0($s1)
    lw $t9, 0x4($s1)
    li $at, 0x64
    sw $t8, 0x60($sp)
    sw $t8, 0x40($sp)
    sw $t9, 0x44($sp)
    beq $v0, $at, 6f
     sw $t9, 0x64($sp)
    li $at, 0x69
    bnel $v0, $at, 8f
     lw $t2, 0x60($sp)
6:
    lw $t4, 0x40($sp)
    bgtzl $t4, 8f
     lw $t2, 0x60($sp)
    bltz $t4, 7f
     lw $t6, 0x60($sp)
    b 8f
     lw $t2, 0x60($sp)
7:
    lw $t7, 0x64($sp)
    nor $t8, $t6, $zero
    sltiu $at, $t7, 0x1
    addu $t8, $t8, $at
    subu $t9, $zero, $t7
    sw $t9, 0x64($sp)
    sw $t8, 0x60($sp)
    lw $t2, 0x60($sp)
8:
    lw $t3, 0x64($sp)
    li $t0, 0x17
    bne $t2, $zero, 9f
     lw $a0, 0x60($sp)
    bnel $t3, $zero, 10f
     li $s0, 0x17
    lw $t4, 0x24($s1)
    beql $t4, $zero, 11f
     addiu $s2, $sp, 0x78
9:
    li $s0, 0x17
10:
    lw $a1, 0x64($sp)
    move $a3, $t1
    sra $a2, $t1, 31
    sw $t0, 0x4C($sp)
    jal __ull_rem
     sw $t1, 0x70($sp)
    lw $t0, 0x4C($sp)
    addu $t6, $v1, $s3
    lbu $t7, 0x0($t6)
    addiu $s2, $sp, 0x78
    lw $t1, 0x70($sp)
    addu $t8, $s2, $t0
    sb $t7, 0x0($t8)
    addiu $s2, $sp, 0x78
11:
    lw $a0, 0x60($sp)
    lw $a1, 0x64($sp)
    move $a3, $t1
    sra $a2, $t1, 31
    jal __ull_div
     sw $t1, 0x70($sp)
    lw $t1, 0x70($sp)
    sw $v1, 0x4($s1)
    bltz $v0, 15f
     sw $v0, 0x0($s1)
    bgtz $v0, 12f
     nop
    beql $v1, $zero, 16f
     li $t4, 0x18
12:
    blez $s0, 15f
     sra $t4, $t1, 31
    lw $t2, 0x0($s1)
    lw $t3, 0x4($s1)
    sw $t1, 0x3C($sp)
    sw $t4, 0x38($sp)
    sw $t2, 0x40($sp)
    sw $t3, 0x44($sp)
    lw $t6, 0x38($sp)
13:
    lw $t7, 0x3C($sp)
    addiu $a0, $sp, 0x50
    lw $a2, 0x40($sp)
    lw $a3, 0x44($sp)
    sw $t6, 0x10($sp)
    jal func_800B0C40
     sw $t7, 0x14($sp)
    lw $t8, 0x50($sp)
    lw $t9, 0x54($sp)
    addiu $a0, $s0, -0x1
    sw $t8, 0x0($s1)
    sw $t9, 0x4($s1)
    lw $t3, 0x5C($sp)
    addu $t7, $s2, $a0
    move $s0, $a0
    addu $t5, $t3, $s3
    lbu $t6, 0x0($t5)
    sb $t6, 0x0($t7)
    lw $t8, 0x0($s1)
    lw $t9, 0x4($s1)
    sw $t8, 0x40($sp)
    bltz $t8, 15f
     sw $t9, 0x44($sp)
    bgtz $t8, 14f
     nop
    beql $t9, $zero, 16f
     li $t4, 0x18
14:
    bgtzl $s0, 13b
     lw $t6, 0x38($sp)
15:
    li $t4, 0x18
16:
    subu $a2, $t4, $s0
    sw $a2, 0x14($s1)
    lw $a0, 0x8($s1)
    jal memcpy
     addu $a1, $s2, $s0
    lw $a1, 0x14($s1)
    lw $a0, 0x24($s1)
    slt $at, $a1, $a0
    beq $at, $zero, 17f
     subu $t5, $a0, $a1
    sw $t5, 0x10($s1)
17:
    bgezl $a0, 19f
     lw $ra, 0x2C($sp)
    lw $t6, 0x30($s1)
    li $at, 0x10
    andi $t7, $t6, 0x14
    bnel $t7, $at, 19f
     lw $ra, 0x2C($sp)
    lw $t8, 0x28($s1)
    lw $t9, 0xC($s1)
    lw $v0, 0x10($s1)
    subu $t2, $t8, $t9
    subu $t3, $t2, $v0
    subu $s0, $t3, $a1
    blez $s0, 18f
     addu $t4, $v0, $s0
    sw $t4, 0x10($s1)
18:
    lw $ra, 0x2C($sp)
19:
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    lw $s2, 0x24($sp)
    lw $s3, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @library 800AF2E0 func_800AF2E0
.section .text.func_800AF2E0, "ax", @progbits
.globl func_800AF2E0
func_800AF2E0:
    addiu $sp, $sp, -0x18
    sw $s2, 0x28($sp)
    sll $t6, $s2, 16
    sra $s2, $t6, 16
    sw $s3, 0x24($sp)
    sll $t8, $s3, 16
    sra $s3, $t8, 16
    andi $t6, $s4, 0xFF
    sw $s4, 0x1C($sp)
    move $s4, $t6
    bgtz $s3, 1f
     sw $ra, 0x14($sp)
    lui $s1, %hi(D_800E1EC0)
    addiu $s1, $s1, %lo(D_800E1EC0)
    li $s3, 0x1
1:
    li $v0, 0x66
    beq $v0, $s4, 3f
     move $v1, $s4
    li $a0, 0x67
    beq $a0, $v1, 2f
     li $at, 0x47
    bne $v1, $at, 18f
2:
     slti $at, $s2, -0x4
    bne $at, $zero, 18f
     nop
    lw $t7, 0x24($s0)
    slt $at, $s2, $t7
    beq $at, $zero, 18f
     nop
3:
    addiu $s2, $s2, 0x1
    sll $t8, $s2, 16
    beq $v0, $v1, 6f
     sra $s2, $t8, 16
    lw $t6, 0x30($s0)
    lw $v0, 0x24($s0)
    andi $t7, $t6, 0x8
    bne $t7, $zero, 4f
     slt $at, $s3, $v0
    beql $at, $zero, 5f
     subu $t8, $v0, $s2
    sw $s3, 0x24($s0)
    move $v0, $s3
4:
    subu $t8, $v0, $s2
5:
    bgez $t8, 6f
     sw $t8, 0x24($s0)
    sw $zero, 0x24($s0)
6:
    bgtz $s2, 11f
     slt $at, $s3, $s2
    lw $t7, 0x8($s0)
    lw $t8, 0x14($s0)
    li $t6, 0x30
    subu $v1, $zero, $s2
    addu $t9, $t7, $t8
    sb $t6, 0x0($t9)
    lw $t7, 0x14($s0)
    lw $v0, 0x24($s0)
    move $a1, $s1
    addiu $t8, $t7, 0x1
    bgtz $v0, 7f
     sw $t8, 0x14($s0)
    lw $t6, 0x30($s0)
    andi $t9, $t6, 0x8
    beql $t9, $zero, 8f
     slt $at, $v0, $v1
7:
    lw $t8, 0x8($s0)
    lw $t6, 0x14($s0)
    li $t7, 0x2E
    addu $t9, $t8, $t6
    sb $t7, 0x0($t9)
    lw $t8, 0x14($s0)
    lw $v0, 0x24($s0)
    addiu $t6, $t8, 0x1
    sw $t6, 0x14($s0)
    slt $at, $v0, $v1
8:
    beql $at, $zero, 9f
     addu $t8, $v0, $s2
    subu $s2, $zero, $v0
    sll $t7, $s2, 16
    sra $s2, $t7, 16
    subu $v1, $zero, $s2
    addu $t8, $v0, $s2
9:
    slt $at, $t8, $s3
    sw $v1, 0x18($s0)
    beq $at, $zero, 10f
     sw $t8, 0x24($s0)
    sll $s3, $t8, 16
    sra $t6, $s3, 16
    move $s3, $t6
10:
    lw $t7, 0x8($s0)
    lw $t9, 0x14($s0)
    sw $s3, 0x1C($s0)
    move $a2, $s3
    jal memcpy
     addu $a0, $t7, $t9
    lw $t8, 0x24($s0)
    subu $t6, $t8, $s3
    b 38f
     sw $t6, 0x20($s0)
11:
    beq $at, $zero, 14f
     move $a1, $s1
    lw $t7, 0x8($s0)
    lw $t9, 0x14($s0)
    move $a1, $s1
    move $a2, $s3
    jal memcpy
     addu $a0, $t7, $t9
    lw $t8, 0x14($s0)
    lw $v0, 0x24($s0)
    subu $t7, $s2, $s3
    addu $t6, $t8, $s3
    sw $t6, 0x14($s0)
    bgtz $v0, 12f
     sw $t7, 0x18($s0)
    lw $t9, 0x30($s0)
    andi $t8, $t9, 0x8
    beq $t8, $zero, 13f
     nop
12:
    lw $t7, 0x8($s0)
    lw $t9, 0x14($s0)
    li $t6, 0x2E
    addu $t8, $t7, $t9
    sb $t6, 0x0($t8)
    lw $t7, 0x1C($s0)
    lw $v0, 0x24($s0)
    addiu $t9, $t7, 0x1
    sw $t9, 0x1C($s0)
13:
    b 38f
     sw $v0, 0x20($s0)
14:
    lw $t6, 0x8($s0)
    lw $t8, 0x14($s0)
    move $a2, $s2
    jal memcpy
     addu $a0, $t6, $t8
    lw $t7, 0x14($s0)
    lw $v0, 0x24($s0)
    subu $s3, $s3, $s2
    sll $t6, $s3, 16
    addu $t9, $t7, $s2
    sw $t9, 0x14($s0)
    bgtz $v0, 15f
     sra $s3, $t6, 16
    lw $t7, 0x30($s0)
    andi $t9, $t7, 0x8
    beql $t9, $zero, 16f
     slt $at, $v0, $s3
15:
    lw $t8, 0x8($s0)
    lw $t7, 0x14($s0)
    li $t6, 0x2E
    addu $t9, $t8, $t7
    sb $t6, 0x0($t9)
    lw $t8, 0x14($s0)
    lw $v0, 0x24($s0)
    addiu $t7, $t8, 0x1
    sw $t7, 0x14($s0)
    slt $at, $v0, $s3
16:
    beq $at, $zero, 17f
     addu $a1, $s2, $s1
    sll $s3, $v0, 16
    sra $t6, $s3, 16
    move $s3, $t6
17:
    lw $t9, 0x8($s0)
    lw $t8, 0x14($s0)
    move $a2, $s3
    jal memcpy
     addu $a0, $t9, $t8
    lw $t7, 0x14($s0)
    lw $t9, 0x24($s0)
    addu $t6, $t7, $s3
    subu $t8, $t9, $s3
    sw $t6, 0x14($s0)
    b 38f
     sw $t8, 0x18($s0)
18:
    beq $a0, $v1, 19f
     li $at, 0x47
    bnel $v1, $at, 23f
     lw $t8, 0x8($s0)
19:
    lw $v0, 0x24($s0)
    li $s4, 0x45
    slt $at, $s3, $v0
    beql $at, $zero, 20f
     addiu $t7, $v0, -0x1
    sw $s3, 0x24($s0)
    move $v0, $s3
    addiu $t7, $v0, -0x1
20:
    bgez $t7, 21f
     sw $t7, 0x24($s0)
    sw $zero, 0x24($s0)
21:
    bne $a0, $v1, 22f
     nop
    b 22f
     li $s4, 0x65
22:
    lw $t8, 0x8($s0)
23:
    lw $t7, 0x14($s0)
    lbu $t9, 0x0($s1)
    addiu $s1, $s1, 0x1
    addu $t6, $t8, $t7
    sb $t9, 0x0($t6)
    lw $t8, 0x14($s0)
    lw $v0, 0x24($s0)
    addiu $t7, $t8, 0x1
    bgtz $v0, 24f
     sw $t7, 0x14($s0)
    lw $t9, 0x30($s0)
    andi $t6, $t9, 0x8
    beq $t6, $zero, 25f
     nop
24:
    lw $t7, 0x8($s0)
    lw $t9, 0x14($s0)
    li $t8, 0x2E
    addu $t6, $t7, $t9
    sb $t8, 0x0($t6)
    lw $t7, 0x14($s0)
    lw $v0, 0x24($s0)
    addiu $t9, $t7, 0x1
    sw $t9, 0x14($s0)
25:
    blezl $v0, 27f
     lw $t6, 0x8($s0)
    addiu $s3, $s3, -0x1
    sll $t8, $s3, 16
    sra $s3, $t8, 16
    slt $at, $v0, $s3
    beq $at, $zero, 26f
     move $a1, $s1
    sll $s3, $v0, 16
    sra $t7, $s3, 16
    move $s3, $t7
26:
    lw $t9, 0x8($s0)
    lw $t8, 0x14($s0)
    move $a2, $s3
    jal memcpy
     addu $a0, $t9, $t8
    lw $t6, 0x14($s0)
    lw $t9, 0x24($s0)
    addu $t7, $t6, $s3
    subu $t8, $t9, $s3
    sw $t7, 0x14($s0)
    sw $t8, 0x18($s0)
    lw $t6, 0x8($s0)
27:
    lw $t7, 0x14($s0)
    addu $s1, $t6, $t7
    addiu $s1, $s1, 0x1
    bltz $s2, 28f
     sb $s4, -0x1($s1)
    li $t9, 0x2B
    sb $t9, 0x0($s1)
    b 29f
     addiu $s1, $s1, 0x1
28:
    subu $s2, $zero, $s2
    sll $t6, $s2, 16
    li $t8, 0x2D
    sra $t7, $t6, 16
    sb $t8, 0x0($s1)
    addiu $s1, $s1, 0x1
    move $s2, $t7
29:
    slti $at, $s2, 0x64
    bnel $at, $zero, 35f
     li $v0, 0xA
    slti $at, $s2, 0x3E8
    bne $at, $zero, 32f
     li $v0, 0x3E8
    div $zero, $s2, $v0
    bne $v0, $zero, 30f
     nop
    break 7
30:
    li $at, -0x1
    bne $v0, $at, 31f
     lui $at, 0x8000                      # 0x80000000
    bne $s2, $at, 31f
     nop
    break 6
31:
    mfhi $s2
    sll $t6, $s2, 16
    mflo $t9
    addiu $t8, $t9, 0x30
    sra $t7, $t6, 16
    move $s2, $t7
    sb $t8, 0x0($s1)
    addiu $s1, $s1, 0x1
32:
    li $v0, 0x64
    div $zero, $s2, $v0
    bne $v0, $zero, 33f
     nop
    break 7
33:
    li $at, -0x1
    bne $v0, $at, 34f
     lui $at, 0x8000                      # 0x80000000
    bne $s2, $at, 34f
     nop
    break 6
34:
    mfhi $s2
    sll $t6, $s2, 16
    mflo $t9
    addiu $t8, $t9, 0x30
    sra $t7, $t6, 16
    move $s2, $t7
    sb $t8, 0x0($s1)
    addiu $s1, $s1, 0x1
    li $v0, 0xA
35:
    div $zero, $s2, $v0
    bne $v0, $zero, 36f
     nop
    break 7
36:
    li $at, -0x1
    bne $v0, $at, 37f
     lui $at, 0x8000                      # 0x80000000
    bne $s2, $at, 37f
     nop
    break 6
37:
    mfhi $s2
    sll $t6, $s2, 16
    mflo $t9
    addiu $t8, $t9, 0x30
    sra $t7, $t6, 16
    addiu $t9, $t7, 0x30
    sb $t8, 0x0($s1)
    sb $t9, 0x1($s1)
    lw $t8, 0x8($s0)
    move $s2, $t7
    lw $t7, 0x14($s0)
    addiu $s1, $s1, 0x2
    subu $t6, $s1, $t8
    subu $t9, $t6, $t7
    sw $t9, 0x1C($s0)
38:
    lw $t8, 0x30($s0)
    li $at, 0x10
    andi $t6, $t8, 0x14
    bnel $t6, $at, 40f
     lw $ra, 0x14($sp)
    lw $t7, 0xC($s0)
    lw $t9, 0x14($s0)
    lw $t6, 0x18($s0)
    lw $v1, 0x28($s0)
    addu $t8, $t7, $t9
    lw $t9, 0x1C($s0)
    addu $t7, $t8, $t6
    lw $t6, 0x20($s0)
    addu $t8, $t7, $t9
    addu $v0, $t8, $t6
    slt $at, $v0, $v1
    beq $at, $zero, 39f
     subu $t7, $v1, $v0
    sw $t7, 0x10($s0)
39:
    lw $ra, 0x14($sp)
40:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800AF848 func_800AF848
.section .text.func_800AF848, "ax", @progbits
.globl func_800AF848
func_800AF848:
    jr $ra
     nop

# @library 800AF850 func_800AF850
.section .text.func_800AF850, "ax", @progbits
.globl func_800AF850
func_800AF850:
    addiu $sp, $sp, -0xD0
    sw $ra, 0x3C($sp)
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s3, 0x30($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    sdc1 $f20, 0x18($sp)
    sw $a0, 0xD0($sp)
    sw $a1, 0xD4($sp)
    lw $v0, 0x24($a0)
    addiu $s5, $sp, 0xB0
    ldc1 $f20, 0x0($a0)
    bgez $v0, 1f
     li $t7, 0x6
    b 3f
     sw $t7, 0x24($a0)
1:
    bne $v0, $zero, 3f
     lbu $t8, 0xD7($sp)
    li $at, 0x67
    beq $t8, $at, 2f
     sw $t8, 0x48($sp)
    li $at, 0x47
    bnel $t8, $at, 4f
     lw $t6, 0xD0($sp)
2:
    lw $t7, 0xD0($sp)
    li $t9, 0x1
    sw $t9, 0x24($t7)
3:
    lw $t6, 0xD0($sp)
4:
    li $at, 0x7FF
    lhu $a0, 0x0($t6)
    andi $v1, $a0, 0x7FF0
    sra $t8, $v1, 4
    sll $t9, $t8, 16
    sra $v1, $t9, 16
    bne $v1, $at, 7f
     nop
    sh $zero, 0x9A($sp)
    lhu $t8, 0x0($t6)
    li $v1, 0x2
    sll $v0, $v1, 16
    andi $t9, $t8, 0xF
    bnel $t9, $zero, 5f
     sra $t7, $v0, 16
    lhu $t7, 0x2($t6)
    bnel $t7, $zero, 5f
     sra $t7, $v0, 16
    lhu $t8, 0x4($t6)
    bnel $t8, $zero, 5f
     sra $t7, $v0, 16
    lhu $t9, 0x6($t6)
    beq $t9, $zero, 6f
     sra $t7, $v0, 16
5:
    b 10f
     move $v0, $t7
6:
    li $v1, 0x1
    sll $v0, $v1, 16
    sra $t7, $v0, 16
    b 10f
     move $v0, $t7
7:
    blez $v1, 8f
     andi $t8, $a0, 0x800F
    lw $t9, 0xD0($sp)
    ori $t6, $t8, 0x3FF0
    addiu $t7, $v1, -0x3FE
    sh $t6, 0x0($t9)
    sh $t7, 0x9A($sp)
    b 10f
     li $v0, -0x1
8:
    bgez $v1, 9f
     move $v0, $zero
    b 10f
     li $v0, 0x2
9:
    sh $zero, 0x9A($sp)
10:
    blez $v0, 13f
     sll $t8, $v0, 16
    sll $t8, $v0, 16
    sra $t6, $t8, 16
    li $at, 0x2
    bne $t6, $at, 11f
     lw $t9, 0xD0($sp)
    lui $a1, %hi(D_800E1EB8)
    b 12f
     addiu $a1, $a1, %lo(D_800E1EB8)
11:
    lui $a1, %hi(D_800E1EBC)
    addiu $a1, $a1, %lo(D_800E1EBC)
12:
    li $t7, 0x3
    sw $t7, 0x14($t9)
    lw $a0, 0x8($t9)
    jal memcpy
     li $a2, 0x3
    b 49f
     lw $ra, 0x3C($sp)
13:
    sra $t6, $t8, 16
    bne $t6, $zero, 14f
     move $s3, $zero
    b 48f
     sh $zero, 0x9A($sp)
14:
    mtc1 $zero, $f3
    mtc1 $zero, $f2
    lbu $t7, 0xD7($sp)
    lh $t9, 0x9A($sp)
    c.lt.d $f20, $f2
    li $at, 0x7597
    move $v1, $zero
    addiu $s5, $sp, 0xB1
    bc1f 15f
     sw $t7, 0x48($sp)
    neg.d $f20, $f20
15:
    multu $t9, $at
    lui $at, 0x1                         # 0x000186A0
    ori $at, $at, 0x86A0
    li $a1, 0x6
    mflo $t8
    nop
    nop
    div $zero, $t8, $at
    mflo $t6
    addiu $t7, $t6, -0x4
    sll $t9, $t7, 16
    sra $t8, $t9, 16
    bgez $t8, 18f
     sh $t7, 0x9A($sp)
    sll $t9, $t7, 16
    sra $t8, $t9, 16
    li $t6, 0x3
    subu $a0, $t6, $t8
    li $at, -0x4
    and $v0, $a0, $at
    subu $t9, $zero, $v0
    blez $v0, 22f
     sh $t9, 0x9A($sp)
    lui $a0, %hi(D_800E1E70)
    addiu $a0, $a0, %lo(D_800E1E70)
16:
    andi $t6, $v0, 0x1
    beq $t6, $zero, 17f
     sra $t9, $v0, 1
    sll $t8, $v1, 3
    addu $t7, $a0, $t8
    ldc1 $f4, 0x0($t7)
    mul.d $f20, $f20, $f4
    nop
17:
    move $v0, $t9
    bgtz $t9, 16b
     addiu $v1, $v1, 0x1
    b 23f
     lw $t7, 0x48($sp)
18:
    lh $t6, 0x9A($sp)
    lui $at, 0x3FF0                      # 1.0, a double
    move $v1, $zero
    blez $t6, 22f
     andi $t8, $t6, 0xFFFC
    sll $v0, $t8, 16
    sll $t9, $t8, 16
    mtc1 $at, $f1
    mtc1 $zero, $f0
    sra $t6, $t9, 16
    sra $t7, $v0, 16
    sh $t8, 0x9A($sp)
    blez $t6, 21f
     move $v0, $t7
    lui $a0, %hi(D_800E1E70)
    addiu $a0, $a0, %lo(D_800E1E70)
19:
    andi $t7, $v0, 0x1
    beq $t7, $zero, 20f
     sra $t6, $v0, 1
    sll $t8, $v1, 3
    addu $t9, $a0, $t8
    ldc1 $f6, 0x0($t9)
    mul.d $f0, $f0, $f6
    nop
20:
    move $v0, $t6
    bgtz $t6, 19b
     addiu $v1, $v1, 0x1
21:
    div.d $f20, $f20, $f0
22:
    lw $t7, 0x48($sp)
23:
    li $at, 0x66
    lw $t8, 0xD0($sp)
    bne $t7, $at, 24f
     li $t6, 0x30
    lh $a1, 0x9A($sp)
    b 24f
     addiu $a1, $a1, 0xA
24:
    lw $t9, 0x24($t8)
    addu $s4, $a1, $t9
    slti $at, $s4, 0x14
    bne $at, $zero, 25f
     nop
    li $s4, 0x13
25:
    blez $s4, 33f
     sb $t6, 0xB0($sp)
    c.lt.d $f2, $f20
    li $s3, 0x30
    addiu $s2, $sp, 0x74
    bc1fl 34f
     lh $t8, 0x9A($sp)
    trunc.w.d $f8, $f20
26:
    addiu $s4, $s4, -0x8
    addiu $s5, $s5, 0x8
    mfc1 $s1, $f8
    blez $s4, 27f
     nop
    mtc1 $s1, $f10
    lui $at, %hi(D_800E1EC8)
    ldc1 $f8, %lo(D_800E1EC8)($at)
    cvt.d.w $f4, $f10
    sub.d $f6, $f20, $f4
    mul.d $f20, $f6, $f8
    nop
27:
    blez $s1, 29f
     li $s0, 0x8
    li $s0, 0x7
    bltz $s0, 29f
     move $a0, $s2
28:
    move $a1, $s1
    jal func_800B0D40
     li $a2, 0xA
    lw $t8, 0x78($sp)
    addiu $s5, $s5, -0x1
    addiu $t9, $t8, 0x30
    sb $t9, 0x0($s5)
    lw $s1, 0x74($sp)
    blezl $s1, 30f
     mtc1 $zero, $f3
    addiu $s0, $s0, -0x1
    bgezl $s0, 28b
     move $a0, $s2
29:
    mtc1 $zero, $f3
30:
    mtc1 $zero, $f2
    addiu $s0, $s0, -0x1
    bltz $s0, 32f
31:
     addiu $s0, $s0, -0x1
    addiu $s5, $s5, -0x1
    bgez $s0, 31b
     sb $s3, 0x0($s5)
32:
    blez $s4, 33f
     addiu $s5, $s5, 0x8
    c.lt.d $f2, $f20
    nop
    bc1tl 26b
     trunc.w.d $f8, $f20
33:
    lh $t8, 0x9A($sp)
34:
    lbu $t6, 0xB1($sp)
    addiu $t7, $sp, 0xB0
    li $v0, 0x30
    subu $s4, $s5, $t7
    addiu $t9, $t8, 0x7
    addiu $s4, $s4, -0x1
    sh $t9, 0x9A($sp)
    bne $v0, $t6, 36f
     addiu $s5, $sp, 0xB1
    lh $t7, 0x9A($sp)
35:
    addiu $s5, $s5, 0x1
    addiu $s4, $s4, -0x1
    addiu $t8, $t7, -0x1
    sh $t8, 0x9A($sp)
    lbu $t9, 0x0($s5)
    beql $v0, $t9, 35b
     lh $t7, 0x9A($sp)
36:
    lw $t6, 0x48($sp)
    li $at, 0x66
    lw $t8, 0xD0($sp)
    bne $t6, $at, 37f
     lw $t7, 0x48($sp)
    lh $a1, 0x9A($sp)
    b 40f
     addiu $a1, $a1, 0x1
37:
    li $at, 0x65
    beq $t7, $at, 38f
     li $at, 0x45
    bne $t7, $at, 39f
     move $v0, $zero
38:
    b 39f
     li $v0, 0x1
39:
    move $a1, $v0
40:
    lw $t9, 0x24($t8)
    addu $s3, $a1, $t9
    sll $t6, $s3, 16
    sra $s3, $t6, 16
    slt $at, $s4, $s3
    beq $at, $zero, 41f
     nop
    sll $s3, $s4, 16
    sra $t8, $s3, 16
    move $s3, $t8
41:
    blez $s3, 48f
     slt $at, $s3, $s4
    beq $at, $zero, 42f
     addu $v0, $s3, $s5
    lbu $t9, 0x0($v0)
    slti $at, $t9, 0x35
    bnel $at, $zero, 43f
     li $a1, 0x30
    b 44f
     li $a1, 0x39
42:
    li $a1, 0x30
43:
    addu $v0, $s3, $s5
44:
    lbu $t6, -0x1($v0)
    addiu $v1, $s3, -0x1
    move $a0, $a1
    bne $a1, $t6, 46f
     li $at, 0x39
    addu $v0, $v1, $s5
45:
    lbu $t9, -0x1($v0)
    addiu $s3, $s3, -0x1
    sll $t7, $s3, 16
    addiu $v1, $v1, -0x1
    addiu $v0, $v0, -0x1
    beq $a0, $t9, 45b
     sra $s3, $t7, 16
46:
    bne $a0, $at, 47f
     addu $v0, $s5, $v1
    lbu $t6, 0x0($v0)
    addiu $t7, $t6, 0x1
    sb $t7, 0x0($v0)
47:
    bgez $v1, 48f
     lh $t6, 0x9A($sp)
    addiu $s3, $s3, 0x1
    sll $t8, $s3, 16
    addiu $t7, $t6, 0x1
    sh $t7, 0x9A($sp)
    sra $s3, $t8, 16
    addiu $s5, $s5, -0x1
48:
    lw $s0, 0xD0($sp)
    lbu $s4, 0xD7($sp)
    move $s1, $s5
    jal func_800AF2E0
     lh $s2, 0x9A($sp)
    lw $ra, 0x3C($sp)
49:
    ldc1 $f20, 0x18($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0xD0

# @library 800AFF40 func_800AFF40
.section .text.func_800AFF40, "ax", @progbits
.globl func_800AFF40
func_800AFF40:
    mtc0 $a0, $11                        # Compare
    jr $ra
     nop

# @library 800AFF50 func_800AFF50
.section .text.func_800AFF50, "ax", @progbits
.globl func_800AFF50
func_800AFF50:
    sw $zero, 0x0($a0)
    sw $a1, 0x4($a0)
    sw $a2, 0x8($a0)
    sh $zero, 0xC($a0)
    sh $zero, 0xE($a0)
    jr $ra
     sw $a3, 0x10($a0)

# @library 800AFF70 func_800AFF70
.section .text.func_800AFF70, "ax", @progbits
.globl func_800AFF70
func_800AFF70:
    mtc1 $a1, $f6
    lwc1 $f4, 0x10($a0)
    lwc1 $f16, 0x14($a0)
    cvt.s.w $f8, $f6
    lui $at, 0x4000                      # 2.0, a double
    mtc1 $at, $f5
    lui $at, 0x4010                      # 0x40100000
    mul.s $f10, $f4, $f8
    mtc1 $zero, $f4
    add.s $f18, $f16, $f10
    swc1 $f18, 0x14($a0)
    lwc1 $f6, 0x14($a0)
    cvt.d.s $f0, $f6
    mtc1 $zero, $f6
    c.lt.d $f4, $f0
    nop
    bc1fl 1f
     cvt.s.d $f18, $f0
    mtc1 $at, $f9
    mtc1 $zero, $f8
    nop
    sub.d $f16, $f0, $f8
    cvt.s.d $f10, $f16
    b 2f
     swc1 $f10, 0x14($a0)
    cvt.s.d $f18, $f0
1:
    swc1 $f18, 0x14($a0)
2:
    lwc1 $f2, 0x14($a0)
    lui $at, 0x3FF0                      # 1.0, a double
    mtc1 $at, $f9
    c.lt.s $f2, $f6
    mtc1 $zero, $f8
    bc1fl 3f
     cvt.d.s $f4, $f2
    neg.s $f2, $f2
    cvt.d.s $f4, $f2
3:
    lwc1 $f10, 0x1C($a0)
    sub.d $f16, $f4, $f8
    cvt.s.d $f2, $f16
    mul.s $f0, $f10, $f2
    jr $ra
     nop

# @library 800B0018 func_800B0018
.section .text.func_800B0018, "ax", @progbits
.globl func_800B0018
func_800B0018:
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    andi $v0, $a1, 0xFFFF
    sll $t8, $a2, 1
    andi $t9, $t8, 0xFFFF
    sll $t7, $v0, 16
    lui $at, 0x800                       # 0x08000000
    lui $t2, 0xB00                       # 0x0B000020
    or $t6, $v0, $at
    or $t1, $t7, $t9
    ori $t2, $t2, 0x20
    move $t0, $a0
    sw $t1, 0x4($a3)
    sw $t6, 0x0($a3)
    sw $t2, 0x8($a3)
    sw $t0, 0x28($sp)
    sw $a3, 0x34($sp)
    jal osVirtualToPhysical
     addiu $a0, $a0, 0x8
    lw $a3, 0x34($sp)
    lw $t0, 0x28($sp)
    lui $at, 0xE00                       # 0x0E000000
    addiu $v1, $a3, 0x10
    addiu $t3, $v1, 0x8
    sw $v0, 0xC($a3)
    sw $t3, 0x24($sp)
    lw $t4, 0x2C($t0)
    lh $t7, 0x2($t0)
    andi $t5, $t4, 0xFF
    sll $t6, $t5, 16
    or $t8, $t6, $at
    andi $t9, $t7, 0xFFFF
    or $t1, $t8, $t9
    sw $t1, 0x0($v1)
    lw $a0, 0x28($t0)
    jal osVirtualToPhysical
     sw $v1, 0x18($sp)
    lw $a1, 0x18($sp)
    lw $t0, 0x28($sp)
    sw $v0, 0x4($a1)
    sw $zero, 0x2C($t0)
    lw $ra, 0x14($sp)
    lw $v0, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800B00D0 func_800B00D0
.section .text.func_800B00D0, "ax", @progbits
.globl func_800B00D0
func_800B00D0:
    addiu $sp, $sp, -0x60
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $v1, 0x1C($a0)
    lw $v0, 0x14($a0)
    lw $t0, 0x70($sp)
    sll $t6, $v1, 1
    sltu $at, $a1, $v0
    move $t2, $a0
    move $t5, $a2
    move $t3, $a3
    beq $at, $zero, 1f
     addu $t1, $v0, $t6
    addu $a1, $a1, $t6
1:
    sll $a2, $t3, 1
    addu $a3, $a2, $a1
    sltu $at, $t1, $a3
    beq $at, $zero, 2f
     addiu $s0, $t0, 0x8
    subu $t3, $t1, $a1
    sra $t8, $t3, 1
    lui $t7, 0x800                       # 0x08000000
    sw $t7, 0x0($t0)
    sll $t3, $t8, 1
    andi $t8, $t3, 0xFFFF
    sll $t7, $t5, 16
    or $t9, $t7, $t8
    addiu $s0, $t0, 0x8
    sw $t9, 0x4($t0)
    move $t4, $s0
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($t4)
    sw $t5, 0x68($sp)
    sw $t4, 0x44($sp)
    sw $t3, 0x24($sp)
    sw $t2, 0x60($sp)
    sw $t1, 0x4C($sp)
    sw $a3, 0x28($sp)
    sw $a2, 0x2C($sp)
    addiu $s0, $s0, 0x8
    jal osVirtualToPhysical
     move $a0, $a1
    lw $t4, 0x44($sp)
    lw $a3, 0x28($sp)
    lw $t1, 0x4C($sp)
    lw $t3, 0x24($sp)
    lw $t5, 0x68($sp)
    lw $t2, 0x60($sp)
    move $v1, $s0
    lui $t7, 0x800                       # 0x08000000
    sw $v0, 0x4($t4)
    sw $t7, 0x0($v1)
    subu $t7, $a3, $t1
    addu $t9, $t3, $t5
    sll $t6, $t9, 16
    sra $t8, $t7, 1
    sll $t9, $t8, 1
    andi $t7, $t9, 0xFFFF
    or $t8, $t6, $t7
    addiu $s0, $s0, 0x8
    sw $t8, 0x4($v1)
    move $a1, $s0
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($a1)
    lw $a0, 0x14($t2)
    sw $a1, 0x3C($sp)
    jal osVirtualToPhysical
     addiu $s0, $s0, 0x8
    lw $a1, 0x3C($sp)
    lw $a2, 0x2C($sp)
    move $v1, $s0
    lui $t6, 0x800                       # 0x08000000
    sw $v0, 0x4($a1)
    andi $t7, $a2, 0xFFFF
    sw $t7, 0x4($v1)
    sw $t6, 0x0($v1)
    b 3f
     addiu $s0, $s0, 0x8
2:
    lui $t8, 0x800                       # 0x08000000
    sw $t8, 0x0($t0)
    sll $t6, $t5, 16
    andi $t7, $a2, 0xFFFF
    or $t8, $t6, $t7
    sw $t8, 0x4($t0)
    move $v1, $s0
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v1)
    sw $v1, 0x30($sp)
    addiu $s0, $s0, 0x8
    jal osVirtualToPhysical
     move $a0, $a1
    lw $v1, 0x30($sp)
    sw $v0, 0x4($v1)
3:
    lw $ra, 0x1C($sp)
    move $v0, $s0
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @library 800B0258 func_800B0258
.section .text.func_800B0258, "ax", @progbits
.globl func_800B0258
func_800B0258:
    addiu $sp, $sp, -0x60
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $v1, 0x1C($a0)
    lw $v0, 0x14($a0)
    lw $t0, 0x70($sp)
    sll $t6, $v1, 1
    sltu $at, $a1, $v0
    move $t2, $a0
    move $t5, $a2
    move $t3, $a3
    beq $at, $zero, 1f
     addu $t1, $v0, $t6
    addu $a1, $a1, $t6
1:
    sll $a2, $t3, 1
    addu $a3, $a2, $a1
    sltu $at, $t1, $a3
    beq $at, $zero, 2f
     addiu $s0, $t0, 0x8
    andi $t7, $t5, 0xFFFF
    lui $at, 0x800                       # 0x08000000
    subu $t3, $t1, $a1
    sra $t9, $t3, 1
    or $t8, $t7, $at
    sll $t6, $t9, 1
    andi $t7, $t6, 0xFFFF
    sw $t8, 0x0($t0)
    addiu $s0, $t0, 0x8
    sw $t7, 0x4($t0)
    move $t4, $s0
    lui $t8, 0x400                       # 0x04000000
    sw $t8, 0x0($t4)
    sw $t5, 0x68($sp)
    sw $t4, 0x44($sp)
    sw $t6, 0x24($sp)
    sw $t2, 0x60($sp)
    sw $t1, 0x4C($sp)
    sw $a3, 0x28($sp)
    sw $a2, 0x2C($sp)
    addiu $s0, $s0, 0x8
    jal osVirtualToPhysical
     move $a0, $a1
    lw $t3, 0x24($sp)
    lw $t5, 0x68($sp)
    lw $a3, 0x28($sp)
    lw $t1, 0x4C($sp)
    lw $t4, 0x44($sp)
    addu $t9, $t3, $t5
    andi $t6, $t9, 0xFFFF
    lui $at, 0x800                       # 0x08000000
    lw $t2, 0x60($sp)
    or $t7, $t6, $at
    subu $t8, $a3, $t1
    sra $t9, $t8, 1
    move $v1, $s0
    sw $v0, 0x4($t4)
    sw $t7, 0x0($v1)
    sll $t6, $t9, 1
    andi $t7, $t6, 0xFFFF
    addiu $s0, $s0, 0x8
    sw $t7, 0x4($v1)
    move $a1, $s0
    lui $t8, 0x400                       # 0x04000000
    sw $t8, 0x0($a1)
    lw $a0, 0x14($t2)
    sw $a1, 0x3C($sp)
    jal osVirtualToPhysical
     addiu $s0, $s0, 0x8
    lw $a1, 0x3C($sp)
    lw $a2, 0x2C($sp)
    sw $v0, 0x4($a1)
    b 3f
     andi $a3, $a2, 0xFFFF
2:
    andi $t9, $t5, 0xFFFF
    lui $at, 0x800                       # 0x08000000
    or $t6, $t9, $at
    andi $a3, $a2, 0xFFFF
    sw $a3, 0x4($t0)
    sw $t6, 0x0($t0)
    move $v1, $s0
    lui $t7, 0x400                       # 0x04000000
    sw $t7, 0x0($v1)
    sw $a3, 0x28($sp)
    sw $v1, 0x34($sp)
    addiu $s0, $s0, 0x8
    jal osVirtualToPhysical
     move $a0, $a1
    lw $v1, 0x34($sp)
    lw $a3, 0x28($sp)
    sw $v0, 0x4($v1)
3:
    move $v1, $s0
    lui $t8, 0x800                       # 0x08000000
    sw $t8, 0x0($v1)
    sw $a3, 0x4($v1)
    lw $ra, 0x1C($sp)
    addiu $v0, $s0, 0x8
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @library 800B03E4 func_800B03E4
.section .text.func_800B03E4, "ax", @progbits
.globl func_800B03E4
func_800B03E4:
    addiu $sp, $sp, -0x60
    sw $ra, 0x24($sp)
    sw $s1, 0x20($sp)
    sw $s0, 0x1C($sp)
    sw $a2, 0x68($sp)
    lw $t6, 0x24($a1)
    move $s0, $a1
    move $s1, $a3
    beq $t6, $zero, 1f
     move $t2, $a0
    lw $t7, 0x4($a1)
    lw $t8, 0x0($a1)
    move $a0, $a1
    move $a1, $a3
    subu $t9, $t7, $t8
    sw $t9, 0x38($sp)
    jal func_800AFF70
     sw $t2, 0x60($sp)
    lw $t4, 0x38($sp)
    lui $at, 0x4700                      # 32768f
    mtc1 $at, $f14
    mtc1 $t4, $f6
    lui $at, 0x3FF0                      # 1.0, a double
    mtc1 $at, $f5
    cvt.s.w $f8, $f6
    mtc1 $zero, $f4
    lw $a0, 0x60($sp)
    li $a2, 0x280
    div.s $f10, $f0, $f8
    mul.s $f16, $f10, $f14
    trunc.w.s $f18, $f16
    mfc1 $t6, $f18
    nop
    mtc1 $t6, $f6
    nop
    cvt.s.w $f8, $f6
    div.s $f10, $f8, $f14
    mtc1 $s1, $f8
    cvt.d.s $f16, $f10
    cvt.s.w $f10, $f8
    sub.d $f18, $f4, $f16
    cvt.s.d $f2, $f18
    mul.s $f4, $f2, $f10
    swc1 $f2, 0x44($sp)
    lw $v0, 0x24($s0)
    lwc1 $f6, 0x20($v0)
    add.s $f12, $f6, $f4
    trunc.w.s $f16, $f12
    mfc1 $t1, $f16
    nop
    mtc1 $t1, $f18
    nop
    cvt.s.w $f8, $f18
    sub.s $f10, $f12, $f8
    swc1 $f10, 0x20($v0)
    lw $t9, 0x18($s0)
    lw $t8, 0x4($s0)
    lw $t7, 0x18($a0)
    sw $t1, 0x2C($sp)
    subu $t4, $t8, $t9
    subu $t5, $zero, $t4
    sll $t6, $t5, 1
    addu $t0, $t7, $t6
    andi $v1, $t0, 0x7
    lw $t9, 0x70($sp)
    sra $t8, $v1, 1
    sll $t3, $t8, 1
    subu $a1, $t0, $t3
    sw $t3, 0x28($sp)
    move $v1, $t8
    addu $a3, $t1, $t8
    jal func_800B0258
     sw $t9, 0x10($sp)
    lw $t3, 0x28($sp)
    lui $at, 0x800                       # 0x08000000
    addiu $t6, $v0, 0x8
    addiu $t4, $t3, 0x280
    andi $t5, $t4, 0xFFFF
    or $t7, $t5, $at
    sw $t7, 0x0($v0)
    lw $t8, 0x68($sp)
    sll $t4, $s1, 1
    andi $t5, $t4, 0xFFFF
    sll $t9, $t8, 16
    or $t7, $t9, $t5
    sw $t7, 0x4($v0)
    lui $at, 0x4700                      # 32768f
    mtc1 $at, $f4
    lwc1 $f6, 0x44($sp)
    sw $t6, 0x30($sp)
    lw $t5, 0x24($s0)
    mul.s $f16, $f6, $f4
    lui $at, 0x500                       # 0x05000000
    lw $t7, 0x24($t5)
    addiu $v1, $v0, 0x10
    andi $t6, $t7, 0xFF
    sll $t8, $t6, 16
    trunc.w.s $f18, $f16
    mfc1 $t4, $f18
    nop
    andi $t9, $t4, 0xFFFF
    or $t4, $t8, $at
    or $t5, $t4, $t9
    sw $t5, 0x8($v0)
    lw $t7, 0x24($s0)
    lw $a0, 0x14($t7)
    jal osVirtualToPhysical
     sw $v1, 0x5C($sp)
    lw $t6, 0x30($sp)
    lw $t1, 0x2C($sp)
    lw $v1, 0x5C($sp)
    sw $v0, 0x4($t6)
    lw $t8, 0x24($s0)
    sw $zero, 0x24($t8)
    lw $t4, 0x18($s0)
    addu $t9, $t4, $t1
    subu $t5, $t9, $s1
    b 2f
     sw $t5, 0x18($s0)
1:
    lw $t6, 0x4($s0)
    lw $t7, 0x18($t2)
    lw $t9, 0x70($sp)
    subu $t8, $zero, $t6
    sll $t4, $t8, 1
    move $a0, $t2
    lw $a2, 0x68($sp)
    move $a3, $s1
    addu $a1, $t7, $t4
    jal func_800B0258
     sw $t9, 0x10($sp)
    move $v1, $v0
2:
    lw $ra, 0x24($sp)
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    addiu $sp, $sp, 0x60
    jr $ra
     move $v0, $v1

# @library 800B0608 func_800B0608
# @table 800E1ED0 func_800B0608_table
.section .text.func_800B0608, "ax", @progbits
.globl func_800B0608
func_800B0608:
    addiu $v1, $a1, -0x2
    addiu $sp, $sp, -0x18
    andi $t6, $v1, 0x7
    sw $ra, 0x14($sp)
    sltiu $at, $t6, 0x8
    move $a3, $a0
    beq $at, $zero, 18f
     lw $t0, 0x0($a2)
    sll $t6, $t6, 2
    lui $at, %hi(func_800B0608_table)
    addu $at, $at, $t6
    lw $t6, %lo(func_800B0608_table)($at)
    jr $t6
     nop
1:
    li $at, -0x8
    and $t7, $t0, $at
    lw $t8, 0x20($a3)
    bgez $v1, 2f
     sra $t9, $v1, 3
    addiu $at, $v1, 0x7
    sra $t9, $at, 3
2:
    sll $t1, $t9, 2
    addu $t1, $t1, $t9
    sll $t1, $t1, 3
    addu $t2, $t8, $t1
    b 18f
     sw $t7, 0x0($t2)
3:
    li $at, -0x8
    and $t3, $t0, $at
    lw $t4, 0x20($a3)
    bgez $v1, 4f
     sra $t5, $v1, 3
    addiu $at, $v1, 0x7
    sra $t5, $at, 3
4:
    sll $t6, $t5, 2
    addu $t6, $t6, $t5
    sll $t6, $t6, 3
    addu $t9, $t4, $t6
    b 18f
     sw $t3, 0x4($t9)
5:
    lw $t8, 0x20($a3)
    bgez $v1, 6f
     sra $t1, $v1, 3
    addiu $at, $v1, 0x7
    sra $t1, $at, 3
6:
    sll $t7, $t1, 2
    addu $t7, $t7, $t1
    sll $t7, $t7, 3
    addu $t2, $t8, $t7
    b 18f
     sh $t0, 0x8($t2)
7:
    lw $t5, 0x20($a3)
    bgez $v1, 8f
     sra $t4, $v1, 3
    addiu $at, $v1, 0x7
    sra $t4, $at, 3
8:
    sll $t6, $t4, 2
    addu $t6, $t6, $t4
    sll $t6, $t6, 3
    addu $t3, $t5, $t6
    b 18f
     sh $t0, 0xA($t3)
9:
    lw $t9, 0x20($a3)
    bgez $v1, 10f
     sra $t1, $v1, 3
    addiu $at, $v1, 0x7
    sra $t1, $at, 3
10:
    sll $t8, $t1, 2
    addu $t8, $t8, $t1
    sll $t8, $t8, 3
    addu $t7, $t9, $t8
    b 18f
     sh $t0, 0xC($t7)
11:
    mtc1 $t0, $f4
    lui $at, 0x447A                      # 1000f
    mtc1 $at, $f8
    cvt.s.w $f6, $f4
    lui $t2, %hi(D_800E0060)
    lw $t2, %lo(D_800E0060)($t2)
    lw $t5, 0x20($a3)
    lw $t4, 0x44($t2)
    div.s $f10, $f6, $f8
    mtc1 $t4, $f18
    nop
    cvt.d.w $f4, $f18
    cvt.d.s $f0, $f10
    add.d $f16, $f0, $f0
    div.d $f6, $f16, $f4
    cvt.s.d $f8, $f6
    bgez $v1, 12f
     sra $t6, $v1, 3
    addiu $at, $v1, 0x7
    sra $t6, $at, 3
12:
    sll $t3, $t6, 2
    addu $t3, $t3, $t6
    sll $t3, $t3, 3
    addu $t1, $t5, $t3
    b 18f
     swc1 $f8, 0x10($t1)
13:
    lw $t9, 0x20($a3)
    bgez $v1, 14f
     sra $t8, $v1, 3
    addiu $at, $v1, 0x7
    sra $t8, $at, 3
14:
    sll $t7, $t8, 2
    addu $t7, $t7, $t8
    sll $t7, $t7, 3
    addu $v0, $t9, $t7
    lw $t2, 0x4($v0)
    lw $t4, 0x0($v0)
    mtc1 $t0, $f4
    lui $at, 0x41F0                      # 0x41F00000
    subu $t6, $t2, $t4
    mtc1 $t6, $f10
    cvt.s.w $f6, $f4
    bgez $t6, 15f
     cvt.d.w $f18, $f10
    mtc1 $at, $f17
    mtc1 $zero, $f16
    nop
    add.d $f18, $f18, $f16
15:
    lui $at, %hi(D_800E1EF0)
    ldc1 $f10, %lo(D_800E1EF0)($at)
    cvt.d.s $f8, $f6
    div.d $f16, $f8, $f10
    mul.d $f4, $f18, $f16
    cvt.s.d $f6, $f4
    b 18f
     swc1 $f6, 0x1C($v0)
16:
    bgez $v1, 17f
     sra $v0, $v1, 3
    addiu $at, $v1, 0x7
    sra $v0, $at, 3
17:
    lw $t3, 0x20($a3)
    sll $t5, $v0, 2
    addu $t5, $t5, $v0
    sll $t5, $t5, 3
    addu $t1, $t3, $t5
    lw $a1, 0x20($t1)
    beql $a1, $zero, 19f
     lw $ra, 0x14($sp)
    sh $t0, 0x0($a1)
    lw $t8, 0x20($a3)
    addu $t9, $t8, $t5
    jal func_800AC340
     lw $a0, 0x20($t9)
18:
    lw $ra, 0x14($sp)
19:
    addiu $sp, $sp, 0x18
    move $v0, $zero
    jr $ra
     nop
.section .rodata.func_800B0608_table, "a", @progbits
func_800B0608_table:
    .word 1b
    .word 3b
    .word 7b
    .word 5b
    .word 9b
    .word 11b
    .word 13b
    .word 16b

# @library 800B0864 func_800B0864
.section .text.func_800B0864, "ax", @progbits
.globl func_800B0864
func_800B0864:
    li $at, 0x1
    bne $a1, $at, 1f
     nop
    sw $a2, 0x0($a0)
1:
    jr $ra
     move $v0, $zero

# @library 800B087C func_800B087C
.section .text.func_800B087C, "ax", @progbits
.globl func_800B087C
func_800B087C:
    addiu $sp, $sp, -0xA8
    sw $s3, 0x2C($sp)
    move $s3, $a0
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lw $a0, 0x0($a0)
    lw $t6, 0xB8($sp)
    sw $zero, 0x80($sp)
    move $s6, $a2
    sw $t6, 0x10($sp)
    lw $t9, 0x4($a0)
    jalr $t9
     nop
    sll $s1, $s6, 1
    lui $t8, 0xC00                       # 0x0C00DA83
    lui $t2, 0x6C0                       # 0x06C006C0
    lui $t3, 0xC00                       # 0x0C005A82
    lui $t4, 0x800                       # 0x080006C0
    andi $t1, $s1, 0xFFFF
    lui $t7, 0x800                       # 0x08000000
    ori $t2, $t2, 0x6C0
    ori $t8, $t8, 0xDA83
    ori $t4, $t4, 0x6C0
    ori $t3, $t3, 0x5A82
    sw $t7, 0x0($v0)
    sw $t1, 0x4($v0)
    sw $t8, 0x8($v0)
    sw $t2, 0xC($v0)
    sw $t3, 0x10($v0)
    sw $t4, 0x14($v0)
    lw $a1, 0x18($s3)
    addiu $t5, $v0, 0x18
    move $s5, $zero
    li $s2, 0x140
    sw $t5, 0x10($sp)
    sw $t1, 0x48($sp)
    sw $s1, 0x50($sp)
    move $a0, $s3
    li $a2, 0x6C0
    jal func_800B00D0
     move $a3, $s6
    lw $v1, 0x80($sp)
    lui $t6, 0x200                       # 0x02000800
    ori $t6, $t6, 0x800
    sw $t6, 0x0($v0)
    sw $s1, 0x4($v0)
    lbu $t9, 0x24($s3)
    addiu $s0, $v0, 0x8
    move $s7, $zero
    blezl $t9, 10f
     lw $v1, 0x1C($s3)
    lw $v0, 0x18($s3)
1:
    lw $t7, 0x20($s3)
    sll $t8, $s7, 2
    addu $t8, $t8, $s7
    sll $t8, $t8, 3
    addu $s1, $t7, $t8
    lw $t2, 0x0($s1)
    lw $t5, 0x4($s1)
    move $a0, $s3
    subu $t3, $zero, $t2
    sll $t4, $t3, 1
    subu $t6, $zero, $t5
    addu $s4, $v0, $t4
    sll $t9, $t6, 1
    bne $s4, $v1, 2f
     addu $fp, $v0, $t9
    move $t7, $s2
    sll $s2, $s5, 16
    sll $s5, $t7, 16
    sra $t2, $s5, 16
    sra $t8, $s2, 16
    move $s2, $t8
    b 3f
     move $s5, $t2
2:
    move $a1, $s4
    move $a2, $s5
    move $a3, $s6
    jal func_800B0258
     sw $s0, 0x10($sp)
    move $s0, $v0
3:
    move $a0, $s3
    move $a1, $s1
    move $a2, $s2
    move $a3, $s6
    jal func_800B03E4
     sw $s0, 0x10($sp)
    lh $a0, 0x8($s1)
    move $s0, $v0
    lui $at, 0xC00                       # 0x0C000000
    beq $a0, $zero, 4f
     andi $t4, $a0, 0xFFFF
    sll $t9, $s5, 16
    andi $t7, $s2, 0xFFFF
    or $t8, $t9, $t7
    or $t5, $t4, $at
    sw $t5, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $t2, 0x24($s1)
    addiu $s0, $v0, 0x8
    bnel $t2, $zero, 5f
     lh $v1, 0xA($s1)
    lw $t3, 0x20($s1)
    move $a0, $s3
    move $a1, $fp
    bne $t3, $zero, 4f
     move $a2, $s2
    move $a3, $s6
    jal func_800B00D0
     sw $s0, 0x10($sp)
    move $s0, $v0
4:
    lh $v1, 0xA($s1)
5:
    move $v0, $s0
    lui $at, 0xC00                       # 0x0C000000
    beq $v1, $zero, 6f
     andi $t5, $v1, 0xFFFF
    sll $t7, $s2, 16
    andi $t8, $s5, 0xFFFF
    or $t2, $t7, $t8
    or $t6, $t5, $at
    sw $t6, 0x0($v0)
    sw $t2, 0x4($v0)
    addiu $s0, $s0, 0x8
    sw $s0, 0x10($sp)
    move $a0, $s3
    move $a1, $s4
    move $a2, $s5
    jal func_800B00D0
     move $a3, $s6
    move $s0, $v0
6:
    lw $a0, 0x20($s1)
    move $a1, $s2
    move $a2, $s6
    beql $a0, $zero, 7f
     lw $t3, 0x24($s1)
    jal func_800B0018
     move $a3, $s0
    move $s0, $v0
    lw $t3, 0x24($s1)
7:
    move $a0, $s3
    move $a1, $fp
    bne $t3, $zero, 8f
     move $a2, $s2
    move $a3, $s6
    jal func_800B00D0
     sw $s0, 0x10($sp)
    move $s0, $v0
8:
    lh $v1, 0xC($s1)
    addiu $s7, $s7, 0x1
    sll $t4, $s7, 16
    beq $v1, $zero, 9f
     sra $s7, $t4, 16
    move $v0, $s0
    andi $t5, $v1, 0xFFFF
    lui $at, 0xC00                       # 0x0C000000
    sll $t7, $s2, 16
    ori $t8, $t7, 0x800
    or $t6, $t5, $at
    sw $t6, 0x0($v0)
    sw $t8, 0x4($v0)
    addiu $s0, $s0, 0x8
9:
    lbu $t6, 0x24($s3)
    lw $t2, 0x4($s1)
    lw $v0, 0x18($s3)
    slt $at, $s7, $t6
    sll $t3, $t2, 1
    bne $at, $zero, 1b
     addu $v1, $v0, $t3
    lw $v1, 0x1C($s3)
10:
    lw $t9, 0x18($s3)
    lw $t7, 0x50($sp)
    lw $t3, 0x14($s3)
    sll $t2, $v1, 1
    addu $t8, $t9, $t7
    addu $t4, $t3, $t2
    sltu $at, $t4, $t8
    beq $at, $zero, 11f
     sw $t8, 0x18($s3)
    subu $t5, $t8, $t2
    sw $t5, 0x18($s3)
11:
    lui $t6, 0xA00                       # 0x0A000800
    ori $t6, $t6, 0x800
    move $v1, $s0
    sw $t6, 0x0($v1)
    lw $t9, 0x48($sp)
    lui $at, 0x6C0                       # 0x06C00000
    addiu $v0, $s0, 0x8
    or $t7, $t9, $at
    sw $t7, 0x4($v1)
    lw $ra, 0x44($sp)
    lw $fp, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0xA8

# @library 800B0BC0 func_800B0BC0
.section .text.func_800B0BC0, "ax", @progbits
.globl func_800B0BC0
func_800B0BC0:
    move $v0, $a0
    move $v1, $a1
    blez $a2, 3f
     move $a3, $zero
    andi $a1, $a2, 0x3
    beq $a1, $zero, 2f
     move $a0, $a1
1:
    lbu $t6, 0x0($v0)
    addiu $a3, $a3, 0x1
    addiu $v1, $v1, 0x1
    addiu $v0, $v0, 0x1
    bne $a0, $a3, 1b
     sb $t6, -0x1($v1)
    beq $a3, $a2, 3f
     nop
2:
    lbu $t7, 0x0($v0)
    addiu $a3, $a3, 0x4
    addiu $v1, $v1, 0x4
    sb $t7, -0x4($v1)
    lbu $t8, 0x1($v0)
    addiu $v0, $v0, 0x4
    sb $t8, -0x3($v1)
    lbu $t9, -0x2($v0)
    sb $t9, -0x2($v1)
    lbu $t0, -0x1($v0)
    bne $a3, $a2, 2b
     sb $t0, -0x1($v1)
3:
    jr $ra
     nop

# @library 800B0C40 func_800B0C40
.section .text.func_800B0C40, "ax", @progbits
.globl func_800B0C40
func_800B0C40:
    addiu $sp, $sp, -0x30
    sw $a0, 0x30($sp)
    sw $ra, 0x14($sp)
    sw $a2, 0x38($sp)
    sw $a3, 0x3C($sp)
    move $a0, $a2
    move $a1, $a3
    lw $a3, 0x44($sp)
    jal __ll_div
     lw $a2, 0x40($sp)
    sw $v0, 0x20($sp)
    sw $v1, 0x24($sp)
    lw $a0, 0x40($sp)
    lw $a1, 0x44($sp)
    move $a2, $v0
    jal __ll_mul
     move $a3, $v1
    lw $t6, 0x38($sp)
    lw $t7, 0x3C($sp)
    lw $t0, 0x20($sp)
    subu $t8, $t6, $v0
    sltu $at, $t7, $v1
    subu $t8, $t8, $at
    subu $t9, $t7, $v1
    sw $t9, 0x2C($sp)
    sw $t8, 0x28($sp)
    bgtz $t0, 3f
     lw $t1, 0x24($sp)
    bltz $t0, 1f
     nop
    b 4f
     addiu $t0, $sp, 0x20
1:
    bltzl $t8, 4f
     addiu $t0, $sp, 0x20
    bgtz $t8, 2f
     addiu $t3, $t1, 0x1
    beql $t9, $zero, 4f
     addiu $t0, $sp, 0x20
2:
    lw $t4, 0x40($sp)
    lw $t5, 0x44($sp)
    sltiu $at, $t3, 0x1
    addu $t2, $t0, $at
    subu $t6, $t8, $t4
    sltu $at, $t9, $t5
    subu $t6, $t6, $at
    subu $t7, $t9, $t5
    sw $t2, 0x20($sp)
    sw $t3, 0x24($sp)
    sw $t7, 0x2C($sp)
    sw $t6, 0x28($sp)
3:
    addiu $t0, $sp, 0x20
4:
    lw $v0, 0x30($sp)
    lw $at, 0x0($t0)
    sw $at, 0x0($v0)
    lw $t3, 0x4($t0)
    sw $t3, 0x4($v0)
    lw $at, 0x8($t0)
    sw $at, 0x8($v0)
    lw $t3, 0xC($t0)
    sw $t3, 0xC($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @library 800B0D40 func_800B0D40
.section .text.func_800B0D40, "ax", @progbits
.globl func_800B0D40
func_800B0D40:
    div $zero, $a1, $a2
    mflo $v0
    addiu $sp, $sp, -0x8
    bne $a2, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $a2, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 2f
     nop
    break 6
2:
    multu $a2, $v0
    sw $v0, 0x0($sp)
    addiu $t7, $sp, 0x0
    mflo $t6
    subu $v1, $a1, $t6
    bgez $v0, 3f
     sw $v1, 0x4($sp)
    sw $v0, 0x0($sp)
    blez $v1, 3f
     sw $v1, 0x4($sp)
    addiu $v0, $v0, 0x1
    subu $v1, $v1, $a2
    sw $v1, 0x4($sp)
    sw $v0, 0x0($sp)
3:
    lw $at, 0x0($t7)
    move $v0, $a0
    sw $at, 0x0($a0)
    lw $t0, 0x4($t7)
    addiu $sp, $sp, 0x8
    jr $ra
     sw $t0, 0x4($a0)
