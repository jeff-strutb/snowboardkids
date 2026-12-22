# Matrices, projections, the square root, the sine and the cosine.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 800750E0 cosf
.section .text.cosf, "ax", @progbits
.globl cosf
cosf:
    swc1 $f12, 0x0($sp)
    lw $v0, 0x0($sp)
    sra $v0, $v0, 22
    andi $v0, $v0, 0x1FF
    slti $v0, $v0, 0x136
    beq $v0, $zero, 4f
     nop
    mtc1 $zero, $f0
    nop
    c.lt.s $f0, $f12
    nop
    nop
    bc1t 1f
     mov.s $f4, $f12
    neg.s $f4, $f12
1:
    lui $at, %hi(D_8009EB78)
    ldc1 $f0, %lo(D_8009EB78)($at)       # 0.3183098861837907
    cvt.d.s $f6, $f4
    mul.d $f0, $f6, $f0
    lui $at, %hi(D_8009EB98)
    ldc1 $f2, %lo(D_8009EB98)($at)       # 0.5
    add.d $f4, $f0, $f2
    mtc1 $zero, $f0
    mtc1 $zero, $f1
    nop
    c.le.d $f0, $f4
    nop
    nop
    bc1fl 2f
     sub.d $f0, $f4, $f2
    add.d $f0, $f4, $f2
2:
    trunc.w.d $f2, $f0
    mfc1 $v1, $f2
    lui $at, %hi(D_8009EBA0)
    ldc1 $f0, %lo(D_8009EBA0)($at)       # 0.5
    mtc1 $v1, $f4
    nop
    cvt.d.w $f4, $f4
    sub.d $f4, $f4, $f0
    lui $at, %hi(D_8009EB80)
    ldc1 $f2, %lo(D_8009EB80)($at)       # 3.1415926218032837
    mul.d $f2, $f4, $f2
    lui $at, %hi(D_8009EB88)
    ldc1 $f0, %lo(D_8009EB88)($at)       # 3.178650954705639e-08
    mul.d $f0, $f4, $f0
    sub.d $f6, $f6, $f2
    sub.d $f6, $f6, $f0
    mul.d $f4, $f6, $f6
    lui $at, %hi(D_8009EB70)
    ldc1 $f0, %lo(D_8009EB70)($at)       # 2.605780637968037e-06
    mul.d $f0, $f0, $f4
    lui $at, %hi(D_8009EB68)
    ldc1 $f2, %lo(D_8009EB68)($at)       # -0.0001980960290193795
    add.d $f0, $f0, $f2
    mul.d $f0, $f0, $f4
    lui $at, %hi(D_8009EB60)
    ldc1 $f2, %lo(D_8009EB60)($at)       # 0.008333066246082155
    add.d $f0, $f0, $f2
    mul.d $f0, $f0, $f4
    nop
    mul.d $f4, $f6, $f4
    lui $at, %hi(D_8009EB58)
    ldc1 $f2, %lo(D_8009EB58)($at)       # -0.16666659550427756
    add.d $f0, $f0, $f2
    mul.d $f4, $f4, $f0
    andi $v0, $v1, 0x1
    bne $v0, $zero, 3f
     add.d $f0, $f6, $f4
    j 6f
     cvt.s.d $f0, $f0
3:
    cvt.s.d $f0, $f0
    j 6f
     neg.s $f0, $f0
4:
    c.eq.s $f12, $f12
    nop
    bc1f 5f
     nop
    lui $at, %hi(D_8009EB90)
    j 6f
     lwc1 $f0, %lo(D_8009EB90)($at)       # 0f
5:
    lui $at, %hi(D_8009EF70)
    lwc1 $f0, %lo(D_8009EF70)($at)       # nanf
6:
    jr $ra
     nop

# @library 80075230 coss
.section .text.coss, "ax", @progbits
.globl coss
coss:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addiu $a0, $a0, 0x4000
    jal sins
     andi $a0, $a0, 0xFFFF
    sll $v0, $v0, 16
    lw $ra, 0x10($sp)
    sra $v0, $v0, 16
    jr $ra
     addiu $sp, $sp, 0x18

