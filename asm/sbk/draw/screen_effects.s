# A plain rectangle, the darkness of the picture, and one picture turning
# into another.

.set noreorder
.set noat
.set nomacro

# @routine 80013DFC ScreenFillRectangle
# WHAT IT DOES: Fills a rectangle of the screen with one colour. Nothing is
#   known to reach it.
# HOW: Only when all four edges lie on the screen; it does not cut it.
# Entry: the edges in pixels, both corners included, and red, green and blue,
#   0 to 255. Exit: nothing.
.section .text.ScreenFillRectangle, "ax", @progbits
.globl ScreenFillRectangle
ScreenFillRectangle:
    sw $a0, 0x0($sp)
    sll $t6, $a0, 16
    sw $a1, 0x4($sp)
    sll $t8, $a1, 16
    sra $a1, $t8, 16
    sra $a0, $t6, 16
    sll $t6, $a2, 16
    sll $t8, $a3, 16
    sra $t9, $t8, 16
    sra $t7, $t6, 16
    sw $a2, 0x8($sp)
    sw $a3, 0xC($sp)
    move $a3, $t9
    bltz $a0, 1f
     move $a2, $t7
    slti $at, $a0, 0x141
    beq $at, $zero, 1f
     nop
    bltz $t7, 1f
     slti $at, $t7, 0x141
    beq $at, $zero, 1f
     nop
    bltz $a1, 1f
     slti $at, $a1, 0xF1
    beq $at, $zero, 1f
     nop
    bltz $t9, 1f
     slti $at, $t9, 0xF1
    beq $at, $zero, 1f
     lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xBA00                      # 0xBA001402
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0x1402
    lui $t6, 0x30                        # 0x00300000
    sw $t6, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xB900                      # 0xB900031D
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x31D
    sw $t8, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF700                      # 0xF7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x0($v0)
    lh $t7, 0x12($sp)
    lh $t6, 0x16($sp)
    sll $t8, $t7, 8
    andi $t9, $t8, 0xF800
    sll $t7, $t6, 3
    andi $t8, $t7, 0x7C0
    lh $t7, 0x1A($sp)
    or $t6, $t9, $t8
    sra $t9, $t7, 2
    andi $t8, $t9, 0x3E
    or $t4, $t6, $t8
    ori $t7, $t4, 0x1
    sll $t9, $t7, 16
    or $t6, $t9, $t7
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    andi $t7, $a2, 0x3FF
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sll $t9, $t7, 14
    andi $t8, $a3, 0x3FF
    lui $at, 0xF600                      # 0xF6000000
    or $t6, $t9, $at
    sll $t7, $t8, 2
    or $t9, $t6, $t7
    andi $t7, $a1, 0x3FF
    andi $t8, $a0, 0x3FF
    sw $t9, 0x0($v0)
    sll $t9, $t7, 2
    sll $t6, $t8, 14
    or $t8, $t6, $t9
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, %hi(flat_dl)
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    addiu $t9, $t9, %lo(flat_dl)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
1:
    jr $ra
     nop

# @routine 80013F88 ScreenDarkStep
# WHAT IT DOES: Takes the picture's darkness one step up or down.
# HOW: Held between 0 and 255.
# Entry: the darkness now, the step, 1 to darken and 0 to clear.
#   Exit: the new darkness, also in screen_dark.
.section .text.ScreenDarkStep, "ax", @progbits
.globl ScreenDarkStep
ScreenDarkStep:
    sll $t6, $a1, 16
    sra $t7, $t6, 16
    sw $a1, 0x4($sp)
    sw $a2, 0x8($sp)
    andi $t8, $a2, 0xFF
    move $a2, $t8
    bne $t8, $zero, 1f
     move $a1, $t7
    subu $t9, $zero, $t7
    sll $t0, $t9, 16
    sra $a1, $t0, 16
1:
    beq $a2, $zero, 2f
     addu $a0, $a0, $a1
    slti $at, $a0, 0x100
    bne $at, $zero, 3f
     nop
    b 3f
     li $a0, 0xFF
2:
    bgez $a0, 3f
     nop
    move $a0, $zero
3:
    lui $at, %hi(screen_dark)
    sh $a0, %lo(screen_dark)($at)
    jr $ra
     move $v0, $a0

