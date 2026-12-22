# The end of a time attack: the lap time just ridden beside the course's five
# best. The first routine draws any time and serves the fan chase and the
# records screen as well.

.set noreorder
.set noat
.set nomacro

# @routine 80059A04 LapScreenDrawTime
# WHAT IT DOES: Draws a time as minutes, seconds and hundredths.
# HOW: Two figures each, eight dots apart, with a mark after the first two pairs.
#   The sheet holds the figures at their character less 5.
# Entry: the time, where, and the colours. Exit: nothing.
.section .text.LapScreenDrawTime, "ax", @progbits
.globl LapScreenDrawTime
LapScreenDrawTime:
    addiu $sp, $sp, -0xB0
    sw $a0, 0xB0($sp)
    lw $t6, 0xB0($sp)
    sw $s4, 0x2C($sp)
    sw $s1, 0x20($sp)
    move $s1, $a1
    move $s4, $a2
    sw $ra, 0x34($sp)
    sw $s5, 0x30($sp)
    sw $s3, 0x28($sp)
    sw $s2, 0x24($sp)
    sw $s0, 0x1C($sp)
    lui $a1, %hi(D_800E12BC)
    lb $a2, 0x0($t6)
    move $s5, $a3
    addiu $a1, $a1, %lo(D_800E12BC)
    jal sprintf
     addiu $a0, $sp, 0x48
    sll $s2, $s4, 16
    sra $t7, $s2, 16
    lui $s4, %hi(loaded_blocks)
    andi $s3, $s5, 0xFFFF
    addiu $s5, $sp, 0x4A
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s2, $t7
    addiu $s0, $sp, 0x48
1:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    addiu $a3, $a3, -0x5
    andi $t0, $a3, 0xFFFF
    sra $t9, $a1, 16
    sra $t8, $a0, 16
    move $a0, $t8
    move $a1, $t9
    move $a3, $t0
    sw $s3, 0x10($sp)
    jal SpriteDrawRecoloured
     move $a2, $v0
    addiu $s0, $s0, 0x1
    sltu $at, $s0, $s5
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x8
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    sra $t2, $a1, 16
    sra $t1, $a0, 16
    move $a0, $t1
    move $a1, $t2
    move $a2, $v0
    li $a3, 0x36
    jal SpriteDrawRecoloured
     sw $s3, 0x10($sp)
    lw $t3, 0xB0($sp)
    lui $a1, %hi(D_800E12C4)
    lb $a2, 0x1($t3)
    addiu $s1, $s1, 0x8
    addiu $a1, $a1, %lo(D_800E12C4)
    jal sprintf
     addiu $a0, $sp, 0x48
    addiu $s0, $sp, 0x48
    addiu $s5, $sp, 0x4A
2:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    addiu $a3, $a3, -0x5
    andi $t6, $a3, 0xFFFF
    sra $t5, $a1, 16
    sra $t4, $a0, 16
    move $a0, $t4
    move $a1, $t5
    move $a3, $t6
    sw $s3, 0x10($sp)
    jal SpriteDrawRecoloured
     move $a2, $v0
    addiu $s0, $s0, 0x1
    sltu $at, $s0, $s5
    bne $at, $zero, 2b
     addiu $s1, $s1, 0x8
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    sra $t8, $a1, 16
    sra $t7, $a0, 16
    move $a0, $t7
    move $a1, $t8
    move $a2, $v0
    li $a3, 0x35
    jal SpriteDrawRecoloured
     sw $s3, 0x10($sp)
    lw $t9, 0xB0($sp)
    lui $a1, %hi(D_800E12CC)
    lh $a2, 0x2($t9)
    addiu $s1, $s1, 0x8
    sra $t0, $a2, 8
    move $a2, $t0
    addiu $a1, $a1, %lo(D_800E12CC)
    jal sprintf
     addiu $a0, $sp, 0x48
    addiu $s0, $sp, 0x48
    addiu $s5, $sp, 0x4A
3:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    addiu $a3, $a3, -0x5
    andi $t3, $a3, 0xFFFF
    sra $t2, $a1, 16
    sra $t1, $a0, 16
    move $a0, $t1
    move $a1, $t2
    move $a3, $t3
    sw $s3, 0x10($sp)
    jal SpriteDrawRecoloured
     move $a2, $v0
    addiu $s0, $s0, 0x1
    bne $s0, $s5, 3b
     addiu $s1, $s1, 0x8
    lw $ra, 0x34($sp)
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    lw $s2, 0x24($sp)
    lw $s3, 0x28($sp)
    lw $s4, 0x2C($sp)
    lw $s5, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0xB0