# @library 80075260 guLookAtReflectF
.section .text.guLookAtReflectF, "ax", @progbits
.globl guLookAtReflectF
guLookAtReflectF:
    addiu $sp, $sp, -0x68
    sdc1 $f28, 0x58($sp)
    lwc1 $f28, 0x88($sp)
    sdc1 $f30, 0x60($sp)
    lwc1 $f30, 0x8C($sp)
    sdc1 $f26, 0x50($sp)
    lwc1 $f26, 0x90($sp)
    sdc1 $f20, 0x38($sp)
    lwc1 $f20, 0x7C($sp)
    sdc1 $f22, 0x40($sp)
    lwc1 $f22, 0x80($sp)
    sdc1 $f24, 0x48($sp)
    lwc1 $f24, 0x84($sp)
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $s5, 0x24($sp)
    addu $s5, $a2, $zero
    sw $fp, 0x30($sp)
    addu $fp, $a3, $zero
    sw $ra, 0x34($sp)
    sw $s7, 0x2C($sp)
    sw $s6, 0x28($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    jal guMtxIdentF
     sw $s2, 0x18($sp)
    mtc1 $s5, $f14
    nop
    sub.s $f14, $f20, $f14
    mfc1 $s4, $f14
    nop
    mtc1 $s4, $f16
    nop
    mul.s $f0, $f14, $f16
    mtc1 $fp, $f14
    nop
    sub.s $f14, $f22, $f14
    mfc1 $s3, $f14
    nop
    mtc1 $s3, $f16
    nop
    mul.s $f4, $f14, $f16
    lwc1 $f14, 0x78($sp)
    sub.s $f14, $f24, $f14
    mfc1 $s2, $f14
    nop
    mtc1 $s2, $f16
    nop
    mul.s $f2, $f14, $f16
    add.s $f0, $f0, $f4
    add.s $f12, $f0, $f2
    sqrt.s $f2, $f12
    c.eq.s $f2, $f2
    nop
    bc1t 1f
     nop
    jal sqrtf
     nop
    mov.s $f2, $f0
1:
    lui $at, %hi(D_8009EBB0)
    ldc1 $f0, %lo(D_8009EBB0)($at)       # -1.0
    cvt.d.s $f2, $f2
    div.d $f0, $f0, $f2
    mtc1 $s2, $f16
    cvt.s.d $f2, $f0
    mul.s $f16, $f16, $f2
    mtc1 $s4, $f14
    nop
    mul.s $f14, $f14, $f2
    nop
    mul.s $f4, $f30, $f16
    mfc1 $s4, $f14
    mtc1 $s3, $f14
    nop
    mul.s $f14, $f14, $f2
    mfc1 $s2, $f16
    mtc1 $s4, $f16
    nop
    mul.s $f8, $f26, $f16
    nop
    mul.s $f0, $f26, $f14
    mfc1 $s3, $f14
    mtc1 $s2, $f14
    nop
    mul.s $f2, $f28, $f14
    mtc1 $s3, $f16
    nop
    mul.s $f10, $f28, $f16
    mtc1 $s4, $f14
    nop
    mul.s $f6, $f30, $f14
    sub.s $f20, $f4, $f0
    mul.s $f0, $f20, $f20
    sub.s $f22, $f8, $f2
    mul.s $f4, $f22, $f22
    sub.s $f24, $f10, $f6
    mul.s $f2, $f24, $f24
    add.s $f0, $f0, $f4
    add.s $f12, $f0, $f2
    sqrt.s $f0, $f12
    c.eq.s $f0, $f0
    nop
    bc1t 2f
     nop
    jal sqrtf
     nop
2:
    lui $at, %hi(D_8009EBBC)
    lw $s6, %lo(D_8009EBB8)($at)
    lw $s7, %lo(D_8009EBBC)($at)
    mtc1 $s7, $f16
    mtc1 $s6, $f17
    cvt.d.s $f0, $f0
    div.d $f0, $f16, $f0
    cvt.s.d $f2, $f0
    mul.s $f20, $f20, $f2
    nop
    mul.s $f24, $f24, $f2
    nop
    mul.s $f22, $f22, $f2
    mtc1 $s3, $f14
    nop
    mul.s $f4, $f14, $f24
    mtc1 $s2, $f16
    nop
    mul.s $f0, $f16, $f22
    nop
    mul.s $f8, $f16, $f20
    mtc1 $s4, $f14
    nop
    mul.s $f2, $f14, $f24
    nop
    mul.s $f10, $f14, $f22
    mtc1 $s3, $f16
    nop
    mul.s $f6, $f16, $f20
    sub.s $f28, $f4, $f0
    mul.s $f0, $f28, $f28
    sub.s $f30, $f8, $f2
    mul.s $f4, $f30, $f30
    sub.s $f26, $f10, $f6
    mul.s $f2, $f26, $f26
    add.s $f0, $f0, $f4
    add.s $f12, $f0, $f2
    sqrt.s $f0, $f12
    c.eq.s $f0, $f0
    nop
    bc1t 3f
     nop
    jal sqrtf
     nop
3:
    mtc1 $s7, $f14
    mtc1 $s6, $f15
    cvt.d.s $f0, $f0
    div.d $f0, $f14, $f0
    cvt.s.d $f2, $f0
    mul.s $f28, $f28, $f2
    lui $at, 0x4300                      # 128f
    mtc1 $at, $f0
    nop
    mul.s $f4, $f20, $f0
    nop
    mul.s $f30, $f30, $f2
    lui $at, 0x42FE                      # 127f
    mtc1 $at, $f0
    nop
    c.lt.s $f4, $f0
    nop
    nop
    bc1f 4f
     mul.s $f26, $f26, $f2
    trunc.w.s $f0, $f4
    mfc1 $v0, $f0
    j 5f
     nop
4:
    li $v0, 0x7F
5:
    lui $at, 0x4300                      # 128f
    mtc1 $at, $f0
    nop
    mul.s $f2, $f22, $f0
    lui $at, 0x42FE                      # 127f
    mtc1 $at, $f0
    nop
    c.lt.s $f2, $f0
    nop
    nop
    bc1f 6f
     sb $v0, 0x8($s0)
    trunc.w.s $f0, $f2
    mfc1 $v0, $f0
    j 7f
     nop
6:
    li $v0, 0x7F
7:
    lui $at, 0x4300                      # 128f
    mtc1 $at, $f0
    nop
    mul.s $f2, $f24, $f0
    lui $at, 0x42FE                      # 127f
    mtc1 $at, $f0
    nop
    c.lt.s $f2, $f0
    nop
    nop
    bc1f 8f
     sb $v0, 0x9($s0)
    trunc.w.s $f0, $f2
    mfc1 $v0, $f0
    j 9f
     nop
8:
    li $v0, 0x7F
9:
    lui $at, 0x4300                      # 128f
    mtc1 $at, $f0
    nop
    mul.s $f2, $f28, $f0
    lui $at, 0x42FE                      # 127f
    mtc1 $at, $f0
    nop
    c.lt.s $f2, $f0
    nop
    nop
    bc1f 10f
     sb $v0, 0xA($s0)
    trunc.w.s $f0, $f2
    mfc1 $v0, $f0
    j 11f
     nop
10:
    li $v0, 0x7F
11:
    lui $at, 0x4300                      # 128f
    mtc1 $at, $f0
    nop
    mul.s $f2, $f30, $f0
    lui $at, 0x42FE                      # 127f
    mtc1 $at, $f0
    nop
    c.lt.s $f2, $f0
    nop
    nop
    bc1f 12f
     sb $v0, 0x18($s0)
    trunc.w.s $f0, $f2
    mfc1 $v0, $f0
    j 13f
     nop
12:
    li $v0, 0x7F
13:
    lui $at, 0x4300                      # 128f
    mtc1 $at, $f0
    nop
    mul.s $f2, $f26, $f0
    lui $at, 0x42FE                      # 127f
    mtc1 $at, $f0
    nop
    c.lt.s $f2, $f0
    nop
    nop
    bc1f 14f
     sb $v0, 0x19($s0)
    trunc.w.s $f0, $f2
    mfc1 $v0, $f0
    nop
    j 15f
     sb $v0, 0x1A($s0)
14:
    li $v0, 0x7F
    sb $v0, 0x1A($s0)
15:
    mtc1 $s5, $f16
    nop
    mul.s $f4, $f16, $f20
    mtc1 $fp, $f14
    nop
    mul.s $f6, $f14, $f22
    mtc1 $s5, $f14
    nop
    mul.s $f2, $f14, $f28
    lwc1 $f16, 0x78($sp)
    mul.s $f8, $f16, $f24
    mtc1 $fp, $f16
    sb $zero, 0x0($s0)
    sb $zero, 0x1($s0)
    sb $zero, 0x2($s0)
    sb $zero, 0x3($s0)
    sb $zero, 0x4($s0)
    mul.s $f10, $f16, $f30
    sb $zero, 0x5($s0)
    sb $zero, 0x6($s0)
    sb $zero, 0x7($s0)
    lwc1 $f14, 0x78($sp)
    mul.s $f12, $f14, $f26
    mtc1 $s5, $f16
    mtc1 $s4, $f14
    li $v0, 0x80
    sb $zero, 0x10($s0)
    sb $v0, 0x11($s0)
    sb $zero, 0x12($s0)
    sb $zero, 0x13($s0)
    sb $zero, 0x14($s0)
    sb $v0, 0x15($s0)
    sb $zero, 0x16($s0)
    sb $zero, 0x17($s0)
    swc1 $f20, 0x0($s1)
    mul.s $f0, $f16, $f14
    add.s $f4, $f4, $f6
    swc1 $f22, 0x10($s1)
    mtc1 $fp, $f16
    mtc1 $s3, $f14
    add.s $f4, $f4, $f8
    swc1 $f24, 0x20($s1)
    swc1 $f28, 0x4($s1)
    mul.s $f8, $f16, $f14
    add.s $f2, $f2, $f10
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f10
    lwc1 $f16, 0x78($sp)
    mtc1 $s2, $f14
    add.s $f2, $f2, $f12
    mul.s $f6, $f16, $f14
    swc1 $f30, 0x14($s1)
    swc1 $f26, 0x24($s1)
    add.s $f0, $f0, $f8
    sw $s4, 0x8($s1)
    sw $s3, 0x18($s1)
    sw $s2, 0x28($s1)
    add.s $f0, $f0, $f6
    sw $zero, 0xC($s1)
    sw $zero, 0x1C($s1)
    sw $zero, 0x2C($s1)
    neg.s $f4, $f4
    swc1 $f10, 0x3C($s1)
    neg.s $f2, $f2
    swc1 $f4, 0x30($s1)
    neg.s $f0, $f0
    swc1 $f2, 0x34($s1)
    swc1 $f0, 0x38($s1)
    lw $ra, 0x34($sp)
    lw $fp, 0x30($sp)
    lw $s7, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    ldc1 $f30, 0x60($sp)
    ldc1 $f28, 0x58($sp)
    ldc1 $f26, 0x50($sp)
    ldc1 $f24, 0x48($sp)
    ldc1 $f22, 0x40($sp)
    ldc1 $f20, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @library 800757D8 guLookAtReflect
.section .text.guLookAtReflect, "ax", @progbits
.globl guLookAtReflect
guLookAtReflect:
    addiu $sp, $sp, -0x78
    lwc1 $f0, 0x88($sp)
    lwc1 $f2, 0x8C($sp)
    lwc1 $f4, 0x90($sp)
    lwc1 $f6, 0x94($sp)
    lwc1 $f8, 0x98($sp)
    lwc1 $f10, 0x9C($sp)
    lwc1 $f12, 0xA0($sp)
    sw $s0, 0x70($sp)
    addu $s0, $a0, $zero
    addiu $a0, $sp, 0x30
    sw $ra, 0x74($sp)
    swc1 $f0, 0x10($sp)
    swc1 $f2, 0x14($sp)
    swc1 $f4, 0x18($sp)
    swc1 $f6, 0x1C($sp)
    swc1 $f8, 0x20($sp)
    swc1 $f10, 0x24($sp)
    jal guLookAtReflectF
     swc1 $f12, 0x28($sp)
    addiu $a0, $sp, 0x30
    jal guMtxF2L
     addu $a1, $s0, $zero
    lw $ra, 0x74($sp)
    lw $s0, 0x70($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @library 80075850 guMtxF2L
.section .text.guMtxF2L, "ax", @progbits
.globl guMtxF2L
guMtxF2L:
    addu $t0, $a1, $zero
    addiu $t1, $t0, 0x20
    addu $t3, $zero, $zero
    lui $at, 0x4780                      # 65536f
    mtc1 $at, $f6
    lui $t4, 0xFFFF                      # 0xFFFF0000
    addu $t2, $a0, $zero
1:
    addu $a3, $zero, $zero
    addu $a2, $t2, $zero
2:
    lwc1 $f2, 0x0($a2)
    mul.s $f2, $f2, $f6
    lwc1 $f0, 0x4($a2)
    mul.s $f0, $f0, $f6
    addiu $a2, $a2, 0x8
    addiu $a3, $a3, 0x1
    trunc.w.s $f4, $f2
    mfc1 $a0, $f4
    trunc.w.s $f2, $f0
    mfc1 $a1, $f2
    and $v0, $a0, $t4
    srl $v1, $a1, 16
    or $v0, $v0, $v1
    sw $v0, 0x0($t0)
    addiu $t0, $t0, 0x4
    sll $a0, $a0, 16
    and $a0, $a0, $t4
    andi $a1, $a1, 0xFFFF
    or $a0, $a0, $a1
    sw $a0, 0x0($t1)
    slti $v0, $a3, 0x2
    bne $v0, $zero, 2b
     addiu $t1, $t1, 0x4
    addiu $t3, $t3, 0x1
    slti $v0, $t3, 0x4
    bne $v0, $zero, 1b
     addiu $t2, $t2, 0x10
    jr $ra
     nop

# @library 800758E8 guMtxL2F
.section .text.guMtxL2F, "ax", @progbits
.globl guMtxL2F
guMtxL2F:
    addiu $sp, $sp, -0x8
    addiu $t0, $a1, 0x20
    addu $t1, $zero, $zero
    lui $t2, 0xFFFF                      # 0xFFFF0000
    lui $at, 0x3780                      # 1.52587891e-05f
    mtc1 $at, $f4
1:
    addu $a3, $zero, $zero
    addu $a2, $a0, $zero
2:
    lw $v0, 0x0($a1)
    lhu $v1, 0x0($t0)
    and $v0, $v0, $t2
    or $v0, $v0, $v1
    sw $v0, 0x0($sp)
    lw $v1, 0x0($a1)
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    mul.s $f2, $f2, $f4
    lhu $v0, 0x2($t0)
    sll $v1, $v1, 16
    and $v1, $v1, $t2
    or $v1, $v1, $v0
    mtc1 $v1, $f0
    nop
    cvt.s.w $f0, $f0
    mul.s $f0, $f0, $f4
    addiu $a3, $a3, 0x1
    addiu $t0, $t0, 0x4
    addiu $a1, $a1, 0x4
    slti $v0, $a3, 0x2
    sw $v1, 0x4($sp)
    swc1 $f2, 0x0($a2)
    swc1 $f0, 0x4($a2)
    bne $v0, $zero, 2b
     addiu $a2, $a2, 0x8
    addiu $t1, $t1, 0x1
    slti $v0, $t1, 0x4
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x10
    addiu $sp, $sp, 0x8
    jr $ra
     nop

# @library 80075990 guMtxIdentF
.section .text.guMtxIdentF, "ax", @progbits
.globl guMtxIdentF
guMtxIdentF:
    addu $a2, $zero, $zero
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f0
    addu $a3, $a0, $zero
1:
    addu $v1, $zero, $zero
    addu $a1, $a0, $zero
2:
    bnel $a2, $v1, 3f
     sw $zero, 0x0($a1)
    swc1 $f0, 0x0($a3)
3:
    addiu $v1, $v1, 0x1
    slti $v0, $v1, 0x4
    bne $v0, $zero, 2b
     addiu $a1, $a1, 0x4
    addiu $a3, $a3, 0x14
    addiu $a2, $a2, 0x1
    slti $v0, $a2, 0x4
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x10
    jr $ra
     nop

# @library 800759E0 guMtxIdent
.section .text.guMtxIdent, "ax", @progbits
.globl guMtxIdent
guMtxIdent:
    addiu $sp, $sp, -0x40
    addu $a2, $zero, $zero
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f0
    addu $t1, $sp, $zero
    addu $t0, $sp, $zero
1:
    addu $v1, $zero, $zero
    addu $a3, $t1, $zero
    addu $a1, $t0, $zero
2:
    bnel $a2, $v1, 3f
     sw $zero, 0x0($a1)
    swc1 $f0, 0x0($a3)
3:
    addiu $v1, $v1, 0x1
    slti $v0, $v1, 0x4
    bne $v0, $zero, 2b
     addiu $a1, $a1, 0x4
    addiu $t1, $t1, 0x14
    addiu $a2, $a2, 0x1
    slti $v0, $a2, 0x4
    bne $v0, $zero, 1b
     addiu $t0, $t0, 0x10
    addu $t0, $a0, $zero
    addiu $t1, $t0, 0x20
    addu $t3, $zero, $zero
    lui $at, 0x4780                      # 65536f
    mtc1 $at, $f6
    lui $t4, 0xFFFF                      # 0xFFFF0000
    addu $t2, $sp, $zero
4:
    addu $a3, $zero, $zero
    addu $a2, $t2, $zero
5:
    lwc1 $f2, 0x0($a2)
    mul.s $f2, $f2, $f6
    lwc1 $f0, 0x4($a2)
    mul.s $f0, $f0, $f6
    addiu $a2, $a2, 0x8
    addiu $a3, $a3, 0x1
    trunc.w.s $f4, $f2
    mfc1 $a0, $f4
    trunc.w.s $f2, $f0
    mfc1 $a1, $f2
    and $v0, $a0, $t4
    srl $v1, $a1, 16
    or $v0, $v0, $v1
    sw $v0, 0x0($t0)
    addiu $t0, $t0, 0x4
    sll $a0, $a0, 16
    and $a0, $a0, $t4
    andi $a1, $a1, 0xFFFF
    or $a0, $a0, $a1
    sw $a0, 0x0($t1)
    slti $v0, $a3, 0x2
    bne $v0, $zero, 5b
     addiu $t1, $t1, 0x4
    addiu $t3, $t3, 0x1
    slti $v0, $t3, 0x4
    bne $v0, $zero, 4b
     addiu $t2, $t2, 0x10
    addiu $sp, $sp, 0x40
    jr $ra
     nop

# @library 80075AD0 guPerspectiveF
.section .text.guPerspectiveF, "ax", @progbits
.globl guPerspectiveF
guPerspectiveF:
    addiu $sp, $sp, -0x50
    sdc1 $f26, 0x38($sp)
    lwc1 $f26, 0x60($sp)
    sdc1 $f28, 0x40($sp)
    lwc1 $f28, 0x64($sp)
    sdc1 $f30, 0x48($sp)
    lwc1 $f30, 0x68($sp)
    sdc1 $f24, 0x30($sp)
    mtc1 $a2, $f24
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    sdc1 $f22, 0x28($sp)
    mtc1 $a3, $f22
    sw $ra, 0x18($sp)
    sdc1 $f20, 0x20($sp)
    jal guMtxIdentF
     addu $s1, $a1, $zero
    lui $at, %hi(D_8009EBC0)
    ldc1 $f2, %lo(D_8009EBC0)($at)       # 0.017453292222222222
    cvt.d.s $f0, $f24
    mul.d $f0, $f0, $f2
    lui $at, 0x4000                      # 2f
    mtc1 $at, $f20
    cvt.s.d $f24, $f0
    div.s $f20, $f24, $f20
    jal cosf
     mov.s $f12, $f20
    mov.s $f12, $f20
    jal sinf
     mov.s $f20, $f0
    div.s $f20, $f20, $f0
    add.s $f4, $f26, $f28
    sub.s $f2, $f26, $f28
    div.s $f4, $f4, $f2
    add.s $f0, $f26, $f26
    mul.s $f0, $f0, $f28
    div.s $f0, $f0, $f2
    div.s $f22, $f20, $f22
    lui $at, 0xBF80                      # -1f
    mtc1 $at, $f2
    addu $a1, $zero, $zero
    sw $zero, 0x3C($s0)
    swc1 $f2, 0x2C($s0)
    swc1 $f20, 0x14($s0)
    swc1 $f4, 0x28($s0)
    swc1 $f0, 0x38($s0)
    swc1 $f22, 0x0($s0)
1:
    addu $a0, $zero, $zero
    addu $v1, $s0, $zero
2:
    lwc1 $f0, 0x0($v1)
    mul.s $f0, $f0, $f30
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x4
    swc1 $f0, 0x0($v1)
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x4
    addiu $a1, $a1, 0x1
    slti $v0, $a1, 0x4
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x10
    beq $s1, $zero, 6f
     nop
    add.s $f2, $f26, $f28
    lui $at, %hi(D_8009EBC8)
    ldc1 $f0, %lo(D_8009EBC8)($at)       # 2.0
    cvt.d.s $f2, $f2
    c.le.d $f2, $f0
    nop
    nop
    bc1t 5f
     ori $v0, $zero, 0xFFFF
    lui $at, %hi(D_8009EBD0)
    ldc1 $f0, %lo(D_8009EBD0)($at)       # 131072.0
    div.d $f2, $f0, $f2
    lui $at, %hi(D_8009EBD8)
    ldc1 $f0, %lo(D_8009EBD8)($at)       # 2147483648.0
    c.le.d $f0, $f2
    nop
    nop
    bc1tl 3f
     sub.d $f0, $f2, $f0
    trunc.w.d $f0, $f2
    mfc1 $v1, $f0
    nop
    j 4f
     addu $v0, $v1, $zero
3:
    trunc.w.d $f2, $f0
    mfc1 $v1, $f2
    lui $v0, 0x8000                      # 0x80000000
    or $v1, $v1, $v0
    addu $v0, $v1, $zero
4:
    sh $v0, 0x0($s1)
    andi $v0, $v0, 0xFFFF
    bne $v0, $zero, 6f
     li $v0, 0x1
5:
    sh $v0, 0x0($s1)
6:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    ldc1 $f30, 0x48($sp)
    ldc1 $f28, 0x40($sp)
    ldc1 $f26, 0x38($sp)
    ldc1 $f24, 0x30($sp)
    ldc1 $f22, 0x28($sp)
    ldc1 $f20, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @library 80075C80 guPerspective
.section .text.guPerspective, "ax", @progbits
.globl guPerspective
guPerspective:
    addiu $sp, $sp, -0x88
    sdc1 $f24, 0x70($sp)
    lwc1 $f24, 0x98($sp)
    sdc1 $f26, 0x78($sp)
    lwc1 $f26, 0x9C($sp)
    sdc1 $f28, 0x80($sp)
    lwc1 $f28, 0xA0($sp)
    sdc1 $f20, 0x60($sp)
    mtc1 $a2, $f20
    sw $s2, 0x58($sp)
    addu $s2, $a0, $zero
    sw $s1, 0x54($sp)
    addu $s1, $a1, $zero
    sw $s0, 0x50($sp)
    addiu $s0, $sp, 0x10
    sdc1 $f22, 0x68($sp)
    mtc1 $a3, $f22
    sw $ra, 0x5C($sp)
    jal guMtxIdentF
     addu $a0, $s0, $zero
    lui $at, %hi(D_8009EBE0)
    ldc1 $f0, %lo(D_8009EBE0)($at)       # 0.017453292222222222
    cvt.d.s $f20, $f20
    mul.d $f20, $f20, $f0
    lui $at, 0x4000                      # 2f
    mtc1 $at, $f0
    cvt.s.d $f20, $f20
    div.s $f20, $f20, $f0
    jal cosf
     mov.s $f12, $f20
    mov.s $f12, $f20
    jal sinf
     mov.s $f20, $f0
    div.s $f20, $f20, $f0
    add.s $f4, $f24, $f26
    sub.s $f2, $f24, $f26
    div.s $f4, $f4, $f2
    add.s $f0, $f24, $f24
    mul.s $f0, $f0, $f26
    div.s $f0, $f0, $f2
    div.s $f22, $f20, $f22
    lui $at, 0xBF80                      # -1f
    mtc1 $at, $f2
    addu $a1, $zero, $zero
    sw $zero, 0x4C($sp)
    swc1 $f2, 0x3C($sp)
    swc1 $f20, 0x24($sp)
    swc1 $f4, 0x38($sp)
    swc1 $f0, 0x48($sp)
    swc1 $f22, 0x10($sp)
1:
    addu $a0, $zero, $zero
    addu $v1, $s0, $zero
2:
    lwc1 $f0, 0x0($v1)
    mul.s $f0, $f0, $f28
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x4
    swc1 $f0, 0x0($v1)
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x4
    addiu $a1, $a1, 0x1
    slti $v0, $a1, 0x4
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x10
    beql $s1, $zero, 6f
     addiu $a0, $sp, 0x10
    add.s $f2, $f24, $f26
    lui $at, %hi(D_8009EBE8)
    ldc1 $f0, %lo(D_8009EBE8)($at)       # 2.0
    cvt.d.s $f2, $f2
    c.le.d $f2, $f0
    nop
    nop
    bc1t 5f
     ori $v0, $zero, 0xFFFF
    lui $at, %hi(D_8009EBF0)
    ldc1 $f0, %lo(D_8009EBF0)($at)       # 131072.0
    div.d $f2, $f0, $f2
    lui $at, %hi(D_8009EBF8)
    ldc1 $f0, %lo(D_8009EBF8)($at)       # 2147483648.0
    c.le.d $f0, $f2
    nop
    nop
    bc1tl 3f
     sub.d $f0, $f2, $f0
    trunc.w.d $f0, $f2
    mfc1 $v1, $f0
    nop
    j 4f
     addu $v0, $v1, $zero
3:
    trunc.w.d $f2, $f0
    mfc1 $v1, $f2
    lui $v0, 0x8000                      # 0x80000000
    or $v1, $v1, $v0
    addu $v0, $v1, $zero
4:
    sh $v0, 0x0($s1)
    andi $v0, $v0, 0xFFFF
    bne $v0, $zero, 6f
     addiu $a0, $sp, 0x10
    li $v0, 0x1
5:
    sh $v0, 0x0($s1)
    addiu $a0, $sp, 0x10
6:
    jal guMtxF2L
     addu $a1, $s2, $zero
    lw $ra, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    ldc1 $f28, 0x80($sp)
    ldc1 $f26, 0x78($sp)
    ldc1 $f24, 0x70($sp)
    ldc1 $f22, 0x68($sp)
    ldc1 $f20, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @library 80075E50 sinf
.section .text.sinf, "ax", @progbits
.globl sinf
sinf:
    swc1 $f12, 0x0($sp)
    lw $v0, 0x0($sp)
    sra $v1, $v0, 22
    andi $v1, $v1, 0x1FF
    slti $v0, $v1, 0xFF
    beq $v0, $zero, 2f
     slti $v0, $v1, 0xE6
    bne $v0, $zero, 1f
     cvt.d.s $f6, $f12
    nop
    mul.d $f4, $f6, $f6
    lui $at, %hi(D_8009EC20)
    ldc1 $f0, %lo(D_8009EC20)($at)       # 2.605780637968037e-06
    mul.d $f0, $f0, $f4
    lui $at, %hi(D_8009EC18)
    ldc1 $f2, %lo(D_8009EC18)($at)       # -0.0001980960290193795
    add.d $f0, $f0, $f2
    mul.d $f0, $f0, $f4
    lui $at, %hi(D_8009EC10)
    ldc1 $f2, %lo(D_8009EC10)($at)       # 0.008333066246082155
    add.d $f0, $f0, $f2
    mul.d $f0, $f0, $f4
    nop
    mul.d $f2, $f6, $f4
    lui $at, %hi(D_8009EC08)
    ldc1 $f4, %lo(D_8009EC08)($at)       # -0.16666659550427756
    add.d $f0, $f0, $f4
    mul.d $f2, $f2, $f0
    add.d $f0, $f6, $f2
    j 8f
     cvt.s.d $f0, $f0
1:
    j 8f
     mov.s $f0, $f12
2:
    slti $v0, $v1, 0x136
    beq $v0, $zero, 6f
     nop
    lui $at, %hi(D_8009EC28)
    ldc1 $f0, %lo(D_8009EC28)($at)       # 0.3183098861837907
    cvt.d.s $f6, $f12
    mul.d $f4, $f6, $f0
    mtc1 $zero, $f0
    mtc1 $zero, $f1
    nop
    c.le.d $f0, $f4
    nop
    bc1f 3f
     nop
    lui $at, %hi(D_8009EC48)
    ldc1 $f0, %lo(D_8009EC48)($at)       # 0.5
    j 4f
     add.d $f0, $f4, $f0
3:
    lui $at, %hi(D_8009EC50)
    ldc1 $f0, %lo(D_8009EC50)($at)       # 0.5
    sub.d $f0, $f4, $f0
4:
    trunc.w.d $f2, $f0
    mfc1 $v1, $f2
    lui $at, %hi(D_8009EC30)
    ldc1 $f2, %lo(D_8009EC30)($at)       # 3.1415926218032837
    mtc1 $v1, $f4
    nop
    cvt.d.w $f4, $f4
    mul.d $f2, $f4, $f2
    lui $at, %hi(D_8009EC38)
    ldc1 $f0, %lo(D_8009EC38)($at)       # 3.178650954705639e-08
    mul.d $f0, $f4, $f0
    sub.d $f6, $f6, $f2
    sub.d $f6, $f6, $f0
    mul.d $f4, $f6, $f6
    lui $at, %hi(D_8009EC20)
    ldc1 $f0, %lo(D_8009EC20)($at)       # 2.605780637968037e-06
    mul.d $f0, $f0, $f4
    lui $at, %hi(D_8009EC18)
    ldc1 $f2, %lo(D_8009EC18)($at)       # -0.0001980960290193795
    add.d $f0, $f0, $f2
    mul.d $f0, $f0, $f4
    lui $at, %hi(D_8009EC10)
    ldc1 $f2, %lo(D_8009EC10)($at)       # 0.008333066246082155
    add.d $f0, $f0, $f2
    mul.d $f0, $f0, $f4
    nop
    mul.d $f2, $f6, $f4
    lui $at, %hi(D_8009EC08)
    ldc1 $f4, %lo(D_8009EC08)($at)       # -0.16666659550427756
    add.d $f0, $f0, $f4
    mul.d $f2, $f2, $f0
    andi $v0, $v1, 0x1
    bne $v0, $zero, 5f
     add.d $f0, $f6, $f2
    j 8f
     cvt.s.d $f0, $f0
5:
    cvt.s.d $f0, $f0
    j 8f
     neg.s $f0, $f0
6:
    c.eq.s $f12, $f12
    nop
    bc1f 7f
     nop
    lui $at, %hi(D_8009EC40)
    j 8f
     lwc1 $f0, %lo(D_8009EC40)($at)       # 0f
7:
    lui $at, %hi(D_8009EF70)
    lwc1 $f0, %lo(D_8009EF70)($at)       # nanf
8:
    jr $ra
     nop

# @library 80075FF0 sins
.section .text.sins, "ax", @progbits
.globl sins
sins:
    andi $a0, $a0, 0xFFFF
    srl $a0, $a0, 4
    andi $v0, $a0, 0x400
    beq $v0, $zero, 1f
     addu $a1, $a0, $zero
    nor $v0, $zero, $a0
    j 2f
     andi $v0, $v0, 0x3FF
1:
    andi $v0, $a0, 0x3FF
2:
    sll $v0, $v0, 1
    lui $v1, %hi(D_8009B310)
    addu $v1, $v1, $v0
    lhu $v1, %lo(D_8009B310)($v1)
    andi $v0, $a1, 0x800
    bne $v0, $zero, 3f
     subu $v0, $zero, $v1
    j 4f
     sll $v0, $v1, 16
3:
    sll $v0, $v0, 16
4:
    jr $ra
     sra $v0, $v0, 16

# @library 8007F2B0 sqrtf
.section .text.sqrtf, "ax", @progbits
.globl sqrtf
sqrtf:
    jr $ra
     sqrt.s $f0, $f12
