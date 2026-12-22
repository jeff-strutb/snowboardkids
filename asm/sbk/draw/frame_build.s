# Building the frame that is drawn. The game's objects hang what they want
# drawn on lists; here the lists are turned into one display list, view by
# view, and handed to the scheduler. There are two frames, built in turn, and
# three framebuffers: while one is drawn the next is already cleared.

.set noreorder
.set noat
.set nomacro

# @routine 80099D10 FrameWriteScene
# WHAT IT DOES: Writes the frame's display list: the whole screen's
#   background, each visible view, what lies over everything and the fade.
# HOW: A view's viewport and matrices are first copied into the frame, since
#   the game goes on changing its own. The view's edges are cleared to the
#   scissor, then come in turn the pictures behind it, the far background with
#   its deeper perspective, the eight lists of the scene, pictures and text
#   over it, and a black rectangle when it fades. The camera's turn and place
#   go in as two projection matrices, so that models need only their own.
# Entry: number, the frame that is built. Exit: nothing; the display list is
#   written on at gfx_next, view_width to view_middle_y end as the whole
#   screen's.
.section .text.FrameWriteScene, "ax", @progbits
.globl FrameWriteScene
FrameWriteScene:
    lui $a3, %hi(frames_built)
    addiu $a3, $a3, %lo(frames_built)
    lh $t6, 0x0($a3)
    addiu $sp, $sp, -0x48
    addiu $t7, $t6, 0x1
    sh $t7, 0x0($a3)
    li $t8, 0x120
    lui $at, %hi(view_width)
    sh $t8, %lo(view_width)($at)
    lui $at, %hi(view_height)
    li $t9, 0xD0
    sh $t9, %lo(view_height)($at)
    lui $at, %hi(view_middle_x)
    li $t6, 0xA0
    sw $s1, 0x24($sp)
    sh $t6, %lo(view_middle_x)($at)
    lui $s1, %hi(gfx_next)
    lui $at, %hi(view_middle_y)
    li $t7, 0x78
    addiu $s1, $s1, %lo(gfx_next)
    sh $t7, %lo(view_middle_y)($at)
    lw $v1, 0x0($s1)
    sw $ra, 0x44($sp)
    addiu $t8, $v1, 0x8
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s0, 0x20($sp)
    swc1 $f21, 0x18($sp)
    swc1 $f20, 0x1C($sp)
    sw $a0, 0x48($sp)
    sw $t8, 0x0($s1)
    lui $t9, 0xE700                      # 0xE7000000
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($s1)
    lui $t8, 0x50                        # 0x005003C0
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    ori $t8, $t8, 0x3C0
    lui $t7, 0xED00                      # 0xED000000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s1)
    lui $t7, %hi(screen_viewport)
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    lui $t6, 0x380                       # 0x03800010
    lui $s0, %hi(back_draw_list)
    ori $t6, $t6, 0x10
    addiu $t7, $t7, %lo(screen_viewport)
    addiu $s0, $s0, %lo(back_draw_list)
    sw $t7, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $t8, 0x0($s0)
    lui $t6, 0x600                       # 0x06000000
    beq $t8, $zero, 1f
     lui $t7, %hi(flat_dl)
    lw $v1, 0x0($s1)
    addiu $t7, $t7, %lo(flat_dl)
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    move $a0, $s0
    sw $t7, 0x4($v1)
    jal DrawQueueRun
     sw $t6, 0x0($v1)
1:
    jal FogWrite
     nop
    li $t8, 0x1
    lui $at, %hi(first_view_of_frame)
    lui $s2, %hi(view_number)
    sb $t8, %lo(first_view_of_frame)($at)
    andi $a0, $zero, 0xFF
    addiu $s2, $s2, %lo(view_number)
    slti $at, $a0, 0x4
    beq $at, $zero, 27f
     sb $zero, 0x0($s2)
    lui $at, 0x4080                      # 4f
    lui $s7, %hi(views)
    lui $s6, %hi(cameras)
    lui $s3, %hi(frame_work)
    mtc1 $at, $f20
    addiu $s3, $s3, %lo(frame_work)
    addiu $s6, $s6, %lo(cameras)
    addiu $s7, $s7, %lo(views)
    lui $fp, 0xFFFF                      # 0xFFFF0000
    li $s4, 0xB0
2:
    multu $a0, $s4
    sll $t8, $a0, 4
    mflo $t9
    addu $v0, $s7, $t9
    lbu $t6, 0x1($v0)
    nop
    beq $t6, $zero, 26f
     nop
    lw $t7, 0x0($s3)
    lw $at, 0x10($v0)
    addu $t9, $t7, $t8
    sw $at, 0x78($t9)
    lw $t7, 0x14($v0)
    lui $t2, %hi(view_width)
    sw $t7, 0x7C($t9)
    lw $at, 0x18($v0)
    lui $t3, %hi(view_height)
    sw $at, 0x80($t9)
    lw $t7, 0x1C($v0)
    lui $t4, 0xFF10                      # 0xFF100000
    sw $t7, 0x84($t9)
    lbu $a0, 0x0($s2)
    lw $t8, 0x0($s3)
    multu $a0, $s4
    sll $t6, $a0, 6
    addu $t9, $t8, $t6
    addiu $t3, $t3, %lo(view_height)
    addiu $t2, $t2, %lo(view_width)
    ori $t4, $t4, 0x13F
    lui $t5, 0xE700                      # 0xE7000000
    mflo $t7
    addu $t8, $s7, $t7
    addiu $t7, $t8, 0x3C
3:
    lw $at, 0x28($t8)
    addiu $t8, $t8, 0xC
    sw $at, 0xB8($t9)
    lw $at, 0x20($t8)
    addiu $t9, $t9, 0xC
    sw $at, 0xB0($t9)
    lw $at, 0x24($t8)
    bne $t8, $t7, 3b
     sw $at, 0xB4($t9)
    lw $at, 0x28($t8)
    nop
    sw $at, 0xB8($t9)
    lbu $a0, 0x0($s2)
    lw $t6, 0x0($s3)
    multu $a0, $s4
    sll $t7, $a0, 6
    addu $t8, $t6, $t7
    mflo $t9
    addu $t6, $s7, $t9
    addiu $t9, $t6, 0x3C
4:
    lw $at, 0x68($t6)
    addiu $t6, $t6, 0xC
    sw $at, 0x1B8($t8)
    lw $at, 0x60($t6)
    addiu $t8, $t8, 0xC
    sw $at, 0x1B0($t8)
    lw $at, 0x64($t6)
    bne $t6, $t9, 4b
     sw $at, 0x1B4($t8)
    lw $at, 0x68($t6)
    nop
    sw $at, 0x1B8($t8)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $a1
    addu $v0, $s7, $a1
    lh $a2, 0xA8($v0)
    lh $t7, 0xAC($v0)
    lh $a3, 0xAA($v0)
    subu $t9, $t7, $a2
    sh $t9, 0x0($t2)
    lh $t6, 0xAE($v0)
    lh $t7, 0x0($t2)
    subu $t8, $t6, $a3
    sh $t8, 0x0($t3)
    bgez $t7, 5f
     sra $t9, $t7, 1
    addiu $at, $t7, 0x1
    sra $t9, $at, 1
5:
    lui $at, %hi(view_middle_x)
    addu $t6, $a2, $t9
    sh $t6, %lo(view_middle_x)($at)
    lh $t8, 0x0($t3)
    nop
    bgez $t8, 6f
     sra $t7, $t8, 1
    addiu $at, $t8, 0x1
    sra $t7, $at, 1
6:
    lui $at, %hi(view_middle_y)
    addu $t9, $a3, $t7
    sh $t9, %lo(view_middle_y)($at)
    lw $t6, 0x0($s3)
    sll $t8, $a0, 6
    addu $t9, $s6, $a1
    addu $t7, $t6, $t8
    addiu $t8, $t9, 0x3C
