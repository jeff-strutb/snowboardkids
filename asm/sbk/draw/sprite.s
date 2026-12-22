# Sprites straight on the screen, and the plain box: each is measured from the
# middle of the view, cut to the view's edges and drawn as one rectangle.

.set noreorder
.set noat
.set nomacro

# @routine 80045A78 SpriteDraw
# WHAT IT DOES: Draws a sprite of 16 colours.
# HOW: Left out when no part of it is in the view; what the cut takes off at
#   the left and top is added to the texture's start. The tile is loaded one
#   texel wider and higher than the sprite is.
# Entry: the place from the view's middle, the sheet, the sprite. Exit: nothing.
.section .text.SpriteDraw, "ax", @progbits
.globl SpriteDraw
SpriteDraw:
    addiu $sp, $sp, -0x38
    sw $s2, 0xC($sp)
    sw $s1, 0x8($sp)
    sw $s0, 0x4($sp)
    sw $a0, 0x38($sp)
    sw $a1, 0x3C($sp)
    sw $a3, 0x44($sp)
    lw $t7, 0x4($a2)
    sll $t6, $a0, 16
    sll $t8, $a1, 16
    sra $a1, $t8, 16
    sra $a0, $t6, 16
    andi $t6, $a3, 0xFFFF
    sll $t8, $t7, 3
    move $a3, $t6
    addu $t9, $t8, $a2
    addiu $t6, $t9, 0x8
    sw $t6, 0x2C($sp)
    lui $t0, %hi(view_width)
    lh $t0, %lo(view_width)($t0)
    lui $v0, %hi(view_middle_x)
    sll $t7, $a3, 3
    lh $v0, %lo(view_middle_x)($v0)
    addu $t2, $a2, $t7
    lui $v1, %hi(view_middle_y)
    lh $v1, %lo(view_middle_y)($v1)
    lbu $t8, 0xE($t2)
    lbu $t9, 0xF($t2)
    addu $t5, $a0, $v0
    addu $s0, $a1, $v1
    addiu $t2, $t2, 0x8
    sw $zero, 0x18($sp)
    sw $zero, 0x14($sp)
    addu $s1, $t8, $t5
    addu $s2, $t9, $s0
    bgez $t0, 1f
     sra $t6, $t0, 1
    addiu $at, $t0, 0x1
    sra $t6, $at, 1
1:
    addu $t1, $v0, $t6
    slt $at, $t5, $t1
    beq $at, $zero, 7f
     move $t0, $t6
    lui $a0, %hi(view_height)
    lh $a0, %lo(view_height)($a0)
    subu $a3, $v0, $t0
    bgez $a0, 2f
     sra $t7, $a0, 1
    addiu $at, $a0, 0x1
    sra $t7, $at, 1
2:
    addu $a1, $v1, $t7
    slt $at, $s0, $a1
    beq $at, $zero, 7f
     slt $at, $s1, $a3
    bne $at, $zero, 7f
     subu $v0, $v1, $t7
    slt $at, $s2, $v0
    bne $at, $zero, 7f
     lui $v1, %hi(gfx_next)
    slt $at, $t5, $a3
    beq $at, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    subu $t8, $a3, $t5
    sw $t8, 0x18($sp)
    move $t5, $a3
3:
    slt $at, $s0, $v0
    beq $at, $zero, 4f
     subu $t9, $v0, $s0
    sw $t9, 0x14($sp)
    move $s0, $v0
4:
    slt $at, $s1, $t1
    bne $at, $zero, 5f
     slt $at, $s2, $a1
    move $s1, $t1
    slt $at, $s2, $a1
5:
    bne $at, $zero, 6f
     sw $a2, 0x40($sp)
    move $s2, $a1
    sw $a2, 0x40($sp)
6:
    lw $v0, 0x0($v1)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lbu $t7, 0x6($t2)
    nop
    sra $t8, $t7, 1
    addiu $t9, $t8, -0x1
    andi $t6, $t9, 0xFFF
    or $t7, $t6, $at
    sw $t7, 0x0($v0)
    lw $t9, 0x40($sp)
    lw $t8, 0x0($t2)
    lui $at, 0xF548                      # 0xF5480000
    addu $t6, $t8, $t9
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lbu $t8, 0x6($t2)
    nop
    addiu $t9, $t8, 0x1
    sra $t6, $t9, 1
    addiu $t7, $t6, 0x7
    sra $t8, $t7, 3
    andi $t9, $t8, 0x1FF
    sll $t6, $t9, 9
    lui $t8, 0x708                       # 0x07080200
    ori $t8, $t8, 0x200
    or $t7, $t6, $at
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF400                      # 0xF4000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lbu $t9, 0x6($t2)
    lui $at, 0x700                       # 0x07000000
    sll $t6, $t9, 1
    andi $t7, $t6, 0xFFF
    lbu $t6, 0x7($t2)
    sll $t8, $t7, 12
    or $t9, $t8, $at
    sll $t7, $t6, 2
    andi $t8, $t7, 0xFFF
    or $t6, $t9, $t8
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t6, 0x6($t2)
    nop
    addiu $t7, $t6, 0x1
    sra $t9, $t7, 1
    addiu $t8, $t9, 0x7
    sra $t6, $t8, 3
    andi $t7, $t6, 0x1FF
    sll $t9, $t7, 9
    lui $t6, 0x8                         # 0x00080200
    ori $t6, $t6, 0x200
    or $t8, $t9, $at
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF200                      # 0xF2000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t9, 0x0($v0)
    lbu $t8, 0x6($t2)
    lui $at, 0xE400                      # 0xE4000000
    sll $t6, $t8, 2
    lbu $t8, 0x7($t2)
    andi $t7, $t6, 0xFFF
    sll $t9, $t7, 12
    sll $t6, $t8, 2
    andi $t7, $t6, 0xFFF
    or $t8, $t9, $t7
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lhu $t7, 0x4($t2)
    lw $t6, 0x2C($sp)
    sll $t8, $t7, 5
    addu $t9, $t8, $t6
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE800                      # 0xE8000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF500                      # 0xF5000100
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x100
    lui $t7, 0x700                       # 0x07000000
    sw $t7, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0xC000
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    sll $t8, $s1, 2
    andi $t6, $t8, 0xFFF
    sll $t9, $t6, 12
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sll $t8, $s2, 2
    andi $t6, $t8, 0xFFF
    or $t7, $t9, $at
    or $t9, $t7, $t6
    sll $t8, $t5, 2
    andi $t7, $t8, 0xFFF
    sw $t9, 0x0($v0)
    sll $t9, $s0, 2
    andi $t8, $t9, 0xFFF
    sll $t6, $t7, 12
    or $t7, $t6, $t8
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xB400                      # 0xB4000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t8, 0x14($sp)
    lw $t9, 0x18($sp)
    sll $t7, $t8, 5
    sll $t6, $t9, 21
    andi $t9, $t7, 0xFFFF
    or $t8, $t6, $t9
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x400                       # 0x04000400
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t9, $t9, 0x400
    lui $t6, 0xB300                      # 0xB3000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
