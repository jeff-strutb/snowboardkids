# The flames on the cake. The cake's own task makes one task for each candle;
# a flame is a sprite that stays at its place on the cake as the cake turns.

.set noreorder
.set noat
.set nomacro

# @routine 80007070 CakeCandlesStart
# WHAT IT DOES: Starts the flames of the cake.
# HOW: Loads the flame's sheet, so that it stays, and makes a task for each candle.
# Entry: the task's work. Exit: nothing.
.section .text.CakeCandlesStart, "ax", @progbits
.globl CakeCandlesStart
CakeCandlesStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    addiu $a0, $s1, 0x4
    li $a1, 0x5
    sw $ra, 0x18($sp)
    jal SpriteOpen
     sw $s0, 0x10($sp)
    addu $s0, $zero, $zero
1:
    lui $a0, %hi(CandleFlameStart)
    addiu $a0, $a0, %lo(CandleFlameStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     addu $a3, $zero, $zero
    addu $v1, $v0, $zero
    beql $v1, $zero, 2f
     addiu $s0, $s0, 0x1
    lw $v0, 0x0($s1)
    sw $s0, 0x50($v1)
    sw $v0, 0x0($v1)
    addiu $s0, $s0, 0x1
2:
    slti $v0, $s0, 0xC
    bne $v0, $zero, 1b
     nop
    lui $a0, %hi(CakeCandlesEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(CakeCandlesEnd)
    lui $a0, %hi(CakeCandlesWait)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CakeCandlesWait)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80007100 CakeCandlesWait
# WHAT IT DOES: Waits until the cake is gone.
# HOW: Ends the task when the figure has ended.
# Entry: the task's work. Exit: nothing.
.section .text.CakeCandlesWait, "ax", @progbits
.globl CakeCandlesWait
CakeCandlesWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lw $v0, 0x0($a0)
    lb $v1, 0x3C($v0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    jal TaskEnd
     nop
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80007130 CakeCandlesEnd
# WHAT IT DOES: Gives back the flame's sheet when the cake's task ends.
# HOW: Hands the sprite on.
# Entry: the task's work. Exit: nothing.
.section .text.CakeCandlesEnd, "ax", @progbits
.globl CakeCandlesEnd
CakeCandlesEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x4
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000714C CandleFlameStart
# WHAT IT DOES: Starts one flame.
# HOW: Sets its animation; it is lit after a wait of 0 to 14 frames, by chance.
# Entry: the task's work. Exit: nothing.
.section .text.CandleFlameStart, "ax", @progbits
.globl CandleFlameStart
CandleFlameStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addiu $s0, $s1, 0x4
    addu $a0, $s0, $zero
    sw $ra, 0x18($sp)
    jal SpriteOpen
     li $a1, 0x5
    addu $a0, $s0, $zero
    lui $a1, 0x1                         # 0x00010000
    addu $a2, $zero, $zero
    jal SpritePlay
     li $a3, -0x1
    jal RandomNext
     sb $zero, 0x56($s1)
    andi $v0, $v0, 0xFF
    lui $v1, 0x8888                      # 0x88888889
    ori $v1, $v1, 0x8889
    multu $v0, $v1
    lui $a0, %hi(CandleFlameEnd)
    addiu $a0, $a0, %lo(CandleFlameEnd)
    mfhi $t0
    srl $a1, $t0, 3
    sll $v1, $a1, 4
    subu $v1, $v1, $a1
    subu $v0, $v0, $v1
    andi $v0, $v0, 0xFF
    jal TaskSetEnd
     sh $v0, 0x54($s1)
    lui $a0, %hi(CandleFlameBurn)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CandleFlameBurn)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800071E4 CandleFlameBurn
# WHAT IT DOES: Waits, then burns: draws one flame on the cake.
# HOW: Turns the candle's place on the cake as the cake stands and adds the cake's own.
# Entry: the task's work. Exit: nothing.
.section .text.CandleFlameBurn, "ax", @progbits
.globl CandleFlameBurn
CandleFlameBurn:
    addiu $sp, $sp, -0x68
    sw $s0, 0x50($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x64($sp)
    sw $s4, 0x60($sp)
    sw $s3, 0x5C($sp)
    sw $s2, 0x58($sp)
    sw $s1, 0x54($sp)
    lw $v0, 0x0($s0)
    lb $v1, 0x3C($v0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    jal TaskEnd
     nop
    j 4f
     nop
1:
    lb $v0, 0x56($s0)
    bne $v0, $zero, 3f
     nop
    lh $v0, 0x54($s0)
    bne $v0, $zero, 2f
     addu $v1, $v0, $zero
    li $v0, 0x1
    j 4f
     sb $v0, 0x56($s0)
2:
    addiu $v0, $v1, -0x1
    j 4f
     sh $v0, 0x54($s0)
3:
    lw $v1, 0x50($s0)
    lui $v0, %hi(candle_count)
    lw $v0, %lo(candle_count)($v0)
    slt $v0, $v1, $v0
    beq $v0, $zero, 4f
     sll $v0, $v1, 3
    lui $v1, %hi(candle_places+0x4)
    addu $v1, $v1, $v0
    lw $v1, %lo(candle_places+0x4)($v1)
    lui $v0, 0x16                        # 0x0016147A
    ori $v0, $v0, 0x147A
    sw $v0, 0x2C($sp)
    sw $v1, 0x28($sp)
    lw $v0, 0x50($s0)
    sll $v0, $v0, 3
    lui $at, %hi(candle_places)
    addu $at, $at, $v0
    lw $v0, %lo(candle_places)($at)
    sw $v0, 0x30($sp)
    lw $a1, 0x0($s0)
    addiu $a0, $sp, 0x28
    addiu $a2, $sp, 0x38
    jal PointTurn
     addiu $a1, $a1, 0x18
    lw $v0, 0x0($s0)
    addiu $s3, $s0, 0x4
    addu $a0, $s3, $zero
    lui $a1, 0x1                         # 0x00010000
    lw $a3, 0x38($sp)
    lw $v1, 0x3C($sp)
    lw $t1, 0x2C($v0)
    lw $t0, 0x30($v0)
    lw $a2, 0x34($v0)
    lw $v0, 0x40($sp)
    addu $s2, $t1, $a3
    addu $s4, $t0, $v1
    jal SpriteAdvance
     addu $s1, $a2, $v0
    lw $a0, 0x0($s0)
    lb $v0, 0x88($a0)
    beq $v0, $zero, 4f
     nop
    lb $v0, 0x3F($a0)
    beq $v0, $zero, 4f
     addu $a2, $s2, $zero
    lw $v0, 0x10($a0)
    addu $a0, $s3, $zero
    lhu $a1, 0x16($v0)
    addu $a3, $s4, $zero
    li $v0, 0x4000
    sw $v0, 0x14($sp)
    sw $v0, 0x18($sp)
    li $v0, 0xAA
    sw $s1, 0x10($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x20($sp)
    jal SpriteDrawFaded
     sw $v0, 0x24($sp)
4:
    lw $ra, 0x64($sp)
    lw $s4, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 80007360 CandleFlameEnd
# WHAT IT DOES: Gives back one flame's sheet when it ends.
# HOW: Hands the sprite on.
# Entry: the task's work. Exit: nothing.
.section .text.CandleFlameEnd, "ax", @progbits
.globl CandleFlameEnd
CandleFlameEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x4
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
