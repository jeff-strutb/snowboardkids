# Controllers, their paks and the serial interface.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 8007AF90 osContInit
.section .text.osContInit, "ax", @progbits
.globl osContInit
osContInit:
    lui $v0, %hi(D_8009BE00)
    lw $v0, %lo(D_8009BE00)($v0)
    addiu $sp, $sp, -0x80
    sw $s4, 0x70($sp)
    addu $s4, $a0, $zero
    sw $s5, 0x74($sp)
    addu $s5, $a1, $zero
    sw $s6, 0x78($sp)
    addu $s6, $a2, $zero
    sw $ra, 0x7C($sp)
    sw $s3, 0x6C($sp)
    sw $s2, 0x68($sp)
    sw $s1, 0x64($sp)
    beq $v0, $zero, 1f
     sw $s0, 0x60($sp)
    j 4f
     addu $v0, $zero, $zero
1:
    li $v0, 0x1
    lui $at, %hi(D_8009BE00)
    jal osGetTime
     sw $v0, %lo(D_8009BE00)($at)
    addu $s2, $v0, $zero
    addu $s3, $v1, $zero
    bnel $s2, $zero, 3f
     li $v0, 0x4
    bne $s2, $zero, 2f
     addiu $s1, $sp, 0x40
    lui $v0, 0x165                       # 0x0165A0BB
    ori $v0, $v0, 0xA0BB
    sltu $v0, $v0, $s3
    bne $v0, $zero, 3f
     li $v0, 0x4
    addiu $s1, $sp, 0x40
2:
    addu $a0, $s1, $zero
    addiu $s0, $sp, 0x58
    addu $a1, $s0, $zero
    jal osCreateMesgQueue
     li $a2, 0x1
    addu $t0, $zero, $zero
    addu $t1, $zero, $zero
    addiu $a0, $sp, 0x20
    li $a2, 0x0
    lui $a3, 0x165                       # 0x0165A0BC
    ori $a3, $a3, 0xA0BC
    sltu $v0, $a3, $s3
    subu $a3, $a3, $s3
    subu $a2, $a2, $s2
    subu $a2, $a2, $v0
    sw $t0, 0x10($sp)
    sw $t1, 0x14($sp)
    sw $s1, 0x18($sp)
    jal osSetTimer
     sw $s0, 0x1C($sp)
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    jal osRecvMesg
     li $a2, 0x1
    li $v0, 0x4
3:
    lui $at, %hi(D_800AB09C)
    sb $v0, %lo(D_800AB09C)($at)
    jal __osPackRequestData
     addu $a0, $zero, $zero
    li $a0, 0x1
    lui $s1, %hi(D_800A8CD0)
    addiu $s1, $s1, %lo(D_800A8CD0)
    jal __osSiRawStartDma
     addu $a1, $s1, $zero
    addu $a0, $s4, $zero
    addiu $s0, $sp, 0x58
    addu $a1, $s0, $zero
    jal osRecvMesg
     li $a2, 0x1
    addu $a0, $zero, $zero
    jal __osSiRawStartDma
     addu $a1, $s1, $zero
    addu $a0, $s4, $zero
    addu $a1, $s0, $zero
    li $a2, 0x1
    jal osRecvMesg
     addu $s0, $v0, $zero
    addu $a0, $s5, $zero
    jal __osContGetInitData
     addu $a1, $s6, $zero
    lui $at, %hi(D_800AB252)
    jal __osSiCreateAccessQueue
     sb $zero, %lo(D_800AB252)($at)
    lui $a0, %hi(D_800AFED8)
    addiu $a0, $a0, %lo(D_800AFED8)
    lui $a1, %hi(D_800AB254)
    addiu $a1, $a1, %lo(D_800AB254)
    jal osCreateMesgQueue
     li $a2, 0x1
    addu $v0, $s0, $zero
4:
    lw $ra, 0x7C($sp)
    lw $s6, 0x78($sp)
    lw $s5, 0x74($sp)
    lw $s4, 0x70($sp)
    lw $s3, 0x6C($sp)
    lw $s2, 0x68($sp)
    lw $s1, 0x64($sp)
    lw $s0, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @library 8007B12C __osContGetInitData
.section .text.__osContGetInitData, "ax", @progbits
.globl __osContGetInitData
__osContGetInitData:
    addiu $sp, $sp, -0x10
    addu $t3, $a0, $zero
    addu $t1, $a1, $zero
    addu $t2, $zero, $zero
    lui $v0, %hi(D_800AB09C)
    lbu $v0, %lo(D_800AB09C)($v0)
    lui $t0, %hi(D_800A8CD0)
    addiu $t0, $t0, %lo(D_800A8CD0)
    blez $v0, 3f
     addu $a3, $zero, $zero
    li $t4, 0x1
    addiu $a2, $a1, 0x2
1:
    lwl $v0, 0x0($t0)
    lwr $v0, 0x3($t0)
    lwl $v1, 0x4($t0)
    lwr $v1, 0x7($t0)
    swl $v0, 0x0($sp)
    swr $v0, 0x3($sp)
    swl $v1, 0x4($sp)
    swr $v1, 0x7($sp)
    lbu $v0, 0x2($sp)
    andi $v0, $v0, 0xC0
    srl $v0, $v0, 4
    bne $v0, $zero, 2f
     sb $v0, 0x1($a2)
    lbu $v0, 0x5($sp)
    lbu $v1, 0x4($sp)
    sll $v0, $v0, 8
    or $v1, $v1, $v0
    sh $v1, 0x0($t1)
    lbu $v1, 0x6($sp)
    sllv $v0, $t4, $a3
    or $t2, $t2, $v0
    sb $v1, 0x0($a2)
2:
    addiu $a3, $a3, 0x1
    addiu $t0, $t0, 0x8
    lui $v0, %hi(D_800AB09C)
    lbu $v0, %lo(D_800AB09C)($v0)
    addiu $a2, $a2, 0x4
    slt $v0, $a3, $v0
    bne $v0, $zero, 1b
     addiu $t1, $t1, 0x4
3:
    sb $t2, 0x0($t3)
    jr $ra
     addiu $sp, $sp, 0x10

# @library 8007B1E0 __osPackRequestData
.section .text.__osPackRequestData, "ax", @progbits
.globl __osPackRequestData
__osPackRequestData:
    addiu $sp, $sp, -0x10
    addu $a1, $a0, $zero
    li $a2, 0xE
    lui $v0, %hi(D_800A8D08)
    addiu $v0, $v0, %lo(D_800A8D08)
1:
    sw $zero, 0x0($v0)
    addiu $a2, $a2, -0x1
    bgez $a2, 1b
     addiu $v0, $v0, -0x4
    lui $v1, %hi(D_800A8D0C)
    addiu $v1, $v1, %lo(D_800A8D0C)
    addiu $a3, $v1, -0x3C
    lui $a0, %hi(D_800AB09C)
    lbu $a0, %lo(D_800AB09C)($a0)
    addu $a2, $zero, $zero
    li $v0, 0x1
    sw $v0, 0x0($v1)
    li $v1, 0xFF
    li $v0, 0x1
    sb $v0, 0x1($sp)
    li $v0, 0x3
    sb $v1, 0x0($sp)
    sb $v0, 0x2($sp)
    sb $a1, 0x3($sp)
    sb $v1, 0x4($sp)
    sb $v1, 0x5($sp)
    sb $v1, 0x6($sp)
    blez $a0, 3f
     sb $v1, 0x7($sp)
2:
    lwl $v0, 0x0($sp)
    lwr $v0, 0x3($sp)
    lwl $v1, 0x4($sp)
    lwr $v1, 0x7($sp)
    swl $v0, 0x0($a3)
    swr $v0, 0x3($a3)
    swl $v1, 0x4($a3)
    swr $v1, 0x7($a3)
    lui $v0, %hi(D_800AB09C)
    lbu $v0, %lo(D_800AB09C)($v0)
    addiu $a2, $a2, 0x1
    slt $v0, $a2, $v0
    bne $v0, $zero, 2b
     addiu $a3, $a3, 0x8
3:
    li $v0, 0xFE
    sb $v0, 0x0($a3)
    jr $ra
     addiu $sp, $sp, 0x10

# @library 8007C490 osContStartReadData
.section .text.osContStartReadData, "ax", @progbits
.globl osContStartReadData
osContStartReadData:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal __osSiGetAccess
     addu $s0, $a0, $zero
    lui $v1, %hi(D_800AB252)
    lbu $v1, %lo(D_800AB252)($v1)
    li $v0, 0x1
    beq $v1, $v0, 1f
     nop
    jal __osPackReadData
     nop
    lui $a1, %hi(D_800A8CD0)
    addiu $a1, $a1, %lo(D_800A8CD0)
    jal __osSiRawStartDma
     li $a0, 0x1
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    jal osRecvMesg
     li $a2, 0x1
1:
    lui $a1, %hi(D_800A8CD0)
    addiu $a1, $a1, %lo(D_800A8CD0)
    jal __osSiRawStartDma
     addu $a0, $zero, $zero
    li $v1, 0x1
    lui $at, %hi(D_800AB252)
    sb $v1, %lo(D_800AB252)($at)
    jal __osSiRelAccess
     addu $s0, $v0, $zero
    addu $v0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007C518 osContGetReadData
.section .text.osContGetReadData, "ax", @progbits
.globl osContGetReadData
osContGetReadData:
    addiu $sp, $sp, -0x10
    addu $t1, $a0, $zero
    lui $v0, %hi(D_800AB09C)
    lbu $v0, %lo(D_800AB09C)($v0)
    lui $t0, %hi(D_800A8CD0)
    addiu $t0, $t0, %lo(D_800A8CD0)
    blez $v0, 3f
     addu $a3, $zero, $zero
    addiu $a2, $a0, 0x3
1:
    lwl $v0, 0x0($t0)
    lwr $v0, 0x3($t0)
    lwl $v1, 0x4($t0)
    lwr $v1, 0x7($t0)
    swl $v0, 0x0($sp)
    swr $v0, 0x3($sp)
    swl $v1, 0x4($sp)
    swr $v1, 0x7($sp)
    lbu $v0, 0x2($sp)
    andi $v0, $v0, 0xC0
    srl $v0, $v0, 4
    bne $v0, $zero, 2f
     sb $v0, 0x1($a2)
    lhu $v0, 0x4($sp)
    sh $v0, 0x0($t1)
    lbu $v0, 0x6($sp)
    sb $v0, -0x1($a2)
    lbu $v0, 0x7($sp)
    sb $v0, 0x0($a2)
2:
    addiu $a3, $a3, 0x1
    addiu $t0, $t0, 0x8
    lui $v0, %hi(D_800AB09C)
    lbu $v0, %lo(D_800AB09C)($v0)
    addiu $a2, $a2, 0x6
    slt $v0, $a3, $v0
    bne $v0, $zero, 1b
     addiu $t1, $t1, 0x6
3:
    addiu $sp, $sp, 0x10
    jr $ra
     nop

# @library 8007C5B4 __osPackReadData
.section .text.__osPackReadData, "ax", @progbits
.globl __osPackReadData
__osPackReadData:
    addiu $sp, $sp, -0x10
    lui $a3, %hi(D_800A8CD0)
    addiu $a3, $a3, %lo(D_800A8CD0)
    li $a2, 0xE
    addiu $v0, $a3, 0x38
1:
    sw $zero, 0x0($v0)
    addiu $a2, $a2, -0x1
    bgez $a2, 1b
     addiu $v0, $v0, -0x4
    li $v0, 0x1
    lui $a0, %hi(D_800AB09C)
    lbu $a0, %lo(D_800AB09C)($a0)
    addu $a2, $zero, $zero
    lui $at, %hi(D_800A8D0C)
    sw $v0, %lo(D_800A8D0C)($at)
    li $v0, 0xFF
    li $v1, 0x1
    sb $v0, 0x0($sp)
    li $v0, 0x4
    sb $v0, 0x2($sp)
    ori $v0, $zero, 0xFFFF
    sh $v0, 0x4($sp)
    li $v0, -0x1
    sb $v1, 0x1($sp)
    sb $v1, 0x3($sp)
    sb $v0, 0x6($sp)
    blez $a0, 3f
     sb $v0, 0x7($sp)
2:
    lwl $v0, 0x0($sp)
    lwr $v0, 0x3($sp)
    lwl $v1, 0x4($sp)
    lwr $v1, 0x7($sp)
    swl $v0, 0x0($a3)
    swr $v0, 0x3($a3)
    swl $v1, 0x4($a3)
    swr $v1, 0x7($a3)
    lui $v0, %hi(D_800AB09C)
    lbu $v0, %lo(D_800AB09C)($v0)
    addiu $a2, $a2, 0x1
    slt $v0, $a2, $v0
    bne $v0, $zero, 2b
     addiu $a3, $a3, 0x8
3:
    li $v0, 0xFE
    sb $v0, 0x0($a3)
    jr $ra
     addiu $sp, $sp, 0x10

# @library 8007C670 __osMotorAccess
.section .text.__osMotorAccess, "ax", @progbits
.globl __osMotorAccess
__osMotorAccess:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    sw $ra, 0x20($sp)
    sw $s2, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x8($s1)
    lw $v1, 0x0($s1)
    lui $a0, %hi(D_800A6570)
    addiu $a0, $a0, %lo(D_800A6570)
    sll $v0, $v0, 6
    andi $v1, $v1, 0x8
    bne $v1, $zero, 1f
     addu $s2, $v0, $a0
    j 5f
     li $v0, 0x5
1:
    jal __osSiGetAccess
     nop
    lw $v0, 0x8($s1)
    li $v1, 0x1
    sll $v0, $v0, 6
    lui $at, %hi(D_800A65AC)
    addu $at, $at, $v0
    sw $v1, %lo(D_800A65AC)($at)
    lw $v0, 0x8($s1)
    li $v1, 0x1F
    addu $s2, $s2, $v0
    addiu $v0, $s2, 0x1F
2:
    sb $s3, 0x6($v0)
    addiu $v1, $v1, -0x1
    bgez $v1, 2b
     addiu $v0, $v0, -0x1
    lw $a1, 0x8($s1)
    li $a0, 0x1
    li $v0, 0xFE
    lui $s0, %hi(D_800A6570)
    addiu $s0, $s0, %lo(D_800A6570)
    lui $at, %hi(D_800AB252)
    sb $v0, %lo(D_800AB252)($at)
    sll $a1, $a1, 6
    jal __osSiRawStartDma
     addu $a1, $a1, $s0
    lw $a0, 0x4($s1)
    addu $a1, $zero, $zero
    jal osRecvMesg
     li $a2, 0x1
    lw $a1, 0x8($s1)
    addu $a0, $zero, $zero
    sll $a1, $a1, 6
    jal __osSiRawStartDma
     addu $a1, $a1, $s0
    lw $a0, 0x4($s1)
    addu $a1, $zero, $zero
    jal osRecvMesg
     li $a2, 0x1
    lbu $v0, 0x2($s2)
    andi $s0, $v0, 0xC0
    bne $s0, $zero, 4f
     nop
    bne $s3, $zero, 3f
     li $v0, 0xEB
    lbu $v0, 0x26($s2)
    beq $v0, $zero, 4f
     nop
    j 4f
     li $s0, 0x4
3:
    lbu $v1, 0x26($s2)
    bnel $v1, $v0, 4f
     li $s0, 0x4
4:
    jal __osSiRelAccess
     nop
    addu $v0, $s0, $zero
5:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 8007C7B4 osMotorInit
.section .text.osMotorInit, "ax", @progbits
.globl osMotorInit
osMotorInit:
    addiu $sp, $sp, -0x78
    sw $s0, 0x60($sp)
    addu $s0, $a0, $zero
    sw $s2, 0x68($sp)
    addu $s2, $a1, $zero
    sw $s1, 0x64($sp)
    addu $s1, $a2, $zero
    addu $a0, $s2, $zero
    li $a1, 0xFE
    li $v0, 0xFF
    sw $ra, 0x70($sp)
    sw $s3, 0x6C($sp)
    sw $s0, 0x4($s2)
    sw $s1, 0x8($s2)
    sb $v0, 0x65($s2)
    jal __osPfsSelectBank
     sw $zero, 0x0($s2)
    li $s3, 0x2
    bne $v0, $s3, 1f
     addu $a0, $s2, $zero
    jal __osPfsSelectBank
     li $a1, 0x80
