# What a won course opens: riders, and boards for the shop.

.set noreorder
.set noat
.set nomacro

# @routine 80038090 RewardsForCourse
# WHAT IT DOES: Gives the player what the course he won opens.
# HOW: Three courses open a rider each, one of them only with result 7. In a race that gives prizes nine
#      courses open a board each, and one that is new is noted to be shown.
# Entry: the race's result. Exit: nothing.
.section .text.RewardsForCourse, "ax", @progbits
.globl RewardsForCourse
RewardsForCourse:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $s0, 0x10($sp)
    lbu $v1, 0x7($v0)
    li $v0, 0xB
    bne $v1, $v0, 1f
     addu $s0, $a0, $zero
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    li $a0, 0xF
    li $v0, 0x1
    jal RewardsAddOther
     sb $v0, 0x4E($v1)
1:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x7($v0)
    li $v0, 0xE
    bne $v1, $v0, 2f
     li $a0, 0xD
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    li $v0, 0x1
    jal RewardsAddOther
     sb $v0, 0x4F($v1)
2:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x7($v0)
    li $v0, 0xD
    bne $v1, $v0, 3f
     sll $v0, $s0, 16
    sra $v0, $v0, 16
    li $v1, 0x7
    bne $v0, $v1, 3f
     li $a0, 0xE
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    li $v0, 0x1
    jal RewardsAddOther
     sb $v0, 0x50($v1)
3:
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x24($v1)
    beq $v0, $zero, 12f
     li $v0, 0x1
    lbu $v1, 0x7($v1)
    bne $v1, $v0, 4f
     nop
    jal RewardsAddBoard
     li $a0, 0xA
    andi $v0, $v0, 0xFF
    beq $v0, $zero, 4f
     li $v0, 0x2
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    sb $v0, 0x23($v1)
4:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x7($v0)
    li $v0, 0x3
    bne $v1, $v0, 5f
     nop
    jal RewardsAddBoard
     li $a0, 0xB
    andi $v0, $v0, 0xFF
    beq $v0, $zero, 5f
     li $v0, 0x3
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    sb $v0, 0x23($v1)
5:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x7($v0)
    li $v0, 0x9
    bne $v1, $v0, 6f
     nop
    jal RewardsAddBoard
     li $a0, 0xC
    andi $v0, $v0, 0xFF
    beq $v0, $zero, 6f
     li $v0, 0x4
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    sb $v0, 0x23($v1)
6:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x7($v0)
    li $v0, 0x5
    bne $v1, $v0, 7f
     nop
    jal RewardsAddBoard
     li $a0, 0xE
    andi $v0, $v0, 0xFF
    beq $v0, $zero, 7f
     li $v0, 0x6
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    sb $v0, 0x23($v1)
7:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x7($v0)
    li $v0, 0x8
    bne $v1, $v0, 8f
     nop
    jal RewardsAddBoard
     li $a0, 0xF
    andi $v0, $v0, 0xFF
    beq $v0, $zero, 8f
     li $v0, 0x7
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    sb $v0, 0x23($v1)
8:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x7($v0)
    li $v0, 0xB
    bne $v1, $v0, 9f
     nop
    jal RewardsAddBoard
     li $a0, 0x10
    andi $v0, $v0, 0xFF
    beq $v0, $zero, 9f
     li $v0, 0x8
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    sb $v0, 0x23($v1)
9:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x7($v0)
    bne $v0, $zero, 10f
     nop
    jal RewardsAddBoard
     li $a0, 0xD
    andi $v0, $v0, 0xFF
    beq $v0, $zero, 10f
     li $v0, 0x5
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    sb $v0, 0x23($v1)
10:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x7($v0)
    li $v0, 0x4
    bne $v1, $v0, 11f
     nop
    jal RewardsAddBoard
     li $a0, 0x9
    andi $v0, $v0, 0xFF
    beq $v0, $zero, 11f
     li $v0, 0x1
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    sb $v0, 0x23($v1)
11:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x7($v0)
    li $v0, 0x7
    bne $v1, $v0, 12f
     nop
    jal RewardsAddBoard
     li $a0, 0x11
    andi $v0, $v0, 0xFF
    beq $v0, $zero, 12f
     li $v0, 0x9
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    sb $v0, 0x23($v1)
12:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80038340 RewardsHasFirstBoards
# WHAT IT DOES: Says whether the player has the first boards, all of them; nothing is known to reach it.
# HOW: Looks for one that is missing.
# Entry: how many boards. Exit: 1 or 0.
.section .text.RewardsHasFirstBoards, "ax", @progbits
.globl RewardsHasFirstBoards
RewardsHasFirstBoards:
    addiu $sp, $sp, -0x8
    li $a1, 0x1
    blez $a0, 3f
     addu $v1, $zero, $zero
    lui $a2, %hi(saved_game)
    lw $a2, %lo(saved_game)($a2)
    addu $v0, $a2, $v1
1:
    lbu $v0, 0x30($v0)
    bnel $v0, $zero, 2f
     addiu $v1, $v1, 0x1
    j 3f
     addu $a1, $zero, $zero
2:
    slt $v0, $v1, $a0
    bne $v0, $zero, 1b
     addu $v0, $a2, $v1
3:
    addu $v0, $a1, $zero
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80038388 RewardsAddBoard
# WHAT IT DOES: Adds a board to the ones the player has won.
# HOW: Puts it in the first empty place, unless it is there already. When the list is full it still says
#      the board is new.
# Entry: the board. Exit: 1 when it was not there, else 0.
.section .text.RewardsAddBoard, "ax", @progbits
.globl RewardsAddBoard
RewardsAddBoard:
    li $a2, 0x1
    addu $a1, $zero, $zero
    andi $a3, $a0, 0xFF
1:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a1
    lbu $v1, 0x42($v0)
    bne $v1, $zero, 2f
     nop
    j 4f
     sb $a0, 0x42($v0)
2:
    bnel $v1, $a3, 3f
     addiu $a1, $a1, 0x1
    j 4f
     addu $a2, $zero, $zero
3:
    slti $v0, $a1, 0x9
    bne $v0, $zero, 1b
     nop
4:
    jr $ra
     addu $v0, $a2, $zero

# @routine 800383D8 RewardsAddOther
# WHAT IT DOES: Adds to the second list of what the player has won.
# HOW: As RewardsAddBoard.
# Entry: its number. Exit: nothing.
.section .text.RewardsAddOther, "ax", @progbits
.globl RewardsAddOther
RewardsAddOther:
    addu $a1, $zero, $zero
    andi $a2, $a0, 0xFF
1:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a1
    lbu $v1, 0x4B($v0)
    bne $v1, $zero, 2f
     nop
    j 3f
     sb $a0, 0x4B($v0)
2:
    beq $v1, $a2, 3f
     nop
    addiu $a1, $a1, 0x1
    slti $v0, $a1, 0x3
    bne $v0, $zero, 1b
     nop
3:
    jr $ra
     nop
