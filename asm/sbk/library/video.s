# The video interface and its manager.
# Nintendo's library, outside the count.

.set noreorder
.set noat
.set nomacro

# @library 800A41B0 osViBlack
.section .text.osViBlack, "ax", @progbits
.globl osViBlack
osViBlack:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $a0, 0x28($sp)
    jal __osDisableInt
     sw $s0, 0x18($sp)
    lbu $t6, 0x2B($sp)
    move $s0, $v0
    beq $t6, $zero, 1f
     nop
    lui $t7, %hi(D_800E0194)
    lw $t7, %lo(D_800E0194)($t7)
    lhu $t8, 0x0($t7)
    ori $t9, $t8, 0x20
    b 2f
     sh $t9, 0x0($t7)
1:
    lui $t0, %hi(D_800E0194)
    lw $t0, %lo(D_800E0194)($t0)
    li $at, -0x21
    lhu $t1, 0x0($t0)
    and $t2, $t1, $at
    sh $t2, 0x0($t0)
2:
    jal __osRestoreInt
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800A43E0 osViSetSpecialFeatures
.section .text.osViSetSpecialFeatures, "ax", @progbits
.globl osViSetSpecialFeatures
osViSetSpecialFeatures:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $a0, 0x28($sp)
    jal __osDisableInt
     sw $s0, 0x18($sp)
    lw $t6, 0x28($sp)
    move $s0, $v0
    andi $t7, $t6, 0x1
    beq $t7, $zero, 1f
     nop
    lui $t8, %hi(D_800E0194)
    lw $t8, %lo(D_800E0194)($t8)
    lw $t9, 0xC($t8)
    ori $t0, $t9, 0x8
    sw $t0, 0xC($t8)
1:
    lw $t1, 0x28($sp)
    andi $t2, $t1, 0x2
    beq $t2, $zero, 2f
     nop
    lui $t3, %hi(D_800E0194)
    lw $t3, %lo(D_800E0194)($t3)
    li $at, -0x9
    lw $t4, 0xC($t3)
    and $t5, $t4, $at
    sw $t5, 0xC($t3)
2:
    lw $t6, 0x28($sp)
    andi $t7, $t6, 0x4
    beq $t7, $zero, 3f
     nop
    lui $t9, %hi(D_800E0194)
    lw $t9, %lo(D_800E0194)($t9)
    lw $t0, 0xC($t9)
    ori $t8, $t0, 0x4
    sw $t8, 0xC($t9)
3:
    lw $t1, 0x28($sp)
    andi $t2, $t1, 0x8
    beq $t2, $zero, 4f
     nop
    lui $t4, %hi(D_800E0194)
    lw $t4, %lo(D_800E0194)($t4)
    li $at, -0x5
    lw $t5, 0xC($t4)
    and $t3, $t5, $at
    sw $t3, 0xC($t4)
4:
    lw $t6, 0x28($sp)
    andi $t7, $t6, 0x10
    beq $t7, $zero, 5f
     nop
    lui $t0, %hi(D_800E0194)
    lw $t0, %lo(D_800E0194)($t0)
    lw $t8, 0xC($t0)
    ori $t9, $t8, 0x10
    sw $t9, 0xC($t0)
5:
    lw $t1, 0x28($sp)
    andi $t2, $t1, 0x20
    beq $t2, $zero, 6f
     nop
    lui $t5, %hi(D_800E0194)
    lw $t5, %lo(D_800E0194)($t5)
    li $at, -0x11
    lw $t3, 0xC($t5)
    and $t4, $t3, $at
    sw $t4, 0xC($t5)
