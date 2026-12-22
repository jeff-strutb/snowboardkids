# The audio interface.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 800A5730 osAiSetFrequency
.section .text.osAiSetFrequency, "ax", @progbits
.globl osAiSetFrequency
osAiSetFrequency:
    lui $t6, %hi(D_800DF2D8)
    lw $t6, %lo(D_800DF2D8)($t6)
    mtc1 $a0, $f8
    addiu $sp, $sp, -0x10
    mtc1 $t6, $f4
    cvt.s.w $f10, $f8
    bgez $a0, 1f
     cvt.s.w $f6, $f4
    lui $at, 0x4F80                      # 4.2949673e+09f
    mtc1 $at, $f16
    nop
    add.s $f10, $f10, $f16
1:
    div.s $f18, $f6, $f10
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f4
    li $a1, 0x1
    add.s $f12, $f18, $f4
    cfc1 $t7, $31
    ctc1 $a1, $31
    nop
    cvt.w.s $f8, $f12
    cfc1 $a1, $31
    nop
    andi $at, $a1, 0x4
    andi $a1, $a1, 0x78
    beq $a1, $zero, 3f
     lui $at, 0x4F00                      # 2.14748365e+09f
    mtc1 $at, $f8
    li $a1, 0x1
    sub.s $f8, $f12, $f8
    ctc1 $a1, $31
    nop
    cvt.w.s $f8, $f8
    cfc1 $a1, $31
    nop
    andi $at, $a1, 0x4
    andi $a1, $a1, 0x78
    bne $a1, $zero, 2f
     nop
    mfc1 $a1, $f8
    lui $at, 0x8000                      # 0x80000000
    b 4f
     or $a1, $a1, $at
2:
    b 4f
     li $a1, -0x1
3:
    mfc1 $a1, $f8
    nop
    bltz $a1, 2b
     nop
4:
    ctc1 $t7, $31
    sltiu $at, $a1, 0x84
    beq $at, $zero, 5f
     nop
    b 8f
     li $v0, -0x1
5:
    li $at, 0x42
    divu $zero, $a1, $at
    mflo $a2
    andi $t8, $a2, 0xFF
    move $a2, $t8
    slti $at, $a2, 0x11
    bne $at, $zero, 6f
     nop
    li $a2, 0x10
6:
    addiu $t9, $a1, -0x1
    lui $t0, %hi(AI_DACRATE_REG)
    sw $t9, %lo(AI_DACRATE_REG)($t0)
    addiu $t1, $a2, -0x1
    lui $t2, %hi(AI_BITRATE_REG)
    sw $t1, %lo(AI_BITRATE_REG)($t2)
    li $t3, 0x1
    lui $t4, %hi(AI_CONTROL_REG)
    sw $t3, %lo(AI_CONTROL_REG)($t4)
    lui $t5, %hi(D_800DF2D8)
    lw $t5, %lo(D_800DF2D8)($t5)
    div $zero, $t5, $a1
    mflo $v0
    bne $a1, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $a1, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $t5, $at, 8f
     nop
    break 6
8:
    jr $ra
     addiu $sp, $sp, 0x10

# @library 800A59D0 osAiSetNextBuffer
.section .text.osAiSetNextBuffer, "ax", @progbits
.globl osAiSetNextBuffer
osAiSetNextBuffer:
    addiu $sp, $sp, -0x20
    lui $t7, %hi(D_800E0070)
    lbu $t7, %lo(D_800E0070)($t7)
    sw $a0, 0x20($sp)
    lw $t6, 0x20($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x24($sp)
    beq $t7, $zero, 1f
     sw $t6, 0x1C($sp)
    addiu $t8, $t6, -0x2000
    sw $t8, 0x1C($sp)
1:
    lw $t9, 0x20($sp)
    lw $t0, 0x24($sp)
    li $at, 0x2000
    addu $t1, $t9, $t0
    andi $t2, $t1, 0x3FFF
    bne $t2, $at, 2f
     nop
    li $t3, 0x1
    lui $at, %hi(D_800E0070)
    b 3f
     sb $t3, %lo(D_800E0070)($at)
2:
    lui $at, %hi(D_800E0070)
    sb $zero, %lo(D_800E0070)($at)
3:
    jal __osAiDeviceBusy
     nop
    beq $v0, $zero, 4f
     nop
    b 5f
     li $v0, -0x1
4:
    jal osVirtualToPhysical
     lw $a0, 0x1C($sp)
    lui $t4, %hi(AI_DRAM_ADDR_REG)
    sw $v0, %lo(AI_DRAM_ADDR_REG)($t4)
    lw $t5, 0x24($sp)
    lui $t7, %hi(AI_LEN_REG)
    move $v0, $zero
    sw $t5, %lo(AI_LEN_REG)($t7)
5:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @library 800A5A80 osAiGetLength
.section .text.osAiGetLength, "ax", @progbits
.globl osAiGetLength
osAiGetLength:
    lui $t6, %hi(AI_LEN_REG)
    jr $ra
     lw $v0, %lo(AI_LEN_REG)($t6)

# @library 800ABF70 osAiGetStatus
.section .text.osAiGetStatus, "ax", @progbits
.globl osAiGetStatus
osAiGetStatus:
    lui $t6, %hi(SP_STATUS_REG)
    jr $ra
     lw $v0, %lo(SP_STATUS_REG)($t6)

# @library 800AC050 __osAiDeviceBusy
.section .text.__osAiDeviceBusy, "ax", @progbits
.globl __osAiDeviceBusy
__osAiDeviceBusy:
    lui $t6, %hi(AI_STATUS_REG)
    lw $a0, %lo(AI_STATUS_REG)($t6)
    lui $at, 0x8000                      # 0x80000000
    addiu $sp, $sp, -0x8
    and $t7, $a0, $at
    beq $t7, $zero, 1f
     nop
    b 2f
     li $v0, 0x1
1:
    move $v0, $zero
2:
    jr $ra
     addiu $sp, $sp, 0x8
