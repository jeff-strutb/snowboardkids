# The audio interface.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 8007AA50 osAiGetLength
.section .text.osAiGetLength, "ax", @progbits
.globl osAiGetLength
osAiGetLength:
    lui $v0, 0xA450                      # 0xA4500004
    ori $v0, $v0, 0x4
    jr $ra
     lw $v0, 0x0($v0)

# @library 8007AA60 osAiSetNextBuffer
.section .text.osAiSetNextBuffer, "ax", @progbits
.globl osAiSetNextBuffer
osAiSetNextBuffer:
    lui $v0, %hi(D_8009BDF0)
    lbu $v0, %lo(D_8009BDF0)($v0)
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    beq $v0, $zero, 1f
     sw $ra, 0x18($sp)
    addiu $s0, $s0, -0x2000
1:
    addu $v0, $a0, $s1
    andi $v0, $v0, 0x1FFF
    bne $v0, $zero, 2f
     li $v0, 0x1
    lui $at, %hi(D_8009BDF0)
    j 3f
     sb $v0, %lo(D_8009BDF0)($at)
2:
    lui $at, %hi(D_8009BDF0)
    sb $zero, %lo(D_8009BDF0)($at)
3:
    jal __osAiDeviceBusy
     nop
    bne $v0, $zero, 4f
     li $v0, -0x1
    jal osVirtualToPhysical
     addu $a0, $s0, $zero
    lui $a1, 0xA450                      # 0xA4500004
    ori $a1, $a1, 0x4
    addu $a0, $v0, $zero
    addu $v0, $zero, $zero
    lui $v1, %hi(AI_DRAM_ADDR_REG)
    sw $a0, %lo(AI_DRAM_ADDR_REG)($v1)
    sw $s1, 0x0($a1)
4:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007BAF0 osAiSetFrequency
.section .text.osAiSetFrequency, "ax", @progbits
.globl osAiSetFrequency
osAiSetFrequency:
    mtc1 $a0, $f2
    nop
    cvt.d.w $f2, $f2
    lui $at, %hi(D_8009D028)
    lwc1 $f4, %lo(D_8009D028)($at)
    cvt.s.w $f4, $f4
    bgezl $a0, 1f
     cvt.s.d $f0, $f2
    lui $at, %hi(D_8009EF00)
    ldc1 $f0, %lo(D_8009EF00)($at)       # 4294967296.0
    add.d $f2, $f2, $f0
    cvt.s.d $f0, $f2
1:
    div.s $f0, $f4, $f0
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f2
    nop
    add.s $f2, $f0, $f2
    lui $at, 0x4F00                      # 2.14748365e+09f
    mtc1 $at, $f0
    nop
    c.le.s $f0, $f2
    nop
    nop
    bc1tl 2f
     sub.s $f0, $f2, $f0
    trunc.w.s $f0, $f2
    mfc1 $a1, $f0
    nop
    j 3f
     sltiu $v0, $a1, 0x84
2:
    trunc.w.s $f2, $f0
    mfc1 $a1, $f2
    lui $v0, 0x8000                      # 0x80000000
    or $a1, $a1, $v0
    sltiu $v0, $a1, 0x84
3:
    bne $v0, $zero, 7f
     li $v0, -0x1
    lui $v0, 0x3E0F                      # 0x3E0F83E1
    ori $v0, $v0, 0x83E1
    multu $a1, $v0
    mfhi $a3
    srl $a2, $a3, 4
    andi $v0, $a2, 0xFF
    sltiu $v0, $v0, 0x11
    beql $v0, $zero, 4f
     li $a2, 0x10
4:
    lui $v1, 0xA450                      # 0xA4500010
    ori $v1, $v1, 0x10
    lui $a0, 0xA450                      # 0xA4500014
    ori $a0, $a0, 0x14
    addiu $v0, $a1, -0x1
    sw $v0, 0x0($v1)
    lui $v0, %hi(D_8009D028)
    lw $v0, %lo(D_8009D028)($v0)
    andi $v1, $a2, 0xFF
    addiu $v1, $v1, -0x1
    sw $v1, 0x0($a0)
    div $zero, $v0, $a1
    bne $a1, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $a1, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 6f
     nop
    break 6
6:
    mflo $v0
7:
    jr $ra
     nop

# @library 8007FBA0 __osAiDeviceBusy
.section .text.__osAiDeviceBusy, "ax", @progbits
.globl __osAiDeviceBusy
__osAiDeviceBusy:
    lui $v0, 0xA450                      # 0xA450000C
    ori $v0, $v0, 0xC
    lw $v0, 0x0($v0)
    jr $ra
     slti $v0, $v0, 0x0
