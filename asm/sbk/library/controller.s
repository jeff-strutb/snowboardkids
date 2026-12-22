# Controllers, their paks and the serial interface.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 800A0330 osContInit
.section .text.osContInit, "ax", @progbits
.globl osContInit
osContInit:
    addiu $sp, $sp, -0x80
    lui $t6, %hi(D_800DF2B0)
    lw $t6, %lo(D_800DF2B0)($t6)
    sw $ra, 0x24($sp)
    sw $a0, 0x80($sp)
    sw $a1, 0x84($sp)
    sw $a2, 0x88($sp)
    beq $t6, $zero, 1f
     sw $zero, 0x78($sp)
    b 4f
     move $v0, $zero
1:
    li $t7, 0x1
    lui $at, %hi(D_800DF2B0)
    jal osGetTime
     sw $t7, %lo(D_800DF2B0)($at)
    lui $a1, 0x7                         # 0x0007A120
    lui $a2, %hi(D_800DF2D0)
    lui $a3, %hi(D_800DF2D4)
    sw $v0, 0x70($sp)
    sw $v1, 0x74($sp)
    lw $a3, %lo(D_800DF2D4)($a3)
    lw $a2, %lo(D_800DF2D0)($a2)
    ori $a1, $a1, 0xA120
    jal __ll_mul
     li $a0, 0x0
    sw $v0, 0x30($sp)
    sw $v1, 0x34($sp)
    lui $a3, 0xF                         # 0x000F4240
    ori $a3, $a3, 0x4240
    lw $a1, 0x34($sp)
    lw $a0, 0x30($sp)
    jal __ull_div
     li $a2, 0x0
    lw $t8, 0x70($sp)
    lw $t9, 0x74($sp)
    sltu $at, $v0, $t8
    bne $at, $zero, 3f
     sltu $at, $t8, $v0
    bne $at, $zero, 2f
     sltu $at, $t9, $v1
    beq $at, $zero, 3f
     nop
2:
    addiu $a0, $sp, 0x38
    addiu $a1, $sp, 0x7C
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $a1, 0x7                         # 0x0007A120
    lui $a2, %hi(D_800DF2D0)
    lui $a3, %hi(D_800DF2D4)
    lw $a3, %lo(D_800DF2D4)($a3)
    lw $a2, %lo(D_800DF2D0)($a2)
    ori $a1, $a1, 0xA120
    jal __ll_mul
     li $a0, 0x0
    sw $v0, 0x28($sp)
    sw $v1, 0x2C($sp)
    lui $a3, 0xF                         # 0x000F4240
    ori $a3, $a3, 0x4240
    lw $a1, 0x2C($sp)
    lw $a0, 0x28($sp)
    jal __ull_div
     li $a2, 0x0
    sw $v0, 0x30($sp)
    sw $v1, 0x34($sp)
    lw $t1, 0x34($sp)
    lw $t0, 0x30($sp)
    lw $t2, 0x70($sp)
    lw $t3, 0x74($sp)
    li $t4, 0x0
    li $t5, 0x0
    addiu $t6, $sp, 0x38
    addiu $t7, $sp, 0x7C
    subu $a2, $t0, $t2
    sltu $at, $t1, $t3
    subu $a2, $a2, $at
    sw $t7, 0x1C($sp)
    sw $t6, 0x18($sp)
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    addiu $a0, $sp, 0x50
    jal osSetTimer
     subu $a3, $t1, $t3
    addiu $a0, $sp, 0x38
    addiu $a1, $sp, 0x7C
    jal osRecvMesg
     li $a2, 0x1
3:
    li $t8, 0x4
    lui $at, %hi(D_8015CA41)
    sb $t8, %lo(D_8015CA41)($at)
    jal __osPackRequestData
     move $a0, $zero
    lui $a1, %hi(D_8015CA00)
    addiu $a1, $a1, %lo(D_8015CA00)
    jal __osSiRawStartDma
     li $a0, 0x1
    sw $v0, 0x78($sp)
    lw $a0, 0x80($sp)
    addiu $a1, $sp, 0x7C
    jal osRecvMesg
     li $a2, 0x1
    lui $a1, %hi(D_8015CA00)
    addiu $a1, $a1, %lo(D_8015CA00)
    jal __osSiRawStartDma
     move $a0, $zero
    sw $v0, 0x78($sp)
    lw $a0, 0x80($sp)
    addiu $a1, $sp, 0x7C
    jal osRecvMesg
     li $a2, 0x1
    lw $a0, 0x84($sp)
    jal __osContGetInitData
     lw $a1, 0x88($sp)
    lui $at, %hi(D_8015CA40)
    jal __osSiCreateAccessQueue
     sb $zero, %lo(D_8015CA40)($at)
    lui $a0, %hi(D_8015CA68)
    lui $a1, %hi(D_8015CA80)
    addiu $a1, $a1, %lo(D_8015CA80)
    addiu $a0, $a0, %lo(D_8015CA68)
    jal osCreateMesgQueue
     li $a2, 0x1
    lw $v0, 0x78($sp)
4:
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x80
    jr $ra
     nop

# @library 800A0528 __osContGetInitData
.section .text.__osContGetInitData, "ax", @progbits
.globl __osContGetInitData
__osContGetInitData:
    lui $t7, %hi(D_8015CA41)
    lbu $t7, %lo(D_8015CA41)($t7)
    addiu $sp, $sp, -0x18
    lui $t6, %hi(D_8015CA00)
    addiu $t6, $t6, %lo(D_8015CA00)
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

# @library 800A05F8 __osPackRequestData
.section .text.__osPackRequestData, "ax", @progbits
.globl __osPackRequestData
__osPackRequestData:
    addiu $sp, $sp, -0x10
    andi $a0, $a0, 0xFF
    sw $zero, 0x0($sp)
1:
    lw $t6, 0x0($sp)
    lw $t8, 0x0($sp)
    lui $at, %hi(D_8015CA00)
    sll $t7, $t6, 2
    addu $at, $at, $t7
    sw $zero, %lo(D_8015CA00)($at)
    addiu $t9, $t8, 0x1
    slti $at, $t9, 0x10
    bne $at, $zero, 1b
     sw $t9, 0x0($sp)
    lui $t9, %hi(D_8015CA41)
    lbu $t9, %lo(D_8015CA41)($t9)
    lui $t1, %hi(D_8015CA00)
    li $t0, 0x1
    lui $at, %hi(D_8015CA3C)
    addiu $t1, $t1, %lo(D_8015CA00)
    li $t2, 0xFF
    li $t3, 0x1
    li $t4, 0x3
    li $t5, 0xFF
    li $t6, 0xFF
    li $t7, 0xFF
    li $t8, 0xFF
    sw $t0, %lo(D_8015CA3C)($at)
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

# @library 800A0AD0 osContStartReadData
.section .text.osContStartReadData, "ax", @progbits
.globl osContStartReadData
osContStartReadData:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    sw $a0, 0x20($sp)
    jal __osSiGetAccess
     sw $zero, 0x1C($sp)
    lui $t6, %hi(D_8015CA40)
    lbu $t6, %lo(D_8015CA40)($t6)
    li $at, 0x1
    beq $t6, $at, 1f
     nop
    jal __osPackReadData
     nop
    lui $a1, %hi(D_8015CA00)
    addiu $a1, $a1, %lo(D_8015CA00)
    jal __osSiRawStartDma
     li $a0, 0x1
    sw $v0, 0x1C($sp)
    lw $a0, 0x20($sp)
    move $a1, $zero
    jal osRecvMesg
     li $a2, 0x1
1:
    sw $zero, 0x18($sp)
2:
    lw $t8, 0x18($sp)
    lw $t0, 0x18($sp)
    lui $at, %hi(D_8015CA00)
    sll $t9, $t8, 2
    addu $at, $at, $t9
    li $t7, 0xFF
    sw $t7, %lo(D_8015CA00)($at)
    addiu $t1, $t0, 0x1
    slti $at, $t1, 0x10
    bne $at, $zero, 2b
     sw $t1, 0x18($sp)
    lui $at, %hi(D_8015CA3C)
    lui $a1, %hi(D_8015CA00)
    sw $zero, %lo(D_8015CA3C)($at)
    addiu $a1, $a1, %lo(D_8015CA00)
    jal __osSiRawStartDma
     move $a0, $zero
    li $t2, 0x1
    lui $at, %hi(D_8015CA40)
    sw $v0, 0x1C($sp)
    jal __osSiRelAccess
     sb $t2, %lo(D_8015CA40)($at)
    lw $ra, 0x14($sp)
    lw $v0, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @library 800A0B94 osContGetReadData
.section .text.osContGetReadData, "ax", @progbits
.globl osContGetReadData
osContGetReadData:
    lui $t7, %hi(D_8015CA41)
    lbu $t7, %lo(D_8015CA41)($t7)
    lui $t6, %hi(D_8015CA00)
    addiu $sp, $sp, -0x10
    addiu $t6, $t6, %lo(D_8015CA00)
    sw $t6, 0xC($sp)
    blez $t7, 3f
     sw $zero, 0x0($sp)
1:
    lw $t9, 0xC($sp)
    addiu $t8, $sp, 0x4
    lwl $at, 0x0($t9)
    lwr $at, 0x3($t9)
    sw $at, 0x0($t8)
    lwl $t1, 0x4($t9)
    lwr $t1, 0x7($t9)
    sw $t1, 0x4($t8)
    lbu $t2, 0x6($sp)
    andi $t3, $t2, 0xC0
    sra $t4, $t3, 4
    sb $t4, 0x4($a0)
    lbu $t5, 0x4($a0)
    bne $t5, $zero, 2f
     nop
    lhu $t6, 0x8($sp)
    sh $t6, 0x0($a0)
    lb $t7, 0xA($sp)
    sb $t7, 0x2($a0)
    lb $t0, 0xB($sp)
    sb $t0, 0x3($a0)
2:
    lw $t8, 0x0($sp)
    lui $t3, %hi(D_8015CA41)
    lbu $t3, %lo(D_8015CA41)($t3)
    lw $t1, 0xC($sp)
    addiu $t9, $t8, 0x1
    slt $at, $t9, $t3
    addiu $t2, $t1, 0x8
    sw $t2, 0xC($sp)
    sw $t9, 0x0($sp)
    bne $at, $zero, 1b
     addiu $a0, $a0, 0x6
3:
    jr $ra
     addiu $sp, $sp, 0x10

# @library 800A0C3C __osPackReadData
.section .text.__osPackReadData, "ax", @progbits
.globl __osPackReadData
__osPackReadData:
    addiu $sp, $sp, -0x10
    lui $t6, %hi(D_8015CA00)
    addiu $t6, $t6, %lo(D_8015CA00)
    sw $t6, 0xC($sp)
    sw $zero, 0x0($sp)
1:
    lw $t7, 0x0($sp)
    lw $t9, 0x0($sp)
    lui $at, %hi(D_8015CA00)
    sll $t8, $t7, 2
    addu $at, $at, $t8
    sw $zero, %lo(D_8015CA00)($at)
    addiu $t0, $t9, 0x1
    slti $at, $t0, 0x10
    bne $at, $zero, 1b
     sw $t0, 0x0($sp)
    lui $t9, %hi(D_8015CA41)
    lbu $t9, %lo(D_8015CA41)($t9)
    li $t1, 0x1
    lui $at, %hi(D_8015CA3C)
    li $t2, 0xFF
    li $t3, 0x1
    li $t4, 0x4
    li $t5, 0x1
    ori $t6, $zero, 0xFFFF
    li $t7, -0x1
    li $t8, -0x1
    sw $t1, %lo(D_8015CA3C)($at)
    sb $t2, 0x4($sp)
    sb $t3, 0x5($sp)
    sb $t4, 0x6($sp)
    sb $t5, 0x7($sp)
    sh $t6, 0x8($sp)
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