6:
    lw $t6, 0x28($sp)
    andi $t7, $t6, 0x40
    beq $t7, $zero, 7f
     nop
    lui $t8, %hi(D_800E0194)
    lw $t8, %lo(D_800E0194)($t8)
    lui $at, 0x1                         # 0x00010000
    lui $t1, %hi(D_800E0194)
    lw $t9, 0xC($t8)
    or $t0, $t9, $at
    sw $t0, 0xC($t8)
    lw $t1, %lo(D_800E0194)($t1)
    li $at, -0x301
    lw $t2, 0xC($t1)
    and $t3, $t2, $at
    sw $t3, 0xC($t1)
7:
    lw $t4, 0x28($sp)
    andi $t5, $t4, 0x80
    beq $t5, $zero, 8f
     nop
    lui $t6, %hi(D_800E0194)
    lw $t6, %lo(D_800E0194)($t6)
    lui $at, 0xFFFE                      # 0xFFFEFFFF
    ori $at, $at, 0xFFFF
    lw $t7, 0xC($t6)
    lui $t0, %hi(D_800E0194)
    and $t9, $t7, $at
    sw $t9, 0xC($t6)
    lw $t0, %lo(D_800E0194)($t0)
    lw $t2, 0x8($t0)
    lw $t8, 0xC($t0)
    lw $t3, 0x4($t2)
    andi $t1, $t3, 0x300
    or $t4, $t8, $t1
    sw $t4, 0xC($t0)
8:
    lui $t5, %hi(D_800E0194)
    lw $t5, %lo(D_800E0194)($t5)
    move $a0, $s0
    lhu $t7, 0x0($t5)
    ori $t9, $t7, 0x8
    jal __osRestoreInt
     sh $t9, 0x0($t5)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800A45A0 osCreateViManager
.section .text.osCreateViManager, "ax", @progbits
.globl osCreateViManager
osCreateViManager:
    lui $t6, %hi(D_800DF320)
    lw $t6, %lo(D_800DF320)($t6)
    addiu $sp, $sp, -0x30
    sw $ra, 0x1C($sp)
    bne $t6, $zero, 2f
     sw $a0, 0x30($sp)
    jal __osTimerServicesInit
     nop
    lui $a0, %hi(D_8015F060)
    lui $a1, %hi(D_8015F078)
    addiu $a1, $a1, %lo(D_8015F078)
    addiu $a0, $a0, %lo(D_8015F060)
    jal osCreateMesgQueue
     li $a2, 0x5
    lui $at, %hi(D_8015F094)
    li $t7, 0xD
    sh $t7, %lo(D_8015F090)($at)
    sb $zero, %lo(D_8015F092)($at)
    sw $zero, %lo(D_8015F094)($at)
    lui $at, %hi(D_8015F0AC)
    li $t8, 0xE
    lui $a1, %hi(D_8015F060)
    lui $a2, %hi(D_8015F090)
    sh $t8, %lo(D_8015F0A8)($at)
    sb $zero, %lo(D_8015F0AA)($at)
    sw $zero, %lo(D_8015F0AC)($at)
    addiu $a2, $a2, %lo(D_8015F090)
    addiu $a1, $a1, %lo(D_8015F060)
    jal osSetEventMesg
     li $a0, 0x7
    lui $a1, %hi(D_8015F060)
    lui $a2, %hi(D_8015F0A8)
    addiu $a2, $a2, %lo(D_8015F0A8)
    addiu $a1, $a1, %lo(D_8015F060)
    jal osSetEventMesg
     li $a0, 0x3
    li $t9, -0x1
    sw $t9, 0x28($sp)
    jal osGetThreadPri
     move $a0, $zero
    sw $v0, 0x24($sp)
    lw $t0, 0x24($sp)
    lw $t1, 0x30($sp)
    slt $at, $t0, $t1
    beq $at, $zero, 1f
     nop
    sw $t0, 0x28($sp)
    move $a0, $zero
    jal osSetThreadPri
     move $a1, $t1
