# Caches, address translation, copying and clearing.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 800A3880 osWritebackDCache
.section .text.osWritebackDCache, "ax", @progbits
.globl osWritebackDCache
osWritebackDCache:
    blez $a1, 2f
     nop
    li $t3, 0x2000
    sltu $at, $a1, $t3
    beq $at, $zero, 3f
     nop
    move $t0, $a0
    addu $t1, $a0, $a1
    sltu $at, $t0, $t1
    beq $at, $zero, 2f
     nop
    andi $t2, $t0, 0xF
    addiu $t1, $t1, -0x10
    subu $t0, $t0, $t2
1:
    cache 0x19, 0x0($t0)
    sltu $at, $t0, $t1
    bne $at, $zero, 1b
     addiu $t0, $t0, 0x10
2:
    jr $ra
     nop
3:
    lui $t0, 0x8000                      # 0x80000000
    addu $t1, $t0, $t3
    addiu $t1, $t1, -0x10
4:
    cache 0x1, 0x0($t0)
    sltu $at, $t0, $t1
    bne $at, $zero, 4b
     addiu $t0, $t0, 0x10
    jr $ra
     nop

# @library 800A4220 osInvalDCache
.section .text.osInvalDCache, "ax", @progbits
.globl osInvalDCache
osInvalDCache:
    blez $a1, 3f
     nop
    li $t3, 0x2000
    sltu $at, $a1, $t3
    beq $at, $zero, 4f
     nop
    move $t0, $a0
    addu $t1, $a0, $a1
    sltu $at, $t0, $t1
    beq $at, $zero, 3f
     nop
    andi $t2, $t0, 0xF
    beq $t2, $zero, 1f
     addiu $t1, $t1, -0x10
    subu $t0, $t0, $t2
    cache 0x15, 0x0($t0)
    sltu $at, $t0, $t1
    beq $at, $zero, 3f
     nop
    addiu $t0, $t0, 0x10
1:
    andi $t2, $t1, 0xF
    beq $t2, $zero, 2f
     nop
    subu $t1, $t1, $t2
    cache 0x15, 0x10($t1)
    sltu $at, $t1, $t0
    bne $at, $zero, 3f
     nop
2:
    cache 0x11, 0x0($t0)
    sltu $at, $t0, $t1
    bne $at, $zero, 2b
     addiu $t0, $t0, 0x10
3:
    jr $ra
     nop
4:
    lui $t0, 0x8000                      # 0x80000000
    addu $t1, $t0, $t3
    addiu $t1, $t1, -0x10
5:
    cache 0x1, 0x0($t0)
    sltu $at, $t0, $t1
    bne $at, $zero, 5b
     addiu $t0, $t0, 0x10
    jr $ra
     nop

# @library 800A49E0 osWritebackDCacheAll
.section .text.osWritebackDCacheAll, "ax", @progbits
.globl osWritebackDCacheAll
osWritebackDCacheAll:
    lui $t0, 0x8000                      # 0x80000000
    li $t2, 0x2000
    addu $t1, $t0, $t2
    addiu $t1, $t1, -0x10
1:
    cache 0x1, 0x0($t0)
    sltu $at, $t0, $t1
    bne $at, $zero, 1b
     addiu $t0, $t0, 0x10
    jr $ra
     nop

# @library 800A9F70 memcpy
.section .text.memcpy, "ax", @progbits
.globl memcpy
memcpy:
    move $v0, $a0
    beq $a2, $zero, 2f
     move $v1, $a1
1:
    lbu $t6, 0x0($v1)
    addiu $a2, $a2, -0x1
    addiu $v0, $v0, 0x1
    addiu $v1, $v1, 0x1
    bne $a2, $zero, 1b
     sb $t6, -0x1($v0)
2:
    jr $ra
     move $v0, $a0