# @library 800A0E80 osMotorStop
.section .text.osMotorStop, "ax", @progbits
.globl osMotorStop
osMotorStop:
    addiu $sp, $sp, -0x50
    sw $a0, 0x50($sp)
    lw $t7, 0x50($sp)
    lui $t6, %hi(D_8015F130)
    addiu $t6, $t6, %lo(D_8015F130)
    sw $ra, 0x14($sp)
    sw $t6, 0x44($sp)
    lw $t8, 0x8($t7)
    lui $t0, %hi(D_800DF2C0)
    sll $t9, $t8, 2
    addu $t0, $t0, $t9
    lw $t0, %lo(D_800DF2C0)($t0)
    bne $t0, $zero, 1f
     nop
    b 6f
     li $v0, 0x5
1:
    jal __osSiGetAccess
     nop
    lw $t2, 0x50($sp)
    li $t1, 0x3
    lui $at, %hi(D_8015CA40)
    sb $t1, %lo(D_8015CA40)($at)
    lw $t3, 0x8($t2)
    lui $t5, %hi(D_8015CA90)
    addiu $t5, $t5, %lo(D_8015CA90)
    sll $t4, $t3, 6
    addu $a1, $t4, $t5
    jal __osSiRawStartDma
     li $a0, 0x1
    lw $t6, 0x50($sp)
    move $a1, $zero
    li $a2, 0x1
    jal osRecvMesg
     lw $a0, 0x4($t6)
    lui $a1, %hi(D_8015F130)
    addiu $a1, $a1, %lo(D_8015F130)
    jal __osSiRawStartDma
     move $a0, $zero
    lw $t7, 0x50($sp)
    sw $v0, 0x48($sp)
    move $a1, $zero
    li $a2, 0x1
    jal osRecvMesg
     lw $a0, 0x4($t7)
    lw $t9, 0x50($sp)
    lui $t8, %hi(D_8015F130)
    addiu $t8, $t8, %lo(D_8015F130)
    sw $t8, 0x44($sp)
    lw $t0, 0x8($t9)
    beq $t0, $zero, 3f
     nop
    sw $zero, 0x4C($sp)
    lw $t1, 0x8($t9)
    blez $t1, 3f
     nop
2:
    lw $t4, 0x4C($sp)
    lw $t2, 0x44($sp)
    lw $t6, 0x50($sp)
    addiu $t5, $t4, 0x1
    addiu $t3, $t2, 0x1
    sw $t5, 0x4C($sp)
    sw $t3, 0x44($sp)
    lw $t7, 0x8($t6)
    slt $at, $t5, $t7
    bne $at, $zero, 2b
     nop
3:
    lw $t0, 0x44($sp)
    addiu $t8, $sp, 0x1C
    addiu $t1, $t0, 0x24
4:
    lwl $at, 0x0($t0)
    lwr $at, 0x3($t0)
    addiu $t0, $t0, 0xC
    addiu $t8, $t8, 0xC
    sw $at, -0xC($t8)
    lwl $at, -0x8($t0)
    lwr $at, -0x5($t0)
    sw $at, -0x8($t8)
    lwl $at, -0x4($t0)
    lwr $at, -0x1($t0)
    bne $t0, $t1, 4b
     sw $at, -0x4($t8)
    lwl $at, 0x0($t0)
    lwr $at, 0x3($t0)
    sw $at, 0x0($t8)
    lbu $t2, 0x1E($sp)
    andi $t3, $t2, 0xC0
    sra $t4, $t3, 4
    bne $t4, $zero, 5f
     sw $t4, 0x48($sp)
    lui $a0, %hi(D_8015CC90)
    jal func_800A7200
     addiu $a0, $a0, %lo(D_8015CC90)
    lbu $t6, 0x42($sp)
    beq $v0, $t6, 5f
     nop
    li $t5, 0x4
    sw $t5, 0x48($sp)
5:
    jal __osSiRelAccess
     nop
    lw $v0, 0x48($sp)
6:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x50
    jr $ra
     nop

# @library 800A1020 osMotorStart
.section .text.osMotorStart, "ax", @progbits
.globl osMotorStart
osMotorStart:
    addiu $sp, $sp, -0x50
    sw $a0, 0x50($sp)
    lw $t7, 0x50($sp)
    lui $t6, %hi(D_8015F130)
    addiu $t6, $t6, %lo(D_8015F130)
    sw $ra, 0x14($sp)
    sw $t6, 0x44($sp)
    lw $t8, 0x8($t7)
    lui $t0, %hi(D_800DF2C0)
    sll $t9, $t8, 2
    addu $t0, $t0, $t9
    lw $t0, %lo(D_800DF2C0)($t0)
    bne $t0, $zero, 1f
     nop
    b 6f
     li $v0, 0x5
1:
    jal __osSiGetAccess
     nop
    lw $t2, 0x50($sp)
    li $t1, 0x3
    lui $at, %hi(D_8015CA40)
    sb $t1, %lo(D_8015CA40)($at)
    lw $t3, 0x8($t2)
    lui $t5, %hi(D_8015CB90)
    addiu $t5, $t5, %lo(D_8015CB90)
    sll $t4, $t3, 6
    addu $a1, $t4, $t5
    jal __osSiRawStartDma
     li $a0, 0x1
    lw $t6, 0x50($sp)
    move $a1, $zero
    li $a2, 0x1
    jal osRecvMesg
     lw $a0, 0x4($t6)
    lui $a1, %hi(D_8015F130)
    addiu $a1, $a1, %lo(D_8015F130)
    jal __osSiRawStartDma
     move $a0, $zero
    lw $t7, 0x50($sp)
    sw $v0, 0x48($sp)
    move $a1, $zero
    li $a2, 0x1
    jal osRecvMesg
     lw $a0, 0x4($t7)
    lw $t9, 0x50($sp)
    lui $t8, %hi(D_8015F130)
    addiu $t8, $t8, %lo(D_8015F130)
    sw $t8, 0x44($sp)
    lw $t0, 0x8($t9)
    beq $t0, $zero, 3f
     nop
    sw $zero, 0x4C($sp)
    lw $t1, 0x8($t9)
    blez $t1, 3f
     nop
2:
    lw $t4, 0x4C($sp)
    lw $t2, 0x44($sp)
    lw $t6, 0x50($sp)
    addiu $t5, $t4, 0x1
    addiu $t3, $t2, 0x1
    sw $t5, 0x4C($sp)
    sw $t3, 0x44($sp)
    lw $t7, 0x8($t6)
    slt $at, $t5, $t7
    bne $at, $zero, 2b
     nop
3:
    lw $t0, 0x44($sp)
    addiu $t8, $sp, 0x1C
    addiu $t1, $t0, 0x24
4:
    lwl $at, 0x0($t0)
    lwr $at, 0x3($t0)
    addiu $t0, $t0, 0xC
    addiu $t8, $t8, 0xC
    sw $at, -0xC($t8)
    lwl $at, -0x8($t0)
    lwr $at, -0x5($t0)
    sw $at, -0x8($t8)
    lwl $at, -0x4($t0)
    lwr $at, -0x1($t0)
    bne $t0, $t1, 4b
     sw $at, -0x4($t8)
    lwl $at, 0x0($t0)
    lwr $at, 0x3($t0)
    sw $at, 0x0($t8)
    lbu $t2, 0x1E($sp)
    andi $t3, $t2, 0xC0
    sra $t4, $t3, 4
    bne $t4, $zero, 5f
     sw $t4, 0x48($sp)
    lui $a0, %hi(D_8015CCB0)
    jal func_800A7200
     addiu $a0, $a0, %lo(D_8015CCB0)
    lbu $t6, 0x42($sp)
    beq $v0, $t6, 5f
     nop
    li $t5, 0x4
    sw $t5, 0x48($sp)
5:
    jal __osSiRelAccess
     nop
    lw $v0, 0x48($sp)
6:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x50
    jr $ra
     nop

# @library 800A11C0 _MakeMotorData
.section .text._MakeMotorData, "ax", @progbits
.globl _MakeMotorData
_MakeMotorData:
    addiu $sp, $sp, -0x48
    sw $a3, 0x54($sp)
    lw $t6, 0x54($sp)
    sw $ra, 0x14($sp)
    sw $a0, 0x48($sp)
    sw $a1, 0x4C($sp)
    sw $a2, 0x50($sp)
    sw $zero, 0x18($sp)
    sw $t6, 0x44($sp)
1:
    lw $t8, 0x18($sp)
    lw $t7, 0x54($sp)
    sll $t9, $t8, 2
    addu $t0, $t7, $t9
    sw $zero, 0x0($t0)
    lw $t1, 0x18($sp)
    addiu $t2, $t1, 0x1
    slti $at, $t2, 0xF
    bne $at, $zero, 1b
     sw $t2, 0x18($sp)
    lw $t4, 0x54($sp)
    li $t3, 0x1
    li $t5, 0xFF
    sw $t3, 0x3C($t4)
    li $t6, 0x23
    li $t8, 0x1
    li $t7, 0x3
    sb $t5, 0x1C($sp)
    sb $t6, 0x1D($sp)
    sb $t8, 0x1E($sp)
    sb $t7, 0x1F($sp)
    jal func_800A7150
     lhu $a0, 0x4E($sp)
    lhu $t9, 0x4E($sp)
    li $t2, 0xFF
    sb $t2, 0x42($sp)
    sll $t0, $t9, 5
    or $t1, $v0, $t0
    sh $t1, 0x20($sp)
    sw $zero, 0x18($sp)
2:
    lw $t3, 0x50($sp)
    lw $t5, 0x18($sp)
    lbu $t4, 0x0($t3)
    addu $t6, $sp, $t5
    sb $t4, 0x22($t6)
    lw $t9, 0x18($sp)
    lw $t8, 0x50($sp)
    addiu $t0, $t9, 0x1
    slti $at, $t0, 0x20
    addiu $t7, $t8, 0x1
    sw $t0, 0x18($sp)
    bne $at, $zero, 2b
     sw $t7, 0x50($sp)
    lw $t1, 0x48($sp)
    beq $t1, $zero, 4f
     nop
    blez $t1, 4f
     sw $zero, 0x18($sp)
3:
    lw $t2, 0x44($sp)
    sb $zero, 0x0($t2)
    lw $t5, 0x18($sp)
    lw $t8, 0x48($sp)
    lw $t3, 0x44($sp)
    addiu $t6, $t5, 0x1
    slt $at, $t6, $t8
    addiu $t4, $t3, 0x1
    sw $t6, 0x18($sp)
    bne $at, $zero, 3b
     sw $t4, 0x44($sp)
4:
    addiu $t9, $sp, 0x1C
    addiu $t1, $t9, 0x24
    lw $t7, 0x44($sp)
5:
    lw $at, 0x0($t9)
    addiu $t9, $t9, 0xC
    addiu $t7, $t7, 0xC
    swl $at, -0xC($t7)
    swr $at, -0x9($t7)
    lw $at, -0x8($t9)
    swl $at, -0x8($t7)
    swr $at, -0x5($t7)
    lw $at, -0x4($t9)
    swl $at, -0x4($t7)
    bne $t9, $t1, 5b
     swr $at, -0x1($t7)
    lw $at, 0x0($t9)
    li $t4, 0xFE
    swl $at, 0x0($t7)
    swr $at, 0x3($t7)
    lw $t2, 0x44($sp)
    addiu $t3, $t2, 0x28
    sw $t3, 0x44($sp)
    sb $t4, 0x0($t3)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @library 800A133C osMotorInit
.section .text.osMotorInit, "ax", @progbits
.globl osMotorInit
osMotorInit:
    addiu $sp, $sp, -0x48
    sw $a0, 0x48($sp)
    sw $a1, 0x4C($sp)
    lw $t7, 0x4C($sp)
    lw $t6, 0x48($sp)
    sw $ra, 0x1C($sp)
    sw $a2, 0x50($sp)
    sw $t6, 0x4($t7)
    lw $t9, 0x4C($sp)
    lw $t8, 0x50($sp)
    li $t1, 0x80
    sw $t8, 0x8($t9)
    lw $t0, 0x4C($sp)
    sw $zero, 0x0($t0)
    lw $t2, 0x4C($sp)
    sb $t1, 0x65($t2)
    sw $zero, 0x44($sp)
