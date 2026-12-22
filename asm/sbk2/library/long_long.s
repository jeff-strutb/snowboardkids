# 64 bit arithmetic and the C library's divisions.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 80084060 div
.section .text.div, "ax", @progbits
.globl div
div:
    div $zero, $a1, $a2
    bne $a2, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $a2, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 2f
     nop
    break 6
2:
    mflo $v1
    nop
    nop
    mult $a2, $v1
    mflo $v0
    addiu $sp, $sp, -0x8
    addu $a3, $a0, $zero
    sw $v1, 0x0($sp)
    subu $a1, $a1, $v0
    bgez $v1, 3f
     sw $a1, 0x4($sp)
    blez $a1, 3f
     addiu $v0, $v1, 0x1
    sw $v0, 0x0($sp)
    subu $v0, $a1, $a2
    sw $v0, 0x4($sp)
3:
    lw $v0, 0x0($sp)
    lw $v1, 0x4($sp)
    sw $v0, 0x0($a3)
    sw $v1, 0x4($a3)
    addu $v0, $a3, $zero
    jr $ra
     addiu $sp, $sp, 0x8

# @library 800840E4 lldiv
.section .text.lldiv, "ax", @progbits
.globl lldiv
lldiv:
    addiu $sp, $sp, -0x38
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    lw $s2, 0x48($sp)
    lw $s3, 0x4C($sp)
    sw $s4, 0x30($sp)
    addu $s4, $a0, $zero
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    addu $s0, $a2, $zero
    addu $s1, $a3, $zero
    addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    sw $ra, 0x34($sp)
    addu $a2, $s2, $zero
    jal __divdi3
     addu $a3, $s3, $zero
    addu $a2, $v0, $zero
    addu $a3, $v1, $zero
    multu $s3, $a3
    mfhi $v0
    mflo $v1
    nop
    nop
    mult $s3, $a2
    mflo $a0
    nop
    nop
    mult $a3, $s2
    mflo $a1
    sw $a2, 0x10($sp)
    sw $a3, 0x14($sp)
    addu $v0, $v0, $a0
    lw $a0, 0x10($sp)
    addu $v0, $v0, $a1
    sltu $a1, $s1, $v1
    subu $t1, $s1, $v1
    subu $t0, $s0, $v0
    subu $t0, $t0, $a1
    sw $t0, 0x18($sp)
    bgez $a0, 2f
     sw $t1, 0x1C($sp)
    lw $v0, 0x18($sp)
    bgtzl $v0, 1f
     addiu $v1, $a3, 0x1
    bne $v0, $zero, 2f
     nop
    lw $v0, 0x1C($sp)
    beq $v0, $zero, 2f
     addiu $v1, $a3, 0x1
1:
    sltiu $a0, $v1, 0x1
    addu $v0, $a2, $a0
    sw $v0, 0x10($sp)
    sw $v1, 0x14($sp)
    sltu $a0, $t1, $s3
    subu $v1, $t1, $s3
    subu $v0, $t0, $s2
    subu $v0, $v0, $a0
    sw $v0, 0x18($sp)
    sw $v1, 0x1C($sp)
2:
    lw $v0, 0x10($sp)
    lw $v1, 0x14($sp)
    lw $a0, 0x18($sp)
    lw $a1, 0x1C($sp)
    sw $v0, 0x0($s4)
    sw $v1, 0x4($s4)
    sw $a0, 0x8($s4)
    sw $a1, 0xC($s4)
    addu $v0, $s4, $zero
    lw $ra, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @library 80084224 __muldi3
.section .text.__muldi3, "ax", @progbits
.globl __muldi3
__muldi3:
    multu $a1, $a2
    mflo $t0
    nop
    nop
    multu $a0, $a3
    mflo $v1
    addu $t0, $t0, $v1
    nop
    multu $a0, $a2
    mflo $v1
    mfhi $v0
    jr $ra
     addu $v0, $v0, $t0