7:
    lw $at, 0x50($t9)
    addiu $t9, $t9, 0xC
    sw $at, 0x4B8($t7)
    lw $at, 0x48($t9)
    addiu $t7, $t7, 0xC
    sw $at, 0x4B0($t7)
    lw $at, 0x4C($t9)
    bne $t9, $t8, 7b
     sw $at, 0x4B4($t7)
    lw $at, 0x50($t9)
    lui $a0, %hi(view_back_draw_list)
    sw $at, 0x4B8($t7)
    lbu $t8, 0x0($s2)
    lw $t6, 0x0($s3)
    sll $t9, $t8, 6
    addu $t7, $t6, $t9
    sw $zero, 0x4D0($t7)
    lbu $t9, 0x0($s2)
    lw $t6, 0x0($s3)
    sll $t7, $t9, 6
    li $t8, 0x1
    addu $t9, $t6, $t7
    sw $t8, 0x4D4($t9)
    lbu $t7, 0x0($s2)
    lw $t6, 0x0($s3)
    sll $t8, $t7, 6
    addu $t9, $t6, $t8
    sw $zero, 0x4F0($t9)
    lbu $t6, 0x0($s2)
    lw $t7, 0x0($s3)
    sll $t8, $t6, 6
    addu $t9, $t7, $t8
    sw $zero, 0x4F4($t9)
    lbu $t7, 0x0($s2)
    lw $t6, 0x0($s3)
    sll $t8, $t7, 6
    addu $t9, $t6, $t8
    addiu $t7, $t9, 0x4B8
    lui $at, %hi(billboard_mtx)
    sw $t7, %lo(billboard_mtx)($at)
    lw $v1, 0x0($s1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    sw $zero, 0x4($v1)
    sw $t8, 0x0($v1)
    lbu $t7, 0x0($s2)
    lw $v1, 0x0($s1)
    multu $t7, $s4
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    move $s5, $zero
    addiu $a0, $a0, %lo(view_back_draw_list)
    mflo $t6
    addu $v0, $s7, $t6
    lh $t8, 0xAA($v0)
    nop
    mtc1 $t8, $f4
    nop
    cvt.s.w $f6, $f4
    mul.s $f8, $f6, $f20
    cfc1 $t9, $31
    nop
    ori $at, $t9, 0x3
    xori $at, $at, 0x2
    ctc1 $at, $31
    lui $at, 0xED00                      # 0xED000000
    cvt.w.s $f10, $f8
    ctc1 $t9, $31
    lh $t9, 0xA8($v0)
    mfc1 $t7, $f10
    mtc1 $t9, $f16
    andi $t6, $t7, 0xFFF
    cvt.s.w $f18, $f16
    or $t8, $t6, $at
    mul.s $f4, $f18, $f20
    cfc1 $t7, $31
    nop
    ori $at, $t7, 0x3
    xori $at, $at, 0x2
    ctc1 $at, $31
    nop
    cvt.w.s $f6, $f4
    mfc1 $t6, $f6
    ctc1 $t7, $31
    andi $t9, $t6, 0xFFF
    sll $t7, $t9, 12
    or $t6, $t8, $t7
    sw $t6, 0x0($v1)
    lbu $t9, 0x0($s2)
    nop
    multu $t9, $s4
    mflo $t8
    addu $v0, $s7, $t8
    lh $t7, 0xAE($v0)
    nop
    mtc1 $t7, $f8
    lh $t7, 0xAC($v0)
    cvt.s.w $f10, $f8
    mtc1 $t7, $f4
    mul.s $f16, $f10, $f20
    cfc1 $t6, $31
    nop
    ori $at, $t6, 0x3
    xori $at, $at, 0x2
    ctc1 $at, $31
    ori $at, $t6, 0x3
    cvt.w.s $f18, $f16
    xori $at, $at, 0x2
    ctc1 $t6, $31
    mfc1 $t9, $f18
    cvt.s.w $f6, $f4
    andi $t8, $t9, 0xFFF
    mul.s $f8, $f6, $f20
    ctc1 $at, $31
    nop
    cvt.w.s $f10, $f8
    mfc1 $t9, $f10
    ctc1 $t6, $31
    andi $t7, $t9, 0xFFF
    sll $t6, $t7, 12
    or $t9, $t8, $t6
    sw $t9, 0x4($v1)
    lbu $t7, 0x0($s2)
    nop
    multu $t7, $s4
    mflo $t8
    addu $v0, $s7, $t8
    lbu $t6, 0x2($v0)
    lui $t8, 0xBA00                      # 0xBA001402
    beq $t6, $zero, 8f
     nop
    lw $v1, 0x0($s1)
    ori $t8, $t8, 0x1402
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    sw $zero, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $v1, 0x0($s1)
    lui $t6, 0x30                        # 0x00300000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s1)
    sw $t6, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($s1)
    lui $t7, 0xB900                      # 0xB900031D
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    ori $t7, $t7, 0x31D
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($s1)
    lui $t6, 0x8037                      # 0x80370000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s1)
    addiu $t6, $t6, -0x7000
    sw $t6, 0x4($v1)
    sw $t4, 0x0($v1)
    lw $v1, 0x0($s1)
    lui $t8, 0xFFFC                      # 0xFFFCFFFC
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    ori $t8, $t8, 0xFFFC
    lui $t7, 0xF700                      # 0xF7000000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
    lbu $t9, 0x0($s2)
    lw $v1, 0x0($s1)
    multu $t9, $s4
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    lui $at, 0xF600                      # 0xF6000000
    mflo $t7
    addu $v0, $s7, $t7
    lh $t8, 0xAE($v0)
    nop
    addiu $t6, $t8, -0x1
    andi $t9, $t6, 0x3FF
    lh $t6, 0xAC($v0)
    sll $t7, $t9, 2
    or $t8, $t7, $at
    addiu $t9, $t6, -0x1
    andi $t7, $t9, 0x3FF
    sll $t6, $t7, 14
    or $t9, $t8, $t6
    sw $t9, 0x0($v1)
    lbu $t7, 0x0($s2)
    nop
    multu $t7, $s4
    mflo $t8
    addu $v0, $s7, $t8
    lh $t6, 0xAA($v0)
    lh $t8, 0xA8($v0)
    andi $t9, $t6, 0x3FF
    sll $t7, $t9, 2
    andi $t6, $t8, 0x3FF
    sll $t9, $t6, 14
    or $t8, $t7, $t9
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s1)
    nop
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    sw $zero, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $v1, 0x0($s1)
    lui $t6, %hi(frames+0x60)
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s1)
    sw $t4, 0x0($v1)
    lbu $t9, 0x4B($sp)
    nop
    sll $t8, $t9, 2
    subu $t8, $t8, $t9
    sll $t8, $t8, 4
    addu $t8, $t8, $t9
    sll $t8, $t8, 2
    subu $t8, $t8, $t9
    sll $t8, $t8, 4
    addu $t8, $t8, $t9
    sll $t8, $t8, 5
    addu $t6, $t6, $t8
    lw $t6, %lo(frames+0x60)($t6)
    nop
    sw $t6, 0x4($v1)
    lbu $t7, 0x0($s2)
    nop
    sll $t9, $t7, 2
    subu $t9, $t9, $t7
    sll $t9, $t9, 2
    subu $t9, $t9, $t7
    sll $t9, $t9, 4
    addu $v0, $s7, $t9
8:
    lbu $t8, 0x3($v0)
    lui $t7, 0xE700                      # 0xE7000000
    beq $t8, $zero, 9f
     nop
    lw $v1, 0x0($s1)
    lui $t8, 0xBA00                      # 0xBA000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($s1)
    lui $t6, 0x30                        # 0x00300000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    ori $t8, $t8, 0x1402
    sw $t8, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s1)
    lui $t9, 0xB900                      # 0xB900031D
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s1)
    ori $t9, $t9, 0x31D
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($s1)
    lui $t6, 0xFF10                      # 0xFF10013F
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s1)
    ori $t6, $t6, 0x13F
    sw $t6, 0x0($v1)
    lbu $t7, 0x4B($sp)
    lui $t8, %hi(frames+0x60)
    sll $t9, $t7, 2
    subu $t9, $t9, $t7
    sll $t9, $t9, 4
    addu $t9, $t9, $t7
    sll $t9, $t9, 2
    subu $t9, $t9, $t7
    sll $t9, $t9, 4
    addu $t9, $t9, $t7
    sll $t9, $t9, 5
    addu $t8, $t8, $t9
    lw $t8, %lo(frames+0x60)($t8)
    lui $t7, 0xF700                      # 0xF7000000
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s1)
    lui $at, 0xF600                      # 0xF6000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    sw $t7, 0x0($v1)
    lbu $t9, 0x0($s2)
    nop
    multu $t9, $s4
    mflo $t8
    addu $v0, $s7, $t8
    lbu $t6, 0x6($v0)
    lbu $t8, 0x4($v0)
    sra $t7, $t6, 2
    andi $t9, $t7, 0x3E
    sll $t6, $t8, 8
    andi $t7, $t6, 0xF800
    lbu $t6, 0x5($v0)
    or $t8, $t9, $t7
    sll $t9, $t6, 3
    andi $t7, $t9, 0x7C0
    or $t1, $t8, $t7
    ori $t6, $t1, 0x1
    sll $t9, $t6, 16
    or $t8, $t6, $t9
    sw $t8, 0x4($v1)
    lbu $t6, 0x0($s2)
    lw $v1, 0x0($s1)
    multu $t6, $s4
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s1)
    mflo $t9
    addu $v0, $s7, $t9
    lh $t8, 0xAE($v0)
    nop
    addiu $t7, $t8, -0x1
    andi $t6, $t7, 0x3FF
    lh $t7, 0xAC($v0)
    sll $t9, $t6, 2
    or $t8, $t9, $at
    addiu $t6, $t7, -0x1
    andi $t9, $t6, 0x3FF
    sll $t7, $t9, 14
    or $t6, $t8, $t7
    sw $t6, 0x0($v1)
    lbu $t9, 0x0($s2)
    nop
    multu $t9, $s4
    mflo $t8
    addu $v0, $s7, $t8
    lh $t7, 0xAA($v0)
    lh $t8, 0xA8($v0)
    andi $t6, $t7, 0x3FF
    sll $t9, $t6, 2
    andi $t7, $t8, 0x3FF
    sll $t6, $t7, 14
    or $t8, $t9, $t6
    sw $t8, 0x4($v1)
9:
    lui $t7, %hi(view_back_draw_list)
    lw $t7, %lo(view_back_draw_list)($t7)
    lui $t6, 0x600                       # 0x06000000
    beq $t7, $zero, 10f
     lui $t8, %hi(flat_dl)
    lw $v1, 0x0($s1)
    addiu $t8, $t8, %lo(flat_dl)
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    sw $t8, 0x4($v1)
    jal DrawQueueRun
     sw $t6, 0x0($v1)
