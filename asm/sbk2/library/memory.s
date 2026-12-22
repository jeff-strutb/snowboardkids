# Caches, address translation, copying, comparing and clearing.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 80076050 osInvalDCache
.section .text.osInvalDCache, "ax", @progbits
.globl osInvalDCache
osInvalDCache:
    blez $a1, 3f
     nop
    li $t3, 0x2000
    sltu $at, $a1, $t3
    beq $at, $zero, 4f
     nop
    addu $t0, $a0, $zero
    addu $t1, $a0, $a1
    sltu $at, $t0, $t1
    beq $at, $zero, 3f
     nop
    addiu $t1, $t1, -0x10
    andi $t2, $t0, 0xF
    beq $t2, $zero, 1f
     nop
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

# @library 80076100 osInvalICache
.section .text.osInvalICache, "ax", @progbits
.globl osInvalICache
osInvalICache:
    blez $a1, 2f
     nop
    li $t3, 0x4000
    sltu $at, $a1, $t3
    beq $at, $zero, 3f
     nop
    addu $t0, $a0, $zero
    addu $t1, $a0, $a1
    sltu $at, $t0, $t1
    beq $at, $zero, 2f
     nop
    addiu $t1, $t1, -0x20
    andi $t2, $t0, 0x1F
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

# @library 80076280 osWritebackDCacheAll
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

# @library 8007B610 bcopy
.section .text.bcopy, "ax", @progbits
.globl bcopy
bcopy:
    beq $a2, $zero, 4f
     addu $a3, $a1, $zero
    beq $a0, $a1, 4f
     nop
    slt $at, $a1, $a0
    bne $at, $zero, 1f
     nop
    add $v0, $a0, $a2
    slt $at, $a1, $v0
    beq $at, $zero, 1f
     nop
    b 11f
     nop
1:
    slti $at, $a2, 0x10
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
    sb $v0, 0x0($a1)
    bne $a0, $v1, 3b
     addiu $a1, $a1, 0x1
4:
    jr $ra
     addu $v0, $a3, $zero
5:
    beq $v0, $zero, 8f
     nop
    li $at, 0x1
    beq $v0, $at, 7f
     nop
    li $at, 0x2
    beq $v0, $at, 6f
     nop
    lb $v0, 0x0($a0)
    addiu $a0, $a0, 0x1
    sb $v0, 0x0($a1)
    addiu $a1, $a1, 0x1
    b 8f
     addiu $a2, $a2, -0x1
6:
    lh $v0, 0x0($a0)
    addiu $a0, $a0, 0x2
    sh $v0, 0x0($a1)
    addiu $a1, $a1, 0x2
    b 8f
     addiu $a2, $a2, -0x2
7:
    lb $v0, 0x0($a0)
    lh $v1, 0x1($a0)
    addiu $a0, $a0, 0x3
    sb $v0, 0x0($a1)
    sh $v1, 0x1($a1)
    addiu $a1, $a1, 0x3
    addiu $a2, $a2, -0x3
8:
    slti $at, $a2, 0x20
    bne $at, $zero, 9f
     nop
    lw $v0, 0x0($a0)
    lw $v1, 0x4($a0)
    lw $t0, 0x8($a0)
    lw $t1, 0xC($a0)
    lw $t2, 0x10($a0)
    lw $t3, 0x14($a0)
    lw $t4, 0x18($a0)
    lw $t5, 0x1C($a0)
    addiu $a0, $a0, 0x20
    sw $v0, 0x0($a1)
    sw $v1, 0x4($a1)
    sw $t0, 0x8($a1)
    sw $t1, 0xC($a1)
    sw $t2, 0x10($a1)
    sw $t3, 0x14($a1)
    sw $t4, 0x18($a1)
    sw $t5, 0x1C($a1)
    addiu $a1, $a1, 0x20
    b 8b
     addiu $a2, $a2, -0x20
9:
    slti $at, $a2, 0x10
    bne $at, $zero, 10f
     nop
    lw $v0, 0x0($a0)
    lw $v1, 0x4($a0)
    lw $t0, 0x8($a0)
    lw $t1, 0xC($a0)
    addiu $a0, $a0, 0x10
    sw $v0, 0x0($a1)
    sw $v1, 0x4($a1)
    sw $t0, 0x8($a1)
    sw $t1, 0xC($a1)
    addiu $a1, $a1, 0x10
    b 9b
     addiu $a2, $a2, -0x10
