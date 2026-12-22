# A 64 by 64 picture from the sheet in slot 13, drawn at any scale.

.set noreorder
.set noat
.set nomacro

# @routine 80011854 CapturedPictureNothing
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Returns.
# Entry: nothing. Exit: nothing.
.section .text.CapturedPictureNothing, "ax", @progbits
.globl CapturedPictureNothing
CapturedPictureNothing:
    jr $ra
     nop

# @routine 8001185C CapturedPictureDraw
# WHAT IT DOES: Draws one 64 by 64 picture of the sheet in slot 13, scaled,
#   as far as it lies in the view. Nothing is known to reach it.
# HOW: The four edges are worked out in quarters of a pixel and cut to the
#   view. Two bugs: the texture's address is that of the local that holds it,
#   and the scale changes the rectangle only, never the texture's step, so
#   the texture would be garbage and unscaled.
# Entry: x and y from the middle of the view, a word it does not use, the
#   picture, the two scales, 1 to 512 with 32 for full size. Exit: nothing.
.section .text.CapturedPictureDraw, "ax", @progbits
.globl CapturedPictureDraw
CapturedPictureDraw:
    addiu $sp, $sp, -0xA8
    sw $a2, 0xB0($sp)
    lhu $a2, 0xBA($sp)
    sw $ra, 0x14($sp)
    slti $at, $a2, 0x201
    sw $a0, 0xA8($sp)
    sw $a1, 0xAC($sp)
    beq $at, $zero, 7f
     sw $a3, 0xB4($sp)
    blez $a2, 8f
     lw $ra, 0x14($sp)
    lhu $a3, 0xBE($sp)
    nop
    slti $at, $a3, 0x201
    beq $at, $zero, 8f
     lw $ra, 0x14($sp)
    blez $a3, 7f
     lui $v0, %hi(view_middle_x)
    lh $v0, %lo(view_middle_x)($v0)
    lh $t6, 0xAA($sp)
    lui $v1, %hi(view_middle_y)
    addu $ra, $t6, $v0
    lh $v1, %lo(view_middle_y)($v1)
    lh $t8, 0xAE($sp)
    sll $t7, $ra, 2
    move $ra, $t7
    sll $t7, $a2, 8
    addu $t4, $t8, $v1
    sra $t8, $t7, 5
    sll $t9, $t4, 2
    move $t4, $t9
    lui $a0, %hi(view_height)
    lh $a0, %lo(view_height)($a0)
    sll $t9, $a3, 6
    addu $t0, $t8, $ra
    sll $t6, $t9, 2
    sra $t7, $t6, 5
    addu $t1, $t7, $t4
    lui $a1, %hi(view_width)
    lh $a1, %lo(view_width)($a1)
    sw $t0, 0x9C($sp)
    sw $t1, 0x98($sp)
    bgez $a0, 1f
     sra $t8, $a0, 1
    addiu $at, $a0, 0x1
    sra $t8, $at, 1
1:
    subu $t9, $v1, $t8
    sll $t6, $t9, 18
    sra $t7, $t6, 16
    move $a0, $t8
    addu $t5, $v1, $t8
    sll $t8, $t5, 2
    move $t2, $t7
    sll $t9, $t8, 16
    sra $t6, $t9, 16
    move $t5, $t6
    bgez $a1, 2f
     sra $t7, $a1, 1
    addiu $at, $a1, 0x1
    sra $t7, $at, 1
2:
    subu $t8, $v0, $t7
    sll $t9, $t8, 18
    addu $t7, $v0, $t7
    sra $t3, $t9, 16
    sll $t8, $t7, 2
    sll $t9, $t8, 16
    sra $t6, $t9, 16
    slt $at, $ra, $t6
    beq $at, $zero, 7f
     sh $t8, 0x82($sp)
    slt $at, $t4, $t5
    beq $at, $zero, 7f
     slt $at, $t0, $t3
    bne $at, $zero, 7f
     slt $at, $t1, $t2
    bne $at, $zero, 7f
     lui $a0, %hi(loaded_blocks+0x1A)
    slt $at, $ra, $t3
    beq $at, $zero, 3f
     slt $at, $t4, $t2
    move $ra, $t3
    slt $at, $t4, $t2
3:
    beq $at, $zero, 4f
     lw $t7, 0x9C($sp)
    move $t4, $t2
    lw $t7, 0x9C($sp)
4:
    lh $t8, 0x82($sp)
    nop
    slt $at, $t7, $t8
    bne $at, $zero, 5f
     addiu $t9, $t8, -0x4
    sw $t9, 0x9C($sp)
5:
    lw $t6, 0x98($sp)
    addiu $t7, $t5, -0x4
    slt $at, $t6, $t5
    bne $at, $zero, 6f
     nop
    sw $t7, 0x98($sp)
6:
    lh $a0, %lo(loaded_blocks+0x1A)($a0)
    sw $ra, 0xA4($sp)
    jal MemoryAddress
     sw $t4, 0xA0($sp)
    lhu $a1, 0xB6($sp)
    move $a0, $v0
    addiu $a2, $sp, 0x7C
    jal SpriteFind
     addiu $a3, $sp, 0x78
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lw $ra, 0xA4($sp)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t9, 0xFD50                      # 0xFD500000
    addiu $t6, $sp, 0x7C
    sw $t6, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x708                       # 0x07080200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t9, $t9, 0x200
    lui $t8, 0xF550                      # 0xF5500000
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x73F                       # 0x073FF200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0xF200
    lui $t9, 0xF300                      # 0xF3000000
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x8                         # 0x00080200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t6, 0xF540                      # 0xF5400800
    ori $t6, $t6, 0x800
    ori $t7, $t7, 0x200
    sw $t7, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF                         # 0x000FC0FC
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0xC0FC
    lui $t9, 0xF200                      # 0xF2000000
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD10                      # 0xFD100000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t9, 0x78($sp)
    lui $t7, 0xE800                      # 0xE8000000
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF500                      # 0xF5000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x700                       # 0x07000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0x100
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE600                      # 0xE6000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x703                       # 0x0703C000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0xC000
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $t7, 0x9C($sp)
    lw $v0, 0x0($v1)
    andi $t8, $t7, 0xFFF
    lw $t7, 0x98($sp)
    sll $t9, $t8, 12
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $at, 0xE400                      # 0xE4000000
    or $t6, $t9, $at
    andi $t8, $t7, 0xFFF
    or $t9, $t6, $t8
    sw $t9, 0x0($v0)
    lw $t8, 0xA0($sp)
    andi $t7, $ra, 0xFFF
    sll $t6, $t7, 12
    andi $t9, $t8, 0xFFF
    or $t7, $t6, $t9
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xB400                      # 0xB4000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x400                       # 0x04000400
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0x400
    lui $t7, 0xB300                      # 0xB3000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
7:
    lw $ra, 0x14($sp)
8:
    addiu $sp, $sp, 0xA8
    jr $ra
     nop