10:
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t7
    addu $v0, $s6, $t7
    lh $t9, 0x32($v0)
    lh $t7, 0x30($v0)
    sra $t6, $t9, 12
    andi $t8, $t6, 0xFFFF
    sll $t9, $t7, 4
    and $t6, $t9, $fp
    lw $t9, 0x0($s3)
    or $t7, $t8, $t6
    sll $t8, $a0, 6
    addu $t6, $t9, $t8
    sw $t7, 0x2B8($t6)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t9
    addu $t8, $s6, $t9
    lh $t7, 0x34($t8)
    lw $t8, 0x0($s3)
    sll $t6, $t7, 4
    and $t9, $t6, $fp
    sll $t7, $a0, 6
    addu $t6, $t8, $t7
    sw $t9, 0x2BC($t6)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t8
    addu $v0, $s6, $t8
    lh $t7, 0x38($v0)
    lh $t8, 0x36($v0)
    sra $t9, $t7, 12
    andi $t6, $t9, 0xFFFF
    sll $t7, $t8, 4
    and $t9, $t7, $fp
    lw $t7, 0x0($s3)
    or $t8, $t6, $t9
    sll $t6, $a0, 6
    addu $t9, $t7, $t6
    sw $t8, 0x2C0($t9)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t7
    addu $t6, $s6, $t7
    lh $t8, 0x3A($t6)
    lw $t6, 0x0($s3)
    sll $t9, $t8, 4
    and $t7, $t9, $fp
    sll $t8, $a0, 6
    addu $t9, $t6, $t8
    sw $t7, 0x2C4($t9)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t6
    addu $v0, $s6, $t6
    lh $t8, 0x3E($v0)
    lh $t6, 0x3C($v0)
    sra $t7, $t8, 12
    andi $t9, $t7, 0xFFFF
    sll $t8, $t6, 4
    and $t7, $t8, $fp
    lw $t8, 0x0($s3)
    or $t6, $t9, $t7
    sll $t9, $a0, 6
    addu $t7, $t8, $t9
    sw $t6, 0x2C8($t7)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t8
    addu $t9, $s6, $t8
    lh $t6, 0x40($t9)
    lw $t9, 0x0($s3)
    sll $t7, $t6, 4
    and $t8, $t7, $fp
    sll $t6, $a0, 6
    addu $t7, $t9, $t6
    sw $t8, 0x2CC($t7)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t9
    addu $v0, $s6, $t9
    lw $t6, 0x48($v0)
    lw $t9, 0x44($v0)
    sra $t8, $t6, 16
    and $t6, $t9, $fp
    andi $t7, $t8, 0xFFFF
    lw $t9, 0x0($s3)
    or $t8, $t7, $t6
    sll $t7, $a0, 6
    addu $t6, $t9, $t7
    sw $t8, 0x3D0($t6)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t9
    addu $t7, $s6, $t9
    lw $t8, 0x4C($t7)
    lw $t7, 0x0($s3)
    and $t6, $t8, $fp
    ori $t9, $t6, 0x1
    sll $t8, $a0, 6
    addu $t6, $t7, $t8
    sw $t9, 0x3D4($t6)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t7
    addu $v0, $s6, $t7
    lh $t8, 0x32($v0)
    lh $t7, 0x30($v0)
    sll $t9, $t8, 4
    andi $t6, $t9, 0xFFFF
    sll $t8, $t7, 20
    and $t9, $t8, $fp
    lw $t8, 0x0($s3)
    or $t7, $t6, $t9
    sll $t6, $a0, 6
    addu $t9, $t8, $t6
    sw $t7, 0x2D8($t9)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t8
    addu $t6, $s6, $t8
    lh $t7, 0x34($t6)
    lw $t6, 0x0($s3)
    sll $t9, $t7, 20
    and $t8, $t9, $fp
    sll $t7, $a0, 6
    addu $t9, $t6, $t7
    sw $t8, 0x2DC($t9)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t6
    addu $v0, $s6, $t6
    lh $t7, 0x38($v0)
    lh $t6, 0x36($v0)
    sll $t8, $t7, 4
    andi $t9, $t8, 0xFFFF
    sll $t7, $t6, 20
    and $t8, $t7, $fp
    lw $t7, 0x0($s3)
    or $t6, $t9, $t8
    sll $t9, $a0, 6
    addu $t8, $t7, $t9
    sw $t6, 0x2E0($t8)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t7
    addu $t9, $s6, $t7
    lh $t6, 0x3A($t9)
    lw $t9, 0x0($s3)
    sll $t8, $t6, 20
    and $t7, $t8, $fp
    sll $t6, $a0, 6
    addu $t8, $t9, $t6
    sw $t7, 0x2E4($t8)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t9
    addu $v0, $s6, $t9
    lh $t6, 0x3E($v0)
    lh $t9, 0x3C($v0)
    sll $t7, $t6, 4
    andi $t8, $t7, 0xFFFF
    sll $t6, $t9, 20
    and $t7, $t6, $fp
    lw $t6, 0x0($s3)
    or $t9, $t8, $t7
    sll $t8, $a0, 6
    addu $t7, $t6, $t8
    sw $t9, 0x2E8($t7)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t6
    addu $t8, $s6, $t6
    lh $t9, 0x40($t8)
    lw $t8, 0x0($s3)
    sll $t7, $t9, 20
    and $t6, $t7, $fp
    sll $t9, $a0, 6
    addu $t7, $t8, $t9
    sw $t6, 0x2EC($t7)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t8
    addu $v0, $s6, $t8
    lw $t9, 0x48($v0)
    lw $t7, 0x44($v0)
    andi $t6, $t9, 0xFFFF
    sll $t8, $t7, 16
    and $t9, $t8, $fp
    lw $t8, 0x0($s3)
    or $t7, $t6, $t9
    sll $t6, $a0, 6
    addu $t9, $t8, $t6
    sw $t7, 0x3F0($t9)
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t8
    addu $t6, $s6, $t8
    lw $t7, 0x4C($t6)
    lw $t6, 0x0($s3)
    sll $t9, $t7, 16
    and $t8, $t9, $fp
    sll $t7, $a0, 6
    addu $t9, $t6, $t7
    sw $t8, 0x3F4($t9)
    lui $t6, %hi(background_draw_list)
    lw $t6, %lo(background_draw_list)($t6)
    lui $t8, 0xBC00                      # 0xBC00000E
    beq $t6, $zero, 11f
     nop
    lw $v1, 0x0($s1)
    ori $t8, $t8, 0xE
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s1)
    sw $t8, 0x0($v1)
    lbu $t9, 0x0($s2)
    lui $t2, 0x101                       # 0x01010040
    multu $t9, $s4
    ori $t2, $t2, 0x40
    lui $a0, %hi(background_draw_list)
    addiu $a0, $a0, %lo(background_draw_list)
    mflo $t6
    addu $t7, $s7, $t6
    lhu $t8, 0x22($t7)
    lui $t6, 0x103                       # 0x01030040
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s1)
    ori $t6, $t6, 0x40
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    sw $t6, 0x0($v1)
    lbu $t8, 0x0($s2)
    lw $t7, 0x0($s3)
    sll $t9, $t8, 6
    addu $t6, $t7, $t9
    addiu $t8, $t6, 0x1B8
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s1)
    lui $t9, 0x380                       # 0x03800010
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s1)
    ori $t9, $t9, 0x10
    sw $t9, 0x0($v1)
    lbu $t8, 0x0($s2)
    lw $t6, 0x0($s3)
    sll $t7, $t8, 4
    addu $t9, $t6, $t7
    addiu $t8, $t9, 0x78
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s1)
    nop
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    sw $t2, 0x0($v1)
    lbu $t9, 0x0($s2)
    lw $t7, 0x0($s3)
    sll $t8, $t9, 6
    addu $t6, $t7, $t8
    addiu $t9, $t6, 0x2B8
    sw $t9, 0x4($v1)
    lw $v1, 0x0($s1)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s1)
    sw $t2, 0x0($v1)
    lbu $t6, 0x0($s2)
    lw $t8, 0x0($s3)
    sll $t9, $t6, 6
    addu $t7, $t8, $t9
    addiu $t6, $t7, 0x3B8
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s1)
    lui $t7, %hi(background_dl)
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s1)
    addiu $t7, $t7, %lo(background_dl)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v1)
    jal DrawQueueRun
     sw $t7, 0x4($v1)
11:
    lui $s0, %hi(scene_draw_lists)
    addiu $s0, $s0, %lo(scene_draw_lists)
12:
    lw $t6, 0x0($s0)
    addiu $s0, $s0, 0xC
    beq $t6, $zero, 13f
     lui $t8, %hi(background_draw_list)
    li $s5, 0x1
