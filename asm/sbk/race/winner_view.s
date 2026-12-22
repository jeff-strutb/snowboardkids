# The winner's view growing over the whole screen when it was split, while the
# others slide out of it.

.set noreorder
.set noat
.set nomacro

# @routine 80074F50 WinnerViewMove
# WHAT IT DOES: Sets a view on its way from one place and size to another.
# HOW: Each number goes in a straight line, by the task's frames of 15.
# Entry: the view; its centre, size, viewport and ratio at first; the same at
#   last. Exit: nothing.
.section .text.WinnerViewMove, "ax", @progbits
.globl WinnerViewMove
WinnerViewMove:
    addiu $sp, $sp, -0x30
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    lw $t7, 0x50($sp)
    sw $ra, 0x24($sp)
    lw $v0, 0x18($t6)
    subu $t8, $t7, $a1
    multu $t8, $v0
    li $v1, 0xF
    lw $t6, 0x54($sp)
    lwc1 $f12, 0x4C($sp)
    subu $t7, $t6, $a2
    lw $t6, 0x58($sp)
    mtc1 $v0, $f8
    lwc1 $f4, 0x68($sp)
    cvt.s.w $f10, $f8
    sub.s $f6, $f4, $f12
    mflo $t9
    mul.s $f16, $f6, $f10
    nop
    div $zero, $t9, $v1
    bne $v1, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v1, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 2f
     nop
    break 6
2:
    mflo $t4
    addu $t5, $t4, $a1
    sw $t5, 0x2C($sp)
    multu $t7, $v0
    subu $t7, $t6, $a3
    lw $t6, 0x5C($sp)
    lw $a1, 0x2C($sp)
    mflo $t8
    nop
    nop
    div $zero, $t8, $v1
    bne $v1, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v1, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 4f
     nop
    break 6
4:
    mflo $t9
    addu $t4, $t9, $a2
    sw $t4, 0x28($sp)
    multu $t7, $v0
    lw $t7, 0x40($sp)
    lw $a2, 0x28($sp)
    mflo $t8
    nop
    nop
    div $zero, $t8, $v1
    bne $v1, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $v1, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 6f
     nop
    break 6
6:
    subu $t8, $t6, $t7
    mflo $t9
    addu $t0, $t9, $a3
    andi $a3, $t0, 0xFFFF
    multu $t8, $v0
    lw $t8, 0x60($sp)
    mflo $t9
    nop
    nop
    div $zero, $t9, $v1
    bne $v1, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $v1, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 8f
     nop
    break 6
8:
    lw $t9, 0x44($sp)
    mflo $t6
    addu $t1, $t6, $t7
    subu $t6, $t8, $t9
    multu $t6, $v0
    lw $t9, 0x44($sp)
    lw $t6, 0x64($sp)
    mflo $t7
    nop
    nop
    div $zero, $t7, $v1
    bne $v1, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $v1, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $t7, $at, 10f
     nop
    break 6
10:
    lw $t7, 0x48($sp)
    mflo $t8
    addu $t2, $t8, $t9
    subu $t8, $t6, $t7
    multu $t8, $v0
    lui $t8, %hi(course)
    lw $t7, 0x48($sp)
    lh $t8, %lo(course)($t8)
    mflo $t9
    nop
    nop
    div $zero, $t9, $v1
    bne $v1, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $v1, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 12f
     nop
    break 6
12:
    lui $at, 0x4170                      # 15f
    mtc1 $at, $f18
    li $at, 0x6
    div.s $f4, $f16, $f18
    add.s $f0, $f4, $f12
    mflo $t6
    addu $t3, $t6, $t7
    beq $t8, $at, 13f
     nop
    move $a1, $t5
    move $a2, $t4
    andi $a3, $t0, 0xFFFF
    sw $t1, 0x10($sp)
    sw $t2, 0x14($sp)
    sw $t3, 0x18($sp)
    jal ViewOpen
     swc1 $f0, 0x1C($sp)
    b 14f
     lw $ra, 0x24($sp)
13:
    sw $t1, 0x10($sp)
    sw $t2, 0x14($sp)
    sw $t3, 0x18($sp)
    jal ViewOpenNear
     swc1 $f0, 0x1C($sp)
    lw $ra, 0x24($sp)
