# The race's random numbers: one table of bytes with two places in it, so that
# what only looks good does not disturb what decides the race.

.set noreorder
.set noat
.set nomacro

# @routine 810AFF30 RandomRestart
# WHAT IT DOES: Starts both rows of random numbers over.
# HOW: Sets both places to the table's start.
# Entry: nothing. Exit: nothing.
.section .text.RandomRestart, "ax", @progbits
.globl RandomRestart
RandomRestart:
    lui $at, %hi(random_place)
    sw $zero, %lo(random_place)($at)
    lui $at, %hi(random_place_second)
    jr $ra
     sw $zero, %lo(random_place_second)($at)

# @routine 810AFF44 RandomNext
# WHAT IT DOES: Draws a random number from the first row.
# HOW: Steps to the table's next byte, round and round.
# Entry: nothing. Exit: 0 to 255.
.section .text.RandomNext, "ax", @progbits
.globl RandomNext
RandomNext:
    lui $v0, %hi(random_place)
    lw $v0, %lo(random_place)($v0)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0xFF
    lui $at, %hi(random_place)
    sw $v0, %lo(random_place)($at)
    lui $at, %hi(random_table)
    addu $at, $at, $v0
    jr $ra
     lbu $v0, %lo(random_table)($at)

# @routine 810AFF6C RandomNextSecond
# WHAT IT DOES: Draws a random number from the second row.
# HOW: As RandomNext, with its own place in the table.
# Entry: nothing. Exit: 0 to 255.
.section .text.RandomNextSecond, "ax", @progbits
.globl RandomNextSecond
RandomNextSecond:
    lui $v0, %hi(random_place_second)
    lw $v0, %lo(random_place_second)($v0)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0xFF
    lui $at, %hi(random_place_second)
    sw $v0, %lo(random_place_second)($at)
    lui $at, %hi(random_table)
    addu $at, $at, $v0
    jr $ra
     lbu $v0, %lo(random_table)($at)

# @routine 810AFF94 RandomAt
# WHAT IT DOES: Looks a random number up without moving on.
# HOW: Reads the table.
# Entry: the place in the table. Exit: 0 to 255.
.section .text.RandomAt, "ax", @progbits
.globl RandomAt
RandomAt:
    andi $a0, $a0, 0xFF
    lui $v0, %hi(random_table)
    addu $v0, $v0, $a0
    jr $ra
     lbu $v0, %lo(random_table)($v0)