1:
    jal __osDisableInt
     nop
    lui $at, %hi(D_800DF32C)
    lui $t4, %hi(D_8015F060)
    lui $t3, %hi(D_8015DEB0)
    addiu $t4, $t4, %lo(D_8015F060)
    li $t2, 0x1
    addiu $t3, $t3, %lo(D_8015DEB0)
    sw $t2, %lo(D_800DF320)($at)
    sw $t3, %lo(D_800DF324)($at)
    sw $t4, %lo(D_800DF328)($at)
    sw $t4, %lo(D_800DF32C)($at)
    lui $t5, %hi(D_8015E060)
    lw $t7, 0x30($sp)
    lui $at, %hi(D_800DF338)
    addiu $t5, $t5, %lo(D_8015E060)
    addiu $t6, $t5, 0x1000
    lui $a2, %hi(viMgrMain)
    lui $a3, %hi(D_800DF320)
    sw $v0, 0x2C($sp)
    sw $zero, %lo(D_800DF330)($at)
    sw $zero, %lo(D_800DF334)($at)
    sw $zero, %lo(D_800DF338)($at)
    addiu $a3, $a3, %lo(D_800DF320)
    addiu $a2, $a2, %lo(viMgrMain)
    sw $t6, 0x10($sp)
    move $a0, $t3
    move $a1, $zero
    jal osCreateThread
     sw $t7, 0x14($sp)
    jal __osViInit
     nop
    lui $a0, %hi(D_8015DEB0)
    jal osStartThread
     addiu $a0, $a0, %lo(D_8015DEB0)
    jal __osRestoreInt
     lw $a0, 0x2C($sp)
    lw $t8, 0x28($sp)
    li $at, -0x1
    beq $t8, $at, 2f
     nop
    move $a0, $zero
    jal osSetThreadPri
     move $a1, $t8
2:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @library 800A4728 viMgrMain
.section .text.viMgrMain, "ax", @progbits
.globl viMgrMain
viMgrMain:
    addiu $sp, $sp, -0x38
    sw $ra, 0x1C($sp)
    sw $a0, 0x38($sp)
    sw $s0, 0x18($sp)
    sw $zero, 0x2C($sp)
    jal __osViGetCurrentContext
     sw $zero, 0x28($sp)
    sw $v0, 0x34($sp)
    lw $t6, 0x34($sp)
    lui $at, %hi(D_8015F0C0)
    lhu $t7, 0x2($t6)
    bne $t7, $zero, 1f
     sh $t7, %lo(D_8015F0C0)($at)
    li $t8, 0x1
    lui $at, %hi(D_8015F0C0)
    sh $t8, %lo(D_8015F0C0)($at)
1:
    lw $t9, 0x38($sp)
    sw $t9, 0x30($sp)
2:
    lw $t0, 0x30($sp)
    addiu $a1, $sp, 0x2C
    li $a2, 0x1
    jal osRecvMesg
     lw $a0, 0xC($t0)
    lw $t1, 0x2C($sp)
    li $at, 0xD
    lhu $s0, 0x0($t1)
    beq $s0, $at, 3f
     li $at, 0xE
    beq $s0, $at, 7f
     nop
    b 2b
     nop
3:
    jal __osViSwapContext
     nop
    lui $t2, %hi(D_8015F0C0)
    lhu $t2, %lo(D_8015F0C0)($t2)
    lui $at, %hi(D_8015F0C0)
    addiu $t3, $t2, -0x1
    andi $t4, $t3, 0xFFFF
    bne $t4, $zero, 5f
     sh $t3, %lo(D_8015F0C0)($at)
    jal __osViGetCurrentContext
     nop
    sw $v0, 0x34($sp)
    lw $t5, 0x34($sp)
    lw $t6, 0x10($t5)
    beq $t6, $zero, 4f
     nop
    move $a0, $t6
    lw $a1, 0x14($t5)
    jal osSendMesg
     move $a2, $zero
4:
    lw $t7, 0x34($sp)
    lui $at, %hi(D_8015F0C0)
    lhu $t8, 0x2($t7)
    sh $t8, %lo(D_8015F0C0)($at)