14:
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 800751C4 WinnerViewGrow
# WHAT IT DOES: Lets the winner's view grow in 15 frames.
# HOW: A case for each winner of two, of three and of four: his view goes to
#   the full size, each other one out past the nearest edges. At the end the
#   others and their cameras are turned off.
# Entry: step, 0 and 1 of two, 2 to 4 of three, 5 to 8 of four. Exit: nothing.
# @table 800E1674 WinnerViewGrow_table
.section .text.WinnerViewGrow, "ax", @progbits
.globl WinnerViewGrow
WinnerViewGrow:
    addiu $sp, $sp, -0x50
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    sw $ra, 0x4C($sp)
    swc1 $f21, 0x40($sp)
    swc1 $f20, 0x44($sp)
    lw $t6, 0x18($v0)
    lui $t8, %hi(current_task)
    addiu $t7, $t6, 0x1
    sw $t7, 0x18($v0)
    lw $t8, %lo(current_task)($t8)
    nop
    lw $t9, 0x1C($t8)
    nop
    sltiu $at, $t9, 0x9
    beq $at, $zero, 10f
     sll $t9, $t9, 2
    lui $at, %hi(WinnerViewGrow_table)
    addu $at, $at, $t9
    lw $t9, %lo(WinnerViewGrow_table)($at)
    nop
    jr $t9
     nop
