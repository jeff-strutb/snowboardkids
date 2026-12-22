# Asking the saved game what the player has reached.

.set noreorder
.set noat
.set nomacro

# @routine 80037FE0 ProgressCourseWon
# WHAT IT DOES: Says whether a course was won.
# HOW: The saved game keeps a number for each.
# Entry: the course. Exit: 1 or 0.
.section .text.ProgressCourseWon, "ax", @progbits
.globl ProgressCourseWon
ProgressCourseWon:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    andi $a0, $a0, 0xFF
    addu $v0, $v0, $a0
    lbu $v0, 0x10($v0)
    xori $v0, $v0, 0x1
    jr $ra
     sltiu $v0, $v0, 0x1

# @routine 80038000 ProgressRiderOpen
# WHAT IT DOES: Says whether a rider may be chosen.
# HOW: The first six always may; the saved game keeps the other three.
# Entry: the rider. Exit: not 0 when he may.
.section .text.ProgressRiderOpen, "ax", @progbits
.globl ProgressRiderOpen
ProgressRiderOpen:
    andi $a0, $a0, 0xFF
    sltiu $v0, $a0, 0x6
    bne $v0, $zero, 3f
     li $v0, 0x1
    li $v0, 0x6
    bne $a0, $v0, 1f
     li $v0, 0x7
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    j 3f
     lbu $v0, 0x4E($v0)
1:
    beq $a0, $v0, 2f
     nop
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    j 3f
     lbu $v0, 0x50($v0)
2:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    lbu $v0, 0x4F($v0)
3:
    jr $ra
     nop

# @routine 80038058 ProgressBoardOwned
# WHAT IT DOES: Says whether the player has a board.
# HOW: The saved game keeps a number for each.
# Entry: the board. Exit: not 0 when he has.
.section .text.ProgressBoardOwned, "ax", @progbits
.globl ProgressBoardOwned
ProgressBoardOwned:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    andi $a0, $a0, 0xFF
    addu $v0, $v0, $a0
    jr $ra
     lbu $v0, 0x30($v0)

# @routine 80038070 ProgressStoryOver
# WHAT IT DOES: Says whether the story is over.
# HOW: It is when its last course was won.
# Entry: nothing. Exit: 1 or 0.
.section .text.ProgressStoryOver, "ax", @progbits
.globl ProgressStoryOver
ProgressStoryOver:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    lbu $v0, 0x1B($v0)
    xori $v0, $v0, 0x1
    jr $ra
     sltiu $v0, $v0, 0x1
