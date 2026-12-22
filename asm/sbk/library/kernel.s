# Threads, messages, events, interrupts and timers.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 800A0290 osCreateMesgQueue
.section .text.osCreateMesgQueue, "ax", @progbits
.globl osCreateMesgQueue
osCreateMesgQueue:
    lui $t6, %hi(D_800E0080)
    lui $t7, %hi(D_800E0080)
    addiu $t6, $t6, %lo(D_800E0080)
    addiu $t7, $t7, %lo(D_800E0080)
    sw $t6, 0x0($a0)
    sw $t7, 0x4($a0)
    sw $zero, 0x8($a0)
    sw $zero, 0xC($a0)
    sw $a2, 0x10($a0)
    jr $ra
     sw $a1, 0x14($a0)

# @library 800A02C0 osSetEventMesg
.section .text.osSetEventMesg, "ax", @progbits
.globl osSetEventMesg
osSetEventMesg:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $a0, 0x28($sp)
    sw $a1, 0x2C($sp)
    sw $a2, 0x30($sp)
    jal __osDisableInt
     sw $s0, 0x18($sp)
    lw $t6, 0x28($sp)
    lui $t8, %hi(D_8015C980)
    lw $t0, 0x2C($sp)
    addiu $t8, $t8, %lo(D_8015C980)
    sll $t7, $t6, 3
    addu $t9, $t7, $t8
    sw $t9, 0x20($sp)
    sw $t0, 0x0($t9)
    lw $t2, 0x20($sp)
    lw $t1, 0x30($sp)
    move $s0, $v0
    move $a0, $s0
    jal __osRestoreInt
     sw $t1, 0x4($t2)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800A06F0 osCreateThread
.section .text.osCreateThread, "ax", @progbits
.globl osCreateThread
osCreateThread:
    addiu $sp, $sp, -0x28
    sw $a0, 0x28($sp)
    sw $a1, 0x2C($sp)
    lw $t6, 0x2C($sp)
    lw $t7, 0x28($sp)
    sw $ra, 0x1C($sp)
    sw $a2, 0x30($sp)
    sw $a3, 0x34($sp)
    sw $s0, 0x18($sp)
    sw $t6, 0x14($t7)
    lw $t9, 0x28($sp)
    lw $t8, 0x3C($sp)
    sw $t8, 0x4($t9)
    lw $t0, 0x28($sp)
    sw $zero, 0x0($t0)
    lw $t1, 0x28($sp)
    sw $zero, 0x8($t1)
    lw $t3, 0x28($sp)
    lw $t2, 0x30($sp)
    sw $t2, 0x11C($t3)
    lw $t4, 0x34($sp)
    lw $t5, 0x28($sp)
    move $t7, $t4
    sra $t6, $t4, 31
    sw $t6, 0x38($t5)
    sw $t7, 0x3C($t5)
    lw $t8, 0x38($sp)
    lw $t9, 0x28($sp)
    lui $t4, %hi(func_800A6DD0)
    move $t1, $t8
    sltiu $at, $t1, 0x10
    sra $t0, $t8, 31
    subu $t2, $t0, $at
    addiu $t3, $t1, -0x10
    sw $t3, 0xF4($t9)
    sw $t2, 0xF0($t9)
    lw $t5, 0x28($sp)
    addiu $t4, $t4, %lo(func_800A6DD0)
    move $t7, $t4
    sra $t6, $t4, 31
    sw $t6, 0x100($t5)
    sw $t7, 0x104($t5)
    lw $t1, 0x28($sp)
    lui $t8, 0x3F                        # 0x003FFF01
    ori $t8, $t8, 0xFF01
    sw $t8, 0x20($sp)
    ori $t0, $zero, 0xFF03
    sw $t0, 0x118($t1)
    lw $t2, 0x20($sp)
    lw $t4, 0x28($sp)
    lui $at, 0x3F                        # 0x003F0000
    and $t3, $t2, $at
    srl $t9, $t3, 16
    sw $t9, 0x128($t4)
    lw $t7, 0x28($sp)
    lui $t6, 0x100                       # 0x01000800
    ori $t6, $t6, 0x800
    sw $t6, 0x12C($t7)
    lw $t5, 0x28($sp)
    li $t8, 0x1
    sw $zero, 0x18($t5)
    lw $t0, 0x28($sp)
    sh $t8, 0x10($t0)
    lw $t1, 0x28($sp)
    jal __osDisableInt
     sh $zero, 0x12($t1)
    lui $t2, %hi(D_800E008C)
    lw $t2, %lo(D_800E008C)($t2)
    lw $t3, 0x28($sp)
    move $s0, $v0
    lui $at, %hi(D_800E008C)
    sw $t2, 0xC($t3)
    lw $t9, 0x28($sp)
    move $a0, $s0
    jal __osRestoreInt
     sw $t9, %lo(D_800E008C)($at)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800A0840 osStartThread
.section .text.osStartThread, "ax", @progbits
.globl osStartThread
osStartThread:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $a0, 0x28($sp)
    sw $s1, 0x18($sp)
    jal __osDisableInt
     sw $s0, 0x14($sp)
    lw $t6, 0x28($sp)
    li $at, 0x1
    move $s0, $v0
    lhu $s1, 0x10($t6)
    beq $s1, $at, 1f
     li $at, 0x8
    bne $s1, $at, 4f
     nop
    lw $t8, 0x28($sp)
    li $t7, 0x2
    lui $a0, %hi(D_800E0088)
    sh $t7, 0x10($t8)
    lw $a1, 0x28($sp)
    jal __osEnqueueThread
     addiu $a0, $a0, %lo(D_800E0088)
    b 4f
     nop
1:
    lw $t9, 0x28($sp)
    lw $t0, 0x8($t9)
    beq $t0, $zero, 2f
     nop
    lui $t1, %hi(D_800E0088)
    addiu $t1, $t1, %lo(D_800E0088)
    bne $t0, $t1, 3f
     nop
