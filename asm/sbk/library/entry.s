# Where the console starts the program.

.set noreorder
.set noat
.set nomacro

# @library 80000400 entry
# Clears the memory the program expects empty, sets the stack and goes to the game.
.section .text.entry, "ax", @progbits
.globl entry
entry:
    lui $t0, %hi(controller_count)
    lui $t1, 0x7                         # 0x0007DAC0
    addiu $t0, $t0, %lo(controller_count)
    ori $t1, $t1, 0xDAC0
1:
    addi $t1, $t1, -0x8
    sw $zero, 0x0($t0)
    sw $zero, 0x4($t0)
    bne $t1, $zero, 1b
     addi $t0, $t0, 0x8
    lui $t2, %hi(MainEntry)
    lui $sp, %hi(D_80322480)
    addiu $t2, $t2, %lo(MainEntry)
    jr $t2
     addiu $sp, $sp, %lo(D_80322480)
