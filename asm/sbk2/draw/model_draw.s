# Drawing models. A model has up to three display lists, drawn in three passes of
# the frame, and a matrix that is made for the first one that is drawn. Each kind
# of model has a routine that sets things up, one for each pass, and one that puts
# the passes into the view's list of things to draw.

.set noreorder
.set noat
.set nomacro

# @routine 80062CF0 FullModelSetUp
# WHAT IT DOES: Sets the display list up for a model, with the matrix of MatrixFromXform.
# HOW: Makes its matrix once a frame, and the two mirror directions if it shines. Without memory for them nothing is
#   done. Then sets the segments that are not set yet.
# Entry: the model. Exit: draw_list_end moves on; the segments and drawn_last as set.
.section .text.FullModelSetUp, "ax", @progbits
.globl FullModelSetUp
FullModelSetUp:
    addiu $sp, $sp, -0x98
    sw $s0, 0x88($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x90($sp)
    sw $s1, 0x8C($sp)
    lw $v0, 0x30($s0)
    bne $v0, $zero, 1f
     nop
    jal PictureAlloc
     li $a0, 0x40
    beq $v0, $zero, 10f
     sw $v0, 0x30($s0)
    addu $a0, $s0, $zero
    jal MatrixFromXform
     addu $a1, $v0, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 2f
     nop
    jal PictureAlloc
     li $a0, 0x20
    addu $s1, $v0, $zero
    beq $s1, $zero, 10f
     addu $a1, $s0, $zero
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
    addu $a1, $s1, $zero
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
    addiu $v0, $s1, 0x10
    sw $a0, 0x0($v1)
    sw $s1, 0x4($v1)
    sw $a1, 0x8($v1)
    sw $v0, 0xC($v1)
2:
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    li $v0, 0x3
    beq $v1, $v0, 5f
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
    lw $v1, 0x24($s0)
    li $v0, 0x3
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    beq $v1, $zero, 3f
     lui $v0, 0xDB06                      # 0xDB060004
    ori $v0, $v0, 0x4
    sw $v0, 0x10($a0)
    lw $v1, 0x24($s0)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $v1, 0x14($a0)
3:
    lw $v0, 0x28($s0)
    beq $v0, $zero, 4f
     lui $v0, 0xDB06                      # 0xDB060008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x8
    sw $v0, 0x0($v1)
    lw $a0, 0x28($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
4:
    lw $v0, 0x2C($s0)
    beq $v0, $zero, 9f
     nop
    j 8f
     nop
5:
    lw $v1, 0x24($s0)
    beq $v1, $zero, 6f
     nop
    lui $v0, %hi(segment1_set)
    lw $v0, %lo(segment1_set)($v0)
    beq $v1, $v0, 6f
     lui $v0, 0xDB06                      # 0xDB060004
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x4
    sw $v0, 0x0($v1)
    lw $a0, 0x24($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
6:
    lw $v1, 0x28($s0)
    beq $v1, $zero, 7f
     nop
    lui $v0, %hi(segment2_set)
    lw $v0, %lo(segment2_set)($v0)
    beq $v1, $v0, 7f
     lui $v0, 0xDB06                      # 0xDB060008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x8
    sw $v0, 0x0($v1)
    lw $a0, 0x28($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
7:
    lw $v1, 0x2C($s0)
    beq $v1, $zero, 9f
     nop
    lui $v0, %hi(segment3_set)
    lw $v0, %lo(segment3_set)($v0)
    beq $v1, $v0, 9f
     nop
8:
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDB06                      # 0xDB06000C
    ori $v0, $v0, 0xC
    sw $v0, 0x0($v1)
    lw $a0, 0x2C($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
9:
    lw $a1, 0x24($s0)
    lw $a2, 0x28($s0)
    lw $a3, 0x2C($s0)
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDA38                      # 0xDA380003
    ori $v0, $v0, 0x3
    sw $v0, 0x0($v1)
    lw $a0, 0x30($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(segment1_set)
    sw $a1, %lo(segment1_set)($at)
    lui $at, %hi(segment2_set)
    sw $a2, %lo(segment2_set)($at)
    lui $at, %hi(segment3_set)
    sw $a3, %lo(segment3_set)($at)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
10:
    lw $ra, 0x90($sp)
    lw $s1, 0x8C($sp)
    lw $s0, 0x88($sp)
    jr $ra
     addiu $sp, $sp, 0x98

# @routine 8006300C FullModelDrawFirst
# WHAT IT DOES: Draws the first pass of a model.
# HOW: Sets things up with FullModelSetUp, then calls the list.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.FullModelDrawFirst, "ax", @progbits
.globl FullModelDrawFirst
FullModelDrawFirst:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal FullModelSetUp
     addu $s0, $a0, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0x4($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80063058 FullModelDrawSecond
# WHAT IT DOES: Draws the second pass of a model.
# HOW: Sets things up with FullModelSetUp, then calls the list.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.FullModelDrawSecond, "ax", @progbits
.globl FullModelDrawSecond
FullModelDrawSecond:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal FullModelSetUp
     addu $s0, $a0, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0x8($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800630A4 FullModelDrawThird
# WHAT IT DOES: Draws the third pass of a model.
# HOW: Sets things up with FullModelSetUp, then calls the list.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.FullModelDrawThird, "ax", @progbits
.globl FullModelDrawThird
FullModelDrawThird:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal FullModelSetUp
     addu $s0, $a0, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0xC($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800630F0 FullModelShow
# WHAT IT DOES: Has a model drawn in this frame.
# HOW: Queues a routine for each pass it has a list for. Its matrix is made anew.
# Entry: the view, the model. Exit: the view's queue.
.section .text.FullModelShow, "ax", @progbits
.globl FullModelShow
FullModelShow:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x20($s0)
    sw $zero, 0x30($s0)
    lw $v0, 0x4($v0)
    beq $v0, $zero, 1f
     addu $s1, $a0, $zero
    andi $a0, $s1, 0xFFFF
    li $a1, 0x1
    lui $a2, %hi(FullModelDrawFirst)
    addiu $a2, $a2, %lo(FullModelDrawFirst)
    jal DrawAdd
     addu $a3, $s0, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x8($v0)
    beq $v0, $zero, 2f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x3
    lui $a2, %hi(FullModelDrawSecond)
    addiu $a2, $a2, %lo(FullModelDrawSecond)
    jal DrawAdd
     addu $a3, $s0, $zero
2:
    lw $v0, 0x20($s0)
    lw $v0, 0xC($v0)
    beq $v0, $zero, 3f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x5
    lui $a2, %hi(FullModelDrawThird)
    addiu $a2, $a2, %lo(FullModelDrawThird)
    jal DrawAdd
     addu $a3, $s0, $zero
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006318C ModelSetUp
# WHAT IT DOES: Sets the display list up for a model, with the matrix of MatrixFromXformSmall.
# HOW: As FullModelSetUp, but a segment is only stored when it changes.
# Entry: the model. Exit: draw_list_end moves on; the segments and drawn_last as set.
.section .text.ModelSetUp, "ax", @progbits
.globl ModelSetUp
ModelSetUp:
    addiu $sp, $sp, -0x98
    sw $s0, 0x88($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x90($sp)
    sw $s1, 0x8C($sp)
    lw $v0, 0x30($s0)
    bne $v0, $zero, 1f
     nop
    jal PictureAlloc
     li $a0, 0x40
    beq $v0, $zero, 13f
     sw $v0, 0x30($s0)
    addu $a0, $s0, $zero
    jal MatrixFromXformSmall
     addu $a1, $v0, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 2f
     nop
    jal PictureAlloc
     li $a0, 0x20
    addu $s1, $v0, $zero
    beq $s1, $zero, 13f
     addu $a1, $s0, $zero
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
    addu $a1, $s1, $zero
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
    addiu $v0, $s1, 0x10
    sw $a0, 0x0($v1)
    sw $s1, 0x4($v1)
    sw $a1, 0x8($v1)
    sw $v0, 0xC($v1)
2:
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    li $v0, 0x3
    beq $v1, $v0, 6f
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
    lw $v1, 0x24($s0)
    li $v0, 0x3
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    beq $v1, $zero, 3f
     lui $v0, 0xDB06                      # 0xDB060004
    ori $v0, $v0, 0x4
    sw $v0, 0x10($a0)
    lw $v1, 0x24($s0)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $v1, 0x14($a0)
3:
    lw $v0, 0x28($s0)
    beq $v0, $zero, 4f
     lui $v0, 0xDB06                      # 0xDB060008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x8
    sw $v0, 0x0($v1)
    lw $a0, 0x28($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
4:
    lw $v0, 0x2C($s0)
    beq $v0, $zero, 5f
     lui $v0, 0xDB06                      # 0xDB06000C
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0xC
    sw $v0, 0x0($v1)
    lw $a0, 0x2C($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
5:
    lw $v0, 0x24($s0)
    lw $v1, 0x28($s0)
    lw $a0, 0x2C($s0)
    lui $at, %hi(segment1_set)
    sw $v0, %lo(segment1_set)($at)
    lui $at, %hi(segment2_set)
    sw $v1, %lo(segment2_set)($at)
    lui $at, %hi(segment3_set)
    j 12f
     sw $a0, %lo(segment3_set)($at)
6:
    lw $v1, 0x24($s0)
    lui $v0, %hi(segment1_set)
    lw $v0, %lo(segment1_set)($v0)
    beq $v1, $v0, 8f
     nop
    beq $v1, $zero, 7f
     lui $v0, 0xDB06                      # 0xDB060004
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x4
    sw $v0, 0x0($v1)
    lw $a0, 0x24($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
7:
    lw $v0, 0x24($s0)
    lui $at, %hi(segment1_set)
    sw $v0, %lo(segment1_set)($at)
8:
    lw $v1, 0x28($s0)
    lui $v0, %hi(segment2_set)
    lw $v0, %lo(segment2_set)($v0)
    beq $v1, $v0, 10f
     nop
    beq $v1, $zero, 9f
     lui $v0, 0xDB06                      # 0xDB060008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x8
    sw $v0, 0x0($v1)
    lw $a0, 0x28($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
9:
    lw $v0, 0x28($s0)
    lui $at, %hi(segment2_set)
    sw $v0, %lo(segment2_set)($at)
10:
    lw $v1, 0x2C($s0)
    lui $v0, %hi(segment3_set)
    lw $v0, %lo(segment3_set)($v0)
    beq $v1, $v0, 12f
     nop
    beq $v1, $zero, 11f
     lui $v0, 0xDB06                      # 0xDB06000C
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0xC
    sw $v0, 0x0($v1)
    lw $a0, 0x2C($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
11:
    lw $v0, 0x2C($s0)
    lui $at, %hi(segment3_set)
    sw $v0, %lo(segment3_set)($at)
12:
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDA38                      # 0xDA380003
    ori $v0, $v0, 0x3
    sw $v0, 0x0($v1)
    lw $a0, 0x30($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
13:
    lw $ra, 0x90($sp)
    lw $s1, 0x8C($sp)
    lw $s0, 0x88($sp)
    jr $ra
     addiu $sp, $sp, 0x98

# @routine 800634E8 ModelDrawFirst
# WHAT IT DOES: Draws the first pass of a model.
# HOW: Sets things up with ModelSetUp, then calls the list.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.ModelDrawFirst, "ax", @progbits
.globl ModelDrawFirst
ModelDrawFirst:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal ModelSetUp
     addu $s0, $a0, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0x4($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80063534 ModelDrawSecond
# WHAT IT DOES: Draws the second pass of a model.
# HOW: Sets things up with ModelSetUp, then calls the list.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.ModelDrawSecond, "ax", @progbits
.globl ModelDrawSecond
ModelDrawSecond:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal ModelSetUp
     addu $s0, $a0, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0x8($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80063580 ModelDrawThird
# WHAT IT DOES: Draws the third pass of a model.
# HOW: Sets things up with ModelSetUp, then calls the list.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.ModelDrawThird, "ax", @progbits
.globl ModelDrawThird
ModelDrawThird:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal ModelSetUp
     addu $s0, $a0, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0xC($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800635CC ModelShow
# WHAT IT DOES: Has a model drawn in this frame.
# HOW: Queues a routine for each pass it has a list for. Its matrix is made anew.
# Entry: the view, the model. Exit: the view's queue.
.section .text.ModelShow, "ax", @progbits
.globl ModelShow
ModelShow:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x20($s0)
    sw $zero, 0x30($s0)
    lw $v0, 0x4($v0)
    beq $v0, $zero, 1f
     addu $s1, $a0, $zero
    andi $a0, $s1, 0xFFFF
    li $a1, 0x1
    lui $a2, %hi(ModelDrawFirst)
    addiu $a2, $a2, %lo(ModelDrawFirst)
    jal DrawAdd
     addu $a3, $s0, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x8($v0)
    beq $v0, $zero, 2f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x3
    lui $a2, %hi(ModelDrawSecond)
    addiu $a2, $a2, %lo(ModelDrawSecond)
    jal DrawAdd
     addu $a3, $s0, $zero
2:
    lw $v0, 0x20($s0)
    lw $v0, 0xC($v0)
    beq $v0, $zero, 3f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x5
    lui $a2, %hi(ModelDrawThird)
    addiu $a2, $a2, %lo(ModelDrawThird)
    jal DrawAdd
     addu $a3, $s0, $zero
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80063668 SeenModelDrawFirst
# WHAT IT DOES: Draws the first pass of a model in sight.
# HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with ModelSetUp, then calls
#   the list.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.SeenModelDrawFirst, "ax", @progbits
.globl SeenModelDrawFirst
SeenModelDrawFirst:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal PlaceTooFar
     addiu $a0, $s0, 0x14
    bne $v0, $zero, 1f
     nop
    jal ModelSetUp
     addu $a0, $s0, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0x4($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800636C8 SeenModelDrawSecond
# WHAT IT DOES: Draws the second pass of a model in sight.
# HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with ModelSetUp, then calls
#   the list.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.SeenModelDrawSecond, "ax", @progbits
.globl SeenModelDrawSecond
SeenModelDrawSecond:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal PlaceTooFar
     addiu $a0, $s0, 0x14
    bne $v0, $zero, 1f
     nop
    jal ModelSetUp
     addu $a0, $s0, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0x8($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80063728 SeenModelDrawThird
# WHAT IT DOES: Draws the third pass of a model in sight.
# HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with ModelSetUp, then calls
#   the list.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.SeenModelDrawThird, "ax", @progbits
.globl SeenModelDrawThird
SeenModelDrawThird:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal PlaceTooFar
     addiu $a0, $s0, 0x14
    bne $v0, $zero, 1f
     nop
    jal ModelSetUp
     addu $a0, $s0, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0xC($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80063788 SeenModelShow
# WHAT IT DOES: Has a model, when it is in sight, drawn in this frame.
# HOW: Queues a routine for each pass it has a list for. Its matrix is made anew.
# Entry: the view, the model. Exit: the view's queue.
.section .text.SeenModelShow, "ax", @progbits
.globl SeenModelShow
SeenModelShow:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x20($s0)
    sw $zero, 0x30($s0)
    lw $v0, 0x4($v0)
    beq $v0, $zero, 1f
     addu $s1, $a0, $zero
    andi $a0, $s1, 0xFFFF
    li $a1, 0x1
    lui $a2, %hi(SeenModelDrawFirst)
    addiu $a2, $a2, %lo(SeenModelDrawFirst)
    jal DrawAdd
     addu $a3, $s0, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x8($v0)
    beq $v0, $zero, 2f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x3
    lui $a2, %hi(SeenModelDrawSecond)
    addiu $a2, $a2, %lo(SeenModelDrawSecond)
    jal DrawAdd
     addu $a3, $s0, $zero
2:
    lw $v0, 0x20($s0)
    lw $v0, 0xC($v0)
    beq $v0, $zero, 3f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x5
    lui $a2, %hi(SeenModelDrawThird)
    addiu $a2, $a2, %lo(SeenModelDrawThird)
    jal DrawAdd
     addu $a3, $s0, $zero
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80063824 FadedModelDrawFirst
# WHAT IT DOES: Draws the first pass of a model that fades.
# HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with ModelSetUp, then calls
#   the list. Its alpha goes to the environment colour.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.FadedModelDrawFirst, "ax", @progbits
.globl FadedModelDrawFirst
FadedModelDrawFirst:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal PlaceTooFar
     addiu $a0, $s0, 0x14
    bne $v0, $zero, 1f
     nop
    jal ModelSetUp
     addu $a0, $s0, $zero
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a0)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFB00                      # 0xFB000000
    sw $zero, 0x4($a0)
    sw $v0, 0x8($a0)
    lbu $v1, 0x3B($s0)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x10($a0)
    li $v0, -0x100
    or $v1, $v1, $v0
    sw $v1, 0xC($a0)
    lw $v0, 0x20($s0)
    lw $v1, 0x4($v0)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $v1, 0x14($a0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800638C0 FadedModelDrawSecond
# WHAT IT DOES: Draws the second pass of a model that fades.
# HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with ModelSetUp, then calls
#   the list. Its alpha goes to the environment colour.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.FadedModelDrawSecond, "ax", @progbits
.globl FadedModelDrawSecond
FadedModelDrawSecond:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal PlaceTooFar
     addiu $a0, $s0, 0x14
    bne $v0, $zero, 1f
     nop
    jal ModelSetUp
     addu $a0, $s0, $zero
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a0)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFB00                      # 0xFB000000
    sw $zero, 0x4($a0)
    sw $v0, 0x8($a0)
    lbu $v1, 0x3B($s0)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x10($a0)
    li $v0, -0x100
    or $v1, $v1, $v0
    sw $v1, 0xC($a0)
    lw $v0, 0x20($s0)
    lw $v1, 0x8($v0)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $v1, 0x14($a0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8006395C FadedModelDrawThird
# WHAT IT DOES: Draws the third pass of a model that fades.
# HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with ModelSetUp, then calls
#   the list. Its alpha goes to the environment colour.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.FadedModelDrawThird, "ax", @progbits
.globl FadedModelDrawThird
FadedModelDrawThird:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal PlaceTooFar
     addiu $a0, $s0, 0x14
    bne $v0, $zero, 1f
     nop
    jal ModelSetUp
     addu $a0, $s0, $zero
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE700                      # 0xE7000000
    sw $v0, 0x0($a0)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFB00                      # 0xFB000000
    sw $zero, 0x4($a0)
    sw $v0, 0x8($a0)
    lbu $v1, 0x3B($s0)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x10($a0)
    li $v0, -0x100
    or $v1, $v1, $v0
    sw $v1, 0xC($a0)
    lw $v0, 0x20($s0)
    lw $v1, 0xC($v0)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $v1, 0x14($a0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800639F8 FadedModelShow
# WHAT IT DOES: Has a model that fades, when it is in sight, drawn in this frame.
# HOW: Queues a routine for each pass it has a list for. Its matrix is made anew.
# Entry: the view, the model. Exit: the view's queue.
.section .text.FadedModelShow, "ax", @progbits
.globl FadedModelShow
FadedModelShow:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x20($s0)
    sw $zero, 0x30($s0)
    lw $v0, 0x4($v0)
    beq $v0, $zero, 1f
     addu $s1, $a0, $zero
    andi $a0, $s1, 0xFFFF
    li $a1, 0x1
    lui $a2, %hi(FadedModelDrawFirst)
    addiu $a2, $a2, %lo(FadedModelDrawFirst)
    jal DrawAdd
     addu $a3, $s0, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x8($v0)
    beq $v0, $zero, 2f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x3
    lui $a2, %hi(FadedModelDrawSecond)
    addiu $a2, $a2, %lo(FadedModelDrawSecond)
    jal DrawAdd
     addu $a3, $s0, $zero
2:
    lw $v0, 0x20($s0)
    lw $v0, 0xC($v0)
    beq $v0, $zero, 3f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x5
    lui $a2, %hi(FadedModelDrawThird)
    addiu $a2, $a2, %lo(FadedModelDrawThird)
    jal DrawAdd
     addu $a3, $s0, $zero
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80063A94 FacingModelSetUp
# WHAT IT DOES: Sets the display list up for a model that turns along with the view, so that it always shows the same
#   side.
# HOW: Makes two matrices, one of its place and one of its turn, and puts the view's turn view_turn_matrix between them.
#   The rest
#   is as in ModelSetUp.
# Entry: the model. Exit: draw_list_end moves on; the segments and drawn_last as set.
.section .text.FacingModelSetUp, "ax", @progbits
.globl FacingModelSetUp
FacingModelSetUp:
    addiu $sp, $sp, -0x98
    sw $s0, 0x88($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x90($sp)
    sw $s1, 0x8C($sp)
    lw $v0, 0x30($s0)
    bne $v0, $zero, 1f
     nop
    jal PictureAlloc
     li $a0, 0x80
    beq $v0, $zero, 13f
     sw $v0, 0x30($s0)
    lui $v1, 0x1                         # 0x00010000
    sw $v1, 0x0($v0)
    lw $v0, 0x30($s0)
    sw $zero, 0x4($v0)
    lw $v0, 0x30($s0)
    li $a2, 0x1
    sw $a2, 0x8($v0)
    lw $v0, 0x30($s0)
    sw $zero, 0xC($v0)
    lw $v0, 0x30($s0)
    sw $zero, 0x10($v0)
    lw $v0, 0x30($s0)
    lui $a1, 0xFFFF                      # 0xFFFF0000
    sw $v1, 0x14($v0)
    lw $v0, 0x14($s0)
    lhu $v1, 0x18($s0)
    lw $a0, 0x30($s0)
    and $v0, $v0, $a1
    addu $v0, $v0, $v1
    sw $v0, 0x18($a0)
    lw $v0, 0x1C($s0)
    lw $v1, 0x30($s0)
    and $v0, $v0, $a1
    addiu $v0, $v0, 0x1
    sw $v0, 0x1C($v1)
    lw $v0, 0x30($s0)
    sw $zero, 0x20($v0)
    lw $v0, 0x30($s0)
    sw $zero, 0x24($v0)
    lw $v0, 0x30($s0)
    sw $zero, 0x28($v0)
    lw $v0, 0x30($s0)
    sw $zero, 0x2C($v0)
    lw $v0, 0x30($s0)
    sw $zero, 0x30($v0)
    lw $v0, 0x30($s0)
    sw $zero, 0x34($v0)
    lw $v0, 0x14($s0)
    lhu $v1, 0x1A($s0)
    lw $a0, 0x30($s0)
    sll $v0, $v0, 16
    addu $v0, $v0, $v1
    sw $v0, 0x38($a0)
    lw $v0, 0x1C($s0)
    lw $v1, 0x30($s0)
    sll $v0, $v0, 16
    sw $v0, 0x3C($v1)
    lh $v1, 0x0($s0)
    lw $a0, 0x30($s0)
    lhu $v0, 0x2($s0)
    sll $v1, $v1, 1
    and $v1, $v1, $a1
    srl $v0, $v0, 15
    subu $v0, $zero, $v0
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x40($a0)
    lh $v0, 0x4($s0)
    lw $v1, 0x30($s0)
    sll $v0, $v0, 1
    and $v0, $v0, $a1
    sw $v0, 0x44($v1)
    lh $v1, 0x6($s0)
    lw $a0, 0x30($s0)
    lhu $v0, 0x8($s0)
    sll $v1, $v1, 1
    and $v1, $v1, $a1
    srl $v0, $v0, 15
    subu $v0, $zero, $v0
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x48($a0)
    lh $v0, 0xA($s0)
    lw $v1, 0x30($s0)
    sll $v0, $v0, 1
    and $v0, $v0, $a1
    sw $v0, 0x4C($v1)
    lh $v1, 0xC($s0)
    lw $a0, 0x30($s0)
    lhu $v0, 0xE($s0)
    sll $v1, $v1, 1
    and $v1, $v1, $a1
    srl $v0, $v0, 15
    subu $v0, $zero, $v0
    andi $v0, $v0, 0xFFFF
    addu $v1, $v1, $v0
    sw $v1, 0x50($a0)
    lh $v0, 0x10($s0)
    lw $v1, 0x30($s0)
    sll $v0, $v0, 1
    and $v0, $v0, $a1
    sw $v0, 0x54($v1)
    lw $v0, 0x30($s0)
    sw $zero, 0x58($v0)
    lw $v0, 0x30($s0)
    sw $a2, 0x5C($v0)
    lh $v0, 0x0($s0)
    lw $a0, 0x30($s0)
    lh $v1, 0x2($s0)
    sll $v0, $v0, 17
    and $v0, $v0, $a1
    sll $v1, $v1, 1
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0x60($a0)
    lh $v0, 0x4($s0)
    lw $v1, 0x30($s0)
    sll $v0, $v0, 17
    and $v0, $v0, $a1
    sw $v0, 0x64($v1)
    lh $v0, 0x6($s0)
    lw $a0, 0x30($s0)
    lh $v1, 0x8($s0)
    sll $v0, $v0, 17
    and $v0, $v0, $a1
    sll $v1, $v1, 1
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0x68($a0)
    lh $v0, 0xA($s0)
    lw $v1, 0x30($s0)
    sll $v0, $v0, 17
    and $v0, $v0, $a1
    sw $v0, 0x6C($v1)
    lh $v0, 0xC($s0)
    lw $a0, 0x30($s0)
    lh $v1, 0xE($s0)
    sll $v0, $v0, 17
    and $v0, $v0, $a1
    sll $v1, $v1, 1
    andi $v1, $v1, 0xFFFF
    addu $v0, $v0, $v1
    sw $v0, 0x70($a0)
    lh $v0, 0x10($s0)
    lw $v1, 0x30($s0)
    sll $v0, $v0, 17
    and $v0, $v0, $a1
    sw $v0, 0x74($v1)
    lw $v0, 0x30($s0)
    sw $zero, 0x78($v0)
    lw $v0, 0x30($s0)
    sw $zero, 0x7C($v0)
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 2f
     nop
    jal PictureAlloc
     li $a0, 0x20
    addu $s1, $v0, $zero
    beq $s1, $zero, 13f
     addu $a1, $s0, $zero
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
    addu $a1, $s1, $zero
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
    addiu $v0, $s1, 0x10
    sw $a0, 0x0($v1)
    sw $s1, 0x4($v1)
    sw $a1, 0x8($v1)
    sw $v0, 0xC($v1)
2:
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    li $v0, 0x3
    beq $v1, $v0, 6f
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
    lw $v1, 0x24($s0)
    li $v0, 0x3
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    beq $v1, $zero, 3f
     lui $v0, 0xDB06                      # 0xDB060004
    ori $v0, $v0, 0x4
    sw $v0, 0x10($a0)
    lw $v1, 0x24($s0)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $v1, 0x14($a0)
3:
    lw $v0, 0x28($s0)
    beq $v0, $zero, 4f
     lui $v0, 0xDB06                      # 0xDB060008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x8
    sw $v0, 0x0($v1)
    lw $a0, 0x28($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
4:
    lw $v0, 0x2C($s0)
    beq $v0, $zero, 5f
     lui $v0, 0xDB06                      # 0xDB06000C
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0xC
    sw $v0, 0x0($v1)
    lw $a0, 0x2C($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
5:
    lw $v0, 0x24($s0)
    lw $v1, 0x28($s0)
    lw $a0, 0x2C($s0)
    lui $at, %hi(segment1_set)
    sw $v0, %lo(segment1_set)($at)
    lui $at, %hi(segment2_set)
    sw $v1, %lo(segment2_set)($at)
    lui $at, %hi(segment3_set)
    j 12f
     sw $a0, %lo(segment3_set)($at)
6:
    lw $v1, 0x24($s0)
    lui $v0, %hi(segment1_set)
    lw $v0, %lo(segment1_set)($v0)
    beq $v1, $v0, 8f
     nop
    beq $v1, $zero, 7f
     lui $v0, 0xDB06                      # 0xDB060004
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x4
    sw $v0, 0x0($v1)
    lw $a0, 0x24($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
7:
    lw $v0, 0x24($s0)
    lui $at, %hi(segment1_set)
    sw $v0, %lo(segment1_set)($at)
8:
    lw $v1, 0x28($s0)
    lui $v0, %hi(segment2_set)
    lw $v0, %lo(segment2_set)($v0)
    beq $v1, $v0, 10f
     nop
    beq $v1, $zero, 9f
     lui $v0, 0xDB06                      # 0xDB060008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x8
    sw $v0, 0x0($v1)
    lw $a0, 0x28($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
9:
    lw $v0, 0x28($s0)
    lui $at, %hi(segment2_set)
    sw $v0, %lo(segment2_set)($at)
10:
    lw $v1, 0x2C($s0)
    lui $v0, %hi(segment3_set)
    lw $v0, %lo(segment3_set)($v0)
    beq $v1, $v0, 12f
     nop
    beq $v1, $zero, 11f
     lui $v0, 0xDB06                      # 0xDB06000C
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0xC
    sw $v0, 0x0($v1)
    lw $a0, 0x2C($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
11:
    lw $v0, 0x2C($s0)
    lui $at, %hi(segment3_set)
    sw $v0, %lo(segment3_set)($at)
12:
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, %hi(view_turn_matrix)
    lw $a0, %lo(view_turn_matrix)($a0)
    lui $v0, 0xDA38                      # 0xDA380003
    ori $v0, $v0, 0x3
    sw $v0, 0x0($v1)
    lw $a1, 0x30($s0)
    lui $v0, 0xDA38                      # 0xDA380001
    ori $v0, $v0, 0x1
    sw $v0, 0x8($v1)
    sw $a0, 0xC($v1)
    sw $v0, 0x10($v1)
    sw $a1, 0x4($v1)
    lw $a0, 0x30($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $a0, $a0, 0x40
    sw $a0, 0x14($v1)
13:
    lw $ra, 0x90($sp)
    lw $s1, 0x8C($sp)
    lw $s0, 0x88($sp)
    jr $ra
     addiu $sp, $sp, 0x98

# @routine 8006405C FacingModelDrawFirst
# WHAT IT DOES: Draws the first pass of a model that turns along with the view, if it is in sight.
# HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with FacingModelSetUp, then calls
#   the list.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.FacingModelDrawFirst, "ax", @progbits
.globl FacingModelDrawFirst
FacingModelDrawFirst:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal PlaceTooFar
     addiu $a0, $s0, 0x14
    bne $v0, $zero, 1f
     nop
    jal FacingModelSetUp
     addu $a0, $s0, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0x4($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800640BC FacingModelDrawSecond
# WHAT IT DOES: Draws the second pass of a model that turns along with the view, if it is in sight.
# HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with FacingModelSetUp, then calls
#   the list.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.FacingModelDrawSecond, "ax", @progbits
.globl FacingModelDrawSecond
FacingModelDrawSecond:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal PlaceTooFar
     addiu $a0, $s0, 0x14
    bne $v0, $zero, 1f
     nop
    jal FacingModelSetUp
     addu $a0, $s0, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0x8($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8006411C FacingModelDrawThird
# WHAT IT DOES: Draws the third pass of a model that turns along with the view, if it is in sight.
# HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with FacingModelSetUp, then calls
#   the list.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.FacingModelDrawThird, "ax", @progbits
.globl FacingModelDrawThird
FacingModelDrawThird:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal PlaceTooFar
     addiu $a0, $s0, 0x14
    bne $v0, $zero, 1f
     nop
    jal FacingModelSetUp
     addu $a0, $s0, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0xC($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8006417C FacingModelShow
# WHAT IT DOES: Has a model that turns along with the view, when it is in sight, drawn in this frame.
# HOW: Queues a routine for each pass it has a list for. Its matrix is made anew.
# Entry: the view, the model. Exit: the view's queue.
.section .text.FacingModelShow, "ax", @progbits
.globl FacingModelShow
FacingModelShow:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x20($s0)
    sw $zero, 0x30($s0)
    lw $v0, 0x4($v0)
    beq $v0, $zero, 1f
     addu $s1, $a0, $zero
    andi $a0, $s1, 0xFFFF
    li $a1, 0x1
    lui $a2, %hi(FacingModelDrawFirst)
    addiu $a2, $a2, %lo(FacingModelDrawFirst)
    jal DrawAdd
     addu $a3, $s0, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x8($v0)
    beq $v0, $zero, 2f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x3
    lui $a2, %hi(FacingModelDrawSecond)
    addiu $a2, $a2, %lo(FacingModelDrawSecond)
    jal DrawAdd
     addu $a3, $s0, $zero
2:
    lw $v0, 0x20($s0)
    lw $v0, 0xC($v0)
    beq $v0, $zero, 3f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x5
    lui $a2, %hi(FacingModelDrawThird)
    addiu $a2, $a2, %lo(FacingModelDrawThird)
    jal DrawAdd
     addu $a3, $s0, $zero
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80064218 ModelRowSetUp
# WHAT IT DOES: Sets the display list up for a row of models.
# HOW: Takes the memory for all their matrices at once and makes them, the first time in a frame. The segments are
#   those of
#   the first model. Without memory for them nothing is done.
# Entry: the first model. Exit: the matrices; draw_list_end moves on; the segments and drawn_last as set.
.section .text.ModelRowSetUp, "ax", @progbits
.globl ModelRowSetUp
ModelRowSetUp:
    addiu $sp, $sp, -0x68
    sw $s2, 0x60($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x64($sp)
    sw $s1, 0x5C($sp)
    sw $s0, 0x58($sp)
    lw $v0, 0x30($s2)
    bne $v0, $zero, 2f
     nop
    lbu $a0, 0x37($s2)
    jal PictureAlloc
     sll $a0, $a0, 6
    beq $v0, $zero, 6f
     sw $v0, 0x30($s2)
    lbu $v0, 0x37($s2)
    blez $v0, 2f
     addu $s1, $zero, $zero
    addu $s0, $s2, $zero
1:
    lw $a1, 0x30($s2)
    addu $a0, $s0, $zero
    sll $v0, $s1, 6
    addu $a1, $a1, $v0
    jal MatrixFromXformSmall
     sw $a1, 0x30($s0)
    lbu $v0, 0x37($s2)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x3C
2:
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    li $v0, 0x3
    beq $v1, $v0, 6f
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
    lw $v1, 0x24($s2)
    li $v0, 0x3
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    beq $v1, $zero, 3f
     lui $v0, 0xDB06                      # 0xDB060004
    ori $v0, $v0, 0x4
    sw $v0, 0x10($a0)
    lw $v1, 0x24($s2)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $v1, 0x14($a0)
3:
    lw $v0, 0x28($s2)
    beq $v0, $zero, 4f
     lui $v0, 0xDB06                      # 0xDB060008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x8
    sw $v0, 0x0($v1)
    lw $a0, 0x28($s2)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
4:
    lw $v0, 0x2C($s2)
    beq $v0, $zero, 5f
     lui $v0, 0xDB06                      # 0xDB06000C
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0xC
    sw $v0, 0x0($v1)
    lw $a0, 0x2C($s2)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
5:
    lw $v0, 0x24($s2)
    lw $v1, 0x28($s2)
    lw $a0, 0x2C($s2)
    lui $at, %hi(segment1_set)
    sw $v0, %lo(segment1_set)($at)
    lui $at, %hi(segment2_set)
    sw $v1, %lo(segment2_set)($at)
    lui $at, %hi(segment3_set)
    sw $a0, %lo(segment3_set)($at)
6:
    lw $ra, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 800643AC ModelRowMemberSetUp
# WHAT IT DOES: Sets the display list up for one model of a row.
# HOW: Sets its segments that are not set yet and its matrix. If it shines, the mirror directions are made for the
#   first
#   model of the row, not for itself.
# Entry: the first model, which one. Exit: draw_list_end moves on; the segments and drawn_last as set.
.section .text.ModelRowMemberSetUp, "ax", @progbits
.globl ModelRowMemberSetUp
ModelRowMemberSetUp:
    addiu $sp, $sp, -0xA0
    sw $s3, 0x94($sp)
    addu $s3, $a0, $zero
    sw $s0, 0x88($sp)
    addu $s0, $a1, $zero
    sll $v0, $s0, 4
    subu $v0, $v0, $s0
    sll $v0, $v0, 2
    sw $s2, 0x90($sp)
    addu $s2, $v0, $s3
    sw $ra, 0x98($sp)
    sw $s1, 0x8C($sp)
    lw $v0, 0x20($s2)
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1f
     nop
    jal PictureAlloc
     li $a0, 0x20
    addu $s1, $v0, $zero
    beq $s1, $zero, 8f
     addu $a1, $s3, $zero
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
    addu $a1, $s1, $zero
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
    addiu $v0, $s1, 0x10
    sw $a0, 0x0($v1)
    sw $s1, 0x4($v1)
    sw $a1, 0x8($v1)
    sw $v0, 0xC($v1)
1:
    lw $v1, 0x24($s2)
    lui $v0, %hi(segment1_set)
    lw $v0, %lo(segment1_set)($v0)
    beql $v1, $v0, 3f
     sll $v0, $s0, 4
    beq $v1, $zero, 2f
     lui $v0, 0xDB06                      # 0xDB060004
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x4
    sw $v0, 0x0($v1)
    lw $a0, 0x24($s2)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
2:
    lw $v0, 0x24($s2)
    lui $at, %hi(segment1_set)
    sw $v0, %lo(segment1_set)($at)
    sll $v0, $s0, 4
3:
    subu $v0, $v0, $s0
    sll $v0, $v0, 2
    addu $a1, $v0, $s3
    lw $v1, 0x28($a1)
    lui $v0, %hi(segment2_set)
    lw $v0, %lo(segment2_set)($v0)
    beql $v1, $v0, 5f
     sll $v0, $s0, 4
    beq $v1, $zero, 4f
     lui $v0, 0xDB06                      # 0xDB060008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x8
    sw $v0, 0x0($v1)
    lw $a0, 0x28($a1)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
4:
    lw $v0, 0x28($a1)
    lui $at, %hi(segment2_set)
    sw $v0, %lo(segment2_set)($at)
    sll $v0, $s0, 4
5:
    subu $v0, $v0, $s0
    sll $v0, $v0, 2
    addu $a1, $v0, $s3
    lw $v1, 0x2C($a1)
    lui $v0, %hi(segment3_set)
    lw $v0, %lo(segment3_set)($v0)
    beq $v1, $v0, 7f
     nop
    beq $v1, $zero, 6f
     lui $v0, 0xDB06                      # 0xDB06000C
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0xC
    sw $v0, 0x0($v1)
    lw $a0, 0x2C($a1)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
6:
    lw $v0, 0x2C($a1)
    lui $at, %hi(segment3_set)
    sw $v0, %lo(segment3_set)($at)
7:
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDA38                      # 0xDA380003
    ori $v0, $v0, 0x3
    sw $v0, 0x0($v1)
    sll $v0, $s0, 4
    subu $v0, $v0, $s0
    sll $v0, $v0, 2
    addu $v0, $v0, $s3
    lw $a0, 0x30($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
8:
    lw $ra, 0x98($sp)
    lw $s3, 0x94($sp)
    lw $s2, 0x90($sp)
    lw $s1, 0x8C($sp)
    lw $s0, 0x88($sp)
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 80064628 ModelRowDrawFirst
# WHAT IT DOES: Draws the first pass of a row of models.
# HOW: Sets things up with ModelRowSetUp, then takes each model that has a list for this pass.
# Entry: the first model. Exit: draw_list_end moves on.
.section .text.ModelRowDrawFirst, "ax", @progbits
.globl ModelRowDrawFirst
ModelRowDrawFirst:
    addiu $sp, $sp, -0x70
    sw $s2, 0x60($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x68($sp)
    sw $s3, 0x64($sp)
    sw $s1, 0x5C($sp)
    jal ModelRowSetUp
     sw $s0, 0x58($sp)
    lbu $v0, 0x37($s2)
    blez $v0, 3f
     addu $s1, $zero, $zero
    lui $s3, 0xDE00                      # 0xDE000000
    addu $s0, $s2, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x4($v0)
    beq $v0, $zero, 2f
     addu $a0, $s2, $zero
    jal ModelRowMemberSetUp
     addu $a1, $s1, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    sw $s3, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0x4($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
2:
    lbu $v0, 0x37($s2)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x3C
3:
    lw $ra, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 800646C8 ModelRowDrawSecond
# WHAT IT DOES: Draws the second pass of a row of models.
# HOW: Sets things up with ModelRowSetUp, then takes each model that has a list for this pass.
# Entry: the first model. Exit: draw_list_end moves on.
.section .text.ModelRowDrawSecond, "ax", @progbits
.globl ModelRowDrawSecond
ModelRowDrawSecond:
    addiu $sp, $sp, -0x70
    sw $s2, 0x60($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x68($sp)
    sw $s3, 0x64($sp)
    sw $s1, 0x5C($sp)
    jal ModelRowSetUp
     sw $s0, 0x58($sp)
    lbu $v0, 0x37($s2)
    blez $v0, 3f
     addu $s1, $zero, $zero
    lui $s3, 0xDE00                      # 0xDE000000
    addu $s0, $s2, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x8($v0)
    beq $v0, $zero, 2f
     addu $a0, $s2, $zero
    jal ModelRowMemberSetUp
     addu $a1, $s1, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    sw $s3, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0x8($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
2:
    lbu $v0, 0x37($s2)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x3C
3:
    lw $ra, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80064768 ModelRowDrawThird
# WHAT IT DOES: Draws the third pass of a row of models.
# HOW: Sets things up with ModelRowSetUp, then takes each model that has a list for this pass.
# Entry: the first model. Exit: draw_list_end moves on.
.section .text.ModelRowDrawThird, "ax", @progbits
.globl ModelRowDrawThird
ModelRowDrawThird:
    addiu $sp, $sp, -0x70
    sw $s2, 0x60($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x68($sp)
    sw $s3, 0x64($sp)
    sw $s1, 0x5C($sp)
    jal ModelRowSetUp
     sw $s0, 0x58($sp)
    lbu $v0, 0x37($s2)
    blez $v0, 3f
     addu $s1, $zero, $zero
    lui $s3, 0xDE00                      # 0xDE000000
    addu $s0, $s2, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0xC($v0)
    beq $v0, $zero, 2f
     addu $a0, $s2, $zero
    jal ModelRowMemberSetUp
     addu $a1, $s1, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    sw $s3, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0xC($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
2:
    lbu $v0, 0x37($s2)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x3C
3:
    lw $ra, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80064808 ModelRowShow
# WHAT IT DOES: Has a row of models drawn in this frame.
# HOW: Queues a routine for each pass that any of them has a list for. Their matrices are made anew.
# Entry: the view, the first model, how many. Exit: the view's queue.
.section .text.ModelRowShow, "ax", @progbits
.globl ModelRowShow
ModelRowShow:
    addiu $sp, $sp, -0x28
    sw $s2, 0x20($sp)
    addu $s2, $a0, $zero
    sw $s1, 0x1C($sp)
    addu $s1, $a1, $zero
    addu $a1, $zero, $zero
    sw $s0, 0x18($sp)
    addu $s0, $zero, $zero
    sw $ra, 0x24($sp)
    blez $a2, 5f
     sb $a2, 0x37($s1)
    addu $a0, $s1, $zero
1:
    lw $v1, 0x20($a0)
    sw $zero, 0x30($a0)
    lw $v0, 0x4($v1)
    bnel $v0, $zero, 2f
     ori $s0, $s0, 0x1
2:
    lw $v0, 0x8($v1)
    bnel $v0, $zero, 3f
     ori $s0, $s0, 0x2
3:
    lw $v0, 0xC($v1)
    bnel $v0, $zero, 4f
     ori $s0, $s0, 0x4
4:
    addiu $a1, $a1, 0x1
    slt $v0, $a1, $a2
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x3C
5:
    andi $v0, $s0, 0x1
    beq $v0, $zero, 6f
     andi $a0, $s2, 0xFFFF
    li $a1, 0x1
    lui $a2, %hi(ModelRowDrawFirst)
    addiu $a2, $a2, %lo(ModelRowDrawFirst)
    jal DrawAdd
     addu $a3, $s1, $zero
6:
    andi $v0, $s0, 0x2
    beq $v0, $zero, 7f
     andi $a0, $s2, 0xFFFF
    li $a1, 0x3
    lui $a2, %hi(ModelRowDrawSecond)
    addiu $a2, $a2, %lo(ModelRowDrawSecond)
    jal DrawAdd
     addu $a3, $s1, $zero
7:
    andi $v0, $s0, 0x4
    beq $v0, $zero, 8f
     andi $a0, $s2, 0xFFFF
    li $a1, 0x5
    lui $a2, %hi(ModelRowDrawThird)
    addiu $a2, $a2, %lo(ModelRowDrawThird)
    jal DrawAdd
     addu $a3, $s1, $zero
8:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800648EC LitSingleSetUp
# WHAT IT DOES: Sets the display list up for a model with lights of its own.
# HOW: As FullModelSetUp, but with the matrix of MatrixFromXformSmall, and gives the lights the model's colours.
# Entry: the model. Exit: draw_list_end moves on; the segments and drawn_last as set.
.section .text.LitSingleSetUp, "ax", @progbits
.globl LitSingleSetUp
LitSingleSetUp:
    addiu $sp, $sp, -0x98
    sw $s0, 0x88($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x90($sp)
    sw $s1, 0x8C($sp)
    lw $v0, 0x30($s0)
    bne $v0, $zero, 1f
     nop
    jal PictureAlloc
     li $a0, 0x40
    beq $v0, $zero, 10f
     sw $v0, 0x30($s0)
    addu $a0, $s0, $zero
    jal MatrixFromXformSmall
     addu $a1, $v0, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 2f
     nop
    jal PictureAlloc
     li $a0, 0x20
    addu $s1, $v0, $zero
    beq $s1, $zero, 10f
     addu $a1, $s0, $zero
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
    addu $a1, $s1, $zero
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
    addiu $v0, $s1, 0x10
    sw $a0, 0x0($v1)
    sw $s1, 0x4($v1)
    sw $a1, 0x8($v1)
    sw $v0, 0xC($v1)
2:
    lui $v1, %hi(drawn_last)
    lh $v1, %lo(drawn_last)($v1)
    li $v0, 0x3
    beq $v1, $v0, 5f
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
    lw $v1, 0x24($s0)
    li $v0, 0x3
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    beq $v1, $zero, 3f
     lui $v0, 0xDB06                      # 0xDB060004
    ori $v0, $v0, 0x4
    sw $v0, 0x10($a0)
    lw $v1, 0x24($s0)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $v1, 0x14($a0)
3:
    lw $v0, 0x28($s0)
    beq $v0, $zero, 4f
     lui $v0, 0xDB06                      # 0xDB060008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x8
    sw $v0, 0x0($v1)
    lw $a0, 0x28($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
4:
    lw $v0, 0x2C($s0)
    beq $v0, $zero, 9f
     lui $a3, 0xDB0A                      # 0xDB0A0000
    j 8f
     nop
5:
    lw $v1, 0x24($s0)
    beq $v1, $zero, 6f
     nop
    lui $v0, %hi(segment1_set)
    lw $v0, %lo(segment1_set)($v0)
    beq $v1, $v0, 6f
     lui $v0, 0xDB06                      # 0xDB060004
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x4
    sw $v0, 0x0($v1)
    lw $a0, 0x24($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
6:
    lw $v1, 0x28($s0)
    beq $v1, $zero, 7f
     nop
    lui $v0, %hi(segment2_set)
    lw $v0, %lo(segment2_set)($v0)
    beq $v1, $v0, 7f
     lui $v0, 0xDB06                      # 0xDB060008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x8
    sw $v0, 0x0($v1)
    lw $a0, 0x28($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
7:
    lw $v1, 0x2C($s0)
    beq $v1, $zero, 9f
     lui $a3, 0xDB0A                      # 0xDB0A0000
    lui $v0, %hi(segment3_set)
    lw $v0, %lo(segment3_set)($v0)
    beq $v1, $v0, 9f
     nop
8:
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDB06                      # 0xDB06000C
    ori $v0, $v0, 0xC
    sw $v0, 0x0($v1)
    lw $a0, 0x2C($s0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
    lui $a3, 0xDB0A                      # 0xDB0A0004
9:
    lw $v0, 0x24($s0)
    lw $v1, 0x28($s0)
    lw $a1, 0x2C($s0)
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    ori $a3, $a3, 0x4
    lui $t0, 0xDB0A                      # 0xDB0A0000
    lui $at, %hi(segment1_set)
    sw $v0, %lo(segment1_set)($at)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDB0A                      # 0xDB0A0000
    lui $at, %hi(segment2_set)
    sw $v1, %lo(segment2_set)($at)
    lui $at, %hi(segment3_set)
    sw $a1, %lo(segment3_set)($at)
    sw $v0, 0x0($a0)
    lbu $v0, 0x34($s0)
    lbu $a1, 0x35($s0)
    lbu $a2, 0x36($s0)
    ori $t0, $t0, 0x18
    addiu $v1, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a3, 0x8($a0)
    sll $v0, $v0, 24
    sll $a1, $a1, 16
    or $v0, $v0, $a1
    sll $a2, $a2, 8
    or $v0, $v0, $a2
    sw $v0, 0x4($a0)
    lbu $v0, 0x34($s0)
    lbu $a1, 0x35($s0)
    lbu $a2, 0x36($s0)
    lui $a3, 0xDB0A                      # 0xDB0A0000
    addiu $v1, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x10($a0)
    sll $v0, $v0, 24
    sll $a1, $a1, 16
    or $v0, $v0, $a1
    sll $a2, $a2, 8
    or $v0, $v0, $a2
    sw $v0, 0xC($a0)
    lbu $v0, 0x38($s0)
    lbu $a1, 0x39($s0)
    lbu $a2, 0x3A($s0)
    ori $a3, $a3, 0x1C
    addiu $v1, $a0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a3, 0x18($a0)
    sll $v0, $v0, 24
    sll $a1, $a1, 16
    or $v0, $v0, $a1
    sll $a2, $a2, 8
    or $v0, $v0, $a2
    sw $v0, 0x14($a0)
    lbu $v0, 0x38($s0)
    lbu $v1, 0x39($s0)
    lbu $a1, 0x3A($s0)
    lui $a2, 0xDA38                      # 0xDA380003
    ori $a2, $a2, 0x3
    sw $a2, 0x20($a0)
    sll $v0, $v0, 24
    sll $v1, $v1, 16
    or $v0, $v0, $v1
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0x1C($a0)
    lw $v1, 0x30($s0)
    addiu $v0, $a0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $v1, 0x24($a0)
10:
    lw $ra, 0x90($sp)
    lw $s1, 0x8C($sp)
    lw $s0, 0x88($sp)
    jr $ra
     addiu $sp, $sp, 0x98

# @routine 80064CF4 LitSingleDrawFirst
# WHAT IT DOES: Draws the first pass of a model with lights of its own.
# HOW: Sets things up with LitSingleSetUp, then calls the list. Afterwards the lights have the view's own colours again.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.LitSingleDrawFirst, "ax", @progbits
.globl LitSingleDrawFirst
LitSingleDrawFirst:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal LitSingleSetUp
     addu $s0, $a0, $zero
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v0, 0xDE00                      # 0xDE000000
    lui $t0, 0xDB0A                      # 0xDB0A0004
    sw $v0, 0x0($a1)
    lw $v0, 0x20($s0)
    ori $t0, $t0, 0x4
    lui $a3, %hi(view_now)
    lw $a3, %lo(view_now)($a3)
    lw $v1, 0x4($v0)
    lui $t1, 0xDB0A                      # 0xDB0A0000
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDB0A                      # 0xDB0A0000
    sw $v0, 0x8($a1)
    sw $v1, 0x4($a1)
    lbu $v0, 0x148($a3)
    lbu $a0, 0x149($a3)
    lbu $a2, 0x14A($a3)
    ori $t1, $t1, 0x18
    addiu $v1, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x10($a1)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a2, $a2, 8
    or $v0, $v0, $a2
    sw $v0, 0xC($a1)
    lbu $v0, 0x148($a3)
    lbu $a0, 0x149($a3)
    lbu $a2, 0x14A($a3)
    lui $t0, 0xDB0A                      # 0xDB0A0000
    addiu $v1, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t1, 0x18($a1)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a2, $a2, 8
    or $v0, $v0, $a2
    sw $v0, 0x14($a1)
    lbu $v0, 0x158($a3)
    lbu $a0, 0x159($a3)
    lbu $a2, 0x15A($a3)
    ori $t0, $t0, 0x1C
    addiu $v1, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x20($a1)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a2, $a2, 8
    or $v0, $v0, $a2
    sw $v0, 0x1C($a1)
    lbu $v0, 0x158($a3)
    lbu $v1, 0x159($a3)
    lbu $a0, 0x15A($a3)
    sll $v0, $v0, 24
    sll $v1, $v1, 16
    or $v0, $v0, $v1
    sll $a0, $a0, 8
    or $v0, $v0, $a0
    sw $v0, 0x24($a1)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80064E34 LitSingleDrawSecond
# WHAT IT DOES: Draws the second pass of a model with lights of its own.
# HOW: Sets things up with LitSingleSetUp, then calls the list. Afterwards the lights have the view's own colours again.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.LitSingleDrawSecond, "ax", @progbits
.globl LitSingleDrawSecond
LitSingleDrawSecond:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal LitSingleSetUp
     addu $s0, $a0, $zero
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v0, 0xDE00                      # 0xDE000000
    lui $t0, 0xDB0A                      # 0xDB0A0004
    sw $v0, 0x0($a1)
    lw $v0, 0x20($s0)
    ori $t0, $t0, 0x4
    lui $a3, %hi(view_now)
    lw $a3, %lo(view_now)($a3)
    lw $v1, 0x8($v0)
    lui $t1, 0xDB0A                      # 0xDB0A0000
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDB0A                      # 0xDB0A0000
    sw $v0, 0x8($a1)
    sw $v1, 0x4($a1)
    lbu $v0, 0x148($a3)
    lbu $a0, 0x149($a3)
    lbu $a2, 0x14A($a3)
    ori $t1, $t1, 0x18
    addiu $v1, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x10($a1)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a2, $a2, 8
    or $v0, $v0, $a2
    sw $v0, 0xC($a1)
    lbu $v0, 0x148($a3)
    lbu $a0, 0x149($a3)
    lbu $a2, 0x14A($a3)
    lui $t0, 0xDB0A                      # 0xDB0A0000
    addiu $v1, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t1, 0x18($a1)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a2, $a2, 8
    or $v0, $v0, $a2
    sw $v0, 0x14($a1)
    lbu $v0, 0x158($a3)
    lbu $a0, 0x159($a3)
    lbu $a2, 0x15A($a3)
    ori $t0, $t0, 0x1C
    addiu $v1, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x20($a1)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a2, $a2, 8
    or $v0, $v0, $a2
    sw $v0, 0x1C($a1)
    lbu $v0, 0x158($a3)
    lbu $v1, 0x159($a3)
    lbu $a0, 0x15A($a3)
    sll $v0, $v0, 24
    sll $v1, $v1, 16
    or $v0, $v0, $v1
    sll $a0, $a0, 8
    or $v0, $v0, $a0
    sw $v0, 0x24($a1)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80064F74 LitSingleDrawThird
# WHAT IT DOES: Draws the third pass of a model with lights of its own.
# HOW: Sets things up with LitSingleSetUp, then calls the list. Afterwards the lights have the view's own colours again.
# Entry: the model. Exit: draw_list_end moves on.
.section .text.LitSingleDrawThird, "ax", @progbits
.globl LitSingleDrawThird
LitSingleDrawThird:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal LitSingleSetUp
     addu $s0, $a0, $zero
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v0, 0xDE00                      # 0xDE000000
    lui $t0, 0xDB0A                      # 0xDB0A0004
    sw $v0, 0x0($a1)
    lw $v0, 0x20($s0)
    ori $t0, $t0, 0x4
    lui $a3, %hi(view_now)
    lw $a3, %lo(view_now)($a3)
    lw $v1, 0xC($v0)
    lui $t1, 0xDB0A                      # 0xDB0A0000
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDB0A                      # 0xDB0A0000
    sw $v0, 0x8($a1)
    sw $v1, 0x4($a1)
    lbu $v0, 0x148($a3)
    lbu $a0, 0x149($a3)
    lbu $a2, 0x14A($a3)
    ori $t1, $t1, 0x18
    addiu $v1, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x10($a1)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a2, $a2, 8
    or $v0, $v0, $a2
    sw $v0, 0xC($a1)
    lbu $v0, 0x148($a3)
    lbu $a0, 0x149($a3)
    lbu $a2, 0x14A($a3)
    lui $t0, 0xDB0A                      # 0xDB0A0000
    addiu $v1, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t1, 0x18($a1)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a2, $a2, 8
    or $v0, $v0, $a2
    sw $v0, 0x14($a1)
    lbu $v0, 0x158($a3)
    lbu $a0, 0x159($a3)
    lbu $a2, 0x15A($a3)
    ori $t0, $t0, 0x1C
    addiu $v1, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x20($a1)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a2, $a2, 8
    or $v0, $v0, $a2
    sw $v0, 0x1C($a1)
    lbu $v0, 0x158($a3)
    lbu $v1, 0x159($a3)
    lbu $a0, 0x15A($a3)
    sll $v0, $v0, 24
    sll $v1, $v1, 16
    or $v0, $v0, $v1
    sll $a0, $a0, 8
    or $v0, $v0, $a0
    sw $v0, 0x24($a1)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800650B4 LitSingleShow
# WHAT IT DOES: Has a model with lights of its own drawn in this frame.
# HOW: Queues a routine for each pass it has a list for. Its matrix is made anew.
# Entry: the view, the model. Exit: the view's queue.
.section .text.LitSingleShow, "ax", @progbits
.globl LitSingleShow
LitSingleShow:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x20($s0)
    sw $zero, 0x30($s0)
    lw $v0, 0x4($v0)
    beq $v0, $zero, 1f
     addu $s1, $a0, $zero
    andi $a0, $s1, 0xFFFF
    li $a1, 0x1
    lui $a2, %hi(LitSingleDrawFirst)
    addiu $a2, $a2, %lo(LitSingleDrawFirst)
    jal DrawAdd
     addu $a3, $s0, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x8($v0)
    beq $v0, $zero, 2f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x3
    lui $a2, %hi(LitSingleDrawSecond)
    addiu $a2, $a2, %lo(LitSingleDrawSecond)
    jal DrawAdd
     addu $a3, $s0, $zero
2:
    lw $v0, 0x20($s0)
    lw $v0, 0xC($v0)
    beq $v0, $zero, 3f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x5
    lui $a2, %hi(LitSingleDrawThird)
    addiu $a2, $a2, %lo(LitSingleDrawThird)
    jal DrawAdd
     addu $a3, $s0, $zero
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80065150 LitModelDrawFirst
# WHAT IT DOES: Draws the first pass of a row of models with lights of their own.
# HOW: Sets things up with ModelRowSetUp, then takes each model that has a list for this pass. The lights have the
#   colours of the
#   first model while they are drawn, then the view's own again.
# Entry: the first model. Exit: draw_list_end moves on.
.section .text.LitModelDrawFirst, "ax", @progbits
.globl LitModelDrawFirst
LitModelDrawFirst:
    addiu $sp, $sp, -0x70
    sw $s2, 0x60($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x68($sp)
    sw $s3, 0x64($sp)
    sw $s1, 0x5C($sp)
    jal ModelRowSetUp
     sw $s0, 0x58($sp)
    lui $a3, 0xDB0A                      # 0xDB0A0004
    lui $a2, %hi(draw_list_end)
    lw $a2, %lo(draw_list_end)($a2)
    ori $a3, $a3, 0x4
    lui $t0, 0xDB0A                      # 0xDB0A0000
    addiu $v0, $a2, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDB0A                      # 0xDB0A0000
    sw $v0, 0x0($a2)
    lbu $v0, 0x34($s2)
    lbu $a0, 0x35($s2)
    lbu $a1, 0x36($s2)
    ori $t0, $t0, 0x18
    addiu $v1, $a2, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a3, 0x8($a2)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0x4($a2)
    lbu $v0, 0x34($s2)
    lbu $a0, 0x35($s2)
    lbu $a1, 0x36($s2)
    lui $a3, 0xDB0A                      # 0xDB0A0000
    addiu $v1, $a2, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x10($a2)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0xC($a2)
    lbu $v0, 0x38($s2)
    lbu $a0, 0x39($s2)
    lbu $a1, 0x3A($s2)
    ori $a3, $a3, 0x1C
    addiu $v1, $a2, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a3, 0x18($a2)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0x14($a2)
    lbu $v0, 0x38($s2)
    lbu $v1, 0x39($s2)
    lbu $a0, 0x3A($s2)
    sll $v0, $v0, 24
    sll $v1, $v1, 16
    or $v0, $v0, $v1
    sll $a0, $a0, 8
    or $v0, $v0, $a0
    sw $v0, 0x1C($a2)
    lbu $v0, 0x37($s2)
    blez $v0, 3f
     addu $s1, $zero, $zero
    lui $s3, 0xDE00                      # 0xDE000000
    addu $s0, $s2, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x4($v0)
    beq $v0, $zero, 2f
     addu $a0, $s2, $zero
    jal ModelRowMemberSetUp
     addu $a1, $s1, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    sw $s3, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0x4($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
2:
    lbu $v0, 0x37($s2)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x3C
3:
    lui $t0, 0xDB0A                      # 0xDB0A0004
    ori $t0, $t0, 0x4
    lui $a3, %hi(draw_list_end)
    lw $a3, %lo(draw_list_end)($a3)
    lui $a2, %hi(view_now)
    lw $a2, %lo(view_now)($a2)
    lui $t1, 0xDB0A                      # 0xDB0A0000
    addiu $v0, $a3, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDB0A                      # 0xDB0A0000
    sw $v0, 0x0($a3)
    lbu $v0, 0x148($a2)
    lbu $a0, 0x149($a2)
    lbu $a1, 0x14A($a2)
    ori $t1, $t1, 0x18
    addiu $v1, $a3, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x8($a3)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0x4($a3)
    lbu $v0, 0x148($a2)
    lbu $a0, 0x149($a2)
    lbu $a1, 0x14A($a2)
    lui $t0, 0xDB0A                      # 0xDB0A0000
    addiu $v1, $a3, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t1, 0x10($a3)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0xC($a3)
    lbu $v0, 0x158($a2)
    lbu $a0, 0x159($a2)
    lbu $a1, 0x15A($a2)
    ori $t0, $t0, 0x1C
    addiu $v1, $a3, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x18($a3)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0x14($a3)
    lbu $v0, 0x158($a2)
    lbu $v1, 0x159($a2)
    lbu $a0, 0x15A($a2)
    sll $v0, $v0, 24
    sll $v1, $v1, 16
    or $v0, $v0, $v1
    sll $a0, $a0, 8
    or $v0, $v0, $a0
    sw $v0, 0x1C($a3)
    lw $ra, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 800653E0 LitModelDrawSecond
# WHAT IT DOES: Draws the second pass of a row of models with lights of their own.
# HOW: Sets things up with ModelRowSetUp, then takes each model that has a list for this pass. The lights have the
#   colours of the
#   first model while they are drawn, then the view's own again.
# Entry: the first model. Exit: draw_list_end moves on.
.section .text.LitModelDrawSecond, "ax", @progbits
.globl LitModelDrawSecond
LitModelDrawSecond:
    addiu $sp, $sp, -0x70
    sw $s2, 0x60($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x68($sp)
    sw $s3, 0x64($sp)
    sw $s1, 0x5C($sp)
    jal ModelRowSetUp
     sw $s0, 0x58($sp)
    lui $a3, 0xDB0A                      # 0xDB0A0004
    lui $a2, %hi(draw_list_end)
    lw $a2, %lo(draw_list_end)($a2)
    ori $a3, $a3, 0x4
    lui $t0, 0xDB0A                      # 0xDB0A0000
    addiu $v0, $a2, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDB0A                      # 0xDB0A0000
    sw $v0, 0x0($a2)
    lbu $v0, 0x34($s2)
    lbu $a0, 0x35($s2)
    lbu $a1, 0x36($s2)
    ori $t0, $t0, 0x18
    addiu $v1, $a2, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a3, 0x8($a2)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0x4($a2)
    lbu $v0, 0x34($s2)
    lbu $a0, 0x35($s2)
    lbu $a1, 0x36($s2)
    lui $a3, 0xDB0A                      # 0xDB0A0000
    addiu $v1, $a2, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x10($a2)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0xC($a2)
    lbu $v0, 0x38($s2)
    lbu $a0, 0x39($s2)
    lbu $a1, 0x3A($s2)
    ori $a3, $a3, 0x1C
    addiu $v1, $a2, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a3, 0x18($a2)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0x14($a2)
    lbu $v0, 0x38($s2)
    lbu $v1, 0x39($s2)
    lbu $a0, 0x3A($s2)
    sll $v0, $v0, 24
    sll $v1, $v1, 16
    or $v0, $v0, $v1
    sll $a0, $a0, 8
    or $v0, $v0, $a0
    sw $v0, 0x1C($a2)
    lbu $v0, 0x37($s2)
    blez $v0, 3f
     addu $s1, $zero, $zero
    lui $s3, 0xDE00                      # 0xDE000000
    addu $s0, $s2, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x8($v0)
    beq $v0, $zero, 2f
     addu $a0, $s2, $zero
    jal ModelRowMemberSetUp
     addu $a1, $s1, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    sw $s3, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0x8($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
2:
    lbu $v0, 0x37($s2)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x3C
3:
    lui $t0, 0xDB0A                      # 0xDB0A0004
    ori $t0, $t0, 0x4
    lui $a3, %hi(draw_list_end)
    lw $a3, %lo(draw_list_end)($a3)
    lui $a2, %hi(view_now)
    lw $a2, %lo(view_now)($a2)
    lui $t1, 0xDB0A                      # 0xDB0A0000
    addiu $v0, $a3, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDB0A                      # 0xDB0A0000
    sw $v0, 0x0($a3)
    lbu $v0, 0x148($a2)
    lbu $a0, 0x149($a2)
    lbu $a1, 0x14A($a2)
    ori $t1, $t1, 0x18
    addiu $v1, $a3, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x8($a3)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0x4($a3)
    lbu $v0, 0x148($a2)
    lbu $a0, 0x149($a2)
    lbu $a1, 0x14A($a2)
    lui $t0, 0xDB0A                      # 0xDB0A0000
    addiu $v1, $a3, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t1, 0x10($a3)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0xC($a3)
    lbu $v0, 0x158($a2)
    lbu $a0, 0x159($a2)
    lbu $a1, 0x15A($a2)
    ori $t0, $t0, 0x1C
    addiu $v1, $a3, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x18($a3)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0x14($a3)
    lbu $v0, 0x158($a2)
    lbu $v1, 0x159($a2)
    lbu $a0, 0x15A($a2)
    sll $v0, $v0, 24
    sll $v1, $v1, 16
    or $v0, $v0, $v1
    sll $a0, $a0, 8
    or $v0, $v0, $a0
    sw $v0, 0x1C($a3)
    lw $ra, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x70