13:
    addiu $t8, $t8, %lo(background_draw_list)
    sltu $at, $s0, $t8
    bne $at, $zero, 12b
     nop
    beq $s5, $zero, 17f
     lui $t7, 0xBC00                      # 0xBC00000E
    lw $v1, 0x0($s1)
    ori $t7, $t7, 0xE
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    sw $t7, 0x0($v1)
    lbu $t6, 0x0($s2)
    lui $t2, 0x101                       # 0x01010040
    multu $t6, $s4
    ori $t2, $t2, 0x40
    lui $s0, %hi(scene_draw_lists)
    addiu $s0, $s0, %lo(scene_draw_lists)
    mflo $t8
    addu $t9, $s7, $t8
    lhu $t7, 0x20($t9)
    lui $t8, 0x103                       # 0x01030040
    sw $t7, 0x4($v1)
    lw $v1, 0x0($s1)
    ori $t8, $t8, 0x40
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    sw $t8, 0x0($v1)
    lbu $t7, 0x0($s2)
    lw $t9, 0x0($s3)
    sll $t6, $t7, 6
    addu $t8, $t9, $t6
    addiu $t7, $t8, 0xB8
    sw $t7, 0x4($v1)
    lw $v1, 0x0($s1)
    lui $t6, 0x380                       # 0x03800010
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    ori $t6, $t6, 0x10
    sw $t6, 0x0($v1)
    lbu $t7, 0x0($s2)
    lw $t8, 0x0($s3)
    sll $t9, $t7, 4
    addu $t6, $t8, $t9
    addiu $t7, $t6, 0x78
    sw $t7, 0x4($v1)
    lw $v1, 0x0($s1)
    nop
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s1)
    sw $t2, 0x0($v1)
    lbu $t6, 0x0($s2)
    lw $t9, 0x0($s3)
    sll $t7, $t6, 6
    addu $t8, $t9, $t7
    addiu $t6, $t8, 0x2B8
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s1)
    nop
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    sw $t2, 0x0($v1)
    lbu $t8, 0x0($s2)
    lw $t7, 0x0($s3)
    sll $t6, $t8, 6
    addu $t9, $t7, $t6
    addiu $t8, $t9, 0x3B8
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s1)
    lui $t9, %hi(scene_dl)
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s1)
    addiu $t9, $t9, %lo(scene_dl)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v1)
    sw $t9, 0x4($v1)
14:
    lw $t8, 0x0($s0)
    lui $t7, %hi(scene_draw_list_5)
    beq $t8, $zero, 16f
     addiu $t7, $t7, %lo(scene_draw_list_5)
    bne $s0, $t7, 15f
     lui $t9, 0x102                       # 0x01020040
    lw $v1, 0x0($s1)
    ori $t9, $t9, 0x40
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    sw $t9, 0x0($v1)
    lbu $t7, 0x0($s2)
    lw $t8, 0x0($s3)
    sll $t6, $t7, 6
    addu $t9, $t8, $t6
    addiu $t7, $t9, 0x4B8
    sw $t7, 0x4($v1)
15:
    jal DrawQueueRun
     move $a0, $s0
16:
    lui $t8, %hi(background_draw_list)
    addiu $t8, $t8, %lo(background_draw_list)
    addiu $s0, $s0, 0xC
    bne $s0, $t8, 14b
     nop
17:
    lui $t6, %hi(view_text_list)
    lw $t6, %lo(view_text_list)($t6)
    lui $t9, %hi(view_front_draw_list)
    bne $t6, $zero, 18f
     lui $t8, 0x600                       # 0x06000000
    lw $t9, %lo(view_front_draw_list)($t9)
    nop
    beq $t9, $zero, 20f
     nop
18:
    lw $v1, 0x0($s1)
    lui $t6, %hi(flat_dl)
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s1)
    addiu $t6, $t6, %lo(flat_dl)
    lui $t9, %hi(view_front_draw_list)
    sw $t6, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $t9, %lo(view_front_draw_list)($t9)
    lui $a0, %hi(view_front_draw_list)
    beq $t9, $zero, 19f
     nop
    jal DrawQueueRun
     addiu $a0, $a0, %lo(view_front_draw_list)
19:
    lui $t7, %hi(view_text_list)
    lw $t7, %lo(view_text_list)($t7)
    nop
    beq $t7, $zero, 20f
     nop
    jal SmallLettersBegin
     nop
    lui $a0, %hi(view_text_list)
    jal DrawQueueRun
     addiu $a0, $a0, %lo(view_text_list)
20:
    lbu $a0, 0x0($s2)
    nop
    multu $a0, $s4
    mflo $t8
    addu $t6, $s7, $t8
    lh $t9, 0x8($t6)
    lui $t6, %hi(fade_dl)
    beq $t9, $zero, 25f
     lui $t8, 0x600                       # 0x06000000
    lw $v0, 0x0($s1)
    addiu $t6, $t6, %lo(fade_dl)
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s1)
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $a1, 0x0($s1)
    lui $t7, 0xFA00                      # 0xFA000000
    addiu $t9, $a1, 0x8
    sw $t9, 0x0($s1)
    sw $t7, 0x0($a1)
    lbu $t8, 0x0($s2)
    lui $t1, %hi(view_width)
    multu $t8, $s4
    addiu $t1, $t1, %lo(view_width)
    lui $t3, %hi(view_middle_x)
    addiu $t3, $t3, %lo(view_middle_x)
    lui $t2, %hi(view_height)
    addiu $t2, $t2, %lo(view_height)
    lui $t4, %hi(view_middle_y)
    addiu $t4, $t4, %lo(view_middle_y)
    mflo $t6
    addu $t9, $s7, $t6
    lh $t7, 0x8($t9)
    nop
    andi $t8, $t7, 0xFF
    sw $t8, 0x4($a1)
    lw $v1, 0x0($s1)
    lh $t7, 0x0($t1)
    lh $t9, 0x0($t3)
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    move $a2, $v1
    bgez $t7, 21f
     sra $t8, $t7, 1
    addiu $at, $t7, 0x1
    sra $t8, $at, 1
21:
    addu $t6, $t9, $t8
    sll $t7, $t6, 2
    andi $t9, $t7, 0xFFF
    sll $t8, $t9, 12
    lh $t9, 0x0($t2)
    lui $at, 0xE400                      # 0xE4000000
    lh $t7, 0x0($t4)
    or $t6, $t8, $at
    bgez $t9, 22f
     sra $t8, $t9, 1
    addiu $at, $t9, 0x1
    sra $t8, $at, 1
22:
    addu $t9, $t7, $t8
    sll $t7, $t9, 2
    andi $t8, $t7, 0xFFF
    or $t9, $t6, $t8
    sw $t9, 0x0($a2)
    lh $t6, 0x0($t1)
    lh $t7, 0x0($t3)
    bgez $t6, 23f
     sra $t8, $t6, 1
    addiu $at, $t6, 0x1
    sra $t8, $at, 1
23:
    subu $t9, $t7, $t8
    sll $t6, $t9, 2
    andi $t7, $t6, 0xFFF
    lh $t6, 0x0($t2)
    lh $t9, 0x0($t4)
    sll $t8, $t7, 12
    bgez $t6, 24f
     sra $t7, $t6, 1
    addiu $at, $t6, 0x1
    sra $t7, $at, 1
24:
    subu $t6, $t9, $t7
    sll $t9, $t6, 2
    andi $t7, $t9, 0xFFF
    or $t6, $t8, $t7
    sw $t6, 0x4($a2)
    lw $v1, 0x0($s1)
    lui $t8, 0xB400                      # 0xB4000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    sw $zero, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($s1)
    lui $t9, 0x400                       # 0x04000400
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s1)
    ori $t9, $t9, 0x400
    lui $t6, 0xB300                      # 0xB3000000
    sw $t6, 0x0($v1)
    sw $t9, 0x4($v1)
    lbu $a0, 0x0($s2)
    nop
25:
    lui $at, %hi(first_view_of_frame)
    sb $zero, %lo(first_view_of_frame)($at)
26:
    addiu $t8, $a0, 0x1
    andi $a0, $t8, 0xFF
    slti $at, $a0, 0x4
    bne $at, $zero, 2b
     sb $t8, 0x0($s2)
27:
    li $t7, 0x120
    lui $at, %hi(view_width)
    sh $t7, %lo(view_width)($at)
    lui $at, %hi(view_height)
    li $t6, 0xD0
    sh $t6, %lo(view_height)($at)
    lui $at, %hi(view_middle_x)
    li $t9, 0xA0
    sh $t9, %lo(view_middle_x)($at)
    lui $s0, %hi(front_text_list)
    lui $at, %hi(view_middle_y)
    li $t8, 0x78
    addiu $s0, $s0, %lo(front_text_list)
    sh $t8, %lo(view_middle_y)($at)
    lw $t7, 0x0($s0)
    lui $a1, %hi(front_draw_list)
    bne $t7, $zero, 28f
     addiu $a1, $a1, %lo(front_draw_list)
    lw $t6, 0x0($a1)
    nop
    beq $t6, $zero, 30f
     nop
28:
    lw $v1, 0x0($s1)
    lui $t7, 0x50                        # 0x005003C0
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    ori $t7, $t7, 0x3C0
    lui $t8, 0xED00                      # 0xED000000
    sw $t8, 0x0($v1)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($s1)
    lui $t8, %hi(flat_dl)
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    lui $a1, %hi(front_draw_list)
    addiu $t8, $t8, %lo(flat_dl)
    lui $t9, 0x600                       # 0x06000000
    addiu $a1, $a1, %lo(front_draw_list)
    sw $t9, 0x0($v1)
    sw $t8, 0x4($v1)
    lw $t7, 0x0($a1)
    nop
    beq $t7, $zero, 29f
     nop
    jal DrawQueueRun
     move $a0, $a1
29:
    lw $t6, 0x0($s0)
    nop
    beq $t6, $zero, 30f
     nop
    jal SmallLettersBegin
     nop
    jal DrawQueueRun
     move $a0, $s0