# @routine 80013FEC PictureCrossfadeDraw
# WHAT IT DOES: Draws one picture of a sheet part of the way to another.
#   Nothing is known to reach it.
# HOW: Both are loaded side by side and mixed by the combiner in two cycles.
#   The rectangle has the first one's size, the palette is the second one's,
#   256 colours.
# Entry: x and y from the middle of the view, the sheet, the two pictures, how
#   far, 0 for the first and 255 for the second. Exit: nothing.
.section .text.PictureCrossfadeDraw, "ax", @progbits
.globl PictureCrossfadeDraw
PictureCrossfadeDraw:
    addiu $sp, $sp, -0x90
    sw $s2, 0xC($sp)
    sw $s1, 0x8($sp)
    sw $s0, 0x4($sp)
    sw $a0, 0x90($sp)
    sw $a1, 0x94($sp)
    sw $a3, 0x9C($sp)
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
    addu $t3, $a2, $t7
    lui $v0, %hi(view_middle_x)
    lh $v0, %lo(view_middle_x)($v0)
    sw $t6, 0x84($sp)
    lbu $t1, 0xE($t3)
    lui $t0, %hi(view_width)
    lh $t0, %lo(view_width)($t0)
    addu $s1, $a0, $v0
    lui $v1, %hi(view_middle_y)
    addu $t8, $s1, $t1
    lh $v1, %lo(view_middle_y)($v1)
    sw $t8, 0x64($sp)
    lbu $t9, 0xF($t3)
    addu $s2, $a1, $v1
    addu $t6, $t9, $s2
    move $s0, $a2
    addiu $t3, $t3, 0x8
    sw $t6, 0x60($sp)
    move $t1, $zero
    sw $zero, 0x58($sp)
    bgez $t0, 1f
     sra $t7, $t0, 1
    addiu $at, $t0, 0x1
    sra $t7, $at, 1
1:
    addu $t2, $v0, $t7
    slt $at, $s1, $t2
    beq $at, $zero, 7f
     move $t0, $t7
    lui $a0, %hi(view_height)
    lh $a0, %lo(view_height)($a0)
    lw $a3, 0x64($sp)
    bgez $a0, 2f
     sra $t8, $a0, 1
    addiu $at, $a0, 0x1
    sra $t8, $at, 1
2:
    addu $a1, $v1, $t8
    slt $at, $s2, $a1
    beq $at, $zero, 7f
     subu $a2, $v0, $t0
    slt $at, $a3, $a2
    bne $at, $zero, 7f
     sw $t1, 0x5C($sp)
    lw $t0, 0x60($sp)
    subu $v0, $v1, $t8
    slt $at, $t0, $v0
    bne $at, $zero, 7f
     lui $v1, %hi(gfx_next)
    slt $at, $s1, $a2
    beq $at, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    subu $t9, $a2, $s1
    sw $t9, 0x5C($sp)
    move $s1, $a2
3:
    slt $at, $s2, $v0
    beq $at, $zero, 4f
     subu $t6, $v0, $s2
    sw $t6, 0x58($sp)
    move $s2, $v0
4:
    slt $at, $a3, $t2
    bne $at, $zero, 5f
     lui $t6, 0xE700                      # 0xE7000000
    addiu $t7, $t2, -0x1
    sw $t7, 0x64($sp)
5:
    slt $at, $t0, $a1
    bne $at, $zero, 6f
     addiu $t8, $a1, -0x1
    sw $t8, 0x60($sp)
