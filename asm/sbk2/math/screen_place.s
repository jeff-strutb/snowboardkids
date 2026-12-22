# Where a place in the world stands on the screen.

.set noreorder
.set noat
.set nomacro

# @routine 80035FE0 ScreenPlaceFind
# WHAT IT DOES: Finds the dot of the screen where a place in the world is seen.
# HOW: Turns the place into the camera's directions, then divides by its distance times the tangent of
#      half the view. The tangent is worked out as a sine and a cosine. Both ways use the same 25
#      degrees, across for 160 dots and down for 120.
# Entry: where to put the column and the row, the place. Exit: both are written.
.section .text.ScreenPlaceFind, "ax", @progbits
.globl ScreenPlaceFind
ScreenPlaceFind:
    addiu $sp, $sp, -0x40
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sw $s0, 0x10($sp)
    sw $ra, 0x20($sp)
    sw $s1, 0x14($sp)
    sdc1 $f24, 0x38($sp)
    sdc1 $f22, 0x30($sp)
    sdc1 $f20, 0x28($sp)
    jal SceneMemory
     addu $s0, $a2, $zero
    lh $v1, 0x120($v0)
    lui $at, 0x4600                      # 8192f
    mtc1 $at, $f6
    mtc1 $v1, $f14
    nop
    cvt.s.w $f14, $f14
    div.s $f14, $f14, $f6
    lh $v1, 0x122($v0)
    mtc1 $v1, $f22
    nop
    cvt.s.w $f22, $f22
    div.s $f22, $f22, $f6
    lh $v1, 0x124($v0)
    mtc1 $v1, $f24
    nop
    cvt.s.w $f24, $f24
    div.s $f24, $f24, $f6
    lh $v1, 0x126($v0)
    mtc1 $v1, $f8
    nop
    cvt.s.w $f8, $f8
    div.s $f8, $f8, $f6
    lh $v1, 0x128($v0)
    mtc1 $v1, $f16
    nop
    cvt.s.w $f16, $f16
    div.s $f16, $f16, $f6
    lh $v1, 0x12A($v0)
    mtc1 $v1, $f18
    nop
    cvt.s.w $f18, $f18
    div.s $f18, $f18, $f6
    lh $v1, 0x12C($v0)
    mtc1 $v1, $f20
    nop
    cvt.s.w $f20, $f20
    div.s $f20, $f20, $f6
    lw $a1, 0x134($v0)
    lw $v1, 0x0($s0)
    lw $a0, 0x4($s0)
    subu $v1, $v1, $a1
    mtc1 $v1, $f0
    nop
    cvt.s.w $f0, $f0
    mul.s $f14, $f0, $f14
    lw $v1, 0x138($v0)
    lw $a1, 0x8($s0)
    subu $a0, $a0, $v1
    mtc1 $a0, $f12
    nop
    cvt.s.w $f12, $f12
    lh $v1, 0x12E($v0)
    mul.s $f22, $f12, $f22
    lw $a0, 0x13C($v0)
    mtc1 $v1, $f10
    nop
    cvt.s.w $f10, $f10
    div.s $f10, $f10, $f6
    subu $a1, $a1, $a0
    mtc1 $a1, $f4
    nop
    cvt.s.w $f4, $f4
    mul.s $f24, $f4, $f24
    nop
    mul.s $f8, $f0, $f8
    nop
    mul.s $f16, $f12, $f16
    lh $v0, 0x130($v0)
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    div.s $f2, $f2, $f6
    mul.s $f18, $f4, $f18
    nop
    mul.s $f0, $f0, $f20
    add.s $f14, $f14, $f22
    add.s $f14, $f14, $f24
    mul.s $f12, $f12, $f10
    add.s $f8, $f8, $f16
    add.s $f8, $f8, $f18
    mul.s $f4, $f4, $f2
    add.s $f0, $f0, $f12
    lui $at, 0x3EDF                      # 0x3EDF66F3
    ori $at, $at, 0x66F3
    mtc1 $at, $f22
    add.s $f0, $f0, $f4
    trunc.w.s $f2, $f14
    mfc1 $s1, $f2
    trunc.w.s $f2, $f8
    mfc1 $s0, $f2
    trunc.w.s $f2, $f0
    mfc1 $v0, $f2
    nop
    mtc1 $v0, $f20
    nop
    cvt.s.w $f20, $f20
    jal sinf
     mov.s $f12, $f22
    nop
    mul.s $f20, $f20, $f0
    jal cosf
     mov.s $f12, $f22
    div.s $f20, $f20, $f0
    subu $s0, $zero, $s0
    mtc1 $s0, $f0
    nop
    cvt.s.w $f0, $f0
    div.s $f4, $f0, $f20
    lui $at, 0x42F0                      # 120f
    mtc1 $at, $f0
    mtc1 $s1, $f2
    nop
    cvt.s.w $f2, $f2
    mul.s $f0, $f4, $f0
    div.s $f4, $f2, $f20
    lui $at, 0x4320                      # 160f
    mtc1 $at, $f2
    nop
    mul.s $f2, $f4, $f2
    trunc.w.s $f4, $f0
    mfc1 $v0, $f4
    nop
    subu $v0, $zero, $v0
    addiu $v0, $v0, 0x78
    sw $v0, 0x0($s2)
    trunc.w.s $f0, $f2
    mfc1 $v0, $f0
    nop
    subu $v0, $zero, $v0
    addiu $v0, $v0, 0xA0
    sw $v0, 0x0($s3)
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    ldc1 $f24, 0x38($sp)
    ldc1 $f22, 0x30($sp)
    ldc1 $f20, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40
