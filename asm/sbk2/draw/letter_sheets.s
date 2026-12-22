# Loading the game's own letters.

.set noreorder
.set noat
.set nomacro

# @routine 80035F80 LettersLoad
# WHAT IT DOES: Loads the letters or the short set of them.
# HOW: Unpacks one of two sheets of pictures from the cartridge.
# Entry: 1 for all letters, anything else for the short set. Exit: the sheet, for BlockFree to free.
.section .text.LettersLoad, "ax", @progbits
.globl LettersLoad
LettersLoad:
    addiu $sp, $sp, -0x18
    andi $a0, $a0, 0xFF
    li $v0, 0x1
    bne $a0, $v0, 1f
     sw $ra, 0x10($sp)
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x6200
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x5770
    j 2f
     li $a2, 0x22E8
1:
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
2:
    jal LoadPacked
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