1:
    lw $t4, 0x44($sp)
    li $t3, 0xFE
    addu $t5, $sp, $t4
    sb $t3, 0x20($t5)
    lw $t6, 0x44($sp)
    addiu $t7, $t6, 0x1
    slti $at, $t7, 0x20
    bne $at, $zero, 1b
     sw $t7, 0x44($sp)
    lw $a0, 0x48($sp)
    lw $a1, 0x50($sp)
    li $a2, 0x400
    addiu $a3, $sp, 0x20
    jal func_800A72D0
     sw $zero, 0x10($sp)
    sw $v0, 0x40($sp)
    lw $t8, 0x40($sp)
    li $at, 0x2
    bne $t8, $at, 2f
     nop
    lw $a0, 0x48($sp)
    lw $a1, 0x50($sp)
    li $a2, 0x400
    addiu $a3, $sp, 0x20
    jal func_800A72D0
     sw $zero, 0x10($sp)
    sw $v0, 0x40($sp)
2:
    lw $t9, 0x40($sp)
    beq $t9, $zero, 3f
     nop
    b 15f
     move $v0, $t9
3:
    lw $a0, 0x48($sp)
    lw $a1, 0x50($sp)
    li $a2, 0x400
    jal func_800A7650
     addiu $a3, $sp, 0x20
    sw $v0, 0x40($sp)
    lw $t0, 0x40($sp)
    li $at, 0x2
    bne $t0, $at, 4f
     nop
    li $t1, 0x4
    sw $t1, 0x40($sp)
4:
    lw $t2, 0x40($sp)
    beq $t2, $zero, 5f
     nop
    b 15f
     move $v0, $t2
5:
    addiu $t3, $sp, 0x20
    lbu $t4, 0x1F($t3)
    li $at, 0xFE
    bne $t4, $at, 6f
     nop
    b 15f
     li $v0, 0xB
6:
    sw $zero, 0x44($sp)
7:
    lw $t6, 0x44($sp)
    li $t5, 0x80
    addu $t7, $sp, $t6
    sb $t5, 0x20($t7)
    lw $t8, 0x44($sp)
    addiu $t9, $t8, 0x1
    slti $at, $t9, 0x20
    bne $at, $zero, 7b
     sw $t9, 0x44($sp)
    lw $a0, 0x48($sp)
    lw $a1, 0x50($sp)
    li $a2, 0x400
    addiu $a3, $sp, 0x20
    jal func_800A72D0
     sw $zero, 0x10($sp)
    sw $v0, 0x40($sp)
    lw $t0, 0x40($sp)
    li $at, 0x2
    bne $t0, $at, 8f
     nop
    lw $a0, 0x48($sp)
    lw $a1, 0x50($sp)
    li $a2, 0x400
    addiu $a3, $sp, 0x20
    jal func_800A72D0
     sw $zero, 0x10($sp)
    sw $v0, 0x40($sp)
8:
    lw $t1, 0x40($sp)
    beq $t1, $zero, 9f
     nop
    b 15f
     move $v0, $t1
9:
    lw $a0, 0x48($sp)
    lw $a1, 0x50($sp)
    li $a2, 0x400
    jal func_800A7650
     addiu $a3, $sp, 0x20
    sw $v0, 0x40($sp)
    lw $t2, 0x40($sp)
    li $at, 0x2
    bne $t2, $at, 10f
     nop
    li $t3, 0x4
    sw $t3, 0x40($sp)
10:
    lw $t4, 0x40($sp)
    beq $t4, $zero, 11f
     nop
    b 15f
     move $v0, $t4
11:
    addiu $t5, $sp, 0x20
    lbu $t6, 0x1F($t5)
    li $at, 0x80
    beq $t6, $at, 12f
     nop
    b 15f
     li $v0, 0xB
12:
    lw $t7, 0x50($sp)
    lui $t9, %hi(D_800DF2C0)
    sll $t8, $t7, 2
    addu $t9, $t9, $t8
    lw $t9, %lo(D_800DF2C0)($t9)
    bne $t9, $zero, 14f
     nop
    sw $zero, 0x44($sp)
13:
    lw $t1, 0x44($sp)
    lui $at, %hi(D_8015CCB0)
    lw $t2, 0x44($sp)
    li $t0, 0x1
    addu $at, $at, $t1
    lw $t3, 0x44($sp)
    sb $t0, %lo(D_8015CCB0)($at)
    lui $at, %hi(D_8015CC90)
    addu $at, $at, $t2
    sb $zero, %lo(D_8015CC90)($at)
    addiu $t4, $t3, 0x1
    slti $at, $t4, 0x20
    bne $at, $zero, 13b
     sw $t4, 0x44($sp)
    lw $t5, 0x50($sp)
    lui $t7, %hi(D_8015CB90)
    addiu $t7, $t7, %lo(D_8015CB90)
    lui $a2, %hi(D_8015CCB0)
    sll $t6, $t5, 6
    addu $a3, $t6, $t7
    addiu $a2, $a2, %lo(D_8015CCB0)
    li $a1, 0x600
    jal _MakeMotorData
     move $a0, $t5
    lw $t8, 0x50($sp)
    lui $t0, %hi(D_8015CA90)
    addiu $t0, $t0, %lo(D_8015CA90)
    lui $a2, %hi(D_8015CC90)
    sll $t9, $t8, 6
    addu $a3, $t9, $t0
    addiu $a2, $a2, %lo(D_8015CC90)
    li $a1, 0x600
    jal _MakeMotorData
     move $a0, $t8
    lw $t2, 0x50($sp)
    lui $at, %hi(D_800DF2C0)
    li $t1, 0x1
    sll $t3, $t2, 2
    addu $at, $at, $t3
    sw $t1, %lo(D_800DF2C0)($at)
14:
    move $v0, $zero
15:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @library 800A1620 osPfsInitPak
.section .text.osPfsInitPak, "ax", @progbits
.globl osPfsInitPak
osPfsInitPak:
    addiu $sp, $sp, -0x68
    sw $ra, 0x14($sp)
    sw $a0, 0x68($sp)
    sw $a1, 0x6C($sp)
    sw $a2, 0x70($sp)
    jal __osSiGetAccess
     sw $zero, 0x60($sp)
    lw $a0, 0x68($sp)
    jal func_800A79E0
     lw $a1, 0x70($sp)
    jal __osSiRelAccess
     sw $v0, 0x60($sp)
    lw $t6, 0x60($sp)
    beq $t6, $zero, 1f
     nop
    b 10f
     move $v0, $t6
1:
    lw $t7, 0x68($sp)
    lw $t8, 0x6C($sp)
    sw $t7, 0x4($t8)
    lw $t0, 0x6C($sp)
    lw $t9, 0x70($sp)
    sw $t9, 0x8($t0)
    lw $t1, 0x6C($sp)
    sw $zero, 0x0($t1)
    lw $t2, 0x6C($sp)
    sb $zero, 0x65($t2)
    jal func_800A87DC
     lw $a0, 0x6C($sp)
    sw $v0, 0x60($sp)
    lw $t3, 0x60($sp)
    beq $t3, $zero, 2f
     nop
    b 10f
     move $v0, $t3
2:
    addiu $a0, $sp, 0x3C
    addiu $a1, $sp, 0x5E
    jal func_800A7B4C
     addiu $a2, $sp, 0x5C
    addiu $t4, $sp, 0x3C
    sw $t4, 0x38($sp)
    lhu $t5, 0x1C($t4)
    lhu $t6, 0x5E($sp)
    bne $t5, $t6, 3f
     nop
    lhu $t7, 0x1E($t4)
    lhu $t8, 0x5C($sp)
    beq $t7, $t8, 5f
     nop
3:
    lw $a0, 0x6C($sp)
    jal func_800A7FCC
     lw $a1, 0x38($sp)
    sw $v0, 0x60($sp)
    lw $t9, 0x60($sp)
    beq $t9, $zero, 4f
     nop
    b 10f
     move $v0, $t9
4:
    lw $t0, 0x60($sp)
    beq $t0, $zero, 5f
     nop
    b 10f
     move $v0, $t0
5:
    lw $t1, 0x38($sp)
    lhu $t2, 0x18($t1)
    andi $t3, $t2, 0x1
    bne $t3, $zero, 7f
     nop
    lw $a0, 0x6C($sp)
    move $a1, $t1
    jal func_800A7BB4
     addiu $a2, $sp, 0x18
    sw $v0, 0x60($sp)
    lw $t5, 0x60($sp)
    beq $t5, $zero, 6f
     nop
    b 10f
     move $v0, $t5
6:
    addiu $t6, $sp, 0x18
    sw $t6, 0x38($sp)
    lhu $t4, 0x18($t6)
    andi $t7, $t4, 0x1
    bne $t7, $zero, 7f
     nop
    b 10f
     li $v0, 0xB
7:
    sw $zero, 0x64($sp)
8:
    lw $t8, 0x38($sp)
    lw $t9, 0x64($sp)
    lw $t3, 0x6C($sp)
    addu $t0, $t8, $t9
    lbu $t2, 0x0($t0)
    addu $t1, $t3, $t9
    sb $t2, 0xC($t1)
    lw $t5, 0x64($sp)
    addiu $t6, $t5, 0x1
    slti $at, $t6, 0x20
    bne $at, $zero, 8b
     sw $t6, 0x64($sp)
    lw $t4, 0x38($sp)
    lw $t8, 0x6C($sp)
    li $a2, 0x7
    lbu $t7, 0x1B($t4)
    li $t4, 0x10
    sw $t7, 0x4C($t8)
    lw $t0, 0x38($sp)
    lw $t9, 0x6C($sp)
    li $t8, 0x8
    lbu $t3, 0x1A($t0)
    sb $t3, 0x64($t9)
    lw $t2, 0x6C($sp)
    lbu $t1, 0x64($t2)
    sll $t5, $t1, 1
    addiu $t6, $t5, 0x3
    sw $t6, 0x60($t2)
    lw $t7, 0x6C($sp)
    sw $t4, 0x50($t7)
    lw $t0, 0x6C($sp)
    sw $t8, 0x54($t0)
    lw $t3, 0x6C($sp)
    lbu $t9, 0x64($t3)
    sll $t1, $t9, 3
    addiu $t5, $t1, 0x8
    sw $t5, 0x58($t3)
    lw $t6, 0x6C($sp)
    lbu $t4, 0x64($t6)
    lw $t2, 0x58($t6)
    sll $t7, $t4, 3
    addu $t8, $t2, $t7
    sw $t8, 0x5C($t6)
    lw $t0, 0x6C($sp)
    lw $a0, 0x4($t0)
    lw $a1, 0x8($t0)
    jal func_800A7650
     addiu $a3, $t0, 0x2C
    sw $v0, 0x60($sp)
    lw $t9, 0x60($sp)
    beq $t9, $zero, 9f
     nop
    b 10f
     move $v0, $t9
9:
    jal osPfsChecker
     lw $a0, 0x6C($sp)
    lw $t1, 0x6C($sp)
    sw $v0, 0x60($sp)
    lw $t5, 0x0($t1)
    ori $t3, $t5, 0x1
    sw $t3, 0x0($t1)
    lw $v0, 0x60($sp)
10:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x68
    jr $ra
     nop

# @library 800A1890 osPfsFindFile
.section .text.osPfsFindFile, "ax", @progbits
.globl osPfsFindFile
osPfsFindFile:
    addiu $sp, $sp, -0x48
    sw $ra, 0x14($sp)
    sw $a0, 0x48($sp)
    sw $a1, 0x4C($sp)
    sw $a2, 0x50($sp)
    sw $a3, 0x54($sp)
    sw $zero, 0x1C($sp)
    jal func_800A83C0
     lw $a0, 0x48($sp)
    li $at, 0x2
    bne $v0, $at, 1f
     nop
    b 12f
     li $v0, 0x2
1:
    lw $t6, 0x48($sp)
    sw $zero, 0x44($sp)
    lw $t7, 0x50($t6)
    blez $t7, 11f
     nop
