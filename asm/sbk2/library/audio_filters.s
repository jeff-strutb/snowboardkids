# The audio library: the filters a voice goes through.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 80076900 init_lpfilter
.section .text.init_lpfilter, "ax", @progbits
.globl init_lpfilter
init_lpfilter:
    li $a1, 0x7
    lh $v1, 0x0($a0)
    addiu $a2, $a0, 0xE
    li $v0, 0x1
    sw $v0, 0x2C($a0)
    li $v0, 0x4000
    sra $v1, $v1, 1
    addu $a3, $v1, $zero
    subu $v0, $v0, $v1
    sh $v0, 0x2($a0)
1:
    sh $zero, 0x8($a2)
    addiu $a1, $a1, -0x1
    bgez $a1, 1b
     addiu $a2, $a2, -0x2
    sll $v0, $a3, 16
    lui $at, %hi(D_8009ECE0)
    ldc1 $f2, %lo(D_8009ECE0)($at)       # 16384.0
    sra $v0, $v0, 16
    mtc1 $v0, $f0
    nop
    cvt.d.w $f0, $f0
    div.d $f4, $f0, $f2
    li $a1, 0x9
    addiu $a2, $a0, 0x12
    sh $a3, 0x18($a0)
    mov.d $f8, $f2
    mov.d $f6, $f4
2:
    nop
    mul.d $f4, $f4, $f6
    nop
    mul.d $f0, $f4, $f8
    addiu $a1, $a1, 0x1
    trunc.w.d $f2, $f0
    mfc1 $v0, $f2
    nop
    sh $v0, 0x8($a2)
    slti $v0, $a1, 0x10
    bne $v0, $zero, 2b
     addiu $a2, $a2, 0x2
    jr $ra
     nop