30:
    lw $v1, 0x0($s1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    sw $zero, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($s1)
    lui $t9, 0x50                        # 0x005003C0
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s1)
    lui $a1, %hi(screen_dark)
    ori $t9, $t9, 0x3C0
    lui $t6, 0xED00                      # 0xED000000
    addiu $a1, $a1, %lo(screen_dark)
    sw $t6, 0x0($v1)
    sw $t9, 0x4($v1)
    lh $t8, 0x0($a1)
    lui $t9, %hi(fade_dl)
    beq $t8, $zero, 37f
     lui $t6, 0x600                       # 0x06000000
    lw $v1, 0x0($s1)
    addiu $t9, $t9, %lo(fade_dl)
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s1)
    lui $t8, %hi(screen_fades_white)
    sw $t9, 0x4($v1)
    sw $t6, 0x0($v1)
    lbu $t8, %lo(screen_fades_white)($t8)
    nop
    beq $t8, $zero, 31f
     nop
    lw $v1, 0x0($s1)
    lui $t6, 0xFA00                      # 0xFA000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s1)
    sw $t6, 0x0($v1)
    lh $t9, 0x0($a1)
    li $at, -0x100
    andi $t8, $t9, 0xFF
    or $t7, $t8, $at
    b 32f
     sw $t7, 0x4($v1)
31:
    lw $v1, 0x0($s1)
    lui $t9, 0xFA00                      # 0xFA000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    sw $t9, 0x0($v1)
    lh $t8, 0x0($a1)
    nop
    andi $t7, $t8, 0xFF
    sw $t7, 0x4($v1)
32:
    lw $v1, 0x0($s1)
    lui $t8, %hi(view_width)
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s1)
    lh $t8, %lo(view_width)($t8)
    lui $t9, %hi(view_middle_x)
    lh $t9, %lo(view_middle_x)($t9)
    move $v0, $v1
    bgez $t8, 33f
     sra $t7, $t8, 1
    addiu $at, $t8, 0x1
    sra $t7, $at, 1
33:
    addu $t6, $t9, $t7
    sll $t8, $t6, 2
    andi $t9, $t8, 0xFFF
    sll $t7, $t9, 12
    lui $t9, %hi(view_height)
    lh $t9, %lo(view_height)($t9)
    lui $t8, %hi(view_middle_y)
    lui $at, 0xE400                      # 0xE4000000
    lh $t8, %lo(view_middle_y)($t8)
    or $t6, $t7, $at
    bgez $t9, 34f
     sra $t7, $t9, 1
    addiu $at, $t9, 0x1
    sra $t7, $at, 1
34:
    addu $t9, $t8, $t7
    sll $t8, $t9, 2
    andi $t7, $t8, 0xFFF
    or $t9, $t6, $t7
    sw $t9, 0x0($v0)
    lui $t6, %hi(view_width)
    lh $t6, %lo(view_width)($t6)
    lui $t8, %hi(view_middle_x)
    lh $t8, %lo(view_middle_x)($t8)
    bgez $t6, 35f
     sra $t7, $t6, 1
    addiu $at, $t6, 0x1
    sra $t7, $at, 1
35:
    subu $t9, $t8, $t7
    sll $t6, $t9, 2
    andi $t8, $t6, 0xFFF
    lui $t6, %hi(view_height)
    lh $t6, %lo(view_height)($t6)
    lui $t9, %hi(view_middle_y)
    lh $t9, %lo(view_middle_y)($t9)
    sll $t7, $t8, 12
    bgez $t6, 36f
     sra $t8, $t6, 1
    addiu $at, $t6, 0x1
    sra $t8, $at, 1
36:
    subu $t6, $t9, $t8
    sll $t9, $t6, 2
    andi $t8, $t9, 0xFFF
    or $t6, $t7, $t8
    sw $t6, 0x4($v0)
    lw $v1, 0x0($s1)
    lui $t7, 0xB400                      # 0xB4000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s1)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($s1)
    lui $t9, 0x400                       # 0x04000400
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s1)
    ori $t9, $t9, 0x400
    lui $t6, 0xB300                      # 0xB3000000
    sw $t6, 0x0($v1)
    sw $t9, 0x4($v1)
37:
    lw $ra, 0x44($sp)
    lwc1 $f21, 0x18($sp)
    lwc1 $f20, 0x1C($sp)
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    lw $s5, 0x34($sp)
    lw $s6, 0x38($sp)
    lw $s7, 0x3C($sp)
    lw $fp, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8009B0E8 DrawListsEmpty
# WHAT IT DOES: Empties every drawing list, before the tasks of a frame hang
#   theirs up.
# HOW: Only the heads are cleared.
# Entry: nothing. Exit: nothing.
.section .text.DrawListsEmpty, "ax", @progbits
.globl DrawListsEmpty
DrawListsEmpty:
    lui $at, %hi(front_text_list)
    sw $zero, %lo(front_text_list)($at)
    lui $at, %hi(view_text_list)
    lui $v1, %hi(scene_draw_lists)
    lui $v0, %hi(background_draw_list)
    sw $zero, %lo(view_text_list)($at)
    addiu $v0, $v0, %lo(background_draw_list)
    addiu $v1, $v1, %lo(scene_draw_lists)
1:
    addiu $v1, $v1, 0x30
    sw $zero, -0x30($v1)
    sw $zero, -0x24($v1)
    sw $zero, -0x18($v1)
    bne $v1, $v0, 1b
     sw $zero, -0xC($v1)
    lui $at, %hi(background_draw_list)
    sw $zero, %lo(background_draw_list)($at)
    lui $at, %hi(back_draw_list)
    sw $zero, %lo(back_draw_list)($at)
    lui $at, %hi(view_back_draw_list)
    sw $zero, %lo(view_back_draw_list)($at)
    lui $at, %hi(view_front_draw_list)
    sw $zero, %lo(view_front_draw_list)($at)
    lui $at, %hi(front_draw_list)
    jr $ra
     sw $zero, %lo(front_draw_list)($at)

# @routine 8009B14C FrameSetUp
# WHAT IT DOES: Sets both frames up, once.
# HOW: Each gets the message its end is told by, a framebuffer and matrices
#   that change nothing, of which the views later write only the parts they
#   need. The video's gamma and divot filters go off, its dither filter on.
# Entry: nothing. Exit: nothing.
.section .text.FrameSetUp, "ax", @progbits
.globl FrameSetUp
FrameSetUp:
    lui $v0, %hi(frames)
    addiu $v0, $v0, %lo(frames)
    lui $t7, 0x8039                      # 0x80390000
    addiu $sp, $sp, -0x18
    lui $v1, %hi(frames+0x18000)
    li $t6, 0x5
    addiu $t7, $t7, -0x1800
    lui $t9, 0x803B                      # 0x803B0000
    addiu $v1, $v1, %lo(frames+0x18000)
    sw $ra, 0x14($sp)
    sh $t6, 0x64($v0)
    sw $t7, 0x60($v0)
    li $t8, 0x6
    addiu $t9, $t9, 0x4000
    sh $t8, 0x684($v1)
    sw $t9, 0x680($v1)
    jal osViSetSpecialFeatures
     li $a0, 0x6A
    lui $at, %hi(frames+0x66)
    sb $zero, %lo(frames+0x66)($at)
    lui $v0, %hi(mtx_identity)
    lui $at, %hi(frames+0x18686)
    addiu $v0, $v0, %lo(mtx_identity)
    sb $zero, %lo(frames+0x18686)($at)
    lui $at, %hi(framebuffer_number)
    lui $t0, %hi(frames+0x320)
    sb $zero, %lo(framebuffer_number)($at)
    addiu $t0, $t0, %lo(frames+0x320)
    move $t4, $v0
    addiu $t3, $v0, 0x3C
1:
    lw $at, 0x0($t4)
    addiu $t4, $t4, 0xC
    sw $at, 0x0($t0)
    lw $at, -0x8($t4)
    addiu $t0, $t0, 0xC
    sw $at, -0x8($t0)
    lw $at, -0x4($t4)
    bne $t4, $t3, 1b
     sw $at, -0x4($t0)
    lw $at, 0x0($t4)
    lui $t5, %hi(frames+0x360)
    addiu $t5, $t5, %lo(frames+0x360)
    move $t9, $v0
    addiu $t8, $v0, 0x3C
    sw $at, 0x0($t0)
2:
    lw $at, 0x0($t9)
    addiu $t9, $t9, 0xC
    sw $at, 0x0($t5)
    lw $at, -0x8($t9)
    addiu $t5, $t5, 0xC
    sw $at, -0x8($t5)
    lw $at, -0x4($t9)
    bne $t9, $t8, 2b
     sw $at, -0x4($t5)
    lw $at, 0x0($t9)
    lui $t2, %hi(frames+0x3A0)
    addiu $t2, $t2, %lo(frames+0x3A0)
    move $t0, $v0
    addiu $t4, $v0, 0x3C
    sw $at, 0x0($t5)
3:
    lw $at, 0x0($t0)
    addiu $t0, $t0, 0xC
    sw $at, 0x0($t2)
    lw $at, -0x8($t0)
    addiu $t2, $t2, 0xC
    sw $at, -0x8($t2)
    lw $at, -0x4($t0)
    bne $t0, $t4, 3b
     sw $at, -0x4($t2)
    lw $at, 0x0($t0)
    lui $t7, %hi(frames+0x3E0)
    addiu $t7, $t7, %lo(frames+0x3E0)
    move $t5, $v0
    addiu $t9, $v0, 0x3C
    sw $at, 0x0($t2)
