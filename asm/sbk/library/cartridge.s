# The cartridge interface and its manager.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 800A3EE0 osCreatePiManager
.section .text.osCreatePiManager, "ax", @progbits
.globl osCreatePiManager
osCreatePiManager:
    addiu $sp, $sp, -0x30
    lui $t6, %hi(D_800DF2F0)
    lw $t6, %lo(D_800DF2F0)($t6)
    sw $ra, 0x1C($sp)
    sw $a0, 0x30($sp)
    sw $a1, 0x34($sp)
    sw $a2, 0x38($sp)
    bne $t6, $zero, 3f
     sw $a3, 0x3C($sp)
    lw $a0, 0x34($sp)
    lw $a1, 0x38($sp)
    jal osCreateMesgQueue
     lw $a2, 0x3C($sp)
    lui $a0, %hi(D_8015DE90)
    lui $a1, %hi(D_8015DEA8)
    addiu $a1, $a1, %lo(D_8015DEA8)
    addiu $a0, $a0, %lo(D_8015DE90)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $t7, %hi(D_800E0120)
    lw $t7, %lo(D_800E0120)($t7)
    bne $t7, $zero, 1f
     nop
    jal __osPiCreateAccessQueue
     nop
1:
    lui $a1, %hi(D_8015DE90)
    lui $a2, 0x2222                      # 0x22222222
    ori $a2, $a2, 0x2222
    addiu $a1, $a1, %lo(D_8015DE90)
    jal osSetEventMesg
     li $a0, 0x8
    li $t8, -0x1
    sw $t8, 0x28($sp)
    jal osGetThreadPri
     move $a0, $zero
    sw $v0, 0x24($sp)
    lw $t9, 0x24($sp)
    lw $t0, 0x30($sp)
    slt $at, $t9, $t0
    beq $at, $zero, 2f
     nop
    sw $t9, 0x28($sp)
    move $a0, $zero
    jal osSetThreadPri
     move $a1, $t0
2:
    jal __osDisableInt
     nop
    lui $at, %hi(D_800DF2F8)
    lw $t3, 0x34($sp)
    lui $t2, %hi(D_8015CCE0)
    lui $t4, %hi(D_8015DE90)
    li $t1, 0x1
    addiu $t2, $t2, %lo(D_8015CCE0)
    addiu $t4, $t4, %lo(D_8015DE90)
    sw $t1, %lo(D_800DF2F0)($at)
    sw $t2, %lo(D_800DF2F4)($at)
    sw $t4, %lo(D_800DF2FC)($at)
    lui $t8, %hi(D_8015CE90)
    sw $t3, %lo(D_800DF2F8)($at)
    lw $t0, 0x30($sp)
    lui $at, %hi(D_800DF308)
    lui $t5, %hi(D_8015F278)
    lui $t6, %hi(osPiRawStartDma)
    lui $t7, %hi(osEPiRawStartDma)
    addiu $t8, $t8, %lo(D_8015CE90)
    addiu $t5, $t5, %lo(D_8015F278)
    addiu $t6, $t6, %lo(osPiRawStartDma)
    addiu $t7, $t7, %lo(osEPiRawStartDma)
    addiu $t9, $t8, 0x1000
    lui $a2, %hi(__osDevMgrMain)
    lui $a3, %hi(D_800DF2F0)
    sw $v0, 0x2C($sp)
    sw $t5, %lo(D_800DF300)($at)
    sw $t6, %lo(D_800DF304)($at)
    sw $t7, %lo(D_800DF308)($at)
    addiu $a3, $a3, %lo(D_800DF2F0)
    addiu $a2, $a2, %lo(__osDevMgrMain)
    sw $t9, 0x10($sp)
    move $a0, $t2
    move $a1, $zero
    jal osCreateThread
     sw $t0, 0x14($sp)
    lui $a0, %hi(D_8015CCE0)
    jal osStartThread
     addiu $a0, $a0, %lo(D_8015CCE0)
    jal __osRestoreInt
     lw $a0, 0x2C($sp)
    lw $t1, 0x28($sp)
    li $at, -0x1
    beq $t1, $at, 3f
     nop
    move $a0, $zero
    jal osSetThreadPri
     move $a1, $t1
3:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @library 800A42D0 osPiStartDma
.section .text.osPiStartDma, "ax", @progbits
.globl osPiStartDma
osPiStartDma:
    addiu $sp, $sp, -0x28
    lui $t6, %hi(D_800DF2F0)
    lw $t6, %lo(D_800DF2F0)($t6)
    sw $ra, 0x1C($sp)
    sw $a0, 0x28($sp)
    sw $a1, 0x2C($sp)
    sw $a2, 0x30($sp)
    sw $a3, 0x34($sp)
    sw $s1, 0x18($sp)
    bne $t6, $zero, 1f
     sw $s0, 0x14($sp)
    b 6f
     li $v0, -0x1
1:
    lw $t7, 0x30($sp)
    bne $t7, $zero, 2f
     nop
    lw $t9, 0x28($sp)
    li $t8, 0xB
    b 3f
     sh $t8, 0x0($t9)
2:
    lw $t1, 0x28($sp)
    li $t0, 0xC
    sh $t0, 0x0($t1)
3:
    lw $t2, 0x2C($sp)
    lw $t3, 0x28($sp)
    li $at, 0x1
    sb $t2, 0x2($t3)
    lw $t5, 0x28($sp)
    lw $t4, 0x40($sp)
    sw $t4, 0x4($t5)
    lw $t7, 0x28($sp)
    lw $t6, 0x38($sp)
    sw $t6, 0x8($t7)
    lw $t9, 0x28($sp)
    lw $t8, 0x34($sp)
    sw $t8, 0xC($t9)
    lw $t1, 0x28($sp)
    lw $t0, 0x3C($sp)
    sw $t0, 0x10($t1)
    lw $t2, 0x28($sp)
    sw $zero, 0x14($t2)
    lw $t3, 0x2C($sp)
    bne $t3, $at, 4f
     nop
    jal osPiGetCmdQueue
     nop
    move $s1, $v0
    move $a0, $s1
    lw $a1, 0x28($sp)
    jal osJamMesg
     move $a2, $zero
    b 5f
     move $s0, $v0
4:
    jal osPiGetCmdQueue
     nop
    move $s1, $v0
    move $a0, $s1
    lw $a1, 0x28($sp)
    jal osSendMesg
     move $a2, $zero
    move $s0, $v0
5:
    move $v0, $s0
6:
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 800AA5A0 osPiReadIo
.section .text.osPiReadIo, "ax", @progbits
.globl osPiReadIo
osPiReadIo:
    lui $t6, %hi(PI_STATUS_REG)
    lw $a2, %lo(PI_STATUS_REG)($t6)
    addiu $sp, $sp, -0x8
    andi $t7, $a2, 0x3
    beq $t7, $zero, 2f
     nop
1:
    lui $t8, %hi(PI_STATUS_REG)
    lw $a2, %lo(PI_STATUS_REG)($t8)
    andi $t9, $a2, 0x3
    bne $t9, $zero, 1b
     nop
2:
    lui $t0, %hi(osRomBase)
    lw $t0, %lo(osRomBase)($t0)
    lui $at, 0xA000                      # 0xA0000000
    move $v0, $zero
    or $t1, $t0, $a0
    or $t2, $t1, $at
    lw $t3, 0x0($t2)
    addiu $sp, $sp, 0x8
    jr $ra
     sw $t3, 0x0($a1)

# @library 800AA890 __osPiCreateAccessQueue
.section .text.__osPiCreateAccessQueue, "ax", @progbits
.globl __osPiCreateAccessQueue
__osPiCreateAccessQueue:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x1
    lui $at, %hi(D_800E0120)
    lui $a0, %hi(D_8015F278)
    lui $a1, %hi(D_8015F270)
    sw $t6, %lo(D_800E0120)($at)
    addiu $a1, $a1, %lo(D_8015F270)
    addiu $a0, $a0, %lo(D_8015F278)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $a0, %hi(D_8015F278)
    addiu $a0, $a0, %lo(D_8015F278)
    move $a1, $zero
    jal osSendMesg
     move $a2, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800AA8E0 __osPiGetAccess
.section .text.__osPiGetAccess, "ax", @progbits
.globl __osPiGetAccess
__osPiGetAccess:
    lui $t6, %hi(D_800E0120)
    lw $t6, %lo(D_800E0120)($t6)
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     nop
    jal __osPiCreateAccessQueue
     nop
1:
    lui $a0, %hi(D_8015F278)
    addiu $a0, $a0, %lo(D_8015F278)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @library 800AA924 __osPiRelAccess
