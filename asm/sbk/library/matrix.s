# Matrices, projections and the sine and cosine.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 800A3900 guPerspectiveF
.section .text.guPerspectiveF, "ax", @progbits
.globl guPerspectiveF
guPerspectiveF:
    addiu $sp, $sp, -0x30
    mtc1 $a2, $f14
    sw $ra, 0x14($sp)
    sw $a3, 0x3C($sp)
    sw $a0, 0x30($sp)
    sw $a1, 0x34($sp)
    jal guMtxIdentF
     swc1 $f14, 0x38($sp)
    lwc1 $f14, 0x38($sp)
    lui $at, %hi(D_800E1AF0)
    ldc1 $f6, %lo(D_800E1AF0)($at)
    cvt.d.s $f4, $f14
    lui $at, 0x4000                      # 2f
    mul.d $f8, $f4, $f6
    mtc1 $at, $f10
    cvt.s.d $f14, $f8
    div.s $f12, $f14, $f10
    jal cosf
     swc1 $f12, 0x1C($sp)
    lwc1 $f12, 0x1C($sp)
    jal sinf
     swc1 $f0, 0x20($sp)
    lwc1 $f4, 0x20($sp)
    lwc1 $f6, 0x3C($sp)
    lwc1 $f14, 0x40($sp)
    div.s $f2, $f4, $f0
    lwc1 $f16, 0x44($sp)
    lui $at, 0xBF80                      # -1f
    mtc1 $at, $f4
    add.s $f18, $f14, $f16
    lw $v0, 0x30($sp)
    lui $at, 0x4000                      # 0x40000000
    sub.s $f12, $f14, $f16
    lw $a1, 0x34($sp)
    swc1 $f4, 0x2C($v0)
    move $v1, $zero
    li $a0, 0x4
    div.s $f10, $f18, $f12
    swc1 $f2, 0x14($v0)
    div.s $f8, $f2, $f6
    mtc1 $at, $f6
    swc1 $f10, 0x28($v0)
    swc1 $f8, 0x0($v0)
    mul.s $f8, $f6, $f14
    mtc1 $zero, $f6
    nop
    swc1 $f6, 0x3C($v0)
    mul.s $f10, $f8, $f16
    div.s $f4, $f10, $f12
    swc1 $f4, 0x38($v0)
    lwc1 $f0, 0x48($sp)
    lwc1 $f6, 0x0($v0)
    addiu $v1, $v1, 0x1
    lwc1 $f16, 0x4($v0)
    mul.s $f10, $f6, $f0
    lwc1 $f12, 0x8($v0)
    beq $v1, $a0, 2f
     lwc1 $f14, 0xC($v0)
1:
    mul.s $f8, $f16, $f0
    lwc1 $f6, 0x10($v0)
    lwc1 $f16, 0x14($v0)
    mul.s $f4, $f12, $f0
    lwc1 $f12, 0x18($v0)
    addiu $v1, $v1, 0x1
    mul.s $f2, $f14, $f0
    lwc1 $f14, 0x1C($v0)
    swc1 $f10, 0x0($v0)
    mul.s $f10, $f6, $f0
    swc1 $f8, 0x4($v0)
    swc1 $f4, 0x8($v0)
    addiu $v0, $v0, 0x10
    bne $v1, $a0, 1b
     swc1 $f2, -0x4($v0)
2:
    mul.s $f8, $f16, $f0
    addiu $v0, $v0, 0x10
    swc1 $f10, -0x10($v0)
    mul.s $f4, $f12, $f0
    nop
    mul.s $f2, $f14, $f0
    swc1 $f8, -0xC($v0)
    swc1 $f4, -0x8($v0)
    swc1 $f2, -0x4($v0)
    beq $a1, $zero, 7f
     lui $at, 0x4000                      # 2.0, a double
    mtc1 $at, $f9
    mtc1 $zero, $f8
    cvt.d.s $f0, $f18
    ori $t6, $zero, 0xFFFF
    c.le.d $f0, $f8
    lui $at, 0x4100                      # 131072.0, a double
    bc1fl 3f
     mtc1 $at, $f11
    b 7f
     sh $t6, 0x0($a1)
    mtc1 $at, $f11
