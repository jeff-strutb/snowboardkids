# Threads, messages, events, interrupts and timers.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 800761E0 osSetIntMask
.section .text.osSetIntMask, "ax", @progbits
.globl osSetIntMask
osSetIntMask:
    mfc0 $t4, $12                        # Status
    andi $v0, $t4, 0xFF01
    lui $t0, %hi(D_8009D030)
    addiu $t0, $t0, %lo(D_8009D030)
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
    lui $t2, %hi(D_8009EC60)
    addu $t2, $t2, $t0
    lhu $t2, %lo(D_8009EC60)($t2)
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

# @library 800762B0 osCreateMesgQueue
.section .text.osCreateMesgQueue, "ax", @progbits
.globl osCreateMesgQueue
osCreateMesgQueue:
    lui $v0, %hi(D_8009BB10)
    addiu $v0, $v0, %lo(D_8009BB10)
    sw $v0, 0x0($a0)
    sw $v0, 0x4($a0)
    sw $zero, 0x8($a0)
    sw $zero, 0xC($a0)
    sw $a2, 0x10($a0)
    jr $ra
     sw $a1, 0x14($a0)

# @library 800762E0 osCreateThread
.section .text.osCreateThread, "ax", @progbits
.globl osCreateThread
osCreateThread:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addu $t1, $a3, $zero
    sra $t0, $a3, 31
    lui $a0, %hi(__osCleanupThread)
    addiu $a0, $a0, %lo(__osCleanupThread)
    addu $v1, $a0, $zero
    sra $v0, $a0, 31
    lw $a3, 0x28($sp)
    lui $a0, 0x100                       # 0x01000800
    ori $a0, $a0, 0x800
    sw $ra, 0x14($sp)
    sw $v0, 0x100($s0)
    sw $v1, 0x104($s0)
    ori $v0, $zero, 0xFF03
    sw $v0, 0x118($s0)
    li $v0, 0x3F
    sw $v0, 0x128($s0)
    li $v0, 0x1
    sw $a1, 0x14($s0)
    sw $zero, 0x0($s0)
    sw $zero, 0x8($s0)
    sw $a2, 0x11C($s0)
    sw $t0, 0x38($s0)
    sw $t1, 0x3C($s0)
    sw $a0, 0x12C($s0)
    sw $zero, 0x18($s0)
    sh $v0, 0x10($s0)
    sh $zero, 0x12($s0)
    lw $v0, 0x2C($sp)
    addu $t3, $a3, $zero
    sra $t2, $a3, 31
    sw $v0, 0x4($s0)
    addiu $t3, $t3, -0x10
    sltiu $v0, $t3, -0x10
    addiu $t2, $t2, -0x1
    addu $t2, $t2, $v0
    sw $t2, 0xF0($s0)
    jal __osDisableInt
     sw $t3, 0xF4($s0)
    lui $v1, %hi(D_8009BB1C)
    lw $v1, %lo(D_8009BB1C)($v1)
    addu $a0, $v0, $zero
    lui $at, %hi(D_8009BB1C)
    sw $s0, %lo(D_8009BB1C)($at)
    jal __osRestoreInt
     sw $v1, 0xC($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 800763B0 osRecvMesg
.section .text.osRecvMesg, "ax", @progbits
.globl osRecvMesg
osRecvMesg:
    addiu $sp, $sp, -0x28
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s4, 0x20($sp)
    addu $s4, $a1, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    sw $ra, 0x24($sp)
    sw $s3, 0x1C($sp)
    jal __osDisableInt
     sw $s2, 0x18($sp)
    lw $v1, 0x8($s0)
    bne $v1, $zero, 3f
     addu $s2, $v0, $zero
    li $s3, 0x8
1:
    bne $s1, $zero, 2f
     addu $a0, $s0, $zero
    jal __osRestoreInt
     addu $a0, $s2, $zero
    j 8f
     li $v0, -0x1
2:
    lui $v0, %hi(D_8009BB20)
    lw $v0, %lo(D_8009BB20)($v0)
    jal __osEnqueueAndYield
     sh $s3, 0x10($v0)
    lw $v0, 0x8($s0)
    beq $v0, $zero, 1b
     nop
3:
    beq $s4, $zero, 4f
     nop
    lw $v0, 0xC($s0)
    lw $v1, 0x14($s0)
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    lw $v0, 0x0($v0)
    sw $v0, 0x0($s4)
4:
    lw $v0, 0xC($s0)
    lw $v1, 0x10($s0)
    addiu $v0, $v0, 0x1
    div $zero, $v0, $v1
    bne $v1, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $v1, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 6f
     nop
    break 6
6:
    mfhi $a0
    lw $v0, 0x8($s0)
    lw $v1, 0x4($s0)
    addiu $v0, $v0, -0x1
    sw $v0, 0x8($s0)
    sw $a0, 0xC($s0)
    lw $v0, 0x0($v1)
    beq $v0, $zero, 7f
     nop
    jal __osPopThread
     addiu $a0, $s0, 0x4
    jal osStartThread
     addu $a0, $v0, $zero
7:
    jal __osRestoreInt
     addu $a0, $s2, $zero
    addu $v0, $zero, $zero
8:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 800764E0 osSendMesg
.section .text.osSendMesg, "ax", @progbits
.globl osSendMesg
osSendMesg:
    addiu $sp, $sp, -0x30
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s5, 0x24($sp)
    addu $s5, $a1, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    sw $ra, 0x28($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    jal __osDisableInt
     sw $s1, 0x14($sp)
    lw $v1, 0x8($s0)
    lw $a0, 0x10($s0)
    slt $v1, $v1, $a0
    bne $v1, $zero, 3f
     addu $s1, $v0, $zero
    li $s4, 0x1
    li $s3, 0x8
1:
    beq $s2, $s4, 2f
     addiu $a0, $s0, 0x4
    jal __osRestoreInt
     addu $a0, $s1, $zero
    j 7f
     li $v0, -0x1
2:
    lui $v0, %hi(D_8009BB20)
    lw $v0, %lo(D_8009BB20)($v0)
    jal __osEnqueueAndYield
     sh $s3, 0x10($v0)
    lw $v0, 0x8($s0)
    lw $v1, 0x10($s0)
    slt $v0, $v0, $v1
    beq $v0, $zero, 1b
     nop
3:
    lw $v1, 0xC($s0)
    lw $a0, 0x8($s0)
    lw $v0, 0x10($s0)
    addu $v1, $v1, $a0
    div $zero, $v1, $v0
    bne $v0, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $v0, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 5f
     nop
    break 6
5:
    mfhi $v0
    lw $v1, 0x14($s0)
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    sw $s5, 0x0($v0)
    lw $v0, 0x8($s0)
    lw $v1, 0x0($s0)
    addiu $v0, $v0, 0x1
    sw $v0, 0x8($s0)
    lw $v0, 0x0($v1)
    beq $v0, $zero, 6f
     nop
    jal __osPopThread
     addu $a0, $s0, $zero
    jal osStartThread
     addu $a0, $v0, $zero
6:
    jal __osRestoreInt
     addu $a0, $s1, $zero
    addu $v0, $zero, $zero
7:
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @library 80076610 osSetEventMesg
.section .text.osSetEventMesg, "ax", @progbits
.globl osSetEventMesg
osSetEventMesg:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s2, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal __osDisableInt
     addu $s2, $a2, $zero
    sll $s0, $s0, 3
    lui $v1, %hi(D_800AFDE8)
    addiu $v1, $v1, %lo(D_800AFDE8)
    addu $s0, $s0, $v1
    addu $a0, $v0, $zero
    sw $s1, 0x0($s0)
    jal __osRestoreInt
     sw $s2, 0x4($s0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 80076670 osSetThreadPri
.section .text.osSetThreadPri, "ax", @progbits
.globl osSetThreadPri
osSetThreadPri:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $ra, 0x1C($sp)
    jal __osDisableInt
     sw $s2, 0x18($sp)
    bne $s0, $zero, 1f
     addu $s2, $v0, $zero
    lui $s0, %hi(D_8009BB20)
    lw $s0, %lo(D_8009BB20)($s0)
1:
    lw $v0, 0x4($s0)
    beq $v0, $s1, 3f
     nop
    lui $v0, %hi(D_8009BB20)
    lw $v0, %lo(D_8009BB20)($v0)
    beq $s0, $v0, 2f
     sw $s1, 0x4($s0)
    lhu $v1, 0x10($s0)
    li $v0, 0x1
    beq $v1, $v0, 2f
     nop
    lw $a0, 0x8($s0)
    jal __osDequeueThread
     addu $a1, $s0, $zero
    lw $a0, 0x8($s0)
    jal __osEnqueueThread
     addu $a1, $s0, $zero
2:
    lui $a0, %hi(D_8009BB20)
    lw $a0, %lo(D_8009BB20)($a0)
    lui $v0, %hi(D_8009BB18)
    lw $v0, %lo(D_8009BB18)($v0)
    lw $v1, 0x4($a0)
    lw $v0, 0x4($v0)
    slt $v1, $v1, $v0
    beq $v1, $zero, 3f
     li $v0, 0x2
    sh $v0, 0x10($a0)
    lui $a0, %hi(D_8009BB18)
    jal __osEnqueueAndYield
     addiu $a0, $a0, %lo(D_8009BB18)
3:
    jal __osRestoreInt
     addu $a0, $s2, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 80076740 osStartThread
.section .text.osStartThread, "ax", @progbits
.globl osStartThread
osStartThread:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal __osDisableInt
     sw $s1, 0x14($sp)
    lhu $v1, 0x10($s0)
    addu $s2, $v0, $zero
    li $v0, 0x1
    beq $v1, $v0, 1f
     li $v0, 0x8
    bne $v1, $v0, 5f
     li $v0, 0x2
    sh $v0, 0x10($s0)
    lui $a0, %hi(D_8009BB18)
    addiu $a0, $a0, %lo(D_8009BB18)
    j 4f
     addu $a1, $s0, $zero
1:
    lw $v0, 0x8($s0)
    beql $v0, $zero, 2f
     li $v0, 0x2
    lui $s1, %hi(D_8009BB18)
    addiu $s1, $s1, %lo(D_8009BB18)
    bne $v0, $s1, 3f
     addu $a1, $s0, $zero
    li $v0, 0x2
2:
    sh $v0, 0x10($s0)
    lui $a0, %hi(D_8009BB18)
    addiu $a0, $a0, %lo(D_8009BB18)
    j 4f
     addu $a1, $s0, $zero
3:
    lw $a0, 0x8($s0)
    li $v0, 0x8
    jal __osEnqueueThread
     sh $v0, 0x10($s0)
    lw $a0, 0x8($s0)
    jal __osPopThread
     nop
    addu $a0, $s1, $zero
    addu $a1, $v0, $zero
4:
    jal __osEnqueueThread
     nop
5:
    lui $a0, %hi(D_8009BB20)
    lw $a0, %lo(D_8009BB20)($a0)
    bne $a0, $zero, 6f
     nop
    jal __osDispatchThread
     nop
    j 7f
     nop
6:
    lui $v0, %hi(D_8009BB18)
    lw $v0, %lo(D_8009BB18)($v0)
    lw $v1, 0x4($a0)
    lw $v0, 0x4($v0)
    slt $v1, $v1, $v0
    beq $v1, $zero, 7f
     li $v0, 0x2
    sh $v0, 0x10($a0)
    lui $a0, %hi(D_8009BB18)
    jal __osEnqueueAndYield
     addiu $a0, $a0, %lo(D_8009BB18)
7:
    jal __osRestoreInt
     addu $a0, $s2, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 80076860 __osDequeueThread
.section .text.__osDequeueThread, "ax", @progbits
.globl __osDequeueThread
__osDequeueThread:
    lw $v0, 0x0($a0)
    beq $v0, $zero, 3f
     nop
1:
    bnel $v0, $a1, 2f
     addu $a0, $v0, $zero
    lw $v0, 0x0($v0)
    j 3f
     sw $v0, 0x0($a0)
2:
    lw $v0, 0x0($v0)
    bne $v0, $zero, 1b
     nop
3:
    jr $ra
     nop

# @library 8007E630 __osExceptionPreamble
.section .text.__osExceptionPreamble, "ax", @progbits
.globl __osExceptionPreamble
__osExceptionPreamble:
    lui $k0, %hi(__osException)
    addiu $k0, $k0, %lo(__osException)
    jr $k0
     nop

# @library 8007E640 __osException
.section .text.__osException, "ax", @progbits
.globl __osException
__osException:
    lui $k0, %hi(D_800A8B18)
    addiu $k0, $k0, %lo(D_800A8B18)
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
    addu $t0, $k0, $zero
    lui $k0, %hi(D_8009BB20)
    lw $k0, %lo(D_8009BB20)($k0)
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
    mflo $t0
    sd $t0, 0x108($k0)
    mfhi $t0
    sd $t0, 0x110($k0)
    lw $k1, 0x118($k0)
    andi $t1, $k1, 0xFF00
    beq $t1, $zero, 1f
     nop
    lui $t0, %hi(D_8009D030)
    addiu $t0, $t0, %lo(D_8009D030)
    lw $t0, 0x0($t0)
    li $at, -0x1
    xor $t2, $t0, $at
    andi $t2, $t2, 0xFF00
    or $t4, $t1, $t2
    lui $at, 0xFFFF                      # 0xFFFF00FF
    ori $at, $at, 0xFF
    and $t3, $k1, $at
    or $t3, $t3, $t4
    sw $t3, 0x118($k0)
    andi $t0, $t0, 0xFF00
    and $t1, $t1, $t0
    lui $at, 0xFFFF                      # 0xFFFF00FF
    ori $at, $at, 0xFF
    and $k1, $k1, $at
    or $k1, $k1, $t1
1:
    lui $t1, %hi(MI_INTR_MASK_REG)
    lw $t1, %lo(MI_INTR_MASK_REG)($t1)
    beq $t1, $zero, 2f
     nop
    lui $t0, %hi(D_8009D030)
    addiu $t0, $t0, %lo(D_8009D030)
    lw $t0, 0x0($t0)
    srl $t0, $t0, 16
    li $at, -0x1
    xor $t0, $t0, $at
    andi $t0, $t0, 0x3F
    lw $t4, 0x128($k0)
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
    beq $t1, $t2, 17f
     nop
    li $t2, 0x2C
    beq $t1, $t2, send_mesg_plus_BC
     nop
    li $t2, 0x0
    bne $t1, $t2, 20f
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
    lui $at, %hi(D_8009EF20)
    addu $at, $at, $t2
    lbu $t2, %lo(D_8009EF20)($at)
    lui $at, %hi(D_8009EF40)
    addu $at, $at, $t2
    lw $t2, %lo(D_8009EF40)($at)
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
    li $a0, 0x18
    jal send_mesg
     nop
    lui $at, 0xFFFF                      # 0xFFFF7FFF
    ori $at, $at, 0x7FFF
    b 4b
     and $s0, $s0, $at
    li $at, -0x801
    and $s0, $s0, $at
    lui $t1, %hi(D_8009CFF0)
    addiu $t1, $t1, %lo(D_8009CFF0)
    addi $t1, $t1, 0x8
    lw $t2, 0x0($t1)
    beq $t2, $zero, 6f
     nop
    jalr $t2
     lw $sp, 0x4($t1)
    beq $v0, $zero, 6f
     li $a0, 0x10
    b 18f
     nop
6:
    jal send_mesg
     nop
    b 4b
     nop
    lui $s1, %hi(MI_INTR_REG)
    lw $s1, %lo(MI_INTR_REG)($s1)
    lui $t0, %hi(D_8009D030)
    addiu $t0, $t0, %lo(D_8009D030)
    lw $t0, 0x0($t0)
    srl $t0, $t0, 16
    and $s1, $s1, $t0
    andi $t1, $s1, 0x1
    beq $t1, $zero, 8f
     nop
    andi $s1, $s1, 0x3E
    lui $t4, %hi(SP_STATUS_REG)
    lw $t4, %lo(SP_STATUS_REG)($t4)
    ori $t1, $zero, 0x8008
    lui $at, %hi(SP_STATUS_REG)
    sw $t1, %lo(SP_STATUS_REG)($at)
    andi $t4, $t4, 0x300
    beq $t4, $zero, 7f
     nop
    jal send_mesg
     li $a0, 0x20
    beq $s1, $zero, 15f
     nop
    b 8f
     nop
7:
    jal send_mesg
     li $a0, 0x58
    beq $s1, $zero, 15f
     nop
8:
    andi $t1, $s1, 0x8
    beq $t1, $zero, 9f
     nop
    andi $s1, $s1, 0x37
    lui $at, %hi(VI_CURRENT_REG)
    sw $zero, %lo(VI_CURRENT_REG)($at)
    jal send_mesg
     li $a0, 0x38
    beq $s1, $zero, 15f
     nop
9:
    andi $t1, $s1, 0x4
    beq $t1, $zero, 10f
     nop
    andi $s1, $s1, 0x3B
    li $t1, 0x1
    lui $at, %hi(AI_STATUS_REG)
    sw $t1, %lo(AI_STATUS_REG)($at)
    jal send_mesg
     li $a0, 0x30
    beq $s1, $zero, 15f
     nop
10:
    andi $t1, $s1, 0x2
    beq $t1, $zero, 11f
     nop
    andi $s1, $s1, 0x3D
    lui $at, %hi(SI_STATUS_REG)
    sw $zero, %lo(SI_STATUS_REG)($at)
    jal send_mesg
     li $a0, 0x28
    beq $s1, $zero, 15f
     nop
11:
    andi $t1, $s1, 0x10
    beq $t1, $zero, 14f
     nop
    andi $s1, $s1, 0x2F
    li $t1, 0x2
    lui $at, %hi(PI_STATUS_REG)
    sw $t1, %lo(PI_STATUS_REG)($at)
    lui $t1, %hi(D_8009D018)
    addiu $t1, $t1, %lo(D_8009D018)
    lw $t2, 0x0($t1)
    beq $t2, $zero, 12f
     nop
    lw $sp, 0x4($t1)
    jalr $t2
     addu $a0, $v0, $zero
    bne $v0, $zero, 13f
     nop
12:
    jal send_mesg
     li $a0, 0x40
13:
    beq $s1, $zero, 15f
     nop
14:
    andi $t1, $s1, 0x20
    beq $t1, $zero, 15f
     nop
    andi $s1, $s1, 0x1F
    li $t1, 0x800
    lui $at, %hi(MI_MODE_REG)
    sw $t1, %lo(MI_MODE_REG)($at)
    jal send_mesg
     li $a0, 0x48
15:
    li $at, -0x401
    b 4b
     and $s0, $s0, $at
    lw $k1, 0x118($k0)
    li $at, -0x1001
    and $k1, $k1, $at
    sw $k1, 0x118($k0)
    lui $t1, %hi(D_8009D02C)
    addiu $t1, $t1, %lo(D_8009D02C)
    lw $t2, 0x0($t1)
    beq $t2, $zero, 16f
     nop
    li $at, -0x1001
    b 18f
     and $s0, $s0, $at
16:
    li $t2, 0x1
    sw $t2, 0x0($t1)
    jal send_mesg
     li $a0, 0x70
    li $at, -0x1001
    and $s0, $s0, $at
    lui $t2, %hi(D_8009BB18)
    lw $t2, %lo(D_8009BB18)($t2)
    lw $k1, 0x118($t2)
    li $at, -0x1001
    and $k1, $k1, $at
    b 18f
     sw $k1, 0x118($t2)
    li $at, -0x201
    and $t0, $t0, $at
    mtc0 $t0, $13                        # Cause
    li $a0, 0x8
    jal send_mesg
     nop
    li $at, -0x201
    b 4b
     and $s0, $s0, $at
    li $at, -0x101
    and $t0, $t0, $at
    mtc0 $t0, $13                        # Cause
    li $a0, 0x0
    jal send_mesg
     nop
    li $at, -0x101
    b 4b
     and $s0, $s0, $at
17:
    li $t1, 0x1
    sh $t1, 0x12($k0)
    jal send_mesg
     li $a0, 0x50
    b 18f
     nop
18:
    lw $t1, 0x4($k0)
    lui $t2, %hi(D_8009BB18)
    lw $t2, %lo(D_8009BB18)($t2)
    lw $t3, 0x4($t2)
    slt $at, $t1, $t3
    beq $at, $zero, 19f
     nop
    addu $a1, $k0, $zero
    lui $a0, %hi(D_8009BB18)
    jal __osEnqueueThread
     addiu $a0, $a0, %lo(D_8009BB18)
    j __osDispatchThread
     nop
.globl __osException_plus_534
__osException_plus_534:
19:
    lui $t1, %hi(D_8009BB18)
    addiu $t1, $t1, %lo(D_8009BB18)
    lw $t2, 0x0($t1)
    sw $t2, 0x0($k0)
    j __osDispatchThread
     sw $k0, 0x0($t1)
.globl __osException_plus_54C
__osException_plus_54C:
20:
    lui $at, %hi(D_8009BB24)
    sw $k0, %lo(D_8009BB24)($at)
    li $t1, 0x1
    sh $t1, 0x10($k0)
    li $t1, 0x2
    sh $t1, 0x12($k0)
    mfc0 $t2, $8                         # BadVAddr
    sw $t2, 0x124($k0)
    jal send_mesg
     li $a0, 0x60
    j __osDispatchThread
     nop

# @library 8007EBBC send_mesg
.section .text.send_mesg, "ax", @progbits
.globl send_mesg
send_mesg:
    addu $s2, $ra, $zero
    lui $t2, %hi(D_800AFDE8)
    addiu $t2, $t2, %lo(D_800AFDE8)
    addu $t2, $t2, $a0
    lw $t1, 0x0($t2)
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
    mfhi $t5
    lw $t4, 0x14($t1)
    li $at, 0x4
    mult $t5, $at
    mflo $t5
    addu $t4, $t4, $t5
    lw $t5, 0x4($t2)
    sw $t5, 0x0($t4)
    addiu $t2, $t3, 0x1
    sw $t2, 0x8($t1)
    lw $t2, 0x0($t1)
    lw $t3, 0x0($t2)
    beq $t3, $zero, 3f
     nop
    jal __osPopThread
     addu $a0, $t1, $zero
    addu $t2, $v0, $zero
    addu $a1, $t2, $zero
    lui $a0, %hi(D_8009BB18)
    jal __osEnqueueThread
     addiu $a0, $a0, %lo(D_8009BB18)
3:
    jr $s2
     nop
.globl send_mesg_plus_BC
send_mesg_plus_BC:
    lui $at, 0x3000                      # 0x30000000
    and $t1, $t0, $at
    srl $t1, $t1, 28
    li $t2, 0x1
    bne $t1, $t2, __osException_plus_54C
     nop
    li $t1, 0x1
    sw $t1, 0x18($k0)
    lw $k1, 0x118($k0)
    lui $at, 0x2000                      # 0x20000000
    or $k1, $k1, $at
    b __osException_plus_534
     sw $k1, 0x118($k0)

# @library 8007ECAC __osEnqueueAndYield
.section .text.__osEnqueueAndYield, "ax", @progbits
.globl __osEnqueueAndYield
__osEnqueueAndYield:
    lui $a1, %hi(D_8009BB20)
    lw $a1, %lo(D_8009BB20)($a1)
    mfc0 $t0, $12                        # Status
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
    sw $ra, 0x11C($a1)
    lw $k1, 0x18($a1)
    beq $k1, $zero, 1f
     nop
    cfc1 $k1, $31
    nop
    sw $k1, 0x12C($a1)
    sdc1 $f20, 0x180($a1)
    sdc1 $f22, 0x188($a1)
    sdc1 $f24, 0x190($a1)
    sdc1 $f26, 0x198($a1)
    sdc1 $f28, 0x1A0($a1)
    sdc1 $f30, 0x1A8($a1)
1:
    lw $k1, 0x118($a1)
    andi $t1, $k1, 0xFF00
    beq $t1, $zero, 2f
     nop
    lui $t0, %hi(D_8009D030)
    addiu $t0, $t0, %lo(D_8009D030)
    lw $t0, 0x0($t0)
    li $at, -0x1
    xor $t0, $t0, $at
    andi $t0, $t0, 0xFF00
    or $t1, $t1, $t0
    lui $at, 0xFFFF                      # 0xFFFF00FF
    ori $at, $at, 0xFF
    and $k1, $k1, $at
    or $k1, $k1, $t1
    sw $k1, 0x118($a1)
2:
    lui $k1, %hi(MI_INTR_MASK_REG)
    lw $k1, %lo(MI_INTR_MASK_REG)($k1)
    beq $k1, $zero, 3f
     nop
    lui $k0, %hi(D_8009D030)
    addiu $k0, $k0, %lo(D_8009D030)
    lw $k0, 0x0($k0)
    srl $k0, $k0, 16
    li $at, -0x1
    xor $k0, $k0, $at
    andi $k0, $k0, 0x3F
    lw $t0, 0x128($a1)
    and $k0, $k0, $t0
    or $k1, $k1, $k0
3:
    beq $a0, $zero, 4f
     sw $k1, 0x128($a1)
    jal __osEnqueueThread
     nop
4:
    j __osDispatchThread
     nop

# @library 8007EDB4 __osEnqueueThread
.section .text.__osEnqueueThread, "ax", @progbits
.globl __osEnqueueThread
__osEnqueueThread:
    addu $t9, $a0, $zero
    lw $t8, 0x0($a0)
    lw $t7, 0x4($a1)
    lw $t6, 0x4($t8)
    slt $at, $t6, $t7
    bne $at, $zero, 2f
     nop
1:
    addu $t9, $t8, $zero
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

# @library 8007EDFC __osPopThread
.section .text.__osPopThread, "ax", @progbits
.globl __osPopThread
__osPopThread:
    lw $v0, 0x0($a0)
    lw $t9, 0x0($v0)
    jr $ra
     sw $t9, 0x0($a0)

# @library 8007EE0C __osDispatchThread
.section .text.__osDispatchThread, "ax", @progbits
.globl __osDispatchThread
__osDispatchThread:
    lui $a0, %hi(D_8009BB18)
    jal __osPopThread
     addiu $a0, $a0, %lo(D_8009BB18)
    lui $at, %hi(D_8009BB20)
    sw $v0, %lo(D_8009BB20)($at)
    li $t0, 0x4
    sh $t0, 0x10($v0)
    addu $k0, $v0, $zero
    lw $k1, 0x118($k0)
    lui $t0, %hi(D_8009D030)
    addiu $t0, $t0, %lo(D_8009D030)
    lw $t0, 0x0($t0)
    andi $t0, $t0, 0xFF00
    andi $t1, $k1, 0xFF00
    and $t1, $t1, $t0
    lui $at, 0xFFFF                      # 0xFFFF00FF
    ori $at, $at, 0xFF
    and $k1, $k1, $at
    or $k1, $k1, $t1
    mtc0 $k1, $12                        # Status
    ld $at, 0x20($k0)
    ld $v0, 0x28($k0)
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
    ld $sp, 0xF0($k0)
    ld $fp, 0xF8($k0)
    ld $ra, 0x100($k0)
    ld $k1, 0x108($k0)
    mtlo $k1
    ld $k1, 0x110($k0)
    mthi $k1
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
    lui $k0, %hi(D_8009D030)
    addiu $k0, $k0, %lo(D_8009D030)
    lw $k0, 0x0($k0)
    srl $k0, $k0, 16
    and $k1, $k1, $k0
    sll $k1, $k1, 1
    lui $k0, %hi(D_8009EC60)
    addiu $k0, $k0, %lo(D_8009EC60)
    addu $k1, $k1, $k0
    lhu $k1, 0x0($k1)
    lui $k0, 0xA430                      # 0xA430000C
    ori $k0, $k0, 0xC
    sw $k1, 0x0($k0)
    nop
    nop
    nop
    nop
    eret

# @library 8007EF88 __osCleanupThread
.section .text.__osCleanupThread, "ax", @progbits
.globl __osCleanupThread
__osCleanupThread:
    addu $a0, $zero, $zero
    jal osDestroyThread
     nop

# @library 8007EFA0 osInitialize
.section .text.osInitialize, "ax", @progbits
.globl osInitialize
osInitialize:
    addiu $sp, $sp, -0x20
    li $v0, 0x1
    sw $ra, 0x18($sp)
    sw $zero, 0x14($sp)
    lui $at, %hi(D_800AFE88)
    jal __osGetSR
     sw $v0, %lo(D_800AFE88)($at)
    lui $a0, 0x2000                      # 0x20000000
    jal __osSetSR
     or $a0, $v0, $a0
    lui $a0, 0x100                       # 0x01000800
    jal __osSetFpcCsr
     ori $a0, $a0, 0x800
    lui $a0, 0x1FC0                      # 0x1FC007FC
1:
    ori $a0, $a0, 0x7FC
    jal __osSiRawReadIo
     addiu $a1, $sp, 0x10
    bne $v0, $zero, 1b
     lui $a0, 0x1FC0                      # 0x1FC00000
2:
    lw $a1, 0x10($sp)
    lui $a0, 0x1FC0                      # 0x1FC007FC
    ori $a0, $a0, 0x7FC
    jal __osSiRawWriteIo
     ori $a1, $a1, 0x8
    bne $v0, $zero, 2b
     nop
    lui $v0, %hi(__osExceptionPreamble)
    addiu $v0, $v0, %lo(__osExceptionPreamble)
    lui $a2, %hi(UT_VEC+0xC)
    lw $v1, 0x0($v0)
    lw $a0, 0x4($v0)
    lw $a1, 0x8($v0)
    sw $v1, %lo(UT_VEC)($a2)
    sw $a0, %lo(UT_VEC+0x4)($a2)
    sw $a1, %lo(UT_VEC+0x8)($a2)
    lw $v1, 0xC($v0)
    sw $v1, %lo(UT_VEC+0xC)($a2)
    lui $a2, 0x8000                      # 0x80000080
    ori $a2, $a2, 0x80
    lw $v1, 0x0($v0)
    lw $a0, 0x4($v0)
    lw $a1, 0x8($v0)
    sw $v1, 0x0($a2)
    sw $a0, 0x4($a2)
    sw $a1, 0x8($a2)
    lw $v1, 0xC($v0)
    sw $v1, 0xC($a2)
    lui $a2, 0x8000                      # 0x80000100
    ori $a2, $a2, 0x100
    lw $v1, 0x0($v0)
    lw $a0, 0x4($v0)
    lw $a1, 0x8($v0)
    sw $v1, 0x0($a2)
    sw $a0, 0x4($a2)
    sw $a1, 0x8($a2)
    lw $v1, 0xC($v0)
    sw $v1, 0xC($a2)
    lui $a2, 0x8000                      # 0x80000180
    ori $a2, $a2, 0x180
    lw $v1, 0x0($v0)
    lw $a0, 0x4($v0)
    lw $a1, 0x8($v0)
    sw $v1, 0x0($a2)
    sw $a0, 0x4($a2)
    sw $a1, 0x8($a2)
    lw $v1, 0xC($v0)
    sw $v1, 0xC($a2)
    lui $a0, 0x8000                      # 0x80000000
    jal osWritebackDCache
     li $a1, 0x190
    lui $a0, 0x8000                      # 0x80000000
    jal osInvalICache
     li $a1, 0x190
    jal createSpeedParam
     nop
    jal osUnmapTLBAll
     nop
    jal osMapTLBRdb
     nop
    li $a0, 0x4
    jal osPiRawReadIo
     addiu $a1, $sp, 0x14
    lw $v1, 0x14($sp)
    li $v0, -0x10
    and $a0, $v1, $v0
    beq $a0, $zero, 3f
     sw $a0, 0x14($sp)
    addu $v1, $a0, $zero
    addu $v0, $zero, $zero
    lui $at, %hi(D_8009D020)
    sw $v0, %lo(D_8009D020)($at)
    lui $at, %hi(D_8009D024)
    sw $v1, %lo(D_8009D024)($at)
3:
    lui $v0, %hi(D_8009D020)
    lw $v0, %lo(D_8009D020)($v0)
    lui $v1, %hi(D_8009D024)
    lw $v1, %lo(D_8009D024)($v1)
    sll $a0, $v0, 1
    srl $a2, $v1, 31
    or $a0, $a0, $a2
    sll $a1, $v1, 1
    addu $a1, $a1, $v1
    sltu $a2, $a1, $v1
    addu $a0, $a0, $v0
    addu $a0, $a0, $a2
    li $a2, 0x0
    jal __udivdi3
     li $a3, 0x4
    lui $a0, %hi(osResetType)
    lw $a0, %lo(osResetType)($a0)
    lui $at, %hi(D_8009D020)
    sw $v0, %lo(D_8009D020)($at)
    lui $at, %hi(D_8009D024)
    bne $a0, $zero, 4f
     sw $v1, %lo(D_8009D024)($at)
    lui $a0, %hi(osAppNMIBuffer)
    addiu $a0, $a0, %lo(osAppNMIBuffer)
    jal bzero
     li $a1, 0x40
4:
    lui $v1, %hi(tv_kind)
    lw $v1, %lo(tv_kind)($v1)
    bnel $v1, $zero, 5f
     li $v0, 0x2
    lui $v0, 0x2F5                       # 0x02F5B2D2
    j 7f
     ori $v0, $v0, 0xB2D2
5:
    bne $v1, $v0, 6f
     lui $v0, 0x2E6                       # 0x02E6025C
    j 7f
     ori $v0, $v0, 0x25C
6:
    ori $v0, $v0, 0xD354
7:
    lui $at, %hi(D_8009D028)
    sw $v0, %lo(D_8009D028)($at)
    lui $v1, 0xA450                      # 0xA4500008
    ori $v1, $v1, 0x8
    lui $a0, 0xA450                      # 0xA4500010
    ori $a0, $a0, 0x10
    lui $a1, 0xA450                      # 0xA4500014
    ori $a1, $a1, 0x14
    li $v0, 0x1
    sw $v0, 0x0($v1)
    li $v0, 0x3FFF
    sw $v0, 0x0($a0)
    li $v0, 0xF
    sw $v0, 0x0($a1)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007F2C0 osGetCount
.section .text.osGetCount, "ax", @progbits
.globl osGetCount
osGetCount:
    mfc0 $v0, $9                         # Count
    jr $ra
     nop

# @library 8007F2D0 __osGetSR
.section .text.__osGetSR, "ax", @progbits
.globl __osGetSR
__osGetSR:
    mfc0 $v0, $12                        # Status
    jr $ra
     nop

# @library 8007F2E0 __osDisableInt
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

# @library 8007F300 __osRestoreInt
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

# @library 8007F3E0 __osSetFpcCsr
.section .text.__osSetFpcCsr, "ax", @progbits
.globl __osSetFpcCsr
__osSetFpcCsr:
    cfc1 $v0, $31
    ctc1 $a0, $31
    jr $ra
     nop

# @library 8007F3F0 __osSetSR
.section .text.__osSetSR, "ax", @progbits
.globl __osSetSR
__osSetSR:
    mtc0 $a0, $12                        # Status
    nop
    jr $ra
     nop

# @library 8007F530 osDestroyThread
.section .text.osDestroyThread, "ax", @progbits
.globl osDestroyThread
osDestroyThread:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal __osDisableInt
     sw $s1, 0x14($sp)
    bne $s0, $zero, 1f
     addu $s1, $v0, $zero
    lui $s0, %hi(D_8009BB20)
    j 2f
     lw $s0, %lo(D_8009BB20)($s0)
1:
    lhu $v1, 0x10($s0)
    li $v0, 0x1
    beq $v1, $v0, 2f
     nop
    lw $a0, 0x8($s0)
    jal __osDequeueThread
     addu $a1, $s0, $zero
2:
    lui $v0, %hi(D_8009BB1C)
    lw $v0, %lo(D_8009BB1C)($v0)
    bne $v0, $s0, 4f
     addu $v1, $v0, $zero
    lw $v0, 0xC($s0)
    lui $at, %hi(D_8009BB1C)
    j 6f
     sw $v0, %lo(D_8009BB1C)($at)
3:
    lw $v0, 0xC($s0)
    j 6f
     sw $v0, 0xC($v1)
4:
    lw $v0, 0xC($v1)
    beq $v0, $zero, 6f
     nop
5:
    beq $v0, $s0, 3b
     nop
    addu $v1, $v0, $zero
    lw $v0, 0xC($v0)
    bne $v0, $zero, 5b
     nop
6:
    lui $v0, %hi(D_8009BB20)
    lw $v0, %lo(D_8009BB20)($v0)
    bne $s0, $v0, 7f
     nop
    jal __osDispatchThread
     nop
7:
    jal __osRestoreInt
     addu $a0, $s1, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007F600 osGetThreadPri
.section .text.osGetThreadPri, "ax", @progbits
.globl osGetThreadPri
osGetThreadPri:
    bne $a0, $zero, 1f
     nop
    lui $a0, %hi(D_8009BB20)
    lw $a0, %lo(D_8009BB20)($a0)
1:
    jr $ra
     lw $v0, 0x4($a0)

# @library 8007F620 osGetTime
.section .text.osGetTime, "ax", @progbits
.globl osGetTime
osGetTime:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal __osDisableInt
     sw $s0, 0x10($sp)
    jal osGetCount
     addu $s4, $v0, $zero
    lui $v1, %hi(D_800A8A9C)
    lw $v1, %lo(D_800A8A9C)($v1)
    lui $s2, %hi(D_800AB0A0)
    lw $s2, %lo(D_800AB0A0)($s2)
    lui $s3, %hi(D_800AB0A4)
    lw $s3, %lo(D_800AB0A4)($s3)
    addu $a0, $s4, $zero
    jal __osRestoreInt
     subu $s0, $v0, $v1
    addu $s1, $s0, $zero
    addu $s0, $zero, $zero
    addu $v1, $s3, $s1
    sltu $a0, $v1, $s1
    addu $v0, $s2, $s0
    addu $v0, $v0, $a0
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 8007F6B0 osJamMesg
.section .text.osJamMesg, "ax", @progbits
.globl osJamMesg
osJamMesg:
    addiu $sp, $sp, -0x30
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s5, 0x24($sp)
    addu $s5, $a1, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    sw $ra, 0x28($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    jal __osDisableInt
     sw $s1, 0x14($sp)
    lw $v1, 0x8($s0)
    lw $a0, 0x10($s0)
    slt $v1, $v1, $a0
    bne $v1, $zero, 3f
     addu $s1, $v0, $zero
    li $s4, 0x1
    li $s3, 0x8
1:
    beq $s2, $s4, 2f
     addiu $a0, $s0, 0x4
    jal __osRestoreInt
     addu $a0, $s1, $zero
    j 7f
     li $v0, -0x1
2:
    lui $v0, %hi(D_8009BB20)
    lw $v0, %lo(D_8009BB20)($v0)
    jal __osEnqueueAndYield
     sh $s3, 0x10($v0)
    lw $v0, 0x8($s0)
    lw $v1, 0x10($s0)
    slt $v0, $v0, $v1
    beq $v0, $zero, 1b
     nop
3:
    lw $v0, 0xC($s0)
    lw $v1, 0x10($s0)
    addu $v0, $v0, $v1
    addiu $v0, $v0, -0x1
    div $zero, $v0, $v1
    bne $v1, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $v1, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 5f
     nop
    break 6
5:
    mfhi $v1
    lw $v0, 0x14($s0)
    sw $v1, 0xC($s0)
    sll $v1, $v1, 2
    addu $v1, $v1, $v0
    sw $s5, 0x0($v1)
    lw $v0, 0x8($s0)
    lw $v1, 0x0($s0)
    addiu $v0, $v0, 0x1
    sw $v0, 0x8($s0)
    lw $v0, 0x0($v1)
    beq $v0, $zero, 6f
     nop
    jal __osPopThread
     addu $a0, $s0, $zero
    jal osStartThread
     addu $a0, $v0, $zero
6:
    jal __osRestoreInt
     addu $a0, $s1, $zero
    addu $v0, $zero, $zero
7:
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @library 8007F7F0 osSetTimer
.section .text.osSetTimer, "ax", @progbits
.globl osSetTimer
osSetTimer:
    addiu $sp, $sp, -0x18
    lw $v0, 0x28($sp)
    lw $v1, 0x2C($sp)
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    sw $zero, 0x0($s0)
    sw $zero, 0x4($s0)
    sw $a2, 0x10($s0)
    sw $a3, 0x14($s0)
    sw $v0, 0x8($s0)
    sw $v1, 0xC($s0)
    lw $a1, 0x30($sp)
    lw $t0, 0x34($sp)
    bne $a2, $zero, 1f
     addu $a0, $s0, $zero
    bnel $a3, $zero, 2f
     sw $a1, 0x18($s0)
    sw $v0, 0x10($s0)
    sw $v1, 0x14($s0)
    addu $a0, $s0, $zero
1:
    sw $a1, 0x18($s0)
2:
    jal __osInsertTimer
     sw $t0, 0x1C($s0)
    lui $a0, %hi(D_8009D040)
    lw $a0, %lo(D_8009D040)($a0)
    lw $a0, 0x0($a0)
    bnel $a0, $s0, 3f
     addu $v0, $zero, $zero
    addu $a0, $v0, $zero
    jal __osSetTimerIntr
     addu $a1, $v1, $zero
    addu $v0, $zero, $zero
3:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007F890 __osTimerServicesInit
.section .text.__osTimerServicesInit, "ax", @progbits
.globl __osTimerServicesInit
__osTimerServicesInit:
    lui $v0, %hi(D_8009D040)
    lw $v0, %lo(D_8009D040)($v0)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    lui $at, %hi(D_800AB0A0)
    sw $a0, %lo(D_800AB0A0)($at)
    lui $at, %hi(D_800AB0A4)
    sw $a1, %lo(D_800AB0A4)($at)
    lui $at, %hi(D_800A8A9C)
    sw $zero, %lo(D_800A8A9C)($at)
    lui $at, %hi(D_800AB04C)
    sw $zero, %lo(D_800AB04C)($at)
    sw $a0, 0x10($v0)
    sw $a1, 0x14($v0)
    sw $a0, 0x8($v0)
    sw $a1, 0xC($v0)
    sw $v0, 0x4($v0)
    sw $v0, 0x0($v0)
    sw $zero, 0x18($v0)
    jr $ra
     sw $zero, 0x1C($v0)

# @library 8007F8E4 __osTimerInterrupt
.section .text.__osTimerInterrupt, "ax", @progbits
.globl __osTimerInterrupt
__osTimerInterrupt:
    lui $v1, %hi(D_8009D040)
    lw $v1, %lo(D_8009D040)($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x0($v1)
    beq $v0, $v1, 7f
     nop
1:
    lui $v0, %hi(D_8009D040)
    lw $v0, %lo(D_8009D040)($v0)
    lw $s0, 0x0($v0)
    bne $s0, $v0, 2f
     nop
    jal __osSetCompare
     addu $a0, $zero, $zero
    lui $at, %hi(D_800AB47C)
    j 7f
     sw $zero, %lo(D_800AB47C)($at)
2:
    jal osGetCount
     nop
    lui $v1, %hi(D_800AB47C)
    lw $v1, %lo(D_800AB47C)($v1)
    lui $at, %hi(D_800AB47C)
    sw $v0, %lo(D_800AB47C)($at)
    subu $v0, $v0, $v1
    lw $v1, 0x10($s0)
    addu $a3, $v0, $zero
    addu $a2, $zero, $zero
    sltu $v0, $a2, $v1
    bne $v0, $zero, 3f
     nop
    bne $v1, $a2, 4f
     nop
    lw $v0, 0x14($s0)
    sltu $v0, $a3, $v0
    beq $v0, $zero, 4f
     nop
3:
    lw $a0, 0x10($s0)
    lw $a1, 0x14($s0)
    sltu $v0, $a1, $a3
    subu $a1, $a1, $a3
    subu $a0, $a0, $a2
    subu $a0, $a0, $v0
    sw $a0, 0x10($s0)
    jal __osSetTimerIntr
     sw $a1, 0x14($s0)
    j 7f
     nop
4:
    lw $v1, 0x4($s0)
    lw $v0, 0x0($s0)
    sw $v0, 0x0($v1)
    lw $v1, 0x0($s0)
    lw $v0, 0x4($s0)
    sw $v0, 0x4($v1)
    lw $a0, 0x18($s0)
    sw $zero, 0x0($s0)
    beq $a0, $zero, 5f
     sw $zero, 0x4($s0)
    lw $a1, 0x1C($s0)
    jal osSendMesg
     addu $a2, $zero, $zero
5:
    lw $v0, 0x8($s0)
    bne $v0, $zero, 6f
     nop
    lw $v0, 0xC($s0)
    beq $v0, $zero, 1b
     nop
6:
    lw $v0, 0x8($s0)
    lw $v1, 0xC($s0)
    addu $a0, $s0, $zero
    sw $v0, 0x10($a0)
    jal __osInsertTimer
     sw $v1, 0x14($a0)
    j 1b
     nop
7:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007FA20 __osSetTimerIntr
.section .text.__osSetTimerIntr, "ax", @progbits
.globl __osSetTimerIntr
__osSetTimerIntr:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    addu $s1, $a1, $zero
    sw $ra, 0x24($sp)
    jal __osDisableInt
     sw $s2, 0x20($sp)
    jal osGetCount
     addu $s2, $v0, $zero
    addu $a1, $v0, $zero
    addu $a0, $zero, $zero
    lui $at, %hi(D_800AB47C)
    sw $v0, %lo(D_800AB47C)($at)
    jal __osSetCompare
     addu $a0, $s1, $a1
    jal __osRestoreInt
     addu $a0, $s2, $zero
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 8007FA80 __osInsertTimer
.section .text.__osInsertTimer, "ax", @progbits
.globl __osInsertTimer
__osInsertTimer:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal __osDisableInt
     sw $s0, 0x10($sp)
    lui $v1, %hi(D_8009D040)
    lw $v1, %lo(D_8009D040)($v1)
    lw $a2, 0x0($v1)
    lw $s0, 0x10($s2)
    lw $s1, 0x14($s2)
    beq $a2, $v1, 3f
     addu $a3, $v0, $zero
    j 2f
     nop
1:
    lw $v0, 0x10($a2)
    lw $v1, 0x14($a2)
    lw $a2, 0x0($a2)
    lui $a0, %hi(D_8009D040)
    lw $a0, %lo(D_8009D040)($a0)
    sltu $a1, $s1, $v1
    subu $s1, $s1, $v1
    subu $s0, $s0, $v0
    beq $a2, $a0, 3f
     subu $s0, $s0, $a1
2:
    lw $v1, 0x10($a2)
    sltu $v0, $v1, $s0
    bne $v0, $zero, 1b
     nop
    bne $s0, $v1, 3f
     nop
    lw $v0, 0x14($a2)
    sltu $v0, $v0, $s1
    bne $v0, $zero, 1b
     nop
3:
    lui $v0, %hi(D_8009D040)
    lw $v0, %lo(D_8009D040)($v0)
    sw $s0, 0x10($s2)
    sw $s1, 0x14($s2)
    beql $a2, $v0, 4f
     sw $a2, 0x0($s2)
    lw $v0, 0x10($a2)
    lw $v1, 0x14($a2)
    sltu $a0, $v1, $s1
    subu $v1, $v1, $s1
    subu $v0, $v0, $s0
    subu $v0, $v0, $a0
    sw $v0, 0x10($a2)
    sw $v1, 0x14($a2)
    sw $a2, 0x0($s2)
4:
    lw $v0, 0x4($a2)
    sw $v0, 0x4($s2)
    lw $v0, 0x4($a2)
    addu $a0, $a3, $zero
    sw $s2, 0x0($v0)
    jal __osRestoreInt
     sw $s2, 0x4($a2)
    addu $v0, $s0, $zero
    addu $v1, $s1, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007FB90 __assert
.section .text.__assert, "ax", @progbits
.globl __assert
__assert:
    jr $ra
     nop

# @library 80082E90 __osSetCompare
.section .text.__osSetCompare, "ax", @progbits
.globl __osSetCompare
__osSetCompare:
    mtc0 $a0, $11                        # Compare
    jr $ra
     nop

# @library 80082EA0 __osResetGlobalIntMask
.section .text.__osResetGlobalIntMask, "ax", @progbits
.globl __osResetGlobalIntMask
__osResetGlobalIntMask:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal __osDisableInt
     addu $s0, $a0, $zero
    lui $v1, %hi(D_8009D030)
    lw $v1, %lo(D_8009D030)($v1)
    nor $s0, $zero, $s0
    ori $s0, $s0, 0x401
    and $v1, $v1, $s0
    lui $at, %hi(D_8009D030)
    sw $v1, %lo(D_8009D030)($at)
    jal __osRestoreInt
     addu $a0, $v0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 80082EF0 __osSetGlobalIntMask
.section .text.__osSetGlobalIntMask, "ax", @progbits
.globl __osSetGlobalIntMask
__osSetGlobalIntMask:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal __osDisableInt
     addu $s0, $a0, $zero
    lui $v1, %hi(D_8009D030)
    lw $v1, %lo(D_8009D030)($v1)
    or $v1, $v1, $s0
    lui $at, %hi(D_8009D030)
    sw $v1, %lo(D_8009D030)($at)
    jal __osRestoreInt
     addu $a0, $v0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 80082F30 osYieldThread
.section .text.osYieldThread, "ax", @progbits
.globl osYieldThread
osYieldThread:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal __osDisableInt
     sw $s0, 0x10($sp)
    lui $v1, %hi(D_8009BB20)
    lw $v1, %lo(D_8009BB20)($v1)
    lui $a0, %hi(D_8009BB18)
    addiu $a0, $a0, %lo(D_8009BB18)
    li $a1, 0x2
    addu $s0, $v0, $zero
    jal __osEnqueueAndYield
     sh $a1, 0x10($v1)
    jal __osRestoreInt
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