1:
    lui $at, %hi(D_800E1698)
    lwc1 $f0, %lo(D_800E1698)($at)       # 2.66666675f
    lui $at, %hi(D_800E169C)
    lwc1 $f20, %lo(D_800E169C)($at)      # 1.33333337f
    li $t0, 0x68
    li $t1, 0x140
    li $t2, 0x78
    li $t3, 0xA0
    li $t4, 0x78
    li $t5, 0x120
    li $t6, 0xD0
    li $t7, 0x140
    li $t8, 0xF0
    sw $t8, 0x34($sp)
    sw $t7, 0x30($sp)
    sw $t6, 0x2C($sp)
    sw $t5, 0x28($sp)
    sw $t4, 0x24($sp)
    sw $t3, 0x20($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x43
    li $a3, 0x120
    swc1 $f0, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    lui $at, %hi(D_800E16A0)
    lwc1 $f0, %lo(D_800E16A0)($at)       # 2.66666675f
    li $t9, 0x68
    li $t0, 0x140
    li $t1, 0x78
    li $t2, 0xA0
    li $t3, 0x115
    li $t4, 0x120
    li $t5, 0x68
    li $t6, 0x140
    li $t7, 0x78
    sw $t7, 0x34($sp)
    sw $t6, 0x30($sp)
    sw $t5, 0x2C($sp)
    sw $t4, 0x28($sp)
    sw $t3, 0x24($sp)
    sw $t2, 0x20($sp)
    sw $t1, 0x18($sp)
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    li $a0, 0x1
    li $a1, 0xA0
    li $a2, 0xAD
    li $a3, 0x120
    swc1 $f0, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f0, 0x38($sp)
    lui $t8, %hi(current_task)
    lw $t8, %lo(current_task)($t8)
    li $at, 0xF
    lw $t9, 0x18($t8)
    nop
    bne $t9, $at, 10f
     nop
    jal ViewClose
     li $a0, 0x1
    lui $v0, %hi(cameras)
    addiu $v0, $v0, %lo(cameras)
    b 10f
     sb $zero, 0x15C($v0)
2:
    lui $at, %hi(D_800E16A4)
    lwc1 $f20, %lo(D_800E16A4)($at)      # 1.33333337f
    lui $at, %hi(D_800E16A8)
    lwc1 $f4, %lo(D_800E16A8)($at)       # 2.66666675f
    li $t0, 0x68
    li $t1, 0x140
    li $t2, 0x78
    li $t3, 0xA0
    li $t4, 0x78
    li $t5, 0x120
    li $t6, 0xD0
    li $t7, 0x140
    li $t8, 0xF0
    sw $t8, 0x34($sp)
    sw $t7, 0x30($sp)
    sw $t6, 0x2C($sp)
    sw $t5, 0x28($sp)
    sw $t4, 0x24($sp)
    sw $t3, 0x20($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    li $a0, 0x1
    li $a1, 0xA0
    li $a2, 0xAD
    li $a3, 0x120
    swc1 $f20, 0x38($sp)
    jal WinnerViewMove
     swc1 $f4, 0x1C($sp)
    lui $at, %hi(D_800E16AC)
    lwc1 $f0, %lo(D_800E16AC)($at)       # 2.66666675f
    li $t9, 0x68
    li $t0, 0x140
    li $t1, 0x78
    li $t2, 0xA0
    li $t3, -0x25
    li $t4, 0x120
    li $t5, 0x68
    li $t6, 0x140
    li $t7, 0x78
    sw $t7, 0x34($sp)
    sw $t6, 0x30($sp)
    sw $t5, 0x2C($sp)
    sw $t4, 0x28($sp)
    sw $t3, 0x24($sp)
    sw $t2, 0x20($sp)
    sw $t1, 0x18($sp)
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x43
    li $a3, 0x120
    swc1 $f0, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f0, 0x38($sp)
    lui $t8, %hi(current_task)
    lw $t8, %lo(current_task)($t8)
    li $at, 0xF
    lw $t9, 0x18($t8)
    nop
    bne $t9, $at, 10f
     nop
    jal ViewClose
     move $a0, $zero
    lui $v0, %hi(cameras)
    addiu $v0, $v0, %lo(cameras)
    b 10f
     sb $zero, 0xAC($v0)
3:
    lui $at, %hi(D_800E16B0)
    lwc1 $f20, %lo(D_800E16B0)($at)      # 1.33333337f
    li $t0, 0x68
    li $t1, 0xA0
    li $t2, 0x78
    li $t3, 0xA0
    li $t4, 0x78
    li $t5, 0x120
    li $t6, 0xD0
    li $t7, 0x140
    li $t8, 0xF0
    sw $t8, 0x34($sp)
    sw $t7, 0x30($sp)
    sw $t6, 0x2C($sp)
    sw $t5, 0x28($sp)
    sw $t4, 0x24($sp)
    sw $t3, 0x20($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    move $a0, $zero
    li $a1, 0x57
    li $a2, 0x43
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t9, 0x68
    li $t0, 0xA0
    li $t1, 0x78
    li $t2, 0x57
    li $t3, 0x115
    li $t4, 0x90
    li $t5, 0x68
    li $t6, 0xA0
    li $t7, 0x78
    sw $t7, 0x34($sp)
    sw $t6, 0x30($sp)
    sw $t5, 0x2C($sp)
    sw $t4, 0x28($sp)
    sw $t3, 0x24($sp)
    sw $t2, 0x20($sp)
    sw $t1, 0x18($sp)
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    li $a0, 0x1
    li $a1, 0x57
    li $a2, 0xAD
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t8, 0x68
    li $t9, 0xA0
    li $t0, 0x78
    li $t1, 0x179
    li $t2, 0x43
    li $t3, 0x90
    li $t4, 0x68
    li $t5, 0xA0
    li $t6, 0x78
    sw $t6, 0x34($sp)
    sw $t5, 0x30($sp)
    sw $t4, 0x2C($sp)
    sw $t3, 0x28($sp)
    sw $t2, 0x24($sp)
    sw $t1, 0x20($sp)
    sw $t0, 0x18($sp)
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    li $a0, 0x2
    li $a1, 0xE9
    li $a2, 0x43
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    lui $t7, %hi(current_task)
    lw $t7, %lo(current_task)($t7)
    li $at, 0xF
    lw $t8, 0x18($t7)
    lui $v0, %hi(cameras)
    bne $t8, $at, 10f
     addiu $v0, $v0, %lo(cameras)
    sb $zero, 0x15C($v0)
    sb $zero, 0x20C($v0)
    jal ViewClose
     li $a0, 0x1
    jal ViewClose
     li $a0, 0x2
    b 10f
     nop
4:
    lui $at, %hi(D_800E16B4)
    lwc1 $f20, %lo(D_800E16B4)($at)      # 1.33333337f
    li $t9, 0x68
    li $t0, 0xA0
    li $t1, 0x78
    li $t2, 0xA0
    li $t3, 0x78
    li $t4, 0x120
    li $t5, 0xD0
    li $t6, 0x140
    li $t7, 0xF0
    sw $t7, 0x34($sp)
    sw $t6, 0x30($sp)
    sw $t5, 0x2C($sp)
    sw $t4, 0x28($sp)
    sw $t3, 0x24($sp)
    sw $t2, 0x20($sp)
    sw $t1, 0x18($sp)
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    li $a0, 0x1
    li $a1, 0x57
    li $a2, 0xAD
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t8, 0x68
    li $t9, 0xA0
    li $t0, 0x78
    li $t1, 0x57
    li $t2, -0x25
    li $t3, 0x90
    li $t4, 0x68
    li $t5, 0xA0
    li $t6, 0x78
    sw $t6, 0x34($sp)
    sw $t5, 0x30($sp)
    sw $t4, 0x2C($sp)
    sw $t3, 0x28($sp)
    sw $t2, 0x24($sp)
    sw $t1, 0x20($sp)
    sw $t0, 0x18($sp)
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    move $a0, $zero
    li $a1, 0x57
    li $a2, 0x43
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t7, 0x68
    li $t8, 0xA0
    li $t9, 0x78
    li $t0, 0x179
    li $t1, -0x25
    li $t2, 0x90
    li $t3, 0x68
    li $t4, 0xA0
    li $t5, 0x78
    sw $t5, 0x34($sp)
    sw $t4, 0x30($sp)
    sw $t3, 0x2C($sp)
    sw $t2, 0x28($sp)
    sw $t1, 0x24($sp)
    sw $t0, 0x20($sp)
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    li $a0, 0x2
    li $a1, 0xE9
    li $a2, 0x43
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    li $at, 0xF
    lw $t7, 0x18($t6)
    lui $v0, %hi(cameras)
    bne $t7, $at, 10f
     addiu $v0, $v0, %lo(cameras)
    sb $zero, 0xAC($v0)
    sb $zero, 0x20C($v0)
    jal ViewClose
     move $a0, $zero
    jal ViewClose
     li $a0, 0x2
    b 10f
     nop
5:
    lui $at, %hi(D_800E16B8)
    lwc1 $f20, %lo(D_800E16B8)($at)      # 1.33333337f
    li $t8, 0x68
    li $t9, 0xA0
    li $t0, 0x78
    li $t1, 0xA0
    li $t2, 0x78
    li $t3, 0x120
    li $t4, 0xD0
    li $t5, 0x140
    li $t6, 0xF0
    sw $t6, 0x34($sp)
    sw $t5, 0x30($sp)
    sw $t4, 0x2C($sp)
    sw $t3, 0x28($sp)
    sw $t2, 0x24($sp)
    sw $t1, 0x20($sp)
    sw $t0, 0x18($sp)
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    li $a0, 0x2
    li $a1, 0xE9
    li $a2, 0x43
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t7, 0x68
    li $t8, 0xA0
    li $t9, 0x78
    li $t0, -0x39
    li $t1, 0x43
    li $t2, 0x90
    li $t3, 0x68
    li $t4, 0xA0
    li $t5, 0x78
    sw $t5, 0x34($sp)
    sw $t4, 0x30($sp)
    sw $t3, 0x2C($sp)
    sw $t2, 0x28($sp)
    sw $t1, 0x24($sp)
    sw $t0, 0x20($sp)
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    move $a0, $zero
    li $a1, 0x57
    li $a2, 0x43
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t6, 0x68
    li $t7, 0xA0
    li $t8, 0x78
    li $t9, -0x39
    li $t0, 0x115
    li $t1, 0x90
    li $t2, 0x68
    li $t3, 0xA0
    li $t4, 0x78
    sw $t4, 0x34($sp)
    sw $t3, 0x30($sp)
    sw $t2, 0x2C($sp)
    sw $t1, 0x28($sp)
    sw $t0, 0x24($sp)
    sw $t9, 0x20($sp)
    sw $t8, 0x18($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    li $a0, 0x1
    li $a1, 0x57
    li $a2, 0xAD
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    lui $t5, %hi(current_task)
    lw $t5, %lo(current_task)($t5)
    li $at, 0xF
    lw $t6, 0x18($t5)
    lui $v0, %hi(cameras)
    bne $t6, $at, 10f
     addiu $v0, $v0, %lo(cameras)
    sb $zero, 0xAC($v0)
    sb $zero, 0x15C($v0)
    jal ViewClose
     move $a0, $zero
    jal ViewClose
     li $a0, 0x1
    b 10f
     nop
6:
    lui $at, %hi(D_800E16BC)
    lwc1 $f20, %lo(D_800E16BC)($at)      # 1.33333337f
    li $t7, 0x68
    li $t8, 0xA0
    li $t9, 0x78
    li $t0, 0xA0
    li $t1, 0x78
    li $t2, 0x120
    li $t3, 0xD0
    li $t4, 0x140
    li $t5, 0xF0
    sw $t5, 0x34($sp)
    sw $t4, 0x30($sp)
    sw $t3, 0x2C($sp)
    sw $t2, 0x28($sp)
    sw $t1, 0x24($sp)
    sw $t0, 0x20($sp)
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    move $a0, $zero
    li $a1, 0x57
    li $a2, 0x43
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t6, 0x68
    li $t7, 0xA0
    li $t8, 0x78
    li $t9, 0x57
    li $t0, 0x115
    li $t1, 0x90
    li $t2, 0x68
    li $t3, 0xA0
    li $t4, 0x78
    sw $t4, 0x34($sp)
    sw $t3, 0x30($sp)
    sw $t2, 0x2C($sp)
    sw $t1, 0x28($sp)
    sw $t0, 0x24($sp)
    sw $t9, 0x20($sp)
    sw $t8, 0x18($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    li $a0, 0x1
    li $a1, 0x57
    li $a2, 0xAD
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t5, 0x68
    li $t6, 0xA0
    li $t7, 0x78
    li $t8, 0x179
    li $t9, 0x43
    li $t0, 0x90
    li $t1, 0x68
    li $t2, 0xA0
    li $t3, 0x78
    sw $t3, 0x34($sp)
    sw $t2, 0x30($sp)
    sw $t1, 0x2C($sp)
    sw $t0, 0x28($sp)
    sw $t9, 0x24($sp)
    sw $t8, 0x20($sp)
    sw $t7, 0x18($sp)
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    li $a0, 0x2
    li $a1, 0xE9
    li $a2, 0x43
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t4, 0x68
    li $t5, 0xA0
    li $t6, 0x78
    li $t7, 0x179
    li $t8, 0x115
    li $t9, 0x90
    li $t0, 0x68
    li $t1, 0xA0
    li $t2, 0x78
    sw $t2, 0x34($sp)
    sw $t1, 0x30($sp)
    sw $t0, 0x2C($sp)
    sw $t9, 0x28($sp)
    sw $t8, 0x24($sp)
    sw $t7, 0x20($sp)
    sw $t6, 0x18($sp)
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    li $a0, 0x3
    li $a1, 0xE9
    li $a2, 0xAD
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    lui $t3, %hi(current_task)
    lw $t3, %lo(current_task)($t3)
    li $at, 0xF
    lw $t4, 0x18($t3)
    nop
    bne $t4, $at, 10f
     nop
    jal ViewClose
     li $a0, 0x1
    jal ViewClose
     li $a0, 0x2
    jal ViewClose
     li $a0, 0x3
    lui $v0, %hi(cameras)
    addiu $v0, $v0, %lo(cameras)
    sb $zero, 0x15C($v0)
    sb $zero, 0x20C($v0)
    b 10f
     sb $zero, 0x2BC($v0)
7:
    lui $at, %hi(D_800E16C0)
    lwc1 $f20, %lo(D_800E16C0)($at)      # 1.33333337f
    li $t5, 0x68
    li $t6, 0xA0
    li $t7, 0x78
    li $t8, 0xA0
    li $t9, 0x78
    li $t0, 0x120
    li $t1, 0xD0
    li $t2, 0x140
    li $t3, 0xF0
    sw $t3, 0x34($sp)
    sw $t2, 0x30($sp)
    sw $t1, 0x2C($sp)
    sw $t0, 0x28($sp)
    sw $t9, 0x24($sp)
    sw $t8, 0x20($sp)
    sw $t7, 0x18($sp)
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    li $a0, 0x1
    li $a1, 0x57
    li $a2, 0xAD
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t4, 0x68
    li $t5, 0xA0
    li $t6, 0x78
    li $t7, 0x57
    li $t8, -0x25
    li $t9, 0x90
    li $t0, 0x68
    li $t1, 0xA0
    li $t2, 0x78
    sw $t2, 0x34($sp)
    sw $t1, 0x30($sp)
    sw $t0, 0x2C($sp)
    sw $t9, 0x28($sp)
    sw $t8, 0x24($sp)
    sw $t7, 0x20($sp)
    sw $t6, 0x18($sp)
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    move $a0, $zero
    li $a1, 0x57
    li $a2, 0x43
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t3, 0x68
    li $t4, 0xA0
    li $t5, 0x78
    li $t6, 0x179
    li $t7, -0x25
    li $t8, 0x90
    li $t9, 0x68
    li $t0, 0xA0
    li $t1, 0x78
    sw $t1, 0x34($sp)
    sw $t0, 0x30($sp)
    sw $t9, 0x2C($sp)
    sw $t8, 0x28($sp)
    sw $t7, 0x24($sp)
    sw $t6, 0x20($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    li $a0, 0x2
    li $a1, 0xE9
    li $a2, 0x43
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t2, 0x68
    li $t3, 0xA0
    li $t4, 0x78
    li $t5, 0x179
    li $t6, 0xAD
    li $t7, 0x90
    li $t8, 0x68
    li $t9, 0xA0
    li $t0, 0x78
    sw $t0, 0x34($sp)
    sw $t9, 0x30($sp)
    sw $t8, 0x2C($sp)
    sw $t7, 0x28($sp)
    sw $t6, 0x24($sp)
    sw $t5, 0x20($sp)
    sw $t4, 0x18($sp)
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    li $a0, 0x3
    li $a1, 0xE9
    li $a2, 0xAD
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    lui $t1, %hi(current_task)
    lw $t1, %lo(current_task)($t1)
    li $at, 0xF
    lw $t2, 0x18($t1)
    lui $v0, %hi(cameras)
    bne $t2, $at, 10f
     addiu $v0, $v0, %lo(cameras)
    sb $zero, 0xAC($v0)
    sb $zero, 0x20C($v0)
    sb $zero, 0x2BC($v0)
    jal ViewClose
     move $a0, $zero
    jal ViewClose
     li $a0, 0x2
    jal ViewClose
     li $a0, 0x3
    b 10f
     nop
8:
    lui $at, %hi(D_800E16C4)
    lwc1 $f20, %lo(D_800E16C4)($at)      # 1.33333337f
    li $t3, 0x68
    li $t4, 0xA0
    li $t5, 0x78
    li $t6, 0xA0
    li $t7, 0x78
    li $t8, 0x120
    li $t9, 0xD0
    li $t0, 0x140
    li $t1, 0xF0
    sw $t1, 0x34($sp)
    sw $t0, 0x30($sp)
    sw $t9, 0x2C($sp)
    sw $t8, 0x28($sp)
    sw $t7, 0x24($sp)
    sw $t6, 0x20($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    li $a0, 0x2
    li $a1, 0xE9
    li $a2, 0x43
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t2, 0x68
    li $t3, 0xA0
    li $t4, 0x78
    li $t5, -0x39
    li $t6, 0x43
    li $t7, 0x90
    li $t8, 0x68
    li $t9, 0xA0
    li $t0, 0x78
    sw $t0, 0x34($sp)
    sw $t9, 0x30($sp)
    sw $t8, 0x2C($sp)
    sw $t7, 0x28($sp)
    sw $t6, 0x24($sp)
    sw $t5, 0x20($sp)
    sw $t4, 0x18($sp)
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    move $a0, $zero
    li $a1, 0x57
    li $a2, 0x43
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t1, 0x68
    li $t2, 0xA0
    li $t3, 0x78
    li $t4, -0x39
    li $t5, 0x115
    li $t6, 0x90
    li $t7, 0x68
    li $t8, 0xA0
    li $t9, 0x78
    sw $t9, 0x34($sp)
    sw $t8, 0x30($sp)
    sw $t7, 0x2C($sp)
    sw $t6, 0x28($sp)
    sw $t5, 0x24($sp)
    sw $t4, 0x20($sp)
    sw $t3, 0x18($sp)
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    li $a0, 0x1
    li $a1, 0x57
    li $a2, 0xAD
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t0, 0x68
    li $t1, 0xA0
    li $t2, 0x78
    li $t3, 0xE9
    li $t4, 0x115
    li $t5, 0x90
    li $t6, 0x68
    li $t7, 0xA0
    li $t8, 0x78
    sw $t8, 0x34($sp)
    sw $t7, 0x30($sp)
    sw $t6, 0x2C($sp)
    sw $t5, 0x28($sp)
    sw $t4, 0x24($sp)
    sw $t3, 0x20($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    li $a0, 0x3
    li $a1, 0xE9
    li $a2, 0xAD
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    lui $t9, %hi(current_task)
    lw $t9, %lo(current_task)($t9)
    li $at, 0xF
    lw $t0, 0x18($t9)
    lui $v0, %hi(cameras)
    bne $t0, $at, 10f
     addiu $v0, $v0, %lo(cameras)
    sb $zero, 0xAC($v0)
    sb $zero, 0x15C($v0)
    sb $zero, 0x2BC($v0)
    jal ViewClose
     move $a0, $zero
    jal ViewClose
     li $a0, 0x1
    jal ViewClose
     li $a0, 0x3
    b 10f
     nop
9:
    lui $at, %hi(D_800E16C8)
    lwc1 $f20, %lo(D_800E16C8)($at)      # 1.33333337f
    li $t1, 0x68
    li $t2, 0xA0
    li $t3, 0x78
    li $t4, 0xA0
    li $t5, 0x78
    li $t6, 0x120
    li $t7, 0xD0
    li $t8, 0x140
    li $t9, 0xF0
    sw $t9, 0x34($sp)
    sw $t8, 0x30($sp)
    sw $t7, 0x2C($sp)
    sw $t6, 0x28($sp)
    sw $t5, 0x24($sp)
    sw $t4, 0x20($sp)
    sw $t3, 0x18($sp)
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    li $a0, 0x3
    li $a1, 0xE9
    li $a2, 0xAD
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t0, 0x68
    li $t1, 0xA0
    li $t2, 0x78
    li $t3, -0x39
    li $t4, -0x25
    li $t5, 0x90
    li $t6, 0x68
    li $t7, 0xA0
    li $t8, 0x78
    sw $t8, 0x34($sp)
    sw $t7, 0x30($sp)
    sw $t6, 0x2C($sp)
    sw $t5, 0x28($sp)
    sw $t4, 0x24($sp)
    sw $t3, 0x20($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    move $a0, $zero
    li $a1, 0x57
    li $a2, 0x43
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t9, 0x68
    li $t0, 0xA0
    li $t1, 0x78
    li $t2, -0x39
    li $t3, 0xAD
    li $t4, 0x90
    li $t5, 0x68
    li $t6, 0xA0
    li $t7, 0x78
    sw $t7, 0x34($sp)
    sw $t6, 0x30($sp)
    sw $t5, 0x2C($sp)
    sw $t4, 0x28($sp)
    sw $t3, 0x24($sp)
    sw $t2, 0x20($sp)
    sw $t1, 0x18($sp)
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    li $a0, 0x1
    li $a1, 0x57
    li $a2, 0xAD
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    li $t8, 0x68
    li $t9, 0xA0
    li $t0, 0x78
    li $t1, 0xE9
    li $t2, -0x25
    li $t3, 0x90
    li $t4, 0x68
    li $t5, 0xA0
    li $t6, 0x78
    sw $t6, 0x34($sp)
    sw $t5, 0x30($sp)
    sw $t4, 0x2C($sp)
    sw $t3, 0x28($sp)
    sw $t2, 0x24($sp)
    sw $t1, 0x20($sp)
    sw $t0, 0x18($sp)
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    li $a0, 0x2
    li $a1, 0xE9
    li $a2, 0x43
    li $a3, 0x90
    swc1 $f20, 0x1C($sp)
    jal WinnerViewMove
     swc1 $f20, 0x38($sp)
    lui $t7, %hi(current_task)
    lw $t7, %lo(current_task)($t7)
    li $at, 0xF
    lw $t8, 0x18($t7)
    lui $v0, %hi(cameras)
    bne $t8, $at, 10f
     addiu $v0, $v0, %lo(cameras)
    sb $zero, 0xAC($v0)
    sb $zero, 0x15C($v0)
    sb $zero, 0x20C($v0)
    jal ViewClose
     move $a0, $zero
    jal ViewClose
     li $a0, 0x1
    jal ViewClose
     li $a0, 0x2
10:
    jal RaceFrameOutside
     nop
    lui $t9, %hi(current_task)
    lw $t9, %lo(current_task)($t9)
    li $at, 0xF
    lw $t0, 0x18($t9)
    lui $a0, %hi(ResultJudge)
    bne $t0, $at, 11f
     addiu $a0, $a0, %lo(ResultJudge)
    jal TaskSetStep
     move $a1, $zero
11:
    lw $ra, 0x4C($sp)
    lwc1 $f21, 0x40($sp)
    lwc1 $f20, 0x44($sp)
    jr $ra
     addiu $sp, $sp, 0x50
.section .rodata.WinnerViewGrow_table, "a", @progbits
WinnerViewGrow_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b
    .word 8b
    .word 9b
