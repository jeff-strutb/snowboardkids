# A routine that only answers no.

.set noreorder
.set noat
.set nomacro

# @routine 950BB1E0 EmptyWindowPartAnswer
# WHAT IT DOES: Answers 0. Nothing is known to reach it.
# HOW: Nothing else is left of what it once did.
# Entry: nothing. Exit: 0.
.section .text.EmptyWindowPartAnswer, "ax", @progbits
.globl EmptyWindowPartAnswer
EmptyWindowPartAnswer:
    jr $ra
     addu $v0, $zero, $zero
