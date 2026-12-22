# The memory chip on the cartridge that keeps what is saved.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 8007B2A0 osEepromLongWrite
.section .text.osEepromLongWrite, "ax", @progbits
.globl osEepromLongWrite
osEepromLongWrite:
    addiu $sp, $sp, -0x40
    sw $s5, 0x34($sp)
    addu $s5, $a0, $zero
    sw $s3, 0x2C($sp)
    addu $s3, $a2, $zero
    sw $s1, 0x24($sp)
    addu $s1, $a3, $zero
    sw $s2, 0x28($sp)
    addu $s2, $a1, $zero
    sw $s0, 0x20($sp)
    addu $s0, $zero, $zero
    sw $ra, 0x3C($sp)
    sw $s6, 0x38($sp)
    blez $s1, 2f
     sw $s4, 0x30($sp)
    lui $s4, %hi(D_800AFED8)
    addiu $s4, $s4, %lo(D_800AFED8)
    lui $s6, %hi(D_800AB254)
    addiu $s6, $s6, %lo(D_800AB254)
    addu $a0, $s5, $zero
1:
    andi $a1, $s2, 0xFF
    jal osEepromWrite
     addu $a2, $s3, $zero
    addu $s0, $v0, $zero
    bne $s0, $zero, 3f
     addiu $s1, $s1, -0x8
    addiu $s2, $s2, 0x1
    addiu $s3, $s3, 0x8
    addu $t0, $zero, $zero
    addu $t1, $zero, $zero
    lui $a0, %hi(D_800AFCB0)
    addiu $a0, $a0, %lo(D_800AFCB0)
    li $a2, 0x0
    lui $a3, 0x8                         # 0x00089544
    ori $a3, $a3, 0x9544
    sw $t0, 0x10($sp)
    sw $t1, 0x14($sp)
    sw $s4, 0x18($sp)
    jal osSetTimer
     sw $s6, 0x1C($sp)
    addu $a0, $s4, $zero
    addu $a1, $zero, $zero
    jal osRecvMesg
     li $a2, 0x1
    bgtz $s1, 1b
     addu $a0, $s5, $zero
2:
    addu $v0, $s0, $zero
3:
    lw $ra, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @library 8007B390 osEepromLongRead
.section .text.osEepromLongRead, "ax", @progbits
.globl osEepromLongRead
osEepromLongRead:
    addiu $sp, $sp, -0x28
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a3, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    addu $v0, $zero, $zero
    blez $s0, 2f
     sw $ra, 0x20($sp)
1:
    addu $a0, $s3, $zero
    andi $a1, $s1, 0xFF
    jal osEepromRead
     addu $a2, $s2, $zero
    bne $v0, $zero, 2f
     addiu $s0, $s0, -0x8
    addiu $s1, $s1, 0x1
    bgtz $s0, 1b
     addiu $s2, $s2, 0x8
2:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 8007BE40 osEepromProbe
.section .text.osEepromProbe, "ax", @progbits
.globl osEepromProbe
osEepromProbe:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal __osSiGetAccess
     addu $s0, $a0, $zero
    addu $a0, $s0, $zero
    jal __osEepStatus
     addiu $a1, $sp, 0x10
    lhu $v1, 0x10($sp)
    bne $v0, $zero, 2f
     andi $v1, $v1, 0xC000
    andi $v1, $v1, 0xFFFF
    ori $v0, $zero, 0x8000
    beq $v1, $v0, 1f
     ori $v0, $zero, 0xC000
    beq $v1, $v0, 3f
     li $s0, 0x2
    j 3f
     addu $s0, $zero, $zero
1:
    j 3f
     li $s0, 0x1
2:
    addu $s0, $zero, $zero
3:
    jal __osSiRelAccess
     nop
    addu $v0, $s0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007BEC0 osEepromRead