# @library 800AA4C0 osInvalICache
.section .text.osInvalICache, "ax", @progbits
.globl osInvalICache
osInvalICache:
    blez $a1, 2f
     nop
    li $t3, 0x4000
    sltu $at, $a1, $t3
    beq $at, $zero, 3f
     nop
    move $t0, $a0
    addu $t1, $a0, $a1
    sltu $at, $t0, $t1
    beq $at, $zero, 2f
     nop
    andi $t2, $t0, 0x1F
    addiu $t1, $t1, -0x20
    subu $t0, $t0, $t2
1:
    cache 0x10, 0x0($t0)
    sltu $at, $t0, $t1
    bne $at, $zero, 1b
     addiu $t0, $t0, 0x20
2:
    jr $ra
     nop
3:
    lui $t0, 0x8000                      # 0x80000000
    addu $t1, $t0, $t3
    addiu $t1, $t1, -0x20
4:
    cache 0x0, 0x0($t0)
    sltu $at, $t0, $t1
    bne $at, $zero, 4b
     addiu $t0, $t0, 0x20
    jr $ra
     nop

# @library 800AA540 osMapTLBRdb
.section .text.osMapTLBRdb, "ax", @progbits
.globl osMapTLBRdb
osMapTLBRdb:
    mfc0 $t0, $10                        # EntryHi
    li $t1, 0x1F
    mtc0 $t1, $0                         # Index
    mtc0 $zero, $5                       # PageMask
    li $t2, 0x17
    lui $t1, 0xC000                      # 0xC0000000
    mtc0 $t1, $10                        # EntryHi
    lui $t1, 0x8000                      # 0x80000000
    srl $t3, $t1, 6
    or $t3, $t3, $t2
    mtc0 $t3, $2                         # EntryLo0
    li $t1, 0x1
    mtc0 $t1, $3                         # EntryLo1
    nop
    tlbwi
    nop
    nop
    nop
    nop
    mtc0 $t0, $10                        # EntryHi
    jr $ra
     nop

# @library 800AA600 bzero
.section .text.bzero, "ax", @progbits
.globl bzero
bzero:
    slti $at, $a1, 0xC
    bne $at, $zero, 5f
     subu $v1, $zero, $a0
    andi $v1, $v1, 0x3
    beq $v1, $zero, 1f
     subu $a1, $a1, $v1
    swl $zero, 0x0($a0)
    addu $a0, $a0, $v1
1:
    li $at, -0x20
    and $a3, $a1, $at
    beq $a3, $zero, 3f
     subu $a1, $a1, $a3
    addu $a3, $a3, $a0
2:
    addiu $a0, $a0, 0x20
    sw $zero, -0x20($a0)
    sw $zero, -0x1C($a0)
    sw $zero, -0x18($a0)
    sw $zero, -0x14($a0)
    sw $zero, -0x10($a0)
    sw $zero, -0xC($a0)
    sw $zero, -0x8($a0)
    bne $a0, $a3, 2b
     sw $zero, -0x4($a0)
3:
    li $at, -0x4
    and $a3, $a1, $at
    beq $a3, $zero, 5f
     subu $a1, $a1, $a3
    addu $a3, $a3, $a0
4:
    addiu $a0, $a0, 0x4
    bne $a0, $a3, 4b
     sw $zero, -0x4($a0)
5:
    blez $a1, 7f
     nop
    addu $a1, $a1, $a0
6:
    addiu $a0, $a0, 0x1
    bne $a0, $a1, 6b
     sb $zero, -0x1($a0)
7:
    jr $ra
     nop

# @library 800ABB50 bcopy
.section .text.bcopy, "ax", @progbits
.globl bcopy
bcopy:
    beq $a2, $zero, 4f
     move $a3, $a1
    beq $a0, $a1, 4f
     slt $at, $a1, $a0
    bnel $at, $zero, 1f
     slti $at, $a2, 0x10
    add $v0, $a0, $a2
    slt $at, $a1, $v0
    beql $at, $zero, 1f
     slti $at, $a2, 0x10
    b 13f
     slti $at, $a2, 0x10
    slti $at, $a2, 0x10
1:
    bne $at, $zero, 2f
     nop
    andi $v0, $a0, 0x3
    andi $v1, $a1, 0x3
    beq $v0, $v1, 5f
     nop