10:
    slti $at, $a2, 0x4
    bne $at, $zero, 2b
     nop
    lw $v0, 0x0($a0)
    addiu $a0, $a0, 0x4
    sw $v0, 0x0($a1)
    addiu $a1, $a1, 0x4
    b 10b
     addiu $a2, $a2, -0x4
11:
    add $a0, $a0, $a2
    add $a1, $a1, $a2
    slti $at, $a2, 0x10
    bne $at, $zero, 12f
     nop
    andi $v0, $a0, 0x3
    andi $v1, $a1, 0x3
    beq $v0, $v1, 14f
     nop
12:
    beq $a2, $zero, 4b
     nop
    addiu $a0, $a0, -0x1
    addiu $a1, $a1, -0x1
    subu $v1, $a0, $a2
13:
    lb $v0, 0x0($a0)
    addiu $a0, $a0, -0x1
    sb $v0, 0x0($a1)
    bne $a0, $v1, 13b
     addiu $a1, $a1, -0x1
    jr $ra
     addu $v0, $a3, $zero
14:
    beq $v0, $zero, 17f
     nop
    li $at, 0x3
    beq $v0, $at, 16f
     nop
    li $at, 0x2
    beq $v0, $at, 15f
     nop
    lb $v0, -0x1($a0)
    addiu $a0, $a0, -0x1
    sb $v0, -0x1($a1)
    addiu $a1, $a1, -0x1
    b 17f
     addiu $a2, $a2, -0x1
15:
    lh $v0, -0x2($a0)
    addiu $a0, $a0, -0x2
    sh $v0, -0x2($a1)
    addiu $a1, $a1, -0x2
    b 17f
     addiu $a2, $a2, -0x2
16:
    lb $v0, -0x1($a0)
    lh $v1, -0x3($a0)
    addiu $a0, $a0, -0x3
    sb $v0, -0x1($a1)
    sh $v1, -0x3($a1)
    addiu $a1, $a1, -0x3
    addiu $a2, $a2, -0x3
17:
    slti $at, $a2, 0x20
    bne $at, $zero, 18f
     nop
    lw $v0, -0x4($a0)
    lw $v1, -0x8($a0)
    lw $t0, -0xC($a0)
    lw $t1, -0x10($a0)
    lw $t2, -0x14($a0)
    lw $t3, -0x18($a0)
    lw $t4, -0x1C($a0)
    lw $t5, -0x20($a0)
    addiu $a0, $a0, -0x20
    sw $v0, -0x4($a1)
    sw $v1, -0x8($a1)
    sw $t0, -0xC($a1)
    sw $t1, -0x10($a1)
    sw $t2, -0x14($a1)
    sw $t3, -0x18($a1)
    sw $t4, -0x1C($a1)
    sw $t5, -0x20($a1)
    addiu $a1, $a1, -0x20
    b 17b
     addiu $a2, $a2, -0x20
18:
    slti $at, $a2, 0x10
    bne $at, $zero, 19f
     nop
    lw $v0, -0x4($a0)
    lw $v1, -0x8($a0)
    lw $t0, -0xC($a0)
    lw $t1, -0x10($a0)
    addiu $a0, $a0, -0x10
    sw $v0, -0x4($a1)
    sw $v1, -0x8($a1)
    sw $t0, -0xC($a1)
    sw $t1, -0x10($a1)
    addiu $a1, $a1, -0x10
    b 18b
     addiu $a2, $a2, -0x10
19:
    slti $at, $a2, 0x4
    bne $at, $zero, 12b
     nop
    lw $v0, -0x4($a0)
    addiu $a0, $a0, -0x4
    sw $v0, -0x4($a1)
    addiu $a1, $a1, -0x4
    b 19b
     addiu $a2, $a2, -0x4

# @library 8007B930 bzero
.section .text.bzero, "ax", @progbits
.globl bzero
bzero:
    subu $v1, $zero, $a0
    slti $at, $a1, 0xC
    bne $at, $zero, 5f
     nop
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
    sw $zero, 0x0($a0)
    sw $zero, 0x4($a0)
    sw $zero, 0x8($a0)
    sw $zero, 0xC($a0)
    addiu $a0, $a0, 0x20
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

# @library 8007BA2C memcpy
.section .text.memcpy, "ax", @progbits
.globl memcpy
memcpy:
    beq $a2, $zero, 2f
     addu $v1, $a0, $zero
