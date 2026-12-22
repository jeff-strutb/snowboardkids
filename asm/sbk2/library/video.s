# The video interface and its manager.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 800768A0 osVirtualToPhysical
.section .text.osVirtualToPhysical, "ax", @progbits
.globl osVirtualToPhysical
osVirtualToPhysical:
    addiu $sp, $sp, -0x18
    lui $v1, 0x1FFF                      # 0x1FFFFFFF
    ori $v1, $v1, 0xFFFF
    lui $v0, 0x8000                      # 0x80000000
    subu $v0, $a0, $v0
    sltu $v0, $v1, $v0
    beq $v0, $zero, 1f
     sw $ra, 0x10($sp)
    lui $v0, 0x6000                      # 0x60000000
    addu $v0, $a0, $v0
    sltu $v0, $v1, $v0
    beq $v0, $zero, 2f
     and $v0, $a0, $v1
    jal __osProbeTLB
     nop
    j 2f
     nop
1:
    and $v0, $a0, $v1
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007ADB0 osViGetCurrentFramebuffer
.section .text.osViGetCurrentFramebuffer, "ax", @progbits
.globl osViGetCurrentFramebuffer
osViGetCurrentFramebuffer:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal __osDisableInt
     sw $s0, 0x10($sp)
    lui $v1, %hi(D_8009D0B0)
    lw $v1, %lo(D_8009D0B0)($v1)
    lw $s0, 0x4($v1)
    jal __osRestoreInt
     addu $a0, $v0, $zero
    addu $v0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007ADF0 osViGetNextFramebuffer
.section .text.osViGetNextFramebuffer, "ax", @progbits
.globl osViGetNextFramebuffer
osViGetNextFramebuffer:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal __osDisableInt
     sw $s0, 0x10($sp)
    lui $v1, %hi(D_8009D0B4)
    lw $v1, %lo(D_8009D0B4)($v1)
    lw $s0, 0x4($v1)
    jal __osRestoreInt
     addu $a0, $v0, $zero
    addu $v0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007AE30 osViSetEvent
.section .text.osViSetEvent, "ax", @progbits
.globl osViSetEvent
osViSetEvent:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s2, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal __osDisableInt
     addu $s2, $a2, $zero
    lui $v1, %hi(D_8009D0B4)
    lw $v1, %lo(D_8009D0B4)($v1)
    addu $a0, $v0, $zero
    sw $s0, 0x10($v1)
    sw $s1, 0x14($v1)
    jal __osRestoreInt
     sh $s2, 0x2($v1)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @library 8007AE90 osViSetMode
.section .text.osViSetMode, "ax", @progbits
.globl osViSetMode
osViSetMode:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal __osDisableInt
     addu $s0, $a0, $zero
    lui $a0, %hi(D_8009D0B4)
    lw $a0, %lo(D_8009D0B4)($a0)
    sw $s0, 0x8($a0)
    lw $a1, 0x8($a0)
    li $v1, 0x1
    sh $v1, 0x0($a0)
    lw $v1, 0x4($a1)
    sw $v1, 0xC($a0)
    jal __osRestoreInt
     addu $a0, $v0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007AEE0 osViSwapBuffer
.section .text.osViSwapBuffer, "ax", @progbits
.globl osViSwapBuffer
osViSwapBuffer:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal __osDisableInt
     addu $s0, $a0, $zero
    lui $a0, %hi(D_8009D0B4)
    lw $a0, %lo(D_8009D0B4)($a0)
    lhu $v1, 0x0($a0)
    sw $s0, 0x4($a0)
    ori $v1, $v1, 0x10
    sh $v1, 0x0($a0)
    jal __osRestoreInt
     addu $a0, $v0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007AF30 osViBlack
.section .text.osViBlack, "ax", @progbits
.globl osViBlack
osViBlack:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal __osDisableInt
     addu $s0, $a0, $zero
    andi $s0, $s0, 0xFF
    beq $s0, $zero, 1f
     addu $a0, $v0, $zero
    lui $v1, %hi(D_8009D0B4)
    lw $v1, %lo(D_8009D0B4)($v1)
    lhu $v0, 0x0($v1)
    j 2f
     ori $v0, $v0, 0x20
1:
    lui $v1, %hi(D_8009D0B4)
    lw $v1, %lo(D_8009D0B4)($v1)
    lhu $v0, 0x0($v1)
    andi $v0, $v0, 0xFFDF
