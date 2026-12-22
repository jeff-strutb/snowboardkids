# A model that moves along with the camera, so that it always lies around it.

.set noreorder
.set noat
.set nomacro

# @routine 800659E4 CameraModelDraw
# WHAT IT DOES: Draws a model at the place of the camera, unturned.
# HOW: Makes its matrix from the eye's place, the mirror directions if it shines, sets the segments that are not set yet
#   and calls its three display lists. Without memory for the matrices it is not drawn.
# Entry: the model. Exit: draw_list_end moves on; the segments and drawn_last as set.
.section .text.CameraModelDraw, "ax", @progbits
.globl CameraModelDraw
CameraModelDraw:
    addiu $sp, $sp, -0x98
    sw $s1, 0x8C($sp)
    addu $s1, $a0, $zero
    li $a0, 0x40
    sw $ra, 0x90($sp)
    jal PictureAlloc
     sw $s0, 0x88($sp)
    beq $v0, $zero, 11f
     sw $v0, 0x30($s1)
    lui $s0, %hi(ground_pull_x)
    addiu $s0, $s0, %lo(ground_pull_x)
    lui $a1, %hi(view_now)
    lw $a1, %lo(view_now)($a1)
    addu $a0, $s0, $zero
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x134
    lw $a1, 0x30($s1)
    jal MatrixFromXform
     addiu $a0, $s0, -0x14
    lw $v0, 0x20($s1)
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1f
     nop
    jal PictureAlloc
     li $a0, 0x20
    addu $s0, $v0, $zero
    beq $s0, $zero, 11f
     addu $a1, $s1, $zero
    addiu $a2, $sp, 0x70
    lui $a0, %hi(view_now)
    lw $a0, %lo(view_now)($a0)
    addiu $a3, $sp, 0x74
    addiu $v0, $sp, 0x78
    sw $v0, 0x10($sp)
    addiu $v0, $sp, 0x7C
    sw $v0, 0x14($sp)
    addiu $v0, $sp, 0x80
    sw $v0, 0x18($sp)
    addiu $v0, $sp, 0x84
    sw $v0, 0x1C($sp)
    jal MirrorDirections
     addiu $a0, $a0, 0x120
    mtc1 $zero, $f2
    nop
    swc1 $f2, 0x10($sp)
    lwc1 $f0, 0x70($sp)
    swc1 $f0, 0x14($sp)
    lwc1 $f0, 0x74($sp)
    swc1 $f0, 0x18($sp)
    lwc1 $f0, 0x78($sp)
    swc1 $f0, 0x1C($sp)
    lwc1 $f0, 0x7C($sp)
    swc1 $f0, 0x20($sp)
    lwc1 $f0, 0x80($sp)
    mfc1 $a2, $f2
    addiu $a0, $sp, 0x30
    swc1 $f0, 0x24($sp)
    lwc1 $f0, 0x84($sp)
    addu $a1, $s0, $zero
    addu $a3, $a2, $zero
    jal guLookAtReflect
     swc1 $f0, 0x28($sp)
    lui $a0, 0xDC08                      # 0xDC08000A
    ori $a0, $a0, 0xA
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a1, 0xDC08                      # 0xDC08030A
    ori $a1, $a1, 0x30A
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $s0, 0x10
    sw $a0, 0x0($v1)
    sw $s0, 0x4($v1)
    sw $a1, 0x8($v1)
    sw $v0, 0xC($v1)
1:
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    li $v0, 0x3
    beq $v1, $v0, 4f
     lui $v1, 0xE300                      # 0xE3000C00
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    ori $v1, $v1, 0xC00
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a0)
    lui $v0, 0x8                         # 0x00080000
    sw $zero, 0x4($a0)
    sw $v1, 0x8($a0)
    sw $v0, 0xC($a0)
    lw $v1, 0x24($s1)
    li $v0, 0x3
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    beq $v1, $zero, 2f
     lui $v0, 0xDB06                      # 0xDB060004
    ori $v0, $v0, 0x4
    sw $v0, 0x10($a0)
    lw $v1, 0x24($s1)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $v1, 0x14($a0)