3:
    mtc1 $zero, $f10
    li $t8, 0x1
    lui $at, 0x41E0                      # 0x41E00000
    div.d $f4, $f10, $f0
    li $t0, 0x1
    cfc1 $t7, $31
    ctc1 $t8, $31
    nop
    cvt.w.d $f6, $f4
    cfc1 $t8, $31
    nop
    andi $t8, $t8, 0x78
    beql $t8, $zero, 5f
     mfc1 $t8, $f6
    mtc1 $at, $f7
    mtc1 $zero, $f6
    li $t8, 0x1
    sub.d $f6, $f4, $f6
    ctc1 $t8, $31
    nop
    cvt.w.d $f6, $f6
    cfc1 $t8, $31
    nop
    andi $t8, $t8, 0x78
    bne $t8, $zero, 4f
     nop
    mfc1 $t8, $f6
    lui $at, 0x8000                      # 0x80000000
    b 6f
     or $t8, $t8, $at
4:
    b 6f
     li $t8, -0x1
    mfc1 $t8, $f6
5:
    nop
    bltz $t8, 4b
     nop
6:
    ctc1 $t7, $31
    andi $t9, $t8, 0xFFFF
    bgtz $t9, 7f
     sh $t8, 0x0($a1)
    sh $t0, 0x0($a1)
7:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @library 800A3B30 guPerspective
.section .text.guPerspective, "ax", @progbits
.globl guPerspective
guPerspective:
    addiu $sp, $sp, -0x68
    mtc1 $a2, $f12
    mtc1 $a3, $f14
    lwc1 $f4, 0x78($sp)
    lwc1 $f6, 0x7C($sp)
    lwc1 $f8, 0x80($sp)
    sw $ra, 0x24($sp)
    sw $a0, 0x68($sp)
    mfc1 $a2, $f12
    mfc1 $a3, $f14
    addiu $a0, $sp, 0x28
    swc1 $f4, 0x10($sp)
    swc1 $f6, 0x14($sp)
    jal guPerspectiveF
     swc1 $f8, 0x18($sp)
    addiu $a0, $sp, 0x28
    jal guMtxF2L
     lw $a1, 0x68($sp)
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x68
    jr $ra
     nop

# @library 800A5570 sinf
.section .text.sinf, "ax", @progbits
.globl sinf
sinf:
    swc1 $f12, 0x0($sp)
    lw $v0, 0x0($sp)
    lwc1 $f4, 0x0($sp)
    sra $v1, $v0, 22
    andi $t6, $v1, 0x1FF
    slti $at, $t6, 0xFF
    beq $at, $zero, 2f
     move $v1, $t6
    slti $at, $t6, 0xE6
    bne $at, $zero, 1f
     cvt.d.s $f2, $f4
    mul.d $f12, $f2, $f2
    lui $v1, %hi(D_800E1B80)
    addiu $v1, $v1, %lo(D_800E1B80)
    ldc1 $f6, 0x20($v1)
    ldc1 $f10, 0x18($v1)
    ldc1 $f4, 0x10($v1)
    mul.d $f8, $f6, $f12
    add.d $f16, $f8, $f10
    ldc1 $f10, 0x8($v1)
    mul.d $f18, $f16, $f12
    add.d $f6, $f18, $f4
    mul.d $f8, $f6, $f12
    add.d $f14, $f10, $f8
    mul.d $f16, $f2, $f12
    nop
    mul.d $f18, $f16, $f14
    add.d $f4, $f18, $f2
    jr $ra
     cvt.s.d $f0, $f4
1:
    jr $ra
     lwc1 $f0, 0x0($sp)
2:
    slti $at, $v1, 0x136
    beq $at, $zero, 6f
     lwc1 $f4, 0x0($sp)
    lwc1 $f6, 0x0($sp)
    lui $at, %hi(D_800E1BA8)
    ldc1 $f10, %lo(D_800E1BA8)($at)
    cvt.d.s $f2, $f6
    mtc1 $zero, $f9
    mul.d $f0, $f2, $f10
    mtc1 $zero, $f8
    lui $at, 0x3FE0                      # 1.75f
    c.le.d $f8, $f0
    nop
    bc1fl 3f
     mtc1 $at, $f7
    lui $at, 0x3FE0                      # 0.5, a double
    mtc1 $at, $f17
    mtc1 $zero, $f16
    nop
    add.d $f18, $f0, $f16
    trunc.w.d $f4, $f18
    mfc1 $v0, $f4
    b 4f
     mtc1 $v0, $f16
    mtc1 $at, $f7