2:
    lw $t8, 0x48($sp)
    lw $t0, 0x44($sp)
    addiu $a3, $sp, 0x20
    lw $t9, 0x5C($t8)
    lw $a0, 0x4($t8)
    lw $a1, 0x8($t8)
    jal func_800A7650
     addu $a2, $t9, $t0
    sw $v0, 0x1C($sp)
    lw $t1, 0x1C($sp)
    beq $t1, $zero, 3f
     nop
    b 12f
     move $v0, $t1
3:
    lhu $t2, 0x24($sp)
    lhu $t3, 0x4E($sp)
    bne $t2, $t3, 10f
     nop
    lw $t4, 0x20($sp)
    lw $t5, 0x50($sp)
    bne $t4, $t5, 10f
     nop
    lw $t6, 0x54($sp)
    sw $zero, 0x18($sp)
    beq $t6, $zero, 6f
     nop
    sw $zero, 0x40($sp)
4:
    lw $t8, 0x40($sp)
    lw $t7, 0x54($sp)
    addu $t1, $sp, $t8
    addu $t9, $t7, $t8
    lbu $t0, 0x0($t9)
    lbu $t1, 0x30($t1)
    beq $t0, $t1, 5f
     nop
    li $t2, 0x1
    b 6f
     sw $t2, 0x18($sp)
5:
    lw $t3, 0x40($sp)
    addiu $t4, $t3, 0x1
    slti $at, $t4, 0x10
    bne $at, $zero, 4b
     sw $t4, 0x40($sp)
6:
    lw $t5, 0x58($sp)
    beq $t5, $zero, 9f
     nop
    lw $t6, 0x18($sp)
    bne $t6, $zero, 9f
     nop
    sw $zero, 0x40($sp)
7:
    lw $t9, 0x40($sp)
    lw $t7, 0x58($sp)
    addu $t1, $sp, $t9
    addu $t8, $t7, $t9
    lbu $t0, 0x0($t8)
    lbu $t1, 0x2C($t1)
    beq $t0, $t1, 8f
     nop
    li $t2, 0x1
    b 9f
     sw $t2, 0x18($sp)
8:
    lw $t3, 0x40($sp)
    addiu $t4, $t3, 0x1
    slti $at, $t4, 0x4
    bne $at, $zero, 7b
     sw $t4, 0x40($sp)
9:
    lw $t5, 0x18($sp)
    bne $t5, $zero, 10f
     nop
    lw $t6, 0x44($sp)
    lw $t7, 0x5C($sp)
    sw $t6, 0x0($t7)
    b 12f
     lw $v0, 0x1C($sp)
10:
    lw $t8, 0x44($sp)
    lw $t0, 0x48($sp)
    addiu $t9, $t8, 0x1
    sw $t9, 0x44($sp)
    lw $t1, 0x50($t0)
    slt $at, $t9, $t1
    bne $at, $zero, 2b
     nop
11:
    lw $t3, 0x5C($sp)
    li $t2, -0x1
    li $v0, 0x5
    sw $t2, 0x0($t3)
12:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @library 800A1A50 osPfsNumFiles
.section .text.osPfsNumFiles, "ax", @progbits
.globl osPfsNumFiles
osPfsNumFiles:
    addiu $sp, $sp, -0x48
    sw $a0, 0x48($sp)
    lw $t6, 0x48($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x4C($sp)
    sw $a2, 0x50($sp)
    sw $zero, 0x1C($sp)
    lw $t7, 0x0($t6)
    andi $t8, $t7, 0x1
    bne $t8, $zero, 1f
     nop
    b 8f
     li $v0, 0x5
1:
    jal func_800A83C0
     lw $a0, 0x48($sp)
    li $at, 0x2
    bne $v0, $at, 2f
     nop
    b 8f
     li $v0, 0x2
2:
    lw $t9, 0x48($sp)
    lbu $t0, 0x65($t9)
    beq $t0, $zero, 3f
     nop
    sb $zero, 0x65($t9)
    jal func_800A87DC
     lw $a0, 0x48($sp)
    sw $v0, 0x40($sp)
    lw $t1, 0x40($sp)
    beq $t1, $zero, 3f
     nop
    b 8f
     move $v0, $t1
3:
    lw $t2, 0x48($sp)
    sw $zero, 0x44($sp)
    lw $t3, 0x50($t2)
    blez $t3, 7f
     nop
4:
    lw $t4, 0x48($sp)
    lw $t6, 0x44($sp)
    addiu $a3, $sp, 0x20
    lw $t5, 0x5C($t4)
    lw $a0, 0x4($t4)
    lw $a1, 0x8($t4)
    jal func_800A7650
     addu $a2, $t5, $t6
    sw $v0, 0x40($sp)
    lw $t7, 0x40($sp)
    beq $t7, $zero, 5f
     nop
    b 8f
     move $v0, $t7
5:
    lhu $t8, 0x24($sp)
    beq $t8, $zero, 6f
     nop
    lw $t0, 0x20($sp)
    beq $t0, $zero, 6f
     nop
    lw $t9, 0x1C($sp)
    addiu $t1, $t9, 0x1
    sw $t1, 0x1C($sp)
6:
    lw $t2, 0x44($sp)
    lw $t4, 0x48($sp)
    addiu $t3, $t2, 0x1
    sw $t3, 0x44($sp)
    lw $t5, 0x50($t4)
    slt $at, $t3, $t5
    bne $at, $zero, 4b
     nop
7:
    lw $t6, 0x1C($sp)
    lw $t7, 0x50($sp)
    move $v0, $zero
    sw $t6, 0x0($t7)
    lw $t8, 0x48($sp)
    lw $t9, 0x4C($sp)
    lw $t0, 0x50($t8)
    sw $t0, 0x0($t9)
8:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @library 800A1BA0 osPfsFreeBlocks
.section .text.osPfsFreeBlocks, "ax", @progbits
.globl osPfsFreeBlocks
osPfsFreeBlocks:
    addiu $sp, $sp, -0x130
    sw $a0, 0x130($sp)
    lw $t6, 0x130($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x134($sp)
    sw $zero, 0x128($sp)
    sw $zero, 0x24($sp)
    lw $t7, 0x0($t6)
    andi $t8, $t7, 0x1
    bne $t8, $zero, 1f
     nop
    b 11f
     li $v0, 0x5
1:
    jal func_800A83C0
     lw $a0, 0x130($sp)
    li $at, 0x2
    bne $v0, $at, 2f
     nop
    b 11f
     li $v0, 0x2
2:
    lw $t9, 0x130($sp)
    sb $zero, 0x23($sp)
    lbu $t0, 0x64($t9)
    blez $t0, 10f
     nop
3:
    lw $a0, 0x130($sp)
    addiu $a1, $sp, 0x28
    move $a2, $zero
    jal func_800A84BC
     lbu $a3, 0x23($sp)
    sw $v0, 0x24($sp)
    lw $t1, 0x24($sp)
    beq $t1, $zero, 4f
     nop
    b 11f
     move $v0, $t1
4:
    lbu $t2, 0x23($sp)
    blez $t2, 5f
     nop
    li $t3, 0x1
    b 6f
     sw $t3, 0x1C($sp)
5:
    lw $t4, 0x130($sp)
    lw $t5, 0x60($t4)
    sw $t5, 0x1C($sp)
6:
    lw $t6, 0x1C($sp)
    slti $at, $t6, 0x80
    beq $at, $zero, 9f
     sw $t6, 0x12C($sp)
7:
    lw $t7, 0x12C($sp)
    li $at, 0x3
    sll $t8, $t7, 1
    addu $t9, $sp, $t8
    lhu $t9, 0x28($t9)
    bne $t9, $at, 8f
     nop
    lw $t0, 0x128($sp)
    addiu $t1, $t0, 0x1
    sw $t1, 0x128($sp)
8:
    lw $t2, 0x12C($sp)
    addiu $t3, $t2, 0x1
    slti $at, $t3, 0x80
    bne $at, $zero, 7b
     sw $t3, 0x12C($sp)
9:
    lbu $t4, 0x23($sp)
    lw $t7, 0x130($sp)
    addiu $t5, $t4, 0x1
    sb $t5, 0x23($sp)
    lbu $t8, 0x64($t7)
    andi $t6, $t5, 0xFF
    slt $at, $t6, $t8
    bne $at, $zero, 3b
     nop
10:
    lw $t9, 0x128($sp)
    lw $t2, 0x134($sp)
    move $v0, $zero
    sll $t0, $t9, 3
    sll $t1, $t0, 5
    sw $t1, 0x0($t2)
11:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x130
    jr $ra
     nop

# @library 800A1DEC osPfsReadWriteFile
.section .text.osPfsReadWriteFile, "ax", @progbits
.globl osPfsReadWriteFile
osPfsReadWriteFile:
    addiu $sp, $sp, -0x158
    sw $a0, 0x158($sp)
    lw $t7, 0x158($sp)
    sw $a1, 0x15C($sp)
    sw $ra, 0x1C($sp)
    sw $a2, 0x160($sp)
    sw $a3, 0x164($sp)
    lw $t6, 0x15C($sp)
    lw $t8, 0x50($t7)
    slt $at, $t6, $t8
    beq $at, $zero, 1f
     nop
    bgez $t6, 2f
     nop
1:
    b 30f
     li $v0, 0x5
2:
    lw $t9, 0x168($sp)
    blez $t9, 3f
     nop
    andi $t0, $t9, 0x1F
    beq $t0, $zero, 4f
     nop
3:
    b 30f
     li $v0, 0x5
4:
    lw $t1, 0x164($sp)
    bltz $t1, 5f
     nop
    andi $t2, $t1, 0x1F
    beq $t2, $zero, 6f
     nop
5:
    b 30f
     li $v0, 0x5
6:
    lw $t3, 0x158($sp)
    lw $t4, 0x0($t3)
    andi $t5, $t4, 0x1
    bne $t5, $zero, 7f
     nop
    b 30f
     li $v0, 0x5
7:
    jal func_800A83C0
     lw $a0, 0x158($sp)
    li $at, 0x2
    bne $v0, $at, 8f
     nop
    b 30f
     li $v0, 0x2
8:
    lw $t7, 0x158($sp)
    lbu $t8, 0x65($t7)
    beq $t8, $zero, 9f
     nop
    sb $zero, 0x65($t7)
    jal func_800A87DC
     lw $a0, 0x158($sp)
    sw $v0, 0x154($sp)
    lw $t6, 0x154($sp)
    beq $t6, $zero, 9f
     nop
    b 30f
     move $v0, $t6
9:
    lw $t9, 0x158($sp)
    lw $t1, 0x15C($sp)
    addiu $a3, $sp, 0x134
    lw $t0, 0x5C($t9)
    lw $a0, 0x4($t9)
    lw $a1, 0x8($t9)
    jal func_800A7650
     addu $a2, $t0, $t1
    sw $v0, 0x154($sp)
    lw $t2, 0x154($sp)
    beq $t2, $zero, 10f
     nop
    b 30f
     move $v0, $t2
10:
    lw $t4, 0x158($sp)
    lhu $t3, 0x13A($sp)
    lw $t5, 0x60($t4)
    slt $at, $t3, $t5
    bne $at, $zero, 11f
     nop
    lbu $t8, 0x13A($sp)
    lbu $t7, 0x64($t4)
    slt $at, $t8, $t7
    beq $at, $zero, 11f
     nop
    lbu $t6, 0x13B($sp)
    blez $t6, 11f
     slti $at, $t6, 0x80
    bne $at, $zero, 13f
     nop
11:
    lhu $t9, 0x13A($sp)
    li $at, 0x1
    bne $t9, $at, 12f
     nop
    b 30f
     li $v0, 0x5
12:
    b 30f
     li $v0, 0x3
13:
    lbu $t0, 0x163($sp)
    bne $t0, $zero, 14f
     nop
    lbu $t1, 0x13C($sp)
    andi $t2, $t1, 0x2
    bne $t2, $zero, 14f
     nop
    b 30f
     li $v0, 0x6
14:
    lw $t5, 0x164($sp)
    lhu $t8, 0x13A($sp)
    li $t3, 0xFF
    sb $t3, 0x23($sp)
    bgez $t5, 15f
     sra $t4, $t5, 5
    addiu $at, $t5, 0x1F
    sra $t4, $at, 5
15:
    sw $t4, 0x2C($sp)
    lw $t7, 0x2C($sp)
    sh $t8, 0x30($sp)
    slti $at, $t7, 0x8
    bne $at, $zero, 18f
     nop
16:
    lw $a0, 0x158($sp)
    addiu $a1, $sp, 0x23
    addiu $a2, $sp, 0x34
    jal func_800A1CF0
     addiu $a3, $sp, 0x30
    sw $v0, 0x154($sp)
    lw $t6, 0x154($sp)
    beq $t6, $zero, 17f
     nop
    b 30f
     move $v0, $t6
17:
    lw $t9, 0x2C($sp)
    addiu $t0, $t9, -0x8
    sw $t0, 0x2C($sp)
    lw $t1, 0x2C($sp)
    slti $at, $t1, 0x8
    beq $at, $zero, 16b
     nop
18:
    lw $t2, 0x168($sp)
    lw $t5, 0x16C($sp)
    bgez $t2, 19f
     sra $t3, $t2, 5
    addiu $at, $t2, 0x1F
    sra $t3, $at, 5
19:
    sw $t3, 0x28($sp)
    blez $t3, 27f
     sw $t5, 0x24($sp)
20:
    lw $t4, 0x2C($sp)
    li $at, 0x8
    bne $t4, $at, 22f
     nop
    lw $a0, 0x158($sp)
    addiu $a1, $sp, 0x23
    addiu $a2, $sp, 0x34
    jal func_800A1CF0
     addiu $a3, $sp, 0x30
    sw $v0, 0x154($sp)
    lw $t8, 0x154($sp)
    beq $t8, $zero, 21f
     nop
    b 30f
     move $v0, $t8
21:
    sw $zero, 0x2C($sp)
22:
    lw $t7, 0x158($sp)
    lbu $t9, 0x30($sp)
    lbu $t6, 0x65($t7)
    beq $t6, $t9, 23f
     nop
    sb $t9, 0x65($t7)
    jal func_800A87DC
     lw $a0, 0x158($sp)
    sw $v0, 0x154($sp)
    lw $t0, 0x154($sp)
    beq $t0, $zero, 23f
     nop
    b 30f
     move $v0, $t0
23:
    lbu $t1, 0x31($sp)
    lw $t5, 0x2C($sp)
    lbu $t4, 0x163($sp)
    sll $t2, $t1, 3
    addu $t3, $t2, $t5
    bne $t4, $zero, 24f
     sh $t3, 0x20($sp)
    lw $t8, 0x158($sp)
    andi $a2, $t3, 0xFFFF
    lw $a3, 0x24($sp)
    lw $a0, 0x4($t8)
    jal func_800A7650
     lw $a1, 0x8($t8)
    b 25f
     sw $v0, 0x154($sp)
24:
    lw $t6, 0x158($sp)
    lhu $a2, 0x20($sp)
    lw $a3, 0x24($sp)
    lw $a0, 0x4($t6)
    lw $a1, 0x8($t6)
    jal func_800A72D0
     sw $zero, 0x10($sp)
    sw $v0, 0x154($sp)
25:
    lw $t9, 0x154($sp)
    beq $t9, $zero, 26f
     nop
    b 30f
     move $v0, $t9
26:
    lw $t5, 0x28($sp)
    lw $t7, 0x24($sp)
    lw $t1, 0x2C($sp)
    addiu $t4, $t5, -0x1
    sw $t4, 0x28($sp)
    lw $t8, 0x28($sp)
    addiu $t0, $t7, 0x20
    addiu $t2, $t1, 0x1
    sw $t0, 0x24($sp)
    bgtz $t8, 20b
     sw $t2, 0x2C($sp)
27:
    lbu $t3, 0x163($sp)
    li $at, 0x1
    bne $t3, $at, 29f
     nop
    lbu $t6, 0x13C($sp)
    andi $t9, $t6, 0x2
    bne $t9, $zero, 29f
     nop
    lw $t0, 0x158($sp)
    ori $t7, $t6, 0x2
    sb $t7, 0x13C($sp)
    sb $zero, 0x65($t0)
    jal func_800A87DC
     lw $a0, 0x158($sp)
    sw $v0, 0x154($sp)
    lw $t1, 0x154($sp)
    beq $t1, $zero, 28f
     nop
    b 30f
     move $v0, $t1
28:
    lw $t2, 0x158($sp)
    lw $t4, 0x15C($sp)
    addiu $a3, $sp, 0x134
    lw $t5, 0x5C($t2)
    lw $a0, 0x4($t2)
    lw $a1, 0x8($t2)
    sw $zero, 0x10($sp)
    jal func_800A72D0
     addu $a2, $t5, $t4
    sw $v0, 0x154($sp)
    lw $t8, 0x154($sp)
    beq $t8, $zero, 29f
     nop
    b 30f
     move $v0, $t8
29:
    move $v0, $zero
30:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x158
    jr $ra
     nop

# @library 800A21F0 osPfsAllocateFile
.section .text.osPfsAllocateFile, "ax", @progbits
.globl osPfsAllocateFile
osPfsAllocateFile:
    addiu $sp, $sp, -0x278
    sw $a1, 0x27C($sp)
    lhu $t6, 0x27E($sp)
    sw $ra, 0x24($sp)
    sw $a0, 0x278($sp)
    sw $a2, 0x280($sp)
    sw $a3, 0x284($sp)
    sw $zero, 0x268($sp)
    sw $zero, 0x260($sp)
    sb $zero, 0x3A($sp)
    beq $t6, $zero, 1f
     sw $zero, 0x34($sp)
    lw $t7, 0x280($sp)
    bne $t7, $zero, 2f
     nop
1:
    b 27f
     li $v0, 0x5
2:
    lw $t8, 0x28C($sp)
    lw $t1, 0x278($sp)
    addiu $t9, $t8, 0xFF
    bgez $t9, 3f
     sra $t0, $t9, 8
    addiu $at, $t9, 0xFF
    sra $t0, $at, 8
3:
    sw $t0, 0x25C($sp)
    lw $t2, 0x0($t1)
    andi $t3, $t2, 0x1
    bne $t3, $zero, 4f
     nop
    b 27f
     li $v0, 0x5
4:
    jal func_800A83C0
     lw $a0, 0x278($sp)
    li $at, 0x2
    bne $v0, $at, 5f
     nop
    b 27f
     li $v0, 0x2
5:
    lw $t4, 0x288($sp)
    lw $t5, 0x290($sp)
    lw $a0, 0x278($sp)
    lhu $a1, 0x27E($sp)
    lw $a2, 0x280($sp)
    lw $a3, 0x284($sp)
    sw $t4, 0x10($sp)
    jal osPfsFindFile
     sw $t5, 0x14($sp)
    sw $v0, 0x260($sp)
    lw $t6, 0x260($sp)
    beq $t6, $zero, 6f
     li $at, 0x5
    beq $t6, $at, 6f
     nop
    b 27f
     move $v0, $t6
6:
    lw $t7, 0x290($sp)
    li $at, -0x1
    lw $t8, 0x0($t7)
    beq $t8, $at, 7f
     nop
    b 27f
     li $v0, 0x9
7:
    lw $a0, 0x278($sp)
    jal osPfsFreeBlocks
     addiu $a1, $sp, 0x30
    lw $t9, 0x28C($sp)
    lw $t0, 0x30($sp)
    sw $v0, 0x260($sp)
    slt $at, $t0, $t9
    beq $at, $zero, 8f
     nop
    b 27f
     li $v0, 0x7
8:
    lw $t1, 0x25C($sp)
    beq $t1, $zero, 26f
     nop
    lw $t2, 0x290($sp)
    lw $a0, 0x278($sp)
    move $a1, $zero
    move $a2, $zero
    move $a3, $zero
    sw $zero, 0x10($sp)
    jal osPfsFindFile
     sw $t2, 0x14($sp)
    sw $v0, 0x260($sp)
    lw $t3, 0x260($sp)
    beq $t3, $zero, 9f
     li $at, 0x5
    beq $t3, $at, 9f
     nop
    b 27f
     move $v0, $t3
9:
    lw $t4, 0x290($sp)
    li $at, -0x1
    lw $t5, 0x0($t4)
    bne $t5, $at, 10f
     nop
    b 27f
     li $v0, 0x8
10:
    lw $t6, 0x278($sp)
    sb $zero, 0x3B($sp)
    lbu $t7, 0x64($t6)
    blez $t7, 19f
     nop
11:
    lw $a0, 0x278($sp)
    addiu $a1, $sp, 0x15C
    move $a2, $zero
    jal func_800A84BC
     lbu $a3, 0x3B($sp)
    sw $v0, 0x260($sp)
    lw $t8, 0x260($sp)
    beq $t8, $zero, 12f
     nop
    b 27f
     move $v0, $t8
12:
    lbu $t9, 0x3B($sp)
    addiu $t0, $sp, 0x270
    addiu $t1, $sp, 0x26C
    sw $t1, 0x18($sp)
    sw $t0, 0x14($sp)
    lw $a0, 0x278($sp)
    addiu $a1, $sp, 0x15C
    lw $a2, 0x25C($sp)
    addiu $a3, $sp, 0x274
    jal func_800A2674
     sw $t9, 0x10($sp)
    sw $v0, 0x260($sp)
    lw $t2, 0x260($sp)
    beq $t2, $zero, 13f
     nop
    b 27f
     move $v0, $t2
13:
    lw $t3, 0x274($sp)
    li $at, -0x1
    beq $t3, $at, 18f
     nop
    lw $t4, 0x34($sp)
    bne $t4, $zero, 14f
     nop
    lbu $t5, 0x3B($sp)
    sb $t3, 0x2D($sp)
    b 15f
     sb $t5, 0x2C($sp)
14:
    lw $t7, 0x268($sp)
    lbu $t6, 0x3B($sp)
    addiu $a1, $sp, 0x5C
    sll $t8, $t7, 1
    addu $t9, $sp, $t8
    sb $t6, 0x5C($t9)
    lw $t1, 0x268($sp)
    lw $t0, 0x274($sp)
    li $a2, 0x1
    sll $t2, $t1, 1
    addu $t4, $sp, $t2
    sb $t0, 0x5D($t4)
    lbu $a3, 0x3A($sp)
    jal func_800A84BC
     lw $a0, 0x278($sp)
    sw $v0, 0x260($sp)
    lw $t3, 0x260($sp)
    beq $t3, $zero, 15f
     nop
    b 27f
     move $v0, $t3
15:
    sw $zero, 0x264($sp)
16:
    lw $t5, 0x264($sp)
    sll $t7, $t5, 1
    addu $t6, $sp, $t7
    lhu $t6, 0x15C($t6)
    addu $t8, $sp, $t7
    sh $t6, 0x5C($t8)
    lw $t9, 0x264($sp)
    addiu $t1, $t9, 0x1
    slti $at, $t1, 0x80
    bne $at, $zero, 16b
     sw $t1, 0x264($sp)
    lw $t4, 0x34($sp)
    lw $t5, 0x25C($sp)
    lw $t6, 0x270($sp)
    lw $t0, 0x26C($sp)
    lbu $t2, 0x3B($sp)
    addiu $t3, $t4, 0x1
    slt $at, $t6, $t5
    sw $t3, 0x34($sp)
    sw $t0, 0x268($sp)
    beq $at, $zero, 17f
     sb $t2, 0x3A($sp)
    subu $t7, $t5, $t6
    b 18f
     sw $t7, 0x25C($sp)
17:
    b 19f
     sw $zero, 0x25C($sp)
18:
    lbu $t8, 0x3B($sp)
    lw $t0, 0x278($sp)
    addiu $t9, $t8, 0x1
    sb $t9, 0x3B($sp)
    lbu $t2, 0x64($t0)
    andi $t1, $t9, 0xFF
    slt $at, $t1, $t2
    bne $at, $zero, 11b
     nop
19:
    lw $t4, 0x25C($sp)
    bgtz $t4, 20f
     nop
    lw $t3, 0x274($sp)
    li $at, -0x1
    bne $t3, $at, 21f
     nop
20:
    b 27f
     li $v0, 0x3
21:
    lw $t6, 0x268($sp)
    lbu $t5, 0x3B($sp)
    addiu $a1, $sp, 0x5C
    sll $t7, $t6, 1
    addu $t8, $sp, $t7
    sb $t5, 0x5C($t8)
    lw $t0, 0x268($sp)
    lw $t9, 0x274($sp)
    li $a2, 0x1
    sll $t1, $t0, 1
    addu $t2, $sp, $t1
    sb $t9, 0x5D($t2)
    lbu $a3, 0x3A($sp)
    jal func_800A84BC
     lw $a0, 0x278($sp)
    sw $v0, 0x260($sp)
    lw $t4, 0x260($sp)
    beq $t4, $zero, 22f
     nop
    b 27f
     move $v0, $t4
22:
    lhu $t3, 0x2C($sp)
    lhu $t6, 0x27E($sp)
    lw $t5, 0x280($sp)
    sh $zero, 0x46($sp)
    sw $zero, 0x264($sp)
    sh $t3, 0x42($sp)
    sh $t6, 0x40($sp)
    sw $t5, 0x3C($sp)
23:
    lw $t7, 0x284($sp)
    lw $t0, 0x264($sp)
    lbu $t8, 0x0($t7)
    addu $t9, $sp, $t0
    sb $t8, 0x4C($t9)
    lw $t4, 0x264($sp)
    lw $t1, 0x284($sp)
    addiu $t3, $t4, 0x1
    slti $at, $t3, 0x10
    addiu $t2, $t1, 0x1
    sw $t3, 0x264($sp)
    bne $at, $zero, 23b
     sw $t2, 0x284($sp)
    sw $zero, 0x264($sp)
24:
    lw $t6, 0x288($sp)
    lw $t7, 0x264($sp)
    lbu $t5, 0x0($t6)
    addu $t8, $sp, $t7
    sb $t5, 0x48($t8)
    lw $t1, 0x264($sp)
    lw $t0, 0x288($sp)
    addiu $t2, $t1, 0x1
    slti $at, $t2, 0x4
    addiu $t9, $t0, 0x1
    sw $t2, 0x264($sp)
    bne $at, $zero, 24b
     sw $t9, 0x288($sp)
    lw $t4, 0x278($sp)
    lw $t3, 0x290($sp)
    addiu $a3, $sp, 0x3C
    lw $t5, 0x5C($t4)
    lw $t6, 0x0($t3)
    lw $a0, 0x4($t4)
    lw $a1, 0x8($t4)
    sw $zero, 0x10($sp)
    jal func_800A72D0
     addu $a2, $t6, $t5
    sw $v0, 0x260($sp)
    lw $t7, 0x260($sp)
    beq $t7, $zero, 25f
     nop
    b 27f
     move $v0, $t7
25:
    b 27f
     lw $v0, 0x260($sp)
26:
    li $v0, 0x5
27:
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x278
    jr $ra
     nop

# @library 800A29A0 osPfsRepairId
.section .text.osPfsRepairId, "ax", @progbits
.globl osPfsRepairId
osPfsRepairId:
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

# @library 800A2C00 osPfsFileState
.section .text.osPfsFileState, "ax", @progbits
.globl osPfsFileState
osPfsFileState:
    addiu $sp, $sp, -0x150
    sw $a0, 0x150($sp)
    lw $t7, 0x150($sp)
    sw $a1, 0x154($sp)
    sw $ra, 0x14($sp)
    sw $a2, 0x158($sp)
    lw $t6, 0x154($sp)
    lw $t8, 0x50($t7)
    slt $at, $t6, $t8
    beq $at, $zero, 1f
     nop
    bgez $t6, 2f
     nop
1:
    b 19f
     li $v0, 0x5
2:
    lw $t9, 0x150($sp)
    lw $t0, 0x0($t9)
    andi $t1, $t0, 0x1
    bne $t1, $zero, 3f
     nop
    b 19f
     li $v0, 0x5
3:
    jal func_800A83C0
     lw $a0, 0x150($sp)
    li $at, 0x2
    bne $v0, $at, 4f
     nop
    b 19f
     li $v0, 0x2
4:
    lw $t2, 0x150($sp)
    lbu $t3, 0x65($t2)
    beq $t3, $zero, 5f
     nop
    sb $zero, 0x65($t2)
    jal func_800A87DC
     lw $a0, 0x150($sp)
    sw $v0, 0x14C($sp)
    lw $t4, 0x14C($sp)
    beq $t4, $zero, 5f
     nop
    b 19f
     move $v0, $t4
5:
    lw $t5, 0x150($sp)
    lw $t8, 0x154($sp)
    addiu $a3, $sp, 0x28
    lw $t7, 0x5C($t5)
    lw $a0, 0x4($t5)
    lw $a1, 0x8($t5)
    jal func_800A7650
     addu $a2, $t7, $t8
    sw $v0, 0x14C($sp)
    lw $t6, 0x14C($sp)
    beq $t6, $zero, 6f
     nop
    b 19f
     move $v0, $t6
6:
    lhu $t9, 0x2C($sp)
    beq $t9, $zero, 7f
     nop
    lw $t0, 0x28($sp)
    bne $t0, $zero, 8f
     nop
7:
    b 19f
     li $v0, 0x5
8:
    lw $t3, 0x150($sp)
    lhu $t1, 0x2E($sp)
    lw $t2, 0x60($t3)
    slt $at, $t1, $t2
    beq $at, $zero, 9f
     nop
    b 19f
     li $v0, 0x3
9:
    lbu $t4, 0x2F($sp)
    lbu $t5, 0x2E($sp)
    lw $t7, 0x150($sp)
    sw $zero, 0x148($sp)
    sb $t4, 0x1E($sp)
    sb $t5, 0x1F($sp)
    lbu $t8, 0x64($t7)
    slt $at, $t5, $t8
    beq $at, $zero, 15f
     nop
10:
    lw $a0, 0x150($sp)
    addiu $a1, $sp, 0x48
    move $a2, $zero
    jal func_800A84BC
     lbu $a3, 0x1F($sp)
    sw $v0, 0x14C($sp)
    lw $t6, 0x14C($sp)
    beq $t6, $zero, 11f
     nop
    b 19f
     move $v0, $t6
11:
    lbu $t0, 0x1E($sp)
    addiu $t1, $sp, 0x48
    addiu $t9, $sp, 0x24
    sll $t3, $t0, 1
    addu $t2, $t3, $t1
    lhu $at, 0x0($t2)
    sh $at, 0x0($t9)
    lw $t5, 0x148($sp)
    lw $t0, 0x150($sp)
    lhu $t6, 0x24($sp)
    addiu $t8, $t5, 0x1
    sw $t8, 0x148($sp)
    lw $t3, 0x60($t0)
    slt $at, $t6, $t3
    bne $at, $zero, 14f
     nop
12:
    lw $t1, 0x148($sp)
    lbu $t2, 0x25($sp)
    addiu $t5, $sp, 0x48
    addiu $t4, $t1, 0x1
    sll $t7, $t2, 1
    sw $t4, 0x148($sp)
    addu $t8, $t7, $t5
    lhu $at, 0x0($t8)
    addiu $t9, $sp, 0x24
    sh $at, 0x0($t9)
    lbu $t4, 0x1F($sp)
    lbu $t1, 0x24($sp)
    beq $t1, $t4, 13f
     nop
    lbu $t2, 0x25($sp)
    sb $t1, 0x1F($sp)
    b 14f
     sb $t2, 0x1E($sp)
13:
    lw $t5, 0x150($sp)
    lhu $t7, 0x24($sp)
    lw $t6, 0x60($t5)
    slt $at, $t7, $t6
    beq $at, $zero, 12b
     nop
14:
    lhu $t0, 0x24($sp)
    li $at, 0x1
    beq $t0, $at, 15f
     nop
    lw $t8, 0x150($sp)
    lbu $t9, 0x1F($sp)
    lbu $t3, 0x64($t8)
    slt $at, $t9, $t3
    bne $at, $zero, 10b
     nop
15:
    lhu $t4, 0x24($sp)
    li $at, 0x1
    beq $t4, $at, 16f
     nop
    b 19f
     li $v0, 0x3
16:
    lw $t1, 0x148($sp)
    lw $t5, 0x158($sp)
    sll $t2, $t1, 8
    sw $t2, 0x0($t5)
    lw $t6, 0x158($sp)
    lhu $t7, 0x2C($sp)
    sh $t7, 0x8($t6)
    lw $t8, 0x158($sp)
    lw $t0, 0x28($sp)
    sw $t0, 0x4($t8)
    sw $zero, 0x20($sp)
17:
    lw $t9, 0x20($sp)
    lw $t4, 0x158($sp)
    addu $t3, $sp, $t9
    lbu $t3, 0x38($t3)
    addu $t1, $t4, $t9
    sb $t3, 0xE($t1)
    lw $t2, 0x20($sp)
    addiu $t5, $t2, 0x1
    slti $at, $t5, 0x10
    bne $at, $zero, 17b
     sw $t5, 0x20($sp)
    sw $zero, 0x20($sp)
18:
    lw $t7, 0x20($sp)
    lw $t0, 0x158($sp)
    addu $t6, $sp, $t7
    lbu $t6, 0x34($t6)
    addu $t8, $t0, $t7
    sb $t6, 0xA($t8)
    lw $t4, 0x20($sp)
    addiu $t9, $t4, 0x1
    slti $at, $t9, 0x4
    bne $at, $zero, 18b
     sw $t9, 0x20($sp)
    move $v0, $zero
19:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x150
    jr $ra
     nop

# @library 800A2EF0 osPfsDeleteFile
.section .text.osPfsDeleteFile, "ax", @progbits
.globl osPfsDeleteFile
osPfsDeleteFile:
    addiu $sp, $sp, -0x160
    sw $a1, 0x164($sp)
    lhu $t6, 0x166($sp)
    sw $ra, 0x24($sp)
    sw $a0, 0x160($sp)
    sw $a2, 0x168($sp)
    sw $a3, 0x16C($sp)
    beq $t6, $zero, 1f
     sh $zero, 0x32($sp)
    lw $t7, 0x168($sp)
    bne $t7, $zero, 2f
     nop
1:
    b 17f
     li $v0, 0x5
2:
    lw $t8, 0x160($sp)
    lw $t9, 0x0($t8)
    andi $t0, $t9, 0x1
    bne $t0, $zero, 3f
     nop
    b 17f
     li $v0, 0x5
3:
    jal func_800A83C0
     lw $a0, 0x160($sp)
    li $at, 0x2
    bne $v0, $at, 4f
     nop
    b 17f
     li $v0, 0x2
4:
    lw $t1, 0x160($sp)
    lbu $t2, 0x65($t1)
    beq $t2, $zero, 5f
     nop
    sb $zero, 0x65($t1)
    jal func_800A87DC
     lw $a0, 0x160($sp)
    sw $v0, 0x154($sp)
    lw $t3, 0x154($sp)
    beq $t3, $zero, 5f
     nop
    b 17f
     move $v0, $t3
5:
    lw $t4, 0x170($sp)
    addiu $t5, $sp, 0x15C
    sw $t5, 0x14($sp)
    lw $a0, 0x160($sp)
    lhu $a1, 0x166($sp)
    lw $a2, 0x168($sp)
    lw $a3, 0x16C($sp)
    jal osPfsFindFile
     sw $t4, 0x10($sp)
    sw $v0, 0x154($sp)
    lw $t6, 0x154($sp)
    beq $t6, $zero, 6f
     nop
    b 17f
     move $v0, $t6
6:
    lw $t7, 0x15C($sp)
    li $at, -0x1
    bne $t7, $at, 7f
     nop
    b 17f
     li $v0, 0x5
7:
    lw $t8, 0x160($sp)
    lw $t0, 0x15C($sp)
    addiu $a3, $sp, 0x34
    lw $t9, 0x5C($t8)
    lw $a0, 0x4($t8)
    lw $a1, 0x8($t8)
    jal func_800A7650
     addu $a2, $t9, $t0
    sw $v0, 0x154($sp)
    lw $t2, 0x154($sp)
    beq $t2, $zero, 8f
     nop
    b 17f
     move $v0, $t2
8:
    lbu $t1, 0x3B($sp)
    lbu $t3, 0x3A($sp)
    lw $t4, 0x160($sp)
    sb $t1, 0x2F($sp)
    sb $t3, 0x2E($sp)
    lbu $t5, 0x64($t4)
    slt $at, $t3, $t5
    beq $at, $zero, 13f
     nop
9:
    lw $a0, 0x160($sp)
    addiu $a1, $sp, 0x54
    move $a2, $zero
    jal func_800A84BC
     lbu $a3, 0x2E($sp)
    sw $v0, 0x154($sp)
    lw $t6, 0x154($sp)
    beq $t6, $zero, 10f
     nop
    b 17f
     move $v0, $t6
10:
    lbu $t7, 0x2E($sp)
    addiu $t8, $sp, 0x30
    li $t9, 0x1
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    lw $a0, 0x160($sp)
    addiu $a1, $sp, 0x54
    lbu $a2, 0x2F($sp)
    addiu $a3, $sp, 0x32
    jal func_800A31D0
     sw $t7, 0x10($sp)
    sw $v0, 0x154($sp)
    lw $t0, 0x154($sp)
    beq $t0, $zero, 11f
     nop
    b 17f
     move $v0, $t0
11:
    lw $a0, 0x160($sp)
    addiu $a1, $sp, 0x54
    li $a2, 0x1
    jal func_800A84BC
     lbu $a3, 0x2E($sp)
    sw $v0, 0x154($sp)
    lw $t2, 0x154($sp)
    beq $t2, $zero, 12f
     nop
    b 17f
     move $v0, $t2
12:
    lhu $t1, 0x30($sp)
    li $at, 0x1
    beq $t1, $at, 13f
     nop
    lbu $t4, 0x30($sp)
    lbu $t3, 0x31($sp)
    lw $t6, 0x160($sp)
    sb $t4, 0x2E($sp)
    sb $t3, 0x2F($sp)
    lbu $t5, 0x2E($sp)
    lbu $t7, 0x64($t6)
    slt $at, $t5, $t7
    bne $at, $zero, 9b
     nop
13:
    lw $t9, 0x160($sp)
    lbu $t8, 0x2E($sp)
    lbu $t0, 0x64($t9)
    slt $at, $t8, $t0
    bne $at, $zero, 14f
     nop
    b 17f
     li $v0, 0x3
14:
    sw $zero, 0x34($sp)
    sh $zero, 0x38($sp)
    sh $zero, 0x3A($sp)
    sh $zero, 0x3E($sp)
    sw $zero, 0x158($sp)
15:
    lw $t2, 0x158($sp)
    addu $t1, $sp, $t2
    sb $zero, 0x44($t1)
    lw $t4, 0x158($sp)
    addiu $t3, $t4, 0x1
    slti $at, $t3, 0x10
    bne $at, $zero, 15b
     sw $t3, 0x158($sp)
    sw $zero, 0x158($sp)
16:
    lw $t6, 0x158($sp)
    addu $t5, $sp, $t6
    sb $zero, 0x40($t5)
    lw $t7, 0x158($sp)
    addiu $t9, $t7, 0x1
    slti $at, $t9, 0x4
    bne $at, $zero, 16b
     sw $t9, 0x158($sp)
    lw $t8, 0x160($sp)
    sb $zero, 0x3C($sp)
    lw $t2, 0x15C($sp)
    lw $t0, 0x5C($t8)
    lw $a1, 0x8($t8)
    lw $a0, 0x4($t8)
    sw $zero, 0x10($sp)
    addiu $a3, $sp, 0x34
    jal func_800A72D0
     addu $a2, $t0, $t2
    sw $v0, 0x154($sp)
    lw $v0, 0x154($sp)
17:
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x160
    jr $ra
     nop

# @library 800A6360 __osSiRawStartDma
.section .text.__osSiRawStartDma, "ax", @progbits
.globl __osSiRawStartDma
__osSiRawStartDma:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal __osSiDeviceBusy
     sw $a1, 0x1C($sp)
    beq $v0, $zero, 1f
     nop
    b 6f
     li $v0, -0x1
1:
    lw $t6, 0x18($sp)
    li $at, 0x1
    bne $t6, $at, 2f
     nop
    lw $a0, 0x1C($sp)
    jal osWritebackDCache
     li $a1, 0x40
2:
    jal osVirtualToPhysical
     lw $a0, 0x1C($sp)
    lui $t7, %hi(SI_DRAM_ADDR_REG)
    sw $v0, %lo(SI_DRAM_ADDR_REG)($t7)
    lw $t8, 0x18($sp)
    bne $t8, $zero, 3f
     nop
    lui $t9, 0x1FC0                      # 0x1FC007C0
    ori $t9, $t9, 0x7C0
    lui $t0, %hi(SI_PIF_ADDR_RD64B_REG)
    b 4f
     sw $t9, %lo(SI_PIF_ADDR_RD64B_REG)($t0)
3:
    lui $t1, 0x1FC0                      # 0x1FC007C0
    ori $t1, $t1, 0x7C0
    lui $t2, %hi(SI_PIF_ADDR_WR64B_REG)
    sw $t1, %lo(SI_PIF_ADDR_WR64B_REG)($t2)
4:
    lw $t3, 0x18($sp)
    bne $t3, $zero, 5f
     nop
    lw $a0, 0x1C($sp)
    jal osInvalDCache
     li $a1, 0x40
5:
    move $v0, $zero
6:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800A6410 __osSiCreateAccessQueue
.section .text.__osSiCreateAccessQueue, "ax", @progbits
.globl __osSiCreateAccessQueue
__osSiCreateAccessQueue:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x1
    lui $at, %hi(D_800E00A0)
    lui $a0, %hi(D_8015F118)
    lui $a1, %hi(D_8015F110)
    sw $t6, %lo(D_800E00A0)($at)
    addiu $a1, $a1, %lo(D_8015F110)
    addiu $a0, $a0, %lo(D_8015F118)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $a0, %hi(D_8015F118)
    addiu $a0, $a0, %lo(D_8015F118)
    move $a1, $zero
    jal osSendMesg
     move $a2, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800A6460 __osSiGetAccess
.section .text.__osSiGetAccess, "ax", @progbits
.globl __osSiGetAccess
__osSiGetAccess:
    lui $t6, %hi(D_800E00A0)
    lw $t6, %lo(D_800E00A0)($t6)
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     nop
    jal __osSiCreateAccessQueue
     nop
1:
    lui $a0, %hi(D_8015F118)
    addiu $a0, $a0, %lo(D_8015F118)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @library 800A64A4 __osSiRelAccess
.section .text.__osSiRelAccess, "ax", @progbits
.globl __osSiRelAccess
__osSiRelAccess:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(D_8015F118)
    addiu $a0, $a0, %lo(D_8015F118)
    move $a1, $zero
    jal osSendMesg
     move $a2, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800A8850 osPfsChecker
.section .text.osPfsChecker, "ax", @progbits
.globl osPfsChecker
osPfsChecker:
    addiu $sp, $sp, -0x488
    sw $ra, 0x1C($sp)
    sw $a0, 0x488($sp)
    sw $zero, 0x34($sp)
    jal func_800A83C0
     lw $a0, 0x488($sp)
    sw $v0, 0x480($sp)
    lw $t6, 0x480($sp)
    li $at, 0x2
    bne $t6, $at, 1f
     nop
    jal func_800A8164
     lw $a0, 0x488($sp)
    sw $v0, 0x480($sp)
1:
    lw $t7, 0x480($sp)
    beq $t7, $zero, 2f
     nop
    b 39f
     move $v0, $t7
2:
    lw $a0, 0x488($sp)
    jal func_800A8F14
     addiu $a1, $sp, 0x38
    sw $v0, 0x480($sp)
    lw $t8, 0x480($sp)
    beq $t8, $zero, 3f
     nop
    b 39f
     move $v0, $t8
3:
    lw $t9, 0x488($sp)
    sw $zero, 0x484($sp)
    lw $t0, 0x50($t9)
    blez $t0, 17f
     nop
4:
    lw $t1, 0x488($sp)
    lw $t3, 0x484($sp)
    addiu $a3, $sp, 0x25C
    lw $t2, 0x5C($t1)
    lw $a0, 0x4($t1)
    lw $a1, 0x8($t1)
    jal func_800A7650
     addu $a2, $t2, $t3
    sw $v0, 0x480($sp)
    lw $t4, 0x480($sp)
    beq $t4, $zero, 5f
     nop
    b 39f
     move $v0, $t4
5:
    lhu $t5, 0x260($sp)
    beq $t5, $zero, 12f
     nop
    lw $t6, 0x25C($sp)
    beq $t6, $zero, 12f
     nop
    lhu $t7, 0x262($sp)
    lw $t0, 0x488($sp)
    li $t8, 0xFF
    sh $t7, 0x47C($sp)
    sw $zero, 0x2C($sp)
    sw $zero, 0x28($sp)
    sb $t8, 0x33($sp)
    lhu $t9, 0x47C($sp)
    lw $t1, 0x60($t0)
    slt $at, $t9, $t1
    bne $at, $zero, 8f
     nop
    lbu $t2, 0x47C($sp)
    lbu $t3, 0x64($t0)
    slt $at, $t2, $t3
    beq $at, $zero, 8f
     nop
    lbu $t4, 0x47D($sp)
    blez $t4, 8f
     slti $at, $t4, 0x80
    beq $at, $zero, 8f
     nop
6:
    lbu $t5, 0x33($sp)
    lbu $t6, 0x47C($sp)
    beq $t5, $t6, 7f
     nop
    sb $t6, 0x33($sp)
    lw $a0, 0x488($sp)
    addiu $a1, $sp, 0x27C
    move $a2, $zero
    jal func_800A84BC
     move $a3, $t6
    sw $v0, 0x480($sp)
    lw $t7, 0x480($sp)
    beq $t7, $zero, 7f
     li $at, 0x3
    beq $t7, $at, 7f
     nop
    b 39f
     move $v0, $t7
7:
    lhu $t8, 0x47C($sp)
    lw $a0, 0x488($sp)
    addiu $a2, $sp, 0x38
    sh $t8, 0x4($sp)
    jal func_800A90C8
     lw $a1, 0x4($sp)
    lw $t9, 0x28($sp)
    subu $t1, $v0, $t9
    sw $t1, 0x2C($sp)
    lw $t0, 0x2C($sp)
    bne $t0, $zero, 8f
     nop
    lbu $t4, 0x47D($sp)
    li $t2, 0x1
    addiu $t6, $sp, 0x27C
    sll $t5, $t4, 1
    sw $t2, 0x28($sp)
    addu $t7, $t5, $t6
    lhu $at, 0x0($t7)
    addiu $t3, $sp, 0x47C
    sh $at, 0x0($t3)
    lw $t2, 0x488($sp)
    lhu $t0, 0x47C($sp)
    lw $t4, 0x60($t2)
    slt $at, $t0, $t4
    bne $at, $zero, 8f
     nop
    lbu $t5, 0x47C($sp)
    lbu $t6, 0x64($t2)
    slt $at, $t5, $t6
    beq $at, $zero, 8f
     nop
    lbu $t9, 0x47D($sp)
    blez $t9, 8f
     slti $at, $t9, 0x80
    bne $at, $zero, 6b
     nop
8:
    lw $t8, 0x2C($sp)
    bne $t8, $zero, 9f
     nop
    lhu $t3, 0x47C($sp)
    li $at, 0x1
    beq $t3, $at, 16f
     nop
9:
    lw $t7, 0x488($sp)
    sh $zero, 0x260($sp)
    sw $zero, 0x25C($sp)
    sh $zero, 0x262($sp)
    sb $zero, 0x264($sp)
    sh $zero, 0x266($sp)
    lbu $t1, 0x65($t7)
    beq $t1, $zero, 10f
     nop
    sb $zero, 0x65($t7)
    jal func_800A87DC
     lw $a0, 0x488($sp)
    sw $v0, 0x480($sp)
    lw $t0, 0x480($sp)
    beq $t0, $zero, 10f
     nop
    b 39f
     move $v0, $t0
10:
    lw $t4, 0x488($sp)
    lw $t5, 0x484($sp)
    addiu $a3, $sp, 0x25C
    lw $t2, 0x5C($t4)
    lw $a0, 0x4($t4)
    lw $a1, 0x8($t4)
    sw $zero, 0x10($sp)
    jal func_800A72D0
     addu $a2, $t2, $t5
    sw $v0, 0x480($sp)
    lw $t6, 0x480($sp)
    beq $t6, $zero, 11f
     nop
    b 39f
     move $v0, $t6
11:
    lw $t9, 0x34($sp)
    addiu $t8, $t9, 0x1
    b 16f
     sw $t8, 0x34($sp)
12:
    lhu $t3, 0x260($sp)
    bne $t3, $zero, 13f
     nop
    lw $t1, 0x25C($sp)
    beq $t1, $zero, 16f
     nop
13:
    lw $t7, 0x488($sp)
    sh $zero, 0x260($sp)
    sw $zero, 0x25C($sp)
    sh $zero, 0x262($sp)
    sb $zero, 0x264($sp)
    sh $zero, 0x266($sp)
    lbu $t0, 0x65($t7)
    beq $t0, $zero, 14f
     nop
    sb $zero, 0x65($t7)
    jal func_800A87DC
     lw $a0, 0x488($sp)
    sw $v0, 0x480($sp)
    lw $t4, 0x480($sp)
    beq $t4, $zero, 14f
     nop
    b 39f
     move $v0, $t4
14:
    lw $t2, 0x488($sp)
    lw $t6, 0x484($sp)
    addiu $a3, $sp, 0x25C
    lw $t5, 0x5C($t2)
    lw $a0, 0x4($t2)
    lw $a1, 0x8($t2)
    sw $zero, 0x10($sp)
    jal func_800A72D0
     addu $a2, $t5, $t6
    sw $v0, 0x480($sp)
    lw $t9, 0x480($sp)
    beq $t9, $zero, 15f
     nop
    b 39f
     move $v0, $t9
15:
    lw $t8, 0x34($sp)
    addiu $t3, $t8, 0x1
    sw $t3, 0x34($sp)
16:
    lw $t1, 0x484($sp)
    lw $t7, 0x488($sp)
    addiu $t0, $t1, 0x1
    sw $t0, 0x484($sp)
    lw $t4, 0x50($t7)
    slt $at, $t0, $t4
    bne $at, $zero, 4b
     nop
17:
    lw $t2, 0x488($sp)
    sw $zero, 0x484($sp)
    lw $t5, 0x50($t2)
    blez $t5, 22f
     nop
18:
    lw $t6, 0x488($sp)
    lw $t8, 0x484($sp)
    addiu $a3, $sp, 0x25C
    lw $t9, 0x5C($t6)
    lw $a0, 0x4($t6)
    lw $a1, 0x8($t6)
    jal func_800A7650
     addu $a2, $t9, $t8
    sw $v0, 0x480($sp)
    lw $t3, 0x480($sp)
    beq $t3, $zero, 19f
     nop
    b 39f
     move $v0, $t3
19:
    lhu $t1, 0x260($sp)
    beq $t1, $zero, 20f
     nop
    lw $t7, 0x25C($sp)
    beq $t7, $zero, 20f
     nop
    lw $t4, 0x488($sp)
    lhu $t0, 0x262($sp)
    lhu $t2, 0x62($t4)
    slt $at, $t0, $t2
    bne $at, $zero, 20f
     nop
    lw $t5, 0x484($sp)
    sll $t6, $t5, 1
    addu $t9, $sp, $t6
    b 21f
     sh $t0, 0x23C($t9)
20:
    lw $t8, 0x484($sp)
    sll $t3, $t8, 1
    addu $t1, $sp, $t3
    sh $zero, 0x23C($t1)
21:
    lw $t7, 0x484($sp)
    lw $t2, 0x488($sp)
    addiu $t4, $t7, 0x1
    sw $t4, 0x484($sp)
    lw $t5, 0x50($t2)
    slt $at, $t4, $t5
    bne $at, $zero, 18b
     nop
22:
    lw $t0, 0x488($sp)
    sb $zero, 0x33($sp)
    lbu $t6, 0x64($t0)
    blez $t6, 36f
     nop
23:
    lw $a0, 0x488($sp)
    addiu $a1, $sp, 0x27C
    move $a2, $zero
    jal func_800A84BC
     lbu $a3, 0x33($sp)
    sw $v0, 0x480($sp)
    lw $t9, 0x480($sp)
    beq $t9, $zero, 24f
     li $at, 0x3
    beq $t9, $at, 24f
     nop
    b 39f
     move $v0, $t9
24:
    lbu $t8, 0x33($sp)
    blez $t8, 25f
     nop
    li $t3, 0x1
    b 26f
     sw $t3, 0x24($sp)
25:
    lw $t1, 0x488($sp)
    lw $t7, 0x60($t1)
    sw $t7, 0x24($sp)
26:
    lw $t2, 0x24($sp)
    sw $zero, 0x484($sp)
    blez $t2, 28f
     nop
27:
    lw $t4, 0x484($sp)
    sll $t5, $t4, 1
    addu $t0, $sp, $t5
    lhu $t0, 0x27C($t0)
    addu $t6, $sp, $t5
    sh $t0, 0x37C($t6)
    lw $t9, 0x484($sp)
    lw $t3, 0x24($sp)
    addiu $t8, $t9, 0x1
    slt $at, $t8, $t3
    bne $at, $zero, 27b
     sw $t8, 0x484($sp)
28:
    lw $t1, 0x484($sp)
    slti $at, $t1, 0x80
    beq $at, $zero, 30f
     nop
29:
    lw $t2, 0x484($sp)
    li $t7, 0x3
    sll $t4, $t2, 1
    addu $t0, $sp, $t4
    sh $t7, 0x37C($t0)
    lw $t5, 0x484($sp)
    addiu $t6, $t5, 0x1
    slti $at, $t6, 0x80
    bne $at, $zero, 29b
     sw $t6, 0x484($sp)
30:
    lw $t9, 0x488($sp)
    sw $zero, 0x484($sp)
    lw $t8, 0x50($t9)
    blez $t8, 34f
     nop
31:
    lw $t3, 0x484($sp)
    addiu $t2, $sp, 0x23C
    lbu $t0, 0x33($sp)
    sll $t1, $t3, 1
    addu $t7, $t1, $t2
    lbu $t4, 0x0($t7)
    bne $t4, $t0, 33f
     nop
    lw $t6, 0x488($sp)
    lhu $t5, 0x0($t7)
    lhu $t9, 0x62($t6)
    slt $at, $t5, $t9
    bne $at, $zero, 33f
     nop
32:
    lw $t8, 0x484($sp)
    addiu $t0, $sp, 0x27C
    addiu $t2, $sp, 0x20
    sll $t3, $t8, 1
    addu $t1, $sp, $t3
    lbu $t1, 0x23D($t1)
    sll $t4, $t1, 1
    addu $t7, $t4, $t0
    sb $t1, 0x23($sp)
    lhu $at, 0x0($t7)
    addiu $t0, $sp, 0x20
    addiu $t1, $sp, 0x37C
    sh $at, 0x0($t2)
    lbu $t8, 0x23($sp)
    lhu $at, 0x0($t0)
    sll $t3, $t8, 1
    addu $t4, $t3, $t1
    sh $at, 0x0($t4)
    lw $t7, 0x484($sp)
    addiu $t1, $sp, 0x20
    lhu $at, 0x0($t1)
    addiu $t8, $sp, 0x23C
    sll $t9, $t7, 1
    addu $t3, $t9, $t8
    sh $at, 0x0($t3)
    lw $t0, 0x484($sp)
    addiu $t7, $sp, 0x23C
    lbu $t5, 0x33($sp)
    sll $t2, $t0, 1
    addu $t9, $t2, $t7
    lbu $t8, 0x0($t9)
    bne $t8, $t5, 33f
     nop
    lw $t3, 0x488($sp)
    lhu $t6, 0x0($t9)
    lhu $t1, 0x62($t3)
    slt $at, $t6, $t1
    beq $at, $zero, 32b
     nop
33:
    lw $t4, 0x484($sp)
    lw $t2, 0x488($sp)
    addiu $t0, $t4, 0x1
    sw $t0, 0x484($sp)
    lw $t7, 0x50($t2)
    slt $at, $t0, $t7
    bne $at, $zero, 31b
     nop
34:
    lw $a0, 0x488($sp)
    addiu $a1, $sp, 0x37C
    li $a2, 0x1
    jal func_800A84BC
     lbu $a3, 0x33($sp)
    sw $v0, 0x480($sp)
    lw $t8, 0x480($sp)
    beq $t8, $zero, 35f
     nop
    b 39f
     move $v0, $t8
35:
    lbu $t5, 0x33($sp)
    lw $t6, 0x488($sp)
    addiu $t9, $t5, 0x1
    sb $t9, 0x33($sp)
    lbu $t1, 0x64($t6)
    andi $t3, $t9, 0xFF
    slt $at, $t3, $t1
    bne $at, $zero, 23b
     nop
36:
    lw $t4, 0x34($sp)
    beq $t4, $zero, 37f
     nop
    lw $t2, 0x488($sp)
    lw $t0, 0x0($t2)
    ori $t7, $t0, 0x2
    b 38f
     sw $t7, 0x0($t2)
37:
    lw $t8, 0x488($sp)
    li $at, -0x3
    lw $t5, 0x0($t8)
    and $t9, $t5, $at
    sw $t9, 0x0($t8)
38:
    move $v0, $zero
39:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x488
    jr $ra
     nop

# @library 800AA420 __osSiRawReadIo
.section .text.__osSiRawReadIo, "ax", @progbits
.globl __osSiRawReadIo
__osSiRawReadIo:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal __osSiDeviceBusy
     sw $a1, 0x1C($sp)
    beq $v0, $zero, 1f
     nop
    b 2f
     li $v0, -0x1
1:
    lw $t6, 0x18($sp)
    lui $at, 0xA000                      # 0xA0000000
    lw $t9, 0x1C($sp)
    or $t7, $t6, $at
    lw $t8, 0x0($t7)
    move $v0, $zero
    sw $t8, 0x0($t9)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800AA470 __osSiRawWriteIo
.section .text.__osSiRawWriteIo, "ax", @progbits
.globl __osSiRawWriteIo
__osSiRawWriteIo:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal __osSiDeviceBusy
     sw $a1, 0x1C($sp)
    beq $v0, $zero, 1f
     nop
    b 2f
     li $v0, -0x1
1:
    lw $t7, 0x18($sp)
    lw $t6, 0x1C($sp)
    lui $at, 0xA000                      # 0xA0000000
    or $t8, $t7, $at
    move $v0, $zero
    sw $t6, 0x0($t8)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800AE690 __osSiDeviceBusy
.section .text.__osSiDeviceBusy, "ax", @progbits
.globl __osSiDeviceBusy
__osSiDeviceBusy:
    lui $t6, %hi(SI_STATUS_REG)
    lw $a0, %lo(SI_STATUS_REG)($t6)
    addiu $sp, $sp, -0x8
    andi $t7, $a0, 0x3
    beq $t7, $zero, 1f
     nop
    b 2f
     li $v0, 0x1
1:
    move $v0, $zero
2:
    jr $ra
     addiu $sp, $sp, 0x8