2:
    lw $v0, 0x28($s1)
    beq $v0, $zero, 3f
     lui $v0, 0xDB06                      # 0xDB060008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x8
    sw $v0, 0x0($v1)
    lw $a0, 0x28($s1)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
3:
    lw $v0, 0x2C($s1)
    beq $v0, $zero, 8f
     nop
    j 7f
     nop
4:
    lw $v1, 0x24($s1)
    beq $v1, $zero, 5f
     nop
    lui $v0, %hi(segment1_set)
    lw $v0, %lo(segment1_set)($v0)
    beq $v1, $v0, 5f
     lui $v0, 0xDB06                      # 0xDB060004
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x4
    sw $v0, 0x0($v1)
    lw $a0, 0x24($s1)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
5:
    lw $v1, 0x28($s1)
    beq $v1, $zero, 6f
     nop
    lui $v0, %hi(segment2_set)
    lw $v0, %lo(segment2_set)($v0)
    beq $v1, $v0, 6f
     lui $v0, 0xDB06                      # 0xDB060008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x8
    sw $v0, 0x0($v1)
    lw $a0, 0x28($s1)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
6:
    lw $v1, 0x2C($s1)
    beq $v1, $zero, 8f
     nop
    lui $v0, %hi(segment3_set)
    lw $v0, %lo(segment3_set)($v0)
    beq $v1, $v0, 8f
     nop
7:
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDB06                      # 0xDB06000C
    ori $v0, $v0, 0xC
    sw $v0, 0x0($v1)
    lw $a0, 0x2C($s1)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
8:
    lw $a0, 0x24($s1)
    lw $a1, 0x28($s1)
    lw $a2, 0x2C($s1)
    lui $a3, %hi(draw_list_end)
    lw $a3, %lo(draw_list_end)($a3)
    lui $v0, 0xDA38                      # 0xDA380003
    ori $v0, $v0, 0x3
    sw $v0, 0x0($a3)
    lw $v0, 0x30($s1)
    sw $v0, 0x4($a3)
    lw $v0, 0x20($s1)
    lw $v1, 0x4($v0)
    lui $at, %hi(segment1_set)
    sw $a0, %lo(segment1_set)($at)
    lui $at, %hi(segment2_set)
    sw $a1, %lo(segment2_set)($at)
    lui $at, %hi(segment3_set)
    sw $a2, %lo(segment3_set)($at)
    addiu $v0, $a3, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    beq $v1, $zero, 9f
     lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x8($a3)
    lw $v0, 0x20($s1)
    lw $v1, 0x4($v0)
    addiu $v0, $a3, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $v1, 0xC($a3)
9:
    lw $v0, 0x20($s1)
    lw $v0, 0x8($v0)
    beq $v0, $zero, 10f
     lui $v0, 0xDE00                      # 0xDE000000
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    sw $v0, 0x0($v1)
    lw $v0, 0x20($s1)
    lw $a0, 0x8($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
10:
    lw $v0, 0x20($s1)
    lw $v0, 0xC($v0)
    beq $v0, $zero, 11f
     lui $v0, 0xDE00                      # 0xDE000000
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    sw $v0, 0x0($v1)
    lw $v0, 0x20($s1)
    lw $a0, 0xC($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
11:
    lw $ra, 0x90($sp)
    lw $s1, 0x8C($sp)
    lw $s0, 0x88($sp)
    jr $ra
     addiu $sp, $sp, 0x98

# @routine 80065DA8 CameraModelShow
# WHAT IT DOES: Asks for a model to be drawn around the camera of a view, behind everything else.
# HOW: Forgets its matrix and asks for the draw in the lowest layer.
# Entry: the view, the model. Exit: nothing.
.section .text.CameraModelShow, "ax", @progbits
.globl CameraModelShow
CameraModelShow:
    addiu $sp, $sp, -0x18
    addu $a3, $a1, $zero
    andi $a0, $a0, 0xFFFF
    addu $a1, $zero, $zero
    lui $a2, %hi(CameraModelDraw)
    addiu $a2, $a2, %lo(CameraModelDraw)
    sw $ra, 0x10($sp)
    jal DrawAdd
     sw $zero, 0x30($a3)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
