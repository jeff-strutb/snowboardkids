# The cartridge interface and its manager.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 8007B400 osEPiStartDma
.section .text.osEPiStartDma, "ax", @progbits
.globl osEPiStartDma
osEPiStartDma:
    lui $v0, %hi(D_8009BE20)
    lw $v0, %lo(D_8009BE20)($v0)
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    bne $v0, $zero, 1f
     sw $ra, 0x14($sp)
    j 5f
     li $v0, -0x1
1:
    bne $a2, $zero, 2f
     sw $a0, 0x14($s0)
    j 3f
     li $v0, 0xF
2:
    li $v0, 0x10
3:
    sh $v0, 0x0($s0)
    lbu $v1, 0x2($s0)
    li $v0, 0x1
    bne $v1, $v0, 4f
     nop
    jal osPiGetCmdQueue
     nop
    addu $a0, $v0, $zero
    addu $a1, $s0, $zero
    jal osJamMesg
     addu $a2, $zero, $zero
    j 5f
     nop
4:
    jal osPiGetCmdQueue
     nop
    addu $a0, $v0, $zero
    addu $a1, $s0, $zero
    jal osSendMesg
     addu $a2, $zero, $zero
5:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007B4A0 osDriveRomInit
.section .text.osDriveRomInit, "ax", @progbits
.globl osDriveRomInit
osDriveRomInit:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    lui $s1, %hi(D_800A8AAC)
    addiu $s1, $s1, %lo(D_800A8AAC)
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x0($s1)
    lui $v1, 0xA600                      # 0xA6000000
    beq $v0, $v1, 1f
     addiu $a0, $s1, 0x8
    li $v0, 0x1
    lui $at, %hi(D_800A8AA4)
    sb $v0, %lo(D_800A8AA4)($at)
    li $v0, 0x40
    sw $v1, 0x0($s1)
    lui $at, %hi(D_800A8AA5)
    sb $v0, %lo(D_800A8AA5)($at)
    li $v0, 0x7
    lui $at, %hi(D_800A8AA8)
    sb $v0, %lo(D_800A8AA8)($at)
    lui $at, %hi(D_800A8AA6)
    sb $v0, %lo(D_800A8AA6)($at)
    li $v0, 0x2
    lui $at, %hi(D_800A8AA7)
    sb $v0, %lo(D_800A8AA7)($at)
    lui $at, %hi(D_800A8AA9)
    sb $zero, %lo(D_800A8AA9)($at)
    lui $at, %hi(D_800A8AB0)
    sw $zero, %lo(D_800A8AB0)($at)
    jal bzero
     li $a1, 0x60
    jal __osDisableInt
     addiu $s0, $s1, -0xC
    lui $v1, %hi(D_8009BE3C)
    lw $v1, %lo(D_8009BE3C)($v1)
    addu $a0, $v0, $zero
    lui $at, %hi(D_8009BE3C)
    sw $s0, %lo(D_8009BE3C)($at)
    jal __osRestoreInt
     sw $v1, -0xC($s1)
1:
    lui $v0, %hi(D_800A8AA0)
    addiu $v0, $v0, %lo(D_800A8AA0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007B560 osPiStartDma
.section .text.osPiStartDma, "ax", @progbits
.globl osPiStartDma
osPiStartDma:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lw $a0, 0x28($sp)
    lui $v0, %hi(D_8009BE20)
    lw $v0, %lo(D_8009BE20)($v0)
    lw $t0, 0x2C($sp)
    lw $v1, 0x30($sp)
    bne $v0, $zero, 1f
     sw $ra, 0x14($sp)
    j 4f
     li $v0, -0x1
1:
    bne $a2, $zero, 2f
     li $v0, 0xC
    li $v0, 0xB
2:
    sh $v0, 0x0($s0)
    li $v0, 0x1
    sb $a1, 0x2($s0)
    sw $v1, 0x4($s0)
    sw $a0, 0x8($s0)
    sw $a3, 0xC($s0)
    sw $t0, 0x10($s0)
    bne $a1, $v0, 3f
     sw $zero, 0x14($s0)
    jal osPiGetCmdQueue
     nop
    addu $a0, $v0, $zero
    addu $a1, $s0, $zero
    jal osJamMesg
     addu $a2, $zero, $zero
    j 4f
     nop
3:
    jal osPiGetCmdQueue
     nop
    addu $a0, $v0, $zero
    addu $a1, $s0, $zero
    jal osSendMesg
     addu $a2, $zero, $zero
4:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007BC10 osCartRomInit
.section .text.osCartRomInit, "ax", @progbits
.globl osCartRomInit
osCartRomInit:
    addiu $sp, $sp, -0x40
    sw $ra, 0x38($sp)
    sw $s1, 0x34($sp)
    jal __osPiGetAccess
     sw $s0, 0x30($sp)
    lui $v0, %hi(D_8009BE10)
    lw $v0, %lo(D_8009BE10)($v0)
    beq $v0, $zero, 3f
     nop
    lui $v0, %hi(D_800AB0BC)
    addiu $v0, $v0, %lo(D_800AB0BC)
    addiu $a0, $v0, 0x10
    lui $at, %hi(D_8009BE10)
    sw $zero, %lo(D_8009BE10)($at)
    sb $zero, 0x0($v0)
    lui $v0, 0xB000                      # 0xB0000000
    lui $at, %hi(D_800AB0C4)
    sw $v0, %lo(D_800AB0C4)($at)
    lui $at, %hi(D_800AB0C1)
    sb $zero, %lo(D_800AB0C1)($at)
    lui $at, %hi(D_800AB0C8)
    sw $zero, %lo(D_800AB0C8)($at)
    jal bzero
     li $a1, 0x60
    lui $v0, 0xA460                      # 0xA4600010
    ori $v0, $v0, 0x10
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x3
    beq $v0, $zero, 2f
     lui $v1, 0xA460                      # 0xA4600010
    ori $v1, $v1, 0x10
1:
    lw $v0, 0x0($v1)
    andi $v0, $v0, 0x3
    bne $v0, $zero, 1b
     nop
2:
    lui $a3, 0xA460                      # 0xA4600014
    ori $a3, $a3, 0x14
    lui $t0, 0xA460                      # 0xA460001C
    ori $t0, $t0, 0x1C
    lui $t1, 0xA460                      # 0xA4600020
    ori $t1, $t1, 0x20
    lui $t2, 0xA460                      # 0xA4600018
    lui $s1, %hi(D_800AB0C4)
    addiu $s1, $s1, %lo(D_800AB0C4)
    lw $v1, 0x0($s1)
    ori $t2, $t2, 0x18
    li $a0, 0xFF
    li $v0, 0x3
    sw $a0, 0x0($a3)
    sw $zero, 0x0($t0)
    sw $v0, 0x0($t1)
    lui $v0, 0xA000                      # 0xA0000000
    sw $a0, 0x0($t2)
    lui $a2, %hi(D_800AB0C1)
    lbu $a2, %lo(D_800AB0C1)($a2)
    or $v1, $v1, $v0
    lw $v0, 0x0($v1)
    sll $a2, $a2, 2
    srl $a1, $v0, 8
    srl $a0, $v0, 16
    andi $a0, $a0, 0xF
    srl $v1, $v0, 20
    andi $v1, $v1, 0xF
    lui $at, %hi(D_800AB0BD)
    sb $v0, %lo(D_800AB0BD)($at)
    andi $v0, $v0, 0xFF
    lui $at, %hi(D_800AB0C0)
    sb $a1, %lo(D_800AB0C0)($at)
    andi $a1, $a1, 0xFF
    lui $at, %hi(D_800AB0BE)
    sb $a0, %lo(D_800AB0BE)($at)
    lui $at, %hi(D_800AB0BF)
    sb $v1, %lo(D_800AB0BF)($at)
    sw $v0, 0x0($a3)
    sw $a0, 0x0($t0)
    sw $v1, 0x0($t1)
    sw $a1, 0x0($t2)
    lui $v1, %hi(D_8009BE40)
    addu $v1, $v1, $a2
    lw $v1, %lo(D_8009BE40)($v1)
    lui $v0, %hi(D_800AB0BC)
    lbu $v0, %lo(D_800AB0BC)($v0)
    sb $v0, 0x4($v1)
    lui $v0, %hi(D_800AB0C1)
    lbu $v0, %lo(D_800AB0C1)($v0)
    sll $v0, $v0, 2
    lui $v1, %hi(D_8009BE40)
    addu $v1, $v1, $v0
    lw $v1, %lo(D_8009BE40)($v1)
    lui $v0, %hi(D_800AB0BD)
    lbu $v0, %lo(D_800AB0BD)($v0)
    sb $v0, 0x5($v1)
    lui $v0, %hi(D_800AB0C1)
    lbu $v0, %lo(D_800AB0C1)($v0)
    sll $v0, $v0, 2
    lui $v1, %hi(D_8009BE40)
    addu $v1, $v1, $v0
    lw $v1, %lo(D_8009BE40)($v1)
    lui $v0, %hi(D_800AB0BE)
    lbu $v0, %lo(D_800AB0BE)($v0)
    sb $v0, 0x6($v1)
    lui $v0, %hi(D_800AB0C1)
    lbu $v0, %lo(D_800AB0C1)($v0)
    sll $v0, $v0, 2
    lui $v1, %hi(D_8009BE40)
    addu $v1, $v1, $v0
    lw $v1, %lo(D_8009BE40)($v1)
    lui $v0, %hi(D_800AB0BF)
    lbu $v0, %lo(D_800AB0BF)($v0)
    sb $v0, 0x7($v1)
    lui $v0, %hi(D_800AB0C1)
    lbu $v0, %lo(D_800AB0C1)($v0)
    sll $v0, $v0, 2
    lui $v1, %hi(D_8009BE40)
    addu $v1, $v1, $v0
    lw $v1, %lo(D_8009BE40)($v1)
    lui $v0, %hi(D_800AB0C0)
    lbu $v0, %lo(D_800AB0C0)($v0)
    jal __osDisableInt
     sb $v0, 0x8($v1)
    lui $v1, %hi(D_8009BE3C)
    lw $v1, %lo(D_8009BE3C)($v1)
    addu $a0, $v0, $zero
    addiu $s0, $s1, -0xC
    lui $at, %hi(D_8009BE3C)
    sw $s0, %lo(D_8009BE3C)($at)
    jal __osRestoreInt
     sw $v1, -0xC($s1)
3:
    jal __osPiRelAccess
     nop
    lui $v0, %hi(D_800AB0B8)
    addiu $v0, $v0, %lo(D_800AB0B8)
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @library 8007DC30 osCreatePiManager
.section .text.osCreatePiManager, "ax", @progbits
.globl osCreatePiManager
osCreatePiManager:
    addiu $sp, $sp, -0x38
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $s5, 0x2C($sp)
    addu $s5, $a1, $zero
    sw $s4, 0x28($sp)
    lui $s4, %hi(D_8009BE20)
    addiu $s4, $s4, %lo(D_8009BE20)
    sw $ra, 0x30($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    lw $v0, 0x0($s4)
    addu $a1, $a2, $zero
    bne $v0, $zero, 3f
     addu $a2, $a3, $zero
    jal osCreateMesgQueue
     addu $a0, $s5, $zero
    lui $s3, %hi(D_800A7820)
    addiu $s3, $s3, %lo(D_800A7820)
    addu $a0, $s3, $zero
    lui $a1, %hi(D_800A7838)
    addiu $a1, $a1, %lo(D_800A7838)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $v0, %hi(D_8009D1C0)
    lw $v0, %lo(D_8009D1C0)($v0)
    bnel $v0, $zero, 1f
     li $a0, 0x8
    jal __osPiCreateAccessQueue
     nop
    li $a0, 0x8
1:
    addu $a1, $s3, $zero
    lui $a2, 0x2222                      # 0x22222222
    jal osSetEventMesg
     ori $a2, $a2, 0x2222
    li $s2, -0x1
    jal osGetThreadPri
     addu $a0, $zero, $zero
    addu $v1, $v0, $zero
    slt $v0, $v1, $s0
    beq $v0, $zero, 2f
     nop
    addu $s2, $v1, $zero
    addu $a0, $zero, $zero
    jal osSetThreadPri
     addu $a1, $s0, $zero
2:
    jal __osDisableInt
     nop
    lui $s1, %hi(D_800A6670)
    addiu $s1, $s1, %lo(D_800A6670)
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    lui $a2, %hi(__osDevMgrMain)
    addiu $a2, $a2, %lo(__osDevMgrMain)
    li $v1, 0x1
    sw $v1, 0x0($s4)
    lui $v1, %hi(D_800AB180)
    addiu $v1, $v1, %lo(D_800AB180)
    lui $at, %hi(D_8009BE30)
    sw $v1, %lo(D_8009BE30)($at)
    lui $v1, %hi(osPiRawStartDma)
    addiu $v1, $v1, %lo(osPiRawStartDma)
    lui $at, %hi(D_8009BE34)
    sw $v1, %lo(D_8009BE34)($at)
    lui $v1, %hi(osEPiRawStartDma)
    addiu $v1, $v1, %lo(osEPiRawStartDma)
    lui $at, %hi(D_8009BE38)
    sw $v1, %lo(D_8009BE38)($at)
    lui $v1, %hi(D_800A7820)
    addiu $v1, $v1, %lo(D_800A7820)
    sw $s0, 0x14($sp)
    addu $s0, $v0, $zero
    addu $a3, $s4, $zero
    lui $at, %hi(D_8009BE24)
    sw $s1, %lo(D_8009BE24)($at)
    lui $at, %hi(D_8009BE28)
    sw $s5, %lo(D_8009BE28)($at)
    lui $at, %hi(D_8009BE2C)
    sw $s3, %lo(D_8009BE2C)($at)
    jal osCreateThread
     sw $v1, 0x10($sp)
    jal osStartThread
     addu $a0, $s1, $zero
    jal __osRestoreInt
     addu $a0, $s0, $zero
    li $v0, -0x1
    beq $s2, $v0, 3f
     addu $a0, $zero, $zero
    jal osSetThreadPri
     addu $a1, $s2, $zero
3:
    lw $ra, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @library 8007F1F0 createSpeedParam
.section .text.createSpeedParam, "ax", @progbits
.globl createSpeedParam
createSpeedParam:
    lui $a1, 0xA460                      # 0xA4600014
    ori $a1, $a1, 0x14
    lui $a2, 0xA460                      # 0xA4600018
    ori $a2, $a2, 0x18
    lui $a3, 0xA460                      # 0xA460001C
    ori $a3, $a3, 0x1C
    lui $t0, 0xA460                      # 0xA4600020
    ori $t0, $t0, 0x20
    lui $t1, 0xA460                      # 0xA4600024
    ori $t1, $t1, 0x24
    lui $a0, 0xA460                      # 0xA4600028
    ori $a0, $a0, 0x28
    lui $v1, 0xA460                      # 0xA460002C
    ori $v1, $v1, 0x2C
    lui $v0, 0xA460                      # 0xA4600030
    ori $v0, $v0, 0x30
    lw $a1, 0x0($a1)
    lw $a2, 0x0($a2)
    lw $a3, 0x0($a3)
    lw $t0, 0x0($t0)
    lw $t1, 0x0($t1)
    lw $a0, 0x0($a0)
    lw $v1, 0x0($v1)
    lw $t2, 0x0($v0)
    li $v0, 0x7
    lui $at, %hi(D_800AB1D4)
    sb $v0, %lo(D_800AB1D4)($at)
    lui $at, %hi(D_800A8D1C)
    sb $v0, %lo(D_800A8D1C)($at)
    lui $at, %hi(D_800AB1D5)
    sb $a1, %lo(D_800AB1D5)($at)
    lui $at, %hi(D_800AB1D8)
    sb $a2, %lo(D_800AB1D8)($at)
    lui $at, %hi(D_800AB1D6)
    sb $a3, %lo(D_800AB1D6)($at)
    lui $at, %hi(D_800AB1D7)
    sb $t0, %lo(D_800AB1D7)($at)
    lui $at, %hi(D_800A8D1D)
    sb $t1, %lo(D_800A8D1D)($at)
    lui $at, %hi(D_800A8D20)
    sb $a0, %lo(D_800A8D20)($at)
    lui $at, %hi(D_800A8D1E)
    sb $v1, %lo(D_800A8D1E)($at)
    lui $at, %hi(D_800A8D1F)
    jr $ra
     sb $t2, %lo(D_800A8D1F)($at)

# @library 80080040 osPiRawReadIo
.section .text.osPiRawReadIo, "ax", @progbits
.globl osPiRawReadIo
osPiRawReadIo:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    bne $s0, $zero, 1f
     sw $ra, 0x18($sp)
    lui $a0, %hi(D_8009EFB4)
    addiu $a0, $a0, %lo(D_8009EFB4)
    lui $a1, %hi(D_8009EFB8)
    addiu $a1, $a1, %lo(D_8009EFB8)
    jal __assert
     li $a2, 0x3D
1:
    lui $v0, 0xA460                      # 0xA4600010
    ori $v0, $v0, 0x10
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x3
    beq $v0, $zero, 3f
     lui $v1, 0xA460                      # 0xA4600010
    ori $v1, $v1, 0x10
2:
    lw $v0, 0x0($v1)
    andi $v0, $v0, 0x3
    bne $v0, $zero, 2b
     nop
3:
    lui $v0, %hi(osRomBase)
    lw $v0, %lo(osRomBase)($v0)
    lui $v1, 0xA000                      # 0xA0000000
    or $v0, $v0, $s1
    or $v0, $v0, $v1
    lw $v0, 0x0($v0)
    sw $v0, 0x0($s0)
    addu $v0, $zero, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 800800E0 osPiRawStartDma
.section .text.osPiRawStartDma, "ax", @progbits
.globl osPiRawStartDma
osPiRawStartDma:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    lui $v0, 0xA460                      # 0xA4600010
    ori $v0, $v0, 0x10
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    lw $v0, 0x0($v0)
    addu $a0, $a2, $zero
    andi $v0, $v0, 0x3
    beq $v0, $zero, 2f
     addu $s2, $a3, $zero
    lui $v1, 0xA460                      # 0xA4600010
    ori $v1, $v1, 0x10
1:
    lw $v0, 0x0($v1)
    andi $v0, $v0, 0x3
    bne $v0, $zero, 1b
     nop
2:
    jal osVirtualToPhysical
     nop
    lui $a2, 0xA460                      # 0xA4600004
    ori $a2, $a2, 0x4
    lui $a1, 0x1FFF                      # 0x1FFFFFFF
    lui $v1, %hi(osRomBase)
    lw $v1, %lo(osRomBase)($v1)
    ori $a1, $a1, 0xFFFF
    lui $a0, %hi(PI_DRAM_ADDR_REG)
    sw $v0, %lo(PI_DRAM_ADDR_REG)($a0)
    or $v1, $v1, $s1
    and $v1, $v1, $a1
    sw $v1, 0x0($a2)
    beq $s0, $zero, 3f
     li $v0, 0x1
    beq $s0, $v0, 4f
     lui $v1, 0xA460                      # 0xA4600000
    j 6f
     li $v0, -0x1
3:
    lui $v1, 0xA460                      # 0xA460000C
    j 5f
     ori $v1, $v1, 0xC
4:
    ori $v1, $v1, 0x8
5:
    addiu $v0, $s2, -0x1
    sw $v0, 0x0($v1)
    addu $v0, $zero, $zero
6:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 800801B0 osPiGetCmdQueue
.section .text.osPiGetCmdQueue, "ax", @progbits
.globl osPiGetCmdQueue
osPiGetCmdQueue:
    lui $v1, %hi(D_8009BE20)
    lw $v1, %lo(D_8009BE20)($v1)
    beq $v1, $zero, 1f
     addu $v0, $zero, $zero
    lui $v0, %hi(D_8009BE28)
    lw $v0, %lo(D_8009BE28)($v0)
1:
    jr $ra
     nop

# @library 800801D0 __osDevMgrMain
# @table 8009EFC8 __osDevMgrMain_table
.section .text.__osDevMgrMain, "ax", @progbits
.globl __osDevMgrMain
__osDevMgrMain:
    addiu $sp, $sp, -0x48
    sw $s2, 0x30($sp)
    addu $s2, $a0, $zero
    sw $s4, 0x38($sp)
    li $s4, 0x2
    sw $s5, 0x3C($sp)
    li $s5, 0x1
    sw $ra, 0x40($sp)
    sw $s3, 0x34($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    sw $zero, 0x18($sp)
1:
    lw $a0, 0x8($s2)
    addiu $a1, $sp, 0x18
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x18($sp)
    lw $s0, 0x14($v0)
    beq $s0, $zero, 9f
     nop
    lbu $v0, 0x4($s0)
    bne $v0, $s4, 8f
     nop
    lw $v0, 0x14($s0)
    sltiu $v0, $v0, 0x2
    beq $v0, $zero, 8f
     li $v0, -0x1
    lhu $v1, 0x1A($s0)
    sw $v0, 0x1C($s0)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $s0, $v0
    lhu $v1, 0x18($s0)
    addiu $s1, $v0, 0x2C
    li $v0, 0x3
    beq $v1, $v0, 2f
     nop
    lw $v0, 0x4($s1)
    lw $v1, 0xC($s1)
    subu $v0, $v0, $v1
    sw $v0, 0x4($s1)
2:
    lhu $v0, 0x18($s0)
    bne $v0, $s4, 3f
     addu $s3, $zero, $zero
    lw $v0, 0x18($sp)
    lw $v0, 0x14($v0)
    lw $v0, 0x14($v0)
    sltiu $s3, $v0, 0x1
3:
    lw $a0, 0x10($s2)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lui $a0, 0x10                        # 0x00100401
    jal __osResetGlobalIntMask
     ori $a0, $a0, 0x401
    lui $a1, 0x500                       # 0x05000510
    lw $v0, 0x18($sp)
    ori $a1, $a1, 0x510
    lw $v1, 0x24($s0)
    lw $a0, 0x14($v0)
    lui $a2, 0x8000                      # 0x80000000
    jal __osEPiRawWriteIo
     or $a2, $v1, $a2
4:
    lw $a0, 0xC($s2)
    addiu $a1, $sp, 0x20
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x18($sp)
    lw $s0, 0x14($v0)
    lhu $v1, 0x1A($s0)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $s0, $v0
    addiu $s1, $v0, 0x2C
    lw $v1, 0x0($s1)
    li $v0, 0x1D
    bne $v1, $v0, 6f
     addu $a0, $s0, $zero
    lui $a1, 0x500                       # 0x05000510
    lw $v0, 0x24($s0)
    ori $a1, $a1, 0x510
    lui $a2, 0x1000                      # 0x10000000
    jal __osEPiRawWriteIo
     or $a2, $v0, $a2
    lw $v0, 0x18($sp)
    lw $a2, 0x24($s0)
    lw $a0, 0x14($v0)
    lui $a1, 0x500                       # 0x05000510
    jal __osEPiRawWriteIo
     ori $a1, $a1, 0x510
    lw $v0, 0x18($sp)
    lui $a1, 0x500                       # 0x05000508
    lw $a0, 0x14($v0)
    ori $a1, $a1, 0x508
    jal __osEPiRawReadIo
     addiu $a2, $sp, 0x24
    lw $v0, 0x24($sp)
    lui $v1, 0x200                       # 0x02000000
    and $v0, $v0, $v1
    beq $v0, $zero, 5f
     lui $a1, 0x500                       # 0x05000510
    lw $v0, 0x18($sp)
    ori $a1, $a1, 0x510
    lw $v1, 0x24($s0)
    lw $a0, 0x14($v0)
    lui $a2, 0x100                       # 0x01000000
    jal __osEPiRawWriteIo
     or $a2, $v1, $a2
5:
    lui $v1, 0xA460                      # 0xA4600010
    ori $v1, $v1, 0x10
    lui $a0, 0x10                        # 0x00100C01
    li $v0, 0x4
    sw $v0, 0x0($s1)
    sw $s4, 0x0($v1)
    jal __osSetGlobalIntMask
     ori $a0, $a0, 0xC01
6:
    lw $a1, 0x18($sp)
    lw $a0, 0x4($a1)
    jal osSendMesg
     addu $a2, $zero, $zero
    bne $s3, $s5, 7f
     nop
    lw $v0, 0x18($sp)
    lw $v0, 0x14($v0)
    lw $v0, 0x2C($v0)
    beq $v0, $zero, 4b
     addu $s3, $zero, $zero
7:
    lw $a0, 0x10($s2)
    addu $a1, $zero, $zero
    jal osSendMesg
     addu $a2, $zero, $zero
    lw $v0, 0x18($sp)
    lw $v0, 0x14($v0)
    lhu $v0, 0x1A($v0)
    bne $v0, $s5, 1b
     nop
    jal osYieldThread
     nop
    j 1b
     nop
8:
    lw $v0, 0x18($sp)
9:
    lhu $v0, 0x0($v0)
    addiu $v1, $v0, -0xA
    sltiu $v0, $v1, 0x7
    beq $v0, $zero, 15f
     sll $v0, $v1, 2
    lui $at, %hi(__osDevMgrMain_table)
    addu $at, $at, $v0
    lw $v0, %lo(__osDevMgrMain_table)($at)
    jr $v0
     nop
10:
    lw $a0, 0x10($s2)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x18($sp)
    lw $a1, 0xC($v0)
    lw $a2, 0x8($v0)
    lw $a3, 0x10($v0)
    lw $v0, 0x14($s2)
    jalr $v0
     addu $a0, $zero, $zero
    j 16f
     nop
11:
    lw $a0, 0x10($s2)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x18($sp)
    lw $a1, 0xC($v0)
    lw $a2, 0x8($v0)
    lw $a3, 0x10($v0)
    lw $v0, 0x14($s2)
    jalr $v0
     li $a0, 0x1
    j 16f
     nop
12:
    lw $a0, 0x10($s2)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x18($sp)
    lw $v1, 0x10($v0)
    sw $v1, 0x10($sp)
    lw $a0, 0x14($v0)
    lw $a2, 0xC($v0)
    lw $a3, 0x8($v0)
    lw $v0, 0x18($s2)
    jalr $v0
     addu $a1, $zero, $zero
    j 16f
     nop
13:
    lw $a0, 0x10($s2)
    addiu $a1, $sp, 0x1C
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x18($sp)
    lw $v1, 0x10($v0)
    sw $v1, 0x10($sp)
    lw $a0, 0x14($v0)
    lw $a2, 0xC($v0)
    lw $a3, 0x8($v0)
    lw $v0, 0x18($s2)
    jalr $v0
     li $a1, 0x1
    j 16f
     nop
14:
    lw $a1, 0x18($sp)
    lw $a0, 0x4($a1)
    jal osSendMesg
     addu $a2, $zero, $zero
15:
    li $v0, -0x1
16:
    bne $v0, $zero, 1b
     addiu $a1, $sp, 0x20
    lw $a0, 0xC($s2)
    jal osRecvMesg
     li $a2, 0x1
    lw $a1, 0x18($sp)
    lw $a0, 0x4($a1)
    jal osSendMesg
     addu $a2, $zero, $zero
    lw $a0, 0x10($s2)
    addu $a1, $zero, $zero
    jal osSendMesg
     addu $a2, $zero, $zero
    j 1b
     nop
    lw $ra, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48
.section .rodata.__osDevMgrMain_table, "a", @progbits
__osDevMgrMain_table:
    .word 14b
    .word 10b
    .word 11b
    .word 15b
    .word 15b
    .word 12b
    .word 13b

# @library 80080590 __osPiCreateAccessQueue
.section .text.__osPiCreateAccessQueue, "ax", @progbits
.globl __osPiCreateAccessQueue
__osPiCreateAccessQueue:
    addiu $sp, $sp, -0x18
    li $v0, 0x1
    sw $s0, 0x10($sp)
    lui $s0, %hi(D_800AB180)
    addiu $s0, $s0, %lo(D_800AB180)
    addu $a0, $s0, $zero
    lui $a1, %hi(D_800A8A70)
    addiu $a1, $a1, %lo(D_800A8A70)
    sw $ra, 0x14($sp)
    lui $at, %hi(D_8009D1C0)
    sw $v0, %lo(D_8009D1C0)($at)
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

# @library 800805E4 __osPiGetAccess
.section .text.__osPiGetAccess, "ax", @progbits
.globl __osPiGetAccess
__osPiGetAccess:
    lui $v0, %hi(D_8009D1C0)
    lw $v0, %lo(D_8009D1C0)($v0)
    addiu $sp, $sp, -0x20
    bne $v0, $zero, 1f
     sw $ra, 0x18($sp)
    li $v0, 0x1
    lui $at, %hi(D_8009D1C0)
    sw $v0, %lo(D_8009D1C0)($at)
    lui $a0, %hi(D_800AB180)
    addiu $a0, $a0, %lo(D_800AB180)
    lui $a1, %hi(D_800A8A70)
    addiu $a1, $a1, %lo(D_800A8A70)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $a0, %hi(D_800AB180)
    addiu $a0, $a0, %lo(D_800AB180)
    addu $a1, $zero, $zero
    jal osSendMesg
     addu $a2, $zero, $zero
1:
    lui $a0, %hi(D_800AB180)
    addiu $a0, $a0, %lo(D_800AB180)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 80080650 __osPiRelAccess
.section .text.__osPiRelAccess, "ax", @progbits
.globl __osPiRelAccess
__osPiRelAccess:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(D_800AB180)
    addiu $a0, $a0, %lo(D_800AB180)
    addu $a1, $zero, $zero
    jal osSendMesg
     addu $a2, $zero, $zero
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 80082050 osEPiRawStartDma
.section .text.osEPiRawStartDma, "ax", @progbits
.globl osEPiRawStartDma
osEPiRawStartDma:
    addiu $sp, $sp, -0x28
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    lui $v0, 0xA460                      # 0xA4600010
    ori $v0, $v0, 0x10
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    lw $v0, 0x0($v0)
    lw $s3, 0x38($sp)
    andi $v0, $v0, 0x3
    beq $v0, $zero, 2f
     addu $a0, $a3, $zero
    lui $v1, 0xA460                      # 0xA4600010
    ori $v1, $v1, 0x10
1:
    lw $v0, 0x0($v1)
    andi $v0, $v0, 0x3
    bne $v0, $zero, 1b
     nop
2:
    lbu $a2, 0x9($s0)
    sll $v0, $a2, 2
    lui $a1, %hi(D_8009BE40)
    addu $a1, $a1, $v0
    lw $a1, %lo(D_8009BE40)($a1)
    lbu $v0, 0x4($s0)
    lbu $v1, 0x4($a1)
    beq $v1, $v0, 12f
     nop
    bne $a2, $zero, 6f
     addu $v1, $a1, $zero
    lbu $v0, 0x5($v1)
    lbu $a1, 0x5($s0)
    beq $v0, $a1, 3f
     lui $v0, 0xA460                      # 0xA4600014
    ori $v0, $v0, 0x14
    sw $a1, 0x0($v0)
3:
    lbu $v0, 0x6($v1)
    lbu $a1, 0x6($s0)
    beq $v0, $a1, 4f
     lui $v0, 0xA460                      # 0xA460001C
    ori $v0, $v0, 0x1C
    sw $a1, 0x0($v0)
4:
    lbu $v0, 0x7($v1)
    lbu $a1, 0x7($s0)
    beq $v0, $a1, 5f
     lui $v0, 0xA460                      # 0xA4600020
    ori $v0, $v0, 0x20
    sw $a1, 0x0($v0)
5:
    lbu $v0, 0x8($v1)
    lbu $a1, 0x8($s0)
    beq $v0, $a1, 11f
     lui $v0, 0xA460                      # 0xA4600000
    j 10f
     ori $v0, $v0, 0x18
6:
    lbu $v0, 0x5($v1)
    lbu $a1, 0x5($s0)
    beq $v0, $a1, 7f
     lui $v0, 0xA460                      # 0xA4600024
    ori $v0, $v0, 0x24
    sw $a1, 0x0($v0)
7:
    lbu $v0, 0x6($v1)
    lbu $a1, 0x6($s0)
    beq $v0, $a1, 8f
     lui $v0, 0xA460                      # 0xA460002C
    ori $v0, $v0, 0x2C
    sw $a1, 0x0($v0)
8:
    lbu $v0, 0x7($v1)
    lbu $a1, 0x7($s0)
    beq $v0, $a1, 9f
     lui $v0, 0xA460                      # 0xA4600030
    ori $v0, $v0, 0x30
    sw $a1, 0x0($v0)
9:
    lbu $v0, 0x8($v1)
    lbu $a1, 0x8($s0)
    beq $v0, $a1, 11f
     lui $v0, 0xA460                      # 0xA4600028
    ori $v0, $v0, 0x28
10:
    sw $a1, 0x0($v0)
11:
    lbu $v0, 0x4($s0)
    sb $v0, 0x4($v1)
    lbu $v0, 0x5($s0)
    sb $v0, 0x5($v1)
    lbu $v0, 0x6($s0)
    sb $v0, 0x6($v1)
    lbu $v0, 0x7($s0)
    sb $v0, 0x7($v1)
    lbu $v0, 0x8($s0)
    sb $v0, 0x8($v1)
12:
    jal osVirtualToPhysical
     nop
    lui $a0, 0xA460                      # 0xA4600004
    ori $a0, $a0, 0x4
    lui $v1, %hi(PI_DRAM_ADDR_REG)
    sw $v0, %lo(PI_DRAM_ADDR_REG)($v1)
    lw $v0, 0xC($s0)
    lui $v1, 0x1FFF                      # 0x1FFFFFFF
    ori $v1, $v1, 0xFFFF
    or $v0, $v0, $s2
    and $v0, $v0, $v1
    sw $v0, 0x0($a0)
    beq $s1, $zero, 13f
     li $v0, 0x1
    beq $s1, $v0, 14f
     lui $v1, 0xA460                      # 0xA4600000
    j 16f
     li $v0, -0x1
13:
    lui $v1, 0xA460                      # 0xA460000C
    j 15f
     ori $v1, $v1, 0xC
14:
    ori $v1, $v1, 0x8
15:
    addiu $v0, $s3, -0x1
    sw $v0, 0x0($v1)
    addu $v0, $zero, $zero
16:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 80082240 __osEPiRawReadIo
.section .text.__osEPiRawReadIo, "ax", @progbits
.globl __osEPiRawReadIo
__osEPiRawReadIo:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    bne $s1, $zero, 1f
     sw $ra, 0x1C($sp)
    lui $a0, %hi(D_8009F160)
    addiu $a0, $a0, %lo(D_8009F160)
    lui $a1, %hi(D_8009F164)
    addiu $a1, $a1, %lo(D_8009F164)
    jal __assert
     li $a2, 0x2B
1:
    lui $v0, 0xA460                      # 0xA4600010
    ori $v0, $v0, 0x10
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x3
    beq $v0, $zero, 3f
     lui $v1, 0xA460                      # 0xA4600010
    ori $v1, $v1, 0x10
2:
    lw $v0, 0x0($v1)
    andi $v0, $v0, 0x3
    bne $v0, $zero, 2b
     nop
3:
    lbu $a1, 0x9($s0)
    sll $v0, $a1, 2
    lui $a0, %hi(D_8009BE40)
    addu $a0, $a0, $v0
    lw $a0, %lo(D_8009BE40)($a0)
    lbu $v0, 0x4($s0)
    lbu $v1, 0x4($a0)
    beq $v1, $v0, 13f
     nop
    bne $a1, $zero, 7f
     addu $v1, $a0, $zero
    lbu $v0, 0x5($v1)
    lbu $a0, 0x5($s0)
    beq $v0, $a0, 4f
     lui $v0, 0xA460                      # 0xA4600014
    ori $v0, $v0, 0x14
    sw $a0, 0x0($v0)
4:
    lbu $v0, 0x6($v1)
    lbu $a0, 0x6($s0)
    beq $v0, $a0, 5f
     lui $v0, 0xA460                      # 0xA460001C
    ori $v0, $v0, 0x1C
    sw $a0, 0x0($v0)
5:
    lbu $v0, 0x7($v1)
    lbu $a0, 0x7($s0)
    beq $v0, $a0, 6f
     lui $v0, 0xA460                      # 0xA4600020
    ori $v0, $v0, 0x20
    sw $a0, 0x0($v0)
6:
    lbu $v0, 0x8($v1)
    lbu $a0, 0x8($s0)
    beq $v0, $a0, 12f
     lui $v0, 0xA460                      # 0xA4600000
    j 11f
     ori $v0, $v0, 0x18
7:
    lbu $v0, 0x5($v1)
    lbu $a0, 0x5($s0)
    beq $v0, $a0, 8f
     lui $v0, 0xA460                      # 0xA4600024
    ori $v0, $v0, 0x24
    sw $a0, 0x0($v0)
8:
    lbu $v0, 0x6($v1)
    lbu $a0, 0x6($s0)
    beq $v0, $a0, 9f
     lui $v0, 0xA460                      # 0xA460002C
    ori $v0, $v0, 0x2C
    sw $a0, 0x0($v0)
9:
    lbu $v0, 0x7($v1)
    lbu $a0, 0x7($s0)
    beq $v0, $a0, 10f
     lui $v0, 0xA460                      # 0xA4600030
    ori $v0, $v0, 0x30
    sw $a0, 0x0($v0)
10:
    lbu $v0, 0x8($v1)
    lbu $a0, 0x8($s0)
    beq $v0, $a0, 12f
     lui $v0, 0xA460                      # 0xA4600028
    ori $v0, $v0, 0x28
11:
    sw $a0, 0x0($v0)
12:
    lbu $v0, 0x4($s0)
    sb $v0, 0x4($v1)
    lbu $v0, 0x5($s0)
    sb $v0, 0x5($v1)
    lbu $v0, 0x6($s0)
    sb $v0, 0x6($v1)
    lbu $v0, 0x7($s0)
    sb $v0, 0x7($v1)
    lbu $v0, 0x8($s0)
    sb $v0, 0x8($v1)
13:
    lw $v0, 0xC($s0)
    lui $v1, 0xA000                      # 0xA0000000
    or $v0, $v0, $s2
    or $v0, $v0, $v1
    lw $v0, 0x0($v0)
    sw $v0, 0x0($s1)
    addu $v0, $zero, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 800823F0 __osEPiRawWriteIo
.section .text.__osEPiRawWriteIo, "ax", @progbits
.globl __osEPiRawWriteIo
__osEPiRawWriteIo:
    lui $v0, 0xA460                      # 0xA4600010
    ori $v0, $v0, 0x10
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x3
    beq $v0, $zero, 2f
     lui $v1, 0xA460                      # 0xA4600010
    ori $v1, $v1, 0x10
1:
    lw $v0, 0x0($v1)
    andi $v0, $v0, 0x3
    bne $v0, $zero, 1b
     nop
2:
    lbu $t0, 0x9($a0)
    sll $v0, $t0, 2
    lui $a3, %hi(D_8009BE40)
    addu $a3, $a3, $v0
    lw $a3, %lo(D_8009BE40)($a3)
    lbu $v0, 0x4($a0)
    lbu $v1, 0x4($a3)
    beq $v1, $v0, 12f
     nop
    bne $t0, $zero, 6f
     addu $v1, $a3, $zero
    lbu $v0, 0x5($v1)
    lbu $a3, 0x5($a0)
    beq $v0, $a3, 3f
     lui $v0, 0xA460                      # 0xA4600014
    ori $v0, $v0, 0x14
    sw $a3, 0x0($v0)
3:
    lbu $v0, 0x6($v1)
    lbu $a3, 0x6($a0)
    beq $v0, $a3, 4f
     lui $v0, 0xA460                      # 0xA460001C
    ori $v0, $v0, 0x1C
    sw $a3, 0x0($v0)
4:
    lbu $v0, 0x7($v1)
    lbu $a3, 0x7($a0)
    beq $v0, $a3, 5f
     lui $v0, 0xA460                      # 0xA4600020
    ori $v0, $v0, 0x20
    sw $a3, 0x0($v0)
5:
    lbu $v0, 0x8($v1)
    lbu $a3, 0x8($a0)
    beq $v0, $a3, 11f
     nop
    lui $v0, 0xA460                      # 0xA4600000
    j 10f
     ori $v0, $v0, 0x18
6:
    lbu $v0, 0x5($v1)
    lbu $a3, 0x5($a0)
    beq $v0, $a3, 7f
     lui $v0, 0xA460                      # 0xA4600024
    ori $v0, $v0, 0x24
    sw $a3, 0x0($v0)
7:
    lbu $v0, 0x6($v1)
    lbu $a3, 0x6($a0)
    beq $v0, $a3, 8f
     lui $v0, 0xA460                      # 0xA460002C
    ori $v0, $v0, 0x2C
    sw $a3, 0x0($v0)
8:
    lbu $v0, 0x7($v1)
    lbu $a3, 0x7($a0)
    beq $v0, $a3, 9f
     lui $v0, 0xA460                      # 0xA4600030
    ori $v0, $v0, 0x30
    sw $a3, 0x0($v0)
9:
    lbu $v0, 0x8($v1)
    lbu $a3, 0x8($a0)
    beq $v0, $a3, 11f
     nop
    lui $v0, 0xA460                      # 0xA4600028
    ori $v0, $v0, 0x28
10:
    sw $a3, 0x0($v0)
11:
    lbu $v0, 0x4($a0)
    sb $v0, 0x4($v1)
    lbu $v0, 0x5($a0)
    sb $v0, 0x5($v1)
    lbu $v0, 0x6($a0)
    sb $v0, 0x6($v1)
    lbu $v0, 0x7($a0)
    sb $v0, 0x7($v1)
    lbu $v0, 0x8($a0)
    sb $v0, 0x8($v1)
12:
    lw $v0, 0xC($a0)
    lui $v1, 0xA000                      # 0xA0000000
    or $v0, $v0, $a1
    or $v0, $v0, $v1
    sw $a2, 0x0($v0)
    jr $ra
     addu $v0, $zero, $zero