4:
    lw $at, 0x0($t5)
    addiu $t5, $t5, 0xC
    sw $at, 0x0($t7)
    lw $at, -0x8($t5)
    addiu $t7, $t7, 0xC
    sw $at, -0x8($t7)
    lw $at, -0x4($t5)
    bne $t5, $t9, 4b
     sw $at, -0x4($t7)
    lw $at, 0x0($t5)
    lui $t3, %hi(frames+0x420)
    addiu $t3, $t3, %lo(frames+0x420)
    move $t2, $v0
    addiu $t0, $v0, 0x3C
    sw $at, 0x0($t7)
5:
    lw $at, 0x0($t2)
    addiu $t2, $t2, 0xC
    sw $at, 0x0($t3)
    lw $at, -0x8($t2)
    addiu $t3, $t3, 0xC
    sw $at, -0x8($t3)
    lw $at, -0x4($t2)
    bne $t2, $t0, 5b
     sw $at, -0x4($t3)
    lw $at, 0x0($t2)
    lui $t8, %hi(frames+0x460)
    addiu $t8, $t8, %lo(frames+0x460)
    move $t7, $v0
    addiu $t5, $v0, 0x3C
    sw $at, 0x0($t3)
6:
    lw $at, 0x0($t7)
    addiu $t7, $t7, 0xC
    sw $at, 0x0($t8)
    lw $at, -0x8($t7)
    addiu $t8, $t8, 0xC
    sw $at, -0x8($t8)
    lw $at, -0x4($t7)
    bne $t7, $t5, 6b
     sw $at, -0x4($t8)
    lw $at, 0x0($t7)
    lui $t4, %hi(frames+0x4A0)
    addiu $t4, $t4, %lo(frames+0x4A0)
    move $t3, $v0
    addiu $t2, $v0, 0x3C
    sw $at, 0x0($t8)
7:
    lw $at, 0x0($t3)
    addiu $t3, $t3, 0xC
    sw $at, 0x0($t4)
    lw $at, -0x8($t3)
    addiu $t4, $t4, 0xC
    sw $at, -0x8($t4)
    lw $at, -0x4($t3)
    bne $t3, $t2, 7b
     sw $at, -0x4($t4)
    lw $at, 0x0($t3)
    lui $t9, %hi(frames+0x4E0)
    addiu $t9, $t9, %lo(frames+0x4E0)
    move $t8, $v0
    addiu $t7, $v0, 0x3C
    sw $at, 0x0($t4)
8:
    lw $at, 0x0($t8)
    addiu $t8, $t8, 0xC
    sw $at, 0x0($t9)
    lw $at, -0x8($t8)
    addiu $t9, $t9, 0xC
    sw $at, -0x8($t9)
    lw $at, -0x4($t8)
    bne $t8, $t7, 8b
     sw $at, -0x4($t9)
    lw $at, 0x0($t8)
    lui $t0, %hi(frames+0x18940)
    addiu $t0, $t0, %lo(frames+0x18940)
    move $t4, $v0
    addiu $t3, $v0, 0x3C
    sw $at, 0x0($t9)
9:
    lw $at, 0x0($t4)
    addiu $t4, $t4, 0xC
    sw $at, 0x0($t0)
    lw $at, -0x8($t4)
    addiu $t0, $t0, 0xC
    sw $at, -0x8($t0)
    lw $at, -0x4($t4)
    bne $t4, $t3, 9b
     sw $at, -0x4($t0)
    lw $at, 0x0($t4)
    lui $t5, %hi(frames+0x18980)
    addiu $t5, $t5, %lo(frames+0x18980)
    move $t9, $v0
    addiu $t8, $v0, 0x3C
    sw $at, 0x0($t0)
10:
    lw $at, 0x0($t9)
    addiu $t9, $t9, 0xC
    sw $at, 0x0($t5)
    lw $at, -0x8($t9)
    addiu $t5, $t5, 0xC
    sw $at, -0x8($t5)
    lw $at, -0x4($t9)
    bne $t9, $t8, 10b
     sw $at, -0x4($t5)
    lw $at, 0x0($t9)
    lui $t2, %hi(frames+0x189C0)
    addiu $t2, $t2, %lo(frames+0x189C0)
    move $t0, $v0
    addiu $t4, $v0, 0x3C
    sw $at, 0x0($t5)
11:
    lw $at, 0x0($t0)
    addiu $t0, $t0, 0xC
    sw $at, 0x0($t2)
    lw $at, -0x8($t0)
    addiu $t2, $t2, 0xC
    sw $at, -0x8($t2)
    lw $at, -0x4($t0)
    bne $t0, $t4, 11b
     sw $at, -0x4($t2)
    lw $at, 0x0($t0)
    lui $t7, %hi(frames+0x18A00)
    addiu $t7, $t7, %lo(frames+0x18A00)
    move $t5, $v0
    addiu $t9, $v0, 0x3C
    sw $at, 0x0($t2)
12:
    lw $at, 0x0($t5)
    addiu $t5, $t5, 0xC
    sw $at, 0x0($t7)
    lw $at, -0x8($t5)
    addiu $t7, $t7, 0xC
    sw $at, -0x8($t7)
    lw $at, -0x4($t5)
    bne $t5, $t9, 12b
     sw $at, -0x4($t7)
    lw $at, 0x0($t5)
    lui $t3, %hi(frames+0x18A40)
    addiu $t3, $t3, %lo(frames+0x18A40)
    move $t2, $v0
    addiu $t0, $v0, 0x3C
    sw $at, 0x0($t7)
13:
    lw $at, 0x0($t2)
    addiu $t2, $t2, 0xC
    sw $at, 0x0($t3)
    lw $at, -0x8($t2)
    addiu $t3, $t3, 0xC
    sw $at, -0x8($t3)
    lw $at, -0x4($t2)
    bne $t2, $t0, 13b
     sw $at, -0x4($t3)
    lw $at, 0x0($t2)
    lui $t8, %hi(frames+0x18A80)
    addiu $t8, $t8, %lo(frames+0x18A80)
    move $t7, $v0
    addiu $t5, $v0, 0x3C
    sw $at, 0x0($t3)
14:
    lw $at, 0x0($t7)
    addiu $t7, $t7, 0xC
    sw $at, 0x0($t8)
    lw $at, -0x8($t7)
    addiu $t8, $t8, 0xC
    sw $at, -0x8($t8)
    lw $at, -0x4($t7)
    bne $t7, $t5, 14b
     sw $at, -0x4($t8)
    lw $at, 0x0($t7)
    lui $t4, %hi(frames+0x18AC0)
    addiu $t4, $t4, %lo(frames+0x18AC0)
    move $t3, $v0
    addiu $t2, $v0, 0x3C
    sw $at, 0x0($t8)
15:
    lw $at, 0x0($t3)
    addiu $t3, $t3, 0xC
    sw $at, 0x0($t4)
    lw $at, -0x8($t3)
    addiu $t4, $t4, 0xC
    sw $at, -0x8($t4)
    lw $at, -0x4($t3)
    bne $t3, $t2, 15b
     sw $at, -0x4($t4)
    lw $at, 0x0($t3)
    lui $t9, %hi(frames+0x18B00)
    addiu $t9, $t9, %lo(frames+0x18B00)
    move $t8, $v0
    addiu $t7, $v0, 0x3C
    sw $at, 0x0($t4)
16:
    lw $at, 0x0($t8)
    addiu $t8, $t8, 0xC
    sw $at, 0x0($t9)
    lw $at, -0x8($t8)
    addiu $t9, $t9, 0xC
    sw $at, -0x8($t9)
    lw $at, -0x4($t8)
    bne $t8, $t7, 16b
     sw $at, -0x4($t9)
    lw $at, 0x0($t8)
    nop
    sw $at, 0x0($t9)
    lw $ra, 0x14($sp)
    lui $at, %hi(screen_fades_white)
    sb $zero, %lo(screen_fades_white)($at)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8009B58C FogSetThin
# WHAT IT DOES: Sets the fog's colour, and the fog thin: only what is farthest
#   takes it.
# HOW: It begins at 996 of 1000.
# Entry: red, green, blue. Exit: nothing.
.section .text.FogSetThin, "ax", @progbits
.globl FogSetThin
FogSetThin:
    lui $at, %hi(fog_red)
    sb $a0, %lo(fog_red)($at)
    lui $at, %hi(fog_green)
    sb $a1, %lo(fog_green)($at)
    lui $at, %hi(fog_blue)
    sb $a2, %lo(fog_blue)($at)
    lui $at, %hi(fog_start)
    li $t9, 0x3E4
    sw $a0, 0x0($sp)
    sw $a1, 0x4($sp)
    sw $a2, 0x8($sp)
    jr $ra
     sh $t9, %lo(fog_start)($at)

# @routine 8009B5C0 FogSetThick
# WHAT IT DOES: Sets the fog's colour, and the fog thick.
# HOW: It begins at 950 of 1000.
# Entry: red, green, blue. Exit: nothing.
.section .text.FogSetThick, "ax", @progbits
.globl FogSetThick
FogSetThick:
    lui $at, %hi(fog_red)
    sb $a0, %lo(fog_red)($at)
    lui $at, %hi(fog_green)
    sb $a1, %lo(fog_green)($at)
    lui $at, %hi(fog_blue)
    sb $a2, %lo(fog_blue)($at)
    lui $at, %hi(fog_start)
    li $t9, 0x3B6
    sw $a0, 0x0($sp)
    sw $a1, 0x4($sp)
    sw $a2, 0x8($sp)
    jr $ra
     sh $t9, %lo(fog_start)($at)

