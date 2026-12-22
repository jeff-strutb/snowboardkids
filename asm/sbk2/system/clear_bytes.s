# Clearing memory.

.set noreorder
.set noat
.set nomacro

# @routine 800154A8 BytesClear
# WHAT IT DOES: Clears a piece of memory.
# HOW: Byte by byte.
# Entry: the memory, its size. Exit: nothing.
.section .text.BytesClear, "ax", @progbits
.globl BytesClear
BytesClear:
    andi $a1, $a1, 0xFFFF
    beq $a1, $zero, 2f
     nop
    addu $a1, $a1, $a0
    sb $zero, 0x0($a0)
1:
    addiu $a0, $a0, 0x1
    slt $v0, $a0, $a1
    bnel $v0, $zero, 1b
     sb $zero, 0x0($a0)
2:
    jr $ra
     nop