1:
    lbu $v0, 0x0($a1)
    addiu $a1, $a1, 0x1
    addiu $a2, $a2, -0x1
    sb $v0, 0x0($v1)
    bne $a2, $zero, 1b
     addiu $v1, $v1, 0x1
2:
    jr $ra
     addu $v0, $a0, $zero

# @library 8007F320 __osProbeTLB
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

# @library 8007F400 osUnmapTLBAll
.section .text.osUnmapTLBAll, "ax", @progbits
.globl osUnmapTLBAll
osUnmapTLBAll:
    mfc0 $t0, $10                        # EntryHi
    li $t1, 0x1E
    lui $t2, 0x8000                      # 0x80000000
    mtc0 $t2, $10                        # EntryHi
    mtc0 $zero, $2                       # EntryLo0
    mtc0 $zero, $3                       # EntryLo1
1:
    mtc0 $t1, $0                         # Index
    nop
    tlbwi
    nop
    nop
    addi $t1, $t1, -0x1
    bgez $t1, 1b
     nop
    mtc0 $t0, $10                        # EntryHi
    jr $ra
     nop

# @library 8007F450 osWritebackDCache
.section .text.osWritebackDCache, "ax", @progbits
.globl osWritebackDCache
osWritebackDCache:
    blez $a1, 2f
     nop
    li $t3, 0x2000
    sltu $at, $a1, $t3
    beq $at, $zero, 3f
     nop
    addu $t0, $a0, $zero
    addu $t1, $a0, $a1
    sltu $at, $t0, $t1
    beq $at, $zero, 2f
     nop
    addiu $t1, $t1, -0x10
    andi $t2, $t0, 0xF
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

# @library 8007F4D0 osMapTLBRdb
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

# @library 80083280 bcmp
.section .text.bcmp, "ax", @progbits
.globl bcmp
bcmp:
    xor $v0, $a0, $a1
    slti $at, $a2, 0x10
    bne $at, $zero, 7f
     nop
    andi $v0, $v0, 0x3
    bne $v0, $zero, 3f
     subu $t8, $zero, $a0
    andi $t8, $t8, 0x3
    beq $t8, $zero, 1f
     subu $a2, $a2, $t8
    addu $v0, $v1, $zero
    lwl $v0, 0x0($a0)
    lwl $v1, 0x0($a1)
    addu $a0, $a0, $t8
    bne $v0, $v1, 10f
     addu $a1, $a1, $t8
1:
    li $at, -0x4
    and $a3, $a2, $at
    beq $a3, $zero, 7f
     subu $a2, $a2, $a3
    addu $a3, $a3, $a0
2:
    lw $v0, 0x0($a0)
    lw $v1, 0x0($a1)
    addiu $a0, $a0, 0x4
    bne $v0, $v1, 10f
     addiu $a1, $a1, 0x4
    bne $a0, $a3, 2b
     nop
    b 7f
     nop
3:
    subu $a3, $zero, $a1
    andi $a3, $a3, 0x3
    beq $a3, $zero, 5f
     subu $a2, $a2, $a3
    addu $a3, $a3, $a0
4:
    lbu $v0, 0x0($a0)
    lbu $v1, 0x0($a1)
    addiu $a0, $a0, 0x1
    bne $v0, $v1, 10f
     addiu $a1, $a1, 0x1
    bne $a0, $a3, 4b
     nop
5:
    li $at, -0x4
    and $a3, $a2, $at
    beq $a3, $zero, 7f
     subu $a2, $a2, $a3
    addu $a3, $a3, $a0
6:
    lwl $v0, 0x0($a0)
    lwr $v0, 0x3($a0)
    lw $v1, 0x0($a1)
    addiu $a0, $a0, 0x4
    bne $v0, $v1, 10f
     addiu $a1, $a1, 0x4
    bne $a0, $a3, 6b
     nop
7:
    blez $a2, 9f
     addu $a3, $a2, $a0
8:
    lbu $v0, 0x0($a0)
    lbu $v1, 0x0($a1)
    addiu $a0, $a0, 0x1
    bne $v0, $v1, 10f
     addiu $a1, $a1, 0x1
    bne $a0, $a3, 8b
     nop
9:
    jr $ra
     addu $v0, $zero, $zero
10:
    jr $ra
     li $v0, 0x1
