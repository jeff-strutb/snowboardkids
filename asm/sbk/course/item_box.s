# The item boxes of a course: a box under a floating sign. A rider with 100
# coins who touches it gets something to use; the box flies to pieces, and
# a new one comes down after its sign.

.set noreorder
.set noat
.set nomacro

# @routine 80067830 ItemBoxDraw
# WHAT IT DOES: Draws a whole box: what floats in it, its sign, its sides
#   and its lid.
# HOW: The three matrices are made once a frame, at the first view that sees
#   the box. What floats inside has the box's turn at half the size and
#   bobs up and down with a sine of the frame counter.
# Entry: the object. Exit: nothing.
.section .text.ItemBoxDraw, "ax", @progbits
.globl ItemBoxDraw
ItemBoxDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x138
    sw $s0, 0x14($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    beq $t6, $zero, 1f
     sw $s1, 0x18($sp)
    li $t7, 0x1
    sh $t7, 0x1A($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x1C
    beq $v0, $zero, 15f
     lw $ra, 0x1C($sp)
    lh $t8, 0x1A($s0)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 11f
     addiu $t9, $t9, %lo(xform_identity)
    sh $zero, 0x1A($s0)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x114
    sw $at, 0x0($a0)
    lw $t7, 0x4($t9)
    nop
    sw $t7, 0x4($a0)
    lw $at, 0x8($t9)
    nop
    sw $at, 0x8($a0)
    lw $t7, 0xC($t9)
    nop
    sw $t7, 0xC($a0)
    lw $at, 0x10($t9)
    nop
    sw $at, 0x10($a0)
    lw $t7, 0x14($t9)
    nop
    sw $t7, 0x14($a0)
    lw $at, 0x18($t9)
    nop
    sw $at, 0x18($a0)
    lw $t7, 0x1C($t9)
    nop
    sw $t7, 0x1C($a0)
    lw $t8, 0x28($s0)
    nop
    sw $t8, 0x128($sp)
    lw $t6, 0x2C($s0)
    nop
    sw $t6, 0x12C($sp)
    lw $t9, 0x30($s0)
    jal MatrixMake
     sw $t9, 0x130($sp)
    sw $v0, 0x54($s0)
    addiu $a1, $s0, 0x34
    addiu $s1, $sp, 0x114
    move $a0, $a1
    jal MatrixMake
     sw $a1, 0x24($sp)
    lw $a1, 0x24($sp)
    sw $v0, 0x58($s0)
    lw $at, 0x0($a1)
    lui $a0, %hi(frame_counter)
    sw $at, 0x0($s1)
    lw $t8, 0x4($a1)
    nop
    sw $t8, 0x4($s1)
    lw $at, 0x8($a1)
    nop
    sw $at, 0x8($s1)
    lw $t8, 0xC($a1)
    nop
    sw $t8, 0xC($s1)
    lw $at, 0x10($a1)
    nop
    sw $at, 0x10($s1)
    lw $t8, 0x14($a1)
    nop
    sw $t8, 0x14($s1)
    lw $at, 0x18($a1)
    nop
    sw $at, 0x18($s1)
    lw $t8, 0x1C($a1)
    nop
    sw $t8, 0x1C($s1)
    lh $t6, 0x114($sp)
    lh $t7, 0x116($sp)
    bgez $t6, 2f
     sra $t9, $t6, 1
    addiu $at, $t6, 0x1
    sra $t9, $at, 1
2:
    lh $t6, 0x118($sp)
    sh $t9, 0x114($sp)
    bgez $t7, 3f
     sra $t8, $t7, 1
    addiu $at, $t7, 0x1
    sra $t8, $at, 1
3:
    lh $t7, 0x11A($sp)
    sh $t8, 0x116($sp)
    bgez $t6, 4f
     sra $t9, $t6, 1
    addiu $at, $t6, 0x1
    sra $t9, $at, 1
4:
    lh $t6, 0x11C($sp)
    sh $t9, 0x118($sp)
    bgez $t7, 5f
     sra $t8, $t7, 1
    addiu $at, $t7, 0x1
    sra $t8, $at, 1
5:
    lh $t7, 0x11E($sp)
    sh $t8, 0x11A($sp)
    bgez $t6, 6f
     sra $t9, $t6, 1
    addiu $at, $t6, 0x1
    sra $t9, $at, 1
6:
    lh $t6, 0x120($sp)
    sh $t9, 0x11C($sp)
    bgez $t7, 7f
     sra $t8, $t7, 1
    addiu $at, $t7, 0x1
    sra $t8, $at, 1
7:
    lh $t7, 0x122($sp)
    sh $t8, 0x11E($sp)
    bgez $t6, 8f
     sra $t9, $t6, 1
    addiu $at, $t6, 0x1
    sra $t9, $at, 1
8:
    lh $t6, 0x124($sp)
    lh $a0, %lo(frame_counter)($a0)
    sh $t9, 0x120($sp)
    bgez $t7, 9f
     sra $t8, $t7, 1
    addiu $at, $t7, 0x1
    sra $t8, $at, 1
9:
    sh $t8, 0x122($sp)
    sll $t7, $a0, 7
    andi $t8, $t7, 0xFFF
    bgez $t6, 10f
     sra $t9, $t6, 1
    addiu $at, $t6, 0x1
    sra $t9, $at, 1
10:
    sll $t6, $t8, 16
    sh $t9, 0x124($sp)
    jal Sine
     sra $a0, $t6, 16
    lw $t7, 0x12C($sp)
    sll $t8, $v0, 7
    lui $at, 0x30                        # 0x00300000
    addu $t6, $t7, $t8
    addu $t9, $t6, $at
    sw $t9, 0x12C($sp)
    jal MatrixMake
     move $a0, $s1
    sw $v0, 0x5C($s0)
11:
    lw $t7, 0x5C($s0)
    lui $a1, %hi(gfx_next)
    beq $t7, $zero, 14f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $s1, 0xE700                      # 0xE7000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $s1, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0xBC00                      # 0xBC000806
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    ori $t9, $t9, 0x806
    lui $a0, %hi(course_things_model_block)
    sw $t9, 0x0($v1)
    lh $a0, %lo(course_things_model_block)($a0)
    jal MemoryAddress
     sw $v1, 0x10C($sp)
    lw $a2, 0x10C($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t8, 0xBC00                      # 0xBC000C06
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t8, $t8, 0xC06
    lui $a0, %hi(course_things_pictures_block)
    sw $t8, 0x0($v1)
    lh $a0, %lo(course_things_pictures_block)($a0)
    jal MemoryAddress
     sw $v1, 0x108($sp)
    lw $a3, 0x108($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a3)
    lw $v1, 0x0($a1)
    lui $t9, 0x102                       # 0x01020040
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    ori $t9, $t9, 0x40
    sw $t9, 0x0($v1)
    lw $t7, 0x5C($s0)
    lui $t9, 0x200                       # 0x02000000
    sw $t7, 0x4($v1)
    lh $t8, 0x86($s0)
    lui $t6, 0x600                       # 0x06000000
    bne $t8, $zero, 12f
     lui $t5, 0xE600                      # 0xE6000000
    lw $v1, 0x0($a1)
    lui $t7, 0x200                       # 0x02000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    addiu $t7, $t7, 0x3A38
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v1)
    b 13f
     sw $t7, 0x4($v1)
12:
    lw $v1, 0x0($a1)
    addiu $t9, $t9, 0x3AB8
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $t9, 0x4($v1)
    sw $t6, 0x0($v1)
13:
    lw $v1, 0x0($a1)
    lui $t6, %hi(flat_drawing_begin)
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    addiu $t6, $t6, %lo(flat_drawing_begin)
    lui $t8, 0x600                       # 0x06000000
    sw $t8, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0xFD50                      # 0xFD500000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $t7, 0x0($v1)
    lw $t8, 0x64($s0)
    lui $t7, 0x708                       # 0x07080200
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a1)
    ori $t7, $t7, 0x200
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    lui $t9, 0xF550                      # 0xF5500000
    sw $t9, 0x0($v1)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0x70F                       # 0x070FF400
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $v1, 0x0($a1)
    ori $t7, $t7, 0xF400
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    lui $t9, 0xF300                      # 0xF3000000
    sw $t9, 0x0($v1)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0x8                         # 0x00080000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $s1, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0xF540                      # 0xF5400400
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    ori $t9, $t9, 0x400
    ori $t7, $t7, 0x200
    sw $t7, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0x7                         # 0x0007C07C
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    ori $t9, $t9, 0xC07C
    lui $t6, 0xF200                      # 0xF2000000
    sw $t6, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0xFD10                      # 0xFD100000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $t8, 0x0($v1)
    lw $t6, 0x68($s0)
    lui $t7, 0xE800                      # 0xE8000000
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0xF500                      # 0xF5000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0x700                       # 0x07000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    ori $t6, $t6, 0x100
    sw $t6, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $v1, 0x0($a1)
    ori $t9, $t9, 0xC000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x102                       # 0x01020040
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $s1, 0x0($v1)
    lw $v1, 0x0($a1)
    ori $t6, $t6, 0x40
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $t6, 0x0($v1)
    lw $t9, 0x54($s0)
    lui $t8, 0x100                       # 0x01000040
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    ori $t8, $t8, 0x40
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    lui $t6, %hi(billboard_mtx)
    sw $t8, 0x0($v1)
    lw $t6, %lo(billboard_mtx)($t6)
    lui $t8, %hi(item_box_corners)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0x400                       # 0x0400207F
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    ori $t7, $t7, 0x207F
    addiu $t8, $t8, %lo(item_box_corners)
    sw $t8, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0x6                         # 0x00060200
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    lui $t9, 0xB106                      # 0xB1060402
    ori $t9, $t9, 0x402
    ori $t7, $t7, 0x200
    sw $t7, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0xFD50                      # 0xFD500000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $t6, 0x0($v1)
    lw $t9, 0x74($s0)
    lui $t6, 0x708                       # 0x07080200
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    ori $t6, $t6, 0x200
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    lui $t8, 0xF550                      # 0xF5500000
    sw $t8, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x70F                       # 0x070FF400
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $v1, 0x0($a1)
    ori $t6, $t6, 0xF400
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    lui $t8, 0xF300                      # 0xF3000000
    sw $t8, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x8                         # 0x00080000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $s1, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0xF540                      # 0xF5400400
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t8, $t8, 0x400
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0x7                         # 0x0007C07C
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    ori $t8, $t8, 0xC07C
    lui $t7, 0xF200                      # 0xF2000000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $t9, 0x0($v1)
    lw $t7, 0x78($s0)
    lui $t6, 0xE800                      # 0xE8000000
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0xF500                      # 0xF5000100
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($a1)
    ori $t7, $t7, 0x100
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $t7, 0x0($v1)
    lui $t8, 0x700                       # 0x07000000
    sw $v1, 0x8C($sp)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x703                       # 0x0703C000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $v1, 0x0($a1)
    ori $t6, $t6, 0xC000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    lui $t8, 0xF000                      # 0xF0000000
    sw $t8, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0x102                       # 0x01020040
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $s1, 0x0($v1)
    lw $v1, 0x0($a1)
    ori $t8, $t8, 0x40
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $t8, 0x0($v1)
    lw $t6, 0x58($s0)
    lui $t8, %hi(D_800D9358)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0x400                       # 0x0400513F
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    ori $t7, $t7, 0x513F
    addiu $t8, $t8, %lo(D_800D9358)
    sw $t8, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $t1, 0x0($a1)
    lui $t9, 0xB106                      # 0xB1060402
    addiu $t6, $t1, 0x8
    sw $t6, 0x0($a1)
    ori $t9, $t9, 0x402
    sw $t9, 0x0($t1)
    lui $t7, 0x6                         # 0x00060200
    ori $t7, $t7, 0x200
    sw $t7, 0x4($t1)
    lw $v1, 0x0($a1)
    lui $t6, 0xB10E                      # 0xB10E0C0A
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    lui $t9, 0xE                         # 0x000E0A08
    ori $t9, $t9, 0xA08
    ori $t6, $t6, 0xC0A
    sw $t6, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x16                        # 0x00161210
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    lui $t8, 0xB116                      # 0xB1161412
    ori $t8, $t8, 0x1412
    ori $t6, $t6, 0x1210
    sw $t6, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0x1E                        # 0x001E1A18
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    lui $t7, 0xB11E                      # 0xB11E1C1A
    ori $t7, $t7, 0x1C1A
    ori $t8, $t8, 0x1A18
    sw $t8, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0xFD50                      # 0xFD500000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $t9, 0x0($v1)
    lw $t7, 0x7C($s0)
    lui $t9, 0x708                       # 0x07080200
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    ori $t9, $t9, 0x200
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    lui $t6, 0xF550                      # 0xF5500000
    sw $t6, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0x70F                       # 0x070FF400
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $v1, 0x0($a1)
    ori $t9, $t9, 0xF400
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    lui $t6, 0xF300                      # 0xF3000000
    sw $t6, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0x8                         # 0x00080000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $s1, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0xF540                      # 0xF5400400
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    ori $t6, $t6, 0x400
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x7                         # 0x0007C07C
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t6, $t6, 0xC07C
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $t7, 0x0($v1)
    lw $t8, 0x80($s0)
    lui $t9, 0xE800                      # 0xE8000000
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0xF500                      # 0xF5000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x700                       # 0x07000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t8, $t8, 0x100
    sw $t8, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x703                       # 0x0703C000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $v1, 0x0($a1)
    ori $t6, $t6, 0xC000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    lui $t8, 0xF000                      # 0xF0000000
    sw $t8, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x26                        # 0x00260000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $s1, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0xB126                      # 0xB1262422
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t8, $t8, 0x2422
    ori $t6, $t6, 0x2220
    sw $t6, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t8, %hi(flat_drawing_end)
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    addiu $t8, $t8, %lo(flat_drawing_end)
    lui $t7, 0x600                       # 0x06000000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
14:
    lw $ra, 0x1C($sp)
15:
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x138

# @routine 800681A4 ItemBoxDrawSign
# WHAT IT DOES: Draws only the sign, while the box is gone.
# HOW: Its matrix is made once a frame, at the first view that sees it.
# Entry: the object. Exit: nothing.
.section .text.ItemBoxDrawSign, "ax", @progbits
.globl ItemBoxDrawSign
ItemBoxDrawSign:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x88
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sh $t7, 0x1A($a0)
1:
    addiu $a0, $a1, 0x1C
    jal ViewDrawsPoint
     sw $a1, 0x88($sp)
    lw $a1, 0x88($sp)
    beq $v0, $zero, 4f
     lw $ra, 0x14($sp)
    lh $t8, 0x1A($a1)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sh $zero, 0x1A($a1)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x64
    sw $at, 0x0($a0)
    lw $t7, 0x4($t9)
    nop
    sw $t7, 0x4($a0)
    lw $at, 0x8($t9)
    nop
    sw $at, 0x8($a0)
    lw $t7, 0xC($t9)
    nop
    sw $t7, 0xC($a0)
    lw $at, 0x10($t9)
    nop
    sw $at, 0x10($a0)
    lw $t7, 0x14($t9)
    nop
    sw $t7, 0x14($a0)
    lw $at, 0x18($t9)
    nop
    sw $at, 0x18($a0)
    lw $t7, 0x1C($t9)
    nop
    sw $t7, 0x1C($a0)
    lw $t8, 0x28($a1)
    nop
    sw $t8, 0x78($sp)
    lw $t6, 0x2C($a1)
    nop
    sw $t6, 0x7C($sp)
    lw $t9, 0x30($a1)
    sw $a1, 0x88($sp)
    jal MatrixMake
     sw $t9, 0x80($sp)
    lw $a1, 0x88($sp)
    nop
    sw $v0, 0x54($a1)
2:
    lw $t7, 0x54($a1)
    lui $v1, %hi(gfx_next)
    beq $t7, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t9, %hi(flat_drawing_begin)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t9, $t9, %lo(flat_drawing_begin)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD50                      # 0xFD500000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t6, 0x64($a1)
    lui $t8, 0x708                       # 0x07080200
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0x200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF550                      # 0xF5500000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x70F                       # 0x070FF400
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xF400
    lui $t8, 0xF300                      # 0xF3000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x8                         # 0x00080200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t6, 0xF540                      # 0xF5400400
    ori $t6, $t6, 0x400
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x7                         # 0x0007C07C
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xC07C
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x68($a1)
    lui $t9, 0xE800                      # 0xE8000000
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF500                      # 0xF5000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x700                       # 0x07000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x100
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xC000
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x40
    sw $t9, 0x0($v0)
    lw $t7, 0x54($a1)
    lui $t6, 0x100                       # 0x01000040
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x40
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t9, %hi(billboard_mtx)
    sw $t6, 0x0($v0)
    lw $t9, %lo(billboard_mtx)($t9)
    lui $t6, %hi(item_box_corners)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x400                       # 0x0400207F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x207F
    addiu $t6, $t6, %lo(item_box_corners)
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x6                         # 0x00060200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xB106                      # 0xB1060402
    ori $t7, $t7, 0x402
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, %hi(flat_drawing_end)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    addiu $t7, $t7, %lo(flat_drawing_end)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x88
    jr $ra
     nop

# @routine 800684E4 ItemBoxDrawRising
# WHAT IT DOES: Draws the sign and the box, with nothing in it yet.
# HOW: As the whole box, without the model inside.
# Entry: the object. Exit: nothing.
.section .text.ItemBoxDrawRising, "ax", @progbits
.globl ItemBoxDrawRising
ItemBoxDrawRising:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x118
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sh $t7, 0x1A($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x1C
    beq $v0, $zero, 4f
     lw $ra, 0x1C($sp)
    lh $t8, 0x1A($s0)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sh $zero, 0x1A($s0)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0xF4
    sw $at, 0x0($a0)
    lw $t7, 0x4($t9)
    nop
    sw $t7, 0x4($a0)
    lw $at, 0x8($t9)
    nop
    sw $at, 0x8($a0)
    lw $t7, 0xC($t9)
    nop
    sw $t7, 0xC($a0)
    lw $at, 0x10($t9)
    nop
    sw $at, 0x10($a0)
    lw $t7, 0x14($t9)
    nop
    sw $t7, 0x14($a0)
    lw $at, 0x18($t9)
    nop
    sw $at, 0x18($a0)
    lw $t7, 0x1C($t9)
    nop
    sw $t7, 0x1C($a0)
    lw $t8, 0x28($s0)
    nop
    sw $t8, 0x108($sp)
    lw $t6, 0x2C($s0)
    nop
    sw $t6, 0x10C($sp)
    lw $t9, 0x30($s0)
    jal MatrixMake
     sw $t9, 0x110($sp)
    sw $v0, 0x54($s0)
    jal MatrixMake
     addiu $a0, $s0, 0x34
    sw $v0, 0x58($s0)
2:
    lw $t7, 0x54($s0)
    nop
    beq $t7, $zero, 4f
     lw $ra, 0x1C($sp)
    lw $t8, 0x58($s0)
    lui $v1, %hi(gfx_next)
    beq $t8, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t7, %hi(flat_drawing_begin)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    addiu $t7, $t7, %lo(flat_drawing_begin)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD50                      # 0xFD500000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t9, 0x64($s0)
    lui $t6, 0x708                       # 0x07080200
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xF550                      # 0xF5500000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t5, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x70F                       # 0x070FF400
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xF400
    lui $t8, 0xF300                      # 0xF3000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $ra, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x8                         # 0x00080200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xF540                      # 0xF5400400
    ori $t8, $t8, 0x400
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x7                         # 0x0007C07C
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0xC07C
    lui $t7, 0xF200                      # 0xF2000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lw $t7, 0x68($s0)
    lui $t6, 0xE800                      # 0xE8000000
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF500                      # 0xF5000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x700                       # 0x07000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0x100
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0xC000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0x40
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x54($s0)
    lui $t9, 0x100                       # 0x01000040
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t9, $t9, 0x40
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t7, %hi(billboard_mtx)
    sw $t9, 0x0($v0)
    lw $t7, %lo(billboard_mtx)($t7)
    lui $t9, %hi(item_box_corners)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x400                       # 0x0400103F
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0x103F
    addiu $t9, $t9, %lo(item_box_corners)
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x6                         # 0x00060200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xB106                      # 0xB1060402
    ori $t8, $t8, 0x402
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD50                      # 0xFD500000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $v0, 0xA8($sp)
    sw $t7, 0x0($v0)
    lw $t6, 0x74($s0)
    lui $t7, 0xF550                      # 0xF5500000
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x708                       # 0x07080200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x70F                       # 0x070FF400
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0xF400
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF300                      # 0xF3000000
    sw $t7, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x8                         # 0x00080000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF540                      # 0xF5400400
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0x400
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x7                         # 0x0007C07C
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t7, $t7, 0xC07C
    lui $t9, 0xF200                      # 0xF2000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t9, 0x78($s0)
    lui $t6, 0xE800                      # 0xE8000000
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF500                      # 0xF5000100
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t9, $t9, 0x100
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    lui $t7, 0x700                       # 0x07000000
    sw $v0, 0x84($sp)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0xC000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x102                       # 0x01020040
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0x40
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t6, 0x58($s0)
    lui $t7, %hi(D_800D9358)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x400                       # 0x0400513F
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0x513F
    addiu $t7, $t7, %lo(D_800D9358)
    sw $t7, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $t1, 0x0($v1)
    lui $t8, 0xB106                      # 0xB1060402
    addiu $t6, $t1, 0x8
    sw $t6, 0x0($v1)
    lui $t9, 0x6                         # 0x00060200
    ori $t9, $t9, 0x200
    ori $t8, $t8, 0x402
    sw $t8, 0x0($t1)
    sw $t9, 0x4($t1)
    lw $v0, 0x0($v1)
    lui $t8, 0xE                         # 0x000E0A08
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t6, 0xB10E                      # 0xB10E0C0A
    ori $t6, $t6, 0xC0A
    ori $t8, $t8, 0xA08
    sw $t8, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x16                        # 0x00161210
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xB116                      # 0xB1161412
    ori $t7, $t7, 0x1412
    ori $t6, $t6, 0x1210
    sw $t6, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x1E                        # 0x001E1A18
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t9, 0xB11E                      # 0xB11E1C1A
    ori $t9, $t9, 0x1C1A
    ori $t7, $t7, 0x1A18
    sw $t7, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD50                      # 0xFD500000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t9, 0x7C($s0)
    lui $t8, 0x708                       # 0x07080200
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0x200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t6, 0xF550                      # 0xF5500000
    sw $t6, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x70F                       # 0x070FF400
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0xF400
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t6, 0xF300                      # 0xF3000000
    sw $t6, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x8                         # 0x00080000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF540                      # 0xF5400400
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0x400
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x7                         # 0x0007C07C
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t6, $t6, 0xC07C
    lui $t7, 0xF200                      # 0xF2000000
    sw $t7, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x0($v0)
    lw $t7, 0x80($s0)
    lui $t8, 0xE800                      # 0xE8000000
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF500                      # 0xF5000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x700                       # 0x07000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0x100
    sw $t7, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0xC000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x26                        # 0x00260000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xB126                      # 0xB1262422
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0x2422
    ori $t6, $t6, 0x2220
    sw $t6, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, %hi(flat_drawing_end)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t7, $t7, %lo(flat_drawing_end)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
3:
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x118

# @routine 80068BF0 ItemBoxRise
# WHAT IT DOES: Raises the new box out of the ground, the sign on top of it.
# HOW: The box is 0x14000 lower for each frame left to wait. It pushes the
#   four riders away meanwhile. At 0 it can be bought from again.
# Entry: the object. Exit: nothing.
.section .text.ItemBoxRise, "ax", @progbits
.globl ItemBoxRise
ItemBoxRise:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x14($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    bne $t6, $zero, 2f
     sw $s1, 0x18($sp)
    lh $t7, 0x18($a0)
    lw $t9, 0x20($a0)
    addiu $t8, $t7, -0x1
    sh $t8, 0x18($a0)
    lh $v0, 0x18($a0)
    lui $at, 0x14                        # 0x00140000
    sll $t0, $v0, 2
    addu $t0, $t0, $v0
    sll $t0, $t0, 14
    subu $v1, $t9, $t0
    addu $t1, $v1, $at
    sw $t1, 0x2C($a0)
    bne $v0, $zero, 1f
     sw $v1, 0x4C($a0)
    lui $a1, %hi(ItemBoxWait)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ItemBoxWait)
1:
    addiu $s1, $s0, 0x1C
    move $a0, $s1
    lui $a1, 0xC                         # 0x000C0000
    lui $a2, 0x18                        # 0x00180000
    jal TouchPushRiderOnly
     move $a3, $zero
    move $a0, $s1
    lui $a1, 0xC                         # 0x000C0000
    lui $a2, 0x18                        # 0x00180000
    jal TouchPushRiderOnly
     li $a3, 0x1
    move $a0, $s1
    lui $a1, 0xC                         # 0x000C0000
    lui $a2, 0x18                        # 0x00180000
    jal TouchPushRiderOnly
     li $a3, 0x2
    move $a0, $s1
    lui $a1, 0xC                         # 0x000C0000
    lui $a2, 0x18                        # 0x00180000
    jal TouchPushRiderOnly
     li $a3, 0x3
2:
    lui $a0, %hi(scene_draw_list_5)
    lui $a1, %hi(ItemBoxDrawRising)
    addiu $a1, $a1, %lo(ItemBoxDrawRising)
    addiu $a0, $a0, %lo(scene_draw_list_5)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80068CD4 ItemBoxSignHop
# WHAT IT DOES: The second, small hop of the sign on the ground.
# HOW: Moves it with its speed and the pull downward; when it lands, the
#   box starts to rise for 16 frames.
# Entry: the object. Exit: nothing.
.section .text.ItemBoxSignHop, "ax", @progbits
.globl ItemBoxSignHop
ItemBoxSignHop:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x14($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    bne $t6, $zero, 2f
     sw $s1, 0x18($sp)
    lw $v0, 0x60($a0)
    lw $t7, 0x2C($a0)
    lw $v1, 0x20($a0)
    lui $at, 0xFFFF                      # 0xFFFF0000
    addu $t9, $v0, $at
    addu $t8, $t7, $v0
    slt $at, $t8, $v1
    sw $t8, 0x2C($a0)
    beq $at, $zero, 1f
     sw $t9, 0x60($a0)
    li $t1, 0x10
    lui $a1, %hi(ItemBoxRise)
    sw $v1, 0x2C($a0)
    sh $t1, 0x18($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ItemBoxRise)
1:
    addiu $s1, $s0, 0x1C
    move $a0, $s1
    lui $a1, 0xC                         # 0x000C0000
    lui $a2, 0x18                        # 0x00180000
    jal TouchPushRiderOnly
     move $a3, $zero
    move $a0, $s1
    lui $a1, 0xC                         # 0x000C0000
    lui $a2, 0x18                        # 0x00180000
    jal TouchPushRiderOnly
     li $a3, 0x1
    move $a0, $s1
    lui $a1, 0xC                         # 0x000C0000
    lui $a2, 0x18                        # 0x00180000
    jal TouchPushRiderOnly
     li $a3, 0x2
    move $a0, $s1
    lui $a1, 0xC                         # 0x000C0000
    lui $a2, 0x18                        # 0x00180000
    jal TouchPushRiderOnly
     li $a3, 0x3
2:
    lui $a0, %hi(scene_draw_list_5)
    lui $a1, %hi(ItemBoxDrawSign)
    addiu $a1, $a1, %lo(ItemBoxDrawSign)
    addiu $a0, $a0, %lo(scene_draw_list_5)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80068DB4 ItemBoxSignFall
# WHAT IT DOES: The sign flies up after the box broke and falls down.
# HOW: Moves it with its speed and the pull downward; when it lands it hops
#   once more. The riders are pushed away only when its height is below 0,
#   not when it is below some height over the ground.
# Entry: the object. Exit: nothing.
.section .text.ItemBoxSignFall, "ax", @progbits
.globl ItemBoxSignFall
ItemBoxSignFall:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x14($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    bne $t6, $zero, 2f
     sw $s1, 0x18($sp)
    lw $v0, 0x60($a0)
    lw $t7, 0x2C($a0)
    lw $a2, 0x20($a0)
    lui $at, 0xFFFF                      # 0xFFFF0000
    addu $t9, $v0, $at
    addu $v1, $t7, $v0
    slt $at, $v1, $a2
    sw $v1, 0x2C($a0)
    beq $at, $zero, 1f
     sw $t9, 0x60($a0)
    lui $t0, 0x3                         # 0x00030000
    lui $a1, %hi(ItemBoxSignHop)
    sw $a2, 0x2C($a0)
    sw $t0, 0x60($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ItemBoxSignHop)
    lw $v1, 0x2C($s0)
    nop
1:
    bgez $v1, 2f
     addiu $s1, $s0, 0x28
    move $a0, $s1
    lui $a1, 0xC                         # 0x000C0000
    lui $a2, 0x18                        # 0x00180000
    jal TouchPushRiderOnly
     move $a3, $zero
    move $a0, $s1
    lui $a1, 0xC                         # 0x000C0000
    lui $a2, 0x18                        # 0x00180000
    jal TouchPushRiderOnly
     li $a3, 0x1
    move $a0, $s1
    lui $a1, 0xC                         # 0x000C0000
    lui $a2, 0x18                        # 0x00180000
    jal TouchPushRiderOnly
     li $a3, 0x2
    move $a0, $s1
    lui $a1, 0xC                         # 0x000C0000
    lui $a2, 0x18                        # 0x00180000
    jal TouchPushRiderOnly
     li $a3, 0x3
2:
    lui $a0, %hi(scene_draw_list_5)
    lui $a1, %hi(ItemBoxDrawSign)
    addiu $a1, $a1, %lo(ItemBoxDrawSign)
    addiu $a0, $a0, %lo(scene_draw_list_5)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80068EA0 ItemBoxWait
# WHAT IT DOES: Waits for a rider and sells him something for 100 coins.
# HOW: Tries the four riders. One without the coins is only pushed away,
#   unless by_computer is set: he gets it for what he has. What he gets comes from
#   a table by place and a random number of 0 to 15: kind 0 fills shot with
#   a count of 3, kind 1 fills item. In a lesson it is always 1. On
#   course 8 a rider with by_computer gets 6 instead of 4 mostly. Then the box
#   flies into eight pieces and the sign goes up.
# Entry: the object. Exit: nothing.
.section .text.ItemBoxWait, "ax", @progbits
.globl ItemBoxWait
ItemBoxWait:
    addiu $sp, $sp, -0x48
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    sw $s1, 0x20($sp)
    move $s1, $a0
    sw $ra, 0x2C($sp)
    sw $s3, 0x28($sp)
    sw $s2, 0x24($sp)
    bne $t6, $zero, 11f
     sw $s0, 0x1C($sp)
    move $v1, $zero
    move $s0, $zero
    addiu $s3, $a0, 0x1C
    li $s2, 0x4
    sll $a3, $s0, 16
1:
    sra $t7, $a3, 16
    lui $a1, 0xB                         # 0x000BF000
    ori $a1, $a1, 0xF000
    move $a3, $t7
    move $a0, $s3
    lui $a2, 0x17                        # 0x00170000
    jal TouchTestRider
     sw $v1, 0x3C($sp)
    lw $v1, 0x3C($sp)
    beq $v0, $zero, 10f
     sll $t8, $s0, 2
    subu $t8, $t8, $s0
    sll $t8, $t8, 5
    addu $t8, $t8, $s0
    sll $t8, $t8, 2
    subu $t8, $t8, $s0
    lui $t9, %hi(riders)
    addiu $t9, $t9, %lo(riders)
    sll $t8, $t8, 2
    addu $a0, $t8, $t9
    lw $t0, 0x568($a0)
    li $v1, 0x1
    slti $at, $t0, 0x64
    beq $at, $zero, 2f
     lui $t2, 0x6                         # 0x00060000
    lbu $t1, 0x4($a0)
    nop
    beq $t1, $zero, 10f
     lui $t2, 0x6                         # 0x00060000
2:
    sw $t2, 0x60($s1)
    lw $v0, 0x568($a0)
    nop
    slti $at, $v0, 0x64
    bne $at, $zero, 3f
     addiu $t3, $v0, -0x64
    b 4f
     sw $t3, 0x568($a0)
3:
    sw $zero, 0x568($a0)
4:
    lh $t4, 0x86($s1)
    nop
    bne $t4, $zero, 6f
     nop
    jal RandomDrawRider
     sw $a0, 0x30($sp)
    lw $a0, 0x30($sp)
    andi $t7, $v0, 0xF
    lb $t5, 0x509($a0)
    lui $t9, %hi(item_box_shots)
    sll $t6, $t5, 4
    addu $t8, $t6, $t7
    addu $t9, $t9, $t8
    lbu $t9, %lo(item_box_shots)($t9)
    lui $t0, %hi(lesson_tried)
    sb $t9, 0x512($a0)
    lbu $t0, %lo(lesson_tried)($t0)
    li $t1, 0x1
    beq $t0, $zero, 5f
     li $t2, 0x3
    sb $t1, 0x512($a0)
5:
    sb $t2, 0x514($a0)
    b 9f
     sb $s2, 0x513($a0)
6:
    jal RandomDrawRider
     sw $a0, 0x30($sp)
    lw $a0, 0x30($sp)
    andi $t5, $v0, 0xF
    lb $t3, 0x509($a0)
    lui $t7, %hi(item_box_items)
    sll $t4, $t3, 4
    addu $t6, $t4, $t5
    addu $t7, $t7, $t6
    lbu $t7, %lo(item_box_items)($t7)
    lui $t8, %hi(lesson_tried)
    sb $t7, 0x515($a0)
    lbu $t8, %lo(lesson_tried)($t8)
    li $t9, 0x1
    beq $t8, $zero, 7f
     lui $t0, %hi(course)
    sb $t9, 0x515($a0)
7:
    lh $t0, %lo(course)($t0)
    li $at, 0x8
    bne $t0, $at, 8f
     nop
    lbu $t1, 0x4($a0)
    nop
    beq $t1, $zero, 8f
     nop
    lb $t2, 0x515($a0)
    nop
    bne $s2, $t2, 8f
     nop
    jal RandomDraw
     sw $a0, 0x30($sp)
    lw $a0, 0x30($sp)
    beq $v0, $zero, 8f
     li $t3, 0x6
    sb $t3, 0x515($a0)
8:
    sb $s2, 0x516($a0)
9:
    lui $a1, %hi(ItemBoxSignFall)
    addiu $a1, $a1, %lo(ItemBoxSignFall)
    jal ObjectSetUpdate
     move $a0, $s1
    lw $a0, 0x1C($s1)
    lw $a1, 0x20($s1)
    lw $a2, 0x24($s1)
    lh $a3, 0x84($s1)
    jal BoxPieceMake
     sw $zero, 0x10($sp)
    lw $a0, 0x1C($s1)
    lw $a1, 0x20($s1)
    lw $a2, 0x24($s1)
    lh $a3, 0x84($s1)
    li $t4, 0x1
    jal BoxPieceMake
     sw $t4, 0x10($sp)
    lw $a0, 0x1C($s1)
    lw $a1, 0x20($s1)
    lw $a2, 0x24($s1)
    lh $a3, 0x84($s1)
    li $t5, 0x2
    jal BoxPieceMake
     sw $t5, 0x10($sp)
    lw $a0, 0x1C($s1)
    lw $a1, 0x20($s1)
    lw $a2, 0x24($s1)
    lh $a3, 0x84($s1)
    li $t6, 0x3
    jal BoxPieceMake
     sw $t6, 0x10($sp)
    lw $a0, 0x1C($s1)
    lw $a1, 0x20($s1)
    lw $a2, 0x24($s1)
    lh $a3, 0x84($s1)
    li $t7, 0x4
    jal BoxPieceMake
     sw $t7, 0x10($sp)
    lw $a0, 0x1C($s1)
    lw $a1, 0x20($s1)
    lw $a2, 0x24($s1)
    lh $a3, 0x84($s1)
    li $t8, 0x5
    jal BoxPieceMake
     sw $t8, 0x10($sp)
    lw $a0, 0x1C($s1)
    lw $a1, 0x20($s1)
    lw $a2, 0x24($s1)
    lh $a3, 0x84($s1)
    li $t9, 0x6
    jal BoxPieceMake
     sw $t9, 0x10($sp)
    lw $a0, 0x1C($s1)
    lw $a1, 0x20($s1)
    lw $a2, 0x24($s1)
    lh $a3, 0x84($s1)
    li $t0, 0x7
    jal BoxPieceMake
     sw $t0, 0x10($sp)
    li $a0, 0x1F
    move $a1, $s3
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    b 11f
     nop
10:
    addiu $s0, $s0, 0x1
    bne $s0, $s2, 1b
     sll $a3, $s0, 16
    beq $v1, $zero, 11f
     move $a0, $s3
    lui $a1, 0xB                         # 0x000BF000
    ori $a1, $a1, 0xF000
    lui $a2, 0x17                        # 0x00170000
    jal TouchPushRiders
     li $a3, 0x800
11:
    lui $a0, %hi(scene_draw_list_5)
    lui $a1, %hi(ItemBoxDraw)
    addiu $a1, $a1, %lo(ItemBoxDraw)
    addiu $a0, $a0, %lo(scene_draw_list_5)
    jal DrawQueueAdd
     move $a2, $s1
    lw $ra, 0x2C($sp)
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    lw $s2, 0x24($sp)
    lw $s3, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 800691C8 ItemBoxInit
# WHAT IT DOES: Sets up an item box.
# HOW: Takes its place, turn and kind from the table. Lesson 7 has only
#   boxes of kind 1, lesson 8 only those of kind 0.
# Entry: the object; its arg is the number of its place. Exit: nothing.
.section .text.ItemBoxInit, "ax", @progbits
.globl ItemBoxInit
ItemBoxInit:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lhu $t6, 0x10($a0)
    lui $t8, %hi(item_box_places)
    addiu $t8, $t8, %lo(item_box_places)
    sll $t7, $t6, 4
    addu $v0, $t7, $t8
    lw $t9, 0x0($v0)
    lui $v1, %hi(lesson_tried)
    sw $t9, 0x1C($a0)
    lw $t0, 0x4($v0)
    li $at, 0x7
    sw $t0, 0x20($a0)
    lw $t1, 0x8($v0)
    move $s0, $a0
    sw $t1, 0x24($a0)
    lh $t2, 0xC($v0)
    li $t4, 0x1
    sh $t2, 0x84($a0)
    lh $t3, 0xE($v0)
    nop
    sh $t3, 0x86($a0)
    lbu $v1, %lo(lesson_tried)($v1)
    nop
    bne $v1, $at, 1f
     li $at, 0x8
    sh $t4, 0x86($a0)
    lui $v1, %hi(lesson_tried)
    lbu $v1, %lo(lesson_tried)($v1)
    nop
    li $at, 0x8
1:
    bne $v1, $at, 2f
     addiu $a0, $s0, 0x34
    sh $zero, 0x86($s0)
2:
    lw $at, 0x1C($s0)
    lw $t6, 0x20($s0)
    sw $at, 0x28($s0)
    lw $at, 0x24($s0)
    lh $a1, 0x84($s0)
    sw $at, 0x30($s0)
    lui $at, 0x14                        # 0x00140000
    sw $t6, 0x2C($s0)
    addu $t8, $t6, $at
    jal TurnY
     sw $t8, 0x2C($s0)
    lw $t9, 0x1C($s0)
    lw $t0, 0x20($s0)
    lw $t1, 0x24($s0)
    lui $a0, %hi(loaded_blocks+0x38)
    sw $t9, 0x48($s0)
    sw $t0, 0x4C($s0)
    sw $t1, 0x50($s0)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x1E
    addiu $a2, $s0, 0x64
    jal SpriteFind
     addiu $a3, $s0, 0x68
    lh $t2, 0x86($s0)
    lui $a0, %hi(loaded_blocks+0x38)
    bne $t2, $zero, 3f
     nop
    lui $a0, %hi(loaded_blocks+0x38)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x20
    addiu $a2, $s0, 0x74
    jal SpriteFind
     addiu $a3, $s0, 0x78
    b 4f
     nop
3:
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x21
    addiu $a2, $s0, 0x74
    jal SpriteFind
     addiu $a3, $s0, 0x78
4:
    lui $a0, %hi(loaded_blocks+0x38)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x22
    addiu $a2, $s0, 0x7C
    jal SpriteFind
     addiu $a3, $s0, 0x80
    lui $a1, %hi(ItemBoxWait)
    addiu $a1, $a1, %lo(ItemBoxWait)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