3:
    mtc1 $zero, $f6
    nop
    sub.d $f10, $f0, $f6
    trunc.w.d $f8, $f10
    mfc1 $v0, $f8
    nop
    mtc1 $v0, $f16
4:
    lui $at, %hi(D_800E1BB0)
    ldc1 $f18, %lo(D_800E1BB0)($at)
    cvt.d.w $f0, $f16
    lui $at, %hi(D_800E1BB8)
    ldc1 $f6, %lo(D_800E1BB8)($at)
    lui $v1, %hi(D_800E1B80)
    addiu $v1, $v1, %lo(D_800E1B80)
    mul.d $f4, $f0, $f18
    ldc1 $f8, 0x20($v1)
    ldc1 $f18, 0x18($v1)
    andi $t9, $v0, 0x1
    mul.d $f10, $f0, $f6
    sub.d $f2, $f2, $f4
    sub.d $f2, $f2, $f10
    ldc1 $f10, 0x10($v1)
    mul.d $f12, $f2, $f2
    nop
    mul.d $f16, $f8, $f12
    add.d $f4, $f16, $f18
    ldc1 $f18, 0x8($v1)
    mul.d $f6, $f4, $f12
    add.d $f8, $f6, $f10
    mul.d $f16, $f8, $f12
    bne $t9, $zero, 5f
     add.d $f14, $f18, $f16
    mul.d $f4, $f2, $f12
    nop
    mul.d $f6, $f4, $f14
    add.d $f10, $f6, $f2
    jr $ra
     cvt.s.d $f0, $f10
5:
    mul.d $f8, $f2, $f12
    nop
    mul.d $f18, $f8, $f14
    add.d $f16, $f18, $f2
    cvt.s.d $f0, $f16
    jr $ra
     neg.s $f0, $f0
6:
    c.eq.s $f4, $f4
    lui $at, %hi(D_800E1BC0)
    bc1t 7f
     nop
    lui $at, %hi(D_800E1DA0)
    jr $ra
     lwc1 $f0, %lo(D_800E1DA0)($at)
7:
    lwc1 $f0, %lo(D_800E1BC0)($at)       # 0f
    jr $ra
     nop

# @library 800AA010 guMtxF2L
.section .text.guMtxF2L, "ax", @progbits
.globl guMtxF2L
guMtxF2L:
    lui $at, 0x4780                      # 65536f
    mtc1 $at, $f0
    move $v0, $a1
    addiu $v1, $a1, 0x20
    move $a2, $zero
    move $a3, $a0
    li $t4, 0x4
    li $t3, 0x2
    lui $t2, 0xFFFF                      # 0xFFFF0000
1:
    move $a0, $zero
    move $t0, $a3
    lwc1 $f14, 0x4($t0)
    addiu $a0, $a0, 0x1
    lwc1 $f18, 0x0($t0)
    mul.s $f16, $f14, $f0
    beq $a0, $t3, 3f
     nop
2:
    mul.s $f14, $f18, $f0
    addiu $a0, $a0, 0x1
    addiu $v0, $v0, 0x4
    addiu $v1, $v1, 0x4
    addiu $t0, $t0, 0x8
    trunc.w.s $f12, $f16
    trunc.w.s $f14, $f14
    mfc1 $t1, $f12
    mfc1 $a1, $f14
    sra $t9, $t1, 16
    andi $t5, $t9, 0xFFFF
    and $t8, $a1, $t2
    or $t6, $t8, $t5
    sll $t7, $a1, 16
    and $t9, $t7, $t2
    sw $t6, -0x4($v0)
    andi $t8, $t1, 0xFFFF
    or $t5, $t9, $t8
    sw $t5, -0x4($v1)
    lwc1 $f14, 0x4($t0)
    lwc1 $f18, 0x0($t0)
    mul.s $f16, $f14, $f0
    bne $a0, $t3, 2b
     nop
