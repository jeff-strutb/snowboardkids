# The echo behind the sounds. Nintendo's library builds one echo for good;
# here the memory is taken once, large enough for any of the game's echoes, and
# the values of another one can be put in at any time.

.set noreorder
.set noat
.set nomacro

# @routine 80074B1C EchoConnect
# WHAT IT DOES: Puts the echo between the echo bus and the main bus.
# HOW: Builds it in the bus's own record and connects both sides. Notes the synthesizer for later changes of the echo.
# Entry: the synthesizer, which bus, what was asked of it, the audio heap. Exit: the echo.
.section .text.EchoConnect, "ax", @progbits
.globl EchoConnect
EchoConnect:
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
    lui $at, %hi(echo_owner)
    sw $s1, %lo(echo_owner)($at)
    lw $a0, 0x34($s1)
    subu $s0, $s0, $v0
    sll $s0, $s0, 2
    addu $a0, $a0, $s0
    jal EchoBuild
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

# @routine 80074BB8 EchoBuild
# WHAT IT DOES: Builds the echo.
# HOW: Takes taps and a delay line for the largest of the game's echoes, and one resampler and one lowpass with their states. Then puts the
#   asked echo's values in.
# Entry: the echo, what was asked of the synthesizer, the audio heap. Exit: nothing.
.section .text.EchoBuild, "ax", @progbits
.globl EchoBuild
EchoBuild:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $s2, 0x20($sp)
    addu $s2, $a1, $zero
    sw $s1, 0x1C($sp)
    addu $s1, $a2, $zero
    addu $a1, $zero, $zero
    lui $a2, %hi(alFxParam)
    addiu $a2, $a2, %lo(alFxParam)
    sw $ra, 0x24($sp)
    jal alFilterNew
     li $a3, 0x5
    lui $v0, %hi(alFxPull)
    addiu $v0, $v0, %lo(alFxPull)
    sw $v0, 0x4($s0)
    lui $v0, %hi(alFxParamHdl)
    addiu $v0, $v0, %lo(alFxParamHdl)
    jal EchoMostTaps
     sw $v0, 0x28($s0)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s1, $zero
    addu $a3, $v0, $zero
    li $v0, 0x28
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    lui $at, %hi(echo_memory)
    jal EchoLongestLine
     sw $v0, %lo(echo_memory)($at)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s1, $zero
    addu $a3, $v0, $zero
    li $v0, 0x2
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s1, $zero
    li $a3, 0x1
    lui $at, %hi(echo_memory+0x4)
    sw $v0, %lo(echo_memory+0x4)($at)
    li $v0, 0x34
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s1, $zero
    li $a3, 0x1
    lui $at, %hi(echo_parts)
    sw $v0, %lo(echo_parts)($at)
    li $v0, 0x20
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s1, $zero
    li $a3, 0x1
    lui $at, %hi(echo_parts+0x4)
    sw $v0, %lo(echo_parts+0x4)($at)
    li $v0, 0x30
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $s1, $zero
    li $a3, 0x1
    lui $at, %hi(echo_parts+0x8)
    sw $v0, %lo(echo_parts+0x8)($at)
    li $v0, 0x8
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    lui $at, %hi(echo_parts+0xC)
    sw $v0, %lo(echo_parts+0xC)($at)
    jal EchoSetValues
     lw $a0, 0x20($s2)
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80074D04 EchoSetValues
# WHAT IT DOES: Gives the echo other values.
# HOW: Clears the delay line and fills the taps in from the values, eight for each. A tap with a chorus gets the resampler, one with a
#   lowpass the lowpass; there is only one of each, so an echo may use each once. The chorus depth is in hundredths of a cent.
# Entry: the values. Exit: nothing.
.section .text.EchoSetValues, "ax", @progbits
.globl EchoSetValues
EchoSetValues:
    lui $v0, %hi(echo_owner)
    lw $v0, %lo(echo_owner)($v0)
    addiu $sp, $sp, -0x30
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $v1, 0x34($v0)
    lw $v0, 0x0($s1)
    sb $v0, 0x44($v1)
    lw $v0, 0x4($s1)
    sw $v0, 0x3C($v1)
    lui $v0, %hi(echo_memory)
    lw $v0, %lo(echo_memory)($v0)
    lw $a0, 0x3C($v1)
    li $s0, 0x2
    sw $v0, 0x40($v1)
    lui $v0, %hi(echo_memory+0x4)
    lw $v0, %lo(echo_memory+0x4)($v0)
    addu $s2, $zero, $zero
    addiu $s3, $v1, 0x20
    sw $v0, 0x34($v1)
    beq $a0, $zero, 2f
     sw $v0, 0x38($v1)