.section .text.__osPiRelAccess, "ax", @progbits
.globl __osPiRelAccess
__osPiRelAccess:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(D_8015F278)
    addiu $a0, $a0, %lo(D_8015F278)
    move $a1, $zero
    jal osSendMesg
     move $a2, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800AA970 osPiRawStartDma
.section .text.osPiRawStartDma, "ax", @progbits
.globl osPiRawStartDma
osPiRawStartDma:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $a0, 0x28($sp)
    sw $a1, 0x2C($sp)
    sw $a2, 0x30($sp)
    sw $a3, 0x34($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    lui $t6, %hi(PI_STATUS_REG)
    lw $s0, %lo(PI_STATUS_REG)($t6)
    andi $t7, $s0, 0x3
    beq $t7, $zero, 2f
     nop
1:
    lui $t8, %hi(PI_STATUS_REG)
    lw $s0, %lo(PI_STATUS_REG)($t8)
    andi $t9, $s0, 0x3
    bne $t9, $zero, 1b
     nop
2:
    jal osVirtualToPhysical
     lw $a0, 0x30($sp)
    lui $t0, %hi(PI_DRAM_ADDR_REG)
    sw $v0, %lo(PI_DRAM_ADDR_REG)($t0)
    lui $t1, %hi(osRomBase)
    lw $t1, %lo(osRomBase)($t1)
    lw $t2, 0x2C($sp)
    lui $at, 0x1FFF                      # 0x1FFFFFFF
    ori $at, $at, 0xFFFF
    or $t3, $t1, $t2
    and $t4, $t3, $at
    lui $t5, %hi(PI_CART_ADDR_REG)
    sw $t4, %lo(PI_CART_ADDR_REG)($t5)
    lw $s1, 0x28($sp)
    beq $s1, $zero, 3f
     li $at, 0x1
    beq $s1, $at, 4f
     nop
    b 5f
     nop
3:
    lw $t6, 0x34($sp)
    lui $t8, %hi(PI_WR_LEN_REG)
    addiu $t7, $t6, -0x1
    b 6f
     sw $t7, %lo(PI_WR_LEN_REG)($t8)
4:
    lw $t9, 0x34($sp)
    lui $t1, %hi(PI_RD_LEN_REG)
    addiu $t0, $t9, -0x1
    b 6f
     sw $t0, %lo(PI_RD_LEN_REG)($t1)
5:
    b 7f
     li $v0, -0x1
6:
    move $v0, $zero
7:
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 800AAA50 osEPiRawStartDma
.section .text.osEPiRawStartDma, "ax", @progbits
.globl osEPiRawStartDma
osEPiRawStartDma:
    addiu $sp, $sp, -0x30
    sw $ra, 0x1C($sp)
    sw $a0, 0x30($sp)
    sw $a1, 0x34($sp)
    sw $a2, 0x38($sp)
    sw $a3, 0x3C($sp)
    sw $s0, 0x18($sp)
    lui $t6, %hi(PI_STATUS_REG)
    lw $t7, %lo(PI_STATUS_REG)($t6)
    andi $t8, $t7, 0x3
    beq $t8, $zero, 2f
     sw $t7, 0x2C($sp)
1:
    lui $t9, %hi(PI_STATUS_REG)
    lw $t0, %lo(PI_STATUS_REG)($t9)
    sw $t0, 0x2C($sp)
    lw $t1, 0x2C($sp)
    andi $t2, $t1, 0x3
    bne $t2, $zero, 1b
     nop
2:
    lw $t3, 0x30($sp)
    lui $t6, %hi(D_800DF310)
    lbu $t4, 0x9($t3)
    sll $t5, $t4, 2
    addu $t6, $t6, $t5
    lw $t6, %lo(D_800DF310)($t6)
    sw $t4, 0x28($sp)
    beq $t6, $t3, 11f
     nop
    bne $t4, $zero, 6f
     sw $t6, 0x24($sp)
    lbu $t7, 0x5($t6)
    lbu $t8, 0x5($t3)
    beq $t7, $t8, 3f
     nop
    lui $t9, %hi(PI_BSD_DOM1_LAT_REG)
    sw $t8, %lo(PI_BSD_DOM1_LAT_REG)($t9)
3:
    lw $t0, 0x24($sp)
    lw $t2, 0x30($sp)
    lbu $t1, 0x6($t0)
    lbu $t5, 0x6($t2)
    beq $t1, $t5, 4f
     nop
    lui $t4, %hi(PI_BSD_DOM1_PGS_REG)
    sw $t5, %lo(PI_BSD_DOM1_PGS_REG)($t4)
4:
    lw $t6, 0x24($sp)
    lw $t7, 0x30($sp)
    lbu $t3, 0x7($t6)
    lbu $t8, 0x7($t7)
    beq $t3, $t8, 5f
     nop
    lui $t9, %hi(PI_BSD_DOM1_RLS_REG)
    sw $t8, %lo(PI_BSD_DOM1_RLS_REG)($t9)
5:
    lw $t0, 0x24($sp)
    lw $t1, 0x30($sp)
    lbu $t2, 0x8($t0)
    lbu $t5, 0x8($t1)
    beq $t2, $t5, 10f
     nop
    lui $t4, %hi(PI_BSD_DOM1_PWD_REG)
    b 10f
     sw $t5, %lo(PI_BSD_DOM1_PWD_REG)($t4)
6:
    lw $t6, 0x24($sp)
    lw $t3, 0x30($sp)
    lbu $t7, 0x5($t6)
    lbu $t8, 0x5($t3)
    beq $t7, $t8, 7f
     nop
    lui $t9, %hi(PI_BSD_DOM2_LAT_REG)
    sw $t8, %lo(PI_BSD_DOM2_LAT_REG)($t9)
7:
    lw $t0, 0x24($sp)
    lw $t2, 0x30($sp)
    lbu $t1, 0x6($t0)
    lbu $t5, 0x6($t2)
    beq $t1, $t5, 8f
     nop
    lui $t4, %hi(PI_BSD_DOM2_PGS_REG)
    sw $t5, %lo(PI_BSD_DOM2_PGS_REG)($t4)
8:
    lw $t6, 0x24($sp)
    lw $t7, 0x30($sp)
    lbu $t3, 0x7($t6)
    lbu $t8, 0x7($t7)
    beq $t3, $t8, 9f
     nop
    lui $t9, %hi(PI_BSD_DOM2_RLS_REG)
    sw $t8, %lo(PI_BSD_DOM2_RLS_REG)($t9)
9:
    lw $t0, 0x24($sp)
    lw $t1, 0x30($sp)
    lbu $t2, 0x8($t0)
    lbu $t5, 0x8($t1)
    beq $t2, $t5, 10f
     nop
    lui $t4, %hi(PI_BSD_DOM2_PWD_REG)
    sw $t5, %lo(PI_BSD_DOM2_PWD_REG)($t4)
10:
    lw $t7, 0x28($sp)
    lw $t6, 0x30($sp)
    lui $at, %hi(D_800DF310)
    sll $t3, $t7, 2
    addu $at, $at, $t3
    sw $t6, %lo(D_800DF310)($at)
11:
    jal osVirtualToPhysical
     lw $a0, 0x3C($sp)
    lui $t8, %hi(PI_DRAM_ADDR_REG)
    sw $v0, %lo(PI_DRAM_ADDR_REG)($t8)
    lw $t9, 0x30($sp)
    lw $t1, 0x38($sp)
    lui $at, 0x1FFF                      # 0x1FFFFFFF
    lw $t0, 0xC($t9)
    ori $at, $at, 0xFFFF
    lui $t4, %hi(PI_CART_ADDR_REG)
    or $t2, $t0, $t1
    and $t5, $t2, $at
    sw $t5, %lo(PI_CART_ADDR_REG)($t4)
    lw $s0, 0x34($sp)
    beq $s0, $zero, 12f
     li $at, 0x1
    beq $s0, $at, 13f
     nop
    b 14f
     nop
12:
    lw $t7, 0x40($sp)
    lui $t3, %hi(PI_WR_LEN_REG)
    addiu $t6, $t7, -0x1
    b 15f
     sw $t6, %lo(PI_WR_LEN_REG)($t3)
13:
    lw $t8, 0x40($sp)
    lui $t0, %hi(PI_RD_LEN_REG)
    addiu $t9, $t8, -0x1
    b 15f
     sw $t9, %lo(PI_RD_LEN_REG)($t0)
14:
    b 16f
     li $v0, -0x1
15:
    move $v0, $zero
16:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @library 800AAC80 __osDevMgrMain
# @table 800E1D80 __osDevMgrMain_table
.section .text.__osDevMgrMain, "ax", @progbits
.globl __osDevMgrMain
__osDevMgrMain:
    addiu $sp, $sp, -0x48
    sw $a0, 0x48($sp)
    lw $t6, 0x48($sp)
    sw $ra, 0x1C($sp)
    sw $zero, 0x30($sp)
    sw $zero, 0x44($sp)
    sw $zero, 0x38($sp)
    sw $t6, 0x34($sp)
1:
    lw $t7, 0x34($sp)
    addiu $a1, $sp, 0x44
    li $a2, 0x1
    jal osRecvMesg
     lw $a0, 0x8($t7)
    lw $t8, 0x44($sp)
    lw $t9, 0x14($t8)
    beq $t9, $zero, 10f
     nop
    lbu $t0, 0x4($t9)
    li $at, 0x2
    bne $t0, $at, 10f
     nop
    lw $t1, 0x14($t9)
    beq $t1, $zero, 2f
     li $at, 0x1
    bne $t1, $at, 10f
     nop
2:
    lw $t2, 0x44($sp)
    li $t0, -0x1
    li $at, 0x3
    lw $t3, 0x14($t2)
    addiu $t4, $t3, 0x14
    sw $t4, 0x28($sp)
    lhu $t5, 0x6($t4)
    sll $t6, $t5, 3
    addu $t6, $t6, $t5
    sll $t6, $t6, 2
    addu $t7, $t4, $t6
    addiu $t8, $t7, 0x18
    sw $t8, 0x2C($sp)
    sw $t0, 0x8($t4)
    lw $t9, 0x28($sp)
    lhu $t1, 0x4($t9)
    beq $t1, $at, 3f
     nop
    lw $t2, 0x2C($sp)
    lw $t3, 0x4($t2)
    lw $t5, 0xC($t2)
    subu $t6, $t3, $t5
    sw $t6, 0x4($t2)
3:
    lw $t7, 0x28($sp)
    li $at, 0x2
    lhu $t8, 0x4($t7)
    bne $t8, $at, 4f
     nop
    lw $t0, 0x44($sp)
    lw $t4, 0x14($t0)
    lw $t9, 0x14($t4)
    bne $t9, $zero, 4f
     nop
    li $t1, 0x1
    b 5f
     sw $t1, 0x30($sp)
4:
    sw $zero, 0x30($sp)
5:
    lw $t3, 0x34($sp)
    addiu $a1, $sp, 0x3C
    li $a2, 0x1
    jal osRecvMesg
     lw $a0, 0x10($t3)
    lui $a0, 0x10                        # 0x00100401
    jal __osResetGlobalIntMask
     ori $a0, $a0, 0x401
    lw $t6, 0x28($sp)
    lw $t5, 0x44($sp)
    lui $at, 0x8000                      # 0x80000000
    lw $a2, 0x10($t6)
    lui $a1, 0x500                       # 0x05000510
    ori $a1, $a1, 0x510
    or $t2, $a2, $at
    move $a2, $t2
    jal __osEPiRawWriteIo
     lw $a0, 0x14($t5)
6:
    lw $t7, 0x34($sp)
    addiu $a1, $sp, 0x40
    li $a2, 0x1
    jal osRecvMesg
     lw $a0, 0xC($t7)
    lw $t8, 0x44($sp)
    li $at, 0x1D
    lw $t0, 0x14($t8)
    addiu $t4, $t0, 0x14
    sw $t4, 0x28($sp)
    lhu $t9, 0x6($t4)
    sll $t1, $t9, 3
    addu $t1, $t1, $t9
    sll $t1, $t1, 2
    addu $t3, $t4, $t1
    addiu $t5, $t3, 0x18
    sw $t5, 0x2C($sp)
    lw $t6, 0x18($t3)
    bne $t6, $at, 8f
     nop
    lw $a2, 0x10($t4)
    lui $at, 0x1000                      # 0x10000000
    lui $a1, 0x500                       # 0x05000510
    or $t2, $a2, $at
    move $a2, $t2
    ori $a1, $a1, 0x510
    jal __osEPiRawWriteIo
     lw $a0, 0x14($t8)
    lw $t7, 0x44($sp)
    lw $t0, 0x28($sp)
    lui $a1, 0x500                       # 0x05000510
    ori $a1, $a1, 0x510
    lw $a0, 0x14($t7)
    jal __osEPiRawWriteIo
     lw $a2, 0x10($t0)
    lw $t9, 0x44($sp)
    lui $a1, 0x500                       # 0x05000508
    ori $a1, $a1, 0x508
    addiu $a2, $sp, 0x24
    jal __osEPiRawReadIo
     lw $a0, 0x14($t9)
    lw $t1, 0x24($sp)
    lui $at, 0x200                       # 0x02000000
    and $t5, $t1, $at
    beq $t5, $zero, 7f
     nop
    lw $t6, 0x28($sp)
    lw $t3, 0x44($sp)
    lui $at, 0x100                       # 0x01000000
    lw $a2, 0x10($t6)
    lui $a1, 0x500                       # 0x05000510
    ori $a1, $a1, 0x510
    or $t8, $a2, $at
    move $a2, $t8
    jal __osEPiRawWriteIo
     lw $a0, 0x14($t3)
7:
    lw $t2, 0x2C($sp)
    li $t4, 0x4
    li $t7, 0x2
    lui $t0, %hi(PI_STATUS_REG)
    lui $a0, 0x10                        # 0x00100C01
    sw $t4, 0x0($t2)
    sw $t7, %lo(PI_STATUS_REG)($t0)
    jal __osSetGlobalIntMask
     ori $a0, $a0, 0xC01
8:
    lw $t9, 0x44($sp)
    move $a2, $zero
    lw $a0, 0x4($t9)
    jal osSendMesg
     move $a1, $t9
    lw $t1, 0x30($sp)
    li $at, 0x1
    bne $t1, $at, 9f
     nop
    lw $t5, 0x44($sp)
    lw $t3, 0x14($t5)
    lw $t6, 0x2C($t3)
    bne $t6, $zero, 9f
     nop
    b 6b
     sw $zero, 0x30($sp)
9:
    lw $t8, 0x34($sp)
    move $a1, $zero
    move $a2, $zero
    jal osSendMesg
     lw $a0, 0x10($t8)
    lw $t4, 0x44($sp)
    li $at, 0x1
    lw $t2, 0x14($t4)
    lhu $t7, 0x1A($t2)
    bne $t7, $at, 1b
     nop
    jal osYieldThread
     nop
    b 1b
     nop
10:
    lw $t0, 0x44($sp)
    lhu $t9, 0x0($t0)
    addiu $t1, $t9, -0xA
    sltiu $at, $t1, 0x7
    beq $at, $zero, 16f
     nop
    sll $t1, $t1, 2
    lui $at, %hi(__osDevMgrMain_table)
    addu $at, $at, $t1
    lw $t1, %lo(__osDevMgrMain_table)($at)
    jr $t1
     nop
11:
    lw $t5, 0x34($sp)
    addiu $a1, $sp, 0x3C
    li $a2, 0x1
    jal osRecvMesg
     lw $a0, 0x10($t5)
    lw $t6, 0x34($sp)
    lw $t3, 0x44($sp)
    move $a0, $zero
    lw $t9, 0x14($t6)
    lw $a1, 0xC($t3)
    lw $a2, 0x8($t3)
    jalr $t9
     lw $a3, 0x10($t3)
    b 17f
     sw $v0, 0x38($sp)
12:
    lw $t8, 0x34($sp)
    addiu $a1, $sp, 0x3C
    li $a2, 0x1
    jal osRecvMesg
     lw $a0, 0x10($t8)
    lw $t2, 0x34($sp)
    lw $t4, 0x44($sp)
    li $a0, 0x1
    lw $t9, 0x14($t2)
    lw $a1, 0xC($t4)
    lw $a2, 0x8($t4)
    jalr $t9
     lw $a3, 0x10($t4)
    b 17f
     sw $v0, 0x38($sp)
13:
    lw $t7, 0x34($sp)
    addiu $a1, $sp, 0x3C
    li $a2, 0x1
    jal osRecvMesg
     lw $a0, 0x10($t7)
    lw $t0, 0x44($sp)
    lw $t5, 0x34($sp)
    move $a1, $zero
    lw $t1, 0x10($t0)
    lw $a0, 0x14($t0)
    lw $a2, 0xC($t0)
    lw $a3, 0x8($t0)
    sw $t1, 0x10($sp)
    lw $t9, 0x18($t5)
    jalr $t9
     nop
    b 17f
     sw $v0, 0x38($sp)
14:
    lw $t3, 0x34($sp)
    addiu $a1, $sp, 0x3C
    li $a2, 0x1
    jal osRecvMesg
     lw $a0, 0x10($t3)
    lw $t6, 0x44($sp)
    lw $t4, 0x34($sp)
    li $a1, 0x1
    lw $t8, 0x10($t6)
    lw $a0, 0x14($t6)
    lw $a2, 0xC($t6)
    lw $a3, 0x8($t6)
    sw $t8, 0x10($sp)
    lw $t9, 0x18($t4)
    jalr $t9
     nop
    b 17f
     sw $v0, 0x38($sp)
15:
    lw $t2, 0x44($sp)
    move $a2, $zero
    lw $a0, 0x4($t2)
    jal osSendMesg
     move $a1, $t2
    li $t7, -0x1
    b 17f
     sw $t7, 0x38($sp)
16:
    li $t0, -0x1
    sw $t0, 0x38($sp)
17:
    lw $t1, 0x38($sp)
    bne $t1, $zero, 1b
     nop
    lw $t5, 0x34($sp)
    addiu $a1, $sp, 0x40
    li $a2, 0x1
    jal osRecvMesg
     lw $a0, 0xC($t5)
    lw $t3, 0x44($sp)
    move $a2, $zero
    lw $a0, 0x4($t3)
    jal osSendMesg
     move $a1, $t3
    lw $t6, 0x34($sp)
    move $a1, $zero
    move $a2, $zero
    jal osSendMesg
     lw $a0, 0x10($t6)
    b 1b
     nop
    nop
    nop
    nop
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop
.section .rodata.__osDevMgrMain_table, "a", @progbits
__osDevMgrMain_table:
    .word 15b
    .word 11b
    .word 12b
    .word 16b
    .word 16b
    .word 13b
    .word 14b

# @library 800AB3A0 osPiGetCmdQueue
.section .text.osPiGetCmdQueue, "ax", @progbits
.globl osPiGetCmdQueue
osPiGetCmdQueue:
    lui $t6, %hi(D_800DF2F0)
    lw $t6, %lo(D_800DF2F0)($t6)
    bne $t6, $zero, 1f
     nop
    jr $ra
     move $v0, $zero
1:
    lui $v0, %hi(D_800DF2F8)
    lw $v0, %lo(D_800DF2F8)($v0)
    jr $ra
     nop

# @library 800AFE00 __osEPiRawWriteIo
.section .text.__osEPiRawWriteIo, "ax", @progbits
.globl __osEPiRawWriteIo
__osEPiRawWriteIo:
    lui $t6, %hi(PI_STATUS_REG)
    lw $a3, %lo(PI_STATUS_REG)($t6)
    addiu $sp, $sp, -0x8
    andi $t7, $a3, 0x3
    beq $t7, $zero, 2f
     nop
1:
    lui $t8, %hi(PI_STATUS_REG)
    lw $a3, %lo(PI_STATUS_REG)($t8)
    andi $t9, $a3, 0x3
    bne $t9, $zero, 1b
     nop
2:
    lw $t0, 0xC($a0)
    lui $at, 0xA000                      # 0xA0000000
    addiu $sp, $sp, 0x8
    or $t1, $t0, $a1
    or $t2, $t1, $at
    sw $a2, 0x0($t2)
    jr $ra
     move $v0, $zero

# @library 800AFE50 __osEPiRawReadIo
.section .text.__osEPiRawReadIo, "ax", @progbits
.globl __osEPiRawReadIo
__osEPiRawReadIo:
    lui $t6, %hi(PI_STATUS_REG)
    lw $a3, %lo(PI_STATUS_REG)($t6)
    addiu $sp, $sp, -0x8
    andi $t7, $a3, 0x3
    beq $t7, $zero, 2f
     nop
1:
    lui $t8, %hi(PI_STATUS_REG)
    lw $a3, %lo(PI_STATUS_REG)($t8)
    andi $t9, $a3, 0x3
    bne $t9, $zero, 1b
     nop
2:
    lw $t0, 0xC($a0)
    lui $at, 0xA000                      # 0xA0000000
    move $v0, $zero
    or $t1, $t0, $a1
    or $t2, $t1, $at
    lw $t3, 0x0($t2)
    addiu $sp, $sp, 0x8
    jr $ra
     sw $t3, 0x0($a2)