1:
    bne $v0, $zero, 14f
     addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    li $a2, 0x400
    jal __osContRamRead
     addiu $a3, $sp, 0x10
    beql $v0, $s3, 2f
     li $v0, 0x4
2:
    bne $v0, $zero, 14f
     nop
    lbu $v1, 0x2F($sp)
    li $v0, 0xFE
    beq $v1, $v0, 5f
     addu $a0, $s2, $zero
    jal __osPfsSelectBank
     li $a1, 0x80
    beql $v0, $s3, 3f
     li $v0, 0x4
3:
    bne $v0, $zero, 14f
     addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    li $a2, 0x400
    jal __osContRamRead
     addiu $a3, $sp, 0x10
    beql $v0, $s3, 4f
     li $v0, 0x4
4:
    bne $v0, $zero, 14f
     nop
    lbu $v1, 0x2F($sp)
    li $v0, 0x80
    beq $v1, $v0, 6f
     nop
5:
    j 14f
     li $v0, 0xB
6:
    lw $v0, 0x0($s2)
    andi $v0, $v0, 0x8
    bne $v0, $zero, 13f
     li $v0, 0x8
    sll $v1, $s1, 6
    lui $v0, %hi(D_800A6570)
    addiu $v0, $v0, %lo(D_800A6570)
    addu $s0, $v1, $v0
    li $a0, 0x600
    li $v0, 0xFF
    sb $v0, 0x30($sp)
    li $v0, 0x23
    sb $v0, 0x31($sp)
    li $v0, 0x1
    sb $v0, 0x32($sp)
    li $v0, 0x3
    sb $v0, 0x33($sp)
    li $v0, 0xC0
    jal __osContAddressCrc
     sb $v0, 0x34($sp)
    beq $s1, $zero, 8f
     sb $v0, 0x35($sp)
    blez $s1, 8f
     addu $v1, $zero, $zero
7:
    sb $zero, 0x0($s0)
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $s1
    bne $v0, $zero, 7b
     addiu $s0, $s0, 0x1
8:
    addiu $a2, $sp, 0x30
    or $v0, $a2, $s0
    andi $v0, $v0, 0x3
    beq $v0, $zero, 10f
     addu $a3, $s0, $zero
    addiu $t0, $sp, 0x50
9:
    lwl $v0, 0x0($a2)
    lwr $v0, 0x3($a2)
    lwl $v1, 0x4($a2)
    lwr $v1, 0x7($a2)
    lwl $a0, 0x8($a2)
    lwr $a0, 0xB($a2)
    lwl $a1, 0xC($a2)
    lwr $a1, 0xF($a2)
    swl $v0, 0x0($a3)
    swr $v0, 0x3($a3)
    swl $v1, 0x4($a3)
    swr $v1, 0x7($a3)
    swl $a0, 0x8($a3)
    swr $a0, 0xB($a3)
    swl $a1, 0xC($a3)
    swr $a1, 0xF($a3)
    addiu $a2, $a2, 0x10
    bne $a2, $t0, 9b
     addiu $a3, $a3, 0x10
    j 12f
     nop
10:
    addiu $t0, $sp, 0x50
11:
    lw $v0, 0x0($a2)
    lw $v1, 0x4($a2)
    lw $a0, 0x8($a2)
    lw $a1, 0xC($a2)
    sw $v0, 0x0($a3)
    sw $v1, 0x4($a3)
    sw $a0, 0x8($a3)
    sw $a1, 0xC($a3)
    addiu $a2, $a2, 0x10
    bne $a2, $t0, 11b
     addiu $a3, $a3, 0x10
12:
    lwl $v0, 0x0($a2)
    lwr $v0, 0x3($a2)
    lb $v1, 0x4($a2)
    lb $a0, 0x5($a2)
    lb $a1, 0x6($a2)
    swl $v0, 0x0($a3)
    swr $v0, 0x3($a3)
    sb $v1, 0x4($a3)
    sb $a0, 0x5($a3)
    sb $a1, 0x6($a3)
    li $v0, 0xFE
    sb $v0, 0x27($s0)
    li $v0, 0x8
13:
    sw $v0, 0x0($s2)
    addu $v0, $zero, $zero
14:
    lw $ra, 0x70($sp)
    lw $s3, 0x6C($sp)
    lw $s2, 0x68($sp)
    lw $s1, 0x64($sp)
    lw $s0, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @library 8007CA00 osPfsAllocateFile
.section .text.osPfsAllocateFile, "ax", @progbits
.globl osPfsAllocateFile
osPfsAllocateFile:
    addiu $sp, $sp, -0x298
    sw $s0, 0x270($sp)
    lw $s0, 0x2AC($sp)
    sh $a1, 0x256($sp)
    lhu $a1, 0x256($sp)
    sw $s2, 0x278($sp)
    addu $s2, $a0, $zero
    sw $s6, 0x288($sp)
    addu $s6, $zero, $zero
    sw $s7, 0x28C($sp)
    addu $s7, $zero, $zero
    sw $s5, 0x284($sp)
    addu $s5, $zero, $zero
    sw $a2, 0x25C($sp)
    sltiu $v1, $a2, 0x1
    sw $ra, 0x294($sp)
    sw $fp, 0x290($sp)
    sw $s4, 0x280($sp)
    sw $s3, 0x27C($sp)
    sw $s1, 0x274($sp)
    sltiu $v0, $a1, 0x1
    or $v0, $v0, $v1
    bne $v0, $zero, 3f
     sw $a3, 0x264($sp)
    addiu $a2, $s0, 0xFF
    bltzl $a2, 1f
     addiu $a2, $s0, 0x1FE
1:
    sra $s3, $a2, 8
    lw $t0, 0x2A8($sp)
    lw $a2, 0x25C($sp)
    lw $a3, 0x264($sp)
    sw $t0, 0x10($sp)
    lw $t0, 0x2B0($sp)
    addu $a0, $s2, $zero
    jal osPfsFindFile
     sw $t0, 0x14($sp)
    addu $v1, $v0, $zero
    beq $v1, $zero, 2f
     li $v0, 0x5
    bne $v1, $v0, 14f
     addu $v0, $v1, $zero
2:
    lw $t0, 0x2B0($sp)
    lw $v1, 0x0($t0)
    li $v0, -0x1
    bne $v1, $v0, 14f
     li $v0, 0x9
    addu $a0, $s2, $zero
    jal osPfsFreeBlocks
     addiu $a1, $sp, 0x240
    lw $v0, 0x240($sp)
    slt $v0, $v0, $s0
    bne $v0, $zero, 14f
     li $v0, 0x7
    bne $s3, $zero, 4f
     addu $a0, $s2, $zero
3:
    j 14f
     li $v0, 0x5
4:
    addu $a1, $zero, $zero
    lw $t0, 0x2B0($sp)
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    sw $zero, 0x10($sp)
    jal osPfsFindFile
     sw $t0, 0x14($sp)
    addu $v1, $v0, $zero
    beq $v1, $zero, 5f
     li $v0, 0x5
    bne $v1, $v0, 14f
     addu $v0, $v1, $zero
5:
    lw $t0, 0x2B0($sp)
    lw $v1, 0x0($t0)
    li $v0, -0x1
    beq $v1, $v0, 14f
     li $v0, 0x8
    lbu $v0, 0x64($s2)
    beq $v0, $zero, 11f
     addu $s1, $zero, $zero
    addiu $s4, $sp, 0x120
    addu $a0, $s2, $zero
6:
    addiu $a1, $sp, 0x20
    addu $a2, $zero, $zero
    andi $s0, $s1, 0xFF
    jal __osPfsRWInode
     addu $a3, $s0, $zero
    addu $v1, $v0, $zero
    bne $v1, $zero, 12f
     addu $a0, $s2, $zero
    addiu $a1, $sp, 0x20
    addu $a2, $s3, $zero
    addiu $a3, $sp, 0x244
    addiu $v0, $sp, 0x248
    sw $v0, 0x14($sp)
    addiu $v0, $sp, 0x24C
    sw $s0, 0x10($sp)
    jal __osPfsDeclearPage
     sw $v0, 0x18($sp)
    addu $v1, $v0, $zero
    bne $v1, $zero, 12f
     li $v0, -0x1
    lw $v1, 0x244($sp)
    beq $v1, $v0, 10f
     nop
    beq $s5, $zero, 7f
     addu $a0, $s2, $zero
    addu $a1, $s4, $zero
    sll $v0, $s6, 1
    addu $v0, $s4, $v0
    sb $s1, 0x0($v0)
    lw $v1, 0x244($sp)
    li $a2, 0x1
    andi $a3, $s7, 0xFF
    jal __osPfsRWInode
     sb $v1, 0x1($v0)
    addu $v1, $v0, $zero
    beq $v1, $zero, 8f
     nop
    j 14f
     nop
7:
    andi $v1, $v1, 0xFF
    sll $v0, $s1, 8
    or $fp, $v0, $v1
8:
    lw $v0, 0x248($sp)
    slt $v0, $v0, $s3
    bne $v0, $zero, 9f
     addiu $a0, $sp, 0x20
    addu $s3, $zero, $zero
    addu $a0, $s2, $zero
    addiu $a1, $sp, 0x20
    li $a2, 0x1
    jal __osPfsRWInode
     andi $a3, $s1, 0xFF
    addu $v1, $v0, $zero
    beq $v1, $zero, 11f
     nop
    j 14f
     nop
9:
    addiu $a1, $sp, 0x120
    jal bcopy
     li $a2, 0x100
    lw $s6, 0x24C($sp)
    lw $v0, 0x248($sp)
    addu $s7, $s1, $zero
    addiu $s5, $s5, 0x1
    subu $s3, $s3, $v0
10:
    lbu $v1, 0x64($s2)
    addiu $s1, $s1, 0x1
    andi $v0, $s1, 0xFF
    sltu $v0, $v0, $v1
    bne $v0, $zero, 6b
     addu $a0, $s2, $zero
11:
    bgtz $s3, 14f
     li $v0, 0x3
    lw $v1, 0x244($sp)
    li $v0, -0x1
    bne $v1, $v0, 13f
     addiu $a1, $sp, 0x230
    j 14f
     li $v0, 0x3
12:
    j 14f
     addu $v0, $v1, $zero
13:
    lhu $t0, 0x256($sp)
    lw $a0, 0x264($sp)
    sh $t0, 0x224($sp)
    lw $t0, 0x25C($sp)
    li $a2, 0x10
    sh $fp, 0x226($sp)
    sh $zero, 0x22A($sp)
    jal bcopy
     sw $t0, 0x220($sp)
    lw $a0, 0x2A8($sp)
    addiu $a1, $sp, 0x22C
    jal bcopy
     li $a2, 0x4
    lw $t0, 0x2B0($sp)
    lw $a2, 0x5C($s2)
    lw $v0, 0x0($t0)
    addiu $a3, $sp, 0x220
    sw $zero, 0x10($sp)
    lw $a0, 0x4($s2)
    lw $a1, 0x8($s2)
    addu $a2, $a2, $v0
    jal __osContRamWrite
     andi $a2, $a2, 0xFFFF
14:
    lw $ra, 0x294($sp)
    lw $fp, 0x290($sp)
    lw $s7, 0x28C($sp)
    lw $s6, 0x288($sp)
    lw $s5, 0x284($sp)
    lw $s4, 0x280($sp)
    lw $s3, 0x27C($sp)
    lw $s2, 0x278($sp)
    lw $s1, 0x274($sp)
    lw $s0, 0x270($sp)
    jr $ra
     addiu $sp, $sp, 0x298

# @library 8007CD0C __osPfsDeclearPage
.section .text.__osPfsDeclearPage, "ax", @progbits
.globl __osPfsDeclearPage
__osPfsDeclearPage:
    li $v0, 0x1
    lw $t2, 0x14($sp)
    lbu $t3, 0x13($sp)
    lw $t6, 0x18($sp)
    bne $t3, $zero, 1f
     addu $t7, $zero, $zero
    lw $v0, 0x60($a0)
1:
    addu $a0, $v0, $zero
    slti $v0, $a0, 0x80
    beq $v0, $zero, 3f
     sll $v0, $a0, 1
    li $t0, 0x3
    addu $v1, $v0, $a1
2:
    lhu $v0, 0x0($v1)
    beq $v0, $t0, 4f
     li $v0, 0x80
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x80
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x2
3:
    li $v0, 0x80
4:
    bne $a0, $v0, 5f
     li $v1, 0x1
    li $v0, -0x1
    j 11f
     sw $v0, 0x0($a3)
5:
    sw $v1, 0x0($t2)
    addu $t0, $a0, $zero
    addiu $a0, $t0, 0x1
    slt $v1, $v1, $a2
    slti $v0, $a0, 0x80
    and $v1, $v1, $v0
    beq $v1, $zero, 8f
     addu $t5, $t0, $zero
    li $t4, 0x3
    sll $v0, $a0, 1
    addu $t1, $v0, $a1
6:
    lhu $v0, 0x0($t1)
    bne $v0, $t4, 7f
     sll $v0, $t0, 1
    addu $v0, $a1, $v0
    sb $t3, 0x0($v0)
    sb $a0, 0x1($v0)
    lw $v0, 0x0($t2)
    addu $t0, $a0, $zero
    addiu $v0, $v0, 0x1
    sw $v0, 0x0($t2)
7:
    lw $v1, 0x0($t2)
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x80
    slt $v1, $v1, $a2
    and $v1, $v1, $v0
    bne $v1, $zero, 6b
     addiu $t1, $t1, 0x2
8:
    li $v0, 0x80
    bne $a0, $v0, 9f
     sw $t5, 0x0($a3)
    lw $v0, 0x0($t2)
    slt $v0, $v0, $a2
    beql $v0, $zero, 10f
     sll $v0, $t0, 1
    j 11f
     sw $t0, 0x0($t6)
9:
    sll $v0, $t0, 1
10:
    addu $v0, $a1, $v0
    li $v1, 0x1
    sh $v1, 0x0($v0)
    sw $zero, 0x0($t6)
11:
    jr $ra
     addu $v0, $t7, $zero

# @library 8007CE30 osPfsDeleteFile
.section .text.osPfsDeleteFile, "ax", @progbits
.globl osPfsDeleteFile
osPfsDeleteFile:
    addiu $sp, $sp, -0x160
    sw $s1, 0x144($sp)
    addu $s1, $a0, $zero
    lw $t0, 0x170($sp)
    andi $a1, $a1, 0xFFFF
    sltiu $v0, $a1, 0x1
    sltiu $v1, $a2, 0x1
    or $v0, $v0, $v1
    sw $ra, 0x158($sp)
    sw $s5, 0x154($sp)
    sw $s4, 0x150($sp)
    sw $s3, 0x14C($sp)
    sw $s2, 0x148($sp)
    beq $v0, $zero, 1f
     sw $s0, 0x140($sp)
    j 6f
     li $v0, 0x5
1:
    addu $a0, $s1, $zero
    addiu $v0, $sp, 0x138
    sw $t0, 0x10($sp)
    jal osPfsFindFile
     sw $v0, 0x14($sp)
    bne $v0, $zero, 6f
     nop
    lbu $v0, 0x65($s1)
    beq $v0, $zero, 2f
     addu $a0, $s1, $zero
    jal __osPfsSelectBank
     addu $a1, $zero, $zero
    bne $v0, $zero, 6f
     nop
2:
    lw $a0, 0x4($s1)
    lw $a2, 0x5C($s1)
    lw $v0, 0x138($sp)
    lw $a1, 0x8($s1)
    addiu $a3, $sp, 0x118
    addu $a2, $a2, $v0
    jal __osContRamRead
     andi $a2, $a2, 0xFFFF
    bne $v0, $zero, 6f
     nop
    lbu $s3, 0x11E($sp)
    lbu $v0, 0x64($s1)
    lbu $s2, 0x11F($sp)
    andi $s0, $s3, 0xFF
    sltu $v0, $s0, $v0
    beq $v0, $zero, 5f
     addiu $s4, $sp, 0x13C
    li $s5, 0x1
    addu $a0, $s1, $zero