5:
    lui $t9, %hi(D_8015F2BC)
    lw $t9, %lo(D_8015F2BC)($t9)
    lw $t1, 0x28($sp)
    lui $at, %hi(D_8015F2BC)
    addiu $t0, $t9, 0x1
    beq $t1, $zero, 6f
     sw $t0, %lo(D_8015F2BC)($at)
    jal func_800ABB40
     nop
    sw $v0, 0x24($sp)
    lw $t2, 0x24($sp)
    li $t4, 0x0
    lui $at, %hi(D_8015F2B0)
    sw $t4, %lo(D_8015F2B0)($at)
    lui $at, %hi(D_8015F2B4)
    move $t5, $t2
    sw $t5, %lo(D_8015F2B4)($at)
    sw $zero, 0x28($sp)
6:
    lui $t3, %hi(D_8015F2B8)
    lw $t3, %lo(D_8015F2B8)($t3)
    jal func_800ABB40
     sw $t3, 0x24($sp)
    lui $at, %hi(D_8015F2B8)
    sw $v0, %lo(D_8015F2B8)($at)
    lui $t6, %hi(D_8015F2B8)
    lw $t6, %lo(D_8015F2B8)($t6)
    lw $t7, 0x24($sp)
    lui $t3, %hi(D_8015F2B4)
    lw $t3, %lo(D_8015F2B4)($t3)
    subu $t8, $t6, $t7
    move $t1, $t8
    lui $t2, %hi(D_8015F2B0)
    addu $t5, $t1, $t3
    lw $t2, %lo(D_8015F2B0)($t2)
    li $t0, 0x0
    sltu $at, $t5, $t3
    addu $t4, $at, $t0
    lui $at, %hi(D_8015F2B0)
    addu $t4, $t4, $t2
    sw $t4, %lo(D_8015F2B0)($at)
    lui $at, %hi(D_8015F2B4)
    sw $t8, 0x24($sp)
    b 2b
     sw $t5, %lo(D_8015F2B4)($at)
7:
    jal __osTimerInterrupt
     nop
    b 2b
     nop
    nop
    nop
    nop
    nop
    nop
    nop
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x38
    jr $ra
     nop

