# Tasks for the signal processor.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 800A4A10 _VirtualToPhysicalTask
.section .text._VirtualToPhysicalTask, "ax", @progbits
.globl _VirtualToPhysicalTask
_VirtualToPhysicalTask:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(D_8015F0D0)
    addiu $a1, $a1, %lo(D_8015F0D0)
    jal bcopy
     li $a2, 0x40
    lui $a0, %hi(D_8015F0E0)
    lw $a0, %lo(D_8015F0E0)($a0)
    beq $a0, $zero, 1f
     nop
    jal osVirtualToPhysical
     nop
    lui $at, %hi(D_8015F0E0)
    sw $v0, %lo(D_8015F0E0)($at)
1:
    lui $a0, %hi(D_8015F0E8)
    lw $a0, %lo(D_8015F0E8)($a0)
    beq $a0, $zero, 2f
     nop
    jal osVirtualToPhysical
     nop
    lui $at, %hi(D_8015F0E8)
    sw $v0, %lo(D_8015F0E8)($at)
2:
    lui $a0, %hi(D_8015F0F0)
    lw $a0, %lo(D_8015F0F0)($a0)
    beq $a0, $zero, 3f
     nop
    jal osVirtualToPhysical
     nop
    lui $at, %hi(D_8015F0F0)
    sw $v0, %lo(D_8015F0F0)($at)
3:
    lui $a0, %hi(D_8015F0F8)
    lw $a0, %lo(D_8015F0F8)($a0)
    beq $a0, $zero, 4f
     nop
    jal osVirtualToPhysical
     nop
    lui $at, %hi(D_8015F0F8)
    sw $v0, %lo(D_8015F0F8)($at)
4:
    lui $a0, %hi(D_8015F0FC)
    lw $a0, %lo(D_8015F0FC)($a0)
    beq $a0, $zero, 5f
     nop
    jal osVirtualToPhysical
     nop
    lui $at, %hi(D_8015F0FC)
    sw $v0, %lo(D_8015F0FC)($at)
5:
    lui $a0, %hi(D_8015F100)
    lw $a0, %lo(D_8015F100)($a0)
    beq $a0, $zero, 6f
     nop
    jal osVirtualToPhysical
     nop
    lui $at, %hi(D_8015F100)
    sw $v0, %lo(D_8015F100)($at)
6:
    lui $a0, %hi(D_8015F108)
    lw $a0, %lo(D_8015F108)($a0)
    beql $a0, $zero, 7f
     lw $ra, 0x14($sp)
    jal osVirtualToPhysical
     nop
    lui $at, %hi(D_8015F108)
    sw $v0, %lo(D_8015F108)($at)
    lw $ra, 0x14($sp)
7:
    lui $v0, %hi(D_8015F0D0)
    addiu $v0, $v0, %lo(D_8015F0D0)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 800A4B1C osSpTaskLoad
.section .text.osSpTaskLoad, "ax", @progbits
.globl osSpTaskLoad
osSpTaskLoad:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x14($sp)
    move $s0, $a0
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    jal _VirtualToPhysicalTask
     sw $s1, 0x18($sp)
    lw $t6, 0x4($v0)
    move $s2, $v0
    move $a0, $s2
    andi $t7, $t6, 0x1
    beq $t7, $zero, 1f
     nop
    lw $t8, 0x38($v0)
    lw $t9, 0x3C($v0)
    li $at, -0x2
    sw $t8, 0x18($v0)
    sw $t9, 0x1C($v0)
    lw $t0, 0x4($s0)
    and $t1, $t0, $at
    sw $t1, 0x4($s0)
    lw $t2, 0x4($v0)
    andi $t3, $t2, 0x4
    beq $t3, $zero, 1f
     nop
    lw $t4, 0x38($s0)
    lui $at, 0xA000                      # 0xA0000000
    addiu $t5, $t4, 0xBFC
    or $t6, $t5, $at
    lw $t7, 0x0($t6)
    sw $t7, 0x10($v0)
1:
    jal osWritebackDCache
     li $a1, 0x40
    jal __osSpSetStatus
     li $a0, 0x2B00
    lui $s3, 0x400                       # 0x04001000
    ori $s3, $s3, 0x1000
    jal __osSpSetPc
     move $a0, $s3
    li $s1, -0x1
    bnel $v0, $s1, 3f
     lui $s0, 0x400                       # 0x04000000
2:
    jal __osSpSetPc
     move $a0, $s3
    beq $v0, $s1, 2b
     nop
    lui $s0, 0x400                       # 0x04000FC0
3:
    ori $s0, $s0, 0xFC0
    move $a1, $s0
    li $a0, 0x1
    move $a2, $s2
    jal __osSpRawStartDma
     li $a3, 0x40
    bne $v0, $s1, 5f
     li $a0, 0x1
4:
    move $a1, $s0
    move $a2, $s2
    jal __osSpRawStartDma
     li $a3, 0x40
    beql $v0, $s1, 4b
     li $a0, 0x1
5:
    jal __osSpDeviceBusy
     nop
    beql $v0, $zero, 7f
     li $a0, 0x1
6:
    jal __osSpDeviceBusy
     nop
    bne $v0, $zero, 6b
     nop
    li $a0, 0x1