3:
    mul.s $f14, $f18, $f0
    addiu $t0, $t0, 0x8
    addiu $v0, $v0, 0x4
    addiu $v1, $v1, 0x4
    trunc.w.s $f12, $f16
    trunc.w.s $f14, $f14
    mfc1 $t1, $f12
    mfc1 $a1, $f14
    sra $t9, $t1, 16
    andi $t5, $t9, 0xFFFF
    and $t8, $a1, $t2
    or $t6, $t8, $t5
    sll $t7, $a1, 16
    and $t9, $t7, $t2
    andi $t8, $t1, 0xFFFF
    sw $t6, -0x4($v0)
    or $t5, $t9, $t8
    sw $t5, -0x4($v1)
    addiu $a2, $a2, 0x1
    bne $a2, $t4, 1b
     addiu $a3, $a3, 0x10
    jr $ra
     nop

# @library 800AA110 guMtxIdentF
.section .text.guMtxIdentF, "ax", @progbits
.globl guMtxIdentF
guMtxIdentF:
    lui $at, 0x3F80                      # 1f
    move $v1, $a0
    mtc1 $at, $f0
    mtc1 $zero, $f2
    li $a0, 0x1
    move $v0, $zero
    li $a3, 0x4
    li $a2, 0x3
    li $a1, 0x2
1:
    bnel $v0, $zero, 2f
     swc1 $f2, 0x0($v1)
    b 2f
     swc1 $f0, 0x0($v1)
    swc1 $f2, 0x0($v1)
2:
    bnel $v0, $a0, 3f
     swc1 $f2, 0x4($v1)
    b 3f
     swc1 $f0, 0x4($v1)
    swc1 $f2, 0x4($v1)
3:
    bnel $v0, $a1, 4f
     swc1 $f2, 0x8($v1)
    b 4f
     swc1 $f0, 0x8($v1)
    swc1 $f2, 0x8($v1)
4:
    bnel $v0, $a2, 5f
     swc1 $f2, 0xC($v1)
    b 5f
     swc1 $f0, 0xC($v1)
    swc1 $f2, 0xC($v1)
5:
    addiu $v0, $v0, 0x1
    bne $v0, $a3, 1b
     addiu $v1, $v1, 0x10
    jr $ra
     nop

# @library 800AA198 guMtxIdent
.section .text.guMtxIdent, "ax", @progbits
.globl guMtxIdent
guMtxIdent:
    addiu $sp, $sp, -0x58
    sw $ra, 0x14($sp)
    sw $a0, 0x58($sp)
    jal guMtxIdentF
     addiu $a0, $sp, 0x18
    addiu $a0, $sp, 0x18
    jal guMtxF2L
     lw $a1, 0x58($sp)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x58
    jr $ra
     nop

# @library 800AA1C8 guMtxL2F
.section .text.guMtxL2F, "ax", @progbits
.globl guMtxL2F
guMtxL2F:
    lui $at, 0x4780                      # 65536f
    mtc1 $at, $f0
    addiu $sp, $sp, -0x10
    move $v0, $a1
    addiu $v1, $a1, 0x20
    move $a2, $zero
    move $t0, $a0
    li $t4, 0x4
    li $t3, 0x2
    lui $t2, 0xFFFF                      # 0xFFFF0000
1:
    move $a0, $zero
    move $t1, $t0
2:
    lw $t6, 0x0($v1)
    lw $t9, 0x0($v0)
    addiu $a0, $a0, 0x1
    srl $t7, $t6, 16
    andi $t8, $t7, 0xFFFF
    and $t5, $t9, $t2
    or $t6, $t8, $t5
    sw $t6, 0x4($sp)
    lw $t7, 0x0($v1)
    lw $t8, 0x0($v0)
    lw $a1, 0x4($sp)
    andi $t9, $t7, 0xFFFF
    sll $t5, $t8, 16
    mtc1 $a1, $f18
    and $t6, $t5, $t2
    or $a3, $t9, $t6
    cvt.s.w $f18, $f18
    mtc1 $a3, $f16
    sw $a3, 0x0($sp)
    addiu $v0, $v0, 0x4
    addiu $v1, $v1, 0x4
    cvt.s.w $f16, $f16
    addiu $t1, $t1, 0x8
    div.s $f18, $f18, $f0
    div.s $f16, $f16, $f0
    swc1 $f18, -0x8($t1)
    bne $a0, $t3, 2b
     swc1 $f16, -0x4($t1)
    addiu $a2, $a2, 0x1
    bne $a2, $t4, 1b
     addiu $t0, $t0, 0x10
    jr $ra
     addiu $sp, $sp, 0x10

