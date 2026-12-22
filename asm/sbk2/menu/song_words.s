# The file with the words of the ending's song: when each line comes and how
# its letters are timed.

.set noreorder
.set noat
.set nomacro

# @routine 850B0DC0 SongWordsCount
# WHAT IT DOES: Tells how many lines the song has.
# HOW: Reads the number the file's second word points to.
# Entry: the file. Exit: how many.
.section .text.SongWordsCount, "ax", @progbits
.globl SongWordsCount
SongWordsCount:
    lw $v0, 0x4($a0)
    addu $v0, $v0, $a0
    jr $ra
     lw $v0, 0x0($v0)

# @routine 850B0DD0 SongWordsFrame
# WHAT IT DOES: Tells at which frame a line of the song comes.
# HOW: Reads it from the line's entry.
# Entry: the file, the line. Exit: the frame, or -1 when there is no such line.
.section .text.SongWordsFrame, "ax", @progbits
.globl SongWordsFrame
SongWordsFrame:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    sw $ra, 0x18($sp)
    jal SongWordsCount
     addu $s1, $a1, $zero
    slt $v0, $s1, $v0
    bne $v0, $zero, 1f
     sll $v1, $s1, 3
    j 2f
     li $v0, -0x1
1:
    lw $v0, 0x0($s0)
    addu $v0, $v0, $s0
    addu $v0, $v0, $v1
    lh $v0, 0x0($v0)
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 850B0E24 SongWordsTimes
# WHAT IT DOES: Finds how long each letter of a line of the song takes.
# HOW: Turns the place in the line's entry into an address.
# Entry: the file, the line. Exit: the times, or NULL when there is no such line or it has none.
.section .text.SongWordsTimes, "ax", @progbits
.globl SongWordsTimes
SongWordsTimes:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    sw $ra, 0x18($sp)
    jal SongWordsCount
     addu $s1, $a1, $zero
    slt $v0, $s1, $v0
    beq $v0, $zero, 1f
     sll $v1, $s1, 3
    lw $v0, 0x0($s0)
    addu $v0, $v0, $s0
    addu $v0, $v0, $v1
    lw $v1, 0x4($v0)
    li $v0, -0x1
    bne $v1, $v0, 2f
     addu $v0, $v1, $s0
1:
    addu $v0, $zero, $zero
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 850B0E80 SongWordsLength
# WHAT IT DOES: Tells how many times a line of the song has.
# HOW: Reads it from the line's entry.
# Entry: the file, the line. Exit: how many, or -1 when there is no such line.
.section .text.SongWordsLength, "ax", @progbits
.globl SongWordsLength
SongWordsLength:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    sw $ra, 0x18($sp)
    jal SongWordsCount
     addu $s1, $a1, $zero
    slt $v0, $s1, $v0
    bne $v0, $zero, 1f
     sll $v1, $s1, 3
    j 2f
     li $v0, -0x1
1:
    lw $v0, 0x0($s0)
    addu $v0, $v0, $s0
    addu $v0, $v0, $v1
    lh $v0, 0x2($v0)
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