.section .text.osEepromRead, "ax", @progbits
.globl osEepromRead
osEepromRead:
    addiu $sp, $sp, -0x40
    sw $s1, 0x2C($sp)
    addu $s1, $a0, $zero
    sw $s3, 0x34($sp)
    addu $s3, $a2, $zero
    sw $s4, 0x38($sp)
    addu $s4, $a1, $zero
    sw $ra, 0x3C($sp)
    sw $s2, 0x30($sp)
    jal __osSiGetAccess
     sw $s0, 0x28($sp)
    addu $a0, $s1, $zero
    jal __osEepStatus
     addiu $a1, $sp, 0x10
    lhu $v1, 0x10($sp)
    lui $s2, %hi(D_800AB140)
    addiu $s2, $s2, %lo(D_800AB140)
    addu $s0, $v0, $zero
    bne $s0, $zero, 7f
     andi $v1, $v1, 0xC000
    andi $v1, $v1, 0xFFFF
    ori $v0, $zero, 0x8000
    bne $v1, $v0, 1f
     ori $v0, $zero, 0xC000
    andi $v0, $s4, 0xFF
    sltiu $v0, $v0, 0x40
    beql $v0, $zero, 2f
     li $s0, -0x1
    j 2f
     nop
1:
    bnel $v1, $v0, 2f
     li $s0, 0x8
2:
    beq $s0, $zero, 4f
     nop
    j 7f
     nop
3:
    jal __osEepStatus
     addiu $a1, $sp, 0x10
4:
    lbu $v0, 0x12($sp)
    andi $v0, $v0, 0x80
    bne $v0, $zero, 3b
     addu $a0, $s1, $zero
    jal __osPackEepReadData
     andi $a0, $s4, 0xFF
    li $a0, 0x1
    lui $s0, %hi(D_800AB140)
    addiu $s0, $s0, %lo(D_800AB140)
    jal __osSiRawStartDma
     addu $a1, $s0, $zero
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    jal osRecvMesg
     li $a2, 0x1
    addu $a0, $zero, $zero
    jal __osSiRawStartDma
     addu $a1, $s0, $zero
    li $v0, 0x4
    lui $at, %hi(D_800AB252)
    sb $v0, %lo(D_800AB252)($at)
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    jal osRecvMesg
     li $a2, 0x1
    li $v0, 0x3
5:
    addiu $v0, $v0, -0x1
    bgez $v0, 5b
     addiu $s2, $s2, 0x1
    lwl $v0, 0x0($s2)
    lwr $v0, 0x3($s2)
    lwl $v1, 0x4($s2)
    lwr $v1, 0x7($s2)
    lwl $a0, 0x8($s2)
    lwr $a0, 0xB($s2)
    swl $v0, 0x18($sp)
    swr $v0, 0x1B($sp)
    swl $v1, 0x1C($sp)
    swr $v1, 0x1F($sp)
    swl $a0, 0x20($sp)
    swr $a0, 0x23($sp)
    lbu $v0, 0x19($sp)
    andi $v0, $v0, 0xC0
    srl $s0, $v0, 4
    bne $s0, $zero, 7f
     addiu $v1, $sp, 0x1C
    addiu $a0, $sp, 0x24
6:
    lbu $v0, 0x0($v1)
    addiu $v1, $v1, 0x1
    sb $v0, 0x0($s3)
    slt $v0, $v1, $a0
    bne $v0, $zero, 6b
     addiu $s3, $s3, 0x1
7:
    jal __osSiRelAccess
     nop
    addu $v0, $s0, $zero
    lw $ra, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @library 8007C058 __osPackEepReadData
.section .text.__osPackEepReadData, "ax", @progbits
.globl __osPackEepReadData
__osPackEepReadData:
    addiu $sp, $sp, -0x10
    lui $a2, %hi(D_800AB140)
    addiu $a2, $a2, %lo(D_800AB140)
    li $v1, 0x3
    li $v0, 0x1
    lui $at, %hi(D_800AB17C)
    sw $v0, %lo(D_800AB17C)($at)
    li $v0, 0x2
    sb $v0, 0x0($sp)
    li $v0, 0x8
    sb $v0, 0x1($sp)
    li $v0, 0x4
    sb $v0, 0x2($sp)
    sb $a0, 0x3($sp)
1:
    sb $zero, 0x0($a2)
    addiu $v1, $v1, -0x1
    bgez $v1, 1b
     addiu $a2, $a2, 0x1
    lwl $v0, 0x0($sp)
    lwr $v0, 0x3($sp)
    lwl $v1, 0x4($sp)
    lwr $v1, 0x7($sp)
    lwl $a0, 0x8($sp)
    lwr $a0, 0xB($sp)
    swl $v0, 0x0($a2)
    swr $v0, 0x3($a2)
    swl $v1, 0x4($a2)
    swr $v1, 0x7($a2)
    swl $a0, 0x8($a2)
    swr $a0, 0xB($a2)
    li $v0, 0xFE
    sb $v0, 0xC($a2)
    jr $ra
     addiu $sp, $sp, 0x10

