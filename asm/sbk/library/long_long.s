# 64 bit arithmetic for a compiler that has none.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 800A35C0 __ull_rshift
.section .text.__ull_rshift, "ax", @progbits
.globl __ull_rshift
__ull_rshift:
    sw $a0, 0x0($sp)
    sw $a1, 0x4($sp)
    sw $a2, 0x8($sp)
    sw $a3, 0xC($sp)
    ld $t7, 0x8($sp)
    ld $t6, 0x0($sp)
    dsrlv $v0, $t6, $t7
    dsll32 $v1, $v0, 0
    dsra32 $v1, $v1, 0
    jr $ra
     dsra32 $v0, $v0, 0

# @library 800A35EC __ull_rem
.section .text.__ull_rem, "ax", @progbits
.globl __ull_rem
__ull_rem:
    sw $a0, 0x0($sp)
    sw $a1, 0x4($sp)
    sw $a2, 0x8($sp)
    sw $a3, 0xC($sp)
    ld $t7, 0x8($sp)
    ld $t6, 0x0($sp)
    ddivu $zero, $t6, $t7
    bne $t7, $zero, 1f
     nop
    break 7
1:
    mfhi $v0
    dsll32 $v1, $v0, 0
    dsra32 $v1, $v1, 0
    jr $ra
     dsra32 $v0, $v0, 0

# @library 800A3628 __ull_div
.section .text.__ull_div, "ax", @progbits
.globl __ull_div
__ull_div:
    sw $a0, 0x0($sp)
    sw $a1, 0x4($sp)
    sw $a2, 0x8($sp)
    sw $a3, 0xC($sp)
    ld $t7, 0x8($sp)
    ld $t6, 0x0($sp)
    ddivu $zero, $t6, $t7
    bne $t7, $zero, 1f
     nop
    break 7
1:
    mflo $v0
    dsll32 $v1, $v0, 0
    dsra32 $v1, $v1, 0
    jr $ra
     dsra32 $v0, $v0, 0

# @library 800A3664 __ll_lshift
.section .text.__ll_lshift, "ax", @progbits
.globl __ll_lshift
__ll_lshift:
    sw $a0, 0x0($sp)
    sw $a1, 0x4($sp)
    sw $a2, 0x8($sp)
    sw $a3, 0xC($sp)
    ld $t7, 0x8($sp)
    ld $t6, 0x0($sp)
    dsllv $v0, $t6, $t7
    dsll32 $v1, $v0, 0
    dsra32 $v1, $v1, 0
    jr $ra
     dsra32 $v0, $v0, 0

# @library 800A3690 __ll_rem
.section .text.__ll_rem, "ax", @progbits
.globl __ll_rem
__ll_rem:
    sw $a0, 0x0($sp)
    sw $a1, 0x4($sp)
    sw $a2, 0x8($sp)
    sw $a3, 0xC($sp)
    ld $t7, 0x8($sp)
    ld $t6, 0x0($sp)
    ddivu $zero, $t6, $t7
    bne $t7, $zero, 1f
     nop
    break 7
1:
    mfhi $v0
    dsll32 $v1, $v0, 0
    dsra32 $v1, $v1, 0
    jr $ra
     dsra32 $v0, $v0, 0

# @library 800A36CC __ll_div
.section .text.__ll_div, "ax", @progbits
.globl __ll_div
__ll_div:
    sw $a0, 0x0($sp)
    sw $a1, 0x4($sp)
    sw $a2, 0x8($sp)
    sw $a3, 0xC($sp)
    ld $t7, 0x8($sp)
    ld $t6, 0x0($sp)
    ddiv $zero, $t6, $t7
    nop
    bne $t7, $zero, 1f
     nop
    break 7
1:
    daddiu $at, $zero, -0x1
    bne $t7, $at, 2f
     daddiu $at, $zero, 0x1
    dsll32 $at, $at, 31
    bne $t6, $at, 2f
     nop
    break 6
2:
    mflo $v0
    dsll32 $v1, $v0, 0
    dsra32 $v1, $v1, 0
    jr $ra
     dsra32 $v0, $v0, 0

# @library 800A3728 __ll_mul
.section .text.__ll_mul, "ax", @progbits
.globl __ll_mul
__ll_mul:
    sw $a0, 0x0($sp)
    sw $a1, 0x4($sp)
    sw $a2, 0x8($sp)
    sw $a3, 0xC($sp)
    ld $t7, 0x8($sp)
    ld $t6, 0x0($sp)
    dmultu $t6, $t7
    mflo $v0
    dsll32 $v1, $v0, 0
    dsra32 $v1, $v1, 0
    jr $ra
     dsra32 $v0, $v0, 0

# @library 800A3758 __ull_divremi
.section .text.__ull_divremi, "ax", @progbits
.globl __ull_divremi
__ull_divremi:
    lh $t7, 0x12($sp)
    sw $a2, 0x8($sp)
    sw $a3, 0xC($sp)
    ld $t6, 0x8($sp)
    move $t8, $t7
    move $t9, $t8
    ddivu $zero, $t6, $t9
    bne $t9, $zero, 1f
     nop
    break 7
1:
    mflo $t0
    sd $t0, 0x0($a0)
    lh $t2, 0x12($sp)
    ld $t1, 0x8($sp)
    move $t3, $t2
    move $t4, $t3
    ddivu $zero, $t1, $t4
    bne $t4, $zero, 2f
     nop
    break 7
2:
    mfhi $t5
    sd $t5, 0x0($a1)
    jr $ra
     nop

# @library 800A37B8 __ll_mod
.section .text.__ll_mod, "ax", @progbits
.globl __ll_mod
__ll_mod:
    addiu $sp, $sp, -0x8
    sw $a0, 0x8($sp)
    sw $a1, 0xC($sp)
    sw $a2, 0x10($sp)
    sw $a3, 0x14($sp)
    ld $t7, 0x10($sp)
    ld $t6, 0x8($sp)
    ddiv $zero, $t6, $t7
    nop
    bne $t7, $zero, 1f
     nop
    break 7
1:
    daddiu $at, $zero, -0x1
    bne $t7, $at, 2f
     daddiu $at, $zero, 0x1
    dsll32 $at, $at, 31
    bne $t6, $at, 2f
     nop
    break 6
2:
    mfhi $t8
    sd $t8, 0x0($sp)
    bgez $t8, 3f
     nop
    bgtz $t7, 4f
     nop
3:
    ld $t9, 0x0($sp)
    blez $t9, 5f
     nop
    ld $t0, 0x10($sp)
    bgez $t0, 5f
     nop
4:
    ld $t1, 0x0($sp)
    ld $t2, 0x10($sp)
    daddu $t3, $t1, $t2
    sd $t3, 0x0($sp)
5:
    lw $v0, 0x0($sp)
    lw $v1, 0x4($sp)
    jr $ra
     addiu $sp, $sp, 0x8

# @library 800A3854 __ll_rshift
.section .text.__ll_rshift, "ax", @progbits
.globl __ll_rshift
__ll_rshift:
    sw $a0, 0x0($sp)
    sw $a1, 0x4($sp)
    sw $a2, 0x8($sp)
    sw $a3, 0xC($sp)
    ld $t7, 0x8($sp)
    ld $t6, 0x0($sp)
    dsrav $v0, $t6, $t7
    dsll32 $v1, $v0, 0
    dsra32 $v1, $v1, 0
    jr $ra
     dsra32 $v0, $v0, 0