# @routine 8009B5F4 FogWrite
# WHAT IT DOES: Writes the fog's place and colour into the display list.
# HOW: Two commands.
# Entry: nothing. Exit: nothing.
.section .text.FogWrite, "ax", @progbits
.globl FogWrite
FogWrite:
    lui $a3, %hi(gfx_next)
    addiu $a3, $a3, %lo(gfx_next)
    lw $v1, 0x0($a3)
    lui $t7, 0xBC00                      # 0xBC000008
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a3)
    ori $t7, $t7, 0x8
    lui $a0, %hi(fog_start)
    sw $t7, 0x0($v1)
    lh $a0, %lo(fog_start)($a0)
    li $t8, 0x3E8
    lui $t9, 0x1                         # 0x0001F400
    ori $t9, $t9, 0xF400
    subu $a1, $t8, $a0
    div $zero, $t9, $a1
    subu $t3, $zero, $a0
    sll $t4, $t3, 8
    addu $t5, $t4, $t9
    move $v0, $v1
    bne $a1, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $a1, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 2f
     nop
    break 6
2:
    addu $at, $t9, $zero
    mflo $t0
    move $t1, $t0
    sll $t2, $t1, 16
    div $zero, $t5, $a1
    lui $t0, 0xF800                      # 0xF8000000
    bne $a1, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $a1, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t5, $at, 4f
     nop
    break 6
4:
    lui $t5, %hi(fog_green)
    lui $t1, %hi(fog_red)
    mflo $t6
    andi $t7, $t6, 0xFFFF
    or $t8, $t2, $t7
    sw $t8, 0x4($v0)
    lw $v1, 0x0($a3)
    lui $t8, %hi(fog_blue)
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a3)
    sw $t0, 0x0($v1)
    lbu $t5, %lo(fog_green)($t5)
    lbu $t8, %lo(fog_blue)($t8)
    lbu $t3, %lo(fog_red)($t1)
    move $t6, $t5
    sll $t2, $t6, 16
    move $t9, $t8
    sll $t4, $t3, 24
    or $t7, $t4, $t2
    sll $t0, $t9, 8
    or $t1, $t7, $t0
    ori $t3, $t1, 0xFF
    sw $t3, 0x4($v1)
    jr $ra
     move $a2, $v1

# @routine 8009B704 FrameBuild
# WHAT IT DOES: Builds a frame and hands it to the scheduler, and after it a
#   task that clears the depth and the framebuffer of the frame to come.
# HOW: The framebuffers go round, three of them. The first frame ever clears
#   for itself and puts the rasteriser's every setting to zero. The frame may
#   be shown three retraces after the last the game heard of. The clearing
#   list is the one with the other number.
# Entry: number, which frame to build. Exit: nothing; the frame is busy.
.section .text.FrameBuild, "ax", @progbits
.globl FrameBuild
FrameBuild:
    lui $v1, %hi(framebuffer_number)
    addiu $v1, $v1, %lo(framebuffer_number)
    lbu $t6, 0x0($v1)
    addiu $sp, $sp, -0x168
    addiu $t7, $t6, 0x1
    andi $v0, $t7, 0xFF
    slti $at, $v0, 0x3
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a0, 0x168($sp)
    andi $a2, $a0, 0xFF
    bne $at, $zero, 1f
     sb $t7, 0x0($v1)
    sb $zero, 0x0($v1)
    andi $v0, $zero, 0xFF
1:
    sll $t8, $a2, 2
    subu $t8, $t8, $a2
    sll $t8, $t8, 4
    addu $t8, $t8, $a2
    sll $t6, $v0, 2
    addu $t6, $t6, $v0
    sll $t8, $t8, 2
    subu $t8, $t8, $a2
    sll $t6, $t6, 2
    subu $t6, $t6, $v0
    sll $t8, $t8, 4
    addu $t8, $t8, $a2
    sll $t6, $t6, 2
    lui $t9, %hi(frames)
    addiu $t9, $t9, %lo(frames)
    subu $t6, $t6, $v0
    sll $t8, $t8, 5
    lui $t7, 0x8039                      # 0x80390000
    addiu $t7, $t7, -0x1800
    addu $a1, $t8, $t9
    sll $t6, $t6, 11
    addu $t8, $t6, $t7
    sw $t8, 0x60($a1)
    sw $a1, 0x34($sp)
    move $a0, $a2
    sw $a2, 0x30($sp)
    jal MatrixHeapBegin
     sb $a2, 0x16B($sp)
    lw $a1, 0x34($sp)
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    addiu $t9, $a1, 0x620
    sw $t9, 0x0($v1)
    lui $at, %hi(frame_work)
    addiu $t6, $a1, 0x68
    sw $t6, %lo(frame_work)($at)
    lw $v0, 0x0($v1)
    lui $t8, 0xBC00                      # 0xBC000006
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x6
    sw $t8, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x50                        # 0x005003C0
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0x3C0
    lui $t6, 0xED00                      # 0xED000000
    sw $t6, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x3                         # 0x00033205
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0x3205
    lui $t9, 0xB600                      # 0xB6000000
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xBC00                      # 0xBC000404
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    li $ra, 0x1
    ori $t8, $t8, 0x404
    sw $t8, 0x0($v0)
    sw $ra, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xBC00                      # 0xBC000C04
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t6, $t6, 0xC04
    sw $t6, 0x0($v0)
    sw $ra, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xBC00                      # 0xBC001404
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $s0, $zero, 0xFFFF
    ori $t8, $t8, 0x1404
    sw $t8, 0x0($v0)
    sw $s0, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xBC00                      # 0xBC001C04
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t6, $t6, 0x1C04
    sw $t6, 0x0($v0)
    sw $s0, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xBA00                      # 0xBA001701
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x1701
    sw $t8, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD10                      # 0xFD10013F
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t6, $t6, 0x13F
    lui $t7, 0x37                        # 0x00370000
    addiu $t7, $t7, -0x7000
    sw $t6, 0x0($v0)
    sw $t7, 0x38($sp)
    lui $t8, %hi(first_frame)
    sw $t7, 0x4($v0)
    lw $t8, %lo(first_frame)($t8)
    lui $t9, 0xFE00                      # 0xFE000000
    beq $t8, $zero, 2f
     lui $s0, 0x8037                      # 0x80370000
    lui $at, %hi(first_frame)
    sw $zero, %lo(first_frame)($at)
    lw $v0, 0x0($v1)
    lui $t6, 0xBA00                      # 0xBA001402
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t6, $t6, 0x1402
    lui $t7, 0x30                        # 0x00300000
    sw $t7, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xB900                      # 0xB900031D
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0x31D
    sw $t9, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFF10                      # 0xFF10013F
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $s0, 0x8037                      # 0x80370000
    addiu $s0, $s0, -0x7000
    ori $t7, $t7, 0x13F
    sw $t7, 0x0($v0)
    sw $s0, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFFFC                      # 0xFFFCFFFC
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0xFFFC
    lui $t9, 0xF700                      # 0xF7000000
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF64F                      # 0xF64FC3BC
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0xC3BC
    sw $t8, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFE00                      # 0xFE000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $s0, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFF10                      # 0xFF10013F
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t6, $t6, 0x13F
    sw $t6, 0x0($v0)
    lw $t7, 0x60($a1)
    lui $t6, 0x1                         # 0x00010001
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x1
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t9, 0xF700                      # 0xF7000000
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF64F                      # 0xF64FC3BC
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0xC3BC
    sw $t8, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFB00                      # 0xFB000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFA00                      # 0xFA000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF900                      # 0xF9000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF800                      # 0xF8000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF700                      # 0xF7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xEE00                      # 0xEE000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xEC00                      # 0xEC000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xEB00                      # 0xEB000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xEA00                      # 0xEA000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xBA00                      # 0xBA000801
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $v0, 0xEC($sp)
    ori $t8, $t8, 0x801
    sw $t8, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xC000                      # 0xC0000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $a0, 0xF200                      # 0xF2000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $a0, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x100                       # 0x01000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v0)
    sw $a0, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x200                       # 0x02000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v0)
    sw $a0, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x300                       # 0x03000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v0)
    sw $a0, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x400                       # 0x04000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v0)
    sw $a0, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x500                       # 0x05000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v0)
    sw $a0, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x600                       # 0x06000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v0)
    sw $a0, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x700                       # 0x07000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $v0, 0xC8($sp)
    sw $t7, 0x4($v0)
    sw $a0, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $a2, 0xF500                      # 0xF5000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $v0, 0xC4($sp)
    sw $zero, 0x4($v0)
    sw $a2, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x100                       # 0x01000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x4($v0)
    sw $a2, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x200                       # 0x02000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x4($v0)
    sw $a2, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x300                       # 0x03000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x4($v0)
    sw $a2, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x400                       # 0x04000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x4($v0)
    sw $a2, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x500                       # 0x05000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x4($v0)
    sw $a2, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x600                       # 0x06000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t9, 0x4($v0)
    sw $a2, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x700                       # 0x07000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t6, 0x4($v0)
    b 3f
     sw $a2, 0x0($v0)
2:
    lw $v0, 0x0($v1)
    addiu $s0, $s0, -0x7000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $s0, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFF10                      # 0xFF10013F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0x13F
    sw $t6, 0x0($v0)
    lw $t8, 0x60($a1)
    nop
    sw $t8, 0x4($v0)