# @library 8007C0E0 osEepromWrite
.section .text.osEepromWrite, "ax", @progbits
.globl osEepromWrite
osEepromWrite:
    addiu $sp, $sp, -0x40
    sw $s1, 0x2C($sp)
    addu $s1, $a0, $zero
    sw $s4, 0x38($sp)
    addu $s4, $a2, $zero
    sw $s3, 0x34($sp)
    addu $s3, $a1, $zero
    sw $ra, 0x3C($sp)
    sw $s2, 0x30($sp)
    jal __osSiGetAccess
     sw $s0, 0x28($sp)
    addu $a0, $s1, $zero
    jal __osEepStatus
     addiu $a1, $sp, 0x20
    lhu $v1, 0x20($sp)
    lui $s2, %hi(D_800AB140)
    addiu $s2, $s2, %lo(D_800AB140)
    addu $s0, $v0, $zero
    bne $s0, $zero, 5f
     andi $v1, $v1, 0xC000
    andi $v1, $v1, 0xFFFF
    ori $v0, $zero, 0x8000
    bne $v1, $v0, 1f
     ori $v0, $zero, 0xC000
    andi $v0, $s3, 0xFF
    sltiu $v0, $v0, 0x40
    beql $v0, $zero, 2f
     li $s0, -0x1
    j 2f
     nop
1:
    bnel $v1, $v0, 2f
     li $s0, 0x8
2:
    beq $s0, $zero, 4f
     nop
    j 5f
     nop
3:
    jal __osEepStatus
     addiu $a1, $sp, 0x20
4:
    lbu $v0, 0x22($sp)
    andi $v0, $v0, 0x80
    bne $v0, $zero, 3b
     addu $a0, $s1, $zero
    andi $a0, $s3, 0xFF
    jal __osPackEepWriteData
     addu $a1, $s4, $zero
    li $a0, 0x1
    lui $s0, %hi(D_800AB140)
    addiu $s0, $s0, %lo(D_800AB140)
    jal __osSiRawStartDma
     addu $a1, $s0, $zero
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    jal osRecvMesg
     li $a2, 0x1
    addu $a0, $zero, $zero
    jal __osSiRawStartDma
     addu $a1, $s0, $zero
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    li $v0, 0x5
    lui $at, %hi(D_800AB252)
    sb $v0, %lo(D_800AB252)($at)
    jal osRecvMesg
     li $a2, 0x1
    lwl $v0, 0x4($s2)
    lwr $v0, 0x7($s2)
    lwl $v1, 0x8($s2)
    lwr $v1, 0xB($s2)
    lwl $a0, 0xC($s2)
    lwr $a0, 0xF($s2)
    swl $v0, 0x10($sp)
    swr $v0, 0x13($sp)
    swl $v1, 0x14($sp)
    swr $v1, 0x17($sp)
    swl $a0, 0x18($sp)
    swr $a0, 0x1B($sp)
    lbu $v0, 0x11($sp)
    andi $v0, $v0, 0xC0
    srl $s0, $v0, 4
5:
    jal __osSiRelAccess
     nop
    addu $v0, $s0, $zero
    lw $ra, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @library 8007C248 __osPackEepWriteData
.section .text.__osPackEepWriteData, "ax", @progbits
.globl __osPackEepWriteData
__osPackEepWriteData:
    addiu $sp, $sp, -0x10
    lui $a2, %hi(D_800AB140)
    addiu $a2, $a2, %lo(D_800AB140)
    addiu $v1, $sp, 0x4
    addiu $a3, $sp, 0xC
    li $v0, 0x1
    lui $at, %hi(D_800AB17C)
    sw $v0, %lo(D_800AB17C)($at)
    li $v0, 0xA
    sb $v0, 0x0($sp)
    li $v0, 0x1
    sb $v0, 0x1($sp)
    li $v0, 0x5
    sb $v0, 0x2($sp)
    sb $a0, 0x3($sp)
1:
    lbu $v0, 0x0($a1)
    sb $v0, 0x0($v1)
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $a3
    bne $v0, $zero, 1b
     addiu $a1, $a1, 0x1
    li $v0, 0x3