# @library 800769A4 alFxNew
# @table 8009ECE8 alFxNew_table
.section .text.alFxNew, "ax", @progbits
.globl alFxNew
alFxNew:
    addiu $sp, $sp, -0x48
    sw $s3, 0x24($sp)
    addu $s3, $a0, $zero
    sw $s6, 0x30($sp)
    addu $s6, $a1, $zero
    sw $s5, 0x2C($sp)
    addu $s5, $a2, $zero
    addu $a1, $zero, $zero
    lui $a2, %hi(alFxParam)
    addiu $a2, $a2, %lo(alFxParam)
    sw $ra, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s4, 0x28($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sdc1 $f20, 0x40($sp)
    jal alFilterNew
     li $a3, 0x5
    lui $v0, %hi(alFxPull)
    addiu $v0, $v0, %lo(alFxPull)
    sw $v0, 0x4($s3)
    lui $v0, %hi(alFxParamHdl)
    addiu $v0, $v0, %lo(alFxParamHdl)
    sw $v0, 0x28($s3)
    lbu $v0, 0x1C($s6)
    addiu $v1, $v0, -0x1
    sltiu $v0, $v1, 0x6
    beq $v0, $zero, 7f
     sll $v0, $v1, 2
    lui $at, %hi(alFxNew_table)
    addu $at, $at, $v0
    lw $v0, %lo(alFxNew_table)($at)
    jr $v0
     nop
1:
    lui $s2, %hi(D_8009BB30)
    j 8f
     addiu $s2, $s2, %lo(D_8009BB30)
2:
    lui $s2, %hi(D_8009BB98)
    j 8f
     addiu $s2, $s2, %lo(D_8009BB98)
3:
    lui $s2, %hi(D_8009BC20)
    j 8f
     addiu $s2, $s2, %lo(D_8009BC20)
4:
    lui $s2, %hi(D_8009BC48)
    j 8f
     addiu $s2, $s2, %lo(D_8009BC48)
5:
    lui $s2, %hi(D_8009BC70)
    j 8f
     addiu $s2, $s2, %lo(D_8009BC70)
6:
    j 8f
     lw $s2, 0x20($s6)
7:
    lui $s2, %hi(D_8009BC98)
    addiu $s2, $s2, %lo(D_8009BC98)
8:
    lw $v0, 0x0($s2)
    addu $a0, $zero, $zero
    sb $v0, 0x24($s3)
    lbu $a3, 0x24($s3)
    lw $v0, 0x4($s2)
    addu $a1, $zero, $zero
    addu $a2, $s5, $zero
    sw $v0, 0x1C($s3)
    li $v0, 0x28
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    addu $a0, $zero, $zero
    sw $v0, 0x20($s3)
    li $v0, 0x2
    sw $v0, 0x10($sp)
    lw $a3, 0x1C($s3)
    addu $a1, $zero, $zero
    jal alHeapDBAlloc
     addu $a2, $s5, $zero
    lw $v1, 0x1C($s3)
    li $s1, 0x2
    addu $a0, $zero, $zero
    sw $v0, 0x14($s3)
    beq $v1, $zero, 10f
     sw $v0, 0x18($s3)
9:
    lw $v1, 0x14($s3)
    andi $v0, $a0, 0xFFFF
    sll $v0, $v0, 1
    addu $v0, $v0, $v1
    sh $zero, 0x0($v0)
    lw $v1, 0x1C($s3)
    addiu $a0, $a0, 0x1
    andi $v0, $a0, 0xFFFF
    sltu $v0, $v0, $v1
    bne $v0, $zero, 9b
     nop
10:
    lbu $v0, 0x24($s3)
    beq $v0, $zero, 19f
     addu $s4, $zero, $zero
    li $s7, 0x1
    lui $at, %hi(D_8009ED00)
    ldc1 $f20, %lo(D_8009ED00)($at)      # 16384.0
    andi $v0, $s4, 0xFFFF
11:
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    lw $a1, 0x20($s3)
    addu $a0, $s1, $zero
    andi $v0, $a0, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s2
    lw $v0, 0x0($v0)
    sll $v1, $v1, 3
    addu $s0, $a1, $v1
    addiu $a1, $a0, 0x1
    sw $v0, 0x0($s0)
    andi $v0, $a1, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s2
    lw $v1, 0x0($v0)
    addiu $v0, $a1, 0x1
    andi $v0, $v0, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s2
    sw $v1, 0x4($s0)
    lw $v1, 0x0($v0)
    addiu $v0, $a1, 0x2
    andi $v0, $v0, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s2
    sh $v1, 0xA($s0)
    lw $v1, 0x0($v0)
    addiu $v0, $a1, 0x3
    andi $v0, $v0, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s2
    sh $v1, 0x8($s0)
    lw $v0, 0x0($v0)
    addiu $s1, $a1, 0x4
    sh $v0, 0xC($s0)
    andi $v0, $s1, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s2
    lw $v0, 0x0($v0)
    beq $v0, $zero, 13f
     addu $v0, $s1, $zero
    andi $v0, $v0, 0xFFFF
    sll $v0, $v0, 2
    lui $at, 0x447A                      # 1000f
    mtc1 $at, $f2
    addu $v0, $v0, $s2
    lwc1 $f0, 0x0($v0)
    cvt.s.w $f0, $f0
    div.s $f0, $f0, $f2
    cvt.d.s $f0, $f0
    add.d $f0, $f0, $f0
    lwc1 $f2, 0x18($s6)
    cvt.d.w $f2, $f2
    div.d $f0, $f0, $f2
    lw $a0, 0x4($s0)
    lw $v1, 0x0($s0)
    addiu $v0, $a1, 0x5
    addiu $s1, $a1, 0x6
    andi $v0, $v0, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s2
    subu $a0, $a0, $v1
    lui $at, %hi(D_8009ED08)
    ldc1 $f2, %lo(D_8009ED08)($at)       # 173123.404906676
    mtc1 $a0, $f4
    nop
    cvt.d.w $f4, $f4
    cvt.s.d $f0, $f0
    swc1 $f0, 0x10($s0)
    lwc1 $f0, 0x0($v0)
    cvt.s.w $f0, $f0
    cvt.d.s $f0, $f0
    bgez $a0, 12f
     div.d $f2, $f0, $f2
    lui $at, %hi(D_8009ED10)
    ldc1 $f0, %lo(D_8009ED10)($at)       # 4294967296.0
    add.d $f4, $f4, $f0
12:
    addu $a0, $zero, $zero
    mul.d $f0, $f2, $f4
    addu $a1, $zero, $zero
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f2
    addu $a2, $s5, $zero
    li $a3, 0x1
    li $v0, 0x34
    sw $zero, 0x18($s0)
    swc1 $f2, 0x14($s0)
    cvt.s.d $f0, $f0
    swc1 $f0, 0x1C($s0)
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s5, $zero
    li $a3, 0x1
    sw $v0, 0x24($s0)
    li $v0, 0x20
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    lw $v1, 0x24($s0)
    sw $v0, 0x14($v1)
    lw $v0, 0x24($s0)
    sw $zero, 0x20($v0)
    lw $v0, 0x24($s0)
    j 14f
     sw $s7, 0x24($v0)
13:
    sw $zero, 0x24($s0)
    addiu $s1, $a1, 0x6
14:
    andi $v0, $s1, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s2
    lw $v0, 0x0($v0)
    beq $v0, $zero, 17f
     addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s5, $zero
    li $a3, 0x1
    li $v0, 0x30
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s5, $zero
    li $a3, 0x1
    sw $v0, 0x20($s0)
    li $v0, 0x8
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    lw $v1, 0x20($s0)
    sw $v0, 0x28($v1)
    lw $v1, 0x20($s0)
    addu $v0, $s1, $zero
    andi $v0, $v0, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s2
    lw $v0, 0x0($v0)
    sh $v0, 0x0($v1)
    lw $a1, 0x20($s0)
    li $a0, 0x7
    addiu $s1, $s1, 0x1
    lh $v1, 0x0($a1)
    li $v0, 0x4000
    addiu $a2, $a1, 0xE
    sw $s7, 0x2C($a1)
    sra $v1, $v1, 1
    addu $a3, $v1, $zero
    subu $v0, $v0, $v1
    sh $v0, 0x2($a1)
15:
    sh $zero, 0x8($a2)
    addiu $a0, $a0, -0x1
    bgez $a0, 15b
     addiu $a2, $a2, -0x2
    sll $v0, $a3, 16
    sra $v0, $v0, 16
    mtc1 $v0, $f0
    nop
    cvt.d.w $f0, $f0
    div.d $f4, $f0, $f20
    sh $a3, 0x18($a1)
    li $a0, 0x9
    addiu $a1, $a1, 0x12
    mov.d $f6, $f4
16:
    nop
    mul.d $f4, $f4, $f6
    nop
    mul.d $f0, $f4, $f20
    addiu $a0, $a0, 0x1
    trunc.w.d $f2, $f0
    mfc1 $v0, $f2
    nop
    sh $v0, 0x8($a1)
    slti $v0, $a0, 0x10
    bne $v0, $zero, 16b
     addiu $a1, $a1, 0x2
    j 18f
     nop
17:
    sw $zero, 0x20($s0)
    addiu $s1, $s1, 0x1
18:
    lbu $v1, 0x24($s3)
    addiu $s4, $s4, 0x1
    andi $v0, $s4, 0xFFFF
    sltu $v0, $v0, $v1
    bne $v0, $zero, 11b
     andi $v0, $s4, 0xFFFF
19:
    lw $ra, 0x38($sp)
    lw $s7, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    ldc1 $f20, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48
.section .rodata.alFxNew_table, "a", @progbits
alFxNew_table:
    .word 1b
    .word 2b
    .word 4b
    .word 5b
    .word 3b
    .word 6b

# @library 80076E3C alEnvmixerNew
.section .text.alEnvmixerNew, "ax", @progbits
.globl alEnvmixerNew
alEnvmixerNew:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x1C($sp)
    addu $s1, $a1, $zero
    lui $a1, %hi(alEnvmixerPull)
    addiu $a1, $a1, %lo(alEnvmixerPull)
    lui $a2, %hi(alEnvmixerParam)
    addiu $a2, $a2, %lo(alEnvmixerParam)
    sw $ra, 0x20($sp)
    jal alFilterNew
     li $a3, 0x4
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s1, $zero
    li $a3, 0x1
    li $v0, 0x50
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    sw $v0, 0x14($s0)
    li $v0, 0x1
    sw $v0, 0x38($s0)
    li $v0, 0x1
    sw $zero, 0x48($s0)
    sh $v0, 0x1A($s0)
    sh $v0, 0x28($s0)
    sh $v0, 0x2E($s0)
    sh $v0, 0x1C($s0)
    sh $v0, 0x1E($s0)
    sh $zero, 0x20($s0)
    sh $zero, 0x22($s0)
    sh $v0, 0x26($s0)
    sh $zero, 0x24($s0)
    sh $v0, 0x26($s0)
    sh $zero, 0x24($s0)
    sw $zero, 0x30($s0)
    sw $zero, 0x34($s0)
    sh $zero, 0x18($s0)
    sw $zero, 0x3C($s0)
    sw $zero, 0x40($s0)
    sw $zero, 0x44($s0)
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 80076EF4 alLoadNew
.section .text.alLoadNew, "ax", @progbits
.globl alLoadNew
alLoadNew:
    addiu $sp, $sp, -0x30
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $s3, 0x24($sp)
    addu $s3, $a1, $zero
    sw $s2, 0x20($sp)
    addu $s2, $a2, $zero
    lui $a1, %hi(alAdpcmPull)
    addiu $a1, $a1, %lo(alAdpcmPull)
    lui $a2, %hi(alLoadParam)
    addiu $a2, $a2, %lo(alLoadParam)
    addu $a3, $zero, $zero
    sw $ra, 0x28($sp)
    jal alFilterNew
     sw $s1, 0x1C($sp)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s2, $zero
    li $a3, 0x1
    li $s1, 0x20
    jal alHeapDBAlloc
     sw $s1, 0x10($sp)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s2, $zero
    li $a3, 0x1
    sw $v0, 0x14($s0)
    jal alHeapDBAlloc
     sw $s1, 0x10($sp)
    addiu $a0, $s0, 0x34
    jalr $s3
     sw $v0, 0x18($s0)
    sw $v0, 0x30($s0)
    li $v0, 0x1
    sw $zero, 0x3C($s0)
    sw $v0, 0x40($s0)
    sw $zero, 0x44($s0)
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @library 80076FA4 alResampleNew
.section .text.alResampleNew, "ax", @progbits
.globl alResampleNew
alResampleNew:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x1C($sp)
    addu $s1, $a1, $zero
    lui $a1, %hi(alResamplePull)
    addiu $a1, $a1, %lo(alResamplePull)
    lui $a2, %hi(alResampleParam)
    addiu $a2, $a2, %lo(alResampleParam)
    sw $ra, 0x20($sp)
    jal alFilterNew
     li $a3, 0x1
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s1, $zero
    li $a3, 0x1
    li $v0, 0x20
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f0
    sw $v0, 0x14($s0)
    li $v0, 0x1
    sw $zero, 0x20($s0)
    sw $v0, 0x24($s0)
    sw $zero, 0x30($s0)
    sw $zero, 0x1C($s0)
    sw $zero, 0x28($s0)
    sw $zero, 0x2C($s0)
    swc1 $f0, 0x18($s0)
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 80077030 alAuxBusNew
.section .text.alAuxBusNew, "ax", @progbits
.globl alAuxBusNew
alAuxBusNew:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    lui $a1, %hi(alAuxBusPull)
    addiu $a1, $a1, %lo(alAuxBusPull)
    lui $a2, %hi(alAuxBusParam)
    addiu $a2, $a2, %lo(alAuxBusParam)
    sw $ra, 0x1C($sp)
    jal alFilterNew
     li $a3, 0x6
    sw $zero, 0x14($s0)
    sw $s1, 0x18($s0)
    sw $s2, 0x1C($s0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007708C alMainBusNew
.section .text.alMainBusNew, "ax", @progbits
.globl alMainBusNew
alMainBusNew:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    lui $a1, %hi(alMainBusPull)
    addiu $a1, $a1, %lo(alMainBusPull)
    lui $a2, %hi(alMainBusParam)
    addiu $a2, $a2, %lo(alMainBusParam)
    sw $ra, 0x1C($sp)
    jal alFilterNew
     li $a3, 0x7
    sw $zero, 0x14($s0)
    sw $s1, 0x18($s0)
    sw $s2, 0x1C($s0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 800770E8 alSaveNew
.section .text.alSaveNew, "ax", @progbits
.globl alSaveNew
alSaveNew:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a1, %hi(alSavePull)
    addiu $a1, $a1, %lo(alSavePull)
    lui $a2, %hi(alSaveParam)
    addiu $a2, $a2, %lo(alSaveParam)
    sw $ra, 0x14($sp)
    jal alFilterNew
     li $a3, 0x3
    li $v0, 0x1
    sw $zero, 0x14($s0)
    sw $v0, 0x18($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 80077130 alAdpcmPull
.section .text.alAdpcmPull, "ax", @progbits
.globl alAdpcmPull
alAdpcmPull:
    addiu $sp, $sp, -0x58
    lw $t0, 0x68($sp)
    sw $s5, 0x44($sp)
    addu $s5, $a1, $zero
    sw $s4, 0x40($sp)
    addu $s4, $a2, $zero
    sw $fp, 0x50($sp)
    addu $fp, $zero, $zero
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x54($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    beq $s4, $zero, 19f
     addu $a1, $t0, $zero
    lw $v0, 0x2C($s0)
    lui $v1, 0xFF                        # 0x00FFFFFF
    ori $v1, $v1, 0xFFFF
    and $v0, $v0, $v1
    lui $v1, 0xB00                       # 0x0B000000
    or $v0, $v0, $v1
    sw $v0, 0x0($a1)
    lw $v0, 0x28($s0)
    addiu $t0, $t0, 0x8
    addu $a0, $zero, $zero
    lw $v0, 0x10($v0)
    lui $v1, 0x1FFF                      # 0x1FFFFFFF
    ori $v1, $v1, 0xFFFF
    addiu $v0, $v0, 0x8
    and $v0, $v0, $v1
    sw $v0, 0x4($a1)
    lw $a1, 0x38($s0)
    lw $v1, 0x20($s0)
    addu $v0, $s4, $a1
    sltu $v0, $v1, $v0
    beq $v0, $zero, 1f
     addu $s7, $zero, $zero
    lw $v0, 0x24($s0)
    sltu $a0, $zero, $v0
1:
    beq $a0, $zero, 2f
     addu $s1, $s4, $zero
    subu $s1, $v1, $a1
2:
    lw $v1, 0x3C($s0)
    beq $v1, $zero, 3f
     li $v0, 0x10
    j 4f
     subu $s6, $v0, $v1
3:
    addu $s6, $zero, $zero
4:
    subu $a2, $s1, $s6
    nor $v0, $zero, $a2
    sra $v0, $v0, 31
    and $a2, $a2, $v0
    addiu $v0, $a2, 0xF
    sra $s2, $v0, 4
    sll $t1, $s2, 3
    beq $a0, $zero, 11f
     addu $a3, $t1, $s2
    lh $v0, 0x0($s5)
    sw $zero, 0x14($sp)
    sw $v0, 0x10($sp)
    lw $v0, 0x40($s0)
    addu $a0, $t0, $zero
    addu $a1, $s0, $zero
    jal _decodeChunk
     sw $v0, 0x18($sp)
    lw $v1, 0x3C($s0)
    beq $v1, $zero, 5f
     addu $t0, $v0, $zero
    lhu $v0, 0x0($s5)
    sll $v1, $v1, 1
    j 6f
     addu $v0, $v0, $v1
5:
    lhu $v0, 0x0($s5)
    addiu $v0, $v0, 0x20
6:
    sh $v0, 0x0($s5)
    lw $v0, 0x1C($s0)
    lw $a1, 0x1C($s0)
    lw $v1, 0x1C($s0)
    andi $v0, $v0, 0xF
    sw $v0, 0x3C($s0)
    lw $v0, 0x28($s0)
    srl $v1, $v1, 4
    addiu $v1, $v1, 0x1
    lw $a0, 0x0($v0)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sw $a1, 0x38($s0)
    addu $a0, $a0, $v0
    sw $a0, 0x44($s0)
    lh $s3, 0x0($s5)
    slt $v0, $s1, $s4
    beq $v0, $zero, 10f
     sll $v0, $s7, 16
    sra $s6, $v0, 16
7:
    addiu $v1, $s2, 0x1
    sll $v1, $v1, 5
    addu $v1, $s3, $v1
    sll $v0, $s1, 1
    addu $s3, $s3, $v0
    lw $a0, 0x24($s0)
    li $v0, -0x20
    and $s5, $v1, $v0
    nor $v0, $zero, $a0
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 8f
     subu $s4, $s4, $s1
    addiu $v0, $a0, -0x1
    sw $v0, 0x24($s0)
8:
    lw $v1, 0x20($s0)
    lw $v0, 0x1C($s0)
    subu $v1, $v1, $v0
    sltu $v0, $s4, $v1
    bne $v0, $zero, 9f
     addu $s1, $s4, $zero
    addu $s1, $v1, $zero
9:
    addu $a0, $t0, $zero
    addu $a1, $s0, $zero
    lw $v1, 0x3C($s0)
    sll $v0, $s5, 16
    sra $v0, $v0, 16
    sw $v0, 0x10($sp)
    sw $s6, 0x14($sp)
    addiu $v1, $v1, -0x10
    addu $a2, $s1, $v1
    nor $v0, $zero, $a2
    sra $v0, $v0, 31
    and $a2, $a2, $v0
    addiu $v0, $a2, 0xF
    sra $s2, $v0, 4
    lw $v0, 0x40($s0)
    sll $a3, $s2, 3
    addu $a3, $a3, $s2
    ori $v0, $v0, 0x2
    jal _decodeChunk
     sw $v0, 0x18($sp)
    addu $t0, $v0, $zero
    addu $a1, $t0, $zero
    addiu $t0, $t0, 0x8
    lui $a2, 0xFF                        # 0x00FFFFFF
    ori $a2, $a2, 0xFFFF
    lw $v1, 0x3C($s0)
    sll $a0, $s3, 16
    sll $v0, $s1, 1
    andi $v0, $v0, 0xFFFF
    or $a0, $a0, $v0
    lui $v0, 0xA00                       # 0x0A000000
    sw $a0, 0x4($a1)
    sll $v1, $v1, 1
    addu $v1, $s5, $v1
    and $v1, $v1, $a2
    or $v1, $v1, $v0
    slt $v0, $s1, $s4
    bne $v0, $zero, 7b
     sw $v1, 0x0($a1)
10:
    lw $a0, 0x38($s0)
    lw $v1, 0x3C($s0)
    addu $v0, $t0, $zero
    addu $a0, $a0, $s4
    sw $a0, 0x38($s0)
    lw $a0, 0x44($s0)
    addu $v1, $s4, $v1
    andi $v1, $v1, 0xF
    sw $v1, 0x3C($s0)
    sll $v1, $s2, 3
    addu $v1, $v1, $s2
    addu $a0, $a0, $v1
    j 20f
     sw $a0, 0x44($s0)
11:
    lw $a0, 0x28($s0)
    lui $a1, 0x38E3                      # 0x38E38E39
    lw $v1, 0x44($s0)
    lw $v0, 0x0($a0)
    lw $a0, 0x4($a0)
    ori $a1, $a1, 0x8E39
    addu $v1, $v1, $a3
    addu $v0, $v0, $a0
    subu $a0, $v1, $v0
    nor $v0, $zero, $a0
    sra $v0, $v0, 31
    and $a0, $a0, $v0
    mult $a0, $a1
    sll $s1, $s2, 4
    sra $v1, $a0, 31
    mfhi $t2
    sra $v0, $t2, 1
    subu $v0, $v0, $v1
    sll $s3, $v0, 4
    addu $v1, $s1, $s6
    slt $v0, $v1, $s3
    bnel $v0, $zero, 12f
     addu $s3, $v1, $zero
12:
    andi $v0, $s3, 0xF
    subu $v0, $s3, $v0
    slt $v0, $v0, $s4
    beq $v0, $zero, 15f
     subu $a3, $a3, $a0
    lh $v0, 0x0($s5)
    addu $a0, $t0, $zero
    sw $zero, 0x14($sp)
    sw $v0, 0x10($sp)
    lw $v0, 0x40($s0)
    addu $a1, $s0, $zero
    subu $a2, $s1, $s3
    jal _decodeChunk
     sw $v0, 0x18($sp)
    lw $v1, 0x3C($s0)
    li $fp, 0x1
    beq $v1, $zero, 13f
     addu $t0, $v0, $zero
    lhu $v0, 0x0($s5)
    sll $v1, $v1, 1
    j 14f
     addu $v0, $v0, $v1
13:
    lhu $v0, 0x0($s5)
    addiu $v0, $v0, 0x20
14:
    sh $v0, 0x0($s5)
    lw $v1, 0x38($s0)
    lw $v0, 0x3C($s0)
    addu $v1, $v1, $s4
    sw $v1, 0x38($s0)
    lw $v1, 0x44($s0)
    addu $v0, $s4, $v0
    andi $v0, $v0, 0xF
    sw $v0, 0x3C($s0)
    sll $v0, $s2, 3
    addu $v0, $v0, $s2
    addu $v1, $v1, $v0
    j 16f
     sw $v1, 0x44($s0)
15:
    lw $v0, 0x44($s0)
    addu $v1, $t1, $s2
    sw $zero, 0x3C($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x44($s0)
16:
    beq $s3, $zero, 20f
     addu $v0, $t0, $zero
    beq $fp, $zero, 17f
     sw $zero, 0x3C($s0)
    addu $v0, $s6, $s1
    subu $v0, $v0, $s3
    j 18f
     sll $a2, $v0, 1
17:
    addu $a2, $zero, $zero
18:
    addu $a1, $t0, $zero
    addiu $t0, $t0, 0x8
    lui $a0, 0xFF                        # 0x00FFFFFF
    lh $v0, 0x0($s5)
    ori $a0, $a0, 0xFFFF
    sll $v1, $s3, 1
    sw $v1, 0x4($a1)
    lui $v1, 0x200                       # 0x02000000
    addu $v0, $a2, $v0
    and $v0, $v0, $a0
    or $v0, $v0, $v1
    sw $v0, 0x0($a1)
19:
    addu $v0, $t0, $zero
20:
    lw $ra, 0x54($sp)
    lw $fp, 0x50($sp)
    lw $s7, 0x4C($sp)
    lw $s6, 0x48($sp)
    lw $s5, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @library 80077574 alRaw16Pull
.section .text.alRaw16Pull, "ax", @progbits
.globl alRaw16Pull
alRaw16Pull:
    addiu $sp, $sp, -0x30
    sw $s3, 0x1C($sp)
    lw $s3, 0x40($sp)
    sw $s5, 0x24($sp)
    addu $s5, $a1, $zero
    sw $s6, 0x28($sp)
    addu $s6, $a2, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s4, 0x20($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    beq $s6, $zero, 15f
     addu $s1, $s3, $zero
    lw $a0, 0x38($s2)
    lw $v1, 0x20($s2)
    addu $v0, $s6, $a0
    sltu $v0, $v1, $v0
    beq $v0, $zero, 10f
     nop
    lw $v0, 0x24($s2)
    beq $v0, $zero, 10f
     subu $s4, $v1, $a0
    blez $s4, 1f
     sll $s0, $s4, 1
    lw $a0, 0x44($s2)
    lw $a2, 0x34($s2)
    lw $v0, 0x30($s2)
    addu $a1, $s0, $zero
    jalr $v0
     addiu $s3, $s3, 0x8
    addu $a3, $v0, $zero
    andi $a2, $a3, 0x7
    addu $s0, $s0, $a2
    addu $a0, $s3, $zero
    addiu $s3, $s3, 0x8
    lhu $v1, 0x0($s5)
    andi $v0, $s0, 0x7
    addiu $v0, $v0, -0x8
    subu $v0, $s0, $v0
    andi $v0, $v0, 0xFFFF
    sw $v0, 0x4($s1)
    lui $v0, 0x800                       # 0x08000000
    or $v1, $v1, $v0
    lui $v0, 0x400                       # 0x04000000
    sw $v1, 0x0($s1)
    sw $v0, 0x0($a0)
    subu $v0, $a3, $a2
    j 2f
     sw $v0, 0x4($a0)
1:
    addu $a2, $zero, $zero
2:
    lhu $v0, 0x0($s5)
    addu $v0, $v0, $a2
    sh $v0, 0x0($s5)
    lw $v1, 0x28($s2)
    lw $a0, 0x1C($s2)
    lw $v0, 0x1C($s2)
    lw $v1, 0x0($v1)
    sll $v0, $v0, 1
    sw $a0, 0x38($s2)
    addu $v1, $v1, $v0
    sw $v1, 0x44($s2)
    lh $s5, 0x0($s5)
    slt $v0, $s4, $s6
    beq $v0, $zero, 9f
     addiu $s1, $s3, -0x4
    sll $v0, $s4, 1
3:
    lw $a0, 0x24($s2)
    addu $s5, $s5, $v0
    nor $v0, $zero, $a0
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $a0
    and $v0, $v0, $v1
    beq $v0, $zero, 4f
     subu $s6, $s6, $s4
    addiu $v0, $a0, -0x1
    sw $v0, 0x24($s2)
4:
    lw $v1, 0x20($s2)
    lw $v0, 0x1C($s2)
    subu $v1, $v1, $v0
    sltu $v0, $s6, $v1
    bne $v0, $zero, 5f
     addu $s4, $s6, $zero
    addu $s4, $v1, $zero
5:
    lw $a0, 0x44($s2)
    lw $a2, 0x34($s2)
    lw $v0, 0x30($s2)
    sll $s0, $s4, 1
    jalr $v0
     addu $a1, $s0, $zero
    addu $a3, $v0, $zero
    andi $a2, $a3, 0x7
    andi $v1, $s5, 0x7
    beq $v1, $zero, 6f
     addu $s0, $s0, $a2
    li $v0, 0x8
    j 7f
     subu $a0, $v0, $v1
6:
    addu $a0, $zero, $zero
7:
    addiu $s1, $s1, 0x8
    addu $v0, $s5, $a0
    andi $v0, $v0, 0xFFFF
    lui $v1, 0x800                       # 0x08000000
    or $v0, $v0, $v1
    sw $v0, -0x4($s1)
    andi $v0, $s0, 0x7
    addiu $v0, $v0, -0x8
    subu $v0, $s0, $v0
    andi $v0, $v0, 0xFFFF
    sw $v0, 0x0($s1)
    addiu $s1, $s1, 0x8
    lui $v0, 0x400                       # 0x04000000
    sw $v0, -0x4($s1)
    subu $v0, $a3, $a2
    sw $v0, 0x0($s1)
    sltu $v0, $zero, $a2
    sltu $v1, $zero, $a0
    or $v0, $v0, $v1
    beq $v0, $zero, 8f
     addiu $s3, $s3, 0x10
    addiu $s1, $s1, 0x8
    addiu $s3, $s3, 0x8
    lui $v1, 0xFF                        # 0x00FFFFFF
    ori $v1, $v1, 0xFFFF
    addu $v0, $s5, $a2
    addu $v0, $v0, $a0
    and $v0, $v0, $v1
    lui $v1, 0xA00                       # 0x0A000000
    or $v0, $v0, $v1
    sll $v1, $s5, 16
    sw $v0, -0x4($s1)
    sll $v0, $s4, 1
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    sw $v1, 0x0($s1)
8:
    slt $v0, $s4, $s6
    bne $v0, $zero, 3b
     sll $v0, $s4, 1
9:
    lw $v1, 0x38($s2)
    lw $a0, 0x44($s2)
    addu $v0, $s3, $zero
    addu $v1, $v1, $s6
    sw $v1, 0x38($s2)
    sll $v1, $s6, 1
    addu $a0, $a0, $v1
    j 16f
     sw $a0, 0x44($s2)
10:
    lw $v1, 0x28($s2)
    lw $a0, 0x44($s2)
    lw $v0, 0x0($v1)
    lw $v1, 0x4($v1)
    sll $s0, $s6, 1
    addu $a1, $a0, $s0
    addu $v0, $v0, $v1
    subu $s1, $a1, $v0
    nor $v0, $zero, $s1
    sra $v0, $v0, 31
    and $s1, $s1, $v0
    slt $v0, $s0, $s1
    bnel $v0, $zero, 11f
     addu $s1, $s0, $zero
11:
    slt $v0, $s1, $s0
    beql $v0, $zero, 14f
     sw $a1, 0x44($s2)
    blez $s6, 12f
     subu $s0, $s0, $s1
    lw $a2, 0x34($s2)
    lw $v0, 0x30($s2)
    jalr $v0
     addu $a1, $s0, $zero
    addu $a3, $v0, $zero
    andi $a2, $a3, 0x7
    addu $s0, $s0, $a2
    addu $a0, $s3, $zero
    addiu $s3, $s3, 0x8
    addu $a1, $s3, $zero
    addiu $s3, $s3, 0x8
    lhu $v1, 0x0($s5)
    andi $v0, $s0, 0x7
    addiu $v0, $v0, -0x8
    subu $v0, $s0, $v0
    andi $v0, $v0, 0xFFFF
    sw $v0, 0x4($a0)
    lui $v0, 0x800                       # 0x08000000
    or $v1, $v1, $v0
    lui $v0, 0x400                       # 0x04000000
    sw $v1, 0x0($a0)
    sw $v0, 0x0($a1)
    subu $v0, $a3, $a2
    j 13f
     sw $v0, 0x4($a1)
12:
    addu $a2, $zero, $zero
13:
    lhu $v0, 0x0($s5)
    addu $v0, $v0, $a2
    sh $v0, 0x0($s5)
    lw $v0, 0x38($s2)
    lw $v1, 0x44($s2)
    addu $v0, $v0, $s6
    sw $v0, 0x38($s2)
    sll $v0, $s6, 1
    addu $v1, $v1, $v0
    sw $v1, 0x44($s2)
14:
    beq $s1, $zero, 15f
     sll $v0, $s6, 1
    subu $v0, $v0, $s1
    nor $v1, $zero, $v0
    sra $v1, $v1, 31
    addu $a2, $s3, $zero
    addiu $s3, $s3, 0x8
    lh $a0, 0x0($s5)
    lui $a1, 0xFF                        # 0x00FFFFFF
    ori $a1, $a1, 0xFFFF
    and $v0, $v0, $v1
    lui $v1, 0x200                       # 0x02000000
    sw $s1, 0x4($a2)
    addu $v0, $v0, $a0
    and $v0, $v0, $a1
    or $v0, $v0, $v1
    sw $v0, 0x0($a2)
15:
    addu $v0, $s3, $zero
16:
    lw $ra, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @library 80077910 alLoadParam
.section .text.alLoadParam, "ax", @progbits
.globl alLoadParam
alLoadParam:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    li $v0, 0x4
    beq $a1, $v0, 5f
     addu $a3, $a0, $zero
    li $v0, 0x5
    bne $a1, $v0, 8f
     nop
    sw $a2, 0x28($a3)
    lw $v0, 0x0($a2)
    lw $v1, 0x28($a3)
    sw $zero, 0x38($a3)
    sw $v0, 0x44($a3)
    lbu $v1, 0x8($v1)
    beq $v1, $zero, 1f
     li $v0, 0x1
    beq $v1, $v0, 2f
     nop
    j 8f
     nop
1:
    lw $a0, 0x28($a3)
    lui $v0, %hi(alAdpcmPull)
    addiu $v0, $v0, %lo(alAdpcmPull)
    sw $v0, 0x4($a3)
    lw $v0, 0x4($a0)
    lui $v1, 0x38E3                      # 0x38E38E39
    ori $v1, $v1, 0x8E39
    mult $v0, $v1
    sra $v0, $v0, 31
    mfhi $t0
    sra $v1, $t0, 1
    subu $v1, $v1, $v0
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sw $v0, 0x4($a0)
    lw $v0, 0x28($a3)
    lw $v1, 0x10($v0)
    lw $v0, 0x4($v1)
    lw $v1, 0x0($v1)
    sll $v0, $v0, 1
    mult $v1, $v0
    mflo $v1
    lw $v0, 0x28($a3)
    sll $v1, $v1, 3
    sw $v1, 0x2C($a3)
    lw $v0, 0xC($v0)
    beq $v0, $zero, 3f
     li $a2, 0x20
    lw $v0, 0x0($v0)
    lw $v1, 0x28($a3)
    sw $v0, 0x1C($a3)
    lw $v0, 0xC($v1)
    lw $v1, 0x28($a3)
    lw $v0, 0x4($v0)
    sw $v0, 0x20($a3)
    lw $v0, 0xC($v1)
    lw $v1, 0x28($a3)
    lw $v0, 0x8($v0)
    sw $v0, 0x24($a3)
    lw $a0, 0xC($v1)
    lw $a1, 0x18($a3)
    jal alCopy
     addiu $a0, $a0, 0xC
    j 8f
     nop
2:
    lw $v1, 0x28($a3)
    lui $v0, %hi(alRaw16Pull)
    addiu $v0, $v0, %lo(alRaw16Pull)
    sw $v0, 0x4($a3)
    lw $v0, 0xC($v1)
    beql $v0, $zero, 4f
     sw $zero, 0x24($a3)
    lw $v0, 0x0($v0)
    lw $v1, 0x28($a3)
    sw $v0, 0x1C($a3)
    lw $v0, 0xC($v1)
    lw $v1, 0x28($a3)
    lw $v0, 0x4($v0)
    sw $v0, 0x20($a3)
    j 7f
     lw $v0, 0xC($v1)
3:
    sw $zero, 0x24($a3)
4:
    sw $zero, 0x20($a3)
    j 8f
     sw $zero, 0x1C($a3)
5:
    lw $v0, 0x28($a3)
    li $a0, 0x1
    sw $zero, 0x3C($a3)
    sw $a0, 0x40($a3)
    beq $v0, $zero, 8f
     sw $zero, 0x38($a3)
    lw $v0, 0x0($v0)
    lw $v1, 0x28($a3)
    sw $v0, 0x44($a3)
    lbu $v0, 0x8($v1)
    beq $v0, $zero, 6f
     nop
    bne $v0, $a0, 8f
     nop
6:
    lw $v0, 0xC($v1)
    beq $v0, $zero, 8f
     nop
7:
    lw $v0, 0x8($v0)
    sw $v0, 0x24($a3)
8:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 80077ABC _decodeChunk
.section .text._decodeChunk, "ax", @progbits
.globl _decodeChunk
_decodeChunk:
    addiu $sp, $sp, -0x38
    sw $s3, 0x1C($sp)
    lw $s3, 0x4C($sp)
    sw $s7, 0x2C($sp)
    lw $s7, 0x50($sp)
    sw $s5, 0x24($sp)
    lhu $s5, 0x4A($sp)
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sw $s6, 0x28($sp)
    addu $s6, $a2, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a3, $zero
    sw $ra, 0x30($sp)
    sw $s4, 0x20($sp)
    blez $s1, 1f
     addu $s4, $s3, $zero
    lw $v0, 0x30($s2)
    lw $a0, 0x44($s2)
    lw $a2, 0x34($s2)
    jalr $v0
     addu $a1, $s1, $zero
    andi $a3, $v0, 0x7
    addu $s1, $s1, $a3
    addu $a1, $s0, $zero
    addiu $s0, $s0, 0x8
    addu $a2, $s0, $zero
    addiu $s0, $s0, 0x8
    andi $v1, $s3, 0xFFFF
    lui $a0, 0x800                       # 0x08000000
    or $v1, $v1, $a0
    sw $v1, 0x0($a1)
    andi $v1, $s1, 0x7
    addiu $v1, $v1, -0x8
    subu $v1, $s1, $v1
    andi $v1, $v1, 0xFFFF
    sw $v1, 0x4($a1)
    lui $v1, 0x400                       # 0x04000000
    subu $v0, $v0, $a3
    sw $v1, 0x0($a2)
    j 2f
     sw $v0, 0x4($a2)
1:
    addu $a3, $zero, $zero
2:
    andi $v0, $s7, 0x2
    beq $v0, $zero, 3f
     addu $a0, $s0, $zero
    addiu $s0, $s0, 0x8
    lui $v0, 0xF00                       # 0x0F000000
    sw $v0, 0x0($a0)
    lw $v0, 0x18($s2)
    lui $v1, 0x1FFF                      # 0x1FFFFFFF
    ori $v1, $v1, 0xFFFF
    and $v0, $v0, $v1
    sw $v0, 0x4($a0)
3:
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x8
    lui $a1, 0x1FFF                      # 0x1FFF0000
    sll $v0, $s4, 16
    sra $v0, $v0, 16
    addu $v0, $v0, $a3
    andi $v0, $v0, 0xFFFF
    lui $v1, 0x800                       # 0x08000000
    or $v0, $v0, $v1
    sll $v1, $s5, 16
    sw $v0, 0x0($a0)
    sll $v0, $s6, 1
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    sw $v1, 0x4($a0)
    addu $a0, $s0, $zero
    andi $v0, $s7, 0xFF
    sll $v0, $v0, 16
    lui $v1, 0x100                       # 0x01000000
    or $v0, $v0, $v1
    sw $v0, 0x0($a0)
    lw $v1, 0x14($s2)
    ori $a1, $a1, 0xFFFF
    addiu $v0, $a0, 0x8
    and $v1, $v1, $a1
    sw $v1, 0x4($a0)
    sw $zero, 0x40($s2)
    lw $ra, 0x30($sp)
    lw $s7, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @library 80077C40 alAuxBusPull
.section .text.alAuxBusPull, "ax", @progbits
.globl alAuxBusPull
alAuxBusPull:
    addiu $sp, $sp, -0x40
    sw $s4, 0x30($sp)
    addu $s4, $a1, $zero
    sw $s3, 0x2C($sp)
    addu $s3, $a2, $zero
    sw $s5, 0x34($sp)
    addu $s5, $a3, $zero
    lw $a2, 0x50($sp)
    lui $v1, 0x200                       # 0x020006C0
    ori $v1, $v1, 0x6C0
    lui $a1, 0x200                       # 0x02000800
    ori $a1, $a1, 0x800
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lw $a0, 0x1C($s2)
    addu $v0, $a2, $zero
    addiu $a2, $a2, 0x8
    sw $v1, 0x0($v0)
    sll $v1, $s3, 1
    sw $v1, 0x4($v0)
    addu $v0, $a2, $zero
    sw $a1, 0x0($v0)
    sw $v1, 0x4($v0)
    lw $v0, 0x14($s2)
    addu $s1, $zero, $zero
    blez $v0, 2f
     addiu $a2, $a2, 0x8
    addu $s0, $a0, $zero
1:
    lw $v0, 0x0($s0)
    sw $a2, 0x10($sp)
    lw $a0, 0x0($s0)
    addiu $s0, $s0, 0x4
    addu $a1, $s4, $zero
    lw $v0, 0x4($v0)
    addu $a2, $s3, $zero
    jalr $v0
     addu $a3, $s5, $zero
    lw $v1, 0x14($s2)
    addiu $s1, $s1, 0x1
    slt $v1, $s1, $v1
    bne $v1, $zero, 1b
     addu $a2, $v0, $zero
2:
    addu $v0, $a2, $zero
    lw $ra, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @library 80077D1C alAuxBusParam
.section .text.alAuxBusParam, "ax", @progbits
.globl alAuxBusParam
alAuxBusParam:
    lw $a3, 0x1C($a0)
    li $v0, 0x2
    bne $a1, $v0, 1f
     nop
    lw $v0, 0x14($a0)
    addiu $v1, $v0, 0x1
    sll $v0, $v0, 2
    addu $v0, $v0, $a3
    sw $v1, 0x14($a0)
    sw $a2, 0x0($v0)
1:
    jr $ra
     addu $v0, $zero, $zero

# @library 80077D50 alEnvmixerPull
# @table 8009ED30 alEnvmixerPull_table
.section .text.alEnvmixerPull, "ax", @progbits
.globl alEnvmixerPull
alEnvmixerPull:
    addiu $sp, $sp, -0x50
    sw $s3, 0x34($sp)
    lw $s3, 0x60($sp)
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    lw $v0, 0x3C($s0)
    addu $s7, $a2, $zero
    addu $s6, $a3, $zero
    sw $s6, 0x24($sp)
    sh $zero, 0x1A($sp)
    beq $v0, $zero, 23f
     sh $zero, 0x18($sp)
    li $fp, 0x1
    lui $s5, %hi(D_8009BCC0)
    addiu $s5, $s5, %lo(D_8009BCC0)
1:
    lw $v0, 0x3C($s0)
    lw $v1, 0x24($sp)
    lw $v0, 0x4($v0)
    subu $s2, $v0, $v1
    sw $v0, 0x24($sp)
    slt $v0, $s7, $s2
    bne $v0, $zero, 24f
     addu $a0, $s0, $zero
    bgez $s2, 2f
     slti $v0, $s2, 0xA1
    lui $a0, %hi(D_8009ED20)
    addiu $a0, $a0, %lo(D_8009ED20)
    lui $a1, %hi(D_8009ED24)
    addiu $a1, $a1, %lo(D_8009ED24)
    jal __assert
     li $a2, 0x68
    slti $v0, $s2, 0xA1
2:
    bne $v0, $zero, 3f
     nop
    lui $a0, %hi(D_8009ED20)
    addiu $a0, $a0, %lo(D_8009ED20)
    lui $a1, %hi(D_8009ED24)
    addiu $a1, $a1, %lo(D_8009ED24)
    jal __assert
     li $a2, 0x69
3:
    lw $v0, 0x3C($s0)
    lh $v1, 0x8($v0)
    sltiu $v0, $v1, 0x11
    beq $v0, $zero, 20f
     sll $v0, $v1, 2
    lui $at, %hi(alEnvmixerPull_table)
    addu $at, $at, $v0
    lw $v0, %lo(alEnvmixerPull_table)($at)
    jr $v0
     nop
4:
    lw $s1, 0x3C($s0)
    lh $v0, 0xA($s1)
    beq $v0, $zero, 5f
     addu $s4, $s0, $zero
    addu $a0, $s0, $zero
    lw $v0, 0x8($s0)
    li $a1, 0x8
    jalr $v0
     addu $a2, $zero, $zero
5:
    lw $a2, 0x18($s1)
    lw $v0, 0x8($s0)
    addu $a0, $s0, $zero
    jalr $v0
     li $a1, 0x5
    addu $a0, $s0, $zero
    lw $v0, 0x8($s0)
    li $a1, 0x9
    jalr $v0
     addu $a2, $zero, $zero
    sw $fp, 0x38($s0)
    sw $zero, 0x30($s0)
    lw $v0, 0x14($s1)
    sw $v0, 0x34($s0)
    lh $v0, 0x10($s1)
    mult $v0, $v0
    mflo $v0
    sra $v0, $v0, 15
    sh $v0, 0x1A($s0)
    lbu $v0, 0x12($s1)
    sh $v0, 0x18($s0)
    lbu $v0, 0x13($s1)
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lhu $v0, 0x0($v0)
    sh $v0, 0x20($s0)
    lbu $v0, 0x13($s1)
    li $t0, 0x7F
    subu $v0, $t0, $v0
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lhu $v0, 0x0($v0)
    sh $v0, 0x22($s0)
    lw $v0, 0x14($s1)
    beq $v0, $zero, 6f
     nop
    sh $fp, 0x1C($s0)
    j 7f
     sh $fp, 0x1E($s0)
6:
    lh $v0, 0x18($s0)
    lh $v1, 0x1A($s0)
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lh $v0, 0x0($v0)
    mult $v1, $v0
    mflo $v1
    lh $v0, 0x18($s0)
    subu $v0, $t0, $v0
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    sra $v1, $v1, 15
    sh $v1, 0x1C($s0)
    lh $v1, 0x1A($s0)
    lh $v0, 0x0($v0)
    mult $v1, $v0
    mflo $v1
    sra $v1, $v1, 15
    sh $v1, 0x1E($s0)
7:
    lw $a0, 0x0($s4)
    beq $a0, $zero, 21f
     nop
    lw $a2, 0xC($s1)
    lw $v0, 0x8($a0)
    jalr $v0
     li $a1, 0x7
    j 21f
     nop
8:
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x18
    addiu $a2, $sp, 0x1A
    addu $a3, $s2, $zero
    sw $s6, 0x10($sp)
    jal _pullSubFrame
     sw $s3, 0x14($sp)
    lw $a1, 0x30($s0)
    lw $v1, 0x34($s0)
    slt $v1, $a1, $v1
    bne $v1, $zero, 9f
     addu $s3, $v0, $zero
    lh $v0, 0x18($s0)
    lh $v1, 0x1A($s0)
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lh $v0, 0x0($v0)
    mult $v1, $v0
    mflo $v1
    lh $v0, 0x18($s0)
    li $t0, 0x7F
    subu $v0, $t0, $v0
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    sra $v1, $v1, 15
    sh $v1, 0x28($s0)
    lh $v1, 0x1A($s0)
    lh $v0, 0x0($v0)
    mult $v1, $v0
    mflo $v1
    lw $v0, 0x34($s0)
    sra $v1, $v1, 15
    sh $v1, 0x2E($s0)
    lhu $v1, 0x28($s0)
    lhu $a0, 0x2E($s0)
    sw $v0, 0x30($s0)
    sh $v1, 0x1C($s0)
    j 10f
     sh $a0, 0x1E($s0)
9:
    lh $a2, 0x26($s0)
    lh $v0, 0x1C($s0)
    lhu $a3, 0x24($s0)
    mtc1 $v0, $f12
    nop
    jal _getVol
     cvt.s.w $f12, $f12
    lw $a1, 0x30($s0)
    lh $a2, 0x2C($s0)
    lhu $a3, 0x2A($s0)
    lh $v1, 0x1E($s0)
    trunc.w.s $f2, $f0
    mfc1 $v0, $f2
    mtc1 $v1, $f12
    nop
    cvt.s.w $f12, $f12
    jal _getVol
     sh $v0, 0x1C($s0)
    trunc.w.s $f2, $f0
    mfc1 $v0, $f2
    nop
    sh $v0, 0x1E($s0)
10:
    lh $v0, 0x1C($s0)
    beql $v0, $zero, 11f
     sh $fp, 0x1C($s0)
11:
    lh $v0, 0x1E($s0)
    beql $v0, $zero, 12f
     sh $fp, 0x1E($s0)
12:
    lw $a0, 0x3C($s0)
    lh $v1, 0x8($a0)
    li $v0, 0xC
    bne $v1, $v0, 13f
     nop
    lw $v0, 0xC($a0)
    sh $v0, 0x18($s0)
13:
    lw $v0, 0x3C($s0)
    lh $v1, 0x8($v0)
    li $v0, 0xB
    bne $v1, $v0, 14f
     nop
    lw $v0, 0x3C($s0)
    sw $zero, 0x30($s0)
    lw $v0, 0xC($v0)
    mult $v0, $v0
    mflo $v0
    lw $v1, 0x3C($s0)
    sra $v0, $v0, 15
    sh $v0, 0x1A($s0)
    lw $v0, 0x10($v1)
    sw $v0, 0x34($s0)
14:
    lw $a0, 0x3C($s0)
    lh $v1, 0x8($a0)
    li $v0, 0x10
    bnel $v1, $v0, 21f
     sw $fp, 0x38($s0)
    lw $v0, 0xC($a0)
    lw $v1, 0x3C($s0)
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lhu $v0, 0x0($v0)
    sh $v0, 0x20($s0)
    lw $v0, 0xC($v1)
    li $t0, 0x7F
    subu $v0, $t0, $v0
    sll $v0, $v0, 1
    addu $v0, $v0, $s5
    lhu $v0, 0x0($v0)
    sh $v0, 0x22($s0)
    j 21f
     sw $fp, 0x38($s0)
15:
    lw $s1, 0x3C($s0)
    lh $v0, 0xA($s1)
    beq $v0, $zero, 16f
     addu $a0, $s0, $zero
    lw $v0, 0x8($s0)
    li $a1, 0x8
    jalr $v0
     addu $a2, $zero, $zero
16:
    lw $a2, 0xC($s1)
    lw $v0, 0x8($s0)
    addu $a0, $s0, $zero
    jalr $v0
     li $a1, 0x5
    addu $a0, $s0, $zero
    lw $v0, 0x8($s0)
    j 18f
     li $a1, 0x9
17:
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x18
    addiu $a2, $sp, 0x1A
    addu $a3, $s2, $zero
    sw $s6, 0x10($sp)
    jal _pullSubFrame
     sw $s3, 0x14($sp)
    addu $s3, $v0, $zero
    addu $a0, $s0, $zero
    lw $v0, 0x8($s0)
    li $a1, 0x4
18:
    jalr $v0
     addu $a2, $zero, $zero
    j 21f
     nop
19:
    lw $v0, 0x3C($s0)
    lui $a0, %hi(synthesizer)
    lw $a0, %lo(synthesizer)($a0)
    lw $v1, 0xC($v0)
    sw $zero, 0xD8($v1)
    jal _freePVoice
     lw $a1, 0xC($v0)
    j 21f
     nop
20:
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x18
    addiu $a2, $sp, 0x1A
    addu $a3, $s2, $zero
    sw $s6, 0x10($sp)
    jal _pullSubFrame
     sw $s3, 0x14($sp)
    lw $v1, 0x3C($s0)
    lh $a1, 0x8($v1)
    lw $a2, 0xC($v1)
    lw $v1, 0x8($s0)
    addu $s3, $v0, $zero
    jalr $v1
     addu $a0, $s0, $zero
21:
    lw $a1, 0x3C($s0)
    subu $s7, $s7, $s2
    lhu $v0, 0x1A($sp)
    lw $a0, 0x0($a1)
    sll $v1, $s2, 1
    addu $v0, $v0, $v1
    sh $v0, 0x1A($sp)
    bne $a0, $zero, 22f
     sw $a0, 0x3C($s0)
    sw $zero, 0x40($s0)
22:
    jal __freeParam
     addu $a0, $a1, $zero
    lw $v0, 0x3C($s0)
    bne $v0, $zero, 1b
     nop
23:
    addu $a0, $s0, $zero
24:
    addiu $a1, $sp, 0x18
    addiu $a2, $sp, 0x1A
    addu $a3, $s7, $zero
    sw $s6, 0x10($sp)
    jal _pullSubFrame
     sw $s3, 0x14($sp)
    lw $v1, 0x30($s0)
    lw $a0, 0x34($s0)
    slt $v1, $a0, $v1
    beq $v1, $zero, 25f
     addu $s3, $v0, $zero
    sw $a0, 0x30($s0)
25:
    addu $v0, $s3, $zero
    lw $ra, 0x4C($sp)
    lw $fp, 0x48($sp)
    lw $s7, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x50
.section .rodata.alEnvmixerPull_table, "a", @progbits
alEnvmixerPull_table:
    .word 19b
    .word 20b
    .word 20b
    .word 20b
    .word 20b
    .word 20b
    .word 20b
    .word 20b
    .word 20b
    .word 20b
    .word 20b
    .word 8b
    .word 8b
    .word 4b
    .word 15b
    .word 17b
    .word 8b

# @library 8007829C alEnvmixerParam
.section .text.alEnvmixerParam, "ax", @progbits
.globl alEnvmixerParam
alEnvmixerParam:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    li $v0, 0x3
    beq $a1, $v0, 2f
     addu $v1, $a0, $zero
    slti $v0, $a1, 0x4
    beq $v0, $zero, 1f
     li $v0, 0x1
    beql $a1, $v0, 8f
     sw $a2, 0x0($a0)
    j 6f
     nop
1:
    li $v0, 0x4
    beq $a1, $v0, 4f
     li $v0, 0x9
    beq $a1, $v0, 5f
     li $v0, 0x1
    j 6f
     nop
2:
    lw $v0, 0x40($a0)
    beql $v0, $zero, 3f
     sw $a2, 0x3C($a0)
    sw $a2, 0x0($v0)
3:
    j 8f
     sw $a2, 0x40($v1)
4:
    lw $v1, 0x0($a0)
    li $v0, 0x1
    sw $v0, 0x38($a0)
    li $v0, 0x1
    sw $zero, 0x48($a0)
    beq $v1, $zero, 8f
     sh $v0, 0x1A($a0)
    addu $a0, $v1, $zero
    lw $v0, 0x8($a0)
    j 7f
     li $a1, 0x4
5:
    lw $v1, 0x0($a0)
    beq $v1, $zero, 8f
     sw $v0, 0x48($a0)
    addu $a0, $v1, $zero
    lw $v0, 0x8($a0)
    j 7f
     li $a1, 0x9
6:
    lw $a0, 0x0($a0)
    beq $a0, $zero, 8f
     nop
    lw $v0, 0x8($a0)
7:
    jalr $v0
     nop
8:
    lw $ra, 0x10($sp)
    addu $v0, $zero, $zero
    jr $ra
     addiu $sp, $sp, 0x18

# @library 80078370 _pullSubFrame
.section .text._pullSubFrame, "ax", @progbits
.globl _pullSubFrame
_pullSubFrame:
    addiu $sp, $sp, -0x40
    sw $s2, 0x28($sp)
    lw $s2, 0x54($sp)
    sw $s5, 0x34($sp)
    addu $s5, $a1, $zero
    sw $s3, 0x2C($sp)
    sw $s4, 0x30($sp)
    addu $s4, $a3, $zero
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s0, 0x20($sp)
    lw $v0, 0x48($s1)
    lw $s0, 0x0($s1)
    sltiu $v1, $s4, 0x1
    xori $v0, $v0, 0x1
    sltu $v0, $zero, $v0
    or $v0, $v0, $v1
    beq $v0, $zero, 1f
     addu $s3, $a2, $zero
    j 5f
     addu $v0, $s2, $zero
1:
    bne $s0, $zero, 2f
     addu $a0, $s0, $zero
    lui $a0, %hi(D_8009ED20)
    addiu $a0, $a0, %lo(D_8009ED20)
    lui $a1, %hi(D_8009ED24)
    addiu $a1, $a1, %lo(D_8009ED24)
    jal __assert
     li $a2, 0x16F
    addu $a0, $s0, $zero
2:
    sw $s2, 0x10($sp)
    lw $v0, 0x4($a0)
    lw $a3, 0x50($sp)
    addu $a1, $s5, $zero
    jalr $v0
     addu $a2, $s4, $zero
    addu $s2, $v0, $zero
    lhu $v0, 0x0($s5)
    addu $a0, $s2, $zero
    lui $v1, 0x800                       # 0x08000000
    addiu $s2, $s2, 0x8
    or $v0, $v0, $v1
    sw $v0, 0x0($a0)
    lh $v0, 0x0($s3)
    sll $v1, $s4, 1
    andi $v1, $v1, 0xFFFF
    addiu $v0, $v0, 0x440
    sll $v0, $v0, 16
    or $v0, $v0, $v1
    sw $v0, 0x4($a0)
    lh $v0, 0x0($s3)
    addu $a0, $s2, $zero
    lui $v1, 0x808                       # 0x08080000
    addiu $v0, $v0, 0x580
    andi $v0, $v0, 0xFFFF
    or $v0, $v0, $v1
    sw $v0, 0x0($a0)
    lh $v0, 0x0($s3)
    addiu $v1, $v0, 0x6C0
    sll $v1, $v1, 16
    addiu $v0, $v0, 0x800
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    sw $v1, 0x4($a0)
    lw $v0, 0x38($s1)
    beq $v0, $zero, 3f
     addiu $s2, $s2, 0x8
    lh $v0, 0x18($s1)
    lh $v1, 0x1A($s1)
    sw $zero, 0x38($s1)
    sll $v0, $v0, 1
    lui $at, %hi(D_8009BCC0)
    addu $at, $at, $v0
    lh $v0, %lo(D_8009BCC0)($at)
    mult $v1, $v0
    mflo $v1
    lh $v0, 0x1C($s1)
    lw $a0, 0x34($s1)
    mtc1 $v0, $f12
    nop
    cvt.d.w $f12, $f12
    sra $v1, $v1, 15
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    mtc1 $v0, $f14
    nop
    cvt.d.w $f14, $f14
    addiu $v0, $s1, 0x24
    sh $v1, 0x28($s1)
    sw $a0, 0x10($sp)
    jal _getRate
     sw $v0, 0x14($sp)
    lh $a0, 0x18($s1)
    lh $v1, 0x1A($s1)
    sh $v0, 0x26($s1)
    li $v0, 0x7F
    subu $v0, $v0, $a0
    sll $v0, $v0, 1
    lui $at, %hi(D_8009BCC0)
    addu $at, $at, $v0
    lh $v0, %lo(D_8009BCC0)($at)
    mult $v1, $v0
    mflo $v1
    lh $v0, 0x1E($s1)
    lw $a0, 0x34($s1)
    mtc1 $v0, $f12
    nop
    cvt.d.w $f12, $f12
    sra $v1, $v1, 15
    sll $v0, $v1, 16
    sra $v0, $v0, 16
    mtc1 $v0, $f14
    nop
    cvt.d.w $f14, $f14
    addiu $v0, $s1, 0x2A
    sh $v1, 0x2E($s1)
    sw $a0, 0x10($sp)
    jal _getRate
     sw $v0, 0x14($sp)
    lhu $v1, 0x1C($s1)
    addu $a0, $s2, $zero
    addiu $s2, $s2, 0x8
    sh $v0, 0x2C($s1)
    lui $v0, 0x906                       # 0x09060000
    sw $zero, 0x4($a0)
    or $v1, $v1, $v0
    sw $v1, 0x0($a0)
    lhu $v1, 0x1E($s1)
    addu $a0, $s2, $zero
    addiu $s2, $s2, 0x8
    lui $v0, 0x904                       # 0x09040000
    sw $zero, 0x4($a0)
    or $v1, $v1, $v0
    sw $v1, 0x0($a0)
    lhu $v0, 0x28($s1)
    addu $a0, $s2, $zero
    lui $v1, 0x902                       # 0x09020000
    or $v0, $v0, $v1
    sw $v0, 0x0($a0)
    lhu $v0, 0x26($s1)
    lhu $v1, 0x24($s1)
    addiu $s2, $s2, 0x8
    sll $v0, $v0, 16
    or $v0, $v0, $v1
    sw $v0, 0x4($a0)
    lhu $v0, 0x2E($s1)
    addu $a0, $s2, $zero
    lui $v1, 0x900                       # 0x09000000
    or $v0, $v0, $v1
    sw $v0, 0x0($a0)
    lhu $v0, 0x2C($s1)
    lhu $v1, 0x2A($s1)
    addiu $s2, $s2, 0x8
    sll $v0, $v0, 16
    or $v0, $v0, $v1
    sw $v0, 0x4($a0)
    lhu $v0, 0x20($s1)
    addu $a0, $s2, $zero
    lui $v1, 0x908                       # 0x09080000
    or $v0, $v0, $v1
    sw $v0, 0x0($a0)
    lhu $v0, 0x22($s1)
    addiu $s2, $s2, 0x8
    addu $s0, $s2, $zero
    sw $v0, 0x4($a0)
    j 4f
     lui $v0, 0x309                       # 0x03090000
3:
    addu $s0, $s2, $zero
    lui $v0, 0x308                       # 0x03080000
4:
    sw $v0, 0x0($s0)
    lw $a0, 0x14($s1)
    jal osVirtualToPhysical
     addiu $s2, $s2, 0x8
    sw $v0, 0x4($s0)
    lhu $v0, 0x0($s5)
    sll $v1, $s4, 1
    addu $v0, $v0, $v1
    sh $v0, 0x0($s5)
    lw $v1, 0x30($s1)
    addu $v0, $s2, $zero
    addu $v1, $v1, $s4
    sw $v1, 0x30($s1)
5:
    lw $ra, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @library 80078670 _frexpf
.section .text._frexpf, "ax", @progbits
.globl _frexpf
_frexpf:
    mtc1 $zero, $f0
    mtc1 $zero, $f1
    nop
    c.eq.d $f12, $f0
    nop
    nop
    bc1f 1f
     sw $zero, 0x0($a2)
    j 7f
     mov.d $f0, $f12
1:
    c.lt.d $f0, $f12
    nop
    nop
    bc1t 2f
     mov.d $f2, $f12
    neg.d $f2, $f12
2:
    lui $at, %hi(D_8009ED78)
    ldc1 $f0, %lo(D_8009ED78)($at)       # 1.0
    c.le.d $f0, $f2
    nop
    bc1f 4f
     nop
    lui $at, %hi(D_8009ED80)
    ldc1 $f4, %lo(D_8009ED80)($at)       # 0.5
3:
    nop
    mul.d $f2, $f2, $f4
    lw $v0, 0x0($a2)
    c.le.d $f0, $f2
    addiu $v0, $v0, 0x1
    nop
    bc1t 3b
     sw $v0, 0x0($a2)
4:
    lui $at, %hi(D_8009ED88)
    ldc1 $f0, %lo(D_8009ED88)($at)       # 0.5
    c.lt.d $f2, $f0
    nop
    bc1f 6f
     nop
5:
    add.d $f2, $f2, $f2
    lw $v0, 0x0($a2)
    c.lt.d $f2, $f0
    addiu $v0, $v0, -0x1
    nop
    bc1t 5b
     sw $v0, 0x0($a2)
6:
    mtc1 $zero, $f0
    mtc1 $zero, $f1
    nop
    c.lt.d $f0, $f12
    nop
    nop
    bc1t 7f
     mov.d $f0, $f2
    neg.d $f0, $f0
7:
    jr $ra
     nop

# @library 80078750 _ldexpf
.section .text._ldexpf, "ax", @progbits
.globl _ldexpf
_ldexpf:
    beq $a2, $zero, 1f
     li $v0, 0x1
    sllv $v0, $v0, $a2
    mtc1 $v0, $f0
    nop
    cvt.d.w $f0, $f0
    mul.d $f12, $f12, $f0
1:
    jr $ra
     mov.d $f0, $f12

# @library 80078774 _getRate
.section .text._getRate, "ax", @progbits
.globl _getRate
_getRate:
    addiu $sp, $sp, -0x48
    lw $v0, 0x58($sp)
    lui $at, %hi(D_8009EDD0)
    ldc1 $f2, %lo(D_8009EDD0)($at)       # 1.0
    lw $t1, 0x5C($sp)
    mtc1 $v0, $f0
    nop
    cvt.d.w $f0, $f0
    bne $v0, $zero, 2f
     div.d $f4, $f2, $f0
    c.le.d $f12, $f14
    nop
    nop
    bc1f 1f
     ori $v0, $zero, 0xFFFF
    sh $v0, 0x0($t1)
    j 16f
     li $v0, 0x7FFF
1:
    sh $zero, 0x0($t1)
    j 16f
     addu $v0, $zero, $zero
2:
    c.lt.d $f14, $f2
    nop
    nop
    bc1tl 3f
     mov.d $f14, $f2
3:
    mtc1 $zero, $f0
    mtc1 $zero, $f1
    nop
    c.le.d $f12, $f0
    nop
    nop
    bc1tl 4f
     mov.d $f12, $f2
4:
    addu $a3, $sp, $zero
    lui $a2, %hi(D_8009ED90)
    addiu $a2, $a2, %lo(D_8009ED90)
    addiu $t0, $a2, 0x40
5:
    lw $v0, 0x0($a2)
    lw $v1, 0x4($a2)
    lw $a0, 0x8($a2)
    lw $a1, 0xC($a2)
    sw $v0, 0x0($a3)
    sw $v1, 0x4($a3)
    sw $a0, 0x8($a3)
    sw $a1, 0xC($a3)
    addiu $a2, $a2, 0x10
    bne $a2, $t0, 5b
     addiu $a3, $a3, 0x10
    div.d $f12, $f14, $f12
    lui $at, %hi(D_8009EDD8)
    ldc1 $f0, %lo(D_8009EDD8)($at)       # 1073741824.0
    mul.d $f0, $f4, $f0
    mtc1 $zero, $f4
    mtc1 $zero, $f5
    nop
    c.eq.d $f12, $f4
    trunc.w.d $f2, $f0
    mfc1 $a0, $f2
    nop
    bc1t 12f
     sw $zero, 0x40($sp)
    c.lt.d $f4, $f12
    nop
    nop
    bc1t 6f
     mov.d $f2, $f12
    neg.d $f2, $f12
6:
    lui $at, %hi(D_8009EDE0)
    ldc1 $f0, %lo(D_8009EDE0)($at)       # 1.0
    c.le.d $f0, $f2
    nop
    bc1f 8f
     nop
    lui $at, %hi(D_8009EDE8)
    ldc1 $f4, %lo(D_8009EDE8)($at)       # 0.5
7:
    nop
    mul.d $f2, $f2, $f4
    lw $v0, 0x40($sp)
    c.le.d $f0, $f2
    addiu $v0, $v0, 0x1
    nop
    bc1t 7b
     sw $v0, 0x40($sp)
8:
    lui $at, %hi(D_8009EDF0)
    ldc1 $f0, %lo(D_8009EDF0)($at)       # 0.5
    c.lt.d $f2, $f0
    nop
    bc1f 10f
     nop
9:
    add.d $f2, $f2, $f2
    lw $v0, 0x40($sp)
    c.lt.d $f2, $f0
    addiu $v0, $v0, -0x1
    nop
    bc1t 9b
     sw $v0, 0x40($sp)
10:
    mtc1 $zero, $f0
    mtc1 $zero, $f1
    nop
    c.lt.d $f0, $f12
    nop
    nop
    bc1t 11f
     mov.d $f0, $f2
    neg.d $f0, $f0
11:
    mov.d $f12, $f0
12:
    lui $at, %hi(D_8009EDF8)
    ldc1 $f0, %lo(D_8009EDF8)($at)       # 16.0
    mul.d $f0, $f12, $f0
    trunc.w.d $f2, $f0
    mfc1 $v0, $f2
    nop
    sll $v0, $v0, 3
    addu $v0, $v0, $sp
    ldc1 $f0, -0x40($v0)
    lwc1 $f2, 0x40($sp)
    cvt.d.w $f2, $f2
    add.d $f0, $f0, $f2
    lui $at, %hi(D_8009EE00)
    ldc1 $f2, %lo(D_8009EE00)($at)       # 0.6931471805599453
    mul.d $f0, $f0, $f2
    lui $at, %hi(D_8009EE08)
    ldc1 $f2, %lo(D_8009EE08)($at)       # 1073741824.0
    div.d $f0, $f0, $f2
    lui $at, %hi(D_8009EE10)
    ldc1 $f2, %lo(D_8009EE10)($at)       # 1.0
    beq $a0, $zero, 15f
     add.d $f0, $f0, $f2
13:
    andi $v0, $a0, 0x1
    bnel $v0, $zero, 14f
     mul.d $f2, $f2, $f0
14:
    sra $a0, $a0, 1
    bne $a0, $zero, 13b
     mul.d $f0, $f0, $f0
15:
    nop
    mul.d $f2, $f2, $f2
    nop
    mul.d $f2, $f2, $f2
    nop
    mul.d $f2, $f2, $f2
    trunc.w.d $f0, $f2
    mfc1 $v0, $f0
    nop
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    cvt.d.s $f0, $f0
    sub.d $f0, $f2, $f0
    lui $at, %hi(D_8009EE18)
    ldc1 $f2, %lo(D_8009EE18)($at)       # 65535.0
    mul.d $f0, $f0, $f2
    trunc.w.d $f2, $f0
    mfc1 $v1, $f2
    nop
    sh $v1, 0x0($t1)
16:
    jr $ra
     addiu $sp, $sp, 0x48

# @library 800789F4 _getVol
.section .text._getVol, "ax", @progbits
.globl _getVol
_getVol:
    sra $a1, $a1, 3
    bne $a1, $zero, 1f
     sll $v0, $a2, 16
    j 4f
     mov.s $f0, $f12
1:
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    andi $v0, $a3, 0xFFFF
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    add.s $f2, $f2, $f0
    lui $at, 0x4780                      # 65536f
    mtc1 $at, $f0
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f4
    addu $v1, $zero, $zero
    div.s $f2, $f2, $f0
2:
    andi $v0, $a1, 0x1
    bnel $v0, $zero, 3f
     mul.s $f4, $f4, $f2
3:
    sra $a1, $a1, 1
    beql $a1, $zero, 4f
     mul.s $f0, $f12, $f4
    addiu $v1, $v1, 0x1
    slti $v0, $v1, 0x20
    bne $v0, $zero, 2b
     mul.s $f2, $f2, $f2
    nop
    mul.s $f0, $f12, $f4
4:
    jr $ra
     nop

# @library 80078A80 alFilterNew
.section .text.alFilterNew, "ax", @progbits
.globl alFilterNew
alFilterNew:
    sw $zero, 0x0($a0)
    sw $a1, 0x4($a0)
    sw $a2, 0x8($a0)
    sh $zero, 0xC($a0)
    sh $zero, 0xE($a0)
    jr $ra
     sw $a3, 0x10($a0)

# @library 80078AA0 alMainBusPull
.section .text.alMainBusPull, "ax", @progbits
.globl alMainBusPull
alMainBusPull:
    addiu $sp, $sp, -0x50
    sw $fp, 0x48($sp)
    addu $fp, $a1, $zero
    sw $s4, 0x38($sp)
    addu $s4, $a2, $zero
    lw $a2, 0x60($sp)
    lui $v1, 0x200                       # 0x02000440
    ori $v1, $v1, 0x440
    lui $a1, 0x200                       # 0x02000580
    ori $a1, $a1, 0x580
    sw $s3, 0x34($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x4C($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    sw $a3, 0x1C($sp)
    lw $a0, 0x1C($s3)
    addu $v0, $a2, $zero
    addiu $a2, $a2, 0x8
    sw $v1, 0x0($v0)
    sll $v1, $s4, 1
    sw $v1, 0x4($v0)
    addu $v0, $a2, $zero
    sw $a1, 0x0($v0)
    sw $v1, 0x4($v0)
    lw $v0, 0x14($s3)
    addu $s1, $zero, $zero
    blez $v0, 2f
     addiu $a2, $a2, 0x8
    andi $s7, $v1, 0xFFFF
    lui $s2, 0xC00                       # 0x0C007FFF
    ori $s2, $s2, 0x7FFF
    lui $s6, 0x6C0                       # 0x06C00440
    ori $s6, $s6, 0x440
    lui $s5, 0x800                       # 0x08000580
    ori $s5, $s5, 0x580
    addu $s0, $a0, $zero
1:
    lw $v0, 0x0($s0)
    sw $a2, 0x10($sp)
    lw $a0, 0x0($s0)
    addiu $s0, $s0, 0x4
    lw $a3, 0x1C($sp)
    lw $v0, 0x4($v0)
    addu $a1, $fp, $zero
    jalr $v0
     addu $a2, $s4, $zero
    addu $a2, $v0, $zero
    addiu $a2, $a2, 0x8
    addu $v1, $a2, $zero
    addiu $a2, $a2, 0x8
    lui $t0, 0x800                       # 0x08000000
    sw $t0, 0x0($v0)
    sw $s7, 0x4($v0)
    addu $v0, $a2, $zero
    sw $s2, 0x0($v1)
    sw $s6, 0x4($v1)
    sw $s2, 0x0($v0)
    sw $s5, 0x4($v0)
    lw $v0, 0x14($s3)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $a2, $a2, 0x8
2:
    addu $v0, $a2, $zero
    lw $ra, 0x4C($sp)
    lw $fp, 0x48($sp)
    lw $s7, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @library 80078BE0 alMainBusParam
.section .text.alMainBusParam, "ax", @progbits
.globl alMainBusParam
alMainBusParam:
    lw $a3, 0x1C($a0)
    li $v0, 0x2
    bne $a1, $v0, 1f
     nop
    lw $v0, 0x14($a0)
    addiu $v1, $v0, 0x1
    sll $v0, $v0, 2
    addu $v0, $v0, $a3
    sw $v1, 0x14($a0)
    sw $a2, 0x0($v0)
1:
    jr $ra
     addu $v0, $zero, $zero

# @library 80078C10 alResamplePull
.section .text.alResamplePull, "ax", @progbits
.globl alResamplePull
alResamplePull:
    addiu $sp, $sp, -0x40
    sw $s1, 0x24($sp)
    lw $s1, 0x50($sp)
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    sw $s3, 0x2C($sp)
    sw $s0, 0x20($sp)
    addu $s0, $a2, $zero
    li $v0, 0x140
    sw $ra, 0x30($sp)
    sdc1 $f20, 0x38($sp)
    sh $v0, 0x18($sp)
    lw $a0, 0x0($s2)
    beq $s0, $zero, 3f
     addu $s3, $a1, $zero
    lw $v0, 0x1C($s2)
    beq $v0, $zero, 1f
     addiu $a1, $sp, 0x18
    sw $s1, 0x10($sp)
    lw $v0, 0x4($a0)
    jalr $v0
     addu $a2, $s0, $zero
    addu $s1, $v0, $zero
    lui $v1, 0xFF                        # 0x00FFFFFF
    lh $v0, 0x18($sp)
    ori $v1, $v1, 0xFFFF
    addu $a0, $s1, $zero
    addiu $s1, $s1, 0x8
    and $v0, $v0, $v1
    lui $v1, 0xA00                       # 0x0A000000
    or $v0, $v0, $v1
    sw $v0, 0x0($a0)
    lhu $v1, 0x0($s3)
    sll $v0, $s0, 1
    andi $v0, $v0, 0xFFFF
    sll $v1, $v1, 16
    or $v1, $v1, $v0
    j 3f
     sw $v1, 0x4($a0)
1:
    lwc1 $f0, 0x18($s2)
    lui $at, %hi(D_8009EE20)
    ldc1 $f2, %lo(D_8009EE20)($at)       # 1.99996
    cvt.d.s $f0, $f0
    c.lt.d $f2, $f0
    nop
    bc1f 2f
     nop
    lui $at, 0x3FFF                      # 0x3FFFFEB0
    ori $at, $at, 0xFEB0
    mtc1 $at, $f0
    nop
    swc1 $f0, 0x18($s2)
2:
    lwc1 $f0, 0x18($s2)
    lui $at, 0x4700                      # 32768f
    mtc1 $at, $f20
    nop
    mul.s $f0, $f0, $f20
    trunc.w.s $f2, $f0
    mfc1 $v0, $f2
    nop
    mtc1 $v0, $f4
    nop
    cvt.s.w $f4, $f4
    div.s $f4, $f4, $f20
    mtc1 $s0, $f0
    nop
    cvt.s.w $f0, $f0
    mul.s $f0, $f4, $f0
    lwc1 $f2, 0x20($s2)
    add.s $f2, $f2, $f0
    trunc.w.s $f0, $f2
    mfc1 $a2, $f0
    nop
    mtc1 $a2, $f0
    nop
    cvt.s.w $f0, $f0
    sub.s $f2, $f2, $f0
    swc1 $f4, 0x18($s2)
    swc1 $f2, 0x20($s2)
    sw $s1, 0x10($sp)
    lw $v0, 0x4($a0)
    jalr $v0
     addiu $a1, $sp, 0x18
    addu $s1, $v0, $zero
    lwc1 $f0, 0x18($s2)
    lhu $v0, 0x18($sp)
    addu $a0, $s1, $zero
    lui $v1, 0x800                       # 0x08000000
    or $v0, $v0, $v1
    sw $v0, 0x0($a0)
    lhu $v1, 0x0($s3)
    sll $v0, $s0, 1
    andi $v0, $v0, 0xFFFF
    mul.s $f0, $f0, $f20
    sll $v1, $v1, 16
    or $v1, $v1, $v0
    sw $v1, 0x4($a0)
    lbu $a0, 0x27($s2)
    addiu $s1, $s1, 0x8
    addu $s0, $s1, $zero
    sll $a0, $a0, 16
    trunc.w.s $f2, $f0
    mfc1 $v0, $f2
    nop
    andi $v0, $v0, 0xFFFF
    lui $v1, 0x500                       # 0x05000000
    or $v0, $v0, $v1
    or $a0, $a0, $v0
    sw $a0, 0x0($s0)
    lw $a0, 0x14($s2)
    jal osVirtualToPhysical
     addiu $s1, $s1, 0x8
    sw $v0, 0x4($s0)
    sw $zero, 0x24($s2)
3:
    addu $v0, $s1, $zero
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    ldc1 $f20, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @library 80078DFC alResampleParam
# @table 8009EE28 alResampleParam_table
.section .text.alResampleParam, "ax", @progbits
.globl alResampleParam
alResampleParam:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addiu $a3, $a1, -0x1
    sltiu $v0, $a3, 0x9
    beq $v0, $zero, 6f
     addu $v1, $a0, $zero
    sll $v0, $a3, 2
    lui $at, %hi(alResampleParam_table)
    addu $at, $at, $v0
    lw $v0, %lo(alResampleParam_table)($at)
    jr $v0
     nop
1:
    j 8f
     sw $a2, 0x0($a0)
2:
    li $v0, 0x1
    sw $zero, 0x20($v1)
    sw $v0, 0x24($v1)
    sw $zero, 0x30($v1)
    sw $zero, 0x1C($v1)
    lw $a0, 0x0($a0)
    beq $a0, $zero, 8f
     li $a1, 0x4
    lw $v0, 0x8($a0)
    j 7f
     addu $a2, $zero, $zero
3:
    li $v0, 0x1
    sw $v0, 0x30($v1)
    lw $a0, 0x0($a0)
    beq $a0, $zero, 8f
     li $a1, 0x9
    lw $v0, 0x8($a0)
    j 7f
     addu $a2, $zero, $zero
4:
    j 8f
     sw $a2, 0x18($v1)
5:
    li $v0, 0x1
    j 8f
     sw $v0, 0x1C($v1)
6:
    lw $a0, 0x0($a0)
    beq $a0, $zero, 8f
     nop
    lw $v0, 0x8($a0)
7:
    jalr $v0
     nop
8:
    lw $ra, 0x10($sp)
    addu $v0, $zero, $zero
    jr $ra
     addiu $sp, $sp, 0x18
.section .rodata.alResampleParam_table, "a", @progbits
alResampleParam_table:
    .word 1b
    .word 6b
    .word 6b
    .word 2b
    .word 6b
    .word 6b
    .word 4b
    .word 5b
    .word 3b

# @library 80078EC0 alFxPull
.section .text.alFxPull, "ax", @progbits
.globl alFxPull
alFxPull:
    addiu $sp, $sp, -0x68
    sw $s2, 0x48($sp)
    addu $s2, $a1, $zero
    sw $s5, 0x54($sp)
    addu $s5, $a2, $zero
    sw $s4, 0x50($sp)
    addu $s4, $a3, $zero
    sw $s3, 0x4C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x64($sp)
    sw $fp, 0x60($sp)
    sw $s7, 0x5C($sp)
    sw $s6, 0x58($sp)
    sw $s1, 0x44($sp)
    sw $s0, 0x40($sp)
    lw $s0, 0x0($s3)
    lw $s1, 0x78($sp)
    bne $s0, $zero, 1f
     addu $fp, $zero, $zero
    lui $a0, %hi(D_8009EE50)
    addiu $a0, $a0, %lo(D_8009EE50)
    lui $a1, %hi(D_8009EE54)
    addiu $a1, $a1, %lo(D_8009EE54)
    jal __assert
     li $a2, 0x4B
1:
    addu $a0, $s0, $zero
    addu $a1, $s2, $zero
    addu $a2, $s5, $zero
    sw $s1, 0x10($sp)
    lw $v0, 0x4($a0)
    addu $a3, $s4, $zero
    addu $s7, $zero, $zero
    jalr $v0
     sh $zero, 0x1E($sp)
    addu $s1, $v0, $zero
    addu $a3, $s1, $zero
    addiu $s1, $s1, 0x8
    addu $t0, $s1, $zero
    addiu $s1, $s1, 0x8
    lui $t2, 0xC00                       # 0x0C00DA83
    ori $t2, $t2, 0xDA83
    lui $t1, 0x6C0                       # 0x06C006C0
    ori $t1, $t1, 0x6C0
    addu $v1, $s1, $zero
    addiu $s1, $s1, 0x8
    lui $a2, 0xC00                       # 0x0C005A82
    ori $a2, $a2, 0x5A82
    lui $a1, 0x800                       # 0x080006C0
    ori $a1, $a1, 0x6C0
    addu $a0, $s3, $zero
    lui $v0, 0x800                       # 0x08000000
    sll $s0, $s5, 1
    sw $v0, 0x0($a3)
    andi $v0, $s0, 0xFFFF
    sw $v0, 0x4($a3)
    sw $t2, 0x0($t0)
    sw $t1, 0x4($t0)
    sw $a2, 0x0($v1)
    sw $a1, 0x4($v1)
    sw $s1, 0x10($sp)
    lw $a1, 0x18($s3)
    li $a2, 0x6C0
    jal _saveBuffer
     addu $a3, $s5, $zero
    addu $s1, $v0, $zero
    lui $v1, 0x200                       # 0x02000800
    ori $v1, $v1, 0x800
    sw $v1, 0x0($v0)
    sw $s0, 0x4($v0)
    lbu $v0, 0x24($s3)
    li $s6, 0x140
    slt $v0, $fp, $v0
    beq $v0, $zero, 10f
     addiu $s1, $s1, 0x8
2:
    lhu $t3, 0x1E($sp)
    lw $a0, 0x20($s3)
    sll $v1, $t3, 16
    sra $v1, $v1, 16
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $s2, $a0, $v0
    lw $v0, 0x0($s2)
    lw $a0, 0x18($s3)
    lw $v1, 0x4($s2)
    sll $v0, $v0, 1
    subu $s4, $a0, $v0
    sll $v1, $v1, 1
    subu $a0, $a0, $v1
    bne $s4, $fp, 3f
     sw $a0, 0x24($sp)
    addu $v0, $s6, $zero
    addu $s6, $s7, $zero
    j 4f
     addu $s7, $v0, $zero
3:
    sw $s1, 0x10($sp)
    addu $a0, $s3, $zero
    addu $a1, $s4, $zero
    sll $a2, $s7, 16
    sra $a2, $a2, 16
    jal _loadBuffer
     addu $a3, $s5, $zero
    addu $s1, $v0, $zero
4:
    addu $a0, $s3, $zero
    addu $a1, $s2, $zero
    sll $v0, $s6, 16
    sra $s0, $v0, 16
    addu $a2, $s0, $zero
    addu $a3, $s5, $zero
    jal _loadOutputBuffer
     sw $s1, 0x10($sp)
    lh $v1, 0x8($s2)
    addu $s1, $v0, $zero
    beq $v1, $zero, 5f
     addu $v0, $v1, $zero
    addu $a0, $s1, $zero
    andi $v0, $v0, 0xFFFF
    lui $t3, 0xC00                       # 0x0C000000
    or $v0, $v0, $t3
    sw $v0, 0x0($a0)
    sll $v0, $s7, 16
    andi $v1, $s0, 0xFFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($a0)
    lw $v0, 0x24($s2)
    bne $v0, $zero, 5f
     addiu $s1, $s1, 0x8
    lw $v0, 0x20($s2)
    bne $v0, $zero, 5f
     addu $a0, $s3, $zero
    lw $a1, 0x24($sp)
    addu $a2, $s0, $zero
    addu $a3, $s5, $zero
    jal _saveBuffer
     sw $s1, 0x10($sp)
    addu $s1, $v0, $zero
5:
    lh $v0, 0xA($s2)
    beq $v0, $zero, 6f
     addu $v1, $v0, $zero
    addu $t0, $s1, $zero
    addiu $s1, $s1, 0x8
    addu $a0, $s3, $zero
    addu $a1, $s4, $zero
    sll $a2, $s7, 16
    sra $a2, $a2, 16
    addu $a3, $s5, $zero
    andi $v0, $v1, 0xFFFF
    lui $t3, 0xC00                       # 0x0C000000
    or $v0, $v0, $t3
    sw $v0, 0x0($t0)
    sll $v0, $s6, 16
    andi $v1, $a2, 0xFFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($t0)
    jal _saveBuffer
     sw $s1, 0x10($sp)
    addu $s1, $v0, $zero
6:
    lw $a0, 0x20($s2)
    beq $a0, $zero, 7f
     sll $a1, $s6, 16
    sra $a1, $a1, 16
    addu $a2, $s5, $zero
    jal _filterBuffer
     addu $a3, $s1, $zero
    addu $s1, $v0, $zero
7:
    lw $v0, 0x24($s2)
    bne $v0, $zero, 8f
     addu $a0, $s3, $zero
    lw $a1, 0x24($sp)
    sll $a2, $s6, 16
    sra $a2, $a2, 16
    addu $a3, $s5, $zero
    jal _saveBuffer
     sw $s1, 0x10($sp)
    addu $s1, $v0, $zero
8:
    lh $v0, 0xC($s2)
    beq $v0, $zero, 9f
     addu $v1, $v0, $zero
    addu $v0, $s1, $zero
    addiu $s1, $s1, 0x8
    andi $v1, $v1, 0xFFFF
    lui $t3, 0xC00                       # 0x0C000000
    or $v1, $v1, $t3
    sw $v1, 0x0($v0)
    sll $v1, $s6, 16
    ori $v1, $v1, 0x800
    sw $v1, 0x4($v0)
9:
    lhu $t3, 0x1E($sp)
    lw $v1, 0x4($s2)
    lw $a0, 0x18($s3)
    addiu $v0, $t3, 0x1
    sll $v1, $v1, 1
    addu $fp, $a0, $v1
    sh $v0, 0x1E($sp)
    lbu $v1, 0x24($s3)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    bne $v0, $zero, 2b
     nop
10:
    lw $v0, 0x18($s3)
    lw $a0, 0x1C($s3)
    lw $v1, 0x14($s3)
    sll $a2, $s5, 1
    addu $v0, $v0, $a2
    sll $a0, $a0, 1
    addu $v1, $v1, $a0
    sltu $v1, $v1, $v0
    beq $v1, $zero, 11f
     sw $v0, 0x18($s3)
    subu $v0, $v0, $a0
    sw $v0, 0x18($s3)
11:
    addiu $v0, $s1, 0x8
    addu $a1, $s1, $zero
    li $t3, 0x800
    sll $v1, $t3, 16
    srl $v1, $v1, 16
    lui $a0, 0xA00                       # 0x0A000000
    or $v1, $v1, $a0
    sw $v1, 0x0($a1)
    andi $v1, $a2, 0xFFFF
    lui $a0, 0x6C0                       # 0x06C00000
    or $v1, $v1, $a0
    sw $v1, 0x4($a1)
    lw $ra, 0x64($sp)
    lw $fp, 0x60($sp)
    lw $s7, 0x5C($sp)
    lw $s6, 0x58($sp)
    lw $s5, 0x54($sp)
    lw $s4, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @library 80079270 alFxParam
.section .text.alFxParam, "ax", @progbits
.globl alFxParam
alFxParam:
    li $v0, 0x1
    beql $a1, $v0, 1f
     sw $a2, 0x0($a0)
1:
    jr $ra
     addu $v0, $zero, $zero

# @library 80079284 alFxParamHdl
# @table 8009EE60 alFxParamHdl_table
.section .text.alFxParamHdl, "ax", @progbits
.globl alFxParamHdl
alFxParamHdl:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addiu $v1, $a1, -0x2
    bgez $v1, 1f
     addu $v0, $v1, $zero
    addiu $v0, $a1, 0x5
1:
    sra $a3, $v0, 3
    addu $a1, $a3, $zero
    sll $v0, $a1, 3
    subu $a3, $v1, $v0
    lw $a2, 0x0($a2)
    sltiu $v0, $a3, 0x8
    beq $v0, $zero, 11f
     nop
    sll $v0, $a3, 2
    lui $at, %hi(alFxParamHdl_table)
    addu $at, $at, $v0
    lw $v0, %lo(alFxParamHdl_table)($at)
    jr $v0
     nop
2:
    lw $v0, 0x20($a0)
    sll $v1, $a1, 2
    addu $v1, $v1, $a1
    sll $v1, $v1, 3
    addu $v1, $v1, $v0
    li $v0, -0x8
    and $v0, $a2, $v0
    j 11f
     sw $v0, 0x0($v1)
3:
    lw $v0, 0x20($a0)
    sll $v1, $a1, 2
    addu $v1, $v1, $a1
    sll $v1, $v1, 3
    addu $v1, $v1, $v0
    li $v0, -0x8
    and $v0, $a2, $v0
    j 11f
     sw $v0, 0x4($v1)
4:
    lw $v1, 0x20($a0)
    sll $v0, $a1, 2
    addu $v0, $v0, $a1
    sll $v0, $v0, 3
    addu $v0, $v0, $v1
    j 11f
     sh $a2, 0x8($v0)
5:
    lw $v1, 0x20($a0)
    sll $v0, $a1, 2
    addu $v0, $v0, $a1
    sll $v0, $v0, 3
    addu $v0, $v0, $v1
    j 11f
     sh $a2, 0xA($v0)
6:
    lw $v1, 0x20($a0)
    sll $v0, $a1, 2
    addu $v0, $v0, $a1
    sll $v0, $v0, 3
    addu $v0, $v0, $v1
    j 11f
     sh $a2, 0xC($v0)
7:
    lui $at, 0x447A                      # 1000f
    mtc1 $at, $f2
    mtc1 $a2, $f0
    nop
    cvt.s.w $f0, $f0
    div.s $f0, $f0, $f2
    lui $v0, %hi(synthesizer)
    lw $v0, %lo(synthesizer)($v0)
    cvt.d.s $f0, $f0
    add.d $f0, $f0, $f0
    lwc1 $f2, 0x44($v0)
    cvt.d.w $f2, $f2
    div.d $f0, $f0, $f2
    lw $v1, 0x20($a0)
    sll $v0, $a1, 2
    addu $v0, $v0, $a1
    sll $v0, $v0, 3
    addu $v0, $v0, $v1
    cvt.s.d $f0, $f0
    j 11f
     swc1 $f0, 0x10($v0)
8:
    lw $v1, 0x20($a0)
    sll $v0, $a1, 2
    addu $v0, $v0, $a1
    sll $v0, $v0, 3
    lui $at, %hi(D_8009EE80)
    ldc1 $f2, %lo(D_8009EE80)($at)       # 173123.404906676
    mtc1 $a2, $f0
    nop
    cvt.s.w $f0, $f0
    addu $a0, $v0, $v1
    lw $v1, 0x4($a0)
    lw $v0, 0x0($a0)
    cvt.d.s $f0, $f0
    subu $v1, $v1, $v0
    mtc1 $v1, $f4
    nop
    cvt.d.w $f4, $f4
    bgez $v1, 9f
     div.d $f2, $f0, $f2
    lui $at, %hi(D_8009EE88)
    ldc1 $f0, %lo(D_8009EE88)($at)       # 4294967296.0
    add.d $f4, $f4, $f0
9:
    nop
    mul.d $f0, $f2, $f4
    cvt.s.d $f0, $f0
    j 11f
     swc1 $f0, 0x1C($a0)
10:
    lw $v1, 0x20($a0)
    sll $v0, $a1, 2
    addu $v0, $v0, $a1
    sll $a1, $v0, 3
    addu $v1, $a1, $v1
    lw $v0, 0x20($v1)
    beq $v0, $zero, 11f
     nop
    sh $a2, 0x0($v0)
    lw $v0, 0x20($a0)
    addu $v0, $a1, $v0
    jal init_lpfilter
     lw $a0, 0x20($v0)
11:
    lw $ra, 0x10($sp)
    addu $v0, $zero, $zero
    jr $ra
     addiu $sp, $sp, 0x18
.section .rodata.alFxParamHdl_table, "a", @progbits
alFxParamHdl_table:
    .word 2b
    .word 3b
    .word 5b
    .word 4b
    .word 6b
    .word 7b
    .word 8b
    .word 10b

# @library 80079474 _loadOutputBuffer
.section .text._loadOutputBuffer, "ax", @progbits
.globl _loadOutputBuffer
_loadOutputBuffer:
    addiu $sp, $sp, -0x48
    sw $s4, 0x28($sp)
    addu $s4, $a0, $zero
    sw $s2, 0x20($sp)
    addu $s2, $a1, $zero
    sw $s6, 0x30($sp)
    addu $s6, $a2, $zero
    sw $ra, 0x34($sp)
    sw $s5, 0x2C($sp)
    sw $s3, 0x24($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sdc1 $f22, 0x40($sp)
    sdc1 $f20, 0x38($sp)
    lw $v0, 0x24($s2)
    lw $s3, 0x58($sp)
    beq $v0, $zero, 1f
     addu $s5, $a3, $zero
    lw $s0, 0x4($s2)
    lw $v0, 0x0($s2)
    addu $a0, $s2, $zero
    addu $a1, $s5, $zero
    jal _doModFunc
     subu $s0, $s0, $v0
    mtc1 $s0, $f2
    nop
    cvt.s.w $f2, $f2
    div.s $f0, $f0, $f2
    lui $at, 0x4700                      # 32768f
    mtc1 $at, $f22
    nop
    mul.s $f0, $f0, $f22
    trunc.w.s $f2, $f0
    mfc1 $v0, $f2
    nop
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    div.s $f0, $f0, $f22
    lui $at, %hi(D_8009EE90)
    ldc1 $f20, %lo(D_8009EE90)($at)      # 1.0
    cvt.d.s $f0, $f0
    sub.d $f20, $f20, $f0
    mtc1 $s5, $f2
    nop
    cvt.s.w $f2, $f2
    cvt.s.d $f20, $f20
    mul.s $f2, $f20, $f2
    lw $v0, 0x24($s2)
    lwc1 $f0, 0x20($v0)
    add.s $f0, $f0, $f2
    trunc.w.s $f2, $f0
    mfc1 $s1, $f2
    nop
    mtc1 $s1, $f2
    nop
    cvt.s.w $f2, $f2
    sub.s $f0, $f0, $f2
    swc1 $f0, 0x20($v0)
    lw $v0, 0x18($s2)
    lw $v1, 0x4($s2)
    lw $a1, 0x18($s4)
    addu $a0, $s4, $zero
    li $a2, 0x280
    sw $s3, 0x10($sp)
    subu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $a1, $a1, $v0
    andi $a3, $a1, 0x7
    sra $a3, $a3, 1
    sll $s0, $a3, 1
    subu $a1, $a1, $s0
    jal _loadBuffer
     addu $a3, $s1, $a3
    addu $s3, $v0, $zero
    lui $v0, 0x800                       # 0x08000280
    ori $v0, $v0, 0x280
    addu $a0, $s3, $zero
    or $s0, $s0, $v0
    sll $v1, $s6, 16
    sll $v0, $s5, 1
    andi $v0, $v0, 0xFFFF
    or $v1, $v1, $v0
    sw $s0, 0x0($a0)
    sw $v1, 0x4($a0)
    lw $v0, 0x24($s2)
    mul.s $f20, $f20, $f22
    lbu $a0, 0x27($v0)
    addiu $s3, $s3, 0x8
    addu $s0, $s3, $zero
    sll $a0, $a0, 16
    trunc.w.s $f0, $f20
    mfc1 $v0, $f0
    nop
    andi $v0, $v0, 0xFFFF
    lui $v1, 0x500                       # 0x05000000
    or $v0, $v0, $v1
    or $a0, $a0, $v0
    sw $a0, 0x0($s0)
    lw $v0, 0x24($s2)
    lw $a0, 0x14($v0)
    jal osVirtualToPhysical
     addiu $s3, $s3, 0x8
    sw $v0, 0x4($s0)
    lw $v0, 0x24($s2)
    sw $zero, 0x24($v0)
    lw $v0, 0x18($s2)
    subu $s1, $s1, $s5
    addu $v0, $v0, $s1
    j 2f
     sw $v0, 0x18($s2)
1:
    addu $a0, $s4, $zero
    lw $a1, 0x4($s2)
    lw $v0, 0x18($a0)
    addu $a2, $s6, $zero
    addu $a3, $s5, $zero
    sw $s3, 0x10($sp)
    sll $a1, $a1, 1
    jal _loadBuffer
     subu $a1, $v0, $a1
    addu $s3, $v0, $zero
2:
    addu $v0, $s3, $zero
    lw $ra, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    ldc1 $f22, 0x40($sp)
    ldc1 $f20, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @library 8007968C _loadBuffer
.section .text._loadBuffer, "ax", @progbits
.globl _loadBuffer
_loadBuffer:
    addiu $sp, $sp, -0x38
    sw $s5, 0x24($sp)
    lw $s5, 0x48($sp)
    sw $s7, 0x2C($sp)
    addu $s7, $a0, $zero
    addu $a0, $a1, $zero
    sw $s6, 0x28($sp)
    addu $s6, $a2, $zero
    sw $fp, 0x30($sp)
    addu $fp, $a3, $zero
    sw $ra, 0x34($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    lw $v1, 0x1C($s7)
    lw $v0, 0x14($s7)
    sll $v1, $v1, 1
    addu $a1, $v0, $v1
    sltu $v0, $a0, $v0
    beq $v0, $zero, 1f
     addu $a2, $s5, $zero
    addu $a0, $a0, $v1
1:
    sll $a3, $fp, 1
    addu $s1, $a0, $a3
    sltu $v0, $a1, $s1
    beq $v0, $zero, 2f
     andi $v0, $s6, 0xFFFF
    addiu $s5, $s5, 0x8
    addu $s4, $s5, $zero
    addiu $s5, $s5, 0x8
    lui $s3, 0x800                       # 0x08000000
    or $v0, $v0, $s3
    subu $s0, $a1, $a0
    sra $s0, $s0, 1
    sll $s0, $s0, 1
    sw $v0, 0x0($a2)
    andi $v0, $s0, 0xFFFF
    lui $s2, 0x400                       # 0x04000000
    subu $s1, $s1, $a1
    sra $s1, $s1, 1
    sw $v0, 0x4($a2)
    jal osVirtualToPhysical
     sw $s2, 0x0($s4)
    addu $v1, $s5, $zero
    addiu $s5, $s5, 0x8
    addu $s0, $s6, $s0
    andi $s0, $s0, 0xFFFF
    or $s0, $s0, $s3
    sll $s1, $s1, 1
    andi $s1, $s1, 0xFFFF
    sw $v0, 0x4($s4)
    sw $s0, 0x0($v1)
    addu $s0, $s5, $zero
    sw $s1, 0x4($v1)
    sw $s2, 0x0($s0)
    lw $a0, 0x14($s7)
    j 3f
     addiu $s5, $s5, 0x8
2:
    addiu $s5, $s5, 0x8
    addu $s0, $s5, $zero
    addiu $s5, $s5, 0x8
    lui $v1, 0x800                       # 0x08000000
    or $v0, $v0, $v1
    sw $v0, 0x0($a2)
    andi $v0, $a3, 0xFFFF
    sw $v0, 0x4($a2)
    lui $v0, 0x400                       # 0x04000000
    sw $v0, 0x0($s0)
3:
    jal osVirtualToPhysical
     nop
    sw $v0, 0x4($s0)
    addiu $v0, $s5, 0x8
    addu $a0, $s5, $zero
    lui $v1, 0x800                       # 0x08000000
    sw $v1, 0x0($a0)
    sll $v1, $fp, 1
    andi $v1, $v1, 0xFFFF
    sw $v1, 0x4($a0)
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
    jr $ra
     addiu $sp, $sp, 0x38

# @library 800797FC _saveBuffer
.section .text._saveBuffer, "ax", @progbits
.globl _saveBuffer
_saveBuffer:
    addiu $sp, $sp, -0x38
    sw $s5, 0x24($sp)
    lw $s5, 0x48($sp)
    sw $s7, 0x2C($sp)
    addu $s7, $a0, $zero
    addu $a0, $a1, $zero
    sw $s6, 0x28($sp)
    addu $s6, $a2, $zero
    sw $ra, 0x34($sp)
    sw $fp, 0x30($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    lw $v1, 0x1C($s7)
    lw $v0, 0x14($s7)
    sll $v1, $v1, 1
    addu $a1, $v0, $v1
    sltu $v0, $a0, $v0
    beq $v0, $zero, 1f
     addu $a2, $s5, $zero
    addu $a0, $a0, $v1
1:
    sll $fp, $a3, 1
    addu $s0, $a0, $fp
    sltu $v0, $a1, $s0
    beq $v0, $zero, 2f
     lui $s2, 0x800                       # 0x08000000
    addiu $s5, $s5, 0x8
    addu $s4, $s5, $zero
    addiu $s5, $s5, 0x8
    subu $s1, $a1, $a0
    sra $s1, $s1, 1
    sll $v0, $s6, 16
    sll $s1, $s1, 1
    andi $v1, $s1, 0xFFFF
    or $v0, $v0, $v1
    lui $s3, 0x600                       # 0x06000000
    subu $s0, $s0, $a1
    sra $s0, $s0, 1
    sw $s2, 0x0($a2)
    sw $v0, 0x4($a2)
    jal osVirtualToPhysical
     sw $s3, 0x0($s4)
    addu $v1, $s5, $zero
    addiu $s5, $s5, 0x8
    addu $s1, $s6, $s1
    sll $s1, $s1, 16
    sll $s0, $s0, 1
    andi $s0, $s0, 0xFFFF
    or $s1, $s1, $s0
    addu $s0, $s5, $zero
    sw $v0, 0x4($s4)
    sw $s2, 0x0($v1)
    sw $s1, 0x4($v1)
    sw $s3, 0x0($s0)
    lw $a0, 0x14($s7)
    jal osVirtualToPhysical
     addiu $s5, $s5, 0x8
    addu $v1, $s5, $zero
    addiu $s5, $s5, 0x8
    sw $v0, 0x4($s0)
    andi $v0, $fp, 0xFFFF
    sw $s2, 0x0($v1)
    j 3f
     sw $v0, 0x4($v1)
2:
    addiu $s5, $s5, 0x8
    addu $s0, $s5, $zero
    addiu $s5, $s5, 0x8
    lui $v0, 0x800                       # 0x08000000
    sw $v0, 0x0($a2)
    sll $v0, $s6, 16
    andi $v1, $fp, 0xFFFF
    or $v0, $v0, $v1
    sw $v0, 0x4($a2)
    lui $v0, 0x600                       # 0x06000000
    jal osVirtualToPhysical
     sw $v0, 0x0($s0)
    sw $v0, 0x4($s0)
3:
    addu $v0, $s5, $zero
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
    jr $ra
     addiu $sp, $sp, 0x38

# @library 8007996C _filterBuffer
.section .text._filterBuffer, "ax", @progbits
.globl _filterBuffer
_filterBuffer:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    lui $v1, 0xB00                       # 0x0B000020
    ori $v1, $v1, 0x20
    addiu $a0, $s1, 0x8
    sw $s0, 0x10($sp)
    addu $s0, $a3, $zero
    andi $a1, $a1, 0xFFFF
    lui $v0, 0x800                       # 0x08000000
    or $v0, $a1, $v0
    sll $a1, $a1, 16
    sll $a2, $a2, 1
    andi $a2, $a2, 0xFFFF
    or $a1, $a1, $a2
    sw $ra, 0x18($sp)
    sw $v0, 0x0($s0)
    sw $a1, 0x4($s0)
    jal osVirtualToPhysical
     sw $v1, 0x8($s0)
    sw $v0, 0xC($s0)
    lbu $v0, 0x2F($s1)
    lhu $v1, 0x2($s1)
    lui $a0, 0xE00                       # 0x0E000000
    sll $v0, $v0, 16
    or $v1, $v1, $a0
    or $v0, $v0, $v1
    sw $v0, 0x10($s0)
    jal osVirtualToPhysical
     lw $a0, 0x28($s1)
    sw $v0, 0x14($s0)
    addiu $s0, $s0, 0x18
    addu $v0, $s0, $zero
    sw $zero, 0x2C($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 80079A08 _doModFunc
.section .text._doModFunc, "ax", @progbits
.globl _doModFunc
_doModFunc:
    lwc1 $f0, 0x10($a0)
    mtc1 $a1, $f2
    nop
    cvt.s.w $f2, $f2
    mul.s $f0, $f0, $f2
    lwc1 $f2, 0x14($a0)
    add.s $f2, $f2, $f0
    lui $at, %hi(D_8009EE98)
    ldc1 $f0, %lo(D_8009EE98)($at)       # 2.0
    cvt.d.s $f4, $f2
    c.lt.d $f0, $f4
    nop
    nop
    bc1f 1f
     swc1 $f2, 0x14($a0)
    lui $at, %hi(D_8009EEA0)
    ldc1 $f0, %lo(D_8009EEA0)($at)       # 4.0
    sub.d $f0, $f4, $f0
    cvt.s.d $f2, $f0
1:
    mtc1 $zero, $f0
    nop
    c.lt.s $f2, $f0
    mov.s $f4, $f2
    nop
    bc1f 2f
     swc1 $f2, 0x14($a0)
    neg.s $f4, $f2
2:
    lui $at, %hi(D_8009EEA8)
    ldc1 $f0, %lo(D_8009EEA8)($at)       # 1.0
    cvt.d.s $f2, $f4
    sub.d $f2, $f2, $f0
    lwc1 $f0, 0x1C($a0)
    cvt.s.d $f2, $f2
    jr $ra
     mul.s $f0, $f0, $f2

# @library 80079AA0 alSavePull
.section .text.alSavePull, "ax", @progbits
.globl alSavePull
alSavePull:
    addiu $sp, $sp, -0x38
    sw $s5, 0x2C($sp)
    addu $s5, $a0, $zero
    sw $s3, 0x24($sp)
    addu $s3, $a1, $zero
    sw $s2, 0x20($sp)
    addu $s2, $a2, $zero
    sw $ra, 0x30($sp)
    sw $s4, 0x28($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $s1, 0x0($s5)
    lw $s0, 0x48($sp)
    bne $s1, $zero, 1f
     addu $s4, $a3, $zero
    lui $a0, %hi(D_8009EEB0)
    addiu $a0, $a0, %lo(D_8009EEB0)
    lui $a1, %hi(D_8009EEB4)
    addiu $a1, $a1, %lo(D_8009EEB4)
    jal __assert
     li $a2, 0x22
1:
    addu $a0, $s1, $zero
    addu $a1, $s3, $zero
    sw $s0, 0x10($sp)
    lw $v0, 0x4($a0)
    addu $a2, $s2, $zero
    jalr $v0
     addu $a3, $s4, $zero
    addu $s0, $v0, $zero
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x8
    addu $a1, $s0, $zero
    addiu $s0, $s0, 0x8
    lui $a3, 0x440                       # 0x04400580
    ori $a3, $a3, 0x580
    addu $a2, $s0, $zero
    addiu $s0, $s0, 0x8
    lui $v1, 0x800                       # 0x08000000
    sll $v0, $s2, 1
    andi $v0, $v0, 0xFFFF
    sw $v0, 0x4($a0)
    lui $v0, 0xD00                       # 0x0D000000
    sw $v1, 0x0($a0)
    sw $v0, 0x0($a1)
    sll $v0, $s2, 2
    andi $v0, $v0, 0xFFFF
    sw $a3, 0x4($a1)
    sw $v1, 0x0($a2)
    addu $v1, $s0, $zero
    sw $v0, 0x4($a2)
    lui $v0, 0x600                       # 0x06000000
    sw $v0, 0x0($v1)
    lw $a0, 0x14($s5)
    addiu $v0, $v1, 0x8
    sw $a0, 0x4($v1)
    lw $ra, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @library 80079BA0 alSaveParam
.section .text.alSaveParam, "ax", @progbits
.globl alSaveParam
alSaveParam:
    li $v0, 0x1
    beq $a1, $v0, 1f
     li $v0, 0x6
    beql $a1, $v0, 2f
     sw $a2, 0x14($a0)
    j 2f
     nop
1:
    sw $a2, 0x0($a0)
2:
    jr $ra
     addu $v0, $zero, $zero
