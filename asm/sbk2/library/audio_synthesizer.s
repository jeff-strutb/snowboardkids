# The audio library: voices, their updates and its memory.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 80079BD0 alInit
.section .text.alInit, "ax", @progbits
.globl alInit
alInit:
    lui $v0, %hi(synthesizer)
    lw $v0, %lo(synthesizer)($v0)
    addiu $sp, $sp, -0x18
    bne $v0, $zero, 1f
     sw $ra, 0x10($sp)
    lui $at, %hi(synthesizer)
    jal alSynNew
     sw $a0, %lo(synthesizer)($at)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 80079BFC alClose
.section .text.alClose, "ax", @progbits
.globl alClose
alClose:
    lui $v0, %hi(synthesizer)
    lw $v0, %lo(synthesizer)($v0)
    addiu $sp, $sp, -0x18
    beq $v0, $zero, 1f
     sw $ra, 0x10($sp)
    jal alSynDelete
     nop
    lui $at, %hi(synthesizer)
    sw $zero, %lo(synthesizer)($at)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 80079C2C alLink
.section .text.alLink, "ax", @progbits
.globl alLink
alLink:
    lw $v0, 0x0($a1)
    sw $a1, 0x4($a0)
    sw $v0, 0x0($a0)
    lw $v0, 0x0($a1)
    bnel $v0, $zero, 1f
     sw $a0, 0x4($v0)
1:
    jr $ra
     sw $a0, 0x0($a1)

# @library 80079C4C alUnlink
.section .text.alUnlink, "ax", @progbits
.globl alUnlink
alUnlink:
    lw $v1, 0x0($a0)
    beq $v1, $zero, 1f
     nop
    lw $v0, 0x4($a0)
    sw $v0, 0x4($v1)
1:
    lw $v1, 0x4($a0)
    beq $v1, $zero, 2f
     nop
    lw $v0, 0x0($a0)
    sw $v0, 0x0($v1)
2:
    jr $ra
     nop

# @library 80079C80 alHeapInit
.section .text.alHeapInit, "ax", @progbits
.globl alHeapInit
alHeapInit:
    andi $v1, $a1, 0xF
    li $v0, 0x10
    subu $v1, $v0, $v1
    beq $v1, $v0, 1f
     addu $v0, $a1, $v1
    j 2f
     sw $v0, 0x0($a0)
1:
    sw $a1, 0x0($a0)
2:
    lw $v0, 0x0($a0)
    sw $a2, 0x8($a0)
    sw $zero, 0xC($a0)
    jr $ra
     sw $v0, 0x4($a0)

# @library 80079CC0 alHeapDBAlloc
.section .text.alHeapDBAlloc, "ax", @progbits
.globl alHeapDBAlloc
alHeapDBAlloc:
    lw $v0, 0x10($sp)
    mult $a3, $v0
    mflo $a3
    lw $v1, 0x8($a2)
    lw $v0, 0x0($a2)
    li $a0, -0x10
    lw $a1, 0x4($a2)
    addu $v0, $v0, $v1
    addiu $a3, $a3, 0xF
    and $a3, $a3, $a0
    addu $a0, $a1, $a3
    sltu $v0, $v0, $a0
    bne $v0, $zero, 1f
     addu $t0, $zero, $zero
    addu $t0, $a1, $zero
    sw $a0, 0x4($a2)
1:
    jr $ra
     addu $v0, $t0, $zero

# @library 80079D10 alCopy
.section .text.alCopy, "ax", @progbits
.globl alCopy
alCopy:
    addiu $sp, $sp, -0x8
    blez $a2, 2f
     addu $v1, $zero, $zero
1:
    lbu $v0, 0x0($a0)
    addiu $a0, $a0, 0x1
    addiu $v1, $v1, 0x1
    sb $v0, 0x0($a1)
    slt $v0, $v1, $a2
    bne $v0, $zero, 1b
     addiu $a1, $a1, 0x1
2:
    addiu $sp, $sp, 0x8
    jr $ra
     nop