7:
    lw $s0, 0x4($sp)
    lw $s1, 0x8($sp)
    lw $s2, 0xC($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80045E84 SpriteDrawGlowing
# WHAT IT DOES: Draws a sprite that glows between white and yellow, for what is chosen.
# HOW: As SpriteDraw, in a colour whose blue goes up and down once in 32
#   frames; then the usual state is set again.
# Entry: the place from the view's middle, the sheet, the sprite. Exit: nothing.
.section .text.SpriteDrawGlowing, "ax", @progbits
.globl SpriteDrawGlowing
SpriteDrawGlowing:
    addiu $sp, $sp, -0x30
    sw $s0, 0x4($sp)
    sw $a0, 0x30($sp)
    sw $a1, 0x34($sp)
    sw $a3, 0x3C($sp)
    lw $t7, 0x4($a2)
    sll $t6, $a0, 16
    sll $t8, $a1, 16
    sra $a1, $t8, 16
    sra $a0, $t6, 16
    andi $t6, $a3, 0xFFFF
    sll $t8, $t7, 3
    move $a3, $t6
    addu $t9, $t8, $a2
    sll $t7, $a3, 3
    addiu $t6, $t9, 0x8
    addu $t4, $a2, $t7
    lui $t0, %hi(view_width)
    lh $t0, %lo(view_width)($t0)
    sw $t6, 0x24($sp)
    lui $v0, %hi(view_middle_x)
    lh $v0, %lo(view_middle_x)($v0)
    lui $v1, %hi(view_middle_y)
    lh $v1, %lo(view_middle_y)($v1)
    lbu $t8, 0xE($t4)
    lbu $t9, 0xF($t4)
    addu $t5, $a0, $v0
    addu $s0, $a1, $v1
    addu $t6, $t9, $s0
    addiu $t4, $t4, 0x8
    sw $t6, 0x14($sp)
    sw $zero, 0x10($sp)
    sw $zero, 0xC($sp)
    addu $t2, $t8, $t5
    bgez $t0, 1f
     sra $t7, $t0, 1
    addiu $at, $t0, 0x1
    sra $t7, $at, 1
1:
    addu $t1, $v0, $t7
    slt $at, $t5, $t1
    beq $at, $zero, 9f
     move $t0, $t7
    lui $a1, %hi(view_height)
    lh $a1, %lo(view_height)($a1)
    subu $a3, $v0, $t0
    bgez $a1, 2f
     sra $t8, $a1, 1
    addiu $at, $a1, 0x1
    sra $t8, $at, 1
2:
    addu $a0, $v1, $t8
    slt $at, $s0, $a0
    beq $at, $zero, 9f
     slt $at, $t2, $a3
    bne $at, $zero, 9f
     sw $t2, 0x18($sp)
    lw $t0, 0x14($sp)
    subu $v0, $v1, $t8
    slt $at, $t0, $v0
    bne $at, $zero, 9f
     lui $v1, %hi(gfx_next)
    slt $at, $t5, $a3
    beq $at, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    subu $t9, $a3, $t5
    sw $t9, 0x10($sp)
    move $t5, $a3
3:
    slt $at, $s0, $v0
    beq $at, $zero, 4f
     subu $t6, $v0, $s0
    sw $t6, 0xC($sp)
    move $s0, $v0
4:
    lw $t7, 0x18($sp)
    li $t9, 0x20
    slt $at, $t7, $t1
    bne $at, $zero, 5f
     slt $at, $t0, $a0
    sw $t1, 0x18($sp)
    slt $at, $t0, $a0
5:
    bne $at, $zero, 6f
     sw $a2, 0x38($sp)
    sw $a0, 0x14($sp)
    sw $a2, 0x38($sp)
6:
    lui $a0, %hi(frame_counter)
    lh $a0, %lo(frame_counter)($a0)
    nop
    andi $t8, $a0, 0x1F
    slti $at, $t8, 0x11
    bne $at, $zero, 7f
     move $a0, $t8
    subu $a0, $t9, $t8
7:
    sll $t6, $a0, 4
    slti $at, $t6, 0x100
    bne $at, $zero, 8f
     move $a0, $t6
    li $a0, 0xFF
8:
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFF2F                      # 0xFF2FFFFF
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t6, 0xFC11                      # 0xFC119623
    ori $t6, $t6, 0x9623
    ori $t7, $t7, 0xFFFF
    sw $t7, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    andi $t6, $a0, 0xFF
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sll $t7, $t6, 8
    lui $t9, 0xFA00                      # 0xFA000000
    lui $at, 0xFFFF                      # 0xFFFF0000
    or $t8, $t7, $at
    sw $t9, 0x0($v0)
    ori $t9, $t8, 0xFF
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lbu $t7, 0x6($t4)
    nop
    sra $t8, $t7, 1
    addiu $t9, $t8, -0x1
    andi $t6, $t9, 0xFFF
    or $t7, $t6, $at
    sw $t7, 0x0($v0)
    lw $t9, 0x38($sp)
    lw $t8, 0x0($t4)
    lui $at, 0xF548                      # 0xF5480000
    addu $t6, $t8, $t9
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lbu $t8, 0x6($t4)
    nop
    addiu $t9, $t8, 0x1
    sra $t6, $t9, 1
    addiu $t7, $t6, 0x7
    sra $t8, $t7, 3
    andi $t9, $t8, 0x1FF
    sll $t6, $t9, 9
    lui $t8, 0x708                       # 0x07080200
    ori $t8, $t8, 0x200
    or $t7, $t6, $at
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF400                      # 0xF4000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lbu $t9, 0x6($t4)
    lui $at, 0x700                       # 0x07000000
    sll $t6, $t9, 1
    andi $t7, $t6, 0xFFF
    lbu $t6, 0x7($t4)
    sll $t8, $t7, 12
    or $t9, $t8, $at
    sll $t7, $t6, 2
    andi $t8, $t7, 0xFFF
    or $t6, $t9, $t8
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t6, 0x6($t4)
    nop
    addiu $t7, $t6, 0x1
    sra $t9, $t7, 1
    addiu $t8, $t9, 0x7
    sra $t6, $t8, 3
    andi $t7, $t6, 0x1FF
    sll $t9, $t7, 9
    lui $t6, 0x8                         # 0x00080200
    ori $t6, $t6, 0x200
    or $t8, $t9, $at
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF200                      # 0xF2000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t9, 0x0($v0)
    lbu $t8, 0x6($t4)
    lui $at, 0xE400                      # 0xE4000000
    sll $t6, $t8, 2
    lbu $t8, 0x7($t4)
    andi $t7, $t6, 0xFFF
    sll $t9, $t7, 12
    sll $t6, $t8, 2
    andi $t7, $t6, 0xFFF
    or $t8, $t9, $t7
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lhu $t7, 0x4($t4)
    lw $t6, 0x24($sp)
    sll $t8, $t7, 5
    addu $t9, $t8, $t6
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE800                      # 0xE8000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF500                      # 0xF5000100
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x100
    lui $t7, 0x700                       # 0x07000000
    sw $t7, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0xC000
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $t8, 0x18($sp)
    lw $v0, 0x0($v1)
    sll $t6, $t8, 2
    andi $t9, $t6, 0xFFF
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lw $t6, 0x14($sp)
    sll $t7, $t9, 12
    or $t8, $t7, $at
    sll $t9, $t6, 2
    andi $t7, $t9, 0xFFF
    or $t6, $t8, $t7
    sll $t9, $t5, 2
    andi $t8, $t9, 0xFFF
    sw $t6, 0x0($v0)
    sll $t6, $s0, 2
    andi $t9, $t6, 0xFFF
    sll $t7, $t8, 12
    or $t8, $t7, $t9
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xB400                      # 0xB4000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t9, 0xC($sp)
    lw $t6, 0x10($sp)
    sll $t8, $t9, 5
    sll $t7, $t6, 21
    andi $t6, $t8, 0xFFFF
    or $t9, $t7, $t6
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x400                       # 0x04000400
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0x400
    lui $t7, 0xB300                      # 0xB3000000
    sw $t7, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, %hi(flat_dl)
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    addiu $t7, $t7, %lo(flat_dl)
    lui $t8, 0x600                       # 0x06000000
    sw $t8, 0x0($v0)
    sw $t7, 0x4($v0)
9:
    lw $s0, 0x4($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80046358 SpriteDrawDark
# WHAT IT DOES: Draws a sprite's dark shape, for what cannot be chosen.
# HOW: As SpriteDraw, with a palette of one colour in place of its own.
# Entry: the place from the view's middle, the sheet, the sprite. Exit: nothing.
.section .text.SpriteDrawDark, "ax", @progbits
.globl SpriteDrawDark
SpriteDrawDark:
    addiu $sp, $sp, -0x38
    sw $a0, 0x38($sp)
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    sw $a1, 0x3C($sp)
    sll $t8, $a1, 16
    sra $a1, $t8, 16
    andi $t6, $a3, 0xFFFF
    lui $t1, %hi(view_width)
    lh $t1, %lo(view_width)($t1)
    sw $a3, 0x44($sp)
    lui $t0, %hi(view_middle_x)
    sll $t8, $t6, 3
    lh $t0, %lo(view_middle_x)($t0)
    sw $s2, 0xC($sp)
    sw $s1, 0x8($sp)
    sw $s0, 0x4($sp)
    sw $a2, 0x40($sp)
    addu $t3, $a2, $t8
    move $t7, $a2
    move $a3, $t6
    lui $v0, %hi(view_middle_y)
    lh $v0, %lo(view_middle_y)($v0)
    lbu $t9, 0xE($t3)
    lbu $t6, 0xF($t3)
    addu $t5, $a0, $t0
    addu $s0, $a1, $v0
    addiu $t3, $t3, 0x8
    sw $zero, 0x18($sp)
    sw $zero, 0x14($sp)
    addu $s1, $t9, $t5
    addu $s2, $t6, $s0
    bgez $t1, 1f
     sra $t7, $t1, 1
    addiu $at, $t1, 0x1
    sra $t7, $at, 1
1:
    addu $v1, $t0, $t7
    slt $at, $t5, $v1
    beq $at, $zero, 7f
     move $t1, $t7
    lui $a0, %hi(view_height)
    lh $a0, %lo(view_height)($a0)
    subu $a2, $t0, $t1
    bgez $a0, 2f
     sra $t8, $a0, 1
    addiu $at, $a0, 0x1
    sra $t8, $at, 1
2:
    addu $a1, $v0, $t8
    slt $at, $s0, $a1
    beq $at, $zero, 7f
     slt $at, $s1, $a2
    bne $at, $zero, 7f
     subu $a3, $v0, $t8
    slt $at, $s2, $a3
    bne $at, $zero, 7f
     slt $at, $t5, $a2
    beq $at, $zero, 3f
     subu $t9, $a2, $t5
    sw $t9, 0x18($sp)
    move $t5, $a2
3:
    slt $at, $s0, $a3
    beq $at, $zero, 4f
     subu $t6, $a3, $s0
    sw $t6, 0x14($sp)
    move $s0, $a3
4:
    slt $at, $s1, $v1
    bne $at, $zero, 5f
     slt $at, $s2, $a1
    move $s1, $v1
    slt $at, $s2, $a1
5:
    bne $at, $zero, 6f
     lui $v1, %hi(gfx_next)
    move $s2, $a1
6:
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lbu $t8, 0x6($t3)
    nop
    sra $t9, $t8, 1
    addiu $t6, $t9, -0x1
    andi $t7, $t6, 0xFFF
    or $t8, $t7, $at
    sw $t8, 0x0($v0)
    lw $t6, 0x40($sp)
    lw $t9, 0x0($t3)
    lui $at, 0xF548                      # 0xF5480000
    addu $t7, $t9, $t6
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t9, 0x6($t3)
    nop
    addiu $t6, $t9, 0x1
    sra $t7, $t6, 1
    addiu $t8, $t7, 0x7
    sra $t9, $t8, 3
    andi $t6, $t9, 0x1FF
    sll $t7, $t6, 9
    lui $t9, 0x708                       # 0x07080200
    ori $t9, $t9, 0x200
    or $t8, $t7, $at
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF400                      # 0xF4000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    lbu $t6, 0x6($t3)
    lui $at, 0x700                       # 0x07000000
    sll $t7, $t6, 1
    andi $t8, $t7, 0xFFF
    lbu $t7, 0x7($t3)
    sll $t9, $t8, 12
    or $t6, $t9, $at
    sll $t8, $t7, 2
    andi $t9, $t8, 0xFFF
    or $t7, $t6, $t9
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lbu $t7, 0x6($t3)
    nop
    addiu $t8, $t7, 0x1
    sra $t6, $t8, 1
    addiu $t9, $t6, 0x7
    sra $t7, $t9, 3
    andi $t8, $t7, 0x1FF
    sll $t6, $t8, 9
    lui $t7, 0x8                         # 0x00080200
    ori $t7, $t7, 0x200
    or $t9, $t6, $at
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF200                      # 0xF2000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t6, 0x0($v0)
    lbu $t9, 0x6($t3)
    lui $at, 0xE400                      # 0xE4000000
    sll $t7, $t9, 2
    lbu $t9, 0x7($t3)
    andi $t8, $t7, 0xFFF
    sll $t6, $t8, 12
    sll $t7, $t9, 2
    andi $t8, $t7, 0xFFF
    or $t9, $t6, $t8
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, %hi(dark_palette)
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    addiu $t8, $t8, %lo(dark_palette)
    lui $t6, 0xFD10                      # 0xFD100000
    sw $t6, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE800                      # 0xE8000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF500                      # 0xF5000100
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t8, $t8, 0x100
    lui $t9, 0x700                       # 0x07000000
    sw $t9, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t7, $t7, 0xC000
    lui $t9, 0xF000                      # 0xF0000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    sll $t7, $s1, 2
    andi $t6, $t7, 0xFFF
    sll $t8, $t6, 12
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sll $t7, $s2, 2
    andi $t6, $t7, 0xFFF
    or $t9, $t8, $at
    or $t8, $t9, $t6
    sll $t7, $t5, 2
    andi $t9, $t7, 0xFFF
    sw $t8, 0x0($v0)
    sll $t8, $s0, 2
    andi $t7, $t8, 0xFFF
    sll $t6, $t9, 12
    or $t9, $t6, $t7
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xB400                      # 0xB4000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t7, 0x14($sp)
    lw $t8, 0x18($sp)
    sll $t9, $t7, 5
    sll $t6, $t8, 21
    andi $t8, $t9, 0xFFFF
    or $t7, $t6, $t8
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x400                       # 0x04000400
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0x400
    lui $t6, 0xB300                      # 0xB3000000
    sw $t6, 0x0($v0)
    sw $t8, 0x4($v0)
7:
    lw $s0, 0x4($sp)
    lw $s1, 0x8($sp)
    lw $s2, 0xC($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80046748 BoxFill
# WHAT IT DOES: Fills a box with one colour.
# HOW: Cut to the view as the sprites are, then a rectangle in fill mode; the
#   usual state is set again after it.
# Entry: the place from the view's middle, the size, the colour. Exit: nothing.
.section .text.BoxFill, "ax", @progbits
.globl BoxFill
BoxFill:
    addiu $sp, $sp, -0x40
    sw $a0, 0x40($sp)
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    sll $t6, $a2, 16
    lui $v0, %hi(view_middle_x)
    lh $v0, %lo(view_middle_x)($v0)
    sra $t7, $t6, 16
    lui $t6, %hi(view_width)
    lh $t6, %lo(view_width)($t6)
    sw $a1, 0x44($sp)
    sw $a2, 0x48($sp)
    sll $t8, $a1, 16
    addu $t0, $a0, $v0
    sra $a1, $t8, 16
    move $a2, $t7
    lui $v1, %hi(view_middle_y)
    addu $t4, $t7, $t0
    lh $v1, %lo(view_middle_y)($v1)
    sll $t8, $a3, 16
    sra $t9, $t8, 16
    addu $t1, $a1, $v1
    sw $a3, 0x4C($sp)
    addu $t5, $t9, $t1
    move $a3, $t9
    move $t2, $t4
    move $t3, $t5
    bgez $t6, 1f
     sra $t7, $t6, 1
    addiu $at, $t6, 0x1
    sra $t7, $at, 1
1:
    addu $t8, $v0, $t7
    slt $at, $t0, $t8
    sw $t8, 0x0($sp)
    beq $at, $zero, 7f
     sw $t7, 0x4($sp)
    lui $a0, %hi(view_height)
    lh $a0, %lo(view_height)($a0)
    lw $t7, 0x4($sp)
    bgez $a0, 2f
     sra $t6, $a0, 1
    addiu $at, $a0, 0x1
    sra $t6, $at, 1
2:
    addu $a1, $v1, $t6
    slt $at, $t1, $a1
    beq $at, $zero, 7f
     subu $a2, $v0, $t7
    slt $at, $t4, $a2
    bne $at, $zero, 7f
     subu $v0, $v1, $t6
    slt $at, $t5, $v0
    bne $at, $zero, 7f
     lui $v1, %hi(gfx_next)
    slt $at, $t0, $a2
    lw $t8, 0x0($sp)
    beq $at, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    move $t0, $a2
3:
    slt $at, $t1, $v0
    beq $at, $zero, 4f
     lui $t6, 0xE700                      # 0xE7000000
    move $t1, $v0
4:
    slt $at, $t2, $t8
    bne $at, $zero, 5f
     slt $at, $t3, $a1
    move $t2, $t8
    slt $at, $t3, $a1
5:
    bne $at, $zero, 6f
     lui $t8, 0xBA00                      # 0xBA001402
    move $t3, $a1
6:
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0x1402
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x30                        # 0x00300000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t9, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xB900                      # 0xB900031D
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0x31D
    sw $t7, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF700                      # 0xF7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    lbu $t6, 0x53($sp)
    lbu $t9, 0x57($sp)
    sll $t7, $t6, 8
    andi $t8, $t7, 0xF800
    sll $t6, $t9, 3
    andi $t7, $t6, 0x7C0
    lbu $t6, 0x5B($sp)
    or $t9, $t8, $t7
    sra $t8, $t6, 2
    andi $t7, $t8, 0x3E
    or $t4, $t9, $t7
    ori $t6, $t4, 0x1
    sll $t8, $t6, 16
    or $t9, $t8, $t6
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    addiu $t6, $t2, -0x1
    andi $t8, $t6, 0x3FF
    sll $t9, $t8, 14
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    addiu $t6, $t3, -0x1
    lui $at, 0xF600                      # 0xF6000000
    or $t7, $t9, $at
    andi $t8, $t6, 0x3FF
    sll $t9, $t8, 2
    or $t6, $t7, $t9
    andi $t9, $t1, 0x3FF
    andi $t8, $t0, 0x3FF
    sw $t6, 0x0($v0)
    sll $t6, $t9, 2
    sll $t7, $t8, 14
    or $t8, $t7, $t6
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, %hi(flat_dl)
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    addiu $t6, $t6, %lo(flat_dl)
    lui $t7, 0x600                       # 0x06000000
    sw $t7, 0x0($v0)
    sw $t6, 0x4($v0)
7:
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80046970 SpriteDrawFullPalette
# WHAT IT DOES: Draws a sprite of 256 colours.
# HOW: As SpriteDraw, with a byte a texel and the whole palette loaded.
# Entry: the place from the view's middle, the sheet, the sprite. Exit: nothing.
.section .text.SpriteDrawFullPalette, "ax", @progbits
.globl SpriteDrawFullPalette
SpriteDrawFullPalette:
    addiu $sp, $sp, -0x38
    sw $s2, 0xC($sp)
    sw $s1, 0x8($sp)
    sw $s0, 0x4($sp)
    sw $a0, 0x38($sp)
    sw $a1, 0x3C($sp)
    sw $a3, 0x44($sp)
    lw $t7, 0x4($a2)
    sll $t6, $a0, 16
    sll $t8, $a1, 16
    sra $a1, $t8, 16
    sra $a0, $t6, 16
    andi $t6, $a3, 0xFFFF
    sll $t8, $t7, 3
    move $a3, $t6
    addu $t9, $t8, $a2
    addiu $t6, $t9, 0x8
    sw $t6, 0x2C($sp)
    lui $t0, %hi(view_width)
    lh $t0, %lo(view_width)($t0)
    lui $v0, %hi(view_middle_x)
    sll $t7, $a3, 3
    lh $v0, %lo(view_middle_x)($v0)
    addu $t2, $a2, $t7
    lui $v1, %hi(view_middle_y)
    lh $v1, %lo(view_middle_y)($v1)
    lbu $t8, 0xE($t2)
    lbu $t9, 0xF($t2)
    addu $t5, $a0, $v0
    addu $s0, $a1, $v1
    addiu $t2, $t2, 0x8
    sw $zero, 0x18($sp)
    sw $zero, 0x14($sp)
    addu $s1, $t8, $t5
    addu $s2, $t9, $s0
    bgez $t0, 1f
     sra $t6, $t0, 1
    addiu $at, $t0, 0x1
    sra $t6, $at, 1
1:
    addu $t1, $v0, $t6
    slt $at, $t5, $t1
    beq $at, $zero, 7f
     move $t0, $t6
    lui $a0, %hi(view_height)
    lh $a0, %lo(view_height)($a0)
    subu $a3, $v0, $t0
    bgez $a0, 2f
     sra $t7, $a0, 1
    addiu $at, $a0, 0x1
    sra $t7, $at, 1
2:
    addu $a1, $v1, $t7
    slt $at, $s0, $a1
    beq $at, $zero, 7f
     slt $at, $s1, $a3
    bne $at, $zero, 7f
     subu $v0, $v1, $t7
    slt $at, $s2, $v0
    bne $at, $zero, 7f
     lui $v1, %hi(gfx_next)
    slt $at, $t5, $a3
    beq $at, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    subu $t8, $a3, $t5
    sw $t8, 0x18($sp)
    move $t5, $a3
3:
    slt $at, $s0, $v0
    beq $at, $zero, 4f
     subu $t9, $v0, $s0
    sw $t9, 0x14($sp)
    move $s0, $v0
4:
    slt $at, $s1, $t1
    bne $at, $zero, 5f
     slt $at, $s2, $a1
    move $s1, $t1
    slt $at, $s2, $a1
5:
    bne $at, $zero, 6f
     sw $a2, 0x40($sp)
    move $s2, $a1
    sw $a2, 0x40($sp)
6:
    lw $v0, 0x0($v1)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lbu $t7, 0x6($t2)
    lui $t4, 0xF548                      # 0xF5480000
    addiu $t8, $t7, -0x1
    andi $t9, $t8, 0xFFF
    or $t6, $t9, $at
    sw $t6, 0x0($v0)
    lw $t8, 0x40($sp)
    lw $t7, 0x0($t2)
    lui $at, 0x700                       # 0x07000000
    addu $t9, $t7, $t8
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lbu $t7, 0x6($t2)
    nop
    addiu $t8, $t7, 0x8
    sra $t9, $t8, 3
    andi $t6, $t9, 0x1FF
    sll $t7, $t6, 9
    lui $t9, 0x708                       # 0x07080200
    ori $t9, $t9, 0x200
    or $t8, $t7, $t4
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF400                      # 0xF4000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    lbu $t6, 0x6($t2)
    nop
    sll $t7, $t6, 2
    andi $t8, $t7, 0xFFF
    lbu $t7, 0x7($t2)
    sll $t9, $t8, 12
    or $t6, $t9, $at
    sll $t8, $t7, 2
    andi $t9, $t8, 0xFFF
    or $t7, $t6, $t9
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xE400                      # 0xE4000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lbu $t7, 0x6($t2)
    nop
    addiu $t8, $t7, 0x8
    sra $t6, $t8, 3
    andi $t9, $t6, 0x1FF
    sll $t7, $t9, 9
    lui $t6, 0x8                         # 0x00080200
    ori $t6, $t6, 0x200
    or $t8, $t7, $t4
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF200                      # 0xF2000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lbu $t8, 0x6($t2)
    nop
    sll $t6, $t8, 2
    lbu $t8, 0x7($t2)
    andi $t9, $t6, 0xFFF
    sll $t7, $t9, 12
    sll $t6, $t8, 2
    andi $t9, $t6, 0xFFF
    or $t8, $t7, $t9
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t7, 0x0($v0)
    lhu $t9, 0x4($t2)
    lw $t6, 0x2C($sp)
    sll $t8, $t9, 5
    addu $t7, $t8, $t6
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE800                      # 0xE8000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF500                      # 0xF5000100
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0x100
    lui $t9, 0x700                       # 0x07000000
    sw $t9, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x73F                       # 0x073FC000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0xC000
    lui $t9, 0xF000                      # 0xF0000000
    sw $t9, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    sll $t8, $s1, 2
    andi $t6, $t8, 0xFFF
    sll $t7, $t6, 12
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sll $t8, $s2, 2
    andi $t6, $t8, 0xFFF
    or $t9, $t7, $at
    or $t7, $t9, $t6
    sll $t8, $t5, 2
    andi $t9, $t8, 0xFFF
    sw $t7, 0x0($v0)
    sll $t7, $s0, 2
    andi $t8, $t7, 0xFFF
    sll $t6, $t9, 12
    or $t9, $t6, $t8
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xB400                      # 0xB4000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t8, 0x14($sp)
    lw $t7, 0x18($sp)
    sll $t9, $t8, 5
    sll $t6, $t7, 21
    andi $t7, $t9, 0xFFFF
    or $t8, $t6, $t7
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x400                       # 0x04000400
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0x400
    lui $t6, 0xB300                      # 0xB3000000
    sw $t6, 0x0($v0)
    sw $t7, 0x4($v0)
7:
    lw $s0, 0x4($sp)
    lw $s1, 0x8($sp)
    lw $s2, 0xC($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80046D68 SpriteDrawRecoloured
# WHAT IT DOES: Draws a sprite of 16 colours in any palette of its sheet.
# HOW: As SpriteDraw, with the palette's number from the caller.
# Entry: the place from the view's middle, the sheet, the sprite, the palette. Exit: nothing.
.section .text.SpriteDrawRecoloured, "ax", @progbits
.globl SpriteDrawRecoloured
SpriteDrawRecoloured:
    addiu $sp, $sp, -0x38
    sw $s2, 0xC($sp)
    sw $s1, 0x8($sp)
    sw $s0, 0x4($sp)
    sw $a0, 0x38($sp)
    sw $a1, 0x3C($sp)
    sw $a3, 0x44($sp)
    lw $t7, 0x4($a2)
    sll $t6, $a0, 16
    sll $t8, $a1, 16
    sra $a1, $t8, 16
    sra $a0, $t6, 16
    andi $t6, $a3, 0xFFFF
    sll $t8, $t7, 3
    move $a3, $t6
    addu $t9, $t8, $a2
    addiu $t6, $t9, 0x8
    sw $t6, 0x2C($sp)
    lui $t0, %hi(view_width)
    lh $t0, %lo(view_width)($t0)
    lui $v0, %hi(view_middle_x)
    sll $t7, $a3, 3
    lh $v0, %lo(view_middle_x)($v0)
    addu $t2, $a2, $t7
    lui $v1, %hi(view_middle_y)
    lh $v1, %lo(view_middle_y)($v1)
    lbu $t8, 0xE($t2)
    lbu $t9, 0xF($t2)
    addu $t5, $a0, $v0
    addu $s0, $a1, $v1
    addiu $t2, $t2, 0x8
    sw $zero, 0x18($sp)
    sw $zero, 0x14($sp)
    addu $s1, $t8, $t5
    addu $s2, $t9, $s0
    bgez $t0, 1f
     sra $t6, $t0, 1
    addiu $at, $t0, 0x1
    sra $t6, $at, 1
1:
    addu $t1, $v0, $t6
    slt $at, $t5, $t1
    beq $at, $zero, 7f
     move $t0, $t6
    lui $a0, %hi(view_height)
    lh $a0, %lo(view_height)($a0)
    subu $a3, $v0, $t0
    bgez $a0, 2f
     sra $t7, $a0, 1
    addiu $at, $a0, 0x1
    sra $t7, $at, 1
2:
    addu $a1, $v1, $t7
    slt $at, $s0, $a1
    beq $at, $zero, 7f
     slt $at, $s1, $a3
    bne $at, $zero, 7f
     subu $v0, $v1, $t7
    slt $at, $s2, $v0
    bne $at, $zero, 7f
     lui $v1, %hi(gfx_next)
    slt $at, $t5, $a3
    beq $at, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    subu $t8, $a3, $t5
    sw $t8, 0x18($sp)
    move $t5, $a3
3:
    slt $at, $s0, $v0
    beq $at, $zero, 4f
     subu $t9, $v0, $s0
    sw $t9, 0x14($sp)
    move $s0, $v0
4:
    slt $at, $s1, $t1
    bne $at, $zero, 5f
     slt $at, $s2, $a1
    move $s1, $t1
    slt $at, $s2, $a1
5:
    bne $at, $zero, 6f
     sw $a2, 0x40($sp)
    move $s2, $a1
    sw $a2, 0x40($sp)
6:
    lw $v0, 0x0($v1)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lbu $t7, 0x6($t2)
    nop
    sra $t8, $t7, 1
    addiu $t9, $t8, -0x1
    andi $t6, $t9, 0xFFF
    or $t7, $t6, $at
    sw $t7, 0x0($v0)
    lw $t9, 0x40($sp)
    lw $t8, 0x0($t2)
    lui $at, 0xF548                      # 0xF5480000
    addu $t6, $t8, $t9
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lbu $t8, 0x6($t2)
    nop
    addiu $t9, $t8, 0x1
    sra $t6, $t9, 1
    addiu $t7, $t6, 0x7
    sra $t8, $t7, 3
    andi $t9, $t8, 0x1FF
    sll $t6, $t9, 9
    lui $t8, 0x708                       # 0x07080200
    ori $t8, $t8, 0x200
    or $t7, $t6, $at
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF400                      # 0xF4000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lbu $t9, 0x6($t2)
    lui $at, 0x700                       # 0x07000000
    sll $t6, $t9, 1
    andi $t7, $t6, 0xFFF
    lbu $t6, 0x7($t2)
    sll $t8, $t7, 12
    or $t9, $t8, $at
    sll $t7, $t6, 2
    andi $t8, $t7, 0xFFF
    or $t6, $t9, $t8
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t6, 0x6($t2)
    nop
    addiu $t7, $t6, 0x1
    sra $t9, $t7, 1
    addiu $t8, $t9, 0x7
    sra $t6, $t8, 3
    andi $t7, $t6, 0x1FF
    sll $t9, $t7, 9
    lui $t6, 0x8                         # 0x00080200
    ori $t6, $t6, 0x200
    or $t8, $t9, $at
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF200                      # 0xF2000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t9, 0x0($v0)
    lbu $t8, 0x6($t2)
    lui $at, 0xE400                      # 0xE4000000
    sll $t6, $t8, 2
    lbu $t8, 0x7($t2)
    andi $t7, $t6, 0xFFF
    sll $t9, $t7, 12
    sll $t6, $t8, 2
    andi $t7, $t6, 0xFFF
    or $t8, $t9, $t7
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lhu $t7, 0x4A($sp)
    lw $t6, 0x2C($sp)
    sll $t8, $t7, 5
    addu $t9, $t8, $t6
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE800                      # 0xE8000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF500                      # 0xF5000100
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x100
    lui $t7, 0x700                       # 0x07000000
    sw $t7, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0xC000
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    sll $t8, $s1, 2
    andi $t6, $t8, 0xFFF
    sll $t9, $t6, 12
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sll $t8, $s2, 2
    andi $t6, $t8, 0xFFF
    or $t7, $t9, $at
    or $t9, $t7, $t6
    sll $t8, $t5, 2
    andi $t7, $t8, 0xFFF
    sw $t9, 0x0($v0)
    sll $t9, $s0, 2
    andi $t8, $t9, 0xFFF
    sll $t6, $t7, 12
    or $t7, $t6, $t8
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xB400                      # 0xB4000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t8, 0x14($sp)
    lw $t9, 0x18($sp)
    sll $t7, $t8, 5
    sll $t6, $t9, 21
    andi $t9, $t7, 0xFFFF
    or $t8, $t6, $t9
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x400                       # 0x04000400
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t9, $t9, 0x400
    lui $t6, 0xB300                      # 0xB3000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
7:
    lw $s0, 0x4($sp)
    lw $s1, 0x8($sp)
    lw $s2, 0xC($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80047174 SpriteDrawShrunk
# WHAT IT DOES: Draws a sprite at a half, a quarter and so on of its size, about its
#   middle.
# HOW: The texture's step is shifted up as the size is shifted down, and the
#   texels are averaged while it is drawn. The scale is unsigned, so the test
#   for a negative one never holds.
# Entry: the place from the view's middle, the sheet, the sprite, the power of two
#   it is shrunk by. Exit: nothing.
.section .text.SpriteDrawShrunk, "ax", @progbits
.globl SpriteDrawShrunk
SpriteDrawShrunk:
    addiu $sp, $sp, -0x88
    lhu $t1, 0x9A($sp)
    sw $s0, 0x4($sp)
    sw $a0, 0x88($sp)
    sw $a1, 0x8C($sp)
    sw $a2, 0x90($sp)
    bltz $t1, 9f
     sw $a3, 0x94($sp)
    lw $t6, 0x4($a2)
    move $t4, $a2
    sll $t7, $t6, 3
    addu $t8, $t7, $a2
    addiu $t9, $t8, 0x8
    lhu $t8, 0x96($sp)
    sw $t9, 0x7C($sp)
    sll $t9, $t8, 3
    lui $a2, %hi(view_middle_x)
    addu $t3, $t4, $t9
    lh $a2, %lo(view_middle_x)($a2)
    lh $t6, 0x8A($sp)
    lbu $v0, 0xE($t3)
    lui $a3, %hi(view_middle_y)
    lh $a3, %lo(view_middle_y)($a3)
    lh $t7, 0x8E($sp)
    lbu $a0, 0xF($t3)
    addu $t5, $t6, $a2
    srav $v1, $v0, $t1
    subu $t6, $v0, $v1
    addu $s0, $t7, $a3
    srav $a1, $a0, $t1
    subu $t8, $a0, $a1
    lui $t0, %hi(view_width)
    lh $t0, %lo(view_width)($t0)
    addiu $t3, $t3, 0x8
    bgez $t6, 1f
     sra $t7, $t6, 1
    addiu $at, $t6, 0x1
    sra $t7, $at, 1
1:
    addu $t5, $t7, $t5
    bgez $t8, 2f
     sra $t9, $t8, 1
    addiu $at, $t8, 0x1
    sra $t9, $at, 1
2:
    addu $s0, $t9, $s0
    addu $t6, $v1, $t5
    addu $t7, $a1, $s0
    sw $t6, 0x70($sp)
    sw $t7, 0x6C($sp)
    sw $zero, 0x68($sp)
    sw $zero, 0x64($sp)
    bgez $t0, 3f
     sra $t8, $t0, 1
    addiu $at, $t0, 0x1
    sra $t8, $at, 1
3:
    addu $t2, $a2, $t8
    slt $at, $t5, $t2
    beq $at, $zero, 9f
     move $t0, $t8
    lui $v0, %hi(view_height)
    lh $v0, %lo(view_height)($v0)
    sw $t1, 0x8($sp)
    bgez $v0, 4f
     sra $t9, $v0, 1
    addiu $at, $v0, 0x1
    sra $t9, $at, 1
4:
    addu $v1, $a3, $t9
    slt $at, $s0, $v1
    beq $at, $zero, 9f
     nop
    lw $t1, 0x70($sp)
    subu $a0, $a2, $t0
    slt $at, $t1, $a0
    bne $at, $zero, 9f
     nop
    lw $a2, 0x6C($sp)
    subu $a1, $a3, $t9
    slt $at, $a2, $a1
    bne $at, $zero, 9f
     lui $t4, 0xE700                      # 0xE7000000
    slt $at, $t5, $a0
    beq $at, $zero, 5f
     subu $t6, $a0, $t5
    sw $t6, 0x68($sp)
    move $t5, $a0
5:
    slt $at, $s0, $a1
    beq $at, $zero, 6f
     lui $t6, 0xBA00                      # 0xBA000000
    subu $t7, $a1, $s0
    sw $t7, 0x64($sp)
    move $s0, $a1
6:
    slt $at, $t1, $t2
    bne $at, $zero, 7f
     slt $at, $a2, $v1
    sw $t2, 0x70($sp)
    slt $at, $a2, $v1
7:
    bne $at, $zero, 8f
     nop
    sw $v1, 0x6C($sp)
8:
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0xC02
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t4, 0x0($v0)
    lw $v0, 0x0($v1)
    li $t7, 0x3000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t9, 0x6($t3)
    nop
    sra $t6, $t9, 1
    addiu $t7, $t6, -0x1
    andi $t8, $t7, 0xFFF
    or $t9, $t8, $at
    sw $t9, 0x0($v0)
    lw $t7, 0x90($sp)
    lw $t6, 0x0($t3)
    lui $at, 0xF548                      # 0xF5480000
    addu $t8, $t6, $t7
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lbu $t6, 0x6($t3)
    nop
    addiu $t7, $t6, 0x1
    sra $t8, $t7, 1
    addiu $t9, $t8, 0x7
    sra $t6, $t9, 3
    andi $t7, $t6, 0x1FF
    sll $t8, $t7, 9
    lui $t6, 0x708                       # 0x07080200
    ori $t6, $t6, 0x200
    or $t9, $t8, $at
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE600                      # 0xE6000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF400                      # 0xF4000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x0($v0)
    lbu $t7, 0x6($t3)
    lui $at, 0x700                       # 0x07000000
    sll $t8, $t7, 1
    andi $t9, $t8, 0xFFF
    lbu $t8, 0x7($t3)
    sll $t6, $t9, 12
    or $t7, $t6, $at
    sll $t9, $t8, 2
    andi $t6, $t9, 0xFFF
    or $t8, $t7, $t6
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t4, 0x0($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lbu $t6, 0x6($t3)
    nop
    addiu $t8, $t6, 0x1
    sra $t9, $t8, 1
    addiu $t7, $t9, 0x7
    sra $t6, $t7, 3
    andi $t8, $t6, 0x1FF
    sll $t9, $t8, 9
    lui $t6, 0x8                         # 0x00080200
    ori $t6, $t6, 0x200
    or $t7, $t9, $at
    sw $t7, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF200                      # 0xF2000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    lbu $t7, 0x6($t3)
    lui $at, 0xE400                      # 0xE4000000
    sll $t6, $t7, 2
    lbu $t7, 0x7($t3)
    andi $t8, $t6, 0xFFF
    sll $t9, $t8, 12
    sll $t6, $t7, 2
    andi $t8, $t6, 0xFFF
    or $t7, $t9, $t8
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lhu $t8, 0x4($t3)
    lw $t6, 0x7C($sp)
    sll $t7, $t8, 5
    addu $t9, $t7, $t6
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE800                      # 0xE8000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF500                      # 0xF5000100
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x100
    lui $t8, 0x700                       # 0x07000000
    sw $t8, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x703                       # 0x0703C000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0xC000
    lui $t8, 0xF000                      # 0xF0000000
    sw $t8, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $v0, 0x24($sp)
    sw $t4, 0x0($v0)
    lw $t8, 0x24($sp)
    nop
    sw $zero, 0x4($t8)
    lw $t6, 0x70($sp)
    lw $v0, 0x0($v1)
    sll $t9, $t6, 2
    andi $t8, $t9, 0xFFF
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lw $t9, 0x6C($sp)
    sll $t7, $t8, 12
    or $t6, $t7, $at
    sll $t8, $t9, 2
    andi $t7, $t8, 0xFFF
    or $t9, $t6, $t7
    sll $t8, $t5, 2
    andi $t6, $t8, 0xFFF
    sw $t9, 0x0($v0)
    sll $t9, $s0, 2
    andi $t8, $t9, 0xFFF
    sll $t7, $t6, 12
    or $t6, $t7, $t8
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xB400                      # 0xB4000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x68($sp)
    nop
    sll $t6, $t8, 5
    addiu $t7, $t6, 0x10
    lw $t6, 0x64($sp)
    sll $t8, $t7, 16
    sll $t9, $t6, 5
    addiu $t7, $t9, 0x10
    andi $t6, $t7, 0xFFFF
    or $t9, $t8, $t6
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xB300                      # 0xB3000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t6, 0x8($sp)
    li $t7, 0x1
    addiu $t9, $t6, 0xA
    sllv $a3, $t7, $t9
    andi $t8, $a3, 0xFFFF
    sll $t6, $t8, 16
    or $t7, $t6, $t8
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xBA00                      # 0xBA000C02
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t4, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0xC02
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t4, 0x0($v0)
9:
    lw $s0, 0x4($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 8004767C SpriteDrawShrunkRecoloured
# WHAT IT DOES: Draws a sprite shrunk, in any palette of its sheet.
# HOW: As SpriteDrawShrunk, with the palette's number from the caller.
# Entry: the place from the view's middle, the sheet, the sprite, the palette, the
#   power of two it is shrunk by. Exit: nothing.
.section .text.SpriteDrawShrunkRecoloured, "ax", @progbits
.globl SpriteDrawShrunkRecoloured
SpriteDrawShrunkRecoloured:
    addiu $sp, $sp, -0x88
    lhu $t1, 0x9E($sp)
    sw $s0, 0x4($sp)
    sw $a0, 0x88($sp)
    sw $a1, 0x8C($sp)
    sw $a2, 0x90($sp)
    bltz $t1, 9f
     sw $a3, 0x94($sp)
    lw $t6, 0x4($a2)
    move $t4, $a2
    sll $t7, $t6, 3
    addu $t8, $t7, $a2
    addiu $t9, $t8, 0x8
    lhu $t8, 0x96($sp)
    sw $t9, 0x7C($sp)
    sll $t9, $t8, 3
    lui $a2, %hi(view_middle_x)
    addu $t3, $t4, $t9
    lh $a2, %lo(view_middle_x)($a2)
    lh $t6, 0x8A($sp)
    lbu $v0, 0xE($t3)
    lui $a3, %hi(view_middle_y)
    lh $a3, %lo(view_middle_y)($a3)
    lh $t7, 0x8E($sp)
    lbu $a0, 0xF($t3)
    addu $t5, $t6, $a2
    srav $v1, $v0, $t1
    subu $t6, $v0, $v1
    addu $s0, $t7, $a3
    srav $a1, $a0, $t1
    subu $t8, $a0, $a1
    lui $t0, %hi(view_width)
    lh $t0, %lo(view_width)($t0)
    addiu $t3, $t3, 0x8
    bgez $t6, 1f
     sra $t7, $t6, 1
    addiu $at, $t6, 0x1
    sra $t7, $at, 1
1:
    addu $t5, $t7, $t5
    bgez $t8, 2f
     sra $t9, $t8, 1
    addiu $at, $t8, 0x1
    sra $t9, $at, 1
2:
    addu $s0, $t9, $s0
    addu $t6, $v1, $t5
    addu $t7, $a1, $s0
    sw $t6, 0x70($sp)
    sw $t7, 0x6C($sp)
    sw $zero, 0x68($sp)
    sw $zero, 0x64($sp)
    bgez $t0, 3f
     sra $t8, $t0, 1
    addiu $at, $t0, 0x1
    sra $t8, $at, 1
3:
    addu $t2, $a2, $t8
    slt $at, $t5, $t2
    beq $at, $zero, 9f
     move $t0, $t8
    lui $v0, %hi(view_height)
    lh $v0, %lo(view_height)($v0)
    sw $t1, 0x8($sp)
    bgez $v0, 4f
     sra $t9, $v0, 1
    addiu $at, $v0, 0x1
    sra $t9, $at, 1
4:
    addu $v1, $a3, $t9
    slt $at, $s0, $v1
    beq $at, $zero, 9f
     nop
    lw $t1, 0x70($sp)
    subu $a0, $a2, $t0
    slt $at, $t1, $a0
    bne $at, $zero, 9f
     nop
    lw $a2, 0x6C($sp)
    subu $a1, $a3, $t9
    slt $at, $a2, $a1
    bne $at, $zero, 9f
     lui $t4, 0xE700                      # 0xE7000000
    slt $at, $t5, $a0
    beq $at, $zero, 5f
     subu $t6, $a0, $t5
    sw $t6, 0x68($sp)
    move $t5, $a0
5:
    slt $at, $s0, $a1
    beq $at, $zero, 6f
     lui $t6, 0xBA00                      # 0xBA000000
    subu $t7, $a1, $s0
    sw $t7, 0x64($sp)
    move $s0, $a1
6:
    slt $at, $t1, $t2
    bne $at, $zero, 7f
     slt $at, $a2, $v1
    sw $t2, 0x70($sp)
    slt $at, $a2, $v1
7:
    bne $at, $zero, 8f
     nop
    sw $v1, 0x6C($sp)
8:
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0xC02
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t4, 0x0($v0)
    lw $v0, 0x0($v1)
    li $t7, 0x3000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xFD48                      # 0xFD480000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t9, 0x6($t3)
    nop
    sra $t6, $t9, 1
    addiu $t7, $t6, -0x1
    andi $t8, $t7, 0xFFF
    or $t9, $t8, $at
    sw $t9, 0x0($v0)
    lw $t7, 0x90($sp)
    lw $t6, 0x0($t3)
    lui $at, 0xF548                      # 0xF5480000
    addu $t8, $t6, $t7
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lbu $t6, 0x6($t3)
    nop
    addiu $t7, $t6, 0x1
    sra $t8, $t7, 1
    addiu $t9, $t8, 0x7
    sra $t6, $t9, 3
    andi $t7, $t6, 0x1FF
    sll $t8, $t7, 9
    lui $t6, 0x708                       # 0x07080200
    ori $t6, $t6, 0x200
    or $t9, $t8, $at
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE600                      # 0xE6000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF400                      # 0xF4000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x0($v0)
    lbu $t7, 0x6($t3)
    lui $at, 0x700                       # 0x07000000
    sll $t8, $t7, 1
    andi $t9, $t8, 0xFFF
    lbu $t8, 0x7($t3)
    sll $t6, $t9, 12
    or $t7, $t6, $at
    sll $t9, $t8, 2
    andi $t6, $t9, 0xFFF
    or $t8, $t7, $t6
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xF540                      # 0xF5400000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t4, 0x0($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lbu $t6, 0x6($t3)
    nop
    addiu $t8, $t6, 0x1
    sra $t9, $t8, 1
    addiu $t7, $t9, 0x7
    sra $t6, $t7, 3
    andi $t8, $t6, 0x1FF
    sll $t9, $t8, 9
    lui $t6, 0x8                         # 0x00080200
    ori $t6, $t6, 0x200
    or $t7, $t9, $at
    sw $t7, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF200                      # 0xF2000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    lbu $t7, 0x6($t3)
    lui $at, 0xE400                      # 0xE4000000
    sll $t6, $t7, 2
    lbu $t7, 0x7($t3)
    andi $t8, $t6, 0xFFF
    sll $t9, $t8, 12
    sll $t6, $t7, 2
    andi $t8, $t6, 0xFFF
    or $t7, $t9, $t8
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lhu $t8, 0x9A($sp)
    lw $t6, 0x7C($sp)
    sll $t7, $t8, 5
    addu $t9, $t7, $t6
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE800                      # 0xE8000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF500                      # 0xF5000100
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x100
    lui $t8, 0x700                       # 0x07000000
    sw $t8, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x703                       # 0x0703C000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0xC000
    lui $t8, 0xF000                      # 0xF0000000
    sw $t8, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $v0, 0x24($sp)
    sw $t4, 0x0($v0)
    lw $t8, 0x24($sp)
    nop
    sw $zero, 0x4($t8)
    lw $t6, 0x70($sp)
    lw $v0, 0x0($v1)
    sll $t9, $t6, 2
    andi $t8, $t9, 0xFFF
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lw $t9, 0x6C($sp)
    sll $t7, $t8, 12
    or $t6, $t7, $at
    sll $t8, $t9, 2
    andi $t7, $t8, 0xFFF
    or $t9, $t6, $t7
    sll $t8, $t5, 2
    andi $t6, $t8, 0xFFF
    sw $t9, 0x0($v0)
    sll $t9, $s0, 2
    andi $t8, $t9, 0xFFF
    sll $t7, $t6, 12
    or $t6, $t7, $t8
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xB400                      # 0xB4000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x68($sp)
    nop
    sll $t6, $t8, 5
    addiu $t7, $t6, 0x10
    lw $t6, 0x64($sp)
    sll $t8, $t7, 16
    sll $t9, $t6, 5
    addiu $t7, $t9, 0x10
    andi $t6, $t7, 0xFFFF
    or $t9, $t8, $t6
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xB300                      # 0xB3000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t6, 0x8($sp)
    li $t7, 0x1
    addiu $t9, $t6, 0xA
    sllv $a3, $t7, $t9
    andi $t8, $a3, 0xFFFF
    sll $t6, $t8, 16
    or $t7, $t6, $t8
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xBA00                      # 0xBA000C02
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t4, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0xC02
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t4, 0x0($v0)
9:
    lw $s0, 0x4($sp)
    jr $ra
     addiu $sp, $sp, 0x88