2:
    beq $a2, $zero, 4f
     nop
    addu $v1, $a0, $a2
3:
    lb $v0, 0x0($a0)
    addiu $a0, $a0, 0x1
    addiu $a1, $a1, 0x1
    bne $a0, $v1, 3b
     sb $v0, -0x1($a1)
4:
    jr $ra
     move $v0, $a3
5:
    beq $v0, $zero, 8f
     li $at, 0x1
    beq $v0, $at, 7f
     li $at, 0x2
    beql $v0, $at, 6f
     lh $v0, 0x0($a0)
    lb $v0, 0x0($a0)
    addiu $a0, $a0, 0x1
    addiu $a1, $a1, 0x1
    addiu $a2, $a2, -0x1
    b 8f
     sb $v0, -0x1($a1)
    lh $v0, 0x0($a0)
6:
    addiu $a0, $a0, 0x2
    addiu $a1, $a1, 0x2
    addiu $a2, $a2, -0x2
    b 8f
     sh $v0, -0x2($a1)
7:
    lb $v0, 0x0($a0)
    lh $v1, 0x1($a0)
    addiu $a0, $a0, 0x3
    addiu $a1, $a1, 0x3
    addiu $a2, $a2, -0x3
    sb $v0, -0x3($a1)
    sh $v1, -0x2($a1)
8:
    slti $at, $a2, 0x20
    bnel $at, $zero, 10f
     slti $at, $a2, 0x10
    lw $v0, 0x0($a0)
    lw $v1, 0x4($a0)
    lw $t0, 0x8($a0)
    lw $t1, 0xC($a0)
    lw $t2, 0x10($a0)
    lw $t3, 0x14($a0)
    lw $t4, 0x18($a0)
    lw $t5, 0x1C($a0)
    addiu $a0, $a0, 0x20
    addiu $a1, $a1, 0x20
    addiu $a2, $a2, -0x20
    sw $v0, -0x20($a1)
    sw $v1, -0x1C($a1)
    sw $t0, -0x18($a1)
    sw $t1, -0x14($a1)
    sw $t2, -0x10($a1)
    sw $t3, -0xC($a1)
    sw $t4, -0x8($a1)
    b 8b
     sw $t5, -0x4($a1)
9:
    slti $at, $a2, 0x10
10:
    bnel $at, $zero, 12f
     slti $at, $a2, 0x4
    lw $v0, 0x0($a0)
    lw $v1, 0x4($a0)
    lw $t0, 0x8($a0)
    lw $t1, 0xC($a0)
    addiu $a0, $a0, 0x10
    addiu $a1, $a1, 0x10
    addiu $a2, $a2, -0x10
    sw $v0, -0x10($a1)
    sw $v1, -0xC($a1)
    sw $t0, -0x8($a1)
    b 9b
     sw $t1, -0x4($a1)
11:
    slti $at, $a2, 0x4
12:
    bne $at, $zero, 2b
     nop
    lw $v0, 0x0($a0)
    addiu $a0, $a0, 0x4
    addiu $a1, $a1, 0x4
    addiu $a2, $a2, -0x4
    b 11b
     sw $v0, -0x4($a1)
    slti $at, $a2, 0x10
13:
    add $a0, $a0, $a2
    bne $at, $zero, 14f
     add $a1, $a1, $a2
    andi $v0, $a0, 0x3
    andi $v1, $a1, 0x3
    beq $v0, $v1, 16f
     nop
14:
    beq $a2, $zero, 4b
     nop
    addiu $a0, $a0, -0x1
    addiu $a1, $a1, -0x1
    subu $v1, $a0, $a2
15:
    lb $v0, 0x0($a0)
    addiu $a0, $a0, -0x1
    addiu $a1, $a1, -0x1
    bne $a0, $v1, 15b
     sb $v0, 0x1($a1)
    jr $ra
     move $v0, $a3
