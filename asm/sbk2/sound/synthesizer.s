# Setting up the synthesizer: the voices, the buses they are mixed on and the
# list of changes waiting for them. It is Nintendo's own set-up with one thing
# added, the game's choice of echo.

.set noreorder
.set noat
.set nomacro

# @routine 80074800 SynthesizerStart
# WHAT IT DOES: Makes the game's one synthesizer.
# HOW: Only the first call does anything: it notes where the synthesizer is, sets the echo in the request and builds it.
# Entry: room for the synthesizer, what is asked of it. Exit: nothing.
.section .text.SynthesizerStart, "ax", @progbits
.globl SynthesizerStart
SynthesizerStart:
    lui $v0, %hi(synthesizer)
    lw $v0, %lo(synthesizer)($v0)
    addiu $sp, $sp, -0x18
    addu $v1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    bne $v0, $zero, 1f
     sw $ra, 0x14($sp)
    lui $at, %hi(synthesizer)
    sw $v1, %lo(synthesizer)($at)
    jal EchoAskFirst
     addu $a0, $s0, $zero
    lui $a0, %hi(synthesizer)
    lw $a0, %lo(synthesizer)($a0)
    jal SynthesizerBuild
     addu $a1, $s0, $zero
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80074850 SynthesizerBuild
# WHAT IT DOES: Builds a synthesizer.
# HOW: Takes everything from the audio heap: the output, the echo bus and the main bus, then the voices, each a chain of
#   decoder, resampler and mixer that feeds the echo bus, then the free changes. With an echo the main bus is fed by it, without one by the echo bus.
# Entry: the synthesizer, what is asked of it. Exit: nothing.
.section .text.SynthesizerBuild, "ax", @progbits
.globl SynthesizerBuild
SynthesizerBuild:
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
    jal EchoConnect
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