2:
    lw $t3, 0x28($sp)
    li $t2, 0x2
    lui $a0, %hi(D_800E0088)
    sh $t2, 0x10($t3)
    lw $a1, 0x28($sp)
    jal __osEnqueueThread
     addiu $a0, $a0, %lo(D_800E0088)
    b 4f
     nop
3:
    lw $t5, 0x28($sp)
    li $t4, 0x8
    sh $t4, 0x10($t5)
    lw $t6, 0x28($sp)
    lw $a0, 0x8($t6)
    jal __osEnqueueThread
     move $a1, $t6
    lw $t7, 0x28($sp)
    jal __osPopThread
     lw $a0, 0x8($t7)
    move $s1, $v0
    lui $a0, %hi(D_800E0088)
    addiu $a0, $a0, %lo(D_800E0088)
    jal __osEnqueueThread
     move $a1, $s1
4:
    lui $t8, %hi(D_800E0090)
    lw $t8, %lo(D_800E0090)($t8)
    bne $t8, $zero, 5f
     nop
    jal func_800A6C54
     nop
    b 6f
     nop
5:
    lui $t9, %hi(D_800E0090)
    lui $t1, %hi(D_800E0088)
    lw $t1, %lo(D_800E0088)($t1)
    lw $t9, %lo(D_800E0090)($t9)
    lw $t2, 0x4($t1)
    lw $t0, 0x4($t9)
    slt $at, $t0, $t2
    beq $at, $zero, 6f
     nop
    li $t3, 0x2
    lui $a0, %hi(D_800E0088)
    sh $t3, 0x10($t9)
    jal __osEnqueueAndYield
     addiu $a0, $a0, %lo(D_800E0088)
6:
    jal __osRestoreInt
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 800A0990 osRecvMesg
.section .text.osRecvMesg, "ax", @progbits
.globl osRecvMesg
osRecvMesg:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $a0, 0x28($sp)
    sw $a1, 0x2C($sp)
    sw $a2, 0x30($sp)
    sw $s1, 0x18($sp)
    jal __osDisableInt
     sw $s0, 0x14($sp)
    lw $t6, 0x28($sp)
    move $s0, $v0
    lw $t7, 0x8($t6)
    bne $t7, $zero, 3f
     nop
1:
    lw $t8, 0x30($sp)
    bne $t8, $zero, 2f
     nop
    jal __osRestoreInt
     move $a0, $s0
    b 8f
     li $v0, -0x1
2:
    lui $t0, %hi(D_800E0090)
    lw $t0, %lo(D_800E0090)($t0)
    li $t9, 0x8
    sh $t9, 0x10($t0)
    jal __osEnqueueAndYield
     lw $a0, 0x28($sp)
    lw $t1, 0x28($sp)
    lw $t2, 0x8($t1)
    beq $t2, $zero, 1b
     nop
3:
    lw $t3, 0x2C($sp)
    beq $t3, $zero, 4f
     nop
    lw $t4, 0x28($sp)
    lw $t6, 0xC($t4)
    lw $t5, 0x14($t4)
    sll $t7, $t6, 2
    addu $t8, $t5, $t7
    lw $t9, 0x0($t8)
    sw $t9, 0x0($t3)
4:
    lw $t0, 0x28($sp)
    lw $t1, 0xC($t0)
    lw $t4, 0x10($t0)
    addiu $t2, $t1, 0x1
    div $zero, $t2, $t4
    mfhi $t6
    sw $t6, 0xC($t0)
    lw $t5, 0x28($sp)
    bne $t4, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $t4, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $t2, $at, 6f
     nop
    break 6
6:
    lw $t7, 0x8($t5)
    addiu $t8, $t7, -0x1
    sw $t8, 0x8($t5)
    lw $t9, 0x28($sp)
    lw $t3, 0x4($t9)
    lw $t1, 0x0($t3)
    beq $t1, $zero, 7f
     nop
    jal __osPopThread
     addiu $a0, $t9, 0x4
    move $s1, $v0
    jal osStartThread
     move $a0, $s1
7:
    jal __osRestoreInt
     move $a0, $s0
    move $v0, $zero