1:
    lw $v1, 0x14($s3)
    andi $v0, $s2, 0xFFFF
    sll $v0, $v0, 1
    addu $v0, $v0, $v1
    sh $zero, 0x0($v0)
    lw $v1, 0x1C($s3)
    addiu $s2, $s2, 0x1
    andi $v0, $s2, 0xFFFF
    sltu $v0, $v0, $v1
    bne $v0, $zero, 1b
     nop
2:
    lbu $v0, 0x24($s3)
    beq $v0, $zero, 9f
     addu $s2, $zero, $zero
    lui $s4, %hi(echo_parts)
    addiu $s4, $s4, %lo(echo_parts)
    addiu $s5, $s4, 0x8
    andi $v0, $s2, 0xFFFF
3:
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    lw $a1, 0x20($s3)
    addu $a0, $s0, $zero
    andi $v0, $a0, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    lw $v0, 0x0($v0)
    sll $v1, $v1, 3
    addiu $a2, $a0, 0x1
    addu $a1, $a1, $v1
    sw $v0, 0x0($a1)
    andi $v0, $a2, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    lw $v1, 0x0($v0)
    addiu $v0, $a2, 0x1
    andi $v0, $v0, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    sw $v1, 0x4($a1)
    lw $v1, 0x0($v0)
    addiu $v0, $a2, 0x2
    andi $v0, $v0, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    sh $v1, 0xA($a1)
    lw $v1, 0x0($v0)
    addiu $v0, $a2, 0x3
    andi $v0, $v0, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    sh $v1, 0x8($a1)
    lw $v0, 0x0($v0)
    addiu $s0, $a2, 0x4
    sh $v0, 0xC($a1)
    andi $v0, $s0, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    lw $v0, 0x0($v0)
    beq $v0, $zero, 5f
     addu $v0, $s0, $zero
    andi $v0, $v0, 0xFFFF
    sll $v0, $v0, 2
    lui $at, 0x447A                      # 1000f
    mtc1 $at, $f0
    addu $v0, $v0, $s1
    lwc1 $f2, 0x0($v0)
    cvt.s.w $f2, $f2
    div.s $f2, $f2, $f0
    lui $v0, %hi(echo_owner)
    lw $v0, %lo(echo_owner)($v0)
    cvt.d.s $f2, $f2
    add.d $f2, $f2, $f2
    lwc1 $f0, 0x44($v0)
    cvt.d.w $f0, $f0
    div.d $f2, $f2, $f0
    lw $a0, 0x4($a1)
    lw $v1, 0x0($a1)
    addiu $s0, $a2, 0x6
    addiu $v0, $a2, 0x5
    subu $a0, $a0, $v1
    mtc1 $a0, $f4
    nop
    cvt.d.w $f4, $f4
    andi $v0, $v0, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    cvt.s.d $f2, $f2
    swc1 $f2, 0x10($a1)
    lui $at, %hi(D_8009EB40)
    ldc1 $f2, %lo(D_8009EB40)($at)       # 173123.404906676
    lwc1 $f0, 0x0($v0)
    cvt.s.w $f0, $f0
    cvt.d.s $f0, $f0
    bgez $a0, 4f
     div.d $f2, $f0, $f2
    lui $at, %hi(D_8009EB48)
    ldc1 $f0, %lo(D_8009EB48)($at)       # 4294967296.0
    add.d $f4, $f4, $f0
4:
    nop
    mul.d $f0, $f2, $f4
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f2
    sw $zero, 0x18($a1)
    swc1 $f2, 0x14($a1)
    cvt.s.d $f0, $f0
    swc1 $f0, 0x1C($a1)
    lw $v1, 0x0($s4)
    sw $v1, 0x24($a1)
    lw $v0, 0x4($s4)
    sw $v0, 0x14($v1)
    lw $v0, 0x24($a1)
    sw $zero, 0x20($v0)
    lw $v1, 0x24($a1)
    li $v0, 0x1
    j 6f
     sw $v0, 0x24($v1)
5:
    sw $zero, 0x24($a1)
    addiu $s0, $a2, 0x6