3:
    addiu $a1, $sp, 0x18
    addu $a2, $zero, $zero
    jal __osPfsRWInode
     addu $a3, $s0, $zero
    bne $v0, $zero, 6f
     addu $a0, $s1, $zero
    sw $s4, 0x10($sp)
    addiu $a1, $sp, 0x18
    addu $a2, $s2, $zero
    jal __osPfsReleasePages
     addu $a3, $s0, $zero
    bne $v0, $zero, 6f
     addu $a0, $s1, $zero
    addiu $a1, $sp, 0x18
    li $a2, 0x1
    jal __osPfsRWInode
     addu $a3, $s0, $zero
    bne $v0, $zero, 6f
     nop
    lhu $v0, 0x13C($sp)
    beq $v0, $s5, 4f
     nop
    lbu $s3, 0x13C($sp)
    lbu $v0, 0x64($s1)
    lbu $s2, 0x13D($sp)
    andi $s0, $s3, 0xFF
    sltu $v0, $s0, $v0
    bne $v0, $zero, 3b
     addu $a0, $s1, $zero
4:
    lbu $v0, 0x64($s1)
    sltu $v0, $s3, $v0
    beq $v0, $zero, 5f
     addiu $s0, $sp, 0x118
    addu $a0, $s0, $zero
    jal bzero
     li $a1, 0x20
    lw $a2, 0x5C($s1)
    lw $v0, 0x138($sp)
    sw $zero, 0x10($sp)
    lw $a0, 0x4($s1)
    lw $a1, 0x8($s1)
    addu $a3, $s0, $zero
    addu $a2, $a2, $v0
    jal __osContRamWrite
     andi $a2, $a2, 0xFFFF
    j 6f
     nop
5:
    li $v0, 0x3
6:
    lw $ra, 0x158($sp)
    lw $s5, 0x154($sp)
    lw $s4, 0x150($sp)
    lw $s3, 0x14C($sp)
    lw $s2, 0x148($sp)
    lw $s1, 0x144($sp)
    lw $s0, 0x140($sp)
    jr $ra
     addiu $sp, $sp, 0x160

# @library 8007CFDC __osPfsReleasePages
.section .text.__osPfsReleasePages, "ax", @progbits
.globl __osPfsReleasePages
__osPfsReleasePages:
    lw $t1, 0x10($sp)
    sll $v0, $a3, 8
    andi $a2, $a2, 0xFF
    or $v1, $v0, $a2
    li $t0, 0x3
    andi $a3, $a3, 0xFF
    addu $v0, $v1, $zero
1:
    andi $v1, $v0, 0xFF
    sll $v1, $v1, 1
    addu $v1, $v1, $a1
    lhu $v1, 0x0($v1)
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 1
    addu $v0, $a1, $v0
    sh $t0, 0x0($v0)
    lw $v0, 0x60($a0)
    andi $a2, $v1, 0xFFFF
    slt $v0, $a2, $v0
    bnel $v0, $zero, 2f
     sh $v1, 0x0($t1)
    srl $v0, $a2, 8
    beq $v0, $a3, 1b
     addu $v0, $v1, $zero
    sh $v1, 0x0($t1)
2:
    jr $ra
     addu $v0, $zero, $zero