16:
    beq $v0, $zero, 19f
     li $at, 0x3
    beq $v0, $at, 18f
     li $at, 0x2
    beql $v0, $at, 17f
     lh $v0, -0x2($a0)
    lb $v0, -0x1($a0)
    addiu $a0, $a0, -0x1
    addiu $a1, $a1, -0x1
    addiu $a2, $a2, -0x1
    b 19f
     sb $v0, 0x0($a1)
    lh $v0, -0x2($a0)
17:
    addiu $a0, $a0, -0x2
    addiu $a1, $a1, -0x2
    addiu $a2, $a2, -0x2
    b 19f
     sh $v0, 0x0($a1)
18:
    lb $v0, -0x1($a0)
    lh $v1, -0x3($a0)
    addiu $a0, $a0, -0x3
    addiu $a1, $a1, -0x3
    addiu $a2, $a2, -0x3
    sb $v0, 0x2($a1)
    sh $v1, 0x0($a1)
19:
    slti $at, $a2, 0x20
    bnel $at, $zero, 21f
     slti $at, $a2, 0x10
    lw $v0, -0x4($a0)
    lw $v1, -0x8($a0)
    lw $t0, -0xC($a0)
    lw $t1, -0x10($a0)
    lw $t2, -0x14($a0)
    lw $t3, -0x18($a0)
    lw $t4, -0x1C($a0)
    lw $t5, -0x20($a0)
    addiu $a0, $a0, -0x20
    addiu $a1, $a1, -0x20
    addiu $a2, $a2, -0x20
    sw $v0, 0x1C($a1)
    sw $v1, 0x18($a1)
    sw $t0, 0x14($a1)
    sw $t1, 0x10($a1)
    sw $t2, 0xC($a1)
    sw $t3, 0x8($a1)
    sw $t4, 0x4($a1)
    b 19b
     sw $t5, 0x0($a1)
20:
    slti $at, $a2, 0x10
21:
    bnel $at, $zero, 23f
     slti $at, $a2, 0x4
    lw $v0, -0x4($a0)
    lw $v1, -0x8($a0)
    lw $t0, -0xC($a0)
    lw $t1, -0x10($a0)
    addiu $a0, $a0, -0x10
    addiu $a1, $a1, -0x10
    addiu $a2, $a2, -0x10
    sw $v0, 0xC($a1)
    sw $v1, 0x8($a1)
    sw $t0, 0x4($a1)
    b 20b
     sw $t1, 0x0($a1)
22:
    slti $at, $a2, 0x4
23:
    bne $at, $zero, 14b
     nop
    lw $v0, -0x4($a0)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, -0x4
    addiu $a2, $a2, -0x4
    b 22b
     sw $v0, 0x0($a1)

# @library 800ABF90 __osProbeTLB
.section .text.__osProbeTLB, "ax", @progbits
.globl __osProbeTLB
__osProbeTLB:
    mfc0 $t0, $10                        # EntryHi
    andi $t1, $t0, 0xFF
    li $at, -0x2000
    and $t2, $a0, $at
    or $t1, $t1, $t2
    mtc0 $t1, $10                        # EntryHi
    nop
    nop
    nop
    tlbp
    nop
    nop
    mfc0 $t3, $0                         # Index
    lui $at, 0x8000                      # 0x80000000
    and $t3, $t3, $at
    bne $t3, $zero, 3f
     nop
    tlbr
    nop
    nop
    nop
    mfc0 $t3, $5                         # PageMask
    addi $t3, $t3, 0x2000
    srl $t3, $t3, 1
    and $t4, $t3, $a0
    bne $t4, $zero, 1f
     addi $t3, $t3, -0x1
    mfc0 $v0, $2                         # EntryLo0
    b 2f
     nop
1:
    mfc0 $v0, $3                         # EntryLo1
2:
    andi $t5, $v0, 0x2
    beq $t5, $zero, 3f
     nop
    lui $at, 0x3FFF                      # 0x3FFFFFC0
    ori $at, $at, 0xFFC0
    and $v0, $v0, $at
    sll $v0, $v0, 6
    and $t5, $a0, $t3
    add $v0, $v0, $t5
    b 4f
     nop
3:
    li $v0, -0x1
4:
    mtc0 $t0, $10                        # EntryHi
    jr $ra
     nop