# @library 800A4900 osViSetMode
.section .text.osViSetMode, "ax", @progbits
.globl osViSetMode
osViSetMode:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $a0, 0x28($sp)
    jal __osDisableInt
     sw $s0, 0x18($sp)
    lui $t7, %hi(D_800E0194)
    lw $t7, %lo(D_800E0194)($t7)
    lw $t6, 0x28($sp)
    lui $t9, %hi(D_800E0194)
    li $t8, 0x1
    sw $t6, 0x8($t7)
    lw $t9, %lo(D_800E0194)($t9)
    lui $t0, %hi(D_800E0194)
    move $s0, $v0
    sh $t8, 0x0($t9)
    lw $t0, %lo(D_800E0194)($t0)
    move $a0, $s0
    lw $t1, 0x8($t0)
    lw $t2, 0x4($t1)
    jal __osRestoreInt
     sw $t2, 0xC($t0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800A4970 osViSetEvent
.section .text.osViSetEvent, "ax", @progbits
.globl osViSetEvent
osViSetEvent:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $a0, 0x28($sp)
    sw $a1, 0x2C($sp)
    sw $a2, 0x30($sp)
    jal __osDisableInt
     sw $s0, 0x18($sp)
    lui $t7, %hi(D_800E0194)
    lw $t7, %lo(D_800E0194)($t7)
    lw $t6, 0x28($sp)
    lui $t9, %hi(D_800E0194)
    lui $t1, %hi(D_800E0194)
    sw $t6, 0x10($t7)
    lw $t9, %lo(D_800E0194)($t9)
    lw $t8, 0x2C($sp)
    move $s0, $v0
    move $a0, $s0
    sw $t8, 0x14($t9)
    lw $t1, %lo(D_800E0194)($t1)
    lw $t0, 0x30($sp)
    jal __osRestoreInt
     sh $t0, 0x2($t1)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @library 800A4D70 osViSwapBuffer
.section .text.osViSwapBuffer, "ax", @progbits
.globl osViSwapBuffer
osViSwapBuffer:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    jal __osDisableInt
     sw $a0, 0x20($sp)
    lui $t7, %hi(D_800E0194)
    lw $t7, %lo(D_800E0194)($t7)
    lw $t6, 0x20($sp)
    sw $v0, 0x1C($sp)
    lui $t8, %hi(D_800E0194)
    sw $t6, 0x4($t7)
    lw $t8, %lo(D_800E0194)($t8)
    lhu $t9, 0x0($t8)
    ori $t0, $t9, 0x10
    sh $t0, 0x0($t8)
    jal __osRestoreInt
     lw $a0, 0x1C($sp)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @library 800A4E60 osViGetCurrentFramebuffer
.section .text.osViGetCurrentFramebuffer, "ax", @progbits
.globl osViGetCurrentFramebuffer
osViGetCurrentFramebuffer:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    jal __osDisableInt
     sw $s0, 0x18($sp)
    lui $t6, %hi(D_800E0190)
    lw $t6, %lo(D_800E0190)($t6)
    move $s0, $v0
    move $a0, $s0
    lw $t7, 0x4($t6)
    jal __osRestoreInt
     sw $t7, 0x20($sp)
    lw $ra, 0x1C($sp)
    lw $v0, 0x20($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 800A4EA0 osViGetNextFramebuffer
.section .text.osViGetNextFramebuffer, "ax", @progbits
.globl osViGetNextFramebuffer
osViGetNextFramebuffer:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    jal __osDisableInt
     sw $s0, 0x18($sp)
    lui $t6, %hi(D_800E0194)
    lw $t6, %lo(D_800E0194)($t6)
    move $s0, $v0
    move $a0, $s0
    lw $t7, 0x4($t6)
    jal __osRestoreInt
     sw $t7, 0x20($sp)
    lw $ra, 0x1C($sp)
    lw $v0, 0x20($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @library 800A5950 osVirtualToPhysical
.section .text.osVirtualToPhysical, "ax", @progbits
.globl osVirtualToPhysical
osVirtualToPhysical:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    lw $t6, 0x18($sp)
    lui $at, 0x8000                      # 0x80000000
    sw $ra, 0x14($sp)
    sltu $at, $t6, $at
    bne $at, $zero, 1f
     lui $at, 0xA000                      # 0xA0000000
    sltu $at, $t6, $at
    beq $at, $zero, 1f
     lui $at, 0x1FFF                      # 0x1FFFFFFF
    ori $at, $at, 0xFFFF
    b 3f
     and $v0, $t6, $at
1:
    lw $t7, 0x18($sp)
    lui $at, 0xA000                      # 0xA0000000
    sltu $at, $t7, $at
    bne $at, $zero, 2f
     lui $at, 0xC000                      # 0xC0000000
    sltu $at, $t7, $at
    beq $at, $zero, 2f
     lui $at, 0x1FFF                      # 0x1FFFFFFF
    ori $at, $at, 0xFFFF
    b 3f
     and $v0, $t7, $at
2:
    jal __osProbeTLB
     lw $a0, 0x18($sp)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800AB110 __osViInit
.section .text.__osViInit, "ax", @progbits
.globl __osViInit
__osViInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(D_800E0130)
    addiu $a0, $a0, %lo(D_800E0130)
    jal bzero
     li $a1, 0x60
    lui $t6, %hi(D_800E0130)
    addiu $t6, $t6, %lo(D_800E0130)
    lui $at, %hi(D_800E0190)
    sw $t6, %lo(D_800E0190)($at)
    lui $at, %hi(D_800E0194)
    addiu $t7, $t6, 0x30
    sw $t7, %lo(D_800E0194)($at)
    li $t8, 0x1
    sh $t8, 0x32($t6)
    lui $t0, %hi(D_800E0190)
    lw $t0, %lo(D_800E0190)($t0)
    li $t9, 0x1
    lui $t2, %hi(D_800E0194)
    sh $t9, 0x2($t0)
    lw $t2, %lo(D_800E0194)($t2)
    lui $t1, 0x8000                      # 0x80000000
    lui $t4, %hi(D_800E0190)
    sw $t1, 0x4($t2)
    lw $t4, %lo(D_800E0190)($t4)
    lui $t3, 0x8000                      # 0x80000000
    lui $t5, %hi(television_kind)
    sw $t3, 0x4($t4)
    lw $t5, %lo(television_kind)($t5)
    bne $t5, $zero, 1f
     nop
    lui $t8, %hi(D_800E0194)
    lw $t8, %lo(D_800E0194)($t8)
    lui $t7, %hi(D_800E04B0)
    addiu $t7, $t7, %lo(D_800E04B0)
    b 3f
     sw $t7, 0x8($t8)
1:
    lui $t6, %hi(television_kind)
    lw $t6, %lo(television_kind)($t6)
    li $at, 0x2
    bne $t6, $at, 2f
     nop
    lui $t0, %hi(D_800E0194)
    lw $t0, %lo(D_800E0194)($t0)
    lui $t9, %hi(D_800E0500)
    addiu $t9, $t9, %lo(D_800E0500)
    b 3f
     sw $t9, 0x8($t0)
2:
    lui $t2, %hi(D_800E0194)
    lw $t2, %lo(D_800E0194)($t2)
    lui $t1, %hi(D_800E0550)
    addiu $t1, $t1, %lo(D_800E0550)
    sw $t1, 0x8($t2)
3:
    lui $t4, %hi(D_800E0194)
    lw $t4, %lo(D_800E0194)($t4)
    li $t3, 0x20
    lui $t5, %hi(D_800E0194)
    sh $t3, 0x0($t4)
    lw $t5, %lo(D_800E0194)($t5)
    lui $t6, %hi(VI_CURRENT_REG)
    lw $t7, 0x8($t5)
    lw $t8, 0x4($t7)
    sw $t8, 0xC($t5)
    lw $t9, %lo(VI_CURRENT_REG)($t6)
    sltiu $at, $t9, 0xB
    bne $at, $zero, 5f
     nop
4:
    lui $t0, %hi(VI_CURRENT_REG)
    lw $t1, %lo(VI_CURRENT_REG)($t0)
    sltiu $at, $t1, 0xB
    beq $at, $zero, 4b
     nop
5:
    lui $t2, %hi(VI_CONTROL_REG)
    jal __osViSwapContext
     sw $zero, %lo(VI_CONTROL_REG)($t2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @library 800AB7D0 __osViGetCurrentContext
.section .text.__osViGetCurrentContext, "ax", @progbits
.globl __osViGetCurrentContext
__osViGetCurrentContext:
    lui $v0, %hi(D_800E0190)
    jr $ra
     lw $v0, %lo(D_800E0190)($v0)

# @library 800AB7E0 __osViSwapContext
.section .text.__osViSwapContext, "ax", @progbits
.globl __osViSwapContext
__osViSwapContext:
    addiu $sp, $sp, -0x48
    sw $s1, 0x1C($sp)
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    sw $zero, 0x30($sp)
    lui $s1, %hi(D_800E0194)
    lui $t6, %hi(VI_CURRENT_REG)
    lw $s1, %lo(D_800E0194)($s1)
    lw $t7, %lo(VI_CURRENT_REG)($t6)
    lw $s0, 0x8($s1)
    andi $t8, $t7, 0x1
    sw $t8, 0x30($sp)
    jal osVirtualToPhysical
     lw $a0, 0x4($s1)
    lw $t9, 0x30($sp)
    move $s2, $v0
    sll $t0, $t9, 2
    addu $t0, $t0, $t9
    sll $t0, $t0, 2
    addu $t1, $s0, $t0
    lw $t2, 0x28($t1)
    addu $t3, $t2, $s2
    sw $t3, 0x3C($sp)
    lhu $t4, 0x0($s1)
    andi $t5, $t4, 0x2
    beq $t5, $zero, 1f
     nop
    lw $t7, 0x20($s0)
    lw $t6, 0x20($s1)
    li $at, -0x1000
    and $t8, $t7, $at
    or $t9, $t6, $t8
    b 2f
     sw $t9, 0x20($s1)
1:
    lw $t0, 0x20($s0)
    sw $t0, 0x20($s1)
2:
    lhu $t1, 0x0($s1)
    andi $t2, $t1, 0x4
    beq $t2, $zero, 7f
     nop
    lw $t3, 0x30($sp)
    sll $t4, $t3, 2
    addu $t4, $t4, $t3
    sll $t4, $t4, 2
    addu $t5, $s0, $t4
    lw $t7, 0x2C($t5)
    andi $t6, $t7, 0xFFF
    mtc1 $t6, $f6
    sw $t6, 0x34($sp)
    lwc1 $f4, 0x24($s1)
    bgez $t6, 3f
     cvt.s.w $f8, $f6
    lui $at, 0x4F80                      # 4.2949673e+09f
    mtc1 $at, $f10
    nop
    add.s $f8, $f8, $f10
3:
    mul.s $f16, $f4, $f8
    li $t9, 0x1
    cfc1 $t8, $31
    ctc1 $t9, $31
    nop
    cvt.w.s $f18, $f16
    cfc1 $t9, $31
    nop
    andi $at, $t9, 0x4
    andi $t9, $t9, 0x78
    beq $t9, $zero, 5f
     lui $at, 0x4F00                      # 2.14748365e+09f
    mtc1 $at, $f18
    li $t9, 0x1
    sub.s $f18, $f16, $f18
    ctc1 $t9, $31
    nop
    cvt.w.s $f18, $f18
    cfc1 $t9, $31
    nop
    andi $at, $t9, 0x4
    andi $t9, $t9, 0x78
    bne $t9, $zero, 4f
     nop
    mfc1 $t9, $f18
    lui $at, 0x8000                      # 0x80000000
    b 6f
     or $t9, $t9, $at
4:
    b 6f
     li $t9, -0x1
5:
    mfc1 $t9, $f18
    nop
    bltz $t9, 4b
     nop
6:
    sw $t9, 0x2C($s1)
    lw $t1, 0x30($sp)
    lw $t0, 0x2C($s1)
    li $at, -0x1000
    sll $t2, $t1, 2
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    addu $t3, $s0, $t2
    lw $t4, 0x2C($t3)
    ctc1 $t8, $31
    and $t5, $t4, $at
    or $t7, $t0, $t5
    b 8f
     sw $t7, 0x2C($s1)
7:
    lw $t6, 0x30($sp)
    sll $t8, $t6, 2
    addu $t8, $t8, $t6
    sll $t8, $t8, 2
    addu $t9, $s0, $t8
    lw $t1, 0x2C($t9)
    sw $t1, 0x2C($s1)
8:
    lw $t2, 0x1C($s0)
    sw $t2, 0x38($sp)
    lhu $t3, 0x0($s1)
    andi $t4, $t3, 0x20
    beq $t4, $zero, 9f
     nop
    sw $zero, 0x38($sp)
9:
    lhu $t0, 0x0($s1)
    andi $t5, $t0, 0x40
    beq $t5, $zero, 10f
     nop
    sw $zero, 0x2C($s1)
    jal osVirtualToPhysical
     lw $a0, 0x4($s1)
    sw $v0, 0x3C($sp)
10:
    lhu $t7, 0x0($s1)
    andi $t6, $t7, 0x80
    beq $t6, $zero, 11f
     nop
    lhu $t8, 0x28($s1)
    lui $at, 0x3FF                       # 0x03FF0000
    lw $a0, 0x4($s1)
    sll $t9, $t8, 16
    and $t1, $t9, $at
    jal osVirtualToPhysical
     sw $t1, 0x2C($s1)
    sw $v0, 0x3C($sp)
11:
    lw $t2, 0x3C($sp)
    lui $t3, %hi(VI_LEAP_REG)
    lui $t0, %hi(VI_V_BURST_REG)
    sw $t2, %lo(VI_ORIGIN_REG)($t3)
    lw $t4, 0x8($s0)
    lui $t7, %hi(VI_BURST_REG)
    lui $t8, %hi(VI_V_SYNC_REG)
    sw $t4, %lo(VI_WIDTH_REG)($t0)
    lw $t5, 0xC($s0)
    lui $t1, %hi(VI_H_SYNC_REG)
    lui $at, %hi(D_800E0194)
    sw $t5, %lo(VI_BURST_REG)($t7)
    lw $t6, 0x10($s0)
    sw $t6, %lo(VI_V_SYNC_REG)($t8)
    lw $t9, 0x14($s0)
    sw $t9, %lo(VI_H_SYNC_REG)($t1)
    lw $t2, 0x18($s0)
    lui $t9, %hi(VI_INTR_REG)
    sw $t2, %lo(VI_LEAP_REG)($t3)
    lw $t4, 0x38($sp)
    sw $t4, %lo(VI_H_START_REG)($t0)
    lw $t5, 0x30($sp)
    sll $t7, $t5, 2
    addu $t7, $t7, $t5
    sll $t7, $t7, 2
    addu $t6, $s0, $t7
    lw $t8, 0x30($t6)
    sw $t8, %lo(VI_V_START_REG)($t9)
    lw $t1, 0x30($sp)
    sll $t2, $t1, 2
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    addu $t3, $s0, $t2
    lw $t4, 0x34($t3)
    lui $t2, %hi(VI_X_SCALE_REG)
    sw $t4, %lo(VI_V_BURST_REG)($t0)
    lw $t5, 0x30($sp)
    lui $t4, %hi(VI_Y_SCALE_REG)
    sll $t7, $t5, 2
    addu $t7, $t7, $t5
    sll $t7, $t7, 2
    addu $t6, $s0, $t7
    lw $t8, 0x38($t6)
    lui $t5, %hi(VI_CONTROL_REG)
    lui $t7, %hi(D_800E0190)
    sw $t8, %lo(VI_INTR_REG)($t9)
    lw $t1, 0x20($s1)
    lui $t8, %hi(D_800E0190)
    lui $t6, %hi(D_800E0194)
    sw $t1, %lo(VI_X_SCALE_REG)($t2)
    lw $t3, 0x2C($s1)
    sw $t3, %lo(VI_Y_SCALE_REG)($t4)
    lw $t0, 0xC($s1)
    sw $t0, %lo(VI_CONTROL_REG)($t5)
    lw $t7, %lo(D_800E0190)($t7)
    sw $t7, %lo(D_800E0194)($at)
    lui $at, %hi(D_800E0190)
    sw $s1, %lo(D_800E0190)($at)
    lw $t8, %lo(D_800E0190)($t8)
    lw $t6, %lo(D_800E0194)($t6)
    addiu $t2, $t8, 0x30
12:
    lw $at, 0x0($t8)
    addiu $t8, $t8, 0xC
    addiu $t6, $t6, 0xC
    sw $at, -0xC($t6)
    lw $at, -0x8($t8)
    sw $at, -0x8($t6)
    lw $at, -0x4($t8)
    bne $t8, $t2, 12b
     sw $at, -0x4($t6)
    lw $ra, 0x24($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48