6:
    lw $v0, 0x0($v1)
    lui $t8, 0xBA00                      # 0xBA000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x10                        # 0x00100000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x1402
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xBA00                      # 0xBA001001
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0x1001
    sw $t7, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFA00                      # 0xFA000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    lbu $t7, 0xA7($sp)
    lui $t9, 0xFC25                      # 0xFC2527FF
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x1FFC                      # 0x1FFC9238
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0x9238
    ori $t9, $t9, 0x27FF
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $at, 0xFD08                      # 0xFD080000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lbu $t8, 0x6($t3)
    lui $t4, 0x700                       # 0x07000000
    addiu $t9, $t8, -0x1
    andi $t6, $t9, 0xFFF
    or $t7, $t6, $at
    sw $t7, 0x0($v0)
    lw $t8, 0x0($t3)
    lui $at, 0xF508                      # 0xF5080000
    addu $t9, $t8, $s0
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t5, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lbu $t7, 0x6($t3)
    sw $t4, 0x4($v0)
    addiu $t8, $t7, 0x8
    sra $t9, $t8, 3
    andi $t6, $t9, 0x1FF
    sll $t7, $t6, 9
    or $t8, $t7, $at
    sw $t8, 0x0($v0)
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
    lbu $t9, 0x6($t3)
    nop
    sll $t6, $t9, 2
    andi $t7, $t6, 0xFFF
    lbu $t6, 0x7($t3)
    sll $t8, $t7, 12
    or $t9, $t8, $t4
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
    nop
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t6, 0x6($t3)
    sw $zero, 0x4($v0)
    addiu $t7, $t6, 0x8
    sra $t9, $t7, 3
    andi $t8, $t9, 0x1FF
    sll $t6, $t8, 9
    or $t7, $t6, $at
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF200                      # 0xF2000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t8, 0x0($v0)
    lbu $t6, 0x6($t3)
    lui $at, 0xFD08                      # 0xFD080000
    sll $t7, $t6, 2
    lbu $t6, 0x7($t3)
    andi $t9, $t7, 0xFFF
    sll $t8, $t9, 12
    sll $t7, $t6, 2
    andi $t9, $t7, 0xFFF
    or $t6, $t8, $t9
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lhu $t8, 0xA2($sp)
    addiu $t7, $v0, 0x8
    sll $t9, $t8, 3
    addu $a0, $s0, $t9
    sw $t7, 0x0($v1)
    lbu $t6, 0xE($a0)
    lui $t3, 0x100                       # 0x01000000
    addiu $t7, $t6, -0x1
    andi $t8, $t7, 0xFFF
    or $t9, $t8, $at
    sw $t9, 0x0($v0)
    lw $t6, 0x8($a0)
    lui $at, 0xF508                      # 0xF5080000
    addu $t7, $t6, $s0
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    addiu $a0, $a0, 0x8
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lbu $t9, 0x6($a0)
    nop
    addiu $t6, $t9, 0x8
    sra $t7, $t6, 3
    andi $t8, $t7, 0x1FF
    sll $t9, $t8, 9
    or $t6, $t9, $at
    ori $t7, $t6, 0x100
    sw $t7, 0x0($v0)
    sw $v0, 0x14($sp)
    sw $t4, 0x4($v0)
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
    lbu $t9, 0x6($a0)
    nop
    sll $t6, $t9, 2
    andi $t7, $t6, 0xFFF
    lbu $t6, 0x7($a0)
    sll $t8, $t7, 12
    or $t9, $t8, $t4
    sll $t7, $t6, 2
    andi $t8, $t7, 0xFFF
    or $t6, $t9, $t8
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lbu $t8, 0x6($a0)
    sw $t3, 0x4($v0)
    addiu $t6, $t8, 0x8
    sra $t7, $t6, 3
    andi $t9, $t7, 0x1FF
    sll $t8, $t9, 9
    or $t6, $t8, $at
    ori $t7, $t6, 0x100
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF200                      # 0xF2000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t8, 0x0($v0)
    lbu $t6, 0x6($a0)
    lui $at, 0xE400                      # 0xE4000000
    sll $t7, $t6, 2
    andi $t9, $t7, 0xFFF
    lbu $t7, 0x7($a0)
    sll $t8, $t9, 12
    or $t6, $t8, $t3
    sll $t9, $t7, 2
    andi $t8, $t9, 0xFFF
    or $t7, $t6, $t8
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD10                      # 0xFD100000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x0($v0)
    lhu $t8, 0x4($a0)
    lw $t9, 0x84($sp)
    sll $t7, $t8, 5
    addu $t6, $t7, $t9
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE800                      # 0xE8000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF500                      # 0xF5000100
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t6, $t6, 0x100
    sw $t6, 0x0($v0)
    sw $t4, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x73F                       # 0x073FC000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0xC000
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    nop
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $t6, 0x64($sp)
    lw $t1, 0x0($v1)
    sll $t8, $t6, 2
    andi $t7, $t8, 0xFFF
    addiu $t9, $t1, 0x8
    sw $t9, 0x0($v1)
    sll $t9, $t7, 12
    lw $t8, 0x60($sp)
    or $t6, $t9, $at
    sll $t7, $t8, 2
    andi $t9, $t7, 0xFFF
    or $t8, $t6, $t9
    sll $t7, $s1, 2
    andi $t6, $t7, 0xFFF
    sw $t8, 0x0($t1)
    sll $t8, $s2, 2
    andi $t7, $t8, 0xFFF
    sll $t9, $t6, 12
    or $t6, $t9, $t7
    sw $t6, 0x4($t1)
    lw $v0, 0x0($v1)
    lui $t9, 0xB400                      # 0xB4000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    lw $t7, 0x58($sp)
    lw $t8, 0x5C($sp)
    sll $t6, $t7, 5
    sll $t9, $t8, 21
    andi $t8, $t6, 0xFFFF
    or $t7, $t9, $t8
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x400                       # 0x04000400
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t8, $t8, 0x400
    lui $t9, 0xB300                      # 0xB3000000
    sw $t9, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, %hi(flat_dl)
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    addiu $t9, $t9, %lo(flat_dl)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
7:
    lw $s0, 0x4($sp)
    lw $s1, 0x8($sp)
    lw $s2, 0xC($sp)
    jr $ra
     addiu $sp, $sp, 0x90