6:
    andi $v0, $s0, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    lw $v0, 0x0($v0)
    beql $v0, $zero, 7f
     sw $zero, 0x20($a1)
    lw $v1, 0x0($s5)
    sw $v1, 0x20($a1)
    lw $v0, 0x4($s5)
    sw $v0, 0x28($v1)
    lw $v1, 0x20($a1)
    addu $v0, $s0, $zero
    andi $v0, $v0, 0xFFFF
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    lw $v0, 0x0($v0)
    sh $v0, 0x0($v1)
    lw $a0, 0x20($a1)
    jal init_lpfilter
     addiu $s0, $s0, 0x1
    j 8f
     nop
7:
    addiu $s0, $s0, 0x1
8:
    lbu $v1, 0x24($s3)
    addiu $s2, $s2, 0x1
    andi $v0, $s2, 0xFFFF
    sltu $v0, $v0, $v1
    bne $v0, $zero, 3b
     andi $v0, $s2, 0xFFFF
9:
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80074FE4 EchoAskFirst
# WHAT IT DOES: Asks the synthesizer for the game's first echo.
# HOW: Sets the kind to values of one's own and gives them.
# Entry: what is asked of the synthesizer. Exit: nothing.
.section .text.EchoAskFirst, "ax", @progbits
.globl EchoAskFirst
EchoAskFirst:
    li $v0, 0x6
    sb $v0, 0x1C($a0)
    lui $v0, %hi(echo_first)
    addiu $v0, $v0, %lo(echo_first)
    jr $ra
     sw $v0, 0x20($a0)

# @routine 80074FFC EchoMostTaps
# WHAT IT DOES: Finds how many taps the game's echoes need at most.
# HOW: Goes through all of them.
# Entry: nothing. Exit: the count.
.section .text.EchoMostTaps, "ax", @progbits
.globl EchoMostTaps
EchoMostTaps:
    lui $v1, %hi(echo_table)
    addiu $v1, $v1, %lo(echo_table)
    lw $v0, 0x0($v1)
    beq $v0, $zero, 3f
     addu $a1, $zero, $zero
    addu $a0, $v1, $zero
1:
    lw $v0, 0x0($a0)
    lw $v1, 0x0($v0)
    slt $v0, $a1, $v1
    bnel $v0, $zero, 2f
     addu $a1, $v1, $zero
2:
    addiu $a0, $a0, 0x4
    lw $v0, 0x0($a0)
    bne $v0, $zero, 1b
     nop
3:
    jr $ra
     addu $v0, $a1, $zero

# @routine 80075040 EchoLongestLine
# WHAT IT DOES: Finds how long a delay line the game's echoes need at most.
# HOW: Goes through all of them.
# Entry: nothing. Exit: the length in samples.
.section .text.EchoLongestLine, "ax", @progbits
.globl EchoLongestLine
EchoLongestLine:
    lui $v1, %hi(echo_table)
    addiu $v1, $v1, %lo(echo_table)
    lw $v0, 0x0($v1)
    beq $v0, $zero, 3f
     addu $a1, $zero, $zero
    addu $a0, $v1, $zero
1:
    lw $v0, 0x0($a0)
    lw $v1, 0x4($v0)
    slt $v0, $a1, $v1
    bnel $v0, $zero, 2f
     addu $a1, $v1, $zero
2:
    addiu $a0, $a0, 0x4
    lw $v0, 0x0($a0)
    bne $v0, $zero, 1b
     nop
3:
    jr $ra
     addu $v0, $a1, $zero

# @routine 80075084 EchoChange
# WHAT IT DOES: Changes the echo.
# HOW: Puts the values of another one in and connects the echo bus again.
# Entry: the echo's number. Exit: 0, or 1 when there is no such echo.
.section .text.EchoChange, "ax", @progbits
.globl EchoChange
EchoChange:
    lui $v0, %hi(echo_count)
    lw $v0, %lo(echo_count)($v0)
    addiu $sp, $sp, -0x18
    slt $v0, $a0, $v0
    beq $v0, $zero, 1f
     sw $ra, 0x10($sp)
    sll $v0, $a0, 2
    lui $a0, %hi(echo_table)
    addu $a0, $a0, $v0
    jal EchoSetValues
     lw $a0, %lo(echo_table)($a0)
    lui $v0, %hi(echo_owner)
    lw $v0, %lo(echo_owner)($v0)
    lw $a2, 0x34($v0)
    li $a1, 0x1
    jal alFxParam
     addiu $a0, $a2, 0x20
    j 2f
     addu $v0, $zero, $zero
1:
    li $v0, 0x1
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
