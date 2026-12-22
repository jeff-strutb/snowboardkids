# Three routines with nothing in them.

.set noreorder
.set noat
.set nomacro

# @routine 800084D0 EmptyRoutine
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Returns.
# Entry: nothing. Exit: nothing.
.section .text.EmptyRoutine, "ax", @progbits
.globl EmptyRoutine
EmptyRoutine:
    jr $ra
     nop

# @routine 800084D8 EmptyResultFirst
# WHAT IT DOES: Nothing; the scene that calls it does not look at the answer.
# HOW: Returns 0.
# Entry: nothing. Exit: 0.
.section .text.EmptyResultFirst, "ax", @progbits
.globl EmptyResultFirst
EmptyResultFirst:
    jr $ra
     addu $v0, $zero, $zero

# @routine 800084E0 EmptyResultSecond
# WHAT IT DOES: Nothing; the scene that calls it does not look at the answer.
# HOW: Returns 0.
# Entry: nothing. Exit: 0.
.section .text.EmptyResultSecond, "ax", @progbits
.globl EmptyResultSecond
EmptyResultSecond:
    jr $ra
     addu $v0, $zero, $zero