# @library 80079D50 alSynNew
.section .text.alSynNew, "ax", @progbits
.globl alSynNew
alSynNew:
    addiu $sp, $sp, -0x50
    sw $s5, 0x3C($sp)
    addu $s5, $a1, $zero
    sw $ra, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    lw $s6, 0x14($s5)
    addu $s4, $a0, $zero
    sw $zero, 0x0($s4)
    lw $v0, 0x4($s5)
    addu $a0, $zero, $zero
    sw $zero, 0x20($s4)
    sw $zero, 0x1C($s4)
    sw $v0, 0x3C($s4)
    lw $v1, 0x18($s5)
    addu $a1, $zero, $zero
    li $v0, 0xA0
    sw $v0, 0x48($s4)
    sw $v1, 0x44($s4)
    lw $v0, 0x10($s5)
    li $a3, 0x1
    addu $a2, $s6, $zero
    sw $v0, 0x24($s4)
    li $v0, 0x1C
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    addu $s7, $v0, $zero
    jal alSaveNew
     addu $a0, $s7, $zero
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s6, $zero
    li $a3, 0x1
    li $v0, 0x4C
    sw $s7, 0x38($s4)
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    addu $a0, $zero, $zero
    sw $v0, 0x34($s4)
    li $v0, 0x1
    li $s0, 0x4
    sw $v0, 0x40($s4)
    sw $s0, 0x10($sp)
    lw $a3, 0x4($s5)
    addu $a1, $zero, $zero
    jal alHeapDBAlloc
     addu $a2, $s6, $zero
    lw $a0, 0x34($s4)
    lw $a2, 0x4($s5)
    jal alAuxBusNew
     addu $a1, $v0, $zero
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s6, $zero
    li $a3, 0x1
    li $v0, 0x20
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    addu $a0, $zero, $zero
    sw $v0, 0x30($s4)
    sw $s0, 0x10($sp)
    lw $a3, 0x4($s5)
    addu $a1, $zero, $zero
    jal alHeapDBAlloc
     addu $a2, $s6, $zero
    lw $a0, 0x30($s4)
    lw $a2, 0x4($s5)
    jal alMainBusNew
     addu $a1, $v0, $zero
    lbu $v0, 0x1C($s5)
    beq $v0, $zero, 1f
     addu $a0, $s4, $zero
    addu $a1, $zero, $zero
    addu $a2, $s5, $zero
    jal alSynAllocFX
     addu $a3, $s6, $zero
    j 2f
     addu $a0, $zero, $zero
1:
    lw $a0, 0x30($s4)
    lw $a2, 0x34($s4)
    jal alMainBusParam
     li $a1, 0x2
    addu $a0, $zero, $zero
2:
    li $v0, 0xDC
    sw $zero, 0x4($s4)
    sw $zero, 0x8($s4)
    sw $zero, 0x14($s4)
    sw $zero, 0x18($s4)
    sw $zero, 0xC($s4)
    sw $zero, 0x10($s4)
    sw $v0, 0x10($sp)
    lw $a3, 0x4($s5)
    addu $a1, $zero, $zero
    jal alHeapDBAlloc
     addu $a2, $s6, $zero
    lw $v1, 0x4($s5)
    blez $v1, 4f
     addu $s3, $zero, $zero
    addu $s2, $v0, $zero
3:
    addu $a0, $s2, $zero
    jal alLink
     addiu $a1, $s4, 0x4
    sw $zero, 0x8($s2)
    lw $a1, 0x24($s4)
    addiu $s0, $s2, 0x10
    addu $a0, $s0, $zero
    jal alLoadNew
     addu $a2, $s6, $zero
    addu $a0, $s0, $zero
    li $a1, 0x1
    jal alLoadParam
     addu $a2, $zero, $zero
    addiu $s1, $s2, 0x58
    addu $a0, $s1, $zero
    jal alResampleNew
     addu $a1, $s6, $zero
    addu $a0, $s1, $zero
    li $a1, 0x1
    jal alResampleParam
     addu $a2, $s0, $zero
    addiu $s0, $s2, 0x8C
    addu $a0, $s0, $zero
    jal alEnvmixerNew
     addu $a1, $s6, $zero
    addu $a0, $s0, $zero
    li $a1, 0x1
    jal alEnvmixerParam
     addu $a2, $s1, $zero
    lw $a0, 0x34($s4)
    li $a1, 0x2
    jal alAuxBusParam
     addu $a2, $s0, $zero
    sw $s0, 0xC($s2)
    lw $v0, 0x4($s5)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 3b
     addiu $s2, $s2, 0xDC
