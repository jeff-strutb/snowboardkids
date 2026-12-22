# The files of messages: loading one, finding a message in it, and measuring a
# message. A message is a row of 16 bit codes; the high ones are commands.

.set noreorder
.set noat
.set nomacro

# @routine 8000B6A0 MessageFileTable
# WHAT IT DOES: Gives the table of the message files.
# HOW: Reads it.
# Entry: nothing. Exit: the table.
.section .text.MessageFileTable, "ax", @progbits
.globl MessageFileTable
MessageFileTable:
    lui $v0, %hi(message_files)
    jr $ra
     lw $v0, %lo(message_files)($v0)

# @routine 8000B6AC MessageFileCount
# WHAT IT DOES: Tells how many message files there are.
# HOW: Reads it.
# Entry: nothing. Exit: how many.
.section .text.MessageFileCount, "ax", @progbits
.globl MessageFileCount
MessageFileCount:
    lui $v0, %hi(message_file_count)
    jr $ra
     lw $v0, %lo(message_file_count)($v0)

# @routine 8000B6B8 MessageFileLoad
# WHAT IT DOES: Loads a file of messages.
# HOW: The table gives its place in the ROM.
# Entry: its number. Exit: the file, or NULL when there is no such file.
.section .text.MessageFileLoad, "ax", @progbits
.globl MessageFileLoad
MessageFileLoad:
    addiu $sp, $sp, -0x18
    sll $a0, $a0, 16
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal MessageFileCount
     sra $s0, $a0, 16
    slt $v0, $s0, $v0
    beq $v0, $zero, 1f
     addu $v0, $zero, $zero
    jal MessageFileTable
     nop
    sll $v1, $s0, 1
    addu $v1, $v1, $s0
    sll $v1, $v1, 2
    addu $v0, $v0, $v1
    lw $a0, 0x0($v0)
    lw $a1, 0x4($v0)
    jal LoadPacked
     lw $a2, 0x8($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000B714 MessageFind
# WHAT IT DOES: Finds a message.
# HOW: The group's entry leads to its messages, that to the message.
# Entry: the file, the group, the message's number in it. Exit: the message, or NULL when there is none.
.section .text.MessageFind, "ax", @progbits
.globl MessageFind
MessageFind:
    lw $v0, 0x4($a0)
    addu $v0, $v0, $a0
    lw $v0, 0x0($v0)
    slt $v0, $a1, $v0
    beq $v0, $zero, 1f
     sll $v1, $a1, 3
    lw $v0, 0x0($a0)
    addu $v0, $v0, $v1
    addu $v1, $v0, $a0
    lw $v0, 0x4($v1)
    slt $v0, $a2, $v0
    beql $v0, $zero, 2f
     addu $v0, $zero, $zero
    lw $v0, 0x0($v1)
    sll $v1, $a2, 2
    addu $v0, $v0, $a0
    addu $v1, $v1, $v0
    lw $v0, 0x0($v1)
    j 2f
     addu $v0, $v0, $a0
1:
    addu $v0, $zero, $zero
2:
    jr $ra
     nop

# @routine 8000B770 MessageLongestLine
# WHAT IT DOES: Counts the letters of a message's longest line. Nothing is known to reach it.
# HOW: Spaces count as letters; a command's value is left out.
# Entry: the message. Exit: how many.
.section .text.MessageLongestLine, "ax", @progbits
.globl MessageLongestLine
MessageLongestLine:
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    lhu $v1, 0x0($a0)
    ori $v0, $zero, 0xFFFF
    beq $v1, $v0, 4f
     addu $a3, $zero, $zero
    ori $t2, $zero, 0xFFFC
    ori $t1, $zero, 0xFFFD
    ori $t0, $zero, 0xFFFF
1:
    sll $v0, $a1, 16
    sra $v0, $v0, 15
    addu $v0, $v0, $a0
    lhu $v0, 0x0($v0)
    beql $v0, $t2, 2f
     addiu $a1, $a1, 0x1
    bne $v0, $t1, 2f
     addiu $a2, $a2, 0x1
    addu $a2, $zero, $zero
2:
    sll $v1, $a2, 16
    sra $v1, $v1, 16
    sll $v0, $a3, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    bnel $v0, $zero, 3f
     addu $a3, $a2, $zero
3:
    addiu $v0, $a1, 0x1
    sll $v1, $v0, 16
    sra $v1, $v1, 15
    addu $v1, $v1, $a0
    lhu $v1, 0x0($v1)
    bne $v1, $t0, 1b
     addu $a1, $v0, $zero
4:
    sll $v0, $a3, 16
    jr $ra
     sra $v0, $v0, 16

# @routine 8000B7FC MessageWidth
# WHAT IT DOES: Measures a message's widest line in dots.
# HOW: A letter's top four bits are its width, 0 for the usual one.
# Entry: the message. Exit: the width.
.section .text.MessageWidth, "ax", @progbits
.globl MessageWidth
MessageWidth:
    addu $a2, $zero, $zero
    addu $a1, $zero, $zero
    lhu $v1, 0x0($a0)
    ori $v0, $zero, 0xFFFF
    beq $v1, $v0, 7f
     addu $a3, $zero, $zero
    ori $t0, $zero, 0xFFFC
    ori $t4, $zero, 0xFFFB
    ori $t3, $zero, 0xFFFD
    ori $t2, $zero, 0xFFFE
    ori $t1, $zero, 0xFFFF
1:
    sll $v0, $a2, 16
    sra $v0, $v0, 15
    addu $v0, $v0, $a0
    lhu $v1, 0x0($v0)
    beq $v1, $t0, 3f
     slt $v0, $t0, $v1
    bne $v0, $zero, 2f
     nop
    beql $v1, $t4, 5f
     addiu $a1, $a1, 0x4
    j 4f
     sll $v0, $a2, 16
2:
    beql $v1, $t3, 5f
     addu $a1, $zero, $zero
    beql $v1, $t2, 5f
     addiu $a1, $a1, 0x4
    j 4f
     sll $v0, $a2, 16
3:
    j 5f
     addiu $a2, $a2, 0x1
4:
    sra $v0, $v0, 15
    addu $v0, $v0, $a0
    lhu $v0, 0x0($v0)
    srl $v0, $v0, 12
    bnel $v0, $zero, 5f
     addu $a1, $a1, $v0
    addiu $a1, $a1, 0xC
5:
    sll $v1, $a1, 16
    sra $v1, $v1, 16
    sll $v0, $a3, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    bnel $v0, $zero, 6f
     addu $a3, $a1, $zero
6:
    addiu $v0, $a2, 0x1
    sll $v1, $v0, 16
    sra $v1, $v1, 15
    addu $v1, $v1, $a0
    lhu $v1, 0x0($v1)
    bne $v1, $t1, 1b
     addu $a2, $v0, $zero
7:
    sll $v0, $a3, 16
    jr $ra
     sra $v0, $v0, 16

# @routine 8000B8D8 MessageLineEnds
# WHAT IT DOES: Counts the line ends of a message. Nothing is known to reach it.
# HOW: Goes through it to its end.
# Entry: the message. Exit: how many.
.section .text.MessageLineEnds, "ax", @progbits
.globl MessageLineEnds
MessageLineEnds:
    addu $a1, $zero, $zero
    lhu $v1, 0x0($a0)
    ori $v0, $zero, 0xFFFF
    beq $v1, $v0, 3f
     addu $a2, $zero, $zero
    ori $t0, $zero, 0xFFFD
    ori $a3, $zero, 0xFFFF
1:
    sll $v0, $a1, 16
    sra $v0, $v0, 15
    addu $v0, $v0, $a0
    lhu $v0, 0x0($v0)
    beql $v0, $t0, 2f
     addiu $a2, $a2, 0x1
2:
    addiu $v0, $a1, 0x1
    sll $v1, $v0, 16
    sra $v1, $v1, 15
    addu $v1, $v1, $a0
    lhu $v1, 0x0($v1)
    bne $v1, $a3, 1b
     addu $a1, $v0, $zero
3:
    sll $v0, $a2, 16
    jr $ra
     sra $v0, $v0, 16

# @routine 8000B934 MessageGroupCount
# WHAT IT DOES: Tells how many messages a group has.
# HOW: Reads the group's entry.
# Entry: the file, the group, a message's number, which is not looked at. Exit: how many, 0 when there is no such group.
.section .text.MessageGroupCount, "ax", @progbits
.globl MessageGroupCount
MessageGroupCount:
    lw $v0, 0x4($a0)
    addu $v0, $v0, $a0
    lw $v0, 0x0($v0)
    slt $v0, $a1, $v0
    beq $v0, $zero, 1f
     sll $v1, $a1, 3
    lw $v0, 0x0($a0)
    addu $v0, $v0, $v1
    addu $v0, $v0, $a0
    j 2f
     lh $v0, 0x6($v0)
1:
    addu $v0, $zero, $zero
2:
    jr $ra
     nop
