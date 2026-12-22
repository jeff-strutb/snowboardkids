# Library routines not yet matched with one of Nintendo's names.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 80084258 func_80084258
.section .text.func_80084258, "ax", @progbits
.globl func_80084258
func_80084258:
    xor $v1, $v1, $v1
    sltu $t9, $a2, $a0
    bne $t9, $zero, 2f
     nop
    bne $a0, $a2, 1f
     nop
    sltu $t9, $a3, $a1
    bne $t9, $zero, 2f
     nop
    bne $a1, $a3, 1f
     nop
    xor $a1, $a1, $a1
    xor $a0, $a0, $a0
    li $v1, 0x1
    jr $ra
     xor $v0, $v0, $v0
1:
    jr $ra
     xor $v0, $v0, $v0
2:
    li $v0, 0x1
    lui $t0, 0x8000                      # 0x80000000
3:
    and $t9, $a2, $t0
    bne $t9, $zero, 6f
     nop
    srl $t9, $a3, 31
    sll $a2, $a2, 1
    or $a2, $a2, $t9
    sll $a3, $a3, 1
    sltu $t9, $a2, $a0
    bne $t9, $zero, 4f
     nop
    bne $a0, $a2, 5f
     nop
    sltu $t9, $a3, $a1
    beq $t9, $zero, 5f
     nop
4:
    j 3b
     sll $v0, $v0, 1
5:
    sll $t9, $a2, 31
    srl $a3, $a3, 1
    or $a3, $a3, $t9
    srl $a2, $a2, 1
6:
    sltu $t9, $a2, $a0
    bne $t9, $zero, 7f
     nop
    bne $a0, $a2, 8f
     nop
    sltu $t9, $a1, $a3
    bne $t9, $zero, 8f
     nop
7:
    sltu $t9, $a1, $a3
    subu $a1, $a1, $a3
    subu $a0, $a0, $a2
    subu $a0, $a0, $t9
    or $v1, $v1, $v0
8:
    sll $t9, $a2, 31
    srl $a3, $a3, 1
    or $a3, $a3, $t9
    srl $a2, $a2, 1
    srl $v0, $v0, 1
    bne $v0, $zero, 6b
     nop
    jr $ra
     xor $v0, $v0, $v0

# @library 80084354 func_80084354
.section .text.func_80084354, "ax", @progbits
.globl func_80084354
func_80084354:
    divu $zero, $a0, $a3
    bne $a3, $zero, 1f
     nop
    break 7
1:
    mflo $t2
    mfhi $a0
    xor $t0, $t0, $t0
2:
    beq $a0, $zero, 5f
     nop
    addu $v1, $a1, $zero
    addu $v0, $a0, $zero
    addu $t1, $a3, $zero
3:
    sll $t9, $v0, 31
    srl $v1, $v1, 1
    or $v1, $v1, $t9
    srl $v0, $v0, 1
    bne $v0, $zero, 3b
     srl $t1, $t1, 1
    addiu $t1, $t1, 0x1
    divu $zero, $v1, $t1
    bne $t1, $zero, 4f
     nop
    break 7
4:
    mflo $v1
    xor $v0, $v0, $v0
    addu $t0, $t0, $v1
    sltu $t9, $t0, $v1
    addu $t2, $t2, $v0
    addu $t2, $t2, $t9
    nop
    multu $v1, $a3
    mflo $v1
    mfhi $v0
    sltu $t9, $a1, $v1
    subu $a1, $a1, $v1
    subu $a0, $a0, $v0
    j 2b
     subu $a0, $a0, $t9
5:
    divu $zero, $a1, $a3
    bne $a3, $zero, 6f
     nop
    break 7
6:
    mflo $v1
    mfhi $t1
    xor $v0, $v0, $v0
    addu $v1, $v1, $t0
    sltu $t9, $v1, $t0
    addu $v0, $v0, $t2
    jr $ra
     addu $v0, $v0, $t9