4:
    lw $a2, 0x30($s4)
    addu $a0, $s7, $zero
    jal alSaveParam
     li $a1, 0x1
    addu $a0, $zero, $zero
    li $v0, 0x1C
    sw $v0, 0x10($sp)
    lw $a3, 0x8($s5)
    addu $a1, $zero, $zero
    jal alHeapDBAlloc
     addu $a2, $s6, $zero
    sw $zero, 0x2C($s4)
    lw $v1, 0x8($s5)
    blez $v1, 6f
     addu $s3, $zero, $zero
    addu $v1, $v0, $zero
5:
    lw $v0, 0x2C($s4)
    sw $v0, 0x0($v1)
    sw $v1, 0x2C($s4)
    lw $v0, 0x8($s5)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 5b
     addiu $v1, $v1, 0x1C
6:
    sw $s6, 0x28($s4)
    lw $ra, 0x48($sp)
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

# @library 8007A01C alAudioFrame
.section .text.alAudioFrame, "ax", @progbits
.globl alAudioFrame
alAudioFrame:
    addiu $sp, $sp, -0x48
    sw $s2, 0x28($sp)
    lui $s2, %hi(synthesizer)
    lw $s2, %lo(synthesizer)($s2)
    sw $s7, 0x3C($sp)
    addu $s7, $a0, $zero
    sw $fp, 0x40($sp)
    addu $fp, $a1, $zero
    sw $s3, 0x2C($sp)
    addu $s3, $a3, $zero
    sw $ra, 0x44($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lw $v0, 0x0($s2)
    addu $s4, $s7, $zero
    addu $s5, $a2, $zero
    bne $v0, $zero, 1f
     sh $zero, 0x1C($sp)
    j 7f
     sw $zero, 0x0($fp)
1:
    addu $a0, $s2, $zero
    jal __nextSampleTime
     addiu $a1, $sp, 0x18
    lw $v1, 0x20($s2)
    sw $v0, 0x1C($s2)
    subu $v0, $v0, $v1
    slt $v0, $v0, $s3
    beq $v0, $zero, 3f
     nop
    li $s0, -0x10
2:
    lw $v0, 0x1C($s2)
    lw $a0, 0x18($sp)
    and $v0, $v0, $s0
    sw $v0, 0x1C($s2)
    lw $v0, 0x8($a0)
    jalr $v0
     nop
    addu $a0, $s2, $zero
    jal _timeToSamplesNoRound
     addu $a1, $v0, $zero
    lw $a2, 0x18($sp)
    lw $v1, 0x10($a2)
    addu $a0, $s2, $zero
    addiu $a1, $sp, 0x18
    addu $v1, $v1, $v0
    jal __nextSampleTime
     sw $v1, 0x10($a2)
    lw $v1, 0x20($s2)
    sw $v0, 0x1C($s2)
    subu $v0, $v0, $v1
    slt $v0, $v0, $s3
    bne $v0, $zero, 2b
     nop
3:
    lw $v0, 0x1C($s2)
    li $v1, -0x10
    and $v0, $v0, $v1
    blez $s3, 6f
     sw $v0, 0x1C($s2)
    lui $s6, 0x700                       # 0x07000000
4:
    lw $s1, 0x48($s2)
    slt $v0, $s3, $s1
    bnel $v0, $zero, 5f
     addu $s1, $s3, $zero
5:
    sw $s6, 0x0($s4)
    sw $zero, 0x4($s4)
    lw $s0, 0x38($s2)
    li $a1, 0x6
    addu $a2, $s5, $zero
    lw $v0, 0x8($s0)
    subu $s3, $s3, $s1
    jalr $v0
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    addiu $v0, $s4, 0x8
    sw $v0, 0x10($sp)
    lw $v0, 0x4($a0)
    lw $a3, 0x20($s2)
    addiu $a1, $sp, 0x1C
    jalr $v0
     addu $a2, $s1, $zero
    addu $s4, $v0, $zero
    lw $v1, 0x20($s2)
    sll $v0, $s1, 2
    addu $s5, $s5, $v0
    addu $v1, $v1, $s1
    bgtz $s3, 4b
     sw $v1, 0x20($s2)
6:
    subu $v0, $s4, $s7
    sra $v0, $v0, 3
    sw $v0, 0x0($fp)
    jal _collectPVoices
     addu $a0, $s2, $zero
7:
    addu $v0, $s4, $zero
    lw $ra, 0x44($sp)
    lw $fp, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @library 8007A1CC __allocParam
.section .text.__allocParam, "ax", @progbits
.globl __allocParam
__allocParam:
    lui $a0, %hi(synthesizer)
    lw $a0, %lo(synthesizer)($a0)
    lw $v0, 0x2C($a0)
    beq $v0, $zero, 1f
     addu $v1, $zero, $zero
    addu $v1, $v0, $zero
    lw $v0, 0x0($v1)
    sw $v0, 0x2C($a0)
    sw $zero, 0x0($v1)
1:
    jr $ra
     addu $v0, $v1, $zero

# @library 8007A1F8 __freeParam
.section .text.__freeParam, "ax", @progbits
.globl __freeParam
__freeParam:
    lui $v1, %hi(synthesizer)
    lw $v1, %lo(synthesizer)($v1)
    lw $v0, 0x2C($v1)
    sw $v0, 0x0($a0)
    jr $ra
     sw $a0, 0x2C($v1)

# @library 8007A210 _collectPVoices
.section .text._collectPVoices, "ax", @progbits
.globl _collectPVoices
_collectPVoices:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $s0, 0x14($s1)
    beq $s0, $zero, 2f
     nop
1:
    jal alUnlink
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal alLink
     addiu $a1, $s1, 0x4
    lw $s0, 0x14($s1)
    bne $s0, $zero, 1b
     nop
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007A264 _freePVoice
.section .text._freePVoice, "ax", @progbits
.globl _freePVoice
_freePVoice:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    jal alUnlink
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal alLink
     addiu $a1, $s1, 0x14
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007A2A4 _timeToSamplesNoRound
.section .text._timeToSamplesNoRound, "ax", @progbits
.globl _timeToSamplesNoRound
_timeToSamplesNoRound:
    mtc1 $a1, $f0
    nop
    cvt.s.w $f0, $f0
    lwc1 $f2, 0x44($a0)
    cvt.s.w $f2, $f2
    mul.s $f0, $f0, $f2
    lui $at, %hi(D_8009EEC0)
    ldc1 $f2, %lo(D_8009EEC0)($at)       # 1000000.0
    cvt.d.s $f0, $f0
    div.d $f0, $f0, $f2
    lui $at, %hi(D_8009EEC8)
    ldc1 $f2, %lo(D_8009EEC8)($at)       # 0.5
    add.d $f0, $f0, $f2
    cvt.s.d $f0, $f0
    trunc.w.s $f2, $f0
    mfc1 $v0, $f2
    jr $ra
     nop

# @library 8007A2EC _timeToSamples
.section .text._timeToSamples, "ax", @progbits
.globl _timeToSamples
_timeToSamples:
    mtc1 $a1, $f0
    nop
    cvt.s.w $f0, $f0
    lwc1 $f2, 0x44($a0)
    cvt.s.w $f2, $f2
    mul.s $f0, $f0, $f2
    lui $at, %hi(D_8009EED0)
    ldc1 $f2, %lo(D_8009EED0)($at)       # 1000000.0
    cvt.d.s $f0, $f0
    div.d $f0, $f0, $f2
    lui $at, %hi(D_8009EED8)
    ldc1 $f2, %lo(D_8009EED8)($at)       # 0.5
    add.d $f0, $f0, $f2
    cvt.s.d $f0, $f0
    trunc.w.s $f2, $f0
    mfc1 $v1, $f2
    li $v0, -0x10
    jr $ra
     and $v0, $v1, $v0

# @library 8007A338 __nextSampleTime
.section .text.__nextSampleTime, "ax", @progbits
.globl __nextSampleTime
__nextSampleTime:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x0($s0)
    lui $s1, 0x7FFF                      # 0x7FFFFFFF
    bne $v0, $zero, 1f
     ori $s1, $s1, 0xFFFF
    lui $a0, %hi(D_8009EEE0)
    addiu $a0, $a0, %lo(D_8009EEE0)
    lui $a1, %hi(D_8009EEE4)
    addiu $a1, $a1, %lo(D_8009EEE4)
    jal __assert
     li $a2, 0x133
1:
    sw $zero, 0x0($s2)
    lw $a0, 0x0($s0)
    beq $a0, $zero, 4f
     nop
2:
    lw $v0, 0x10($a0)
    lw $v1, 0x20($s0)
    subu $v0, $v0, $v1
    slt $v0, $v0, $s1
    beq $v0, $zero, 3f
     nop
    sw $a0, 0x0($s2)
    lw $v1, 0x10($a0)
    lw $v0, 0x20($s0)
    subu $s1, $v1, $v0
3:
    lw $a0, 0x0($a0)
    bne $a0, $zero, 2b
     nop
4:
    lw $v0, 0x0($s2)
    lw $v0, 0x10($v0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007A3E0 alSynDelete
.section .text.alSynDelete, "ax", @progbits
.globl alSynDelete
alSynDelete:
    jr $ra
     sw $zero, 0x0($a0)

# @library 8007A3F0 alSynAddPlayer
.section .text.alSynAddPlayer, "ax", @progbits
.globl alSynAddPlayer
alSynAddPlayer:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    jal osSetIntMask
     li $a0, 0x1
    lw $v1, 0x20($s1)
    sw $v1, 0x10($s0)
    lw $v1, 0x0($s1)
    addu $a0, $v0, $zero
    sw $v1, 0x0($s0)
    jal osSetIntMask
     sw $s0, 0x0($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007A440 alSynAllocVoice
.section .text.alSynAllocVoice, "ax", @progbits
.globl alSynAllocVoice
alSynAllocVoice:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lhu $v0, 0x0($a2)
    addu $s0, $a1, $zero
    sw $zero, 0x10($sp)
    sh $v0, 0x16($s0)
    lbu $v0, 0x4($a2)
    sw $zero, 0xC($s0)
    sh $v0, 0x1A($s0)
    lhu $v0, 0x2($a2)
    addu $s2, $a0, $zero
    sh $zero, 0x14($s0)
    sw $zero, 0x8($s0)
    sh $v0, 0x18($s0)
    lh $a2, 0x0($a2)
    jal _allocatePVoice
     addiu $a1, $sp, 0x10
    lw $a0, 0x10($sp)
    beq $a0, $zero, 3f
     nop
    lw $s1, 0xC($a0)
    beq $v0, $zero, 1f
     li $v0, 0x200
    lw $v1, 0x8($a0)
    sw $v0, 0xD8($a0)
    jal __allocParam
     sw $zero, 0x8($v1)
    lw $v1, 0x1C($s2)
    lw $a0, 0x10($sp)
    addu $a2, $v0, $zero
    li $v0, 0xB
    sh $v0, 0x8($a2)
    sw $zero, 0xC($a2)
    sw $v1, 0x4($a2)
    lw $v0, 0xD8($a0)
    addiu $v0, $v0, -0x40
    sw $v0, 0x10($a2)
    lw $v0, 0x8($s1)
    li $a1, 0x3
    jalr $v0
     addu $a0, $s1, $zero
    jal __allocParam
     nop
    addu $a2, $v0, $zero
    beq $a2, $zero, 2f
     addu $a0, $s1, $zero
    lw $v0, 0x10($sp)
    lw $v1, 0x1C($s2)
    lw $a1, 0xD8($v0)
    li $v0, 0xF
    sh $v0, 0x8($a2)
    sw $zero, 0x0($a2)
    addu $v1, $v1, $a1
    sw $v1, 0x4($a2)
    lw $v0, 0x8($a0)
    jalr $v0
     li $a1, 0x3
    j 2f
     nop
1:
    sw $zero, 0xD8($a0)
2:
    lw $v0, 0x10($sp)
    sw $s0, 0x8($v0)
    sw $v0, 0x8($s0)
3:
    lw $v0, 0x10($sp)
    sltu $v0, $zero, $v0
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 8007A568 _allocatePVoice
.section .text._allocatePVoice, "ax", @progbits
.globl _allocatePVoice
_allocatePVoice:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $s0, 0x14($s1)
    bne $s0, $zero, 1f
     addu $s2, $zero, $zero
    lw $s0, 0x4($s1)
    beq $s0, $zero, 2f
     nop
1:
    sw $s0, 0x0($a1)
    jal alUnlink
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal alLink
     addiu $a1, $s1, 0xC
    j 5f
     addu $v0, $s2, $zero
2:
    lw $s0, 0xC($s1)
    beq $s0, $zero, 5f
     addu $v0, $s2, $zero
3:
    lw $v0, 0x8($s0)
    lh $v1, 0x16($v0)
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    bne $v0, $zero, 4f
     nop
    lw $v0, 0xD8($s0)
    bne $v0, $zero, 4f
     nop
    sw $s0, 0x0($a1)
    lw $v0, 0x8($s0)
    li $s2, 0x1
    lhu $a2, 0x16($v0)
4:
    lw $s0, 0x0($s0)
    bne $s0, $zero, 3b
     addu $v0, $s2, $zero
5:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007A620 alSynStopVoice
.section .text.alSynStopVoice, "ax", @progbits
.globl alSynStopVoice
alSynStopVoice:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x8($s0)
    beq $v0, $zero, 1f
     addu $s1, $a0, $zero
    jal __allocParam
     nop
    addu $a2, $v0, $zero
    beq $a2, $zero, 1f
     nop
    lw $v0, 0x8($s0)
    lw $v1, 0x1C($s1)
    lw $a0, 0xD8($v0)
    li $v0, 0xF
    sh $v0, 0x8($a2)
    sw $zero, 0x0($a2)
    addu $v1, $v1, $a0
    sw $v1, 0x4($a2)
    lw $v0, 0x8($s0)
    lw $a0, 0xC($v0)
    lw $v0, 0x8($a0)
    jalr $v0
     li $a1, 0x3
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007A6A0 alSynStartVoice
.section .text.alSynStartVoice, "ax", @progbits
.globl alSynStartVoice
alSynStartVoice:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x8($s0)
    addu $s1, $a0, $zero
    beq $v0, $zero, 1f
     addu $s2, $a2, $zero
    jal __allocParam
     nop
    addu $a2, $v0, $zero
    beq $a2, $zero, 1f
     nop
    lw $v0, 0x8($s0)
    lw $v1, 0x1C($s1)
    lw $a0, 0xD8($v0)
    li $v0, 0xE
    sh $v0, 0x8($a2)
    sw $s2, 0xC($a2)
    sw $zero, 0x0($a2)
    addu $v1, $v1, $a0
    sw $v1, 0x4($a2)
    lhu $v0, 0x1A($s0)
    sh $v0, 0xA($a2)
    lw $v0, 0x8($s0)
    lw $a0, 0xC($v0)
    lw $v0, 0x8($a0)
    jalr $v0
     li $a1, 0x3
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007A740 alSynSetPitch
.section .text.alSynSetPitch, "ax", @progbits
.globl alSynSetPitch
alSynSetPitch:
    addiu $sp, $sp, -0x28
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    sdc1 $f20, 0x20($sp)
    lw $v0, 0x8($s0)
    mtc1 $a2, $f20
    nop
    beq $v0, $zero, 1f
     addu $s1, $a0, $zero
    jal __allocParam
     nop
    addu $a2, $v0, $zero
    beq $a2, $zero, 1f
     nop
    lw $v0, 0x8($s0)
    lw $v1, 0x1C($s1)
    lw $a0, 0xD8($v0)
    li $v0, 0x7
    sh $v0, 0x8($a2)
    swc1 $f20, 0xC($a2)
    sw $zero, 0x0($a2)
    addu $v1, $v1, $a0
    sw $v1, 0x4($a2)
    lw $v0, 0x8($s0)
    lw $a0, 0xC($v0)
    lw $v0, 0x8($a0)
    jalr $v0
     li $a1, 0x3
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    ldc1 $f20, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 8007A7D0 alSynSetVol
.section .text.alSynSetVol, "ax", @progbits
.globl alSynSetVol
alSynSetVol:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $ra, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x8($s1)
    addu $s4, $a2, $zero
    beq $v0, $zero, 1f
     addu $s3, $a3, $zero
    jal __allocParam
     nop
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addu $a0, $s2, $zero
    lw $v0, 0x8($s1)
    lw $v1, 0x1C($a0)
    lw $a2, 0xD8($v0)
    addu $a1, $s3, $zero
    li $v0, 0xB
    sh $v0, 0x8($s0)
    sll $v0, $s4, 16
    sra $v0, $v0, 16
    sw $v0, 0xC($s0)
    addu $v1, $v1, $a2
    jal _timeToSamples
     sw $v1, 0x4($s0)
    sw $v0, 0x10($s0)
    sw $zero, 0x0($s0)
    lw $v0, 0x8($s1)
    lw $a0, 0xC($v0)
    lw $v0, 0x8($a0)
    li $a1, 0x3
    jalr $v0
     addu $a2, $s0, $zero
1:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 8007A890 alSynSetFXMix
.section .text.alSynSetFXMix, "ax", @progbits
.globl alSynSetFXMix
alSynSetFXMix:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x8($s0)
    addu $s1, $a0, $zero
    beq $v0, $zero, 1f
     addu $s2, $a2, $zero
    jal __allocParam
     nop
    addu $a2, $v0, $zero
    beq $a2, $zero, 1f
     nop
    lw $v0, 0x8($s0)
    lw $v1, 0x1C($s1)
    lw $a0, 0xD8($v0)
    li $v0, 0x10
    sh $v0, 0x8($a2)
    andi $v0, $s2, 0xFF
    sw $v0, 0xC($a2)
    sw $zero, 0x0($a2)
    addu $v1, $v1, $a0
    sw $v1, 0x4($a2)
    lw $v0, 0x8($s0)
    lw $a0, 0xC($v0)
    lw $v0, 0x8($a0)
    jalr $v0
     li $a1, 0x3
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007A920 alSynSetPan
.section .text.alSynSetPan, "ax", @progbits
.globl alSynSetPan
alSynSetPan:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x8($s0)
    addu $s1, $a0, $zero
    beq $v0, $zero, 1f
     addu $s2, $a2, $zero
    jal __allocParam
     nop
    addu $a2, $v0, $zero
    beq $a2, $zero, 1f
     nop
    lw $v0, 0x8($s0)
    lw $v1, 0x1C($s1)
    lw $a0, 0xD8($v0)
    li $v0, 0xC
    sh $v0, 0x8($a2)
    andi $v0, $s2, 0xFF
    sw $v0, 0xC($a2)
    sw $zero, 0x0($a2)
    addu $v1, $v1, $a0
    sw $v1, 0x4($a2)
    lw $v0, 0x8($s0)
    lw $a0, 0xC($v0)
    lw $v0, 0x8($a0)
    jalr $v0
     li $a1, 0x3
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007A9B0 alSynAllocFX
.section .text.alSynAllocFX, "ax", @progbits
.globl alSynAllocFX
alSynAllocFX:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sll $v0, $a1, 16
    addu $a1, $a2, $zero
    addu $a2, $a3, $zero
    sra $v0, $v0, 16
    sw $s0, 0x10($sp)
    sll $s0, $v0, 2
    addu $s0, $s0, $v0
    sll $s0, $s0, 2
    sw $ra, 0x18($sp)
    lw $a0, 0x34($s1)
    subu $s0, $s0, $v0
    sll $s0, $s0, 2
    addu $a0, $a0, $s0
    jal alFxNew
     addiu $a0, $a0, 0x20
    lw $a2, 0x34($s1)
    li $a1, 0x1
    addu $a2, $a2, $s0
    jal alFxParam
     addiu $a0, $a2, 0x20
    lw $a2, 0x34($s1)
    lw $a0, 0x30($s1)
    li $a1, 0x2
    addu $a2, $a2, $s0
    jal alMainBusParam
     addiu $a2, $a2, 0x20
    lw $v0, 0x34($s1)
    addu $v0, $v0, $s0
    addiu $v0, $v0, 0x20
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
