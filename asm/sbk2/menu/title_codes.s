# The two button codes of the title and what they open in the saved game.

.set noreorder
.set noat
.set nomacro

# @routine 80015CA4 TitleCodeShorter
# WHAT IT DOES: Follows the code that opens every course and most boards.
# HOW: One step for each right button, in order: R, cross down, L, stick up, START. A wrong one ends it until the title is made again.
# Entry: nothing. Exit: nothing.
# @table 8009DFA8 TitleCodeShorter_table
.section .text.TitleCodeShorter, "ax", @progbits
.globl TitleCodeShorter
TitleCodeShorter:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lbu $v1, 0x3BF($s0)
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 7f
     sll $v0, $v1, 2
    lui $at, %hi(TitleCodeShorter_table)
    addu $at, $at, $v0
    lw $v0, %lo(TitleCodeShorter_table)($at)
    jr $v0
     nop
1:
    lui $v1, %hi(pads_held)
    lw $v1, %lo(pads_held)($v1)
    li $v0, 0x10
    bne $v1, $v0, 7f
     nop
    lbu $v0, 0x3BF($s0)
    j 6f
     addiu $v0, $v0, 0x1
2:
    lui $a0, %hi(pads_held)
    lw $a0, %lo(pads_held)($a0)
    xori $v0, $a0, 0x10
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 7f
     li $v0, 0x400
    bnel $a0, $v0, 6f
     li $v0, 0xFF
    lbu $v0, 0x3BF($s0)
    j 6f
     addiu $v0, $v0, 0x1
3:
    lui $a0, %hi(pads_held)
    lw $a0, %lo(pads_held)($a0)
    xori $v0, $a0, 0x400
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 7f
     li $v0, 0x20
    bnel $a0, $v0, 6f
     li $v0, 0xFF
    lbu $v0, 0x3BF($s0)
    j 6f
     addiu $v0, $v0, 0x1
4:
    lui $a0, %hi(pads_held)
    lw $a0, %lo(pads_held)($a0)
    xori $v0, $a0, 0x20
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 7f
     lui $v0, 0x1                         # 0x00010000
    bnel $a0, $v0, 6f
     li $v0, 0xFF
    lbu $v0, 0x3BF($s0)
    j 6f
     addiu $v0, $v0, 0x1
5:
    lui $a0, %hi(pads_held)
    lw $a0, %lo(pads_held)($a0)
    lui $v0, 0x1                         # 0x00010000
    xor $v0, $a0, $v0
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 7f
     li $v0, 0x1000
    bne $a0, $v0, 6f
     li $v0, 0xFF
    jal ProgressOpenMost
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0xDC
    jal SoundOnceFullLowEcho
     li $a0, 0xDC
    li $v0, 0xF0
6:
    sb $v0, 0x3BF($s0)
7:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
.section .rodata.TitleCodeShorter_table, "a", @progbits
TitleCodeShorter_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b

# @routine 80015DF4 TitleCodeLonger
# WHAT IT DOES: Follows the code that opens everything.
# HOW: As TitleCodeShorter with ten steps: Z, B, C up, cross down, stick left, stick right, cross up, R, Z, A. The last lines set the wrong mark where it is set already.
# Entry: nothing. Exit: nothing.
# @table 8009DFC0 TitleCodeLonger_table
.section .text.TitleCodeLonger, "ax", @progbits
.globl TitleCodeLonger
TitleCodeLonger:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lbu $v1, 0x3C0($s0)
    sltiu $v0, $v1, 0xA
    beq $v0, $zero, 13f
     sll $v0, $v1, 2
    lui $at, %hi(TitleCodeLonger_table)
    addu $at, $at, $v0
    lw $v0, %lo(TitleCodeLonger_table)($at)
    jr $v0
     nop
1:
    lui $v1, %hi(pads_held)
    lw $v1, %lo(pads_held)($v1)
    li $v0, 0x2000
    bne $v1, $v0, 12f
     nop
    lbu $v0, 0x3C0($s0)
    j 11f
     addiu $v0, $v0, 0x1
2:
    lui $a0, %hi(pads_held)
    lw $a0, %lo(pads_held)($a0)
    xori $v0, $a0, 0x2000
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 12f
     li $v0, 0x4000
    bnel $a0, $v0, 11f
     li $v0, 0xFF
    lbu $v0, 0x3C0($s0)
    j 11f
     addiu $v0, $v0, 0x1
3:
    lui $a0, %hi(pads_held)
    lw $a0, %lo(pads_held)($a0)
    xori $v0, $a0, 0x4000
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 12f
     li $v0, 0x8
    bnel $a0, $v0, 11f
     li $v0, 0xFF
    lbu $v0, 0x3C0($s0)
    j 11f
     addiu $v0, $v0, 0x1
4:
    lui $a0, %hi(pads_held)
    lw $a0, %lo(pads_held)($a0)
    xori $v0, $a0, 0x8
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 12f
     li $v0, 0x400
    bnel $a0, $v0, 11f
     li $v0, 0xFF
    lbu $v0, 0x3C0($s0)
    j 11f
     addiu $v0, $v0, 0x1
5:
    lui $a0, %hi(pads_held)
    lw $a0, %lo(pads_held)($a0)
    xori $v0, $a0, 0x400
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 12f
     lui $v0, 0x8                         # 0x00080000
    bnel $a0, $v0, 11f
     li $v0, 0xFF
    lbu $v0, 0x3C0($s0)
    j 11f
     addiu $v0, $v0, 0x1
