# A rider's coins and his points. Riders that have reached the goal (goal_place) get
# no more of either.

.set noreorder
.set noat
.set nomacro

# @routine 80059A48 PurseAddCoins
# WHAT IT DOES: Gives a rider coins, or takes some.
# HOW: Keeps the sum between 0 and the most that can be shown.
# Entry: the rider, how many, below 0 to take. Exit: nothing.
.section .text.PurseAddCoins, "ax", @progbits
.globl PurseAddCoins
PurseAddCoins:
    lbu $v0, 0xBC6($a0)
    bne $v0, $zero, 2f
     nop
    lw $v0, 0xB6C($a0)
    lui $v1, 0x1                         # 0x0001869F
    ori $v1, $v1, 0x869F
    addu $v0, $v0, $a1
    sw $v0, 0xB6C($a0)
    slt $v0, $v1, $v0
    bnel $v0, $zero, 1f
     sw $v1, 0xB6C($a0)
1:
    lw $v0, 0xB6C($a0)
    bltzl $v0, 2f
     sw $zero, 0xB6C($a0)
2:
    jr $ra
     nop

# @routine 80059A88 PurseAddPoints
# WHAT IT DOES: Gives a rider points, or takes some.
# HOW: Keeps the sum between 0 and the most that can be shown.
# Entry: the rider, how many, below 0 to take. Exit: nothing.
.section .text.PurseAddPoints, "ax", @progbits
.globl PurseAddPoints
PurseAddPoints:
    lbu $v0, 0xBC6($a0)
    bne $v0, $zero, 2f
     nop
    lw $v0, 0xB70($a0)
    addu $v0, $v0, $a1
    sw $v0, 0xB70($a0)
    slti $v0, $v0, 0x2710
    bne $v0, $zero, 1f
     li $v0, 0x270F
    sw $v0, 0xB70($a0)
1:
    lw $v0, 0xB70($a0)
    bltzl $v0, 2f
     sw $zero, 0xB70($a0)
2:
    jr $ra
     nop

# @routine 80059AC4 PurseCountCoins
# WHAT IT DOES: Tells how many coins a rider has.
# HOW: Those of one who has reached the goal do not count.
# Entry: the rider. Exit: his coins.
.section .text.PurseCountCoins, "ax", @progbits
.globl PurseCountCoins
PurseCountCoins:
    lbu $v0, 0xBC6($a0)
    bne $v0, $zero, 1f
     addu $v0, $zero, $zero
    lw $v0, 0xB6C($a0)
1:
    jr $ra
     nop