# @library 800AA280 cosf
.section .text.cosf, "ax", @progbits
.globl cosf
cosf:
    swc1 $f12, 0x0($sp)
    lw $v0, 0x0($sp)
    lwc1 $f6, 0x0($sp)
    lwc1 $f10, 0x0($sp)
    sra $t6, $v0, 22
    andi $t7, $t6, 0x1FF
    slti $at, $t7, 0x136
    beql $at, $zero, 5f
     c.eq.s $f10, $f10
    mtc1 $zero, $f4
    lui $at, 0x3FE0                      # 1.75f
    mtc1 $at, $f19
    c.lt.s $f4, $f6
    lwc1 $f0, 0x0($sp)
    lui $at, %hi(D_800E1D58)
    bc1fl 1f
     neg.s $f0, $f0
    b 1f
     mov.s $f0, $f6
    neg.s $f0, $f0
1:
    ldc1 $f8, %lo(D_800E1D58)($at)
    cvt.d.s $f12, $f0
    mtc1 $zero, $f18
    mul.d $f10, $f12, $f8
    mtc1 $zero, $f5
    mtc1 $zero, $f4
    add.d $f14, $f10, $f18
    c.le.d $f4, $f14
    nop
    bc1fl 2f
     sub.d $f10, $f14, $f18
    add.d $f6, $f14, $f18
    trunc.w.d $f8, $f6
    mfc1 $v0, $f8
    b 3f
     mtc1 $v0, $f6
    sub.d $f10, $f14, $f18
2:
    trunc.w.d $f4, $f10
    mfc1 $v0, $f4
    nop
    mtc1 $v0, $f6
3:
    lui $at, %hi(D_800E1D60)
    ldc1 $f10, %lo(D_800E1D60)($at)
    cvt.d.w $f8, $f6
    lui $at, %hi(D_800E1D68)
    ldc1 $f6, %lo(D_800E1D68)($at)
    lui $v1, %hi(D_800E1D30)
    addiu $v1, $v1, %lo(D_800E1D30)
    sub.d $f0, $f8, $f18
    andi $t0, $v0, 0x1
    mul.d $f4, $f0, $f10
    ldc1 $f10, 0x20($v1)
    mul.d $f8, $f0, $f6
    ldc1 $f6, 0x18($v1)
    sub.d $f2, $f12, $f4
    sub.d $f2, $f2, $f8
    mul.d $f14, $f2, $f2
    nop
    mul.d $f4, $f10, $f14
    add.d $f8, $f4, $f6
    ldc1 $f4, 0x10($v1)
    mul.d $f10, $f8, $f14
    add.d $f6, $f10, $f4
    ldc1 $f10, 0x8($v1)
    mul.d $f8, $f6, $f14
    bne $t0, $zero, 4f
     add.d $f16, $f10, $f8
    mul.d $f4, $f2, $f14
    nop
    mul.d $f6, $f4, $f16
    add.d $f10, $f6, $f2
    jr $ra
     cvt.s.d $f0, $f10
4:
    mul.d $f8, $f2, $f14
    nop
    mul.d $f4, $f8, $f16
    add.d $f6, $f4, $f2
    cvt.s.d $f0, $f6
    jr $ra
     neg.s $f0, $f0
    c.eq.s $f10, $f10
5:
    lui $at, %hi(D_800E1D70)
    bc1t 6f
     nop
    lui $at, %hi(D_800E1DA0)
    jr $ra
     lwc1 $f0, %lo(D_800E1DA0)($at)
6:
    lwc1 $f0, %lo(D_800E1D70)($at)
    jr $ra
     nop