7:
    move $a1, $s3
    lw $a2, 0x8($s2)
    jal __osSpRawStartDma
     lw $a3, 0xC($s2)
    bne $v0, $s1, 9f
     li $a0, 0x1
8:
    move $a1, $s3
    lw $a2, 0x8($s2)
    jal __osSpRawStartDma
     lw $a3, 0xC($s2)
    beql $v0, $s1, 8b
     li $a0, 0x1
9:
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 800A4C84 osSpTaskStartGo
.section .text.osSpTaskStartGo, "ax", @progbits
.globl osSpTaskStartGo
osSpTaskStartGo:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal __osSpDeviceBusy
     sw $a0, 0x18($sp)
    beq $v0, $zero, 2f
     nop
1:
    jal __osSpDeviceBusy
     nop
    bne $v0, $zero, 1b
     nop
2:
    jal __osSpSetStatus
     li $a0, 0x125
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800A4CD0 osSpTaskYield
.section .text.osSpTaskYield, "ax", @progbits
.globl osSpTaskYield
osSpTaskYield:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal __osSpSetStatus
     li $a0, 0x400
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800A4CF0 osSpTaskYielded
.section .text.osSpTaskYielded, "ax", @progbits
.globl osSpTaskYielded
osSpTaskYielded:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    jal osAiGetStatus
     sw $a0, 0x20($sp)
    sw $v0, 0x1C($sp)
    lw $t6, 0x1C($sp)
    andi $t7, $t6, 0x100
    beq $t7, $zero, 1f
     nop
    li $t8, 0x1
    b 2f
     sw $t8, 0x18($sp)
1:
    sw $zero, 0x18($sp)
2:
    lw $t9, 0x1C($sp)
    andi $t0, $t9, 0x80
    beq $t0, $zero, 3f
     nop
    lw $t1, 0x20($sp)
    lw $t3, 0x18($sp)
    li $at, -0x3
    lw $t2, 0x4($t1)
    or $t4, $t2, $t3
    sw $t4, 0x4($t1)
    lw $t5, 0x20($sp)
    lw $t6, 0x4($t5)
    and $t7, $t6, $at
    sw $t7, 0x4($t5)
3:
    lw $ra, 0x14($sp)
    lw $v0, 0x18($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @library 800ABE60 __osSpSetStatus
.section .text.__osSpSetStatus, "ax", @progbits
.globl __osSpSetStatus
__osSpSetStatus:
    lui $t6, %hi(SP_STATUS_REG)
    jr $ra
     sw $a0, %lo(SP_STATUS_REG)($t6)

# @library 800ABE70 __osSpSetPc
.section .text.__osSpSetPc, "ax", @progbits
.globl __osSpSetPc
__osSpSetPc:
    lui $t6, %hi(SP_STATUS_REG)
    lw $a1, %lo(SP_STATUS_REG)($t6)
    addiu $sp, $sp, -0x8
    andi $t7, $a1, 0x1
    bne $t7, $zero, 1f
     nop
    b 2f
     li $v0, -0x1
1:
    lui $t8, %hi(SP_PC_REG)
    sw $a0, %lo(SP_PC_REG)($t8)
    move $v0, $zero
2:
    jr $ra
     addiu $sp, $sp, 0x8

# @library 800ABEB0 __osSpRawStartDma
.section .text.__osSpRawStartDma, "ax", @progbits
.globl __osSpRawStartDma
__osSpRawStartDma:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    jal __osSpDeviceBusy
     sw $a3, 0x24($sp)
    beq $v0, $zero, 1f
     nop
    b 4f
     li $v0, -0x1
1:
    lw $t6, 0x1C($sp)
    lui $t7, %hi(SP_MEM_ADDR_REG)
    sw $t6, %lo(SP_MEM_ADDR_REG)($t7)
    jal osVirtualToPhysical
     lw $a0, 0x20($sp)
    lui $t8, %hi(SP_DRAM_ADDR_REG)
    sw $v0, %lo(SP_DRAM_ADDR_REG)($t8)
    lw $t9, 0x18($sp)
    bne $t9, $zero, 2f
     nop
    lw $t0, 0x24($sp)
    lui $t2, %hi(SP_WR_LEN_REG)
    addiu $t1, $t0, -0x1
    b 3f
     sw $t1, %lo(SP_WR_LEN_REG)($t2)
2:
    lw $t3, 0x24($sp)
    lui $t5, %hi(SP_RD_LEN_REG)
    addiu $t4, $t3, -0x1
    sw $t4, %lo(SP_RD_LEN_REG)($t5)
3:
    move $v0, $zero
4:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800ABF40 __osSpDeviceBusy
.section .text.__osSpDeviceBusy, "ax", @progbits
.globl __osSpDeviceBusy
__osSpDeviceBusy:
    lui $t6, %hi(SP_STATUS_REG)
    lw $a0, %lo(SP_STATUS_REG)($t6)
    addiu $sp, $sp, -0x8
    andi $t7, $a0, 0x1C
    beq $t7, $zero, 1f
     nop
    b 2f
     li $v0, 0x1
1:
    move $v0, $zero
2:
    jr $ra
     addiu $sp, $sp, 0x8
