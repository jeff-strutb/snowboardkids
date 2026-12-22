# Where the console starts the program.

.set noreorder
.set noat
.set nomacro

# @library 80000400 entry
# Clears the memory the program expects empty, sets the stack and goes to the game.
.section .text.entry, "ax", @progbits
.globl entry
entry:
    lui $t0, %hi(billboard_loaded)
    addiu $t0, $t0, %lo(billboard_loaded)
    lui $t1, 0x1                         # 0x00010000
    addiu $t1, $t1, 0xD40
1:
    sw $zero, 0x0($t0)
    sw $zero, 0x4($t0)
    addi $t0, $t0, 0x8
    addi $t1, $t1, -0x8
    bne $t1, $zero, 1b
     nop
    lui $t2, %hi(BootStart)
    addiu $t2, $t2, %lo(BootStart)
    lui $sp, %hi(D_800AB020)
    jr $t2
     addiu $sp, $sp, %lo(D_800AB020)