2:
    sb $zero, 0x0($a2)
    addiu $v0, $v0, -0x1
    bgez $v0, 2b
     addiu $a2, $a2, 0x1
    lwl $v0, 0x0($sp)
    lwr $v0, 0x3($sp)
    lwl $v1, 0x4($sp)
    lwr $v1, 0x7($sp)
    lwl $a0, 0x8($sp)
    lwr $a0, 0xB($sp)
    swl $v0, 0x0($a2)
    swr $v0, 0x3($a2)
    swl $v1, 0x4($a2)
    swr $v1, 0x7($a2)
    swl $a0, 0x8($a2)
    swr $a0, 0xB($a2)
    li $v0, 0xFE
    sb $v0, 0xC($a2)
    jr $ra
     addiu $sp, $sp, 0x10

# @library 8007C2F0 __osEepStatus
.section .text.__osEepStatus, "ax", @progbits
.globl __osEepStatus
__osEepStatus:
    addiu $sp, $sp, -0x30
    sw $s3, 0x24($sp)
    addu $s3, $a0, $zero
    sw $s2, 0x20($sp)
    addu $s2, $a1, $zero
    li $v0, 0xF
    lui $v1, %hi(D_800AB17C)
    addiu $v1, $v1, %lo(D_800AB17C)
    sw $ra, 0x28($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
1:
    sw $zero, 0x0($v1)
    addiu $v0, $v0, -0x1
    bgez $v0, 1b
     addiu $v1, $v1, -0x4
    lui $v1, %hi(D_800AB17C)
    addiu $v1, $v1, %lo(D_800AB17C)
    li $v0, 0x1
    sw $v0, 0x0($v1)
    addiu $a2, $v1, -0x3C
    li $v0, 0x3
2:
    sb $zero, 0x0($a2)
    addiu $v0, $v0, -0x1
    bgez $v0, 2b
     addiu $a2, $a2, 0x1
    li $v1, 0xFF
    li $v0, 0x1
    sb $v0, 0x11($sp)
    li $v0, 0x3
    sb $v1, 0x10($sp)
    sb $v0, 0x12($sp)
    sb $zero, 0x13($sp)
    sb $v1, 0x14($sp)
    sb $v1, 0x15($sp)
    sb $v1, 0x16($sp)
    sb $v1, 0x17($sp)
    lwl $v0, 0x10($sp)
    lwr $v0, 0x13($sp)
    lwl $v1, 0x14($sp)
    lwr $v1, 0x17($sp)
    swl $v0, 0x0($a2)
    swr $v0, 0x3($a2)
    swl $v1, 0x4($a2)
    swr $v1, 0x7($a2)
    li $a0, 0x1
    lui $s1, %hi(D_800AB140)
    addiu $s1, $s1, %lo(D_800AB140)
    addu $a1, $s1, $zero
    li $s0, 0xFE
    jal __osSiRawStartDma
     sb $s0, 0x8($a2)
    addu $a0, $s3, $zero
    addu $a1, $zero, $zero
    jal osRecvMesg
     li $a2, 0x1
    addu $a0, $zero, $zero
    lui $at, %hi(D_800AB252)
    sb $s0, %lo(D_800AB252)($at)
    jal __osSiRawStartDma
     addu $a1, $s1, $zero
    addu $a0, $s3, $zero
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal osRecvMesg
     addu $s0, $v0, $zero
    bne $s0, $zero, 4f
     addu $v0, $s0, $zero
    addu $a2, $s1, $zero
    li $v0, 0x3
3:
    sb $zero, 0x0($a2)
    addiu $v0, $v0, -0x1
    bgez $v0, 3b
     addiu $a2, $a2, 0x1
    lwl $v0, 0x0($a2)
    lwr $v0, 0x3($a2)
    lwl $v1, 0x4($a2)
    lwr $v1, 0x7($a2)
    swl $v0, 0x10($sp)
    swr $v0, 0x13($sp)
    swl $v1, 0x14($sp)
    swr $v1, 0x17($sp)
    lbu $v0, 0x12($sp)
    andi $v0, $v0, 0xC0
    srl $v0, $v0, 4
    sb $v0, 0x3($s2)
    lbu $v0, 0x15($sp)
    lbu $v1, 0x14($sp)
    lbu $a0, 0x3($s2)
    sll $v0, $v0, 8
    or $v1, $v1, $v0
    sh $v1, 0x0($s2)
    lbu $v1, 0x16($sp)
    sltu $v0, $zero, $a0
    subu $v0, $zero, $v0
    and $v0, $a0, $v0
    sb $v1, 0x2($s2)
4:
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30
