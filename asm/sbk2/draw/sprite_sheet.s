# Finding a picture in a sheet: a file of 16 color pictures with a table in
# front and their palettes behind the table.

.set noreorder
.set noat
.set nomacro

# @routine 80019280 SheetFindPicture
# WHAT IT DOES: Finds a picture in a sheet, with its own palette.
# HOW: Reads the sheet's table; the palettes follow it.
# Entry: the sheet, the picture's number, where to put what is found. Exit: nothing.
.section .text.SheetFindPicture, "ax", @progbits
.globl SheetFindPicture
SheetFindPicture:
    lw $v1, 0x4($a0)
    addiu $a3, $a0, 0x8
    andi $a1, $a1, 0xFFFF
    sll $a1, $a1, 4
    sll $v1, $v1, 4
    addu $v1, $a3, $v1
    addu $a3, $a3, $a1
    lw $v0, 0x0($a3)
    addu $a0, $a0, $v0
    sw $a0, 0x0($a2)
    lhu $v0, 0x4($a3)
    sll $v0, $v0, 5
    addu $v1, $v1, $v0
    sw $v1, 0x4($a2)
    lhu $v0, 0x6($a3)
    sh $v0, 0x8($a2)
    lhu $v0, 0x8($a3)
    jr $ra
     sh $v0, 0xA($a2)

# @routine 800192CC SheetFindRecolored
# WHAT IT DOES: Finds a picture in a sheet, with a palette the caller chooses.
# HOW: As SheetFindPicture.
# Entry: the sheet, the picture's number, the palette's, where to put what is found. Exit: nothing.
.section .text.SheetFindRecolored, "ax", @progbits
.globl SheetFindRecolored
SheetFindRecolored:
    lw $v0, 0x4($a0)
    addiu $v1, $a0, 0x8
    andi $a1, $a1, 0xFFFF
    sll $a1, $a1, 4
    andi $a2, $a2, 0xFF
    sll $v0, $v0, 4
    addu $v0, $v1, $v0
    addu $v1, $v1, $a1
    lw $a1, 0x0($v1)
    sll $a2, $a2, 5
    addu $v0, $v0, $a2
    sw $v0, 0x4($a3)
    addu $a0, $a0, $a1
    sw $a0, 0x0($a3)
    lhu $v0, 0x6($v1)
    sh $v0, 0x8($a3)
    lhu $v0, 0x8($v1)
    jr $ra
     sh $v0, 0xA($a3)