# @routine 80059C34 LapScreenDrawBest
# WHAT IT DOES: Draws the course's five best laps with rider and board.
# HOW: The new one, if it is among them, blinks in a colour of its own; the first
#   three have another than the rest.
# Entry: the object. Exit: nothing.
.section .text.LapScreenDrawBest, "ax", @progbits
.globl LapScreenDrawBest
LapScreenDrawBest:
    addiu $sp, $sp, -0x40
    sw $fp, 0x38($sp)
    sw $s6, 0x30($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s7, 0x34($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lui $s3, %hi(save_records)
    lui $s4, %hi(course)
    lui $s6, %hi(loaded_blocks)
    lui $fp, %hi(frames_built)
    move $s7, $a0
    sw $ra, 0x3C($sp)
    sw $s5, 0x2C($sp)
    li $s1, -0x50
    addiu $fp, $fp, %lo(frames_built)
    addiu $s6, $s6, %lo(loaded_blocks)
    addiu $s4, $s4, %lo(course)
    addiu $s3, $s3, %lo(save_records)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    sll $s5, $s1, 16
    sra $t6, $s5, 16
    sll $a1, $t6, 16
    addiu $a3, $s0, 0x77
    andi $t8, $a3, 0xFFFF
    sra $t7, $a1, 16
    move $a1, $t7
    move $a3, $t8
    move $s5, $t6
    li $a0, -0x8
    jal SpriteDraw
     move $a2, $v0
    lhu $t9, 0x10($s7)
    slti $at, $s0, 0x3
    bne $s0, $t9, 2f
     nop
    lh $t0, 0x0($fp)
    li $a1, 0x10
    andi $t1, $t0, 0x1
    beq $t1, $zero, 2f
     move $a2, $s1
    lh $t2, 0x0($s4)
    li $a3, 0x10
    sll $t3, $t2, 2
    addu $t3, $t3, $t2
    sll $t3, $t3, 2
    addu $t4, $s3, $t3
    addu $a0, $t4, $s2
    jal LapScreenDrawTime
     addiu $a0, $a0, 0x4E
    b 4f
     lh $a0, 0x3E($s6)
2:
    beq $at, $zero, 3f
     li $a1, 0x10
    lh $t5, 0x0($s4)
    li $a1, 0x10
    sll $t6, $t5, 2
    addu $t6, $t6, $t5
    sll $t6, $t6, 2
    addu $t7, $s3, $t6
    addu $a0, $t7, $s2
    addiu $a0, $a0, 0x4E
    move $a2, $s1
    jal LapScreenDrawTime
     li $a3, 0xC
    b 4f
     lh $a0, 0x3E($s6)
3:
    lh $t8, 0x0($s4)
    move $a2, $s1
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t0, $s3, $t9
    addu $a0, $t0, $s2
    addiu $a0, $a0, 0x4E
    jal LapScreenDrawTime
     li $a3, 0xD
    lh $a0, 0x3E($s6)
4:
    jal MemoryAddress
     nop
    lh $t2, 0x0($s4)
    sll $a1, $s5, 16
    sll $t3, $t2, 2
    addu $t3, $t3, $t2
    addu $t4, $s3, $t3
    addu $t5, $t4, $s0
    lbu $a3, 0x77FB($t5)
    sra $t1, $a1, 16
    andi $t6, $a3, 0x7
    addiu $a3, $t6, 0x51
    andi $t7, $a3, 0xFFFF
    move $a3, $t7
    move $a1, $t1
    li $a0, 0x58
    jal SpriteDraw
     move $a2, $v0
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lh $t9, 0x0($s4)
    sll $a1, $s5, 16
    sll $t0, $t9, 2
    addu $t0, $t0, $t9
    addu $t1, $s3, $t0
    addu $t2, $t1, $s0
    lbu $a3, 0x77FB($t2)
    sra $t8, $a1, 16
    sra $t3, $a3, 3
    addiu $a3, $t3, 0x7C
    andi $t4, $a3, 0xFFFF
    move $a3, $t4
    move $a1, $t8
    li $a0, 0x6C
    jal SpriteDraw
     move $a2, $v0
    addiu $s0, $s0, 0x1
    li $at, 0x5
    addiu $s2, $s2, 0x4
    bne $s0, $at, 1b
     addiu $s1, $s1, 0x20
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80059E5C LapScreenDrawLap
# WHAT IT DOES: Draws the lap time just ridden.
# HOW: Through its own fade while that lasts.
# Entry: the object. Exit: nothing.
.section .text.LapScreenDrawLap, "ax", @progbits
.globl LapScreenDrawLap
LapScreenDrawLap:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lh $t7, 0x1A($a0)
    li $at, 0xFF
    beq $t7, $at, 1f
     lui $a0, %hi(clock_up)
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t1, 0xFC11                      # 0xFC119623
    addiu $t0, $v0, 0x8
    sw $t0, 0x0($v1)
    lui $t2, 0xFF2F                      # 0xFF2FFFFF
    ori $t2, $t2, 0xFFFF
    ori $t1, $t1, 0x9623
    sw $t1, 0x0($v0)
    sw $t2, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t4, 0xB900                      # 0xB900031D
    addiu $t3, $v0, 0x8
    sw $t3, 0x0($v1)
    lui $t5, 0x50                        # 0x00504240
    ori $t5, $t5, 0x4240
    ori $t4, $t4, 0x31D
    sw $t4, 0x0($v0)
    sw $t5, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFA00                      # 0xFA000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x18($sp)
    li $at, -0x100
    lh $t9, 0x1A($t8)
    nop
    andi $t0, $t9, 0xFF
    or $t1, $t0, $at
    sw $t1, 0x4($v0)
1:
    addiu $a0, $a0, %lo(clock_up)
    li $a1, -0x6C
    li $a2, -0x30
    jal LapScreenDrawTime
     li $a3, 0xC
    lw $t2, 0x18($sp)
    lui $v1, %hi(gfx_next)
    lh $t3, 0x1A($t2)
    li $at, 0xFF
    beq $t3, $at, 2f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t6, %hi(flat_dl)
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($v1)
    addiu $t6, $t6, %lo(flat_dl)
    lui $t5, 0x600                       # 0x06000000
    sw $t5, 0x0($v0)
    sw $t6, 0x4($v0)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80059F6C LapScreenDrawHeading
# WHAT IT DOES: Draws the heading.
# HOW: Through its own fade while that lasts.
# Entry: the object. Exit: nothing.
.section .text.LapScreenDrawHeading, "ax", @progbits
.globl LapScreenDrawHeading
LapScreenDrawHeading:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lh $t7, 0x18($a0)
    li $at, 0xFF
    beq $t7, $at, 1f
     li $a0, -0x74
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t1, 0xFC11                      # 0xFC119623
    addiu $t0, $v0, 0x8
    sw $t0, 0x0($v1)
    lui $t2, 0xFF2F                      # 0xFF2FFFFF
    ori $t2, $t2, 0xFFFF
    ori $t1, $t1, 0x9623
    sw $t1, 0x0($v0)
    sw $t2, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t4, 0xB900                      # 0xB900031D
    addiu $t3, $v0, 0x8
    sw $t3, 0x0($v1)
    lui $t5, 0x50                        # 0x00504240
    ori $t5, $t5, 0x4240
    ori $t4, $t4, 0x31D
    sw $t4, 0x0($v0)
    sw $t5, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFA00                      # 0xFA000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x18($sp)
    li $at, -0x100
    lh $t9, 0x18($t8)
    nop
    andi $t0, $t9, 0xFF
    or $t1, $t0, $at
    sw $t1, 0x4($v0)
1:
    lui $a2, %hi(D_800E12D4)
    addiu $a2, $a2, %lo(D_800E12D4)
    li $a1, -0x3C
    jal SmallLettersWrite
     li $a3, 0x5
    lw $t2, 0x18($sp)
    lui $v1, %hi(gfx_next)
    lh $t3, 0x18($t2)
    li $at, 0xFF
    beq $t3, $at, 2f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t6, %hi(flat_dl)
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($v1)
    addiu $t6, $t6, %lo(flat_dl)
    lui $t5, 0x600                       # 0x06000000
    sw $t5, 0x0($v0)
    sw $t6, 0x4($v0)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005A07C LapScreenEnd
# WHAT IT DOES: Shows the whole screen until the race is taken down.
# HOW: Only draws.
# Entry: the object. Exit: nothing.
.section .text.LapScreenEnd, "ax", @progbits
.globl LapScreenEnd
LapScreenEnd:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(LapScreenDrawLap)
    addiu $a1, $a1, %lo(LapScreenDrawLap)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(LapScreenDrawBest)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(LapScreenDrawBest)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(LapScreenDrawHeading)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(LapScreenDrawHeading)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005A0E0 LapScreenAwaitButton
# WHAT IT DOES: Shows the whole screen until the player presses A.
# HOW: Then sets the flag that ends the results.
# Entry: the object. Exit: nothing.
.section .text.LapScreenAwaitButton, "ax", @progbits
.globl LapScreenAwaitButton
LapScreenAwaitButton:
    lui $t6, %hi(buttons_pressed)
    lw $t6, %lo(buttons_pressed)($t6)
    addiu $sp, $sp, -0x18
    andi $t7, $t6, 0x8000
    sw $ra, 0x14($sp)
    beq $t7, $zero, 1f
     sw $a0, 0x18($sp)
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t8, 0x0($v0)
    li $a0, 0x18
    ori $t9, $t8, 0x10
    sw $t9, 0x0($v0)
    jal SoundPlay
     li $a1, 0x32
    lw $a0, 0x18($sp)
    lui $a1, %hi(LapScreenEnd)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(LapScreenEnd)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(LapScreenDrawLap)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(LapScreenDrawLap)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(LapScreenDrawBest)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(LapScreenDrawBest)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(LapScreenDrawHeading)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(LapScreenDrawHeading)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005A184 LapScreenShowLap
# WHAT IT DOES: Shows heading and time, then the best laps too.
# HOW: 30 frames.
# Entry: the object. Exit: nothing.
.section .text.LapScreenShowLap, "ax", @progbits
.globl LapScreenShowLap
LapScreenShowLap:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x1C($a0)
    lui $a1, %hi(LapScreenAwaitButton)
    addiu $t7, $t6, -0x1
    sh $t7, 0x1C($a0)
    lh $t8, 0x1C($a0)
    move $a2, $a0
    bne $t8, $zero, 1f
     addiu $a1, $a1, %lo(LapScreenAwaitButton)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(LapScreenDrawLap)
    addiu $a1, $a1, %lo(LapScreenDrawLap)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(LapScreenDrawHeading)
    addiu $a1, $a1, %lo(LapScreenDrawHeading)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005A1FC LapScreenFadeLapIn
# WHAT IT DOES: Fades the lap time in.
# HOW: 16 steps.
# Entry: the object. Exit: nothing.
.section .text.LapScreenFadeLapIn, "ax", @progbits
.globl LapScreenFadeLapIn
LapScreenFadeLapIn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x1A($a0)
    move $a2, $a0
    addiu $t7, $t6, 0x10
    sh $t7, 0x1A($a0)
    lh $t8, 0x1A($a0)
    li $t9, 0x1E
    slti $at, $t8, 0x100
    bne $at, $zero, 1f
     li $t0, 0xFF
    sh $t9, 0x1C($a0)
    sh $t0, 0x1A($a0)
    lui $a1, %hi(LapScreenShowLap)
    addiu $a1, $a1, %lo(LapScreenShowLap)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(LapScreenDrawLap)
    addiu $a1, $a1, %lo(LapScreenDrawLap)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(LapScreenDrawHeading)
    addiu $a1, $a1, %lo(LapScreenDrawHeading)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005A288 LapScreenFadeHeadingIn
# WHAT IT DOES: Fades the heading in.
# HOW: 16 steps.
# Entry: the object. Exit: nothing.
.section .text.LapScreenFadeHeadingIn, "ax", @progbits
.globl LapScreenFadeHeadingIn
LapScreenFadeHeadingIn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x18($a0)
    move $a2, $a0
    addiu $t7, $t6, 0x10
    sh $t7, 0x18($a0)
    lh $t8, 0x18($a0)
    li $t9, 0xFF
    slti $at, $t8, 0x100
    bne $at, $zero, 1f
     lui $a1, %hi(LapScreenFadeLapIn)
    sh $t9, 0x18($a0)
    sw $a2, 0x18($sp)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(LapScreenFadeLapIn)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(LapScreenDrawHeading)
    addiu $a1, $a1, %lo(LapScreenDrawHeading)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005A2F0 LapScreenInit
# WHAT IT DOES: Sets up the screen.
# HOW: Starts with both fades clear.
# Entry: the object. Exit: nothing.
.section .text.LapScreenInit, "ax", @progbits
.globl LapScreenInit
LapScreenInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(LapScreenFadeHeadingIn)
    sh $zero, 0x18($a0)
    sh $zero, 0x1A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(LapScreenFadeHeadingIn)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