2:
    jal __osRestoreInt
     sh $v0, 0x0($v1)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007DE70 osCreateViManager
.section .text.osCreateViManager, "ax", @progbits
.globl osCreateViManager
osCreateViManager:
    addiu $sp, $sp, -0x30
    sw $s4, 0x28($sp)
    lui $s4, %hi(D_8009BE50)
    addiu $s4, $s4, %lo(D_8009BE50)
    sw $ra, 0x2C($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $v0, 0x0($s4)
    bne $v0, $zero, 2f
     addu $s1, $a0, $zero
    jal __osTimerServicesInit
     li $s2, -0x1
    lui $s3, %hi(D_800A8A00)
    addiu $s3, $s3, %lo(D_800A8A00)
    addu $a0, $s3, $zero
    lui $a1, %hi(D_800A8A18)
    addiu $a1, $a1, %lo(D_800A8A18)
    lui $at, %hi(D_8009BE6C)
    sw $zero, %lo(D_8009BE6C)($at)
    jal osCreateMesgQueue
     li $a2, 0x5
    li $a0, 0x7
    lui $a2, %hi(D_800A8A30)
    addiu $a2, $a2, %lo(D_800A8A30)
    li $v0, 0xD
    lui $s0, %hi(D_800A8A48)
    addiu $s0, $s0, %lo(D_800A8A48)
    sh $v0, 0x0($a2)
    li $v0, 0xE
    lui $at, %hi(D_800A8A32)
    sb $zero, %lo(D_800A8A32)($at)
    lui $at, %hi(D_800A8A34)
    sw $zero, %lo(D_800A8A34)($at)
    sh $v0, 0x0($s0)
    lui $at, %hi(D_800A8A4A)
    sb $zero, %lo(D_800A8A4A)($at)
    lui $at, %hi(D_800A8A4C)
    sw $zero, %lo(D_800A8A4C)($at)
    jal osSetEventMesg
     addu $a1, $s3, $zero
    li $a0, 0x3
    addu $a1, $s3, $zero
    jal osSetEventMesg
     addu $a2, $s0, $zero
    jal osGetThreadPri
     addu $a0, $zero, $zero
    addu $v1, $v0, $zero
    slt $v0, $v1, $s1
    beq $v0, $zero, 1f
     nop
    addu $s2, $v1, $zero
    addu $a0, $zero, $zero
    jal osSetThreadPri
     addu $a1, $s1, $zero
1:
    jal __osDisableInt
     nop
    lui $s0, %hi(D_800A7848)
    addiu $s0, $s0, %lo(D_800A7848)
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    lui $a2, %hi(viMgrMain)
    addiu $a2, $a2, %lo(viMgrMain)
    li $v1, 0x1
    sw $v1, 0x0($s4)
    lui $v1, %hi(D_800A8A00)
    addiu $v1, $v1, %lo(D_800A8A00)
    sw $s1, 0x14($sp)
    addu $s1, $v0, $zero
    addu $a3, $s4, $zero
    lui $at, %hi(D_8009BE54)
    sw $s0, %lo(D_8009BE54)($at)
    lui $at, %hi(D_8009BE58)
    sw $s3, %lo(D_8009BE58)($at)
    lui $at, %hi(D_8009BE5C)
    sw $s3, %lo(D_8009BE5C)($at)
    lui $at, %hi(D_8009BE60)
    sw $zero, %lo(D_8009BE60)($at)
    lui $at, %hi(D_8009BE64)
    sw $zero, %lo(D_8009BE64)($at)
    lui $at, %hi(D_8009BE68)
    sw $zero, %lo(D_8009BE68)($at)
    jal osCreateThread
     sw $v1, 0x10($sp)
    jal __osViInit
     nop
    jal osStartThread
     addu $a0, $s0, $zero
    jal __osRestoreInt
     addu $a0, $s1, $zero
    li $v0, -0x1
    beq $s2, $v0, 2f
     addu $a0, $zero, $zero
    jal osSetThreadPri
     addu $a1, $s2, $zero
2:
    lw $ra, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @library 8007E010 viMgrMain
.section .text.viMgrMain, "ax", @progbits
.globl viMgrMain
viMgrMain:
    addiu $sp, $sp, -0x30
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal __osViGetCurrentContext
     sw $zero, 0x10($sp)
    lhu $v0, 0x2($v0)
    lui $at, %hi(D_800A7840)
    sh $v0, %lo(D_800A7840)($at)
    bne $v0, $zero, 1f
     addu $s1, $zero, $zero
    li $v0, 0x1
    lui $at, %hi(D_800A7840)
    sh $v0, %lo(D_800A7840)($at)
1:
    addu $s2, $s0, $zero
    li $s4, 0xD
    li $s3, 0xE
2:
    lw $a0, 0xC($s2)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x10($sp)
    lhu $v0, 0x0($v0)
    beq $v0, $s4, 3f
     nop
    beq $v0, $s3, 7f
     nop
    j 2b
     nop
3:
    jal __osViSwapContext
     nop
    lui $v0, %hi(D_800A7840)
    lhu $v0, %lo(D_800A7840)($v0)
    addiu $v0, $v0, -0x1
    lui $at, %hi(D_800A7840)
    sh $v0, %lo(D_800A7840)($at)
    andi $v0, $v0, 0xFFFF
    bne $v0, $zero, 5f
     nop
    jal __osViGetCurrentContext
     nop
    lw $a0, 0x10($v0)
    beq $a0, $zero, 4f
     addu $s0, $v0, $zero
    lw $a1, 0x14($s0)
    jal osSendMesg
     addu $a2, $zero, $zero
4:
    lhu $v0, 0x2($s0)
    lui $at, %hi(D_800A7840)
    sh $v0, %lo(D_800A7840)($at)
5:
    lui $v0, %hi(D_800AB04C)
    lw $v0, %lo(D_800AB04C)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(D_800AB04C)
    beq $s1, $zero, 6f
     sw $v0, %lo(D_800AB04C)($at)
    jal osGetCount
     addu $s1, $zero, $zero
    addu $s0, $v0, $zero
    addu $v1, $s0, $zero
    addu $v0, $zero, $zero
    lui $at, %hi(D_800AB0A0)
    sw $v0, %lo(D_800AB0A0)($at)
    lui $at, %hi(D_800AB0A4)
    sw $v1, %lo(D_800AB0A4)($at)
6:
    lui $s0, %hi(D_800A8A9C)
    jal osGetCount
     lw $s0, %lo(D_800A8A9C)($s0)
    lui $at, %hi(D_800A8A9C)
    sw $v0, %lo(D_800A8A9C)($at)
    subu $s0, $v0, $s0
    lui $v0, %hi(D_800AB0A0)
    lw $v0, %lo(D_800AB0A0)($v0)
    lui $v1, %hi(D_800AB0A4)
    lw $v1, %lo(D_800AB0A4)($v1)
    addu $a1, $s0, $zero
    addu $a0, $zero, $zero
    addu $v1, $v1, $a1
    sltu $a2, $v1, $a1
    addu $v0, $v0, $a0
    addu $v0, $v0, $a2
    lui $at, %hi(D_800AB0A0)
    sw $v0, %lo(D_800AB0A0)($at)
    lui $at, %hi(D_800AB0A4)
    j 2b
     sw $v1, %lo(D_800AB0A4)($at)
7:
    jal __osTimerInterrupt
     nop
    j 2b
     nop
    lw $ra, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @library 8007E1B0 osViSetSpecialFeatures
.section .text.osViSetSpecialFeatures, "ax", @progbits
.globl osViSetSpecialFeatures
osViSetSpecialFeatures:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal __osDisableInt
     addu $s0, $a0, $zero
    addu $a2, $v0, $zero
    andi $v0, $s0, 0x1
    beq $v0, $zero, 1f
     andi $v0, $s0, 0x2
    lui $v1, %hi(D_8009D0B4)
    lw $v1, %lo(D_8009D0B4)($v1)
    lw $v0, 0xC($v1)
    ori $v0, $v0, 0x8
    sw $v0, 0xC($v1)
    andi $v0, $s0, 0x2
1:
    beq $v0, $zero, 2f
     li $a0, -0x9
    lui $v0, %hi(D_8009D0B4)
    lw $v0, %lo(D_8009D0B4)($v0)
    lw $v1, 0xC($v0)
    and $v1, $v1, $a0
    sw $v1, 0xC($v0)
2:
    andi $v0, $s0, 0x4
    beq $v0, $zero, 3f
     andi $v0, $s0, 0x8
    lui $v1, %hi(D_8009D0B4)
    lw $v1, %lo(D_8009D0B4)($v1)
    lw $v0, 0xC($v1)
    ori $v0, $v0, 0x4
    sw $v0, 0xC($v1)
    andi $v0, $s0, 0x8
3:
    beq $v0, $zero, 4f
     li $a0, -0x5
    lui $v0, %hi(D_8009D0B4)
    lw $v0, %lo(D_8009D0B4)($v0)
    lw $v1, 0xC($v0)
    and $v1, $v1, $a0
    sw $v1, 0xC($v0)
4:
    andi $v0, $s0, 0x10
    beq $v0, $zero, 5f
     andi $v0, $s0, 0x20
    lui $v1, %hi(D_8009D0B4)
    lw $v1, %lo(D_8009D0B4)($v1)
    lw $v0, 0xC($v1)
    ori $v0, $v0, 0x10
    sw $v0, 0xC($v1)
    andi $v0, $s0, 0x20
5:
    beq $v0, $zero, 6f
     li $a0, -0x11
    lui $v0, %hi(D_8009D0B4)
    lw $v0, %lo(D_8009D0B4)($v0)
    lw $v1, 0xC($v0)
    and $v1, $v1, $a0
    sw $v1, 0xC($v0)
6:
    andi $v0, $s0, 0x40
    beq $v0, $zero, 7f
     lui $v1, 0x1                         # 0x00010000
    lui $a0, %hi(D_8009D0B4)
    lw $a0, %lo(D_8009D0B4)($a0)
    lw $v0, 0xC($a0)
    or $v0, $v0, $v1
    li $v1, -0x301
    and $v0, $v0, $v1
    sw $v0, 0xC($a0)
7:
    andi $v0, $s0, 0x80
    beq $v0, $zero, 8f
     lui $v0, 0xFFFE                      # 0xFFFEFFFF
    lui $a0, %hi(D_8009D0B4)
    lw $a0, %lo(D_8009D0B4)($a0)
    lw $v1, 0xC($a0)
    lw $a1, 0x8($a0)
    ori $v0, $v0, 0xFFFF
    and $v1, $v1, $v0
    sw $v1, 0xC($a0)
    lw $v0, 0x4($a1)
    andi $v0, $v0, 0x300
    or $v1, $v1, $v0
    sw $v1, 0xC($a0)
8:
    lui $v1, %hi(D_8009D0B4)
    lw $v1, %lo(D_8009D0B4)($v1)
    lhu $v0, 0x0($v1)
    addu $a0, $a2, $zero
    ori $v0, $v0, 0x8
    jal __osRestoreInt
     sh $v0, 0x0($v1)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007E320 __osViSwapContext
.section .text.__osViSwapContext, "ax", @progbits
.globl __osViSwapContext
__osViSwapContext:
    addiu $sp, $sp, -0x28
    sw $s0, 0x10($sp)
    lui $s0, %hi(D_8009D0B4)
    lw $s0, %lo(D_8009D0B4)($s0)
    lui $v0, 0xA440                      # 0xA4400010
    ori $v0, $v0, 0x10
    sw $ra, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x0($v0)
    lw $a0, 0x4($s0)
    lw $s2, 0x8($s0)
    jal osVirtualToPhysical
     andi $s1, $v0, 0x1
    sll $v1, $s1, 2
    addu $v1, $v1, $s1
    sll $v1, $v1, 2
    addu $v1, $s2, $v1
    lw $a0, 0x28($v1)
    lhu $v1, 0x0($s0)
    andi $v1, $v1, 0x2
    beq $v1, $zero, 1f
     addu $a2, $v0, $a0
    lw $v0, 0x20($s2)
    lw $v1, 0x20($s0)
    li $a0, -0x1000
    and $v0, $v0, $a0
    or $v1, $v1, $v0
    j 2f
     sw $v1, 0x20($s0)
1:
    lw $v0, 0x20($s2)
    sw $v0, 0x20($s0)
2:
    lhu $v0, 0x0($s0)
    andi $v0, $v0, 0x4
    beq $v0, $zero, 6f
     sll $v0, $s1, 2
    addu $v0, $v0, $s1
    sll $v0, $v0, 2
    addu $v0, $s2, $v0
    lw $v0, 0x2C($v0)
    andi $v0, $v0, 0xFFF
    mtc1 $v0, $f4
    nop
    bgez $v0, 3f
     cvt.d.w $f4, $f4
    lui $at, %hi(D_8009EF10)
    ldc1 $f0, %lo(D_8009EF10)($at)       # 4294967296.0
    add.d $f4, $f4, $f0
3:
    lwc1 $f2, 0x24($s0)
    cvt.s.d $f0, $f4
    mul.s $f2, $f2, $f0
    lui $at, 0x4F00                      # 2.14748365e+09f
    mtc1 $at, $f0
    nop
    c.le.s $f0, $f2
    nop
    nop
    bc1tl 4f
     sub.s $f0, $f2, $f0
    trunc.w.s $f0, $f2
    mfc1 $a0, $f0
    nop
    j 5f
     sll $v0, $s1, 2
4:
    trunc.w.s $f2, $f0
    mfc1 $a0, $f2
    lui $v0, 0x8000                      # 0x80000000
    or $a0, $a0, $v0
    sll $v0, $s1, 2
5:
    addu $v0, $v0, $s1
    sll $v0, $v0, 2
    addu $v0, $s2, $v0
    sw $a0, 0x2C($s0)
    lw $v0, 0x2C($v0)
    li $v1, -0x1000
    and $v0, $v0, $v1
    j 7f
     or $v0, $a0, $v0
6:
    addu $v0, $v0, $s1
    sll $v0, $v0, 2
    addu $v0, $s2, $v0
    lw $v0, 0x2C($v0)
7:
    sw $v0, 0x2C($s0)
    lw $s3, 0x1C($s2)
    sll $v0, $s1, 2
    addu $v0, $v0, $s1
    sll $v0, $v0, 2
    addu $s1, $s2, $v0
    lhu $a0, 0x0($s0)
    lui $a1, %hi(D_8009BE6C)
    lw $a1, %lo(D_8009BE6C)($a1)
    lw $v1, 0x30($s1)
    andi $v0, $a0, 0x20
    sltiu $v0, $v0, 0x1
    subu $v0, $zero, $v0
    and $s3, $s3, $v0
    sll $v0, $a1, 16
    subu $v1, $v1, $v0
    andi $a0, $a0, 0x40
    beq $a0, $zero, 8f
     addu $s4, $v1, $a1
    lw $a0, 0x4($s0)
    jal osVirtualToPhysical
     sw $zero, 0x2C($s0)
    addu $a2, $v0, $zero
8:
    lhu $v0, 0x0($s0)
    andi $v0, $v0, 0x80
    beq $v0, $zero, 9f
     lui $v1, 0x3FF                       # 0x03FF0000
    lhu $v0, 0x28($s0)
    lw $a0, 0x4($s0)
    sll $v0, $v0, 16
    and $v0, $v0, $v1
    jal osVirtualToPhysical
     sw $v0, 0x2C($s0)
    addu $a2, $v0, $zero
9:
    lui $v0, 0xA440                      # 0xA4400004
    ori $v0, $v0, 0x4
    lui $v1, 0xA440                      # 0xA4400008
    ori $v1, $v1, 0x8
    lui $a0, 0xA440                      # 0xA4400014
    ori $a0, $a0, 0x14
    sw $a2, 0x0($v0)
    lw $v0, 0x8($s2)
    lui $a1, 0xA440                      # 0xA4400018
    ori $a1, $a1, 0x18
    sw $v0, 0x0($v1)
    lw $v0, 0xC($s2)
    lui $a2, 0xA440                      # 0xA4400020
    ori $a2, $a2, 0x20
    sw $v0, 0x0($a0)
    lw $v0, 0x10($s2)
    lui $v1, 0xA440                      # 0xA440001C
    ori $v1, $v1, 0x1C
    sw $v0, 0x0($a1)
    lw $v0, 0x14($s2)
    lui $a0, 0xA440                      # 0xA4400024
    ori $a0, $a0, 0x24
    sw $v0, 0x0($v1)
    lw $v0, 0x18($s2)
    lui $v1, 0xA440                      # 0xA4400028
    ori $v1, $v1, 0x28
    sw $v0, 0x0($a2)
    sw $s3, 0x0($a0)
    sw $s4, 0x0($v1)
    lw $v1, 0x34($s1)
    lui $v0, 0xA440                      # 0xA440002C
    ori $v0, $v0, 0x2C
    sw $v1, 0x0($v0)
    lw $v1, 0x38($s1)
    lui $v0, 0xA440                      # 0xA440000C
    ori $v0, $v0, 0xC
    sw $v1, 0x0($v0)
    lw $v1, 0x20($s0)
    lui $v0, 0xA440                      # 0xA4400030
    ori $v0, $v0, 0x30
    sw $v1, 0x0($v0)
    lw $v1, 0x2C($s0)
    lui $v0, 0xA440                      # 0xA4400034
    ori $v0, $v0, 0x34
    sw $v1, 0x0($v0)
    lw $v1, 0xC($s0)
    lui $v0, %hi(D_8009D0B0)
    lw $v0, %lo(D_8009D0B0)($v0)
    addu $a2, $s0, $zero
    addiu $t0, $a2, 0x30
    lui $at, %hi(D_8009D0B0)
    sw $a2, %lo(D_8009D0B0)($at)
    addu $a3, $v0, $zero
    lui $v0, %hi(VI_CONTROL_REG)
    lui $at, %hi(D_8009D0B4)
    sw $a3, %lo(D_8009D0B4)($at)
    sw $v1, %lo(VI_CONTROL_REG)($v0)
10:
    lw $v0, 0x0($a2)
    lw $v1, 0x4($a2)
    lw $a0, 0x8($a2)
    lw $a1, 0xC($a2)
    sw $v0, 0x0($a3)
    sw $v1, 0x4($a3)
    sw $a0, 0x8($a3)
    sw $a1, 0xC($a3)
    addiu $a2, $a2, 0x10
    bne $a2, $t0, 10b
     addiu $a3, $a3, 0x10
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 8007FD30 __osViInit
.section .text.__osViInit, "ax", @progbits
.globl __osViInit
__osViInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    lui $s0, %hi(D_8009D050)
    addiu $s0, $s0, %lo(D_8009D050)
    addu $a0, $s0, $zero
    sw $ra, 0x14($sp)
    jal bzero
     li $a1, 0x60
    lui $v1, %hi(tv_kind)
    lw $v1, %lo(tv_kind)($v1)
    lui $at, %hi(D_8009D0B0)
    sw $s0, %lo(D_8009D0B0)($at)
    addiu $s0, $s0, 0x30
    li $v0, 0x1
    lui $at, %hi(D_8009D082)
    sh $v0, %lo(D_8009D082)($at)
    lui $at, %hi(D_8009D052)
    sh $v0, %lo(D_8009D052)($at)
    lui $v0, 0x8000                      # 0x80000000
    lui $at, %hi(D_8009D0B4)
    sw $s0, %lo(D_8009D0B4)($at)
    lui $at, %hi(D_8009D084)
    sw $v0, %lo(D_8009D084)($at)
    lui $at, %hi(D_8009D054)
    sw $v0, %lo(D_8009D054)($at)
    bne $v1, $zero, 1f
     li $v0, 0x2
    lui $v0, %hi(D_8009D120)
    j 3f
     addiu $v0, $v0, %lo(D_8009D120)
1:
    bne $v1, $v0, 2f
     nop
    lui $v0, %hi(D_8009D170)
    j 3f
     addiu $v0, $v0, %lo(D_8009D170)
2:
    lui $v0, %hi(D_8009D0D0)
    addiu $v0, $v0, %lo(D_8009D0D0)
3:
    lui $at, %hi(D_8009D088)
    sw $v0, %lo(D_8009D088)($at)
    lui $v1, %hi(D_8009D0B4)
    lw $v1, %lo(D_8009D0B4)($v1)
    lw $a0, 0x8($v1)
    li $v0, 0x20
    sh $v0, 0x0($v1)
    lw $v0, 0x4($a0)
    lui $a0, 0xA440                      # 0xA4400010
    ori $a0, $a0, 0x10
    sw $v0, 0xC($v1)
    lw $v0, 0x0($a0)
    sltiu $v0, $v0, 0xB
    bne $v0, $zero, 5f
     lui $v0, 0xA440                      # 0xA4400000
    lui $v1, 0xA440                      # 0xA4400010
    ori $v1, $v1, 0x10
4:
    lw $v0, 0x0($v1)
    sltiu $v0, $v0, 0xB
    beq $v0, $zero, 4b
     lui $v0, 0xA440                      # 0xA4400000
5:
    sw $zero, 0x0($v0)
    jal __osViSwapContext
     nop
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @library 8007FE40 __osViGetCurrentContext
.section .text.__osViGetCurrentContext, "ax", @progbits
.globl __osViGetCurrentContext
__osViGetCurrentContext:
    lui $v0, %hi(D_8009D0B0)
    jr $ra
     lw $v0, %lo(D_8009D0B0)($v0)
