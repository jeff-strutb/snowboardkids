# The player's money.

.set noreorder
.set noat
.set nomacro

# @routine 8002ED30 PlayerMoneyGet
# WHAT IT DOES: Tells how much money the player has.
# HOW: Reads it.
# Entry: nothing. Exit: the money.
.section .text.PlayerMoneyGet, "ax", @progbits
.globl PlayerMoneyGet
PlayerMoneyGet:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    jr $ra
     lw $v0, 0x0($v0)

# @routine 8002ED40 PlayerMoneyAdd
# WHAT IT DOES: Gives the player money or takes some.
# HOW: Adds and keeps the sum between 0 and 9,999,999.
# Entry: the amount, below 0 to take. Exit: nothing.
.section .text.PlayerMoneyAdd, "ax", @progbits
.globl PlayerMoneyAdd
PlayerMoneyAdd:
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lw $v0, 0x0($v1)
    lui $a1, 0x98                        # 0x0098967F
    ori $a1, $a1, 0x967F
    addu $v0, $v0, $a0
    sw $v0, 0x0($v1)
    slt $v0, $a1, $v0
    bnel $v0, $zero, 1f
     sw $a1, 0x0($v1)
1:
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lw $v0, 0x0($v1)
    bltzl $v0, 2f
     sw $zero, 0x0($v1)
2:
    jr $ra
     nop