# @library 8007D050 osPfsFileState
.section .text.osPfsFileState, "ax", @progbits
.globl osPfsFileState
osPfsFileState:
    addiu $sp, $sp, -0x150
    sw $s1, 0x134($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x130($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x148($sp)
    sw $s5, 0x144($sp)
    sw $s4, 0x140($sp)
    sw $s3, 0x13C($sp)
    sw $s2, 0x138($sp)
    lw $v0, 0x50($s1)
    srl $v1, $s0, 31
    slt $v0, $s0, $v0
    xori $v0, $v0, 0x1
    or $v0, $v0, $v1
    bne $v0, $zero, 2f
     addu $s4, $a2, $zero
    lw $v0, 0x0($s1)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 7f
     li $v0, 0x5
    jal __osCheckId
     addu $a0, $s1, $zero
    bne $v0, $zero, 7f
     nop
    lbu $v0, 0x65($s1)
    beq $v0, $zero, 1f
     addu $a0, $s1, $zero
    jal __osPfsSelectBank
     addu $a1, $zero, $zero
    bne $v0, $zero, 7f
     nop
1:
    lw $a0, 0x4($s1)
    lw $a2, 0x5C($s1)
    lw $a1, 0x8($s1)
    addiu $a3, $sp, 0x110
    addu $a2, $a2, $s0
    jal __osContRamRead
     andi $a2, $a2, 0xFFFF
    bne $v0, $zero, 7f
     nop
    lhu $v0, 0x114($sp)
    beq $v0, $zero, 7f
     li $v0, 0x5
    lw $v0, 0x110($sp)
    bne $v0, $zero, 3f
     addu $s3, $zero, $zero
2:
    j 7f
     li $v0, 0x5
3:
    lhu $s0, 0x116($sp)
    li $s2, 0xFF
    addiu $s5, $sp, 0x10
4:
    lw $v0, 0x60($s1)
    andi $v1, $s0, 0xFFFF
    slt $v0, $v1, $v0
    bne $v0, $zero, 6f
     srl $v0, $v1, 8
    andi $a3, $v0, 0xFF
    beq $a3, $s2, 5f
     addu $a0, $s1, $zero
    addu $s2, $v0, $zero
    addiu $a1, $sp, 0x10
    jal __osPfsRWInode
     addu $a2, $zero, $zero
    bne $v0, $zero, 7f
     nop
5:
    andi $v0, $s0, 0xFF
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lhu $s0, 0x0($v0)
    j 4b
     addiu $s3, $s3, 0x1
6:
    li $v0, 0x1
    bnel $v1, $v0, 7f
     li $v0, 0x3
    sll $v0, $s3, 8
    sw $v0, 0x0($s4)
    lhu $v0, 0x114($sp)
    addiu $a0, $sp, 0x120
    sh $v0, 0x8($s4)
    lw $v0, 0x110($sp)
    addiu $a1, $s4, 0xE
    li $a2, 0x10
    jal bcopy
     sw $v0, 0x4($s4)
    addiu $a0, $sp, 0x11C
    addiu $a1, $s4, 0xA
    jal bcopy
     li $a2, 0x4
    addu $v0, $zero, $zero
7:
    lw $ra, 0x148($sp)
    lw $s5, 0x144($sp)
    lw $s4, 0x140($sp)
    lw $s3, 0x13C($sp)
    lw $s2, 0x138($sp)
    lw $s1, 0x134($sp)
    lw $s0, 0x130($sp)
    jr $ra
     addiu $sp, $sp, 0x150

# @library 8007D1E0 osPfsFreeBlocks
.section .text.osPfsFreeBlocks, "ax", @progbits
.globl osPfsFreeBlocks
osPfsFreeBlocks:
    addiu $sp, $sp, -0x130
    sw $s2, 0x118($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x128($sp)
    sw $s5, 0x124($sp)
    sw $s4, 0x120($sp)
    sw $s3, 0x11C($sp)
    sw $s1, 0x114($sp)
    sw $s0, 0x110($sp)
    lw $v0, 0x0($s2)
    addu $s5, $a1, $zero
    andi $v0, $v0, 0x1
    bne $v0, $zero, 1f
     addu $s3, $zero, $zero
    j 7f
     li $v0, 0x5
1:
    jal __osCheckId
     addu $a0, $s2, $zero
    bne $v0, $zero, 7f
     nop
    lbu $v0, 0x64($s2)
    sltu $v0, $s3, $v0
    beq $v0, $zero, 6f
     addu $s1, $zero, $zero
    addiu $s4, $sp, 0x10
    addu $a0, $s2, $zero
2:
    andi $s0, $s1, 0xFF
    addiu $a1, $sp, 0x10
    addu $a2, $zero, $zero
    jal __osPfsRWInode
     addu $a3, $s0, $zero
    bne $v0, $zero, 7f
     nop
    bne $s0, $zero, 3f
     li $v0, 0x1
    lw $v0, 0x60($s2)
3:
    addu $a0, $v0, $zero
    slti $v0, $a0, 0x80
    beq $v0, $zero, 5f
     sll $v0, $a0, 1
    addu $v1, $v0, $s4
4:
    lhu $v0, 0x0($v1)
    addiu $a0, $a0, 0x1
    xori $v0, $v0, 0x3
    sltiu $v0, $v0, 0x1
    addu $s3, $s3, $v0
    slti $v0, $a0, 0x80
    bne $v0, $zero, 4b
     addiu $v1, $v1, 0x2
5:
    lbu $v1, 0x64($s2)
    addiu $s1, $s1, 0x1
    andi $v0, $s1, 0xFF
    sltu $v0, $v0, $v1
    bnel $v0, $zero, 2b
     addu $a0, $s2, $zero
6:
    sll $v0, $s3, 8
    sw $v0, 0x0($s5)
    addu $v0, $zero, $zero
7:
    lw $ra, 0x128($sp)
    lw $s5, 0x124($sp)
    lw $s4, 0x120($sp)
    lw $s3, 0x11C($sp)
    lw $s2, 0x118($sp)
    lw $s1, 0x114($sp)
    lw $s0, 0x110($sp)
    jr $ra
     addiu $sp, $sp, 0x130

# @library 8007D2F0 osPfsInitPak
.section .text.osPfsInitPak, "ax", @progbits
.globl osPfsInitPak
osPfsInitPak:
    addiu $sp, $sp, -0x70
    sw $s2, 0x60($sp)
    addu $s2, $a0, $zero
    sw $s1, 0x5C($sp)
    addu $s1, $a1, $zero
    sw $s3, 0x64($sp)
    addu $s3, $a2, $zero
    sw $ra, 0x68($sp)
    jal __osSiGetAccess
     sw $s0, 0x58($sp)
    addu $a0, $s2, $zero
    jal __osPfsGetStatus
     addu $a1, $s3, $zero
    jal __osSiRelAccess
     addu $s0, $v0, $zero
    bne $s0, $zero, 6f
     addu $v0, $s0, $zero
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    sw $s2, 0x4($s1)
    sw $s3, 0x8($s1)
    jal __osPfsSelectBank
     sw $zero, 0x0($s1)
    addu $s0, $v0, $zero
    bne $s0, $zero, 6f
     li $a2, 0x1
    lw $a0, 0x4($s1)
    lw $a1, 0x8($s1)
    jal __osContRamRead
     addiu $a3, $sp, 0x10
    addu $s0, $v0, $zero
    bne $s0, $zero, 6f
     addiu $a0, $sp, 0x10
    addiu $a1, $sp, 0x50
    jal __osIdCheckSum
     addiu $a2, $sp, 0x52
    lhu $v1, 0x2C($sp)
    lhu $v0, 0x50($sp)
    bne $v1, $v0, 1f
     addiu $s2, $sp, 0x10
    lhu $v1, 0x2E($sp)
    lhu $v0, 0x52($sp)
    beq $v1, $v0, 2f
     nop
1:
    addu $a0, $s1, $zero
    jal __osCheckPackId
     addu $a1, $s2, $zero
    addu $s0, $v0, $zero
    beq $s0, $zero, 2f
     nop
    lw $v1, 0x0($s1)
    ori $v1, $v1, 0x4
    j 6f
     sw $v1, 0x0($s1)
2:
    lhu $v0, 0x18($s2)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 4f
     addu $a0, $s2, $zero
    addu $a0, $s1, $zero
    addu $a1, $s2, $zero
    addiu $s2, $sp, 0x30
    jal __osRepairPackId
     addu $a2, $s2, $zero
    addu $s0, $v0, $zero
    beq $s0, $zero, 3f
     li $v0, 0xA
    bne $s0, $v0, 6f
     addu $v0, $s0, $zero
    lw $v0, 0x0($s1)
    ori $v0, $v0, 0x4
    j 5f
     sw $v0, 0x0($s1)
3:
    lhu $v0, 0x48($sp)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 4f
     addu $a0, $s2, $zero
    j 6f
     li $v0, 0xB
4:
    addiu $a1, $s1, 0xC
    jal bcopy
     li $a2, 0x20
    lw $a0, 0x4($s1)
    lw $a1, 0x8($s1)
    lbu $v0, 0x1B($s2)
    li $a2, 0x7
    sw $v0, 0x4C($s1)
    lbu $v1, 0x1A($s2)
    addiu $a3, $s1, 0x2C
    li $v0, 0x10
    sw $v0, 0x50($s1)
    li $v0, 0x8
    sw $v0, 0x54($s1)
    sb $v1, 0x64($s1)
    lbu $v0, 0x64($s1)
    sll $v1, $v1, 1
    addiu $v1, $v1, 0x3
    sw $v1, 0x60($s1)
    lbu $v1, 0x64($s1)
    addiu $v0, $v0, 0x1
    sll $v0, $v0, 3
    sll $v1, $v1, 3
    sw $v0, 0x58($s1)
    addu $v0, $v0, $v1
    jal __osContRamRead
     sw $v0, 0x5C($s1)
    addu $s0, $v0, $zero
    bne $s0, $zero, 6f
     addu $v0, $s0, $zero
    jal osPfsChecker
     addu $a0, $s1, $zero
    lw $v1, 0x0($s1)
    ori $v1, $v1, 0x1
    j 6f
     sw $v1, 0x0($s1)
5:
    addu $v0, $s0, $zero
6:
    lw $ra, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @library 8007D4E0 osPfsNumFiles
.section .text.osPfsNumFiles, "ax", @progbits
.globl osPfsNumFiles
osPfsNumFiles:
    addiu $sp, $sp, -0x50
    sw $s1, 0x3C($sp)
    addu $s1, $a0, $zero
    sw $s4, 0x48($sp)
    addu $s4, $a1, $zero
    sw $ra, 0x4C($sp)
    sw $s3, 0x44($sp)
    sw $s2, 0x40($sp)
    sw $s0, 0x38($sp)
    lw $v0, 0x0($s1)
    addu $s3, $a2, $zero
    andi $v0, $v0, 0x1
    bne $v0, $zero, 1f
     addu $s2, $zero, $zero
    j 6f
     li $v0, 0x5
1:
    jal __osCheckId
     addu $a0, $s1, $zero
    bne $v0, $zero, 6f
     nop
    lbu $v0, 0x65($s1)
    beq $v0, $zero, 2f
     addu $a0, $s1, $zero
    jal __osPfsSelectBank
     addu $a1, $zero, $zero
    bne $v0, $zero, 6f
     nop
2:
    lw $v0, 0x50($s1)
    blez $v0, 5f
     addu $s0, $zero, $zero
3:
    lw $a2, 0x5C($s1)
    lw $a0, 0x4($s1)
    lw $a1, 0x8($s1)
    addiu $a3, $sp, 0x10
    addu $a2, $a2, $s0
    jal __osContRamRead
     andi $a2, $a2, 0xFFFF
    bne $v0, $zero, 6f
     nop
    lhu $v0, 0x14($sp)
    beq $v0, $zero, 4f
     nop
    lw $v0, 0x10($sp)
    sltu $v0, $zero, $v0
    addu $s2, $s2, $v0
4:
    lw $v0, 0x50($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 3b
     nop
5:
    sw $s2, 0x0($s3)
    lw $v1, 0x50($s1)
    addu $v0, $zero, $zero
    sw $v1, 0x0($s4)
6:
    lw $ra, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @library 8007D5E0 osPfsReadWriteFile
.section .text.osPfsReadWriteFile, "ax", @progbits
.globl osPfsReadWriteFile
osPfsReadWriteFile:
    addiu $sp, $sp, -0x160
    sw $s6, 0x158($sp)
    lw $s6, 0x170($sp)
    sw $s0, 0x140($sp)
    addu $s0, $a0, $zero
    sw $s5, 0x154($sp)
    addu $s5, $a1, $zero
    sw $s1, 0x144($sp)
    addu $s1, $a3, $zero
    sw $ra, 0x15C($sp)
    sw $s4, 0x150($sp)
    sw $s3, 0x14C($sp)
    sw $s2, 0x148($sp)
    lw $v0, 0x50($s0)
    srl $v1, $s5, 31
    slt $v0, $s5, $v0
    xori $v0, $v0, 0x1
    or $v0, $v0, $v1
    bne $v0, $zero, 3f
     addu $s4, $a2, $zero
    blez $s6, 3f
     andi $v0, $s6, 0x1F
    bnel $v0, $zero, 24f
     li $v0, 0x5
    bltz $s1, 3f
     andi $v0, $s1, 0x1F
    bne $v0, $zero, 24f
     li $v0, 0x5
    lw $v0, 0x0($s0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 24f
     li $v0, 0x5
    jal __osCheckId
     addu $a0, $s0, $zero
    li $v1, 0x2
    beq $v0, $v1, 24f
     li $v0, 0x2
    lbu $v0, 0x65($s0)
    beq $v0, $zero, 1f
     addu $a0, $s0, $zero
    jal __osPfsSelectBank
     addu $a1, $zero, $zero
    addu $v1, $v0, $zero
    bne $v1, $zero, 24f
     nop
1:
    lw $a0, 0x4($s0)
    lw $a2, 0x5C($s0)
    lw $a1, 0x8($s0)
    addiu $a3, $sp, 0x18
    addu $a2, $a2, $s5
    jal __osContRamRead
     andi $a2, $a2, 0xFFFF
    addu $v1, $v0, $zero
    bne $v1, $zero, 24f
     nop
    lhu $v0, 0x1C($sp)
    beq $v0, $zero, 24f
     li $v0, 0x5
    lw $v0, 0x18($sp)
    beq $v0, $zero, 24f
     li $v0, 0x5
    lhu $v0, 0x1E($sp)
    lw $v1, 0x60($s0)
    slt $v0, $v0, $v1
    bne $v0, $zero, 2f
     nop
    lbu $v0, 0x1E($sp)
    lbu $v1, 0x64($s0)
    sltu $v0, $v0, $v1
    beq $v0, $zero, 2f
     nop
    lbu $v0, 0x1F($sp)
    sltiu $v1, $v0, 0x1
    sltiu $v0, $v0, 0x80
    xori $v0, $v0, 0x1
    or $v1, $v1, $v0
    beql $v1, $zero, 4f
     andi $v0, $s4, 0xFF
2:
    lhu $a0, 0x1E($sp)
    li $v1, 0x1
    bne $a0, $v1, 24f
     li $v0, 0x3
3:
    j 24f
     li $v0, 0x5
4:
    bne $v0, $zero, 5f
     li $v0, 0xFF
    lbu $v0, 0x20($sp)
    andi $v0, $v0, 0x2
    bne $v0, $zero, 5f
     li $v0, 0xFF
    j 24f
     li $v0, 0x6
5:
    addu $a3, $s1, $zero
    bgez $a3, 6f
     sb $v0, 0x138($sp)
    addiu $a3, $a3, 0x1F
6:
    lhu $v0, 0x1E($sp)
    sra $s1, $a3, 5
    sh $v0, 0x13A($sp)
    slti $v0, $s1, 0x8
    bne $v0, $zero, 11f
     addu $v0, $s6, $zero
    addiu $s2, $sp, 0x38
    li $s3, 0x1
7:
    lbu $v1, 0x13A($sp)
    lbu $v0, 0x138($sp)
    andi $a3, $v1, 0xFF
    beq $a3, $v0, 8f
     addu $a0, $s0, $zero
    sb $v1, 0x138($sp)
    addu $a1, $s2, $zero
    jal __osPfsRWInode
     addu $a2, $zero, $zero
    bne $v0, $zero, 10f
     addu $v1, $v0, $zero
8:
    lbu $v0, 0x13B($sp)
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lhu $v1, 0x0($v0)
    sh $v1, 0x13A($sp)
    lw $v0, 0x60($s0)
    slt $v1, $v1, $v0
    bne $v1, $zero, 9f
     nop
    lbu $v0, 0x13A($sp)
    lbu $v1, 0x64($s0)
    sltu $v0, $v0, $v1
    beq $v0, $zero, 9f
     nop
    lbu $v0, 0x13B($sp)
    sltiu $v1, $v0, 0x1
    sltiu $v0, $v0, 0x80
    xori $v0, $v0, 0x1
    or $v1, $v1, $v0
    beql $v1, $zero, 10f
     addu $v1, $zero, $zero
9:
    lhu $v0, 0x13A($sp)
    bne $v0, $s3, 10f
     li $v1, 0x3
    li $v1, 0x5
10:
    bne $v1, $zero, 23f
     addiu $s1, $s1, -0x8
    slti $v0, $s1, 0x8
    beq $v0, $zero, 7b
     addu $v0, $s6, $zero
11:
    bltzl $v0, 12f
     addiu $v0, $v0, 0x1F
12:
    sra $s3, $v0, 5
    lw $s2, 0x174($sp)
    blezl $s3, 21f
     andi $v1, $s4, 0xFF
    li $s6, 0x1
13:
    li $v0, 0x8
    bne $s1, $v0, 17f
     nop
    lbu $v1, 0x13A($sp)
    lbu $v0, 0x138($sp)
    andi $a3, $v1, 0xFF
    beq $a3, $v0, 14f
     addiu $s1, $sp, 0x38
    sb $v1, 0x138($sp)
    addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    jal __osPfsRWInode
     addu $a2, $zero, $zero
    bne $v0, $zero, 16f
     addu $v1, $v0, $zero
14:
    lbu $v0, 0x13B($sp)
    sll $v0, $v0, 1
    addu $v0, $v0, $s1
    lhu $v1, 0x0($v0)
    sh $v1, 0x13A($sp)
    lw $v0, 0x60($s0)
    slt $v1, $v1, $v0
    bne $v1, $zero, 15f
     nop
    lbu $v0, 0x13A($sp)
    lbu $v1, 0x64($s0)
    sltu $v0, $v0, $v1
    beq $v0, $zero, 15f
     nop
    lbu $v0, 0x13B($sp)
    sltiu $v1, $v0, 0x1
    sltiu $v0, $v0, 0x80
    xori $v0, $v0, 0x1
    or $v1, $v1, $v0
    beql $v1, $zero, 16f
     addu $v1, $zero, $zero
15:
    lhu $v0, 0x13A($sp)
    bne $v0, $s6, 16f
     li $v1, 0x3
    li $v1, 0x5
16:
    bne $v1, $zero, 23f
     addu $s1, $zero, $zero
17:
    lbu $v0, 0x65($s0)
    lbu $a1, 0x13A($sp)
    beq $v0, $a1, 18f
     nop
    jal __osPfsSelectBank
     addu $a0, $s0, $zero
    addu $v1, $v0, $zero
    bne $v1, $zero, 24f
     addu $v0, $v1, $zero
18:
    lbu $v0, 0x13B($sp)
    sll $v0, $v0, 3
    addu $a2, $v0, $s1
    andi $v0, $s4, 0xFF
    bnel $v0, $zero, 19f
     sw $zero, 0x10($sp)
    lw $a0, 0x4($s0)
    lw $a1, 0x8($s0)
    andi $a2, $a2, 0xFFFF
    jal __osContRamRead
     addu $a3, $s2, $zero
    j 20f
     addu $v1, $v0, $zero
19:
    lw $a0, 0x4($s0)
    lw $a1, 0x8($s0)
    andi $a2, $a2, 0xFFFF
    jal __osContRamWrite
     addu $a3, $s2, $zero
    addu $v1, $v0, $zero
20:
    bne $v1, $zero, 23f
     addiu $s2, $s2, 0x20
    addiu $s3, $s3, -0x1
    bgtz $s3, 13b
     addiu $s1, $s1, 0x1
    andi $v1, $s4, 0xFF
21:
    li $v0, 0x1
    bne $v1, $v0, 24f
     addu $v0, $zero, $zero
    lbu $v1, 0x20($sp)
    andi $v0, $v1, 0x2
    bne $v0, $zero, 24f
     addu $v0, $zero, $zero
    ori $v0, $v1, 0x2
    sb $v0, 0x20($sp)
    lbu $v0, 0x65($s0)
    beq $v0, $zero, 22f
     addu $a0, $s0, $zero
    jal __osPfsSelectBank
     addu $a1, $zero, $zero
    addu $v1, $v0, $zero
    bne $v1, $zero, 24f
     nop
22:
    lw $a2, 0x5C($s0)
    sw $zero, 0x10($sp)
    lw $a0, 0x4($s0)
    lw $a1, 0x8($s0)
    addiu $a3, $sp, 0x18
    addu $a2, $a2, $s5
    jal __osContRamWrite
     andi $a2, $a2, 0xFFFF
    addu $v1, $v0, $zero
    beql $v1, $zero, 24f
     addu $v0, $zero, $zero
    j 24f
     nop
23:
    addu $v0, $v1, $zero
24:
    lw $ra, 0x15C($sp)
    lw $s6, 0x158($sp)
    lw $s5, 0x154($sp)
    lw $s4, 0x150($sp)
    lw $s3, 0x14C($sp)
    lw $s2, 0x148($sp)
    lw $s1, 0x144($sp)
    lw $s0, 0x140($sp)
    jr $ra
     addiu $sp, $sp, 0x160

# @library 8007DA20 osPfsFindFile
.section .text.osPfsFindFile, "ax", @progbits
.globl osPfsFindFile
osPfsFindFile:
    addiu $sp, $sp, -0x60
    sw $s3, 0x44($sp)
    lw $s3, 0x70($sp)
    sw $s1, 0x3C($sp)
    addu $s1, $a0, $zero
    sw $fp, 0x58($sp)
    addu $fp, $a2, $zero
    sw $s2, 0x40($sp)
    addu $s2, $a3, $zero
    sw $ra, 0x5C($sp)
    sw $s7, 0x54($sp)
    sw $s6, 0x50($sp)
    sw $s5, 0x4C($sp)
    sw $s4, 0x48($sp)
    sw $s0, 0x38($sp)
    lw $v0, 0x0($s1)
    lw $s4, 0x74($sp)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 11f
     addu $s7, $a1, $zero
    jal __osCheckId
     addu $a0, $s1, $zero
    addu $t0, $v0, $zero
    bne $t0, $zero, 12f
     nop
    lw $v0, 0x50($s1)
    blez $v0, 10f
     addu $s0, $zero, $zero
    addiu $s6, $sp, 0x20
    addiu $s5, $sp, 0x1C
1:
    lw $a2, 0x5C($s1)
    lw $a0, 0x4($s1)
    lw $a1, 0x8($s1)
    addiu $a3, $sp, 0x10
    addu $a2, $a2, $s0
    jal __osContRamRead
     andi $a2, $a2, 0xFFFF
    addu $t0, $v0, $zero
    bne $t0, $zero, 6f
     andi $v0, $s7, 0xFFFF
    lhu $v1, 0x14($sp)
    bne $v1, $v0, 9f
     nop
    lw $v0, 0x10($sp)
    bne $v0, $fp, 9f
     nop
    beq $s2, $zero, 3f
     addu $a3, $zero, $zero
    addu $a0, $zero, $zero
    addu $a2, $s2, $zero
    addu $a1, $s6, $zero
2:
    lbu $v1, 0x0($a1)
    lbu $v0, 0x0($a2)
    bne $v1, $v0, 8f
     addiu $a2, $a2, 0x1
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x10
    bne $v0, $zero, 2b
     addiu $a1, $a1, 0x1
3:
    sltu $v0, $zero, $s3
    sltiu $v1, $a3, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 5f
     nop
    addu $a0, $zero, $zero
    addu $a2, $s3, $zero
    addu $a1, $s5, $zero
4:
    lbu $v1, 0x0($a1)
    lbu $v0, 0x0($a2)
    bne $v1, $v0, 7f
     addiu $a2, $a2, 0x1
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x4
    bne $v0, $zero, 4b
     addiu $a1, $a1, 0x1
5:
    bne $a3, $zero, 9f
     nop
    sw $s0, 0x0($s4)
6:
    j 12f
     addu $v0, $t0, $zero
7:
    j 5b
     li $a3, 0x1
8:
    j 3b
     li $a3, 0x1
9:
    lw $v0, 0x50($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     nop
10:
    li $v0, -0x1
    sw $v0, 0x0($s4)
11:
    li $v0, 0x5
12:
    lw $ra, 0x5C($sp)
    lw $fp, 0x58($sp)
    lw $s7, 0x54($sp)
    lw $s6, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @library 8007DBC0 __osPfsSelectBank
.section .text.__osPfsSelectBank, "ax", @progbits
.globl __osPfsSelectBank
__osPfsSelectBank:
    addiu $sp, $sp, -0x48
    sw $s0, 0x38($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x3C($sp)
    addu $s1, $a1, $zero
    li $v1, 0x1F
    addiu $v0, $sp, 0x37
    sw $ra, 0x40($sp)
1:
    sb $s1, 0x0($v0)
    addiu $v1, $v1, -0x1
    bgez $v1, 1b
     addiu $v0, $v0, -0x1
    sw $zero, 0x10($sp)
    lw $a0, 0x4($s0)
    lw $a1, 0x8($s0)
    li $a2, 0x400
    jal __osContRamWrite
     addiu $a3, $sp, 0x18
    beql $v0, $zero, 2f
     sb $s1, 0x65($s0)
2:
    lw $ra, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @library 8007DDC0 __osSiRawStartDma
.section .text.__osSiRawStartDma, "ax", @progbits
.globl __osSiRawStartDma
__osSiRawStartDma:
    addiu $sp, $sp, -0x20
    lui $v0, 0xA480                      # 0xA4800018
    ori $v0, $v0, 0x18
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x0($v0)
    addu $s0, $a0, $zero
    andi $v0, $v0, 0x3
    beq $v0, $zero, 1f
     addu $s1, $a1, $zero
    j 5f
     li $v0, -0x1
1:
    li $v0, 0x1
    bne $s0, $v0, 2f
     addu $a0, $s1, $zero
    jal osWritebackDCache
     li $a1, 0x40
2:
    jal osVirtualToPhysical
     addu $a0, $s1, $zero
    lui $v1, %hi(SI_DRAM_ADDR_REG)
    sw $v0, %lo(SI_DRAM_ADDR_REG)($v1)
    bnel $s0, $zero, 3f
     lui $v1, 0xA480                      # 0xA4800004
    j 4f
     ori $v1, $v1, 0x4
3:
    ori $v1, $v1, 0x10
4:
    lui $v0, 0x1FC0                      # 0x1FC007C0
    ori $v0, $v0, 0x7C0
    sw $v0, 0x0($v1)
    bne $s0, $zero, 5f
     addu $v0, $zero, $zero
    addu $a0, $s1, $zero
    jal osInvalDCache
     li $a1, 0x40
    addu $v0, $zero, $zero
5:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007FE50 __osSiRawReadIo
.section .text.__osSiRawReadIo, "ax", @progbits
.globl __osSiRawReadIo
__osSiRawReadIo:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    andi $v0, $s0, 0x3
    beq $v0, $zero, 1f
     sw $ra, 0x18($sp)
    lui $a0, %hi(D_8009EF90)
    addiu $a0, $a0, %lo(D_8009EF90)
    lui $a1, %hi(D_8009EF94)
    addiu $a1, $a1, %lo(D_8009EF94)
    jal __assert
     li $a2, 0x33
1:
    bne $s1, $zero, 2f
     nop
    lui $a0, %hi(D_8009EF90)
    addiu $a0, $a0, %lo(D_8009EF90)
    lui $a1, %hi(D_8009EF94)
    addiu $a1, $a1, %lo(D_8009EF94)
    jal __assert
     li $a2, 0x34
2:
    jal __osSiDeviceBusy
     nop
    bne $v0, $zero, 3f
     li $v0, -0x1
    lui $v0, 0xA000                      # 0xA0000000
    or $v0, $s0, $v0
    lw $v1, 0x0($v0)
    addu $v0, $zero, $zero
    sw $v1, 0x0($s1)
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007FEE0 __osSiRawWriteIo
.section .text.__osSiRawWriteIo, "ax", @progbits
.globl __osSiRawWriteIo
__osSiRawWriteIo:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    andi $v0, $s0, 0x3
    beq $v0, $zero, 1f
     sw $ra, 0x18($sp)
    lui $a0, %hi(D_8009EFA0)
    addiu $a0, $a0, %lo(D_8009EFA0)
    lui $a1, %hi(D_8009EFA4)
    addiu $a1, $a1, %lo(D_8009EFA4)
    jal __assert
     li $a2, 0x34
1:
    jal __osSiDeviceBusy
     nop
    bnel $v0, $zero, 2f
     li $v0, -0x1
    lui $v0, 0xA000                      # 0xA0000000
    or $v0, $s0, $v0
    sw $s1, 0x0($v0)
    addu $v0, $zero, $zero
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007FF50 __osSiCreateAccessQueue
.section .text.__osSiCreateAccessQueue, "ax", @progbits
.globl __osSiCreateAccessQueue
__osSiCreateAccessQueue:
    addiu $sp, $sp, -0x18
    li $v0, 0x1
    sw $s0, 0x10($sp)
    lui $s0, %hi(D_800AFEF8)
    addiu $s0, $s0, %lo(D_800AFEF8)
    addu $a0, $s0, $zero
    lui $a1, %hi(D_800A8A60)
    addiu $a1, $a1, %lo(D_800A8A60)
    sw $ra, 0x14($sp)
    lui $at, %hi(D_8009D0C0)
    sw $v0, %lo(D_8009D0C0)($at)
    jal osCreateMesgQueue
     li $a2, 0x1
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    jal osSendMesg
     addu $a2, $zero, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007FFA4 __osSiGetAccess
.section .text.__osSiGetAccess, "ax", @progbits
.globl __osSiGetAccess
__osSiGetAccess:
    lui $v0, %hi(D_8009D0C0)
    lw $v0, %lo(D_8009D0C0)($v0)
    addiu $sp, $sp, -0x20
    bne $v0, $zero, 1f
     sw $ra, 0x18($sp)
    li $v0, 0x1
    lui $at, %hi(D_8009D0C0)
    sw $v0, %lo(D_8009D0C0)($at)
    lui $a0, %hi(D_800AFEF8)
    addiu $a0, $a0, %lo(D_800AFEF8)
    lui $a1, %hi(D_800A8A60)
    addiu $a1, $a1, %lo(D_800A8A60)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $a0, %hi(D_800AFEF8)
    addiu $a0, $a0, %lo(D_800AFEF8)
    addu $a1, $zero, $zero
    jal osSendMesg
     addu $a2, $zero, $zero
1:
    lui $a0, %hi(D_800AFEF8)
    addiu $a0, $a0, %lo(D_800AFEF8)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 80080010 __osSiRelAccess
.section .text.__osSiRelAccess, "ax", @progbits
.globl __osSiRelAccess
__osSiRelAccess:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(D_800AFEF8)
    addiu $a0, $a0, %lo(D_800AFEF8)
    addu $a1, $zero, $zero
    jal osSendMesg
     addu $a2, $zero, $zero
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 800810B0 __osSumcalc
.section .text.__osSumcalc, "ax", @progbits
.globl __osSumcalc
__osSumcalc:
    addiu $sp, $sp, -0x8
    addu $v1, $zero, $zero
    blez $a1, 2f
     addu $a2, $zero, $zero
1:
    lbu $v0, 0x0($a0)
    addiu $v1, $v1, 0x1
    addu $a2, $a2, $v0
    slt $v0, $v1, $a1
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x1
2:
    andi $v0, $a2, 0xFFFF
    jr $ra
     addiu $sp, $sp, 0x8

# @library 800810E4 __osIdCheckSum
.section .text.__osIdCheckSum, "ax", @progbits
.globl __osIdCheckSum
__osIdCheckSum:
    addiu $a3, $a0, 0x1C
    sh $zero, 0x0($a2)
    sh $zero, 0x0($a1)
1:
    lhu $v1, 0x0($a0)
    lhu $v0, 0x0($a1)
    addu $v0, $v0, $v1
    sh $v0, 0x0($a1)
    lhu $v0, 0x0($a2)
    addiu $a0, $a0, 0x2
    nor $v1, $zero, $v1
    addu $v0, $v0, $v1
    sh $v0, 0x0($a2)
    sltu $v0, $a0, $a3
    bne $v0, $zero, 1b
     nop
    jr $ra
     addu $v0, $zero, $zero

# @library 80081128 __osRepairPackId
.section .text.__osRepairPackId, "ax", @progbits
.globl __osRepairPackId
__osRepairPackId:
    addiu $sp, $sp, -0x80
    sw $s1, 0x64($sp)
    addu $s1, $a0, $zero
    sw $s5, 0x74($sp)
    addu $s5, $a1, $zero
    sw $s3, 0x6C($sp)
    addu $s3, $a2, $zero
    li $v0, -0x1
    sw $ra, 0x7C($sp)
    sw $s6, 0x78($sp)
    sw $s4, 0x70($sp)
    sw $s2, 0x68($sp)
    sw $s0, 0x60($sp)
    jal osGetCount
     sw $v0, 0x0($s3)
    sw $v0, 0x4($s3)
    lw $v0, 0x8($s5)
    lw $v1, 0xC($s5)
    sw $v0, 0x8($s3)
    sw $v1, 0xC($s3)
    lw $v0, 0x10($s5)
    lw $v1, 0x14($s5)
    sw $v0, 0x10($s3)
    sw $v1, 0x14($s3)
    lbu $v0, 0x65($s1)
    beq $v0, $zero, 1f
     addu $s2, $zero, $zero
    addu $a0, $s1, $zero
    jal __osPfsSelectBank
     addu $a1, $zero, $zero
    bne $v0, $zero, 14f
     nop
1:
    addiu $s4, $sp, 0x18
    addiu $s6, $sp, 0x38
    addu $a0, $s1, $zero
2:
    jal __osPfsSelectBank
     andi $a1, $s2, 0xFF
    bne $v0, $zero, 14f
     addu $a2, $zero, $zero
    lw $a0, 0x4($s1)
    lw $a1, 0x8($s1)
    jal __osContRamRead
     addiu $a3, $sp, 0x18
    bne $v0, $zero, 14f
     addiu $v1, $s4, 0x1
    ori $v0, $s2, 0x80
    sb $v0, 0x18($sp)
    addiu $a0, $s4, 0x20
3:
    lbu $v0, 0x0($v1)
    nor $v0, $zero, $v0
    sb $v0, 0x0($v1)
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $a0
    bne $v0, $zero, 3b
     addu $a2, $zero, $zero
    sw $zero, 0x10($sp)
    lw $a0, 0x4($s1)
    lw $a1, 0x8($s1)
    jal __osContRamWrite
     addiu $a3, $sp, 0x18
    bne $v0, $zero, 14f
     addu $a2, $zero, $zero
    lw $a0, 0x4($s1)
    lw $a1, 0x8($s1)
    jal __osContRamRead
     addiu $a3, $sp, 0x38
    bne $v0, $zero, 14f
     addu $s0, $zero, $zero
    addu $a1, $s4, $zero
    addu $a0, $s6, $zero
4:
    lbu $v1, 0x0($a0)
    lbu $v0, 0x0($a1)
    bne $v1, $v0, 5f
     li $v0, 0x20
    addiu $a1, $a1, 0x1
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x20
    bne $v0, $zero, 4b
     addiu $a0, $a0, 0x1
    li $v0, 0x20
5:
    bne $s0, $v0, 7f
     nop
    blez $s2, 6f
     addu $a0, $s1, $zero
    jal __osPfsSelectBank
     addu $a1, $zero, $zero
    bne $v0, $zero, 14f
     addu $a2, $zero, $zero
    lw $a0, 0x4($s1)
    lw $a1, 0x8($s1)
    jal __osContRamRead
     addu $a3, $s4, $zero
    bne $v0, $zero, 14f
     nop
    lbu $v1, 0x18($sp)
    li $v0, 0x80
    bne $v1, $v0, 7f
     nop
6:
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x3E
    bne $v0, $zero, 2b
     addu $a0, $s1, $zero
7:
    lbu $v0, 0x65($s1)
    beq $v0, $zero, 8f
     addu $a0, $s1, $zero
    jal __osPfsSelectBank
     addu $a1, $zero, $zero
    bne $v0, $zero, 14f
     nop
8:
    lhu $v0, 0x18($s5)
    addiu $a2, $s3, 0x1E
    addu $a0, $s3, $zero
    slt $v1, $zero, $s2
    sb $s2, 0x1A($s3)
    andi $v0, $v0, 0xFFFE
    or $v1, $v1, $v0
    sh $v1, 0x18($s3)
    lbu $v0, 0x1B($s5)
    addiu $a1, $s3, 0x1C
    addu $a3, $a1, $zero
    sh $zero, 0x1E($s3)
    sh $zero, 0x1C($s3)
    sb $v0, 0x1B($s3)
9:
    lhu $v1, 0x0($a0)
    lhu $v0, 0x0($a1)
    addu $v0, $v0, $v1
    sh $v0, 0x0($a1)
    lhu $v0, 0x0($a2)
    addiu $a0, $a0, 0x2
    nor $v1, $zero, $v1
    addu $v0, $v0, $v1
    sh $v0, 0x0($a2)
    sltu $v0, $a0, $a3
    bne $v0, $zero, 9b
     addu $s0, $zero, $zero
    li $s4, 0x1
    addiu $s2, $sp, 0x18
    li $v0, 0x1
    sh $v0, 0x58($sp)
    li $v0, 0x3
    sh $v0, 0x5A($sp)
    li $v0, 0x4
    sh $v0, 0x5C($sp)
    li $v0, 0x6
    sh $v0, 0x5E($sp)
10:
    lhu $a2, 0x40($s2)
    sw $s4, 0x10($sp)
    lw $a0, 0x4($s1)
    lw $a1, 0x8($s1)
    jal __osContRamWrite
     addu $a3, $s3, $zero
    bne $v0, $zero, 14f
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 10b
     addiu $s2, $s2, 0x2
    lw $a0, 0x4($s1)
    lw $a1, 0x8($s1)
    li $a2, 0x1
    jal __osContRamRead
     addiu $a3, $sp, 0x18
    beq $v0, $zero, 12f
     addu $a2, $s3, $zero
    j 14f
     nop
11:
    j 14f
     li $v0, 0xA
12:
    addiu $a0, $sp, 0x18
    addiu $a1, $a2, 0x20
13:
    lbu $v1, 0x0($a0)
    lbu $v0, 0x0($a2)
    bne $v1, $v0, 11b
     addiu $a2, $a2, 0x1
    slt $v0, $a2, $a1
    bne $v0, $zero, 13b
     addiu $a0, $a0, 0x1
    addu $v0, $zero, $zero
14:
    lw $ra, 0x7C($sp)
    lw $s6, 0x78($sp)
    lw $s5, 0x74($sp)
    lw $s4, 0x70($sp)
    lw $s3, 0x6C($sp)
    lw $s2, 0x68($sp)
    lw $s1, 0x64($sp)
    lw $s0, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @library 80081414 __osCheckPackId
.section .text.__osCheckPackId, "ax", @progbits
.globl __osCheckPackId
__osCheckPackId:
    addiu $sp, $sp, -0x48
    sw $s4, 0x38($sp)
    addu $s4, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    lbu $v0, 0x65($s4)
    beq $v0, $zero, 1f
     addu $s2, $a1, $zero
    jal __osPfsSelectBank
     addu $a1, $zero, $zero
    bne $v0, $zero, 9f
     nop
1:
    li $s3, 0x1
    addiu $s0, $sp, 0x1A
    li $v0, 0x1
    sh $v0, 0x18($sp)
    li $v0, 0x3
    sh $v0, 0x1A($sp)
    li $v0, 0x4
    sh $v0, 0x1C($sp)
    li $v0, 0x6
    sh $v0, 0x1E($sp)
2:
    lw $a0, 0x4($s4)
    lw $a1, 0x8($s4)
    lhu $a2, 0x0($s0)
    jal __osContRamRead
     addu $a3, $s2, $zero
    bne $v0, $zero, 9f
     addu $a1, $s2, $zero
    addiu $a3, $s2, 0x1C
    sh $zero, 0x22($sp)
    sh $zero, 0x20($sp)
3:
    lhu $v0, 0x0($a1)
    lhu $v1, 0x20($sp)
    lhu $a0, 0x22($sp)
    addiu $a1, $a1, 0x2
    addu $a2, $v1, $v0
    nor $v0, $zero, $v0
    addu $a0, $a0, $v0
    sltu $v0, $a1, $a3
    sh $a2, 0x20($sp)
    bne $v0, $zero, 3b
     sh $a0, 0x22($sp)
    lhu $v1, 0x1C($s2)
    andi $v0, $a2, 0xFFFF
    bnel $v1, $v0, 4f
     addiu $s3, $s3, 0x1
    lhu $v1, 0x1E($s2)
    andi $v0, $a0, 0xFFFF
    beq $v1, $v0, 5f
     li $v0, 0x4
    addiu $s3, $s3, 0x1
4:
    slti $v0, $s3, 0x4
    bne $v0, $zero, 2b
     addiu $s0, $s0, 0x2
    li $v0, 0x4
5:
    bne $s3, $v0, 6f
     addu $s0, $zero, $zero
    j 9f
     li $v0, 0xA
6:
    li $s5, 0x1
    addiu $s1, $sp, 0x18
7:
    beql $s0, $s3, 8f
     addiu $s0, $s0, 0x1
    lhu $a2, 0x0($s1)
    sw $s5, 0x10($sp)
    lw $a0, 0x4($s4)
    lw $a1, 0x8($s4)
    jal __osContRamWrite
     addu $a3, $s2, $zero
    bne $v0, $zero, 9f
     addiu $s0, $s0, 0x1
8:
    slti $v0, $s0, 0x4
    bne $v0, $zero, 7b
     addiu $s1, $s1, 0x2
    addu $v0, $zero, $zero
9:
    lw $ra, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @library 80081578 __osGetId
.section .text.__osGetId, "ax", @progbits
.globl __osGetId
__osGetId:
    addiu $sp, $sp, -0x68
    sw $s0, 0x58($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x60($sp)
    sw $s1, 0x5C($sp)
    lbu $v0, 0x65($s0)
    beq $v0, $zero, 1f
     nop
    jal __osPfsSelectBank
     addu $a1, $zero, $zero
    addu $v1, $v0, $zero
    bne $v1, $zero, 7f
     nop
1:
    lw $a0, 0x4($s0)
    lw $a1, 0x8($s0)
    li $a2, 0x1
    jal __osContRamRead
     addiu $a3, $sp, 0x10
    addu $v1, $v0, $zero
    bne $v1, $zero, 7f
     addiu $a1, $sp, 0x10
    addiu $a3, $sp, 0x2C
    sh $zero, 0x52($sp)
    sh $zero, 0x50($sp)
2:
    lhu $v0, 0x0($a1)
    lhu $v1, 0x50($sp)
    lhu $a0, 0x52($sp)
    addiu $a1, $a1, 0x2
    addu $a2, $v1, $v0
    nor $v0, $zero, $v0
    addu $a0, $a0, $v0
    sltu $v0, $a1, $a3
    sh $a2, 0x50($sp)
    bne $v0, $zero, 2b
     sh $a0, 0x52($sp)
    lhu $v1, 0x2C($sp)
    andi $v0, $a2, 0xFFFF
    bne $v1, $v0, 3f
     addiu $s1, $sp, 0x10
    lhu $v1, 0x2E($sp)
    andi $v0, $a0, 0xFFFF
    beq $v1, $v0, 5f
     nop
3:
    addu $a0, $s0, $zero
    jal __osCheckPackId
     addu $a1, $s1, $zero
    addu $v1, $v0, $zero
    li $v0, 0xA
    bne $v1, $v0, 4f
     addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    addiu $s1, $sp, 0x30
    jal __osRepairPackId
     addu $a2, $s1, $zero
    addu $v1, $v0, $zero
    beq $v1, $zero, 5f
     nop
    j 7f
     nop
4:
    bne $v1, $zero, 7f
     addu $v0, $v1, $zero
5:
    lhu $v0, 0x18($s1)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 6f
     addu $a0, $s1, $zero
    addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    addiu $s1, $sp, 0x30
    jal __osRepairPackId
     addu $a2, $s1, $zero
    addu $v1, $v0, $zero
    bne $v1, $zero, 7f
     nop
    lhu $v0, 0x48($sp)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 6f
     addu $a0, $s1, $zero
    j 7f
     li $v0, 0xB
6:
    addiu $a1, $s0, 0xC
    jal bcopy
     li $a2, 0x20
    lw $a0, 0x4($s0)
    lw $a1, 0x8($s0)
    lbu $v0, 0x1B($s1)
    li $a2, 0x7
    sw $v0, 0x4C($s0)
    lbu $v1, 0x1A($s1)
    addiu $a3, $s0, 0x2C
    li $v0, 0x10
    sw $v0, 0x50($s0)
    li $v0, 0x8
    sw $v0, 0x54($s0)
    sb $v1, 0x64($s0)
    lbu $v0, 0x64($s0)
    sll $v1, $v1, 1
    addiu $v1, $v1, 0x3
    sw $v1, 0x60($s0)
    lbu $v1, 0x64($s0)
    addiu $v0, $v0, 0x1
    sll $v0, $v0, 3
    sll $v1, $v1, 3
    sw $v0, 0x58($s0)
    addu $v0, $v0, $v1
    jal __osContRamRead
     sw $v0, 0x5C($s0)
    addu $v1, $v0, $zero
    sltu $v0, $zero, $v1
    subu $v0, $zero, $v0
    and $v0, $v1, $v0
7:
    lw $ra, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @library 80081744 __osCheckId
.section .text.__osCheckId, "ax", @progbits
.globl __osCheckId
__osCheckId:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x34($sp)
    lbu $v0, 0x65($s0)
    beq $v0, $zero, 2f
     nop
    jal __osPfsSelectBank
     addu $a1, $zero, $zero
    addu $v1, $v0, $zero
    li $v0, 0x2
    bne $v1, $v0, 1f
     addu $a0, $s0, $zero
    jal __osPfsSelectBank
     addu $a1, $zero, $zero
    addu $v1, $v0, $zero
1:
    bne $v1, $zero, 4f
     addu $v0, $v1, $zero
2:
    lw $a0, 0x4($s0)
    lw $a1, 0x8($s0)
    li $a2, 0x1
    jal __osContRamRead
     addiu $a3, $sp, 0x10
    addu $v1, $v0, $zero
    beq $v1, $zero, 3f
     li $v0, 0x2
    bne $v1, $v0, 4f
     addu $v0, $v1, $zero
    lw $a0, 0x4($s0)
    lw $a1, 0x8($s0)
    li $a2, 0x1
    jal __osContRamRead
     addiu $a3, $sp, 0x10
    addu $v1, $v0, $zero
    bne $v1, $zero, 4f
     nop
3:
    addiu $a0, $s0, 0xC
    addiu $a1, $sp, 0x10
    jal bcmp
     li $a2, 0x20
    sltu $v0, $zero, $v0
    sll $v0, $v0, 1
4:
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @library 800817FC __osPfsRWInode
.section .text.__osPfsRWInode, "ax", @progbits
.globl __osPfsRWInode
__osPfsRWInode:
    addiu $sp, $sp, -0x50
    sw $s2, 0x30($sp)
    addu $s2, $a0, $zero
    sw $s4, 0x38($sp)
    addu $s4, $a1, $zero
    sw $s6, 0x40($sp)
    addu $s6, $a2, $zero
    sw $s7, 0x44($sp)
    addu $s7, $a3, $zero
    andi $v0, $s6, 0xFF
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s5, 0x3C($sp)
    sw $s3, 0x34($sp)
    sw $s1, 0x2C($sp)
    bne $v0, $zero, 1f
     sw $s0, 0x28($sp)
    lui $v1, %hi(D_8009D224)
    lbu $v1, %lo(D_8009D224)($v1)
    andi $v0, $s7, 0xFF
    bne $v0, $v1, 1f
     nop
    lw $v1, 0x8($s2)
    lui $v0, %hi(D_8009D220)
    lw $v0, %lo(D_8009D220)($v0)
    bne $v1, $v0, 1f
     nop
    lui $a0, %hi(D_800AFCE8)
    addiu $a0, $a0, %lo(D_800AFCE8)
    jal bcopy
     li $a2, 0x100
    j 20f
     addu $v0, $zero, $zero
1:
    lbu $v0, 0x65($s2)
    beq $v0, $zero, 2f
     addu $a0, $s2, $zero
    jal __osPfsSelectBank
     addu $a1, $zero, $zero
    addu $v1, $v0, $zero
    bne $v1, $zero, 20f
     nop
2:
    andi $v0, $s7, 0xFF
    bne $v0, $zero, 3f
     li $s5, 0x1
    lw $s5, 0x60($s2)
3:
    andi $v1, $s6, 0xFF
    li $v0, 0x1
    bne $v1, $v0, 6f
     addu $s0, $zero, $zero
    sll $v0, $s5, 1
    addu $a1, $v0, $s4
    addu $a0, $zero, $zero
    li $v0, 0x80
    subu $v0, $v0, $s5
    sll $a2, $v0, 1
    blez $a2, 5f
     addu $v1, $zero, $zero
4:
    lbu $v0, 0x0($a1)
    addiu $a0, $a0, 0x1
    addu $v1, $v1, $v0
    slt $v0, $a0, $a2
    bne $v0, $zero, 4b
     addiu $a1, $a1, 0x1
5:
    sb $v1, 0x1($s4)
    addu $s0, $zero, $zero
6:
    andi $fp, $s6, 0xFF
    andi $v0, $s7, 0xFF
    sll $s3, $v0, 3
    sll $v0, $s0, 5
7:
    li $t0, 0x1
    bne $fp, $t0, 8f
     addu $s1, $s4, $v0
    lw $a2, 0x54($s2)
    sw $zero, 0x10($sp)
    lw $a0, 0x4($s2)
    lw $a1, 0x8($s2)
    addu $a3, $s1, $zero
    addu $a2, $a2, $s3
    addu $a2, $a2, $s0
    jal __osContRamWrite
     andi $a2, $a2, 0xFFFF
    lw $a2, 0x58($s2)
    sw $zero, 0x10($sp)
    lw $a0, 0x4($s2)
    lw $a1, 0x8($s2)
    addu $a3, $s1, $zero
    addu $a2, $a2, $s3
    addu $a2, $a2, $s0
    jal __osContRamWrite
     andi $a2, $a2, 0xFFFF
    j 9f
     addu $v1, $v0, $zero
8:
    lw $a0, 0x4($s2)
    lw $a2, 0x54($s2)
    lw $a1, 0x8($s2)
    addu $a3, $s1, $zero
    addu $a2, $a2, $s3
    addu $a2, $a2, $s0
    jal __osContRamRead
     andi $a2, $a2, 0xFFFF
    addu $v1, $v0, $zero
9:
    bne $v1, $zero, 15f
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x8
    bne $v0, $zero, 7b
     sll $v0, $s0, 5
    andi $v0, $s6, 0xFF
    bnel $v0, $zero, 19f
     addu $a0, $s4, $zero
    addu $a3, $zero, $zero
    sll $v0, $s5, 1
    addu $a1, $v0, $s4
    li $v0, 0x80
    subu $v0, $v0, $s5
    sll $a2, $v0, 1
    slt $v0, $v1, $a2
    beq $v0, $zero, 11f
     addu $a0, $zero, $zero
10:
    lbu $v0, 0x0($a1)
    addiu $a0, $a0, 0x1
    addu $a3, $a3, $v0
    slt $v0, $a0, $a2
    bne $v0, $zero, 10b
     addiu $a1, $a1, 0x1
11:
    lbu $v1, 0x1($s4)
    andi $v0, $a3, 0xFF
    beq $v0, $v1, 18f
     andi $v0, $s7, 0xFF
    addu $s0, $zero, $zero
    sll $s3, $v0, 3
    addu $s1, $s4, $zero
12:
    lw $a0, 0x4($s2)
    lw $a1, 0x8($s2)
    lw $a2, 0x58($s2)
    addu $a3, $s1, $zero
    addiu $s1, $s1, 0x20
    addu $a2, $a2, $s3
    addu $a2, $a2, $s0
    jal __osContRamRead
     andi $a2, $a2, 0xFFFF
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x8
    bne $v0, $zero, 12b
     li $v1, 0x80
    sll $v0, $s5, 1
    addu $a2, $v0, $s4
    addu $a0, $zero, $zero
    subu $v1, $v1, $s5
    sll $v1, $v1, 1
    blez $v1, 14f
     addu $a1, $zero, $zero
13:
    lbu $v0, 0x0($a2)
    addiu $a0, $a0, 0x1
    addu $a1, $a1, $v0
    slt $v0, $a0, $v1
    bne $v0, $zero, 13b
     addiu $a2, $a2, 0x1
14:
    lbu $v1, 0x1($s4)
    andi $v0, $a1, 0xFF
    beq $v0, $v1, 16f
     li $v0, 0x3
    j 20f
     nop
15:
    j 20f
     addu $v0, $v1, $zero
16:
    addu $s0, $zero, $zero
    andi $v0, $s7, 0xFF
    sll $s3, $v0, 3
    addu $s1, $s4, $zero
17:
    lw $a2, 0x54($s2)
    sw $zero, 0x10($sp)
    lw $a0, 0x4($s2)
    lw $a1, 0x8($s2)
    addu $a3, $s1, $zero
    addiu $s1, $s1, 0x20
    addu $a2, $a2, $s3
    addu $a2, $a2, $s0
    jal __osContRamWrite
     andi $a2, $a2, 0xFFFF
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x8
    bne $v0, $zero, 17b
     nop
18:
    addu $a0, $s4, $zero
19:
    lui $a1, %hi(D_800AFCE8)
    addiu $a1, $a1, %lo(D_800AFCE8)
    lui $at, %hi(D_8009D224)
    sb $s7, %lo(D_8009D224)($at)
    jal bcopy
     li $a2, 0x100
    lw $v1, 0x8($s2)
    addu $v0, $zero, $zero
    lui $at, %hi(D_8009D220)
    sw $v1, %lo(D_8009D220)($at)
20:
    lw $ra, 0x4C($sp)
    lw $fp, 0x48($sp)
    lw $s7, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @library 80081B40 __osContRamRead
.section .text.__osContRamRead, "ax", @progbits
.globl __osContRamRead
__osContRamRead:
    addiu $sp, $sp, -0x50
    sw $s6, 0x40($sp)
    addu $s6, $a0, $zero
    sw $s4, 0x38($sp)
    addu $s4, $a1, $zero
    sw $s3, 0x34($sp)
    lui $s3, %hi(D_800AFE90)
    addiu $s3, $s3, %lo(D_800AFE90)
    sw $s5, 0x3C($sp)
    li $s5, 0x2
    sw $s0, 0x28($sp)
    addu $s0, $a2, $zero
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    jal __osSiGetAccess
     sw $a3, 0x14($sp)
    li $fp, 0x2
    andi $s7, $s0, 0xFFFF
    sll $s0, $s0, 5
    addiu $s2, $s3, 0x26
    sw $s0, 0x1C($sp)
1:
    lui $v0, %hi(D_800AB252)
    lbu $v0, %lo(D_800AB252)($v0)
    bne $v0, $fp, 2f
     nop
    lui $v0, %hi(D_8009D230)
    lw $v0, %lo(D_8009D230)($v0)
    beql $v0, $s4, 5f
     addu $s2, $s2, $s4
2:
    lui $at, %hi(D_800AB252)
    sb $fp, %lo(D_800AB252)($at)
    lui $at, %hi(D_8009D230)
    sw $s4, %lo(D_8009D230)($at)
    blez $s4, 4f
     addu $v1, $zero, $zero
3:
    sb $zero, 0x0($s3)
    addiu $s2, $s2, 0x1
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $s4
    bne $v0, $zero, 3b
     addiu $s3, $s3, 0x1
4:
    li $v0, 0x1
    lui $at, %hi(D_800AFECC)
    sw $v0, %lo(D_800AFECC)($at)
    li $t0, 0xFF
    li $v0, 0x3
    sb $t0, 0x0($s3)
    sb $v0, -0x25($s2)
    li $v0, 0x21
    sb $v0, -0x24($s2)
    li $v0, 0xFE
    sb $fp, -0x23($s2)
    sb $t0, 0x0($s2)
    j 6f
     sb $v0, 0x1($s2)
5:
    addu $s3, $s3, $s4
6:
    addu $a0, $s7, $zero
    srl $v0, $s7, 3
    jal __osContAddressCrc
     sb $v0, -0x22($s2)
    lw $t0, 0x1C($sp)
    li $a0, 0x1
    lui $a1, %hi(D_800AFE90)
    addiu $a1, $a1, %lo(D_800AFE90)
    or $v0, $v0, $t0
    jal __osSiRawStartDma
     sb $v0, -0x21($s2)
    addu $a0, $s6, $zero
    addu $a1, $zero, $zero
    jal osRecvMesg
     li $a2, 0x1
    lui $a1, %hi(D_800AFE90)
    addiu $a1, $a1, %lo(D_800AFE90)
    jal __osSiRawStartDma
     addu $a0, $zero, $zero
    addu $a0, $s6, $zero
    addu $a1, $zero, $zero
    jal osRecvMesg
     li $a2, 0x1
    lbu $v0, -0x24($s2)
    andi $v0, $v0, 0xC0
    srl $s0, $v0, 4
    bnel $s0, $zero, 8f
     li $s0, 0x1
    addiu $s1, $s3, 0x6
    jal __osContDataCrc
     addu $a0, $s1, $zero
    lbu $v1, 0x0($s2)
    andi $v0, $v0, 0xFF
    beq $v0, $v1, 7f
     addu $a0, $s6, $zero
    jal __osPfsGetStatus
     addu $a1, $s4, $zero
    addu $s0, $v0, $zero
    bne $s0, $zero, 10f
     nop
    j 8f
     li $s0, 0x4
7:
    lw $a1, 0x14($sp)
    addu $a0, $s1, $zero
    jal bcopy
     li $a2, 0x20
    j 9f
     li $v0, 0x4
8:
    li $v0, 0x4
9:
    bne $s0, $v0, 10f
     addu $v0, $s5, $zero
    bgez $v0, 1b
     addiu $s5, $s5, -0x1
10:
    jal __osSiRelAccess
     nop
    addu $v0, $s0, $zero
    lw $ra, 0x4C($sp)
    lw $fp, 0x48($sp)
    lw $s7, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @library 80081D40 __osContRamWrite
.section .text.__osContRamWrite, "ax", @progbits
.globl __osContRamWrite
__osContRamWrite:
    addiu $sp, $sp, -0x48
    lw $v0, 0x58($sp)
    sw $s6, 0x38($sp)
    addu $s6, $a0, $zero
    sw $s3, 0x2C($sp)
    addu $s3, $a1, $zero
    sw $s2, 0x28($sp)
    lui $s2, %hi(D_800AFE90)
    addiu $s2, $s2, %lo(D_800AFE90)
    sw $s5, 0x34($sp)
    li $s5, 0x2
    sw $fp, 0x40($sp)
    addu $fp, $a3, $zero
    sw $s0, 0x20($sp)
    addu $s0, $a2, $zero
    andi $a0, $s0, 0xFFFF
    sltiu $v1, $a0, 0x7
    sw $ra, 0x44($sp)
    sw $s7, 0x3C($sp)
    sw $s4, 0x30($sp)
    xori $v0, $v0, 0x1
    sltu $v0, $zero, $v0
    and $v0, $v0, $v1
    beq $v0, $zero, 1f
     sw $s1, 0x24($sp)
    bne $a0, $zero, 10f
     addu $v0, $zero, $zero
1:
    jal __osSiGetAccess
     andi $s7, $s0, 0xFFFF
    sll $s0, $s0, 5
    sw $s0, 0x14($sp)
    addiu $s1, $s2, 0x26
2:
    lui $v0, %hi(D_800AB252)
    lbu $v0, %lo(D_800AB252)($v0)
    li $t0, 0x3
    bne $v0, $t0, 3f
     li $t0, 0x3
    lui $v0, %hi(D_8009D230)
    lw $v0, %lo(D_8009D230)($v0)
    beql $v0, $s3, 6f
     addu $s1, $s1, $s3
3:
    lui $at, %hi(D_800AB252)
    sb $t0, %lo(D_800AB252)($at)
    lui $at, %hi(D_8009D230)
    sw $s3, %lo(D_8009D230)($at)
    blez $s3, 5f
     addu $v1, $zero, $zero
4:
    sb $zero, 0x0($s2)
    addiu $s1, $s1, 0x1
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $s3
    bne $v0, $zero, 4b
     addiu $s2, $s2, 0x1
5:
    li $t0, 0x1
    lui $at, %hi(D_800AFECC)
    sw $t0, %lo(D_800AFECC)($at)
    li $t0, 0xFF
    li $v0, 0x23
    sb $t0, 0x0($s2)
    li $t0, 0x1
    sb $t0, -0x24($s1)
    li $t0, 0x3
    sb $t0, -0x23($s1)
    li $t0, 0xFF
    sb $v0, -0x25($s1)
    li $v0, 0xFE
    sb $t0, 0x0($s1)
    j 7f
     sb $v0, 0x1($s1)
6:
    addu $s2, $s2, $s3
7:
    addu $a0, $s7, $zero
    srl $v0, $s7, 3
    jal __osContAddressCrc
     sb $v0, -0x22($s1)
    addu $a0, $fp, $zero
    lw $t0, 0x14($sp)
    addiu $a1, $s2, 0x6
    li $a2, 0x20
    or $v0, $v0, $t0
    jal bcopy
     sb $v0, -0x21($s1)
    lui $a1, %hi(D_800AFE90)
    addiu $a1, $a1, %lo(D_800AFE90)
    jal __osSiRawStartDma
     li $a0, 0x1
    jal __osContDataCrc
     addu $a0, $fp, $zero
    addu $a0, $s6, $zero
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal osRecvMesg
     addu $s4, $v0, $zero
    lui $a1, %hi(D_800AFE90)
    addiu $a1, $a1, %lo(D_800AFE90)
    jal __osSiRawStartDma
     addu $a0, $zero, $zero
    addu $a0, $s6, $zero
    addu $a1, $zero, $zero
    jal osRecvMesg
     li $a2, 0x1
    lbu $v0, -0x24($s1)
    andi $v0, $v0, 0xC0
    srl $s0, $v0, 4
    bnel $s0, $zero, 8f
     li $s0, 0x1
    lbu $v1, 0x0($s1)
    andi $v0, $s4, 0xFF
    beq $v0, $v1, 8f
     addu $a0, $s6, $zero
    jal __osPfsGetStatus
     addu $a1, $s3, $zero
    addu $s0, $v0, $zero
    bne $s0, $zero, 9f
     nop
    li $s0, 0x4
8:
    li $v0, 0x4
    bne $s0, $v0, 9f
     addu $v0, $s5, $zero
    bgez $v0, 2b
     addiu $s5, $s5, -0x1
9:
    jal __osSiRelAccess
     nop
    addu $v0, $s0, $zero
10:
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
     addiu $sp, $sp, 0x48

# @library 80081F60 __osContAddressCrc
.section .text.__osContAddressCrc, "ax", @progbits
.globl __osContAddressCrc
__osContAddressCrc:
    addu $v1, $zero, $zero
    li $a1, 0x400
    andi $a0, $a0, 0xFFFF
    and $v0, $a0, $a1
1:
    beq $v0, $zero, 2f
     sll $v1, $v1, 1
    andi $v0, $v1, 0x20
    beql $v0, $zero, 3f
     addiu $v1, $v1, 0x1
    j 3f
     xori $v1, $v1, 0x14
2:
    andi $v0, $v1, 0x20
    bnel $v0, $zero, 3f
     xori $v1, $v1, 0x15
3:
    srl $a1, $a1, 1
    bne $a1, $zero, 1b
     and $v0, $a0, $a1
    li $a1, 0x5
    sll $v1, $v1, 1
4:
    andi $v0, $v1, 0x20
    bnel $v0, $zero, 5f
     xori $v1, $v1, 0x15
5:
    addiu $a1, $a1, -0x1
    bnel $a1, $zero, 4b
     sll $v1, $v1, 1
    jr $ra
     andi $v0, $v1, 0x1F

# @library 80081FCC __osContDataCrc
.section .text.__osContDataCrc, "ax", @progbits
.globl __osContDataCrc
__osContDataCrc:
    addu $v1, $zero, $zero
    li $a2, 0x20
1:
    li $a1, 0x80
    lbu $a3, 0x0($a0)
    and $v0, $a3, $a1
2:
    beq $v0, $zero, 3f
     sll $v1, $v1, 1
    andi $v0, $v1, 0x100
    beql $v0, $zero, 4f
     addiu $v1, $v1, 0x1
    j 4f
     xori $v1, $v1, 0x84
3:
    andi $v0, $v1, 0x100
    bnel $v0, $zero, 4f
     xori $v1, $v1, 0x85
4:
    srl $a1, $a1, 1
    bne $a1, $zero, 2b
     and $v0, $a3, $a1
    addiu $a2, $a2, -0x1
    bne $a2, $zero, 1b
     addiu $a0, $a0, 0x1
    sll $v1, $v1, 1
5:
    andi $v0, $v1, 0x100
    bnel $v0, $zero, 6f
     xori $v1, $v1, 0x85
6:
    addiu $a2, $a2, 0x1
    sltiu $v0, $a2, 0x8
    bnel $v0, $zero, 5b
     sll $v1, $v1, 1
    jr $ra
     andi $v0, $v1, 0xFF

# @library 80082560 osPfsChecker
.section .text.osPfsChecker, "ax", @progbits
.globl osPfsChecker
osPfsChecker:
    addiu $sp, $sp, -0x4A0
    sw $s1, 0x47C($sp)
    addu $s1, $a0, $zero
    sw $fp, 0x498($sp)
    addu $fp, $zero, $zero
    sw $s6, 0x490($sp)
    li $s6, 0xFE
    sw $ra, 0x49C($sp)
    sw $s7, 0x494($sp)
    sw $s5, 0x48C($sp)
    sw $s4, 0x488($sp)
    sw $s3, 0x484($sp)
    sw $s2, 0x480($sp)
    jal __osCheckId
     sw $s0, 0x478($sp)
    addu $s0, $v0, $zero
    li $v0, 0x2
    bne $s0, $v0, 1f
     nop
    jal __osGetId
     addu $a0, $s1, $zero
    addu $s0, $v0, $zero
1:
    beq $s0, $zero, 3f
     addu $a0, $s1, $zero
2:
    j 34f
     addu $v0, $s0, $zero
3:
    jal corrupted_init
     addiu $a1, $sp, 0x258
    addu $s0, $v0, $zero
    bne $s0, $zero, 34f
     nop
    lw $v0, 0x50($s1)
    slt $v0, $s0, $v0
    beq $v0, $zero, 16f
     addu $s2, $zero, $zero
    addiu $s7, $sp, 0x18
4:
    lw $a0, 0x4($s1)
    lw $a2, 0x5C($s1)
    lw $a1, 0x8($s1)
    addiu $a3, $sp, 0x218
    addu $a2, $a2, $s2
    jal __osContRamRead
     andi $a2, $a2, 0xFFFF
    addu $s0, $v0, $zero
    bne $s0, $zero, 34f
     addu $v0, $s0, $zero
    lhu $v0, 0x21C($sp)
    bne $v0, $zero, 5f
     nop
    lw $v0, 0x218($sp)
    beq $v0, $zero, 15f
     li $a1, -0x1
    j 11f
     nop
5:
    lw $v0, 0x218($sp)
    bne $v0, $zero, 6f
     addu $a1, $zero, $zero
    j 11f
     li $a1, -0x1
6:
    lhu $s4, 0x21E($sp)
    addu $s5, $zero, $zero
    lw $v0, 0x60($s1)
    j 10f
     li $s3, 0xFF
7:
    sltu $v1, $zero, $v0
    sltiu $v0, $v0, 0x80
    and $v1, $v1, $v0
    beq $v1, $zero, 11f
     srl $v1, $a0, 8
    andi $v0, $s3, 0xFF
    andi $a3, $v1, 0xFF
    beq $v0, $a3, 9f
     andi $v0, $s6, 0xFF
    beq $v0, $a3, 8f
     addu $s3, $v1, $zero
    addu $a0, $s1, $zero
    addiu $a1, $sp, 0x118
    jal __osPfsRWInode
     addu $a2, $zero, $zero
    addu $s0, $v0, $zero
    addu $s6, $s3, $zero
8:
    sltu $v1, $zero, $s0
    xori $v0, $s0, 0x3
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    bne $v1, $zero, 34f
     addu $v0, $s0, $zero
9:
    addu $a0, $s1, $zero
    addu $a1, $s4, $zero
    addiu $a2, $sp, 0x258
    jal corrupted
     sll $a1, $a1, 16
    subu $a1, $v0, $s5
    bne $a1, $zero, 12f
     andi $v0, $s4, 0xFF
    sll $v0, $v0, 1
    addu $v0, $v0, $s7
    lhu $s4, 0x100($v0)
    lw $v0, 0x60($s1)
    li $s5, 0x1
10:
    andi $a0, $s4, 0xFFFF
    slt $v0, $a0, $v0
    bne $v0, $zero, 11f
     srl $v0, $a0, 8
    lbu $v1, 0x64($s1)
    sltu $v0, $v0, $v1
    bne $v0, $zero, 7b
     andi $v0, $s4, 0xFF
11:
    bnel $a1, $zero, 13f
     addiu $a0, $sp, 0x218
    andi $v1, $s4, 0xFFFF
    li $v0, 0x1
    beq $v1, $v0, 15f
     nop
12:
    addiu $a0, $sp, 0x218
13:
    jal bzero
     li $a1, 0x20
    lbu $v0, 0x65($s1)
    beq $v0, $zero, 14f
     addu $a0, $s1, $zero
    jal __osPfsSelectBank
     addu $a1, $zero, $zero
    addu $s0, $v0, $zero
    bne $s0, $zero, 34f
     addu $v0, $s0, $zero
14:
    lw $a2, 0x5C($s1)
    sw $zero, 0x10($sp)
    lw $a0, 0x4($s1)
    lw $a1, 0x8($s1)
    addiu $a3, $sp, 0x218
    addu $a2, $a2, $s2
    jal __osContRamWrite
     andi $a2, $a2, 0xFFFF
    addu $s0, $v0, $zero
    bne $s0, $zero, 2b
     addiu $fp, $fp, 0x1
15:
    lw $v0, 0x50($s1)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 4b
     nop
16:
    lw $v0, 0x50($s1)
    blez $v0, 19f
     addu $s2, $zero, $zero
    addiu $s3, $sp, 0x238
17:
    lw $a0, 0x4($s1)
    lw $a2, 0x5C($s1)
    lw $a1, 0x8($s1)
    addiu $a3, $sp, 0x218
    addu $a2, $a2, $s2
    jal __osContRamRead
     andi $a2, $a2, 0xFFFF
    addu $s0, $v0, $zero
    bne $s0, $zero, 34f
     addu $v0, $s0, $zero
    lhu $v0, 0x21C($sp)
    beql $v0, $zero, 18f
     sh $zero, 0x0($s3)
    lw $v0, 0x218($sp)
    beql $v0, $zero, 18f
     sh $zero, 0x0($s3)
    lhu $v1, 0x21E($sp)
    lhu $v0, 0x62($s1)
    sltu $v0, $v1, $v0
    bnel $v0, $zero, 18f
     sh $zero, 0x0($s3)
    sh $v1, 0x0($s3)
18:
    lw $v0, 0x50($s1)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 17b
     addiu $s3, $s3, 0x2
19:
    lbu $v0, 0x64($s1)
    beq $v0, $zero, 31f
     addu $s3, $zero, $zero
    addiu $s4, $sp, 0x18
    addiu $s6, $sp, 0x118
    addiu $s5, $sp, 0x238
    addu $a0, $s1, $zero
20:
    addiu $a1, $sp, 0x118
    addu $a2, $zero, $zero
    andi $s2, $s3, 0xFF
    jal __osPfsRWInode
     addu $a3, $s2, $zero
    addu $s0, $v0, $zero
    sltu $v1, $zero, $s0
    xori $v0, $s0, 0x3
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    bnel $v1, $zero, 34f
     addu $v0, $s0, $zero
    bne $s2, $zero, 21f
     li $a1, 0x1
    lw $a1, 0x60($s1)
21:
    blez $a1, 23f
     addu $s2, $zero, $zero
    addu $a0, $s4, $zero
    addu $v1, $s6, $zero
22:
    lhu $v0, 0x0($v1)
    addiu $v1, $v1, 0x2
    addiu $s2, $s2, 0x1
    sh $v0, 0x0($a0)
    slt $v0, $s2, $a1
    bne $v0, $zero, 22b
     addiu $a0, $a0, 0x2
23:
    slti $v0, $s2, 0x80
    beq $v0, $zero, 25f
     sll $v0, $s2, 1
    li $a0, 0x3
    addu $v1, $v0, $s4
24:
    sh $a0, 0x0($v1)
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x80
    bne $v0, $zero, 24b
     addiu $v1, $v1, 0x2
25:
    lw $v0, 0x50($s1)
    blez $v0, 30f
     addu $s2, $zero, $zero
    andi $t0, $s3, 0xFF
    addu $a2, $zero, $zero
    addu $a3, $s5, $zero
26:
    lbu $v0, 0x0($a3)
    bne $v0, $t0, 28f
     addu $a1, $s5, $zero
27:
    addu $a0, $a1, $a2
    lhu $v1, 0x0($a0)
    lhu $v0, 0x62($s1)
    sltu $v1, $v1, $v0
    bnel $v1, $zero, 29f
     addiu $a2, $a2, 0x2
    lbu $v0, 0x1($a0)
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $v1, 0x100($v0)
    sh $v1, 0x0($v0)
    addu $v0, $a2, $s4
    sh $v1, 0x220($v0)
    lbu $v0, 0x0($a0)
    beq $v0, $t0, 27b
     nop
28:
    addiu $a2, $a2, 0x2
29:
    lw $v0, 0x50($s1)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 26b
     addiu $a3, $a3, 0x2
30:
    addu $a0, $s1, $zero
    addiu $a1, $sp, 0x18
    li $a2, 0x1
    jal __osPfsRWInode
     andi $a3, $s3, 0xFF
    addu $s0, $v0, $zero
    bne $s0, $zero, 2b
     addiu $s3, $s3, 0x1
    lbu $v1, 0x64($s1)
    andi $v0, $s3, 0xFF
    sltu $v0, $v0, $v1
    bne $v0, $zero, 20b
     addu $a0, $s1, $zero
31:
    beq $fp, $zero, 32f
     li $v1, -0x3
    lw $v0, 0x0($s1)
    j 33f
     ori $v0, $v0, 0x2
32:
    lw $v0, 0x0($s1)
    and $v0, $v0, $v1
33:
    sw $v0, 0x0($s1)
    addu $v0, $zero, $zero
34:
    lw $ra, 0x49C($sp)
    lw $fp, 0x498($sp)
    lw $s7, 0x494($sp)
    lw $s6, 0x490($sp)
    lw $s5, 0x48C($sp)
    lw $s4, 0x488($sp)
    lw $s3, 0x484($sp)
    lw $s2, 0x480($sp)
    lw $s1, 0x47C($sp)
    lw $s0, 0x478($sp)
    jr $ra
     addiu $sp, $sp, 0x4A0

# @library 800829C0 corrupted_init
.section .text.corrupted_init, "ax", @progbits
.globl corrupted_init
corrupted_init:
    addiu $sp, $sp, -0x130
    sw $s2, 0x118($sp)
    addu $s2, $a0, $zero
    sw $s4, 0x120($sp)
    addu $s4, $a1, $zero
    li $a1, 0xFF
    addiu $v0, $s4, 0xFF
    sw $ra, 0x12C($sp)
    sw $s6, 0x128($sp)
    sw $s5, 0x124($sp)
    sw $s3, 0x11C($sp)
    sw $s1, 0x114($sp)
    sw $s0, 0x110($sp)
1:
    sb $zero, 0x101($v0)
    addiu $a1, $a1, -0x1
    bgez $a1, 1b
     addiu $v0, $v0, -0x1
    li $v0, 0xFF
    sb $v0, 0x100($s4)
    lbu $v0, 0x64($s2)
    beq $v0, $zero, 7f
     addu $s3, $zero, $zero
    addiu $s5, $sp, 0x10
    li $s6, 0x1
    andi $s0, $s3, 0xFF
2:
    bne $s0, $zero, 3f
     li $s1, 0x1
    lw $s1, 0x60($s2)
3:
    addu $a0, $s2, $zero
    addiu $a1, $sp, 0x10
    addu $a2, $zero, $zero
    jal __osPfsRWInode
     addu $a3, $s0, $zero
    addu $a0, $v0, $zero
    sltu $v1, $zero, $a0
    xori $v0, $a0, 0x3
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    bne $v1, $zero, 8f
     addu $v0, $a0, $zero
    addu $a1, $s1, $zero
    slti $v0, $a1, 0x80
    beq $v0, $zero, 6f
     andi $v0, $s0, 0x7
    addu $a3, $s0, $zero
    sllv $t0, $s6, $v0
    sll $v0, $a1, 1
    addu $a2, $v0, $s5
4:
    lhu $a0, 0x0($a2)
    lw $v0, 0x60($s2)
    andi $v1, $a0, 0xFFFF
    slt $v0, $v1, $v0
    bne $v0, $zero, 5f
     addiu $a1, $a1, 0x1
    srl $v1, $v1, 8
    beq $v1, $a3, 5f
     nop
    andi $v0, $a0, 0xFF
    srl $v0, $v0, 2
    andi $v1, $v1, 0x7
    sll $v1, $v1, 5
    addu $v0, $v0, $v1
    addu $v0, $s4, $v0
    lbu $v1, 0x101($v0)
    or $v1, $v1, $t0
    sb $v1, 0x101($v0)
5:
    slti $v0, $a1, 0x80
    bne $v0, $zero, 4b
     addiu $a2, $a2, 0x2
6:
    lbu $v1, 0x64($s2)
    addiu $s3, $s3, 0x1
    andi $v0, $s3, 0xFF
    sltu $v0, $v0, $v1
    bne $v0, $zero, 2b
     andi $s0, $s3, 0xFF
7:
    addu $v0, $zero, $zero
8:
    lw $ra, 0x12C($sp)
    lw $s6, 0x128($sp)
    lw $s5, 0x124($sp)
    lw $s4, 0x120($sp)
    lw $s3, 0x11C($sp)
    lw $s2, 0x118($sp)
    lw $s1, 0x114($sp)
    lw $s0, 0x110($sp)
    jr $ra
     addiu $sp, $sp, 0x130

# @library 80082B18 corrupted
.section .text.corrupted, "ax", @progbits
.globl corrupted
corrupted:
    sra $a1, $a1, 16
    addiu $sp, $sp, -0x40
    sw $s4, 0x28($sp)
    addu $s4, $a0, $zero
    sw $s1, 0x1C($sp)
    addu $s1, $a2, $zero
    sw $s2, 0x20($sp)
    addu $s2, $zero, $zero
    sw $s0, 0x18($sp)
    addu $s0, $zero, $zero
    andi $v1, $a1, 0xFF
    srl $v1, $v1, 2
    andi $a1, $a1, 0xFFFF
    srl $a2, $a1, 8
    andi $v0, $a2, 0x7
    sw $ra, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s3, 0x24($sp)
    lbu $a0, 0x64($s4)
    sll $v0, $v0, 5
    beq $a0, $zero, 8f
     addu $s7, $v1, $v0
    addu $s5, $a1, $zero
    addu $s6, $a2, $zero
    andi $a3, $s2, 0xFF
1:
    bne $a3, $zero, 2f
     li $s3, 0x1
    lw $s3, 0x60($s4)
2:
    beq $a3, $s6, 3f
     addu $v0, $s1, $s7
    lbu $v0, 0x101($v0)
    andi $v1, $a3, 0x7
    srav $v0, $v0, $v1
    andi $v0, $v0, 0x1
    beq $v0, $zero, 7f
     nop
3:
    lbu $v0, 0x100($s1)
    beq $a3, $v0, 4f
     addu $a0, $s4, $zero
    addu $a1, $s1, $zero
    jal __osPfsRWInode
     addu $a2, $zero, $zero
    addu $a0, $v0, $zero
    sltu $v1, $zero, $a0
    xori $v0, $a0, 0x3
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    bne $v1, $zero, 9f
     addu $v0, $a0, $zero
    sb $s2, 0x100($s1)
4:
    addu $a1, $s3, $zero
    slti $v0, $s0, 0x2
    slti $v1, $a1, 0x80
    and $v0, $v0, $v1
    beq $v0, $zero, 6f
     sll $v0, $a1, 1
    addu $a0, $v0, $s1
5:
    lhu $v0, 0x0($a0)
    addiu $a1, $a1, 0x1
    slti $v1, $a1, 0x80
    xor $v0, $v0, $s5
    sltiu $v0, $v0, 0x1
    addu $s0, $s0, $v0
    slti $v0, $s0, 0x2
    and $v0, $v0, $v1
    bne $v0, $zero, 5b
     addiu $a0, $a0, 0x2
6:
    slti $v0, $s0, 0x2
    beq $v0, $zero, 9f
     li $v0, 0x2
7:
    lbu $v1, 0x64($s4)
    addiu $s2, $s2, 0x1
    andi $v0, $s2, 0xFF
    sltu $v0, $v0, $v1
    bne $v0, $zero, 1b
     andi $a3, $s2, 0xFF
8:
    addu $v0, $s0, $zero
9:
    lw $ra, 0x38($sp)
    lw $s7, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @library 80082C80 __osPfsGetStatus
.section .text.__osPfsGetStatus, "ax", @progbits
.globl __osPfsGetStatus
__osPfsGetStatus:
    addiu $sp, $sp, -0x38
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    sw $s3, 0x2C($sp)
    addu $s3, $a1, $zero
    addu $a0, $s3, $zero
    li $v0, 0xFA
    sw $ra, 0x30($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lui $at, %hi(D_8009D224)
    sb $v0, %lo(D_8009D224)($at)
    jal __osPfsRequestOneChannel
     addu $a1, $zero, $zero
    li $a0, 0x1
    lui $s1, %hi(D_800AFE90)
    addiu $s1, $s1, %lo(D_800AFE90)
    jal __osSiRawStartDma
     addu $a1, $s1, $zero
    addu $a0, $s2, $zero
    addiu $s0, $sp, 0x18
    addu $a1, $s0, $zero
    jal osRecvMesg
     li $a2, 0x1
    addu $a0, $zero, $zero
    jal __osSiRawStartDma
     addu $a1, $s1, $zero
    addu $a0, $s2, $zero
    addu $a1, $s0, $zero
    li $a2, 0x1
    jal osRecvMesg
     addu $s0, $v0, $zero
    addu $a0, $s3, $zero
    jal __osPfsGetOneChannelData
     addiu $a1, $sp, 0x10
    lbu $v1, 0x12($sp)
    andi $v0, $v1, 0x1
    beq $v0, $zero, 1f
     andi $v0, $v1, 0x2
    bne $v0, $zero, 3f
     li $v0, 0x2
1:
    lhu $v0, 0x12($sp)
    li $v1, 0x100
    andi $v0, $v0, 0x1FF
    beq $v0, $v1, 2f
     nop
    j 3f
     li $v0, 0x1
2:
    lbu $v1, 0x12($sp)
    andi $v1, $v1, 0x4
    bne $v1, $zero, 3f
     li $v0, 0x4
    addu $v0, $s0, $zero
3:
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @library 80082D70 __osPfsRequestOneChannel
.section .text.__osPfsRequestOneChannel, "ax", @progbits
.globl __osPfsRequestOneChannel
__osPfsRequestOneChannel:
    addiu $sp, $sp, -0x10
    lui $v1, %hi(D_800AFECC)
    addiu $v1, $v1, %lo(D_800AFECC)
    addiu $a2, $v1, -0x3C
    addu $a3, $zero, $zero
    li $v0, 0xFE
    lui $at, %hi(D_800AB252)
    sb $v0, %lo(D_800AB252)($at)
    li $v0, 0x1
    sw $v0, 0x0($v1)
    li $v0, 0x1
    sb $v0, 0x0($sp)
    li $v0, 0x3
    sb $v0, 0x1($sp)
    li $v0, 0xFF
    sb $a1, 0x2($sp)
    sb $v0, 0x3($sp)
    sb $v0, 0x4($sp)
    blez $a0, 2f
     sb $v0, 0x5($sp)
1:
    sb $zero, 0x0($a2)
    addiu $a3, $a3, 0x1
    slt $v0, $a3, $a0
    bne $v0, $zero, 1b
     addiu $a2, $a2, 0x1
2:
    lwl $v0, 0x0($sp)
    lwr $v0, 0x3($sp)
    lb $v1, 0x4($sp)
    lb $a0, 0x5($sp)
    swl $v0, 0x0($a2)
    swr $v0, 0x3($a2)
    sb $v1, 0x4($a2)
    sb $a0, 0x5($a2)
    li $v0, 0xFE
    sb $v0, 0x6($a2)
    jr $ra
     addiu $sp, $sp, 0x10

# @library 80082E04 __osPfsGetOneChannelData
.section .text.__osPfsGetOneChannelData, "ax", @progbits
.globl __osPfsGetOneChannelData
__osPfsGetOneChannelData:
    addiu $sp, $sp, -0x10
    addu $a3, $a1, $zero
    lui $a2, %hi(D_800AFE90)
    addiu $a2, $a2, %lo(D_800AFE90)
    blez $a0, 2f
     addu $v1, $zero, $zero
1:
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $a0
    bne $v0, $zero, 1b
     addiu $a2, $a2, 0x1
2:
    lwl $v0, 0x0($a2)
    lwr $v0, 0x3($a2)
    lb $v1, 0x4($a2)
    lb $a0, 0x5($a2)
    swl $v0, 0x0($sp)
    swr $v0, 0x3($sp)
    sb $v1, 0x4($sp)
    sb $a0, 0x5($sp)
    lbu $v0, 0x1($sp)
    andi $v0, $v0, 0xC0
    srl $v0, $v0, 4
    bne $v0, $zero, 3f
     sb $v0, 0x3($a3)
    lbu $v0, 0x4($sp)
    lbu $v1, 0x3($sp)
    sll $v0, $v0, 8
    or $v1, $v1, $v0
    sh $v1, 0x0($a3)
    lbu $v0, 0x5($sp)
    sb $v0, 0x2($a3)
3:
    jr $ra
     addiu $sp, $sp, 0x10

# @library 80082F80 __osSiDeviceBusy
.section .text.__osSiDeviceBusy, "ax", @progbits
.globl __osSiDeviceBusy
__osSiDeviceBusy:
    lui $v0, 0xA480                      # 0xA4800018
    ori $v0, $v0, 0x18
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x3
    jr $ra
     sltu $v0, $zero, $v0

# @library 80082FA0 osPfsIsPlug
.section .text.osPfsIsPlug, "ax", @progbits
.globl osPfsIsPlug
osPfsIsPlug:
    addiu $sp, $sp, -0x60
    sw $s2, 0x40($sp)
    addu $s2, $a0, $zero
    sw $s7, 0x54($sp)
    addu $s7, $a1, $zero
    sw $s3, 0x44($sp)
    addu $s3, $zero, $zero
    sw $s0, 0x38($sp)
    li $s0, 0x3
    sw $ra, 0x58($sp)
    sw $s6, 0x50($sp)
    sw $s5, 0x4C($sp)
    sw $s4, 0x48($sp)
    jal __osSiGetAccess
     sw $s1, 0x3C($sp)
    lui $s4, %hi(D_800AFE90)
    addiu $s4, $s4, %lo(D_800AFE90)
    addiu $s1, $sp, 0x20
    addiu $s5, $sp, 0x10
1:
    jal __osPfsRequestData
     addu $a0, $zero, $zero
    li $a0, 0x1
    jal __osSiRawStartDma
     addu $a1, $s4, $zero
    addu $a0, $s2, $zero
    addu $a1, $s1, $zero
    jal osRecvMesg
     li $a2, 0x1
    addu $a0, $zero, $zero
    jal __osSiRawStartDma
     addu $a1, $s4, $zero
    addu $a0, $s2, $zero
    addu $a1, $s1, $zero
    li $a2, 0x1
    jal osRecvMesg
     addu $s6, $v0, $zero
    addiu $a0, $sp, 0x24
    jal __osPfsGetInitData
     addiu $a1, $sp, 0x10
    lui $v0, %hi(D_800AB09C)
    lbu $v0, %lo(D_800AB09C)($v0)
    blez $v0, 4f
     addu $a0, $zero, $zero
    addu $a1, $v0, $zero
    addu $v1, $s5, $zero
2:
    lbu $v0, 0x2($v1)
    andi $v0, $v0, 0x4
    bnel $v0, $zero, 3f
     addiu $a0, $a0, 0x1
    j 4f
     addiu $s0, $s0, -0x1
3:
    slt $v0, $a0, $a1
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x4
4:
    lui $v1, %hi(D_800AB09C)
    lbu $v1, %lo(D_800AB09C)($v1)
    xor $v0, $a0, $v1
    sltu $v0, $zero, $v0
    subu $v0, $zero, $v0
    and $s0, $s0, $v0
    bgtz $s0, 1b
     nop
    beq $v1, $zero, 7f
     addu $a0, $zero, $zero
    li $a2, 0x1
    addu $a1, $v1, $zero
    addiu $v1, $sp, 0x10
5:
    lbu $v0, 0x3($v1)
    bnel $v0, $zero, 6f
     addiu $a0, $a0, 0x1
    lbu $v0, 0x2($v1)
    andi $v0, $v0, 0x1
    beql $v0, $zero, 6f
     addiu $a0, $a0, 0x1
    sllv $v0, $a2, $a0
    or $s3, $s3, $v0
    addiu $a0, $a0, 0x1
6:
    slt $v0, $a0, $a1
    bne $v0, $zero, 5b
     addiu $v1, $v1, 0x4
7:
    jal __osSiRelAccess
     nop
    sb $s3, 0x0($s7)
    addu $v0, $s6, $zero
    lw $ra, 0x58($sp)
    lw $s7, 0x54($sp)
    lw $s6, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @library 8008311C __osPfsRequestData
.section .text.__osPfsRequestData, "ax", @progbits
.globl __osPfsRequestData
__osPfsRequestData:
    addiu $sp, $sp, -0x10
    lui $a1, %hi(D_800AB09C)
    lbu $a1, %lo(D_800AB09C)($a1)
    lui $a3, %hi(D_800AFE90)
    addiu $a3, $a3, %lo(D_800AFE90)
    addu $a2, $zero, $zero
    li $v0, 0x1
    li $v1, 0xFF
    lui $at, %hi(D_800AFECC)
    sw $v0, %lo(D_800AFECC)($at)
    li $v0, 0x1
    sb $v0, 0x1($sp)
    li $v0, 0x3
    lui $at, %hi(D_800AB252)
    sb $a0, %lo(D_800AB252)($at)
    sb $v1, 0x0($sp)
    sb $v0, 0x2($sp)
    sb $a0, 0x3($sp)
    sb $v1, 0x4($sp)
    sb $v1, 0x5($sp)
    sb $v1, 0x6($sp)
    blez $a1, 2f
     sb $v1, 0x7($sp)
1:
    lwl $v0, 0x0($sp)
    lwr $v0, 0x3($sp)
    lwl $v1, 0x4($sp)
    lwr $v1, 0x7($sp)
    swl $v0, 0x0($a3)
    swr $v0, 0x3($a3)
    swl $v1, 0x4($a3)
    swr $v1, 0x7($a3)
    lui $v0, %hi(D_800AB09C)
    lbu $v0, %lo(D_800AB09C)($v0)
    addiu $a2, $a2, 0x1
    slt $v0, $a2, $v0
    bne $v0, $zero, 1b
     addiu $a3, $a3, 0x8
2:
    li $v0, 0xFE
    sb $v0, 0x0($a3)
    jr $ra
     addiu $sp, $sp, 0x10

# @library 800831C0 __osPfsGetInitData
.section .text.__osPfsGetInitData, "ax", @progbits
.globl __osPfsGetInitData
__osPfsGetInitData:
    addiu $sp, $sp, -0x10
    addu $t3, $a0, $zero
    addu $t1, $a1, $zero
    addu $t2, $zero, $zero
    lui $v0, %hi(D_800AB09C)
    lbu $v0, %lo(D_800AB09C)($v0)
    lui $t0, %hi(D_800AFE90)
    addiu $t0, $t0, %lo(D_800AFE90)
    blez $v0, 3f
     addu $a3, $zero, $zero
    li $t4, 0x1
    addiu $a2, $a1, 0x2
1:
    lwl $v0, 0x0($t0)
    lwr $v0, 0x3($t0)
    lwl $v1, 0x4($t0)
    lwr $v1, 0x7($t0)
    swl $v0, 0x0($sp)
    swr $v0, 0x3($sp)
    swl $v1, 0x4($sp)
    swr $v1, 0x7($sp)
    lbu $v0, 0x2($sp)
    andi $v0, $v0, 0xC0
    srl $v0, $v0, 4
    bne $v0, $zero, 2f
     sb $v0, 0x1($a2)
    lbu $v0, 0x5($sp)
    lbu $v1, 0x4($sp)
    sll $v0, $v0, 8
    or $v1, $v1, $v0
    sh $v1, 0x0($t1)
    lbu $v1, 0x6($sp)
    sllv $v0, $t4, $a3
    or $t2, $t2, $v0
    sb $v1, 0x0($a2)
2:
    addiu $a3, $a3, 0x1
    addiu $t0, $t0, 0x8
    lui $v0, %hi(D_800AB09C)
    lbu $v0, %lo(D_800AB09C)($v0)
    addiu $a2, $a2, 0x4
    slt $v0, $a3, $v0
    bne $v0, $zero, 1b
     addiu $t1, $t1, 0x4
3:
    sb $t2, 0x0($t3)
    jr $ra
     addiu $sp, $sp, 0x10