8:
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 800A0D30 osSendMesg
.section .text.osSendMesg, "ax", @progbits
.globl osSendMesg
osSendMesg:
    addiu $sp, $sp, -0x38
    sw $ra, 0x24($sp)
    sw $a0, 0x38($sp)
    sw $a1, 0x3C($sp)
    sw $a2, 0x40($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal __osDisableInt
     sw $s0, 0x18($sp)
    lw $t6, 0x38($sp)
    move $s0, $v0
    lw $t7, 0x8($t6)
    lw $t8, 0x10($t6)
    slt $at, $t7, $t8
    bne $at, $zero, 4f
     nop
1:
    lw $t9, 0x40($sp)
    li $at, 0x1
    bne $t9, $at, 2f
     nop
    lui $t1, %hi(D_800E0090)
    lw $t1, %lo(D_800E0090)($t1)
    li $t0, 0x8
    sh $t0, 0x10($t1)
    lw $a0, 0x38($sp)
    jal __osEnqueueAndYield
     addiu $a0, $a0, 0x4
    b 3f
     nop
2:
    jal __osRestoreInt
     move $a0, $s0
    b 8f
     li $v0, -0x1
3:
    lw $t2, 0x38($sp)
    lw $t3, 0x8($t2)
    lw $t4, 0x10($t2)
    slt $at, $t3, $t4
    beq $at, $zero, 1b
     nop
4:
    lw $t5, 0x38($sp)
    lw $t0, 0x3C($sp)
    lw $t6, 0xC($t5)
    lw $t7, 0x8($t5)
    lw $t9, 0x10($t5)
    lw $t1, 0x14($t5)
    addu $t8, $t6, $t7
    div $zero, $t8, $t9
    mfhi $s1
    sll $t2, $s1, 2
    addu $t3, $t1, $t2
    sw $t0, 0x0($t3)
    lw $t4, 0x38($sp)
    bne $t9, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $t9, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 6f
     nop
    break 6
6:
    lw $t6, 0x8($t4)
    addiu $t7, $t6, 0x1
    sw $t7, 0x8($t4)
    lw $t8, 0x38($sp)
    lw $t9, 0x0($t8)
    lw $t5, 0x0($t9)
    beq $t5, $zero, 7f
     nop
    jal __osPopThread
     move $a0, $t8
    move $s2, $v0
    jal osStartThread
     move $a0, $s2
7:
    jal __osRestoreInt
     move $a0, $s0
    move $v0, $zero
8:
    lw $ra, 0x24($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @library 800A3B90 osStopThread
.section .text.osStopThread, "ax", @progbits
.globl osStopThread
osStopThread:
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
    b 2f
     li $s1, 0x4
1:
    lw $t7, 0x38($sp)
    lhu $s1, 0x10($t7)
2:
    move $s2, $s1
    li $at, 0x2
    beq $s2, $at, 4f
     li $at, 0x4
    beq $s2, $at, 3f
     li $at, 0x8
    beq $s2, $at, 4f
     nop
    b 5f
     nop
3:
    lui $t9, %hi(D_800E0090)
    lw $t9, %lo(D_800E0090)($t9)
    li $t8, 0x1
    move $a0, $zero
    jal __osEnqueueAndYield
     sh $t8, 0x10($t9)
    b 5f
     nop
4:
    lw $t1, 0x38($sp)
    li $t0, 0x1
    sh $t0, 0x10($t1)
    lw $t2, 0x38($sp)
    lw $a0, 0x8($t2)
    jal __osDequeueThread
     move $a1, $t2
5:
    jal __osRestoreInt
     move $a0, $s0
    lw $ra, 0x24($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @library 800A3C50 osInitialize
.section .text.osInitialize, "ax", @progbits
.globl osInitialize
osInitialize:
    addiu $sp, $sp, -0x38
    sw $ra, 0x1C($sp)
    li $t6, 0x1
    lui $at, %hi(D_8015CCD0)
    sw $s0, 0x18($sp)
    sw $zero, 0x30($sp)
    jal func_800AA400
     sw $t6, %lo(D_8015CCD0)($at)
    move $s0, $v0
    lui $at, 0x2000                      # 0x20000000
    jal __osSetSR
     or $a0, $s0, $at
    lui $a0, 0x100                       # 0x01000800
    jal __osSetFpcCsr
     ori $a0, $a0, 0x800
    lui $a0, 0x1FC0                      # 0x1FC007FC
    ori $a0, $a0, 0x7FC
    jal __osSiRawReadIo
     addiu $a1, $sp, 0x34
    beq $v0, $zero, 2f
     nop
1:
    lui $a0, 0x1FC0                      # 0x1FC007FC
    ori $a0, $a0, 0x7FC
    jal __osSiRawReadIo
     addiu $a1, $sp, 0x34
    bne $v0, $zero, 1b
     nop
2:
    lw $a1, 0x34($sp)
    lui $a0, 0x1FC0                      # 0x1FC007FC
    ori $a0, $a0, 0x7FC
    ori $t7, $a1, 0x8
    jal __osSiRawWriteIo
     move $a1, $t7
    beq $v0, $zero, 4f
     nop
3:
    lw $a1, 0x34($sp)
    lui $a0, 0x1FC0                      # 0x1FC007FC
    ori $a0, $a0, 0x7FC
    ori $t8, $a1, 0x8
    jal __osSiRawWriteIo
     move $a1, $t8
    bne $v0, $zero, 3b
     nop
4:
    lui $t0, %hi(func_800A64D0)
    addiu $t0, $t0, %lo(func_800A64D0)
    lw $at, 0x0($t0)
    lui $t9, %hi(UT_VEC+0xC)
    lui $t5, %hi(func_800A64D0)
    sw $at, %lo(UT_VEC)($t9)
    lw $t3, 0x4($t0)
    addiu $t5, $t5, %lo(func_800A64D0)
    lui $t4, 0x8000                      # 0x80000080
    sw $t3, %lo(UT_VEC+0x4)($t9)
    lw $at, 0x8($t0)
    ori $t4, $t4, 0x80
    lui $t1, %hi(func_800A64D0)
    sw $at, %lo(UT_VEC+0x8)($t9)
    lw $t3, 0xC($t0)
    addiu $t1, $t1, %lo(func_800A64D0)
    lui $t2, 0x8000                      # 0x80000100
    sw $t3, %lo(UT_VEC+0xC)($t9)
    lw $at, 0x0($t5)
    ori $t2, $t2, 0x100
    lui $t6, %hi(func_800A64D0)
    sw $at, 0x0($t4)
    lw $t8, 0x4($t5)
    addiu $t6, $t6, %lo(func_800A64D0)
    lui $t7, 0x8000                      # 0x80000180
    sw $t8, 0x4($t4)
    lw $at, 0x8($t5)
    ori $t7, $t7, 0x180
    lui $a0, 0x8000                      # 0x80000000
    sw $at, 0x8($t4)
    lw $t8, 0xC($t5)
    li $a1, 0x190
    sw $t8, 0xC($t4)
    lw $at, 0x0($t1)
    sw $at, 0x0($t2)
    lw $t3, 0x4($t1)
    sw $t3, 0x4($t2)
    lw $at, 0x8($t1)
    sw $at, 0x8($t2)
    lw $t3, 0xC($t1)
    sw $t3, 0xC($t2)
    lw $at, 0x0($t6)
    sw $at, 0x0($t7)
    lw $t8, 0x4($t6)
    sw $t8, 0x4($t7)
    lw $at, 0x8($t6)
    sw $at, 0x8($t7)
    lw $t8, 0xC($t6)
    jal osWritebackDCache
     sw $t8, 0xC($t7)
    lui $a0, 0x8000                      # 0x80000000
    jal osInvalICache
     li $a1, 0x190
    jal osMapTLBRdb
     nop
    li $a0, 0x4
    jal osPiReadIo
     addiu $a1, $sp, 0x30
    lw $t0, 0x30($sp)
    li $at, -0x10
    and $t9, $t0, $at
    beq $t9, $zero, 5f
     sw $t9, 0x30($sp)
    lui $at, %hi(D_800DF2D4)
    move $t3, $t9
    li $t2, 0x0
    sw $t2, %lo(D_800DF2D0)($at)
    sw $t3, %lo(D_800DF2D4)($at)
5:
    lui $a0, %hi(D_800DF2D0)
    lui $a1, %hi(D_800DF2D4)
    lw $a1, %lo(D_800DF2D4)($a1)
    lw $a0, %lo(D_800DF2D0)($a0)
    li $a2, 0x0
    jal __ll_mul
     li $a3, 0x3
    sw $v0, 0x20($sp)
    sw $v1, 0x24($sp)
    lw $a1, 0x24($sp)
    lw $a0, 0x20($sp)
    li $a2, 0x0
    jal __ull_div
     li $a3, 0x4
    lui $t1, %hi(osResetType)
    lw $t1, %lo(osResetType)($t1)
    lui $at, %hi(D_800DF2D4)
    sw $v0, %lo(D_800DF2D0)($at)
    bne $t1, $zero, 6f
     sw $v1, %lo(D_800DF2D4)($at)
    lui $a0, %hi(osAppNMIBuffer)
    addiu $a0, $a0, %lo(osAppNMIBuffer)
    jal bzero
     li $a1, 0x40
6:
    lui $t5, %hi(television_kind)
    lw $t5, %lo(television_kind)($t5)
    bne $t5, $zero, 7f
     nop
    lui $t4, 0x2F5                       # 0x02F5B2D2
    ori $t4, $t4, 0xB2D2
    lui $at, %hi(D_800DF2D8)
    b 9f
     sw $t4, %lo(D_800DF2D8)($at)
7:
    lui $t7, %hi(television_kind)
    lw $t7, %lo(television_kind)($t7)
    li $at, 0x2
    bne $t7, $at, 8f
     nop
    lui $t6, 0x2E6                       # 0x02E6025C
    ori $t6, $t6, 0x25C
    lui $at, %hi(D_800DF2D8)
    b 9f
     sw $t6, %lo(D_800DF2D8)($at)
8:
    lui $t8, 0x2E6                       # 0x02E6D354
    ori $t8, $t8, 0xD354
    lui $at, %hi(D_800DF2D8)
    sw $t8, %lo(D_800DF2D8)($at)
9:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x38
    jr $ra
     nop

# @library 800A4070 osSetThreadPri
.section .text.osSetThreadPri, "ax", @progbits
.globl osSetThreadPri
osSetThreadPri:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $a0, 0x28($sp)
    sw $a1, 0x2C($sp)
    jal __osDisableInt
     sw $s0, 0x18($sp)
    lw $t6, 0x28($sp)
    move $s0, $v0
    bne $t6, $zero, 1f
     nop
    lui $t7, %hi(D_800E0090)
    lw $t7, %lo(D_800E0090)($t7)
    sw $t7, 0x28($sp)
1:
    lw $t8, 0x28($sp)
    lw $t0, 0x2C($sp)
    lw $t9, 0x4($t8)
    beq $t9, $t0, 3f
     nop
    sw $t0, 0x4($t8)
    lui $t2, %hi(D_800E0090)
    lw $t2, %lo(D_800E0090)($t2)
    lw $t1, 0x28($sp)
    beq $t1, $t2, 2f
     nop
    lhu $t3, 0x10($t1)
    li $at, 0x1
    beq $t3, $at, 2f
     nop
    lw $a0, 0x8($t1)
    jal __osDequeueThread
     move $a1, $t1
    lw $t4, 0x28($sp)
    lw $a0, 0x8($t4)
    jal __osEnqueueThread
     move $a1, $t4
2:
    lui $t5, %hi(D_800E0090)
    lui $t7, %hi(D_800E0088)
    lw $t7, %lo(D_800E0088)($t7)
    lw $t5, %lo(D_800E0090)($t5)
    lw $t9, 0x4($t7)
    lw $t6, 0x4($t5)
    slt $at, $t6, $t9
    beq $at, $zero, 3f
     nop
    li $t0, 0x2
    lui $a0, %hi(D_800E0088)
    sh $t0, 0x10($t5)
    jal __osEnqueueAndYield
     addiu $a0, $a0, %lo(D_800E0088)
3:
    jal __osRestoreInt
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800A4DC0 osSetIntMask
.section .text.osSetIntMask, "ax", @progbits
.globl osSetIntMask
osSetIntMask:
    mfc0 $t4, $12                        # Status
    andi $v0, $t4, 0xFF01
    lui $t0, %hi(D_800DF2E0)
    addiu $t0, $t0, %lo(D_800DF2E0)
    lw $t3, 0x0($t0)
    li $at, -0x1
    xor $t0, $t3, $at
    andi $t0, $t0, 0xFF00
    or $v0, $v0, $t0
    lui $t2, %hi(MI_INTR_MASK_REG)
    lw $t2, %lo(MI_INTR_MASK_REG)($t2)
    beq $t2, $zero, 1f
     srl $t1, $t3, 16
    li $at, -0x1
    xor $t1, $t1, $at
    andi $t1, $t1, 0x3F
    or $t2, $t2, $t1
1:
    sll $t2, $t2, 16
    or $v0, $v0, $t2
    lui $at, 0x3F                        # 0x003F0000
    and $t0, $a0, $at
    and $t0, $t0, $t3
    srl $t0, $t0, 15
    lui $t2, %hi(D_800E1B00)
    addu $t2, $t2, $t0
    lhu $t2, %lo(D_800E1B00)($t2)
    lui $at, %hi(MI_INTR_MASK_REG)
    sw $t2, %lo(MI_INTR_MASK_REG)($at)
    andi $t0, $a0, 0xFF01
    andi $t1, $t3, 0xFF00
    and $t0, $t0, $t1
    lui $at, 0xFFFF                      # 0xFFFF00FF
    ori $at, $at, 0xFF
    and $t4, $t4, $at
    or $t4, $t4, $t0
    mtc0 $t4, $12                        # Status
    nop
    nop
    jr $ra
     nop

# @library 800A6170 __osDequeueThread
.section .text.__osDequeueThread, "ax", @progbits
.globl __osDequeueThread
__osDequeueThread:
    move $a2, $a0
    lw $a3, 0x0($a2)
    addiu $sp, $sp, -0x8
    beq $a3, $zero, 3f
     nop
1:
    bne $a3, $a1, 2f
     nop
    lw $t6, 0x0($a1)
    b 3f
     sw $t6, 0x0($a2)
2:
    move $a2, $a3
    lw $a3, 0x0($a2)
    bne $a3, $zero, 1b
     nop
3:
    jr $ra
     addiu $sp, $sp, 0x8

# @library 800A61B0 __osDisableInt
.section .text.__osDisableInt, "ax", @progbits
.globl __osDisableInt
__osDisableInt:
    mfc0 $t0, $12                        # Status
    li $at, -0x2
    and $t1, $t0, $at
    mtc0 $t1, $12                        # Status
    andi $v0, $t0, 0x1
    nop
    jr $ra
     nop

# @library 800A61D0 __osRestoreInt
.section .text.__osRestoreInt, "ax", @progbits
.globl __osRestoreInt
__osRestoreInt:
    mfc0 $t0, $12                        # Status
    or $t0, $t0, $a0
    mtc0 $t0, $12                        # Status
    nop
    nop
    jr $ra
     nop

# @library 800A61F0 osGetTime
.section .text.osGetTime, "ax", @progbits
.globl osGetTime
osGetTime:
    addiu $sp, $sp, -0x38
    sw $ra, 0x1C($sp)
    jal __osDisableInt
     sw $s0, 0x18($sp)
    jal func_800ABB40
     move $s0, $v0
    sw $v0, 0x34($sp)
    lui $t7, %hi(D_8015F2B8)
    lw $t7, %lo(D_8015F2B8)($t7)
    lw $t6, 0x34($sp)
    lui $t0, %hi(D_8015F2B0)
    lui $t1, %hi(D_8015F2B4)
    lw $t1, %lo(D_8015F2B4)($t1)
    lw $t0, %lo(D_8015F2B0)($t0)
    subu $t8, $t6, $t7
    sw $t8, 0x30($sp)
    move $a0, $s0
    sw $t1, 0x2C($sp)
    jal __osRestoreInt
     sw $t0, 0x28($sp)
    lw $t9, 0x30($sp)
    lw $t5, 0x2C($sp)
    lw $ra, 0x1C($sp)
    move $t3, $t9
    addu $v1, $t3, $t5
    lw $t4, 0x28($sp)
    li $t2, 0x0
    sltu $at, $v1, $t5
    addu $v0, $at, $t2
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x38
    jr $ra
     addu $v0, $v0, $t4

# @library 800A6280 osSetTimer
.section .text.osSetTimer, "ax", @progbits
.globl osSetTimer
osSetTimer:
    addiu $sp, $sp, -0x20
    sw $a0, 0x20($sp)
    lw $t6, 0x20($sp)
    sw $ra, 0x14($sp)
    sw $a2, 0x28($sp)
    sw $a3, 0x2C($sp)
    sw $zero, 0x0($t6)
    lw $t7, 0x20($sp)
    sw $zero, 0x4($t7)
    lw $t0, 0x20($sp)
    lw $t9, 0x34($sp)
    lw $t8, 0x30($sp)
    sw $t9, 0xC($t0)
    sw $t8, 0x8($t0)
    lw $t2, 0x28($sp)
    lw $t3, 0x2C($sp)
    bne $t2, $zero, 1f
     nop
    beq $t3, $zero, 2f
     nop
1:
    lw $t1, 0x20($sp)
    sw $t2, 0x10($t1)
    b 3f
     sw $t3, 0x14($t1)
2:
    lw $t6, 0x20($sp)
    lw $t4, 0x30($sp)
    lw $t5, 0x34($sp)
    sw $t4, 0x10($t6)
    sw $t5, 0x14($t6)
3:
    lw $t7, 0x38($sp)
    lw $t8, 0x20($sp)
    sw $t7, 0x18($t8)
    lw $t0, 0x20($sp)
    lw $t9, 0x3C($sp)
    sw $t9, 0x1C($t0)
    jal __osInsertTimer
     lw $a0, 0x20($sp)
    lui $t2, %hi(D_800E01A0)
    lw $t2, %lo(D_800E01A0)($t2)
    sw $v0, 0x18($sp)
    sw $v1, 0x1C($sp)
    lw $t1, 0x20($sp)
    lw $t3, 0x0($t2)
    bne $t3, $t1, 4f
     nop
    lw $a0, 0x18($sp)
    jal __osSetTimerIntr
     lw $a1, 0x1C($sp)
4:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    move $v0, $zero
    jr $ra
     nop

# @library 800A6AFC __osEnqueueAndYield
.section .text.__osEnqueueAndYield, "ax", @progbits
.globl __osEnqueueAndYield
__osEnqueueAndYield:
    lui $a1, %hi(D_800E0090)
    lw $a1, %lo(D_800E0090)($a1)
    mfc0 $t0, $12                        # Status
    lw $k1, 0x18($a1)
    ori $t0, $t0, 0x2
    sw $t0, 0x118($a1)
    sd $s0, 0x98($a1)
    sd $s1, 0xA0($a1)
    sd $s2, 0xA8($a1)
    sd $s3, 0xB0($a1)
    sd $s4, 0xB8($a1)
    sd $s5, 0xC0($a1)
    sd $s6, 0xC8($a1)
    sd $s7, 0xD0($a1)
    sd $gp, 0xE8($a1)
    sd $sp, 0xF0($a1)
    sd $fp, 0xF8($a1)
    sd $ra, 0x100($a1)
    beq $k1, $zero, 1f
     sw $ra, 0x11C($a1)
    cfc1 $k1, $31
    sdc1 $f20, 0x180($a1)
    sdc1 $f22, 0x188($a1)
    sdc1 $f24, 0x190($a1)
    sdc1 $f26, 0x198($a1)
    sdc1 $f28, 0x1A0($a1)
    sdc1 $f30, 0x1A8($a1)
    sw $k1, 0x12C($a1)
1:
    lw $k1, 0x118($a1)
    andi $t1, $k1, 0xFF00
    beq $t1, $zero, 2f
     nop
    lui $t0, %hi(D_800DF2E0)
    addiu $t0, $t0, %lo(D_800DF2E0)
    lw $t0, 0x0($t0)
    li $at, -0x1
    xor $t0, $t0, $at
    lui $at, 0xFFFF                      # 0xFFFF00FF
    andi $t0, $t0, 0xFF00
    ori $at, $at, 0xFF
    or $t1, $t1, $t0
    and $k1, $k1, $at
    or $k1, $k1, $t1
    sw $k1, 0x118($a1)
2:
    lui $k1, %hi(MI_INTR_MASK_REG)
    lw $k1, %lo(MI_INTR_MASK_REG)($k1)
    beq $k1, $zero, 3f
     nop
    lui $k0, %hi(D_800DF2E0)
    addiu $k0, $k0, %lo(D_800DF2E0)
    lw $k0, 0x0($k0)
    lw $t0, 0x128($a1)
    li $at, -0x1
    srl $k0, $k0, 16
    xor $k0, $k0, $at
    andi $k0, $k0, 0x3F
    and $k0, $k0, $t0
    or $k1, $k1, $k0
3:
    beq $a0, $zero, 4f
     sw $k1, 0x128($a1)
    jal __osEnqueueThread
     nop
4:
    j func_800A6C54
     nop

# @library 800A6BFC __osEnqueueThread
.section .text.__osEnqueueThread, "ax", @progbits
.globl __osEnqueueThread
__osEnqueueThread:
    lw $t8, 0x0($a0)
    lw $t7, 0x4($a1)
    move $t9, $a0
    lw $t6, 0x4($t8)
    slt $at, $t6, $t7
    bne $at, $zero, 2f
     nop
1:
    move $t9, $t8
    lw $t8, 0x0($t8)
    lw $t6, 0x4($t8)
    slt $at, $t6, $t7
    beq $at, $zero, 1b
     nop
2:
    lw $t8, 0x0($t9)
    sw $t8, 0x0($a1)
    sw $a1, 0x0($t9)
    jr $ra
     sw $a0, 0x8($a1)

# @library 800A6C44 __osPopThread
.section .text.__osPopThread, "ax", @progbits
.globl __osPopThread
__osPopThread:
    lw $v0, 0x0($a0)
    lw $t9, 0x0($v0)
    jr $ra
     sw $t9, 0x0($a0)

# @library 800AA3F0 __osSetSR
.section .text.__osSetSR, "ax", @progbits
.globl __osSetSR
__osSetSR:
    mtc0 $a0, $12                        # Status
    nop
    jr $ra
     nop

# @library 800AA410 __osSetFpcCsr
.section .text.__osSetFpcCsr, "ax", @progbits
.globl __osSetFpcCsr
__osSetFpcCsr:
    cfc1 $v0, $31
    ctc1 $a0, $31
    jr $ra
     nop

# @library 800AA950 osGetThreadPri
.section .text.osGetThreadPri, "ax", @progbits
.globl osGetThreadPri
osGetThreadPri:
    bne $a0, $zero, 1f
     nop
    lui $a0, %hi(D_800E0090)
    lw $a0, %lo(D_800E0090)($a0)
1:
    jr $ra
     lw $v0, 0x4($a0)

# @library 800AB250 osJamMesg
.section .text.osJamMesg, "ax", @progbits
.globl osJamMesg
osJamMesg:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $a0, 0x28($sp)
    sw $a1, 0x2C($sp)
    sw $a2, 0x30($sp)
    sw $s1, 0x18($sp)
    jal __osDisableInt
     sw $s0, 0x14($sp)
    lw $t6, 0x28($sp)
    move $s0, $v0
    lw $t7, 0x8($t6)
    lw $t8, 0x10($t6)
    slt $at, $t7, $t8
    bne $at, $zero, 4f
     nop
1:
    lw $t9, 0x30($sp)
    li $at, 0x1
    bne $t9, $at, 2f
     nop
    lui $t1, %hi(D_800E0090)
    lw $t1, %lo(D_800E0090)($t1)
    li $t0, 0x8
    sh $t0, 0x10($t1)
    lw $a0, 0x28($sp)
    jal __osEnqueueAndYield
     addiu $a0, $a0, 0x4
    b 3f
     nop
2:
    jal __osRestoreInt
     move $a0, $s0
    b 8f
     li $v0, -0x1
3:
    lw $t2, 0x28($sp)
    lw $t3, 0x8($t2)
    lw $t4, 0x10($t2)
    slt $at, $t3, $t4
    beq $at, $zero, 1b
     nop
4:
    lw $t5, 0x28($sp)
    lw $t6, 0xC($t5)
    lw $t7, 0x10($t5)
    addu $t8, $t6, $t7
    addiu $t9, $t8, -0x1
    div $zero, $t9, $t7
    mfhi $t0
    sw $t0, 0xC($t5)
    lw $t2, 0x28($sp)
    lw $t1, 0x2C($sp)
    bne $t7, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $t7, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 6f
     nop
    break 6
6:
    lw $t4, 0xC($t2)
    lw $t3, 0x14($t2)
    sll $t6, $t4, 2
    addu $t8, $t3, $t6
    sw $t1, 0x0($t8)
    lw $t9, 0x28($sp)
    lw $t7, 0x8($t9)
    addiu $t0, $t7, 0x1
    sw $t0, 0x8($t9)
    lw $t5, 0x28($sp)
    lw $t2, 0x0($t5)
    lw $t4, 0x0($t2)
    beq $t4, $zero, 7f
     nop
    jal __osPopThread
     move $a0, $t5
    move $s1, $v0
    jal osStartThread
     move $a0, $s1
7:
    jal __osRestoreInt
     move $a0, $s0
    move $v0, $zero
8:
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 800AB3D0 __osTimerServicesInit
.section .text.__osTimerServicesInit, "ax", @progbits
.globl __osTimerServicesInit
__osTimerServicesInit:
    lui $at, %hi(D_8015F2B0)
    li $t6, 0x0
    li $t7, 0x0
    sw $t7, %lo(D_8015F2B4)($at)
    sw $t6, %lo(D_8015F2B0)($at)
    lui $at, %hi(D_8015F2B8)
    lui $t8, %hi(D_800E01A0)
    lw $t8, %lo(D_800E01A0)($t8)
    sw $zero, %lo(D_8015F2B8)($at)
    lui $at, %hi(D_8015F2BC)
    sw $zero, %lo(D_8015F2BC)($at)
    lui $t9, %hi(D_800E01A0)
    sw $t8, 0x4($t8)
    lw $t9, %lo(D_800E01A0)($t9)
    lui $t1, %hi(D_800E01A0)
    li $t2, 0x0
    lw $t0, 0x4($t9)
    li $t3, 0x0
    lui $t4, %hi(D_800E01A0)
    sw $t0, 0x0($t9)
    lw $t1, %lo(D_800E01A0)($t1)
    lui $t5, %hi(D_800E01A0)
    lui $t8, %hi(D_800E01A0)
    sw $t2, 0x10($t1)
    sw $t3, 0x14($t1)
    lw $t4, %lo(D_800E01A0)($t4)
    lw $t6, 0x10($t4)
    lw $t7, 0x14($t4)
    sw $t6, 0x8($t4)
    sw $t7, 0xC($t4)
    lw $t5, %lo(D_800E01A0)($t5)
    sw $zero, 0x18($t5)
    lw $t8, %lo(D_800E01A0)($t8)
    jr $ra
     sw $zero, 0x1C($t8)

# @library 800AB45C __osTimerInterrupt
.section .text.__osTimerInterrupt, "ax", @progbits
.globl __osTimerInterrupt
__osTimerInterrupt:
    lui $t6, %hi(D_800E01A0)
    lw $t6, %lo(D_800E01A0)($t6)
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    lw $t7, 0x0($t6)
    beq $t7, $t6, 7f
     nop
1:
    lui $t8, %hi(D_800E01A0)
    lw $t8, %lo(D_800E01A0)($t8)
    lw $t9, 0x0($t8)
    bne $t9, $t8, 2f
     sw $t9, 0x24($sp)
    jal func_800AFF40
     move $a0, $zero
    lui $at, %hi(D_8015F2C0)
    b 7f
     sw $zero, %lo(D_8015F2C0)($at)
2:
    jal func_800ABB40
     nop
    sw $v0, 0x20($sp)
    lui $t1, %hi(D_8015F2C0)
    lw $t1, %lo(D_8015F2C0)($t1)
    lw $t0, 0x20($sp)
    lw $t7, 0x24($sp)
    lui $at, %hi(D_8015F2C0)
    subu $t2, $t0, $t1
    sw $t2, 0x1C($sp)
    sw $t0, %lo(D_8015F2C0)($at)
    lw $t6, 0x10($t7)
    lw $t3, 0x1C($sp)
    li $t4, 0x0
    move $t9, $t7
    sltu $at, $t6, $t4
    lw $t7, 0x14($t7)
    bne $at, $zero, 4f
     move $t5, $t3
    sltu $at, $t4, $t6
    bne $at, $zero, 3f
     sltu $at, $t5, $t7
    beq $at, $zero, 4f
     nop
3:
    addiu $t8, $t9, 0x10
    sw $t8, 0x18($sp)
    lw $t3, 0x14($t9)
    lw $t2, 0x10($t9)
    sltu $at, $t3, $t5
    subu $t0, $t2, $t4
    subu $t0, $t0, $at
    subu $t1, $t3, $t5
    sw $t1, 0x14($t9)
    sw $t0, 0x10($t9)
    lw $t6, 0x24($sp)
    lw $a0, 0x10($t6)
    jal __osSetTimerIntr
     lw $a1, 0x14($t6)
    b 7f
     nop
4:
    lw $t7, 0x24($sp)
    lw $t8, 0x0($t7)
    lw $t2, 0x4($t7)
    sw $t8, 0x0($t2)
    lw $t3, 0x24($sp)
    lw $t4, 0x4($t3)
    lw $t5, 0x0($t3)
    sw $t4, 0x4($t5)
    lw $t0, 0x24($sp)
    sw $zero, 0x0($t0)
    lw $t1, 0x24($sp)
    sw $zero, 0x4($t1)
    lw $t9, 0x24($sp)
    lw $t6, 0x18($t9)
    beq $t6, $zero, 5f
     nop
    move $a0, $t6
    lw $a1, 0x1C($t9)
    jal osSendMesg
     move $a2, $zero
5:
    lw $t7, 0x24($sp)
    lw $t8, 0x8($t7)
    lw $t9, 0xC($t7)
    bne $t8, $zero, 6f
     nop
    beq $t9, $zero, 1b
     nop
6:
    sw $t8, 0x10($t7)
    sw $t9, 0x14($t7)
    jal __osInsertTimer
     lw $a0, 0x24($sp)
    b 1b
     nop
7:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800AB5D4 __osSetTimerIntr
.section .text.__osSetTimerIntr, "ax", @progbits
.globl __osSetTimerIntr
__osSetTimerIntr:
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    sw $a0, 0x28($sp)
    jal __osDisableInt
     sw $a1, 0x2C($sp)
    jal func_800ABB40
     sw $v0, 0x1C($sp)
    lui $at, %hi(D_8015F2C0)
    sw $v0, %lo(D_8015F2C0)($at)
    lui $t6, %hi(D_8015F2C0)
    lw $t6, %lo(D_8015F2C0)($t6)
    lw $t1, 0x2C($sp)
    lw $t0, 0x28($sp)
    move $t9, $t6
    addu $t3, $t9, $t1
    li $t8, 0x0
    sltu $at, $t3, $t1
    addu $t2, $at, $t8
    addu $t2, $t2, $t0
    sw $t2, 0x20($sp)
    sw $t3, 0x24($sp)
    jal func_800AFF40
     move $a0, $t3
    jal __osRestoreInt
     lw $a0, 0x1C($sp)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800AB648 __osInsertTimer
.section .text.__osInsertTimer, "ax", @progbits
.globl __osInsertTimer
__osInsertTimer:
    addiu $sp, $sp, -0x38
    sw $ra, 0x14($sp)
    jal __osDisableInt
     sw $a0, 0x38($sp)
    lui $t6, %hi(D_800E01A0)
    lw $t6, %lo(D_800E01A0)($t6)
    sw $v0, 0x24($sp)
    lw $t8, 0x38($sp)
    lw $t7, 0x0($t6)
    sw $t7, 0x34($sp)
    lw $t1, 0x14($t8)
    lw $t0, 0x10($t8)
    sw $t1, 0x2C($sp)
    beq $t7, $t6, 2f
     sw $t0, 0x28($sp)
    lw $t2, 0x10($t7)
    lw $t3, 0x14($t7)
    sltu $at, $t0, $t2
    bne $at, $zero, 2f
     sltu $at, $t2, $t0
    bne $at, $zero, 1f
     sltu $at, $t3, $t1
    beq $at, $zero, 2f
     nop
1:
    addiu $t9, $sp, 0x28
    lw $t8, 0x34($sp)
    sw $t9, 0x20($sp)
    lw $t5, 0x4($t9)
    lw $t4, 0x0($t9)
    lw $t7, 0x14($t8)
    lw $t6, 0x10($t8)
    lui $t8, %hi(D_800E01A0)
    sltu $at, $t5, $t7
    subu $t0, $t4, $t6
    subu $t0, $t0, $at
    subu $t1, $t5, $t7
    sw $t1, 0x4($t9)
    sw $t0, 0x0($t9)
    lw $t2, 0x34($sp)
    lw $t8, %lo(D_800E01A0)($t8)
    lw $t3, 0x0($t2)
    beq $t3, $t8, 2f
     sw $t3, 0x34($sp)
    lw $t4, 0x28($sp)
    lw $t6, 0x10($t3)
    lw $t5, 0x2C($sp)
    lw $t7, 0x14($t3)
    sltu $at, $t6, $t4
    bne $at, $zero, 1b
     nop
    sltu $at, $t4, $t6
    bne $at, $zero, 2f
     sltu $at, $t7, $t5
    bne $at, $zero, 1b
     nop
2:
    lw $t9, 0x38($sp)
    lw $t0, 0x28($sp)
    lw $t1, 0x2C($sp)
    lui $t8, %hi(D_800E01A0)
    sw $t0, 0x10($t9)
    sw $t1, 0x14($t9)
    lw $t8, %lo(D_800E01A0)($t8)
    lw $t2, 0x34($sp)
    beq $t2, $t8, 3f
     nop
    addiu $t3, $t2, 0x10
    sw $t3, 0x1C($sp)
    lw $t5, 0x14($t2)
    lw $t4, 0x10($t2)
    lw $t6, 0x28($sp)
    lw $t7, 0x2C($sp)
    subu $t0, $t4, $t6
    sltu $at, $t5, $t7
    subu $t0, $t0, $at
    subu $t1, $t5, $t7
    sw $t1, 0x14($t2)
    sw $t0, 0x10($t2)
3:
    lw $t9, 0x34($sp)
    lw $t8, 0x38($sp)
    sw $t9, 0x0($t8)
    lw $t3, 0x34($sp)
    lw $t5, 0x38($sp)
    lw $t4, 0x4($t3)
    sw $t4, 0x4($t5)
    lw $t7, 0x34($sp)
    lw $t6, 0x38($sp)
    lw $t0, 0x4($t7)
    sw $t6, 0x0($t0)
    lw $t2, 0x34($sp)
    lw $t1, 0x38($sp)
    sw $t1, 0x4($t2)
    jal __osRestoreInt
     lw $a0, 0x24($sp)
    lw $ra, 0x14($sp)
    lw $v0, 0x28($sp)
    lw $v1, 0x2C($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @library 800AFDA0 __osResetGlobalIntMask
.section .text.__osResetGlobalIntMask, "ax", @progbits
.globl __osResetGlobalIntMask
__osResetGlobalIntMask:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $a0, 0x28($sp)
    jal __osDisableInt
     sw $s0, 0x18($sp)
    lw $t7, 0x28($sp)
    lui $t6, %hi(D_800DF2E0)
    lw $t6, %lo(D_800DF2E0)($t6)
    li $at, -0x402
    and $t8, $t7, $at
    nor $t9, $t8, $zero
    move $s0, $v0
    lui $at, %hi(D_800DF2E0)
    and $t0, $t6, $t9
    sw $t0, %lo(D_800DF2E0)($at)
    jal __osRestoreInt
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800AFEA0 __osSetGlobalIntMask
.section .text.__osSetGlobalIntMask, "ax", @progbits
.globl __osSetGlobalIntMask
__osSetGlobalIntMask:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $a0, 0x28($sp)
    jal __osDisableInt
     sw $s0, 0x18($sp)
    lui $t6, %hi(D_800DF2E0)
    lw $t6, %lo(D_800DF2E0)($t6)
    lw $t7, 0x28($sp)
    move $s0, $v0
    lui $at, %hi(D_800DF2E0)
    or $t8, $t6, $t7
    sw $t8, %lo(D_800DF2E0)($at)
    jal __osRestoreInt
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800AFEF0 osYieldThread
.section .text.osYieldThread, "ax", @progbits
.globl osYieldThread
osYieldThread:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    jal __osDisableInt
     sw $s0, 0x18($sp)
    lui $t7, %hi(D_800E0090)
    lw $t7, %lo(D_800E0090)($t7)
    li $t6, 0x2
    lui $a0, %hi(D_800E0088)
    move $s0, $v0
    addiu $a0, $a0, %lo(D_800E0088)
    jal __osEnqueueAndYield
     sh $t6, 0x10($t7)
    jal __osRestoreInt
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop
