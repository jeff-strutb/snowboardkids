# Tasks for the signal processor.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 8007AB00 osSpTaskLoad
.section .text.osSpTaskLoad, "ax", @progbits
.globl osSpTaskLoad
osSpTaskLoad:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    lui $s1, %hi(D_800A6530)
    addiu $s1, $s1, %lo(D_800A6530)
    addu $a1, $s1, $zero
    sw $ra, 0x18($sp)
    jal bcopy
     li $a2, 0x40
    lui $a0, %hi(D_800A6540)
    lw $a0, %lo(D_800A6540)($a0)
    beq $a0, $zero, 1f
     nop
    jal osVirtualToPhysical
     nop
    lui $at, %hi(D_800A6540)
    sw $v0, %lo(D_800A6540)($at)
1:
    lui $a0, %hi(D_800A6548)
    lw $a0, %lo(D_800A6548)($a0)
    beq $a0, $zero, 2f
     nop
    jal osVirtualToPhysical
     nop
    lui $at, %hi(D_800A6548)
    sw $v0, %lo(D_800A6548)($at)
2:
    lui $a0, %hi(D_800A6550)
    lw $a0, %lo(D_800A6550)($a0)
    beq $a0, $zero, 3f
     nop
    jal osVirtualToPhysical
     nop
    lui $at, %hi(D_800A6550)
    sw $v0, %lo(D_800A6550)($at)
3:
    lui $a0, %hi(D_800A6558)
    lw $a0, %lo(D_800A6558)($a0)
    beq $a0, $zero, 4f
     nop
    jal osVirtualToPhysical
     nop
    lui $at, %hi(D_800A6558)
    sw $v0, %lo(D_800A6558)($at)
4:
    lui $a0, %hi(D_800A655C)
    lw $a0, %lo(D_800A655C)($a0)
    beq $a0, $zero, 5f
     nop
    jal osVirtualToPhysical
     nop
    lui $at, %hi(D_800A655C)
    sw $v0, %lo(D_800A655C)($at)
5:
    lui $a0, %hi(D_800A6560)
    lw $a0, %lo(D_800A6560)($a0)
    beq $a0, $zero, 6f
     nop
    jal osVirtualToPhysical
     nop
    lui $at, %hi(D_800A6560)
    sw $v0, %lo(D_800A6560)($at)
6:
    lui $a0, %hi(D_800A6568)
    lw $a0, %lo(D_800A6568)($a0)
    beq $a0, $zero, 7f
     nop
    jal osVirtualToPhysical
     nop
    lui $at, %hi(D_800A6568)
    sw $v0, %lo(D_800A6568)($at)
7:
    lui $v0, %hi(D_800A6534)
    lw $v0, %lo(D_800A6534)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 8f
     addu $a0, $s1, $zero
    lui $v0, %hi(D_800A6568)
    lw $v0, %lo(D_800A6568)($v0)
    lui $v1, %hi(D_800A656C)
    lw $v1, %lo(D_800A656C)($v1)
    lui $at, %hi(D_800A6548)
    sw $v0, %lo(D_800A6548)($at)
    lui $at, %hi(D_800A654C)
    sw $v1, %lo(D_800A654C)($at)
    lw $v0, 0x4($s0)
    li $v1, -0x2
    and $v0, $v0, $v1
    sw $v0, 0x4($s0)
    lui $v0, %hi(D_800A6534)
    lw $v0, %lo(D_800A6534)($v0)
    andi $v0, $v0, 0x4
    beq $v0, $zero, 8f
     lui $v1, 0xA000                      # 0xA0000000
    lw $v0, 0x38($s0)
    addiu $v0, $v0, 0xBFC
    or $v0, $v0, $v1
    lw $v0, 0x0($v0)
    lui $at, %hi(D_800A6540)
    sw $v0, %lo(D_800A6540)($at)
    addu $a0, $s1, $zero
8:
    jal osWritebackDCache
     li $a1, 0x40
    jal __osSpSetStatus
     li $a0, 0x2B00
    li $s0, -0x1
    lui $a0, 0x400                       # 0x04001000
9:
    jal __osSpSetPc
     ori $a0, $a0, 0x1000
    beq $v0, $s0, 9b
     lui $a0, 0x400                       # 0x04000000
    li $s0, -0x1
    li $a0, 0x1
10:
    lui $a1, 0x400                       # 0x04000FC0
    ori $a1, $a1, 0xFC0
    addu $a2, $s1, $zero
    jal __osSpRawStartDma
     li $a3, 0x40
    beq $v0, $s0, 10b
     li $a0, 0x1
11:
    jal __osSpDeviceBusy
     nop
    bne $v0, $zero, 11b
     li $a0, 0x1
    li $s0, -0x1
12:
    lw $a2, 0x8($s1)
    lw $a3, 0xC($s1)
    lui $a1, 0x400                       # 0x04001000
    jal __osSpRawStartDma
     ori $a1, $a1, 0x1000
    beq $v0, $s0, 12b
     li $a0, 0x1
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007AD0C osSpTaskStartGo
.section .text.osSpTaskStartGo, "ax", @progbits
.globl osSpTaskStartGo
osSpTaskStartGo:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
1:
    jal __osSpDeviceBusy
     nop
    bne $v0, $zero, 1b
     nop
    jal __osSpSetStatus
     li $a0, 0x125
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007AD40 osSpTaskYield
.section .text.osSpTaskYield, "ax", @progbits
.globl osSpTaskYield
osSpTaskYield:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal __osSpSetStatus
     li $a0, 0x400
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007AD60 osSpTaskYielded
.section .text.osSpTaskYielded, "ax", @progbits
.globl osSpTaskYielded
osSpTaskYielded:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal __osSpGetStatus
     addu $s0, $a0, $zero
    srl $a0, $v0, 8
    andi $v0, $v0, 0x80
    beq $v0, $zero, 1f
     andi $a0, $a0, 0x1
    lw $v0, 0x4($s0)
    li $v1, -0x3
    or $v0, $v0, $a0
    and $v0, $v0, $v1
    sw $v0, 0x4($s0)
1:
    addu $v0, $a0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007FBC0 __osSpDeviceBusy
.section .text.__osSpDeviceBusy, "ax", @progbits
.globl __osSpDeviceBusy
__osSpDeviceBusy:
    lui $v0, 0xA404                      # 0xA4040010
    ori $v0, $v0, 0x10
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x1C
    jr $ra
     sltu $v0, $zero, $v0

# @library 8007FBE0 __osSpGetStatus
.section .text.__osSpGetStatus, "ax", @progbits
.globl __osSpGetStatus
__osSpGetStatus:
    lui $v0, 0xA404                      # 0xA4040010
    ori $v0, $v0, 0x10
    jr $ra
     lw $v0, 0x0($v0)

# @library 8007FBF0 __osSpSetStatus
.section .text.__osSpSetStatus, "ax", @progbits
.globl __osSpSetStatus
__osSpSetStatus:
    lui $v0, 0xA404                      # 0xA4040010
    ori $v0, $v0, 0x10
    jr $ra
     sw $a0, 0x0($v0)

# @library 8007FC00 __osSpSetPc
.section .text.__osSpSetPc, "ax", @progbits
.globl __osSpSetPc
__osSpSetPc:
    lui $v0, 0xA404                      # 0xA4040010
    ori $v0, $v0, 0x10
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1f
     lui $v0, %hi(SP_PC_REG)
    sw $a0, %lo(SP_PC_REG)($v0)
    j 2f
     addu $v0, $zero, $zero
1:
    li $v0, -0x1
2:
    jr $ra
     nop

# @library 8007FC30 __osSpRawStartDma
.section .text.__osSpRawStartDma, "ax", @progbits
.globl __osSpRawStartDma
__osSpRawStartDma:
    addiu $sp, $sp, -0x28
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a3, $zero
    andi $v0, $s2, 0x7
    beq $v0, $zero, 1f
     sw $ra, 0x20($sp)
    lui $a0, %hi(D_8009EF80)
    addiu $a0, $a0, %lo(D_8009EF80)
    lui $a1, %hi(D_8009EF84)
    addiu $a1, $a1, %lo(D_8009EF84)
    jal __assert
     li $a2, 0x3A
1:
    andi $v0, $s1, 0x7
    beq $v0, $zero, 2f
     andi $v0, $s0, 0x7
    lui $a0, %hi(D_8009EF80)
    addiu $a0, $a0, %lo(D_8009EF80)
    lui $a1, %hi(D_8009EF84)
    addiu $a1, $a1, %lo(D_8009EF84)
    jal __assert
     li $a2, 0x3B
    andi $v0, $s0, 0x7
2:
    beq $v0, $zero, 3f
     nop
    lui $a0, %hi(D_8009EF80)
    addiu $a0, $a0, %lo(D_8009EF80)
    lui $a1, %hi(D_8009EF84)
    addiu $a1, $a1, %lo(D_8009EF84)
    jal __assert
     li $a2, 0x3C
3:
    jal __osSpDeviceBusy
     nop
    bne $v0, $zero, 6f
     li $v0, -0x1
    addu $a0, $s1, $zero
    lui $v0, %hi(SP_MEM_ADDR_REG)
    jal osVirtualToPhysical
     sw $s2, %lo(SP_MEM_ADDR_REG)($v0)
    lui $v1, 0xA404                      # 0xA4040004
    ori $v1, $v1, 0x4
    sw $v0, 0x0($v1)
    bne $s3, $zero, 4f
     lui $v1, 0xA404                      # 0xA404000C
    j 5f
     ori $v1, $v1, 0xC
4:
    ori $v1, $v1, 0x8
5:
    addiu $v0, $s0, -0x1
    sw $v0, 0x0($v1)
    addu $v0, $zero, $zero
6:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28
