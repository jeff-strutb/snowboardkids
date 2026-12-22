# Sprite sheets: a count, a row of sprite records, their palettes of 16
# colours, then the texels. Everything in a sheet is an offset from its start.

.set noreorder
.set noat
.set nomacro

# @routine 8004597C SegmentAddress
# WHAT IT DOES: Turns an address inside a segment into a real one.
# HOW: Drops the segment's number and adds the offset to the base.
# Entry: the segment's base, the address. Exit: the sum.
.section .text.SegmentAddress, "ax", @progbits
.globl SegmentAddress
SegmentAddress:
    lui $at, 0xFF                        # 0x00FFFFFF
    ori $at, $at, 0xFFFF
    and $t6, $a1, $at
    jr $ra
     addu $v0, $a0, $t6

# @routine 80045990 SpriteFind
# WHAT IT DOES: Finds a sprite's texels and its palette.
# HOW: The palettes begin where the sprite records end.
# Entry: the sheet, the sprite's number, where to put the two addresses.
# Exit: *texels, *palette.
.section .text.SpriteFind, "ax", @progbits
.globl SpriteFind
SpriteFind:
    andi $t6, $a1, 0xFFFF
    sll $t9, $t6, 3
    sw $a1, 0x4($sp)
    addu $v1, $a0, $t9
    lw $t0, 0x8($v1)
    lw $t7, 0x4($a0)
    addu $t1, $t0, $a0
    sw $t1, 0x0($a2)
    lhu $t2, 0xC($v1)
    sll $t8, $t7, 3
    addu $v0, $t8, $a0
    addiu $v0, $v0, 0x8
    sll $t3, $t2, 5
    addu $t4, $t3, $v0
    addiu $v1, $v1, 0x8
    jr $ra
     sw $t4, 0x0($a3)

# @routine 800459D4 SpriteFindRecoloured
# WHAT IT DOES: Finds a sprite's texels and any palette of its sheet.
# HOW: As SpriteFind, with the palette's number from the caller.
# Entry: the sheet, the sprite, the palette, where to put the addresses.
# Exit: *texels, *palette.
.section .text.SpriteFindRecoloured, "ax", @progbits
.globl SpriteFindRecoloured
SpriteFindRecoloured:
    andi $t6, $a1, 0xFFFF
    sw $a1, 0x4($sp)
    sw $a2, 0x8($sp)
    sll $t0, $t6, 3
    addu $t1, $a0, $t0
    lw $t8, 0x4($a0)
    lw $t2, 0x8($t1)
    sll $t9, $t8, 3
    addu $t3, $t2, $a0
    andi $t7, $a2, 0xFFFF
    addu $v0, $t9, $a0
    sw $t3, 0x0($a3)
    lw $t6, 0x10($sp)
    addiu $v0, $v0, 0x8
    sll $t4, $t7, 5
    addu $t5, $t4, $v0
    jr $ra
     sw $t5, 0x0($t6)

# @routine 80045A1C SpriteFindSized
# WHAT IT DOES: Finds a sprite's texels and palette, and tells its size.
# HOW: As SpriteFind, then copies width and height.
# Entry: the sheet, the sprite, where to put the four values.
# Exit: *texels, *palette, *width, *height.
.section .text.SpriteFindSized, "ax", @progbits
.globl SpriteFindSized
SpriteFindSized:
    andi $t6, $a1, 0xFFFF
    sll $t9, $t6, 3
    sw $a1, 0x4($sp)
    addu $v1, $a0, $t9
    lw $t0, 0x8($v1)
    lw $t7, 0x4($a0)
    addu $t1, $t0, $a0
    sw $t1, 0x0($a2)
    lhu $t2, 0xC($v1)
    sll $t8, $t7, 3
    addu $v0, $t8, $a0
    addiu $v0, $v0, 0x8
    sll $t3, $t2, 5
    addu $t4, $t3, $v0
    sw $t4, 0x0($a3)
    lw $t6, 0x10($sp)
    lbu $t5, 0xE($v1)
    addiu $v1, $v1, 0x8
    sh $t5, 0x0($t6)
    lw $t8, 0x14($sp)
    lbu $t7, 0x7($v1)
    jr $ra
     sh $t7, 0x0($t8)