3:
    lw $v0, 0x0($v1)
    lui $t7, 0xB900                      # 0xB9000002
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0x2
    sw $t7, 0x0($v0)
    sw $zero, 0x4($v0)
    lbu $a0, 0x16B($sp)
    jal FrameWriteScene
     sw $a1, 0x34($sp)
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lw $a1, 0x34($sp)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t8, 0xE900                      # 0xE9000000
    sw $t8, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xB800                      # 0xB8000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lui $t3, %hi(frame_work)
    addiu $t3, $t3, %lo(frame_work)
    lw $t6, 0x0($t3)
    lw $t7, 0x0($t3)
    lw $t9, 0x0($v1)
    addiu $t8, $t6, 0x5B8
    sw $t8, 0x40($a1)
    subu $t6, $t9, $t7
    addiu $t8, $t6, -0x5B8
    sra $t9, $t8, 3
    sll $t7, $t9, 3
    lui $t9, %hi(rsp_picture_program)
    addiu $t9, $t9, %lo(rsp_picture_program)
    lui $t1, %hi(rsp_boot_code)
    li $t6, 0x1
    lui $t8, %hi(rsp_sound_program)
    sw $t7, 0x44($a1)
    sw $t9, 0x20($a1)
    addiu $t1, $t1, %lo(rsp_boot_code)
    lui $t2, %hi(rsp_fifo)
    addiu $t8, $t8, %lo(rsp_sound_program)
    lui $t7, %hi(rsp_picture_data)
    li $t9, 0x400
    sw $t6, 0x10($a1)
    addiu $t2, $t2, %lo(rsp_fifo)
    subu $a3, $t8, $t1
    addiu $t7, $t7, %lo(rsp_picture_data)
    li $t6, 0x800
    ori $at, $zero, 0x8000
    sw $t9, 0x34($a1)
    lui $t8, 0x8037                      # 0x80370000
    addu $t9, $t2, $at
    sw $t7, 0x28($a1)
    sw $t6, 0x2C($a1)
    addiu $t8, $t8, -0x7400
    lui $t6, 0x8037                      # 0x80370000
    li $t7, 0xC00
    addiu $t6, $t6, -0x8000
    sw $t9, 0x24($sp)
    sw $t8, 0x30($a1)
    sw $t9, 0x3C($a1)
    sw $t7, 0x4C($a1)
    lw $t7, 0x60($a1)
    li $t8, 0x40
    lui $t9, %hi(frame_done_queue)
    sw $t6, 0x48($a1)
    addiu $t9, $t9, %lo(frame_done_queue)
    sw $t8, 0x8($a1)
    addiu $t6, $a1, 0x64
    lui $t8, %hi(game_retrace_count)
    sw $zero, 0x14($a1)
    sw $t1, 0x18($a1)
    sw $a3, 0x1C($a1)
    sw $t2, 0x38($a1)
    sw $zero, 0x0($a1)
    sw $t9, 0x50($a1)
    sw $t6, 0x54($a1)
    sw $t7, 0xC($a1)
    lhu $t8, %lo(game_retrace_count)($t8)
    lbu $t7, 0x66($a1)
    addiu $t9, $t8, 0x3
    andi $t6, $t9, 0xFFF
    lui $a0, %hi(main_scheduler)
    ori $t8, $t7, 0x1
    sw $a3, 0x28($sp)
    addiu $a0, $a0, %lo(main_scheduler)
    sh $t6, 0x58($a1)
    sb $t8, 0x66($a1)
    jal SchedulerPictureQueue
     sw $a1, 0x34($sp)
    lw $a1, 0x34($sp)
    move $a0, $v0
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(framebuffer_number)
    lw $t9, 0x30($sp)
    lbu $a0, %lo(framebuffer_number)($a0)
    addiu $t6, $t9, 0x1
    addiu $a0, $a0, 0x1
    lui $v1, %hi(gfx_next)
    andi $t7, $t6, 0x1
    slti $at, $a0, 0x3
    addiu $v1, $v1, %lo(gfx_next)
    bne $at, $zero, 4f
     sb $t7, 0x16B($sp)
    move $a0, $zero
4:
    lbu $t8, 0x16B($sp)
    lui $t6, %hi(clear_tasks)
    sll $t9, $t8, 4
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addiu $t6, $t6, %lo(clear_tasks)
    addu $a1, $t9, $t6
    addiu $t7, $a1, 0x60
    sw $t7, 0x0($v1)
    addiu $t9, $t7, 0x8
    sw $t7, 0x30($sp)
    sw $t9, 0x0($v1)
    lui $t6, 0xBC00                      # 0xBC000006
    ori $t6, $t6, 0x6
    sw $t6, 0x0($t7)
    sw $zero, 0x4($t7)
    lw $v0, 0x0($v1)
    lui $t9, 0x50                        # 0x005003C0
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t9, $t9, 0x3C0
    lui $t8, 0xED00                      # 0xED000000
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x3                         # 0x00033205
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t8, $t8, 0x3205
    lui $t7, 0xB600                      # 0xB6000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xBC00                      # 0xBC000404
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t6, $t6, 0x404
    li $t7, 0x1
    sw $t7, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xBC00                      # 0xBC000C04
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xC04
    li $t6, 0x1
    sw $t6, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xBC00                      # 0xBC001404
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x1404
    ori $t9, $zero, 0xFFFF
    sw $t9, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xBC00                      # 0xBC001C04
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0x1C04
    ori $t8, $zero, 0xFFFF
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xBA00                      # 0xBA001701
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t6, $t6, 0x1701
    sw $t6, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD10                      # 0xFD10013F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x13F
    sw $t8, 0x0($v0)
    lw $t9, 0x38($sp)
    lui $t7, 0xBA00                      # 0xBA001402
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0x1402
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t8, 0x30                        # 0x00300000
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xB900                      # 0xB900031D
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t6, $t6, 0x31D
    sw $t6, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFF10                      # 0xFF10013F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x13F
    sw $t8, 0x0($v0)
    sw $s0, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFFFC                      # 0xFFFCFFFC
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0xFFFC
    lui $t6, 0xF700                      # 0xF7000000
    sw $t6, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF64F                      # 0xF64FC3BC
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xC3BC
    sw $t9, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFE00                      # 0xFE000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $s0, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sll $t8, $a0, 2
    addu $t8, $t8, $a0
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    sll $t8, $t8, 2
    subu $t8, $t8, $a0
    sll $t8, $t8, 2
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    subu $t8, $t8, $a0
    lui $t9, 0x8039                      # 0x80390000
    lui $t7, 0xFF10                      # 0xFF10013F
    ori $t7, $t7, 0x13F
    addiu $t9, $t9, -0x1800
    sll $t8, $t8, 11
    addu $t6, $t8, $t9
    sw $t7, 0x0($v0)
    sw $t6, 0x38($sp)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x1                         # 0x00010001
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t9, $t9, 0x1
    lui $t8, 0xF700                      # 0xF7000000
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF64F                      # 0xF64FC3BC
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $v0, 0x48($sp)
    ori $t7, $t7, 0xC3BC
    sw $t7, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE900                      # 0xE9000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xB800                      # 0xB8000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $t9, 0x30($sp)
    lui $a0, %hi(main_scheduler)
    sw $t9, 0x40($a1)
    lw $t6, 0x0($v1)
    addiu $a0, $a0, %lo(main_scheduler)
    subu $t7, $t6, $a1
    addiu $t8, $t7, -0x60
    sra $t9, $t8, 3
    lui $t8, %hi(rsp_boot_code)
    sll $t6, $t9, 3
    li $t7, 0x1
    addiu $t8, $t8, %lo(rsp_boot_code)
    sw $t6, 0x44($a1)
    sw $t7, 0x10($a1)
    sw $t8, 0x18($a1)
    lw $t9, 0x28($sp)
    lui $t7, %hi(rsp_picture_data)
    lui $t6, %hi(rsp_picture_program)
    addiu $t7, $t7, %lo(rsp_picture_data)
    addiu $t6, $t6, %lo(rsp_picture_program)
    sw $t7, 0x28($a1)
    sw $t9, 0x1C($a1)
    sw $t6, 0x20($a1)
    lui $t9, 0x8037                      # 0x80370000
    lui $t7, %hi(rsp_fifo)
    li $t8, 0x800
    addiu $t9, $t9, -0x7400
    li $t6, 0x400
    addiu $t7, $t7, %lo(rsp_fifo)
    sw $t8, 0x2C($a1)
    sw $t9, 0x30($a1)
    sw $t6, 0x34($a1)
    sw $t7, 0x38($a1)
    lw $t8, 0x24($sp)
    lui $t9, 0x8037                      # 0x80370000
    lui $t7, %hi(frame_done_queue)
    addiu $t9, $t9, -0x8000
    li $t6, 0xC00
    addiu $t7, $t7, %lo(frame_done_queue)
    sw $t9, 0x48($a1)
    sw $t6, 0x4C($a1)
    sw $zero, 0x0($a1)
    sw $zero, 0x8($a1)
    sw $t7, 0x50($a1)
    sw $zero, 0x54($a1)
    sw $t8, 0x3C($a1)
    lw $t8, 0x38($sp)
    nop
    sw $t8, 0xC($a1)
    jal SchedulerPictureQueue
     sw $a1, 0x34($sp)
    lw $a1, 0x34($sp)
    move $a0, $v0
    jal osSendMesg
     li $a2, 0x1
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x168
