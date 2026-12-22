# The shaking of a player's controller: which pattern is asked for. The riders'
# frame plays it (rider_frame.c).

.set noreorder
.set noat
.set nomacro

# @routine 820B7B44 RumbleStart
# WHAT IT DOES: Has a rider's controller shake in one of the patterns, from the pattern's beginning.
# HOW: Notes the pattern and its length, and that no pattern runs, so that the same one starts anew.
# Entry: the rider, the pattern. Exit: nothing.
.section .text.RumbleStart, "ax", @progbits
.globl RumbleStart
RumbleStart:
    li $v0, -0x1
    sb $a1, 0xBDF($a0)
    sb $v0, 0xBE0($a0)
    lui $v0, %hi(rumble_lengths)
    addu $v0, $v0, $a1
    lbu $v0, %lo(rumble_lengths)($v0)
    jr $ra
     sb $v0, 0xBE1($a0)

# @routine 820B7B64 RumbleKeep
# WHAT IT DOES: Has a rider's controller shake in one of the patterns for as long as this is called.
# HOW: Notes the pattern and its length; one that runs already goes on.
# Entry: the rider, the pattern. Exit: nothing.
.section .text.RumbleKeep, "ax", @progbits
.globl RumbleKeep
RumbleKeep:
    sb $a1, 0xBDF($a0)
    lui $v0, %hi(rumble_lengths)
    addu $v0, $v0, $a1
    lbu $v0, %lo(rumble_lengths)($v0)
    jr $ra
     sb $v0, 0xBE1($a0)