# @library 80084420 __divdi3
.section .text.__divdi3, "ax", @progbits
.globl __divdi3
__divdi3:
    lui $t0, 0x8000                      # 0x80000000
    addu $v1, $a0, $zero
    xor $v1, $v1, $a2
    and $t9, $t0, $a0
    beq $t9, $zero, 1f
     nop
    li $t1, -0x1
    xor $a1, $a1, $t1
    xor $a0, $a0, $t1
    addiu $a1, $a1, 0x1
    sltiu $t9, $a1, 0x1
    addu $a0, $a0, $t9
1:
    and $t9, $t0, $a2
    beq $t9, $zero, 2f
     nop
    li $t1, -0x1
    xor $a3, $a3, $t1
    xor $a2, $a2, $t1
    addiu $a3, $a3, 0x1
    sltiu $t9, $a3, 0x1
    addu $a2, $a2, $t9
2:
    and $v1, $v1, $t0
    beq $v1, $zero, __udivdi3
     nop
    bne $a2, $zero, 3f
     nop
    addu $t5, $ra, $zero
    jal func_80084354
     nop
    j 4f
     addu $ra, $t5, $zero
3:
    addu $t5, $ra, $zero
    jal func_80084258
     nop
    addu $ra, $t5, $zero
4:
    li $a3, -0x1
    xor $v1, $v1, $a3
    xor $v0, $v0, $a3
    addiu $v1, $v1, 0x1
    sltiu $t9, $v1, 0x1
    jr $ra
     addu $v0, $v0, $t9

# @library 800844D0 __moddi3
.section .text.__moddi3, "ax", @progbits
.globl __moddi3
__moddi3:
    lui $t0, 0x8000                      # 0x80000000
    addu $v1, $a0, $zero
    and $t9, $t0, $a0
    beq $t9, $zero, 1f
     nop
    li $t1, -0x1
    xor $a1, $a1, $t1
    xor $a0, $a0, $t1
    addiu $a1, $a1, 0x1
    sltiu $t9, $a1, 0x1
    addu $a0, $a0, $t9
1:
    and $t9, $t0, $a2
    beq $t9, $zero, 2f
     nop
    li $t1, -0x1
    xor $a3, $a3, $t1
    xor $a2, $a2, $t1
    addiu $a3, $a3, 0x1
    sltiu $t9, $a3, 0x1
    addu $a2, $a2, $t9
2:
    and $v1, $v1, $t0
    beq $v1, $zero, __umoddi3
     nop
    bne $a2, $zero, 3f
     nop
    addu $t5, $ra, $zero
    jal func_80084354
     nop
    addu $ra, $t5, $zero
    addu $v1, $t1, $zero
    j 4f
     xor $v0, $v0, $v0
3:
    addu $t5, $ra, $zero
    jal func_80084258
     nop
    addu $ra, $t5, $zero
    addu $v1, $a1, $zero
    addu $v0, $a0, $zero
4:
    li $a3, -0x1
    xor $v1, $v1, $a3
    xor $v0, $v0, $a3
    addiu $v1, $v1, 0x1
    sltiu $t9, $v1, 0x1
    jr $ra
     addu $v0, $v0, $t9

# @library 80084590 __udivdi3
.section .text.__udivdi3, "ax", @progbits
.globl __udivdi3
__udivdi3:
    bne $a2, $zero, 1f
     nop
    j func_80084354
     nop
1:
    j func_80084258
     nop

# @library 800845B0 __umoddi3
.section .text.__umoddi3, "ax", @progbits
.globl __umoddi3
__umoddi3:
    bne $a2, $zero, 1f
     nop
    addu $t5, $ra, $zero
    jal func_80084354
     nop
    addu $ra, $t5, $zero
    addu $v1, $t1, $zero
    jr $ra
     xor $v0, $v0, $v0
1:
    addu $t5, $ra, $zero
    jal func_80084258
     nop
    addu $ra, $t5, $zero
    addu $v1, $a1, $zero
    jr $ra
     addu $v0, $a0, $zero