6:
    lui $a0, %hi(pads_held)
    lw $a0, %lo(pads_held)($a0)
    lui $v0, 0x8                         # 0x00080000
    xor $v0, $a0, $v0
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 12f
     lui $v0, 0x4                         # 0x00040000
    bnel $a0, $v0, 11f
     li $v0, 0xFF
    lbu $v0, 0x3C0($s0)
    j 11f
     addiu $v0, $v0, 0x1
7:
    lui $a0, %hi(pads_held)
    lw $a0, %lo(pads_held)($a0)
    lui $v0, 0x4                         # 0x00040000
    xor $v0, $a0, $v0
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 12f
     li $v0, 0x800
    bnel $a0, $v0, 11f
     li $v0, 0xFF
    lbu $v0, 0x3C0($s0)
    j 11f
     addiu $v0, $v0, 0x1
8:
    lui $a0, %hi(pads_held)
    lw $a0, %lo(pads_held)($a0)
    xori $v0, $a0, 0x800
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 12f
     li $v0, 0x10
    bnel $a0, $v0, 11f
     li $v0, 0xFF
    lbu $v0, 0x3C0($s0)
    j 11f
     addiu $v0, $v0, 0x1
9:
    lui $a0, %hi(pads_held)
    lw $a0, %lo(pads_held)($a0)
    xori $v0, $a0, 0x10
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 12f
     li $v0, 0x2000
    bnel $a0, $v0, 11f
     li $v0, 0xFF
    lbu $v0, 0x3C0($s0)
    j 11f
     addiu $v0, $v0, 0x1
10:
    lui $a0, %hi(pads_held)
    lw $a0, %lo(pads_held)($a0)
    xori $v0, $a0, 0x2000
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 12f
     ori $v0, $zero, 0x8000
    bne $a0, $v0, 11f
     li $v0, 0xFF
    jal ProgressOpenAll
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x110
    jal SoundOnceFullLowEcho
     li $a0, 0x110
    jal SoundOnceFullLowEcho
     li $a0, 0x110
    jal SoundOnceFullLowEcho
     li $a0, 0x110
    li $v0, 0xF0
11:
    sb $v0, 0x3C0($s0)
12:
    lbu $v1, 0x3C0($s0)
13:
    li $v0, 0xFF
    bne $v1, $v0, 14f
     li $v0, 0xFF
    sb $v0, 0x3C0($s0)
14:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
.section .rodata.TitleCodeLonger_table, "a", @progbits
TitleCodeLonger_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b
    .word 8b
    .word 9b
    .word 10b

# @routine 80016070 ProgressOpenAll
# WHAT IT DOES: Opens everything in the saved game: all courses, boards and riders.
# HOW: Marks every course as won and seen and writes in all board numbers.
# Entry: nothing. Exit: nothing.
.section .text.ProgressOpenAll, "ax", @progbits
.globl ProgressOpenAll
ProgressOpenAll:
    addu $a1, $zero, $zero
    li $v1, 0x1
1:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a1
    sb $v1, 0x10($v0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a1
    addiu $a1, $a1, 0x1
    sb $v1, 0x20($v0)
    slti $v0, $a1, 0x10
    bne $v0, $zero, 1b
     nop
    addu $a1, $zero, $zero
2:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addiu $a0, $a1, 0x1
    addu $v0, $v0, $a1
    sb $a0, 0x30($v0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addiu $v1, $a1, 0x11
    addu $v0, $v0, $a1
    sb $v1, 0x39($v0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addiu $v1, $a1, 0x9
    addu $v0, $v0, $a1
    addu $a1, $a0, $zero
    sb $v1, 0x42($v0)
    slti $v0, $a1, 0x9
    bne $v0, $zero, 2b
     li $v0, 0xD
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    sb $v0, 0x4B($v1)
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    li $v0, 0xE
    sb $v0, 0x4C($v1)
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    li $v0, 0xF
    sb $v0, 0x4D($v1)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    li $v1, 0x1
    sb $v1, 0x4E($v0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    sb $v1, 0x4F($v0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    jr $ra
     sb $v1, 0x50($v0)

# @routine 80016150 ProgressOpenMost
# WHAT IT DOES: Opens all courses, two of the hidden riders and part of the boards in the saved game.
# HOW: As ProgressOpenAll with less.
# Entry: nothing. Exit: nothing.
.section .text.ProgressOpenMost, "ax", @progbits
.globl ProgressOpenMost
ProgressOpenMost:
    addu $v1, $zero, $zero
    li $a0, 0x1
1:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $v1
    sb $a0, 0x10($v0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $v1
    addiu $v1, $v1, 0x1
    sb $a0, 0x20($v0)
    slti $v0, $v1, 0x10
    bne $v0, $zero, 1b
     nop
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    li $v1, 0x1
    sb $v1, 0x4E($v0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    sb $v1, 0x4F($v0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v1, $zero, $zero
    sb $zero, 0x50($v0)
2:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $v1
    addiu $v1, $v1, 0x1
    sb $v1, 0x30($v0)
    slti $v0, $v1, 0x9
    bne $v0, $zero, 2b
     li $v0, 0xD
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    sb $v0, 0x4B($v1)
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    li $v0, 0xF
    jr $ra
     sb $v0, 0x4C($v1)
